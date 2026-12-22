# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De wasbeer: Tinus, de stationschef. Rechtop, rond als een peer, met een donker maskertje, wangplukken en een dikke geringde staart die
## achter hem omhoog krult. Rode pet, blauw jasje, fluitje aan een rood koord en een veel te groot zakhorloge aan een ketting.
## Getekend met gladde vormen, zie kern/dier_rond.gd; ogen, neus, bek, fluitje en horloge zijn losse pixels.
##
## Grapje, drie stukjes achter elkaar: doe("klok", 900) hij kijkt op zijn horloge; doe("schud", 1100) hij schudt eraan;
## doe("veer", 900) er springt een veertje uit en hij schrikt.

const ROOD := Color("#D9655D")
const MARINE := Color("#5873AB")
const MARINE_D := Color("#475A8A")
const GOUD := Color("#F4CB58")
const GOUD_D := Color("#C08A3E")
const GOUD_R := Color("#80552F")
const PLAAT := Color("#FFF8E6")
const INKT := Color("#4A3A3E")

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B3A8A4"), "d": Color("#6E5F66"), "e": Color("#8E7E83"), "l": Color("#F6EEE4"), "t": Color("#7F7075"), "s": Color("#D8CCC3")},
		"loop": [1.05, 0.44, 1.8],
		"staat": "twee",
		"huid": Color("#6E5F66"),
		"plek": "station",
		"eigen": {
			"klok": {"hx": 1, "hy": -1, "oor": "vooruit", "staart": "mid", "oog": -1, "klok": "kijk"},
			"schudA": {"hx": 0, "hy": 0, "oor": "vooruit", "staart": "l", "oog": 1, "klok": "schudA"},
			"schudB": {"hx": 0, "hy": 0, "oor": "vooruit", "staart": "r", "oog": 1, "klok": "schudB"},
			"veerA": {"hx": -1, "hy": 1, "oor": "perk", "staart": "r", "oog": 4, "mond": 3, "klok": "veerA"},
			"veerB": {"hx": 0, "hy": 0, "oor": "hang", "staart": "mid", "oog": 0, "mond": 2, "klok": "veerB"},
		},
	}

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	if p["lig"]: _ligt()
	else: _staat()

func _staat() -> void:
	var hop := float(p.get("hop", 0))
	var zit: bool = p["zit"] > 0
	var arm := int(p.get("poot", 0))
	var juicht: bool = arm > 1 and p.get("steiger", 0)
	var happen := float(p["hy"]) < -3.0
	var sip: bool = p["mond"] == 2 and not p.has("klok")
	var schrik: bool = int(p["oog"]) == 4
	var klok := str(p.get("klok", ""))
	var stap := int(p["stap"])
	var heup := Vector3(-0.8, 7.0 + hop + (0.7 if p.get("zweef", 0) else 0.0), 0)
	var schuin := 0.03
	var knik := 0.0
	var zij := 0.0
	if zit: heup = Vector3(-2.2, 6.0, 0)
	if happen: schuin = 0.42 if hy > -6 else 0.60; knik = 0.26; heup.x -= 1.8
	if sip: schuin = 0.10; knik = 0.20
	if schrik: schuin = -0.08; knik = -0.10
	if stap > 0: schuin = 0.10; zij = 0.05 if stap == 1 else -0.05
	if juicht: knik = -0.10
	_staart(heup, zit, sip)
	_benen(heup, zit, hop, stap)
	var LIJF := _stelsel(heup, schuin, 0.0, zij)
	_T = LIJF
	_bol(Vector3(0, 0.6, 0), Vector3(7.0, 6.6, 7.6), C["b"], "lijf")
	_bol(Vector3(0, 7.0, 0), Vector3(5.2, 5.0, 6.2), C["b"], "lijf", 4.0)
	_kleur(Vector3(5.6, -1.4, 0), Vector3(4.6, 5.4, 4.8), C["l"], "lijf")
	_kleur(Vector3(0, 10.0, 0), Vector3(12, 10.6, 13), GOUD, "lijf")          # het jasje met zijn gouden zoom
	_kleur(Vector3(0, 10.0, 0), Vector3(11.6, 9.7, 12.6), MARINE, "lijf")
	_wijs("rug", Vector3(-5.0, 8.6, 0))
	var kop := Vector3(0.8 + hx * 0.7, 11.2 + (hy * 0.7 if not happen else 0.0), 0)
	_kop(LIJF * _stelsel(kop, knik, 0.46 if schrik or happen or klok != "" else 0.34, zij * -0.6))
	# de verre arm wijst en zwaait
	_T = LIJF
	var s := Vector3(0.4, 8.6, -5.0)
	var e := Vector3(1.0, 4.8, -8.4)
	var h := Vector3(3.8, 2.0, -8.0)
	if arm == 1: e = Vector3(5.6, 8.0, -7.0); h = Vector3(11.4, 9.6, -7.0)
	elif juicht: e = Vector3(1.4, 10.2, -10.8); h = Vector3(2.2, 16.4, -13.2 + (arm - 2) * 1.6)
	elif arm > 1: e = Vector3(1.6, 8.2, -10.4); h = Vector3(2.8, 14.0, -13.2) if arm == 2 else Vector3(4.2, 14.6, -10.8)
	elif schrik: e = Vector3(3.0, 8.4, -8.0); h = Vector3(5.4, 12.4, -7.8)
	elif happen: e = Vector3(3.8, 5.4, -7.0); h = Vector3(7.4, 3.6, -5.4)
	elif klok != "" and klok != "veerB": e = Vector3(3.6, 5.4, -6.6); h = Vector3(8.0, 4.8, -3.6)
	elif stap > 0: e.x += 1.4 if stap == 2 else -1.4; h.x += 3.0 if stap == 2 else -2.6
	elif p["mond"] == 3: e = Vector3(3.2, 5.6, -8.0); h = Vector3(7.0, 8.0, -7.6)
	elif p["mond"] == 1: e = Vector3(2.2, 6.2, -8.6); h = Vector3(4.6, 10.0 + hy * 0.4, -8.6)
	_arm(s, e, h, "arm_ver")
	# de arm die je ziet, met het horloge
	s.z = 5.0
	e = Vector3(0.6, 4.4, 8.8)
	h = Vector3(5.6, 2.4, 7.4)
	var kl := Vector3(8.8, 0.4, 5.0)
	if juicht: e = Vector3(1.0, 9.8, 10.2); h = Vector3(1.8, 15.6, 12.2 + (arm - 2) * -1.4); kl = Vector3(3.4, 14.6, 14.6)
	elif klok == "kijk": e = Vector3(2.6, 4.4, 7.8); h = Vector3(7.8, 4.8, 5.4); kl = Vector3(10.4, 5.0, 1.8)
	elif klok == "schudA": e = Vector3(2.6, 6.0, 8.0); h = Vector3(7.8, 7.4, 5.8); kl = Vector3(10.4, 7.8, 2.6)
	elif klok == "schudB": e = Vector3(2.6, 3.8, 8.0); h = Vector3(7.8, 2.4, 6.4); kl = Vector3(10.4, 2.2, 3.4)
	elif klok != "": e = Vector3(2.6, 4.4, 7.8); h = Vector3(7.8, 3.4, 5.4); kl = Vector3(10.4, 3.4, 2.4)
	elif stap > 0: e = Vector3(1.0 if stap == 1 else -1.0, 4.2, 8.8); h = Vector3(3.6 if stap == 1 else -0.6, 0.4, 9.6); kl = Vector3(7.6, 2.4, 1.6)
	elif happen: h = Vector3(4.4, 1.6, 9.0); kl = Vector3(6.0, -1.6, 9.4)
	_arm(s, e, h, "arm")
	_wijs("klok", kl)
	_wijs("ketting", Vector3(5.4, 5.6, -1.6))
	_wijs("koordL", Vector3(2.4, 11.0, -4.0))
	_wijs("koordR", Vector3(2.4, 11.0, 4.6))
	_wijs("fluit", Vector3(6.6, 6.6, 1.6))
	_ruim.assign([LIJF * Vector3(14, 14, -10), LIJF * Vector3(14, -8, 12), LIJF * Vector3(12, -10, 2)] if klok != "" else [LIJF * kl + Vector3(6, -3, 4)])

func _benen(heup: Vector3, zit: bool, hop: float, stap: int) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			_staf(heup + Vector3(2.0, -2.6, kant * 4.4), Vector3(7.6, 2.4, kant * 6.0), 3.0, 2.4, C["b"], g)
			_bol(Vector3(9.4, 2.9, kant * 6.4), Vector3(1.6, 3.0, 2.7), C["t"], g, 0.6)
			continue
		var y := hop * 0.55
		var x := 0.0
		if stap > 0:
			var voor := (stap == 1) == (kant < 0.0)
			x = 2.6 if voor else -2.0
			if voor: y += 1.0
		elif p.get("zweef", 0) and kant > 0.0: y += 1.2
		_staf(heup + Vector3(0.3, -2.6, kant * 3.5), Vector3(0.6 + x, 2.4 + y, kant * 4.4), 3.5, 2.7, C["b"], g)
		_bol(Vector3(1.8 + x, 1.7 + y, kant * 4.7), Vector3(4.0, 1.9, 3.0), C["t"], g, 0.6)

## Een dikke staart met ringen, die achter hem omhoog krult.
func _staart(heup: Vector3, zit: bool, sip: bool) -> void:
	var tz: float = {"l": -2.4, "r": 2.4}.get(p["staart"], 0.0)
	var l: Array = [Vector3(-4.6, -1.6, 0), Vector3(-9.0, -2.6, 0.4 + tz * 0.2), Vector3(-13.0, 1.8, 1.0 + tz * 0.6), Vector3(-14.0, 7.4, 1.4 + tz), Vector3(-16.6, 11.4, 1.8 + tz * 1.5)]
	if sip or p["staart"] == "laag": l = [Vector3(-4.6, -1.8, 0), Vector3(-8.4, -3.4, 0.8), Vector3(-12.0, -3.6, 2.4), Vector3(-15.4, -3.6, 4.6), Vector3(-18.2, -3.2, 7.4)]
	if zit: l = [Vector3(-3.4, -2.4, 1.6), Vector3(-7.4, -2.8, 3.6), Vector3(-9.6, -2.6, 7.4), Vector3(-9.4, -2.4, 11.6), Vector3(-7.4, -2.0, 15.0)]
	_ringen(l.map(func(q: Vector3) -> Vector3: return Vector3(q.x + heup.x, maxf(q.y + heup.y, 3.2), q.z)))

func _ringen(l: Array) -> void:
	_T = Transform3D.IDENTITY
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	for i in 14:
		var t := (i + 1) / 14.0 * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		_staf(vorig, w, _dik(i / 14.0), _dik((i + 1) / 14.0), C["d"] if i / 2 % 2 == 0 or i > 10 else C["s"], "staart", 0.3)
		vorig = w

static func _dik(t: float) -> float: return 2.0 + 2.0 * sin(minf(t * 1.25, 1.0) * PI * 0.56) - 1.7 * smoothstep(0.78, 1.0, t)

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	var r := (h - e).normalized()
	_staf(s, e, 2.5, 2.1, MARINE, g)
	_staf(e, h - r * 1.4, 2.1, 2.0, MARINE, g, 0.8)
	_staf(h - r * 1.0, h - r * 0.4, 2.1, 2.1, GOUD, g)
	_bol(h + r * 1.2, Vector3(2.2, 2.2, 2.2), C["t"], g, 0.3)

## De kop: brede wangen, een maskertje dat naar buiten afzakt, lichte wenkbrauwen, en de pet tussen de oren.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 4.6, 0), Vector3(6.2, 5.8, 7.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(1.8, 2.4, kant * 3.8), Vector3(4.3, 3.4, 4.0), C["b"], "kop", 1.6)
		_staf(Vector3(0.6, 2.4, kant * 5.6), Vector3(-0.8, 0.8, kant * 9.4), 2.6, 0.6, C["l"], "kop", 1.6)       # wangpluk
	_bol(Vector3(6.4, 1.9, 0), Vector3(3.6, 2.6, 3.5), C["l"], "kop", 0.8)
	if p["mond"] == 3: _bol(Vector3(5.8, 0.2, 0), Vector3(2.8, 2.0, 2.5), C["l"], "kop", 0.8)
	_kleur(Vector3(6.0, 3.4, 0), Vector3(6.6, 5.7, 10.0), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(5.0, 4.7, kant * 4.2), Vector3(5.0, 2.7, 4.3), C["d"], "kop", Vector3(kant * 0.42, 0, 0))
	_kleur(Vector3(5.4, 7.2, 0), Vector3(4.4, 3.4, 1.2), C["e"], "kop")
	_kleur(Vector3(8.4, 1.4, 0), Vector3(3.4, 2.5, 3.6), C["l"], "kop")
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.6, 9.0, kant * 6.6)
		match p["oor"]:
			"perk": m = Vector3(-0.4, 10.0, kant * 6.4)
			"hang": m = Vector3(-1.0, 7.2, kant * 7.8)
			"vooruit": m = Vector3(0.6, 9.2, kant * 6.5)
		var g := "oor%d" % kant
		_bol(m, Vector3(1.7, 3.0, 3.0), C["l"], g)
		_kleur(m + Vector3(-1.4, 0, 0), Vector3(2.0, 2.5, 2.5), C["b"], g)
		_kleur(m + Vector3(1.6, -0.2, 0), Vector3(1.7, 2.0, 2.0), C["d"], g)
	_wijs("neus", Vector3(9.8, 3.0, 0))
	_wijs("bek", Vector3(9.6, 0.6, 0))
	_wijs("oog_ver", Vector3(5.8, 5.4, -3.5))
	_wijs("oog", Vector3(5.8, 5.4, 3.5))
	_wijs("blos", Vector3(5.6, 1.6, 5.4))
	_T = t * _stelsel(Vector3(0.0, 9.6, 0), -0.04)
	_bus(Vector3(0, 0.2, 0), 1.0, 4.5, 4.4, GOUD, "pet", 0.3)
	_bus(Vector3(0, 2.7, 0), 1.9, 4.2, 4.7, ROOD, "pet", 0.8)
	_kleur(Vector3(4.6, 2.4, 0), Vector3(1.4, 1.1, 1.1), GOUD, "pet")
	_bol(Vector3(3.6, -0.7, 0), Vector3(3.2, 0.8, 4.1), MARINE_D, "klep")

func _ligt() -> void:
	var adem := 0.8 if p.get("adem", 0) else 0.0
	_ringen([Vector3(-9.0, 3.2, 1.0), Vector3(-10.5, 3.4, 7.0), Vector3(-5.0, 3.4, 11.4), Vector3(1.0, 3.2, 11.6), Vector3(5.6, 2.8, 10.4)])
	_T = _stelsel(Vector3(-3.4, 0, 0))
	_bol(Vector3(-2.2, 5.0 + adem * 0.5, 0), Vector3(7.2, 5.6 + adem, 7.6), C["b"], "lijf")
	_bol(Vector3(4.0, 4.4 + adem * 0.3, 0), Vector3(6.0, 4.8 + adem * 0.6, 6.6), C["b"], "lijf", 4.0)
	_kleur(Vector3(6.6, 5.0, 0), Vector3(8.0, 9, 9), GOUD, "lijf")
	_kleur(Vector3(7.2, 5.0, 0), Vector3(8.0, 9, 9), MARINE, "lijf")
	_wijs("rug", Vector3(-2, 10, 0))
	_arm(Vector3(6.4, 3.6, -5.0), Vector3(9.6, 2.4, -7.6), Vector3(14.0, 2.2, -5.6), "arm_ver")
	_arm(Vector3(6.4, 3.6, 5.0), Vector3(9.8, 2.4, 8.0), Vector3(14.2, 2.2, 7.6), "arm")
	_kop(_stelsel(Vector3(5.6, 2.2 + adem * 0.3, 0), 0.12, 0.36, 0.05))
	_wijs("klok", Vector3(15.4, 1.0, 13.4))
	_ruim = [Vector3(17, 0, 20)]

# ------------------------------------------------------------------ ogen, fluitje en horloge, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"r": Color("#CDBFBC"), "c": C["l"], "N": Color("#4A3B3F"), "n": Color("#8C7B7F"), "l": Color("#7C5E60"), "m": MOND, "t": TONG, "p": Color("#F0B4B4")}
	var staat_oog := int(p["oog"])
	if staat_oog in [1, 3]:                # dicht: een licht boogje op het masker
		var boog: Array = [["..cc..", ".c..c.", "c....c"], [".cc.", "c..c", "c..c"]] if staat_oog == 1 else [["c....c", ".c..c.", "..cc.."], ["c..c", "c..c", ".cc."]]
		_erop(img, z, "oog", boog[0], K, o, spiegel)
		_erop(img, z, "oog_ver", boog[1], K, o, spiegel)
	else:
		if staat_oog != 4:                 # een licht randje, anders verdwijnt het oog in het masker
			_erop(img, z, "oog", ["..rrr..", ".rrrrr.", "rrrrrrr", "rrrrrrr", "rrrrrrr", "rrrrrrr", ".rrrrr.", "..rrr.."], K, o, spiegel)
			_erop(img, z, "oog_ver", [".rrrr.", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", ".rrrr."], K, o, spiegel)
		_ogen_erop(img, z, o, spiegel)
	if staat_oog != 4: _erop(img, z, "blos", [".pp.", "pppp"], K, o, spiegel)
	_erop(img, z, "neus", [".Nn.", "NNnN", "NNNN", ".NN."], K, o, spiegel)
	_erop(img, z, "bek", {1: ["m....m", ".mmmm.", "..tt.."], 2: [".ll.", "l..l"], 3: [".mmmm.", ".mmmm.", ".mttm.", "..tt.."]}.get(int(p["mond"]), ["l..l", ".ll."]), K, o, spiegel)
	_spullen(img, z, o, spiegel)

func _spullen(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	# mag een pixel op deze diepte over het lijf heen? `los` = ook naast het lijf
	var vrij := func(naam: String, bij: float, los: bool) -> Callable:
		var diep := _naar(_punt[naam], 0).z + bij
		return func(u: Vector2i) -> bool:
			var x := u.x - 2
			if spiegel: x = int(z["b"]) - 1 - x
			var i: int = (u.y - 2) * int(z["b"]) + x
			if x < 0 or x >= z["b"] or u.y < 2 or u.y - 2 >= z["h"] or z["gr"][i] < 0: return los
			return z["t"][i] <= diep
	var zij := -1.0 if spiegel else 1.0
	var c := Vector2(_pix("klok", z, o, spiegel))
	var klok := str(p.get("klok", ""))
	var straal := 6.4 if klok != "" else 5.4
	var hoek: float = {"schudA": -0.5, "schudB": 0.5, "veerA": 0.25, "veerB": 0.12}.get(klok, float({"l": -0.2, "r": 0.2}.get(p["staart"], 0.0)))
	if not p["lig"]:
		var f := _pix("fluit", z, o, spiegel)
		for naam in ["koordL", "koordR"]: _lijn(img, Vector2(_pix(naam, z, o, spiegel)), Vector2(f), ROOD, vrij.call("fluit", 0.6, false))
		_erop(img, z, "fluit", ["swws", "wsww", ".sS."], {"w": Color("#FFFDF6"), "s": Color("#C9D3DC"), "S": Color("#8C98A8")}, o, spiegel)
		_ketting(img, Vector2(_pix("ketting", z, o, spiegel)), c + Vector2(sin(hoek), -cos(hoek)) * (straal + 2.0), vrij.call("ketting", 1.2, false))
	_klok(img, c, straal, hoek, vrij.call("klok", 3.0 if klok != "" else 1.5, true), klok != "", klok.begins_with("veer"))
	if klok.begins_with("schud"):
		for kant: float in [-1.0, 1.0]:
			for i in 2:
				for j in 5 - i * 2: _px(img, roundi(c.x + kant * (straal + 4.0 + i * 3 + (1.0 if j in [1, 2, 3] else 0.0))), roundi(c.y - 3.0 + j + i), Color("#FFF8E6"))
	if klok == "veerA": _veer(img, c + Vector2(12.0 * zij, -straal - 3.0), false, spiegel)
	if klok == "veerB": _veer(img, c + Vector2(12.0 * zij, straal + 3.0), true, spiegel)

func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, c)

func _lijn(img: Image, a: Vector2, b: Vector2, c: Color, mag: Callable) -> void:
	var n := maxi(1, ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for i in n + 1:
		var u := Vector2i(a.lerp(b, float(i) / n).round())
		if mag.call(u): _px(img, u.x, u.y, c)

func _ketting(img: Image, a: Vector2, b: Vector2, mag: Callable) -> void:
	var m := (a + b) * 0.5 + Vector2(0, 4.0)
	var was := Vector2i(-99, -99)
	var nr := 0
	for i in 40:
		var t := i / 39.0
		var u := Vector2i(a.lerp(m, t).lerp(m.lerp(b, t), t).round())
		if u == was: continue
		was = u
		nr += 1
		if mag.call(u): _px(img, u.x, u.y, GOUD if nr % 3 else GOUD_D)

## Het zakhorloge: een gouden rand, een witte plaat met wijzers, een knopje en een oogje erboven.
func _klok(img: Image, c: Vector2, r: float, hoek: float, mag: Callable, groot := false, stuk := false) -> void:
	var op := Vector2(sin(hoek), -cos(hoek))
	var top := c + op * (r + 1.2)
	for y in range(floori(c.y - r - 6), ceili(c.y + r + 3)):
		for x in range(floori(c.x - r - 6), ceili(c.x + r + 6)):
			var u := Vector2i(x, y)
			var q := Vector2(x + 0.5, y + 0.5)
			var a := q.distance_to(c)
			var kl: Color
			if a <= r - 1.5: kl = PLAAT if (q - c).dot(Vector2(0.5, -0.8)) > -r * 0.45 else Color("#EADFC8")
			elif a <= r: kl = GOUD.lerp(Color.WHITE, 0.35) if (q - c).dot(Vector2(0.6, -0.8)) > r * 0.5 else (GOUD if (q - c).dot(Vector2(0.6, -0.8)) > -r * 0.4 else GOUD_D)
			elif a <= r + 1.0: kl = GOUD_R
			elif q.distance_to(top) <= 1.6: kl = GOUD
			elif q.distance_to(top) <= 2.4: kl = GOUD_R
			else: continue
			if mag.call(u): _px(img, x, y, kl)
	var x0 := Vector2i(floori(c.x), floori(c.y))
	var wijzer := func(d: Vector2, k: Color) -> void: _lijn(img, Vector2(x0), Vector2(x0) + d.rotated(hoek), k, mag)
	wijzer.call(Vector2(0, -(r - 2.6)) if not stuk else Vector2(-1.4, r - 2.8), INKT)
	wijzer.call(Vector2(r - 3.4, 0) if not stuk else Vector2(1.6, r - 3.6), ROOD)
	if groot:
		for i in 4:
			var q := c + Vector2(0, -(r - 2.2)).rotated(hoek + i * PI / 2)
			if i > 0 and mag.call(Vector2i(q.floor())): _px(img, floori(q.x), floori(q.y), Color("#B9A48A"))

## Het springveertje: slingers van staal met een donker randje.
const VEER := [".kkkkkk.", "kWWWWWWk", ".kkkkSSk", "kSSkkkk.", "kWWWWWWk", ".kkkkSSk", "kSSkkkk.", "kWWWWWWk", ".kkkkkk."]

func _veer(img: Image, c: Vector2, ligt: bool, spiegel: bool) -> void:
	var rijen: Array = VEER
	if ligt:
		rijen = []
		for i in 8:
			var r := ""
			for j in VEER.size(): r += VEER[j][i]
			rijen.append(r)
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	var kl := {"k": Color("#5E5768"), "W": Color("#EDF4F8"), "S": Color("#B9C6D4")}
	for y in rijen.size():
		for x in (rijen[y] as String).length():
			if rijen[y][x] != ".": _px(img, roundi(c.x) - 4 + x, roundi(c.y) - 4 + y, kl[rijen[y][x]])
