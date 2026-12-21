# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stempels := preload("res://texturen/stempels.gd")
const GEBRUIK := "grond"
const WAT := "aarde (ook de kant van een afgrond); pad = aangestampt zandpad, bospad = bruin pad met naalden en takjes, akker = omgeploegde voren (langs z), kiem = akker met jonge plantjes, modder = met plasjes"
const SOORTEN := ["", "pad", "bospad", "akker", "kiem", "modder"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var v := Ruis.wolk(p.x, p.y, 9.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.2
	var h := Ruis.heel(px.x, px.y, zaad + 2) % 90
	match soort:
		"pad":
			if h == 0: return Palet.STEEN[2]
			if h == 1: return Palet.AARDE[2]
			return Palet.ZAND[3] if v < 0.34 else (Palet.ZAND[2] if v < 0.72 else Palet.ZAND[1])
		"bospad":
			var c := Stempels.strooi(px, Vector2i(9, 7), 0.42, ["naald_l", "naald_r", "naald_plat", "naald_donker"], zaad + 5)
			if c.a > 0.0: return c.lerp(Palet.AARDE[1], 0.35)
			c = Stempels.strooi(px, Vector2i(27, 17), 0.40, ["blad_oranje", "takje", "blad_geel", "steentje", "eikel"], zaad + 6)
			if c.a > 0.0: return c
			return Palet.AARDE[2].lerp(Palet.MOS[4], 0.22) if v < 0.32 else (Palet.AARDE[1].lerp(Palet.MOS[3], 0.16) if v < 0.66 else Palet.AARDE[1].lerp(Palet.ZAND[2], 0.35))
		"akker", "kiem":
			if soort == "kiem":
				var c := Stempels.op_rooster(px, Vector2i(6, 5), Vector2i(2, 3), 0.92, ["plantje", "plantje", "kiem", "sla"], zaad)
				if c.a > 0.0: return c
			var r := posmod(p.x, 6)
			return Palet.AARDE[1 if r == 2 else (2 if r in [1, 3] else (3 if r in [0, 4] else 4))] if v > 0.3 else Palet.AARDE[2 if r in [1, 2, 3] else 4]
		"modder":
			# lage plekken staan vol water; de bovenrand van een plas vangt licht
			var n := Ruis.wolk(px.x, px.y * 2.2, 34.0, zaad + 4)
			if n > 0.655:
				if Ruis.wolk(px.x, (px.y - 1) * 2.2, 34.0, zaad + 4) <= 0.655: return Palet.AARDE[4]
				return Palet.WATER[1].lerp(Palet.AARDE[1], 0.2) if n > 0.70 and Ruis.heel(floori((px.x + Ruis.heel(px.y, 1, 3) % 9) / 9.0), px.y, zaad) % 5 == 0 and px.y % 3 == 0 else Palet.WATER[3].lerp(Palet.AARDE[2], 0.45)
			if n > 0.625: return Palet.AARDE[4].lerp(Palet.MOERAS[4], 0.25)
			if h == 0: return Palet.AARDE[1]
			return Palet.AARDE[2 if v > 0.66 else (3 if v > 0.34 else 4)].lerp(Palet.MOERAS[3], 0.18)
	if h < 2: return Palet.STEEN[2 + h]
	return Palet.AARDE[1 if v > 0.72 else (2 if v > 0.3 else 3)]
