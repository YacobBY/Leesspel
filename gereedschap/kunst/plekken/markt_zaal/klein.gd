# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Kleine uitgaven van twee dingen die op de markt groot zijn: de haan (hier met zijn kop onder zijn vleugel) en jouw dier van sneeuw uit aflevering 3 (dezelfde
## lijven, koppen, hoeden en buiken, op vier vijfde van de maat, zodat de rij bedden erachter te zien blijft).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Oud := preload("res://plekken/markt_kamer/oud.gd")
const S: Array = Palet.SNEEUW
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const OOG := Color("#4A3F47")
const F := 0.76
const HALS := 20

## Een model van voxels kleiner, om het voetpunt heen.
static func klein(v: Array, f := F) -> Array:
	var oud := {}
	var laag := Vector3i(99, 99, 99)
	var hoog := Vector3i(-99, -99, -99)
	for q in v:
		var w := Vector3i(roundi(q["x"]), roundi(q["y"]), roundi(q["z"]))
		oud[w] = q["k"]
		laag = Vector3i(mini(laag.x, w.x), mini(laag.y, w.y), mini(laag.z, w.z))
		hoog = Vector3i(maxi(hoog.x, w.x), maxi(hoog.y, w.y), maxi(hoog.z, w.z))
	var uit: Array = []
	for x in range(floori(laag.x * f) - 1, ceili(hoog.x * f) + 2):
		for y in range(floori(laag.y * f), ceili(hoog.y * f) + 2):
			for z in range(floori(laag.z * f) - 1, ceili(hoog.z * f) + 2):
				var w := Vector3i(roundi(x / f), roundi(y / f), roundi(z / f))
				if oud.has(w): uit.append({"x": x, "y": y, "z": z, "k": oud[w]})
	return uit

static func dier_lijf(p := {}) -> Array: return klein(Oud.dier_lijf(p))
static func dier_hoed(p := {}) -> Array: return klein(Oud.dier_hoed(p))

static func dier_kop(p := {}) -> Art.Plaat:
	var v: Array = []
	var s: String = p.get("soort", "oren")
	Vorm.ell(v, 1, HALS + 7, 0, 7.0, 7.6, 7.0, S[0], {"e": 2.4})
	for q in v: if q["y"] < HALS + 2: q["k"] = S[1]
	match s:
		"oren":
			for z in [-5, 5]:
				for i in 9: Vorm.ell(v, -3 - i * 0.9, HALS + 11 + i * 1.7, z * (1.0 + i * 0.06), 1.9 - absf(i - 4) * 0.12, 1.8, 2.2 - absf(i - 4) * 0.2, S[0])
				for i in range(2, 7): Vorm.ell(v, -1.6 - i * 0.9, HALS + 11 + i * 1.7, z * (1.0 + i * 0.06), 1.4, 1.6, 1.2, Palet.ROZE[1])
			Vorm.ell(v, 6.6, HALS + 4, 2, 2.6, 2.6, 3.4, S[0])
			Vorm.ell(v, 9.0, HALS + 5.4, 2, 1.4, 1.2, 1.6, Palet.ROZE[3])
		"slurf":
			for z in [-1, 1]: Vorm.ell(v, -1, HALS + 8, z * 9, 2.0, 6.4, 5.0, S[0], {"e": 2.4})
			for z in [-1, 1]: Vorm.ell(v, 0.6, HALS + 8, z * 9.4, 1.2, 4.4, 3.2, S[2])
			for i in 9:
				var t := i / 8.0
				Vorm.ell(v, 7 + sin(t * 2.4) * 5.6, HALS + 5 - t * 7.0 + maxf(0.0, t - 0.6) * 14.0, 2.0 + t * 1.5, 2.5 - t * 0.9, 2.1 - t * 0.5, 2.5 - t * 0.9, S[0 if i % 3 else 1])
		"snavel":
			for i in 5: Vorm.ell(v, 7 + i * 1.3, HALS + 5 - i * 0.25, 2, 1.4, 1.9 - i * 0.3, 3.0 - i * 0.5, Palet.HERFST[1])
			Vorm.verf(v, 6, 14, HALS + 4, HALS + 4, -4, 6, Palet.HERFST[3])
			for i in 3: Vorm.ell(v, -4 - i, HALS + 13 + i, 0, 1.6, 1.8, 1.2, S[0])
	var kl := {"k": OOG, "w": WIT[0]}
	var oog := Teken.vel(["kwk", "kkk", "kkk", ".k."], kl, 0, 0)
	var dicht := Teken.vel(["...", ".k.", "k.k", "..."], kl, 0, 0)
	return Oud.samen([[Art.bak(klein(v)), 0, 0], [oog, 11, -40], [dicht if p.get("knipoog", false) else oog, -1, -37]])

static func dier_buik(p := {}) -> Art.Plaat:
	var kl := {"s": S[4], "S": S[5], "a": HOUT[2], "A": HOUT[4], "g": Palet.GEEL[2], "G": Palet.GEEL[4], "k": Palet.HERFST[1], "K": Palet.HERFST[3], "c": HOUT[5], "m": Palet.GRAS[3]}
	var r: Array = {"zaadje": ["..sssm..", ".s..m.s.", "s..aa..s", "s.aaaA.s", "s..aAA.S", ".s..A.S.", "..sSSS.."], "bel": ["..ssss..", ".s.GG.s.", "s..gg..s", "s.gggG.s", "s.GGGG.S", ".s.cc.S.", "..SSSS.."], "koek": ["..ssss..", ".skkkKs.", "skckkcKs", "skkkkkKs", "skkckkKS", ".sKkKKS.", "..SSSS.."]}[p.get("soort", "zaadje")]
	return Teken.vel(r, kl, 4, -12)

## De gouden haan op zijn stang: een bol, een staart, en zijn kop weg onder zijn vleugel; alleen zijn kam en een puntje snavel steken eruit. 0 hij slaapt, 1 hij ademt in, 2 een oog open, 3 en 4 (de dag erna) kop omhoog, hij kraait.
static func haan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g: Array = Palet.GEEL
	var img := Oud.leeg_beeld(48, 48)
	var goud := [g[1], g[2], g[3]]
	var diep := [g[2], g[3], g[4]]
	for i in 4:                                                                    # de staart
		for j in 11:
			var t := j / 10.0
			var a := -0.40 - i * 0.36
			var q := Vector2(29, 33) + Vector2(cos(a), sin(a)) * t * (15.0 - i * 0.5) + Vector2(2.0 * sin(t * PI), t * t * (5.0 - i))
			Oud.bol(img, q.x, q.y, 2.4 - t * 0.6, 2.2 - t * 0.5, diep if i % 2 else goud)
	Oud.bol(img, 22, 34 - (0.5 if k == 1 else 0.0), 10.0, 7.6 + (0.6 if k == 1 else 0.0), goud)
	if k < 3:
		for j in 5: Oud.bol(img, 15.0 + j * 0.4, 31.0 - j * 1.0, 5.6, 4.8, goud)      # de borst, met de veren op
		for q in [[13, 23], [15, 21], [16, 21], [18, 22], [19, 22], [14, 22], [15, 22], [16, 22], [17, 22], [14, 23], [15, 23], [16, 23], [17, 23], [18, 23], [19, 23]]: Oud.stip(img, q[0], q[1], Palet.ROOD[2])
		Oud.bol(img, 22, 31, 7.8, 5.4, diep)                                          # de vleugel ligt eroverheen
		for q in [[19, 34], [22, 35], [25, 34], [20, 31], [24, 31]]: for a in 2: Oud.stip(img, q[0] + a, q[1], g[1])
		for q in [[10, 27], [9, 28], [10, 28], [11, 28]]: Oud.stip(img, q[0], q[1], Palet.HERFST[3])
		for q in ([[13, 27], [14, 28], [15, 27]] if k < 2 else [[13, 26], [14, 26], [13, 27], [14, 27], [14, 28]]): Oud.stip(img, q[0], q[1], OOG)
	else:
		for j in 6: Oud.bol(img, 15.0 - j * 0.5, 30.0 - j * 2.0, 5.2 - j * 0.2, 4.4, goud)
		Oud.bol(img, 12, 16, 5.4, 5.2, [g[0], g[1], g[2]])
		for q in [[9, 10], [10, 9], [12, 8], [13, 9], [15, 9], [9, 11], [10, 11], [11, 11], [12, 11], [13, 11], [14, 11], [15, 11], [10, 10], [12, 10], [13, 10], [8, 21], [9, 21], [8, 22], [9, 22]]: Oud.stip(img, q[0], q[1], Palet.ROOD[2])
		for q in ([[6, 16], [5, 17], [6, 17]] if k == 3 else [[6, 14], [5, 13], [4, 12], [6, 15], [5, 18], [4, 19], [6, 18], [6, 17]]): Oud.stip(img, q[0], q[1], Palet.HERFST[3])
		for q in [[10, 15], [11, 15], [10, 16], [11, 16]]: Oud.stip(img, q[0], q[1], OOG)
		Oud.bol(img, 24, 33, 5.8, 4.0, diep)
	for x in range(6, 40): for y in 2: Oud.stip(img, x, 43 + y - (x - 22) / 9, [g[2], g[4]][y])
	for x in [20, 25]: for y in 3: Oud.stip(img, x, 40 + y, Palet.HERFST[3])
	for y in 4: for a in 2: Oud.stip(img, 22 + a, 44 + y, g[3 if a else 2])
	return Art.Plaat.new(Oud.omlijn(img, HOUT[5]), -23, -47)
