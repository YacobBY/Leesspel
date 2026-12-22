# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/boekje.png + .json: het boekje van Komma.   bak.sh boekje
##   blad                       een open bladzijde in een rode kaft, 270 x 465 kunstpixels (360 x 620 css-px), nog zonder tabjes
##   tab/<naam>#0 en #1         vier tabjes van 60 x 40 met pictogram: 0 ligt achter het blad, 1 is de bladzijde die open ligt (loopt over in
##                              het papier). naam: lied sporen doelen lintjes. Teken eerst de dichte, dan het blad, dan de open tab
##   foto                       een vakje met plakband voor een spoor, 56 x 46; zet het plaatje bewijs/... (gemeen) op hetzelfde voetpunt, dan past het er precies in
##   foto_leeg                  hetzelfde vakje, nog leeg
##   strik_leeg                 een bleek strikje waar nog een lintje kan komen (21 x 18, even groot als strik/0..5 in gemeen)
##   streepjes                  een regel van het windlied die je nog niet kent (150 x 9)
##   kopje/<naam>               een klein tekeningetje onder aan elke bladzijde, 90 x 34
## In "vlak", in kunstpixels van het blad: tab_<naam>, inhoud (hier staat de tekst), kopje, sluit (plaats voor een knop van 36 x 36).
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Knoppen := preload("res://tas/knoppen.gd")

const B := 270
const H := 465
const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const TABS := {"lied": Palet.LILA, "sporen": Palet.HERFST, "doelen": Palet.MINT, "lintjes": Palet.ROZE}
const PAP_Y := 41

static func bak(uit: String) -> void:
	var ik = load("res://onderdelen/boekje.gd")
	var kn: Dictionary = Knoppen.alle()
	var platen := {"blad": Art.Plaat.new(blad(), 0, 0), "foto": Art.Plaat.new(foto(true), -28, -25), "foto_leeg": Art.Plaat.new(foto(false), -28, -25),
		"strik_leeg": Art.Plaat.new(strik_leeg(), -10, -8), "streepjes": Art.Plaat.new(streepjes(), 0, 0)}
	var vlak := {"inhoud": [28, 54, 220, 350], "kopje": [30, 412, 90, 34], "sluit": [216, 412, 36, 36]}
	var i := 0
	for n: String in TABS:
		for k in 2: platen["tab/%s#%d" % [n, k]] = Art.Plaat.new(tab(TABS[n], kn["knop/" + n], k == 1), 0, 0)
		vlak["tab_" + n] = [15 + i * 60, 4, 60, 40]
		i += 1
		var t := Penseel.new(90, 34)
		ik.call("kopje_" + n, t)
		platen["kopje/" + n] = Art.Plaat.new(t.klaar(), 0, 0)
	var at := Teken.atlas(platen, 512)
	Teken.bewaar(at[0], uit + "/boekje.png")
	load("res://kern/bak.gd")._schrijf(uit + "/boekje.json", {"platen": at[1], "maat": [B, H], "vlak": vlak})

static func blad() -> Image:
	var t := Penseel.new(B, H)
	t.bk(2, PAP_Y - 5, 268, 463, Palet.ROOD, {"rond": 5, "toon": 3})
	t.verf(Rect2i(0, 0, B, H), func(x: int, y: int, k: Color): return Palet.ROOD[2] if k == Palet.ROOD[3] and Ruis.wolk(x, y, 9.0, 3) > 0.66 else k)
	# de bladzijden eronder, en de bovenste
	for i in 3: t.bk(9 + i, PAP_Y + 2 - i, 262 - i * 2, 458 - i * 2, PAPIER, {"rond": 2, "toon": 3})
	t.bk(10, PAP_Y - 1, 256, 452, PAPIER, {"rond": 2, "toon": 1})
	t.verf(Rect2i(10, PAP_Y - 1, 248, H), func(x: int, y: int, k: Color):
		if k != PAPIER[1]: return k
		if x < 20: return PAPIER[2] if x > 15 else PAPIER[3].lerp(PAPIER[2], 0.4)
		return PAPIER[2].lerp(PAPIER[1], 0.4) if Ruis.wolk(x, y, 40.0, 6) > 0.80 else k)
	# het touwtje waarmee het gebonden is
	for y in range(60, 446, 24):
		t.st([[4, y], [15, y + 1.4]], 2.6, Palet.ZAND, {"toon": 2})
		t.ov(15.6, y + 1.4, 1.8, 1.8, [Palet.HOUT[5]], {"lijn": false})
	# gouden hoekjes
	for q in [[2, 463, 1, -1], [268, 463, -1, -1]]: t.vh([[q[0], q[1]], [q[0] + 16 * q[2], q[1]], [q[0], q[1] + 16 * q[3]]], Palet.GEEL, {"toon": 3, "op": true, "glad": true})
	return t.klaar()

static func tab(r: Array, icoon: Image, open: bool) -> Image:
	var t := Penseel.new(60, 40)
	var y := 1.0 if open else 5.0
	t.bk(2, y, 58, 52, PAPIER if open else r, {"rond": 6, "toon": 1 if open else 1})
	if open: t.bk(6, y + 2.4, 54, y + 5.4, [r[2]], {"rond": 1, "lijn": false})
	t.plak(icoon, 18, int(y) + (9 if open else 3))
	return t.klaar()

static func foto(vol: bool) -> Image:
	var t := Penseel.new(56, 46)
	t.bk(3, 5, 53, 45, Palet.WITHOUT, {"toon": 0, "rond": 1})
	t.bk(8, 9, 48, 41, [PAPIER[2]], {"lijn": false})
	if not vol:
		for i in range(10, 46, 5): t.stip([[i, 11], [i + 1, 11], [i, 38], [i + 1, 38]], PAPIER[4])
		for i in range(13, 38, 5): t.stip([[10, i], [10, i + 1], [45, i], [45, i + 1]], PAPIER[4])
		t.ov(28, 25, 6, 4.6, [PAPIER[3]], {"lijn": false})
		for q in [[20.6, 20], [25.4, 17], [31, 17], [35.6, 20]]: t.ov(q[0], q[1], 2.3, 2.8, [PAPIER[3]], {"lijn": false})
	t.vh([[19, 2], [38, 1], [39, 8], [20, 9]], [Palet.GEEL[1]], {"lijn": false})
	t.verf(Rect2i(18, 0, 24, 12), func(x: int, _y: int, k: Color): return Palet.GEEL[0] if k == Palet.GEEL[1] and x % 5 == 0 else k)
	return t.klaar()

static func strik_leeg() -> Image:
	var img: Image = load("res://tas/tas.gd").strikje(Palet.STEEN)
	for y in img.get_height():
		for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a > 0.0: img.set_pixel(x, y, k.lerp(PAPIER[2], 0.74))
	return img

static func streepjes() -> Image:
	var t := Penseel.new(150, 9)
	var x := 3.0
	var i := 0
	while x < 138.0:
		var l := 12.0 + Ruis.punt(i, 1, 12) * 16.0
		t.slinger([[x, 5], [x + l * 0.33, 3.6], [x + l * 0.66, 5.6], [x + l, 4.4]], 2.4, [Palet.LILA[2]], {"lijn": false})
		x += l + 7.0
		i += 1
	return t.klaar(false)

# ------------------------------------------------------------------ tekeningetjes van Komma, met potlood en een kleurtje

static func _pot(t: Penseel, p: Array, dik := 1.2) -> void: t.slinger(p, dik, [Palet.STEEN[4]], {"lijn": false})

static func kopje_lied(t: Penseel) -> void:
	for q in [[4, 12, 1.0], [16, 22, 0.8], [2, 28, 0.6]]:
		t.slinger([[q[0], q[1]], [q[0] + 30 * q[2], q[1] - 1], [q[0] + 44 * q[2], q[1] - 3], [q[0] + 42 * q[2], q[1] - 9 * q[2]], [q[0] + 34 * q[2], q[1] - 7 * q[2]]], 2.0, [Palet.BLAUW[2]], {"lijn": false})
	for q in [[60, 14, 3], [76, 24, 1]]:
		t.vh([[q[0], q[1] - 7], [q[0] + 5, q[1]], [q[0], q[1] + 8], [q[0] - 5, q[1]]], [Palet.ROZE, Palet.GEEL, Palet.ROZE, Palet.MINT][q[2]], {"toon": 2})
		_pot(t, [[q[0], q[1] + 8], [q[0] - 3, q[1] + 12], [q[0] + 2, q[1] + 15]])

static func kopje_sporen(t: Penseel) -> void:
	for i in 6:
		var x := 8.0 + i * 11
		var y := 22.0 - i * 1.6 + (4.0 if i % 2 else -4.0)
		t.ov(x, y, 2.8, 2.4, Palet.HOUT, {"toon": 3})
		for d in [-2.6, 0.0, 2.6]: t.ov(x + d, y - 3.8 + absf(d) * 0.3, 1.1, 1.3, [Palet.HOUT[4]], {"lijn": false})
	t.st([[80, 24], [87, 31]], 3.4, Palet.HOUT, {"toon": 3})
	t.ring(75, 17, 9, 9, 2.0, Palet.GEEL, {"toon": 3})
	t.ov(75, 17, 6.8, 6.8, [Palet.WATER[1]], {"lijn": false})
	t.st([[72, 13], [75, 11.6]], 1.4, [Color.WHITE], {"lijn": false})

static func kopje_doelen(t: Penseel) -> void:
	# Plan Kaas
	t.vh([[6, 20], [34, 8], [42, 14], [42, 28], [6, 30]], Palet.GEEL, {"toon": 2})
	t.vh([[6, 20], [34, 8], [42, 14]], Palet.GEEL, {"toon": 1, "lijn": false})
	for q in [[14, 25, 2.6], [26, 23, 3.2], [36, 21, 2.2], [32, 27.4, 1.6]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, [Palet.GEEL[4]], {"lijn": false})
	for x in [48, 55, 62]: t.st([[x, 20], [x + 3, 20]], 1.8, [Palet.STEEN[3]], {"lijn": false})
	t.vh([[68, 15], [75, 20], [68, 25]], [Palet.STEEN[3]], {"lijn": false})
	_pot(t, [[79, 14], [84, 10], [87, 15], [83, 19], [83, 23]], 2.0)
	t.ov(83, 28, 1.6, 1.6, [Palet.STEEN[4]], {"lijn": false})

static func kopje_lintjes(t: Penseel) -> void:
	t.vh([[16, 2], [27, 13], [16, 32], [5, 13]], Palet.BLAUW, {"toon": 2})
	t.vh([[16, 2], [27, 13], [16, 13]], Palet.ROZE, {"toon": 2, "lijn": false})
	t.vh([[16, 2], [16, 13], [5, 13]], Palet.GEEL, {"toon": 1, "lijn": false})
	_pot(t, [[16, 31], [28, 29], [40, 21], [54, 25], [68, 17], [84, 20]], 1.4)
	for q in [[33, 26, Palet.ROZE], [48, 23, Palet.GEEL], [62, 20, Palet.MINT], [77, 18, Palet.LILA]]:
		t.vh([[q[0], q[1]], [q[0] - 5, q[1] - 4], [q[0] - 5, q[1] + 4]], q[2], {"toon": 2})
		t.vh([[q[0], q[1]], [q[0] + 5, q[1] - 4], [q[0] + 5, q[1] + 4]], q[2], {"toon": 2})
