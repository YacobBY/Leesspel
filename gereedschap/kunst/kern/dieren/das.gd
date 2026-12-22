# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Rem de das, machinist van de vroege trein. Rechtop, smal en klein: een wit gezicht met een donkere streep door elk oog, een grijs lijf met een
## kort staartje, een blauwe pet met een gouden biesje, een blauw jasje met twee knopen, en in elk oor een pluk witte watten.
## Getekend met gladde vormen, zie kern/dier_rond.gd. Wat hij in de praatlijn doet (een stok berijden, een lamp losschroeven) staat in
## onderdelen/lijn.gd: die geeft in de houding een sleutel "arm" mee met waar zijn twee handen zijn.
##
## Grapje: doe("puf") hij blaast zijn wangen bol en trekt aan de fluit die er niet is.

const BLAUW := Color("#6C97CC")
const BLAUW_D := Color("#4E72A6")
const GOUD := Color("#F4CB58")
const WATTEN := Color("#FFFFFF")

func _init() -> void: groot = 0.88

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A5A1B0"), "d": Color("#565064"), "e": Color("#C9C5D0"), "l": Color("#FBF6F0"), "t": Color("#625B70")},
		"loop": [0.95, 0.44, 1.6],
		"staat": "twee",
		"huid": Color("#565064"),
		"plek": "station",
		"eigen": {
			"pufA": {"hx": 0, "hy": 1, "oor": "vooruit", "staart": "mid", "oog": 1, "mond": 3, "arm": [Vector3(2.4, 12.6, 8.6), Vector3(3.4, 2.4, -7.0)]},
			"pufB": {"hx": 0, "hy": 0, "oor": "rust", "staart": "l", "oog": 1, "mond": 1, "arm": [Vector3(3.0, 8.4, 9.4), Vector3(3.4, 2.4, -7.0)]},
		},
	}

func model() -> void:
	if p["lig"]: _ligt()
	else: _staat()

func _staat() -> void:
	var hop := float(p.get("hop", 0))
	var zit: bool = p["zit"] > 0
	var arm := int(p.get("poot", 0))
	var juicht: bool = arm > 1 and p.get("steiger", 0)
	var happen := float(p["hy"]) < -3.0
	var sip: bool = p["mond"] == 2
	var schrik: bool = int(p["oog"]) == 4
	var stap := int(p["stap"])
	var heup := Vector3(-0.6, 6.6 + hop + (0.7 if p.get("zweef", 0) else 0.0), 0)
	var schuin := float(p.get("schuin", 0.02))
	var knik := float(p.get("knik", 0.0))
	var zij := 0.0
	if zit: heup = Vector3(-1.6, 5.4 + hop, 0)
	if happen: schuin = 0.42 if hy > -6 else 0.60; knik = 0.26; heup.x -= 1.8
	if sip: schuin = 0.10; knik = 0.20
	if schrik: schuin = -0.08; knik = -0.10
	if stap > 0: schuin = 0.10; zij = 0.05 if stap == 1 else -0.05
	if juicht: knik = -0.10
	_staartje(heup)
	_benen(heup, zit, hop, stap)
	var LIJF := _stelsel(heup, schuin, 0.0, zij)
	_T = LIJF
	_bol(Vector3(0, 0.4, 0), Vector3(5.9, 6.0, 6.4), C["b"], "lijf")
	_bol(Vector3(0, 6.4, 0), Vector3(4.6, 4.8, 5.4), C["b"], "lijf", 3.6)
	_kleur(Vector3(4.8, -2.6, 0), Vector3(4.0, 4.0, 4.2), C["l"], "lijf")
	_kleur(Vector3(0, 9.4, 0), Vector3(12, 11.6, 13), BLAUW_D, "lijf")
	_kleur(Vector3(0, 9.6, 0), Vector3(11.6, 10.8, 12.6), BLAUW, "lijf")
	_wijs("rug", Vector3(-4.4, 8.0, 0))
	var kop := Vector3(0.7 + hx * 0.7, 10.4 + (hy * 0.7 if not happen else 0.0), 0)
	_kop(LIJF * _stelsel(kop, knik, float(p.get("draai", 0.46 if schrik or happen else 0.34)), zij * -0.6))
	_T = LIJF
	var s := Vector3(0.4, 7.8, -4.4)
	var e := Vector3(0.8, 4.4, -7.0)
	var h := Vector3(3.2, 1.8, -6.8)
	if arm == 1: e = Vector3(5.2, 7.4, -6.2); h = Vector3(10.6, 8.8, -6.2)
	elif juicht: e = Vector3(1.4, 9.4, -9.6); h = Vector3(2.2, 15.2, -12.0 + (arm - 2) * 1.6)
	elif arm > 1: e = Vector3(1.6, 7.6, -9.2); h = Vector3(2.8, 13.0, -12.0) if arm == 2 else Vector3(4.2, 13.6, -9.8)
	elif schrik: e = Vector3(3.0, 7.6, -7.2); h = Vector3(5.2, 11.2, -7.0)
	elif happen: e = Vector3(3.8, 5.4, -6.4); h = Vector3(7.4, 3.6, -5.0)
	elif stap > 0: e.x += 1.4 if stap == 2 else -1.4; h.x += 3.0 if stap == 2 else -2.6
	elif p["mond"] == 3: e = Vector3(3.2, 5.0, -7.0); h = Vector3(6.6, 7.0, -6.6)
	elif p["mond"] == 1: e = Vector3(2.2, 5.6, -7.6); h = Vector3(4.4, 9.0 + hy * 0.4, -7.6)
	var s2 := Vector3(0.4, 7.8, 4.4)
	var e2 := Vector3(0.8, 4.2, 7.2)
	var h2 := Vector3(3.0, 1.6, 7.0)
	if juicht: e2 = Vector3(1.0, 9.0, 9.0); h2 = Vector3(1.8, 14.4, 11.0 + (arm - 2) * -1.4)
	elif stap > 0: e2 = Vector3(1.0 if stap == 1 else -1.0, 4.2, 7.4); h2 = Vector3(3.6 if stap == 1 else -1.6, 1.0, 7.4)
	elif schrik: e2 = Vector3(3.2, 6.8, 7.0); h2 = Vector3(5.6, 10.0, 6.8)
	elif happen: h2 = Vector3(4.4, 1.6, 7.8)
	if p.has("arm"):                                         # [hand die je ziet, verre hand]; de elleboog zoekt zichzelf
		h2 = p["arm"][0]
		h = p["arm"][1]
		e2 = (s2 + h2) * 0.5 + Vector3(-0.6, -1.4, 2.2)
		e = (s + h) * 0.5 + Vector3(-0.6, -1.4, -2.2)
	_arm(s, e, h, "arm_ver")
	_arm(s2, e2, h2, "arm")
	_wijs("hand", h2)
	_wijs("hand_ver", h)
	_wijs("knoop1", Vector3(5.2, 5.6, 0.6))
	_wijs("knoop2", Vector3(5.9, 2.6, 0.6))
	_ruim.assign([LIJF * Vector3(8, 16, -8), LIJF * Vector3(8, -8, 9)])

func _benen(heup: Vector3, zit: bool, hop: float, stap: int) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			_staf(heup + Vector3(1.8, -2.4, kant * 3.6), heup + Vector3(8.4, -3.4, kant * 4.8), 2.5, 2.1, C["d"], g)
			_bol(heup + Vector3(10.0, -2.9, kant * 5.0), Vector3(1.5, 2.6, 2.3), C["t"], g, 0.6)
			continue
		var y := hop * 0.55
		var x := 0.0
		if stap > 0:
			var voor := (stap == 1) == (kant < 0.0)
			x = 2.4 if voor else -1.8
			if voor: y += 1.0
		elif p.get("zweef", 0) and kant > 0.0: y += 1.2
		_staf(heup + Vector3(0.3, -2.8, kant * 2.9), Vector3(0.5 + x, 2.2 + y, kant * 3.6), 2.8, 2.2, C["d"], g)
		_bol(Vector3(1.6 + x, 1.6 + y, kant * 3.8), Vector3(3.4, 1.7, 2.5), C["t"], g, 0.6)

func _staartje(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var tz: float = {"l": -2.0, "r": 2.0}.get(p["staart"], 0.0)
	var op := -2.2 if p["mond"] == 2 or p["staart"] == "laag" else 1.6
	var a := heup + Vector3(-4.6, -1.2, 0)
	_staf(a, a + Vector3(-3.6, op * 0.6, tz * 0.5), 2.3, 2.0, C["b"], "staart", 0.6)
	_staf(a + Vector3(-3.6, op * 0.6, tz * 0.5), a + Vector3(-6.4, op, tz), 2.0, 0.9, C["l"], "staart", 0.6)

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	var r := (h - e).normalized()
	_staf(s, e, 2.1, 1.8, BLAUW, g)
	_staf(e, h - r * 1.2, 1.8, 1.7, BLAUW, g, 0.8)
	_staf(h - r * 0.9, h - r * 0.3, 1.9, 1.9, BLAUW_D, g)
	_bol(h + r * 1.0, Vector3(1.9, 1.9, 1.9), C["t"], g, 0.3)

## De kop: smal, wit, met een streep door elk oog tot aan het oor; watten in de oren; de pet recht erop.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 4.6, 0), Vector3(5.8, 5.4, 6.4), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(0.6, 2.4, kant * 4.4), Vector3(-0.8, 0.8, kant * 7.4), 2.4, 0.7, C["l"], "kop", 1.6)
	_staf(Vector3(3.6, 2.2, 0), Vector3(8.6, 1.4, 0), 3.4, 2.3, C["l"], "kop", 1.6)
	if p["mond"] == 3: _bol(Vector3(5.6, -0.2, 0), Vector3(2.6, 1.8, 2.3), C["l"], "kop", 0.8)
	_kleur(Vector3(-5.2, 4.0, 0), Vector3(4.2, 9, 9), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(3.0, 5.4, kant * 3.7), Vector3(6.4, 5.0, 1.75), C["d"], "kop", Vector3(kant * 0.10, kant * -0.30, 0))
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.6, 8.2, kant * 6.2)
		match p["oor"]:
			"perk": m = Vector3(-0.4, 9.2, kant * 6.0)
			"hang": m = Vector3(-1.0, 6.6, kant * 7.2)
			"vooruit": m = Vector3(0.4, 8.4, kant * 6.1)
		var g := "oor%d" % kant
		_bol(m, Vector3(1.6, 2.9, 2.9), C["l"], g)
		_kleur(m + Vector3(1.2, -0.4, 0), Vector3(2.4, 2.5, 2.5), C["d"], g)
		_kleur(m + Vector3(-1.4, -0.2, 0), Vector3(1.9, 2.4, 2.4), C["b"], g)
		_bol(m + Vector3(1.4, -0.7, kant * 0.5), Vector3(1.1, 1.2, 1.4), WATTEN, "watten%d" % kant)
		_bol(m + Vector3(1.4, -0.3, kant * 2.0), Vector3(0.9, 0.9, 1.1), WATTEN, "watten%d" % kant)
	_wijs("neus", Vector3(10.4, 2.4, 0))
	_wijs("bek", Vector3(9.4, 0.0, 0))
	_wijs("oog_ver", Vector3(5.2, 5.0, -3.2))
	_wijs("oog", Vector3(5.2, 5.0, 3.2))
	_wijs("blos", Vector3(4.8, 1.6, 4.9))
	_T = t * _stelsel(Vector3(0.0, 9.0, 0), -0.04)
	_bus(Vector3(0, 0.0, 0), 0.9, 4.5, 4.5, BLAUW_D, "pet", 0.3)
	_bus(Vector3(0, 0.95, 0), 0.4, 4.7, 4.7, GOUD, "pet", 0.2)
	_bus(Vector3(-0.2, 2.6, 0), 1.6, 5.2, 4.4, BLAUW, "pet", 1.2)
	_bol(Vector3(3.4, -0.7, 0), Vector3(3.2, 0.7, 3.8), BLAUW_D, "klep")

func _ligt() -> void:
	var adem := 0.8 if p.get("adem", 0) else 0.0
	_T = Transform3D.IDENTITY
	_staf(Vector3(-9.6, 3.4, 0), Vector3(-13.6, 2.4, 1.6), 2.2, 1.0, C["l"], "staart", 0.6)
	_T = _stelsel(Vector3(-3.0, 0, 0))
	_bol(Vector3(-2.2, 4.6 + adem * 0.5, 0), Vector3(6.4, 5.0 + adem, 6.4), C["b"], "lijf")
	_bol(Vector3(3.6, 4.0 + adem * 0.3, 0), Vector3(5.4, 4.3 + adem * 0.6, 5.6), C["b"], "lijf", 4.0)
	_kleur(Vector3(5.6, 5.0, 0), Vector3(8.0, 9, 9), BLAUW_D, "lijf")
	_kleur(Vector3(6.2, 5.0, 0), Vector3(8.0, 9, 9), BLAUW, "lijf")
	_wijs("rug", Vector3(-2, 9, 0))
	_wijs("knoop1", Vector3(0, -40, 0))
	_wijs("knoop2", Vector3(0, -40, 0))
	_arm(Vector3(6.0, 3.2, -4.4), Vector3(9.0, 2.2, -6.4), Vector3(13.0, 2.0, -4.8), "arm_ver")
	_arm(Vector3(6.0, 3.2, 4.4), Vector3(9.2, 2.2, 6.8), Vector3(13.2, 2.0, 6.4), "arm")
	_kop(_stelsel(Vector3(5.0, 2.0 + adem * 0.3, 0), 0.12, 0.36, 0.05))

# ------------------------------------------------------------------ ogen, neus en knopen, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"r": Color("#BDB6C4"), "c": C["l"], "N": Color("#4A3B3F"), "n": Color("#8C7B7F"), "l": Color("#7C5E60"), "m": MOND, "t": TONG, "p": Color("#F0B4B4"), "g": GOUD, "G": Color("#C08A3E")}
	var staat_oog := int(p["oog"])
	if staat_oog in [1, 3]:
		var boog: Array = [["..cc..", ".c..c.", "c....c"], [".cc.", "c..c", "c..c"]] if staat_oog == 1 else [["c....c", ".c..c.", "..cc.."], ["c..c", "c..c", ".cc."]]
		_erop(img, z, "oog", boog[0], K, o, spiegel)
		_erop(img, z, "oog_ver", boog[1], K, o, spiegel)
	else:
		if staat_oog != 4:
			_erop(img, z, "oog", ["..rrr..", ".rrrrr.", "rrrrrrr", "rrrrrrr", "rrrrrrr", "rrrrrrr", ".rrrrr.", "..rrr.."], K, o, spiegel)
			_erop(img, z, "oog_ver", [".rrrr.", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", ".rrrr."], K, o, spiegel)
		_ogen_erop(img, z, o, spiegel)
	if staat_oog != 4: _erop(img, z, "blos", [".pp.", "pppp"], K, o, spiegel)
	_erop(img, z, "neus", [".Nn.", "NNnN", "NNNN", ".NN."], K, o, spiegel)
	_erop(img, z, "bek", {1: ["m....m", ".mmmm.", "..tt.."], 2: [".ll.", "l..l"], 3: [".mmmm.", ".mttm.", "..tt.."]}.get(int(p["mond"]), ["l..l", ".ll."]), K, o, spiegel)
	for n in ["knoop1", "knoop2"]: _erop(img, z, n, ["gg", "gG"], K, o, spiegel)
