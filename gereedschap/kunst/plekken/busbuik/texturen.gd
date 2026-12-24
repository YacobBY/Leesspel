# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De buik van de brievenbus: rood blik in platen met klinknagels, het behang van brieven, en de vloer: een reuzenenvelop van pakpapier met een luchtpostrand.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["envelop"]

const BLIK := [Color("#F6A58E"), Color("#EA8672"), Color("#DB6E61"), Color("#C95B56"), Color("#B04C50"), Color("#90414B"), Color("#6F3643")]
const KRAFT := [Color("#FBEBCB"), Color("#F5DFBA"), Color("#ECD0A6"), Color("#DDBB8E"), Color("#C79E76")]
const INKT := Color("#9AA3C4")
const M := Vector2(60, 60)
const R := 53.0                   ## de wand
const RAND := 48.0                ## hier begint de luchtpostrand

## p = de voxel, px = de pixel. De vloer rekent per pixel, dan zijn de lijnen glad.
static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	return KRAFT[1]

## De vloer op plek q (voxels, met breuk), pixel (x, y).
static func vloer(q: Vector2, x: int, y: int) -> Color:
	var v := q - M
	var d := v.length()
	var om := 0.25 if (x + y) % 2 else 0.0
	if d > RAND:
		if d < RAND + 0.6: return KRAFT[4]
		var hoek := v.angle() * R / 5.6 + d * 0.16
		var f := fposmod(hoek, 4.0)
		var kl: Color = Palet.WITHOUT[1]
		if f < 1.0: kl = Palet.ROOD[2]
		elif f >= 2.0 and f < 3.0: kl = Palet.BLAUW[3]
		if d > R - 0.7: kl = kl.darkened(0.12)
		return kl
	# pakpapier: lange, zachte vezels in een richting
	var t := 1.0 + (Ruis.wolk(q.x * 1.3, q.y * 4.0, 30.0, 6) - 0.5) * 1.1
	t += (Ruis.vlek(q.x * 0.9, q.y * 6.0, 9.0, 7) - 0.5) * 0.5
	# de vouwen van de envelop: twee kleppen opzij, een grote klep van achteren tot voorbij het midden
	var a := (v.x + v.y) / sqrt(2.0)                             # naar voren
	var c := (v.x - v.y) / sqrt(2.0)                             # naar rechts
	var klep := 17.0 - absf(c) * 0.86                            # de rand van de grote klep
	var e := a - klep
	if a > -40.0:
		if absf(e) < 0.55: return KRAFT[3]
		if e > 0.0 and e < 2.0: t += 0.75 - e * 0.3              # de schaduw eronder
		if e < 0.0: t -= 0.35
	return KRAFT[clampi(int(t + om), 0, 2)]

## Een brief in het behang op (A px langs de wand, yp px boven de vloer). Doorzichtig = daar zit geen brief. Achterin `a` zit niets; de schaduw doet de plek zelf.
static func behang(A: float, yp: float, dun := 0) -> Color:
	const CX := 25.0
	const CY := 17.0
	var beste := -1
	var uit := Color(0, 0, 0, 0)
	var ky := floori(yp / CY)
	for j in range(ky - 1, ky + 2):
		var kx := floori((A - (j & 1) * 12.0) / CX)
		for i in range(kx - 1, kx + 2):
			var h := Ruis.heel(i, j, 77)
			var kans := 100.0 if yp < 56.0 else lerpf(100.0, 55.0, clampf((yp - 56.0) / 26.0, 0.0, 1.0))
			if dun > 0: kans = dun if j > 5 and j < 9 else 0                                       # j 5 zou half over de hoepel hangen
			if j < 0 or h % 100 >= kans: continue
			var rang := (h >> 7) & 1023
			if rang <= beste: continue
			var w := 9.5 + (h >> 3) % 4
			var hh := 6.2 + (h >> 5) % 3
			var m := Vector2((i + 0.5) * CX + (j & 1) * 12.0 + (h >> 9) % 5 - 2, (j + 0.5) * CY + (h >> 12) % 5 - 2)
			var q := (Vector2(A, yp) - m).rotated((((h >> 15) % 7) - 3) * 0.055)
			if absf(q.x) > w or absf(q.y) > hh: continue
			beste = rang
			uit = brief(q, w, hh, h >> 4)
	return uit

## Een brief van voren: q vanaf het midden (y omhoog), halve maten w en h, nr kiest wat voor een.
static func brief(q: Vector2, w: float, h: float, nr: int) -> Color:
	var soort := nr % 9
	var wit: Array = Palet.WITHOUT
	var grond: Color = [wit[1], Palet.PLEISTER[1], wit[0], Palet.BLAUW[0], Palet.PLEISTER[0], Palet.ROZE[0], wit[1], Palet.GEEL[0], Palet.PLEISTER[2]][soort]
	var lijn := grond.darkened(0.22)
	if absf(q.x) > w - 1.0 or absf(q.y) > h - 1.0:
		if soort in [2, 6]:                                      # luchtpost
			var f := posmod(int(floor((q.x + q.y) / 3.0)), 4)
			return Palet.ROOD[2] if f == 0 else (Palet.BLAUW[3] if f == 2 else wit[0])
		return lijn
	if soort in [1, 5, 7]:                                       # de achterkant: een klep met een zegel
		var v := h - 1.0 - (w - absf(q.x)) * (h * 1.15 / w)
		if Vector2(q.x, q.y + h * 0.12).length() < 2.3: return Palet.ROOD[2 if q.x > -0.5 else 3] if soort != 5 else Palet.ROZE[3]
		if absf(q.y - v) < 0.6: return lijn
		return grond if q.y < v else grond.lightened(0.35)
	if soort == 4 or soort == 0 and nr % 2 == 0:                 # een ansicht: heuvels, zee of een hart
		if absf(q.x) > w - 2.4 or absf(q.y) > h - 2.4: return wit[0]
		match (nr >> 3) % 3:
			0: return Palet.GRAS[3] if q.y < sin(q.x * 0.5) * 1.6 - 0.8 else (Palet.GEEL[1] if Vector2(q.x - 4, q.y - 2.4).length() < 1.6 else Palet.BLAUW[1])
			1: return Palet.WATER[4] if q.y < -0.6 else (wit[0] if absf(q.x + 1.0) < (2.8 - q.y) * 0.6 and q.y < 2.8 else Palet.GEEL[0])
			_: return Palet.ROZE[3] if pow(absf(q.x) / 3.4, 1.6) + pow((q.y - absf(q.x) * 0.55 + 0.4) / 3.0, 2.0) < 1.0 else Palet.ROZE[0]
	# de voorkant: een postzegel en een paar regels
	if q.x > w - 5.6 and q.x < w - 1.6 and q.y > h - 6.2 and q.y < h - 1.6: return [Palet.ROOD[1], Palet.BLAUW[2], Palet.MINT[2], Palet.GEEL[2]][(nr >> 5) % 4]
	var r := int(floor(q.y + 20.0))
	if r % 3 == 0 and q.y < h - 5.0 and q.y > -h + 1.5 and q.x > -w + 2.5 and q.x < w - 3.0 - (r * 5 + nr) % 6: return INKT.lerp(grond, 0.25)
	return grond
