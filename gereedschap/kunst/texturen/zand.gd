# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stempels := preload("res://texturen/stempels.gd")
const GEBRUIK := "grond"
const WAT := "zand met ribbels; nat = donker bij de waterlijn, schelp = met schelpjes, duin = windribbels met plukjes helm, vloed = vloedlijn met wier, takjes en schelpen"
const SOORTEN := ["", "nat", "schelp", "duin", "vloed"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "vloed":
		var c := Stempels.strooi(px, Vector2i(13, 8), 0.16 + 0.6 * smoothstep(0.45, 0.7, Ruis.wolk(p.x, p.y, 14.0, zaad + 9)), ["wier", "schelp", "wier_kort", "takje", "steentje", "wier"], zaad + 8)
		if c.a > 0.0: return c
	if soort == "duin":
		var c := Stempels.strooi(px, Vector2i(29, 15), 0.55, ["helm", "helm", "helm_kort"], zaad + 8)
		if c.a > 0.0: return c
		# lange zachte ribbels dwars op de wind
		var w := px.y + int(Ruis.vlek(px.x, px.y * 1.5, 38.0, zaad + 4) * 16.0)
		var s := Ruis.wolk(p.x, p.y, 24.0, zaad)
		if posmod(w, 6) == 0 and s > 0.35: return Palet.ZAND[2] if s < 0.7 else Palet.ZAND[1]
		if posmod(w, 6) == 1 and s > 0.35: return Palet.ZAND[0]
		return Palet.ZAND[1] if s > 0.35 else Palet.ZAND[1].lerp(Palet.ZAND[2], 0.5)
	var van := 2 if soort == "nat" else 0
	var v := Ruis.wolk(p.x, p.y, 15.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.12
	var i := van + (0 if v > 0.66 else (1 if v > 0.36 else 2))
	# ribbels van de wind
	var golf := posmod(p.x + p.y * 2 + int(Ruis.vlek(p.x, p.y, 11.0, zaad + 4) * 12.0), 13)
	if golf == 0 and v > 0.42: i += 1
	var h := Ruis.heel(px.x, px.y, zaad + 6) % 230
	if h == 0: return Palet.ZAND[4]
	if h == 1: return Palet.ZAND[0]
	if soort == "schelp":
		var c := Stempels.strooi(px, Vector2i(31, 19), 0.4, ["schelp", "schelp_wit", "steentje", "schelp_wit", "zeester"], zaad + 8)
		if c.a > 0.0: return c
	return Palet.ZAND[mini(i, 5)]
