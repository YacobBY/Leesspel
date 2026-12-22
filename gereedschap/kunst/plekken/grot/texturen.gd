# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen grond van de grot. px telt vanaf de pixel van voxel (0, 0, 0).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const SOORTEN := ["meer", "vloer", "pad", "zand"]

## Donker water dat oplicht rond de glinstersteen (die staat op px GLOED).
const GLOED := Vector2(43, 74)
const MEER := [Color("#C9F0E6"), Color("#9ADCD6"), Color("#74C0CB"), Color("#5AA0BC"), Color("#4C82A8"), Color("#466896"), Color("#42537F")]

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "vloer": return _vloer(px, zaad)
	if soort == "pad": return _pad(px, zaad)
	if soort == "zand": return _zand(px, zaad)
	return _meer(px, zaad)

static func _meer(px: Vector2i, zaad: int) -> Color:
	var sx := px.x + Ruis.vlek(px.x, px.y * 3.0, 21.0, zaad + 6) * 26.0 + px.y * 0.6
	var v := Ruis.vlek(sx, px.y * 3.2, 46.0, zaad) * 0.65 + Ruis.vlek(sx, px.y * 4.0, 19.0, zaad + 5) * 0.35
	var d := Vector2(px.x - GLOED.x, (px.y - GLOED.y) * 1.9).length() / 26.0
	var i := int(clampf(1.4 + d + (0.5 - v) * 2.4, 1.0, 6.0))
	if px.y % 3 == 0 and Ruis.heel(floori(px.x / 7.0), px.y, zaad + 8) % 100 < 7: i = maxi(0, i - 2)
	return MEER[i]

## Rotsvloer in grote schollen. Bij het meer valt er zeegroen licht op, naar de hoeken wordt hij dieper paars.
const VLOER := [Color("#B9B2CC"), Color("#A9A2C1"), Color("#9A93B6"), Color("#8B84AA"), Color("#7C749C"), Color("#6D668F"), Color("#5F5881")]

static func _t(px: Vector2i) -> float:
	var d := Vector2(px.x - GLOED.x, (px.y - GLOED.y) * 1.25).length()
	return 1.4 + d / 115.0 + maxf(0.0, Vector2(px.x, (px.y - 170) * 0.8).length() - 95.0) / 45.0

static func _vloer(px: Vector2i, zaad: int) -> Color:
	var wx := px.x + (Ruis.vlek(px.x, px.y * 2.0, 17.0, zaad + 8) - 0.5) * 18.0
	var wy := px.y + (Ruis.vlek(px.x, px.y * 2.0, 17.0, zaad + 9) - 0.5) * 9.0
	var kx := floori(wx / 74.0)
	var ky := floori(wy / 34.0)
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i) * 74 - 8 - h % 58, (wy - (ky + j) * 34 - 4 - (h >> 6) % 26) * 2.0)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h >> 12
				q = d
			elif l < tweede: tweede = l
	var t := _t(px) + (wie % 3) * 0.32 + (Ruis.vlek(px.x, px.y * 2.0, 26.0, zaad + 4) - 0.5) * 0.7
	var rand := tweede - beste
	if rand < 2.2: t += 1.0
	elif rand < 6.0: t += -0.7 if q.x - q.y > 0.0 else 0.35
	else:
		var g := Ruis.heel(px.x >> 1, px.y, zaad + 3) % 260
		if g == 0: t += 1.0
		elif g == 1: t -= 0.9
	var c: Color = VLOER[clampi(int(t), 0, 6)]
	var gl := 1.0 - Vector2(px.x - GLOED.x, (px.y - GLOED.y) * 1.9).length() / 128.0 + (0.06 if (px.x + px.y) % 2 else 0.0)
	if gl > 0.0: c = c.lerp(Color("#7CC4CC"), 0.34 if gl > 0.34 else 0.17)
	return c

## Waar veel gelopen wordt: glad en een trap lichter, zonder naden.
static func _pad(px: Vector2i, zaad: int) -> Color:
	var t := _t(px) - 0.55 + (Ruis.vlek(px.x, px.y * 2.0, 15.0, zaad + 14) - 0.5) * 1.0 + (0.2 if (px.x + px.y) % 2 else 0.0)
	return VLOER[clampi(int(t), 0, 6)].lerp(Palet.ZAND[2], 0.12)

## Zand dat van het strand naar binnen is gewaaid: bij de boog zonnig, verderop in de schemer.
const ZON := Vector2(-85, 74)
static func _zand(px: Vector2i, zaad: int) -> Color:
	var d := Vector2(px.x - ZON.x, (px.y - ZON.y) * 1.1).length()
	var v := Ruis.vlek(px.x, px.y * 2.4, 19.0, zaad + 31)
	var t := d / 34.0 + (v - 0.5) * 1.2 + (0.25 if (px.x + px.y) % 2 else 0.0)
	var k := [Palet.ZAND[0], Palet.ZAND[1], Palet.ZAND[2].lerp(Palet.ROZE[1], 0.25), Color("#D9BFB0"), Color("#C3ABB0"), Color("#AF9CB0")]
	if Ruis.heel(px.x, px.y, zaad + 5) % 90 == 0: t += 1.0
	if Jaar.nu == "winter" and t < 2.0: return Palet.SNEEUW[1 + int(t)].lerp(k[int(maxf(t, 0.0))], 0.12)          # er is sneeuw naar binnen gewaaid
	return k[clampi(int(t), 0, 5)]
