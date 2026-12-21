# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stempels := preload("res://texturen/stempels.gd")
const GEBRUIK := "grond"
const WAT := "verse sneeuw; pad = platgelopen, glad = blauwig ijs onder dunne sneeuw, ijs = helder ijs met barsten en schaatskrassen"
const SOORTEN := ["", "pad", "glad", "ijs"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "ijs": return _ijs(p, px, zaad)
	var v := Ruis.wolk(p.x, p.y, 20.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.1
	var i := 0 if v > 0.6 else (1 if v > 0.34 else 2)
	if soort == "pad": i += 1 + int(Ruis.punt(p.x >> 1, p.y >> 1, zaad + 1) > 0.7)
	if soort == "glad": i += 2
	if Ruis.heel(px.x, px.y, zaad + 3) % 160 == 0: i = 3 if i < 2 else 0
	return Palet.SNEEUW[mini(i, 5)]

static func _ijs(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	# een barst is de plek waar de ruis door de helft gaat
	if Ruis.vlek(px.x, px.y * 2.0, 21.0, zaad + 6) > 0.5:
		var hier := Ruis.vlek(px.x, px.y * 2.0, 58.0, zaad + 5) + 0.05 * Ruis.vlek(px.x, px.y * 2.0, 9.0, zaad + 4) > 0.52
		if hier != (Ruis.vlek(px.x, px.y * 2.0 + 2.0, 58.0, zaad + 5) + 0.05 * Ruis.vlek(px.x, px.y * 2.0 + 2.0, 9.0, zaad + 4) > 0.52) \
			or hier != (Ruis.vlek(px.x + 1.0, px.y * 2.0, 58.0, zaad + 5) + 0.05 * Ruis.vlek(px.x + 1.0, px.y * 2.0, 9.0, zaad + 4) > 0.52): return Palet.SNEEUW[0]
	var c := Stempels.strooi(px, Vector2i(23, 11), 0.35, ["kras"], zaad + 7)
	if c.a > 0.0: return Palet.SNEEUW[1]
	var v := Ruis.vlek(px.x, px.y * 2.4, 40.0, zaad)
	var i := 1 if v > 0.66 else (2 if v > 0.34 else 3)
	# een schuine glans, zoals op een ruit
	var g := posmod(px.x + px.y * 2 + int(Ruis.vlek(px.x, px.y, 60.0, zaad + 2) * 40.0), 97)
	if (g < 9 or (g > 12 and g < 15)) and v > 0.3: i -= 1
	return Palet.SNEEUW[1 + i].lerp(Palet.WATER[i], 0.45)
