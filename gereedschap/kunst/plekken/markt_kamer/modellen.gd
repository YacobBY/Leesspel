# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De huiskamer op de markt. Alles met een voorkant kijkt naar +z (linksonder); met "om": true naar +x (rechtsonder).
## In de winter (Jaar.nu) is dezelfde plek de sneeuwkamer: sneeuw op de bank, het kleed van ijs, lege deuren.
const O := preload("res://plekken/markt_kamer/oud.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const S: Array = Palet.SNEEUW
const HOUT: Array = Palet.HOUT

const LEVEND := ["vuur", "sokken", "draad", "draad_grond", "tentvlag", "haan", "deurwolk", "sneeuwschaap", "sleerit", "puf"]

static func tabel() -> Dictionary:
	return {"gevel": gevel, "bakdeur": bakdeur, "postdeur": postdeur, "schouw": schouw, "sokken": sokken, "schilderij": schilderij, "vuur": vuur, "vuurvorm": O.vuurvorm,
		"kleed": kleed, "kleed_blauw": kleed_blauw, "zetel": O.zetel, "boekenput": boekenput, "haan": haan, "bank": bank, "lamp": lamp, "mat": mat, "kapstok": kapstok,
		"stoeltje": O.stoeltje, "hoopje": O.hoopje, "puf": O.puf, "tent": tent, "tentvlag": tentvlag, "sneeuwtent": sneeuwtent, "brilbord": O.brilbord,
		"draad": draad, "draad_grond": draad_grond, "niets": O.niets, "sleerit": sleerit, "deurwolk": deurwolk, "sneeuwschaap": O.sneeuwschaap,
		"dier_lijf": lijf, "dier_kop": O.dier_kop, "dier_hoed": O.dier_hoed, "dier_buik": O.dier_buik}

static func winter() -> bool: return Jaar.nu == "winter"

## Een dun laagje sneeuw op alles wat de lucht ziet tussen de hoogtes van en tot.
static func _pak(v: Array, dik := 1, van := 0, zaad := 1) -> void:
	var top := {}
	for q in v:
		var s := Vector2i(q["x"], q["z"])
		if q["y"] >= van and q["y"] > top.get(s, -99): top[s] = int(q["y"])
	for s: Vector2i in top:
		var h := dik + int(Ruis.vlek(s.x, s.y, 5.0, zaad) > 0.55)
		for y in h: v.append({"x": s.x, "y": top[s] + 1 + y, "z": s.y, "k": S[0 if y == h - 1 else 1]})

# ------------------------------------------------------------------ gevels

## Een huis van het plein, zoals op de markt: de voorkant op z = 0, breed langs x, het lijf erachter. soort: "bakker" en "post" met een open deur,
## "behang": er is een kamer van gemaakt, met bloemetjesbehang half over de muur.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 28)
	var h: int = p.get("hoog", 40)
	var vorm: String = p.get("top", "trap")
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik: Array = p.get("luik", Palet.MINT)
	var nacht: bool = p.get("nacht", false)
	var zaad: int = p.get("zaad", 1)
	var diep := 15
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		tops.append(h + O._top(vorm, x, b))
		hoogst = maxi(hoogst, tops[x])
	var nok := hoogst - 4
	for z in range(-diep, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2])
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 16, z, 1, h - 4 if z > -3 else 12, 1, muur[2])
	for x in b:
		for y in tops[x]:
			var k: Color = muur[1]
			if y < 4: k = Palet.STEEN[3 if (x + zaad) % 6 == 0 or y == 3 else 2]
			elif Ruis.vlek(x + zaad * 40, y, 10.0, zaad) < 0.30: k = muur[1].lerp(muur[2], 0.55)
			elif y % 4 == 1 and Ruis.punt(x / 3, y, zaad) < 0.10: k = muur[2]
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	if hoogst - h > 9:
		for x in b:
			for y in range(h, hoogst):
				var d := Vector2(x - c, y - h - 4.0).length()
				if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, O._glas(nacht, x, y))
				elif d < 3.4: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 12, 5, Palet.BAKSTEEN[2])
		Vorm.bx(v, b - 8, h + 10, -11, 7, 2, 7, Palet.STEEN[2])
	match p.get("soort", ""):
		"bakker": _bakker(v, b, nacht)
		"post": _post(v, b, luik, nacht)
		"behang": _behang(v, b, h)
		_:
			O._deur(v, b - 14, luik, nacht)
			O._raam(v, 6, 9, 8, 10, luik, nacht)
			O._raam(v, 7, 27, 7, 9, luik, nacht)
	return O._om(v, p)

## Een deur die wijd openstaat: het kozijn, wat je binnen ziet, en het blad tegen de linkerkant. b is de breedte van het kozijn.
static func _open_deur(v: Array, x: int, rij: Array, nacht: bool, b: int, binnen: Callable) -> void:
	Vorm.bx(v, x, 0, 1, b, 25, 1, WIT[0])
	for i in range(1, b - 1):
		for j in 19: v.append({"x": x + i, "y": j, "z": 1, "k": binnen.call(i, j)})
		for j in 3: Vorm.bx(v, x + i, 20 + j, 1, 1, 1, 1, O._glas(nacht, i, j))
	Vorm.bx(v, x - 1, 0, 1, b + 2, 1, 4, Palet.STEEN[1])
	for z in range(2, 10):
		for y in range(1, 19): Vorm.bx(v, x, y, z, 1, 1, 1, rij[3] if z in [2, 9] or y in [1, 9, 10, 18] else rij[2])
	Vorm.bx(v, x + 1, 9, 8, 1, 2, 1, Palet.GEEL[2])

static func _bakker(v: Array, b: int, nacht: bool) -> void:
	# binnen: een plank met brood, warm licht als het vuur weer brandt
	_open_deur(v, 1, Palet.ROZE, nacht, 12, func(i: int, j: int) -> Color:
		if winter():
			if j < 3: return HOUT[2]
			if j in [8, 13]: return HOUT[4]
			if j in [9, 10, 14, 15] and i % 4 != 0: return Palet.HERFST[2 if j % 2 else 1]
			return Palet.LICHT if nacht else Palet.PLEISTER[3]
		return S[3] if j < 15 else Palet.GROT[1])
	var x0 := 20
	var br := b - x0 - 2
	Vorm.bx(v, x0 - 1, 5, 1, br + 2, 17, 1, WIT[0])
	for i in br:
		for j in range(8, 21): Vorm.bx(v, x0 + i, j, 1, 1, 1, 1, Palet.LICHT if nacht else (Palet.GEEL[0] if posmod(i - j, 9) in [0, 1] else Palet.PLEISTER[2]))
	if not winter(): for i in br: Vorm.bx(v, x0 + i, 8, 1, 1, 5 + Ruis.heel(i, 1, 2) % 2, 1, S[0 if i % 3 else 2])        # ook achter het raam ligt sneeuw
	Vorm.bx(v, x0 - 1, 6, 1, br + 2, 2, 3, HOUT[2])
	for z in range(1, 7):
		var y := 28 - (z - 1) * 2 / 3
		for x in b:
			var kl: Color = Palet.ROZE[2] if (x + 1) / 4 % 2 == 0 else WIT[0]
			Vorm.bx(v, x, y, z, 1, 1, 1, kl)
			if z == 6:
				Vorm.bx(v, x, y - 2, z, 1, 2, 1, kl)
				if (x + 1) % 4 in [1, 2]: Vorm.bx(v, x, y - 3, z, 1, 1, 1, kl)
	O._plat(v, ["...ooo...ooo...", "..oOwOo.oOwOo..", ".oOO.OOoOO.OOo.", ".oO...OwO...Oo.", "oOO...OOO...OOo", "oO...OO.OO...Oo", "oOw.OO...OO.wOo", "oOOOO.....OOOOo",
		".oOOO.....OOOo.", "..OOwOOOOOwOO..", "....OOOOOOO...."], b / 2 - 7, 32, 1, {"o": Palet.HERFST[2], "O": Palet.HERFST[3], "w": WIT[0]})

static func _post(v: Array, b: int, luik: Array, nacht: bool) -> void:
	# binnen: in de herfst geen trap maar een helling van sneeuw, schuin omhoog; in de winter zijn de treden er weer
	_open_deur(v, 4, luik, nacht, 13, func(i: int, j: int) -> Color:
		if winter(): return (HOUT[4] if j % 3 == 0 else HOUT[2]) if j < 14 else (Palet.LICHT_D if nacht else Palet.PLEISTER[3])
		var top := 9 + i * 7 / 12
		return S[0 if j > top - 2 else (2 if (j + i / 3) % 4 else 3)] if j < top else Palet.GROT[2])
	O._raam(v, 21, 9, 6, 11, null, nacht)
	Vorm.bx(v, 0, 26, 1, b, 1, 2, WIT[1])
	Vorm.bx(v, 5, 29, 1, 19, 12, 1, Palet.BLAUW[4])
	Vorm.bx(v, 6, 30, 2, 17, 10, 1, WIT[0])
	for i in 9:
		for x in [6 + i, 22 - i]:
			var y := 39 - i * 2 / 3
			Vorm.bx(v, x, y, 2, 1, 40 - y, 1, WIT[1])
			Vorm.bx(v, x, y, 2, 1, 1, 1, WIT[4])
	O._plat(v, ["r.r", "rrr", ".r."], 13, 32, 3, {"r": Palet.ROOD[2]})

## Behang met roosjes op de buitenmuur: drie banen, de laatste hangt half los en krult om.
static func _behang(v: Array, b: int, h: int) -> void:
	for x in range(1, b - 1):
		var baan := (x - 1) / 9
		var laag := 5
		if baan == 2: laag = 16 + (x - 19) / 3
		for y in range(laag, h - 2):
			if baan == 0 and y > h - 9 + x: continue                                   # het hoekje boven liet los
			var k := _roosje(x, y, Palet.PLEISTER[0], Palet.ROZE[2], Palet.ROZE[4], Palet.MINT[3])
			if x % 9 == 0: k = Palet.PLEISTER[2]
			Vorm.bx(v, x, y, 1, 1, 1, 1, k)
		if baan == 2:
			for z in 3: Vorm.bx(v, x, laag - 1 + (1 if z == 1 else 0), 1 + z, 1, 1 if z < 2 else 2, 1, Palet.PLEISTER[1 + z % 2])        # de krul
	for i in 7: Vorm.bx(v, 1 + i, h - 9 + i, 1, 1, 1, 3, Palet.PLEISTER[1])

## Bloemetjesstof: om de zes een roosje met een blaadje.
static func _roosje(a: int, c: int, grond: Color, blad: Color, hart: Color, groen: Color) -> Color:
	var rij := floori(c / 7.0)
	var x := posmod(a + (5 if rij & 1 else 0), 10)
	var y := posmod(c, 7)
	if x == 4 and y == 3: return hart
	if (x == 5 and y == 4) or (x == 3 and y == 2): return blad.lerp(hart, 0.45)
	if absi(x - 4) < 2 and absi(y - 3) < 2: return blad
	if (x == 4 and y == 5) or (x == 2 and y == 3): return blad.lerp(Palet.WITHOUT[0], 0.35)
	if (x == 6 and y == 2) or (x == 7 and y == 3) or (x == 2 and y == 1): return groen
	return grond

# ------------------------------------------------------------------ de deuren

## Een berg sneeuw die uit een deur puilt. Voetpunt = links onder aan de drempel; de opening loopt langs x van 1 tot b.
static func _berg(b: int, hoog: float, diep: float, zaad: int) -> Array:
	var v: Array = []
	for x in range(-9, b + 10):
		for z in range(0, ceili(diep) + 2):
			var opzij := maxf(0.0, maxf(1.0 - x, x - b))
			if z < 2 and opzij > 0.0: continue
			var t := Vector2(z / diep, opzij / (3.0 + z * 0.75)).length() + (Ruis.vlek(x, z, 5.0, zaad) - 0.5) * 0.22
			if t > 1.0: continue
			var h := maxi(1, roundi(hoog * pow(1.0 - t, 0.85) + (Ruis.vlek(x, z, 3.5, zaad + 1) - 0.5) * 2.2))
			for y in range(maxi(0, h - 5), h): v.append({"x": x, "y": y, "z": z + 1, "k": S[0 if y == h - 1 else (1 if y > h - 3 else 2)]})
	return v

static func _ohoog(v: Array, x: int, z: int) -> int:
	var h := 0
	for q in v: if q["x"] == x and q["z"] == z: h = maxi(h, int(q["y"]) + 1)
	return h

## De deur van de bakkerij. 0 de berg; 1 er steken twee oren uit; 2 een muis met een das roept; 3, 4, 5 een brood rolt naar beneden, 6 en ligt daar, in een jas van sneeuw.
static func bakdeur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := _berg(10, 19.0, 17.0, 3) if not winter() else []
	var lijst: Array = [[O.zacht(Vorm.draai(v)), 0, 0]] if not v.is_empty() else [[O.niets(), 0, 0]]
	if k in [1, 2]:
		var m: Array = []
		var h := _ohoog(v, 5, 7) if not v.is_empty() else 1
		var y := h - 1 if k == 1 else h + 3
		if k == 2:
			Vorm.ell(m, 5, h + 1, 7, 2.6, 3.0, 2.4, Palet.ROTS[2], {"ymin": h - 1})
			Vorm.cil(m, 5, h + 2, 7, 2.9, 2, Palet.ROOD[2])
			Vorm.bx(m, 6, h, 9, 2, 3, 1, Palet.ROOD[2])
		Vorm.ell(m, 5, y + 3, 7, 3.4, 3.0, 3.0, Palet.ROTS[1], {"e": 2.2, "ymin": h - 1})
		for x in [2, 8]: Vorm.ell(m, x, y + 6.4, 6.4, 2.2, 2.4, 1.0, Palet.ROTS[1])
		for x in [2, 8]: Vorm.ell(m, x, y + 6.4, 7.2, 1.2, 1.4, 0.6, Palet.ROZE[1])
		for x in [3, 6]: Vorm.bx(m, x, y + 3, 10, 1, 2, 1, OOG)
		Vorm.bx(m, 5, y + 2, 10, 1, 1, 2, Palet.ROZE[3])
		if k == 2: Vorm.bx(m, 4, y, 10, 2, 1, 1, Palet.ROOD[4])
		lijst.append([Art.bak(Vorm.draai(m)), 0, 0])
	elif k > 2:
		var z: int = [6, 11, 16, 21][k - 3]
		var y := (_ohoog(v, 5, z) if not v.is_empty() else 0) + [3, 1, 0, 0][k - 3] as int
		var m: Array = []
		Vorm.ell(m, 5, y + 3, z, 4.4, 3.0, 2.8, Palet.HERFST[2], {"e": 2.4, "ymin": y})
		for q in m:
			if q["y"] >= y + 5 and posmod(int(q["x"]), 3) == 1: q["k"] = Palet.PLEISTER[0]
			if k > 4 and (q["y"] > y + 3 or q["x"] < 3 or q["x"] > 7) and posmod(int(q["x"]) * 2 + int(q["y"]), 5) > 0: q["k"] = S[0]
			if k == 6 and q["y"] < y + 2: q["k"] = S[1]
		lijst.append([Art.bak(Vorm.draai(m)), 0, 0])
	return O.samen(lijst)

## De deur van de post: sneeuw tot de klink, en een bordje met een pijl omhoog.
static func postdeur(_p := {}) -> Art.Plaat:
	var lijst: Array = []
	if not winter(): lijst.append([O.zacht(_berg(11, 12.0, 11.0, 8)), 0, 0])
	var m: Array = []
	Vorm.bx(m, 13, 0, 6, 1, 13, 1, HOUT[4])
	Vorm.bx(m, 9, 11, 6, 9, 10, 1, HOUT[3])
	Vorm.bx(m, 9, 11, 7, 9, 10, 1, Palet.GEEL[1])
	Vorm.verf(m, 9, 17, 11, 11, 7, 7, Palet.GEEL[3])
	O._plat(m, ["...r...", "..rrr..", ".rrrrr.", "rrrrrrr", "..rrr..", "..rrr.."], 10, 13, 7, {"r": Palet.ROOD[3]})
	if winter(): _pak(m, 1, 20)
	lijst.append([Art.bak(m), 0, 0])
	return O.samen(lijst)

## Alles stuift eruit: een wolk sneeuw uit allebei de deuren, schuin omlaag het plein over. Voetpunt = voxel (0, 0), pixel (130, 104). beeld 0 en 1.
static func deurwolk(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := O.leeg_beeld(270, 260)
	for d: Array in [[Vector2(88, 108), Vector2(150, 176)], [Vector2(207, 112), Vector2(128, 192)]]:
		for i in 64:
			var t := i / 63.0
			var m: Vector2 = d[0].lerp(d[1], t) + Vector2(Ruis.punt(i, 2 + k, 5) - 0.5, Ruis.punt(i, 3 + k, 5) - 0.5) * (22.0 + t * 34.0)
			var r := (9.0 - t * 6.4) * (0.5 + 0.7 * Ruis.punt(i, 4, 5 + k))
			if r > 1.2: O.bol(img, m.x, m.y, r * 1.25, r, [S[0], S[1], S[3]])
			else: for q in 2: O.stip(img, int(m.x) + q, int(m.y), S[0])
	return O.snij(Art.Plaat.new(O.omlijn(img, S[4]), -130, -104))

# ------------------------------------------------------------------ de schouw

## De kaaskraam is een schouw: twee houten stijlen, een nis vol brandhout, het gele doek als rand onder een brede plank met een klok, kaarsen en een kaas.
static func schouw(p := {}) -> Array:
	var v: Array = []
	for x0 in [-14, 7]:
		Vorm.bx(v, x0, 0, 0, 7, 19, 8, HOUT[2])
		for x in [x0 + 2, x0 + 5]: Vorm.verf(v, x, x, 0, 18, 7, 7, HOUT[3])
		Vorm.verf(v, x0, x0 + 6, 0, 1, 0, 7, HOUT[4])
	Vorm.bx(v, -7, 0, 0, 14, 19, 2, Palet.BAKSTEEN[4])
	for y in range(0, 19, 3): Vorm.verf(v, -7, 6, y, y, 1, 1, Palet.GROT[4])
	Vorm.bx(v, -7, 0, 2, 14, 1, 8, Palet.STEEN[2])
	for q in [[-5, 0, 0], [-1, 0, 1], [3, 0, 2], [-3, 1, 3], [1, 1, 4], [-1, 2, 5]]:                         # een stapel hout
		Vorm.cil(v, q[0], 1, 0, 0.0, 1, HOUT[5])
		for a in range(-2, 3):
			for c in range(-2, 3):
				if absi(a) + absi(c) > 3: continue
				Vorm.bx(v, q[0] + a, 3 + q[1] * 4 + c, 2, 1, 1, 4, HOUT[1] if absi(a) + absi(c) < 2 else (HOUT[2] if absi(a) + absi(c) < 3 else HOUT[5]))
	for x in range(-15, 15):                                                                          # het doek van de kraam, met een schulprand
		var k: Color = Palet.GEEL[2] if posmod(x + 15, 6) < 3 else WIT[0]
		Vorm.bx(v, x, 15, 9, 1, 5, 1, k)
		if posmod(x + 15, 3) == 1: Vorm.bx(v, x, 14, 9, 1, 1, 1, k)
	Vorm.bx(v, -16, 19, -1, 32, 1, 12, HOUT[2])
	Vorm.bx(v, -17, 20, -1, 34, 1, 13, HOUT[1])
	# op de plank: een klok met een slinger, twee kaarsen, een kaasje, een vaasje
	Vorm.bx(v, -12, 21, 3, 9, 7, 5, HOUT[3])
	Vorm.ell(v, -7.5, 28, 5, 4.6, 4.6, 2.4, HOUT[3], {"ymin": 28})
	for x in range(-11, -3):
		for y in range(24, 32):
			if Vector2(x + 7.5, y - 27.5).length() < 3.6: Vorm.bx(v, x, y, 8, 1, 1, 1, WIT[0])
	Vorm.verf(v, -8, -8, 27, 29, 8, 8, HOUT[6])
	Vorm.verf(v, -7, -6, 27, 27, 8, 8, HOUT[6])
	Vorm.bx(v, -8, 22, 8, 1, 1, 1, Palet.GEEL[2])
	for x in [-14, 13]:
		Vorm.cil(v, x, 21, 5, 1.4, 1, Palet.GEEL[3])
		Vorm.bx(v, x, 22, 5, 1, 5 if x < 0 else 4, 1, WIT[0])
		Vorm.bx(v, x, 27 if x < 0 else 26, 5, 1, 2, 1, Palet.LICHT_D)
	Vorm.cil(v, 9, 21, 6, 3.0, 3, Palet.ROOD[2])
	Vorm.cil(v, 9, 23, 6, 2.2, 1, Palet.GEEL[1])
	return O._om(v, p)

## Drie sokken aan de rand van de schouw. Ze wiegen om de beurt een beetje.
static func sokken(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var i := 0
	for q: Array in [[-10, Palet.LILA], [0, Palet.BLAUW], [9, Palet.MINT]]:
		var s: int = [0, 1, 0, -1][(k + i) % 4]
		for y in 8: Vorm.bx(v, q[0] + (s if y < 5 else 0), -y, 0, 3, 1, 1, Palet.GEEL[1] if y in [0, 4] else q[1][2])
		Vorm.bx(v, q[0] + s, -9, 0, 5, 2, 1, q[1][2])
		Vorm.bx(v, q[0] + s + 4, -9, 0, 1, 2, 1, Palet.GEEL[1])
		i += 1
	return O._om(v, p)

## De kaas met gaten in een gouden lijst, getekend en dan schuin tegen de muur gezet. 0 geverfd, 1 een muis kijkt uit een gat, 2 uit elk gat een,
## 3 ze knipperen, 4 hij hangt scheef. Voetpunt = midden onder.
static func schilderij(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g: Array = Palet.GEEL
	const B := 50
	const H := 37
	var img := O.leeg_beeld(B, H)
	for y in H:
		for x in B:
			var rand := mini(mini(x, B - 1 - x), mini(y, H - 1 - y))
			var c: Color = Palet.MINT[0] if y < 25 else Palet.ROZE[1]
			if rand > 5 and y < 25 and (x + 2 * (y / 4)) % 8 == 0 and y % 4 == 1: c = Palet.MINT[1]
			if rand < 5: c = [g[4], g[1], g[2], g[2], g[4]][rand]
			if rand in [1, 2] and (x + y) % 6 == 0: c = g[0]
			O.stip(img, x, y, c)
	for x in range(8, 43):                                                        # een punt kaas: links smal, het bovenvlak lichter
		var t := (x - 8) / 34.0
		var boven := roundi(19.0 - t * 10.0)
		var vlak := roundi(20.0 - t * 1.5)
		for y in range(boven, 32):
			var c: Color = g[0] if y < vlak else g[2]
			if y == vlak: c = g[1]
			if x in [8, 42] or y in [boven, 31]: c = g[4]
			O.stip(img, x, y, c)
	for q in [[26, 13, 2.4, 1.2], [37, 13, 1.6, 1.0], [12, 28, 1.4, 1.4], [40, 23, 1.2, 1.6]]:
		for y in range(-2, 3): for x in range(-3, 4): if Vector2(x / float(q[2]), y / float(q[3])).length() <= 1.0: O.stip(img, q[0] + x, q[1] + y, g[3])
	var gaten := [[18, 25], [27, 27], [35, 24]]
	for i in 3:
		var q: Array = gaten[i]
		for y in range(-4, 5):
			for x in range(-4, 5):
				var d := Vector2(x, y).length()
				if d < 4.3: O.stip(img, q[0] + x, q[1] + y, g[5] if d < 3.4 else g[4])
		if i >= [0, 1, 3, 3, 3][k]: continue
		var r: Array = Palet.ROTS
		for y in range(-1, 5): for x in range(-3, 4): if Vector2(x, y - 1.0).length() < 3.4: O.stip(img, q[0] + x, q[1] + y, r[1])
		for x in [-3, 2]: for a in 2: for b in 2: O.stip(img, q[0] + x + a, q[1] - 3 + b, Palet.ROZE[1] if b else r[1])
		for x in [-2, 1]:
			if k == 3: O.stip(img, q[0] + x, q[1] + 1, OOG)
			else: for b in 2: O.stip(img, q[0] + x, q[1] + b, OOG)
		O.stip(img, q[0], q[1] + 2, Palet.ROZE[3])
	var uit := O.leeg_beeld(B + 5, H + 44)
	var scheef := 0.76 if k == 4 else 0.5
	for x in B:                                                                   # tegen de linker muur: naar rechts loopt hij omhoog
		for y in H: uit.set_pixel(x, y + 40 - int(x * scheef) - (0 if k != 4 else -4), img.get_pixel(x, y))
	for y in range(uit.get_height() - 3, -1, -1):                                  # de dikte van de lijst, rechts
		for d in range(1, 4): if uit.get_pixel(B - 1, y).a > 0.5: O.stip(uit, B - 1 + d, y - d / 2 + 1, g[4])
	O.omlijn(uit, HOUT[5])
	uit = O.omlijn(uit, HOUT[5])
	return Art.Plaat.new(uit, -25, -64)

## Het vuur van Bol: de kring keien, daarin getekende vlammen, en daaroverheen het rooster met de broden. 0 tot 2 flakkert; 3: het zwarte brood ploft.
static func vuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var onder: Array = []
	var boven: Array = []
	for q in O.vuurvorm(p):
		if q["k"] in Palet.GLOEI: continue
		(onder if q["y"] < 4 and q["k"] != Palet.STEEN[5] or q["x"] < -5 and q["z"] < 5 and q["y"] < 12 or q["z"] < -5 and q["y"] < 12 else boven).append(q)
	var vlam := O.leeg_beeld(40, 34)
	for y in 34:
		for x in 40:
			var beste := -1.0
			for t: Array in [[20.0, 27.0, 7.5], [12.0, 19.0, 5.4], [28.0, 20.0, 5.6], [16.0, 23.0, 5.0], [24.5, 24.0, 5.0]]:
				var i := int(t[0])
				var hoog: float = t[1] + [0, 3, -3][(k + i) % 3]
				var f := (31.0 - y) / hoog                                            # 0 onderaan, 1 aan de punt
				if f < 0.0 or f > 1.0: continue
				var breed: float = t[2] * pow(1.0 - f, 0.72) * (0.72 + 1.1 * f * (1.0 - f) * 1.4)
				var mid: float = t[0] + sin(f * 4.0 + k * 2.1 + i) * 1.8 * f
				beste = maxf(beste, 1.0 - absf(x - mid) / maxf(0.4, breed) - f * 0.25)
			if beste > 0.0: O.stip(vlam, x, y, Palet.ROOD[1] if beste < 0.16 else (Palet.VUUR if beste < 0.46 else (Palet.LICHT_D if beste < 0.70 else Palet.LICHT)))
	var lijst: Array = [[Art.bak(onder), 0, 0], [Art.Plaat.new(vlam, -20, -31), 0, 0], [Art.bak(boven), 0, 0]]
	if k == 3: lijst.append([Teken.vel(["...aa.", ".aabba", "abbbba", ".abba.", "..aa..", "...a.."], {"a": Palet.STEEN[3], "b": Palet.STEEN[2]}, -3, 0), -14, -44])
	else: lijst.append([Teken.vel([["..a.", ".ab.", "..b."], [".a..", "..b.", ".ab."], ["a..a", ".bb.", "..a."]][k], {"a": Palet.STEEN[1], "b": Palet.STEEN[2]}, -2, 0), -13 + k, -42 - k * 2])
	lijst.append([Teken.vel(["ooooooooooo..", "ozzzzzzzzzoo.", "ozwwzwwwzzoe.", "ozzzzzzzzzoe.", "ozwwwzwwzzoe.", "ozzzzzzzzzoe.", "ozwzwwwwzzoe.", "ozzzzzzzzzoe.", "ooooooooooo..", ".e.......e..."],
		{"o": HOUT[2], "z": Color("#5F7F7C"), "w": WIT[0], "e": HOUT[4]}, 0, 0), -15, 4])
	return O.samen(lijst)

# ------------------------------------------------------------------ kleden

## Het rode kleed met franje; er loopt een golfje doorheen (beeld 1 tot 3). In de winter ligt er glad blauw ijs over: een kleine ijsbaan met krassen.
static func kleed(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const B := 25
	const D := 21
	var r: Array = Palet.ROOD
	for x in B:
		for z in D:
			var rand := mini(mini(x, B - 1 - x), mini(z, D - 1 - z))
			var ruit := absi(x - B / 2) + absi(z - D / 2)
			var c: Color = r[2]
			if rand == 0: c = r[3]
			elif rand == 2: c = Palet.GEEL[1]
			elif rand > 3 and ruit % 8 == 0: c = Palet.PLEISTER[0]
			elif rand > 3 and ruit % 8 < 3: c = r[1]
			var y := 0
			if winter():
				var ijs := Vector2((x - 12.0) / 13.4, (z - 10.0) / 11.4).length() + (Ruis.vlek(x, z, 5.0, 3) - 0.5) * 0.16
				c = Palet.WATER[2].lerp(c, 0.14) if ijs < 0.94 else S[0]
				if ijs < 0.94:
					var kras := absf(Vector2(x - 6.0, z + 5.0).length() - 14.0) < 0.6 or absf(Vector2(x - 20.0, z - 24.0).length() - 15.0) < 0.6
					if kras: c = S[0]
					elif posmod(x - z + k * 3, 12) < 2 and Ruis.vlek(x, z, 4.0, 8) > 0.4: c = Palet.WATER[0]
					elif ijs > 0.84: c = Palet.WATER[4]
			elif k > 0 and absi(x - [0, 5, 12, 19][k]) < 3: y = 2 - absi(x - [0, 5, 12, 19][k])
			for h in y + 1: v.append({"x": x - 12, "y": h, "z": z - 10, "k": c})
	if not winter(): for z in range(0, D, 2): for x in [-13, 13]: v.append({"x": x, "y": 0, "z": z - 10, "k": Palet.PLEISTER[0]})
	return v

static func kleed_blauw(_p := {}) -> Array:
	return load("res://voorwerpen/binnen.gd").kleed({"b": 20, "d": 18, "rij": Palet.BLAUW, "patroon": "ruit"})

static func mat(_p := {}) -> Array:
	var v: Array = []
	for x in range(-9, 9):
		for z in range(-5, 6):
			var rand := mini(mini(x + 9, 8 - x), mini(z + 5, 5 - z))
			v.append({"x": x, "y": 0, "z": z, "k": HOUT[4] if rand == 0 else (HOUT[2] if (x + z) & 1 else HOUT[1])})
	for q in [[-2, 2], [-1, 1], [0, 1], [1, 2], [-1, 2], [0, 2], [-3, -1], [-1, -2], [1, -2], [3, -1], [-1, 3], [0, 3]]: v.append({"x": q[0], "y": 0, "z": q[1], "k": Palet.ROOD[3]})
	if winter(): for q in v: if Ruis.vlek(q["x"], q["z"], 5.0, 6) > 0.5: q["k"] = S[0]
	return v

# ------------------------------------------------------------------ de put

## De put als boekenkast: om de rand twee planken vol boeken, erbovenop een plant, een stapel en een kopje. 0 de emmer hangt, 1 zakt, 2 plons,
## 3 er komt iets paars boven, 4 en 5 de inktvis leest een nat boek, 6 hij houdt een ander boek omhoog.
static func boekenput(p := {}):
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 12.6, 1, Palet.STEEN[2])
	for x in range(-12, 13):
		for z in range(-12, 13):
			var d := Vector2(x, z).length()
			if d > 11.3: continue
			var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
			if d < 6.0:
				Vorm.bx(v, x, 6, z, 1, 1, 1, Palet.WATER[4] if (x + z * 2 + 40) % 9 > 1 else Palet.WATER[2])
				continue
			if d < 8.0:
				for y in range(1, 15): v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[0 if y == 14 else (3 if y % 4 == 3 else 2)]})
				continue
			var stijl := fposmod(a + 3.0, 45.0) < 7.0
			for y in range(1, 15):
				if y in [1, 7, 14]: v.append({"x": x, "y": y, "z": z, "k": HOUT[1 if y == 14 else 2]})
				elif stijl: v.append({"x": x, "y": y, "z": z, "k": HOUT[3]})
				elif d < 9.0: v.append({"x": x, "y": y, "z": z, "k": HOUT[5]})
				elif d < 10.5:
					var nr := int(a / 11.0)
					var laag := 0 if y < 7 else 1
					var r := Ruis.heel(nr, laag, 4)
					if r % 8 == 0 or y - [2, 8][laag] >= 3 + r / 8 % 3: continue
					var rij: Array = [Palet.ROOD, Palet.BLAUW, Palet.GEEL, Palet.MINT, Palet.LILA, Palet.ROZE, Palet.HERFST][r / 32 % 7]
					v.append({"x": x, "y": y, "z": z, "k": rij[1] if y - [2, 8][laag] == 1 and r % 3 == 0 else rij[3 if (nr & 1) else 2]})
	# erbovenop
	Vorm.cil(v, 9, 15, -2, 2.0, 3, Palet.HERFST[3], 2.4)
	for q in [[9, 20, -2, 2.8], [11, 19, -1, 1.8], [8, 22, -3, 1.8], [10, 19, -4, 1.6]]: Vorm.loof(v, q[0], q[1], q[2], q[3], q[3], q[3], Palet.NAALD, {"zaad": 3})
	for q in [[0, 0, Palet.BLAUW], [1, 1, Palet.ROOD], [0, 2, Palet.GEEL]]:
		Vorm.bx(v, -4 + q[0], 15 + q[1] * 2, 7, 6, 2, 4, q[2][2])
		Vorm.verf(v, -3 + q[0], 0 + q[0] + 1, 15 + q[1] * 2, 15 + q[1] * 2, 10, 10, WIT[0])
	Vorm.cil(v, 7, 15, 7, 1.5, 2, WIT[0])
	Vorm.bx(v, 7, 16, 7, 1, 1, 1, HOUT[4])
	for q in [[-8, -1], [7, -1], [-1, -8], [-1, 6]]: Vorm.bx(v, q[0], 14, q[1], 2, 15, 2, HOUT[3])
	Vorm.bx(v, -7, 26, -1, 15, 2, 2, HOUT[4])
	for j in 12:
		var r := 12.2 - j * 1.0
		for x in range(-13, 14):
			for z in range(-13, 14):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.6: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j / 2 % 2) * 12.0
				var naad := fposmod(a, 24.0) < 3.0 or (j % 2 == 0 and d > r - 0.6)
				Vorm.bx(v, x, 28 + j, z, 1, 1, 1, Palet.DAKPAN[3] if naad else Palet.DAKPAN[1 if Ruis.heel(int(a / 24.0), j / 2, 4) % 4 == 0 else 2])
	Vorm.cil(v, 0, 40, 0, 1.3, 1, Palet.GEEL[3])
	var y0: int = [18, 10, 8, 18, 18, 18, 18][k]
	Vorm.bx(v, 0, y0 + 4, 0, 1, maxi(1, 26 - y0 - 4), 1, Palet.ZAND[3])
	if k == 2: for q in [[4, 14, 4], [6, 16, 4], [4, 17, 6], [5, 19, 3], [3, 18, 6], [5, 14, 5]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, Palet.WATER[0])
	if k in [1, 2]: return v
	Vorm.cil(v, 0, y0 - 1, 0, 3.0, 5, HOUT[2])
	Vorm.cil(v, 0, y0 + 1, 0, 3.2, 1, Palet.STEEN[3])
	if k == 3:
		Vorm.ell(v, 4, 15, 4, 4.2, 4.0, 4.2, Palet.LILA[2], {"e": 2.4, "ymin": 14})
		for q in [[8, 4], [4, 8]]: Vorm.bx(v, q[0], 15, q[1], 1, 2, 1, OOG)
	if k > 3:
		Vorm.ell(v, 6, 20, 6, 4.6, 5.2, 4.6, Palet.LILA[2], {"e": 2.4, "ymin": 15})
		O._ogen(v, 11, 6, 3, 19, 4, 1)
		for q in [[11, 3], [3, 11]]: Vorm.bx(v, q[0], 13, q[1], 2, 4, 2, Palet.LILA[3])
		if k < 6:                                                                  # een open boek; er valt een druppel af
			for q in [[13, 6], [6, 13]]: Vorm.ell(v, q[0], 13, q[1], 1.8, 2.0, 1.8, Palet.LILA[3])
			var boek := O.leeg_beeld(34, 24)
			for x in range(2, 32):
				var m := absi(x - 17)
				var top := 5 - m / 3 + (2 if m < 2 else 0)
				for y in range(top, top + 14):
					var c: Color = Palet.BLAUW[2] if x > 17 else Palet.BLAUW[3]
					if y < top + 2: c = WIT[0 if y == top else 2]
					elif m < 2 or x in [2, 31] or y == top + 13: c = Palet.BLAUW[4]
					elif x > 21 and x < 28 and y > top + 5 and y < top + 9 and (x + y) % 2: c = Palet.GEEL[1]
					O.stip(boek, x, y, c)
			boek = O.omlijn(boek, HOUT[5])
			for y in 3: O.stip(boek, 29 - k % 2 * 2, 18 + y + (k - 4) * 2, Palet.WATER[3])
			return O.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(boek, -17, -15), 0, 0]])
		else:
			for i in 8:                                                          # het boek naast zijn kop, met de put op de kaft
				Vorm.bx(v, 14, 16, 5 - i, 2, 11, 1, Palet.BLAUW[4] if i in [0, 7] else Palet.BLAUW[2])
				if i in [2, 3, 4, 5]: Vorm.bx(v, 16, 18, 5 - i, 1, 4, 1, WIT[1] if i in [2, 5] else Palet.STEEN[2])
				if i in [1, 2, 3, 4, 5, 6]: Vorm.bx(v, 16, 23, 5 - i, 1, 1, 1, Palet.ROOD[2])
				if i in [2, 3, 4, 5]: Vorm.bx(v, 16, 24, 5 - i, 1, 1, 1, Palet.ROOD[2])
			Vorm.tak(v, Vector3(11, 15, 5), Vector3(15, 18, 4), 0.9, Palet.LILA[3])
			Vorm.tak(v, Vector3(4, 15, 11), Vector3(3, 24, 15), 0.9, Palet.LILA[3])
	return v

## De gouden haan, getekend: hij zit op zijn stang en heeft een blauwe bontmuts op. 0 hij slaapt, 1 een oog op een kier, 2 wakker, 3 er valt een
## roze lampenkap, 4 en 5 de kap zit over zijn kop en wiebelt. Hij kijkt naar links voor, naar het plein.
static func haan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g: Array = Palet.GEEL
	var img := O.leeg_beeld(60, 74)
	var goud := [g[1], g[2], g[3]]
	for i in 4:                                                                   # de staart: vier veren in een boog
		for j in 14:
			var t := j / 13.0
			var a := -0.30 - i * 0.36
			var q := Vector2(38, 52) + Vector2(cos(a), sin(a)) * t * (20.0 - i * 0.6) + Vector2(3.0 * sin(t * PI), t * t * (7.0 - i * 1.4))
			O.bol(img, q.x, q.y, 2.9 - t * 0.7, 2.7 - t * 0.6, [g[2], g[3], g[4]] if i % 2 else goud)
	O.bol(img, 28, 55, 12, 9.4, goud)                                              # het lijf en de hals
	for j in 7: O.bol(img, 21.0 - j * 0.5, 51.0 - j * 2.0, 6.6 - j * 0.2, 5.0, goud)
	O.bol(img, 31, 55, 7.0, 4.6, [g[2], g[3], g[4]])                               # de vleugel
	O.bol(img, 18, 35, 7.6, 7.2, [g[0], g[1], g[2]])                               # de kop
	for q in [[9, 35], [8, 36], [9, 36], [7, 37], [8, 37], [9, 37], [10, 36], [10, 35], [10, 37], [9, 38], [10, 38]]: O.stip(img, q[0], q[1], Palet.HERFST[3])
	for q in [[11, 41], [12, 41], [13, 41], [11, 42], [12, 42], [13, 42], [14, 42], [11, 43], [12, 43], [13, 43], [12, 44], [13, 44], [12, 45], [14, 43]]: O.stip(img, q[0], q[1], Palet.ROOD[2])
	for q in ([[0, 1], [1, 2], [2, 2], [3, 1]] if k == 0 else ([[0, 1], [1, 1], [2, 1], [1, 2], [2, 2]] if k == 1 else [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [0, 2], [1, 2], [2, 2], [1, -1]])):
		O.stip(img, 14 + q[0], 34 + q[1], OOG)
	if k >= 2: O.stip(img, 14, 33 + 1, WIT[0])
	O.stip(img, 19, 39, Palet.ROZE[2])
	O.stip(img, 20, 39, Palet.ROZE[2])
	for x in range(6, 52): for y in 3: O.stip(img, x, 66 + y - (x - 28) / 9, [g[2], g[3], g[4]][y])        # de stang en zijn poten
	for x in [25, 31]: for y in 4: for a in 2: O.stip(img, x + a, 63 + y, Palet.HERFST[3])
	for y in 6: for a in 3: O.stip(img, 28 + a, 68 + y, g[3 if a else 2])
	# de bontmuts: een blauwe kap met sterretjes, een klep van bont, en de oorflap aan onze kant met een kwastje
	var bl: Array = [Palet.BLAUW[1], Palet.BLAUW[2], Palet.BLAUW[3]]
	var bo: Array = [Bontmuts.BONT[1], Bontmuts.BONT[1], Bontmuts.BONT[2]]
	O.bol(img, 19, 25.5, 8.8, 7.4, bl)
	for q in [[15, 22], [20, 20], [23, 24]]: for a in 2: for c in 2: O.stip(img, q[0] + a, q[1] + c, g[1])
	for y in 4: O.stip(img, 25, 47 + y, bl[2])
	O.bol(img, 25.4, 51.5, 2.0, 2.4, bl)
	O.bol(img, 25.4, 40, 4.4, 8.0, [Bontmuts.BONT[3], Bontmuts.BONT[3], Bontmuts.BONT[3]])
	O.bol(img, 25.4, 39.6, 3.5, 7.2, bo)
	for j in 6: O.bol(img, 11.0 + j * 3.2, 30.4 - absf(j - 2.5) * 0.2, 2.6, 3.0, bo)
	img = O.omlijn(img, HOUT[5])
	if k >= 3:
		var kap := O.leeg_beeld(60, 74)
		var top: int = [0, 17, 17][k - 3]
		for y in 24:
			var half := 9.0 + y * 0.42
			for x in range(-20, 21):
				if absf(x) > half: continue
				var c: Color = Palet.ROZE[2] if posmod(int(x * 9.0 / half) + 40, 5) == 0 else Palet.ROZE[1]
				if x > half * 0.35: c = c.lerp(Palet.ROZE[0], 0.5)
				if y < 2 or y > 20: c = Palet.ROZE[3]
				if y > 21 and posmod(x, 3) == 0: continue
				O.stip(kap, 21 + x + ((12 - y) / 5 if k == 5 else 0), top + y + (x / 8 if k == 5 else 0), c)
		img.blend_rect(O.omlijn(kap, HOUT[5]), Rect2i(0, 0, 60, 74), Vector2i.ZERO)
	return Art.Plaat.new(img, -29, -73)

# ------------------------------------------------------------------ de bank en de lamp

## De bank met de rozen: twee kussens, ronde armen, een golvende rug. 0 rust, 1 ingedeukt, 2 hij veert op, 3 en 4 een veer springt eruit met een sok erop.
## In de winter is het een sneeuwbank: de rozen kijken er nog onderuit.
static func bank(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var stof := func(a: int, c: int, d := 0) -> Color:
		var q := _roosje(a, c, Palet.MINT[1], Palet.ROZE[2], Palet.ROOD[3], Palet.MINT[4])
		return q if d == 0 else q.lerp(Palet.MINT[4], 0.22 * d)
	for q in [[-17, -6], [15, -6], [-17, 5], [15, 5]]: Vorm.bx(v, q[0], 0, q[1], 2, 3, 2, HOUT[4])
	for x in range(-15, 15):                                                      # de rug, met twee bogen
		var top := 21 + roundi(2.4 * absf(sin((x + 15) / 30.0 * TAU)))
		for y in range(4, top):
			for z in range(-8, -3):
				if y == top - 1 and z in [-8, -4]: continue
				v.append({"x": x, "y": y, "z": z, "k": stof.call(x, y if z < -4 else y + 3)})
	Vorm.verf(v, 0, 0, 6, 26, -4, -4, Palet.MINT[3])
	for x in range(-15, 15):                                                      # de onderkant, met een plooirand
		for y in range(2, 8):
			for z in range(-4, 8): if z > 5 or y > 6: v.append({"x": x, "y": y, "z": z, "k": Palet.MINT[3] if y < 4 and posmod(x, 4) == 0 else (Palet.MINT[2] if y < 4 else stof.call(x, y + 1, 1))})
	var deuk: int = [0, -2, 2, 0, 0][k]
	for kant in 2:                                                                # de zitkussens
		for x in range(-15 + kant * 15, kant * 15):
			for z in range(-3, 9):
				var rand := x in [-15 + kant * 15, kant * 15 - 1] or z in [8]
				var h := 11 + (deuk if not rand or deuk > 0 else 0)
				for y in range(8, h):
					if rand and y == h - 1 and (z == 8): continue
					v.append({"x": x, "y": y, "z": z, "k": Palet.MINT[3] if rand and x in [-1, 0] else stof.call(x, z + 2 if y == h - 1 else y)})
	for x0 in [-20, 15]:                                                          # ronde armen
		for x in range(x0, x0 + 5):
			for y in range(3, 16):
				for z in range(-7, 9):
					var m := Vector2(x - x0 - 2.0, maxf(0.0, y - 12.6))
					if y > 12 and m.length() > 2.7: continue
					if y > 11 and z == 8 and m.length() > 2.0: continue
					v.append({"x": x, "y": y, "z": z, "k": stof.call(z + 3 if x in [x0, x0 + 4] else x, y + (z if y > 13 else 0))})
		for x in range(x0 + 1, x0 + 4): for y in range(11, 14): Vorm.verf(v, x, x, y, y, 8, 8, Palet.MINT[3] if (x + y) & 1 else Palet.MINT[2])
	# twee losse kussens
	var hop := 3 if k == 2 else 0
	Vorm.ell(v, -10, 15 + hop, -1.6, 4.4, 4.6, 1.8, Palet.GEEL[2], {"e": 3.0})
	Vorm.ell(v, 10, 15 + hop, -1.6, 4.4, 4.6, 1.8, Palet.LILA[2], {"e": 3.0})
	Vorm.verf(v, -11, -9, 14 + hop, 16 + hop, 0, 1, Palet.GEEL[0])
	Vorm.verf(v, 9, 11, 14 + hop, 16 + hop, 0, 1, Palet.LILA[0])
	if winter(): _sneeuwbank(v)
	if k >= 3:                                                                    # de veer
		var hoog := 13 if k == 4 else 8
		for i in hoog * 4:
			var a := i * 0.62
			Vorm.bx(v, 1 + roundi(cos(a) * 2.2), 11 + i / 4, 4 + roundi(sin(a) * 2.2), 1, 1, 1, Palet.STEEN[3 if sin(a) > 0 else 5])
		var y := 11 + hoog
		Vorm.bx(v, 0, y, 3, 3, 7, 3, Palet.BLAUW[3])
		Vorm.bx(v, 0, y, 3, 7, 3, 3, Palet.BLAUW[3])
		for q in [[y + 6, 0], [y + 3, 0]]: Vorm.verf(v, 0, 2, q[0], q[0], 3, 5, Palet.GEEL[1])
		Vorm.verf(v, 6, 6, y, y + 2, 3, 5, Palet.GEEL[1])
	return v

static func _sneeuwbank(v: Array) -> void:
	var top := {}
	for q in v:
		var s := Vector2i(q["x"], q["z"])
		if q["y"] > top.get(s, -99): top[s] = int(q["y"])
	for s: Vector2i in top:
		var zit: bool = s.y > -4 and s.x > -15 and s.x < 15
		var h := 2 + int(Ruis.vlek(s.x, s.y, 5.0, 4) > 0.5)
		if zit:                                                                  # een kussen sneeuw op elk zitkussen; eromheen blijft de bank mint
			var m := Vector2((s.x + 8.0 if s.x < 0 else s.x - 7.0) / 6.4, (s.y - 2.0) / 5.4).length() + (Ruis.vlek(s.x, s.y, 4.0, 4) - 0.5) * 0.34
			if m > 1.0: continue
			h = 1 + int(m < 0.8) + int(m < 0.5)
		if s.x in [-20, 19] or s.y in [-8, 8]: h -= 1
		for y in h: v.append({"x": s.x, "y": top[s] + 1 + y, "z": s.y, "k": S[0 if y == h - 1 else 1]})
	for x in range(-20, 20):                                                      # sneeuw hangt over de voorkant
		var arm := x < -15 or x > 14
		var van := 15 if arm else 13
		for y in (3 if arm else 0) + (Ruis.heel(x >> 1, 2, 6) % 3 if arm else 0): v.append({"x": x, "y": van - y, "z": 9, "k": S[0 if y < 2 else 1]})
	O.bult(v, -17, 0, 9, 5, 3, 3, 3)
	O.bult(v, 17, 0, 9, 4, 3, 3, 5)

## De staande lamp met franje. 0 uit, 1 aan, 2 aan met een slaperige maan op de kap. Brandt hij, dan hangt er een zachte schijn om de kap.
static func lamp(p := {}):
	var k: int = p.get("beeld", 0)
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.0, 1, HOUT[4])
	Vorm.cil(v, 0, 1, 0, 2.4, 1, HOUT[3])
	Vorm.bx(v, 0, 2, 0, 1, 20, 1, HOUT[3])
	for y in [6, 7, 13]: Vorm.cil(v, 0, y, 0, 1.0, 1, Palet.GEEL[3])
	for y in 11:
		var n := v.size()
		Vorm.cil(v, 0, 21 + y, 0, 7.2 - y * 0.40, 1, Palet.ROZE[0] if k == 0 else (Palet.LICHT_D if y < 3 else Palet.LICHT))
		for i in range(n, v.size()):
			if k == 0 and posmod(roundi(rad_to_deg(Vector2(v[i]["x"], v[i]["z"]).angle()) / 20.0), 3) == 0: v[i]["k"] = Palet.ROZE[1]
			if y == 10 or y == 0: v[i]["k"] = Palet.ROZE[3]
	for i in 22:
		var h := TAU * i / 22.0
		Vorm.bx(v, roundi(cos(h) * 6.8), 19 + (i & 1), roundi(sin(h) * 6.8), 1, 2 - (i & 1), 1, Palet.ROZE[2] if i % 3 else Palet.ROZE[4])
	Vorm.bx(v, 0, 32, 0, 1, 2, 1, Palet.GEEL[3])
	if winter(): for y in 2: Vorm.cil(v, 0, 32 + y, 0, 3.4 - y * 1.2, 1, S[y ^ 1])
	if k == 0: return v
	var schijn := O.leeg_beeld(72, 60)
	for y in 60:
		for x in 72:
			var d := Vector2((x - 36) / 36.0, (y - 30) / 30.0).length()
			if d < 1.0: schijn.set_pixel(x, y, Color(1.0, 0.93, 0.62, 0.46 if d < 0.74 else 0.22))
	var lijst: Array = [[Art.Plaat.new(schijn, -36, -82), 0, 0], [Art.bak(v), 0, 0]]
	if k == 2:
		var maan := O.leeg_beeld(18, 18)
		for y in 18:
			for x in 18:
				if Vector2(x - 8, y - 8).length() < 7.6 and Vector2(x - 12.4, y - 6.4).length() > 5.8: O.stip(maan, x, y, Palet.BLAUW[3 if x > 2 else 4])
		for q in [[3, 7], [4, 8], [5, 7]]: O.stip(maan, q[0], q[1], WIT[0])
		O.stip(maan, 6, 11, Palet.ROZE[2])
		lijst.append([Art.Plaat.new(maan, -8, -61), 0, 0])
	return O.samen(lijst)

# ------------------------------------------------------------------ de kapstok

## De hoedenkraam als kapstok: hoeden aan haken, een jas en een das, laarzen onder de bank, en het kaartje.
static func kapstok(_p := {}) -> Array:
	var v: Array = []
	for x in [-14, 13]: Vorm.bx(v, x, 0, 0, 2, 31, 2, HOUT[4])
	Vorm.bx(v, -12, 9, 0, 25, 20, 1, HOUT[2])
	for x in range(-12, 13, 5): Vorm.verf(v, x, x, 9, 28, 0, 0, HOUT[3])
	Vorm.bx(v, -13, 25, 1, 27, 2, 1, HOUT[4])
	for x in [-10, -4, 2, 8]: Vorm.bx(v, x, 24, 2, 1, 2, 2, Palet.GEEL[3])
	for z in range(-1, 8):                                                        # een smal stuk van het groene doek
		var y := 32 - z / 3
		for x in range(-15, 16):
			var kl: Color = Palet.MINT[2] if posmod(x + 15, 8) < 4 else WIT[0]
			Vorm.bx(v, x, y, z, 1, 1, 1, kl)
			if z == 7: Vorm.bx(v, x, y - 2 + int(posmod(x + 15, 4) in [0, 3]), z, 1, 2 - int(posmod(x + 15, 4) in [0, 3]), 1, kl)
	# aan de haken: een zonnehoed, een jas, een das, een hoge hoed
	for x in range(-4, 5):
		for y in range(-4, 5):
			var d := Vector2(x, y).length()
			if d < 4.5: Vorm.bx(v, -9 + x, 20 + y, 2, 1, 1, 1 if d > 2.6 else 3, Palet.ROZE[2] if d > 2.6 or d < 1.8 else WIT[0])
	Vorm.bx(v, -5, 11, 1, 6, 13, 3, Palet.GEEL[2])
	Vorm.bx(v, -7, 14, 1, 2, 9, 2, Palet.GEEL[3])
	Vorm.bx(v, 1, 14, 1, 2, 9, 2, Palet.GEEL[3])
	for y in [13, 16, 19]: Vorm.bx(v, -2, y, 4, 1, 1, 1, WIT[0])
	Vorm.bx(v, -4, 23, 2, 4, 2, 2, Palet.GEEL[1])
	Vorm.bx(v, 4, 12, 2, 3, 13, 1, Palet.ROOD[2])
	for y in [13, 16, 19]: Vorm.verf(v, 4, 6, y, y, 2, 2, WIT[0])
	Vorm.bx(v, 8, 16, 2, 5, 8, 4, Palet.LILA[3])
	Vorm.bx(v, 7, 15, 1, 7, 1, 6, Palet.LILA[4])
	Vorm.verf(v, 8, 12, 17, 17, 2, 5, Palet.GEEL[2])
	# de bank met laarzen eronder en het kaartje erop
	Vorm.bx(v, -13, 8, 1, 27, 1, 8, HOUT[1])
	for x in [-12, 12]: Vorm.bx(v, x, 0, 7, 1, 8, 1, HOUT[4])
	var i := 0
	for q: Array in [[-9, Palet.ROOD], [-1, Palet.GEEL], [7, Palet.BLAUW]]:
		for dx in [0, 3]:
			Vorm.bx(v, q[0] + dx, 0, 3, 2, 5, 2, q[1][2])
			Vorm.bx(v, q[0] + dx, 0, 5, 2, 2, 2, q[1][3])
		i += 1
	O._hoed(v, -9, 9, 5, "bol")
	Vorm.bx(v, 1, 9, 7, 10, 7, 1, WIT[0])
	for q in [[2, 13, 7], [2, 11, 5]]: Vorm.bx(v, q[0], q[1], 8, q[2], 1, 1, WIT[4])
	return v

# ------------------------------------------------------------------ het tentje

## Een klein rood tentje met witte banen, open naar +x. 0 dicht, 1 op een kier, 2 open: een kussen en een lampje.
static func tent(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var r: Array = Palet.ROOD
	const H := 19
	for y in H:
		var half := roundi((H - 1 - y) * 0.60) + 1
		for x in range(-12, 11):
			for z in [-half, half]:
				var c: Color = r[2] if posmod(x + 12, 8) < 5 else WIT[0]
				if y < 2: c = r[3]
				Vorm.bx(v, x, y, z if z > 0 else z - 1, 1, 1, 2, c)
		var gat := half * [0.0, 0.34, 0.70][k] as float
		for z in range(-half + 1, half):
			var open := k > 0 and absf(z) < gat and y < 14
			if open: Vorm.bx(v, 4, y, z, 1, 1, 1, Color("#7A5560") if y > 1 else HOUT[2])
			else: Vorm.bx(v, 9, y, z, 1, 1, 1, r[3] if z == 0 or y < 2 else r[1])
			if k > 0 and not open and absf(z) < gat + 1.6 and y < 14: Vorm.bx(v, 10, y, z, 2, 1, 1, r[0])
	Vorm.bx(v, -13, H, -1, 26, 1, 2, HOUT[3])
	if k == 2:
		Vorm.ell(v, 6, 2, 2, 2.4, 2.0, 3.6, Palet.BLAUW[2], {"e": 2.8, "ymin": 0})
		Vorm.ell(v, 6, 9, 0, 1.4, 1.8, 1.4, Palet.LICHT_D)
	Vorm.bx(v, 11, H + 1, -1, 1, 11, 1, HOUT[3])
	Vorm.ell(v, 11, H + 12, -1, 1.0, 1.0, 1.0, Palet.GEEL[2])
	for q in [[11, 15], [-13, 15]]: Vorm.bx(v, q[0], 0, q[1], 1, 2, 1, HOUT[4])
	if winter(): _tentsneeuw(v, H)
	return v

static func _tentsneeuw(v: Array, hoog: int) -> void:
	for y in range(4, hoog + 1):
		var half := roundi((hoog - 1 - y) * 0.60) + 1
		for x in range(-13, 12):
			var rand := 13.0 + 1.6 * sin(x * 0.7) + 2.6 * Ruis.punt(x >> 1, 2, 5)          # onderaan blijft het rood met wit
			if y < rand: continue
			for z in [-half - 2, half + 2]: v.append({"x": x, "y": y, "z": z, "k": S[0 if y > rand + 1 else 2]})
	for x in range(-13, 12): Vorm.bx(v, x, hoog + 1, -1, 1, 1 + int(Ruis.vlek(x, 1, 4.0, 3) > 0.4), 2, S[0])

## Het vlaggetje boven de tent, vier beeldjes.
static func tentvlag(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var rijen: Array = [["gg......", "gggg....", "gGggggg.", "gGGggggg", "GGGGG...", "GG......"], ["ggg.....", "ggggg...", "gGGggggg", "gGGGggg.", "GGG.....", "G......."],
		["gggg....", "gggggg..", "GGgggggg", "gGGG....", "GGG.....", "G......."], ["ggg.....", "ggggg...", "gGggggg.", "gGGgggg.", "GGGG....", "G......."]][k]
	return Teken.vel(rijen, {"g": Palet.GEEL[2], "G": Palet.GEEL[3]}, 25, 10 - 62)

## Het tentje waar het altijd sneeuwt: een wolkje erboven, sneeuw op het doek. Voor als Vries hier woont. muts: zijn gele bontmuts ligt al in de opening.
static func sneeuwtent(p := {}) -> Art.Plaat:
	var v := tent({"beeld": 2})
	if not winter(): _tentsneeuw(v, 19)
	O.bult(v, 13, 0, 5, 6, 6, 3, 4)
	O.bult(v, 2, 0, 15, 8, 4, 3, 6)
	if p.get("muts", false):
		Bontmuts.zet(v, 16, 6, 2, 0.25, [Palet.GEEL[2], Palet.GEEL[3]], {"lang": 0.5})
	return O.samen([[Art.bak(v), 0, 0], [O.sneeuwwolk({"beeld": p.get("beeld", 0), "b": 44, "val": 46}), 0, -86]])

# ------------------------------------------------------------------ de rode draad

const _LUCHT := [Vector2(246, 60), Vector2(203, 239), Vector2(178, 227), Vector2(145, 211)]

static func _lijn(img: Image, van: Vector2, a: Vector2, b: Vector2, zak: float, tril := 0.0) -> void:
	var n := int(a.distance_to(b)) * 2 + 2
	for i in n + 1:
		var t := float(i) / n
		var q := a.lerp(b, t) + Vector2(sin(t * 22.0) * tril * sin(t * PI), 4.0 * zak * t * (1.0 - t)) - van
		O.stip(img, roundi(q.x), roundi(q.y), Palet.ROOD[2])
		O.stip(img, roundi(q.x) + 1, roundi(q.y), Palet.ROOD[2])
		if absf(b.x - a.x) >= absf(b.y - a.y): O.stip(img, roundi(q.x), roundi(q.y) + 1, Palet.ROOD[3])

## Van het dak van de post, in een boog over de rug van de bank, naar de grond. beeld 1 en 2: er trekt iemand aan.
static func draad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := O.leeg_beeld(130, 220)
	var van := Vector2(135, 50)
	var hangt := [_LUCHT[0], _LUCHT[0], Vector2(249, 100), Vector2(246, 146), Vector2(236, 194), Vector2(221, 226), _LUCHT[1], Vector2(188, 240)]      # losjes: eerst recht omlaag, dan in een boog naar de lamp
	if k > 0: for i in range(2, 6): hangt[i] += Vector2([0, -3, -7][k], [0, -2, -5][k])
	var vorige: Vector2 = hangt[1]
	for i in range(1, 6):
		for j in range(1, 9):
			var q: Vector2 = hangt[i].cubic_interpolate(hangt[i + 1], hangt[i - 1], hangt[i + 2], j / 8.0)
			_lijn(img, van, vorige, q, 0.0)
			vorige = q
	var h := Vector2i(_LUCHT[0] - van)                                              # de haak onder de dakrand, met een lus en twee eindjes
	for q in ["..kkkk..", ".khhhhk.", ".khhhhk.", "..krrk..", ".rrRRrr.", ".rR..Rr.", "..rrrr..", "..r..r..", ".r...R.."].size():
		var rij: String = ["..kkkk..", ".khhhhk.", ".khhhhk.", "..krrk..", ".rrRRrr.", ".rR..Rr.", "..rrrr..", "..r..r..", ".r...R.."][q]
		for x in 8: if rij[x] != ".": O.stip(img, h.x - 4 + x, h.y - 6 + q, {"k": HOUT[5], "h": HOUT[2], "r": Palet.ROOD[2], "R": Palet.ROOD[3]}[rij[x]])
	_lijn(img, van, _LUCHT[1], _LUCHT[2], [2.0, -2.0, 0.0][k])
	_lijn(img, van, _LUCHT[2], _LUCHT[3], [4.0, -3.0, 0.0][k])
	return Art.Plaat.new(img, 135 - 158, 50 - 278)

## Over de grond: van de bank langs de put de weg naar het kasteel op. Voetpunt = voxel (0, 0), pixel (130, 104).
static func draad_grond(_p := {}) -> Art.Plaat:
	var img := O.leeg_beeld(80, 170)
	var van := Vector2(90, 90)
	var punten := [Vector2(146, 246), Vector2(140, 238), Vector2(132, 226), Vector2(124, 208), Vector2(130, 192), Vector2(128, 174), Vector2(118, 158), Vector2(122, 142), Vector2(134, 128), Vector2(132, 114), Vector2(136, 103)]
	for i in punten.size() - 1:
		var a: Vector2 = punten[maxi(0, i - 1)]
		var d: Vector2 = punten[mini(punten.size() - 1, i + 2)]
		var vorige: Vector2 = punten[i]
		for j in range(1, 9):
			var q: Vector2 = punten[i].cubic_interpolate(punten[i + 1], a, d, j / 8.0)
			_lijn(img, van, vorige, q, 0.0)
			vorige = q
	return Art.Plaat.new(img, 90 - 130, 90 - 104)

# ------------------------------------------------------------------ de slee van het dak

## De slee met Wolle achterop komt (Komma en jij zitten er zelf voor: de stap `zit` in het script)
## over het dak van de post: 0 over de nok, 1 door de lucht, 2 plof op de bank, 3 Wolle zwaait.
## Voetpunt = dat van de bank, pixel (158, 278).
static func sleerit(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	var m: Vector2i = [Vector2i(214, 66), Vector2i(196, 150), Vector2i(154, 252), Vector2i(154, 252)][k] - Vector2i(158, 278)
	var wolle := O._dier("schaap", ["schrikA", "schrikB", "schrikA", "wuifA"][k], 3)
	var lijst: Array = []
	var slee: Array = []
	for q in load("res://voorwerpen/afl3.gd").tabel()["slee_klein"].call({"lang": 8}): slee.append({"x": -int(q["z"]), "y": q["y"], "z": q["x"], "k": q["k"]})
	var stuif: int = [18, 26, 46, 8][k]
	for i in stuif:
		var g := [["ww", "ws"], [".w.", "wws", ".s."], ["w"], [".ww.", "wwws", ".ss."]][i % 4] as Array
		var a := Ruis.punt(i, 1, 3 + k)
		var q := Vector2(20 + a * 34.0, -8.0 - a * (24.0 if k == 0 else 60.0) + (Ruis.punt(i, 2, 4) - 0.5) * 24.0)
		if k > 1: q = Vector2.from_angle(-PI * a) * Vector2(1.5, 0.9) * (18.0 + Ruis.punt(i, 2, 9) * 34.0) + Vector2(0, -2)
		lijst.append([Teken.vel(g, {"w": S[0], "s": S[3]}, 0, 0), m.x + roundi(q.x), m.y + roundi(q.y)])
	lijst.append([Art.bak(slee), m.x, m.y])
	lijst.append([wolle, m.x + 19, m.y - 17])
	return O.snij(O.samen(lijst))

# ------------------------------------------------------------------ het dier van sneeuw

## Het lijf, met zijn schaduw erbij: de achtergrond weet niet dat hij er komt.
static func lijf(p := {}) -> Art.Plaat:
	var img := O.leeg_beeld(84, 40)
	for y in 40:
		for x in 84:
			if Vector2((x - 38) / 38.0, (y - 20) / 17.0).length() < 1.0: img.set_pixel(x, y, Color(0.42, 0.54, 0.80, 0.62))
	return O.samen([[Art.Plaat.new(img, -46, -20), 0, 0], [Art.bak(O.dier_lijf(p)), 0, 0]])
