# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De das van Wolle, voor wat er op een plek bij komt (zolder.gd).
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

## Een gebreide das langs punten [x, y] in px: banen rood, geel en blauw, een lichte steek, en franje aan het eind (`franje`: false = hij loopt daar uit beeld).
static func das(p := {}) -> Art.Plaat:
	var l: Array = p.punten
	var r := Rect2i(l[0][0], l[0][1], 1, 1)
	for q in l: r = r.expand(Vector2i(q[0], q[1]))
	r = r.grow(12)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var rijen := [Palet.ROOD, Palet.GEEL, Palet.BLAUW]
	var baan: PackedVector2Array = []
	for i in l.size() - 1:
		var a := Vector2(l[i][0], l[i][1])
		var b := Vector2(l[i + 1][0], l[i + 1][1])
		var v0 := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var v1 := Vector2(l[mini(l.size() - 1, i + 2)][0], l[mini(l.size() - 1, i + 2)][1])
		var n := ceili(a.distance_to(b) * 2.0)
		for t in n: baan.append(a.cubic_interpolate(b, v0, v1, float(t) / n) - Vector2(r.position))
	const HALF := 5
	var langs := 0.0
	for i in baan.size():
		if i > 0: langs += baan[i].distance_to(baan[i - 1])
		var d := (baan[mini(i + 3, baan.size() - 1)] - baan[maxi(0, i - 3)]).normalized()
		var dwars := Vector2(-d.y, d.x)
		if absf(dwars.y) < 0.55: dwars = Vector2(dwars.x, 0.55 * signf(dwars.y if dwars.y != 0.0 else 1.0))
		var rij: Array = rijen[int(langs / 9.0) % 3]
		for s in range(-HALF * 2, HALF * 2 + 1):
			var q := (baan[i] + dwars * s / 2.0).round()
			if q.x < 1 or q.y < 1 or q.x >= r.size.x - 1 or q.y >= r.size.y - 1: continue
			var rand := absi(s) >= HALF * 2 - 1
			var k: Color = rij[mini(4, 3 if rand else 2)]
			if not rand and (int(q.x) + int(q.y) * 2) % 4 == 0: k = rij[1]
			img.set_pixelv(Vector2i(q), k)
	var eind := baan[baan.size() - 1]
	var e2 := (eind - baan[baan.size() - 6]).normalized()
	if p.get("franje", true): for s in range(-HALF, HALF + 1, 2): for t in 5: img.set_pixelv(Vector2i((eind + Vector2(-e2.y, e2.x) * s + e2 * (t + 1)).round()).clamp(Vector2i.ZERO, r.size - Vector2i.ONE), Palet.WITHOUT[1])
	return Art.Plaat.new(img, r.position.x, r.position.y)
