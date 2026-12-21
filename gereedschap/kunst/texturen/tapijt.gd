# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond"
const WAT := "zacht kleed (geef een kleur mee); ruit en streep = met patroon"
const SOORTEN := ["", "ruit", "streep"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var k: Color = Palet.ROZE[1]
	if soort == "ruit" and (posmod(p.x, 10) < 5) != (posmod(p.y, 10) < 5): k = Palet.ROZE[0]
	if soort == "streep" and posmod(p.y, 8) < 4: k = Palet.ROZE[0]
	return k.darkened(0.045) if Ruis.punt(p.x, p.y, zaad) < 0.3 else k
