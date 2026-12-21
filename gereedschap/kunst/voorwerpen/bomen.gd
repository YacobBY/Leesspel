# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Nog meer bomen en bloemen, naast die in natuur.gd. Voetpunt in het midden. Bijna alles heeft "maat" en "zaad".
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")

static func tabel() -> Dictionary:
	return {"appelboom": appelboom, "eik": eik, "populier": populier, "knotwilg": knotwilg, "jongeboom": jongeboom, "kaleboom": kaleboom,
		"tulpen": tulpen, "zonnebloemen": zonnebloemen, "lavendel": lavendel, "paddengroep": paddengroep, "klaprozen": klaprozen, "bosbes": bosbes}

## Lage, brede boom met appels. maat, zaad, vrucht (Color), n (hoeveel; 0 = leeg geplukt).
static func appelboom(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Natuur._stam(v, 2.4 * m, int(20 * m), zaad)
	Vorm.tak(v, Vector3(0, 12 * m, 0), Vector3(7 * m, 20 * m, -1), 0.8, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 11 * m, 0), Vector3(-1, 20 * m, 7 * m), 0.8, Palet.HOUT[5])
	for q in [[0, 25, 0, 11.0, 8.0], [8, 22, -3, 7.5, 6.0], [-4, 22, 8, 7.5, 6.0], [5, 23, 6, 7.0, 6.0], [-7, 23, -4, 7.0, 6.0], [1, 31, -1, 7.5, 5.5]]:
		Vorm.loof(v, q[0] * m, q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, Palet.LOOF, {"zaad": zaad + int(q[0])})
	var k: Color = p.get("vrucht", Palet.ROOD[2])
	# een appel hangt aan de voorste blaadjes van zijn plek op het scherm, dan valt hij er niet achter
	var voorste := {}
	for q in v:
		if q["y"] < 17 * m or q["y"] > 31 * m: continue
		var plek := Vector2i(q["x"] - q["z"], q["x"] + q["z"] - 2 * q["y"])
		if not voorste.has(plek) or q["x"] + q["z"] > voorste[plek]["x"] + voorste[plek]["z"]: voorste[plek] = q
	var al: Array = []
	var plekken: Array = voorste.keys()
	for i in 200:
		if al.size() >= int(p.get("n", 12)): break
		var plek: Vector2i = plekken[Ruis.heel(i, 3, zaad) % plekken.size()]
		if absi(plek.x) > 15 * m or al.any(func(w): return absi(w.x - plek.x) * 2 + absi(w.y - plek.y) < 14): continue
		al.append(plek)
		var q: Dictionary = voorste[plek]
		Vorm.bx(v, q["x"], q["y"], q["z"], 3, 2, 2, k)
		Vorm.bx(v, q["x"], q["y"], q["z"], 2, 2, 3, k)
		Vorm.bx(v, q["x"] + 1, q["y"] + 2, q["z"] + 1, 1, 1, 1, Palet.LOOF[5])
	return v

## Oude dikke boom. maat, zaad, kleur, hol (true: een donker gat in de stam, aan de kant "x" of "z").
static func eik(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = Natuur.TINT[p.get("kleur", "groen")]
	var n := v.size()
	Vorm.cil(v, 0, 0, 0, 8.4 * m, 2, Palet.HOUT[4])
	Vorm.cil(v, 0, 2, 0, 7.0 * m, 3, Palet.HOUT[4])
	Vorm.cil(v, 0, 5, 0, 6.0 * m, int(22 * m), Palet.HOUT[4], 5.0 * m)
	for q in [[9, 0, 4], [4, 0, 10], [-9, 0, 3], [8, 0, -6]]: Vorm.tak(v, Vector3(q[0] * 0.4, 5, q[2] * 0.4) * m, Vector3(q[0] * 1.15, 0, q[2] * 1.15) * m, 1.2, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 20, 0) * m, Vector3(12, 30, -3) * m, 1.8, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 19, 0) * m, Vector3(-3, 30, 12) * m, 1.8, Palet.HOUT[4])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var r := Ruis.punt(int(q["x"]) - int(q["z"]) * 3, int(q["y"]) / 5, zaad)
		q["k"] = Palet.HOUT[3 if r > 0.72 else (5 if r < 0.3 else 4)]
	if p.get("hol", true):
		for q in v:
			var opzij: int = q["z"] if p.get("kant", "x") == "x" else q["x"]
			var naar: int = q["x"] if p.get("kant", "x") == "x" else q["z"]
			var d := Vector2(opzij / (3.4 * m), (q["y"] - 11 * m) / (5.0 * m)).length()
			if naar > 2 * m and d < 1.35: q["k"] = Color("#4E3B39") if d < 1.0 else Palet.HOUT[2]
	for q in [[0, 38, 0, 15.0, 11.0], [13, 33, -4, 10.0, 8.0], [-5, 33, 13, 10.0, 8.0], [9, 35, 9, 10.0, 8.5], [-12, 35, -4, 10.0, 8.5], [3, 47, -2, 11.0, 8.0], [-6, 43, 7, 9.0, 7.0]]:
		Vorm.loof(v, q[0] * m, q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, rij, {"zaad": zaad + int(q[0]), "licht": 0.05 * (q[1] - 36) / 6.0})
	return v

## Hoog en smal, mooi in een rij langs een weg. maat, zaad, kleur.
static func populier(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Natuur._stam(v, 1.9 * m, int(14 * m), zaad)
	for i in 6:
		var r: float = [5.4, 6.6, 6.8, 6.0, 4.8, 3.2][i] * m
		Vorm.loof(v, (Ruis.punt(i, 1, zaad) - 0.5) * 2 * m, (15 + i * 9) * m, (Ruis.punt(i, 2, zaad) - 0.5) * 2 * m, r, 8.0 * m, r, Natuur.TINT[p.get("kleur", "groen")], {"zaad": zaad + i, "licht": i * 0.02})
	return v

## Dikke lage stam met een pruik van takjes, hoort bij een sloot. maat, zaad.
static func knotwilg(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Vorm.cil(v, 0, 0, 0, 4.6 * m, int(16 * m), Palet.HOUT[4], 4.0 * m)
	Vorm.ell(v, 0, 16 * m, 0, 6.0 * m, 3.6 * m, 6.0 * m, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.45, zaad)
	for i in int(46 * m):
		var h := TAU * Ruis.punt(i, 1, zaad)
		var r := 2.0 + 9.0 * sqrt(Ruis.punt(i, 2, zaad))
		var hoog := (17.0 - r * 0.7) * (0.7 + 0.3 * Ruis.punt(i, 3, zaad))
		var a := Vector3(cos(h) * r * 0.35, 18, sin(h) * r * 0.35) * m
		var b := Vector3(cos(h) * r, 18 + hoog, sin(h) * r) * m
		var n := int(a.distance_to(b))
		for j in n + 1:
			var q := a.lerp(b, float(j) / n)
			var c: Color = Palet.HOUT[4] if j < n * 0.2 else Palet.tint(Palet.WILG, 0.75 - 0.5 * j / n + (Ruis.punt(i, j, zaad) - 0.5) * 0.3 + (0.12 if sin(h) > 0.3 else 0.0))
			Vorm.bx(v, roundi(q.x), roundi(q.y), roundi(q.z), 1 + int(j % 3 == 1), 1, 1 + int(j % 3 == 2), c)
	return v

## Klein boompje aan een paaltje. zaad, kleur.
static func jongeboom(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	Vorm.bx(v, 0, 0, 0, 1, 16, 1, Palet.HOUT[4])
	Vorm.bx(v, 1, 0, 0, 1, 16, 1, Palet.HOUT[4])
	Vorm.bx(v, -3, 0, 1, 2, 13, 2, Palet.HOUT[2])
	Vorm.bx(v, -2, 9, 0, 4, 2, 2, Palet.ROOD[2])
	Vorm.loof(v, 1, 20, 0, 5.6, 5.4, 5.6, Natuur.TINT[p.get("kleur", "groen")], {"zaad": zaad, "ruw": 0.5})
	Vorm.loof(v, 3, 25, -1, 3.6, 3.6, 3.6, Natuur.TINT[p.get("kleur", "groen")], {"zaad": zaad + 1, "ruw": 0.5, "licht": 0.08})
	return v

## Boom zonder blad (moeras, winter). maat, zaad, sneeuw (true).
static func kaleboom(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Natuur._stam(v, 2.8 * m, int(20 * m), zaad)
	var rij := [[Vector3(0, 16, 0), 0.3, 24.0, 3]]
	var werk := [[Vector3(0, 17, 0) * m, Vector3(0.35, 1, -0.5), 15.0 * m, 1.3], [Vector3(0, 15, 0) * m, Vector3(0.9, 0.9, 0.1), 14.0 * m, 1.1],
		[Vector3(0, 14, 0) * m, Vector3(-0.2, 0.9, 0.9), 14.0 * m, 1.1], [Vector3(0, 17, 0) * m, Vector3(-0.8, 1.0, -0.2), 13.0 * m, 1.0]]
	var nr := 0
	while not werk.is_empty() and nr < 60:
		var t: Array = werk.pop_front()
		nr += 1
		var eind: Vector3 = t[0] + (t[1] as Vector3).normalized() * t[2]
		var van := v.size()
		Vorm.tak(v, t[0], eind, t[3], Palet.HOUT[4 if nr % 3 else 5])
		if p.get("sneeuw", false):
			var hoogst := {}
			for i in range(van, v.size()):
				var s := Vector2i(v[i]["x"], v[i]["z"])
				if not hoogst.has(s) or v[i]["y"] > v[hoogst[s]]["y"]: hoogst[s] = i
			for s in hoogst: v[hoogst[s]]["k"] = Palet.SNEEUW[1]
		if t[2] > 6.0 * m:
			for k in 2:
				var d: Vector3 = t[1] + Vector3(Ruis.punt(nr, k, zaad) - 0.5, 0.25 * Ruis.punt(nr, k + 5, zaad), Ruis.punt(nr, k + 9, zaad) - 0.5) * 1.9
				werk.append([(t[0] as Vector3).lerp(eind, 0.62 + 0.38 * k), d, t[2] * 0.62, 0.0 if t[2] < 12.0 * m else 0.6])
	return v

static func _bloemen(p: Dictionary, n: int, straal: float, maak: Callable) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var al: Array = []
	for i in n * 6:
		if al.size() >= n: break
		var q := Vector2(roundi((Ruis.punt(i, 1, zaad) - 0.5) * 2 * straal), roundi((Ruis.punt(i, 2, zaad) - 0.5) * 2 * straal))
		if al.any(func(w): return w.distance_to(q) < 3.0): continue
		al.append(q)
		maak.call(v, int(q.x), int(q.y), Ruis.heel(i, 3, zaad))
	return v

## Bosje tulpen in drie kleuren. n, zaad, kleur (een Color: alles een kleur).
static func tulpen(p := {}) -> Array:
	return _bloemen(p, p.get("n", 9), 6.0, func(v, x, z, r):
		var h: int = 5 + r % 3
		var k: Color = p.get("kleur", [Palet.ROOD[2], Palet.GEEL[2], Palet.ROZE[2]][r / 7 % 3])
		Vorm.bx(v, x, 0, z, 1, h, 1, Palet.GRAS[5])
		Vorm.bx(v, x + 1, 0, z, 1, 3, 1, Palet.GRAS[3])
		Vorm.bx(v, x, 0, z + 1, 1, 3, 1, Palet.GRAS[4])
		Vorm.bx(v, x, h, z, 2, 2, 2, k)
		Vorm.bx(v, x, h + 2, z, 1, 1, 1, k.lightened(0.2))
		Vorm.bx(v, x + 1, h + 2, z + 1, 1, 1, 1, k.lightened(0.2)))

static func klaprozen(p := {}) -> Array:
	return _bloemen(p, p.get("n", 8), 6.0, func(v, x, z, r):
		var h: int = 5 + r % 4
		Vorm.bx(v, x, 0, z, 1, h, 1, Palet.GRAS[4])
		Vorm.bx(v, x - 1, h, z - 1, 3, 1, 3, Palet.ROOD[2])
		Vorm.bx(v, x - 1, h + 1, z, 1, 1, 1, Palet.ROOD[1])
		Vorm.bx(v, x, h + 1, z, 1, 1, 1, Palet.STEEN[5]))

static func lavendel(p := {}) -> Array:
	return _bloemen(p, p.get("n", 16), 5.0, func(v, x, z, r):
		var h: int = 4 + r % 3
		Vorm.bx(v, x, 0, z, 1, h, 1, Palet.MOS[3])
		Vorm.bx(v, x, h, z, 1, 4, 1, Palet.LILA[3 if r % 2 else 2])
		Vorm.bx(v, x + 1, h + 1, z, 1, 1, 1, Palet.LILA[2])
		Vorm.bx(v, x, h + 2, z + 1, 1, 1, 1, Palet.LILA[3]))

## Zonnebloemen die naar rechts kijken. n, zaad.
static func zonnebloemen(p := {}) -> Array:
	return _bloemen(p, p.get("n", 4), 7.0, func(v, x, z, r):
		var h: int = 17 + r % 7
		Vorm.bx(v, x, 0, z, 1, h + 3, 1, Palet.GRAS[5])
		for k in 3:
			var s := 1 if k % 2 else -1
			Vorm.bx(v, x + (0 if k % 2 else 1), 4 + k * 4, z + (1 if s > 0 else -3), 2, 1, 3, Palet.LOOF[2 + k % 2])
		for yy in range(-4, 5):
			for zz in range(-4, 5):
				var d := Vector2(yy, zz).length()
				if d > 4.4 or (d > 3.4 and (yy + zz + 20) % 2): continue
				v.append({"x": x + 1, "y": h + 4 + yy, "z": z + zz, "k": Palet.AARDE[4] if d < 1.8 else (Palet.GEEL[3] if d < 2.6 else Palet.GEEL[2])})
				if d < 1.8: v.append({"x": x + 2, "y": h + 4 + yy, "z": z + zz, "k": Palet.AARDE[4 if (yy + zz) % 2 else 5]}))

## Drie paddenstoelen bij elkaar. kleur ("rood" "bruin" "blauw"), maat.
static func paddengroep(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var rij: Array = {"rood": Palet.ROOD, "bruin": Palet.AARDE, "blauw": Palet.BLAUW}[p.get("kleur", "rood")]
	for w in Natuur.paddenstoel({"maat": 0.85 * m, "kleur": p.get("kleur", "rood")}):
		w["x"] -= 1
		w["z"] -= 3
		v.append(w)
	for q in [[8, 2, 4, 3.8, 3], [-4, 7, 3, 3.0, 2]]:
		var h: int = q[2]
		Vorm.cil(v, q[0], 0, q[1], 1.2, h, Palet.PLEISTER[0])
		Vorm.ell(v, q[0], h - 0.4, q[1], q[3], q[3], q[3], rij[2], {"ymin": h})
		Vorm.bx(v, q[0] + 1, h + 2, q[1] + 1, 1 + int(h > 3), 1, 1, Palet.WITHOUT[0])
		Vorm.bx(v, q[0] - 1, h + q[4], q[1], 1, 1, 1, Palet.WITHOUT[0])
	return v

## Laag struikje met blauwe bessen. zaad, bes (Color).
static func bosbes(p := {}) -> Array:
	var v := Natuur.struik({"maat": 0.6, "zaad": p.get("zaad", 1)})
	for i in v.size():
		var q: Dictionary = v[i]
		if q["y"] > 1 and Ruis.heel(q["x"], q["y"] * 31 + q["z"], 5) % 9 == 0: Vorm.bx(v, q["x"] + 1, q["y"], q["z"], 1, 1, 1, p.get("bes", Palet.BLAUW[4]))
	return v
