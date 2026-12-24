# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bontmuts met oorflappen als ding: aan een lijn, op een schoorsteen, op een molen, op een sneeuwdier. (Op een dier: kern/bontmuts.gd, dezelfde tinten.)
## Een ronde kap in de kleur van wie hem draagt, zonder punt en zonder bol, een omgeslagen klep van bruin bont, twee oorflappen met een koordje en een kwastje.
##   lijf(o) + kwasten(v, o)   voxels, alle maten
##   prent(t, x, y, h, kap, o) met het penseel, voor een tasplaatje of een muts aan een haak
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
## Licht, midden, donker en de rand die hem los houdt van wat erachter staat.
const BONT := [Color("#E2AB55"), Palet.GEEL[4], Palet.GEEL[5], Palet.HOUT[5]]
const W := 0.70711

static func tabel() -> Dictionary: return {}                                       ## geen model op zichzelf: elke plek geeft zijn eigen kleur mee

## Zo klein als hij nog leesbaar is: 11 breed, 13 hoog, zonder omtrek. l, p en P: de kap; z: zwaai (-1 .. 1).
const MINI := ["....lpp....", "..llpppP...", ".llpppppPP.", ".lpppppppP.", ".lpppppppP.", "abbbbbbbbbc", "abcbbcbbcbc", "abb.....bbc", "abc.....bbc", "abb.....bbc", ".bc.....bc.", ".p.......p.", ".P.......P."]
static func mini(kap: Array, z := 0) -> Array:
	var rij: Array = []
	for j in MINI.size(): rij.append(MINI[j] if j < 8 or z == 0 else ("." + MINI[j].left(-1) if z > 0 else MINI[j].substr(1) + "."))
	return [rij, {"l": kap[0], "p": kap[1], "P": kap[2], "a": BONT[0], "b": BONT[1], "c": BONT[2]}]

## Een plukje bont: een lok van zes breed loopt schuin omlaag, met een lichte punt en een donkere kier.
static func pluk(s: int, h: int) -> Color:
	var lok := posmod(s + floori(h / 5.0) * 2, 6)
	var i := floori((s + floori(h / 5.0) * 2) / 6.0)
	if lok == 0 and posmod(h, 5) < 3: return BONT[2]
	return BONT[0] if posmod(h, 5) > 2 and lok < 5 and Ruis.punt(i, floori(h / 5.0), 9) < 0.62 else BONT[1]

## De kap, het bont en de flappen (van bont; op de molen zijn ze zo groot dat er een vak in de kleur van de kap in past). Het punt (0, 0, 0) is het midden van de onderrand. u loopt van links naar rechts zoals je hem ziet, w komt naar je toe.
## o: kap (Callable (x, y, z) -> Color, of een Color), m (de maat; 1.0 is de molen, straal 20; 0.4 een schoorsteen), op (hoogte), wijd (0 .. 1: zo ver waaien de
## flappen op), klep (zoveel zakt de klep), bol (rekt de kap op), voor ("" = naar je toe, "x" = naar +x), lang (1.0: hoe lang de flappen zijn), zij (de flappen schuiven zoveel voxels naar rechts, voor een
## kop die half opzij kijkt), alleen_flap (zonder kap en klep), vol (klein en toch van ver te zien: een hogere klep en brede, ronde flappen).
static func lijf(o := {}) -> Array:
	var op: int = o.get("op", 0)
	var zak: float = o.get("klep", 0.0)
	var wijd: float = o.get("wijd", 0.0)
	var m: float = o.get("m", 1.0)
	var bol_: float = o.get("bol", 1.0)
	var kap = o["kap"]
	var kleur := func(x: int, y: int, z: int) -> Color: return kap.call(x, y, z) if kap is Callable else kap
	var recht: bool = o.get("voor", "") == "x"
	var groot := m > 0.8
	var vol: bool = o.get("vol", false)
	var kh: float = 20.0 if groot else 27.0                                        # klein: een hogere kap, een lagere klep en smallere flappen, dan lees je hem op een telefoon
	var fb: float = 1.0 if groot else (1.22 if vol else 0.80)
	var d := {}
	var n := ceili(25.0 * m * maxf(1.0, bol_)) + 1
	for x in range(-n, n + 1):
		for z in range(-n, n + 1):
			var u: float = (float(-z) if recht else (x - z) * W) / m
			var w: float = (float(x) if recht else (x + z) * W) / m
			var r := Vector2(u / 18.0, w / (15.6 if w > 0.0 else 12.6)).length() / bol_
			for y in ceili((kh + 8.0) * m * bol_):                                       # de kap: rond en vol
				var t := maxf(0.0, (y / m - 5.0) / (kh * bol_))
				if pow(r, 2.2) + pow(t, 2.0) > 1.0: continue
				d[Vector3i(x, y + op, z)] = kleur.call(x, y, z)
			var rond := Vector2(u / 20.0, w / (18.4 if w > 0.0 else 14.6)).length() / bol_   # het bont: rondom een rol, vooraan een hoge klep
			var voor := clampf((w + 2.0) / 9.0, 0.0, 1.0)
			var top := m * (7.0 + voor * ((8.6 if groot else (10.0 if vol else 6.4)) - pow(absf(u) / 15.0, 4.0) * 5.0))
			var onder := -m * voor * zak
			for y in range(floori(onder), ceili(top) + 1):
				var ruig := Ruis.punt(x - z, floori((y + 74) / 3.0), 4) * 0.05
				var bol := pow(absf((y - (top + onder) / 2.0) / ((top - onder) / 2.0 + 0.6)), 4.0) * 0.13
				if rond > 1.0 + ruig - bol or rond < 0.74: continue
				var c := pluk(x - z, y + 74)
				if y <= onder + 0.8 or y >= top - 0.6 and groot: c = BONT[2] if y > onder else BONT[3]
				d[Vector3i(x, y + op, z)] = c
	if o.has("alleen_flap"): d = {}
	var zij: float = o.get("zij", 0.0)
	n = ceili(32.0 * m * maxf(1.0, bol_) + absf(zij))
	var laag := roundi(41.0 * m * o.get("lang", 1.0))
	for kant: int in [-1, 1]:                    # de oorflappen
		for y in range(0, laag + 1):
			var t := float(y) / laag
			var mu := m * kant * (18.4 * lerpf(1.0, bol_, 0.8) + 3.0 * t + wijd * t * t * 15.0) + zij
			var hoog := roundi(5 * m) - y + op + roundi(wijd * t * t * 12.0 * m)
			var half := m * fb * (6.6 + 1.4 * sin(t * PI))
			if t > (0.60 if vol else 0.74): half *= sqrt(maxf(0.0, 1.0 - pow((t - (0.60 if vol else 0.74)) / (0.41 if vol else 0.27), 2.0)))
			for x in range(-n, n + 1): for z in range(-n, n + 1):
				var u: float = (float(-z) if recht else (x - z) * W) - mu
				var w: float = float(x) if recht else (x + z) * W
				if absf(u) > half + Ruis.punt(x - z, y / 2, 6) * 0.7 or w < m or w > maxf(m * (6.4 - pow(absf(u / m) / 8.0, 2.0) * 2.4), 2.4): continue
				var c := pluk(x - z, -y)
				if groot and absf(u) < half - 3.2 and t < 0.86 and w > 4.0 * m: c = kleur.call(x, y, z)
				elif absf(u) > half - (1.0 if groot else 0.4) or t > 0.97: c = BONT[3]
				d[Vector3i(x, hoog, z)] = c
	if vol:                                                                        # een tint lichter: in de nacht wordt bruin naast blauwe sneeuw erg donker
		var licht := {BONT[0]: BONT[0].lerp(Color.WHITE, 0.10), BONT[1]: BONT[0], BONT[2]: BONT[1]}
		for q: Vector3i in d: d[q] = licht.get(d[q], d[q])
	var v: Array = []                                                              # de grote: alleen wat je ziet, een voxel met buren rechts, links en boven mag weg
	for q: Vector3i in d:
		if groot and d.has(q + Vector3i(1, 0, 0)) and d.has(q + Vector3i(0, 1, 0)) and d.has(q + Vector3i(0, 0, 1)): continue
		v.append({"x": q.x, "y": q.y, "z": q.z, "k": d[q]})
	return v

## Aan elke flap een koordje met een kwast. o als bij lijf, met: koord [licht, donker], band (het bandje om de kwast).
static func kwasten(v: Array, o := {}) -> void:
	var m: float = o.get("m", 1.0)
	var wijd: float = o.get("wijd", 0.0)
	var k: Array = o["koord"]
	var recht: bool = o.get("voor", "") == "x"
	for kant: int in [-1, 1]:
		var u := m * kant * (18.4 * lerpf(1.0, o.get("bol", 1.0), 0.8) + 3.2 + wijd * 16.0) + float(o.get("zij", 0.0))
		var y0: int = roundi(m * (6.0 - 41.0 * o.get("lang", 1.0) + wijd * 12.0)) + o.get("op", 0)
		var x0 := roundi(4.0 * m) if recht else roundi((u + 4.0 * m) * W)
		var z0 := roundi(-u) if recht else roundi((4.0 * m - u) * W)
		for y in roundi(8 * m): Vorm.bx(v, x0, y0 - y, z0, 1, 1, 1, k[1] if y % 3 == 0 else k[0])
		y0 -= roundi(8 * m)
		if m > 0.8:
			Vorm.ell(v, x0, y0 - 1, z0, 1.9, 1.6, 1.9, o["band"])
			for y in 7: Vorm.cil(v, x0, y0 - 3 - y, z0, 1.7 + y * 0.18, 1, k[0])
		else:
			Vorm.bx(v, x0 - 1, y0 - 1, z0 - 1, 2, 1, 2, o["band"])
			for y in maxi(2, roundi(7 * m)): Vorm.bx(v, x0 - 1, y0 - 2 - y, z0 - 1, 2, 1, 2, k[0])

## De hele muts op een punt, in een kleur (kap, met een tint donkerder in de ribbels): op een sneeuwdier, een stok, een inktvis. m = de maat, zie lijf.
static func zet(v: Array, x: int, y: int, z: int, m: float, kap: Array, o := {}) -> void:
	var p := o.merged({"m": m, "kap": func(a: int, _y: int, c: int) -> Color: return kap[1 if posmod(c - a, 3) == 0 else 0], "koord": kap, "band": kap[1]})
	var w := lijf(p)
	kwasten(w, p)
	for q in w: v.append({"x": q["x"] + x, "y": q["y"] + y, "z": q["z"] + z, "k": q["k"]})

## Een hele kleine, voor een muisje of een slak: kern/bontmuts.gd. kijkt 0 = naar +x, 1 = naar +z.
static func klein(v: Array, x: float, y: float, z: float, r: float, kl: Color, kijkt := 0, o := {}) -> void:
	load("res://kern/bontmuts.gd").voxels(v, x, y, z, r, o.merged({"kl": kl, "kijkt": kijkt}))

## Getekend met het penseel, recht van voren: (x, y) is het midden van de onderrand van de klep, h de halve breedte (4 .. 14), kap een rij van licht naar donker.
## o: zwaai (de flappen gaan zoveel opzij), lang (hoe ver de flappen hangen, in halve breedtes), hoog (rekt de kap, voor een laag sneeuw erop), kwast (false = zonder).
static func prent(t, x: float, y: float, h: float, kap: Array, o := {}) -> void:
	var z: float = o.get("zwaai", 0.0)
	var l: float = h * o.get("lang", 1.0)
	var rij := [BONT[0], BONT[0], BONT[1], BONT[2], BONT[3]]
	var fb := maxf(1.4, h * 0.27)                                                  # de halve breedte van een flap
	for s: float in [-1.0, 1.0]:
		var x0 := x + s * (h - fb * 0.6)
		var x1 := x0 + z + s * h * 0.06
		if o.get("kwast", true):
			t.st([[x1, y + l - 1.0], [x1 + z * 0.3, y + l + h * 0.24]], 1.0, [kap[3]], {"lijn": false})
			t.bk(x1 + z * 0.3 - 1.0, y + l + h * 0.22, x1 + z * 0.3 + 1.0, y + l + h * 0.22 + maxf(2.0, h * 0.24), [kap[2]], {"toon": 0})
		t.vh([[x0 - fb, y - h * 0.3], [x0 + fb, y - h * 0.3], [x1 + fb * 1.1, y + l * 0.66], [x1 + fb * 0.6, y + l], [x1 - fb * 0.6, y + l], [x1 - fb * 1.1, y + l * 0.66]], rij, {"toon": 2})
	var boog: Array = [[x - h * 0.94, y - 0.4]]                                    # de kap: een halve bol
	for i in 17: boog.append([x - cos(i * PI / 16.0) * h * 0.94, y - h * 0.40 - sin(i * PI / 16.0) * h * 1.12 * o.get("hoog", 1.0)])
	t.vh(boog + [[x + h * 0.94, y - 0.4]], kap, {"toon": 2, "bol": true})
	var kh := maxf(2.2, h * 0.46)
	t.bk(x - h * 0.92, y - kh, x + h * 0.92, y + 0.2, rij, {"toon": 1, "rond": kh * 0.4})
	if h >= 8.0:                                                                    # plukjes in het bont
		for i in int(h * 0.55): t.stip([[int(x - h * 0.72 + i * 2.8), int(y - kh * (0.75 if i % 2 else 0.40))], [int(x - h * 0.72 + i * 2.8), int(y - kh * (0.75 if i % 2 else 0.40)) + 1]], BONT[2])
