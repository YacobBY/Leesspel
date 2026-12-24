# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/kijkrond.png + .json: wat je door de kijker van Tuur ziet (aflevering 4).   bak.sh kijkrond
##   rand                 de koperen rand, 110 x 110, gat van 96; voetpunt in het midden, over het beeld heen
##   sterren#0..3         lus van 250 ms: sterren met een mutsje, ze schuifelen door elkaar
##   sok#0..4  pan#0..4  oma#0..4     0 1 2 ze schuiven op hun plek (180 ms), 3 en 4 lus: het beeld twinkelt (400 ms)
##   zon_wacht#0..1       lus van 420 ms: de zon zit op zijn bankje, koffer naast zich, zijn benen wiebelen
##   zon_klopt#0..2       hij staat op, haalt uit, klopt op de rand (herhaal 1 2 voor elk klopje)
##   zon_binnen#0..3      koffer in de hand, een stap naar je toe, bijna het hele rond, alles licht
##   klein/<sok|pan|oma>  het sterrenbeeld op 48 x 40, los, voor een vaantje of het plakboek
## Alles is 96 x 96 en rond uitgesneden, voetpunt in het midden. In de json staat onder "sterrenbeeld" per beeld {"stippen": [[x, y], ...],
## "lijnen": [[van, naar], ...], "strepen" en "vleugels": [[x, y, x, y], ...], "vlakken": [[kleur, veelhoek], ...]} op een veld van 48 x 40, voor ui/sterrenbeeld.gd: overal in het spel hetzelfde beeld.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

const M := 96
const BEELD := {
	"sok": {"stippen": [[17, 2], [30, 2], [30, 20], [38, 23], [45, 29], [42, 36], [32, 38], [21, 37], [15, 29], [6, 2], [0, 9], [4, 17], [42, 2], [47, 8], [43, 15]],
		"lijnen": [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [8, 0]], "strepen": [[17, 8, 30, 8], [16, 23, 26, 37], [38, 23, 35, 37]],
		"vleugels": [[17, 12, 6, 2], [6, 2, 6, 8], [6, 8, 0, 9], [0, 9, 6, 14], [6, 14, 4, 17], [4, 17, 16, 21], [30, 11, 42, 2], [42, 2, 41, 7], [41, 7, 47, 8], [47, 8, 41, 12], [41, 12, 43, 15], [43, 15, 30, 18]],
		"vlakken": [["rood", [[17, 2], [30, 2], [30, 20], [38, 23], [45, 29], [42, 36], [32, 38], [21, 37], [15, 29]]], ["wit", [[17, 2], [30, 2], [30, 8], [17, 8]]], ["wit", [[16, 23], [26, 37], [21, 37], [15, 29]]], ["wit", [[38, 23], [45, 29], [42, 36], [35, 37]]],
			["roze", [[17, 12], [6, 2], [6, 8], [0, 9], [6, 14], [4, 17], [16, 21]]], ["roze", [[30, 11], [42, 2], [41, 7], [47, 8], [41, 12], [43, 15], [30, 18]]]]},
	"pan": {"stippen": [[6, 15], [32, 15], [29, 27], [9, 27], [46, 9], [10, 34], [4, 37], [26, 33], [33, 36], [19, 9], [19, 4]],
		"lijnen": [[0, 1], [1, 2], [2, 3], [3, 0], [1, 4], [3, 5], [5, 6], [2, 7], [7, 8], [0, 9], [9, 1], [9, 10]], "strepen": [], "vleugels": [],
		"vlakken": [["blauw", [[6, 15], [32, 15], [29, 27], [9, 27]]], ["wit", [[6, 15], [19, 9], [32, 15]]]]},
	"oma": {"stippen": [[2, 13], [38, 13], [12, 1], [28, 1], [20, 24], [5, 38], [34, 38], [37, 19], [41, 27], [43, 38], [47, 23]],
		"lijnen": [[0, 1], [2, 3], [4, 5], [5, 6], [6, 4], [4, 8], [9, 10]], "strepen": [[10, 13, 12, 1], [30, 13, 28, 1], [11, 8, 29, 8], [11, 14, 13, 20], [13, 20, 20, 24], [20, 24, 28, 21], [29, 15, 37, 19], [37, 19, 28, 21], [47, 23, 44, 20], [44, 20, 41, 23]], "vleugels": [],
		"vlakken": [["paars", [[10, 13], [12, 1], [28, 1], [30, 13]]], ["paars", [[2, 13], [38, 13], [33, 15], [7, 15]]], ["roze", [[10, 13], [11, 8], [29, 8], [30, 13]]], ["wit", [[11, 15], [13, 20], [20, 24], [28, 21], [29, 15]]], ["oranje", [[29, 15], [37, 19], [28, 21]]], ["blauw", [[20, 24], [5, 38], [34, 38]]]]},
}
## Zachte kleur in de vakken: zo zie je dat het een sok is, en geen kluwen lijnen.
const VERF := {"rood": Color("#E8857C"), "wit": Color("#E6E9FF"), "roze": Color("#F6B9C9"), "blauw": Color("#8FA8F2"), "paars": Color("#B48FE6"), "oranje": Color("#F5B067")}
const VLEUGEL := Color("#F6B9C9")        ## de vleugels van de sok hebben een eigen kleur lijn
const NACHT := [Color("#1F2652"), Color("#262E60"), Color("#2F3A70"), Color("#3A477F")]
const KOPER := [Color("#FFE6B0"), Color("#FBD07E"), Color("#E9AE58"), Color("#C98A44"), Color("#9C6638"), Color("#74492F")]
const GEEL := [Color("#FFF6CC"), Color("#FFEB9C"), Color("#FFDC70"), Color("#F8C650"), Color("#E5A344")]

static func bak(uit: String) -> void:
	var pl := {"rand": Art.Plaat.new(rand(), -55, -55)}
	var zet := func(n: String, img: Image) -> void: pl[n] = Art.Plaat.new(_rond(img), -48, -48)
	for k in 4: zet.call("sterren#%d" % k, sterren(k))
	for b: String in BEELD:
		for k in 5: zet.call("%s#%d" % [b, k], beeld(b, k))
		pl["klein/" + b] = Art.Plaat.new(klein(b), -24, -20)
	for k in 2: zet.call("zon_wacht#%d" % k, zon("wacht", k))
	for k in 3: zet.call("zon_klopt#%d" % k, zon("klopt", k))
	for k in 4: zet.call("zon_binnen#%d" % k, zon("binnen", k))
	var at := Teken.atlas(pl, 600)
	Teken.bewaar(at[0], uit + "/kijkrond.png")
	load("res://kern/bak.gd")._schrijf(uit + "/kijkrond.json", {"platen": at[1], "sterrenbeeld": BEELD})

static func _rond(img: Image) -> Image:
	for y in M:
		for x in M: if Vector2(x - 47.5, y - 47.5).length() > 48.2: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return img

static func _px(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Een lucht in banden, met heel kleine stille sterretjes en een vage melkweg.
static func _lucht(zaad: int) -> Image:
	var img := Image.create_empty(M, M, false, Image.FORMAT_RGBA8)
	for y in M:
		for x in M:
			var t := y / 96.0 * 3.2 + (0.25 if (x + y) % 2 else 0.0)
			var k: Color = NACHT[clampi(int(t), 0, 3)]
			var w := absf((x - 20) * 0.8 - (y - 10) * 0.55) / 14.0
			if w < 1.0 and Ruis.wolk(x, y, 9.0, zaad) > 0.42 + w * 0.3: k = k.lerp(Color("#6A6AA8"), 0.30)
			img.set_pixel(x, y, k)
	for i in 46: _px(img, int(Ruis.punt(i, 1, zaad) * M), int(Ruis.punt(i, 2, zaad) * M), Color("#8E9ACB") if i % 3 else Color("#C5CCEC"))
	return img

## soort 0 klein, 1 gewoon, 2 stralend; muts = een blauw bontmutsje erop.
static func _ster(img: Image, q: Vector2, soort: int, muts := false) -> void:
	var x := roundi(q.x)
	var y := roundi(q.y)
	var K := {"w": Color("#FFFDF0"), "y": Color("#FFE58C"), "o": Color("#E9B75A"), "h": Color("#6C74A8")}
	var rijen: Array = [["..y..", ".yyy.", "yywyy", ".yyy.", ".y.y."], ["...y...", "...y...", "yyywyyy", ".ywwwy.", "..ywy..", ".yy.yy.", ".y...y."],
		["....w....", "....y....", "h..yyy..h", "wyyywyyyw", ".yywwwyy.", "..yywyy..", "..yyyyy..", ".yy...yy.", ".y..h..y."]][soort]
	var n: int = rijen.size()
	for j in n: for i in (rijen[j] as String).length(): if rijen[j][i] != ".": _px(img, x + i - n / 2, y + j - n / 2, K[rijen[j][i]])
	if muts:
		var B := Color("#7FB0E4")                                   # een kapje, een rand bont en twee flapjes
		for p in [[0, -3, 1], [-1, -2, 1], [0, -2, 1], [1, -2, 1], [-2, -1, 0], [-1, -1, 0], [0, -1, 0], [1, -1, 0], [2, -1, 0], [-2, 0, 0], [2, 0, 0], [-2, 1, 1], [2, 1, 1]]:
			_px(img, x + p[0], y + p[1] - n / 2 + 1, B if p[2] == 1 else Color("#D0964A"))

static func _lijn(img: Image, a: Vector2, b: Vector2, k: Color, tot := 1.0) -> void:
	var n := ceili(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in int(n * tot) + 1: if i > 3 and i < n - 3: _px(img, roundi(lerpf(a.x, b.x, i / float(n))), roundi(lerpf(a.y, b.y, i / float(n))), k)

static func _streep(img: Image, a: Vector2, b: Vector2, k: Color) -> void:
	var n := ceili(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in n + 1: _px(img, roundi(lerpf(a.x, b.x, i / float(maxi(1, n)))), roundi(lerpf(a.y, b.y, i / float(maxi(1, n)))), k)

static func _plek(q: Array) -> Vector2: return Vector2(q[0], q[1]) * 1.62 + Vector2(9, 15)

## Waar een ster staat als ze nog door elkaar schuifelen.
static func _los(i: int, k: float) -> Vector2:
	var a := i * 2.399 + 0.6
	var r := 9.0 + 27.0 * sqrt(i / 15.0)
	return Vector2(48, 49) + Vector2(cos(a), sin(a) * 0.94) * r + Vector2(sin(k * PI / 2.0 + i * 1.9), cos(k * PI / 2.0 + i * 2.7)) * 3.2

static func sterren(k: int) -> Image:
	var img := _lucht(4)
	for i in 15: _ster(img, _los(i, k), 1 if i % 4 else 2, true)
	return img

static func beeld(b: String, k: int) -> Image:
	var img := _lucht(4)
	var q: Array = BEELD[b]["stippen"]
	var t: float = [0.35, 0.72, 0.95, 1.0, 1.0][k]
	if k >= 2:
		_vlakken(img, b, func(x: int, y: int) -> Vector2: return (Vector2(x, y) - Vector2(9, 15)) / 1.62, [0, 0, 0.22, 0.52, 0.52][k])
		for l: Array in BEELD[b]["strepen"] + BEELD[b]["vleugels"]:            # lijnen zonder ster aan het eind: de hiel, de teen, en de veren
			var licht: Color = Color("#8E9AD6") if not l in BEELD[b]["vleugels"] else VLEUGEL
			_streep(img, _plek([l[0], l[1]]), _plek([l[2], l[3]]), licht if k > 2 else licht.darkened(0.3))
		for l in BEELD[b]["lijnen"]: _lijn(img, _plek(q[l[0]]), _plek(q[l[1]]), Color("#7E8CCB") if k == 2 else (Color("#B9C3F0") if (int(l[0]) + k) % 2 else Color("#A3AFE6")))
	for i in 15:
		if i < q.size(): _ster(img, _los(i, 3.0).lerp(_plek(q[i]), t), 2 if k >= 3 and (i + k) % 2 else 1, k < 2)
		elif k < 3:                                              # wie over is schuifelt de rand uit
			var w := _los(i, 3.0)
			_ster(img, w + (w - Vector2(48, 48)).normalized() * t * 34.0, 0, true)
	return img

## De vakken van een beeld inkleuren; `terug` maakt van een pixel een punt op het veld van 48 x 40.
static func _vlakken(img: Image, b: String, terug: Callable, sterk: float) -> void:
	for v: Array in BEELD[b]["vlakken"]:
		var veelhoek := PackedVector2Array(v[1].map(func(q): return Vector2(q[0], q[1])))
		for y in img.get_height():
			for x in img.get_width():
				if not Geometry2D.is_point_in_polygon(terug.call(x, y) + Vector2(0.01, 0.01), veelhoek): continue
				var o := img.get_pixel(x, y)
				img.set_pixel(x, y, o.lerp(VERF[v[0]], sterk) if o.a > 0.5 else Color(VERF[v[0]], sterk))

static func klein(b: String) -> Image:
	var img := Image.create_empty(48, 40, false, Image.FORMAT_RGBA8)
	_vlakken(img, b, func(x: int, y: int) -> Vector2: return Vector2(x, y), 0.45)
	for l: Array in BEELD[b]["strepen"] + BEELD[b]["vleugels"]: _streep(img, Vector2(l[0], l[1]), Vector2(l[2], l[3]), Color("#A3AFE6") if not l in BEELD[b]["vleugels"] else VLEUGEL)
	for l in BEELD[b]["lijnen"]:
		var a := Vector2(BEELD[b]["stippen"][l[0]][0], BEELD[b]["stippen"][l[0]][1])
		var c := Vector2(BEELD[b]["stippen"][l[1]][0], BEELD[b]["stippen"][l[1]][1])
		var n := ceili(maxf(absf(c.x - a.x), absf(c.y - a.y)))
		for i in n + 1: _px(img, roundi(lerpf(a.x, c.x, i / float(n))), roundi(lerpf(a.y, c.y, i / float(n))), Color("#A3AFE6"))
	for q in BEELD[b]["stippen"]:
		for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: _px(img, q[0] + d[0], q[1] + d[1], Color("#FFFDF0") if d == [0, 0] else Color("#FFE58C"))
	return img

static func rand() -> Image:
	var t := Penseel.new(110, 110)
	t.ring(55, 55, 54, 54, 6.6, KOPER, {"toon": 3})
	t.ring(55, 55, 53, 53, 4.2, [KOPER[2]], {"lijn": false})
	t.ring(55, 54.4, 52.4, 52.4, 1.6, [KOPER[1]], {"lijn": false, "van": -170, "tot": 20})
	t.ring(55, 55, 49.6, 49.6, 1.8, [KOPER[5]], {"lijn": false})
	for i in 12:
		var a := TAU * i / 12.0 + 0.26
		t.ov(55 + cos(a) * 51.2, 55 + sin(a) * 51.2, 1.5, 1.5, [KOPER[4]], {"lijn": false})
		t.stip([[int(55 + cos(a) * 51.2), int(54 + sin(a) * 51.2)]], KOPER[0])
	return t.klaar()

# ------------------------------------------------------------------ de zon

## De lucht rond de zon: nacht aan de rand, naar hem toe steeds warmer. warm 0..1.
static func _warm(warm: float, m: Vector2) -> Image:
	var img := Image.create_empty(M, M, false, Image.FORMAT_RGBA8)
	var rij := [Color("#FFF3C4"), Color("#FFDFA0"), Color("#F8BC94"), Color("#D595AE"), Color("#9A7DB4"), Color("#665FA0"), Color("#454C88"), Color("#343F76"), Color("#2A3466")]
	for y in M:
		for x in M:
			var r := Vector2(x + 0.5 - m.x, y + 0.5 - m.y).length() / (8.4 + warm * 15.0) + (0.22 if (x + y) % 2 else 0.0) - 1.2
			img.set_pixel(x, y, rij[clampi(int(r), 0, 8)])
	for i in 18:
		var q := Vector2(Ruis.punt(i, 1, 9), Ruis.punt(i, 2, 9)) * M
		if q.distance_to(m) > 34.0 + warm * 30.0: _px(img, int(q.x), int(q.y), Color("#C5CCEC"))
	return img

static func zon(doet: String, k: int) -> Image:
	if doet == "binnen" and k == 3:
		var wit := Image.create_empty(M, M, false, Image.FORMAT_RGBA8)
		for y in M:
			for x in M:
				var r := Vector2(x - 47.5, y - 47.5).length() + (2.0 if (x + y) % 2 else 0.0)
				wit.set_pixel(x, y, Color("#FFFFFF") if r < 24.0 else (Color("#FFFDEE") if r < 38.0 else Color("#FFF6CC")))
		return wit
	var g: float = {"binnen": [1.0, 1.35, 2.1][mini(k, 2)]}.get(doet, 1.0)
	var m := Vector2(46, 44)                                       # het midden van zijn bol
	if doet == "klopt": m = Vector2(50, 40)
	if doet == "binnen": m = [Vector2(48, 41), Vector2(48, 42), Vector2(48, 48)][k]
	var img := _warm(clampf((g - 1.0) * 1.6 + (0.15 if doet == "binnen" else 0.0), 0.0, 1.0), m)
	var t := Penseel.new(M, M)
	var br: Array = Palet.HOUT
	var staat: bool = doet != "wacht"
	if g < 1.2:                                                     # het bankje op een rand van wolk
		for q in [[8, 92, 20, 9], [34, 95, 24, 10], [66, 94, 24, 10], [90, 92, 16, 9]]: t.ov(q[0], q[1], q[2], q[3], [Color("#8E84C0"), Color("#7C74B4"), Color("#6A66A6"), Color("#58588F")], {"toon": 1, "lijn": false})
		_halte(t, br)
	# zijn benen: kort, met ronde voetjes
	var been := func(x0: float, y0: float, x1: float, y1: float, d := 1.0) -> void:
		t.st([[x0, y0], [x1, y1]], 4.4 * d, GEEL, {"toon": 3})
		t.ov(x1 + 1.6 * d, y1 + 1.0 * d, 4.4 * d, 2.9 * d, GEEL, {"toon": 4})
	var d := g
	var R := 20.0 * g
	if not staat:
		_koffer(t, 76, 80, 0.94)
	elif doet == "klopt": _koffer(t, 27, 78, 0.94)
	if staat:
		been.call(m.x - 7 * d, m.y + R - 3, m.x - 8 * d, minf(m.y + R + 13 * d, 86.0 if g < 1.2 else 200.0), d)
		been.call(m.x + 7 * d, m.y + R - 3, m.x + (9 if doet != "binnen" else 11) * d, minf(m.y + R + (13 if doet != "binnen" else 11) * d, 86.0 if g < 1.2 else 200.0), d)
	# stralen: korte ronde puntjes
	for i in 14:
		var a := TAU * i / 14.0 + 0.1
		var u := Vector2(cos(a), sin(a))
		t.st([[m.x + u.x * R * 0.96, m.y + u.y * R * 0.96], [m.x + u.x * (R + 4.4 * d), m.y + u.y * (R + 4.4 * d)]], 4.2 * d, GEEL, {"toon": 3})
	t.ov(m.x, m.y, R, R, GEEL, {"toon": 2, "bol": true})
	_gezicht(t, m + Vector2(0, 1.0 * d), d, doet, k)
	if not staat:                                                   # hij zit: zijn benen hangen over de rand en wiebelen
		var w := 2.6 if k == 0 else -2.6
		t.st([[m.x - 8, m.y + 19], [m.x - 8, m.y + 25]], 5.0, GEEL, {"toon": 3})
		t.st([[m.x + 8, m.y + 19], [m.x + 8, m.y + 25]], 5.0, GEEL, {"toon": 3})
		been.call(m.x - 8, m.y + 25, m.x - 9 + w, m.y + 35)
		been.call(m.x + 8, m.y + 25, m.x + 8 - w, m.y + 35)
		for s: float in [-1.0, 1.0]:                                  # zijn handen op zijn knieën
			t.slinger([[m.x + s * 18, m.y + 7], [m.x + s * 18, m.y + 16], [m.x + s * 10, m.y + 21.6]], 4.0, GEEL, {"toon": 3})
			t.ov(m.x + s * 9.0, m.y + 22, 3.4, 3.0, GEEL, {"toon": 2})
	elif doet == "klopt":
		t.slinger([[m.x - 18, m.y + 6], [m.x - 22, m.y + 13], [m.x - 18, m.y + 18]], 4.0, GEEL, {"toon": 3})
		t.ov(m.x - 17, m.y + 18.6, 3.2, 3.0, GEEL, {"toon": 2})
		var h: Vector2 = [Vector2(76, 50), Vector2(79, 27), Vector2(88.6, 29)][k]
		t.slinger([[m.x + 18, m.y + 3], [(m.x + 18 + h.x) / 2.0 + 1.0, (m.y + 3 + h.y) / 2.0 + 3.0], [h.x, h.y]], 4.0, GEEL, {"toon": 3})
		t.ov(h.x, h.y, 4.0, 3.8, GEEL, {"toon": 1})
		if k == 2: for q in [[[79, 21], [75, 17]], [[84, 18], [82, 13]], [[80, 35], [76, 39]]]: t.st(q, 1.6, [Color("#FFF6CC")], {"lijn": false})
	else:
		_koffer(t, m.x - 26 * d, m.y + 24 * d, d)
		t.slinger([[m.x - 18 * d, m.y + 4 * d], [m.x - 25 * d, m.y + 9 * d], [m.x - 26 * d, m.y + 15.5 * d]], 4.0 * d, GEEL, {"toon": 3})
		t.ov(m.x - 26 * d, m.y + 16 * d, 3.4 * d, 3.0 * d, GEEL, {"toon": 2})
		t.slinger([[m.x + 18 * d, m.y + 2 * d], [m.x + 25 * d, m.y - 3 * d], [m.x + 27 * d, m.y - 11 * d]], 4.0 * d, GEEL, {"toon": 3})
		t.ov(m.x + 27 * d, m.y - 12 * d, 3.6 * d, 3.6 * d, GEEL, {"toon": 1})
	img.blend_rect(t.klaar(), Rect2i(0, 0, M, M), Vector2i.ZERO)
	return img

## De halte van de zon, zoals op de plek `zonhalte`: een bank met een ronde rug waar een zonnetje op staat, en links een paal met een blauwe schijf en het bord met de tijden.
static func _halte(t: Penseel, br: Array) -> void:
	t.bk(10.6, 40, 13.6, 88, br, {"toon": 4})
	t.bk(4.6, 45, 20.4, 58, Palet.WITHOUT, {"toon": 0, "rond": 1})
	for q in [[7.6, 49.4, 12.4], [7.6, 52.4, 11.0], [7.6, 55.4, 13.0]]: t.st([[q[0], q[1]], [q[2], q[1]]], 1.0, [br[4]], {"lijn": false})
	t.ov(16.6, 53, 2.4, 2.4, [Palet.GEEL[2]], {"lijn": false})
	t.ov(12.4, 36.4, 8.0, 8.0, Palet.WITHOUT, {"toon": 0})
	t.ov(12.4, 36.4, 6.4, 6.4, Palet.BLAUW, {"toon": 2, "lijn": false})
	for i in 8: t.st([[12.4 + cos(i * TAU / 8.0) * 4.0, 36.4 + sin(i * TAU / 8.0) * 4.0], [12.4 + cos(i * TAU / 8.0) * 5.2, 36.4 + sin(i * TAU / 8.0) * 5.2]], 1.0, [Palet.GEEL[1]], {"lijn": false})
	t.ov(12.4, 36.4, 2.8, 2.8, [Palet.GEEL[2]], {"lijn": false})
	for x in [20, 66]: t.bk(x, 71, x + 4.4, 87, br, {"toon": 4})
	var rug: Array = []
	var vlak_: Array = []
	for i in 17:
		var a := PI + PI * i / 16.0
		rug.append([46 + cos(a) * 32.0, 68 + sin(a) * 25.0])
		vlak_.append([46 + cos(a) * 29.6, 68 + sin(a) * 22.6])
	t.vh(rug, br, {"toon": 1})
	t.vh(vlak_, [br[3]], {"lijn": false})
	for i in 9:                                                     # stralen van hout
		var a := PI + PI * (i + 0.5) / 9.0
		t.vh([[46 + cos(a - 0.03) * 8, 68 + sin(a - 0.03) * 8], [46 + cos(a - 0.09) * 29.0, 68 + sin(a - 0.09) * 22.0], [46 + cos(a + 0.09) * 29.0, 68 + sin(a + 0.09) * 22.0], [46 + cos(a + 0.03) * 8, 68 + sin(a + 0.03) * 8]], [Palet.GEEL[3]], {"lijn": false})
	t.bk(13, 67, 79, 72.6, br, {"toon": 2, "rond": 1})
	t.st([[18, 69], [70, 69]], 1.0, [br[1]], {"lijn": false, "op": true})

## Kalm: twee kleine ogen, blosjes en een klein lachje.
static func _gezicht(t: Penseel, m: Vector2, d: float, doet: String, k: int) -> void:
	var inkt := Color("#8A5636")
	for s: float in [-1.0, 1.0]:
		t.ov(m.x + s * 12.0 * d, m.y + 4.6 * d, 3.2 * d, 2.0 * d, [Color("#FBB48C")], {"lijn": false})
		if doet == "wacht" and k == 1: t.slinger([[m.x + s * 7 * d - 2.4, m.y - 1], [m.x + s * 7 * d, m.y + 0.6], [m.x + s * 7 * d + 2.4, m.y - 1]], 1.4, [inkt], {"lijn": false})
		else:
			t.ov(m.x + s * 7.0 * d, m.y - 1.0 * d, 1.9 * d, 2.5 * d, [inkt], {"lijn": false})
			t.ov(m.x + s * 7.0 * d + 0.7 * d, m.y - 1.9 * d, 0.8 * d, 0.8 * d, [Color("#FFFDF0")], {"lijn": false})
	if doet == "binnen": t.vh([[m.x - 5 * d, m.y + 4 * d], [m.x + 5 * d, m.y + 4 * d], [m.x + 3.4 * d, m.y + 8 * d], [m.x, m.y + 9.4 * d], [m.x - 3.4 * d, m.y + 8 * d]], [Color("#A8564A")], {"lijn": false})
	else: t.slinger([[m.x - 4, m.y + 5], [m.x, m.y + 7.0], [m.x + 4, m.y + 5]], 1.5, [inkt], {"lijn": false})

static func _koffer(t: Penseel, x: float, y: float, d: float) -> void:
	var l := [Color("#D6A27C"), Color("#BC8260"), Color("#9E6A4E"), Color("#805342"), Color("#664238")]
	t.ring(x, y - 7.4 * d, 3.6 * d, 3.0 * d, 1.6 * d, l, {"toon": 3})
	t.bk(x - 9 * d, y - 6 * d, x + 9 * d, y + 6.4 * d, l, {"toon": 2, "rond": 2.0 * d})
	for s: float in [-1.0, 1.0]: t.bk(x + s * 5.4 * d - 1.0 * d, y - 5.6 * d, x + s * 5.4 * d + 1.0 * d, y + 6.0 * d, [l[3]], {"lijn": false, "op": true})
	t.bk(x - 1.6 * d, y - 2.0 * d, x + 1.6 * d, y + 0.8 * d, KOPER, {"toon": 1})
	t.ov(x + 1.4 * d, y + 3.4 * d, 1.6 * d, 1.4 * d, [Palet.ROZE[2]], {"lijn": false, "op": true})
