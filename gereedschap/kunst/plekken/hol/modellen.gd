# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in het hol van Stoer staat en hangt. Wat aan de ronde wand hangt is recht van voren getekend (Penseel), wat op de vloer staat is van voxels.
## Hij doet alles op de tast: alles heeft een randje, een ribbel of een krasje. Niets is rood, behalve de zegels in de doos.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Helm := preload("res://kern/mol_helm.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const STAAN := {"speler": [57, 89, 0], "maatje": [68, 109, 0], "gast": [36, 68, 0], "lamp": [100, 47, 3], "rug": [100, 79, 3], "steen": [80, 44, 0]}
const HAKEN := [[-27, -61], [5, -61], [-27, -29], [5, -29], [41, -52]]      ## waar de vijf haakjes hangen, in px vanaf middenonder van de kast
const HOEDEN := ["punt", "oren", "hoog", "kijker", "imker"]
const STOF := [Color("#FFF6DC"), Color("#F9E4B0"), Color("#EFCB86"), Color("#D6A868"), Color("#AC7E50"), Color("#8E6644")]      ## het okerlinnen van de kap, zoals KAP in tas/afl6.gd (daar tekent FIGUREN de kap die hij op heeft)
const JUTE := [Color("#F0D8A8"), Color("#DFC08E"), Color("#CBA776"), Color("#B28C62"), Color("#927050"), Color("#6F5444")]
const KEI := [Color("#EFEAE6"), Color("#D9D2D1"), Color("#BFB7BC"), Color("#A19AA6"), Color("#7F7888")]

const VERF := [Color("#DCE6B4"), Color("#C6D49C"), Color("#AFC088"), Color("#93A676"), Color("#768A66"), Color("#5B6E57")]      ## de kast: zacht mosgroen, afgesleten

const LEVEND := ["damp", "stofjes"]

static func tabel() -> Dictionary:
	return {"kast": kast, "haak": haak, "planken": planken, "bezem": bezem, "mooiste": mooiste, "tekening": tekening, "kaarsnis": kaarsnis, "kaars": kaars, "blikje": blikje, "gaatje": gaatje,
		"putwand": putwand, "gat_dak": gat_dak, "stronktafel": stronktafel, "theepot": theepot, "kopje": kopje, "plankje": plankje, "bed": bed, "zak": zak, "doos": doos,
		"schep": schep, "kap_los": kap_los, "kap_val": kap_val, "kap_staat": kap_staat, "stofjes": stofjes, "aardrand": aardrand,
		"niets": func(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)}

static func _plaat(t: Penseel, dx: int, dy: int, omlijn := true) -> Art.Plaat:
	return Art.Plaat.new(t.klaar(omlijn), dx, dy)

## Plaatjes over elkaar met hetzelfde voetpunt: [[Plaat, dx, dy], ...].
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

# ------------------------------------------------------------------ woordstenen

## Een steen met een woord erin gekrast, van voren: vorm 0 rond (wie), 1 hoekig (wat hij doet), 2 zacht (klein woord). b breed, streepjes donker.
static func _steen(t: Penseel, x: float, y: float, vorm: int, zaad := 0) -> void:
	match vorm:
		0:
			t.ov(x, y - 4.5, 5.5, 4.5, KEI, {"bol": true, "toon": 1})
			t.stip([[x - 2, y - 5], [x - 1, y - 5], [x + 1, y - 5], [x - 2, y - 3], [x - 1, y - 3], [x, y - 3]], KEI[4])
		1:
			t.vh([[x - 5.5, y], [x - 6, y - 6], [x - 2, y - 9.5], [x + 5, y - 8], [x + 6, y - 2], [x + 4, y]], KEI, {"toon": 1})
			t.stip([[x - 3, y - 5], [x - 2, y - 5], [x, y - 5], [x + 1, y - 5], [x + 2, y - 5], [x - 2, y - 3], [x - 1, y - 3]], KEI[4])
		_:
			t.bk(x - 6, y - 6, x + 6, y, [Color("#E6EDD8"), Color("#D2DDC2"), Color("#B9C8A9"), Color("#9AAB8E"), Color("#788C78")], {"rond": 3, "toon": 1})
			t.stip([[x - 2, y - 4], [x - 1, y - 4], [x + 1, y - 4], [x + 2, y - 4]], Color("#788C78"))
	if zaad % 3 == 1: t.stip([[int(x) + 3, int(y) - 7]], WIT[0])

# ------------------------------------------------------------------ aan de wand

## Drie lage planken, 52 x 58. Op elke plank liggen de stenen van een soort bij elkaar. Op de onderste het stuk van de slaapsteen, met de blauwe krul. leeg: alles weer thuis.
static func planken(p := {}) -> Art.Plaat:
	var t := Penseel.new(60, 72)
	for x in [5, 52]: t.bk(x, 6, x + 3, 68, Palet.HOUT, {"toon": 4})
	var leeg: bool = p.get("leeg", false)
	for r in 3:
		var y := 24 + r * 20
		t.bk(3, y, 57, y + 4, Palet.HOUT, {"toon": 3})
		t.bk(3, y + 4, 57, y + 5.4, Palet.HOUT, {"toon": 4, "glad": true, "lijn": false})
		for i in 9: t.stip([[6 + i * 6, y + 1]], Palet.HOUT[4])                       # ribbels: zo voelt hij welke plank het is
		for i in r + 1: t.ov(28.0 + i * 5 - r * 2.5, y + 2.4, 1.3, 1.3, Palet.HOUT, {"toon": 4, "lijn": false, "glad": true})
	if leeg:
		t.zet(14, 58, [".s.", "sSs"])
		return _plaat(t, -30, -70)
	_steen(t, 15, 24, 0, 1)
	_steen(t, 28, 24, 0)
	_steen(t, 46, 24, 0, 1)
	_steen(t, 16, 44, 1)
	_steen(t, 15, 64, 2)
	_steen(t, 29, 64, 2, 1)
	# het stuk van de slaapsteen: grijs, afgebroken, met het eind van een blauwe windkrul
	t.vh([[31, 44], [30, 35], [35, 29], [45, 30], [50, 37], [49, 44]], Palet.STEEN, {"toon": 1})
	t.zet(34, 32, ["..bbbb..", ".b....b.", "....bb.b", ".b..b..b", "..bbb.b."], {"b": Palet.BLAUW[4]})
	t.stip([[35, 41], [36, 41], [38, 41], [39, 41], [40, 41], [42, 41], [43, 41]], Palet.STEEN[5])
	return _plaat(t, -30, -70)

## Het hoogste plankje, met een steen helemaal alleen: die durft hij niet te voelen. Er steekt een sprietje uit, als van een bezem.
static func bezem(p := {}) -> Art.Plaat:
	var t := Penseel.new(28, 26)
	t.st([[6, 25], [9, 18]], 2, Palet.HOUT, {"toon": 4})
	t.st([[22, 25], [19, 18]], 2, Palet.HOUT, {"toon": 4})
	t.bk(2, 15, 26, 19, Palet.HOUT, {"toon": 2})
	if p.get("leeg", false): return _plaat(t, -14, -18)
	t.vh([[7, 15], [6, 9], [9, 4], [17, 3], [21, 8], [21, 15]], KEI, {"toon": 1})
	t.stip([[10, 8], [11, 8], [12, 8], [14, 8], [15, 8], [17, 8], [18, 8], [10, 11], [11, 11], [13, 11], [14, 11]], KEI[4])
	return _plaat(t, -14, -18)

## De mooiste plek: een rond nisje met een randje van kiezels. soort: "koek" = een koek op een schoteltje, met een hap eruit; "leeg" = alleen een kleedje.
static func mooiste(p := {}) -> Art.Plaat:
	var t := Penseel.new(32, 32)
	t.ov(16, 16, 14.5, 14, Palet.HOUT, {"toon": 2})
	t.ov(16, 16, 12, 11.5, [Color("#8A5F4B"), Color("#7A5345"), Color("#69473F"), Color("#5C3F3B")], {"toon": 2, "bol": true})
	for i in 14:
		var h := TAU * i / 14.0
		t.ov(16 + cos(h) * 13.4, 16 + sin(h) * 12.9, 1.9, 1.7, Palet.ZAND, {"toon": 1 + i % 2, "lijn": false})
	t.vh([[7, 24], [25, 24], [22, 28], [10, 28]], Palet.MINT, {"toon": 1})
	t.stip([[11, 27], [14, 27], [17, 27], [20, 27]], WIT[0])
	if p.get("soort", "koek") == "koek":
		t.ov(16, 23.5, 8, 2.6, WIT, {"toon": 1})
		t.ov(16, 16.5, 6.8, 6.8, Palet.HERFST, {"toon": 2, "bol": true})
		t.stip([[13, 14], [17, 13], [19, 18], [14, 19], [17, 17], [12, 17]], Palet.AARDE[5])
		for q in [[22.5, 10.5, 2.6], [19.8, 9.0, 2.0], [23.8, 13.6, 2.0]]: t.ov(q[0], q[1], q[2], q[2], [Color("#69473F")], {"toon": 0, "lijn": false, "glad": true})
	else:
		t.ov(16, 23.0, 6, 1.6, Palet.MINT, {"toon": 2, "lijn": false})
	return _plaat(t, -16, -16)

## Jouw tekening boven het bed, op zijn kop vastgeprikt: een mol met een heel lange staart (en de zon onderaan).
static func tekening(_p := {}) -> Art.Plaat:
	var t := Penseel.new(28, 34)
	t.bk(3, 4, 25, 30, WIT, {"toon": 0, "hoek": 3.0})
	t.zet(6, 8, [
		"g.g.g.gg.g.g.g.g",
		"................",
		"....d....d......",
		"...ddd..ddd..d..",
		"..dddddddddd..d.",
		"..ddddddddddd.d.",
		"..bdddddddd...d.",
		".bbbpddd.....d..",
		".bbbb.......d...",
		"..bb.....ddd....",
		"................",
		"...yy...........",
		"..yyyy....y.y...",
		"..yyyy...y...y..",
		"...yy...........",
		"................"], {"d": Palet.GROT[2], "b": Palet.BLAUW[3], "p": Palet.ROZE[2], "y": Palet.GEEL[2], "g": Palet.LOOF[3]})
	t.ov(14, 5.5, 1.8, 1.8, Palet.HOUT, {"toon": 3})
	return _plaat(t, -14, -30)

## Een kaars: in een nisje ("nis"), of los op een schoteltje. Vast in de achtergrond; in de schemer uit.
static func kaars(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	if p.get("soort", "") == "nis": return _nis(aan, 0)
	var t := Penseel.new(12, 24)
	var h := 8 if p.get("soort", "") == "kort" else 13
	t.ov(6, 22, 5, 1.6, Palet.STEEN, {"toon": 2})
	t.bk(4, 22 - h, 8, 22, WIT, {"toon": 1})
	t.stip([[4, 24 - h], [4, 25 - h], [4, 27 - h]], WIT[3])
	if aan: t.zet(4, 17 - h, [".v..", ".vv.", "vllv", ".lv."], {"v": Palet.VUUR, "l": Palet.LICHT})
	else: t.stip([[6, 21 - h]], Palet.AARDE[5])
	return _plaat(t, -6, -23)

## Het kaarsje van je geheim: hetzelfde nisje met een potje, en dat brandt ook in de schemer. Vier beeldjes.
static func kaarsnis(p := {}) -> Art.Plaat: return _nis(not p.get("uit", false), int(p.get("beeld", 0)), true)

static func _nis(aan: bool, k: int, pot := false) -> Art.Plaat:
	var t := Penseel.new(20, 26)
	t.vh([[2, 24], [2, 10], [5, 4], [10, 2], [15, 4], [18, 10], [18, 24]], [Color("#7A5345"), Color("#69473F"), Color("#5C3F3B")], {"toon": 1})
	if aan:
		t.ov(10, 11.5, 6, 7, [Color("#A87552"), Color("#C08A5C")], {"toon": 0, "lijn": false, "glad": true})
		t.ov(10, 11, 4, 5, [Color("#DDA766")], {"toon": 0, "lijn": false, "glad": true})
	t.bk(1, 23, 19, 25, Palet.ROTS, {"toon": 2})
	if pot: t.bk(5, 18, 15, 23, Palet.BLAUW, {"rond": 2, "toon": 2})
	t.bk(8, 15 if pot else 14, 12, 23 if not pot else 18, WIT, {"toon": 1})
	t.stip([[8, 16], [8, 17]], WIT[3])
	if aan:
		t.zet(8, 6 if not pot else 7, [[".v..", ".vv.", "vllv", "vllv", ".vv."], ["..v.", ".vv.", ".llv", "vllv", ".vv."], [".v..", ".v..", "vlv.", "vllv", ".vv."], ["....", ".vv.", "vllv", "vllv", ".vv."]][k % 4], {"v": Palet.VUUR, "l": Palet.LICHT})
	else: t.stip([[10, 13], [10, 12]], Palet.AARDE[5])
	return _plaat(t, -10, -24)

## Een blikje aan een pen in de wand. De draad gaat niet door het dak, maar opzij: door het gaatje in de wand van de put (zie gaatje).
static func blikje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(20, 34)
	t.st([[10, 6], [10, 17]], 1.8, DRAAD, {"toon": 1, "lijn": false})
	t.bk(4, 15, 16, 30, Palet.MINT, {"rond": 1.5, "toon": 2})
	t.bk(4, 19, 16, 25, WIT, {"toon": 1, "lijn": false})
	t.zet(7, 20, ["b.b.b.", ".bb.bb"], {"b": Palet.BLAUW[3]})
	t.ov(10, 30, 5.6, 2.2, Palet.AARDE, {"toon": 5, "glad": true})
	t.stip([[14, 17], [14, 18]], WIT[0])
	t.ov(10, 5, 2.8, 2.8, Palet.HOUT, {"toon": 2, "bol": true})
	return _plaat(t, -10, -32)

## Het ronde gaatje in de natte wand van de put, met verse aarde aan de rand, en de grijze draad van het blikje die erin verdwijnt: hetzelfde gaatje en dezelfde draad als onder in de
## put (plekken/putbodem), maar dan van deze kant. Voetpunt = het midden van het gaatje; `pen` = waar het blikje hangt, van daaruit gerekend.
const GAATJE := Vector2i(251, 139)
const DRAAD := [Color("#F2F0F4"), Color("#D6D3DE"), Color("#B9B6C4"), Color("#6F6E82")]
static func gaatje(p := {}) -> Art.Plaat:
	var pen: Array = p.get("pen", [-37, -58])
	var t := Penseel.new(64, 96)
	var m := Vector2(44, 70)
	for q in [[-9, 6, 3.2], [-6, 9, 3.4], [-1, 10.5, 3.0], [5, 9.4, 3.2], [9.5, 5, 2.8], [10.6, -1, 2.6], [8.6, -6.6, 2.8], [3, -9.6, 2.8], [-3, -9.8, 2.6], [-8.6, -6, 2.8], [-10.8, 0, 2.6]]:
		t.ov(m.x + q[0], m.y + q[1] * 0.96, q[2], q[2] * 0.86, Palet.AARDE, {"toon": 1 + int(absf(q[0] * 3.0 + q[1])) % 3, "bol": true})
	t.ov(m.x, m.y, 9.4, 9.0, [Color("#664A5B"), Color("#4A3F5B"), Color("#363353"), Color("#2B2A46")], {"toon": 2, "glad": true})
	t.ov(m.x + 2.0, m.y - 0.6, 6.0, 5.6, [Color("#2B2A46")], {"lijn": false, "glad": true})
	for q in [[-5, 14, 1.6], [-7.4, 18.4, 1.3], [-3, 19.6, 1.0]]: t.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.8, Palet.AARDE, {"toon": 2})
	# de draad: van de pen, met een boog naar beneden, over de rand het donker in
	var baan := [[m.x + pen[0] + 2, m.y + pen[1] - 1], [m.x + pen[0] + 9, m.y + pen[1] + 3], [m.x - 18, m.y - 36], [m.x - 13, m.y - 18], [m.x - 6, m.y - 7], [m.x + 2, m.y + 1]]
	t.slinger(baan.map(func(q): return [q[0], q[1] + 1.4]), 1.6, [DRAAD[3]], {"lijn": false})
	t.slinger(baan, 2.0, [DRAAD[0]], {"lijn": false})
	t.verf(Rect2i(0, 0, 64, 96), func(x: int, y: int, k: Color): return DRAAD[2] if k == DRAAD[0] and (x + y * 2) % 7 < 2 else k)
	return _plaat(t, -int(m.x), -int(m.y))

const KB := 78
const KH := 78
## De kast: een houten kast met een ronde kap, vanbinnen vier plekken, en de deur wijd open met een vijfde. 0 open, 1 en 2 de deur zwaait piepend dicht,
## 3 heel laag zit nog een zesde haakje met een piepklein hoedje, 4 een oorwurm kijkt, 5 en 6 hij heeft het op en danst.
static func kast(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(120, 100)
	var x0 := 12
	var y1 := 94
	# de romp
	t.bk(x0, y1 - 74, x0 + 70, y1, VERF, {"toon": 2})
	t.vh([[x0 - 3, y1 - 72], [x0 + 5, y1 - 80], [x0 + 20, y1 - 85], [x0 + 50, y1 - 85], [x0 + 65, y1 - 80], [x0 + 73, y1 - 72]], VERF, {"toon": 2})
	t.bk(x0 - 3, y1 - 74, x0 + 73, y1 - 71, VERF, {"toon": 1})
	for i in 8: t.stip([[x0 + 7 + i * 8, y1 - 77], [x0 + 8 + i * 8, y1 - 77], [x0 + 8 + i * 8, y1 - 78]], VERF[4])
	var binnen := [Palet.AARDE[3], Palet.AARDE[4], Palet.AARDE[5]]
	t.bk(x0 + 4, y1 - 70, x0 + 66, y1 - 6, binnen, {"toon": 1})
	t.verf(Rect2i(x0 + 5, y1 - 69, 60, 62), func(x: int, y: int, c: Color): return c.darkened(0.10) if y < y1 - 65 or x < x0 + 8 else (c.darkened(0.06) if (x - x0) % 12 == 0 else c))
	t.bk(x0 + 4, y1 - 39, x0 + 66, y1 - 36, VERF, {"toon": 3})
	t.bk(x0 - 2, y1 - 6, x0 + 72, y1, VERF, {"toon": 2})
	t.verf(Rect2i(x0 - 4, y1 - 86, 80, 90), func(x: int, y: int, c: Color): return Palet.HOUT[2] if c in [VERF[2], VERF[1]] and Ruis.vlek(x, y * 0.6, 4.0, 14) > 0.84 else c)
	t.ov(x0 + 9, y1 + 1, 4, 2.6, Palet.HOUT, {"toon": 4})
	t.ov(x0 + 61, y1 + 1, 4, 2.6, Palet.HOUT, {"toon": 4})
	# de deur: de binnenkant naar ons toe, of half dicht
	var db: int = [34, 22, 9, 34, 34, 34, 34][k]
	var dx := x0 + 70
	t.vh([[dx, y1 - 72], [dx + db, y1 - 68], [dx + db, y1 + 3], [dx, y1 - 2]], VERF, {"toon": 1})
	if db > 12:
		t.vh([[dx + 3, y1 - 67], [dx + db - 3, y1 - 63.5], [dx + db - 3, y1 - 4], [dx + 3, y1 - 8]], VERF, {"toon": 2})
		t.verf(Rect2i(dx + 4, y1 - 64, db - 8, 56), func(x: int, y: int, c: Color): return c.lerp(VERF[3], 0.6) if Ruis.vlek(x * 3.0, y * 0.4, 4.0, 3) > 0.66 else c)
	for y in [y1 - 60, y1 - 14]: t.bk(dx - 2, y, dx + 2, y + 4, Palet.STEEN, {"toon": 3})
	# het zesde haakje, heel laag naast de onderste plank
	var z := Vector2i(x0 + 59, y1 - 17)
	if k >= 3:
		t.stip([[z.x, z.y], [z.x, z.y + 1], [z.x + 1, z.y + 2]], Palet.GEEL[2])
		if k in [3, 4]: _hoedje(t, z.x - 1, z.y + 5)
		if k >= 4:
			var ox := z.x - 12 if k == 4 else z.x - 11
			var oy := y1 - 7 - (2 if k == 6 else 0)
			t.ov(ox, oy - 1.5, 3.0, 2.0, Palet.HERFST, {"toon": 4})
			t.ov(ox + 0.5, oy - 5.5, 3.0, 3.0, Palet.HERFST, {"toon": 3, "bol": true})
			t.stip([[ox - 1, oy - 6], [ox + 1, oy - 6]], OOG)
			t.stip([[ox - 4, oy - 2], [ox - 5, oy - 3], [ox - 5, oy - 5], [ox + 4, oy - 2], [ox + 5, oy - 3], [ox + 5, oy - 5]], Palet.HERFST[5])
			if k >= 5: _hoedje(t, ox, oy - 8)
			else: t.stip([[ox - 2, oy - 9], [ox - 3, oy - 10], [ox + 2, oy - 9], [ox + 3, oy - 10]], Palet.HERFST[5])
	return _plaat(t, -x0 - 35, -y1 - 2)

static func _hoedje(t: Penseel, x: int, y: int) -> void:
	t.zet(x - 3, y - 4, ["..ggg..", "..gGG..", "..www..", "hgggggG"], {"g": Palet.LILA[2], "G": Palet.LILA[3], "w": Palet.GEEL[1], "h": Palet.LILA[1]})

## Een haakje, en eraan een hoed (leeg = niets). Een voor een zijn ze van jou: de sterren, de oren, de hoge, die met de kijker, die met de sluier.
static func haak(p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 34)
	t.ov(17, 7, 2.6, 2.6, Palet.HOUT, {"toon": 1})
	t.st([[17, 7], [17, 11], [19, 12.5], [21, 11]], 1.8, Palet.GEEL, {"toon": 3})
	match p.get("hoed", ""):
		"punt":
			t.vh([[17, 5], [20, 9], [25.5, 25], [8.5, 25]], Palet.BLAUW, {"toon": 3})
			t.ov(17, 26, 13, 3.4, Palet.BLAUW, {"toon": 3})
			t.st([[8, 24], [17, 25.4], [26, 24]], 2, Palet.GEEL, {"toon": 2, "lijn": false})
			for q in [[16, 12], [13, 18], [20, 19], [17, 21]]: t.stip([[q[0], q[1] - 1], [q[0] - 1, q[1]], [q[0], q[1]], [q[0] + 1, q[1]], [q[0], q[1] + 1]], Palet.GEEL[1])
		"oren":
			t.ring(17, 24, 9.5, 8, 2.6, Palet.BLAUW, {"toon": 2, "van": 180.0, "tot": 360.0})
			for q in [[11.5, -10.0], [22.5, 10.0]]:
				t.ov(q[0], 12.5, 3.8, 9.5, Palet.ROTS, {"toon": 1, "hoek": q[1]})
				t.ov(q[0], 13.5, 1.7, 6.6, Palet.ROZE, {"toon": 1, "hoek": q[1], "lijn": false})
		"hoog":
			t.vh([[9.5, 7], [24.5, 7], [23.5, 25], [10.5, 25]], Palet.LILA, {"toon": 4})
			t.ov(17, 7.5, 7.5, 2.2, Palet.LILA, {"toon": 3})
			t.ov(17, 26, 12.5, 3.2, Palet.LILA, {"toon": 4})
			t.bk(10.4, 19, 23.8, 23, Palet.MINT, {"toon": 1, "lijn": false})
		"kijker":
			t.ov(17, 25.5, 13, 3.6, Palet.LOOF, {"toon": 4})
			t.ov(17, 19, 8.6, 8, Palet.LOOF, {"toon": 4, "bol": true})
			t.bk(8.6, 21, 25.4, 23.6, Palet.HOUT, {"toon": 3, "lijn": false})
			t.st([[16, 17], [26, 8]], 4.6, Palet.GEEL, {"toon": 3})
			t.st([[23.5, 10.2], [27, 7]], 6, Palet.GEEL, {"toon": 2})
			t.ov(27.6, 6.6, 2.2, 2.8, Palet.BLAUW, {"toon": 0, "hoek": 45.0})
		"imker":
			t.bk(7.5, 17, 26.5, 31, [Color("#FFFFFF"), WIT[1], WIT[2], WIT[3]], {"rond": 4, "toon": 2})
			t.verf(Rect2i(8, 18, 18, 13), func(x: int, y: int, c: Color): return c if (x + y) % 3 else WIT[4])
			t.ov(17, 17, 13.5, 3.6, Palet.ZAND, {"toon": 2})
			t.ov(17, 11.5, 7.8, 6.6, Palet.ZAND, {"toon": 1, "bol": true})
			t.bk(9.6, 13, 24.4, 15.4, Palet.HOUT, {"toon": 3, "lijn": false})
	return _plaat(t, -17, -7)

## De natte ronde buitenkant van de put, die door de wand steekt; voetpunt = de rechter benedenhoek. 0 stil, 1 een klop van binnen, 2 een kier, 3 tot 5 een arm van de inktvis met een kopje.
static func putwand(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const BR := 52
	const HO := 168
	var img := Image.create_empty(BR, HO, false, Image.FORMAT_RGBA8)
	var straal := 62.0
	var hart := 72.0
	for x in BR:
		var u := (x + 0.5 - hart) / straal
		if absf(u) >= 1.0: continue
		var bol := sqrt(1.0 - u * u)
		var boog := bol * 20.0                                     # lagen steen buigen naar ons toe
		var ho := asin(u) * straal
		var onder := HO - 34 + boog
		for y in HO:
			var top := 6.0 + (Ruis.vlek(x, 0, 6.0, 5) - 0.5) * 7.0 + (1.0 - bol) * 26.0
			if y > onder or y < top: continue
			var yy := y - boog
			var rij := floori(yy / 14.0)
			var breed := 23.0
			var s := ho + 200.0 + (breed / 2.0 if posmod(rij, 2) else 0.0)
			var nr := floori(s / breed)
			var sx := fposmod(s, breed)
			var sy := fposmod(yy, 14.0)
			var toon := 1.8 + (Ruis.punt(nr, rij, 3) - 0.5) * 1.3 - u * 0.8 - 0.5
			if sx < 1.3 or sy < 1.3: toon = 4.6
			elif sy < 2.8 or sx > breed - 2.2: toon -= 0.8
			elif sy > 11.6: toon += 0.8
			if u < -0.86: toon += 1.2
			toon += 0.3 if (x + y) % 2 else 0.0
			if k == 1 and rij == 5 and sx >= 1.3 and sy >= 1.3: toon -= 1.0
			var c: Color = Palet.STEEN[clampi(int(toon), 0, 5)].lerp(Palet.GROT[2], 0.16)
			var mos := Ruis.wolk(ho * 1.6 + 60.0, yy * 1.1, 17.0, 8) + (0.16 if sy < 4.0 else 0.0) - (0.18 if y < 40 else 0.0)
			if mos > 0.66: c = Palet.MOS[clampi(int(1.6 + (0.86 - mos) * 9.0 + ((x + y) % 2) * 0.4), 1, 5)]
			elif sx > 9.0 and sx < 10.6 and Ruis.punt(nr, rij >> 1, 9) > 0.62 and sy > 4.0: c = c.lerp(Palet.WATER[1], 0.6)      # een natte streep
			img.set_pixel(x, y, c)
	var g := Vector2i(25, 92)
	if k >= 2:                                                   # een steen schuift opzij: een donkere kier, met een rondje zee erin
		for y in range(-9, 10):
			for x in range(-11, 12):
				var d := Vector2(x / 11.0, y / 8.5).length()
				if d > 1.0: continue
				img.set_pixelv(g + Vector2i(x, y), Palet.STEEN[5] if d > 0.86 else (Palet.ZEE[5].darkened(0.25) if d > 0.55 else Palet.ZEE[5]))
		if k == 2:
			for q in [[-4, -1], [2, -1]]:
				for y in 3: for x in 3: img.set_pixelv(g + Vector2i(q[0] + x, q[1] + y), WIT[0] if Vector2i(x, y) != Vector2i(1, 1) else OOG)
	if k >= 3:
		var t := Penseel.new(BR + 40, HO)
		t.plak(img, 40, 0)
		var uit: float = [0.0, 0.0, 0.0, 0.35, 1.0, 1.0][k]
		var el := 5.0 if k == 5 else 0.0
		var arm := [[62, 94], [62 - 14 * uit, 98 + 6 * uit], [62 - 27 * uit, 92 - el], [62 - 32 * uit, 82 - el]]
		t.slinger(arm, 7.5, Palet.ROZE, {"toon": 2})
		for i in 4: if uit > 0.5: t.ov(60 - i * 7, 100 - absf(i - 1.0) * 1.5 - (el * 0.3 if i > 2 else 0.0), 1.4, 1.4, Palet.ROZE, {"toon": 0, "lijn": false})
		if k >= 4:
			var m := Vector2(29, 74 - el)
			t.ring(m.x - 7.0, m.y + 1.0, 4, 4, 1.8, WIT, {"toon": 1})
			t.vh([[m.x - 7, m.y - 5], [m.x + 7, m.y - 5], [m.x + 5, m.y + 6], [m.x - 5, m.y + 6]], WIT, {"toon": 1})
			t.ov(m.x, m.y - 5, 7, 2, WIT, {"toon": 2})
			t.bk(m.x - 6, m.y - 1, m.x + 6, m.y + 1.4, Palet.BLAUW, {"toon": 2, "lijn": false})
		return Art.Plaat.new(t.klaar(true), -BR - 40, -HO + 34)
	return Art.Plaat.new(_rand(img), -BR, -HO + 34)

static func _rand(img: Image) -> Image:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.0: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a > 0.0:
					img.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58))
					break
	return img

## Het gat in het dak, zijn brievenbus: een ring keien en gras, een rondje blauwe lucht, en het dakje van de put met de gouden haan van onderen.
## 0 leeg, 1 tot 3 een mier kijkt over de rand en zwaait, 4 tot 6 de haan steekt zijn kop door het gat.
static func gat_dak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(76, 66)
	var m := Vector2(38, 24)
	t.ov(m.x, m.y, 34, 21, [Color("#9A6B52"), Color("#835A48"), Color("#6B4A40"), Color("#573D3A")], {"toon": 1})
	t.verf(Rect2i(0, 0, 76, 66), func(x: int, y: int, c: Color): return Palet.HOUT[1] if Ruis.heel(x, y, 4) % 23 == 0 else (c.darkened(0.12) if Ruis.vlek(x, y, 5.0, 7) > 0.6 else c))
	# de keien van het plein, van opzij gezien, in een ring om de lucht
	for i in 16:
		var h := TAU * i / 16.0 + 0.1
		t.ov(m.x + cos(h) * 28.5, m.y - 3 + sin(h) * 15.6, 5.0, 3.2, Palet.PLEISTER if i % 3 else Palet.ROTS, {"toon": 2 if sin(h) > 0 else 3})
	t.ov(m.x, m.y - 3.5, 25.5, 13.5, [Palet.LUCHT.dag[1], Palet.LUCHT.dag[2], Palet.LUCHT.dag[3]], {"toon": 1, "glad": true})
	t.verf(Rect2i(12, 6, 54, 30), func(x: int, y: int, c: Color):
		if not c.is_equal_approx(Palet.LUCHT.dag[2]): return c
		if Vector2((x - 50) / 9.0, (y - 23) / 3.4).length() < 1.0 or Vector2((x - 45) / 5.0, (y - 21) / 3.6).length() < 1.0: return Palet.SNEEUW[1]
		return Palet.LUCHT.dag[1] if y < 17 else (Palet.LUCHT.dag[3] if y > 26 else c))
	# het dakje van de put, links in beeld, en daarop de haan
	t.vh([[12.6, 21], [15, 14], [20, 20], [29, 26], [30, 33], [20, 31]], Palet.DAKPAN, {"toon": 2, "op": true})
	for q in [[15, 21], [18, 24], [22, 25], [21, 28], [26, 28], [17, 19]]: t.stip([q, [q[0] + 1, q[1]]], Palet.DAKPAN[3])
	if k < 4: t.zet(18, 8, [
		"y..........rr...",
		"yy........rrrr..",
		".yyy......yyyy..",
		"yyyyy....yykyoo.",
		".Yyyyyyyyyyyyo..",
		"yyyyyyyyyyyyrr..",
		".YYyyyyyyyyyr...",
		"...YyyyyyyyY....",
		"....YYyyyYY.....",
		"......YYY.......",
		".......h........",
		"......hhh......."], {"y": Palet.GEEL[2], "Y": Palet.GEEL[4], "r": Palet.ROOD[2], "o": Palet.HERFST[3], "h": Palet.HOUT[5], "k": OOG})
	# graspollen en worteltjes langs de rand
	for q in [[10, 17, 0], [22, 5, 1], [53, 6, 0], [66, 18, 1], [60, 34, 0], [19, 36, 1]]:
		t.zet(q[0] - 3, q[1] - 3, [["g.g..", "gGg.g", ".GGg."], ["..g.g", "g.GgG", ".gGG."]][q[2]], {"g": Palet.GRAS[2], "G": Palet.GRAS[4]})
	for q in [[12, 32, 9], [28, 41, 13], [45, 42, 8], [63, 31, 12]]:
		for y in q[2]: t.stip([[q[0] + roundi(sin(y * 0.6 + q[0]) * 1.2), q[1] + y]], Palet.HOUT[1] if y % 4 else Palet.HOUT[3])
	if k in [1, 2, 3]:                                           # een mier, met een petje op van een grassprietje
		var y := 31 if k == 1 else 28
		t.ov(46, y + 5, 3.6, 3.2, Palet.AARDE, {"toon": 4})
		t.ov(46, y, 5.2, 4.6, Palet.AARDE, {"toon": 3, "bol": true})
		for q in [[43, y - 1], [47, y - 1]]: t.zet(q[0], q[1], ["ww", "wk", "wk"], {"k": OOG, "w": WIT[0]})
		t.stip([[45, y + 3], [46, y + 3], [47, y + 2]], Palet.AARDE[5])
		t.stip([[43, y - 5], [42, y - 7], [41, y - 8], [49, y - 5], [50, y - 7], [51, y - 8]], Palet.AARDE[5])
		if k > 1: t.st([[50, y + 4], [55, y - 1 if k == 2 else y + 3], [57 if k == 2 else 59, y - 5 if k == 2 else y]], 1.6, Palet.AARDE, {"toon": 4})
		t.st([[42, y + 5], [38, y + 8]], 1.6, Palet.AARDE, {"toon": 4})
	if k >= 4:                                                   # de haan, ondersteboven naar binnen
		var y: float = [0, 0, 0, 0, 26.0, 40.0, 44.0][k]
		t.st([[33, 14], [35, y - 5]], 11, Palet.GEEL, {"toon": 2})
		for i in 3: t.st([[30 + i * 3, 16], [31 + i * 3, y - 9]], 1, Palet.GEEL, {"toon": 4, "lijn": false, "glad": true})
		t.ov(36, y, 9, 8, Palet.GEEL, {"toon": 2, "bol": true})
		for q in [[30, y + 7, 2.8], [35, y + 9.2, 3.2], [40.5, y + 8, 2.6]]: t.ov(q[0], q[1], q[2], q[2], Palet.ROOD, {"toon": 2})
		t.vh([[43, y - 3], [52, y - 0.5 if k != 6 else y + 1], [43, y + 2.5]], Palet.HERFST, {"toon": 2})
		if k == 6: t.vh([[43, y - 3], [51, y - 5], [44, y + 1]], Palet.HERFST, {"toon": 1})
		t.ov(45, y - 6, 2.4, 3.0, Palet.ROOD, {"toon": 2})
		for q in [[34, y - 2], [40, y - 2]]:
			t.ov(q[0], q[1], 2.6, 2.6, WIT, {"toon": 0, "glad": true})
			t.stip([[int(q[0]), int(q[1])], [int(q[0]), int(q[1]) + 1], [int(q[0]) - 1, int(q[1])]], OOG)
	return _plaat(t, -38, -24, false)

# ------------------------------------------------------------------ op de vloer

## De tafel: een boomstronk met jaarringen, en een randje schors dat opstaat, dan valt er niets af.
static func stronktafel(_p := {}) -> Array:
	var v: Array = []
	for y in 10:
		for x in range(-11, 12):
			for z in range(-11, 12):
				var h := atan2(z, x)
				var r := 8.6 + 0.7 * sin(h * 5.0 + 0.6) + (3.0 - y) * (0.65 if y < 3 else 0.0) + (0.5 * sin(h * 11.0))
				var d := Vector2(x, z).length()
				if d > r or (y < 9 and d < r - 2.2): continue
				var c: Color = Palet.HOUT[4] if sin(h * 11.0) > -0.2 else Palet.HOUT[5]
				if y == 9: c = Palet.HOUT[3] if d > r - 1.3 else (Palet.HOUT[1] if int(d + 0.4) % 3 == 0 else Palet.HOUT[0])
				v.append({"x": x, "y": y, "z": z, "k": c})
				if y == 9 and d > r - 1.3: v.append({"x": x, "y": 10, "z": z, "k": Palet.HOUT[3]})
	for q in [[6, 6], [8, 3]]: Vorm.ell(v, q[0], 1.0, q[1] + 3, 1.4, 1.4, 1.4, Palet.HERFST[2])
	return v

## De theepot van klei, met een deksel zo blauw als zijn helm. 0 tot 3 damp, 4 tot 6 de tuit blaast een wolkje, 7 tot 9 het deksel gaat open: een worm in bad, met het deksel als hoed.
static func theepot(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(64, 64)
	var klei := [Color("#E8A87C"), Color("#D48E66"), Color("#BC7455"), Color("#9C5D49"), Color("#7B4A40")]
	var y := 50.0                                                # midden van de buik
	t.ring(21, y - 1, 6, 7, 2.6, klei, {"toon": 3})
	t.st([[39, y + 2], [46, y - 3], [48, y - 8]], 4.4, klei, {"toon": 2})
	t.ov(32, y, 11.5, 9.5, klei, {"toon": 2, "bol": true})
	t.bk(26, y + 8, 38, y + 10.5, klei, {"toon": 3, "rond": 1})
	for i in 6: t.stip([[24 + i * 3, int(y) + 1 + (i % 2)], [25 + i * 3, int(y) + 1 + (i % 2)]], klei[0])       # een ribbel om te voelen
	t.ov(32, y - 8, 7.4, 2.2, klei, {"toon": 3})
	var dy := 0.0
	if k >= 7:
		dy = [3.0, 11.0, 13.0][k - 7]
		t.ov(32, y - 8, 6, 1.6, Palet.WATER, {"toon": 1, "lijn": false})
		if k > 7:
			var r := [Color("#EDBE9E"), Color("#D99F80"), Color("#BF8068")]
			t.bk(29, y - 7 - dy, 35, y - 8, r, {"toon": 1, "rond": 2})
			t.ov(32, y - 4.5 - dy, 4.2, 4, r, {"toon": 1})
			t.stip([[30, y - 5 - dy], [34, y - 5 - dy]], OOG)
			t.stip([[31, y - 3 - dy], [32, y - 3 - dy], [33, y - 3 - dy]], Palet.AARDE[4])
			t.stip([[29, y - 1 - dy], [31, y - 1 - dy], [33, y - 1 - dy]], r[2])
			t.zet(25, int(y) - 10, ["w..ww......w..", "wwwwwwwwwwwwww", ".wWwwwwWwwwWw."])
	var B: Array = Palet.BLAUW
	t.ov(32, y - 9 - dy, 7.2, 3, B, {"toon": 3})
	t.ov(32, y - 10 - dy, 5.6, 2.6, B, {"toon": 2})
	t.ov(32, y - 13 - dy, 1.9, 1.9, B, {"toon": 1})
	var lijst: Array = [[_plaat(t, -32, -61), 0, 0]]
	if k < 4: lijst.append([_dampje(k), 17, -22])
	if k in [4, 5, 6]:
		var w: Array = [["..ww..", ".wwww.", "..ww.."], ["..www...", ".wwwwww.", "wwwwwWWw", ".wWWWW.."], ["w..ww..w", "...wwww.", ".w.wWW..", "w......w"]][k - 4]
		lijst.append([Teken.vel(w, {}, 0, 0), [14, 15, 18][k - 4], [-26, -33, -41][k - 4]])
	return samen(lijst)

static func _dampje(k: int) -> Art.Plaat:
	var img := Image.create_empty(12, 18, false, Image.FORMAT_RGBA8)
	for y in 18:
		if posmod(y + k * 3, 12) > 5 + y / 4: continue
		var x := 5 + roundi(1.8 * sin((y + k * 3) * PI / 6.0))
		img.set_pixel(x, y, Color(WIT[0], 0.9))
		if y > 5: img.set_pixel(x + 1, y, Color(WIT[1], 0.7))
	return Art.Plaat.new(img, -6, -17)

## Een kopje thee. Zijn eigen is van klei; roos: het tweede, van Dons, wit met een roze randje.
static func kopje(p := {}) -> Art.Plaat:
	var roos: bool = p.get("roos", false)
	return Teken.vel([
		"..xxxxxx....", ".wAAAAAAw...", "wwxxxxxxwwx.", "wwwwwwwwxx.x", "ppwppwppxx.x", "wwwwwwwxxxx.", ".wwwwwxx....", "..xxxxx....."],
		{"w": WIT[0], "x": WIT[2], "p": Palet.ROZE[2], "A": Palet.HERFST[3]} if roos else {"w": Color("#D48E66"), "x": Color("#9C5D49"), "p": Color("#E8A87C"), "A": Palet.HERFST[4]}, -5, -7)

## Een klein plankje met een opstaand randje, en daarop de vijf losse letters, door elkaar (die uit zijn naam). Elk is nog van het bord waar hij vanaf kwam: zie tas/afl6.gd, letterstuk().
## leeg: het plankje alleen.
static func plankje(p := {}) -> Art.Plaat:
	var t := Penseel.new(66, 38)
	for x in [8, 52]: t.bk(x, 26, x + 5, 34, Palet.HOUT, {"toon": 4})
	t.vh([[5, 18], [65, 18], [62, 26], [2, 26]], Palet.HOUT, {"toon": 1})
	t.bk(2, 25.5, 62, 29, Palet.HOUT, {"toon": 3})
	for i in 5: t.st([[9 + i * 12, 19], [7 + i * 12, 25]], 1, Palet.HOUT, {"toon": 3, "lijn": false, "glad": true})
	if not p.get("leeg", false):
		for i in 5: t.plak(load("res://tas/afl6.gd").letterstuk(["o", "S", "r", "t", "e"][i]), 3 + i * 12, 6 + [0, 1, 0, 1, 0][i])
	var pl := _plaat(t, -33, -32)
	var sch := Image.create_empty(58, 9, false, Image.FORMAT_RGBA8)
	for y in 9: for x in 58: if absf(x - 28 + (y - 4) * 1.4) < 25: sch.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.20))
	return samen([[Art.Plaat.new(sch, -34, -4), 0, 0], [pl, 0, 0]])

## Een schep, tegen de wand gezet: steel van een tak.
static func schep(_p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(0, 5, 0), Vector3(-4, 24, -3), 0.4, Palet.HOUT[3])
	Vorm.tak(v, Vector3(-5, 24, -5), Vector3(-3, 25, -1), 0.4, Palet.HOUT[4])
	for y in 7: Vorm.bx(v, 0, y, -2 + int(y < 2), 1, 1, 5 - 2 * int(y < 2), Palet.STEEN[2] if y < 5 else Palet.STEEN[3])
	return v

const LAP := [Color("#F9DFA0"), Color("#C3D683"), Color("#8DBCE4"), Color("#F1D6AA"), Color("#A7C073"), Color("#B5D8F2"), Color("#EDB952")]
## Het bed in de hoek: een bak van wortels vol mos, een kussen, en een lappendeken met stiksels die je kunt voelen.
## 0 stil, 1 en 2 de deken beweegt, 3 en 4 een pissebed kijkt eruit, 5 tot 8 hij rolt als balletje door de kamer, 9 bots tegen de zak, 10 hij zit er beduusd bij.
static func bed(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-13, 14):
		for z in range(-17, 18):
			var d := pow(pow(absf(x / 12.6), 3.0) + pow(absf(z / 16.6), 3.0), 1.0 / 3.0)
			if d > 1.0: continue
			if d > 0.86:
				var ho := 6 + int(Ruis.punt(x >> 1, z >> 1, 4) * 2.0) + (3 if z < -9 else 0)
				for y in ho: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[3 if y >= ho - 2 else (4 if (x + z + y * 2) % 5 else 5)]})
			else:
				var ho := 5 + int(Ruis.punt(x, z, 8) * 2.0)
				for y in range(2, ho): v.append({"x": x, "y": y, "z": z, "k": Palet.MOS[1 + Ruis.heel(x, z, 6) % 3]})
	Vorm.ell(v, 0, 8, -10.5, 8.0, 2.6, 3.8, WIT[1], {"e": 2.8, "ymin": 5})
	var bult := Vector3(1, 9.0, 3) if k in [1, 5] else (Vector3(-3, 9.0, 8) if k == 2 else Vector3.ZERO)
	for x in range(-13, 14):
		for z in range(-7, 18):
			var d := pow(pow(absf(x / 13.4), 3.0) + pow(absf(z / 17.4), 3.0), 1.0 / 3.0)
			if d > 1.0: continue
			var ho := 8.4 - 4.6 * pow(maxf(0.0, d - 0.55) / 0.45, 2.0) + (Ruis.vlek(x, z, 6.0, 12) - 0.5) * 1.4
			if bult != Vector3.ZERO: ho += 6.0 * maxf(0.0, 1.0 - Vector2(x - bult.x, z - bult.z).length() / 7.0)
			if k in [3, 4] and x > 5 and z > 6: ho += 2.0
			var lap := Vector2i(floori((x + 14) / 5.0), floori((z + 7) / 5.0))
			var c: Color = LAP[posmod(lap.x * 3 + lap.y * 2, LAP.size())]
			var naad := posmod(x + 14, 5) == 0 or posmod(z + 7, 5) == 0
			if naad: c = WIT[0] if (x + z) % 2 else c.darkened(0.16)
			elif posmod(lap.x + lap.y, 3) == 0 and (x + z) % 2 == 0: c = c.lightened(0.35)
			var y1 := roundi(ho)
			for y in range(maxi(3 if d < 0.9 else 1, y1 - 3), y1 + 1): v.append({"x": x, "y": y, "z": z, "k": c})
	if k in [3, 4]: _pissebed(v, Vector3(12, 5 if k == 3 else 7, 9), 0.0, k == 4)
	if k >= 5:
		var pad: Array = [Vector3(16, 0, 6), Vector3(25, 2, 0), Vector3(35, 0, -8), Vector3(44, 2, -15), Vector3(48, 1, -18), Vector3(43, 0, -11)]
		if k < 10: _bolletje(v, pad[k - 5], k)
		else: _pissebed(v, pad[5], 1.0, false)
	return v

static func _bolletje(v: Array, m: Vector3, k: int) -> void:
	var n := v.size()
	Vorm.ell(v, m.x, m.y + 4, m.z, 4.5, 4.5, 4.5, Palet.GROT[2], {"e": 2.0})
	for i in range(n, v.size()):
		var a := atan2(float(v[i]["y"]) - m.y - 4.0, float(v[i]["x"]) - m.x) + k * 1.3
		if posmod(int(a * 3.0 + 30.0), 3) == 0: v[i]["k"] = Palet.GROT[1]

static func _pissebed(v: Array, m: Vector3, plat: float, zwaait: bool) -> void:
	for i in 4:
		Vorm.ell(v, m.x - i * 1.7 + 1.0, m.y + 1.6 + (1.0 - plat) * i * 0.2, m.z, 1.5, 2.4 - absf(i - 1.0) * 0.3, 3.0 - absf(i - 1.0) * 0.4, Palet.GROT[1 + i % 2], {"e": 2.3, "ymin": roundi(m.y)})
	var n := v.size()
	Vorm.ell(v, m.x + 3.2, m.y + 2.6, m.z, 1.8, 2.0, 2.4, Palet.GROT[1], {"e": 2.4})
	for z in [-1, 1]: Vorm.oog(v, roundi(m.y) + 3, roundi(m.z) + z, 1, OOG, n)
	for z in [-2, 2]: Vorm.tak(v, Vector3(m.x + 4, m.y + 5, m.z + z * 0.6), Vector3(m.x + 5, m.y + 7, m.z + z), 0.0, Palet.GROT[4])
	if zwaait: Vorm.tak(v, Vector3(m.x + 3, m.y + 2, m.z + 3), Vector3(m.x + 4, m.y + 6, m.z + 5), 0.0, Palet.GROT[4])

## De jute zak vol woorden, zo hoog dat de speler er net overheen kijkt: bol van de stenen, met een touw om de hals, een lap erop en onderin een rafelig gat waar een steen uit steekt.
## regel: een regel potlood op de zak. leeg: plat op de grond.
static func zak(p := {}) -> Array:
	var v: Array = []
	if p.get("leeg", false):
		for x in range(-9, 10):
			for z in range(-8, 9):
				var d := Vector2(x / 8.6, z / 7.8).length() + (Ruis.vlek(x, z, 4.0, 3) - 0.5) * 0.35
				if d > 1.0: continue
				var h := 1 + int(Ruis.vlek(x, z, 3.4, 9) * 2.6 * (1.1 - d * 0.7))
				for y in h: v.append({"x": x, "y": y, "z": z, "k": JUTE[1 + (x + z) % 2 + (1 if y < h - 1 else 0)]})
		for i in 9: Vorm.bx(v, 6 + (i % 3), 1, -5 + i, 1, 1, 1, JUTE[3 if i % 2 else 0])
		Vorm.tak(v, Vector3(-8, 1, 6), Vector3(-2, 1, 10), 0.0, Palet.HOUT[4])
		Vorm.tak(v, Vector3(-2, 1, 10), Vector3(5, 1, 9), 0.0, Palet.HOUT[4])
		return v
	const HOOG := 14
	for y in range(0, HOOG + 6):
		var r := 0.0
		if y < HOOG: r = 9.8 * pow(maxf(0.0, 1.0 - pow(absf(y - 4.6) / 10.4, 2.6)), 0.5) * (1.0 if y > 0 else 0.93)
		if y in [HOOG - 1, HOOG]: r = 2.9
		if y > HOOG: r = 2.5 + (y - HOOG) * 0.62
		for x in range(-13, 14):
			for z in range(-13, 14):
				var h := atan2(z, x)
				var bul := (Ruis.vlek(h * 2.6 + 40.0, y * 0.30, 1.5, 5) - 0.5) * 3.0 if y < HOOG - 2 else (0.8 * sin(h * 5.0) if y > HOOG else 0.0)
				var d := Vector2(x, z).length()
				if d > r + bul * (0.4 if y < HOOG else 1.0) or (y < HOOG and d < r - 3.8) or (y > HOOG and d < r + bul - 1.5): continue
				var c: Color = JUTE[1]
				if y < HOOG - 1:
					c = JUTE[0 if bul > 0.62 else (1 if bul > -0.45 else (2 if bul > -0.95 else 3))]      # bulten vangen licht: daar drukt een steen
					if y > 9 and sin(h * 9.0) > 0.72: c = JUTE[3]
				elif y <= HOOG: c = Palet.BLAUW[3] if (x + z + y) % 2 else Palet.BLAUW[4]
				elif y == HOOG + 5: c = JUTE[0]
				elif sin(h * 5.0) < -0.3: c = JUTE[3]
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.cil(v, 0, HOOG + 1, 0, 2.6, 1, JUTE[5])
	Vorm.tak(v, Vector3(3, HOOG - 1, 2), Vector3(7, HOOG - 5, 3), 0.0, Palet.BLAUW[2])
	Vorm.tak(v, Vector3(3, HOOG - 1, 1), Vector3(6, HOOG - 6, 0), 0.0, Palet.BLAUW[2])
	# de lap (blauw, met stiksels) aan de linkerkant
	for i in v.size():
		var q: Dictionary = v[i]
		if q["z"] >= 5 and q["y"] >= 6 and q["y"] <= 10 and q["x"] >= -4 and q["x"] <= 2:
			var kant: bool = q["y"] in [6, 10] or q["x"] in [-4, 2]
			q["k"] = (WIT[0] if (q["x"] + q["y"]) % 2 else Palet.BLAUW[3]) if kant else Palet.BLAUW[2]
		# het gat onderin, rechts in beeld
		if q["x"] >= 6 and q["y"] <= 4 and q["z"] >= -3 and q["z"] <= 2:
			q["k"] = Palet.AARDE[5] if q["y"] < 4 and q["z"] > -3 and q["z"] < 2 else JUTE[0]
	Vorm.ell(v, 9.6, 1.6, 0, 2.4, 1.8, 2.2, KEI[1], {"e": 2.6, "ymin": 0})
	Vorm.verf(v, 11, 12, 2, 2, -1, 1, KEI[4])
	Vorm.ell(v, 13.0, 0.8, 5, 1.8, 1.2, 1.8, KEI[2], {"e": 2.6, "ymin": 0})
	for q in [[12, 1], [10, 5], [14, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, KEI[1])
	if p.get("regel", false):                                  # potlood, schuin over de bolle voorkant
		for i in v.size():
			var q: Dictionary = v[i]
			if q["x"] < 5 or not q["y"] in [9, 11] or q["z"] < -7 or q["z"] > 5: continue
			if posmod(int(q["z"]) * 3 + int(q["y"]), 8) != 2: q["k"] = Palet.GROT[4]
	return v

## De doos met het slot, zo groot als Komma. open: 0 dicht, 1 op een kier, 2 open: een stapel dichte brieven met rode zegels. leeg: open, en alle brieven zijn eruit.
static func doos(p := {}) -> Array:
	const A := 5
	const B := 7
	const Y := 7
	var v: Array = []
	var open := int(p.get("open", 0))
	var h: Array = [Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[3], Palet.HOUT[4], Palet.HOUT[5]]
	for x in range(-A, A + 1):
		for z in range(-B, B + 1):
			for y in Y:
				if absi(x) != A and absi(z) != B and y > 0: continue
				var c: Color = h[2] if y % 3 else h[3]
				if (absi(x) == A and absi(z) == B) or y == Y - 1: c = h[4]
				if (absi(z) == 4 and absi(x) == A) or (absi(x) == 2 and absi(z) == B): c = Palet.STEEN[4]
				v.append({"x": x, "y": y, "z": z, "k": c})
	if open > 0 and p.get("leeg", false):                         # de binnenkant is donker, met een lapje op de bodem
		for q in v: if absi(q["x"]) != A and absi(q["z"]) != B: q["k"] = Palet.HOUT[6] if (q["x"] + q["z"]) % 2 else Palet.HOUT[5]
		Vorm.bx(v, -3, 1, -4, 6, 1, 8, Palet.BLAUW[1])
		for z in [-4, -1, 2]: Vorm.bx(v, -3, 1, z, 6, 1, 1, WIT[1])
	elif open > 0:
		for i in 6: Vorm.bx(v, -4 + i % 2, 1 + i, -6 + (i * 5) % 4, 7, 1, 8, WIT[0] if i % 2 else WIT[2])
		if open == 2:
			for q in [[-4, 7, -6], [-3, 8, -1]]:
				Vorm.bx(v, q[0], q[1], q[2], 7, 1, 7, WIT[0])
				for j in 3:
					Vorm.verf(v, q[0] + j, q[0] + j, q[1], q[1], q[2] + j, q[2] + j, WIT[3])
					Vorm.verf(v, q[0] + j, q[0] + j, q[1], q[1], q[2] + 6 - j, q[2] + 6 - j, WIT[3])
				Vorm.bx(v, q[0] + 3, q[1] + 1, q[2] + 2, 2, 1, 2, Palet.ROOD[2])
	var deksel: Array = []
	for x in range(-A - 1, A + 1):
		for z in range(-B - 1, B + 2):
			var bol := 2.6 * sqrt(maxf(0.0, 1.0 - pow(x / (A + 1.6), 2.0)))
			for y in range(0, 1 + roundi(bol)):
				if y < roundi(bol) - 1 and absi(z) < B and x > -A and x < A: continue
				var c: Color = h[1] if posmod(z + 8, 4) else h[3]
				if absi(z) == 4: c = Palet.STEEN[3]
				if y == 0: c = h[4]
				deksel.append({"x": x, "y": y, "z": z, "k": c})
	var hoek: float = [0.0, 0.5, 1.75][open]
	for q in deksel:                                             # scharnier aan de achterkant
		var d := Vector2(q["x"] + A + 1, q["y"]).rotated(hoek)
		v.append({"x": roundi(d.x) - A - 1, "y": roundi(d.y) + Y, "z": q["z"], "k": q["k"]})
		if open == 2: v.append({"x": roundi(d.x) - A - 2, "y": roundi(d.y) + Y, "z": q["z"], "k": q["k"]})
	if open == 0:
		Vorm.bx(v, A + 1, 3, -2, 1, 5, 4, Palet.STEEN[3])
		Vorm.verf(v, A + 1, A + 1, 7, 7, -2, 1, Palet.STEEN[1])
		Vorm.verf(v, A + 1, A + 1, 4, 5, 0, 0, OOG)
	else: Vorm.bx(v, A + 1, 3, -2, 1, 3, 4, Palet.STEEN[3])
	return v

# ------------------------------------------------------------------ de kap

const Kap := preload("res://kern/mol_kap.gd")
const LIGT := 1.9                     ## op zijn kant: op zijn rand en zijn top

## Een grote stoffen lampenkap met plooien en franje: onderaan straal r0, boven r1, h hoog, vanaf y0.
static func _kap(v: Array, y0: int, h: int, r0: float, r1: float, licht := false) -> void:
	for y in h:
		var t := float(y) / (h - 1)
		var r := lerpf(r0, r1, pow(t, 0.85)) + 0.5 * sin(t * PI)
		for x in range(-15, 16):
			for z in range(-15, 16):
				var d := Vector2(x, z).length()
				if d > r or (d < r - 1.8 and y < h - 1): continue
				var a := fposmod(atan2(z, x) / TAU * 12.0, 1.0)            # twaalf plooien
				var c: Color = STOF[2 if a < 0.30 else 1]
				if licht and t > 0.10 and t < 0.90: c = Palet.LICHT_D if a < 0.30 else Palet.LICHT
				if y in [3, 4]: c = Color("#86AA76") if y == 3 else Color("#A9C690")
				elif y == h - 2: c = STOF[3]
				elif y < 3: c = STOF[4] if (x - z) % 2 else STOF[0]
				if y == h - 1: c = STOF[4] if d < r - 1.6 else STOF[3]
				v.append({"x": x, "y": y0 + y, "z": z, "k": c})

## De schemerlamp in de hoek: de kap tot op zijn voeten, met de blauwe helm erbovenop. 0 en 1: hij ademt. licht: jouw lantaarn staat eronder.
## Voor zolang `kap` nog niet als dracht op de mol past, en voor de kijkvellen.
static func kap_staat(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for z in [-3, 3]: Vorm.ell(v, 7.0, 0.6, z, 3.0, 1.0, 2.0, Palet.ROZE[2], {"e": 2.4, "ymin": 0})
	_kap(v, 1 + k, 19, 10.4 + k * 0.4, 5.2, p.get("licht", false))
	Helm.vox(v, 0, 20 + k, 0, 5.0)
	return v

## De kap zonder Stoer is die van zijn kop, op dezelfde maat (kern/mol_kap.gd). De schaduw zit in zijn eigen plaatje: zolang de mol hem op heeft ligt er niets op de vloer.
## (px, py): waar hij hangt vanaf het voetpunt, r: de schaduw recht onder hem.
static func _kap_leeg(hoek: float, op: float, px := 0, py := 0, r := Vector2(16, 8), helm := false) -> Array:
	var img := Image.create_empty(int(r.x) * 2 + 2, int(r.y) * 2 + 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width(): if ((Vector2(x + 0.5, y + 0.5) - r - Vector2.ONE) / r).length() < 1.0: img.set_pixel(x, y, Color(0.07, 0.07, 0.27, 0.24))
	return [[Art.Plaat.new(img, -int(r.x) - 1, -int(r.y) - 1), px, py], [Kap.plaat_los(hoek, op, helm), px, py]]

## De kap valt van zijn kop: hij wipt op, kantelt, glijdt van hem af en stuitert een keer. Het voetpunt is dat van `kap_los`, waar hij blijft liggen; de mol staat dan 34 px links en 31 px hoger (staplek `naast`), en kijkt naar rechts.
static func kap_val(p := {}) -> Art.Plaat:
	const BAAN := [[-35, -31, 3.6, 0.0], [-34, -31, 14.0, 0.12], [-29, -26, 18.0, 0.5], [-18, -16, 12.0, 1.0], [-6, -5, 0.0, 1.5], [0, 0, 5.0, 1.75]]
	var b: Array = BAAN[int(p.get("beeld", 0))]
	return samen(_kap_leeg(b[3], b[2], b[0], b[1], Vector2(16, 8) * (1.0 - b[2] * 0.02), int(p.get("beeld", 0)) == 0))

## De kap op de vloer. 0 ligt op zijn kant, 1 en 2 hij wipt op, 3 en 4 Komma zit eronder: twee pootjes en een staart.
static func kap_los(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k < 3: return samen(_kap_leeg([LIGT, 0.9, 0.0][k], [0.0, 1.0, 3.0][k]))
	var v: Array = []
	for z in [-2, 2]: Vorm.ell(v, 6.0, 0.4, z, 2.2, 0.8, 1.5, Palet.ROZE[2], {"e": 2.4, "ymin": 0})
	Vorm.tak(v, Vector3(-4, 0, 6), Vector3(-8, 0, 8), 0.2, Palet.ROZE[2])
	Vorm.tak(v, Vector3(-8, 0, 8), Vector3(-9, 2 + (k - 3) * 2, 10), 0.2, Palet.ROZE[2])
	var q := _kap_leeg(0.0, 1.6 + (k - 3) * 1.4)
	return samen([q[0], [Art.bak(v), 0, 0], q[1]])

## Stofjes in de straal, 4 beeldjes. Voetpunt = het gat in het dak.
static func stofjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(110, 220, false, Image.FORMAT_RGBA8)
	for i in 34:
		var t := (Ruis.heel(i, 2, 6) % 200) / 200.0
		var br := lerpf(18.0, 36.0, t)
		var x: float = 60 - 12.0 * t + (Ruis.punt(i, 1, 6) - 0.5) * 2.0 * br + [0, 1, 2, 1][(k + i) % 4]
		var y := posmod(int(t * 214.0) - k * (1 + i % 2), 214)
		if (k + i) % 5 == 4: continue
		var q := Vector2i(int(x), y)
		img.set_pixelv(q, WIT[0] if i % 3 else Palet.LICHT)
		if i % 4 == 0: img.set_pixelv(q + Vector2i(1, 0), Palet.LICHT)
	return Art.Plaat.new(img, -60, 14)

## De rand van aarde en wortels vooraan, in de twee benedenhoeken: dan zit je er echt in. kant 0 links, 1 rechts.
static func aardrand(p := {}) -> Art.Plaat:
	var kant := int(p.get("kant", 0))
	const BR := 66
	const HO := 62
	var img := Image.create_empty(BR, HO, false, Image.FORMAT_RGBA8)
	var rij := [Color("#9F6E55"), Color("#7F5849"), Color("#694A42"), Color("#573E3C")]
	for x in BR:
		var u := float(x) / BR
		var top := HO * (0.16 + 0.84 * pow(u, 0.62)) + (Ruis.vlek(x, kant * 9.0, 6.0, 3) - 0.5) * 8.0
		for y in range(maxi(0, int(top)), HO):
			var d := y - top
			var n := Ruis.vlek(x * 0.9, y * 1.5, 7.0, 21 + kant)
			var t := 0 if d < 2.0 else (1 if d < 6.0 + n * 8.0 else 2)
			if n > 0.72: t += 1
			if (x + y) % 2 and n > 0.5 and t < 3 and d > 3: t += 1
			img.set_pixel(x if kant == 0 else BR - 1 - x, y, rij[mini(t, 3)])
			if Ruis.heel(x >> 1, y >> 1, 31 + kant) % 41 == 0 and d > 4: img.set_pixel(x if kant == 0 else BR - 1 - x, y, Palet.ROTS[2])
	img = _rand(img)
	var pol: Array = [["g..g...g.", "gG.gG.gG.", ".GgGGgGg.", "..GGGGG.."], {"g": Palet.MOS[1], "G": Palet.MOS[3]}]
	var padd := ["..mmmm..", ".mMmmmm.", "mmmmMmmm", "MMMMMMMM", "..wwww..", "..wwW...", "..wwW..."]
	var lijst: Array = [[Art.Plaat.new(img, 0 if kant == 0 else -BR, -HO), 0, 0]]
	var op := func(x: int) -> int: return -HO + int(HO * (0.16 + 0.84 * pow(float(x) / BR, 0.62)))
	for q in [[10, 0], [31, 1], [22, 0], [44, 0]]:
		var x: int = q[0] if kant == 0 else -q[0]
		lijst.append([Teken.vel(padd if q[1] else pol[0], pol[1]), x, op.call(q[0]) + 3])
	return samen(lijst)
