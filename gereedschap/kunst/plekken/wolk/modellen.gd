# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de wolk: de wolk van brieven in al zijn standen, de raket, de knop, de brievenweger, de trap van pakjes, het nest in de envelop en
## alles wat klein is. Wat groot en rond is komt uit voxels, wat plat of van papier is uit het penseel.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Papier := preload("res://plekken/wolk/papier.gd")
const W: Array = Palet.WITHOUT
const O := Vector2i(135, 110)                 ## de oorsprong van de plek: grote lagen worden in pixels van het beeld getekend
const VEL := Vector2i(270, 330)

static func tabel() -> Dictionary:
	return {"wolk": wolk, "zoom": zoom, "wolkje": wolkje, "raket": raket, "rook": rook, "damp": damp, "kring": kring, "knop": knop, "weger": weger, "pakjes": pakjes, "nest": nest,
		"wolkbrief": wolkbrief, "wolkbord": wolkbord, "raketbord": raketbord, "maanzak": maanzak, "kijkgat": kijkgat, "schaduw": schaduw, "regen": regen, "vlucht": vlucht,
		"tulpen": tulpen, "tulp_los": tulp_los, "vlag": vlag, "flapjes": flapjes, "regenboog": regenboog, "straal": straal}

static func _knip(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(r), r.position.x - O.x, r.position.y - O.y)

## Leg er een slagschaduw onder: een ovaal om (x, y) ten opzichte van het voetpunt.
static func _op_schaduw(pl: Art.Plaat, x: float, y: float, rx: float, ry: float) -> Art.Plaat:
	var r := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).merge(Rect2i(floori(x - rx) - 1, floori(y - ry) - 1, ceili(rx * 2) + 2, ceili(ry * 2) + 2))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for j in r.size.y:
		for i in r.size.x:
			var d := Vector2((i + r.position.x + 0.5 - x) / rx, (j + r.position.y + 0.5 - y) / ry).length()
			if d < 1.0: img.set_pixel(i, j, Color(0.16, 0.22, 0.45, 0.24))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func _z(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

# ------------------------------------------------------------------ de wolk

const GAT := Vector3(33, 199, 14)
## [x, y, straal] zoals hij ligt, van achter naar voor. In de lucht (t = 1) is hij half zo hoog: hij is leeg geregend.
const BOLLEN := [[74, 176, 27], [150, 176, 29], [112, 170, 32], [22, 196, 26], [46, 190, 25], [174, 204, 25], [84, 204, 36], [142, 206, 38], [28, 226, 30], [62, 230, 30],
	[178, 236, 20], [112, 236, 42], [160, 246, 32], [22, 256, 24], [58, 260, 30], [96, 264, 32], [136, 266, 33], [172, 266, 20]]

static func bollen(t: float) -> Array:
	return BOLLEN.map(func(q): return [lerpf(q[0], 104.0 + (q[0] - 104.0) * 0.98, t), lerpf(q[1], 112.0 + (q[1] - 170.0) * 0.44, t), lerpf(q[2], q[2] * 0.76, t), 0.88])

## t: 0 = hij ligt op de heuvel, met een gat in zijn flank; 1 = hij hangt erboven. adem: hij veert in (het kind springt erop).
static func wolk(p := {}) -> Art.Plaat:
	var t: float = p.get("t", 0.0)
	var b := bollen(t)
	var veer: float = p.get("veer", 0.0)
	if veer > 0.0: for q in b: q[1] += veer * exp(-pow((q[0] - 118.0) / 46.0, 2.0))
	var img := Papier.schilder(VEL, b, {"zaad": 7, "gat": [GAT.x, lerpf(GAT.y, 120.0, t), GAT.z * (1.0 - t * 1.6)]})
	return _knip(img)

## De voorste rand van de wolk: daar zak je met je poten in.
static func zoom(_p := {}) -> Art.Plaat:
	var b := [[62, 293, 12], [188, 288, 9], [82, 292, 14], [170, 293, 12], [104, 294, 14], [148, 294, 14], [126, 295, 15]]
	var img := Papier.schilder(VEL, b, {"zaad": 31, "maat": 0.9})
	return _knip(img)

## Een los wolkje van papier. soort 0 (groot) tot 2; oog 1: het kijkt, 2: het knijpt zijn ogen dicht.
static func wolkje(p := {}) -> Art.Plaat:
	var s: int = p.get("soort", 0)
	var b: Array = [[[14, 21, 9], [54, 21, 9], [25, 17, 12], [43, 16, 12], [34, 20, 13]], [[11, 15, 7], [33, 15, 7], [21, 12, 10]], [[8, 11, 5], [24, 11, 5], [16, 9, 7]]][s]
	var img := Papier.schilder([Vector2i(68, 36), Vector2i(44, 26), Vector2i(32, 20)][s], b.map(func(q): return [q[0], q[1], q[2], 0.82]), {"zaad": 50 + s * 9, "maat": [0.85, 0.75, 0.7][s]})
	var oog: int = p.get("oog", 0)
	if oog > 0:
		var m := Vector2i(b[-1][0], b[-1][1])
		for y in range(-4, 6): for x in range(-8, 9): if Vector2(x / 9.0, y / 5.5).length() < 1.0: _z(img, m.x + x, m.y + y, Palet.SNEEUW[1])
		var k := Color("#5B5B86")
		for kant in [-1, 1]:
			if oog == 1: for q in [[0, 0], [0, 1], [1, 0], [1, 1]]: _z(img, m.x + kant * 5 + q[0] - 1, m.y - 1 + q[1], k)
			else: for q in [[-1, 1], [0, 0], [1, 1]]: _z(img, m.x + kant * 5 + q[0], m.y - 1 + q[1], k)
			_z(img, m.x + kant * 7, m.y + 2, Palet.ROZE[1])
		for q in ([[-1, 2], [0, 3], [1, 2]] if oog == 1 else [[0, 2], [0, 3], [-1, 2], [-1, 3]]): _z(img, m.x + q[0], m.y + q[1], k)
	return Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)

## Drie brieven die op de wolk liggen te wapperen: hun klep gaat op en neer.
static func flapjes(p := {}) -> Art.Plaat:
	var k: int = [0, 1, 2, 1][int(p.get("beeld", 0)) % 4]
	var img := Image.create_empty(VEL.x, VEL.y, false, Image.FORMAT_RGBA8)
	for q in [[72, 194, 0], [158, 188, 1], [28, 238, 2]]:
		var t := Penseel.new(20, 20)
		var f: int = (k + int(q[2])) % 3
		t.vh([[2, 8], [16, 6], [17, 16], [3, 18]], Papier.WIT, {"toon": 1})
		t.vh([[2, 8], [16, 6], [9.5 + f, [14.0, 9.0, 1.5][f]]], Papier.CREME if q[2] else Papier.WIT, {"toon": [2, 1, 1][f]})
		if q[2] == 1 and f == 0: t.ov(9.5, 13, 1.8, 1.8, Palet.ROOD, {"toon": 2, "glad": true, "lijn": false})
		var i := t.klaar(false)
		img.blend_rect(i, Rect2i(0, 0, 20, 20), Vector2i(q[0] - 10, q[1] - 10))
	return _knip(img)

## Wat de zwevende wolk op de heuvel legt: een ronde, blauwgroene schaduw.
static func schaduw(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(VEL.x, VEL.y, false, Image.FORMAT_RGBA8)
	for y in range(222, 318):
		for x in range(0, 230):
			var d := Vector2((x - 108) / 100.0, (y - 268) / 40.0).length() + (Ruis.vlek(x, y * 2, 12.0, 4) - 0.5) * 0.14
			if d < 1.0: _z(img, x, y, Color(0.22, 0.30, 0.58, 0.26 if d < 0.88 or (x + y) & 1 else 0.13))
	return _knip(img)

## Een grote, zachte regenboog om Soes heen, de ochtend na de regen.
static func regenboog(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(VEL.x, VEL.y, false, Image.FORMAT_RGBA8)
	const KL := [Color("#F39C94"), Color("#F8C08A"), Color("#FBE394"), Color("#B9E2A2"), Color("#9CCBEF"), Color("#BFB0E8")]
	for y in range(50, 170):
		for x in 270:
			var d := (178.0 - Vector2(x + 0.5 - 146.0, y + 0.5 - 232.0).length()) / 3.0
			if d < 0.0 or d >= 6.0: continue
			var f := clampf((168.0 - y) / 60.0, 0.0, 1.0)
			_z(img, x, y, Color(KL[int(d)], 0.62 * f))
	return _knip(img)

## Regen die alleen onder de wolk valt: zes beeldjes achter elkaar.
static func regen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(VEL.x, VEL.y, false, Image.FORMAT_RGBA8)
	const VAL := 48
	for i in 104:
		var x := 14 + Ruis.heel(i, 1, 21) % 184
		var y0 := Ruis.heel(i, 2, 21) % VAL
		var stop := 236 + Ruis.heel(i, 3, 21) % 76
		var licht := i % 3 == 0
		for n in 5:
			var y := 150 + n * VAL + (y0 + k * 8) % VAL
			var lang := 7 if licht else 5
			if y + lang > stop:
				if y < stop + 8 and n > 0:                                 # hij spat uit elkaar
					for q in [[-2, -1], [2, -1], [0, 0], [-1, 0], [1, 0]]: _z(img, x + q[0], stop + q[1], Color(0.93, 0.97, 1.0, 0.75))
				break
			for j in lang: _z(img, x - j / 4, y + j, Color(0.90, 0.95, 1.0, 0.85 if licht else 0.55))
	return _knip(img)

# ------------------------------------------------------------------ het gat, en de put diep beneden

## Wat je door het gat ziet: heel diep het dakje van de put. pot 1: ernaast staat een bloempot.
static func kijkgat(p := {}) -> Art.Plaat:
	var img := Image.create_empty(VEL.x, VEL.y, false, Image.FORMAT_RGBA8)
	var m := Vector2(GAT.x, GAT.y)
	for y in range(int(m.y) - 17, int(m.y) + 18):
		for x in range(int(m.x) - 18, int(m.x) + 19):
			var a := Vector2(x + 0.5 - m.x, (y + 0.5 - m.y) / 0.94)
			var d := a.length() + (Ruis.vlek(a.angle() * 9.0 + 60.0, 1, 4.0, 3) - 0.5) * 2.0
			if d > GAT.z + 1.5: continue
			var k: Color = [Color("#CBE6D6"), Color("#BCDDCB"), Color("#D8ECE2")][int(Ruis.vlek(x, y * 2, 7.0, 6) * 2.99)]
			if d > GAT.z - 0.5: k = Palet.GRAS[4]
			elif d > GAT.z - 2.5: k = Palet.GRAS[2] if a.y > 0 else Palet.AARDE[3]
			_z(img, x, y, k)
	var t := Penseel.new(30, 26)
	t.ov(13, 20, 7, 3.4, Palet.STEEN, {"toon": 2})
	t.bk(6, 16, 20, 20, Palet.STEEN, {"toon": 2, "lijn": false})
	t.ov(13, 16, 7, 3.0, Palet.STEEN, {"toon": 1})
	t.ov(13, 16, 5, 1.9, Palet.BLAUW, {"toon": 5, "glad": true, "lijn": false})
	for x in [7, 18]: t.bk(x, 9, x + 1.4, 17, Palet.HOUT, {"toon": 4, "lijn": false})
	t.vh([[13, 1], [22, 10], [13, 13], [4, 10]], Palet.ROOD, {"toon": 1})
	t.vh([[13, 1], [13, 13], [4, 10]], Palet.ROOD, {"toon": 2, "lijn": false})
	t.stip([[13, 0], [14, 0]], Palet.GEEL[3])
	if int(p.get("pot", 0)) == 1:
		t.vh([[21, 16], [29, 16], [27.4, 23.4], [22.6, 23.4]], Palet.DAKPAN, {"toon": 2})
		t.bk(20.4, 14.4, 29.4, 17, Palet.DAKPAN, {"toon": 1})
		t.stip([[24, 13], [25, 13], [25, 12], [26, 13], [24, 11], [26, 11]], Palet.LOOF[2])
	var i := t.klaar()
	img.blend_rect(i, Rect2i(0, 0, 30, 26), Vector2i(int(m.x) - 14 - (3 if int(p.get("pot", 0)) == 1 else 0), int(m.y) - 13))
	return _knip(img)

# ------------------------------------------------------------------ de raket

const R: Array = Palet.ROOD
const L := Palet.LICHT
const LD := Palet.LICHT_D
const LV := Palet.VUUR

## De romp is glad: elke rij is een halve ring die naar ons toe bolt. h = pixels boven de onderkant, R(h) = zo dik.
const HOOG := 108.0
static func _straal(h: float) -> float:
	if h < 34.0: return lerpf(16.0, 23.0, sin(h / 34.0 * PI / 2.0))
	if h < 58.0: return 23.0
	return 23.0 * pow(maxf(0.0, 1.0 - pow((h - 58.0) / 50.0, 2.1)), 0.72)

static func _romp(img: Image, m: Vector2, dicht: bool, k: int) -> void:
	for i in int(HOOG * 4.0):
		var h := i / 4.0
		var r := _straal(h)
		for x in range(-int(r), int(r) + 1):
			var nx := x / maxf(1.0, r)
			var y := -h + 0.46 * r * sqrt(maxf(0.0, 1.0 - nx * nx))
			var toon := 1 if nx > 0.10 else (2 if nx > -0.55 else 3)
			if nx > 0.38 and nx < 0.66: toon = 0
			elif nx > 0.90: toon = 2
			var c: Color = W[mini(toon, 3)]
			if h < 7.0: c = R[clampi(toon + (1 if h < 2.0 else 0), 1, 4)]
			elif h > 71.0: c = R[clampi(toon, 0, 4)] if h > 73.0 else R[4]
			elif (h > 55.0 and h < 59.0): c = Palet.GEEL[clampi(toon + 1, 1, 5)]
			elif h > 9.0 and h < 10.2: c = W[3]
			# de deur, en het ronde raam erboven
			var dx := absf(x + 1.0)
			if h > 9.0 and h < 50.0:
				var top := 34.0 + 9.0 * sqrt(maxf(0.0, 1.0 - pow(dx / 10.0, 2.0)))
				if dx <= 10.0 and h < top + 2.4: c = Palet.GEEL[3 if x < 0 else 2]
				if dx <= 8.0 and h < top: c = (R[1 if x > -3 else 2] if dx < 6.5 else R[3]) if dicht else (Palet.HOUT[6] if x > 2 or h > top - 3.0 else Palet.HOUT[5])
				if dicht and x in [4, 5] and h > 22.0 and h < 26.0: c = Palet.GEEL[2]
			_z(img, roundi(m.x + x), roundi(m.y + y), c)
			_z(img, roundi(m.x + x), roundi(m.y + y) + 1, c)
	# het raam: van voren gezien, met een lijst van koper
	var o := m + Vector2(-0.5, -53.5)
	for y in range(-11, 12):
		for x in range(-11, 12):
			var d := Vector2(x + 0.5, y + 0.5).length()
			if d > 9.6: continue
			var c: Color = Palet.GEEL[4] if d > 8.8 else Palet.GEEL[2 if x - y > 0 else 3]
			if d < 7.0: c = Palet.BLAUW[3]
			if d < 6.3: c = Palet.BLAUW[2] if not posmod(x + y, 9) in [0, 1] or k == 1 else Palet.BLAUW[1]
			if d < 6.3 and x - y > 6: c = Palet.BLAUW[1]
			if k == 1 and d < 6.3: c = Palet.LICHT if Vector2(x - 1, y + 1).length() < 3.4 else Palet.LICHT_D
			_z(img, roundi(o.x + x), roundi(o.y + y), c)

## De raket van de maanpost, met zijn deur open. beeld 1: het raam licht op; 2 tot 5: een wolkje van papier drijft langs het raam. dicht: de deur zit dicht.
static func raket(p := {}) -> Art.Plaat: return _op_schaduw(_raket(p), -14, 1, 38, 11)

static func _raket(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var dicht: bool = p.get("dicht", false)
	var t := Penseel.new(110, 146)
	var m := Vector2(55, 128)                 # het midden van de onderkant van de romp; de voeten staan op 138
	t.bk(52, 118, 58, 131, R, {"toon": 3})
	t.vh([[45, 124], [65, 124], [62, 136], [48, 136]], Palet.STEEN, {"toon": 4})
	for kant in [-1, 1]:
		var x := func(q: float) -> float: return m.x + kant * q
		t.vh([[x.call(16), 88], [x.call(24), 94], [x.call(31), 106], [x.call(35), 122], [x.call(35), 137], [x.call(29), 137], [x.call(27), 125], [x.call(21), 118], [x.call(13), 117]], R, {"toon": 1 if kant > 0 else 2})
		t.ov(x.call(32), 137.5, 6, 3, W, {"toon": 1 if kant > 0 else 2})
	t.st([[55, 12], [55, 26]], 2.4, Palet.GEEL, {"toon": 3})
	t.ov(55, 11, 2.8, 2.8, Palet.GEEL, {"toon": 2, "bol": true})
	var img := t.klaar(false)
	var los := Image.create_empty(110, 146, false, Image.FORMAT_RGBA8)
	_romp(los, m, dicht, k)
	for y in range(1, 145): for x in range(1, 109):                   # een zachte lijn waar de romp voor de poten langs gaat
		if los.get_pixel(x, y).a > 0.0 and (los.get_pixel(x - 1, y).a == 0.0 or los.get_pixel(x + 1, y).a == 0.0 or los.get_pixel(x, y + 1).a == 0.0) and img.get_pixel(x, y).a > 0.0: los.set_pixel(x, y, R[4])
	img.blend_rect(los, Rect2i(0, 0, 110, 146), Vector2i.ZERO)
	var v := Penseel.new(110, 146)
	v.plak(img, 0, 0)
	if not dicht:
		v.vh([[44, 82], [30, 88], [28, 98], [28, 121], [44, 125]], R, {"toon": 2})      # de open deur, naar links
		v.vh([[42, 85], [32, 90], [30.4, 99], [30.4, 118], [42, 121.6]], W, {"toon": 1, "lijn": false})
		v.ov(36.6, 99, 3.4, 4.2, Palet.GEEL, {"toon": 3})
		v.ov(36.6, 99, 2.0, 2.8, Palet.BLAUW, {"toon": 2, "lijn": false, "glad": true})
		v.vh([[43, 127], [64, 127], [66, 133], [41, 133]], Palet.HOUT, {"toon": 1})      # het trapje
		v.vh([[41, 133], [66, 133], [66, 136], [41, 136]], Palet.HOUT, {"toon": 4, "lijn": false})
		v.vh([[39, 136], [68, 136], [70, 141], [37, 141]], Palet.HOUT, {"toon": 1})
		v.vh([[37, 141], [70, 141], [70, 144], [37, 144]], Palet.HOUT, {"toon": 4, "lijn": false})
	img = v.klaar()
	if k >= 2:
		var wo := wolkje({"soort": 2, "oog": 1 if k != 4 else 2})
		img.blend_rect(wo.img, Rect2i(Vector2i.ZERO, wo.img.get_size()), Vector2i(54, 75) + Vector2i([0, 0, -30, -12, 4, 24][k] + wo.dx, [0, 0, 8, 3, 0, -6][k] + wo.dy))
	return Art.Plaat.new(img, -55, -138)

## Bij het vertrek: rook 0 = hij brult nog op zijn poten (de deur dicht), rook 1 = hij is los, met vuur eronder. De damp (raketdamp) en de brandplek zijn eigen dingen: die blijven op de grond.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var pl := _raket({"dicht": true})
	var img := Image.create_empty(118, 176, false, Image.FORMAT_RGBA8)
	var voet := Vector2i(59, 150)
	var op: int = [2, 26][k]
	img.blend_rect(pl.img, Rect2i(0, 0 if k == 0 else 14, 200, 300), voet + Vector2i(pl.dx, pl.dy - op + (0 if k == 0 else 14)))
	var hoog: int = [14, 40][k]
	for y in hoog:
		var w := lerpf(8.0, 3.0, float(y) / hoog) if k == 1 else 5.0
		for x in range(-int(w), int(w) + 1):
			var a := absf(x) / w
			_z(img, voet.x + x, voet.y - op - 12 + y, L if a < 0.4 else (LD if a < 0.75 else LV))
	return Art.Plaat.new(img, -59, -150)

## De damp op de grond. 0 = een krans om zijn poten, 1 = een dikke wolk als hij loskomt, 2 tot 4 = hij waaiert naar buiten en wordt dun: het midden gaat eerst open, daar ligt de brandplek.
const DAMP := [Color("#FFFFFF"), Color("#F6F3FA"), Color("#E6E1F0"), Color("#D0CADF"), Color("#BBB4D0")]
static func damp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(170, 60)
	var m := Vector2(85, 32)
	var wijd: float = [36.0, 45.0, 55.0, 64.0, 71.0][k]
	var n: int = [9, 9, 9, 8, 6][k]
	var bol: Array = []
	for i in n:
		var a := (i / float(n - 1) - 0.5) * 2.0
		if k > 1: a = signf(a) * pow(absf(a), [0.78, 0.55, 0.40][k - 2]) if a != 0.0 else 0.0
		var g: float = [10.0, 12.0, 11.0, 8.0, 5.0][k] + [4.0, 4.0, 1.5, 0.0, 0.0][k] * (1.0 - absf(a)) + (Ruis.punt(i, k, 6) - 0.5) * [0.0, 0.0, 2.0, 3.0, 2.4][k]
		bol.append([m.x + a * wijd, m.y - (1.0 - absf(a)) * [2.0, 6.0, -2.0, -6.0, -8.0][k] + (i % 2) * 4 - [0, 0, 1, 4, 8][k], g, absf(a)])
	bol.sort_custom(func(q: Array, r: Array) -> bool: return q[3] > r[3] if q[3] != r[3] else q[0] < r[0])
	for q: Array in bol: t.ov(q[0], q[1], q[2], q[2] * 0.8, DAMP, {"toon": 1, "bol": true})
	return Art.Plaat.new(t.klaar(), -85, -24)

## Wat er overblijft: een zwarte kring in het gras.
static func kring(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(76, 44, false, Image.FORMAT_RGBA8)
	for y in 44:
		for x in 76:
			var a := Vector2((x + 0.5 - 38) / 2.0, y + 0.5 - 22)
			var d := a.length() + (Ruis.punt(int(a.angle() * 9.0), 3, 4) - 0.5) * 3.4
			if d > 17.0: continue
			var k := Color("#6E7A63")
			if d < 14.5: k = Color("#5A5566")
			if d < 13.0: k = Color("#4A4458") if Ruis.punt(x / 2, y, 5) < 0.8 else Color("#655E72")
			if d < 7.4: k = Color("#776F70") if d > 6.0 else (Color("#A8A878") if Ruis.punt(x / 2, y, 7) < 0.6 else Color("#8D9170"))
			_z(img, x, y, k)
	return Art.Plaat.new(img, -38, -22)

## Van het gras naar de bleke dagmaan, over de wolk heen: een klein raketje met een staart van licht. 3: tik, hij is er; 4: een rood stipje dat blijft.
const MAAN := Vector2(28, 79)
static func vlucht(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", -1)
	var img := Image.create_empty(VEL.x, VEL.y, false, Image.FORMAT_RGBA8)
	if k < 0: return _knip(img)
	var baan := Curve2D.new()
	baan.add_point(Vector2(226, 150), Vector2.ZERO, Vector2(0, -92))
	baan.add_point(MAAN + Vector2(2, 0), Vector2(96, -52), Vector2.ZERO)
	var lang := baan.get_baked_length()
	var tot: float = [0.24, 0.60, 0.90, 1.0, 1.0][k]
	var van: float = [0.0, 0.10, 0.36, 0.76, 1.0][k]
	if k == 4:
		for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: _z(img, int(MAAN.x) + 2 + q[0], int(MAAN.y) - 1 + q[1], R[2])
		_z(img, int(MAAN.x) + 2, int(MAAN.y) - 2, R[1])
		return _knip(img)
	for i in 420:
		var f := i / 419.0
		var q := baan.sample_baked(lerpf(van, tot, f) * lang)
		var w := lerpf(0.3, 3.0, f * f)
		for y in range(-3, 4):
			for x in range(-3, 4):
				var d := Vector2(x, y).length()
				if d > w or (f < 0.45 and (int(q.x) + x + int(q.y) + y) & 1): continue
				var oud := img.get_pixel(clampi(int(q.x) + x, 0, 269), clampi(int(q.y) + y, 0, 329))
				if oud != Palet.LICHT: _z(img, int(q.x) + x, int(q.y) + y, Palet.LICHT if d < w * 0.55 else (Palet.GEEL[3] if f > 0.4 else Palet.GEEL[2]))
	for i in 12:
		var q := baan.sample_baked(lerpf(van, tot, Ruis.punt(i, k, 3)) * lang) + Vector2(Ruis.punt(i, k, 4) - 0.5, Ruis.punt(i, k, 5) - 0.5) * 16.0
		_z(img, int(q.x), int(q.y), Palet.GEEL[3])
	var top := baan.sample_baked(tot * lang)
	if k == 3:
		for i in 9: for s in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _z(img, int(top.x) + s.x * i, int(top.y) + s.y * i, Palet.LICHT if i < 5 else Palet.GEEL[3])
		return _knip(img)
	var ri := (top - baan.sample_baked(tot * lang - 6.0)).normalized()
	var g: float = [1.0, 0.8, 0.6][k]
	var t := Penseel.new(40, 40)
	var dw := ri.orthogonal()
	var pt := func(a: float, c: float) -> Array: var q := Vector2(20, 20) + (ri * a + dw * c) * g; return [q.x, q.y]
	t.vh([pt.call(-8, -7), pt.call(-1, -3), pt.call(-1, 3), pt.call(-8, 7), pt.call(-5, 0)], R, {"toon": 2})
	t.vh([pt.call(-7, -3), pt.call(6, -4), pt.call(6, 4), pt.call(-7, 3)], W, {"toon": 0})
	t.vh([pt.call(5, -4), pt.call(13, 0), pt.call(5, 4)], R, {"toon": 2})
	t.ov(pt.call(1, 0)[0], pt.call(1, 0)[1], 1.8, 1.8, Palet.BLAUW, {"toon": 3})
	var i2 := t.klaar()
	img.blend_rect(i2, Rect2i(0, 0, 40, 40), Vector2i(int(top.x) - 20, int(top.y) - 20))
	return _knip(img)

## Het vlaggetje op de punt van de raket.
static func vlag(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(18, 14, false, Image.FORMAT_RGBA8)
	for x in 14:
		var g := roundi(sin((x * 0.55) - k * PI / 2.0) * minf(1.6, x * 0.25))
		var half := 4 - x / 4
		for y in range(-half, half + 1): _z(img, x + 1, 7 + g + y, R[3] if y == half else (Palet.GEEL[2] if x in [4, 5] else R[1 if y < 0 else 2]))
	return Art.Plaat.new(img, 0, -7)

## Het bordje aan de raket: het hangt aan een haak naast de deur. beeld 1, 2: het schommelt.
static func raketbord(p := {}) -> Art.Plaat:
	var s: float = [0.0, 1.5, -1.5][int(p.get("beeld", 0))]
	var t := Penseel.new(36, 40)
	t.st([[8, 5], [18, 5]], 2.0, Palet.STEEN, {"toon": 4})
	t.st([[18, 5], [9 + s, 15]], 1.2, Palet.HOUT, {"toon": 4})
	t.st([[18, 5], [28 + s, 15]], 1.2, Palet.HOUT, {"toon": 4})
	t.vh([[5 + s, 14], [31 + s, 14], [31 + s * 2, 34], [5 + s * 2, 34]], Palet.HOUT, {"toon": 1})
	t.vh([[7 + s, 16], [29 + s, 16], [29 + s * 1.8, 32], [7 + s * 1.8, 32]], W, {"toon": 0, "glad": true})
	for q in [[10, 19, 26], [10, 23, 24], [10, 27, 19]]: t.bk(q[0] + s * 1.5, q[1], q[2] + s * 1.5, q[1] + 1.6, Palet.BLAUW, {"toon": 4, "glad": true, "lijn": false})
	t.ov(25 + s * 1.6, 28.4, 2.6, 2.6, Palet.GEEL, {"toon": 2, "lijn": false})
	return Art.Plaat.new(t.klaar(), -18, -5)

## De grijze zak met de maan erop.
static func maanzak(p := {}) -> Art.Plaat:
	var bol: float = [0.0, 0.7, 1.2][int(p.get("beeld", 0))]
	var t := Penseel.new(30, 38)
	t.ov(15, 25 - bol, 10.4 + bol, 11.0 + bol, Palet.STEEN, {"toon": 2, "bol": true})
	t.vh([[9, 14 - bol], [21, 14 - bol], [23, 7 - bol], [18, 9 - bol], [14, 6 - bol], [7, 8 - bol]], Palet.STEEN, {"toon": 1})
	t.bk(9, 12.4 - bol, 21, 15 - bol, Palet.ROOD, {"toon": 2})
	for y in range(-8, 9):
		for x in range(-8, 9):
			var d := Vector2(x, y).length()
			if d > 6.8 or Vector2(x - 3.2, y + 1.8).length() < 5.2: continue
			t.stip([[14 + x, 25 + y]], Palet.GEEL[4] if d > 5.9 else Palet.GEEL[2 if x < -2 else 1])
	return Art.Plaat.new(t.klaar(), -15, -36)

# ------------------------------------------------------------------ knop en weger

## Een paaltje met een grote rode knop. in: hij is ingedrukt. beeld 1: hij licht op.
static func knop(p := {}) -> Array:
	var v: Array = []
	var om := 2 if p.get("in", false) else 0
	Vorm.cil(v, 0, 0, 0, 4.4, 1, Palet.STEEN[3])
	Vorm.cil(v, 0, 1, 0, 2.9, 7, W[0])
	for w in v: if w["y"] > 0 and posmod(w["x"] - w["z"] + w["y"] * 2, 8) < 4: w["k"] = Palet.GEEL[3]
	Vorm.cil(v, 0, 8, 0, 5.0, 2, Palet.STEEN[1])
	Vorm.cil(v, 0, 8, 0, 5.0, 1, Palet.STEEN[3])
	var rood: Color = Color("#F0604F") if int(p.get("beeld", 0)) == 0 else Color("#FF8A6E")
	if om == 0: Vorm.cil(v, 0, 10, 0, 4.0, 2, rood)
	Vorm.cil(v, 0, 12 - om, 0, 3.9, 1, rood, 3.9)
	Vorm.cil(v, 0, 13 - om, 0, 2.7, 1, rood.lightened(0.12))
	return v

## De brievenweger: een grote schaal in het gras, en een wijzer op een ronde plaat. w: hoe ver de wijzer uitslaat (0 tot 1).
static func weger(p := {}) -> Art.Plaat:
	var w: float = [0.0, 0.55, 0.95, 0.12, 0.06][int(p.get("beeld", 0))]
	var zak := roundi(w * 3.0)
	var t := Penseel.new(60, 62)
	t.vh([[10, 47], [50, 47], [54, 54], [6, 54]], Palet.HOUT, {"toon": 2})
	t.bk(6, 53, 54, 56, Palet.HOUT, {"toon": 4})
	t.bk(26, 30, 34, 47, Palet.GEEL, {"toon": 3})
	t.ov(30, 21, 15, 15, Palet.GEEL, {"toon": 3})
	t.ov(30, 21, 12.4, 12.4, W, {"toon": 0, "glad": true})
	for i in 9:
		var a := lerpf(-2.3, 2.3, i / 8.0)
		t.st([[30 + sin(a) * 9.4, 21 - cos(a) * 9.4], [30 + sin(a) * 11.4, 21 - cos(a) * 11.4]], 1.2, Palet.BLAUW, {"toon": 4, "lijn": false, "glad": true})
	var a := lerpf(-2.3, 2.3, w)
	t.st([[30, 21], [30 + sin(a) * 9.0, 21 - cos(a) * 9.0]], 1.9, R, {"toon": 2, "glad": true, "lijn": false})
	t.ov(30, 21, 2.2, 2.2, Palet.GEEL, {"toon": 4, "lijn": false})
	t.bk(27, 40 + zak, 33, 49, Palet.STEEN, {"toon": 3})
	t.ov(30, 44 + zak, 25, 7.0, Palet.STEEN, {"toon": 3})
	t.ov(30, 42 + zak, 25, 6.6, Palet.STEEN, {"toon": 1})
	t.ov(30, 42.4 + zak, 21, 4.8, Palet.STEEN, {"toon": 0, "glad": true, "lijn": false})
	return _op_schaduw(Art.Plaat.new(t.klaar(), -30, -50), -5, 3, 29, 6)

# ------------------------------------------------------------------ links: pakjes, brief, bord

static func _pak(v: Array, x: int, y: int, z: int, b: int, h: int, d: int, rij: Array, lint: Color) -> void:
	Vorm.bx(v, x, y, z, b, h, d, rij[1])
	var mx := x + b / 2
	var mz := z + d / 2
	Vorm.verf(v, mx, mx + 1, y, y + h, z, z + d, lint)
	Vorm.verf(v, x, x + b, y, y + h, mz, mz + 1, lint)

## Een trap van pakjes de wolk op. beeld 1, 2: ze veren om de beurt in; 3: het breekbare pakje trekt een pijnlijk gezicht.
static func pakjes(p := {}) -> Art.Plaat: return _op_schaduw(_pakjes(p), -6, 6, 34, 14)

static func _pakjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var touw: Color = Palet.HOUT[5]
	var d1 := 1 if k == 1 else 0
	var d2 := 1 if k == 2 else 0
	_pak(v, -5, 0, 5, 11, 7 - d1, 10, [0, Palet.HOUT[1]], R[2])
	_pak(v, -5, 0, -6, 12, 9, 11, [0, Palet.BLAUW[2]], W[0])
	_pak(v, -4, 9, -5, 10, 5 - d2, 10, [0, Palet.HOUT[0]], touw)
	_pak(v, -5, 0, -17, 12, 7, 11, [0, Palet.ROZE[2]], Palet.GEEL[2])
	_pak(v, -5, 7, -17, 12, 8, 11, [0, Palet.HOUT[2]], Palet.HOUT[4])
	_pak(v, -4, 15, -16, 10, 6, 10, [0, Palet.MINT[2]], W[0])
	var pl := Art.bak(v)
	var m := Vector2i(-pl.dx, -pl.dy)
	# strik op het onderste pakje, een glas op het middelste (breekbaar)
	var t := Teken.vel([".rr...rr.", "rRRr.rRRr", "rRRrrrRRr", ".rrrRrrr.", "...r.r...", "..r...r.."], {}, 0, 0)
	pl.img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), m + Vector2i(-14, -6 + d1 * 2))
	var g := m + Vector2i(18, -14 + d2)
	for q in [[0, 0], [1, 0], [2, 0], [3, 0], [4, 0], [0, 1], [4, 1], [0, 2], [4, 2], [1, 3], [2, 3], [3, 3], [2, 4], [2, 5], [1, 6], [2, 6], [3, 6]]: _z(pl.img, g.x + q[0], g.y + q[1] - q[0] / 2, R[3])
	if k == 3:
		for q in [[-9, -14], [-8, -13], [-7, -14], [-2, -10], [-1, -9], [0, -10]]: _z(pl.img, m.x + q[0] + 3, m.y + q[1] - 6, Color("#5B4A55"))
		for q in [[-5, -8], [-4, -9], [-3, -8], [-6, -7]]: _z(pl.img, m.x + q[0] + 3, m.y + q[1] - 5, Color("#5B4A55"))
	return pl

## Een brief aan een stokje, midden uit de wolk. beeld 0, 1: hij wiegt.
static func wolkbrief(p := {}) -> Art.Plaat:
	var s: float = [0.0, 1.0][int(p.get("beeld", 0))]
	var t := Penseel.new(40, 50)
	t.st([[20, 48], [20 + s * 0.5, 22]], 2.6, Palet.HOUT, {"toon": 3})
	t.vh([[6 + s, 7], [33 + s, 4], [35 + s, 23], [8 + s, 26]], W, {"toon": 0})
	t.vh([[6 + s, 7], [33 + s, 4], [21 + s, 17]], Palet.GRAS, {"toon": 1})
	t.ov(21 + s, 15.5, 3.4, 3.4, Palet.GRAS, {"toon": 4})
	t.stip([[20 + int(s), 14], [21 + int(s), 15], [22 + int(s), 14], [21 + int(s), 16]], Palet.GRAS[0])
	t.st([[13 + s, 22.4], [24 + s, 21.2]], 1.2, Palet.GRAS, {"toon": 4, "glad": true, "lijn": false})
	var img := t.klaar()
	for q in [[14, 47], [26, 47], [20, 49]]:                                       # hij steekt in het papier
		for y in range(-4, 5): for x in range(-8, 9): if Vector2(x / 7.5, y / 3.6).length() < 1.0: _z(img, q[0] + x, q[1] + y, Papier.WIT[0 if y < 0 else 1])
	return Art.Plaat.new(img, -20, -47)

## Het bordje op het paaltje, met een slaapmutsje van papier op de hoek. beeld 1: het knikt.
static func wolkbord(p := {}) -> Art.Plaat:
	var s: float = [0.0, 1.0][int(p.get("beeld", 0))]
	var t := Penseel.new(44, 54)
	t.bk(19, 24, 23.6, 50, Palet.HOUT, {"toon": 3})
	t.vh([[4, 8 + s], [38, 6 + s], [39, 29 + s], [5, 31 + s]], Palet.HOUT, {"toon": 1})
	t.vh([[7, 11 + s], [35, 9.4 + s], [36, 26 + s], [8, 28 + s]], W, {"toon": 0, "glad": true})
	for q in [[11, 15, 31], [11, 19, 27], [11, 23, 21]]: t.st([[q[0], q[1] + s], [q[2], q[1] - 1.2 + s]], 1.7, Palet.BLAUW, {"toon": 4, "glad": true, "lijn": false})
	t.ov(30, 21.4 + s, 3.2, 2.4, Papier.WIT, {"toon": 3})
	for q in [[15, 49], [27, 50], [21, 51]]: t.st([[q[0], q[1] + 1], [q[0] - 1, q[1] - 4]], 1.4, Palet.GRAS, {"toon": 4, "lijn": false, "glad": true})
	return _op_schaduw(Art.Plaat.new(t.klaar(), -21, -49), -6, 1, 13, 3.4)

# ------------------------------------------------------------------ het nest

## Een vogelnest in een grote envelop die op zijn rug ligt. 0, 1: het vogeltje kijkt rond; 2 het zingt; 3 het wipt; 4 het duikt weg; 5 het heeft een postzegel.
static func nest(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(56, 48)
	t.vh([[6, 22], [28, 6], [50, 22]], Papier.CREME, {"toon": 3})                          # de open klep erachter
	t.vh([[10, 22], [28, 9], [46, 22]], Palet.BLAUW, {"toon": 1, "lijn": false})
	t.ov(28, 25, 15, 6.4, Palet.HOUT, {"toon": 4})
	var b := Penseel.new(56, 48)
	var by: float = [21, 21, 20, 14, 27, 20][k]
	if k != 4:
		b.ov(28, by, 8, 7.6, Palet.GEEL, {"toon": 2, "bol": true})
		b.ov(28, by + 3.4, 4.6, 3.4, W, {"toon": 0, "lijn": false})
		var kijk := -1 if k == 1 else (1 if k != 5 else 0)
		for kant in [-1, 1]: b.bk(27.2 + kant * 3.6 + kijk, by - 2.6, 28.8 + kant * 3.6 + kijk, by - 0.2, [Color("#4A3F47")], {"toon": 0, "glad": true, "lijn": false})
		if k == 2: b.vh([[26 + kijk, by - 1], [30 + kijk, by - 1], [28 + kijk, by + 5]], Palet.HERFST, {"toon": 2})
		else: b.vh([[26 + kijk, by], [30 + kijk, by], [28 + kijk, by + 3]], Palet.HERFST, {"toon": 2, "lijn": false})
		for q in [[27, by - 9], [28, by - 10], [29, by - 9]]: b.stip([[q[0], int(q[1])]], Palet.GEEL[3])
		if k in [2, 3]: for kant in [-1, 1]: b.vh([[28 + kant * 7, by - 1], [28 + kant * 13, by - (6 if k == 3 else 2)], [28 + kant * 8, by + 4]], Palet.GEEL, {"toon": 3})
		if k == 5: b.bk(24, by + 1, 32, by + 10, Palet.ROZE, {"toon": 1})
		var bi := b.klaar()
		t.plak(bi, 0, 0)
	else:
		for kant in [-1, 1]: t.bk(27.2 + kant * 3.6, 21, 28.8 + kant * 3.6, 23, [Color("#4A3F47")], {"toon": 0, "glad": true, "lijn": false})
	for i in 26:                                                                        # takjes en een reepje papier
		var a := i / 25.0 * PI
		var q := Vector2(28 + cos(a) * 14.6, 26 + sin(a) * 5.0)
		t.st([[q.x - 3.0, q.y - 1.2 + (i % 3)], [q.x + 3.0, q.y + 1.6 - (i % 3)]], 1.3, Papier.WIT if i % 7 == 3 else Palet.HOUT, {"toon": 1 if i % 7 == 3 else 2 + i % 3, "lijn": false, "glad": true})
	t.vh([[5, 22], [28, 36], [51, 22], [51, 43], [5, 43]], Papier.CREME, {"toon": 1})
	t.st([[6, 42], [23, 32]], 1.2, Papier.CREME, {"toon": 4, "lijn": false, "glad": true})
	t.st([[50, 42], [33, 32]], 1.2, Papier.CREME, {"toon": 4, "lijn": false, "glad": true})
	t.bk(40, 34, 47, 41, Palet.MINT, {"toon": 2})
	return Art.Plaat.new(t.klaar(), -28, -40)

# ------------------------------------------------------------------ tulpen

const TULP := [[10, 15, 0, 9], [18, 10, 1, 13], [27, 14, 2, 10], [35, 8, 0, 15], [43, 14, 1, 10], [14, 22, 2, 7], [30, 23, 1, 7], [40, 22, 2, 7]]
## Een bed tulpen in bloei, midden op de heuvel. 0, 1: ze wiegen; 2: de hoogste buigt diep; 3: hij is geknakt.
static func tulpen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(62, 46)
	for i in TULP.size():
		var q: Array = TULP[i]
		if i == 3 and k == 3: continue
		var s := (1.2 if (k + i) % 2 else 0.0)
		var top := Vector2(q[0] + 3 + s, q[1])
		if i == 3 and k == 2: top += Vector2(9, 8)
		var voet := Vector2(q[0] + 3, q[1] + q[3] + 10)
		t.st([[voet.x, voet.y], [top.x, top.y]], 1.6, Palet.LOOF, {"toon": 3, "lijn": false, "glad": true})
		t.vh([[voet.x, voet.y], [voet.x - 5, voet.y - 8], [voet.x + 0.5, voet.y - 3]], Palet.LOOF, {"toon": 2, "lijn": false})
		t.vh([[voet.x, voet.y], [voet.x + 5, voet.y - 7], [voet.x + 0.5, voet.y - 3]], Palet.LOOF, {"toon": 3, "lijn": false})
		var rij: Array = [Palet.ROOD, Palet.GEEL, Palet.ROZE][q[2]]
		t.vh([[top.x - 4, top.y - 5], [top.x - 1.6, top.y - 2.6], [top.x, top.y - 6], [top.x + 1.8, top.y - 2.6], [top.x + 4, top.y - 5], [top.x + 3.8, top.y + 1.6], [top.x, top.y + 3.6], [top.x - 3.8, top.y + 1.6]], rij, {"toon": 2 if q[2] else 1})
	return Art.Plaat.new(t.klaar(), -30, -36)

## Een gele tulp, geknakt, vol water. 1: er rolt een druppel uit.
static func tulp_los(p := {}) -> Art.Plaat:
	var img := Image.create_empty(34, 24, false, Image.FORMAT_RGBA8)
	for y in range(12, 24): for x in 34: if Vector2((x - 16) / 15.0, (y - 18) / 4.4).length() < 1.0: img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.20))
	var kl := {"e": Palet.GEEL[5], "y": Palet.GEEL[2], "z": Palet.GEEL[1], "Y": Palet.GEEL[3], "w": Palet.WATER[1], "W": Palet.WATER[3], "o": Color.WHITE, "g": Palet.LOOF[3], "G": Palet.LOOF[5], "h": Palet.LOOF[1]}
	var r: Array = ["....e....e....e.............", "...eze..eze..eze............", "...ezzeezzzeezye............", "..eezwwowwwwwwyee...........", "..ezzyWWWWWWWyyYe...........", "..ezyyyyyyyyyyyYe...........", "..ezyyyyzyyyyyYYe.....GG....", "...ezyyyzyyyyYYe....GGhgG...", "...eeyyyzyyyYYeegggGhhgG....", ".....eeyyyyYeeGgggggggG.....", ".......eeeee...GGGGgggggg...", "...................GGGGgggg.", "......................GGGGG."]
	var t := Teken.vel(r, kl, 0, 0)
	img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), Vector2i(3, 6))
	if p.get("beeld", 0) == 1: for q in [[4, 9, "o"], [3, 10, "w"], [4, 10, "w"], [3, 11, "W"], [4, 11, "W"], [3, 15, "w"], [3, 16, "W"]]: img.set_pixel(q[0], q[1], kl[q[2]])
	return Art.Plaat.new(img, -17, -18)

## Tulpen die nog dicht zijn, voor vooraan in beeld.
static func straal(p := {}) -> Art.Plaat:
	var n: int = p.get("n", 5)
	var zaad: int = p.get("zaad", 1)
	var t := Penseel.new(80, 56)
	for i in n * 3:
		var x := 6 + Ruis.heel(i, 1, zaad) % 68
		t.st([[x, 56], [x + (Ruis.punt(i, 2, zaad) - 0.5) * 12, 30 + Ruis.heel(i, 3, zaad) % 16]], 1.8, Palet.GRAS, {"toon": 3 + i % 3, "lijn": false, "glad": true})
	for i in n:
		var x := 9.0 + i * 62.0 / maxi(1, n - 1)
		var y := 14.0 + Ruis.heel(i, 5, zaad) % 14
		t.st([[x, 56], [x, y]], 2.0, Palet.LOOF, {"toon": 3})
		t.vh([[x, 54], [x - 8, y + 14], [x - 1, y + 24]], Palet.LOOF, {"toon": 2})
		t.vh([[x, 56], [x + 7, y + 18], [x + 1, y + 28]], Palet.LOOF, {"toon": 3})
		t.ov(x, y, 4.0, 6.4, [Palet.ROOD, Palet.ROZE, Palet.GEEL][(i + zaad) % 3], {"toon": 2 if (i + zaad) % 3 else 1, "bol": true})
		t.vh([[x - 3, y + 6], [x - 3.4, y], [x, y + 5]], Palet.LOOF, {"toon": 1, "lijn": false})
	return Art.Plaat.new(t.klaar(), -40, -50)
