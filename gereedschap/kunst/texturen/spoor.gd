# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond"
const WAT := "spoorbaan van bielzen en rails in kiezels, recht langs x; dwars = langs z. Het midden van het spoor ligt op de plek die je met zaad geeft: vlak(vak(-80, 80, 260, 104), 'spoor', {'zaad': 92}). grind = alleen kiezels"
const SOORTEN := ["", "dwars", "grind"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort != "grind":
		var c := absi((p.x if soort == "dwars" else p.y) - zaad)
		var over := (p.x if soort == "dwars" else p.y) - zaad
		var langs := p.y if soort == "dwars" else p.x
		if c in [5, 6]: return Palet.STEEN[0] if over in [-6, 5] else Palet.STEEN[4]
		var biels := posmod(langs, 9)
		if c <= 10 and biels < 5:
			var nr := floori(langs / 9.0)
			if biels == 4 or over == 10: return Palet.HOUT[5]
			if c in [4, 7] and biels in [1, 3]: return Palet.STEEN[2]
			if Ruis.punt(over >> 2, langs, 5) < 0.16: return Palet.HOUT[4]
			return Palet.HOUT[3].lerp(Palet.HOUT[4], 0.2 + 0.5 * Ruis.punt(nr, 1, 5))
		if (c <= 10 and biels == 5) or c in [4, 7]: return Palet.ROTS[3]
	return _kiezel(px)

static func _kiezel(px: Vector2i) -> Color:
	return Steentjes.kiezel(px, 7, [Palet.ROTS[1], Palet.STEEN[2].lerp(Palet.ROTS[1], 0.4), Palet.ROTS[1].lerp(Palet.ROTS[2], 0.4), Palet.STEEN[2], Palet.ROTS[1]], Palet.ROTS[2].lerp(Palet.ROTS[3], 0.4))

const Steentjes := preload("res://texturen/steen.gd")
