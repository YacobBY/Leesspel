# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Brom de beer: groot, rond en slaperig, met een gestreepte nachtmuts en een knuffelvosje onder zijn arm. Hij staat rechtop en loopt op
## vier poten; dan rijdt het vosje mee op zijn rug. Eigen grapje: `dutA dutB`, hij valt staand in slaap.
##
## Getekend met gladde vormen, zie kern/dier_rond.gd.
const Palet := preload("res://kern/palet.gd")

const MUTS := Color("#6FBFB0")
const MUTS_L := Color("#FFE9A0")       ## de lichte banen
const RAND := Color("#4F978A")
const POMPON := Color("#EDB952")
const VOS := Color("#EE8B50")
const VOS_D := Color("#8A5546")
const VOS_L := Color("#FFF3E2")
const BEL := Color("#CDEBF4")

func _init() -> void: groot = 0.94

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B98B68"), "d": Color("#8E6650"), "e": Color("#EDB5A0"), "l": Color("#F8E5C8"), "t": Color("#8E6650")},
		"loop": [0.95, 0.52, 1.3],
		"staat": "twee",
		"plek": "holleboom",
		"eigen": {
			"dutA": {"hx": 0, "hy": 0, "oor": "hang", "staart": "laag", "oog": 3, "dut": 1},
			"dutB": {"hx": 0, "hy": 0, "oor": "hang", "staart": "laag", "oog": 3, "dut": 2},
		},
	}

# ------------------------------------------------------------------------------ de beer

func model() -> void:
	_onder_arm = false
	if p["lig"]: _ligt()
	elif int(p["stap"]) > 0 or p.get("zweef", 0): _loopt()
	else: _staat()

## Van achteren steken er van het vosje onder zijn arm alleen losse stukjes uit; dan laten we het weg.
func _kijk(zicht: int) -> Dictionary:
	if zicht == 0 or not _onder_arm: return super(zicht)
	var alles := _vorm
	_vorm = alles.filter(func(q: Dictionary) -> bool: return not (q["g"] as String).begins_with("vos"))
	var z := super(zicht)
	_vorm = alles
	return z

var _onder_arm := false

func _staat() -> void:
	var hop := float(p.get("hop", 0))
	var zit: bool = p["zit"] > 0
	var dut := int(p.get("dut", 0))
	var arm := int(p.get("poot", 0))
	var happen := float(p["hy"]) < -3.0
	var sip: bool = p["mond"] == 2
	var schrik: bool = int(p["oog"]) == 4
	var heup := Vector3(-0.6, 8.6 + hop, 0)
	var schuin := 0.03
	var knik := 0.0
	var zij := 0.0
	if zit: heup = Vector3(-2.6, 7.2, 0)
	if happen: schuin = 0.42 if hy > -6 else 0.56; knik = 0.30; heup.x -= 2.2
	if sip: schuin = 0.12; knik = 0.20
	if schrik: schuin = -0.10; knik = -0.10
	if dut: schuin = [0.0, 0.10, 0.15][dut]; knik = [0.0, 0.34, 0.46][dut]; zij = [0.0, 0.05, 0.10][dut]
	_benen(heup, zit, hop)
	# de romp: een peer uit een stuk
	var LIJF := _stelsel(heup, schuin, 0.0, zij)
	_T = LIJF
	_bol(Vector3(0.0, 1.4, 0), Vector3(9.4, 8.6, 9.8), C["b"], "lijf")
	_bol(Vector3(-0.2, 9.2, 0), Vector3(6.8, 6.0, 7.6), C["b"], "lijf", 5.0)
	_kleur(Vector3(8.0, 2.4, 0.8), Vector3(5.4, 7.6, 6.6), C["l"], "lijf")
	_staartje(Vector3(-9.4, -0.6, 0))
	_wijs("rug", Vector3(-6.4, 10, 0))
	# de kop
	var draai := 0.42 if dut or happen or schrik else 0.26
	var kop := Vector3(0.9 + hx * 0.7, 14.8 + (hy * 0.7 if not happen else 0.0), 0)
	_kop(LIJF * _stelsel(kop, knik, draai, zij * 0.6), 1.8 if schrik and hop > 0.0 else 0.0)
	# de verre arm: die wijst en zwaait, want onder de andere zit het vosje
	_T = LIJF
	var s := Vector3(0.4, 10.4, -6.6)
	var e := Vector3(1.0, 5.4, -10.6)
	var h := Vector3(3.0, 0.8, -10.6)
	if arm == 1: e = Vector3(6.4, 9.6, -8.6); h = Vector3(12.6, 11.2, -8.2)
	elif arm > 1 and p.get("steiger", 0): e = Vector3(1.4, 12.6, -13.0); h = Vector3(2.0, 19.4, -16.0 + (arm - 2) * 1.6)
	elif arm > 1: e = Vector3(1.6, 9.8, -12.8); h = Vector3(3.0, 16.4, -16.0) if arm == 2 else Vector3(3.6, 17.2, -13.6)
	elif schrik: e = Vector3(3.0, 9.8, -10.0); h = Vector3(5.0, 14.6, -9.4)
	elif happen: e = Vector3(4.4, 6.8, -8.6); h = Vector3(8.6, 4.8, -6.6)
	elif p["mond"] == 3: e = Vector3(3.4, 6.4, -10.2); h = Vector3(7.4, 9.0, -9.6)
	elif p["mond"] == 1: e = Vector3(2.4, 7.4, -10.8); h = Vector3(4.6, 11.4 + hy * 0.5, -10.4)
	elif sip or dut: e = Vector3(0.8, 5.2, -10.2); h = Vector3(2.0, 0.0, -10.2)
	_arm(s, e, h, "arm_ver")
	# de arm die je ziet, met het vosje
	s.z = 6.6
	e = Vector3(-0.2, 4.6, 11.8)
	h = Vector3(6.4, 2.6, 10.6)
	var vos := _stelsel(Vector3(1.0, 5.4, 10.6), 0.75, 0.15)
	var recht := 0.75
	if arm > 1 and p.get("steiger", 0):        # juichen: het vosje mag mee omhoog
		e = Vector3(1.0, 14.2, 11.0)
		h = Vector3(2.0, 20.0, 12.4)
		vos = _stelsel(Vector3(2.8, 23.0, 13.6), 0.0, 0.6, 0.25 if arm == 2 else -0.15)
		recht = 0.0
	elif schrik:
		e = Vector3(2.0, 6.6, 10.6)
		h = Vector3(8.2, 6.2, 6.4)
		vos = _stelsel(Vector3(9.4, 6.4, 5.4), -0.1, 0.5, 0.1)
		recht = 0.0
	elif sip or dut:                            # aan een pootje, het bungelt
		e = Vector3(0.6, 6.0, 10.8)
		h = Vector3(2.8, 1.8, 12.0)
		vos = _stelsel(Vector3(3.6, -2.8, 13.4), 0.0, 0.6, -0.12 if dut < 2 else 0.1)
		recht = 0.0
	_arm(s, e, h, "arm")
	_onder_arm = recht > 0.0
	_vosje(LIJF * vos, recht)

func _benen(heup: Vector3, zit: bool, hop: float) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			_staf(heup + Vector3(2.0, -3.0, kant * 5.0), Vector3(8.6, 2.9, kant * 6.6), 3.6, 2.9, C["b"], g)
			_zool(_stelsel(Vector3(11.4, 3.2, kant * 7.0), 0.0, 0.0), g)
			continue
		var y := hop * 0.55
		_staf(heup + Vector3(0.4, -3.4, kant * 4.2), Vector3(0.8, 2.8 + y, kant * 5.2), 4.4, 3.4, C["b"], g)
		_bol(Vector3(2.2, 2.0 + y, kant * 5.5), Vector3(4.6, 2.2, 3.5), C["t"], g, 0.8)

## Een voetzool, recht naar voren: licht kussentje met teentjes.
func _zool(t: Transform3D, g: String) -> void:
	_T = t
	_bol(Vector3.ZERO, Vector3(1.8, 3.4, 3.0), C["t"], g, 0.8)
	_kleur(Vector3(1.6, -0.5, 0), Vector3(1.6, 1.7, 1.7), C["e"], g)
	for i in 3: _kleur(Vector3(1.4, 2.0, (i - 1) * 1.7), Vector3(1.4, 0.7, 0.7), C["e"], g)
	_T = Transform3D.IDENTITY

func _staartje(m: Vector3) -> void:
	var tz: float = {"l": -1.4, "r": 1.4}.get(p["staart"], 0.0)
	_bol(m + Vector3(0, -0.8 if p["staart"] == "laag" else 0.0, tz), Vector3(2.3, 2.2, 2.3), C["b"], "staart")

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	_staf(s, e, 2.9, 2.5, C["b"], g)
	_staf(e, h, 2.5, 2.2, C["b"], g, 1.0)
	_bol(h + (h - e).normalized() * 0.6, Vector3(2.5, 2.5, 2.5), C["t"], g, 0.6)

## De kop, met oren en nachtmuts. `t` = de nek; `los` = zoveel vliegt de muts omhoog.
func _kop(t: Transform3D, los := 0.0) -> void:
	_T = t
	_bol(Vector3(0.4, 4.2, 0), Vector3(6.6, 6.0, 7.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.0, 2.2, kant * 3.6), Vector3(4.2, 3.4, 3.7), C["b"], "kop", 1.6)
	_bol(Vector3(6.4, 2.0, 0), Vector3(3.5, 3.0, 4.2), C["l"], "kop", 0.8)
	if p["mond"] == 3: _bol(Vector3(5.6, -0.2, 0), Vector3(2.8, 2.0, 2.7), C["l"], "kop", 0.8)
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.8, 8.9, kant * 6.2)
		match p["oor"]:
			"perk": m = Vector3(-0.6, 9.8, kant * 5.9)
			"hang": m = Vector3(-1.2, 7.4, kant * 7.2)
			"vooruit": m = Vector3(0.4, 9.2, kant * 6.0)
		_bol(m, Vector3(1.7, 2.8, 2.8), C["b"], "oor%d" % kant)
		_kleur(m + Vector3(1.5, -0.2, 0), Vector3(1.6, 1.7, 1.7), C["e"], "oor%d" % kant)
	_wijs("neus", Vector3(9.6, 3.9, 0))
	_wijs("bek", Vector3(9.5, 1.2, 0))
	_wijs("oog_ver", Vector3(6.0, 5.8, -3.5))
	_wijs("oog", Vector3(6.0, 5.8, 3.5))
	# de muts: een donkere rand tussen de oren, dan banen die naar achteren omvallen, en een pompon
	_T = t * _stelsel(Vector3(-0.6, 9.0 + los, 0), -0.10)
	_bol(Vector3(0, -0.2, 0), Vector3(4.7, 1.5, 4.7), RAND, "muts")
	var pad: Array = [[Vector3(0, 0.8, 0), 3.7], [Vector3(-0.6, 2.5, 0.3), 3.2], [Vector3(-2.0, 3.7, 0.9), 2.7], [Vector3(-3.8, 4.0, 1.8), 2.2], [Vector3(-5.6, 3.2, 2.9), 1.8],
		[Vector3(-6.8, 1.4, 3.8), 1.4]]
	if los > 0.0: pad = [[Vector3(0, 0.8, 0), 3.7], [Vector3(-0.3, 2.6, 0.1), 3.1], [Vector3(-0.8, 4.4, 0.4), 2.5], [Vector3(-1.4, 6.0, 0.8), 2.0], [Vector3(-2.4, 7.3, 1.2), 1.6], [Vector3(-3.4, 8.1, 1.6), 1.2]]
	for i in pad.size() - 1: _staf(pad[i][0], pad[i + 1][0], pad[i][1], pad[i + 1][1], MUTS if i % 2 == 0 else MUTS_L, "muts", 0.4)
	var eind: Vector3 = pad[-1][0]
	_bol(eind + (eind - (pad[-2][0] as Vector3)).normalized() * 1.8, Vector3(2.0, 2.0, 2.0), POMPON, "pompon")

## Het knuffelvosje: zittend, met een dikke staart. `t` = het midden van zijn lijfje.
## `recht`: zoveel kijkt zijn kop omhoog als zijn lijfje voorover ligt.
func _vosje(t: Transform3D, recht := 0.0) -> void:
	_T = t
	_staf(Vector3(-1.2, -1.8, 0), Vector3(-2.2, -4.2, 0.4) if recht > 0.0 else Vector3(-3.6, -1.0, 0.6), 0.9, 1.7, VOS, "vosstaart")
	_staf(Vector3(-2.2, -4.2, 0.4) if recht > 0.0 else Vector3(-3.6, -1.0, 0.6), Vector3(-1.4, -6.8, 0.6) if recht > 0.0 else Vector3(-5.4, 0.8, 0.8), 1.7, 1.0, VOS_L, "vosstaart")
	_bol(Vector3(0, 0, 0), Vector3(1.9, 2.7, 2.0), VOS, "vos")
	_kleur(Vector3(1.8, 0.0, 0), Vector3(1.4, 2.0, 1.2), VOS_L, "vos")
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(0.4, -1.9, kant * 1.2), Vector3(1.6, -3.4, kant * 1.6), 0.9, 0.9, VOS_D, "vos")
		_staf(Vector3(0.6, 1.2, kant * 1.6), Vector3(1.8, -0.2, kant * 2.3), 0.7, 0.7, VOS, "vos")
	_T = t * _stelsel(Vector3(0, 2.0, 0), -recht, 0.25 if recht > 0.0 else 0.0) * Transform3D(Basis.IDENTITY, Vector3(0, -2.0, 0))
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(-0.2, 5.6, kant * 1.7), Vector3(-0.3, 7.6, kant * 2.4), 1.3, 0.5, VOS, "vosoor%d" % kant)
		_kleur(Vector3(-0.3, 7.6, kant * 2.4), Vector3(1.2, 1.1, 1.2), VOS_D, "vosoor%d" % kant)
	_bol(Vector3(0.4, 4.0, 0), Vector3(2.5, 2.3, 2.9), VOS, "voskop")
	_bol(Vector3(2.6, 3.3, 0), Vector3(1.6, 1.1, 1.3), VOS_L, "voskop", 0.5)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(1.8, 2.8, kant * 1.9), Vector3(1.9, 1.2, 1.5), VOS_L, "voskop")
	_wijs("vosneus", Vector3(4.1, 3.9, 0))
	_wijs("vosoog_ver", Vector3(2.7, 4.6, -1.4))
	_wijs("vosoog", Vector3(2.7, 4.6, 1.4))

## Op vier poten: ronde schoft, ronde billen, kop laag en vooruit, het vosje op zijn rug.
func _loopt() -> void:
	var st := int(p["stap"])
	var op := 0.7 if p.get("zweef", 0) else 0.0
	var duw := Gasten.duwen(st)
	for i in 4:
		var kant := -1.0 if i % 2 == 0 else 1.0
		var x := -9.6 if i < 2 else 5.4
		var d: float = duw[i] * 2.4
		var til := 0.0
		if op > 0.0 and i in [0, 3]: til = 1.8; d = 0.8
		elif int(duw[i]) > 0: til = 0.5
		var g := "been%d" % i
		var y := 9.0 + op
		_staf(Vector3(x, y, kant * 4.2), Vector3(x + d, 2.6 + til, kant * 4.8), 4.0 if i < 2 else 3.6, 2.9, C["b"], g)
		_bol(Vector3(x + d + 1.0, 1.9 + til, kant * 4.9), Vector3(3.9, 2.0, 3.1), C["t"], g, 0.8)
	var LIJF := _stelsel(Vector3(-2.0, 11.2 + op, 0), 0.0)
	_T = LIJF
	_bol(Vector3(-5.6, 0.2, 0), Vector3(7.6, 7.2, 7.8), C["b"], "lijf")
	_bol(Vector3(1.0, -0.2, 0), Vector3(7.4, 6.8, 7.6), C["b"], "lijf", 4.0)
	_bol(Vector3(6.2, 1.4, 0), Vector3(6.2, 6.6, 7.0), C["b"], "lijf", 5.0)
	_staartje(Vector3(-13.0, 2.4, 0))
	_wijs("rug", Vector3(-2, 7.2, 0))
	_kop(LIJF * _stelsel(Vector3(11.6, 1.6 + hy * 0.4, 0), 0.10, 0.20))
	_vosje(LIJF * _stelsel(Vector3(-4.8, 9.6, 1.0), 0.10, 0.35, 0.10 if st == 1 else -0.06))

## Op zijn buik, met zijn wang op het vosje.
func _ligt() -> void:
	var adem := 0.9 if p.get("adem", 0) else 0.0
	_T = _stelsel(Vector3(-4.0, 0, 0))
	_bol(Vector3(-3.6, 5.8 + adem * 0.5, 0), Vector3(8.4, 6.4 + adem, 8.8), C["b"], "lijf")
	_bol(Vector3(3.6, 5.0 + adem * 0.3, 0), Vector3(7.4, 5.4 + adem * 0.6, 7.6), C["b"], "lijf", 4.0)
	_staartje(Vector3(-11.6, 4.6, 0))
	_wijs("rug", Vector3(-3, 11, 0))
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(-4.0, 3.4, kant * 6.0), Vector3(0.4, 2.4, kant * 9.0), 3.4, 2.4, C["b"], "been%d" % kant)
		_bol(Vector3(2.6, 1.9, kant * 9.2), Vector3(3.2, 1.9, 2.4), C["t"], "been%d" % kant, 0.8)
	_arm(Vector3(6.4, 3.8, 5.6), Vector3(9.4, 2.6, 10.0), Vector3(14.4, 2.2, 10.6), "arm")
	_arm(Vector3(6.4, 3.8, -5.6), Vector3(10.6, 2.6, -8.4), Vector3(15.4, 2.2, -6.4), "arm_ver")
	_kop(_stelsel(Vector3(7.4, 2.6 + adem * 0.3, 0.4), 0.16, 0.34, 0.06))
	_vosje(_stelsel(Vector3(9.4, 2.9, 14.4), -0.1, 0.6, 0.1))

# --------------------------------------------------------------------- neus en mond, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_erop(img, z, o, spiegel)
	var K := {"N": NEUS, "n": NEUS.lightened(0.4), "m": NEUS.lerp(C["l"], 0.25), "M": MOND, "T": TONG, "z": Color("#4F3D37"), "b": BEL, "w": Color.WHITE, "r": Color("#8FBFD6")}
	_erop(img, z, "neus", [".NnnN.", "NNNNNN", "NNNNNN", ".NNNN."], K, o, spiegel)
	var bek: Array = {1: ["m....m", "mMMMMm", ".MTTM.", "..MM.."], 2: [".mmmm.", "m....m"], 3: [".MMMM.", "MMMMMM", "MMTTMM", ".MTTM."]}.get(int(p["mond"]), ["m....m", ".mmmm."])
	_erop(img, z, "bek", bek, K, o, spiegel)
	for naam in ["vosoog_ver", "vosoog"]: _erop(img, z, naam, ["z", "z"], K, o, spiegel)
	_erop(img, z, "vosneus", ["zz"], K, o, spiegel)
	match int(p.get("dut", 0)):
		1: _erop(img, z, "neus", [".rr.", "rwbr", "rbbr", ".rr."], K, o, spiegel, Vector2i(5, 2), true)
		2: _erop(img, z, "neus", ["..rrrr..", ".rbbbbr.", "rbwwbbbr", "rbwbbbbr", "rbbbbbbr", "rbbbbbbr", ".rbbbbr.", "..rrrr.."], K, o, spiegel, Vector2i(7, 2), true)
