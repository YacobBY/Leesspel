# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vloer van het hol: aangestampte leem, met de poten glad gestreken (in bogen om het midden), en een gevlochten kleed met een blauwe rand.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["leem", "kleed"]
const STEMPELS := {"kiezel_a": [".aa.", "aAAb", ".bb."], "kiezel_b": ["aab", "bbb"]}

const LEEM := [Color("#EBC896"), Color("#DEB585"), Color("#CFA277"), Color("#BC8C67"), Color("#A07358"), Color("#7F5849"), Color("#5F433F")]
const KLEED := Vector2(56, 61)
const STRO := [Color("#F6E0AE"), Color("#E8C98E"), Color("#CFA96F")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "kleed":
		var q := Vector2(p) - KLEED
		var d := q.length()
		var hoek := q.angle()
		if d > 24.6: return Palet.BLAUW[4]
		if d > 21.4: return Palet.BLAUW[2] if int(floor(hoek * 12.0)) % 2 == 0 else Palet.BLAUW[3]
		var nr := int(d / 3.0)
		var rij: Array = Palet.MOS if nr in [2, 5] else STRO
		var vlecht := int(floor(hoek * maxf(3.0, d) * 0.42 + nr * 0.5))
		var t := (0 if vlecht % 2 == 0 else 1) + (1 if fposmod(d, 3.0) < 0.8 else 0)
		return rij[t + (1 if nr in [2, 5] else 0)]
	# leem: vegen van een brede poot, in bogen om het midden van de kamer
	var q := Vector2(p) - Vector2(60, 60)
	var d := q.length() + (Ruis.vlek(p.x, p.y, 15.0, zaad) - 0.5) * 5.0
	var baan := floori(d / 5.5)
	var stuk := Ruis.vlek(q.angle() * 9.0 + 100.0, baan * 7.0, 3.0, zaad + 2)
	var t := 1.35 + (stuk - 0.5) * 1.0
	if fposmod(d, 5.5) < 0.8 and stuk > 0.42: t += 0.8
	elif Ruis.punt(p.x >> 1, p.y >> 1, zaad) > 0.95: t += 0.6
	t += 0.25 if (px.x + px.y) % 2 else 0.0
	return LEEM[clampi(int(t), 0, 4)]
