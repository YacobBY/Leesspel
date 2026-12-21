# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen patronen van het station: het spoor met de wissel, en de tegels van het perron.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Steentjes := preload("res://texturen/steen.gd")
const SOORTEN := ["spoor", "perron"]

const X := 40.0                 ## het midden van het spoor (langs z)
const VAN := 62.0               ## hier begint de wissel, onder de trein
const TOT := 118.0
const UIT := 34.0               ## zoveel voxels komt het zijspoor naar voren

## Het midden van het zijspoor bij z, en hoe schuin het daar loopt.
static func zij(z: float) -> Vector2:
	var t := clampf((z - VAN) / (TOT - VAN), 0.0, 1.0)
	return Vector2(X + UIT * t * t * (3.0 - 2.0 * t), UIT * 6.0 * t * (1.0 - t) / (TOT - VAN))

static func kleur(p: Vector2i, px: Vector2i, _zaad: int, soort: String) -> Color:
	return _perron(p) if soort == "perron" else _spoor(px)

## Op de pixel precies, anders worden de bochten hoekig.
static func _spoor(px: Vector2i) -> Color:
	var x := (px.y + px.x / 2.0) / 2.0
	var z := (px.y - px.x / 2.0) / 2.0
	var over := x - X
	var q := zij(z)
	var schuin := sqrt(1.0 + q.y * q.y)
	var over2 := (x - q.x) / schuin
	var langs2 := z * schuin + over2 * q.y
	for o: float in [over, over2]:
		if absf(absf(o) - 5.6) < 0.62: return Palet.STEEN[0]
	for o: float in [over, over2]:
		if absf(absf(o) - 5.6) < 1.25: return Palet.STEEN[5]
	for i in 2:
		var o: float = [over, over2][i]
		if absf(o) > 9.6: continue
		var l: float = [z, langs2][i]
		var b := fposmod(l, 9.0)
		if b < 4.6:
			if b > 3.8 or absf(o) > 9.0: return Palet.HOUT[5]
			return Palet.HOUT[3].lerp(Palet.HOUT[4], 0.35 * Ruis.punt(floori(l / 9.0), i, 5)) if Ruis.punt(int(o) >> 1, int(z), 5) > 0.14 else Palet.HOUT[4]
	return Steentjes.kiezel(px, 7, [Palet.ROTS[1], Palet.ROTS[1], Palet.STEEN[2].lerp(Palet.ROTS[1], 0.4), Palet.ROTS[1].lerp(Palet.ROTS[2], 0.4)], Palet.ROTS[2])

## Grote tegels; rust voor de dieren. Kleur per tegel een tikje anders.
static func _perron(p: Vector2i) -> Color:
	var x := posmod(p.x, 14)
	var z := posmod(p.y + (7 if posmod(floori(p.x / 14.0), 2) else 0), 14)
	if x == 0 or z == 0: return Palet.ROTS[1].lerp(Palet.ROTS[2], 0.30)
	var n := Ruis.punt(floori(p.x / 14.0), floori((p.y + (7 if posmod(floori(p.x / 14.0), 2) else 0)) / 14.0), 6)
	var c: Color = Palet.ROTS[0].lerp(Palet.ROTS[1], 0.22 + 0.34 * float(int(n * 3.0)) / 2.0)
	if Ruis.punt(p.x, p.y, 8) < 0.025: c = c.lerp(Palet.ROTS[2], 0.4)
	return c
