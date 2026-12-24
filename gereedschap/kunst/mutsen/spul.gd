# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is in het spel met de mutsen. Een krop, een muts en een dier staan op hun voetpunt; mand, bord en slak ook.
##   sla<k>/<gezicht>   k = 0..2 (soort blad); gezicht: rust knipper links rechts boos rilA rilB slaapA slaapB blij
##   muts<k>/<stand>    k = 0..4 (kleur); stand 0 recht, 1 naar links, 2 naar rechts; het voetpunt is waar hij op een kop zit
##   doek, aarde        stof, recht getekend: het spel legt hem rij voor rij schuin (bed.gd)
##   kas tent pompoen   wat er achter elk bed staat; `_aan` = de lampjes branden
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Bontmuts := preload("res://kern/bontmuts.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Tuin := preload("res://plekken/moestuin/modellen.gd")
const JaarModel := preload("res://kern/jaarmodel.gd")

const OOG := Color("#43384A")
const MOND := Color("#5E3F48")
const WIT := Color("#FFFDF6")
const SLA := [[Color("#EAF6B4"), Color("#CDE998"), Color("#A9D583"), Color("#82BC74"), Color("#5E9C6B"), Color("#467C62")],
	[Color("#DDF3C9"), Color("#B9E3B2"), Color("#90CDA0"), Color("#6CB08E"), Color("#4E907E"), Color("#3C726C")],
	[Color("#EFF3B0"), Color("#D6E592"), Color("#B4D07C"), Color("#C58A9A"), Color("#A3697F"), Color("#7C5069")]]
const WOL := [[Palet.ROOD, Palet.GEEL], [Palet.GEEL, Palet.ROZE], [Palet.LILA, Palet.GEEL], [Palet.ROZE, Palet.MINT], [Palet.HERFST, Palet.BLAUW]]

static func platen() -> Dictionary:
	var uit := {}
	for k in 3: for g: String in ["rust", "knipper", "links", "rechts", "boos", "rilA", "rilB", "slaapA", "slaapB", "blij"]: uit["sla%d/%s" % [k, g]] = _sla(k, g)
	for k in 5: for s in 3: uit["muts%d/%d" % [k, s]] = _muts(k, s)
	uit["doek"] = _doek()
	uit["aarde"] = _aarde()
	uit["plank"] = _plank()
	uit["mand"] = _mand(false)
	uit["mand_vol"] = _mand(true)
	uit["bord"] = _bord()
	for g: String in ["rust", "op", "blij"]: uit["slak/" + g] = _slak(g)
	for g: String in ["slaapt", "kijkt"]: uit["maan/" + g] = _maan(g)
	uit["lamp"] = _lamp(false)
	uit["lamp_aan"] = _lamp(true)
	uit["bel"] = _bel()
	uit["gloed"] = _gloed()
	for i in 10: uit["cijfer/%d" % i] = _cijfer(i)
	for g in 3: uit["stroman/%d" % g] = _nacht(Art.bak(Tuin.stroman({"beeld": [0, 5, 4][g]})), 0.86)
	Jaar.zet("winter", "")
	for q: Array in [["kas", Tuin.kas({"licht": false}), Tuin.kas({"licht": true})], ["tent", Tuin.bonentent({}), Tuin.bonentent({})], ["pompoen", Tuin.pompoen({}), Tuin.pompoen({})]]:
		uit[q[0]] = _nacht(Art.bak(JaarModel.voxels(q[0], {}, q[1])), 0.6)
		uit[q[0] + "_aan"] = _nacht(Art.bak(JaarModel.voxels(q[0], {}, q[2])), 0.9)
	Jaar.zet("", "")
	return uit

## Een plaatje bij nacht; wat licht geeft blijft helder.
static func _nacht(p: Art.Plaat, hoe: float) -> Art.Plaat:
	for y in p.img.get_height(): for x in p.img.get_width():
		var c := p.img.get_pixel(x, y)
		if c.a > 0.0 and not (c.r > 0.9 and c.b < 0.75 and c.r - c.b > 0.25 and hoe > 0.8): p.img.set_pixel(x, y, Color(c.r * hoe * 0.92, c.g * hoe * 0.96, minf(1.0, c.b * (hoe + 0.2)), c.a))
	return p

static func _sla(k: int, g: String) -> Art.Plaat:
	var t := Penseel.new(26, 23)
	var r: Array = SLA[k]
	# de kraag: blad opzij en achter, met een gekruld randje
	for q: Array in [[13, 8, 6.5, 6.0, 0], [5.5, 13, 4.6, 6.4, -24], [20.5, 13, 4.6, 6.4, 24], [8, 8.5, 4.4, 5.4, -30], [18, 8.5, 4.4, 5.4, 30]]:
		t.ov(q[0], q[1], q[2], q[3], r, {"toon": 4, "hoek": q[4]})
	# de bol met het gezicht
	t.ov(13, 14, 7.6, 7.2, r, {"toon": 2, "bol": true})
	t.st([[13, 7.5], [13, 9]], 1, r, {"toon": 1, "lijn": false, "glad": true, "op": true})
	t.ov(6.2, 19, 4.6, 2.8, r, {"toon": 3, "hoek": 14})
	t.ov(19.8, 19, 4.6, 2.8, r, {"toon": 3, "hoek": -14})
	t.ov(13, 20.6, 4.4, 1.9, r, {"toon": 3})
	for q: Array in [[2, 10], [3, 7], [23, 10], [22, 7], [9, 3], [13, 2], [17, 3]]: t.stip([[q[0], q[1]]], r[1])      # rijp op de punten
	_gezicht(t, g)
	return Art.Plaat.new(t.klaar(), -13, -21)

static func _gezicht(t: Penseel, g: String) -> void:
	var y := 12
	var wang := Color("#F2A7A4")
	if g != "boos": t.stip([[7, 15], [8, 15], [17, 15], [18, 15]], wang)
	match g:
		"rust", "links", "rechts", "boos":
			var d: int = {"links": -1, "rechts": 1, "boos": 1}.get(g, 0)
			for x: int in [9, 15]:
				for i in 2: for j in 3: t.stip([[x + i + d, y + j - 1]], OOG)
				t.stip([[x + d + (1 if d >= 0 else 0), y - 1]], WIT)
			if g == "boos":
				t.stip([[7, y - 3], [8, y - 3], [9, y - 2], [10, y - 2], [16, y - 3], [15, y - 3], [14, y - 2], [13, y - 2]], OOG)
				t.stip([[11, 17], [12, 16], [13, 16], [14, 17]], MOND)
			else: t.stip([[12, 16], [13, 16]], MOND)
		"knipper":
			t.stip([[9, y + 1], [10, y + 1], [15, y + 1], [16, y + 1], [12, 16], [13, 16]], OOG)
		"rilA", "rilB":
			var u := 0 if g == "rilA" else 1
			t.stip([[8, y - 1], [9, y], [10, y + 1], [9, y + 1], [8, y + 2], [17, y - 1], [16, y], [15, y + 1], [16, y + 1], [17, y + 2]], OOG)      # > <
			for x in 6: t.stip([[10 + x, 16 + (x + u) % 2]], MOND)
		"slaapA", "slaapB":
			t.stip([[8, y], [9, y + 1], [10, y + 1], [11, y], [14, y], [15, y + 1], [16, y + 1], [17, y]], OOG)
			t.stip([[12, 16], [13, 16]] if g == "slaapA" else [[12, 15], [13, 15], [11, 16], [14, 16], [12, 17], [13, 17], [12, 16], [13, 16]], MOND)
		"blij":
			t.stip([[8, y + 1], [9, y], [10, y], [11, y + 1], [14, y + 1], [15, y], [16, y], [17, y + 1]], OOG)
			t.stip([[11, 15], [12, 15], [13, 15], [14, 15], [11, 16], [14, 16], [12, 17], [13, 17]], MOND)
			t.stip([[12, 16], [13, 16]], Color("#EF937F"))

## Een bontmuts van Wolle: elke kleur zijn eigen breisel. Het voetpunt is het midden van de rand.
static func _muts(k: int, stand: int) -> Art.Plaat:
	var t := Penseel.new(28, 28)
	var a: Array = WOL[k][0]
	var c: Array = WOL[k][1]
	var d: float = [0.0, -4.0, 4.0][stand]
	match k:
		0, 3: t.vh([[6, 17], [6.5, 12], [9 + d * 0.5, 7], [14 + d * 0.8, 5.4], [19 + d * 0.5, 7], [21.5, 12], [22, 17]], a, {"toon": 2})
		1: t.vh([[6, 17], [6, 10], [9 + d * 0.5, 5], [14 + d * 0.8, 3], [19 + d * 0.5, 5], [22, 10], [22, 17]], a, {"toon": 2})      # een hoge kap
		2: t.vh([[6, 17], [6, 9], [9 + d * 0.5, 7], [13.5 + d * 0.4, 9], [14.5 + d * 0.4, 9], [19 + d * 0.5, 7], [22, 9], [22, 17]], a, {"toon": 2})      # twee bulten
		4: t.vh([[6, 17], [7, 11], [11 + d * 0.5, 6], [17 + d * 0.5, 6], [21, 11], [22, 17]], a, {"toon": 2})
	# breisel
	t.verf(Rect2i(0, 0, 28, 17), func(x: int, y: int, was: Color) -> Color:
		var band := 17 - y
		match k:
			0: return c[2] if band in [5, 6] or band == 9 and x % 2 else was
			1: return c[2] if band % 4 == 1 and (x + band) % 3 else was
			2: return c[1] if (x + band * 2) % 7 == 0 and band > 3 else was
			3: return c[3] if band in [5, 6, 7] and absi((x % 6) - 3) == absi(band - 6) + 1 else was
		return c[2] if (x / 2 + band / 2) % 3 == 0 and band > 3 else was)
	var bont := [Color("#E2AB55"), Bontmuts.BONT, Color("#B98347"), Palet.GEEL[5], Bontmuts.BONT_D]
	for s: float in [-1.0, 1.0]:                                          # twee flappen met een kwastje
		t.ov(14 + s * 9.8, 25.6, 1.6, 1.8, c, {"toon": 2})
		t.ov(14 + s * 9.2, 19.0, 3.7, 5.0, bont, {"toon": 1})
		t.stip([[int(13 + s * 9.2), 21], [int(14 + s * 9.2), 22], [int(15 + s * 9.2), 21]], bont[3])
	t.bk(5, 13.6, 23, 18.4, bont, {"rond": 2, "toon": 1})
	for x in range(6, 23, 3): t.stip([[x, 15 + x % 2], [x + 1, 16 + x % 2]], bont[3])
	return Art.Plaat.new(t.klaar(), -14, -17)

## Een lapjesdoek, 200 x 84: de lapjes lopen kriskras en verraden niets. De onderste 5 rijen zijn de franje.
static func _doek() -> Art.Plaat:
	var img := Image.create_empty(200, 84, false, Image.FORMAT_RGBA8)
	var rijen := [Palet.ROZE, Palet.BLAUW, Palet.GEEL, Palet.MINT, Palet.LILA, Palet.DAKPAN, Palet.WEI]
	var y := 0
	var rij := 0
	while y < 80:
		var hoog: int = mini([17, 23, 14, 21, 19][rij % 5], 80 - y)
		var x: int = -[0, 13, 7, 19, 4][rij % 5]
		var nr := 0
		while x < 200:
			var breed: int = [27, 19, 33, 23, 29, 17][Ruis.heel(rij, nr, 5) % 6]
			var kleur: Array = rijen[(nr * 3 + rij * 2) % 7]
			var soort := Ruis.heel(rij, nr, 8) % 4
			for j in hoog: for i in breed:
				if x + i < 0 or x + i >= 200: continue
				var c: Color = kleur[2]
				if soort == 0 and (i % 6 < 2): c = kleur[1]
				elif soort == 1 and i % 6 in [2, 3] and j % 6 in [2, 3]: c = kleur[0]
				elif soort == 2 and (i % 8 < 2 or j % 8 < 2): c = kleur[1]
				if i == 0 or j == 0: c = kleur[3]
				elif (i == 1 or j == 1) and (i + j) % 3: c = Color("#FFF3DC")         # de steken langs elk lapje
				img.set_pixel(x + i, y + j, c)
			x += breed
			nr += 1
		y += hoog
		rij += 1
	for x in 200:
		for j in 5 if x % 4 < 2 else 2: img.set_pixel(x, 79 + j, Palet.GEEL[1 if j < 3 else 2] if j else Palet.GEEL[4])
	return Art.Plaat.new(img, 0, 0)

static func _aarde() -> Art.Plaat:
	var img := Image.create_empty(256, 88, false, Image.FORMAT_RGBA8)
	for y in 88: for x in 256:
		var r := Ruis.wolk(x, y * 1.7, 9.0, 4)
		var c: Color = Palet.AARDE[3 if r > 0.6 else 4 if r > 0.4 else 5]
		if Ruis.punt(x, y, 6) < 0.03: c = Palet.AARDE[2]
		if Ruis.punt(x, y, 7) < 0.02: c = Color("#C9D6F2")
		img.set_pixel(x, y, Color(c.r * 0.82, c.g * 0.84, c.b))
	return Art.Plaat.new(img, 0, 0)

static func _plank() -> Art.Plaat:
	var img := Image.create_empty(256, 9, false, Image.FORMAT_RGBA8)
	for y in 9: for x in 256:
		var c: Color = Palet.HOUT[4 if y > 2 else 3]
		if y > 2 and Ruis.vlek(x, y * 9.0, 11.0, 3) > 0.62: c = Palet.HOUT[5]
		if y == 8: c = Palet.HOUT[6]
		if y < 3 and Ruis.vlek(x, 0, 13.0, 9) * 3.4 > y: c = Color("#D6E0F6") if y < 2 else Color("#B4C4E8")      # sneeuw op de rand
		img.set_pixel(x, y, c)
	return Art.Plaat.new(img, 0, 0)

static func _mand(vol: bool) -> Art.Plaat:
	var t := Penseel.new(48, 46)
	if vol:
		for q: Array in [[14, 22, 0, -14], [34, 22, 3, 16], [24, 17, 1, 0], [19, 26, 4, -8], [30, 26, 2, 8]]:
			var m := _muts(q[2], 0).img.get_region(Rect2i(4, 0, 20, 18))      # de flappen hangen erin
			t.plak(m, q[0] - 10, q[1] - 10)
	t.vh([[5, 24], [43, 24], [39, 43], [9, 43]], Palet.HOUT, {"toon": 3})
	t.verf(Rect2i(0, 24, 48, 20), func(x: int, y: int, was: Color) -> Color:
		return Palet.HOUT[2 if ((x / 4) + (y / 3)) % 2 else 4] if y > 26 and y < 42 and x > 7 and x < 40 else was)
	t.bk(3, 22, 45, 27, Palet.HOUT, {"rond": 2, "toon": 2})
	for x in range(5, 44, 4): t.stip([[x, 25], [x + 1, 24]], Palet.HOUT[4])
	return Art.Plaat.new(t.klaar(), -24, -44)

## Het bordje op een stok; het getal zet het spel er zelf op.
static func _bord() -> Art.Plaat:
	var t := Penseel.new(50, 56)
	t.bk(23, 30, 27, 55, Palet.HOUT, {"toon": 4})
	t.bk(2, 3, 48, 35, Palet.HOUT, {"rond": 3, "toon": 2})
	t.bk(5, 6, 45, 32, Palet.GROT, {"rond": 2, "toon": 5, "glad": true})
	for x in range(3, 47): if Ruis.vlek(x, 0, 9.0, 2) > 0.35: t.stip([[x, 3], [x, 4]], Color("#D6E0F6"))
	return Art.Plaat.new(t.klaar(), -25, -55)

static func _slak(g: String) -> Art.Plaat:
	var t := Penseel.new(34, 28)
	var huid := [Color("#FFE7C4"), Color("#F6D2A2"), Color("#EDBC86"), Color("#D69E6E"), Color("#B37F5C")]
	var op := 2 if g != "rust" else 0
	t.vh([[2, 26], [8, 22], [22, 22], [23, 15 - op], [29, 14 - op], [30, 21], [27, 26]], huid, {"toon": 2})
	t.ov(26, 15 - op, 4.2, 4.0, huid, {"toon": 2})
	t.st([[24, 13 - op], [23, 7 - op]], 1.6, huid, {"toon": 3})
	t.st([[28, 13 - op], [29, 7 - op]], 1.6, huid, {"toon": 3})
	t.ov(12, 16, 8.2, 8.0, Palet.ROZE, {"toon": 2, "bol": true})
	t.ring(12, 16, 5.2, 5.0, 1.4, Palet.ROZE, {"toon": 4, "lijn": false, "glad": true, "van": 30, "tot": 320})
	t.ov(12, 16, 1.6, 1.6, Palet.ROZE, {"toon": 4, "lijn": false, "glad": true})
	for x: int in [23, 29]:
		t.ov(x, 6 - op, 2.4, 2.4, [WIT, WIT, WIT], {"toon": 0, "glad": true})
		if g == "blij": t.stip([[x - 1, 6 - op], [x, 5 - op], [x + 1, 6 - op]], OOG)
		else: t.stip([[x, 6 - op], [x, 5 - op]] if g == "rust" else [[x, 4 - op], [x, 3 - op], [x - 1, 4 - op]], OOG)
	t.stip([[27, 17 - op], [28, 17 - op], [29, 16 - op]] if g != "op" else [[28, 17 - op], [29, 17 - op], [28, 18 - op], [29, 18 - op]], MOND)
	return Art.Plaat.new(t.klaar(), -13, -26)

static func _maan(g: String) -> Art.Plaat:
	var t := Penseel.new(40, 40)
	var geel := [Color("#FFFBE6"), Color("#FFF3CF"), Color("#FBE6B4"), Color("#EBCF9A"), Color("#D3B286")]
	t.ov(20, 20, 17, 17, geel, {"toon": 1, "bol": true})
	for q: Array in [[11, 12, 3.0], [29, 27, 3.6], [13, 29, 2.2], [27, 9, 1.8]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, geel, {"toon": 3, "lijn": false, "glad": true, "op": true})
	if g == "slaapt":
		for x: int in [12, 23]: t.stip([[x, 19], [x + 1, 20], [x + 2, 20], [x + 3, 20], [x + 4, 19]], Color("#8A6A6A"))
		t.stip([[19, 25], [20, 25]], Color("#8A6A6A"))
	else:
		for x: int in [13, 24]: for i in 3: for j in 4: t.stip([[x + i, 17 + j]], WIT if i == 2 and j == 0 else OOG)
		t.stip([[18, 25], [19, 24], [20, 24], [21, 25], [18, 26], [19, 27], [20, 27], [21, 26], [19, 25], [20, 25], [19, 26], [20, 26]], MOND)
	t.stip([[10, 23], [11, 23], [28, 23], [29, 23]], Color("#F0B7A0"))
	return Art.Plaat.new(t.klaar(), -20, -20)

static func _lamp(aan: bool) -> Art.Plaat:
	var img := Image.create_empty(17, 17, false, Image.FORMAT_RGBA8)
	for y in 17: for x in 17:
		var d := Vector2(x - 8, y - 9).length()
		if aan and d < 8.3 and d > 3.2: img.set_pixel(x, y, Color(Palet.LICHT_D, 0.38 if d < 5.6 else 0.18))
		if d <= 3.2: img.set_pixel(x, y, (WIT if x > 8 and y < 9 else Palet.LICHT if d < 2.4 else Palet.LICHT_D) if aan else (Color("#8794BE") if d < 2.4 else Color("#6473A3")))
	for x in 3: img.set_pixel(7 + x, 5, Palet.GROT[5])
	return Art.Plaat.new(img, -8, -5)

## Een krans van licht om een krop; het gezicht blijft vrij.
static func _gloed() -> Art.Plaat:
	var img := Image.create_empty(34, 32, false, Image.FORMAT_RGBA8)
	for y in 32: for x in 34:
		var d := Vector2((x - 16.5) / 1.06, y - 15.5).length()
		if d > 9.0 and d < 15.5: img.set_pixel(x, y, Color(Palet.LICHT, 0.75 if d > 11.5 and d < 13.5 else 0.35))
	return Art.Plaat.new(img, -17, -16)

## De cijfers achter een rij: klein, dus met open buiken en een donkere rand. Het voetpunt is links boven.
const CIJFERS := ["_###_ #...# #...# #...# #...# #...# #...# #...# _###_", "__#__ _##__ #.#__ __#__ __#__ __#__ __#__ __#__ #####", "_###_ #...# ....# ....# ...#_ __#__ _#___ #.... #####", "_###_ #...# ....# ....# __##_ ....# ....# #...# _###_",
	"...#_ ..##_ ..##_ .#.#_ .#.#_ #..#_ ##### ...#_ ...#_", "##### #.... #.... ####_ ....# ....# ....# #...# _###_", "__##_ _#___ #.... #.... ####_ #...# #...# #...# _###_", "##### ....# ....# ...#_ ...#_ __#__ __#__ _#___ _#___",
	"_###_ #...# #...# #...# _###_ #...# #...# #...# _###_", "_###_ #...# #...# #...# _#### ....# ....# ...#_ _##__"]
static func _cijfer(n: int) -> Art.Plaat:
	var img := Image.create_empty(9, 13, false, Image.FORMAT_RGBA8)
	var rijen: PackedStringArray = CIJFERS[n].split(" ")
	for stap in 2: for y in 9: for x in 5:
		if rijen[y][x] != "#": continue
		if stap == 0: img.fill_rect(Rect2i(x + 0, y + 1, 4, 3), Color("#6A3F3A"))
		else: img.fill_rect(Rect2i(x + 1, y + 2, 2, 1), Color("#FFF2B0") if y < 4 else Color("#FFD04A"))
	return Art.Plaat.new(img, 0, 0)

## Zo'n bel die groeit en krimpt als iemand snurkt.
static func _bel() -> Art.Plaat:
	var img := Image.create_empty(9, 9, false, Image.FORMAT_RGBA8)
	for y in 9: for x in 9:
		var d := Vector2(x - 4, y - 4).length()
		if d < 4.4: img.set_pixel(x, y, Color(0.85, 0.94, 1.0, 0.85 if d > 3.3 else 0.35))
	img.set_pixel(5, 2, WIT)
	img.set_pixel(6, 3, WIT)
	return Art.Plaat.new(img, -4, -8)
