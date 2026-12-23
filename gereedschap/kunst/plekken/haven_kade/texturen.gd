# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de haven na de storm: natte planken langs de kade, de palen eronder, plassen die de lucht spiegelen, natte plekken,
## en de kaap met de vuurtoren.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["kade", "palen", "kaap", "plas", "nat"]
const STEMPELS := {
	"schelpje": [".rr.", "rRrR", ".RR."], "schelp_wit": [".ww.", "wsws", ".ss."], "wiertje": ["m..m.", ".mMm.", "..Mm.", ".M..M"], "wierstreep": ["..mm...", "mM..Mm.", "....m.M"],
	"steentje": ["ss", "SS"], "zeester_k": ["..o..", "ooOoo", ".oOo.", "o...o"], "splinter": ["hh...", "..hHh"],
}
const LEEG := Color(0, 0, 0, 0)
const DEK := [Color("#D9BFA0"), Color("#C4A78E"), Color("#AD8F7E"), Color("#97796D"), Color("#75605F")]       # nat hout: warm grijsbruin

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"palen": return _palen(px, zaad)
		"kaap": return _kaap(p.x, p.y, zaad)
		"plas": return _plas(px, zaad)
		"nat": return _kade(p, px, zaad).lerp(Color("#6F6C80"), 0.42)
	return _kade(p, px, zaad)

## Brede natte planken langs de kade (langs z): donkerder dan eerst, met glimmende vlekken waar het water nog staat.
static func _kade(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var nr := floori(p.x / 10.0)
	var rest := posmod(p.x, 10)
	var schuif := p.y + Ruis.heel(nr, 0, zaad) % 52
	var stuk := floori(schuif / 52.0)
	if rest == 0: return DEK[4]
	if posmod(schuif, 52) == 0: return DEK[4].lerp(DEK[3], 0.3)
	if rest in [3, 7] and posmod(schuif, 52) == 2: return DEK[4]
	var c: Color = DEK[1].lerp(DEK[2], 0.15 + 0.7 * Ruis.punt(nr, stuk, zaad))
	if rest == 1: c = c.lerp(DEK[0], 0.55)
	var nerf := Ruis.punt(rest + nr * 11, (p.y + rest * 7) >> 3, zaad + 5)
	if nerf < 0.08: c = c.lerp(DEK[3], 0.45)
	elif nerf > 0.95: c = c.lerp(DEK[0], 0.6)
	# natte vlekken: donkerder, met een streepje hemel erin
	var n := Ruis.wolk(px.x, px.y * 2.0, 38.0, zaad + 21)
	if n > 0.56:
		c = c.lerp(Color("#77737F"), 0.34)
		if n > 0.63 and posmod(px.y, 5) == 1 and Ruis.punt(px.x >> 3, px.y, zaad + 3) > 0.62: c = c.lerp(Color("#DCE8EE"), 0.4)
	return c

## De zijkant van de kade: een balk, en palen met wier eraan. px.y = pixels boven de grond (dus onder nul).
static func _palen(px: Vector2i, zaad: int) -> Color:
	var diep := -px.y
	if diep < 4: return Palet.HOUT[4]
	if diep == 4: return Palet.HOUT[6]
	var x := posmod(px.x, 22)
	if x < 7:
		if diep > 8 + (x * 5) % 4: return Palet.MINT[4] if (x + diep) % 3 else Palet.MINT[5]
		return Palet.HOUT[4] if x > 4 else Palet.HOUT[5]
	if diep > 9 and Ruis.punt((px.x + diep * 5) >> 3, diep, zaad) < 0.22: return Palet.ZEE[5].lerp(Palet.HOUT[6], 0.2)
	return Palet.ZEE[5].lerp(Palet.HOUT[6], 0.62 if diep < 9 else 0.45)

## Een plas: de hemel ondersteboven, met schuine banen glans.
static func _plas(px: Vector2i, zaad: int) -> Color:
	var v := Ruis.vlek(px.x + px.y * 0.6, px.y * 3.0, 26.0, zaad + 2)
	var c := Color("#BFD6E4") if v > 0.58 else (Color("#A9C6DA") if v > 0.34 else Color("#96B8D0"))
	# hier en daar een korte streep glans, nooit de hele plas over
	var s := posmod(px.x + px.y * 2, 38)
	if (s < 3 or s == 5) and Ruis.punt((px.x + px.y * 2) / 38, px.y >> 3, zaad) > 0.5: return Color("#EEF5F7")
	return c

# ------------------------------------------------------------------ ver weg

## De kaap met de vuurtoren, klein en ver.
const TOREN := 248
static func _kaap(x: int, y: int, zaad: int) -> Color:
	var t := _toren(x - TOREN, y - 7)
	if t.a > 0.0: return t
	var rand := clampf((x - 196) / 34.0, 0.0, 1.0)
	var land := rand * rand * (3.0 - 2.0 * rand) * 10.0 + (Ruis.wolk(x, 0.0, 15.0, zaad) - 0.5) * 5.0 * rand
	if y >= land: return LEEG
	if y < 2: return Palet.ZAND[2] if y == 1 or (x + y) % 5 else Palet.ZAND[4]
	if y > land - 3.0: return Palet.WEI[3 if y > land - 1.5 else 4]
	return Palet.ZAND[2 if Ruis.vlek(x + y * 1.7, y * 2.0, 9.0, zaad + 9) > 0.5 else 3]

static func _toren(x: int, y: int) -> Color:
	if y < -5 or absi(x) > 7: return LEEG
	if y < 29:
		var half := 5.4 - maxf(0.0, y) * 0.06
		if absf(x) > half: return LEEG
		var u := x / half
		if y < 4 and x in [0, 1]: return Palet.HOUT[5]
		if x == 1 and y in [14, 15]: return Palet.BLAUW[4]
		if int((y + 1) / 6.0) % 2 == 1: return Palet.ROOD[1 if u > 0.45 else (2 if u > -0.35 else 3)]
		return Palet.WITHOUT[0 if u > 0.2 else (1 if u > -0.3 else 2)]
	if y == 29: return Palet.STEEN[4] if absi(x) <= 5 else LEEG
	if y < 34:
		if absi(x) > 3: return LEEG
		return Palet.STEEN[4] if absi(x) == 3 else (Palet.LICHT if x > -1 else Palet.LICHT_D)
	if y < 38: return LEEG if absi(x) > [4, 3, 2, 0][y - 34] else Palet.ROOD[1 if x > 1 else (2 if x > -2 else 3)]
	return LEEG
