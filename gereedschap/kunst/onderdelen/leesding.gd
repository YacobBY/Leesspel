# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/leesding.png + .json: het ding dat een kind voorleest, als blad van 252 breed (336 css-px).   bak.sh leesding
## Wat aflevering 1 niet gebruikt gaat naar dal_leesding.png + .json: dat zit in p-dal, zo blijft het eerste bezoek klein. Het spel zoekt vanzelf in allebei.
##   <soort>#<n>    de soorten staan in SOORTEN; n = 1, 2 of 3 regels (elke regel krijgt twee tekstrijen van 26 px)
##                  rijm4 (vier regels) is er voor 2, 3 en 4 regels hoog: 138, 206 en 274
##   steen_licht#0..2   ligt over een gelezen woord van steenrij: zie leesding6/soorten.gd, ook voor de sleutels "stenen" en "steen_midden"
##   woordsteen#0..4   een losse steen voor achter het laatste woord (leesding met "steen": "laatste"), 24 hoog en 44, 60, 76, 92 of 108 breed; voetpunt
##                     in het midden. Neem de smalste waarvan het vlak breed genoeg is voor het woord
##   woordijs#0..4     even breed als woordsteen#k, op hetzelfde punt: een bobbel ijs over een woord dat nog niet te lezen is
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
const SOORTEN := ["bord", "brief", "koek", "steen", "vlag", "lied", "korf", "hoorn", "rijm4", "pot", "brief_nat", "steenrij", "donker", "rug", "zak", "maan", "kijker"]
const ELDERS := {"pot": 5, "brief_nat": 5, "steenrij": 6, "donker": 6, "rug": 6, "zak": 6, "maan": 6, "kijker": 4}          ## getekend in leesding<n>/soorten.gd, de rest hieronder
const EERST := ["bord", "brief", "koek", "steen", "vlag", "lied", "korf"]          ## aflevering 1
const HOOG := [0, 70, 138, 206]          ## het tekstvlak bij 1, 2 en 3 regels
const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const BLADGROEN: Array = Palet.LOOF

static func bak(uit: String) -> void:
	var platen := {}
	var vlak := {}
	var stenen := {}
	for s: String in SOORTEN:
		var ik = load("res://leesding%d/soorten.gd" % ELDERS[s] if ELDERS.has(s) else "res://onderdelen/leesding.gd")
		for n in [1, 2, 3]:
			var r: Array = ik.call(s, HOOG[n] if s != "rijm4" else 70 + 68 * n, n)
			platen["%s#%d" % [s, n]] = Art.Plaat.new((r[0] as Penseel).klaar(), -B / 2, 0)
			vlak["%s#%d" % [s, n]] = r[1]
			if r.size() > 2: stenen["%s#%d" % [s, n]] = r[2]
	for k in 5:
		var b := 44 + k * 16
		platen["woordsteen#%d" % k] = Art.Plaat.new(woordsteen(b, k), -b / 2, -12)
		vlak["woordsteen#%d" % k] = [5, 3, b - 10, 18]
		platen["woordijs#%d" % k] = Art.Plaat.new(woordijs(b, k), -b / 2, -13)
	var Zes = load("res://leesding6/soorten.gd")
	for i in 3: platen["steen_licht#%d" % i] = Art.Plaat.new(Zes.steen_licht(i), -34, -23)
	for vel: String in ["leesding", "dal_leesding"]:
		var hier := func(d: Dictionary) -> Dictionary:
			var q := {}
			for naam: String in d: if (naam.get_slice("#", 0) in EERST) == (vel == "leesding"): q[naam] = d[naam]
			return q
		var at := Teken.atlas(hier.call(platen), B * 4 + 8)
		Teken.bewaar(at[0], uit + "/%s.png" % vel)
		var g := {"platen": at[1], "vlak": hier.call(vlak)}
		if vel == "dal_leesding": g.merge({"stenen": stenen, "steen_midden": Zes.STEEN_X})
		load("res://kern/bak.gd")._schrijf(uit + "/%s.json" % vel, g)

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

# ------------------------------------------------------------------ de mond van de grote hoorn

const KOPER := [Color("#FFE0BC"), Color("#F6C096"), Color("#E3A078"), Color("#C67F60"), Color("#A06352"), Color("#7C4E4A")]

## Een blok met heel ronde hoeken: straal r.
static func _mondvorm(x0: float, y0: float, x1: float, y1: float, r: float) -> Array:
	var p: Array = []
	for h in [[x1 - r, y0 + r, -90.0], [x1 - r, y1 - r, 0.0], [x0 + r, y1 - r, 90.0], [x0 + r, y0 + r, 180.0]]:
		for i in 9:
			var a := deg_to_rad(h[2] + i * 11.25)
			p.append([h[0] + cos(a) * r, h[1] + sin(a) * r])
	return p

## Je kijkt recht in de hoorn: een brede koperen rand met klinknagels, en daarbinnen het lichte emaille met het rijm. Hij hangt aan zijn zwenkarm.
static func hoorn(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 56)
	var y0 := 12.0
	var y1 := h + 53.0
	# de arm waar hij aan hangt
	t.bk(108, 1, 144, 9, Palet.STEEN, {"rond": 2, "toon": 4})
	t.bk(118, 4, 134, 20, KOPER, {"rond": 3, "toon": 4})
	for x in [112.6, 139.4]: t.ov(x, 5, 1.7, 1.7, [Palet.STEEN[1]], {"lijn": false})
	# de rand loopt van buiten licht naar binnen donker, dan zie je dat hij naar binnen buigt
	t.vh(_mondvorm(2, y0, 250, y1, 34), KOPER, {"toon": 3})
	t.vh(_mondvorm(4, y0 + 1.4, 248, y1 - 2.4, 32.5), [KOPER[1]], {"lijn": false})
	t.vh(_mondvorm(6.6, y0 + 4.6, 246, y1 - 4, 30), [KOPER[2]], {"lijn": false})
	t.vh(_mondvorm(12.4, y0 + 10.4, 239.6, y1 - 10.4, 24), [KOPER[4]], {"lijn": false})
	t.vh(_mondvorm(14.6, y0 + 13.0, 237.4, y1 - 12.4, 22), [KOPER[3]], {"lijn": false})
	t.verf(Rect2i(0, int(y0), B, int(y1 - y0) + 2), func(x: int, y: int, k: Color):
		var g := Ruis.wolk(x, y, 15.0, 7 + n)
		if k == KOPER[2]: return Color("#A9CDB4") if g > 0.86 else (KOPER[1] if g > 0.66 else (KOPER[3].lerp(KOPER[2], 0.5) if g < 0.24 else k))
		if k == KOPER[1]: return KOPER[0] if g > 0.62 else k
		return k)
	# het emaille, met een zachte schaduw onder de bovenrand
	t.vh(_mondvorm(17, y0 + 16, 235, y1 - 14.6, 19), [PAPIER[1]], {"lijn": false})
	t.verf(Rect2i(16, int(y0) + 14, 222, h + 20), func(x: int, y: int, k: Color):
		if k != PAPIER[1]: return k
		var af := Vector2(maxf(0.0, 36.0 - x), maxf(0.0, y0 + 35.0 - y)).length() if x < 36 else (Vector2(maxf(0.0, x - 216.0), maxf(0.0, y0 + 35.0 - y)).length() if x > 216 else maxf(0.0, y0 + 35.0 - y))
		if af > 16.6: return PAPIER[3]
		if af > 13.6: return PAPIER[2]
		return PAPIER[2].lerp(PAPIER[1], 0.5) if Ruis.wolk(x, y, 34.0, 12) > 0.82 else k)
	# klinknagels
	for i in 6:
		var x := 41.0 + i * 34.0
		for y in [y0 + 6.6, y1 - 7.6]:
			t.ov(x, y, 2.5, 2.5, KOPER, {"toon": 4})
			t.stip([[int(x), int(y) - 1]], KOPER[0])
	for i in range(1, maxi(2, h / 34)):
		var y := y0 + 26.0 + i * (y1 - y0 - 52.0) / maxi(2, h / 34)
		for x in [8.6, 243.6]:
			t.ov(x, y, 2.5, 2.5, KOPER, {"toon": 4})
			t.stip([[int(x), int(y) - 1]], KOPER[0])
	# twee glansjes, en klimop die van onder om de rand kruipt
	t.st([[214, y0 + 3.6], [228, y0 + 6.4], [238, y0 + 14.0]], 1.8, [Color("#FFF6E4")], {"lijn": false, "op": true})
	t.stip([[242, int(y0) + 19], [242, int(y0) + 20], [243, int(y0) + 21]], Color("#FFF6E4"))
	t.slinger([[4, y1 - 52], [9, y1 - 38], [6, y1 - 24], [18, y1 - 8], [36, y1 - 3], [54, y1 - 5]], 2.0, Palet.LOOF, {"toon": 5})
	for q in [[4, -50, -70], [12, -40, 40], [3, -30, -40], [12, -21, 50], [12, -10, -30], [24, -9, 30], [30, 0, -20], [42, -8, 10], [54, -5, -12]]: _klimop(t, q[0], y1 + q[1], q[2])
	return [t, [24, int(y0) + 21, 204, h]]

static func _klimop(t: Penseel, x: float, y: float, hoek: float) -> void:
	var r := deg_to_rad(hoek)
	var p: Array = []
	for q in [[0, -5.4], [2.2, -2.4], [5.2, -1.2], [3.2, 1.6], [3.6, 4.4], [0, 3.4], [-3.6, 4.4], [-3.2, 1.6], [-5.2, -1.2], [-2.2, -2.4]]:
		var v := Vector2(q[0], q[1]).rotated(r)
		p.append([x + v.x, y + v.y])
	t.vh(p, Palet.LOOF, {"toon": 3 if int(x) % 2 else 2})
	var v := Vector2(0, -3.4).rotated(r)
	t.st([[x, y + 1], [x + v.x, y + v.y]], 1.0, [Palet.LOOF[0]], {"op": true, "lijn": false})

# ------------------------------------------------------------------ het bord van de sterrenwacht, voor een rijm van vier regels

## Een houten bord met een nachtblauwe lijst vol sterren en een grote gouden ster erop. Binnen is het licht, met onder elke regel een dun lijntje.
static func rijm4(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 46)
	var y0 := 20.0
	var y1 := h + 42.0
	var r: Array = Palet.HOUT
	var nacht := [Color("#7F8BCB"), Color("#6470B4"), Color("#4E5A9E"), Color("#3F4A88"), Color("#343D72")]
	for x in [58.0, 194.0]: t.bk(x - 5, y1 - 6, x + 5, y1 + 6, r, {"toon": 4})
	t.vh(_rand(2, y0, 250, y1, 0.7, 26, 81 + n, 5), r, {"toon": 3})
	t.verf(Rect2i(0, int(y0), B, int(y1 - y0) + 2), func(x: int, y: int, k: Color):
		if k != r[3]: return k
		var kant := y < y0 + 6 or y > y1 - 6
		var g := Ruis.vlek(x if kant else x * 6.0, y * 6.0 if kant else float(y), 26.0, 14)
		return r[2] if g > 0.72 else (r[4] if g < 0.2 else k))
	t.bk(6, y0 + 4, 246, y1 - 4, nacht, {"toon": 2, "rond": 3})
	t.bk(15, y0 + 13, 237, y1 - 13, [nacht[4]], {"rond": 2, "lijn": false})
	t.bk(16, y0 + 14, 236, y1 - 14, [PAPIER[1]], {"rond": 2, "lijn": false})
	t.verf(Rect2i(16, int(y0) + 14, 222, h + 20), func(x: int, y: int, k: Color): return PAPIER[2].lerp(PAPIER[1], 0.45) if k == PAPIER[1] and Ruis.vlek(x, y * 7.0, 34.0, 15) > 0.80 else k)
	# sterren in de lijst, groot en klein om en om
	var rij: Array = []
	for i in 12: rij.append_array([[22.0 + i * 18.9, y0 + 8.6], [22.0 + i * 18.9, y1 - 8.4]])
	for i in int((y1 - y0 - 30.0) / 19.0): rij.append_array([[10.6, y0 + 26.0 + i * 19.0], [241.4, y0 + 26.0 + i * 19.0]])
	for i in rij.size():
		var q: Array = rij[i]
		if absf(q[0] - 126.0) < 22.0 and q[1] < y0 + 12.0: continue
		if Ruis.punt(i, 3, 5) > 0.42: t.zet(int(q[0]) - 2, int(q[1]) - 2, ["..y..", ".yyy.", "yylyy", ".yyy.", ".y.y."], {"y": Palet.GEEL[2], "l": Palet.GEEL[0]})
		else: t.zet(int(q[0]) - 1, int(q[1]) - 1, [".l.", "lll", ".l."], {"l": nacht[0]})
	# de grote ster bovenop
	var p: Array = []
	for i in 10:
		var a := TAU * i / 10.0 - PI / 2.0
		p.append([126.0 + cos(a) * (18.0 if i % 2 == 0 else 9.0), 18.4 + sin(a) * (17.4 if i % 2 == 0 else 9.0)])
	t.vh(p, Palet.GEEL, {"toon": 2})
	t.ov(128.0, 17.6, 6.4, 6.0, [Palet.GEEL[1]], {"lijn": false})
	t.ov(129.6, 15.8, 2.4, 2.0, [Palet.GEEL[0]], {"lijn": false})
	for x in [36.0, 216.0]: t.ov(x, y0 + 1.6, 2.6, 2.6, Palet.STEEN, {"toon": 3})
	# een klein kijkertje, onderaan tegen de lijst
	t.st([[217, y1 - 2], [233, y1 - 9]], 6.0, Palet.BLAUW, {"toon": 3})
	t.st([[232, y1 - 8.6], [237, y1 - 10.8]], 8.0, Palet.GEEL, {"toon": 3})
	return [t, [19, int(y0) + 17, 214, h - 12]]

## De losse steen in de rand: hij zit er met een kier omheen in.
static func woordsteen(b: int, k: int) -> Image:
	var t := Penseel.new(b, 24)
	var r: Array = Palet.STEEN
	t.vh(_rand(1, 2, b - 1, 23, 0.7, 9, 50 + k, 5), r, {"toon": 4})
	t.vh(_rand(1, 1, b - 1, 20.4, 0.7, 9, 50 + k, 5), r, {"toon": 2})
	t.vh(_rand(3.6, 3, b - 3.6, 18.6, 0.5, 9, 60 + k, 4), [r[0]], {"lijn": false})
	t.verf(Rect2i(0, 0, b, 24), func(x: int, y: int, c: Color): return r[0].lerp(r[1], 0.55) if c == r[0] and Ruis.wolk(x, y, 9.0, 4 + k) > 0.66 else c)
	return t.klaar()

# ------------------------------------------------------------------ ijs over het laatste woord (aflevering 3)

## Een dikke bobbel ijs op dezelfde plaats en even breed als woordsteen#k, 32 hoog (hij hangt eroverheen): eronder schemert een woord dat je niet kunt lezen.
static func woordijs(b: int, k: int) -> Image:
	var t := Penseel.new(b, 32)
	var r: Array = Palet.WATER
	for i in maxi(2, b / 18):                          # pegels aan de onderkant
		var x := 9.0 + i * (b - 18.0) / maxi(1, b / 18 - 1)
		var l := 26.0 + Ruis.punt(i, k, 5) * 5.0
		t.vh([[x - 2.8, 20], [x + 2.8, 20], [x + 0.4, l], [x - 0.4, l]], r, {"toon": 1})
	t.vh(_rand(1, 1, b - 1, 23.4, 1.6, 8, 70 + k, 8), r, {"toon": 1})
	t.vh(_rand(4, 3.4, b - 4, 19, 1.4, 8, 80 + k, 7), [r[0]], {"lijn": false})
	for i in (b - 20) / 6:                             # het woord eronder, vaag
		var x := 10 + i * 6
		t.st([[x, 8.6 + (i % 3) * 1.4], [x + 1.4, 15.4 - (i % 2) * 1.6]], 2.4, [r[2].lerp(r[1], 0.35)], {"op": true, "lijn": false, "glad": true})
	t.verf(Rect2i(0, 0, b, 24), func(x: int, y: int, c: Color): return r[1].lerp(c, 0.5) if Ruis.wolk(x, y, 7.0, 6 + k) > 0.74 else c)
	t.st([[7, 6.4], [b * 0.32, 4.6]], 1.6, [Color.WHITE], {"op": true, "lijn": false, "glad": true})
	t.st([[b - 12, 6], [b - 8, 9]], 1.4, [Color.WHITE], {"op": true, "lijn": false, "glad": true})
	t.st([[b * 0.62, 3], [b * 0.55, 9], [b * 0.6, 13]], 1.0, [Color.WHITE], {"op": true, "lijn": false, "glad": true})
	return t.klaar()
