# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen van de boomhut als centrale van de praatlijn (aflevering 2). Boven staat wat nieuw is; onder "van de boomhut" staat wat uit plekken/boomhut
## is overgenomen (de uil, de mand met zijn eekhoorn, bladeren, de ladder).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const TOUW := [Color("#EBD3A4"), Color("#D3B384"), Color("#B08F68")]
const BAST := [Color("#C9A184"), Color("#B48A6C"), Color("#9C7459"), Color("#83604F"), Color("#6B4E45")]
const NOOT := [Color("#A87862"), Color("#8E6354"), Color("#76514A"), Color("#614341"), Color("#4E373A")]      ## het donkere hout van de kast
const KLIM := [Color("#A9CFA0"), Color("#86B68F"), Color("#689C80"), Color("#508372"), Color("#406C66"), Color("#355A5A")]   ## klimop blijft in de herfst groen
const SNOER := [Palet.ROOD, Palet.BLAUW, Palet.GEEL, Palet.MINT, Palet.ROZE]
const SOORT := ["hoed", "klok", "tent", "put", "anker"]

const LEVEND := ["vlag", "uil", "zwerm", "dwarrel", "paraplu", "maanbal"]

static func tabel() -> Dictionary:
	return {"reus": reus, "kruin": kruin, "blad_boven": blad_boven, "zijboom": zijboom, "muurtje": muurtje, "kast": kast, "draden": draden, "waaier": waaier, "paraplu": paraplu,
		"deur": deur, "blik": blik, "lijnblik": lijnblik, "vlag": vlag, "stokken": stokken, "stokbrief": stokbrief, "klimop": klimop, "hijspaal": hijspaal, "bal_tjilp": bal_tjilp, "maanbal": maanbal,
		"uil": uil, "mand": mand, "touwladder": touwladder, "dwarrel": dwarrel, "zwerm": zwerm, "dakschip": dakschip, "heg_ver": heg_ver, "schaduwvlek": schaduwvlek, "lantaarn": lantaarn}

# ------------------------------------------------------------------ hulp

## Een punt in het vlak dat recht naar je toe kijkt: (px, py) pixels vanaf het voetpunt, `diep` voxels naar voren.
static func _vp(px: float, py: float, diep := 0.0) -> Vector3: return Vector3(px / 4.0 + diep, diep - py / 2.0, -px / 4.0 + diep)

static func _takp(v: Array, l: Array, r0: float, r1: float) -> void:
	_tak(v, l.map(func(q): var w := _vp(q[0], q[1], q[2] if q.size() > 2 else 0.0); return [w.x, w.z, w.y]), r0, r1)

## Een plaat met iets erbovenop: `rijen` letters op (px, py) vanaf het voetpunt. Groeit mee als het erbuiten valt.
static func _op(pl: Art.Plaat, rijen: Array, kl: Dictionary, px: int, py: int) -> Art.Plaat:
	var t := Teken.vel(rijen, kl)
	return _bij(pl, t.img, px, py)

static func _bij(pl: Art.Plaat, img: Image, px: int, py: int) -> Art.Plaat:
	var vak := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).merge(Rect2i(px, py, img.get_width(), img.get_height()))
	var uit := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - vak.position)
	uit.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(px, py) - vak.position)
	return Art.Plaat.new(uit, vak.position.x, vak.position.y)

## Een slappe draad van a naar c in een plaatje, `zak` px doorgezakt.
static func _draad(img: Image, a: Vector2, c: Vector2, zak: float, k: Color, k2: Color) -> void:
	var n := ceili(maxf(absf(a.x - c.x), absf(a.y - c.y)) + zak)
	var was := Vector2i(-99, -99)
	for i in n + 1:
		var t := float(i) / n
		var p := Vector2i(roundi(lerpf(a.x, c.x, t)), roundi(lerpf(a.y, c.y, t) + 4.0 * zak * t * (1.0 - t)))
		if p == was: continue
		was = p
		for d: Array in [[0, k], [1, k2]]:
			if p.x >= 0 and p.y + d[0] >= 0 and p.x < img.get_width() and p.y + d[0] < img.get_height(): img.set_pixel(p.x, p.y + d[0], d[1])

# ------------------------------------------------------------------ de boom

## De reuzenboom, nu van dichtbij: wortels op het dek, het gat van de uil, en de dikke tak waar de paraplu aan hangt. Voetpunt = midden van de stam.
static func reus(_p := {}) -> Array:
	var v: Array = []
	for y in range(0, 122):
		var r := 9.4 - y * 0.018 + (Ruis.vlek(y, 3.0, 20.0, 4) - 0.5) + maxf(0.0, 9 - y) * 0.42
		var mx := sin(y * 0.05) * 1.4
		for x in range(-16, 17):
			for z in range(-16, 17):
				var hoek := atan2(z, x)
				var rr := r + sin(hoek * 5.0) * (0.9 + maxf(0.0, 9 - y) * 0.16)
				var d := Vector2(x - mx, z + mx).length()
				if d > rr or d < rr - 2.4: continue
				var q := {"x": x, "y": y, "z": z, "k": BAST[2]}
				q["k"] = _schors(q, mx, -mx, 3)
				v.append(q)
	for q in v:
		var u: float = (q["x"] - q["z"]) * 0.7071
		if q["x"] + q["z"] < 4: continue
		var d := Vector2((u - 0.4) / 5.4, (q["y"] - 58.0) / 6.6).length()
		if d < 1.0: q["k"] = Color("#4E3B39")
		elif d < 1.36: q["k"] = BAST[0]
	_takp(v, [[12, -166], [52, -196], [108, -212], [170, -220], [236, -232]], 5.0, 2.0)
	_takp(v, [[14, -120, 3], [34, -134, 3], [46, -150, 2]], 1.8, 0.8)
	_takp(v, [[70, -203], [86, -190], [92, -184]], 1.4, 0.8)
	return v

## De boom ernaast, half buiten beeld: de brede tak waar Flap op ligt, en twee takken hoger met een vork voor zijn stokken. Voetpunt = de stam, op dekhoogte.
static func zijboom(_p := {}) -> Array:
	var v: Array = []
	for y in range(-90, 104):
		var r := 6.4 - y * 0.012
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.0: continue
				var q := {"x": x, "y": y, "z": z, "k": BAST[2]}
				q["k"] = _schors(q, 0, 0, 9)
				v.append(q)
	_takp(v, [[2, 6], [-24, 0], [-48, 0], [-66, 3]], 5.0, 4.0)
	_takp(v, [[-60, 2], [-70, -5], [-74, -14]], 1.6, 0.8)
	_takp(v, [[0, -60], [-22, -76], [-46, -84], [-60, -98]], 3.0, 1.2)
	_takp(v, [[0, -104], [-20, -120], [-40, -126], [-56, -140]], 2.8, 1.0)
	return v

# ------------------------------------------------------------------ wat er van het huisje over is

## De onderste planken van de twee achterste muren, afgebroken op allerlei hoogten, met binnen nog behang.
static func muurtje(_p := {}) -> Array:
	var v: Array = []
	for i in 39:
		var h := 3 + Ruis.heel(i / 4, 5, 2) % 6
		for y in h: v.append({"x": -1, "y": y, "z": 30 - i, "k": Palet.HOUT[4] if i % 4 == 0 else (Palet.ROZE[1] if y > 1 and y < h - 1 else Palet.HOUT[2])})
	for x in 22:
		var h := 2 + Ruis.heel(x / 4, 7, 3) % 5
		for y in h: v.append({"x": x, "y": y, "z": -9, "k": Palet.HOUT[4] if x % 4 == 0 else (Palet.ROZE[1] if y > 1 and y < h - 1 else Palet.HOUT[2])})
	return v

## De groene deur, los in haar post. Kijkt naar linksvoor (+z), voetpunt = midden van de drempel.
static func deur(_p := {}) -> Array:
	var v: Array = []
	var r := 6.5
	for x in range(-9, 10):
		for y in range(0, 28):
			var d := Vector2(x, y - 16.5).length() if y > 16.5 else absf(x)
			if d > r + 2.0: continue
			if d > r: Vorm.bx(v, x, y, 0, 1, 1, 3, Palet.WITHOUT[1])
			else: v.append({"x": x, "y": y, "z": 1, "k": Palet.MINT[3] if posmod(x, 4) else Palet.MINT[4]})
	for x in range(-3, 4):
		for y in range(-3, 4):
			var d := Vector2(x, y).length()
			if d < 3.3: v.append({"x": x, "y": 15 + y, "z": 1, "k": (Palet.WATER[1] if x + y < 1 else Palet.WATER[0]) if d < 2.3 else Palet.WITHOUT[0]})
	Vorm.bx(v, 4, 9, 2, 2, 2, 1, Palet.GEEL[3])
	# de post staat nog geschoord: een plank links en rechts, en een steunbalk naar achteren
	for x in [-10, 9]: Vorm.bx(v, x, 0, 0, 2, 9 if x < 0 else 14, 3, Palet.HOUT[4])
	Vorm.bx(v, -13, 0, 0, 3, 5, 2, Palet.HOUT[2])
	Vorm.bx(v, 11, 0, 0, 3, 8, 2, Palet.HOUT[2])
	Vorm.bx(v, -10, 0, 0, 21, 1, 3, Palet.HOUT[3])
	return v

# ------------------------------------------------------------------ de kast

const KX := 13              ## het voorvlak van de kast
## Donkere notenhouten kast, voorkant naar +x: een kap, een bord vol koperen gaatjes, een blad met knopjes, en kastdeurtjes. Er zitten nog ranken aan.
static func kast(_p := {}) -> Art.Plaat:
	var v: Array = []
	var z0 := -6
	var z1 := 26
	for y in 31:
		for z in range(z0, z1 + 1):
			var c: Color = NOOT[2] if z % 8 else NOOT[3]
			if y < 2 or y in [9, 10]: c = NOOT[3]
			if z in [z0, z0 + 1, z1, z1 - 1]: c = NOOT[1]
			v.append({"x": KX - 1, "y": y, "z": z, "k": c})
		for x in range(3, KX): v.append({"x": x, "y": y, "z": z1, "k": NOOT[2] if x % 4 else NOOT[3]})
	# bovenblad en kap
	Vorm.bx(v, 2, 30, z0 - 1, 13, 1, z1 - z0 + 3, NOOT[1])
	Vorm.bx(v, 3, 31, z0, 11, 1, z1 - z0 + 1, NOOT[0])
	Vorm.bx(v, KX, 28, z0 - 1, 1, 2, z1 - z0 + 3, NOOT[1])
	# het bord: licht vlak met gaatjes van koper
	for z in range(z0 + 2, z1 - 1):
		for y in range(12, 28): v.append({"x": KX - 1, "y": y, "z": z, "k": NOOT[4]})
	# het blad
	Vorm.bx(v, KX, 8, z0, 5, 1, z1 - z0 + 1, NOOT[3])
	Vorm.bx(v, KX, 9, z0, 5, 1, z1 - z0 + 1, NOOT[0])
	for i in 5: Vorm.bx(v, KX + 3, 10, z0 + 4 + i * 6, 1, 1, 2, SNOER[i][2])
	for z in [z0, z1 - 1]: Vorm.bx(v, KX + 3, 0, z, 2, 8, 2, NOOT[2])
	# twee deurtjes eronder
	for z in [z0 + 9, z0 + 21]: Vorm.bx(v, KX, 4, z, 1, 2, 1, Palet.GEEL[3])
	# ranken die zijn blijven zitten
	for q: Array in [[8, 31, 26, 3.4], [4, 30, 22, 3.0], [11, 26, 27, 2.6], [6, 22, 27, 2.4], [4, 32, -6, 3.2]]: Vorm.loof(v, q[0], q[1], q[2], q[3], q[3] * 0.8, q[3], KLIM, {"zaad": int(q[0] + q[1]), "ruw": 0.8})
	var pl := Art.bak(v)
	var gat := Teken.vel([".yYY.", "yYkkY", "YkkkO", "YkkkO", ".OOO."], {"y": Palet.GEEL[1], "Y": Palet.GEEL[2], "O": Palet.GEEL[4], "k": Color("#3B2B31")}).img
	for i in GATEN: for j in 3: 
		var q := _bord(i, j)
		pl = _bij(pl, gat, q.x - 2, q.y - 2)
	return pl

const GATEN := 7
## De pixel van gaatje i (van rechts naar links), rij j (van onder) op het bord, vanaf het voetpunt.
static func _bord(i: int, j: int) -> Vector2i:
	var z := -3 + i * 4
	return Vector2i((KX - z) * 2, KX + z - 2 * (14 + j * 5))

## De vijf snoeren met hun stekkers, voor het bord langs. 0 gewoon, 1 een eruit, 2 twee eruit, 3 gewisseld, 4 en 5 een vonk.
static func draden(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(90, 112, false, Image.FORMAT_RGBA8)
	var nul := Vector2(30, 76)                 # het voetpunt in het plaatje
	var in_ := [[0, 1], [2, 2], [3, 1], [5, 2], [6, 1]]
	if k >= 3: in_ = [[0, 1], [5, 2], [3, 1], [2, 2], [6, 1]]
	for i in 5:
		var z := -2 + i * 6
		var van := nul + Vector2((KX + 3 - z) * 2, KX + 3 + z - 20)
		var g := _bord(in_[i][0], in_[i][1])
		var naar := nul + Vector2(g) + Vector2(1, 1)
		if (k == 1 and i == 1) or (k == 2 and i in [1, 3]): naar += Vector2(3 if i == 1 else -4, 12)
		var rij: Array = SNOER[i]
		var eind := naar + Vector2(1, 5)
		var n := 40
		for stap in 2:                             # eerst de donkere rand, dan het snoer
			for s in n + 1:
				var t := float(s) / n
				var q := van.lerp(eind, t) + Vector2(3.0 * sin(PI * t), 7.0 * sin(PI * t) * (1.0 - t * 0.6))
				if stap == 0: img.fill_rect(Rect2i(roundi(q.x) - 1, roundi(q.y) - 1, 4, 4), rij[4])
				else: img.fill_rect(Rect2i(roundi(q.x), roundi(q.y), 2, 2), rij[2] if s % 6 < 4 else rij[1])
		img.fill_rect(Rect2i(int(naar.x) - 2, int(naar.y) - 2, 6, 8), rij[4])
		img.fill_rect(Rect2i(int(naar.x) - 1, int(naar.y) - 1, 4, 6), rij[2])
		img.fill_rect(Rect2i(int(naar.x) - 1, int(naar.y) - 1, 2, 5), rij[0])
	if k > 3:
		var g := nul + Vector2(_bord(2, 2))
		for q in [[0, -9], [1, -8], [-8, -4], [-7, -3], [9, -4], [8, -3], [0, 0], [1, 0], [0, 1], [1, 1], [-1, 0], [2, 0]] if k == 4 else [[-6, -9], [-5, -8], [7, -9], [6, -8], [0, -12], [0, -11], [-11, 0], [-10, 0], [11, 1], [10, 1], [0, 0], [1, 1]]:
			img.fill_rect(Rect2i(int(g.x) + q[0], int(g.y) + q[1], 2, 2), Palet.LICHT)
	return Art.Plaat.new(img, -int(nul.x), -int(nul.y))

## Van de kast naar waar het blikje hangt, en dan het beeld uit: [px, py] drie keer. plek.gd hangt er de blikjes aan.
const WAAIER := [[104, 146, 62, 74, 40, 40], [110, 142, 84, 96, 62, 74], [160, 120, 184, 86, 270, 44], [168, 116, 203, 68, 270, 14]]

## De waaier van draden, de paal van de paraplu en het touw aan de tak. Voetpunt (0, 0, 0) van de plek.
static func waaier(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 220, false, Image.FORMAT_RGBA8)
	var o := Vector2(135, 170)
	var kl: Color = Palet.HOUT[5]
	# van de kast naar de punten van de paraplu, en dan het beeld uit
	for q: Array in WAAIER:
		_draad(img, Vector2(q[0], q[1]), Vector2(q[2], q[3]), 3, kl, kl)
		_draad(img, Vector2(q[2], q[3]), Vector2(q[4], q[5]), 5, kl, kl)
	_draad(img, Vector2(172, 130), Vector2(270, 172), 8, kl, kl)
	for y in range(24, 122):
		for x in 4: img.set_pixel(134 + x, y, [Palet.HOUT[5], Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[5]][x])
	_draad(img, Vector2(136, 24), Vector2(140, 6), 0, TOUW[0], TOUW[2])
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

## De grote paraplu, van boven. 0 open, 1 er hangt een drup aan de rand, 2 half dicht, 3 dicht. Voetpunt = midden onder de kap.
static func paraplu(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var R: float = [23.0, 23.0, 14.0, 5.5][k]
	var H: float = [13.0, 13.0, 22.0, 30.0][k]
	var y0: float = [0.0, 0.0, -8.0, -14.0][k]
	for x in range(-25, 26):
		for z in range(-25, 26):
			var d := Vector2(x, z).length()
			var hoek := fposmod(atan2(z, x) + 0.2, TAU) / (TAU / 10.0)
			var u := hoek - floorf(hoek)
			var rand := R * (1.0 - 0.09 * sin(PI * u))
			if d > rand: continue
			var y := y0 + H * (1.0 - pow(d / R, 1.7)) - (1.2 * sin(PI * u) * d / R) + (z - x) * 0.05
			var c: Color = Palet.ROOD[2] if int(hoek) % 2 == 0 else Palet.WITHOUT[0]
			if d / R < 0.5 and int(hoek) % 2 == 0: c = Palet.ROOD[1]
			if u < 0.09 / maxf(0.12, d / R) and d > 2: c = Palet.ROOD[3] if int(hoek) % 2 == 0 else Palet.WITHOUT[2]
			if d > rand - 1.4: c = Palet.ROOD[3] if int(hoek) % 2 == 0 else Palet.WITHOUT[1]
			# een lap op een oud gat
			if k < 2 and Vector2(x - 12, z - 6).length() < 3.4: c = Palet.BLAUW[2] if (x + z) % 2 else Palet.BLAUW[1]
			for j in (3 if k < 2 else 7): v.append({"x": x, "y": roundi(y) - j, "z": z, "k": c})
	Vorm.bx(v, 0, roundi(y0 + H), 0, 1, 4, 1, Palet.GEEL[3])
	var pl := Art.bak(v)
	if k == 1: pl = _op(pl, [".c.", ".c.", "cwc", "cCc", ".C."], {}, -14, 36)
	return pl

## Hoed, klok, tent, put, anker: het plaatje onder een blikje, 11 x 10.
const LABEL := {
	"hoed": ["...........", "....VVV....", "...VvvvV...", "...VvvvV...", "...VyyyV...", ".VVVvvvVVV.", ".VvvvvvvvV.", "..VVVVVVV.."],
	"klok": ["....BBB....", "...BwwwB...", "..BwwkwwB..", "..BwwkwwB..", "..BwwkkwB..", "..BwwwwwB..", "...BwwwB...", "....BBB...."],
	"tent": [".....y.....", ".....R.....", "....RwR....", "...RwRwR...", "..RwwRwwR..", ".RwwRRRwwR.", ".RwRkkkRwR.", ".RwRkkkRwR."],
	"put": ["...EEEEE...", "..EeeeeeE..", ".E..E..E.E.", "....E..E...", "....EbbE...", "...SSSSSS..", "...StSStS..", "...SSSSSS.."],
	"anker": ["....BBB....", "....B.B....", "....BBB....", "..BBBBBBB..", ".....B.....", ".B...B...B.", ".BB..B..BB.", "..BBBBBBB.."]}

static func _blikplaat(soort: String) -> Image:
	var img := Image.create_empty(17, 33, false, Image.FORMAT_RGBA8)
	for y in 5: img.set_pixel(8, y, Palet.HOUT[5])
	var s: Array = Palet.STEEN
	for y in range(5, 17):
		for x in range(3, 14):
			if y in [5, 16] and x in [3, 13]: continue
			var c: Color = [s[4], s[3], s[1], s[0], s[1], s[2], s[2], s[2], s[3], s[3], s[4]][x - 3]
			if y in [8, 13]: c = c.lerp(s[5], 0.35)
			if y == 5: c = s[1]
			if y == 16: c = s[4]
			img.set_pixel(x, y, c)
	img.set_pixel(6, 9, Palet.LICHT); img.set_pixel(6, 10, Palet.LICHT)
	for y in range(19, 31): for x in range(1, 16): img.set_pixel(x, y, Palet.PLEISTER[0] if y < 30 else Palet.PLEISTER[3])
	img.set_pixel(8, 17, Palet.HOUT[5]); img.set_pixel(8, 18, Palet.HOUT[5])
	var t := Teken.vel(LABEL[soort], {})
	img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), Vector2i(3, 21))
	return _rand(img)

## Een blikje van de lijn met zijn label. soort. Voetpunt = waar het aan de draad hangt.
static func lijnblik(p := {}) -> Art.Plaat: return Art.Plaat.new(_blikplaat(p.get("soort", "hoed")), -8, 0)

## Het grote blikje naast de kast. 0 hangt, 1 en 2 rammelt, 3 er steken twee oogjes boven uit, 4 een slak met haar huisje, 5 ze knippert.
static func blik(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(30, 52, false, Image.FORMAT_RGBA8)
	var s: Array = Palet.STEEN
	var dx: int = [0, -2, 2, 0, 0, 0][k]
	for y in 9: img.set_pixel(13 + roundi(dx * y / 9.0), y, Palet.HOUT[5]); 
	for y in range(9, 29):
		for x in range(5, 22):
			if y in [9, 28] and x in [5, 6, 20, 21]: continue
			var t := (x - 5) / 16.0
			var c: Color = s[4] if t < 0.08 else (s[2] if t < 0.2 else (s[0] if t < 0.34 else (s[1] if t < 0.5 else (s[2] if t < 0.75 else (s[3] if t < 0.92 else s[4])))))
			if y in [12, 13, 26]: c = c.lerp(s[5], 0.30 if y % 2 else 0.12)
			if y > 14 and y < 25: c = Palet.PLEISTER[0] if t < 0.86 else Palet.PLEISTER[2]
			img.set_pixel(x + dx, y, c)
	_bol(img, 13.5 + dx, 28.0, 8.0, 2.4, s[4])
	var t2 := Teken.vel(LABEL["put"], {})
	img.blend_rect(t2.img, Rect2i(Vector2i.ZERO, t2.img.get_size()), Vector2i(7 + dx, 16))
	var uit := Image.create_empty(30, 60, false, Image.FORMAT_RGBA8)
	if k >= 3:
		var z: Array = Palet.ZAND
		var y0 := 20 if k == 3 else 12                   # zo hoog zit haar kop
		if k > 3:
			_bol(uit, 9.0, 15.5, 5.0, 5.0, Palet.ROZE[3])      # haar huisje
			_bol(uit, 9.4, 15.2, 3.2, 3.2, Palet.ROZE[1])
			_bol(uit, 9.6, 15.4, 1.5, 1.5, Palet.ROZE[3])
		_bol(uit, 18.0, y0 + 3.0, 5.0, 5.4, z[3])
		_bol(uit, 18.4, y0 + 2.4, 4.0, 4.2, z[1])
		for x in [15, 21]:
			for y in range(y0 - 6, y0 + 1): uit.set_pixel(x, y, z[4])
			_bol(uit, x + 0.5, y0 - 7.0, 2.4, 2.4, Palet.WITHOUT[0] if k != 5 else z[3])
			if k != 5: uit.fill_rect(Rect2i(x, y0 - 8, 2, 2), OOG)
			else: uit.fill_rect(Rect2i(x - 1, y0 - 7, 3, 1), OOG)
		_punten(uit, [[17, y0 + 4], [18, y0 + 5], [19, y0 + 5], [20, y0 + 4]], OOG)
		_punten(uit, [[15, y0 + 3], [22, y0 + 3]], Palet.ROZE[2])
	uit.blend_rect(img, Rect2i(0, 0, 30, 52), Vector2i(0, 8))
	return Art.Plaat.new(_rand(uit), -13, -8)

# ------------------------------------------------------------------ los om de vlonder

## De vlag van de Vliegers, plat gezien aan een stok. 0..3 = wappert.
static func vlag(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(34, 62, false, Image.FORMAT_RGBA8)
	for y in 52:
		for x in 27:
			var gx := x + 3 + roundi(sin(y * 0.13 + k * TAU / 4.0) * y / 26.0)
			var gy := y + 3 + roundi(sin(x * 0.30 + k * TAU / 4.0) * 0.9)
			var c: Color = Palet.WITHOUT[0]
			if x < 2 or x > 24 or y < 3 or y > 48: c = Palet.BLAUW[2]
			var d := absi(x - 13)
			var half := -1.0
			if y >= 9 and y < 19: half = (y - 9) * 0.85
			elif y >= 19 and y < 35: half = (35 - y) * 0.53
			if d <= half:
				c = (Palet.GEEL[2] if x < 13 else Palet.ROOD[2]) if y < 19 else (Palet.BLAUW[2] if x < 13 else Palet.GEEL[2])
				if d > half - 1.2: c = Palet.HOUT[5]
			if y >= 35 and y < 43 and d == (1 if y % 4 < 2 else 0) and x >= 13: c = Palet.HOUT[5]
			if y in [38, 41] and d in [1, 2, 3]: c = Palet.ROZE[3]
			if y == 46 and x > 4 and x < 22 and x % 6 != 1: c = Palet.HOUT[5]
			if y == 51 and x % 6 < 2: continue
			if sin(y * 0.13 + k * TAU / 4.0 + x * 0.1) < -0.72 and c == Palet.WITHOUT[0]: c = Palet.WITHOUT[2]
			for e in 2: if gy + e < 62 and gx < 34: img.set_pixel(gx, gy + e, c)
	return Art.Plaat.new(_rand(img), -17, -2)

const ZEGEL := [".w.w.w.w.", "wwwwwwwww", ".wAAAAAw.", "wwABBBAww", ".wABBBAw.", "wwAAAAAww", ".wwwwwww.", "w.w.w.w.w"]
static func _zegel(i: int) -> Image:
	var r: Array = [Palet.BLAUW, Palet.ROZE, Palet.MINT, Palet.GEEL, Palet.ROOD, Palet.LILA][i % 6]
	return _rand_om(Teken.vel(ZEGEL, {"w": Palet.WITHOUT[0], "A": r[2], "B": r[0]}).img)

static func _rand_om(img: Image) -> Image:
	var groot := Image.create_empty(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	groot.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(1, 1))
	return _rand(groot)

## De stokken van Flap, in de vorken van twee takken. Elke stok is al gefrankeerd. 1: nu zit er ook een zegel op de tak zelf. Voetpunt als zijboom.
static func stokken(p := {}) -> Art.Plaat:
	var v: Array = []
	var l := [[[-66, -86], [-4, -98], 0.6], [[-60, -106], [-6, -82], 0.6], [[-50, -98], [-2, -114], 0.6], [[-60, -126], [-4, -138], 0.6], [[-50, -146], [-10, -124], 0.6]]
	for i in l.size():
		var n := v.size()
		Vorm.tak(v, _vp(l[i][0][0], l[i][0][1], 3 + i % 2), _vp(l[i][1][0], l[i][1][1], 3 + i % 2), l[i][2], Palet.HOUT[1] if i % 2 else Palet.HOUT[2])
		Vorm.spikkel(v, n, [Palet.HOUT[0], Palet.HOUT[3]], 0.3, i)
	var pl := Art.bak(v)
	for i in l.size():
		var t: float = [0.24, 0.72, 0.5, 0.3, 0.62][i]
		var q := Vector2(l[i][0][0], l[i][0][1]).lerp(Vector2(l[i][1][0], l[i][1][1]), t)
		pl = _bij(pl, _zegel(i), int(q.x) - 5, int(q.y) - 5)
	if int(p.get("beeld", 0)) == 1: pl = _bij(pl, _zegel(5), -30, -84)
	return pl

## Een briefje, met een punaise op de dikke tak. Voetpunt als zijboom.
static func stokbrief(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(19, 22, false, Image.FORMAT_RGBA8)
	for y in 20:
		for x in 16: img.set_pixel(x + 1 + (1 if y > 13 else 0), y + 1, Palet.PLEISTER[0] if y < 17 else Palet.PLEISTER[1])
	for y in [6, 9, 12, 15]: for x in range(4, 15 - (4 if y == 15 else y % 2 * 2)): if x % 5 != 3: img.set_pixel(x, y, Palet.HOUT[4])
	_punten(img, [[8, 1], [9, 1], [8, 2], [9, 2]], Palet.ROOD[2])
	return Art.Plaat.new(_rand(img), -24, 2)

## Een hoop afgewaaide klimop, half over de rand. 0 ligt, 1 er steekt een oortje uit, 2 het oortje draait.
static func klimop(p := {}) -> Art.Plaat:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for q: Array in [[0, 3, 0, 6.5, 5], [-3, 2, 5, 4.5, 4], [3, 2, -6, 5, 4], [6, -2, 3, 4.5, 6], [4, -9, 6, 3.5, 6], [8, -10, -2, 4, 7], [8, -20, 0, 2.6, 5]]:
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[3], KLIM, {"zaad": int(q[0]) + 20, "ruw": 0.6})
	# lange ranken over het dek
	for r: Array in [[-6, 6, -16, 8], [-4, -4, -14, -12], [-2, 10, -8, 18]]:
		Vorm.tak(v, Vector3(r[0], 1, r[1]), Vector3(r[2], 0, r[3]), 0.0, Palet.HOUT[4])
		for i in 4:
			var t := (i + 1) / 4.0
			Vorm.bx(v, roundi(lerpf(r[0], r[2], t)), 1, roundi(lerpf(r[1], r[3], t)) + (i % 2) * 2 - 1, 2, 1, 2, KLIM[1 + i % 3])
	var pl := Art.bak(v)
	if k == 0: return pl
	var oor: Array = ["...aaa...", "..aPPpa..", ".aPPppa..", ".aPpppa..", ".aPpppA..", ".aPppaA..", "..aPpaA..", "..aapaA..", "...aaA...", "...aaA..."] if k == 1 else ["....aaaa.", "..aaPPpa.", ".aPPpppa.", ".aPppppA.", ".aPpppaA.", "..aPpaA..", "...apaA..", "...aaA...", "...aaA...", "...aaA..."]
	return _bij(pl, _rand_om(Teken.vel(oor, {"a": Palet.AARDE[0], "A": Palet.AARDE[2], "p": Palet.ROZE[1], "P": Palet.ROZE[2]}).img), 3, -30)

## De paal met de arm waar de lift aan hangt.
static func hijspaal(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -2, 0, -2, 4, 30, 4, Palet.HOUT[4])
	Vorm.bx(v, -3, 0, -3, 6, 3, 6, Palet.HOUT[5])
	Vorm.tak(v, Vector3(0, 30, 0), Vector3(14, 36, 8), 1.0, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 20, 0), Vector3(7, 32, 4), 0.6, Palet.HOUT[3])
	Vorm.bx(v, -2, 30, -2, 4, 1, 4, Palet.HOUT[1])
	return v

static func bal_tjilp(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4, 0, 4.3, 4.3, 4.3, Palet.WITHOUT[0], {"e": 2.1})
	for q in v:
		var h := rad_to_deg(atan2(float(q["z"]), float(q["x"]))) + 360.0
		if q["y"] == 8 or q["y"] == 0: q["k"] = Palet.GEEL[2]
		elif int(h / 60.0) % 2 == 0: q["k"] = Palet.ROOD[2]
	return v

## De bal, heel hoog en heel klein. 1 en 2: er kringelen streepjes omheen, hij klimt nog.
static func maanbal(p := {}) -> Art.Plaat:
	var kl := {"r": Palet.ROOD[2], "R": Palet.ROOD[3], "w": Palet.WITHOUT[0], "l": Color("#FFFFFF")}
	return Teken.vel([["...........", "...........", "....rwr....", "...rrwwr...", "...wwrrR...", "....wrR....", "..........."],
		["..l.....l..", "...........", "....wrw....", "l..rrwwr..l", "...wwrrR...", "....rwR....", "..l.....l.."],
		["....rwr....", "...rrwwr...", "...wwrrR...", "....wrR....", ".....l.....", ".....l.....", ".....l....."]][int(p.get("beeld", 0))], kl, -5, -3)

## De stormlamp aan de paraplu.
static func lantaarn(_p := {}) -> Art.Plaat:
	return Teken.vel(["......n......", "......n......", ".....nnn.....", "....n...n....", "...nnnnnnn...", "..nYYYyyyyn..", ".nnnnnnnnnnn.", ".ngLLLlLLLgn.", ".ngLLlllLLgn.", ".ngLlwwwlLgn.", ".ngLlwwwlLgn.", ".ngLLlllLLgn.", ".ngLLLlLLLgn.", ".nnnnnnnnnnn.", "..nYYYyyyyn..", "...nnnnnnn..."],
		{"n": Palet.HOUT[6], "y": Palet.GEEL[2], "Y": Palet.GEEL[4], "g": Palet.GEEL[3], "L": Palet.LICHT_D, "l": Palet.LICHT, "w": Color("#FFFDF6")}, -6, 0)

# ------------------------------------------------------------------ in de verte

## Het dak van het huisje: de rode roeiboot die er omgekeerd op lag. Nu ligt hij weer gewoon op zijn buik, in de boom onder ons, met een nest erin.
static func dakschip(_p := {}) -> Array:
	var v: Array = []
	for i in 44:
		var t := (i + 0.5) / 44.0
		for j in 11:
			var w := _romp(t, j / 11.0) * 0.86
			var w2 := _romp(t, (j + 1.0) / 11.0) * 0.86 if j < 10 else -1.0
			for x in range(ceili(-w), floori(w) + 1):
				if absf(x) < w - 1.8 and absf(x) < w2 - 0.2 and i > 1 and i < 42: continue
				var c: Color = Palet.WITHOUT[0 if j == 0 else 1]
				if j > 1:
					c = Palet.ROOD[1] if (j - 2) / 3 % 2 == 0 else Palet.ROOD[2]
					if (j - 2) % 3 == 0: c = Palet.ROOD[3]
				if j > 1 and i in range(16, 24) and x > 0: c = Palet.HOUT[4] if i in [16, 23] else Palet.HOUT[1]
				if i > 41: c = Palet.WITHOUT[1] if j < 2 else Palet.HOUT[2 + j % 3 / 2]
				# binnenin: het bruine hout van de zolder
				if absf(x) < w - 0.9 and i > 0 and i < 42 and j > 1: c = Palet.HOUT[3] if j % 3 else Palet.HOUT[4]
				v.append({"x": x, "y": 11 - j, "z": i - 22, "k": c})
	# twee bankjes, en een kussen
	for z in [-8, 8]:
		var w := _romp((z + 22.5) / 44.0, 0.1) * 0.86
		for x in range(ceili(-w) + 1, floori(w)): for d in 4: v.append({"x": x, "y": 9, "z": z + d, "k": Palet.HOUT[1] if d else Palet.HOUT[2]})
	Vorm.ell(v, 2, 9, 1, 4.6, 2.4, 3.6, Palet.MINT[1], {"e": 2.8})
	return v

static func heg_ver(_p := {}) -> Art.Plaat:
	return Teken.vel([".hggggggggh.", "hgggGggggGgG", "gGggggGggggG", "ggggGgggGggG", "GgGggggGggGH", "HGGHGGGHGGHH"], {"h": Color("#C2E08E"), "g": Color("#84B974"), "G": Color("#5F9A6A"), "H": Color("#4F8566")}, -6, -5)

## De schaduw van de paraplu op de vloer: doorschijnend, met een golfrand.
static func schaduwvlek(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(116, 60, false, Image.FORMAT_RGBA8)
	for y in 60:
		for x in 116:
			var q := Vector2((x - 57.5) / 57.0, (y - 29.5) / 29.0)
			if q.length() <= 1.0 - 0.06 * absf(sin(q.angle() * 5.0)): img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.20))
	return Art.Plaat.new(img, -58, -30)

# ------------------------------------------------------------------ van de boomhut

## De halve breedte van de boot op plek t (0 = boeg, 1 = spiegel) en op hoogte j (0 = boord, 1 = kiel).
static func _romp(t: float, j: float) -> float:
	return 15.5 * pow(clampf(t / 0.62, 0.0, 1.0), 0.62) * (1.0 - 0.14 * pow(maxf(0.0, t - 0.6) / 0.4, 2.0)) * pow(maxf(0.0, 1.0 - pow(j, 2.3)), 0.5)

static func _rondje(v: Array, x: int, z: float, y: float, r: float, rand: Color, glas: Color) -> void:
	for a in range(floori(z - r - 1), ceili(z + r + 1) + 1):
		for b in range(floori(y - r - 1), ceili(y + r + 1) + 1):
			var d := Vector2(a - z, b - y).length()
			if d <= r + 1.0: v.append({"x": x, "y": b, "z": a, "k": rand if d > r - 0.4 else glas})

static func _schors(q: Dictionary, cx: float, cz: float, zaad: int) -> Color:
	var hoek := atan2(q["z"] - cz, q["x"] - cx) * 9.0
	var n := Ruis.vlek(hoek + 40.0 + sin(q["y"] * 0.11) * 1.2, q["y"] * 0.12 + 50.0, 2.0, zaad)
	return BAST[1] if n > 0.72 else (BAST[2] if n > 0.40 else (BAST[3] if n > 0.22 else BAST[4]))

static func _tak(v: Array, punten: Array, r0: float, r1: float) -> void:
	var n := punten.size() - 1
	var al := {}
	for i in n:
		var a := Vector3(punten[i][0], punten[i][2], punten[i][1])
		var b := Vector3(punten[i + 1][0], punten[i + 1][2], punten[i + 1][1])
		var stap := ceili(a.distance_to(b))
		for s in stap + 1:
			var t := (i + float(s) / stap) / n
			var p := a.lerp(b, float(s) / stap)
			var r := lerpf(r0, r1, t)
			for x in range(floori(p.x - r), ceili(p.x + r) + 1):
				for y in range(floori(p.y - r), ceili(p.y + r) + 1):
					for z in range(floori(p.z - r), ceili(p.z + r) + 1):
						var k := Vector3i(x, y, z)
						if al.has(k) or Vector3(k).distance_to(p) > r + 0.2: continue
						al[k] = true
						var nerf := Ruis.vlek(x - z + 200.0, y * 3.0 + 60.0, 6.0, 6)
						v.append({"x": x, "y": y, "z": z, "k": BAST[1] if nerf > 0.62 else (BAST[2] if nerf > 0.36 else BAST[3])})

## Een boomkruin van boven gezien, voor de zee van bomen onder de hut. maat, zaad, kleur ("groen" "geel" "blauw").
static func kruin(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = {"groen": Palet.LOOF, "geel": Palet.WILG, "blauw": Palet.NAALD, "mos": Palet.MOS, "roze": Palet.BLOESEM}[p.get("kleur", "groen")]
	for i in 5:
		var h := i * 1.35 + zaad
		var af := 0.0 if i == 0 else 6.5
		var r := 9.5 if i == 0 else 5.6 + Ruis.punt(i, 2, zaad) * 2.0
		Vorm.loof(v, cos(h) * af * m, (4.0 if i == 0 else Ruis.punt(i, 3, zaad) * 3.0 - 1.0) * m, sin(h) * af * m, r * m, r * 0.82 * m, r * m, rij, {"zaad": zaad * 7 + i, "ruw": 0.45})
	return v

## Bladerbollen van onze eigen boom, boven in beeld. bollen = [[x, y, z, r], ...].
static func blad_boven(p := {}) -> Array:
	var v: Array = []
	var i := 0
	for q: Array in p.get("bollen", []):
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[3] * 0.72, q[3], Palet.LOOF, {"zaad": int(p.get("zaad", 1)) + i, "ruw": 0.5, "licht": p.get("licht", -0.06)})
		i += 1
	return v

## Touwladder die langs x over de rand hangt: twee paaltjes en sporten naar beneden. lang.
static func touwladder(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 40)
	for x in [-6, 5]:
		Vorm.bx(v, x, 0, -3, 2, 15, 2, Palet.HOUT[4])
		Vorm.bx(v, x, 15, -3, 2, 1, 2, Palet.HOUT[1])
		Vorm.bx(v, x, 9, -3, 2, 2, 2, TOUW[0])
		Vorm.tak(v, Vector3(x, 9, -1), Vector3(x, 0, 1), 0.0, TOUW[0])
		for y in lang: Vorm.bx(v, x, -y, 1, 1, 1, 1, TOUW[0] if y % 3 else TOUW[2])
	Vorm.bx(v, 7, 13, -3, 3, 1, 1, Palet.STEEN[4])
	for y in range(5, lang, 7): Vorm.bx(v, -7, -y, 1, 15, 2, 2, Palet.HOUT[2] if y % 14 == 5 else Palet.HOUT[3])
	return v

## Zet een donkere rand van een pixel om een getekend plaatje, net als bij de voxels.
static func _rand(img: Image) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := img.get_pixelv(q)
				if c.a > 0.5:
					uit.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58))
					break
	return uit

## Een ovaal in een plaatje.
static func _bol(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(maxi(0, floori(cy - ry)), mini(img.get_height(), ceili(cy + ry) + 1)):
		for x in range(maxi(0, floori(cx - rx)), mini(img.get_width(), ceili(cx + rx) + 1)):
			if Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0: img.set_pixel(x, y, c)

static func _punten(img: Image, l: Array, c: Color) -> void:
	for q in l: if q[0] >= 0 and q[1] >= 0 and q[0] < img.get_width() and q[1] < img.get_height(): img.set_pixel(q[0], q[1], c)

## Voxels achter, dan een getekende bewoner (midden op px, onderkant op py ten opzichte van het voetpunt), dan voxels ervoor.
static func _erin(achter: Array, wie: Image, px: int, py: int, voor: Array) -> Art.Plaat:
	var a := Art.bak(achter)
	var c := Art.bak(voor)
	var vak := Rect2i(a.dx, a.dy, a.img.get_width(), a.img.get_height()).merge(Rect2i(c.dx, c.dy, c.img.get_width(), c.img.get_height()))
	var w := Rect2i(px - wie.get_width() / 2, py - wie.get_height(), wie.get_width(), wie.get_height())
	vak = vak.merge(w)
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	img.blend_rect(a.img, Rect2i(Vector2i.ZERO, a.img.get_size()), Vector2i(a.dx, a.dy) - vak.position)
	img.blend_rect(wie, Rect2i(Vector2i.ZERO, wie.get_size()), w.position - vak.position)
	img.blend_rect(c.img, Rect2i(Vector2i.ZERO, c.img.get_size()), Vector2i(c.dx, c.dy) - vak.position)
	return Art.Plaat.new(img, vak.position.x, vak.position.y)

## De uil in de knoest. 0 slaapt, 1 slaapt (ademt in), 2 een oog open, 3 wakker, 4 kop opzij, 5 kop achterstevoren.
static func uil(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(22, 25, false, Image.FORMAT_RGBA8)
	var om := 1 if k == 1 else 0
	var bol := func(cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
		for y in 25:
			for x in 22:
				if Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0: img.set_pixel(x, y, c)
	# lijf
	bol.call(11, 19 - om * 0.5, 8.0 + om * 0.5, 7.5, UIL.B)
	bol.call(11, 20 - om * 0.5, 5.4 + om * 0.5, 6.5, UIL.c)
	for q in [[8, 17], [12, 17], [10, 19], [14, 19], [8, 21], [12, 21]]: if q[1] < 25: img.set_pixel(q[0], q[1] - om, UIL.C)
	# kop met oorpluimen
	var y0 := 1 + om
	bol.call(11, 8.6 + om, 8.6, 6.6, UIL.b)
	for q in [[3, 0], [3, 1], [4, 1], [4, 2], [5, 2], [3, 2], [3, 3], [4, 3], [18, 0], [18, 1], [17, 1], [17, 2], [16, 2], [18, 2], [18, 3], [17, 3]]: img.set_pixel(q[0], q[1] + y0, UIL.B)
	if k == 5:
		for q in [[6, 6], [10, 5], [14, 6], [8, 9], [12, 9], [16, 9], [6, 11], [10, 12], [14, 11]]: img.set_pixelv(Vector2i(q[0], q[1]), UIL.B)
	else:
		var s := 3 if k == 4 else 0
		for i in 2:
			var cx := 7.2 + i * 7.6 + s
			if k == 4: cx -= i * 1.6
			bol.call(cx, 9.0 + om, 3.9, 4.0, UIL.c)
			var open := k in [3, 4] or (k == 2 and i == 1)
			if open:
				bol.call(cx, 8.8 + om, 2.6, 2.7, UIL.o)
				bol.call(cx + (0.6 if k == 4 else 0.0), 8.8 + om, 1.5, 1.6, OOG)
				img.set_pixel(int(cx), 7 + om, UIL.w)
			else:
				for x in 5: img.set_pixel(int(cx) - 2 + x, 9 + om + (1 if x in [1, 2, 3] else 0), OOG)
		for q in [[10, 10], [11, 10], [10, 11], [11, 11], [10, 12]]: img.set_pixel(q[0] + s, q[1] + om, UIL.o)
	return Art.Plaat.new(_rand(img), -11, -20)

## De mand aan de katrol. De plaat loopt van de tak (y = 0) tot de mand. opzij = px, laag = px lager, in = "" "laars" "staart" "eekhoorn" "zwaai".
static func mand(p := {}) -> Art.Plaat:
	var opzij: int = p["opzij"] if p.has("opzij") else [0, 1, 0, -1][int(p.get("beeld", 0)) % 4]
	var laag: int = p.get("laag", 0)
	var touw: int = int(p.get("touw", 230)) + laag
	var v: Array = []
	for y in 9:
		var r := 4.6 + y * 0.24
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r + 0.2: continue
				if d < r - 1.4 and y != 0 and y != 5: continue
				if d < r - 1.4: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[4]})
				else: v.append({"x": x, "y": y, "z": z, "k": TOUW[0] if y == 8 else ([Palet.HOUT[1], Palet.HOUT[3], Palet.HOUT[2]][(x - z + y * 2 + 60) % 3])})
	var wie := str(p.get("in", ""))
	if wie == "laars":
		Vorm.bx(v, -2, 6, -2, 4, 9, 4, Palet.ROOD[2])
		Vorm.bx(v, -2, 14, -2, 4, 1, 4, Palet.WITHOUT[0])
		Vorm.bx(v, 2, 6, -2, 3, 4, 4, Palet.ROOD[2])
	var pl: Art.Plaat
	if wie in ["staart", "eekhoorn", "zwaai"]:
		var voorkant := v.filter(func(q): return q["x"] + q["z"] > 2 and Vector2(q["x"], q["z"]).length() > 3.0 + q["y"] * 0.24)
		pl = _erin(v, _eekhoorn(["staart", "eekhoorn", "zwaai"].find(wie)), 0, -6, voorkant)
	else: pl = Art.bak(v)
	var x0 := -pl.dx
	var boven := Art.scherm(0, 0, 21).y as float
	var img := Image.create_empty(pl.img.get_width() + 4, touw + pl.dy + pl.img.get_height(), false, Image.FORMAT_RGBA8)
	var my := touw + int(boven)
	# het hengsel: twee touwen naar een knoop
	var hengsel := func(sx: int) -> void:
		for i in 25:
			var x := x0 + 2 + opzij + roundi(sx * i / 24.0 * 17.0)
			var y := my + roundi(i / 24.0 * 25.0)
			for d in [[0, 0, TOUW[0]], [1, 0, TOUW[1]], [0, 1, TOUW[1]], [1, 1, TOUW[2]]]: img.set_pixel(x + d[0], y + d[1], d[2])
	hengsel.call(-1)
	hengsel.call(1)
	img = _rand(img)
	for y in range(0, my + 2):
		var x := x0 + 2 + roundi(opzij * float(y) / my)
		img.set_pixel(x, y, TOUW[0] if (y / 2) % 2 else TOUW[1])
		img.set_pixel(x + 1, y, Palet.HOUT[4])
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(2 + opzij, touw + pl.dy))
	for q in 4: for d in 4: if absi(q * 2 - 3) + absi(d * 2 - 3) < 6: img.set_pixel(x0 + 1 + opzij + q, my - 2 + d, TOUW[0] if d < 2 else TOUW[2])
	# het wiel boven aan de tak
	var wiel := Teken.vel(["....nn....", "....nn....", "...nssn...", "..nssssn..", ".nssSSssn.", "nssSnnSssn", "nssSnnSssn", ".nssSSssn.", "..nssssn..", "...nnnn..."], {"n": Palet.HOUT[6], "s": Palet.GEEL[2], "S": Palet.GEEL[4]})
	img.blend_rect(wiel.img, Rect2i(0, 0, 10, 10), Vector2i(x0 - 2, 0))
	return Art.Plaat.new(img, pl.dx - 2, 0)

## De eekhoorn, van voren getekend. 0 alleen het puntje van de staart, 1 kijkt, 2 lacht en zwaait.
static func _eekhoorn(k: int) -> Image:
	var r: Array = Palet.HERFST
	var img := Image.create_empty(34, 36, false, Image.FORMAT_RGBA8)
	var y := 14 if k == 0 else 0
	# de staart krult achter hem omhoog
	_bol(img, 8.5, 18 + y, 6.0, 12.0, r[3])
	_bol(img, 8.0, 9 + y, 6.6, 7.0, r[2])
	_bol(img, 8.0, 7.5 + y, 4.0, 4.0, r[1])
	if k == 0: return _rand(img)
	# lijf en kop
	_bol(img, 19.5, 29, 7.4, 9.0, r[3])
	_bol(img, 19.5, 31, 4.6, 8.0, Palet.PLEISTER[1])
	for q in [[13, 4], [23, 4]]:
		for j in 6: for i in 4: if j > 0 or i in [1, 2]: img.set_pixel(q[0] + i, q[1] + j, r[4] if i in [1, 2] and j > 2 else r[3])
	_punten(img, [[14, 2], [14, 3], [25, 2], [25, 3]], r[4])
	_bol(img, 19.5, 15.5, 9.0, 7.6, r[3])
	_bol(img, 19.5, 13.0, 6.6, 3.8, r[2])
	_bol(img, 19.5, 19.0, 5.4, 3.8, Palet.PLEISTER[0])
	for x in [13, 24]:
		for j in 4: for i in 3: img.set_pixel(x + i - (0 if x == 13 else 0), 13 + j, OOG)
		img.set_pixel(x, 13, Palet.WITHOUT[0])
		img.set_pixel(x + 1, 13, Palet.WITHOUT[0])
	_punten(img, [[18, 17], [19, 17], [20, 17], [19, 18]], OOG)
	_punten(img, [[11, 18], [12, 18], [27, 18], [26, 18]], Palet.ROZE[2])
	if k == 2:
		for x in range(17, 22): img.set_pixel(x, 20, Palet.ROOD[4])
		_punten(img, [[18, 21], [19, 21], [20, 21]], Palet.ROZE[3])
		_bol(img, 30.0, 17.0, 2.6, 2.8, r[2])
		_bol(img, 28.5, 22.0, 2.2, 4.6, r[3])
	else:
		_punten(img, [[17, 20], [18, 21], [20, 21], [21, 20]], OOG)
		_punten(img, [[19, 20], [19, 21], [19, 22]], Palet.WITHOUT[0])
	return _rand(img)

## Een blaadje dat uit de boom dwarrelt, 12 beeldjes; de laatste zijn leeg.
static func dwarrel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(24, 88, false, Image.FORMAT_RGBA8)
	if k < 9:
		var x := 11 + roundi(sin(k * 1.1) * 8.0)
		var y := 3 + k * 9
		var pl := Teken.vel([["gG.", ".gG"], ["ggG"], [".gG", "gG."]][k % 3], {"g": Palet.LOOF[1], "G": Palet.LOOF[3]})
		img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(x, y))
	return Art.Plaat.new(img, -12, -88)

## Drie vogels heel ver weg, vleugels op en neer.
static func zwerm(p := {}) -> Art.Plaat:
	var k := {"s": Palet.STEEN[4], "S": Palet.STEEN[5]}
	if int(p.get("beeld", 0)) % 2 == 0: return Teken.vel(["s...s..........", ".sSs.....s...s.", "..........sSs..", "...............", "....s...s......", ".....sSs......."], k, -7, -5)
	return Teken.vel(["...............", ".sSs...........", "s...s.....sSs..", ".........s...s.", ".....sSs.......", "....s...s......"], k, -7, -5)

const UIL := {"b": Color("#C9A184"), "B": Color("#9C7459"), "c": Color("#F9EAD2"), "C": Color("#C4A78E"), "o": Color("#FBD673"), "w": Color("#FFFDF6")}
