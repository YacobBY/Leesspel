# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen patronen van het postkantoor: een tegelvloer met een grote envelop erin gelegd, een muur met brede banen,
## en het pleintje dat je door de deur ziet.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer", "muur", "plein"]

## De envelop in de vloer: hoek (x, z) en maat in voxels.
const ENV := Rect2(52, 61, 38, 28)
const TEGEL := 11

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"vloer": return _vloer(p, px, zaad)
		"muur": return _muur(p, zaad)
	return _plein(p, px, zaad)

static func _vloer(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var a := floori(p.x / float(TEGEL)) + floori(p.y / float(TEGEL))
	var licht := Color("#F6E5CB")
	var donker := Color("#EDD6B6")
	var k := licht if a & 1 else donker
	if Ruis.punt(floori(p.x / float(TEGEL)), floori(p.y / float(TEGEL)), zaad) > 0.7: k = k.lerp(Color("#E6CBA8"), 0.35)
	var voeg := posmod(p.x, TEGEL) == 0 or posmod(p.y, TEGEL) == 0
	if voeg: k = Color("#DFC5A2")
	# de envelop: een lijn, vier vouwen en een rond zegel, ingelegd in de tegels
	var q := Vector2(p) - ENV.position
	var m := ENV.size - Vector2.ONE
	if q.x >= 0 and q.y >= 0 and q.x <= m.x and q.y <= m.y:
		var lijn := Color("#E0AE93")
		if minf(minf(q.x, q.y), minf(m.x - q.x, m.y - q.y)) < 1.5: return lijn
		# de vouwen lopen onder 45 graden, dan zijn ze op het scherm kaarsrecht
		var opzij := minf(q.x, m.x - q.x)
		var zegel := (q - Vector2(m.x * 0.5, m.x * 0.5 - 1.5)).length()
		if zegel < 4.6: return Color("#DE8E7E") if zegel < 3.4 else Color("#C97868")
		if q.x < m.x * 0.5 and absf(q.y - opzij) < 1.25: return lijn
		if q.x >= m.x * 0.5 and absf(px.y - ENV.position.x - ENV.position.y - m.x - 0.5) < 2.0: return lijn      # per pixel: strakker
		k = k.lerp(Color("#FFF7E8"), 0.55)
	return k

static func _muur(p: Vector2i, zaad: int) -> Color:
	var baan := posmod(p.x, 14)
	var k := Color("#9ACDBF") if baan < 7 else Color("#A6D5C7")
	if baan == 0 or baan == 7: k = Color("#91C5B8")
	if Ruis.wolk(p.x, p.y, 30.0, zaad) > 0.62: k = k.lerp(Color("#B4DDD0"), 0.35)
	return k

## Een strook buiten: keitjes, de kaaskraam met het gele zeil. p.x = de pixel in beeld, p.y = hoog.
static func _plein(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var y := p.y
	if y < 16:
		var r := y / 3
		var k: Color = Palet.PLEISTER[1] if Ruis.punt((p.x + r * 2) / 4, r, zaad) > 0.4 else Palet.PLEISTER[2]
		return Palet.PLEISTER[3] if posmod(p.x + r * 2, 4) == 0 and y % 3 == 1 else k
	var x := p.x - 203
	if x >= 0 and x < 22:
		if y >= 32 and y < 41:
			if y == 32 and posmod(x, 6) in [0, 5]: return Color(0, 0, 0, 0)
			var k: Color = Palet.GEEL[2] if posmod(x / 3, 2) == 0 else Palet.WITHOUT[0]
			return k.darkened(0.08) if y < 34 else k
		if y >= 21 and y < 32 and (x in [1, 20]): return Palet.HOUT[4]
		if y < 21: return Palet.HOUT[1] if y > 18 else Palet.HOUT[3]
		# de kazen van de kaaskraam
		if y < 28:
			for q: Array in [[6, 24, 3.6], [13, 23, 2.8], [17, 23, 2.4]]:
				var d := Vector2(x - q[0], y - q[1]).length()
				if d < q[2]: return Palet.GEEL[3] if d > q[2] - 1.1 else Palet.GEEL[1]
	return Color(0, 0, 0, 0)
