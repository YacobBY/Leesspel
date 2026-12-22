# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen voor buiten: hekken met een poort, muurtjes, trap, brievenbus, waslijn, fontein, tent, molenwieken en meer.
## Voetpunt in het midden op de grond, tenzij er iets anders bij staat. Lange dingen lopen langs x; "draai": 1 in p zet ze langs z.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const PROEF := [["hekpoort", {"beeld": 2}], ["muurtje", {"ruine": true, "hoog": 18, "lang": 24}], ["trap", {"soort": "hout"}], ["brievenbus", {"open": true, "post": true}],
	["fontein", {"beeld": 2}], ["vogelhuisje", {"beeld": 2}], ["bijenkast", {"beeld": 1}], ["vogelverschrikker", {"beeld": 1}], ["hooibaal", {"soort": "blok"}],
	["tent", {"open": true}], ["kampvuur", {"beeld": 1}], ["kampvuur", {"uit": true}], ["lantaarnpaal", {"aan": true}], ["molenwiek", {"beeld": 2, "lang": 18}], ["trap", {"draai": 1}]]
const HOUT: Array = Palet.HOUT
const INKT := Color("#5B4A55")

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["vlaggenmast"]

static func tabel() -> Dictionary:
	return {"hekpoort": hekpoort, "muurtje": muurtje, "trap": trap, "brievenbus": brievenbus, "waslijn": waslijn, "fontein": fontein,
		"vogelhuisje": vogelhuisje, "bijenkast": bijenkast, "bijenkorf": bijenkorf, "vogelverschrikker": vogelverschrikker, "hooibaal": hooibaal,
		"tent": tent, "kampvuur": kampvuur, "molenwiek": molenwiek, "lantaarnpaal": lantaarnpaal, "waterpomp": waterpomp, "picknicktafel": picknicktafel,
		"stapelhout": stapelhout, "vlaggenmast": vlaggenmast, "tuinbank": tuinbank}

## Poort in een hek, langs x, 26 breed. beeld 0 dicht, 1 half open, 2 open. wit (true), slot (false: geen slot).
static func hekpoort(p := {}) -> Array:
	var v: Array = []
	var rij: Array = Palet.WITHOUT if p.get("wit", false) else HOUT.slice(1)
	var b: int = p.get("beeld", 0)
	for x in [-13, 10]:
		Vorm.bx(v, x, 0, -1, 3, 17, 3, rij[2])
		Vorm.bx(v, x, 17, -1, 3, 1, 3, rij[0])
	var h: float = [0.0, 0.8, 1.45][b]
	for i in 20:
		var x := roundi(-10 + cos(h) * i)
		var z := roundi(sin(h) * i)
		var top := 11 + roundi(sin(PI * i / 19.0) * 3.0)
		if i % 4 != 3: Vorm.bx(v, x, 2, z, 1, top - 2, 1, rij[1])
		for y in [4, 10]: Vorm.bx(v, x, y, z, 1, 2, 1, rij[2])
	if p.get("slot", true) and b == 0:
		Vorm.bx(v, 7, 5, 1, 4, 4, 1, Palet.GEEL[3])
		Vorm.bx(v, 8, 6, 2, 1, 1, 1, INKT)
		Vorm.bx(v, 7, 9, 1, 1, 2, 1, Palet.STEEN[3])
		Vorm.bx(v, 10, 9, 1, 1, 2, 1, Palet.STEEN[3])
		Vorm.bx(v, 7, 11, 1, 4, 1, 1, Palet.STEEN[3])
	return v

## Gestapeld muurtje langs x. lang, hoog, diep, mos (true), ruine (true: afgebrokkelde bovenkant), rij (een rij uit Palet), zaad.
static func muurtje(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 30)
	var hoog: int = p.get("hoog", 9)
	var diep: int = p.get("diep", 6)
	var rij: Array = p.get("rij", Palet.STEEN)
	var zaad: int = p.get("zaad", 1)
	for x in lang:
		var top := hoog
		if p.get("ruine", false):
			var t := float(x) / lang
			top = int(hoog * (1.0 - 0.75 * t * t) + (Ruis.punt(x / 5, 1, zaad) - 0.5) * hoog * 0.4)
		for y in top:
			var laag := y / 4
			for z in diep:
				var voeg := y % 4 == 3 or posmod(x + laag * 3 + z * 0, 7) == 6
				var steen := Ruis.punt((x + laag * 3) / 7, laag * 7 + z / 6, zaad)
				var k: Color = rij[4] if voeg else rij[1 + int(steen * 2.4)]
				if voeg and y == top - 1: k = rij[2]
				if p.get("mos", true) and y >= top - 2 and Ruis.vlek(x, z + y, 5.0, zaad + 3) > 0.58: k = Palet.MOS[2 + (x + y) % 2]
				v.append({"x": x - lang / 2, "y": y, "z": z - diep / 2, "k": k})
	return v

## Trap die omhoog gaat naar achteren (-z). treden, breed, soort ("steen" of "hout"). Elke tree is 3 hoog en 5 diep.
static func trap(p := {}) -> Array:
	var v: Array = []
	var n: int = p.get("treden", 5)
	var b: int = p.get("breed", 18)
	var hout: bool = p.get("soort", "steen") == "hout"
	for i in n:
		var z := (n * 5) / 2 - (i + 1) * 5
		if hout:
			Vorm.bx(v, -b / 2, i * 3 + 2, z, b, 1, 6, HOUT[1])
			Vorm.bx(v, -b / 2 + 1, i * 3, z + 4, b - 2, 2, 1, HOUT[4])
			for x in [-b / 2, b / 2 - 2]: Vorm.bx(v, x, 0, z, 2, i * 3 + 2, 5, HOUT[3])
		else:
			for x in b:
				for zz in 5:
					for y in i * 3 + 3:
						if y < i * 3 and zz < 4 and x > 0 and x < b - 1: continue
						var k: Color = Palet.STEEN[1] if y == i * 3 + 2 else Palet.STEEN[3 if (x + i * 4) % 9 == 0 or y % 3 == 0 else 2]
						v.append({"x": x - b / 2, "y": y, "z": z + zz, "k": k})
	return v

## Rode brievenbus op een paal, kijkt naar rechts. open (true), post (true: er steekt een brief uit).
static func brievenbus(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.ROOD)
	Vorm.bx(v, -1, 0, -1, 3, 11, 3, HOUT[3])
	for x in range(-7, 7):
		for z in range(-5, 6):
			for y in 10:
				if y > 4 and Vector2(z, y - 4).length() > 5.4: continue
				v.append({"x": x, "y": 11 + y, "z": z, "k": r[3] if x in [-7, 6] else (r[1] if y > 8 else r[2])})
	var open: bool = p.get("open", false)
	if open:
		Vorm.verf(v, 6, 6, 12, 19, -3, 3, Color("#5A3A40"))
		Vorm.bx(v, 7, 10, -4, 6, 1, 9, r[2])
	else:
		Vorm.bx(v, 7, 13, -3, 1, 6, 7, r[1])
		Vorm.bx(v, 8, 17, -1, 1, 1, 3, Palet.GEEL[2])
	if p.get("post", false): Vorm.bx(v, 4 if open else 6, 13, -2, 6, 4, 5, Palet.WITHOUT[0])
	Vorm.bx(v, -2, 15, 6, 1, 7, 1, Palet.STEEN[3])
	Vorm.bx(v, -1, 20, 6, 4, 3, 1, Palet.GEEL[2])
	return v

## Was aan de lijn, langs x. lang, beeld 0..3 (het wappert).
static func waslijn(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 44)
	var w: int = p.get("beeld", 0)
	for x in [-lang / 2, lang / 2 - 2]:
		Vorm.bx(v, x, 0, -1, 2, 26, 2, HOUT[3])
		Vorm.bx(v, x, 24, -4, 2, 2, 8, HOUT[2])
	var goed := [[4, 9, 11, Palet.BLAUW, "hemd"], [15, 4, 8, Palet.ROZE, "sok"], [20, 4, 8, Palet.ROZE, "sok"], [26, 12, 13, Palet.WITHOUT, "laken"]]
	for x in range(2, lang - 2):
		var zak := roundi(sin(PI * x / lang) * 2.4)
		Vorm.bx(v, x - lang / 2, 24 - zak, 0, 1, 1, 1, Palet.STEEN[1])
		for g in goed:
			var i: int = x - g[0]
			if i < 0 or i >= g[1]: continue
			for j in g[2]:
				if g[4] == "hemd" and (i < 2 or i > 6) and j > 3: continue
				if g[4] == "sok" and i > 1 and j < 6: continue
				var uit := roundi(sin((x + w * 5) * 0.32 + j * 0.2) * j * 0.16)
				var k: Color = g[3][1 if g[4] == "laken" else 2]
				if g[4] == "laken" and j in [g[2] - 2, g[2] - 3]: k = Palet.MINT[2]
				if g[4] == "sok" and j % 3 == 1: k = Palet.WITHOUT[0]
				if g[4] == "hemd" and j % 4 == 2: k = Palet.BLAUW[1]
				v.append({"x": x - lang / 2, "y": 24 - zak - j, "z": uit, "k": k})
			if i in [1, g[1] - 2]: Vorm.bx(v, x - lang / 2, 24 - zak, 1, 1, 2, 1, HOUT[1])
	return v

## Fontein met een schaal. beeld 0..3 (het water beweegt), uit (true: droog).
static func fontein(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("beeld", 0)
	var aan: bool = not p.get("uit", false)
	for x in range(-14, 15):
		for z in range(-14, 15):
			var d := Vector2(x, z).length()
			if d > 14.2: continue
			if d > 11.6:
				for y in 6: v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[1] if y == 5 else Palet.STEEN[2 if y != 0 else 3]})
			else: v.append({"x": x, "y": 3 if aan else 0, "z": z, "k": (Palet.WATER[1] if int(d * 1.3 - b + 40) % 4 == 0 else Palet.WATER[2]) if aan else Palet.STEEN[3]})
	Vorm.cil(v, 0, 0, 0, 3.0, 5, Palet.STEEN[3])
	Vorm.cil(v, 0, 5, 0, 2.0, 7, Palet.STEEN[2])
	for y in 3: Vorm.cil(v, 0, 11 + y, 0, 4.4 + y * 1.2, 1, Palet.STEEN[2 if y < 2 else 1])
	if aan:
		Vorm.cil(v, 0, 14, 0, 5.4, 1, Palet.WATER[1])
		Vorm.bx(v, 0, 15, 0, 1, 5 + b % 2, 1, Palet.WATER[0])
		Vorm.bx(v, -1, 18 + b % 2, -1, 3, 1, 3, Palet.WATER[1])
		for i in 10:
			var h := TAU * i / 10.0
			for j in 10:
				if (j + b * 2 + i * 3) % 5 == 4: continue
				var r := 6.4 + sin(j / 9.0 * PI * 0.5) * 2.0
				Vorm.bx(v, roundi(cos(h) * r), 14 - j, roundi(sin(h) * r), 1, 1, 1, Palet.WATER[0 if (j + i + b) % 3 else 2])
	return v

## Vogelhuisje op een paal, kijkt naar rechts. beeld 0 leeg, 1 een snaveltje, 2 het vogeltje zit op het stokje. paal (false: om aan een boom te hangen).
static func vogelhuisje(p := {}) -> Array:
	var v: Array = []
	var y0 := 20 if p.get("paal", true) else 0
	if y0: Vorm.bx(v, -1, 0, -1, 2, 20, 2, HOUT[4])
	Vorm.bx(v, -5, y0, -5, 10, 9, 10, Palet.WITHOUT[1])
	for j in 5: Vorm.bx(v, -5, y0 + 9 + j, -4 + j, 10, 1, 8 - j * 2, Palet.WITHOUT[1])
	for j in 7:
		for z in [-7 + j, 6 - j]: Vorm.bx(v, -6, y0 + 8 + j, z, 13, 2, 1, Palet.DAKPAN[2 if j % 2 else 1])
	for yy in 6:
		for zz in 6:
			if Vector2(yy - 2.5, zz - 2.5).length() < 2.9: Vorm.verf(v, 4, 4, y0 + 4 + yy, y0 + 4 + yy, zz - 3, zz - 3, INKT)
	Vorm.bx(v, 5, y0 + 2, -1, 4, 1, 1, HOUT[3])
	var b: int = p.get("beeld", 0)
	if b == 1:
		Vorm.verf(v, 4, 4, y0 + 5, y0 + 8, -2, 1, Palet.BLAUW[2])
		Vorm.bx(v, 5, y0 + 6, -1, 2, 1, 1, Palet.GEEL[3])
		Vorm.verf(v, 4, 4, y0 + 7, y0 + 7, -2, -2, INKT)
		Vorm.verf(v, 4, 4, y0 + 7, y0 + 7, 1, 1, INKT)
	elif b == 2:
		Vorm.ell(v, 8, y0 + 5.4, 0, 3.0, 2.8, 2.6, Palet.BLAUW[2])
		Vorm.verf(v, 9, 12, y0 + 2, y0 + 5, -2, 2, Palet.GEEL[1])
		Vorm.bx(v, 11, y0 + 6, 0, 2, 1, 1, Palet.GEEL[3])
		Vorm.oog(v, y0 + 7, 1, 1)
		Vorm.oog(v, y0 + 7, -1, 1)
	return v

## Houten bijenkast met een dak. beeld 0..2: twee bijen vliegen rond. rij (kleur van de kast).
static func bijenkast(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.MINT)
	for q in [[-6, -5], [4, -5], [-6, 3], [4, 3]]: Vorm.bx(v, q[0], 0, q[1], 2, 4, 2, HOUT[4])
	Vorm.bx(v, -7, 4, -6, 14, 16, 12, r[1])
	for y in [9, 14]: Vorm.verf(v, -9, 9, y, y, -9, 9, r[3])
	Vorm.bx(v, 7, 5, -3, 2, 1, 7, HOUT[1])
	Vorm.verf(v, 6, 6, 6, 7, -2, 2, INKT)
	Vorm.bx(v, 7, 15, -1, 1, 2, 3, HOUT[3])
	Vorm.bx(v, -8, 20, -7, 16, 2, 14, Palet.WITHOUT[0])
	Vorm.bx(v, -8, 22, -7, 16, 1, 14, Palet.WITHOUT[1])
	var b: int = p.get("beeld", 0)
	for i in 2:
		var h := TAU * (b / 3.0 + i * 0.5)
		var x := 11 + roundi(cos(h) * 2)
		var y := 9 + i * 8 + roundi(sin(h) * 2)
		var z := -3 + i * 6
		Vorm.bx(v, x, y, z, 2, 2, 2, Palet.GEEL[2])
		Vorm.bx(v, x + 2, y, z, 1, 2, 2, INKT)
		Vorm.bx(v, x + 3, y, z, 1, 2, 2, Palet.GEEL[2])
		Vorm.bx(v, x + 1, y + 2, z - 1, 2, 1, 1, Color.WHITE)
		Vorm.bx(v, x + 1, y + 2, z + 2, 2, 1, 1, Color.WHITE)
	return v

## Ouderwetse korf van stro op een plank.
static func bijenkorf(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 0, -8, 16, 2, 16, HOUT[2])
	for y in 14: Vorm.cil(v, 0, 2 + y, 0, 7.2 * sqrt(1.0 - pow(y / 14.6, 2.4)), 1, Palet.GEEL[2 if y % 3 else 4])
	Vorm.verf(v, 5, 9, 2, 5, -1, 1, INKT)
	return v

## Vogelverschrikker met een lief gezicht, kijkt naar rechts. beeld 0 gewoon, 1 zwaait met zijn hoed.
static func vogelverschrikker(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("beeld", 0)
	var stro: Color = Palet.GEEL[1]
	Vorm.bx(v, 0, 0, 0, 2, 12, 2, HOUT[4])
	Vorm.bx(v, -2, 9, -4, 6, 5, 10, Palet.BLAUW[3])
	Vorm.bx(v, -2, 14, -4, 6, 10, 10, Palet.ROOD[1])
	for y in [16, 20]: Vorm.verf(v, -2, 3, y, y, -4, 5, Palet.ROOD[3])
	for z in [-2, 2]: Vorm.verf(v, -2, 3, 14, 23, z, z, Palet.ROOD[2])
	Vorm.verf(v, 3, 3, 15, 18, 2, 4, Palet.GEEL[2])
	# armen langs z, met stro uit de mouwen
	for k in 8:
		Vorm.bx(v, -1, 20, 6 + k, 4, 3, 1, Palet.ROOD[1 if k % 3 else 3])
		Vorm.bx(v, -1, 20 + (k if b else 0), -5 - k, 4, 3, 1, Palet.ROOD[1 if k % 3 else 3])
	for q in [[0, 0], [2, 1], [1, 2]]:
		Vorm.bx(v, q[0], 19 + q[1], 14, 1, 1, 3, stro)
		Vorm.bx(v, q[0], (28 if b else 20) + q[1], -15, 1, 1, 3, stro)
	Vorm.bx(v, -1, 24, -2, 4, 1, 6, stro)
	Vorm.ell(v, 1, 29, 1, 4.6, 4.8, 4.8, Palet.PLEISTER[1], {"e": 2.8})
	Vorm.bx(v, 6, 28, 1, 1, 2, 1, Palet.HERFST[2])
	Vorm.oog(v, 30, 3, 2)
	Vorm.oog(v, 30, -1, 2)
	for q in [[27, 3], [26, 2], [26, 1], [26, 0], [27, -1]]: Vorm.oog(v, q[0], q[1], 1, Palet.ROOD[3])
	for z in [-4, 6]: Vorm.bx(v, 0, 27, z, 3, 5, 1, stro)
	var hy := 33 if b == 0 else 32
	var hz := 1 if b == 0 else -14
	var hoed: Array = []
	Vorm.cil(hoed, 1, hy, hz, 6.8, 1, HOUT[2])
	Vorm.cil(hoed, 1, hy + 1, hz, 4.2, 5, HOUT[2], 3.0)
	Vorm.verf(hoed, -9, 9, hy + 1, hy + 2, hz - 6, hz + 6, Palet.ROOD[2])
	v.append_array(hoed)
	return v

## Strobaal. soort "rond" (een rol op zijn kant) of "blok".
static func hooibaal(p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.GEEL
	if p.get("soort", "rond") == "blok":
		Vorm.bx(v, -9, 0, -5, 18, 10, 10, r[2])
		Vorm.spikkel(v, 0, [r[1], r[3], r[1]], 0.5, 3)
		for x in [-5, 4]: Vorm.verf(v, x, x, 0, 10, -5, 5, Palet.HOUT[4])
	else:
		for x in range(-8, 9):
			for y in 19:
				for z in range(-9, 10):
					var d := Vector2(y - 9, z).length()
					if d > 9.3 or (d < 6.0 and x < 6): continue
					var k: Color = r[2]
					if x == 8: k = r[3] if int(d + Vector2(y - 9, z).angle() / TAU * 2.0 + 10) % 2 else r[1]
					elif Ruis.punt(x, int(Vector2(y - 9, z).angle() * 6.0), 3) < 0.4: k = r[1 + 2 * (x & 1)]
					if absi(x) == 4 and d > 8.2: k = r[4]
					v.append({"x": x, "y": y, "z": z, "k": k})
	return v

## Tentje met de ingang naar rechts. open (true: het doek is opengeslagen), rij (kleur).
static func tent(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.MINT)
	var open: bool = p.get("open", false)
	for y in 23:
		var half := roundi((22 - y) * 0.68) + 1
		for x in range(-16, 15):
			for z in [-half, half]:
				var k: Color = r[1 if posmod(x + 16, 10) < 5 else 2]
				if y < 2: k = r[3]
				Vorm.bx(v, x, y, z if z > 0 else z - 1, 1, 1, 2, k)
		for z in range(-half + 1, half):
			var naad := absi(z) < 1
			var gat := open and absi(z) < half * 0.62 and y < 17
			Vorm.bx(v, 11 if gat else 13, y, z, 1, 1, 1, Color("#6B5560") if gat else (r[3] if naad else r[0]))
			if open and absi(z) in [int(half * 0.62), int(half * 0.62) + 1] and y < 17: Vorm.bx(v, 14, y, z, 2, 1, 1, r[0])
	Vorm.bx(v, -18, 23, -1, 35, 1, 2, HOUT[3])
	for x in [-17, 16]: Vorm.bx(v, x, 21, -1, 1, 4, 2, HOUT[2])
	for q in [[16, 18], [-17, 18]]:
		Vorm.tak(v, Vector3(q[0], 22, 1), Vector3(q[0] + 2, 0, q[1]), 0.0, Palet.PLEISTER[1])
		Vorm.bx(v, q[0] + 2, 0, q[1], 1, 2, 1, HOUT[4])
	return v

## Kampvuur. beeld 0..3 (de vlammen), uit (true: alleen hout).
static func kampvuur(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("beeld", 0)
	for i in 9:
		var h := TAU * i / 9.0
		Vorm.ell(v, cos(h) * 8.4, 1, sin(h) * 8.4, 2.3, 2.0, 2.3, Palet.STEEN[2 + i % 2], {"ymin": 0})
	for i in 5:
		var h := TAU * i / 5.0 + 0.4
		Vorm.tak(v, Vector3(cos(h) * 6, 1, sin(h) * 6), Vector3(-cos(h) * 1.5, 6, -sin(h) * 1.5), 0.9, HOUT[4 if i % 2 else 5])
	if not p.get("uit", false):
		for q in [[0, 0, 13, 3.4], [3, 1, 9, 2.4], [-2, 3, 8, 2.4], [1, 4, 6, 2.0], [4, -2, 6, 2.0]]:
			var top: int = q[2] + [0, 2, -1, 1][(b + q[0] + 4) % 4]
			for y in top:
				var s: float = q[3] * (1.0 - pow(float(y) / top, 1.6)) + 0.2
				var ox := roundi(sin(y * 0.5 + b * 1.6) * y * 0.09)
				Vorm.cil(v, q[0] + ox, 3 + y, q[1] - ox, s, 1, Palet.LICHT if y < top * 0.4 else (Palet.LICHT_D if y < top * 0.7 else Palet.VUUR))
	return v

## De vier wieken van een molen, in een vlak dat naar rechts kijkt; het voetpunt is de as (zet hem met "y" op zijn hoogte).
## beeld 0..5 is een kwartslag, daarna begint hij opnieuw. lang (een wiek, 26).
static func molenwiek(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 26)
	var draai := -PI / 12.0 * int(p.get("beeld", 0)) + 0.06
	var al := {}
	for w in 4:
		var h := draai + w * PI / 2.0
		var u := Vector2(cos(h), sin(h))
		var n := Vector2(-u.y, u.x)
		for a2 in lang * 2 + 1:
			var a := a2 / 2.0
			for b2 in range(-2, 15):
				var b := b2 / 2.0
				var k = null
				if absf(b) <= 0.8: k = HOUT[4]
				elif a > 5 and b > 0:
					if b > 6.0 or posmod(roundi(a), 6) == 0 or a > lang - 1: k = HOUT[2]
					else: k = Palet.WITHOUT[0]
				if k == null: continue
				var q := u * a + n * b
				var c := Vector2i(roundi(q.x), roundi(q.y))
				if al.has(c) and (al[c] == HOUT[4] or k == Palet.WITHOUT[0]): continue
				al[c] = k
	for c in al: v.append({"x": 0, "y": c.y, "z": c.x, "k": al[c]})
	for c in al:
		if al[c] == HOUT[4]: v.append({"x": 1, "y": c.y, "z": c.x, "k": HOUT[4]})
	Vorm.bx(v, -3, -2, -2, 6, 5, 5, HOUT[3])
	Vorm.bx(v, 3, -1, -1, 1, 3, 3, Palet.GEEL[3])
	return v

## Lantaarnpaal. aan (true). Zet er in de avondversie een lichtje() bij.
static func lantaarnpaal(p := {}) -> Array:
	var v: Array = []
	var d: Array = Palet.NAALD
	Vorm.bx(v, -3, 0, -3, 6, 2, 6, d[5])
	Vorm.bx(v, -2, 2, -2, 4, 3, 4, d[4])
	Vorm.bx(v, -1, 5, -1, 2, 27, 2, d[4])
	Vorm.bx(v, -3, 31, -3, 6, 1, 6, d[4])
	Vorm.bx(v, -3, 32, -3, 6, 7, 6, Palet.LICHT if p.get("aan", false) else Color("#CFE6EA"))
	for q in [[-3, -3], [2, -3], [-3, 2], [2, 2]]: Vorm.bx(v, q[0], 32, q[1], 1, 7, 1, d[4])
	if p.get("aan", false):
		Vorm.verf(v, 2, 2, 34, 36, -1, 0, Palet.LICHT_D)
		Vorm.verf(v, -1, 0, 34, 36, 2, 2, Palet.LICHT_D)
	Vorm.bx(v, -4, 39, -4, 8, 1, 8, d[5])
	Vorm.bx(v, -3, 40, -3, 6, 1, 6, d[4])
	Vorm.bx(v, -1, 41, -1, 2, 2, 2, d[3])
	return v

## Pomp met zwengel. beeld 0..1 (zwengel omlaag, er komt water).
static func waterpomp(p := {}) -> Array:
	var v: Array = []
	var g: Array = Palet.MINT
	var b: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 4.4, 2, Palet.STEEN[2])
	Vorm.cil(v, 0, 2, 0, 2.6, 18, g[3])
	for y in [6, 16]: Vorm.cil(v, 0, y, 0, 3.2, 1, g[4])
	Vorm.ell(v, 0, 20, 0, 2.8, 3.0, 2.8, g[3])
	Vorm.bx(v, 3, 13, 0, 5, 2, 2, g[4])
	Vorm.bx(v, 7, 11, 0, 2, 3, 2, g[4])
	Vorm.tak(v, Vector3(-1, 18, 0), Vector3(-9, 24 if b == 0 else 12, 0), 0.6, HOUT[3])
	if b: Vorm.bx(v, 7, 5, 0, 2, 6, 2, Palet.WATER[1])
	for x in range(5, 12):
		for z in range(-3, 5):
			for y in 5:
				if y == 4 or x in [5, 11] or z in [-3, 4]: Vorm.bx(v, x, y, z, 1, 1, 1, Palet.WATER[2] if y == 4 and x > 5 and x < 11 and z > -3 and z < 4 else HOUT[2 if y != 2 else 4])
	return v

static func picknicktafel(p := {}) -> Array:
	var v: Array = []
	for z in [-10, 8]: Vorm.bx(v, -13, 6, z, 26, 2, 4, HOUT[2])
	for x in [-10, 8]:
		for k in 11:
			Vorm.bx(v, x, k, -7 + k / 2, 2, 1, 2, HOUT[4])
			Vorm.bx(v, x, k, 6 - k / 2, 2, 1, 2, HOUT[4])
		Vorm.bx(v, x, 5, -9, 2, 1, 20, HOUT[4])
	for x in range(-13, 13):
		for z in range(-5, 7):
			var k: Color = HOUT[1 if posmod(z + 5, 4) != 3 else 3]
			if p.get("kleed", true) and absi(x) < 8: k = Palet.ROOD[1] if (posmod(x, 4) < 2) == (posmod(z, 4) < 2) else Palet.WITHOUT[0]
			v.append({"x": x, "y": 12, "z": z, "k": k})
			v.append({"x": x, "y": 11, "z": z, "k": HOUT[3]})
	return v

## Stapel brandhout langs x. lang (stammetjes), zaad.
static func stapelhout(p := {}) -> Array:
	var v: Array = []
	for rij in 3:
		for i in 5 - rij:
			var cx := (i - (4 - rij) / 2.0) * 5.4
			var cy := 2.4 + rij * 4.6
			for x in range(floori(cx - 3), ceili(cx + 3) + 1):
				for y in range(0, 14):
					var d := Vector2(x - cx, y - cy).length()
					if d > 2.8: continue
					for z in 14:
						if d < 1.6 and z < 13: continue
						v.append({"x": x, "y": y, "z": z - 7, "k": (HOUT[0] if d < 1.0 else HOUT[1 if d < 2.0 else 4]) if z == 13 else HOUT[4 if Ruis.punt(x, z / 3, rij) > 0.4 else 5]})
	return v

## Vlaggenmast, beeld 0..3 (de vlag wappert). rij (kleur), hoog.
static func vlaggenmast(p := {}) -> Array:
	var v: Array = []
	var hoog: int = p.get("hoog", 46)
	var b: int = p.get("beeld", 0)
	var r: Array = p.get("rij", Palet.ROZE)
	Vorm.cil(v, 0, 0, 0, 3.2, 2, Palet.STEEN[2])
	Vorm.bx(v, 0, 2, 0, 2, hoog - 2, 2, Palet.WITHOUT[1])
	Vorm.bx(v, -1, hoog, -1, 4, 3, 4, Palet.GEEL[2])
	for a in 18:
		var uit := roundi(sin(a * 0.5 - b * PI / 2.0) * a * 0.11)
		for y in 12:
			var k: Color = r[2] if y / 4 != 1 else Palet.WITHOUT[0]
			v.append({"x": 2 + a, "y": hoog - 2 - y + uit / 2, "z": uit, "k": k})
	return v

## Bank van planken voor buiten, langs x. rij (kleur van het hout).
static func tuinbank(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.MINT)
	for x in [-11, 9]:
		Vorm.bx(v, x, 0, -4, 2, 16, 2, r[4])
		Vorm.bx(v, x, 0, 3, 2, 10, 2, r[4])
		Vorm.bx(v, x, 9, -3, 2, 1, 8, r[3])
	for z in [-2, 1, 4]: Vorm.bx(v, -12, 6, z, 24, 1, 2, r[2])
	for y in [9, 13]: Vorm.bx(v, -12, y, -2, 24, 2, 1, r[1 if y > 9 else 2])
	return v
