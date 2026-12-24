# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in de buik van de brievenbus. De meeste dingen zijn in pixels getekend, met hun eigen voetpunt; het bed en het pakje zijn van voxels.
## Punten met PX in de naam zijn pixels van het beeld (270 x 360); plek.gd zet zo'n ding dan op voxel (0, 0) en telt O eraf.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Tex := preload("res://plekken/busbuik/texturen.gd")
const Post := preload("res://erbij5/_modellen.gd")

const O := Vector2i(135, 150)
const OOG := Color("#3F3140")
const WIT: Array = Palet.WITHOUT
const LIJN := Color("#8E7F8B")
const STAAL := [Color("#F6F2F4"), Color("#DEDAE6"), Color("#BDB9CE"), Color("#9893B0"), Color("#726C8E")]
const VEER := [Color("#E9E4EC"), Color("#A9A3BC"), Color("#6F6888")]
const ZAKDOEK := [Color("#D9D3CF"), Color("#C2BABA"), Color("#A79EA3"), Color("#898089"), Color("#6A626E")]

const GLOED := Color("#FFDF7E")
const GLEUF := Vector2(150, 80)          ## midden van de gleuf; niet hoger: op een tablet valt de bovenste 36 pixels weg, en daaronder zitten de knoppen
const GLEUF_R := Vector2(58, 15)
const BAAN := [Vector2(188, 92), Vector2(172, 111), Vector2(156, 131), Vector2(142, 146), Vector2(128, 152), Vector2(117, 148)]   ## de glijbaan, van boven naar de krul

static func tabel() -> Dictionary:
	return {"leeg": leeg, "bed": bed, "bed_voor": bed_voor, "bedschaduw": bedschaduw, "bedplek": bedplek, "flapoog": flapoog, "brief_dek": brief_dek, "natbrief": natbrief, "plasje": plasje, "tekening": tekening,
		"kaart_giraf": kaart_giraf, "kaasbrief": kaasbrief, "sok": sok, "pakje": pakje, "stapel": stapel, "stempel": stempel, "rij": rij, "postzak": postzak, "valpost": valpost, "kaartval": kaartval,
		"glijbaan": glijbaan, "stofjes": stofjes, "bedvorm": bedvorm}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _nieuw(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Knipt de lege rand eraf. (dx, dy) = waar de linkerbovenhoek van img ligt, vanaf het voetpunt.
static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return leeg()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Een zachte omlijning: de buitenste pixels van de vorm worden een donkerder tint van zichzelf.
static func _lijn(img: Image, f := 0.62) -> void:
	var rand: Array = []
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a < 0.6: continue
			for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + s
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or img.get_pixelv(q).a < 0.6:
					rand.append(Vector2i(x, y))
					break
	for q: Vector2i in rand:
		var k := img.get_pixelv(q)
		img.set_pixelv(q, Color(k.r * f, k.g * f * 0.96, k.b * f * 1.04))

static func _bol(img: Image, m: Vector2, r: Vector2, f: Callable) -> void:
	for y in range(floori(m.y - r.y), ceili(m.y + r.y) + 1):
		for x in range(floori(m.x - r.x), ceili(m.x + r.x) + 1):
			var q := Vector2((x + 0.5 - m.x) / r.x, (y + 0.5 - m.y) / r.y)
			if q.length() <= 1.0: _stip(img, x, y, f.call(q, x, y))

static func _schaduw(img: Image, m: Vector2, r: Vector2, a := 0.22) -> void:
	_bol(img, m, r, func(_q, _x, _y): return Color(0.25, 0.07, 0.30, a))

static func _op(img: Image, pl: Art.Plaat, x: int, y: int) -> void:
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(x + pl.dx, y + pl.dy))

# ------------------------------------------------------------------ jouw bed

const Wagon := preload("res://plekken/wagon/modellen.gd")
const Kras := preload("res://plekken/kristalgang/modellen.gd")
const Thuis := preload("res://erbij5/wagon.gd")          ## de postzegel, het stempel en het blad van Komma: overal dezelfde
const Samen := preload("res://erbij/_modellen.gd")

## Jouw bed, zoals het thuis staat, met het krasje in het voeteneind, de postzegel en het stempel (van erbij5/wagon.gd, zodat het thuis hetzelfde bed is).
static func bed(_p := {}) -> Art.Plaat: return Samen.samen([[Art.bak(Wagon.bed({})), 0, 0], [Kras.krasje(), 0, 0], [Thuis.zegel_los({}), 0, 0]])

## De schaduw van het bed, los: staat het bed er niet meer, dan is de schaduw ook weg.
static func bedschaduw(_p := {}) -> Art.Plaat:
	var cel := {}
	for q in Wagon.bed({}): cel[Vector2i(roundi(q["x"] - 0.14 * (q["y"] + 1.0)), roundi(q["z"] + 0.36 * (q["y"] + 1.0)))] = true
	var img := _nieuw(100, 70)
	for y in 70:
		for x in 100:
			var px := x - 49.5
			var py := y - 29.5
			if cel.has(Vector2i(floori((py + px / 2.0) / 2.0), floori((py - px / 2.0) / 2.0))): img.set_pixel(x, y, Color(0.25, 0.07, 0.30, 0.22))
	return _snij(img, -50, -30)

## De voorste helft van het bed nog eens, om over de voeten van wie erin zit te leggen.
static func bed_voor(_p := {}) -> Art.Plaat:
	var heel := bed()
	var v: Array = Wagon.bed({}).filter(func(q): return q["z"] >= 4 or q["x"] >= 9)
	var masker := Art.bak(v, false)
	var img := _nieuw(heel.img.get_width(), heel.img.get_height())
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2i(x + heel.dx - masker.dx, y + heel.dy - masker.dy)
			if q.x < 0 or q.y < 0 or q.x >= masker.img.get_width() or q.y >= masker.img.get_height(): continue
			if masker.img.get_pixelv(q).a > 0.5: img.set_pixel(x, y, heel.img.get_pixel(x, y))
	return _snij(img, heel.dx, heel.dy)

## Waar het bed stond: vier afdrukken van de poten en een lichter stuk papier ertussen.
static func bedplek(_p := {}) -> Art.Plaat:
	var img := _nieuw(90, 60)
	for y in 60:
		for x in 90:
			var px := x - 44.5
			var py := y - 29.5
			var vx := (py + px / 2.0) / 2.0
			var vz := (py - px / 2.0) / 2.0
			if vx > -11 and vx < 11 and vz > -5 and vz < 6: img.set_pixel(x, y, Color(Tex.KRAFT[0], 0.75))
			for a in [-9.0, 9.0]: for c in [-3.0, 4.0]:
				var d := maxf(absf(vx - a), absf(vz - c))
				if d < 1.5: img.set_pixel(x, y, Tex.KRAFT[4] if vx - a < 0.6 and vz - c > -1.0 else Tex.KRAFT[3])
				elif d < 2.1: img.set_pixel(x, y, Tex.KRAFT[0])
	return _snij(img, -45, -30)

## Alleen voor de schaduw en de plaats op de vloer.
static func bedvorm(_p := {}) -> Array: return Wagon.bed({})

# ------------------------------------------------------------------ de gleuf met Flap erachter

static func in_gleuf(x: float, y: float, groei := 0.0) -> bool:
	var u := absf(x - GLEUF.x)
	var bocht := (u / GLEUF_R.x) * (u / GLEUF_R.x) * 5.0
	var q := Vector2(maxf(0.0, u - (GLEUF_R.x - GLEUF_R.y)), y - GLEUF.y - bocht)
	return absf(q.y) < GLEUF_R.y + groei and q.length() < GLEUF_R.y + groei

## Flap voor de gleuf, van zo dichtbij dat je maar een oog ziet. 0 kijkt je aan, 1 knippert, 2 kijkt opzij, 3 grote ogen van schrik.
static func flapoog(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(270, 120)
	const VACHT := [Color("#F3D3AC"), Color("#E6BC90"), Color("#D3A279"), Color("#B98563")]
	const VLEK := [Color("#C98A5C"), Color("#B27249"), Color("#955B3D")]
	var m := Vector2(154, 84)
	var r := Vector2(13.5, 13.5 if k != 3 else 14.5)
	for y in range(59, 105):
		for x in range(84, 216):
			if not in_gleuf(x + 0.5, y + 0.5, 0.0): continue
			var q := Vector2(x + 0.5, y + 0.5) - m
			if absf(q.x + 2.0) > 38.0 + sin(y * 0.9) * 0.8: continue
			var haar := Ruis.vlek(x * 1.4, y * 0.8, 3.0, 9)
			var kl: Color = VACHT[clampi(int(1.0 + (q.x * -0.012) + (haar - 0.5) * 1.2 + (0.3 if (x + y) % 2 else 0.0)), 0, 3)]
			if Vector2((q.x - 6.0) / 27.0, (q.y + 3.0) / 25.0).length() < 1.0 + (haar - 0.5) * 0.12: kl = VLEK[clampi(int(0.7 + (haar - 0.5) * 1.6 + (0.3 if (x + y) % 2 else 0.0)), 0, 2)]
			if q.y < -14.0 + q.x * q.x * 0.0016: kl = Palet.BLAUW[5] if q.y > -17.0 + q.x * q.x * 0.0016 else Palet.BLAUW[4]      # de rand van zijn pet
			img.set_pixel(x, y, kl)
	if k == 1:
		for x in range(-13, 14):
			var y := roundi(4.0 - x * x * 0.03)
			for d in 3: _stip(img, int(m.x) + x, int(m.y) + y + d, OOG)
			if absi(x) in [6, 10, 13]: _stip(img, int(m.x) + x + signi(x), int(m.y) + y + 3, OOG)
	else:
		var kijk: Vector2 = [Vector2(-1.5, 2.0), Vector2.ZERO, Vector2(4.0, 1.0), Vector2(-1.0, 1.0)][k]
		_bol(img, m, r + Vector2(1.6, 1.6), func(_q, x, y): return VLEK[2] if in_gleuf(x + 0.5, y + 0.5) else Color(0, 0, 0, 0))
		_bol(img, m, r, func(_q, x, y): return WIT[0] if in_gleuf(x + 0.5, y + 0.5) else Color(0, 0, 0, 0))
		_bol(img, m + kijk, r - Vector2(2.6, 1.8), func(q, x, y):
			if not in_gleuf(x + 0.5, y + 0.5): return Color(0, 0, 0, 0)
			return Color("#8A5A3C") if q.length() > 0.86 else (Color("#6A4434") if q.y > 0.35 and q.length() > 0.5 else OOG))
		_bol(img, m + kijk + Vector2(4.0, -4.5), Vector2(3.6, 3.6), func(_q, _x, _y): return Color.WHITE)
		_bol(img, m + kijk + Vector2(-4.0, 4.0), Vector2(1.8, 1.8), func(_q, _x, _y): return Color("#F6E3D2"))
	var pl := _snij(img, -O.x, -O.y)
	return pl

## De glijbaan van blik: een goot langs de wand, van de gleuf naar een krul boven het bed.
static func _baan() -> Curve2D:
	var c := Curve2D.new()
	for i in BAAN.size():
		var a: Vector2 = BAAN[maxi(0, i - 1)]
		var e: Vector2 = BAAN[mini(BAAN.size() - 1, i + 1)]
		c.add_point(BAAN[i], (a - e) * 0.17, (e - a) * 0.17)
	return c

static func glijbaan(_p := {}) -> Art.Plaat:
	var img := _nieuw(270, 200)
	var c := _baan()
	var lang := c.get_baked_length()
	for f in [0.25, 0.62]:                                          # twee steunen naar de wand
		var q := c.sample_baked(lang * f)
		for i in 15: for d in 3: _stip(img, int(q.x) + 3 + i / 3 + d, int(q.y) + 9 + i, Tex.BLIK[4 if d else 3])
	for laag in 3:                                                    # de achterste rand, de goot, de voorste rand
		for i in int(lang * 4.0):
			var f := i / 4.0
			var q := c.sample_baked(f)
			var ri := (c.sample_baked(minf(lang, f + 1.0)) - c.sample_baked(maxf(0.0, f - 1.0))).normalized()
			var dw := Vector2(-ri.y, ri.x) * (1.0 if ri.x < 0.0 else -1.0) * -1.0        # dwars op de baan, omlaag
			if dw.y < 0.0: dw = -dw
			var naad := fposmod(f, 24.0) < 1.4
			match laag:
				0: for d in range(-10, -5): _stip(img, roundi(q.x + dw.x * d), roundi(q.y + dw.y * d), STAAL[1 if d < -8 else 3])
				1:
					for e in range(-14, 13):
						var d := e / 2.0
						var t := 1.35 + d * 0.13 + ri.y * 0.7 + (0.9 if naad else 0.0)
						_stip(img, roundi(q.x + dw.x * d), roundi(q.y + dw.y * d), STAAL[clampi(int(t), 0, 3)])
				2:
					for e in range(10, 23):
						var d := e / 2.0
						_stip(img, roundi(q.x + dw.x * d), roundi(q.y + dw.y * d), STAAL[0] if d < 6.6 else (STAAL[4] if d > 10.2 or naad else STAAL[2]))
	_lijn(img, 0.66)
	return _snij(img, -O.x, -O.y)

## Post die binnenkomt: 0 niets, 1 en 2 een brief door de gleuf, 3 tot 6 hij roetsjt omlaag, 7 en 8 hij valt, 9 plof op het bed.
static func valpost(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0: return leeg()
	var img := _nieuw(270, 260)
	if k < 3:
		for y in 14 if k == 1 else 24: for x in 24: _stip(img, 178 + x, 79 + y, WIT[0] if x > 0 and x < 23 and y < (13 if k == 1 else 23) else LIJN)
		if k == 2: for q in [[8, 4], [9, 5], [10, 6], [11, 7], [12, 7], [13, 6], [14, 5], [15, 4], [7, 3], [16, 3]]: _stip(img, 178 + q[0], 83 + q[1], WIT[3])
	elif k < 7:
		var c := _baan()
		var f: float = [0.12, 0.40, 0.70, 0.95][k - 3]
		var q := c.sample_baked(c.get_baked_length() * f)
		_schuin(img, q + Vector2(0, -3), [0.6, 0.85, 0.7, -0.15][k - 3], 12.0, 7.0)
	elif k < 9: _schuin(img, [Vector2(102, 170), Vector2(110, 194)][k - 7], [-0.9, 0.5][k - 7], 12.0, 7.0)
	else: Post.brief(img, 112, 212, 0.5, "rood", 9.0, false, 2)
	return _snij(img, -O.x, -O.y)

## Een brief in de lucht: gedraaid over `hoek`.
static func _schuin(img: Image, m: Vector2, hoek: float, w: float, h: float, nr := 1) -> void:
	for y in range(int(m.y) - 18, int(m.y) + 18):
		for x in range(int(m.x) - 18, int(m.x) + 18):
			var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(hoek)
			if absf(q.x) > w or absf(q.y) > h: continue
			_stip(img, x, y, LIJN if absf(q.x) > w - 1.0 or absf(q.y) > h - 1.0 else Tex.brief(Vector2(q.x, -q.y), w, h, nr))

## De kaart die op de kop van Komma dwarrelt.
static func kaartval(_p := {}) -> Art.Plaat:
	var img := _nieuw(30, 26)
	_schuin(img, Vector2(15, 13), 0.25, 12.0, 8.0, 4)
	return _snij(img, -15, -13)

# ------------------------------------------------------------------ brieven

## Een van de twee brieven op de deken; kant 1 is die van Hik. open: gelezen, het vel ligt opengevouwen.
static func brief_dek(p := {}) -> Art.Plaat:
	var img := _nieuw(48, 34)
	var een: bool = p.get("kant", 0) == 1
	var op: bool = p.get("open", false)
	Post.brief(img, 24, 17, 2.80 if een else 0.30, "geel" if een else "blauw", 10.0 if op else 9.0, op, 2)
	for y in 34:                                                          # een donkerder randje: ze liggen op een wit bed
		for x in 48: if img.get_pixel(x, y).is_equal_approx(LIJN): img.set_pixel(x, y, Color("#6A5C78"))
	if not op: for q in [[-1, 0], [0, 0], [1, 0], [0, -1], [0, 1], [1, 1]]: _stip(img, 24 + q[0], 17 + q[1], Palet.MINT[3] if een else Palet.BLAUW[3])       # een drupje als zegel
	return _snij(img, -24 + p.get("dx", 0), -17 + p.get("dy", 0))

## Het plasje naast je bed; een glinster loopt rond.
static func plasje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(58, 28)
	for y in 28:
		for x in 58:
			var q := Vector2((x - 28.5) / 25.0, (y - 13.5) / 10.5)
			var d := q.length() + (Ruis.vlek(x, y * 2.0, 10.0, 5) - 0.5) * 0.45
			if d > 1.0:
				if d < 1.16: img.set_pixel(x, y, Color(Tex.KRAFT[4], 0.75))
				continue
			var t := 3 if d > 0.86 else 2
			if q.y < -0.2 and d < 0.86: t = 1
			if d < 0.8 and absf(fposmod(q.x * 1.2 + q.y * 2.6 + k * 0.25, 1.0) - 0.5) < 0.07: t = 0
			img.set_pixel(x, y, Palet.WATER[t])
	return _snij(img, -29, -14)

## De natte brief in het plasje: scheef, doorweekt, een rode zegel, en de naam is een vlek.
static func natbrief(_p := {}) -> Art.Plaat:
	var img := _nieuw(52, 34)
	Post.brief(img, 26, 17, 2.62, "wit", 11.4, false, 2)
	for y in 34:
		for x in 52:
			if img.get_pixel(x, y).a < 0.9: continue
			if y > 19 + (Ruis.vlek(x, 0, 6.0, 3) - 0.5) * 4.0: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Palet.WATER[3], 0.45))
			var v := Vector2((x - 33) / 6.0, (y - 14) / 2.6).length() + (Ruis.punt(x, y, 3) - 0.5) * 0.5
			if v < 1.0: img.set_pixel(x, y, Palet.BLAUW[3].lerp(WIT[0], 0.35 if v < 0.6 else 0.6))
	_bol(img, Vector2(22, 18), Vector2(4.4, 3.4), func(q, _x, _y): return Palet.ROOD[1] if q.x > 0.1 and q.y < -0.2 else (Palet.ROOD[3] if q.length() > 0.7 else Palet.ROOD[2]))
	return _snij(img, -26, -17)

const KAAS := ["..........yyyy......", ".......yyyyyyyyy....", "....yyyyyyyyyyyyy...", "..yyyyyyyyyyyyyyyyy.", "yyyyyyyyyyyyyyyyyyyy", "YYYYYYYYYYYYYYYYYYYY", "YYooYYYYYYYYYYooYYYY", "YYoooYYYYYYYYYooYYYY", "YYYYYYYYoooYYYYYYYYY", "YYYYYYYYoooYYYYYooYY", "YYYYoYYYYYYYYYYYooYY", "YYYYYYYYYYYYYYYYYYYY"]
## De gele envelop, met een stuk kaas erop getekend.
static func kaasbrief(_p := {}) -> Art.Plaat:
	var img := _nieuw(66, 42)
	_schaduw(img, Vector2(30, 24), Vector2(25, 11))
	Post.brief(img, 33, 20, 0.0, "geel", 13.5, false, 2)
	for y in range(8, 34):
		for x in range(8, 58):                                          # de klep eraf: dit is de voorkant
			var k := img.get_pixel(x, y)
			if k.a > 0.9 and k in [Palet.GEEL[1], Palet.GEEL[3]]: img.set_pixel(x, y, Palet.GEEL[0])
	for r in KAAS.size():
		for c in 20:
			var ch: String = KAAS[r][c]
			if ch != ".": _stip(img, 23 + c, 13 + r, {"y": Palet.GEEL[2], "Y": Palet.GEEL[3], "o": Palet.GEEL[5]}[ch])
	return _snij(img, -33, -20)

# ------------------------------------------------------------------ aan de wand

## Het blad van Komma: de slaapsteen, met een blauwe krul die ophoudt bij een hap. Hetzelfde blad als erbij5/wagon.gd, maar het loopt mee met de ronde wand (naar rechts iets omhoog).
static func tekening(_p := {}) -> Art.Plaat:
	var blad := Thuis.tekening_vlak({})
	var img := _nieuw(blad.img.get_width(), blad.img.get_height() + 10)
	for y in blad.img.get_height():
		for x in blad.img.get_width():
			var k := blad.img.get_pixel(x, y)
			if k.a > 0.0: img.set_pixel(x, y + 9 - roundi(x * 0.17), k)
	return _snij(img, blad.dx, blad.dy - 5)

## De ansicht van de giraf, met een punaise. 1: hij steekt zijn kop boven de kaart uit.
static func kaart_giraf(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(44, 58)
	const B := 32
	const H := 24
	var zet := func(a: int, h: int, kl: Color) -> void: _stip(img, 6 + a, 52 - h - roundi(a * 0.26), kl)
	for a in B:
		for h in H:
			var rand := a in [0, B - 1] or h in [0, H - 1]
			var c: Color = WIT[0]
			if a > 1 and a < B - 2 and h > 1 and h < H - 2:
				c = Palet.BLAUW[0] if h > 11 else (Palet.GRAS[1] if h > 6 else Palet.ZAND[2])
				if h > 11 and Vector2((a - 9) / 7.0, (h - 11) / 3.5).length() < 1.0: c = Palet.GRAS[3]
				if Vector2(a - 24, h - 17).length() < 2.6: c = Palet.GEEL[1]
				if h in [3, 5] and a < 19: c = Palet.STEEN[4]                          # het spoor, dat hier ophoudt
				if h == 4 and a % 3 == 0 and a < 19: c = Palet.HOUT[4]
				if a in [19, 20] and h > 1 and h < 9: c = Palet.ROOD[2] if h > 5 else Palet.HOUT[4]
			zet.call(a, h, WIT[3] if rand else c)
	var g := {"g": Palet.GEEL[2], "b": Palet.HERFST[4], "k": OOG, "o": Palet.HERFST[5], "r": Palet.ROZE[1], "G": Palet.GEEL[3]}
	var nek: Array = ["ggb", "bgG", "ggG", "gbG"]
	var r: Array = [".o..o..", ".gggg..", "ogkggg.", ".gggrrr", ".gggrr."]
	for i in 7 if k == 0 else 15: r.append("." + nek[i % 4] + "...")
	r.append_array(["ggbgg..", "gbgggb.", "ggggbg.", "gbggGg.", "g.g.g.g", "G.G.G.G"])
	var t := Teken.vel(r, g, 0, 0)
	_op(img, t, 12, 45 - r.size())
	for q in [[15, 0], [16, 0], [15, -1], [16, -1]]: zet.call(q[0], H - 1 + q[1], Palet.ROOD[1 if q[1] == 0 else 3])
	return _snij(img, -22, -52)

## Een sok aan een knijper, aan een touwtje. 0 tot 3 hij wiegt, 4 en 5 hij schopt, 6 hij laat zijn zool zien: daar zit een postzegel op.
static func sok(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(54, 62)
	for x in 50: _stip(img, 2 + x, 6 + roundi(sin(x / 49.0 * PI) * 4.0), STAAL[3] if x % 4 else STAAL[1])
	for q in [[1, 5], [2, 5], [51, 5], [52, 5], [1, 6], [2, 6], [51, 6], [52, 6]]: _stip(img, q[0], q[1], Palet.GEEL[3])
	var bocht: float = [0.0, 0.07, 0.0, -0.07, 0.30, -0.26, 0.0][k]
	const STREEP := [Color("#7ABCA6"), Color("#FFF6E6")]
	for y in range(0, 44):
		for x in range(-14, 26):
			var q := Vector2(x, y).rotated(bocht)
			var been := absf(q.x) < 6.0 and q.y >= 0.0 and q.y < 24.0
			var voet := Vector2((q.x - 5.0) / 12.5, (q.y - 26.0) / 6.6).length() < 1.0
			if k == 6: voet = Vector2((q.x - 1.0) / 8.0, (q.y - 27.0) / 9.5).length() < 1.0
			if not been and not voet: continue
			var kl: Color = STREEP[int(floor(q.y / 4.0)) % 2]
			if q.y < 4.0: kl = Palet.ROOD[2]
			elif voet and (q.x > 11.0 and k != 6 or Vector2(q.x + 3.5, q.y - 25.0).length() < 5.0 and k != 6): kl = Palet.ROOD[2]
			if q.x < -3.0 or q.y > 30.0: kl = kl.darkened(0.12)
			if k == 6 and absf(q.x - 1.0) < 4.5 and absf(q.y - 28.0) < 5.0: kl = WIT[0] if absf(q.x - 1.0) > 3.2 or absf(q.y - 28.0) > 3.6 else Palet.BLAUW[2]
			if k in [4, 5] and Vector2(q.x - 13.0, q.y - 24.0).length() < 1.6: kl = OOG
			_stip(img, 26 + x, 13 + y, kl)
	_lijn(img, 0.72)
	for y in 10: for x in 4: _stip(img, 25 + x, 7 + y, Palet.HOUT[1] if x < 2 else Palet.HOUT[3])
	return _snij(img, -26, -10)

## Drie brieven op een rij in het behang, boven de klep. 0 ze hangen; 1 en 2 de middelste klapt open; 3 tot 6 de bus slikt en de hele rij schuift een plek op.
static func rij(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(90, 70)
	const STAP := 22.0
	var schuif: float = [0.0, 0.0, 0.0, 6.0, 13.0, 19.0, 22.0][k]
	for i in range(-1, 3):
		var a := i * STAP + 12.0 + schuif
		if a > 3 * STAP + 2.0 or a < 4.0: continue
		var m := Vector2(8.0 + a, 40.0 + a * 0.20 + a * a * 0.0022 - (sin(a * 0.9) * 1.5 if k in [3, 4, 5] else 0.0))
		var nr: int = [2, 7, 4, 1][posmod(i, 4)]
		if i == 1 and k in [1, 2]:                                     # het vel klapt uit de envelop
			var lang := 12.0 if k == 1 else 22.0
			for y in range(int(m.y - 8 - lang), int(m.y)):
				for x in range(int(m.x) - 10, int(m.x) + 11):
					var rand := absi(x - int(m.x)) == 10 or y == int(m.y - 8 - lang)
					_stip(img, x, y, WIT[3] if rand else (Tex.INKT if (int(m.y) - y) % 4 == 0 and absi(x - int(m.x)) < 8 - (y * 3) % 4 else WIT[0]))
		_schuin(img, m, 0.22 + [0.10, -0.10, 0.06, -0.05][posmod(i, 4)] + a * 0.002, 10.5, 7.5, nr)
	return _snij(img, -8, -40)

# ------------------------------------------------------------------ op de vloer

## Een plat pak waar het pakje op staat.
static func stapel(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -10, 0, -8, 20, 5, 17, Palet.BLAUW[1])
	Vorm.verf(v, -10, 9, 0, 4, -1, 1, Palet.WITHOUT[0])
	Vorm.verf(v, -2, 0, 0, 4, -8, 8, Palet.WITHOUT[0])
	return v

const KARTON := [Color("#EBC694"), Color("#DDB27C"), Color("#C99A66"), Color("#AC7F55")]
## Het pakje met luchtgaatjes. 0 twee ogen in twee gaten, 1 ze knipperen, 2 ze kijken omhoog, 3 het deksel op een kier met twee ogen eronder, 4 er komt een kopje uit (een slak), 5 hij schrikt: alles dicht.
static func pakje(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	Vorm.bx(v, -8, 0, -7, 16, 11, 14, KARTON[1])
	var open := 4 if k == 3 else (8 if k == 4 else 0)
	Vorm.verf(v, -8, 7, 10, 10, -7, 6, KARTON[0] if open == 0 else Palet.HOUT[6])
	if open == 0:
		Vorm.bx(v, -8, 11, -7, 16, 1, 14, KARTON[0])
		Vorm.verf(v, -1, 0, 0, 11, -7, 6, Palet.ROOD[2])
	else:
		for z in 14:                                                   # het deksel scharniert achter
			var hoog := roundi(open * z / 13.0)
			Vorm.bx(v, -8, 11 + hoog, -7 + z, 16, 1, 1, KARTON[0] if absi(-1) else KARTON[0])
		Vorm.verf(v, -1, 0, 0, 10, 6, 6, Palet.ROOD[2])
	for q in [[-7, 2], [6, 2], [6, 9], [-7, 9]]: Vorm.verf(v, q[0], q[0], q[1], q[1], 6, 6, Palet.HOUT[5])      # luchtgaatjes
	for z in [-4, 0, 4]: Vorm.verf(v, 7, 7, 7, 7, z, z, Palet.HOUT[5])
	if k in [0, 1, 2]:
		for x in [-6, 2]:
			Vorm.verf(v, x, x + 3, 4, 7, 6, 6, Palet.HOUT[6])
			if k == 1: continue
			Vorm.verf(v, x, x + 3, 4, 7, 6, 6, Palet.WITHOUT[0].lightened(0.5))
			Vorm.verf(v, x + 1, x + 2, 4 + (2 if k == 2 else 0), 5 + (2 if k == 2 else 0), 6, 6, OOG)
	if k in [3, 4]:
		var hy := 11 if k == 3 else 13
		if k == 4: Vorm.ell(v, 0, 12, 3, 4.0, 3.0, 3.0, Color("#F6E3B4"), {"e": 2.6})
		for x in [-4, 2]:
			Vorm.bx(v, x, hy, 6 if k == 3 else 5, 3, 3, 2, Palet.WITHOUT[0])
			Vorm.verf(v, x + 1, x + 1, hy, hy + 1, 6, 7, OOG)
	return v

## De grijze postzak met een potje erop. 0 tot 3 de glimworm gloeit, 4 en 5 de zak doet zijn ogen open, 6 tot 8 hij doet voor hoe Komma snurkt.
static func postzak(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(70, 92)
	var m := Vector2(34, 66)
	var bol: float = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 3.5, 0.5][k]
	_schaduw(img, m + Vector2(-5, 11), Vector2(25, 9))
	var zak := _nieuw(70, 92)
	for y in range(28, 84):
		for x in 70:
			var h := (81.0 - y) / (36.0 + bol)                              # 0 = de vloer, 1 = de hals, daarboven de rafelige kraag
			if h < 0.0 or h > 1.24: continue
			var br: float
			if h <= 1.0: br = lerpf(21.5 + bol, 11.0, smoothstep(0.42, 1.0, h)) - 3.5 * pow(maxf(0.0, 0.22 - h) / 0.22, 2.0)
			else: br = 11.0 + (h - 1.0) * 22.0
			var scheef := 1.5 * sin(h * 3.0)
			var u := (x + 0.5 - m.x - scheef) / br
			if absf(u) > 1.0 or y > 81.0 - u * u * 4.0: continue
			if h > 1.12 + 0.10 * Ruis.punt(x / 3, 3, 8): continue
			var plooi := sin(u * (7.0 if h > 0.6 else 4.5) + Ruis.vlek(x, y, 14.0, 4) * 3.0) * lerpf(0.35, 1.0, h)
			var t := 1.7 - u * 1.2 + plooi * 0.75 + (0.6 if h < 0.16 else 0.0) + (0.3 if (x + y) % 2 else 0.0)
			zak.set_pixel(x, y, ZAKDOEK[clampi(int(t), 0, 4)])
	for x in 70:                                                        # het touw om de hals
		for y in range(roundi(44 - bol), roundi(47 - bol)): if zak.get_pixel(x, y).a > 0.5: zak.set_pixel(x, y, Palet.HOUT[1 if (x + y) % 3 else 4])
	for q in [[22, 47], [21, 48], [21, 49], [22, 50], [20, 49], [25, 47], [25, 48], [26, 49], [26, 50], [26, 51]]: _stip(zak, q[0], q[1], Palet.HOUT[2])
	_lijn(zak, 0.7)
	img.blend_rect(zak, Rect2i(0, 0, 70, 92), Vector2i.ZERO)
	# een posthoorn als merk, en zijn gezicht
	if k < 4 or k > 5: for q in [[-7, 0], [-6, 1], [-5, 1], [-4, 0], [4, 0], [5, 1], [6, 1], [7, 0]]: _stip(img, 33 + q[0], 60 + q[1], ZAKDOEK[4].darkened(0.35))
	else:
		for ox in [-6, 6]:
			_bol(img, Vector2(33.5 + ox, 60), Vector2(3.2, 3.2), func(_q, _x, _y): return WIT[0])
			_bol(img, Vector2(33.5 + ox + (1.0 if k == 4 else -1.0), 60.5), Vector2(1.7, 1.9), func(_q, _x, _y): return OOG)
	if k in [6, 7]: _bol(img, Vector2(33.5, 67), Vector2(2.2, 2.6 if k == 7 else 1.6), func(_q, _x, _y): return ZAKDOEK[4].darkened(0.45))
	else: for q in [[-2, 0], [-1, 1], [0, 1], [1, 1], [2, 0]]: _stip(img, 33 + q[0], 66 + q[1], ZAKDOEK[4].darkened(0.35))
	# het potje
	var py := 24 - roundi(bol)
	var gloed: float = [0.8, 0.95, 1.15, 0.95, 1.15, 1.15, 0.7, 0.7, 0.7][k]
	_bol(img, Vector2(34, py + 6), Vector2(27, 24), func(q, x, y):
		var was := img.get_pixel(x, y)
		var a: float = ceilf((1.0 - q.length()) * 3.0 + (0.3 if (x + y) % 2 else 0.0)) / 3.0 * 0.85 * gloed
		return Color(was.lerp(GLOED, a), maxf(was.a, a)) if was.a > 0.0 else Color(GLOED, a))
	for y in range(0, 19):
		for x in range(-8, 9):
			var hoek := absi(x) == 8 and y in [0, 1, 17, 18] or absi(x) == 7 and y in [0, 18]
			if hoek: continue
			var rand := absi(x) == 8 or y in [0, 18]
			var kl := Color(Palet.LICHT.lerp(Palet.WATER[0], 0.4), 0.55)
			if rand: kl = Palet.WATER[4]
			elif x == 5 and y > 3 and y < 14: kl = Color.WHITE
			_stip(img, 34 + x, py - 4 + y, kl)
	for y in 4: for x in range(-7, 8): _stip(img, 34 + x, py - 8 + y, Palet.ROOD[1 if y == 0 else (2 if y < 3 else 4)] if (x + y) % 3 else Palet.ROOD[1])
	var w: Vector2i = Vector2i(34, py + 6) + [Vector2i(0, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(-2, -3), Vector2i(2, -4), Vector2i(-2, 3), Vector2i(-2, 3), Vector2i(-2, 3)][k]
	for q in [["..kk.....", -3], [".gggdYYY.", -2], ["gkgGdYWWY", -1], ["gggGdYWWY", 0], [".gGGdYYY.", 1]]:
		for c in 9:
			var ch: String = q[0][c]
			if ch != ".": _stip(img, w.x - 5 + c, w.y + q[1], {"k": OOG, "g": Palet.MOS[2], "G": Palet.MOS[3], "d": Palet.MOS[5], "Y": Palet.LICHT_D, "W": Palet.LICHT}[ch])
	if k in [6, 7, 8]:                                                  # zijn droom: letters van slaap
		for z in ([1, 2][mini(k - 6, 1)]):
			var g: int = [4, 6][z]
			var hk := Vector2i(50 + z * 8, 44 - z * 14)
			for i in g:
				_stip(img, hk.x + i, hk.y, WIT[0]); _stip(img, hk.x + i, hk.y + g - 1, WIT[0]); _stip(img, hk.x + g - 1 - i, hk.y + i, WIT[0])
	return _snij(img, -34, -76)

# ------------------------------------------------------------------ de stempel

const HAAK := Vector2(34, 0)
## De stempel aan zijn veer. 0 en 1 hij hangt en deint, 2 hij trekt zich op, 3 pats op je dier, 4 alleen de afdruk (hij veerde omhoog, uit beeld), 5 hij zwaait, 6 pats op de deken, 7 terug met een afdruk op de deken.
static func stempel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var hoger := 130 if k == 3 else 0                                    # de veer loopt door tot boven het beeld: dan mag hij opzij en omlaag schuiven
	var img := _nieuw(270, 320 + hoger)
	var kop: Vector2 = [Vector2(34, 102), Vector2(34, 104), Vector2(33, 70), Vector2(156, 262), Vector2(36, 96), Vector2(62, 86), Vector2(124, 206), Vector2(36, 96)][k]
	var hoek: float = [0.0, 0.0, 0.10, -0.35, 0.05, -0.5, -0.35, 0.05][k]
	if k in [4, 7]:
		var m := Vector2(154, 275) if k == 4 else Vector2(126, 211)
		var pl := 0.95 if k == 4 else 0.56
		_bol(img, m, Vector2(13, 13 * pl), func(q, _x, _y):
			var d: float = q.length()
			return Palet.ROOD[3] if d > 0.84 or d < 0.68 and d > 0.56 or d < 0.5 and absf(fposmod(q.y * 3.0, 1.0) - 0.5) < 0.22 else Color(0, 0, 0, 0))
	if k == 4: return _snij(img, -O.x, -O.y)
	kop.y += hoger
	if k in [3, 6]:                                                      # streepjes om de klap
		for i in 9:
			var a := i / 9.0 * TAU
			for s in range(20, 26): _stip(img, roundi(kop.x + cos(a) * s * 1.15), roundi(kop.y + 8 + sin(a) * s * 0.75), WIT[0])
	# de veer
	var ri := (kop - HAAK).orthogonal().normalized()
	var top := kop + Vector2(0, -22).rotated(-hoek)
	for voor in 2:                                                       # eerst de achterste helft van elke winding, dan de voorste
		for i in 3600:
			var t := i / 3600.0
			var fase := t * TAU * 10.0
			if (sin(fase) > 0.0) != (voor == 1): continue
			var q := HAAK.lerp(top, t) + ri * cos(fase) * 7.5 + (top - HAAK).normalized() * sin(fase) * 2.6
			_stip(img, roundi(q.x), roundi(q.y) + 1, VEER[2])
			_stip(img, roundi(q.x), roundi(q.y), VEER[2] if voor == 0 else (VEER[0] if cos(fase) > -0.4 else VEER[1]))
	# de stempel zelf: een houten greep, een messing ring, en een rond rood kussen
	var lijf := _nieuw(60, 60)
	for y in 60:
		for x in 60:
			var q := (Vector2(x + 0.5, y + 0.5) - Vector2(30, 40)).rotated(hoek)
			var kl := Color(0, 0, 0, 0)
			var licht := 0 if q.x > 3 else (1 if q.x > -4 else 2)
			if Vector2(q.x / 7.6, (q.y + 23.0) / 7.0).length() < 1.0: kl = Palet.HOUT[1 + licht]
			if q.y > -19.0 and q.y < -6.0 and absf(q.x) < 4.0 + maxf(0.0, q.y + 12.0) * 0.8: kl = Palet.HOUT[1 + licht]
			if q.y >= -7.0 and q.y < -3.0 and absf(q.x) < 12.0: kl = Palet.GEEL[2 + licht]
			if q.y >= -3.0 and q.y < 7.0 and absf(q.x) < 15.5: kl = Palet.HOUT[2 + licht]
			if q.y >= 5.0 and Vector2(q.x / 15.5, (q.y - 6.0) / 6.0).length() < 1.0: kl = Palet.ROOD[2] if absf(Vector2(q.x / 15.5, (q.y - 6.0) / 6.0).length() - 0.74) > 0.10 else Palet.ROOD[0]
			if kl.a > 0.0: lijf.set_pixel(x, y, kl)
	_lijn(lijf, 0.6)
	img.blend_rect(lijf, Rect2i(0, 0, 60, 60), Vector2i(roundi(kop.x) - 30, roundi(kop.y) - 34))
	return _snij(img, -O.x, -O.y - hoger)

# ------------------------------------------------------------------ licht en lucht

## Stofjes in de streep licht, en een heel klein papiertje dat meezweeft.
static func stofjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(130, 200)
	for i in 26:
		var t := fposmod(Ruis.punt(i, 1, 5) + k * (0.014 + 0.012 * Ruis.punt(i, 4, 5)), 1.0)
		var m := lerpf(92.0, 58.0, t) + sin(k * 1.4 + i) * 1.6
		var x := roundi(m + (Ruis.punt(i, 2, 5) - 0.5) * lerpf(70.0, 84.0, t))
		var y := roundi(8 + t * 180.0)
		if (i + k) % 5 == 0: continue
		_stip(img, x, y, Palet.LICHT if i % 3 else Color.WHITE)
		if i % 6 == 0: _stip(img, x + 1, y, Palet.LICHT)
	return Art.Plaat.new(img, 60 - O.x, 84 - O.y)
