# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de kermis: de draaimolen die op wind draait, de tent, het reuzenrad in de verte, de suikerspinwagen,
## de kop-van-jut, de egel met ballonnen en het bord. `beeld` kiest het bewegingsplaatje van een grapje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const GOUD: Array = Palet.GEEL
const LIJF := [Color("#FBD9A8"), Color("#F0B987"), Color("#C98A66")]      ## de slak
const STEKEL := [Color("#D9B697"), Color("#A47C62"), Color("#7F5C4B")]   ## de egel
const LAMPEN := 20                 ## lampjes rond het dak van de draaimolen

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["reuzenrad", "ballonnen", "snoer"]

static func tabel() -> Dictionary:
	return {"tent": tent, "tentdeur": tentdeur, "molenvoet": molenvoet, "draaimolen": draaimolen, "molendak": molendak, "daklampjes": daklampjes,
		"radvoet": radvoet, "reuzenrad": reuzenrad, "suikerwagen": suikerwagen, "suikerspin": suikerspin, "jut_toren": jut_toren, "jut": jut,
		"ballonnen": ballonnen, "kistje": kistje, "kermisbord": kermisbord, "snoer": snoer, "woonwagen": woonwagen}

# ------------------------------------------------------------------ gereedschap

## Draait een voxellijst een willekeurige hoek (radialen) om de hoogte-as en zet haar op (px, py, pz). Zonder gaatjes.
static func _vrij(uit: Array, v: Array, hoek: float, px: float, py: int, pz: float) -> void:
	var zuil := {}
	var r := 0.0
	for q in v:
		var s := Vector2i(q["x"], q["z"])
		if not zuil.has(s): zuil[s] = []
		zuil[s].append(q)
		r = maxf(r, Vector2(s).length())
	var c := cos(hoek)
	var d := sin(hoek)
	for x in range(floori(px - r - 1), ceili(px + r + 1) + 1):
		for z in range(floori(pz - r - 1), ceili(pz + r + 1) + 1):
			var a := x - px
			var b := z - pz
			var s := Vector2i(roundi(a * c + b * d), roundi(b * c - a * d))
			if not zuil.has(s): continue
			for q in zuil[s]: uit.append({"x": x, "y": int(q["y"]) + py, "z": z, "k": q["k"]})

## Een dak of heuvel uit een hoogtefunctie: `top.call(d)` = hoogte op afstand d van het midden; `kleur.call(hoek, d, y)`.
static func _kap(v: Array, r: float, top: Callable, kleur: Callable) -> void:
	for x in range(-ceili(r), ceili(r) + 1):
		for z in range(-ceili(r), ceili(r) + 1):
			var d := Vector2(x, z).length()
			if d > r + 0.15: continue
			var y1 := roundi(top.call(d))
			var y0 := mini(y1, roundi(top.call(minf(d + 1.6, r))))
			var a := fposmod(atan2(z, x), TAU)
			for y in range(y0, y1 + 1): v.append({"x": x, "y": y, "z": z, "k": kleur.call(a, d, y)})

## Een ring van dikte 1 tot 2 met straal r; kleur.call(hoek, y) of null voor een gat.
static func _ring(v: Array, r: float, y0: int, h: int, kleur: Callable, dik := 1.4) -> void:
	for x in range(-ceili(r), ceili(r) + 1):
		for z in range(-ceili(r), ceili(r) + 1):
			var d := Vector2(x, z).length()
			if d > r + 0.15 or d < r - dik: continue
			var a := fposmod(atan2(z, x), TAU)
			for y in range(y0, y0 + h):
				var k = kleur.call(a, y)
				if k != null: v.append({"x": x, "y": y, "z": z, "k": k})

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _lijn(img: Image, a: Vector2, b: Vector2, k: Color, dik := 1) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n).round()
		for x in dik: _zet(img, int(p.x) + x, int(p.y), k)

static func _omlijn(img: Image, t := 0.62) -> void:
	var oud: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if oud.get_pixel(x, y).a > 0.0: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var p := Vector2i(x, y) + d
				if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height(): continue
				var c := oud.get_pixelv(p)
				if c.a > 0.0:
					img.set_pixel(x, y, Color(c.r * t, c.g * t, c.b * t))
					break

## Legt een tekening (Teken.vel) over een gebakken plaat, met haar eigen dx en dy.
static func _erop(p: Art.Plaat, q: Art.Plaat) -> Art.Plaat:
	var x0 := mini(p.dx, q.dx)
	var y0 := mini(p.dy, q.dy)
	var x1 := maxi(p.dx + p.img.get_width(), q.dx + q.img.get_width())
	var y1 := maxi(p.dy + p.img.get_height(), q.dy + q.img.get_height())
	var img := Image.create_empty(x1 - x0, y1 - y0, false, Image.FORMAT_RGBA8)
	img.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx - x0, p.dy - y0))
	img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx - x0, q.dy - y0))
	return Art.Plaat.new(img, x0, y0)

## Een voorwerp in voxels op een andere plek.
static func _bij(uit: Array, v: Array, x: int, y: int, z: int) -> void:
	for q in v: uit.append({"x": int(q["x"]) + x, "y": int(q["y"]) + y, "z": int(q["z"]) + z, "k": q["k"]})

# ------------------------------------------------------------------ de tent

const TENT_R := 25.0
const TENT_H := 15

## Ronde kermistent: rood met witte banen, de deur kijkt recht naar voren (die is een los ding, "tentdeur").
static func tent(p := {}) -> Array:
	var v: Array = []
	var n := 16
	var baan := func(a: float) -> bool: return int(floorf(a / TAU * n + 0.5)) % 2 == 0
	var rood: Array = Palet.ROOD
	# wand
	_ring(v, TENT_R - 1.0, 0, TENT_H, func(a: float, y: int):
		if baan.call(a): return rood[2] if y > 1 else rood[3]
		return WIT[0] if y > 1 else WIT[2], 2.4)
	# dak: vanaf de rand recht omhoog, bij de mast steiler
	var r := TENT_R + 1.0
	_kap(v, r, _tentdak, func(a: float, d: float, y: int) -> Color:
		if d < 2.2: return GOUD[2]
		return (rood[1] if d < 17.0 else rood[2]) if baan.call(a) else (WIT[0] if d < 20.0 else WIT[1]))
	# schulprand, alleen waar je hem ziet
	_ring(v, TENT_R + 1.6, TENT_H - 4, 5, func(a: float, y: int):
		if cos(a) + sin(a) < -0.25: return null
		var t := fposmod(a / TAU * n * 2.0 + 0.5, 1.0)
		if y < TENT_H - 2 and absf(t - 0.5) > 0.40 - (TENT_H - 2 - y) * 0.13: return null
		if y == TENT_H: return GOUD[2]
		return GOUD[1] if baan.call(a) else rood[2], 1.2)
	for i in n * 2:
		var a := TAU * i / (n * 2.0)
		if cos(a) + sin(a) > -0.1: Vorm.bx(v, roundi(cos(a) * (TENT_R + 2.4)), TENT_H, roundi(sin(a) * (TENT_R + 2.4)), 1, 1, 1, Palet.LICHT)
	if p.get("nacht", false):                               # 's avonds branden er lampjes langs de naden
		for i in range(1, n, 2):
			var a := TAU * (i * 0.5 + 0.25) / (n * 0.5)
			for j in 7:
				var d := 4.5 + j * 3.4
				if cos(a) + sin(a) > -0.4: Vorm.bx(v, roundi(cos(a) * d), roundi(_tentdak(d)) + 1, roundi(sin(a) * d), 1, 1, 1, Palet.LICHT)
	# mast met een vlag die slap hangt: er is geen wind
	var top := roundi(_tentdak(0.0))
	Vorm.bx(v, 0, top, 0, 1, 11, 1, Palet.HOUT[4])
	Vorm.bx(v, -1, top + 11, -1, 2, 2, 2, GOUD[2])
	for j in 8: Vorm.bx(v, 1, top + 10 - j, 0, [3, 3, 3, 2, 3, 2, 2, 1][j], 1, 1, Palet.MINT[2 if j % 3 else 3])
	return v

static func _tentdak(d: float) -> float:
	var t := maxf(0.0, 1.0 - d / (TENT_R + 1.0))
	return TENT_H + 19.0 * t + 10.0 * t * t * t

## De deur van de tent, plat getekend op de ronde wand (voetpunt = midden van de tent). 0 dicht, 1 kier, 2 open en donker, 3 een rondje
## licht, 4 de ster komt op, 5 armen omhoog, 6 salto, 7 buiging.
static func tentdeur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const B := 17                                          # halve breedte
	const H := 25
	var voet := func(x: int) -> int: return roundi(sqrt(maxf(0.0, 2.0 * TENT_R * TENT_R - pow(floorf(x / 2.0) + 0.5, 2.0))))
	var y0: int = int(voet.call(B)) - H - 6
	var img := Image.create_empty(B * 2 + 4, int(voet.call(0)) - y0 + 3, false, Image.FORMAT_RGBA8)
	var open: float = [0.0, 0.16, 0.62, 0.62, 0.62, 0.62, 0.62, 0.62][k]
	for x in range(-B, B):
		var vy: int = voet.call(x)
		var u := absf(x + 0.5) / B
		for j in H:
			var y := vy - j
			var c: Color
			var rand := open * (1.0 - 0.55 * pow(float(j) / H, 2.2))         # het gordijn is boven bijeen gebonden
			if k == 0 and u < 0.05: c = Palet.LILA[5]
			elif u < rand:
				c = Palet.GROT[5] if j > 1 else Palet.GROT[4]
				if k >= 3:
					var licht := absf(x + 0.5) < 3.0 + (H - j) * 0.27
					if licht: c = Palet.LICHT if j < 4 else Palet.GROT[4].lerp(Palet.LICHT_D, 0.42 if absf(x + 0.5) < (3.0 + (H - j) * 0.27) * 0.6 else 0.26)
			else:
				var plooi := int(floorf(absf(x + 0.5) * (1.0 if open == 0.0 else 1.0 / (1.05 - rand)) / 2.0)) % 3
				c = [Palet.LILA[3], Palet.LILA[4], Palet.LILA[2]][plooi]
				if j == 2 or j == 3: c = GOUD[2]
			_zet(img, x + B + 2, y - y0, c)
		# lambrekijn boven de deur
		for j in 5:
			if j == 4 and posmod(x, 6) in [0, 5]: continue
			_zet(img, x + B + 2, vy - H - 1 + j, GOUD[2] if j < 1 else (GOUD[1] if posmod(x / 6 if x >= 0 else (x - 5) / 6, 2) == 0 else Palet.LILA[3]))
	if k == 1:
		for x in [-1, 2]:
			var y: int = voet.call(0) - 5
			_zet(img, x + B + 1, y - y0, WIT[0])
	_omlijn(img)
	var uit := Art.Plaat.new(img, -B - 2, y0)
	if k < 4: return uit
	var onder: int = voet.call(0) - 2
	var ster := {"n": Palet.HOUT[5], "h": Palet.LILA[4], "H": Palet.LILA[5], "g": GOUD[2], "b": Palet.AARDE[2], "B": Palet.AARDE[1], "r": Palet.ROOD[2]}
	var tek: Array = [
		["....hhhhh....", "....hhhhh....", "....ggggg....", "..HHHHHHHHH..", "...BBBBBBB...", "...BwwBwwB...", "...BwkBwkB...", "...bBBkBBb...", "....BBBBB....", "...rrrrrrr...", "..brwrwrwrb..", "...rrrrrrr...", "....nn.nn...."],
		["....hhhhh....", "....hhhhh....", "....ggggg....", "bb.HHHHHHH.bb", "bb.BBBBBBB.bb", ".b.BwwBwwB.b.", ".bbBwkBwkBbb.", "..bBBBkBBBb..", "....BkkkB....", "...rrrrrrr...", "...rwrwrwr...", "...rrrrrrr...", "...nn...nn..."],
		["...nn...nn...", "...rrrrrrr...", "...rwrwrwr...", "bb.rrrrrrr.bb", ".bb.BkkkB.bb.", "..bBBBkBBBb..", "...BwkBwkB...", "...BwwBwwB...", "...BBBBBBB...", "..HHHHHHHHH..", "....ggggg....", "....hhhhh...."],
		["....hhhhh....", "....hhhhh....", "....ggggg....", "....hhhhh....", "..HHHHHHHHH..", "...BBBkBBB...", "...bBkkkBb...", "...rrrrrrr...", "..brwrwrwrb..", "...rrrrrrr...", "....nn.nn...."]][k - 4]
	return _erop(uit, Teken.vel(tek, ster, -7, onder - (tek as Array).size() + 1 - (6 if k == 6 else 0)))

## Een woonwagen van de kermismensen, klein in de verte (in pixels). `rij` = kleur, `nacht` = licht aan.
static func woonwagen(p := {}) -> Art.Plaat:
	var rij: Array = p.get("rij", Palet.MINT)
	var kl := {"r": Palet.DAKPAN[1], "R": Palet.DAKPAN[2], "m": rij[1], "M": rij[3], "u": rij[0], "g": Palet.LICHT if p.get("nacht", false) else Palet.BLAUW[1], "d": Palet.HOUT[3], "w": Palet.HOUT[5], "o": GOUD[1], "s": Palet.STEEN[3], "k": WIT[0]}
	return Teken.vel([
		"....ss................",
		"....ss................",
		"..rrrrrrrrrrrrrrrrrr..",
		".rrrrrrrrrrrrrrrrrrrr.",
		"RRRRRRRRRRRRRRRRRRRRRR",
		".umumumumumumumumumum.",
		".umkkkkmumkkkkmudddum.",
		".umkggkmumkggkmudddum.",
		".umkggkmumkggkmudddum.",
		".umkkkkmumkkkkmudodum.",
		".umumumumumumumudddum.",
		".MMMMMMMMMMMMMMMMMMMM.",
		"...www.........www....",
		"...wow.........wow..w.",
		"...www.........www...."], kl)

# ------------------------------------------------------------------ de draaimolen

const DAK_R := 20.0

## De vaste voet: een lage stoep en een ronde vloer.
static func molenvoet(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 23.0, 1, Palet.PLEISTER[1])
	for y in [1, 2]:
		for x in range(-21, 22):
			for z in range(-21, 22):
				var d := Vector2(x, z).length()
				if d > 21.1 or d < 18.4 and y < 2: continue
				var a := int(floorf(fposmod(atan2(z, x), TAU) / TAU * 24.0))
				var k: Color = Palet.ROZE[2] if a % 2 == 0 else Palet.ROZE[1]
				if y == 2: k = GOUD[1]
				if d < 19.6: k = Palet.MINT[0] if a % 2 == 0 else WIT[0]
				if d < 9.0: k = Palet.MINT[1]
				v.append({"x": x, "y": y, "z": z, "k": k})
	return v

## Alles wat draait: de zuil, de beesten op hun palen, en het windrad boven op het dak. Midden = midden van de molen.
## beeld 0 slak slaapt, 1 wakker, 2 en 3 een stukje gedraaid, 4 en 5 de slak duwt zelf, 6 hij duizelt;
## `rond` 0 .. 11 = een heel rondje, met de slak die aan zijn paal wappert.
static func draaimolen(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var hoek: float = [0.0, 0.0, 8.0, 16.0, 0.0, 10.0, 0.0][k]
	var slak: String = ["slaapt", "wakker", "schrikt", "schrikt", "duwt", "duwt", "duizelt"][k]
	if p.has("rond"):
		hoek = p["rond"] * 30.0
		slak = "vliegt"
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	# de zuil: roze banen, en 's avonds licht erin
	_ring(v, 5.0, 2, 28, func(a: float, y: int):
		var s := fposmod((a - deg_to_rad(hoek)) / TAU * 10.0, 2.0)
		if y < 4 or y == 11 or y == 12: return GOUD[2]
		if s < 1.0: return Palet.ROZE[1]
		return Palet.LICHT if nacht else WIT[0], 1.6)
	# vier plaatsen: ze rijden links naar je toe en rechts van je af
	for i in 4:
		var t := deg_to_rad(90.0 - i * 90.0 - hoek)
		var x := cos(t) * 13.8
		var z := sin(t) * 13.8
		var op: int = [1, 3, 1, 3][i]
		if i == 0:
			match slak:
				"vliegt":
					# hij houdt zich met zijn voet vast en waait naar buiten, zijn huis voorop
					var los: Array = []
					for q in _slak("vliegt"): los.append({"x": int(q["x"]), "y": 7 - int(q["z"]), "z": int(q["y"]) + 1, "k": q["k"]})
					_vrij(v, los, t - PI / 2.0, x, 6, z)
				"duwt": pass
				_: _vrij(v, _slak(slak), t - PI / 2.0, x, 3 + op, z)
			if slak in ["duwt", "vliegt"]: _vrij(v, _zadel(), t - PI / 2.0, x, 4 + op, z)
		else: _vrij(v, [_walvis, _wortel, _eend][i - 1].call(), t - PI / 2.0, x, 3 + op, z)
		for y in range(3, 30): v.append({"x": roundi(x), "y": y, "z": roundi(z), "k": GOUD[2] if (y / 2) % 2 else GOUD[0]})
	if slak == "duwt": _bij(v, _slak("duwt"), (k - 4) * 4, 0, 27)
	# het windrad: zes papieren schoepen, het kijkt naar rechtsonder
	const HART := 58
	Vorm.bx(v, 0, 48, 0, 1, HART - 47, 1, Palet.HOUT[4])
	var rad := deg_to_rad(hoek * 2.0 + 12.0)
	for y in range(-10, 11):
		for z in range(-10, 11):
			var r := Vector2(y, z).length()
			if r > 10.1: continue
			var s := fposmod((atan2(y, z) + rad) / TAU * 6.0, 6.0)
			var deel := s - floorf(s)
			if r < 1.6: v.append({"x": 2, "y": HART + y, "z": z, "k": GOUD[2]})
			elif deel < 0.62 + (0.12 if r < 4.0 else 0.0) and r < 10.3 - deel * 3.4:
				var rij: Array = [Palet.ROZE, Palet.GEEL, Palet.MINT, Palet.ROZE, Palet.GEEL, Palet.MINT][int(s)]
				v.append({"x": 1, "y": HART + y, "z": z, "k": rij[1] if deel < 0.3 else rij[2]})
	return v

static func _zadel() -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 1, 0, 4.0, 1.6, 3.0, Palet.LILA[2], {"e": 3.0, "ymin": 0})
	return v

## De slak: hij lijkt bij de molen te horen, tot je tikt. Neus naar +x, midden van zijn voet op (0, 0).
static func _slak(hoe: String) -> Array:
	var v: Array = []
	Vorm.ell(v, 0.5, 1.0, 0, 8.6, 2.0, 2.8, LIJF[1], {"e": 2.8, "ymin": 0})
	# zijn huis met een krul
	var hy := 8.0
	var n := v.size()
	Vorm.ell(v, -2.0, hy, 0, 6.2, 6.0, 4.0, Palet.LILA[2], {"e": 2.1, "ymin": 1})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var dx := float(q["x"]) + 2.0
		var dy := float(q["y"]) - hy
		var s := fposmod(sqrt(dx * dx + dy * dy) - atan2(dy, dx) / TAU * 3.4, 3.4)
		q["k"] = Palet.LILA[4] if s < 1.0 else (Palet.LILA[1] if s < 2.1 else Palet.LILA[2])
	# de kop
	Vorm.ell(v, 7.2, 5.0, 0, 3.0, 4.2, 3.0, LIJF[1], {"e": 2.5, "ymin": 0})
	Vorm.verf(v, 8, 12, 0, 4, -4, 4, LIJF[0])
	var hoog: int = {"slaapt": 1, "duizelt": 2, "duwt": 2}.get(hoe, 4)
	var top := 9 + hoog
	for s: int in [-1, 1]:
		var z := 1 if s > 0 else -3
		Vorm.bx(v, 7, 9, z + (0 if s < 0 else 1), 1, hoog, 1, LIJF[1])
		match hoe:
			"slaapt", "duizelt":
				Vorm.bx(v, 6, top, z, 3, 2, 2, LIJF[0])
				Vorm.bx(v, 9, top, z, 1, 1, 2, OOG if hoe == "duizelt" else Color("#8A5A4C"))
				if hoe == "duizelt": Vorm.bx(v, 9, top + 1, z + (0 if s < 0 else 1), 1, 1, 1, OOG)
			_:
				Vorm.bx(v, 6, top, z, 3, 3, 2, WIT[0])
				Vorm.bx(v, 9, top + (1 if hoe == "schrikt" else 0), z + (0 if s > 0 else 1), 1, 1 if hoe == "schrikt" else 2, 1, OOG)
	match hoe:
		"schrikt", "vliegt": Vorm.bx(v, 10, 3, -1, 1, 3, 2, Color("#8C4650"))
		"duwt": Vorm.bx(v, 10, 4, -1, 1, 1, 3, Color("#8C4650"))
		"wakker": Vorm.bx(v, 10, 4, 0, 1, 1, 1, Color("#8C4650"))
		_: Vorm.bx(v, 10, 4, -1, 1, 1, 2, LIJF[2])
	for z in [-3, 2]: Vorm.verf(v, 8, 11, 5, 5, z, z, Palet.ROZE[2])
	return v

static func _wortel() -> Array:
	var v: Array = []
	for i in 14:
		var x := i - 6
		var r := 3.4 - 2.6 * pow(i / 13.0, 1.7)
		Vorm.ell(v, x, 4.0, 0, 0.6, r, r, Palet.HERFST[2 if i % 4 else 3], {"e": 2.0})
	for q in [[-8, 4, 0], [-9, 6, 0], [-9, 5, 2], [-9, 5, -2], [-10, 4, 1]]: Vorm.tak(v, Vector3(-6, 4, 0), Vector3(q[0], q[1], q[2]), 0.6, Palet.LOOF[2])
	Vorm.ell(v, -1, 7, 0, 3.0, 1.2, 2.4, Palet.LILA[2], {"e": 3.0})
	return v

static func _eend() -> Array:
	var v: Array = []
	Vorm.ell(v, -0.5, 4.0, 0, 7.0, 4.2, 4.8, GOUD[2], {"e": 2.4, "ymin": 0})
	Vorm.ell(v, -6.5, 7.4, 0, 2.0, 2.0, 1.8, GOUD[2], {"e": 2.4})
	for s: int in [-1, 1]: Vorm.ell(v, -1.5, 4.6, s * 4.6, 3.4, 2.0, 1.0, GOUD[1], {"e": 2.4})
	Vorm.ell(v, 4.0, 11.0, 0, 3.8, 3.8, 3.6, GOUD[2], {"e": 2.3})
	for z in [-3, 2]: Vorm.bx(v, 7, 11, z, 1, 2, 1, OOG)
	Vorm.bx(v, 7, 9, -2, 3, 1, 4, Palet.HERFST[3])
	return v

static func _walvis() -> Array:
	var v: Array = []
	Vorm.ell(v, 1.0, 5.0, 0, 8.0, 4.8, 5.0, Palet.BLAUW[2], {"e": 2.4, "ymin": 0})
	Vorm.verf(v, -9, 12, 0, 2, -9, 9, WIT[0])
	for s: int in [-1, 1]:
		Vorm.bx(v, 3, 5, 5 * s, 2, 3, 1, WIT[0])
		Vorm.bx(v, 4, 5, 6 * s if s > 0 else -5, 1, 2, 1, OOG)
		Vorm.bx(v, -1, 2, 5 * s, 4, 2, 1, Palet.BLAUW[3])
	Vorm.tak(v, Vector3(-6, 5, 0), Vector3(-9, 10, 0), 1.2, Palet.BLAUW[2])
	for s: int in [-1, 1]: Vorm.bx(v, -11, 11, 1 if s > 0 else -5, 4, 2, 5, Palet.BLAUW[3])
	return v

static func _dakhoogte(d: float) -> float:
	var t := maxf(0.0, 1.0 - d / DAK_R)
	return 4.0 + 14.0 * t + 2.5 * t * t * t

## Het dak: twaalf banen mint en wit, een schulprand en een gouden knop. y 0 = onderkant van de rand.
static func molendak(p := {}) -> Array:
	var v: Array = []
	_kap(v, DAK_R, _dakhoogte, func(a: float, d: float, y: int) -> Color:
		var w := int(floorf(a / TAU * 12.0)) % 2 == 0
		if d < 2.6: return GOUD[2]
		return (Palet.MINT[2] if d < 14.0 else Palet.MINT[3]) if w else (WIT[0] if d < 16.0 else WIT[1]))
	_ring(v, DAK_R + 0.8, 0, 6, func(a: float, y: int):
		if cos(a) + sin(a) < -0.3: return null
		var s := a / TAU * 24.0
		var t := s - floorf(s)
		if y < 2 and absf(t - 0.5) > (0.40 if y == 1 else 0.22): return null
		if y == 5: return GOUD[2]
		if y == 4: return GOUD[1]
		return Palet.ROZE[2] if int(s) % 2 == 0 else WIT[0], 1.3)
	for q in _lampplek():
		if q.x + q.y > -8: Vorm.bx(v, q.x, 4, q.y, 1, 2, 1, Palet.LICHT)
	if p.get("nacht", false):
		for i in 12:
			var a := TAU * i / 12.0
			for j in 5:
				var d := 4.6 + j * 3.4
				if cos(a) + sin(a) > -0.4: Vorm.bx(v, roundi(cos(a) * d), roundi(_dakhoogte(d)) + 1, roundi(sin(a) * d), 1, 1, 1, Palet.LICHT)
	Vorm.ell(v, 0, 20.5, 0, 2.0, 2.0, 2.0, GOUD[2], {"e": 2.2})
	return v

static func _lampplek() -> Array:
	var uit: Array = []
	for i in LAMPEN:
		var a := TAU * (i + 0.5) / LAMPEN
		uit.append(Vector2i(roundi(cos(a) * (DAK_R + 1.6)), roundi(sin(a) * (DAK_R + 1.6))))
	return uit

## De lampjes die even uit zijn, om en om (3 beeldjes). Ze liggen precies over de lampjes van het dak heen.
static func daklampjes(p := {}) -> Array:
	var v: Array = []
	var i := 0
	for q in _lampplek():
		if q.x + q.y > -6 and i % 3 == int(p.get("beeld", 0)): Vorm.bx(v, q.x, 4, q.y, 1, 2, 1, Palet.GEEL[3])
		i += 1
	return v

# ------------------------------------------------------------------ het reuzenrad in de verte (in pixels)

const RAD_R := 29

## De poten waar het rad op rust; blijven staan als het rad er vandoor gaat. Voetpunt = midden onder.
static func radvoet(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(44, 46, false, Image.FORMAT_RGBA8)
	for s in [-1, 1]:
		_lijn(img, Vector2(21, 4), Vector2(21 + s * 17, 45), Palet.LILA[3], 2)
	_lijn(img, Vector2(13, 26), Vector2(30, 26), Palet.LILA[2], 1)
	for y in range(1, 6): for x in range(19, 25): _zet(img, x, y, Palet.LILA[4] if y > 1 else Palet.LILA[3])
	_omlijn(img, 0.8)
	return Art.Plaat.new(img, -22, -45)

## Het rad zelf, `beeld` 0 .. 3 = een kwart slag verder in stapjes. Midden = midden van het rad.
static func reuzenrad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r := RAD_R
	var m := r + 8
	var img := Image.create_empty(m * 2 + 1, m * 2 + 1, false, Image.FORMAT_RGBA8)
	var bakjes := [Palet.ROZE[2], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[2]]
	var a0 := TAU / 32.0 * k + 0.12
	for i in 8:
		var a := a0 + TAU * i / 8.0
		_lijn(img, Vector2(m, m), Vector2(m + cos(a) * (r - 1), m + sin(a) * (r - 1)), WIT[1])
	for y in range(-r - 1, r + 2):
		for x in range(-r - 1, r + 2):
			var d := Vector2(x, y).length()
			if absf(d - r) < 0.9: _zet(img, m + x, m + y, WIT[0] if y < x else WIT[2])
			elif absf(d - r * 0.62) < 0.55: _zet(img, m + x, m + y, WIT[1])
			elif d < 3.2: _zet(img, m + x, m + y, GOUD[2])
	_omlijn(img, 0.82)
	var nacht: bool = p.get("nacht", false)
	for i in 16:
		var a := a0 + TAU * (i + 0.5) / 16.0
		var q := Vector2i(m + roundi(cos(a) * r), m + roundi(sin(a) * r))
		_zet(img, q.x, q.y, Palet.LICHT)
		if nacht: for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: _zet(img, q.x + d.x, q.y + d.y, Palet.LICHT_D if d.x + d.y > 1 else Palet.LICHT)
	if nacht:
		for i in 8:
			var a := a0 + TAU * i / 8.0
			for d in [7, 12, 23]: _zet(img, m + roundi(cos(a) * d), m + roundi(sin(a) * d), Palet.LICHT)
	for i in 8:
		var a := a0 + TAU * i / 8.0
		var c := Vector2i(m + roundi(cos(a) * r), m + roundi(sin(a) * r))
		var kl: Color = bakjes[i % 4]
		for y in range(0, 7):
			for x in range(-3, 4):
				if y == 0 and absi(x) > 1 or y == 6 and absi(x) == 3: continue
				_zet(img, c.x + x, c.y + y, kl.darkened(0.30) if y == 3 and absi(x) < 3 else (kl.lightened(0.25) if y < 2 else (kl if x > -2 else kl.darkened(0.12))))
	return Art.Plaat.new(img, -m, -m)

# ------------------------------------------------------------------ de suikerspinwagen

## Een kermiswagentje met een toonbank aan de rechterkant (+x). Midden van de vloer op (0, 0).
static func suikerwagen(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	# wielen
	for z in [-9, 8]:
		for y in range(-4, 5):
			for u in range(-4, 5):
				var d := Vector2(y, u).length()
				if d > 4.3: continue
				Vorm.bx(v, 8, 4 + y, z + u, 1, 1, 1, Palet.HOUT[4] if d > 3.1 else (GOUD[2] if d < 1.3 else Palet.HOUT[1]))
	Vorm.bx(v, -7, 2, -13, 15, 2, 27, Palet.HOUT[4])
	# de bak met banen
	for z in range(-13, 14):
		var roze := floori((z + 13) / 3.0) % 2 == 0
		Vorm.bx(v, -7, 4, z, 15, 7, 1, Palet.ROZE[1] if roze else WIT[0])
	Vorm.bx(v, -7, 4, 13, 15, 7, 1, Palet.ROZE[2])
	Vorm.verf(v, -7, 7, 9, 10, -13, 13, Palet.ROZE[3])
	Vorm.verf(v, -7, 7, 4, 4, -13, 13, Palet.ROZE[3])
	# toonbank
	Vorm.bx(v, 1, 11, -14, 10, 1, 29, Palet.HOUT[0])
	Vorm.bx(v, -7, 11, -13, 8, 1, 27, Palet.HOUT[3])
	# achterwand en stijlen
	for z in range(-13, 14): Vorm.bx(v, -7, 12, z, 1, 18, 1, (Palet.LICHT if z % 4 else Palet.LICHT_D) if nacht else (Palet.ROZE[0] if z % 4 else Palet.ROZE[1]))
	for z in [-13, 13]:
		Vorm.bx(v, 8, 12, z, 1, 18, 1, WIT[0])
		Vorm.bx(v, -7, 12, z, 1, 18, 1, WIT[1])
	# luifel: schuin naar voren, met een schulprand
	for z in range(-15, 16):
		var roze := floori((z + 15) / 4.0) % 2 == 0
		var k: Color = Palet.ROZE[2] if roze else WIT[0]
		for x in range(-9, 12):
			var y := 32 - maxi(0, x + 3) / 4
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, k)
		var u := posmod(z + 15, 4)
		Vorm.bx(v, 11, 26 if u in [1, 2] else 27, z, 1, 3 if u in [1, 2] else 2, 1, k.darkened(0.03))
	# de spinmachine: een grote bak met een draaiend hart
	Vorm.cil(v, 5, 12, -7, 4.2, 3, Palet.MINT[2])
	Vorm.cil(v, 5, 15, -7, 4.6, 1, Palet.MINT[0])
	Vorm.cil(v, 5, 15, -7, 3.0, 1, Palet.ROZE[1])
	Vorm.cil(v, 5, 16, -7, 0.9, 2, Palet.STEEN[2])
	# drie suikerspinnen op een stokje
	for i in 3:
		var z := 1 + i * 5
		var rij: Array = [Palet.BLAUW, Palet.ROZE, Palet.GEEL][i]
		Vorm.bx(v, 6, 12, z, 1, 3, 1, Palet.HOUT[2])
		Vorm.ell(v, 6, 17.4, z, 2.2, 2.9, 2.1, rij[1], {"e": 2.1})
		Vorm.verf(v, 4, 8, 14, 16, z - 2, z + 2, rij[2])
	return v

## De reuzensuikerspin op het dak van de wagen, of toch niet? 0 slaapt, 1 oren, 2 kop met de ogen dicht, 3 blaat, 4 kijkt boos, 5 likt.
static func suikerspin(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	# het papieren puntzakje
	for j in 9: Vorm.cil(v, 0, j, 0, 0.8 + j * 0.36, 1, WIT[0] if (j / 2) % 2 == 0 else Palet.ROZE[3])
	_pluis(v, 0, 15.5, 0, 7.8, 7.4, 4)
	if k == 0: return v
	var kop := Color("#7E6A74")
	var ys := 14
	for s: int in [-1, 1]:                                  # hangoren
		Vorm.bx(v, 4, ys + 3, 6 if s > 0 else -9, 3, 2, 4, kop.lightened(0.12))
		Vorm.bx(v, 6, ys + 3, 7 if s > 0 else -8, 1, 1, 2, Palet.ROZE[2])
	if k == 1: return v
	Vorm.ell(v, 7.0, ys, 0, 3.6, 4.6, 3.8, kop, {"e": 2.6})
	Vorm.ell(v, 9.2, ys - 2.4, 0, 2.2, 2.0, 2.8, kop.lightened(0.18), {"e": 2.6})
	_pluis(v, 6.0, ys + 5.0, 0, 3.4, 2.4, 9)
	for s: int in [-1, 1]:
		var z := 1 if s > 0 else -3
		if k == 2: Vorm.bx(v, 10, ys + 1, z, 1, 1, 2, WIT[2])
		else:
			Vorm.bx(v, 10, ys + 1, z, 1, 3, 2, WIT[0])
			Vorm.bx(v, 11, ys + 1, z + (0 if s > 0 else 1), 1, 2, 1, OOG)
	Vorm.bx(v, 11, ys - 2, -1, 1, 1, 2, OOG)
	if k == 3: Vorm.bx(v, 11, ys - 4, -1, 1, 2, 2, Color("#B4566A"))
	if k == 5:
		Vorm.bx(v, 11, ys - 4, 0, 1, 1, 2, Palet.ROZE[2])
		Vorm.bx(v, 11, ys - 3, 2, 1, 2, 2, Palet.ROZE[2])
	return v

## Een pluk suikerspin: een bol van gesponnen draden die schuin omhoog lopen, met een puntje bovenop.
static func _pluis(v: Array, cx: float, cy: float, cz: float, r: float, h: float, zaad: int) -> void:
	var rij: Array = Palet.BLOESEM
	for x in range(floori(cx - r - 1), ceili(cx + r + 1) + 1):
		for z in range(floori(cz - r - 1), ceili(cz + r + 1) + 1):
			for y in range(floori(cy - h), ceili(cy + h * 1.35) + 1):
				var ny := (y - cy) / h
				var a := atan2(z - cz, x - cx)
				var d := Vector2(x - cx, z - cz).length() / r
				# onderaan smaller, bovenaan een krulletje; de draden maken de rand hobbelig
				var draad := sin(a * 2.0 - y * 1.05 + zaad)
				var breed := sqrt(maxf(0.0, 1.0 - ny * ny)) if ny < 0.86 else maxf(0.0, 0.50 - (ny - 0.86) * 1.0)
				breed = breed * (1.0 + 0.07 * draad) if ny > -0.5 else breed * 0.95
				if d > breed or (d < breed - 0.42 and ny < 0.6): continue
				var t := 0.40 - ny * 0.28 - (x - cx - z + cz) / r * 0.10 - draad * 0.26 + (Ruis.punt(x, y * 31 + z, zaad) - 0.5) * 0.14
				v.append({"x": x, "y": y, "z": z, "k": rij[clampi(int(t * 5.0), 0, 4)]})

# ------------------------------------------------------------------ de kop-van-jut

const JUT_H := 46

## De vaste toren: het voetstuk en de lat met kleuren van mint naar rood. De voorkant kijkt naar +z.
static func jut_toren(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -7, 0, -4, 14, 3, 20, Palet.LILA[3])
	Vorm.verf(v, -7, 6, 2, 2, -4, 15, Palet.LILA[2])
	Vorm.bx(v, -4, 3, -2, 8, JUT_H, 3, Palet.BLAUW[2])
	for y in range(3, JUT_H + 2):
		var t := (y - 3.0) / JUT_H
		var rij: Array = Palet.MINT if t < 0.34 else (Palet.GEEL if t < 0.58 else (Palet.HERFST if t < 0.80 else Palet.ROOD))
		Vorm.bx(v, -3, y, 1, 6, 1, 1, rij[2] if (y - 3) % 8 != 0 else WIT[0])
		Vorm.bx(v, 0, y, 1, 1, 1, 1, Palet.BLAUW[4])
		if (y - 3) % 6 == 3: Vorm.bx(v, 4, y, -1, 1, 1, 1, Palet.LICHT)
	# het bordje bovenop
	Vorm.bx(v, -6, JUT_H + 1, -4, 12, 3, 6, GOUD[2])
	Vorm.verf(v, -6, 5, JUT_H + 1, JUT_H + 1, -4, 1, GOUD[3])
	# het kussen waar je op slaat
	Vorm.cil(v, 0, 3, 9, 5.0, 1, Palet.LILA[4])
	Vorm.cil(v, 0, 4, 9, 4.2, 2, Palet.ROOD[2])
	return v

## Wat er aan de toren beweegt: de hamer, het blokje en de bel.
## 0 rust, 1 hamer omhoog, 2 klap, 3 blokje op weg, 4 op het hoogste punt, 5 zakt sip, 6 tegen de bel, 7 de bel vliegt weg, 8 bel op het blokje, 9 gluurt.
static func jut(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var y: int = [14, 14, 14, 23, 33, 22, 41, 41, 14, 14][k]
	# het blokje met een snoetje
	Vorm.bx(v, -3, y, 2, 7, 7, 3, Palet.ROOD[2])
	Vorm.verf(v, -3, 3, y + 6, y + 6, 2, 4, Palet.ROOD[1])
	for x in [-2, 1]:
		if k == 5: Vorm.bx(v, x, y + 3, 4, 2, 1, 1, OOG)
		else:
			Vorm.bx(v, x, y + 3, 4, 2, 2, 1, WIT[0])
			Vorm.bx(v, x + (1 if k == 0 else 0), y + 3 + (1 if k in [3, 4, 6, 7] else 0), 4, 1, 1, 1, OOG)
	if k in [2, 3, 4, 6, 7]: Vorm.bx(v, -1, y + 1, 4, 3, 1, 1, Color("#8C4650"))
	elif k == 5: Vorm.bx(v, -1, y + 1, 4, 3, 1, 1, Palet.ROOD[3])
	# de bel
	if k < 7: _bel(v, 0, JUT_H + 4, -1)
	elif k == 7: _bel(v, 0, JUT_H + 22, -1)
	elif k == 8: _bel(v, 0, y + 2, 3)
	else: _bel(v, 0, y + 6, 3)
	# de hamer ligt met zijn kop op het kussen; iemand onzichtbaars tilt hem op
	if k == 1:
		Vorm.tak(v, Vector3(0, 19, 21), Vector3(0, 27, 14), 0.8, Palet.HOUT[1])
		_hamerkop(v, 0, 27, 12)
	else:
		Vorm.tak(v, Vector3(0, 8, 13), Vector3(0, 5, 21), 0.8, Palet.HOUT[1])
		_hamerkop(v, 0, 6, 9)
	return v

static func _hamerkop(v: Array, x: int, y: int, z: int) -> void:
	Vorm.bx(v, x - 5, y, z - 2, 11, 6, 5, Palet.HOUT[3])
	Vorm.bx(v, x - 5, y, z - 2, 2, 6, 5, GOUD[2])
	Vorm.bx(v, x + 4, y, z - 2, 2, 6, 5, GOUD[2])

static func _bel(v: Array, x: int, y: int, z: int) -> void:
	Vorm.cil(v, x, y, z, 4.4, 1, GOUD[3])
	Vorm.ell(v, x, y + 1, z, 3.8, 4.6, 3.8, GOUD[2], {"e": 2.3, "ymin": y + 1})
	Vorm.bx(v, x, y + 5, z, 1, 2, 1, GOUD[4])
	Vorm.verf(v, x + 2, x + 4, y + 2, y + 4, z - 1, z, GOUD[0])

# ------------------------------------------------------------------ de egel met ballonnen

## Het kistje waar hij op zit.
static func kistje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, -5, 11, 5, 11, Palet.HOUT[1])
	for y in [0, 4]: Vorm.verf(v, -5, 5, y, y, -5, 5, Palet.HOUT[3])
	Vorm.verf(v, -5, 5, 2, 2, -5, 5, Palet.HOUT[2])
	return v

## Een egel die ballonnen verkoopt; dat is niet handig. Hij kijkt naar linksonder en is zo klein als de andere kleine bewoners.
## 0 .. 3 de ballonnen wiegen, 4 knal, 5 schrik, 6 blaast een nieuwe op, 7 bijna klaar.
static func ballonnen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var huid := Color("#FFE3C2")
	# een bol vol stekels, met vooraan een plat gezicht en een buik (z = voor)
	Vorm.ell(v, 0, 5.8, -1.2, 5.8, 6.4, 5.0, STEKEL[1], {"e": 2.25, "ymin": 0})
	for q in v:
		var h := posmod(int(q["x"]) * 3 + int(q["y"]) * 2 + int(q["z"]), 5)
		q["k"] = STEKEL[0] if h == 0 else (STEKEL[2] if h == 2 else STEKEL[1])
	Vorm.ell(v, 0, 2.2, 1.6, 4.0, 3.2, 3.0, huid.lerp(Palet.PLEISTER[0], 0.4), {"e": 3.4, "ymin": 0})
	Vorm.ell(v, 0, 6.6, 1.6, 4.4, 3.2, 3.4, huid, {"e": 3.6})
	Vorm.ell(v, 0, 5.6, 5.4, 1.5, 1.4, 1.2, huid, {"e": 2.6})
	for x in range(-4, 5): Vorm.bx(v, x, 9 if x % 2 else 8, 4, 1, 2 if x % 2 else 3, 2, STEKEL[2 if x % 2 else 1])      # een pony van stekels
	for x in [-4, 2]: Vorm.bx(v, x, 0, 4, 3, 2, 3, STEKEL[0])
	Vorm.bx(v, -8, 4, 1, 3, 2, 2, STEKEL[0])                      # het pootje met de touwtjes
	if k in [6, 7]:
		for x in [-3, 3]: Vorm.ell(v, x, 5.0, 4.6, 1.5, 1.5, 1.2, Palet.ROZE[1], {"e": 2.2})
	if k == 6: _ballon(v, 0, 2, 9, 2.0, Palet.BLAUW)
	if k == 7: _ballon(v, 0, 1, 12, 3.4, Palet.BLAUW)
	var uit := Art.bak(v)
	# ogen, wangen en neus in pixels, op de voorkant van het gezicht
	var oog: Array = ["kwk", "kkk", "kkk"]
	if k in [4, 5]: oog = [".ww.", "wkkw", "wkkw", ".ww."]
	elif k in [6, 7]: oog = ["k.k", ".k."]
	for x in [-2, 3]:
		var q := _voorkant(x, 7, 5)
		uit = _erop(uit, Teken.vel(oog, {"k": OOG}, q.x - (1 if k in [4, 5] else 0), q.y - 1))
		if k < 6 and x > 0: uit = _erop(uit, Teken.vel(["PP."], {"P": Palet.ROZE[2]}, q.x + 2, q.y + 3))
	var neus := _voorkant(0, 6, 6)
	if k < 6: uit = _erop(uit, Teken.vel(["kkkk", "kkkk", ".kk."], {"k": OOG}, neus.x - 1, neus.y - 1))
	# de ballonnen zweven elk op hun eigen plek (px, ten opzichte van het voetpunt); de touwtjes komen samen in zijn pootje
	var hand := Vector2(_voorkant(-7, 6, 2))
	var bal := [[-32, -40, Palet.MINT], [-7, -45, Palet.GEEL], [-21, -58, Palet.ROZE], [8, -36, Palet.BLAUW]]
	var lijnen := Image.create_empty(120, 120, false, Image.FORMAT_RGBA8)
	var lagen: Array = []
	for i in bal.size():
		var wieg: int = 0 if k > 3 else [0, 1, 0, -1][(k + i) % 4]
		var bx: int = bal[i][0] + wieg
		var by: int = bal[i][1] + (1 if k < 4 and (k + i) % 4 == 2 else 0)
		if i == 3 and k > 4: continue
		if i == 3 and k == 4:
			lagen.append(Teken.vel(["B......b......B", ".bb....b....bb.", "..bB.......Bb..", "...............", "......www......", "bbb..wwwww..bbb", "......www......", "...............", "..bB.......Bb..", ".bb....b....bb.", "B......b......B"], {}, bx - 7, by - 15))
			continue
		var b: Array = []
		_ballon(b, 0, 0, 0, 4.0, bal[i][2])
		var bp := Art.bak(b)
		lagen.append(Art.Plaat.new(bp.img, bp.dx + bx, bp.dy + by))
		var na := Vector2(bx, by + 2)                              # een draad met een lichte bocht
		for t in 81:
			var q := hand.lerp(na, t / 80.0) + Vector2(-sin(PI * t / 80.0) * (na.x - hand.x) * 0.22, 0)
			_zet(lijnen, 60 + roundi(q.x), 90 + roundi(q.y), Palet.STEEN[4])
	uit = _erop(uit, Art.Plaat.new(lijnen, -60, -90))
	for l in lagen: uit = _erop(uit, l)
	var vak := uit.img.get_used_rect()
	return Art.Plaat.new(uit.img.get_region(vak), uit.dx + vak.position.x, uit.dy + vak.position.y)

## De pixel links boven op de voorkant (+z) van een voxel.
static func _voorkant(x: int, y: int, z: int) -> Vector2i:
	return Vector2i((x - z) * 2 - 2, x + z - y * 2 + 2)

static func _ballon(v: Array, x: int, y: int, z: int, r: float, rij: Array) -> void:
	Vorm.bx(v, x, y, z, 1, 1, 1, rij[3])
	var n := v.size()
	Vorm.ell(v, x, y + 1 + r * 1.1, z, r, r * 1.15, r, rij[2], {"e": 2.1})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var l := Vector3(q["x"] - x, q["y"] - y - 1 - r * 1.1, q["z"] - z) / r
		if l.x > 0.45 and l.y > 0.2 and l.z < 0.35 and l.z > -0.6: q["k"] = rij[0]
		elif l.y < -0.55: q["k"] = rij[3]

# ------------------------------------------------------------------ het bord

## Het bord bij de ingang, met een draaimolentje erop getekend; kijkt naar +x. Regels zijn streepjes.
static func kermisbord(p := {}) -> Array:
	var v: Array = []
	for x in [-9, 8]:
		Vorm.bx(v, x, 0, 0, 2, 25, 2, Palet.HOUT[4])
		Vorm.bx(v, x - 1, 0, -1, 4, 2, 4, Palet.STEEN[2])
		Vorm.bx(v, x, 25, 0, 2, 2, 2, GOUD[2])
	Vorm.bx(v, -8, 6, 0, 17, 18, 1, Palet.LILA[3])
	Vorm.bx(v, -7, 7, 1, 15, 16, 1, WIT[0])
	# het plaatje: een draaimolentje
	for j in 4: Vorm.bx(v, -1 - j, 21 - j, 1, 3 + j * 2, 1, 1, Palet.ROZE[2] if j % 2 == 0 else Palet.MINT[2])
	for x in [-3, 0, 3]: Vorm.bx(v, x, 14, 1, 1, 4, 1, GOUD[3])
	Vorm.bx(v, -4, 13, 1, 9, 1, 1, Palet.ROZE[3])
	for j in 2: Vorm.bx(v, -5, 11 - j * 2, 1, [11, 8][j], 1, 1, Palet.AARDE[4])
	# een dakje
	for x in range(-11, 12):
		for z in range(-2, 5):
			Vorm.bx(v, x, 26 - maxi(0, absi(z - 1) - 1), z, 1, 1, 1, Palet.LILA[2] if x % 4 else Palet.LILA[3])
	if p.get("licht", false):                                # lampjes om de rand, en een half rondje dat op de grond viel
		for i in 9: for q in [[-8 + i * 2, 23], [-8 + i * 2, 6]]: Vorm.bx(v, q[0], q[1], 2, 1, 1, 1, Palet.LICHT if i % 2 else Palet.LICHT_D)
		for y in range(8, 23, 2): for x in [-8, 8]: Vorm.bx(v, x, y, 2, 1, 1, 1, Palet.LICHT if y % 4 else Palet.LICHT_D)
		for q in [[-3, 0], [-2, 0], [-1, 0], [0, 1], [0, 2], [-1, 3], [-2, 3], [-3, 3]]: Vorm.bx(v, q[0], 0, 6 + q[1], 1, 1, 1, GOUD[3])
	return Vorm.draai(v) if p.get("om", false) else v

# ------------------------------------------------------------------ lampjes aan een draad (in pixels)

## Een draad van (0, 0) naar (dx, dy) in pixels die `zak` px doorhangt, met gekleurde lampjes om de 11 px.
## `uit` 0 .. 2: alleen de lampjes die even uit zijn (voor het knipperen).
static func snoer(p := {}) -> Art.Plaat:
	var dx: int = p.get("dx", 90)
	var dy: int = p.get("dy", -50)
	var zak: float = p.get("zak", 14.0)
	var x0 := mini(0, dx) - 5
	var y0 := mini(0, dy) - 5
	var img := Image.create_empty(absi(dx) + 10, absi(dy) + roundi(zak) + 16, false, Image.FORMAT_RGBA8)
	var pt := func(t: float) -> Vector2i: return Vector2i(roundi(dx * t) - x0, roundi(dy * t + sin(PI * t) * zak) - y0)
	var n := maxi(absi(dx), absi(dy))
	var uit: int = p.get("beeld", -1)
	if uit < 0:
		for s in n * 2 + 1:
			var q: Vector2i = pt.call(s / (n * 2.0))
			_zet(img, q.x, q.y, Palet.LILA[5])
	var stuks := int(n / 11.0)
	for i in stuks:
		if uit >= 0 and i % 3 != uit: continue
		var q: Vector2i = pt.call((i + 0.5) / stuks)
		var kl: Array = [Palet.ROZE, Palet.GEEL, Palet.MINT, Palet.BLAUW][i % 4]
		_zet(img, q.x, q.y + 1, Palet.LILA[5])
		for y in 4:
			for x in range(-1, 3):
				if y in [0, 3] and x in [-1, 2]: continue
				_zet(img, q.x + x, q.y + 2 + y, (Palet.LICHT if x + y < 3 else Palet.LICHT_D) if uit < 0 else (kl[2] if x + y < 3 else kl[3]))
	return Art.Plaat.new(img, x0, y0)
