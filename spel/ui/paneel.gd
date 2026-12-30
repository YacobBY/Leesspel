# SPDX-License-Identifier: GPL-3.0-or-later
class_name Paneel
extends Control
## Het onderpaneel bij het rondlopen: de tas zelf, met het maatje dat over de rand kijkt, en de drie knoppen boven. De regie hangt het
## met `wereld.hang_op(paneel)` over de wereld. Leest de tas uit Staat en ververst zich vanzelf.
##
##   var p := Paneel.new() ; wereld.hang_op(p)
##   p.voorwerp.connect(wereld.kies_voorwerp)      # iets in de hand, "" = weer losgelaten. Is het gebruikt, dan laat het paneel zelf los
##   p.zet_tekst("Een emmer. Hij ruikt naar vis.", "komma")      # een ballon van het maatje; gaat na het lezen vanzelf weg
##   p.zet_tekst("Hier hoort een zwengel in.", "komma", "tas/zwengel")      # met een plaatje uit beeld/gemeen erbij
##   p.zet_tekst("de takel")                       # een kaartje met de naam van een ding;  zet_tekst("") ruimt op
##   p.draai_molentje(6)      p.wip_maatje(true)      p.laat_los()
##   p.rammel(["steen_door"])                      dit voorwerp schudt in zijn vakje: hier kun je er iets mee
##   p.toon_kast("slaapmuts")                      even een knop van de kleerkast, met wat je net kreeg; zonder naam wat je nu op hebt
##
## Een voorwerp pak je met een tik uit zijn vakje, of je sleept het zo naar een dier of ding: dan is het in een beweging gebruikt.
## Een brief in de tas die nog niet gelezen is (de fles) gaat bij de eerste tik open. Een tik op het molentje laat het maatje
## vertellen wat dat is (signaal `vast`, een soort uit "vast" van de aflevering); doet het oor het niet, dan probeert een tik op het lampje het nog eens (`oor`).
## Knoppen: tas_<voorwerp>, kijk, maatje, kaart, boekje, menu, lampje, molentje. Maten: tmp/plan/PLAN.md hoofdstuk 4.

signal voorwerp(id: String)        ## in de hand; "" = weer losgelaten
signal kijk(id: String)
signal hint()
signal kaart()
signal boekje()
signal menu()
signal vast(soort: String)
signal kast(drager: String, soort: String)      ## naar de kleerkast
signal oor()                       ## het lampje: probeer nog eens of het oor het doet

const PX := PixelVak.PX
const MARGE := 12.0
const VAK := 60.0                  ## een vakje van de tas
const STAP := 69.0                 ## van vakje tot vakje, bij hoogstens vijf
const STAP_VOL := 64.0             ## bij meer: dan steekt het zesde vakje er half uit en zie je dat er meer is
const HOOG_GENOEG := 232.0         ## is er onder het toneel zoveel ruimte, dan staan `kijk` en het molentje op een eigen rij
const LAAG := 150.0                ## minder ruimte dan dit neemt het paneel niet
const BALK := 88.0                 ## maar op een staande tablet vult het toneel het scherm: dan is de tas een lage balk van rand tot rand over de onderkant
## Ligt het spel als een boek open, dan ligt de tas onder aan de rechterbladzij, open, met twee rijen vakjes: er hoeft niets te schuiven. Het maatje is twee keer zo groot
## en zegt wat hij zegt in een ballon boven zijn kop, en boven aan de bladzij staat waar je bent, als het kopje van een hoofdstuk.
const RIJ := 5                     ## vakjes op een rij van de open tas
const VAK_RUIM := 72.0             ## en zo groot is een vakje daar als de bladzij er breed genoeg voor is
const KOP_KEER := 2.0
const SLEEP := 12.0                ## zover moet je een voorwerp verschuiven; in het boek mag dat elke kant op, want de plaat ligt ernaast
const TEKST_S := 60.0              ## zo lang blijft een zin van het maatje hoogstens staan
const KAST_S := 8.0                ## zo lang blijft de knop van de kast staan
const RAMMEL_S := 2.6              ## s tussen twee keer rammelen
const STEEK := 14.0                ## zover komt een gepakt voorwerp uit zijn vakje

const DOEK := Color("e6c49b")      ## de stof van de tas
const DOEK_LICHT := Color("f0d6b4")
const DOEK_DONKER := Color("cda276")
const BINNEN := Color("a57c62")

static var nu: Paneel               ## het paneel dat er hangt, of null

var hand := ""                     ## het voorwerp in de hand, of ""

var _rand_y := 0.0                 ## de bovenrand van de tas
var _tas_y := 0.0
var _ruim := true
var _balk := false
var _namen: Array[String] = []     ## wat er in de vakjes zit, van links naar rechts
var _schuif := 0.0                 ## hoever de rij vakjes naar links geschoven is
var _druk := {}                    ## de vinger op de tas: {id, p, schuif, wat: "" | "rij" | "sleep"}
var _net_gesleept := false
var _tijd := 0.0
var _wip := false
var _knik := 0.0                   ## s dat het maatje nog knikt
var _tekst_tot := 0.0
var _tekst_uit := 0.0              ## dan heeft ook een rustige lezer hem uit; een tik ruimt hem dan op
var _zeg_x := 90.0
var _zeg_boven := false
var _blijft := false               ## de naam van wat je vasthoudt blijft staan

var _tas := Control.new()
var _kop := Kop.new()
var _hoofdstuk := Hoofdstuk.new()  ## alleen in het boek
var _rijen := 1                    ## rijen vakjes, en hoe groot een vakje is en hoe ver ze uit elkaar liggen
var _vak := Vector2(VAK, STAP)
var _voorkant := Control.new()
var _strook := Control.new()
var _doel := Control.new()
var _kijk := Button.new()
var _molen := Molentje.new()
var _zeg := Zegvak.new()
var _woord := -1                   ## de vinger ligt op dit woord van de ballon
var _lampje := Lampje.new()
var _zweef := TextureRect.new()    ## wat er aan je vinger hangt
var _boven: Array[Button] = []
var _wijkt := false                ## het boekje en de kaart zijn even weg: er is iets te zien
var _weg: Tween
var _kast := Button.new()
var _kast_van := ["speler", "hoofd"]
var _kast_tot := 0.0
var _rammelt: Array = []
var _leeg: Array = []              ## wat op is: het zit nog in de tas, maar er is niets meer van te zien

# ------------------------------------------------------------------ hulpjes, ook voor het boekje en de kaart

## De aflevering die loopt; zonder regie (een blad los bekijken) die uit Staat, of anders de eerste.
static func aflevering() -> Aflevering:
	if Verhaal.nu != null and Verhaal.nu.afl != null: return Verhaal.nu.afl
	var id := str(Staat.verhaal.get("aflevering", ""))
	if _los != null and (id == "" or _los.id == id): return _los
	if id == "":
		var alle := Aflevering.lijst()
		if alle.is_empty(): return null
		id = alle[0]["id"]
	_los = Aflevering.laad(id)
	return _los

static var _los: Aflevering

## Een plaat uit beeld/gemeen, of null zonder gemopper als die er nog niet is.
## "kleed/slaapmuts" is het plaatje uit de kleerkast.
static func plaat(naam: String) -> Platen.Plaat:
	if naam.begins_with("kleed/"): return _kleedplaat(naam.trim_prefix("kleed/"))
	return Platen.plaat("gemeen", naam) if Platen.heeft("gemeen", naam) else null

static func _kleedplaat(id: String) -> Platen.Plaat:
	var t := Kleren.icoon(id)
	if t == null: return null
	var p := Platen.Plaat.new()
	p.tex = AtlasTexture.new()
	p.tex.atlas = t
	p.tex.region = Rect2(Vector2.ZERO, t.get_size())
	return p

## Tekent een plaat uit beeld/gemeen met zijn midden op `midden`, in de pixels van de wereld. false = die plaat is er niet.
static func teken(doek: CanvasItem, naam: String, midden: Vector2, kleur := Color.WHITE) -> bool:
	var q := plaat(naam)
	if q == null: return false
	var m := q.maat() * PX
	doek.draw_texture_rect(q.tex, Rect2(((midden - m * 0.5) / PX).round() * PX, m), false, kleur)
	return true

## Een pictogram (knop/<naam>) midden op een knop; is het er niet, dan `anders` als tekst.
static func pictogram(knop: Button, naam: String, anders := "") -> void:
	var q := plaat("knop/" + naam)
	if q == null:
		knop.text = anders
		return
	var t := TextureRect.new()
	t.texture = q.tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	knop.add_child(t)
	var leg := func() -> void:
		t.size = q.maat() * PX
		t.position = ((knop.size - t.size) * 0.5 / PX).round() * PX - Vector2(0.0, PX if not knop.button_pressed else 0.0)
	knop.resized.connect(leg)
	knop.button_down.connect(func() -> void: t.position.y += 2.0 * PX)
	knop.button_up.connect(leg)
	leg.call()

## Een stiksel: streepjes op een rij.
static func stiksel(doek: CanvasItem, van: Vector2, lang: float, kleur: Color, staand := false) -> void:
	var n := int(lang / (7.0 * PX))
	for i in n:
		var p := van + (Vector2(0, i) if staand else Vector2(i, 0)) * 7.0 * PX
		doek.draw_rect(Rect2(p, Vector2(1, 4) * PX if staand else Vector2(4, 1) * PX), kleur)

func _voorwerp(id: String) -> Dictionary:
	var a := aflevering()
	return a.gegevens.get("voorwerpen", {}).get(id, {}) if a != null else {}

func _maatje() -> String:
	var a := aflevering()
	if a != null:
		for f: String in a.gegevens.get("figuren", {}):
			if a.gegevens["figuren"][f].get("volgt", false): return f
	return "komma"

# ------------------------------------------------------------------ opbouw

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	leg_neer()
	for c: Control in [_hoofdstuk, _tas, _kop, _voorkant, _strook, _molen, _zeg, _kijk, _lampje, _doel, _zweef]: add_child(c)
	for c: Control in [_hoofdstuk, _voorkant, _zeg, _doel, _zweef]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tas.draw.connect(_teken_tas)
	_tas.gui_input.connect(_op_tas)
	_voorkant.draw.connect(_teken_voorkant)
	_strook.clip_contents = true
	_strook.gui_input.connect(_op_vinger.bind(""))
	_doel.add_to_group("tas_doel")              # hier vliegen de gepakte spullen heen: het eerste lege vakje
	_kop.name = "maatje"
	_kop.wie = _maatje()
	_kop.pressed.connect(func() -> void:
		wip_maatje(false)
		_knik = 0.5
		hint.emit())
	_kijk.name = "kijk"
	_kijk.theme_type_variation = "Zacht"
	_kijk.pressed.connect(func() -> void: if hand != "": kijk.emit(hand))
	pictogram(_kijk, "oog", "Kijk")
	_molen.name = "molentje"
	_lampje.name = "lampje"
	for c: Control in [_molen, _lampje]: c.add_to_group("tikbaar")
	_molen.gui_input.connect(func(e: InputEvent) -> void:
		if not _is_tik(e): return
		_molen.draai(3)
		vast.emit("molentje"))
	_lampje.gui_input.connect(func(e: InputEvent) -> void:
		if not _is_tik(e): return
		if Oor.hoort_niet(): oor.emit()
		else: vast.emit("oor_" + _lampje.wat()))
	_zweef.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_zweef.hide()
	for r: Array in [["menu", "huis", menu], ["boekje", "boekje", boekje], ["kaart", "kaart", kaart]]:
		var k := Button.new()
		k.name = r[0]
		k.theme_type_variation = "Rond"
		k.custom_minimum_size = Vector2(48, 48)
		k.size = Vector2(48, 48)
		k.pressed.connect(func() -> void:
			Geluid.speel("tik")
			(r[2] as Signal).emit())
		add_child(k)
		pictogram(k, r[1], str(r[0]).left(1).to_upper())
		_boven.append(k)
	_kast.name = "kast"
	_kast.theme_type_variation = "Rond"
	_kast.size = Vector2(56, 56)
	_kast.pressed.connect(func() -> void:
		Geluid.speel("tas_open")
		_kast.hide()
		kast.emit(_kast_van[0], _kast_van[1]))
	_kast.hide()
	add_child(_kast)
	for k: Button in [_kijk, _kast] + _boven: k.focus_mode = Control.FOCUS_NONE      # een toets op een laptop is voor het blad dat erboven ligt, niet voor het huisje eronder
	Staat.tas_veranderd.connect(_ververs)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Hoofd.nu.gedraaid.connect(_op_draaien)
	resized.connect(_leg)
	var w := _wereld()
	if w != null and w.has_signal("gebruikt"): w.connect("gebruikt", func(_v: String, _d: String) -> void: laat_los())
	_namen.assign(Staat.tas.filter(func(q: String) -> bool: return not q in _leeg))
	_leg()
	_rust_tekst()

func _enter_tree() -> void:
	nu = self

func _exit_tree() -> void:
	if nu == self: nu = null
	if Hoofd.nu != null and Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.disconnect(_leg)
	if Hoofd.nu != null and Hoofd.nu.gedraaid.is_connected(_op_draaien): Hoofd.nu.gedraaid.disconnect(_op_draaien)

## Over het hele scherm; ligt het spel als een boek open, dan is dit de rechterbladzij, naast het toneel.
func leg_neer() -> void:
	if not Hoofd.boek:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if _boven.size() == 3: _leg()
		return
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(Hoofd.links.size.x, 0.0)
	size = Hoofd.rechts.size
	if _boven.size() == 3: _leg()

func _op_draaien() -> void:
	leg_neer()
	if _blijft: _rust_tekst()                               # waar je bent staat rechtop op een kaartje, en in het boek boven aan de bladzij

## Het scherm waar dit paneel op hangt.
func _wereld() -> Scherm:
	var n := get_parent()
	while n != null and not n is Scherm: n = n.get_parent()
	return n

func _leg() -> void:
	var r := Hoofd.randen
	var eind := size.y - r[3]
	var w := _wereld()
	var top: float = w.call("onder").position.y if w != null and w.has_method("onder") else size.x * 4.0 / 3.0
	_balk = size.x >= Scherm.TABLET and size.x < size.y and eind - top < LAAG
	top = minf(top, eind - (BALK if _balk else LAAG))
	_ruim = not _balk and eind - top >= HOOG_GENOEG
	_hoofdstuk.visible = Hoofd.boek
	_kop.keer = 1.0
	_rijen = 1
	_vak = Vector2(VAK, STAP)
	if Hoofd.boek:
		_leg_boek(eind)
		return
	_rand_y = roundf((top + (0.0 if _balk else 86.0 if _ruim else 72.0)) / PX) * PX
	var tas_y := _rand_y + (20.0 if _ruim else 13.0 if not _balk else maxf(18.0, 8.0 + (eind - _rand_y - VAK) * 0.5))
	var midden := Vector2(size.x * 0.5, 0.0)
	var past := int((size.x - 2.0 * MARGE + 9.0 - (64.0 if _balk else 0.0)) / STAP)      # zoveel vakjes naast elkaar
	var breed := minf(size.x - 2.0 * MARGE, past * STAP - 9.0 + (64.0 if _balk else 0.0)) if size.x >= Scherm.TABLET else minf(size.x - 2.0 * MARGE, 5.0 * STAP - 9.0)     # 336 op een telefoon
	var links := midden.x - breed * 0.5
	_tas.position = Vector2(0.0, _rand_y)
	_tas.size = Vector2(size.x, size.y - _rand_y)
	_voorkant.position = _tas.position
	_voorkant.size = _tas.size
	_kop.position = Vector2(links, _rand_y - 74.0)
	_kop.size = Vector2(72, 80)
	_tas_y = tas_y
	_strook.position = Vector2(links, tas_y - STEEK)
	_kijk.text = _kijk.text if plaat("knop/oog") == null else ""
	if _ruim:
		_strook.size = Vector2(breed, VAK + STEEK)
		_kijk.position = Vector2(links + breed - 56.0, tas_y + VAK + 10.0)
		_molen.position = Vector2(links, tas_y + VAK + 8.0)
	else:                                                         # weinig hoogte: het laatste vakje maakt plaats
		_strook.size = Vector2(breed - 64.0, VAK + STEEK)
		_kijk.position = Vector2(links + breed - 56.0, tas_y + 2.0)
		_molen.position = Vector2(links + breed - 56.0, tas_y - (6.0 if not _balk else -2.0))
	_kijk.size = Vector2(56, 56)
	_molen.size = Vector2(56, 56)
	_lampje.position = Vector2(r[0] + 58.0, r[1] + 10.0)             # het tikvlak is ruimer dan het rondje
	_lampje.size = Vector2(44, 44)
	_boven[0].position = Vector2(r[0] + 8.0, r[1] + 8.0)
	_boven[1].position = Vector2(size.x - r[2] - 112.0, r[1] + 8.0)
	_boven[2].position = Vector2(size.x - r[2] - 56.0, r[1] + 8.0)
	_kast.position = Vector2(size.x - r[2] - 64.0, r[1] + 64.0)      # onder de knop van de kaart: daar ligt nooit iets overheen
	_zeg_x = links + 78.0
	_zeg_plek()
	_bouw_rij()
	_zeg_vrij()

## De open tas op de rechterbladzij, van onder naar boven: het molentje en het oog, twee rijen vakjes (drie als er meer dan tien dingen in zitten), het maatje, zijn ballon.
func _leg_boek(eind: float) -> void:
	_ruim = true
	_rijen = clampi(ceili(_namen.size() / float(RIJ)), 2, 3)
	var vak := VAK_RUIM if size.x >= RIJ * (VAK_RUIM + 10.0) + 14.0 and _rijen < 3 else VAK
	var breed := RIJ * vak + (RIJ - 1) * (12.0 if vak > VAK else 9.0)
	_vak = Vector2(vak, vak + (12.0 if vak > VAK else 9.0))
	var links := roundf((size.x - breed) * 0.5)
	var hoog := _rijen * _vak.y - (_vak.y - vak)
	_rand_y = roundf((eind - 10.0 - 56.0 - 8.0 - hoog - 22.0) / PX) * PX
	_tas_y = _rand_y + 22.0
	_tas.position = Vector2(0.0, _rand_y)
	_tas.size = Vector2(size.x, size.y - _rand_y)
	_voorkant.position = _tas.position
	_voorkant.size = _tas.size
	_kop.keer = KOP_KEER
	_kop.size = Vector2(72, 80) * KOP_KEER
	_kop.position = Vector2(roundf((size.x - _kop.size.x) * 0.5), _rand_y - _kop.size.y + 12.0)
	_strook.position = Vector2(links, _tas_y - STEEK)
	_strook.size = Vector2(breed, hoog + STEEK)
	_molen.position = Vector2(links, _tas_y + hoog + 6.0)
	_molen.size = Vector2(56, 56)
	_kijk.text = _kijk.text if plaat("knop/oog") == null else ""
	_kijk.size = Vector2(56, 56)
	_kijk.position = Vector2(links + breed - 56.0, _tas_y + hoog + 8.0)
	_lampje.position = Vector2(66.0, 10.0)
	_lampje.size = Vector2(44, 44)
	_boven[0].position = Vector2(16.0, 8.0)                          # links ligt de vouw
	_boven[1].position = Vector2(size.x - 112.0, 8.0)
	_boven[2].position = Vector2(size.x - 56.0, 8.0)
	_kast.position = Vector2(size.x - 72.0, _rand_y - 68.0)         # naast de kop: boven ligt de naam van de plek
	_hoofdstuk.position = Vector2(12.0, 16.0)
	_hoofdstuk.size = Vector2(size.x - 24.0, 104.0)
	_hoofdstuk.tussen = Vector2(_lampje.position.x + 38.0, _boven[1].position.x - 4.0) - Vector2(12.0, 12.0)
	_hoofdstuk.queue_redraw()
	_tas.queue_redraw()
	_kop.queue_redraw()
	_zeg_plek()
	_bouw_rij()
	_zeg_vrij()

## De wereld wil weten tot waar het toneel vrij is.
func _zeg_vrij() -> void:
	var w := _wereld()
	if Hoofd.boek:                                             # er ligt niets over het toneel
		if w != null and w.has_method("zet_vrij"): w.call("zet_vrij", INF)
		_hoofdstuk.visible = not _zeg.visible or _zeg.position.y > _hoofdstuk.position.y + _hoofdstuk.size.y - 8.0      # een heel lange ballon komt tot boven aan de bladzij
	elif w != null and w.has_method("zet_vrij"): w.call("zet_vrij", _rand_y if _balk else INF, _rand_y - 10.0 - _zeg.size.y if _zeg.visible and not _zeg_boven else INF)      # op een laag scherm ligt zijn ballon ook zonder balk over de plaat: de pijlen gaan dan omhoog

## Naast het maatje. Ligt de tas over het toneel heen, dan hangt de naam van de plek (of van een ding) boven in beeld, tussen de knoppen: daar staat niets.
func _zeg_plek() -> void:
	if Hoofd.boek: _zeg.zet_plek(MARGE + 8.0, size.x - 2.0 * MARGE - 8.0, _kop.position.y + 38.0, false, true)
	elif _balk and _zeg_boven: _zeg.zet_plek(_lampje.position.x + 40.0, _boven[1].position.x - _lampje.position.x - 48.0, _boven[0].position.y, true)
	else: _zeg.zet_plek(_zeg_x, minf(size.x - MARGE - _zeg_x, 460.0), _rand_y - 8.0)

# ------------------------------------------------------------------ de tas

func _vol() -> bool:
	return not Hoofd.boek and _namen.size() * STAP - 9.0 > _strook.size.x + 1.0

func _stap() -> float:
	return _vak.y if Hoofd.boek else STAP_VOL if _vol() else STAP

func _max_schuif() -> float:
	return 0.0 if Hoofd.boek else maxf(0.0, _namen.size() * _stap() - (_stap() - VAK) - _strook.size.x)

func _ververs() -> void:
	var nieuw := ""
	var tas := Staat.tas.filter(func(q: String) -> bool: return not q in _leeg)
	for id: String in tas: if not _namen.has(id): nieuw = id
	_namen.assign(tas)
	if hand != "" and not _namen.has(hand): laat_los()
	if _druk.get("wat", "") == "sleep" and not _namen.has(_druk["id"]): _einde_sleep(false)
	if nieuw != "": _schuif = _max_schuif()
	if Hoofd.boek and _rijen != clampi(ceili(_namen.size() / float(RIJ)), 2, 3): _leg()
	else: _bouw_rij()
	if nieuw != "" and not Hoofd.rust: _vakje(nieuw).plof()

func _bouw_rij() -> void:
	if _strook.size.x <= 0.0: return
	var oud := {}
	for v: Vakje in _strook.get_children(): oud[v.id if v.id != "" else "leeg%d" % v.nr] = v
	_schuif = clampf(_schuif, 0.0, _max_schuif())
	var n := maxi(_namen.size(), int((_strook.size.x + 9.0) / STAP)) if not Hoofd.boek else _rijen * RIJ
	for i in n:
		var id := _namen[i] if i < _namen.size() else ""
		var sleutel := id if id != "" else "leeg%d" % i
		var v: Vakje = oud.get(sleutel)
		oud.erase(sleutel)
		if v == null:
			v = Vakje.new()
			v.zet(id, str(_voorwerp(id).get("plaat", id)), str(_voorwerp(id).get("naam", id)))
			_strook.add_child(v)
			v.gui_input.connect(_op_vinger.bind(id))
			if id != "": v.pressed.connect(_op_vakje.bind(id))
		v.nr = i
		v.aan = id != "" and id == hand
		v.size = Vector2(_vak.x, _vak.x)
		v.position = _waar(i)
	for k in oud:
		_strook.remove_child(oud[k])
		oud[k].queue_free()
	_kijk.visible = hand != ""
	_molen.visible = _ruim or hand == ""
	var vrij := clampf(_namen.size() * _stap() - _schuif, 0.0, _strook.size.x - VAK)
	_doel.position = Vector2(_strook.position.x + vrij, _tas_y) if not Hoofd.boek else _strook.position + _waar(mini(_namen.size(), n - 1))
	_doel.size = Vector2(_vak.x, _vak.x)
	_voorkant.queue_redraw()

## Waar vakje nummer i ligt, in de strook.
func _waar(i: int) -> Vector2:
	if Hoofd.boek: return Vector2(roundf((i % RIJ) * _vak.y / PX) * PX, STEEK + roundf((i / RIJ) * _vak.y / PX) * PX)
	return Vector2(roundf((i * _stap() - _schuif) / PX) * PX, STEEK)

func _vakje(id: String) -> Vakje:
	for v: Vakje in _strook.get_children(): if v.id == id: return v
	return null

static func _is_tik(e: InputEvent) -> bool:
	return e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed

func _op_vakje(id: String) -> void:
	if _net_gesleept: return
	var a := aflevering()
	if a != null and a.leest_nog(id):               # een brief: meteen lezen, daar hoeft het kind geen knop voor te zoeken
		laat_los()
		Geluid.speel("tas_open")
		kijk.emit(id)
		return
	if hand == id:
		laat_los()
		Geluid.speel("tas_dicht")
	else: _neem(id)

func _neem(id: String) -> void:
	hand = id
	_bouw_rij()
	Geluid.speel("tas_open")
	_blijft = true
	_zet(str(_voorwerp(id).get("naam", id)), "")
	voorwerp.emit(id)

## Terug in de tas. Gaat vanzelf als het voorwerp gebruikt of weg is.
func laat_los() -> void:
	if hand == "": return
	hand = ""
	_bouw_rij()
	if _blijft: _rust_tekst()
	voorwerp.emit("")

## De vinger op een vakje: opzij schuift de rij, omhoog trek je het voorwerp eruit en sleep je het de wereld in.
func _op_vinger(e: InputEvent, id: String) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_druk = {"id": id, "p": e.global_position, "schuif": _schuif, "wat": ""}
			_net_gesleept = false
		elif not _druk.is_empty():
			var wat: String = _druk["wat"]
			_net_gesleept = wat != ""            # de knop meldt hierna nog dat hij ingedrukt was; dat telt dan niet
			if wat == "sleep": _einde_sleep(true, _naar_mij(e.global_position))
			_druk = {}
	elif e is InputEventMouseMotion and not _druk.is_empty():
		var d: Vector2 = e.global_position - _druk["p"]
		if _druk["wat"] == "":
			if Hoofd.boek and id != "" and d.length() > SLEEP: _begin_sleep(id)
			elif id != "" and d.y < -14.0 and -d.y > absf(d.x) * 0.8: _begin_sleep(id)
			elif absf(d.x) > 10.0 and _max_schuif() > 0.0: _druk["wat"] = "rij"
		if _druk["wat"] == "rij":
			_schuif = _druk["schuif"] - d.x
			_bouw_rij()
		elif _druk["wat"] == "sleep": _hang_aan(_naar_mij(e.global_position))

func _naar_mij(p: Vector2) -> Vector2:
	return p - global_position

func _begin_sleep(id: String) -> void:
	_druk["wat"] = "sleep"
	if hand != id: _neem(id)
	var q := plaat("tas/" + str(_voorwerp(id).get("plaat", id)))
	_zweef.texture = q.tex if q != null else null
	_zweef.size = Vector2(32, 32) * PX
	_zweef.modulate.a = 1.0
	_zweef.show()
	_vakje(id).leeg = true

func _hang_aan(p: Vector2) -> void:
	_zweef.position = p - _zweef.size * 0.5 - Vector2(0.0, 26.0)        # boven je vinger, dan zie je het

## Losgelaten boven een dier of ding: gebruikt. Anders springt het terug in zijn vakje.
func _einde_sleep(mag: bool, p := Vector2.ZERO) -> void:
	var id: String = _druk["id"]
	var w := _wereld()
	if mag and w != null and w.has_method("tik"):
		p += global_position - w.global_position
		for q: Vector2 in [p, p - Vector2(0.0, 26.0)]:
			var v := w.vlakken()
			for naam: String in v:
				if not (naam.begins_with("ding:") or naam.begins_with("dier:")) or not (v[naam] as Rect2).has_point(q): continue
				_zweef.hide()
				if _vakje(id) != null: _vakje(id).leeg = false
				if w.has_method("kies_voorwerp"): w.call("kies_voorwerp", id)
				w.call("tik", q)
				return
	var vak := _vakje(id)
	var af := func() -> void:                             # de rij kan intussen opnieuw gemaakt zijn (laat_los): vraag het vakje dan pas
		_zweef.hide()
		if _vakje(id) != null: _vakje(id).leeg = false
	if Hoofd.rust or vak == null: af.call()
	else:
		var t := create_tween()
		t.tween_property(_zweef, "position", _strook.position + vak.position + (vak.size - _zweef.size) * 0.5, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_callback(af)
	laat_los()

# ------------------------------------------------------------------ het maatje, de tekst en het molentje

## Speelt het verhaal iets voor in de wereld, dan zijn het boekje en de kaart zolang weg. Ze doen dan toch niets, en er vliegt soms iets achter.
func wijk(ja: bool) -> bool:
	if ja == _wijkt or _boven.size() < 3: return false
	_wijkt = ja
	for k: Button in [_boven[1], _boven[2]]:
		if Hoofd.rust: k.modulate.a = 1.0
		else: create_tween().tween_property(k, "modulate:a", 0.0 if ja else 1.0, 0.25)
	return true

## Het hele paneel weg (een groot moment, gesprek met `bios`) of weer terug.
func zet_weg(ja: bool, meteen := false) -> void:
	if _weg != null: _weg.kill()
	_weg = null
	if meteen or Hoofd.rust or visible != ja and modulate.a > 0.99:
		visible = not ja
		modulate.a = 1.0
		return
	show()
	_weg = create_tween()
	_weg.tween_property(self, "modulate:a", 0.0 if ja else 1.0, 0.4 if ja else 0.7)
	if ja: _weg.tween_callback(func() -> void:
		hide()
		modulate.a = 1.0)

## Een ballon van het maatje (`wie` gevuld), of een kaartje met de naam van een ding. "" ruimt op. Het kind leest zelf, dus de tekst blijft staan
## tot de volgende tik (maar altijd lang genoeg om hem te lezen) of tot TEKST_S.
func zet_tekst(tekst: String, wie := "", plaatje := "") -> void:
	_blijft = false
	if tekst == "": _rust_tekst()
	else: _zet(tekst, wie, plaatje)

func tekst() -> String:
	return _zeg.tekst

func _zet(tekst_: String, wie: String, plaatje := "") -> void:
	_zeg_boven = wie == "" and hand == ""
	_zeg_plek()
	_zeg.stil = Hoofd.boek and _blijft and wie == "" and hand == ""      # waar je bent staat al boven aan de bladzij
	_zeg.zet(tekst_, wie != "", plaatje)
	_zeg_vrij()
	_tekst_tot = INF if _blijft else _tijd + TEKST_S
	_tekst_uit = _tijd + 1.5 + tekst_.split(" ").size()
	if wie != "": _knik = 0.9

## Niets te zeggen: het kaartje vertelt waar je bent, of wat je vasthoudt.
func _rust_tekst() -> void:
	_blijft = true
	if hand != "": _zet(str(_voorwerp(hand).get("naam", hand)), "")
	else:
		var hier := str(Platen.plek(Staat.plek).get("naam", "")) if Staat.plek != "" else ""
		_hoofdstuk.naam = Dal.vul(hier)
		_zet(hier, "")

## Het kind las hardop voor: het molentje aan de tas draait, met een noot per woord.
func draai_molentje(noten: int) -> void:
	_molen.draai(noten)

func molentje_draait() -> bool:
	return _molen.vaart > 0.0

## Het maatje weet iets: hij wipt op en neer met een vraagteken. Een tik op hem zet het uit.
func wip_maatje(aan: bool) -> void:
	_wip = aan

## Wat er op is (Aflevering.op): een bundel brieven die allemaal bezorgd zijn heeft geen vakje meer.
func verberg(ids: Array) -> void:
	if ids == _leeg: return
	_leeg = ids
	_ververs()

## Wat er nu rammelt (Aflevering.rammelt).
func rammel(ids: Array) -> void:
	_rammelt = ids
	if ids.is_empty() or not _druk.is_empty() or _max_schuif() <= 0.0: return
	var i := _namen.find(ids[0])
	if i < 0: return
	var x := i * _stap() - _schuif                       # wat je nu nodig hebt mag niet buiten beeld liggen
	if x < 0.0 or x > _strook.size.x - VAK: _schuif_op(x - (_strook.size.x - VAK) * 0.5)

func toon_kast(id := "") -> void:
	if id != "": _kast_van = ["speler" if Kleren.past("speler", id) else "komma", str(Kleren.stuk(id).get("soort", "hoofd"))]
	else:
		_kast_van = ["speler", "hoofd"]
		var aan := Kleren.draagt("speler")
		id = str(aan.get("hoofd", aan.get("hals", "halsdoek")))
	for k in _kast.get_children():
		_kast.remove_child(k)
		k.queue_free()
	var t := TextureRect.new()
	t.texture = Kleren.icoon(id)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.size = Vector2(32, 32) * PX
	t.position = (_kast.size - t.size) * 0.5
	_kast.add_child(t)
	_kast.show()
	_kast_tot = _tijd + KAST_S
	if Hoofd.rust: return
	Geluid.speel("plop")
	_kast.pivot_offset = _kast.size * 0.5
	_kast.scale = Vector2(0.4, 0.4)
	create_tween().tween_property(_kast, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func stand() -> Dictionary:
	return {"rammelt": _rammelt, "hand": hand, "paneel": _zeg.tekst, "wipt": _wip, "molentje": molentje_draait()}

func _input(e: InputEvent) -> void:
	_spel_woord(e)
	if not _blijft and _is_tik(e) and is_visible_in_tree() and Hoofd.nu.blad() == null: _tekst_tot = minf(_tekst_tot, _tekst_uit)

## Een tik op een woord in de ballon van het maatje spelt het, net als in een gesprek, wat er ook achter ligt. De ballon blijft zolang staan. Kon het kind hem al
## uitlezen, dan gaat hij daarna weg: wat erachter ligt (een pijl, een dier) is zo nooit lang bedekt. Naast de woorden is een tik voor de wereld.
func _spel_woord(e: InputEvent) -> void:
	if not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT: return
	var n := _zeg.woord_op(e.position) if is_visible_in_tree() and Hoofd.nu.blad() == null else -1
	if e.pressed: _woord = n
	if _woord < 0: return
	get_viewport().set_input_as_handled()
	if e.pressed: return
	if n == _woord:
		Geluid.zwijg()                                       # het maatje is uitgepraat
		LeesRonde.zeg_woord(self, _zeg.zin, n)
	_woord = -1

func _process(delta: float) -> void:
	if Voorzeg.nu != null and Voorzeg.nu.zin == _zeg.zin:
		_tekst_tot += delta
		_tekst_uit += delta
	var schemer := Color.WHITE if not Hoofd.boek else (Boek.licht[0] as Color).lerp(Color.WHITE, 0.15)      # de tas ligt bij hetzelfde licht als de bladzij
	if _tas.modulate != schemer: for c: Control in [_tas, _voorkant, _strook, _molen]: c.modulate = schemer
	_tijd += delta
	var dek := _balk and _zeg_boven and Hoofd.nu.blad() != null       # praat er iemand, dan komt zijn kop tot boven aan het beeld: niet half over de naam van de plek
	if dek == (_zeg.modulate.a > 0.0): _zeg.modulate.a = 0.0 if dek else 1.0
	_knik = maxf(0.0, _knik - delta)
	if _tijd > _tekst_tot and not Hoofd.rust: _rust_tekst()
	_kop.zet_stand(_tijd, _wip, _knik)
	if _kast.visible and _tijd > _kast_tot and not Hoofd.rust: _kast.hide()
	if _rammelt.is_empty(): return
	var t := fmod(_tijd, RAMMEL_S)
	var schud := roundf(sin(t * 50.0)) if t < 0.5 else 0.0                   # het maatje kijkt ernaar en knikt
	if schud != 0.0: _knik = maxf(_knik, 0.3)
	for id in _rammelt: if _vakje(id) != null: _vakje(id).schud = schud

# ------------------------------------------------------------------ tekenen

func _teken_tas() -> void:
	var b := _tas.size.x
	var h := _tas.size.y
	var s := 0.0 if _ruim else 4.0
	_tas.draw_rect(Rect2(0, 0, b, h), Stijl.RAND)
	_tas.draw_rect(Rect2(0, 2.0 * PX, b, h), DOEK)
	# het weefsel van de stof
	var rij := 0
	var y := 14.0 * PX
	while y < h:
		var x := (3.0 + (rij % 2) * 6.0) * PX
		while x < b:
			_tas.draw_rect(Rect2(x, y, 2.0 * PX, PX), DOEK_DONKER.lerp(DOEK, 0.72))
			x += 12.0 * PX
		y += 5.0 * PX
		rij += 1
	if not _ruim: return
	# onder de vakjes: een naad, en in het midden een klaverblad
	var ny := roundf((_tas_y - _rand_y + VAK + 9.0 if not Hoofd.boek else _strook.position.y + _strook.size.y - _rand_y + 5.0) / PX) * PX
	if h - ny < 60.0: return
	var m := Vector2(roundf(b * 0.5 / PX), roundf((ny + 28.0) / PX) + s) * PX
	# een geborduurd klaverblad in de kleur van de stof: het hoort bij de tas en lijkt niet op een knop
	for q: Vector2 in [Vector2(-9, -10), Vector2(1, -10), Vector2(-9, -1), Vector2(1, -1)]:
		PixelVak._vorm(_tas.get_canvas_item(), Rect2(m + q * PX, Vector2(8, 8) * PX), DOEK_DONKER.lerp(DOEK, 0.35), 2)
		PixelVak._vorm(_tas.get_canvas_item(), Rect2(m + (q + Vector2(1, 1)) * PX, Vector2(6, 6) * PX), DOEK.lerp(DOEK_DONKER, 0.25), 2)
	_tas.draw_rect(Rect2(m + Vector2(-1, 6) * PX, Vector2(2, 6) * PX), DOEK_DONKER.lerp(DOEK, 0.35))
	var voet := ny + 74.0
	while voet < h:
		stiksel(_tas, Vector2(5.0 * PX, roundf(voet / PX) * PX), b - 10.0 * PX, DOEK_DONKER)
		voet += 46.0

## Een tik op de stof van de tas kietelt het maatje: hij woont erin.
func _op_tas(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed): return
	var p: Vector2 = e.position + _tas.position
	if _max_schuif() > 0.0 and p.y > _strook.position.y and p.y < _strook.position.y + _strook.size.y + 6.0:      # op het pijltje: de rij schuift op
		for kant: float in [-1.0, 1.0]:
			var rand := _strook.position.x if kant < 0.0 else _strook.position.x + _strook.size.x
			if (p.x - rand) * kant > 0.0 and (p.x - rand) * kant < 26.0:
				_schuif_op(kant * 2.0 * _stap())
				return
	_knik = 0.9
	Geluid.speel("giechel")

func _schuif_op(af: float) -> void:
	var naar := clampf(_schuif + af, 0.0, _max_schuif())
	if is_equal_approx(naar, _schuif): return
	Geluid.speel("zoef")
	var zet := func(w: float) -> void:
		_schuif = w
		_bouw_rij()
	if Hoofd.rust: zet.call(naar)
	else: create_tween().tween_method(zet, _schuif, naar, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## De omgeslagen rand van de tas; het maatje zit erachter.
func _teken_voorkant() -> void:
	var b := _voorkant.size.x
	var d := 7.0 if _ruim else 5.0
	_voorkant.draw_rect(Rect2(0, 0, b, 2.0 * PX), Stijl.RAND)
	_voorkant.draw_rect(Rect2(0, 2.0 * PX, b, d * PX), DOEK_LICHT)
	_voorkant.draw_rect(Rect2(0, 2.0 * PX, b, PX), Color("fae8cf"))
	_voorkant.draw_rect(Rect2(0, (2.0 + d) * PX, b, PX), DOEK_DONKER)
	stiksel(_voorkant, Vector2(3, 1.0 + ceilf(d * 0.5)) * PX, b, DOEK_DONKER)
	if _max_schuif() > 0.0:                      # er zit meer in de tas dan je ziet
		var y := _strook.position.y - _rand_y + STEEK + VAK * 0.5
		for kant in 2:
			if (kant == 0 and _schuif < 2.0) or (kant == 1 and _schuif > _max_schuif() - 2.0): continue
			var x := _strook.position.x - 9.0 if kant == 0 else _strook.position.x + _strook.size.x + 2.0
			for i in 6: _voorkant.draw_rect(Rect2(x + (i if kant == 1 else 5 - i) * PX, y - (6 - i) * PX, PX, (12 - 2 * i) * PX), Stijl.RAND)

## Een vakje van de tas. Wat erin zit steekt er een stukje boven uit; wat je pakt komt eruit.
class Vakje extends Button:
	var id := ""
	var nr := 0
	var plaat_ := ""
	var schud := 0.0:                   ## kunstpixels opzij: het rammelt
		set(w):
			if w == schud: return
			schud = w
			queue_redraw()
	var leeg := false:                  ## het hangt aan je vinger
		set(w):
			leeg = w
			queue_redraw()
	var aan := false:
		set(w):
			if w != aan:
				aan = w
				_naar(1.0 if w else 0.0)
	var _op := 0.0:
		set(w):
			_op = w
			queue_redraw()
	var _t: Tween

	func _init() -> void:
		for s: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
		focus_mode = Control.FOCUS_NONE

	func zet(id_: String, plaat__: String, naam: String) -> void:
		id = id_
		plaat_ = plaat__
		disabled = id == ""
		tooltip_text = ""
		if id != "":
			name = "tas_" + id
			if Paneel.plaat("tas/" + plaat_) == null: set_meta("naam", naam)

	func _naar(w: float) -> void:
		if _t != null: _t.kill()
		if Hoofd.rust or not is_inside_tree():
			_op = w
			return
		_t = create_tween()
		_t.tween_property(self, "_op", w, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	## Er valt net iets in.
	func plof() -> void:
		_op = 0.9
		_t = create_tween()
		_t.tween_property(self, "_op", 0.0, 0.32).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var ci := get_canvas_item()
		var r := Rect2(Vector2.ZERO, size)
		var binnen := r.grow(-2.0 * PX)
		PixelVak._vorm(ci, r, Stijl.RAND, 4)
		PixelVak._vorm(ci, binnen, Stijl.GEEL if aan else BINNEN, 3)
		if not aan: PixelVak._vorm(ci, Rect2(binnen.position, Vector2(binnen.size.x, 6.0 * PX)), BINNEN.lerp(Stijl.RAND, 0.45), 3)
		var omhoog := roundf(_op * (STEEK - 3.0) / PX) * PX
		if id != "" and not leeg:
			var m := Vector2(size.x * 0.5 + schud * PX, size.y * 0.5 - 3.0 * PX - omhoog)
			if not Paneel.teken(self, "tas/" + plaat_, m):
				draw_string(Stijl.KNOP, Vector2(4.0, m.y + 6.0), str(get_meta("naam", id)).get_slice(" ", 1).left(6), HORIZONTAL_ALIGNMENT_CENTER, size.x - 8.0, 14, Stijl.INKT if aan else Stijl.PAPIER)
		# de voorkant van het vakje, met een stiksel; wat erin zit staat erachter
		var h := 11.0 * PX
		var v := Rect2(binnen.position.x, binnen.end.y - h, binnen.size.x, h)
		PixelVak._vorm(ci, v.grow_individual(0, 0, 0, 0), DOEK_LICHT if not aan else Color("fff3cf"), 2)
		draw_rect(Rect2(v.position + Vector2(2.0 * PX, -PX), Vector2(v.size.x - 4.0 * PX, PX)), Stijl.RAND)
		draw_rect(Rect2(v.position.x + 2.0 * PX, v.end.y - 2.0 * PX, v.size.x - 4.0 * PX, PX), DOEK_DONKER)
		Paneel.stiksel(self, v.position + Vector2(4, 2) * PX, v.size.x - 7.0 * PX, DOEK_DONKER)

## Het maatje kijkt over de rand van de tas; hij is de knop voor een hint.
class Kop extends Button:
	var wie := "komma"
	var keer := 1.0:                    ## zoveel keer zo groot
		set(w):
			keer = w
			queue_redraw()
	var _beeld := 0
	var _y := 0.0
	var _wipt := false

	func _init() -> void:
		for s: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
		focus_mode = Control.FOCUS_NONE

	func zet_stand(tijd: float, wipt: bool, knik: float) -> void:
		var b := 3 if wipt or button_pressed else 1 if fmod(tijd, 4.3) < 0.13 else 0
		var y := 0.0
		if wipt: y = absf(sin(tijd * 5.0)) * 6.0 if fmod(tijd, 2.4) < 1.26 else 0.0
		elif knik > 0.0: y = 2.0 if fmod(knik, 0.3) > 0.15 else 0.0
		elif fmod(tijd, 2.8) > 2.0: y = 1.0
		y = roundf(y)
		if b == _beeld and y == _y and wipt == _wipt: return
		_beeld = b
		_y = y
		_wipt = wipt
		queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(keer, keer))
		var maat := size / keer
		var voet := Vector2(maat.x * 0.5, maat.y - (0.0 if button_pressed else 1.0) - _y * PX)
		var q := Paneel.plaat("kop/%s#%d" % [wie, _beeld])
		if q == null:                            # nog geen kop: het portret, tot aan zijn kin
			var p := Platen.portret("muis", "blij" if _wipt else "neutraal", 0, wie)
			if p == null: return
			draw_texture_rect_region(p.tex.atlas, Rect2(0, maat.y - 78.0 - _y * PX, 72, 79.0), p.tex.region)
		else: draw_texture_rect(q.tex, Rect2(((voet - Vector2(q.maat().x * 0.5, q.maat().y) * PX) / PX).round() * PX, q.maat() * PX), false)
		if _wipt and not Paneel.teken(self, "vraagteken", Vector2(maat.x - 8.0, 6.0 - _y * PX)):
			draw_string(Stijl.KNOP, Vector2(maat.x - 18.0, 20.0 - _y * PX), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Stijl.INKT)

## Boven aan de rechterbladzij van het boek: een plaatje van het jaargetijde tussen de knoppen, en daaronder waar je bent. Zo begint een hoofdstuk.
class Hoofdstuk extends Control:
	var tussen := Vector2(100.0, 250.0)  ## van waar tot waar er naast de knoppen plaats is voor het plaatje
	var naam := "":
		set(w):
			if naam != w: queue_redraw()
			naam = w
	var _licht: Array = []

	func _process(_delta: float) -> void:
		if _licht == [Boek.licht, Platen.jaar]: return
		_licht = [Boek.licht, Platen.jaar]
		queue_redraw()

	func _draw() -> void:
		if naam == "": return
		Boek.ornament(self, Vector2(size.x * 0.5, 16.0), mini(22, int((minf(size.x * 0.5 - tussen.x, tussen.y - size.x * 0.5) - 18.0 * PX) / PX)))
		var maat := 28
		while maat > 20 and Stijl.KNOP.get_string_size(naam, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > size.x - 16.0: maat -= 1
		draw_string(Stijl.KNOP, Vector2(0.0, 78.0), naam, HORIZONTAL_ALIGNMENT_CENTER, size.x, maat, Stijl.INKT)

## Het tekstvak naast het maatje: zijn ballon, of een kaartje aan een touwtje met een naam erop. Groeit omhoog.
class Zegvak extends Control:
	var tekst := ""
	var plaatje := ""                    ## rechts in de ballon, uit beeld/gemeen
	var _ballon := false
	var _in := Vector2.ZERO
	var _x := 0.0
	var _breed := 256.0
	var _onder := 0.0
	var _h := 0.0
	var _hangt := false                  ## `onder` is de bovenkant, en het staat in het midden van `breed`
	var _erboven := false                ## het hangt boven de kop van het maatje, in het midden, en de punt wijst omlaag
	var stil := false                    ## het staat er wel, maar is niet te zien
	var zin := LeesZin.new()             ## wat het maatje zegt; de naam op een kaartje tekenen we zelf

	func _init() -> void:
		add_child(zin)
		zin.add_to_group("woorden")

	## Het woord van de ballon onder dit punt op het scherm, of -1.
	func woord_op(punt: Vector2) -> int:
		return zin.woord_op(punt - zin.global_position) if zin.is_visible_in_tree() and get_global_rect().has_point(punt) else -1

	func zet_plek(x: float, breed: float, onder: float, hangt := false, erboven := false) -> void:
		_hangt = hangt
		_erboven = erboven
		_x = x
		_breed = breed
		_onder = onder
		_leg()

	func zet(tekst_: String, ballon: bool, plaatje_ := "") -> void:
		var nieuw := tekst_ != tekst or ballon != _ballon
		tekst = tekst_
		plaatje = plaatje_ if Paneel.plaat(plaatje_) != null else ""
		_ballon = ballon
		_leg()
		if nieuw and tekst != "" and is_inside_tree() and not Hoofd.rust:
			modulate.a = 0.0
			var y := position.y
			position.y = y + 6.0
			var t := create_tween().set_parallel()
			t.tween_property(self, "modulate:a", 1.0, 0.1)
			t.tween_property(self, "position:y", y, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _leg() -> void:
		visible = tekst != "" and not stil
		if tekst == "": return
		var maat := Stijl.maat_dier()
		_in = Vector2(16.0, 7.0) if _ballon else Vector2(28.0, 6.0)
		var naast := _naast()
		zin.visible = _ballon
		if _ballon:
			if zin.zin != tekst: zin.zet(tekst, maat)
			var vol := minf(_breed, LeesZin.breedte(tekst, maat) + 1.0 + _in.x + 12.0 + naast)
			var hoog := LeesZin.hoogte(tekst, maat, vol - _in.x - 12.0 - naast)
			_h = maxf(44.0 if naast == 0.0 else 56.0, hoog + _in.y * 2.0)
			size = Vector2(vol, _h)
			position = Vector2(_x, _onder - _h) if not _erboven else Vector2(roundf(_x + (_breed - vol) * 0.5), _onder - _h - 8.0 * PX)
			zin.position = Vector2(_in.x, roundf((_h - hoog) * 0.5) - 1.0)
			zin.size = Vector2(vol - _in.x - 12.0 - naast, hoog)
			queue_redraw()
			return
		var b := minf(_breed, ceilf(Stijl.LEES.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x) + _in.x + 15.0 + naast)
		_h = maxf(44.0 if naast == 0.0 else 56.0, ceilf(Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, b - _in.x - 12.0 - naast, maat).y) + _in.y * 2.0)
		size = Vector2(b, _h)
		position = Vector2(_x, _onder - _h - (0.0 if _ballon else 6.0)) if not _hangt and not _erboven else Vector2(roundf(_x + (_breed - b) * 0.5), _onder - (_h if _erboven else 0.0))
		queue_redraw()

	## Zo breed is het plaatje.
	func _naast() -> float:
		return Paneel.plaat(plaatje).maat().x * PX + 4.0 if plaatje != "" else 0.0

	func _draw() -> void:
		var ci := get_canvas_item()
		var r := Rect2(Vector2.ZERO, size)
		PixelVak._vorm(ci, r, Stijl.RAND, 4)
		PixelVak._vorm(ci, r.grow(-2.0 * PX), Stijl.PAPIER, 3)
		if plaatje != "": Paneel.teken(self, plaatje, Vector2(size.x - _naast() * 0.5 - 8.0, size.y * 0.5))
		if _ballon and _erboven:                 # de punt wijst omlaag, naar zijn kop
			var m := roundf((_x + _breed * 0.5 - position.x) / PX) * PX
			for i in 8: draw_rect(Rect2(m - (8 - i) * PX, size.y + (i - 2) * PX, (16 - 2 * i) * PX, PX), Stijl.RAND)
			for i in 7: draw_rect(Rect2(m - (6 - i) * PX, size.y + (i - 2) * PX, (12 - 2 * i) * PX, PX), Stijl.PAPIER)
		elif _ballon:                            # de punt wijst naar het maatje, links onder
			for i in 7:
				var x := (1.0 - i) * PX
				draw_rect(Rect2(x, size.y - 27.0 - (7 - i) * PX, PX, (14 - 2 * i) * PX), Stijl.RAND)
				if i < 6: draw_rect(Rect2(x, size.y - 27.0 - (5 - i) * PX, PX, maxf(0.0, 10 - 2 * i) * PX), Stijl.PAPIER)
		else:                                    # een gaatje en een touwtje
			var g := Vector2(8.0, roundf(size.y * 0.5 / PX)) * PX
			for q: Rect2 in [Rect2(-2, -2, 4, 4)]: draw_rect(Rect2(g + q.position * PX, q.size * PX), Stijl.RAND)
			draw_rect(Rect2(g - Vector2(PX, PX), Vector2(2, 2) * PX), DOEK_DONKER)
			for i in 10: draw_rect(Rect2(g + Vector2(-2.0 - i, roundf(i * i * 0.06)) * PX, Vector2(PX, 2.0 * PX)), DOEK_DONKER.lerp(Stijl.RAND, 0.35))
		if _ballon: return
		var h := Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, size.x - _in.x - 12.0 - _naast(), Stijl.maat_dier()).y
		draw_multiline_string(Stijl.LEES, Vector2(_in.x, (_h - h) * 0.5 + Stijl.LEES.get_ascent(Stijl.maat_dier()) - 1.0), tekst, HORIZONTAL_ALIGNMENT_LEFT,
			size.x - _in.x - 12.0 - _naast(), Stijl.maat_dier(), -1, Stijl.INKT)

## Het windmolentje dat aan de tas geprikt zit. Er staat geen wind; alleen de stem van het kind laat het draaien.
class Molentje extends Control:
	var vaart := 0.0                    ## s dat het nog draait
	var _hoek := 0.0
	var _noten: Array[Vector3] = []     ## x, y, leeftijd
	var _nog := 0
	var _volgende := 0.0

	func _init() -> void:
		set_process(false)

	func draai(noten: int) -> void:
		vaart = 1.4 + 0.22 * noten
		_nog = mini(noten, 12)
		_volgende = 0.0
		set_process(true)
		queue_redraw()

	func _process(delta: float) -> void:
		vaart = maxf(0.0, vaart - delta)
		_hoek += delta * 26.0 * clampf(vaart / 1.4, 0.0, 1.0)
		_volgende -= delta
		if _nog > 0 and _volgende <= 0.0:
			_nog -= 1
			_volgende = 0.2
			_noten.append(Vector3(randf_range(10.0, 46.0), 8.0, 0.0))
		for i in range(_noten.size() - 1, -1, -1):
			_noten[i] += Vector3(sin(_noten[i].z * 6.0) * 14.0 * delta, -34.0 * delta, delta)
			if _noten[i].z > 1.2: _noten.remove_at(i)
		if vaart <= 0.0 and _noten.is_empty(): set_process(false)
		queue_redraw()

	func _draw() -> void:
		var k := int(_hoek) % 4
		if not Paneel.teken(self, "molentje#%d" % k, size * 0.5):
			draw_rect(Rect2(26, 24, 4, 32), DOEK_DONKER.lerp(Stijl.RAND, 0.4))
			for i in 4:
				var h := TAU * (i / 4.0 + k / 16.0)
				var p := func(a: float, s: float) -> Vector2: return Vector2(28, 24) + Vector2.from_angle(h + a) * s
				draw_colored_polygon(PackedVector2Array([Vector2(28, 24), p.call(0.0, 23.0), p.call(0.7, 14.0)]), Stijl.ROZE if i % 2 == 0 else Stijl.GEEL)
		for n in _noten: Paneel.teken(self, "deeltje/noot#%d" % mini(2, int(n.z / 0.4)), Vector2(n.x, n.y), Color(1, 1, 1, clampf((1.2 - n.z) * 3.0, 0.0, 1.0)))

## Kan het oor luisteren? Een oor, een bleek oor met een vraagteken als het niet gaat (een handje als er getikt mag worden), of een draaiend rondje tijdens het laden.
class Lampje extends Control:
	var _tijd := 0.0
	var _was := ""

	func _process(delta: float) -> void:
		_tijd += delta
		var nu := _wat()
		if nu != _was:
			_was = nu
			queue_redraw()

	## "oor", "doof", "hand" of "laadt"
	func wat() -> String:
		return _wat().get_slice("#", 0)

	func _wat() -> String:
		if Oor.nu == "geen" or Oor.liever_tikken(): return "hand" if Oor.tikken_mag else "doof"
		return "laadt#%d" % (int(_tijd * 6.0) % 4) if Oor.nu in ["laadt", "uit"] else "oor"

	func _draw() -> void:
		var ci := get_canvas_item()
		var rond := Rect2(2.0, 8.0, 28.0, 28.0)
		PixelVak._vorm(ci, rond, Color(Stijl.RAND, 0.8), 5)
		PixelVak._vorm(ci, rond.grow(-PX), Stijl.PAPIER, 4)
		var w := _wat()
		if w == "doof":
			Paneel.teken(self, "klein/oor", rond.get_center(), Color(1, 1, 1, 0.35))
			draw_string(Stijl.KNOP, Vector2(rond.position.x, rond.get_center().y + 8.0), "?", HORIZONTAL_ALIGNMENT_CENTER, rond.size.x, 22, Stijl.INKT)
			return
		if Paneel.teken(self, "klein/" + w, rond.get_center()): return
		if w.begins_with("laadt"):
			for i in 4: draw_rect(Rect2(rond.get_center() + Vector2.from_angle(TAU * i / 4.0) * 7.0 - Vector2(2, 2), Vector2(4, 4)), Color(Stijl.RAND, 1.0 if i == int(w.right(1)) else 0.3))
		else: draw_rect(Rect2(rond.get_center() - Vector2(4, 4), Vector2(8, 8)), Stijl.GROEN if w == "oor" else Stijl.GEEL)
