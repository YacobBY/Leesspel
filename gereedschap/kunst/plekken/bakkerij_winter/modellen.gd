# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de bakkerij in de winter. Alles kent twee standen: er ligt sneeuw (na = false), of de sneeuw is weg en alles is nat (na = true).
## `twee()` bakt een model in beide standen en geeft de plaat van nu, in een rechthoek waar allebei in passen: zo klopt dingen.json voor beide.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Jaar := preload("res://kern/jaargetijde.gd")

const OOG := Color("#4A3F47")
const ROET := Color("#6B4A48")
const ROET_L := Color("#85605A")
const HOUT: Array = Palet.HOUT
const S: Array = Palet.SNEEUW
const W: Array = Palet.WATER
const WIT: Array = Palet.WITHOUT
const STEENROOD: Array = Palet.BAKSTEEN
const KORST := [Color("#F0C68C"), Color("#E3AE70"), Color("#CF9259"), Color("#B57A4C"), Color("#96613F")]
const DEEG := [Color("#FFF7E2"), Color("#FFEDCB"), Color("#F2D9AE")]

static func tabel() -> Dictionary:
	var t := {}
	var m := {"oven": oven, "ovenbed": ovenbed, "schoorsteen": schoorsteen, "klok": klok, "broodrek": broodrek, "sneeuwhoop": sneeuwhoop, "veld": veld, "stokbrood": stokbrood,
		"toonbank": toonbank, "taart": taart, "kuil": kuil, "prijsbord": prijsbord, "raam": raam, "rode_draad": rode_draad, "lamp": lamp, "wolk": wolk, "emmer": emmer,
		"druppels": druppels, "wal": wal, "bult": bult, "vensterbank": vensterbank, "vooraan": vooraan}
	for n in m: t[n] = twee.bind(m[n])
	return t

# ------------------------------------------------------------------ hulpjes

static func leeg() -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func _als_plaat(v) -> Art.Plaat:
	if v is Array: v = Art.bak(v) if not v.is_empty() else null
	if v == null: return leeg()
	v.img.convert(Image.FORMAT_RGBA8)
	return v

static func twee(p: Dictionary, f: Callable) -> Art.Plaat:
	var a := _als_plaat(f.call(p, false))
	var b := _als_plaat(f.call(p, true))
	var ra := Rect2i(a.dx, a.dy, a.img.get_width(), a.img.get_height())
	var rb := Rect2i(b.dx, b.dy, b.img.get_width(), b.img.get_height())
	if a.img.get_width() == 1: ra = rb
	if b.img.get_width() == 1: rb = ra
	var r := ra.merge(rb)
	var nu: Art.Plaat = b if Jaar.nu == "winter" else a
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	img.blit_rect(nu.img, Rect2i(Vector2i.ZERO, nu.img.get_size()), Vector2i(nu.dx, nu.dy) - r.position if nu.img.get_width() > 1 else Vector2i.ZERO)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func samen(lijst: Array) -> Art.Plaat:                      ## [[Plaat, dx, dy], ...] over elkaar
	var r := Rect2i()
	for i in lijst.size():
		var q: Array = lijst[i]
		var s := Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height())
		r = s if i == 0 else r.merge(s)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Array in lijst:
		q[0].img.convert(Image.FORMAT_RGBA8)
		img.blend_rect(q[0].img, Rect2i(Vector2i.ZERO, q[0].img.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een berg sneeuw als vloeiende vorm: f(x, z) = hoe hoog het pak daar is. Per pixel getekend, met vier rustige tinten; geen treden zoals bij voxels.
## Het licht komt van rechtsboven: een helling naar +x is wit, een helling naar +z is blauw.
## `voor`: alleen de helft die voor het midden ligt, zonder randje, om over iets heen te leggen dat er middenin staat.
static func berg(f: Callable, x0: int, z0: int, x1: int, z1: int, hmax: float, voor := false) -> Art.Plaat:
	var l := 2 * (x0 - z1)
	var t := x0 + z0 - ceili(2.0 * hmax)
	var b := 2 * (x1 - z0) - l
	var h := x1 + z1 - t
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for py in h:
		for px in b:
			var s := (py + t) / 2.0
			var d := (px + l) / 4.0
			var y := hmax
			while y > 0.0:
				if f.call(s + d + y, s - d + y) >= y: break
				y -= 0.6
			if y <= 0.0: continue
			var x := s + d + y
			var z := s - d + y
			if voor and x + z < 0.0: continue
			var n: float = 0.34 - 0.45 * (f.call(x + 1.2, z) - f.call(x - 1.2, z)) + 0.42 * (f.call(x, z + 1.2) - f.call(x, z - 1.2)) + (0.05 if (px + py) % 2 else -0.05)
			img.set_pixel(px, py, S[0] if n > 0.24 else (S[1] if n > 0.0 else (S[2] if n > -0.32 else (S[3] if n > -0.8 else S[4]))))
	if voor: return Art.Plaat.new(img, l, t)
	var uit: Image = img.duplicate()
	for py in h:
		for px in b:
			if img.get_pixel(px, py).a < 0.5: continue
			if py + 1 >= h or img.get_pixel(px, py + 1).a < 0.5: uit.set_pixel(px, py, S[4])
			elif py == 0 or img.get_pixel(px, py - 1).a < 0.5: uit.set_pixel(px, py, S[3])
	return Art.Plaat.new(uit, l, t)

## Hoogte van een zachte bult in berg(): midden, stralen, hoogte.
static func _h(x: float, z: float, cx: float, cz: float, rx: float, rz: float, hoog: float, zaad := 1) -> float:
	var d := Vector2((x - cx) / rx, (z - cz) / rz).length() + (Ruis.vlek(x, z, 9.0, zaad) - 0.5) * 0.22
	return hoog * pow(maxf(0.0, 1.0 - d * d), 0.8) if d < 1.0 else 0.0

## Een ijspegel: licht in het midden, blauw aan de rand; zo zie je hem ook tegen wit. (px, py) = waar hij aan hangt.
static func _pegel(img: Image, x: int, y: int, lang: int, breed := 3) -> void:
	for i in lang:
		var b := maxi(1, roundi(breed * (1.0 - float(i) / lang)))
		for a in b: stip(img, x + a - b / 2, y + i, W[3] if b == 1 else (W[4] if a == 0 else (S[0] if a == b - 1 or b > 3 and a == b - 2 else W[1])))

# ------------------------------------------------------------------ de oven in zijn iglo

const RX := 20.0
const RZ := 21.0
const HOOG := 48.0

static func _straal(y: float) -> float: return pow(maxf(0.0, 1.0 - pow(y / HOOG, 2.35)), 0.43)
static func _voor(y: float) -> int: return roundi(RX * _straal(y))
static func _opening(y: float, z: float) -> float:                 ## 1 = de rand van het gat waar zijn gezicht in zit
	return Vector2(z / 13.5, maxf(0.0, y - 28.0) / 12.5).length() if y > 10.0 else 9.0

static func _baksteen(a: int, y: int, zaad := 1) -> Color:
	var rij := floori(y / 3.0)
	var af := posmod(a + (3 if rij & 1 else 0), 7)
	if posmod(y, 3) == 0 or af == 0: return STEENROOD[3].lerp(STEENROOD[2], 0.5)
	var n := Ruis.punt(floori((a + (3 if rij & 1 else 0)) / 7.0), rij, zaad)
	return STEENROOD[0].lerp(STEENROOD[1], 0.5) if n > 0.75 else (STEENROOD[1] if n > 0.30 else STEENROOD[2])

## Is dit punt binnen de oven? De koepel, met een dikke boog om het gezicht, groeven tussen de blokken en een gat als mond.
static func _binnen(x: float, y: float, z: float, na: bool) -> bool:
	if y < 0.0: return false
	if na and y < 9.0: return absf(x) <= 20.0 and absf(z) <= 21.0
	var r := Vector2(x / RX, z / RZ).length()
	if r > 1.12: return false
	var st := _straal(y)
	if x > 0.0:
		var o := _opening(y, z)
		if o < 1.0:
			if Vector2(z, maxf(0.0, y - 20.0)).length() < 7.6 and y > 11.0: return r <= st - 0.36
			return r <= st - 0.035
		if o < 1.24: return r <= st + (0.10 if not na else 0.03) - (0.05 if _boogvoeg(y, z) < 0.35 else 0.0)
	return r <= st

static func _boogvoeg(y: float, z: float) -> float:               ## afstand (voxels) tot de voeg tussen twee blokken van de boog
	if y > 28.0:
		var t := atan2(y - 28.0, z) / PI * 7.0
		return minf(fposmod(t, 1.0), 1.0 - fposmod(t, 1.0)) * 6.6
	return minf(fposmod(y - 10.0, 9.0), 9.0 - fposmod(y - 10.0, 9.0))

## De kleur van een punt op de buitenkant; l = licht (-1 .. 1).
static func _ovenkleur(x: float, y: float, z: float, l: float, na: bool, ogen: String, beeld: int) -> Color:
	var o := _opening(y, z) if x > 0.0 else 9.0
	var steen := func(k: float) -> Color:                          # een baksteen in het licht: 0 licht .. 4 donker
		return STEENROOD[clampi(roundi(k - l * 1.3), 0, 4)]
	if na and y < 9.4:
		if y > 7.0: return Palet.PLEISTER[1 if l > 0.0 else 2]
		return _rijsteen(z if x > 19.0 else x, y, 2.0, steen)
	if o < 1.0:
		var m := Vector2(z, maxf(0.0, y - 20.0)).length()
		if m < 7.6 and y > 11.0:
			if na:
				var top: float = 17.0 + [2, 4, 1, 5, 3, 6, 2, 7, 4, 1, 5, 3, 4, 2, 3, 5][posmod(int(z) + 7 + beeld * 5, 16)]
				if y < top: return Palet.LICHT if y < top - 3.0 else Palet.VUUR
				if y < top + 1.5: return Color("#D98058")
			return ROET if y > 13.0 else ROET_L
		if m < 10.4 and y > 11.0:
			var t := atan2(maxf(0.0, y - 20.0), z) / PI * 7.0 if y > 20.0 else y / 4.5
			if minf(fposmod(t, 1.0), 1.0 - fposmod(t, 1.0)) < 0.09: return Palet.PLEISTER[4]
			return Palet.PLEISTER[0 if l > -0.1 else 1]
		for mz: float in [-7.4, 7.4]:
			var a := z - mz
			var b := (y - 33.5) * 1.12
			var d := Vector2(a, b).length()
			if d > 5.4: continue
			if d > 4.4: return Palet.PLEISTER[0] if b > -2.5 else Palet.PLEISTER[2]
			var blik: float = {"links": 1.2, "rechts": -1.2}.get(ogen, 0.0)
			if ogen == "dicht" or ogen == "blij":
				var boog := (0.6 - a * a * 0.16) if ogen == "blij" else (-1.4 + a * a * 0.14)
				return OOG if absf(b - boog) < 0.85 and absf(a) < 3.7 else STEENROOD[1]
			if ogen == "pegel":                                       # hij kijkt scheel naar zijn eigen neus
				blik = -signf(mz) * 1.7
				b += 1.5
			if Vector2(a - blik, b).length() < 2.8: return S[0] if Vector2(a - blik + 0.9, b - 1.0).length() < 0.8 else OOG
			return S[0]
		if absf(absf(z) - 11.0) < 1.9 and absf(y - 27.0) < 1.5: return Palet.ROZE[2]                     # een blos
		return _rijsteen(z, y, 1.3, steen)
	if na: return _rijsteen(Vector2(x, z).angle() * 20.0, y, 2.2 if Ruis.vlek(x + z, y, 9.0, 4) > 0.45 else 1.5, steen)
	# blokken sneeuw
	var tint := 0.0
	if o < 1.24:
		if _boogvoeg(y, z) < 0.55: return S[4]
		l += 0.10
	else:
		var rij := floori(y / 8.0)
		if y < HOOG - 7.0:
			var omtrek := TAU * _straal(rij * 8 + 4.0) * 20.5
			var n := maxi(5, roundi(omtrek / 13.0))
			var a := (Vector2(x, z).angle() / TAU + 1.0) * n + (0.5 if rij & 1 else 0.0)
			var af := minf(fposmod(a, 1.0), 1.0 - fposmod(a, 1.0)) * omtrek / n
			var op := fposmod(y, 8.0)
			if af < 0.45 or op < 0.75: return S[5] if l < -0.1 else S[4]
			if op > 7.0 or af < 1.0: l += 0.22                         # een licht randje boven aan elk blok
			tint = (Ruis.punt(posmod(floori(a), n), rij, 5) - 0.5) * 0.34
	l += tint
	return S[0] if l > 0.30 else (S[1] if l > 0.02 else (S[2] if l > -0.28 else (S[3] if l > -0.60 else S[4])))

static func _rijsteen(a: float, y: float, k: float, steen: Callable) -> Color:
	var rij := floori(y / 3.4)
	var b := a + (3.6 if rij & 1 else 0.0) + 700.0
	if fposmod(y, 3.4) < 0.55 or fposmod(b, 7.2) < 0.5: return steen.call(k + 1.3)
	return steen.call(k + (Ruis.punt(floori(b / 7.2), rij, 3) - 0.5) * 1.5)

static func _neuspegel() -> Art.Plaat:
	var img := Image.create_empty(11, 29, false, Image.FORMAT_RGBA8)
	_pegel(img, 5, 1, 26, 7)
	var x := _voor(29) + 2
	return omlijn(Art.Plaat.new(img, x * 2 - 5, x - 54), W[5])

## ogen: recht (rust), pegel (hij kijkt naar zijn neus), dicht, links, rechts of blij. pegel: 0 geen, 1 hangt, 2 hij likt eraan. zucht: een wolkje uit zijn mond.
static func oven(p: Dictionary, na: bool) -> Art.Plaat:
	var ogen: String = p.get("ogen", "recht")
	if na and ogen == "recht": ogen = "blij"
	var g: int = p.get("pegel", 1)
	const L := -90
	const T := -122
	var img := Image.create_empty(182, 168, false, Image.FORMAT_RGBA8)
	for py in 168:
		for px in 182:
			var s := (py + T) / 2.0
			var d := (px + L + 0.5) / 4.0
			var y := 50.0
			while y >= 0.0:
				if _binnen(s + d + y, y, s - d + y, na): break
				y -= 0.5
			if y < 0.0: continue
			var x := s + d + y
			var z := s - d + y
			# het licht uit de vorm: rechts en boven is licht, links is blauw
			var st := _straal(y)
			var helling := (_straal(y - 1.5) - _straal(y + 1.5)) / 3.0 * 20.0
			var n := Vector3(x / RX, clampf(helling, 0.0, 6.0), z / RZ).normalized()
			if na and y < 9.4: n = Vector3(0, 1, 0) if y > 8.4 else (Vector3(1, 0, 0) if x > 19.4 else Vector3(0, 0, 1))
			var l := n.x * 0.55 + n.y * 0.62 - n.z * 0.62
			if st < 0.05: l = 0.6
			img.set_pixel(px, py, _ovenkleur(x, y, z, l, na, ogen, int(p.get("beeld", 0))))
	var uit: Image = img.duplicate()                               # een zacht randje om het geheel
	for py in 168:
		for px in 182:
			if img.get_pixel(px, py).a > 0.5: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var m := Vector2i(px, py) + q
				if m.x >= 0 and m.y >= 0 and m.x < 182 and m.y < 168 and img.get_pixelv(m).a > 0.5:
					uit.set_pixel(px, py, S[5] if not na else STEENROOD[4])
					break
	var lagen: Array = [[snij(Art.Plaat.new(uit, L, T)), 0, 0]]
	# de neus: de sluitsteen van de boog, met zijn pegel
	var v: Array = []
	var nx := _voor(29)
	Vorm.ell(v, nx, 29.4, 0, 2.2, 2.0, 2.6, Palet.PLEISTER[1])
	if na and g > 0: Vorm.bx(v, nx + 2, 25, 0, 1, 2, 1, W[3])                          # er hangt nog een druppel
	if g == 2:
		for i in 7: Vorm.bx(v, nx - 5 + i, 17 + i / 2, -2, 1, 2, 4, Palet.ROZE[2])
		Vorm.bx(v, nx + 2, 19, -2, 1, 5, 4, Palet.ROZE[2])
		Vorm.bx(v, nx + 3, 19, 0, 1, 5, 1, Palet.ROZE[3])
	lagen.append([Art.bak(v), 0, 0])
	if g > 0 and not na:
		lagen.append([_neuspegel(), 0, 0])
	if not na:                                                     # een wal van sneeuw om de voet
		var f := func(x: float, z: float) -> float:
			var q := Vector2(x / RX, z / RZ)
			var r := q.length()
			if r < 0.96 or r > 1.46: return 0.0
			var t := (r - 0.96) / 0.50
			return (4.5 + 4.0 * Ruis.vlek(x, z, 11.0, 6)) * pow(1.0 - t, 1.2) * smoothstep(0.35, 1.15, absf(q.angle()))
		lagen.append([berg(f, -30, -33, 33, 34, 9.0, true), 0, 0])
		lagen.push_front([berg(f, -30, -33, 33, 34, 9.0), 0, 0])
	if p.get("zucht", false):
		for q in [[52, -8, 8, 7], [66, -18, 11, 9], [80, -32, 9, 7], [88, -45, 5, 4]]:
			var w := Image.create_empty(26, 22, false, Image.FORMAT_RGBA8)
			_bol(w, 13, 11, q[2], q[3], [S[0], S[1], S[2]])
			lagen.append([Art.Plaat.new(w, -13, -11), q[0], q[1]])
	return samen(lagen)

## Het bed in zijn mond: een matras van sneeuw, een kussen, een streepjesdeken die over de rand hangt, en een kaartje aan de boog. bult: er ligt iemand onder.
static func ovenbed(p: Dictionary, na: bool):
	if na: return null
	var v: Array = []
	for z in range(-7, 8):
		var h := 2 + int(Ruis.punt(z, 2, 4) > 0.5)
		Vorm.bx(v, 13, 12, z, 9, h, 1, S[1])
		Vorm.bx(v, 13, 12 + h - 1, z, 9, 1, 1, S[0])
	Vorm.ell(v, 16, 16.0, 4.0, 3.0, 1.9, 2.8, WIT[0], {"e": 2.4})
	Vorm.verf(v, 13, 19, 16, 16, 2, 6, Palet.BLAUW[0])
	for z in range(-7, 2):
		var bol := 2 if p.get("bult", false) and z in [-5, -4, -3, -2] else 0
		for x in range(13, 22): Vorm.bx(v, x, 14, z, 1, 2 + bol, 1, Palet.BLAUW[2] if posmod(z, 3) else WIT[0])
		Vorm.bx(v, 22, 9, z, 1, 7 + bol, 1, Palet.BLAUW[3] if posmod(z, 3) else WIT[2])
	for z in range(-7, 2, 2): Vorm.bx(v, 22, 8, z, 1, 1, 1, WIT[0])
	var bed := samen([[Art.bak(v), 0, 0], [_kaartje(), 74, -27]])
	var g := _neuspegel()                                           # de pegel hangt voor het bed: daar blijft een gaatje open
	for y in g.img.get_height(): for x in g.img.get_width():
		if g.img.get_pixel(x, y).a > 0.5: stip(bed.img, x + g.dx - bed.dx, y + g.dy - bed.dy, Color(0, 0, 0, 0))
	return bed

static func _kaartje() -> Art.Plaat:
	const B := 13
	const H := 11
	var img := Image.create_empty(B + 2, H + B / 2 + 5, false, Image.FORMAT_RGBA8)
	for x in range(0, B + 2):
		var o := (B + 1 - x) / 2 + 2
		for y in range(0, H + 2):
			var rand := x == 0 or x == B + 1 or y == 0 or y == H + 1
			var k: Color = HOUT[5] if rand else (WIT[2] if y == H else WIT[0])
			if not rand and y in [4, 7] and x > 2 and x < (B - 1 if y == 4 else B - 4): k = Palet.LILA[4]
			stip(img, x, y + o, k)
	for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: stip(img, 7 + q[0], 5 + q[1], Palet.BLAUW[3 + q[1]])
	return Art.Plaat.new(img, -B / 2 - 1, -H - B / 4)

## De pijp van de oven tot door het dak, in de achtergrond.
static func schoorsteen(_p: Dictionary, na: bool) -> Art.Plaat:
	var v: Array = []
	for y in 84:
		var r := 8 - mini(2, y / 6)
		for a in range(-r, r + 1):
			for q in [[r, a], [a, r]]: v.append({"x": q[0], "y": y, "z": q[1], "k": _baksteen(a + (50 if q[0] == r else 0), y, 3)})
	var uit := Art.bak(v)
	if na: return uit
	var s: Array = []                                              # plukken sneeuw op de richels van de pijp
	for i in 7:
		var y := 14 + i * 9
		var a := Ruis.heel(i, 1, 7) % 9 - 4
		for j in range(-3, 4): Vorm.bx(s, 7, y, a + j, 1, 2 if absi(j) < 2 else 1, 1, S[0])
		var c := Ruis.heel(i, 2, 7) % 9 - 4
		for j in range(-3, 3): Vorm.bx(s, c + j, y + 4, 7, 1, 2 if absi(j) < 2 else 1, 1, S[1])
	return samen([[uit, 0, 0], [Art.bak(s, false), 0, 0]])

# ------------------------------------------------------------------ aan de muur

## De peperkoeken klok, nu met een dak van sneeuw en pegels. Kijkt naar +x (linker muur). beeld 0 1 de slinger, 2 luikjes open, 3 de koek komt eruit,
## 4 hij roept, 5 en 6 hij komt met een sjaal om naar buiten en kijkt om zich heen.
static func klok(p: Dictionary, na: bool) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	const B := [Color("#D39A66"), Color("#BC8152"), Color("#9C6845")]
	Vorm.bx(v, -8, 0, 0, 16, 16, 4, B[1])
	Vorm.verf(v, -8, 7, 0, 1, 0, 3, B[2])
	for x in [-8, 7]: Vorm.verf(v, x, x, 0, 15, 3, 3, B[0])
	for y in 11:
		var w := 12 - y
		Vorm.bx(v, -w, 15 + y, 0, w * 2, 1, 4, B[1])
		for x in [-w, w - 1]: Vorm.bx(v, x, 15 + y, 0, 1, 2, 6, B[2])
	for y in 12:                                    # het pak sneeuw op het dak, of een nat dak
		var w := 13 - y
		if na: continue
		for x in [-w, w - 1]: Vorm.bx(v, x, 16 + y, 0, 1, 3, 7, S[0])
		if y < 11: for x in [-w + 1, w - 2]: Vorm.bx(v, x, 18 + y, 0, 1, 1, 7, S[0])
	if not na:
		for q in [[-12, 4], [-10, 6], [9, 3], [11, 6]]: for i in q[1]: Vorm.bx(v, q[0], 15 - i, 6, 1, 1, 1, W[1] if i < 2 else W[3])
	else:
		for x in range(-10, 10): if posmod(x, 4) == 1: Vorm.bx(v, x, 13 - (posmod(x, 8) / 5), 4, 1, 3, 1, WIT[0])
	for x in range(-5, 5):
		for y in range(-5, 5):
			var d := Vector2(x + 0.5, y + 0.5).length()
			if d < 4.9: Vorm.bx(v, x, 7 + y, 4, 1, 1, 1, Palet.BLAUW[2] if d > 3.9 else WIT[0])
	Vorm.verf(v, 0, 0, 7, 10, 4, 4, OOG)
	Vorm.verf(v, -3, 0, 7, 7, 4, 4, OOG)
	for q in [[-7, 13, Palet.ROOD[2]], [6, 13, Palet.GEEL[2]], [-7, 2, Palet.MINT[2]], [6, 2, Palet.LILA[2]]]: Vorm.bx(v, q[0], q[1], 4, 1, 1, 1, q[2])
	if k < 2:
		Vorm.bx(v, -3, 15, 4, 6, 6, 1, B[0])
		Vorm.bx(v, 0, 15, 5, 1, 6, 1, B[2])
	else:
		Vorm.bx(v, -3, 15, 3, 6, 6, 1, ROET)
		Vorm.bx(v, -4, 15, 4, 1, 6, 3, B[0])
		Vorm.bx(v, 3, 15, 4, 1, 6, 3, B[0])
	if k > 2:
		var z0: int = 10 if k == 3 else 13
		for z in range(4, z0): Vorm.bx(v, -1 + z % 2, 17 + (z / 2) % 2, z, 1, 1, 1, Palet.STEEN[3])
		for x in range(-5, 5):
			for y in range(-5, 5):
				var d := Vector2(x + 0.5, y + 0.5).length()
				if d > 4.8: continue
				Vorm.bx(v, x, 18 + y, z0, 1, 1, 2, KORST[0] if d < 4.0 else KORST[2])
		for q in [[-3, 20], [2, 21], [3, 18], [0, 21]]: Vorm.bx(v, q[0], q[1], z0 + 2, 1, 1, 1, KORST[4])
		var blik: int = {5: -1, 6: 1}.get(k, 0)
		for x in [-2, 1]: Vorm.bx(v, x + blik, 18, z0 + 2, 1, 2, 1, OOG)
		if k == 4: Vorm.bx(v, -1, 15, z0 + 2, 2, 2, 1, Color("#A85F4E"))
		else: Vorm.bx(v, -1 + blik, 16, z0 + 2, 2, 1, 1, OOG)
		if k > 4:                                       # de sjaal: om de onderkant, met een lange punt
			for x in range(-5, 5): Vorm.bx(v, x, 13, z0 - 1, 1, 2, 5, Palet.BLAUW[3] if posmod(x, 3) else Palet.GEEL[1])
			for y in 7: Vorm.bx(v, 3 if k == 5 else -4, 12 - y, z0 + 3, 2, 1, 1, Palet.BLAUW[3] if y % 3 else Palet.GEEL[1])
	var s := -1 if k == 0 else (1 if k == 1 else 0)
	for i in 6: Vorm.bx(v, roundi(s * i / 3.0), -1 - i, 1, 1, 1, 1, Palet.GEEL[3])
	const KR := [".bb.bb.", "b..b..b", "b.b.b.b", ".b...b.", "..bbb.."]
	for r in KR.size():
		for c in 7:
			if KR[r][c] == "b": Vorm.bx(v, s * 2 - 3 + c, -7 - r, 1, 1, 1, 2, KORST[2])
	return Art.kwartslag(v)

static func _op_muur(b: int, h: int, f: Callable) -> Art.Plaat:   ## plat op de rechter muur: a naar rechts, y omhoog, in px
	var img := Image.create_empty(b, h + b / 2 + 1, false, Image.FORMAT_RGBA8)
	for a in b:
		for y in h:
			var k = f.call(a, y)
			if k != null: img.set_pixel(a, h - 1 - y + a / 2, k)
	return Art.Plaat.new(img, 0, -h)

const RB := 46
const RH := 58
## Rijp op het raam. beeld 0 rust; 1 2 3 het raam kijkt (rechts, links, half dicht); 4 .. 7 er groeit een bloem van ijs, 7 met een gezichtje.
static func raam(p: Dictionary, na: bool) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	return _op_muur(RB, RH, func(a: int, y: int):
		if a < 5 or y < 4: return null
		var ra := a % 23
		var spijl: bool = (a in [24, 25]) or (y in [30, 31])
		# ogen in de bovenste ruiten
		if k in [1, 2, 3] and y > 34 and y < 52:
			for m: int in [14, 35]:
				var q := Vector2((a - m) / 6.5, (y - 43) / 6.5)
				if q.length() > 1.0: continue
				if q.length() > 0.84: return W[4]
				if k == 3 and y > 43: return S[2] if y > 45 else W[4]
				return OOG if Vector2(a - m - (2.5 if k == 1 else -2.5), y - 42).length() < 2.6 else S[0]
		if k >= 4 and not spijl:
			var c := Vector2(a - 25, y - 33)
			var groei: float = [0.35, 0.7, 1.0, 1.0][k - 4]
			var r := c.length()
			if k == 7 and r < 8.5:
				if absf(absf(c.x) - 3.2) < 1.2 and c.y > 0 and c.y < 3.5: return OOG
				if c.y < -1.5 and c.y > -4 and absf(c.x) < 3.4 - (c.y + 4) * -0.2 and Vector2(c.x, c.y + 0.5).length() > 2.6: return OOG
			if r < 8.0 * groei: return S[0] if r < 7.0 * groei else W[1]
			var h := c.angle() + 0.26
			var blad := absf(sin(h * 3.0))
			if r < 21.0 * groei * (0.52 + 0.48 * blad): return (W[2] if blad > 0.985 else S[1]) if r < 21.0 * groei * (0.52 + 0.48 * blad) - 1.4 else W[3]
		if spijl: return null
		# de rijp zelf: vanuit elke hoek van elke ruit groeien veren
		var ry := y % 31 if y > 31 else y
		var hoek := minf(minf(ra - 4 if a < 24 else a - 26, (23 - a) if a < 24 else 45 - a), minf(y - 4, 29 - y) if y < 30 else minf(y - 32, 57 - y))
		var n := Ruis.vlek(a * 1.3 + ry, ry * 1.3 - a, 5.0, 11)
		if na:
			if posmod(a * 7 + 3, 11) == 0 and Ruis.vlek(a, y * 0.2, 4.0, 3) > 0.52: return W[0]
			if Ruis.heel(a, y, 4) % 37 == 0: return S[0]
			return null
		var veer := hoek + (n - 0.5) * 9.0
		if veer < 2.0: return S[0] if n > 0.42 else S[2]
		if veer < 4.5 and (a + y) % 2 == 0: return S[1]
		return null)

static func vensterbank(p: Dictionary, na: bool) -> Array:
	var v: Array = []
	var b: int = p.get("b", 28)
	Vorm.bx(v, 0, 0, 0, b, 2, 4, HOUT[1] if na else WIT[1])
	if not na:
		for x in b:
			var h := 2 + roundi(Ruis.vlek(x, 0, 6.0, 5) * 4.0 * minf(1.0, minf(x + 1, b - x) / 4.0))
			Vorm.bx(v, x, 2, 0, 1, h, 4, S[0])
			if posmod(x * 5, 7) == 0: for i in 2 + x % 4: Vorm.bx(v, x, -i, 4, 1, 1, 1, W[1] if i < 2 else W[3])
	return v

## Een kap van blauw emaille aan een lang snoer. aan: er brandt licht in.
static func lamp(p: Dictionary, na: bool) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 8, 0, 1, 60, 1, Palet.STEEN[4])
	for y in 8: Vorm.cil(v, 0, y, 0, 10.0 - y * 1.1, 1, Palet.BLAUW[3 if y == 0 else 2])
	for q in [[-2, 4.0], [-7, 3.6], [-3, 4.6], [-4, 4.8], [-5, 4.8], [-6, 4.4]]: Vorm.cil(v, 0, q[0], 0, q[1], 1, Palet.LICHT if p.get("aan", false) else WIT[1])      # het peertje komt onder de kap uit
	if na: return v
	for y in 5: Vorm.cil(v, 0, 4 + y, 0, 7.2 - y * 1.4, 1, S[0])
	for i in 14:
		var h := TAU * i / 14.0
		for j in 2 + Ruis.heel(i, 2, 8) % 7: Vorm.bx(v, roundi(cos(h) * 10.0), -j, roundi(sin(h) * 10.0), 1, 1, 1, W[1] if j < 2 else W[3])
	return v

# ------------------------------------------------------------------ meubels

static func _brood(v: Array, x: float, y: float, z: float, rx: float, ry: float, rz: float) -> void:
	var n := v.size()
	Vorm.ell(v, x, y + ry * 0.4, z, rx, ry, rz, KORST[2], {"e": 2.4, "ymin": roundi(y)})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if q["y"] <= y + 0.5: q["k"] = KORST[3]
		elif q["y"] >= y + ry * 0.75: q["k"] = KORST[1] if posmod(roundi(q["z"] - z), 4) else DEEG[1]

## Het broodrek tegen de linker muur, tot de derde plank in de sneeuw. Zonder sneeuw is het een droogrek: er hangen doeken over de planken.
static func broodrek(_p: Dictionary, na: bool) -> Array:
	var v: Array = []
	var zak := 0 if na else 14
	var u: Array = []
	Vorm.bx(u, 0, 0, -11, 1, 44, 22, HOUT[4])
	for z in range(-11, 11, 4): Vorm.verf(u, 0, 0, 0, 43, z, z, HOUT[5])
	for y in [1, 15, 29]:
		Vorm.bx(u, 1, y, -11, 12, 2, 22, HOUT[2])
		Vorm.verf(u, 12, 12, y, y, -11, 10, HOUT[3])
	Vorm.bx(u, 0, 44, -12, 14, 2, 24, HOUT[2])
	for q in [[11, -11], [11, 9], [1, 9]]: Vorm.bx(u, q[0], 0, q[1], 2, 44, 2, HOUT[3])
	_brood(u, 6, 31, 3.5, 4.0, 5.0, 5.0)
	if na:
		for q in [[17, -6, Palet.ROOD], [17, 2, Palet.BLAUW], [31, -7, Palet.GEEL]]:
			for z in 7: Vorm.bx(u, 13, q[0] - 10 - int(z % 5 == 2), q[1] + z, 1, 10, 1, q[2][1] if z % 3 else WIT[0])
			Vorm.bx(u, 8, q[0], q[1], 6, 1, 7, q[2][1])
	else:
		_brood(u, 6, 17, -4.0, 4.0, 4.4, 4.6)
		for y in [31, 17]:
			for z in range(-9, 9):
				var h := roundi(Ruis.vlek(z, y, 4.0, 6) * 4.0)
				if h > 0: Vorm.bx(u, 1, y, z, 11, h, 1, S[0])
		for z in range(-12, 12):
			Vorm.bx(u, 0, 46, z, 14, 3 + roundi(Ruis.vlek(z, 2, 6.0, 9) * 4.0 * minf(1.0, minf(z + 13, 12 - z) / 5.0)), 1, S[0])
			if posmod(z * 5, 8) < 2: for i in 3 + Ruis.heel(z, 1, 3) % 5: Vorm.bx(u, 14, 45 - i, z, 1, 1, 1, W[1] if i < 2 else W[3])
	for q in u:
		if q["y"] >= zak:
			q["y"] -= zak
			v.append(q)
	return v

## De dikste hoop sneeuw. borden: de schone borden van Krul staan er tot hun rand in. Zonder sneeuw: een plas, en de borden op een doek.
static func sneeuwhoop(p: Dictionary, na: bool):
	var borden: bool = p.get("borden", false)
	var v: Array = []
	if borden:
		for i in 7:
			var x := -9 + i * 3
			for a in range(-5, 6):
				for b in range(-5, 6):
					var d := Vector2(a, b).length()
					if d > 5.4: continue
					var y := (11 if not na else 6) + b - absi(i - 3) * (1 if not na else 0) + (1 if i % 2 else 0)
					if y < 0: continue
					v.append({"x": x, "y": y, "z": a + 2 - (i % 2), "k": [Palet.BLAUW, Palet.ROZE, Palet.MINT, Palet.GEEL][i % 4][2] if d > 4.2 else WIT[0]})
	if na:
		var r: Array = []
		if borden:
			for x in range(-13, 13): for z in range(-7, 11): r.append({"x": x, "y": 0, "z": z, "k": Palet.BLAUW[1] if posmod(x, 6) > 1 else WIT[0]})
			return Art.bak(r + v)
		return _plas(15, 11, 6)
	var hoop := func(x: float, z: float) -> float:
		var h := maxf(_h(x, z, 0, 0, 16, 15, 15.0, 6), _h(x, z, 9, 10, 10, 8, 7.0, 3))
		return maxf(h, _h(x, z, 3, -13, 8, 6, 5.0, 8))
	var uit := berg(hoop, -18, -21, 20, 20, 17.0)
	if not borden: return uit
	# de borden: wat onder de sneeuw zit valt weg
	return samen([[uit, 0, 0], [Art.bak(v.filter(func(q): return q["y"] >= hoop.call(q["x"], q["z"]) - 0.5)), 0, 0]])

## Een plas op de vloer, plat: de lucht van het raam glimt erin.
static func _plas(rx: float, rz: float, zaad: int, vorm = null) -> Art.Plaat:
	var bx := int((rx + rz) * 2) + 4
	var by := int(rx + rz) + 4
	var img := Image.create_empty(bx * 2, by * 2, false, Image.FORMAT_RGBA8)
	for py in by * 2:
		for px in bx * 2:
			var dx := px - bx
			var dy := py - by
			var x := (dy + dx / 2.0) / 2.0
			var z := (dy - dx / 2.0) / 2.0
			var d: float = vorm.call(x, z) if vorm != null else Vector2(x / rx, z / rz).length() - 1.0 + (Ruis.vlek(x, z, 6.0, zaad) - 0.5) * 0.5
			if d > 0.0: continue
			var g := posmod(dx + dy * 2 + 400 + int(Ruis.vlek(dx, dy, 30.0, zaad) * 20.0), 47)
			var k: Color = W[3] if d > -0.09 else (W[0] if g < 6 or g in [8, 9] else (W[1] if g < 26 else W[2]))
			img.set_pixel(px, py, k)
	return snij(Art.Plaat.new(img, -bx, -by))

static func omlijn(p: Art.Plaat, k: Color) -> Art.Plaat:
	var uit: Image = p.img.duplicate()
	var w := uit.get_width()
	var h := uit.get_height()
	for y in h:
		for x in w:
			if p.img.get_pixel(x, y).a > 0.5: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var m := Vector2i(x, y) + q
				if m.x >= 0 and m.y >= 0 and m.x < w and m.y < h and p.img.get_pixelv(m).a > 0.5:
					uit.set_pixel(x, y, k)
					break
	return Art.Plaat.new(uit, p.dx, p.dy)

static func snij(p: Art.Plaat) -> Art.Plaat:
	var r := p.img.get_used_rect()
	return Art.Plaat.new(p.img.get_region(r), p.dx + r.position.x, p.dy + r.position.y)

## Hoe ver buiten de engel ligt dit punt van de vloer: een kop met twee lange oren, een lijf, armen die gezwaaid hebben, twee benen.
static func _engel(x: float, z: float) -> float:
	var s := (x - z) * 0.80
	var f := -(x + z) * 0.86
	var d := Vector2(s / 6.4, (f - 5.0) / 5.4).length() - 1.0
	d = minf(d, Vector2(s / 5.8, (f + 7.5) / 8.2).length() - 1.0)
	for k: float in [-1.0, 1.0]:
		var o := Geometry2D.get_closest_point_to_segment(Vector2(s, f), Vector2(k * 3.4, 9.0), Vector2(k * 4.4, 18.5)).distance_to(Vector2(s, f))
		d = minf(d, o / 2.1 - 1.0)
		var a := Vector2(s - k * 3.0, f + 3.5)
		var h := rad_to_deg(Vector2(a.x * k, a.y).angle())
		if a.x * k > 0.0: d = minf(d, maxf(a.length() / 13.0 - 1.0, (absf(h + 12.0) - 30.0) / 40.0))
		var b := Geometry2D.get_closest_point_to_segment(Vector2(s, f), Vector2(k * 3.2, -13.0), Vector2(k * 3.9, -17.0)).distance_to(Vector2(s, f))
		d = minf(d, b / 2.7 - 1.0)
	return d

## Het open veld, plat op de grond. engel: er staat een afdruk in van een dier met twee oren.
static func veld(p: Dictionary, na: bool) -> Art.Plaat:
	if na: return _plas(20, 20, 4, _engel) if p.get("engel", false) else _plas(17, 13, 9)
	var img := Image.create_empty(116, 64, false, Image.FORMAT_RGBA8)
	for py in 64:
		for px in 116:
			var dx := px - 58
			var dy := py - 32
			var x := (dy + dx / 2.0) / 2.0
			var z := (dy - dx / 2.0) / 2.0
			if not p.get("engel", false):
				var r := Vector2(x, z).length()
				if r < 21.0 and Ruis.heel(px, py, 12) % 230 == 0: for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: stip(img, px + q[0], py + q[1], W[2] if q[0] or q[1] else S[0])
				continue
			var d := _engel(x, z)
			if d > 0.14: continue
			var schuin := _engel(x + 0.8, z - 0.8) - d                     # naar rechtsboven: daar valt de schaduw van de rand in de kuil
			if d > 0.0: img.set_pixel(px, py, S[0])
			elif d > -0.24 and schuin > 0.05: img.set_pixel(px, py, S[5])
			elif d > -0.10: img.set_pixel(px, py, S[3])
			else: img.set_pixel(px, py, S[4] if Ruis.vlek(x, z, 5.0, 2) > 0.5 else S[3])
	return snij(Art.Plaat.new(img, -58, -32))

## Twee stokbroden als een sleetje, langs x. beeld 0 rust, 1 schudt, 2 .. 4 de voorste glijdt er vandoor.
static func stokbrood(p: Dictionary, na: bool) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var ver: int = [0, 0, 5, 14, 25][k]
	for i in 2:
		var z0 := -5 if i == 0 else 4
		var x0 := ver if i == 1 else 0
		var y0 := 1 + (1 if k == 1 and i == 1 else 0) + (1 if k in [3] and i == 1 else 0)
		for x in range(-15, 16):
			var t := x / 15.0
			var r := 3.9 * pow(maxf(0.0, 1.0 - pow(absf(t), 3.4)), 0.5)
			var op := 0.0 if x < 6 else pow((x - 6) / 9.0, 2.0) * 6.0       # de punt krult op, zoals van een slee
			for a in range(-4, 5):
				for b in range(-4, 5):
					var d := Vector2(a, b).length()
					if d > r + 0.1: continue
					var kl: Color = KORST[1] if b > 1 else (KORST[2] if b > -2 else KORST[3])
					if b >= 1 and posmod(x + a, 7) < 2 and absi(a) < 3: kl = DEEG[1]
					v.append({"x": x + x0, "y": y0 + 3 + b + roundi(op), "z": z0 + a, "k": kl})
		for e: int in [-1, 2]: Vorm.bx(v, 11 + x0 + 3, y0 + 7, z0 + e - 1, 1, 2, 1, OOG)
	if ver == 0:
		for x: int in [-9, 1]:                                             # touwtjes eromheen
			for z in range(-9, 9): Vorm.bx(v, x, 8 + (1 if k == 1 and z > 0 else 0), z, 1, 1, 1, Palet.BLAUW[3])
			for y in range(1, 8): Vorm.bx(v, x, y, 9, 1, 1, 1, Palet.BLAUW[3])
	var vorige := Vector3(15, 6, -5)                                     # het trektouw, in een lus voor de slee
	for i in range(1, 15):
		var t := i / 14.0
		var nu := Vector3(15 + sin(t * PI) * 12.0, 6.0 * absf(t * 2.0 - 1.0), lerpf(-5, 4, t))
		Vorm.tak(v, vorige, nu, 0.05, Palet.BLAUW[3])
		vorige = nu
	return v

## Het prijsbord van de bakker, rechtop in de sneeuw, kijkt naar +x.
static func prijsbord(_p: Dictionary, na: bool) -> Art.Plaat:
	var v: Array = []
	const VLAK := Color("#5F7F7C")
	const VLAK_D := Color("#557370")
	for z in [-9, 8]: Vorm.bx(v, 0, 0, z, 2, 8, 2, HOUT[4])
	for z in range(-12, 13):
		for y in 20:
			var rand := z < -10 or z > 10 or y < 2 or y > 17
			v.append({"x": 1 if rand else 0, "y": y + 5, "z": z, "k": HOUT[2 if y > 17 else 3] if rand else (VLAK if Ruis.punt(z >> 1, y >> 1, 4) > 0.3 else VLAK_D)})
	for z in range(-10, 11):
		for y in range(2, 18):
			var r := Vector2(z - 5, y - 10).length()
			var k := r < 4.6 and r > 3.4 or r < 3.0 and [z, y] in [[4, 11], [6, 9], [6, 12], [4, 8]] or z < -1 and (z > -10 and y == 14 or z > -8 and y == 10 or z > -9 and y == 6)
			if na and y < 9 and posmod(z, 5) == 2: k = true                 # het krijt loopt uit
			if k: v.append({"x": 0, "y": y + 5, "z": z, "k": WIT[0]})
	var uit: Array = [[Art.bak(v), 0, 0]]
	if not na:
		var s: Array = []
		for z in range(-12, 13): Vorm.bx(s, 0, 25, z, 3, 1 + roundi(Ruis.vlek(z, 1, 5.0, 4) * 4.0 * minf(1.0, minf(z + 13, 13 - z) / 4.0)), 1, S[0])
		uit.append([Art.bak(s, false), 0, 0])
		uit.append([berg(func(x: float, z: float) -> float: return maxf(_h(x, z, 2, -8, 7, 7, 6.0, 3), _h(x, z, 3, 7, 8, 10, 7.5, 5)), -7, -17, 13, 19, 9.0), 0, 0])
	return samen(uit)

## De toonbank als een steiger: dikke planken op palen, die uit de sneeuw steken. Erop een schaal sneeuwballen met prijskaartjes.
## beeld 0 rust, 1 de bovenste bol wipt, 2 een andere bol wipt, 3 die ene bol draait om: hij is van brood, 4 en hij kijkt.
static func toonbank(p: Dictionary, na: bool) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x: int in [-14, -1, 12]:
		for z: int in [-8, 6]: Vorm.cil(v, x + 0.5, 0, z + 0.5, 1.6, 16 if x == -14 else 9, HOUT[4])
	for x: int in [-14]:
		for z: int in [-8, 6]:
			Vorm.cil(v, x + 0.5, 16, z + 0.5, 1.8, 1, HOUT[2])
			if not na: for q in [[2.2, 17], [1.6, 18]]: Vorm.cil(v, x + 0.5, q[1], z + 0.5, q[0], 1, S[0])
	Vorm.bx(v, -14, 6, 5, 27, 2, 1, HOUT[3])
	for i in 7:                                                          # planken, langs z
		var x := -13 + i * 4
		Vorm.bx(v, x, 9, -9 - i % 2, 3, 2, 18 + i % 2 * 2, HOUT[1] if i % 3 else HOUT[2])
		Vorm.bx(v, x + 3, 9, -8, 1, 1, 16, HOUT[5])
	if not na:
		for x in range(-13, 14):
			for z in range(-9, 9):
				var h := roundi((Ruis.vlek(x, z, 6.0, 21) - 0.45) * 7.0)
				if h > 0 and (z < -4 or absi(x) > 11 or z > 7): Vorm.bx(v, x, 11, z, 1, mini(h, 3), 1, S[0])
		for x in range(-13, 14): if posmod(x * 5, 9) < 2: for i in 2 + Ruis.heel(x, 1, 6) % 4: Vorm.bx(v, x, 8 - i, 9, 1, 1, 1, W[1] if i < 2 else W[3])
	for q in [[-11, 6, 0], [1, 6, 1]]:                                       # prijskaartjes op een stokje
		Vorm.bx(v, q[0], 11, q[1], 1, 5, 1, HOUT[4])
		Vorm.bx(v, q[0] - 1, 15, q[1], 4, 3, 1, WIT[0])
		Vorm.bx(v, q[0], 16, q[1], 2, 1, 1, Palet.LILA[4])
	var img := Image.create_empty(46, 52, false, Image.FORMAT_RGBA8)       # (23, 42) = het midden onder de schaal
	var bal := func(x: int, y: int, brood: bool, kijkt := false) -> void:
		_bol(img, x, y, 6.6, 6.2, [Palet.HOUT[5]] if brood else [S[5]])
		_bol(img, x, y, 5.6, 5.2, [KORST[0], KORST[1], KORST[2]] if brood else [S[0], S[1], S[3]])
		if brood: for e in [[-2, -3], [1, -4], [2, 0]]: stip(img, x + e[0], y + e[1], DEEG[0])
		if kijkt: for e: int in [-2, 2]: for m in 2: stip(img, x + e, y - m, OOG)
	if na:
		_bol(img, 23, 30, 14, 5, [W[1], W[2], W[1]])
		bal.call(22, 27, true)
	else:
		bal.call(16, 25, false)
		bal.call(28, 25, false)
		bal.call(22, 17 if k != 1 else 10, false)
		var op: int = [29, 29, 24, 20, 20][k]
		bal.call(12, 31, false)
		bal.call(33, 31, false)
		bal.call(23, op, k > 2, k == 4)
	for y in range(30, 43):                                                 # de schaal ervoor
		for x in 46:
			var dx := x - 22.5
			var on := (y - 31) / 11.0
			if y < 31 + sqrt(maxf(0.0, 1.0 - pow(dx / 17.0, 2.0))) * 4.0 or absf(dx) > 17.0 * sqrt(maxf(0.0, 1.0 - on * on * 0.8)): continue
			var rand := y < 33 + sqrt(maxf(0.0, 1.0 - pow(dx / 17.0, 2.0))) * 4.0
			stip(img, x, y, WIT[0] if rand else (Palet.BLAUW[1] if dx > 6 else (Palet.BLAUW[2] if dx > -8 else Palet.BLAUW[3])))
	return samen([[Art.bak(v), 0, 0], [omlijn(Art.Plaat.new(img, -23, -38), Palet.BLAUW[5]), -12, -26]])

## De taart onder zijn stolp, met een hoedje van rijp. beeld 0 rust, 1 ogen open, 2 wipt, 3 boos-blij, 4 en 5 het hoedje is een muts met een pompon.
static func taart(p: Dictionary, na: bool) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.0, 1, WIT[1])
	var y0: int = [1, 1, 3, 1, 1, 3][k]
	var n := v.size()
	Vorm.cil(v, 0, y0, 0, 5.3, 6, Palet.GEEL[1])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var h := Vector2(q["x"], q["z"]).angle()
		var y: int = q["y"] - y0
		if y == 2: q["k"] = Palet.ROOD[1]
		if y == 5 or (y == 4 and int(roundi((h + PI) * 5.0)) % 3 != 0) or (y == 3 and int(roundi((h + PI) * 5.0)) % 3 == 1): q["k"] = Palet.ROZE[2]
	if na:
		Vorm.bx(v, -1, y0 + 6, -1, 2, 2, 2, Palet.ROOD[2])
		Vorm.bx(v, 0, y0 + 8, 0, 1, 2, 1, Palet.GRAS[5])
	if k < 4 and not na:                                                   # rijp
		for y in 3: Vorm.cil(v, 0, y0 + 6 + y, 0, 4.6 - y * 1.5, 1, S[0])
	elif k >= 4:
		for y in 4: Vorm.cil(v, 0, y0 + 6 + y, 0, 4.8 - y * 0.9, 1, Palet.GEEL[2] if y == 0 else (Palet.BLAUW[2] if y % 2 else Palet.BLAUW[3]))
		Vorm.ell(v, 0, y0 + 11.0, 0, 1.9, 1.7, 1.9, Palet.GEEL[2])
	if k > 0:
		for x: int in [1, 4]:
			var z := 5 if x < 3 else 4
			Vorm.bx(v, x - 1, y0 + 1, z, 2, 3, 1, WIT[0])
			Vorm.bx(v, x - (1 if k == 3 else 0), y0 + 1, z, 1, 2, 1, OOG)
	var a := Art.bak(v)
	const B := 36
	const H := 46
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)       # de stolp: alleen de rand en een glans
	for y in H:
		for x in B:
			var dx := x - 17.5
			var top := 17.0
			var d := absf(dx) / 15.0 if y > top else Vector2(dx / 15.0, (y - top) / 15.0).length()
			if y > 34 + int(sqrt(maxf(0.0, 1.0 - pow(dx / 15.0, 2.0))) * 7.0): continue
			if d <= 1.0 and d > 0.91: img.set_pixel(x, y, W[3] if dx < 6 else W[2])
			elif d < 0.80 and d > 0.68 and dx > 3 and y > 8 and y < 27 and y % 9 != 0: img.set_pixel(x, y, S[0])
			elif not na and d < 0.91 and y < 14 and Ruis.vlek(x, y, 4.0, 5) > 0.55 and (x + y) % 2 == 0: img.set_pixel(x, y, S[0])
	for x in range(15, 21): for y in range(0, 3): if y or x in [16, 17, 18, 19]: img.set_pixel(x, y, W[2] if y < 2 else W[4])
	return samen([[a, 0, 0], [Art.Plaat.new(img, -18, -38), 0, 0]])

## Het vierkante gat van Kluit, met rechte randen, een hoopje sneeuw en een vlaggetje. beeld 0 1 het vlaggetje waait, 2 er vliegt sneeuw uit het gat.
## Zonder sneeuw: een emmer met een dweil, en het vlaggetje erbij in.
static func kuil(p: Dictionary, na: bool) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var vlag := func(x: int, y: int, z: int) -> void:
		Vorm.bx(v, x, y, z, 1, 17, 1, HOUT[4])
		for i in 8:
			var golf := roundi(sin(i * 0.9 + k * 2.2) * 0.8)
			Vorm.bx(v, x + 1 + i, y + 11 + golf, z, 1, 6 - (i / 3), 1, Palet.GEEL[2] if i % 4 != 1 else Palet.GEEL[1])
	if na:
		for y in 11:
			var r := 5.4 + y * 0.18
			for x in range(-8, 9): for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d <= r and (d > r - 1.5 or y == 7): v.append({"x": x, "y": y, "z": z, "k": W[1] if y == 7 and d <= r - 1.5 else (Palet.BLAUW[1] if y == 10 else (Palet.BLAUW[3] if y in [2, 3] else Palet.BLAUW[2]))})
		Vorm.tak(v, Vector3(1, 8, -1), Vector3(11, 30, -9), 0.6, HOUT[2])
		for i in 9: Vorm.tak(v, Vector3(1, 11, -1), Vector3(cos(i) * 4.0, 7, sin(i) * 4.0), 0.5, WIT[i % 2])
		vlag.call(-3, 6, 2)
		return samen([[_plas(13, 11, 14), 4, 2], [Art.bak(v), 0, 0]])
	const R := 8.0
	const D := 9.0
	var img := Image.create_empty(72, 40, false, Image.FORMAT_RGBA8)
	for py in 40:
		for px in 72:
			var x := ((py - 20) + (px - 36) / 2.0) / 2.0
			var z := ((py - 20) - (px - 36) / 2.0) / 2.0
			var rand := maxf(absf(x), absf(z))
			if rand > R + 1.0: continue
			if rand > R:
				img.set_pixel(px, py, S[0])
				continue
			var d := minf(minf(x + R, z + R), D)
			var c: Color
			if d >= D: c = Palet.LILA[2] if rand < 9 else S[5]
			elif x + R < z + R: c = S[3] if int(d) % 4 != 3 else S[4]        # de linker wand kijkt naar het licht
			else: c = S[4] if int(d) % 4 != 3 else S[5]
			img.set_pixel(px, py, c)
	var hoop := berg(func(x: float, z: float) -> float: return maxf(_h(x, z, -14, 5, 6, 8, 7.0, 4), _h(x, z, -13, -5, 5, 5, 4.0, 2)), -21, -11, -7, 14, 8.0)
	vlag.call(-9, 0, -8)
	var lijst := [[Art.Plaat.new(img, -36, -20), 0, 0], [hoop, 0, 0], [Art.bak(v), 0, 0]]
	if k == 2:
		var s: Array = []
		for q in [[-2, 6, 0, 1.6], [-7, 10, 2, 2.0], [-11, 12, 4, 1.4], [-4, 13, 3, 1.0], [1, 9, -2, 1.0]]: Vorm.ell(s, q[0], q[1], q[2], q[3], q[3], q[3], S[0])
		lijst.append([Art.bak(s), 0, 0])
	return samen(lijst)

# ------------------------------------------------------------------ draad, lucht, water

## De rode draad: uit een kier van het raam, met een boog de mond van de oven in, en boven uit de pijp weer weg. (0, 0) = het voetpunt van de oven.
## beeld 0 rust, 1 .. 3 er loopt een golf door.
static func rode_draad(p: Dictionary, _na: bool) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const O := Vector2i(92, 180)
	var img := Image.create_empty(202, 190, false, Image.FORMAT_RGBA8)
	var lijn := func(q: Array, golf: float) -> void:
		var vorige := Vector2(9999, 0)
		for i in 121:
			var t := i / 120.0
			var a: Vector2 = q[0].lerp(q[1], t).lerp(q[1].lerp(q[2], t), t)
			var b: Vector2 = q[1].lerp(q[2], t).lerp(q[2].lerp(q[3], t), t)
			var c := a.lerp(b, t)
			if k > 0: c += Vector2(0.4, 1.0) * sin(t * TAU * 1.5 - k * 2.1) * golf * sin(t * PI)
			if vorige.x < 999:
				for j in 4:
					var m := vorige.lerp(c, j / 4.0).round()
					stip(img, int(m.x) + O.x, int(m.y) + O.y + 1, Palet.ROOD[4])
					if img.get_pixel(clampi(int(m.x) + O.x, 0, 201), clampi(int(m.y) + O.y, 0, 189)) != Palet.ROOD[2]: stip(img, int(m.x) + O.x, int(m.y) + O.y, Palet.ROOD[2])
			vorige = c
	lijn.call([Vector2(64, -108), Vector2(78, -60), Vector2(98, -18), Vector2(40, -29)], 6.0)
	lijn.call([Vector2(-24, -112), Vector2(-52, -104), Vector2(-70, -140), Vector2(-48, -146)], 3.0)
	lijn.call([Vector2(-48, -146), Vector2(-30, -152), Vector2(-60, -166), Vector2(-86, -156)], 2.0)
	return snij_vast(img, O)

static func snij_vast(img: Image, o: Vector2i) -> Art.Plaat: return Art.Plaat.new(img, -o.x, -o.y)

static func _bol(img: Image, cx: float, cy: float, rx: float, ry: float, rij: Array) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			var q := Vector2((x - cx) / rx, (y - cy) / ry)
			if q.length() > 1.0: continue
			stip(img, x, y, rij[0] if rij.size() == 1 or q.y < 0.10 + q.x * 0.3 else (rij[1] if q.y < 0.55 + q.x * 0.2 else rij[2]))

## De sneeuwwolk die onder het dak hangt. b = breed, zaad.
static func wolk(p: Dictionary, na: bool):
	if na: return null
	var b: int = p.get("b", 100)
	var z: int = p.get("zaad", 1)
	var img := Image.create_empty(b, 56, false, Image.FORMAT_RGBA8)
	var n := b / 15
	for laag in 3:                                                   # achter donker, dan de grote bollen, dan de bovenkant
		for i in n:
			var t := (i + 0.5) / n
			var bol := sin(t * PI)
			var r: float = [13.0, 11.0, 12.0][laag] * (0.55 + 0.50 * Ruis.punt(i, laag, z)) * (0.60 + 0.45 * bol)
			var y: float = [27.0, 21.0, 8.0][laag] - 12.0 * (1.0 - bol) + 9.0 * (Ruis.punt(i, 6 + laag, z) - 0.4)
			_bol(img, 16 + (b - 32) * t, y, r * 1.2, r, [[S[1], S[2], S[3]], [S[0], S[0], S[2]], [S[0], S[0], S[1]]][laag])
	return omlijn(Art.Plaat.new(img, -b / 2, 0), S[4])

## Een emmer onder een lek. Alleen als de sneeuw weg is.
static func emmer(p: Dictionary, na: bool):
	if not na: return null
	var v: Array = []
	var kl: Array = Palet[p.get("kleur", "STEEN")]
	for y in 10:
		var r := 4.6 + y * 0.18
		for x in range(-7, 8): for z in range(-7, 8):
			var d := Vector2(x, z).length()
			if d <= r and (d > r - 1.4 or y == 6): v.append({"x": x, "y": y, "z": z, "k": W[1] if y == 6 and d <= r - 1.4 else (kl[1] if y == 9 else kl[2 if y % 4 else 3])})
	return v

## Druppels van het dak in een emmer, en het kringetje. beeld 0 .. 5, alleen als de sneeuw weg is. val = zoveel px valt hij.
static func druppels(p: Dictionary, na: bool):
	if not na: return null
	var k := (int(p.get("beeld", 0)) + int(p.get("schuif", 0))) % 6
	var val: int = p.get("val", 120)
	var img := Image.create_empty(18, val + 10, false, Image.FORMAT_RGBA8)
	stip(img, 8, 0, W[3]); stip(img, 9, 0, W[2])
	if k < 4:
		var y := [1, val / 6, val / 2, val - 14][k] as int
		for q in [[8, 0], [8, 1], [9, 1], [8, 2], [9, 2], [8, 3], [9, 3], [8, 4], [9, 4]]: stip(img, q[0], y + q[1], W[4] if q[0] == 8 else W[1])
	else:
		for i in (4 if k == 4 else 6):
			for d: int in [-1, 1]:
				stip(img, 8 + d * (2 + i / 2 + (k - 4) * 2), val - 4 - i * (2 - (k - 4)), W[2])
				stip(img, 9 + d * (2 + i / 2 + (k - 4) * 2), val - 4 - i * (2 - (k - 4)), W[1])
	return Art.Plaat.new(img, -9, -val)

# ------------------------------------------------------------------ sneeuw langs de kanten

## Opgewaaide sneeuw tegen een muur. langs "x" of "z", lang, hoog, diep, zaad; na = een laag hoopje dat nog ligt te smelten.
static func wal(p: Dictionary, na: bool):
	if na: return null
	var lang: int = p.get("lang", 30)
	var diep: float = p.get("diep", 7.0)
	var hoog: float = p.get("hoog", 7.0)
	var zaad: int = p.get("zaad", 1)
	var x_langs: bool = p.get("langs", "x") == "x"
	var f := func(x: float, z: float) -> float:
		var a := x if x_langs else z
		var b := z if x_langs else x
		if a < 0.0 or a > lang or b < 0.0: return 0.0
		var eind := smoothstep(0.0, 9.0, minf(a, lang - a)) if not p.get("hoek", false) else smoothstep(0.0, 9.0, lang - a)
		var d := diep * (0.60 + 0.7 * Ruis.vlek(a, 9, 14.0, zaad)) * eind
		if b >= d: return 0.0
		return hoog * (0.45 + 0.8 * Ruis.vlek(a, 0, 15.0, zaad)) * eind * pow(1.0 - b / d, 1.5)
	return berg(f, 0, 0, lang if x_langs else ceili(diep * 1.3), ceili(diep * 1.3) if x_langs else lang, hoog * 1.2)

static func bult(p: Dictionary, na: bool):
	if na: return null
	var rx: float = p.get("rx", 8.0)
	var rz: float = p.get("rz", 6.0)
	return berg(func(x: float, z: float) -> float: return _h(x, z, 0, 0, rx, rz, p.get("hoog", 5), p.get("zaad", 1)), -ceili(rx * 1.1), -ceili(rz * 1.1), ceili(rx * 1.1), ceili(rz * 1.1), float(p.get("hoog", 5)) + 1.0)

## Helemaal vooraan. soort "boven": pegels en sneeuw aan de dakrand, of een waslijn met natte doeken; "links" en "rechts": een berg sneeuw in de hoek.
static func vooraan(p: Dictionary, na: bool):
	var soort: String = p.get("soort", "boven")
	if soort == "boven":
		var img := Image.create_empty(270, 64, false, Image.FORMAT_RGBA8)
		if na:
			for x in 270:
				var y := 6 + int(16.0 * (1.0 - pow((x - 135) / 135.0, 2.0)))
				stip(img, x, y, HOUT[5])
				stip(img, x, y + 1, HOUT[3])
			for q: Array in [[4, 24, 34, Palet.ROZE], [33, 20, 27, Palet.MINT]]:        # natte doeken aan de lijn
				for a in int(q[1]):
					var x: int = q[0] + a
					var y := 7 + int(16.0 * (1.0 - pow((x - 135) / 135.0, 2.0)))
					var lang: int = q[2] + int(sin(a * 0.5) * 1.6)
					var rij: Array = q[3]
					for b in lang:
						stip(img, x, y + b, rij[3] if a == 0 or a == q[1] - 1 or b == lang - 1 else (WIT[0] if b in [lang - 6, lang - 5, lang - 9] else (rij[2] if (a + int(sin(b * 0.3) * 1.5)) % 7 < 2 else rij[1])))
					if a in [3, q[1] - 4]: for b in 5: stip(img, x, y - 2 + b, HOUT[2])
			return Art.Plaat.new(img, 0, 0)
		return null
	if na: return null
	var f := func(x: float, z: float) -> float:
		if soort == "links": return maxf(_h(x, z, 0, 0, 26, 18, 12.0, 12), _h(x, z, 20, 6, 14, 10, 6.0, 5))
		return maxf(_h(x, z, 0, 0, 15, 22, 10.0, 7), _h(x, z, 0, 18, 10, 12, 6.0, 9))
	return berg(f, -28, -26, 36, 32, 13.0)
