# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Om mee op pad te gaan: fiets, step, karren, zeilboot, slee. Langs x, de voorkant is rechtsonder; "draai" in p draait hem.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const PROEF := [["fiets", {"draai": 1}], ["step", {"draai": 1}], ["handkar", {"lading": "hooi"}], ["handkar", {"lading": "appels", "draai": 1}], ["mijnkar", {"lading": "glinster"}], ["zeilboot", {"draai": 3}]]
const HOUT: Array = Palet.HOUT
const BAND := Color("#6E6472")

static func tabel() -> Dictionary:
	return {"fiets": fiets, "step": step_, "handkar": handkar, "mijnkar": mijnkar, "rails": rails, "zeilboot": zeilboot, "slee": slee, "vlot": vlot}

## Wiel in het vlak langs x (dik voxels breed in z).
static func wiel(v: Array, cx: float, cy: float, z: int, r: float, k: Color, dik := 1, spaken := 6, naaf := Palet.STEEN[1], draai := 0.0) -> void:
	for x in range(floori(cx - r), ceili(cx + r) + 1):
		for y in range(floori(cy - r), ceili(cy + r) + 1):
			var q := Vector2(x - cx, y - cy)
			var d := q.length()
			if d > r + 0.2: continue
			var kl = null
			if d > r - 1.0: kl = k
			elif d < 1.2: kl = naaf
			elif spaken > 0 and absf(sin((q.angle() + draai) * spaken / 2.0)) * d < 0.75: kl = naaf
			if kl != null: Vorm.bx(v, x, y, z, 1, 1, dik, kl)

## Fiets met een mandje. rij (kleur), mand (true).
static func fiets(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.ROOD)
	wiel(v, -10, 6, 0, 6.2, BAND, 1, 4)
	wiel(v, 10, 6, 0, 6.2, BAND, 1, 4)
	for q in [[-10, 6, -4, 15], [-10, 6, 0, 6], [0, 6, -4, 15], [0, 6, 7, 15], [-4, 15, 7, 15], [10, 6, 7, 19]]: Vorm.tak(v, Vector3(q[0], q[1], 0), Vector3(q[2], q[3], 0), 0.0, r[2])
	Vorm.bx(v, -1, 5, -1, 3, 3, 3, Palet.STEEN[3])
	Vorm.bx(v, -1, 3, 2, 3, 1, 2, BAND)
	Vorm.bx(v, 0, 9, -3, 3, 1, 2, BAND)
	Vorm.bx(v, -5, 16, 0, 1, 2, 1, Palet.STEEN[2])
	Vorm.bx(v, -7, 18, -1, 5, 2, 3, HOUT[4])
	Vorm.bx(v, 6, 19, -4, 1, 1, 9, Palet.STEEN[2])
	for z in [-5, 4]: Vorm.bx(v, 4, 19, z, 3, 1, 2, HOUT[4])
	for x in range(-15, -4): Vorm.bx(v, x, 13 - int(absf(x + 10) * 0.35), -1, 1, 1, 3, r[3])
	for x in range(5, 16): Vorm.bx(v, x, 13 - int(absf(x - 10) * 0.35), 0, 1, 1, 1, r[3])
	if p.get("mand", true):
		Vorm.bx(v, 9, 14, -3, 7, 6, 7, HOUT[2])
		for y in [15, 17]: Vorm.verf(v, 9, 16, y, y, -3, 3, HOUT[3])
		Vorm.verf(v, 10, 14, 19, 19, -2, 2, HOUT[5])
		Vorm.verf(v, 9, 16, 19, 19, -3, -3, HOUT[1])
	Vorm.bx(v, 9, 11, 0, 2, 2, 1, Palet.LICHT)
	return v

static func step_(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.BLAUW)
	wiel(v, -9, 3, 0, 3.0, BAND, 2, 0)
	wiel(v, 9, 3, 0, 3.0, BAND, 2, 0)
	for x in [-9, 9]: Vorm.verf(v, x - 1, x + 1, 2, 4, 0, 1, Palet.STEEN[1])
	Vorm.bx(v, -8, 4, -1, 15, 1, 4, r[3])
	Vorm.bx(v, -6, 5, -1, 11, 1, 4, r[1])
	Vorm.tak(v, Vector3(9, 4, 0), Vector3(6, 21, 0), 0.0, r[2])
	Vorm.tak(v, Vector3(9, 4, 1), Vector3(6, 21, 1), 0.0, r[2])
	Vorm.bx(v, 5, 21, -4, 2, 2, 10, Palet.STEEN[2])
	for z in [-5, 5]: Vorm.bx(v, 5, 21, z, 2, 2, 2, Palet.ROOD[2])
	Vorm.bx(v, 7, 21, 2, 1, 2, 1, Palet.GEEL[2])
	return v

## Houten handkar. lading ("" "hooi" "appels" "kisten").
static func handkar(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -13, 7, -8, 26, 2, 16, HOUT[3])
	for z in [-9, 8]:
		for y in [10, 13]: Vorm.bx(v, -13, y, z, 26, 2, 1, HOUT[2])
		for x in [-13, -1, 11]: Vorm.bx(v, x, 7, z, 2, 8, 1, HOUT[4])
	for x in [-13, 12]:
		for y in [10, 13]: Vorm.bx(v, x, y, -8, 1, 2, 16, HOUT[1])
	for z in [-11, 9]: wiel(v, -2, 6, z, 6.4, HOUT[4], 2, 8, HOUT[2])
	Vorm.bx(v, -2, 5, -10, 1, 2, 20, HOUT[5])
	for z in [-7, 6]: Vorm.bx(v, 13, 8, z, 11, 1, 1, HOUT[3])
	Vorm.bx(v, 23, 8, -7, 1, 1, 14, HOUT[2])
	Vorm.bx(v, 11, 0, -1, 2, 7, 2, HOUT[4])
	match p.get("lading", ""):
		"hooi":
			var n := v.size()
			Vorm.ell(v, 0, 11, 0, 10.4, 10, 7.4, Palet.GEEL[2], {"e": 2.6, "ymin": 9})
			Vorm.spikkel(v, n, [Palet.GEEL[1], Palet.GEEL[3], Palet.GEEL[1]], 0.55, 2)
		"appels":
			Vorm.bx(v, -12, 9, -8, 24, 3, 16, HOUT[4])
			for i in 26:
				Vorm.ell(v, -10 + (i % 6) * 4 + (i / 6 % 2), 12.4 + Ruis.punt(i, 1, 4) * 1.6, -5.6 + i / 6 * 3.0, 2.0, 2.0, 2.0, [Palet.ROOD[2], Palet.ROOD[1], Palet.GRAS[2]][Ruis.heel(i, 2, 1) % 3])
		"kisten":
			Vorm.bx(v, -10, 9, -6, 9, 9, 10, HOUT[1])
			Vorm.verf(v, -10, -2, 13, 13, -6, 3, HOUT[4])
			Vorm.bx(v, 1, 9, -5, 8, 6, 9, Palet.MINT[1])
			Vorm.verf(v, 4, 5, 9, 14, -5, 3, Palet.ROZE[2])
	return v

## Karretje op rails voor de tunnel. lading ("" "steen" "glinster").
static func mijnkar(p := {}) -> Array:
	var v: Array = []
	var s: Array = Palet.STEEN
	for y in 11:
		var u := y / 4
		for x in range(-9 - u, 10 + u):
			for z in range(-6 - u, 7 + u):
				var rand := x in [-9 - u, -8 - u, 9 + u, 8 + u] or z in [-6 - u, -5 - u, 6 + u, 5 + u]
				if not rand and y > 0: continue
				v.append({"x": x, "y": 4 + y, "z": z, "k": s[2] if y == 10 else (Palet.ROOD[2] if y in [4, 5] else (s[3] if (x + z + 40) % 6 else s[2]))})
	for x in [-6, 6]:
		for z in [-7, 6]:
			wiel(v, x, 2.6, z, 2.7, s[5], 2, 0, s[2])
			Vorm.verf(v, x - 1, x + 1, 2, 3, z, z + 1, s[1])
	if p.get("lading", "") != "":
		var glim: bool = p["lading"] == "glinster"
		Vorm.bx(v, -8, 5, -5, 17, 7, 11, Palet.ROTS[4])
		for i in 16:
			var k: Color = Palet.ROTS[1 + i % 3]
			if glim and i % 2 == 0: k = [Palet.BLAUW[1], Palet.ROZE[2], Palet.MINT[2]][i / 2 % 3]
			Vorm.ell(v, -7 + (i % 5) * 3.5, 12 + Ruis.punt(i, 1, 2) * 4, -4 + i / 5 * 3, 2.6, 2.4, 2.4, k, {"e": 1.6 if glim and i % 2 == 0 else 3.0})
	return v

## Rails langs x, plat op de grond. lang.
static func rails(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 40)
	for x in range(0, lang, 5): Vorm.bx(v, x - lang / 2, 0, -9, 2, 1, 19, HOUT[4 if x % 2 else 5])
	for z in [-6, 6]: Vorm.bx(v, -lang / 2, 1, z, lang, 1, 1, Palet.STEEN[2])
	return v

## Zeilboot; de onderste twee voxels zitten onder water. rij (kleur van de romp), zeil (rij).
static func zeilboot(p := {}) -> Array:
	var v: Array = load("res://voorwerpen/hout.gd").roeiboot({"kleur": p.get("rij", Palet.BLAUW)}).filter(func(q): return not (q["y"] == 7 and absi(q["z"]) < 7) and not (q["y"] == 8 and absi(q["z"]) < 5))
	var z_: Array = p.get("zeil", Palet.ROZE)
	Vorm.bx(v, 2, 3, 0, 2, 46, 2, HOUT[3])
	for y in range(10, 46):
		var a := int((46 - y) * 0.44)
		for x in range(2 - a, 2): v.append({"x": x, "y": y, "z": 1 - int(sin(PI * float(2 - x) / maxf(1.0, a)) * 2.4), "k": Palet.WITHOUT[0] if (y - 10) / 6 % 2 else z_[1]})
	for y in range(12, 42):
		var a := int((42 - y) * 0.36)
		for x in range(4, 4 + a): v.append({"x": x, "y": y, "z": 0, "k": Palet.WITHOUT[0]})
	Vorm.bx(v, -14, 9, 0, 16, 1, 1, HOUT[2])
	for x in 6: Vorm.bx(v, -4 + x, 46 + x / 3, 0, 1, 3 - x / 4, 1, Palet.ROOD[2])
	return v

static func slee(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.ROOD)
	for z in [-5, 5]:
		Vorm.bx(v, -11, 0, z, 21, 1, 1, Palet.STEEN[2])
		Vorm.tak(v, Vector3(10, 0, z), Vector3(14, 4, z), 0.0, Palet.STEEN[2])
		Vorm.tak(v, Vector3(14, 4, z), Vector3(12, 7, z), 0.0, Palet.STEEN[2])
		for x in [-8, 6]: Vorm.bx(v, x, 1, z, 2, 4, 1, HOUT[4])
	for z in [-6, -2, 2, 6]: Vorm.bx(v, -11, 5, z - 1, 22, 1, 3, r[2 if z in [-6, 6] else 1])
	Vorm.tak(v, Vector3(12, 7, -5), Vector3(12, 7, 5), 0.0, HOUT[3])
	Vorm.tak(v, Vector3(13, 5, 0), Vector3(20, 0, 3), 0.0, Palet.PLEISTER[2])
	return v

## Vlot van stammen; drijft half in het water.
static func vlot(_p := {}) -> Array:
	var v: Array = []
	for i in 6:
		for x in range(-15 - i % 2, 16 - (i % 3)):
			for y in range(-2, 3):
				for z in 5:
					var d := Vector2(y, z - 2).length()
					if d < 2.4: v.append({"x": x, "y": y, "z": -14 + i * 5 + z, "k": HOUT[1 if d < 1.2 else 2] if x == 15 - (i % 3) else HOUT[3 if Ruis.punt(x / 5, i * 7 + z, 1) > 0.4 else 4]})
	for x in [-11, 9]: Vorm.bx(v, x, 2, -14, 2, 1, 29, Palet.ZAND[1])
	return v
