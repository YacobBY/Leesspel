# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op en om de lange tafel staat.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const M := preload("res://erbij/_modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT

static func kazen(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const R := 7.0
	for x in range(-7, 8):
		for y in range(0, 14):
			var d := Vector2(x, y - 6.6).length()
			if d > R: continue
			Vorm.bx(v, x, y, 1, 1, 1, 3, Palet.GEEL[3])
			if d < R - 1.2: Vorm.bx(v, x, y, 3, 1, 1, 1, Palet.GEEL[1])
	# gaten: drie grote (daar wonen de oogjes) en een paar kleintjes, zo verspreid dat het geen gezicht wordt
	var groot := [[-4, 7], [1, 9], [1, 3]]
	for g in groot:
		for q in [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2] if g[1] != 3 else [1, -1]]: Vorm.bx(v, g[0] + q[0], g[1] + q[1], 3, 1, 1, 1, Palet.GEEL[4])
	for q in [[-3, 3], [-2, 3], [-1, 6], [4, 6], [4, 7]]: Vorm.bx(v, q[0], q[1], 3, 1, 1, 1, Palet.GEEL[3])
	for i in [0, 1, 3, 3, 3][k]:
		var g: Array = groot[i]
		for x in 3: Vorm.bx(v, g[0] + x, g[1], 3, 1, 2, 1, Palet.GEEL[5])
		if k == 3: continue
		for x in [0, 2]: Vorm.bx(v, g[0] + x, g[1], 3, 1, 2, 1, WIT[0])
		var kijk := 0 if k != 4 else 1
		for x in [0, 2]: Vorm.bx(v, g[0] + x, g[1] + kijk, 3, 1, 1, 1, OOG)
	return (Vorm.draai(v) if p.get("om", false) else v)

static func gulzig(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var r: Array = Palet.ROOD
	var dik := 1 if k == 4 else 0
	var mond := Color("#5A3A40")
	Vorm.bx(v, -1, 0, -1, 3, 7, 3, Palet.STEEN[4])
	for y in 12:
		for x in range(-6, 7):
			for z in range(-4, 5):
				var bol: int = 4 + (dik if y > 1 and y < 8 else 0) - maxi(0, y - 9)
				if absi(x) > bol or absi(z) > 3 + dik: continue
				v.append({"x": x, "y": 6 + y, "z": z, "k": r[1] if y > 9 else r[2]})
	var zv := 3 + dik
	Vorm.verf(v, -4, 4, 14, 14, zv, zv, r[1])
	match k:
		0, 1, 4: Vorm.bx(v, -2, 11, zv, 5, 1, 1, mond)
		2:
			Vorm.bx(v, -3, 7, zv, 7, 6, 1, mond)
			Vorm.bx(v, -1, 7, zv, 3, 2, 2, Palet.ROZE[2])
			Vorm.bx(v, -2, 12, zv, 5, 1, 1, WIT[0])
		3:
			Vorm.bx(v, -2, 10, zv, 5, 1, 1, mond)
			Vorm.bx(v, 0, 8, zv + 1, 4, 3, 1, WIT[0])
		5:
			Vorm.bx(v, -1, 8, zv, 4, 4, 1, mond)
			for q in [[2, 10, 8], [-3, 13, 9], [4, 15, 7], [0, 17, 10], [-2, 9, 11]]: Vorm.bx(v, q[0], q[1], q[2], 2, 1, 1, WIT[0])
	if k == 0: Vorm.bx(v, -2, 8, zv, 5, 2, 1, WIT[0])
	else:
		for x in [-3, 2]:
			if k in [4, 5]: Vorm.bx(v, x, 14, zv, 2, 1, 1, mond)
			else:
				Vorm.bx(v, x, 13, zv, 2, 3, 1, WIT[0])
				Vorm.bx(v, x + (0 if x > 0 else 1), 13 + int(k == 1), zv, 1, 2, 1, mond)
	return (Vorm.draai(v) if p.get("om", false) else v)

static func _kaasje(v: Array, x: float, y: int, z: float, rij: Array) -> void:
	Vorm.cil(v, x, y, z, 3.4, 3, rij[2])
	Vorm.cil(v, x, y + 2, z, 2.4, 1, rij[1].lerp(rij[2], 0.3))

static func stoeltje(p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for q in [[-4, -4], [3, -4], [-4, 3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 5, 1, h[4])
	Vorm.bx(v, -4, 5, -4, 8, 1, 8, h[2])
	Vorm.bx(v, -4, 4, 3, 8, 1, 1, h[3])
	Vorm.bx(v, 3, 4, -4, 1, 1, 8, h[3])
	Vorm.bx(v, -4, 6, -4, 1, 13, 8, h[3])
	Vorm.bx(v, -4, 19, -3, 1, 1, 6, h[2])
	Vorm.verf(v, -4, -4, 6, 18, -4, -4, h[2])
	Vorm.verf(v, -4, -4, 6, 18, 3, 3, h[4])
	# de plek waar jaren een letter zat: licht hout, met twee spijkergaatjes. Rechts in beeld is -z.
	var s := ["###", "#..", "###", "..#", "###"]
	for r in 5:
		for a in 3: if s[r][a] == "#": Vorm.verf(v, -4, -4, 16 - r, 17 - r, 1 - a, 1 - a, h[0] if not p.get("letter", false) else Palet.BLAUW[3])
	if not p.get("letter", false): for q in [[8, 1], [8, -2]]: Vorm.verf(v, -4, -4, q[0], q[0], q[1], q[1], h[5])
	if p.get("hoed", false):
		Vorm.cil(v, 0, 6, 0, 4.6, 1, Palet.BLAUW[4])
		for j in 12:
			var n := v.size()
			Vorm.cil(v, 0.0 - j * 0.12, 7 + j, 0, 3.3 - j * 0.27, 1, Palet.BLAUW[3])
			for i in range(n, v.size()): if (int(v[i]["x"]) - int(v[i]["z"]) + j / 2 * 3 + 60) % 7 == 0 and j % 4 != 3: v[i]["k"] = Palet.GEEL[1]
	return v

static func brilbord(p := {}) -> Art.Plaat:
	var v: Array = []
	for z in [-9, 8]:
		Vorm.bx(v, 0, 0, z, 2, 27, 2, Palet.HOUT[4])
		Vorm.bx(v, 0, 27, z, 2, 1, 2, Palet.HOUT[2])
		Vorm.bx(v, -1, 0, z - 1, 4, 1, 4, Palet.AARDE[2])
	Vorm.bx(v, 0, 11, -7, 2, 15, 15, Palet.HOUT[3])
	Vorm.bx(v, 2, 11, -8, 1, 15, 17, Palet.HOUT[1])
	Vorm.verf(v, 2, 2, 11, 11, -8, 8, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 25, 25, -8, 8, Palet.HOUT[0])
	for y in [15, 20]: Vorm.verf(v, 2, 2, y, y, -8, 8, Palet.HOUT[2])
	for q in [[24, -7], [24, 7], [12, -7], [12, 7]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], Palet.HOUT[5])
	var bord := Art.bak(v)
	# de streepjes: op de pixel, langs het bord (rechts in beeld loopt het omhoog); donker, met een glinster erin
	var img := Image.create_empty(64, 90, false, Image.FORMAT_RGBA8)
	var glans: int = p.get("glans", 0)
	var zet := func(r: float, z: float, dy: int, c: Color) -> void: img.set_pixel(roundi((3.0 - z) * 2.0) + 32, roundi(3.0 + z - r * 2.0) + dy + 80, c)
	for r: Array in [[24, [[6.5, 3.5], [1.0, 3.0], [-4.0, 2.5]]], [19, [[6.5, 2.0], [2.0, 4.5]]], [14, [[6.5, 5.5], [-1.0, 4.0]]]]:
		for w: Array in r[1]:
			for i in int(w[1] * 2.0):
				var z: float = w[0] - i / 2.0
				var licht := posmod(i * 5 + int(r[0]) * 3 + glans * 4, 13)
				for dy in 3: zet.call(r[0], z, dy, Palet.GEEL[0] if licht == 0 and dy < 2 else (Palet.GEEL[3] if licht in [1, 12] else Palet.HOUT[5]))
	for i in 5: for dy in 4: zet.call(19, 4.0 - i / 2.0, dy, Palet.HOUT[0])               # de kale plek: hier hoort nog een letter
	if p.get("r", false): for q in [[1, 0], [1, 1], [1, 2], [1, 3], [2, 1], [3, 0]]: zet.call(19, 4.0 - q[0] / 2.0, q[1], Palet.GROT[4])     # een r van potlood
	# het krasje op de linker poot: een hart, met drie teentjes erboven
	for q in [[0, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2], [0, -3], [1, -4], [2, -3]]: img.set_pixel(32 - 15 + q[0], 80 + 1 + q[1], Palet.HOUT[1])
	var hoop: Array = []
	for x in range(-4, 5):
		for z in range(-5, 6):
			var d := Vector2(x / 4.2, z / 5.0).length()
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * 4.4 + Ruis.punt(x, z, 3) - 0.4))
			for y in range(maxi(0, h - 2), h): hoop.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) + y * 3, 5) % 3]})
	var lijst: Array = [[bord, 0, 0], [Art.Plaat.new(img, -32, -80), 0, 0], [Art.bak(hoop), 12, 6]]
	if p.get("oren", false):
		var w := {"w": Palet.ROTS[0], "W": Palet.ROTS[2], "p": Palet.ROZE[2], "d": Palet.ROTS[5], "b": Palet.ROOD[3], "B": Palet.ROOD[4]}
		lijst.append([Teken.vel(["..dd........dd..", ".dwwd......dwwd.", ".dwpwd....dwpwd.", ".dwppd....dppwd.", "..dwpwd..dwpwd..", "..dwppd..dppwd..", "...dwpwddwpwd...", "...dWppddppWd...", "....bbbbbbbb....", "...bB......Bb...", "...bB......Bb..."], w, -8, -11), 13, 2])
	return M.samen(lijst)

static func hoedrand(p := {}) -> Array:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	const R := 9.6
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if (x + z > 1) != voor: 
				if voor or d > 7.4: continue
			if d <= 7.4 and not voor: Vorm.bx(v, x, 1, z, 1, 2, 1, Palet.ROZE[3] if d < 6.5 else Palet.ROZE[2])        # de binnenkant: zacht en in de schaduw
			if d > 7.4 and d <= 8.6: for y in range(0, 5): Vorm.bx(v, x, y, z, 1, 1, 1, WIT[0] if y in [1, 2] else Palet.ROZE[2])
			elif d > 8.6 and d <= R + 1.0:
				var op := 5 if d < R else 6
				Vorm.bx(v, x, op - 1, z, 1, 1, 1, Palet.ROZE[1] if d < R else Palet.ROZE[2])
	if voor:                                                # het lint heeft een strik, en er zit een bloem op
		for q in [[8, 1, 2], [9, 1, 1], [9, 2, 3], [8, 3, 4]]: pass
		Vorm.ell(v, 6, 2, 8, 1.6, 1.8, 1.6, Palet.GEEL[2])
		for q in [[4, 2, 9], [8, 2, 7], [6, 0, 9], [6, 4, 8]]: Vorm.ell(v, q[0], q[1], q[2], 1.2, 1.2, 1.0, WIT[0])
	return v

static func broden(_p := {}) -> Array:
	var v: Array = []
	for q in [[-6, -7, 0], [4, -1, 1], [-3, 7, 0]]:
		var om: bool = q[2] == 1
		var n := v.size()
		Vorm.ell(v, q[0], 3.0, q[1], 6.0 if om else 3.6, 3.4, 3.6 if om else 6.0, Palet.HERFST[2], {"e": 2.3, "ymin": 0})
		for i in range(n, v.size()):
			var w: Dictionary = v[i]
			var langs: int = (w["x"] - q[0]) if om else (w["z"] - q[1])
			if w["y"] < 2: w["k"] = Palet.HERFST[3]
			elif posmod(langs + 1, 4) == 0 and w["y"] > 3: w["k"] = Palet.PLEISTER[0]
			elif w["y"] >= 5: w["k"] = Palet.HERFST[1]
	for q in [[9, 3], [2, 9], [10, -5], [-9, 3], [7, 8]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.HERFST[1])
	return v

const ROEST := [Color("#F2B08A"), Color("#E3936F"), Color("#CD7859"), Color("#AF604E")]      # het zeil van plekken/haven_kade

static func boot_stoel(p := {}) -> Array:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	for x in range(-13, 14):
		var half := 7.0 * sqrt(maxf(0.0, 1.0 - pow(absf(x) / 13.6, 2.6)))
		for z in range(-8, 9):
			if absf(z) > half: continue
			var rand := absf(z) > half - 1.4 or absi(x) >= 12
			if (rand and z > 0) != voor: continue
			if not rand:
				Vorm.bx(v, x, 1, z, 1, 1, 1, Palet.HOUT[3] if posmod(z, 3) else Palet.HOUT[4])
				continue
			var top := 6 + int(absi(x) > 9)
			for y in range(0, top): Vorm.bx(v, x, y, z, 1, 1, 1, Palet.HOUT[1] if y == top - 1 else (WIT[0] if y == top - 2 else (Palet.ROOD[3] if y < 2 else Palet.BLAUW[4])))
	if not voor:
		Vorm.bx(v, -8, 5, -6, 3, 1, 12, Palet.HOUT[2])
		Vorm.bx(v, 4, 2, -6, 2, 30, 2, Palet.HOUT[3])                      # zijn eigen mast, met het gelapte roestrode zeil van de kade
		Vorm.ell(v, 4.5, 32.5, -5.5, 1.4, 1.4, 1.4, Palet.GEEL[2])
		for x in range(-9, 4):
			for y in range(16 + (4 - x) / 5, 31 - (4 - x) / 2):
				var k: Color = ROEST[1] if x > -1 else (ROEST[2] if x > -7 else ROEST[3])
				if posmod(y - x / 3, 6) == 0: k = ROEST[3]
				if x in [-4, -3, -2, -1] and y in [20, 21, 22, 23]: k = Palet.BLAUW[2] if (x + y) % 2 else Palet.BLAUW[1]
				Vorm.bx(v, x, y, -6, 1, 1, 1, k)
	return v

static func stok_stoel(_p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(5, 0, 5), Vector3(4, 9, 4), 1.0, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[5], Palet.HOUT[3]], 0.4, 3)
	Vorm.tak(v, Vector3(5, 5, 4), Vector3(9, 9, 2), 0.0, Palet.HOUT[4])
	for q in [[9, 9, 2], [10, 9, 1], [9, 10, 1]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.HERFST[2])
	for q in [[3, 7], [7, 3], [7, 6]]: Vorm.ell(v, q[0], 0.6, q[1], 1.6, 1.2, 1.6, Palet.STEEN[2])
	return v

static func krukje(p := {}) -> Array:
	var v: Array = []
	var k: Array = Palet.MINT if not p.get("stoel", false) else Palet.LILA
	Vorm.cil(v, 5, 6, 5, 4.2, 2, k[2])
	Vorm.verf(v, -9, 19, 7, 7, -9, 19, k[1])
	for q in [[10, 5], [5, 10], [8, 8]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(5 + (q[0] - 5) * 0.4, 5, 5 + (q[1] - 5) * 0.4), 0.3, Palet.HOUT[4])
	if p.get("stoel", false):
		for q in [[9, 1], [1, 9]]: Vorm.bx(v, q[0], 8, q[1], 1, 2, 1, Palet.HOUT[4])
	return v

static func snoertje(p := {}) -> Art.Plaat:
	var d := M.draad(0, 0, p.dx, p.dy, 12.0, Palet.HOUT[4])
	var lijst: Array = [[d, 0, 0]]
	var n: int = absi(int(p.dx)) / 11
	for i in range(1, n):
		var t := float(i) / n
		var kl: Array = [Palet.LICHT, Palet.LICHT_D]
		lijst.append([Teken.vel(["..h..", ".aaa.", "aaaab", "aaabb", ".bbb."], {"h": Palet.HOUT[4], "a": kl[0], "b": kl[1]}, -2, 0), roundi(p.dx * t), roundi(p.dy * t + sin(PI * t) * 12.0)])
	return M.samen(lijst)


## Een stoel hoort bij een gast en komt en gaat: zijn schaduw zit daarom doorschijnend in zijn eigen plaat (net als in erbij/_bouw.gd).
const DAMP := Color(0.07, 0.07, 0.47, 0.22)
static func met_schaduw(v: Array) -> Art.Plaat:
	var pl: Art.Plaat = Art.bak(v)
	var punten := {}
	for q in v:
		var x := roundi(q["x"] - 0.35 * (q["y"] + 1.0))
		var z := roundi(q["z"] + 0.20 * (q["y"] + 1.0))
		punten[Vector2i(x, z)] = true
	var img := Image.create_empty(160, 100, false, Image.FORMAT_RGBA8)
	for q: Vector2i in punten:
		var a := Vector2i((q.x - q.y) * 2 + 80, q.x + q.y + 50)
		for x in range(-1, 3): for y in 2: if Rect2i(0, 0, 160, 100).has_point(a + Vector2i(x, y)): img.set_pixelv(a + Vector2i(x, y), DAMP)
	var r := img.get_used_rect()
	return M.samen([[Art.Plaat.new(img.get_region(r), r.position.x - 80, r.position.y - 50), 0, 0], [pl, 0, 0]])

## De brievenbus ligt om: het gezicht naar voren, de paal opzij. beeld als bij gulzig (2 mond open, 3 met een blad, 4 kauwen, 5 hikken).
static func bus_om(p := {}) -> Array:
	var q2 := p.duplicate()
	q2.erase("om")
	var v: Array = gulzig(q2)
	var k: int = p.get("beeld", 0)
	for q in v:
		if int(q["z"]) >= 4 and q["k"] == WIT[0] and k in [3, 5]: q["k"] = Palet.HERFST[2]      # geen brief maar een blad
	if k == 0: for q in [[-1, 10, 2], [0, 10, 4], [1, 9, 3], [2, 8, 2], [0, 9, 3]]: Vorm.bx(v, q[0], q[1], 4, 1, 1, q[2] / 2, Palet.HERFST[2 if q[2] > 2 else 3])
	if k == 3: Vorm.bx(v, 1, 9, 5, 3, 1, 1, Palet.HERFST[4])
	for q in v:
		var x: int = q["x"]
		q["x"] = 11 - int(q["y"])
		q["y"] = 4 - x + (1 if int(p.get("beeld", 0)) == 4 else 0)
	return (Vorm.draai(v) if p.get("om", false) else v)

## Ebbe: een stevige kist met een kussen.
static func stoel_ebbe(_p := {}) -> Art.Plaat:
	var v: Array = []
	var h: Array = Palet.HOUT
	Vorm.bx(v, -8, 0, -8, 16, 9, 16, h[2])
	for y in [2, 5, 8]:
		Vorm.verf(v, 7, 7, y, y, -8, 7, h[4])
		Vorm.verf(v, -8, 7, y, y, 7, 7, h[4])
	for q in [[7, -8], [7, 7], [-8, 7]]: Vorm.verf(v, q[0], q[0], 0, 8, q[1], q[1], h[1])
	Vorm.ell(v, 0, 10, 0, 7.0, 2.4, 7.0, Palet.LILA[2], {"e": 3.2, "ymin": 9})
	for q in [[6, 6], [6, -7], [-7, 6]]: Vorm.bx(v, q[0], 10, q[1], 2, 2, 2, Palet.GEEL[2])
	Vorm.bx(v, 0, 12, 0, 1, 1, 1, Palet.GEEL[2])
	return met_schaduw(v)

## Roest: een ton met een roeispaan als leuning.
static func stoel_roest(_p := {}) -> Art.Plaat:
	var v: Array = []
	var h: Array = Palet.HOUT
	for y in 11:
		var r := 5.6 + sin(y / 10.0 * PI) * 1.2
		Vorm.cil(v, 0, y, 0, r, 1, Palet.STEEN[3] if y in [2, 8] else h[2])
	for q in v: if q["k"] == h[2] and posmod(int(rad_to_deg(Vector2(q["x"], q["z"]).angle())) + 360, 40) < 9: q["k"] = h[3]
	Vorm.cil(v, 0, 11, 0, 5.0, 1, h[1])
	Vorm.cil(v, 0, 12, 0, 4.2, 1, Palet.BLAUW[2])
	Vorm.tak(v, Vector3(-6, 3, 2), Vector3(-6, 20, -1), 0.6, h[1])          # de roeispaan staat erachter
	Vorm.ell(v, -6, 25, -2, 1.0, 5.6, 2.8, h[1], {"e": 2.6})
	Vorm.verf(v, -8, -4, 27, 31, -6, 3, Palet.BLAUW[3])
	return met_schaduw(v)

## Soes: een hoedendoos met een lint en een strik.
static func stoel_soes(_p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.6, 7, Palet.ROZE[1])
	for q in v: if posmod(int(rad_to_deg(Vector2(q["x"], q["z"]).angle())) + 360, 30) < 10: q["k"] = WIT[0]
	Vorm.cil(v, 0, 7, 0, 7.4, 3, Palet.ROZE[2])
	Vorm.cil(v, 0, 9, 0, 7.4, 1, Palet.ROZE[1])
	Vorm.verf(v, -9, 9, 0, 9, -1, 0, Palet.GEEL[2])
	Vorm.verf(v, -1, 0, 0, 9, -9, 9, Palet.GEEL[2])
	for q in [[-2, -2], [2, 2], [-2, 2], [2, -2]]: Vorm.ell(v, q[0], 11, q[1], 1.6, 1.4, 1.6, Palet.GEEL[2])
	Vorm.bx(v, -1, 10, -1, 2, 3, 2, Palet.GEEL[3])
	return met_schaduw(v)

static func boot(p := {}) -> Art.Plaat:
	return met_schaduw(boot_stoel(p)) if int(p.get("kant", 0)) == 0 else Art.bak(boot_stoel(p))
static func kruk(p := {}) -> Art.Plaat: return met_schaduw(krukje(p))
static func hoed(p := {}) -> Art.Plaat:
	return met_schaduw(hoedrand(p)) if int(p.get("kant", 0)) == 0 else Art.bak(hoedrand(p))
static func brood(p := {}) -> Art.Plaat: return met_schaduw(broden(p))

## De stok van Flap, met zijn grapje: 1 hij wiebelt, 2 er landt een specht, 3 en 4 de specht tikt.
static func stok(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = stok_stoel()
	if k == 1:
		for q in v: if q["y"] > 2: q["x"] = int(q["x"]) + int(q["y"]) / 5
	if k >= 2:
		var r: Array = Palet.ROOD
		var kx := 0 if k != 4 else -1
		Vorm.ell(v, 9, 7, 6, 2.0, 3.4, 2.0, OOG.lightened(0.2), {"e": 2.4})         # hij hangt aan de zijkant
		Vorm.bx(v, 10, 5, 7, 2, 4, 1, WIT[0])
		Vorm.ell(v, 8.6 + kx, 11.6, 6, 2.0, 1.9, 2.0, WIT[0], {"e": 2.4})
		Vorm.ell(v, 8.8 + kx, 13.2, 6, 1.9, 1.2, 1.9, r[2], {"e": 2.4})
		Vorm.bx(v, 5 + kx, 11, 6, 2, 1, 1, Palet.GEEL[3])
		Vorm.bx(v, 9 + kx, 12, 8, 1, 1, 1, OOG)
		Vorm.bx(v, 10 + kx, 12, 7, 1, 1, 1, OOG)
		Vorm.bx(v, 9, 1, 6, 1, 3, 1, OOG.lightened(0.1))
	return v

## De das van Wolle, uit het zolderraam. punten in pixels vanaf het voetpunt.
static func das(p := {}) -> Art.Plaat:
	var l: Array = p.punten
	var r := Rect2i(l[0][0], l[0][1], 1, 1)
	for q in l: r = r.expand(Vector2i(q[0], q[1]))
	r = r.grow(9)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var langs := 0.0
	var vorig := Vector2.INF
	for i in l.size() - 1:
		var a := Vector2(l[i][0], l[i][1])
		var b := Vector2(l[i + 1][0], l[i + 1][1])
		var v0 := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var v1 := Vector2(l[mini(l.size() - 1, i + 2)][0], l[mini(l.size() - 1, i + 2)][1])
		var n := ceili(a.distance_to(b) * 2.0)
		for t in n:
			var m := a.cubic_interpolate(b, v0, v1, float(t) / n) - Vector2(r.position)
			if vorig != Vector2.INF: langs += m.distance_to(vorig)
			vorig = m
			var rij: Array = [Palet.ROOD, Palet.GEEL, Palet.BLAUW][int(langs / 8.0) % 3]
			for s in range(-4, 5):
				var q := Vector2i(roundi(m.x) + s, roundi(m.y - s * 0.5))
				if not Rect2i(Vector2i.ONE, r.size - Vector2i(2, 2)).has_point(q): continue
				var steek := posmod(int(langs) + absi(s) , 3) == 0
				img.set_pixelv(q, rij[3] if s == -4 or steek else rij[2] if s < 3 else rij[1])
	# franje
	var e := Vector2(l[-1][0], l[-1][1]) - Vector2(r.position)
	for s in range(-4, 5, 2): for y in 4: img.set_pixel(clampi(roundi(e.x) + s, 0, r.size.x - 1), clampi(roundi(e.y - s * 0.5) + y, 0, r.size.y - 1), Palet.GEEL[1])
	load("res://plekken/markt_tafel/gevels.gd")._omlijn(img)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## De paal van de lijn; het blad ligt links ervan, vrij van de brievenbus.
static func paal(p := {}) -> Art.Plaat:
	var lijst: Array = [[M.paal(p), 0, 0]]
	if p.get("briefje", false): lijst.append([M.blad(), 14, 3])
	return M.samen(lijst)

## Stoom uit de pan: ze komt door het gat in het putdak en trekt naar rechts weg. 6 beeldjes, voetpunt = het gat.
static func stoom(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(64, 80, false, Image.FORMAT_RGBA8)
	for i in 7:
		var t := (i + k / 6.0) / 7.0
		var m := Vector2(8 + t * 34.0 + sin(t * 9.0) * 3.0, 74 - t * 62.0)
		var r := 2.4 + sin(minf(1.0, t * 1.15) * PI) * 6.0
		for bol: Array in [[0.0, 0.0, 1.0], [-0.8, 0.45, 0.7], [0.85, 0.3, 0.72]]:
			var c := m + Vector2(bol[0], bol[1]) * r
			var rr: float = r * bol[2]
			for y in range(maxi(0, int(c.y - rr) - 1), mini(80, int(c.y + rr) + 2)):
				for x in range(maxi(0, int(c.x - rr) - 1), mini(64, int(c.x + rr) + 2)):
					var d := Vector2(x, y) - c
					if d.length() > rr: continue
					if t > 0.80 and (x + y) % 2 == 0: continue
					var licht := d.x - d.y > -rr * 0.5
					if p.get("nacht", false):                       # onderaan licht hij op van de soep (Palet.LICHT blijft 's avonds helder), bovenaan is hij lila en ijl
						var warm := t < 0.38 or t < 0.62 and (x + y) % 2 == 0
						img.set_pixel(x, y, Color(Palet.LICHT if licht else Palet.LICHT_D, 0.84 - t * 0.5) if warm else Color(Palet.LILA[0], 0.62 - t * 0.42))
					else: img.set_pixel(x, y, Color(WIT[0], 0.80) if licht else Color(Palet.LILA[0], 0.80))
	return Art.Plaat.new(img, -10, -74)
