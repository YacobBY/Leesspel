# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het zand van de kruising, en waar het zand ophoudt en het koren begint (`zand`). Het koren zelf wordt aar voor aar getekend (`halmen`):
## de achtergrond en de losse pollen gebruiken dezelfde aren.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["zand", "koren"]        ## "koren" is de grond onder de halmen: er lopen geen beestjes overheen (leven_grond)
const O := Vector2i(135, 96)                      ## de pixel van voxel (0, 0, 0)
const EINDER := 119                               ## hier begint het veld

const MIDDEN := Vector2(138, 260)                 ## de kruising: midden en stralen in pixels
const STRAAL := Vector2(98, 61)
## De vier paden in pixels: [x, y, halve breedte]
const PADEN := [
	[[66, 243, 34], [20, 245, 36], [-30, 243, 37]],                              # naar de molen
	[[198, 226, 32], [236, 215, 38], [300, 211, 42]],                            # naar de beek
	[[138, 310, 36], [139, 350, 34], [140, 410, 36]],                            # naar de markt
	[[160, 214, 24], [180, 178, 19], [193, 150, 11], [190, 132, 6], [184, 118, 2]]]   # naar zee

const Z := [Color("#FFF4DC"), Color("#FBEACC"), Color("#F4DDB8"), Color("#E6C9A2"), Color("#CFAE90"), Color("#B69482")]
## rijp koren, van licht naar donker; de laatste drie zijn de halmen
const K := [Color("#FFF0B4"), Color("#FCDC85"), Color("#F3C660"), Color("#E3AC4C"), Color("#CB8F42"), Color("#AC7440"), Color("#8C5C42")]

## Kleine hoekjes zand waar iets ligt: het hoopje, de platte paal, het bord met de mijlpaal. [x, y, rx, ry]
const HOEKJES := [[92, 316, 34, 16], [52, 314, 30, 15], [84, 338, 40, 18], [216, 324, 48, 18], [190, 208, 34, 11]]

## Hoe ver een pixel van het zand ligt: onder nul = op het zand.
static func zand(x: float, y: float) -> float:
	var q := Vector2(x, y * 2.0)
	var d := (Vector2(x - MIDDEN.x, y - MIDDEN.y) / STRAAL).length()
	var uit := (d - 1.0) * 80.0
	for pad: Array in PADEN:
		for i in pad.size() - 1:
			var a := Vector2(pad[i][0], pad[i][1] * 2.0)
			var c := Vector2(pad[i + 1][0], pad[i + 1][1] * 2.0)
			var t := clampf((q - a).dot(c - a) / (c - a).length_squared(), 0.0, 1.0)
			uit = minf(uit, q.distance_to(a.lerp(c, t)) - lerpf(pad[i][2], pad[i + 1][2], t))
	for r: Array in HOEKJES: uit = minf(uit, (Vector2((x - r[0]) / r[2], (y - r[1]) / r[3]).length() - 1.0) * r[2])
	var grof := clampf((y - 130.0) / 60.0, 0.15, 1.0)
	return uit + (Ruis.wolk(x, y * 2.0, 17.0, 5) - 0.5) * 14.0 * grof

static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, soort: String) -> Color:
	if soort == "koren": return K[5]
	px += O
	var x := float(px.x)
	var y := float(px.y)
	var d := zand(x, y)
	var r := Ruis.wolk(x, y * 2.0, 26.0, 8)
	var i := 1
	if r > 0.63: i = 0
	elif r < 0.36: i = 2
	# naar de kant toe donkerder, en rechts en boven staat het koren in de zon: daar valt schaduw
	if d > -7.0 - 5.0 * Ruis.vlek(x, y * 2.0, 5.0, 3): i = maxi(i, 2)
	if zand(x + 9.0, y - 1.0) > 1.0 or zand(x + 4.0, y - 5.0) > 1.0: i = 3
	var s := Ruis.punt(px.x / 2, px.y, 12)
	if s < 0.018: i = 3 if i < 3 else 4
	elif s > 0.988: i = maxi(0, i - 1)
	return Z[i]

# ------------------------------------------------------------------ koren

## Zo hoog staat het koren op deze rij, in pixels.
static func hoog(y: float) -> int:
	return int(round(lerpf(3.0, 19.0, smoothstep(EINDER - 6.0, 196.0, y))))

## Licht en donker in banen over het veld, alsof de wind eroverheen strijkt. 0 = licht.
static func baan(x: float, y: float) -> float:
	return Ruis.wolk(x * 0.8 + y * 0.9, y * 2.4 - x * 0.5, 38.0, 6)

## Eén halm met een aar: zet(x, y, kleur). (x, y) is de voet; toon schuift lichter of donkerder; waai: px opzij aan de top.
static func halm(zet: Callable, x: int, y: int, h: int, toon: int, waai := 0, bleek := 0, kaal := 0) -> void:
	var k := func(i: int) -> Color: return K[clampi(i + toon - bleek, 0, 6)]
	if h < 6:                                       # ver weg: alleen een stipje licht op een stipje donker
		for j in h: zet.call(x, y - j, k.call(3 if j < h - 2 else 1))
		zet.call(x + 1, y - h + 2, k.call(2))
		return
	var aar := mini(7, maxi(3, h / 2 - 1))
	for j in range(kaal, h - aar):
		var s := int(round(waai * pow(float(j) / h, 2.0)))
		zet.call(x + s, y - j, k.call(5 if j < (h - aar) / 2 and kaal == 0 else 4))
	for j in aar:                                   # de korrels om en om, als een steek breiwerk
		var s := int(round(waai * pow(float(h - aar + j) / h, 2.0)))
		var top := j == aar - 1
		zet.call(x + s, y - (h - aar) - j, k.call(1 if j % 2 else 2))
		if not top:
			zet.call(x + s + (1 if j % 2 else -1), y - (h - aar) - j, k.call(1 if j % 2 else 3))
			if h > 12: zet.call(x + s + (-1 if j % 2 else 1), y - (h - aar) - j, k.call(3 if j % 2 else 2))
	if h > 12: zet.call(x + int(round(waai * 1.1)), y - h, k.call(0))

## Alle halmen in een stuk veld, van ver naar dichtbij: [x, y, hoog, toon, waai].
static func veld(vak: Rect2i, rand := 3.0) -> Array:
	var uit: Array = []
	var y := EINDER + 2
	var rij := 0
	while y < 384:
		var h := hoog(y)
		var stap := 4 if h > 12 else (3 if h > 5 else 2)
		var x := -4 + (stap / 2 if rij % 2 else 0)
		while x < 276:
			var bx := x + (Ruis.heel(x, y, 4) % 3 - 1 if h > 8 else 0)
			var by := y + (Ruis.heel(x, y, 9) % 3 - 1 if h > 8 else 0)
			if vak.has_point(Vector2i(bx, by)) and zand(bx, by) > rand:
				var l := baan(bx, by)
				var toon := -1 if l > 0.60 else (1 if l < 0.37 else 0)
				if Ruis.punt(bx, by, 2) < 0.12: toon += 1
				var hh := h + (Ruis.heel(bx, by, 3) % 5 - 2 if h > 12 else 0)
				uit.append([bx, by, hh, toon, 1 + int(Ruis.vlek(bx, by * 2.0, 30.0, 7) * 4.0) if h > 8 else 0])
			x += stap
		y += 4 if h > 12 else (3 if h > 8 else 2)
		rij += 1
	return uit
