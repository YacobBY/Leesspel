# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/kijkvel.gd"
## Kijkvel van de jaargetijden. Aangeroepen door keur.sh jaar:  -- <spel/plekken/<id> | titel | kaart> <spel/jaargetijden> <uit.png> <spel>
## Zomer, herfst, winter en lente naast elkaar op telefoonmaat (4x), met twee dieren en een maatje; <uit>-klein.png op 1x (voor het grote vel),
## <uit>-avond.png de avonden op 2x.
const JAREN := ["zomer", "herfst", "winter", "lente"]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a[0] == "titel": _titel(a[1], a[2], a[3])
	elif a[0] == "alles": _alles(a[1], a[2])
	elif a[0] == "kaart": _kaart(a[1], a[2], a[3])
	else: _jaren(a[0], a[1], a[2])
	Art.sluit()
	print("KLAAR")
	quit(0)

func _naast(uit: String, b: int, h: int, m: int, maak: Callable) -> void:
	var img := Image.create_empty((b + 6) * 4 - 6, h, false, Image.FORMAT_RGBA8)
	for i in 4: img.blit_rect(maak.call(i), Rect2i(0, 0, b, h), Vector2i(i * (b + 6), 0))
	if m == 4: img.save_png(uit.get_basename() + "-klein.png")
	img.resize(img.get_width() * m, h * m, Image.INTERPOLATE_NEAREST)
	img.save_png(uit)

## Alle kleine vellen uit `map` onder elkaar, in drie kolommen.
func _alles(map: String, uit: String) -> void:
	var beelden: Array = []
	for f in DirAccess.get_files_at(map): if f.ends_with("-klein.png"): beelden.append([_laad(map + "/" + f), f.trim_suffix("-klein.png")])
	beelden.sort_custom(func(a, b): return a[0].get_height() * 10000 + a[0].get_width() < b[0].get_height() * 10000 + b[0].get_width() if a[0].get_size() != b[0].get_size() else a[1] < b[1])
	var y := [0, 0, 0]
	var plek: Array = []
	for q in beelden:
		var k := y.find(y.min())
		plek.append(Vector2i(k * 1116 + 6, y[k] + 14))
		q[0].convert(Image.FORMAT_RGBA8)
		if q[0].get_width() > 1098: q[0].resize(1098, q[0].get_height() * 1098 / q[0].get_width(), Image.INTERPOLATE_BILINEAR)
		y[k] += q[0].get_height() + 20
	var img := Image.create_empty(3 * 1116, y.max() + 6, false, Image.FORMAT_RGBA8)
	img.fill(PAPIER)
	for i in beelden.size():
		img.blit_rect(beelden[i][0], Rect2i(Vector2i.ZERO, beelden[i][0].get_size()), plek[i])
		Teken.schrijf(img, beelden[i][1], plek[i].x, plek[i].y - 10, Color("#4A3F47"), 1)
	img.save_png(uit)

## De titel zoals hij in het spel ligt: het dal, wat er los in staat, en de heuvel ervoor. Ook -avond (de nacht van de film).
func _titel(jaren: String, uit: String, spel: String) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(spel + "/schermen/titel/beeld/dingen.json"))
	platen = d.platen
	var pak := func(i: int, f: String) -> Image: return _laad(("%s/titel/%s/%s.png" % [jaren, JAREN[i], f]) if i > 0 else ("%s/schermen/%s/beeld/%s.png" % [spel, "intro" if f == "nacht" else "titel", f]))
	_naast(uit, 270, 600, 4, func(i: int) -> Image:
		var img := Image.create_empty(270, 760, false, Image.FORMAT_RGBA8)
		img.blit_rect(pak.call(i, "dal"), Rect2i(0, 0, 270, 520), Vector2i.ZERO)
		vel = pak.call(i, "dingen")
		var lijst: Array = d.dingen.duplicate()
		lijst.sort_custom(func(a, b): return a.x + a.z + a.d < b.x + b.z + b.d)
		for g in lijst:
			var q := _los(g.beeld[0])
			img.blend_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), Vector2i(roundi(d.oorsprong[0] + (g.x - g.z) * 2.0), roundi(d.oorsprong[1] + g.x + g.z - g.y * 2.0)) + q[1])
		img.blend_rect(pak.call(i, "heuvel"), Rect2i(0, 0, 270, 300), Vector2i(0, 460))
		return img.get_region(Rect2i(0, 100, 270, 600)))
	_naast(uit.get_basename() + "-avond.png", 270, 520, 2, func(i: int) -> Image: return pak.call(i, "nacht"))

func _kaart(jaren: String, uit: String, spel: String) -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(spel + "/beeld/kaart.json")).platen["dal"]
	_naast(uit, 270, 465, 4, func(i: int) -> Image: return _laad(("%s/%s/kaart/kaart.png" % [jaren, JAREN[i]]) if i > 0 else spel + "/beeld/kaart.png").get_region(Rect2i(p.x, p.y, p.b, p.h)))

func _jaren(map: String, jaren: String, uit: String) -> void:
	j = JSON.parse_string(FileAccess.get_file_as_string(map + "/plek.json"))
	platen = JSON.parse_string(FileAccess.get_file_as_string(map + "/dingen.json")).platen
	var weg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(jaren + "/uit.json"))
	var alle: Array = j.dingen
	var b: int = j.maat[0]
	var h: int = j.maat[1]
	var dag := Image.create_empty((b + 6) * 4 - 6, h, false, Image.FORMAT_RGBA8)
	var nacht := dag.duplicate()
	var heeft := false
	for i in 4:
		var hier: String = "%s/%s/%s" % [jaren, JAREN[i], j.id]
		var pak := func(f: String) -> Image:
			var img := _laad("%s/%s.png" % [hier, f]) if i > 0 else null
			return img if img != null else _laad("%s/%s.png" % [map, f])
		vel = pak.call("dingen")
		var uitlijst: Array = weg.get(JAREN[i], {}).get(j.id, [])
		j.dingen = alle.filter(func(d): return not d.id in uitlijst)
		var voor: Image = pak.call("voor")
		dag.blit_rect(_plek(pak.call("achter"), voor, true), Rect2i(0, 0, b, h), Vector2i(i * (b + 6), 0))
		var av: Image = pak.call("avond")
		if av != null:
			heeft = true
			nacht.blit_rect(_plek(av, voor, true, true), Rect2i(0, 0, b, h), Vector2i(i * (b + 6), 0))
	dag.save_png(uit.get_basename() + "-klein.png")
	if heeft:
		nacht.resize(nacht.get_width() * 2, h * 2, Image.INTERPOLATE_NEAREST)
		nacht.save_png(uit.get_basename() + "-avond.png")
	dag.resize(dag.get_width() * 4, h * 4, Image.INTERPOLATE_NEAREST)
	dag.save_png(uit)
