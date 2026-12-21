# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De maatjes die met de speler meelopen: egel, muis en uil. Zelfde raster als de grote dieren (x = lengte, midden van de poten
## op (13, 7.5)), dus houdingen, kleren en draaien werken net zo. Half zo groot, met een grote kop en grote ogen.
const Vorm := preload("res://kern/vorm.gd")

const OOG := Color("#4F3D37")
const GLANS := Color("#FFFFFF")
const NEUS := Color("#6E5349")
const MOND := Color("#8C4650")
const TONG := Color("#EE93A0")
const BLOS := Color("#F6AEB0")

static func _hy(p: Dictionary) -> int: return clampi(int(p["hy"]), -4, 2)

static func _duw(stap: int) -> Array:
	var s := 1 if stap == 1 else (-1 if stap == 2 else 0)
	return [s, -s, -s, s]

## Vier pootjes; bij wijzen of zwaaien gaat de voorste omhoog.
static func _poten(v: Array, p: Dictionary, xs: Array, zs: Array, hoog: int, dik: int, kleur: Color, tip: Color) -> void:
	var duw := _duw(p["stap"])
	var plek := [[xs[0], zs[0]], [xs[0], zs[1]], [xs[1], zs[0]], [xs[1], zs[1]]]
	for i in 4:
		var x: int = plek[i][0] + int(duw[i])
		var y := 1 if int(duw[i]) > 0 else 0
		if i == 3 and int(p.get("poot", 0)) > 0:
			if int(p["poot"]) == 1:
				Vorm.bx(v, xs[1] + 1, hoog, zs[1] + 1, 4, 2, 2, kleur)
				Vorm.bx(v, xs[1] + 4, hoog + 1, zs[1] + 1, 3, 2, 2, kleur)
				Vorm.bx(v, xs[1] + 7, hoog + 1, zs[1] + 1, 2, 2, 2, tip)
			else:
				var uit := 1 if int(p["poot"]) == 3 else 0
				Vorm.bx(v, xs[1], hoog, zs[1] + 2, 2, 4, 2, kleur)
				Vorm.bx(v, xs[1] + uit, hoog + 4, zs[1] + 2 + uit, 2, 3, 2, tip)
			continue
		Vorm.bx(v, x, y, plek[i][1], dik, hoog - y + 1, dik, kleur)
		Vorm.bx(v, x, y, plek[i][1], dik + 1, 1, dik, tip)

## Kleurt de voorste voxel (grootste x) bij hoogte y en diepte z.
static func voor(v: Array, y: int, z: int, c: Color, van := 0) -> void:
	var wie := -1
	for i in range(van, v.size()):
		if v[i]["y"] == y and v[i]["z"] == z and (wie < 0 or v[i]["x"] > v[wie]["x"]): wie = i
	if wie < 0: return
	var x: int = v[wie]["x"]
	for i in range(van, v.size()):
		if v[i]["y"] == y and v[i]["z"] == z and v[i]["x"] == x: v[i]["k"] = c

## Twee ogen: alleen een merkteken op de voorste voxel; het oog zelf wordt na het bakken in pixels getekend (gasten_oog.gd),
## dan is het in elke houding rond en helder.
static func merk(v: Array, y: int, za: int, zb: int, van := 0) -> void:
	for kant in 2:
		var z := za if kant == 0 else zb
		var wie := -1
		for i in range(van, v.size()):
			if v[i]["y"] == y and v[i]["z"] == z and (wie < 0 or v[i]["x"] > v[wie]["x"]): wie = i
		if wie >= 0: v[wie]["oog"] = kant

static func egel(p: Dictionary) -> Array:
	var C: Dictionary = p["pal"]
	var v: Array = []
	var hx: int = p["hx"]
	var hy := _hy(p)
	_poten(v, p, [7, 15], [3, 10], 3, 3, C["l"], C["e"])
	Vorm.ell(v, 10.5, 7.2, 7.5, 7.0, 5.6, 6.2, C["b"], {"e": 2.4, "ymin": 2})
	Vorm.verf(v, 0, 30, 0, 3, 0, 15, C["l"])
	# de kop: licht gezicht, een kap van stekels
	Vorm.ell(v, 17.5 + hx, 8.5 + hy, 7.5, 4.6, 4.8, 5.3, C["l"], {"e": 2.5, "ymin": 1})
	var plat: bool = p["oor"] == "hang"
	var recht: bool = p["oor"] == "perk"
	# stekels: een dikke jas over de rug en het achterhoofd, met lichte puntjes in nette rijen
	var lichter := (C["b"] as Color).lerp(C["l"], 0.55)
	var op := {}
	for q in v: op[Vector3i(q["x"], q["y"], q["z"])] = true
	var kap := [16.6 + hx, 9.4 + hy, 5.2, 5.2, 5.8]
	for r in [[10.5, 7.4, 7.2, 5.8, 6.4], kap]:
		for x in range(1, 25):
			for y in range(4, 22):
				for z in range(-2, 18):
					if op.has(Vector3i(x, y, z)) or (x > 16 + hx and y < 13 + hy): continue
					var d := sqrt(pow((x - r[0]) / r[2], 2) + pow((y - r[1]) / r[3], 2) + pow((z - 7.5) / r[4], 2))
					if d < 0.82 or d > (1.30 if recht else (1.12 if plat else 1.24)): continue
					var punt := posmod(x + (z / 3) % 2 * 2, 4) < (1 if d > 1.14 else 2) and posmod(z, 3) == 0 if y > 8 else posmod(x + (y / 3) % 2 * 2, 4) < (1 if d > 1.14 else 2) and posmod(y, 3) == 0
					if d > 1.0 and (not punt or (r == kap and x > 15 + hx and d > 1.12)): continue
					v.append({"x": x, "y": y, "z": z, "k": lichter if d > 1.12 else (C["d"] if d > 1.0 else C["b"])})
	for z: int in [2, 12]:
		Vorm.ell(v, 18.4 + hx, 12.4 + hy + (1 if recht else 0) - (1 if plat else 0), z + 0.5, 1.0, 1.9, 1.9, C["b"], {"e": 2.0})
		Vorm.bx(v, 19 + hx, 12 + hy + (1 if recht else 0) - (1 if plat else 0), z, 1, 1, 2, C["e"])
	Vorm.ell(v, 22.0 + hx, 6.4 + hy, 7.5, 2.6, 1.7, 2.2, C["l"], {"e": 2.2})
	Vorm.bx(v, 24 + hx, 7 + hy, 7, 2, 2, 2, NEUS)
	_mondje(v, p, 23 + hx, 5 + hy, C["l"])
	merk(v, 9 + hy, 4, 11)
	for z in [3, 12]: voor(v, 6 + hy, z, BLOS)
	# een klein blaadje op zijn rug: dat blijft altijd zitten
	Vorm.bx(v, 7, 15, 6, 4, 1, 3, Color("#97C680"))
	Vorm.bx(v, 8, 15, 5, 2, 1, 5, Color("#97C680"))
	Vorm.verf(v, 6, 11, 15, 15, 7, 7, Color("#73A56A"))
	Vorm.bx(v, 11, 16, 7, 1, 1, 1, Color("#73A56A"))
	return v

static func muis(p: Dictionary) -> Array:
	var C: Dictionary = p["pal"]
	var v: Array = []
	var hx: int = p["hx"]
	var hy := _hy(p)
	var tz := -1 if p["staart"] == "l" else (1 if p["staart"] == "r" else 0)
	_poten(v, p, [8, 15], [4, 9], 3, 2, C["b"], C["e"])
	Vorm.ell(v, 11.5, 6.0, 7.5, 5.2, 4.2, 4.2, C["b"], {"e": 2.5, "ymin": 2})
	Vorm.verf(v, 14, 18, 2, 7, 5, 10, C["l"])
	Vorm.bx(v, 4, 4, 7, 4, 1, 1, C["e"])
	if p["staart"] == "laag":
		Vorm.bx(v, 1, 3, 7, 4, 1, 1, C["e"])
	else:
		Vorm.bx(v, 3, 5, 7, 1, 2, 1, C["e"])
		Vorm.bx(v, 2, 7, 7 + tz, 1, 4, 1, C["e"])
		Vorm.bx(v, 3, 11, 7 + tz, 1, 2, 1, C["e"])
		Vorm.bx(v, 4, 12, 7 + tz, 1, 1, 1, C["e"])
	Vorm.hals(v, 13, 7, 16 + hx, 9 + hy, 7.5, 2.6, 3.2, C["b"])
	Vorm.ell(v, 17.5 + hx, 10.0 + hy, 7.5, 4.4, 4.2, 5.0, C["b"], {"e": 2.5})
	Vorm.ell(v, 21.4 + hx, 8.2 + hy, 7.5, 2.0, 1.8, 2.6, C["l"], {"e": 2.4})
	Vorm.bx(v, 23 + hx, 9 + hy, 7, 1, 1, 2, (C["e"] as Color).darkened(0.12))
	Vorm.vast(v, 23 + hx, 23 + hx, 9 + hy, 7, 8, (C["e"] as Color).darkened(0.12))
	var oy := 15.6 + hy
	var uit := 0.6
	if p["oor"] == "perk": oy += 1.0
	elif p["oor"] == "hang":
		oy -= 3.0
		uit = 2.2
	for kant: float in [-1.0, 1.0]:
		var z := 7.5 + kant * (5.0 + uit)
		Vorm.ell(v, 15.6 + hx, oy, z, 1.0, 3.6, 3.6, C["b"], {"e": 2.0})
		Vorm.ell(v, 16.6 + hx, oy - 0.2, z, 0.6, 2.3, 2.3, C["e"], {"e": 2.0})
	Vorm.bx(v, 17 + hx, 14 + hy, 7, 2, 2, 1, C["d"])
	Vorm.bx(v, 16 + hx, 14 + hy, 8, 2, 1, 1, C["d"])
	_mondje(v, p, 22 + hx, 7 + hy, C["l"])
	merk(v, 11 + hy, 4, 11)
	for z in [3, 12]: voor(v, 8 + hy, z, BLOS)
	return v

static func _mondje(v: Array, p: Dictionary, x: int, y: int, huid: Color) -> void:
	match int(p["mond"]):
		1: Vorm.verf(v, x - 1, x + 2, y, y, 7, 8, MOND)
		3:
			Vorm.verf(v, x - 2, x + 2, y, y, 6, 9, MOND)
			Vorm.bx(v, x - 1, y - 1, 7, 2, 1, 2, TONG)
		2: Vorm.verf(v, x - 1, x + 2, y, y, 7, 8, huid.darkened(0.3))
		_: Vorm.verf(v, x, x + 2, y, y, 7, 8, huid.darkened(0.14))

static func uil(p: Dictionary) -> Array:
	var C: Dictionary = p["pal"]
	var v: Array = []
	var hx := int(p["hx"]) / 2
	var hy := _hy(p)
	var st := 2 if p["stap"] == 1 else (-2 if p["stap"] == 2 else 0)
	var vlieg: bool = p.get("vlieg", 0) > 0
	for i in 2:
		var s := st if i == 0 else -st
		var z := 4 if i == 0 else 9
		if vlieg:
			Vorm.bx(v, 9, 2, z, 3, 1, 2, C["e"])
		else:
			Vorm.bx(v, 11 + s, 0, z, 4, 1, 3, C["e"])
			Vorm.bx(v, 12 + s, 1, z + 1, 1, 2, 1, C["e"])
	Vorm.ell(v, 12.0, 7.6, 7.5, 5.2, 6.0, 5.4, C["b"], {"e": 2.4, "ymin": 2})
	Vorm.verf(v, 14, 19, 2, 9, 3, 12, C["l"])
	for q in v:
		if q["k"] == C["l"] and posmod(int(q["y"]), 3) == 0 and posmod(int(q["z"]) + int(q["y"]) / 3, 2) == 0: q["k"] = (C["l"] as Color).lerp(C["d"], 0.35)
	var sy := 3 if p["staart"] == "laag" else 4
	Vorm.bx(v, 4, sy, 5, 4, 2, 5, C["d"])
	# de kop
	var hv := v.size()
	Vorm.ell(v, 13.2 + hx, 15.0 + hy, 7.5, 5.2, 5.2, 6.6, C["b"], {"e": 2.3})
	var perk: bool = p["oor"] == "perk"
	var hang: bool = p["oor"] == "hang"
	for kant in 2:
		var z := 1 if kant == 0 else 12
		var bz := -1 if kant == 0 else 1
		var ty := 18 + hy - (1 if hang else 0)
		Vorm.bx(v, 12 + hx, ty, z, 3, 2, 3, C["d"])
		Vorm.bx(v, 11 + hx, ty + 2, z + (0 if kant == 0 else 1), 3, 1 if hang else 2, 2, C["d"])
		if not hang: Vorm.bx(v, 11 + hx, ty + 4, z + (0 if kant == 0 else 2) + (bz if perk else 0) * 0, 2, 2 if perk else 1, 1, C["d"])
	# de voorkant van de kop is licht; de grote ogen komen er na het bakken op
	var ey := 14 + hy
	for y in range(ey - 3, ey + 4):
		for z in range(2, 14):
			if y == ey + 3 and z in [6, 7, 8, 9, 2, 13]: continue
			voor(v, y, z, C["l"], hv)
	merk(v, ey, 5, 11, hv)
	# snavel
	Vorm.bx(v, 18 + hx, ey - 2, 7, 2, 2, 2, C["e"])
	if p["mond"] in [1, 3]:
		Vorm.bx(v, 18 + hx, ey - 3, 7, 1, 1, 2, MOND)
		Vorm.bx(v, 18 + hx, ey - 4 if p["mond"] == 3 else ey - 3, 7, 2, 1, 2, (C["e"] as Color).darkened(0.12))
	else: Vorm.bx(v, 18 + hx, ey - 3, 7, 1, 1, 2, C["e"])
	# vleugels
	var vl := int(p.get("vleugel", 0))
	for kant in 2:
		var bz := -1.0 if kant == 0 else 1.0
		var z := 7.5 + bz * 5.6
		if kant == 1 and int(p.get("poot", 0)) == 1:
			Vorm.ell(v, 16.0, 9.0, z + 0.6, 5.4, 1.8, 1.2, C["d"], {"e": 2.4})
			Vorm.ell(v, 20.0, 9.0, z + 0.6, 2.0, 1.2, 1.2, (C["d"] as Color).darkened(0.12), {"e": 2.4})
		elif vl == 2 or (kant == 1 and int(p.get("poot", 0)) > 1):
			var w := 1.0 if int(p.get("poot", 0)) == 3 else 0.0
			for i in 5: Vorm.ell(v, 11.5 + w * i * 0.4, 10.0 + i * 2.3, z + bz * (0.6 + i * (0.9 - w * 0.3)), 2.7 - i * 0.2, 2.0, 1.3, C["d"] if i < 4 else (C["d"] as Color).darkened(0.12), {"e": 2.4})
		elif vl == 1:
			for i in 4: Vorm.ell(v, 10.5, 9.5 - i * 0.3, z + bz * i * 1.4, 3.4 - i * 0.4, 1.4, 1.2, C["d"] if i < 3 else (C["d"] as Color).darkened(0.12), {"e": 2.4})
		else:
			Vorm.ell(v, 11.0, 7.6, z, 3.8, 4.4, 1.2, C["d"], {"e": 2.4})
			Vorm.verf(v, 7, 11, 3, 4, floori(z - 2), ceili(z + 2), (C["d"] as Color).darkened(0.12))
	return v

## Een jonge vogel: rond, met een kuifje en een lichte bef. Tjilp.
static func vogel(p: Dictionary) -> Array:
	var C: Dictionary = p["pal"]
	var v: Array = []
	var hx := int(p["hx"]) / 2
	var hy := _hy(p)
	var st := 2 if p["stap"] == 1 else (-2 if p["stap"] == 2 else 0)
	var vlieg: bool = p.get("vlieg", 0) > 0
	for i in 2:
		var s := st if i == 0 else -st
		var z := 5 if i == 0 else 9
		if vlieg: Vorm.bx(v, 9, 1, z, 3, 1, 1, C["e"])
		else:
			Vorm.bx(v, 11 + s, 0, z - 1, 4, 1, 3, C["e"])
			Vorm.bx(v, 12 + s, 1, z, 1, 3, 1, C["e"])
	Vorm.ell(v, 12.0, 7.0, 7.5, 5.4, 4.6, 4.8, C["b"], {"e": 2.3, "ymin": 2})
	Vorm.verf(v, 14, 19, 2, 9, 3, 12, C["l"])
	var sy := 5 if p["staart"] == "laag" else 8
	Vorm.bx(v, 4, sy, 6, 4, 1, 4, C["d"])
	Vorm.bx(v, 1, sy + (0 if p["staart"] == "laag" else 1), 6, 4, 1, 4, C["d"])
	var hv := v.size()
	Vorm.ell(v, 14.6 + hx, 14.0 + hy, 7.5, 4.8, 4.6, 5.4, C["b"], {"e": 2.3})
	for y in range(9 + hy, 13 + hy):
		for z in range(3, 13): voor(v, y, z, C["l"], hv)
	var kuif := {"perk": 2, "hang": -1}.get(p["oor"], 0) as int
	for q in [[13, 2, 0], [11, 3, 1], [9, 2, 1]]: Vorm.bx(v, q[0] + hx, 18 + hy, 7, 2, q[1] + kuif - q[2], 2, C["d"])
	merk(v, 14 + hy, 5, 11, hv)
	for z in [3, 12]: voor(v, 11 + hy, z, BLOS, hv)
	Vorm.bx(v, 18 + hx, 12 + hy, 6, 2, 2, 4, C["e"])
	Vorm.bx(v, 20 + hx, 12 + hy, 7, 2, 1, 2, C["e"])
	if p["mond"] in [1, 3]:
		Vorm.bx(v, 18 + hx, 11 + hy, 6, 1, 1, 4, MOND)
		Vorm.bx(v, 18 + hx, (10 if p["mond"] == 3 else 11) + hy, 7, 3, 1, 2, (C["e"] as Color).darkened(0.12))
	var vl := int(p.get("vleugel", 0))
	for kant in 2:
		var bz := -1.0 if kant == 0 else 1.0
		var z := 7.5 + bz * 5.0
		var arm := int(p.get("poot", 0)) if kant == 1 else 0
		if arm == 1:
			Vorm.ell(v, 15.5, 8.6, z + 0.8, 4.4, 1.6, 1.2, C["d"], {"e": 2.4})
			Vorm.ell(v, 19.5, 9.4, z + 0.8, 2.2, 1.2, 1.2, (C["d"] as Color).darkened(0.12), {"e": 2.4})
		elif vl == 2 or arm > 1:
			var w := 1.0 if arm == 3 else 0.0
			for i in 5: Vorm.ell(v, 11.0 + w * i * 0.4, 9.0 + i * 2.1, z + bz * (0.5 + i * (0.9 - w * 0.3)), 2.7 - i * 0.25, 1.8, 1.3, C["d"] if i < 4 else (C["d"] as Color).darkened(0.12), {"e": 2.4})
		elif vl == 1:
			for i in 4: Vorm.ell(v, 10.5, 8.5 - i * 0.3, z + bz * i * 1.4, 3.4 - i * 0.4, 1.4, 1.2, C["d"] if i < 3 else (C["d"] as Color).darkened(0.12), {"e": 2.4})
		else: Vorm.ell(v, 10.6, 7.2, z, 3.8, 2.8, 1.1, C["d"], {"e": 2.4})
	return v

static func maak(kind: String, p: Dictionary) -> Array:
	match kind:
		"egel": return egel(p)
		"uil": return uil(p)
		"vogel": return vogel(p)
	return muis(p)

## Kop [midden-x, top-y, rx, rz] en hals, zoals ArtGasten.ankers.
static func ankers(kind: String, p: Dictionary) -> Dictionary:
	var hx: int = p["hx"]
	var hy := _hy(p)
	match kind:
		"egel": return {"kop": [17.5 + hx, 13.4 + hy, 4.2, 5.0], "hals": [14, 5, 17 + hx, 7 + hy, 3.0, 4.6, 0.35, 0.9]}
		"vogel": return {"kop": [14.6 + hx / 2, 18.0 + hy, 4.4, 5.0], "hals": [12, 7, 14 + hx / 2, 10 + hy, 4.2, 4.6, 0.55, 0.8]}
		"uil": return {"kop": [13.2 + hx / 2, 19.6 + hy, 4.6, 6.0], "hals": [12, 8, 13 + hx / 2, 11 + hy, 4.6, 5.0, 0.55, 0.8]}
	return {"kop": [17.5 + hx, 14.0 + hy, 4.2, 4.8], "hals": [13, 6, 16 + hx, 8 + hy, 2.7, 3.4, 0.5, 0.9]}

static func kop_vrij(kind: String, p: Dictionary) -> int:
	return {"egel": 13, "muis": 13, "uil": 18, "vogel": 17}[kind] + _hy(p)

static func ogen_van(kind: String, p: Dictionary) -> Array:
	var hx: int = p["hx"]
	var hy := _hy(p)
	match kind:
		"egel": return [22 + hx, 8 + hy, 3, 2, 4, 11]
		"vogel": return [18 + hx / 2, 13 + hy, 3, 3, 4, 11]
		"uil": return [17 + hx / 2, 13 + hy, 3, 3, 3, 12]
	return [21 + hx, 9 + hy, 3, 2, 4, 11]

## De punt van de bek of snavel, om iets in te houden.
static func bek(kind: String, p: Dictionary) -> Vector3i:
	var hx: int = p["hx"]
	var hy := _hy(p)
	match kind:
		"egel": return Vector3i(24 + hx, 5 + hy, 7)
		"vogel": return Vector3i(20 + hx / 2, 11 + hy, 7)
		"uil": return Vector3i(19 + hx / 2, 11 + hy, 7)
	return Vector3i(23 + hx, 7 + hy, 7)
