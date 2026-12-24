# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles waar woorden op stonden: de vier borden aan de lijn, het groepje van vier, het doek, de vlaggetjes en de lijn zelf. `vol` = de woorden zijn terug.
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Tas := preload("res://tas/afl6.gd")                 ## bordstuk(): het hout van elk bord, hetzelfde als van de letters in het hol
const WIT: Array = Palet.WITHOUT
const BLANK := Color("#FFFFFF")
const TOUW := [Palet.HOUT[1], Palet.HOUT[4]]

# ------------------------------------------------------------------ de lijn

## De lijn: van de linker gevel over het dakje van de put naar de rechter gevel, in pixels van het beeld.
const LINKS := [Vector2(-4, 128), Vector2(162, 141), 15.0]
const RECHTS := [Vector2(162, 141), Vector2(274, 121), 9.0]
static func lijn_y(x: float) -> float:
	var s: Array = LINKS if x < LINKS[1].x else RECHTS
	var t: float = (x - s[0].x) / (s[1].x - s[0].x)
	return lerpf(s[0].y, s[1].y, t) + s[2] * 4.0 * t * (1.0 - t)

static func lijn(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 60, false, Image.FORMAT_RGBA8)
	for x in 270:
		if absi(x - 162) < 5: continue
		var y := roundi(lijn_y(x)) - 110
		img.set_pixel(x, y, TOUW[0] if x % 5 else WIT[0])
		img.set_pixel(x, y + 1, TOUW[1])
	return Art.Plaat.new(img, -int(p.x), 110 - int(p.y))

# ------------------------------------------------------------------ de vier borden

const BORD := {"bril": ["r", 31, 26], "muts": ["t", 30, 26], "bot": ["o", 31, 26], "soep": ["e", 30, 26]}
const REGEL := {"bril": [[5, 4, 6], [3], [5]], "muts": [[4, 3, 7], [6], [3]], "bot": [[4, 3, 8], [3], [6]], "soep": [[7, 3, 4], [4], [4]]}
const KRAS := [[0, 1], [2, 0], [4, 1], [1, 3], [2, 2], [3, 3], [2, 3], [1, 4], [2, 4], [3, 4],   [8, 1], [9, 1], [11, 1], [12, 1], [8, 2], [9, 2], [10, 2], [11, 2], [12, 2], [9, 3], [10, 3], [11, 3], [10, 4]]
const MIDDEN := 20

## Een bord met twee knijpers. Voetpunt: het midden van de lijn erboven.
static func bord(p := {}) -> Art.Plaat:
	var s: String = p.soort
	var q: Array = BORD[s]
	var t := Penseel.new(40, 38)
	var x0: float = MIDDEN - q[1] / 2.0
	var y0 := 5.0
	var x1: float = x0 + q[1]
	var y1: float = y0 + q[2]
	Tas.bordstuk(t, q[0], x0, y0, x1, y1)
	_inhoud(t, s, x0, y0, x1, y1, p.get("vol", false))
	for x in [x0 + 6, x1 - 6]: _knijper(t, x)
	return Art.Plaat.new(t.klaar(), -MIDDEN, -1)

static func _knijper(t: Penseel, x: float) -> void:
	t.bk(x - 1.5, 0, x + 1.5, 8, Palet.HOUT, {"toon": 1, "rond": 0.6})
	t.stip([[int(x), 4]], Palet.HOUT[4])

static func _inhoud(t: Penseel, s: String, x0: float, y0: float, x1: float, y1: float, vol: bool) -> void:
	var inkt := Color(Tas.BORDJE[BORD[s][0]][2])
	var licht: Color = Tas.BORDJE[BORD[s][0]][0][0]
	var a := int(x0) + 5
	var r1 := int(y0) + 9
	var r2 := int(y0) + 17
	if vol:
		_streepjes(t, a, r1, REGEL[s][0], inkt)
	else:                                                 # wit, alsof het net geverfd is, met een krasje: een poot en een hart
		t.bk(x0 + 4, y0 + 4, x1 - 4, y0 + 13, [BLANK], {"rond": 1.6, "lijn": false, "glad": true})
		t.stip(KRAS.map(func(k): return [a + k[0], r1 - 2 + k[1]]), Palet.STEEN[3])
	var x := _streepjes(t, a, r2, REGEL[s][1], inkt)
	t.bk(x, r2 - 3, x + 6, r2 + 4, [licht if s != "soep" else Tas.LEI[3]], {"rond": 1, "lijn": false, "glad": true})      # de plek van de letter die er al een jaar niet is
	if vol: t.zet(x + 1, r2 - 2, Tas.KLEINE_LETTER[BORD[s][0]], {"k": Color(inkt)})
	else: t.stip([[x + 1, r2 - 2], [x + 5, r2 + 2]], Palet.HOUT[4] if s != "soep" else Tas.LEI[0])
	_streepjes(t, x + 8, r2, REGEL[s][2], inkt)

static func _streepjes(t: Penseel, x: int, y: int, breed: Array, k: Color) -> int:
	for b: int in breed:
		for i in b: t.stip([[x + i, y], [x + i, y + 1]], k)
		x += b + 2
	return x

# ------------------------------------------------------------------ het groepje

## Koek, sla, molen en vis: vier kleine borden dicht tegen elkaar. Voetpunt: de lijn boven het midden (px = 232). Elk hangt zo hoog als de lijn daar is.
static func groepje(p := {}) -> Art.Plaat:
	var vol: bool = p.get("vol", false)
	var t := Penseel.new(80, 46)
	var i := 0
	for q: Array in [["vis", -25, 4, Palet.BLAUW, 0], ["koek", -8, 0, Palet.HOUT, 0], ["molen", 9, 3, Palet.MINT, 0], ["sla", 26, 0, Palet.PLEISTER, 1]]:
		var x: float = 40.0 + q[1]
		var y: float = 9.0 + roundf(lijn_y(232.0 + q[1]) - lijn_y(232.0)) + float(q[2])
		t.bk(x - 8.5, y + 2, x + 8.5, y + 25, q[3], {"rond": 2, "toon": 4})
		t.bk(x - 8.5, y, x + 8.5, y + 23, q[3], {"rond": 2, "toon": 1 + q[4]})
		_plaatje(t, q[0], x, y + 7.5)
		if vol: _streepjes(t, int(x) - 6, int(y) + 14, [[5, 4], [8, 3], [3, 7], [6, 4]][i], [Palet.BLAUW[5], Palet.HOUT[6], Palet.MINT[5], Palet.HOUT[6]][i])
		else: t.bk(x - 6.5, y + 12.6, x + 6.5, y + 16.6, [BLANK], {"rond": 1, "lijn": false, "glad": true})
		_streepjes(t, int(x) - 6, int(y) + 18, [[8, 2], [4, 6], [6, 3], [3, 7]][i], [Palet.BLAUW[5], Palet.HOUT[6], Palet.MINT[5], Palet.HOUT[6]][i])
		t.bk(x - 1.5, y - 5 - float(q[2]), x + 1.5, y + 3, Palet.HOUT, {"toon": 1, "rond": 0.6})
		i += 1
	return Art.Plaat.new(t.klaar(), -40, -5)

static func _plaatje(t: Penseel, wat: String, x: float, y: float) -> void:
	match wat:
		"koek":
			t.ov(x, y, 4.6, 4.6, Palet.HERFST, {"toon": 1})
			t.stip([[int(x) - 2, int(y) - 1], [int(x) + 1, int(y) - 2], [int(x) + 2, int(y) + 1], [int(x) - 1, int(y) + 2]], Palet.HOUT[5])
		"vis":
			t.vh([[x - 6, y - 3], [x - 2, y], [x - 6, y + 3]], Palet.HERFST, {"toon": 3})
			t.ov(x + 1, y, 4.6, 3.2, Palet.HERFST, {"toon": 2})
			t.stip([[int(x) + 3, int(y) - 1]], Palet.HOUT[6])
		"sla":
			for k in [[-2.6, 1, 2], [2.6, 1, 3], [0, -1.6, 1], [0, 1.6, 2]]: t.ov(x + k[0], y + k[1], 3.2, 3.0, Palet.LOOF, {"toon": k[2]})
		"molen":
			t.vh([[x - 2, y - 2], [x + 2, y - 2], [x + 3, y + 5], [x - 3, y + 5]], Palet.WITHOUT, {"toon": 1})
			for h in 4:
				var r := Vector2.from_angle(PI / 4.0 + h * PI / 2.0)
				t.st([[x, y - 2], [x + r.x * 5.4, y - 2 + r.y * 5.4]], 1.8, [Palet.ROOD[3]], {"lijn": false})

# ------------------------------------------------------------------ het doek en de vlaggetjes

## Het doek tussen de daken, 68 breed, met koorden aan de hoeken. beeld 0, 1, 2: de wind gaat erdoorheen.
static func spandoek(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var b := 66
	var img := Image.create_empty(b + 8, 40, false, Image.FORMAT_RGBA8)
	var golf := func(x: float) -> float: return sin(PI * x / b) * 5.0 + 1.3 * sin(x * 0.20 + k * TAU / 3.0)
	var inkt := {}
	if p.get("vol", false):
		# twee regels, met een vlieger aan het begin en een hart aan het eind
		for w: Array in [[18, 7, 9], [30, 7, 4], [37, 7, 8], [48, 7, 6], [16, 14, 5], [24, 14, 10], [37, 14, 3], [43, 14, 9]]:
			for x in range(w[0], w[0] + w[2]): for y in 2: inkt[Vector2i(x, w[1] + y)] = Palet.BLAUW[4] if w[1] == 7 else Palet.ROOD[3]
		for y in 9: for x in 7: if absf(x - 3) * 1.3 + absf(y - 4.0) < 4.6: inkt[Vector2i(6 + x, 6 + y)] = Palet.GEEL[2] if (x < 3) == (y < 4) else Palet.ROOD[2]
		for y in 3: inkt[Vector2i(9 + y % 2, 16 + y)] = Palet.BLAUW[3]
		for q in [[0, 0], [1, 0], [3, 0], [4, 0], [0, 1], [1, 1], [2, 1], [3, 1], [4, 1], [1, 2], [2, 2], [3, 2], [2, 3]]: inkt[Vector2i(56 + q[0], 13 + q[1])] = Palet.ROOD[2]
	for x in b:
		var boven := golf.call(x) as float
		var h := 22
		for y in h:
			var c := BLANK
			var vouw := cos(x * 0.20 + y * 0.05 + k * TAU / 3.0)
			if vouw < -0.80: c = Palet.SNEEUW[2]
			elif vouw < -0.25: c = Palet.SNEEUW[1]
			if y >= h - 2 or x >= b - 1 or x < 1 or y < 1: c = Palet.SNEEUW[3]
			c = inkt.get(Vector2i(x, y), c)
			img.set_pixel(x + 4, roundi(boven) + y + 4, c)
	_omlijn(img, Palet.LILA[5])
	for i in 5: for z in 2: img.set_pixel(i if z == 0 else b + 7 - i, 3 + i / 3, TOUW[1])
	return Art.Plaat.new(img, -(b + 8) / 2, 0)

static func _omlijn(img: Image, k: Color) -> void:
	var oud: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if oud.get_pixel(x, y).a > 0.5: continue
			for q in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var w: Vector2i = Vector2i(x, y) + q
				if w.x >= 0 and w.y >= 0 and w.x < img.get_width() and w.y < img.get_height() and oud.get_pixelv(w).a > 0.5:
					img.set_pixel(x, y, k)
					break

const KLEUR := {"goud": [Palet.GEEL, Palet.HERFST], "rood": [Palet.ROOD, Palet.DAKPAN], "roze": [Palet.ROZE, Palet.BLOESEM]}
const LETTER := {"f": ["xxx", "x..", "xx.", "x..", "x.."], "e": ["xxx", "x..", "xx.", "x..", "xxx"], "s": ["xxx", "x..", "xxx", "..x", "xxx"], "t": ["xxx", ".x.", ".x.", ".x.", ".x."]}
## Twee slingers in een plaat: lang de gevels van links, en over de weg. banen: [[van, tot, zak, aantal], ...] in pixels van het beeld; p.x, p.y het voetpunt.
## kleur "" = wit; anders jouw kleur, met de letters erop.
static func slingers(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 150, false, Image.FORMAT_RGBA8)
	for baan: Array in p.banen:
		var a: Vector2 = baan[0]
		var c: Vector2 = baan[1]
		var plek := func(t: float) -> Vector2: return a.lerp(c, t) + Vector2(0, 4.0 * baan[2] * t * (1.0 - t))
		var n: int = baan[3]
		for i in n:
			var m: Vector2 = plek.call((i + 0.5) / n)
			var letter: String = "feest"[i % 5]
			var rij: Array = Palet.SNEEUW
			if p.get("kleur", "") != "": rij = KLEUR[p.kleur][i % 2]
			_vlag(img, m, rij, letter if p.get("kleur", "") != "" else "", [0, 1, 0, -1][(k + i) % 4], p.get("kleur", "") == "")
		var s := ceili(a.distance_to(c))
		for i in s + 1:
			var q := Vector2i((plek.call(float(i) / s) as Vector2).round())
			if q.x >= 0 and q.x < 270 and q.y >= 0 and q.y < 150: img.set_pixelv(q, TOUW[1])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - int(p.x), r.position.y - int(p.y))

static func _vlag(img: Image, m: Vector2, rij: Array, letter: String, waai: int, wit: bool) -> void:
	const H := 11
	var x0 := roundi(m.x)
	var y0 := roundi(m.y)
	for y in H:
		var half := 4 if y < 6 else 4 - (y - 5)
		if half < 0: continue
		var s := roundi(waai * y / 7.0)
		for x in range(-half - 1, half + 2):
			var q := Vector2i(x0 + x + s, y0 + 1 + y)
			if q.x < 0 or q.x >= 270: continue
			var rand := absi(x) > half
			var c: Color = Palet.LILA[4] if wit else (rij[4] as Color)
			if not rand: c = (BLANK if x > -2 else Palet.SNEEUW[2]) if wit else (rij[1] if x > 2 else rij[2])
			img.set_pixelv(q, c)
	if letter != "":
		for y in 5: for x in 3: if LETTER[letter][y][x] == "x":
			var q := Vector2i(x0 - 1 + x, y0 + 2 + y)
			if q.x >= 0 and q.x < 270: img.set_pixelv(q, Palet.BLAUW[5])
