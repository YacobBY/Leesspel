# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zolder in aflevering 3: Wolle zit vast. Een rode draad komt door het raam en eindigt bij haar, Knoopje breit een want met acht duimen, en je logeerbed
## ligt onder de sneeuw. Blijft het hier sneeuwen (dal.sneeuw = kist), dan staat de blauwe kist open, vol winter.
const N := preload("res://erbij3/_modellen.gd")
const Zolder := preload("res://plekken/zolder/modellen.gd")
const Bed := preload("res://erbij/zolder.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const JAAR := "binnensneeuw"
const LEVEND := ["rode_draad", "spin_want", "sneeuwkist", "sneeuwwolk"]
const KIST := ["en", "sneeuw_buiten", ["dal", "sneeuw", "kist"]]

static func tabel() -> Dictionary: return {"rode_draad": rode_draad, "spin_want": spin_want, "sneeuwkist": sneeuwkist, "sneeuwwolk": N.sneeuwwolk, "logeerbed": Bed.logeerbed}

static func bouw(e) -> void:
	e.ding("logeerbed", [["logeerbed3", "logeerbed", {"draai": 1}]], 109, 41, {"d": -6, "wanneer": ["niet", "sneeuw_buiten"]})
	e.ding("rode_draad", [["rode_draad", "rode_draad", {}], ["rode_draad_los", "rode_draad", {"los": true}]], 54, 0, {"d": 30, "schaduw": false})
	var l: Array = []
	for i in 4: l.append(["spin_want#%d" % i, "spin_want", {"beeld": i}])
	e.los("spin", l)
	e.ding("sneeuwplek", [["sneeuwkist", "sneeuwkist", {}]], 55, 12, {"atlas": "dal3", "d": 1, "schaduw": false, "als": KIST})
	l = []
	for i in 3: l.append(["sneeuwwolk_kist#%d" % i, "sneeuwwolk", {"beeld": i, "b": 34, "val": 46}])
	e.ding("sneeuwwolk", l, 56, 11, {"atlas": "dal3", "y": 42, "d": 2, "lus": 3, "ms": 420, "schaduw": false, "als": KIST})

static func gegevens() -> Dictionary:
	return {"blok_ook": ["logeerbed"], "niet_samen": ["sneeuwplek", "sneeuwwolk"], "grapjes": [
		{"id": "spin", "ding": "spin", "vlak": [64, 98, 42, 42], "geluid": "touw", "zin": "Ik brei een want. Met acht duimen.",
			"doet": [{"beeld": "spin_want#1", "ms": 260}, {"beeld": "spin_want#3", "ms": 260}, {"beeld": "spin_want#1", "ms": 260}, {"beeld": "spin_want#3", "ms": 700}, {"beeld": "spin_want#0", "ms": 100}],
			"derde_zin": "Nu nog zeven wanten. Dan ben ik klaar.",
			"derde": [{"beeld": "spin_want#3", "ms": 400}, {"hop": 4}, {"beeld": "spin_want#1", "ms": 900}, {"beeld": "spin_want#0", "ms": 100}]},
		{"id": "rode_draad", "ding": "rode_draad", "vlak": [198, 184, 22, 76], "geluid": "touw", "zin": "Kriebel! Er trekt iemand aan mij.",
			"doet": [{"schud": 2}, {"wacht": 400}, {"schud": 1}]}]}

const STANDEN := [
	{"naam": "Wolle zit vast", "jaar": "binnensneeuw", "beeld": {"spin": "spin_want#0"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]},
	{"naam": "avond", "jaar": "binnensneeuw", "avond": true, "beeld": {"spin": "spin_want#1"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]},
	{"naam": "zij is weg, de draad ligt er nog", "jaar": "binnensneeuw", "beeld": {"rode_draad": "rode_draad_los", "spin": "spin_want#2"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "in de kist blijft het sneeuwen", "jaar": "winter", "weg": ["logeerbed"], "beeld": {"rode_draad": "rode_draad_los"}, "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast2"]]}]

## De rode draad: door een kier onder in het ronde raam, langs de kist naar de vloer, naar Wolle (staplek gast). los: het eind ligt in een krul op de vloer.
## Voetpunt: voxel (54, 0), dat is pixel (204, 226).
static func rode_draad(p := {}) -> Art.Plaat:
	var l: Array = [[212, 184], [207, 196], [211, 214], [222, 236], [224, 256], [212, 268], [206, 276]]
	l += [[198, 286], [192, 283]] if not p.get("los", false) else [[196, 288], [180, 292], [176, 300], [186, 305], [195, 300], [190, 295], [183, 298]]
	var img := N.leeg_beeld(70, 130)
	var o := Vector2(170, 180)
	var baan: PackedVector2Array = PackedVector2Array()
	for i in l.size() - 1:
		var a := Vector2(l[i][0], l[i][1])
		var b := Vector2(l[i + 1][0], l[i + 1][1])
		var v0 := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var v1 := Vector2(l[mini(l.size() - 1, i + 2)][0], l[mini(l.size() - 1, i + 2)][1])
		for t in int(a.distance_to(b) * 2.0): baan.append(a.cubic_interpolate(b, v0, v1, t / (a.distance_to(b) * 2.0)) - o)
	for q in baan: N.stip(img, roundi(q.x), roundi(q.y) + 1, Palet.ROOD[3])
	for i in baan.size(): N.stip(img, roundi(baan[i].x), roundi(baan[i].y), Palet.ROOD[2] if i % 9 else Palet.ROOD[0])
	return N.snij(Art.Plaat.new(img, 170 - 204, 180 - 226))

## Knoopje de spin breit een want met acht duimen: het breiwerk aan haar pennen is een want zo groot als zijzelf.
static func spin_want(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var oud: Art.Plaat = Zolder.spin({"draad": 108, "beeld": k})
	var img := N.leeg_beeld(30, 27)
	for i in 8:                                                         # vier duimen aan elke kant
		var kant := -1 if i % 2 else 1
		N.bol(img, 14.5 + kant * [8.4, 10.0, 9.6, 7.4][i / 2], 8.5 + (i / 2) * 4.4, 3.8, 1.9, [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]])
	N.bol(img, 14.5, 14, 7.4, 9.4, [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]])
	for y in [10, 11, 15, 16]: for x in range(8, 22): if img.get_pixel(x, y).a > 0.5 and (x + y) % 2: img.set_pixel(x, y, WIT[0])
	for y in range(2, 6): for x in range(9, 21): img.set_pixel(x, y, WIT[0 if x % 2 else 2])
	img = N.omlijn(img, Palet.ROOD[4])
	var want := Art.Plaat.new(img, -15, -2)
	var o: int = oud.dy + 108 + 9 + 9 + [0, 0, 1, 0][k]
	return N.M.samen([[oud, 0, 0], [want, oud.dx + 18 + [0, 1, 0, -1][k], o]])

## De blauwe kist wijd open, tot de rand vol sneeuw: het deksel staat als een dak rechtop, met pegels eraan. Een klein raampje in de sneeuw brandt altijd.
static func sneeuwkist(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.BLAUW
	const B := 13
	Vorm.bx(v, -B, 0, -6, B * 2, 10, 13, r[3])
	for y in [3, 6]: Vorm.verf(v, -B, B, y, y, -6, 6, r[4])
	Vorm.verf(v, -B, B, 0, 0, -6, 6, Palet.HOUT[4])
	for x in [-8, 7]: Vorm.verf(v, x, x + 1, 0, 10, -6, 6, Palet.HOUT[2])
	for x in [-B, B - 2]: for y in [0, 8]: Vorm.verf(v, x, x + 1, y, y + 1, 5, 6, Palet.GEEL[3])
	Vorm.verf(v, -4, 0, 2, 5, 6, 6, Palet.GEEL[1])
	Vorm.verf(v, -3, -1, 3, 4, 6, 6, Palet.ROOD[1])
	Vorm.verf(v, B - 1, B - 1, 3, 7, -3, 1, S[0])                                          # een stempel met een vlok
	Vorm.verf(v, B - 1, B - 1, 5, 5, -2, 0, r[2])
	Vorm.verf(v, B - 1, B - 1, 4, 6, -1, -1, r[2])
	for x in range(-B, B):                                                                       # het deksel achteraan rechtop, een beetje naar voren
		for y in 15:
			var c: Color = Palet.HOUT[1] if x in [-8, -7, 7, 8] else (r[2] if x % 5 else r[3])
			if x < -B + 2 or x > B - 3: c = Palet.GEEL[3] if y > 11 else r[3]
			Vorm.bx(v, x, 10 + y, -8 + y / 6, 1, 1, 2, c)
		Vorm.bx(v, x, 25, -6, 1, 1, 4, r[3])
		Vorm.bx(v, x, 26, -7, 1, 1 + int(Ruis.punt(x >> 1, 4, 3) > 0.4), 5, S[0])
		if Ruis.heel(x, 2, 6) % 3 == 0: for i in 2 + Ruis.heel(x, 5, 6) % 3: Vorm.bx(v, x, 24 - i, -3, 1, 1, 1, Palet.WATER[i % 2])
	for x in range(-B, B):                                                                       # de sneeuw
		for z in range(-6, 7):
			var h := 2.0 + 5.0 * sqrt(maxf(0.0, 1.0 - pow(x / 13.5, 2) - pow(z / 8.0, 2))) + Ruis.vlek(x, z, 5.0, 4) * 2.0
			for y in roundi(h): Vorm.bx(v, x, 10 + y, z, 1, 1, 1, S[0 if y >= roundi(h) - 1 else 1])
			if (z == 6 or x == B - 1) and Ruis.vlek(x, z, 3.0, 9) > 0.45: Vorm.bx(v, x + (1 if x == B - 1 else 0), 8, z + (1 if z == 6 else 0), 1, 3, 1, S[0])
	Vorm.bx(v, 1, 12, 5, 6, 5, 3, S[1])                                                    # een deurtje en een raampje: hier woont iemand
	Vorm.bx(v, 1, 17, 5, 6, 1, 4, S[0])
	Vorm.verf(v, 2, 3, 12, 14, 7, 7, Palet.ROOD[3])
	Vorm.verf(v, 5, 5, 14, 15, 7, 7, Palet.LICHT)
	return v
