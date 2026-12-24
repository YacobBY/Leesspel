# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het dal van boven, als een gebreide lappendeken: waar elk plekje ligt, waar de beek, de paden en het spoor van steentjes lopen, en de lappen zelf.
## Alles in beeldpixels (270 x 360). De speelgoedjes die erop staan zitten in modellen.gd.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const RAND := 154                    ## rij van de einder: hier houdt het dal op

## waar een plekje op de deken staat (zijn voet)
const MARKT := Vector2(146, 262)
const HOOPJE := Vector2(184, 262)
const VIER := Vector2(228, 252)
const MOLEN := Vector2(240, 204)
const BEEK := Vector2(204, 292)
const PERRON := Vector2(114, 326)
const TUNNEL := Vector2(32, 298)
const WAGON := Vector2(48, 336)

const RIVIER := [[-6, 242], [24, 246], [54, 255], [86, 270], [120, 284], [162, 293], [204, 292], [240, 283], [280, 277]]
const PADEN := [
	[[168, 262], [186, 270], [206, 264], [228, 251]],                       # markt - viersprong
	[[228, 251], [240, 236], [250, 222], [246, 206]],                       # viersprong - molen
	[[228, 251], [252, 254], [280, 262]],                                   # naar zee
	[[228, 251], [220, 268], [208, 282]],                                   # viersprong - beek
	[[198, 303], [174, 314], [140, 322]],                                   # beek - perron
	[[-6, 216], [28, 224], [62, 238], [104, 256], [126, 262]]]               # het pad van heel ver, naar de markt
const RAILS := [
	[[280, 346], [210, 342], [150, 335], [104, 330], [72, 318], [48, 303], [36, 292]],
	[[104, 330], [80, 334], [48, 338], [-8, 340]]]
## het spoor van steentjes, per stap
const SPOOR := [
	[[4, 220], [28, 226], [62, 240], [104, 258], [122, 264]],
	[[166, 266], [186, 273], [206, 266], [221, 257]],
	[[226, 259], [219, 271], [209, 282]],
	[[197, 305], [174, 315], [146, 322]],
	[[96, 318], [74, 311], [54, 299], [42, 292]]]

## Zoveel pixels ligt een punt van een lijn af.
static func af(q: Vector2, lijn: Array) -> float:
	var d := 999.0
	for i in lijn.size() - 1:
		var a := Vector2(lijn[i][0], lijn[i][1])
		var b := Vector2(lijn[i + 1][0], lijn[i + 1][1])
		d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)))
	return d

## Een vloeiende lijn door de punten.
static func glad(punten: Array, stap := 4.0) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var p := Vector2(punten[i][0], punten[i][1])
		var voor := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var na := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(p, (voor - na) / 6.0, (na - voor) / 6.0)
	c.bake_interval = 1.0
	var uit: Array = []
	var n := maxi(1, int(c.get_baked_length() / stap))
	for i in n + 1:
		var q := c.sample_baked(c.get_baked_length() * i / n)
		uit.append([q.x, q.y])
	return uit

# ------------------------------------------------------------------ de lappen

const KOREN := [Color("#FBE6A4"), Color("#F6D98A"), Color("#EFCB73"), Color("#E3B962")]
const STRO := [Color("#FCEFC4"), Color("#F8E3A8"), Color("#F0D592"), Color("#E3C57F")]
const WEI := [Color("#CFE7A2"), Color("#BADA8E"), Color("#A8CD80"), Color("#93BC74")]
const GRAS := [Color("#B9DE9C"), Color("#A3CF8A"), Color("#90C07D"), Color("#7CAE73")]
const MUNT := [Color("#D5EDCF"), Color("#C0E0BC"), Color("#ACD2AB"), Color("#97C19C")]
const PAARS := [Color("#E6DAF0"), Color("#D6C6E6"), Color("#C5B2D9"), Color("#B09CC8")]
const ROOM := [Color("#FDF6E2"), Color("#F6EBCF"), Color("#EBDCBA"), Color("#DCCAA4")]

## Rijen lappen, van ver naar dichtbij steeds groter. Geeft [rij, kolom, diepte 0..1].
static func _lap(x: float, y: float) -> Vector2i:
	var t := clampf((y - RAND) / (360.0 - RAND), 0.0, 1.0)
	var golf := (Ruis.wolk(x, y, 34.0, 5) - 0.5) * 9.0 * (0.35 + t)
	var v := pow(clampf(t + golf / 206.0, 0.0, 1.2), 0.70) * 8.6
	var r := floori(v)
	var s := 0.55 + 0.75 * t
	var u := (x - 135.0 + (Ruis.wolk(x, y, 30.0, 9) - 0.5) * 12.0 * s) / s
	var breed := 44.0 + 16.0 * Ruis.punt(r, 2, 4)
	return Vector2i(r, floori((u + Ruis.punt(r, 1, 4) * 60.0) / breed))

static func _rij(l: Vector2i) -> Array:
	var k := Ruis.punt(l.x, l.y, 21)
	if l.x < 5 or l.x == 5 and k > 0.55: return [KOREN, KOREN, STRO, KOREN, WEI, STRO, GRAS, KOREN, MUNT, KOREN][int(k * 10.0) % 10]
	return [WEI, GRAS, MUNT, WEI, STRO, GRAS, KOREN, WEI, PAARS, GRAS][int(k * 10.0) % 10]

static func veld(x: int, y: int) -> Color:
	var l := _lap(x, y)
	var rij := _rij(l)
	var t := clampf((y - RAND) / 206.0, 0.0, 1.0)
	var soort := posmod(l.x * 3 + l.y * 5, 4)
	var toon := 1
	if soort < 2 or t < 0.12:                                   # tricot: rijen kleine v'tjes
		var tx := posmod(x + l.x, 6)
		var ty := posmod(y - absi(tx - 3) + (tx / 5), 4)
		toon = [2, 1, 0, 1][ty]
		if tx == 3 and ty != 2: toon = 2
		if tx == 0: toon = 2
	elif soort == 2:                                           # ribbels, schuin over de lap
		var q := posmod(x + y / 2 + l.y * 3, 5)
		toon = [0, 1, 1, 2, 2][q]
		if q == 4 and posmod(y, 3) == 0: toon = 1
	else:                                                      # gerstekorrel
		var q := posmod(x / 2 + y / 2, 2)
		toon = 0 if q == 0 and posmod(y, 2) == 0 else (2 if q == 1 and posmod(y, 2) == 1 else 1)
	var k: Color = rij[toon]
	# de naad: een donkere kier met lichte steken erover
	var rand := false
	for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		if _lap(x + d.x, y + d.y) != l: rand = true
	if rand: k = (rij[3] as Color).darkened(0.10)
	elif t > 0.10:
		var naast := false
		for d: Vector2i in [Vector2i(2, 0), Vector2i(-1, 0), Vector2i(0, 2), Vector2i(0, -1)]:
			if _lap(x + d.x, y + d.y) != l: naast = true
		if naast and posmod(x + y, 6) < 2: k = Color("#FFF9E8")
	# de deken bolt: licht op de rechterkant van elke golf
	var bol := Ruis.wolk(x + 5.0, y - 3.0, 40.0, 31) - Ruis.wolk(x - 5.0, y + 3.0, 40.0, 31)
	if bol > 0.10: k = k.lerp(Color("#FFF6D8"), 0.16)
	elif bol < -0.10: k = k.lerp(Color("#8E93C4"), 0.14)
	return k.lerp(Color("#EAF0EC"), 0.50 * pow(1.0 - t, 3.2))
