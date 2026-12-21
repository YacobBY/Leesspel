# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond en muur"
const WAT := "ruwe rots, ook de kant van een klif; grot = paarsblauw voor onder de grond, vloer = platte grotvloer, grotwand = rustige grote vlakken voor een muur, kristalwand = grotwand met glinsterstenen"
const SOORTEN := ["", "grot", "vloer", "grotwand", "kristalwand"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort in ["grotwand", "kristalwand"]: return _wand(px, zaad, soort == "kristalwand")
	if soort == "vloer": return _vloer(px, zaad)
	var rij: Array = Palet.ROTS if soort == "" else Palet.GROT
	var beste := 99.0
	var tweede := 99.0
	var wie := 0
	var m := 11
	for i in 9:
		var cx := floori(p.x / float(m)) + i % 3 - 1
		var cy := floori(p.y / float(m)) + i / 3 - 1
		var dx := p.x - cx * m - Ruis.heel(cx, cy, zaad) % m
		var dy := p.y - cy * m - Ruis.heel(cx, cy, zaad + 1) % m
		var d := absf(dx) * 0.8 + absf(dy)
		if d < beste:
			tweede = beste
			beste = d
			wie = Ruis.heel(cx, cy, zaad + 2) % 3
		elif d < tweede: tweede = d
	if tweede - beste < 0.9: return rij[4]
	if tweede - beste < 2.0: return rij[3]
	if beste < 3.0: return rij[1]
	return rij[2] if wie else rij[1].lerp(rij[2], 0.5)

## Een grotwand van grote, zachte vlakken: elk vlak heeft een lichte kant boven en een donkere onderkant, zonder harde voeg.
static func _wand(px: Vector2i, zaad: int, kristal: bool) -> Color:
	if kristal:
		var k := Vector2i(floori(px.x / 41.0), floori(px.y / 37.0))
		var h := Ruis.heel(k.x, k.y, zaad + 30)
		if h % 100 < 55:
			var m := Vector2i(k.x * 41 + 10 + (h >> 7) % 20, k.y * 37 + 5 + (h >> 12) % 12)
			var rij: Array = [Palet.MINT, Palet.ROZE, Palet.BLAUW, Palet.GEEL][(h >> 17) % 4]
			# een groepje van drie spitse staafjes
			for i in 3:
				var hoog: int = [13, 8, 7][i] + (h >> (4 + i)) % 4
				var y := px.y - m.y
				if y < 0 or y >= hoog: continue
				var x: float = px.x - m.x - [0, -4, 4][i] - y * [0.0, -0.35, 0.35][i]
				var half := minf(2.0, (hoog - y) * 0.7)
				if absf(x) > half: continue
				return rij[0] if x > 0.4 else (rij[1] if x > -1.0 else rij[2])
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	var kx := floori(px.x / 34.0)
	var ky := floori(px.y / 26.0)
	var wx := px.x + (Ruis.vlek(px.x, px.y, 11.0, zaad + 8) - 0.5) * 9.0
	var wy := px.y + (Ruis.vlek(px.x, px.y, 11.0, zaad + 9) - 0.5) * 9.0
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i) * 34 - 4 - h % 26, (wy - (ky + j) * 26 - 3 - (h >> 6) % 20) * 1.25)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h
				q = d
			elif l < tweede: tweede = l
	var rand := tweede - beste
	var t := 2.0 + (wie >> 12) % 3 * 0.35 - 0.35
	if rand < 2.2: t += 1.3
	elif q.x * 0.5 + q.y > 5.0: t -= 0.9
	elif q.x * 0.4 + q.y < -7.0: t += 0.7
	var i := clampi(int(t), 0, 4)
	return Palet.GROT[i].lerp(Palet.GROT[i + 1], snappedf(t - i, 0.34))

## Grotvloer: grote platte schollen met een dunne naad, een licht randje aan de lichtkant en wat gruis.
static func _vloer(px: Vector2i, zaad: int) -> Color:
	var wx := px.x + (Ruis.vlek(px.x, px.y * 2.0, 13.0, zaad + 8) - 0.5) * 12.0
	var wy := px.y + (Ruis.vlek(px.x, px.y * 2.0, 13.0, zaad + 9) - 0.5) * 6.0
	var kx := floori(wx / 46.0)
	var ky := floori(wy / 22.0)
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i) * 46 - 6 - h % 34, (wy - (ky + j) * 22 - 3 - (h >> 6) % 16) * 2.0)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h >> 12
				q = d
			elif l < tweede: tweede = l
	var rand := tweede - beste
	if rand < 2.6: return Palet.GROT[3].lerp(Palet.GROT[2], 0.25)
	var c: Color = Palet.GROT[2].lerp(Palet.GROT[1], [0.0, 0.3, 0.55][wie % 3])
	if rand < 5.6: return c.lerp(Palet.GROT[0], 0.35) if q.x - q.y > 0.0 else c.lerp(Palet.GROT[3], 0.3)
	var g := Ruis.heel(px.x >> 1, px.y, zaad + 3) % 170
	return c.lerp(Palet.GROT[3], 0.5) if g == 0 else (c.lerp(Palet.GROT[0], 0.5) if g == 1 else c)
