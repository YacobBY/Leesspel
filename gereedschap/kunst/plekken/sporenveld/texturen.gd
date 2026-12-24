# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van het veld: sneeuw bij dag en bij nacht (alleen in de kring van de lantaarn wit), ijs, golvende heuvels en de huizen van de markt.
## De nachtkleuren zijn lichter dan je ze ziet: avond.png gaat in het spel nog door de nacht heen (avondlicht.gd, NACHT).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["sneeuw", "nachtsneeuw", "ijs", "nachtijs", "wal", "nachtwal", "heuvel", "nachtheuvel", "markt", "nachtmarkt"]
const LEEG := Color(0, 0, 0, 0)
const S := [Color("#FFFDF8"), Color("#F8F6FA"), Color("#EDEDF8"), Color("#DDE1F3"), Color("#C6CDE8"), Color("#ABB5DA")]
## het donkere veld, van licht naar donker
const N := [Color("#B4BBDD"), Color("#9FA6CD"), Color("#8E95C0"), Color("#8086B3"), Color("#7077A5"), Color("#626896")]
## de kring van de lantaarn: midden en stralen in pixels
const KRING := Vector2(118, 250)
const STRAAL := Vector2(86, 52)

## 0 = midden van de lichtkring, 1 = de rand.
static func kring(px: Vector2) -> float:
	var d := (px - KRING) / STRAAL
	return d.length() + (Ruis.wolk(px.x, px.y * 1.8, 15.0, 41) - 0.5) * 0.12

const O := Vector2i(135, 96)          ## de pixel van voxel (0, 0, 0): van daaraf telt een textuur op de grond

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort.ends_with("sneeuw") or soort.ends_with("ijs") or soort.ends_with("wal"): px += O
	match soort:
		"sneeuw": return _sneeuw(px, zaad)
		"nachtsneeuw": return _nacht(px, zaad)
		"ijs": return _ijs(px, zaad, false)
		"nachtijs": return _ijs(px, zaad, true)
		"wal": return S[3] if Ruis.wolk(px.x, px.y * 2.0, 9.0, zaad) > 0.45 else S[4]
		"nachtwal":
			var a := kring(px) < 1.0
			var h := Ruis.wolk(px.x, px.y * 2.0, 9.0, zaad) > 0.45
			return (S[3] if h else S[4]) if a else (N[1] if h else N[0])
		"heuvel": return _heuvel(p, px.y, zaad, [S[1], S[2], S[3], S[4]])
		"nachtheuvel": return _heuvel(p, px.y, zaad, [Color("#8389BA"), Color("#767CAE"), Color("#6A70A2"), Color("#5E6496")])
		"markt": return _markt(p, zaad, false)
		"nachtmarkt": return _markt(p, zaad, true)
	return S[1]

## Lange, lage golven van de wind; hoe dichterbij, hoe breder.
static func _golf(px: Vector2i, zaad: int) -> float:
	var ver := clampf((px.y - 150) / 200.0, 0.05, 1.0)
	var m := lerpf(26.0, 60.0, ver)
	return Ruis.wolk(px.x + px.y * 0.7, px.y * lerpf(4.4, 2.6, ver) - px.x * 0.25, m, zaad) + ((px.x + px.y) % 2) * 0.026

static func _sneeuw(px: Vector2i, zaad: int) -> Color:
	var v := _golf(px, zaad)
	var i := 0 if v > 0.58 else (1 if v > 0.44 else (2 if v > 0.28 else 3))
	if Ruis.heel(px.x, px.y, zaad + 3) % 430 == 0: return S[0] if i > 0 else S[3]
	return S[i]

static func _nacht(px: Vector2i, zaad: int) -> Color:
	var d := kring(px)
	var om := (px.x + px.y) % 2
	if d < 0.93 or (d < 1.0 and om == 0):
		var w := _golf(px, zaad)
		return S[0] if w > 0.46 else (S[1] if w > 0.30 else S[2])
	var v := _golf(px, zaad)
	var i := 1 if v > 0.66 else (2 if v > 0.40 else 3)
	if d < 1.07 or (d < 1.16 and om == 0): i = maxi(0, i - 1)                       # een zachte rand om de kring
	if Ruis.heel(px.x, px.y, zaad + 3) % 260 == 0: return N[0]
	return N[i]

static func _ijs(px: Vector2i, zaad: int, nacht: bool) -> Color:
	var y := px.y * 2.0
	var rij: Array = [Color("#E4F4F8"), Color("#C8E4F1"), Color("#B2D4EA"), Color("#9EC2E0"), Color("#F6FCFE")]
	if nacht: rij = [Color("#93B4D8"), Color("#7898C6"), Color("#6886B8"), Color("#5A77AB"), Color("#BFD8EE")]
	if absf(Ruis.wolk(px.x * 1.3, y, 30.0, zaad + 6) - 0.5) < 0.008: return rij[4]        # een barst
	# schuine glans, zoals op een ruit
	var g := fposmod(px.x + px.y * 1.0 + Ruis.vlek(px.x, y, 20.0, zaad) * 9.0, 74.0)
	if g < 7.0 or (g > 11.0 and g < 13.0): return rij[0]
	var v := Ruis.wolk(px.x, y, 24.0, zaad)
	return rij[1] if v > 0.56 else (rij[2] if v > 0.30 else rij[3])

static func _heuvel(p: Vector2i, hoog: int, zaad: int, rij: Array) -> Color:
	var top := hoog * (0.48 + 0.52 * Ruis.wolk(p.x, 7.0, 44.0, zaad))
	if p.y >= top: return LEEG
	var af := top - p.y
	if af < 1.5: return rij[0]
	return rij[1] if af < 4.0 + 5.0 * Ruis.vlek(p.x, p.y * 2.0, 11.0, zaad) else (rij[2] if af < 11.0 else rij[3])

## Daken met sneeuw en lichte ramen, heel klein.
static func _markt(p: Vector2i, zaad: int, nacht: bool) -> Color:
	var c := floori(p.x / 9.0)
	var x := posmod(p.x, 9)
	var h := 4 + Ruis.heel(c, 1, zaad) % 4
	var muur: Color = [Color("#D7C3DC"), Color("#E6CDCB"), Color("#C6CBE6")][Ruis.heel(c, 2, zaad) % 3]
	var dak := S[1]
	if nacht:
		muur = [Color("#67608F"), Color("#6E6494"), Color("#5F6699")][Ruis.heel(c, 2, zaad) % 3]
		dak = Color("#A3AAD2")
	if x == 8: return LEEG
	if p.y < h:
		if (x == 2 or x == 5) and p.y in [h - 2, h - 3] and Ruis.heel(c, x, zaad + 5) % 5 != 0: return (Palet.LICHT if x == 2 else Palet.LICHT_D) if nacht else Color("#8C86B0")
		return muur
	var r := p.y - h
	if x >= r and x < 8 - r and r < 4: return dak
	return LEEG
