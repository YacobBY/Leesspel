# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond om de molen op de dag van het feest: rijp koren tot de einder, en daarin een rond gemaaid veld.
##   "eigen/stoppel"  het gemaaide veld: banen in de rondte, zoals de zeis ging      "eigen/graan"  de grond onder het koren (je ziet haar bijna niet)
##   verte("eigen/velden")  de korenvelden in de verte                             verte("eigen/dorp")  de daken van de markt, heel klein
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["stoppel", "graan", "velden", "dorp"]
const MIDDEN := Vector2(142, 292)                  ## het midden van het veld, in pixels van het beeld
const O := Vector2i(135, 110)

## Van licht naar donker. Bewust geen kleuren van lamplicht: anders blijft het koren in de nacht branden (avond.gdshader).
const KOREN := [Color("#F9E3A2"), Color("#F1CF7B"), Color("#E3B45E"), Color("#CB9449"), Color("#A97440"), Color("#85593A")]
const BAAN := [Color("#F3E8BD"), Color("#EADCA8"), Color("#DDCB90"), Color("#CDB87C")]
const GROEN := [Color("#D5DB9C"), Color("#BFCB85")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"stoppel": return _stoppel(p)
		"velden": return _velden(p, px, zaad)
		"dorp": return _dorp(p)
	return KOREN[3 if Ruis.punt(p.x, p.y, 3) < 0.6 else 4]

## Banen in de rondte, om en om licht en iets donkerder; de stoppels liggen in de richting van de baan.
static func _stoppel(p: Vector2i) -> Color:
	var q := Vector2((p.x - p.y) * 2.0 + O.x, p.x + p.y + O.y) - MIDDEN
	q.y *= 1.75
	var r := q.length() + (Ruis.vlek(p.x, p.y, 17.0, 4) - 0.5) * 7.0
	var baan := floori(r / 15.0)
	var in_baan := r - baan * 15.0
	var a := floori(atan2(q.y, q.x) * r / 5.0)
	if in_baan < 1.6: return BAAN[2]
	if Ruis.wolk(p.x + 40, p.y, 9.0, 8) > 0.70: return GROEN[0 if Ruis.punt(p.x, p.y, 6) < 0.72 else 1]
	var n := Ruis.punt(a, floori(r / 2.0), 11)
	if n < 0.10: return BAAN[2]
	if n > 0.93: return BAAN[0]
	return BAAN[posmod(baan, 2)]

## Lappen graan in de verte, met een heg ertussen; de rijen worden naar achteren smaller.
static func _velden(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var t := float(p.y) / px.y                                   # 0 vooraan, 1 aan de einder
	var top := 1.0 - 0.10 * Ruis.vlek(p.x, 2.0, 46.0, zaad)
	if t > top: return Color(0, 0, 0, 0)
	var s := lerpf(1.0, 3.4, t)
	var u := (p.x - 150) * s + t * 90.0 + (Ruis.vlek(p.x, p.y * 3.0, 40.0, zaad) - 0.5) * 16.0
	var w := pow(t, 0.62) * 9.0 + Ruis.vlek(p.x, p.y, 60.0, zaad + 1) * 0.7
	var rij := floori(w)
	var k := floori(u / 86.0 + rij * 0.37)
	if w - rij < 0.16 and t < 0.94: return Palet.LOOF[3] if Ruis.punt(p.x >> 1, rij, 5) < 0.7 else Palet.LOOF[2]
	var soort := posmod(k * 2 + rij * 3, 5)
	var streep := posmod(floori(u / 5.0), 2)
	if soort == 3: return Palet.WEI[2 if streep else 1]
	if soort == 1: return KOREN[1 if streep else 0]
	return KOREN[2 if streep and Ruis.punt(p.x >> 1, p.y, 7) < 0.8 else 1]

## Zeven daken en een torentje, heel ver weg.
static func _dorp(p: Vector2i) -> Color:
	const HUIZEN := [[0, 7, 5, 0], [6, 9, 7, 1], [14, 7, 5, 2], [20, 10, 6, 0], [30, 8, 6, 3], [38, 7, 5, 1], [45, 9, 6, 0]]
	var x := p.x - 150
	if x >= 27 and x <= 30:                                    # het torentje
		if p.y < 13: return Palet.WITHOUT[1 if x > 28 else 2]
		if p.y < 17 and absf(x - 28.5) < (17 - p.y) * 0.6: return Palet.BLAUW[3]
	for h: Array in HUIZEN:
		var a: int = x - h[0]
		if a < 0 or a >= h[1]: continue
		var dak: Array = [Palet.DAKPAN, Palet.ROOD, Palet.BLAUW, Palet.LILA][h[3]]
		var nok: float = h[2] + 4.0 - absf(a - h[1] / 2.0 + 0.5) * 0.9
		if p.y < h[2] - 1: return Palet.WITHOUT[0 if a > h[1] / 2 else 1] if not (p.y == 2 and a % 3 == 1) else Palet.BLAUW[4]
		if p.y < nok: return dak[2 if a > h[1] / 2 else 3]
	if p.y < 3 and x > -5 and x < 58: return Palet.LOOF[3]
	return Color(0, 0, 0, 0)
