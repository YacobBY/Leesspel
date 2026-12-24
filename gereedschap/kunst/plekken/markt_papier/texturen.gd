# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## "eigen/kei": ronde kinderkopjes, grijsgroen, met zand en een sprietje in de voegen. "eigen/loop": dezelfde keien, maar glad en licht gelopen: de weg over het plein. "eigen/stoep": lange stenen langs de huizen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["kei", "loop", "stoep"]
const KEI := [Color("#BCC8CC"), Color("#B2C1C6"), Color("#C6CFCC"), Color("#B9C3CE"), Color("#C3C6D0"), Color("#AEC0BE")]
const LOOP := [Color("#DCD3C2"), Color("#D3CBBE"), Color("#E2D8C4"), Color("#D8CEC0"), Color("#CFC9C0"), Color("#DDD2BC")]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "stoep":
		if posmod(p.x, 9) == 8 or posmod(p.y, 9) == 8: return Palet.STEEN[3]
		return Palet.STEEN[1].lerp(Palet.PLEISTER[1], 0.5 if Ruis.punt(floori(p.x / 9.0), floori(p.y / 9.0), zaad) > 0.5 else 0.2)
	var best := 99.0
	var twee := 99.0
	var wie := Vector2i.ZERO
	var hart := Vector2.ZERO
	var cel := Vector2i(floori(p.x / 7.0), floori(p.y / 7.0))
	for i in range(-1, 2):
		for j in range(-1, 2):
			var c := cel + Vector2i(i, j)
			var m := (Vector2(c) + Vector2(0.5, 0.5) + Vector2(Ruis.punt(c.x, c.y, zaad) - 0.5, Ruis.punt(c.x, c.y, zaad + 9) - 0.5) * 0.75) * 7.0
			var d := m.distance_to(Vector2(p) + Vector2(0.5, 0.5))
			if d < best:
				twee = best
				best = d
				wie = c
				hart = m
			elif d < twee: twee = d
	var rij: Array = KEI if soort == "kei" else LOOP
	var k: Color = rij[Ruis.heel(wie.x, wie.y, zaad + 3) % 6]
	if twee - best < 1.1: 
		var v := Ruis.punt(p.x, p.y, zaad + 5)
		if v > 0.90 and soort == "kei": return Palet.GRAS[3]
		return Palet.STEEN[4].lerp(Palet.ROTS[2], 0.5).lerp(k, 0.38 if soort == "kei" else 0.5)
	var licht := (Vector2(p) - hart).dot(Vector2(0.7, -0.7))
	if licht > 1.7: k = k.lerp(Palet.STEEN[0], 0.55)
	elif licht < -2.0: k = k.lerp(Palet.STEEN[4], 0.20)
	return k
