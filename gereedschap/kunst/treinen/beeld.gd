# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is bij de treinen van Rem (atlas `treinen`), naam -> Art.Plaat. De loc en de wagons staan op hun rails: het voetpunt is linksonder.
##   loc  wiel/0..2  wieltje/0..2  wagon/{slaap,strand,pompoen,muziek}  deur  rem/{kijkt,praat,luister,hoog,nee}
##   klok/{52,46,40,36} (alleen de wijzerplaat: cijfers en wijzers tekent het spel)  hoorn  bankje  stoom/0..2  noot/0..2  lichtje
##   egel eend kikker elk /0..2 (stil, en twee keer spelen)  slaper/0..2  strandgast/0..1  kussen  pompoen
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Rem := preload("res://lijn/rem.gd")
const Lijn := preload("res://lijn/spullen.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const DONKER := [Color("#8C86A6"), Color("#6F6988"), Color("#5D5670"), Color("#4B455E"), Color("#3E394F")]
const RUIT := Color("#544E72")

static func platen() -> Dictionary:
	var uit := {"loc": _loc(), "deur": _deur(), "hoorn": Art.bak(Lijn._hoorn()), "bankje": _bankje()}
	for i in 3:
		uit["wiel/%d" % i] = _wiel(9.0, i)
		uit["wieltje/%d" % i] = _wiel(6.0, i)
	for w: String in ["slaap", "strand", "pompoen", "muziek"]: uit["wagon/" + w] = _wagon(w)
	for r: int in [52, 46, 40, 36]: uit["klok/%d" % r] = _klok(r)
	_rem(uit)
	_gasten(uit)
	_klein(uit)
	return uit

static func _plaat(t: Penseel, x: int, y: int) -> Art.Plaat: return _snij(t.klaar(), x, y)

static func _snij(img: Image, x: int, y: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - x, r.position.y - y)

## Een liggende ketel: licht boven, donker onder.
static func _rol(t: Penseel, x0: int, y0: int, x1: int, y1: int, rij: Array) -> void:
	t.bk(x0, y0, x1, y1, rij, {"toon": 2, "rond": 2, "glad": true})
	t.verf(Rect2i(x0, y0, x1 - x0, y1 - y0), func(_x: int, y: int, _k: Color) -> Color:
		var d := (y - y0) / float(y1 - y0)
		return rij[1 if d < 0.08 else 0 if d < 0.2 else 1 if d < 0.4 else 2 if d < 0.68 else 3 if d < 0.9 else 4])

# ------------------------------------------------------------------ de trein

static func _loc() -> Art.Plaat:
	var t := Penseel.new(118, 80)
	t.schuif = Vector2(4, 4)
	t.bk(1, 51, 102, 58, DONKER, {"toon": 2})
	t.vh([[95, 55], [103, 55], [111, 67], [93, 67]], Palet.GEEL, {"toon": 3})
	for x: int in [97, 101, 105]: t.st([[x, 57], [x + 1.5, 66]], 1.4, Palet.GEEL, {"toon": 5, "lijn": false, "glad": true})
	_rol(t, 40, 24, 88, 52, Palet.ROOD)
	for x: int in [53, 71]: _rol(t, x, 23, x + 4, 53, Palet.GEEL)
	_rol(t, 85, 22, 100, 53, DONKER)
	t.bk(98, 29, 102, 46, Palet.GEEL, {"toon": 3, "rond": 1})
	t.ov(62, 22, 6, 6.4, Palet.GEEL, {"bol": true, "toon": 2})
	t.bk(55, 24, 70, 27, Palet.GEEL, {"toon": 3})
	t.bk(87, 8, 96, 23, DONKER, {"toon": 2})
	t.bk(84, 3, 99, 9, Palet.GEEL, {"toon": 2, "rond": 1})
	t.bk(42, 50, 102, 53, Palet.GEEL, {"toon": 2})
	t.bk(3, 14, 43, 53, Palet.ROOD, {"toon": 2})
	t.bk(7, 19, 39, 43, [RUIT, RUIT, RUIT], {"glad": true})
	t.bk(6, 46, 40, 50, Palet.GEEL, {"toon": 2})
	t.bk(0, 6, 47, 14, Palet.WITHOUT, {"toon": 1, "rond": 3})
	t.bk(3, 12, 45, 15, Palet.WITHOUT, {"toon": 3})
	return _plaat(t, 4, 72)

static func _wiel(r: float, i: int) -> Art.Plaat:
	var t := Penseel.new(24, 24)
	t.ov(12, 12, r, r, Palet.GEEL, {"toon": 2})
	t.ov(12, 12, r - 2.4, r - 2.4, DONKER, {"toon": 3, "glad": true})
	for k in 3:
		var a := Vector2.from_angle((k + i / 3.0) * PI / 3.0) * (r - 1.6)
		t.st([[12 - a.x, 12 - a.y], [12 + a.x, 12 + a.y]], 1.3 if r < 8 else 1.8, Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	t.ov(12, 12, 2.2, 2.2, Palet.ROOD, {"toon": 2, "glad": true})
	return _plaat(t, 12, 12)

## Een deur die openstaat: warm licht van binnen.
static func _deur() -> Art.Plaat:
	var t := Penseel.new(24, 40)
	t.bk(2, 2, 20, 36, Palet.WITHOUT, {"toon": 1})
	t.bk(4, 4, 18, 36, [Palet.LICHT_D, Palet.LICHT_D, Palet.LICHT_D], {"glad": true, "lijn": false})
	t.bk(6, 7, 16, 36, [Palet.LICHT, Palet.LICHT, Palet.LICHT], {"glad": true, "lijn": false})
	return _plaat(t, 11, 36)

static func _wagon(w: String) -> Art.Plaat:
	var t := Penseel.new(116, 96)
	t.schuif = Vector2(6, 26)
	var k: Dictionary = {"slaap": {"lijf": Palet.BLAUW, "dak": Palet.LILA, "rand": Palet.GEEL}, "strand": {"lijf": Palet.GEEL, "dak": Palet.MINT, "rand": Palet.WITHOUT}, "pompoen": {"lijf": Palet.HOUT, "rand": Palet.GRAS},
		"muziek": {"lijf": Palet.MINT, "dak": Palet.ROZE, "rand": Palet.GEEL}}[w]
	t.bk(0, 51, 104, 57, DONKER, {"toon": 2})
	if w == "pompoen":
		for q: Array in [[18, 34, 9], [38, 32, 10], [60, 33, 9], [82, 33, 10], [28, 25, 9], [50, 22, 11], [72, 24, 9], [40, 14, 8], [61, 12, 9]]: _pompoen(t, q[0], q[1], q[2])
		t.bk(3, 34, 101, 53, k["lijf"], {"toon": 2})
		for y: int in [40, 46]: t.bk(4, y, 100, y + 1, k["lijf"], {"toon": 4, "glad": true, "lijn": false})
		for x: int in [3, 35, 66, 97]: t.bk(x, 32, x + 4, 54, k["lijf"], {"toon": 3})
		for x: int in [14, 80]: t.slinger([[x, 34], [x + 5, 39], [x + 3, 45], [x + 9, 48]], 1.6, Palet.LOOF, {"toon": 4, "lijn": false})
		for q: Array in [[16, 37], [23, 45], [84, 39], [89, 47]]: t.ov(q[0], q[1], 3, 2.2, Palet.LOOF, {"toon": 2})
		return _plaat(t, 6, 98 - 4)
	t.bk(3, 10, 101, 53, k["lijf"], {"toon": 2})
	t.bk(4, 44, 100, 47, k["rand"], {"toon": 2, "lijn": false})
	t.bk(0, 4, 104, 11, k["dak"], {"toon": 2, "rond": 3})
	t.bk(43, 19, 61, 53, k["rand"], {"toon": 1})
	t.bk(46, 22, 58, 36, [RUIT, RUIT, RUIT], {"glad": true})
	t.ov(57, 41, 1.6, 1.6, Palet.GEEL, {"toon": 3})
	for x: int in [9, 67]:
		t.bk(x, 18, x + 28, 40, k["rand"], {"toon": 1})
		t.bk(x + 2, 20, x + 26, 38, [Palet.LICHT, Palet.LICHT, Palet.LICHT] if w == "muziek" else [RUIT, RUIT, RUIT] if w == "slaap" else [Palet.WATER[1], Palet.WATER[1], Palet.WATER[1]], {"glad": true})
	match w:
		"slaap":                                                 # gordijnen dicht, een maan op de zij
			for x: int in [11, 69]:
				for i in 4: t.bk(x + i * 6, 20, x + i * 6 + 6, 38, Palet.LILA, {"toon": 2 + i % 2, "glad": true, "lijn": false})
				t.bk(x, 20, x + 24, 23, Palet.LILA, {"toon": 1, "lijn": false})
			t.bk(46, 22, 58, 36, Palet.LILA, {"toon": 3, "glad": true})
			for q: Array in [[39, 27], [64, 16], [97, 28], [6, 30]]: t.zet(q[0] - 1, q[1] - 1, [".y.", "yly", ".y."])
		"strand":                                                # een parasol en een emmer op het dak, en golven op de zij
			for x in range(4, 100, 8): t.st([[x, 50], [x + 4, 48.6], [x + 8, 50]], 1.6, Palet.WATER, {"toon": 3, "lijn": false, "glad": true, "op": true})
			t.st([[30, 5], [30, -14]], 2.0, Palet.WITHOUT, {"toon": 1})
			t.vh([[8, -8], [13, -17], [22, -22], [30, -23.5], [38, -22], [47, -17], [52, -8]], Palet.ROOD, {"toon": 2})
			for q: Array in [[[19, -8], [23, -21.5], [28, -23], [27, -8]], [[33, -8], [32, -23], [37, -21.5], [41, -8]]]: t.vh(q, Palet.WITHOUT, {"toon": 0, "op": true, "glad": true})
			t.vh([[74, -6], [90, -6], [87, 5], [77, 5]], Palet.BLAUW, {"toon": 2})
			t.ring(82, -5, 8, 8, 1.6, Palet.STEEN, {"toon": 2, "van": 180, "tot": 360})
			t.ov(82, -6, 7, 2.4, Palet.ZAND, {"toon": 2})
			t.st([[86, -7], [91, -15]], 2.4, Palet.ROOD, {"toon": 2})
		"muziek":                                                # vlaggetjes langs het dak en noten op de zij
			for i in 9: t.vh([[4 + i * 11, 11], [13 + i * 11, 11], [8.5 + i * 11, 18]], [Palet.ROOD, Palet.GEEL, Palet.BLAUW][i % 3], {"toon": 2})
			for x: int in [17, 77]:
				t.st([[x, 34], [x, 25], [x + 8, 23], [x + 8, 32]], 1.8, Palet.LILA, {"toon": 5, "lijn": false, "glad": true})
				t.ov(x - 1.6, 34, 2.6, 2.1, Palet.LILA, {"toon": 5, "glad": true, "lijn": false})
				t.ov(x + 6.4, 32, 2.6, 2.1, Palet.LILA, {"toon": 5, "glad": true, "lijn": false})
	return _plaat(t, 6, 94)

static func _pompoen(t: Penseel, x: float, y: float, r: float) -> void:
	t.st([[x, y - r * 0.7], [x + 1.6, y - r * 1.15]], 2.4, Palet.MOS, {"toon": 4})
	t.ov(x - r * 0.5, y, r * 0.62, r * 0.8, Palet.HERFST, {"toon": 3})
	t.ov(x + r * 0.5, y, r * 0.62, r * 0.8, Palet.HERFST, {"toon": 2})
	t.ov(x, y, r * 0.5, r * 0.86, Palet.HERFST, {"toon": 2})

# ------------------------------------------------------------------ Rem in het raam: tot zijn middel, het voetpunt op de vensterbank

static func _rem(uit: Dictionary) -> void:
	var d = Rem.new()
	d.id = "rem"
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	for q: Array in [["kijkt", "rust"], ["praat", "praatA"], ["luister", "luister"], ["hoog", "hoogB"], ["nee", "nietsA"], ["voelt", "blijA"]]:
		var p: Art.Plaat = d.plaat(q[1], 0)
		var hoog := -p.dy - 14                                    # zijn voeten en jaspand blijven achter het schot
		uit["rem/" + q[0]] = Art.Plaat.new(p.img.get_region(Rect2i(0, 0, p.img.get_width(), hoog)), p.dx, -hoog)

# ------------------------------------------------------------------ het orkest en de andere gasten

static func _op(p: Art.Plaat, voor: Callable, ruim := 12) -> Art.Plaat:
	var t := Penseel.new(p.img.get_width() + ruim * 2, p.img.get_height() + ruim * 2)
	t.plak(p.img, ruim, ruim)
	voor.call(t, Vector2(ruim - p.dx, ruim - p.dy))               # het voetpunt
	return _plaat(t, ruim - p.dx, ruim - p.dy)

static func _gasten(uit: Dictionary) -> void:
	var egel: GDScript = load("res://kern/gast/egel.gd")
	for i in 3:
		uit["egel/%d" % i] = _op(egel.plaat(["zit", "zit", "praatA"][i], 3), func(t: Penseel, v: Vector2) -> void: _trom(t, v + Vector2(-20, -1), i))
		uit["eend/%d" % i] = _op(Beestjes.plaat("eend", ["rust", "kwaak", "kwaak"][i], 3), func(t: Penseel, v: Vector2) -> void: _toeter(t, v + Vector2(-13, -10), i))
		uit["kikker/%d" % i] = Beestjes.plaat("kikker", ["rust", "kwaak", "hap"][i], 3) if i < 2 else Beestjes.plaat("kikker", "hurkt", 3)
		uit["slaper/%d" % i] = _op(Beestjes.plaat("eekhoorn", ["loopA", "loopB", "kijk"][i], 0), func(t: Penseel, v: Vector2) -> void: _muts(t, v + Vector2(3, -26)))
	for i in 2: uit["strandgast/%d" % i] = _op(Beestjes.plaat("krab", ["rust", "knipA"][i], 3), func(t: Penseel, v: Vector2) -> void:
		t.bk(v.x - 22, v.y - 22 - i * 2, v.x - 10, v.y - 14 - i * 2, Palet.GEEL, {"toon": 1, "hoek": -12})
		t.st([[v.x - 19, v.y - 18 - i * 2], [v.x - 13, v.y - 19 - i * 2]], 1.0, Palet.GEEL, {"toon": 5, "lijn": false, "glad": true}))

static func _trom(t: Penseel, m: Vector2, i: int) -> void:
	t.bk(m.x - 9, m.y - 10, m.x + 9, m.y + 3, Palet.ROOD, {"toon": 2, "rond": 2})
	for x in range(-8, 8, 5): t.st([[m.x + x, m.y - 8], [m.x + x + 2.5, m.y + 2], [m.x + x + 5, m.y - 8]], 1.0, Palet.GEEL, {"toon": 1, "lijn": false, "glad": true, "op": true})
	t.ov(m.x, m.y - 10, 9.6, 3.6, Palet.WITHOUT, {"toon": 0})
	for s: int in [-1, 1]:
		var op := 7.0 if (i == 1) == (s < 0) and i > 0 else 1.0
		var e := m + Vector2(s * 4.0, -11 - op)
		t.st([[e.x, e.y], [e.x + 9, e.y - 5 - op * 0.4]], 1.6, Palet.HOUT, {"toon": 2})
		t.ov(e.x, e.y, 1.8, 1.8, Palet.GEEL, {"toon": 1})

static func _toeter(t: Penseel, m: Vector2, i: int) -> void:
	var op := [2.0, -3.0, -6.0][i] as float
	t.st([[m.x + 4, m.y], [m.x - 5, m.y + op * 0.5]], 2.6, Lijn.KOPER, {"toon": 2})
	t.vh([[m.x - 4, m.y + op * 0.5 - 2], [m.x - 12, m.y + op - 6 - i], [m.x - 12, m.y + op + 6 + i], [m.x - 4, m.y + op * 0.5 + 2]], Lijn.KOPER, {"toon": 1})
	t.ov(m.x - 12, m.y + op, 2.4, 6.0 + i, Lijn.KOPER, {"toon": 4})

static func _muts(t: Penseel, m: Vector2) -> void:
	t.vh([[m.x - 7, m.y], [m.x + 6, m.y - 1], [m.x - 1, m.y - 9], [m.x - 9, m.y - 11]], Palet.LILA, {"toon": 2})
	t.bk(m.x - 8, m.y - 1, m.x + 7, m.y + 2, Palet.WITHOUT, {"toon": 1, "rond": 1})
	t.ov(m.x - 11, m.y - 9, 2.6, 2.6, Palet.WITHOUT, {"toon": 0})

# ------------------------------------------------------------------ klok en kleine dingen

static func _klok(r: int) -> Art.Plaat:
	var t := Penseel.new(r * 2 + 6, r * 2 + 6)
	var m := r + 3.0
	t.ov(m, m, r, r, Palet.GEEL, {"toon": 3})
	t.ov(m, m, r - 1.6, r - 1.6, Palet.GEEL, {"toon": 1, "glad": true})
	t.ov(m, m, r - 4, r - 4, Palet.WITHOUT, {"toon": 0, "glad": true})
	for i in 60:
		var a := Vector2.from_angle(i * TAU / 60.0)
		var v := r - (6.6 if i % 5 == 0 else 0.0)
		if v < r: t.st([[m + a.x * v, m + a.y * v], [m + a.x * (r - 4.6), m + a.y * (r - 4.6)]], 1.6 if i % 15 == 0 else 1.0, Palet.HOUT, {"toon": 5, "lijn": false, "glad": true})
	return _plaat(t, r + 3, r + 3)

static func _bankje() -> Art.Plaat:
	var t := Penseel.new(124, 20)
	for x: int in [8, 58, 108]: t.bk(x, 6, x + 5, 17, Palet.MINT, {"toon": 4})
	t.bk(2, 3, 122, 8, Palet.HOUT, {"toon": 2, "rond": 1})
	t.bk(3, 5, 121, 6, Palet.HOUT, {"toon": 3, "lijn": false, "glad": true})
	return _plaat(t, 62, 17)

static func _klein(uit: Dictionary) -> void:
	var wit := [Color("#FFFFFF"), Color("#FFFFFF"), Color("#F4F1F6"), Color("#D9D3E2"), Color("#C4BCD2")]
	for i in 3:
		var t := Penseel.new(34, 32)
		var r: float = [4.0, 7.0, 10.0][i]
		for q: Array in [[0.0, 0.0, 1.0], [-0.75, 0.25, 0.66], [0.8, 0.15, 0.7], [0.15, -0.6, 0.62]]: t.ov(17 + q[0] * r, 17 + q[1] * r, r * q[2], r * q[2] * 0.92, wit, {"bol": true, "lijn": false})
		uit["stoom/%d" % i] = _snij(t.klaar(false), 17, 17)
		t = Penseel.new(20, 22)
		var rij: Array = [Palet.ROOD, Palet.BLAUW, Palet.LILA][i]
		t.st([[8, 16], [8, 4], [14, 7]] if i < 2 else [[6, 16], [6, 5], [14, 3], [14, 14]], 2.2, rij, {"toon": 3})
		t.ov(6, 16.5, 3.4, 2.7, rij, {"toon": 2, "hoek": -20})
		if i == 2: t.ov(12, 14.5, 3.4, 2.7, rij, {"toon": 2, "hoek": -20})
		uit["noot/%d" % i] = _plaat(t, 10, 11)
	var t := Penseel.new(16, 16)
	t.ov(8, 8, 5, 5, [Palet.LICHT_D, Palet.LICHT_D, Palet.LICHT_D], {"glad": true})
	t.ov(8, 8, 3, 3, [Color.WHITE, Palet.LICHT, Palet.LICHT], {"glad": true, "lijn": false})
	uit["lichtje"] = _plaat(t, 8, 8)
	t = Penseel.new(28, 22)
	t.bk(3, 4, 24, 17, Palet.WITHOUT, {"toon": 0, "rond": 4, "hoek": -8})
	for x: int in [8, 14, 20]: t.st([[x, 6], [x + 1, 16]], 1.0, Palet.BLAUW, {"toon": 1, "lijn": false, "glad": true, "op": true})
	uit["kussen"] = _plaat(t, 14, 17)
	t = Penseel.new(28, 28)
	_pompoen(t, 14, 16, 9)
	uit["pompoen"] = _plaat(t, 14, 16)
