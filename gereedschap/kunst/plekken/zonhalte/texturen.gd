# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de halte van de zon: sneeuw in het eerste licht, het platgelopen pad, natte aarde en het verse gras in de kring.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["sneeuw", "pad", "nat", "kring"]

## Sneeuw van licht naar schaduw: in de zon warm, in de schaduw roze en lila. Nergens donkerblauw.
const S := [Color("#FFFCF0"), Color("#FFF5EA"), Color("#FAEAEA"), Color("#EEE0EE"), Color("#DDD3EC"), Color("#C6C0E2")]
const G := [Color("#DDEB9E"), Color("#C8DF8C"), Color("#B1D07F"), Color("#99BE74"), Color("#80A86B")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"pad": return _pad(p, px, zaad)
		"nat": return Palet.AARDE[1 if Ruis.vlek(px.x, px.y * 2.0, 7.0, zaad) > 0.45 else 2].lerp(Color("#E8C9A4"), 0.35)
		"kring": return _kring(p, px, zaad)
	return _sneeuw(px, zaad)

static func _sneeuw(px: Vector2i, zaad: int) -> Color:
	# lange duinen van de wind; naar het licht toe (rechts achter) warmer
	var v := Ruis.wolk(px.x + px.y * 0.7, px.y * 2.4 - px.x * 0.25, 54.0, zaad) + ((px.x + px.y) % 2) * 0.028
	v += clampf((px.x - px.y * 0.9 + 60.0) / 900.0, -0.12, 0.14)
	var i := 0 if v > 0.62 else (1 if v > 0.45 else (2 if v > 0.30 else 3))
	if Ruis.heel(px.x, px.y, zaad + 3) % 460 == 0: return Color.WHITE if i > 0 else S[3]
	return S[i]

static func _pad(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(px.x, px.y * 2.0, 20.0, zaad) + ((px.x + px.y) % 2) * 0.03
	var i := 3 if v > 0.62 else (4 if v > 0.24 else 5)
	if Ruis.punt(p.x >> 1, p.y >> 1, zaad + 1) > 0.96: i += 1 if i < 5 else -1
	return S[i].lerp(Color("#CDB9DC"), 0.35)

static func _kring(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(px.x, px.y * 1.9, 24.0, zaad) + ((px.x + px.y) % 2) * 0.03
	var i := 0 if v > 0.66 else (1 if v > 0.42 else 2)
	var h := Ruis.heel(px.x, px.y >> 1, zaad + 5) % 23
	if h == 0 and i < 4: i += 1
	elif h == 1 and i > 0: i -= 1
	return G[i]
