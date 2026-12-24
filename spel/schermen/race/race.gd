# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De race: voorlezen is juichen. Een zin geeft vaart; bij een hindernis liggen kaartjes, en de loper doet wat het kind leest, ook als dat niet past: dat is
## de grap. Er is geen klok en niemand verliest: de ander loopt altijd vlak ervoor of erachter, en wie wint deelt.
##   {"loop": "slak"} de race van de slakken (Haast en Vlug, langs de moestuin)      {"loop": "paard"} rennen met Draf (en Flap, over het strand)
##   regels.gd   de rij stappen en alle zinnen (zinnen.json)      baan.gd   de baan en wie erop loopt      grappen.gd   wat er bij elke hindernis gebeurt

const Regels := preload("res://schermen/race/regels.gd")
const Baan := preload("res://schermen/race/baan.gd")
const Grappen := preload("res://schermen/race/grappen.gd")
const RUST := 0.70                         ## zo hoog in beeld ligt de baan als er geen vel is
const PER := {"slak": {"voor": 104.0, "vaart": 76.0, "s": 2.3, "kruip": 3.0, "mee": 34.0, "ver": 46.0}, "paard": {"voor": 132.0, "vaart": 760.0, "s": 3.1, "kruip": 15.0, "mee": 120.0, "ver": 78.0}}

var baan := Baan.new()
var grap: Grappen
var stappen: Array = []
var nr := 0
var goed := 0                              ## zoveel tips pasten er
var loop := "slak"
var _p := 4.0 / 3.0
var _per := {}
var _ligt := {}                            ## wat er straks op de weg ligt
var _grens := 0.0                          ## tot hier gaat hij vanzelf
var _rel := 60.0                           ## zo ver voor (of achter) wil de ander zijn
var _precies := false                      ## bij de vlag loopt hij daar precies: dan klopt wat Knol zegt
var _mis := 0                              ## zoveel tips pasten er niet
var _begonnen := false
var _hulp := false                         ## bij deze hindernis kwam er een hint
var _eerst: Array = []                     ## wat er nog gezegd wordt als de eerste zin er al ligt
var _wijst := -1                           ## het kaartje dat gloeit
var _gevonden: Array = []
var _woorden := 0
var _zwijgt := 0.0
var _praat_nu: Baan.Loper
var _was := ""
var _gloed := Gloed.new()

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("race: " + e)
	loop = Regels.loop(invoer) if not Regels.zinnen(Regels.loop(invoer)).is_empty() else "slak"
	_per = PER[loop]
	baan.begin(loop == "slak")
	maak_raam().add_child(baan)
	grap = Grappen.new(self, baan, loop)
	var verder := Regels.heel(invoer, oud.get("stappen"))
	stappen = oud["stappen"] if verder else Regels.opgaven(invoer)
	if verder and Regels.getal(oud.get("nr"), stappen.size()): nr = int(oud["nr"])
	if verder and Regels.getal(oud.get("goed"), 4): goed = int(oud["goed"])
	_begonnen = verder
	resized.connect(_leg)
	_leg()
	baan.voet = baan.voet_doel
	baan.af = float(nr) / stappen.size()
	baan._af = baan.af

func _leg() -> void:
	_p = size.x / 270.0
	baan.scale = Vector2(_p, _p)
	baan.zicht = Vector2(270, ceilf(size.y / _p))
	baan.boven = Hoofd.randen[1] / _p
	_hoog()

func gedraaid() -> void:
	_leg()
	baan.voet = baan.voet_doel

## De baan blijft altijd boven het vel; komen er zo kaartjes, dan gaat ze vast omhoog. In het boek ligt het vel ernaast, en blijft ze waar ze is.
func _hoog() -> void:
	baan.naast = Hoofd.boek
	if Hoofd.boek:
		baan.voet_doel = (size.y - Hoofd.randen[3]) * RUST / _p
		return
	baan.voet_doel = minf((size.y - Hoofd.randen[3]) * (RUST if deel != "kijkt" else 0.52), strook.bovenkant() - 30.0 if strook.is_inside_tree() else INF) / _p

# ------------------------------------------------------------------ het verloop

func speel() -> void:
	strook.wijs = _mond_van
	strook.toneel = 999.0                                 # het vel blijft zo laag als het kan: de rest is baan
	strook.woord.connect(_op_woord)
	add_child(_gloed)
	_gloed.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_leg_vooruit(true)
	if not _begonnen:
		_begonnen = true
		if loop == "slak": _reus("konijn@knol", baan.ik.x + 142.0, "schrik")
		var weer := int(invoer.get("keer", 0)) > 0
		var begin := _zinnen("weer" if weer else "begin")
		await _zeg(begin.slice(0, -1))
		_eerst = begin.slice(-1)
	while nr < stappen.size() and is_inside_tree():
		var s: Dictionary = stappen[nr]
		_wijst = -1
		_hulp = false
		hint_nr = 0
		match s["soort"]:
			"juich": await _juich(s)
			"hindernis": await _hindernis(s)
			"vlag":
				await _vlag(s)
				return

## De zinnen van een begin of slot: uit `in`, anders die van zinnen.json.
func _zinnen(wat: String) -> Array:
	if invoer.has(wat): return invoer[wat]
	var l: Array = Regels.zinnen(loop)[wat]
	return range(l.size()).map(func(i: int) -> Array: return Regels.dier(invoer, "%s%d" % [wat, i + 1], l[i]))

func _zeg(zinnen: Array) -> void:
	if zinnen.is_empty(): return
	var was := deel
	deel = "praat"
	await strook.zeg(zinnen)
	deel = was

## Vraagt een zin, en is klaar zodra die uit is: de loper gaat meteen, terwijl het vel nog wegzakt. Het volgende blad wacht daar vanzelf op.
func _lees(zinnen: Array, o := {}) -> Dictionary:
	while strook.bezig(): await wacht(0)
	strook.vraag(zinnen, o)
	var r := strook.ronde
	while await r.gebeurt != "goed": pass
	return {"keuze": r._voor, "hard": r.hard}

func _verder() -> void:
	nr += 1
	baan.af = float(nr) / stappen.size()

## Wat er na deze zin komt ligt al klaar, buiten beeld. `hier` = de race begint (weer) bij deze stap.
func _leg_vooruit(hier := false) -> void:
	var i := nr if stappen[nr]["soort"] != "juich" else nr + 1
	if i == nr and not hier: return
	var s: Dictionary = stappen[i]
	var x: float = baan.ik.x + _per["voor"] + (0.0 if i == nr else 26.0 + float(_per["vaart"]))
	if hier and i != nr: x += 110.0                      # aan het begin staat Knol daar nog te kijken
	_grens = baan.ik.x + 24.0
	if s["soort"] == "hindernis":
		_ligt = grap.leg(s["wat"], x)
		return
	x += 30.0
	_ligt = {"x": x}
	baan.zet({"rij": ["vlag0", "vlag1"], "ms": 260, "x": x, "r": -32.0})
	if loop == "slak":
		baan.zet({"beeld": "blok", "x": x + 74.0, "r": -5.0})
		_ligt["prijs"] = baan.zet({"beeld": "blad0", "x": x + 74.0, "r": -4.9, "y": -15.0})
		_reus("konijn@knol", x + 116.0, "blij", 1.0)
		_reus(speler, x - 62.0, "blij", 1.0)
	else:
		_ligt["prijs"] = baan.zet({"beeld": "stok", "x": x + 84.0, "r": -3.0})
		var dier := speler
		baan.zet({"maak": func(k: int) -> Platen.Plaat:
			var q := Kleren.plaat(Kleren.drager_van(dier), dier.get_slice("@", 0), ["juichA", "juichB"][k], 3)
			return q if q != null else Platen.dier(dier.get_slice("@", 0), ["juichA", "juichB"][k], 3, dier.get_slice("@", 1) if dier.contains("@") else ""),
			"rij": ["", ""], "ms": 210, "x": x + 124.0, "r": -30.0})

func _reus(plaat: String, x: float, gevoel: String, op := 0.0) -> void:
	baan.reuzen.append({"plaat": plaat, "gevoel": gevoel, "x": x, "op": op})
	if op == 0.0: grap.naar(baan.reuzen[-1], "op", 1.0, 0.6, Tween.TRANS_BACK, Tween.EASE_OUT)

func _juich(s: Dictionary) -> void:
	if nr > 0: _leg_vooruit()
	_rel = float(_per["ver"]) * 0.7
	deel = "juicht"
	_woorden = 0
	var zin: String = Regels.zinnen(loop)["juich"][int(s["zin"])]
	var u := await _lees([["sp_race_%s_juich%d" % [loop, int(s["zin"]) + 1], zin]], {"per_woord": true, "zeg": _eerst})
	_eerst = []
	if nr == 0: for d in baan.reuzen: grap.naar(d, "op", 0.0, 0.5)
	_verder()
	await _vaart(float(u["hard"]))
	poging(true)
	if int(s["na"]) >= 0: await _zeg([Regels.dier(invoer, "na%d" % (int(s["na"]) + 1), Regels.zinnen(loop)["na"][int(s["na"])])])

## De vaart die een zin geeft. Een harde stem maakt een grotere stofwolk, meer niet.
func _vaart(hard: float) -> void:
	bezig = true
	deel = "vaart"
	_rel = -float(_per["ver"])
	var ik := baan.ik
	var tot: float = _ligt["x"] - _per["voor"] - (30.0 if _ligt.has("prijs") else 0.0)
	var s: float = _per["s"]
	Geluid.speel("zwiep")
	Geluid.speel("zoef" if loop == "slak" else "hinnik")
	baan.ruiter.houding = "houd"
	baan.schud = 1.6
	grap.naar(baan, "strepen", 1.0, 0.15)
	var n := 5 + int(10.0 * hard)
	for i in 6: grap._los_later(i * s / 7.0, func() -> void:
		baan.stof(ik.x - 22.0, 2.0, 0.0, n, ["stof0", "stof1", "blaadje0"] if loop == "slak" else ["stof0", "schuim1", "stof1", "schuim2"], 44.0 + 50.0 * hard, Color("e2c290") if loop == "slak" else Color("fbeccb"))
		if loop == "slak": baan.los("blaadje%d" % (i % 3), ik.x + 150.0, 6.0, -20.0 - 14.0 * i, Vector2(-190, 10 - 8 * i), 1.2)
		Geluid.speel("poef" if loop == "slak" else "hoeven", -6.0))
	if loop == "slak":
		var mier := baan.zet({"rij": ["mier/loop0", "mier/loop1"], "ms": 90, "x": ik.x + 34.0, "r": 21.0})
		grap.naar(mier, "x", ik.x + 62.0, s * 2.0, Tween.TRANS_LINEAR)
	grap._los_later(s * 0.72, func() -> void: grap.naar(baan, "strepen", 0.0, s * 0.28))
	await grap.ga(tot, s, "vaart" if loop == "slak" else "galop", Tween.TRANS_QUAD if loop == "slak" else Tween.TRANS_SINE)
	baan.strepen = 0.0
	baan.ruiter.doe("juich", 1.0)
	_grens = ik.x
	bezig = false

func _hindernis(s: Dictionary) -> void:
	bezig = true
	deel = "kijkt"
	_rel = _per["ver"]
	baan.ik.doe("oog2" if loop == "slak" else "oor1", 1.4)
	baan.ruiter.doe("wijs", 1.4)
	await wacht(900)
	bezig = false
	var gehad := false
	var soort := "lol"
	while soort == "lol":
		deel = "kiest"
		_woorden = 0
		if _mis == 2 and hint_nr == 0: _los_hint()
		var u := await _lees(Regels.kaartjes(invoer, s, gehad))
		soort = Regels.soorten(s, gehad)[int(u["keuze"])]
		_wijst = -1
		bezig = true
		deel = "doet"
		if soort != "lol": break
		gehad = true
		var l := int(s["lol"])
		grap.zeg = func() -> void: await _zeg([Regels.dier(invoer, "lol%d" % (l + 1), Regels.zinnen(loop)["lol"][l].slice(1))])
		await grap.lol(l)
		bezig = false
	grap.laat_los()
	grap.zeg = func() -> void: await _zeg([Regels.dier(invoer, s["wat"] + "_zeg", Regels.zinnen(loop)["hindernissen"][s["wat"]][2])])
	await grap.doe(s["wat"], _ligt, soort == "goed")
	bezig = false
	_grens = baan.ik.x
	_verder()
	if soort == "goed":
		goed += 1
		_gevonden.append(Regels.vondst(invoer, s["wat"], not _hulp))
		Geluid.speel("gelukt")
		baan.ruiter.doe("juich", 1.2)
		baan.ik.doe("blij" if loop == "slak" else "blij0", 0.7)
		await wacht(500)
	else: _mis += 1
	await poging(true)

## Ging het al twee keer anders, dan zegt Komma vanzelf waar je op kunt letten, zolang er nog iets op de weg ligt.
func _los_hint() -> void:
	while not strook.leest(): await wacht(0)
	geef_hint()

## Het laatste stukje: de ander ligt voor, en dan ...
func _vlag(s: Dictionary) -> void:
	bezig = true
	deel = "vlag"
	grap.laat_los()
	var wie: String = s["alles"] if goed >= stappen.filter(func(q: Dictionary) -> bool: return q["soort"] == "hindernis").size() else s["anders"]
	var ik := baan.ik
	var ver: float = _per["ver"]
	_rel = baan.ander.x - ik.x
	_precies = true
	if wie == "samen" and loop == "paard": grap.naar(baan.ander, "r", 18.0, 0.7)      # anders staat Flap achter het paard
	await grap.naar(self, "_rel", ver * (0.6 if wie != "ander" else -0.6), 0.7)
	var eind: float = {"jij": -0.7 * ver, "samen": baan.neus(ik) - baan.neus(baan.ander), "ander": 0.8 * ver}[wie]
	grap._los_later(0.5, func() -> void: grap.naar(self, "_rel", eind, 1.7))
	Geluid.speel("zwiep")
	baan.ruiter.houding = "houd"
	grap.naar(baan, "strepen", 0.8, 0.2)
	await grap.ga(float(_ligt["x"]) + (26.0 if wie != "ander" else 8.0), 2.4, "vaart" if loop == "slak" else "galop", Tween.TRANS_SINE)
	if Hoofd.rust:
		_rel = eind
		baan.ander.x = ik.x + eind
	baan.strepen = 0.0
	baan.af = 1.0
	Geluid.speel("juich")
	Geluid.speel("gelukt")
	for i in 5: grap._los_later(i * 0.3, func() -> void:
		baan.stof(float(_ligt["x"]) + randf_range(-60, 60), 10.0, -60.0, 14, ["blaadje0", "blaadje1", "blaadje2"] if loop == "slak" else ["schuim0", "schuim1", "schuim2"], 90.0))
	baan.ruiter.gewoon = "juich"
	baan.ruiter.houding = "juich"
	baan.ander.doe("blij", 2.6)
	ik.houding = "blij"
	await wacht(1300)
	if wie == "jij" and loop == "slak": ik.gewoon = "slaap"
	ik.houding = ik.gewoon
	await _zeg([Regels.dier(invoer, "vlag_" + wie, Regels.zinnen(loop)["vlag"][wie])])
	if wie != "jij": baan.ruiter.gewoon = "blij"
	if loop == "slak":                                    # en dan eet iedereen van het blad
		var q: Dictionary = _ligt["prijs"]
		q.merge({"x": ik.x + 40.0, "y": 0.0, "r": 3.0}, true)
		if wie != "jij": ik.gewoon = "hap"
		baan.ander.gewoon = "hap"
	elif wie == "ander": _ligt["prijs"]["beeld"] = "halve"
	ik.houding = ik.gewoon
	await _zeg(_zinnen("slot"))
	bezig = false
	deel = "slot"
	_woorden = 0
	await strook.vraag([["sp_race_%s_lees" % loop, Regels.zinnen(loop)["lees"]]], {"per_woord": true})
	bezig = true
	await _zeg(_zinnen("na_lees"))
	af("goed")

# ------------------------------------------------------------------ het contract

func toestand() -> Dictionary: return {"stappen": stappen.duplicate(true), "nr": nr, "goed": goed}
func vondsten() -> Array: return _gevonden

func _kaart(soort: String) -> int:
	return Regels.soorten(stappen[nr], strook.ronde.kaarten.get_child_count() < stappen[nr]["kaarten"].size()).find(soort) + 1

func zet() -> Dictionary:
	if bezig or not strook.leest(): return {}
	return {"lees": _kaart("goed") if deel == "kiest" else 1}

func omweg() -> Dictionary:
	return {"lees": _kaart("ander")} if not bezig and deel == "kiest" and strook.leest() else {}

func bij_hint(welke: int) -> void:
	_hulp = true
	if welke == 3: _wijst = _kaart("goed") - 1

# ------------------------------------------------------------------ elk beeld

## Elk woord dat het oor hoort: zijn ogen of oren gaan verder omhoog, en hij gaat een pasje vlugger.
func _op_woord(_zin: int, _nr: int, _gehoord: bool) -> void:
	_woorden += 1
	_zwijgt = 0.0
	var ik := baan.ik
	if deel == "juicht": ik.doe("oog%d" % mini(4, 1 + _woorden / 2) if loop == "slak" else "oor1" if _woorden < 4 else "oor2", 2.6)
	else: ik.doe("oog1" if loop == "slak" else "oor1", 1.6)
	if deel == "juicht" and not Hoofd.rust: ik.x += 1.0 if loop == "slak" else 3.0

func _mond_van(wie: String) -> float:
	var l: Baan.Loper = {baan.ik.wie: baan.ik, baan.ander.wie: baan.ander, "komma": baan.ik}.get(wie)
	var x := size.x * 0.8
	if l != null: x = baan.punt(l.x + (16.0 if wie != "komma" else -4.0)).x * _p
	elif wie == "knol" and not baan.reuzen.is_empty(): x = (float(baan.reuzen[0]["x"]) - baan.cam) * _p
	elif wie == "beestje": x = baan.punt(baan.ik.x - 12.0).x * _p
	elif _ligt.has("x"): x = baan.punt(_ligt["x"]).x * _p
	return clampf(x, 30.0, size.x - 30.0)

## Wie iets zegt beweegt zijn mond, als hij staat: wie ligt of zwemt blijft zoals hij is.
func _laat_monden() -> void:
	var l: Baan.Loper = {baan.ik.wie: baan.ik, baan.ander.wie: baan.ander, "komma": baan.ruiter}.get(strook.wie()) if strook.praat() else null
	for d in baan.reuzen: d["praat"] = strook.praat() and strook.wie() == "knol" and d["plaat"] == "konijn@knol"
	if l == _praat_nu: return
	if _praat_nu != null and _praat_nu.houding == "praat": _praat_nu.houding = _was
	_praat_nu = l
	if l == null or not l.houding in [l.gewoon, "blij", "kijk", "praat0", "oog4", "zit", "juich", "stap"] or l.houding == "slaap": return
	l.na = 0.0
	_was = l.houding
	l.houding = "praat"

func _process(delta: float) -> void:
	super(delta)
	_hoog()
	_laat_monden()
	var ik := baan.ik
	var ander := baan.ander
	if strook.leest() and deel in ["juicht", "kiest"]:            # hij gaat vanzelf, tot de volgende plek waar iets te lezen is
		_zwijgt += delta
		if deel == "juicht" and ik.x < _grens and ik.na <= 0.0:
			ik.houding = "kruip" if loop == "slak" else "stap"
			ik.haast = 0.6
			ik.x += float(_per["kruip"]) * delta
		elif ik.na <= 0.0:
			ik.haast = 1.0
			ik.houding = ik.gewoon
			if _zwijgt > 7.0:                                       # en wacht daar: hij kijkt om zich heen, of wuift met een oog
				_zwijgt = 0.0
				ik.doe(["kijk", "oog3", "hap"][randi() % 3] if loop == "slak" else ["kijk", "buig", "klop"][randi() % 3], 1.6)
	# de ander rekent niet: hij wil vlak voor of vlak achter zijn, en loopt nooit terug: dan wacht hij, en eet wat
	var gat := ik.x + _rel + (7.0 * sin(Time.get_ticks_msec() / 1700.0) if not _precies else 0.0) - ander.x
	if gat > 1.0 and not Hoofd.rust:
		var v := maxf(float(_per["mee"]), gat * 1.8) if not _precies else gat / delta
		ander.x += minf(gat, v * delta)
		if ander.na <= 0.0 and ander != _praat_nu: ander.houding = "kruip" if loop == "slak" else "ren" if v > 130.0 else "stap"
		ander.haast = clampf(v / 40.0, 0.8, 3.0) if loop == "slak" else 1.0
	elif ander.na <= 0.0 and ander != _praat_nu:
		ander.haast = 1.0
		ander.houding = "hap" if gat < -14.0 and loop == "slak" else ander.gewoon
	if Hoofd.rust: ander.x = maxf(ander.x, ik.x + _rel)
	_gloed.vak = strook.kaart(_wijst) if _wijst >= 0 and strook.leest() else Rect2()

## Een tik op een loper: hij doet iets terug. Praat er iemand, dan is een tik op het toneel verder.
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed): return
	if strook.zegt(): strook.tik()
	elif not bezig:
		if baan.vak(baan.ik).grow(4).has_point(e.position / _p):
			baan.ik.doe("huis" if loop == "slak" else "blij1", 0.7)
			Geluid.speel("plop" if loop == "slak" else "hinnik")
		elif baan.vak(baan.ander).grow(4).has_point(e.position / _p):
			baan.ander.doe("blij", 1.0)
			Geluid.speel("giechel" if loop == "slak" else "woef")

## De derde hint: een gouden rand om het kaartje, en een pijltje dat ernaar wijst.
class Gloed extends Control:
	var vak := Rect2():
		set(w):
			if w != Rect2() or vak != Rect2(): queue_redraw()
			vak = w
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _draw() -> void:
		if vak == Rect2(): return
		var a := 0.65 + 0.35 * sin(Time.get_ticks_msec() / 180.0)
		for i in 4: draw_rect(vak.grow(1.0 + i * 2.0), Color("edb952", a * (1.0 - i * 0.22)), false, 3.0)
		var q := Platen.plaat("race", "pijltje")
		if q != null: draw_texture_rect(q.tex, Rect2(Vector2(vak.end.x - 44.0, vak.position.y - 20.0 + 4.0 * a), q.maat() * 2.5), false)
