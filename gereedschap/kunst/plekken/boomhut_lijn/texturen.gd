# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de boomhut als centrale: het dek (de planken liggen dwars op die van de zomer) en de geverfde vloer van het huisje dat wegwoei.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["dek", "hutvloer"]
const BREED := [9, 7, 10, 8, 7, 9]              ## breedte van de planken; samen 50

## Welke plank ligt er op diepte a? [nummer, plek in de plank, breedte]
static func plank(a: int) -> Array:
	var nr := floori(a / 50.0) * 6
	var rest := posmod(a, 50)
	for br: int in BREED:
		if rest < br: return [nr, rest, br]
		rest -= br
		nr += 1
	return [nr, 0, 9]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "hutvloer": return _hut(p, zaad)
	var q := plank(p.x)
	var schuif := p.y + Ruis.heel(q[0], 0, zaad) % 54
	var stuk := floori(schuif / 52.0)
	var c: Color = Palet.HOUT[2].lerp(Palet.AARDE[1], 0.25 + 0.4 * Ruis.punt(q[0], stuk, zaad)).lerp(Palet.HOUT[1], 0.42 * Ruis.punt(q[0], stuk, zaad + 9))
	if q[1] == 0: return Palet.HOUT[4]
	if posmod(schuif, 52) == 0: return Palet.HOUT[3]
	if q[1] == q[2] - 1: return c.lerp(Palet.HOUT[0], 0.35)
	if posmod(schuif, 52) in [3, 49] and q[1] in [2, q[2] - 3]: return Palet.HOUT[4]
	if Ruis.punt(int(q[1]) + int(q[0]) * 11, (p.y + int(q[1]) * 5) >> 3, zaad + 5) < 0.08: return c.lerp(Palet.HOUT[3], 0.4)
	return c

## Geverfde ruiten, room en mint, met sleet; en een rand.
static func _hut(p: Vector2i, zaad: int) -> Color:
	var a := posmod(p.x + 60, 9)
	var b := posmod(p.y + 60, 9)
	var om := (floori((p.x + 60) / 9.0) + floori((p.y + 60) / 9.0)) % 2
	var c: Color = Palet.PLEISTER[1] if om == 0 else Palet.MINT[1].lerp(Palet.MINT[2], 0.45)
	if a == 0 or b == 0: return c.lerp(Palet.HOUT[4], 0.30)
	var s := Ruis.vlek(p.x, p.y, 7.0, zaad + 2)
	if s > 0.74: return Palet.HOUT[1].lerp(c, 0.25)
	if Ruis.punt(p.x, p.y >> 1, zaad) < 0.05: return c.lerp(Palet.HOUT[3], 0.35)
	return c
