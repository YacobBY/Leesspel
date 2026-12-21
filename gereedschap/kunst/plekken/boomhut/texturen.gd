# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de boomhut: het dek van het platform, rustiger dan "planken/hut" omdat er dieren op staan te praten.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["dek"]
const BREED := [7, 8, 6, 8, 7, 9]              ## breedte van de planken; samen 45

## Welke plank ligt er op diepte z? [nummer, plek in de plank, breedte]
static func plank(z: int) -> Array:
	var nr := floori(z / 45.0) * 6
	var rest := posmod(z, 45)
	for br: int in BREED:
		if rest < br: return [nr, rest, br]
		rest -= br
		nr += 1
	return [nr, 0, 9]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, _soort: String) -> Color:
	var q := plank(p.y)
	var schuif := p.x + Ruis.heel(q[0], 0, zaad) % 60
	var stuk := floori(schuif / 58.0)
	var c: Color = Palet.HOUT[1].lerp(Palet.HOUT[2], 0.15 + 0.55 * Ruis.punt(q[0], stuk, zaad))
	if q[1] == 0: return Palet.HOUT[4].lerp(Palet.HOUT[3], 0.25)
	if posmod(schuif, 58) == 0: return Palet.HOUT[3]
	if q[1] == 1: return c.lerp(Palet.HOUT[0], 0.45)
	if posmod(schuif, 58) in [3, 55] and q[1] in [2, q[2] - 2]: return Palet.HOUT[4]
	# af en toe een kwast
	var kx := floori(schuif / 29.0)
	if Ruis.punt(q[0], kx, zaad + 3) < 0.13:
		var d := Vector2((schuif - kx * 29 - 14) * 0.7, q[1] - q[2] * 0.5).length()
		if d < 0.9: return Palet.HOUT[4]
		if d < 1.8: return Palet.HOUT[3].lerp(c, 0.35)
	if Ruis.punt(int(q[1]) + int(q[0]) * 11, (p.x + int(q[1]) * 5) >> 3, zaad + 5) < 0.09: return c.lerp(Palet.HOUT[3], 0.4)
	return c
