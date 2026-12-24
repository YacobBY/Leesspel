# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van onder in de put: het dakje en de katrol in de cirkel licht, de grote emmer, het kopje van Oma Dons, het gaatje met de draad, de inktvis op zijn
## richel, varens met glimwormen, het muntje, en alles wat het water doet: spiegelen, kringen, druppels, een steen hoger staan.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Rond := preload("res://plekken/drakentoren/rond.gd")
const Schacht := preload("res://plekken/putbodem/schacht.gd")
const Bodem := preload("res://plekken/putbodem/texturen.gd")
const Fig := preload("res://kern/figuren5.gd")

const H: Array = Palet.HOUT
const OOG := Color("#4A3F47")
const LIJN := Color("#3B4660")
const IJZER := [Color("#DCE3EA"), Color("#AAB6C6"), Color("#7D8AA0"), Color("#5A667F")]
const TOUW := [Color("#FBEBC6"), Color("#E6C891"), Color("#B78F62"), Color("#7C5F4C")]
const DRAAD := [Color("#F2F0F4"), Color("#B9B6C4"), Color("#6F6E82")]        ## de grijze draad van het hoopje boven
const AARDE := [Color("#D9A77E"), Color("#BE8A68"), Color("#9C6D58"), Color("#7A524C"), Color("#573A42")]
const PAARS := [Color("#D9C3F2"), Color("#BE9FE3"), Color("#A581D0"), Color("#8466B2"), Color("#664E92")]
const KRING := Color("#E9FBF4")
const HOOG := 16                     ## zoveel pixels hoger staat het water na de regen

static func tabel() -> Dictionary:
	return {"leeg": leeg, "dakje": dakje, "hemel_avond": hemel_avond, "touw": touw, "emmer": emmer, "dons": dons, "gaatje": gaatje, "draad": draad, "straaltje": straaltje, "richel": richel,
		"inktvis": inktvis, "kikker": kikker, "varens": varens, "varen_los": varen_los, "muntje": muntje, "spiegel": spiegel, "kring": kring, "druppel": druppel, "nat": nat, "nat_richel": nat_richel,
		"water_hoog": water_hoog, "rand_voor": rand_voor, "stofjes": stofjes}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _nieuw(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Lege pixels erbij: opzij aan allebei de kanten, en boven.
static func _ruim(pl: Art.Plaat, opzij: int, boven: int) -> Art.Plaat:
	var img := _nieuw(pl.img.get_width() + 2 * opzij, pl.img.get_height() + boven)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(opzij, boven))
	return Art.Plaat.new(img, pl.dx - opzij, pl.dy - boven)

static func _rijen(img: Image, x: int, y: int, r: Array, kl: Dictionary) -> void:
	for j in r.size():
		for i in r[j].length():
			if r[j][i] != ".": _stip(img, x + i, y + j, kl[r[j][i]])

static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return leeg()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Een zachte gloed in drie ringen, om en om gestippeld aan de rand.
static func _gloed(img: Image, m: Vector2, rx: float, ry: float, k: Color, sterk := 0.5) -> void:
	for y in range(maxi(0, floori(m.y - ry)), mini(img.get_height(), ceili(m.y + ry) + 1)):
		for x in range(maxi(0, floori(m.x - rx)), mini(img.get_width(), ceili(m.x + rx) + 1)):
			var t := 1.0 - Vector2((x - m.x) / rx, (y - m.y) / ry).length()
			if t <= 0.0: continue
			var a := ceilf(t * 3.0 + (0.3 if (x + y) % 2 else 0.0) - 0.15) / 3.0 * sterk
			if a > img.get_pixel(x, y).a: img.set_pixel(x, y, Color(k, a))

## Een koord langs een kromme: r pixels dik, kl = [licht, midden, donker].
static func _koord(img: Image, c: Curve2D, r: float, kl: Array, twijn := 0) -> void:
	var lang := c.get_baked_length()
	for i in int(lang * 3.0):
		var f := i / 3.0
		var m := c.sample_baked(f)
		var ri := (c.sample_baked(minf(lang, f + 1.0)) - m).orthogonal().normalized()
		if ri.x < 0.0: ri = -ri
		for e in range(-ceili(r) * 2, ceili(r) * 2 + 1):
			var u := e / 2.0
			if absf(u) > r: continue
			var k: Color = kl[0] if u > r * 0.25 else (kl[1] if u > -r * 0.5 else kl[2])
			if twijn > 0 and int(f + u * 1.2 + 90) % twijn == 0: k = kl[2]
			_stip(img, roundi(m.x + ri.x * u), roundi(m.y + ri.y * u), k)

# ------------------------------------------------------------------ boven: de cirkel licht

## De onderkant van het dakje, een balk en de katrol. Achter alles, in de cirkel. Het voetpunt is pixel (0, 0).
static func dakje(p := {}) -> Art.Plaat:
	var img := _nieuw(270, 120)
	var donker: float = 0.45 if p.get("avond", false) else 0.0
	var m := Vector2(135, 28)
	for y in 72:
		for x in range(60, 210):
			if not Schacht.open(x, y): continue
			var q := Vector2((x - m.x) / 31.0, (y - m.y) / 19.0)
			var r := q.length()
			if r > 1.0: continue
			var a := fposmod(q.angle() / TAU * 12.0, 1.0)
			var k: Color = H[2] if int(fposmod(q.angle() / TAU * 12.0, 2.0)) else H[3]
			if a < 0.10 / maxf(r, 0.2): k = H[5]
			elif fposmod(r * 5.0, 1.0) < 0.16: k = H[4]
			if r > 0.93: k = Palet.DAKPAN[3]
			elif r > 0.86: k = Palet.DAKPAN[2]
			if r < 0.16: k = H[4]
			_stip(img, x, y, k.lerp(Color("#3F4B86"), donker))
	# de balk dwars door de cirkel, met de katrol
	for x in range(60, 210):
		for y in range(50, 57):
			if not Schacht.open(x, y): continue
			_stip(img, x, y, (H[1] if y == 50 else (H[5] if y == 56 else (H[3] if y > 53 else H[2]))).lerp(Color("#3F4B86"), donker))
	for y in range(48, 72):
		for x in range(124, 147):
			var r := Vector2(x + 0.5 - 135.5, y + 0.5 - 60.0).length()
			if r > 9.4: continue
			var k: Color = LIJN if r > 8.4 else (IJZER[1] if r > 6.2 else (LIJN if r > 5.4 else (H[1] if (x + y) % 5 else H[2])))
			if r > 6.2 and r <= 8.4 and x - 135 > y - 60: k = IJZER[0]
			if r < 2.4: k = LIJN if r > 1.3 else Palet.GEEL[2]
			_stip(img, x, y, k.lerp(Color("#3F4B86"), donker * 0.8))
	return _snij(img, 0, 0)

## 's Avonds is de cirkel blauw, met een ster. Het dakje zit er al op.
static func hemel_avond(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(270, 270)
	for y in 270:
		for x in 270:
			if y > Schacht.voet(x): continue
			if Schacht.open(x, y): img.set_pixel(x, y, Schacht.hemel(x, y, Schacht.NACHT))
			else: img.set_pixel(x, y, Color(Color("#2F4588"), [0.46, 0.38, 0.30, 0.22][clampi(int((y - 88.0) / 34.0 + (0.5 if (x + y) % 2 else 0.0)), 0, 3)]))      # de wand wordt een beetje blauw
	var d := dakje({"avond": true})
	img.blend_rect(d.img, Rect2i(Vector2i.ZERO, d.img.get_size()), Vector2i(d.dx, d.dy))
	var s := Vector2i(164, 71)
	for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [2, 0], [-2, 0], [0, 2], [0, -2], [1, 1], [-1, -1], [1, -1], [-1, 1]]: _stip(img, s.x + q[0], s.y + q[1], Color("#FFFDF0"))
	if k == 1: for q in [[3, 0], [-3, 0], [0, 3], [0, -3], [4, 0], [-4, 0], [0, 4], [0, -4]]: _stip(img, s.x + q[0], s.y + q[1], Color("#FFECA8"))
	return _snij(img, 0, 0)

## Het touw van de katrol naar het hengsel van de emmer. Voetpunt = waar het aan de emmer zit; hoog = zoveel pixels.
static func touw(p := {}) -> Art.Plaat:
	var hoog: int = p.get("hoog", 120)
	var img := _nieuw(5, hoog)
	for y in hoog:
		var dik := 3 if y > hoog * 0.35 else 2                 # verder weg is dunner
		for x in dik: img.set_pixel(1 + x, y, TOUW[2] if (y + x * 2) % 5 == 0 else TOUW[[0, 1, 1][2 - x if dik == 3 else 1 - x]])
		img.set_pixel(0, y, TOUW[3])
		img.set_pixel(1 + dik, y, TOUW[3])
	return Art.Plaat.new(img, -2, -hoog + 1)

## Oma Dons kijkt over de rand, heel klein. 0 en 1 kijkt en knippert, 2 en 3 zwaait met haar vleugel, 4 en 5 houdt met een vleugel het touw omhoog.
static func dons(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"w": Color("#FFFFFF"), "v": Color("#E9E6F2"), "s": Color("#C6C3DA"), "l": LIJN, "o": OOG, "b": Color("#F2A552"), "B": Color("#D5833F"), "r": Color("#F6BFC9"), "p": Color("#FFF3D8"), "q": Color("#D8B98C"), "t": TOUW[0], "T": TOUW[2]}
	var kop: Array = [
		"......lllll......",
		"....llwwwwwll....",
		"...lwwwwwwwwwl...",
		"..lwwwwwwwwwwwl..",
		"..lwwowwwwwowwl..",
		"..lwwowwwwwowwl..",
		"..lwrrwbbbwrrwl..",
		"..lwwwbbbbbwwwl..",
		"...lwwwBBBwwvl...",
		"....lwwwwwwvl....",
		".....lwwwvvl.....",
		"....lpqpqpqpl....",
		"...lwwwwwwwwvl...",
		"..lwwwwwwwwwwvl.."]
	if k == 1: kop[4] = "..lwwwwwwwwwwwl.."
	if k in [3, 5]:
		kop[4] = "..lwowowwwowowl.."
		kop[5] = "..lwwowwwwwowwl.."
	var img := _nieuw(44, 30)
	_rijen(img, 13, 12, kop, kl)
	var vleugel: Array
	if k in [2, 3]:
		vleugel = [".ll......", "lwwl.ll..", "lwwwlwwl.", ".lwwwwwl.", ".lwwwwvl.", "..lwwwwl.", "..lwwvvl.", "...lwvl..", "....ll..."] if k == 2 else ["....ll...", "...lwwl..", ".l.lwwwl.", "lwlwwwwl.", "lwwwwwl..", ".lwwwwvl.", "..lwwvvl.", "...lwvl..", "....ll..."]
		_rijen(img, 4 if k == 2 else 5, 13, vleugel, kl)
	else:
		_rijen(img, 7, 21, ["..lll...", ".lwwwl..", "lwwwwwl.", "lwwwwvl.", ".lwvvl.."], kl)
	if k in [4, 5]:
		_rijen(img, 27, 6 if k == 4 else 4, ["..ll...", ".lwwl..", ".lwwwl.", ".lwwwl.", "lwwwwl.", "lwwwvl.", "lwwvl..", "lwwl...", ".ll...."], kl)
	else: _rijen(img, 27, 20, ["..lll...", ".lwwwl..", "lwwwwwl.", ".lwwwvl.", ".lwvvl.."], kl)
	return _snij(img, -21, -25)

# ------------------------------------------------------------------ de emmer

const RAND_Y := 17                   ## hoogte van de rand, in voxels
## De grote houten emmer met twee ijzeren banden, een plankje om op te zitten en een hengsel. Voetpunt = het midden van de bodem.
static func emmer(_p := {}) -> Art.Plaat:
	var v: Array = []
	for y in RAND_Y:
		var r := 12.4 + y * 0.17
		for x in range(-17, 18):
			for z in range(-17, 18):
				var d := Vector2(x, z).length()
				if d > r: continue
				if d < r - 2.2:
					if y == 6: v.append({"x": x, "y": y, "z": z, "k": Color("#6B5347")})
					continue
				var a := fposmod(atan2(z, x) / TAU * 22.0, 1.0)
				var nr := floori(fposmod(atan2(z, x), TAU) / TAU * 22.0)
				var k: Color = [H[2], H[1], H[2], H[3]][Ruis.heel(nr, 1, 4) % 4]
				if a < 0.14: k = H[4]
				if y < 4: k = k.lerp(Color("#5E7F6B"), 0.35)                 # nat en een beetje groen
				if y in [4, 5] or y in [12, 13]: k = IJZER[1] if y in [5, 13] else IJZER[2]
				if y == RAND_Y - 1: k = H[0] if a >= 0.14 else H[2]
				v.append({"x": x, "y": y, "z": z, "k": k})
	# het plankje: van linksboven naar rechtsonder over de emmer
	for x in range(-15, 16):
		for z in range(-3, 4): Vorm.bx(v, x, RAND_Y, z, 1, 1, 1, H[0] if z > -3 and z < 3 and x % 7 else H[1])
	var pl := _ruim(Art.bak(v), 6, 40)
	# het hengsel: een ijzeren beugel dwars op het plankje, met het touw eraan
	var o := Vector2(-pl.dx, -pl.dy)
	var c := Curve2D.new()
	for i in 13:
		var a := PI * i / 12.0
		c.add_point(o + Vector2(-cos(a) * 31.0, cos(a) * 15.5 - 26.0 - sin(a) * 42.0))
	_koord(pl.img, c, 2.6, [LIJN, LIJN, LIJN])
	_koord(pl.img, c, 1.6, [IJZER[0], IJZER[1], IJZER[2]])
	for q in [[-31, -11], [31, -42]]: _rijen(pl.img, int(o.x) + q[0] - 3, int(o.y) + q[1] - 3, [".lllll.", "lIiiiIl", "lIiliIl", "lIiiiIl", ".lllll."], {"l": LIJN, "i": IJZER[0], "I": IJZER[1]})
	_rijen(pl.img, int(o.x) - 4, int(o.y) - 72, ["..lllll..", ".lhmhmhl.", ".lmhmhdl.", ".lhmhmdl.", ".lmhmhdl.", "..lllll.."], {"l": TOUW[3], "h": TOUW[0], "m": TOUW[1], "d": TOUW[2]})
	return pl

# ------------------------------------------------------------------ het gaatje en de draad

## De punten van de draad vanaf het gaatje: [punt, bocht in, bocht uit].
static func _draadlijn(k: int) -> Array:
	var s: float = [0.0, 2.2, -2.2, 0.0][k]
	return [[Vector2(68, -124), Vector2.ZERO, Vector2.ZERO], [Vector2(42, -88), Vector2(14, -20), Vector2(-12, 17)], [Vector2(21 + s, -42), Vector2(5 - s, -16), Vector2(-4 + s, 14)],
		[Vector2(12, -12), Vector2(3, -8), Vector2(-3, 8)], [Vector2(1, 1), Vector2(6, -2), Vector2.ZERO]]

## De grijze draad: van het hoopje boven, over de rand en langs de wand naar het gaatje. 0 hangt, 1 en 2 trilt. Voetpunt = het midden van het gaatje.
static func draad(p := {}) -> Art.Plaat:
	var img := _nieuw(90, 150)
	var o := Vector2(12, 135)
	var c := Curve2D.new()
	var lijn := _draadlijn(p.get("beeld", 0))
	for q in lijn.slice(0, 4): c.add_point(o + q[0], q[1], q[2])
	_koord(img, c, 1.0, DRAAD, 5)
	for q in [lijn[1][0], lijn[2][0]]: _rijen(img, int(o.x + q.x) - 2, int(o.y + q.y) - 2, [".ll.", "liIl", "lIil", ".ll."], {"l": LIJN, "i": IJZER[0], "I": IJZER[2]})
	return _snij(img, -int(o.x), -int(o.y))

## Het ronde gaatje in de wand, met verse aarde aan de rand, en het eindje van de grijze draad dat erin verdwijnt. Voetpunt = het midden van het gaatje.
## 0 stil, 1 en 2 er komt een zacht boogje geluid uit (laat dan ook de draad trillen), 3 er rolt een kruimel uit.
static func gaatje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const OX := 40
	const OY := 140
	var img := _nieuw(120, 190)
	var m := Vector2(OX, OY)
	for y in range(OY - 22, OY + 34):
		for x in range(OX - 24, OX + 24):
			var q := Vector2(x + 0.5, y + 0.5) - m
			q.x *= 1.06
			var r := q.length() + (Ruis.punt(int(q.angle() * 5.0 + 40), 0, 7) - 0.5) * 2.4
			var om := 0.35 if (x + y) % 2 else 0.0
			var c: Color
			if r < 17.4:
				if r > 16.4: c = LIJN
				elif r > 11.6: c = AARDE[clampi(int(1.6 - q.normalized().dot(Vector2(0.4, -0.9)) * 1.3 + om + (Ruis.punt(x / 2, y / 2, 3) - 0.5) * 1.3), 0, 3)]
				else: c = [Color("#2B2A46"), Color("#363353"), Color("#4A3F5B"), Color("#664A5B")][clampi(int((q - Vector2(2.0, -2.0)).length() / 3.4 + om), 0, 3)]
				_stip(img, x, y, c)
			elif q.y > 10 and q.y < 30:                       # aarde die eruit gevallen is, langs de stenen
				var breed := 11.0 - (q.y - 10.0) * 0.36
				if absf(q.x + sin(q.y * 0.5) * 1.6) < breed * (0.4 + 0.6 * Ruis.vlek(x, y, 3.5, 5)) and Ruis.punt(x / 2, y / 2, 9) > 0.30:
					_stip(img, x, y, AARDE[clampi(int(1.2 + (q.y - 10.0) * 0.08 + (Ruis.punt(x / 2, y / 2, 11) - 0.5) * 2.0 + om), 0, 3)])
	# het eindje van de draad, over de rand naar binnen; de rest is een eigen ding (draad), zodat het gaatje als plaatje in een ballon past
	var c := Curve2D.new()
	for q in _draadlijn(k): if q[0].y > -20.0: c.add_point(m + q[0], q[1], q[2])
	_koord(img, c, 1.0, DRAAD, 5)
	if k in [1, 2]:
		for i in k:
			var straal := 21.0 + i * 6.0
			for y in range(OY - 34, OY + 34):
				for x in range(OX, OX + 40):
					var q := Vector2(x, y) - m
					if absf(q.length() - straal) < 1.0 and absf(q.angle() + 0.15) < 0.5: _stip(img, x, y, [Color("#FFFFFF"), Color("#D3E6EA")][i])
	if k == 3:
		for q in [[4, 14, 1], [5, 14, 2], [4, 15, 2], [5, 15, 3], [-6, 23, 0], [-5, 23, 1], [-6, 24, 2]]: _stip(img, OX + q[0], OY + q[1], AARDE[q[2]])
	return _snij(img, -OX, -OY)

## Na de regen loopt er een straaltje uit het gaatje het water in. Voetpunt = het midden van het gaatje; hoog = tot het water.
static func straaltje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var hoog: int = p.get("hoog", 24)
	var img := _nieuw(48, hoog + 26)
	var o := Vector2i(20, 4)
	for y in hoog + 8:
		var t := y / float(hoog + 8)
		var x0 := roundi(o.x + 2 + 7.0 * sqrt(t))
		for x in range(-3, 4):
			var c := Color("#BFEAEA") if (y * 2 + x * 3 - k * 6 + 90) % 12 < 4 else Color("#8CCFD8")
			if x == -3: c = Color("#5B9DB0")
			elif x == 2 and (y - k * 3 + 90) % 9 < 5: c = Color("#FFFFFF")
			elif x == 3: c = Color("#5B9DB0")
			_stip(img, x0 + x, o.y + y, c)
	for a in 40:
		var h := TAU * a / 40.0
		for r in [5.0 + k * 1.4, 11.0 + k * 1.4]: _stip(img, roundi(o.x + 9 + cos(h) * r), roundi(o.y + hoog + 9 + sin(h) * r * 0.48), Color(KRING, 0.95 if r < 9.0 else 0.6))
	for q in [[2, -3], [-4, -2], [6, -1]]: _stip(img, o.x + 9 + q[0] + (k - 1), o.y + hoog + 6 + q[1] - k % 2 * 2, Color("#FFFFFF"))
	return _snij(img, -o.x, -o.y)

# ------------------------------------------------------------------ de inktvis

## De richel van steen, net boven het water, tegen de rechter wand. Getekend in pixels; voetpunt = links vooraan op het water.
static func richel(p := {}) -> Art.Plaat:
	var b := 92
	var img := _nieuw(b, 56)
	for x in b:
		var links := 7.0 * pow(maxf(0.0, 1.0 - x / 12.0), 2.0)
		var v := 24.0 - 1.0 + links * 0.4 - x * 0.02 + (Ruis.vlek(x, 0, 7.0, 6) - 0.5) * 1.6         # de voorrand van het bovenvlak
		var a := v - 19.0 * sqrt(clampf(x / 26.0, 0.0, 1.0))
		for y in 56:
			var onder := v + 15.0 - links * 1.4
			if y < a or y > onder: continue
			var om := 0.25 if (x + y) % 2 else 0.0
			var steen := floori((x + 6.0 + (y - v) * 0.0) / 27.0)
			var sx := fposmod(x + 6.0, 27.0)
			var t: float
			if y < v:
				t = 1.9 + (Ruis.heel(steen, 2, 3) % 3) * 0.35 + om
				if sx < 1.3: t += 1.7
				if y < a + 1.5: t += 0.9
			else:
				t = 4.7 + (Ruis.heel(steen, 5, 3) % 3) * 0.3 + om
				if y < v + 1.6: t = 1.2
				if sx < 1.3: t += 1.5
				if y > onder - 3.0: t += 1.6
			var c := Schacht.trap(Schacht.STEEN, t)
			var m := Ruis.vlek(x, y * 1.6, 9.0, 33)
			if m > 0.60: c = Schacht.trap(Schacht.MOS, clampf(t * 0.75 - 0.4, 0.0, 5.0))
			_stip(img, x, y, c)
		_stip(img, x, int(v + 16.0 - links * 1.4), LIJN)
		_stip(img, x, int(a) - 1, LIJN.lerp(Schacht.STEEN[6], 0.4))
	return Art.Plaat.new(img, 0, -39)

const BRIEF := [[-29, -8], [-32, -22], [-25, -36], [-10, -46], [8, -47], [23, -38], [30, -24], [28, -9]]
## De inktvis leest acht brieven tegelijk. Voetpunt = waar hij op de richel zit.
## 0 en 1 leest (de brieven wippen om en om), 2 kijkt op, 3 lacht, 4 maakt zich smal met alle brieven tegen zich aan, 5 weer ruim en trots.
static func inktvis(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r := Rond.new()
	var plek: Array = []
	for i in 8:
		var q := Vector2(BRIEF[i][0], BRIEF[i][1])
		if k < 2: q.y += 3.0 if (i % 2 == 0) == (k == 0) else -1.0
		elif k == 4: q = Vector2(q.x * 0.68, q.y * 0.94 + 1.0)
		elif k in [2, 3, 5]: q *= 1.05
		plek.append(q)
	# van een pixel in het vlak recht voor ons naar een punt: opzij langs (1, 0, -1), omhoog langs y
	var punt := func(q: Vector2, naar := 0.0) -> Vector3: return Vector3(q.x / 4.0 + naar, -q.y / 2.0, -q.x / 4.0 + naar)
	r._bol(Vector3(0, 13.0, 0), Vector3(7.0, 8.2, 7.0), PAARS[1], "kop", 1.4)
	r._bol(Vector3(1.4, 7.0, 1.4), Vector3(5.6, 5.0, 5.6), PAARS[1], "kop", 1.6)
	r._kleur(Vector3(-3.0, 20.0, 1.0), Vector3(2.2, 1.8, 2.2), PAARS[2], "kop")
	r._kleur(Vector3(1.6, 20.4, -3.0), Vector3(1.8, 1.5, 1.8), PAARS[2], "kop")
	for i in 8:
		var g := "arm%d" % i
		var weg := Vector2(plek[i].x * 0.62, -3.0 - absf(i - 3.5) * 0.4)
		var bocht := Vector2(plek[i].x * 0.98 + (6 if i < 4 else -6) * -0.5, plek[i].y * 0.42)
		var v0: Vector3 = punt.call(Vector2(plek[i].x * 0.12, -7), 1.2)
		var v1: Vector3 = punt.call(weg, 2.0 if i in [0, 1, 6, 7] else -1.5)
		var v2: Vector3 = punt.call(bocht, 1.0 if i in [0, 7] else -2.0)
		var v3: Vector3 = punt.call(plek[i] + Vector2(0, 4), 0.5 if i in [0, 7] else -2.0)
		r._staf(v0, v1, 2.3, 1.9, PAARS[2] if i % 2 else PAARS[1], g, 1.0)
		r._staf(v1, v2, 1.9, 1.5, PAARS[2] if i % 2 else PAARS[1], g, 1.0)
		r._staf(v2, v3, 1.5, 1.1, PAARS[2] if i % 2 else PAARS[1], g, 1.0)
	var pl := r.beeld()
	var ruim := 14
	var img := _nieuw(pl.img.get_width() + 2 * ruim, pl.img.get_height() + 2 * ruim)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(ruim, ruim))
	var o := Vector2i(ruim - pl.dx, ruim - pl.dy)
	for i in 8: _brief(img, o.x + roundi(plek[i].x), o.y + roundi(plek[i].y), i)
	# het gezicht
	var kl := {"w": Color("#FFFFFF"), "o": OOG, "l": PAARS[4], "r": Color("#F3A9BA"), "m": Color("#7B4668"), "b": Palet.ROOD[2], "g": Color("#EAF6FF")}
	var kijk: int = [-1, 1, 0, 0, -1, 0][k]
	for z in [-1, 1]:
		var x: int = o.x + z * 7
		var y := o.y - 24
		_rijen(img, x - 4, y - 4, ["..lllll..", ".lwwwwwl.", "lwwwwwwwl", "lwwwwwwwl", "lwwwwwwwl", "lwwwwwwwl", ".lwwwwwl.", "..lllll.."], kl)
		if k == 3 or k == 5: _rijen(img, x - 3, y - 2, ["..ooo..", ".o...o.", "o.....o"], kl)
		else: _rijen(img, x - 1 + kijk, y - 2 + (1 if k < 2 else 0), ["ooo", "owo", "ooo", "ooo"], kl)
	_rijen(img, o.x - 15, o.y - 17, ["rrr", "rrr"], kl)
	_rijen(img, o.x + 12, o.y - 17, ["rrr", "rrr"], kl)
	_rijen(img, o.x - 3, o.y - 16, ["m.....m", ".mmmmm."] if k in [0, 1, 4] else ["mmmmmmm", ".mbbbm.", "..mmm.."], kl)
	return _snij(img, -o.x, -o.y)

static func _brief(img: Image, x: int, y: int, i: int) -> void:
	var papier: Array = [Color("#FFFFFF"), Color("#FFF1D6"), Color("#DDF0FA"), Color("#FFE6EA")]
	for b in 13:
		for h in 11:
			var rand := b in [0, 12] or h in [0, 10]
			var k: Color = LIJN if rand else papier[i % 4]
			if not rand and h == 9: k = k.darkened(0.12)
			if not rand and h in [2, 4, 6, 8] and b > 1 and b < [11, 10, 11, 7][h / 2 - 1]: k = Color("#8E97B4")
			_stip(img, x - 6 + b, y - 5 + h + (b / 4 if i > 3 else (12 - b) / 4) - 1, k)
	for q in [[-1, 5], [0, 5], [1, 5], [-1, 6], [0, 6], [1, 6], [0, 7]]: _stip(img, x + q[0], y + q[1], PAARS[2] if q[1] < 7 else PAARS[3])

# ------------------------------------------------------------------ de kikkers

## Alleen zijn kop steekt boven het water, met een kring eromheen. wie = boem of hik.
static func kikker(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var pl: Art.Plaat = Fig.kikker5(p.get("wie", "boem"), {"doet": "kop#%d" % (k % 2), "r": 3})
	var img := _nieuw(64, 70)
	var o := Vector2i(32, 48)
	_ovaal(img, Vector2(o.x, o.y - 1), 20.0 + k % 2, 8.0, KRING, 0.75)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), o + Vector2i(pl.dx, pl.dy))
	for y in range(o.y - 4, 70):                             # onder de waterlijn zie je hem niet: zijn kin hangt in het water
		for x in 64:
			var u := (x - o.x) / 17.0
			if absf(u) >= 1.0 or y > o.y - 1.0 + 4.5 * sqrt(1.0 - u * u): img.set_pixel(x, y, Color(0, 0, 0, 0))
	_ovaal(img, Vector2(o.x, o.y - 1), 20.0 + k % 2, 8.0, KRING, 0.75, true)
	_ovaal(img, Vector2(o.x, o.y + 1), 15.0 + k % 2, 6.0, KRING, 0.9, true)
	return _snij(img, -o.x, -o.y)

## Een dun ovaal; voor = alleen de voorste helft.
static func _ovaal(img: Image, m: Vector2, rx: float, ry: float, k: Color, a: float, voor := false) -> void:
	for i in 160:
		var h := TAU * i / 160.0
		if voor and sin(h) < 0.0: continue
		if fposmod(h * 2.6, 1.0) < 0.16: continue
		_stip(img, roundi(m.x + cos(h) * rx), roundi(m.y + sin(h) * ry), Color(k, a))

# ------------------------------------------------------------------ varens, glimwormen en het muntje

## Een veer van een varen: een gebogen steel met blaadjes die naar de punt kleiner worden.
static func _veer(img: Image, van: Vector2, hoek: float, lang: float, buig: float, rij: Array) -> void:
	var q := van
	var stap := 1.0
	for i in int(lang):
		var t := i / lang
		var a := hoek + buig * t * t
		var d := Vector2(cos(a), sin(a))
		q += d * stap
		_stip(img, roundi(q.x), roundi(q.y), rij[3])
		if i % 3 == 1 and i > 3:
			var bl := (1.0 - t) * 7.5 * minf(1.0, i / 9.0) + 1.5
			for z: float in [-1.0, 1.0]:
				var n := Vector2(-d.y, d.x) * z * 0.9 + d * 0.55
				for s in int(bl):
					var w := q + n.normalized() * (s + 1.0)
					var k: Color = rij[1] if z * d.x < 0.0 else rij[2]
					if s >= int(bl) - 1: k = rij[0] if z * d.x < 0.0 else rij[1]
					_stip(img, roundi(w.x), roundi(w.y), k)
					if s < bl * 0.7: _stip(img, roundi(w.x + d.x), roundi(w.y + d.y), rij[2] if z * d.x < 0.0 else rij[3])

const GROEN := [Color("#C6E08B"), Color("#97C573"), Color("#6CA366"), Color("#477C59")]
const DIEPGROEN := [Color("#8DB97C"), Color("#6A9C6D"), Color("#4F8163"), Color("#3A6457")]
const BOS := [[2.75, 30, 1.3], [3.35, 34, -1.3], [3.95, 35, -1.5], [4.6, 34, -0.5], [5.25, 34, 1.1], [5.85, 36, 1.6], [6.5, 31, 1.2], [1.9, 24, 0.5], [1.2, 24, -0.4]]
static func _bos(img: Image, m: Vector2, maat: float, zwaai: float, rij: Array, bos: Array = BOS) -> void:
	for i in bos.size():
		_veer(img, m, bos[i][0] + zwaai * (0.05 if i % 2 else 0.08), bos[i][1] * maat, bos[i][2], rij if i % 2 else [rij[1], rij[1], rij[2], rij[3]])

## Een losse varen in de wand, vast in de achtergrond.
static func varen_los(p := {}) -> Art.Plaat:
	var img := _nieuw(110, 100)
	_bos(img, Vector2(55, 50), p.get("maat", 0.7), 0.0, DIEPGROEN if p.get("diep", true) else GROEN)

	return _snij(img, -55, -50)

const WORM := [[-26, -30], [22, -36], [31, -4]]
## De varens rechts in de wand, met drie glimwormen. 0 tot 3 gloeien ze rustig om de beurt, 4 en 5 de varens wuiven, 6 uit, 7 er gaat er een aan (heel fel), 8 allemaal.
static func varens(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(130, 120)
	var m := Vector2(65, 70)
	var licht: Array = []
	for i in 3:
		var a := 0.75
		if k < 4: a = 0.95 if k == i else 0.6
		elif k == 6: a = 0.0
		elif k == 7: a = 1.0 if i == 0 else 0.0
		elif k == 8: a = 1.0
		licht.append(a)
	for i in 3:
		if licht[i] > 0.0: _gloed(img, m + Vector2(WORM[i][0] + 4, WORM[i][1] + 1), 9.0 + licht[i] * 9.0, 9.0 + licht[i] * 9.0, Palet.LICHT, licht[i] * 0.72)
	var laag := _nieuw(130, 120)
	_bos(laag, m, 1.0, [0, 0, 0, 0, 1.6, -1.6, 0, 0, 0][k], GROEN)
	img.blend_rect(laag, Rect2i(0, 0, 130, 120), Vector2i.ZERO)
	for i in 3:
		var q := Vector2i(m) + Vector2i(WORM[i][0], WORM[i][1])
		var aan: bool = licht[i] > 0.0
		_rijen(img, q.x - 3, q.y - 2, [".ddddd....", "dgGgGgddd.", "dkgGgGyYYd", "dgggggyWYd", ".ddddddddd", "..d.d.d..."],
			{"d": LIJN, "g": Color("#A98F6B"), "G": Color("#8B7259"), "k": OOG, "y": Palet.LICHT_D if aan else Color("#9AA98A"), "Y": Palet.LICHT if aan else Color("#B5C29D"), "W": Color("#FFFFFF") if aan else Color("#C6D0AE")})
	return _snij(img, -65, -70)

## Een muntje op de bodem, onder water. 0 ligt, 1 en 2 glimt, 3 tot 5 draait om, 6 een koekje van licht erboven.
static func muntje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(40, 48)
	var m := Vector2i(20, 36)
	var g := {"l": Color("#8B6A3E"), "a": Color("#FFF3B8"), "g": Color("#FBD673"), "G": Color("#E2AE4C"), "h": Color("#B98640"), "w": Color("#FFFFFF")}
	_ovaal(img, Vector2(m), 13.0, 6.5, KRING, 0.45)
	if k in [0, 1, 2, 6]:
		_rijen(img, m.x - 8, m.y - 4, ["....llllllll....", "..llaaaaaagGll..", ".laaggGGGGggGgl.", "laggGhhGGhhGgGGl", "laggGhGhhGhGgGGl", ".lgggGhGGhGgGGl.", "..llggGhhGGGll..", "...lllllllllh...", "....hhhhhhh....."], g)
	elif k in [3, 5]: _rijen(img, m.x - 4, m.y - 9, ["..llll..", ".lagGGl.", "laggGGGl", "laghhGGl", "laghGhGl", "laghhGGl", "laggGGGl", "laggGGGl", ".lagGGl.", "..llll.."], g)
	else: _rijen(img, m.x - 2, m.y - 11, [".ll.", "laGl", "laGl", "laGl", "laGl", "laGl", "laGl", "laGl", "laGl", "laGl", ".ll."], g)
	if k in [1, 2, 6]:
		var s := m + (Vector2i(4, -5) if k == 1 else Vector2i(-5, -3))
		for i in range(-4 if k > 1 else -3, 5 if k > 1 else 4):
			_stip(img, s.x + i, s.y, g["w"])
			_stip(img, s.x, s.y + i, g["w"])
	if k == 6:                                                # de wens: een koek
		_gloed(img, Vector2(m.x, m.y - 22), 14.0, 13.0, Palet.LICHT, 0.75)
		_rijen(img, m.x - 6, m.y - 28, ["...LLLLLL...", ".LLkkkkkkLL.", ".LkkckkkkkL.", "LkkkkkkckkkL", "LkckkkkkkkKL", "LkkkkckkkKKL", "LkkkkkkkcKKL", ".LkckkkkKKL.", ".LLKKKcKKLL.", "...LLLLLL..."], {"L": Color("#8A5F45"), "k": Color("#EBBE84"), "K": Color("#D29D66"), "c": Color("#7A4F42")})
	return _snij(img, -m.x, -m.y)

# ------------------------------------------------------------------ het water

## De cirkel daglicht als een maan in het water. Voetpunt = het midden. avond = blauw met de ster.
## 0 tot 3 deint; 4 tot 7 een plons met kringen; 8 en 9 je spiegelbeeld zwaait.
static func spiegel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var nacht: bool = p.get("avond", false)
	var rij: Array = Schacht.NACHT if nacht else [Color("#FFFEF4"), Color("#FFF8D2"), Color("#FFEFB0"), Color("#FBE59E")]
	var img := _nieuw(110, 70)
	var dak := dakje({"avond": p.get("avond", false)})
	var m := Vector2(55, 34)
	var rx := 37.0
	var ry := 17.0
	for y in 70:
		var golf := sin(y * 0.9 + [0.0, 1.57, 3.14, 4.71][k % 4]) * (1.5 if k < 4 else 2.6)
		for x in 110:
			var q := Vector2(x + golf - m.x, y - m.y)
			var r := Vector2(q.x / rx, q.y / ry).length()
			if r > 1.0:
				if r < 1.16 and (y + k) % 3 == 0 and y > m.y - 6: img.set_pixel(x, y, Color(rij[2], 0.75))      # losse streepjes licht aan de rand
				elif r < 1.34 and (x + y) % 2 == 0: img.set_pixel(x, y, Color(rij[1], 0.30))
				continue
			var c := Schacht.trap(rij, r * r * 3.4 + (0.4 if (x + y) % 2 else 0.0))
			# het dakje, de balk en de katrol, op hun kop
			var b := Vector2i(roundi(135.0 + q.x / rx * 57.0), roundi(54.0 - q.y / ry * 45.0)) - Vector2i(dak.dx, dak.dy)
			if Rect2i(Vector2i.ZERO, dak.img.get_size()).has_point(b) and dak.img.get_pixelv(b).a > 0.5: c = c.lerp(dak.img.get_pixelv(b), 0.62)
			img.set_pixel(x, y, Color(c, 0.80) if nacht else c)              # 's avonds ligt het blauw over de gewone spiegel heen
	if nacht:
		for q in [[0, 0], [1, 0], [-1, 0], [2, 0], [-2, 0], [0, 1], [0, -1]]: _stip(img, int(m.x) + 18 + q[0], int(m.y) - 7 + q[1], Color("#FFFDF0"))
	if k in [4, 5, 6, 7]:
		for i in 3:
			var r := (k - 3) * 9.0 - i * 9.0
			if r > 2.0: _ovaal(img, m, r, r * 0.46, Color("#FFFFFF"), 1.0)
		if k == 4: for q in [[0, -9], [-1, -12], [4, -10], [-5, -9], [7, -14], [-8, -13], [2, -16], [0, -3], [1, -5], [-1, -5]]:
			_stip(img, int(m.x) + q[0], int(m.y) + q[1], Color("#FFFFFF"))
			_stip(img, int(m.x) + q[0], int(m.y) + q[1] + 1, Color("#BFEAEA"))
	if k in [8, 9]:                                            # een donker spiegelbeeld: twee ronde oren, een bol hoofd en een poot die wuift
		var poot := Vector2(77, 27) if k == 8 else Vector2(83, 32)
		for y in 70:
			for x in 110:
				if img.get_pixel(x, y).a < 0.9: continue
				var q := Vector2(x + sin(y * 0.9) * 0.9, y)
				var diep := minf(Vector2((q.x - 54.0) / 13.5, (q.y - 36.0) / 9.0).length(), Vector2((q.x - 55.0) / 19.0, (q.y - 53.0) / 10.0).length())
				for z in [-1, 1]: diep = minf(diep, Vector2((q.x - 54.0 - z * 9.5) / 5.0, (q.y - 27.5) / 5.0).length())
				diep = minf(diep, q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(68, 46), poot)) / 3.4)
				diep = minf(diep, Vector2((q.x - poot.x) / 5.0, (q.y - poot.y) / 4.2).length())
				if diep < 1.0: img.set_pixel(x, y, (Color("#4C7C93") if diep > 0.86 else Color("#76A9B4")).lerp(rij[1], 0.0 if y % 4 else 0.18))
		_rijen(img, 47, 33, ["oo..........oo", "oo..........oo", "oo..........oo", "..............", "......oo......", "....o....o....", ".....oooo....."], {"o": Color("#2F5870")})
	return _snij(img, -int(m.x), -int(m.y))

## Een druppel die van boven valt, en de kring die hij maakt. Voetpunt = waar hij het water raakt. 0 tot 4 valt, 5 tot 8 de kring, daarna even niets.
const VAL := [250, 180, 118, 64, 20]
static func druppel(p := {}) -> Art.Plaat:
	var k: int = (int(p.get("beeld", 0)) + int(p.get("laat", 0))) % 12
	var hoog: float = p.get("hoog", 230) / 250.0
	if k < 5: return Teken.vel(["b", "b", "b", "w", "w", "B"] if k > 1 else ["b", "w"], {"b": Color("#CDEFF2"), "w": Color("#FFFFFF"), "B": Color("#7DBBD2")}, 0, -roundi(VAL[k] * hoog) - 3)
	if k > 8: return leeg()
	return kring({"beeld": k - 5})

## Een kring in het water, die groter en bleker wordt.
static func kring(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(44, 26)
	_ovaal(img, Vector2(22, 14), 4.0 + k * 5.0, 2.0 + k * 2.4, KRING, 1.0 - k * 0.2)
	if k == 1: _ovaal(img, Vector2(22, 14), 4.0, 2.0, KRING, 0.8)
	if k == 0: for q in [[22, 8], [22, 9], [18, 10], [26, 10], [22, 11]]: _stip(img, q[0], q[1], Color("#FFFFFF"))
	return _snij(img, -22, -14)

## Water om iets wat erin staat: doorschijnend, met een lichte kring. Valt over zijn voeten heen. rx, ry in pixels.
static func nat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var rx: float = p.get("rx", 26.0)
	var ry: float = p.get("ry", 9.0)
	var a: float = p.get("dek", 0.55)
	var hap: float = p.get("hap", 0.0)                           # hoeveel van de bovenkant open blijft (0 = een heel ovaal)
	var b := int(rx) * 2 + 12
	var h := int(ry) * 2 + 12
	var img := _nieuw(b, h)
	var m := Vector2(b / 2, h / 2)
	for y in h:
		for x in b:
			var q := Vector2((x - m.x) / rx, (y - m.y) / ry)
			if q.length() > 1.0: continue
			if hap > 0.0 and Vector2(q.x, (y - m.y + ry * hap) / ry).length() < 1.0: continue
			img.set_pixel(x, y, Color(p.get("kleur", Color("#8FD0CF")), a * (1.0 if q.length() < 0.8 or (x + y) % 2 else 0.5)))
	_ovaal(img, m, rx - 1.0 + k, ry - 0.5 + k * 0.5, KRING, 0.85, hap > 0.0)
	return Art.Plaat.new(img, -int(m.x), -int(m.y))

## Na de regen komt het water tot vlak onder de bovenkant van de richel. Zelfde voetpunt als de richel.
static func nat_richel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(92, 40)
	for x in 92:
		var top := 12.0 + (Ruis.vlek(x + k * 3, 1, 8.0, 8) - 0.5) * 1.6 + 5.0 * pow(maxf(0.0, 1.0 - x / 9.0), 2.0)
		for y in range(int(top), 27):
			img.set_pixel(x, y, Color("#DDF7EE") if y == int(top) else Color(Color("#5C9DB0"), 0.78))
	return Art.Plaat.new(img, 0, -24)

## Na de regen: het water staat een steen hoger. Over de hele breedte, achter alles wat erin staat. Voetpunt = pixel (0, 0).
static func water_hoog(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(270, 360)
	for x in 270:
		var top := Schacht.voet(x) - HOOG
		for y in range(floori(top), 360):
			var d := y - top
			var c := Color("#5FA3B8")
			var a := 0.50
			if d < 1.0:
				c = Color("#DDF7EE")
				a = 1.0
			elif y < Schacht.voet(x) + 3.0:
				c = Color("#5C9DB0")
				a = 0.80
			elif d < HOOG + 14.0: a = 0.62
			if d > 3.0:
				var g := absf(sin(x * 0.07 + (0.7 if k else 0.0) + sin(y * 0.3) * 1.2) * 5.0 + fposmod(y - x * 0.12, 21.0) - 10.0)
				if g < 0.8 and Ruis.vlek(x, y * 2.0, 24.0, 55) > 0.55:
					c = Color("#CFF3EE")
					a = 0.75
			img.set_pixel(x, y, Color(c, a))
	return _snij(img, 0, 0)

## Stofjes die in de bundel licht zweven.
static func stofjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(80, 130)
	for i in 11:
		var x := roundi(8 + 64 * Ruis.punt(i, 1, 9) + sin((k + i * 1.7) / 6.0 * TAU) * 3.0)
		var y := posmod(roundi(130 * Ruis.punt(i, 2, 9)) - k * 2 * (1 if i % 2 else 0), 128)
		if (k + i) % 6 == 0: continue
		_stip(img, x, y, Color(Color("#FFFBE0"), 0.95 if (k + i) % 3 else 0.6))
	return Art.Plaat.new(img, -40, -65)

# ------------------------------------------------------------------ vooraan

## De donkere rand van de schacht, dichtbij: onderaan in de hoeken en een beetje langs de zijkant. kant 0 links, 1 rechts.
static func rand_voor(p := {}) -> Art.Plaat:
	var r: int = p.get("kant", 0)
	var b := 96
	var h := 150
	var img := _nieuw(b, h)
	const S := [Color("#5C7C86"), Color("#48656F"), Color("#3A535F"), Color("#2F4552"), Color("#273A47")]
	for y in h:
		for x in b:
			var top := 154.0 - 42.0 * pow(maxf(0.0, 1.0 - x / 88.0), 1.7) + (Ruis.vlek(x, 3 + r, 9.0, 12) - 0.5) * 5.0
			if y < top: continue
			var q := _kussen(x + r * 90, y)
			var t: float = 1.8 + q + (0.25 if (x + y) % 2 else 0.0)
			if y < top + 1.2: t = 4.6
			elif y < top + 3.2: t = 0.4
			var c := Schacht.trap(S, t)
			if Ruis.vlek(x + r * 60, y, 12.0, 71) > 0.58 - (0.1 if y < top + 9.0 else 0.0) and y > top + 1.2: c = Schacht.trap([Color("#7FA36C"), Color("#5F8761"), Color("#486E57"), Color("#38584D")], t - 0.4)
			_stip(img, x if r == 0 else b - 1 - x, y, c)
	return Art.Plaat.new(img, 0 if r == 0 else -b, -h)

static func _kussen(x: float, y: float) -> float:
	var k: Array = Bodem.kei(Vector2i(int(x), int(y * 0.7)), 19, 34.0, 30.0)
	if k[0] < 3.0: return 1.8
	var kant: float = (k[2].x - k[2].y) / maxf(6.0, k[2].length())
	return -0.8 if k[0] < 9.0 and kant > 0.4 else (0.5 if k[0] < 9.0 and kant < -0.4 else 0.0)
