# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De letter is weg: van een oud bord is een letter gevallen, en in Klaverdal gebeurt wat er staat. Het kind leest het bord, ziet wat ervan komt, schrijft de
## letter terug met zijn vinger, en leest het bord zoals het hoort. Er is eerst alleen een leeg plekje: welke letter er mist bedenkt het kind zelf. Waait hij weg, dan
## komt er vanzelf meer te staan.
##   "in": {"kies": 3, "zaad", "ging", "letters", "begin", "weer", "slot", "keer"}      of vaste borden: {"borden": ["stok", {"id": "bril", "gelezen": true}]}
## Per bord drie stappen (`stap`): "lees" -> "schrijf" -> "na". De borden staan in regels.gd, wat er te zien is in toneel.gd, het hout in bord.gd.
## Een andere letter waait vanzelf weg: er is niets fout te doen.

const Regels := preload("res://schermen/letterbord/regels.gd")
const Bord := preload("res://schermen/letterbord/bord.gd")
const Toneel := preload("res://schermen/letterbord/toneel.gd")
const Pop := Toneel.Pop
const WERK := 345.0                    ## eenheden onder het toneel: het tekenvlak
const DICHTBIJ := 1.25                 ## zoveel groter is het toneel als er iets gebeurt; dan is het vel weg en zakt het tot HOOGST ...
const HOOGST := 352.0                  ## ... kunstpixels van de plek
const HINT := 104.0                    ## in het boek: zoveel is er tussen het bord en het tekenvlak, voor een hint van twee regels
const LINKS := 18.0                    ## en daar begint het beeld dan
const HOUDING := {"blij": "juich", "lacht": "juich", "schrik": "schrik", "sip": "sip", "denkt": "kijk", "slaap": "slaapt"}

var borden: Array = []
var nr := 0
var stap := "lees"
var geschreven := ""                   ## de letters van deze ronde

var _raam: Control                     ## het toneel blijft hierbinnen
var _toneel := Toneel.new()
var _bord := Bord.new()
var _komma: Pop
var _tafel := Panel.new()
var _vlak := TekenVlak.new()
var _sterren := TekenVlak.Sterren.new()
var _dichtbij := false
var _zoom := 0.0                       ## 0 tot 1
var _hulp := false                     ## bij dit bord kwam er een hint aan te pas, of waaide er iets weg
var _anders := 0
var _vondsten: Array[String] = []
var _sprak := ""

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

# ------------------------------------------------------------------ opbouw

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("letterbord: " + e)
	borden = Regels.opgaven(invoer)
	_uit_stand()
	_raam = maak_raam(false)
	vang_rechts()
	_tafel.add_theme_stylebox_override("panel", SpelStrook.Gesprek.Vel.new())
	for c: Control in [_bord, _tafel]: c.mouse_filter = MOUSE_FILTER_IGNORE
	_raam.add_child(_toneel)
	for n: Node in [_bord, _tafel, _vlak, _sterren]: add_child(n)
	for n: CanvasItem in [_bord, _tafel, _vlak, _sterren, strook]: n.z_index = 10      # op het toneel liggen dingen over elkaar
	hint_los = true
	_vlak.hide()
	_komma = Pop.dier("muis@komma", Vector2.ZERO, 3)
	_komma.houding = "zit"
	_komma.texture_filter = TEXTURE_FILTER_NEAREST
	_bord.add_child(_komma)
	_toneel.komma = _komma
	_toneel.sterren = _sterren
	_toneel.waait.connect(_bord.zwaai)
	_vlak.nog_niet.connect(_op_nog_niet)
	_vlak.raak.connect(zwijg_los)
	strook.wijs = _wijs_naar
	strook.woord.connect(func(_z: int, n: int, _ja: bool) -> void: _bord.lees(n))
	resized.connect(_leg)

## Wat er de vorige keer lag; is de opslag kapot, dan begint het gewoon opnieuw.
func _uit_stand() -> void:
	var b: Variant = oud.get("borden")
	if not b is Array or b.is_empty() or not b.all(func(q: Variant) -> bool: return q is Dictionary and Regels.BORDEN.has(q.get("id")) and q.get("gelezen", false) is bool):
		oud = {}
		return
	borden = b
	if oud.get("nr") is int or oud.get("nr") is float: nr = clampi(int(oud["nr"]), 0, borden.size() - 1)
	if oud.get("stap") in ["schrijf", "na"]: stap = oud["stap"]
	_hulp = is_same(oud.get("hulp"), true)
	for i in nr + int(stap == "na"): geschreven += _q(i)["letter"]

func toestand() -> Dictionary: return {"borden": borden, "nr": nr, "stap": stap, "hulp": _hulp}
func vondsten() -> Array: return _vondsten
func _q(i := nr) -> Dictionary: return Regels.BORDEN[borden[i]["id"]]

## Zo hoog is het toneel. Ligt het spel als een boek open, dan is dat de hele linkerbladzij; het bord en het tekenvlak hangen dan op de rechter.
func _hoog() -> float: return size.y if Hoofd.boek else size.y - Hoofd.randen[3] - WERK

## In het boek hangt daar het bord, met Komma erop. Praat er een ander en ligt het tekenvlak er niet, dan past zijn kop er nog onder.
func kop_vrij() -> bool: return not _vlak.visible and strook.koppen.van_ander()

func gedraaid() -> void: _leg()

func _leg() -> void:
	_tafel.visible = not Hoofd.boek
	if Hoofd.boek:
		_leg_boek()
		return
	var p := size.x / 270.0
	var hoog := _hoog()
	_leg_toneel()
	strook.toneel = hoog / p
	_vlak.size = Vector2(minf(size.x - 30.0, 440.0), 320.0)
	_vlak.position = Vector2(roundf((size.x - _vlak.size.x) * 0.5), hoog + 13.0)
	_bord.maat = 36 if ruim() and hoog > 340.0 else 28
	var b := _bord.leg(minf(size.x - 24.0, 500.0))
	var boven := Hoofd.randen[1] + 33.0 * p + 4.0                      # Komma zit erop, met zijn kop tussen de knoppen
	_bord.position = Vector2(roundf((size.x - _bord.size.x) * 0.5), roundf(boven + maxf(0.0, (hoog - 90.0 * p - boven - b) * 0.55)))
	_komma.position = Vector2(_bord.size.x * 0.5, 2.0 * p)
	_komma.scale = Vector2(p, p)

## Op de rechterbladzij: bovenaan het bord met Komma erop, tussen de knoppen, en onderin het tekenvlak. Ertussen past een hint.
func _leg_boek() -> void:
	var r := bladzij_rechts()
	var p := r.size.x / 270.0
	_leg_toneel()
	_bord.maat = 32 if r.size.x > 420.0 else 28
	_bord.leg(r.size.x - 24.0)
	_bord.position = Vector2(roundf(r.get_center().x - _bord.size.x * 0.5), Hoofd.randen[1] + 78.0)
	_komma.position = Vector2(_bord.size.x * 0.5, 2.0 * p)
	_komma.scale = Vector2(p, p)
	var onder := r.end.y - Hoofd.randen[3] - 14.0
	_vlak.size = Vector2(minf(r.size.x - 24.0, 440.0), minf(onder - _bord.position.y - _bord.size.y - HINT, 440.0))
	_vlak.position = Vector2(roundf(r.get_center().x - _vlak.size.x * 0.5), _vlak_y())

func _vlak_y() -> float: return size.y - Hoofd.randen[3] - 14.0 - _vlak.size.y if Hoofd.boek else _hoog() + 13.0

func _leg_toneel() -> void:
	var p := size.x / 270.0
	var t := smoothstep(0.0, 1.0, _zoom) if not Hoofd.boek else 1.0      # op zijn eigen bladzij is het toneel altijd dichtbij
	var groot := p * lerpf(1.0, DICHTBIJ, t)
	var hoog := lerpf(_hoog(), minf(size.y, HOOGST * p * DICHTBIJ), t)
	_toneel.scale = Vector2(groot, groot)
	_toneel.position.x = -LINKS * groot * t
	if Hoofd.boek: _toneel.leg(hoog / groot, LINKS, size.x / groot)
	else: _toneel.leg(hoog / groot)
	_tafel.position = Vector2(0.0, hoog)
	_tafel.size = Vector2(size.x, maxf(0.0, size.y - hoog))

func _wijs_naar(figuur: String) -> float:
	var n := _toneel.wie(figuur)
	if Hoofd.boek and n != null and n == _komma: return n.global_position.x - global_position.x      # hij zit op het bord, op de rechterbladzij
	return clampf(n.global_position.x - global_position.x if n != null else size.x * 0.5, 30.0, size.x - 30.0)

# ------------------------------------------------------------------ het verloop

func speel() -> void:
	for i in range(nr, borden.size()):
		nr = i
		await _een_bord()
		_hulp = false
		nieuwe_opgave()
		strook.koppen.ruim_op()
		if i + 1 < borden.size():
			nr = i + 1
			_naar("lees")
	var slot: Array = invoer.get("slot", [])
	if not slot.is_empty(): await _slot(slot)
	af("goed")

func _een_bord() -> void:
	var id: String = borden[nr]["id"]
	var q := _q()
	_anders = 0
	_bord.hang(q["na"], Regels.gat(id))
	_toneel.begin(id, q)
	_komma.show()
	_leg()
	await _zwaai_in()
	if stap != "lees" or borden[nr]["gelezen"]: await _vlug(_toneel.gebeurt)
	if stap == "lees":
		if not borden[nr]["gelezen"]:
			await _lees(Regels.zin(id, "voor"), invoer.get("weer" if int(invoer.get("keer", 0)) > 0 and invoer.has("weer") else "begin", []) if nr == 0 and oud.is_empty() else [])
			await _kijk(_toneel.gebeurt)
			await strook.zeg(Regels.zeg(id, "zeg_voor"))
		_naar("schrijf")
	if stap == "schrijf":
		await _schrijf(q["letter"])
		await _kijk(_toneel.word)
		_naar("na")
	else:
		_bord.kier = 1.0
		_bord.staat = true
		_bord.lucht = Bord.DICHT
		await _vlug(_toneel.word)
	_bord.begin_lezen()
	await _lees(Regels.zin(id, "na"))
	await _kijk(_toneel.grap)
	await strook.zeg(Regels.zeg(id, "zeg_na"))

func _naar(s: String) -> void:
	stap = s
	bewaar.emit(toestand())

func _lees(zin: Array, eerst := []) -> void:
	deel = "leest"
	await strook.vraag([zin], {"per_woord": true, "zeg": eerst})

## Alleen kijken: er valt even niets te doen, dus het toneel komt dichterbij.
func _kijk(wat: Callable) -> void:
	deel = "kijkt"
	bezig = true
	_dichtbij = true
	await wat.call()
	_dichtbij = false
	while _zoom > 0.2 and not Hoofd.rust: await get_tree().process_frame
	bezig = false

func _vlug(wat: Callable) -> void:
	_toneel.vlug = true
	await wat.call()
	_toneel.vlug = false

func _zwaai_in() -> void:
	bezig = true
	if not Hoofd.rust:
		var y := _bord.position.y
		_bord.position.y = -_bord.size.y - 40.0
		Geluid.speel("touw")
		await create_tween().tween_property(_bord, "position:y", y, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).finished
		_bord.zwaai(0.05)
	bezig = false

func _schrijf(letter: String) -> void:
	bezig = true
	deel = "schrijft"
	_bord.begin_lezen()
	Geluid.speel("krak")
	await _toneel.gaat(_bord, {"kier": 1.0}, 0.45, Tween.TRANS_BACK)
	var y := _vlak_y()
	_vlak.position.y = y + 340.0 if not Hoofd.boek else size.y + 20.0
	_vlak.vraag(letter, "hoofd")                             # de letter maken duurt op een oude tablet even: dan beweegt er nog niets
	_vlak.show()
	await get_tree().process_frame
	Geluid.speel("schuif")
	await _toneel.gaat(_vlak, {"position:y": y}, 0.35, Tween.TRANS_BACK)
	_vlak.position.y = _vlak_y()
	bezig = false
	await _vlak.klaar
	bezig = true
	_vondsten.append("letters/%s/%s" % [letter, _vlak.hoe])
	_vondsten.append("letterbord/%s/%s" % [borden[nr]["id"], "hulp" if _hulp else "zelf"])
	geschreven += letter
	_komma.doe("juich", 1.6)
	var g := _bord.gat_vak()
	await _vlak.spring(Rect2(_bord.global_position + g.position, g.size))
	_bord.staat = true
	_bord.sluit()
	_bord.zwaai(0.06)
	_vlak.hide()
	await wacht(350)

## Alles staat er nog een keer, en op het bord hangen de letters die het kind schreef.
func _slot(slot: Array) -> void:
	bezig = true
	_bord.hang_los(geschreven)
	_bord.zwaai(0.06)
	_leg()
	await _toneel.feest(borden.map(func(b: Dictionary) -> String: return b["id"]))
	Geluid.speel("gelukt")
	_komma.houding = "juich"
	bezig = false
	deel = "slot"
	await strook.zeg(slot)

# ------------------------------------------------------------------ onder het schrijven

## Het spoor waait weg, of er gloeit een stukje. Komma zegt er per bord een keer iets bij, en nooit dat het fout was.
func _op_nog_niet(soort: String) -> void:
	if soort == "stuk":
		_zeg_op_het_toneel(Regels.STUK)
		return
	_anders += 1
	_hulp = true
	_komma.doe("lacht", 0.8)
	if _anders == 1: _zeg_op_het_toneel(Regels.ANDERS[nr % 2])
	poging(false)

func _zeg_op_het_toneel(z: Array) -> void: zeg_los({"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})

## Onder het bord waar Komma op zit: dan blijft het tekenvlak vrij.
func leg_los(b: SpreekBallon) -> void:
	var breed := minf((size.x if not Hoofd.boek else bladzij_rechts().size.x) - 32.0, 400.0)
	b.size = Vector2(breed, SpreekBallon.hoogte(b.tekst(), breed))
	b.position = Vector2((size.x - breed) * 0.5, _bord.position.y + _bord.size.y + 12.0)
	if Hoofd.boek: b.position.x = _bord.position.x + (_bord.size.x - breed) * 0.5
	b.punt = 0.5

## De eerste hint laat het lege plekje gloeien, de tweede laat de letter zien, en bij de derde schrijft het potlood hem voor.
func bij_hint(welke: int) -> void:
	_hulp = true
	_bord.gloei()
	if deel == "schrijft" and welke >= 2 and _vlak.hoe != "over": _vlak.vraag(_vlak.teken, "over")

func doe_voor() -> void: await _vlak.doe_voor()

# ------------------------------------------------------------------ voor de automatische speler, en een tik op het toneel

func zet() -> Dictionary: return {"lees": 1} if strook.leest() else _vlak.zet() if deel == "schrijft" else {}
## Een kras dwars over het vlak: die waait weg.
func omweg() -> Dictionary: return {"sleep": ["kras_van", "kras_naar"]} if deel == "schrijft" and _anders == 0 and not _vlak.zet().is_empty() else {}

func vlakken() -> Dictionary:
	var uit := super()
	if deel != "schrijft": return uit
	var r := Rect2(_vlak.position, _vlak.size)
	return uit.merged(_vlak.vlakken(self)).merged({"kras_van": Rect2(r.position + Vector2(20, 20), Vector2(44, 44)), "kras_naar": Rect2(r.end - Vector2(64, 64), Vector2(44, 44))})

func stand() -> Dictionary: return super().merged({"bord": {"nr": nr, "id": borden[nr]["id"], "stap": stap}, "teken": _vlak.stand() if deel == "schrijft" else {}})

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or bezig: return
	if Rect2(_bord.position + _komma.position - Vector2(24, 40) * _komma.scale, Vector2(48, 44) * _komma.scale).has_point(e.position) and _komma.visible:
		Geluid.speel("piepmuis")
		_komma.doe("juich", 0.9)
		_bord.zwaai(0.03)
	else: _toneel.tik(e.position / _toneel.scale)

func _process(delta: float) -> void:
	super(delta)
	if Hoofd.boek: strook.koppen.boven = maxf(strook.koppen.boven, _bord.position.y + _bord.size.y + 14.0)
	_sterren.stap(delta)
	_raam.clip_contents = _komma.get_parent() == _bord       # springt hij van het bord op het toneel, dan mag hij over de vouw
	var zoom := float(_dichtbij) if Hoofd.rust else move_toward(_zoom, float(_dichtbij), delta * 2.4)
	if zoom != _zoom:
		_zoom = zoom
		_leg_toneel()
	var figuur := strook.wie() if strook.zegt() else ""
	for f: String in ["komma", _sprak, figuur]:
		var n := _toneel.wie(f)
		if n == null: continue
		n.praat = f == wie_praat()
		if figuur != _sprak and f == figuur and HOUDING.has(strook.gevoel()) and n.houding != "slaapt": n.doe(HOUDING[strook.gevoel()], 1.1)
	_sprak = figuur
