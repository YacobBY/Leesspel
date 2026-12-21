# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stempels := preload("res://texturen/stempels.gd")
const GEBRUIK := "grond"
const WAT := "bosgrond van mos; blad = met gevallen blad, naald = bruine naaldenvloer onder dennen, klaver = mos met klaver en paddenstoeltjes"
const SOORTEN := ["", "blad", "naald", "klaver"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var v := Ruis.wolk(p.x, p.y, 12.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.22
	if soort == "naald":
		var c := Stempels.strooi(px, Vector2i(8, 6), 0.45, ["naald_l", "naald_r", "naald_plat", "naald_donker"], zaad + 3)
		if c.a > 0.0: return c.lerp(Palet.AARDE[1], 0.4)
		c = Stempels.strooi(px, Vector2i(37, 23), 0.45, ["dennenappel", "twijgje", "eikel", "spriet"], zaad + 4)
		if c.a > 0.0: return c
		if v < 0.30: return Palet.AARDE[2].lerp(Palet.MOS[3], 0.55)
		return (Palet.AARDE[2] if v < 0.62 else Palet.AARDE[1]).lerp(Palet.MOS[3], 0.18)
	if soort == "blad":
		var c := Stempels.strooi(px, Vector2i(9, 6), 0.14 + 0.6 * smoothstep(0.35, 0.8, Ruis.wolk(p.x, p.y, 20.0, zaad + 8)), ["blad_oranje", "blad_geel", "blad_oranje", "blad_geel", "takje"], zaad + 5)
		if c.a > 0.0: return c
	if soort == "klaver":
		var c := Stempels.strooi(px, Vector2i(8, 6), 0.12 + 0.6 * smoothstep(0.45, 0.75, Ruis.wolk(p.x, p.y, 16.0, zaad + 8)), ["klaver", "hartjesblad", "klaver"], zaad + 5)
		if c.a > 0.0: return c
		c = Stempels.strooi(px, Vector2i(41, 25), 0.45, ["paddo", "paddo_bruin", "madelief_klein"], zaad + 6)
		if c.a > 0.0: return c
	# mos groeit in kussentjes: een licht kruintje met een donker randje eronder
	var k := Ruis.heel(px.x >> 1, px.y >> 1, zaad + 3) % 23
	var i := 2 if v > 0.62 else (3 if v > 0.32 else 4)
	if k == 0: i += -1 if px.y & 1 == 0 else 1
	return Palet.MOS[clampi(i, 1, 5)].lerp(Palet.GRAS[4], 0.35)
