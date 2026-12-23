# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Texturen van de zolder als glijbaan: een natte plankenvloer (alleen na het rijm te zien), liggende planken op de gevel.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer", "gevel", "kant"]
const NAT := [Color("#C9AC93"), Color("#B6967F"), Color("#A0826F"), Color("#876C61"), Color("#6D5752"), Color("#584747")]
const WAND := [Color("#9A7D74"), Color("#86695F"), Color("#735955"), Color("#5E494B"), Color("#4B3B42")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"gevel": return _gevel(p, zaad)
		"kant": return NAT[5]
	return _vloer(p, zaad)

## Smalle planken dwars op de gevel, donker van het water.
static func _vloer(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.y / 7.0)
	var rest := posmod(p.y, 7)
	var langs := p.x + Ruis.heel(nr, 0, zaad) % 60
	var stuk := floori(langs / 46.0)
	if rest == 0: return NAT[4]
	if posmod(langs, 46) == 0: return NAT[4]
	if posmod(langs, 46) == 3 and rest in [2, 5]: return NAT[3]
	var c: Color = NAT[1].lerp(NAT[2], Ruis.punt(nr, stuk, zaad))
	if rest == 1: c = c.lerp(NAT[0], 0.45)
	var nerf := Ruis.punt(rest + nr * 11, langs >> 3, zaad + 5)
	if nerf < 0.10: c = c.lerp(NAT[3], 0.45)
	return c

## Liggende planken, over elkaar heen gezet; donker en rustig, want de sneeuw doet het werk.
static func _gevel(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.y / 8.0)
	var rest := posmod(p.y, 8)
	var langs := p.x + Ruis.heel(nr, 0, zaad) % 50
	var stuk := floori(langs / 40.0)
	var c: Color = WAND[1].lerp(WAND[2], 0.2 + 0.7 * Ruis.punt(nr, stuk, zaad))
	if rest == 0: return WAND[3]
	if rest == 7: return c.lerp(WAND[0], 0.55)
	if posmod(langs, 40) == 0: return WAND[3]
	if posmod(langs, 40) == 2 and rest == 4: return WAND[4]
	var nerf := Ruis.punt(rest + nr * 13, langs >> 4, zaad + 5)
	if nerf < 0.14: return c.lerp(WAND[3], 0.35)
	return c
