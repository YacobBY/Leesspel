# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Fris lentegras op de heuvel: brede, rustige banen licht, met hier en daar een sprietje.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["gras"]
const G := [Color("#D9EFAE"), Color("#C8E6A0"), Color("#B6DB93"), Color("#A3CE88"), Color("#8DBD7E")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var v := Ruis.wolk(p.x, p.y, 24.0, zaad) * 0.75 + Ruis.wolk(p.x, p.y, 7.0, zaad + 2) * 0.25
	var i := 1 if v > 0.56 else (2 if v > 0.40 else 3)
	var h := Ruis.heel(px.x / 2, px.y / 2, zaad + 9) % 64
	if h == 0: i += 1
	elif h == 1: i -= 1
	return G[clampi(i, 0, 4)]
