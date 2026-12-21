# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "muur"
const WAT := "bakstenen muur; oven = donker en beroet, oud = met afgebladderd stucwerk, wit = witgekalkt"
const SOORTEN := ["", "oven", "oud", "wit"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "oud":
		var s := Ruis.wolk(p.x, p.y, 21.0, zaad + 4) + (Ruis.punt(p.x, p.y, zaad) - 0.5) * 0.03
		if s > 0.56: return Palet.PLEISTER[1] if s > 0.6 or Ruis.vlek(p.x, p.y, 5.0, zaad) > 0.5 else Palet.PLEISTER[2]
		if s > 0.545: return Palet.PLEISTER[3]
	var rij := floori(p.y / 4.0)
	var x := p.x + (4 if rij & 1 else 0)
	var voeg := posmod(p.y, 4) == 0 or posmod(x, 8) == 0
	var t := Ruis.punt(floori(x / 8.0), rij, zaad)
	if soort == "wit": return Palet.WITHOUT[2].lerp(Palet.WITHOUT[1], 0.35) if voeg else (Palet.WITHOUT[0] if t > 0.35 else Palet.WITHOUT[0].lerp(Palet.WITHOUT[1], 0.6))
	if voeg: return Palet.PLEISTER[2] if soort != "oven" else Palet.BAKSTEEN[4]
	var i := 0 if t > 0.8 else (1 if t > 0.25 else 2)
	return Palet.BAKSTEEN[i + (1 if soort == "oven" else 0)]
