# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De ronde vloer van de vuurtoren: planken die van het midden uit waaieren, met een windroos erin gelegd.
## Het midden van de kamer is voxel (60, 60).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer"]
const MIDDEN := 60.0
const ROOS := 25.0

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	# fijner dan een voxel: reken terug vanaf de pixel, dan worden de naden dun en de roos scherp
	var x := (px.y + px.x / 2.0) / 2.0 - MIDDEN
	var z := (px.y - px.x / 2.0) / 2.0 - MIDDEN
	var r := Vector2(x, z).length()
	if r < ROOS + 3.0: return _roos(x, z, r, zaad)
	var n := 46
	var a := fposmod(atan2(z, x) / TAU * n, n)
	var nr := int(a)
	var af := minf(a - nr, nr + 1 - a) * TAU / n * r          # zoveel voxels van de naad
	var kop := 34.0 + 20.0 * Ruis.punt(nr, 1, zaad)           # elke plank bestaat uit twee stukken
	if af < 0.36 or absf(r - kop) < 0.4: return Palet.HOUT[2].lerp(Palet.HOUT[3], 0.25)
	var k: Color = Palet.HOUT[0].lerp(Palet.HOUT[1], 0.20 + 0.75 * Ruis.punt(nr, int(r > kop), zaad))
	if Ruis.punt(int(a * 3.0), int(r / 5.0), zaad + 5) < 0.12: k = k.lerp(Palet.HOUT[2], 0.32)
	return k

## Een windroos van acht punten, net iets lichter en donkerder dan de vloer: mooi, maar een dier valt er niet tegen weg.
static func _roos(x: float, z: float, r: float, zaad: int) -> Color:
	if r > ROOS + 2.0 or (r > ROOS - 0.6 and r < ROOS + 0.2): return Palet.HOUT[3].lerp(Palet.HOUT[2], 0.5)
	if r >= ROOS: return Palet.ROOD[0].lerp(Palet.HOUT[1], 0.45)
	var grond: Color = Palet.HOUT[0].lerp(Palet.PLEISTER[1], 0.45)
	if Ruis.punt(int(x + 90) / 5, int(z + 90), zaad + 9) < 0.10: grond = grond.lerp(Palet.HOUT[1], 0.35)
	var h := atan2(x + z, x - z)                             # 0 = naar rechts op het scherm
	for ster: Array in [[0.0, ROOS - 1.5, 6.0, Palet.PLEISTER[0], Palet.HOUT[2]], [PI / 4, 15.0, 7.0, Palet.HOUT[1], Palet.HOUT[3].lerp(Palet.HOUT[2], 0.55)]]:
		var d := fposmod(h - ster[0] + PI / 4, PI / 2) - PI / 4
		var rand: float = ster[1] * ster[2] * sin(PI / 4) / (ster[1] * sin(absf(d)) + ster[2] * sin(PI / 4 - absf(d)))
		if r < rand: return ster[3] if d < 0.0 else ster[4]
	return grond
