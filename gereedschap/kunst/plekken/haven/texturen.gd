# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de haven: het dek van de kade, de palen eronder, en de kaap met de vuurtoren in de verte.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["kade", "palen", "kaap"]
const STEMPELS := {
	"schub": ["c"], "spijkers": ["E.", "..", "E."], "touwtje": [".ZZ.", "Z..Z", ".ZZZ"], "natte_poot": ["S.S", ".SS"],
}
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"palen": return _palen(p, px, zaad)
		"kaap": return _kaap(p.x, p.y, zaad)
	return _kade(p, zaad)

## Brede, rustige planken dwars op de kade: grijs van zout en zon, met weinig verschil tussen de planken.
static func _kade(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.y / 9.0)
	var rest := posmod(p.y, 9)
	var schuif := p.x + Ruis.heel(nr, 0, zaad) % 46
	var stuk := floori(schuif / 46.0)
	var licht: Color = Palet.HOUT[0].lerp(Palet.STEEN[1], 0.42)
	var midden: Color = Palet.HOUT[1].lerp(Palet.STEEN[2], 0.42)
	var donker: Color = Palet.HOUT[3].lerp(Palet.STEEN[3], 0.45)
	if rest == 0: return midden.lerp(donker, 0.62)
	if posmod(schuif, 46) == 0: return midden.lerp(donker, 0.55)
	if rest in [2, 7] and posmod(schuif, 46) == 2: return midden.lerp(donker, 0.8)
	var c := licht.lerp(midden, 0.25 + 0.55 * Ruis.punt(nr, stuk, zaad))
	if rest == 1: c = c.lerp(licht, 0.6)
	var nerf := Ruis.punt(rest + nr * 11, (p.x + rest * 7) >> 3, zaad + 5)
	if nerf < 0.07: c = c.lerp(donker, 0.28)
	elif nerf > 0.95: c = c.lerp(licht, 0.6)
	return c

## De zijkant van de kade: een balk, en daaronder palen met donker water ertussen. px.y = pixels boven de grond (dus onder nul).
static func _palen(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var diep := -px.y
	if diep < 4: return Palet.HOUT[3] if diep > 0 else Palet.HOUT[2]
	if diep == 4: return Palet.HOUT[5]
	var x := posmod(px.x, 26)
	if x < 7:
		if diep > 13: return Palet.MOS[4] if (x + diep) % 3 else Palet.MOS[5]
		return Palet.HOUT[3] if x > 4 else (Palet.HOUT[4] if x > 1 else Palet.HOUT[5])
	# in het donker eronder een paar lichtere streepjes water
	if diep > 9 and Ruis.punt((px.x + diep * 5) >> 3, diep, zaad) < 0.22: return Palet.ZEE[5].lerp(Palet.HOUT[6], 0.2)
	return Palet.ZEE[5].lerp(Palet.HOUT[6], 0.62 if diep < 9 else 0.45)

## De kaap: duinen met helm, een strandje, een huisje en de vuurtoren. x = pixel, y = pixels boven de voet.
const TOREN := 174
static func _kaap(x: int, y: int, zaad: int) -> Color:
	var t := _toren(x - TOREN, y - 13)
	if t.a > 0.0: return t
	t = _huisje(x - TOREN - 14, y - 13)
	if t.a > 0.0: return t
	var rand := clampf((x - 152) / 26.0, 0.0, 1.0)
	var land := rand * rand * (3.0 - 2.0 * rand) * 14.0 + clampf((x - 200) / 40.0, 0.0, 1.0) * 9.0
	land += (Ruis.wolk(x, 0.0, 17.0, zaad) - 0.5) * 7.0 * rand
	if y >= land: return LEEG
	if y < 2: return Palet.ZAND[1] if y == 1 or (x + y) % 5 else Palet.ZAND[3]
	var groen := y > land - 3.5 - 3.0 * Ruis.vlek(x, y * 2.0, 9.0, zaad + 4)
	if groen: return Palet.MOS[1 if y > land - 1.5 else (2 if Ruis.punt(x >> 1, y, zaad) > 0.4 else 3)]
	var licht := Ruis.vlek(x + y * 1.7, y * 2.0, 11.0, zaad + 9)
	return Palet.ZAND[1 if licht > 0.62 else (2 if licht > 0.3 else 3)]

static func _huisje(x: int, y: int) -> Color:
	if x < 0 or x > 13 or y < -4: return LEEG
	if y < 6: 
		if x in [3, 4] and y in [2, 3]: return Palet.LICHT
		if x in [8, 9, 10] and y < 4: return Palet.BLAUW[3]
		return Palet.WITHOUT[1 if x > 6 else 2]
	var d := y - 6
	if d < 6 and x >= d - 1 and x <= 14 - d: return Palet.DAKPAN[2 if x > 6 else 3] if (y + x) % 4 else Palet.DAKPAN[1]
	return LEEG

static func _toren(x: int, y: int) -> Color:
	if y < -6 or absi(x) > 10: return LEEG
	if y < 42:
		var half := 7.4 - maxf(0.0, y) * 0.062
		if absf(x) > half: return LEEG
		var rood := int((y + 1) / 8.0) % 2 == 1
		var u := x / half
		if y < 5 and absi(x - 1) < 2: return Palet.HOUT[5] if y < 4 else Palet.HOUT[4]
		if x in [1, 2] and y in [19, 20, 21, 35, 36, 37]: return Palet.LICHT_D if y % 2 else Palet.BLAUW[4]
		if rood: return Palet.ROOD[1 if u > 0.45 else (2 if u > -0.35 else 3)]
		return Palet.WITHOUT[0 if u > 0.2 else (1 if u > -0.3 else (2 if u > -0.7 else 3))]
	if y < 44: return Palet.STEEN[4 if y == 42 else 3] if absi(x) <= 7 else LEEG
	if y < 47 and absi(x) == 7: return Palet.STEEN[4]
	if y == 47 and absi(x) <= 7 and absi(x) > 3: return Palet.STEEN[3]
	if y < 52:
		if absi(x) > 4: return LEEG
		return Palet.STEEN[4] if absi(x) == 4 or x == 0 and y == 44 else (Palet.LICHT if x > -2 else Palet.LICHT_D)
	if y < 57:
		var h: int = [5, 5, 4, 3, 1][y - 52]
		return LEEG if absi(x) > h else Palet.ROOD[1 if x > 1 else (2 if x > -3 else 3)]
	if y < 60 and x == 0: return Palet.STEEN[4]
	return LEEG
