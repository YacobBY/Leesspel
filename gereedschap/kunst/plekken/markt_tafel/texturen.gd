# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Texturen van de markt na de storm. "eigen/keien": ronde keien in warm zand, met banen zand eroverheen gewaaid. "eigen/stoep": lichte tegels.
## "eigen/blad": een laag blad (in de rijen van de herfst, dus ze kleurt later mee). "eigen/plas": water met lucht erin, "eigen/nat": natte keien.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const SOORTEN := ["keien", "stoep", "blad", "plas", "nat"]
const CEL := 7                       ## zo groot is een kei

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"stoep":
			if posmod(p.x, 8) == 7 or posmod(p.y, 8) == 7: return Palet.ROTS[2]
			return Palet.ROTS[1].lerp(Palet.ZAND[1], 0.5 if Ruis.punt(floori(p.x / 8.0), floori(p.y / 8.0), zaad) > 0.5 else 0.3)
		"blad": return _blad(p, zaad)
		"plas": return _plas(p, px, zaad)
		"nat": return _keien(p, zaad).lerp(Palet.ROTS[4], 0.32)
	return _keien(p, zaad)

static func _keien(p: Vector2i, zaad: int) -> Color:
	var zand: Color = Palet.ZAND[2].lerp(Palet.ZAND[1], 0.35)
	var baan := Ruis.wolk((p.x - p.y) * 0.36, (p.x + p.y) * 1.25, 26.0, zaad + 3)       # banen langs de wind
	var beste := 99.0
	var tweede := 99.0
	var wie := Vector2i.ZERO
	var c := Vector2i(floori(p.x / float(CEL)), floori(p.y / float(CEL)))
	for i in range(-1, 2):
		for j in range(-1, 2):
			var q := c + Vector2i(i, j)
			var m := Vector2(q.x + 0.5 + (Ruis.punt(q.x, q.y, zaad) - 0.5) * 0.62, q.y + 0.5 + (Ruis.punt(q.x, q.y, zaad + 1) - 0.5) * 0.62) * CEL
			var d := m.distance_to(Vector2(p))
			if d < beste:
				tweede = beste
				beste = d
				wie = q
			elif d < tweede: tweede = d
	var rand := tweede - beste
	if baan > 0.62 or Ruis.punt(wie.x, wie.y, zaad + 6) < 0.07:                           # hier ligt alles onder het zand
		return zand.lerp(Palet.ZAND[3], 0.35) if Ruis.vlek((p.x - p.y) * 1.0, (p.x + p.y) * 0.25, 5.0, zaad + 9) > 0.66 else zand
	if rand < 1.5: return zand.lerp(Palet.ZAND[4], 0.42)
	var t := Ruis.punt(wie.x, wie.y, zaad + 5)
	var k: Color = Palet.ZAND[1].lerp(Palet.ROTS[1], 0.55)
	if t > 0.80: k = k.lerp(Palet.ZAND[0], 0.55)
	elif t < 0.22: k = k.lerp(Palet.BAKSTEEN[0], 0.32)
	elif t < 0.40: k = k.lerp(Palet.ROTS[2], 0.38)
	return k.lerp(Palet.ZAND[3], 0.30) if rand < 2.6 else k

static func _blad(p: Vector2i, zaad: int) -> Color:
	var q := Vector2i(floori((p.x + p.y % 3) / 3.0), floori(p.y / 2.0))
	var t := Ruis.punt(q.x, q.y, zaad)
	var rij: Array = Jaar.GOUD if t < 0.45 else (Jaar.ORANJE if t < 0.84 else Jaar.ROOD)
	return rij[1 + Ruis.heel(p.x, p.y >> 1, zaad + 2) % 3 + (1 if posmod(p.x + p.y * 2, 7) == 0 else 0)]

## De plas spiegelt de lucht: onderin de donkere bank, bovenin (ver weg) het warme licht.
static func _plas(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var t := (p.x + p.y - 182) / 22.0 + (Ruis.vlek(px.x * 0.4, px.y * 1.6, 9.0, zaad) - 0.5) * 0.16
	if posmod(px.y, 6) == 0 and Ruis.punt(px.x / 8, px.y, zaad) > 0.70: return Palet.WATER[0]
	if t < 0.24: return Color("#F6DDC4")
	if t < 0.46: return Color("#D9D3E2")
	return Color("#B4C3E2") if t < 0.74 else Color("#9BADD6")
