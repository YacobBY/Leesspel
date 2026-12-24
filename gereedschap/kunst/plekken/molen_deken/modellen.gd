# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen die slaapt: een muts op zijn kap, de akkers als een deken om, zijn wieken er als twee armen overheen. En de molen de dag erna.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Oud := preload("res://plekken/molen/modellen.gd")
const Stof := preload("res://plekken/molen_deken/texturen.gd")
const Erbij := preload("res://erbij/_modellen.gd")
const Vier := preload("res://erbij4/_modellen.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const S: Array = Palet.SNEEUW
const NAAF := 72

## Deze houden hun eigen kleur en krijgen geen sneeuw van de kern: wat ze nodig hebben tekenen ze zelf.
const EIGEN := ["leeg", "mantel", "luchtdeken", "sleep", "muts", "muts_nat", "arm", "wieken", "meelwolk", "haas", "das", "ijs", "vlieg", "lantaarn", "hoopje", "slaapsteen", "punt", "sneeuwrand", "thee"]

static func tabel() -> Dictionary:
	return {"leeg": leeg, "molen": molen, "mantel": mantel, "luchtdeken": luchtdeken, "sleep": sleep, "muts": muts, "muts_nat": muts_nat, "arm": arm, "wieken": wieken, "meelwolk": meelwolk, "haas": haas,
		"das": das, "ijs": Vier.plas, "vlieg": Vier.vuurvlieg, "lantaarn": lantaarn, "hoopje": Erbij.hoopje, "slaapsteen": slaapsteen, "hooiwagen": hooiwagen, "punt": punt, "zakken": Oud.meelzakken,
		"molshoop": molshoop, "thee": thee, "sneeuwrand": sneeuwrand}

static func leeg(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## De das van Wolle, met geel dat in de nacht niet gaat branden.
static func das(p := {}) -> Art.Plaat:
	var pl: Art.Plaat = Vier.das(p)
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var c := pl.img.get_pixel(x, y)
		if c.is_equal_approx(Palet.GEEL[1]): pl.img.set_pixel(x, y, Stof.KOREN[1])
		elif c.is_equal_approx(Palet.GEEL[2]): pl.img.set_pixel(x, y, Stof.KOREN[0])
	return pl

## Alleen wat je ziet: een voxel met buren rechts, links en boven mag weg.
static func _schil(d: Dictionary) -> Array:
	var v: Array = []
	for q: Vector3i in d:
		if d.has(q + Vector3i(1, 0, 0)) and d.has(q + Vector3i(0, 1, 0)) and d.has(q + Vector3i(0, 0, 1)): continue
		v.append({"x": q.x, "y": q.y, "z": q.z, "k": d[q]})
	return v

# ------------------------------------------------------------------ de molen

## De molen van de heuvel, met twee grote ramen naast elkaar. nacht: die slapen als twee ogen (het gordijn is een ooglid), en de deur staat op een kier.
static func molen(p := {}) -> Array:
	var nacht: bool = p.get("nacht", false)
	var v: Array = []
	# de stenen voet
	for y in 26:
		var r := lerpf(15.4, 13.4, y / 25.0)
		Oud._ring(v, y, r, 1.8, func(x: int, z: int) -> Color:
			var a := z if absi(x) > absi(z) else x
			if y < 3: return Palet.STEEN[2 if (a + 40) / 4 % 2 else 3]
			if y % 3 == 2: return Palet.BAKSTEEN[1]
			return Palet.BAKSTEEN[2] if posmod(a + (y / 3 % 2) * 3, 6) == 0 else Palet.BAKSTEEN[1 if Ruis.punt(a >> 2, y / 3, 5) < 0.4 else 0])
	# het rieten lijf
	for y in range(26, 70):
		var t := (y - 26) / 43.0
		var r := lerpf(12.6, 8.0, pow(t, 0.8))
		Oud._ring(v, y, r, 1.8, func(x: int, z: int) -> Color:
			var a := z - x
			var laag := posmod(y + Ruis.heel(a >> 1, 1, 3) % 2, 7)
			if y > 66: return WIT[1]
			if laag == 0: return HOUT[3]
			if laag == 6: return HOUT[0]
			return HOUT[0].lerp(HOUT[1], 0.5) if Ruis.punt(a >> 1, y / 7, 8) < 0.66 else (HOUT[1] if Ruis.punt(a, y / 3, 9) < 0.7 else HOUT[0]))
	# de omloop met zijn schoren en hek
	for y in [25, 26]: Oud._ring(v, y, 19.4, 7.5, func(x: int, z: int) -> Color: return HOUT[2 if (x + z + 60) % 5 else 3] if y == 26 else HOUT[4])
	for q in [[1, 0], [0, 1], [0.72, 0.72], [0.72, -0.72], [-0.72, 0.72]]:
		Vorm.tak(v, Vector3(q[0] * 13.5, 16, q[1] * 13.5), Vector3(q[0] * 18.4, 24, q[1] * 18.4), 0.6, HOUT[4])
	Oud._ring(v, 32, 19.4, 1.0, func(_x: int, _z: int) -> Color: return WIT[0])
	Oud._ring(v, 31, 19.4, 1.0, func(_x: int, _z: int) -> Color: return WIT[1])
	for y in range(27, 31):
		Oud._ring(v, y, 19.4, 1.0, func(x: int, z: int) -> Color: return WIT[1] if posmod(x - z, 6) == 0 else Oud.LEEG)
	for i in range(v.size() - 1, -1, -1): if v[i]["k"] == Oud.LEEG: v.remove_at(i)
	# de kap
	var n := v.size()
	Vorm.ell(v, -0.5, 70, 0, 12.5, 11.5, 9.6, Palet.DAKPAN[1], {"e": 2.3, "ymin": 69})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var laag := posmod(int(q["y"]) + (int(q["x"]) + 40) / 5 % 2, 4)
		if q["y"] <= 70: q["k"] = WIT[1]
		elif laag == 0: q["k"] = Palet.DAKPAN[2]
		elif Ruis.punt((int(q["x"]) + int(q["z"])) >> 1, int(q["y"]) / 4, 2) < 0.3: q["k"] = Palet.DAKPAN[0]
	Vorm.bx(v, 11, NAAF - 3, -4, 2, 7, 9, WIT[1])
	Vorm.bx(v, 13, NAAF - 1, -1, 3, 3, 3, HOUT[4])
	Vorm.bx(v, 0, 81, 0, 1, 3, 1, Palet.STEEN[3])
	# de deur: groen met witte lijst, boven in een warm ruitje
	Vorm.bx(v, 15, 0, -7, 2, 23, 15, WIT[1])
	Vorm.bx(v, 16, 1, -5, 2, 19, 11, Palet.MINT[3])
	for z in [-3, 0, 3]: Vorm.verf(v, 17, 17, 1, 9, z, z, Palet.MINT[4])
	Vorm.verf(v, 17, 17, 10, 10, -5, 5, Palet.MINT[1])
	Vorm.bx(v, 17, 12, -3, 1, 6, 7, Palet.LICHT)
	Vorm.verf(v, 17, 17, 12, 17, 0, 0, Palet.MINT[1])
	Vorm.bx(v, 18, 8, 4, 1, 2, 1, Palet.GEEL[3])
	Vorm.bx(v, 16, 0, -7, 5, 1, 15, Palet.STEEN[1])
	if nacht:
		# de deur op een kier: binnen brandt een lampje
		Vorm.verf(v, 16, 18, 1, 19, -5, 5, Palet.HOUT[5])
		Vorm.bx(v, 17, 1, -5, 1, 19, 4, Palet.LICHT)
		Vorm.bx(v, 17, 1, -1, 1, 19, 1, Palet.LICHT_D)
		for y in range(1, 20): for a in 7:
			Vorm.bx(v, 18 + a / 2, y, a, 1, 1, 1, Palet.MINT[4] if a in [0, 6] or y in [1, 10, 19] else Palet.MINT[3])
		Vorm.bx(v, 19, 9, 1, 1, 2, 1, Palet.GEEL[3])
	for rechts in [true, false]:
		for y in range(44, 58):
			for a in range(-3, 8):
				var c := _oog(a + 3, y - 44, nacht)
				if c.a < 0.5: continue
				var diep := 12 if y < 50 else 11
				if rechts: Vorm.bx(v, diep, y, a - 1, 1, 1, 1, c)
				else: Vorm.bx(v, a - 1, y, diep, 1, 1, 1, c)
	return v

## Een raam van 11 bij 14. 's Nachts een oog dat slaapt, overdag een raam met licht en een open gordijn. (0, 0) = de hoek onderaan, bij het midden van de molen.
static func _oog(a: int, y: int, nacht: bool) -> Color:
	if y == 0: return HOUT[2]
	if a in [0, 10] or y in [1, 13]: return WIT[0]
	if not nacht:
		if a == 5 or y == 7: return WIT[0]
		if y > 10 or (y > 7 and a in [1, 9]): return Palet.ROZE[1 if a % 2 else 2]
		return Palet.LICHT
	var lijn: int = [0, 7, 6, 5, 4, 4, 4, 5, 6, 7, 0][a]
	if y == lijn or y == lijn + 1 and a in [1, 9]: return OOG
	if a in [2, 5, 8] and y in [lijn - 1, lijn - 2]: return OOG
	return Palet.PLEISTER[1] if y > lijn else Palet.PLEISTER[0]

## De akkers als een deken om de molen: over de omloop tot op de grond, open bij de deur. Bovenaan een omslag van wit laken, als bij een bed.
const TOP := 37
static func mantel(_p := {}) -> Array:
	var d := {}
	for y in range(0, TOP + 1):
		var r := lerpf(26.5, 21.4, pow(minf(1.0, y / 28.0), 0.7))
		if y > 30: r = lerpf(21.4, 19.6, (y - 30) / 7.0)
		var plooi := lerpf(1.7, 0.3, clampf(y / 34.0, 0.0, 1.0))
		var omslag := y >= TOP - 6
		if omslag: r += 1.4
		var n := ceili(r + 2)
		for x in range(-n, n + 1):
			for z in range(-n, n + 1):
				if x + z < -20: continue
				var hoek := atan2(z, x)
				var rr := r + sin(hoek * 8.0 + 0.6) * plooi + sin(hoek * 3.0 + y * 0.05) * plooi * 0.5
				var af := Vector2(x, z).length()
				if af > rr or af < rr - (2.2 if y < TOP - 1 else 5.0): continue
				if x > 8:                                                      # als een gordijn opzij voor de deur
					var open := 9.5 - maxf(0.0, y - 10.0) * 0.36 if y < 26 else -1.0
					if absf(z) < open: continue
					if absf(z) < open + 1.6 and y < 26:
						d[Vector3i(x, y, z)] = WIT[0]
						continue
				var c: Color
				if omslag: c = WIT[2] if y == TOP - 6 else (Palet.LILA[2] if y == TOP - 3 else WIT[0])
				else:
					var l := Stof.lap(hoek * 22.0 + 60.0, y + 4.0)
					c = WIT[0] if l[3] else Stof.gewas(l[0], l[1], l[2], l[4])
				d[Vector3i(x, y, z)] = c
	for q: Vector3i in d.keys():                                               # een randje sneeuw op de omslag
		if q.y == TOP and Ruis.vlek(q.x * 1.0, q.z * 1.0, 8.0, 7) > 0.35: d[q + Vector3i(0, 1, 0)] = S[0]
	return _schil(d)

## Overdag hangt diezelfde deken te luchten over het hek van de omloop, links van de deur.
static func luchtdeken(_p := {}) -> Array:
	var d := {}
	const HOOG := 33
	for y in range(8, HOOG + 1):
		for x in range(-24, 25):
			for z in range(-24, 25):
				var hoek := atan2(z, x)
				if hoek < 0.66 or hoek > 2.30: continue
				var onder := 9.0 + sin(hoek * 7.0) * 1.6 + (3.0 if hoek > 1.62 else 0.0)                     # twee banen: de linker hangt wat hoger
				if y < onder: continue
				var af := Vector2(x, z).length()
				var r := 21.3 + sin(hoek * 13.0) * lerpf(1.1, 0.2, clampf((y - 8) / 24.0, 0.0, 1.0))
				if af > r or af < (17.6 if y >= HOOG - 1 else r - 1.7): continue
				var l := Stof.lap(hoek * 20.0 + 41.0, y + 5.0)
				var c := WIT[0] if l[3] else Stof.gewas(l[0], l[1], l[2], l[4])
				if y < onder + 2.0 or hoek < 0.74 or hoek > 2.22: c = WIT[0]
				elif y < onder + 3.0: c = Palet.LILA[2]
				d[Vector3i(x, y, z)] = c
	return _schil(d)

## De rest van de deken: hij sleept nog over de heuvel, tot buiten beeld. (x, z) = het midden van de molen.
static func sleep(_p := {}) -> Array:
	var d := {}
	var hoogte := {}
	for x in range(-52, 26):
		for z in range(-14, 66):
			var dx := (x - z) * 2.0
			var dy := float(x + z)
			if dx > -20.0 or dx < -116.0: continue
			var onder := 33.0 + sin(dx * 0.10) * 3.0 + sin(dx * 0.043 + 1.0) * 4.0       # de voorste rand golft
			var boven := -30.0 + sin(dx * 0.07) * 3.0
			if dy > onder or dy < boven: continue
			var rand := minf(onder - dy, dy - boven)
			var h := 1.5 + 3.4 * minf(1.0, rand / 9.0) + sin(dx * 0.09 + dy * 0.10) * 1.1
			hoogte[Vector2i(x, z)] = [maxi(1, roundi(h)), rand]
	for q: Vector2i in hoogte:
		var h: int = hoogte[q][0]
		var rand: float = hoogte[q][1]
		var l := Stof.lap((q.x - q.y) * 0.75 + 40.0, (q.x + q.y) * 0.8 + 9.0)
		var c := Stof.gewas(l[0], l[1], l[2], l[4])
		if l[3]: c = WIT[0]
		if rand < 3.0: c = WIT[0] if rand > 1.5 else Palet.LILA[2]
		elif rand < 5.0 and Ruis.vlek(q.x, q.y, 6.0, 12) > 0.55: c = S[0]
		for y in range(0 if rand < 2.5 else maxi(0, h - 3), h + 1): d[Vector3i(q.x, y, q.y)] = c
	var v := _schil(d)
	# wat er op een akker staat ligt nu op de deken: struikjes, een hekje, een schoof
	for q: Array in [[-24, 24, 2], [-34, 22, 3], [-10, 29, 2], [-31, 34, 2]]:
		var y: int = hoogte.get(Vector2i(q[0], q[1]), [3])[0]
		Vorm.loof(v, q[0], y + 2, q[1], q[2] + 0.6, q[2] + 0.4, q[2] + 0.6, Palet.LOOF.slice(2, 6), {"zaad": q[0] + 90})
		Vorm.ell(v, q[0], y + 3.4, q[1], q[2], q[2] * 0.6, q[2], S[0], {"e": 2.0, "ymin": y + 4})
	for i in 5:
		var h2 := Vector2i(-19 - i * 3, 14 + i * 3)
		var y2: int = hoogte.get(h2, [3])[0]
		Vorm.bx(v, h2.x, y2 + 1, h2.y, 1, 4, 1, WIT[0])
		if i < 4: Vorm.tak(v, Vector3(h2.x, y2 + 3, h2.y), Vector3(h2.x - 3, y2 + 3 + sin(i * 2.0), h2.y + 3), 0.0, WIT[1])
	return v

## Een punt van de deken over de hooiwagen.
static func punt(_p := {}) -> Array:
	var d := {}
	for x in range(-15, 2):
		for z in range(-11, 12):
			var schuin := x + 13 - absf(z + 1.0) * 0.55
			if schuin > 11.0 or absf(z) > 10.6: continue
			var hoog := 25.0 - pow(absf(z) / 9.5, 3.0) * 10.0 - pow(maxf(0.0, -x - 5.0) / 9.0, 2.0) * 9.0
			var rand := 11.0 - schuin
			var l := Stof.lap(x * 1.2 + 7.0, z * 1.2 + 22.0)
			var c := Stof.gewas(l[0], l[1], l[2], l[4])
			if l[3]: c = WIT[0]
			if rand < 2.0: c = WIT[0]
			for y in range(roundi(hoog) - (5 if absf(z) > 7.0 or x < -10 else 2), roundi(hoog) + 1): d[Vector3i(x, y, z)] = c
	return _schil(d)

# ------------------------------------------------------------------ de slaapmuts

## Nachtblauw met gele sterren, een gele rand en een gele ster aan de punt, zoals de muts van de sterrenuil. Nooit rood met wit: dat is een kerstmuts.
const NACHT: Array = Palet.LUCHT["nacht"]

static func _brei(x: int, y: int, z: int, _t: float) -> Color:
	return NACHT[3] if posmod(z - x, 4) == 0 and posmod(y, 3) > 0 else NACHT[4]

## Sterretjes op het blauw, zoals je ze ziet: een vakje van `vak` breed heeft er een, om en om een ster en een stipje.
static func _sterren(v: Array, vak: int, zaad: int) -> void:
	for q: Dictionary in v:
		if q["k"] != NACHT[3] and q["k"] != NACHT[4]: continue
		var s: int = q["x"] - q["z"]
		var h: int = q["x"] + q["z"] - 2 * int(q["y"])
		var i := floori(float(s) / vak)
		var j := floori(float(h) / vak)
		var g := Ruis.heel(i, j, zaad) & 1023
		var ds := s - i * vak - 3 - g % (vak - 5)
		var dh := h - j * vak - 3 - (g >> 5) % (vak - 5)
		if absi(ds) + absi(dh) <= (2 if posmod(i + j, 2) == 0 else 0): q["k"] = Palet.GEEL[1] if ds == 0 or dh == 0 else Palet.GEEL[2]

## Een gele ster met vijf punten die naar je toe kijkt: midden, straal en scheefstand.
static func _punt_ster(v: Array, m: Vector3i, r: float, scheef := 0.0) -> void:
	var hoek: Array[Vector2] = []
	for i in 10: hoek.append(Vector2.from_angle(-PI / 2 + scheef + i * PI / 5) * (r if i % 2 == 0 else r * 0.52))
	for s in range(-ceili(r) - 1, ceili(r) + 2):
		for h in range(-ceili(r) - 1, ceili(r) + 2):
			var q := Vector2(s, -h)
			if not Geometry2D.is_point_in_polygon(q, PackedVector2Array(hoek)): continue
			for d in 2:
				v.append({"x": m.x + ceili(s / 2.0) + d, "y": m.y + h, "z": m.z - floori(s / 2.0) + d, "k": Palet.GEEL[2] if q.length() < r * 0.5 else Palet.GEEL[3]})

## 0 rust, 1 de punt gaat omhoog, 2 de pompon hangt voor zijn ogen, 3 net zo, een beetje verder.
static func muts(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var baan: Array = [
		[[0, 79, 0], [0, 88, 1], [-2, 93, 7], [-4, 90, 14], [-6, 82, 19], [-7, 75, 21]],
		[[0, 79, 0], [0, 89, 1], [-1, 97, 5], [-2, 100, 11], [-4, 97, 17], [-5, 92, 20]],
		[[0, 79, 0], [1, 88, 1], [6, 92, 4], [12, 88, 7], [15, 78, 9], [15, 68, 9]],
		[[0, 79, 0], [1, 88, 1], [6, 92, 4], [12, 88, 7], [15, 77, 9], [16, 64, 9]]][k]
	var d := {}
	var naast := {}                              # hoe diep een voxel in zijn bol zit: de diepste geeft de streep
	var t := 0.0
	for i in baan.size() - 1:
		var a := Vector3(baan[i][0], baan[i][1], baan[i][2])
		var b := Vector3(baan[i + 1][0], baan[i + 1][1], baan[i + 1][2])
		var n := ceili(a.distance_to(b) / 1.3)
		for s in n:
			var q := a.lerp(b, float(s) / n)
			t += 1.3
			var f := (i + float(s) / n) / 5.0
			var rx := lerpf(14.0, 3.0, pow(f, 0.62))
			var rz := lerpf(11.4, 3.0, pow(f, 0.62))
			var ry := lerpf(9.0, 3.0, pow(f, 0.6))
			for x in range(floori(q.x - rx), ceili(q.x + rx) + 1):
				for y in range(maxi(76, floori(q.y - ry)) if i < 2 else floori(q.y - ry), ceili(q.y + ry) + 1):
					for z in range(floori(q.z - rz), ceili(q.z + rz) + 1):
						var af := pow((x - q.x) / rx, 2) + pow((y - q.y) / ry, 2) + pow((z - q.z) / rz, 2)
						if af > 1.0: continue
						var w := Vector3i(x, y, z)
						if af >= naast.get(w, 9.0): continue
						naast[w] = af
						d[w] = _brei(x, y, z, float(y - 79) * 0.9 if f < 0.30 and q.y < 92 and y < 90 else t + 3.0)
	# de rand: dik en geribbeld
	for y in range(73, 79):
		for x in range(-17, 18):
			for z in range(-15, 16):
				var af := pow(absf(x + 0.5) / (15.2 if y in [73, 78] else 16.0), 2.4) + pow(absf(z) / (12.6 if y in [73, 78] else 13.4), 2.4)
				if af > 1.0 or af < 0.62: continue
				d[Vector3i(x, y, z)] = Palet.GEEL[4] if posmod(x - z, 3) == 0 else Palet.GEEL[3]
	var v := _schil(d)
	_sterren(v, 13, 5)
	# de ster aan de punt
	var e: Array = baan[-1]
	_punt_ster(v, Vector3i(e[0] + 2, e[1] - 5, e[2] + 2), 9.5, 0.2)
	return v

## De muts de dag erna: nat, aan een knijper, recht omlaag. Het voetpunt is de knijper.
static func muts_nat(_p := {}) -> Array:
	var d := {}
	for y in range(-20, 1):
		var r := lerpf(6.4, 1.8, pow(-y / 20.0, 0.8))
		for x in range(-7, 8):
			for z in range(-7, 8):
				if Vector2(x * 1.5, z).length() > r: continue
				d[Vector3i(x, y, z)] = (Palet.GEEL[4] if posmod(z - x, 3) == 0 else Palet.GEEL[3]) if y > -4 else _brei(x, y, z, float(-y))
	var v := _schil(d)
	_sterren(v, 9, 5)
	_punt_ster(v, Vector3i(1, -23, 1), 6.0)
	for z in [-3, 3]: Vorm.bx(v, 1, 0, z, 1, 3, 1, HOUT[3])
	return v

# ------------------------------------------------------------------ de wieken

## Een wiek langs een gebogen lijn in het vlak x = 0. punten: [z, y] vanaf de naaf.
static func _wiek(al: Dictionary, punten: Array, kant: int) -> void:
	var lijn: Array = []
	for i in punten.size() - 1:
		var p0: Vector2 = punten[maxi(0, i - 1)]
		var p3: Vector2 = punten[mini(punten.size() - 1, i + 2)]
		for s in 40: lijn.append((punten[i] as Vector2).cubic_interpolate(punten[i + 1], p0, p3, s / 40.0))
	var langs := 0.0
	var tot := 0.0
	for i in lijn.size() - 1: tot += lijn[i].distance_to(lijn[i + 1])
	for i in lijn.size() - 1:
		var q: Vector2 = lijn[i]
		var u := (lijn[i + 1] as Vector2) - q
		langs += u.length()
		u = u.normalized()
		var m := Vector2(-u.y, u.x) * kant
		for b2 in range(-16, 4):
			var b := b2 / 2.0
			var k = null
			var rang := 0
			if absf(b) <= 0.8:
				k = HOUT[5]
				rang = 3
			elif langs >= 8.0 and b > 0.8:
				k = HOUT[4]
				rang = 1
			elif langs >= 8.0 and b < 0.0 and b >= -7.6:
				if b < -7.0 or fposmod(langs - 8.0, 8.0) < 0.6 or langs > tot - 0.7:
					k = HOUT[4]
					rang = 2
				else: k = Palet.ROOD[1] if langs > tot - 8.0 else WIT[0]
			if k == null: continue
			var c := q + m * b
			var w := Vector2i(roundi(c.x), roundi(c.y))
			if al.has(w) and al[w][1] >= rang: continue
			al[w] = [k, rang]

## De wieken slapen: twee hangen als armen over de deken. kant "links" of "rechts" (daar zit de naaf bij). 0 en 1 ademen; 2 en 3: links krabt aan de muts, rechts zwaait.
static func arm(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var links: bool = p.get("kant", "rechts") == "links"
	var v: Array = []
	var al := {}
	var a := 1.0 if k == 1 else 0.0
	var lijn: Array
	if links:
		lijn = [Vector2(0, 0), Vector2(14, 4 + a), Vector2(28, 3 + a), Vector2(34, -11 + a), Vector2(35, -31 + a)]
		if k == 2: lijn = [Vector2(0, 0), Vector2(16, 3), Vector2(31, 9), Vector2(36, 22), Vector2(27, 34)]
		if k == 3: lijn = [Vector2(0, 0), Vector2(16, 3), Vector2(32, 9), Vector2(38, 24), Vector2(30, 38)]
	else:
		lijn = [Vector2(0, 0), Vector2(-12, 1 + a), Vector2(-21, -9 + a), Vector2(-25, -25 + a), Vector2(-25, -40 + a)]
		if k == 2: lijn = [Vector2(0, 0), Vector2(-12, 0), Vector2(-22, 3), Vector2(-29, 12), Vector2(-30, 23)]
		if k == 3: lijn = [Vector2(0, 0), Vector2(-12, 0), Vector2(-23, 1), Vector2(-33, 7), Vector2(-40, 16)]
	_wiek(al, lijn, -1 if links else 1)
	for c in al:
		v.append({"x": 0, "y": c.y, "z": c.x, "k": al[c][0]})
		if al[c][1] == 3: v.append({"x": 1, "y": c.y, "z": c.x, "k": HOUT[4]})
	if not links:
		Vorm.bx(v, -1, -2, -2, 4, 5, 5, HOUT[5])
		Vorm.bx(v, 3, -1, -1, 1, 3, 3, Palet.GEEL[2])
	return v

static func wieken(p := {}) -> Array: return Oud.wieken(p)

# ------------------------------------------------------------------ de slaapsteen

const BREUK := [Color("#6A6288"), Color("#5C5479"), Color("#4C4468")]      ## het verse breukvlak van de slaapsteen

## De slaapsteen met de windkrul en de regels. Rechts is er een hap uit, zo rond als een helm, en zo hoog als het kleintje komt als hij buigt (slapers/kunstjes.gd, steen_tik).
static func slaapsteen(_p := {}) -> Array:
	var v: Array = []
	var st: Array = Palet.STEEN
	for y in 29:
		var half := 8.6 - 0.06 * y if y < 18 else 7.6 * sqrt(maxf(0.0, 1.0 - pow((y - 18) / 11.2, 2.4)))
		for z in range(-9, 10):
			var af := absf(z + 0.6 * sin(y * 0.45 + 1.0))
			if af > half: continue
			var diep := 3.4 if af < half - 1.2 else 2.4
			for x in range(-3, 4):
				if absf(x) > diep: continue
				# een ronde beet uit de rand: helemaal weg waar hij het diepst is, en daaromheen een donkere kom waar de achterkant nog staat
				var hap := Vector2(z + 9.6, y - 9.4).length() + 0.5 * sin(atan2(y - 9.4, z + 9.6) * 7.0)
				if hap < 3.4 or (hap < 7.6 and x > -2): continue
				var r := Ruis.punt(z >> 1, y / 3, 6)
				var k: Color = st[1] if r < 0.55 else (st[2] if r < 0.85 else st[0])
				if hap < 7.6: k = BREUK[0] if r < 0.6 else BREUK[1]                                       # vers gebroken: donker, dan zie je hem ook tegen de sneeuw
				elif hap < 8.8 and x > 0: k = BREUK[2]                                                    # en een donkere lijn langs de hele bocht
				v.append({"x": x, "y": y, "z": z, "k": k})
	for r: Array in [[25, "...xx....."], [24, "..x..x...."], [23, ".....x...."], [22, "xxxxx....."], [20, "xxxxxxx..."], [19, ".......x.."], [18, "....x..x.."], [17, ".....xx..."],
			[12, "xx.xxx.xx.x"], [8, "xxx.xx.xxx"], [4, "xx.xxxx.xx"]]:
		var t: String = r[1]
		for i in t.length():
			if t[i] == "x": Oud._kras(v, r[0], (7 if r[0] > 14 else 6) - i, Palet.BLAUW[4] if r[0] > 14 else st[5])
	# sneeuw op zijn kop, en een kraagje aan zijn voet
	var top := {}
	for q in v: top[Vector2i(q["x"], q["z"])] = maxi(top.get(Vector2i(q["x"], q["z"]), 0), q["y"])
	for w: Vector2i in top:
		if w.y > -1 and top[w] > 20: Vorm.bx(v, w.x, top[w] + 1, w.y, 1, 2 if absi(w.y - 1) < 5 else 1, 1, S[0])
	for q in [[5, -8, 2.6], [6, 1, 2.2], [5, 8, 3.2], [0, 11, 2.6]]: Vorm.ell(v, q[0], 0.2, q[1], q[2], q[2] * 0.7, q[2], S[0], {"e": 2.2, "ymin": 0})
	# het stukje dat eraf viel
	for q in [[7, -7, 2.1, 1], [11, -5, 1.5, 2], [8, -2, 1.1, 1], [13, -9, 0.9, 1]]: Vorm.ell(v, q[0], 0.6, q[1], q[2], q[2], q[2], st[q[3]] if q[2] < 2.0 else st[2], {"e": 2.4, "ymin": 0})
	return v

# ------------------------------------------------------------------ wat er verder staat

## De hooiwagen van de molen; wie erin woont slaapt, en eet door.
static func hooiwagen(p := {}) -> Array:
	var v: Array = Oud.hooiwagen(p)
	if int(p.get("beeld", 0)) in [2, 3]:
		var laag := 99
		for q in v: if q["k"] == Oud.OOG: laag = mini(laag, q["y"])
		for q in v:
			if q["k"] == Oud.OOG: q["k"] = Oud.OOG if q["y"] == laag else Oud.EZEL[1]
			elif q["k"] == WIT[0] and q["x"] == 12: q["k"] = Oud.OOG if q["y"] == laag else Oud.EZEL[1]
	return v

## De ronde hoop met een rond deksel van aarde. 0 dicht, 1 op een kier, 2 open: niemand, 3 zijn thee: een kopje met ijs erop.
static func molshoop(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.loof(v, 0, 0, 0, 8.4, 6.0, 8.0, Palet.AARDE.slice(0, 5), {"ruw": 0.36, "zaad": 5})
	for i in range(v.size() - 1, -1, -1): if v[i]["y"] < 0: v.remove_at(i)
	if k > 0:
		for q in v: if q["y"] >= 5 and Vector2(q["x"] - 0.5, q["z"] - 0.5).length() < 4.2: q["k"] = Palet.AARDE[5]
		var om := 3 if k == 1 else 7
		for z in range(-4, 5):
			for y in om + 1:
				if absi(z) + maxi(0, y - 4) < 5: Vorm.bx(v, -4, 6 + y, z, 1, 1, 1, Palet.AARDE[1 if posmod(y + z, 3) else 2])
	if p.get("thee", false):
		for q in thee(): v.append({"x": q["x"], "y": int(q["y"]) + 7, "z": q["z"], "k": q["k"]})
	return v

static func thee(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.4, 1, WIT[1])
	Vorm.cil(v, 0, 1, 0, 2.6, 4, Palet.MINT[2])
	Vorm.cil(v, 0, 4, 0, 2.6, 1, WIT[0])
	Vorm.cil(v, 0, 5, 0, 1.7, 1, Palet.BLAUW[0])
	Vorm.bx(v, -1, 2, 3, 1, 2, 1, WIT[0])
	return v

## Een stallantaarn op een bergje sneeuw. aan of uit.
static func lantaarn(p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 0, 0, 4.2, 2.4, 4.2, S[0], {"e": 2.2, "ymin": 0})
	for q in Vier.lantaarn({"aan": p.get("aan", true), "klein": true}):
		q["y"] = int(q["y"]) + 2
		v.append(q)
	return v

## Bij elke snurk komt er een wolkje meel door de kier. 0 niets, 1 .. 4 groter en hoger, 5 weg.
static func meelwolk(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k in [0, 5]: return leeg()
	var bol: Array = [[[0, 0, 3]], [[2, -3, 4], [6, -2, 3]], [[4, -7, 5], [10, -6, 4], [7, -11, 3]], [[7, -13, 4], [13, -12, 3], [10, -17, 2]]][k - 1]
	var img := Image.create_empty(24, 28, false, Image.FORMAT_RGBA8)
	for y in 28: for x in 24:
		var b := -1.0
		for q: Array in bol: b = maxf(b, 1.0 - Vector2(x - 3 - q[0], y - 22 - q[1]).length() / (q[2] + 0.3))
		if b < 0.0 or (k == 4 and (x + y) % 2): continue
		img.set_pixel(x, y, WIT[0] if b > 0.25 else WIT[2])
	return Art.Plaat.new(img, -3, -22)

## Onder de deken woont een haas. 0 niets, 1 een bult, 2 de lap gaat omhoog, 3 een haas, 4 hij knippert.
static func haas(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return leeg()
	var i: Image = _haas(p).img                     # twee keer zo groot, met ronde hoeken
	var b := i.get_width()
	var h := i.get_height()
	var uit := Image.create_empty(b * 2, h * 2, false, Image.FORMAT_RGBA8)
	var q := func(x: int, y: int) -> Color: return i.get_pixel(x, y) if x >= 0 and y >= 0 and x < b and y < h else Color(0, 0, 0, 0)
	for y in h: for x in b:
		var e: Color = q.call(x, y)
		var n: Color = q.call(x, y - 1)
		var z: Color = q.call(x, y + 1)
		var w: Color = q.call(x - 1, y)
		var o: Color = q.call(x + 1, y)
		uit.set_pixel(x * 2, y * 2, w if w == n and w != z and n != o else e)
		uit.set_pixel(x * 2 + 1, y * 2, o if n == o and n != w and o != z else e)
		uit.set_pixel(x * 2, y * 2 + 1, w if w == z and w != n and z != o else e)
		uit.set_pixel(x * 2 + 1, y * 2 + 1, o if z == o and w != z and n != o else e)
	return Art.Plaat.new(uit, -b, -h * 2)

static func _haas(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k == 0: return leeg()
	var d: Color = Palet.LILA[4]
	var kl := {"r": Palet.ROZE[1], "R": Palet.ROZE[2], "w": WIT[0], "L": Palet.LILA[2], "l": Palet.LILA[1], "k": OOG, "d": d, "g": Palet.GROT[4], "G": Palet.GROT[3],
		"b": Color("#C9A07A"), "B": Color("#A87F63"), "c": Color("#F3DFC4"), "p": Palet.ROZE[2], "y": Palet.GEEL[2]}
	if k == 1: return Teken.vel(["..........wwwwww..........", ".......wwwrRrRrRwww.......", ".....wwrRrRrRrRrRrRww.....", "...wwLlLrRrRrRrRrRLlLww...", "..wLlLlLlrRrRrRrRlLlLlLw..", ".wwlLlLlLwwwwwwwwLlLlLlww."], kl, 0, 0)
	if k == 2: return Teken.vel(["..........wwwwww..........", ".......wwwrRrRrRwww.......", ".....wwrRrRrRrRrRrRww.....", "...wwLlLrRrRrRrRrRLlLww...", "..wLlLlLlrRrRrRrRlLlLlLw..", ".wLlLwwwwwwwwwwwwwwwwLlLw.", ".wwwwggggggggggggggggwwww.",
		".wwgggGggwwggggwwggGggggw.", ".wggggggggwkggwkgggggggww.", "..wggggggggggggggggggggw.."], kl, 0, 0)
	var oog := "bwkbbwkb" if k == 3 else "bbbbbbbb"
	var oog2 := "bkkbbkkb"
	return Teken.vel([".......BB......BB.........", "......BpbB....BbpB........", "......BpbB....BbpB........", "......BpbB....BbpB........", ".......BpbB..BbpB.........", ".......BpbB..BbpB.........", "........BbbbbbbB..........", ".......Bbbbbbbbbb.........",
		".......B%s.........." % oog, ".......B%s.........." % oog2, ".......BbccRRccbB.........", "....wwwwbccccccbwwwww.....", "..wwLlLwwwcccccwwwLlLww...", ".wLlLlLlrRwwwwwrRlLlLlLw..", ".wwLlLlrRrRrRrRrRrLlLlww..", "..wwwwwwwwwwwwwwwwwwwww..."], kl, 0, 0)

## Helemaal vooraan: een bank sneeuw met droge halmen.
static func sneeuwrand(p := {}) -> Art.Plaat:
	var b: int = p.get("b", 74)
	var img := Image.create_empty(b, 64, false, Image.FORMAT_RGBA8)
	for i in 9:
		var x := 6 + i * 4 + Ruis.heel(i, 1, 3) % 3
		var h := 40 - absi(i - 3) * 3 + Ruis.heel(i, 2, 3) % 7 - i
		var krom := (Ruis.punt(i, 3, 3) - 0.35) * 9.0 + (i - 3)
		for y in h:
			var xx := x + roundi(krom * pow(float(y) / h, 2.0))
			if xx < 1 or xx >= b - 2: continue
			img.set_pixel(xx, 60 - y, Palet.ZAND[4 if y < h - 9 else 3])
			if y >= h - 9:                                                     # de aar, met sneeuw erop
				img.set_pixel(xx + 1, 60 - y, Palet.GEEL[4 if y % 2 else 3])
				img.set_pixel(xx - 1, 60 - y, Palet.GEEL[3 if y % 2 else 2])
			if y >= h - 2: for s in [-1, 0, 1, 2]: img.set_pixel(xx + s, 60 - y, S[0])
	for x in b:
		var top := 58.0 - sqrt(maxf(0.0, 1.0 - pow((x - b * 0.18) / (b * 0.80), 2.0))) * 15.0 + sin(x * 0.31) * 1.2
		for y in range(maxi(0, roundi(top)), 64):
			if x > b * 0.97: continue
			img.set_pixel(x, y, S[0] if y < top + 3 else (S[1] if y < top + 8 + sin(x * 0.2) * 2.0 else S[2]))
	return Art.Plaat.new(img, 0, -63)
