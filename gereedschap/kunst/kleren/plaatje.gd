# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het plaatje van 32 x 32 voor de kast, en een stuk op het portret van Komma (88 x 97, zie kern/portret.gd).
const Art := preload("res://kern/art.gd")
const Lijst := preload("res://kleren/lijst.gd")
const Pop := preload("res://kleren/pop.gd")
const Komma := preload("res://kleren/komma_portret.gd")
const MAAT := 32

## Wat te klein is om te bouwen, groot getekend. Letters: verf 0 1 2.
const LOS := {
	"bril": ["....000000..........000000....", "...00000000........00000000...", "..0011111100......0011111100..", ".001111111100....001111111100.", "00111111111100..00111111111100", "001111111111000000111111111100", "001111111111000000111111111100", "00111111111100..00111111111100", "00111111111100..00111111111100", "00111111111100..00111111111100", ".001111111100....001111111100.", "..0011111100......0011111100..", "...00000000........00000000...", "....000000..........000000...."],
	"zonnebril": ["000000000000000000000000000000", "000000000000000000000000000000", "00111111111100..00111111111100", "00121111111100..00121111111100", "00211111111100..00211111111100", "00111111111100..00111111111100", "00111111111100..00111111111100", "00111111111100..00111111111100", "00111111111100..00111111111100", "00111111111100..00111111111100", "00011111111000..00011111111000", "..0000000000......0000000000.."],
	"duikbril": ["....................000", "...................0001", "...................1110", ".000000000000000...1110", "00000000000000000..1110", "00222222222222200..1110", "00222222222222200..1110", "00222222222222200..1110", "11222222222222211..1110", "00222222222222200..1110", "00222200022222200.11110", "00022000002220000.1110.", ".0000000.0000000.1110..", "......1111111111110....", ".......1111111111......"],
	"ooglapje": ["00....................", "..000.................", ".....0000000000.......", "......1000000000......", "......10000000000000..", "......1000000000...000", ".......10000000.......", "........100000........", ".........0000........."],
	"snor": [".......0000......0000.......", "0.....0000000..0000000.....0", "00...000000000000000000...00", "0000000000000000000000000000", "0000000000000000000000000000", ".00000000000000000000000000.", "..000000000000000000000000..", "....00000000....00000000....", "......0000........0000......"],
	"wenkbrauwen": [".....000000......000000.....", "...0000000000..0000000000...", ".00000000000000000000000000.", "0000000000000000000000000000", "0000000...00000000...0000000", "000.........0000.........000"],
	"sproeten": ["......00..........", "......00....00....", "............00....", ".00...............", ".00.....00.....00.", "........00.....00.", "...............0..", "....00............", "....00.....00.....", "...........00....."],
	"stervlek": [".......00.......", "......0110......", "......0110......", ".....011110.....", "000000111100000.", "0111111111111110", ".01111111111110.", "..011111111110..", "...0111111110...", "...0111111110...", "..011111111110..", "..011110011110..", ".01110....01110.", ".000........000."],
}

static func pop(stuk: String, kleur: int) -> Object:
	var d := Pop.new()
	d.aan = stuk
	d.stofkl = Lijst.verf(stuk, kleur)
	return d

static func uit_tekst(rijen: Array, k: Array, rand := true) -> Image:
	var img := Image.create_empty(str(rijen[0]).length() + 2, rijen.size() + 2, false, Image.FORMAT_RGBA8)
	for y in rijen.size():
		for x in str(rijen[y]).length():
			if rijen[y][x] != ".": img.set_pixel(x + 1, y + 1, k[int(rijen[y][x])])
	if rand:
		var was: Image = img.duplicate()
		for y in img.get_height():
			for x in img.get_width():
				if was.get_pixel(x, y).a > 0.0: continue
				for o: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
					var q := Vector2i(x, y) + o
					if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or was.get_pixelv(q).a == 0.0: continue
					img.set_pixel(x, y, Color(was.get_pixelv(q) * 0.55, 1.0))
					break
	return img

## Zo groot als past in 32 x 32, met een rand van een pixel.
static func kast(stuk: String, kleur := 0) -> Image:
	var uit := Image.create_empty(MAAT, MAAT, false, Image.FORMAT_RGBA8)
	var img: Image
	if LOS.has(stuk): img = uit_tekst(LOS[stuk], Lijst.verf(stuk, kleur))
	else:
		var g := 2.2
		for _i in 12:
			var d := pop(stuk, kleur)
			d.groot = g
			img = d.los().img
			var m := maxi(img.get_width(), img.get_height())
			if m <= MAAT - 1: break
			g *= clampf(float(MAAT - 1) / m, 0.80, 0.985)
	uit.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i((MAAT - img.get_width()) / 2, (MAAT - img.get_height()) / 2))
	return uit

# ------------------------------------------------------------------------ het portret van Komma

const OP := {"hoofd": Vector3(-0.8, 5.0, 0), "hals": Vector3(0.4, -5.6, 0)}
const HART := Vector2(44, 60.0)            ## het midden van zijn kop bij `neutraal`

## Deze stukken op zijn rug zie je op het portret aan de riem over zijn borst.
const RIEM := ["knapzak", "rugzak"]

## Een stuk op zijn portret: Plaat ten opzichte van de linkerbovenhoek. null = niet te zien.
static func portret(stuk: String, kleur: int, gevoel: String, mond: String) -> Art.Plaat:
	var k := Lijst.verf(stuk, kleur)
	var dy: float = Komma.STAND[gevoel]["dy"]
	var soort: String = Lijst.STUKKEN[stuk]["soort"]
	var q: Art.Plaat
	var wie := Komma.komma(gevoel, mond)
	var uit := Image.create_empty(88, 97, false, Image.FORMAT_RGBA8)
	var kaal: Image = wie.d.beeld()
	if soort == "rug":
		if not stuk in RIEM: return null
		var met: Image = Komma.komma(gevoel, mond, true).d.beeld()
		for y in 97:
			for x in 88: if met.get_pixel(x, y) != kaal.get_pixel(x, y): uit.set_pixel(x, y, met.get_pixel(x, y))
		q = Art.Plaat.new(uit.duplicate(), 0, 0)
	elif LOS.has(stuk): q = _los(stuk, k, HART.y + dy)
	else:
		var d := pop(stuk, kleur)
		d.voren = true
		d.groot = 1.84 if not stuk in ["toverhoed", "bloempot"] else 1.62           # anders past de punt er niet op
		d.schuif = OP.get(soort, Vector3.ZERO)
		q = d.los()
		var o: Vector3 = d._naar(Vector3(0, 40, 0), 0)
		q = Art.Plaat.new(q.img, roundi(HART.x + q.dx - o.x), roundi(HART.y + (dy if soort != "hals" else roundf(dy * 0.35)) + q.dy - o.y))
	for y in 97:
		for x in 88:
			var van := Vector2i(x - q.dx, y - q.dy)
			var c := q.img.get_pixelv(van) if van.x >= 0 and van.y >= 0 and van.x < q.img.get_width() and van.y < q.img.get_height() and not (soort != "rug" and wie.ervoor(x, y, soort)) else Color(0, 0, 0, 0)
			if c.a > 0.0 and c.a < 1.0: c = kaal.get_pixel(x, y).lerp(Color(c, 1.0), c.a)       # glas: zijn ogen zijn er doorheen te zien
			uit.set_pixel(x, y, c)
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), r.position.x, r.position.y) if r.size.x > 0 else null

static func _los(stuk: String, k: Array, y: float) -> Art.Plaat:
	var img: Image
	var waar := Vector2(44, y)
	match stuk:
		"bril":
			img = uit_tekst([".......000....................000.......", ".....0000000................0000000.....", "...000.....000............000.....000...", "..000.......000..........000.......000..", "..00.........00..........00.........00..", ".00...........00........00...........00.", ".00...........00........00...........00.", ".0.............0000000000.............0.", ".0.............0........0.............0.", ".0.............0........0.............0.", ".00...........00........00...........00.", ".00...........00........00...........00.", "..00.........00..........00.........00..", "..000.......000..........000.......000..", "...000.....000............000.....000...", ".....0000000................0000000.....", ".......000....................000......."], k, false)
		"zonnebril": img = uit_tekst(["0000000000000000000000000000000000000000", "0000000000000000000000000000000000000000", "0023233333333330000000000232333333333300", "00323333333333300......00323333333333300", "00233333333333300......00233333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", "00333333333333300......00333333333333300", ".000000000000000........000000000000000.", "..0000000000000..........0000000000000.."], k + [Color(k[1], 0.5)], true)
		"duikbril":
			img = uit_tekst(_duik(), k + [Color(k[2], 0.22)], true)
			waar += Vector2(4, -4)
		"ooglapje":
			img = uit_tekst(["00......................................", ".0000...................................", "...00000................................", "......0000000000000.....................", "......00000000000000000.................", ".....01100000000000000000000............", ".....0100000000000..0000000000000.......", ".....0100000000000........0000000000000.", ".....0100000000000..............00000000", ".....0000000000000......................", "......00000000000.......................", ".......000000000........................", ".........00000.........................."], k, true)
			waar += Vector2(1, -1)
		"snor":
			img = uit_tekst([".........0000......0000.........", "00.....00000000..00000000.....00", "000..000000000000000000000...000", "0000000000000000000000000000000.", ".000000000000000000000000000000.", "..0000000000000..0000000000000..", "....000000000......000000000....", "......00000..........00000......"], k, true)
			waar += Vector2(0, 11.5)
		"wenkbrauwen":
			img = uit_tekst([".....0000000............0000000.....", "..00000000000..........00000000000..", ".0000000000000........0000000000000.", "00000000000000........00000000000000", "00000.....0000........0000.....00000", "00...........................00....0"], k, true)
			waar += Vector2(0, -10)
		"sproeten":
			img = uit_tekst(["00..00.......................00..00", "00..00.......................00..00", "...................................", "..00..00...................00..00..", "..00..00...................00..00..", "...................................", "00..00.......................00..00", "00..00.......................00..00"], k, false)
			waar += Vector2(0, 8)
		"stervlek":
			img = uit_tekst(LOS[stuk], k, false)
			waar += Vector2(-16, 8)
	return Art.Plaat.new(img, roundi(waar.x - img.get_width() / 2.0), roundi(waar.y - img.get_height() / 2.0))

## De duikbril van voren: een rand, licht glas (3) met een veeg glans (2), en de snorkel ernaast.
static func _duik() -> Array:
	var r := []
	for y in 36:
		var s := ""
		for x in 46:
			var c := "."
			var u := absf(x - 19.0)
			var v := y - 20.0
			if u <= 19 and absf(v) <= 12 and u + absf(v) <= 28:
				var binnen := u < 16.5 and absf(v) < 9.5 and u + absf(v) < 24
				c = "0" if not binnen or v > 6 and u < 3.5 else ("2" if x + y in [44, 45, 48] and v < -2 else "3")
			if x in [40, 41, 42, 43] and y > 4 and y < 31: c = "0" if y > 10 else "1"
			if y in [31, 32, 33, 34] and x > 24 and x <= 43 - maxi(0, y - 32): c = "1"
			if x > 38 and x < 40 and y in [19, 20, 21]: c = "1"
			s += c
		r.append(s)
	return r

