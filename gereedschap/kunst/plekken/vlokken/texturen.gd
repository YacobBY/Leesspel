# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de hut van Dot: brede honingkleurige planken op de vloer. Het dak en de gevel tekent plek.gd zelf, want die staan scheef.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer"]
const V := [Color("#F3D3A0"), Color("#EAC48D"), Color("#DFB47C"), Color("#CB9A66"), Color("#B07F54")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var rij := floori(p.y / 7.0)
	var kop := posmod(p.x + Ruis.heel(rij, 2, zaad) % 40, 40)
	if posmod(p.y, 7) == 0: return V[4] if Ruis.punt(p.x >> 2, rij, zaad) < 0.7 else V[3]
	if kop == 0: return V[3]
	var plank := Ruis.punt(rij * 7 + floori((p.x + Ruis.heel(rij, 2, zaad) % 40) / 40.0), 5, zaad)
	if posmod(p.y, 7) == 1: return V[0]
	var nerf := Ruis.vlek(p.x * 0.35, p.y * 2.2 + rij * 11, 3.0, zaad + 3)
	if kop == 2 and posmod(p.y, 7) in [2, 5] and px.x % 4 < 2: return V[3]
	if nerf > 0.74 and px.y % 2 == 0: return V[2]
	return V[1] if plank < 0.55 else (V[0].lerp(V[1], 0.5) if plank < 0.8 else V[1].lerp(V[2], 0.6))
