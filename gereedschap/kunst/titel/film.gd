# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat alleen in de film van het begin en op het speelplekje te zien is: de grote reistas waar Komma in zit, de paal van de slinger,
## paardenbloemen, pollen gras die buigen in de wind, en de klavertjes die laten zien hoe wakker Komma's oren zijn.
## Komt in spel/schermen/intro/beeld/film.png + .json. Alles in kunstpixels; het voetpunt ligt middenonder.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Vorm := preload("res://kern/vorm.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")

const LEER := [Color("#FBD98C"), Color("#EDB55C"), Color("#DB9A48"), Color("#C07F40"), Color("#97603C"), Color("#744A38")]
const VLAG := [Palet.ROZE, Palet.GEEL, Palet.MINT, Palet.BLAUW, Palet.LILA]
const WAAIT := 6                       ## standen van een vlaggetje: van slap (0) tot strak in de wind
const BUIGT := 5                       ## zoveel standen heeft een pol gras: van recht (0) tot plat in de wind

static func platen() -> Dictionary:
	var uit := {"tas/achter": tas_achter(), "tas/voor": tas_voor(), "paal": paal(), "paaltje": paaltje()}
	for k in 3: uit["bloem#%d" % k] = bloem(k)
	for k in 2:
		uit["pluisje#%d" % k] = Teken.vel([["w.w.w", ".www.", "..W..", "..e.."], [".w.w.", "w.w.w", ".www.", "..W..", "..e.."]][k])
		uit["klaver#%d" % k] = klaver(k == 1)
	for s in 3:
		for k in BUIGT: uit["pol%d#%d" % [s, k]] = pol(s, k)
	for k in VLAG.size():
		for s in WAAIT: uit["vlag%d#%d" % [k, s]] = vlag(VLAG[k], s)
	for k in LAKEN.size():
		for s in LAKEN_STAND.size(): uit["laken%d#%d" % [k, s]] = laken(k, s)
	for s in SOORT.size():
		for k in STANDEN + 2: uit["doek%d#%d" % [s, k]] = doek(s, k)
	return uit

static func _neer(t: Penseel, dx: int, dy: int, omlijn := true) -> Art.Plaat:
	return Art.Plaat.new(t.klaar(omlijn), dx, dy)

# ------------------------------------------------------------------ de tas: twee lagen, daar past Komma tussen

static func tas_achter() -> Art.Plaat:
	var t := Penseel.new(38, 29)
	t.slinger([[6, 9], [2.6, 13], [2.4, 20], [6, 25]], 2.0, LEER.slice(2))            # de schouderband
	t.ov(19, 8, 14.6, 4.7, LEER, {"toon": 2})
	t.ov(19, 8.5, 12.4, 3.2, [Color("#5F473D"), Color("#523C3A"), Color("#46343A")], {"toon": 1, "lijn": false, "glad": true})
	return _neer(t, -19, -26)

static func tas_voor() -> Art.Plaat:
	var t := Penseel.new(38, 29)
	var rand: Array = []
	for i in 13:                                                                     # de voorste rand van de opening zakt wat door
		var a := PI * i / 12.0
		rand.append([19 - cos(a) * 15.0, 8.0 + sin(a) * 4.6])
	t.vh(rand + [[35.2, 17], [34, 22], [30, 25.6], [24, 27], [14, 27], [8, 25.6], [4, 22], [2.8, 17]], LEER, {"toon": 2})
	t.verf(Rect2i(2, 18, 34, 10), func(x: int, y: int, k: Color):                    # onderin iets donkerder: de tas is bol
		var diep := (y - 19) + absf(x + 0.5 - 19) * 0.22
		return LEER[3] if k == LEER[2] and (diep > 7.0 or (diep > 6.0 and (x + y) % 2 == 0)) else k)
	for i in 14:                                                                     # een lichte bies langs de rand
		var a := PI * (i + 0.5) / 14.0
		t.stip([[int(19 - cos(a) * 14.2), int(9.6 + sin(a) * 4.6)]], LEER[0])
	t.bk(11, 15, 27, 25, LEER, {"rond": 3, "toon": 1})                               # een vak met een klep, en een hartje erop
	t.vh([[10, 14], [28, 14], [28, 17], [19, 21.5], [10, 17]], LEER, {"toon": 3})
	t.bk(18, 18, 20, 21, Palet.GEEL, {"toon": 1, "glad": true})
	t.zet(29, 18, ["r.r", "rrr", ".r."])
	return _neer(t, -19, -26)

# ------------------------------------------------------------------ de paal van de slinger, en een paaltje voor een touw

static func paal() -> Art.Plaat:
	var v: Array = []
	for y in 31: Vorm.bx(v, 0, y, 0, 1, 1, 1, [Palet.WITHOUT[0], Palet.ROZE[2]][((y + 1) / 4) % 2])
	Vorm.bx(v, 0, 0, 0, 1, 2, 1, Palet.HOUT[4])
	Vorm.ell(v, 0, 32, 0, 1.3, 1.3, 1.3, Palet.GEEL[2])
	return Art.bak(v)

static func paaltje() -> Art.Plaat:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 4, 1, Palet.HOUT[2])
	Vorm.bx(v, 0, 3, 0, 1, 1, 1, Palet.HOUT[0])
	return Art.bak(v)

## Een vlaggetje van de slinger; het hangt met zijn bovenrand aan het touw.
static func vlag(rij: Array, stand: int) -> Art.Plaat:
	var t := Penseel.new(24, 16)
	var uit: float = [0.0, 2.5, 4.5, 6.5, 8.0, 9.5][stand]
	var diep: float = [12.0, 11.6, 10.6, 9.2, 7.4, 6.0][stand]
	var smal := 0.8 if stand == 0 else 0.0                         # slap: de stof zakt wat in
	t.vh([[1 + smal, 1], [11 - smal, 1], [8.2 + uit * 0.45, 1 + diep * 0.45], [6 + uit, 1 + diep], [3.6 + uit * 0.35, 1 + diep * 0.5]], rij, {"toon": 2})
	t.verf(Rect2i(0, 0, 24, 3), func(_x: int, y: int, k: Color): return rij[0] if y == 1 else k)
	return _neer(t, -6, -1)

# ------------------------------------------------------------------ de was bij de molen

const LAKEN := [[13, 12, Palet.WITHOUT, Palet.MINT[2]], [9, 10, [Color("#FBE08F"), Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4], Palet.GEEL[5]], Palet.GEEL[0]], [13, 12, [Palet.BLAUW[1], Palet.BLAUW[2], Palet.BLAUW[3], Palet.BLAUW[4]], Palet.WITHOUT[0]]]     ## breed, hoog, kleuren, streep
## [hoek, hoe hard het golft, fase]: 0 hangt slap; 1 .. 4 een zuchtje; 5 .. 10 het waait; 11 .. 13 omgeslagen over de lijn. Hoek 0 = recht omlaag, 3,1 = omhoog.
const LAKEN_STAND := [[0.0, 0.0, 0.0], [0.24, 0.14, 0.0], [0.24, 0.14, 1.57], [0.24, 0.14, 3.14], [0.24, 0.14, 4.71],
	[0.62, 0.30, 0.0], [0.62, 0.30, 1.05], [0.62, 0.30, 2.09], [0.62, 0.30, 3.14], [0.62, 0.30, 4.19], [0.62, 0.30, 5.24], [1.35, 0.25, 1.0], [2.1, 0.15, 2.0], [2.85, 0.08, 0.0]]

static func laken(soort: int, stand: int) -> Art.Plaat:
	var g: Array = LAKEN[soort]
	var s: Array = LAKEN_STAND[stand]
	var img := Image.create_empty(34, 36, false, Image.FORMAT_RGBA8)
	var o := Vector2(3, 17)
	for i2 in g[0] * 4:
		var i: float = i2 / 4.0
		var golf := sin(s[2] - i * 0.55)
		for r2 in g[1] * 4:
			var r: float = r2 / 4.0
			var hoek: float = s[0] + s[1] * golf * (0.4 + 0.6 * r / g[1])
			var p := o + Vector2(i + sin(hoek) * 0.85 * r, cos(hoek) * r + 0.12 * i)          # de lijn loopt een beetje af
			var k: Color = g[2][1 if golf * signf(s[1]) < -0.3 or (stand == 0 and int(i) % 5 == 3) else 0]
			if r >= g[1] - 4.0 and r < g[1] - 2.0: k = g[3]
			if p.x >= 1 and p.y >= 1 and p.x < 33 and p.y < 35: img.set_pixel(int(p.x), int(p.y), k)
	var uit := img.duplicate()
	for y in range(1, 35):
		for x in range(1, 33):
			if img.get_pixel(x, y).a > 0.0: continue
			for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if img.get_pixel(x + q.x, y + q.y).a > 0.0:
					uit.set_pixel(x, y, (g[2][3] as Color).lerp(Color("#5B4A55"), 0.35))
					break
	var rand: Rect2i = uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(rand), rand.position.x - int(o.x), rand.position.y - int(o.y))

# ------------------------------------------------------------------ paardenbloem: 0 vol pluis, 1 half weg, 2 kaal

static func bloem(k: int) -> Art.Plaat:
	var t := Penseel.new(23, 34)
	var blad: Array = Palet.LOOF.slice(1)
	t.vh([[11, 32], [3, 27], [1, 29], [4, 31], [6, 33]], blad)
	t.vh([[11, 32], [19, 26], [22, 28], [18, 31], [15, 33]], blad)
	t.vh([[11, 32], [7, 24], [5, 25], [8, 31]], blad, {"toon": 1})
	t.slinger([[11, 32], [10.4, 24], [11.5, 13]], 1.7, Palet.WEI.slice(1), {"toon": 2})
	var hart := Vector2(11.5, 10.0)
	if k < 2:
		var pluis: Array = [Color("#FFFFFF"), Color("#F4F1F6"), Color("#DDD8E6"), Color("#C2BBD2")]
		t.ov(hart.x, hart.y, 8.3, 8.3, pluis, {"bol": true, "toon": 1})
		t.verf(Rect2i(0, 0, 23, 20), func(x: int, y: int, c: Color):
			if not c in pluis: return c
			var q := Vector2(x + 0.5, y + 0.5) - hart
			if k == 1 and q.x * 0.8 - q.y * 0.6 > 0.6 and q.length() > 2.2: return null            # de wind nam de ene kant al mee
			if q.length() > 6.6 and (x + y) % 2 == 0: return null                                          # een rafelige rand van pluisjes
			var hoek := fposmod(q.angle() / TAU * 11.0, 1.0)
			if q.length() < 6.8 and q.length() > 2.0: return pluis[2] if hoek < 0.36 else pluis[0]                 # steeltjes vanuit het hart
			return c)
		t.stip([[11, 10], [11, 9], [12, 10], [10, 10], [11, 11]], Color("#C9B79A"))
		t.stip([[11, 10]], Color("#A58D72"))
	else:
		t.ov(hart.x, hart.y + 1.5, 2.7, 2.3, Palet.WEI, {"toon": 1})
		t.stip([[10, 10], [12, 10], [11, 12]], Palet.HERFST[4])
	return _neer(t, -11, -32)

# ------------------------------------------------------------------ gras dat buigt

## `soort` 0 kort, 1 lang, 2 met een bloem; `buigt` 0 .. BUIGT - 1.
static func pol(soort: int, buigt: int) -> Art.Plaat:
	var img := Image.create_empty(25, 19, false, Image.FORMAT_RGBA8)
	var halmen: Array = [[-4, 7, 0.7], [-2, 9, 0.9], [0, 8, 1.0], [2, 10, 1.1], [4, 6, 0.8]] if soort != 1 else [[-5, 9, 0.8], [-3, 13, 1.0], [-1, 11, 0.9], [1, 15, 1.2], [3, 12, 1.0], [5, 8, 0.8]]
	for i in halmen.size():
		var h: Array = halmen[i]
		var uit: float = (float(h[0]) * 0.55) + buigt * h[2] * (1.5 if soort == 1 else 1.0)
		var hoog: float = h[1] - buigt * buigt * 0.22
		for j in ceili(hoog * 1.5):
			var t := j / (hoog * 1.5)
			var x := 10 + int(roundf(h[0] + uit * t * t))
			var y := 17 - int(roundf(hoog * t))
			var k: Color = Palet.GRAS[4 if t < 0.35 else 3 if t < 0.7 else 0 if i % 2 else 1]
			img.set_pixel(clampi(x, 0, 24), clampi(y + absi(i - 2) / 2 - 1, 0, 18), k)
			if t < 0.5 and i % 2: img.set_pixel(clampi(x + 1, 0, 24), clampi(y, 0, 18), Palet.GRAS[4 if t < 0.25 else 3])
		if soort == 2 and i in [1, 3]:
			var top := Vector2i(10 + int(roundf(h[0] + uit)), 17 - int(roundf(hoog)))
			var rij: Array = Palet.ROOD if i == 1 else Palet.GEEL
			for q: Array in [[0, 0, 2], [-1, 0, 1], [1, 0, 1], [0, -1, 0], [-1, -1, 1], [1, -1, 0], [0, 1, 2]]:
				img.set_pixel(clampi(top.x + q[0], 0, 24), clampi(top.y + q[1], 0, 18), rij[q[2] + 1])
	return Art.Plaat.new(img, -10, -17)

# ------------------------------------------------------------------ een klavertje vier, leeg of vol

static func klaver(vol: bool) -> Art.Plaat:
	var t := Penseel.new(15, 16)
	var rij: Array = Palet.LOOF.slice(1) if vol else [Color("#FFFAF0"), Color("#F3EADD"), Color("#E6DACB"), Color("#D9C9B8")]
	t.slinger([[7.5, 8], [8.5, 11], [7, 15]], 1.6, rij, {"toon": 3})
	for q in [[4.6, 4.6], [10.4, 4.6], [4.6, 9.4], [10.4, 9.4]]: t.ov(q[0], q[1], 3.2, 3.0, rij, {"toon": 1})
	for q in [[4, 4], [10, 4], [4, 9], [10, 9]]: t.stip([[q[0], q[1]]], rij[0])
	return _neer(t, -7, -16)

# ------------------------------------------------------------------ vliegers (schermen/einde/vlieger.gd beweegt ze)

const STANDEN := 13                    ## van helemaal links tot helemaal rechts gekanteld; daarna nog twee: plat in het gras, neus links en neus rechts
const KANTEL := 0.72                   ## rad, het verst
const RUIT := ["ef937f", "ffe9a0", "8dbce4", "9dd5bf"]        ## links boven, rechts boven, rechts onder, links onder
const HOEK := [Vector2(0, -16), Vector2(12, -4), Vector2(0, 17), Vector2(-12, -4)]
## 0 een ruit met een lach, 1 een zwaluw, 2 een vis. Elk doek is een stel bolle vormen over elkaar.
const SOORT := [[HOEK],
	[[Vector2(0, -15), Vector2(20, 9), Vector2(0, 3)], [Vector2(0, -15), Vector2(0, 3), Vector2(-20, 9)], [Vector2(0, -15), Vector2(4, 3), Vector2(0, 14), Vector2(-4, 3)]],
	[[Vector2(-4, -17), Vector2(4, -17), Vector2(10, -10), Vector2(11, -1), Vector2(6, 7), Vector2(2, 11), Vector2(-2, 11), Vector2(-6, 7), Vector2(-11, -1), Vector2(-10, -10)],
		[Vector2(0, 7), Vector2(9, 18), Vector2(0, 15)], [Vector2(0, 7), Vector2(0, 15), Vector2(-9, 18)]]]

static func doek(soort: int, nr: int) -> Art.Plaat:
	var plat := nr >= STANDEN
	var hoek: float = (nr / float(STANDEN - 1) * 2.0 - 1.0) * KANTEL if not plat else (1.95 if nr > STANDEN else -1.95)
	var img := Image.create_empty(45, 45, false, Image.FORMAT_RGBA8)
	for y in 45:
		for x in 45:
			var q := Vector2(x, y) - Vector2(22, 22)
			if plat: q.y /= 0.58                                       # we kijken er schuin op
			var k = _stof(q.rotated(-hoek), soort, 0.6 if plat else 1.0)
			if k != null: img.set_pixel(x, y, k if not plat else Color(k).lerp(Color("8f7fa6"), 0.10))
	if plat:                                                           # een dun randje schaduw in het gras
		for y in range(43, 0, -1):
			for x in 45:
				if img.get_pixel(x, y).a == 0.0 and img.get_pixel(x, y - 1).a == 1.0: img.set_pixel(x, y, Palet.GRAS[6])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 22, r.position.y - 22)

## De kleur van het doek op een punt, of null daarbuiten. `dik`: hoe dik de rand is.
static func _stof(p: Vector2, soort: int, dik: float) -> Variant:
	var rand := -99.0
	for v: Array in SOORT[soort]:
		var r := 99.0
		var om := 0.0
		for i in v.size(): om += (v[i] as Vector2).cross(v[(i + 1) % v.size()])
		for i in v.size():
			var a: Vector2 = v[i]
			var n: Vector2 = (v[(i + 1) % v.size()] - a).orthogonal().normalized() * signf(om)
			r = minf(r, -(p - a).dot(n))
		rand = maxf(rand, r)
	if rand < -0.4: return null
	var k: Color
	var stok := absf(p.x) < 0.6
	match soort:
		0:
			k = Color(RUIT[(0 if p.x < 0.0 else 1) if p.y < -4.0 else (3 if p.x < 0.0 else 2)])
			stok = stok or absf(p.y + 4.0) < 0.6
		1:
			var baan := (absf(p.x) * 0.72 + (p.y + 15.0) * 0.5) / 5.6
			k = [Palet.LILA[2], Palet.ROZE[1], Palet.GEEL[1], Palet.MINT[2]][clampi(int(baan), 0, 3)]
			if absf(p.x) < 4.0 and p.y > 2.0: k = Palet.LILA[2]
		_:
			k = Palet.BLAUW[2] if p.y > 7.0 or posmod(floori((p.y + 17.0) / 4.5), 2) == 0 else Palet.MINT[0]
			stok = false
	if rand < dik and not (stok and rand > 0.2): return Color("6b5876")
	if stok: k = Color("fffaf0")
	elif rand < 2.0: k = k.lerp(Color.WHITE, 0.4)
	match soort:
		0:
			for oog: float in [-4.0, 4.0]:
				if absf(p.x - oog) < 1.1 and absf(p.y + 1.0) < 1.6: k = Color("4b3f52")
			if absf(p.length() - 4.6) < 0.7 and p.y > 2.4: k = Color("4b3f52")
		1:
			for oog: float in [-3.4, 3.4]:
				if absf(p.x - oog) < 1.0 and absf(p.y + 3.5) < 1.5: k = Color("4b3f52")
		2:
			for oog: float in [-4.6, 4.6]:
				var af := (p - Vector2(oog, -8.6)).length()
				if af < 3.1: k = Color("fffdf6") if af > 1.6 else Color("4b3f52")
			if absf(p.x) < 2.4 and absf(p.y + 2.6 + absf(p.x) * 0.4) < 0.75: k = Palet.ROOD[3]
	return k
