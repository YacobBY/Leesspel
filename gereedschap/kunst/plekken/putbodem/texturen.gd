# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bodem van de put onder een laagje helder water: grote gladde keien, met lijntjes licht die het water erop gooit. px telt vanaf voxel (0, 0, 0).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["bodem"]
const BODEM := [Color("#DDF6E4"), Color("#BCE9DC"), Color("#9DD8D2"), Color("#83C5C7"), Color("#6DB0B8"), Color("#5B9AA7"), Color("#4B8495"), Color("#3E6F83"), Color("#335C71")]
## Het hart van de lichtvlek, in pixels vanaf voxel (0, 0, 0).
const LICHT := Vector2(4, 224)

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	return BODEM[clampi(int(toon(px, zaad)), 0, 8)]

## Afstand tot de rand tussen twee keien, en welke kei: [rand, nummer, plek op de kei].
static func kei(px: Vector2i, zaad: int, mb := 40.0, mh := 38.0) -> Array:
	var wx := px.x + (Ruis.vlek(px.x, px.y * 2.0, 15.0, zaad + 8) - 0.5) * 9.0
	var wy := px.y * 2.0 + (Ruis.vlek(px.x, px.y * 2.0, 15.0, zaad + 9) - 0.5) * 9.0
	var kx := floori(wx / mb)
	var ky := floori(wy / mh)
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i + 0.18 + 0.64 * (h & 255) / 255.0) * mb, wy - (ky + j + 0.18 + 0.64 * (h >> 9 & 255) / 255.0) * mh)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h >> 12
				q = d
			elif l < tweede: tweede = l
	return [tweede - beste, wie, q]

static func toon(px: Vector2i, zaad: int) -> float:
	var af := Vector2(px.x - LICHT.x, (px.y - LICHT.y) * 1.55).length()
	var t := 1.75 + maxf(0.0, af - 34.0) / 34.0
	var k := kei(px, zaad)
	t += (k[1] % 3) * 0.30 + (0.22 if (px.x + px.y) % 2 else 0.0)
	var kant: float = (k[2].x - k[2].y) / maxf(6.0, k[2].length())
	if k[0] < 2.6: t += 1.0
	elif k[0] < 7.0: t += -0.45 if kant > 0.55 else (0.4 if kant < -0.4 else 0.0)
	# het netje van licht op de bodem
	var n := kei(px + Vector2i(roundi(sin(px.y * 0.21) * 3.0), 0), 31, 27.0, 30.0)
	if n[0] < 1.7 and af < 118.0 and Ruis.vlek(px.x, px.y * 2.0, 26.0, 77) > 0.36: t -= 1.15
	return t
