# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond van de schouwburg en wat er in de verte ligt.
##   vlak(..., "eigen/plein")     de oude tegels van de zaal, geveegd: koel grijs, met rijp in de voegen
##   vlak(..., "eigen/toneel")    het podium: grote oude tegels, om en om licht en iets donkerder
##   verte("eigen/witteberg")     de witte berg, in het midden
##   verte("eigen/koepelberg")    rechts een heuvel met de koepel van de sterrenwacht
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Oud := preload("res://plekken/ruine/texturen.gd")
const SOORTEN := ["plein", "toneel", "witteberg", "koepelberg"]
const LEEG := Color(0, 0, 0, 0)
const STEMPELS := {"snipper_r": ["rr", ".r"], "snipper_g": ["y.", "yy"], "snipper_b": ["bb"], "snipper_m": ["m", "m"]}      ## papieren snippers op de geveegde vloer

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"witteberg": return Oud._berg(p, px.y, zaad, [[20.0, 0.50, 0.7, 0.5], [176.0, 0.66, 0.9, 0.6], [92.0, 1.0, 0.95, 0.98]], false)
		"koepelberg": return _koepelberg(p, px.y, zaad)
		"toneel": return _tegel(p, px, zaad, 13, true)
	return _tegel(p, px, zaad, 9, false)

static func _tegel(p: Vector2i, px: Vector2i, zaad: int, maat: int, podium: bool) -> Color:
	var i := floori(p.x / float(maat))
	var j := floori(p.y / float(maat))
	var u := posmod(p.x, maat)
	var w := posmod(p.y, maat)
	var t := Ruis.punt(i, j, zaad)
	if u == 0 or w == 0: return Palet.ROTS[2].lerp(Palet.STEEN[2], 0.4) if podium else Palet.ROTS[2].lerp(Palet.STEEN[2], 0.5)
	var c: Color = Palet.ROTS[0].lerp(Palet.STEEN[1], 0.3 + 0.4 * t)
	if podium and (i + j) & 1: c = Palet.ROTS[1].lerp(Palet.STEEN[2], 0.35)
	elif not podium: c = Palet.ROTS[0].lerp(Palet.ROTS[1], 0.15 + t * 0.7)
	if u == 1 or w == 1: return c.lerp(Color.WHITE, 0.22)
	if t < 0.14 and absi(u - w + int(3.0 * sin(u * 0.9 + t * 40.0))) < 1: return c.lerp(Palet.STEEN[3], 0.6)
	if Ruis.punt(px.x >> 1, px.y, zaad + 6) < 0.03: return c.lerp(Palet.ROTS[2], 0.35)
	return c

static func _koepelberg(p: Vector2i, hoog: int, zaad: int) -> Color:
	var w := Oud._wachtje(p.x - 243, p.y - int(hoog * 0.655))
	if w.a > 0.0: return w
	return Oud._berg(p, hoog, zaad, [[251.0, 0.72, 0.62, 0.55], [222.0, 0.46, 0.5, 0.6]], false)
