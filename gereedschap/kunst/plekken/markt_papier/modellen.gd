# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los staat op de markt vol post. Papier staat in papier.gd, de gevels, de put, de bus en de kramen in stad.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Fig := preload("res://kern/figuren5.gd")
const Oud := preload("res://plekken/markt_kamer/oud.gd")
const Klein := preload("res://plekken/markt_zaal/klein.gd")
const Zaal := preload("res://plekken/markt_zaal/modellen.gd")
const Markt := preload("res://plekken/markt/modellen.gd")
const Vijf := preload("res://erbij5/markt.gd")
const M5 := preload("res://erbij5/_modellen.gd")
const Papier := preload("res://plekken/markt_papier/papier.gd")
const Stad := preload("res://plekken/markt_papier/stad.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const H: Array = Palet.HOUT
const O := Vector2i(158, 100)                       ## het nulpunt van de plaat, zoals in plek.gd

static func tabel() -> Dictionary:
	return {"gevel": Stad.gevel, "put": Stad.put, "emmertje": Stad.emmertje, "bus": Stad.busplaat, "busvorm": Stad.bus, "kraamhout": Stad.kraam, "toonbank": Stad.toonbank, "haan": haan, "papierwolk": papierwolk, "hoopje": Oud.hoopje, "hoopje5": Vijf.hoopje5, "hoopje_nat": hoopje_nat,
		"stoeltje": Oud.stoeltje, "potten": potten, "bloempot": bloempot, "duin": duin, "lezer": lezer, "brievenpap": brievenpap, "kazen": kazen, "hoeden": hoeden, "postdeur": postdeur, "duif": duif,
		"plas": plas, "bootjes": bootjes, "brilbord": Zaal.brilbord, "antwoord": antwoord, "kopje": Zaal.kopje, "kopje_leeg": Vijf.kopje5, "dierhoed": Vijf.dierhoed, "uit_buik": Vijf.uit_buik, "woldraad": woldraad, "molendraad": molendraad,
		"wegwijzer": wegwijzer, "dwarrel": dwarrel, "regenboog": regenboog, "post_grond": post_grond, "nat": nat, "drup": drup, "boom": boom, "niets": Oud.niets}

static func _op(img: Image, pl: Art.Plaat, x: int, y: int) -> void: img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(x + pl.dx, y + pl.dy))
## Een laag over de hele plaat, in schermpixels; wordt bijgesneden. Zet hem op (0, 0).
static func _laag(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - O.x, r.position.y - O.y)

static func _vorm(img: Image, punten: Array, k: Color) -> void:
	var pt := PackedVector2Array()
	for q in punten: pt.append(Vector2(q[0], q[1]))
	for y in img.get_height(): for x in img.get_width():
		if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pt): img.set_pixel(x, y, k)

# ------------------------------------------------------------------ boven de put

## De gouden haan. 0 en 1 hij kijkt links en rechts (de wind draait), 2 hij kraait, 3 hij zit op een brief te broeden, 4 hij knipoogt erbij.
static func haan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k < 3:
		var pl: Art.Plaat = Klein.haan({"beeld": 4 if k == 2 else 3})
		return Zaal.spiegel(pl) if k == 1 else pl
	var pl: Art.Plaat = Klein.haan({"beeld": 0 if k == 3 else 2})
	var img := Papier.leeg(52, 56)
	Papier.vel(img, Vector2(25, 45), Vector2(15, 1.5), Vector2(-3, 5.0), "zegel")
	_op(img, pl, 25, 51)
	Papier.vel(img, Vector2(25, 47), Vector2(15, 1.5), Vector2(-1, 2.6), "wit")
	return Art.Plaat.new(img, -25, -51)

## De wolk van papier die aan de haan vastzit: allemaal brieven, met een deftige krul. 0, 1, 2 hij deint; 3 hij snuift op, 4 hij niest.
static func papierwolk(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Papier.leeg(128, 72)
	var bol: Array = [[28, 42, 23, 14], [98, 43, 25, 14], [46, 28, 22, 18], [80, 27, 24, 20], [62, 40, 38, 19]]
	var dik: float = [0.0, 0.5, 1.0, 3.0, -2.0][k]
	for j in bol.size():
		var b: Array = bol[j]
		var rx: float = b[2] + dik * 0.8
		var ry: float = b[3] + dik * 0.6
		for y in range(floori(b[1] - ry), ceili(b[1] + ry) + 1):
			for x in range(floori(b[0] - rx), ceili(b[0] + rx) + 1):
				var q := Vector2((x - b[0]) / rx, (y - b[1]) / ry)
				if q.length() <= 1.0: Papier.stip(img, x, y, WIT[2].lerp(Papier.DIEP, clampf(0.15 + q.y * 0.35 - q.x * 0.12, 0.0, 0.5)))
	var lijst: Array = []
	for j in bol.size():
		var b: Array = bol[j]
		for i in int(b[2] * b[3] / 19.0):
			var a := Ruis.punt(i, j * 7 + 1, 5) * TAU
			var r := sqrt(Ruis.punt(i, j * 7 + 2, 5)) * 0.92
			lijst.append([r, Vector2(b[0] + cos(a) * r * (b[2] + dik * 0.8), b[1] + sin(a) * r * (b[3] + dik * 0.6)), Vector2(cos(a), sin(a)) * r, i + j * 40])
	lijst.sort_custom(func(p1, q1): return p1[0] > q1[0] if p1[0] != q1[0] else p1[3] < q1[3])
	for q: Array in lijst:
		var n: Vector2 = q[2]
		var hk := (Ruis.punt(q[3], 9, 5) - 0.5) * 1.6 + n.x * 0.5
		var u := Vector2(cos(hk), sin(hk)) * 9.4
		var v := Vector2(-sin(hk), cos(hk)) * 5.6 * (1.0 - absf(n.y) * 0.3)
		Papier.vel(img, q[1], u, v if v.y > 0 else -v, Papier.soort(q[3], 9), clampf(-n.y * 0.7 + n.x * 0.45, -0.75, 0.7))
	Papier.omlijn(img, 0.66)
	return Art.Plaat.new(img, -62, -58)

# ------------------------------------------------------------------ bij de put

static func hoopje_nat(_p := {}) -> Art.Plaat:
	var pl: Art.Plaat = Oud.hoopje({})
	var img: Image = pl.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.5: img.set_pixel(x, y, c.lerp(Color("#5D5470"), 0.30))
	for q in [[8, 9], [9, 9], [15, 13], [16, 13], [21, 10]]: if img.get_pixel(mini(q[0], img.get_width() - 1), mini(q[1], img.get_height() - 1)).a > 0.5: img.set_pixel(q[0], q[1], Palet.WATER[0])
	return Art.Plaat.new(img, pl.dx, pl.dy)

## Een geranium in een pot. kleur: rood roze wit; beeld 1: hij buigt.
static func geranium(p := {}) -> Art.Plaat:
	var kl: Array = {"rood": [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]], "roze": [Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]], "wit": [WIT[0], Palet.ROZE[0], Palet.ROZE[1]]}[p.get("kleur", "rood")]
	var pot: Array = [".............", "..OOOOOOOOO..", "..oOOOOOOoD..", "...oOOOODD...", "...oOOOODD...", "....oOOOD....", "....DDDDD...."]
	var blad: Array = ["....aab......", "..aabbbaab...", "..abbcbabbc..", "...bcg.bbc...", "..g.g.gcg....", ".hhgghghhgg..", "hhGghhgGhhhG.", ".GgGhGggGhG.."] if p.get("beeld", 0) == 0 else [".............", "...aab.......", "..abbbcaab...", ".aabbcabbbc..", "..bcg.gbbc...", ".hhgghghcgg..", "hhGghhgGhhhG.", ".GgGhGggGhG.."]
	var pl := Teken.vel(blad + pot, {"a": kl[0], "b": kl[1], "c": kl[2], "g": Palet.GRAS[4], "h": Palet.GRAS[2], "G": Palet.GRAS[6], "O": Palet.DAKPAN[2], "o": Palet.DAKPAN[1], "D": Palet.DAKPAN[4]}, 0, 0)
	pl = M5.ruim(pl, 1, 1, 1, 1)
	Markt._omlijn(pl.img)
	return Art.Plaat.new(pl.img, -7, -14)

## De vijf potten van Dons samen, in een rij tegen de voet van de put.
static func potten(p := {}) -> Art.Plaat:
	var img := Papier.leeg(76, 34)
	var k: int = p.get("beeld", 0)
	var i := 0
	for q: Array in [[9, 14, "roze"], [21, 20, "rood"], [33, 24, "wit"], [45, 26, "rood"], [57, 26, "roze"]]:
		_op(img, geranium({"kleur": q[2], "beeld": k if i % 2 == 0 else 0}), q[0], q[1] + 3)
		i += 1
	return Art.Plaat.new(img, -33, -24)

## De zesde pot. dicht: alleen een pot met een madeliefje; beeld 1 en 2: het wiebelt. Anders de pot met de helm (kern/figuren5.gd).
static func bloempot(p := {}) -> Art.Plaat:
	if not p.get("dicht", false): return Fig.bloempot({"beeld": p.get("beeld", 0)})
	var leeg_: Art.Plaat = Fig.bloempot({"beeld": 5})
	var k: int = p.get("beeld", 0)
	var img := Papier.leeg(40, 52)
	_op(img, leeg_, 20, 46)
	var boven := 46 + leeg_.dy
	var kl := {"w": WIT[0], "W": WIT[2], "y": Palet.GEEL[2], "Y": Palet.GEEL[3], "g": Palet.GRAS[4], "h": Palet.GRAS[2], "a": Palet.AARDE[3], "A": Palet.AARDE[4], "r": WIT[3]}
	var x: int = [20, 18, 22][k]
	_op(img, Teken.vel([".aAaaAaaAa.", "aAaaAaAaaAa"], kl, -5, 0), 20, boven + 1)
	for j in 9: Papier.stip(img, roundi(lerpf(20, x, j / 8.0)), boven + 1 - j, kl.g)
	_op(img, Teken.vel(["hh.....", ".hhg...", "..gg.hh", "...ghh."], kl, -3, 0), 20, boven - 4)
	_op(img, Teken.vel(["...ww...", ".wwwwww.", ".wwyywW.", "wwyyyYwW", "wwyyYYwW", ".wwYYWW.", ".wWwwWW.", "...WW..."], kl, -4, -4), x, boven - 11)
	Markt._omlijn(img)
	return Art.Plaat.new(img, -20, -46)

# ------------------------------------------------------------------ duinen

const DUIN := {
	"kaas": [100, 78, 48, 44, 44.0, 19.0, 34.0, {"zaad": 3}], "hoeden": [112, 84, 56, 48, 50.0, 23.0, 30.0, {"zaad": 14}],
	"achter": [116, 90, 58, 50, 52.0, 24.0, 40.0, {"zaad": 6, "tot": 0.1, "leun": -0.25}], "voor": [116, 98, 58, 60, 54.0, 22.0, 11.0, {"zaad": 8, "van": 0.0, "leun": -0.3, "dun": 40.0}]}

## Achter Oma Dons ligt de post in de schaduw van de kraam: een tint donkerder en grijzer, met minder rood en blauw. Zo valt een witte gans er niet in weg. ox, oy: waar dit beeld op het toneel ligt.
const DONS := Vector2(30, 224)
static func _rustig(img: Image, ox: int, oy: int) -> void:
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a < 0.5: continue
		var d := (Vector2(x + ox, y + oy) - DONS) / Vector2(62.0, 50.0)
		var t := clampf((1.12 - d.length()) * 2.6 + (Ruis.punt(x, y, 77) - 0.5) * 0.10, 0.0, 1.0)
		if t <= 0.0: continue
		var g := c.get_luminance()
		var grijs := Color(g, g, g).lerp(c, 0.45)                                  # de streepjes en zegels doven
		var k := Color(grijs.r * 0.74, grijs.g * 0.715, grijs.b * 0.82).lerp(Color("#A79DBB"), 0.30)
		img.set_pixel(x, y, Color(c.lerp(k, t), c.a))

## Een groot duin als los ding: kaas, hoeden, of het duin waar Flap in graaft (achter en voor).
static func duin(p := {}) -> Art.Plaat:
	var d: Array = DUIN[p.get("wat", "achter")]
	var img := Papier.leeg(d[0], d[1])
	Papier.duin(img, d[2], d[3], d[4], d[5], d[6], d[7])
	Papier.omlijn(img, 0.68)
	if p.get("wat", "") == "kaas": _rustig(img, 24 - d[2], 202 - d[3])
	return Art.Plaat.new(img, -d[2], -(d[3] if p.get("wat", "") != "voor" else 50))          # het voorste stuk ligt lager: Flap staat er tot zijn buik in

## Boven op het duin ligt een brief met een slak die meeleest. 0 alleen de brief, 1 en 2 de slak leest, 3 de brief vouwt zich, 4 een vliegtuig, 5 en 6 het zeilt weg.
static func lezer(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Papier.leeg(40, 34)
	if k < 3:
		Papier.vel(img, Vector2(19, 25), Vector2(12, 2.0), Vector2(-4, 5.5), "adres", 0.4)
		Papier.omlijn(img, 0.66)
		if k > 0:
			var s: Art.Plaat = M5.brievenhoop({"beeld": k})
			var kop := s.img.get_region(Rect2i(19, 38 + (k - 1) * 2, 20, 12 - (k - 1) * 2))
			img.blend_rect(kop, Rect2i(Vector2i.ZERO, kop.get_size()), Vector2i(10, 12 + (k - 1) * 2))
	elif k == 3:                                                                  # half gevouwen
		_vorm(img, [[6, 27], [20, 12], [34, 25], [20, 31]], WIT[1])
		_vorm(img, [[6, 27], [20, 12], [20, 31]], WIT[0])
		_vorm(img, [[14, 28], [20, 20], [27, 27], [20, 31]], WIT[2])
		Papier.omlijn(img, 0.60)
	else:                                                                         # een vliegtuig, neus naar links boven
		_vorm(img, [[3, 14], [36, 8], [30, 20]], WIT[0])
		_vorm(img, [[3, 14], [30, 20], [22, 28]], WIT[1])
		_vorm(img, [[3, 14], [24, 17], [19, 30]], WIT[3])
		_vorm(img, [[3, 14], [33, 12], [31, 16]], WIT[2])
		for q in [[27, 11], [28, 11], [29, 11], [28, 12]]: Papier.stip(img, q[0], q[1], Palet.ROOD[2])
		Papier.omlijn(img, 0.60)
	return Art.Plaat.new(img, -19, -25)

## Wat er na de regen van het duin over is: een natte hoop pap met een paar brieven erin.
static func brievenpap(p := {}) -> Art.Plaat:
	var b: int = p.get("b", 92)
	var img := Papier.leeg(b, 40)
	_pap(img, b / 2.0, 22, b * 0.46, 13, p.get("zaad", 4))
	return Art.Plaat.new(img, -b / 2, -22)

static func _pap(img: Image, mx: float, my: float, rx: float, ry: float, zaad: int) -> void:
	for y in range(floori(my - ry * 1.4), ceili(my + ry * 1.4)):
		for x in range(floori(mx - rx * 1.2), ceili(mx + rx * 1.2)):
			var d := Vector2((x - mx) / rx, (y - my) / ry).length() + (Ruis.vlek(x, y * 2.0, 11.0, zaad) - 0.5) * 0.8
			if d > 1.0: continue
			var n := Ruis.vlek(x + 50, y * 2.0, 7.0, zaad + 5)
			var k: Color = WIT[1].lerp(Palet.BLAUW[1], 0.25) if d < 0.7 else WIT[2].lerp(Palet.BLAUW[1], 0.5)
			if n > 0.66: k = WIT[0]
			elif n < 0.26: k = Palet.LILA[1]
			Papier.stip(img, x, y, k)
	var n := int(rx / 5.0)
	for i in n:
		var a := Ruis.punt(i, 5, zaad) * TAU
		var r := sqrt(Ruis.punt(i, 6, zaad)) * 0.72
		Papier.plat(img, mx + cos(a) * r * rx, my + sin(a) * r * ry, Ruis.punt(i, 8, zaad) * PI, 7.0, ["wit", "zegel", "adres", "room"][i % 4], -0.32, false)
	for i in n * 2:
		var q := Vector2i(roundi(mx + (Ruis.punt(i, 15, zaad) - 0.5) * rx * 1.4), roundi(my + (Ruis.punt(i, 16, zaad) - 0.5) * ry * 1.3))
		if img.get_pixelv(q.clamp(Vector2i.ZERO, img.get_size() - Vector2i.ONE)).a > 0.9:
			Papier.stip(img, q.x, q.y, Color.WHITE)
			Papier.stip(img, q.x + 1, q.y, Color.WHITE)

# ------------------------------------------------------------------ de kramen

## Het grote kaasbord. In elk van de drie gaten woont een muis: beeld 0 een oogje, 1 en 2 er komen er meer, 3 alle drie, 4 ze houden hun oren vast (er waait post door).
static func kazen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Papier.leeg(46, 48)
	var g: Array = Palet.GEEL
	var c := Vector2(22, 24)
	for y in 48: for x in 46:
		var q := Vector2((x - c.x) / 19.0, (y - c.y + (x - c.x) * -0.0) / 19.0)
		var d := q.length()
		var q2 := Vector2((x - c.x + 3.0) / 19.0, (y - c.y - 1.0) / 19.0).length()
		if d <= 1.0: Papier.stip(img, x, y, g[1] if d < 0.86 and (x - c.x) - (y - c.y) > -6 else (g[2] if d < 0.9 else g[3]))
		elif q2 <= 1.0: Papier.stip(img, x, y, g[4])
	var gat := [[14, 17], [29, 14], [22, 31]]
	for q in [[33, 27, 2.4], [12, 31, 2.2], [21, 10, 1.6]]: for y in range(-3, 4): for x in range(-3, 4): if Vector2(x, y).length() < q[2]: Papier.stip(img, q[0] + x, q[1] + y, g[3])
	var muis := {"g": Palet.STEEN[3], "G": Palet.STEEN[4], "r": Palet.ROZE[2], "k": OOG, "w": WIT[0], "n": Palet.ROZE[3], "d": g[5]}
	for i in 3:
		var m: Array = gat[i]
		for y in range(-6, 7): for x in range(-6, 7):
			var d := Vector2(x, y).length()
			if d < 5.4: Papier.stip(img, m[0] + x, m[1] + y, g[5].lerp(OOG, 0.35) if d < 4.6 else g[4])
		var ziet: int = [[1, 0, 0], [2, 0, 1], [2, 2, 1], [2, 2, 2], [3, 3, 3]][k][i]
		var r: Array = [[], [".........", ".........", ".........", "..k...k..", ".........", "........."], [".GG...GG.", "GrrGgGrrG", "GrrgggrrG", ".gkgggkg.", "..ggngg..", "...ggg..."], [".........", ".GgG.GgG.", ".gwgggwg.", ".gkgggkg.", "..ggngg..", "...ggg..."]][ziet]
		if not r.is_empty(): _op(img, Teken.vel(r, muis, -4, -3), m[0], m[1])
	Papier.omlijn(img, 0.62)
	for q in [[21, 2], [22, 2], [21, 3], [22, 3]]: Papier.stip(img, q[0], q[1], Palet.STEEN[4])
	return Art.Plaat.new(img, -22, -44)

## Drie hoeden en het kaartje van de kraam. beeld 1: de middelste hoed klapt open, het is een gevouwen brief; 2: hij klapt weer dicht.
static func hoeden(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	Oud._hoed(v, -9, 0, 0, "zon")
	if k == 0: Oud._hoed(v, 0, 1, 0, "hoog")
	Oud._hoed(v, 9, 0, 0, "feest")
	var pl: Art.Plaat = M5.ruim(Art.bak(v), 8, 18, 8, 10)
	var o_ := Vector2i(-pl.dx, -pl.dy)
	if k > 0:                                                                    # een puntmuts van krantenpapier
		var muts := Papier.leeg(40, 36)
		var top := 4 if k == 1 else 14
		_vorm(muts, [[5, 27], [20, top], [35, 27]], WIT[1])
		_vorm(muts, [[5, 27], [20, top], [20, 27]], WIT[0])
		_vorm(muts, [[1, 25], [39, 25], [34, 33], [6, 33]], Palet.PLEISTER[1])
		_vorm(muts, [[20, 25], [39, 25], [34, 33], [20, 33]], WIT[2])
		for y in [19, 22]: for x in range(13, 28): if x != 20 and x % 7 > 1: Papier.stip(muts, x, y, Papier.INKT)
		for q in [[28, 28], [29, 28], [28, 29], [29, 29], [30, 28]]: Papier.stip(muts, q[0], q[1], Palet.ROOD[2])
		Papier.omlijn(muts, 0.60)
		pl.img.blend_rect(muts, Rect2i(0, 0, 40, 36), Vector2i(o_.x - 20, o_.y - 32))
	M5.kaartje(pl.img, o_.x - 5, o_.y + 3)
	return pl

# ------------------------------------------------------------------ de deur van de post

## De blauwe deur, met brieven tot aan de klink. 0 stil, 1 de klink wipt, 2 en 3 er schuift een brief onderdoor, 4 hij ligt ervoor.
static func postdeur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	Oud._deur(v, 0, Palet.BLAUW, false, 13)
	if k == 1: Vorm.bx(v, 9, 11, 2, 1, 1, 1, Palet.GEEL[1])
	Vorm.bx(v, 3, 13, 2, 7, 1, 1, Palet.GEEL[3])                                 # de gleuf, met brieven erin
	for q in [[3, 14, WIT[0]], [6, 13, Palet.ROZE[1]]]: Vorm.bx(v, q[0], q[1], 3, 4, 2, 1, q[2])
	var deur := Art.bak(v)
	var img := Papier.leeg(66, 84)
	_op(img, deur, 20, 56)
	var hoop := Papier.leeg(66, 84)
	Papier.duin(hoop, 34, 66, 27, 11, 14, {"zaad": 21, "lang": 9.0, "van": -0.35})
	Papier.omlijn(hoop, 0.68)
	img.blend_rect(hoop, Rect2i(Vector2i.ZERO, hoop.get_size()), Vector2i.ZERO)
	if k >= 2: Papier.plat(img, 32 - (k - 2) * 5, 70 + (k - 2) * 3, 0.35, 9.0, "zegel", 0.3)
	return Art.Plaat.new(img, -20, -56)

# ------------------------------------------------------------------ de duif op de bus

## Een ronde postduif met haar pet, in een teiltje. 0 en 1 ze wiegt, 2 ogen dicht, 3 ze tilt een poot op, 4 ze wijst met een vleugel.
static func duif(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"b": Palet.LILA[1], "B": Palet.LILA[2], "D": Palet.LILA[3], "w": WIT[0], "k": OOG, "o": Palet.HERFST[2], "O": Palet.HERFST[3], "m": Palet.MINT[2], "M": Palet.MINT[3], "p": Palet.BLAUW[3], "P": Palet.BLAUW[4], "y": Palet.GEEL[2], "r": Palet.ROZE[1]}
	var kop: Array = ["......pppp..........", "....pppppppp........", "....PPPyPPPPP.......", "...PPPPPPPPP........", ".....bbbbbbb........", "....bbkbbbkbb.......", "....bbkbbbkbb.......", "....brboobbrb.......", ".....bbOObbb........"]
	if k == 2:
		kop[5] = "....bbbbbbbbb......."
	var lijf: Array = ["....mmmmmmmm........", "...mMmmmmmmMm.......", "..bbbbbbbbbbbBB.....", ".bbwwwwbbbBBBBBB....", ".bwwwwwwbBBBBBBBDD..", ".bwwwwwwbBBBBBBDDDD.", ".bbwwwwbbbBBBBDDDD..", "..bbbbbbbbbBBDD....."]
	if k == 4:
		lijf[1] = "...mMmmmmmmMm...BB.."
		lijf[2] = "..bbbbbbbbbbbBBBBB.."
		lijf[0] = "....mmmmmmmm.....BB."
		lijf[4] = ".bwwwwwwbBBBBBB....."
		lijf[5] = ".bwwwwwwbBBBBBD....."
	var img := Papier.leeg(34, 40)
	var wip := 1 if k == 1 else 0
	_op(img, Teken.vel(kop + lijf, kl, 0, 0), 7, 6 + wip)
	if k == 3: _op(img, Teken.vel([".oo", "oo.", "ooo"], kl, 0, 0), 4, 18)
	Papier.omlijn(img, 0.60)
	var teil := {"a": Palet.STEEN[1], "b": Palet.STEEN[2], "c": Palet.STEEN[3], "d": Palet.STEEN[4], "w": Palet.WATER[1], "W": Palet.WATER[0]}
	_op(img, Teken.vel(["..wWwwwwwwwwwwWww...", "daaaaaaaaaaaaaaaaaad", ".dbbabbbbbbbbbbbcccd", ".dbbbbbbbbbbbbbcccd.", "..dbbbbbbbbbbbbccd..", "...ddddddddddddd...."], teil, 0, 0), 6, 23)
	for q in ([[4, 22], [28, 21]] if k == 1 else ([[5, 20], [29, 23]] if k == 3 else [])): Papier.stip(img, q[0], q[1], Palet.WATER[0])
	return Art.Plaat.new(img, -16, -28)

# ------------------------------------------------------------------ na de regen

## Een plas op de keien: water met de lucht erin, en kringen van de druppels. n: welke vorm; beeld 0 tot 2; spat: iemand springt erin.
static func plas(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var n: int = p.get("n", 0)
	var b: int = [48, 40, 52, 46, 44][n % 5]
	var h := b * 11 / 24
	var img := Papier.leeg(b + 4, h + 26)
	var m := Vector2(b / 2.0 + 2, h / 2.0 + 14)
	for y in img.get_height(): for x in img.get_width():
		var d := Vector2((x - m.x) / (b / 2.0), (y - m.y) / (h / 2.0)).length() + (Ruis.vlek(x + n * 60, y * 2.0, 15.0, 7 + n) - 0.5) * 0.36
		if d > 1.0: continue
		var kl: Color = Palet.WATER[3] if d > 0.90 else (Palet.WATER[2] if d > 0.62 else Palet.WATER[1])
		if d < 0.86 and Ruis.vlek(x * 0.6 + n * 30, y * 2.6, 9.0, 3) > 0.70: kl = Palet.WATER[0]
		if d > 0.92 and y < m.y: kl = Palet.WATER[4]
		Papier.stip(img, x, y, kl)
	if not p.get("spat", false):
		for i in 3:
			var q := Vector2(m.x + (Ruis.punt(i, n, 3) - 0.5) * b * 0.62, m.y + (Ruis.punt(i, n, 4) - 0.5) * h * 0.55)
			var r := float((k + i) % 3) * 2.2 + 1.0
			for a in 26:
				var w := TAU * a / 26.0
				Papier.stip(img, roundi(q.x + cos(w) * r), roundi(q.y + sin(w) * r * 0.5), Palet.WATER[0] if (k + i) % 3 < 2 else Palet.WATER[1].lerp(Palet.WATER[0], 0.5))
	else:
		for i in 14:
			var a := PI + PI * i / 13.0
			var r := 9.0 + 5.0 * Ruis.punt(i, 3, 1)
			for j in 3: Papier.stip(img, roundi(m.x + cos(a) * (r + j)), roundi(m.y + sin(a) * (r + j) * 0.9), Palet.WATER[0] if j < 2 else Palet.WATER[1])
	return Art.Plaat.new(img, -roundi(m.x), -roundi(m.y))

## Drie bootjes, gevouwen van brieven. beeld 0 tot 3 ze drijven; torretje: in het voorste zit een lieveheersbeestje.
static func bootjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Papier.leeg(86, 40)
	var kl := {"l": Papier.LIJN, "a": WIT[0], "b": WIT[1], "c": WIT[2], "d": WIT[3], "i": Papier.INKT, "r": Palet.ROOD[2], "R": Palet.ROOD[1], "k": OOG, "s": Palet.BLAUW[3], "w": Palet.WATER[0]}
	var groot: Array = ["..........l...........", ".........lal..........", "........laabl.........", ".......laaabbl........", "......laaaabbbl.......", "l....laaaaabbbbl....ll", "alll.laaaaabbbbl.lllal", "laaallaaaaabbbblllabl.", "laaaaaaaaaabbbbbbbbbl.", ".lcciiccriiccdiiddddl.", "..lcccccccccdddddddl..", "...lllllllllllllll....", "..ww...wwww....wwww..."]
	var x := [0, 1, 2, 1]
	var y := [0, 1, 0, -1]
	for q: Array in [[18, 15, 1], [66, 17, 3], [40, 32, 0]]:
		var f: int = (k + int(q[2])) % 4
		var px: int = q[0] + x[f]
		var py: int = q[1] + y[f]
		var pl := Teken.vel(groot if q[2] != 1 else groot.map(func(r: String) -> String: return r.reverse()), kl, -11, -11)
		_op(img, pl, px, py)
		if q[2] == 0 and p.get("torretje", false): _op(img, Teken.vel(["..k..k..", "..kkkk..", ".rRkrRr.", "rRrkkrrr", "rrkrkrkr"], kl, -4, -4), px - 6, py - 3)
		if q[2] == 0 and p.get("torretje", false) and k % 2: for s in 3: Papier.stip(img, px - 11 - s, py - 8 - s, OOG)
	return Art.Plaat.new(img, -43, -24)

## De natte stand van het plein: donkere keien met glans, natte pap langs de kanten waar de duinen lagen, en een ondiep water vooraan voor de bootjes.
static func nat(p := {}) -> Art.Plaat:
	var img := Papier.leeg(270, 360)
	for y in range(118, 360): for x in 270:
		var gx := (y - O.y + (x - O.x) / 2.0) / 2.0
		var gz := (y - O.y - (x - O.x) / 2.0) / 2.0
		if gx < 1.0 or gz < 1.0: continue
		var n := Ruis.wolk(gx, gz, 18.0, 9)
		var a := 0.20 if n < 0.5 else 0.30
		var k := Color(0.27, 0.36, 0.62, a)
		if n > 0.60: k = Color(Palet.WATER[1], 0.42)
		if n > 0.60 and n < 0.615: k = Color(Palet.WATER[0], 0.7)
		if n > 0.66 and posmod(y + int(Ruis.vlek(x, y * 3.0, 9.0, 4) * 8.0), 7) == 0: k = Color(Palet.WATER[0], 0.65)
		img.set_pixel(x, y, k)
	# het water van de bootjes
	for y in range(326, 360): for x in range(84, 212):
		var d := Vector2((x - 146) / 60.0, (y - 350) / 19.0).length() + (Ruis.vlek(x, y * 2.0, 15.0, 5) - 0.5) * 0.35
		if d < 1.0: img.set_pixel(x, y, Palet.WATER[3] if d > 0.93 else (Palet.WATER[2] if d > 0.7 or Ruis.vlek(x * 0.5, y * 2.6, 8.0, 6) < 0.6 else Palet.WATER[1]))
	for q: Array in [[24, 214, 42, 12, 2], [84, 150, 40, 9, 7], [236, 206, 48, 13, 11], [262, 296, 18, 9, 5], [8, 322, 20, 10, 8]]: _pap(img, q[0], q[1], q[2], q[3], q[4])
	return _laag(img)

# ------------------------------------------------------------------ post op de grond

## De droge stand: brieven over het hele plein, hoog tegen de huizen, dun in het midden. Het looppad en de vijf kuilen blijven open.
static func post_grond(_p := {}) -> Art.Plaat:
	var img := Papier.leeg(270, 360)
	Papier.duin(img, 94, 152, 40, 13, 26, {"zaad": 31, "van": -0.4})                 # tegen de bakkerij
	Papier.duin(img, 34, 178, 36, 12, 20, {"zaad": 32, "van": -0.5})
	Papier.duin(img, 262, 164, 26, 12, 18, {"zaad": 33, "van": -0.5})
	Papier.duin(img, 266, 300, 20, 11, 15, {"zaad": 34})
	Papier.duin(img, 2, 262, 20, 11, 14, {"zaad": 35})
	Papier.duin(img, 262, 356, 30, 12, 16, {"zaad": 36})
	Papier.duin(img, 138, 366, 74, 16, 13, {"zaad": 37})
	Papier.duin(img, 270, 238, 16, 12, 14, {"zaad": 38})
	Papier.duin(img, 138, 200, 14, 8, 9, {"zaad": 39})
	for i in 96:
		var x := Ruis.punt(i, 41, 2) * 270.0
		var y := 128.0 + Ruis.punt(i, 42, 2) * 226.0
		if y < O.y + absf(x - O.x) / 2.0 + 5.0: continue
		var midden := Vector2((x - 158.0) / 62.0, (y - 284.0) / 56.0).length()
		var put := Vector2((x - 92.0) / 46.0, (y - 215.0) / 26.0).length()
		if midden < 1.0 or put < 1.0: continue
		if absf(x - (158.0 + (y - 118.0) * 0.18)) < 15.0 and y < 250.0: continue        # de weg omhoog
		Papier.plat(img, x, y, Ruis.punt(i, 43, 2) * PI, 7.6 + Ruis.punt(i, 44, 2) * 2.0, Papier.soort(i, 12), 0.05)
	_rustig(img, 0, 0)
	return _laag(img)

## Een brief die omlaag dwarrelt: 16 beeldjes die steeds lager liggen. zaad: welke kant hij op zwiept.
static func dwarrel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := k / 15.0
	var z: int = p.get("zaad", 1)
	var x := sin(t * TAU * 1.5 + z) * 13.0
	var y := lerpf(-float(p.get("hoog", 150)), 0.0, t)
	var hk := cos(t * TAU * 1.5 + z)
	var img := Papier.leeg(24, 20)
	if k < 15: Papier.vel(img, Vector2(12, 10), Vector2(8.0, hk * 3.4), Vector2(-hk * 2.0, 2.2 + 2.6 * absf(sin(t * TAU * 1.5 + z))), ["zegel", "lucht", "room", "blauw"][z % 4], 0.2)
	return Art.Plaat.new(img, roundi(x) - 12, roundi(y) - 10)

# ------------------------------------------------------------------ draden

## Een dunne grijze draad uit het gat in het hoopje, over de keien, over de rand en de put in. Punten in schermpixels vanaf de put.
static func molendraad(_p := {}) -> Art.Plaat:
	var img := Papier.leeg(120, 96)
	var o_ := Vector2(40, 60)
	var pt: Array = [[66, 26], [60, 19], [50, 17], [42, 11], [37, 3], [33, -4], [31, -13], [29, -21], [25, -25], [20, -24], [17, -17]]
	for i in pt.size() - 1:
		var a := Vector2(pt[i][0], pt[i][1])
		var b := Vector2(pt[i + 1][0], pt[i + 1][1])
		var v0 := Vector2(pt[maxi(0, i - 1)][0], pt[maxi(0, i - 1)][1])
		var v1 := Vector2(pt[mini(pt.size() - 1, i + 2)][0], pt[mini(pt.size() - 1, i + 2)][1])
		for t in 24:
			var q := o_ + a.cubic_interpolate(b, v0, v1, t / 24.0)
			Papier.stip(img, roundi(q.x), roundi(q.y), Palet.STEEN[5])
			if img.get_pixel(roundi(q.x), roundi(q.y) - 1).a < 0.5: Papier.stip(img, roundi(q.x), roundi(q.y) - 1, Palet.STEEN[1])
	return Art.Plaat.new(img, -int(o_.x), -int(o_.y))

static func woldraad(_p := {}) -> Art.Plaat:
	var img := Papier.leeg(270, 360)
	M5.wol(img, [[106, 314], [120, 330], [146, 338], [176, 333], [206, 338], [230, 322], [250, 304], [270, 290]], 2.0, 4)
	return _laag(img)

# ------------------------------------------------------------------ borden en ver weg

static func antwoord(_p := {}) -> Art.Plaat:
	return Teken.vel([".llllll.", "lawrwaal", "laaaaaal", "laiiiial", "laaaaaal", "laiiiaal", "laaaaaal", ".llllll."], {"l": Papier.LIJN, "a": WIT[0], "w": WIT[1], "r": Palet.ROOD[2], "i": Papier.INKT}, 3, -16)

## Een pijl naar links met een wagon erop.
static func wegwijzer(_p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 22, 2, H[4])
	Vorm.bx(v, 0, 22, 0, 2, 1, 2, H[2])
	Vorm.cil(v, 0, 0, 0, 3.2, 1, Palet.GRAS[3])
	var pl: Art.Plaat = M5.ruim(Art.bak(v), 16, 10, 16, 0)
	var kl := {"h": H[1], "H": H[3], "d": H[5], "r": Palet.ROOD[2], "R": Palet.ROOD[3], "w": WIT[0], "b": Palet.BLAUW[1], "k": H[5]}
	_op(pl.img, Teken.vel(["....ddddddddddddddddddddddd", "...dhhhhhhhhhhhhhhhhhhhhhhd", "..dhhhhhhhRRRRRRRRRRRhhhhhd", ".dhhhhhhhRrrrrrrrrrrrRhhhhd", "dhhhhhhhhhrbbrrwwrbbrhhhhhd", "dhhhhhhhhhrbbrrwwrbbrhhhhhd", ".dhhhhhhhhrrrrrwwrrrrhhhhhd", "..dhhhhhhhhkkhhhhhkkhhhhhHd", "...dHHHHHHHkkHHHHHkkHHHHHHd", "....ddddddddddddddddddddddd"], kl, -15, 0), -pl.dx, -pl.dy - 46)
	return pl

static func regenboog(_p := {}) -> Art.Plaat:
	var img := Papier.leeg(270, 360)
	var rij := [Palet.ROZE[2], Palet.HERFST[1], Palet.GEEL[1], Palet.MINT[1], Palet.BLAUW[1], Palet.LILA[1]]
	for y in range(40, 108): for x in range(120, 216):
		var d := Vector2(x - 168, (y - 108) * 1.0).length()
		if d < 34.0 or d >= 46.0: continue
		img.set_pixel(x, y, Color(rij[5 - int((d - 34.0) / 2.0)], 0.72))
	return _laag(img)

static func drup(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Papier.leeg(60, 60)
	for i in 5:
		var f := (k + i * 3) % 8
		var x: int = [4, 15, 28, 42, 55][i]
		var y0: int = [6, 12, 15, 12, 6][i]
		if f < 5: for j in 2: Papier.stip(img, x, y0 + f * 9 + j, Palet.WATER[j])
	return Art.Plaat.new(img, -30, 0)

## De kruin van een bloesemboom die boven de huizen uit komt. kleur: goud (met jong groen), rood, roze. weg: platen [Image, x, y] die ervoor staan (de gevels), vanaf het voetpunt.
static func boom(p := {}) -> Art.Plaat:
	var rij: Array = {"goud": [Palet.GEEL[0], Palet.GEEL[1], Palet.GEEL[1], Palet.GEEL[2], Palet.WILG[1], Palet.WILG[2], Palet.GEEL[3]], "rood": [Palet.ROZE[1], Palet.ROOD[0], Palet.ROOD[0], Palet.ROOD[1], Palet.ROZE[3], Palet.ROOD[2], Palet.ROOD[3]], "roze": Palet.BLOESEM}[p.get("kleur", "roze")]
	var v: Array = []
	Vorm.tak(v, Vector3(0, 0, 0), Vector3(0, 16, 0), 1.6, H[4])
	Vorm.loof(v, 0, 22, 0, 8.5, 7.5, 8.5, rij, {"zaad": 4})
	Vorm.loof(v, -5, 17, 4, 5.6, 4.6, 5.6, rij, {"zaad": 5})
	Vorm.loof(v, 6, 18, -4, 5.8, 5.0, 5.8, rij, {"zaad": 6, "licht": 0.1})
	return Art.bak(v)
