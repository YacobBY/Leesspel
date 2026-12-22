# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Beeld dat alleen het verhaal nodig heeft (atlas gemeen):
##   molentje#0..3              het windmolentje aan de tas, 42 x 42; vier beeldjes zijn een kwart slag, dus 0 1 2 3 0 1 ... loopt rond
##   kop/komma#0..3             Komma voor de hintknop, 50 x 44: 0 gewoon, 1 ogen dicht, 2 luistert (pootje achter het oor), 3 weet iets (oren hoog)
##   vraagteken                 voor boven zijn kop
##   bewijs/<spoor>_<dader>     de drie sporen in het boekje, 40 x 32: afdruk, ding en getuige, voor knol, dommel en bol
##   einde/vlieger              de grote vlieger van het slot, 86 x 106; het knoopje voor de staart zit op het voetpunt
##   strik/0..5                 een lintje in zes kleuren voor de staart van de vlieger en de bladzijde Lintjes (21 x 18)
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Tas := preload("res://tas/tas.gd")

const INKT := Color("#5B4A55")
const MUIS := [Color("#D6CDDA"), Color("#C6BCCB"), Color("#B4A9BB"), Color("#9A8DA3"), Color("#7E7189")]
const KLEUREN := [Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.MINT, Palet.LILA, Palet.HERFST]

static func alle() -> Dictionary:
	var uit := {}
	for k in 4: uit["molentje#%d" % k] = Art.Plaat.new(molentje(k), -21, -41)
	for k in 4: uit["kop/komma#%d" % k] = Art.Plaat.new(komma(k), -25, -43)
	uit["vraagteken"] = Art.Plaat.new(vraagteken(), -8, -20)
	var ik = load("res://tas/verhaal.gd")
	for s in ["afdruk", "ding", "getuige"]:
		for d in ["knol", "dommel", "bol"]:
			var t := Penseel.new(40, 32)
			ik.call(s, t, d)
			uit["bewijs/%s_%s" % [s, d]] = Art.Plaat.new(t.klaar(), -20, -16)
	uit["einde/vlieger"] = Art.Plaat.new(vlieger(), -43, -103)
	for i in KLEUREN.size(): uit["strik/%d" % i] = Art.Plaat.new(Tas.strikje(KLEUREN[i]), -10, -8)
	return uit

static func molentje(k: int) -> Image:
	var t := Penseel.new(42, 42)
	t.st([[21, 18], [21, 41]], 3.0, Palet.HOUT, {"toon": 2})
	for i in 4:
		var h := TAU * (i / 4.0 + k / 16.0)
		var p := func(r: float, a: float) -> Array: return [21 + cos(h + a) * r, 17.5 + sin(h + a) * r]
		# een blad: de binnenkant licht, en de punt die naar het midden gevouwen is
		t.vh([p.call(0.0, 0.0), p.call(10.4, -0.46), p.call(18.4, 0.0)], Palet.GEEL, {"toon": 1})
		t.vh([p.call(0.0, 0.0), p.call(18.4, 0.0), p.call(14.0, 0.52), p.call(9.0, 0.74)], Palet.ROZE, {"toon": 3})
	t.ov(21, 17.5, 2.9, 2.9, Palet.BLAUW, {"toon": 2})
	return t.klaar()

static func komma(k: int) -> Image:
	var t := Penseel.new(50, 44)
	var op := 3.0 if k == 3 else 0.0
	# sjaaltje
	t.vh([[11, 35], [39, 35], [35, 39.4], [28, 41], [25, 43], [22, 41], [15, 39.4]], Palet.GEEL, {"toon": 3})
	# oren
	for x in [10.4, 39.6]:
		t.ov(x, 13.6 - op, 9.4, 9.6, MUIS, {"toon": 2})
		t.ov(x + (0.8 if x < 25 else -0.8), 14.2 - op, 6.2, 6.6, Palet.ROZE, {"toon": 2, "lijn": false, "glad": true})
	# potlood achter zijn oor
	t.st([[36, 17 - op], [45.6, 22 - op]], 3.0, Palet.GEEL, {"toon": 2})
	t.st([[45.4, 21.8 - op], [47, 22.7 - op]], 3.0, [Palet.ROOD[2]], {"lijn": false})
	# kop
	t.ov(25, 26, 15.4, 13.6, MUIS, {"bol": true, "toon": 1})
	for q in [[21, 10.4, 23.4, 14.6], [25, 9, 25, 14.6], [29, 10.4, 26.6, 14.6]]: t.st([[q[0], q[1] + 0.6], [q[2], q[3]]], 2.0, [MUIS[2]], {"lijn": false})
	t.ov(25, 33, 6.4, 5.0, Palet.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	for x in [18.0, 32.0]:
		if k == 1:
			t.st([[x - 3, 26], [x, 27.4], [x + 3, 26]], 1.2, [INKT], {"lijn": false})
			continue
		t.ov(x, 25.4, 3.2, 4.2, [INKT], {"lijn": false})
		t.bk(x, 22, x + 2, 24, [Palet.WITHOUT[0]], {"lijn": false})
		t.stip([[int(x) - 2, 27]], Color("#A08E98"))
	t.ov(12.8, 31, 2.4, 1.5, [Palet.ROZE[1]], {"lijn": false})
	t.ov(37.2, 31, 2.4, 1.5, [Palet.ROZE[1]], {"lijn": false})
	t.ov(25, 30.2, 2.2, 1.6, [Palet.ROZE[3]], {"lijn": false})
	if k == 3: t.ov(25, 35, 2.2, 1.8, [Palet.ROZE[5]], {"lijn": false})
	else: t.stip([[25, 32], [25, 33], [24, 34], [23, 34], [22, 33], [26, 34], [27, 34], [28, 33]], INKT)
	if k == 2:
		# een pootje achter zijn oor
		t.st([[4.6, 37], [3.4, 27]], 5.0, MUIS, {"toon": 2})
		t.ov(4.2, 22.4, 3.4, 4.6, Palet.ROZE, {"toon": 2})
	return t.klaar()

static func vraagteken() -> Image:
	var t := Penseel.new(16, 22)
	t.slinger([[4, 7], [5, 3.6], [8.4, 2.8], [11.6, 5.4], [10.6, 8.8], [8, 11.4], [8, 13.6]], 3.6, Palet.GEEL, {"toon": 3, "lijn": false})
	t.ov(8, 18.4, 2.2, 2.2, Palet.GEEL, {"toon": 3})
	return t.klaar()

# ------------------------------------------------------------------ de sporen

static func _modder(t: Penseel) -> void:
	t.vh([[3, 17], [6, 8], [14, 3.6], [24, 2.6], [33, 6], [37.4, 14], [35, 24], [27, 29], [15, 29.4], [6, 25.6]], Palet.AARDE, {"toon": 2})
	t.ov(20, 16, 13, 9, [Palet.AARDE[1]], {"lijn": false})
	t.stip([[9, 12], [31, 22], [28, 8], [12, 24]], Palet.AARDE[0])

static func afdruk(t: Penseel, d: String) -> void:
	_modder(t)
	var k: Array = Palet.AARDE.slice(3)
	match d:
		"knol":
			# een konijn: twee smalle voetjes naast elkaar, en de twee voorpootjes erachter
			for x in [15.4, 24.6]: t.ov(x, 11.6, 2.3, 5.6, k, {"toon": 1, "hoek": 8 if x < 20 else -8})
			for q in [[18.4, 21.4], [21.2, 25.4]]: t.ov(q[0], q[1], 1.8, 1.8, k, {"toon": 1})
		"dommel":
			for q in [[12, 10], [24, 8], [16, 22], [28, 20.6]]:
				t.ov(q[0], q[1] + 1, 2.9, 2.5, k, {"toon": 1})
				for i in 3: t.ov(q[0] - 2.6 + i * 2.6, q[1] - 2.6 + absf(i - 1) * 0.9, 1.1, 1.3, k, {"toon": 1, "lijn": false, "glad": true})
		"bol":
			# een kangoeroe: twee heel grote voeten met een lange middelste teen, en de streep van zijn staart ertussen
			for x in [12.0, 28.0]:
				var n := -1.0 if x < 20 else 1.0
				t.ov(x, 19.6, 3.9, 6.6, k, {"toon": 1})
				t.ov(x + n * 0.2, 10.6, 1.7, 4.6, k, {"toon": 1, "lijn": false, "glad": true})
				t.ov(x + n * 3.4, 13.4, 1.1, 2.6, k, {"toon": 1, "lijn": false, "glad": true})
				t.ov(x - n * 2.8, 13.6, 0.9, 2.0, k, {"toon": 1, "lijn": false, "glad": true})
			t.slinger([[20.4, 8], [19.6, 14], [20.6, 20], [20, 26]], 2.8, k, {"toon": 0, "lijn": false, "glad": true})

static func ding(t: Penseel, d: String) -> void:
	# het ligt op een doekje van Flap
	t.vh([[4, 6], [35, 3.4], [37, 26], [6, 29.4]], Palet.BLAUW, {"toon": 0})
	t.vh([[6.4, 8.2], [33, 5.8], [34.6, 24], [8.2, 27]], [Palet.WITHOUT[0]], {"lijn": false})
	match d:
		"knol":
			t.slinger([[11, 24], [18, 17], [26, 10]], 2.0, Palet.LOOF, {"toon": 3})
			for q in [[14, 17, -70], [19, 12, -70], [20, 20, 10], [25, 15.4, 10], [27.6, 8.6, -30]]: t.ov(q[0], q[1], 4.2, 2.3, Palet.LOOF, {"toon": 2, "hoek": q[2]})
		"dommel":
			t.slinger([[9, 21], [16, 20.4], [24, 16], [30.6, 8.4]], 1.8, Palet.STEEN, {"toon": 4, "lijn": false, "glad": true})
			t.slinger([[10, 23], [17, 22.4], [25, 18], [31, 11]], 1.0, [Palet.STEEN[1]], {"lijn": false})
		"bol":
			t.vh([[9, 20], [12, 14], [19, 12.6], [26, 8], [31.4, 9.4], [29, 14.6], [23, 18], [18, 23], [11.4, 24.4]], Palet.ZAND, {"toon": 1})
			t.slinger([[12, 20], [18, 16.4], [27, 11.4]], 1.4, [Palet.WITHOUT[0]], {"lijn": false})
			t.stip([[30, 18], [32, 15], [26, 21], [14, 11], [22, 9], [23, 23]], Palet.ZAND[2])

static func getuige(t: Penseel, d: String) -> void:
	# de heuvel in de nacht, en hoe iemand naar boven ging (niet wie)
	t.bk(2, 2, 38, 30, [Palet.LUCHT.nacht[1]], {"rond": 5})
	t.bk(2, 14, 38, 30, [Palet.LUCHT.nacht[3]], {"rond": 5, "lijn": false, "op": true})
	t.ov(9.4, 8.6, 3.8, 3.8, [Palet.GEEL[0]], {"lijn": false})
	t.ov(7.8, 7.6, 3.2, 3.2, [Palet.LUCHT.nacht[1]], {"lijn": false})
	t.stip([[17, 5], [24, 8], [33, 5], [14, 11]], Palet.GEEL[0])
	t.ov(28, 34, 25, 18, [Palet.LUCHT.nacht[0]], {"op": true})
	t.bk(28.4, 10.6, 32.4, 17, [Palet.LUCHT.nacht[5]], {"rond": 2, "lijn": false})
	var w := Palet.WITHOUT[0]
	match d:
		"knol":
			for b in [[6, 27, 5], [13, 22.6, 4.6], [20, 19, 4.4]]:
				for i in 5: t.stip([[roundi(b[0] + i * 1.7), roundi(b[1] - sin(PI * i / 4.0) * b[2])]], w)
		"dommel":
			for i in 11: t.stip([[6 + i * 2, roundi(27.5 - i * 0.98 + sin(i * 1.1) * 0.9)]], w)
		"bol":
			for q in [[8, 24, 2.4], [15, 19.6, 3.0], [23, 13.6, 3.6]]:
				t.ov(q[0], q[1], q[2], q[2] * 0.8, [Palet.WITHOUT[2]], {"lijn": false})
				t.ov(q[0] + 0.8, q[1] - 0.6, q[2] * 0.6, q[2] * 0.5, [w], {"lijn": false})

# ------------------------------------------------------------------ het slot

static func vlieger() -> Image:
	var t := Penseel.new(86, 106)
	var top := [43, 2]
	var li := [3, 38]
	var re := [83, 38]
	var on := [43, 103]
	var m := [43, 38]
	t.vh([top, re, m], Palet.ROZE, {"toon": 1})
	t.vh([top, li, m], Palet.GEEL, {"toon": 1})
	t.vh([li, on, m], Palet.BLAUW, {"toon": 2})
	t.vh([re, on, m], Palet.MINT, {"toon": 1})
	# een lichte baan en stiksel langs de rand
	t.vh([[43, 10], [70, 34], [64, 34], [43, 16]], [Palet.ROZE[0]], {"lijn": false})
	t.vh([[43, 84], [70, 44], [64, 44], [43, 74]], [Palet.MINT[0]], {"lijn": false})
	t.st([[43, 3], [43, 102]], 2.6, Palet.HOUT, {"toon": 2})
	t.st([[4, 38], [82, 38]], 2.6, Palet.HOUT, {"toon": 2})
	t.ov(43, 38, 4.2, 4.2, Palet.ROOD, {"toon": 2})
	# een blij gezicht
	for x in [31.0, 55.0]:
		t.ov(x, 47, 3.0, 4.0, [INKT], {"lijn": false})
		t.bk(x, 44, x + 2, 46, [Palet.WITHOUT[0]], {"lijn": false})
	t.slinger([[36, 56], [40, 60], [46, 60], [50, 56]], 1.8, [INKT], {"lijn": false})
	return t.klaar()
