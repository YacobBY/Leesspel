# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de open plek, voor verte(): het bos met een lichte opening in het midden, als een poort van blad.
## p.y = hoogte boven de voet, px.y = de hele hoogte. Buiten de poort is het gewoon het bos van dichtbij.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Bos := preload("res://texturen/bos.gd")
const SOORTEN := ["poort", "poort_ver"]
const LEEG := Color(0, 0, 0, 0)
const MIDDEN := 138.0

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var ver := soort == "poort_ver"
	var half := 40.0 if ver else 62.0
	var top := px.y * (0.72 if ver else 0.80)
	var u := (p.x - MIDDEN) / half
	var hoogte := top * sqrt(maxf(0.0, 1.0 - u * u * 0.96))
	# een rand van plukjes blad, geen gladde boog
	var rand := 3.5 * absf(sin(p.x * 0.33 + zaad)) + 3.0 * absf(sin(p.y * 0.29)) + (Ruis.wolk(p.x, p.y, 13.0, zaad) - 0.5) * 16.0
	var kam := px.y * 0.05 + 2.5 * absf(sin(p.x * 0.42)) + Ruis.vlek(p.x, 3.0, 19.0, zaad) * 5.0
	if absf(u) < 1.0 and p.y < hoogte - rand and p.y > kam: return LEEG
	var c := Bos.kleur(p, px, zaad, "dichtbij")
	# boven in beeld loopt het blad door, zodat er geen strook lucht boven de poort blijft
	if c.a < 0.5: c = Bos.kleur(Vector2i(p.x, int(px.y * 0.74) + posmod(p.y, 9)), px, zaad, "dichtbij")
	return c.lerp(Palet.NAALD[4], 0.30) if not ver else c
