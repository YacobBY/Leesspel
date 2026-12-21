# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de molen binnen: witgekalkte voet, donkere planken erboven, een vloer waar meel op ligt.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const SOORTEN := ["kalk", "wand", "vloer"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"kalk": return _kalk(p, zaad)
		"wand": return _wand(p, px, zaad)
	return _vloer(p, px, zaad)

## Witte kalk; hier en daar is een stukje afgebladderd en zie je de steentjes.
static func _kalk(p: Vector2i, zaad: int) -> Color:
	var s := Ruis.wolk(p.x, p.y * 1.3, 17.0, zaad + 4)
	if s < 0.27:
		var rij := floori(p.y / 3.0)
		var x := p.x + (3 if rij & 1 else 0)
		if posmod(p.y, 3) == 0 or posmod(x, 7) == 0: return Palet.PLEISTER[2]
		return Palet.BAKSTEEN[0].lerp(Palet.PLEISTER[1], 0.25 + 0.4 * Ruis.punt(floori(x / 7.0), rij, zaad))
	if s < 0.29: return Palet.PLEISTER[3].lerp(Palet.WITHOUT[2], 0.4)
	var v := Ruis.wolk(p.x + 70, p.y, 24.0, zaad)
	return Palet.WITHOUT[1] if v > 0.52 else Palet.WITHOUT[1].lerp(Palet.WITHOUT[2], 0.42)

## Brede liggende planken, oud en donker geworden. Rustig: alleen de naden en wat nerf.
static func _wand(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var nr := floori(px.y / 13.0)
	var y := posmod(px.y, 13)
	var schuif := p.x + Ruis.heel(nr, 0, zaad) % 46
	var t := Ruis.punt(nr, floori(schuif / 46.0), zaad)
	var licht: Color = Palet.HOUT[4].lerp(Palet.GROT[1], 0.38)
	var donker: Color = Palet.HOUT[5].lerp(Palet.GROT[2], 0.38)
	var c := licht.lerp(donker, 0.15 + 0.42 * t)
	if y == 0: return donker.lerp(Palet.GROT[4], 0.35)
	if y == 12: return c.lerp(Palet.HOUT[2], 0.28)
	if posmod(schuif, 46) == 0: return donker.lerp(Palet.GROT[4], 0.2)
	if Ruis.punt(y + nr * 13, p.x >> 3, zaad + 5) < 0.09: return c.lerp(donker, 0.5)
	return c

## Lichte brede planken met een waas van meel.
static func _vloer(p: Vector2i, _px: Vector2i, zaad: int) -> Color:
	var nr := floori(p.x / 9.0)
	var langs := p.y + Ruis.heel(nr, 0, zaad) % 60
	var t := Ruis.punt(nr, floori(langs / 52.0), zaad)
	var meel := smoothstep(0.42, 0.78, Ruis.wolk(p.x, p.y, 34.0, zaad + 9)) * 0.55
	if posmod(p.x, 9) == 0 or posmod(langs, 52) == 0: return Palet.HOUT[3].lerp(Palet.PLEISTER[2], 0.15 + meel * 0.8)
	var c: Color = Palet.HOUT[1].lerp(Palet.HOUT[2], 0.12 + t * 0.62)
	if posmod(langs, 52) in [2, 50] and posmod(p.x, 9) in [2, 7]: return Palet.HOUT[3]
	if Ruis.punt(p.x, langs >> 3, zaad + 5) < 0.10: c = c.lerp(Palet.HOUT[3], 0.35)
	return c.lerp(Palet.PLEISTER[0], meel)
