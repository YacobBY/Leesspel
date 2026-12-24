# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de zolder als glijbaan. `beeld` kiest het bewegingsplaatje. Wat er na het rijm (jaargetijde "winter") anders uitziet gaat door
## _twee(): dat geeft beide standen precies dezelfde rechthoek, zodat dingen.json voor allebei geldt.
const Oud := preload("res://plekken/zolder/modellen.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Heuvel := preload("res://plekken/zolder_helling/heuvel.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const S: Array = Palet.SNEEUW
const IJS: Array = Palet.WATER
const WIT: Array = Palet.WITHOUT
const OOG := Color("#4A3F47")
const VOET := Vector2i(70, 140)          ## platen in beeldpixels staan op dit voetpunt (voxel 0, 0)
const RAAM := Vector2(72, 31)            ## zie plek.gd
const R := 25.0

static func na() -> bool: return Jaar.nu == "winter"

static func tabel() -> Dictionary:
	return {"balk": Oud.balk, "pegels": pegels, "vlieger": vlieger, "waslijn": waslijn, "rode_draad": rode_draad, "helling": helling, "duif": duif,
		"woltrap": woltrap, "sleerit": sleerit, "paal": paal, "zolderbrief": zolderbrief, "lamp": lamp, "leuning": leuning, "spiegel": spiegel, "paard": paard,
		"kist": kist, "paspop": paspop, "spin": spin, "glim": glim, "dozen": dozen, "emmer": emmer, "dweil": dweil}

# ------------------------------------------------------------------ gereedschap

static func _doek(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func _px(img: Image, x: int, y: int, k: Color) -> void: Oud._px(img, x, y, k)
static func _ov(img: Image, x: float, y: float, rx: float, ry: float, k: Color) -> void: Oud._ov(img, x, y, rx, ry, k)
## Een doek zo groot als het beeld, met zijn hoek op pixel (0, 0): handig voor wat vastzit aan muur of baan.
static func _beeld() -> Image: return _doek(270, 360)
static func _snij(img: Image, voet := VOET) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return leeg()
	return Art.Plaat.new(img.get_region(r), r.position.x - voet.x, r.position.y - voet.y)
static func leeg() -> Art.Plaat: return Art.Plaat.new(_doek(1, 1), 0, 0)
static func _rh(p: Art.Plaat) -> Rect2i: return Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height())

static func _twee(f: Callable) -> Art.Plaat:
	var nu := na()
	var a: Art.Plaat = f.call(nu)
	var c: Art.Plaat = f.call(not nu)
	var r := _rh(a).merge(_rh(c))
	var img := _doek(r.size.x, r.size.y)
	a.img.convert(Image.FORMAT_RGBA8)
	img.blit_rect(a.img, Rect2i(Vector2i.ZERO, a.img.get_size()), Vector2i(a.dx, a.dy) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Snijdt voxels onder `y0` weg en zet de rest op de grond.
static func _half(v: Array, y0: int) -> Array:
	var uit: Array = []
	for q in v: if q["y"] >= y0: uit.append({"x": q["x"], "y": q["y"] - y0, "z": q["z"], "k": q["k"]})
	return uit

## Zet iets IN de sneeuw: onder de lijn `rand` ([x, y] ten opzichte van het voetpunt, van links naar rechts) is het weg, en op de lijn ligt een zachte wal die
## naar onderen oplost in het pak. `diep` = zoveel pixels is de wal.
static func _in(pl: Art.Plaat, rand: Array, diep := 13.0, zaad := 1) -> Art.Plaat:
	var x0: int = rand[0][0]
	var x1: int = rand[-1][0]
	var r := _rh(pl)
	var top := 9999
	var onder := -9999
	for q in rand:
		top = mini(top, q[1] - 3)
		onder = maxi(onder, q[1] + int(diep) + 3)
	r = r.merge(Rect2i(x0, top, x1 - x0 + 1, onder - top))
	var img := _doek(r.size.x, r.size.y)
	pl.img.convert(Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
	for x in range(x0, x1 + 1):
		var i := 0
		while i < rand.size() - 2 and x > rand[i + 1][0]: i += 1
		var s := clampf(float(x - rand[i][0]) / maxf(1.0, rand[i + 1][0] - rand[i][0]), 0.0, 1.0)
		s = s * s * (3.0 - 2.0 * s)
		var lijn := roundi(lerpf(rand[i][1], rand[i + 1][1], s) + (Ruis.vlek(x, 0, 7.0, zaad) - 0.5) * 2.4)
		var eind := clampf(minf(x - x0, x1 - x) / 12.0, 0.0, 1.0)
		var d := diep * sqrt(eind)
		for y in range(lijn - r.position.y, r.size.y):
			var j := y + r.position.y - lijn
			if y < 0: continue
			var c := Color(0, 0, 0, 0)
			var t := j / maxf(1.0, d) + (Ruis.vlek(x, j, 5.0, zaad + 3) - 0.5) * 0.35
			if j < 2 and d > 1.0: c = S[0]
			elif t < 0.45: c = S[0] if t < 0.22 else S[1]
			elif t < 0.75: c = S[1] if (x + y) % 2 or t < 0.6 else S[2]
			elif t < 1.0 and (x + y) % 2: c = S[2]
			img.set_pixel(x - r.position.x, y, c)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een laagje sneeuw boven op de omtrek van iets.
static func _kap(pl: Art.Plaat, dik: int) -> Art.Plaat:
	var img := _doek(pl.img.get_width(), pl.img.get_height() + dik)
	pl.img.convert(Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, dik))
	for x in img.get_width():
		var y := 0
		while y < img.get_height() and img.get_pixel(x, y).a < 0.5: y += 1
		var n := dik + roundi((Ruis.vlek(x, 3, 5.0, 2) - 0.5) * dik)
		if y > img.get_height() / 2: continue
		for j in range(-n / 2, n - n / 2 + 1): _px(img, x, y + j, S[0] if j < n - n / 2 else S[3])
	return Art.Plaat.new(img, pl.dx, pl.dy - dik)

## Een bal sneeuw met het licht van rechtsboven.
static func _bal(img: Image, cx: float, cy: float, rx: float, ry: float) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			var d := Vector2((x - cx) / rx, (y - cy) / ry)
			if d.length() > 1.0: continue
			var l := (d - Vector2(0.30, -0.34)).length() + (Ruis.vlek(x, y, 5.0, 6) - 0.5) * 0.16 + (0.03 if (x + y) % 2 else -0.03)
			_px(img, x, y, S[0] if l < 0.62 else (S[1] if l < 0.86 else (S[2] if l < 1.08 else (S[3] if l < 1.28 else S[4]))))

static func _pegel(img: Image, x: int, y: int, lang: int, breed := 3) -> void:
	for i in lang:
		var b := maxi(1, roundi(breed * (1.0 - float(i) / lang)))
		for j in b:
			var k: Color = IJS[0] if j == b - 1 else (IJS[2] if j == 0 and b > 1 else S[1])
			_px(img, x - b / 2 + j, y + i, k)
	_px(img, x, y + lang, IJS[3])

# ------------------------------------------------------------------ het huis

## Pegels aan de balk en aan de ring van het raam, met een randje sneeuw erop. Na het rijm is er alleen nog een nat randje.
static func pegels(_p := {}) -> Art.Plaat:
	var img := _beeld()
	if na(): return leeg()
	for i in 60:                                                    # de balk: bovenkant loopt van (151, 43) naar rechts omlaag
		var x := 151 + i * 2
		var y := 43 + i
		var dik := 3 + roundi(Ruis.vlek(i, 0, 5.0, 3) * 4.0)
		for j in dik: for a in 2: _px(img, x + a, y - dik + 3 + j, S[0] if j < 2 else (S[1] if j < dik - 1 else S[3]))
	for q in [[166, 9], [173, 15], [179, 8], [196, 12], [203, 20], [209, 11], [226, 8], [232, 13], [250, 17], [257, 10]]:
		_pegel(img, q[0], 62 + (q[0] - 160) / 2, q[1], 4 if q[1] > 12 else 3)
	for q in [[-1.95, 9], [-1.75, 14], [-1.55, 8], [-1.2, 12], [-1.02, 17], [-0.8, 9]]:            # boven in het raam (hoek, lengte)
		var v := RAAM + Vector2(cos(q[0]), -sin(q[0])) * (R - 0.5)
		_pegel(img, roundi(VOET.x + v.x * 2.0), roundi(VOET.y + v.x - v.y * 2.0), q[1], 3)
	for i in 60:                                                    # sneeuw op de ring
		var h := 2.35 - i * 0.030
		var v := RAAM + Vector2(cos(h), sin(h)) * (R + 5.2)
		var x := roundi(VOET.x + v.x * 2.0)
		var y := roundi(VOET.y + v.x - v.y * 2.0)
		var dik := 2 + roundi(3.0 * sin(PI * i / 59.0) * (0.5 + Ruis.vlek(i, 4, 7.0, 2)))
		for j in dik: for a in 2: _px(img, x + a, y + 2 - j, S[0] if j > 0 else S[2])
	return _snij(img)

## De vlieger: stijf bevroren, met rijp langs de randen en een staart die in de kou bleef staan zoals hij zwaaide.
static func vlieger(_p := {}) -> Art.Plaat:
	if na(): return Oud.dakvlieger({"beeld": 1})
	var bron: Art.Plaat = Oud.dakvlieger({})
	var img := _doek(84, 112)
	const X := 26
	for y in 67:
		for x in 54:
			var c := bron.img.get_pixel(x, y)
			if c.a < 0.5: continue
			var rijp := Ruis.vlek(x, y, 6.0, 8)
			var rand := not Rect2i(3, 3, 48, 60).has_point(Vector2i(x, y)) or bron.img.get_pixel(clampi(x + 3, 0, 53), y).a < 0.5 or bron.img.get_pixel(maxi(0, x - 3), y).a < 0.5
			c = c.lerp(IJS[1], 0.30)
			if rijp > 0.62 or (rand and rijp > 0.30): c = c.lerp(S[0], 0.62)
			img.set_pixel(x, y, c)
	var staart := [Vector2(26, 65), Vector2(33, 70), Vector2(30, 77), Vector2(40, 80), Vector2(39, 87), Vector2(51, 87), Vector2(56, 93), Vector2(66, 90)]
	for i in staart.size() - 1:
		Oud._lijn(img, staart[i], staart[i + 1], S[1])
		Oud._lijn(img, staart[i] + Vector2(0, 1), staart[i + 1] + Vector2(0, 1), S[4])
	var kl := [Palet.ROOD[1], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[1]]
	for i in 4:
		var q: Vector2 = staart[i * 2 if i < 3 else 7]
		if i == 0: q = staart[1]
		for d in [-1, 1]: _ov(img, q.x + d * 3, q.y, 2.4, 2.0, (kl[i] as Color).lerp(IJS[0], 0.25))
	img = Oud._omlijn(img)
	for q in [[9, 28, 6], [14, 36, 9], [20, 50, 7], [40, 38, 10], [35, 48, 6], [45, 28, 7], [33, 73, 5], [40, 83, 7], [51, 90, 6], [66, 93, 5]]: _pegel(img, q[0], q[1], q[2], 2)
	return Art.Plaat.new(img, -X, 0)

## Na het rijm hangt er een lijn vol natte wol door het hoekje.
static func waslijn(_p := {}) -> Art.Plaat:
	var img := _beeld()
	for x in range(20, 150):
		var t := (x - 20) / 140.0
		_px(img, x, roundi(118.0 - 58.0 * t + 22.0 * sin(PI * t)), WIT[1])
	for q in [[40, 0], [66, 1], [92, 2], [118, 3], [138, 4]]:
		var t: float = (q[0] - 20) / 140.0
		var y := roundi(118.0 - 58.0 * t + 22.0 * sin(PI * t))
		var rij: Array = [Palet.LILA, Palet.MINT, Palet.GEEL, Palet.BLAUW, Palet.ROZE][q[1]]
		var los := _doek(270, 360)
		match q[1]:
			0, 3:                                                      # een want
				_ov(los, q[0], y + 10, 6, 8, rij[2])
				_ov(los, q[0] + 6, y + 9, 3, 3.6, rij[2])
				for a in range(-5, 6): for j in 4: _px(los, q[0] + a, y + j, WIT[0] if (a + 9) % 2 else rij[1])
			1:                                                         # een das
				for j in 34: for a in range(-4, 5): _px(los, q[0] + a, y + j, rij[1] if j / 4 % 2 else WIT[0])
				for a in range(-4, 5, 2): for j in 3: _px(los, q[0] + a, y + 34 + j, rij[2])
			2:                                                         # een bontmuts
				_ov(los, q[0], y + 9, 9, 9, rij[2])
				for a in range(-9, 10): for j in 4: _px(los, q[0] + a, y + 12 + j, Bontmuts.BONT[1] if (a + 9) % 3 else Bontmuts.BONT[2])
				for a in range(-9, 10): for j in 4: _px(los, q[0] + a, y + 16 + j, Color(0, 0, 0, 0))
				for a in [-8, 8]:                                  # de oorflappen, met een kwastje
					_ov(los, q[0] + a, y + 18, 3, 6, Bontmuts.BONT[1])
					for j in 5: _px(los, q[0] + a, y + 24 + j, rij[2])
			4:                                                         # een sok
				for j in 13: for a in range(-3, 4): _px(los, q[0] + a, y + j, rij[1] if j % 5 < 3 else WIT[0])
				_ov(los, q[0] + 3, y + 13, 6, 3.4, rij[2])
		los = Oud._omlijn(los)
		img.blend_rect(los, Rect2i(0, 0, 270, 360), Vector2i.ZERO)
		for a in [-3, 3]: for j in 3: _px(img, q[0] + a, y - 1 + j, Palet.HOUT[1])
	return _snij(img)

## De paal links, van de vloer tot het dak, met opgewaaide sneeuw aan zijn voet en rijp erop.
static func paal(_p := {}) -> Art.Plaat:
	var v: Array = Oud.balk({"as": "y", "lang": 150, "dik": 5, "zaad": 5, "donker": 0.12})
	if na():
		for q in v: if q["y"] < 40: q["k"] = (q["k"] as Color).lerp(Palet.HOUT[6], 0.35 if Ruis.vlek(q["x"] + q["z"], q["y"], 5.0, 3) < 0.9 - q["y"] / 50.0 else 0.0)
		return Art.bak(v)
	for q in v:
		var r := Ruis.vlek((q["x"] - q["z"]) * 1.5, q["y"], 5.0, 3)
		if q["y"] < 46 and r > 0.40 + q["y"] / 90.0: q["k"] = S[1 if r > 0.6 else 2]
	return _in(Art.bak(v), [[-30, 0], [-12, -10], [6, -6], [26, 14]], 16.0, 2)

## Een lantaarn aan een haak aan de paal: hij brandt altijd, want het is hier donker onder de balken.
static func lamp(_p := {}) -> Art.Plaat:
	var img := _doek(20, 32)
	for x in range(0, 11): _px(img, x, 2, Palet.STEEN[5])
	for y in range(2, 8): _px(img, 10, y, Palet.STEEN[5])
	for y in range(8, 12): for x in range(10 - (y - 7) * 2 + 1, 11 + (y - 7) * 2 - 1): _px(img, x, y, Palet.BLAUW[3])
	for y in range(12, 22): for x in range(5, 16): _px(img, x, y, Palet.LICHT_D if x in [5, 15] or y in [12, 21] else Palet.LICHT)
	for y in range(12, 22): for x in [4, 10, 16]: _px(img, x, y, Palet.BLAUW[3])
	for y in range(14, 20): for x in range(8, 13): _px(img, x, y, Palet.LICHT)
	for x in range(4, 17): for y in range(22, 25): _px(img, x, y, Palet.BLAUW[3] if y < 24 else Palet.BLAUW[4])
	img = Oud._omlijn(img)
	if not na():
		for x in range(4, 17): for j in 2 + int(x > 6 and x < 14): _px(img, x, 9 - j + absi(x - 10) / 3, S[0])
	return Art.Plaat.new(img, 0, 0)

static func zolderbrief(_p := {}) -> Array: return Oud.zolderbrief({})

## Het laatste stuk van de trapleuning, langs het gat omlaag (loopt langs z, zakt met de treden mee).
static func leuning(_p := {}) -> Art.Plaat:
	var v: Array = []
	for i in 5:
		var z := 83 + i * 9
		var y := -i * 6
		Vorm.bx(v, 67, y - 8, z, 2, 20, 2, Palet.HOUT[2 if i else 3])
	for z in range(83, 126):
		var y := 10 - roundi((z - 83) * 6.0 / 9.0)
		Vorm.bx(v, 66, y, z, 3, 2, 1, Palet.HOUT[1])
	Vorm.bx(v, 66, -4, 80, 3, 17, 3, Palet.HOUT[3])
	Vorm.ell(v, 67, 14.6, 81, 2.3, 2.2, 2.3, Palet.ROOD[2], {"e": 2.2})
	var uit: Array = []
	for q in v: if q["y"] >= (0 if not na() else 0) - maxi(0, q["z"] - 83): uit.append(q)
	if na(): return Art.bak(uit)
	return Art.bak(uit)

# ------------------------------------------------------------------ baan, draad en slee

static func _raam_binnen(x: float, y: float, r := R) -> bool:
	var a := (x - VOET.x) / 2.0
	return Vector2(a - RAAM.x, (a - (y - VOET.y)) / 2.0 - RAAM.y).length() < r

## De baan zelf zit in de plaat. spoor: twee sporen van de slee, van boven tot in het raam.
static func helling(p := {}) -> Art.Plaat:
	if na() or not p.get("spoor", false): return leeg() if not p.get("spoor", false) else _twee(func(b): return leeg() if b else helling_spoor())
	return helling_spoor()
static func helling_spoor() -> Art.Plaat:
	var img := _beeld()
	for w0: float in [-7.0, 6.0]:
		for px in range(58, 226):
			var u := (px - VOET.x) / 2.0
			var w := Heuvel.midden(u) + w0 + 1.2 * sin(u * 0.13)
			if w < absf(u): continue
			var q := Heuvel.pixel(u, w)
			if px < 76 and px % 4 > (px - 58) / 5: continue
			for j in 4: _px(img, px, roundi(q.y) + j, [S[4], S[5], S[4], S[0]][j])
	return _snij(img)

## De rode draad: komt uit het dal, over de rand van het raam, langs de baan omhoog naar de pennen van Wolle (staplek gast). los: het eind ligt in een krul.
static func rode_draad(p := {}) -> Art.Plaat:
	return _twee(func(b): return _draad(b, p.get("los", false)))
static func _draad(b: bool, los: bool) -> Art.Plaat:
	var img := _beeld()
	var l: Array
	if b: l = [[208, 176], [200, 184], [193, 194], [190, 210], [178, 222], [160, 214], [140, 200], [118, 198], [100, 190], [84, 176]]
	else: l = [[206, 172], [202, 184], [190, 186], [172, 176], [154, 163], [134, 150], [116, 136], [100, 126]]
	if los: l += [[88, 168], [72, 172], [66, 180], [76, 186], [86, 181], [80, 175], [72, 179]] if b else [[92, 130], [84, 142], [70, 146], [60, 140], [66, 133], [76, 135], [74, 142]]
	else: l += [[76, 170], [70, 160]] if b else [[90, 120], [80, 116], [73, 112]]
	for i in l.size() - 1:
		var c := Vector2(l[i][0], l[i][1])
		var d := Vector2(l[i + 1][0], l[i + 1][1])
		var v0 := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var v1 := Vector2(l[mini(l.size() - 1, i + 2)][0], l[mini(l.size() - 1, i + 2)][1])
		var n := int(c.distance_to(d) * 2.0)
		for t in n:
			var q := c.cubic_interpolate(d, v0, v1, float(t) / n).round()
			if img.get_pixel(int(q.x), int(q.y) + 2).a < 0.1: _px(img, int(q.x), int(q.y) + 2, Color(S[5], 0.55) if not b else Color(0.3, 0.2, 0.25, 0.35))
			_px(img, int(q.x), int(q.y) + 1, Palet.ROOD[3])
			_px(img, int(q.x), int(q.y), Palet.ROOD[1] if (t / 5) % 3 == 0 else Palet.ROOD[2])
	return _snij(img)

static func _dier(wie: String, houding: String, r: int) -> Art.Plaat:
	var pad := "res://../../spel/beeld/dieren/" + wie
	var pl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen
	var n := "%s/%s/%d" % [wie, houding, r]
	if not pl.has(n): n = "%s/rust/%d" % [wie, r]
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	img.convert(Image.FORMAT_RGBA8)
	var q: Dictionary = pl[n]
	return Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

## De slee met Wolle achterop (Komma en jij zitten er zelf voor: de stap `zit` in het script): 0 glijdt, 1 neemt vaart, 2 schiet door het raam, 3 klein boven de daken.
static func sleerit(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	if k < 0: return leeg()
	var m: Vector2i = [Vector2i(96, 158), Vector2i(156, 182), Vector2i(212, 176), Vector2i(60, 110)][k]
	var img := _beeld()
	var slee: Array = load("res://voorwerpen/afl3.gd").tabel()["slee_klein"].call({"lang": 8})
	slee = Oud._kantel(slee, "xy", [-0.20, -0.12, 0.20, 0.0][k], Vector2(0, 0))
	var wolle := _dier("schaap", ["schrikA", "schrikB", "schrikA", "juichA"][k], 0)
	if k < 3:
		for i in [14, 34, 30][k]:                                       # opstuivende sneeuw achter de slee
			var a := Ruis.punt(i, 1, 3 + k)
			var g: Array = [["ww", "ws"], [".ww.", "wwws", "wwss", ".ss."], ["w"]][i % 3]
			var q := Teken.vel(g, {"w": S[0], "s": S[4]}, 0, 0)
			img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), m + Vector2i(roundi(-14.0 - a * [30, 62, 56][k]), roundi(2.0 - a * [22, 34, 6][k] + (Ruis.punt(i, 2, 4) - 0.6) * [16, 26, 26][k])))
	var s := Art.bak(slee)
	for q: Array in [[s, 0, 0], [wolle, -21, [-25, -23, -17, -21][k]]]:
		var pl: Art.Plaat = q[0]
		img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), m + Vector2i(q[1] + pl.dx, q[2] + pl.dy))
	if k == 3:                                                      # heel klein, in de lucht boven het plein
		var r := img.get_used_rect()
		var klein := img.get_region(r)
		klein.resize(maxi(1, r.size.x * 2 / 5), maxi(1, r.size.y * 2 / 5), Image.INTERPOLATE_NEAREST)
		img = _beeld()
		img.blit_rect(klein, Rect2i(Vector2i.ZERO, klein.get_size()), Vector2i(214, 128))
	return _snij(img)

# ------------------------------------------------------------------ bij het raam

## De duif op de rand, met een sjaaltje. 0 zit, 1 koert, 2 en 3 rilt, 4 schrikt (veer los), 5 tot 7 de veer dwarrelt naar buiten, 8 kijkt hem na.
static func duif(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _doek(96, 60)
	var g: Array = Palet.STEEN
	var x: int = 22 + (1 if k == 2 else (-1 if k == 3 else 0))
	const Y := 44
	var bol := 1.5 if k in [1, 2, 3] else 0.0
	for i in 9: for j in 3: _px(img, x - 11 - i, Y - 5 + i / 2 + j, g[4 if j else 3])                        # staart
	_ov(img, x - 1, Y - 6, 10 + bol, 7.4 + bol, g[3])
	_ov(img, x + 1, Y - 8, 8 + bol, 5 + bol, g[2])
	_ov(img, x + 6, Y - 6, 5 + bol, 5.4 + bol, Palet.ROZE[1])
	if k == 4: 
		_ov(img, x - 6, Y - 17, 4, 9, g[3])
		_ov(img, x - 7, Y - 18, 2.4, 7, g[1])
	else:
		_ov(img, x - 4, Y - 6, 7.4, 4.6, g[4])
		for i in 3: _ov(img, x - 6 - i, Y - 7 + i * 2, 4, 1.0, g[2])
	var kx := x + 8 + (1 if k == 1 else 0) + (2 if k >= 5 else 0)
	var ky := Y - 18 + (3 if k == 1 else 0) - (2 if k == 4 else 0)
	_ov(img, kx - 1, ky + 5, 4.4, 5, g[3])
	_ov(img, kx, ky, 5.6, 5.2, g[3])
	_ov(img, kx + 1, ky - 1.4, 4, 3, g[2])
	_ov(img, kx, ky + 6, 5.6, 2.4, Palet.ROOD[2])                      # sjaal
	for j in 7: for a in 3: _px(img, kx - 5 + a, ky + 7 + j, Palet.ROOD[1] if j / 2 % 2 else Palet.ROOD[2])
	if k == 1: for q in [[1, 0], [2, 1], [3, 1], [4, 0]]: _px(img, kx + q[0] - 1, ky - 1 + q[1], OOG)
	else:
		_ov(img, kx + 2, ky - 0.5, 1.9, 1.9, WIT[0])
		for a in 2: for j in 2: _px(img, kx + 2 + a, ky - 1 + j, OOG)
	for a in 3: _px(img, kx + 6 + a, ky + 1 + a / 2, Palet.HERFST[2])
	_px(img, kx + 6, ky + 2, Palet.HERFST[3])
	for q in [2, 6]: for j in 2: _px(img, x - 2 + q, Y + 1 + j, Palet.HERFST[2])
	img = Oud._omlijn(img)
	if k >= 4 and k < 9:                                              # de veer
		var v: Vector2 = [Vector2(12, 14), Vector2(36, 10), Vector2(52, 18), Vector2(68, 12), Vector2(80, 22)][k - 4]
		var s: float = [0.4, -0.5, 0.5, -0.4, 0.3][k - 4]
		var veer := _doek(96, 60)
		var n := 14 if k < 7 else 9
		for i in n:
			var q := v + Vector2(i - 6, (i - 6) * s + absf(i - n / 2.0) * 0.2)
			for j in range(-2 if i > 3 and i < n - 2 else 0, 3 if i > 2 and i < n - 2 else 1): _px(veer, roundi(q.x), roundi(q.y) + j, WIT[0] if j < 0 else (g[4] if j == 0 else g[1]))
		veer = Oud._omlijn(veer)
		img.blend_rect(veer, Rect2i(0, 0, 96, 60), Vector2i.ZERO)
	return Art.Plaat.new(img, -x + (x - 22), -Y - 2)

## De gebreide trap: vast aan een paaltje in de sneeuw, over de rand van het raam en dan omlaag naar het plein.
## 0 hangt, 1 en 2 rekt, 3 tot op straat, 4 kort en krullend, 5 springt op.
static func woltrap(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _beeld()
	var kl: Array = [Palet.ROZE[2], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[1], Palet.ROOD[1]]
	# van het paaltje (234, 226) over de rand (230, 204) naar buiten
	var pad: Array = [Vector2(236, 228), Vector2(231, 206)]
	pad.append_array([[Vector2(226, 194), Vector2(223, 186)], [Vector2(225, 191), Vector2(221, 180)], [Vector2(224, 188), Vector2(218, 175)],
		[Vector2(221, 186), Vector2(210, 168)], [Vector2(228, 202), Vector2(227, 200)], [Vector2(228, 188), Vector2(218, 194)]][k])
	var lengte := 0.0
	for i in 3: lengte += pad[i].distance_to(pad[i + 1])
	var n := int(lengte * 2.0)
	var treden := 6
	var punten: Array = []
	for t in n + 1:                                                 # punten op gelijke afstand
		var af := t * 0.5
		var i := 0
		while i < 2 and af > pad[i].distance_to(pad[i + 1]):
			af -= pad[i].distance_to(pad[i + 1])
			i += 1
		punten.append((pad[i] as Vector2).lerp(pad[i + 1], minf(1.0, af / maxf(0.1, pad[i].distance_to(pad[i + 1])))))
	for t in treden:
		var i := int((t + 0.5) / treden * n)
		var q: Vector2 = punten[i]
		var breed := lerpf(10.0, 2.0 if k == 3 else 6.0, float(i) / n)
		for j in (2 if breed > 4.0 else 1): Oud._lijn(img, q + Vector2(-breed, -breed * 0.45 + j), q + Vector2(breed, breed * 0.45 + j), kl[t % 5])
	for i in punten.size():
		var q: Vector2 = punten[i]
		var ver := float(i) / punten.size()
		var breed := lerpf(10.0, 2.0 if k == 3 else 6.0, ver)
		var kleur: Color = Palet.LILA[4] if (i / 5) % 2 else Palet.LILA[1]
		for s in [-1, 1]: for a in (3 if ver < 0.7 else 2): _px(img, roundi(q.x + s * breed) + a - 1, roundi(q.y + s * breed * 0.45), kleur)
	img = Oud._omlijn(img)
	for y in 13: for a in 4: _px(img, 234 + a, 221 + y, Palet.HOUT[2 if a > 1 else 4])      # het paaltje met een dikke knoop
	_ov(img, 236, 226, 6, 3, Palet.ROZE[2])
	_ov(img, 237, 225, 4, 1.6, Palet.ROZE[1])
	return _twee(func(b): return _snij(img, Vector2i(234, 230)) if b else _in(_snij(img, Vector2i(234, 230)), [[-14, 2], [0, 0], [14, 5]], 5.0, 3))

# ------------------------------------------------------------------ half in de sneeuw

## De gouden spiegel, tot zijn middel in de sneeuw en beslagen. 0 gewoon, 1 een gezicht komt op, 2 met een baard van sneeuw, 3 knipoog,
## 4 hij houdt een sneeuwbal op, 5 de bal komt eraan, 6 plets tegen het glas, 7 hij zakt omlaag.
static func spiegel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _twee(func(b):
		var v := _lijst(k, b)
		if b: return Art.bak(v)
		var pl := Art.bak(_half(v, 11))
		return _in(_kap(pl, 3), [[-40, 2], [-24, -8], [-4, -5], [12, 2], [28, 2], [46, 16]], 15.0, 4))

static func _lijst(k: int, b: bool) -> Array:
	var v: Array = []
	var g: Array = Palet.GEEL.slice(2)
	const H := 35
	for x in [-12, 11]:
		Vorm.bx(v, x, 0, -5, 2, 2, 11, Palet.HOUT[4])
		Vorm.bx(v, x, 2, -1, 2, 22, 2, Palet.HOUT[4])
		Vorm.bx(v, x, 24, -1, 2, 2, 2, g[0])
	for x in range(-10, 11):
		for y in range(3, H + 1):
			var boog := Vector2(x, maxf(0.0, y - (H - 10))).length()
			if boog > 10.4: continue
			if boog > 8.2 or y < 5:
				v.append({"x": x, "y": y, "z": 0, "k": g[1]})
				v.append({"x": x, "y": y, "z": 1, "k": g[0] if (x + y) % 5 else g[2]})
			else: v.append({"x": x, "y": y, "z": 0, "k": _glas(x, y - 22, k, b)})
	for q in [[-1, 1], [0, 2], [1, 1]]: Vorm.bx(v, q[0] * 2 - 1, H, 0, 2, 1 + q[1], 2, g[0])
	return v

## Wat er in het glas te zien is; (0, 0) is het midden van de bovenste helft.
static func _glas(x: int, y: int, k: int, b: bool) -> Color:
	var wasem := Color("#F2F5F9")
	var glas := Color("#E9F7F9") if posmod(x - y, 15) in [3, 4, 5, 8] else Color("#BCDDE8")
	if k == 0:
		if b: return glas
		return wasem if Vector2(x * 1.1, y - 1).length() > 5.6 + (Ruis.vlek(x, y, 3.0, 4) - 0.5) * 3.0 else glas
	var lucht := Color("#A9CBDB")
	if k >= 5:                                                      # een bal vlak voor het glas
		var by := 0 if k < 7 else -4
		var r: float = [6.2, 7.6, 6.4][k - 5] + (Ruis.punt(x, y, 3) * 2.4 if k > 5 else 0.0)
		if Vector2(x, y - by).length() < r: return S[0] if Vector2(x - 1, y - by - 1).length() < r * 0.6 else S[2]
		if k == 7 and absi(x) < 3 and y > 0: return S[2]
		return lucht
	# een beslagen spiegelbeeld: een bol kopje met twee oren, zodat elk dier zichzelf erin ziet
	if k == 4 and Vector2(x - 5, y + 3).length() < 4.2: return S[0] if Vector2(x - 6, y + 2).length() < 3.0 else S[3]
	var vacht := Color("#E2A877")
	var g := y + 1                                                   # het kopje zit iets onder het midden
	if k > 1 and g < -1 and absf(x) < 6.6 - absf(g + 3) * 0.55: return S[0] if (x * 2 + g + 40) % 5 else S[2]       # de baard
	if Vector2(x / 6.2, g / 5.4).length() < 1.0:
		if x in [-4, -3, 3, 4] and g in [1, 2] and not (k == 3 and x > 0 and g == 2): return OOG
		if absi(x) < 2 and g in [-1, 0] and not (absi(x) == 1 and g == -1): return OOG
		return Color("#F8E3C8") if g < 1 else vacht
	for s in [-1, 1]:
		var oor := Vector2(x - s * 4.6, g - 5.4).length()
		if oor < 2.9: return Color("#F8E3C8") if oor < 1.3 else vacht
	return lucht

## Het hobbelpaard ligt op zijn ijzers als een slee. 0 ligt, 1 voorover, 2 achterover, 3 en 4 schiet een eindje vooruit, met plezier.
static func paard(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _twee(func(b):
		if b: return Art.bak(Oud.hobbelpaard({"beeld": k}))
		var v: Array = Oud.hobbelpaard({"beeld": 3 if k == 4 else 0})
		for q in v: if q["k"] == WIT[0]: q["k"] = Color("#F7E8CF")
		if k != 4: v = Oud._kantel(v, "xy", [-0.10, -0.24, 0.06, -0.12, 0.0][k], Vector2(0, 8))
		var pl := Art.bak(_half(v, 5 if k != 4 else 4))
		if k < 3: return _in(pl, [[-48, 0], [-32, -7], [-12, -3], [6, 5], [26, 8], [46, 20]], 15.0, 5)
		var d := Vector2i(5, 3) if k == 3 else Vector2i(8, 4)
		var wolk := _doek(110, 60)
		for i in 26:
			var a := Ruis.punt(i, 1, k)
			_ov(wolk, 14 + a * 78.0, 48 - a * 4.0 - Ruis.punt(i, 2, k) * 24.0 * (1.0 - absf(a - 0.35)), 1.0 + Ruis.punt(i, 3, k) * 2.6, 1.0 + Ruis.punt(i, 4, k) * 2.0, S[i % 2])
		return Oud._stapel([Art.Plaat.new(wolk, -66, -44), _in(Art.Plaat.new(pl.img, pl.dx + d.x, pl.dy + d.y), [[-40, 0], [-20, -2], [2, 3], [22, 7], [38, 8], [54, 20]], 15.0, 6)]))

## De blauwe kist, tot zijn slot in de sneeuw. Beelden als bij de gewone zolder: 1 en 2 oogjes, 3 tot 6 de sok op zijn veer.
static func kist(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _twee(func(b):
		var v: Array = Oud.reiskist({"beeld": k})
		if b: return Art.bak(v)
		var op: Array = []
		for q in _half(v, 5):
			op.append(q)
		var pl := Art.bak(op)
		var laag: Array = []
		if k == 0:                                                       # een kussen sneeuw op het deksel
			for x in range(-12, 12):
				for z in range(-5, 5):
					var d := Vector2(x / 12.5, (z + 0.5) / 5.4).length() + (Ruis.vlek(x, z, 4.0, 2) - 0.5) * 0.4
					if d > 1.0: continue
					var top := roundi(sqrt(maxf(0.0, 1.0 - pow(z / 6.6, 2.0))) * 5.4)
					for y in 1 + int(d < 0.75) + int(d < 0.4): laag.append({"x": x, "y": 5 + top + y, "z": z, "k": S[0]})
		var lijst := [pl]
		if not laag.is_empty(): lijst.append(Art.bak(laag, false))
		return _in(Oud._stapel(lijst), [[-56, -8], [-40, -11], [-22, 2], [-2, 9], [16, 17], [34, 9], [56, 6]], 15.0, 7))

## De paspop: een sneeuwpop met haar eigen paarse hoed. 0 staat, 1 en 2 wiegt, 3 knijpt haar ogen dicht van plezier, 4 en 5 wuift zich koelte toe.
## Na het rijm is ze weer een pop.
static func paspop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _twee(func(b):
		if b:
			var oud = Oud.paspop({"beeld": [0, 1, 2, 4, 3, 1][k]})
			return oud if oud is Art.Plaat else Art.bak(oud)
		var g := _doek(90, 110)                                              # voetpunt (45, 100)
		var s: int = [0, 2, -2, 0, 1, -1][k]
		var x := 45 + s
		const K := 41                                                        # rij van de kop
		for kant in [-1, 1]:                                                # kleerhangers als armen
			var a := Vector2(45 + kant * 11, 66)
			var zw: int = 0 if k < 4 or kant < 0 else (-14 if k == 4 else -5)
			var c := a + Vector2(kant * 16, -8 + zw)
			for j in 2: Oud._lijn(g, a + Vector2(0, j), c + Vector2(0, j), Palet.HOUT[4 if j else 3])
			for q in [Vector2(kant * 5, -4), Vector2(kant * 5, 3)]: Oud._lijn(g, c, c + q, Palet.HOUT[4])
		var delen: Array = [[45, 86, 20, 17], [45 + s / 2, 62, 15, 14], [x, K, 12.4, 12]]
		for q in delen:
			var los := _doek(90, 110)
			_bal(los, q[0], q[1], q[2], q[3])
			los = Oud._omlijn(los)
			g.blend_rect(los, Rect2i(0, 0, 90, 110), Vector2i.ZERO)
		for a in range(-13, 14):                                            # een reep van haar jurk als das
			for j in 6: _px(g, x + a, 51 + j - absi(a) / 5, Palet.MINT[1 if j < 2 else (3 if j == 5 else 2)])
		for j in 18: for a in 7: _px(g, x + 5 + a, 55 + j, Palet.MINT[3] if a == 0 else (WIT[0] if j > 15 else Palet.MINT[2 if posmod(j, 6) > 1 else 1]))
		for q in [[44, 62], [44, 71], [44, 82], [44, 92]]:
			_ov(g, q[0], q[1], 1.6, 1.6, Palet.GEEL[3])
			_px(g, q[0], q[1] - 1, Palet.GEEL[1])
		for d in [-5, 5]:
			if k >= 3: for q in [[-2, 1], [-1, 0], [0, 0], [1, 0], [2, 1]]: _px(g, x + d + q[0], K - 1 + q[1], OOG)
			else:
				for a in 3: for j in 4: if not (a != 1 and j in [0, 3]): _px(g, x + d - 1 + a, K - 3 + j, OOG)
				_px(g, x + d, K - 2, WIT[0])
			for a in 3: _px(g, x + (d * 8) / 5 - 1 + a, K + 3, Palet.ROZE[1])
		for i in 8: for j in 3 - i / 3: _px(g, x - 1 + i, K + 1 + j + i / 4, Palet.HERFST[1 if j == 0 else 2])
		for q in [[-4, 5], [-3, 6], [-2, 7], [-1, 7], [0, 7], [1, 7], [2, 7], [3, 6], [4, 5]]: _px(g, x + q[0], K + 1 + q[1], OOG)
		var hoed: Array = []
		Oud._hoed(hoed, 0, 0, 0, 0)
		var hp := Art.bak(hoed)
		hp = Art.Plaat.new(hp.img, hp.dx + s, hp.dy - 77 + (2 if k == 3 else 0))
		return _in(Oud._stapel([Art.Plaat.new(g, -45, -100), hp]), [[-40, 2], [-22, -4], [0, 0], [22, -5], [38, 2]], 14.0, 8))

## Knoopje de spin breit een want met acht duimen (dezelfde als op de gewone zolder). beeld 0 tot 3.
static func spin(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var draad := 62
	var oud: Art.Plaat = Oud.spin({"draad": draad, "beeld": k})
	var img := _doek(30, 27)
	var r: Array = [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]]
	for i in 8:
		var kant := -1 if i % 2 else 1
		var x: float = 14.5 + kant * [8.4, 10.0, 9.6, 7.4][i / 2]
		_ov(img, x, 8.5 + (i / 2) * 4.4, 3.8, 1.9, r[1])
		_ov(img, x, 8.0 + (i / 2) * 4.4, 3.0, 1.0, r[0])
	_ov(img, 14.5, 14, 7.4, 9.4, r[2])
	_ov(img, 15, 13.4, 6.8, 8.8, r[1])
	for y in [10, 11, 15, 16]: for x in range(8, 22): if img.get_pixel(x, y).a > 0.5 and (x + y) % 2: img.set_pixel(x, y, WIT[0])
	for y in range(2, 6): for x in range(9, 21): img.set_pixel(x, y, WIT[0 if x % 2 else 2])
	img = Oud._omlijn(img)
	return Oud._stapel([oud, Art.Plaat.new(img, oud.dx + 18 + [0, 1, 0, -1][k] - 15, oud.dy + draad + 18 + [0, 0, 1, 0][k] - 2)])

# ------------------------------------------------------------------ wat beweegt

## Voor het rijm: een glinstering op ijs. Erna: een druppel die uit de balken valt en beneden in een kring uitloopt. nr kiest welke, zes beeldjes.
static func glim(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var nr: int = p.get("nr", 0)
	return _twee(func(b):
		var val: int = [142, 128, 118, 150][nr]
		var img := _doek(15, val + 8)
		if not b:
			var f := (k + nr * 2) % 6
			if f < 3:
				var l: int = [1, 3, 1][f]
				for i in l + 1: for d: Vector2i in [Vector2i(i, 0), Vector2i(-i, 0), Vector2i(0, i), Vector2i(0, -i)]: _px(img, 7 + d.x, [4, 96, 50, 26][nr] + d.y, S[0])
			return Art.Plaat.new(img, -7, -4)
		var f := (k + nr) % 6
		if f < 4:
			var y: int = [2, 8, val * 4 / 10, val * 85 / 100][f]
			for j in 4: for a in range(-1, 2): if j > 0 or a == 0: _px(img, 7 + a, y + j, IJS[1 if a > 0 else 2])
		else:
			var r := 3.0 if f == 4 else 6.0
			for a in 24:
				var h := TAU * a / 24.0
				_px(img, 7 + roundi(cos(h) * r), val + roundi(sin(h) * r * 0.45), IJS[0])
			if f == 4: for d in [-3, 3]: _px(img, 7 + d, val - 4, IJS[1])
		return Art.Plaat.new(img, -7, -4))

static func emmer(p := {}) -> Array:
	var v: Array = []
	var rij: Array = p.get("rij", Palet.MINT)
	for y in 8:
		var r := 3.2 + y * 0.22
		for x in range(-6, 7): for z in range(-6, 7):
			var d := Vector2(x, z).length()
			if d <= r and (d > r - 1.2 or y in [0, 6]): v.append({"x": x, "y": y, "z": z, "k": IJS[2] if d <= r - 1.2 and y == 6 else rij[1 if y == 7 else (3 if y == 3 else 2)]})
	for i in 9: Vorm.bx(v, 5, 7 - roundi(sin(PI * i / 8.0) * 3.0), i - 4, 1, 1, 1, Palet.STEEN[4])
	return v
## De dweil: een stok tegen de muur met een natte pruik eraan.
static func dweil(_p := {}) -> Art.Plaat:
	var img := _doek(40, 100)
	for j in 58: for a in 3: _px(img, 10 + a + j * 10 / 58, 24 + j, Palet.HOUT[[1, 2, 4][a]])
	for i in 9:
		var x := 12 + i * 2
		for j in 14 + Ruis.heel(i, 1, 2) % 5: for a in 2: _px(img, x + a + (i - 4) * j / 18, 80 + j, WIT[(i + j / 5) % 3])
	for a in range(13, 29): for j in 4: _px(img, a, 78 + j, Palet.BLAUW[2 if j < 2 else 3])
	return Art.Plaat.new(Oud._omlijn(img), -21, -96)

## Vooraan rechts: twee hoedendozen tot hun buik in de sneeuw.
static func dozen(_p := {}) -> Art.Plaat:
	var a := Art.bak(Oud.hoedendoos({"r": 7.0, "hoog": 11, "rij": Palet.ROZE}))
	var pl := Art.Plaat.new(a.img, a.dx + 258, a.dy + 364)
	if na(): return pl
	return _in(_kap(pl, 3), [[196, 366], [214, 357], [236, 350], [256, 353], [276, 342]], 22.0, 9)
