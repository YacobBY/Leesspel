# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het plaatje van het wachtvel (spel/web/shell.html): de molen met zijn wieken, de rand van de heuvel, een vlieger, wolken, mist en klavertjes.
## Alles staat er op dezelfde plek als straks op de titel; zo groeit het wachtvel vanzelf in het spel over. wachtvel.py zet het in de pagina.
## Een vel met vaste plekken, zodat de css niet verandert:
##   (0, 0)     acht keer 96 x 106   de wieken, met de naaf op (48, 53)
##   (0, 106)   66 x 96   de molen        (70, 106)  27 x 80  vlieger met staart        (100, 106) 70 x 31  (172, 106) 40 x 16   wolken
##   (216, 106) 15 x 16 leeg klavertje    (232, 106) 15 x 16  vol klavertje
##   (250, 106) 270 x 40  een baan mist die naadloos doorloopt
##   (522, 106) 52 x 52   de zon
##   (0, 204)   270 x 70  de rand van de heuvel
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Modellen := preload("res://titel/modellen.gd")
const Film := preload("res://titel/film.gd")
const HEUVEL := 70

static func vel(heuvel: Image) -> Image:
	var uit := Image.create_empty(768, 204 + HEUVEL, false, Image.FORMAT_RGBA8)
	for k in 8: _leg(uit, Art.bak(Modellen.wieken({"beeld": k})), Vector2i(96 * k + 48, 53))
	var molen: Art.Plaat = Art.bak(Modellen.molen())
	_leg(uit, molen, Vector2i(-molen.dx, 106 - molen.dy))
	print("KLAAR wacht: molen %s op %d, %d" % [molen.img.get_size(), molen.dx, molen.dy])
	_leg(uit, Film.doek(0, 6), Vector2i(83, 124))
	for i in 3: _leg(uit, _strik(i), Vector2i(83 + [2, -2, 1][i], 150 + i * 9))
	for i in 34: uit.set_pixel(83 + int(roundf(sin(i * 0.3) * 1.6)), 142 + i, Color("#FFFAF0"))
	_leg(uit, Modellen.wolk({"breed": 58, "zaad": 3}), Vector2i(100 + 35, 106 + 29))
	_leg(uit, Modellen.wolk({"breed": 28, "zaad": 5}), Vector2i(172 + 20, 106 + 14))
	for k in 2: _leg(uit, Film.klaver(k == 1), Vector2i(216 + 16 * k + 7, 106 + 16))
	_mist(uit, Vector2i(250, 106))
	for y in 51:
		for x in 51:
			var af := Vector2(x - 25, y - 25).length()
			if af < 25.0: uit.set_pixel(522 + x, 106 + y, Color("#FFF9E4") if af < 9.0 else Color("#FFF1D6") if af < 15.0 else Color("#FDEFD9"))
	uit.blit_rect(heuvel, Rect2i(0, 0, 270, HEUVEL), Vector2i(0, 204))
	for y in range(46, HEUVEL):                                # onderaan lost de tekening op in een effen groen, dat de pagina zelf verder kleurt
		for x in 270:
			var k := uit.get_pixel(x, 204 + y)
			if k.a > 0.0 and (y - 46) / float(HEUVEL - 48) > ([0.0, 0.5, 0.125, 0.625, 0.75, 0.25, 0.875, 0.375][(x % 4) + (y % 2) * 4] + 0.06): uit.set_pixel(x, 204 + y, Color("#ABD48C"))
	return uit

static func _leg(uit: Image, p: Art.Plaat, waar: Vector2i) -> void:
	uit.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), waar + Vector2i(p.dx, p.dy))

static func _strik(i: int) -> Art.Plaat:
	return preload("res://kern/teken.gd").vel(["DD.....DD", "DlD...DlD", "DllDDDllD", "DlllDlllD", "DllDDDllD", "DlD...DlD", "DD.....DD"], {"D": Color(["#C06A86", "#D0964A", "#4B7F77"][i]), "l": Color(["#F8C2D1", "#FFE9A0", "#9DD5BF"][i])}, -4, -3)

## Ochtendmist: bollen die onderaan samenvloeien. Loopt links en rechts in elkaar over.
static func _mist(uit: Image, waar: Vector2i) -> void:
	for y in 40:
		for x in 270:
			var top := 99.0
			for i in 9:
				var m := i * 30.0 + Ruis.punt(i, 1, 3) * 14.0
				var r := 15.0 + Ruis.punt(i, 2, 3) * 11.0
				var dx := absf(x - m)
				dx = minf(dx, 270.0 - dx)
				if dx < r: top = minf(top, 24.0 - sqrt(r * r - dx * dx) * 0.9 + Ruis.punt(i, 4, 3) * 6.0)
			if y < minf(top, 22.0): continue
			uit.set_pixel(waar.x + x, waar.y + y, Color("#FFFFFF") if y - top < 5.0 else Color("#F4F7F4") if y - top < 11.0 or (y - top < 13.0 and (x + y) % 2 == 0) else Color("#EAF1EC"))
