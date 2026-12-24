# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de viersprong: de hoogste paal en de palen eromheen (elke pijl is een plank die elke kant op kan draaien), de kraai, het koren
## met de hamster, de mijlpaal, het lage bord, het touw over de weg naar zee, en ver weg de molen en de vuurtoren.
## `beeld` kiest het beeldje. Een paal wordt getekend met zijn voet op (0, 0), in pixels.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Tex := preload("res://plekken/viersprong/texturen.gd")
const Oud := preload("res://erbij/_modellen.gd")
const Zes := preload("res://erbij6/_modellen.gd")
const OOG := Color("#4A3F47")
const LEVEND := ["kraai", "mijlpaal", "pijl_op", "vlinder"]

## verweerd hout, van licht naar donker
const G := [Color("#DCD3CC"), Color("#C3B8B4"), Color("#A79B9C"), Color("#8A7E86"), Color("#6E6471")]
## de pijlen: wit in het licht, lila in de schaduw
const W := [Color("#FFFFFF"), Color("#FFFDF6"), Color("#F3EEEE"), Color("#DDD8E6"), Color("#BFB9D0")]
const INKT := [Color("#7A5B45"), Color("#527EB2"), Color("#BE5555"), Color("#5D9E8D"), Color("#806EAB")]

static func tabel() -> Dictionary:
	return {"paal": paal, "palen": palen, "woorden": woorden, "kraai": kraai, "koren": koren, "golf": golf, "pol": pol, "mijlpaal": mijlpaal, "pijl_op": pijl_op,
		"pijl_plat": pijl_plat, "bord": bord, "zeeweg": zeeweg, "molen": molen, "vuurtoren": vuurtoren, "wilgen": wilgen, "vlinder": vlinder,
		"hoopje": Oud.hoopje, "niets": Oud.niets, "stenen": Zes.stenen, "kiezels": Zes.kiezels, "zuil": Zes.zuil,
		"deegje": func(p := {}) -> Art.Plaat: return load("res://erbij6/bakkerij.gd").deegje(p)}

# ------------------------------------------------------------------ hulpjes

static func _vel(x0: int, y0: int, x1: int, y1: int) -> Penseel:
	var t := Penseel.new(x1 - x0, y1 - y0)
	t.schuif = Vector2(-x0, -y0)
	return t

static func _af(t: Penseel, omlijn := true) -> Art.Plaat:
	return _snij(t.klaar(omlijn), -int(t.schuif.x), -int(t.schuif.y))

## Haalt de lege randen eraf.
static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

static func _halmen(t: Penseel, lijst: Array, waai := 0) -> void:
	var zet := func(x: int, y: int, c: Color) -> void: t._stip(x, y, c)
	for q: Array in lijst: Tex.halm(zet, q[0], q[1], q[2], q[3], q[4] + waai)

## Een pol koren om de voet van een paal: halmen in een ovaal, van achter naar voren.
static func _bos(t: Penseel, m: Vector2, rx: float, ry: float, zaad: int, waai := 0, h := 16) -> void:
	var lijst: Array = []
	var y := -ry
	var rij := 0
	while y <= ry:
		var half := rx * sqrt(maxf(0.0, 1.0 - y * y / (ry * ry)))
		var x := -half + (2.0 if rij % 2 else 0.0)
		while x <= half:
			var n := Ruis.heel(int(x) + 90, int(y) + 50, zaad)
			lijst.append([int(m.x + x), int(m.y + y), h + n % 5 - 2, [-1, 0, 0, 1][n % 4], 1 + n / 7 % 3])
			x += 4.0
		y += 3.0
		rij += 1
	var zet := func(x: int, yy: int, c: Color) -> void: t._stip(x, yy, c)
	for q: Array in lijst: Tex.halm(zet, q[0], q[1], q[2], q[3], q[4] + waai, 0, 6)      # alleen de bovenste helft: de voet staat tussen het andere koren

# ------------------------------------------------------------------ een pijl

## Een plank met een punt, vast aan een paal in a. draai: graden rond de paal (0 = naar rechts, 90 = naar je toe, 180 = naar links); wijs: graden omhoog;
## lang: van de paal tot de punt; half: halve hoogte. o.tekst = echte letters, o.woord = streepjes, o.kap = zonder kop (een plank).
static func pijl(t: Penseel, a: Vector2, draai: float, lang: float, half: float, o := {}) -> void:
	var g := deg_to_rad(draai)
	var d := Vector2(cos(g), 0.5 * sin(g))
	var wijs := deg_to_rad(o.get("wijs", 0.0))
	var langs := d * cos(wijs) + Vector2(0, -1) * sin(wijs)
	var op := Vector2(0, -1) * cos(wijs) - d * sin(wijs)
	if o.has("langs"):
		langs = o.langs
		op = o.op
	var n := Vector2(-sin(g), 0.5 * cos(g))
	if n.y < 0.0 or (n.y < 0.05 and n.x < 0.0): n = -n
	var staart := lang * float(o.get("staart", 0.30))
	var eind := lang - half * 1.25
	var vorm: Array = [[-staart, half], [eind, half], [eind, half + 1.8], [lang, 0], [eind, -half - 1.8], [eind, -half], [-staart, -half], [-staart + half * 0.7, 0]]
	var toon: int = o.get("toon", 0)
	var licht := 1 if n.x > -0.45 else 2
	var dik := n * 1.5
	var pt := func(schuif: Vector2) -> Array: return vorm.map(func(q): var r: Vector2 = a + schuif + langs * q[0] + op * q[1]; return [r.x, r.y])
	if absf(cos(g)) < 0.8 and not o.has("langs"): t.vh(pt.call(-dik), G, {"toon": 2, "glad": true})
	else: t.vh(pt.call(dik + Vector2(0, 1.6)), G, {"toon": 1, "glad": true})           # de dikte van de plank, van onderen
	t.vh(pt.call(dik), W, {"toon": clampi(licht + toon + int(o.get("dof", 0)), 1, 3)})
	if not o.has("langs") and not o.has("groot"):                                   # de spijker
		var s := a + dik
		t.stip([[int(s.x), int(s.y)]], G[2])
	if o.get("woord", false) and absf(cos(g)) > 0.42: _streepjes(t, a + dik, langs, op, -staart + half * 0.7 + 2.0, eind, half, o.get("nr", 0))
	if o.has("tekst"): _tekst(t, a + dik, langs, o.tekst)

static func _streepjes(t: Penseel, a: Vector2, langs: Vector2, op: Vector2, van: float, tot: float, half: float, nr: int) -> void:
	var k: Color = INKT[[0, 1, 0, 2, 0, 3, 0, 4][nr % 8]]
	var rijen: Array = [0.0] if half < 3.4 else [half * 0.42, -half * 0.42]
	for r in rijen.size():
		var u := van
		var stuk := 0
		while u < tot - (3.0 if r == 1 else 0.0):
			var l := 3 + Ruis.heel(nr, stuk + r * 5, 4) % 4
			for i in l:
				if u + i >= tot - 1.0: break
				var q: Vector2 = a + langs * (u + i) + op * float(rijen[r])
				t._stip(int(floor(q.x)), int(floor(q.y)), k)
			u += l + 1.6
			stuk += 1

const LETTER := {"m": [".....", ".....", "xxxx.", "x.x.x", "x.x.x", "x.x.x", "x.x.x"], "o": ["....", "....", ".xx.", "x..x", "x..x", "x..x", ".xx."], "l": ["x", "x", "x", "x", "x", "x", "x"],
	"e": ["....", "....", ".xx.", "x..x", "xxxx", "x...", ".xxx"], "n": ["....", "....", "xxx.", "x..x", "x..x", "x..x", "x..x"], "b": ["x...", "x...", "xxx.", "x..x", "x..x", "x..x", "xxx."],
	"k": ["x...", "x...", "x..x", "x.x.", "xx..", "x.x.", "x..x"]}

static func _tekst(t: Penseel, a: Vector2, langs: Vector2, tekst: String) -> void:
	var hel := langs.y / langs.x
	var breed := -1
	for c in tekst: breed += LETTER[c][2].length() + 1
	var m := a.x + langs.x * 13.0                             # het midden van het woord ligt op de plank, niet op de punt
	var x := m - breed / 2.0
	for c in tekst:
		var l: Array = LETTER[c]
		for i in l[2].length():
			for j in 7:
				if l[j][i] == "x": t._stip(int(round(x + i)), int(round(a.y + (x + i - a.x) * hel)) - 4 + j, INKT[0])
		x += l[2].length() + 1

# ------------------------------------------------------------------ de palen

## Een scheve paal van (0, 0) omhoog; geeft een functie die zegt waar hij op hoogte h is.
static func _stam(t: Penseel, voet: Vector2, hoog: float, scheef: float, dik: float, zaad: int) -> Callable:
	var waar := func(h: float) -> Vector2: return voet + Vector2(scheef * h / hoog + sin(h / hoog * 3.0) * scheef * 0.25, -h)
	var l: Array = []
	var r: Array = []
	for i in 9:
		var h := hoog * i / 8.0
		var q: Vector2 = waar.call(h)
		var half := dik * (0.56 - 0.13 * i / 8.0)
		l.append([q.x - half, q.y])
		r.push_front([q.x + half, q.y])
	t.vh(l + r, G, {"toon": 2})
	var x0 := int(voet.x + t.schuif.x + minf(0.0, scheef) - dik) 
	t.verf(Rect2i(x0, int(voet.y + t.schuif.y - hoog) - 1, int(absf(scheef) + dik * 2) + 2, int(hoog) + 3), func(x: int, y: int, c: Color) -> Color:
		if c in [G[1], G[2], G[3]]:                                    # nerf
			var s := Ruis.punt(x, y / 7, zaad)
			if s < 0.22: return G[mini(4, G.find(c) + 1)]
			if s > 0.90: return G[maxi(0, G.find(c) - 1)]
		return c)
	return waar

## De pijlen van een gewone paal: om en om links en rechts, en af en toe een die naar je toe wijst.
static func _pijlen(hoog: float, van: float, stap: float, lang: float, zaad: int) -> Array:
	var uit: Array = []
	var h := hoog - 5.0
	var i := 0
	while h > van:
		var r := Ruis.punt(i, 3, zaad)
		var draai := (180.0 if (i + zaad) % 2 else 0.0) + (r - 0.5) * 96.0
		if i % 5 == 3: draai = 62.0 + r * 56.0
		uit.append({"h": h, "draai": draai, "lang": lang * (0.80 + 0.36 * Ruis.punt(i, 5, zaad)), "half": 3.0 + (1.0 if Ruis.punt(i, 6, zaad) > 0.45 else 0.0), "wijs": (Ruis.punt(i, 7, zaad) - 0.5) * 22.0,
			"toon": 1 if Ruis.punt(i, 8, zaad) > 0.62 else 0, "nr": Ruis.heel(i, 9, zaad)})
		h -= stap * (0.85 + 0.3 * Ruis.punt(i, 10, zaad))
		i += 1
	return uit

const GROEP := {
	# [x, y vanaf het voetpunt van de groep, hoog, scheef, dik, zaad, lengte van een pijl]
	"links": [[-10, -14, 92, 7, 4.6, 2, 18], [-24, 6, 74, -8, 4.4, 5, 17], [14, 0, 80, 4, 4.8, 9, 18]],
	"rechts": [[14, -12, 98, 5, 4.6, 4, 18], [-9, -1, 74, -3, 4.8, 7, 16], [34, 2, 70, 6, 4.4, 12, 16]],
	"achter": [[-13, -6, 44, -3, 3.0, 3, 11], [12, 0, 50, 3, 3.2, 8, 11]]}

static func palen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var groep: String = p.groep
	var ver := groep == "achter"
	var t := _vel(-62, -122, 62, 12)
	for q: Array in GROEP[groep]:
		var voet := Vector2(q[0], q[1])
		var lijst := _pijlen(q[2], 24.0 if not ver else 14.0, 7.0 if not ver else 5.4, q[6], q[5])
		if ver: for a: Dictionary in lijst: a.half = 2.2
		var los := Penseel.new(124, 134)
		los.schuif = t.schuif
		var waar := _stam(los, voet, q[2], q[3], q[4], q[5])
		# eerst wat erachter hangt, dan de paal, dan de rest
		_achter_en_voor(t, los, waar, lijst, k, p.get("woord", false))
	var img := t.klaar()
	var gras := _vel(-62, -122, 62, 12)                     # het koren om de voeten: zonder omlijning, dan loopt het door in het veld
	for q: Array in GROEP[groep]: _bos(gras, Vector2(q[0] + 1, q[1] + 8), 10.0 if not ver else 7.0, 4.0 if not ver else 2.5, q[5], 0, 16 if not ver else 11)
	img.blend_rect(gras.klaar(false), Rect2i(0, 0, 124, 134), Vector2i.ZERO)
	return _snij(img, -62, -122)

## beeld 0: zoals ze staan. 1 tot 4: elke pijl een slag verder, als een veld in de wind. Wat van je af wijst hangt achter de paal (`los`).
static func _achter_en_voor(t: Penseel, los: Penseel, waar: Callable, lijst: Array, k: int, woord: bool) -> void:
	var laag := lijst.duplicate()
	laag.reverse()
	for ronde in 2:
		if ronde == 1: t.plak(los.klaar(), -int(t.schuif.x), -int(t.schuif.y))
		for q: Dictionary in laag:
			var o := q.duplicate()
			if k > 0:
				o.draai += [0.0, 58.0, 128.0, 205.0, 290.0][k] + sin(q.h * 0.11 + k * 1.7) * 22.0
				o.wijs = q.get("wijs", 0.0) * [1.0, -1.0, 0.5, -0.6, 0.8][k]
			if q.has("om") and k < 0: o.wijs = q.om
			o["woord"] = woord and not q.has("tekst")
			if not woord: o.erase("tekst")
			if not lijst[0].has("top"): o["dof"] = 1                 # de hoogste paal is de witste
			if (sin(deg_to_rad(o.draai)) < -0.5) != (ronde == 0): continue
			pijl(t, waar.call(q.h), o.draai, q.lang, q.half, o)

const HOOG := 118.0             ## niet hoger: op een tablet valt de bovenste strook van de plaat weg, en daar zit de kraai
## De pijlen van de hoogste paal. `om`: die twee wijzen straks omlaag. `tekst`: die twee zijn straks echt te lezen.
const TOP := [
	{"top": true, "h": 112, "draai": 28, "lang": 23, "half": 3.6, "nr": 3}, {"h": 107, "draai": 196, "lang": 25, "half": 3.6, "nr": 1}, {"h": 101, "draai": -24, "lang": 24, "half": 3.6, "nr": 6, "toon": 1},
	{"h": 91, "draai": 180, "lang": 46, "half": 6.6, "groot": true, "tekst": "molen"}, {"h": 75.5, "draai": 0, "lang": 44, "half": 6.6, "groot": true, "tekst": "beek"},
	{"h": 78, "draai": 222, "lang": 22, "half": 3.6, "nr": 2, "toon": 1}, {"h": 68, "draai": 160, "lang": 26, "half": 3.8, "nr": 5}, {"h": 65, "draai": 96, "lang": 18, "half": 3.6, "nr": 4},
	{"h": 61, "draai": 2, "lang": 33, "half": 4.6, "nr": 7, "om": -54}, {"h": 58, "draai": 204, "lang": 22, "half": 3.6, "nr": 8, "toon": 1}, {"h": 50, "draai": 172, "lang": 23, "half": 3.8, "nr": 9},
	{"h": 45, "draai": 6, "lang": 27, "half": 4.6, "nr": 11, "om": -54}, {"h": 41, "draai": 207, "lang": 18, "half": 3.4, "nr": 13}, {"h": 34, "draai": 186, "lang": 18, "half": 3.4, "nr": 12}, {"h": 28, "draai": 128, "lang": 18, "half": 3.4, "nr": 10}]

## De hoogste paal. beeld 0 recht, 1 tot 4 draaien; om = twee pijlen rechts wijzen omlaag; woord = de woorden zijn terug.
static func paal(p := {}) -> Art.Plaat:
	var k: int = -1 if p.get("om", false) else int(p.get("beeld", 0))
	var t := _vel(-56, -154, 56, 16)
	# de voet: een hoop zwerfkeien
	for q in [[-9, -1, 6, 4.4, 2], [8, -3, 6.4, 4.8, 1], [0, -5, 6, 4.6, 2]]: t.ov(q[0], q[1], q[2], q[3], Palet.STEEN, {"toon": q[4], "bol": true})
	var los := Penseel.new(112, 170)
	los.schuif = t.schuif
	var waar := _stam(los, Vector2.ZERO, HOOG, -3.0, 8.4, 31)
	los.ov(-3.4, -HOOG, 4.6, 3.0, G, {"toon": 1})
	for h in [22, 84]:                                                   # een touw eromheen
		var q: Vector2 = waar.call(h)
		for i in 2: los.st([[q.x - 4.6, q.y + i * 2.4 - 1], [q.x + 4.6, q.y + i * 2.4 + 0.6]], 1.8, Palet.HOUT, {"toon": 1 + i, "lijn": false})
	_achter_en_voor(t, los, waar, TOP, k, p.get("woord", false))
	for q in [[-2, 3, 6.6, 4.6, 1], [11, 4, 4.4, 3.2, 2], [-13, 5, 3.6, 2.6, 1]]: t.ov(q[0], q[1], q[2], q[3], Palet.STEEN, {"toon": q[4], "bol": true})
	return _af(t)

## Alleen wat er op de pijlen staat: het verschil tussen de paal met en de paal zonder woorden. van: het model, p: zijn instellingen.
static func woorden(p := {}) -> Art.Plaat:
	var f: Callable = {"paal": paal, "palen": palen, "zeeweg": zeeweg, "pijl_plat": pijl_plat}[p.van]
	var q: Dictionary = p.get("p", {})
	var leeg: Art.Plaat = f.call(q)
	var vol: Art.Plaat = f.call(q.merged({"woord": true}))
	var img: Image = vol.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		if vol.img.get_pixel(x, y) == leeg.img.get_pixel(x, y): img.set_pixel(x, y, Color(0, 0, 0, 0))
	return _snij(img, vol.dx, vol.dy)

# ------------------------------------------------------------------ de kraai

const ZWART := {"k": Color("#5F5678"), "K": Color("#484060"), "l": Color("#7E749A"), "y": Color("#F2B54A"), "Y": Color("#D0893F"), "w": Color("#FFFDF6"), "o": OOG, "p": Color("#FFFFFF"), "P": Color("#DDD8E6")}
const KOP := ["......kkkk........", "....kkllkkk.......", "....kwwkkkkk......", "yyyykwokkkkk......", ".yYYkkkkkkkk......"]
const LIJF := ["....kkkkkkkkk.....", "....klkkkkkkkk....", "....kllkkKkkkkk...", "....kkllkKKkkkkk..", ".....kkkkKKKKkkkK.", "......kkkkKKKKKKKK", ".......kkkkkk..KKK", "........Y..Y......", ".......YY.YY......"]
const VLUCHT_HOOG := ["..............KKK.......", ".............KkkK.......", "............KkkkK.......", "....kkkk...KkklK........", "..kkllkkk.KkklkK........", "..kwwkkkkKkkllK.........", "yykwokkkkkkkkkkkkK......", ".Yykkkkkkkkkkkkkkkkkk...", "...kkkkkkkkkkkkkk.KKKK..", ".....kkkkkkkkkk.....KK..", ".......Y.Y.............."]
const VLUCHT_LAAG := ["....kkkk................", "..kkllkkk...............", "..kwwkkkkkkkkkkkK.......", "yykwokkkkKKKKKkkkkkk....", ".YykkkkkKkkkkKkkk.KKKK..", "...kkkkkKklkkkK.....KK..", ".....kkkKkllkkK.........", ".......YKkkllkK.........", ".........KkklkK.........", "..........KkkK..........", "...........KK..........."]

static func _om(r: Array) -> Array:
	var b := 0
	for s: String in r: b = maxi(b, s.length())
	return r.map(func(s: String) -> String: return s.rpad(b, ".").reverse())

## De kraai op de top. 0 kijkt naar links, 1 dicht oog, 2 kijkt naar rechts, 3 kra!, 4 vleugels op, 5 tot 7 hij vliegt weg met een pijltje in zijn snavel, 8 is weg.
static func kraai(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 8: return Oud.niets()
	if k in [5, 6, 7]:
		var hier: Vector2i = [Vector2i(16, -10), Vector2i(48, -26), Vector2i(86, -40)][k - 5]
		var vleugel := Teken.vel(_om(VLUCHT_HOOG if k != 6 else VLUCHT_LAAG), ZWART, -11, -9)
		var plank := _vel(-4, -9, 26, 9)
		pijl(plank, Vector2(6, 0), 0, 15, 3.0, {"wijs": [16, -8, 14][k - 5]})
		return Oud.samen([[_af(plank), hier.x + 8, hier.y - 2 if k != 6 else hier.y - 4], [vleugel, hier.x, hier.y]])
	var kop: Array = KOP.duplicate()
	if k == 1:
		kop[2] = "....kkkkkkkk......"
		kop[3] = "yyyykKKkkkkk......"
	if k == 3:
		kop[2] = "yy..kwwkkkkk......"
		kop[3] = ".yyykwokkkkk......"
		kop[4] = "..Ykkkkkkkkk......"
		kop.append(".yYYkkkkkkkk......")
	if k == 4: return Teken.vel(VLUCHT_HOOG, ZWART, -11, -11)
	var r := kop + LIJF
	return Teken.vel(_om(r) if k == 2 else r, ZWART, -9, -r.size() + 1)

# ------------------------------------------------------------------ het koren

const HAMSTER := [
	"......oo..........oo......", ".....oppo........oppo.....", ".....oppooooooooooppo.....", "......oollllllllllloo.....", ".....ollllllllllllllo.....", "....ollllllllllllllllo....",
	"....olllkkllllllkklllo....", "...ollllkkllllllkkllllo...", "..olllllllllpplllllllllo..", ".ollwwwwwwwwkkwwwwwwwwllo.", "ollwwwwwwwwkwwkwwwwwwwwllo", "olwwwwwwwwwwwwwwwwwwwwwwlo",
	"olwwwwwwwwwttttwwwwwwwwwlo", "olWwwwwwwwwttttwwwwwwwwWlo", ".olWWwwwwwwwwwwwwwwwwWWlo.", "..oollWWWwwwwwwwwWWWlloo..", "....ooollllllllllllooo...."]

## Een pol koren die wuift. 0 tot 3 wuiven, 4 er beweegt iets, 5 de hamster kijkt eruit, 6 hij kauwt, 7 hij knipoogt.
static func koren(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-34, -48, 34, 14)
	var waai: int = [0, 1, 2, 1, 0, 0, 0, 0][k]
	_bos(t, Vector2(0, -7), 24, 5, 3, waai, 22)
	if k >= 5:
		var r := HAMSTER.duplicate()
		if k == 6:
			r[10] = "ollwwwwwwwwwkkwwwwwwwwwllo"
			r[12] = "olwwwwwwwwwwttwwwwwwwwwwlo"
		if k == 7:
			r[6] = "....ollllllllllllkklllo..."
			r[7] = "...olllkkklllllllkkllllo.."
		var kl := {"l": Color("#EFA65E"), "o": Color("#A8623F"), "w": Palet.WITHOUT[0], "W": Palet.PLEISTER[1], "k": OOG, "p": Palet.ROZE[2], "t": Palet.PLEISTER[2]}
		t.plak(Teken.vel(r, kl).img, -13, -25 + (1 if k == 6 else 0))
	var opzij: int = 0 if k < 4 else 1
	var lijst: Array = []
	for rij in 4:
		var y := -1 + rij * 3
		for i in 12:
			var x := -24 + i * 4 + (2 if rij % 2 else 0)
			if Vector2(x / 26.0, (y - 3) / 9.0).length() > 1.0: continue
			var n := Ruis.heel(i, rij, 8)
			var h := 17 + n % 5
			var w := 1 + n / 7 % 3 + waai
			if opzij and absi(x) < 15:                      # uit elkaar geduwd
				h -= 5 if k > 4 else 0
				w = -4 if x < 0 else 5
			lijst.append([x, y, h, [-1, 0, 0, 1][n % 4], w])
	_halmen(t, lijst)
	return _af(t, false)

## Een losse pol, om iets half achter te zetten. rx, ry, h.
static func pol(p := {}) -> Art.Plaat:
	var t := _vel(-40, -34, 40, 12)
	_bos(t, Vector2.ZERO, p.get("rx", 12.0), p.get("ry", 4.0), p.get("zaad", 1), 0, p.get("h", 17))
	return _af(t, false)

## De wind over het veld: een baan lichte aren schuift op. vak: het stuk veld in beeldpixels; het voetpunt is Tex.O.
static func golf(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r: Rect2i = p.vak
	var t := _vel(r.position.x - 4, r.position.y - 24, r.end.x + 4, r.end.y + 4)
	for q: Array in Tex.veld(r):
		var f := fposmod((q[0] * 0.55 + q[1] * 1.0 + (Ruis.vlek(q[0], q[1], 22.0, 3) - 0.5) * 30.0) / 76.0 - k / 4.0, 1.0)
		if f > 0.24: continue
		var h: int = q[2]
		if h < 9: continue
		var s: int = q[4] + 1
		var x: int = q[0] + s
		var y: int = q[1] - h
		var kl: Array = [Color("#FFF8D2"), Tex.K[0], Tex.K[1]] if f > 0.07 else [Tex.K[0], Tex.K[1], Tex.K[2]]
		for z in [[0, 0, 0], [0, 1, 0], [1, 1, 1], [0, 2, 1], [-1, 2, 1], [0, 3, 1], [1, 3, 2], [0, 4, 2], [-1, 4, 2]]: t._stip(x + z[0], y + z[1], kl[z[2]])
	var pl := _af(t, false)
	return Art.Plaat.new(pl.img, pl.dx - Tex.O.x, pl.dy - Tex.O.y)

# ------------------------------------------------------------------ de mijlpaal, met de sprinkhaan

const SPRONG := ["............g...", "...........gg...", ".......g..g.g...", "......ghGgg..g..", ".ggghhhGGhg..g..", "gkghhhhhhhhg.gg.", "gggghhggggg...g.", ".g.g..g.......gg"]
const ZIT := ["..g.........g...", "...g......gg.g..", ".ggggghhggGg.g..", "gkghhhhhGGhggg..", "gggghhhhhhgg.gg.", ".g.g.g.g....g.gg"]

## Een platte grijze steen, kniehoog. 0 leeg, 1 de sprinkhaan zit erop, 2 hij zakt door zijn poten, 3 en 4 hij springt.
static func mijlpaal(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for x in range(-7, 7):
		for z in range(-5, 6):
			var d := pow(absf((x + 0.5) / 7.2), 3.2) + pow(absf(z / 5.6), 3.2)
			if d > 1.0 + (Ruis.punt(x, z, 5) - 0.5) * 0.16: continue
			for y in 5:
				if y == 4 and d > 0.70: continue
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[2]})
	Vorm.spikkel(v, 0, [Palet.STEEN[1], Palet.STEEN[3]], 0.30, 4)
	for q in v: if q["y"] == 0 and Ruis.vlek(q["x"], q["z"], 3.0, 2) > 0.45: q["k"] = Palet.MOS[2]
	var lijst: Array = [[Art.bak(v), 0, 0]]
	# waar het getal stond: een glad vlakje
	var g := Teken.vel(["aaaa........", "aaaaaaa.....", "aaaaaaaaaa..", ".aaaaaaaaaaa", "...aaaaaaaaa", "......aaaaaa", ".........aaa"], {"a": Color(1, 1, 1, 0.22)}, -8, -11)
	lijst.append([g, 0, 0])
	if k > 0:
		var kl := {"g": Color("#5E9A62"), "G": Color("#7FB96C"), "h": Color("#A9D77F"), "k": OOG}
		var q: Array = [[-8, -16], [-8, -15], [-34, -48], [-66, -30]][k - 1]
		lijst.append([Teken.vel(ZIT if k < 3 else SPRONG, kl, 0, 0), q[0], q[1]])
	return Oud.samen(lijst)

# ------------------------------------------------------------------ de pijl die omhoog wijst, en het bed

## 0 stil, 1 hij rekt zich uit, 2 er hangt een bed (een stukje), 3 tot 7 het bed zeilt voorbij.
static func pijl_op(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-14, -40, 14, 6)
	var rek: int = 0 if k == 0 else 4
	t.st([[0, 2], [0, -8]], 2.6, G, {"toon": 2})
	pijl(t, Vector2(0, -8 - rek), 0, 15, 3.6, {"wijs": 90.0, "staart": 0.42, "langs": Vector2(0, -1), "op": Vector2(-1, 0)})
	var lijst: Array = [[_af(t), 0, 0]]
	# laag boven het koren: op een tablet valt de bovenste strook van de plaat weg
	if k == 2: lijst.push_front([bed(0), 34, -12])
	if k > 2: lijst.push_front([bed(k % 2), -28 + (k - 3) * 40, [-6, -16, -28, -20, -10][k - 3]])
	return Oud.samen(lijst)

## Heel klein: het bed van de speler aan vijf vliegers.
static func bed(k := 0) -> Art.Plaat:
	var t := _vel(-18, -36, 18, 8)
	var w: Array = [[-11, -19, Palet.ROOD], [-6, -27, Palet.GEEL], [1, -20, Palet.BLAUW], [8, -28, Palet.MINT], [12, -19, Palet.LILA]]
	for i in 5:
		var q: Array = w[i]
		var y: float = q[1] + (1 if (i + k) % 2 else 0)
		t.vh([[q[0], y - 4], [q[0] + 3.4, y], [q[0], y + 5], [q[0] - 3.4, y]], q[2], {"toon": 2})
	t.bk(-11, -7, -8, 4, Palet.HOUT, {"toon": 2})                          # hoofdeind
	t.bk(8, -4, 11, 5, Palet.HOUT, {"toon": 3})
	t.bk(-9, -2, 9, 3, Palet.HOUT, {"toon": 3})
	t.bk(-8, -4, -3, -1, Palet.WITHOUT, {"toon": 0})
	t.bk(-3, -4, 8, 2, Palet.ROOD, {"toon": 1})
	for x in [0, 4]: t.bk(x, -4, x + 2, 2, Palet.GEEL if x == 0 else Palet.BLAUW, {"toon": 2, "lijn": false})
	var img := t.klaar()
	for i in 5:
		var q: Array = w[i]
		for j in 20:
			var z := Vector2(q[0] * 0.6, -5).lerp(Vector2(q[0], q[1] + 5), j / 19.0) + Vector2(18, 36)
			if img.get_pixelv(Vector2i(z)).a == 0.0: img.set_pixelv(Vector2i(z), Color("#7F87A8"))
	return _snij(img, -18, -36)

# ------------------------------------------------------------------ de paal die plat ligt, met de mier

const MIER := [["...o.o......", "....oo..aa..", "XkXXXXXX.b..", "XXXXXXXXbbbb", ".X.X.X..bccb", "X..X..X.bbbb"], ["..o.o.......", "...oo...aa..", "XkXXXXXX.b..", "XXXXXXXXbbbb", "..X.X.X.bccb", ".X.X.X..bbbb"]]

## 0 ligt stil, 1 tot 5 een mier met een koffertje loopt erlangs, 6 hij zwaait.
static func pijl_plat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-44, -30, 44, 24)
	var a := Vector2(-30, -10)
	var b := Vector2(26, 13)
	t.st([[a.x, a.y], [b.x, b.y]], 5.4, G, {"toon": 2})
	t.ov(b.x + 1, b.y + 0.4, 2.8, 3.2, G, {"toon": 0})
	for q in [[0.16, -26.0, 17, 0.5], [0.47, 158.0, 21, 0.42], [0.80, -34.0, 20, 0.5]]:              # drie planken, plat in het zand
		var m := a.lerp(b, q[0]) + Vector2(0, -1.6)
		var g := deg_to_rad(q[1])
		var l := Vector2(cos(g), sin(g))
		var op := Vector2(0.60, 0.72) if l.x > 0.0 else Vector2(0.60, 0.72)
		pijl(t, m, 60, q[2], 4.4, {"langs": l, "op": op, "staart": q[3], "woord": p.get("woord", false), "nr": int(q[2])})
	if k > 0:
		var x: float = [0.98, 0.76, 0.54, 0.30, 0.08, 0.08][k - 1]
		var q := a.lerp(b, x)
		t.plak(Teken.vel(MIER[k % 2], {"X": Color("#7A4B3C"), "k": Color("#FFFDF6"), "o": Color("#7A4B3C"), "a": Palet.HOUT[4], "b": Palet.ROOD[2], "c": Palet.ROOD[1]}).img, int(q.x) - 6, int(q.y) - 13 - (3 if k == 6 else 0))
	return _af(t)

# ------------------------------------------------------------------ het lage bord

## Een laag paaltje met een bord. stand: "kras" (leeg, met een poot en een hart), "vol", "los" (opgetild, beeld 0 en 1 schudden).
static func bord(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "vol")
	var k: int = p.get("beeld", 0)
	var los := stand == "los"
	var t := _vel(-26, -52, 28, 8)
	t.ov(0, 1, 5, 2.6, Tex.Z, {"toon": 4})
	t.bk(-2.6, -14, 2.6, 2, G, {"toon": 2})
	var m := Vector2(0, -20) if not los else Vector2(-1 + k * 3, -37)
	var hel: float = -0.5 if not los else [-0.18, -0.72][k]
	var hoek := func(x: float, y: float) -> Array: return [m.x + x, m.y + x * hel + y]
	t.vh([hoek.call(-18, -9), hoek.call(19, -9), hoek.call(19, 9), hoek.call(-18, 9)], G, {"toon": 2})
	t.vh([hoek.call(-15, -6), hoek.call(16, -6), hoek.call(16, 6), hoek.call(-15, 6)], W, {"toon": 1, "lijn": false})
	if stand == "vol":
		for r in 3:
			for x in range(-12, [12, 8, 13][r]):
				if posmod(x + r * 2, 7) == 5: continue
				var q: Array = hoek.call(x, -3 + r * 3)
				t.stip([[int(floor(q[0])), int(floor(q[1]))]], INKT[1 if r == 1 else 0])
	else:
		for q: Array in Zes.KRAS["groot"]:                              # een poot en een hart, zoals op alle borden
			var x: int = -6 + q[0]
			var r: Array = hoek.call(-4.0 if q[0] < 6 else 3.0, -1.5 + q[1])
			t.stip([[int(floor(m.x)) + x, int(floor(r[1]))]], INKT[0])
	return _af(t)

# ------------------------------------------------------------------ de weg naar zee

## Een touw over het pad, tussen twee paaltjes, met een leeg bordje.
static func zeeweg(p := {}) -> Art.Plaat:
	var t := _vel(-40, -34, 40, 14)
	t.bk(-26, -21, -21, 5, G, {"toon": 2})
	t.bk(21, -23, 26, 3, G, {"toon": 2})
	for x in [-26, 21]: t.bk(x - 1, -22 if x < 0 else -24, x + 6, -19 if x < 0 else -21, G, {"toon": 1})
	var l: Array = []
	for i in 13:
		var f := i / 12.0
		l.append([lerpf(-22, 22, f), lerpf(-14, -16, f) + sin(PI * f) * 7.0])
	t.st(l, 2.6, Palet.HOUT, {"toon": 1})
	for i in 11: t.stip([[int(l[i + 1][0]), int(l[i + 1][1])]], Palet.HOUT[4])
	t.bk(-11, -9, 11, 4, G, {"toon": 2})
	t.bk(-9, -7, 9, 2, W, {"toon": 1, "lijn": false})
	if p.get("woord", false): for q in [[-6, -5, 5], [1, -5, 6], [-6, -1, 9]]: for i in q[2]: t.stip([[q[0] + i, q[1]]], INKT[0])
	return _af(t)

# ------------------------------------------------------------------ ver weg

## De molen, met lampions aan zijn wieken. 0 tot 2 draaien.
static func molen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-40, -84, 40, 8)
	var muur := [Color("#FBE6D2"), Color("#F2D3BC"), Color("#E6BEA8"), Color("#D3A496"), Color("#B98A86")]
	t.vh([[-13, 4], [13, 4], [8, -36], [-8, -36]], muur, {"toon": 1})
	t.vh([[-13, 4], [-3, 4], [-3, -36], [-8, -36]], muur, {"toon": 3, "lijn": false, "glad": true})
	t.bk(-15, -14, 15, -11, Palet.HOUT, {"toon": 2})
	for y in [-26, -5]: t.bk(2, y - 5, 6, y, Palet.BLAUW, {"toon": 3, "lijn": false})
	t.vh([[-10, -35], [10, -35], [7, -44], [0, -48], [-7, -44]], Palet.DAKPAN, {"toon": 1})
	var naaf := Vector2(0, -38)
	for i in 4:
		var g := deg_to_rad(i * 90.0 + k * 30.0 + 12.0)
		var d := Vector2(cos(g), sin(g))
		var n := Vector2(-d.y, d.x)
		var h := func(u: float, v: float) -> Array: var q := naaf + d * u + n * v; return [q.x, q.y]
		t.vh([h.call(8, 0), h.call(32, 0), h.call(32, 7), h.call(8, 6)], W, {"toon": 1})
		t.st([h.call(0, 0), h.call(34, 0)], 2.0, Palet.HOUT, {"toon": 3})
		for u in [16, 24]: t.st([h.call(u, 0), h.call(u, 6)], 1.0, Palet.HOUT, {"toon": 2, "lijn": false})
	for i in 4:
		var g := deg_to_rad(i * 90.0 + k * 30.0 + 12.0)
		var q := naaf + Vector2(cos(g), sin(g)) * 34.0
		var c: Array = [Palet.ROOD, Palet.GEEL, Palet.MINT, Palet.LILA][i]
		t.ov(q.x, q.y + 3.4, 3.4, 3.6, c, {"toon": 1})
		if p.get("licht", false): t.ov(q.x, q.y + 3.4, 2.2, 2.4, [Palet.LICHT], {"lijn": false})
	t.ov(0, -38, 2.4, 2.4, Palet.HOUT, {"toon": 2})
	var pl := _af(t)
	for y in range(-4 - pl.dy, pl.img.get_height()): for x in pl.img.get_width():
		if y + pl.dy > -4 + (x * 7 % 5) / 2: pl.img.set_pixel(x, y, Color(0, 0, 0, 0))
	return pl

static func vuurtoren(p := {}) -> Art.Plaat:
	var rood := Color("#EFA197")
	var t := _vel(-10, -30, 10, 4)
	t.vh([[-4, 1], [4, 1], [2.6, -17], [-2.6, -17]], [W[1], W[2], W[3]], {"toon": 0})
	for y in [-4, -11]: t.verf(Rect2i(0, 30 + y - 2, 20, 4), func(_x: int, _y: int, c: Color): return rood if c.r > 0.9 else rood.darkened(0.12))
	t.bk(-3.6, -19, 3.6, -17, G, {"toon": 2})
	t.bk(-2, -23, 2, -19, [Palet.LICHT if p.get("licht", false) else Palet.BLAUW[1]], {"lijn": false})
	t.vh([[-3, -23], [3, -23], [0, -27]], [rood], {})
	return _af(t)

## Een rijtje wilgen aan de beek, ver weg.
static func wilgen(p := {}) -> Art.Plaat:
	var t := _vel(-46, -34, 46, 6)
	var rij := [Color("#DDE6B4"), Color("#C8D7A4"), Color("#B2C699"), Color("#9BB391"), Color("#86A08B")]
	for q: Array in p.get("lijst", [[-30, 0, 9], [-12, 1, 12], [8, 0, 10], [26, 1, 13]]):
		t.st([[q[0], q[1] + 2], [q[0], q[1] - 6]], 2.6, G, {"toon": 2})
		t.ov(q[0], q[1] - 6 - q[2] * 0.7, q[2], q[2] * 0.86, rij, {"toon": 1, "bol": true})
		for i in 7:                                                             # hangende takken
			var x: float = q[0] - q[2] * 0.86 + i * q[2] * 0.29
			t.st([[x, q[1] - 6 - q[2] * 0.4], [x - 0.6, q[1] - 2 + (i * 5) % 3]], 1.4, rij, {"toon": 2 + i % 2, "lijn": false})
	return _af(t, false)

## Een bleek vlindertje boven het koren.
static func vlinder(p := {}) -> Art.Plaat:
	var kl := {"w": Color("#FFFFFF"), "b": Palet.BLAUW[1], "B": Palet.BLAUW[2], "k": OOG}
	return [Teken.vel(["bb...bb", "bwb.bwb", ".bbkbb.", "..Bkb..", ".Bb.bB."], kl), Teken.vel([".b.b.", ".bbb.", "..k..", "..k..", ".B.B."], kl)][int(p.get("beeld", 0))]
