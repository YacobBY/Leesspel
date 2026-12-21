# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "muur"
const WAT := "gladde gestuukte muur, in elke kleur te maken met de optie kleur; oud = met vlekken en barsten"
const SOORTEN := ["", "oud"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var v := Ruis.wolk(p.x, p.y, 26.0, zaad)
	if soort == "oud":
		var barst := absf(Ruis.vlek(p.x, p.y, 13.0, zaad + 3) - 0.5)
		if barst < 0.012: return Palet.PLEISTER[3]
		if v < 0.32: return Palet.PLEISTER[2].lerp(Palet.PLEISTER[3], 0.4)
	return Palet.PLEISTER[1] if v > 0.45 else Palet.PLEISTER[1].lerp(Palet.PLEISTER[2], 0.12)
