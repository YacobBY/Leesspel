# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het stenen en houten deel van de markt vol post: de gevels met enveloppen als dakpannen, de put met katrol, zwengel en de grote emmer, de brievenbus, de twee kramen.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Oud := preload("res://plekken/markt_kamer/oud.gd")
const WIT: Array = Palet.WITHOUT
const H: Array = Palet.HOUT
const MOND := Color("#5A3A40")

# ------------------------------------------------------------------ gevels

## Een gevel naar +z (`om`: naar +x). breed, hoog, top (klok trap tuit), muur, dak, luik, deur: x van de deur of -1, ramen: [[x, y, breed, hoog], ...]; nacht: licht achter de ramen; krakeling, brief (het bord van de post), schoorsteen.
## Op het dak liggen enveloppen als pannen, en er steken kaarten uit de goot.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 26)
	var h: int = p.get("hoog", 22)
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik: Array = p.get("luik", Palet.MINT)
	var vorm: String = p.get("top", "tuit")
	var zaad: int = p.get("zaad", 1)
	var nacht: bool = p.get("nacht", false)
	var diep: int = p.get("diep", 15)
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		tops.append(h + Oud._top(vorm, x, b))
		hoogst = maxi(hoogst, tops[x])
	var nok := hoogst - 3
	for z in range(-diep, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			var rij := floori(x / 4.0)
			var zz := z + (3 if rij % 2 else 0) + 60
			var pan := floori(zz / 6.0)
			var k: Color = dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2]
			if Ruis.punt(rij, pan, zaad + 40) < 0.62:                     # hier ligt een envelop: licht, met een vouw en een schaduwrand
				var a := posmod(zz, 6)
				var d := posmod(x, 4)
				var s := Ruis.heel(rij, pan, zaad + 7) % 7
				var rijk: Array = [WIT, WIT, Palet.PLEISTER, WIT, Palet.ROZE, Palet.BLAUW, Palet.ZAND][s]
				k = rijk[0]
				if d == 0: k = Palet.LILA[2]
				elif a == 5: k = WIT[3]
				elif (a == 1 or a == 4) and d == 3 or (a in [2, 3]) and d == 2: k = rijk[3] if s in [0, 1, 3] else rijk[2]
				if s == 1 and a == 2 and d == 1: k = Palet.ROOD[2]
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, k)
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 14, z, 1, h - 4 if z > -3 else 10, 1, muur[2])
	for x in b:
		for y in tops[x]:
			var k: Color = muur[1]
			if y < 3: k = Palet.STEEN[3 if (x + zaad) % 6 == 0 or y == 2 else 2]
			elif Ruis.vlek(x + zaad * 40, y, 10.0, zaad) < 0.30: k = muur[1].lerp(muur[2], 0.55)
			elif y % 4 == 1 and Ruis.punt(x / 3, y, zaad) < 0.10: k = muur[2]
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	if int(p.get("deur", -1)) >= 0: Oud._deur(v, p.deur, luik, nacht, 12)
	for r: Array in p.get("ramen", []): Oud._raam(v, r[0], r[1], r[2], r[3], luik if r.size() < 5 else null, nacht)
	if hoogst - h > 7:
		for x in b: for y in range(h, hoogst):
			var d := Vector2(x - c, y - h - 3.0).length()
			if d < 2.0: Vorm.bx(v, x, y, 1, 1, 1, 1, Oud._glas(nacht, x, y))
			elif d < 3.1: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.get("krakeling", false):
		Oud._plat(v, ["..ooo...ooo..", ".oOOOo.oOOOo.", "oOO.OOoOO.OOo", "oO...OOO...Oo", "oO..OO.OO..Oo", "oOOOO...OOOOo", ".oOO.....OOo.", "..OOO...OOO..", "...oOOOOOo..."], roundi(c) - 6, h - 2, 1, {"o": Palet.HERFST[2], "O": Palet.HERFST[3]})
		for z in range(1, 6):                                                       # de roze luifel
			for x in b:
				var kl: Color = Palet.ROZE[2] if (x + 1) / 4 % 2 == 0 else WIT[0]
				Vorm.bx(v, x, h - 5 - (z - 1) * 2 / 3, z, 1, 1, 1, kl)
				if z == 5: Vorm.bx(v, x, h - 9 + int((x + 1) % 4 in [0, 3]), z, 1, 2 - int((x + 1) % 4 in [0, 3]), 1, kl)
		for q in [[4, 0], [9, 2], [15, 1], [20, 3]]: _envelop(v, q[0], h - 5 + 1, 2 + int(q[1]) % 2, q[1])
	if p.get("brief", false):
		var x := int(p.brief)
		Vorm.bx(v, x, h - 8, 1, 17, 11, 1, Palet.BLAUW[4])
		Vorm.bx(v, x + 1, h - 7, 2, 15, 9, 1, WIT[0])
		for i in 8:
			for a in [x + 1 + i, x + 15 - i]: Vorm.bx(v, a, h + 1 - i * 2 / 3, 2, 1, 1, 1, WIT[4])
		Oud._plat(v, ["r.r", "rrr", ".r."], x + 7, h - 6, 3, {"r": Palet.ROOD[2]})
	for i in b / 5:                                                             # kaarten uit de goot
		var x := 2 + i * 5 + Ruis.heel(i, 3, zaad) % 3
		if x > b - 3 or p.get("krakeling", false) and absi(x - roundi(c)) < 8: continue
		if p.has("brief") and x > int(p.brief) - 4 and x < int(p.brief) + 17: continue
		var s: Color = [WIT[0], Palet.ROZE[1], WIT[0], Palet.BLAUW[1], Palet.GEEL[1]][Ruis.heel(i, 5, zaad) % 5]
		Vorm.bx(v, x, h, 2, 3, 3, 1, s)
		Vorm.bx(v, x, h, 2, 1, 3, 1, WIT[2])
		Vorm.bx(v, x + 1, h + 1, 3, 1, 1, 1, Palet.ROOD[2] if i % 2 else Palet.BLAUW[3])
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 12, 5, Palet.BAKSTEEN[2])
		Vorm.bx(v, b - 8, h + 10, -11, 7, 2, 7, Palet.STEEN[2])
		_envelop(v, b - 7, h + 12, -9, 2)
	return Vorm.draai(v) if p.get("om", false) else v

## Een envelop die ergens bovenop ligt: 5 bij 3, een vouw en soms een zegel.
static func _envelop(v: Array, x: int, y: int, z: int, s: int) -> void:
	var rij: Array = [WIT, Palet.PLEISTER, Palet.BLAUW, Palet.ROZE][s % 4]
	Vorm.bx(v, x, y, z, 5, 1, 3, rij[0])
	Vorm.bx(v, x, y, z + 2, 5, 1, 1, rij[1])
	for q in [[0, 0], [1, 1], [3, 1], [4, 0]]: Vorm.verf(v, x + q[0], x + q[0], y, y, z + q[1], z + q[1], rij[2])
	if s % 2 == 0: Vorm.verf(v, x + 2, x + 2, y, y, z + 1, z + 1, Palet.ROOD[2])

# ------------------------------------------------------------------ de put

const DAK := 32
## De put: een rand van keien, een rood dakje op vier palen, een katrol met een zwengel (rechts), en aan het touw een grote emmer waar een dier in past.
## emmer: 0 hangt boven de rand, 1 half in de put, 2 beneden (alleen het touw).
static func put(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("emmer", 0)
	Vorm.cil(v, 0, 0, 0, 13.0, 1, Palet.STEEN[2])
	for q in v: if int(rad_to_deg(Vector2(q["x"], q["z"]).angle()) + 360) % 30 < 4 and Vector2(q["x"], q["z"]).length() > 10.0: q["k"] = Palet.STEEN[3]
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d > 10.7: continue
			if d < 8.0:
				Vorm.bx(v, x, 4, z, 1, 1, 1, Palet.GROT[4])
				continue
			var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
			for y in range(1, 11):
				var laag := (y - 1) / 3
				var voeg := (y - 1) % 3 == 2 or fposmod(a + laag * 15.0, 30.0) < 4.5
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[4] if voeg else [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1], Palet.STEEN[2].lerp(Palet.MOS[2], 0.4)][Ruis.heel(int((a + laag * 15.0) / 30.0), laag, 5) % 4]})
			Vorm.bx(v, x, 11, z, 1, 1, 1, Palet.STEEN[0] if int(a) % 36 > 5 else Palet.STEEN[2])
	for q in [[-10, -1], [9, -1], [-1, -10], [-1, 9]]: Vorm.bx(v, q[0], 11, q[1], 2, DAK - 10, 2, H[3])
	Vorm.bx(v, -10, DAK - 4, -1, 25, 2, 2, H[2])                                       # de as, met de katrol en de zwengel
	Vorm.cil(v, 0, DAK - 6, 0, 0.0, 1, H[4])
	for y in range(-3, 4): for a in range(-3, 4):
		if Vector2(y, a).length() < 3.3: Vorm.bx(v, 0, DAK - 3 + y, a, 2, 1, 1, H[4] if Vector2(y, a).length() > 2.2 else H[1])
	Vorm.bx(v, 14, DAK - 10, -1, 1, 8, 2, Palet.STEEN[4])
	Vorm.bx(v, 15, DAK - 10, -1, 3, 2, 2, Palet.ROOD[2])
	for j in 11:
		var r := 13.4 - j * 1.2
		for x in range(-14, 15):
			for z in range(-14, 15):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.8: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j / 2 % 2) * 11.0
				var naad := fposmod(a, 22.0) < 3.0 or (j % 2 == 0 and d > r - 0.6)
				Vorm.bx(v, x, DAK + j, z, 1, 1, 1, Palet.ROOD[3] if naad else Palet.ROOD[1 if Ruis.heel(int(a / 22.0), j / 2, 4) % 4 == 0 else 2])
	Vorm.cil(v, 0, DAK + 11, 0, 1.4, 2, Palet.GEEL[3])
	var y0: int = [12, 6, 0][k]
	if k < 2:
		var e: Array = []
		emmer(e, y0, 7.0, 10)
		v.append_array(e.filter(func(q): return q["y"] > 4))
	for y in range(y0 + (18 if k < 2 else 5), DAK - 5): Vorm.bx(v, 0, y, 0, 1, 1, 1, Palet.ZAND[3] if y % 2 else Palet.ZAND[4])
	return v

## De grote emmer van hout met twee ijzeren banden en een hengsel. Voor de put (en voor wie hem van onderen ziet): straal r, h hoog, bodem op y0.
static func emmer(v: Array, y0: int, r := 7.0, h := 10) -> void:
	for j in h:
		var s := r - 1.0 + j * 1.0 / h
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > s + 0.15 or (d < s - 1.5 and j > 0): continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
				var k: Color = Palet.STEEN[4] if j in [2, h - 3] else (H[3] if fposmod(a, 24.0) < 5.0 else H[2 if int(a / 24.0) % 3 else 1])
				if j == h - 1: k = H[0]
				if j == 0: k = H[5]
				v.append({"x": x, "y": y0 + j, "z": z, "k": k})
	for i in 13:
		var a := PI * i / 12.0
		Vorm.bx(v, 0, y0 + h - 2 + roundi(sin(a) * 9.0), roundi(cos(a) * (r - 0.4)), 1, 1, 1, Palet.STEEN[4])

## Het kleine emmertje voor water, van blik.
static func emmertje(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.2, 5, Palet.BLAUW[2], 3.0)
	Vorm.cil(v, 0, 4, 0, 3.0, 1, Palet.BLAUW[0])
	Vorm.cil(v, 0, 4, 0, 2.0, 1, Palet.BLAUW[4])
	Vorm.verf(v, -9, 9, 2, 2, -9, 9, Palet.BLAUW[1])
	for i in 9: Vorm.bx(v, 0, 4 + roundi(sin(PI * i / 8.0) * 4.0), roundi(cos(PI * i / 8.0) * 3.0), 1, 1, 1, Palet.STEEN[4])
	return v

# ------------------------------------------------------------------ de brievenbus

## Rood en rond, met een gezicht naar links voor. dik: vol post, hij hangt scheef en er steken brieven uit zijn mond; anders dun en recht. mond: dicht vol bol open lach; oog: zwaar groot dicht blij.
## Scheef zakken doet busplaat(). De klep in zijn buik is een rond deurtje (de weg naar binnen); het staat open.
static func bus(p := {}) -> Array:
	var v: Array = []
	var dik: bool = p.get("dik", true)
	var r: Array = Palet.ROOD
	var bol: float = p.get("bol", 0.0)
	var rx := (8.8 if dik else 7.0) + bol
	var rz := (7.6 if dik else 6.0) + bol * 0.8
	var h := 30
	var voet := 5
	Vorm.bx(v, -2, 0, -2, 4, voet + 1, 4, Palet.STEEN[4])
	Vorm.bx(v, -4, 0, -4, 8, 1, 8, Palet.STEEN[3])
	var van := v.size()
	for y in h:
		var t := (y + 0.5) / h
		var s := 1.0
		if dik: s = 0.80 + 0.20 * sin(PI * clampf(t * 1.25, 0.0, 1.0))
		if y > h - 7: s *= sqrt(maxf(0.0, 1.0 - pow((y - h + 7) / 7.6, 2.0)))
		if y == 0: s *= 0.9
		var ax := rx * s
		var az := rz * s
		for x in range(-12, 13):
			for z in range(-11, 12):
				var d := pow(absf(x) / ax, 5.0) + pow(absf(z) / az, 5.0)
				if d > 1.0: continue
				if y > 0 and y < h - 7 and pow(absf(x) / maxf(1.0, ax - 2.0), 5.0) + pow(absf(z) / maxf(1.0, az - 2.0), 5.0) < 1.0: continue
				var k: Color = r[2]
				if y == h - 8 or y == 1: k = r[3]
				elif y > h - 8: k = r[1]
				elif y < 1: k = r[4]
				v.append({"x": x, "y": voet + y, "z": z, "k": k})
	var zv := func(x: int, y: int) -> int:                                       # de voorkant bij (x, y)
		var uit := -99
		for i in range(van, v.size()): if v[i]["x"] == x and v[i]["y"] == y: uit = maxi(uit, v[i]["z"])
		return uit
	var verf := func(x: int, y: int, k: Color, op := 0) -> void:
		var z: int = zv.call(x, y)
		if z > -99: Vorm.bx(v, x, y, z + op, 1, 1, 1, k)
	# --- de klep: een rond gat met warm licht erin, en het deurtje open naar links
	var my := voet + 6
	for x in range(-5, 6):
		for y in range(my - 5, my + 6):
			var d := Vector2(x - 1, y - my).length()
			if d < 4.7: verf.call(x, y, Palet.GEEL[1] if d < 2.0 else (Palet.GEEL[2] if d < 3.4 else Palet.HERFST[3]))
			elif d < 5.7: verf.call(x, y, r[4], 0)
	for q in [[-2, -3], [-1, -3], [0, -3], [0, -2], [1, -3], [2, -3], [3, -3], [3, -2], [4, -2]]: verf.call(q[0] + (0 if q[0] < 0 else 0), my + q[1], WIT[0] if q[1] == -3 else Palet.PLEISTER[2])
	var zk: int = zv.call(-4, my)
	for z in range(1, 11):                                                       # het deurtje: van binnen licht, met klinknagels
		for y in range(-5, 6):
			var d := Vector2(z - 5.5, y).length()
			if d < 5.3: Vorm.bx(v, -6, my + y, zk + z, 1, 1, 1, r[4] if d > 4.3 else (Palet.GEEL[2] if z == 9 and y == 0 else (r[2] if d > 3.0 and posmod(z + y, 3) == 0 else r[0])))
	# --- het gezicht
	var ym := voet + 15
	match str(p.get("mond", "vol")):
		"vol":
			for x in range(-5, 6): verf.call(x, ym, MOND)
			for q in [[-3, 4, WIT], [2, 5, WIT], [0, 3, Palet.PLEISTER]]:                 # brieven die eruit steken
				var z0: int = zv.call(q[0], ym)
				for a in 4: for b in int(q[1]): Vorm.bx(v, int(q[0]) + a, ym - (1 if b > 2 else 0), z0 + 1 + b, 1, 1, 1, q[2][0] if a < 3 else q[2][2])
				Vorm.bx(v, int(q[0]) + 1, ym - (1 if q[1] > 3 else 0), z0 + int(q[1]), 1, 1, 1, Palet.ROOD[2])
		"bol":
			for x in range(-3, 4): verf.call(x, ym, MOND)
		"open":
			pass                                                                  # ook in pixels
		"lach":
			pass                                                                  # in pixels, zie _ogen()
		"dicht":
			for x in range(-4, 5): verf.call(x, ym, MOND)
	for x in [-6, 5]: verf.call(x, ym + 1, Palet.ROZE[2])                          # blosjes
	return v

## Twee ronde ogen op de voorkant (het vlak naar +z), in pixels: in voxels worden het spleetjes. oog: zwaar (hij kijkt naar beneden, naar zijn volle buik), groot, dicht, blij.
static func _ogen(pl: Art.Plaat, p: Dictionary) -> void:
	var blik: String = p.get("oog", "zwaar")
	var dik: bool = p.get("dik", true)
	var zf := (7.0 if dik else 5.0) + float(p.get("bol", 0.0)) * 0.8
	var r: Array = Palet.ROOD
	if p.get("mond", "vol") == "open":                                            # de boer: een rond gat, met een tong
		var c := Vector2(-zf * 2.0 + 1.0, zf - 2.0 * 19.4) - Vector2(pl.dx, pl.dy)
		for i in range(-7, 8):
			for j in range(-6, 7):
				var d := Vector2(i / 6.6, j / 5.2).length()
				var q := Vector2i(roundi(c.x) + i, roundi(c.y + i * 0.5) + j)
				if d <= 1.0 and pl.img.get_pixelv(q).a > 0.5: pl.img.set_pixelv(q, r[4] if d > 0.84 else (Palet.ROZE[2] if j > 1 else MOND))
	if p.get("mond", "vol") == "lach":
		var c := Vector2(-zf * 2.0 + 1.0, zf - 2.0 * 19.6) - Vector2(pl.dx, pl.dy)
		for i in range(-8, 9):
			for j in 2:
				var q := Vector2i(roundi(c.x) + i, roundi(c.y + i * 0.5 + 3.0 - i * i * 0.075) + j)
				if pl.img.get_pixelv(q).a > 0.5: pl.img.set_pixelv(q, MOND)
	for cx: float in [-3.6, 3.2]:
		var m := Vector2((cx - zf) * 2.0 + 2.0, cx + zf - 2.0 * 25.0) - Vector2(pl.dx, pl.dy)
		for i in range(-6, 7):
			for j in range(-8, 9):
				var q := Vector2i(roundi(m.x) + i, roundi(m.y) + j + roundi(i * 0.5))
				if q.x < 0 or q.y < 0 or q.x >= pl.img.get_width() or q.y >= pl.img.get_height() or pl.img.get_pixelv(q).a < 0.5: continue
				if blik == "dicht":
					if absi(i) < 5 and j == roundi(2.0 - i * i * 0.18): pl.img.set_pixelv(q, MOND)
					continue
				var d := Vector2(i / 4.6, j / 6.0).length()
				if d > 1.0: continue
				var k: Color = WIT[0] if d < 0.86 else r[4]
				var kijk: Vector2 = {"zwaar": Vector2(0.6, 1.8), "groot": Vector2(0, 0), "blij": Vector2(0.6, 0.6)}[blik]
				var pu := Vector2((i - kijk.x) / (2.6 if blik != "groot" else 1.6), (j - kijk.y) / (3.4 if blik != "groot" else 1.9)).length()
				if d < 0.86 and pu < 1.0: k = MOND
				if blik != "groot" and i in [0, 1] and j in [int(kijk.y) - 2, int(kijk.y) - 1]: k = Color.WHITE
				pl.img.set_pixelv(q, k)

## De bus als plaat. Dik: hij zakt een beetje naar links, een pixel per tien hoog (in voxels zou je de treden zien).
static func busplaat(p := {}) -> Art.Plaat:
	var pl := Art.bak(bus(p))
	_ogen(pl, p)
	if not p.get("dik", true): return pl
	var img := Image.create_empty(pl.img.get_width() + 12, pl.img.get_height(), false, Image.FORMAT_RGBA8)
	for y in pl.img.get_height():
		var op := maxi(0, -(y + pl.dy) - 6)
		img.blit_rect(pl.img, Rect2i(0, y, pl.img.get_width(), 1), Vector2i(12 - op / 9, y))
	return Art.Plaat.new(img, pl.dx - 12, pl.dy)

# ------------------------------------------------------------------ de kramen (na de regen zie je ze weer helemaal)

## waar: kaas of hoeden; rij: de kleur van de luifel.
static func kraam(p := {}) -> Array:
	var v: Array = []
	var rij: Array = p.get("rij", Palet.GEEL)
	Vorm.bx(v, -12, 0, 0, 24, 9, 5, H[2])
	for x in range(-12, 12, 4): Vorm.bx(v, x, 0, 4, 1, 9, 1, H[3])
	Vorm.bx(v, -13, 9, -1, 26, 1, 7, H[1])
	for x in [-13, 12]:
		Vorm.bx(v, x, 0, -7, 1, 27, 1, H[4])
		Vorm.bx(v, x, 10, 4, 1, 14, 1, H[4])
	for z in range(-8, 7):
		var y := 30 - roundi(pow((z + 8) / 14.0, 1.6) * 5.0)
		for x in range(-15, 15):
			var k: Color = rij[2] if posmod(x + 15, 10) < 5 else WIT[0]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, k)
			if z == 6:
				Vorm.bx(v, x, y - 2, z, 1, 1, 1, rij[2] if k != WIT[0] else WIT[1])
				if posmod(x + 15, 5) in [1, 2, 3]: Vorm.bx(v, x, y - 3, z, 1, 1, 1, rij[2] if k != WIT[0] else WIT[1])
	return Vorm.draai(v) if p.get("om", false) else v

## De lage toonbank van de hoeden: zijn luifel ligt opgerold achterop.
static func toonbank(_p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.MINT
	Vorm.bx(v, -13, 0, 0, 27, 9, 6, H[2])
	for x in range(-13, 14, 4): Vorm.bx(v, x, 0, 5, 1, 9, 1, H[3])
	Vorm.bx(v, -14, 9, -2, 29, 1, 9, H[1])
	for x in range(-14, 15):
		var k: Color = m[2] if posmod(x + 14, 8) < 4 else WIT[0]
		Vorm.bx(v, x, 6 - int(posmod(x + 14, 4) in [1, 2]), 7, 1, 3 + int(posmod(x + 14, 4) in [1, 2]), 1, k)
		Vorm.bx(v, x, 9, 7, 1, 1, 1, k)
		for q in [[10, -2], [11, -2], [10, -1], [11, -1], [12, -2]]: Vorm.bx(v, x, q[0], q[1], 1, 1, 1, k if q[0] > 10 else m[3])
	return v
