# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de markt. "eigen/plein": klinkers die in kringen om de put liggen, en daarbuiten in gewone rijen.
## "eigen/stoep": lichte tegels langs de gevels.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein", "stoep"]
const PUT := Vector2(54, 60)         ## het midden van de put, dezelfde plek als in plek.gd
const KRING := 41.0                  ## tot hier liggen de klinkers rond

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "stoep":
		var t := Ruis.punt(floori(p.x / 8.0), floori(p.y / 8.0), zaad)
		if posmod(p.x, 8) == 7 or posmod(p.y, 8) == 7: return Palet.STEEN[2]
		return Palet.STEEN[1].lerp(Palet.PLEISTER[1], 0.45 if t > 0.5 else 0.25)
	var q := Vector2(p) - PUT
	var r := q.length()
	var voeg: Color = Palet.PLEISTER[3].lerp(Palet.ROTS[2], 0.45)
	if r >= KRING and r < KRING + 4.0:                       # de rand van de kring: lichte banden
		var n := posmod(roundi(q.angle() / TAU * 44.0 * 6.0), 6)
		return Palet.STEEN[2].lerp(voeg, 0.4) if n == 0 or r < KRING + 0.8 else Palet.STEEN[1].lerp(Palet.PLEISTER[0], 0.5)
	var rij := 0
	var steen := 0
	var naad := false
	if r < KRING:
		rij = floori(r / 4.0)
		var n := maxi(6, roundi((rij * 4.0 + 2.0) * TAU / 7.0))      # zoveel stenen in deze kring
		var a := fposmod(q.angle() / TAU + 0.5 * (rij & 1) / n, 1.0) * n
		steen = int(a)
		naad = fposmod(r, 4.0) < 1.0 or (a - steen) * (r * TAU / n) < 1.0
	else:
		rij = floori(p.y / 4.0)
		var x := p.x + (4 if rij & 1 else 0)
		steen = floori(x / 8.0) + 1000
		naad = posmod(p.y, 4) == 0 or posmod(x, 8) == 0
	var c: Color = Palet.PLEISTER[1].lerp(Palet.BAKSTEEN[0], 0.38)
	var t := Ruis.punt(steen, rij, zaad)
	if t > 0.82: c = c.lerp(Palet.PLEISTER[0], 0.3)
	elif t < 0.14: c = c.lerp(Palet.BAKSTEEN[1], 0.20)
	if r < KRING and rij % 3 == 0: c = c.lerp(Palet.BAKSTEEN[1], 0.28)       # elke derde kring is wat roder
	if naad: return c.lerp(voeg, 0.55 if r < KRING else 0.42)
	# grote zachte vlekken, zodat het geen behang wordt
	return c.lerp(Palet.STEEN[2], 0.16) if Ruis.wolk(p.x, p.y, 26.0, zaad + 5) > 0.56 else c
