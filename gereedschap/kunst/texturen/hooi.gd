# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stempels := preload("res://texturen/stempels.gd")
const GEBRUIK := "grond"
const WAT := "hooi en stro: een dikke laag; stal = houten vloer met losse halmen, stoppel = gemaaid korenveld (rijen langs z)"
const SOORTEN := ["", "stal", "stoppel"]
const HALM := ["halm_l", "halm_r", "halm_plat", "halm_licht"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var v := Ruis.wolk(p.x, p.y, 13.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.12
	if soort == "stoppel":
		var c := Stempels.op_rooster(px, Vector2i(5, 3), Vector2i(1, 1), 0.7, ["halm_kort", "halm_kort2"], zaad)
		if c.a > 0.0: return c
		if posmod(p.x, 5) == 3: return Palet.ZAND[3].lerp(Palet.GEEL[3], 0.2)
		return Palet.ZAND[2].lerp(Palet.GEEL[2], 0.25) if v > 0.4 else Palet.ZAND[3].lerp(Palet.GEEL[2], 0.25)
	if soort == "stal":
		var dik := smoothstep(0.40, 0.8, Ruis.wolk(p.x, p.y, 22.0, zaad + 9))
		for l in 2:
			var c := Stempels.strooi(px + Vector2i(l * 5, l * 3), Vector2i(8, 6), 0.10 + 0.85 * dik, HALM, zaad + 20 + l)
			if c.a > 0.0: return c.lerp(Palet.GEEL[1], 0.15)
		var nr := floori(p.y / 7.0)
		if posmod(p.y, 7) == 0: return Palet.HOUT[3]
		return Palet.HOUT[1].lerp(Palet.HOUT[2], 0.3 + 0.5 * Ruis.punt(nr, floori((p.x + nr * 13) / 38.0), zaad))
	for l in 3:
		var c := Stempels.strooi(px + Vector2i(l * 5, l * 3), Vector2i(7, 5), 0.55, [["hooi_l", "hooi_r", "halm_licht"], ["hooi_d", "hooi_e"], ["hooi_l", "hooi_e", "hooi_r"]][l], zaad + 20 + l)
		if c.a > 0.0: return c.lerp(Palet.GEEL[2], 0.30)
	return Palet.GEEL[3].lerp(Palet.ZAND[3], 0.45) if v < 0.36 else Palet.GEEL[2].lerp(Palet.ZAND[2], 0.4)
