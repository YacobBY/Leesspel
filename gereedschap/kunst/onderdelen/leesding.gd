# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/leesding.png + .json: het ding dat een kind voorleest, als blad van 252 breed (336 css-px).   bak.sh leesding
##   <soort>#<n>    soort: bord brief koek steen vlag lied korf; n = 1, 2 of 3 regels (elke regel krijgt twee tekstrijen van 26 px)
## Onder "vlak" staat per plaat [x, y, b, h]: het stille, lichte stuk waar de tekst op mag, vanaf de linkerbovenhoek van de plaat.
## De tekstkleuren INKT en GELEZEN van spel/ui/stijl.gd halen er overal minstens 4,5 : 1 op. Voetpunt van een plaat: middenboven.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Tas := preload("res://tas/tas.gd")
const Beest := preload("res://tas/knoppen.gd")

const B := 252
const SOORTEN := ["bord", "brief", "koek", "steen", "vlag", "lied", "korf"]
const HOOG := [0, 70, 138, 206]          ## het tekstvlak bij 1, 2 en 3 regels
const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const BLADGROEN: Array = Palet.LOOF

static func bak(uit: String) -> void:
	var ik = load("res://onderdelen/leesding.gd")
	var platen := {}
	var vlak := {}
	for s: String in SOORTEN:
		for n in [1, 2, 3]:
			var r: Array = ik.call(s, HOOG[n], n)
			platen["%s#%d" % [s, n]] = Art.Plaat.new((r[0] as Penseel).klaar(), -B / 2, 0)
			vlak["%s#%d" % [s, n]] = r[1]
	var at := Teken.atlas(platen, B * 4 + 8)
	Teken.bewaar(at[0], uit + "/leesding.png")
	load("res://kern/bak.gd")._schrijf(uit + "/leesding.json", {"platen": at[1], "vlak": vlak})

## Een rand die niet kaarsrecht is: punten rond een blok, met `ruw` px speling.
static func _rand(x0: float, y0: float, x1: float, y1: float, ruw: float, stap: float, zaad: int, r := 6.0) -> Array:
	var p: Array = []
	var f := func(i: int) -> float: return (Ruis.punt(i, 3, zaad) - 0.5) * 2.0 * ruw
	var i := 0
	var x := x0 + r
	while x < x1 - r:
		p.append([x, y0 + f.call(i)])
		x += stap
		i += 1
	p.append([x1 - r, y0])
	p.append([x1 - r * 0.3, y0 + r * 0.3])
	var y := y0 + r
	while y < y1 - r:
		p.append([x1 + f.call(i), y])
		y += stap
		i += 1
	p.append([x1, y1 - r])
	p.append([x1 - r * 0.3, y1 - r * 0.3])
	x = x1 - r
	while x > x0 + r:
		p.append([x, y1 + f.call(i)])
		x -= stap
		i += 1
	p.append([x0 + r, y1])
	p.append([x0 + r * 0.3, y1 - r * 0.3])
	y = y1 - r
	while y > y0 + r:
		p.append([x0 + f.call(i), y])
		y -= stap
		i += 1
	p.append([x0, y0 + r])
	p.append([x0 + r * 0.3, y0 + r * 0.3])
	return p

static func _takje(t: Penseel, x: float, y: float, kant: float, bessen := true) -> void:
	t.slinger([[x, y], [x + 9 * kant, y - 5], [x + 20 * kant, y - 6]], 2.0, Palet.LOOF, {"toon": 4})
	for q in [[4, -6, -50], [7, 1, 40], [12, -10, -40], [14, -1, 30], [20, -7, -8]]: t.ov(x + q[0] * kant, y + q[1], 5.0, 2.7, Palet.LOOF, {"toon": 2, "hoek": q[2] * kant})
	if bessen:
		for q in [[1, -1], [5, 2], [0, 4]]: t.ov(x + q[0] * kant, y + q[1], 2.4, 2.4, Palet.ROOD, {"bol": true})

# ------------------------------------------------------------------ houten bord aan twee touwen

static func bord(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 34)
	var r: Array = Palet.HOUT
	var y0 := 13.0
	var y1 := h + 32.0
	for x in [46.0, 206.0]: t.st([[x, 0], [x, 18]], 3.4, Palet.ZAND, {"toon": 3})
	for y in range(1, 13, 4):
		for x in [45, 205]: t.stip([[x, y], [x + 1, y + 1]], Palet.ZAND[5])
	t.vh(_rand(2, y0, 250, y1, 0.8, 26, 5 + n, 5), r, {"toon": 3})
	# de planken: een per 23 px, licht, met een zachte nerf
	var bk := Rect2(10, y0 + 8, 232, y1 - y0 - 16)
	t.bk(bk.position.x, bk.position.y, bk.end.x, bk.end.y, [r[0]], {"rond": 1})
	var licht := r[0].lerp(PAPIER[1], 0.62) as Color
	var nerf := r[0].lerp(PAPIER[1], 0.34) as Color
	t.verf(Rect2i(bk), func(x: int, y: int, k: Color):
		if k != r[0]: return k
		var i := int(y - bk.position.y)
		if i % 23 == 22: return r[0].lerp(PAPIER[1], 0.12)
		if i % 23 == 0 and i > 0: return PAPIER[1]
		var g := Ruis.vlek(x, y * 7.0, 34.0, 11)
		return nerf if g > 0.80 and (i % 23) % 3 == 1 else licht)
	t.verf(Rect2i(0, int(y0), B, int(y1 - y0) + 2), func(x: int, y: int, k: Color):
		if k != r[3]: return k
		var g := Ruis.vlek(x if y < y0 + 8 or y > y1 - 9 else x * 6.0, y * 6.0 if y < y0 + 8 or y > y1 - 9 else float(y), 26.0, 4)
		return r[2] if g > 0.72 else (r[4] if g < 0.2 else k))
	for x in [7.0, 245.0]:
		for y in [y0 + 5.0, y1 - 5.0]: t.ov(x, y, 2.6, 2.6, Palet.GEEL, {"toon": 3})
	for x in [46.0, 206.0]: t.ov(x, y0 + 3.6, 3.4, 3.4, Palet.STEEN, {"toon": 3})
	_takje(t, 10, y1 - 4, 1.0)
	# een slak op de bovenrand
	t.st([[218, y0 - 0.6], [234, y0 - 0.6]], 3.2, Palet.PLEISTER, {"toon": 2})
	t.st([[233, y0 - 1], [236, y0 - 6]], 2.0, Palet.PLEISTER, {"toon": 2, "lijn": false})
	t.ov(224.6, y0 - 4.6, 5.2, 5.0, Palet.ROZE, {"bol": true, "toon": 2})
	t.ring(224.8, y0 - 4.4, 2.6, 2.6, 1.1, [Palet.ROZE[4]], {"lijn": false})
	return [t, [18, int(y0) + 9, 216, h]]

# ------------------------------------------------------------------ brief

static func brief(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 32)
	var y1 := h + 29.0
	t.vh(_rand(5, 6, 249, y1 + 1.4, 1.0, 15, 31, 3), PAPIER, {"toon": 4})
	t.vh(_rand(3, 3, 247, y1 - 1.6, 1.2, 15, 21 + n, 3), PAPIER, {"toon": 1})
	t.verf(Rect2i(0, 0, B, h + 32), func(x: int, y: int, k: Color):
		if k != PAPIER[1]: return k
		if x == 84 or x == 168 or (h > 90 and y == int(y1 / 2)): return PAPIER[2]
		if x == 85 or x == 169 or (h > 90 and y == int(y1 / 2) + 1): return PAPIER[0]
		return PAPIER[2] if Ruis.wolk(x, y, 30.0, 8) > 0.80 else k)
	# een omgevouwen hoek, een kringetje en een lakzegel
	t.vh([[229, 2], [248.6, 2], [248.6, 21]], PAPIER, {"toon": 4, "lijn": false, "glad": true})
	t.vh([[229, 1], [250, 1], [250, 22]], [PAPIER[4]], {"lijn": false})
	t.verf(Rect2i(226, 0, 26, 24), func(x: int, y: int, k: Color): return null if (x - 229) > y - 1 else k)
	t.vh([[229, 3], [230, 21], [247.6, 21.6]], PAPIER, {"toon": 2})
	t.ov(222, y1 - 5, 9.6, 8.6, Palet.ROOD, {"toon": 2, "bol": true})
	t.ring(222, y1 - 5, 6.6, 5.8, 1.2, [Palet.ROOD[3]], {"lijn": false})
	t.slinger([[219, y1 - 6], [221, y1 - 8], [224, y1 - 7], [223, y1 - 4], [220, y1 - 3]], 1.4, [Palet.ROOD[0]], {"lijn": false})
	return [t, [18, 12, 212, h]]

# ------------------------------------------------------------------ koek met glazuur

static func koek(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 44)
	var hh := h + 42.0
	var r: Array = Palet.HOUT
	# schulprand: bolletjes rondom, dan het blad eroverheen
	var stap := 15.4
	for i in int(228 / stap) + 1:
		var x := 12.0 + i * 228.0 / int(228 / stap)
		for y in [9.0, hh - 8.0]: t.ov(x, y, 9.4, 8.4, r, {"toon": 3 if y > 20 else 2, "lijn": false})
	for i in int((hh - 18) / stap) + 1:
		var y := 9.0 + i * (hh - 17) / int((hh - 18) / stap)
		for x in [9.6, 242.4]: t.ov(x, y, 8.6, 9.2, r, {"toon": 2, "lijn": false})
	t.bk(8, 8, 244, hh - 7, [r[2]], {"rond": 6, "lijn": false})
	t.verf(Rect2i(0, 0, B, h + 44), func(x: int, y: int, k: Color):
		var g := Ruis.wolk(x, y, 12.0, 3)
		if k == r[2] or k == r[3]: return r[1] if g > 0.74 else (r[3] if g < 0.26 else (r[2] if k == r[3] and g > 0.5 else k))
		return k)
	# het glazuur, met een golvende rand
	t.vh(_rand(17, 16, 235, hh - 15, 1.8, 11, 44 + n, 9), [PAPIER[3], PAPIER[0], PAPIER[1], PAPIER[3]], {"toon": 2})
	# hagelslag en rozijnen op de rand
	var kl := [Palet.ROZE[2], Palet.MINT[2], Palet.GEEL[2], Palet.BLAUW[2], Palet.LILA[2]]
	for i in 54:
		var u := Ruis.punt(i, 1, 6) * 2.0 * (226 + hh - 24)
		var q := Vector2(12 + u, 9.5) if u < 226 else (Vector2(12 + u - 226, hh - 8.5) if u < 452 else (Vector2(9.5, 12 + (u - 452)) if u < 452 + hh - 24 else Vector2(241.5, 12 + (u - 452 - hh + 24))))
		q += Vector2(Ruis.punt(i, 2, 6) - 0.5, Ruis.punt(i, 3, 6) - 0.5) * 5.0
		var a := Ruis.punt(i, 4, 6) * PI
		t.st([[q.x - cos(a) * 1.6, q.y - sin(a) * 1.6], [q.x + cos(a) * 1.6, q.y + sin(a) * 1.6]], 1.7, [kl[i % 5]], {"op": true, "lijn": false})
	# een hap eruit, rechtsboven, met kruimels
	for q in [[246, 5, 8.0], [236, 1, 6.4], [250, 15, 6.4]]: t.gum(q[0], q[1], q[2])
	for q in [[245, 6], [238, 3]]: t.bk(q[0], q[1], q[0] + 2.6, q[1] + 2.4, r, {"toon": 2})
	return [t, [22, 21, 208, h]]

# ------------------------------------------------------------------ steen met mos

static func steen(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 40)
	var y1 := h + 36.0
	var r: Array = Palet.STEEN
	# gras achter de voet
	for i in 26:
		var x := 6.0 + i * 9.6
		t.st([[x, y1 + 2], [x + (Ruis.punt(i, 1, 3) - 0.5) * 8, y1 - 7 - Ruis.punt(i, 2, 3) * 8]], 2.6, Palet.GRAS, {"toon": 4})
	var top := [[4, y1], [3, y1 - 24], [6, 34], [14, 18], [34, 8], [78, 3], [142, 2], [196, 5], [228, 13], [243, 28], [248, 60], [249, y1 - 34], [240, y1 - 26], [243, y1 - 15], [230, y1 - 9], [228, y1]]
	t.vh(top, r, {"toon": 3})
	var binnen := [[10, y1 - 4], [9, 38], [17, 22], [37, 13], [80, 8], [142, 7], [194, 10], [224, 18], [237, 32], [242, 62], [242, y1 - 36], [233, y1 - 26], [235, y1 - 17], [222, y1 - 11], [220, y1 - 4]]
	t.vh(binnen, [r[1]], {"lijn": false})
	t.verf(Rect2i(0, 0, B, h + 40), func(x: int, y: int, k: Color):
		var g := Ruis.wolk(x, y, 20.0, 9)
		if k == r[1]: return r[0] if g > 0.44 else (r[0].lerp(r[1], 0.45) if Ruis.punt(x, y, 2) > 0.02 else r[1])
		if k == r[3]: return r[2] if g > 0.62 else (r[4] if g < 0.28 else k)
		return k)
	# barsten aan de rand
	for b in [[[8, 60], [15, 63], [17, 69], [22, 72]], [[236, 46], [230, 50], [229, 56]], [[232, y1 - 26], [224, y1 - 30], [221, y1 - 28], [214, y1 - 31]]]: t.st(b, 1.2, [r[3]], {"lijn": false})
	# mos linksboven en onderaan, en het afgebroken stuk rechtsonder
	var mos: Array = Palet.MOS
	for q in [[12, 24, 11, 6], [26, 13, 14, 6], [8, 36, 6, 7], [44, 9, 10, 4]]: t.ov(q[0], q[1], q[2], q[3], mos, {"toon": 2, "op": true})
	for q in [[24, y1 - 3, 20, 5], [54, y1 - 1, 18, 4], [198, y1 - 1, 18, 4]]: t.ov(q[0], q[1], q[2], q[3], mos, {"toon": 2, "op": true})
	t.verf(Rect2i(0, 0, B, h + 40), func(x: int, y: int, k: Color): return mos[1] if k == mos[2] and Ruis.punt(x / 2, y / 2, 7) > 0.72 else (mos[3] if k == mos[2] and Ruis.punt(x / 2, y / 2, 8) > 0.8 else k))
	t.vh([[236, y1 + 1], [234, y1 - 8], [241, y1 - 12], [249, y1 - 9], [250, y1 + 1]], r, {"toon": 2})
	for i in 30:
		var x := 2.0 + i * 8.6
		if x > 60 and x < 190 and i % 3: continue
		t.st([[x, y1 + 4], [x + (Ruis.punt(i, 5, 3) - 0.5) * 7, y1 - 3 - Ruis.punt(i, 6, 3) * 6]], 2.4, Palet.GRAS, {"toon": 2})
	for q in [[40, y1 - 3], [206, y1 - 2]]:
		for d in [[-2, 0], [2, 0], [0, -2], [0, 2]]: t.ov(q[0] + d[0], q[1] + d[1], 1.6, 1.6, [Palet.WITHOUT[0]], {"lijn": false})
		t.ov(q[0], q[1], 1.2, 1.2, [Palet.GEEL[2]], {"lijn": false})
	return [t, [22, 17, 206, h]]

# ------------------------------------------------------------------ vlag aan een stok

static func vlag(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 46)
	var y0 := 9.0
	var y1 := h + 26.0
	var golf := func(x: float) -> float: return sin(x / 252.0 * TAU * 1.5 + 0.4) * 3.0
	var p: Array = []
	for i in 25: p.append([8 + i * 236.0 / 24.0, y0])
	for i in 25:
		var x := 244 - i * 236.0 / 24.0
		# onderaan drie punten
		var u := fposmod(i / 24.0 * 3.0, 1.0)
		p.append([x, y1 + golf.call(x) + 13.0 - absf(u - 0.5) * 26.0 * (0.0 if i == 24 else 1.0)])
	t.vh(p, [Palet.LILA[1], Palet.LILA[2], Palet.LILA[2], Palet.LILA[3]], {"toon": 2})
	# het lichte vlak
	t.vh([[16, y0 + 7], [236, y0 + 7], [236, y1 - 4], [16, y1 - 4]], [PAPIER[1]], {"lijn": false})
	t.verf(Rect2i(0, 9, B, h + 46), func(x: int, y: int, k: Color):
		var g := sin(x / 252.0 * TAU * 2.5 + y * 0.012)
		if k == PAPIER[1]: return PAPIER[0] if g > 0.45 else (Color("#FBF3E6") if g < -0.6 else k)
		if k == Palet.LILA[2]: return Palet.LILA[1] if g > 0.55 else (Palet.LILA[3] if g < -0.75 else k)
		return k)
	# stiksel
	for i in range(18, 234, 6): t.stip([[i, int(y0) + 9], [i + 1, int(y0) + 9], [i + 2, int(y0) + 9], [i, int(y1) - 7], [i + 1, int(y1) - 7], [i + 2, int(y1) - 7]], Palet.LILA[2])
	# een lapje
	t.vh([[214, y1 - 12], [234, y1 - 14], [236, y1 + 4], [216, y1 + 6]], Palet.MINT, {"toon": 1})
	for q in [[218, -7], [222, -8], [226, -8], [230, -9], [219, 1], [224, 1], [229, 0]]: t.stip([[q[0], int(y1) + q[1]]], Palet.MINT[4])
	# het teken van de bende: een vliegertje
	t.vh([[24, y1 - 15], [34, y1 - 4], [24, y1 + 11], [14, y1 - 4]], Palet.ROZE, {"toon": 2})
	t.vh([[24, y1 - 15], [24, y1 - 4], [14, y1 - 4]], Palet.GEEL, {"toon": 1, "lijn": false})
	t.vh([[24, y1 - 4], [34, y1 - 4], [24, y1 + 11]], Palet.BLAUW, {"toon": 2, "lijn": false})
	# de stok met knoppen en ringen
	t.st([[3, 5.5], [249, 5.5]], 6.4, Palet.HOUT, {"toon": 2})
	for x in [4.6, 247.4]: t.ov(x, 5.6, 4.6, 5.0, Palet.GEEL, {"toon": 2, "bol": true})
	for i in 8: t.bk(20 + i * 30, 1.6, 24 + i * 30, 12.4, Palet.LILA, {"rond": 1, "toon": 3})
	return [t, [20, int(y0) + 11, 212, h]]

# ------------------------------------------------------------------ het lied: een rol papier

static func lied(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 42)
	var y1 := h + 34.0
	t.vh(_rand(12, 7, 240, y1, 0.9, 18, 61, 2), PAPIER, {"toon": 1})
	t.verf(Rect2i(0, 0, B, h + 42), func(x: int, y: int, k: Color): return PAPIER[2] if k == PAPIER[1] and (y < 20 or y > y1 - 7 or Ruis.wolk(x, y, 34.0, 5) > 0.82) else k)
	# de twee rollen
	for y in [7.0, y1 + 0.6]:
		t.bk(4, y - 5.4, 248, y + 5.4, PAPIER, {"rond": 3, "toon": 2})
		t.st([[10, y + 2.4], [242, y + 2.4]], 1.4, [PAPIER[4]], {"lijn": false})
		for x in [4.6, 247.4]: t.ov(x, y, 4.4, 6.4, Palet.ROZE, {"toon": 3})
		for x in [4.8, 247.6]: t.ov(x, y, 2.0, 3.0, [Palet.ROZE[1]], {"lijn": false})
	# noten en een zuchtje wind in de kantlijn
	var no := Beest.new()
	for q in [[225, 20], [225, int(y1) - 24]]:
		var k := Penseel.new(16, 16)
		no.klein_noot(k)
		t.plak(k.klaar(), q[0] - 1, q[1])
	for q in [[38.0, y1 - 11.0, -1.0]]:
		t.slinger([[q[0] - 14 * q[2], q[1] + 4], [q[0], q[1] + 3], [q[0] + 8 * q[2], q[1]], [q[0] + 5 * q[2], q[1] - 4], [q[0] + 1 * q[2], q[1] - 1]], 1.5, [Palet.BLAUW[2]], {"lijn": false})
	return [t, [28, 17, 196, h]]

# ------------------------------------------------------------------ de oude bijenkorf

static func korf(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 62)
	var y1 := h + 57.0
	var r: Array = Palet.GEEL
	# strengen stro boven elkaar; bovenaan loopt hij rond toe
	var rij := 11.0
	var aantal := int(ceil((y1 - 4) / rij))
	for i in range(aantal):
		var y := y1 - 4 - i * rij
		if y < 6: continue
		var u := clampf((y - 2) / 46.0, 0.0, 1.0)
		var half := 30.0 + 92.0 * pow(1.0 - (1.0 - u) * (1.0 - u), 0.7)
		t.bk(126 - half, y - rij / 2.0 - 1, 126 + half, y + rij / 2.0, r, {"rond": 5, "toon": 3 if i % 2 else 2, "lijn": false})
	t.verf(Rect2i(0, 0, B, h + 62), func(x: int, y: int, k: Color):
		if k != r[2] and k != r[3]: return k
		return k.darkened(0.12) if posmod(x + int(y * 0.6), 13) == 0 else (k.lightened(0.2) if posmod(x + int(y * 0.6), 13) == 6 else k))
	# een glad geschaafd plankje met de regel
	t.vh(_rand(14, 34, 238, y1 - 11, 1.0, 22, 71, 6), [Palet.HOUT[4], Palet.HOUT[3], Palet.HOUT[3], Palet.HOUT[4]], {"toon": 2})
	t.vh(_rand(18, 38, 234, y1 - 15, 0.8, 22, 72, 5), [Palet.ZAND[0]], {"lijn": false})
	t.verf(Rect2i(18, 36, 218, h + 20), func(x: int, y: int, k: Color): return Palet.ZAND[1] if k == Palet.ZAND[0] and Ruis.vlek(x, y * 6.0, 30.0, 12) > 0.80 and y % 3 == 0 else k)
	for q in [[22, 42], [230, 42], [21, int(y1) - 19], [230, int(y1) - 19]]: t.ov(q[0], q[1], 1.6, 1.6, [Palet.HOUT[4]], {"lijn": false})
	# het deurtje onderaan en drie bijen
	t.ov(126, y1 - 3, 15, 7, [Palet.HOUT[6]])
	t.st([[106, y1 + 1.6], [146, y1 + 1.6]], 3.6, Palet.HOUT, {"toon": 2})
	for q in [[30, 14], [222, 20], [152, y1 - 8]]: _bij(t, q[0], q[1])
	return [t, [22, 39, 208, h]]

static func _bij(t: Penseel, x: float, y: float) -> void:
	t.ov(x - 2, y - 5, 2.8, 3.8, Palet.BLAUW, {"toon": 0, "hoek": -24})
	t.ov(x + 2.6, y - 5, 2.8, 3.8, Palet.BLAUW, {"toon": 0, "hoek": 20})
	t.ov(x, y, 6.4, 4.6, Palet.GEEL, {"toon": 2})
	for d in [-2.6, 1.0]: t.st([[x + d, y - 3.6], [x + d, y + 3.6]], 1.8, [Palet.HOUT[6]], {"op": true})
	t.stip([[int(x) + 4, int(y) - 1]], Palet.HOUT[6])
