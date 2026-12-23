# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de kas. `beeld` kiest het bewegingsplaatje. Stand A (sneeuw binnen) of B (`winter`: binnen groen) staat in Jaar.nu.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Penseel := preload("res://tas/penseel.gd")
const Glas := preload("res://plekken/kas/glas.gd")

const OOG := Color("#4A3F47")
const S: Array = Palet.SNEEUW
const WIT := Color("#FFFDF6")
const KNOL := [Color("#EDE1EA"), Color("#DCCBDC"), Color("#BFACC4")]
const HUIS := [Color("#F3A9BA"), Color("#E0879E"), Color("#C06A86")]
const SLAK := [Color("#FFE2A0"), Color("#FBC97F"), Color("#E3AA62")]
const VACHT := [Color("#F3CFA6"), Color("#E5B68A"), Color("#CB9A78")]
const OOR := [Color("#CC8A62"), Color("#B0704B"), Color("#8F583F")]
const LEVEND := ["sneeuw_buiten", "lampjes"]

static func a() -> bool: return Jaar.nu != "winter"

static func tabel() -> Dictionary:
	return {"bed": bed, "sla": sla, "tent": tent, "gieter": gieter, "ton": ton, "potten": potten, "tafel": tafel, "tuinbord": tuinbord, "tentbord": tentbord,
		"flap": flap, "ijsbloem": ijsbloem, "stroman": stroman, "draad": draad, "lampjes": lampjes, "sneeuw_buiten": sneeuw_buiten, "boom": boom, "molen": molen, "pluk": pluk}

## Een tekening zonder dat het jaargetijde er sneeuw op legt: dat doen we hier zelf.
static func _klaar(t: Penseel, dx: int, dy: int, rand := true) -> Art.Plaat:
	var j := Jaar.nu
	Jaar.nu = ""
	var img := t.klaar(rand)
	Jaar.nu = j
	return Art.Plaat.new(img, dx, dy)

## Sneeuw boven op wat er al staat: elke voxel zonder iets erboven krijgt er een laagje bij (waar de ruis het wil).
static func _besneeuw(v: Array, dik := 1, kans := 1.0, zaad := 3, vanaf := 0) -> void:
	var top := {}
	for q in v:
		var k := Vector2i(q["x"], q["z"])
		if not top.has(k) or top[k] < q["y"]: top[k] = q["y"]
	for k: Vector2i in top:
		if top[k] < vanaf or Ruis.vlek(k.x + 40, k.y + 40, 4.0, zaad) > kans: continue
		for i in dik: v.append({"x": k.x, "y": top[k] + 1 + i, "z": k.y, "k": S[0] if (k.x + k.y * 3) % 7 else S[1]})

# ------------------------------------------------------------------ het bed

## Ons bed, hoofd naar links achter. In B staan er alleen nog vier afdrukken van de poten.
static func bed(_p := {}):
	if not a():
		var img := Image.create_empty(84, 46, false, Image.FORMAT_RGBA8)
		for q in [[-13, -6], [12, -6], [-13, 6], [12, 6]]:
			var m := Vector2i(42 + (q[0] - q[1]) * 2 - 2, 22 + q[0] + q[1])
			for d in [[0, 0, 0], [1, 0, 0], [2, 0, 0], [3, 0, 0], [1, 1, 0], [2, 1, 0], [1, -1, 0], [2, -1, 0], [-1, 0, 1], [4, 0, 1], [0, 1, 1], [3, 1, 1], [1, 2, 1], [2, 2, 1], [-1, 1, 1], [4, 1, 1], [0, -1, 1], [3, -1, 1]]:
				if Rect2i(0, 0, 84, 46).has_point(m + Vector2i(d[0], d[1])): img.set_pixel(m.x + d[0], m.y + d[1], Color("#8A7468") if d[2] == 0 else Color("#C9B5A2"))
		return Art.Plaat.new(img, -42, -22)
	var v: Array = []
	var h: Array = Palet.HOUT
	for x in [-14, 13]:                                              # hoofdeind en voeteind, met een ronde bovenkant
		var top := 16 if x < 0 else 11
		for z in range(-7, 8):
			var y := top - int(pow(absf(z) / 7.0, 3.0) * 4.0)
			Vorm.bx(v, x, 2 if absi(z) < 6 else 0, z, 2, y - (2 if absi(z) < 6 else 0), 1, h[2] if y > 3 else h[3])
			Vorm.bx(v, x, y, z, 2, 1, 1, h[0])
		for z in [-4, 0, 4]: Vorm.verf(v, x, x + 1, 6, top - 3, z, z, h[3])
	Vorm.bx(v, -12, 2, -6, 25, 3, 13, h[4])
	Vorm.verf(v, -12, 13, 4, 4, 6, 6, h[1])
	Vorm.bx(v, -12, 5, -6, 25, 3, 13, Palet.WITHOUT[0])
	for x in range(-4, 13):                                           # de lappendeken
		for z in range(-7, 8):
			var kant := absi(z) == 7
			var c: Color = [Palet.BLAUW[2], Palet.BLAUW[1], Palet.MINT[2], Palet.GEEL[1], Palet.ROZE[2], WIT, Palet.ROOD[1]][Ruis.heel(floori((x + 4) / 3.0), floori((z + 7) / 3.0), 23) % 7]
			var bult := 1 if absi(z) < 5 and x < 11 else 0
			Vorm.bx(v, x, 3 if kant else 7, z, 1, 5 if kant else 2 + bult, 1, c)
	Vorm.bx(v, -6, 8, -6, 3, 2, 13, WIT)                               # het omgeslagen laken
	Vorm.ell(v, -9.5, 9.5, 0, 2.8, 2.2, 5.2, Palet.ROZE[0], {"e": 2.6})
	for q in v: if q["x"] in [13, 14] and q["y"] == 10 and q["z"] in [-3, -2, 2, 3]: q["k"] = S[0]
	for z in range(-6, 7):                                             # een randje sneeuw op het hoofd- en voeteind en een hoopje op de deken
		if Ruis.punt(z, 3, 8) < 0.75: Vorm.bx(v, 13, 12 - int(pow(absf(z) / 7.0, 3.0) * 4.0), z, 2, 1, 1, S[0])
		if Ruis.punt(z, 4, 8) < 0.75: Vorm.bx(v, -14, 17 - int(pow(absf(z) / 7.0, 3.0) * 4.0), z, 2, 1, 1, S[0])
	Vorm.ell(v, 9.5, 9.5, -3.5, 3.2, 1.5, 2.8, S[0], {"ymin": 9})
	Vorm.ell(v, 7.0, 9.5, 4.0, 2.2, 1.2, 2.2, S[0], {"ymin": 9})
	return v

# ------------------------------------------------------------------ de sla

const RIJ := [-6, 0, 6]

## De twee bedden sla, links en rechts van het pad. 0 stil (A: een hoedje sneeuw), 1 ze rillen (oogjes), 2 grote adem, 3 hatsjoe: de sneeuw
## vliegt eraf, 4 groen en blij. mutsen: elke krop een gebreide muts (0, 1: een muts wipt).
static func sla(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for kant in [-1, 1]:
		var mx: int = kant * 13
		var mz: int = -kant * 13
		for x in range(-10, 11):
			for z in range(-10, 11):
				if absi(x) == 10 or absi(z) == 10:
					Vorm.bx(v, mx + x, 0, mz + z, 1, 4, 1, Palet.HOUT[2 if (x + z) % 8 else 3])
					if a() and k < 3 and Ruis.vlek(x + 30 * kant, z, 3.0, 5) < 0.66: Vorm.bx(v, mx + x, 4, mz + z, 1, 1, 1, S[0])
				else:
					var wit := a() and Ruis.vlek(x + 50, z + kant * 20, 5.0, 7) < 0.62
					Vorm.bx(v, mx + x, 1, mz + z, 1, 1 + int(wit), 1, S[1] if wit else Palet.AARDE[3 if (x * 7 + z * 3) % 5 else 4])
		for i in 3:
			for j in 3: _krop(v, mx + RIJ[i], mz + RIJ[j], i * 3 + j + kant, k, p.get("mutsen", false))
	return v

static func _krop(v: Array, cx: int, cz: int, zaad: int, k: int, muts: bool) -> void:
	# een kraag van losse bladeren met daarin een bolle krop; tussen de kroppen zie je de aarde
	for q in [[2, 0], [-2, 0], [0, 2], [0, -2], [1, 1], [-1, 1], [1, -1], [-1, -1]]: Vorm.bx(v, cx + q[0], 2, cz + q[1], 1, 2 if q[0] * q[1] == 0 else 1, 1, Palet.LOOF[3])
	var op: int = 1 if k == 2 and not muts else 0
	var n := v.size()
	Vorm.ell(v, cx, 4.6, cz, 1.9, 2.9 + op, 1.9, Palet.LOOF[1], {"e": 2.6, "ymin": 3})
	for j in range(n, v.size()):
		var q: Dictionary = v[j]
		if q["y"] >= 7: q["k"] = Palet.WILG[0]
		elif (int(q["x"]) - cx - int(q["z"]) + cz + zaad + 20) % 3 == 0: q["k"] = Palet.LOOF[2]
	if k > 0 and not muts:                                             # een gezichtje op de kant rechts voor
		if k in [1, 2, 4]: for z: int in [cz - 1, cz + 1]: Vorm.oog(v, 5, z, 1, OOG, n)
		if k == 3: Vorm.oog(v, 4, cz, 2, Color("#5E3F48"), n)
		if k in [2, 4]: Vorm.oog(v, 4, cz, 1, Palet.ROOD[2], n)
	if muts:
		var c: Array = [Palet.ROOD, Palet.BLAUW, Palet.GEEL, Palet.ROZE, Palet.LILA, Palet.MINT][(zaad * 5 + 7) % 6]
		var y := 6 + int(k == 1 and zaad % 3 == 0)
		for r in [[0, 2.4, 0], [1, 2.4, 2], [2, 1.5, 1], [3, 1.1, 2]]:
			for x in range(-2, 3):
				for z in range(-2, 3):
					if Vector2(x, z).length() <= r[1]: Vorm.bx(v, cx + x, y + r[0], cz + z, 1, 1, 1, c[r[2]])
		for q in [[0, 0, 4], [0, 0, 5], [1, 0, 4], [0, 1, 4]]: Vorm.bx(v, cx + q[0], y + q[2], cz + q[1], 1, 1, 1, WIT)
	elif a() and k < 3:                                                # een hoedje sneeuw
		for x in range(-2, 3):
			for z in range(-2, 3):
				var d := Vector2(x, z).length()
				if d <= 1.5: Vorm.bx(v, cx + x, 7 + op, cz + z, 1, 2 if d < 1.1 else 1, 1, S[0])
				elif d <= 2.0 and x + z != 0: Vorm.bx(v, cx + x, 6 + op, cz + z, 1, 1, 1, S[0])
	elif k == 3 and a():                                               # de sneeuw vliegt eraf
		for i in 3: Vorm.bx(v, cx + Ruis.heel(i, zaad, 5) % 7 - 3, 11 + Ruis.heel(i, zaad, 7) % 8, cz + Ruis.heel(i, zaad, 6) % 7 - 3, 1, 1, 1, S[0])

# ------------------------------------------------------------------ het slaaptentje van Knol

## Groen met wit, de ingang naar links voor. stand: "dicht" (snurkt: twee oren steken eruit; beeld 0, 1), "open" (beeld 0 stil, 1 de rits gaat
## een stukje, 2 een slak met een slaapmuts kijkt eruit, 3 hij legt een voelspriet voor zijn mond).
static func tent(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var dicht: bool = p.get("stand", "open") == "dicht"
	var v: Array = []
	var w: Array = Palet.MINT
	var g := [Color("#A5D793"), Color("#8AC688"), Color("#6FAE7C"), Color("#578E6B")]
	var lang := 11
	for y in 20:
		var half := roundi((19 - y) * 0.60) + 1
		for z in range(-lang, lang + 1):
			var streep := posmod(z + 13, 9) < 5
			for x in [-half - 1, half]:
				var c: Color = g[1] if streep else Palet.WITHOUT[0]
				if y < 2: c = g[2] if streep else Palet.WITHOUT[1]
				Vorm.bx(v, x, y, z, 2, 1, 1, c)
		if y == 19: Vorm.bx(v, -1, 19, -lang, 3, 1, lang * 2 + 1, g[0])
		# de voorkant: twee flappen, met een gat ertussen als hij open is
		var gat := int((17 - y) * 0.44) + (1 if y < 17 else 0) - int(k == 1)
		for x in range(-half + 1, half):
			var naad := x == 0
			if not dicht and absi(x) < gat: Vorm.bx(v, x, y, lang - 6, 1, 1, 1, Color("#5F7463") if y > 2 else Palet.GEEL[1])
			else: Vorm.bx(v, x, y, lang, 1, 1, 1, g[3] if naad else (g[1] if dicht else g[0]))
			if not dicht and absi(x) in [gat, gat + 1] and y < 16 and gat > 0: Vorm.bx(v, x, y, lang + 1, 1, 1, 1, Palet.WITHOUT[1])
	for z in [-lang - 1, lang + 1]:                                    # de stokken
		Vorm.bx(v, 0, 18, z, 1, 4, 1, Palet.HOUT[3])
	Vorm.bx(v, 0, 22, lang + 1, 1, 1, 1, Palet.GEEL[2])
	if a():                                                            # sneeuw op de nok
		for z in range(-lang, lang + 1):
			var d := int(Ruis.vlek(z + 40, 2, 5.0, 9) * 4.0)
			for y in range(20 - d, 21):
				var half := roundi((19 - y) * 0.60) + 1
				for x in range(-half - 2 if y < 20 else -1, half + 3 if y < 20 else 2):
					if y == 20 or x in [-half - 2, half + 2]: Vorm.bx(v, x, y, z, 1, 1, 1, S[0])
	if dicht:                                                          # twee lange oren, die op de maat van het snurken bewegen
		for s: int in [-1, 1]:
			for i in 17:
				var x: int = s * 3 + s * [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2][i] + (int(i > 6) + int(i > 11) if k == 1 else 0)
				var br := 1 if i in [16] else 3
				Vorm.bx(v, x - 1 + int(i == 16), 11 + i, lang + 2, br, 1, 2, KNOL[0])
				if i in range(3, 15): Vorm.bx(v, x, 11 + i, lang + 4, 1, 1, 1, HUIS[0])
		Vorm.ell(v, 0, 10.0, lang + 2.0, 5.4, 3.0, 2.0, KNOL[0], {"e": 2.4})
	elif k >= 2:
		_slak(v, 1, 0, lang + 3, true, k == 3)
	return v

## Een slakje dat naar links voor (+z) kijkt. muts: met een slaapmuts.
static func _slak(v: Array, x: int, y: int, z: int, muts: bool, wijst := false) -> void:
	Vorm.ell(v, x, y + 1.2, z + 1, 2.2, 1.6, 5.0, SLAK[1], {"ymin": y})
	Vorm.ell(v, x, y + 4.6, z - 1.5, 2.4, 3.6, 3.6, HUIS[1])
	for q in v:
		if q["k"] == HUIS[1]:
			var d := Vector2(q["z"] - z + 1.5, q["y"] - y - 4.6).length()
			if int(d * 1.1 + 0.4) % 2 == 0: q["k"] = HUIS[0]
	Vorm.ell(v, x, y + 4.0, z + 5.0, 1.9, 2.7, 1.9, SLAK[0])
	for s: int in [-1, 1]:
		Vorm.bx(v, x + s, y + 6, z + 6, 1, 2 + int(wijst and s == 1), 1, SLAK[1])
		Vorm.bx(v, x + s, y + 5, z + 7, 1, 1, 1, OOG)
	if muts:
		Vorm.bx(v, x - 2, y + 7, z + 3, 5, 1, 4, WIT)
		Vorm.bx(v, x - 1, y + 8, z + 3, 3, 2, 3, Palet.BLAUW[2])
		Vorm.bx(v, x, y + 10, z + 3, 2, 1, 2, Palet.BLAUW[1])
		Vorm.bx(v, x + 2, y + 9, z + 3, 2, 2, 2, Palet.BLAUW[2])
		Vorm.bx(v, x + 4, y + 7, z + 3, 2, 2, 2, WIT)

# ------------------------------------------------------------------ gieter, ton, potten

## Een gele gieter aan een haak. 0 stil (A: een lange pegel aan de tuit), 1 en 2 hij zwaait, 3 de pegel valt, 4 zonder pegel.
static func gieter(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(40, 50)
	var g: Array = Palet.GEEL
	t.st([[19, 1], [19, 6], [22, 8]], 1.6, Palet.HOUT[5], {"lijn": false})
	t.schuif = Vector2([0, -1, 1, 0, 0][k], 0)
	t.ring(20, 15, 8, 8, 2.4, g, {"van": 180, "tot": 360, "toon": 3})
	t.st([[12, 26], [5, 18], [4, 16]], 3.4, g, {"toon": 3})
	t.ov(4, 15, 3.2, 4.2, g, {"hoek": -30, "toon": 2})
	t.ov(27, 23, 6.5, 6.5, g, {"toon": 3})
	t.ov(27, 23, 3.6, 3.6, Color("#C8D8E2"), {"glad": true, "lijn": false})
	t.bk(12, 15, 27, 31, g, {"rond": 3})
	t.bk(12, 15, 27, 18, g, {"rond": 1, "toon": 1})
	t.ov(19, 24, 2.4, 2.4, Palet.ROOD, {"toon": 1, "lijn": false})
	if a():
		t.ov(20, 14.5, 7.5, 2.6, S, {"toon": 1, "lijn": false})
		t.ov(3.5, 11.5, 3.4, 1.7, S, {"toon": 1, "lijn": false})
		var val: float = [0, 0, 0, 12, 99][k]
		if val < 50: t.vh([[1, 19 + val], [7, 19 + val], [4, 33 + val]], [Color("#FFFFFF"), Color("#D9F0FA"), Color("#A9D4EC")], {"toon": 1})
	return _klaar(t, -19, -1)

## De regenton. In A ligt er ijs op met een dot sneeuw. 0 stil, 1 klop (het ijs wipt), 2 er kijkt een vis door het ijs (B: boven water), 3 hij slaapt weer.
static func ton(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var h: Array = Palet.HOUT
	for y in 17:
		var r := 5.6 + sin(PI * y / 16.0) * 1.5
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r + 0.1 or (d < r - 1.7 and y != 15): continue
				var c: Color = h[3 if (x - z + 40) % 4 else 4]
				if d < r - 1.7: c = Palet.WATER[2 if (x + z) % 5 else 1]
				elif y in [4, 12]: c = Palet.STEEN[3]
				elif y == 16: c = h[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.bx(v, 1, 6, 6, 1, 2, 3, Palet.GEEL[3])
	Vorm.bx(v, 0, 8, 7, 3, 1, 1, Palet.GEEL[2])
	var vis := [Palet.HERFST[1], Palet.HERFST[2]] if a() else [Palet.ROOD[0], Palet.ROOD[2]]
	if a():
		var y := 17 + int(k == 1)
		for x in range(-7, 8):
			for z in range(-7, 8):
				var d := Vector2(x, z).length()
				if d > 6.3: continue
				var c: Color = [Color("#E4F5FB"), Color("#C9E8F4"), Color("#B2DAEC")][Ruis.heel((x + z + 30) / 3, 1, 4) % 3]
				if d > 5.4: c = Color("#F6FCFE")
				if k >= 2 and absf(x - 0.5) < 3.2 and absf(z) < 1.9: c = vis[int(absf(z) > 1.0)]
				if k >= 2 and x in [-4, -5] and absi(z) <= x + 6 + 1: c = vis[1]
				if k == 2 and x == 2 and z == 1: c = OOG
				if k == 3 and x in [1, 2, 3] and z == 1: c = Palet.HERFST[4]
				Vorm.bx(v, x, y, z, 1, 1, 1, c)
		Vorm.ell(v, -3.5, y + 1, -3.0, 2.6, 1.7, 2.6, S[0], {"ymin": y + 1})
		if k < 2: Vorm.ell(v, 3.2, y + 1, 2.2, 1.6, 1.0, 1.5, S[0], {"ymin": y + 1})
		for q in [[1, 7], [4, 6], [-3, 7]]: Vorm.bx(v, q[0], 14, q[1], 1, 3, 1, Color("#D9F0FA"))
	elif k >= 2:
		Vorm.ell(v, 0.5, 16.0, 0, 3.4, 2.6 + int(k == 2), 2.2, vis[0], {"ymin": 15})
		Vorm.bx(v, 3, 17, 1, 1, 1, 1, OOG)
		Vorm.bx(v, 3, 17, -2, 1, 1, 1, OOG)
		Vorm.bx(v, -3, 16, -1, 2, 4, 2, vis[1])
	return v

## Een lage oppottafel met een plank, zakjes zaad en een schepje.
static func tafel(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for x in [-9, 8]: for z in [-6, 5]: Vorm.bx(v, x, 0, z, 2, 9, 2, h[4])
	Vorm.bx(v, -9, 3, -5, 19, 1, 11, h[3])
	for x in range(-10, 11): Vorm.bx(v, x, 9, -7, 1, 2, 14, h[1 if x % 5 else 2])
	Vorm.bx(v, -8, 4, 1, 5, 4, 4, Palet.ROZE[4])
	Vorm.bx(v, -1, 4, 1, 4, 3, 4, Palet.DAKPAN[2])
	for q in [[4, 3, Palet.ROOD[1]], [7, 2, Palet.BLAUW[1]]]:            # zakjes zaad, met een plaatje erop
		Vorm.bx(v, q[0], 11, q[1], 2, 5, 1, WIT)
		Vorm.verf(v, q[0], q[0] + 1, 12, 13, q[1], q[1], q[2])
		Vorm.verf(v, q[0], q[0] + 1, 15, 15, q[1], q[1], Palet.LOOF[2])
	Vorm.bx(v, -9, 11, 4, 5, 1, 1, h[4])
	Vorm.bx(v, -4, 11, 3, 4, 1, 3, Palet.STEEN[2])
	if a(): for x in range(-10, 11): for z in range(-7, 7): if Ruis.vlek(x + 30, z + 30, 5.0, 12) < 0.40 and not (x > 3 and z > 0): Vorm.bx(v, x, 11, z, 1, 1, 1, S[0])
	return v

const POT := [4.7, 4.0, 3.4, 2.8]

## De toren bloempotten, op elkaar gezet. 0 stil (A: elk een mutsje sneeuw), 1 en 2 hij wiebelt, 3 de onderste gaat omhoog en er kijkt een slak uit.
static func potten(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var kl := [Palet.DAKPAN[2], Palet.HERFST[2], Palet.DAKPAN[1], Palet.ROZE[2]]
	for i in POT.size():
		var r: float = POT[i]
		var y := i * 7 + (5 if k == 3 else 0)
		var s: int = [0, -1, 1, 0][k] * i
		var cx := s * 0.7
		var c: Color = kl[i]
		Vorm.cil(v, cx, y, -cx, r - 1.7, 5, c, r - 0.3)
		Vorm.cil(v, cx, y + 5, -cx, r + 0.8, 2, c.lightened(0.14))
		var n := v.size()
		Vorm.cil(v, cx, y + 6, -cx, r - 0.6, 1, Palet.AARDE[4])
		if i == POT.size() - 1 and not a(): Vorm.ell(v, cx, y + 8.0, -cx, 1.6, 2.4, 1.6, Palet.LOOF[2], {"ymin": y + 7})
		if a():
			for x in range(-7, 8):
				for z in range(-7, 8):
					if Vector2(x, z).length() <= r + 0.8 and Ruis.vlek(x + i * 9 + 30, z + 30, 3.0, 3) < 0.66: Vorm.bx(v, roundi(cx) + x, y + 7, roundi(-cx) + z, 1, 1, 1, S[0])
			if i == POT.size() - 1: Vorm.ell(v, cx, y + 7.5, -cx, 2.6, 2.4, 2.6, S[0], {"ymin": y + 7})
	if k == 3: _slak(v, 0, 0, -1, false)
	return v

# ------------------------------------------------------------------ bordjes

## Het bordje van Knol in de aarde: een plankje met een krop sla erop getekend.
static func tuinbord(_p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 34)
	t.bk(15, 16, 19, 32, Palet.HOUT, {"toon": 4})
	t.bk(2, 4, 32, 21, Palet.HOUT, {"rond": 3, "toon": 1})
	t.ov(9, 12, 5, 4.6, Palet.LOOF, {"toon": 2})
	t.ov(9, 12, 2.4, 2.4, Palet.WILG, {"toon": 0, "lijn": false})
	for q in [[17, 9, 28], [17, 12, 26], [17, 15, 28]]: t.st([[q[0], q[1]], [q[2], q[1]]], 1.2, Palet.HOUT[5], {"lijn": false})
	if a():
		t.ov(12, 3.6, 9, 2.4, S, {"toon": 0, "lijn": false})
		t.ov(24, 4.2, 6, 1.8, S, {"toon": 1, "lijn": false})
		t.ov(17, 32, 7, 2.2, S, {"toon": 1, "lijn": false})
	return _klaar(t, -17, -32)

## Het kaartje aan de tentstok, aan een touwtje.
static func tentbord(_p := {}) -> Art.Plaat:
	return Teken.vel([
		"......A......",
		".....A.A.....",
		"....A...A....",
		"..kkkkkkkkk..",
		".kllllllllWk.",
		".klVVVlllllk.",
		".kllVllkkklk.",
		".klVVVlllllk.",
		".klllllllllk.",
		".klkkkkkkllk.",
		".klllllllllk.",
		".klkkkkllllk.",
		".kllllllllWk.",
		"..kkkkkkkkk.."], {"l": Color("#FFF9E8"), "k": Color("#8A6A5C")}, -6, 0)

# ------------------------------------------------------------------ achter het glas

## Schuine glans over wat achter het glas staat.
static func _ruit(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5: continue
			var s := posmod(x * 2 + y, 64)
			if s < 9 or s in [13, 14, 15]: c = c.lerp(Color.WHITE, 0.34)
			else: c = c.lerp(Color("#DCEFF4"), 0.10)
			img.set_pixel(x, y, c)

## Alles onder de stenen voet weg: (px, py) is het voetpunt van de plaat in beeld.
static func _knip(q: Art.Plaat, px: int, py: int) -> void:
	for x in q.img.get_width():
		var rand := int(Glas.vloer_y(px + q.dx + x)) - 10
		for y in q.img.get_height(): if py + q.dy + y > rand: q.img.set_pixel(x, y, Color(0, 0, 0, 0))

## Flap, buiten, met zijn neus plat tegen de ruit. 0 kijkt, 1 knippert en zijn adem slaat op het glas.
static func flap(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(42, 50)
	var bl: Array = Palet.BLAUW
	t.ov(21, 49, 14, 10, bl, {"toon": 4})
	t.st([[11, 41], [28, 50]], 3, OOR, {"toon": 1})
	t.ov(5.5, 21, 4.6, 9.5, OOR, {"hoek": 14, "toon": 1})
	t.ov(36.5, 21, 4.6, 9.5, OOR, {"hoek": -14, "toon": 1})
	t.ov(21, 27, 14.5, 14, VACHT, {"toon": 1})
	t.ov(29, 23, 6.5, 8, OOR, {"toon": 0, "op": true})
	t.vh([[7, 17], [9, 7], [15, 3], [28, 3], [34, 8], [35, 17], [21, 20]], bl, {"toon": 4})
	t.bk(8, 14, 34, 18, bl, {"rond": 2, "toon": 5})
	t.bk(17, 6, 25, 12, Color("#FFFDF6"), {"lijn": true, "glad": true})
	t.st([[18, 7], [21, 9.4], [24, 7]], 1.0, Palet.ROOD[2], {"lijn": false})
	if k == 0:
		for x in [14, 28]:
			t.ov(x, 24, 2.6, 3.3, OOG, {"lijn": false, "glad": true})
			t.bk(x - 1, 21.5, x + 1, 23.5, WIT, {"lijn": false, "glad": true})
	else: for x in [14, 28]: t.st([[x - 2.6, 25], [x, 26], [x + 2.6, 25]], 1.4, OOG, {"lijn": false})
	t.ov(21, 34, 9.5, 6.5 + k * 0.5, [WIT, Color("#F7E8D8"), Color("#E6D2C4")], {"toon": 1})
	t.ov(21, 31, 5.6, 3.4, [Color("#A07A70"), Color("#7E5C56"), Color("#64474A")], {"toon": 1})        # plat en breed
	t.ov(21, 31, 3.0, 1.5, Color("#C49A90"), {"lijn": false, "glad": true})
	t.ov(21, 38.5, 3.4, 2.2, Palet.ROZE, {"toon": 2})
	for x in [8.5, 33.5]: t.ov(x, 31, 2.2, 1.5, Palet.ROZE[2], {"lijn": false, "glad": true, "op": true})
	var q := _klaar(t, -21, -49)
	var img := q.img
	if k == 1:                                                         # een wasem om zijn snuit
		for y in 50: for x in 42:
			var d := Vector2((x - 21) / 17.0, (y - 34) / 11.0).length()
			if d < 1.0 and d > 0.66 and (x + y) % 2 == 0: img.set_pixel(x, y, Color("#F4FBFD"))
	_ruit(img)
	_knip(q, 197, 160)
	return q

## Een bloem van ijs op de ruit. 0, 1 ze glinstert, 2 het kind ademt erop, 3 er smelt een hart in.
static func ijsbloem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(38, 38, false, Image.FORMAT_RGBA8)
	var m := Vector2(18.5, 18.5)
	for y in 38:
		for x in 38:
			var d := Vector2(x, y) - m
			var r := d.length()
			var h := fposmod(d.angle() + PI / 2.0, TAU / 6.0) - TAU / 12.0
			var af := absf(r * sin(h + TAU / 12.0 if h < 0 else h - TAU / 12.0))
			var c = null
			if r < 17.5:
				var blad := absf(sin((d.angle() + PI / 2.0) * 3.0))           # zes blaadjes
				var rand := 6.0 + 10.0 * (1.0 - blad)
				if r < rand + 1.0: c = Color("#9CCBE4")
				if r < rand: c = Color("#E9F7FC") if int(r) % 4 != 3 else Color("#C4E4F2")
				if af < 0.8 and r < 17.0: c = Color("#FFFFFF")
				for s in [6.0, 10.0, 13.5]:                                    # veertjes langs elke straal
					if af > 0.5 and af < 4.6 - s * 0.16 and absf(r - s - af * 0.7) < 0.75: c = Color("#FFFFFF")
				if r < 3.2: c = Color("#FFFFFF") if r < 2.0 else Color("#9CCBE4")
			if k == 1 and c != null and posmod(x + y, 13) < 2: c = Color("#FFFFFF")
			if k >= 2 and r < 12.5 and (k == 3 or (x + y) % 2 == 0): c = Color("#F6FBFC") if (x + y) % 2 == 0 or k == 3 else c
			if k == 3:
				var q := Vector2(d.x / 8.6, -(d.y - 1.0) / 8.6)
				var hart := pow(q.x * q.x + q.y * q.y - 0.62, 3) - q.x * q.x * q.y * q.y * q.y * 1.4
				if hart <= 0.0: c = Palet.ROZE[2]
				if hart <= -0.12: c = Palet.ROZE[1]
			if c != null: img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -19, -19)

## De stroman, buiten met zijn handen tegen het glas. 0, 1 hij kijkt (in B een hoed van sneeuw), 2 hij praat, 3 en 4 hij klopt om binnen te mogen.
static func stroman(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(40, 62)
	var st: Array = Palet.GEEL
	t.bk(18, 52, 22, 62, Palet.HOUT, {"toon": 4})
	var hy: float = [0, 0, 0, -3, 2][k]
	for s: int in [-1, 1]:                                                  # armen omhoog, handen van stro plat op het glas
		var hx: float = 20 + s * 15.0
		var y: float = 30 + (hy if s == 1 else -hy)
		t.st([[20 + s * 7, 41], [hx, y + 6]], 6, Palet.BLAUW, {"toon": 2})
		for i in 4: t.st([[hx, y + 3], [hx + (i - 1.5) * 2.0, y - 4 + absf(i - 1.5)]], 1.7, st, {"toon": 1 + i % 2, "lijn": i == 0})
		t.ov(hx, y + 2, 3.0, 2.6, st, {"toon": 2, "lijn": false})
	t.vh([[12, 37], [28, 37], [32, 55], [8, 55]], Palet.BLAUW, {"toon": 2})
	for i in 7: t.st([[10 + i * 3.3, 54], [9 + i * 3.6, 58]], 1.5, st, {"toon": 1 + i % 2, "lijn": false})
	t.bk(24, 46, 29, 51, Palet.GEEL, {"toon": 2, "lijn": false})
	t.bk(12, 41, 15, 45, Palet.ROZE, {"toon": 2, "lijn": false})
	t.ov(20, 25, 9.8, 10.2, Palet.ZAND, {"toon": 1})
	t.bk(12, 34, 28, 38, Palet.ROOD, {"rond": 1.5, "toon": 1})
	t.bk(22, 37, 26, 45, Palet.ROOD, {"toon": 1})
	for x in [16, 24]: t.bk(x - 1, 23, x + 1, 26.5, OOG, {"lijn": false, "glad": true})
	for x in [13.5, 26.5]: t.ov(x, 28.5, 1.8, 1.2, Palet.ROZE[1], {"lijn": false, "glad": true})
	if k in [2, 3]: t.ov(20, 30.5, 2.4, 1.9, Color("#7A4A4E"), {"lijn": false, "glad": true})
	else: t.st([[16.5, 29.5], [18.5, 31], [21.5, 31], [23.5, 29.5]], 1.2, Palet.HOUT[5], {"lijn": false})
	t.ov(20, 17, 14.5, 4.2, st, {"toon": 2})
	t.bk(12, 7, 28, 17, st, {"rond": 5, "toon": 1})
	t.bk(12, 13, 28, 16, Palet.ROZE, {"toon": 2, "lijn": false})
	t.bk(18, 11, 21, 17, Palet.LOOF, {"toon": 3, "lijn": false})
	if not a():
		t.ov(20, 8, 9.6, 5.2, S, {"toon": 1})
		t.ov(9, 15, 4.5, 2.2, S, {"toon": 1, "lijn": false})
		t.ov(31, 15, 4.5, 2.2, S, {"toon": 1, "lijn": false})
		t.ov(11, 38, 4, 2, S, {"toon": 1, "lijn": false})
		t.ov(29, 38, 4, 2, S, {"toon": 1, "lijn": false})
	var q := _klaar(t, -20, -61)
	if k == 1: for s in [14, 26]: for d in [[0, 0], [1, 0], [0, 1], [1, 1]]: q.img.set_pixel(s + d[0], 23 + d[1], WIT)
	_ruit(q.img)
	_knip(q, 114, 148)
	return q

# ------------------------------------------------------------------ de rode draad en de lampjes

const DRAAD := Vector2i(264, 152)

## De rode draad: door het open ruitje rechts achter naar binnen, over de sla, en bij de deur links naar buiten. 0 stil, 1 en 2 er trekt iemand aan.
static func draad(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(DRAAD.x, DRAAD.y, false, Image.FORMAT_RGBA8)
	var pt := [Vector2(268, 2), Vector2(232, 24), Vector2(221, 56), Vector2(194, 87), Vector2(150, 95), Vector2(118, 83), Vector2(88, 87), Vector2(62, 101), Vector2(40, 103), Vector2(18, 115), Vector2(-4, 128)]
	if k > 0: for i in range(1, pt.size() - 1): pt[i].y += [-5, 5][k - 1] * (1 if i % 2 else -1) * (0.0 if i == 1 else 0.5 if i in [2, 9] else 1.0)
	var c := Curve2D.new()
	for i in pt.size():
		var r: Vector2 = (pt[mini(i + 1, pt.size() - 1)] - pt[maxi(i - 1, 0)]) / 6.0
		c.add_point(pt[i], -r, r)
	var punten := Array(c.tessellate(5, 2.0))
	Glas.lijn(punten, 3.4, func(x: int, y: int, _d: float) -> void: _zet(img, x, y, Palet.ROOD[4]))
	Glas.lijn(punten, 2.0, func(x: int, y: int, _d: float) -> void: _zet(img, x, y, Palet.ROOD[3] if (x + y) % 5 == 0 else Palet.ROOD[2]))
	Glas.lijn(punten.map(func(q): return q + Vector2(0, -0.8)), 1.1, func(x: int, y: int, _d: float) -> void: if (x + y) % 5 > 1: _zet(img, x, y, Palet.ROOD[1]))
	return Art.Plaat.new(img, -131, -121)

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

const SNOER := Vector2i(270, 140)

static func snoer_punten() -> Array:
	var uit := []
	for i in Glas.HOEKEN.size() - 1:
		var q: Vector2 = Glas.wand(Glas.HOEKEN[i], Glas.H)
		var r: Vector2 = Glas.wand(Glas.HOEKEN[i + 1], Glas.H)
		for j in 12:
			var f := j / 12.0
			uit.append(q.lerp(r, f) + Vector2(0, sin(f * PI) * 9.0))
	uit.append(Glas.wand(180, Glas.H))
	return uit

## Het snoer lampjes langs de rand van het dak. aan: ze branden.
static func lampjes(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var img := Image.create_empty(SNOER.x, SNOER.y, false, Image.FORMAT_RGBA8)
	var o := Vector2(0, 70)
	var pt := snoer_punten().map(func(q): return q - o)
	Glas.lijn(pt, 1.2, func(x: int, y: int, _d: float) -> void: _zet(img, x, y, Color("#5F6F70")))
	for i in range(3, pt.size(), 6):
		var q := Vector2i(pt[i].round())
		var c: Color = [Palet.ROZE[2], Palet.GEEL[2], Palet.BLAUW[2], Palet.MINT[2]][(i / 6) % 4]
		_zet(img, q.x, q.y + 1, Color("#5F6F70"))
		_zet(img, q.x + 1, q.y + 1, Color("#5F6F70"))
		for d in [[0, 2], [1, 2], [-1, 3], [0, 3], [1, 3], [2, 3], [-1, 4], [0, 4], [1, 4], [2, 4], [0, 5], [1, 5]]:
			var k: Color = c if d[0] in [0, 1] else c.darkened(0.15)
			if aan: k = Palet.LICHT if d[0] in [0, 1] else Palet.LICHT_D
			elif d == [1, 3]: k = WIT
			_zet(img, q.x + d[0], q.y + d[1], k)
		if aan: for d in [[-3, 3], [4, 3], [0, 7], [1, 7]]: _zet(img, q.x + d[0], q.y + d[1], Palet.LICHT_D)
	return Art.Plaat.new(img, -135, 0)

const VAL := 36      ## na zoveel px komt de volgende vlok in dezelfde baan

## Stand B: de sneeuw die buiten valt, door het glas en naast de bol. 6 beeldjes. In A leeg.
static func sneeuw_buiten(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(270, 216, false, Image.FORMAT_RGBA8)
	if a(): return Art.Plaat.new(img, -135, -160)
	for i in 62:
		var x0 := Ruis.heel(i, 1, 77) % 270
		var y0 := Ruis.heel(i, 2, 77) % VAL
		var groot := i % 3 == 0
		for j in 7:
			var y := j * VAL + y0 + k * 6 - VAL
			if Ruis.punt(i, j, 5) < 0.30: pass
			var x := x0 + roundi(sin((y / float(VAL)) * TAU + i) * 2.0)
			for d in ([[0, 0], [1, 0], [0, 1], [1, 1]] if groot else [[0, 0]]):
				var q := Vector2i(x + d[0], y + d[1])
				if q.y >= 206 or q.y >= Glas.vloer_y(q.x) - 9: continue
				_zet(img, q.x, q.y, S[0])
	return Art.Plaat.new(img, -135, -160)

# ------------------------------------------------------------------ buiten, ver weg

## De boom buiten. In A herfstblad in de kleuren die het kind kiest (de rijen van Jaar), in B kaal met sneeuw op de takken.
static func boom(_p := {}) -> Array:
	var v: Array = []
	for y in 24: Vorm.cil(v, 0, y, 0, 2.6 - y * 0.05, 1, Palet.HOUT[5 if y % 5 else 4])
	for q in [[9, 32, -2], [-9, 33, 2], [2, 38, 8], [1, 40, -7], [6, 41, 3], [-5, 42, -3]]:
		Vorm.tak(v, Vector3(0, 18, 0), Vector3(q[0], q[1], q[2]), 0.9, Palet.HOUT[5])
		for s: int in [-1, 1]: Vorm.tak(v, Vector3(q[0] * 0.6, 18 + (q[1] - 18) * 0.6, q[2] * 0.6), Vector3(q[0] * 0.9 + s * 4, q[1] + 1, q[2] * 0.9 - s * 4), 0.0, Palet.HOUT[5])
	if a():
		var bol := [[-6, 30, 3, 8.5, 7.0], [7, 31, -4, 8.5, 7.0], [2, 32, 7, 8.0, 6.5], [0, 39, -1, 9.0, 8.0], [-3, 35, -7, 7.0, 6.0]]
		for i in bol.size(): Vorm.loof(v, bol[i][0], bol[i][1], bol[i][2], bol[i][3], bol[i][4], bol[i][3], [Jaar.GOUD, Jaar.ORANJE, Jaar.GOUD][i % 3], {"zaad": 5 + i, "dun": 0.25})
	else: _besneeuw(v, 2, 0.86, 4, 16)
	return v

## De molen, heel klein op de heuvel.
static func molen(_p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 36)
	t.vh([[13, 34], [21, 34], [19.5, 15], [14.5, 15]], Palet.WITHOUT, {"toon": 2})
	t.ov(17, 14.5, 3.8, 3.6, Palet.DAKPAN, {"toon": 2})
	t.bk(15.5, 29, 18.5, 34, Palet.MINT, {"toon": 4, "lijn": false})
	for i in 4:
		var h := 0.5 + i * PI / 2.0
		var e := Vector2(17, 15) + Vector2(cos(h), sin(h)) * 13.0
		var n := Vector2(-sin(h), cos(h)) * 1.6
		t.st([[17, 15], [e.x, e.y]], 1.2, Palet.HOUT[4], {"lijn": false})
		t.st([[17 + cos(h) * 4 + n.x, 15 + sin(h) * 4 + n.y], [e.x + n.x, e.y + n.y]], 2.0, Palet.WITHOUT, {"toon": 1, "lijn": false})
	if not a(): t.ov(17, 11.4, 3.4, 1.8, S, {"toon": 0, "lijn": false})
	return _klaar(t, -17, -34, false)

## Een pluk dor gras vooraan, buiten de kas; in B met sneeuw.
static func pluk(p := {}) -> Art.Plaat:
	var img := Image.create_empty(56, 40, false, Image.FORMAT_RGBA8)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = Jaar.STRO if not a() else Jaar.RIET_H
	for i in 22:
		var x0 := 8.0 + Ruis.punt(i, 1, zaad) * 40.0
		var h := 14.0 + Ruis.punt(i, 2, zaad) * 20.0
		var buig := (Ruis.punt(i, 3, zaad) - 0.5) * 18.0
		for y in int(h):
			var f := y / h
			var x := int(x0 + buig * f * f)
			_zet(img, x, 39 - y, rij[clampi(int(5.0 - f * 4.0), 0, 6)])
			if f < 0.6: _zet(img, x + 1, 39 - y, rij[clampi(int(6.0 - f * 4.0), 0, 6)])
			if not a() and f > 0.86: _zet(img, x, 38 - y, S[0])
	return Art.Plaat.new(img, -28, -39)
