# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/gesprek/gesprek.gd"
## Zelf lezen: het kind leest een bord, briefje, steen, koek, vlag, lied of raadsel voor aan het maatje. De regels zijn samen een tekst;
## het kind leest ze achter elkaar, het oor luistert door. Een tik op een woord spelt het. Mag er getikt worden (Oor.tikken_mag), dan zonder oor een tik per regel.
##   begin({"id": "feestbord", "soort": "bord", "titel": "Het bord op de markt",
##          "regels": [[stem, tekst] of {"id", "tekst"} of tekst, ...], "voor": [regel, ...], "na": [regel, ...], "wie": "komma"})
##   klaar({"hoe": ["gelezen" | "getikt" | "vanzelf", per regel]})        {} als het kind weggaat voor alles gelezen is
## Een stuk uit "leesdingen" van een aflevering past hier zo in.
## Het lied is anders: een laag blad zonder dier en zonder schaduw, zodat de molen in beeld blijft en meewaait terwijl het kind leest. Daar
## leest het kind eerst de ballon uit (Verder), en gaat die dan weg.

## Aflevering 2 en verder (MOTOR.md 10) heeft erbij, allemaal gewoon velden:
##   "laag": true          net als het lied: een laag blad, de wereld blijft in beeld
##   "soort": "donker"     een donker blad met een snoer lampjes: elk woord doet er een aan (een tik per woord)
##   "naam": "Stoer"      onder de regels heeft iemand zelf zijn naam gezet, scheef, met potlood; niet om te lezen
##   "soort": "rug"        jij zit met je rug naar iemand toe; "nadert": {"figuur", "plaat", "speler", "zin"?, "van"?, "tot"?, "stappen"?}: per regel komt hij
##                         dichterbij en wordt het lichter; een tik op hem en hij staat stil. Loopt hij over een paar bladen heen, dan zegt "van" en "tot" welk stuk
##                         van de "stappen" hij op dit blad doet
##   "soort": "steenrij"   een mat met drie stenen per regel: drie woorden, en een gelezen woord licht op zijn steen op
##   "soort": "zak"        ligt ook op een laag blad op zijn eigen plaat: de zak; "hoorn" net zo
##   "steen": "laatste"    het laatste woord staat op een losse steen      "ijs": "laatste"   na het laatste woord staat er nog een, onder het ijs
##   "leeg": "eerste"      boven de regels staat een krasje
##   "blijft": 2000        ms dat het blad met de gelezen regels nog blijft liggen: bij een laag blad ziet het kind dan rustig wat er boven gebeurt
##   "per_regel": [G[], ...]   wat er gebeurt als een regel uit is; de regie doet het (Verhaal.regel_af)

const PER_KEER := 4                 ## meer regels passen niet op een bord
## In een verhaal van groep 5 (Stijl.niveau) mag een brief of bord tot acht regels hebben, en zijn de zinnen langer. Dan ligt hij op een paar bladen, elk een eigen beurt; is een blad
## uit, dan slaat het om. Hoeveel er op een blad past rekent _verdeel() uit; het verhaal merkt er niets van, `hoe` en `per_regel` tellen gewoon door.
const BLADEREN := ["bord", "brief", "brief_nat", "steen", "vlag", "korf", "pot", "koek", "hoorn"]
const HOOGSTENS := 8
const WOORDEN := 45                 ## meer woorden dan zoveel leest een langzaam kind niet in een beurt (LeesRonde.MAX_LANGST)

var _na: Array = []
var _blad: Control                  ## de regels, met wat eromheen hoort
var _hoe := []
var _teksten: Array = []
var _lied := false                  ## een laag blad; heet zo naar het eerste
var _waait := false                 ## het windlied van aflevering 1: elke regel geeft wind
var _soort := "bord"
var _blijft := 0.0
var _per_regel := []
var _snoer: Snoer
var _rug: Rug
var _nadert := {}
const NAAM_HOOG := 16.0
var _meteen := false                       ## `meteen`: niemand vraagt eerst wat er staat, het kind is meteen aan de beurt; wie net praatte (`bij`) blijft in beeld. Voor een regel van het kind midden in een gesprek
var _luisteraar := ""
var _gepast := Vector2.ZERO          ## voor deze maat van het scherm is het bord zo groot
var _ballon_hoog := 0.0
var _g := {}
var _stemmen := []
var _bladen: Array[Vector2i] = []   ## per blad: de eerste regel, en de eerste van het volgende
var _nr := 0
var _schuif := 0.0                  ## zo ver ligt het nieuwe blad nog naast zijn plaats

func _lees_in(g: Dictionary) -> void:
	if g.has("figuren"): PratendPortret.figuren.merge(g["figuren"], true)
	for r in g.get("regels", []):
		_stemmen.append(str(r[0]) if r is Array and r.size() > 1 else str(r.get("id", "")) if r is Dictionary else "")
		_teksten.append(str(r[1]) if r is Array and r.size() > 1 else str(r.get("tekst", "")) if r is Dictionary else str(r))
	_g = g
	_soort = str(g.get("soort", "bord"))
	_waait = _soort == "lied" and (Verhaal.nu == null or Verhaal.nu.afl == null or Verhaal.nu.afl.formaat() == 1)
	_lied = _soort == "lied" or bool(g.get("laag", false))
	var hoogst := HOOGSTENS if _bladert() else PER_KEER
	if _teksten.size() > hoogst:
		push_warning("leesding: %d regels, er passen er %d" % [_teksten.size(), hoogst])
		_teksten.resize(hoogst)
	var wie := str(g.get("wie", ""))
	if wie == "": for f: String in PratendPortret.figuren: if _is_maatje(f): wie = f
	if wie == "": wie = "muis"
	_luisteraar = wie
	var voor: Array = g.get("voor", [])
	_meteen = bool(g.get("meteen", false)) and voor.is_empty()
	if voor.is_empty() and not _meteen:
		var z := LeesRonde.vaste("leesvoor")
		voor = [[z[0], z[1] if z[1] != "" else wie, z[2], z[3]]]
	_na = g.get("na", [])
	super._lees_in({"zeg": voor, "met": str(g.get("bij", wie)) if _meteen else wie})
	_per_regel = g.get("per_regel", [])
	_blijft = float(g.get("blijft", 0.0)) / 1000.0
	for r in _regels: _ballon_hoog = maxf(_ballon_hoog, SpreekBallon.hoogte(r["tekst"], _kolombreed()))
	if _bladert() and _teksten.size() > 1:
		for z: Array in LeesRonde.vast.get("verder", LeesRonde.VAST["verder"]): _ballon_hoog = maxf(_ballon_hoog, SpreekBallon.hoogte(str(z[3]), _kolombreed()))
	_bladen = _verdeel()
	_maak_blad(0)

func _bladert() -> bool:
	return Stijl.niveau != "E4" and not _lied and _soort in BLADEREN

## De ronde en het bord voor een blad: bij een gewoon leesding is dat er een.
func _maak_blad(nr: int) -> void:
	var g := _g
	var van := _bladen[nr].x
	var laatst := nr == _bladen.size() - 1
	var teksten := _teksten.slice(van, _bladen[nr].y)
	_nr = nr
	ronde = LeesRonde.new()
	ronde.stemmen = _stemmen.slice(van, _bladen[nr].y)
	ronde.maak(teksten, true)
	ronde.regel.connect(func(n: int) -> void: if van + n < _per_regel.size() and Verhaal.nu != null: Verhaal.nu.regel_af(_per_regel[van + n]))
	var laatste: LeesZin = ronde.kaarten.get_child(-1).zin if not teksten.is_empty() and laatst else null
	if str(g.get("steen", "")) == "laatste" and laatste != null: laatste.steen = laatste.get_child_count() - 1
	if str(g.get("ijs", "")) == "laatste" and laatste != null: laatste.ijs = true
	_blad = ronde.kaarten
	if _soort == "donker":
		ronde.per_woord = true
		for k: LeesKaart in ronde.kaarten.get_children(): k.zet_donker()
		_snoer = Snoer.new()
		_snoer.zet(teksten)
		ronde.woord.connect(_snoer.aan)
		_blad = VBoxContainer.new()
		_blad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_blad.add_theme_constant_override("separation", 0)
		_blad.add_child(_snoer)
		_blad.add_child(ronde.kaarten)
	if _soort == "rug":
		_nadert = g.get("nadert", {})
		_rug = Rug.new()
		_rug.zet(_nadert, teksten.size())
		ronde.regel.connect(func(n: int) -> void: _rug.stap(n + 1))
	if not _lied: _bord = LeesBord.maak(_soort, str(g.get("titel", "")), _blad, teksten, Snoer.HOOG if _snoer != null else 0.0, str(g.get("leeg", "")) == "eerste" and nr == 0)
	if _bord != null and g.has("naam") and laatst: (_bord as LeesBord).zet_naam(str(g["naam"]))
	if _bord != null:
		(_bord as LeesBord).blad = nr
		(_bord as LeesBord).bladen = _bladen.size()
		_pas_bord()
	elif _soort in ["zak", "hoorn"]:
		_blad = LeesBord.maak(_soort, "", _blad, teksten)
		_blad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER      # op een tablet is het vel breder dan de plaat
		_pas_bord()
	elif _snoer != null:                 # laag en donker: een donker vlak in het vel
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", PixelVak.maak(Color("4a4468"), Stijl.RAND, Vector2(8, 4), 0))
		p.add_child(_blad)
		_blad = p

## Hoeveel hoogte is er voor het bord, met daaronder wie er praat en de knoppen?
func _ruimte() -> float:
	return veilig().size.y - LeesRonde.strook_hoogte() - 2.0 * MARGE - 30.0 - _ballon_hoog

## Welke regels komen samen op een blad? Zo weinig bladen als kan, en dan zo gelijk mogelijk verdeeld: niet een los zinnetje op het laatste.
func _verdeel() -> Array[Vector2i]:
	var n := _teksten.size()
	var heel_: Array[Vector2i] = [Vector2i(0, n)]
	if not _bladert() or n < 2: return heel_
	for aantal in range(1, n + 1):
		var uit := _knip(0, aantal)
		if not uit.is_empty():
			var bladen: Array[Vector2i] = []
			bladen.assign(uit[1])
			return bladen
	var los: Array[Vector2i] = []
	for i in n: los.append(Vector2i(i, i + 1))
	return los

## De gelijkste verdeling van de regels vanaf `van` over `aantal` bladen: [hoe scheef (de som van de kwadraten van de hoogten), [Vector2i, ...]], of [] als het niet past.
func _knip(van: int, aantal: int) -> Array:
	var n := _teksten.size()
	var beste := []
	for tot in range(van + 1, n - aantal + 2):
		if aantal == 1 and tot < n: continue
		var h := _hoog(van, tot)
		if h == INF: continue
		var rest := [0.0, []] if aantal == 1 else _knip(tot, aantal - 1)
		if rest.is_empty(): continue
		if beste.is_empty() or h * h + rest[0] < beste[0]: beste = [h * h + rest[0], [Vector2i(van, tot)] + rest[1]]
	return beste

## Zo hoog is de tekst van deze regels; INF = dat past niet op een blad.
func _hoog(van: int, tot: int) -> float:
	var t := _teksten.slice(van, tot)
	if t.size() > PER_KEER or t.size() > 1 and " ".join(t).split(" ").size() > WOORDEN: return INF
	if LeesBord.hoogte_van(_soort, str(_g.get("titel", "")), t, Stijl.maat_kind()) > _ruimte(): return INF
	var h := 0.0
	for z: String in t: h += LeesKaart.hoogte(z, LeesBord.tekstbreed(_soort), true, Stijl.maat_kind())
	return h

## Tot hier komt het bord. Bij een paar bladen telt het volste: dan is er ook daar plaats voor wie er praat, en blijft hij bij het omslaan even groot.
func _boven() -> float: return super() + _meer_blad()

## Zo hoog wordt het hoogste blad van een lange brief: dan hangt elk blad even hoog, en staat het dier er nooit voor.
func _bord_hoog() -> float: return super() + _meer_blad()

## Zoveel hoger dan dit blad is het hoogste.
func _meer_blad() -> float:
	if _bord == null or _bladen.size() < 2: return 0.0
	var hoog := _bladen.map(func(b: Vector2i) -> float: return LeesBord.hoogte_van(_soort, str(_g.get("titel", "")), _teksten.slice(b.x, b.y), Stijl.maat_kind()))
	if not is_finite(hoog.max()): return 0.0               # een regel die op geen enkel bord past: dat keurt toets_e4.mjs weg
	return maxf(0.0, hoog.max() - hoog[_nr]) * (_bord as LeesBord).px / PixelVak.PX

## Zo groot als het bord hier mag zijn: op een tablet groter, op een laag scherm met kleinere letters.
func _pas_bord() -> void:
	_gepast = size
	if _bord == null:                    # de zak en de hoorn, op een laag blad
		if _blad is LeesBord: (_blad as LeesBord).groei(heel(_kolombreed() / SMAL) if ruim() else 1.0, veilig().size.y * 0.5)
		return
	var ruimte := _ruimte()
	(_bord as LeesBord).herstel()
	(_bord as LeesBord).groei(heel(_kolombreed() / SMAL) if ruim() else 1.0, ruimte - (90.0 if _rug == null else 150.0))
	(_bord as LeesBord).krimp(ruimte)

func _op_maat() -> void:
	if Hoofd.boek and _portretten.is_empty() and _rug == null:      # rechtop begonnen en nu gedraaid, of er praatte net niemand: op de lege bladzij luistert het maatje
		for r in _regels: _portret(r["wie"], r["gevoel"])
		if _portretten.is_empty(): _portret(_met if _met != "" else _luisteraar, _gewoon(_met))
	if _lied:                            # in het boek is het vel hoger: dan hangt de tekst er midden in
		_blad.size_flags_vertical = Control.SIZE_SHRINK_END if not Hoofd.boek else Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		_blad.size_flags_stretch_ratio = 1.0 if not Hoofd.boek else 100.0
	if _gepast != size: _pas_bord()      # gedraaid. Voor de rest: het gesprek kiest daarna hoe groot het dier is, en de letters van een laag blad
	super()

func _na_draaien() -> void:
	_gepast = Vector2.ZERO
	super()

func _bouw() -> void:
	super._bouw()
	if _meteen and _met != "" and _soort != "rug": super._portret(_met, "blij")
	_weg.name = "dicht"
	_sluit_aan()
	if _rug != null:
		_alles.add_child(_rug)
		_alles.move_child(_rug, _kolom.get_index())
		if _nadert.has("zin"): _rug.geraakt.connect(func() -> void: if fase in ["luistert", "klaar", "tikken"]: _zeg_even(_nadert["zin"]))
	if _lied:
		_sluier.hide()
		_blad.hide()                     # eerst de ballon; het lied komt na Verder
		_inhoud.add_child(_blad)
	_inhoud.add_child(ronde)

func _sluit_aan() -> void:
	ronde.doek = _alles
	ronde.af.connect(_op_af)
	ronde.gebeurt.connect(_op_gebeurt)

## Dit blad is uit: het volgende schuift erover, en het kind leest meteen verder. Het maatje zegt dat het benieuwd is (de vaste zin `verder`).
func _blader() -> void:
	var oud := _bord
	ronde.queue_free()
	_inhoud.remove_child(ronde)
	_maak_blad(_nr + 1)
	_alles.add_child(_bord)
	_alles.move_child(_bord, oud.get_index() + 1)
	_sluit_aan()
	_inhoud.add_child(ronde)
	Geluid.speel("papier")
	if Hoofd.rust: oud.queue_free()
	else:
		_schuif = size.x
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "_schuif", 0.0, 0.35)
		t.tween_property(oud, "position:x", oud.position.x - size.x, 0.35)
		t.chain().tween_callback(oud.queue_free)
	var z := LeesRonde.vaste("verder")
	_regels.assign([regel([z[0], z[1] if z[1] != "" else _met, z[2], z[3]])])
	_i = 0
	if Hoofd.boek: _kies_pixel()             # het maatje staat onder het blad, er nooit voor
	_plaats(0.0)
	if _in_ronde: _ballon.custom_minimum_size.y = 0.0      # de ballon van het vorige blad was misschien hoger
	_spreek(_regels[0]["wie"], z[2], z[3], z[0], Callable())
	if Hoofd.boek:                           # nu pas is bekend hoeveel plaats de ballon laat
		_kies_pixel()
		_plaats(0.0)
	ronde.begin()

## Tussendoor een zin, bijvoorbeeld van wie er nadert; het lezen gaat door.
func _zeg_even(z: Variant) -> void:
	var r := regel(z)
	_spreek(r["wie"], r["gevoel"], r["tekst"], r["id"], Callable())

func _plaats(deel: float) -> void:
	super(deel)
	if _schuif > 0.0 and _bord != null: _bord.position.x += _schuif
	if _rug == null: return
	var y := _bord.position.y + _bord.size.y - 6.0
	if Hoofd.boek:                       # wat er gebeurt zie je links, zo groot als de plaat
		_rug.position = Hoofd.links.position - global_position
		_rug.size = Hoofd.links.size
		_rug.boven = 0.0
		return
	_rug.position = Vector2(0, y)
	_rug.size = Vector2(size.x, maxf(60.0, _anker().global_position.y - global_position.y - y + 4.0))
	_rug.boven = NAAM_HOOG if _naam.visible else 0.0

## Bij het lied staat er geen groot dier voor de molen (in het boek ligt die ernaast, en staat het er wel), en bij het blad met je rug zit het maatje al bij je.
func _geen_dier() -> bool: return super() or _lied and not Hoofd.boek or _rug != null

func _portret(wie: String, gevoel: String) -> void:
	if _rug == null and (not _lied or Hoofd.boek): super(wie, gevoel)

func _vanzelf_verder() -> bool:
	return not _lied

func _na_regels() -> void:
	if _lied and not _in_ronde:
		_ballonrand.hide()              # nu is het lied aan de beurt
		_blad.show()
	super()

func _vraag_terug() -> void:
	super()
	if not _lied: return
	_ballonrand.hide()
	ronde.zet_mee(null)

func _op_gebeurt(wat: String) -> void:
	super(wat)
	if not _lied: return
	if wat in ["begint", "woord", "tikken"] and _ballonrand.visible:        # het maatje vroeg nog iets, en het kind leest alweer
		_ballonrand.hide()
		ronde.zet_mee(null)
	if wat == "regel" and _waait and Verhaal.nu != null: Verhaal.nu.wind(0.35 + 0.15 * ronde.begonnen_regels())      # wie tikt krijgt ook wind

func _op_af(_keuze: int, hoe: String) -> void:
	_hoe += ronde.hoe_per_regel(hoe)
	if _nr < _bladen.size() - 1:
		_blader()
		return
	if _blijft > 0.0 and not Hoofd.rust:
		_weg.hide()
		await get_tree().create_timer(_blijft).timeout
		if not is_inside_tree(): return
	if _na.is_empty():
		_sluit({})
		return
	ronde.hide()                     # eerst zegt het maatje er nog iets over; het bord blijft staan
	_regels.clear()
	for r in _na: _regels.append(regel(r))
	_na = []
	_kies_pixel()
	_volgende(0)

## Weggaan na het lezen telt als gelezen.
func _stop() -> void:
	if _hoe.size() < _teksten.size() and fase == "af": return
	if _hoe.size() < _teksten.size(): _hoe = []      # weg halverwege een lange brief: die is niet uit
	Oor.stop()
	_sluit({})

func _sluit(_uitkomst: Dictionary) -> void:
	super._sluit({"hoe": _hoe} if not _hoe.is_empty() else {})

## Een snoer met een lampje per woord. Het hangt boven de regels; elk gelezen of getikt woord doet er een aan. Wat het oor miste gaat aan het eind ook aan,
## een voor een.
class Snoer extends Control:
	const HOOG := 30.0
	var _aan: Array[float] = []          ## per lampje: 0 = uit, 1 = brandt
	var _begin: Array[int] = []          ## per regel het eerste lampje
	var _laat := 0

	func zet(teksten: Array) -> void:
		custom_minimum_size.y = HOOG
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for t: String in teksten:
			_begin.append(_aan.size())
			for w in t.split(" "): _aan.append(0.0)

	func aan(zin: int, nr: int, gehoord: bool) -> void:
		var i := _begin[zin] + nr
		if Hoofd.rust or not is_inside_tree():
			_zet(1.0, i)
			return
		var t := create_tween()
		if not gehoord:
			_laat += 1
			t.tween_interval(_laat * 0.12)
		t.tween_method(_zet.bind(i), 0.2, 1.0, 0.18)
		Geluid.speel("lampje" if Geluid.bestaat("lampje") else "tinkel")

	func _zet(w: float, i: int) -> void:
		_aan[i] = w
		queue_redraw()

	func brandt() -> int:
		return _aan.filter(func(w: float) -> bool: return w > 0.0).size()

	func _draw() -> void:
		var p := PixelVak.PX
		var n := _aan.size()
		var vorig := Vector2(0, 4)
		for i in n + 1:                          # het snoer hangt een beetje door tussen de lampjes
			var x := roundf(size.x * (i + 0.5) / n / p) * p if i < n else size.x
			var m := Vector2((vorig.x + x) * 0.5, 9.0)
			draw_line(vorig, m, Color("8b86ad"), p)
			draw_line(m, Vector2(x, 4), Color("8b86ad"), p)
			vorig = Vector2(x, 4)
		for i in n:
			var x := roundf(size.x * (i + 0.5) / n / p) * p
			var k := Color("6c6790").lerp(Color("ffdf7e"), _aan[i])
			if _aan[i] > 0.0: PixelVak._vorm(get_canvas_item(), Rect2(x - 8.0 * p, 2.0 * p, 16.0 * p, 17.0 * p), Color(1, 0.87, 0.5, 0.22 * _aan[i]), 5)
			draw_rect(Rect2(x - 1.0 * p, 3.0 * p, 3.0 * p, 3.0 * p), Color("b9b3d6"))
			PixelVak._vorm(get_canvas_item(), Rect2(x - 3.0 * p, 6.0 * p, 7.0 * p, 8.0 * p), k, 2)
			if _aan[i] > 0.0: draw_rect(Rect2(x - 1.0 * p, 8.0 * p, 2.0 * p, 2.0 * p), Color.WHITE)

## Jij van achteren, het maatje naast je dat over je schouder kijkt, en iemand die bij elke regel een stap dichterbij komt. Het wordt steeds lichter.
class Rug extends Control:
	signal geraakt()
	var boven := 0.0                     ## zegt het maatje iets, dan hangt zijn naam over de onderrand: zolang staan jullie zoveel hoger
	var _regels := 3
	var _van := 0.0                      ## waar hij op dit blad begint en eindigt: 0 = achteraan, 1 = vlak achter je
	var _tot := 1.0
	var _nu := 0.0
	var _doel := 0.0
	var _stil := 0.0                     ## s dat hij stilstaat omdat je hem aanraakte
	var _platen := {}
	var _groot := 0                      ## 1 of 2: zo groot staan jullie er
	var _kamer: Array = []               ## de plek waar je zit, bij avond en bij dag: van dichtbij, achter jullie
	const HOEK := Vector2(98, 268)       ## linksonder in het stuk van de plek dat je ziet
	const VLOER := 88.0                  ## ligt dit over de hele plaat (het boek), dan zit je zo ver van de onderrand

	func _grond() -> float: return size.y - boven - 6.0 if not Hoofd.boek else size.y - VLOER

	func zet(n: Dictionary, regels: int) -> void:
		if Staat.plek != "": _kamer = [Platen.beeld(Staat.plek, "avond"), Platen.beeld(Staat.plek)].filter(func(t: Texture2D) -> bool: return t != null)
		_regels = maxi(1, regels)
		var stappen := float(n.get("stappen", _regels))
		_van = float(n.get("van", 0)) / stappen
		_tot = float(n.get("tot", stappen)) / stappen
		_nu = _van
		_doel = _van
		var haal := func(naam: String, kijkt: int) -> Platen.Plaat: return Platen.dier(naam.get_slice("@", 0), "rust", kijkt, naam.get_slice("@", 1) if naam.contains("@") else "")
		var ik := str(n.get("speler", "hond@speler")).get_slice("@", 0)
		_platen["jij"] = Kleren.plaat("speler", ik, "rust", 1)
		if _platen["jij"] == null: _platen["jij"] = haal.call(ik + "@speler", 1)
		_platen["maatje"] = haal.call("muis@komma", 0)
		if str(n.get("plaat", "")) != "": _platen["ander"] = haal.call(str(n["plaat"]), 3)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		clip_contents = true
		gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and _vak().has_point(e.position):
				_stil = 2.5
				Geluid.speel("tik")
				geraakt.emit())

	func stap(nr: int) -> void:
		_doel = lerpf(_van, _tot, float(nr) / _regels)
		if Hoofd.rust: _nu = _doel

	func _process(delta: float) -> void:
		_stil = maxf(0.0, _stil - delta)
		if _stil <= 0.0: _nu = move_toward(_nu, _doel, delta * 0.22)
		queue_redraw()

	func _vak() -> Rect2:
		var m := Vector2(lerpf(size.x - (26.0 if not Hoofd.boek else 78.0), size.x * 0.68, _nu), _grond() - 2.0)
		if Hoofd.boek: return Rect2(m - Vector2(42, 86), Vector2(84, 94))      # hij staat van het begin af heel in beeld
		return Rect2(m - Vector2(36, 84), Vector2(72, 90))

	func _draw() -> void:
		var ruim := size.y - boven
		if _groot == 0 or _groot == 1 and ruim >= 168.0 or _groot == 2 and ruim < 104.0: _groot = 2 if ruim >= 168.0 else 1      # komt er een ballon bij, dan krimpen jullie niet zolang het nog past
		if Hoofd.boek: _groot = 2
		var s := _groot * PixelVak.PX       # groter past Stoer er niet meer achter
		draw_rect(Rect2(Vector2.ZERO, size), Color("2b2547").lerp(Color("a98a6e"), _nu * 0.75))
		draw_rect(Rect2(0, size.y - 16.0, size.x, 16.0), Color("231d3b").lerp(Color("8a6d54"), _nu * 0.75))
		for i in _kamer.size():                                               # eerst donker; met elke regel komt het licht erdoorheen
			var t: Texture2D = _kamer[i]
			var k := maxf(s, size.x / t.get_width())
			var stuk := Vector2(size.x / k, minf(size.y / k, HOEK.y))
			var kleur := Color(0.60, 0.56, 0.74).lerp(Color.WHITE, _nu) if i == 0 else Color(1, 1, 1, _nu * 0.9)
			draw_texture_rect_region(t, Rect2(0, size.y - stuk.y * k, size.x, stuk.y * k), Rect2(Vector2(minf(HOEK.x, t.get_width() - stuk.x), HOEK.y + (VLOER / k if Hoofd.boek else 0.0) - stuk.y), stuk), kleur)
		var licht := Color(0.42, 0.4, 0.6).lerp(Color.WHITE, _nu)
		if _platen.get("ander") != null: _zet_neer(_platen["ander"], _vak().get_center() + Vector2(0, _vak().size.y * 0.4), s, licht)
		if _platen.get("jij") != null: _zet_neer(_platen["jij"], Vector2(size.x * 0.24, _grond()), s, licht.lightened(0.15))
		if _platen.get("maatje") != null: _zet_neer(_platen["maatje"], Vector2(size.x * 0.24 + 32.0 * s, _grond()), s, licht.lightened(0.15))

	func _zet_neer(q: Platen.Plaat, voet: Vector2, s: float, kleur: Color) -> void:
		draw_set_transform(voet - Vector2(0, 3.0 * s), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, q.maat().x * 0.36 * s, Color(0.12, 0.08, 0.2, 0.28))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(q.tex, Rect2(((voet + q.schuif * s) / PixelVak.PX).round() * PixelVak.PX, q.maat() * s), false, kleur)
