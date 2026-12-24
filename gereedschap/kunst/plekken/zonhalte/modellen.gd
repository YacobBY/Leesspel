# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de halte van de zon. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Sneeuw := preload("res://plekken/sneeuwtop/modellen.gd")       ## alleen `zacht` en `op_elkaar`

const S: Array = Sneeuw.S
const OOG := Color("#4A3F47")
const HOUT := [Color("#F6D7A2"), Color("#E9BF86"), Color("#D9A66E"), Color("#C28A5A"), Color("#A06C4C"), Color("#7E5444")]
const ZON := [Color("#FFF3B8"), Color("#FFE07E"), Color("#FBC957"), Color("#EDAB45")]
const BLAUW := [Color("#C6DDF4"), Color("#9CC1E8"), Color("#7CA3D4"), Color("#6486B8")]
const WARM := Color("#FFE9A8")
const L := 21                       ## halve lengte van de bank
const ZIT := 10

static func tabel() -> Dictionary:
	var uit := {"brief": brief, "koffer": koffer, "vogel": vogel, "bloemen": bloemen, "rand": rand, "pol": pol,
		"bank": bank, "bank_vorm": bank_v, "paal": paal, "paal_vorm": paal_v}
	uit.merge({"haltebord": bordplaat, "haltebord_vorm": haltebord, "wijzer": wijzerplaat, "wijzer_vorm": wijzer, "wolkje": wolkje, "stofjes": stofjes})
	return uit

# ------------------------------------------------------------------ kladblok: losse pixels met alfa

class Doek:
	var img: Image
	var dx: int
	var dy: int
	func _init(x0: int, y0: int, b: int, h: int) -> void:
		img = Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		dx = x0
		dy = y0
	func zet(x: int, y: int, k: Color, a := 1.0) -> void:
		var q := Vector2i(x - dx, y - dy)
		if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): return
		var oud := img.get_pixelv(q)
		if a >= 1.0 or oud.a <= 0.0: img.set_pixelv(q, Color(k, maxf(a, oud.a)))
		else: img.set_pixelv(q, Color(oud.lerp(k, a), maxf(a, oud.a)))
	func rij(x: int, y: int, r: Array, kl: Dictionary) -> void:
		for j in r.size():
			for i in (r[j] as String).length():
				if r[j][i] != ".": zet(x + i, y + j, kl[r[j][i]])
	func bol(x: float, y: float, r: float, k: Color, a := 1.0) -> void:
		for j in range(floori(y - r), ceili(y + r) + 1):
			for i in range(floori(x - r), ceili(x + r) + 1):
				if Vector2(i - x, j - y).length() <= r: zet(i, j, k, a)
	func plaat() -> Art.Plaat: return Art.Plaat.new(img, dx, dy)

## Een vlak dat naar +x kijkt krijgt in de voxels een van deze kleuren; `fijn` verft het daarna per pixel (twee keer zo scherp als een voxel).
const MERK := [Color("#FF10F0"), Color("#10FFF0")]

## `f` krijgt (z, y) van de pixel en geeft een kleur. `vx` = de voxel x van het vlak; `kant` = de kleur van de andere kanten en van de omlijning.
static func fijn(pl: Art.Plaat, merk: int, vx: float, kant: Color, f: Callable) -> void:
	var zoek := Art._donker(Art.rgb(MERK[merk]), Art.P_RECHTS)
	var licht := Art._licht(zoek, Art.P_RAND)
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a < 0.5: continue
			var r := Art.rgb(c)
			if r != zoek and r != licht:
				var vol := c.b if merk == 0 else c.g                       # een merkkleur is bijna zuiver: opzij, boven of de omlijning
				var laag := c.g if merk == 0 else c.r
				if laag < vol * 0.50 and minf(c.r if merk == 0 else c.b, vol) > vol * 0.8: pl.img.set_pixel(x, y, kant * Color(0.56, 0.56, 0.60) if vol < 0.72 else kant * Color(0.84, 0.82, 0.88))
				continue
			var z := vx - (x + pl.dx) / 2.0
			pl.img.set_pixel(x, y, f.call(z, (vx + z - (y + pl.dy)) / 2.0))

## Een zon: een schijf met spitse stralen. Geeft 2 schijf, 1 straal, 0 niets.
static func zon(q: Vector2, r: float, tot: float, n: int, draai := 0.0) -> int:
	var d := q.length()
	if d < r: return 2
	if d < r * 1.22 or d > tot: return 0
	var t := absf(fposmod(q.angle() * n / TAU + draai, 1.0) - 0.5)
	return 1 if t < 0.27 * (1.0 - 0.62 * (d - r) / (tot - r)) else 0

# ------------------------------------------------------------------ de bank

## De rug van de bank is een opkomende zon: een boog, met een halve zon en stralen erin gesneden.
static func _boog(z: float) -> float: return ZIT + 9.0 + 9.0 * sqrt(maxf(0.0, 1.0 - pow(z / (L + 1.0), 2.0)))

static func bank_v(_p := {}) -> Array:
	var v: Array = []
	# poten
	for z: int in [-L + 1, L - 3]:
		for x: int in [-6, 5]: Vorm.bx(v, x, 0, z, 2, ZIT - 2, 3, HOUT[4])
		Vorm.bx(v, -4, 3, z + 1, 9, 2, 1, HOUT[5])
	# zitting: drie planken, een lat ervoor
	for z in range(-L, L + 1):
		for x in range(-6, 7):
			var c: Color = HOUT[[1, 2, 1][(x + 6) / 5]]
			if posmod(x + 6, 5) == 4: c = HOUT[4]
			elif Ruis.punt(x, z >> 2, 4) > 0.86: c = HOUT[2]
			v.append({"x": x, "y": ZIT - 1, "z": z, "k": c})
		Vorm.bx(v, 6, ZIT - 3, z, 1, 2, 1, HOUT[2 if posmod(z, 7) else 3])
	# de rug
	for z in range(-L, L + 1):
		var top: float = _boog(z)
		for y in range(ZIT, int(top) + 1):
			var c: Color = MERK[0] if y <= top - 2.0 else HOUT[0]
			for x: int in [-7, -8]: v.append({"x": x, "y": y, "z": z, "k": c if x == -7 else HOUT[3]})
	# armleuningen
	for z: int in [-L - 1, L]:
		Vorm.bx(v, -6, ZIT + 6, z, 13, 2, 2, HOUT[0])
		Vorm.bx(v, 4, ZIT, z, 2, 6, 2, HOUT[2])
	# sneeuw: op de boog, de leuningen en de zitting; waar de zon zat is een ronde droge plek
	for z in range(-L, L + 1):
		var top := int(_boog(z)) + 1
		var dik := 1 + int(Ruis.vlek(z + 60.0, 1.0, 6.0, 3) * 2.6)
		if absf(z + 11) > 7: Vorm.bx(v, -8, top, z, 2, dik, 1, S[0])
		for x in range(-6, 7):
			var d := Vector2(x - 0.5, z + 11).length()
			if d < 8.2 + Ruis.vlek(x, z, 4.0, 6) * 1.4: continue
			if x > 4 and Ruis.punt(z >> 1, 3, 5) > 0.4: continue
			v.append({"x": x, "y": ZIT, "z": z, "k": S[0] if Ruis.vlek(x, z, 5.0, 2) > 0.4 else S[1]})
	for x in range(-5, 5): Vorm.bx(v, x, ZIT + 8, L, 1, 1 + int(x % 4 != 0), 2, S[0])
	return v

## 0 stil, 1 en 2 er trekt warme lucht van de zitting, 3 en 4 de halve zon in de rug gloeit.
static func bank(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var pl := Sneeuw.zacht(bank_v())
	var gl: float = [0.0, 0.0, 0.0, 0.45, 0.85][k]
	# de rug: donkere planken met een halve zon van licht hout en gele verf
	fijn(pl, 0, -6.0, HOUT[3], func(z: float, y: float) -> Color:
		var q := Vector2(z, (y - ZIT) * 1.12)
		var wat := zon(q, 7.0, 40.0, 16, 0.5)
		var plank := fposmod(y - ZIT, 4.5) < 0.5
		if wat == 2: return (ZON[1] if q.length() < 5.6 else ZON[2]).lerp(Color("#FFFBE0"), gl)
		if q.length() < 8.6: return HOUT[4]
		if wat == 1: return (ZON[2] if not plank else ZON[3]).lerp(Color("#FFF3B8"), gl)
		return HOUT[4] if plank else HOUT[3])
	var d := Doek.new(-64, -96, 128, 130)
	d.img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx - d.dx, pl.dy - d.dy))
	# de droge plek glanst na
	var m := Art.scherm(0.5, -11, ZIT)
	for y in range(-10, 11):
		for x in range(-20, 21):
			var r := Vector2(x / 2.0, y).length()
			if r < 8.0:
				var q := Vector2i(int(m.x) + x - d.dx, int(m.y) + y - d.dy)
				var c := d.img.get_pixelv(q)
				if c.a > 0.9: d.img.set_pixelv(q, c.lerp(WARM, (0.62 if r < 5.0 else 0.36) + (0.2 if k > 0 else 0.0)))
	if k > 0:
		for i in 3:
			var x0: float = m.x + [-9, 1, 11][i]
			for j: int in 15:
				var a := 0.62 * (1.0 - absf(j - 7.0) / 9.0)
				var x := roundi(x0 + 2.2 * sin(j * 0.62 + i * 1.4 + (PI if k % 2 else 0.0)))
				var y: int = int(m.y) - 7 - j - int([0, 5, 1][i])
				d.zet(x, y, Color("#FFFBE8"), a)
				d.zet(x + 1, y, Color("#FFFBE8"), a * 0.7)
	return d.plaat()

## Het briefje van de zon: een gevouwen blaadje met een zonnetje als zegel. Het geeft zacht licht. 0 .. 3: de gloed ademt.
static func brief(p := {}) -> Art.Plaat:
	var g: float = [0.0, 0.5, 1.0, 0.5][int(p.get("beeld", 0))]
	var d := Doek.new(-32, -44, 65, 62)
	for y in range(-44, 18):
		for x in range(-32, 33):
			var r := Vector2(x, (y + 11) * 1.05).length()
			var a := 0.0
			if r < 15.0 + g * 2: a = 0.62
			elif r < 20.0 + g * 3: a = 0.40
			elif r < 25.0 + g * 4: a = 0.20
			if a > 0.0: d.zet(x, y, Color("#FFF3B4"), a)
	var vast: Array = []
	# het blaadje staat een beetje scheef tegen de rug, met de vouw in het midden
	for x in range(-12, 13):
		var y0 := -21 - roundi(x * 0.42) + (1 if x > 0 else 0)
		for j in 20:
			var c := Color("#FFFFFF") if x > 0 else Color("#FBF4EA")
			if x == 0: c = Color("#CDB9A6")
			elif j in [5, 9, 13] and absi(x) > 2 and absi(x) < 10 and not (x > 2 and j > 5): c = Color("#8A6A78")
			if absi(x) == 12 or j == 0 or j == 19: c = Color("#6E4534")                     # donkerder dan het hout: zo komt het los van de bank
			vast.append([x, y0 + j, c])
	for j in range(-5, 6):
		for i in range(-5, 6):
			var wat := zon(Vector2(i, j), 2.7, 5.2, 8)
			if wat > 0: vast.append([6 + i, -11 + j, ZON[3] if wat == 1 else Color("#F59A3C")])
	var pl: Art.Plaat = d.plaat()
	for q: Array in vast: pl.img.set_pixel(q[0] + 32, q[1] + 44, q[2])                       # dekkend, over de gloed heen: het licht zit eromheen
	return pl

# ------------------------------------------------------------------ het bord, de lantaarn, de wegwijzer

## Een halte zoals voor een bus: een ronde schijf met een zon, en daaronder het bord met de tijden. Kijkt naar +x.
static func haltebord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 0, -1, 2, 40, 2, HOUT[4])
	Vorm.bx(v, -2, 0, -2, 4, 2, 4, HOUT[5])
	for y in range(-11, 12):
		for z in range(-11, 12):
			if Vector2(z, y).length() > 10.8: continue
			Vorm.bx(v, 0, 46 + y, z, 1, 1, 1, HOUT[2])
			Vorm.bx(v, 1, 46 + y, z, 1, 1, 1, MERK[0])
	for y in 16:
		for z in range(-9, 10): Vorm.bx(v, 1, 18 + y, z, 1, 1, 1, MERK[1] if y in range(1, 15) and absi(z) < 9 else HOUT[3])
	for z in range(-9, 10): Vorm.bx(v, 0, 34, z, 3, 1 + int(Ruis.vlek(z + 30.0, 2.0, 5.0, 3) > 0.35), 1, S[0])
	for z in range(-7, 8): Vorm.bx(v, 0, 46 + int(sqrt(117.0 - z * z)), z, 2, 1 + int(absi(z) < 5), 1, S[0])
	Vorm.ell(v, 0, 0, 1, 4, 1.4, 4, S[0], {"ymin": 0})
	return v

static func bordplaat(p := {}) -> Art.Plaat:
	var pl := Sneeuw.zacht(haltebord(p))
	fijn(pl, 0, 2.0, Color("#F3E6DA"), func(z: float, y: float) -> Color:
		var q := Vector2(z - 0.5, y - 46.5)
		if q.length() > 9.2: return Color("#FFFDF2") if q.length() < 10.2 else Color("#E7DCE0")
		var wat := zon(q, 4.0, 8.4, 8)
		return [BLAUW[1], ZON[2], ZON[1]][wat])
	fijn(pl, 1, 2.0, HOUT[3], func(z: float, y: float) -> Color:
		var k := Vector2(z + 4.8, y - 25.0)                             # rechts een klokje
		if k.length() < 3.3:
			if k.length() > 2.6: return HOUT[4]
			return HOUT[5] if absf(k.x) < 0.5 and k.y > -0.4 or absf(k.y + 0.0) < 0.5 and k.x < 0.4 and k.x > -1.9 else Color("#FFFDF2")
		for r: Array in [[30.6, 7.0, -7.4, 0], [26.4, 7.0, -0.2, 1], [22.8, 7.0, 1.0, 1]]:
			if absf(y - r[0]) < (0.8 if r[3] == 0 else 0.55) and z < r[1] and z > r[2] and fposmod(z, 4.4) > 0.7: return ZON[3] if r[3] == 0 else HOUT[4]
		return Palet.PLEISTER[0])
	return pl

## De lantaarn. 0 uit, 1 hij schudt nee, 2 aan.
static func paal_v(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var ijzer := [Color("#8FA79C"), Color("#6F8C84"), Color("#577169")]
	Vorm.cil(v, 0, 0, 0, 3.4, 2, ijzer[1])
	Vorm.cil(v, 0, 2, 0, 2.4, 3, ijzer[0])
	Vorm.bx(v, -1, 5, -1, 2, 33, 2, ijzer[1])
	Vorm.cil(v, 0, 20, 0, 2.0, 1, ijzer[0])
	var s := 1 if k == 1 else 0
	Vorm.cil(v, s, 37, 0, 3.0, 1, ijzer[0])
	for y in 9:
		var r := 3 + y / 4
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) < r and absi(z) < r: continue
				var hoek := absi(x) == r and absi(z) == r
				v.append({"x": x + s, "y": 38 + y, "z": z, "k": ijzer[2] if hoek else (Palet.LICHT if k == 2 else (Color("#FFF6DC") if (x + z + y) % 7 < 3 else Color("#D8E6EE")))})
	for y in 4: Vorm.bx(v, -6 + y + s, 47 + y, -6 + y, 13 - y * 2, 1, 13 - y * 2, ijzer[1] if y < 1 else S[0])
	Vorm.bx(v, -1 + s, 51, -1, 3, 2, 3, S[0])
	Vorm.ell(v, 0, 0, 1, 5, 1.5, 5, S[0], {"ymin": 0})
	return v

static func paal(p := {}) -> Art.Plaat:
	var pl := Sneeuw.zacht(paal_v(p))
	if int(p.get("beeld", 0)) != 2: return pl
	var d := Doek.new(-34, -124, 69, 136)
	for y in range(-124, -48):
		for x in range(-34, 35):
			var r := Vector2(x, y + 86).length()
			if r < 33: d.zet(x, y, Color("#FFD873"), 0.22 if r > 25 else (0.42 if r > 17 else 0.7))
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			var h := y + pl.dy
			if c.a > 0.5 and h > -106 and h < -68 and c.r > 0.7 and c.r - c.b > 0.18: pl.img.set_pixel(x, y, Color("#FFF3B0") if absf(x + pl.dx) < 9.0 and h < -76 else Color("#FFD062"))
	d.img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx - d.dx, pl.dy - d.dy))
	return d.plaat()

## Twee armen: de gele met een zon wijst naar rechts (de dag), de blauwe met een maan terug naar links (de nacht).
static func wijzer(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 0, -1, 3, 38, 3, HOUT[3])
	for a in 2:
		var kant := -1 if a == 0 else 1
		var y0: int = [28, 17][a]
		for j in range(-5, 14):
			for y in 9:
				if j > 8 and absi(y - 4) > 13 - j: continue
				var c: Color = MERK[a]
				Vorm.bx(v, 2, y0 + y, kant * j, 1, 1, 1, c)
			if j <= 8: Vorm.bx(v, 1, y0 + 9, kant * j, 2, 1 + int(Ruis.vlek(j + 20.0, a * 9.0, 5.0, 4) > 0.45), 1, S[0])
	Vorm.bx(v, -2, 38, -2, 5, 2, 5, S[0])
	Vorm.bx(v, -1, 40, -1, 3, 1, 3, S[0])
	Vorm.ell(v, 0, 0, 1, 5, 1.6, 5, S[0], {"ymin": 0})
	return v

static func wijzerplaat(p := {}) -> Art.Plaat:
	var pl := Sneeuw.zacht(wijzer(p))
	for a in 2:
		var kant := -1.0 if a == 0 else 1.0
		var y0: float = [28.0, 17.0][a]
		fijn(pl, a, 3.0, ZON[3] if a == 0 else BLAUW[3], func(z: float, y: float) -> Color:
			var j := (z - 0.5) * kant
			var h := y - y0 - 4.5
			var rand_ := absf(h) > 3.9 or j < -4.8 or (j > 8.0 and absf(h) > 12.6 - j)
			if rand_: return ZON[3] if a == 0 else BLAUW[3]
			var q := Vector2(j - 6.8, h)
			if a == 0:
				var wat := zon(q, 1.9, 3.9, 8)
				if wat > 0: return Color("#FFFBE0") if wat == 2 else Color("#FFFBE0")
			elif q.length() < 3.0 and (q - Vector2(1.3, 0.9)).length() > 2.3: return Color("#FFF8DA")
			elif (q - Vector2(1.6, 1.0)).length() < 0.6: return Color("#FFF8DA")
			if (absf(h - 1.3) < 0.6 and j > -3.4 and j < 2.4) or (absf(h + 1.3) < 0.6 and j > -3.4 and j < 0.8): return HOUT[4] if a == 0 else Color("#4F6E9E")
			return ZON[1] if a == 0 else BLAUW[1])
	return pl

# ------------------------------------------------------------------ de koffer, de vogel, de bloemen, het wolkje, de pol

## De afdruk van de koffer in de sneeuw. 1 en 2 er blijft licht in staan; 3 .. 5 even is hij er weer, van licht: hij gaat open en er zit een dag in.
static func koffer(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new(-34, -58, 69, 76)
	for y in range(-16, 17):
		for x in range(-33, 34):
			var a := (y + x / 2.0) / 2.0
			var b := (y - x / 2.0) / 2.0
			if absf(a) > 4.8 or absf(b) > 8.0: continue
			if absf(a) > 4.2 and absf(b) > 7.4: continue
			var c := Color("#CFC0E2")
			if a < -3.2 or b < -6.6: c = Color("#A99CCB")
			elif a > 4.0 or b > 7.2: c = Color("#FFFDF0")
			elif absf(absf(b) - 4.0) < 0.6: c = Color("#BBADD6")
			if k > 0 and c != Color("#FFFDF0"): c = c.lerp(ZON[1] if absf(a) > 2.6 or absf(b) > 5.6 else Color("#FFF7CC"), 0.5 if k == 1 else 0.92)
			d.zet(x, y, c)
	# de afdruk van het handvat, aan de voorkant
	for q in [[13, 7], [14, 7], [15, 7], [16, 6], [17, 6], [18, 5], [19, 5], [20, 4], [20, 3]]: d.zet(q[0] - 2, q[1] + 1, Color("#C7BBE0") if k == 0 else ZON[1])
	if k in [1, 2]:
		for q in [[-14, -8], [4, -13], [16, -6]]:
			var h: int = 3 if k == 1 else 7
			d.zet(q[0], q[1] - h, Color("#FFFBE0"))
			for e in [[1, 0], [-1, 0], [0, 1], [0, -1]]: d.zet(q[0] + e[0], q[1] - h + e[1], ZON[1], 0.8)
	if k >= 3:
		var v: Array = []
		for x in range(-4, 5):
			for y in 10:
				for z in range(-8, 9):
					if absi(x) < 4 and y > 0 and y < 9 and absi(z) < 8: continue
					if k >= 4 and y > 6: continue
					var c: Color = ZON[1]
					if absi(z) == 4: c = ZON[3]
					elif absi(z) == 8 and y in [0, 9]: c = ZON[3]
					elif y == 6: c = ZON[2]
					v.append({"x": x, "y": y, "z": z, "k": c})
		if k == 3: Vorm.bx(v, 0, 10, -2, 1, 2, 5, ZON[3])
		else:
			for z in range(-8, 9):
				for y in 9: Vorm.bx(v, -5 - y / 5, 7 + y, z, 1, 1, 1, ZON[3] if absi(z) == 4 else ZON[2])
		var pl := Art.bak(v)
		var img := pl.img
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.0: img.set_pixel(x, y, Color(c.lerp(Color("#FFFBE6"), 0.06), 0.94))
		d.img.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(pl.dx - d.dx, pl.dy - d.dy))
		if k >= 4:
			var h: int = 20 if k == 4 else 32
			for r in [[17.0, 0.4], [13.0, 0.6]]: d.bol(2, -h - 4, r[0], Color("#FFF8D2"), r[1])
			for j in range(-13, 14):
				for i in range(-13, 14):
					var wat := zon(Vector2(i, j), 6.4, 12.0, 10)
					if wat > 0: d.zet(2 + i, -h - 4 + j, Color("#FFB84E") if wat == 1 or Vector2(i, j).length() > 5.4 else ZON[1])
			if k == 5:
				for q in [[-17, -27, 4.0], [-12, -29, 5.0], [-7, -27, 3.6], [11, -22, 3.4], [16, -23, 4.4], [20, -21, 3.0]]: d.bol(q[0], q[1], q[2], Color("#FFFFFF"))
	return d.plaat()

## Het vogeltje dat het eerst wakker is. 0 .. 3 kijken, knipperen, kijken; 4 en 5 zingen; 6 en 7 hippen.
static func vogel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"b": Color("#7FA9DA"), "d": Color("#5F86BC"), "y": Color("#FFE07E"), "g": Color("#F3C255"), "w": Color("#FFFDF2"), "o": OOG, "s": Color("#E29A4E"), "r": Color("#54719E"), "p": Color("#F7B7A6")}
	var t: Array
	match k:
		1: t = ["....rrrr.....", "..rrbbbbr....", "..rbbbbbbr...", ".rwwwwwwwr...", ".rwowwwowrs..", ".rwwwwwwwrss.", ".rdyyyyyyr...", "rddyyyyyyr...", "rdddyyyyyr...", ".rddyyyygr...", "rrrdggggr....", "r..rrrrr.....", "....s.s......"]
		_: t = ["....rrrr.....", "..rrbbbbr....", "..rbbbbbbr...", ".rwwwwwwwr...", ".rwwowwwors..", ".rwwowwworss.", ".rdpyyyypr...", "rddyyyyyyr...", "rdddyyyyyr...", ".rddyyyygr...", "rrrdggggr....", "r..rrrrr.....", "....s.s......"]
	if k == 1:
		t[4] = ".rwwwwwwwrs.."
		t[5] = ".rwooworo" + "ss.."
	if k == 3:
		t[4] = ".rwowwwowrs.."
		t[5] = ".rwowwwowrss."
	if k == 4: t[4] = ".rwwowwworss."; t[5] = ".rwwowwwor..."; t[6] = ".rdpyyyyprss."
	if k == 5:
		t[3] = ".rwwowwworss."; t[4] = ".rwwowwwors.."; t[5] = ".rwwwwwwwr..."; t[6] = ".rdpyyyyprss."
	var op := 0
	if k == 6: op = 5
	var d := Doek.new(-9, -26, 20, 28)
	d.rij(-6, -12 - op, t, kl)
	return d.plaat()

const BLOEM := [[-13, -13, 0], [-5, -19, 1], [4, -14, 2], [12, -19, 3], [0, -8, 4], [17, -10, 5], [-18, -7, 6]]

## Zeven gele bloemen met een gezichtje. 0 .. 2 ze wiegen, 3 .. 6 ze draaien alle kanten op en kijken aan het eind samen naar het licht.
static func bloemen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new(-26, -30, 52, 36)
	var groen := [Color("#8DB56A"), Color("#6E9A60"), Color("#A9CB78")]
	for q in BLOEM:
		var wieg: int = [0, 1, -1][(k + q[2]) % 3] if k < 3 else 0
		var kijk := Vector2(0, 0)
		if k >= 3 and k < 6: kijk = Vector2([-1, 1, 0, 1, -1, 0, 1][(q[2] + k) % 7], [0, 0, -1, -1, 1, 1, 0][(q[2] + k * 2) % 7])
		if k == 6: kijk = Vector2(1, -1)
		var vx: int = q[0] / 2
		for j in range(0, -q[1] + 1):
			var t: float = float(j) / -float(q[1])
			d.zet(roundi(lerpf(vx, q[0] + wieg, t * t)), -j, groen[1])
			d.zet(roundi(lerpf(vx, q[0] + wieg, t * t)) + 1, -j, groen[0])
	for q in [[-14, 0, -1], [-6, 0, 1], [3, 0, -1], [9, 0, 1], [15, 0, 1], [-19, 0, -1]]:
		for j in 7: 
			d.zet(q[0] + q[2] * (j / 2), -j, groen[2])
			d.zet(q[0] + q[2] * (j / 2) + 1, -j, groen[0])
	for q in BLOEM:
		var wieg: int = [0, 1, -1][(k + q[2]) % 3] if k < 3 else 0
		var kijk := Vector2.ZERO
		if k >= 3 and k < 6: kijk = Vector2([-1, 1, 0, 1, -1, 0, 1][(q[2] + k) % 7], [0, 0, -1, -1, 1, 1, 0][(q[2] + k * 2) % 7])
		if k == 6: kijk = Vector2(1, -1)
		var m := Vector2(q[0] + wieg, q[1])
		for ring in 2:
			for i in 6:
				var h := i * PI / 3.0 + 0.3
				d.bol(m.x + cos(h) * 3.4, m.y + sin(h) * 3.2, 2.4 - ring * 0.9, ZON[3] if ring == 0 else ZON[1])
		d.bol(m.x + kijk.x, m.y + kijk.y, 2.5, Color("#FFB84E"))
		d.bol(m.x + kijk.x, m.y + kijk.y, 1.5, Color("#FFCB62"))
		d.zet(int(m.x + kijk.x * 2) - 1, int(m.y + kijk.y), OOG)
		d.zet(int(m.x + kijk.x * 2) + 1, int(m.y + kijk.y), OOG)
	return d.plaat()

## Onder de rand. 0 .. 2 een wolk ademt; 3 .. 6 er komt een kleine wolk met een gezicht boven de rand uit.
static func rand(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new(-46, -98, 80, 118)
	if k >= 3:
		var h: int = [-34, -56, -68, -68][k - 3]
		_wolk(d, 0, h, [[-15, 3, 7.0], [-7, -3, 9.0], [4, -5, 11.0], [14, 2, 8.0], [0, 5, 9.0], [9, 6, 7.0], [-9, 6, 6.0]])
		for x: int in [-3, 8]:
			if k == 6:
				for i in 3: d.zet(x - 1 + i, h - 2 + int(i == 1), OOG)
			else:
				for q in [[0, -3], [1, -3], [0, -2], [1, -2], [0, -1], [1, -1]]: d.zet(x + q[0], h + q[1], OOG)
				d.zet(x + 1, h - 3, Color.WHITE)
		for q in [[2, 2], [3, 3], [4, 3], [5, 2]]: d.zet(q[0], h + q[1], OOG)
		for x: int in [-6, 11]:
			for i in 3: d.zet(x + i, h + 1, Color("#F8B9B4"))
	var w: int = [0, 1, 2][k] if k < 3 else 1
	_wolk(d, 0, 4 - w, [[-34, 6, 10.0], [-22, -1, 13.0], [-6, 3, 13.0], [8, -4 - w, 15.0], [24, 2, 13.0], [32, 8, 9.0], [0, 12, 12.0], [-20, 12, 12.0], [18, 12, 12.0]])
	return d.plaat()

static func _wolk(d: Doek, x: int, y: int, bol: Array) -> void:
	for q in bol: d.bol(x + q[0], y + q[1], q[2] + 0.9, Color("#D9BFDC"))
	for q in bol: d.bol(x + q[0], y + q[1], q[2], Color("#F6DDE6"))
	for q in bol: d.bol(x + q[0] + 0.8, y + q[1] - 1.4, q[2] - 1.6, Color("#FFF4EC"))
	for q in bol: d.bol(x + q[0] + 0.2, y + q[1] + 1.6, q[2] - 2.4, Color("#FFEDEA"))

## Vooraan: een hoop sneeuw met droge halmen die het licht vangen.
static func pol(p := {}) -> Art.Plaat:
	var zaad: int = p.get("zaad", 1)
	var d := Doek.new(-46, -56, 92, 60)
	for i in 6:
		var x0 := -12 + i * 5 + Ruis.heel(i, 2, zaad) % 3
		var hoog := 22 + Ruis.heel(i, 3, zaad) % 14
		var bocht := 5.0 + Ruis.heel(i, 4, zaad) % 9
		if i < 2: bocht = -bocht
		for j in hoog:
			var t := float(j) / hoog
			var x := roundi(x0 + bocht * t * t)
			d.zet(x, -10 - j, Color("#C9965F"))
			if t > 0.55:                                         # een zachte pluim
				var br := 1.2 + 1.5 * sin((t - 0.55) / 0.45 * PI)
				d.bol(x, -10 - j, br, Color("#F3CF92") if j % 3 else Color("#E3B374"))
				d.zet(x + 1, -10 - j, Color("#FFEDBE"))
	for q in [[-24, 2, 17.0], [0, -1, 20.0], [22, 3, 16.0]]: d.bol(q[0], q[1] + 4, q[2], Tex_S[4])
	for q in [[-24, 2, 17.0], [0, -1, 20.0], [22, 3, 16.0]]: d.bol(q[0], q[1] + 5, q[2] - 0.6, Tex_S[2])
	for q in [[-22, 2, 15.0], [3, -1, 17.0], [24, 3, 13.0]]: d.bol(q[0], q[1] + 6, q[2] - 1.0, Tex_S[1])
	return d.plaat()

const Tex_S := [Color("#FFFCF0"), Color("#FFF5EA"), Color("#FAEAEA"), Color("#EEE0EE"), Color("#DDD3EC"), Color("#C6C0E2")]

## Een sliertje wolk hoog in de lucht dat heel langzaam dobbert.
static func wolkje(p := {}) -> Art.Plaat:
	var zaad: int = p.get("zaad", 1)
	var d := Doek.new(-34, -16, 69, 20)
	var bol: Array = [[-20, -3, 4.0], [-11, -5, 6.0], [0, -6, 7.5], [10, -4, 6.0], [19, -2, 4.0]] if zaad == 1 else [[-13, -2, 3.0], [-5, -4, 5.0], [4, -4, 4.4], [12, -2, 3.0]]
	for q in bol: d.bol(q[0], q[1], q[2], Color("#FFF1E4"))
	for q in bol: d.bol(q[0] + 0.6, q[1] + 1.4, q[2] - 1.6, Color("#FBDCDD"))
	for y in range(0, 4):
		for x in range(-34, 35): d.img.set_pixel(x + 34, y + 16, Color(0, 0, 0, 0))
	for x in range(int(bol[0][0]) - 4, int(bol[-1][0]) + 5): d.zet(x, 0, Color("#F7D0D6"))
	return d.plaat()

## Stofjes van licht boven de kring.
static func stofjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new(-60, -70, 121, 72)
	for i in 9:
		var f := (k + i * 3) % 8
		var x := -54 + i * 13 + roundi(3.0 * sin(k * PI / 4.0 + i))
		var y := -8 - (i * 17) % 38 - f * 2
		var a: float = [0.0, 0.5, 0.9, 1.0, 1.0, 0.8, 0.4, 0.0][f]
		if a <= 0.0: continue
		d.zet(x, y, Color("#FFFDE4"), a)
		if i % 3 == 0:
			for e in [[1, 0], [-1, 0], [0, 1], [0, -1]]: d.zet(x + e[0], y + e[1], Color("#FFE89A"), a * 0.6)
	return d.plaat()
