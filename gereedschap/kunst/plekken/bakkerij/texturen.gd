# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de bakkerij: blauwe tegeltjes op de muur, een rustige vloer, en de markt die je door raam en deur ziet.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["delft", "vloer", "plein", "kraam"]

const TEGEL := 24                ## px: een tegeltje is 12 voxels breed en hoog
const PLINT := 6                 ## px plint onder de tegels
## De twee tegeltjes van het grapje met de gans (nummer langs de rechter muur, rij): daar tekent het ding zelf.
const LEEG := [Vector2i(2, 1), Vector2i(3, 1)]
const RECHTS := 840 / TEGEL      ## de rechter muur begint in plekbouw.gd 840 px verderop

const PRENT := [
	# molen
	["b.........b.", ".b...b...b..", "..b.bbb.b...", "...bbbbb....", "...bbbbb....", "...bbbbb....", "..b.bbb.b...", ".b.bbbbb.b..", "b..bbbbb..b.", "...bb.bb....", "..bbb.bbb...", "..bbb.bbb..."],
	# schip
	[".....b......", ".....bbb....", "...b.bbbb...", "..bb.bbbbb..", ".bbb.bbbbb..", "bbbb.bbbbbb.", ".....b......", "bbbbbbbbbbbb", ".bbbbbbbbbb.", "..bbbbbbbb..", "............", "bb.bb.bb.bb."],
	# tulp
	["...b.bb.b...", "...bbbbbb...", "...bbbbbb...", "...bbbbbb...", "....bbbb....", ".....bb.....", ".b...bb...b.", ".bb..bb..bb.", ".bbb.bb.bbb.", "..bbbbbbbb..", ".....bb.....", ".....bb....."],
	# hart
	["............", "..bb....bb..", ".bbbb..bbbb.", "bbbbbbbbbbbb", "bbbbbbbbbbbb", "bbbbbbbbbbbb", ".bbbbbbbbbb.", "..bbbbbbbb..", "...bbbbbb...", "....bbbb....", ".....bb.....", "............"],
]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"delft": return _delft(px, zaad)
		"plein": return _plein(p, zaad)
		"kraam": return _kraam(p, zaad)
	return _vloer(p, zaad)

static func _delft(px: Vector2i, zaad: int) -> Color:
	var y := px.y - PLINT
	var t := Vector2i(floori(px.x / float(TEGEL)), floori(y / float(TEGEL)))
	var a := posmod(px.x, TEGEL)
	var b := posmod(y, TEGEL)
	if a == 0 or b == 0: return Palet.WITHOUT[2]
	var wit: Color = Palet.WITHOUT[0].lerp(Palet.WITHOUT[1], 0.55 * Ruis.punt(t.x, t.y, zaad + 2))
	# een blauw krulletje in elke hoek
	var ha := mini(a - 1, TEGEL - 1 - a)
	var hb := mini(b - 1, TEGEL - 1 - b)
	if (ha == 0 and hb < 4) or (hb == 0 and ha < 4) or (ha == 1 and hb == 1): return Palet.BLAUW[1].lerp(Palet.BLAUW[2], 0.4)
	var rechts := t.x >= RECHTS
	if rechts and Vector2i(t.x - RECHTS, t.y) in LEEG: return wit
	if posmod(t.x * 2 + t.y * 3, 5) > 1: return wit          # twee op de vijf hebben een prentje; de rest is rust
	var prent: Array = PRENT[posmod(t.x * 5 + t.y * 7 + 2, PRENT.size())]
	var rij: int = (TEGEL + prent.size()) / 2 - b
	var kol := a - 6
	if rij < 0 or rij >= prent.size() or kol < 0 or kol >= 12: return wit
	return Palet.BLAUW[3].lerp(Palet.BLAUW[2], 0.25) if prent[rij][kol] == "b" else wit

## Grote zachte plavuizen in twee tinten koek.
static func _vloer(p: Vector2i, zaad: int) -> Color:
	const T := 13
	var t := Vector2i(floori(p.x / float(T)), floori(p.y / float(T)))
	var n := Ruis.punt(t.x, t.y, zaad)
	var k: Color = Palet.ZAND[1].lerp(Palet.ZAND[2], 0.25 + n * 0.4) if (t.x + t.y) & 1 else Palet.ZAND[2].lerp(Palet.AARDE[0], 0.45 + n * 0.3)
	if posmod(p.x, T) == 0 or posmod(p.y, T) == 0: return k.lerp(Palet.ZAND[4], 0.28)
	if posmod(p.x, T) == 1 or posmod(p.y, T) == 1: return k.lerp(Color.WHITE, 0.10)
	if Ruis.wolk(p.x, p.y, 9.0, zaad + 3) > 0.70: return k.lerp(Color.WHITE, 0.08)
	return k

## Het marktplein, van boven gezien: plavuizen die net zo liggen als de vloer binnen.
static func _plein(p: Vector2i, zaad: int) -> Color:
	var a := floori((p.x * 0.5 - p.y) / 2.0 + 500.0)
	var c := floori((-p.x * 0.5 - p.y) / 2.0 + 500.0)
	if posmod(a, 6) == 0 or posmod(c, 6) == 0: return Palet.PLEISTER[3].lerp(Palet.STEEN[2], 0.4)
	return Palet.PLEISTER[1].lerp(Palet.STEEN[1], 0.25 + 0.6 * Ruis.punt(a / 6, c / 6, zaad))

## Marktkramen; p.x is de echte pixel van het beeld. De ene staat voor het raam, de andere voor de deur.
static func _kraam(p: Vector2i, _zaad: int) -> Color:
	for q: Array in [[197, 40, 30, Palet.ROOD], [252, 2, 30, Palet.BLAUW]]:
		var x: int = p.x - q[0]
		var y: int = p.y - q[1]
		var half: int = q[2] / 2
		var rij: Array = q[3]
		if absi(x) > half + 4 or y < 0: continue
		if y >= 19 and y < 30:
			var uit := (29 - y) / 3
			if absi(x) > half + uit - 2: continue
			var baan := posmod(x + 60, 10) < 5
			if y == 19 and posmod(x + 60, 5) in [0, 4]: continue
			return (rij[1] if baan else Palet.WITHOUT[0]) if y > 21 else (rij[2] if baan else Palet.WITHOUT[2])
		if absi(x) > half: continue
		if y < 19 and absi(x) >= half - 1: return Palet.HOUT[4]
		if y >= 8 and y < 12:
			var k := posmod(x + 40, 6)
			if (y < 11 or k in [2, 3, 4]) and k > 0: return [Palet.ROOD[2], Palet.GEEL[2], Palet.LOOF[3]][posmod(floori((x + 40) / 6.0), 3)]
			if y < 11: return Palet.HOUT[5]
		if y >= 6 and y < 8: return Palet.HOUT[2]
		if y < 6: return Palet.HOUT[3] if posmod(x + 40, 6) else Palet.HOUT[4]
	return Color(0, 0, 0, 0)
