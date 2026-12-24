# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond van het perron zonder tijd: grijze tegels, twee stukken spoor, en het rijpe koren erachter.
##   "eigen/perron"  grote tegels in twee grijzen      "eigen/rand"   de lichte strook met ribbels langs het spoor
##   "eigen/spoor"   langs x, uit de tunnel; rechts splitst het     "eigen/zijspoor"  langs z, naar jouw wagon
##   "eigen/koren"   de aren van boven                 "eigen/halmen"  het koren van opzij        "eigen/stoppel"  gemaaid
##   "eigen/grind"   het pad naar de tunnel
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Steentjes := preload("res://texturen/steen.gd")
const SOORTEN := ["perron", "rand", "spoor", "zijspoor", "koren", "halmen", "stoppel", "grind"]

const Z := 2.0                   ## het midden van het spoor uit de tunnel (langs x)
const X := 137.0                 ## het midden van het zijspoor (langs z)
const VAN := 52.0                ## hier begint de wissel
const T0 := Color("#DAD7DE")
const T1 := Color("#CECBD6")
const VOEG := Color("#B4B0C1")
const KOREN := [Color("#FBE7A6"), Color("#F5D27C"), Color("#E9BA60"), Color("#D49C4F"), Color("#B97F48")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"rand": return _rand(p)
		"spoor": return _spoor(px, false)
		"zijspoor": return _spoor(px, true)
		"grind": return Steentjes.kiezel(px, 4, [Palet.ZAND[1], Palet.ZAND[2], Palet.ZAND[2].lerp(Palet.ZAND[3], 0.5), Palet.ZAND[1]], Palet.ZAND[3])
		"koren": return _koren(px, zaad)
		"halmen": return _halmen(px, zaad)
		"stoppel": return _stoppel(p, px, zaad)
	return _perron(p)

## Tegels van 13 bij 13, om en om licht en donker: rustig, en toch duidelijk een vloer.
static func _perron(p: Vector2i) -> Color:
	const M := 13
	var x := posmod(p.x + 4, M)
	var z := posmod(p.y + 3, M)
	if x == 0 or z == 0: return VOEG.lerp(T1, 0.25)
	var i := floori((p.x + 4) / float(M))
	var j := floori((p.y + 3) / float(M))
	var c: Color = T0 if posmod(i + j, 2) == 0 else T1
	c = c.lerp(Color("#E8E4E4"), 0.45 * Ruis.punt(i, j, 6))
	if Ruis.punt(p.x, p.y, 8) < 0.02: c = c.lerp(VOEG, 0.5)
	return c

static func _rand(p: Vector2i) -> Color:
	if posmod(p.x, 13) == 0: return Palet.WITHOUT[3]
	return Palet.WITHOUT[0] if posmod(p.y, 2) == 0 else Palet.WITHOUT[1]

## Op de pixel precies, anders worden de rails hoekig. Het zijspoor buigt bij VAN naar voren.
static func _spoor(px: Vector2i, zij: bool) -> Color:
	var x := (px.y + px.x / 2.0) / 2.0
	var z := (px.y - px.x / 2.0) / 2.0
	var banen: Array = [[x - X, z]] if zij else [[z - Z, x]]
	if not zij and x > VAN:
		var t := x - VAN
		banen.append([z - (Z + t * t * 0.0105), x + t * t * 0.002])
	for b: Array in banen:
		if absf(absf(b[0]) - 5.6) < 0.62: return Palet.STEEN[0]
	for b: Array in banen:
		if absf(absf(b[0]) - 5.6) < 1.25: return Palet.STEEN[5]
	for b: Array in banen:
		if absf(b[0]) > 9.4: continue
		var a := fposmod(b[1], 9.0)
		if a < 4.6:
			if a > 3.8 or absf(b[0]) > 8.8: return Palet.HOUT[5]
			return Palet.HOUT[3].lerp(Palet.HOUT[4], 0.35 * Ruis.punt(floori(b[1] / 9.0), 0, 5)) if Ruis.punt(int(b[0]) >> 1, int(b[1]), 5) > 0.14 else Palet.HOUT[4]
	return Steentjes.kiezel(px, 7, [Palet.STEEN[1], Palet.STEEN[2], Palet.STEEN[2].lerp(Palet.STEEN[3], 0.4), Palet.STEEN[1].lerp(Palet.ROTS[1], 0.4)], Palet.STEEN[3])

static func _koren(px: Vector2i, zaad: int) -> Color:
	var w := Ruis.wolk(px.x, px.y * 2.0, 26.0, zaad)
	var r := posmod(px.y + int(Ruis.vlek(px.x, px.y / 4, 7.0, zaad) * 3.0), 5)
	var n := Ruis.punt(px.x >> 1, px.y >> 1, zaad)
	return KOREN[clampi(int(1.0 + (0.5 - w) * 2.2 + (1.0 if r == 0 else 0.0) - (1.0 if n > 0.72 else 0.0)), 0, 3)]

static func _halmen(px: Vector2i, zaad: int) -> Color:
	var n := Ruis.punt(px.x, 3, zaad)
	if px.x % 3 == 0: return KOREN[3] if n > 0.4 else KOREN[4]
	return KOREN[1 if n > 0.6 else 2]

static func _stoppel(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	if posmod(p.x, 4) == 0 and Ruis.punt(p.x, p.y, zaad) > 0.25: return KOREN[2 if Ruis.punt(px.x, px.y, 4) > 0.4 else 3]
	return Color("#F3DFA4") if Ruis.wolk(p.x, p.y, 14.0, zaad) > 0.5 else Color("#EBD292")
