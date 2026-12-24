# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vloer van de gang: grote, gladde, ronde stenen als kussens, met een uitgesleten pad van het bed naar de spleet. px telt vanaf voxel (0, 0, 0).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer", "pad", "grind"]
const VLOER := [Color("#CFCBEF"), Color("#B9B5E3"), Color("#A5A1D6"), Color("#918DC7"), Color("#7E7AB4"), Color("#6A66A0"), Color("#575389"), Color("#464274")]

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "pad": return _pad(px, zaad)
	if soort == "grind": return _grind(px, zaad)
	return _vloer(px, zaad)

## Licht in het midden en bij de spleet, dieper naar de hoeken.
static func licht(px: Vector2i) -> float:
	var d := Vector2(px.x - 12, (px.y - 150) * 1.25).length()
	return 2.2 + maxf(0.0, d - 70.0) / 42.0 - 0.7 * clampf(1.0 - Vector2(px.x - 34, (px.y - 74) * 1.6).length() / 75.0, 0.0, 1.0)

static func _vloer(px: Vector2i, zaad: int) -> Color:
	var wx := px.x + (Ruis.vlek(px.x, px.y * 2.0, 15.0, zaad + 8) - 0.5) * 9.0
	var wy := px.y * 2.0 + (Ruis.vlek(px.x, px.y * 2.0, 15.0, zaad + 9) - 0.5) * 9.0
	var kx := floori(wx / 46.0)
	var ky := floori(wy / 40.0)
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i + 0.18 + 0.64 * (h & 255) / 255.0) * 46.0, wy - (ky + j + 0.18 + 0.64 * (h >> 9 & 255) / 255.0) * 40.0)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h >> 12
				q = d
			elif l < tweede: tweede = l
	var t := licht(px) + (wie % 3) * 0.28 + (0.18 if (px.x + px.y) % 2 else 0.0)
	var rand := tweede - beste
	var kant := (q.x - q.y) / maxf(6.0, q.length())
	if rand < 2.4: t += 1.35
	elif rand < 7.0: t += -0.65 if kant > 0.55 else (0.55 if kant < -0.4 else 0.0)
	elif Ruis.heel(px.x >> 1, px.y, zaad + 3) % 170 == 0: t += 0.8
	return VLOER[clampi(int(t), 0, 7)]

static func _pad(px: Vector2i, zaad: int) -> Color:
	var t := licht(px) - 0.55 + (Ruis.vlek(px.x, px.y * 2.0, 17.0, zaad + 14) - 0.5) * 0.9 + (0.2 if (px.x + px.y) % 2 else 0.0)
	return VLOER[clampi(int(t), 0, 7)].lerp(_vloer(px, 7), 0.45)

## Kiezels tussen en naast de rails.
static func _grind(px: Vector2i, zaad: int) -> Color:
	var h := Ruis.heel(px.x >> 2, (px.y + ((px.x >> 2) & 1)) >> 1, zaad + 21) % 7
	var t: float = licht(px) + 1.0 + [0.9, 0.0, -0.7, 0.4, 0.9, -0.2, 0.0][h]
	return VLOER[clampi(int(t), 0, 7)].lerp(Palet.HOUT[5], 0.10)
