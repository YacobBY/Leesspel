# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De draak uit de halve toren, wakker. Klein en rond: mintgroen met donkere stippen, gele stekeltjes van zijn kruin tot zijn staart, twee kleine
## vleugels en een ronde snuit. Hij staat een beetje krom, met zijn lappendeken (roze, geel, blauw, lila) om en een poot die hem dichthoudt.
## Kleuren en deken zijn die van het draakje in plekken/ruine/modellen.gd. Hij blaast geen vuur maar bloemen van licht.
## Getekend met gladde vormen, zie kern/dier_rond.gd.
##
## Grapje: blaastA blaastM blaastB = bolle wangen, een knop van licht, een bloem. doe("blaast") wisselt A en B.

const Palet := preload("res://kern/palet.gd")
const STEKEL := Color("#FBD673")
const VLIES := Color("#FBCBD5")
const LAP := Color("#C9B4E4")                       ## de deken; per lapje krijgt hij in _kijk() een kleur
const LAPJES := [Color("#F3A0B4"), Color("#FFE48C"), Color("#BFA6E2"), Color("#A9D2F2"), Color("#FBCBD5"), Color("#FBD673"), Color("#A890D6")]

var _deken := Transform3D.IDENTITY

func _init() -> void: groot = 0.90

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#93D2B8"), "d": Color("#4F9585"), "e": Color("#F3A9BA"), "l": Color("#FFF3D2"), "t": Color("#B4E3CB")},
		"loop": [0.85, 0.40, 1.6],
		"staat": "twee",
		"huid": Color("#93D2B8"),
		"plek": "ruine",
		"eigen": {
			"blaastA": {"hx": -1, "hy": 2, "oor": "perk", "staart": "l", "oog": 1, "mond": 0, "blaas": 1},
			"blaastM": {"hx": 1, "hy": 0, "oor": "vooruit", "staart": "mid", "oog": 1, "mond": 3, "blaas": 2},
			"blaastB": {"hx": 1, "hy": 0, "oor": "vooruit", "staart": "r", "oog": 1, "mond": 3, "blaas": 3},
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
	var heup := Vector3(-1.2, 5.2 + hop + (0.6 if p.get("zweef", 0) else 0.0), 0)
	var schuin := 0.14
	var knik := -0.04
	var zij := 0.0
	if zit: heup = Vector3(-1.8, 4.4 + hop, 0)
	if happen: schuin = 0.36 if hy > -6 else 0.50; knik = 0.20; heup.x -= 1.4
	if sip: schuin = 0.22; knik = 0.16
	if schrik: schuin = -0.06; knik = -0.10
	if stap > 0: schuin = 0.18; zij = 0.06 if stap == 1 else -0.06
	if juicht: schuin = 0.0; knik = -0.10
	_staartje(heup, zit)
	_benen(heup, zit, hop, stap)
	var LIJF := _stelsel(heup, schuin, 0.0, zij)
	_T = LIJF
	_bol(Vector3(0.6, 1.0, 0), Vector3(5.6, 5.6, 5.8), C["b"], "lijf")
	_bol(Vector3(0.2, 6.4, 0), Vector3(3.8, 4.0, 4.2), C["b"], "lijf", 3.0)
	_kleur(Vector3(6.0, 1.6, 0), Vector3(4.2, 6.4, 4.0), C["l"], "lijf")
	for y: float in [-1.6, 0.6, 2.8]: _kleur(Vector3(6.4, y, 0), Vector3(3.4, 0.34, 3.4), Color("#F1DCA6"), "lijf")
	_kleur(Vector3(1.8, -2.6, 5.4), Vector3(1.0, 0.9, 1.2), C["d"], "lijf")
	_wijs("rug", Vector3(-4.6, 7.6, 0))
	_om_de_schouders(LIJF)
	_vleugeltjes(LIJF, 1.0 if juicht or schrik else (0.6 if stap == 1 else 0.3))
	var kop := Vector3(1.6 + hx * 0.7, 10.0 + (hy * 0.7 if not happen else 0.0), 0)
	_kop(LIJF * _stelsel(kop, knik, 0.46 if schrik or happen else 0.36, zij * -0.6 + (0.07 if sip else 0.0)))
	# de verre poot wijst en zwaait
	_T = LIJF
	var s := Vector3(1.6, 6.4, -3.8)
	var h := Vector3(4.8, 2.6, -5.6)
	if arm == 1: h = Vector3(9.4, 7.6, -5.6)
	elif juicht: h = Vector3(2.6, 12.6, -9.2 + (arm - 2) * 1.4)
	elif arm > 1: h = Vector3(3.4, 11.4, -9.6) if arm == 2 else Vector3(4.8, 11.8, -7.6)
	elif schrik: h = Vector3(5.4, 9.4, -6.0)
	elif happen: h = Vector3(6.4, 2.6, -4.4)
	elif stap > 0: h.x += 1.8 if stap == 2 else -1.6
	elif p["mond"] in [1, 3]: h = Vector3(5.8, 5.6, -6.2)
	_poot(s, h, "arm_ver")
	# de poot die je ziet houdt de deken dicht
	s.z = 3.4
	h = Vector3(5.6, 6.2, 1.6)
	if juicht: h = Vector3(2.4, 11.8, 8.4 - (arm - 2) * 1.2)
	elif schrik: h = Vector3(5.6, 8.0, 3.4)
	elif happen: h = Vector3(5.4, 3.4, 4.6)
	_poot(s, h, "arm")
	_ruim.assign([LIJF * Vector3(8, 16, -8), LIJF * Vector3(8, -7, 9)])
	if int(p.get("blaas", 0)) > 1: _ruim.append(_punt["bloem"] + Vector3(6, 4, -6)); _ruim.append(_punt["bloem"] + Vector3(6, -4, 6)); _ruim.append(_punt["bloem"] + Vector3(5, 7, 0))

## De lappendeken: een wijde kraag van zijn schouders tot halverwege zijn benen, open van voren.
func _om_de_schouders(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-0.9, 3.6, 0), 0.05)
	_deken = _T
	_bus(Vector3(0, 0, 0), 4.6, 7.2, 4.6, LAP, "deken", 1.6)
	_staf(Vector3(3.8, 3.6, -3.0), Vector3(5.0, 3.0, -0.6), 1.5, 1.1, LAP, "deken", 1.2)
	_staf(Vector3(3.8, 3.6, 3.0), Vector3(5.0, 3.0, 0.6), 1.5, 1.1, LAP, "deken", 1.2)

func _vleugeltjes(t: Transform3D, open_: float) -> void:
	_T = t
	for kant: float in [-1.0, 1.0]:
		var r := Vector3(-0.75, 0.35 + open_ * 0.75, kant * (0.75 + open_ * 0.35)).normalized()
		var m := Vector3(-4.4, 7.6, kant * 2.6)
		var g := "vleugel%d" % kant
		_blad(m + r * 3.2, r, Vector3(0.5, 0.9, 0), Vector3(3.9, 2.7, 0.7), VLIES, g)
		_staf(m, m + r * 6.6, 0.8, 0.5, C["d"], g, 0.3)

func _benen(heup: Vector3, zit: bool, hop: float, stap: int) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			_staf(heup + Vector3(2.0, -2.2, kant * 3.4), heup + Vector3(7.0, -2.8, kant * 4.6), 2.3, 2.0, C["b"], g)
			_bol(heup + Vector3(8.4, -2.2, kant * 4.8), Vector3(1.5, 2.4, 2.2), C["t"], g, 0.6)
			continue
		var y := hop * 0.5
		var x := 0.0
		if stap > 0:
			var voor := (stap == 1) == (kant < 0.0)
			x = 2.2 if voor else -1.6
			if voor: y += 0.9
		elif p.get("zweef", 0) and kant > 0.0: y += 1.0
		_staf(heup + Vector3(1.0, -2.0, kant * 3.0), Vector3(0.8 + x, 1.9 + y, kant * 3.6), 2.6, 2.1, C["b"], g)
		_bol(Vector3(2.0 + x, 1.4 + y, kant * 3.8), Vector3(3.2, 1.5, 2.4), C["t"], g, 0.6)
		for z: float in [-1.4, 0.0, 1.4]: _kleur(Vector3(5.0 + x, 1.1 + y, kant * 3.8 + z), Vector3(0.8, 0.8, 0.55), STEKEL, g)

## Een staart die achter hem over de grond ligt, met stekels en aan het eind een geel hartje.
func _staartje(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	var tz: float = {"l": -2.2, "r": 2.2}.get(p["staart"], 0.0)
	var laag: bool = p["mond"] == 2 or p["staart"] == "laag" or zit
	var l := [heup + Vector3(-3.4, -1.0, 0), Vector3(-8.0, 3.0, 0.6 + tz * 0.3), Vector3(-11.6, 2.6, 2.2 + tz * 0.7), Vector3(-14.2, 5.0 if not laag else 1.8, 3.8 + tz)]
	var r := [3.0, 2.2, 1.6, 1.0]
	for i in 3: _staf(l[i], l[i + 1], r[i], r[i + 1], C["b"], "staart", 0.8)
	_kleur(l[1] + Vector3(0.6, 1.2, 1.2), Vector3.ONE * 1.0, C["d"], "staart")
	_kleur(l[2] + Vector3(-0.6, 0.6, 1.2), Vector3.ONE * 0.8, C["d"], "staart")
	for i in 2:
		var q: Vector3 = l[i + 1]
		_staf(q + Vector3(0, r[i + 1] * 0.7, 0), q + Vector3(-0.7, r[i + 1] + 1.5, 0), 0.9, 0.35, STEKEL, "stekel%d" % i)
	var e: Vector3 = l[3]
	var w := (e - l[2] as Vector3).normalized()              # een blad met een punt
	_blad(e + w * 1.6, w, Vector3.UP, Vector3(2.0, 2.3, 0.9), STEKEL, "hart", 0.4)
	_staf(e + w * 2.0, e + w * 4.6, 1.5, 0.2, STEKEL, "hart", 0.4)

func _poot(s: Vector3, h: Vector3, g: String) -> void:
	var r := (h - s).normalized()
	_staf(s, h - r * 0.6, 1.7, 1.5, C["b"], g)
	_bol(h + r * 0.5, Vector3(1.7, 1.7, 1.7), C["t"], g, 0.4)

## De kop: een ronde bol met een brede ronde snuit, vinnetjes als oren, twee hoorntjes en een rij stekels.
func _kop(t: Transform3D) -> void:
	_T = t
	var blaas := int(p.get("blaas", 0))
	_bol(Vector3(0.0, 4.2, 0), Vector3(5.7, 5.3, 6.1), C["b"], "kop")
	_bol(Vector3(5.0, 1.8, 0), Vector3(3.7, 2.7, 4.1), C["t"], "kop", 1.4)
	if blaas == 1: for kant: float in [-1.0, 1.0]: _bol(Vector3(4.2, 1.4, kant * 3.6), Vector3(2.6, 2.6, 2.6), C["t"], "kop", 0.8)
	if p["mond"] == 3: _bol(Vector3(4.6, 0.0, 0), Vector3(3.0, 2.0, 3.0), C["t"], "kop", 0.8)
	for q in [[-0.6, 8.6, 3.4, 1.05], [-3.4, 7.4, 3.8, 1.2], [-3.6, 4.4, 5.0, 1.0], [2.6, 8.6, -2.6, 0.85], [-4.6, 6.4, -2.4, 1.2]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], C["d"], "kop")
	for i in 4:                              # de stekels, van zijn voorhoofd over zijn kruin naar zijn nek
		var a: float = [0.62, 0.05, -0.55, -1.15][i]
		var n := Vector3(sin(a), cos(a), 0)
		var q := Vector3(0, 4.2, 0) + n * Vector3(5.2, 4.9, 0)
		_staf(q, q + (n + Vector3(-0.35, 0, 0)).normalized() * (2.6 if i in [1, 2] else 2.0), 1.35, 0.35, STEKEL, "kam%d" % i)
	var oor: float = {"perk": 0.75, "hang": -0.55, "vooruit": 0.35}.get(p["oor"], 0.30)
	for kant: float in [-1.0, 1.0]:
		var r := Vector3(-0.45, oor, kant).normalized()
		_blad(Vector3(-0.8, 4.6, kant * 5.4) + r * 2.0, r, Vector3(0.3, 1, 0), Vector3(2.9, 1.9, 0.7), C["d"], "oor%d" % kant)
		_kleur(Vector3(0.0, 4.6, kant * 5.4) + r * 2.2, Vector3(1.0, 0.9, 1.5), C["e"], "oor%d" % kant)
	_wijs("neus", Vector3(8.4, 3.0, 0))
	_wijs("bek", Vector3(8.3, 0.6, 0))
	_wijs("oog_ver", Vector3(4.6, 5.0, -3.1))
	_wijs("oog", Vector3(4.6, 5.0, 3.1))
	_wijs("blos", Vector3(4.4, 2.0, 4.8))
	_wijs("bloem", Vector3(18.6, 7.2, 0))

func _ligt() -> void:
	var adem := 0.7 if p.get("adem", 0) else 0.0
	_T = Transform3D.IDENTITY
	var l := [Vector3(-8.0, 2.6, 0.6), Vector3(-9.4, 2.2, 6.4), Vector3(-4.4, 1.9, 9.6), Vector3(1.4, 1.6, 9.8)]
	for i in 3: _staf(l[i], l[i + 1], 2.6 - i * 0.5, 2.1 - i * 0.5, C["b"], "staart", 0.8)
	for z: float in [-0.9, 0.9]: _staf(Vector3(4.2, 1.6, 9.8 + z), Vector3(2.0, 1.4, 9.8), 1.2, 0.5, STEKEL, "hart", 0.3)
	_T = _stelsel(Vector3(-3.0, 0, 0))
	_bol(Vector3(3.4, 3.4, 0), Vector3(4.8, 3.6, 4.8), C["b"], "lijf")
	_wijs("rug", Vector3(-2, 8.6, 0))
	_T = _stelsel(Vector3(-4.4, 4.0, 0))
	_deken = _T
	_bol(Vector3(0, 0, 0), Vector3(7.2, 5.2 + adem, 7.4), LAP, "deken")
	_T = _stelsel(Vector3(-3.0, 0, 0))
	_poot(Vector3(5.4, 3.0, 3.8), Vector3(11.0, 1.6, 5.8), "arm")
	_kop(_stelsel(Vector3(4.6, 1.4 + adem * 0.3, 0), 0.10, 0.36, 0.05))

## De deken krijgt zijn lapjes: per pixel uitgerekend waar je op de stof bent.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var terug := Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), Vector3.ZERO).affine_inverse() if zicht == 1 else Transform3D.IDENTITY
	var t := _deken.affine_inverse() * terug
	for y in z["h"]:
		for x in z["b"]:
			var i: int = y * z["b"] + x
			if z["gr"][i] < 0 or z["kl"][i] != LAP: continue
			var u: float = (x + z["x0"] + 0.5) / SX
			var v: float = (y + z["y0"] + 0.5) / SY
			var d: float = z["t"][i] - v / 3.0
			var q := t * Vector3((v + u) * 0.5 + d, d, (v - u) * 0.5 + d)
			var a := atan2(q.z, q.x) / TAU * 10.0 + 10.3
			var h := (q.y + 20.0) / 3.3 if not p["lig"] else Vector2(q.x, q.z).length() / 3.0 + 3.0
			if fposmod(a, 1.0) < 0.10 or fposmod(h, 1.0) < 0.16: z["kl"][i] = Color("#A88FC8")
			else: z["kl"][i] = LAPJES[(int(a) * 3 + int(h) * 5) % 7]
	return z

# ------------------------------------------------------------------ ogen, neus, bek en de bloem van licht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"N": C["d"], "l": (C["d"] as Color).darkened(0.30), "m": MOND, "t": TONG, "p": Color("#F6AEB0"), "w": Color("#FFFDF6"),
		"y": Palet.LICHT, "Y": Palet.LICHT_D, "o": Palet.VUUR, "r": Color("#F9A9B8"), "R": Color("#EE7F96"), "g": Color("#8FCB6E")}
	_ogen_erop(img, z, o, spiegel)
	if int(p["oog"]) != 4: _erop(img, z, "blos", [".pp.", "pppp"], K, o, spiegel)
	_erop(img, z, "neus", ["N..N"], K, o, spiegel, Vector2i(0, 0 if int(p.get("blaas", 0)) < 2 else -1))
	var blaas := int(p.get("blaas", 0))
	if blaas > 1: _erop(img, z, "bek", [".mm.", "mmmm", "mttm", ".mm."], K, o, spiegel, Vector2i(1, -2))
	elif blaas == 1: _erop(img, z, "bek", ["ll"], K, o, spiegel)
	else: _erop(img, z, "bek", {1: ["m....m", ".mwmm.", "..tt.."], 2: [".ll.", "l..l"], 3: [".mwmm.", ".mttm.", "..tt.."]}.get(int(p["mond"]), ["l...l", ".lll."]), K, o, spiegel)
	if blaas == 2: _erop(img, z, "bloem", ["...y...", "..rrr..", ".rrRrr.", "yrRwRry", ".rrRrr.", "..rrr..", "...y..."], K, o, spiegel, Vector2i(-6, 0), true)
	if blaas == 3: _erop(img, z, "bloem", ["......y......", "....rrrrr....", "...rrRRRrr...", ".rrrrrRrrrrr.", ".rRRryyyrRRr.", ".rRRyywyyRRr.", "y.rryywyyrr.y", ".rRRyywyyRRr.", ".rRRryyyrRRr.", ".rrrrrRrrrrr.", "...rrRRRrr...", "....rrrrr....", "......y......"], K, o, spiegel, Vector2i.ZERO, true)
