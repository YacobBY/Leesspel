# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Snel kijken naar een dier uit kern/gast/, zonder het spel te raken. Aangeroepen door `keur.sh dier <dier>`:
##   -- bak <dier> <deel> <van hoeveel> <werkmap> [houding ...]      een deel van de platen, elk in een vak van VB x VH met hetzelfde voetpunt
##   -- vel <dier> <werkmap> <map beeld> <uit> [houding ...]         maakt er de vellen van
const Gasten := preload("res://kern/gasten.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")
const Teken := preload("res://kern/teken.gd")
const VB := 76
const VH := 88
const VOET := Vector2i(38, 70)
const GRAS := Color("#CCE1B2")
const PAPIER := Color("#FFF7EC")
const INKT := Color("#4A3F47")
const KANT := [0, 3, 1, 2]                    ## twee keer van voren, twee keer van achteren
## Van elke rol op het rollenvel.
const KORT := [["rust", 0], ["rust", 3], ["rust", 1], ["rust", 2], ["loopA", 0], ["zit", 0], ["sip", 0], ["schrikA", 0], ["juichA", 0], ["juichA", 1], ["wuifA", 0], ["slaaptA", 0]]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a[0] == "bak": _bak(a[1], int(a[2]), int(a[3]), a[4], a.slice(5))
	else: _vel(a[1], a[2], a[3], a[4], a.slice(5))
	print("KLAAR")
	quit(0)

func _process(_d: float) -> bool: return true

static func rol(naam: String) -> Array:
	for r in Rollen.alles():
		if r[0] == naam: return r
	push_error("onbekend dier of rol '%s'" % naam)
	return []

static func rollen(dier: String) -> Array: return Rollen.alles().filter(func(r): return r[1] == dier and r[0] != dier)

## Wat er gebakken wordt: [rol, houding, richting].
static func lijst(naam: String, houdingen: Array) -> Array:
	var r := rol(naam)
	var uit := []
	for h in (houdingen if not houdingen.is_empty() else r[5]): uit.append([r, h, KANT])
	if houdingen.is_empty() and not "@" in naam:
		for q in rollen(naam):
			var per := {}
			for k in KORT: per[k[0]] = per.get(k[0], []) + [k[1]]
			for h in per: uit.append([q, h, per[h]])
	return uit

func _bak(naam: String, deel: int, van: int, map: String, houdingen: Array) -> void:
	var l := lijst(naam, houdingen)
	for i in range(deel, l.size(), van):
		var r: Array = l[i][0]
		for d in l[i][2]:
			var p := Gasten.plaat(r[1], l[i][1], d, r[2], r[3], r[4])
			var vak := Image.create_empty(VB, VH, false, Image.FORMAT_RGBA8)
			var o := VOET + Vector2i(p.dx, p.dy)
			if o.x < 0 or o.y < 0 or o.x + p.img.get_width() > VB or o.y + p.img.get_height() > VH: print("MELDING LET OP: %s %s/%d is groter dan het vak: %s vanaf %s" % [r[0], l[i][1], d, p.img.get_size(), o])
			vak.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), o)
			vak.save_png("%s/%s_%s_%d.png" % [map, r[0], l[i][1], d])

func _vel(naam: String, map: String, beeld: String, uit: String, houdingen: Array) -> void:
	var hs: Array = houdingen if not houdingen.is_empty() else rol(naam)[5]
	_overzicht(naam, hs, map, beeld, uit + ".png")
	# 3x
	var per := 14
	for blad in ceili(float(hs.size()) / per):
		var deel: Array = hs.slice(blad * per, (blad + 1) * per)
		var img := _leeg(2 * (4 * VB * 3 + 8) + 8, ceili(deel.size() / 2.0) * (VH * 3 + 8) + 8)
		for i in deel.size():
			var x := 8 + (i % 2) * (4 * VB * 3 + 8)
			var y := 8 + (i / 2) * (VH * 3 + 8)
			img.fill_rect(Rect2i(x, y, 4 * VB * 3, VH * 3), GRAS)
			for d in 4: _op(img, _pl(map, naam, deel[i], KANT[d]), x + d * VB * 3, y, 3)
			Teken.schrijf(img, deel[i], x + 4, y + 4, INKT, 2)
		img.save_png("%s-3x-%d.png" % [uit, blad + 1])
	if houdingen.is_empty() and not "@" in naam and not rollen(naam).is_empty():
		var rs := rollen(naam)
		var img := _leeg(KORT.size() * VB * 2 + 16, rs.size() * (VH * 2 + 8) + 8)
		for i in rs.size():
			img.fill_rect(Rect2i(8, 8 + i * (VH * 2 + 8), KORT.size() * VB * 2, VH * 2), GRAS)
			for k in KORT.size(): _op(img, _pl(map, rs[i][0], KORT[k][0], KORT[k][1]), 8 + k * VB * 2, 8 + i * (VH * 2 + 8), 2)
			Teken.schrijf(img, (rs[i][0] as String).replace("@", " "), 12, 12 + i * (VH * 2 + 8), INKT, 2)
		img.save_png(uit + "-rollen.png")

## Bovenaan de portretten (het voorbeeld), dan alles op telefoonmaat en op 1x.
func _overzicht(naam: String, hs: Array, map: String, beeld: String, uit: String) -> void:
	var tb := VB * 4 / 3
	var th := VH * 4 / 3
	var per := 4
	var rijen := ceili(float(hs.size()) / per)
	var breed := per * (4 * tb + 8) + 8
	var ph := 97 * 2 + 8
	var img := _leeg(breed, 8 + ph + rijen * (th + 4) + 8 + ceili(hs.size() / 5.0) * (VH + 4) + 8)
	var vel := "%s/portretten/%s" % [beeld, naam]
	if FileAccess.file_exists(vel + ".json"):
		var pl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(vel + ".json")).platen
		var bl := Image.load_from_file(vel + ".png")
		var i := 0
		for g in ["neutraal/0", "blij/1", "sip/0", "schrik/2", "denkt/0", "boos/0", "lacht/2"]:
			var q = pl.get("%s/%s" % [naam, g])
			if q == null: continue
			_op(img, bl.get_region(Rect2i(q.x, q.y, q.b, q.h)), 8 + i * (88 * 2 + 4), 8, 2)
			i += 1
	var y := 8 + ph
	for i in hs.size():
		var x := 8 + (i % per) * (4 * tb + 8)
		var yy := y + (i / per) * (th + 4)
		img.fill_rect(Rect2i(x, yy, 4 * tb, th), GRAS)
		for d in 4: _telefoon(img, _pl(map, naam, hs[i], KANT[d]), x + d * tb, yy)
		Teken.schrijf(img, hs[i], x + 2, yy + 2, INKT, 1)
	y += rijen * (th + 4) + 8
	for i in hs.size():
		var x := 8 + (i % 5) * (4 * VB + 8)
		var yy := y + (i / 5) * (VH + 4)
		img.fill_rect(Rect2i(x, yy, 4 * VB, VH), GRAS)
		for d in 4: _op(img, _pl(map, naam, hs[i], KANT[d]), x + d * VB, yy, 1)
	img.save_png(uit)

func _leeg(b: int, h: int) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	img.fill(PAPIER)
	return img

func _pl(map: String, naam: String, h: String, d: int) -> Image: return Image.load_from_file("%s/%s_%s_%d.png" % [map, naam, h, d])

func _op(img: Image, q: Image, x: int, y: int, m: int) -> void:
	q.convert(Image.FORMAT_RGBA8)
	if m > 1: q.resize(q.get_width() * m, q.get_height() * m, Image.INTERPOLATE_NEAREST)
	img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x, y))

## Een kunstpixel is op de telefoon 4 x 4 echte pixels = 4/3 css-pixel: zo groot zie je hem.
func _telefoon(img: Image, q: Image, x: int, y: int) -> void:
	var g := Image.create_empty(VB, VH, false, Image.FORMAT_RGBA8)
	g.fill(GRAS)
	g.blend_rect(q, Rect2i(0, 0, VB, VH), Vector2i.ZERO)
	g.resize(VB * 4, VH * 4, Image.INTERPOLATE_NEAREST)
	g.resize(VB * 4 / 3, VH * 4 / 3, Image.INTERPOLATE_BILINEAR)
	img.blit_rect(g, Rect2i(Vector2i.ZERO, g.get_size()), Vector2i(x, y))
