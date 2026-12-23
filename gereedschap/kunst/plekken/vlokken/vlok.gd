# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De gehaakte sneeuwvlokken. Een vlok is twee laagjes: een hart (ster, rond, hart) en een rand (punt, boog, bol), 24 bij 24 en 7 bij 7.
## Roomwit met een lichtblauwe schaduwtoon; het middelste steekje is rood als het kind hem zelf maakte.
const WIT := Color("#FFFDF6")
const SCHADUW := Color("#C4D8EC")
const RAND := Color("#93B1D6")
const ROOD := Color("#D9534F")
const HARTEN := ["ster", "rond", "hart"]
const RANDEN := ["punt", "boog", "bol"]
const KL := {"w": WIT, "s": SCHADUW, "r": ROOD}

## Links boven een kwart van 12 bij 12; de rest is het spiegelbeeld. Alleen het hart heeft geen spiegelbeeld van boven naar onder.
const GROOT := {
	"ster": ["............", "............", "............", "............", "............", "............", "............", "..........ww", ".......w...w", ".......www.w", "........swww", "..........wr"],
	"rond": ["............", "............", "............", "............", "............", "............", ".........www", ".......wws..", "......ws....", "......w.....", "......w....w", "......w...wr"],
	"punt": ["..........sw", ".........w.w", "..........ww", "..........sw", ".w.ws......w", "..sww......w", ".wwww......w", "...swws.....", ".....wws....", "............", "............", "............"],
	"boog": ["........wwww", "......wwssss", ".....wws....", "....sww.....", "..wwwsw.....", ".wwss.sw....", ".ws....ssw..", ".w.......www", "ww..........", "ws..........", "sww.........", ".sww........"],
	"bol": ["..........ww", ".........www", ".........www", "..........ss", ".ww........w", "wwwws......w", "wwwww......w", "swwwsw......", ".sss..ww....", "............", "............", "............"]}
const HART := ["............", ".ww....ww...", "wwww..wwww..", "wsswwwwssw..", "ws..ww..sw..", "wws....sww..", ".wws..sww...", "..wwssww....", "...wwww.....", "....ww......"]
const KLEIN := {
	"ster": [".......", ".......", "...w...", "..wrw..", "...w...", ".......", "......."],
	"rond": [".......", ".......", "..www..", "..wrw..", "..www..", ".......", "......."],
	"hart": [".......", ".......", "..w.w..", "..wrw..", "...w...", ".......", "......."],
	"punt": ["w..w..w", ".w.w.w.", ".......", ".......", ".......", ".w.w.w.", "w..w..w"],
	"boog": ["..www..", ".w...w.", "w.....w", "w.....w", "w.....w", ".w...w.", "..www.."],
	"bol": ["...w...", "w.....w", ".......", ".......", ".......", "w.....w", "...w..."]}

static func _leeg(b: int) -> Image: return Image.create_empty(b, b, false, Image.FORMAT_RGBA8)

static func groot(naam: String, rood := true) -> Image:
	var img := _leeg(24)
	if naam == "hart":
		for y in HART.size():
			for x in 12:
				if KL.has(HART[y][x]): img.set_pixel(x + 7, y + 7, KL[HART[y][x]])
		for q in [[11, 12], [12, 12], [11, 13], [12, 13]]: img.set_pixel(q[0], q[1], ROOD if rood else WIT)
		return img
	var g: Array = GROOT[naam]
	for y in 24:
		for x in 24:
			var c: String = g[mini(y, 23 - y)][mini(x, 23 - x)]
			if not KL.has(c): continue
			var k: Color = KL[c]
			if c == "r" and not rood: k = WIT
			img.set_pixel(x, y, k)
	return img

static func klein(naam: String, rood := true) -> Image:
	var img := _leeg(7)
	for y in 7:
		for x in 7:
			var c: String = KLEIN[naam][y][x]
			if c != ".": img.set_pixel(x, y, ROOD if c == "r" and rood else WIT)
	return img

static func op_elkaar(a: Image, b: Image) -> Image:
	var uit: Image = b.duplicate()
	uit.blend_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
	return uit

## Met een lichtblauw randje, voor op de sneeuw: rondom een pixel groter.
## klein: alleen een lijntje schaduw onder elk steekje, anders is het vlokje van 7 bij 7 een blauw blokje.
static func met_rand(img: Image, klein := false) -> Image:
	var uit := _leeg(img.get_width() + 2)
	for y in uit.get_height():
		for x in uit.get_width():
			for d in ([[0, -1]] if klein else [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]):
				var q := Vector2i(x - 1 + d[0], y - 1 + d[1])
				if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a > 0.5: uit.set_pixel(x, y, RAND)
	uit.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ONE)
	return uit

## De acht oude vlokken van de wintermuur, 13 bij 13, elk een kwart van 7 bij 7.
const OUD := [
	["......w", ".w...ww", "..w.w.w", "...ww.w", "..ww..w", ".w...ww", "wwwwwww"],
	["....www", "..ww..w", ".w..w.w", ".w.w..w", "w.w..ww", "w...www", "wwwwww."],
	["w.....w", ".ww..ww", ".w.w..w", "..w.w.w", "....www", ".w..www", "wwwwwww"],
	[".....ww", ".www..w", ".w.ww.w", ".ww...w", "..w.www", "w...w..", "wwwww.w"],
	["...w..w", "..w.w.w", ".w...ww", "w..w..w", ".w..w.w", "..w..ww", "wwwwwww"],
	[".....ww", "...ww..", "..w..ww", ".w.ww.w", ".w.w.ww", "w.w.www", "w.wwwww"],
	["......w", "..w.www", ".www..w", "..w.w.w", ".w.w.ww", ".w..www", "wwwwwww"],
	["..w..ww", ".www..w", "www.w.w", ".w.w..w", "..w.www", "w...www", "wwwwwww"]]

static func oud(nr: int, kl: Color, schaduw: Color) -> Image:
	var img := _leeg(13)
	for y in 13:
		for x in 13:
			if OUD[nr][mini(y, 12 - y)][mini(x, 12 - x)] == "w": img.set_pixel(x, y, schaduw if y > 6 and (x + y) % 3 == 0 else kl)
	return img
