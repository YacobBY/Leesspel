# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bakkerij in aflevering 3: Vries woont in de oven. Zijn bed ligt in de mond, de oven heeft een pegel aan zijn neus, en in de dikste hoop sneeuw staan de
## borden van Krul zacht. Blijft het hier sneeuwen (dal.sneeuw = kast), dan heeft het broodrek deurtjes en een eigen wolk.
const N := preload("res://erbij3/_modellen.gd")
const Bak := preload("res://plekken/bakkerij/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const JAAR := "binnensneeuw"
const LEVEND := ["ovenbed", "oven3", "hoop3", "sneeuwkast", "sneeuwwolk"]
const REGELS := {"laat": ["oven3"]}
const TOT := ["niet", "sneeuw_buiten"]
const KAST := ["en", "sneeuw_buiten", ["dal", "sneeuw", "kast"]]

static func tabel() -> Dictionary: return {"ovenbed": ovenbed, "oven3": oven3, "hoop3": hoop3, "sneeuwkast": sneeuwkast, "sneeuwwolk": N.sneeuwwolk}

static func bouw(e) -> void:
	e.ding("ovenbed", [["ovenbed", "ovenbed", {}], ["ovenbed_vol", "ovenbed", {"bult": true}]], 14, 21, {"d": 0.6, "schaduw": false, "wanneer": TOT})
	e.ding("sneeuwhoop", [["sneeuwhoop", "hoop3", {}], ["bordsneeuw", "hoop3", {"borden": true}]], 32, 43, {"schaduw": false, "wanneer": TOT})
	e.los("oven", [["oven_pegel", "oven3", {"pegel": 1}], ["oven_kijkt", "oven3", {"pegel": 1, "ogen": "recht"}], ["oven_likt", "oven3", {"pegel": 2, "ogen": "recht"}], ["oven_zucht", "oven3", {"pegel": 0, "ogen": "blij", "zucht": true}]])
	e.ding("sneeuwplek", [["sneeuwkast", "sneeuwkast", {}]], 0, 48, {"atlas": "dal3", "d": 1, "schaduw": false, "als": KAST})
	var l: Array = []
	for i in 3: l.append(["sneeuwwolk_kast#%d" % i, "sneeuwwolk", {"beeld": i, "b": 36, "val": 54}])
	e.ding("sneeuwwolk", l, 6, 48, {"atlas": "dal3", "y": 52, "d": 2, "lus": 3, "ms": 420, "schaduw": false, "als": KAST})

static func gegevens() -> Dictionary:
	return {"niet_samen": ["sneeuwplek", "sneeuwwolk"], "grapjes": [
		{"id": "oven", "ding": "oven", "vlak": [62, 100, 88, 50], "geluid": "kristal", "zin": "Kijk! Een pegel aan mijn neus. Die had ik nog nooit.",
			"doet": [{"beeld": "oven_kijkt", "ms": 900}, {"schud": 1}, {"beeld": "oven_kijkt", "ms": 700}, {"beeld": "oven_pegel", "ms": 100}],
			"derde_zin": "Koud! Dat ken ik niet. Nog een keer.",
			"derde": [{"beeld": "oven_kijkt", "ms": 400}, {"geluid": "slurp"}, {"beeld": "oven_likt", "ms": 700}, {"geluid": "oei"}, {"schud": 3}, {"beeld": "oven_kijkt", "ms": 600}, {"beeld": "oven_likt", "ms": 500}, {"beeld": "oven_pegel", "ms": 100}]}]}

const STANDEN := [
	{"naam": "een heer in de oven", "jaar": "binnensneeuw", "beeld": {"oven": "oven_pegel"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]},
	{"naam": "de borden staan zacht", "jaar": "binnensneeuw", "beeld": {"oven": "oven_likt", "sneeuwhoop": "bordsneeuw", "ovenbed": "ovenbed_vol"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de sneeuw is weg, hij zucht", "jaar": "winter", "weg": ["ovenbed", "sneeuwhoop"], "beeld": {"oven": "oven_zucht"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "in de kast blijft het sneeuwen", "jaar": "winter", "weg": ["ovenbed", "sneeuwhoop"], "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "ook 's avonds", "jaar": "winter", "avond": true, "weg": ["ovenbed", "sneeuwhoop"], "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]}]

## In de mond van de oven: een bed van sneeuw met een kussen en een dekentje dat over de rand hangt; naast de mond een kaartje. bult: er ligt iemand onder.
static func ovenbed(p := {}) -> Art.Plaat:
	var v: Array = []
	for z in range(-6, 7):
		var h := 2 + int(Ruis.punt(z, 2, 4) > 0.5)
		Vorm.bx(v, 11, 13, z, 6, h, 1, S[1])
		Vorm.bx(v, 11, 13 + h - 1, z, 6, 1, 1, S[0])
	Vorm.ell(v, 13, 16.4, -3.6, 2.6, 1.6, 2.4, WIT[0], {"e": 2.4})
	Vorm.verf(v, 11, 16, 16, 16, -5, -2, Palet.BLAUW[0])
	for z in range(-1, 6):
		var bol := 2 if p.get("bult", false) and z in [0, 1, 2, 3] else 0
		for x in range(11, 17): Vorm.bx(v, x, 15, z, 1, 2 + bol, 1, Palet.ROOD[2] if posmod(z, 3) else WIT[0])
		Vorm.bx(v, 17, 11, z, 1, 6 + bol, 1, Palet.ROOD[3] if posmod(z, 3) else WIT[2])
	for z in range(-1, 6, 2): Vorm.bx(v, 17, 10, z, 1, 1, 1, WIT[0])
	return N.M.samen([[Art.bak(v), 0, 0], [N.kaartje({"b": 13, "h": 11}), 51, -26]])

## De witte muts van de oven als het binnen sneeuwt: alleen op de koepel en op het blad, zodat zijn gezicht vrij blijft.
static func witte_muts(v: Array) -> void:
	var top := {}
	for q in v:
		var s := Vector2i(q["x"], q["z"])
		if q["y"] > top.get(s, -1): top[s] = q["y"]
	for s: Vector2i in top:
		var y: int = top[s]
		var rand := 30.0 + Ruis.vlek(s.x, s.y, 6.0, 8) * 5.0 + (3.0 if s.x > 6 else 0.0)
		if y > 13 and s.x < 10 and y >= rand:
			Vorm.bx(v, s.x, y + 1, s.y, 1, 1 + int(y >= rand + 1.6), 1, S[0])
			if y < rand + 1.4: Vorm.bx(v, s.x, y - 1, s.y, 1, 2, 1, S[1])
		elif y in [12, 13] and s.x < 10 and Ruis.vlek(s.x, s.y, 5.0, 9) > 0.30:
			Vorm.bx(v, s.x, 13, s.y, 1, 1, 1, S[0])
		if y == 12 and (s.y == 16 or s.x == 16) and Ruis.vlek(s.x, s.y, 4.0, 3) > 0.40:
			Vorm.bx(v, s.x, 13, s.y, 1, 1, 1, S[0])
			for i in Ruis.heel(s.x, s.y, 7) % 5: Vorm.bx(v, s.x + (1 if s.x == 16 else 0), 12 - i, s.y + (1 if s.y == 16 else 0), 1, 1, 1, S[1] if i < 2 else Palet.WATER[0])

static func oven_wit(p := {}) -> Array:
	var v: Array = Bak.oven(p)
	witte_muts(v)
	return v

## De oven, koud, met zijn sneeuwmuts, en een ijspegel aan zijn neus. pegel: 0 geen, 1 hangt, 2 hij likt eraan. ogen: dicht, recht, links, rechts of blij.
static func oven3(p := {}) -> Array:
	var v: Array = Bak.oven()
	if p.get("ogen", "dicht") != "dicht": Bak._ogen(v, p.ogen)
	if Jaar.nu == "winter" and not Jaar.binnen: witte_muts(v)
	var g: int = p.get("pegel", 0)
	Vorm.ell(v, 15.4, 30, 0, 1.6, 1.8, 2.4, Palet.PLEISTER[1])                              # de neus: de sluitsteen van de boog
	if g > 0:
		for i in 11:                                                  # blauw aan de randen, wit in het midden: anders zie je hem niet tegen de witte stenen
			var b := 3 if i < 6 else (2 if i < 9 else 1)
			for z in b: Vorm.bx(v, 17, 29 - i, z - b / 2, 1, 1, 1, [Palet.WATER[3], S[0], Palet.WATER[4]][z] if b == 3 else Palet.WATER[3 + z])
		Vorm.bx(v, 16, 28, -1, 1, 2, 3, Palet.WATER[4])
	if g == 2:
		for i in 6: Vorm.bx(v, 12 + i, 18 + i / 2, -2, 1, 2, 4, Palet.ROZE[2])
		Vorm.bx(v, 17, 20, -2, 1, 4, 4, Palet.ROZE[2])
		Vorm.bx(v, 18, 20, 0, 1, 4, 1, Palet.ROZE[3])
	if p.get("zucht", false):
		for q in [[17, 22, 0, 3.0], [22, 25, -1, 3.8], [28, 29, 1, 3.0], [33, 33, -1, 2.0]]: Vorm.ell(v, q[0], q[1], q[2], q[3], q[3] * 0.86, q[3], S[0])
	return v

## De dikste hoop sneeuw, glad en zacht. borden: de schone borden van Krul staan er tot hun rand in.
static func hoop3(p := {}) -> Art.Plaat:
	var v: Array = []
	N.bult(v, 0, 0, 0, 13, 9.5, 9, 6)
	N.bult(v, 6, 0, 7, 7, 5, 4, 3)
	if p.get("borden", false):
		for i in 7:
			var x := -9 + i * 3
			for a in range(-4, 5):
				for b in range(0, 6):
					var d := Vector2(a, b - 1).length()
					if d > 4.4: continue
					var y := 6 + b - absi(i - 3) + (1 if i % 2 else 0)
					v.append({"x": x, "y": y, "z": a + 1 - (i % 2), "k": [Palet.BLAUW, Palet.ROZE, Palet.MINT, Palet.GEEL][i % 4][2] if d > 3.4 else WIT[0]})
		for q in [[-2, 7], [5, 7]]: Vorm.cil(v, q[0], 4, q[1], 3.0, 1, WIT[0])
	return load("res://erbij3/binnensneeuw/_pak.gd").zacht(v)

## Het broodrek als winterhuisje: deurtjes open, op elke plank sneeuw, en op de onderste een klein bed met een rode muts aan de haak.
static func sneeuwkast(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -10, 1, 40, 20, HOUT[4])
	for z in range(-10, 10, 4): Vorm.verf(v, 0, 0, 0, 39, z, z, HOUT[5])
	for y in [1, 14, 27]: Vorm.bx(v, 1, y, -10, 11, 2, 20, HOUT[2])
	Vorm.bx(v, 0, 40, -11, 13, 2, 22, HOUT[2])
	for q in [[10, -10], [10, 8], [1, 8]]: Vorm.bx(v, q[0], 0, q[1], 2, 40, 2, HOUT[3])
	for r in 3:                                                                             # sneeuw op de planken, met pegels aan de rand
		var y: int = [3, 16, 29][r]
		for z in range(-8, 8):
			var h := 2 + roundi(Ruis.vlek(z, r * 9, 5.0, 4) * (4.0 if r else 1.6))
			Vorm.bx(v, 1, y, z, 11, h, 1, S[0])
			if r and Ruis.heel(z, r, 3) % 3 == 0: for i in 2 + Ruis.heel(z, r, 5) % 3: Vorm.bx(v, 12, y - 3 - i, z, 1, 1, 1, Palet.WATER[i % 2])
	N.bult(v, 6, 42, 0, 8, 11, 5, 3)
	Vorm.bx(v, 3, 4, -7, 9, 3, 13, HOUT[3])                                                  # het bed: hoofdeind rechts
	Vorm.bx(v, 3, 4, -8, 9, 7, 1, HOUT[4])
	Vorm.bx(v, 3, 7, -7, 9, 1, 13, WIT[0])
	Vorm.ell(v, 8, 8.4, -4.8, 3.0, 1.4, 2.0, Palet.BLAUW[0])
	for z in range(-2, 6): Vorm.bx(v, 3, 8, z, 9, 1, 1, Palet.ROOD[2] if posmod(z, 3) else WIT[0])
	for z in range(-2, 6): Vorm.bx(v, 12, 5, z, 1, 4, 1, Palet.ROOD[3] if posmod(z, 3) else WIT[2])
	for q in [[-11, 1], [10, -1]]:                                                            # twee deurtjes, wijd open
		Vorm.bx(v, 12, 1, q[0], 8, 38, 1, Palet.BLAUW[2])
		Vorm.verf(v, 12, 19, 1, 1, q[0], q[0], Palet.BLAUW[3])
		Vorm.verf(v, 19, 19, 1, 38, q[0], q[0], Palet.BLAUW[1])
		Vorm.verf(v, 14, 17, 25, 32, q[0], q[0], Palet.BLAUW[1])
		for y in [27, 28, 29, 30]: Vorm.verf(v, 15, 16, y, y, q[0], q[0], S[0])
		Vorm.bx(v, 18, 18, q[0] + (1 if q[1] > 0 else 1), 1, 2, 1, Palet.GEEL[2])
	return v
