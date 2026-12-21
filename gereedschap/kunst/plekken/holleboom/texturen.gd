# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vloer van de holle boom: een doorgezaagde stam met brede, rustige jaarringen om het midden van de kamer.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["ringen"]
const STEMPELS := {
	"noot": ["..AAA.", ".AaAaA", ".AAAAA", "eyyYE.", "eyYYE.", ".eYE..", "..E..."],
	"noot_om": [".EE...", "EYYEA.", "EyYYAA", "EeyYaA", ".EeyAA", "...AA."],
	"loof_o": ["..oo", ".oOo", "oOo.", "E..."],
	"loof_y": ["yy..", "yYy.", ".yY.", "...E"],
}
## Het hart van de ringen ligt niet precies in het midden; dat is het bij een echte boom ook niet.
const HART := Vector2(63, 58)

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, _soort: String) -> Color:
	var q := Vector2(p) - HART
	var hoek := q.angle()
	var d := q.length() * (1.0 + 0.05 * sin(hoek * 3.0 + 0.6) + 0.025 * sin(hoek * 7.0)) + (Ruis.vlek(p.x, p.y, 13.0, zaad) - 0.5) * 2.2
	# twee scheuren van buiten naar binnen
	for i in 2:
		var a: float = [2.55, -0.35][i]
		if d > 30.0 and absf(angle_difference(hoek, a + sin(d * 0.23) * 0.04)) * d < 0.5: return Palet.HOUT[3]
	var nr := floori(d / 6.0)
	var r := fposmod(d, 6.0)
	if r < 1.1: return Palet.HOUT[2].lerp(Palet.HOUT[1], 0.35)
	return Palet.HOUT[0].lerp(Palet.HOUT[1], 0.35 + 0.35 * Ruis.punt(nr, 3, zaad))
