# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het pak sneeuw dat binnen ligt: opgewaaide wallen langs de muren, bulten bij de meubels en pootafdrukken. Hoort bij de drie platen hiernaast.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const S: Array = Palet.SNEEUW

const Art := preload("res://kern/art.gd")
static func tabel() -> Dictionary: return {"wal": func(p): return zacht(wal(p)), "bult": func(p): return zacht(bult(p))}

## Sneeuw heeft geen donkere omlijning maar een blauw randje, alleen aan de onderkant: zo hoort een bult bij het pak op de vloer.
static func zacht(v: Array) -> Art.Plaat:
	var a := Art.bak(v, false)
	var b := a.img.get_width()
	var h := a.img.get_height()
	var img := Image.create_empty(b + 2, h + 1, false, Image.FORMAT_RGBA8)
	a.img.convert(Image.FORMAT_RGBA8)
	img.blit_rect(a.img, Rect2i(0, 0, b, h), Vector2i(1, 0))
	for x in range(0, b + 2):
		for y in range(h, 0, -1):
			if img.get_pixel(x, y).a < 0.5 and img.get_pixel(x, y - 1).a > 0.5 and img.get_pixel(x, y - 1) != S[5]: img.set_pixel(x, y, S[4])
	return Art.Plaat.new(img, a.dx - 1, a.dy)

## Sneeuw die tegen een muur is opgewaaid. langs "x" of "z", lang, hoog (tegen de muur), diep, zaad. Het voetpunt is de hoek bij de muur.
static func wal(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 30)
	var diep: float = p.get("diep", 7.0)
	var zaad: int = p.get("zaad", 1)
	for a in lang:
		var eind := minf(1.0, minf(a, lang - 1 - a) / 7.0)
		var top: float = p.get("hoog", 7.0) * (0.45 + 0.8 * Ruis.vlek(a, 0, 11.0, zaad)) * sin(eind * PI / 2.0)
		var d := diep * (0.55 + 0.7 * Ruis.vlek(a, 9, 9.0, zaad)) * sqrt(maxf(0.05, eind))
		for b in ceili(d):
			var h := roundi(top * pow(1.0 - b / d, 1.4) + 0.6)
			for y in range(maxi(0, h - 3), h):
				var q := {"x": a, "y": y, "z": b} if p.get("langs", "x") == "x" else {"x": b, "y": y, "z": a}
				q["k"] = S[0 if y == h - 1 else 1]
				v.append(q)
	return v

## Een zachte bult: rx, rz, hoog, zaad.
static func bult(p := {}) -> Array:
	var v: Array = []
	var rx: float = p.get("rx", 8.0)
	var rz: float = p.get("rz", 6.0)
	for x in range(-ceili(rx), ceili(rx) + 1):
		for z in range(-ceili(rz), ceili(rz) + 1):
			var d := Vector2(x / rx, z / rz).length() + (Ruis.vlek(x, z, 5.0, p.get("zaad", 1)) - 0.5) * 0.3
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * float(p.get("hoog", 5))))
			for y in range(maxi(0, h - 3), h): v.append({"x": x, "y": y, "z": z, "k": S[0 if y == h - 1 else 1]})
	return v

## Pootafdrukken langs punten [x, z] (voxels): om en om links en rechts, in de sneeuw gedrukt.
static func pootjes(p, punten: Array, groot := true) -> void:
	p.na_grond(func() -> void:
		var stap := 6.0 if groot else 4.0
		var kant := 1
		for i in punten.size() - 1:
			var a := Vector2(punten[i][0], punten[i][1])
			var b := Vector2(punten[i + 1][0], punten[i + 1][1])
			var r := (b - a).normalized()
			for k in int(a.distance_to(b) / stap):
				kant = -kant
				var m: Vector2 = a + r * (k + 0.5) * stap + Vector2(-r.y, r.x) * kant * (1.9 if groot else 1.2)
				var q: Vector2i = p.pixel(m.x, m.y)
				var licht: Color = S[0]
				for l: Array in ([[-1, 0, 4], [0, 0, 5], [1, 0, 4], [-1, 1, 4], [0, 1, 4], [1, 1, 4], [2, 1, 4], [-2, 1, 4], [-3, -1, 4], [-1, -2, 5], [1, -2, 5], [3, -1, 4], [0, 2, 0], [-1, 2, 0], [1, 2, 0]] if groot
					else [[0, 0, 4], [1, 0, 5], [0, 1, 4], [1, 1, 4], [-1, -1, 4], [1, -2, 4], [2, -1, 4]]): p.punt(q.x + l[0], q.y + l[1], licht if l[2] == 0 else S[l[2]]))
