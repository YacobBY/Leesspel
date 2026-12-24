# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat al in dit verhaal zat voor de markt een nieuwe plaat kreeg, overgenomen zoals het was: de mat van Dons, de woordstenen, de kiezels, het stoeltje, het hoopje,
## wat uit je sneeuwdier kwam, en de stoet van vier uur.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Fig := preload("res://kern/figuren6.gd")
const Hol := preload("res://plekken/hol/modellen.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const KEI: Array = Hol.KEI
const ZACHT := [Color("#E6EDD8"), Color("#D2DDC2"), Color("#B9C8A9"), Color("#9AAB8E"), Color("#788C78")]
const DAMP := Color(0.07, 0.07, 0.47, 0.22)

## Plaatjes over elkaar: [[Plaat, dx, dy], ...] wordt een Plaat met hetzelfde voetpunt.
static func samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for i in lijst.size():
		var p: Art.Plaat = lijst[i][0]
		var q := Rect2i(p.dx + lijst[i][1], p.dy + lijst[i][2], p.img.get_width(), p.img.get_height())
		r = q if i == 0 else r.merge(q)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for l in lijst:
		var p: Art.Plaat = l[0]
		img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx + l[1], p.dy + l[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func niets(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een rond hoopje verse aarde met een donker gat erin, zo groot als Komma. beeld 0 ligt stil, 1 tot 3 een wolkje aarde dat opveert, 4 twee oogjes in het gat.
static func hoopje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var bol := 0.6 if k == 1 else 0.0
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length() / 5.4
			if d > 1.0 + (Ruis.punt(x, z, 4) - 0.5) * 0.22: continue
			var hoog := (1.0 - d * d) * 6.6 + (Ruis.punt(x, z, 6) - 0.5) * 1.3 + bol
			var g := Vector2(x - 0.6, z - 0.6).length()
			var h := maxi(1, roundi(hoog))
			if g < 2.6: h = maxi(1, h - 2)
			for y in range(maxi(0, h - 3), h):
				var c: Color = Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) * 5 + y, 3) % 3]
				if g < 2.6: c = Color("#59413F")
				elif g < 3.6 and y == h - 1: c = Palet.AARDE[0]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[-7, 2], [5, 5], [3, -7], [-3, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.AARDE[2])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if k in [1, 2, 3]:
		var wolk: Array = [["..bcb..", ".babab.", "bcaaacb", ".bcccb."], ["...bb....", ".bbaabb..", "baaaaaab.", "bcaaaacab", ".bcbbccb.", "..c...c..", ".c......c"], ["b...bb..b", "..b....b.", "b..bab..b", ".c.....c.", "...c.c...", "c.......c"]][k - 1]
		lijst.append([Teken.vel(wolk, {"a": Palet.AARDE[0], "b": Palet.AARDE[1], "c": Palet.AARDE[3]}, -4, -6), 1, [-10, -15, -20][k - 1]])
	if k == 4: lijst.append([Teken.vel(["w..w", "k..k"], {"w": WIT[0], "k": OOG}, -2, 0), 1, -8])
	return samen(lijst)

## Een woordsteen op de grond, zo groot als een koek. vorm: "rond" (wie), "hoekig" (wat hij doet), "zacht" (klein woord). Bovenop streepjes.
static func steen(v: Array, cx: float, cz: float, vorm: String, zaad := 0, y := 0) -> void:
	var rij: Array = ZACHT if vorm == "zacht" else KEI
	var n := v.size()
	match vorm:
		"rond": Vorm.ell(v, cx, y + 0.7, cz, 3.5, 2.2, 3.5, rij[1], {"e": 2.3, "ymin": y})
		"zacht": Vorm.ell(v, cx, y + 0.6, cz, 2.6, 2.0, 3.6, rij[1], {"e": 2.6, "ymin": y})
		_:
			for x in range(-3, 5):
				for z in range(-3, 4):
					if absi(x) + absi(z) > 5 + (zaad + (1 if x > 0 else 0)) % 2 or (x == -3 and z < 0): continue
					for h in 3: v.append({"x": roundi(cx) + x, "y": y + h, "z": roundi(cz) + z, "k": rij[1] if h == 2 else rij[2]})
	var hoog := {}
	for i in range(n, v.size()):
		var q := Vector2i(v[i]["x"], v[i]["z"])
		if not hoog.has(q) or v[hoog[q]]["y"] < v[i]["y"]: hoog[q] = i
	for q: Vector2i in hoog:
		var d := q - Vector2i(roundi(cx), roundi(cz))
		if d.x == -1 and absi(d.y) <= 1 or (d.x == 1 and d.y >= -1 - zaad % 2 and d.y <= 2 and d.y != 0): v[hoog[q]]["k"] = rij[4]
		elif d.x - d.y > 4: v[hoog[q]]["k"] = rij[0]

## Een groepje stenen met hun eigen schaduw in de plaat, dan is het overal hetzelfde beeld: [[x, z, vorm], ...].
static func stenen(p := {}) -> Art.Plaat:
	var v: Array = []
	var i := 0
	for q: Array in p.lijst:
		steen(v, q[0], q[1], q[2], i)
		i += 1
	return op_schaduw(Art.bak(v), p.lijst.map(func(q): return Vector2((q[0] - q[1]) * 2.0, q[0] + q[1])), Vector2(8, 4.5))

## Een zachte schaduw onder een plaat: om elk punt (px vanaf het voetpunt) een ovaal, iets naar links.
static func op_schaduw(pl: Art.Plaat, punten: Array, r: Vector2) -> Art.Plaat:
	var k := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height())
	for q: Vector2 in punten: k = k.merge(Rect2i(Vector2i((q - r).floor()) + Vector2i(-3, 0), Vector2i((r * 2.0).ceil()) + Vector2i(2, 2)))
	var img := Image.create_empty(k.size.x, k.size.y, false, Image.FORMAT_RGBA8)
	for y in k.size.y:
		for x in k.size.x:
			for q: Vector2 in punten:
				if ((Vector2(x + k.position.x + 0.5, y + k.position.y + 0.5) - q - Vector2(-2, 1)) / r).length() < 1.0:
					img.set_pixel(x, y, DAMP)
					break
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - k.position)
	return Art.Plaat.new(img, k.position.x, k.position.y)

## Vier heel kleine lichte kiezels op een rijtje; van dichtbij zijn het woorden. Op alle plekken hetzelfde beeld.
static func kiezels(_p := {}) -> Art.Plaat:
	return Teken.vel([
		"...........wwt..",
		".ttt......wttts.",
		"tktks.....sssS..",
		"sssS.tww....sS..",
		"....wtkkt.ttt...",
		"....sssssttktts.",
		".....sSS.sssss.."], {"w": WIT[0], "t": KEI[0], "k": KEI[3], "s": Color(KEI[2]), "S": Color(0.07, 0.07, 0.47, 0.22)}, -8, -4)

## Klein houten stoeltje (rug naar -x, dus zitten met je gezicht naar +x). Op de rug een lichte, kale plek in de vorm van een S. letter: de S zit er nog op (strand, aflevering 1). hoed: er ligt een blauwe punthoed met sterren op.
static func stoeltje(p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for q in [[-4, -4], [3, -4], [-4, 3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 5, 1, h[4])
	Vorm.bx(v, -4, 5, -4, 8, 1, 8, h[2])
	Vorm.bx(v, -4, 4, 3, 8, 1, 1, h[3])
	Vorm.bx(v, 3, 4, -4, 1, 1, 8, h[3])
	Vorm.bx(v, -4, 6, -4, 1, 13, 8, h[3])
	Vorm.bx(v, -4, 19, -3, 1, 1, 6, h[2])
	Vorm.verf(v, -4, -4, 6, 18, -4, -4, h[2])
	Vorm.verf(v, -4, -4, 6, 18, 3, 3, h[4])
	# de plek waar jaren een letter zat: licht hout, met twee spijkergaatjes. Rechts in beeld is -z.
	var s := ["###", "#..", "###", "..#", "###"]
	for r in 5:
		for a in 3: if s[r][a] == "#": Vorm.verf(v, -4, -4, 16 - r, 17 - r, 1 - a, 1 - a, h[0] if not p.get("letter", false) else Palet.BLAUW[3])
	if not p.get("letter", false): for q in [[8, 1], [8, -2]]: Vorm.verf(v, -4, -4, q[0], q[0], q[1], q[1], h[5])
	if p.get("hoed", false):
		Vorm.cil(v, 0, 6, 0, 4.6, 1, Palet.BLAUW[4])
		for j in 12:
			var n := v.size()
			Vorm.cil(v, 0.0 - j * 0.12, 7 + j, 0, 3.3 - j * 0.27, 1, Palet.BLAUW[3])
			for i in range(n, v.size()): if (int(v[i]["x"]) - int(v[i]["z"]) + j / 2 * 3 + 60) % 7 == 0 and j % 4 != 3: v[i]["k"] = Palet.GEEL[1]
	return v

## Het stoeltje met de S weer op de leuning.
static func stoeltje_s(_p := {}) -> Art.Plaat:
	var pl := Art.bak(stoeltje({}))
	var letter := ["..xxxx.", ".xx..xx", ".xx....", "..xxxx.", ".....xx", ".xx..xx", "..xxxx."]
	var img: Image = pl.img.duplicate()
	var hoek := Vector2i(-9 - pl.dx, -34 - pl.dy)                    # midden op de leuning; naar rechts loopt hij omhoog
	for y in range(-2, 10):
		for x in range(-1, 9):                                       # eerst het kale plekje en de spijkergaatjes weg
			var q := hoek + Vector2i(x, y - x / 2 + 2)
			if q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q).a > 0.5: img.set_pixelv(q, Palet.HOUT[2])
	for y in 7:
		for x in 7:
			if letter[y][x] == "x": img.set_pixelv(hoek + Vector2i(x, y - x / 2 + 3), Palet.BLAUW[4])
	return Art.Plaat.new(img, pl.dx, pl.dy)

## De mat van Dons: gevlochten, met franje. leeg: kaal met een krasje in de rand; soep: drie woordstenen erop; anders glinsterende streepjes (glans 0 tot 2).
static func mat(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v: Array = []
	for x in range(-6, 7):
		for z in range(-11, 12):
			var c: Color = Palet.ZAND[3 if (x + (z / 2)) % 2 else 2]
			if absi(x) == 6 or absi(z) >= 10: c = Palet.MINT[3]
			elif absi(x) == 5 or absi(z) == 9: c = Palet.ZAND[1]
			if absi(z) == 11: c = Palet.ZAND[1] if x % 2 else Palet.ZAND[4]
			v.append({"x": x, "y": 0, "z": z, "k": c})
	if stand == "":
		var g: int = p.get("glans", 0)
		for r: Array in [[-2, [[-7, -4], [-2, 3], [5, 7]]], [2, [[-6, -1], [1, 6]]]]:
			for w: Array in r[1]:
				for z in range(w[0], w[1] + 1):
					for dx in 2: Vorm.verf(v, r[0] + dx, r[0] + dx, 0, 0, z, z, Palet.GEEL[0] if posmod(z * 2 + g * 3 + r[0], 9) == 0 else Palet.HOUT[5])
	if stand == "leeg":
		for q in [[3, -8], [3, -6], [4, -7], [5, -7], [3, -3], [3, -1], [4, -3], [4, -2], [4, -1], [5, -2]]: Vorm.verf(v, q[0], q[0], 0, 0, q[1], q[1], Palet.HOUT[4])
	if stand == "soep":
		steen(v, 0, 7, "rond", 0, 1)
		steen(v, 0, -1, "zacht", 0, 1)
		steen(v, 0, -8, "hoekig", 1, 1)
	return op_schaduw(Art.bak(v), [Vector2(-10, 5), Vector2(8, -3)], Vector2(16, 9))

## De zonnebloem die uit het zaadje kwam: zo hoog als de put. 1 en 2: hij buigt.
static func zonnebloem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(70, 118)
	var top := Vector2([38, 27, 17][k], [24, 27, 36][k])
	t.slinger([[36, 114], [37, 84], [36 - k * 1.5, 56], [top.x + 1, top.y + 6]], 4.4, Palet.LOOF, {"toon": 4})
	for q in [[37, 96, 14, -1], [36, 82, 15, 1], [36 - k, 66, 12, -1], [36 - k * 2, 54, 10, 1]]:
		var s: float = q[3]
		t.vh([[q[0], q[1]], [q[0] + s * q[2] * 0.5, q[1] - 7], [q[0] + s * q[2], q[1] - 2], [q[0] + s * q[2] * 0.7, q[1] + 4]], Palet.LOOF, {"toon": 2 if s > 0 else 3})
		t.st([[q[0] + s * 2, q[1] - 1], [q[0] + s * q[2] * 0.75, q[1] - 2]], 1, [Palet.LOOF[4]], {"lijn": false, "glad": true})
	for i in 14:
		var h := TAU * i / 14.0
		t.ov(top.x + cos(h) * 13.0, top.y + sin(h) * 13.0, 6.4, 3.6, Palet.GEEL, {"toon": 2 + i % 2, "hoek": rad_to_deg(h)})
	for i in 14:
		var h := TAU * (i + 0.5) / 14.0
		t.ov(top.x + cos(h) * 10.5, top.y + sin(h) * 10.5, 5.4, 3.0, Palet.GEEL, {"toon": 1, "hoek": rad_to_deg(h)})
	t.ov(top.x, top.y, 9.5, 9.5, Palet.AARDE, {"toon": 4, "bol": true})
	t.verf(Rect2i(int(top.x) - 9, int(top.y) - 9, 19, 19), func(x: int, y: int, c: Color): return Palet.AARDE[2] if (x + y) % 3 == 0 and (x - y) % 3 == 0 and Vector2(x - top.x, y - top.y).length() < 7.5 else c)
	t.ov(37, 114, 9, 2.8, Palet.AARDE, {"toon": 3})
	t.zet(26, 109, ["g..g", "gGgG", ".GG."])
	t.zet(43, 110, ["g..g", "gGgG", ".GG."])
	return Art.Plaat.new(t.klaar(), -37, -114)

## Het belletje: de tak werd een boompje, en het belletje hangt er nog. 1 en 2: het luidt.
static func belboom(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.tak(v, Vector3(0, 0, 0), Vector3(1, 13, 0), 1.0, Palet.HOUT[4])
	Vorm.tak(v, Vector3(1, 10, 0), Vector3(8, 16, -6), 0.4, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 12, 0), Vector3(-4, 17, 4), 0.4, Palet.HOUT[4])
	Vorm.loof(v, 0, 21, 1, 6.6, 5.6, 6.6, Palet.LOOF, {"zaad": 4, "licht": 0.05})
	Vorm.loof(v, 6, 19.5, -6, 4.2, 3.6, 4.2, Palet.LOOF, {"zaad": 7, "licht": 0.1})
	for q in [[-3, 0, 2], [3, 0, 3], [2, 0, -3]]: Vorm.ell(v, q[0], 0.6, q[2], 2.0, 1.4, 2.0, Palet.GRAS[3])
	var t := Penseel.new(28, 30)
	var dx: float = [0, -4, 4][k]
	t.st([[14, 0], [14 + dx * 0.5, 10]], 1.2, [Palet.ROOD[2]], {"lijn": false, "glad": true})
	t.vh([[14 + dx * 0.5 - 2, 9], [14 + dx * 0.5 + 2, 9], [14 + dx + 6.5, 21], [14 + dx - 6.5, 21]], Palet.GEEL, {"toon": 2})
	t.ov(14 + dx, 21, 7.4, 2.0, Palet.GEEL, {"toon": 3})
	t.ov(14 + dx * 1.7, 23.6, 2.0, 2.0, Palet.GEEL, {"toon": 4})
	return samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -14, 0), 25, -25]])

## Het nest in het gras: drie dikke mussen op de rand. 1 een zingt, 2 en 3 ze vliegen op.
static func mussennest(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d > 10.4: continue
			var h: int = 5 if d > 6.4 else 2
			if d > 9.2: h = 3
			for y in h: v.append({"x": x, "y": y, "z": z, "k": [Palet.HOUT[4], Palet.HOUT[3], Palet.ZAND[4], Palet.HOUT[5]][Ruis.heel((x + z) >> 1, y + (x - z), 5) % 4] if d > 6.4 else Palet.ZAND[3]})
	for i in 14:
		var h := TAU * i / 14.0
		Vorm.bx(v, cos(h) * 11.0, 0, sin(h) * 11.0, 1, 2 + i % 3, 1, Palet.GRAS[3 + i % 3])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var mus := func(vlucht: bool, zingt: bool, links: bool) -> Art.Plaat:
		var t := Penseel.new(26, 24)
		var b := [Color("#D9A877"), Color("#C08D62"), Color("#A27150"), Color("#835A45")]
		if vlucht: t.ov(9, 6, 4.0, 7, b, {"toon": 2, "hoek": -30.0})
		t.vh([[1, 12], [7, 13], [7, 17], [2, 15]], b, {"toon": 3})
		t.ov(13, 14, 8.0, 7.2, b, {"toon": 1, "bol": true})
		t.ov(15.5, 17, 5.0, 4.0, WIT, {"toon": 1, "lijn": false})
		t.ov(17, 9, 5.2, 4.8, b, {"toon": 2, "bol": true})
		t.ov(19, 11.2, 2.6, 2.0, WIT, {"toon": 0, "lijn": false})
		t.vh([[21.4, 8], [25.4, 9.6 if not zingt else 7.4], [21.4, 11]], Palet.GEEL, {"toon": 3})
		t.stip([[18, 8], [18, 9], [19, 8], [19, 9]], OOG)
		t.stip([[19, 8]], WIT[0])
		t.ov(10, 14, 4.6, 3.4, b, {"toon": 3, "hoek": 20.0} if not vlucht else {"toon": 2, "hoek": 60.0})
		var img := t.klaar()
		if links: img.flip_x()
		return Art.Plaat.new(img, -13, -22)
	var waar: Array = [[-19, 2, true], [2, 8, false], [19, -2, false]] if k < 2 else ([[-26, -16, true], [0, -22, false], [24, -20, false]] if k == 2 else [[-40, -44, true], [4, -56, false], [38, -48, false]])
	for i in 3: lijst.append([mus.call(k >= 2, k == 1 and i == 1, waar[i][2]), waar[i][0], waar[i][1]])
	return samen(lijst)

## De gasten van vier uur, van links naar rechts lopend, Tinus voorop: twee rijen, elk met een gebreide pet. Voetpunt = het midden van de stoet, op de voorste rij.
static func stoet(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijst: Array = []
	for g: Array in [["giraf", 58, -9], ["opa", -4, -10], ["boswachter", -62, -9], ["tinus", 104, 0], ["kuiken", 76, 2], ["rem", 28, 0], ["egel", -30, 1], ["chef", -92, 0]]:
		var i := lijst.size()
		lijst.append([Fig.stoetgast({"wie": g[0], "beeld": (k + i) % 2}), g[1], g[2]])
	return samen(lijst)
