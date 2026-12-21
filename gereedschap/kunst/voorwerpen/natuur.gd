# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Bomen, struiken, waterplanten, stenen. Voetpunt in het midden, op de grond. Bijna alles heeft "zaad" voor een andere vorm.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const TINT := {"groen": Palet.LOOF, "herfst": Palet.HERFST, "bloesem": Palet.BLOESEM, "geel": Palet.WILG, "blauw": Palet.NAALD}

static func tabel() -> Dictionary:
	return {"loofboom": loofboom, "den": den, "wilg": wilg, "berk": berk, "struik": struik, "bramen": bramen, "varen": varen,
		"riet": riet, "lisdodde": lisdodde, "lelie": lelie, "gras_hoog": gras_hoog, "kei": kei, "rots": rots, "stapsteen": stapsteen,
		"stronk": stronk, "boomstam": boomstam, "paddenstoel": paddenstoel, "bloempol": bloempol, "tak_voor": tak_voor, "gras_voor": gras_voor,
		"heg": heg, "kei_mos": func(p := {}): return kei({"mos": true, "zaad": p.get("zaad", 1), "maat": p.get("maat", 1.0)})}

static func _stam(v: Array, r: float, hoog: int, zaad: int, rij: Array = Palet.HOUT) -> void:
	var n := v.size()
	Vorm.cil(v, 0, 0, 0, r + 1.6, 2, rij[4])
	Vorm.cil(v, 0, 0, 0, r + 0.6, 5, rij[4])
	Vorm.cil(v, 0, 0, 0, r, hoog, rij[4], r * 0.72)
	Vorm.spikkel(v, n, [rij[3], rij[5], rij[4]], 0.42, zaad)

## Grote boom. maat (1.0 = 58 voxels hoog), kleur ("groen" "herfst" "bloesem" "geel" "blauw"), zaad, vrucht (Color).
static func loofboom(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = TINT[p.get("kleur", "groen")]
	var stam := int(26 * m)
	_stam(v, 2.8 * m, stam + int(6 * m), zaad)
	Vorm.tak(v, Vector3(0, stam * 0.75, 0), Vector3(9 * m, stam + 5 * m, -2), 1.1, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, stam * 0.7, 0), Vector3(-2, stam + 5 * m, 9 * m), 1.1, Palet.HOUT[5])
	var bol := [[-4, 29, -6, 11.5, 9.0], [9, 31, -4, 9.5, 8.0], [-3, 31, 9, 10.0, 8.5], [6, 33, 6, 10.5, 9.0], [1, 43, 0, 11.0, 10.0], [-5, 38, 2, 9.0, 8.0]]
	for i in bol.size():
		var q: Array = bol[i]
		var w := (Ruis.punt(i, 1, zaad) - 0.5) * 5.0
		Vorm.loof(v, (q[0] + w) * m, (q[1] + (Ruis.punt(i, 2, zaad) - 0.5) * 4.0) * m, (q[2] - w) * m, q[3] * m, q[4] * m, q[3] * m, rij, {"zaad": zaad + i, "licht": 0.05 * (q[1] - 32) / 6.0})
	if p.has("vrucht"):
		for i in v.size():
			var q: Dictionary = v[i]
			if q["y"] > stam and Ruis.heel(q["x"] >> 1, (q["y"] >> 1) * 31 + (q["z"] >> 1), zaad + 9) % 37 == 0: q["k"] = p["vrucht"]
	return v

## Den in lagen. maat, zaad, sneeuw (true).
static func den(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	_stam(v, 2.2 * m, int(12 * m), zaad)
	var lagen := 5
	for i in lagen:
		var t := float(i) / lagen
		var r := lerpf(13.0, 4.0, t) * m
		var y0 := (9.0 + 9.0 * i) * m
		var hoog := int(13 * m)
		for j in hoog:
			var s := r * (1.0 - float(j) / hoog)
			for x in range(-ceili(s), ceili(s) + 1):
				for z in range(-ceili(s), ceili(s) + 1):
					var d := Vector2(x, z).length()
					var rr := Ruis.punt(x >> 1, (z >> 1) + j * 17, zaad + i)
					if d > s + (rr - 0.6) * 1.8 or (d < s - 3.0 and j > 0): continue
					var k := 0.30 + 0.42 * (1.0 - float(j) / hoog) - x * 0.014 + z * 0.012 + (rr - 0.5) * 0.3 - t * 0.12
					var c: Color = Palet.tint(Palet.NAALD, k)
					if p.get("sneeuw", false) and rr > 0.35 and j > 2 and j % 13 < 8: c = Palet.SNEEUW[0 if rr > 0.6 else 1]
					v.append({"x": x, "y": int(y0) + j, "z": z, "k": c})
	return v

## Treurwilg met hangende slierten. maat, zaad, beeld (0..3: de slierten wuiven).
static func wilg(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var wuif: int = [0, 1, 0, -1][int(p.get("beeld", 0)) % 4]
	_stam(v, 3.6 * m, int(30 * m), zaad)
	Vorm.tak(v, Vector3(0, 22 * m, 0), Vector3(10 * m, 34 * m, 3), 1.4, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 20 * m, 0), Vector3(-6 * m, 34 * m, 8 * m), 1.4, Palet.HOUT[5])
	for q in [[0, 40, 0, 14.0, 8.0], [9, 37, 2, 10.0, 7.0], [-3, 37, 9, 11.0, 7.0], [-6, 38, -6, 10.0, 7.0]]:
		Vorm.loof(v, q[0] * m, q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, Palet.WILG, {"zaad": zaad})
	# de slierten hangen in een ring rond de kruin
	for i in int(74 * m):
		var h := TAU * i / int(74 * m) + Ruis.punt(i, 0, zaad) * 0.2
		var r := (12.0 + 7.5 * Ruis.punt(i, 1, zaad)) * m
		var x := cos(h) * r + 1
		var z := sin(h) * r + 2
		var top := (40.0 - 5.0 * Ruis.punt(i, 2, zaad)) * m
		var lang := (15.0 + 17.0 * Ruis.punt(i, 3, zaad)) * m
		for j in int(lang):
			var t := j / lang
			var ox := roundi(t * t * 2.4 * wuif)
			var k: float = 0.16 + t * 0.42 - cos(h) * 0.12 + sin(h) * 0.10 + (Ruis.punt(i, j >> 1, zaad + 4) - 0.5) * 0.3
			var c: Color = Palet.tint(Palet.WILG, k)
			v.append({"x": roundi(x) + ox, "y": roundi(top) - j, "z": roundi(z) - ox, "k": c})
			if j < lang * 0.7: v.append({"x": roundi(x) + ox + (i & 1), "y": roundi(top) - j, "z": roundi(z) - ox + 1 - (i & 1), "k": c})
	return v

## Slanke berk met witte stam. maat, zaad, kleur.
static func berk(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Vorm.cil(v, 0, 0, 0, 1.6 * m, int(40 * m), Color("#F2EDE6"))
	for i in v.size():
		if Ruis.punt(v[i]["x"] + v[i]["z"], v[i]["y"] / 2, zaad) < 0.16: v[i]["k"] = Color("#8A7E80")
	var rij: Array = TINT[p.get("kleur", "geel")]
	for i in 5:
		Vorm.loof(v, (Ruis.punt(i, 1, zaad) - 0.5) * 9 * m, (24 + i * 7) * m, (Ruis.punt(i, 2, zaad) - 0.5) * 9 * m, (8.5 - i * 0.8) * m, 6 * m, (8.5 - i * 0.8) * m, rij, {"zaad": zaad + i, "ruw": 0.6})
	return v

## Struik. maat, kleur, zaad, bloem (Color).
static func struik(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = TINT[p.get("kleur", "groen")]
	for q in [[0, 4, 0, 7.0, 6.0], [5, 3, 3, 5.0, 4.5], [-4, 3, 3, 5.5, 4.8], [2, 3, -5, 5.0, 4.2]]:
		Vorm.loof(v, q[0] * m, q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, rij, {"zaad": zaad + int(q[0])})
	v = v.filter(func(q): return q["y"] >= 0)
	if p.has("bloem"):
		for q in v:
			if Ruis.heel(q["x"], q["y"] * 31 + q["z"], zaad + 5) % 13 == 0 and q["y"] > 2: q["k"] = p["bloem"]
	return v

static func bramen(p := {}) -> Array:
	var q := p.duplicate()
	q["bloem"] = Color("#7E5A9A")
	return struik(q)

## Een blokhaag langs x. lang, hoog.
static func heg(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 24)
	var hoog: int = p.get("hoog", 12)
	for x in lang:
		for y in hoog:
			for z in 7:
				if x > 1 and x < lang - 2 and y < hoog - 2 and z > 1 and z < 5: continue
				var r := Ruis.punt(x >> 1, (y >> 1) * 13 + (z >> 1), 4)
				if (y == hoog - 1 or z == 6 or x == lang - 1) and r < 0.2: continue
				v.append({"x": x - lang / 2, "y": y, "z": z - 3, "k": Palet.tint(Palet.LOOF, 0.60 - 0.3 * y / hoog + (r - 0.5) * 0.4)})
	return v

static func varen(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	for i in 9:
		var h := TAU * i / 9 + zaad
		for j in 9:
			var t := j / 8.0
			var x := roundi(cos(h) * j * 0.9)
			var z := roundi(sin(h) * j * 0.9)
			var y := roundi(8.0 * sin(t * PI * 0.72))
			var c: Color = Palet.tint(Palet.LOOF, 0.62 - t * 0.35 - cos(h) * 0.1)
			v.append({"x": x, "y": y, "z": z, "k": c})
			if j % 2 and j < 8: Vorm.bx(v, x - 1, y, z, 3, 1, 1, c)
			elif j > 1: Vorm.bx(v, x, y, z - 1, 1, 1, 3, c)
	return v

## Pol riet dat wuift: beeld 0..3. n (stengels), hoog, zaad.
static func riet(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var n: int = p.get("n", 16)
	var wuif: int = [0, 1, 2, 1][int(p.get("beeld", 0)) % 4]
	for i in n:
		var x := roundi((Ruis.punt(i, 1, zaad) - 0.5) * 11)
		var z := roundi((Ruis.punt(i, 2, zaad) - 0.5) * 9)
		var hoog := int(p.get("hoog", 17) * (0.55 + 0.45 * Ruis.punt(i, 3, zaad)))
		var kant := 1 if Ruis.punt(i, 4, zaad) > 0.4 else -1
		for j in hoog:
			var t := float(j) / hoog
			var ox := roundi(t * t * (1.6 * kant + wuif * 0.9))
			v.append({"x": x + ox, "y": j, "z": z, "k": Palet.tint(Palet.WILG if i % 3 else Palet.LOOF, 0.78 - t * 0.62)})
	return v

## Lisdodden (bruine sigaren) tussen het riet: beeld 0..3.
static func lisdodde(p := {}) -> Array:
	var v := riet({"zaad": p.get("zaad", 3), "n": 10, "hoog": 13, "beeld": p.get("beeld", 0)})
	var wuif: int = [0, 1, 2, 1][int(p.get("beeld", 0)) % 4]
	for i in 4:
		var x := [-3, 1, 4, -1][i] as int
		var z := [1, -2, 2, 4][i] as int
		var hoog := [19, 23, 17, 15][i] as int
		for j in hoog:
			var ox := roundi(pow(float(j) / hoog, 2) * wuif * 0.9)
			var kolf := j > hoog - 8 and j < hoog - 1
			if kolf: Vorm.bx(v, x + ox, j, z, 2, 1, 2, Palet.HOUT[4 if j % 2 else 5])
			else: v.append({"x": x + ox, "y": j, "z": z, "k": Palet.LOOF[3]})
	return v

## Lelieblad op het water. bloem: "" "roze" "wit"; maat (straal).
static func lelie(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("maat", 4.0)
	for x in range(-ceili(r), ceili(r) + 1):
		for z in range(-ceili(r), ceili(r) + 1):
			var d := Vector2(x, z).length()
			if d > r + 0.2 or (x > 0 and z > 0 and absi(x - z) < 1 and d > 1.0): continue
			v.append({"x": x, "y": 0, "z": z, "k": Palet.LOOF[1] if d > r - 1.2 else (Palet.LOOF[3] if absi(x) == absi(z) or x == 0 else Palet.LOOF[2])})
	if p.get("bloem", "") != "":
		var rij: Array = Palet.ROZE if p["bloem"] == "roze" else Palet.WITHOUT
		Vorm.bx(v, -1, 1, -1, 3, 1, 3, rij[2])
		for q in [[-2, 0], [2, 0], [0, -2], [0, 2]]: Vorm.bx(v, q[0], 1, q[1], 1, 2, 1, rij[1])
		for q in [[-1, -1], [1, 1], [-1, 1], [1, -1]]: Vorm.bx(v, q[0], 2, q[1], 1, 2, 1, rij[0])
		Vorm.bx(v, 0, 2, 0, 1, 1, 1, Palet.GEEL[2])
	return v

static func gras_hoog(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	for i in 14:
		var x := roundi((Ruis.punt(i, 1, zaad) - 0.5) * 9)
		var z := roundi((Ruis.punt(i, 2, zaad) - 0.5) * 9)
		var hoog := 4 + Ruis.heel(i, 3, zaad) % 6
		var kant := 1 if i % 2 else -1
		for j in hoog:
			var t := float(j) / hoog
			v.append({"x": x + roundi(t * t * 2 * kant), "y": j, "z": z, "k": Palet.tint(Palet.GRAS, 0.86 - t * 0.7)})
	return v

## Ronde kei. maat, zaad, mos (true).
static func kei(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Vorm.ell(v, 0, 1.5 * m, 0, 5.2 * m, 4.0 * m, 4.4 * m, Palet.STEEN[2], {"e": 2.6, "ymin": 0})
	if m > 0.6: Vorm.ell(v, 4.0 * m, 0.8 * m, 3.4 * m, 3.0 * m, 2.4 * m, 2.8 * m, Palet.STEEN[2], {"e": 2.6, "ymin": 0})
	Vorm.spikkel(v, 0, [Palet.STEEN[1], Palet.STEEN[3], Palet.ROTS[1]], 0.4, zaad)
	if p.get("mos", false):
		for q in v:
			if q["y"] >= 3.4 * m and Ruis.vlek(q["x"], q["z"], 4.0, zaad) > 0.3: q["k"] = Palet.MOS[2 + Ruis.heel(q["x"], q["z"], 2) % 2]
	return v

## Hoekige rotspartij. maat, zaad, grot (true = paarsblauw).
static func rots(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = Palet.GROT if p.get("grot", false) else Palet.ROTS
	for i in 4:
		var w := int((13 - i * 2) * m)
		var h := int((9 + i * 5 + Ruis.heel(i, 1, zaad) % 4) * m)
		var x := int((Ruis.punt(i, 2, zaad) - 0.5) * 12 * m)
		var z := int((Ruis.punt(i, 3, zaad) - 0.5) * 12 * m)
		for j in h:
			var kr := 1 if j > h - 3 else 0
			Vorm.bx(v, x - w / 2 + kr, j, z - w / 2 + kr, maxi(1, w - kr * 2 - j / 5), 1, maxi(1, w - kr * 2 - j / 6), rij[1 + (j / 4 + i) % 2])
	Vorm.spikkel(v, 0, [rij[1], rij[3], rij[2]], 0.25, zaad)
	return v

## Platte steen om over te springen.
static func stapsteen(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, p.get("maat", 5.0), 2, Palet.STEEN[2])
	Vorm.cil(v, 0, 2, 0, p.get("maat", 5.0) - 0.8, 1, Palet.STEEN[1])
	Vorm.spikkel(v, 0, [Palet.STEEN[1], Palet.STEEN[3]], 0.2, p.get("zaad", 1))
	return v

static func stronk(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.5, 2, Palet.HOUT[4])
	Vorm.cil(v, 0, 0, 0, 6.0, 9, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.35, p.get("zaad", 1))
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length()
			if d <= 6.1: v.append({"x": x, "y": 9, "z": z, "k": Palet.HOUT[3] if d > 5.0 else (Palet.HOUT[1] if int(d) % 2 else Palet.HOUT[0])})
	Vorm.bx(v, 5, 4, 1, 3, 1, 3, Palet.ROOD[1])
	return v

## Omgevallen stam langs x. lang.
static func boomstam(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 34)
	for x in lang:
		for y in range(0, 9):
			for z in range(-4, 5):
				var d := Vector2(y - 4, z).length()
				if d > 4.4 or (d < 2.6 and x < lang - 2): continue
				var c: Color = Palet.HOUT[4 if Ruis.punt(x >> 2, y * 9 + z, 3) > 0.35 else 5]
				if x == lang - 1: c = Palet.HOUT[1 if int(d) % 2 else 0] if d < 3.6 else Palet.HOUT[4]
				elif y > 6 and Ruis.vlek(x, z, 6.0, p.get("zaad", 1)) > 0.45: c = Palet.MOS[2 if (x + z) % 3 else 3]
				v.append({"x": x - lang / 2, "y": y, "z": z, "k": c})
	Vorm.tak(v, Vector3(-lang / 4.0, 6, 0), Vector3(-lang / 4.0 - 3, 14, 2), 1.0, Palet.HOUT[4])
	return v

## Paddenstoel. maat, kleur ("rood" "bruin" "blauw").
static func paddenstoel(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var rij: Array = {"rood": Palet.ROOD, "bruin": Palet.AARDE, "blauw": Palet.BLAUW}[p.get("kleur", "rood")]
	Vorm.cil(v, 0, 0, 0, 2.2 * m, int(9 * m), Palet.PLEISTER[0], 1.7 * m)
	Vorm.cil(v, 0, int(8 * m), 0, 6.0 * m, 1, Palet.PLEISTER[2])
	Vorm.ell(v, 0, 8.6 * m, 0, 7.4 * m, 6.4 * m, 7.4 * m, rij[2], {"e": 2.2, "ymin": int(9 * m)})
	for i in 7:
		var h := TAU * i / 7.0
		var r := 5.4 * m if i % 2 else 3.0 * m
		var y := 8.6 * m + sqrt(maxf(0.0, 1.0 - pow(r / (7.4 * m), 2))) * 6.4 * m
		Vorm.verf(v, cos(h) * r - 0.9, cos(h) * r + 0.9, y - 1.6, y + 1.5, sin(h) * r - 0.9, sin(h) * r + 0.9, Color("#FFFDF6"))
	return v

## Een pol bloemen. kleur (een rij uit het palet of een Color), zaad.
static func bloempol(p := {}) -> Array:
	var v := gras_hoog(p)
	var k: Color = p.get("kleur", Palet.ROZE[2])
	for i in 7:
		var x := roundi((Ruis.punt(i, 7, p.get("zaad", 1)) - 0.5) * 9)
		var z := roundi((Ruis.punt(i, 8, p.get("zaad", 1)) - 0.5) * 9)
		var y := 7 + Ruis.heel(i, 9, 2) % 5
		Vorm.bx(v, x, 0, z, 1, y, 1, Palet.GRAS[4])
		for q in [[-1, 0], [1, 0], [0, -1], [0, 1]]: Vorm.bx(v, x + q[0], y, z + q[1], 1, 1, 1, k)
		Vorm.bx(v, x, y, z, 1, 2, 1, Palet.GEEL[1])
	return v

## Voor vooraan(): een bladertak die van boven in beeld hangt. kleur, zaad, lang.
static func tak_voor(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var lang: int = p.get("lang", 34)
	var rij: Array = TINT[p.get("kleur", "groen")].slice(2)
	Vorm.tak(v, Vector3(0, 0, 0), Vector3(lang, -4, 0), 0.9, Palet.HOUT[5])
	for i in lang / 3:
		var t := float(i) / (lang / 3)
		Vorm.loof(v, t * lang + 2, -3 * t + (Ruis.punt(i, 1, zaad) - 0.6) * 9, (Ruis.punt(i, 2, zaad) - 0.5) * 9, 5.0 - t * 1.6, 3.4, 4.6, rij, {"zaad": zaad + i, "ruw": 1.1})
	return v

## Voor vooraan(): hoog gras langs de onderrand. zaad, breed (px / 4), bloem (Color).
static func gras_voor(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var breed: int = p.get("breed", 26)
	for i in breed * 3:
		var u := Ruis.punt(i, 1, zaad) * breed
		var hoog := int((5 + Ruis.heel(i, 3, zaad) % 11) * (0.5 + 0.5 * sin(PI * clampf(u / breed, 0.0, 1.0))) + 2)
		var kant := 1.0 if Ruis.punt(i, 4, zaad) > 0.5 else -1.0
		for j in hoog:
			var t := float(j) / hoog
			var q := roundi(u + t * t * 3 * kant)
			v.append({"x": q, "y": j, "z": -q, "k": Palet.tint(Palet.GRAS, 1.0 - t * 0.55)})
		if p.has("bloem") and i % 9 == 0:
			var q := roundi(u + 3 * kant)
			for d in [[-1, 0], [1, 0], [0, 1], [0, -1]]: v.append({"x": q + d[0], "y": hoog + d[1], "z": -q - d[0], "k": p["bloem"]})
			v.append({"x": q, "y": hoog, "z": -q, "k": Palet.GEEL[2]})
	return v
