# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron zonder tijd. Wat herkenbaar blijft (de paarse leien, de boog met het hart, de loc en de wagon met de giraf) komt uit plekken/station;
## de rest is nieuw: de hal met het grote klapbord, de klok met cijfers, de muur van koffers, de kuilen, het doek en de kleine loc in de verte.
## Wat aan de gevel hangt is plat getekend en daarna schuin gezet (`_schuin`): dan blijven letters en cijfers op de pixel precies.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Oud := preload("res://plekken/station/modellen.gd")
const Hoorn := preload("res://erbij/station.gd")
const Afl6 := preload("res://erbij6/_modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const LEI: Array = Palet.LILA
const INKT := Color("#5D5670")
const POTLOOD := Color("#8C86A0")
const TWEE := [[-4, 3, "rond"], [4, -2, "hoekig"]]

static func tabel() -> Dictionary:
	return {"hal": hal, "luifel": luifel, "tunnelmond": tunnelmond, "klok": klok, "seconde": seconde, "koekoek": koekoek, "dakraam": dakraam, "klapbord": klapbord, "plankjes": plankjes,
		"doek": doek, "bank": bank, "koffers": koffers, "koffertje": koffertje, "bord": bord, "hoorn": func(_p := {}) -> Art.Plaat: return Hoorn.hoorn({"stand": "recht"}),
		"vlaggetjes": vlaggetjes, "hoopje": hoopje, "wissel": wissel, "wisselvorm": _wisselvorm, "locje": locje, "tulpen": tulpen, "stootblok": stootblok, "jouw_wagon": jouw_wagon,
		"loco": loco, "wagon": wagon, "rook": Oud.rook, "stenen": func(_p := {}) -> Art.Plaat: return Afl6.stenen({"lijst": TWEE}), "kiezels": Afl6.kiezels, "koren_voor": koren_voor, "leeg": leeg}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func _samen(l: Array) -> Art.Plaat: return Oud._samen(l)

static func _vel(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

## Een plat plaatje op een wand die naar +x kijkt. (z, y) = de voxel van de hoek linksboven, x = zoveel voxels voor het voetpunt.
static func _schuin(img: Image, z: float, y: float, x := 0.0) -> Art.Plaat:
	var b := img.get_width()
	var h := img.get_height()
	var uit := _vel(b, h + b / 2 + 1)
	for i in b:
		var om := b / 2 - i / 2
		for j in h: uit.set_pixel(i, j + om, img.get_pixel(i, j))
	return Art.Plaat.new(uit, roundi((x - z) * 2.0), roundi(x + z - y * 2.0) - b / 2)

static func _vul(img: Image, x: int, y: int, b: int, h: int, k: Color) -> void: img.fill_rect(Rect2i(x, y, b, h), k)

## Cijfers en letters van 3 bij 5. Elke letter staat straks zelf rechtop: alleen de regel loopt schuin.
static func _tekst(img: Image, t: String, x: int, y: int, k: Color) -> void:
	for c in t:
		if c == "W":
			for q in [[0, 0], [0, 1], [0, 2], [0, 3], [1, 4], [2, 3], [2, 2], [3, 4], [4, 3], [4, 2], [4, 1], [4, 0]]: img.set_pixel(x + q[0], y + q[1] + (x + q[0]) / 2 - x / 2, k)
			x += 6
			continue
		var g: int = Teken._GLYF.get(c.to_upper(), 0)
		for i in 15: if g >> (14 - i) & 1: img.set_pixel(x + i % 3, y + i / 3 + (x + i % 3) / 2 - x / 2, k)
		x += 4

# ------------------------------------------------------------------ het gebouw

const HOOG := 38                 ## tot de goot
const TOREN := 71

## De voorkant op x = 0, van z = -17 tot 40 (links loopt hij het beeld uit). De toren met de klok staat om z = 0. Voetpunt: midden onder de toren.
static func hal(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const A := -18
	const E := 34
	for y in HOOG:
		for z in range(A, E + 1): if absi(z) > 12: v.append({"x": 0, "y": y, "z": z, "k": _muur(z, y, HOOG)})
	for z in [A, E - 1]: Vorm.bx(v, 1, 3, z, 1, HOOG - 5, 2, WIT[0])
	Vorm.bx(v, 1, HOOG - 3, A, 1, 2, E - A + 1, WIT[1])
	for j in 14:
		for z in range(A - 2, E + 3):
			var c: Color = Oud._lei(z, j)
			if z < A: c = LEI[4]
			for k in 2:
				v.append({"x": 3 - j - k, "y": HOOG - 1 + j, "z": z, "k": c})
	Vorm.bx(v, 3, HOOG - 2, A - 2, 1, 1, E - A + 5, WIT[0])
	Vorm.bx(v, -13, HOOG + 12, A - 2, 3, 2, E - A + 4, LEI[4])
	# de toren
	for y in TOREN:
		for z in range(-14, 15): v.append({"x": 3, "y": y, "z": z, "k": _muur(z, y, TOREN)})
		for x in range(-22, 3): v.append({"x": x, "y": y, "z": 14, "k": _muur(x, y, TOREN)})
		if y > 3 and y / 3 % 2 == 0:
			for z in [-14, 13]: Vorm.bx(v, 4, y, z, 1, 1, 2, WIT[0])
			Vorm.bx(v, 1, y, 15, 3, 1, 1, WIT[0])
	Vorm.bx(v, 4, TOREN - 3, -15, 2, 3, 31, WIT[0])
	Vorm.bx(v, -22, TOREN - 3, 15, 27, 3, 2, WIT[0])
	for j in 17:
		var r: float = 17.0 - j if j < 3 else 14.0 - (j - 3) * 0.95
		var q := maxi(0, roundi(r))
		for a in range(-q, q + 1):
			var c: Color = Oud._lei(a, j)
			for k in 2:
				v.append({"x": -10 + q - k, "y": TOREN + j, "z": a, "k": c})
				v.append({"x": -10 + a, "y": TOREN + j, "z": q - k, "k": c})
	Vorm.bx(v, -10, TOREN + 17, 0, 1, 4, 1, Palet.GEEL[3])
	Vorm.ell(v, -10, TOREN + 21, 0, 1.6, 1.6, 1.6, Palet.GEEL[2])
	if nacht: Vorm.bx(v, 1, 14, 22, 1, 14, 8, Palet.LICHT)
	return v

static func _muur(a: int, y: int, h: int) -> Color:
	if y < 4: return Palet.STEEN[2 if posmod(a + (3 if y > 1 else 0), 6) else 3]
	if y == h - 1: return Palet.PLEISTER[2]
	return Palet.PLEISTER[0] if Ruis.vlek(a, y, 9.0, 3) > 0.5 else Palet.PLEISTER[1]

## Het dak op palen, rechts van de hal: paarse leien op vier witte palen met een geschulpte rand. Voetpunt: de hoek links achter; het loopt van z = 0 naar -20.
static func luifel(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 20)
	const H := 34
	for z in [-1, -lang + 1]:
		Vorm.bx(v, 12, 0, z, 2, H, 2, WIT[0])
		Vorm.bx(v, 11, 0, z - 1, 4, 3, 4, Palet.STEEN[3])
		Vorm.bx(v, 11, H - 3, z - 1, 4, 2, 4, WIT[1])
	for y in H - 1:
		for z in range(-lang + 1, 1): v.append({"x": 0, "y": y, "z": z, "k": _muur(z, y, H)})
	Vorm.bx(v, 1, 0, -lang + 1, 1, 12, lang, Palet.LILA[2])
	for z in range(-lang + 1, 1, 4): Vorm.bx(v, 2, 0, z, 1, 12, 1, Palet.LILA[3])
	Vorm.bx(v, 1, 12, -lang + 1, 2, 1, lang, WIT[0])
	for x in range(-2, 18):
		var y := H + 6 - (x + 2) / 3
		for z in range(-lang - 1, 3): Vorm.bx(v, x, y, z, 1, 2, 1, Oud._lei(z, 21 - x) if x < 17 else LEI[4])
	for z in range(-lang - 1, 3): Vorm.bx(v, 17, H - 1 - (1 if posmod(z, 4) in [1, 2] else 0), z, 1, 2, 1, WIT[0] if posmod(z, 8) < 4 else LEI[1])
	return v

## De boog van plekken/station, een kwart omgedraaid: hij kijkt nu het licht in, en je kijkt over het spoor recht naar binnen. Met klimop.
static func tunnelmond(p := {}) -> Array:
	var v: Array = Vorm.draai(Oud.tunnelmond(p))
	for q: Dictionary in v.duplicate():
		if q["x"] != 0 and q["x"] != -1: continue
		var y: int = q["y"]
		var z: int = q["z"]
		if Vector2(z, maxf(0.0, y - 16.0)).length() < 17.0: continue
		if Ruis.vlek(z, y * 0.6, 7.0, 21) + (y - 18) * 0.012 > 0.66: v.append({"x": q["x"] + 1, "y": y, "z": z, "k": Palet.LOOF[2 + Ruis.heel(z, y, 5) % 3]})
	return v

# ------------------------------------------------------------------ de klok

## uur: 10, 4 of 5; 0 = zonder wijzers; min: de minuten. Alle twaalf cijfers. Voetpunt = het midden van de wijzerplaat.
static func klok(p := {}) -> Art.Plaat:
	const R := 25
	var img := _vel(R * 2 + 1, R * 2 + 1)
	for y in R * 2 + 1:
		for x in R * 2 + 1:
			var d := Vector2(x - R, y - R).length()
			if d > R + 0.3: continue
			var c: Color = Palet.LICHT
			if d > R - 1.0: c = Palet.GEEL[5]
			elif d > R - 3.6: c = Palet.GEEL[2] if x - y > 0 else Palet.GEEL[3]
			elif d > R - 4.6: c = Palet.GEEL[4]
			img.set_pixel(x, y, c)
	for i in range(1, 13):
		var h := TAU * i / 12.0
		var m := Vector2(R, R) + Vector2(sin(h), -cos(h)) * 16.6
		var t := str(i)
		_tekst(img, t, roundi(m.x) - (1 if i < 10 else 3), roundi(m.y) - 2, LEI[5] if i % 3 == 0 else LEI[4])
	var uur: int = p.get("uur", 10)
	if uur > 0:
		var min_: int = p.get("min", 0)
		_wijzer(img, Vector2(R, R), uur * 30.0 + min_ * 0.5, 12.0, 1.7)
		_wijzer(img, Vector2(R, R), min_ * 6.0, 13.0, 0.9)
		for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: img.set_pixel(R + q[0], R + q[1], Palet.ROOD[2])
	return _midden(img, R)

static func _wijzer(img: Image, m: Vector2, graden: float, lang: float, dik: float) -> void:
	var n := Vector2(sin(deg_to_rad(graden)), -cos(deg_to_rad(graden)))
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x, y) - m
			var a := q.dot(n)
			if a > -2.5 and a < lang and absf(q.dot(Vector2(-n.y, n.x))) < dik * (1.0 if a < lang - 3.0 else (lang - a) / 3.0 + 0.15): img.set_pixel(x, y, INKT)

static func _midden(img: Image, r: int) -> Art.Plaat:
	var q := _schuin(img, 0, 0)
	return Art.Plaat.new(q.img, -r, -r - r / 2)

## Het rode wijzertje dat doortikt: 12 beeldjes.
static func seconde(p := {}) -> Art.Plaat:
	const R := 25
	var img := _vel(R * 2 + 1, R * 2 + 1)
	var h := TAU * (int(p.get("beeld", 0)) + 0.5) / 12.0
	for i in range(-3, 13): img.set_pixel(R + roundi(sin(h) * i), R - roundi(cos(h) * i), Palet.ROOD[2])
	return _midden(img, R)

## Het luikje in de wijzerplaat, onder het midden (hoger is op een tablet niet in beeld): 0 dicht, 1 open, 2 de koekoek komt eruit, 3 hij roept. Voetpunt = het midden van de klok.
static func koekoek(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _vel(11, 10)
	img.fill(Palet.HOUT[4])
	_vul(img, 1, 1, 9, 8, Palet.HOUT[1] if k == 0 else Color("#59413F"))
	if k == 0:
		_vul(img, 5, 1, 1, 8, Palet.HOUT[4])
		for x in [3, 7]: img.set_pixel(x, 5, Palet.ROOD[2])
		return _schuin(img, 4.0, -2)
	var luik := _vel(3, 10)
	luik.fill(Palet.HOUT[4])
	_vul(luik, 1, 1, 1, 8, Palet.HOUT[1])
	var lijst: Array = [[_schuin(img, 4.0, -2), 0, 0], [_schuin(luik, 5.5, -2), 0, 1], [_schuin(luik, -1.5, -2), 0, 1]]
	if k >= 2:
		var b := {"b": Palet.BLAUW[2], "B": Palet.BLAUW[4], "l": Palet.BLAUW[1], "x": OOG, "y": Palet.GEEL[3], "w": WIT[0], "n": Palet.ROOD[3]}
		b["Y"] = Palet.GEEL[4]
		var vogel := ["......B.B......", ".....BbbB......", "....llbbbb.....", "...llbbbbbb....", "...lbbbwxbb....", "B..bbbbwxbbyyy.", "BB.bbbbbbbbyyYY", "BBBbbbbbwwb....", ".BBbbbbwwwb....", "..BBbbwwwww....", "...BBbwwww.....", ".....BBBB......"] if k == 2 else ["......B.B......", ".....BbbB...yy.", "....llbbbb.yyy.", "...llbbbbbyyy..", "...lbbbwxbnn...", "B..bbbbwxbnnn..", "BB.bbbbbbbbyyy.", "BBBbbbbbwwb.yYY", ".BBbbbbwwwb....", "..BBbbwwwww....", "...BBbwwww.....", ".....BBBB......"]
		lijst.append([_rand(Teken.vel(vogel, b, 0, 0)), -8 if k == 2 else -6, 3])
	return _samen(lijst)

## Een klein raam in het dak van de toren. Voetpunt = midden onder.
static func dakraam(_p := {}) -> Art.Plaat:
	var img := _vel(17, 14)
	img.fill(WIT[0])
	_vul(img, 2, 2, 13, 12, Palet.BLAUW[1])
	for i in 5: _vul(img, 3 + i, 10 - i, 2, 1, Palet.BLAUW[0])
	_vul(img, 8, 2, 1, 12, WIT[1])
	_vul(img, 2, 8, 13, 1, WIT[1])
	var v: Array = []
	for z in range(-6, 6):
		var y := 14 + int(3.5 - absf(z + 0.5) * 0.6)
		for x in range(-8, 2): Vorm.bx(v, x, y, z, 1, 1, 1, LEI[2] if x < 1 else LEI[4])
	return _samen([[_schuin(img, 4, 14), 0, 0], [Art.bak(v), 0, 0]])

# ------------------------------------------------------------------ het klapbord

const BB := 74                   ## de platte maat van het bord
const BH := 62
const RIJEN := 5
const VAKKEN := [[4, 15], [20, 36], [57, 13]]          ## elke rij heeft drie plankjes: de tijd, waarheen, en welk spoor

## Het grote bord: elk plankje kan omklappen. stand: wit, drie (drie plankjes in potlood), vol. klap 1 tot 3: de plankjes klappen, vis 0 tot 2: er komt een vis langs.
static func klapbord(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "wit")
	var klap := int(p.get("klap", 0))
	var vis := int(p.get("vis", -1))
	var img := _vel(BB, BH)
	_vul(img, 0, 0, BB, BH, LEI[5])
	_vul(img, 1, 1, BB - 2, BH - 2, LEI[4])
	_vul(img, 1, 1, BB - 2, 1, LEI[2])
	_vul(img, 3, 3, BB - 6, BH - 6, INKT)
	for r in RIJEN:
		for k in 3:
			var x: int = VAKKEN[k][0]
			var b: int = VAKKEN[k][1]
			var y := 4 + r * 11
			var t := posmod(k * 2 + r * 2 + klap * 2, 6) if klap > 0 else 9
			if t < 3:                                                       # half omgeklapt: je ziet de onderkant
				_vul(img, x, y + 1 + t, b, 9 - t * 2, [LEI[1], LEI[2], LEI[3]][t])
				_vul(img, x, y + 5, b, 1, INKT)
				continue
			_vul(img, x, y, b, 10, WIT[0])
			_vul(img, x, y + 5, b, 5, WIT[1])
			_vul(img, x, y + 5, b, 1, WIT[4])
			for q in [x, x + b - 1]: img.set_pixel(q, y + 5, INKT)
	if stand == "vol" and klap == 0: _vol(img)
	if stand == "drie" and klap == 0:
		for q in [["HALF", 23, 14, -1], ["KWART", 26, 26, 1], ["UUR", 22, 37, -1]]:
			var b: int = q[0].length() * 4 + (11 if q[0] == "KWART" else 9)
			for i in b:
				var s: int = q[3] * (i * 3 / b - 1)
				_vul(img, q[1] + i, q[2] + s, 1, 11, Palet.HOUT[1] if i in [0, b - 1] else Palet.PLEISTER[1])
				img.set_pixel(q[1] + i, q[2] + s, Palet.PLEISTER[0])
				img.set_pixel(q[1] + i, q[2] + s + 10, Palet.HOUT[2])
			_tekst(img, q[0], q[1] + 5, q[2] + 3, POTLOOD)
			for i in [2, b - 3]: img.set_pixel(q[1] + i, q[2] + 1 + q[3] * (i * 3 / b - 1), Palet.ROOD[2])
	if vis >= 0:
		var v := Teken.vel(["....oo......", "...oooo...o.", ".oooyyooooo.", "oxooyyooooo.", "ooooyyoooOO.", ".oooooooO.O.", "...OOO....O."], {"o": Palet.HERFST[2], "O": Palet.HERFST[3], "y": Palet.GEEL[1], "x": OOG})
		for q in VAKKEN:
			_vul(img, q[0], 26, q[1], 10, Palet.BLAUW[1])
			_vul(img, q[0], 33, q[1], 3, Palet.BLAUW[2])
		img.blend_rect(v.img, Rect2i(0, 0, 12, 7), Vector2i([55, 32, 6][vis], 27))
	var v: Array = []
	for z in [-17, 15]: Vorm.bx(v, 0, 0, z, 2, 8, 3, LEI[4])
	Vorm.bx(v, 0, 6, -19, 3, BH / 2, BB / 2, LEI[4])
	Vorm.bx(v, 0, 6 + BH / 2, -20, 4, 2, BB / 2 + 2, WIT[0])
	return _samen([[Art.bak(v), 0, 0], [_schuin(img, 18.5, 6 + BH / 2, 2.5), 0, 0]])

static func _vol(img: Image) -> void:
	_tekst(img, "VIER UUR", 23, 6, LEI[5])
	_tekst(img, "4", 10, 6, Palet.ROOD[3])
	var hart := Teken.vel(["rr.rr", "rrrrr", ".rrr.", "..r.."], {"r": Palet.ROZE[3]})
	img.blend_rect(hart.img, Rect2i(0, 0, 5, 4), Vector2i(61, 7))
	for r in range(1, RIJEN):
		var y := 6 + r * 11
		_tekst(img, str(r + 4), 10, y, LEI[4])
		var x := 23
		for w in [[9, 6, 12], [14, 9], [5, 12, 8], [12, 11]][r - 1]:
			_vul(img, x, y + 1, w, 2, LEI[3])
			x += w + 3
		_vul(img, 61, y + 1, 5, 2, [Palet.MINT[3], Palet.GEEL[3], Palet.BLAUW[3], Palet.ROZE[3]][r - 1])

## Het rekje met losse plankjes en het potlood van Komma. vol: ze zijn beschreven.
static func plankjes(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -3, 0, -7, 7, 1, 14, Palet.HOUT[3])
	for z in [-7, 6]: Vorm.bx(v, -3, 1, z, 7, 5, 1, Palet.HOUT[3])
	Vorm.bx(v, 3, 1, -7, 1, 2, 14, Palet.HOUT[2])
	for i in 4:
		Vorm.bx(v, 2 - i * 2, 1, -5 + i % 2, 1, 8 + i, 10, WIT[0] if i % 2 == 0 else WIT[1])
		Vorm.verf(v, 2 - i * 2, 2 - i * 2, 8 + i, 8 + i, -9, 9, WIT[0])
	if p.get("vol", false):
		for q in [[6, -3, 6], [4, -3, 4]]: Vorm.bx(v, 2, q[0], q[1], 1, 1, q[2], POTLOOD)
	Vorm.tak(v, Vector3(5, 0, 6), Vector3(5, 9, 9), 0.5, Palet.GEEL[2])
	Vorm.bx(v, 5, 9, 9, 1, 1, 1, Palet.ROZE[2])
	Vorm.bx(v, 5, 0, 6, 1, 1, 1, INKT)
	return v

# ------------------------------------------------------------------ het doek en de bank

## Het witte doek tussen de palen, 4 beeldjes (het waait een beetje). vol: er staat weer tekst op. Voetpunt: de voet van de rechter paal.
static func doek(p := {}) -> Art.Plaat:
	const B := 36
	const H := 30
	var k := int(p.get("beeld", 0))
	var img := _vel(B, H + 4)
	for x in B:
		var g := sin(x / 5.5 + k * TAU / 4.0)
		var zak := roundi(sin(x / float(B - 1) * PI) * 2.0)
		var onder := H - 3 + roundi(g)
		for y in range(zak, onder + zak):
			var c: Color = WIT[0]
			var plooi := sin(x / 5.5 + k * TAU / 4.0 + y * 0.05)
			if plooi < -0.55: c = WIT[1]
			if plooi < -0.88 and y > 5: c = WIT[2]
			if y == zak or y >= onder + zak - 2: c = LEI[3 if y == onder + zak - 1 or x % 6 < 3 else 1]
			img.set_pixel(x, y, c)
	if p.get("vol", false):
		for q in [[5, 7, 8], [15, 7, 5], [22, 7, 9], [6, 12, 5], [13, 12, 11], [26, 12, 4]]: _vul(img, q[0], q[1], q[2], 2, LEI[4])
		var hart := Teken.vel(["rr.rr", "rrrrr", ".rrr.", "..r.."], {"r": Palet.ROZE[3]})
		for x in [9, 16, 23]: img.blend_rect(hart.img, Rect2i(0, 0, 5, 4), Vector2i(x, 18))
	for q in [0, B - 1]: _vul(img, q, 0, 1, 3, INKT)
	return _schuin(img, B / 4.0, 30.5)

## Een lange bank met zijn rug naar de muur. muziek: er zitten drie kleine muzikanten op (3 beeldjes): een egel met een trommel, een eend met een toeter en een kikker.
static func bank(p := {}) -> Art.Plaat:
	var v: Array = []
	for z in [-11, 9]:
		Vorm.bx(v, 1, 0, z, 2, 6, 2, LEI[5])
		Vorm.bx(v, -4, 0, z, 2, 14, 2, LEI[5])
	for x in [-2, 1]: Vorm.bx(v, x, 6, -13, 2, 1, 26, Palet.HOUT[2])
	Vorm.bx(v, 4, 6, -13, 1, 1, 26, Palet.HOUT[3])
	for y in [9, 12]: Vorm.bx(v, -3, y, -13, 1, 2, 26, Palet.HOUT[2 if y == 9 else 1])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if p.get("muziek", false):
		var k := int(p.get("beeld", 0))
		for i in 3: lijst.append([_muzikant(i, k), 0, 0])
	return _samen(lijst)

const EGEL := ["....SSSS......", "..SSsSsSSS....", ".SsSsSsSsSS...", ".SSsSsSsssss..", "SsSsSsSshhhss.", "SSsSsSshhxhhx.", "SsSsSsShhhhhhn", "SSsSsSshhphhh.", ".SsSsSmmmhhh..", ".SSsSmmmmmhh..", "..SSsmmmmm....", "...hh..hh....."]
const EEND := ["....gGg....", "...ggggg...", "...gxggx...", "...gGoooo..", "...wwooo...", "..aaaaaa...", ".abaaaaaa..", ".abbwaaaaw.", ".aabbwaaww.", "..aaaaaaw..", "...oo.oo..."]
const KIKKER := ["..gg...gg..", ".gwxg.gwxg.", ".gggggggGg.", ".ggggggggg.", ".gkkkkkkgg.", "..ggllllg..", ".Ggllllllg.", "GgGllllgGgG", ".gg.GG.gg.."]
const KIKKER_ZINGT := ["..gg...gg..", ".gwxg.gwxg.", ".gggggggGg.", ".gkkkkkkgg.", ".gkrrrrkgg.", "..kkkkkkg..", ".Ggllllllg.", "GgGllllgGgG", ".gg.GG.gg.."]
static func _muzikant(i: int, k: int) -> Art.Plaat:
	var wip: int = 1 if (k + i) % 3 == 1 else 0
	if i == 0:
		var e := Teken.vel(EGEL, {"S": Color("#7E6A62"), "s": Color("#A68E7E"), "h": Color("#F6DFC4"), "x": OOG, "n": OOG, "p": Palet.ROZE[2], "m": Palet.MINT[2]}, 0, 0)
		var t := Teken.vel(["..eY....Ye..", ".wwwwwwwwww.", "wwwwwwwwwwww", "rrwwwwwwwwrr", "ryrryrryrryr", "rryrryrryrrr", ".rryrryrryr."] if k != 1 else [".Ye......eY.", ".wwwwwwwwww.", "wwwwwwwwwwww", "rrwwwwwwwwrr", "ryrryrryrryr", "rryrryrryrrr", ".rryrryrryr."], {"r": Palet.ROOD[2], "y": Palet.GEEL[1], "e": Palet.HOUT[3], "Y": Palet.GEEL[2]}, 0, 0)
		return _rand(_samen([[e, -27, -13 - wip], [t, -17, -4]]))
	if i == 1:
		var d := Teken.vel(EEND, {"g": Palet.MINT[4], "G": Palet.MINT[3], "x": OOG, "o": Palet.HERFST[2], "w": WIT[0], "a": Palet.AARDE[2], "b": Palet.BLAUW[3]}, 0, 0)
		var t := Teken.vel(["....y", "oooyy", "yyyyy", "...yy", "....y"] if k != 2 else ["....yy", "oooyyy", "yyyyyy", "yyyyyy", "...yyy", "....yy"], {"y": Palet.GEEL[2], "o": Palet.GEEL[1]}, 0, 0)
		return _rand(_samen([[d, -7, -21 - wip], [t, 2, -19 - wip]]))
	var q := {"g": Palet.GRAS[3], "G": Palet.GRAS[4], "x": OOG, "w": WIT[0], "k": Palet.GRAS[6], "l": Palet.GRAS[0], "r": Palet.ROZE[3]}
	return _rand(_samen([[Teken.vel(KIKKER if k == 0 else KIKKER_ZINGT, q, 0, 0), 12, -28 - wip]]))

## Een donkere rand om een klein tekeningetje, zoals alles op een plek die heeft.
static func _rand(pl: Art.Plaat) -> Art.Plaat:
	var b := pl.img.get_width() + 2
	var h := pl.img.get_height() + 2
	var img := _vel(b, h)
	img.blit_rect(pl.img, Rect2i(0, 0, b - 2, h - 2), Vector2i(1, 1))
	var bron: Image = img.duplicate()
	for y in h:
		for x in b:
			if bron.get_pixel(x, y).a > 0.5: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var a := x + q.x
				var c := y + q.y
				if a < 0 or c < 0 or a >= b or c >= h or bron.get_pixel(a, c).a < 0.5: continue
				var k := bron.get_pixel(a, c)
				img.set_pixel(x, y, Color(k.r * 0.60, k.g * 0.55, k.b * 0.62))
				break
	return Art.Plaat.new(img, pl.dx - 1, pl.dy - 1)

# ------------------------------------------------------------------ op het perron

## De muur van koffers, zo hoog als Tinus. kaart: op elke koffer zit een kaartje. Het bovenste is een eigen ding (koffertje).
static func koffers(p := {}) -> Array:
	var v: Array = []
	for q in [[-14, 0, -7, 15, 9, 13, Palet.HOUT, Palet.GEEL], [2, 0, -6, 12, 13, 12, Palet.MINT, WIT], [-12, 9, -6, 13, 8, 11, Palet.ROOD, Palet.GEEL], [2, 13, -5, 11, 7, 10, Palet.LILA, WIT], [-11, 17, -5, 11, 6, 9, Palet.BLAUW, WIT]]:
		_koffer(v, q[0], q[1], q[2], q[3], q[4], q[5], q[6], q[7], p.get("kaart", false))
	return v

## Het bovenste koffertje. 0 ligt, 1 staat op pootjes, 2 en 3 lopen. Voetpunt: het midden van de onderkant.
static func koffertje(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var y := 0 if k == 0 else 3
	if k > 0:
		for q in [[-4, -3, 0], [3, -3, 1], [-4, 2, 1], [3, 2, 0]]:
			var til: int = 1 if k > 1 and q[2] == k % 2 else 0
			Vorm.bx(v, q[0], til, q[1], 1, 3, 1, Palet.HERFST[2])
			Vorm.bx(v, q[0], til, q[1], 2, 1, 2, Palet.HERFST[3])
	_koffer(v, -5, y, -4, 10, 6, 8, Palet.ROZE, Palet.GEEL, p.get("kaart", false))
	if k > 0:
		for z in [-3, 1]:
			Vorm.bx(v, 5, y + 2, z, 1, 3, 2, WIT[0])
			Vorm.bx(v, 6, y + 2 + (1 if k == 3 else 0), z, 1, 2, 1, OOG)
	return v

static func _koffer(v: Array, x: int, y: int, z: int, b: int, h: int, d: int, rij: Array, band: Array, kaart: bool) -> void:
	Oud._koffer(v, x, y, z, b, h, d, rij, band)
	if not kaart: return
	Vorm.bx(v, x + b, y + 1, z + d / 2 - 2, 1, 4, 5, WIT[0])
	Vorm.bx(v, x + b, y + 3, z + d / 2 - 1, 1, 1, 3, LEI[4])
	Vorm.bx(v, x + b, y + 1, z + d / 2 - 1, 1, 1, 2, LEI[3])

## Een houten bord op een paal, dat naar +x kijkt. soort: "perron" of "tunnel"; kras: de eerste regel is weg, er staat alleen een krasje.
static func bord(p := {}) -> Art.Plaat:
	var groot: bool = p.get("soort", "perron") == "perron"
	var v: Array = []
	var b := 14 if groot else 13
	var h := 11 if groot else 10
	var y0 := 11 if groot else 9
	Vorm.cil(v, 0, 0, 0, 2.6, 1, Palet.STEEN[3])
	Vorm.bx(v, -1, 1, -1, 2, y0 + h, 2, Palet.HOUT[4])
	Vorm.bx(v, 1, y0, -b / 2, 1, h, b, Palet.HOUT[3])
	Vorm.bx(v, 1, y0 + h, -b / 2 - 1, 2, 1, b + 2, LEI[3] if groot else Palet.HOUT[2])
	if groot: Vorm.bx(v, 0, y0 + h + 1, -b / 2 + 1, 2, 1, b - 2, LEI[4])
	var img := _vel(b * 2 - 4, h * 2 - 4)
	img.fill(WIT[0])
	_vul(img, 0, h * 2 - 5, b * 2 - 4, 1, WIT[2])
	var onder := h * 2 - 10
	for q in [[2, 5], [9, 7], [18, 4]] if groot else [[2, 7], [11, 4], [17, 3]]: _vul(img, q[0], onder, q[1], 2, LEI[4])
	if p.get("kras", false):
		for q in Afl6.KRAS["groot"]: img.set_pixel(5 + q[0], 3 + q[1], WIT[3])
	else: for q in [[2, 7], [11, 3], [16, 6]] if groot else [[2, 4], [8, 6], [16, 4]]: _vul(img, q[0], 4, q[1], 2, LEI[4])
	return _samen([[Art.bak(v), 0, 0], [_schuin(img, b / 2.0 - 1.0, y0 + h - 1, 1.5), 0, 0]])

## Drie vlaggetjes, een bij elke kuil; 4 beeldjes. plekken: [[x, z], ...] vanaf het voetpunt.
static func vlaggetjes(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var i := 0
	for q: Array in p.plekken:
		Vorm.bx(v, q[0], 0, q[1], 1, 13, 1, Palet.HOUT[3])
		for a in 7:
			var g := roundi(sin((a + k * 2 + i) * 0.8) * 0.9) if a > 1 else 0
			Vorm.bx(v, q[0] + 1 + a, 8 + g + a / 3, q[1], 1, 5 - a * 2 / 3, 1, Palet.ROOD[2] if a < 6 else Palet.ROOD[3])
		i += 1
	return v

## Het ronde hoopje tussen de vierkante kuilen: van iemand anders.
static func hoopje(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 0, 0, 6.4, 4.6, 6.4, Palet.AARDE[2], {"ymin": 0})
	Vorm.spikkel(v, 0, [Palet.AARDE[1], Palet.AARDE[3]], 0.4, 5)
	Vorm.ell(v, 0, 4.4, 0, 2.2, 0.9, 2.2, Color("#59413F"))
	return v

## De wissel met twee lege pijlen: links of rechts? 0 staat, 1 de hendel half, 2 de hendel om en de pijlen naar boven: rechtdoor.
static func wissel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var pijl := func(om: float) -> Image:
		var img := _vel(27, 27)
		for y in 27:
			for x in 27:
				var q := (Vector2(x, y) - Vector2(13, 13)).rotated(-om)
				var half := 4.6 if q.x < 5.0 else (12.6 - q.x) * 0.95
				if q.x < -6.0 or q.x > 12.0 or absf(q.y) > half: continue
				img.set_pixel(x, y, LEI[5] if absf(q.y) > half - 1.2 or q.x < -5.0 else WIT[0])
		return img
	var hoek: Array = [[0.0, PI], [-PI / 4, -PI * 3 / 4], [-PI / 2, -PI / 2]][k]
	var lijst: Array = [[Art.bak(_wisselvorm(p)), 0, 0]]
	if k < 2: lijst.append([_schuin(pijl.call(hoek[1]), 9.5, 24), 0, 0])
	lijst.append([_schuin(pijl.call(hoek[0]), 3.5 if k < 2 else 6.5, 24 if k < 2 else 27), 1, 0])
	return _samen(lijst)

static func _wisselvorm(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -4, 0, -4, 8, 2, 8, Palet.STEEN[3])
	Vorm.bx(v, -3, 2, -3, 6, 3, 6, Palet.BLAUW[4])
	Vorm.bx(v, -3, 5, -3, 6, 1, 6, Palet.BLAUW[3])
	Vorm.bx(v, -1, 6, -1, 2, 14, 2, WIT[1])
	var h: float = [-5, 0, 5][k]
	Vorm.tak(v, Vector3(3, 5, 1), Vector3(3, 12, 1 - h), 0.5, Palet.STEEN[4])
	Vorm.ell(v, 3, 13, 1 - h, 1.7, 1.7, 1.7, Palet.ROOD[2])
	return v

## De bak met tulpen: witte bak, paarse rand. 0 staan, 1 wiegen, 2 er steekt een ui boven uit, 3 de ui kijkt.
static func tulpen(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -16, 0, -5, 32, 6, 10, WIT[1])
	Vorm.bx(v, -17, 5, -6, 34, 2, 12, WIT[0])
	Vorm.verf(v, -16, 16, 2, 3, 4, 4, LEI[2])
	Vorm.verf(v, 15, 15, 2, 3, -5, 4, LEI[2])
	Vorm.bx(v, -15, 6, -4, 30, 1, 8, Palet.AARDE[3])
	for i in 7:
		var x := -13 + i * 4
		var z: int = [-1, 1, -1, 1, -1, 1, -1][i]
		if i == 3 and k >= 2:
			Vorm.tak(v, Vector3(x, 7, z), Vector3(x, 22, z), 0.0, Palet.GRAS[4])
			Vorm.ell(v, x, 25, z, 4.0, 3.8, 4.0, Palet.HERFST[1], {"e": 2.2})
			Vorm.ell(v, x, 28.6, z, 1.7, 2.4, 1.7, Palet.HERFST[1], {"e": 2.0})
			for q in v: if q["y"] > 20 and posmod(int(q["x"]) - int(q["z"]), 3) == 0 and q["k"] == Palet.HERFST[1]: q["k"] = Palet.HERFST[2]
			Vorm.bx(v, x, 31, z, 1, 3, 1, Palet.GRAS[3])
			Vorm.bx(v, x + 1, 33, z, 1, 2, 1, Palet.GRAS[2])
			if k == 3: for e in [-1, 2]: Vorm.bx(v, x + e, 25, z + 4, 1, 2, 1, OOG)
			continue
		var h: int = 10 + (i % 2)
		var kl: Array = [Palet.ROOD, Palet.ROZE, Palet.GEEL][i % 3]
		var top := Vector3(x + (1 if k == 1 else 0), 7 + h, z)
		Vorm.tak(v, Vector3(x, 7, z), top, 0.0, Palet.GRAS[4])
		Vorm.tak(v, Vector3(x, 7, z), Vector3(x - 2, 11, z), 0.0, Palet.GRAS[3])
		Vorm.tak(v, Vector3(x, 7, z), Vector3(x + 2, 11, z + 1), 0.0, Palet.GRAS[2])
		Vorm.ell(v, top.x, top.y + 1.5, top.z, 1.9, 2.7, 1.9, kl[2], {"e": 2.8})
		for q in [[-1, -1], [1, 1], [-1, 1], [1, -1]]: Vorm.bx(v, top.x + q[0], roundi(top.y + 3.4), top.z + q[1], 1, 2, 1, kl[1])
	return v

## Het einde van het zijspoor: een rood met wit blok.
static func stootblok(_p := {}) -> Array:
	var v: Array = []
	for x in [-7, 5]: Vorm.bx(v, x, 0, -4, 2, 9, 5, Palet.STEEN[3])
	for x in range(-9, 9): Vorm.bx(v, x, 6, 1, 1, 5, 2, Palet.ROOD[2] if posmod(x, 6) < 3 else WIT[0])
	return v

## Een hoekje van jouw wagon: mintgroen, met een geel lampje. De achterkant kijkt naar +z.
static func jouw_wagon(p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.MINT
	for y in range(3, 34):
		var c: Color = m[3] if y < 14 else (Palet.GEEL[2] if y == 14 else WIT[0])
		for x in range(-9, 10): v.append({"x": x, "y": y, "z": 0, "k": c if x % 4 else (m[4] if y < 14 else WIT[1])})
		for z in range(-30, 0): v.append({"x": 9, "y": y, "z": z, "k": c})
	for x in range(-5, 5): for y in range(18, 29): v.append({"x": x, "y": y, "z": 1, "k": WIT[2] if x in [-5, 4] or y in [18, 28] or x == 0 else (Palet.LICHT if p.get("nacht", false) else Palet.BLAUW[1])})
	for x in range(-11, 12):
		var y := 34 + int(3.4 - absf(x) * 0.28)
		for z in range(-30, 4): Vorm.bx(v, x, y - 1, z, 1, 2, 1, m[1] if absi(x) < 10 and z < 3 else m[2])
	Vorm.bx(v, -8, 1, -2, 16, 2, 2, INKT)
	for x in [-6, 4]: Vorm.bx(v, x, 3, 1, 3, 2, 2, Palet.GEEL[2])
	return v

## Rijpe aren, helemaal vooraan in een hoek van het beeld.
static func koren_voor(p := {}) -> Art.Plaat:
	const K := [Color("#FBE7A6"), Color("#F5D27C"), Color("#E9BA60"), Color("#D49C4F"), Color("#B97F48")]
	var b: int = p.get("b", 44)
	var img := _vel(b + 12, 50)
	for i in b / 3:
		var x0 := 4.0 + i * 3.0
		var h: float = (18.0 + 14.0 * Ruis.punt(i, 2, 6)) * (1.0 - 0.55 * absf(i * 3.0 / b - float(p.get("top", 0.2))))
		var buig: float = (Ruis.punt(i, 5, 6) - 0.4) * 7.0
		for j in int(h):
			var x := roundi(x0 + buig * pow(j / h, 2.0))
			if j < h - 9.0: img.set_pixel(x, 49 - j, K[3] if i % 2 else K[4])
			else:
				var dik := 1 if j > h - 2.0 or j < h - 8.0 else 2
				for q in range(-dik + 1, dik + 1): img.set_pixel(clampi(x + q, 0, b + 11), 49 - j, K[4] if q == -dik + 1 and dik > 1 else K[(j + q) % 3 / 1 if (j + q) % 3 < 2 else 2])
	return _rand(Art.Plaat.new(img, 0, -49))

# ------------------------------------------------------------------ treinen

const LOCJE := [
	".......KK......bbbb.", "......KKKK....b...b.", ".......KK..yy.b.w.b.", ".......KK..yy.b...b.", "..rrrrrrrrrrrrrrrrr.", ".KrrRrrrRrrrrrrrrrr.", "KKrrrrrrrrrrrrrrrrr.", ".KRRRRRRRRRRRRRRRRR.", "..kk..kk...kkk.kkk..", ".kyyk.kyk.kyyykyyyk.", "..kk..kk...kkk.kkk.."]
## De kleine loc van Rem, heel ver weg. rook 0 tot 2: pufjes; vraag: het pluimpje is een vraagteken.
static func locje(p := {}) -> Art.Plaat:
	var nevel := Color("#DDEBF2")
	var eigen := {"K": INKT.lerp(nevel, 0.2), "k": INKT.lerp(nevel, 0.25), "b": WIT[2], "r": Palet.ROOD[2].lerp(nevel, 0.14), "R": Palet.ROOD[3].lerp(nevel, 0.14), "y": Palet.GEEL[2], "w": Palet.BLAUW[1]}
	var l: Array = [[Teken.vel(LOCJE, eigen, -10, -10), 0, 0]]
	var r := int(p.get("rook", 0))
	var w := {"w": Color("#FFFFFF"), "s": Color("#E4E6F0")}
	if p.get("vraag", false): l.append([Teken.vel([".wwww.", "wwsswww", "ws..sww", "....www", "...www.", "..wws..", "..ws...", ".......", "..www..", "..wws.."], w, 0, 0), -6, -23])
	else:
		l.append([Teken.vel([".ww.", "wwww", "swws"], w, 0, 0), -4 + [0, 1, 2][r], -14 - [0, 2, 4][r]])
		l.append([Teken.vel([".www..", "wwwwww", "wwwwws", ".ssss."], w, 0, 0), -1 + [0, 2, 3][r], -20 - [0, 1, 3][r]])
	return _samen(l)

## De loc van plekken/station, een kwart omgedraaid: neus naar rechts. 0 staat, 1 Rem zwaait.
static func loco(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = Vorm.draai(Oud._locovorm({}))
	var kl := {"b": Palet.BLAUW[3], "B": Palet.BLAUW[5], "c": Palet.BLAUW[2], "y": Palet.GEEL[2], "w": WIT[0], "W": WIT[2], "d": INKT, "n": OOG, "s": Palet.STEEN[4], "p": Palet.ROZE[1]}
	var das := ["....ccccccc....", "..cbbbbybbbbb..", "..bbbbyyybbbb..", ".BBBBBBBBBBBBB.", ".swdddwwwdddws.", ".swdddwwwdddws.", ".swdwnwwwnwdws.", ".swdnnwwwnndws.", ".sWddwwwwwddWs.", "..sWwwnnnwwWs..", "..sWwwwnwwwWs..", "...sWwwwwwWs..."]
	var l: Array = [[Art.bak(v), 0, 0], [Teken.vel(das, kl, -7, 0), -38, -51]]
	if k == 1: l.append([Teken.vel(["..sws", ".swww", ".swwW", "..sWs", ".bbb.", "bbb..", "bb..."], kl, 0, 0), -30, -45])
	return _samen(l)

## De wagon met de giraf, ook een kwart omgedraaid. van: wat verder naar links zit (x) is nog in de tunnel.
static func wagon(p := {}) -> Array:
	var v: Array = Vorm.draai(Oud.wagon(p))
	var van: int = p.get("van", -99)
	if int(p.get("beeld", 0)) in [2, 3]:                       # de giraf blijft wat lager: op een tablet is de bovenrand niet in beeld
		var over: Array = []
		for q: Dictionary in v:
			if q["y"] >= 27 and not q["k"] in Palet.MINT:
				if q["y"] < 32: continue
				q = q.merged({"y": q["y"] - 5}, true)
			over.append(q)
		v = over
	return v.filter(func(q: Dictionary) -> bool: return q["x"] >= van)
