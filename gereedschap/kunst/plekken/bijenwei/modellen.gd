# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de bijenwei: het bijendorp, de oude appelboom met schommel, de korf, het kraampje en alles van de klikgrapjes.
## `beeld` kiest het bewegingsplaatje. Wat fijner moet dan een voxel wordt op een Doek getekend: voxels en losse pixels samen.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Helm := preload("res://kern/mol_helm.gd")
const Ruis := preload("res://kern/ruis.gd")

const INKT := Color("#5B4A55")
const OOG := Color("#4A3F47")
const HONING := [Color("#FFE6A4"), Color("#FBD673"), Color("#F2BC58"), Color("#E09F48"), Color("#C07F42")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["koor", "zwerm", "bijtje", "rook", "mol", "vlinder"]

static func tabel() -> Dictionary:
	return {"huisje": huisje, "toren": toren, "deurtje": deurtje, "koor": koor, "was": was, "stapelmuur": stapelmuur, "oude_korf": oude_korf,
		"zwerm": zwerm, "bijtje": bijtje, "oude_boom": oude_boom, "schommel": schommel, "valappel": valappel, "kraam": kraam, "vat": vat, "rook": rook,
		"bijenbord": bijenbord, "platte_stronk": platte_stronk, "mol": mol, "vlinder": vlinder, "wei_voor": wei_voor,
		"korf_vorm": korf_voxels, "bord_vorm": bord_vorm}

# ------------------------------------------------------------------ een doek: voxels en pixels door elkaar

class Doek:
	var img := Image.create_empty(220, 220, false, Image.FORMAT_RGBA8)
	const O := Vector2i(110, 150)

	static func px(p: Vector3) -> Vector2:
		return Vector2((p.x - p.z) * 2.0, p.x + p.z - p.y * 2.0)

	func voxels(v: Array) -> void:
		var q := Art.bak(v)
		if q != null: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), O + Vector2i(q.dx, q.dy))

	func plak(q: Art.Plaat, x: int, y: int) -> void:
		img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), O + Vector2i(x + q.dx, y + q.dy))

	func stip(x: int, y: int, k: Color) -> void:
		img.set_pixel(clampi(O.x + x, 0, 219), clampi(O.y + y, 0, 219), k)

	## Een touw van 2 pixels breed met een donkere rand.
	func lijn(a: Vector3, b: Vector3, k: Color, rand: Color) -> void:
		var p := px(a)
		var q := px(b)
		var n := int(maxf(absf(q.x - p.x), absf(q.y - p.y))) + 1
		var steil := absf(q.y - p.y) > absf(q.x - p.x)
		for ronde in 2:
			for i in n + 1:
				var r := Vector2i(p.lerp(q, float(i) / n).round())
				for d in ([-1, 2] if ronde == 0 else [0, 1]):
					if steil: stip(r.x + d, r.y, rand if ronde == 0 else k)
					else: stip(r.x, r.y + d, rand if ronde == 0 else k)

	## Letters als pixels; `schuin` 0 = recht, 1 = plat op een +z-vlak (loopt naar rechtsonder), -1 = op een +x-vlak.
	func vel(rijen: Array, x: int, y: int, schuin := 0, eigen := {}) -> void:
		for j in rijen.size():
			var r: String = rijen[j]
			for i in r.length():
				if r[i] == "." or r[i] == " ": continue
				stip(x + i, y + j + schuin * (i >> 1), eigen.get(r[i], Palet.LETTERS.get(r[i], Color.MAGENTA)))

	func af() -> Art.Plaat:
		var r := img.get_used_rect()
		if r.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
		return Art.Plaat.new(img.get_region(r), r.position.x - O.x, r.position.y - O.y)

# ------------------------------------------------------------------ bijen

const BIJ_OP := ["...", "...ww.ww..", "..wccwccw.", "...wcwcw..", "..yKyyKyy.", ".yyKyyKykl", "KyyKyyKyky", ".yyKyyKyy.", "..yKyyK..."]
const BIJ_NEER := ["...", "..........", "..........", ".wwww.....", "wccccwKyy.", ".wwwwwKykl", "KyyKyyKyky", ".yyKyyKyy.", "..yKyyK..."]
const BIJ_KL := {"y": Color("#FBD673"), "l": Color("#FFE9A0"), "c": Color("#C2E9EE")}

## Een pixelbij met een randje; `om` = kijkt naar links. Het midden ligt op (0, 0).
static func _pixelbij(op: bool, om: bool) -> Art.Plaat:
	var rij: Array = BIJ_OP if op else BIJ_NEER
	var img := Image.create_empty(12, 11, false, Image.FORMAT_RGBA8)
	for y in rij.size():
		for x in rij[y].length():
			if rij[y][x] != ".": img.set_pixel(10 - x if om else 1 + x, 1 + y, BIJ_KL.get(rij[y][x], Palet.LETTERS[rij[y][x]]))
	_rand(img)
	return Art.Plaat.new(img, -6, -6)

## Een bij van voxels die naar rechts (+x) kijkt, het midden van het lijf op (x, y, z).
## o: streep (true), oog ("open" "dicht" "groot" "draai"), vleugel (0 omhoog, 1 opzij), dik (1.0), muts (Color), mond (false)
static func _bij(v: Array, x: float, y: float, z: float, o := {}) -> void:
	var d: float = o.get("dik", 1.0)
	var n := v.size()
	for zz in [-1, 1]:
		if o.get("vleugel", 0) == 0: Vorm.ell(v, x - 1, y + 4.0 * d, z + zz * 2.4 * d, 1.7 * d, 2.6 * d, 0.8, Palet.WATER[0], {"e": 2.2})
		else: Vorm.ell(v, x - 1, y + 2.4 * d, z + zz * 4.4 * d, 1.7 * d, 0.8, 2.4 * d, Palet.WATER[0], {"e": 2.2})
	n = v.size()
	Vorm.ell(v, x, y, z, 3.9 * d, 2.9 * d, 2.9 * d, HONING[1], {"e": 2.4})
	if o.get("streep", true):
		for i in range(n, v.size()):
			if posmod(int(v[i]["x"]) - roundi(x) + 1, 4) < 2 and v[i]["x"] < x + 2 * d: v[i]["k"] = INKT
	else:
		for i in range(n, v.size()): v[i]["k"] = Palet.PLEISTER[1] if v[i]["y"] > y - 1 else Palet.ROZE[0]
	var k := v.size()
	Vorm.ell(v, x + 3.6 * d, y + 1.2 * d, z, 2.3 * d, 2.3 * d, 2.4 * d, HONING[1], {"e": 2.7})
	for zz in [-1, 1]:
		Vorm.bx(v, x + 4 * d, y + 3 * d + 0.5, z + zz * (1 if d < 1.2 else 2), 1, 2, 1, INKT)
		var oy := roundi(y + 1.2 * d)
		var oz: int = roundi(z) + zz * (1 if d < 1.0 else 2)
		var bin: int = oz - zz if d >= 1.2 else oz        # een grote bij heeft ogen van twee breed
		match o.get("oog", "open"):
			"open": Vorm.oog(v, oy, oz, 2, OOG, k)
			"dicht":
				for q in [oz, bin]: Vorm.oog(v, oy, q, 1, INKT, k)
			"groot":
				for q in [oz, bin]: Vorm.oog(v, oy, q, 3 if d >= 1.2 else 2, Palet.WITHOUT[0], k)
				Vorm.oog(v, oy + 1, bin, 1, OOG, k)
			"draai":
				for q in [oz, bin]: Vorm.oog(v, oy, q, 3, Palet.WITHOUT[0], k)
				Vorm.oog(v, oy + (0 if zz < 0 else 2), oz if zz < 0 else bin, 1, OOG, k)
	if o.get("mond", false):
		for q in ([0, 1] if d >= 1.2 else [0]): Vorm.oog(v, roundi(y - 0.5 * d), roundi(z) - q, 2 if o.get("gaap", false) else 1, Palet.ROOD[3], k)
	if o.has("muts"):
		var m: Color = o["muts"]
		Vorm.cil(v, x + 3.4 * d, roundi(y + 3 * d), z, 2.2 * d, 1, Palet.WITHOUT[0])
		Vorm.cil(v, x + 3.2 * d, roundi(y + 3 * d) + 1, z, 1.9 * d, 2, m)
		Vorm.bx(v, x + 2.4 * d, roundi(y + 3 * d) + 3, z - 1, 2, 1, 3, m)
		Vorm.bx(v, x + 2.4 * d, roundi(y + 3 * d) + 3, z + 2, 1, 1, 2, m)
		Vorm.bx(v, x + 2.4 * d, roundi(y + 3 * d) + 2, z + 4, 2, 1, 1, Palet.WITHOUT[0])

## Een bijtje op een baan. baan = [[px, py], ...] rond, n = aantal beeldjes. Staat het even stil, geef het punt dan twee keer.
static func bijtje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var baan: Array = p.get("baan", [[0, 0]])
	var n: int = p.get("n", 12)
	var t := float(k) / n * baan.size()
	var a := _op_baan(baan, t)
	var na := _op_baan(baan, t + 0.12)
	var q := _pixelbij(k % 2 == 0, na.x < a.x - 0.2) if p.get("wie", "bij") == "bij" else vlinder({"beeld": k % 2})
	return Art.Plaat.new(q.img, roundi(a.x) + q.dx, roundi(a.y) + q.dy)

static func _op_baan(baan: Array, t: float) -> Vector2:
	var n := baan.size()
	var i := floori(t)
	var u := t - i
	var q: Array = []
	for j in 4:
		var w: Array = baan[posmod(i + j - 1, n)]
		q.append(Vector2(w[0], w[1]))
	return (q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], u)

## De zwerm. bij "korf": een kluwen voor het bordje. bij "stronk": op een bos bloemen; `naar` = [px, py] hoe ver dat weg is.
static func zwerm(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var stronk: bool = p.get("bij", "korf") == "stronk"
	var d := Doek.new()
	if stronk: d.voxels(_bos_bloemen())
	var n := 10 if not stronk else 7
	var hart := Vector2(0, 0) if not stronk else Vector2(0, -26)
	for i in n:
		var h := TAU * Ruis.punt(i, 1, 7)
		var los := i % 3 == 0
		var ver := (0.30 + 0.62 * sqrt(Ruis.punt(i, 2, 7))) if not los else 1.45
		if stronk:
			h = TAU * (i + 0.3) / n
			ver = 1.5 if i != 3 else 0.2
		var c := hart + Vector2(cos(h) * 13.0, sin(h) * 11.0) * ver
		var s := 1 if i % 2 else -1
		var fase := TAU * (float(k) / 8.0 * s + Ruis.punt(i, 3, 7))
		var r := Vector2(4.5, 3.0) if not los else Vector2(9.0, 6.0)
		var q := c + Vector2(cos(fase) * r.x, sin(fase) * r.y)
		d.plak(_pixelbij((k + i) % 2 == 0, -sin(fase) * s < 0.0), roundi(q.x), roundi(q.y))
	var uit := d.af()
	var naar: Array = p.get("naar", [0, 0])
	return Art.Plaat.new(uit.img, uit.dx + naar[0], uit.dy + naar[1])

static func _bos_bloemen() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.8, 5, Palet.BLAUW[2])
	Vorm.cil(v, 0, 5, 0, 3.2, 1, Palet.BLAUW[1])
	var kl := [Palet.ROZE[2], Palet.WITHOUT[0], Palet.LILA[2], Palet.ROOD[1], Palet.GEEL[2], Palet.ROZE[1]]
	for i in 6:
		var h := TAU * (i + 0.25) / 6.0
		var r := 5.2 if i % 2 else 4.2
		var a := Vector3(roundi(cos(h) * r), 12 + (i * 5) % 6, roundi(sin(h) * r))
		Vorm.tak(v, Vector3(0, 5, 0), a, 0.0, Palet.GRAS[4])
		Vorm.bx(v, a.x + 1, a.y - 3, a.z, 2, 1, 1, Palet.GRAS[3])
		Vorm.ell(v, a.x, a.y, a.z, 2.0, 1.4, 2.0, kl[i], {"e": 2.0})
		Vorm.bx(v, a.x + 1, a.y + 1, a.z + 1, 1, 1, 1, Palet.GEEL[1 if i != 4 else 4])
		Vorm.bx(v, a.x, a.y + 1, a.z, 1, 1, 1, Palet.GEEL[1 if i != 4 else 4])
	return v

# ------------------------------------------------------------------ het bijendorp

## Vier pootjes en een kist van `h` hoog, 10 x 10.
static func _kist(v: Array, y: int, h: int, rij: Array, half := 5) -> void:
	Vorm.bx(v, -half, y, -half, half * 2, h, half * 2, rij[1])
	Vorm.verf(v, -half, half, y, y, -half, half, rij[3])
	for zz in [-half, half - 1]: Vorm.verf(v, half - 1, half - 1, y + 1, y + h, zz, zz, Palet.WITHOUT[0])
	Vorm.verf(v, -half, -half, y + 1, y + h, half - 1, half - 1, Palet.WITHOUT[0])

## Een huisje met een puntdak. rij (kleur), dak (rij), licht (true: 's avonds brandt er licht), schoorsteen.
static func huisje(p := {}) -> Array:
	var v: Array = []
	var rij: Array = p.get("rij", Palet.ROZE)
	var dak: Array = p.get("dak", Palet.LILA)
	for q in [[-5, -5], [3, -5], [-5, 3], [3, 3]]: Vorm.bx(v, q[0], -3, q[1], 2, 6, 2, Palet.HOUT[4])
	_kist(v, 3, 11, rij)
	Vorm.bx(v, 5, 3, -4, 3, 1, 8, Palet.HOUT[1])
	# het puntdak: de nok loopt langs x, de gevel kijkt naar ons toe
	for j in 8:
		for z in range(-7 + j, 7 - j):
			if z < -7 + j + 2 or z >= 7 - j - 2: Vorm.bx(v, -7, 13 + j, z, 14, 1, 1, dak[2 if j % 3 else 3])
			else: Vorm.bx(v, -5, 13 + j, z, 10, 1, 1, rij[1])
	Vorm.bx(v, -7, 20, -1, 14, 1, 2, dak[1])
	# een rond raampje in de gevel
	var ruit: Color = Palet.LICHT if p.get("licht", false) else Palet.BLAUW[1]
	Vorm.verf(v, 4, 4, 14, 17, -2, 1, Palet.WITHOUT[0])
	Vorm.verf(v, 4, 4, 15, 16, -1, 0, ruit)
	if p.get("schoorsteen", false):
		Vorm.bx(v, -3, 15, 3, 3, 7, 3, Palet.BAKSTEEN[1])
		Vorm.bx(v, -4, 22, 2, 5, 1, 5, Palet.BAKSTEEN[0])
	# en een vierkant raampje opzij
	Vorm.verf(v, -3, 2, 6, 11, 4, 4, Palet.WITHOUT[0])
	Vorm.verf(v, -2, 1, 7, 10, 4, 4, ruit)
	Vorm.verf(v, -2, 1, 7, 10, 4, 4, ruit)
	_deur(v, 0)
	return v

static func _deur(v: Array, k: int) -> void:
	# de opening zit in het voorste vlak; een open deur klapt naar buiten
	Vorm.bx(v, 4, 4, -2, 1, 7, 4, Palet.HOUT[3] if k == 0 else Color("#6B5560"))
	Vorm.bx(v, 4, 11, -1, 1, 1, 2, Palet.HOUT[3] if k == 0 else Color("#6B5560"))
	if k == 0: Vorm.bx(v, 4, 7, -1, 1, 1, 1, Palet.GEEL[1])
	else: Vorm.bx(v, 5, 4, -3, [0, 2, 4, 4, 4][k], 7, 1, Palet.HOUT[2])

## De deur van het huisje, los eroverheen. 0 dicht, 1 kier, 2 bij met slaapmuts, 3 gaapt, 4 boos kijkend.
static func deurtje(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_deur(v, k)
	if k == 0: return v.filter(func(q): return q["x"] == 4)
	if k > 1:
		_bij(v, 3.0 if k < 4 else 4.5, 6.5, 0, {"dik": 1.0, "oog": ["", "", "dicht", "dicht", "groot"][k], "muts": Palet.BLAUW[2], "mond": k == 3, "gaap": k == 3, "vleugel": 1})
		v = v.filter(func(q): return q["x"] >= 4)
	return v

const LAAG := 9          ## een verdieping van de toren
const TOREN_Y := 3

## De bijentoren: drie kisten op elkaar, elk een eigen kleur, en een honinglepel op het dak.
static func toren(p := {}) -> Array:
	var v: Array = []
	for q in [[-5, -5], [3, -5], [-5, 3], [3, 3]]: Vorm.bx(v, q[0], -3, q[1], 2, 6, 2, Palet.HOUT[4])
	var rijen := [Palet.MINT, Palet.GEEL, Palet.BLAUW]
	for i in 3: _kist(v, TOREN_Y + i * LAAG, LAAG, rijen[i])
	Vorm.bx(v, 5, TOREN_Y, -4, 3, 1, 8, Palet.HOUT[1])
	var y := TOREN_Y + 3 * LAAG
	Vorm.bx(v, -7, y, -7, 14, 1, 14, Palet.DAKPAN[3])
	for j in 6: Vorm.bx(v, -6 + j, y + 1 + j, -6 + j, 12 - 2 * j, 1, 12 - 2 * j, Palet.DAKPAN[2 if j % 2 == 0 else 1])
	# de honinglepel
	Vorm.bx(v, 0, y + 6, 0, 1, 4, 1, Palet.HOUT[2])
	for j in 5: Vorm.cil(v, 0, y + 9 + j, 0, 1.0 if j % 2 else (2.0 if j == 2 else 1.6), 1, HONING[2 if j % 2 else 1])
	for i in 3:
		Vorm.verf(v, -2, 2, TOREN_Y + i * LAAG + 3, TOREN_Y + i * LAAG + 6, 4, 4, Palet.WITHOUT[0])
		Vorm.verf(v, -1, 1, TOREN_Y + i * LAAG + 3, TOREN_Y + i * LAAG + 5, 4, 4, Palet.LICHT if p.get("licht", false) else Palet.BLAUW[1])
	return v

## De drie luiken van de toren. beeld 0 dicht, 1 onderste open, 2 twee open, 3 alle drie, 4 en 5 zingen om de beurt.
static func koor(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for i in 3:
		var y := TOREN_Y + i * LAAG + 3
		var open := k > i
		var rij: Array = [Palet.LILA, Palet.DAKPAN, Palet.ROZE][i]
		if not open:
			Vorm.bx(v, 4, y, -3, 1, 4, 6, rij[2])
			Vorm.verf(v, 4, 4, y, y + 3, -1, -1, rij[3])
			Vorm.verf(v, 4, 4, y, y + 3, 0, 0, rij[1])
			continue
		Vorm.bx(v, 4, y, -2, 1, 4, 4, Color("#6B5560"))
		for z in [-5, 2]: Vorm.bx(v, 5, y, z, 1, 4, 3, rij[2])
		var hoog := 1 if k >= 4 and (i + k) % 2 == 0 else 0
		var kop: Array = []
		Vorm.ell(kop, 5.0, y + 1.6 + hoog, -0.5, 2.0, 2.1, 2.2, HONING[1], {"e": 2.8})
		for z in [-2, 1]:
			Vorm.oog(kop, y + 2 + hoog, z, 1, OOG)
			Vorm.bx(kop, 5, y + 4 + hoog, z, 1, 1, 1, INKT)
		if hoog or k == 3: Vorm.oog(kop, y + hoog, 0, 1, Palet.ROOD[3])
		if hoog: Vorm.oog(kop, y + hoog, -1, 1, Palet.ROOD[3])
		v.append_array(kop.filter(func(q): return q["x"] >= 4))
	return v

static func _truitje(v: Array, x: int, y: int, z: int) -> void:
	# hangt aan de lijn, plat naar +x: strepen, en twee mouwtjes
	for j in 8: Vorm.bx(v, x, y - 1 - j, z, 1, 1, 5, INKT if j % 3 == 2 else HONING[1 if j else 0])
	for zz in [z - 1, z + 5]:
		Vorm.bx(v, x, y - 4, zz, 1, 3, 1, HONING[1])
		Vorm.verf(v, x, x, y - 4, y - 4, zz, zz, INKT)
	for zz in [z, z + 4]: Vorm.bx(v, x + 1, y - 1, zz, 1, 2, 1, Palet.HOUT[1])

## De waslijn tussen twee huisjes, met gestreepte truitjes. 0 hangt, 1 een bij zonder trui komt aan, 2 trekt hem aan, 3 en 4 trots.
static func was(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new()
	var h := 14
	d.lijn(Vector3(2, h + 1, -10), Vector3(0, h, 0), Palet.WITHOUT[0], Palet.HOUT[4])
	d.lijn(Vector3(0, h, 0), Vector3(-2, h + 1, 10), Palet.WITHOUT[0], Palet.HOUT[4])
	var v: Array = []
	_truitje(v, -1, h, 2)
	if k < 2: _truitje(v, 1, h, -7)
	d.voxels(v)
	v = []
	if k == 1: _bij(v, 7, h - 4, -4, {"dik": 1.15, "streep": false, "oog": "groot", "vleugel": 1})
	if k == 2:
		_bij(v, 5, h - 4, -4, {"dik": 1.15, "streep": false, "oog": "dicht", "vleugel": 1})
		for q in v: if q["x"] >= 4 and q["x"] <= 6 and absi(int(q["z"]) + 4) < 5 and q["k"] != Palet.WATER[0]: q["k"] = INKT if q["x"] == 5 else HONING[1]
	if k >= 3: _bij(v, 7, h - (3 if k == 3 else 1), -4, {"dik": 1.15, "oog": "open", "vleugel": 0 if k == 3 else 1, "mond": true})
	if not v.is_empty(): d.voxels(v)
	return d.af()

# ------------------------------------------------------------------ steen en stro

## Stapelmuurtje van platte stenen, langs z. lang, hoog, zaad.
static func stapelmuur(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 44)
	var hoog: int = p.get("hoog", 8)
	var diep: int = p.get("diep", 5)
	var zaad: int = p.get("zaad", 1)
	_stenen(v, -diep / 2, -lang / 2, diep, lang, hoog, zaad)
	return v

static func _stenen(v: Array, x0: int, z0: int, diep: int, lang: int, hoog: int, zaad: int) -> void:
	var y := 0
	var laag := 0
	while y < hoog:
		var dik := 2 + Ruis.heel(laag, 1, zaad) % 2
		var a := -(Ruis.heel(laag, 2, zaad) % 5)
		var nr := 0
		while a < lang:
			var l := 4 + Ruis.heel(nr, laag * 7 + 3, zaad) % 5
			var t := Ruis.heel(nr, laag * 7 + 4, zaad)
			var rij: Array = Palet.ROTS if t % 5 else Palet.STEEN
			var k: Color = rij[1 + t % 3 / 1 - int(t % 3 == 2)]
			var uit := int(t >> 4 & 3 == 0)
			var top := y + dik >= hoog
			var extra := (int((t >> 6 & 1) == 0)) if top else 0
			for zz in range(maxi(0, a), mini(lang, a + l)):
				for yy in dik + extra:
					var voeg: bool = zz == a + l - 1 or (yy == 0 and y > 0)
					for xx in diep + (0 if voeg else uit):
						if xx > 0 and xx < diep - 2 and not top and zz > 0 and zz < lang - 1: continue
						var c: Color = Palet.ROTS[4] if voeg and not (top and yy > 0) else k
						if top and yy == dik + extra - 1 and Ruis.vlek(xx + zz, zz, 5.0, zaad + 3) > 0.60: c = Palet.MOS[1 + (zz + xx) % 2]
						v.append({"x": x0 + xx, "y": y + yy, "z": z0 + zz, "k": c})
			a += l
			nr += 1
		y += dik
		laag += 1

const KORF_Y := 12

## De oude korf op het eind van de muur, met een houten bordje ervoor waar iets op geschreven staat.
static func oude_korf(_p := {}) -> Art.Plaat:
	var d := Doek.new()
	d.voxels(korf_voxels())
	# de regels op het bordje
	for r in [["AAA.AA.AAAA", 0], ["AA.AAAA.AA.", 4], ["AAAA.AAA...", 8]]:
		d.vel([r[0]], Doek.px(Vector3(9, 0, 3)).x + 1, int(Doek.px(Vector3(9, KORF_Y + 9, 3)).y) - 1 + r[1], -1)
	return d.af()

static func korf_voxels(_p := {}) -> Array:
	var v: Array = []
	_stenen(v, -7, -7, 14, 14, KORF_Y - 2, 5)
	Vorm.bx(v, -8, KORF_Y - 2, -8, 17, 2, 17, Palet.HOUT[2])
	Vorm.verf(v, -8, 9, KORF_Y - 2, KORF_Y - 2, -8, 9, Palet.HOUT[4])
	# vlechtwerk: dikke ringen van stro met een donkere naad
	for y in 17:
		var r := 7.6 * sqrt(maxf(0.0, 1.0 - pow(y / 17.4, 2.6))) + (0.0 if y % 3 != 2 else -0.7)
		Vorm.cil(v, 0, KORF_Y + y, 0, r, 1, HONING[1 if y % 3 == 0 else (2 if y % 3 == 1 else 4)])
	for q in v:
		if q["y"] >= KORF_Y and int(q["y"] - KORF_Y) % 3 != 2 and posmod(int(q["x"]) - int(q["z"]) + int(q["y"]) / 3 * 2, 5) == 0: q["k"] = HONING[3]
	Vorm.bx(v, -1, KORF_Y + 17, -2, 2, 2, 1, HONING[3])
	Vorm.bx(v, -1, KORF_Y + 17, 1, 2, 2, 1, HONING[3])
	Vorm.bx(v, -1, KORF_Y + 18, -1, 2, 1, 2, HONING[2])
	# het bordje hangt aan de voorkant (+x)
	Vorm.bx(v, 7, KORF_Y + 2, -5, 1, 8, 10, Palet.HOUT[4])
	Vorm.bx(v, 8, KORF_Y + 3, -4, 1, 6, 8, Palet.HOUT[0])
	return v

# ------------------------------------------------------------------ de oude appelboom

const TAK_Y := 31          ## zo hoog hangt de schommel aan de tak

## Een oude, scheve appelboom; zijn dikste tak (langs +z) rust op een stut en draagt de schommel.
static func oude_boom(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 3)
	var n := v.size()
	for q in [[10, 4], [3, 11], [-9, 6], [8, -7]]: Vorm.tak(v, Vector3(q[0] * 0.35, 5, q[1] * 0.35), Vector3(q[0], 0, q[1]), 1.5, Palet.HOUT[4])
	for y in 40:
		var t := y / 40.0
		var mx := 4.5 * sin(t * PI * 1.15) - 1.0 * t
		var mz := 1.5 * sin(t * TAU)
		Vorm.cil(v, mx, y, mz, lerpf(6.6, 3.4, sqrt(t)), 1, Palet.HOUT[4])
	# de lange tak, met een knik
	Vorm.tak(v, Vector3(3, 20, 0), Vector3(1, TAK_Y + 1, 9), 2.6, Palet.HOUT[4])
	Vorm.tak(v, Vector3(1, TAK_Y + 1, 9), Vector3(0, TAK_Y + 1, 28), 1.8, Palet.HOUT[4])
	Vorm.tak(v, Vector3(2, 26, 0), Vector3(-13, 38, -4), 1.8, Palet.HOUT[4])
	Vorm.tak(v, Vector3(3, 28, 0), Vector3(14, 40, -3), 1.6, Palet.HOUT[4])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var r := Ruis.punt(int(q["x"]) - int(q["z"]) * 3, int(q["y"]) / 4, zaad)
		q["k"] = Palet.HOUT[3 if r > 0.70 else (5 if r < 0.28 else 4)]
	# een holte in de stam, waar iets in past
	for q in v:
		var a := Vector2((q["z"] - 0.5) / 2.6, (q["y"] - 13.0) / 4.2).length()
		if q["x"] > 2 and q["y"] < 20 and a < 1.45: q["k"] = Color("#5A4340") if a < 1.0 else Palet.HOUT[2]
	# de stut
	n = v.size()
	Vorm.bx(v, 0, 0, 24, 2, TAK_Y - 4, 2, Palet.HOUT[2])
	for z in [21, 28]: Vorm.tak(v, Vector3(1, TAK_Y - 5, 24.5), Vector3(1, TAK_Y + 3, z), 0.5, Palet.HOUT[2])
	Vorm.spikkel(v, n, [Palet.HOUT[1], Palet.HOUT[3]], 0.3, 2)
	# aan het eind van de tak nog een paar blaadjes
	Vorm.tak(v, Vector3(0, TAK_Y + 2, 27), Vector3(2, TAK_Y + 6, 30), 0.0, Palet.HOUT[4])
	for q in [[2, TAK_Y + 6, 30], [3, TAK_Y + 5, 31], [1, TAK_Y + 7, 31]]: Vorm.bx(v, q[0], q[1], q[2], 2, 1, 2, Palet.LOOF[3])
	# de kroon: breed en wat ingezakt, met een gat waar je de takken ziet
	var kroon := [[1, 50, -2, 15.0, 9.5], [-13, 46, -8, 11.5, 8.0], [14, 47, -5, 11.0, 8.5], [-3, 47, 12, 12.0, 7.5], [10, 47, 9, 10.0, 7.5], [2, 59, -2, 12.0, 7.5], [-5, 55, 8, 9.0, 7.0], [1, 41, 21, 6.5, 5.0], [-9, 53, -4, 9.0, 7.0]]
	for i in kroon.size():
		var q: Array = kroon[i]
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[3], Palet.LOOF.slice(0, 6), {"zaad": zaad + i, "licht": 0.04 + 0.05 * (q[1] - 49) / 6.0, "ruw": 0.42})
	_appels(v, zaad, 9, Vector2i(38, 60))
	return v

## Appels aan de voorste blaadjes, netjes verspreid.
static func _appels(v: Array, zaad: int, hoeveel: int, hoog: Vector2i) -> void:
	var voorste := {}
	for q in v:
		if q["y"] < hoog.x or q["y"] > hoog.y: continue
		var plek := Vector2i(q["x"] - q["z"], q["x"] + q["z"] - 2 * q["y"])
		if not voorste.has(plek) or q["x"] + q["z"] > voorste[plek]["x"] + voorste[plek]["z"]: voorste[plek] = q
	var al: Array = []
	var plekken: Array = voorste.keys()
	for i in 400:
		if al.size() >= hoeveel: break
		var plek: Vector2i = plekken[Ruis.heel(i, 3, zaad) % plekken.size()]
		var q: Dictionary = voorste[plek]
		if q["k"] in Palet.HOUT or al.any(func(w): return absi(w.x - plek.x) * 2 + absi(w.y - plek.y) < 34): continue
		al.append(plek)
		# een stap langs (1, 1, 1) is op het scherm dezelfde plek, maar voor de blaadjes
		_appel(v, Vector3(q["x"] + 6, q["y"] + 6, q["z"] + 6), 1.8)

static func _appel(v: Array, m: Vector3, r: float) -> void:
	var n := v.size()
	Vorm.ell(v, m.x, m.y, m.z, r, r, r, Palet.ROOD[2], {"e": 2.6})
	for i in range(n, v.size()):
		if v[i]["y"] > m.y and v[i]["x"] > m.x - 0.5: v[i]["k"] = Palet.ROOD[1]
	Vorm.bx(v, m.x, m.y + r + 0.5, m.z, 1, 1, 1, Palet.HOUT[5])
	Vorm.bx(v, m.x + 1, m.y + r + 0.5, m.z, 1, 1, 2, Palet.LOOF[2])

## De schommel, hangend aan (0, TAK_Y, 0). beeld -> hoek in graden, lengte van het touw en hoe de hommel kijkt.
const STANDEN := [[0, 20, "dicht"], [24, 20, "groot"], [46, 20, "groot"], [-24, 20, "groot"], [-46, 20, "groot"], [84, 20, "groot"], [132, 20, "groot"],
	[180, 18, "groot"], [232, 18, "groot"], [285, 16, "groot"], [0, 7, "draai"], [0, 13, "draai"], [0, 21, "draai"]]

static func schommel(p := {}) -> Art.Plaat:
	var s: Array = STANDEN[int(p.get("beeld", 0))]
	var a := deg_to_rad(s[0])
	var uit := Vector3(sin(a), -cos(a), 0)
	var dwars := Vector3(cos(a), sin(a), 0)
	var top := Vector3(0, TAK_Y, 0)
	var eind: Vector3 = top + uit * float(s[1])
	var d := Doek.new()
	var gewonden: bool = s[1] < 16
	# opgewonden touw om de tak
	if gewonden:
		var w: Array = []
		for z in [-5, 5]:
			for i in 3: Vorm.cil(w, 0, TAK_Y + i, z, 2.4, 1, Palet.ZAND[2 + i % 2])
		d.voxels(w)
	d.lijn(top + Vector3(0, 0, -5), eind + Vector3(0, 0, -5), Palet.ZAND[2], Palet.HOUT[5])
	var v: Array = []
	for z in range(-6, 7):
		for t in range(-2, 3):
			var q := eind + dwars * float(t)
			Vorm.bx(v, q.x, q.y, z, 1, 1, 1, Palet.ROOD[1 if z % 4 else 2])
	var hart := eind - uit * 4.4
	var b: Array = []
	_bij(b, 0, 0, 0, {"dik": 1.25, "oog": s[2], "vleugel": 1, "mond": s[2] == "groot"})
	for q in b:
		var r := dwars * float(q["x"]) - uit * float(q["y"])
		v.append({"x": roundi(hart.x + r.x), "y": roundi(hart.y + r.y), "z": q["z"], "k": q["k"]})
	d.voxels(v)
	d.lijn(top + Vector3(0, 0, 5), eind + Vector3(0, 0, 5), Palet.ZAND[2], Palet.HOUT[5])
	if s[2] == "draai":
		var m := Doek.px(hart + Vector3(4, 6, 0))
		for q in [[-9, 1], [0, -4], [9, 0]]: d.vel([".y.", "yly", ".y."], int(m.x) + q[0] - 1, int(m.y) + q[1] - 4)
	return d.af()

## De appel die valt. 0 hangt, 1 en 2 valt, 3 ligt, 4 stuitert, 5 een gaatje, 6 een wurm kijkt, 7 de wurm met hoedje. Het voetpunt is de grond.
static func valappel(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var hoog: int = p.get("hoog", 34)
	var y: float = [hoog, hoog * 0.72, hoog * 0.28, 2, 6, 2, 2, 2][k]
	_appel(v, Vector3(0, y, 0), 2.6)
	if k >= 5:
		Vorm.verf(v, 2, 3, 2, 3, 0, 1, Color("#6B3F45"))
	if k >= 6:
		var h := 3 if k == 6 else 5
		Vorm.bx(v, 3, 2, 0, 2, 2, 2, Palet.WEI[2])
		Vorm.bx(v, 4, 2, 0, 2, h, 2, Palet.WEI[1])
		Vorm.verf(v, 4, 5, 2 + h - 2, 2 + h - 2, 0, 1, Palet.WEI[2])
		Vorm.bx(v, 4, 2 + h, -1, 3, 3, 3, Palet.WEI[1])
		for z in [-1, 1]: Vorm.bx(v, 6, 2 + h + 1, z, 1, 1, 1, OOG)
	if k == 7:
		Vorm.cil(v, 5, 10, 0, 2.3, 1, INKT)
		Vorm.bx(v, 4, 11, -1, 3, 3, 3, INKT)
		Vorm.verf(v, 4, 6, 11, 11, -1, 1, Palet.ROOD[2])
	return v

# ------------------------------------------------------------------ het honingkraampje

static func _potje(v: Array, x: int, y: int, z: int, r: float, h: int, doek: Color) -> void:
	Vorm.cil(v, x, y, z, r, h, HONING[2])
	for q in v:
		if q["y"] >= y and q["y"] < y + h and Vector2(q["x"] - x, q["z"] - z).length() <= r + 0.2 and q["x"] - x > 0 and q["y"] == y + h - 2: q["k"] = HONING[1]
	Vorm.cil(v, x, y + h, z, r + 0.4, 1, doek)
	Vorm.cil(v, x, y + h + 1, z, r - 0.6, 1, doek.lightened(0.25))

## Het kraampje, langs z, de toonbank kijkt naar +x. Boven op het dak staat een grote pot honing.
static func kraam(_p := {}) -> Array:
	var v: Array = []
	# de toonbank van staande planken
	for z in range(-10, 10):
		Vorm.bx(v, -3, 0, z, 6, 9, 1, Palet.HOUT[1 if posmod(z, 4) else 3])
	Vorm.bx(v, -4, 9, -11, 9, 2, 22, Palet.HOUT[0])
	Vorm.verf(v, -4, 5, 9, 9, -11, 11, Palet.HOUT[3])
	# een raat op de voorkant: drie zeshoekjes
	for q in [[-6, 4], [-2, 6], [-2, 2], [2, 4], [6, 6], [6, 2]]:
		Vorm.verf(v, 2, 2, q[1] - 1, q[1] + 1, q[0] - 1, q[0], HONING[1])
		Vorm.verf(v, 2, 2, q[1], q[1], q[0] - 2, q[0] + 1, HONING[2])
	# de palen
	for q in [[-4, -11], [-4, 10], [4, -11], [4, 10]]: Vorm.bx(v, q[0], 0 if q[0] < 0 else 11, q[1], 1, 30 if q[0] < 0 else 16, 1, Palet.HOUT[4])
	# op de toonbank
	_potje(v, 1, 11, -7, 2.0, 4, Palet.ROOD[1])
	_potje(v, 2, 11, -1, 2.4, 5, Palet.BLAUW[2])
	_potje(v, -1, 11, 4, 1.6, 3, Palet.ROZE[2])
	# de luifel: banen geel en wit, met een schulprand
	for x in range(-7, 8):
		var y := 32 - int((x + 7) * 0.36)
		for z in range(-13, 13):
			var baan := posmod(z + 13, 8) < 4
			var k: Color = Palet.GEEL[1].lerp(Palet.GEEL[2], 0.35) if baan else Palet.WITHOUT[0]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, k)
			if x == 7:
				var u := posmod(z + 13, 4)
				Vorm.bx(v, x, y - (4 if u in [1, 2] else 3), z, 1, 3, 1, Palet.GEEL[2] if baan else Palet.WITHOUT[1])
	# de pot op het dak
	Vorm.cil(v, -1, 30, 0, 4.0, 2, Palet.HOUT[2])
	Vorm.ell(v, -1, 36, 0, 5.4, 5.0, 5.4, HONING[2], {"e": 2.7, "ymin": 31})
	Vorm.cil(v, -1, 40, 0, 4.6, 1, HONING[1])
	for q in [[4, 3, -2], [4, 5, 1], [2, 3, 4], [-2, 4, 5], [4, 2, 2]]: Vorm.verf(v, q[0] - 1, q[0] + 1, 40 - q[1], 41, q[2], q[2], HONING[0])
	Vorm.cil(v, -1, 41, 0, 3.6, 2, Palet.HOUT[3])
	Vorm.cil(v, -1, 43, 0, 1.2, 1, Palet.HOUT[2])
	return v

## Het honingvat met een kraantje. 0 druppel, 1 .. 3 steeds langer, 4 hangt vlak boven de pot, 5 schiet terug, 6 een klodder valt op de pot, 7 druipt.
static func vat(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	# krukje
	for q in [[-4, -4], [3, -4], [-4, 3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 7, 1, Palet.HOUT[5])
	Vorm.bx(v, -5, 7, -5, 10, 1, 10, Palet.HOUT[2])
	for y in 11:
		var band: bool = y in [2, 8]
		var n := v.size()
		Vorm.cil(v, 0, 8 + y, 0, 4.2 + sin(PI * y / 10.0) * 1.0, 1, Palet.STEEN[3] if band else Palet.HOUT[2])
		if not band:
			for i in range(n, v.size()):
				if posmod(int(v[i]["x"]) - int(v[i]["z"]), 4) == 0: v[i]["k"] = Palet.HOUT[4]
	Vorm.cil(v, 0, 19, 0, 3.4, 1, Palet.HOUT[1])
	# het kraantje
	Vorm.bx(v, 5, 11, 0, 4, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, 7, 12, 0, 1, 2, 1, Palet.GEEL[3])
	Vorm.bx(v, 7, 14, -1, 1, 1, 3, Palet.GEEL[2])
	# de pot eronder
	Vorm.cil(v, 8, 0, 0, 2.6, 4, Palet.BLAUW[2])
	Vorm.cil(v, 8, 3, 0, 2.9, 1, Palet.BLAUW[1])
	Vorm.cil(v, 8, 3, 0, 1.7, 1, HONING[3])
	var lang: int = [1, 2, 4, 5, 6, 1, 0, 1][k]
	for j in lang: Vorm.bx(v, 8, 10 - j, 0, 1, 1, 1, HONING[2])
	if lang > 1:
		Vorm.bx(v, 8, 10 - lang, 0, 1, 1, 2, HONING[1])
		Vorm.bx(v, 9, 10 - lang, 0, 1, 1, 1, HONING[1])
	if k >= 6:
		Vorm.ell(v, 8, 4.4, 0, 3.4, 2.2, 3.4, HONING[2], {"e": 2.4, "ymin": 4})
		if k == 7:
			for q in [[11, 2, 0, 3], [10, 1, 2, 4], [8, 2, 3, 3]]: Vorm.bx(v, q[0], q[1], q[2], 1, q[3], 1, HONING[2])
	return v

## Rook uit de schoorsteen. Er staat geen wind, dus recht omhoog. 8 beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new()
	const WOLK := [["ww", "wW"], [".ww.", "wwww", ".WW."], [".www.", "wwwww", "wwwwW", ".WWW."], ["..www..", ".wwwww.", "wwwwwwW", ".wwwWW."], ["..ww...", ".wwwww.", "ww.wwwW", ".W..WW."], ["..w.w..", ".w...w.", "w.....W", "..W.W.."]]
	for i in 3:
		var t := fposmod(k * 0.75 + i * 2.0, 6.0)
		var w: Array = WOLK[int(t)]
		d.vel(w, roundi(sin(t * 1.2) * 2.0) - w[0].length() / 2, -3 - int(t * 6.0))
	return d.af()

# ------------------------------------------------------------------ op de wei

## Het bord bij de ingang, langs x, kijkt naar ons (+z): een bij en twee regels.
static func bijenbord(_p := {}) -> Art.Plaat:
	var d := Doek.new()
	var v: Array = []
	for x in [-6, 5]: Vorm.bx(v, x, 0, 0, 2, 18, 2, Palet.HOUT[4])
	Vorm.bx(v, -8, 6, 2, 17, 12, 1, Palet.HOUT[2])
	Vorm.bx(v, -7, 7, 3, 15, 10, 1, Palet.WITHOUT[0])
	Vorm.bx(v, -9, 18, 0, 19, 1, 5, HONING[2])
	Vorm.bx(v, -7, 19, 0, 15, 1, 4, HONING[1])
	d.voxels(v)
	var o := Doek.px(Vector3(-7, 16, 4))
	d.vel(["....ww......", "...wccw.....", "..yKKyyKK...", ".yyKKyyKKyy.", "KyyKKyyKKyky", ".yyKKyyKKyy.", "..yKKyyKK..."], int(o.x) + 9, int(o.y) + 3, 1, {"w": Palet.WATER[1], "c": Palet.WATER[2]})
	d.vel(["AAAA.AA.AAAA.AAA"], int(o.x) + 7, int(o.y) + 13, 1)
	d.vel(["AA.AAAA.AAA"], int(o.x) + 9, int(o.y) + 16, 1)
	return d.af()

static func bord_vorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 0, 0, 17, 18, 3, Palet.HOUT[4])
	return v

## Een brede, platte stronk: net een tafeltje.
static func platte_stronk(_p := {}) -> Array:
	var v: Array = []
	for j in 4: Vorm.cil(v, 0, j, 0, 8.0 - j * 0.5, 1, Palet.HOUT[4])
	Vorm.cil(v, 0, 0, 0, 6.8, 8, Palet.HOUT[4], 6.4)
	for q in [[9, 2], [1, 9]]: Vorm.tak(v, Vector3(q[0] * 0.6, 1, q[1] * 0.6), Vector3(q[0] * 1.1, 0, q[1] * 1.1), 0.9, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.40, 4)
	for q in v:
		if q["y"] == 0 and Ruis.vlek(q["x"] + q["z"], q["z"], 5.0, 8) > 0.5: q["k"] = Palet.MOS[2 + (int(q["x"]) + int(q["z"])) % 2]
	for x in range(-8, 9):
		for z in range(-8, 9):
			var a := Vector2(x + 0.6, z).length()
			if a <= 6.9: v.append({"x": x, "y": 8, "z": z, "k": Palet.HOUT[4] if a > 5.9 else (Palet.HOUT[0] if int(a * 0.9) % 2 else Palet.HOUT[1])})
	return v

## Een molshoop. 1 beweegt, 2 een hoed, 3 de mol met de hoed van de imker, 4 kijkt om zich heen, 5 schrikt, 6 en 7 met een bij op zijn hoed.
static func mol(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.loof(v, 0, 0, 0, 7.0, 5.2 if k != 1 else 6.6, 7.0, Palet.AARDE.slice(1, 6), {"zaad": 4 + int(k == 1), "ruw": 0.7, "licht": 0.05})
	for q in [[6, 5], [-3, 8], [8, -2]]: Vorm.ell(v, q[0], 0.5, q[1], 1.6, 1.5, 1.6, Palet.AARDE[2], {"ymin": 0})
	v = v.filter(func(q): return q["y"] >= 0)
	if k < 2: return v
	var y: int = [0, 0, -2, 4, 4, 1, 4, 3][k]
	var m: Array = []
	Vorm.ell(m, 0, 4 + y, 0, 4.6, 7.0, 4.6, Palet.GROT[2], {"e": 2.6})
	Vorm.ell(m, 3.8, 3 + y, 0, 1.9, 2.0, 3.2, Palet.GROT[0], {"e": 2.4})
	Vorm.ell(m, 5.8, 4 + y, 0, 1.4, 1.2, 1.4, Palet.ROZE[2], {"e": 2.4})
	for z in [-3, 3]:
		for q in [0, 1]: Vorm.oog(m, 6 + y, z - q * signi(z), 3, Palet.WITHOUT[0])
		Vorm.oog(m, 6 + y + int(k >= 6), z - signi(z), 2 if k != 5 else 1)
	if k >= 3:
		for z in [-7, 5]: Vorm.bx(m, 3, 4 + (1 if k == 5 else 0), z, 3, 2, 3, Palet.ROZE[1])
	# de hoed over zijn helm, met aan de achterkant het netje van de imker
	Helm.vox(m, -0.4, 10 + y, 0, 4.4, false)
	var o := y + 4
	Vorm.cil(m, 0, 9 + o, 0, 5.6, 1, Palet.ZAND[1])
	Vorm.cil(m, 0, 10 + o, 0, 3.6, 3, Palet.ZAND[1])
	Vorm.cil(m, 0, 10 + o, 0, 3.8, 1, HONING[3])
	for h in range(1, 9):
		for x in range(-7, 8):
			for z in range(-7, 8):
				var a := Vector2(x, z).length()
				if a > 4.8 and a <= 5.7 and (x < 0 or z < -5) and posmod(h + x - z, 2) == 0 and a > (5.5 if h < 7 else 0.0) - 0.7: m.append({"x": x, "y": h + o, "z": z, "k": Palet.WITHOUT[1]})
	if k >= 6: _bij(m, 0, 15.5 + o + int(k == 7), 0, {"dik": 1.0, "oog": "open", "vleugel": int(k == 7), "mond": true})
	if k == 4: m = Vorm.draai(m)
	for q in m: if q["y"] >= 4: v.append(q)
	return v

static func vlinder(p := {}) -> Art.Plaat:
	var e := {"o": Palet.LILA[1], "O": Palet.LILA[3], "y": Palet.LILA[2], "k": INKT}
	if int(p.get("beeld", 0)) == 0: return Teken.vel(["oo...oo", "oyo.oyo", ".oykyo.", ".OokoO.", ".O.k.O."], e, -3, -4)
	return Teken.vel([".......", "..o.o..", "..yky..", "..OkO..", "...k..."], e, -3, -4)

# ------------------------------------------------------------------ vooraan

## Voor vooraan(): grote bloemen op lange stelen. bloemen = [[soort, x, hoog, buig, maat], ...] in pixels, breed = zoveel gras.
static func wei_voor(p := {}) -> Art.Plaat:
	var b: int = p.get("breed", 80)
	var h := 110
	var img := Image.create_empty(b + 40, h, false, Image.FORMAT_RGBA8)
	var zaad: int = p.get("zaad", 1)
	var n := b * 2 / 5
	for x in range(18, b + 24):
		var u := clampf(1.0 - absf((x - 20.0) / b - p.get("top", 0.3)) * 1.25, 0.10, 1.0)
		for y in int(11.0 * u + 3.0 * Ruis.punt(x / 2, 5, zaad)): img.set_pixel(x, h - 1 - y, Palet.GRAS[5 if y < 7.0 * u else 4])
	for ronde in 2:
		for i in n:
			var x := (i + Ruis.punt(i, 1, zaad + ronde)) * b / n
			var top := clampf(1.0 - absf(x / b - p.get("top", 0.3)) * 1.25, 0.15, 1.0)
			var hoog := (13.0 + 12.0 * Ruis.punt(i, 2, zaad + ronde)) * top * (1.25 - 0.45 * ronde)
			_halm(img, 20 + x, h - 1, hoog, (Ruis.punt(i, 3, zaad + ronde) - 0.5) * 10.0, 4, 1 - ronde + i % 2)
	for q: Array in p.get("bloemen", []):
		var kop := _halm(img, 20 + q[1], h - 1, q[2], q[3], 3, 1)
		for s in [-1, 1]: _halm(img, 20 + q[1], h - 1 - q[2] * (0.30 + 0.1 * s), 11.0, s * 9.0, 4, 0)
		_kop(img, kop, q[0], q[4])
	_rand(img)
	return Art.Plaat.new(img, 0, -h)

## Een bloem van schuin boven, `r` pixels breed vanuit het midden.
static func _kop(img: Image, m: Vector2i, soort: String, r: float) -> void:
	for y in range(-int(r), int(r) + 1):
		for x in range(-int(r) - 1, int(r) + 2):
			var q := Vector2(x, y * 1.45)
			var a := q.length() / r
			var h := fposmod(q.angle() / TAU, 1.0)
			var k := Color(0, 0, 0, 0)
			match soort:
				"wit":          # margriet: smalle blaadjes en een geel hart
					var u := fposmod(h * 13.0, 1.0)
					if a < 0.36: k = Palet.GEEL[2 if y < 1 else 3]
					elif a < 1.0 - 0.10 * absf(u - 0.5) * 4.0: k = Palet.WITHOUT[(2 if u < 0.22 else 0) + int(y > r * 0.35)]
				"rood":         # klaproos: vier grote blaadjes
					var u := fposmod(h * 4.0 + 0.1, 1.0)
					if a < 0.20: k = Palet.WEI[2]
					elif a < 0.38: k = INKT if (x + y) % 2 == 0 or a < 0.3 else Palet.ROOD[4]
					elif a < 1.0 - 0.16 * absf(u - 0.5) * 2.0: k = Palet.ROOD[(3 if u < 0.16 else 1 + int(a < 0.62)) + int(y > r * 0.4)]
				"blauw":        # korenbloem: gerafeld
					var u := fposmod(h * 9.0, 1.0)
					if a < 0.34: k = Palet.LILA[4 if (x + y) % 2 else 3]
					elif a < 0.62 or (u > 0.2 and u < 0.85 and a < (1.0 if absf(u - 0.5) > 0.14 else 0.84)): k = Palet.BLAUW[(3 if u < 0.3 else 2) + int(y > r * 0.35)]
				_:              # klaver: een bolletje
					var c := q.y / r
					if Vector2(x, y).length() < r * 0.92: k = Palet.ROZE[clampi(2 + int(c > 0.3) - int(c < -0.5) + int((x + y * 2) % 3 == 0), 0, 4)]
			if k.a > 0.0 and m.x + x >= 0 and m.y + y >= 0 and m.x + x < img.get_width() and m.y + y < img.get_height(): img.set_pixel(m.x + x, m.y + y, k)

static func _halm(img: Image, x: float, y: float, hoog: float, buig: float, dik: int, z: int) -> Vector2i:
	var kop := Vector2i(int(x), int(y))
	for j in int(hoog):
		var t := j / hoog
		kop = Vector2i(roundi(x + buig * t * t), int(y) - j)
		var br := dik if dik < 4 else maxi(1, ceili(dik * (1.0 - t * t)))
		for d in br:
			if kop.x + d >= 0 and kop.x + d < img.get_width() and kop.y >= 0:
				img.set_pixel(kop.x + d, kop.y, Palet.GRAS[clampi(5 - int(t * 2.4) - int(d == br - 1 and br > 1) + (1 if z == 0 else 0) - int(z > 1), 1, 6)])
	return kop

## Een omlijning van een pixel, net als bij de voxels.
static func _rand(img: Image) -> void:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixel(q.x, q.y)
				if c.a > 0.5:
					img.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.62))
					break
