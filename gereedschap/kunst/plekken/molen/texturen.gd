# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het uitzicht vanaf de molenheuvel en de rijen bloemen op de heuvel.
##   verte("eigen/dal", ...)     het dal: een lappendeken van bloemenvelden met een zandweg die naar het dorp slingert
##   verte("eigen/dorp", ...)    Klaverdal, klein in de diepte (x is de pixel op het beeld)
##   verte("eigen/ruine", ...)   een stukje kasteelmuur op een heuvel, heel ver weg
##   "eigen/lavendel" en "eigen/klaproos"   grond: bloemen in rijen
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["dal", "dorp", "ruine", "lavendel", "klaproos"]
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"dal": return _dal(p, px.y, zaad)
		"dorp": return _dorp(p)
		"ruine": return _ruine(p)
		"lavendel": return _rij(p, px, zaad, [Palet.LILA[1], Palet.LILA[2], Palet.LILA[2], Palet.LILA[3]])
	return _rij(p, px, zaad, [Palet.ROOD[1], Palet.ROOD[1], Palet.ROOD[2], Palet.ROZE[1]])

## Hier loopt de weg door het dal, op `y` px boven de voet.
static func weg(y: float) -> float:
	return 196.0 + 26.0 * sin(y * 0.115) * (1.0 - y / 70.0) + y * 0.42

static func _dal(p: Vector2i, hoog: int, zaad: int) -> Color:
	var af := hoog - p.y + 5.0                     # zoveel px onder de einder
	var w := absf(p.x + 0.5 - weg(p.y))
	var half := 1.0 + af * 0.075
	if w < half and p.y < hoog - 8: return Palet.ZAND[0] if w < half * 0.45 else Palet.ZAND[1]
	if w < half + 1.0 and p.y < hoog - 8: return Palet.ZAND[3]
	var diep := 520.0 / af
	var baan := (p.x - 128.0) / af
	var rij := floori(diep / 3.6 + Ruis.vlek(p.x, 0.0, 60.0, zaad) * 0.7)
	var kol := baan * 1.5 + rij * 0.37 + 40.0
	var u := kol - floorf(kol)
	var v := diep / 3.6 + Ruis.vlek(p.x, 0.0, 60.0, zaad) * 0.7 - rij
	# een heg of een greppel tussen de velden
	var dik := 0.55 / maxf(3.0, af * 0.66)
	if af >= 11.0 and (u < dik * 1.4 or v < 0.05 + 0.6 / af): return Palet.LOOF[3] if Ruis.punt(p.x >> 1, p.y, zaad) < 0.55 else Palet.GRAS[4]
	var wat := Ruis.heel(floori(kol), rij, zaad) % 9
	var streep := posmod(floori(kol * 9.0 + 0.5), 2) == 0
	var stip := Ruis.punt(p.x, p.y, zaad)
	if af < 15.0:                                  # ver weg zie je alleen nog banen kleur
		streep = true
		stip = 0.3
	match wat:
		0, 5: return Palet.ROZE[2] if streep else (Palet.ROZE[1] if stip < 0.8 else Palet.GRAS[2])
		1, 6: return Palet.GEEL[2].lerp(Palet.ZAND[2], 0.25) if streep else Palet.GEEL[1]
		2: return Palet.LILA[2] if streep else (Palet.LILA[1] if stip < 0.75 else Palet.GRAS[2])
		3: return Palet.GRAS[1] if streep else Palet.GRAS[2]
		4: return Palet.WEI[2] if stip < 0.7 else Palet.WEI[1]
		7: return Palet.ROOD[1].lerp(Palet.ROZE[2], 0.3) if stip < 0.45 else Palet.GRAS[2]
	return Palet.GRAS[2] if stip < 0.8 else Palet.GRAS[1]

## Huisjes: [links, voet, breed, muur, dakkleur (0 rood 1 blauw 2 baksteen)], van achter naar voren.
const HUIZEN := [[186, 7, 7, 5, 2], [201, 8, 8, 5, 0], [227, 8, 7, 5, 1], [239, 7, 8, 5, 0], [178, 4, 9, 5, 0], [194, 4, 8, 5, 1], [221, 4, 9, 6, 0], [234, 3, 8, 5, 2], [246, 4, 9, 5, 0],
	[187, 0, 9, 6, 0], [203, 0, 8, 5, 2], [228, 0, 9, 5, 0], [240, 0, 8, 5, 1]]

static func _dorp(p: Vector2i) -> Color:
	for i in range(HUIZEN.size() - 1, -1, -1):
		if i == 8 and _kerk(p).a > 0.0: return _kerk(p)
		var q: Array = HUIZEN[i]
		var x: int = p.x - q[0]
		var y: int = p.y - q[1]
		var b: int = q[2]
		var m: int = q[3]
		if x < 0 or x >= b or y < 0: continue
		if y < m:
			if y in [2, 3] and x in [2, b - 3]: return Palet.LICHT if (i + x) % 3 else Palet.BLAUW[2]
			return Palet.PLEISTER[1 if x > b / 2 else 2] if i % 3 else Palet.PLEISTER[0 if x > b / 2 else 1]
		var dak := y - m
		if dak <= b / 2 and x >= dak - 1 and x <= b - dak:
			var rij: Array = [Palet.DAKPAN, Palet.BLAUW, Palet.BAKSTEEN][q[4]]
			return rij[1 if x > b / 2 else 2]
		if x == b - 3 and dak <= b / 2 + 1: return Palet.BAKSTEEN[3]
	# struiken om het dorp heen
	if p.x > 170 and p.x < 262:
		var top := 1 + int(Ruis.vlek(p.x, 3.0, 7.0, 4) * 5.0)
		if p.y < top: return Palet.LOOF[3 if p.y < top - 1 else 2]
	return LEEG

static func _kerk(p: Vector2i) -> Color:
	var x := p.x - 211
	if x >= 0 and x < 7 and p.y < 17:
		if x in [3, 4] and p.y in [11, 12, 13]: return Palet.LICHT
		return Palet.STEEN[0 if x > 3 else 2]
	if p.y >= 17 and p.y < 29 and absf(x - 3.0) <= (29 - p.y) * 0.36: return Palet.BLAUW[2 if x > 3 else 3]
	return LEEG

static func _ruine(p: Vector2i) -> Color:
	var x := p.x - 14
	if x < 0 or x > 22: return LEEG
	var top: int = [15, 17, 15, 17, 16, 14, 9, 8, 6, 7, 6, 5, 6, 4, 5, 9, 12, 13, 11, 12, 9, 7, 3][x]
	if p.y > top: return LEEG
	if x in [2, 3] and p.y in [9, 10, 11]: return Palet.LUCHT["dag"][3]
	if x in [9, 10, 11] and p.y < 4: return Palet.GROT[2]
	return Palet.ROTS[1 if x in [4, 5, 13, 18, 19, 20] else 2]

## Bloemen in rijen langs x: een bolle rij, met aarde en gras ertussen.
static func _rij(p: Vector2i, px: Vector2i, zaad: int, rij: Array) -> Color:
	var z := posmod(p.y, 8)
	var r := Ruis.punt(px.x >> 1, px.y, zaad)
	if z == 7: return Palet.GRAS[5] if r < 0.7 else Palet.GRAS[4]
	if z == 6 or z == 0: return Palet.GRAS[4] if r < 0.6 else Palet.GRAS[3]
	if z == 1: return rij[3] if r < 0.6 else Palet.GRAS[3]
	if r < 0.16: return Palet.GRAS[2]
	if z <= 3: return rij[0] if r > 0.55 else rij[1]
	return rij[2] if r > 0.4 else rij[3]
