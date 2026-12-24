# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein beeld van aflevering 5 in de atlas `gemeen`; tas/tas.gd, voorwerpen/vondst.gd en onderdelen/gemeen.gd roepen dit aan.
##   steen_bericht  steen_bericht_thee     het stuk van de slaapsteen met de blauwe windkrul: schoon, en nog bruin van de thee (dan is het woord niet te lezen)
##   emmer_boem  emmer_hik  emmer_koor     de emmer met wie erin zit        brief_s   de natte brief: een S en een vlek        draad   de wol van de muts: geel, wit en roze
##   peper                                 een potje rode peper van Knol, met een wolkje erboven      brieven3 brieven2   de bundel brieven zonder adres (een = brief)      tulp
##   staart/drup                           de druppel van glas aan de vliegerstaart, 21 x 18, op hetzelfde punt als strik/0..5
## Elke vondst: een functie met haar naam (het tasplaatje van 32 x 32), en <naam>_v of plaat(<naam>) voor hoe ze in de wereld ligt.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Vorm := preload("res://kern/vorm.gd")
const Art := preload("res://kern/art.gd")
const KOOR: Dictionary = preload("res://kern/kikker_kleur.gd").KOOR
const VONDSTEN := ["steen_bericht", "steen_bericht_thee", "emmer_boem", "emmer_hik", "emmer_koor", "brief_s", "draad", "peper", "tulp", "brieven3", "brieven2"]

const LICHT := [Color("#FBF8F4"), Color("#EFEAE7"), Color("#DCD6D8"), Color("#C2BBC4"), Color("#A39CAC"), Color("#857E94")]
const THEE := [Color("#EBD6AE"), Color("#D9BD8E"), Color("#C2A073"), Color("#A5825D"), Color("#87684E"), Color("#6B5243")]
const PAPIER := [Color("#FFFDF6"), Color("#F4F3EA"), Color("#E3E6E2"), Color("#C9D0D4"), Color("#A7B1BE")]
const WOL := [Palet.GEEL[2], Palet.WITHOUT[0], Palet.ROZE[2]]
const GLAS := [Color("#F2FBFF"), Color("#CBE8FA"), Color("#93C6F0"), Color("#5E9BDC"), Color("#3F74BC")]

static func alle() -> Dictionary: return {"staart/drup": Art.Plaat.new(drup(), -10, -8)}

## Wat in de wereld een kant en klare plaat is (de rest is een model: *_v).
static func plaat(naam: String) -> Art.Plaat:
	if naam == "steen_bericht": return _steenplaat()
	return _emmerplaat({"emmer_boem": ["boem"], "emmer_hik": ["hik"], "emmer_koor": ["hik", "boem"]}[naam]) if naam.begins_with("emmer_") else null

# ------------------------------------------------------------------ het stuk van de slaapsteen

static func steen_bericht(t: Penseel) -> void: _brok(t, LICHT, Palet.BLAUW[3], Palet.BLAUW[1], Color("#5C5570"))
static func steen_bericht_thee(t: Penseel) -> void:
	_brok(t, THEE, Color("#6F7F8C"), THEE[1], Color("#574438"), false)
	t.vh([[2, 22], [9, 24.6], [17, 23.4], [25, 25.4], [31, 23], [31, 31], [2, 31]], [THEE[4]], {"op": true, "lijn": false})        # tot hier stond hij in de thee
	for q in [[27, 27, 2.0, 2.6], [8.4, 28.0, 1.5, 2.0]]: t.ov(q[0], q[1], q[2], q[3], [Color("#B08A52"), Color("#97713F"), Color("#7D5A36")], {"toon": 1})

## Groter en hoekiger dan de andere woordstenen: een afgebroken hoek. Links is de breuk: daar komt de krul van het blad van Komma (erbij5/wagon.gd tekening_vlak) binnen, en rechts rolt hij zich op.
## woord = false: er staat iets, maar onder de thee lees je het niet.
static func _brok(t: Penseel, r: Array, krul: Color, glans: Color, kras: Color, woord := true) -> void:
	var om := func(p: Array) -> Array: return p.map(func(q: Array) -> Array: return [32.6 - q[0], q[1]])
	t.vh(om.call([[1.6, 10], [6.4, 4.6], [16, 2.8], [28.4, 3.4], [30.6, 9], [28.8, 13.4], [31, 18.6], [29.2, 24], [30, 28], [20, 30.6], [8, 29.8], [1.4, 24.6]]), r, {"toon": 4})
	t.vh(om.call([[1.6, 9], [6.4, 3.6], [16, 1.6], [28.4, 2.2], [30.6, 7.6], [28.8, 12], [31, 16.8], [29.2, 21.6], [29.8, 25], [20, 27.4], [8, 26.8], [1.6, 21.6]]), r, {"toon": 2})
	t.vh(om.call([[3.8, 9.8], [7.6, 5.4], [16, 3.6], [26.6, 4.2], [28.2, 8], [26.8, 12.2], [28.6, 17], [27, 21.4], [27.4, 23.4], [19.6, 25], [8.8, 24.6], [3.8, 20.6]]), [r[1]], {"lijn": false})
	for q in [[[27.4, 6], [25.6, 8.4], [26.4, 9.6]], [[27.6, 18.6], [25.6, 19.6]]]: t.st(om.call(q), 1.0, [r[3]], {"lijn": false, "op": true})
	t.stip([[23, 23], [22, 23], [11, 23], [27, 18], [9, 24]], r[2])
	# de windkrul: over de breuk naar binnen, een zwaai omhoog, en dan een slag om
	t.slinger([[1.4, 11.6], [6, 13.0], [12, 12.8], [18, 11.8], [23.4, 11.8], [26.6, 9.6], [26.0, 6.4], [22.4, 5.2], [19.4, 6.8], [20.2, 9.2], [22.8, 9.0]], 1.9, [krul], {"lijn": false, "op": true})
	t.slinger([[5.4, 7.2], [9.6, 8.4], [14.4, 7.8]], 1.0, [glans], {"lijn": false, "op": true})
	if not woord:
		for q in [[6, 17, 4], [12, 16, 3], [17, 18, 5], [24, 17, 3], [8, 20, 5], [16, 21, 3], [22, 20, 4]]: for i in q[2]: t.stip([[q[0] + i, q[1]]], r[3])
		return
	var K: Dictionary = load("res://tas/tas.gd").KRAS
	var x := 5
	for c in "bericht":
		t.zet(x, 16, K[c], {"x": kras})
		for j in 5:
			for i in (K[c][j] as String).length():
				if K[c][j][i] == "x" and (j == 4 or K[c][j + 1][i] != "x"): t.stip([[x + i, 17 + j]], r[0])
		x += (K[c][0] as String).length() + 1

## De steen zoals hij in de wereld en groot in een ballon ligt, met het woord er leesbaar in: elke letter staat recht, en het woord loopt mee met de voorkant.
static func _steenplaat() -> Art.Plaat:
	var pl := Art.bak(steen_v())
	var K: Dictionary = load("res://tas/tas.gd").KRAS
	var o := Vector2i(-pl.dx, -pl.dy) + Vector2i(-20, -11)
	var x := 0
	for c in "bericht":
		var breed: int = (K[c][0] as String).length()
		var zak := roundi((x + breed / 2.0) * 0.5)
		for j in 5: for i in breed: if K[c][j][i] == "x": pl.img.set_pixel(o.x + x + i, o.y + zak + j, Color("#5C5570"))
		x += breed + 1
	return pl

static func steen_v(thee := false) -> Array:
	var v: Array = []
	var r: Array = THEE if thee else LICHT
	var omtrek := PackedVector2Array([Vector2(-8.5, -3), Vector2(-5, -6.6), Vector2(3, -6.4), Vector2(8.4, -5), Vector2(7.2, -1), Vector2(8.6, 2.6), Vector2(6.6, 6.4), Vector2(-2, 7.2), Vector2(-8, 4.6)])
	for i in omtrek.size(): omtrek[i].x = -omtrek[i].x                      # de breuk is links, net als op het tasplaatje
	for y in 4:
		for x in range(-9, 10):
			for z in range(-8, 9):
				if not Geometry2D.is_point_in_polygon(Vector2(x, z) * (1.06 if y in [0, 3] else 1.0), omtrek): continue
				v.append({"x": x, "y": y, "z": z, "k": r[1] if y == 3 else r[2 if y == 2 else 3]})
	var krul: Color = Color("#6F7F8C") if thee else Palet.BLAUW[3]
	for q in [[-4, -3], [-3, -3], [-3, -4], [-4, -5], [-5, -5], [-3, -5], [-6, -4], [-6, -5], [-6, -3], [-6, -2], [-5, -1], [-6, -1], [-4, -1], [-3, -1], [-2, -1], [-1, -1], [0, -1], [0, -2], [1, -2], [2, -2], [2, -3], [3, -3], [4, -3], [5, -3], [5, -4], [6, -4], [7, -4], [8, -4]]: Vorm.verf(v, -q[0], -q[0], 3, 3, q[1], q[1], krul)
	return v

# ------------------------------------------------------------------ de emmer met een kikker

static func emmer_boem(t: Penseel) -> void: _emmer(t, [["boem", 16.0, 9.6, 1.0]])
static func emmer_hik(t: Penseel) -> void: _emmer(t, [["hik", 16.0, 10.4, 0.88]])
static func emmer_koor(t: Penseel) -> void: _emmer(t, [["boem", 10.6, 9.8, 0.80], ["hik", 22.6, 12.0, 0.70]])

static func _emmer(t: Penseel, wie: Array) -> void:
	var b: Array = Palet.BLAUW
	t.ov(16, 16.6, 12.4, 4.0, b, {"toon": 1})
	t.ov(16, 17.0, 10.4, 2.8, [b[4]], {"lijn": false})
	for q in wie: _kop(t, KOOR[q[0]], q[1], q[2], q[3])
	# de voorkant van de emmer gaat over hun kin heen
	var rand: Array = []
	for i in 13:
		var a := PI - PI * i / 12.0
		rand.append([16 + cos(a) * 12.4, 16.6 + sin(a) * 4.0])
	t.vh(rand + [[25.4, 28.4], [22, 30.6], [10, 30.6], [6.6, 28.4]], b, {"toon": 2})
	t.slinger([[5.4, 22.2], [10, 24.6], [16, 25.4], [22, 24.6], [26.6, 22.2]], 1.8, [b[1]], {"op": true, "lijn": false})
	t.slinger([[3.8, 17], [8, 19.8], [16, 21.0], [24, 19.8], [28.2, 17]], 1.4, [b[1]], {"op": true, "lijn": false})
	t.ring(16, 19.0, 13.4, 14.0, 1.3, Palet.STEEN, {"toon": 3, "van": 12.0, "tot": 52.0})                       # het hengsel hangt omlaag
	for q in wie:                                                                                      # twee handen over de rand
		for s: float in [-1.0, 1.0]:
			var x: float = q[1] + s * 5.6 * q[3]
			var y: float = 16.8 + 4.0 * sqrt(maxf(0.0, 1.0 - pow((x - 16.0) / 12.4, 2.0)))
			t.ov(x, y, 1.9, 1.5, _rij(KOOR[q[0]]), {"toon": 1})
	t.ov(3.4, 23.6, 1.2, 1.7, Palet.WATER, {"toon": 2})

static func _rij(k: Dictionary) -> Array: return [(k.b as Color).lerp(Color.WHITE, 0.22), k.b, k.d, (k.d as Color).darkened(0.18)]

static func _kop(t: Penseel, k: Dictionary, x: float, y: float, m: float) -> void:
	var r := _rij(k)
	for s: float in [-1.0, 1.0]: t.ov(x + s * 4.4 * m, y - 4.6 * m, 3.7 * m, 3.7 * m, r, {"toon": 1})
	t.ov(x, y + 1.6 * m, 8.6 * m, 6.4 * m, r, {"toon": 1, "lijn": false})
	t.ov(x, y + 5.8 * m, 7.2 * m, 4.0 * m, [k.l], {"lijn": false, "op": true})
	for s: float in [-1.0, 1.0]:
		var o := [int(floorf(x + s * 4.4 * m - 1.0)), int(floorf(y - 5.4 * m))]
		t.zet(o[0] - 1, o[1] - 1, [".ww.", "wXow", "wXXw", ".ww."], {"w": Color("#FFFDF6"), "X": Color("#4F3D37"), "o": Color.WHITE})
		t.stip([[int(x + s * 6.6 * m), int(y + 1.4 * m)]], Color("#F2A0A6"))
	t.slinger([[x - 5.0 * m, y + 2.2 * m], [x - 2.4 * m, y + 3.7 * m], [x, y + 4.0 * m], [x + 2.4 * m, y + 3.7 * m], [x + 5.0 * m, y + 2.2 * m]], 1.1, [k.m], {"op": true, "lijn": false})

## De emmer uit voorwerpen/vondst.gd met de koppen uit figuren5.gd erin; hun handen liggen op de rand.
static func _emmerplaat(wie: Array) -> Art.Plaat:
	var emmer := Art.bak(Art.model("emmer_leeg"))
	var img := Image.create_empty(64, 72, false, Image.FORMAT_RGBA8)
	var o := Vector2i(32, 58)
	img.blend_rect(emmer.img, Rect2i(Vector2i.ZERO, emmer.img.get_size()), o + Vector2i(emmer.dx, emmer.dy))
	var Fig = load("res://kern/figuren5.gd")
	for i in wie.size():
		var ik = Fig.new()
		ik.naam = "zanger"
		ik.kleur = wie[i]
		ik.groot = 0.80 * float(KOOR[wie[i]].maat) if wie.size() == 1 else 0.62 * float(KOOR[wie[i]].maat)
		var kop: Art.Plaat = ik.plaat("kop#0", 3)
		var x: int = -1 if wie.size() == 1 else [6, -5][i]
		img.blend_rect(kop.img, Rect2i(Vector2i.ZERO, kop.img.get_size()), o + Vector2i(kop.dx + x, kop.dy - 17 + (0 if wie.size() == 1 else [-1, 1][i])))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)

# ------------------------------------------------------------------ de natte brief voor S

static func brief_s(t: Penseel) -> void:
	t.vh([[2.4, 8], [9, 6.6], [16, 7.8], [23.4, 6.2], [29.6, 7.6], [28.8, 14], [30, 20.6], [28.6, 27.2], [21, 26.4], [14, 27.8], [7, 26.4], [2.0, 27.4], [3.2, 20], [1.8, 14]], PAPIER, {"toon": 1})
	for q in [[[4, 9], [10, 13], [9, 18]], [[27.6, 9], [22, 11.6]], [[13, 26.6], [15.4, 22]], [[28.6, 21], [24, 20]]]: t.st(q, 1.0, [PAPIER[3]], {"op": true, "lijn": false})           # kreukels
	t.vh([[2.0, 22], [8, 23.4], [15, 22.4], [22, 24], [30, 22.6], [30, 29], [1, 29]], [PAPIER[2]], {"op": true, "lijn": false})                    # de natte rand
	# de grote S
	t.zet(6, 10, [".xxxx.", "xx..xx", "xx....", "xxxx..", ".xxxx.", "...xxx", "....xx", "xx..xx", ".xxxx."], {"x": Palet.BLAUW[5]})
	# de rest van het adres is een vlek
	t.ov(18.6, 14.6, 5.0, 3.0, [Palet.BLAUW[1]], {"op": true, "lijn": false, "hoek": -8})
	t.ov(21.8, 16.0, 4.0, 2.2, [Palet.BLAUW[1]], {"op": true, "lijn": false})
	t.ov(17.6, 14.4, 3.0, 1.7, [Palet.BLAUW[2]], {"op": true, "lijn": false})
	t.st([[21, 15.6], [24, 16]], 1.6, [Palet.BLAUW[2]], {"op": true, "lijn": false})
	t.st([[17.6, 17], [17.4, 20.4]], 1.2, [Palet.BLAUW[1]], {"op": true, "lijn": false})
	t.ov(24.6, 22.8, 3.6, 3.4, Palet.ROOD, {"toon": 2, "bol": true})
	t.ov(26.8, 29.2, 1.4, 2.0, Palet.WATER, {"toon": 2})
	t.ov(7.0, 29.4, 1.2, 1.7, Palet.WATER, {"toon": 2})

static func brief_s_v() -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-5, 6):
			if absi(x) == 7 and absi(z) == 5: continue
			var hol := 1 if (x < -4 and z < -2) or (x > 4 and z > 2) else 0                      # kromgetrokken
			for y in hol + 1: v.append({"x": x, "y": y, "z": z, "k": PAPIER[2] if z > 3 or x < -5 else PAPIER[0]})
	for q in [[-5, -2, -3], [-5, -5, -2], [-5, -2, -1], [-2, -2, 0], [-5, -2, 1]]: Vorm.verf(v, q[0], q[1], 0, 1, q[2], q[2], Palet.BLAUW[5])          # de S
	Vorm.verf(v, 0, 4, 0, 1, -1, 0, Palet.BLAUW[1])
	Vorm.verf(v, 1, 3, 0, 1, -2, -1, Palet.BLAUW[2])
	Vorm.bx(v, 3, 1, 2, 3, 1, 2, Palet.ROOD[2])
	return v

# ------------------------------------------------------------------ de draad van de theemuts

## Een kluwen: om en om gewonden in geel, wit en roze, met een lang los eind.
static func draad(t: Penseel) -> void:
	t.slinger([[21, 27], [27, 25.4], [29.6, 28], [25, 30.6], [15, 29.4], [6, 30.6], [2.4, 28]], 1.8, Palet.GEEL, {"toon": 2})
	t.ov(15.6, 15, 12.6, 12.2, Palet.GEEL, {"toon": 2, "bol": true})
	for w in [[3.0, 20.0, 4], [9.0, 26.0, 0], [15.0, 32.0, 4]]:
		var i := 0
		for d in [0.0, 1.8]:
			var k: Color = Palet.WITHOUT[0] if w[2] == 0 else Palet.ROZE[2 + i]
			t.ring(w[0] - d, w[1] - d, 15.0, 15.0, 1.7, [k], {"op": true, "lijn": false, "glad": true, "van": 250.0, "tot": 360.0})
			i += 1
	for q in [[25.0, 3.0], [27.4, 0.6]]: t.ring(q[0], q[1], 13, 13, 1.4, [Palet.GEEL[4]], {"op": true, "lijn": false, "glad": true, "van": 90.0, "tot": 190.0})
	t.st([[17, 6.4], [21.6, 8.6]], 1.6, [Palet.GEEL[0]], {"lijn": false, "op": true})

static func draad_v() -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4.8, 0, 5.2, 5.2, 5.2, WOL[0], {"ymin": 0})
	for q in v:
		var s := posmod(floori((q["y"] + q["x"] * 0.75 - q["z"] * 0.35) / 1.9), 4)
		if s in [1, 3]: q["k"] = WOL[1 if s == 1 else 2]
	Vorm.tak(v, Vector3(3, 0, 4), Vector3(9, 0, 6), 0.4, WOL[0])
	Vorm.tak(v, Vector3(9, 0, 6), Vector3(11, 0, 1), 0.4, WOL[0])
	return v

# ------------------------------------------------------------------ aan de vliegerstaart

static func drup() -> Image:
	var t := Penseel.new(21, 18)
	t.st([[5.0, 1.6], [10.4, 4.0]], 1.6, Palet.GEEL, {"toon": 4})
	t.vh([[10.6, 0.8], [13.4, 5.4], [16.4, 9.2], [16.8, 12.4], [14.8, 15.6], [11.2, 17.0], [7.4, 15.8], [5.2, 12.8], [5.4, 9.4], [8.0, 5.4]], GLAS, {"toon": 3})
	t.vh([[10.6, 3.2], [12.4, 6.6], [14.8, 9.8], [14.8, 12.2], [13.0, 14.2], [10.6, 14.2], [8.4, 12.2], [8.2, 9.4], [9.6, 6.2]], [GLAS[2]], {"lijn": false})
	t.ov(12.8, 10.2, 1.7, 2.6, [GLAS[1]], {"lijn": false, "hoek": -20})
	t.stip([[13, 8], [13, 9], [12, 8]], Color.WHITE)
	t.stip([[8, 13], [9, 14], [10, 15]], GLAS[1])
	return t.klaar()

# ------------------------------------------------------------------ peper, een tulp en de bundel brieven

## Een potje met gaatjes in de dop, een rode peper erop, en een wolkje dat kriebelt.
static func peper(t: Penseel) -> void:
	t.bk(8, 13, 24, 30, GLAS, {"rond": 3, "toon": 1})
	t.bk(9.6, 18, 22.4, 28.6, Palet.ROOD, {"rond": 2, "toon": 2, "lijn": false})
	for q in [[11, 20], [15, 19], [19, 21], [13, 24], [18, 25], [21, 23], [11, 27], [16, 27]]: t.stip([q, [q[0] + 1, q[1]]], Palet.ROOD[4] if q[0] % 2 else Palet.ROOD[0])
	t.st([[10.4, 15.4], [10.4, 26]], 1.2, [Color.WHITE], {"lijn": false, "op": true})
	t.bk(7, 8.6, 25, 14, Palet.STEEN, {"rond": 2, "toon": 1})
	for q in [[11, 10], [15, 11], [19, 10], [22, 11]]: t.stip([q, [q[0] + 1, q[1]]], Palet.STEEN[5])
	t.slinger([[12.6, 22.4], [15.4, 24.8], [20.6, 24.6], [23.6, 21.2]], 4.2, [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3], Palet.ROOD[4]], {"toon": 1})      # de peper op het etiket
	t.st([[12.4, 22.2], [10.2, 19.6]], 1.8, Palet.LOOF, {"toon": 3})
	for q in [[4, 6, 1.6], [28, 5, 1.8], [16, 4, 2.4], [21.6, 2.4, 1.4], [9.6, 2.8, 1.3]]: t.ov(q[0], q[1], q[2], q[2], [Color("#F3B9A0"), Color("#E98F78"), Color("#CF6A5C")], {"toon": 1})

static func peper_v() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.4, 8, Palet.ROOD[2])
	for q in v: if posmod(int(q["x"]) * 3 + int(q["y"]) * 5 + int(q["z"]), 7) == 0: q["k"] = Palet.ROOD[4]
	Vorm.cil(v, 0, 8, 0, 4.4, 2, GLAS[0])
	Vorm.cil(v, 0, 10, 0, 5.0, 3, Palet.STEEN[1])
	for q in [[-2, 0], [1, 2], [2, -2], [0, -1], [-1, 3]]: Vorm.verf(v, q[0], q[0], 12, 12, q[1], q[1], Palet.STEEN[5])
	return v

static func tulp(t: Penseel) -> void:
	t.slinger([[16, 14], [15.4, 22], [16.6, 31]], 2.6, Palet.LOOF, {"toon": 3})
	t.vh([[15.6, 29.6], [8.6, 24.6], [5.0, 15.6], [10.4, 19.6], [15.8, 26]], Palet.LOOF, {"toon": 2})
	t.vh([[16.6, 30], [22.4, 26], [26.6, 18.4], [21.0, 21.4], [16.8, 27]], Palet.LOOF, {"toon": 3})
	t.vh([[8.6, 4], [12.4, 7], [16, 1.6], [19.8, 7], [23.6, 4], [24.2, 11.4], [20.6, 16.6], [16, 17.8], [11.4, 16.6], [8.0, 11.4]], Palet.ROOD, {"toon": 2})
	t.vh([[16, 2.6], [19.8, 8.4], [19.4, 14.4], [16, 16.8], [12.6, 14.4], [12.4, 8.4]], Palet.ROOD, {"toon": 1})
	t.st([[14.6, 7], [14.2, 12]], 1.2, [Palet.ROOD[0]], {"lijn": false, "op": true})

static func tulp_v() -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 9, 1, Palet.LOOF[3])
	Vorm.tak(v, Vector3(0, 1, 0), Vector3(-3, 6, 2), 0.5, Palet.LOOF[2])
	Vorm.tak(v, Vector3(0, 1, 0), Vector3(3, 5, -2), 0.5, Palet.LOOF[3])
	Vorm.ell(v, 0.5, 11, 0.5, 2.6, 3.0, 2.6, Palet.ROOD[2])
	for q in [[-2, 0], [2, 0], [0, -2], [0, 2]]: Vorm.bx(v, q[0], 13, q[1], 1, 2, 1, Palet.ROOD[1])
	return v

static func brieven3(t: Penseel) -> void: _bundel(t, 3)
static func brieven2(t: Penseel) -> void: _bundel(t, 2)

## Een waaier van brieven met een touwtje erom.
static func _bundel(t: Penseel, n: int) -> void:
	for i in n:
		var hoek: float = ([-0.34, 0.0, 0.34] if n == 3 else [-0.24, 0.24])[i]
		var om := func(p: Array) -> Array: return p.map(func(q: Array) -> Array:
			var w := Vector2(q[0], q[1]).rotated(hoek) + Vector2(16, 27)
			return [w.x, w.y])
		var rij: Array = [Palet.BLAUW, Palet.ROZE, PAPIER][i + 3 - n]
		var toon: int = 1 if rij == PAPIER else 0
		t.vh(om.call([[-8.6, -23.6], [8.6, -23.6], [8.6, 0.6], [-8.6, 0.6]]), rij, {"toon": toon})
		t.st(om.call([[-8, -23], [0, -14.6]]), 1.2, [rij[toon + 2]], {"lijn": false, "op": true})
		t.st(om.call([[8, -23], [0, -14.6]]), 1.2, [rij[toon + 2]], {"lijn": false, "op": true})
	var z := Vector2(0, -14).rotated(0.34 if n == 3 else 0.24) + Vector2(16, 27)
	t.ov(z.x, z.y, 2.8, 2.8, Palet.ROOD, {"toon": 2, "bol": true})
	t.st([[3.4, 23.4], [16, 24.8], [28.6, 23.4]], 1.8, Palet.HOUT, {"toon": 2, "op": true})
	t.ov(12.8, 26.6, 2.8, 1.9, [Palet.HOUT[2]], {}); t.ov(19.2, 26.6, 2.8, 1.9, [Palet.HOUT[2]], {})

static func brieven_v(n: int) -> Array:
	var v: Array = []
	for i in n:
		for x in range(-6, 7):
			for z in range(-4, 5): v.append({"x": x + i - 1, "y": i, "z": z + (i % 2) * 2 - 1, "k": [Palet.BLAUW[1], Palet.ROZE[1], PAPIER[0]][i + 3 - n]})
	for x in range(-7, 9): Vorm.bx(v, x, n, 0, 1, 1, 1, Palet.HOUT[2])
	Vorm.bx(v, 2, n, 2, 3, 1, 2, Palet.ROOD[2])
	return v
