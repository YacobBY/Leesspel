# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Texturen van de grote tent: platgelopen gras met stro, het zand van de ring, en de wei buiten vol blad.
const Jaar := preload("res://kern/jaargetijde.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer", "zand", "buiten"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"zand": return _zand(p, zaad)
		"buiten": return _buiten(p, zaad)
	return _vloer(p, zaad)

static func _vloer(p: Vector2i, zaad: int) -> Color:
	var g := [Color("#B9BE8E"), Color("#ABB484"), Color("#9DA97C"), Color("#8D9B74")]
	var n := Ruis.vlek(p.x * 1.0, p.y * 1.0, 9.0, zaad)
	var c: Color = g[1] if n > 0.62 else (g[2] if n > 0.30 else g[3])
	# plukken stro, in de lengte
	if Ruis.vlek(p.x * 1.0, p.y * 1.0, 13.0, zaad + 3) > 0.58:
		var s := Ruis.punt((p.x + p.y) >> 1, (p.x - p.y) >> 2, zaad + 4)
		if s > 0.45: return Palet.ZAND[2] if s < 0.8 else Palet.ZAND[1]
	return c.lerp(g[0], 0.6) if Ruis.punt(p.x, p.y, zaad + 6) > 0.93 else c

static func _zand(p: Vector2i, zaad: int) -> Color:
	var z := Palet.ZAND
	var n := Ruis.vlek(p.x * 1.0, p.y * 1.0, 11.0, zaad + 1)
	var c: Color = z[1] if n > 0.36 else z[1].lerp(z[2], 0.55)
	var k := Ruis.punt(p.x, p.y, zaad + 2)
	if k > 0.965: return z[3]
	return z[0] if k < 0.03 else c

static func _buiten(p: Vector2i, zaad: int) -> Color:
	var g := [Color("#A9BC86"), Color("#97AE7B"), Color("#849E73")]
	var c: Color = g[clampi(int(Ruis.vlek(p.x * 1.0, p.y * 1.0, 7.0, zaad) * 3.2), 0, 2)]
	if Ruis.punt(p.x >> 1, p.y >> 1, zaad + 9) > 0.90: return [Jaar.ORANJE[1], Jaar.GOUD[1], Jaar.ROOD[2]][Ruis.heel(p.x >> 1, p.y >> 1, 3) % 3]
	return c
