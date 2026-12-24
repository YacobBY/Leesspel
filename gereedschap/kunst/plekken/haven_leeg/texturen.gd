# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de lege haven: de geribbelde natte bodem, de zandbank, de kademuur met wier en mosselen, het dek, en de vuurtoren die
## hoog en droog op zijn rots staat.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Oud := preload("res://plekken/haven/texturen.gd")
const SOORTEN := ["bodem", "bank", "wand", "dek", "kaap", "poel", "duin"]
const STEMPELS := {
	"schelp_s": [".w.", "wtw", "sts"], "schelp_r": [".p.", "pwp", "PpP"], "wiertje": ["H..H.", ".HG.H", "..HG."], "wormpje": [".Z.", "ZaZ", ".Z."],
	"steentje": [".ts", "sSS"], "mossel": [".B", "BV"], "spoortje": ["Z.Z", ".Z."],
}
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"bank": return _bank(p, px, zaad)
		"wand": return _wand(px, zaad)
		"dek": return _dek(p, zaad)
		"kaap": return _kaap(p.x, p.y, zaad)
		"poel": return _poel(px, zaad)
		"duin": return Palet.ZAND[1 if Ruis.vlek(p.x, p.y, 8.0, zaad) > 0.45 else 2]
	return _bodem(px, zaad)

## Nat zand met ribbels: lange bochtige richels met een licht en een donker kantje, en vegen waar nog een vlies water op staat.
static func _bodem(px: Vector2i, zaad: int) -> Color:
	var ver := clampf((60.0 - px.y) / 60.0, 0.0, 1.0)                       # 1 = bij de einder
	var golf := (Ruis.vlek(px.x, px.y * 2.0, 38.0, zaad + 2) - 0.5) * 20.0 + (Ruis.vlek(px.x, px.y * 2.0, 15.0, zaad + 3) - 0.5) * 6.0
	var maat := 7.0 - 3.0 * ver
	var r := fposmod(px.y + golf, maat) / maat
	var nat := Ruis.vlek(px.x * 0.7, px.y * 2.6, 34.0, zaad + 9)
	var basis: Color = Palet.ZAND[3].lerp(Palet.ZAND[4], 0.25)
	var licht: Color = Palet.ZAND[2]
	var donker: Color = Palet.ZAND[4]
	if nat > 0.60:                                                             # een vlies water: de lucht schijnt erin
		basis = basis.lerp(Palet.WATER[2], 0.55)
		licht = licht.lerp(Palet.WATER[0], 0.70)
		donker = donker.lerp(Palet.WATER[4], 0.40)
	elif nat < 0.30:
		basis = Palet.ZAND[3]
	var breuk := Ruis.vlek(px.x, px.y * 3.0, 11.0, zaad + 5)
	var c := basis
	if r < 0.17 and breuk > 0.30: c = donker
	elif r > 0.17 and r < 0.42 and breuk > 0.22: c = licht
	if ver > 0.0: c = c.lerp(Color("#E9DCCB"), snappedf(ver * 0.55, 0.11))
	return c

## De zandbank: droger en lichter, bijna glad, met flauwe bogen.
static func _bank(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var golf := (Ruis.vlek(px.x, px.y * 2.0, 44.0, zaad + 12) - 0.5) * 26.0
	var r := fposmod(px.y + golf, 11.0)
	var v := Ruis.vlek(px.x, px.y * 2.0, 26.0, zaad + 14)
	var c: Color = Palet.ZAND[1] if v > 0.40 else Palet.ZAND[1].lerp(Palet.ZAND[2], 0.6)
	if r < 1.0 and Ruis.vlek(px.x, px.y * 3.0, 12.0, zaad + 15) > 0.46: c = Palet.ZAND[2]
	if Ruis.punt(p.x, p.y, zaad + 17) > 0.982: c = Palet.ZAND[3]
	return c

static func _poel(px: Vector2i, zaad: int) -> Color:
	var v := Ruis.vlek(px.x + px.y * 0.6, px.y * 3.2, 22.0, zaad)
	if px.y % 3 == 0 and Ruis.heel(px.x / 6, px.y, zaad + 3) % 9 == 0: return Palet.WATER[0]
	return Palet.WATER[2 if v > 0.58 else 3]

## De kademuur: brede palen met liggende planken ertussen. Boven droog en licht, onder de oude waterlijn wier en mosselen.
## px.y = pixels boven de grond 0 (boven in de muur is dus rond de 34).
static func _wand(px: Vector2i, zaad: int) -> Color:
	var y := px.y
	var x := posmod(px.x, 30)
	var paal := x < 8
	var hout: Array = Palet.HOUT
	if y > 29: return hout[1] if y > 32 else (hout[2] if y > 30 else hout[5])
	var c: Color
	if paal:
		c = hout[2 if x in [5, 6] else (3 if x > 1 else 4)]
		if x == 7: c = hout[5]
		if posmod(y, 11) == 3 and x in [2, 5]: c = hout[5]
	else:
		var rij := posmod(y, 7)
		c = hout[5] if rij == 0 else (hout[3] if rij == 6 else hout[4] if Ruis.punt(floori(px.x / 30.0), floori(y / 7.0), zaad) > 0.45 else hout[3].lerp(hout[4], 0.6))
		if rij > 1 and Ruis.punt(px.x >> 3, y, zaad + 4) < 0.10: c = c.lerp(hout[5], 0.5)
	# de waterlijn van altijd
	var lijn := 15.0 + (Ruis.vlek(px.x, 0.0, 9.0, zaad + 21) - 0.5) * 7.0
	if y > lijn: return c
	if y > lijn - 1.2: return Palet.WITHOUT[2]                                 # een randje zout
	var w := Ruis.vlek(px.x * 1.6, y * 0.7, 7.0, zaad + 22)
	c = c.lerp(Palet.MOS[5], 0.40)
	if w > 0.48: c = Palet.MOS[4 if w > 0.66 else 5]
	if w > 0.60 and posmod(px.x + y, 5) == 0: c = Palet.MOS[2]
	var m := Ruis.heel(px.x >> 2, (y + ((px.x >> 2) % 2) * 2) >> 2, zaad + 23) % 100
	if y < lijn - 3.0 and m < 26:                                              # mosselen in trosjes
		var a := posmod(px.x, 4)
		var b := posmod(y + ((px.x >> 2) % 2) * 2, 4)
		if a < 3 and b < 3: c = Palet.BLAUW[5] if a == 0 or b == 0 else (Palet.LILA[3] if a == 2 and b == 2 else Palet.BLAUW[4])
	return c

static func _dek(p: Vector2i, zaad: int) -> Color:
	# dezelfde planken als altijd, maar ze lopen nu met de kade mee
	return Oud._kade(Vector2i(p.y, p.x), zaad)

## De rots met de vuurtoren: het zand ligt droog, dus je ziet nu zijn hele voet. x = pixel, y = pixels boven de voet.
const TOREN := 256
const VOET := 27
static func _kaap(x: int, y: int, zaad: int) -> Color:
	var t := _toren(x - TOREN, y - VOET)
	if t.a > 0.0: return t
	var u := (x - TOREN) / 27.0
	var top := VOET + 1.0 - pow(absf(u), 1.7) * VOET + (Ruis.vlek(x, 0.0, 6.0, zaad) - 0.5) * 7.0 * minf(1.0, absf(u) * 3.0)
	if absf(u) > 1.08 or y >= top: return LEEG
	var rots: Array = Palet.ROTS
	if y > top - 2.5 and absf(u) < 0.8: return Palet.MOS[2 if x > TOREN - 4 else 3]
	var facet := Ruis.vlek(x + y * 0.8, y * 1.4 - x * 0.3, 8.0, zaad + 6)
	var c: Color = rots[1 if facet > 0.58 else (2 if facet > 0.34 else 3)]
	if x > TOREN + 6: c = c.lerp(rots[0], 0.35)
	elif x < TOREN - 12: c = c.lerp(rots[4], 0.30)
	if y < 10: c = c.lerp(Palet.MOS[4], 0.42 if facet > 0.4 else 0.65)          # hier stond altijd water
	elif y == 10: c = Palet.WITHOUT[2]
	return c.lerp(Color("#E8E4E4"), 0.16)

static func _toren(x: int, y: int) -> Color:
	if y < -3 or absi(x) > 8: return LEEG
	if y < 33:
		var half := 6.0 - maxf(0.0, y) * 0.055
		if absf(x) > half: return LEEG
		var rood := int((y + 1) / 7.0) % 2 == 1
		var u := x / half
		if y >= 0 and y < 5 and absi(x - 1) < 2: return Palet.HOUT[5]
		if x == 1 and y in [15, 16, 28, 29]: return Palet.BLAUW[4]
		if rood: return Palet.ROOD[1 if u > 0.45 else (2 if u > -0.35 else 3)]
		return Palet.WITHOUT[0 if u > 0.2 else (1 if u > -0.3 else 2)]
	if y < 35: return Palet.STEEN[4 if y == 33 else 3] if absi(x) <= 6 else LEEG
	if y < 40:
		if absi(x) > 3: return LEEG
		return Palet.STEEN[4] if absi(x) == 3 else (Palet.LICHT if x > -1 else Palet.LICHT_D)
	if y < 44: return LEEG if absi(x) > [4, 3, 2, 1][y - 40] else Palet.ROOD[1 if x > 0 else 2]
	return Palet.STEEN[4] if y < 46 and x == 0 else LEEG
