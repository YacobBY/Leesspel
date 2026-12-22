# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## De maatjes egel en uil in de wereld; kern/gast/egel.gd en uil.gd roepen dit aan. Hun portret is het voorbeeld: zelfde kleuren, oren, snuit en
## kleren. Een nieuw kostuum teken je hier, en de naam zet je in KLEREN. De houdingen
## zijn die van iedereen (POSE in gasten.gd); hieronder staat per dier wat het daarmee doet. `kleur` is hier het kostuum ("" of "sterrenkijker").
const Doek := preload("res://kern/gasten_kostuum.gd")
const PAL := {
	"egel": {"b": Color("#A9866B"), "d": Color("#86654F"), "e": Color("#F2B9A6"), "l": Color("#FBE6CC")},
	"uil": {"b": Color("#B79BCB"), "d": Color("#937AB0"), "e": Color("#F4B45A"), "l": Color("#FBF0E2"), "i": Color("#FFD36B")},
}
const KLEREN := ["", "sterrenkijker"]
const RIET := Color("#D9AE72")

static var _alle := {}

static func van(dier: String, pak: String) -> RefCounted:
	var sl := dier + "@" + pak
	if not _alle.has(sl):
		if not pak in KLEREN or (pak != "" and dier != "uil"): push_error("klein/maatjes.gd: het kostuum '%s' is voor de %s nog niet getekend" % [pak, dier])
		_alle[sl] = load("res://kern/klein/maatjes.gd").new()
		_alle[sl].naam = dier
		_alle[sl].kleur = pak
		_alle[sl].groot = {"egel": 1.04, "uil": 1.10}[dier]          # even groot als hun oude platen
	return _alle[sl]

var _op := 0.0                     ## hoeveel hij van de grond is

func vorm() -> void:
	C = PAL[naam]
	hy = clampi(hy, -4, 2)
	_op = float(p.get("hop", 0)) * 0.9
	_lijf(0.0, _op)
	call(naam)

func _paar(f: Callable) -> void:
	for s: float in [-1.0, 1.0]: f.call(s)

## De kant die wijst of zwaait: die waarvan je de poot naast het lijf ziet.
func _kant() -> float: return -1.0 if int(p.get("poot", 0)) == 1 and not achter else 1.0

func _blos(q: Vector3) -> void:
	if achter: return
	_stip(q, ["ppp", "ppp"], {"p": Color("#F6AEB0")})
	_stip(Vector3(q.x, q.y, -q.z), ["pp", "pp"], {"p": Color("#F6AEB0")})

func _mond_op(q: Vector3, huid: Color) -> void:
	if achter: return
	var k := {"m": huid.darkened(0.45), "r": Color("#8C4650"), "t": Color("#EE93A0")}
	match int(p["mond"]):
		1: _stip(q, ["m...m", "mrrrm", ".mrm."], k)
		3: _stip(q, [".rrr.", ".rrr.", ".rtr."], k)
		2: _stip(q, [".mmm.", "m...m"], k)
		_: _stip(q, ["m...m", ".mmm."], k)

## Een ring om de hals van bolletjes; `banen` = om de zoveel de tweede kleur.
func _ring(m: Vector3, rx: float, rz: float, dik: float, k: Color, k2: Color, banen := 0, helt := 0.0) -> void:
	for i in 40:
		var a := TAU * i / 40.0
		_bol(m + Vector3(cos(a) * rx, -cos(a) * helt, sin(a) * rz), Vector3.ONE * dik, k2 if banen > 0 and (i / banen) % 2 == 1 else k, "das")

func _mandje(q: Vector3) -> void:
	if not p.get("mand", 0): return
	_paar(func(s: float): _staf(q + Vector3(0.4, 0, 0), q + Vector3(0.4, -2.4, s * 2.0), 0.4, 0.4, RIET.darkened(0.25), "mand"))
	_bus(q + Vector3(0.4, -4.2, 0), 1.8, 2.0, 2.6, RIET, "mand", 0.6)
	_bus(q + Vector3(0.4, -2.7, 0), 0.5, 2.8, 2.8, RIET.darkened(0.18), "mand", 0.4)
	_bol(q + Vector3(0.4, -2.3, 0), Vector3(2.2, 1.2, 2.2), Color("#F3A9BA"), "koek")

# --------------------------------------------------------------------------- de egel

func egel() -> void:
	var slaapt: bool = p["lig"] > 0
	var staat := clampf(float(p.get("steiger", 0)) / 6.0, 0.0, 1.0)          # op de achterpoten
	if p["zit"] or (p.get("poot", 0) and staat == 0.0): staat = 0.95
	var adem := 0.4 if p.get("adem", 0) else 0.0
	var duw := Gasten.duwen(int(p["stap"]))
	var plat: bool = p["oor"] == "hang"
	var recht: bool = p["oor"] == "perk"
	var stekel := C["b"].lerp(Color.WHITE, 0.20) as Color
	var knik := -0.75 * staat
	var m := Vector3(-3.0, 6.6 if not slaapt else 5.0 + adem, 0) + Vector3(0.4, 1.0, 0) * staat
	# lijf met een lichte buik, en vier pootjes
	_T = _basis * _stelsel(m, knik)
	_bol(Vector3.ZERO, Vector3(6.6, 5.4 + adem, 5.8), C["b"], "vacht")
	_bol(Vector3(1.8, -1.9, 0), Vector3(5.8, 3.9, 4.9), C["l"], "buik")
	if not slaapt:
		_terug()
		for i in 4:
			var voor := i > 1
			var s := 1.0 if i % 2 else -1.0
			var x := (3.2 if voor else -6.0) + float(duw[i]) * 1.5 + (1.6 * staat if not voor else 0.0)
			if voor and staat > 0.0:
				var sch := m + Vector3(3.2, 1.2 + staat * 1.0, s * 4.0)
				var h := sch + Vector3(1.8, -2.4, s * -1.0)
				if p.get("poot", 0) and (s == _kant() or p.get("steiger", 0)): h = sch + ([Vector3(7.6, 1.0, 2.6 * s), Vector3(-1.0 if s > 0.0 else 2.6, 5.4, 3.6 * s), Vector3(-0.6 if s > 0.0 else 3.0, 3.4, 5.0 * s)][int(p["poot"]) - 1] as Vector3)
				elif int(p["oog"]) == 4: h = sch + Vector3(2.4 if s < 0.0 else 0.4, 2.6, 3.6 * s)
				_staf(sch, h, 1.35, 1.25, C["l"], "arm")
			else:
				_staf(Vector3(x, 3.4, s * 3.2), Vector3(x, 1.0 + (0.8 if int(duw[i]) > 0 else 0.0), s * 3.4), 1.7, 1.5, C["l"], "poot")
				_bol(Vector3(x + 0.7, 0.75 + (0.8 if int(duw[i]) > 0 else 0.0), s * 3.4), Vector3(1.8, 0.85, 1.5), C["e"], "poot", 0.4)
	# de kop
	var km := Vector3(4.8 + hx * 0.7, 9.9 + hy * 0.8, 0)
	if slaapt: km = Vector3(4.2, 4.6, 0.6)
	elif staat > 0.0: km = Vector3(2.6 + hx * 0.4, 9.8 + staat * 3.6 + hy * 0.5, 0)
	_deel(km, 0.16 if p["oog"] == 2 or slaapt else 0.0, 0.42, 0.14 if doet == "kijk" else 0.0)
	_bol(Vector3(0.6, -0.4, 0), Vector3(4.2, 4.2, 4.9), C["l"], "kop", 1.0)
	_bol(Vector3(4.2, -1.8, 0), Vector3(2.0, 1.5, 1.9), C["l"], "kop", 1.4)
	_kleur(Vector3(2.0, 4.4, 0), Vector3(3.4, 1.7, 3.6), C["d"], "kop")
	_bol(Vector3(5.9, -0.9, 0), Vector3(1.0, 0.95, 1.15), Color("#6E5349"), "neus")
	_paar(func(s: float):
		var o := Vector3(1.4, 3.6 + (0.6 if recht else (-1.6 if plat else 0.0)), s * (4.6 + (0.5 if plat else 0.0)))
		_bol(o, Vector3(0.9, 1.6, 1.5), C["b"], "oor")
		_bol(o + Vector3(0.7, -0.1, 0), Vector3(0.6, 1.0, 1.0), C["e"], "oor"))
	var kop := _T
	_punt["oog"] = _T * Vector3(4.2, 0.3, 2.5)
	_punt["oog_ver"] = _T * Vector3(4.2, 0.3, -2.5)
	_punt["bek"] = _T * Vector3(6.0, -2.4, 0)
	_mond_op(Vector3(5.2, -2.7, 0), C["l"])
	_blos(Vector3(3.6, -1.9, 3.7))
	# de stekels: over de rug en als een kraag om het gezicht, met een puntig silhouet
	_bol(Vector3(-1.8, 1.0, 0), Vector3(3.8, 4.7, 5.0), C["b"], "vacht")
	var lang := 2.1 if plat else (4.3 if recht else 3.6)
	for r in 2:
		for i in 9 if r == 0 else 8:
			var n := 9 if r == 0 else 8
			var a := deg_to_rad(lerpf(-128.0, 128.0, float(i) / (n - 1)))
			var uit := Vector3(-0.55 if r == 0 else -1.5, cos(a), sin(a) * 1.05).normalized()
			var b := Vector3(-0.9 - r * 1.7, 0.6 + cos(a) * (4.0 - r * 0.7), sin(a) * (4.5 - r * 0.8))
			_staf(b, b + uit * lang, 1.35, 0.15, stekel if i % 2 == r else C["b"], "vacht", 0.4)
	_T = _basis * _stelsel(m, knik)
	for i in 7:                               # rijen van voor naar achteren
		var u := deg_to_rad(lerpf(36.0, -74.0 if not staat > 0.0 else -84.0, i / 6.0))
		for j in 8:
			var w := deg_to_rad(lerpf(-94.0, 94.0, (j + 0.5 * (i % 2)) / 7.5))
			var n := Vector3(sin(u) * 1.0, cos(u) * cos(w), cos(u) * sin(w))
			if i == 6 and absf(w) > 1.1: continue
			var b := Vector3(n.x * 6.2, n.y * (5.0 + adem), n.z * 5.4)
			var uit := (n + Vector3(-0.85, 0.12, 0)).normalized()
			_staf(b, b + uit * lang * 0.9, 1.3, 0.15, stekel if (i + j) % 2 == 0 else C["b"], "vacht", 0.4)
	_terug()
	# de gestreepte das
	_T = kop
	_T = _basis * _stelsel(km + Vector3(-2.7 + staat * 1.9, -5.0 - staat * 0.4, 0), 0.0, 0.42)
	if not slaapt:
		_ring(Vector3.ZERO, 3.0, 3.8, 1.15, Doek.MINT, Color("#D3EFE2"), 4, 0.5)
		_staf(Vector3(2.4, -0.6, 3.0), Vector3(2.8, -3.4, 3.6), 1.1, 1.2, Doek.MINT, "das")
		_kleur(Vector3(3.0, -2.5, 3.6), Vector3(2.0, 0.6, 2.0), Color("#D3EFE2"), "das")
	else:
		_staf(Vector3(0.2, 1.8, 3.6), Vector3(4.6, 0.6, 5.4), 1.2, 1.2, Doek.MINT, "das")
		for i in 2: _kleur(Vector3(1.6 + i * 2.2, 1.4 - i * 0.6, 4.2 + i * 0.9), Vector3(0.6, 2.0, 2.0), Color("#D3EFE2"), "das")
	_terug()
	_punt["rug"] = m + _basis.origin + Vector3(0, 6.6, 0)
	_mandje(_basis.affine_inverse() * (_punt["bek"] as Vector3))

# --------------------------------------------------------------------------- voeten en vleugels

func _voeten(x: float, z: float) -> void:
	var st := 1.5 if p["stap"] == 1 else (-1.5 if p["stap"] == 2 else 0.0)
	var vlieg: bool = p.get("vlieg", 0) > 0
	_paar(func(s: float):
		var u := x - s * st
		if vlieg or p.get("hop", 0): _bol(Vector3(x - 1.6, 1.0, s * z), Vector3(1.9, 0.9, 1.2), C["e"], "poot")
		else:
			_staf(Vector3(x, 2.4, s * z), Vector3(u, 0.6, s * z), 0.65, 0.65, C["e"], "poot")
			for t: float in [-0.7, 0.0, 0.7]: _staf(Vector3(u, 0.45, s * z), Vector3(u + 2.2, 0.45, s * z + t * 1.3), 0.6, 0.5, C["e"], "poot"))

## s = schouder (z positief), l = lengte van de vleugel, b = breedte.
func _vleugels(s: Vector3, l: float, b: float, k: Color) -> void:
	var stand := int(p.get("vleugel", 0))
	var poot := int(p.get("poot", 0))
	_paar(func(z: float):
		var q := Vector3(s.x, s.y, s.z * z)
		var st := stand
		if poot > 0 and stand == 0: st = 2 + poot if z == _kant() else 0      # 3 wijst, 4 en 5 zwaait
		var r := Vector3(-0.22, -1.0, 0.16 * z)
		var plat := Vector3(1, 0, 0)
		match st:
			1: r = Vector3(-0.35, -0.25, z)
			2: r = Vector3(-0.40 if z > 0.0 else 0.35, 0.95, 0.66 * z)
			3: r = Vector3(1.0, 0.16, 0.55 * z); plat = Vector3(0, 1, 0)
			4: r = Vector3(-0.45, 1.0, 0.85 * z)
			5: r = Vector3(-0.45, 0.35, 1.0 * z)
		r = r.normalized()
		_blad(q + r * l * (0.8 if st != 3 else 1.15), r, plat, Vector3(l * (1.0 if st != 3 else 1.15), b, 1.05), k, "vleugel"))

# --------------------------------------------------------------------------- de uil

func uil() -> void:
	var lag: bool = p["lig"] > 0
	var jas := kleur == "sterrenkijker"
	var adem := 0.4 if p.get("adem", 0) else 0.0
	var laag := 3.0 if lag else (1.2 if p["zit"] else 0.0)
	if not lag: _voeten(0.6, 2.1)
	var lijf: Color = Doek.NACHT if jas else C["b"]
	_bol(Vector3(0, 7.2 - laag * 0.8 + adem, 0), Vector3(4.8, 5.8 - laag * 0.5, 5.0), lijf, "lijf", 1.0)
	if jas:
		_kleur(Vector3(4.6, 6.0 - laag, 0.6), Vector3(2.4, 5.6, 1.7), C["l"], "lijf")
		for q in [[3.6, 7.4, 3.2], [2.2, 4.6, 4.2], [-1.0, 9.4, 4.0], [-3.8, 7.0, 2.2], [-4.2, 4.6, -1.4], [-3.4, 9.0, -2.6]]: _sterretje(Vector3(q[0], q[1] - laag * 0.8, q[2]), "lijf")
	else:
		_kleur(Vector3(4.0, 5.8 - laag, 0.4), Vector3(3.0, 5.0, 4.2), C["l"], "lijf")
		if not achter and not lag:
			for q in [[7.2, 1.6], [7.2, -0.8], [5.4, 0.4], [5.4, 2.8], [3.6, 1.6], [3.6, -0.8]]: _stip(Vector3(4.6, q[0] - laag, q[1]), ["v.v", ".v."], {"v": C["l"].lerp(C["d"], 0.38)})
	var st: Vector3 = Vector3(-1, -0.7, 0) if p["staart"] == "laag" else Vector3(-1, -0.25, 0)
	_blad(Vector3(-4.6, 3.6 - laag * 0.4, 0) + st, st, Vector3(0, 0, 1), Vector3(2.3, 1.6, 0.8), C["d"], "staart")
	_vleugels(Vector3(0.0, 10.4 - laag, 4.6), 4.2, 2.6, Doek.NACHT_D if jas else C["d"])
	# de kop
	var dut := float(p.get("dut", 0))                               # hij valt staand in slaap: zijn kop zakt voorover
	var km := Vector3(0.8 + hx * 0.4 + dut * 0.7, 15.4 + hy * 0.8 - laag * 1.35, 0)
	_deel(km, 0.12 if p["oog"] == 2 else dut * 0.20, 0.66 if not achter else 1.9, 0.2 if doet == "kijk" else dut * 0.05)
	_bol(Vector3.ZERO, Vector3(5.0, 4.6, 5.9), C["b"], "kop", 1.0)
	_paar(func(s: float): _kleur(Vector3(3.6, -0.2, s * 2.6), Vector3(3.0, 3.3, 3.0), C["l"], "kop"))
	var gil: bool = p["mond"] == 3 and int(p["oog"]) == 4          # schrik: de snavel staat wijd open
	_bol(Vector3(5.0, -1.9 if not gil else -0.9, 0), Vector3(1.1, 1.5 if not gil else 1.0, 0.95), C["e"], "snavel")
	if p["mond"] in [1, 3]:
		_bol(Vector3(4.8, -3.0 if not gil else -2.6, 0), Vector3(0.9, 0.9 if p["mond"] == 1 else 1.3, 0.8 if not gil else 1.0), Color("#8C4650"), "keel")
	_punt["oog"] = _T * Vector3(4.6, 0.7, 2.7)
	_punt["oog_ver"] = _T * Vector3(4.6, 0.7, -2.7)
	_punt["bek"] = _T * Vector3(5.8, -2.6, 0)
	if achter:                                # een uil kijkt je over zijn schouder aan: ogen als vlekken, want die in pixels zijn er alleen van voren
		_paar(func(s: float):
			if lag or dut > 0.0: _kleur(Vector3(4.6, -0.2, s * 2.6), Vector3(2.0, 0.5, 1.5), X, "kop"); return      # dicht
			_kleur(Vector3(4.4, 0.7, s * 2.7), Vector3(2.0, 2.15, 2.1), PAL["uil"]["i"], "kop")
			_kleur(Vector3(4.6, 0.7, s * 2.6), Vector3(2.0, 1.35, 1.3), X, "kop")
			_kleur(Vector3(4.8, 1.3, s * 2.6 + 0.4), Vector3(1.8, 0.55, 0.5), GLANS, "kop"))
	_blos(Vector3(4.0, -2.9, 4.0))
	var h: float = {"perk": 0.30, "hang": 1.45}.get(p["oor"], 0.55) * (1.0 if not lag else 0.8)
	_paar(func(s: float):
		if jas and (s > 0.0 or achter): return                      # daar zit de slaapmuts overheen
		var r := Vector3(-0.15, cos(h), sin(h) * s)
		_staf(Vector3(-0.4, 2.8, s * 3.8), Vector3(-0.4, 2.8, s * 3.8) + r * 4.2, 1.9, 0.5, C["d"], "oor"))
	if jas: _muts()
	_terug()
	if not jas and not lag:
		# rode halsdoek met stippen
		_T = _basis * _stelsel(Vector3(0.4 + hx * 0.2, 10.9 + hy * 0.4 - laag * 1.2, 0), 0.0, 0.3)
		_ring(Vector3.ZERO, 4.0, 4.6, 0.95, Doek.ROOD, Doek.ROOD, 0, 0.5)
		for i in 4: _staf(Vector3(4.0, -0.6 - i * 0.7, -(2.0 - i * 0.6)), Vector3(4.0, -0.6 - i * 0.7, 2.0 - i * 0.6), 0.65, 0.65, Doek.ROOD, "das")
		if not achter:
			for q in [[-0.7, 1.6], [-0.7, -1.2], [-2.0, 0.3]]: _stip(Vector3(5.0, q[0], q[1]), ["w"], {})
	_terug()
	_punt["rug"] = Vector3(-4.0, 9.0 + _op, 0)
	_mandje(_basis.affine_inverse() * (_punt["bek"] as Vector3))

func _sterretje(q: Vector3, g: String) -> void:
	if achter: _kleur(q, Vector3.ONE * 0.8, Doek.GOUD, g)
	else: _stip(q, [".g.", "ggg", ".g."], {"g": Doek.GOUD})

## De slaapmuts van de sterrenkijker: een punt die naar achteren zakt, met een ster eraan.
func _muts() -> void:
	_bus(Vector3(-0.4, 3.0, 0), 0.9, 5.4, 5.0, Color("#8E9BC8"), "muts", 0.8)
	var q := [[Vector3(-0.6, 4.4, 0), 4.2], [Vector3(-1.2, 6.6, 0.8), 3.4], [Vector3(-2.2, 8.0, 2.8), 2.5], [Vector3(-2.8, 7.4, 5.4), 1.7], [Vector3(-3.0, 5.6, 7.0), 1.0]]
	for i in 4: _staf(q[i][0], q[i + 1][0], q[i][1], q[i + 1][1], Doek.NACHT, "muts", 1.0)
	for w in [[3.2, 5.6, 1.6], [2.0, 7.4, -1.2], [0.2, 9.0, 3.4], [-3.6, 9.4, -0.6], [-4.6, 6.0, -1.6]]: _sterretje(Vector3(w[0], w[1], w[2]), "muts")
	# een echte ster, plat naar de kijker toe
	var m: Vector3 = _basis.affine_inverse() * (_T * Vector3(-3.0, 3.4, 7.6))
	_terug()
	var u := Vector3(1, 0, 1 if achter else -1).normalized()
	for i in 5:
		var a := TAU * i / 5.0
		_staf(m, m + u * sin(a) * 2.1 + Vector3.UP * cos(a) * 2.3, 1.0, 0.45, Doek.GOUD, "ster", 0.2)

# --------------------------------------------------------------------------- het gezicht

## De grote ogen van de uil, met een gele rand: [dichtbij, ver]. i = geel, r = rand als hij schrikt, d = ooglid.
const UIL := {
	0: [[".iiiii.", "iiXXXii", "iXXooXi", "iXXooXi", "iXXXXXi", "iiXXXii", ".iiiii."], [".iiii.", "iiXXii", "iXooXi", "iXooXi", "iXXXXi", "iiXXii", ".iiii."]],
	1: [[".......", ".XXXXX.", "XX...XX", "X.....X", ".......", ".......", "......."], ["......", ".XXXX.", "XX..XX", "X....X", "......", "......", "......"]],
	2: [[".ddddd.", "ddddddd", "ddddddd", "iXXooXi", "iXXXXXi", "iiXXXii", ".iiiii."], [".dddd.", "dddddd", "dddddd", "iXooXi", "iXXXXi", "iiXXii", ".iiii."]],
	3: [[".......", ".......", ".......", "X.....X", "XX...XX", ".XXXXX.", "......."], ["......", "......", "......", "X....X", "XX..XX", ".XXXX.", "......"]],
	4: [["..XXXX..", ".XiiiiX.", "XiiiiiiX", "XiiXoiiX", "XiiXXiiX", "XiiiiiiX", ".XiiiiX.", "..XXXX.."], ["..XX..", ".XiiX.", "XiiiiX", "XiXoiX", "XiXXiX", "XiiiiX", ".XiiX.", "..XX.."]],
}
const SCHRIK := [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]]

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var stand := int(p["oog"])
	var rijen: Array = []
	if naam == "uil": rijen = UIL.get(stand, UIL[0])
	elif stand == 4: rijen = SCHRIK
	else:
		geg = {"huid": C["l"]}
		_ogen_erop(img, z, o, spiegel)
	if not rijen.is_empty():
		var K := {"X": X, "o": GLANS, "w": GLANS, "i": PAL["uil"]["i"], "r": Color("#D9A344"), "d": Color("#CDB6DC")}
		for i in 2: _erop(img, z, ["oog_ver", "oog"][i], (rijen[1 - i] as Array).map(func(t: String): return t.reverse()) if spiegel else rijen[1 - i], K, o, spiegel)
	super(img, z, o, spiegel)
