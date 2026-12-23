# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Texturen van de stuurhut: een warme plankenvloer, de rood met gouden rand onder de vloer, en de grond buiten (steentjes met herfstblad).
const Jaar := preload("res://kern/jaargetijde.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer", "rand", "buiten", "perron"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"rand": return _rand(px)
		"buiten": return _buiten(p, px, zaad)
		"perron": return _perron(p, zaad)
	return _vloer(p, zaad)

## Planken van achter naar voren (langs z), zacht van tint: Rem is grijs en blauw en moet hier afsteken.
static func _vloer(p: Vector2i, zaad: int) -> Color:
	var h := Palet.HOUT
	var nr := floori(p.x / 7.0)
	var rest := posmod(p.x, 7)
	var langs := p.y + Ruis.heel(nr, 0, zaad) % 50
	var t := Ruis.punt(nr, floori(langs / 44.0), zaad)
	if rest == 0: return h[3].lerp(h[2], 0.35)
	if posmod(langs, 44) == 0: return h[3]
	if posmod(langs, 44) == 3 and rest in [2, 5]: return Palet.GEEL[4]
	var c: Color = h[1].lerp(h[2], 0.15 + t * 0.45)
	if rest == 1: c = c.lerp(h[0], 0.45)
	var nerf := Ruis.punt(rest + nr * 11, langs >> 3, zaad + 5)
	if nerf < 0.07: c = c.lerp(h[3], 0.4)
	elif nerf > 0.95: c = c.lerp(h[0], 0.4)
	return c

## De zijkant van de vloer: een gouden bies, rood, en donker onderin. px.y = hoogte in pixels (0 = de vloer).
static func _rand(px: Vector2i) -> Color:
	var y := -px.y
	if y <= 2: return Palet.GEEL[1] if y <= 0 else Palet.GEEL[2]
	if y == 3: return Palet.ROOD[4]
	if y == 14: return Palet.GEEL[3]
	if y > 14: return Palet.ROOD[4]
	if y in [7, 8] and posmod(px.x, 16) in [6, 7]: return Palet.GEEL[2]
	return Palet.ROOD[2] if y < 11 else Palet.ROOD[3]

## Steentjes langs het spoor, met blad erop.
static func _buiten(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var r := Palet.ROTS
	var n := Ruis.punt(p.x, p.y, zaad)
	var c: Color = r[1].lerp(r[2], n * 0.9)
	if n > 0.90: c = r[3]
	elif n < 0.08: c = r[0]
	return _blad(c, p, zaad)

static func _perron(p: Vector2i, zaad: int) -> Color:
	var z := Palet.ZAND
	if posmod(p.x, 15) == 0 or posmod(p.y + (floori(p.x / 15.0) % 2) * 8, 17) == 0: return z[4]
	return _blad(z[1].lerp(z[2], Ruis.punt(floori(p.x / 15.0), floori(p.y / 17.0), zaad)), p, zaad)

static func _blad(c: Color, p: Vector2i, zaad: int) -> Color:
	var q := Vector2i(p.x >> 1, p.y >> 1)
	var n := Ruis.punt(q.x, q.y, zaad + 9)
	if n > 0.88: return Jaar.ORANJE[1 + int(n * 1000.0) % 4]
	return c
