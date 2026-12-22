# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het spoor van het station zonder wissel, en de tegels van het perron zoals ze zijn.
const Station := preload("res://plekken/station/texturen.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Steentjes := preload("res://texturen/steen.gd")
const SOORTEN := ["spoor", "perron"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "perron": return Station.kleur(p, px, zaad, soort)
	var over := (px.y + px.x / 2.0) / 2.0 - Station.X
	var z := (px.y - px.x / 2.0) / 2.0
	var b := fposmod(z, 9.0)
	if absf(absf(over) - 5.6) < 0.62: return Palet.STEEN[0]
	if absf(absf(over) - 5.6) < 1.25: return Palet.STEEN[5]
	if absf(over) < 9.6 and b < 4.6:
		if b > 3.8 or absf(over) > 9.0: return Palet.HOUT[5]
		return Palet.HOUT[3].lerp(Palet.HOUT[4], 0.35 * Ruis.punt(floori(z / 9.0), 0, 5)) if Ruis.punt(int(over) >> 1, int(z), 5) > 0.14 else Palet.HOUT[4]
	return Steentjes.kiezel(px, 7, [Palet.ROTS[1], Palet.ROTS[1], Palet.STEEN[2].lerp(Palet.ROTS[1], 0.4), Palet.ROTS[1].lerp(Palet.ROTS[2], 0.4)], Palet.ROTS[2])
