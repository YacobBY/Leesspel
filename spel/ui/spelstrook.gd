# SPDX-License-Identifier: GPL-3.0-or-later
class_name SpelStrook
extends Control
## Het vel onder een speelvorm: hier praten de dieren en leest het kind. Elke vorm krijgt hem van Speelvorm (`strook`). Het is het gewone gesprek
## (schermen/gesprek) in het klein, dus luisteren, vergeven en een woord spellen gaan precies zo.
##   await strook.zeg([["a2_lijn_b1", "tjilp", "blij", "Ik doe wat ik hoor."]])                       ballonnen; een tik is verder (knop `verder`)
##   var u := await strook.vraag([["a2_lijn_bal", "Gooi de bal naar beneden."]], {"per_woord": true})     {"keuze": 0, "hoe": "gelezen", "hard": 0.7}
##      o: "samen": een tekst van een paar regels · "per_woord": een tik per woord · "ids": zin-ids bij losse teksten · "gehad": [bool] · "zeg": Z[] erboven
##         "loopt_door": met per_woord: een tik op de zin is genoeg, de woorden komen dan vlot achter elkaar
##   strook.woord.connect(func(zin, nr, gehoord): ...)      elk woord een keer, met de stem en met tikken
## Praat er niemand, dan is het vel weg en is die ruimte van de vorm; `vel = true` laat een leeg vel liggen. Heeft de vorm de sprekers zelf in beeld, zet dan
## `wijs` (wie -> x): dan komt er geen portret, en wijst de punt van de ballon daarheen.
## Ligt het spel als een boek open, dan staat wie er praat altijd groot boven het vel, net als in een gewoon gesprek (`koppen`), met het maatje ernaast. Hij is dan ook de knop
## `hint`. Heeft een vorm daar zelf iets liggen, dan zegt Speelvorm.kop_vrij() nee, en staat het maatje klein in de hoek, zoals rechtop.
## Gaat het kind weg (knop `weg`, terugknop), dan komt een `await` hierop niet meer terug: het blad is dan weg.
## `hard` is alleen voor de kleur van een grap: nooit voor goed of mis.

signal woord(zin: int, nr: int, gehoord: bool)
signal regel(nr: int)
signal weg()
signal hint()

const Gesprek := preload("res://schermen/gesprek/gesprek.gd")

var toneel := 360.0:                   ## kunstpixels boven het vel die van de vorm zijn
	set(w):
		toneel = w
		if is_inside_tree(): _leg()
var vel := false:                      ## ook een vel als er niemand praat
	set(w):
		vel = w
		_grond.visible = w
var boek_top := 0.0:                   ## in het boek: hier begint het vel op de rechterbladzij, in eenheden; 0 = waar het in een gesprek ook begint
	set(w):
		boek_top = w
		if is_inside_tree(): _leg()
var wijs := Callable()
var groot := false                     ## zonder `wijs`: het portret zo groot als in een gewoon gesprek
var ronde: LeesRonde:                  ## zolang het kind leest
	get: return _blad.ronde if _blad != null else null
var _grond := Panel.new()
var _weg := Button.new()
var _hint := Paneel.Kop.new()
var _hintvak := Panel.new()
var _blad: Blad
var koppen := Koppen.new()
var _wip := false
var _tijd := 0.0
var _knik := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	leg_neer()
	_grond.add_theme_stylebox_override("panel", Gesprek.Vel.new())
	_grond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hintvak.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 0))
	_hintvak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_weg.name = "weg"
	_weg.theme_type_variation = "Rond"
	_weg.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	PixelIcoon.op(_weg, "weg")
	_weg.pressed.connect(func() -> void:
		Geluid.speel("terug")
		weg.emit())
	_weg.focus_mode = Control.FOCUS_NONE if Hoofd.boek else Control.FOCUS_ALL
	_hint.name = "hint"
	_hint.pressed.connect(func() -> void:
		if koppen.staan and zegt():                          # wie op de grote kop van het maatje tikt terwijl er iemand praat, tikt op de bladzij: verder
			koppen.hop()
			tik()
			return
		wip(false)
		koppen.hop()
		_knik = 0.5
		hint.emit())
	_grond.visible = vel
	koppen.strook = self
	for c: Control in [_grond, koppen, _hintvak, _weg, _hint]: add_child(c)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Hoofd.nu.gedraaid.connect(leg_neer)
	_leg()

func _exit_tree() -> void:
	if Hoofd.nu != null and Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.disconnect(_leg)
	if Hoofd.nu != null and Hoofd.nu.gedraaid.is_connected(leg_neer): Hoofd.nu.gedraaid.disconnect(leg_neer)

## Over de hele vorm; ligt het spel als een boek open, dan op de rechterbladzij, naast het toneel.
func leg_neer() -> void:
	if not Hoofd.boek:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		return
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(Hoofd.links.size.x, 0.0)
	size = Hoofd.rechts.size

func _leg() -> void:
	var r := Hoofd.randen
	_grond.position = Vector2(0.0, top())
	_grond.size = Vector2(size.x, size.y - top())
	_weg.size = Vector2(48, 48)
	_weg.position = Vector2(size.x - r[2] - 54.0, r[1] + 6.0)
	_hint.size = Vector2(72, 64)
	_hint.position = Vector2(r[0] + 6.0, r[1] + 4.0)
	_hintvak.position = _hint.position + Vector2(0, 14)
	_hintvak.size = Vector2(72, 54)
	_leg_hint()

## Staat het maatje groot op de bladzij, dan is hij zelf de knop.
func _leg_hint() -> void:
	var k := koppen.maatje_vlak()
	_hint.modulate.a = 0.0 if k.has_area() else 1.0
	_hintvak.visible = _hint.visible and not k.has_area()
	if k.has_area():
		_hint.position = k.position
		_hint.size = k.size
	elif _hint.size != Vector2(72, 64):
		_hint.size = Vector2(72, 64)
		_hint.position = _hintvak.position - Vector2(0, 14)

## De bovenrand van het vel als er niemand praat: de knoppen van een vorm mogen daaronder staan zolang bezig() niet waar is.
func top() -> float:
	if Hoofd.boek: return boek_top if boek_top > 0.0 else roundf(size.y * (1.0 - Gesprek.VEL_BOEK))
	return minf(toneel * size.x / 270.0, size.y - Hoofd.randen[3] - 150.0)

## Het vrije deel van het vel, in de maat van de vorm.
func ruimte() -> Rect2:
	var zij := maxf(12.0, roundf((size.x - Gesprek.BREEDST) * 0.5))
	return Rect2(position.x + zij, top() + 12.0, size.x - 2.0 * zij, size.y - Hoofd.randen[3] - top() - 24.0)

func zet_hint(ja: bool) -> void:
	_hint.visible = ja
	_hintvak.visible = ja and not koppen.maatje_vlak().has_area()

func wip(aan: bool) -> void:
	_wip = aan

## Praat of leest er iemand?
func bezig() -> bool:
	return _blad != null

func zegt() -> bool:
	return _blad != null and not _blad.is_beurt()

func leest() -> bool:
	return _blad != null and _blad.is_beurt()

func praat() -> bool: return _blad != null and _blad._ballon.bezig()
func wie() -> String: return _blad._spreker if _blad != null and _blad._ballonrand.visible else ""
## Met welk gevoel hij het zegt; en waar zijn ballon nu staat (leeg = er is er geen).
func gevoel() -> String: return str(_blad._regels[_blad._i]["gevoel"]) if zegt() and _blad._i < _blad._regels.size() else ""
func ballon() -> Rect2: return Rect2(_blad._ballon.global_position - global_position + position, _blad._ballon.size) if zegt() and _blad._ballon.is_visible_in_tree() else Rect2()
## De knop `verder` staat er: een ballon die net opengaat heeft hem een beeld later.
func mag_verder() -> bool:
	var k := _blad.find_child("verder", true, false) as Control if zegt() else null
	return k != null and k.is_visible_in_tree() and k.get_global_rect().intersection(get_global_rect()).size.y >= 40.0

## Het nummer voor een stap {"lees": n} (vanaf 1) als er een paar regels op een blad staan: de eerste die nog niet uit is.
func eerste_regel() -> int:
	var raak: Array = ronde.stand()["raak"] if ronde != null else []
	for i in raak.size(): if (raak[i] as Array).has(false): return i + 1
	return 1

## Kaartje i (vanaf 0) waar het kind nu uit kiest, en woord n daarop; leeg als het niet leest.
func kaart(i: int) -> Rect2:
	var k := ronde.kaart(i) if ronde != null else null
	return Rect2(k.global_position - global_position + position, k.size) if k != null and k.is_visible_in_tree() else Rect2()
func woord_vlak(i: int, n: int) -> Rect2:
	var k := ronde.kaart(i) if ronde != null else null
	if k == null: return Rect2()
	var r := k.zin.woord_vlak(n)
	return Rect2(r.position - global_position + position, r.size)

## Een tik op het toneel terwijl er iemand praat: verder.
func tik() -> void:
	if zegt(): _blad._getikt(Vector2(-1, -1))

## Hier begint het vel nu; zonder vel de onderrand.
func bovenkant() -> float:
	if Hoofd.boek: return size.y                             # het ligt ernaast
	return _blad._vel.global_position.y - global_position.y if _blad != null else top() if vel else size.y

func zeg(zinnen: Array) -> void:
	var z := _uit(zinnen)
	if not z.is_empty(): await _open({"zeg": z})

func vraag(zinnen: Array, o := {}) -> Dictionary:
	var ids: Array = o.get("ids", [])
	var gehad: Array = o.get("gehad", [])
	var kies := []
	for i in zinnen.size():
		var k := Gesprek.keus(zinnen[i])
		kies.append({"zin": [ids[i] if i < ids.size() else k["stem"], k["tekst"]], "gehad": i < gehad.size() and bool(gehad[i])})
	return await _open({"zeg": _uit(o.get("zeg", [])), "kies": kies, "samen": o.get("samen", false), "per_woord": o.get("per_woord", false), "loopt_door": o.get("loopt_door", false)})

## Een zin van het maatje die niet hoeft te wachten: is het kind aan het lezen, dan komt hij boven de kaartjes te staan.
func tussendoor(zin: Dictionary) -> void:
	if not leest(): await zeg([zin])
	elif _blad.fase != "af": _blad._spreek(str(zin["wie"]), str(zin["gevoel"]), str(zin["tekst"]), str(zin["id"]), Callable())

## Zinnen uit de JSON (ook met `per`) of al uitgewerkt.
static func _uit(zinnen: Array) -> Array:
	return Verhaal.nu.afl.zinnen(zinnen) if Verhaal.nu != null and Verhaal.nu.afl != null else zinnen

func _open(g: Dictionary) -> Dictionary:
	while _blad != null: await _blad.klaar                   # een hint kan er nog tussen zitten
	_blad = Blad.new()
	_blad.strook = self
	add_child(_blad)
	_blad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for k: Control in [_hintvak, _weg, _hint]: move_child(k, -1)
	var b := _blad
	b.begin(g)
	koppen.nieuw_blad(b)
	var eerste := [0]                                       # toen het eerste woord klonk: nadenken telt niet mee als lezen
	if b.ronde != null:
		b.ronde.woord.connect(func(z: int, n: int, ja: bool) -> void:
			if eerste[0] == 0: eerste[0] = Time.get_ticks_msec()
			woord.emit(z, n, ja))
		b.ronde.regel.connect(func(n: int) -> void: regel.emit(n))
	var u: Dictionary = await b.klaar
	_blad = null
	b.hide()
	b.queue_free()
	if b.ronde != null:
		u["hard"] = b.ronde.hard
		if str(u.get("hoe", "")) != "": _tel(u, g, (Time.get_ticks_msec() - eerste[0]) / 1000.0 + 0.5 if eerste[0] > 0 else 0.0)
	return u

## Wat het kind hier las hoort bij "Wat er gelezen is" (Voor grote mensen), net als in een gesprek.
static func _tel(u: Dictionary, g: Dictionary, s: float) -> void:
	var teksten: Array = g["kies"].map(func(k: Dictionary) -> String: return k["zin"][1])
	if not g["samen"]: teksten = [teksten[u["keuze"]]]
	for t: String in teksten: Staat.tel_zin(str(u["hoe"]), t.split(" ").size(), clampf(s / teksten.size(), 0.0, 60.0))

func _process(delta: float) -> void:
	_tijd += delta
	_knik = maxf(0.0, _knik - delta)
	_hint.zet_stand(_tijd, _wip, _knik)
	koppen.leg(delta)
	_leg_hint()

func stand() -> Dictionary:
	return _blad.stand() if _blad != null else {}

func vlakken(_van: Control = null) -> Dictionary:
	var uit := _blad.vlakken() if _blad != null else {}
	if position != Vector2.ZERO: for id: String in uit: uit[id] = Rect2(uit[id].position + position, uit[id].size)      # in de maat van de vorm
	return uit

## Een gesprek dat alleen het vel gebruikt: geen schaduw, een klein portret, en de knoppen van de strook zelf.
class Blad extends "res://schermen/gesprek/gesprek.gd":
	var strook: SpelStrook
	var _samen := false
	var _per_woord := false
	var _loopt_door := false

	func is_beurt() -> bool:
		return _in_ronde

	func _doet_mee() -> bool: return false

	func _lees_in(g: Dictionary) -> void:
		_samen = bool(g.get("samen", false))
		_per_woord = bool(g.get("per_woord", false))
		_loopt_door = bool(g.get("loopt_door", false))
		_licht = true
		super(g)
		if _met != "": return
		for f: String in PratendPortret.figuren: if _is_maatje(f): _met = f
		if _met == "": _met = "komma"

	func _bouw() -> void:
		_vorig_eind = -100000                                # nooit boven alles uit: de knoppen van de strook liggen erop
		super()
		_weg.hide()

	func _maak_kaarten(teksten: Array, gehad: Array) -> void:
		ronde.per_woord = _per_woord
		ronde.loopt_door = _loopt_door
		ronde.maak(teksten, _samen, gehad)
		if not _samen or _per_woord: return
		for i in teksten.size():                             # elke regel is een eigen tik: 44 hoog, met de letters in het midden
			ronde.kaart(i).custom_minimum_size.y = 44.0
			ronde.kaart(i).zin.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	## Zegt er niemand iets, dan kijkt er ook niemand over de rand.
	func _portret(wie: String, gevoel: String) -> void:
		if not strook.wijs.is_valid() and (not _regels.is_empty() or _in_ronde): super(wie, gevoel)

	func _plaats(deel_: float) -> void:
		if strook.wijs.is_valid() and _spreker != "":
			_ballon.punt = clampf((float(strook.wijs.call(_spreker)) - strook.position.x - _zij()) / maxf(1.0, _ballon.size.x), 0.08, 0.92)
		super(deel_)
		if Hoofd.boek: for wie: String in _portretten: _portretten[wie].visible = false      # daar staan de koppen van de strook, ook tussen twee ballonnen door
		var kop := strook.koppen.midden(_spreker)
		if kop >= 0.0 and _ver == "":
			_ballon.links = false
			_ballon.punt = clampf((kop - _zij()) / maxf(1.0, _ballon.size.x), 0.08, 0.92)
			_naam.position.x = minf(_zij() + _ballon.punt * _ballon.size.x + 16.0, size.x - _zij() - 6.0 - _naam.size.x)
			return
		if _spreker == "" or _ver != "" or not _portretten.is_empty() and not Hoofd.boek: return
		_ballon.links = Hoofd.boek and strook.wijs.is_valid() and float(strook.wijs.call(_spreker)) <= strook.position.x      # het toneel ligt links: daar wijst hij heen (en naar wie op de rechterbladzij zit gewoon omhoog)
		if not _ballon.links: return
		_ballon.punt = 0.5
		_naam.position.x = _zij() + 14.0

	func _op_maat() -> void:
		super()
		_vel.custom_minimum_size.y = size.y - strook.top()
		_kies_pixel()

	func _spreek(wie: String, gevoel: String, tekst: String, stem: String, daarna: Callable, met_geluid := true) -> void:
		strook.koppen.zegt(wie, gevoel)
		super(wie, gevoel, tekst, stem, daarna, met_geluid)

	func _op_gebeurt(wat: String) -> void:
		super(wat)
		strook.koppen.gebeurt(wat)

	## Vanaf het wachtblad: uit het hele spelletje, net als met het kruisje.
	func _loop_weg() -> void: strook.weg.emit()

	func _kies_pixel() -> void:
		if strook.groot:
			super()
			return
		_s = maxf(0.01, get_viewport().get_final_transform().get_scale().x)
		_pixel = ceilf(_s - 0.01) / _s

	func _sluit(uitkomst: Dictionary) -> void:
		super(uitkomst)
		_vorig_eind = -100000

## De koppen boven het vel, alleen in het boek: het maatje, en links van hem wie er iets zegt als dat een ander is. Ze horen bij de strook en niet bij een ballon: tussen twee
## ballonnen, en als het kind aan de beurt is, blijven ze staan. Is er weinig plaats, dan staat alleen wie praat er, kleiner.
class Koppen extends Control:
	const GROOTST := 2.9                  ## eenheden per kunstpixel
	var strook: SpelStrook
	var vrij := true                      ## de vorm heeft hier zelf niets liggen
	var onder := 0.0                      ## hier begint iets van de vorm zelf dat hoger is dan het vel; 0 = nee
	var boven := 0.0                      ## tot hier hangt er een losse ballon
	var los := false                      ## die ballon klinkt nu
	var staan := false                    ## ze staan er
	var _maatje: PratendPortret
	var _ander: PratendPortret            ## of null
	var _ander_weg := false
	var _nu := ""                         ## wie er het laatst iets zei; "" = iemand zonder kop: hij staat op de plaat
	var _hoog := {}                       ## portret -> 0 (achter het vel) tot 1
	var _kring := SpelStrook.Gesprek.Kring.new()

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_kring)

	static func maatje() -> String:
		for f: String in PratendPortret.figuren: if PratendPortret.figuren[f].get("volgt", false): return f
		return "komma"

	func _maak(wie: String, gevoel: String) -> PratendPortret:
		var p := PratendPortret.new()
		p.zet(wie, gevoel)
		if not p.heeft():
			p.free()
			return null
		add_child(p)
		p.hide()
		_hoog[p] = 0.0
		return p

	func _haal_weg(p: PratendPortret) -> void:
		_hoog.erase(p)
		p.queue_free()

	func zegt(wie: String, gevoel: String) -> void:
		_nu = ""
		if wie == maatje():
			_nu = wie
			if _maatje != null: _maatje.zet(wie, gevoel)
		elif PratendPortret.ver(wie) == "" and PratendPortret.plaat_van(wie) != "":
			_nu = wie
			if _ander != null and _ander.wie != wie:
				_haal_weg(_ander)
				_ander = null
			if _ander == null: _ander = _maak(wie, gevoel)
			else: _ander.zet(wie, gevoel)
			_ander_weg = false
		else:
			_ander_weg = true
			if _maatje != null: _maatje.zet(_maatje.wie, "neutraal")      # hij luistert
		hop(4.0)

	## Iets nieuws met een ander dier: wie er stond gaat weg.
	func ruim_op() -> void:
		_ander_weg = true
		_nu = maatje()

	## Een nieuw blad: zegt de ander daar niets, dan gaat hij weg. Zegt er niemand iets, dan is het kind aan de beurt en blijft wie luistert.
	func nieuw_blad(b: Blad) -> void:
		if _ander == null or b._regels.is_empty(): return
		if not b._regels.any(func(r: Dictionary) -> bool: return r["wie"] == _ander.wie): _ander_weg = true

	func gebeurt(wat: String) -> void:
		var p := _voor()
		if p == null: return
		match wat:
			"woord", "meegelezen": p.hop(2.0)
			"begint": p.hop(4.0)
			"luistert": if p.gevoel in ["denkt", "sip", "schrik"]: p.zet(p.wie, "neutraal")
			"goed":
				if p.gevoel != "slaap": p.zet(p.wie, "lacht")
				p.hop(8.0)

	## Zei iemand anders dan het maatje er het laatst iets, en heeft hij een kop?
	func van_ander() -> bool: return _ander != null and _ander.wie == _nu

	func hop(hoog := 4.0) -> void: if _voor() != null: _voor().hop(hoog)

	## Tegen wie het kind praat: wie er het laatst iets zei.
	func _voor() -> PratendPortret: return _ander if _ander != null and _ander.wie == _nu else _maatje

	func _staat(p: PratendPortret) -> bool: return p != null and staan and not p.is_queued_for_deletion() and p.visible and not (p == _ander and _ander_weg)

	## Het midden van zijn kop, op de bladzij; -1 = hij staat er niet.
	func midden(wie: String) -> float:
		for p: PratendPortret in [_maatje, _ander]: if _staat(p) and p.wie == wie: return p.get_meta("x")
		return -1.0

	func maatje_vlak() -> Rect2:
		if not _staat(_maatje): return Rect2()
		var px := _maatje.size.x / PratendPortret.BREED
		return Rect2(_maatje.position + Vector2(6, 8) * px, Vector2(76, 80) * px).intersection(Rect2(Vector2.ZERO, size))

	func leg(delta: float) -> void:
		visible = Hoofd.boek
		if not Hoofd.boek or not strook.is_inside_tree():
			staan = false
			return
		var b := strook._blad
		var top := strook.top()
		if b != null and is_instance_valid(b) and b.is_inside_tree(): top = minf(top, b._vel.global_position.y - strook.global_position.y)
		if onder > 0.0: top = minf(top, onder)
		size = Vector2(strook.size.x, top + 1.0)
		var plan := top
		if b != null and b._in_ronde: plan = minf(top, b.ronde_top())
		var ruimte := plan - maxf(boven, Hoofd.randen[1] + 6.0)
		var s := maxf(0.01, get_viewport().get_final_transform().get_scale().x)
		if _maatje == null: _maatje = _maak(maatje(), "neutraal")
		var met := _ander != null and not _ander_weg
		var twee := met and ruimte >= SpelStrook.Gesprek.KRAP
		var px := SpelStrook.Gesprek.kop_pixel(ruimte, s, GROOTST)
		staan = vrij and px > 0.0
		var voor := _voor()
		_kring.donker = SpelStrook.Gesprek.donkerte()
		_kring.visible = false
		for p: PratendPortret in [_maatje, _ander]:
			if p == null: continue
			var hier: bool = staan and not (p == _ander and _ander_weg) and (twee or not met or p == voor)
			_hoog[p] = float(hier) if Hoofd.rust else move_toward(_hoog[p], float(hier), delta * 6.0)
			if p == _ander and _ander_weg and _hoog[p] <= 0.0:
				_haal_weg(p)
				_ander = null
				continue
			var k := px if px > 0.0 else 1.0
			if twee and p == _maatje: k = maxf(1.0 / s, roundf(px * 0.72 * s) / s)
			var x := size.x * (0.5 if not twee else 0.21 if p == _maatje else 0.62)
			if p == _ander and _ander_weg: x = p.get_meta("x", x)                  # wie weggaat zakt weg waar hij staat
			var luistert_maar := p != voor or _nu == "" and strook.zegt()
			var y := top - (PratendPortret.HOOG - 8.0) * k + (9.0 * k if luistert_maar else 0.0)
			y = maxf(y, minf(p.hoed_boven(), y + 10.0 * k))
			var deel := 1.0 if Hoofd.rust or not p.visible else 1.0 - exp(-delta * 14.0)
			var nu_ := lerpf(p.get_meta("nu", x), x, deel)
			p.set_meta("nu", nu_)
			p.set_meta("x", x)
			p.visible = _hoog[p] > 0.0
			p.maat(k)
			p.position = (Vector2(nu_ - PratendPortret.BREED * k * 0.5, y + (1.0 - ease(_hoog[p], 0.4)) * PratendPortret.HOOG * k) * s).round() / s
			p.modulate = p.modulate.lerp((Color(0.86, 0.83, 0.9) if luistert_maar else Color.WHITE) * Color.WHITE.lerp(SpelStrook.Gesprek.DONKERE_KOP, _kring.donker), deel)
			p.praat = p.wie == _nu and (strook.praat() or los)
			p.luistert = p == voor and b != null and b.fase == "luistert" and Oor.nu == "luistert"
			if p == voor: _kring.zet(Vector2(nu_, top - 46.0 * k), 62.0 * k, _hoog[p])
		if strook._wip and not Hoofd.rust and _staat(_maatje) and fmod(strook._tijd, 2.4) < delta: _maatje.hop(7.0)
