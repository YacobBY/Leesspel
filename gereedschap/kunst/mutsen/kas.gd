# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het tweede toneel van het spel met de mutsen: je staat IN de kas van Knol (plekken/kas), voor de glazen achterwand. Alles van buiten en van glas zit in
## een plaat, 270 x 344; onder de stenen voet is hij open, daar ligt de vloer die met de bedden meeschuift. Rij 400 is de onderkant van het toneel.
## De bol is dezelfde als die van de kas, hoger en van dichterbij: zijn maten staan hieronder, en in spel/schermen/mutsen/tuin_kas.gd nog een keer.
## Wat achter het glas beweegt (de stroman) of van kleur wisselt (de boom) is het verschil tussen twee keer bakken: glans en spijlen kloppen dan vanzelf.
##   kas        binnen sneeuwt het, buiten is het droog en bruin          kas_winter   na het rijm: binnen groen, buiten sneeuw (Jaar.nu = "winter")
const Glas := preload("res://plekken/kas/glas.gd")
const Stof := preload("res://plekken/kas/texturen.gd")
const Verf := preload("res://erbij/kleur.gd")
const Lagen := preload("res://mutsen/lagen.gd")

const NUL := 400                          ## rij van de plaat waar y = 0 van het toneel ligt
const HOOG := 344
const MX := 135.0
const MY := NUL - 66.0
const RX := 137.0
const RY := 46.0
const WAND := 62.0
const KROON := NUL - 310.0
const HOEKEN := [0.0, 17.0, 38.0, 62.5, 90.0, 117.5, 142.0, 163.0, 180.0]
const IJZER := [Color("#E2F6EA"), Color("#C2E8D6"), Color("#9DD5BF"), Color("#7ABCA6"), Color("#5D9E8D"), Color("#4B7F77")]
const STROMAN := Vector2i(50, 306)        ## zijn voeten, in de plaat
const BOOM := Vector2i(196, 284)

var boom := ""                            ## "" = geen; anders zijn kleur
var stroman := -1                         ## welk beeld; -1 = hij is er niet

# ------------------------------------------------------------------ de maten van de bol

static func vloer_y(x: float) -> float: return MY - sqrt(maxf(0.0, 1.0 - pow((x - MX) / RX, 2))) * RY
static func dak_y(x: float) -> float:
	var q := absf(x - MX) / RX
	return minf(MY - WAND - (MY - WAND - KROON) * sqrt(maxf(0.0, 1.0 - q * q)), vloer_y(x) - WAND)
static func wand(hoek: float, y: float) -> Vector2:
	var t := deg_to_rad(hoek)
	return Vector2(MX + RX * cos(t), MY - RY * sin(t) - y)
static func koepel(hoek: float, f: float) -> Vector2:
	var t := deg_to_rad(hoek)
	var a := f * PI / 2.0
	return Vector2(MX + RX * cos(t) * cos(a), MY - WAND - (MY - WAND - KROON) * sin(a) - RY * sin(t) * pow(cos(a), 2.2))

# ------------------------------------------------------------------ de plaat

func _A() -> bool: return Jaar.nu != "winter"

static func plaat(boom_ := "", stroman_ := -1) -> Image:
	var v = load("res://mutsen/kas.gd").new()
	v.id = "kas"
	v.map = "res://plekken/kas"
	v.zaad = 4
	v.boom = boom_
	v.stroman = stroman_
	v.bouw()
	var img: Image = v.maak_af()
	for x in 270: for y in range(int(vloer_y(x)) + 4, HOOG): img.set_pixel(x, y, Color(0, 0, 0, 0))
	return img

func bouw() -> void:
	maat(270, HOOG, Vector2i(135, 302))
	if _A(): lucht([Color("#B4BFCC"), Color("#C0C9D3"), Color("#CCD3D9"), Color("#D8DBDC"), Color("#E3E0DA"), Color("#EBE3D4")], 270)
	else: lucht("winter", 270)
	for q: Array in [[52, 96, 44, 3], [214, 128, 52, 8], [118, 56, 38, 5]]: _wolk(q[0], q[1], q[2], q[3])
	grond("eigen/land", 258)
	na_grond(_buiten)
	na_grond(_glas)

func _verf(x: int, y: int, k: Color, t := 1.0) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	punt(x, y, k, t)
	_laag[y * b + x] = MUUR

## Een vlakke wolk in de kleuren van de lucht zelf: het weer is grijs, hij mag niet opvallen.
func _wolk(x: int, y: int, breed: int, z: int) -> void:
	for i in 5:
		var m := Vector2(x + (i - 2) * breed / 4.5, y - 3.0 * sin((i + 0.5) / 5.0 * PI) - 2.0 * Ruis.punt(i, 1, z))
		var r := Vector2(breed * (0.17 + 0.05 * sin((i + 0.5) / 5.0 * PI)), 5.5 + 3.0 * sin((i + 0.5) / 5.0 * PI))
		for py in range(int(m.y - r.y), mini(int(m.y + r.y), y + 1)): for px in range(int(m.x - r.x), int(m.x + r.x) + 1):
			if ((Vector2(px, py) - m) / r).length() < 1.0: _verf(px, py, Color("#E4E8EA") if _A() else Color("#F7FAFD"))

func _buiten() -> void:
	var ver: Array = [Color("#C9B9A0"), Color("#BBA98F"), Color("#AC9A84")] if _A() else [Color("#EFF3F9"), Color("#DDE6F1"), Color("#CBD7E8")]
	var bij: Array = [Color("#C2A071"), Color("#B08C62"), Color("#9C7A58"), Color("#86684F")] if _A() else [Color("#FFFFFF"), Color("#F1F5FB"), Color("#E0E8F3"), Color("#C9D5E7")]
	for x in b:
		var y1 := 236.0 - 15.0 * sin((x + 34) / 270.0 * PI * 1.25) - 2.0 * sin(x / 17.0)
		for y in range(int(y1), 276): _verf(x, y, ver[clampi(int((y - y1) / 9.0 + Ruis.vlek(x, y * 2, 9.0, 4) * 1.4 - 0.4), 0, 2)])
	_neer("molen", 87, 229)
	for x in b:
		var y1 := 254.0 - 12.0 * sin((x - 60) / 270.0 * PI * 1.1) + 1.5 * sin(x / 11.0)
		for y in range(int(y1), 290): _verf(x, y, bij[clampi(int((y - y1) / 9.0 + Ruis.vlek(x, y * 2, 7.0, 8) * 1.8 - 0.5), 0, 3)])
	if boom != "":
		var q := _plaat("boom", {})
		_plak(q.img if not _A() else _blad(q.img, boom), BOOM.x + q.dx, BOOM.y + q.dy, VERTE)
	if stroman >= 0: _neer("stroman_heel", STROMAN.x, STROMAN.y)

func _neer(naam: String, px: int, py: int) -> void:
	var q := _heel(stroman) if naam == "stroman_heel" else _plaat(naam, {})
	_plak(q.img, px + q.dx, py + q.dy, VERTE)

## De stroman van de kas. Die is daar al bijgesneden op de rand van zijn eigen ruit; hij staat hier hoger tegen het glas, dus dat stuk mist niemand.
func _heel(k: int) -> Art.Plaat: return _plaat("stroman", {"beeld": k})

## Het blad in de kleur die het kind koos: elke pixel uit de rij van kleur.gd, op zijn eigen helderheid. Hout is bruin en blijft bruin.
static func _blad(img: Image, kleur: String) -> Image:
	var masker: Image = img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.5 and (c.s < 0.12 or c.v < 0.56): masker.set_pixel(x, y, Color(0, 0, 0, 0))
	return Verf.verf(img, masker, kleur)

# ------------------------------------------------------------------ het glas

func _spijl(punten: Array, dik: float) -> void:
	Glas.lijn(punten, dik + 1.6, func(x: int, y: int, _d: float) -> void: _verf(x, y, IJZER[5]))
	Glas.lijn(punten, dik, func(x: int, y: int, d: float) -> void: _verf(x, y, IJZER[1 if d < -0.2 else (2 if d < 0.4 else 3)]))

func _boog(hoek: float, tot := 0.985) -> Array:
	return range(33).map(func(i: int) -> Vector2: return koepel(hoek, tot * i / 32.0))
func _ring(f: float) -> Array:
	return range(61).map(func(i: int) -> Vector2: return koepel(180.0 * i / 60.0, f))

func _glas() -> void:
	for x in b:
		var d := dak_y(x)
		for y in range(maxi(0, int(d)), int(vloer_y(x))):
			var s := posmod(x * 2 + y * 3 / 2, 190)
			var t := 0.12
			if s < 18 or s in range(25, 31): t = 0.42 if (x + y) % 2 == 0 or s < 12 else 0.24
			t += 0.16 * clampf(1.0 - (y - d) / 26.0, 0.0, 1.0)
			punt(x, y, Color("#E6F6FA"), t)
	for x in b:                                                     # de stenen voet
		var v := int(vloer_y(x))
		for q in 10: _verf(x, v - q, Palet.STEEN[1 if q > 7 else (2 if (x + (q / 4) * 5) % 13 else 3)])
		var hoop := 2.0 + 5.0 * Ruis.vlek(x, 3, 13.0, 6)
		if _A(): for q in int(hoop) + 3: _verf(x, v + 3 - q, Palet.SNEEUW[0 if q > 1 else 2])
		else: for q in int(hoop * 1.6) + 1: _verf(x, v - 10 - q, Palet.SNEEUW[1], 0.9)
	for i in HOEKEN.size() - 1: _spijl(_boog((HOEKEN[i] + HOEKEN[i + 1]) / 2.0, 0.62), 1.0)
	for f: float in [0.30, 0.62]: _spijl(_ring(f), 1.6)
	_spijl(_ring(0.0), 3.4)
	for hk: float in HOEKEN: _spijl([wand(hk, 0), wand(hk, WAND)] + _boog(hk), 3.4)
	if not _A():
		for x in range(40, 231):
			var n := (1.0 - absf(x - 135) / 96.0) * 5.0 + 2.4 * Ruis.vlek(x, 5, 9.0, 5)
			for j in int(n): _verf(x, int(dak_y(x)) - 1 - j, Palet.SNEEUW[0 if j else 2])
	_kroon()
	Glas.lijn(snoer(), 1.2, func(x: int, y: int, _d: float) -> void: _verf(x, y, Color("#5F6F70")))
	var i := 0
	for q: Vector2i in lampen():
		_verf(q.x, q.y + 1, Color("#5F6F70"))
		_verf(q.x + 1, q.y + 1, Color("#5F6F70"))
		_peer(func(x: int, y: int, k: Color) -> void: _verf(q.x + x, q.y + y, k), LAMP[i % 4], false)
		i += 1

func _kroon() -> void:
	var y0 := int(KROON)
	for y in range(y0 - 11, y0 + 5): for x in range(118, 153):
		var d := Vector2((x - 135) / 14.0, (y - y0 - 1) / 4.0).length()
		if d < 1.0: _verf(x, y, IJZER[1 if y < y0 else 3])
		elif d < 1.18: _verf(x, y, IJZER[5])
		var e := Vector2(x - 135, y - y0 + 7).length()
		if e < 4.6: _verf(x, y, Palet.GEEL[1 if x > 135 and y < y0 - 7 else 3] if e < 3.6 else Palet.GEEL[5])

# ------------------------------------------------------------------ de lampjes langs de rand van het dak

const LAMP := [Color("#F7A9BD"), Color("#FFD46A"), Color("#8CC4EE"), Color("#9BDDBE")]

static func snoer() -> Array:
	var uit := []
	for i in HOEKEN.size() - 1:
		var q := wand(HOEKEN[i], WAND)
		var r := wand(HOEKEN[i + 1], WAND)
		for j in 12: uit.append(q.lerp(r, j / 12.0) + Vector2(0, sin(j / 12.0 * PI) * (4.0 + q.distance_to(r) * 0.15)))
	return uit + [wand(180.0, WAND)]

static func lampen() -> Array:
	var pt := snoer()
	return range(9, pt.size() - 6, 6).map(func(i: int) -> Vector2i: return Vector2i(pt[i].round()))

## Een peertje onder (0, 0).
static func _peer(zet_: Callable, c: Color, aan: bool) -> void:
	for d: Array in [[0, 2], [1, 2], [-1, 3], [0, 3], [1, 3], [2, 3], [-1, 4], [0, 4], [1, 4], [2, 4], [0, 5], [1, 5]]:
		var k: Color = c if d[0] in [0, 1] else c.darkened(0.15)
		if aan: k = Palet.LICHT if d[0] in [0, 1] else Palet.LICHT_D
		elif d == [1, 3]: k = Color("#FFFDF6")
		zet_.call(d[0], d[1], k)

static func _aan(k: int) -> Art.Plaat:
	var img := Image.create_empty(31, 31, false, Image.FORMAT_RGBA8)
	for y in 31: for x in 31:
		var d := Vector2(x - 15.5, y - 15.5).length()
		var t := ceilf((1.0 - d / 15.0) * 4.0 + (0.4 if (x + y) % 2 else 0.0)) / 4.0
		if t > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D.lerp(LAMP[k], 0.45), minf(0.55, t * 0.42)))
	_peer(func(x: int, y: int, c: Color) -> void: img.set_pixel(15 + x, 11 + y, c), LAMP[k], true)
	return Art.Plaat.new(img, -15, -11)

# ------------------------------------------------------------------ de vloer

const BREED := 288                        ## 9 tegels van 32; zo sluit hij op zichzelf aan
## Het tegelpad en de aarde van de kas; onder een dun pak sneeuw, na het rijm zonder.
static func vloer() -> Image:
	var img := Image.create_empty(BREED, 160, false, Image.FORMAT_RGBA8)
	var winter := Jaar.nu == "winter"
	for y in 160: for x in BREED:
		var p := Vector2i(floori((y + x / 2.0) / 2.0), floori((y - x / 2.0) / 2.0))
		var r := Lagen._om(x, y, BREED, 160, 30.0, 12)
		var tegel := absf(y - 62.0 + 7.0 * sin(x / float(BREED) * TAU)) + 9.0 * Lagen._om(x, y, BREED, 160, 7.0, 5) < 52.0 or r < 0.4
		var c: Color = _tegel(p) if tegel else Stof._aarde(p, 6)
		if not winter:
			var rand := r + (0.02 if (x + y) % 2 else 0.0)
			if rand > 0.50: c = Palet.SNEEUW[0 if rand > 0.62 else 1 if rand > 0.55 else 2]
			elif rand > 0.475: c = Palet.SNEEUW[3]
			else: c = c.lerp(Color("#CAD3E6"), 0.42)
		img.set_pixel(x, y, c)
	return img

## Een tegel als in de kas, met een kleur die na 288 px opzij en 160 omlaag dezelfde is.
static func _tegel(p: Vector2i) -> Color:
	var a := posmod(p.x, 8)
	var c := posmod(p.y, 8)
	if a == 0 or c == 0: return Color("#B9A793")
	var m := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
	var t: Color = [Color("#EFE4D2"), Color("#E7D9C6"), Color("#F3EADB"), Color("#DFD2C4")][int(Ruis.punt(posmod(m.x - m.y, 18), posmod(m.x + m.y, 20), 3) * 3.99)]
	return t.lerp(Color.WHITE, 0.3) if a == 1 or c == 1 else t

# ------------------------------------------------------------------ alles

## Alleen de pixels die anders zijn; het voetpunt is een punt van het toneel.
static func _verschil(was: Image, nu_: Image, voet: Vector2i) -> Art.Plaat:
	var r := Rect2i()
	var uit := Image.create_empty(was.get_width(), was.get_height(), false, Image.FORMAT_RGBA8)
	for y in was.get_height(): for x in was.get_width():
		var c := nu_.get_pixel(x, y)
		if c == was.get_pixel(x, y): continue
		uit.set_pixel(x, y, c)
		r = Rect2i(x, y, 1, 1) if not r.has_area() else r.merge(Rect2i(x, y, 1, 1))
	return Art.Plaat.new(uit.get_region(r), r.position.x - voet.x, r.position.y - voet.y)

static func bak(uit: String) -> void:
	var los := {}
	for jaar_: String in ["", "winter"]:
		var na := "_winter" if jaar_ != "" else ""
		Jaar.zet(jaar_, "res://plekken/kas", true)
		var kaal := plaat("" if na == "" else "goud")
		Teken.bewaar(kaal, uit + "/mutsen_kas%s.png" % na)
		Teken.bewaar(vloer(), uit + "/mutsen_kasvloer%s.png" % na)
		if na == "": for k: String in ["goud", "rood", "roze"]: los["boom/" + k] = _verschil(kaal, plaat(k), BOOM)
		for k in 3: los["stroman%s/%d" % [na, k]] = _verschil(kaal, plaat("" if na == "" else "goud", k), STROMAN)
		var v = load("res://mutsen/kas.gd").new()
		v.id = "kas"
		v.map = "res://plekken/kas"
		for k in 3: los["gieter%s/%d" % [na, k]] = v._plaat("gieter", {"beeld": k})
		for k in 2: los["tent%s/%d" % [na, k]] = v._plaat("tent", {"beeld": k})
		for k in 3: los["potten%s/%d" % [na, k]] = v._plaat("potten", {"beeld": k})
		los["ton" + na] = v._plaat("ton", {})
	Jaar.zet("", "")
	for k in 4: los["lamp/%d" % k] = _aan(k)
	var at := Teken.atlas(los, 512)
	Teken.bewaar(at[0], uit + "/mutsen_kaslos.png")
	load("res://kern/bak.gd")._schrijf(uit + "/mutsen_kaslos.json", {"platen": at[1], "lampen": lampen().map(func(q: Vector2i) -> Array: return [q.x, q.y - NUL])})
