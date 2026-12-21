# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de sneeuwtop: zachte sneeuw met ochtendlicht, een platgelopen pad, ijs, de zee van wolken onder de top en de
## slapende berg (zijn gezicht is een los ding: `berg` in modellen.gd).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["sneeuw", "pad", "ijs", "wolkenzee", "berg", "ruine"]
const LEEG := Color(0, 0, 0, 0)

## Sneeuw van licht naar schaduw: in de zon een tikje warm, in de schaduw blauw en wat lila.
const S := [Color("#FFFDF8"), Color("#F6F8FD"), Color("#E9EEF9"), Color("#D9E1F2"), Color("#C4CFE8"), Color("#A9B7DA")]
const BERG_X := 0                 ## het midden van de berg ligt op p.x = 0 (geef `schuif` mee)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"pad": return _pad(p, px, zaad)
		"ijs": return _ijs(px, zaad)
		"wolkenzee": return _wolken(p, zaad)
		"berg": return _berg(p, px.y, zaad)
		"ruine": return _ruine(p, px.y)
	return _sneeuw(px, zaad)

static func _sneeuw(px: Vector2i, zaad: int) -> Color:
	# brede golven van de wind, schuin over het veld, met een zachte overgang
	var u := px.x + px.y * 0.6
	var w := px.y * 2.3 - px.x * 0.2
	var v := Ruis.wolk(u, w, 52.0, zaad) + ((px.x + px.y) % 2) * 0.030
	var i := 0 if v > 0.60 else (1 if v > 0.40 else 2)
	if v < 0.21: i = 3
	# een enkele schittering
	var h := Ruis.heel(px.x, px.y, zaad + 3)
	if h % 420 == 0: return S[0] if i > 0 else S[3]
	return S[i]

static func _pad(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(px.x, px.y * 2.0, 22.0, zaad) + ((px.x + px.y) % 2) * 0.03
	var i := 2 if v > 0.62 else (3 if v > 0.27 else 4)
	if Ruis.punt(p.x >> 1, p.y >> 1, zaad + 1) > 0.965: i += 1 if i < 4 else -1
	return S[i]

static func _ijs(px: Vector2i, zaad: int) -> Color:
	var y := px.y * 2.0
	# een barst is de plek waar de ruis door de helft gaat
	if Ruis.vlek(px.x, y, 30.0, zaad + 6) > 0.52:
		var a := Ruis.vlek(px.x, y, 64.0, zaad + 5) > 0.5
		if a != (Ruis.vlek(px.x, y + 2.0, 64.0, zaad + 5) > 0.5) or a != (Ruis.vlek(px.x + 1.0, y, 64.0, zaad + 5) > 0.5): return Color("#F2FBFD")
	var v := Ruis.vlek(px.x, y, 44.0, zaad)
	var i := 1 if v > 0.60 else (2 if v > 0.28 else 3)
	var g := posmod(px.x + px.y * 2 + int(Ruis.vlek(px.x, px.y, 60.0, zaad + 2) * 30.0), 120)
	if g < 11 or (g > 15 and g < 19): i = maxi(0, i - 1)
	return Palet.WATER[i].lerp(Color("#CFE0F6"), 0.30)

## Een zee van wolken in vier lagen: elke laag een rij bollen met een lichte rand, naar voren toe groter en meer in de schaduw.
static func _wolken(p: Vector2i, zaad: int) -> Color:
	# [voet, straal, rand, vlak, schaduw]
	var lagen := [
		[-6.0, 21.0, Color("#EDE6F5"), Color("#CFCDEB"), Color("#BFC3E6")],
		[6.0, 16.0, Color("#FFF3EE"), Color("#EBDAEC"), Color("#D8D0EC")],
		[19.0, 11.0, Color("#FFFBF4"), Color("#FBE6E2"), Color("#F0D9E4")]]
	for r in lagen.size():
		var maat: float = lagen[r][1]
		var stap := maat * 1.7
		var c0 := floori(p.x / stap)
		var top: float = lagen[r][0]
		var licht := -9.0
		for c in range(c0 - 1, c0 + 3):
			var h := Ruis.heel(c, r * 7, zaad)
			var straal := maat * (0.70 + (h % 7) * 0.08)
			var mx := (c + (h >> 4) % 10 * 0.05) * stap
			# elke wolk is een grote bol met een kleinere ernaast
			for q: Vector2 in [Vector2(mx, straal), Vector2(mx + straal * 0.95, straal * 0.58), Vector2(mx - straal * 0.85, straal * 0.42)]:
				var dx := (p.x - q.x) / q.y
				if absf(dx) >= 1.0: continue
				var hoog: float = lagen[r][0] + q.y * 0.82 * sqrt(1.0 - dx * dx)
				if p.y < hoog:
					# de rand is licht, en rechts wat breder: daar staat de zon
					licht = maxf(licht, 2.6 + dx * 2.0 - (hoog - p.y))
				top = maxf(top, hoog)
		if p.y >= top: continue
		if licht > 0.0: return lagen[r][2]
		return lagen[r][4] if p.y < float(lagen[r][0]) + maat * 0.16 + (p.x + p.y) % 2 * 1.5 else lagen[r][3]
	return LEEG

## De slapende berg: een ronde bult met een dikke muts van sneeuw. Midden op p.x = 0.
static func _berg(p: Vector2i, hoog: int, zaad: int) -> Color:
	var a := absf(p.x)
	var top := hoog - 1.0 - (a * a / (a + 15.0)) * (1.30 if p.x < 0 else 1.42) + (Ruis.vlek(p.x, 5.0, 9.0, zaad) - 0.5) * 4.0 * clampf(a / 12.0, 0.0, 1.0)
	# een lagere schouder links en rechts
	top = maxf(top, hoog * 0.46 - absf(p.x + 50.0) * 0.7 + (Ruis.vlek(p.x, 9.0, 8.0, zaad) - 0.5) * 4.0)
	top = maxf(top, hoog * 0.52 - absf(p.x - 47.0) * 0.9 + (Ruis.vlek(p.x, 19.0, 8.0, zaad) - 0.5) * 4.0)
	if p.y >= top: return LEEG
	var licht := p.x > 6.0 - (hoog - p.y) * 0.10 + (Ruis.vlek(p.y, 3.0, 10.0, zaad) - 0.5) * 7.0
	# de sneeuw druipt in tongen naar beneden
	var grens := hoog * 0.62 - 5.0 * absf(sin(p.x * 0.125 + 0.7)) - 3.0 * Ruis.vlek(p.x, 1.0, 7.0, zaad + 1) + a * 0.05
	if p.y > grens:
		if p.y < grens + 2.0: return Color("#D3D3EE")
		if licht: return Color("#FFF6EC") if top - p.y > 2.0 else Color("#FFFDF6")
		return Color("#E9E4F4") if (top - p.y > 3.0) else Color("#F6F0F8")
	var rib := fposmod(a * 0.8 + p.y * 0.55 + Ruis.vlek(p.x, p.y, 14.0, zaad + 2) * 12.0, 30.0)
	var rij := [Color("#E6D8EE"), Color("#D8C9E8"), Color("#C7B9DE"), Color("#B8ABD4")]
	return rij[(0 if rib > 9.0 else 1) if licht else (1 if rib > 9.0 else 2)]

## De torens van de ruine, heel klein, die net boven de wolken uit steken. Midden op p.x = 0.
static func _ruine(p: Vector2i, _hoog: int) -> Color:
	var t := ["......r.........", "......rrr.......", "......rr........", "......a.........", "....a.a.........", "....aaa.....a...", "....abb.....aa..", "....abb..a..ab..", "....akb..aa.ab..", "a...abb.aab.ab..", "aa.aabbaabbaab..", "abbaabbabbbbab..", "abbaabbabkbbab..", "abbaabbabkbbab..", "abbaabbabbbbab.."]
	var rij: int = t.size() - 1 - p.y / 1
	var x := p.x + 8
	if rij < 0 or rij >= t.size() or x < 0 or x >= (t[rij] as String).length(): return LEEG
	match t[rij][x]:
		"r": return Palet.ROOD[2]
		"a": return Color("#A88DB4")
		"b": return Color("#C4A9C4")
		"k": return Color("#8A72A0")
	return LEEG
