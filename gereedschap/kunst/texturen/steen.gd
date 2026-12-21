# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond en muur"
const WAT := "keien; tegel = grote vierkante tegels, plavei = lichte straatstenen, klinker = rode klinkers in visgraat, kiezel = grind, blok = kasteelmuur van blokken, mos = blokken met mos"
const SOORTEN := ["", "tegel", "blok", "plavei", "mos", "klinker", "kiezel"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"kiezel": return kiezel(px, zaad, [Palet.STEEN[1], Palet.ROTS[1].lerp(Palet.STEEN[1], 0.5), Palet.ROTS[1], Palet.ROTS[0].lerp(Palet.STEEN[1], 0.5), Palet.ZAND[2].lerp(Palet.ROTS[1], 0.5)], Palet.ROTS[2])
		"klinker": return _visgraat(p, zaad)
		"tegel":
			var t := Ruis.punt(floori(p.x / 9.0), floori(p.y / 9.0), zaad)
			if posmod(p.x, 9) == 0 or posmod(p.y, 9) == 0: return Palet.STEEN[3].lerp(Palet.STEEN[2], 0.6)
			return Palet.STEEN[1] if t > 0.35 else Palet.STEEN[1].lerp(Palet.STEEN[2], 0.5)
		"blok", "mos":
			var rij := floori(p.y / 7.0)
			var x := p.x + (6 if rij & 1 else 0)
			var t := Ruis.punt(floori(x / 12.0), rij, zaad)
			var voeg := posmod(p.y, 7) == 0 or posmod(x, 12) == 0
			if soort == "mos" and Ruis.wolk(p.x, p.y, 8.0, zaad) > (0.62 if not voeg else 0.5): return Palet.MOS[2 if posmod(px.x + px.y, 3) else 3]
			if voeg: return Palet.STEEN[4]
			if posmod(p.y, 7) == 6 or posmod(x, 12) == 1: return Palet.STEEN[1]
			return Palet.STEEN[2].lerp(Palet.STEEN[3], 0.5) if t < 0.3 else (Palet.STEEN[2] if t < 0.75 else Palet.ROTS[1].lerp(Palet.STEEN[2], 0.4))
		"plavei":
			var rij := floori(p.y / 4.0)
			var x := p.x + (3 if rij & 1 else 0)
			if posmod(p.y, 4) == 0 or posmod(x, 6) == 0: return Palet.ROTS[2]
			var t := Ruis.punt(floori(x / 6.0), rij, zaad)
			return Palet.ROTS[0] if t > 0.7 else (Palet.ROTS[1] if t > 0.25 else Palet.STEEN[1])
	# ronde keien: de dichtstbijzijnde kei bepaalt de tint, de rand is een voeg
	var beste := 99.0
	var tweede := 99.0
	var wie := 0
	for i in 9:
		var cx := floori(p.x / 6.0) + i % 3 - 1
		var cy := floori(p.y / 6.0) + i / 3 - 1
		var d := Vector2(p.x - cx * 6 - 1 - Ruis.heel(cx, cy, zaad) % 4, p.y - cy * 6 - 1 - Ruis.heel(cx, cy, zaad + 1) % 4).length()
		if d < beste:
			tweede = beste
			beste = d
			wie = Ruis.heel(cx, cy, zaad + 2) % 4
		elif d < tweede: tweede = d
	if tweede - beste < 1.0: return Palet.STEEN[4]
	return [Palet.STEEN[1], Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1]][wie]

## Visgraat: stenen van 4 x 8 voxels, om en om gelegd.
static func _visgraat(p: Vector2i, zaad: int) -> Color:
	var i := floori(p.x / 4.0)
	var j := floori(p.y / 4.0)
	var u := posmod(p.x, 4)
	var w := posmod(p.y, 4)
	var k := posmod(i - j, 4)
	var voeg := (w == 0 or (k == 0 and u == 0)) if k < 2 else (u == 0 or (k == 3 and w == 0))
	if voeg: return Palet.BAKSTEEN[2].lerp(Palet.ROTS[2], 0.55)
	if k == 1: i -= 1
	if k == 2: j -= 1
	var t := Ruis.punt(i, j, zaad + k / 2 * 9)
	var vlek := Ruis.wolk(p.x, p.y, 24.0, zaad + 3)
	var c: Color = Palet.BAKSTEEN[0] if t > 0.66 else (Palet.BAKSTEEN[0].lerp(Palet.BAKSTEEN[1], 0.6) if t > 0.22 else Palet.BAKSTEEN[1].lerp(Palet.ROTS[2], 0.25))
	return c.lerp(Palet.PLEISTER[2], 0.30 if vlek > 0.5 else 0.16)

## Losse ronde steentjes van 4 a 6 pixels breed: licht van boven, een randje schaduw eronder.
static func kiezel(px: Vector2i, zaad: int, kleuren: Array, voeg: Color) -> Color:
	var beste := 9.0
	var wie := 0
	var laag := 0.0
	# elke kolom zit een ander stuk hoger, anders worden het rijen
	var k0 := floori(px.x / 6.0)
	for k: int in [k0 - 1, k0, k0 + 1]:
		var y := px.y + Ruis.heel(k, 3, zaad) % 5
		var r0 := floori(y / 5.0)
		for r: int in [r0 - 1, r0, r0 + 1]:
			var h := Ruis.heel(k, r, zaad)
			var dx := (px.x - k * 6 - 1.0 - h % 4) / (2.5 + (h >> 4) % 3 * 0.5)
			var dy := (y - r * 5 - 1.0 - (h >> 7) % 3) / (1.7 + (h >> 9) % 3 * 0.35)
			var d := dx * dx + dy * dy
			if d < beste:
				beste = d
				wie = h >> 12
				laag = dy
	if beste > 1.15: return voeg
	var c: Color = kleuren[wie % kleuren.size()]
	if laag > 0.55: return c.lerp(voeg, 0.45)
	return c.lerp(Color.WHITE, 0.18) if laag < -0.4 else c
