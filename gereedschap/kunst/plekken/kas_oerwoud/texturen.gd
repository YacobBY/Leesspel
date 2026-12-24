# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## land: het droge, vale land buiten. vloer: mos en klaver met een slingerend pad van tegels.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["land", "vloer"]
## Het pad in pixels: van de deur links voorlangs de sla naar de achterdeur, met een tak naar voren. [x, y, half zo hoog]
const PAD := [[[-10, 226, 11], [30, 226, 12], [66, 236, 14], [104, 252, 18], [138, 258, 21], [172, 248, 17], [204, 226, 14], [230, 204, 11], [250, 188, 10]],
	[[134, 262, 20], [124, 290, 20], [138, 318, 20], [150, 345, 20], [150, 380, 22]]]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "land":
		var v := Ruis.wolk(p.x, p.y, 14.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.25
		return [Color("#EBDDB4"), Color("#E0CFA2"), Color("#D3BE92"), Color("#C6AE86")][clampi(int((v - 0.2) * 6.0), 0, 3)]
	var x := (p.x - p.y) * 2 + 135
	var y := p.x + p.y + 160
	var af := _af(x, y) + (Ruis.vlek(p.x, p.y, 4.0, zaad + 3) - 0.5) * 0.34
	var tegel := _tegel(p, zaad, af)
	if tegel.a > 0.5: return tegel
	return _mos(p, zaad, af)

## Afstand tot het pad: onder 1 = erop.
static func _af(x: float, y: float) -> float:
	var uit := 99.0
	for lijn: Array in PAD:
		for i in lijn.size() - 1:
			var a := Vector2(lijn[i][0] / 2.0, lijn[i][1])
			var c := Vector2(lijn[i + 1][0] / 2.0, lijn[i + 1][1])
			var q := Vector2(x / 2.0, y)
			var n := Geometry2D.get_closest_point_to_segment(q, a, c)
			var t := a.distance_to(n) / maxf(0.01, a.distance_to(c))
			uit = minf(uit, q.distance_to(n) / lerpf(lijn[i][2], lijn[i + 1][2], t))
	return uit

## Grote tegels met ronde hoeken; aan de rand van het pad ontbreken er een paar.
static func _tegel(p: Vector2i, zaad: int, af: float) -> Color:
	var weg := Color(0, 0, 0, 0)
	var rij := floori(p.y / 9.0)
	var qx := p.x + (rij & 1) * 5
	var a := posmod(qx, 10)
	var c := posmod(p.y, 9)
	var r := Ruis.punt(floori(qx / 10.0), rij, zaad)
	if af > 1.0 or (af > 0.72 and r < 0.30): return weg
	var hoek := (a in [0, 9]) or c == 0 or ((a in [1, 8]) and (c in [1, 8]))
	if hoek: return Palet.MOS[4] if Ruis.punt(p.x, p.y, 7) < 0.6 else Palet.MOS[3]
	var t: Color = [Color("#F3E9D3"), Color("#EADCC4"), Color("#F8F0DE"), Color("#E3D6BE")][int(r * 3.99)]
	if a == 8 or c == 1: return t.lerp(Color.WHITE, 0.35)
	if a == 1 or c == 8: return t.lerp(Palet.MOS[2], 0.30)
	if Ruis.vlek(p.x, p.y, 3.0, zaad + 20) > 0.74: return t.lerp(Palet.MOS[1], 0.55)
	return t

static func _mos(p: Vector2i, zaad: int, af: float) -> Color:
	var v := Ruis.wolk(p.x, p.y, 13.0, zaad + 5) + (Ruis.punt(p.x, p.y, zaad + 2) - 0.5) * 0.22 + clampf((af - 1.0) * 0.10, 0.0, 0.18)
	if af < 1.25: v -= 0.10
	return [Palet.LOOF[2], Color("#93C47C"), Palet.LOOF[3], Color("#77AE73"), Palet.LOOF[4]][clampi(int((v - 0.24) * 8.0), 0, 4)]
