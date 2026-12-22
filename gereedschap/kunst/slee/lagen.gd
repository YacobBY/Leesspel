# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lagen achter en onder de slee: de lucht, het dal heel ver beneden, en de helling.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Bouw := preload("res://kern/plekbouw.gd")

const S := [Color("#FFFDF8"), Color("#F6F8FD"), Color("#E9EEF9"), Color("#D9E1F2"), Color("#C4CFE8"), Color("#A9B7DA")]
const LILA := Color("#C9C6E4")
const GRIJS := [Color("#AEBACB"), Color("#BAC4D2"), Color("#C6CED9"), Color("#D2D7DF"), Color("#DEDFE3"), Color("#E8E5E3"), Color("#F1EAE0")]
const B := 256
const H := 340
const HD := 170
const BAAN := 54                          ## op deze rij ligt het midden van de baan

# ------------------------------------------------------------------ lucht

static func _wis(v: Bouw, breed: int, hoog: int) -> void:
	v.maat(breed, hoog, Vector2i(135, 96))

static func luchten() -> Image:
	var uit := Image.create_empty(1215, 330, false, Image.FORMAT_RGBA8)
	for i in 3:
		var v := Bouw.new()
		v.id = "slee"
		v.zaad = 5
		v.avond = i == 1
		_wis(v, 405, 330)
		if i == 0:
			v.lucht(GRIJS, 300)
			for q: Array in [[60, 46, 150, 2], [250, 34, 190, 4], [390, 62, 130, 6], [150, 84, 210, 7], [330, 104, 170, 9], [30, 118, 160, 11]]: _dek(v, q[0], q[1], q[2], q[3])
		elif i == 1:
			v.lucht("avond", 300, {"maan": Vector2i(300, 40)})
		else:
			v.lucht("winter", 300, {"zon": Vector2i(286, 44), "wolken": 4})
		var img: Image = v._naar_image()
		img.fill_rect(Rect2i(0, 300, 405, 30), img.get_pixel(3, 298))
		uit.blit_rect(img, Rect2i(0, 0, 405, 330), Vector2i(405 * i, 0))
	return uit

## Een effen wolkendek: brede platte vegen, een tint lichter boven en donkerder onder.
static func _dek(v: Bouw, x: int, y: int, breed: int, z: int) -> void:
	for px in range(x - breed / 2, x + breed / 2):
		var t := absf(px - x) / (breed / 2.0)
		var dik := (1.0 - t * t) * 9.0 * (0.6 + 0.7 * Ruis.vlek(px, z * 9.0, 22.0, z))
		for j in range(-int(dik), int(dik * 0.45) + 1):
			if (absf(j) > dik - 2.0) and (px + j) % 2: continue
			v.punt(px, y + j, GRIJS[4] if j < dik * 0.1 else GRIJS[1], 0.55)

# ------------------------------------------------------------------ het dal

## Van dichtbij naar ver: velden, het dorp met de toren, de molen op zijn heuvel, bos, zee met de vuurtoren. Alles klein en in de nevel.
static func dalen() -> Image:
	var uit := Image.create_empty(640, HD * 3, false, Image.FORMAT_RGBA8)
	for i in 3:
		Jaar.zet(["herfst", "winter", "winter"][i], "")
		var v := Bouw.new()
		v.id = "slee"
		v.zaad = 3
		v.avond = i == 1
		_wis(v, 640, HD)
		var nk: Color = [Color("#D8DADF"), Color("#9C82BA"), Color("#E4EDF6")][i]
		v.verte("bergen/hoog", 80, 62, {"nevel": 0.62, "nevelkleur": nk, "zaad": 7, "schuif": 60})
		v.verte("bergen/groen", 84, 26, {"nevel": 0.62, "nevelkleur": nk, "zaad": 3, "schuif": 10})
		v.verte("zee/zeilen", 84, 12, {"nevel": 0.45, "nevelkleur": nk})
		v.verte("heuvels/ver", 90, 20, {"nevel": 0.50, "nevelkleur": nk, "zaad": 4})
		v.verte("bos/ver", 96, 10, {"nevel": 0.42, "nevelkleur": nk, "zaad": 8})
		v.verte("heuvels/velden", 124, 34, {"nevel": 0.30, "nevelkleur": nk, "zaad": 6, "schuif": 40})
		v.verte("huizen/toren", 124, 24, {"nevel": 0.16, "nevelkleur": nk, "zaad": 5, "schuif": -40})
		v.verte("bos", 132, 13, {"nevel": 0.24, "nevelkleur": nk, "zaad": 9})
		v.verte("veld/akker", 170, 40, {"nevel": 0.22, "nevelkleur": nk})
		v.verte("bos", 146, 14, {"nevel": 0.18, "nevelkleur": nk, "zaad": 12, "schuif": 30})
		v.verte("bos/den", 170, 20, {"nevel": 0.20, "nevelkleur": nk, "zaad": 13})
		var img: Image = v._naar_image()
		_molen(img, 150, 112, nk, i)
		_molen(img, 512, 100, nk, i, true)
		for y in HD:
			for x in 640:                                          # boven leeg: daar is de lucht
				if v._laag[y * 640 + x] != Bouw.VERTE: img.set_pixel(x, y, Color(0, 0, 0, 0))
		for y in range(HD - 46, HD):                                    # de voet van de berg ligt in de mist
			for x in 640:
				var f := (y - HD + 46) / 46.0
				var trap := floorf(f * 6.0 + (0.5 if (x + y) % 2 else 0.0)) / 6.0
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(nk, minf(1.0, trap)))
		uit.blit_rect(img, Rect2i(0, 0, 640, HD), Vector2i(0, HD * i))
	Jaar.zet("", "")
	return uit

# ------------------------------------------------------------------ wat er onder het dal ligt: de voet van de berg

const BV := 256
const HV := 64
## Drie rijen dennen in de mist, van ver naar dichtbij, onder elkaar; per lucht (grijs, avond, winter) naast elkaar. Elke rij loopt links en rechts door, en het spel
## vult eronder op met de kleur van haar onderste rij. Zo is er onder het meer nooit een kaal vlak.
static func voeten() -> Image:
	var uit := Image.create_empty(BV * 3, HV * 3, false, Image.FORMAT_RGBA8)
	for i in 3:
		var nk: Color = [Color("#D8DADF"), Color("#9C82BA"), Color("#E4EDF6")][i]
		for r in 3:
			var mist: float = [0.74, 0.54, 0.34][r]
			var groen: Array = [[Color("#8FA79C"), Color("#6F8A84"), Color("#58726F")], [Color("#8C83C4"), Color("#6D66A8"), Color("#565091")], [Color("#8FB4A8"), Color("#6C958E"), Color("#547A78")]][i]
			var wit: Color = [Color("#E9E7E2"), Color("#C9C2F0"), Color("#FFFFFF")][i]
			var n: int = [15, 11, 8][r]
			for ronde in 2:                                       # eerst de achterste bomen, dan die ertussen
				for j in n:
					var x: float = (j + 0.5 * ronde + 0.3 * Ruis.punt(j, r, 5 + ronde)) * BV / n
					_dennetje(uit, Vector2i(BV * i, HV * r), x, 10.0 + 9.0 * Ruis.punt(j, r, 11 + ronde) + 6.0 * ronde, [20.0, 27.0, 36.0][r], groen, wit, nk, mist)
			for y in range(HV - 26, HV):                              # de voet verdwijnt in de mist, met een golvende rand
				for x in BV:
					var f := clampf((y - HV + 26 + 5.0 * sin(x * TAU / 64.0 + r)) / 22.0, 0.0, 1.0)
					var trap := floorf(f * 5.0 + (0.5 if (x + y) % 2 else 0.0)) / 5.0
					var kl := nk.lerp(groen[1], (1.0 - mist) * 0.35)
					var p := Vector2i(BV * i + x, HV * r + y)
					var was := uit.get_pixelv(p)
					uit.set_pixelv(p, kl if was.a == 0.0 and f > 0.35 else was.lerp(kl, minf(1.0, trap)) if was.a > 0.0 else was)
			var vol: Color = nk.lerp(groen[1], (1.0 - mist) * 0.35)
			for x in BV: for y in range(HV - 4, HV): uit.set_pixel(BV * i + x, HV * r + y, vol)
	return uit

static func _dennetje(img: Image, hoek: Vector2i, x0: float, top: float, hoog: float, groen: Array, wit: Color, nk: Color, mist: float) -> void:
	for y in int(hoog + 14.0):
		var deel := fmod(y, hoog / 3.4) / (hoog / 3.4)
		var half := (1.0 + y * 0.30) * (0.55 + 0.45 * deel)
		for x in range(-int(half), int(half) + 1):
			var py := int(top) + y
			if py < 0 or py >= HV: continue
			var k: Color = groen[0 if x > half * 0.25 else 1 if x > -half * 0.4 else 2]
			if deel < 0.30 and x > -half * 0.5: k = k.lerp(wit, 0.75)
			img.set_pixel(hoek.x + posmod(int(x0) + x, BV), hoek.y + py, k.lerp(nk, mist))

## De molen (of de vuurtoren) in het klein.
static func _molen(img: Image, x0: int, voet: int, nk: Color, i: int, toren := false) -> void:
	var z := func(x: int, y: int, k: Color, n := 0.16) -> void:
		if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height(): img.set_pixel(x, y, k.lerp(nk, n))
	var don := 0.45 if i == 1 else 1.0
	for y in 26:
		var b := 5.5 - y * 0.12 if not toren else 3.4 - y * 0.05
		for x in range(-int(b), int(b) + 1):
			var k: Color = Palet.BAKSTEEN[1 if x > 0 else 2] if y < 10 else Palet.PLEISTER[1 if x > 0 else 3]
			if toren: k = (Palet.ROOD[2] if (y / 5) % 2 else Palet.WITHOUT[0]) if x > -2 else (Palet.ROOD[3] if (y / 5) % 2 else Palet.WITHOUT[2])
			if y > 21: k = Palet.DAKPAN[2] if i == 0 else S[0 if x > 0 else 2]
			if toren and y in [20, 21]: k = Palet.LICHT
			z.call(x0 + x, voet - y, Color(k.r * don, k.g * don, minf(1.0, k.b * (don + 0.2))) if k != Palet.LICHT else k, 0.0 if k == Palet.LICHT else 0.16)
	if toren: return
	for a in 4:
		var r := Vector2.from_angle(a * PI / 2.0 + 0.45)
		for j in range(2, 15):
			var q := Vector2(x0 + 1, voet - 20) + r * j
			z.call(int(q.x), int(q.y), Palet.HOUT[4] if i != 1 else Palet.GROT[3], 0.1)
			var n := q + r.orthogonal() * 1.4
			if j > 4: z.call(int(n.x), int(n.y), Palet.WITHOUT[1] if i != 1 else Palet.LILA[3], 0.1)
	for q in [[2, 6], [2, 7]]: z.call(x0 + q[0], voet - q[1], Palet.LICHT, 0.0)

# ------------------------------------------------------------------ de helling

## Vloeiende ruis die na B pixels rondloopt; cel (mx, my) in pixels, B moet door mx deelbaar zijn.
static func rond(x: float, y: float, mx: int, my: float, zaad: int) -> float:
	var n := B / mx
	var fx := x / mx
	var fy := y / my
	var ix := floori(fx)
	var iy := floori(fy)
	fx -= ix
	fy -= iy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := Ruis.punt(posmod(ix, n), iy, zaad)
	var b := Ruis.punt(posmod(ix + 1, n), iy, zaad)
	var c := Ruis.punt(posmod(ix, n), iy + 1, zaad)
	var d := Ruis.punt(posmod(ix + 1, n), iy + 1, zaad)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)

static func golf(x: float, y: float, mx: int, my: float, zaad: int) -> float:
	return rond(x, y, mx, my, zaad) * 0.68 + rond(x, y, mx / 2, my * 0.45, zaad + 31) * 0.32

## De achterrand van de baan: daar begint de sneeuw, met bultjes.
static func _top(x: int, zaad: int) -> float:
	return 3.0 + 6.0 * golf(x, 3.0, 32, 9.0, zaad) - 3.0 * float(rond(x, 60.0, 16, 9.0, zaad + 4) > 0.72)

static func hellingen() -> Image:
	var uit := Image.create_empty(B * 3, H, false, Image.FORMAT_RGBA8)
	for x in B:
		for y in H:
			var wit = _sneeuw(x, y)
			var rijp = _rijp(x, y)
			if wit != null: uit.set_pixel(x, y, wit)
			if rijp != null: uit.set_pixel(B * 2 + x, y, rijp)
			# de overgang: de sneeuw houdt op in tongen, onderaan (vooraan) eerder
			var t := float(x) / B
			var r := golf(x, y, 32, 14.0, 90) * 0.7 + rond(x, y, 8, 4.0, 91) * 0.3
			var over: Variant = rijp if r < smoothstep(0.02, 0.98, t) * 1.12 - 0.06 else wit
			if over == null: over = wit if wit != null and t < 0.5 else rijp
			if over != null: uit.set_pixel(B + x, y, over)
	return uit

static func _spoor(x: int, y: int, zaad: int) -> int:
	# twee sporen van de slee: 0 niets, 1 de groef, 2 het randje licht eronder
	for r: int in [BAAN - 12, BAAN + 11]:
		var w := r + int(rond(x, r, 64, 10.0, zaad) * 2.4 - 1.2)
		if y in [w, w + 1] and rond(x, r + 40.0, 16, 9.0, zaad + 1) > 0.16: return 1
		if y == w + 2: return 2
	return 0

static func _sneeuw(x: int, y: int) -> Variant:
	var top := _top(x, 5)
	if y < top: return null
	if y < top + 1.0: return Color("#A7AFD6")
	if y < top + 3.0: return S[0]
	var v := golf(x + y * 0.4, y * 1.5, 64, 30.0, 11) + float((x + y) % 2) * 0.03
	var i := 0 if v > 0.58 else 1 if v > 0.38 else 2 if v > 0.24 else 3
	# de baan is platgereden: een tint blauwer, met een zachte rand
	var af := absf(y - (BAAN + 0.0)) + 5.0 * (golf(x, y, 32, 12.0, 21) - 0.5)
	if af < 21.0: i = maxi(i, 2 if af < 19.0 or (x + y) % 2 else 1)
	match _spoor(x, y, 3):
		1: return S[4]
		2: return S[0]
	# naar voren toe diepere duinen, met lila schaduw aan de linkerkant
	if y > BAAN + 30:
		var d := golf(x - y * 0.8, y, 64, 34.0, 41)
		if d > 0.60: return LILA if d > 0.625 or (x + y) % 2 else S[3]
	var h := Ruis.heel(x, y, 17)
	if h % 520 == 0: return S[0] if i > 0 else S[3]
	return S[mini(i, 5)]

const DOR := [Color("#E9DDBE"), Color("#D9C8A2"), Color("#C9B48C"), Color("#B69D79"), Color("#9C8268"), Color("#80695B")]
const KOUD := [Color("#DCE3DF"), Color("#D3D2C4")]
const RIJP := [Color("#FFFFFF"), Color("#EDF5F8"), Color("#D5E5EC"), Color("#B9CFDB")]

static func _rijp(x: int, y: int) -> Variant:
	var top := _top(x, 8) + 1.0
	# sprietjes aan de achterrand
	var pluk := Ruis.punt(x / 2, 0, 71)
	if y < top - (3.0 * pluk if x % 2 else 5.0 * pluk) + 1.0: return null
	if y < top + 1.0: return RIJP[1] if (x + y) % 2 else DOR[3]
	var v := golf(x + y * 0.5, y * 1.6, 32, 22.0, 51)
	var i := 1 if v > 0.62 else 2 if v > 0.40 else 3
	var af := absf(y - BAAN) + 5.0 * (golf(x, y, 32, 12.0, 22) - 0.5)
	if af < 20.0: i = 2 if (x / 2 + y) % 3 else 1
	match _spoor(x, y, 9):
		1: return DOR[4]
		2: return RIJP[1]
	# rijp: rustige vlakken met een randje, en daarbinnen en -buiten korte witte halmpjes
	var koud := golf(x - y * 0.6, y * 1.2, 32, 20.0, 61) + (0.08 if af < 20.0 else 0.0)
	var half := Ruis.punt(x, y / 3 + (x % 2) * 50, 63)
	if koud > 0.56: return RIJP[1] if half < 0.26 else KOUD[0] if koud > 0.68 or half < 0.6 else KOUD[1]
	if koud > 0.50: return KOUD[1] if half < 0.75 else DOR[mini(i, 5)]
	if half < 0.045: return RIJP[int(y % 3 == 2) + 1]
	if Ruis.heel(x, y, 18) % 300 == 0: return RIJP[0]
	if half > 0.95: i += 1
	return DOR[mini(i, 5)]
