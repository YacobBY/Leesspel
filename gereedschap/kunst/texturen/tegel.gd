# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond en muur"
const WAT := "keukentegels in twee tinten; wand = witte wandtegels met voeg, ruit = schuin blokje"
const SOORTEN := ["", "wand", "ruit"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "wand":
		if posmod(p.x, 5) == 0 or posmod(p.y, 5) == 0: return Palet.STEEN[2]
		return Palet.WITHOUT[0] if posmod(p.y, 5) == 4 else Color("#F3F1EE")
	var a := floori(p.x / 6.0) + floori(p.y / 6.0)
	if soort == "ruit": a = floori((p.x + p.y) / 7.0) + floori((p.x - p.y) / 7.0)
	var k := Color("#EFE8DC") if a & 1 else Color("#D5E6E0")
	return k.darkened(0.05) if posmod(p.x, 6) == 0 or posmod(p.y, 6) == 0 else k
