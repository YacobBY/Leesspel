# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de grot.
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Helm := preload("res://kern/mol_helm.gd")
const Ruis := preload("res://kern/ruis.gd")

const OOG := Color("#4A3F47")
const WIT := Color("#FFFFFF")

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["glim"]

static func tabel() -> Dictionary:
	return {"kristal": kristal, "eiland": eiland, "druipsteen": druipsteen, "mijnpoort": mijnpoort, "plafondtafel": plafondtafel, "vleermuis": vleermuis, "kleintje": kleintje,
		"tekening": tekening, "hert": hert, "slakkop": slakkop, "olm": olm, "molgat": molgat, "steenplaat": steenplaat, "wormen": wormen, "glim": glim, "druppel": druppel, "voorrand": voorrand}

## [voet x, y, top x, y, halve breedte, soort], van achter naar voren; pixels ten opzichte van het voetpunt.
const KRISTAL := [
	[-19, -8, -41, -63, 7.5, "b"], [20, -9, 40, -73, 8.0, "m"], [8, -12, 20, -89, 6.5, "b"],
	[-3, -6, -6, -105, 13.0, "m"], [-23, -2, -33, -34, 5.0, "r"], [22, -2, 32, -39, 5.5, "r"],
	[-13, 1, -19, -44, 6.5, "m"], [12, 2, 15, -30, 6.0, "b"], [1, 4, 0, -19, 4.5, "r"]]
const TINT := {
	"m": [Color("#FBFFFA"), Color("#E2F9EC"), Color("#C2EFDA"), Color("#9ADEC8"), Color("#73C3B5"), Color("#54A3A0"), Color("#437F88")],
	"b": [Color("#F6FCFF"), Color("#DCF1FB"), Color("#B8E0F5"), Color("#90C6EA"), Color("#6DA6D8"), Color("#5686BE"), Color("#48699E")],
	"r": [Color("#FFF8F8"), Color("#FFE4E9"), Color("#FBCAD6"), Color("#F3A9BE"), Color("#DD87A8"), Color("#BA6C98"), Color("#935A88")]}

## De grote glinstersteen: een bos geslepen zuilen. p.aan = de soorten ("m", "b", "r") die nu fel schijnen.
static func kristal(p := {}) -> Art.Plaat:
	var img := Image.create_empty(124, 124, false, Image.FORMAT_RGBA8)
	_zuilen(img, KRISTAL, 62, 112, str(p.get("aan", "")))
	return _snij(img, -62, -112)

static func _zuilen(img: Image, lijst: Array, dx: int, dy: int, aan := "") -> void:
	for q: Array in lijst:
		var a := Vector2(q[0], q[1])
		var b := Vector2(q[2], q[3])
		var lang := a.distance_to(b)
		var as_ := (b - a) / lang
		var n := Vector2(-as_.y, as_.x)                          # naar rechts
		var w: float = q[4]
		var rij: Array = TINT[q[5]]
		var fel: bool = aan.contains(q[5])
		for y in img.get_height():
			for x in img.get_width():
				var r := Vector2(x - dx, y - dy) - a
				var s := r.dot(as_)
				var t := r.dot(n)
				if s < -3.0 or s > lang + 1.0: continue
				var punt := w * 1.7
				var hw := w if s < lang - punt else w * (lang - s) / punt
				if absf(t) > hw + 1.0: continue
				var u := t / maxf(hw, 0.5)
				var k: Color
				if absf(t) > hw or s < -2.0 or s > lang: k = rij[6]
				else:
					# drie vlakken: links donker, midden licht, rechts daartussen; de kap is een trap lichter
					var i := 4 if u < -0.38 else (2 if u < 0.42 else 3)
					var kap := s > lang - punt * 1.05 - absf(u - 0.02) * w * 0.55
					if kap: i -= 2
					elif s < lang * 0.24 + float((x + y) % 2) * 2.0: i += 1
					var streep := posmod(int(s * 0.9 + u * 9.0) + int(w * 7.0), 23)
					if not kap and streep < 2 and u > -0.38 and u < 0.42: i -= 1
					if absf(u + 0.38) * hw < 0.6 or absf(u - 0.42) * hw < 0.6: i = 1 if not kap else 0
					if fel: i -= 2
					k = rij[clampi(i, 0, 5)]
				_stip(img, x, y, k)

## Zonder de lege randen: kleiner, en het tikvlak past.
static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Het rotseilandje onder de glinstersteen.
static func eiland(_p := {}) -> Array:
	var v: Array = []
	var g := [Color("#9C9CC4"), Color("#8587B3"), Color("#7073A0"), Color("#5F618E")]
	Vorm.ell(v, 0, 0, 1, 12.5, 4.2, 10, g[1], {"e": 2.4, "ymin": 0})
	Vorm.ell(v, -8, 0, 8, 6, 3.0, 5, g[1], {"e": 2.4, "ymin": 0})
	Vorm.ell(v, 10, 0, -8, 6, 3.0, 5, g[1], {"e": 2.4, "ymin": 0})
	for q in v:
		var h := Ruis.vlek(q["x"] * 1.0 + 40.0, q["z"] * 1.0 + q["y"] * 3.0, 5.0, 4)
		q["k"] = g[0] if h > 0.66 else (g[1] if h > 0.36 else g[2])
		if q["y"] == 0: q["k"] = g[3]
	return v

## Een staande druipsteen, plat getekend zoals die aan het plafond (Wand.pegel), maar natter. hoog en r in pixels.
static func druipsteen(p := {}) -> Art.Plaat:
	var hoog := int(p.get("hoog", 40))
	var r: float = p.get("r", 9.0)
	var zaad := int(p.get("zaad", 1))
	var b := int(r * 2.0) + 8
	var img := Image.create_empty(b, hoog + 6, false, Image.FORMAT_RGBA8)
	var rij := [Color("#D6D6E6"), Color("#B4B4D0"), Color("#9695BB"), Color("#7C79A4"), Color("#67628F")]
	for y in hoog + 5:
		var h := hoog - y                                 # hoogte boven de grond
		var t := clampf(float(h) / hoog, 0.0, 1.0)
		var w := (r * 0.78 * pow(1.0 - t, 0.62) + 1.6) * (0.86 + 0.32 * Ruis.vlek(y, 0.0, 7.0, zaad)) + maxf(0.0, 6.0 - h) * 0.28
		var m := b / 2.0 + (Ruis.vlek(y, 9.0, 13.0, zaad) - 0.5) * 3.0 * t
		for x in b:
			var u := (x - m) / w
			# de voet is rond: opzij houdt hij eerder op
			if absf(u) > 1.0 or (h < 0 and -h > 4.0 * sqrt(maxf(0.0, 1.0 - u * u))): continue
			var s := u + (Ruis.vlek(x * 1.6, y, 6.0, zaad + 3) - 0.5) * 0.5
			var i := 1 if s > 0.40 else (2 if s > -0.25 else 3)
			if s > 0.62 and Ruis.vlek(0.0, y, 5.0, zaad + 7) > 0.45: i = 0
			if y < 4: i = maxi(0, i - 1)
			if Ruis.vlek(3.0, y, 3.4, zaad + 11) > 0.74: i = mini(4, i + 1)
			img.set_pixel(x, y, rij[i])
	# lijntje eromheen
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in b:
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < b and q.y < img.get_height() and img.get_pixelv(q).a > 0.5: uit.set_pixel(x, y, Color("#4C466C"))
	return Art.Plaat.new(uit, -b / 2, -hoog)

## Stutten van hout om de gang; hij loopt langs x en staat voor de rechter wand. Aan de balk hangt een lampje.
static func mijnpoort(_p := {}) -> Array:
	var v: Array = []
	var ho: Array = Palet.HOUT
	for x in [0, 19]:
		Vorm.bx(v, x, 0, 0, 3, 28, 3, ho[3])
		Vorm.bx(v, x - 1, 0, -1, 5, 2, 5, Palet.GROT[2])
	Vorm.bx(v, -3, 28, 0, 28, 4, 3, ho[2])
	for q in v:
		var n := Ruis.vlek(q["x"] * 1.0, q["y"] * 0.5 if q["y"] < 28 else q["y"] * 3.0, 3.0, 6)
		if q["y"] > 1 and n > 0.62: q["k"] = ho[4]
	Vorm.tak(v, Vector3(3, 22, 1), Vector3(7, 27, 1), 0.7, ho[4])
	Vorm.bx(v, 15, 24, 3, 1, 5, 1, Palet.GROT[4])
	Vorm.bx(v, 14, 23, 3, 4, 1, 4, ho[5])
	Vorm.bx(v, 14, 19, 3, 4, 4, 4, Palet.LICHT)
	Vorm.verf(v, 15, 16, 20, 21, 6, 6, Palet.VUUR)
	Vorm.verf(v, 17, 17, 20, 21, 4, 5, Palet.VUUR)
	Vorm.bx(v, 14, 18, 3, 4, 1, 4, ho[5])
	return v

# ------------------------------------------------------------------ platte figuurtjes: bollen met drie tinten en een lijntje eromheen

const LIJN := Color("#4E3A54")
const HUID := [Color("#F6D9C4"), Color("#E6BDA4"), Color("#CB9A88")]
const VACHT := [Color("#D9A98C"), Color("#BE8976"), Color("#9A6A68")]
const VLEUGEL := [Color("#BE88A0"), Color("#98688E"), Color("#754F78")]
const OLM := [Color("#FFE6E8"), Color("#FBCAD3"), Color("#EDA5B6")]
const SLAK := [Color("#FFE9B4"), Color("#F7CB86"), Color("#DF9F64")]

## rij = [licht, midden, donker]. op: hoek (radialen), lijn (Color, of null = geen lijn), tot (onderste rij), van (bovenste rij).
static func _bol(img: Image, cx: float, cy: float, rx: float, ry: float, rij: Array, op := {}) -> void:
	var h: float = op.get("hoek", 0.0)
	var lijn = op.get("lijn", LIJN)
	var binnen := func(x: int, y: int) -> bool:
		if y > int(op.get("tot", 9999)) or y < int(op.get("van", -9999)): return false
		var q := Vector2(x - cx, y - cy).rotated(-h)
		return pow(absf(q.x) / rx, 2.2) + pow(absf(q.y) / ry, 2.2) <= 1.0
	var r := ceili(maxf(rx, ry)) + 2
	for y in range(floori(cy) - r, ceili(cy) + r + 1):
		for x in range(floori(cx) - r, ceili(cx) + r + 1):
			if binnen.call(x, y):
				var l := (x - cx) / rx * 0.5 - (y - cy) / ry * 0.75
				_stip(img, x, y, rij[0] if l > 0.42 else (rij[1] if l > -0.38 else rij[2]))
			elif lijn != null and y <= int(op.get("tot", 9999)) and (binnen.call(x - 1, y) or binnen.call(x + 1, y) or binnen.call(x, y - 1) or binnen.call(x, y + 1)): _stip(img, x, y, lijn)

static func _veel(img: Image, punten: Array, kl: Color, lijn = LIJN) -> void:
	var p := PackedVector2Array(punten)
	if lijn != null:
		for i in p.size(): _streep(img, p[i], p[(i + 1) % p.size()], lijn)
	for y in img.get_height():
		for x in img.get_width():
			if Geometry2D.is_point_in_polygon(Vector2(x, y), p):
				var rand := false
				if lijn != null:
					for i in p.size():
						if Geometry2D.get_closest_point_to_segment(Vector2(x, y), p[i], p[(i + 1) % p.size()]).distance_to(Vector2(x, y)) < 0.6: rand = true
				_stip(img, x, y, lijn if rand else kl)

static func _streep(img: Image, a: Vector2, b: Vector2, k: Color, dik := 1) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var q := a.lerp(b, float(i) / n)
		for dx in dik:
			for dy in dik: _stip(img, roundi(q.x) + dx, roundi(q.y) + dy, k)

static func _vlakje(img: Image, x: int, y: int, b: int, h: int, k: Color) -> void:
	for j in h:
		for i in b: _stip(img, x + i, y + j, k)

static func _oogje(img: Image, x: int, y: int, op := {}) -> void:
	_vlakje(img, x, y, 4, 4, WIT)
	for q in [[0, 0], [3, 0], [0, 3], [3, 3]]: _stip(img, x + q[0], y + q[1], op.get("hoek", Color("#E6D5D8")))
	_vlakje(img, x + 1 + int(op.get("dx", 0)), y + 1 + int(op.get("dy", 0)), 2, 2, Color("#3F3145"))

## De eettafel van de vleermuizen hangt aan het plafond: kleed, kaars, theepot en al. Een kopje is weg (daar woont beneden een slak in).
static func plafondtafel(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(46, 42, false, Image.FORMAT_RGBA8)
	var ho := [Color("#EBCB9C"), Color("#CFA377"), Color("#A97E5C")]
	_vlakje(img, 11, 0, 24, 4, LIJN)
	_vlakje(img, 12, 0, 22, 3, ho[1])
	_vlakje(img, 12, 2, 22, 1, ho[2])
	_vlakje(img, 19, 3, 8, 12, LIJN)
	_vlakje(img, 20, 3, 6, 12, ho[1])
	_vlakje(img, 24, 3, 2, 12, ho[0])
	_vlakje(img, 20, 3, 1, 12, ho[2])
	# het kleed valt "omlaag", dus naar het plafond
	for x in range(1, 45):
		var u := posmod(x - 1, 11)
		var top: int = 12 + [2, 1, 0, 0, 0, 0, 0, 0, 0, 1, 2][u]
		for y in range(top - 1, 21):
			var ruit := (int((x - 1) / 3) + int(y / 3)) % 2 == 0
			_stip(img, x, y, LIJN if y == top - 1 or x == 1 or x == 44 or y == 20 else (Color("#EF9FB2") if ruit else Palet.WITHOUT[0]))
	# kaars
	_vlakje(img, 4, 21, 6, 2, ho[2])
	_vlakje(img, 5, 22, 5, 9, LIJN)
	_vlakje(img, 6, 22, 3, 8, Palet.WITHOUT[0])
	_vlakje(img, 6, 22, 1, 8, Palet.WITHOUT[3])
	for q in [[7, 32, 1], [6, 33, 3], [6, 34, 3], [6, 35, 3], [7, 36, 1], [7, 37, 1]]: _vlakje(img, q[0], q[1], q[2], 1, Palet.LICHT if q[1] != 33 else Palet.VUUR)
	# theepot
	var mi := [Palet.MINT[1], Palet.MINT[2], Palet.MINT[4]]
	for a in 20:
		var q := Vector2(15, 27) + Vector2(4.4, 0).rotated(PI * 0.5 + PI * a / 19.0)
		_vlakje(img, roundi(q.x) - 1, roundi(q.y) - 1, 3, 3, LIJN)
	for a in 20:
		var q := Vector2(15, 27) + Vector2(4.4, 0).rotated(PI * 0.5 + PI * a / 19.0)
		_stip(img, roundi(q.x), roundi(q.y), mi[1])
	_veel(img, [Vector2(28, 24), Vector2(35, 32), Vector2(32, 34), Vector2(26, 30)], mi[1])
	_bol(img, 22, 27, 7.4, 6.0, mi, {"van": 21})
	_vlakje(img, 18, 26, 9, 1, Palet.WITHOUT[0])
	_vlakje(img, 18, 33, 9, 2, mi[2])
	_vlakje(img, 21, 35, 3, 2, Palet.GEEL[2])
	_vlakje(img, 21, 37, 3, 1, LIJN)
	# het kopje dat er nog is
	_vlakje(img, 36, 21, 8, 6, LIJN)
	_vlakje(img, 37, 21, 6, 5, Palet.WITHOUT[0])
	_vlakje(img, 37, 22, 6, 1, Palet.ROZE[2])
	_vlakje(img, 38, 27, 4, 1, LIJN)
	return Art.Plaat.new(img, -23, 0)

## Een vleermuis, ondersteboven: pootjes aan het plafond, oren omlaag. 0 en 1 slaapt en ademt, 2 kijkt, 3 vleugels wijd, 4 zwaait, 5 lacht.
static func vleermuis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var s: float = 0.68 if p.get("klein", false) else 1.0
	const C := 30.0
	var img := Image.create_empty(60, 50, false, Image.FORMAT_RGBA8)
	for d in [-3.0, 3.0]: _vlakje(img, roundi(C + d * s), 0, 1, 5, LIJN)
	for kant in [-1.0, 1.0]:
		if k == 3 or k == 5 or (k == 4 and kant > 0.0):
			var hoger := -2.0 if k == 5 else 0.0
			var pt: Array = [[4, 6], [12, 4 + hoger], [25, 7 + hoger * 2], [25, 19 + hoger], [20, 15], [16, 24], [11, 18], [6, 24]].map(func(q): return Vector2(C + q[0] * kant * s, q[1] * s))
			_veel(img, pt, VLEUGEL[0] if kant > 0 else VLEUGEL[1])
			for q in [[25, 18], [16, 23]]: _streep(img, Vector2(C + 12 * kant * s, 5 * s), Vector2(C + q[0] * kant * s, q[1] * s), VLEUGEL[2])
	_bol(img, C, 13 * s, 7.6 * s, 10 * s, VACHT, {"van": 3})
	_bol(img, C, 14 * s, 4.4 * s, 7 * s, HUID, {"lijn": null})
	var a := 0.7 if k == 1 else 0.0
	for kant in [1.0, -1.0]:
		if k < 3 or (k == 4 and kant < 0.0): _bol(img, C + kant * (4.6 + a) * s, 13 * s, (4.8 + a) * s, 10.4 * s, VLEUGEL, {"hoek": -0.10 * kant, "van": 2})
	for kant in [-1.0, 1.0]:
		_veel(img, [[2.5, 34], [12, 46], [11, 28]].map(func(q): return Vector2(C + q[0] * kant * s, q[1] * s)), VACHT[1])
		_veel(img, [[5.5, 35], [10.4, 42], [10, 33]].map(func(q): return Vector2(C + q[0] * kant * s, q[1] * s)), Palet.ROZE[2], null)
	_bol(img, C, 28.5 * s, 11 * s, 8.6 * s, VACHT)
	_bol(img, C, 27 * s, 8 * s, 6 * s, HUID, {"lijn": null})
	var ey := roundi(29 * s)
	for kant in [-1, 1]:
		var x := roundi(C + kant * 5.2 * s)
		if k < 2:
			_vlakje(img, x - 1, ey, 3, 1, LIJN)
			for d in ([-2, 2] if s == 1.0 else []): _stip(img, x + d, ey - 1, LIJN)
		elif k == 5:
			_vlakje(img, x - 1, ey + 1, 3, 1, LIJN)
			for d in [-2, 2]: _stip(img, x + d, ey, LIJN)
		else: _oogje(img, x - 2, ey - 1, {"dy": 1})
	_vlakje(img, 29, roundi(26 * s), 3, 1, Palet.ROZE[4])
	if k >= 3:
		_vlakje(img, 27, 21, 7, 4, Color("#8A4A60"))
		_vlakje(img, 28, 22, 5, 2, Palet.ROZE[3])
		for x in [28, 32]: _vlakje(img, x, 21, 1, 2, WIT)
	else:
		_vlakje(img, 29, roundi(23.4 * s), 3, 1, LIJN)
		for x in [28, 32]: _stip(img, x, roundi(23.4 * s) + 1, LIJN)
	# zelfde randen voor alle standen van het slapende dier: dan past het tikvlak
	if k < 2: return Art.Plaat.new(img.get_region(Rect2i(roundi(C - 15 * s), 0, roundi(30 * s) + 1, roundi(48 * s))), roundi(-15 * s), 0)
	return _snij(img, -30, 0)

static func kleintje(p := {}) -> Art.Plaat: return vleermuis(p.merged({"klein": true}))

## De olm: een roze grotdier dat met snorkel en duikbril zwemt. 0 belletjes, 1 snorkel, 2 snorkel en bril, 3 kop, 4 spuit water, 5 lacht en zwaait.
static func olm(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const W := 46                                       # de waterlijn
	var img := Image.create_empty(56, 52, false, Image.FORMAT_RGBA8)
	var sch := Color("#E2F6F4")
	if k == 0: return Teken.vel([
		"......ww...", ".....w..w..", ".....w..w..", "......ww...", ".www.......", "w...w...ww.", "w...w..w..w", "w...w..w..w", ".www....ww."], {"w": Color("#BFEDE8")}, -5, -10)
	var z: int = [0, 14, 9, 0, 0, 0][k]                       # zo diep zit hij nog
	if k >= 2:
		for kant in [-1.0, 1.0]:                           # kieuwen: drie veren aan elke kant
			for i in 3:
				var van := Vector2(28 + kant * 10, 24 + i * 4 + z)
				var naar := van + Vector2(kant * [9, 11, 8][i], [-8, -3, 3][i])
				_streep(img, van, naar, LIJN, 4)
			for i in 3:
				var van := Vector2(28 + kant * 10, 24 + i * 4 + z)
				var naar := van + Vector2(kant * [9, 11, 8][i], [-8, -3, 3][i])
				_streep(img, van + Vector2(1, 1), naar + Vector2(1, 1), Palet.ROZE[3], 2)
		_bol(img, 28, 40 + z, 9, 9, OLM, {"tot": W})
		_bol(img, 28, 26 + z, 14, 11, OLM, {"tot": W})
		_bol(img, 28, 31 + z, 9, 4.5, [OLM[0], OLM[0], OLM[1]], {"lijn": null, "tot": W})
	# snorkel, rechts langs de kop
	var top: int = 4 + z
	_vlakje(img, 42, top, 5, W - top, LIJN)
	_vlakje(img, 43, top + 1, 3, W - top - 1, Palet.GEEL[2])
	_vlakje(img, 43, top + 1, 1, W - top - 1, Palet.GEEL[4])
	_vlakje(img, 43, top + 1, 3, 4, Palet.ROOD[2])
	if k >= 2:
		var gr := {"n": LIJN, "b": Color("#BFE6F5"), "c": Color("#E6F8FC"), "r": Palet.ROOD[2]}
		_vlakje(img, 13, 22 + z, 30, 3, Palet.ROOD[2])          # het bandje
		for x in [15, 28]:
			_vlakje(img, x + 1, 18 + z, 11, 11, LIJN)
			_vlakje(img, x, 19 + z, 13, 9, LIJN)
			_vlakje(img, x + 1, 19 + z, 11, 9, gr["b"])
			_streep(img, Vector2(x + 8, 19 + z), Vector2(x + 11, 22 + z), gr["c"])
			if k == 5: 
				_vlakje(img, x + 4, 23 + z, 5, 1, LIJN)
				for d in [3, 9]: _stip(img, x + d, 24 + z, LIJN)
			else:
				_vlakje(img, x + 4, 21 + z, 4, 5, Color("#3F3145"))
				_vlakje(img, x + 6, 22 + z, 1, 2, WIT)
		if k == 5:
			_vlakje(img, 24, 31, 9, 1, LIJN)
			_vlakje(img, 25, 32, 7, 2, Color("#A85070"))
			_vlakje(img, 26, 34, 5, 1, LIJN)
			_bol(img, 9, 34, 3.6, 4.2, OLM)                          # een handje zwaait
			for q in [[6, 28], [9, 27], [12, 28]]: _vlakje(img, q[0], q[1], 2, 4, OLM[0])
			_streep(img, Vector2(12, 38), Vector2(18, 43), OLM[1], 3)
		elif k >= 3:
			_vlakje(img, 25, 33, 7, 1, LIJN)
			for x in [24, 32]: _stip(img, x, 32, LIJN)
	if k == 4:
		for q in [[44, 1], [44, -2], [41, -1], [47, 0], [39, 2], [49, 3], [37, 6], [51, 7], [43, -3], [46, -3]]: _vlakje(img, q[0], q[1] + 1, 2, 2, sch)
	# de rand van het water: schuim eromheen
	for x in 56:
		if img.get_pixel(x, W - 1).a > 0.5 or (x > 0 and img.get_pixel(x - 1, W - 1).a > 0.5) or (x < 55 and img.get_pixel(x + 1, W - 1).a > 0.5): _vlakje(img, x, W, 1, 2, sch if x % 7 else Color("#9ADCD6"))
	return _snij(img, -28, -W)

## Een theekopje op zijn kop, met een slak eronder. 0 kopje, 1 oogjes, 2 kruipt, 3 kruipt, 4 kijkt je aan, 5 schrikt.
static func slakkop(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const V := 38                                       # de grond
	var img := Image.create_empty(62, 44, false, Image.FORMAT_RGBA8)
	var til: int = [0, 11, 4, 4, 4, 8][k]
	if k == 1:                                          # het kopje gaat een kiertje omhoog: twee ogen in de kier
		_bol(img, 23, V - 3, 11, 5.4, SLAK, {"tot": V + 1})
		_vlakje(img, 14, V - 10, 19, 4, Color("#5A4560"))          # schaduw onder de rand
		for x in [16, 25]:
			_bol(img, x + 1.5, V - 4.0, 3.2, 3.2, [WIT, WIT, Color("#EADDE0")])
			_vlakje(img, x + 2, V - 5, 2, 2, Color("#3F3145"))
		_vlakje(img, 21, V, 4, 1, LIJN)
	if k >= 1:
		if k > 1:
			var l := 2 if k == 3 else 0
			_bol(img, 27 + l * 0.5, V - 1, 19 + l, 3.6, SLAK, {"tot": V + 1})
			_bol(img, 43 + l, V - 8, 4.2, 8.5, SLAK, {"hoek": 0.25, "tot": V + 1})
			_vlakje(img, 38 + l, V - 4, 6, 4, SLAK[1])
		var hx: float = [0, 34, 46, 48, 46, 45][k]
		var hy: float = [0, V - 2, V - 15, V - 15, V - 16, V - 14][k]
		var st: Array = [[], [], [[-3, -12], [5, -11]], [[-3, -10], [6, -12]], [[-4, -13], [5, -13]], [[-6, -14], [7, -14]]][k]
		for q in st: _streep(img, Vector2(hx, hy), Vector2(hx + q[0], hy + q[1]), SLAK[2], 2)
		if k > 1: _bol(img, hx, hy, 6.0, 5.4, SLAK)
		for q in st:
			_bol(img, hx + q[0] + 0.5, hy + q[1] - 1.5, 2.6, 2.6, [WIT, WIT, Color("#EADDE0")])
			_vlakje(img, roundi(hx + q[0]) + (1 if k < 4 else 0), roundi(hy + q[1]) - 2, 2, 2, Color("#3F3145"))
		if k in [2, 3, 4]:
			_vlakje(img, roundi(hx), roundi(hy) + 2, 4, 1, LIJN)
			_stip(img, roundi(hx) + 4, roundi(hy) + 1, LIJN)
			_stip(img, roundi(hx) - 1, roundi(hy) + 1, LIJN)
			_vlakje(img, roundi(hx) - 4, roundi(hy) + 1, 2, 1, Palet.ROZE[2])
		elif k == 5: _vlakje(img, roundi(hx) + 1, roundi(hy) + 1, 3, 3, Color("#8A4A60"))
	_kopje(img, 23, V - til)
	return _snij(img, -30, -V) if k > 0 else Art.Plaat.new(img.get_region(Rect2i(4, 14, 42, 30)), 4 - 30, 14 - V)

## Wit kopje op zijn kop: (x, y) = het midden van de rand onderaan.
static func _kopje(img: Image, x: int, y: int) -> void:
	var wi := [Color("#FFFDF6"), Color("#F1E9E6"), Color("#CFC3CE")]
	for a in 28:                                        # het oor
		var q := Vector2(x + 13, y - 9) + Vector2(5.5, 0).rotated(TAU * a / 28.0)
		_vlakje(img, roundi(q.x) - 1, roundi(q.y) - 1, 4, 4, LIJN)
	for a in 28:
		var q := Vector2(x + 13, y - 9) + Vector2(5.5, 0).rotated(TAU * a / 28.0)
		_vlakje(img, roundi(q.x), roundi(q.y), 2, 2, wi[1])
	for j in range(-20, 5):
		for i in range(-15, 16):
			var hw := 8.0 + minf(1.0, (j + 19) / 5.0) * 2.0 + (j + 19) * 0.16            # onderaan (de rand) breder
			var boven := -18.0 - 2.4 * sqrt(maxf(0.0, 1.0 - pow(i / 8.5, 2.0)))
			var onder := 3.4 * sqrt(maxf(0.0, 1.0 - pow(i / (hw + 0.5), 2.0)))
			if j < boven or j > onder or absf(i) > hw: continue
			var rand := absf(i) > hw - 1.0 or j > onder - 1.0 or j < boven + 1.0
			var u := i / hw
			var k: Color = wi[2] if u < -0.45 else (wi[0] if u > 0.0 else wi[1])
			var yy := j - onder                                # langs de bolle rand mee
			if yy > -8.0 and yy < -3.0: k = Color("#F0A3B6") if u > -0.45 else Color("#CC7F9C")
			if yy > -6.6 and yy < -4.2 and posmod(i, 6) in [2, 3]: k = WIT
			if j < -17.0 + 1.6 * sqrt(maxf(0.0, 1.0 - pow(i / 8.5, 2.0))): k = wi[0]
			_stip(img, x + i, y + j, LIJN if rand else k)
	# het voetje, nu bovenop
	_bol(img, x, y - 18, 5.4, 1.8, [wi[1], wi[1], wi[2]], {"lijn": Color("#9C8C9E")})

const OKER := {"a": Color("#C07A5A"), "d": Color("#7E4F50"), "w": Color("#FFF6EC"), "r": Color("#C4585A"), "o": Color("#E0A05E"), "l": Color("#8E6A72")}

## Rotstekening die niet beweegt: een hert in galop en een rij pootjes.
static func hert(_p := {}) -> Art.Plaat:
	return Teken.vel([
		"......................d..d...",
		".................d..d.d.d....",
		".................d.d..dd.....",
		"..................dd.d.......",
		"...................ddd.......",
		"....................aa.......",
		"...................aaaaa.....",
		"..................aaaaaaa....",
		".................aaaa........",
		"..aaaaaaaaaaaaaaaaaa.........",
		".aaaaaaaaaaaaaaaaaaa.........",
		"a.aaaaaaaaaaaaaaaaa..........",
		"..aaaaaaaaaaaaaaaaa..........",
		"..aaaaa..aaaaaaaaa...........",
		"..aaa........aaaaaa..........",
		".aa.aa.......aa..aaa.........",
		".a...aa.....aa.....aa........",
		"a......a....a........a.......",
		".............................",
		"...w.w.....w.w.....w.w.......",
		"..w.w.w...w.w.w...w.w.w......",
		"...www.....www.....www......."], OKER)

## Het hondje met de vlieger op de rotswand. 0 staat, 1 de vlieger trekt, 2 .. 4 daar gaat hij, 5 ondersteboven.
static func tekening(p := {}) -> Art.Plaat:
	const B := 48
	const H := 46
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var hond: Array = [
		"..........a..a.", ".........aa.aa.", "a........aaaaa.", "aa.......aadaaa", ".aaaaaaaaaaaaa.", "..aaaaaaaaaa...", "..aaaaaaaaaa...", "..aaa...aaaa...", "..a.a...a..a...", "..a.a...a..a..."]
	var hp: Vector2i = [Vector2i(2, 36), Vector2i(4, 35), Vector2i(8, 28), Vector2i(12, 20), Vector2i(17, 15), Vector2i(21, 16)][k]
	var vp: Vector2i = [Vector2i(33, 22), Vector2i(36, 18), Vector2i(38, 13), Vector2i(41, 8), Vector2i(42, 7), Vector2i(42, 8)][k]
	# het touw hangt een beetje door
	var van := Vector2(hp + Vector2i(13, 5))
	var naar := Vector2(vp + Vector2i(0, 6))
	for i in 40:
		var t := i / 39.0
		var q := van.lerp(naar, t) + Vector2(0, sin(t * PI) * (4.0 if k == 0 else 1.0))
		_stip(img, roundi(q.x), roundi(q.y), OKER["d"])
	if k == 5: hond.reverse()
	for y in hond.size():
		for x in 15:
			if hond[y][x] != ".": _stip(img, hp.x + x, hp.y + y, OKER[hond[y][x]])
	for y in range(-6, 7):                                     # de vlieger: een ruit in vier vlakken
		for x in range(-5, 6):
			if absf(x) / 5.4 + absf(y) / 6.4 > 1.0: continue
			_stip(img, vp.x + x, vp.y + y, OKER["r"] if (x < 0) == (y < 0) else OKER["w"])
	return Art.Plaat.new(img, -B / 2, -H + 1)

static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Een kei met een rond hol. Kijkt naar links onder. beeld: zie _mol, 0 = niemand.
static func molgat(p := {}) -> Art.Plaat:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var g: Array = Palet.GROT
	# [x, z, b, d, hoog]: hoekige brokken tegen elkaar aan
	for q in [[-9, -9, 19, 18, 17], [-12, -15, 13, 14, 21], [-13, -3, 12, 13, 24], [-6, 5, 13, 9, 13], [-1, -16, 9, 9, 10], [-12, 7, 9, 9, 8]]:
		for x in q[2]:
			for z in q[3]:
				# een schuine kant bovenaan, en de hoeken eraf
				if (x in [0, q[2] - 1]) and (z in [0, q[3] - 1]): continue
				var top: int = q[4] - (1 if x > q[2] - 3 or z > q[3] - 3 else 0) - (2 if x == q[2] - 1 or z == q[3] - 1 else 0)
				for y in top: v.append({"x": q[0] + x, "y": y, "z": q[1] + z, "k": g[1]})
	for q in v:
		var h := Ruis.vlek(q["x"] * 1.0 + q["y"] * 0.5, q["z"] * 1.0 + q["y"] * 0.7 + 60.0, 7.0, 9)
		q["k"] = g[0] if h > 0.66 else (g[1] if h > 0.3 else g[2])
	var uit: Array = []
	var donker := Color("#3E3354")
	for q in v:
		var r := Vector2(q["y"] - 7.0, q["z"]).length()
		if q["y"] < 7: r = maxf(absf(q["z"]), 0.0)
		if r < 6.2 and q["x"] > 6: continue
		if r < 6.2 and q["x"] > 4: q["k"] = donker
		elif r < 7.8 and q["x"] > 6: q["k"] = Palet.HOUT[2] if int(q["y"] + q["z"] + 40) % 5 else Palet.HOUT[3]
		uit.append(q)
	v = uit
	Vorm.bx(v, 7, 0, -6, 7, 1, 12, donker)
	Vorm.bx(v, 14, 0, -4, 6, 1, 9, Palet.ROOD[2])               # matje met slofjes
	for z in [-2, 2]:
		Vorm.bx(v, 15, 1, z, 4, 1, 2, Palet.BLAUW[1])
		Vorm.bx(v, 17, 2, z, 2, 1, 2, Palet.BLAUW[2])
	for _i in 3: v = Art.kwartslag(v)
	var pl := Art.bak(v)
	_zuilen(pl.img, [[0, 0, -4, -15, 3.4, "m"], [6, 2, 10, -11, 3.0, "r"]], 50, 22)
	if k > 0: _mol(pl.img, -pl.dx - 17, -pl.dy + 13, k)
	return pl

## De mol in zijn deur; (x, y) = zijn voeten. 1 alleen oogjes, 2 half wakker, 3 moppert, met zijn kaars omhoog.
static func _mol(img: Image, x: int, y: int, k: int) -> void:
	if k == 1:
		for d in [-5, 2]:
			_vlakje(img, x + d + 1, y - 22, 4, 4, Color("#FFF2C2"))
			_vlakje(img, x + d + 2, y - 21, 2, 2, Color("#3F3145"))
		return
	var vm := [Color("#8E87AE"), Color("#6C6690"), Color("#524C74")]
	var ja := [Palet.BLAUW[1], Palet.BLAUW[2], Palet.BLAUW[3]]
	_bol(img, x, y - 7, 9.5, 9, ja, {"tot": y})
	for q in [[0, -11], [0, -7], [0, -3]]: _vlakje(img, x + q[0], y + q[1], 2, 2, Palet.WITHOUT[0])
	_bol(img, x, y - 19, 11, 8.5, vm)
	# snuit met een roze neus
	_bol(img, x, y - 15, 6, 4, [Color("#B8B0CC"), Color("#A49BBE"), Color("#8E87AE")], {"lijn": null})
	_bol(img, x, y - 17, 2.6, 1.9, [Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]])
	if k == 2:
		for d in [-7, 4]: _vlakje(img, x + d, y - 20, 4, 1, LIJN)
		_vlakje(img, x - 1, y - 13, 3, 1, LIJN)
	else:
		for d in [-7, 4]: _oogje(img, x + d, y - 23)
		_streep(img, Vector2(x - 8, y - 25), Vector2(x - 4, y - 24), LIJN)       # boze wenkbrauwen
		_streep(img, Vector2(x + 4, y - 24), Vector2(x + 8, y - 25), LIJN)
		_vlakje(img, x - 2, y - 14, 5, 3, Color("#8A4A60"))
		_vlakje(img, x - 1, y - 12, 3, 1, Palet.ROZE[3])
	# onder de bontmuts zit zijn helm
	Helm.px(img, x + 0.5, y - 24, 11.0, 0.45)
	y -= 4
	_bol(img, x + 0.5, y - 26, 11.5, 11.0, [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3]], {"tot": y - 24})
	for a in range(-10, 12): for b in 2: _stip(img, x + a, y - 31 + b + a * a / 60, Palet.BLAUW[3])
	for s in [-1, 1]:                                    # de oorflappen, elk met een kwastje
		_vlakje(img, x + s * 12, y - 12, 1, 4, Palet.GEEL[3])
		_vlakje(img, x + s * 12 - 1, y - 9, 3, 4, Palet.GEEL[2])
		_bol(img, x + s * 12, y - 18, 3.4, 7.0, [Bontmuts.BONT[0], Bontmuts.BONT[1], Bontmuts.BONT[2]])
	_vlakje(img, x - 11, y - 28, 24, 6, LIJN)
	for a in 22: _vlakje(img, x - 10 + a, y - 27, 1, 4, Bontmuts.BONT[2 if a % 5 == 4 else (0 if a % 5 == 1 else 1)])
	y += 4
	if k == 3:                                          # kaars op een schoteltje
		_bol(img, x - 11, y - 9, 3, 2.6, vm)
		_vlakje(img, x - 17, y - 12, 9, 3, LIJN)
		_vlakje(img, x - 16, y - 12, 7, 2, Palet.GEEL[2])
		_vlakje(img, x - 15, y - 21, 5, 10, LIJN)
		_vlakje(img, x - 14, y - 20, 3, 8, Palet.WITHOUT[0])
		for q in [[-13, -26, 1], [-14, -25, 3], [-14, -24, 3], [-14, -23, 3], [-13, -22, 1]]: _vlakje(img, x + q[0], y + q[1], q[2], 1, Palet.LICHT if q[1] < -23 else Palet.VUUR)

## De platte steen waar iemand op gekrast heeft: drie regels, een pootje en een pijl.
static func steenplaat(_p := {}) -> Array:
	var v: Array = []
	for z in range(-14, 14):
		var top := 25 + roundi((Ruis.vlek(z, 0.0, 7.0, 8) - 0.5) * 7.0) - maxi(0, absi(z) - 10) * 2
		for y in top:
			var dik := 7 - (1 if y > top - 3 else 0)
			for x in range(-3, dik - 3):
				var h := Ruis.vlek(z + 30.0, y * 1.2, 7.0, 12)
				var k: Color = Palet.GROT[1] if h > 0.36 else Palet.GROT[2]
				if x == dik - 4 and y > 2 and y < top - 3 and absi(z) < 12: k = Color("#CFC3CE") if h > 0.4 else Color("#C0B4C6")
				v.append({"x": x, "y": y, "z": z, "k": k})
	var kr := Color("#6A4A62")
	var regels := [[19, [[-9, -6], [-4, 0], [2, 3], [5, 9]]], [15, [[-9, -8], [-6, -2], [0, 4], [6, 8]]], [11, [[-9, -5], [-3, 1]]]]
	for r in regels:
		for s in r[1]: Vorm.verf(v, 2, 9, r[0], r[0], -s[1], -s[0], kr)
	for q in [[8, 5], [8, 7], [7, 3], [7, 9], [5, 5], [5, 6], [5, 7], [4, 5], [4, 6], [4, 7], [6, 6]]: Vorm.verf(v, 2, 9, q[0], q[0], -q[1], -q[1], Color("#C07A5A"))
	return v

## Gloeiwormpjes aan het plafond. 0 zomaar, 1 en 2 kruipen, 3 een lachend gezicht, 4 het knipoogt.
static func wormen(p := {}) -> Art.Plaat:
	const B := 48
	const H := 36
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var gezicht := [[15, 9], [15, 12], [32, 9], [32, 12], [10, 20], [13, 24], [17, 27], [22, 29], [26, 29], [31, 27], [35, 24], [38, 20]]
	for i in 12:
		var a := Vector2(3 + Ruis.heel(i, 1, 7) % 40, 3 + Ruis.heel(i, 2, 7) % 28)
		var b := Vector2(gezicht[i][0], gezicht[i][1])
		if k == 4 and i in [2, 3]: b = Vector2(30 + (i - 2) * 4, 11)
		var t: float = [0.0, 0.35, 0.75, 1.0, 1.0][k]
		var q := a.lerp(b, t) + Vector2(0, sin(t * PI) * 4.0 * (1 if i % 2 else -1))
		var x := roundi(q.x)
		var y := roundi(q.y)
		var halo := Color("#4E6A78") if k < 3 else Color("#6C9A8A")
		for dy in range(-2, 4):
			for dx in range(-2, 4):
				var af := Vector2(dx - 0.5, dy - 0.5).length()
				if af < 2.6 and (af < 1.7 or (x + dx + y + dy) % 2 == 0) and img.get_pixel(clampi(x + dx, 0, B - 1), clampi(y + dy, 0, H - 1)).a < 0.5: _stip(img, x + dx, y + dy, halo)
		# zolang ze stilhangen heeft elk een draadje
		if k == 0:
			for d in range(3, 6 + i % 4, 2): _stip(img, x, y + d, Color("#5C7C86"))
		_vlakje(img, x, y, 2, 2, Color("#CDEB9A"))
		_stip(img, x, y, Color("#F4FFD0"))
	return Art.Plaat.new(img, -B / 2, -H / 2)

## Schitteringen op de glinstersteen: om de beurt een sterretje. 8 beeldjes, op hetzelfde voetpunt als kristal.
const STERREN := [[-10, -78], [36, -66], [-38, -57], [17, -34], [16, -80], [-2, -46], [-17, -30], [30, -30]]
static func glim(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(100, 110, false, Image.FORMAT_RGBA8)
	for i in STERREN.size():
		var f := posmod(k - i * 3, 8)
		if f > 2: continue
		var x: int = 50 + STERREN[i][0]
		var y: int = 108 + STERREN[i][1]
		var r: int = [1, 3, 1][f]
		for d in range(-r, r + 1):
			_stip(img, x + d, y, WIT)
			_stip(img, x, y + d, WIT)
		if r == 3:
			for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: _stip(img, x + q[0], y + q[1], WIT)
	return _snij(img, -50, -108)

## Een druppel valt van de druipsteen: p.hoog = zoveel pixels. 0 zwelt, 1 hangt, 2 .. 5 valt, 6 en 7 spat.
static func druppel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var hoog := int(p.get("hoog", 40))
	var img := Image.create_empty(15, hoog + 4, false, Image.FORMAT_RGBA8)
	var li := Color("#E6FBF8")
	var bl := Color("#9ADCD6")
	if hoog < 8: return Art.Plaat.new(img, -7, 0)
	if k == 0: _vlakje(img, 7, 0, 1, 2, li)
	elif k == 1:
		_vlakje(img, 7, 0, 1, 2, bl)
		_vlakje(img, 6, 2, 3, 2, li)
	elif k < 6:
		var y := int((hoog - 5) * [0.10, 0.32, 0.62, 0.95][k - 2])
		_vlakje(img, 7, y, 1, 2, bl)
		_vlakje(img, 6, y + 2, 3, 3, li)
		_stip(img, 6, y + 4, bl)
	else:
		for q in ([[4, 1], [10, 1], [7, 3], [5, 3], [9, 3]] if k == 6 else [[2, 2], [12, 2], [4, 0], [10, 0]]): _stip(img, q[0], hoog - q[1], li)
	return Art.Plaat.new(img, -7, 0)

## Donkere rotsen vooraan, langs de onderrand en in de bovenhoeken.
static func voorrand(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var c := [Color("#4A4468"), Color("#413C5B"), Color("#38324F")]
	for x in 270:
		var hoog := maxf(0.0, 24.0 - x * 0.42) + maxf(0.0, (x - 214.0) * 0.40) + (Ruis.vlek(x, 0.0, 13.0, 5) - 0.5) * 9.0 + (Ruis.vlek(x, 0.0, 4.0, 6) - 0.5) * 3.0
		for y in range(360 - int(maxf(0.0, hoog)), 360):
			var d := y - 360 + hoog
			img.set_pixel(x, y, c[0] if d < 2.0 else (c[1] if d < 8.0 or Ruis.vlek(x, y, 6.0, 2) > 0.55 else c[2]))
	# een paar glinsterstenen in de hoek, dichtbij
	_zuilen(img, [[4, -4, 2, -40, 7.0, "b"], [18, -4, 27, -30, 5.0, "m"], [11, -1, 14, -20, 4.5, "r"]], 0, 358)
	for x in 62:
		var hoog := 13.0 * sqrt(maxf(0.0, 1.0 - pow((x - 14) / 46.0, 2.0))) + (Ruis.vlek(x, 3.0, 5.0, 8) - 0.5) * 5.0
		for y in range(360 - int(maxf(0.0, hoog)), 360):
			var d := y - 360 + hoog
			img.set_pixel(x, y, Color("#6E6C9C") if d < 1.6 else (c[0] if d < 5.0 else c[1]))
	return Art.Plaat.new(img, 0, 0)
