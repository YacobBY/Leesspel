# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De twaalf dingen die een wolk kan worden, elk met een kunstje van drie beeldjes (k = 0, 1, 2), op 128 x 88; de slapende poes op 64 x 44; en de lege wolken.
const Deeg := preload("res://wolken/deeg.gd")
const WOORDEN := ["vis", "sok", "pan", "jas", "hoed", "slak", "kaas", "muis", "beer", "gans", "fiets", "zwaan"]

static func ding(woord: String, k: int) -> Deeg:
	var d := Deeg.new(128, 88)
	match woord:
		"vis": vis(d, k)
		"sok": sok(d, k)
		"pan": pan(d, k)
		"jas": jas(d, k)
		"hoed": hoed(d, k)
		"slak": slak(d, k)
		"kaas": kaas(d, k)
		"muis": muis(d, k)
		"beer": beer(d, k)
		"gans": gans(d, k)
		"fiets": fiets(d, k)
		"zwaan": zwaan(d, k)
	return d

## Zwemt, en blaast een bel; de bel is een ster.
static func vis(d: Deeg, k: int) -> void:
	var s: float = [0.0, 5.0, -4.0][k]
	d.rol([[34, 46, 8], [20, 32 + s, 6], [10, 24 + s, 4]])
	d.rol([[34, 46, 8], [20, 60 + s, 6], [10, 68 + s, 4]])
	d.rol([[52, 24, 6], [66, 16, 5]])
	d.rol([[34, 46, 9], [54, 46, 22], [74, 46, 23], [86, 47, 15]])
	d.deel()
	d.rol([[62, 54, 6], [50, 60 + s * 0.6, 5]])
	d.oog(82, 40, 4.0)
	if k == 0: d.inkt([[100, 50, 1], [94, 53, 1], [89, 52, 1]])
	else: d.inkt([[97, 51, 3]])
	if k == 0: return
	var m := Vector3(110, 42, 7) if k == 1 else Vector3(113, 20, 13)
	d.goud(m.x, m.y, m.z * 0.8)
	for i in 5 + k * 3: d.licht([[m.x + cos(i * 0.32 - 1.9) * m.z, m.y + sin(i * 0.32 - 1.9) * m.z, 0.7]])
	for i in 4 + k: d.licht([[m.x + cos(i * 0.32 + 1.6) * m.z, m.y + sin(i * 0.32 + 1.6) * m.z, 0.7]])

## Een teen kijkt door het gat en wiebelt.
static func sok(d: Deeg, k: int) -> void:
	d.rol([[52, 22, 14], [52, 46, 14], [54, 60, 17], [90, 64, 15]])
	d.deel()
	d.rol([[41, 14, 8], [64, 14, 8]])
	for y in [32, 41]: d.inkt([[40, y, 0.9], [52, y + 2, 0.9], [64, y, 0.9]])
	d.inkt([[43, 66, 0.9], [52, 60, 0.9], [57, 48, 0.9]])
	d.inkt([[97, 61, 8]])
	d.licht([[98 + k * 2, [62, 58, 63][k], [4.5, 6, 6][k]]])
	d.inkt([[[101, 104, 106][k], [60, 54, 62][k], 1.2]])

## Het deksel wipt, en er komt een wolkje uit.
static func pan(d: Deeg, k: int) -> void:
	var o: float = [0.0, -7.0, -13.0][k]
	var s: float = [0.0, -3.0, -6.0][k]
	d.rol([[88, 50, 5], [106, 46, 5], [120, 42, 6]])
	d.veld([[34, 46], [78, 46], [74, 68], [38, 68]], 10)
	if k > 0:
		d.deel()
		d.rol([[70, 38, 4 + k], [78, 32 - k * 4, 4 + k]])
		d.rol([[60, 38, 5], [66, 34, 4 + k]])
	d.deel()
	d.rol([[27, 36 + o - s, 6], [85, 36 + o + s, 6]])
	d.rol([[56, 30 + o, 8]])
	d.rol([[56, 20 + o, 5]])
	d.oog(46, 56, 2.6, k == 2)
	d.oog(66, 56, 2.6, k == 2)
	d.inkt([[52, 63, 0.9], [56, 65, 0.9], [60, 63, 0.9]])

## Wuift met een lege mouw.
static func jas(d: Deeg, k: int) -> void:
	d.rol([[46, 26, 9], [34, 44, 8], [28, 62, 8]])
	d.rol([[82, 26, 9]] + [[[94, 44, 8], [100, 62, 8]], [[100, 34, 8], [114, 42, 8]], [[98, 20, 8], [106, 9, 8]]][k])
	d.rol([[52, 26, 11], [52, 50, 13], [48, 74, 12]])
	d.rol([[76, 26, 11], [76, 50, 13], [80, 74, 12]])
	d.deel()
	d.rol([[54, 14, 5], [58, 26, 5]])
	d.rol([[74, 14, 5], [70, 26, 5]])
	d.inkt([[64, 26, 1], [64, 84, 1]])
	for y in [38, 52, 66]: d.inkt([[70, y, 2]])
	d.inkt([[42, 62, 0.9], [54, 62, 0.9]])

## Licht zichzelf op en groet.
static func hoed(d: Deeg, k: int) -> void:
	var a: float = [0.0, 0.10, 0.22][k]
	var o := Vector2(0, [0, -6, -10][k])
	var p := func(x: float, y: float, r: float) -> Array:
		var q := (Vector2(x, y) - Vector2(64, 70)).rotated(a) + Vector2(64, 70) + o
		return [q.x, q.y, r]
	d.rol([p.call(28, 70, 5), p.call(46, 74, 7), p.call(82, 74, 7), p.call(100, 70, 5)])
	d.deel()
	d.veld([p.call(46, 20, 0), p.call(82, 20, 0), p.call(78, 64, 0), p.call(50, 64, 0)], 6)
	for y in [54, 57, 60]: d.inkt([p.call(46, y, 1.7), p.call(82, y, 1.7)])
	d.licht([p.call(72, 57, 3), p.call(77, 57, 3)])

## Kruipt een stukje, en is dan moe.
static func slak(d: Deeg, k: int) -> void:
	var v: float = [0.0, 8.0, 6.0][k]
	var y: float = [0.0, 0.0, 10.0][k]
	d.rol([[22 + v * 0.4, 76, 4], [40, 74, 8], [84, 74, 9], [98 + v, 64 + y * 0.5, 9], [102 + v, 52 + y, 10]])
	d.rol([[100 + v, 44 + y, 3], [96 + v, 30 + y * 1.6, 2.5], [96 + v, 28 + y * 1.6, 5]])
	d.rol([[106 + v, 44 + y, 3], [112 + v, 32 + y * 1.6, 2.5], [112 + v, 30 + y * 1.6, 5]])
	d.deel()
	d.rol([[54, 44, 27]])
	var r := []
	for i in 34:
		var t := i * 0.44
		r.append([56 + cos(t) * (1.5 + t * 1.45), 45 + sin(t) * (1.5 + t * 1.45), 1.0])
	d.inkt(r)
	for x in [96, 112]: d.oog(x + v + 1, 28 + y * 1.6, 2.4, k == 2)
	d.inkt([[100 + v, 56 + y, 0.9], [104 + v, 58 + y, 0.9], [109 + v, 55 + y, 0.9]])

## Een dikke ronde kaas; het plakje dat eruit is ligt ernaast. Door een gat schijnt een ster.
static func kaas(d: Deeg, k: int) -> void:
	var punt := [[52, 40], [106, 34], [84, 96]]
	d._delen[-1]["toon"] = 1
	d.rol([[48, 48, 36]])
	d.hap(punt)
	d.deel()
	d.rol([[48, 37, 36]])
	d.hap(punt)
	var o: float = [0.0, 3.0, 6.0][k]
	d.deel(1)
	d.veld([[78 + o, 60], [114 + o, 55], [104 + o, 81]], 3)
	d.deel()
	d.veld([[78 + o, 50], [114 + o, 45], [103 + o, 73]], 3)
	d.inkt([[102 + o, 54, 3.4], [104 + o, 54, 3.4]])
	for g: Array in [[25, 22, 3.4], [47, 11, 3], [68, 22, 5], [48, 60, 4.4]]: d.inkt([[g[0], g[1], g[2]], [g[0] + 2, g[1], g[2]]])
	d.inkt([[32, 43, 7], [33, 43, 7]])
	if k > 0: d.goud(32.5, 43, [0, 5, 7.4][k])

## Kijkt om en zwaait.
static func muis(d: Deeg, k: int) -> void:
	d.rol([[34, 70, 4], [18, 72, 3], [10, 60, 2.5], [14, 46, 2.5], [22, 42, 2.5]])
	d.rol([[62, 18, 14]])
	d.rol([[100, 18, 14]])
	d.deel(2)
	d.rol([[61, 18, 7]])
	d.rol([[101, 18, 7]])
	d.deel()
	d.rol([[42, 68, 15], [66, 66, 17], [78, 56, 12]])
	d.rol([[70, 78, 6], [86, 81, 5]])
	d.deel()
	d.rol([[81, 40, 21]])
	d.rol([[88, 46, 12], [98, 49, 6]])
	d.deel()
	d.rol([[80, 66, 5]] + [[[92, 70, 5]], [[100, 66, 5], [108, 58, 5]], [[100, 62, 5], [112, 48, 5]]][k])
	d.oog(76 if k == 0 else 74, 38, 3.4, k == 2)
	d.oog(92 if k == 0 else 90, 38, 3.4, k == 2)
	d.inkt([[101, 46, 3]])
	d.inkt([[86, 52, 0.9], [91, 55, 0.9], [96, 53, 0.9]])

## Gaapt.
static func beer(d: Deeg, k: int) -> void:
	d.rol([[42, 16, 10]])
	d.rol([[86, 16, 10]])
	d.rol([[50, 70, 16], [78, 70, 16]])
	d.rol([[36, 60, 7], [26, 72 - k * 4, 8]])
	d.rol([[92, 60, 7], [102, 72 - k * 4, 8]])
	d.deel()
	d.rol([[58, 34, 25], [70, 34, 25]])
	d.deel()
	d.rol([[60, 44, 10], [68, 44, 10]])
	d.inkt([[42, 15, 4]])
	d.inkt([[86, 15, 4]])
	d.oog(50, 30, 3.2, k > 0)
	d.oog(78, 30, 3.2, k > 0)
	d.inkt([[60, 38, 2.6], [68, 38, 2.6]])
	if k == 0: d.inkt([[58, 47, 0.9], [64, 49, 0.9], [70, 47, 0.9]])
	else: d.inkt([[64, 48, 4 if k == 1 else 6], [64, 50 if k == 1 else 53, 4 if k == 1 else 7]])

## Zoekt haar bril; die staat op haar kop.
static func gans(d: Deeg, k: int) -> void:
	var c: Vector2 = [Vector2(88, 24), Vector2(80, 24), Vector2(94, 34)][k]
	var r: float = [1.0, -1.0, 1.0][k]
	d.rol([[14, 50, 4], [28, 56, 9], [44, 64, 17], [68, 64, 18]])
	d.rol([[76, 58, 11], [82, 42, 8], [c.x - 2, c.y, 8]])
	d.rol([[c.x, c.y, 12]])
	d.deel(1)
	d.rol([[c.x + r * 13, c.y + 2, 6], [c.x + r * 25, c.y + 6, 3]])
	d.deel()
	d.rol([[34, 58, 8], [54, 62, 10], [62, 66, 6]])
	d.oog(c.x + r * 4, c.y - 2, 2.8)
	d.inkt([[c.x + r * 14, c.y + 5, 0.8], [c.x + r * 24, c.y + 7, 0.8]])
	for s: float in [-1.0, 1.0]:
		var m := Vector2(c.x + s * 8.0, c.y - 15.0)
		for i in 9: d.geel([[m.x + cos(i * TAU / 8.0) * 5.0, m.y + sin(i * TAU / 8.0) * 5.0, 1.1], [m.x + cos((i + 1) * TAU / 8.0) * 5.0, m.y + sin((i + 1) * TAU / 8.0) * 5.0, 1.1]])
	d.geel([[c.x - 3, c.y - 15, 1], [c.x + 3, c.y - 15, 1]])
	for i in 4: d.licht([[74 + i * 5, 46 + absf(i - 1.5) * -1.5, 1.6]])

## De wielen draaien, hij blijft hangen.
static func fiets(d: Deeg, k: int) -> void:
	for x in [32, 98]:
		d.wiel(x, 60, 19, 3.4)
		for i in 3:
			var a := k * TAU / 18.0 + i * TAU / 6.0
			d.inkt([[x + cos(a) * 15, 60 + sin(a) * 15, 0.7], [x - cos(a) * 15, 60 - sin(a) * 15, 0.7]])
	d.deel()
	d.rol([[32, 60, 4], [48, 36, 3.4], [82, 34, 3.4], [98, 60, 4]])
	d.rol([[32, 60, 4], [62, 62, 4], [82, 34, 3.4]])
	d.rol([[62, 62, 4], [46, 28, 3.4]])
	d.rol([[84, 40, 3.4], [80, 20, 3.4], [94, 16, 3.6]])
	d.deel()
	d.rol([[38, 25, 4], [54, 25, 5]])
	d.rol([[62, 62, 6]])
	var p := Vector2.from_angle(k * TAU / 6.0 + 0.5) * 11.0
	d.rol([[62, 62, 2.5], [62 + p.x, 62 + p.y, 3]])

## Buigt diep.
static func zwaan(d: Deeg, k: int) -> void:
	d.rol([[12, 42, 3], [24, 54, 9], [42, 66, 17], [70, 66, 18]])
	var hals: Array = [[[82, 58, 10], [96, 46, 7], [92, 28, 6], [96, 16, 8]], [[82, 58, 10], [98, 46, 7], [102, 32, 6], [110, 30, 8]], [[82, 58, 10], [98, 46, 7], [110, 50, 6], [112, 64, 8]]][k]
	d.rol(hals)
	var c := Vector2(hals[3][0], hals[3][1])
	var r: Vector2 = [Vector2(1, 0.25), Vector2(0.75, 0.8), Vector2(0.1, 1)][k]
	d.deel(2)
	d.rol([[c.x + r.x * 8, c.y + r.y * 8, 4.5], [c.x + r.x * 18, c.y + r.y * 18, 2.5]])
	d.deel()
	d.rol([[18, 34 + k * 3, 5], [34, 48, 10], [58, 60, 11]])
	d.rol([[30, 28 + k * 4, 5], [44, 44, 9], [60, 58, 9]])
	d.oog(c.x + 1, c.y - 1, 2.4, k == 2)

## Soes als wolkje, opgerold, met haar muts op.
static func poes(k: int) -> Deeg:
	var d := Deeg.new(72, 48)
	d.rol([[30, 30, 12], [46, 29, 13 + k]])
	d.rol([[56, 32, 6], [54, 41, 4], [34, 43, 4], [22, 42, 3.5]])
	d.deel()
	d.rol([[7, 14, 1.5], [10, 25, 4.5]])
	d.rol([[33, 14, 1.5], [30, 25, 4.5]])
	d.rol([[17, 32, 10], [23, 32, 10]])
	d.deel(1)
	d.rol([[15, 21, 3.5], [20, 17, 5], [25, 21, 3.5]])
	d.deel()
	d.rol([[20, 9, 3.6]])
	d.oog(15, 33, 2.2, true)
	d.oog(26, 33, 2.2, true)
	d.inkt([[20, 36, 1.2]])
	return d

## Lege wolken: drie om uit te kiezen, een grote om op te schrijven, en drie plukjes.
static func leeg(nr: int) -> Deeg:
	var d := Deeg.new(108, 58)
	d.rol([[16, 42, 9], [92, 42, 9]])
	d.rol([[30, 40, 13], [78, 40, 13]])
	d.rol([[[36, 26, 14]], [[52, 22, 16]], [[68, 24, 15]]][nr])
	d.rol([[[62, 20, 16]], [[30, 30, 12]], [[40, 26, 14]]][nr])
	d.rol([[[82, 32, 11]], [[76, 28, 13]], [[24, 34, 10]]][nr])
	return d

static func groot() -> Deeg:
	var d := Deeg.new(226, 108)
	d.rol([[22, 76, 15], [202, 78, 14]])
	d.rol([[38, 60, 24], [180, 60, 26]])
	d.rol([[60, 40, 24], [150, 34, 26]])
	d.rol([[100, 30, 24], [120, 32, 24]])
	d.rol([[60, 82, 18], [170, 82, 18]])
	return d

static func pluk(nr: int) -> Deeg:
	var d := Deeg.new(30, 24)
	d.rol([[[11, 14, 6], [20, 13, 7]], [[10, 12, 7], [20, 15, 5]], [[14, 12, 8], [16, 12, 8]]][nr])
	return d
