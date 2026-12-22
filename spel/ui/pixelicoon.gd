# SPDX-License-Identifier: GPL-3.0-or-later
class_name PixelIcoon
extends RefCounted
## Kleine tekentjes in kunstpixels, voor op een knop:   PixelIcoon.op(knop, "mic")

const TEKENS := {
	"mic": ["...###...", "..#####..", "..#####..", "..#####..", "..#####..", "#.#####.#", "#.#####.#", "#..###..#", ".#.....#.", "..#####..", "....#....", "..#####.."],
	"vink": [".........#", "........##", ".......##.", "#.....##..", "##...##...", ".##.##....", "..###.....", "...#......"],
	"weg": ["...##......", "..##.......", ".##........", "##########.", "###########", ".##......##", "..##.....##", "...##....##", ".......###.", "......###.."],
	"verder": ["##.....", "####...", "######.", "#######", "######.", "####...", "##....."],
	"meer": ["##...##...##", "##...##...##"],
	"wis": ["...#......", "..##......", ".#########", "##########", ".#########", "..##......", "...#......"],
	"vorige": [".....##", "...####", ".######", "#######", ".######", "...####", ".....##"],
	"vinger": ["...##.....", "...##.....", "...##.....", "...#####..", "...#######", "##.#######", "##########", ".#########", "..########", "...######."],
}
const FIJN := 3                     ## elke kunstpixel wordt 3 x 3, dan blijft hij scherp bij dichtheid 3
static var _kas := {}

static func plaatje(naam: String, kleur := Stijl.INKT) -> Texture2D:
	var id := naam + kleur.to_html()
	if _kas.has(id): return _kas[id]
	var rijen: Array = TEKENS[naam]
	var img := Image.create_empty(str(rijen[0]).length() * FIJN, rijen.size() * FIJN, false, Image.FORMAT_RGBA8)
	for y in rijen.size():
		for x in str(rijen[y]).length():
			if rijen[y][x] == "#": img.fill_rect(Rect2i(x * FIJN, y * FIJN, FIJN, FIJN), kleur)
	_kas[id] = ImageTexture.create_from_image(img)
	return _kas[id]

static func op(knop: Button, naam: String) -> void:
	var t := plaatje(naam)
	knop.icon = t
	knop.add_theme_constant_override("icon_max_width", roundi(t.get_width() / float(FIJN) * 2.0 * PixelVak.PX))
	knop.add_theme_constant_override("h_separation", 12)
	for w: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_hover_pressed_color"]:
		knop.add_theme_color_override(w, Color.WHITE)
