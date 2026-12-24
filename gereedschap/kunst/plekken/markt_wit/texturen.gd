# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond van het witte plein. "eigen/plein": lichte keien in waaiers (een ander plein dan de kringen van vroeger). "eigen/kring": de oude keien om de voet van de put.
## "eigen/stoep": tegels langs de gevels. "eigen/graan": de grond onder het koren. verte("eigen/velden"): korenvelden tot de einder.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein", "kring", "stoep", "graan", "velden", "weg"]
const PUT := Vector2(54, 68)          ## dezelfde plek als in plek.gd
const R := 21.0                       ## de straal van een waaier
const STEEN := 5.25                   ## vier ringen in een waaier

## Van licht naar donker, zonder kleuren van lamplicht (die blijven 's avonds branden).
const KOREN := [Color("#F9E3A2"), Color("#F1CF7B"), Color("#E3B45E"), Color("#CB9449"), Color("#A97440"), Color("#85593A")]
const ZACHT := [Color("#FBF1DF"), Color("#F5E7D0"), Color("#EEDCC2"), Color("#E3CDB2"), Color("#D3B9A0")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"stoep":
			if posmod(p.x, 8) == 7 or posmod(p.y, 8) == 7: return Palet.STEEN[2]
			return Palet.STEEN[1].lerp(Palet.PLEISTER[1], 0.45 if Ruis.punt(floori(p.x / 8.0), floori(p.y / 8.0), zaad) > 0.5 else 0.25)
		"kring": return _kring(p, zaad)
		"graan": return KOREN[3 if Ruis.punt(p.x, p.y, 3) < 0.6 else 4]
		"velden": return _velden(p, px, zaad)
		"weg":
			if Ruis.punt(p.x, p.y, zaad + 3) > 0.93: return ZACHT[3]
			return ZACHT[1] if Ruis.wolk(p.x, p.y, 6.0, zaad) > 0.5 else ZACHT[2]
	return _waaier(p, zaad)

## Als schubben: elke waaier ligt half onder de rij ervoor. Boogjes van keien, met de open kant naar de kijker.
static func _waaier(p: Vector2i, zaad: int) -> Color:
	var u := (p.x - p.y) * 0.7071
	var w := (p.x + p.y) * 0.7071
	var rij := floori(w / R) + 1
	for j in range(rij, rij - 4, -1):
		var i := roundi((u - (R if posmod(j, 2) else 0.0)) / (2.0 * R))
		var m := Vector2(i * 2.0 * R + (R if posmod(j, 2) else 0.0), j * R)
		var q := Vector2(u, w) - m
		var r := q.length()
		if r > R * 1.02: continue
		var ring := floori(r / STEEN)
		var n := maxi(3, roundi((ring + 0.5) * STEEN * PI / 6.4))
		var a := fposmod(q.angle(), TAU)
		var h := (a - PI) / PI * n + 0.5 * (ring & 1)
		var steen := floori(h)
		var naad: bool = fposmod(r, STEEN) < 1.05 or (h - steen) * (r * PI / n) < 1.0
		var t := Ruis.punt(steen + i * 31, ring + j * 7, zaad)
		var c: Color = ZACHT[1]
		if t > 0.80: c = ZACHT[0]
		elif t < 0.16: c = ZACHT[2]
		elif t < 0.22: c = Palet.STEEN[1].lerp(ZACHT[2], 0.5)
		if ring == 3: c = c.lerp(Palet.BAKSTEEN[0], 0.34)
		if naad: return c.lerp(ZACHT[4], 0.78)
		return c.lerp(ZACHT[3], 0.32) if Ruis.wolk(p.x, p.y, 28.0, zaad + 5) > 0.58 else c
	return ZACHT[2]

static func _kring(p: Vector2i, zaad: int) -> Color:
	var q := Vector2(p) - PUT
	var r := q.length()
	var rij := floori(r / 3.6)
	var n := maxi(6, roundi((rij + 0.5) * 3.6 * TAU / 5.6))
	var a := fposmod(q.angle() / TAU + 0.5 * (rij & 1) / n, 1.0) * n
	var steen := int(a)
	var c: Color = [Palet.STEEN[1], Palet.ROTS[0], Palet.STEEN[1].lerp(Palet.ROTS[1], 0.5)][Ruis.heel(steen, rij, zaad) % 3]
	return c.lerp(Palet.ROTS[2], 0.55) if fposmod(r, 3.6) < 0.9 or (a - steen) * (r * TAU / n) < 0.9 else c

## Lappen graan in de verte, met een heg ertussen; de rijen worden naar achteren smaller.
static func _velden(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var t := float(p.y) / px.y
	if t > 1.0 - 0.14 * Ruis.vlek(p.x, 2.0, 46.0, zaad): return Color(0, 0, 0, 0)
	var s := lerpf(1.0, 3.0, t)
	var u := (p.x - 190) * s + t * 60.0
	var w := pow(t, 0.7) * 5.0 + Ruis.vlek(p.x, p.y, 50.0, zaad + 1) * 0.8
	var rij := floori(w)
	if w - rij < 0.17 and t < 0.9: return Palet.LOOF[3] if Ruis.punt(p.x >> 1, rij, 5) < 0.7 else Palet.LOOF[2]
	var k := posmod(floori(u / 60.0 + rij * 0.37) * 2 + rij * 3, 5)
	var streep := posmod(floori(u / 4.0), 2)
	if k == 3: return Palet.WEI[2 if streep else 1]
	return KOREN[(1 if streep else 0) if k == 1 else (2 if streep else 1)]
