# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De nacht achter het bed, en de grond waar het op ligt.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Bouw := preload("res://kern/plekbouw.gd")

const LUCHT := [Color("#2C3568"), Color("#33407A"), Color("#3E4C88"), Color("#4C5B96"), Color("#5D6CA4"), Color("#7281B2"), Color("#8B97C0")]
const SNEEUW := [Color("#C9D6F2"), Color("#B4C4E8"), Color("#9FB2DC"), Color("#8B9FCE"), Color("#768BBD")]
const GROEN := [Color("#7FA594"), Color("#668E84"), Color("#547A78")]

static func nacht() -> Image:
	Jaar.zet("winter", "")
	var v := Bouw.new()
	v.id = "mutsen"
	v.map = "res://plekken/moestuin"
	v.zaad = 4
	v.avond = true
	v.tint = Vector3(0.46, 0.53, 0.76)
	v.maat(270, 330, Vector2i(135, 206))
	v.lucht(LUCHT, 214, {"avond": LUCHT})
	var nk := Color("#7F8CBC")
	v.verte("bergen/hoog", 214, 54, {"nevel": 0.62, "nevelkleur": nk, "zaad": 7, "schuif": 60})
	v.verte("heuvels/ver", 222, 34, {"nevel": 0.45, "nevelkleur": nk, "zaad": 11})
	v.verte("heuvels/velden", 236, 34, {"nevel": 0.22, "nevelkleur": nk, "zaad": 7, "schuif": 150})
	v.verte("bos/den", 240, 13, {"nevel": 0.18, "nevelkleur": nk, "zaad": 5, "schuif": 60})
	v.grond("gras", 232)
	v.zet("molentje", -17, 17, {"p": {"zonder_rand": true}, "schaduw": false})
	var img := v.maak_af()
	Jaar.zet("", "")
	return img.get_region(Rect2i(0, 0, 270, 240))

## Ruis die na `b` bij `h` weer op zichzelf aansluit.
static func _om(x: int, y: int, b: int, h: int, maat: float, zaad: int) -> float:
	var tx := x / float(b)
	var ty := y / float(h)
	var f := func(a: float, c: float) -> float: return Ruis.wolk(a, c * 1.9, maat, zaad)
	return lerpf(lerpf(f.call(x, y), f.call(x - b, y), tx), lerpf(f.call(x, y - h), f.call(x - b, y - h), tx), ty)

static func grond() -> Image:
	var img := Image.create_empty(270, 160, false, Image.FORMAT_RGBA8)
	for y in 160: for x in 270:
		var r := _om(x, y, 270, 160, 34.0, 3)
		var t := (0.62 - r) * 6.0 + 1.0 + (0.35 if (x + y) % 2 else 0.0)
		img.set_pixel(x, y, SNEEUW[clampi(int(t), 0, 3)])
	for i in 74:                                             # waar het gras er nog doorheen komt
		var p := Vector2i(Ruis.heel(i, 1, 9) % 270, Ruis.heel(i, 2, 9) % 160)
		if _om(p.x, p.y, 270, 160, 34.0, 3) > 0.52 and i % 3: continue
		for s: Array in ([[-2, 1, 1], [-1, 3, 0], [0, 4, 1], [1, 2, 0], [2, 3, 2]] if i % 2 else [[-1, 2, 1], [0, 3, 0], [1, 2, 2]]):
			for j: int in s[1]: img.set_pixel(posmod(p.x + s[0], 270), posmod(p.y - j, 160), GROEN[s[2]])
			img.set_pixel(posmod(p.x + s[0], 270), posmod(p.y + 1, 160), SNEEUW[4])
	return img
