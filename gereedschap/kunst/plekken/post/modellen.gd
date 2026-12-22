# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het postkantoor. `beeld` kiest het bewegingsplaatje.
## De trapkast, de buis, de koker en de duif staan in kamermaten: zet ze op (0, 0), dan kloppen ze met de muren.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")

const OOG := Color("#4A3F47")
const KOPER := [Color("#FFE9A0"), Color("#F8D27A"), Color("#E5B257"), Color("#C48F47"), Color("#96693F")]
const PAPIER := Color("#FFF9EA")
const VOUW := Color("#E9D8BC")
const KARTON := [Color("#EBC694"), Color("#DDB27C"), Color("#C99A66"), Color("#AC7F55")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["duif"]

static func tabel() -> Dictionary:
	return {"trapkast": trapkast, "duif": duif, "buis": buis, "koker": koker, "slurper": slurper, "postbord": postbord,
		"toren": toren, "torentop": torentop, "pakje": pakje, "loket": loket, "stempels": stempels, "stokkenbak": stokkenbak,
		"stok": stok, "brievenkar": brievenkar, "papierboot": papierboot, "doos": doos, "loketlamp": loketlamp,
		"spoor": func(p := {}): return preload("res://tas/sporen.gd").maak("poot", p.get("richting", 0), Color("#CDAE8A"))}

static func leeg() -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een envelop op een vlak dat naar +z kijkt: 11 breed en 7 hoog, hoek linksonder in (x, y).
static func _embleem(v: Array, x: int, y: int, z: int, lijn: Color, zegel: Color) -> void:
	Vorm.bx(v, x, y, z, 11, 7, 1, PAPIER)
	for i in 6:
		Vorm.verf(v, x + i, x + i, y + 5 - i, y + 6 - i, z, z, lijn)      # links twee dik: anders is de lijn door de schuinte gestippeld
		Vorm.verf(v, x + 10 - i, x + 10 - i, y + 6 - i, y + 6 - i, z, z, lijn)
	Vorm.verf(v, x + 4, x + 6, y + 1, y + 2, z, z, zegel)

static func leeg_op(q: Vector3) -> Art.Plaat:
	var w := _op(q.x, q.y, q.z)
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), int(w.x), int(w.y))

# ------------------------------------------------------------------ de trap die ook de vakkenkast is

const KOL := 8                              ## een kolom vakjes is zo breed (langs z)
const KOLHOOG := [40, 40, 32, 24, 16, 8]    ## van de hoek naar links
const RIJKLEUR := [Palet.ROOD, Palet.HERFST, Palet.GEEL, Palet.MINT, Palet.BLAUW]
## Wat er in de vakjes ligt, rij 0 = onder. s staande brieven, b stapel, p pakje, r rol, k kaasje, . leeg en donker
const INHOUD := ["bps.sb", "bsbp.", "sbr.", "pbs", "bs"]

static func trapkast(_p := {}) -> Array:
	var v: Array = []
	var hout: Array = Palet.HOUT
	# de treden: elke vier voxels een stap van vier
	var treden: Array = [[0, 16, 40]]
	for i in range(2, 6):
		treden.append([i * KOL, 4, KOLHOOG[i] + 4])
		treden.append([i * KOL + 4, 4, KOLHOOG[i]])
	treden.append([48, 4, 4])
	for t in treden:
		var z0: int = t[0]
		var h: int = t[2]
		Vorm.bx(v, 0, h - 1, z0, 13, 1, t[1], hout[1])
		Vorm.bx(v, 0, h - (4 if z0 > 0 else 4), z0 + t[1] - 1, 13, 3, 1, hout[3])
		# de rode loper, met een geel randje
		Vorm.bx(v, 3, h - 1, z0, 7, 1, t[1], Palet.ROOD[2])
		Vorm.bx(v, 3, h - 4, z0 + t[1] - 1, 7, 3, 1, Palet.ROOD[3])
		for x in [3, 9]:
			Vorm.bx(v, x, h - 1, z0, 1, 1, t[1], Palet.GEEL[2])
			Vorm.bx(v, x, h - 4, z0 + t[1] - 1, 1, 3, 1, Palet.GEEL[3])
	# de voorkant: planken en schotten, met de vakjes ertussen
	Vorm.bx(v, 12, 0, 48, 1, 4, 4, hout[2])
	for i in 6:
		var n: int = KOLHOOG[i] / KOL
		if i >= 2: Vorm.bx(v, 12, KOLHOOG[i], i * KOL, 1, 4, 4, hout[2])
		for r in n:
			var z0 := i * KOL
			var y0 := r * KOL
			var rij: Array = RIJKLEUR[r]
			if INHOUD[r][i] == ".":              # hier is het donker: er woont iemand
				rij = [Palet.HOUT[5], Palet.HOUT[5], Palet.HOUT[5], Palet.HOUT[6]]
			Vorm.bx(v, 8, y0 + 1, z0 + 1, 1, 6, 7, rij[3].lerp(Palet.LILA[5], 0.18))     # achterwand
			Vorm.bx(v, 9, y0, z0 + 1, 4, 1, 7, rij[1])                                   # bodem
			Vorm.bx(v, 9, y0 + 1, z0, 3, 6, 1, rij[2])                                   # zijwand
			Vorm.bx(v, 12, y0, z0, 1, 8, 1, hout[1])
			Vorm.bx(v, 12, y0, z0, 1, 1, 8, hout[1])
			Vorm.bx(v, 12, y0 + 7, z0, 1, 1, 8, hout[2])
			_vulling(v, INHOUD[r][i], y0 + 1, z0 + 1, i * 7 + r)
	Vorm.bx(v, 12, 0, 47, 1, 8, 1, hout[1])
	return v

static func _vulling(v: Array, wat: String, y: int, z: int, nr: int) -> void:
	var k: Array = [Palet.ROOD[2], Palet.BLAUW[3], Palet.MINT[3], Palet.GEEL[3]]
	match wat:
		"s":
			for i in 4:
				var h: int = [5, 4, 5, 3][(i + nr) % 4]
				Vorm.bx(v, 9, y, z + 1 + i, 3, h, 1, PAPIER if i % 2 == 0 else VOUW)
				if i % 2 == 0: Vorm.bx(v, 11, y + h - 2, z + 1 + i, 1, 1, 1, k[(nr + i) % 4])
		"b":
			for i in 3: Vorm.bx(v, 9, y + i, z + 1 - (i + nr) % 2 + 0, 3, 1, 5, PAPIER if i != 1 else VOUW)
			Vorm.bx(v, 10, y + 2, z + 2, 1, 1, 1, k[nr % 4])
		"p":
			Vorm.bx(v, 9, y, z + 1, 3, 4, 5, KARTON[0])
			Vorm.bx(v, 9, y, z + 3, 3, 4, 1, k[nr % 4])
		"r":
			for q in [[0, 1], [0, 4], [2, 2]]:
				Vorm.bx(v, 9, y + q[0], z + q[1], 3, 2, 2, PAPIER)
				Vorm.bx(v, 11, y + q[0], z + q[1], 1, 1, 1, VOUW)

# ------------------------------------------------------------------ de postduif in de vakjes

## Hoek van een vakje: kolom, rij.
static func _hok(i: int, r: int) -> Vector3:
	return Vector3(12, r * KOL + 1, i * KOL + 1)

## Twee ronde ogen in het donker van een vakje, over plaatje `pl` heen.
static func _ogen(pl: Art.Plaat, q: Vector3, dicht := false) -> Art.Plaat:
	var m := _op(11, q.y + 2, q.z + 3)
	for kant in [-1, 1]:
		pl = _teken(pl, m + Vector2(kant * 3.5, kant * -1.75).round(), 5, 0.0, func(w: Vector2):
			if w.length() > 3.1: return null
			if dicht: return OOG if absf(w.y - 0.5) < 0.6 else Palet.LILA[2]
			return OOG if (w - Vector2(0.5, 0.5)).length() < 1.3 else Palet.WITHOUT[0])
	return pl

## 0 niets, 1 2 3 ogen in drie vakjes, 4 een snavel, 5 de kop met petje, 6 snavel open, 7 ogen dicht (rust)
static func duif(p := {}):
	var k := int(p.get("beeld", 0))
	if k == 0: return leeg()
	if k in [1, 7]: return _ogen(leeg_op(_hok(4, 1)), _hok(4, 1), k == 7)
	if k == 2: return _ogen(leeg_op(_hok(3, 2)), _hok(3, 2))
	if k == 3: return _ogen(leeg_op(_hok(3, 0)), _hok(3, 0))
	var v: Array = []
	var q := _hok(4, 1)
	if k == 4:
		Vorm.bx(v, 11, q.y, q.z + 2, 5, 1, 3, Palet.GEEL[3])
		return _ogen(Art.bak(v), q)
	var veer: Array = Palet.LILA
	Vorm.bx(v, 9, q.y, q.z + 1, 8, 3, 5, Palet.MINT[3])          # de nek glanst groen
	Vorm.bx(v, 9, q.y, q.z + 1, 7, 1, 5, veer[2])
	var n := v.size()
	Vorm.ell(v, 15, q.y + 4, q.z + 3, 3.4, 3.4, 3.2, veer[1], {"e": 2.6})
	for z in [1, 5]: Vorm.oog(v, int(q.y) + 4, int(q.z) + z, 2, OOG, n)
	# het petje van de post
	Vorm.bx(v, 13, q.y + 7, q.z + 1, 5, 2, 5, Palet.BLAUW[4])
	Vorm.bx(v, 18, q.y + 7, q.z + 1, 2, 1, 5, Palet.BLAUW[5])
	Vorm.bx(v, 17, q.y + 8, q.z + 3, 1, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, 16, q.y + 3, q.z + 2, 6, 1, 3, Palet.GEEL[3])
	if k == 6: Vorm.bx(v, 16, q.y + 1, q.z + 2, 4, 1, 3, Palet.HERFST[3])
	return Art.bak(v)

# ------------------------------------------------------------------ de buizenpost

const BUIS_X := 24
const BUIS_Z := 5
const BUIS_Y := 64
const BUIS_EIND := 84

static func buis(_p := {}) -> Array:
	var v: Array = []
	var glas := [Color("#EAF8F4"), Color("#D2EEEC"), Color("#B9E0E4"), Color("#9ACBD6")]
	for y in range(38, BUIS_Y - 5):
		for x in range(-2, 3):
			for z in range(-2, 3):
				if absi(x) + absi(z) > 3: continue
				Vorm.bx(v, BUIS_X + x, y, BUIS_Z + z, 1, 1, 1, glas[0] if z == 2 and x == 0 else (glas[3] if x == 2 and z < 0 else glas[1 if x < 1 else 2]))
	for x in range(BUIS_X + 5, BUIS_EIND):
		for y in range(-2, 3):
			for z in range(-2, 3):
				if absi(y) + absi(z) > 3: continue
				Vorm.bx(v, x, BUIS_Y + y, BUIS_Z + z, 1, 1, 1, glas[0] if y == 1 and z == 2 else (glas[3] if y == -2 else glas[2 if y < 0 else 1]))
	# koperen ringen en de bocht
	Vorm.cil(v, BUIS_X, 41, BUIS_Z, 3.2, 2, KOPER[2])
	for x in [44, 61]:
		for y in range(-3, 4):
			for z in range(-3, 4):
				if absi(y) + absi(z) <= 4: Vorm.bx(v, x, BUIS_Y + y, BUIS_Z + z, 2, 1, 1, KOPER[1] if y > 0 else KOPER[2])
	for i in 7:
		# de bocht: een kwart cirkel van omhoog naar opzij
		var a := i / 6.0 * PI / 2.0
		var c := Vector3(BUIS_X + 6.0 - 6.0 * cos(a), BUIS_Y - 6.0 + 6.0 * sin(a), BUIS_Z)
		Vorm.ell(v, c.x, c.y, c.z, 3.4, 3.4, 3.4, KOPER[1] if i % 3 else KOPER[3], {"e": 2.4})
	return v

const KOKERS := 15
## Een koker met post die door de buis schiet: 0 is weg, daarna de hele weg langs.
static func koker(p := {}):
	var k := int(p.get("beeld", 0))
	if k == 0: return leeg()
	var v: Array = []
	var weg := (k - 1) * 5.4
	if weg < 18.0:
		var y := 44 + int(weg)
		if y > 53: return leeg()
		Vorm.bx(v, BUIS_X - 1, y, BUIS_Z + 2, 3, 7, 1, Palet.ROOD[2])
		Vorm.bx(v, BUIS_X - 1, y + 2, BUIS_Z + 2, 3, 3, 1, PAPIER)
		return v
	var x := BUIS_X + 9 + int(weg - 18.0)
	Vorm.bx(v, x, BUIS_Y - 1, BUIS_Z + 2, 8, 3, 1, Palet.ROOD[2])
	Vorm.bx(v, x + 2, BUIS_Y - 1, BUIS_Z + 2, 4, 3, 1, PAPIER)
	return v

# ------------------------------------------------------------------ de slurper: het monster dat brieven eet

## Plat tekenwerk op een plaatje, gedraaid en met een omlijning: `f` krijgt (u, v) vanuit het midden en geeft een kleur of null.
static func _teken(p: Art.Plaat, bij: Vector2, straal: int, hoek: float, f: Callable, waterlijn := 9999) -> Art.Plaat:
	var r := Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height()).merge(Rect2i(Vector2i(bij) - Vector2i(straal, straal), Vector2i(straal, straal) * 2))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	img.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx, p.dy) - r.position)
	var los := {}
	for y in range(-straal, straal):
		for x in range(-straal, straal):
			if int(bij.y) + y > waterlijn: continue
			var k = f.call(Vector2(x + 0.5, y + 0.5).rotated(-hoek))
			if k != null: los[Vector2i(x, y)] = k
	for q: Vector2i in los:
		for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var w := q + n + Vector2i(bij) - r.position
			if not los.has(q + n) and Rect2i(Vector2i.ZERO, r.size).has_point(w) and int(bij.y) + q.y + n.y <= waterlijn: img.set_pixelv(w, Color("#8A7466"))
	for q: Vector2i in los: img.set_pixelv(q + Vector2i(bij) - r.position, los[q])
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func _op(x: float, y: float, z: float) -> Vector2:
	return Art.scherm(x, z, y).round()

static func _brief(q: Vector2):
	if absf(q.x) > 8.0 or absf(q.y) > 5.5: return null
	if q.distance_to(Vector2(0, 0.5)) < 2.0: return Palet.ROOD[2]
	if absf(q.y + 5.0 - (8.0 - absf(q.x)) * 0.7) < 0.75: return VOUW.darkened(0.12)
	return PAPIER if q.y < 3.5 else Palet.WITHOUT[1]

static func _broek(q: Vector2):
	var u := q.x
	var w := q.y + 10.0
	if w < 0.0 or w > 20.0 or absf(u) > 10.5 + w * 0.16: return null
	if w > 11.0 and absf(u) < (w - 10.0) * 0.36: return null
	if w < 4.5: return Palet.BLAUW[2] if w < 1.5 or w > 3.2 else Palet.BLAUW[1]
	if w > 18.5: return Palet.BLAUW[2]
	var rij := floori((w - 4.5) / 4.6)
	var s := Vector2(fposmod(u + 3.5 * (rij % 2) + 3.5, 7.0) - 3.5, fposmod(w - 4.5, 4.6) - 2.3)
	if s.length() < 1.6: return Palet.ROOD[2]
	return PAPIER if u > -8.0 else Palet.WITHOUT[2]

## 0 rust, 1 knippert, 2 kijkt opzij; 3 4 5 een brief komt aan, 6 slikt;
## 7 8 "ha .. haa", 9 niest, 10 alles vliegt eruit, 11 wat hangt daar aan mijn neus?, 12 knippert
static func slurper(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var bol: float = [0, 0, 0, 0, 0, 0, 2, 2, 3.4, -1, 0, 0, 0][k]
	var rood: Array = Palet.ROOD
	# de voet
	Vorm.bx(v, -9, 0, -6, 19, 2, 13, Palet.HOUT[5])
	for x in [-9, 7]: Vorm.bx(v, x, 0, 5, 3, 3, 3, KOPER[3])
	# de ketel
	var n := v.size()
	Vorm.ell(v, 0, 17, 0, 9.2 + bol, 16.5, 6.4 + bol * 0.5, rood[2], {"e": 3.6, "ymin": 2})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if q["y"] in [6, 7]: q["k"] = KOPER[2]
		elif q["y"] in [5, 8]: q["k"] = rood[3]
		elif q["y"] > 30: q["k"] = rood[1]
	# de hoed waar de buis in gaat
	Vorm.cil(v, 0, 33, -1, 5.4, 2, KOPER[2])
	Vorm.cil(v, 0, 35, -1, 4.0, 3, KOPER[1])
	Vorm.cil(v, 0, 38, -1, 3.2, 2, KOPER[2])
	# een kraantje opzij als oortje
	# een kraantje opzij, als een oor
	Vorm.bx(v, 9 + int(bol), 23, -1, 3, 3, 3, KOPER[3])
	for y in range(-3, 4):
		for z in range(-3, 4):
			var d := Vector2(y, z).length()
			if d < 3.7: Vorm.bx(v, 12 + int(bol), 24 + y, z, 1, 1, 1, KOPER[1] if d > 2.3 else (KOPER[2] if y == 0 or z == 0 else KOPER[4]))
	# een envelop op de zijkant: hier hoort de post
	var xo := 9 + int(ceil(bol))
	for i in 9:
		for y in 7:
			var c: Color = PAPIER
			if y in [6 - mini(i, 8 - i), 5 - mini(i, 8 - i)]: c = Palet.ROOD[1]
			if i == 4 and y in [1, 2]: c = Palet.ROOD[3]
			Vorm.bx(v, xo, 11 + y, -4 + i, 1, 1, 1, c)
	# de ogen: twee wijzerplaten
	var zo := 7 + int(bol * 0.5)
	for kant in [-1, 1]:
		var cx: int = kant * 5
		for x in range(-4, 5):
			for y in range(-4, 5):
				var d := Vector2(x, y).length()
				if d > 4.4: continue
				Vorm.bx(v, cx + x, 25 + y, zo - 1, 1, 1, 2, KOPER[2])
				if d < 3.5: Vorm.bx(v, cx + x, 25 + y, zo + 1, 1, 1, 1, Palet.WITHOUT[0])
		match k:
			1, 6, 9, 12:
				# dicht: een boogje (blij) of een streep (bij het niezen)
				for x in range(-2, 3): Vorm.verf(v, cx + x, cx + x, 25 + (1 if absi(x) < 2 and k == 6 else 0), 25 + (1 if absi(x) < 2 and k == 6 else 0), zo + 1, zo + 1, OOG)
			2: Vorm.verf(v, cx + 1, cx + 2, 24, 26, zo + 1, zo + 1, OOG)
			3, 4, 5: Vorm.verf(v, cx - 2, cx, 23, 25, zo + 1, zo + 1, OOG)
			7, 11: Vorm.verf(v, cx - kant * 2 - (1 if kant > 0 else 0), cx - kant * 2 + (0 if kant > 0 else 1), 23, 25, zo + 1, zo + 1, OOG)
			8: Vorm.verf(v, cx, cx, 26, 26, zo + 1, zo + 1, OOG)
			10: Vorm.verf(v, cx - 1, cx + 1, 24, 26, zo + 1, zo + 1, OOG)
			_: Vorm.verf(v, cx - 1, cx, 24, 26, zo + 1, zo + 1, OOG)
	# de hoorn waarmee hij slurpt
	var wijd: float = [0, 0, 0, 0.6, 1.4, 2.0, -1.4, -1.0, -2.0, 2.0, 1.2, 0, 0][k]
	var lang: int = 12 + [0, 0, 0, 1, 2, 2, -2, -2, -3, 3, 1, 0, 0][k]
	for j in lang:
		var t := j / float(lang - 1)
		var r := 2.6 + (4.6 + wijd) * t * t + 0.6 * t
		for x in range(-10, 11):
			for y in range(-10, 11):
				var d := Vector2(x, y).length()
				if d > r: continue
				if j < lang - 1 and d < r - 1.6: continue
				var c: Color = KOPER[1] if j % 5 != 4 else KOPER[3]
				if j == lang - 1: c = KOPER[0] if d > r - 1.5 else (Palet.HOUT[6] if d < r - 2.6 else KOPER[4])
				Vorm.bx(v, x, 13 + y, 6 + j, 1, 1, 1, c)
	if k in [0, 1, 2, 6, 7, 8]: return v
	var pl := Art.bak(v)
	match k:
		3: pl = _teken(pl, _op(4, 16, 38), 13, -0.5, _brief)
		4: pl = _teken(pl, _op(1, 14, 29), 13, 0.35, _brief)
		5: pl = _teken(pl, _op(0, 13, 20), 13, -0.2, _brief)
		9:
			for q in [[-5, 20, 22, 0.6], [5, 12, 26, -0.5], [-2, 7, 24, 0.2]]: pl = _teken(pl, _op(q[0], q[1], q[2]), 13, q[3], _brief)
		10:
			for q in [[-4, 27, 30, 0.7], [10, 8, 32, 0.5], [-3, 2, 34, -0.6], [2, 24, 40, -0.4]]: pl = _teken(pl, _op(q[0], q[1], q[2]), 13, q[3], _brief)
			pl = _teken(pl, _op(0, 15, 27), 18, 0.45, _broek)
		11: pl = _teken(pl, _op(0, 9, 19), 18, 0.12, _broek)
		12: pl = _teken(pl, _op(0, 9, 19), 18, -0.05, _broek)
	return pl

# ------------------------------------------------------------------ het bord aan de muur (muur "x")

## Een blauw bord met een maan en een huis: "Post voor de maan gaat morgen mee. Post voor de buren breng je zelf."
static func postbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -12, 2, 22, 25, Palet.HOUT[1])
	Vorm.bx(v, 2, 2, -10, 1, 18, 21, Palet.BLAUW[4])
	# z loopt naar links: het plaatje staat dus links (hoge z), de regels rechts
	for q in [[16, 5, 3], [15, 7, 3], [14, 8, 2], [13, 8, 2], [12, 7, 3], [11, 5, 3]]:
		Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1] + q[2] - 1, Palet.GEEL[2])
	var huis := ["..r..", ".rrr.", "rrrrr", ".www.", ".wbw."]
	for j in 5:
		for i in 5:
			var c: String = huis[j][i]
			if c != ".": Vorm.verf(v, 2, 2, 8 - j, 8 - j, 9 - i, 9 - i, Palet.LETTERS[c])
	for q in [[16, -8, 10], [13, -6, 8], [8, -8, 10], [5, -5, 7]]:
		Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1] + q[2] - 1, PAPIER)
	Vorm.verf(v, 2, 2, 10, 10, -9, 9, Palet.BLAUW[3])
	return v

# ------------------------------------------------------------------ pakjes tot aan het plafond

## breed (x), hoog, diep (z), kleur, band, opzij (x)
const STAPEL := [[17, 13, 13, "karton", "wit", 0], [14, 10, 12, "blauw", "geel", -1], [16, 14, 13, "karton", "rood", 0],
	[13, 8, 11, "roze", "wit", 1], [11, 12, 10, "karton", "blauw", -1], [15, 8, 12, "mint", "rood", 0], [11, 10, 10, "geel", "wit", 1],
	[13, 9, 11, "karton", "rood", -1], [10, 12, 9, "lila", "geel", 0], [12, 14, 10, "karton", "wit", 1]]
const PAKKLEUR := {"karton": [KARTON[0], KARTON[1], KARTON[2]], "blauw": [Palet.BLAUW[1], Palet.BLAUW[2], Palet.BLAUW[3]], "roze": [Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]],
	"mint": [Palet.MINT[1], Palet.MINT[2], Palet.MINT[3]], "geel": [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3]], "lila": [Palet.LILA[1], Palet.LILA[2], Palet.LILA[3]],
	"rood": [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]], "wit": [PAPIER, PAPIER, VOUW]}

static func _pak(v: Array, x: int, y: int, z: int, b: int, h: int, d: int, kleur: String, band: String, etiket := true) -> void:
	var k: Array = PAKKLEUR[kleur]
	var n := v.size()
	Vorm.bx(v, x, y, z, b, h, 1, k[1])
	Vorm.bx(v, x, y, z + d - 1, b, h, 1, k[1])
	Vorm.bx(v, x + b - 1, y, z, 1, h, d, k[1])
	Vorm.bx(v, x, y + h - 1, z, b, 1, d, k[0])
	var bk: Array = PAKKLEUR[band]
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var mz: int = z + d / 2
		var mx: int = x + b / 2
		if absi(int(q["x"]) - mx) < 1 or absi(int(q["z"]) - mz) < 1: q["k"] = bk[1]
		elif q["y"] == y: q["k"] = k[2]
	# een etiket met een postzegel op de voorkant
	if etiket and b > 11 and h > 8:
		Vorm.verf(v, x + 2, x + b / 2 - 2, y + 3, y + h - 4, z + d - 1, z + d - 1, PAPIER)
		Vorm.verf(v, x + 2, x + 3, y + h - 5, y + h - 4, z + d - 1, z + d - 1, Palet.ROOD[2])

static func _stapel(van: int, tot: int, leun: float) -> Array:
	var v: Array = []
	var y := 0
	for i in STAPEL.size():
		var s: Array = STAPEL[i]
		if i >= van and i < tot:
			var dx := roundi(leun * (i - van + 1) / float(tot - van))
			_pak(v, -s[0] / 2 + s[5] + dx, y, -s[2] / 2, s[0], s[1], s[2], s[3], s[4])
		y += s[1]
	return v

static func toren(_p := {}) -> Array: return _stapel(0, 2, 0.0)
static func torentop(p := {}) -> Array: return _stapel(3, 10, [0.0, 2.4, -2.4][int(p.get("beeld", 0))])

## Het pakje in de toren waar een slak in woont. 0 dicht, 1 een kier, 2 kop, 3 kop ver eruit, 4 kijkt omhoog.
static func pakje(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_pak(v, -8, 0, -6, 16, 14, 13, "karton", "rood", k == 0)
	if k == 0: return v
	var zij := 6
	# het luikje in de voorkant
	Vorm.verf(v, -6, 5, 3, 11, zij, zij, Palet.HOUT[6])
	if k == 1:
		Vorm.bx(v, -6, 3, zij + 1, 12, 7, 1, KARTON[0])
		for x in [-3, 1]: Vorm.bx(v, x, 10, zij + 1, 2, 1, 1, Palet.WITHOUT[0])
		return v
	Vorm.bx(v, -6, 2, zij + 1, 12, 1, 6, KARTON[0])
	var lang := 3 if k == 2 else 7
	var lijf := Color("#EFD9A6")
	Vorm.ell(v, 0, 6, zij + lang * 0.5, 3.4, 3.0, 2.0 + lang * 0.7, lijf, {"e": 2.6, "ymin": 3})
	var kop := zij + lang
	Vorm.ell(v, 0, 7, kop, 3.4, 3.2, 3.2, Color("#F6E3B4"), {"e": 2.6})
	for x in [-4, 3]:
		var oy := 15 + int(k == 4)
		Vorm.bx(v, x, 9, kop + 1, 1, oy - 8, 1, lijf)
		Vorm.bx(v, x - 1, oy, kop, 3, 3, 3, Palet.WITHOUT[0])
		Vorm.verf(v, x, x + 1, oy + int(k == 4), oy + 1 + int(k == 4), kop + 2, kop + 2, OOG)
	Vorm.bx(v, -1, 5, kop + 3, 3, 1, 1, Palet.ROZE[4])
	for x in [-3, 3]: Vorm.verf(v, x, x, 6, 6, kop, kop + 4, Palet.ROZE[2])
	return v

static func doos(p := {}) -> Array:
	var v: Array = []
	var m: Array = p.get("maat", [16, 12, 14])
	_pak(v, -m[0] / 2, 0, -m[2] / 2, m[0], m[1], m[2], p.get("kleur", "karton"), p.get("band", "rood"))
	if p.get("strik", false):
		for q in [[-3, 0], [2, 0]]: Vorm.ell(v, q[0], m[1] + 1, q[1], 2.4, 1.6, 1.6, PAKKLEUR[p.get("band", "rood")][1], {"e": 2.2})
		Vorm.bx(v, -1, m[1], -1, 2, 2, 2, PAKKLEUR[p.get("band", "rood")][2])
	return v

# ------------------------------------------------------------------ het loket

static func loket(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("lang", 44)
	var h: Array = Palet.HOUT
	Vorm.bx(v, 1, 0, 12, b, 2, 1, h[5])
	Vorm.bx(v, 1, 2, 12, b, 10, 1, h[2])
	Vorm.bx(v, 1, 0, 0, 1, 12, 12, h[3])
	Vorm.bx(v, 0, 12, -1, b + 2, 2, 15, h[1])
	Vorm.verf(v, 0, b + 2, 12, 12, 13, 13, h[2])
	# panelen in lichtblauw, met een envelop erop
	for i in 3:
		var x := 4 + i * 14
		if x + 11 > b: break
		Vorm.bx(v, x - 1, 2, 13, 13, 9, 1, h[1])
		if i % 2 == 0: _embleem(v, x, 3, 13, Palet.BLAUW[2], Palet.ROOD[2])
		else: Vorm.bx(v, x, 3, 13, 11, 7, 1, Palet.BLAUW[2])
	return v

## Een stempel die een brief achterna zit. 0 rust; 1 op, 2 mis, 3 op, 4 weer mis, 5 de brief zit boven op de stempel.
static func stempels(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	# het inktkussen
	Vorm.bx(v, 0, 0, 0, 9, 2, 9, Palet.STEEN[4])
	Vorm.bx(v, 1, 2, 1, 7, 1, 7, Palet.ROOD[2])
	var st: Vector2i = [Vector2i(4, 3), Vector2i(14, 10), Vector2i(14, 1), Vector2i(21, 10), Vector2i(21, 1), Vector2i(21, 1)][k]
	var br: Vector2i = [Vector2i(11, 0), Vector2i(11, 0), Vector2i(18, 5), Vector2i(18, 0), Vector2i(9, 6), Vector2i(17, 13)][k]
	# afdrukken op de balie
	if k >= 2: _afdruk(v, 14)
	if k >= 4: _afdruk(v, 21)
	Vorm.bx(v, br.x, br.y, 1, 9, 1, 7, PAPIER)
	Vorm.bx(v, br.x + 6, br.y, 2, 2, 1, 2, Palet.BLAUW[3])
	for i in 4: Vorm.verf(v, br.x + i, br.x + i, br.y, br.y, 4 - i, 4 - i, VOUW)
	for i in 4: Vorm.verf(v, br.x + i, br.x + i, br.y, br.y, 4 + i, 4 + i, VOUW)
	# de stempel: een rood blokje, een hals en een ronde knop
	Vorm.bx(v, st.x - 3, st.y, 1, 7, 1, 7, Palet.ROOD[3])
	Vorm.bx(v, st.x - 3, st.y + 1, 1, 7, 2, 7, Palet.HOUT[3])
	Vorm.bx(v, st.x - 1, st.y + 3, 3, 3, 4, 3, Palet.HOUT[4])
	Vorm.cil(v, st.x, st.y + 6, 4, 2.0, 1, Palet.HOUT[2])
	Vorm.cil(v, st.x, st.y + 7, 4, 3.0, 3, Palet.HOUT[2])
	Vorm.cil(v, st.x, st.y + 10, 4, 2.0, 1, Palet.HOUT[1])
	return v

static func _afdruk(v: Array, x: int) -> void:
	for q in [[0, 0], [1, 0], [0, 1], [1, 1], [-2, 0], [-2, 1], [0, -2], [1, -2], [0, 3], [1, 3]]: Vorm.bx(v, x + q[0] - 1, 0, 4 + q[1], 1, 1, 1, Palet.ROOD[2])

# ------------------------------------------------------------------ de stokken van Flap

static func stokkenbak(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.0, 11, Palet.BLAUW[3], 6.2)
	Vorm.verf(v, -8, 8, 9, 10, -8, 8, Palet.GEEL[2])
	Vorm.verf(v, -8, 8, 0, 0, -8, 8, Palet.BLAUW[4])
	Vorm.cil(v, 0, 10, 0, 4.8, 1, Palet.HOUT[6])
	# een bot op de bak: deze is van Flap
	Vorm.bx(v, 6, 4, -2, 1, 2, 6, PAPIER)
	for z in [-3, 3]: Vorm.bx(v, 6, 3, z, 1, 4, 2, PAPIER)
	if p.get("leeg", false):                               # alleen een briefje op de rand, en een blaadje
		Vorm.bx(v, -1, 9, 6, 6, 7, 1, PAPIER)
		for q in [[13, 4], [11, 3]]: Vorm.bx(v, 0, q[0], 7, q[1], 1, 1, Palet.LILA[4])
		Vorm.bx(v, -2, 11, -1, 3, 1, 2, Palet.HERFST[2])
		Vorm.bx(v, 1, 11, 0, 1, 1, 1, Palet.HERFST[4])
		return v
	# een bal en een paar dunne stokken
	Vorm.ell(v, 3, 12, 3, 2.6, 2.6, 2.6, Palet.WEI[1], {"e": 2.2, "ymin": 10})
	_tak(v, Vector3(-2, 10, -3), Vector3(-7, 27, -4), Palet.HOUT[3])
	_tak(v, Vector3(1, 10, -3), Vector3(5, 25, -6), Palet.HOUT[4])
	_tak(v, Vector3(-3, 10, 1), Vector3(-6, 21, 6), Palet.HOUT[2])
	return v

## Een dunne stok: twee voxels breed, met een licht topje waar hij is afgebroken.
static func _tak(v: Array, a: Vector3, b: Vector3, k: Color) -> void:
	var n := v.size()
	Vorm.tak(v, a, b, 0.0, k)
	for i in range(n, v.size()): v.append({"x": v[i]["x"] + 1, "y": v[i]["y"], "z": v[i]["z"], "k": k})
	Vorm.bx(v, b.x, b.y, b.z, 2, 1, 1, Palet.HOUT[0])

## De mooiste stok, met een zijtakje. 0 staat in de bak, 1 .. 4 draait rond.
static func stok(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var bruin: Color = Palet.HOUT[5]
	if k == 0:
		_tak(v, Vector3(0, 10, 1), Vector3(-1, 32, 2), bruin)
		Vorm.tak(v, Vector3(0, 22, 2), Vector3(5, 28, 1), 0.0, bruin)
		Vorm.bx(v, 5, 29, 1, 2, 2, 1, Palet.GRAS[2])
		return v
	var a := (k - 1) * PI / 4.0
	var u := Vector3(cos(a), sin(a), 0)
	var w := Vector3(-sin(a), cos(a), 0)
	var m := Vector3(0, 20, 3)
	_tak(v, m - u * 11.0, m + u * 11.0, bruin)
	Vorm.tak(v, m + u * 1.0, m + u * 6.0 + w * 6.0, 0.0, bruin)
	var bl := m + u * 7.0 + w * 7.0
	Vorm.bx(v, bl.x, bl.y, bl.z, 2, 2, 1, Palet.GRAS[2])
	return v

# ------------------------------------------------------------------ de kar vol brieven

static func brievenkar(_p := {}) -> Array:
	var v: Array = []
	for x in [-11, 8]:
		for z in [-9, 7]: Vorm.bx(v, x, 0, z, 4, 4, 2, Palet.HOUT[6])
	var rood: Array = Palet.ROOD
	Vorm.bx(v, -14, 3, -9, 28, 1, 18, rood[4])
	Vorm.bx(v, -14, 4, 8, 28, 12, 1, rood[2])
	Vorm.bx(v, 13, 4, -9, 1, 12, 18, rood[2])
	Vorm.bx(v, -14, 4, -9, 28, 12, 1, rood[3])
	Vorm.bx(v, -14, 4, -9, 1, 12, 18, rood[3])
	Vorm.bx(v, -15, 16, 8, 30, 1, 2, KOPER[1])
	Vorm.bx(v, -15, 16, -10, 30, 1, 2, KOPER[1])
	Vorm.bx(v, 13, 16, -10, 2, 1, 20, KOPER[1])
	Vorm.bx(v, -15, 16, -10, 2, 1, 20, KOPER[1])
	# een witte envelop voorop
	_embleem(v, -5, 6, 9, Palet.ROOD[1], Palet.ROOD[3])
	# een berg brieven, kriskras
	Vorm.bx(v, -13, 12, -8, 26, 2, 16, Palet.WITHOUT[3])
	for i in 34:
		var t := i / 34.0
		var x := -12 + Ruis.heel(i, 1, 9) % 19
		var z := -8 + Ruis.heel(i, 2, 9) % 11
		if t > 0.55:                         # de bovenste liggen in het midden: een berg
			x = -7 + Ruis.heel(i, 3, 9) % 9
			z = -5 + Ruis.heel(i, 4, 9) % 6
		var y := 13 + int(t * 6.0)
		var op_x := Ruis.punt(i, 5, 9) > 0.4
		var kl: Color = [PAPIER, PAPIER, Palet.BLAUW[0], PAPIER, Palet.ROZE[0], PAPIER, Palet.GEEL[0]][i % 7]
		var b := 8 if op_x else 5
		var diep := 5 if op_x else 8
		Vorm.bx(v, x, y, z, b, 1, diep, kl)
		Vorm.bx(v, x, y - 1, z, b, 1, diep, Palet.WITHOUT[3])
		Vorm.bx(v, x + b - 2, y, z + 1, 1, 1, 1, [Palet.ROOD[2], Palet.BLAUW[3], Palet.MINT[3]][i % 3])
		for j in 3: Vorm.verf(v, x + (j if op_x else 1 + j), x + (j if op_x else 1 + j), y, y, z + (1 + j if op_x else j), z + (1 + j if op_x else j), VOUW)
	return v

## Een papieren bootje met een kuiken aan boord, dat over de brieven vaart. 0 weg, 1 komt boven, 2 3 4 vaart, 5 zakt.
static func papierboot(p := {}):
	var k := int(p.get("beeld", 0))
	if k == 0: return leeg()
	var v: Array = []
	var x0: int = [0, -5, -2, 2, 6, 8][k]
	for q in [[-9, 5], [-3, 8], [4, 5]]: Vorm.bx(v, x0 + q[0], 19, q[1] - 3, 7, 1, 4, PAPIER)
	var lijn := _op(x0, 19, 3)
	var zak: float = [0, 13, 0, -1, 0, 12][k]
	return _teken(Art.bak(v), lijn + Vector2(0, -8 + zak), 24, [0.0, 0.0, 0.18, 0.0, -0.14, 0.32][k], _bootje, int(lijn.y) + 2)

static func _bootje(q: Vector2):
	# de romp
	if q.y >= 0.0 and q.y < 10.0:
		if absf(q.x) > 17.0 - q.y * 0.75: return null
		if q.y < 2.4: return Palet.ROOD[2]
		return PAPIER if q.x < 4.0 - q.y * 0.4 else Palet.WITHOUT[2]
	# het zeil
	if q.y < 0.0 and q.y > -14.0 and absf(q.x - 2.0) < (q.y + 14.0) * 0.68: return PAPIER if q.x < 2.0 else Palet.LILA[0]
	# het kuiken
	var c := q - Vector2(-11.5, -3.0)
	if c.length() < 4.6:
		if (c - Vector2(-1.6, -1.2)).length() < 0.9: return OOG
		return Palet.GEEL[2] if c.y < 1.0 else Palet.GEEL[3]
	if c.x < 0.0 and c.x > -7.0 and absf(c.y) < 1.1: return Palet.HERFST[3]
	return null

# ------------------------------------------------------------------ kleine dingen

## Een lampje met een groene kap voor op het loket.
static func loketlamp(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -3, 0, -3, 7, 1, 7, KOPER[2])
	Vorm.bx(v, 0, 1, 0, 1, 11, 1, KOPER[3])
	for x in range(-7, 8):
		for z in range(-4, 5):
			for y in range(0, 6):
				var d := Vector2(z, y).length()
				if d < 4.6 and d > 3.0: Vorm.bx(v, x, 11 + y, z, 1, 1, 1, Palet.MINT[3] if d > 3.8 or y > 2 else Palet.MINT[4])
	Vorm.bx(v, -6, 10, -3, 13, 1, 7, Palet.LICHT)
	Vorm.verf(v, -7, 7, 11, 11, 4, 4, Palet.GEEL[2])
	return v
