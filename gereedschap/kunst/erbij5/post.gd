# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De post in aflevering 5: alles wat Flap ooit postte komt terug. Een berg brieven tot boven het loket, met Flap er middenin; na de regen hangt alles te drogen aan de das van Wolle.
const M := preload("res://erbij5/_modellen.gd")
const TweePost := preload("res://erbij/post.gd")
const Post := preload("res://plekken/post/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const WEG := []
const LEVEND := ["duif5"]
static func tabel() -> Dictionary:
	return M.tabel().merged({"das": TweePost.das, "das_vol": das_vol, "berg": berg, "maanzak": maanzak, "duif5": duif5})

const G := [56, 40]                         ## staplek `gast`: Flap staat in de berg
static func trap() -> Array:
	var l: Array = [[104, 52], [110, 66], [113, 80]]
	for i in 9:
		var q := Vector2i(113 - 8 * i, 80 + 12 * i)
		l += [[q.x - 6, q.y + 3], [q.x - 8, q.y + 11]]
	return l + [[40, 206], [56, 214], [72, 208]]

static func bouw(e) -> void:
	var los: Array = trap().map(func(q: Array) -> Array: return [q[0] - e.p.o.x, q[1] - e.p.o.y])
	e.ding("das_trap", [["das_trap5", "das", {"punten": los}], ["das_brieven", "das_vol", {"punten": los}]], 0, 0, {"y": 0, "d": 66, "schaduw": false})
	e.ding("postberg", [["postberg", "berg", {"kant": 0}], ["postberg_klein", "berg", {"kant": 0, "klein": true}]], G[0], G[1], {"d": -9, "schaduw": false, "vlak": [104, 176, 92, 60]})
	e.ding("postberg_voor", [["postberg_voor", "berg", {"kant": 1}], ["postberg_voor#1", "berg", {"kant": 1, "beeld": 1}], ["postberg_voor#2", "berg", {"kant": 1, "beeld": 2}], ["postberg_klein_voor", "berg", {"kant": 1, "klein": true}]], G[0], G[1], {"d": 9, "schaduw": false, "vlak": [106, 226, 88, 34]})
	e.ding("maanzak", [["maanzak", "maanzak", {}], ["maanzak#1", "maanzak", {"beeld": 1}], ["maanzak#2", "maanzak", {"beeld": 2}]], 101.5, 40.5, {"y": 14, "d": 14, "schaduw": false, "als": ["niet", "maan_klaar"]})
	e.los("vakkenkast", [["duif_teil#0", "duif5", {"beeld": 0}], ["duif_teil#1", "duif5", {"beeld": 1}], ["duif_teil#2", "duif5", {"beeld": 2}]])
	var img: Image = e.vel()
	M.wol(img, [[212, 176], [196, 196], [172, 206], [150, 222], [140, 240]], 2.0, 3)
	e.teken("woldraad", [["woldraad_post", img]], {"als": ["en", "muts_af", ["lot", "muts", "draad"]]})

static func gegevens() -> Dictionary:
	return {
		"eigen_zit": ["gast"],
		"toestanden": {
			"postberg": [{"als": "dag_klaar", "beeld": "postberg_klein"}, {"beeld": "postberg"}], "postberg_voor": [{"als": "dag_klaar", "beeld": "postberg_klein_voor"}, {"beeld": "postberg_voor"}],
			"das_trap": [{"als": "dag_klaar", "beeld": "das_brieven"}, {"beeld": "das_trap5"}]},
		"grapjes": [
			{"id": "vakkenkast", "ding": "vakkenkast", "vlak": [58, 92, 44, 108], "geluid": "ritsel", "zin": "Ik heb vrij. De post vliegt vandaag zelf.",
				"doet": [{"beeld": "vakkenkast#1", "ms": 350}, {"beeld": "vakkenkast#4", "ms": 220}, {"geluid": "plonsje"}, {"beeld": "duif_teil#0", "ms": 900}, {"beeld": "duif_teil#1", "ms": 500}, {"geluid": "vogel"}, {"beeld": "duif_teil#2", "ms": 900}, {"beeld": "duif_teil#1", "ms": 500}, {"beeld": "duif_teil#0", "ms": 700}, {"beeld": "vakkenkast#4", "ms": 160}, {"beeld": "vakkenkast#7", "ms": 200}]},
			# de berg slikt: er zakt iets in, en er komt een oor boven dat niet van Flap is
			{"id": "postberg", "ding": "postberg_voor", "geluid": "papier", "zin": "Pas op! Ik zit onder de rekening.", "doet": [{"beeld": "postberg_voor#1", "ms": 700}, {"beeld": "postberg_voor#2", "ms": 1100}, {"beeld": "postberg_voor#1", "ms": 400}, {"beeld": "postberg_voor", "ms": 100}]},
			{"id": "maanzak", "ding": "maanzak", "geluid": "zucht", "zin": "Morgen vlieg ik. Nu lig ik.", "doet": [{"beeld": "maanzak#1", "ms": 500}, {"beeld": "maanzak#2", "ms": 900}, {"beeld": "maanzak#1", "ms": 400}, {"beeld": "maanzak", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Flap in de berg", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]},
	{"naam": "de draad loopt weg", "met": ["maanzak", "woldraad"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast", "blijA"]]},
	{"naam": "de ochtend erna: drogen", "beeld": {"das_trap": "das_brieven", "postberg": "postberg_klein", "postberg_voor": "postberg_klein_voor"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]},
	{"naam": "avond", "avond": true, "met": ["maanzak"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]}]

# ------------------------------------------------------------------ modellen

## Een berg brieven om de voeten van wie op `gast` staat. kant 0 = de rug van de berg (hoog, tot boven het loket), 1 = de lage kant voor hem langs.
## klein: na de regen, een laag randje. beeld 1, 2: er steken twee muizenoren uit, en dan een muizenkop.
static func berg(p := {}) -> Art.Plaat:
	var voor: bool = p.get("kant", 0) == 1
	var klein: bool = p.get("klein", false)
	var k: int = p.get("beeld", 0)
	const B := 128
	const H := 112
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var o := Vector2(64, 78)
	for y in H:                                                           # schaduw op de vloer
		for x in B:
			var g := Vector2((x - o.x + 6) / (50.0 if not klein else 34.0), (y - o.y - 2) / (23.0 if not klein else 15.0))
			if g.length() < 1.0 and voor == (y > o.y): img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.22))
	var soorten := ["wit", "room", "wit", "blauw", "wit", "geel", "room", "rood", "wit"]
	var lijst: Array = []
	var n := (110 if not voor else 46) if not klein else (12 if not voor else 9)
	for i in n:
		var a := (PI + PI * Ruis.punt(i, 1, 41)) if not voor else (PI * Ruis.punt(i, 1, 43))
		var r := sqrt(Ruis.punt(i, 2, 42))
		var q := Vector2(cos(a) * r * (42.0 if not klein else 30.0), sin(a) * r * (17.0 if not klein else 11.0))
		var top := 0.0
		if not klein:
			if voor: top = (1.0 - r) * 13.0 * Ruis.punt(i, 3, 5)
			else: top = pow(maxf(0.0, 1.0 - absf(q.x - 6.0) / 46.0), 0.8) * (52.0 if q.x > -10 else 38.0) * Ruis.punt(i, 3, 5)
		if voor and absf(q.x) < 11.0 and q.y < 5.0: q.y += 5.0
		lijst.append([q.x, q.y, top, i])
	lijst.sort_custom(func(a, b): return a[1] * 1.0 - a[2] * 0.02 < b[1] * 1.0 - b[2] * 0.02 if absf(a[1] - b[1]) > 3.0 else a[2] < b[2])
	if not voor and not klein:                                              # de kern van de berg, anders kijk je erdoorheen
		for y in range(12, int(o.y) + 1):
			for x in B:
				var t := pow(maxf(0.0, 1.0 - absf(x - o.x - 6.0) / 44.0), 0.8) * 50.0
				if o.y - y < t - 4.0: img.set_pixel(x, y, WIT[2] if (x / 5 + y / 4) % 3 else WIT[3])
	for l: Array in lijst:
		var i: int = l[3]
		M.brief(img, o.x + l[0], o.y + l[1] - l[2], Ruis.punt(i, 7, 9) * PI, soorten[Ruis.heel(i, 8, 3) % 9], 8.4, i % 7 == 0, 2)
	if voor and k > 0:
		var kl := {"g": Palet.STEEN[3], "G": Palet.STEEN[4], "p": Palet.ROZE[2], "k": M.OOG, "e": Palet.STEEN[5], "n": Palet.ROZE[3], "w": WIT[0], "l": M.LIJN, "b": Palet.BLAUW[1]}
		var r: Array = [".eee...eee.", "egppe.egppe", "egppgegppge", ".egggggGGe.", "..egggGGe.."] if k == 1 else [".eee...eee.", "egppe.egppe", "egppgegppge", ".egggggGGe.", ".egkggkgGe.", ".eggnnggGe.", "llwwwwwwwll", "lwwbbwbbwwl", "lwwwwwwwwwl"]
		var t := Teken.vel(r, kl, 0, 0)
		img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), Vector2i(roundi(o.x) + 22, roundi(o.y) - 9 - (6 if k == 2 else 0)))
		M.brief(img, o.x + 28, o.y + 1, 0.3, "wit", 9.0, false, 2)
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

## Een dichte grijze postzak met een gele maan erop. 1 en 2: hij zucht en gaapt.
static func maanzak(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var bol: float = [0.0, 0.6, 1.0][k]
	Vorm.ell(v, 0, 5.4, 0, 5.2 + bol, 6.4 + bol, 5.2 + bol, Palet.STEEN[2], {"e": 2.7, "ymin": 0})
	Vorm.spikkel(v, 0, [Palet.STEEN[1], Palet.STEEN[3]], 0.14, 7)
	Vorm.cil(v, 0, 12, 0, 2.6, 1, Palet.ROOD[2])
	Vorm.cil(v, 0, 13, 0, 2.6, 2, Palet.STEEN[2], 3.4)
	Vorm.verf(v, -1, 1, 14, 14, -1, 1, Palet.STEEN[4])
	var pl := Art.bak(v)
	for y in range(-9, 10):                                                 # de maan, op de kant naar ons toe
		for x in range(-9, 10):
			var d := Vector2(x, y).length()
			if d > 6.6 or Vector2(x - 3.0, y + 1.6).length() < 5.0: continue
			M._zet(pl.img, -pl.dx + x, -pl.dy - 5 + y, Palet.GEEL[4] if d > 5.7 else Palet.GEEL[2 if x < -2 else 1])
	return pl

## De das van Wolle met natte brieven aan knijpers: om de twee treden hangt er een te druipen.
static func das_vol(p := {}) -> Art.Plaat:
	var pl: Art.Plaat = M.ruim(TweePost.das(p), 6, 0, 10, 16)
	var l: Array = p.punten
	for i in range(1, l.size() - 1, 2):
		var x: int = l[i][0] - pl.dx + 3
		var y: int = l[i][1] - pl.dy + 2
		var c: Array = [[WIT[0], WIT[1]], [Palet.BLAUW[0], Palet.BLAUW[1]], [Palet.PLEISTER[0], Palet.PLEISTER[1]]][i / 2 % 3]
		var sch := i / 2 % 2
		for b in 12:
			for h in 14:
				var rand := b in [0, 11] or h in [0, 13]
				var k: Color = M.LIJN if rand else (c[0] if h < 9 else c[1])
				if not rand and h in [4, 6, 8] and b > 1 and b < (10 if h < 8 else 7): k = M.INKT
				if not rand and Ruis.vlek(b * 3.0, h * 3.0, 9.0, i) > 0.62: k = k.lerp(Palet.BLAUW[2], 0.45)
				M._zet(pl.img, x + b, y + h + (b / 4 if sch else (11 - b) / 4), k)
		for h in 6: for b in 2: M._zet(pl.img, x + 5 + b, y - 2 + h, Palet.HOUT[1 if b == 0 else 3])
		for h in 3: M._zet(pl.img, x + 3 + i % 5, y + 17 + h + i % 3, Palet.WATER[2 if h else 1])
	return pl

## De postduif is buiten haar vak gaan zitten, op een plankje, met haar poten in een teiltje. 1 ze tilt een poot op, 2 ze laat haar kop naar achteren zakken: heerlijk.
static func duif5(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var q: Vector3 = Post._hok(4, 1)
	var c := Vector3(18, q.y, q.z + 3)
	var v: Array = []
	var veer: Array = Palet.LILA
	Vorm.bx(v, 12, c.y - 1, c.z - 5, 13, 1, 11, Palet.HOUT[2])
	for x in range(-5, 6):                                                  # het teiltje
		for z in range(-5, 6):
			var d := Vector2(x, z).length()
			if d > 5.2: continue
			for y in 4: if d > 4.0 or y == 0 or y == 2: v.append({"x": int(c.x) + x, "y": int(c.y) + y, "z": int(c.z) + z, "k": (Palet.STEEN[1] if y == 3 else Palet.STEEN[3 if y == 1 else 2]) if d > 4.0 else Palet.WATER[1]})
	for w in [[3, 1], [1, 3], [-2, 3]]: Vorm.bx(v, c.x + w[0], c.y + 3, c.z + w[1], 1, 1, 1, Color.WHITE)
	Vorm.ell(v, c.x - 1, c.y + 7, c.z, 4.0, 4.4, 3.8, veer[2], {"e": 2.4, "ymin": c.y + 2})
	Vorm.ell(v, c.x + 0.6, c.y + 6.4, c.z, 3.2, 3.2, 2.8, veer[1], {"e": 2.4, "ymin": c.y + 2})
	Vorm.bx(v, c.x - 6, c.y + 6, c.z - 1, 3, 1, 3, veer[3])
	for z in [-4, 4]: Vorm.ell(v, c.x - 1.6, c.y + 7, c.z + z, 2.8, 2.4, 1.0, veer[3], {"e": 2.4})
	if k == 1:                                                              # een roze poot met sop
		Vorm.tak(v, Vector3(c.x + 2, c.y + 4, c.z + 2), Vector3(c.x + 7, c.y + 6, c.z + 3), 0.4, Palet.HERFST[2])
		for w in [[7, 7, 2], [7, 7, 4], [8, 6, 3]]: Vorm.bx(v, c.x + w[0], c.y + w[1], c.z + w[2], 1, 1, 1, Palet.HERFST[2])
	Vorm.cil(v, c.x + 0.4, c.y + 10, c.z, 2.6, 2, Palet.MINT[3])
	var hx: float = c.x + (1.4 if k < 2 else 0.0)
	var n := v.size()
	Vorm.ell(v, hx, c.y + 14, c.z, 3.4, 3.2, 3.2, veer[1], {"e": 2.6})
	for z in [-2, 2]:
		if k == 2: Vorm.oog(v, int(c.y) + 14, int(c.z) + z, 1, M.OOG, n)
		else: Vorm.oog(v, int(c.y) + 14, int(c.z) + z, 2, M.OOG, n)
	Vorm.bx(v, hx + 2, c.y + (13 if k < 2 else 14), c.z - 1, 4, 1, 3, Palet.GEEL[3])
	Vorm.bx(v, hx - 2, c.y + 17, c.z - 2, 5, 2, 5, Palet.BLAUW[4])
	Vorm.bx(v, hx + 3, c.y + 17, c.z - 2, 2, 1, 5, Palet.BLAUW[5])
	Vorm.bx(v, hx + 2, c.y + 18, c.z, 1, 1, 1, Palet.GEEL[2])
	return v
