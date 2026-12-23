# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lagen achter de deurtjes: de lucht, de heuvels ver weg, en de berg. Van de berg is een stuk van 30 deuren (B pixels) getekend dat rondloopt; EIND pixels
## breed zijn de uiteinden, waar hij in de beek zakt. Een kolom heet hier `w`: zoveel pixels vanaf het begin van deur 1.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Bouw := preload("res://kern/plekbouw.gd")

const B := 420
const H := 230
const EIND := 160
const LANG := 1386                        ## 99 deuren van 14
const DEUR := H - 62                      ## op deze rij staan de deuren
const KANT := H - 36                      ## hier houdt de wal op en begint het pad
const PAD := H - 9
const ONDER := [Color("#D9B48C"), Color("#C99F79"), Color("#B58A69"), Color("#9C735A"), Color("#805D4E")]

static func lucht() -> Image:
	var v := Bouw.new()
	v.id = "stokken"
	v.zaad = 4
	v.maat(270, 341, Vector2i(135, 96))
	v.lucht("dag", 300, {"zon": Vector2i(206, 96), "wolken": 5})
	var img: Image = v._naar_image()
	img.fill_rect(Rect2i(0, 300, 270, 41), img.get_pixel(3, 298))
	return img

static func ver() -> Image:
	var v := Bouw.new()
	v.id = "stokken"
	v.zaad = 9
	v.maat(480, 200, Vector2i(135, 96))
	v.verte("bergen/groen", 74, 40, {"nevel": 0.5, "zaad": 3})
	v.verte("heuvels/ver", 84, 22, {"nevel": 0.4, "zaad": 6})
	v.verte("heuvels/velden", 104, 26, {"nevel": 0.28, "zaad": 2, "schuif": 60})
	v.verte("veld", 200, 82, {"nevel": 0.2})
	v.verte("bos", 120, 18, {"nevel": 0.2, "zaad": 5})
	var img: Image = v._naar_image()
	for y in 200: for x in 480: if v._laag[y * 480 + x] != Bouw.VERTE: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return img

## Vloeiende ruis die na B kolommen rondloopt; B moet door mx deelbaar zijn.
static func rond(x: float, y: float, mx: int, my: float, zaad: int) -> float:
	var n := B / mx
	var fx := x / mx
	var fy := y / my
	var ix := floori(fx)
	var iy := floori(fy)
	fx = smoothstep(0.0, 1.0, fx - ix)
	fy = smoothstep(0.0, 1.0, fy - iy)
	return lerpf(lerpf(Ruis.punt(posmod(ix, n), iy, zaad), Ruis.punt(posmod(ix + 1, n), iy, zaad), fx),
		lerpf(Ruis.punt(posmod(ix, n), iy + 1, zaad), Ruis.punt(posmod(ix + 1, n), iy + 1, zaad), fx), fy)

static func golf(x: float, y: float, mx: int, my: float, zaad: int) -> float:
	return rond(x, y, mx, my, zaad) * 0.68 + rond(x, y, mx / 2, my * 0.45, zaad + 31) * 0.32

## Zoveel pixels voorbij de laatste (of voor de eerste) deur; 0 = tussen de deuren.
static func _voorbij(w: int) -> float: return maxf(0.0, maxf(-w, w - LANG))

static func _zak(w: int) -> float: return smoothstep(6.0, 74.0, _voorbij(w))

static func _kruin(w: int) -> float:
	var hoog := 34.0 + 26.0 * golf(w, 0.0, 70, 9.0, 3) + 5.0 * rond(w, 40.0, 14, 9.0, 8)
	return lerpf(hoog + 54.0, H - 30.0, _zak(w))

static func _gras(w: int, y: int, rij: Array, diep := 0.0) -> Color:
	var v := golf(w + y * 0.5, y * 1.7, 30, 22.0, 11) + float((w + y) % 2) * 0.05 - diep
	var i := 1 if v > 0.68 else 2 if v > 0.42 else 3 if v > 0.2 else 4
	var spriet := Ruis.punt(posmod(w, B), y / 2, 15)
	if spriet < 0.03: i -= 1
	elif spriet > 0.965: i += 1
	return rij[clampi(i, 0, rij.size() - 1)]

## De kleur van een punt van de berg, of null.
static func _punt(w: int, y: int) -> Variant:
	var kruin := _kruin(w)
	var zak := _zak(w)
	var ver_weg := _voorbij(w)
	if y >= KANT - 6 and ver_weg > 70.0 + 5.0 * rond(w, y, 14, 7.0, 77) + (H - y) * 0.35:           # de beek
		var in_ := ver_weg - 70.0 - (H - y) * 0.35
		if y < KANT + 2 + 2.0 * rond(w, 3.0, 14, 5.0, 5): return _gras(w, y, Palet.GRAS, 0.1) if y >= KANT - 4 + 3.0 * rond(w, 9.0, 14, 5.0, 6) else null
		if in_ < 5.0: return Palet.ZAND[3] if in_ < 3.0 else Palet.WATER[0]
		var g := golf(w * 0.7 + y, y * 3.0, 30, 9.0, 21)
		return Palet.WATER[1] if g > 0.74 else Palet.WATER[2] if g > 0.55 else Palet.WATER[3] if g > 0.3 else Palet.WATER[4]
	if y < kruin - (2.0 if w % 3 == 0 else 0.0) * rond(w, 9.0, 7, 5.0, 12): return null
	if y < kruin + 1.0: return Palet.GRAS[5]
	if y < kruin + 4.0: return Palet.GRAS[0 if y < kruin + 2.5 else 1]
	var wal := lerpf(DEUR + 6.0, KANT + 1.0, zak) + 2.0 * rond(w, 2.0, 14, 5.0, 31)
	if y < DEUR - 1 or zak > 0.35 and y < wal: return _gras(w, y, Palet.GRAS, 0.22 * smoothstep(DEUR - 40.0, DEUR - 2.0, y) * (1.0 - zak))
	if y < wal - 2.0: return Palet.ZAND[2 if golf(w, y * 2.0, 14, 6.0, 41) > 0.45 else 3] if y > DEUR else Palet.ZAND[4]      # de stoep voor de deuren
	if y < wal: return Palet.GRAS[1 if (w + y) % 3 else 0]
	if y < KANT:                                                                                                          # de wal, met wortels en stenen
		var lagen := y - wal
		if lagen < 3.0 and rond(w, 7.0, 7, 5.0, 43) > 0.4: return Palet.GRAS[4]
		if rond(w + y, y, 14, 30.0, 44) > 0.86: return ONDER[4]
		if rond(w, y, 7, 5.0, 45) > 0.9: return Palet.STEEN[2]
		return ONDER[clampi(1 + int(lagen / 8.0) + int(golf(w, y * 2.0, 30, 9.0, 46) < 0.4), 0, 4)]
	if y < KANT + 2: return Palet.GRAS[5] if rond(w, y, 7, 3.0, 47) > 0.35 else ONDER[4]
	var rand_ := 3.0 * golf(w, 1.0, 30, 9.0, 51)
	if y < KANT + 4 + rand_ or y > PAD - 3 + rand_: return _gras(w, y, Palet.GRAS)
	var z := golf(w, y * 2.2, 42, 14.0, 53)
	if Ruis.punt(posmod(w, B), y, 54) > 0.985: return Palet.ZAND[4]
	return Palet.ZAND[1 if z > 0.62 else 2 if z > 0.34 else 3]

const PLANTEN := [["loofboom", 62, {"zaad": 3, "maat": 0.72}], ["berk", 205, {"zaad": 2, "maat": 0.8}], ["loofboom", 330, {"zaad": 7, "maat": 0.62}], ["struik", 140, {}], ["struik", 268, {}],
	["bloempol", 24, {}], ["paddenstoel", 176, {}], ["bloempol", 296, {}], ["varen", 392, {}]]
const OEVER := [["berk", -34, {"zaad": 5, "maat": 0.8}, 0], ["lisdodde", -88, {}, KANT + 7], ["struik", LANG + 40, {}, 0], ["riet", LANG + 92, {}, KANT + 7], ["lisdodde", LANG + 122, {}, KANT + 3]]

## Drie stukken naast elkaar: wat rondloopt (kolom 0 tot B), het linker en het rechter uiteinde.
static func berg() -> Image:
	var uit := Image.create_empty(B + 2 * EIND, H, false, Image.FORMAT_RGBA8)
	for q: Array in [[0, B, 0], [-EIND, EIND, B], [LANG, EIND, B + EIND]]:
		var deel := Image.create_empty(q[1], H, false, Image.FORMAT_RGBA8)
		for x: int in q[1]:
			for y in H:
				var k = _punt(q[0] + x, y)
				if k != null: deel.set_pixel(x, y, k)
		for ronde: int in [-1, 0, 1, 2, 3, 4]:                        # wat er over de naad steekt staat aan de andere kant ook
			for p: Array in PLANTEN: _plant(deel, p, ronde * B + p[1], q[0])
		if q[1] == EIND: for p: Array in OEVER: _plant(deel, p, p[1], q[0], p[3])
		uit.blit_rect(deel, Rect2i(0, 0, q[1], H), Vector2i(q[2], 0))
	return uit

static func _plant(op: Image, wat: Array, w: int, van: int, voet := 0) -> void:
	if voet == 0:
		if wat.size() == 3 and _voorbij(w) > 16.0: return
		voet = roundi(_kruin(w)) + 6
	var p := Art.bak(Art.model(wat[0], wat[2]))
	op.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(w - van + p.dx, voet + p.dy))
