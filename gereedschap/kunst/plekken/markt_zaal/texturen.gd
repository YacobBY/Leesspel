# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de slaapzaal. "eigen/keien": grote blauwe leien, schoongeveegd, met sneeuw in de voegen. "eigen/stoep": een geveegde rand langs de huizen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["keien", "stoep"]
const LEI := [Color("#A6B2D3"), Color("#A0ACCF"), Color("#ABB5D5"), Color("#A3ADCF")]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "stoep": return Palet.SNEEUW[2] if Ruis.wolk(p.x, p.y, 9.0, zaad) > 0.5 else Palet.SNEEUW[3]
	var rij := floori(p.y / 9.0)
	var x := p.x + Ruis.heel(rij, 3, zaad) % 11
	var breed := 13
	var steen := floori(float(x) / breed)
	var half := Ruis.punt(steen, rij, zaad + 4) > 0.62                         # sommige stenen zijn doormidden
	var dx := posmod(x, breed)
	var dy := posmod(p.y, 9)
	var c: Color = LEI[Ruis.heel(steen, rij * 3 + int(half and dx > 6), zaad + 1) % 4]
	if dx == 0 or dy == 0 or (half and dx == 6):
		return Palet.SNEEUW[2] if Ruis.wolk(p.x, p.y, 7.0, zaad + 2) > 0.5 else Palet.LILA[3].lerp(c, 0.35)
	if Ruis.wolk(p.x, p.y, 15.0, zaad + 7) > 0.74: return Palet.SNEEUW[2] if Ruis.punt(p.x >> 1, p.y >> 1, zaad) > 0.35 else c      # stuifsneeuw
	if dy == 8 or dx == breed - 1: return c.lerp(Palet.LILA[3], 0.22)
	if dy == 1: return c.lerp(Palet.SNEEUW[1], 0.30)
	return c
