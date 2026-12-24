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
	_hint.name = "hint"
	_hint.pressed.connect(func() -> void:
		wip(false)
		_knik = 0.5
		hint.emit())
	_grond.visible = vel
	for c: Control in [_grond, _hintvak, _weg, _hint]: add_child(c)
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
	_hintvak.visible = ja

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
		if _spreker == "" or _ver != "" or not _portretten.is_empty(): return
		_ballon.links = Hoofd.boek and strook.wijs.is_valid() and float(strook.wijs.call(_spreker)) <= strook.position.x      # het toneel ligt links: daar wijst hij heen (en naar wie op de rechterbladzij zit gewoon omhoog)
		if not _ballon.links: return
		_ballon.punt = 0.5
		_naam.position.x = _zij() + 14.0

	func _op_maat() -> void:
		super()
		_vel.custom_minimum_size.y = size.y - strook.top()
		_kies_pixel()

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
