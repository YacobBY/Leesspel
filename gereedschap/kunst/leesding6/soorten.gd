# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/leesding.gd"
## De leesdingen van aflevering 6; onderdelen/leesding.gd roept ze aan (zelfde afspraken: elke functie geeft [penseel, tekstvlak]):
##   steenrij   een gevlochten mat met per regel drie platte stenen op een rij; onder "stenen" in de .json staat per steen [x, y, b, h] voor zijn woord.
##              `steen_licht#0..2` (voetpunt in het midden, op x = STEEN_X en de helft van de regel) ligt eroverheen als woord 1, 2 of 3 gelezen is
##   donker     een donker blad met wortels, en oogjes in de rand; hierop zijn de letters licht (Color f3ecff, gelezen ffd76a). Het snoer tekent het spel
##   rug        een opengevouwen brief op een stapeltje dichte: het rode zegel is gebroken
##   zak        een jute zak met een touw om zijn hals en een lichte lap
##   maan       de volle maan in de ronde koperen kijker, met sterren in de hoeken
const NACHT := [Color("#6A638A"), Color("#575073"), Color("#48425F"), Color("#3E3957"), Color("#342F4B"), Color("#29253D")]
const JUTE := [Color("#F0DDB4"), Color("#E2C795"), Color("#D0AF7C"), Color("#B69163"), Color("#94724F"), Color("#735742")]

# ------------------------------------------------------------------ de mat met drie stenen op een rij

static func steenrij(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 30)
	var y1 := h + 27.0
	# franje links en rechts
	for i in int((y1 - 8) / 5.0):
		for x: float in [0.0, 1.0]: t.st([[8 if x < 1 else 244, 8 + i * 5.0], [1.6 if x < 1 else 250.4, 9 + i * 5.0 + (i % 2)]], 2.6, Palet.ZAND, {"toon": 3})
	t.vh(_rand(7, 3, 245, y1, 0.8, 13, 81 + n, 4), Palet.ZAND, {"toon": 4})
	t.vh(_rand(9, 4, 243, y1 - 3, 0.6, 13, 85 + n, 4), [Palet.ZAND[2]], {"lijn": false})
	t.verf(Rect2i(8, 3, 237, int(y1)), func(x: int, y: int, k: Color):          # het vlechtwerk: blokjes om en om
		if k != Palet.ZAND[2]: return k
		var om := ((x / 6) + (y / 5)) % 2 == 0
		var rand := x < 18 or x > 233 or y < 12 or y > y1 - 11
		if rand: return Palet.MOS[2] if om else (Palet.MOS[1] if (x + y) % 5 else Palet.MOS[3])
		if (x % 6 == 0 and om) or (y % 5 == 0 and not om): return Palet.ZAND[3]
		return Palet.ZAND[1] if om else Palet.ZAND[0].lerp(Palet.ZAND[1], 0.4))
	for i in 9:                                                                # glinsterende streepjes
		var x := 24 + int(Ruis.punt(i, 1, 6) * 200)
		var y := 14 + int(Ruis.punt(i, 2, 6) * (h - 4))
		t.stip([[x, y], [x + 1, y], [x + 2, y]], Palet.GEEL[1])
	var plek: Array = []
	for rij in n:
		var cy := 15.0 + h * (rij + 0.5) / n
		for i in 3:
			var cx: float = STEEN_X[i]                          # waar de woorden van "Dag, lieve soep!" vanzelf komen
			var br: float = STEEN_B[i]
			plek.append([int(cx - br) + 3, int(cy) - 15, int(br * 2) - 6, 28])
			_steen(t, cx, cy, i + rij * 3, false, br)
	return [t, [22, 15, 208, h], plek]

const STEEN_X := [68.0, 123.0, 181.0]
const STEEN_B := [27.0, 26.5, 30.5]

static func _steen(t: Penseel, cx: float, cy: float, k: int, licht: bool, br := 32.5) -> void:
	var r: Array = Palet.STEEN if not licht else [Color("#FFFDF0"), Color("#FFF6CC"), Color("#FBD673"), Color("#EDB952"), Color("#D0964A"), Color("#A97648")]
	var p := func(f: float, dy: float) -> Array:
		var uit := []
		for i in 14:
			var a := TAU * i / 14.0
			var s := 1.0 + (Ruis.punt(i, k, 5) - 0.5) * 0.07
			uit.append([cx + signf(cos(a)) * pow(absf(cos(a)), 0.62) * (br - 32.5 * (1.0 - f)) * s, cy + dy + signf(sin(a)) * pow(absf(sin(a)), 0.7) * 20.5 * f * s])
		return uit
	t.vh(p.call(1.0, 1.6), r, {"toon": 4})
	t.vh(p.call(1.0, -1.0), r, {"toon": 2})
	t.vh(p.call(0.91, -1.4), [r[0]], {"lijn": false})
	t.verf(Rect2i(int(cx) - 34, int(cy) - 23, 68, 46), func(x: int, y: int, c: Color): return r[0].lerp(r[1], 0.5) if c == r[0] and Ruis.wolk(x, y, 11.0, 4 + k) > 0.68 else c)

static func steen_licht(i: int) -> Image:
	var t := Penseel.new(68, 46)
	_steen(t, 34, 23, i, true, STEEN_B[i])
	return t.klaar(false)

# ------------------------------------------------------------------ het donkere blad

static func donker(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 34)
	var y1 := h + 31.0
	t.vh(_rand(2, 3, 250, y1, 2.2, 17, 91 + n, 9), Palet.AARDE, {"toon": 4})
	t.vh(_rand(9, 10, 243, y1 - 7, 2.0, 15, 95 + n, 9), NACHT, {"toon": 4})
	t.vh(_rand(11, 12, 241, y1 - 9, 1.6, 15, 95 + n, 9), [NACHT[3]], {"lijn": false})
	t.verf(Rect2i(0, 0, B, h + 34), func(x: int, y: int, k: Color):
		if k == NACHT[3]: return NACHT[3].lerp(NACHT[4], 0.6) if Ruis.wolk(x, y, 26.0, 9) > 0.62 else k
		if k == Palet.AARDE[4]:
			var g := Ruis.vlek(x, y, 7.0, 5)
			return Palet.AARDE[3] if g > 0.66 else (Palet.AARDE[5] if g < 0.26 else k)
		return k)
	# wortels kruipen over de rand
	for q in [[[[0, 26], [10, 20], [20, 9], [40, 6], [58, 10]], 3.4], [[[252, 18], [240, 16], [226, 8], [204, 7]], 3.0], [[[2, y1 - 16], [12, y1 - 9], [30, y1 - 5], [52, y1 - 8]], 3.2], [[[250, y1 - 30], [243, y1 - 16], [226, y1 - 5], [198, y1 - 4]], 3.0]]:
		t.slinger(q[0], q[1], Palet.HOUT, {"toon": 5})
	for q in [[26, 8, 1.0], [214, 8, -1.0]]: t.st([[q[0], q[1]], [q[0] + 7 * q[2], q[1] + 8]], 1.8, Palet.HOUT, {"toon": 5})
	# oogjes in de rand: rond, met een lichtje, nooit boos
	for q in [[70, 6.6, 2.6], [170, 6.0, 2.2], [4.6 + 1.4, 58, 2.0], [92, y1 - 3.6, 2.4], [150, y1 - 3.2, 2.0], [246.6, 52, 2.2]]:
		var staand: bool = q[0] < 10 or q[0] > 240
		for s: float in [-1.0, 1.0]:
			var x: float = q[0] + (s * q[2] * 1.45 if not staand else 0.0)
			var y: float = q[1] + (s * q[2] * 1.45 if staand else 0.0)
			t.ov(x, y, q[2], q[2], [Color("#FFF3B8")], {"lijn": false})
			t.stip([[int(x), int(y)]], NACHT[5])
	# een paddenstoeltje dat zelf licht geeft
	for q in [[226, y1 - 2.0, 1.0], [234, y1 - 1.0, 0.7]]:
		t.bk(q[0] - 1.6 * q[2], q[1] - 7 * q[2], q[0] + 1.6 * q[2], q[1], Palet.WITHOUT, {"toon": 1})
		t.vh([[q[0] - 5.6 * q[2], q[1] - 6 * q[2]], [q[0] - 3.4 * q[2], q[1] - 11 * q[2]], [q[0] + 3.4 * q[2], q[1] - 11 * q[2]], [q[0] + 5.6 * q[2], q[1] - 6 * q[2]]], Palet.MINT, {"toon": 1})
	return [t, [20, 17, 212, h]]

# ------------------------------------------------------------------ een brief op een stapel dichte

static func rug(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 40)
	var y1 := h + 35.0
	# de dichte brieven eronder
	for q in [[[14, 8], [250, 14], [246, y1 + 2], [10, y1 - 5]], [[3, 12], [240, 5], [246, y1 - 3], [7, y1 + 3]]]:
		t.vh(q, PAPIER, {"toon": 3})
	# de klep van deze staat open
	t.vh([[14, 16], [40, 4], [126, 1], [212, 4], [238, 16]], PAPIER, {"toon": 3})
	t.vh(_rand(8, 13, 244, y1 - 2, 0.8, 17, 41 + n, 3), PAPIER, {"toon": 4})
	t.vh(_rand(8, 12, 244, y1 - 5, 0.8, 17, 41 + n, 3), PAPIER, {"toon": 1})
	t.verf(Rect2i(0, 12, B, h + 24), func(x: int, y: int, k: Color):
		if k != PAPIER[1]: return k
		if y == 14 or x == 126: return PAPIER[2]
		if x == 127: return PAPIER[0]
		return PAPIER[2].lerp(PAPIER[1], 0.4) if Ruis.wolk(x, y, 28.0, 8) > 0.82 else k)
	# het gebroken zegel: twee helften
	t.vh([[116, 4.6], [119, 1.6], [124.6, 1.0], [122.6, 5.4], [125, 9], [122.4, 14.6], [117.6, 13], [115.4, 9]], Palet.ROOD, {"toon": 2})
	t.vh([[128.4, 1.4], [133.4, 2.4], [136.6, 7], [135, 12.4], [130, 15], [127, 14.4], [129.4, 9.4], [126.6, 5.4]], Palet.ROOD, {"toon": 2})
	t.stip([[119, 5], [120, 4], [132, 5], [133, 6]], Palet.ROOD[0])
	# een poot en een hart in potlood, in de hoek
	t.zet(214, int(y1) - 17, [".x.x......xx.xx", "xx.xx....xxxxxx", "x...x....xxxxxx", "..x.......xxxx.", ".xxx.......xx..", "xxxxx.........."], {"x": Palet.STEEN[3]})
	return [t, [18, 19, 214, h]]

# ------------------------------------------------------------------ de jute zak

static func zak(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 62)
	var y0 := 24.0
	var y1 := h + 58.0
	# de dichtgebonden hals
	t.vh([[88, 26], [96, 14], [84, 3], [102, 5], [112, 1], [124, 5], [138, 1], [150, 5], [168, 3], [156, 14], [164, 26]], JUTE, {"toon": 2})
	for x in [104, 118, 132, 146]: t.st([[x, 5], [x + (126 - x) * 0.3, 15]], 1.2, [JUTE[3]], {"lijn": false})
	t.vh([[4, y1 - 14], [3, y0 + 40], [9, y0 + 18], [26, y0 + 7], [64, y0 + 1], [90, y0 - 3], [162, y0 - 3], [188, y0 + 1], [226, y0 + 7], [243, y0 + 18], [249, y0 + 40], [248, y1 - 14], [240, y1 - 3], [214, y1], [170, y1 - 2], [126, y1], [80, y1 - 2], [36, y1], [12, y1 - 3]], JUTE, {"toon": 3})
	t.vh([[8, y1 - 18], [7, y0 + 40], [13, y0 + 21], [30, y0 + 10], [90, y0 + 1], [162, y0 + 1], [222, y0 + 10], [239, y0 + 21], [245, y0 + 38], [244, y1 - 18], [234, y1 - 8], [18, y1 - 8]], [JUTE[2]], {"lijn": false})
	t.verf(Rect2i(0, 0, B, h + 62), func(x: int, y: int, k: Color):             # de draden
		if k == JUTE[2] or k == JUTE[3]:
			var g := Ruis.wolk(x, y, 30.0, 3)
			var a: Color = JUTE[2] if g < 0.6 else JUTE[2].lerp(JUTE[1], 0.5)
			if k == JUTE[3]: a = JUTE[3]
			if (x + y) % 4 == 0: return a.darkened(0.07)
			if (x - y + 400) % 4 == 0: return a.lightened(0.14)
			return a
		return k)
	# bulten van de stenen erin, en het rafelige gat onderin
	for q in [[24, y1 - 16, 11, 8], [226, y0 + 28, 10, 9], [20, y0 + 32, 8, 10], [198, y1 - 7, 12, 5]]:
		t.ring(q[0], q[1], q[2], q[3], 1.3, [JUTE[1]], {"lijn": false, "van": 200.0, "tot": 340.0, "op": true})
		t.ring(q[0], q[1], q[2], q[3], 1.3, [JUTE[4]], {"lijn": false, "van": 20.0, "tot": 160.0, "op": true})
	t.vh([[222, y1 - 2], [218, y1 - 9], [224, y1 - 16], [233, y1 - 17], [240, y1 - 11], [238, y1 - 4]], [JUTE[5]], {"lijn": false})
	for q in [[220, y1 - 12, -5, -2], [228, y1 - 17, -1, -5], [239, y1 - 13, 5, -2], [221, y1 - 5, -5, 2]]: t.st([[q[0], q[1]], [q[0] + q[2], q[1] + q[3]]], 1.1, [JUTE[1]], {"lijn": false})
	t.ov(231, y1 - 8, 5.0, 3.8, Palet.STEEN, {"toon": 1})
	# het touw met een strik
	t.bk(86, 15, 166, 22, Palet.HOUT, {"rond": 3, "toon": 3})
	for i in 13: t.st([[90 + i * 6, 21], [93 + i * 6, 16]], 1.1, [Palet.HOUT[5]], {"op": true, "lijn": false})
	for s: float in [-1.0, 1.0]:
		t.ring(126 + s * 9, 20, 8.4, 5.2, 2.2, Palet.HOUT, {"toon": 2, "hoek": s * 14.0})
		t.slinger([[126, 21], [126 + s * 7, 27], [126 + s * 10, 33]], 2.0, Palet.HOUT, {"toon": 2})
	t.ov(126, 19.6, 4.0, 3.6, Palet.HOUT, {"toon": 2})
	# de lichte lap waar het potlood op schreef, met grote steken
	var ly := y0 + 14.0
	t.vh(_rand(16, ly, 236, ly + h + 6, 0.7, 14, 61 + n, 4), [PAPIER[1], PAPIER[1], PAPIER[2], PAPIER[3]], {"toon": 2})
	t.vh(_rand(18, ly + 2, 234, ly + h + 4, 0.5, 14, 61 + n, 4), [Color("#FBF1DC")], {"lijn": false})
	t.verf(Rect2i(16, int(ly), 220, h + 8), func(x: int, y: int, k: Color):
		if k != Color("#FBF1DC"): return k
		return k.darkened(0.035) if (x % 5 == 0) != (y % 5 == 0) else k)
	for i in 14:
		for y in [ly, ly + h + 6]: t.st([[25 + i * 15.4, y - 2.4], [28 + i * 15.4, y + 2.4]], 1.5, [Palet.BLAUW[3]], {"lijn": false})
	return [t, [20, int(ly) + 3, 212, h]]

# ------------------------------------------------------------------ de maan in de kijker

static func maan(h: int, n: int) -> Array:
	var hoog := maxi(h + 74, 214)
	var t := Penseel.new(B, hoog + 4)
	var m := Vector2(126, (hoog + 2) / 2.0)
	var ry := hoog / 2.0
	var e := 2.0 + 0.5 * (n - 1)
	var vorm := func(f: float) -> Array:
		var uit := []
		for i in 72:
			var a := TAU * i / 72.0
			uit.append([m.x + signf(cos(a)) * pow(absf(cos(a)), 2.0 / e) * (125.0 - f), m.y + signf(sin(a)) * pow(absf(sin(a)), 2.0 / e) * (ry - f)])
		return uit
	t.vh(vorm.call(0.0), KOPER, {"toon": 3})
	t.vh(vorm.call(2.4), [KOPER[1]], {"lijn": false})
	t.vh(vorm.call(4.6), [KOPER[2]], {"lijn": false})
	t.vh(vorm.call(8.6), [KOPER[4]], {"lijn": false})
	t.vh(vorm.call(10.4), [NACHT[2]], {"lijn": false})
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		var q := Vector2(m.x + signf(cos(a)) * pow(absf(cos(a)), 2.0 / e) * 119.4, m.y + signf(sin(a)) * pow(absf(sin(a)), 2.0 / e) * (ry - 5.6))
		t.ov(q.x, q.y, 1.8, 1.8, KOPER, {"toon": 4})
	# sterren
	for i in 16:
		var a := TAU * Ruis.punt(i, 1, 12)
		var q := m + Vector2(signf(cos(a)) * pow(absf(cos(a)), 2.0 / e) * 111.0, signf(sin(a)) * pow(absf(sin(a)), 2.0 / e) * (ry - 14.4))
		t.stip([[int(q.x), int(q.y)]], Color("#FFF6CC"))
	# de maan zelf, met zachte kraters langs de rand en een slaperige lach onderin
	var G := [Color("#FFFBE2"), Color("#FFF5CC"), Color("#FFEEB2"), Color("#F8DD92"), Color("#EBC878")]
	t.vh(vorm.call(18.0), G, {"toon": 3, "lijn": false})
	t.vh(vorm.call(20.4), [G[1]], {"lijn": false})
	t.verf(Rect2i(0, 0, B, hoog + 4), func(x: int, y: int, k: Color):
		if k != G[1]: return k
		var u := Vector2((x - m.x) / 105.0, (y - m.y) / (ry - 20.0))
		var af := u.distance_to(Vector2(0.42, -0.42))
		if af < 0.52: return G[0]
		if af > 1.20: return G[2]
		return G[1].lerp(G[2], 0.45) if Ruis.wolk(x, y, 24.0, 21) > 0.80 else k)
	for q in [[78, m.y - ry + 34, 7, 4.4], [182, m.y - ry + 38, 9, 5.4], [196, m.y - ry + 50, 4, 2.6], [74, m.y + ry - 38, 8, 4.6], [188, m.y + ry - 40, 6, 3.6]]:
		t.ov(q[0], q[1], q[2], q[3], [G[3]], {"op": true, "lijn": false})
		t.ov(q[0] + 0.8, q[1] + 1.0, q[2] - 1.6, q[3] - 1.2, [G[2]], {"op": true, "lijn": false})
	var my := m.y + ry - 31.0
	for s: float in [-1.0, 1.0]:
		t.slinger([[126 + s * 17, my - 5], [126 + s * 13.5, my - 3], [126 + s * 10, my - 5]], 1.5, [KOPER[4]], {"lijn": false})
		t.ov(126 + s * 21, my, 3.4, 1.8, [Color("#F8CDA4")], {"lijn": false})
	t.slinger([[120, my + 1], [126, my + 4], [132, my + 1]], 1.6, [KOPER[4]], {"lijn": false})
	var br: int = [184, 196, 206][n - 1]
	return [t, [126 - br / 2, int(m.y - h / 2.0) - (3 if n < 3 else 0), br, h]]
