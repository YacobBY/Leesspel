# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is in het kikkerkoor (atlas `koor`), naam -> Art.Plaat.
##   dichtbij            270 x 190: een strook thee van dichtbij met een rand mos en riet; voetpunt = linksboven, op de rand van het mos (rij OEVER)
##   lelie/l m h         een groot blad: met de groene afdruk van Boem, de oranje van Hik, of open met een bloem. lelie/dicht = de bloem gaat net open
##   kring#0..3          de kring om iets dat in het water komt
##   bel/l m h #0..1     een belletje, groen, oranje of blauw (#1 = iets platter); belklein/l m h; plop#0..2
##   pff#0..2            een pufje lucht                 spat#0..1    een druppel thee
##   regen/jam laars hoed #0..1                          krekel#0..1   brief#0..3 (dwarrelt)     hap/0 (een snippertje van het kaartje)
##   touw                3 x 8, herhaalt: het koord van het moeras
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Thee := preload("res://plekken/moeras/texturen.gd")
const Moeras := preload("res://plekken/moeras/modellen.gd")

const BREED := 270
const HOOG := 190
const OEVER := 16              ## hier begint het mos; erboven steekt alleen riet en gras uit
const KIKKER := {"l": [Color("#CDEBA6"), Color("#8CC56C"), Color("#5E9E52"), Color("#3F7046")], "m": [Color("#FFE3AE"), Color("#F5AE62"), Color("#D9803F"), Color("#95532F")],
	"h": [Color("#DDF0FC"), Color("#9CCBF0"), Color("#6A9CD4"), Color("#3F6296")]}

static func platen() -> Dictionary:
	var uit := {"dichtbij": _dichtbij()}
	for s: String in ["l", "m", "h", "dicht"]: uit["lelie/" + s] = _lelie(s)
	for i in 4: uit["kring#%d" % i] = _kring(i)
	for n: String in KIKKER:
		for i in 2: uit["bel/%s#%d" % [n, i]] = _bel(n, i)
		uit["belklein/" + n] = _belklein(n)
	for i in 3: uit["plop#%d" % i] = _plop(i)
	for i in 3: uit["pff#%d" % i] = Teken.vel([[".www.", "wwwww", "wwwwW", ".wWW."], [".ww.", "wwwW", ".WW."], ["w.", ".W"]][i], {}, [-2, -2, -1][i], [-2, -1, -1][i])
	var t := {"a": Color("#EAF3CB"), "b": Color("#A9D0A8"), "c": Color("#6B9C86")}
	uit["spat#0"] = Teken.vel([".a.", "aab", "bbc", ".c."], t, -1, -2)
	uit["spat#1"] = Teken.vel(["ab", "bc"], t, -1, -1)
	_regen(uit)
	_krekel(uit)
	_brief(uit)
	uit["hap/0"] = Teken.vel([".kkkkk.", "kwwwwwk", "kwYYwwk", "kwwwwWk", ".kkkkk."], {"k": Color("#A08F9C")}, -3, -2)
	uit["touw"] = Teken.vel(["eb", "eb", "cd", "cd"], {"b": Palet.HOUT[1], "c": Palet.HOUT[3], "d": Palet.HOUT[2], "e": Palet.HOUT[4]}, -1, 0)
	return uit

# ------------------------------------------------------------------ het water

static func _dichtbij() -> Art.Plaat:
	var img := Image.create_empty(BREED, HOOG, false, Image.FORMAT_RGBA8)
	var mos := [Color("#CFE7A2"), Color("#B9DA90"), Color("#A3CC84"), Color("#87B677"), Color("#6A9A6C")]
	for x in BREED:
		var top := OEVER + roundi((Ruis.vlek(x * 1.0, 3.0, 26.0, 7) - 0.5) * 7.0 + (Ruis.vlek(x * 1.0, 9.0, 9.0, 2) - 0.5) * 3.0)
		var onder := top + 9 + roundi((Ruis.vlek(x * 1.0, 40.0, 34.0, 4) - 0.5) * 8.0)
		for y in range(top, HOOG):
			var c: Color
			if y < onder:                                # het mos: licht bovenop, een lichte rand waar de zon op valt
				var t := (y - top) / float(onder - top)
				c = mos[clampi(int(0.4 + t * 2.4 + (Ruis.punt(x >> 1, y >> 1, 5) - 0.5) * 1.6), 0, 3)]
				if y == top: c = Color("#5F8E64")
				elif y == top + 1: c = mos[0]
			elif y < onder + 3: c = [Color("#8A7058"), Color("#6F5A4E"), Color("#54705F")][y - onder]      # de kant, en de schaduw op het water
			else:
				# dezelfde thee als in het moeras, maar van dichtbij: de vlekken zijn groter
				var d := y - onder
				c = Thee.kleur(Vector2i.ZERO, Vector2i(roundi(x * 0.72), 78 + roundi(d * 0.5)), 11, "thee")
				if d < 8: c = c.lerp(Color("#557F6D"), 0.42 - d * 0.045)
			img.set_pixel(x, y, c)
	# lichtstrepen op het water
	for i in 30:
		var y := 46 + Ruis.heel(i, 1, 3) % (HOOG - 50)
		var x := Ruis.heel(i, 2, 3) % BREED
		var l := 5 + Ruis.heel(i, 3, 3) % 12
		for k in l: if x + k < BREED: img.set_pixel(x + k, y, Color("#E3F0C8") if k > 1 and k < l - 2 else Color("#BFDCB0"))
	# riet en gras op de kant: links en rechts een pol, ertussen sprieten; klein genoeg om het moeras te laten zien
	for q in [[10, 26, 26, 3, 2], [256, 27, 30, 6, 2], [34, 24, 12, 8, 0], [236, 25, 14, 9, 0]]:
		var r := Moeras.rietpol({"zaad": q[3], "breed": 22 if q[4] > 0 else 14, "hoog": q[2], "n": 9 if q[4] > 0 else 6, "sigaren": q[4]})
		img.blend_rect(r.img, Rect2i(Vector2i.ZERO, r.img.get_size()), Vector2i(q[0] + r.dx, q[1] + r.dy))
	for i in 34:
		var x := 4 + Ruis.heel(i, 5, 9) % (BREED - 8)
		var h := 3 + Ruis.heel(i, 6, 9) % 4
		for k in h: img.set_pixel(clampi(x + (k * (1 if i % 2 else -1)) / 3, 0, BREED - 1), OEVER + 5 - k, Palet.LOOF[4 - k / 2] if k / 2 < 3 else Palet.LOOF[2])
	for q in [[58, "p", "w"], [92, "w", "y"], [121, "v", "l"], [160, "w", "y"], [187, "p", "l"], [214, "v", "w"]]:      # bloemetjes op de kant
		var b := Teken.vel(["." + q[1] + ".", q[1] + q[2] + q[1], "." + q[1] + ".", ".H.", ".H."])
		img.blend_rect(b.img, Rect2i(0, 0, 3, 5), Vector2i(q[0], OEVER + Ruis.heel(q[0], 1, 1) % 4))
	return Art.Plaat.new(img, 0, -OEVER)

## Kringen: een ring in het water, steeds wijder en dunner.
static func _kring(n: int) -> Art.Plaat:
	var rx: float = [19.0, 24.0, 28.0, 31.0][n]
	var b := 66
	var h := 36
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var p := Vector2(x + 0.5 - b * 0.5, (y + 0.5 - h * 0.5) * 1.9)
			var d := p.length()
			if absf(d - rx) > [2.4, 1.9, 1.5, 1.2][n]: continue
			if n > 1 and Ruis.punt(int(p.angle() * 9.0), n, 4) < 0.25 * n - 0.2: continue
			img.set_pixel(x, y, Color("#EAF5D6") if p.y < 0 else Color("#C9E2BC"))
	return Art.Plaat.new(img, -b / 2, -h / 2)

# ------------------------------------------------------------------ de lelies

const RX := 24.0
const RY := 13.0

## Een blad van dichtbij, plat op het water. De afdruk ligt in hetzelfde vlak als het blad.
static func _lelie(s: String) -> Art.Plaat:
	var b := 52
	var h := 34
	var mid := Vector2(26.0, 17.0)
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var blad := [Color("#E4F3B4"), Color("#CBE59A"), Color("#B4D688"), Color("#93BD74"), Color("#6D9C66"), Color("#4E7C5C")]
	for y in h:
		for x in b:
			var p := Vector2((x + 0.5 - mid.x) / RX, (y + 0.5 - mid.y) / RY)
			var a := p.angle()
			var d := p.length() * (1.0 + 0.018 * sin(a * 9.0 + 1.0))
			var keep := absf(wrapf(a - 0.62, -PI, PI))                      # de inkeping, rechtsonder
			if d > 1.0 or keep < 0.17 * d and d > 0.12:
				# de dikte van het blad: een rand eronder
				var q := Vector2(p.x, (y - 1.5 - mid.y) / RY)
				var k2 := absf(wrapf(q.angle() - 0.62, -PI, PI))
				if q.length() <= 1.0 and p.y > 0.0 and not (k2 < 0.17 * q.length()): img.set_pixel(x, y, blad[5])
				continue
			var c: Color = blad[1] if p.y - p.x * 0.4 < 0.25 else blad[2]
			if d > 0.88: c = blad[0] if p.y < 0.1 else blad[3]
			if d > 0.955: c = blad[4]
			var n := fposmod(a + 0.1, TAU / 9.0)                          # de nerven
			if d > 0.22 and d < 0.86 and n * d < 0.055: c = blad[3]
			img.set_pixel(x, y, c)
	if s in ["l", "m"]: _afdruk(img, mid, KIKKER[s], 1.0 if s == "l" else 0.84)
	var pl := Art.Plaat.new(img, -26, -17)
	if s in ["h", "dicht"]: return _met_bloem(pl, s == "h")
	return pl

## De voet van een kikker, plat op het blad: een bal en vier lange tenen met ronde topjes en een vlies ertussen; en een ring in dezelfde kleur, zodat je
## ook half onder een kikker ziet van wie dit blad is.
static func _afdruk(img: Image, mid: Vector2, rij: Array, maat: float) -> void:
	var voet := Vector2(0.0, 0.44 * maat)
	var tenen: Array = []
	for i in 4: tenen.append(voet + Vector2.from_angle(-PI * 0.5 + [-1.12, -0.36, 0.36, 1.12][i]) * ([0.80, 1.02, 1.02, 0.80][i] * maat))
	var in_vorm := func(p: Vector2) -> bool:
		if ((p - voet) * Vector2(0.8, 1.0)).length() < 0.27 * maat: return true
		for t: Vector2 in tenen:
			if (p - t).length() < 0.20 * maat or p.distance_to(Geometry2D.get_closest_point_to_segment(p, voet, t)) < 0.10 * maat: return true
		for i in 3: if Geometry2D.is_point_in_polygon(p, PackedVector2Array([voet, voet.lerp(tenen[i], 0.66), voet.lerp((tenen[i] + tenen[i + 1]) * 0.5, 0.52), voet.lerp(tenen[i + 1], 0.66)])): return true
		return false
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5: continue
			var q := Vector2((x + 0.5 - mid.x) / RX, (y + 0.5 - mid.y) / RY)
			var p := q * Vector2(1.18, 1.14) + Vector2(0.0, 0.05)
			if in_vorm.call(p): img.set_pixel(x, y, rij[2] if in_vorm.call(p + Vector2(0.0, -0.09)) else rij[3])
			elif q.length() > 0.80 and q.length() < 0.93 and c != Color("#4E7C5C"): img.set_pixel(x, y, rij[1] if q.y < 0.2 else rij[2])

## Een waterlelie, wijd open (of net een knop die opengaat). Het hart is een kussentje: daar kan iemand zitten.
static func _met_bloem(pl: Art.Plaat, open: bool) -> Art.Plaat:
	var img := Image.create_empty(52, 46, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(0, 0, 52, 34), Vector2i(0, 12))
	var r: Array = [Color("#FFF7FA"), Color("#FBD9E4"), Color("#F3B4C8"), Color("#D488A6"), Color("#A9668A")]
	var t := Penseel.new(52, 46)
	if open:
		for q in [[26, 20, 5, 10, 0], [17, 22, 5, 10, -34], [35, 22, 5, 10, 34], [11, 27, 5, 9, -66], [41, 27, 5, 9, 66]]:      # achter
			t.ov(q[0], q[1], q[2] - 0.5, q[3], r, {"hoek": q[4], "toon": 1})
		for q in [[14, 32, 5, 8, -104], [38, 32, 5, 8, 104], [20, 34, 5, 7, -146], [32, 34, 5, 7, 146], [26, 35, 5, 6.5, 180]]:      # voor
			t.ov(q[0], q[1], q[2], q[3], r, {"hoek": q[4], "toon": 0})
		t.ov(26, 29, 8.5, 4.6, Palet.GEEL, {"toon": 1})
		for i in 9: t.zet(19 + (i * 5) % 15, 27 + (i * 3) % 5, ["Y"])
	else:
		for q in [[20, 27, 4.5, 8, -24], [32, 27, 4.5, 8, 24], [26, 25, 5, 10, 0]]: t.ov(q[0], q[1], q[2], q[3], r, {"hoek": q[4], "toon": 1})
	var bloem: Image = t.klaar(true)
	img.blend_rect(bloem, Rect2i(0, 0, bloem.get_width(), bloem.get_height()), Vector2i((52 - bloem.get_width()) / 2, (46 - bloem.get_height()) / 2))
	return Art.Plaat.new(img, -26, -29)

# ------------------------------------------------------------------ belletjes

static func _bel(n: String, i: int) -> Art.Plaat:
	var k := {"d": KIKKER[n][3], "b": KIKKER[n][1], "l": KIKKER[n][0], "c": KIKKER[n][2], "w": Color("#FFFFFF")}
	if i == 0: return Teken.vel(["...dddd...", ".ddllllbd.", ".dlwwlbbd.", "dlwwlbbbbd", "dlwlbbbbbd", "dlbbbbbbcd", "dlbbbbblcd", ".dbbbblcd.", ".dbccccdd.", "...dddd..."], k, -5, -5)
	return Teken.vel(["...ddddd...", ".ddlllbbdd.", "ddlwwlbbbdd", "dlwwlbbbbbd", "dllbbbbbbcd", "dbbbbbbblcd", ".dbbbbllcd.", ".ddcccccdd.", "...ddddd..."], k, -5, -4)

static func _belklein(n: String) -> Art.Plaat:
	var k := {"d": KIKKER[n][3], "b": KIKKER[n][1], "l": KIKKER[n][0], "c": KIKKER[n][2], "w": Color("#FFFFFF")}
	return Teken.vel([".ddd.", "dlwbd", "dwbbd", "dbbcd", ".ddd."], k, -2, -2)

static func _plop(i: int) -> Art.Plaat:
	var r: float = [4.5, 6.5, 8.5][i]
	var img := Image.create_empty(20, 20, false, Image.FORMAT_RGBA8)
	for j in 8:
		var v := Vector2.from_angle(j * TAU / 8.0 + 0.2) * r
		for k in ([2, 2, 1] as Array)[i]:
			var p: Vector2 = (Vector2(10, 10) + v - v.normalized() * float(k)).floor()
			img.set_pixel(int(p.x), int(p.y), Color("#FFFFFF") if k == 0 else Color("#CFE8EE"))
	return Art.Plaat.new(img, -10, -10)

# ------------------------------------------------------------------ wat er regent, de krekel, een brief

static func _regen(uit: Dictionary) -> void:
	var j := {"r": Color("#E0556A"), "R": Color("#AE3A56"), "l": Color("#F79AA4"), "d": Color("#7C2C46")}
	uit["regen/jam#0"] = Teken.vel(["...d....", "..drd...", "..drrd..", ".drlrd..", "drllrRd.", "drlrrRd.", "drrrRRd.", ".ddddd.."], j, -4, -4)
	uit["regen/jam#1"] = Teken.vel([".........", "...ddd...", ".ddrrrdd.", "drllrrrRd", "drrrrRRRd", ".ddddddd."], j, -4, -4)      # een klodder die net landt
	var g := {"y": Color("#FBD673"), "Y": Color("#E3A94C"), "l": Color("#FFF0B4"), "d": Color("#8E6440"), "z": Color("#7C6A62")}
	uit["regen/laars#0"] = Teken.vel(["ddddd...", "dlyYd...", "dlyYd...", "dlyYd...", "dlyyddd.", "dlyyyyYd", "dyyyyYYd", "zzzzzzzz"], g, -4, -4)
	uit["regen/laars#1"] = Teken.vel(["...ddddd", "...dYyld", "...dYyld", "...dYyld", ".dddyyld", "dYyyyyld", "dYYyyyyd", "zzzzzzzz"], g, -4, -4)
	var h := {"v": Color("#8A78BE"), "V": Color("#66588C"), "l": Color("#B7A8DE"), "d": Color("#4A3F6A"), "p": Color("#F3A9BA")}
	uit["regen/hoed#0"] = Teken.vel([".dddddd.", ".dlvvVd.", ".dlvvVd.", ".dlvvVd.", ".dpppPd.".replace("P", "p"), "dddddddd", "dlvvvVVd", "dddddddd"], h, -4, -4)
	uit["regen/hoed#1"] = Teken.vel(["dddddddd", "dlvvvVVd", "dddddddd", ".dppppd.", ".dlvvVd.", ".dlvvVd.", ".dlvvVd.", ".dddddd."], h, -4, -4)

static func _krekel(uit: Dictionary) -> void:
	var k := {"d": Color("#5D4A3E"), "b": Color("#A7744E"), "l": Color("#D3A06E"), "g": Color("#7F9C4E"), "w": Color("#FFFDF6"), "x": Color("#3E3238")}
	uit["krekel#0"] = Teken.vel(["d...........d..", ".d.........d...", "..dddd....d....", ".dbbbbdddd...d.", "dbwxbblllldd.dd", "dbwxblbbbbbldbd", ".dbbbbbbbbbbbd.", "..ddbdddbddbd..", "..d.d..d.d..d..", ".d..d..d.d...d."], k, -7, -9)
	uit["krekel#1"] = Teken.vel([".d.........d.l.", ".d........d.lld", "..dddd...d.lldd", ".dbbbbddd.llld.", "dbwxbbbbdlllddd", "dbwxbbbbbbbbdbd", ".dbbbbbbbbbbbd.", "..ddbdddbddbd..", "..d.d..d.d..d..", ".d..d..d.d...d."], k, -7, -9)

## Een brief die uit de lucht dwarrelt: plat, scheef, op zijn kant, en scheef de andere kant op.
static func _brief(uit: Dictionary) -> void:
	var p := [Color("#FFFDF6"), Color("#FFF6E2"), Color("#F1E2C6"), Color("#D9C3A4"), Color("#A98F7C")]
	for i in 4:
		var t := Penseel.new(28, 22)
		var h: float = [0.0, 24.0, 0.0, -24.0][i]
		if i == 2: t.bk(5, 9, 23, 13, p, {"rond": 1, "toon": 2})
		else:
			t.bk(4, 5, 24, 17, p, {"rond": 1, "toon": 1, "hoek": h})
			var m := Vector2(14, 11)
			var r := func(x: float, y: float) -> Array:
				var v := (Vector2(x, y) - m).rotated(deg_to_rad(h)) + m
				return [v.x, v.y]
			t.st([r.call(4.5, 5.5), r.call(14, 12), r.call(23.5, 5.5)], 1.3, [p[3], p[3], p[3], p[3], p[4]], {"glad": true, "lijn": false})
			var z: Array = r.call(14, 11.5)
			t.ov(z[0], z[1], 2.2, 2.2, Palet.ROOD)
		var img: Image = t.klaar(true)
		uit["brief#%d" % i] = Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)
