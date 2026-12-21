# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Houtwerk buiten: brug, steiger, bootjes, hekken, borden, bankje. "draai": 1 in p zet iets een kwartslag om.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary:
	return {"brug": brug, "steiger": steiger, "roeiboot": roeiboot, "wegwijzer": wegwijzer, "hek": hek, "bord": bord, "ton": ton,
		"emmer": emmer, "krat": krat, "ladder": ladder, "vissersstok": vissersstok, "put": put}

static func _plank(x: int, zaad: int) -> Color:
	return [Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[1], Palet.HOUT[2]][Ruis.heel(x, 0, zaad) % 4]

## Houten brug langs x, met leuning. lang, breed, bol (voxels hoger in het midden; 0 = vlak, dan kunnen dieren eroverheen).
## Alleen de helft "deel": "achter" (dek en achterste leuning) of "voor" (voorste leuning), of alles.
static func brug(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 44)
	var breed: int = p.get("breed", 20)
	var bol: float = p.get("bol", 0.0)
	var deel: String = p.get("deel", "")
	for x in lang:
		var y := roundi(sin(PI * x / (lang - 1.0)) * bol)
		var px := x - lang / 2
		if deel != "voor":
			for z in breed:
				v.append({"x": px, "y": y - 1, "z": z - breed / 2, "k": Palet.HOUT[3] if x % 5 == 0 else _plank(x / 5, 3)})
			Vorm.bx(v, px, y - 4, breed / 2 - 1, 1, 3, 1, Palet.HOUT[4])
			Vorm.bx(v, px, y - 4, -breed / 2, 1, 3, 1, Palet.HOUT[4])
		for kant in 2:
			if (deel == "voor" and kant == 0) or (deel == "achter" and kant == 1): continue
			var z := breed / 2 if kant else -breed / 2 - 1
			if x % 14 in [1, 2] or x >= lang - 2:
				Vorm.bx(v, px, y - 1, z, 1, 14, 2, Palet.HOUT[3])
				Vorm.bx(v, px, y + 13, z, 1, 1, 2, Palet.HOUT[1])
			else:
				Vorm.bx(v, px, y + 9, z, 1, 2, 1, Palet.HOUT[2])
				Vorm.bx(v, px, y + 4, z, 1, 1, 1, Palet.HOUT[3])
	return v

## Steiger langs x op palen. lang, breed, diep (voxels onder het dek).
static func steiger(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 36)
	var breed: int = p.get("breed", 14)
	var diep: int = p.get("diep", 5)
	for x in lang:
		for z in breed:
			v.append({"x": x, "y": -1, "z": z, "k": Palet.HOUT[3] if x % 5 == 0 else _plank(x / 5, 8)})
		Vorm.bx(v, x, -2, breed - 1, 1, 1, 1, Palet.HOUT[4])
	for x in [2, lang / 2, lang - 3]:
		for z in [0, breed - 2]:
			var top := 5 if x == lang - 3 else 0
			Vorm.bx(v, x, -diep, z, 2, diep + top, 2, Palet.HOUT[4])
			if top: Vorm.bx(v, x, top - 1, z, 2, 1, 2, Palet.HOUT[1])
	return v

## Roeibootje langs x. kleur (een rij uit Palet). Drijft: de onderste twee voxels zitten onder water.
static func roeiboot(p := {}) -> Array:
	var v: Array = []
	var rij: Array = p.get("kleur", Palet.ROOD)
	var lang := 34
	for x in lang:
		var t := (x - (lang - 1) / 2.0) / (lang / 2.0)
		var half := 7.6 * sqrt(maxf(0.0, 1.0 - pow(absf(t), 3.0)))
		var kiel := roundi(pow(absf(t), 3.0) * 3.0)
		var boord := 6 + roundi(pow(absf(t), 2.4) * 4.0)
		for z in range(-8, 9):
			if absf(z) > half: continue
			var rand := absf(z) > half - 1.3 or x < 2 or x > lang - 3
			for y in range(kiel, boord + 1):
				if rand:
					v.append({"x": x - lang / 2, "y": y, "z": z, "k": Palet.WITHOUT[0] if y == boord else (Palet.WITHOUT[1] if y == boord - 2 else rij[2 if y > 2 else 3])})
				elif y == 2: v.append({"x": x - lang / 2, "y": y, "z": z, "k": Palet.HOUT[2 if z % 4 else 3]})
	for x in [-8, 6]:
		Vorm.bx(v, x, 5, -6, 4, 1, 13, Palet.HOUT[1])
	Vorm.tak(v, Vector3(-3, 7, 9), Vector3(9, 8, -3), 0.4, Palet.HOUT[2])
	Vorm.bx(v, 9, 7, -6, 5, 1, 3, Palet.HOUT[1])
	return v

## Wegwijzer. armen (1..3): om en om naar +x en naar +z.
static func wegwijzer(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 0, -1, 3, 32, 3, Palet.HOUT[3])
	Vorm.bx(v, -2, 0, -2, 5, 2, 5, Palet.HOUT[4])
	Vorm.bx(v, -1, 32, -1, 3, 1, 3, Palet.HOUT[1])
	for i in int(p.get("armen", 2)):
		var y := 24 - i * 8
		if i % 2 == 0:
			Vorm.bx(v, -4, y, 2, 16, 6, 1, Palet.HOUT[1])
			for k in 3: Vorm.bx(v, 12 + k, y + k, 2, 1, 6 - 2 * k, 1, Palet.HOUT[1])
			for k in 3: Vorm.bx(v, -1 + k * 4, y + 2, 2, 3, 1, 1, Palet.HOUT[5])
		else:
			Vorm.bx(v, 2, y, -4, 1, 6, 16, Palet.HOUT[1])
			for k in 3: Vorm.bx(v, 2, y + k, 12 + k, 1, 6 - 2 * k, 1, Palet.HOUT[1])
			for k in 3: Vorm.bx(v, 2, y + 2, -1 + k * 4, 1, 1, 3, Palet.HOUT[5])
	return v

## Hek langs x. lang, wit (true).
static func hek(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 28)
	var rij: Array = Palet.WITHOUT if p.get("wit", false) else Palet.HOUT.slice(1)
	for x in range(0, lang, 9):
		Vorm.bx(v, x, 0, 0, 2, 12, 2, rij[2])
		Vorm.bx(v, x, 12, 0, 2, 1, 2, rij[0])
	for y in [4, 8]: Vorm.bx(v, 0, y, 1, lang - lang % 9 + 2, 2, 1, rij[1])
	return v

## Bordje op een paal. kleur (Color van het blad).
static func bord(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 9, 2, Palet.HOUT[4])
	Vorm.bx(v, -8, 8, 1, 18, 12, 2, Palet.HOUT[3])
	Vorm.bx(v, -7, 9, 3, 16, 10, 1, p.get("kleur", Palet.HOUT[0]))
	for k in 3: Vorm.bx(v, -5, 11 + k * 3, 3, [8, 12, 10][k], 1, 1, Palet.HOUT[5])
	return v

static func ton(_p := {}) -> Array:
	var v: Array = []
	for y in 15:
		Vorm.cil(v, 0, y, 0, 5.4 + sin(PI * y / 14.0) * 1.4, 1, Palet.STEEN[4] if y in [3, 11] else Palet.HOUT[3])
	for q in v:
		if q["k"] == Palet.HOUT[3] and (int(q["x"]) - int(q["z"]) + 40) % 4 == 0: q["k"] = Palet.HOUT[4]
	Vorm.cil(v, 0, 15, 0, 4.6, 1, Palet.HOUT[1])
	return v

static func emmer(p := {}) -> Array:
	var v: Array = []
	for y in 7:
		for x in range(-5, 6):
			for z in range(-5, 6):
				var d := Vector2(x, z).length()
				var r := 3.2 + y * 0.2
				if d <= r and (d > r - 1.2 or y == 0 or (y == 5 and p.get("water", true))): v.append({"x": x, "y": y, "z": z, "k": Palet.WATER[1] if y == 5 and d <= r - 1.2 else (Palet.BLAUW[2] if y != 6 else Palet.BLAUW[1])})
	return v

static func krat(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -6, 0, -5, 12, 9, 10, Palet.HOUT[2])
	for y in [2, 5]:
		Vorm.verf(v, -6, 6, y, y, -5, 5, Palet.HOUT[4])
	for x in [-6, 5]: Vorm.verf(v, x, x, 0, 9, 4, 5, Palet.HOUT[1])
	return v

## Ladder tegen de linker muur (langs z). hoog.
static func ladder(p := {}) -> Array:
	var v: Array = []
	var hoog: int = p.get("hoog", 40)
	for z in [0, 9]: Vorm.bx(v, 0, 0, z, 2, hoog, 2, Palet.HOUT[3])
	for y in range(4, hoog, 6): Vorm.bx(v, 0, y, 2, 1, 2, 7, Palet.HOUT[1])
	return v

static func vissersstok(_p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(0, 0, 0), Vector3(4, 26, -14), 0.0, Palet.HOUT[3])
	Vorm.tak(v, Vector3(4, 26, -14), Vector3(4, 4, -14), 0.0, Palet.STEEN[1])
	Vorm.bx(v, 3, 3, -15, 2, 2, 2, Palet.ROOD[2])
	return v

## Waterput met dakje.
static func put(_p := {}) -> Array:
	var v: Array = []
	for y in 11:
		for x in range(-10, 11):
			for z in range(-10, 11):
				var d := Vector2(x, z).length()
				if d > 10.2 or d < 7.0 and y != 6: continue
				if d < 7.0: v.append({"x": x, "y": y, "z": z, "k": Palet.WATER[4]})
				else: v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[1] if y == 10 else (Palet.STEEN[4] if y % 4 == 3 or (x - z + y / 4 * 3 + 60) % 7 == 0 else Palet.STEEN[2])})
	for x in [-9, 8]: Vorm.bx(v, x, 10, -1, 2, 20, 2, Palet.HOUT[3])
	Vorm.bx(v, -8, 24, 0, 17, 1, 1, Palet.HOUT[4])
	Vorm.bx(v, -2, 16, -1, 4, 4, 4, Palet.HOUT[2])
	for j in 8:
		for x in range(-13, 14):
			for z in [-9 + j, 9 - j]: Vorm.bx(v, x, 28 + j, z - 1, 1, 1, 2, Palet.DAKPAN[2 if (x + 13) % 5 else 3])
	return v
