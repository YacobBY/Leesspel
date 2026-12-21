# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen, te gebruiken als "eigen/<soort>". Mag weg als je er geen nodig hebt.
## p  = de voxel (op de grond x en z, op een muur plek en hoogte; voor verte(): x en px boven de voet)
## px = de pixel (voor fijne details; voor verte(): x en de totale hoogte)
## Zelfde p, px en zaad moet altijd dezelfde kleur geven. Doorzichtig (alfa 0) mag bij verte().
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["voorbeeld"]
const STEMPELS := {"stipje": ["p"]}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	return Palet.ZAND[1 if Ruis.wolk(p.x, p.y, 12.0, zaad) > 0.5 else 2]
