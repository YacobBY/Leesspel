# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen patroon van de kermis: het plein. Lichter en rustiger dan het pad, zodat ook een bruine hond er goed op afsteekt.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	if Ruis.heel(px.x, px.y, zaad + 2) % 260 == 0: return Palet.ZAND[3]
	var v := Ruis.wolk(p.x, p.y, 13.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.12
	return Palet.ZAND[1].lerp(Palet.ZAND[2], 0.45) if v < 0.36 else (Palet.ZAND[1] if v < 0.70 else Palet.ZAND[1].lerp(Palet.ZAND[0], 0.55))
