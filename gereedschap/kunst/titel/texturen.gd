# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Kleine veldjes in het dal: smalle rijen, zodat ze ver weg lijken.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["tulpen", "koren", "lavendel"]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	var r := Ruis.punt(p.x, p.y, zaad)
	var k := posmod(p.y, 3)
	match soort:
		"tulpen":
			if k == 0: return Palet.GRAS[3]
			var band: Array = [Palet.ROZE, Palet.GEEL, Palet.ROOD, Palet.LILA][posmod(floori(p.y / 6.0), 4)]
			return band[1] if r < 0.6 else band[2]
		"koren":
			if k == 0: return Palet.GEEL[3].lerp(Palet.ZAND[3], 0.4)
			return Palet.GEEL[1] if r < 0.5 else Palet.GEEL[2]
	if k == 0: return Palet.GRAS[3]
	return Palet.LILA[1] if r < 0.35 else Palet.LILA[2]
