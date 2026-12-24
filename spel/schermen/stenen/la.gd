# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De la met woordstenen, met de twee vakjes in zijn voorkant. Een tik legt een steen in zijn eigen vakje, slepen mag ook, en een tik op een steen in een
## vakje legt hem terug. Een steen landt nooit verkeerd: rond past alleen in rond. In het hol ligt de la vol stenen zonder woord en legt een poot ze neer.
##   la.zet(["put", "danst"])     welke stenen erin liggen        la.vol()   la.zin()   la.toon("leg" | "lees" | "poot" | "")

signal veranderd()                       ## er ging een steen uit een vakje, of er landde er een
signal getikt()                          ## er is iets aangetikt waar niets van komt

const Regels := preload("res://schermen/stenen/regels.gd")
const VEL := "stenen"
const PLANK := 56.0                      ## kunstpixels: de voorkant met de vakjes
const STEEN_H := 36.0
const TIK := 44.0
const GRENS := 9.0                       ## zoveel eenheden mag een vinger schuiven en het is nog een tik
const LETTERS := Vector2(42, 46)

var p := 4.0 / 3.0                       ## eenheden per kunstpixel
var bodem := 0.0                         ## zoveel onderin is van de veegbalk
var stand_ := ""                         ## "leg": het kind mag schuiven
var stenen: Array[Steen] = []
var vak := {"wie": null, "doet": null}   ## de steen die er ligt (of heen vliegt)
var letters: Array[Steen] = []           ## vijf letters in plaats van twee vakjes
var poot := {}                           ## {"plaat", "waar": Vector2 (kunstpixels), "steen": Steen of null}
var wijs := Vector2.INF                  ## de poot van Komma, bij de derde hint
var brief := false

var _druk := {}
var _t := 0.0
var _knop_schok := 0.0
var _rijen := 3
var _aantal_letters := 0

class Steen extends RefCounted:
	var id := ""
	var tekst := ""
	var plaat: Platen.Plaat
	var wie := true
	var blind := false                   ## met het woord naar beneden
	var thuis := Vector2.ZERO            ## midden, in kunstpixels vanaf de hoek van de la
	var nu := Vector2.ZERO
	var van := Vector2.ZERO
	var naar := Vector2.ZERO
	var t := 1.0                         ## 0 tot 1: onderweg
	var duur := 0.24
	var boog := 18.0
	var til := 0.0                       ## opgetild, onder een vinger
	var vast := false                    ## onder een vinger
	var schok := 0.0                     ## net geland
	var trilt := 0.0
	var gelezen := 0.0
	func ga(waar: Vector2, s := 0.24, hoog := 18.0) -> void:
		van = nu
		naar = waar
		duur = maxf(0.01, s)
		boog = hoog
		t = 0.0
		if Hoofd.rust:
			nu = waar
			t = 1.0
	func maat() -> Vector2: return plaat.maat() if plaat != null else Vector2(60, 36)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

# ------------------------------------------------------------------ wat erin ligt

func zet(ids: Array) -> void:
	stenen.clear()
	for i in ids.size():
		var s := Steen.new()
		s.id = ids[i]
		s.wie = Regels.is_wie(s.id)
		s.tekst = Regels.woord(s.id)
		s.plaat = _plaat("steen_%s#%d" % ["rond" if s.wie else "hoek", i % 3])
		stenen.append(s)
	leg()

## Een hoopje stenen waarvan niemand het woord ziet, voor wie op gevoel legt.
func zet_blind(n := 11) -> void:
	stenen.clear()
	for i in n:
		var s := Steen.new()
		s.blind = true
		s.wie = i % 2 == 0
		s.plaat = _plaat("steen_%s#%d" % ["rond" if s.wie else "hoek", i % 3])
		stenen.append(s)
	leg()

func zet_letters(l: Array) -> void:
	_aantal_letters = l.size()
	letters.clear()
	for c: String in l:
		var s := Steen.new()
		s.tekst = c
		s.plaat = _plaat("lettertegel_" + c)                  # elke letter is nog van het hout van zijn eigen bord
		if s.plaat == null: s.plaat = _plaat("lettertegel")
		letters.append(s)
	leg()

static func _plaat(naam: String) -> Platen.Plaat: return Platen.plaat(VEL, naam) if Platen.heeft(VEL, naam) else null

func steen(id: String) -> Steen:
	for s in stenen: if s.id == id: return s
	return null

func vol() -> bool: return vak["wie"] != null and vak["doet"] != null and not onderweg()
func leeg() -> bool: return vak["wie"] == null and vak["doet"] == null
func zin() -> Array: return [vak["wie"].id if vak["wie"] != null else "", vak["doet"].id if vak["doet"] != null else ""]
func onderweg() -> bool: return stenen.any(func(s: Steen) -> bool: return s.t < 1.0 or s.vast) or letters.any(func(s: Steen) -> bool: return s.t < 1.0)

func toon(wat: String) -> void:
	stand_ = wat
	if wat != "leg" and not _druk.is_empty(): _laat_los(false)

# ------------------------------------------------------------------ de plaats van alles

## Hoe hoog de la minstens is, in eenheden: de plank, en rijen stenen van elk minstens een vingertop.
func hoogte() -> float:
	_tel_rijen()
	return (PLANK + 7.0 + _rijen * _stap_min() + 2.0) * p + bodem

func _stap_min() -> float: return maxf(STEEN_H, TIK / p) if _rijen >= 4 else maxf(STEEN_H + 2.0, TIK / p)

func _tel_rijen() -> void:
	var w := stenen.filter(func(s: Steen) -> bool: return s.wie).size()
	var d := stenen.size() - w
	_rijen = maxi(3, maxi(ceili(w / 2.0), ceili(d / 2.0))) if maxi(w, d) > 3 else 3

func plank_onder() -> float: return PLANK * p
func _midden() -> float: return size.x / p * 0.5

func vak_punt(soort: String) -> Vector2:
	return Vector2(_midden() - 39.0 if soort == "wie" else _midden() + 37.0, 28.0) - Vector2(8.0 if _ruimte_rechts else 0.0, 0.0)

var _ruimte_rechts := false              ## er staat een knop naast de vakjes
func ruimte_rechts(ja: bool) -> void:
	if _ruimte_rechts == ja: return
	_ruimte_rechts = ja
	for k: String in vak: if vak[k] != null: vak[k].ga(vak_punt(k), 0.16, 0.0)

## Hier past een knop, rechts naast de vakjes (eenheden).
func knop_plek() -> Rect2:
	var x := (vak_punt("doet").x + 39.0 + 4.0) * p
	return Rect2(x, 7.0 * p, minf(92.0, size.x - x - 6.0), 42.0 * p)

func leg() -> void:
	_tel_rijen()
	var hoog := (size.y - bodem) / p - PLANK - 7.0
	var stap := clampf(hoog / _rijen, _stap_min(), 46.0 if not Hoofd.boek else 64.0)
	var y0 := PLANK + 6.0 + maxf(0.0, (hoog - stap * _rijen) * 0.4) + stap * 0.5
	var m := _midden()
	for wie: bool in [true, false]:
		var rij := stenen.filter(func(s: Steen) -> bool: return s.wie == wie)
		var kolommen := 1 if rij.size() <= 3 and _rijen == 3 else 2
		var b := 60.0 if wie else 70.0
		var x0 := m + (-134.0 if wie else -8.0)
		for i in rij.size():
			var s: Steen = rij[i]
			var r := i / kolommen
			var k := i % kolommen
			var laatste := rij.size() - r * kolommen < kolommen                    # een steen alleen op een rij: in het midden
			var x := x0 + b + 1.0 if kolommen == 1 or laatste else x0 + b * (0.5 + k) + k * 2.0
			s.thuis = Vector2(x, y0 + r * stap)
			if s.blind: s.thuis += Vector2(sin(i * 5.1) * 2.0, cos(i * 3.7) * 3.0)
			var in_vak: bool = vak["wie"] == s or vak["doet"] == s
			if not in_vak and not s.vast:
				if s.t >= 1.0 or Hoofd.rust: s.nu = s.thuis
				s.naar = s.thuis
			elif in_vak and s.t >= 1.0: s.nu = vak_punt("wie" if s.wie else "doet")
	for i in letters.size():
		letters[i].thuis = letter_punt(i)
	queue_redraw()

func letter_punt(i: int) -> Vector2:
	var n := maxi(1, _aantal_letters)
	return Vector2(_midden() + (i - (n - 1) * 0.5) * (LETTERS.x + 3.0), 28.0)

# ------------------------------------------------------------------ schuiven

## Legt een steen in zijn vakje; lag er al een, dan gaat die terug.
func leg_neer(s: Steen) -> void:
	var soort := "wie" if s.wie else "doet"
	if vak[soort] == s: return
	var oud: Steen = vak[soort]
	if oud != null: oud.ga(oud.thuis)
	vak[soort] = s
	s.ga(vak_punt(soort))
	Geluid.speel("schuif", -8.0)
	veranderd.emit()
	if Hoofd.rust: veranderd.emit()

func pak_terug(s: Steen) -> void:
	vak["wie" if s.wie else "doet"] = null
	s.ga(s.thuis)
	Geluid.speel("schuif", -6.0)
	veranderd.emit()

func leeg_vakken() -> void:
	for k: String in vak:
		if vak[k] != null: vak[k].ga(vak[k].thuis)
		vak[k] = null

func _bij(q: Vector2) -> Steen:
	var beste: Steen = null
	var af := INF
	for s in stenen:
		if s.blind: continue
		var d := (q - s.nu).abs()
		if d.x > s.maat().x * 0.5 + 2.0 or d.y > maxf(s.maat().y, TIK / p) * 0.5 + 1.0: continue
		if d.length() < af:
			af = d.length()
			beste = s
	return beste

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _raak(e.position / p)
		elif not _druk.is_empty(): _laat_los(true)
		accept_event()
	elif e is InputEventMouseMotion and not _druk.is_empty():
		var q: Vector2 = e.position / p
		if not _druk["sleept"] and q.distance_to(_druk["van"]) * p > GRENS:
			_druk["sleept"] = true
			_druk["steen"].vast = true
			_druk["steen"].t = 1.0
			if vak["wie"] == _druk["steen"] or vak["doet"] == _druk["steen"]:
				vak["wie" if _druk["steen"].wie else "doet"] = null
				veranderd.emit()
			Geluid.speel("schuif", -10.0)
		if _druk["sleept"]: _druk["steen"].nu = q + _druk["pak"]
		accept_event()

func _raak(q: Vector2) -> void:
	if stand_ != "leg":
		_prik(q)
		return
	var s := _bij(q)
	if s == null or s.t < 1.0:
		_prik(q)
		return
	_druk = {"steen": s, "van": q, "sleept": false, "pak": s.nu - q}
	s.til = 1.0
	Geluid.speel("tik", -8.0)

func _laat_los(echt: bool) -> void:
	var s: Steen = _druk["steen"]
	var sleept: bool = _druk["sleept"]
	_druk = {}
	s.vast = false
	s.til = 0.0
	if not echt:
		if sleept: s.ga(s.thuis)
		return
	if sleept:                                               # bij of boven de vakjes: erin. Terug in de la: daar blijft hij
		if s.nu.y < PLANK + 8.0: leg_neer(s)
		else:
			s.ga(s.thuis, 0.2, 4.0)
			Geluid.speel("steen", -8.0)
	elif vak["wie"] == s or vak["doet"] == s: pak_terug(s)
	else: leg_neer(s)

## Een tik op iets dat niets hoeft: het knopje rammelt, een steen zonder woord wipt, een leeg vakje wijst naar zijn stenen.
func _prik(q: Vector2) -> void:
	getikt.emit()
	if q.distance_to(_knopje()) < 14.0 and not _ruimte_rechts:
		_knop_schok = 1.0
		Geluid.speel("ratel", -6.0)
		for s in stenen: s.trilt = 1.0
		return
	for s in stenen:
		if s.blind and ((q - s.nu) / s.maat()).abs().x < 0.5 and ((q - s.nu) / s.maat()).abs().y < 0.5:
			s.schok = 1.0
			Geluid.speel("steen", -10.0)
			return
	if stand_ != "leg": return
	for soort: String in vak:
		var v := vlak_vak(soort)
		if v.has_point(q * p) and vak[soort] == null:
			for s in stenen: if s.wie == (soort == "wie"): s.trilt = 1.0
			Geluid.speel("klop", -8.0)
			return

func _knopje() -> Vector2: return Vector2(_midden() + 111.0, 28.0)

func vlak_vak(soort: String) -> Rect2:
	var m := Vector2(68, 44) if soort == "wie" else Vector2(78, 44)
	return Rect2((vak_punt(soort) - m * 0.5) * p, m * p)

func vlak_steen(s: Steen) -> Rect2:
	var m := Vector2(s.maat().x, maxf(s.maat().y, TIK / p))
	return Rect2((s.nu - m * 0.5) * p, m * p)

func vlakken() -> Dictionary:
	var uit := {}
	if stand_ != "leg": return uit
	for soort: String in vak: uit["vak_" + soort] = vlak_vak(soort)
	for s in stenen: if s.id != "" and s.t >= 1.0: uit["steen_" + s.id] = vlak_steen(s)
	return uit

# ------------------------------------------------------------------ lezen: het woord dat klinkt laat zijn steen wippen

func lees_woord(nr: int, tekst: String) -> void:
	var tot := 0
	for soort: String in vak:
		var s: Steen = vak[soort]
		if s == null: continue
		tot += s.tekst.split(" ").size()
		if nr < tot:
			s.schok = 1.0
			s.gelezen = 1.0
			return
	if tekst.length() > 1 and not letters.is_empty(): for s in letters: s.gelezen = 1.0

func vergeet_gelezen() -> void:
	for s in stenen + letters: s.gelezen = 0.0

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	_t += delta
	_knop_schok = maxf(0.0, _knop_schok - delta * 2.2)
	var landde := false
	for s: Steen in stenen + letters:
		s.schok = maxf(0.0, s.schok - delta * 3.4)
		s.trilt = maxf(0.0, s.trilt - delta * 1.8)
		if s.t < 1.0:
			s.t = minf(1.0, s.t + delta / s.duur)
			var q := 1.0 - pow(1.0 - s.t, 2.2)
			s.nu = s.van.lerp(s.naar, q) - Vector2(0.0, sin(s.t * PI) * s.boog)
			if s.t >= 1.0:
				s.nu = s.naar
				s.schok = 1.0
				var in_vak: bool = vak["wie"] == s or vak["doet"] == s
				Geluid.speel("steen", -2.0 if in_vak else -14.0)
				landde = landde or in_vak
	queue_redraw()
	if landde: veranderd.emit()

func _draw() -> void:
	var la := _plaat("la")
	if la == null: return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(p, p))
	var b := size.x / p
	var h := size.y / p
	var maat := la.maat()
	var x := floorf((maat.x - b) * 0.5)
	draw_texture_rect_region(la.tex, Rect2(0, 0, b, minf(h, maat.y)), Rect2(x, 0, b, minf(h, maat.y)))
	if Hoofd.boek:                                           # veel meer fluweel: het ruitje komt om de 30 terug
		for i in ceili(maxf(0.0, h - maat.y) / 150.0): draw_texture_rect_region(la.tex, Rect2(0, maat.y + i * 150.0, b, minf(150.0, h - maat.y - i * 150.0)), Rect2(x, maat.y - 150.0, b, minf(150.0, h - maat.y - i * 150.0)))
	elif h > maat.y: draw_texture_rect_region(la.tex, Rect2(0, maat.y, b, h - maat.y), Rect2(x, maat.y - (h - maat.y), b, h - maat.y))
	if Hoofd.boek:                                           # de vouw van het boek (ui/boek.gd) loopt eroverheen
		draw_rect(Rect2(0, 0, 2.0 * PixelVak.PX / p, h), Stijl.RAND)
		for i in Boek.VOUW: draw_rect(Rect2((2 + i) * PixelVak.PX / p, 0, PixelVak.PX / p, h), Color(Stijl.RAND, 0.20 * pow(1.0 - i / float(Boek.VOUW), 1.6)))
		draw_rect(Rect2(0, 0, b, 2.0 * PixelVak.PX / p), Stijl.RAND)
	if _aantal_letters > 0: _teken_letters()
	else:
		for soort: String in vak:
			var v := _plaat("vak_%s#%d" % [soort, 1 if vol() else 0])
			var m := vak_punt(soort)
			draw_texture(v.tex, (m - v.maat() * 0.5).round())
			if vak[soort] == null and stand_ == "leg":
				var aan := 0.55 + 0.25 * sin(_t * 3.0) if vak["wie" if soort == "doet" else "doet"] != null else 0.5
				_tekst(soort, m, 17, Color(Color("f1d6aa"), aan))
		if not _ruimte_rechts:
			var k := _plaat("knopje")
			draw_texture(k.tex, (_knopje() - k.maat() * 0.5 + Vector2(sin(_t * 46.0) * 2.0 * _knop_schok, 0)).round())
	for laag in 3:                                           # eerst wat ligt, dan wat vliegt, dan wat onder een vinger zit
		for s in stenen:
			var in_vak: bool = vak["wie"] == s or vak["doet"] == s
			if laag == (2 if s.vast else 1 if s.t < 1.0 or in_vak else 0): _teken_steen(s)
	if not poot.is_empty(): _teken_poot()
	if wijs != Vector2.INF:
		var w := _plaat("wijspoot")
		if w != null: draw_texture(w.tex, wijs.round() + w.schuif)
	draw_set_transform(Vector2.ZERO)

func _teken_steen(s: Steen) -> void:
	if s.plaat == null: return
	var hoog := 5.0 if s.vast else sin(s.t * PI) * 4.0 if s.t < 1.0 else s.til * 2.0
	var m := s.nu + Vector2(sin(_t * 40.0 + s.thuis.x) * 1.6 * s.trilt, 0)
	var veer := s.schok * s.schok
	if s.gelezen > 0.0 and s.schok > 0.0: hoog += sin(s.schok * PI) * 6.0
	var maat := s.maat()
	var plat := Vector2(1.0 + 0.06 * veer, 1.0 - 0.10 * veer) if s.gelezen <= 0.0 else Vector2.ONE
	if hoog > 0.5:                                           # de schaduw blijft liggen
		var sch := Rect2((m - maat * 0.5 + Vector2(4, 9)).round(), maat - Vector2(8, 10))
		draw_rect(sch, Color(0.25, 0.18, 0.36, 0.22))
		draw_rect(sch.grow_individual(3, -3, 3, -3), Color(0.25, 0.18, 0.36, 0.22))
	var r := Rect2((m - maat * 0.5 * plat + Vector2(0, maat.y * 0.5 * (1.0 - plat.y)) - Vector2(0, hoog)).round(), (maat * plat).round())
	draw_texture_rect(s.plaat.tex, r, false)
	if s.blind or s.tekst == "": return
	var letter := 19 if _breed(s.tekst, 19) < maat.x - 9.0 else 18
	if s.gelezen > 0.0: draw_rect(Rect2(r.get_center().x - _breed(s.tekst, letter) * 0.5, r.position.y + r.size.y * 0.5 + 8.0, _breed(s.tekst, letter), 1.5), Stijl.GELEZEN)
	_tekst(s.tekst, r.get_center() - Vector2(0, 2.5), letter, Stijl.GELEZEN if s.gelezen > 0.0 else Stijl.INKT)

## Breedte van een tekst in kunstpixels; `maat` is in eenheden bij een telefoon.
func _breed(tekst: String, maat: int) -> float:
	return Stijl.LEES.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat * 4).x / 4.0 * 0.75

## Tekst op ware grootte, niet opgeblazen: dan blijft hij scherp.
func _tekst(tekst: String, midden: Vector2, maat: int, kleur: Color, letter: Font = Stijl.LEES) -> void:
	var m := maxi(8, roundi(maat * p * 0.75))
	draw_set_transform(Vector2.ZERO)
	var b := letter.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m)
	draw_string(letter, midden * p + Vector2(-b.x * 0.5, m * 0.34), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, m, kleur)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(p, p))

func _teken_letters() -> void:
	for i in _aantal_letters:
		var ligt := letters[i].t >= 1.0 and letters[i].nu == letter_punt(i)
		var v := _plaat("vak_letter#%d" % (1 if ligt else 0))
		draw_texture(v.tex, (letter_punt(i) - v.maat() * 0.5).round())
	if brief:
		var b := _plaat("brief_klein")
		draw_texture_rect(b.tex, Rect2(brief_punt().round(), b.maat() * _brief_maat()), false)
	for s in letters:
		if s.nu == Vector2.ZERO: continue
		var maat := s.maat()
		var hoog := sin(s.t * PI) * 3.0 + (sin(s.schok * PI) * 7.0 if s.gelezen > 0.0 else 0.0)
		var plat := 1.0 - 0.1 * s.schok * s.schok if s.gelezen <= 0.0 else 1.0
		var r := Rect2((s.nu - maat * 0.5 - Vector2(0, hoog - maat.y * (1.0 - plat) * 0.5)).round(), Vector2(maat.x, roundf(maat.y * plat)))
		draw_texture_rect(s.plaat.tex, r, false)
		if not s.blind: _tekst(s.tekst, r.get_center() - Vector2(0, 3.0), 34, Stijl.GELEZEN if s.gelezen > 0.0 else Stijl.INKT)

## In het boek is er onder de vakjes zoveel plaats dat de brief er groot kan liggen.
func _brief_maat() -> float: return 2.0 if Hoofd.boek else 1.0
func brief_punt() -> Vector2: return Vector2(_midden() - 56.0 * _brief_maat(), PLANK + 12.0 * pow(_brief_maat(), 2.0))
## Waar krul `i` op de brief staat.
func krul_punt(i: int) -> Vector2: return brief_punt() + Vector2([22, 42, 58, 73, 90][mini(i, 4)], 38) * _brief_maat()

func _teken_poot() -> void:
	var q := _plaat("poot#%d" % int(poot.get("plaat", 0)))
	if q == null: return
	var hoek := (poot["waar"] as Vector2).round() + q.schuif
	draw_texture(q.tex, hoek)
	var rand := hoek.x + q.maat().x
	if rand < size.x / p: draw_texture_rect_region(q.tex, Rect2(rand, hoek.y, size.x / p - rand + 1.0, q.maat().y), Rect2(q.maat().x - 1.0, 0, 1, q.maat().y))      # de rest van zijn arm
