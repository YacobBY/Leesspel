# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de rommelzolder. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const DONKER := Color("#5A4450")
const BALK := [Color("#C39A72"), Color("#A98060"), Color("#8E6A54"), Color("#74564A")]
const MUIS := [Color("#D9CDD6"), Color("#BFB2C2"), Color("#A296AC")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["spin", "duif", "stof"]

static func tabel() -> Dictionary:
	return {"balk": balk, "reiskist": reiskist, "paspop": paspop, "passpiegel": passpiegel, "hobbelpaard": hobbelpaard, "muizendeur": muizendeur,
		"spin": spin, "duif": duif, "stof": stof, "zolderbrief": zolderbrief, "trapleuning": trapleuning, "sokkenlijn": sokkenlijn,
		"tapijtrol": tapijtrol, "dakvlieger": dakvlieger, "hoedendoos": hoedendoos, "luikrand": luikrand}

# ------------------------------------------------------------------ gereedschap

## Draai een model om een punt, zonder gaten: van elke nieuwe voxel wordt opgezocht waar hij vandaan kwam. vlak "xy" of "zy".
static func _kantel(v: Array, vlak: String, hoek: float, midden: Vector2) -> Array:
	if hoek == 0.0: return v
	var bron := {}
	var a := "x" if vlak == "xy" else "z"
	var c := "z" if vlak == "xy" else "x"
	for q in v: bron[Vector3i(q[a], q["y"], q[c])] = q["k"]
	var om := Art.omvang(v)
	var a0: int = om[0] if a == "x" else om[4]
	var a1: int = om[1] if a == "x" else om[5]
	var c0: int = om[4] if a == "x" else om[0]
	var c1: int = om[5] if a == "x" else om[1]
	var doos := Rect2(midden, Vector2.ZERO)
	for p: Vector2 in [Vector2(a0, om[2]), Vector2(a1, om[2]), Vector2(a0, om[3]), Vector2(a1, om[3])]: doos = doos.expand(midden + (p - midden).rotated(hoek))
	var uit: Array = []
	for i in range(floori(doos.position.x) - 1, ceili(doos.end.x) + 2):
		for j in range(floori(doos.position.y) - 1, ceili(doos.end.y) + 2):
			var p := midden + (Vector2(i, j) - midden).rotated(-hoek)
			for d in range(c0, c1 + 1):
				var k = bron.get(Vector3i(roundi(p.x), roundi(p.y), d))
				if k != null: uit.append({a: i, "y": j, c: d, "k": k})
	return uit

## Een oogje op de kant van +z: kleurt bij (x, y) de voorste voxel.
static func _oogz(v: Array, x: int, y: int, k := OOG, van := 0) -> void:
	var wie := -1
	for i in range(van, v.size()):
		if v[i]["x"] == x and v[i]["y"] == y and (wie < 0 or v[i]["z"] > v[wie]["z"]): wie = i
	if wie < 0: return
	var z: int = v[wie]["z"]
	for i in range(van, v.size()):
		if v[i]["x"] == x and v[i]["y"] == y and v[i]["z"] == z: v[i]["k"] = k

static func _doek(b: int, h: int) -> Image:
	return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _px(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _ov(img: Image, cx: float, cy: float, rx: float, ry: float, k: Color) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			if Vector2((x - cx) / rx, (y - cy) / ry).length() <= 1.0: _px(img, x, y, k)

static func _lijn(img: Image, a: Vector2, b: Vector2, k: Color) -> void:
	var n := maxi(1, ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n).round()
		_px(img, int(p.x), int(p.y), k)

## Een randje van een pixel om alles heen, net als bij de voxelmodellen.
static func _omlijn(img: Image) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := img.get_pixelv(q)
				if c.a > 0.0:
					uit.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58))
					break
	return uit

# ------------------------------------------------------------------ het huis

## Een zware balk. as "x" "y" of "z", lang, dik, donker (0..1); kwasten en een lichte bovenrand.
static func balk(p := {}) -> Array:
	var v: Array = []
	var l: int = p.get("lang", 60)
	var d: int = p.get("dik", 5)
	var a: String = p.get("as", "x")
	var zaad: int = p.get("zaad", 1)
	var donker: float = p.get("donker", 0.0)
	for i in l:
		for j in d:
			for k in d:
				if j > 0 and j < d - 1 and k > 0 and k < d - 1 and i > 0 and i < l - 1: continue
				var r := Ruis.punt((i >> 3) + k * 7, j + k * 3, zaad)
				var c: Color = BALK[1]
				if r < 0.18: c = BALK[2]
				elif r > 0.90: c = BALK[0]
				if (j == 0 or k == 0) and Ruis.punt(i >> 1, j + k, zaad + 9) < 0.08: c = BALK[3]
				c = c.lerp(Palet.GROT[4], donker)
				match a:
					"x": v.append({"x": i, "y": j, "z": k, "k": c})
					"y": v.append({"x": j, "y": i, "z": k, "k": c})
					_: v.append({"x": j, "y": k, "z": i, "k": c})
	return v

## De lijst om het trapgat: links, voor en rechts. b langs x, d langs z.
static func luikrand(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 18)
	var d: int = p.get("d", 18)
	Vorm.bx(v, -2, 0, 0, 2, 1, d, BALK[0])
	Vorm.bx(v, -2, 0, d, b + 4, 1, 2, BALK[1])
	Vorm.bx(v, b, 0, 0, 2, 1, d, BALK[1])
	return v

## Trapleuning langs het gat, aan de verre kant (loopt langs z). lang.
static func trapleuning(p := {}) -> Array:
	var v: Array = []
	var l: int = p.get("lang", 22)
	for z in range(4, l - 2, 4): Vorm.bx(v, 0, 0, z, 1, 10, 1, Palet.HOUT[1])
	Vorm.bx(v, 0, 10, 0, 2, 2, l, Palet.HOUT[2])
	Vorm.verf(v, 0, 1, 11, 11, 0, l, Palet.HOUT[1])
	for z in [0, l - 2]:
		Vorm.bx(v, 0, 0, z, 2, 13, 2, Palet.HOUT[3])
		Vorm.bx(v, -1, 13, z - 1, 4, 2, 4, Palet.ROOD[2])
	return v

## Een oude vlieger die aan een spar hangt, recht van voren getekend, met een staart van strikjes.
## beeld: 0 rust, 1 en 2 de staart zwaait, 3 hij wordt wakker en lacht, 4 knijpt zijn ogen dicht van plezier.
static func dakvlieger(p := {}) -> Art.Plaat:
	const X := 26
	var beeld := int(p.get("beeld", 0))
	var zwaai: float = [0.0, 1.6, 3.2, 1.6, 3.2][beeld]
	var img := _doek(54, 112)
	for y in range(4, 66):
		for x in range(-24, 25):
			var s := 22 - (y - 2) if y < 24 else 24 - y
			var v := absf(x + s * 0.10) / 21.0 + (s / 20.0 if s > 0 else -s / 42.0)
			if v > 1.0: continue
			var q := x + s * 0.10
			var k: Color = (Palet.GEEL[2] if q > 0.0 else Palet.ROOD[1]) if s > 0 else (Palet.MINT[2] if q > 0.0 else Palet.BLAUW[2])
			if absf(q) < 0.8 or s in [0, 1]: k = Palet.HOUT[1]
			elif v > 0.86: k = k.lerp(Palet.WITHOUT[0], 0.5)
			elif q < 0.0: k = k.lerp(Palet.GROT[3], 0.14)
			_px(img, X + x, y, k)
	for i in 40:
		var x := X + 4 + roundi(sin(i * 0.22 + zwaai * minf(1.0, i / 8.0)) * 3.0)
		_px(img, x, 66 + i, Palet.WITHOUT[1])
		if i % 11 == 6:
			var c: Color = [Palet.ROOD[1], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[1]][i / 11]
			for d in [-1, 1]:
				_ov(img, x + d * 3, 66 + i, 2.0, 1.6, c)
	if beeld >= 3:
		for d in [-7, 5]:
			if beeld == 3:
				for y in 4: for x in 2: _px(img, X + d + x, 28 + y, OOG)
			else: for q in [[-1, 31], [0, 30], [1, 30], [2, 31]]: _px(img, X + d + q[0], q[1], OOG)
		for q in [[-5, 35], [-4, 36], [-3, 37], [-2, 37], [-1, 37], [0, 37], [1, 37], [2, 37], [3, 36], [4, 35]]: _px(img, X + q[0], q[1], OOG)
		for d in [-11, 8]: for x in 3: for y in 2: _px(img, X + d + x, 33 + y, Palet.ROZE[2])
	img = _omlijn(img)
	# in de schemer onder het dak zijn de kleuren zachter
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0: img.set_pixel(x, y, c.lerp(Palet.GROT[3], 0.16))
	return Art.Plaat.new(img, -X, 0)

## Ronde hoedendoos met strepen. r, hoog, rij.
static func hoedendoos(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("r", 6.0)
	var h: int = p.get("hoog", 9)
	var k: Array = p.get("rij", Palet.ROZE)
	Vorm.cil(v, 0, 0, 0, r, h, k[1])
	for q in v:
		if int((Vector2(q["x"], q["z"]).angle() + 7.0) * 3.4) % 2: q["k"] = k[2]
	Vorm.cil(v, 0, h, 0, r + 0.8, 2, k[3])
	Vorm.bx(v, -1, h + 2, -1, 2, 1, 2, Palet.GEEL[2])
	for q in v: q["k"] = q["k"].lerp(Palet.GROT[2], 0.22)          # er ligt stof op
	return v

# ------------------------------------------------------------------ de grapjes

## Blauwe reiskist. 0 dicht, 1 op een kier met oogjes, 2 oogjes dicht, 3 open met de lappenslang hoog op zijn veer, 4 en 5 zwiept, 6 zakt.
static func reiskist(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var r: Array = Palet.BLAUW
	const B := 13
	Vorm.bx(v, -B, 0, -6, B * 2, 10, 13, r[3])
	for y in [3, 6]: Vorm.verf(v, -B, B, y, y, -6, 6, r[4])
	Vorm.verf(v, -B, B, 0, 0, -6, 6, Palet.HOUT[4])
	for x in [-8, 7]: Vorm.verf(v, x, x + 1, 0, 10, -6, 6, Palet.HOUT[2])
	for x in [-B, B - 2]:
		for y in [0, 8]: Vorm.verf(v, x, x + 1, y, y + 1, 5, 6, Palet.GEEL[3])
	for z in [-6, 5]: Vorm.verf(v, B - 1, B - 1, 0, 1, z, z + 1, Palet.GEEL[3])
	# plaatjes van verre reizen
	Vorm.verf(v, -4, 0, 2, 5, 6, 6, Palet.GEEL[1])
	Vorm.verf(v, -3, -1, 3, 4, 6, 6, Palet.ROOD[1])
	Vorm.verf(v, 2, 5, 4, 7, 6, 6, Palet.PLEISTER[0])
	Vorm.verf(v, 3, 4, 5, 6, 6, 6, Palet.MINT[3])
	Vorm.verf(v, B - 1, B - 1, 3, 7, -3, 1, Palet.ROZE[1])
	Vorm.verf(v, B - 1, B - 1, 4, 6, -2, 0, Palet.LILA[3])
	if k:
		v = v.filter(func(q): return q["y"] < 7 or q["x"] in [-B, B - 1] or q["z"] in [-6, 6])
		Vorm.verf(v, -B + 1, B - 2, 6, 6, -5, 5, DONKER)
	var dek: Array = []
	for x in range(-B, B):
		for y in 6:
			for z in range(-6, 7):
				if Vector2(z / 6.6, y / 5.4).length() > 1.0: continue
				if k and Vector2(z / 5.4, y / 4.2).length() < 1.0 and x > -B and x < B - 1: continue
				var c: Color = r[2] if x % 5 else r[3]
				if x in [-8, -7, 7, 8]: c = Palet.HOUT[1]
				if x < -B + 2 or x > B - 3: c = Palet.GEEL[3] if z > 4 or z < -4 else r[3]
				dek.append({"x": x, "y": 10 + y, "z": z, "k": c})
	v.append_array(_kantel(dek, "zy", [0.0, 0.42, 0.42, 1.75, 1.75, 1.75, 1.75][k], Vector2(-6, 10)))
	if k == 0: Vorm.bx(v, -2, 7, 7, 4, 5, 1, Palet.GEEL[2])
	else: Vorm.bx(v, -2, 6, 7, 4, 3, 1, Palet.GEEL[2])
	Vorm.bx(v, -1, 8 if k == 0 else 7, 8, 2, 1, 1, OOG)
	if k in [1, 2]:
		Vorm.bx(v, -11, 9, 5, 22, 4, 1, DONKER)
		for x in [-5, 2]:
			if k == 1:
				Vorm.bx(v, x, 10, 6, 3, 3, 1, Palet.WITHOUT[0])
				Vorm.bx(v, x + 1, 10, 7, 1, 2, 1, OOG)
			else: Vorm.bx(v, x, 10, 6, 3, 1, 1, Palet.LILA[2])
	if k > 2: _slang(v, [22, 17, 20, 6][k - 3], [0.0, -7.0, 6.0, 0.0][k - 3])
	return v

## Een sok met knoopogen op een springveer: `hoog` boven de rand van de kist, `opzij` naar links of rechts.
static func _slang(v: Array, hoog: int, opzij: float) -> void:
	for i in hoog * 5:
		var t := float(i) / (hoog * 5)
		var w := i * 0.42
		Vorm.bx(v, roundi(cos(w) * 2.6 + opzij * t * t), 8 + roundi(t * hoog), roundi(sin(w) * 2.6), 1, 1, 1, Palet.STEEN[1 if i % 3 else 3])
	var n := v.size()
	var cx := opzij
	var cy := 8.0 + hoog
	Vorm.ell(v, cx, cy + 3, 0, 4.6, 5.6, 4.6, Palet.ROOD[1], {"e": 2.6, "ymin": cy - 1})
	for i in range(n, v.size()):
		var y: int = v[i]["y"] - int(cy)
		if y in [0, 1]: v[i]["k"] = Palet.GEEL[2]
		elif y in [3, 7]: v[i]["k"] = Palet.WITHOUT[0]
	var m := v.size()
	Vorm.ell(v, cx, cy + 3.5, 4.6, 3.8, 2.6, 3.2, Palet.ROOD[2], {"e": 2.6})
	Vorm.verf(v.slice(m), -99, 99, int(cy) + 3, int(cy) + 3, 5, 9, Palet.ROZE[0])
	Vorm.bx(v, roundi(cx), int(cy) + 2, 8, 1, 1, 3, Palet.ROZE[3])
	for s in [-3, 2]:
		Vorm.bx(v, roundi(cx) + s, int(cy) + 7, 4, 2, 3, 1, Palet.WITHOUT[0])
		Vorm.bx(v, roundi(cx) + s + (0 if s < 0 else 1), int(cy) + 7, 5, 1, 2, 1, OOG)
	for q in [[-4, 9], [3, 9], [-1, 9]]: Vorm.bx(v, roundi(cx) + q[0], int(cy) + q[1], -1, 2, 3, 2, Palet.GEEL[2])

## Paspop met een half afgemaakte jurk en een grote hoed. 0 staat, 1..3 draait rond, 4 buigt, 5 hoed op een kier, 6 en 7 een nest vol kuikens.
static func paspop(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var m: Array = Palet.MINT
	for q in [[-6, 4], [6, 3], [0, -6]]: Vorm.tak(v, Vector3(q[0], -4, q[1]), Vector3(0, 1, 0), 0.5, Palet.HOUT[4])
	Vorm.cil(v, 0, 0, 0, 1.0, 6, Palet.HOUT[3])
	var draai := k * PI / 2.0 if k < 4 else 0.0
	var wijd := 1.8 if k in [1, 2, 3] else 0.0
	# de rok, in brede plooien, met een bies
	for y in range(4, 16):
		var r := lerpf(8.8 + wijd, 2.9, pow((y - 4) / 11.0, 0.62))
		for x in range(-12, 13):
			for z in range(-12, 13):
				var a := atan2(z, x) + draai
				var d := Vector2(x, z).length()
				var plooi := sin(a * 7.0)
				if d > r + plooi * 0.7 or d < r - 2.4: continue
				var c: Color = m[2] if plooi > -0.2 else m[3]
				if plooi > 0.75: c = m[1]
				if y == 4: c = Palet.WITHOUT[0]
				var h := fposmod(a, TAU)
				if h > 1.15 and h < 1.75 and y > 6 and y < 10: c = Palet.ROZE[2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# het lijf van linnen: smal van onder, rond van boven, met een naad en een kraagje
	var n := v.size()
	Vorm.ell(v, 0, 20, 0, 4.6, 4.4, 3.6, Palet.PLEISTER[1], {"e": 3.2, "ymin": 15})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if q["y"] < 17: q["k"] = Palet.ROZE[2]
		elif q["y"] == 17: q["k"] = Palet.ROZE[1]
		elif q["x"] == 0 and q["z"] > 0: q["k"] = Palet.PLEISTER[3]
	Vorm.cil(v, 0, 24, 0, 1.6, 3, Palet.PLEISTER[2])
	Vorm.cil(v, 0, 27, 0, 2.2, 1, Palet.HOUT[3])
	# meetlint om de hals, met een lang eind
	Vorm.cil(v, 0, 24, 0, 2.6, 1, Palet.GEEL[2])
	for y in range(16, 25): Vorm.bx(v, 2, y, 3 if y > 22 else 4, 1, 1, 1, Palet.GEEL[2] if y % 3 else Palet.HERFST[3])
	for q in v: q["y"] += 4
	if k == 4:
		for q in v:
			var t: int = q["y"] - 18
			if t > 0:
				q["z"] += roundi(t * 0.55)
				q["y"] -= roundi(t * 0.22)
	if k < 5:
		var plek := Vector3i(0, 32, 0) if k < 4 else Vector3i(0, 29, 7)
		_hoed(v, plek.x, plek.y, plek.z, k if k < 4 else 0)
		return v
	# een nest onder de hoed; de kuikens zijn getekend, zodat ze je goed aankijken
	Vorm.cil(v, 0, 31, 0, 5.2, 3, Palet.HOUT[2])
	for q in v:
		if q["y"] in [31, 32, 33] and Vector2(q["x"], q["z"]).length() > 3.0: q["k"] = Palet.HOUT[[1, 3, 4][(q["x"] + q["y"] * 2 + q["z"] + 90) % 3]]
	var hoed: Array = []
	_hoed(hoed, 0, [36, 43, 41][k - 5], 0, 0)
	var kuikens := _doek(35, 26)
	if k == 5: _kuiken(kuikens, 17, 17, 0)
	else:
		for q in [[7, 14, 1], [28, 14, 0], [17, 16, 1]]: _kuiken(kuikens, q[0], q[1] - (1 if (k == 6) == (q[2] == 1) else 0), 1 if (k == 6) == (q[2] == 1) else 0)
	kuikens = _omlijn(kuikens)
	return _stapel([Art.bak(v), Art.Plaat.new(kuikens, -17, -86), Art.bak(hoed)])

## Een kuikenkopje van voren. open = snavel wijd open.
static func _kuiken(img: Image, x: int, y: int, open: int) -> void:
	_ov(img, x, y + 3, 6.4, 5.0, Palet.GEEL[2])
	_ov(img, x, y, 5.6, 5.2, Palet.GEEL[1])
	_ov(img, x + 1, y - 2, 3.0, 2.0, Palet.GEEL[0])
	for q in [[0, -6], [-1, -7], [1, -7]]: _px(img, x + q[0], y + q[1], Palet.GEEL[2])
	for s in [-3, 2]:
		for j in 2: _px(img, x + s, y - 1 + j, OOG)
		_px(img, x + s + 1, y - 1, OOG)
		_px(img, x + s + 1, y, OOG)
	for q in [[-1, 2], [0, 2], [1, 2], [0, 3]]: _px(img, x + q[0], y + q[1] - open, Palet.HERFST[2])
	if open:
		for q in [[-1, 2], [0, 2], [1, 2]]: _px(img, x + q[0], y + q[1], Palet.ROOD[3])
		for q in [[-1, 3], [0, 3], [1, 3], [0, 4]]: _px(img, x + q[0], y + q[1], Palet.HERFST[3])

## Een paar platen op elkaar, de laatste boven.
static func _stapel(platen: Array) -> Art.Plaat:
	var r := Rect2i(platen[0].dx, platen[0].dy, platen[0].img.get_width(), platen[0].img.get_height())
	for q: Art.Plaat in platen: r = r.merge(Rect2i(q.dx, q.dy, q.img.get_width(), q.img.get_height()))
	var img := _doek(r.size.x, r.size.y)
	for q: Art.Plaat in platen: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx, q.dy) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func _hoed(v: Array, x: int, y: int, z: int, draai: int) -> void:
	var l: Array = Palet.LILA
	Vorm.cil(v, x, y, z, 6.6, 1, l[3])
	Vorm.cil(v, x, y + 1, z, 4.2, 2, Palet.ROOD[2])
	Vorm.cil(v, x, y + 3, z, 4.2, 2, l[2])
	Vorm.cil(v, x, y + 5, z, 3.4, 1, l[2])
	# een lange veer, naar achteren gebogen
	var kant: Vector2 = [Vector2(4, 1), Vector2(1, -4), Vector2(-4, -1), Vector2(-1, 4)][draai]
	for i in 12:
		var t := i / 11.0
		var q := Vector3(x + kant.x * (1.0 + t * 1.1 - t * t * 2.0), y + 2 + sin(t * 1.8) * 9.0, z + kant.y * (1.0 + t * 1.1 - t * t * 2.0))
		var d := 2 if i > 2 and i < 10 else 1
		Vorm.bx(v, q.x, q.y, q.z, d, 2, d, Palet.WITHOUT[0] if i < 9 else Palet.GEEL[1])

## Oude spiegel met een laken eroverheen. 0 gewoon, 1 beslaat, 2 twee ogen in de wasem, 3 een lach, 4 knipoog met tong, 5 schoongeveegd.
static func passpiegel(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var g: Array = Palet.GEEL.slice(2)
	const H := 34
	for x in [-11, 10]:
		Vorm.bx(v, x, 0, -5, 2, 2, 11, Palet.HOUT[4])
		Vorm.bx(v, x, 2, -1, 2, 22, 2, Palet.HOUT[4])
		Vorm.bx(v, x, 24, -1, 2, 2, 2, g[0])
	for x in range(-9, 10):
		for y in range(3, H + 1):
			var boog := y > H - 9 and Vector2(x, y - (H - 9)).length() > 9.4
			if boog: continue
			var rand := x < -7 or x > 7 or y < 5 or (y > H - 9 and Vector2(x, y - (H - 9)).length() > 7.4)
			if rand:
				v.append({"x": x, "y": y, "z": 0, "k": g[1]})
				v.append({"x": x, "y": y, "z": 1, "k": g[0] if (x + y) % 5 else g[2]})
				continue
			v.append({"x": x, "y": y, "z": 0, "k": _glas(x, y - 17, k)})
	for q in [[-1, 1], [0, 2], [1, 1]]: Vorm.bx(v, q[0] * 2 - 1, H, 0, 2, 1 + q[1], 2, g[0])
	# het laken is half weggegleden
	for x in range(3, 14):
		var top := H + 2 if x < 6 else H + 2 - (x - 6)
		var onder: int = H - 5 - [0, 1, 2, 5, 9, 12, 14, 15, 17, 17, 16][x - 3] + [0, 1, 0, 0, -1][x % 5]
		for y in range(onder, top + 1):
			var c: Color = Palet.WITHOUT[1] if posmod(x * 2 + y / 6, 5) > 1 else Palet.WITHOUT[2]
			if y == onder: c = Palet.LILA[1]
			v.append({"x": x, "y": y, "z": 2, "k": c})
			if y > top - 3 or x > 9: v.append({"x": x, "y": y, "z": 1, "k": c})
	return v

static func _glas(x: int, y: int, k: int) -> Color:
	var lucht := Color("#BCDDE8")
	var c := Color("#E9F7F9") if posmod(x - y, 17) in [3, 4, 5, 8] else (lucht if y > -6 else Color("#A9CBDB"))
	if k == 0: return c
	var wasem := Color("#F4F3F6")
	if k == 1: return wasem if Vector2(x, y + 2).length() < 6.0 + Ruis.punt(x, y, 3) * 5.0 else c
	if k == 5: return wasem if x < 5 - y / 3 - 9 else c
	var lijn := Color("#7FA6BE")
	# ogen
	if x in [-4, -3] and y >= 1 and y <= 4: return lijn
	if k == 4:
		if y == 2 and x >= 2 and x <= 5: return lijn
		if y == 3 and x in [2, 5]: return lijn
	elif x in [3, 4] and y >= 1 and y <= 4: return lijn
	if k >= 3:
		var d := Vector2(x, y + 0.5).length()
		if y < -2 and d > 4.9 and d < 6.6: return lijn
		if k == 4 and x >= 0 and x <= 3 and y <= -5 and y >= -9: return Palet.ROZE[2] if x != 1 else Palet.ROZE[3]
	return wasem

## Hobbelpaard, kijkt naar rechts. 0 staat, 1 voorover, 2 achterover, 3 hoog en blij, 4 ver voorover.
static func hobbelpaard(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var w: Array = Palet.WITHOUT
	for x in range(-15, 16):
		var y := roundi(x * x / 44.0)
		for z in [-5, 4]:
			Vorm.bx(v, x, y, z, 1, 2, 2, Palet.ROOD[2] if absi(x) < 13 else Palet.GEEL[2])
	for x in [-8, 7]: Vorm.bx(v, x, 2, -5, 2, 1, 11, Palet.ROOD[3])
	for x in [-1, 1]:
		for z in [-4, 3]: Vorm.tak(v, Vector3(x * 8, 3, z), Vector3(x * 5, 12, z * 0.7), 0.9, w[1])
	for q in v:
		if q["k"] == w[1] and q["y"] < 6: q["k"] = Palet.HOUT[4]
	var n := v.size()
	Vorm.ell(v, 0, 15, 0, 8.4, 4.6, 4.2, w[0], {"e": 2.6})
	Vorm.tak(v, Vector3(6, 16, 0), Vector3(10, 24, 0), 2.6, w[0])
	Vorm.ell(v, 12.4, 25, 0, 4.6, 3.2, 2.7, w[0], {"e": 2.5})
	for q in [[-5, 17, 3], [-3, 13, 4], [3, 14, 4], [5, 18, 3], [-7, 14, 2], [1, 12, 4]]:
		for i in range(n, v.size()):
			if Vector3(v[i]["x"] - q[0], v[i]["y"] - q[1], (v[i]["z"] - q[2]) * 0.7).length() < 1.7: v[i]["k"] = Palet.LILA[1]
	Vorm.ell(v, 15.6, 24, 0, 1.8, 2.2, 2.4, Palet.LILA[1], {"e": 2.6})        # grijslila, geen roze neus
	Vorm.bx(v, 15, 22, 2, 2, 1, 1, Palet.LILA[4])
	for z in [-3, 2]:
		Vorm.bx(v, 9, 28, z, 2, 3, 1, w[0])
		if k == 3: Vorm.bx(v, 12, 26, z if z < 0 else z + 1, 2, 1, 1, OOG)
		else: Vorm.bx(v, 12, 25, z if z < 0 else z + 1, 1, 2, 1, OOG)
	# manen, staart, zadel en teugel
	for i in 11:
		var q := Vector2(4.4, 18).lerp(Vector2(8.6, 29), i / 10.0)
		Vorm.bx(v, roundi(q.x) - 1, roundi(q.y), -1, 3, 1, 3, Palet.ROOD[1 if i % 2 else 2])
	Vorm.bx(v, 9, 28, -1, 3, 2, 3, Palet.ROOD[1])
	Vorm.tak(v, Vector3(-8, 17, 0), Vector3(-12, 13, 0), 1.2, Palet.ROOD[2])
	Vorm.tak(v, Vector3(-12, 13, 0), Vector3(-13, 8, 0), 0.9, Palet.ROOD[1])
	Vorm.ell(v, -0.5, 18.4, 0, 4.4, 2.0, 4.4, Palet.BLAUW[2], {"e": 3.0, "ymin": 17})
	Vorm.bx(v, -1, 11, 4, 2, 7, 1, Palet.BLAUW[3])
	Vorm.verf(v.slice(n), 9, 10, 22, 27, -3, 3, Palet.BLAUW[3])
	return _kantel(v, "xy", [0.0, -0.13, 0.15, 0.30, -0.24][k], Vector2(0, 22))

## Deurtje van de muizen in het lage muurtje (vlak x = 0). 0 dicht, 1 op een kier, 2 muis met een bontmuts, 3 muis met een poot voor haar mond.
static func muizendeur(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for y in 12:
		for z in range(-5, 6):
			var d := Vector2(z, maxf(0.0, y - 6)).length()
			if d > 5.3: continue
			if d > 4.0: Vorm.bx(v, 0, y, z, 2, 1, 1, Palet.HOUT[1])
			else: v.append({"x": 0, "y": y, "z": z, "k": Palet.LICHT_D if k > 1 else (DONKER if k else Palet.ROOD[2])})
	if k == 0:
		for y in range(0, 11):
			for z in range(-4, 5):
				if Vector2(z, maxf(0.0, y - 6)).length() > 4.0: continue
				v.append({"x": 1, "y": y, "z": z, "k": Palet.ROOD[2] if z % 3 else Palet.ROOD[3]})
		Vorm.bx(v, 2, 4, 2, 1, 1, 1, Palet.GEEL[1])
		Vorm.bx(v, 1, 6, -1, 1, 3, 3, Palet.HOUT[1])
		for q in [[7, 0], [7, -1], [7, 1], [6, 0], [8, 0]]: Vorm.bx(v, 1, q[0], q[1], 1, 1, 1, Palet.LICHT)
	else:
		# de deur draait naar buiten
		for y in range(0, 11):
			for x in range(1, 9 if k > 1 else 7):
				if Vector2(x - 4.5, maxf(0.0, y - 6)).length() > 4.6: continue
				v.append({"x": x, "y": y, "z": -6 if k > 1 else -4 + x / 3, "k": Palet.ROOD[2] if x % 3 else Palet.ROOD[3]})
	if k == 1:
		Vorm.ell(v, 0, 5, 1.5, 1.8, 2.4, 2.6, MUIS[0])
		Vorm.bx(v, 2, 4, 1, 1, 1, 2, Palet.ROZE[3])
	# lampje boven de deur en een matje
	Vorm.bx(v, 0, 13, 0, 3, 1, 1, Palet.STEEN[5])
	Vorm.bx(v, 1, 12, 0, 2, 1, 1, Palet.LICHT_D)
	Vorm.bx(v, 2, 0, -3, 3, 1, 7, Palet.MINT[3])
	if k < 2: return v
	return _stapel([Art.bak(v), _muis(k == 3)])

## De muis in haar nachthemd, van voren. sst = een poot voor haar mond en de ogen half dicht.
static func _muis(sst: bool) -> Art.Plaat:
	var img := _doek(27, 30)
	const X := 12
	_ov(img, X, 24, 6.6, 5.4, Palet.BLAUW[2])
	_ov(img, X + 1, 23, 5.0, 4.0, Palet.BLAUW[1])
	for s in [-1, 1]:
		_ov(img, X + s * 7, 8, 3.8, 3.8, MUIS[1])
		_ov(img, X + s * 7, 8.6, 2.2, 2.2, Palet.ROZE[1])
	_ov(img, X, 14, 7.6, 6.4, MUIS[1])
	_ov(img, X + 0.8, 13.2, 6.6, 5.4, MUIS[0])
	# een bontmuts: de kap, de klep, en een flap onder elk oor
	_ov(img, X, 8.4, 6.6, 5.0, Palet.BLAUW[3])
	_ov(img, X + 1, 7.4, 4.6, 3.4, Palet.BLAUW[2])
	for x in range(-7, 8): for y in 3: _px(img, X + x, 9 + y, Bontmuts.BONT[2 if posmod(x + y, 4) == 0 else (0 if y == 0 else 1)])
	for s in [-1, 1]:
		_ov(img, X + s * 7.4, 14.6, 1.8, 3.8, Bontmuts.BONT[1])
		for y in 3: _px(img, X + s * 7, 18 + y, Palet.BLAUW[3])
	for s in [-4, 3]:
		if sst:
			for i in 3: _px(img, X + s - 1 + i, 14, OOG)
		else:
			for i in 2:
				for j in 3: _px(img, X + s + i, 13 + j, OOG)
			_px(img, X + s + 1, 13, Palet.WITHOUT[0])
	for i in 2: _px(img, X - 1 + i, 16, Palet.ROZE[3])
	_px(img, X - 6, 17, Palet.ROZE[1])
	_px(img, X + 6, 17, Palet.ROZE[1])
	if sst:
		_ov(img, X, 20, 1.6, 2.6, MUIS[0])
		_px(img, X, 17, MUIS[0])
	else:
		for i in 2: _px(img, X - 1 + i, 18, OOG)
		for s in [-1, 1]: _ov(img, X + s * 4, 23, 1.6, 1.4, MUIS[0])
	return Art.Plaat.new(_omlijn(img), -11, -26)

## Waslijntje van de muizen, tussen twee spijkers op het muurtje (vlak x = 0, loopt langs z). beeld 0..2: de sokjes wiegen.
static func sokkenlijn(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for z in 21: Vorm.bx(v, 1, 9 - roundi(sin(PI * z / 20.0) * 1.6), z, 1, 1, 1, Palet.WITHOUT[1])
	var nr := 0
	for q in [[2, Palet.GEEL[2]], [7, Palet.ROZE[2]], [12, Palet.BLAUW[1]], [16, Palet.MINT[2]]]:
		var w: int = [0, 1, 0, -1][(k + nr) % 4]
		nr += 1
		Vorm.bx(v, 1, 5, q[0], 1, 3, 2, q[1])
		Vorm.bx(v, 1, 2, q[0] + w, 1, 3, 2, q[1])
		Vorm.bx(v, 1, 2, q[0] + w + 2, 1, 2, 1, q[1])
		Vorm.bx(v, 1, 7, q[0], 1, 1, 2, Palet.WITHOUT[0])
	return v



## Opgerold tapijt, staat rechtop. hoog, rij.
static func tapijtrol(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("hoog", 30)
	var r: Array = p.get("rij", Palet.ROOD)
	for y in h:
		for x in range(-6, 7):
			for z in range(-6, 7):
				var d := Vector2(x, z).length()
				if d > 6.3 or (d < 5.0 and y < h - 1): continue
				var c: Color = r[2]
				if y == h - 1: c = r[3] if fposmod(d + Vector2(x, z).angle() / TAU * 2.2, 2.2) < 1.0 else r[1]
				elif y in [h - 3, h - 9, 3]: c = Palet.GEEL[1]
				elif posmod(y + int(Vector2(x, z).angle() * 5.0), 6) < 2: c = r[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for y in [h - 13, h - 14]: 
		for q in v:
			if q["y"] == y: q["k"] = Palet.HOUT[1]
	return v

## Het briefje aan de paal, met een spijkertje (vlak x = 0).
static func zolderbrief(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 11, 8, Palet.PLEISTER[0])
	for q in [[8, 1, 5], [6, 1, 6], [4, 1, 5], [2, 1, 3]]: Vorm.verf(v, 0, 0, q[0], q[0], q[1], q[1] + q[2] - 1, Palet.LILA[4])
	Vorm.verf(v, 0, 0, 0, 0, 0, 1, Palet.PLEISTER[3])
	Vorm.bx(v, 1, 10, 3, 1, 1, 2, Palet.ROOD[2])
	return v

# ------------------------------------------------------------------ tekeningen

const SOK := [Color("#EF937F"), Color("#FBD673"), Color("#9DD5BF"), Color("#8DBCE4")]

## Een spin die sokken breit, aan een draad. 0..3 hangt en breit, 4 kijkt op, 5 zakt, 6 en 7 zwaait met een sok.
static func spin(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const B := 37
	var draad: int = int(p.get("draad", 26)) + [0, 0, 0, 0, -2, 7, 14, 14][k]
	var h := draad + 34
	var img := _doek(B, h)
	var zwaai: int = [0, 1, 0, -1, 0, 0, 0, 0][k]
	var cx := 18 + zwaai
	var cy := draad + 9
	var l: Array = Palet.LILA
	# poten met sokjes
	for s in [-1, 1]:
		for i in 4:
			var a := Vector2(cx + s * 5, cy - 3 + i * 2.4)
			var knie := Vector2(cx + s * [10, 13, 13, 9][i], cy + [-8, -5, 0, 5][i])
			var voet := knie + Vector2(s * [3, 2, 1, -1][i], [6, 6, 6, 5][i])
			if k >= 6 and s == 1 and i == 0:
				knie = Vector2(cx + 10, cy - 6)
				voet = Vector2(cx + (14 if k == 6 else 9), cy - 14)
			_lijn(img, a, knie, l[2])
			_lijn(img, knie, voet, l[2])
			var c: Color = SOK[(i + (2 if s > 0 else 0)) % 4]
			for j in 4:
				var q := voet.lerp(knie, j / 6.0).round()
				_px(img, int(q.x), int(q.y), c if j != 3 else Palet.WITHOUT[0])
				_px(img, int(q.x) + 1, int(q.y), c if j != 3 else Palet.WITHOUT[0])
	# lijf
	_ov(img, cx, cy, 7.4, 6.8, l[4])
	_ov(img, cx + 0.8, cy - 0.8, 6.4, 5.8, l[3])
	_ov(img, cx + 2.6, cy - 3.0, 2.6, 1.6, l[2])
	# mutsje
	_ov(img, cx, cy - 6.0, 5.6, 4.4, Palet.BLAUW[3])
	_ov(img, cx + 1, cy - 7.4, 3.6, 2.4, Palet.BLAUW[2])
	for x in range(-6, 7): for y in 2: _px(img, cx + x, cy - 6 + y, Bontmuts.BONT[2 if posmod(x + y, 4) == 0 else 1])
	for s in [-1, 1]:
		_ov(img, cx + s * 7, cy - 1.6, 1.4, 3.4, Bontmuts.BONT[1])
		for y in 2: _px(img, cx + s * 7, cy + 2 + y, Palet.BLAUW[3])
	# gezicht
	for s in [-3, 3]:
		if k == 7:
			_lijn(img, Vector2(cx + s - 2, cy), Vector2(cx + s, cy - 1), OOG)
			_lijn(img, Vector2(cx + s, cy - 1), Vector2(cx + s + 2, cy), OOG)
			continue
		_ov(img, cx + s, cy - 0.5, 2.4, 2.6, Palet.WITHOUT[0])
		var oy := cy + (0 if k < 4 else (-2 if k == 4 else -1))
		_px(img, cx + s, oy, OOG)
		_px(img, cx + s, oy + 1, OOG)
		_px(img, cx + s + 1, oy, OOG)
		_px(img, cx + s + 1, oy + 1, OOG)
	for q in [[-2, 3], [-1, 4], [0, 4], [1, 4], [2, 3]]: _px(img, cx + q[0], cy + q[1], OOG)
	if k > 4: _px(img, cx, cy + 5, Palet.ROZE[2])
	# het breiwerk: twee pennen en een sok in wording
	if k < 6:
		var w := k % 2
		_lijn(img, Vector2(cx - 7, cy + 8 + w), Vector2(cx + 3, cy + 11), Palet.GEEL[1])
		_lijn(img, Vector2(cx + 7, cy + 9 - w), Vector2(cx - 3, cy + 11), Palet.GEEL[1])
		for y in 9:
			for x in range(-2, 3 if y < 6 else 5): _px(img, cx + x, cy + 11 + y, Palet.HERFST[2] if y / 2 % 2 else Palet.WITHOUT[0])
	else:
		var hx: int = cx + (14 if k == 6 else 9)
		for y in 8:
			for x in range(-1, 3 if y < 5 else 5): _px(img, hx + x, cy - 22 + y, Palet.HERFST[2] if y / 2 % 2 else Palet.WITHOUT[0])
	img = _omlijn(img)
	for y in range(0, cy - 10): _px(img, 18 + roundi(float(y) / (cy - 10) * zwaai), y, Palet.LILA[1])
	return Art.Plaat.new(img, -18, 0)

## Wat er achter het raam gebeurt, ten opzichte van het midden van het raam en netjes achter de roeden. 0 niets, 1 en 2 een duif komt aan,
## 3 kijkt naar binnen, 4 met zijn neus plat op het glas, 5 glijdt naar beneden, 6 alleen de afdruk.
static func duif(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k == 0: return Teken.vel(["."], {}, 0, 0)
	var r: float = p.get("straal", 16.0)
	var n := int(r) * 4 + 8
	var img := _doek(n, n)
	var m := n / 2
	var g: Array = Palet.STEEN
	match k:
		1, 2:
			var cx := m + (18 if k == 1 else 8)
			var cy := m - (12 if k == 1 else 2)
			_ov(img, cx + 3, cy, 7, 4, g[3])
			_ov(img, cx - 4, cy - 3, 3.4, 3, g[4])
			_ov(img, cx + 11, cy + 1, 4, 1.6, g[4])
			if k == 1: _ov(img, cx + 3, cy - 7, 2.6, 6, g[1])
			else: _ov(img, cx + 3, cy + 5, 2.6, 5, g[3])
			_px(img, cx - 5, cy - 4, OOG)
			_px(img, cx - 8, cy - 2, Palet.HERFST[2])
			_px(img, cx - 9, cy - 2, Palet.HERFST[2])
		3, 4, 5:
			var cy: int = m + [3, 1, 9][k - 3]
			var w := 9 if k == 3 else 11
			if k > 3:
				for s in [-1, 1]:
					_ov(img, m + s * 13, cy + 3, 5, 7, g[4])
					for i in 3: _ov(img, m + s * (13 + i * 2), cy - 3 + i * 4, 3, 1.6, g[2])
			_ov(img, m, cy + 11, w + 1, 10, g[3])
			_ov(img, m, cy + 7, w - 2, 4, Palet.MINT[3])
			_ov(img, m, cy + 5, w - 3, 3, Palet.LILA[2])
			_ov(img, m, cy, w - 2, 7, g[3])
			_ov(img, m + 1, cy - 3, w - 5, 3, g[2])
			for s in [-1, 1]:
				_ov(img, m + s * 4, cy - 1, 2.6, 2.6, Palet.WITHOUT[0])
				_ov(img, m + s * (4 if k == 3 else 3), cy - 1 + (1 if k == 5 else 0), 1.0, 1.0, OOG)
			if k == 3: _ov(img, m, cy + 3, 1.6, 2.4, Palet.HERFST[2])
			else:
				_ov(img, m, cy + 3, 5, 2.2, Palet.HERFST[1])
				_lijn(img, Vector2(m - 4, cy + 3), Vector2(m + 4, cy + 3), Palet.HERFST[3])
		6:
			_ov(img, m, m + 4, 6, 7, Color("#F4F8FC"))
			_ov(img, m, m + 4, 4.6, 5.6, Color(0, 0, 0, 0))
			_ov(img, m, m + 6, 3, 1.4, Color("#F4F8FC"))
	img = _omlijn(img) if k < 6 else img
	for y in n:
		for x in n:
			var a := (x - m) / 2.0
			var h := (a - (y - m)) / 2.0
			var binnen := Vector2(a, h).length() < r - 0.3 and Vector2(a - 3.0, h - 3.0).length() < r - 0.3
			if not binnen or (a >= 0.0 and a < 1.0) or (h >= 0.0 and h < 1.0): img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, -m, -m)

## Stofjes die in het zonlicht zweven, 8 beeldjes: ze komen op, drijven een eindje en doven uit.
static func stof(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var zaad: int = p.get("zaad", 1)
	const B := 54
	const H := 44
	var img := _doek(B, H)
	for i in 12:
		var fase := (k + Ruis.heel(i, 3, zaad)) % 8
		if fase > 5: continue
		var x: int = 4 + Ruis.heel(i, 1, zaad) % (B - 10) + fase / 2 * (1 if i % 2 else -1)
		var y: int = 3 + Ruis.heel(i, 2, zaad) % (H - 8) + fase / 2
		var t: float = [0.35, 0.7, 1.0, 1.0, 0.7, 0.35][fase]
		_px(img, x, y, Color(Palet.GEEL[0], t))
		if i % 3 == 0 and fase in [2, 3]:
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _px(img, x + d.x, y + d.y, Color(Palet.GEEL[0], 0.4))
	return Art.Plaat.new(img, -B / 2, -H / 2)
