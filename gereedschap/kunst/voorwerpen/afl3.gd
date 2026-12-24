# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat je in aflevering 3 kunt oppakken, zoals het in de wereld ligt. Dezelfde namen als de tasplaatjes in tas/afl3.gd (alleen heet de slee hier slee_klein).
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const LEVEND := ["brood_warm"]
const WIT := Color("#FFFDF6")

static func tabel() -> Dictionary: return {"steen_binnen": steen_binnen, "doek": doek, "borden": borden, "schoormuts": schoormuts, "brood_warm": brood_warm, "slee_klein": slee_klein}

static func steen_binnen(_p := {}) -> Array:
	var v: Array = load("res://voorwerpen/vondst.gd").woordsteen([[-5, -4], [-2, -1], [1, 2], [4, 5]])
	for q in v:                                        # rijp langs de rand
		var r := Vector2(q["x"] / 7.4, q["z"] / 5.6).length()
		if q["y"] >= 1 and r > 0.80 and Ruis.punt(q["x"], q["z"], 8) > 0.35: q["k"] = Palet.SNEEUW[0 if Ruis.punt(q["z"], q["x"], 3) > 0.4 else 2]
	return v

static func _ruit(x: int, z: int) -> Color:
	var a := posmod(x, 6) < 2
	var b := posmod(z, 6) < 2
	return Palet.ROOD[3] if a and b else (Palet.ROOD[1] if a or b else WIT)

## Een gevouwen theedoek: drie lagen, en een punt die eroverheen hangt.
static func doek(_p := {}) -> Array:
	var v: Array = []
	for y in 3:
		for x in range(-7 + y / 2, 8 - y / 2):
			for z in range(-5, 6): v.append({"x": x, "y": y, "z": z, "k": _ruit(x + y, z) if y == 2 else (Palet.WITHOUT[1] if y == 0 else Palet.ROOD[1])})
	return v

## Zes schone borden op elkaar, met een touw eromheen.
static func borden(_p := {}) -> Array:
	var v: Array = []
	for i in 6:
		var s: int = [0, 0, 1, 0, 0, 0][i]
		Vorm.cil(v, s, i * 2, 0, 6.6, 1, Palet.WITHOUT[0])
		Vorm.cil(v, s, i * 2 + 1, 0, 7.2, 1, Palet.BLAUW[0].lerp(Palet.WITHOUT[1], 0.3) if i < 5 else Palet.WITHOUT[0])
	for q in v:
		if q["y"] < 11: continue
		var r := Vector2(q["x"], q["z"]).length()
		if r > 6.2: q["k"] = Palet.BLAUW[2]
		elif r < 4.0: q["k"] = Palet.WITHOUT[1]
	var T: Color = Palet.ZAND[4]
	for y in 12:
		for q in [[8, 0], [0, 8], [-8, 0], [0, -8]]: Vorm.bx(v, q[0], y, q[1], 1, 1, 1, T)
	for i in range(-8, 9):
		Vorm.bx(v, i, 12, 0, 1, 1, 1, T)
		Vorm.bx(v, 0, 12, i, 1, 1, 1, T)
	for q in [[1, 13, 1], [2, 14, 2], [3, 13, 2], [-1, 13, 1], [-2, 14, 2], [-1, 13, 3]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, T)
	return v

## Alles wat Dot breide: paars met lila (LILA[4], een donkerder schaduw), nooit rood met wit.
const BREI := [Color("#9F8AC8"), Color("#806EAB"), Color("#66588C")]

## De veel te grote bontmuts van de schoorsteen; de oorflappen hangen omlaag.
static func schoormuts(_p := {}) -> Array:
	var v: Array = []
	Bontmuts.zet(v, 0, 13, 0, 0.42, [BREI[1], BREI[2]], {"lang": 0.72})
	for q in v: if q["y"] in [21, 22] and q["k"] in BREI: q["k"] = Palet.LILA[1 if q["k"] == BREI[1] else 2]
	return v

## Een heet brood in de omgekeerde bontmuts.
static func brood_warm(_p := {}) -> Array:
	var v: Array = []
	for y in 9:                                        # de muts staat met zijn opening naar boven, als een kom
		var r := 5.4 + y * 0.42
		Vorm.cil(v, 0, y, 0, r, 1, Palet.LILA[1] if (y / 2) % 2 else BREI[1])
	for q in v: if (q["x"] + q["z"] * 2) % 3 == 0: q["k"] = (q["k"] as Color).lerp(BREI[2], 0.10)
	var n := v.size()                                  # de rand van bont, met de oorflappen eraan
	Vorm.cil(v, 0, 9, 0, 9.8, 3, Bontmuts.BONT[1])
	for i in range(n, v.size()): v[i]["k"] = Bontmuts.pluk(v[i]["x"] - v[i]["z"], v[i]["y"] + 1)
	Bontmuts.zet(v, 0, 9, 0, 0.44, [BREI[1], BREI[2]], {"alleen_flap": true, "lang": 0.5, "wijd": 0.0})
	Vorm.ell(v, 0, 13.0, 0, 7.6, 5.4, 6.2, Palet.HOUT[3], {"e": 2.3, "ymin": 11})
	for q in v:
		if q["y"] >= 14 and q["k"] == Palet.HOUT[3] and posmod(int(q["x"]), 5) < 2 and absi(q["x"]) < 7: q["k"] = Palet.HOUT[0]
	return v

## De kleine slee van de sneeuwtop: mintgroen hout, een paars met lila gebreid kussen, ijzers van zilver.
## `lang`: zoveel voxels langer, voor drie op een rij.
static func slee_klein(p := {}) -> Array:
	var v: Array = load("res://voorwerpen/rijden.gd").slee({"rij": Palet.MINT})
	var n: int = p.get("lang", 0)
	if n > 0:                                            # de doorsnede van het midden nog n keer, en de helften uit elkaar
		var uit: Array = []
		for q in v:
			if q["x"] == 0: for i in n: uit.append({"x": i - n / 2, "y": q["y"], "z": q["z"], "k": q["k"]})
			uit.append({"x": q["x"] - n / 2 if q["x"] < 0 else q["x"] + n - n / 2, "y": q["y"], "z": q["z"], "k": q["k"]})
		v = uit
	for x in range(-9 - n / 2, 6 + n - n / 2):
		for z in range(-5, 6): Vorm.bx(v, x, 6, z, 1, 2, 1, BREI[1] if posmod(x, 5) < 3 else Palet.LILA[1])
	return v
