# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van het moeras: het water dat eigenlijk groene thee is, en treurwilgen die in de nevel verdwijnen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["thee", "wilgen", "plaggen"]
const LEEG := Color(0, 0, 0, 0)

## Groene thee: helderder dan gewoon moeraswater. Van licht naar donker.
const THEE := [Color("#EAF3CB"), Color("#CFE5B6"), Color("#B1D3A6"), Color("#96C09B"), Color("#7CAB90"), Color("#669684"), Color("#54807A")]
const WILG := [Color("#BFD79C"), Color("#A3C58F"), Color("#8AB388"), Color("#729F82"), Color("#5D8A7B")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"thee": return _thee(px, zaad)
		"plaggen": return _plaggen(p, zaad)
	return _wilgen(p, px.y, zaad)

## Lange, platte vlekken met hier en daar een glansje. Rij 0 is de einder: daar ligt de lichte nevel op het water.
static func _thee(px: Vector2i, zaad: int) -> Color:
	var sx := px.x + Ruis.vlek(px.x, px.y * 3.0, 21.0, zaad + 6) * 26.0 + px.y * 0.5
	var v := Ruis.vlek(sx, px.y * 3.2, 52.0, zaad) * 0.65 + Ruis.vlek(sx, px.y * 4.0, 19.0, zaad + 5) * 0.35
	var diep := clampf((px.y - 14) / 130.0, 0.0, 1.0)
	var t := 0.7 + diep * 2.9 + (0.5 - v) * 2.6
	# de grens tussen twee tinten is een rafel van streepjes, geen stippels
	t += (Ruis.punt(floori((px.x + Ruis.heel(0, px.y, zaad) % 30) / 6.0), px.y, zaad + 9) - 0.5) * 0.7
	var glans := Ruis.heel(floori((px.x + Ruis.heel(1, px.y, zaad) % 40) / 8.0), px.y, zaad + 8) % 100
	if glans < 6 and px.y % 3 == 0 and posmod(px.x + Ruis.heel(1, px.y, zaad) % 40, 8) < 3 + glans % 4: t -= 1.3
	return THEE[clampi(int(t), 0, 5)]

## Een rij treurwilgen: kruin, een gordijn van slierten, een stam, en riet langs de voet.
static func _wilgen(p: Vector2i, hoog: int, zaad: int) -> Color:
	var stap := hoog * 0.80
	var voet := hoog * 0.07 + Ruis.vlek(p.x, 0.0, 17.0, zaad + 3) * hoog * 0.07 + (2.0 if Ruis.heel(p.x >> 1, 1, zaad) % 4 == 0 else 0.0)
	if p.y < voet: return WILG[3 if p.y > voet - 2.0 else 4]
	var c0 := floori(p.x / stap)
	for i: int in [c0, c0 + 1, c0 - 1]:
		var h := Ruis.heel(i, 5, zaad)
		if h % 5 == 0: continue
		var mx := (i + 0.5) * stap + (h >> 4) % 9 - 4
		var top := hoog * (0.70 + 0.29 * ((h >> 8) % 10) / 10.0)
		var rx := stap * (0.42 + 0.02 * ((h >> 12) % 8))
		var ry := rx * 0.62
		var dx := (p.x - mx) / rx
		if absf(dx) > 1.0: continue
		var kruin := top - ry + ry * sqrt(1.0 - dx * dx) + (Ruis.punt(p.x >> 1, 2, zaad) - 0.5) * 3.0
		if p.y > kruin: continue
		var sl := Ruis.punt(p.x >> 1, i, zaad + 4)
		var laag := hoog * (0.40 - 0.20 * absf(dx)) + sl * hoog * 0.17 - (hoog * 0.05 if sl < 0.3 else 0.0)
		if p.y < laag:
			if absf(p.x - mx - sin(p.y * 0.12) * 1.5) < hoog * 0.022 + 0.8: return WILG[4]
			continue
		var t := 1.7 - dx * 0.9 + (kruin - p.y) / hoog * 2.2 + (sl - 0.5) * 1.7 + (Ruis.punt(p.x >> 1, p.y >> 2, zaad) - 0.5) * 0.9
		if kruin - p.y < 2.0: t -= 0.9
		return WILG[clampi(int(t), 0, 4)]
	return LEEG

## De drassige grond: mos met natte, donkere plekken. Rustig, want hier staan de dieren.
static func _plaggen(p: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(p.x, p.y, 17.0, zaad + 31)
	var f := Ruis.punt(p.x >> 1, p.y >> 1, zaad + 32)
	var t := 1.5 + (v - 0.5) * 3.4 + (f - 0.5) * 0.8
	return [Color("#C8E19C"), Color("#B4D68D"), Color("#A0C982"), Color("#8BB779")][clampi(int(t), 0, 3)]
