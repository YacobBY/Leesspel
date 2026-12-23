# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De ronde vloer van de toren en het uitzicht. De bergen en de wolkenzee zijn die van het oude kasteel: het is dezelfde berg.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Ruine := preload("res://plekken/ruine/texturen.gd")
const SOORTEN := ["vloer", "sneeuwberg", "sterrenberg", "wolkenzee"]
const MIDDEN := 60.0

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"sneeuwberg": return Ruine._berg(p + Vector2i(-28, 0), px.y, zaad, Ruine.SNEEUWBERG, true)
		"sterrenberg": return Ruine._sterrenberg(p + Vector2i(-76, 0), px.y, zaad)
		"wolkenzee": return Ruine._wolkenzee(p, px.y, zaad)
	return _vloer(px, zaad)

## Oude planken in het midden, een kring van tegels langs de muur. Fijner dan een voxel: gerekend vanaf de pixel.
static func _vloer(px: Vector2i, zaad: int) -> Color:
	var x := (px.y + px.x / 2.0) / 2.0 - MIDDEN
	var z := (px.y - px.x / 2.0) / 2.0 - MIDDEN
	var r := Vector2(x, z).length()
	if r > 45.5:
		var n := 30
		var a := fposmod(atan2(z, x) / TAU * n + 0.3, n)
		var nr := int(a)
		var rand := 45.5 + 0.8 * Ruis.punt(nr, 2, zaad)
		var af := minf(a - nr, nr + 1 - a) * TAU / n * r
		if r < rand + 0.5: return Palet.HOUT[4].lerp(Palet.STEEN[3], 0.35)
		if af < 0.38: return Palet.MOS[2].lerp(Palet.ROTS[2], 0.55) if Ruis.vlek(x, z, 7.0, zaad) > 0.55 else Palet.ROTS[2].lerp(Palet.STEEN[2], 0.4)
		var t := Ruis.punt(nr, 4, zaad)
		var k: Color = Palet.ROTS[0].lerp(Palet.STEEN[1], 0.2 + 0.6 * t)
		if t > 0.75: k = Palet.ROTS[1].lerp(Palet.STEEN[1], 0.5)
		if r < rand + 1.4: k = k.lerp(Color.WHITE, 0.25)
		return k.lerp(Palet.ROTS[2], 0.3) if Ruis.punt(px.x >> 1, px.y, zaad + 6) < 0.03 else k
	# de planken liggen langs x, vijf voxels breed, elk uit een paar stukken
	var i := floori((z + 60.0) / 5.0)
	var w := fposmod(z + 60.0, 5.0)
	var lang := 21.0
	var v := x + 90.0 + 13.0 * Ruis.punt(i, 3, zaad)
	var j := floori(v / lang)
	var u := fposmod(v, lang)
	var t := Ruis.punt(i, j, zaad)
	if w < 0.42 or u < 0.42: return Palet.HOUT[2].lerp(Palet.ROTS[2], 0.45).lerp(Palet.HOUT[3], 0.25)
	var k: Color = Palet.HOUT[0].lerp(Palet.ROTS[0], 0.40).lerp(Palet.HOUT[1].lerp(Palet.ROTS[1], 0.45), 0.15 + 0.75 * t)
	if w > 4.4: return k.lerp(Color.WHITE, 0.22)
	if Ruis.punt(floori(v / 5.0), floori((z + 60.0) * 2.0), zaad + 5) < 0.13: return k.lerp(Palet.HOUT[2], 0.28)
	return k
