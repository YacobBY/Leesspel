# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de open plek: de kring van paddenstoelen, het huisje van de duizendpoot, de oude boom met de ogen,
## en de andere klikgrapjes. `beeld` kiest het bewegingsplaatje; `gloei` = de avondversie, waarin de hoeden licht geven.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const DONKER := Color("#4E3B39")        # het zwart van een hol: warm donkerbruin
const STEEL := [Color("#FFF9EC"), Color("#FBEFDC"), Color("#F1DFC8"), Color("#E0C9B2")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["dwaallicht"]

static func tabel() -> Dictionary:
	return {"kring": kring, "hoeden": hoeden, "stamhuis": stamhuis, "oudeboom": oudeboom, "holleboom": holleboom, "ogen": ogen, "aardbei": aardbei,
		"notendop": notendop, "dwaallicht": dwaallicht, "raadselbord": raadselbord, "varen_voor": varen_voor, "tinteling": tinteling}

# ------------------------------------------------------------------ paddenstoelen

## Een paddenstoel op (cx, y0, cz). `q` is wat hij is: vorm ("bol" "punt" "plat" "klok" "trechter"), rij (kleuren), h (steel),
## r (hoed), hh (hoogte van de hoed), dik (steel), patroon ("stip" "streep" "rand" "ring" ""), krom (Vector2, hoe scheef hij groeit).
## `st` is wat hij nu doet: op (hoog in de lucht), plat (zoveel zakt de hoed), leun (Vector2), voet, oog (1 open, 2 dicht), kijk (-1, 0, 1).
static func _paddo(v: Array, cx: float, y0: int, cz: float, q: Dictionary, st := {}) -> void:
	var r: float = q.r
	var h: int = maxi(2, int(q.h) - int(st.get("plat", 0)))
	var hh: int = q.get("hh", int(r * 0.8) + 1)
	var dik: float = q.get("dik", r * 0.30)
	var krom: Vector2 = q.get("krom", Vector2.ZERO)
	var leun: Vector2 = st.get("leun", Vector2.ZERO)
	var rij: Array = q.rij
	var zaad: int = q.get("zaad", 1)
	var y := y0 + int(st.get("op", 0))
	var voet: bool = st.get("voet", false)
	if voet:
		# laarsjes: een links en een rechts, met de neus naar ons toe
		var w := 3 if dik > 1.7 else 2
		var stap: int = st.get("stap", 0)
		Vorm.bx(v, cx - dik - 1, y + (2 if stap > 0 else 0), cz + dik - 1, w, 2, w, rij[4])
		Vorm.bx(v, cx + dik - 1, y + (2 if stap < 0 else 0), cz - dik - 1, w, 2, w, rij[4])
		y += 2
	var plek := func(t: float) -> Vector2: return Vector2(cx, cz) + krom * sin(t * PI * 0.5) + leun * t
	for j in h:
		var t := float(j) / h
		var m: Vector2 = plek.call(t)
		var s := dik * (0.86 + 0.50 * pow(1.0 - t, 2.4) + 0.05 * sin(j * 0.9 + zaad))
		var ring: bool = h > 11 and j == int(h * 0.68)
		if ring: s += 1.4
		elif h > 11 and j == int(h * 0.68) - 1: s += 0.8
		for x in range(floori(m.x - s), ceili(m.x + s) + 1):
			for z in range(floori(m.y - s), ceili(m.y + s) + 1):
				if Vector2(x - m.x, z - m.y).length() > s + 0.2: continue
				var k := 0 if ring else (1 if Ruis.punt(x * 5 + z * 3, j >> 2, zaad) > 0.25 else 2)
				if not ring and h > 11 and j == int(h * 0.68) - 1: k = 3
				v.append({"x": x, "y": y + j, "z": z, "k": Palet.LICHT if ring and q.get("gloei", false) else STEEL[k]})
	if st.has("oog"): st["waar"] = [plek.call(0.45), y + int(h * 0.45), dik]
	# de hoed
	var top: Vector2 = plek.call(1.0)
	var hy := y + h - 1
	var stippen: Array = []
	if q.get("patroon", "") == "stip":
		var n := 9 if r > 6.0 else 6
		for i in n:
			var a := 0.4 + zaad + i * 2.4
			var f := 0.28 + 0.66 * i / (n - 1.0)
			stippen.append(Vector3(cos(a) * f, sqrt(maxf(0.0, 1.0 - f * f)), sin(a) * f))
	for j in range(-1, hh):
		var t := maxf(0.0, float(j) / maxi(1, hh - 1))
		var s := (r - 1.4) if j < 0 else r * _straal(q.vorm, t)
		var m := top + (krom * 0.03 + leun * 0.05) * j + (Vector2(0.010, -0.010) * j * j if q.vorm == "punt" else Vector2.ZERO)
		for x in range(floori(m.x - s), ceili(m.x + s) + 1):
			for z in range(floori(m.y - s), ceili(m.y + s) + 1):
				var d := Vector2(x - m.x, z - m.y)
				if d.length() > s + 0.15: continue
				var k: Color
				if j < 0: k = Palet.LICHT_D if q.get("gloei", false) else STEEL[3]
				elif q.vorm == "trechter" and j == hh - 1 and d.length() < s - 1.4:
					if d.length() < s - 2.6: continue           # een kommetje bovenin
					k = rij[3]
				elif q.vorm == "trechter" and j == hh - 2 and d.length() < s - 0.4: k = rij[3]
				else:
					var n := Vector3(d.x / r, t, d.y / r)
					var toon := 0.40 - 0.24 * n.y - 0.15 * n.x + 0.13 * n.z + (Ruis.punt(x >> 1, (j >> 1) * 17 + (z >> 1), zaad) - 0.5) * 0.10
					if q.vorm == "trechter": toon += 0.18 - 0.25 * t
					var i := clampi(int(toon * 7.0), 1, 4)
					match q.get("patroon", ""):
						"streep":
							if int(floorf((atan2(d.y, d.x) + PI) / TAU * q.get("n", 10) * 2.0)) % 2 == 0: i = maxi(0, i - 1)
						"rand":
							if j <= 1: i = 0
						"ring":
							if j % 4 == 1: i = maxi(0, i - 2)
					k = rij[i]
					for p: Vector3 in stippen:
						if Vector3((p.x - d.x / r) * r, (p.y - t) * hh, (p.z - d.y / r) * r).length() < (1.45 if r > 6.0 else 1.0): k = Palet.WITHOUT[0] if not q.get("gloei", false) else Palet.LICHT
				v.append({"x": x, "y": hy + j, "z": z, "k": k})

static func _straal(vorm: String, t: float) -> float:
	match vorm:
		"punt": return 1.0 if t < 0.10 else 0.90 * pow(1.0 - (t - 0.1) / 0.9, 0.82) + 0.06
		"plat": return [1.0, 0.94, 0.72, 0.36][clampi(int(t * 3.99), 0, 3)]
		"klok": return 1.0 if t < 0.12 else 0.84 * sqrt(maxf(0.0, 1.0 - pow((t - 0.12) / 0.90, 2.6)))
		"trechter": return 0.34 + 0.66 * pow(t, 0.75)
	return sqrt(maxf(0.0, 1.0 - pow(t * 0.96, 2.2)))

## Tekent de gezichtjes van een lijst standen op een gebakken plaat. Alleen op steel: wat ervoor staat dekt een oog af.
static func _gezichten(pl: Art.Plaat, standen: Array) -> void:
	for st: Dictionary in standen:
		if not st.has("waar"): continue
		var m: Vector2 = st.waar[0]
		var dik: float = st.waar[2]
		var px := roundi((m.x - m.y) * 2.0) - pl.dx + int(st.get("kijk", 0))
		var py := roundi(m.x + m.y + dik * 1.2) - int(st.waar[1]) * 2 - pl.dy
		var w := 3 if dik > 1.7 else 2
		for kant: int in [-1, 1]:
			var x := px - 1 + kant * w
			if st.oog == 1: _stip(pl.img, x, py - 1, 2, 3 if dik > 1.7 else 2, OOG)
			else:
				_stip(pl.img, x, py, 2, 1, OOG)
				_stip(pl.img, x - 1 if kant < 0 else x + 2, py + 1, 1, 1, OOG)
		if dik > 1.4: _stip(pl.img, px - 1, py + 3, 2, 1 if st.oog == 2 else 2, Palet.ROZE[4])

static var _steelkleur := {}

static func _is_steel(c: Color) -> bool:
	if _steelkleur.is_empty():
		for k: Color in STEEL:
			for f in 3:
				var t := Art._tint(Art.rgb(k), f)
				_steelkleur[t] = true
				_steelkleur[Art._licht(t, Art.P_RAND)] = true
	return _steelkleur.has(Art.rgb(c))

static func _stip(img: Image, x0: int, y0: int, b: int, h: int, k: Color) -> void:
	for x in range(x0, x0 + b):
		for y in range(y0, y0 + h):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and _is_steel(c): img.set_pixel(x, y, k)

## De kring, met de klok mee vanaf achteren: hoe verder weg, hoe groter, dan zie je de binnenkant.
## hoek = graden: 225 is achteraan, 45 vooraan, 135 links, 315 rechts.
const KRING := [
	{"hoek": 222, "vorm": "punt", "rij": Palet.LILA, "h": 24, "r": 7.0, "hh": 16, "dik": 2.6, "patroon": "stip", "krom": Vector2(-1.4, 1.4), "zaad": 1},
	{"hoek": 178, "vorm": "bol", "rij": Palet.ROOD, "h": 18, "r": 7.2, "hh": 8, "dik": 2.6, "patroon": "stip", "krom": Vector2(-2, 1), "zaad": 2},
	{"hoek": 264, "vorm": "plat", "rij": Palet.GEEL, "h": 20, "r": 6.8, "hh": 5, "dik": 2.0, "patroon": "rand", "krom": Vector2(1, -2), "zaad": 3},
	{"hoek": 143, "vorm": "klok", "rij": Palet.ROZE, "h": 11, "r": 5.6, "hh": 9, "dik": 1.9, "patroon": "stip", "krom": Vector2(-1, 1), "zaad": 4},
	{"hoek": 306, "vorm": "trechter", "rij": Palet.HERFST, "h": 10, "r": 6.2, "hh": 6, "dik": 1.8, "krom": Vector2(1, 0), "zaad": 5},
	{"hoek": 110, "vorm": "bol", "rij": Palet.BLAUW, "h": 7, "r": 4.8, "hh": 5, "dik": 1.6, "patroon": "stip", "zaad": 6},
	{"hoek": 340, "vorm": "klok", "rij": Palet.MINT, "h": 8, "r": 4.6, "hh": 7, "dik": 1.6, "patroon": "rand", "zaad": 7},
	{"hoek": 78, "vorm": "plat", "rij": Palet.GEEL, "h": 5, "r": 4.0, "hh": 3, "dik": 1.4, "zaad": 8},
	{"hoek": 14, "vorm": "bol", "rij": Palet.ROOD, "h": 5, "r": 4.0, "hh": 4, "dik": 1.4, "patroon": "stip", "zaad": 9},
	{"hoek": 46, "vorm": "punt", "rij": Palet.LILA, "h": 3, "r": 3.4, "hh": 6, "dik": 1.4, "patroon": "rand", "zaad": 10}]
const STRAAL := 17.0

## 0 rust, 1..3 de hoeden gaan om de beurt op en neer, 4 ze doen hun ogen open, 5..8 dansen, 9 betrapt: een danst nog door,
## 10 ook hij staat stil, met grote ogen.
static func kring(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var standen: Array = []
	for i in KRING.size():
		var q: Dictionary = KRING[i].merged({"gloei": p.get("gloei", false)})
		var st := {}
		var h: float = q.hoek
		if k >= 1 and k <= 3: st = {"plat": 3 if i % 3 == k - 1 else (-1 if i % 3 == (k + 1) % 3 else 0)}
		elif k == 4: st = {"oog": 1, "kijk": 1 if q.hoek > 135 and q.hoek < 222 else -1}
		elif k >= 5 and k <= 8:
			var f := (k - 5 + i) % 4
			st = {"oog": 2 if f % 2 == 0 else 1, "voet": true, "op": [4, 0, 4, 0][f], "stap": [1, 0, -1, 0][f],
				"leun": Vector2(1, -1) * [1.0, 0.0, -1.0, 0.0][f] * minf(2.0, 0.6 + q.h * 0.10)}
			h += [0, 5, 10, 5][k - 5]
		elif k == 9 and i == 4: st = {"oog": 2, "voet": true, "op": 5, "stap": 1, "leun": Vector2(2, -2)}
		elif k == 10 and i == 4: st = {"oog": 1, "voet": true}
		h = deg_to_rad(h)
		_paddo(v, cos(h) * STRAAL, 0, sin(h) * STRAAL, q, st)
		standen.append(st)
	if k < 4: return v
	var pl := Art.bak(v)
	_gezichten(pl, standen)
	return pl

# ------------------------------------------------------------------ hoed op hoed op hoed

## Een paddenstoel met een hoed, en onder die hoed nog een, en nog een. 0 dicht, 1 .. 3 steeds een hoed omhoog, 4 een rups met
## een eigen hoedje, 5 de rups neemt zijn hoed af.
static func hoeden(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	if k == 0:
		_paddo(v, 0, 0, 0, {"vorm": "bol", "rij": Palet.BLAUW, "h": 8, "r": 6.8, "hh": 7, "dik": 2.8, "patroon": "stip", "zaad": 3})
		return v
	var hoed := [[Palet.BLAUW, 6.8, 7, "stip"], [Palet.GEEL, 5.6, 5, "rand"], [Palet.ROZE, 4.6, 5, "stip"]]
	Vorm.cil(v, 0, 0, 0, 3.5, 2, STEEL[1])
	Vorm.cil(v, 0, 2, 0, 2.8, 6, STEEL[1], 2.4)
	var y := 7
	var bij: Array = [[], [[1, 0], [0, 5]], [[2, 0], [1, 4], [0, 5]], [[2, 6], [1, 2], [0, 2]], [[2, 7], [1, 3], [0, 3]], [[2, 7], [1, 3], [0, 3]]][k]
	if k >= 3:
		# de rups
		Vorm.ell(v, 0, y, 0, 2.6, 2.4, 2.6, Palet.GRAS[2], {"e": 2.0, "ymin": y})
		Vorm.ell(v, -0.5, y + 2, 0.5, 2.6, 1.4, 2.6, Palet.GEEL[1], {"e": 2.0, "ymin": y})
		Vorm.ell(v, 0, y + 6.4, 0, 3.7, 3.6, 3.7, Palet.GRAS[1], {"e": 2.0})
		if k == 5: Vorm.tak(v, Vector3(2, y + 2, -2), Vector3(5, y + 8, -5), 0.0, Palet.GRAS[3])
	var top := y
	for q in bij:
		y += int(q[1])
		var h: Array = hoed[q[0]]
		var los: Array = []
		_paddo(los, 0, 0, 0, {"vorm": "bol", "rij": h[0], "h": 2, "r": h[1], "hh": h[2], "dik": 1.0, "patroon": h[3], "zaad": 3})
		for w in los:
			if w["y"] < 1: continue
			w["y"] += y - 1
			if k == 5:
				w["x"] += 5
				w["z"] -= 5
				w["y"] += 3
			v.append(w)
	if k < 3: return v
	var pl := Art.bak(v)
	var py := 5 - (top + 6) * 2 - pl.dy
	for kant: int in [-1, 1]:
		var px := -pl.dx - 1 + kant * 3
		pl.img.fill_rect(Rect2i(px, py, 2, 3 if k != 3 else 1), OOG)
	for kant: int in [-1, 1]: pl.img.fill_rect(Rect2i(-pl.dx - 1 + kant * 5, py + 3, 2, 1), Palet.ROZE[2])
	pl.img.fill_rect(Rect2i(-pl.dx - 1, py + 3, 2, 2 if k == 5 else 1), Palet.ROOD[3])
	return pl

# ------------------------------------------------------------------ het huis van de duizendpoot

const SOKKEN := [Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.ROOD, Palet.MINT, Palet.LILA]

static func _sok(v: Array, x: int, y: int, z: int, rij: Array) -> void:
	Vorm.bx(v, x, y + 5, z, 3, 1, 1, Palet.WITHOUT[0])
	Vorm.bx(v, x, y, z, 3, 5, 1, rij[2])
	Vorm.bx(v, x, y + 3, z, 3, 1, 1, rij[0])
	Vorm.bx(v, x + 3, y, z, 1, 2, 1, rij[2])

## Omgevallen, holle stam langs x, met een raampje, een deurmat en een waslijn vol sokken. De bewoner is een duizendpoot.
## 0 niemand, 1 twee oogjes in het donker, 2 de kop, 3 hij komt naar buiten (een pootje is bloot), 4 hij kijkt om.
static func stamhuis(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var lang := 36
	for x in lang:
		var rx := x - lang / 2
		for y in range(0, 19):
			for z in range(-10, 11):
				var d := Vector2(y - 8.5, z).length()
				var hoek := atan2(y - 8.5, z)
				var buiten := 9.3 + (Ruis.vlek(x + 40, hoek * 7.0 + 60.0, 5.0, 4) - 0.5) * 1.4
				if d > buiten: continue
				var eind := lang - 1 - int(Ruis.vlek(hoek * 5.0 + 40.0, 0.0, 2.2, 9) * 5.0)     # een rafelig afgebroken eind
				if x > eind: continue
				if d < 6.7:
					if x == lang - 9: v.append({"x": rx, "y": y, "z": z, "k": DONKER})
					elif x == 0: v.append({"x": rx, "y": y, "z": z, "k": Palet.HOUT[3]})
					continue
				if d < 7.7 and x < lang - 9 and x > 0: continue
				var c: Color = Palet.HOUT[4]
				var r := Ruis.punt(x >> 3, int(hoek * 6.0) + 40, 3)
				if r < 0.25: c = Palet.HOUT[5]
				elif r > 0.78: c = Palet.HOUT[3]
				if d < 7.7: c = Palet.HOUT[5]
				if x == eind: c = Palet.HOUT[0 if d < 7.6 else 1] if d < 8.6 else Palet.HOUT[3]
				elif y > 13 and Ruis.vlek(x, z, 7.0, 6) > 0.42 - (y - 13) * 0.05: c = Palet.MOS[2 if Ruis.punt(x >> 1, z >> 1, 2) > 0.4 else 3]
				v.append({"x": rx, "y": y, "z": z, "k": c})
	# een rond raampje opzij, waar licht brandt
	for x in range(-6, 7):
		for y in range(3, 15):
			var d := Vector2(x - 0.5, y - 8.5).length()
			if d > 4.7: continue
			var ruit := d < 3.5 and absf(x - 0.5) > 0.6
			for z in ([8, 9] if ruit else [8, 9, 10]): v.append({"x": x, "y": y, "z": z, "k": (Palet.LICHT if p.get("gloei", false) else Palet.BLAUW[0 if x + y < 3 else 1]) if ruit else Palet.HOUT[1]})
	# de waslijn: twee takjes met een lijn, en een lege plek waar de sok hoorde die nu op het notenbootje wappert
	for x: int in [-16, 14]:
		Vorm.bx(v, x, 14, 0, 2, 16, 1, Palet.HOUT[3])
		Vorm.bx(v, x, 30, 0, 2, 1, 1, Palet.HOUT[1])
	for x in range(-14, 14): v.append({"x": x, "y": 29 - roundi(1.6 * sin(PI * (x + 14) / 28.0)), "z": 0, "k": Palet.WITHOUT[1]})
	for i in 5:
		if i != 3: _sok(v, -13 + i * 6 - int(i > 3), 22, 0, SOKKEN[[0, 1, 2, 4, 3][i]])
	# deurmat
	for x in range(19, 25):
		for z in range(-5, 6): v.append({"x": x, "y": 0, "z": z, "k": Palet.ROOD[1] if x % 2 else Palet.PLEISTER[1]})
	if k == 1:
		for z in [-5, -1]: Vorm.bx(v, 12, 9, z, 1, 2, 1, Palet.WITHOUT[0])
		return v
	if k < 2: return v
	var lijf: Array = Palet.HERFST
	var kx: int = [0, 0, 19, 31, 31][k]
	var ky: int = [0, 0, 8, 7, 8][k]
	if k >= 3:
		for i in 4:
			var x := 12 + i * 5
			var y := [6.5, 5.6, 5.0, 5.0][i] as float
			Vorm.ell(v, x, y, 0, 3.4, 3.0, 3.2, lijf[1 + i % 2], {"e": 2.4, "ymin": 1})
			if i == 0: continue
			if k == 4 and i == 3: y += 1.0
			for z: int in [-5, 4]:
				var rij: Array = SOKKEN[(i * 2 + int(z > 0)) % 6]
				var bloot := i == 3 and z > 0
				if bloot and k == 4:
					Vorm.bx(v, x, 5, z, 2, 2, 4, lijf[3])          # kijk maar: dit pootje is bloot
					Vorm.bx(v, x, 7, z + 3, 2, 3, 2, lijf[0])
					continue
				Vorm.bx(v, x, 3, z + (1 if z < 0 else -1), 2, 2, 2, lijf[3])
				Vorm.bx(v, x, 0, z, 2, 3, 2, lijf[0] if bloot else rij[2])
				Vorm.bx(v, x + 2, 0, z, 1, 1, 2, lijf[0] if bloot else rij[3])
				if not bloot: Vorm.bx(v, x, 3, z, 2, 1, 2, Palet.WITHOUT[0])
	var n := v.size()
	Vorm.ell(v, kx, ky, 0, 4.0, 4.0, 4.2, lijf[1], {"e": 2.5, "ymin": 1})
	for z: int in [-2, 2]:
		Vorm.oog(v, ky + 1, z, 2, OOG, n)
		var w := 1 if k == 4 else 0
		Vorm.tak(v, Vector3(kx, ky + 3, z), Vector3(kx + 2, ky + 8 - w * 2, z * 2), 0.0, lijf[4])
		Vorm.bx(v, kx + 2, ky + 9 - w * 2, z * 2, 2, 2, 2, SOKKEN[3][2])
	Vorm.verf(v, kx + 3, kx + 6, ky - 2, ky - 2, -1, 1, Palet.ROOD[3])
	return v

# ------------------------------------------------------------------ de oude boom met de ogen

## Een oeroude, scheve boom voor de linkerrand: dikke stam met een hol, een tak naar rechts en een dak van blad.
static func oudeboom(p := {}) -> Array:
	var v: Array = []
	var hoog := 90
	var as_ := func(y: float) -> Vector2:
		var t := y / hoog
		var o := 13.0 * t * t - 3.0 * sin(t * PI)
		return Vector2(o, -o)
	for y in hoog:
		var m: Vector2 = as_.call(y)
		var r := 9.0 - 3.4 * y / hoog + 5.0 * pow(maxf(0.0, 1.0 - y / 13.0), 2.2)
		for x in range(floori(m.x - r - 1), ceili(m.x + r + 1) + 1):
			for z in range(floori(m.y - r - 1), ceili(m.y + r + 1) + 1):
				var q := Vector2(x, z) - m
				var h := atan2(q.y, q.x)
				var rr := r + 0.9 * sin(h * 7.0 + y * 0.05) + (0.8 * sin(h * 4.0 + 1.0) if y < 12 else 0.0)
				var d := q.length()
				if d > rr or d < rr - 2.5: continue
				var g := Ruis.vlek(h * 9.0 + 40.0, y * 0.16, 1.5, 7)
				var c: Color = Palet.HOUT[4]
				if g < 0.34: c = Palet.HOUT[5]
				elif g > 0.68: c = Palet.HOUT[3]
				if sin(h * 7.0 + y * 0.05) < -0.6: c = Palet.HOUT[5]
				# het hol, naar ons toe en iets naar rechts
				var u := (q.x - q.y) - 4.0
				if q.x + q.y > 0.0:
					var e := Vector2(u / 6.0, (y - 40.0) / 7.6).length()
					if e < 0.86: c = DONKER
					elif e < 1.12: c = Palet.HOUT[2]
				if y < 16 and Ruis.vlek(x + 30.0, z + y * 0.6, 6.0, 5) > 0.42 + y * 0.03: c = Palet.MOS[3 if Ruis.punt(x, y, 3) > 0.35 else 2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[19, 5], [8, 17], [21, -12], [-4, 20]]:
		Vorm.tak(v, Vector3(q[0] * 0.45, 5, q[1] * 0.45), Vector3(q[0], 0, q[1]), 1.8, Palet.HOUT[4])
	var tak1: Vector2 = as_.call(56.0)
	Vorm.tak(v, Vector3(tak1.x, 56, tak1.y), Vector3(tak1.x + 17, 69, tak1.y - 15), 2.0, Palet.HOUT[4])
	Vorm.tak(v, Vector3(tak1.x + 17, 69, tak1.y - 15), Vector3(tak1.x + 26, 82, tak1.y - 24), 1.4, Palet.HOUT[4])
	for q in [[-2, 91, 11, 8], [9, 97, 12, 8], [21, 95, 11, 7], [33, 92, 9, 6], [43, 90, 7, 5], [-9, 84, 10, 7], [6, 104, 13, 8], [24, 103, 12, 7]]:
		Vorm.loof(v, 6 + q[0], q[1], -6 - q[0], q[2], q[3], q[2], Palet.LOOF.slice(1), {"zaad": 3 + int(q[0]), "ruw": 0.4})
	return v

## Twee grote ogen in het donkere hol. 0 open, 1 knippert, 2 licht aan: een klein vogeltje met een heel grote bril en een boek,
## 3 bril omlaag: zulke kleine oogjes, 4 bladzijde om.
static func ogen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(22, 26, false, Image.FORMAT_RGBA8)
	if k < 2:
		for kant: int in [-1, 1]:
			var m := Vector2(10.5 + kant * 4.5, 11.0 - kant * 1.0)
			for x in 22:
				for y in 26:
					var d := Vector2(x, y) - m
					if k == 1:
						if absf(d.x) < 3.2 and absf(d.y - 1.0) < 0.6: img.set_pixel(x, y, Palet.GEEL[4])
					elif d.length() < 3.7: img.set_pixel(x, y, OOG if (d - Vector2(1.0, 0.5)).length() < 1.5 else (Palet.LICHT if d.length() < 2.8 else Palet.LICHT_D))
		return Art.Plaat.new(img, -11, -13)
	for x in 22:
		for y in 26:
			var d := Vector2((x - 10.5) / 9.0, (y - 12.0 + (x - 10.5) * 0.35) / 11.5).length()
			if d < 1.0: img.set_pixel(x, y, Palet.LICHT if d < 0.62 else (Palet.LICHT_D if d < 0.86 else Palet.GEEL[4]))
	# lijf en kop
	var e := {"b": Palet.BLAUW[2], "B": Palet.BLAUW[3], "g": Palet.GEEL[1], "G": Palet.GEEL[2], "w": Palet.WITHOUT[0], "k": OOG, "s": Palet.HERFST[2], "r": Palet.ROOD[2], "R": Palet.ROOD[3], "c": Palet.BLAUW[0], "p": Palet.WITHOUT[2]}
	var dier := ["....BbbbbB....", "...BbbbbbbB...", "...bbbbbbbb...", "...bwwwwwwb...", "...bwkwwkwb...", "...bwwsswwb...", "...BgwsswgB...", "...BggggggB...", "..BbggggggbB..", "..BbggggggbB..", "...GggggggG..."]
	var bril := ["RRRRRR..RRRRRR", "RccccRRRRccccR", "RckkcR..RckkcR", "RckkcR..RckkcR", "RccccR..RccccR", "RRRRRR..RRRRRR"]
	var boek: Array = [["rrrrrr.rrrrrr", "rwwwwwrwwwwwr", "rwpppwrwpppwr", "rwwwwwrwwwwwr", "rrrrrrrrrrrrr"], [".....ww......", "rrrrrwpwrrrrr", "rwwwwwpwwwwwr", "rwpppwrwpppwr", "rwwwwwrwwwwwr", "rrrrrrrrrrrrr"]][int(k == 4)]
	_teken(img, dier, 4, 4, e)
	_teken(img, bril, 4, 6 if k != 3 else 11, e)
	_teken(img, boek, 4, 22 - boek.size(), e)
	return Art.Plaat.new(img, -11, -13)

static func _teken(img: Image, rijen: Array, x0: int, y0: int, e: Dictionary) -> void:
	for y in rijen.size():
		for x in rijen[y].length():
			var c: String = rijen[y][x]
			if c != ".": _licht(img, x0 + x, y0 + y, e[c])

## De holle boom aan de rechterrand, waar het pad heen loopt: een deur, een raampje en elfenbankjes. `gloei`: er brandt licht.
static func holleboom(p := {}) -> Array:
	var v: Array = []
	var gloei: bool = p.get("gloei", false)
	var hoog := 98
	for y in hoog:
		var r := 13.0 - 4.0 * y / hoog + 5.0 * pow(maxf(0.0, 1.0 - y / 12.0), 2.0)
		var mx := -1.6 * sin(y * 0.045)
		for x in range(floori(mx - r - 1), ceili(mx + r + 1) + 1):
			for z in range(floori(-mx - r - 1), ceili(-mx + r + 1) + 1):
				var q := Vector2(x - mx, z + mx)
				var h := atan2(q.y, q.x)
				var naast := clampf((absf(q.x - q.y + 9.0) - 8.0) / 5.0, 0.0, 1.0)       # bij de deur geen wortels en geen ribbels
				var rr := lerpf(13.0 - 4.0 * y / hoog, r + 0.9 * sin(h * 8.0 + y * 0.06), 1.0 if y > 22 else naast)
				var d := q.length()
				if d > rr or d < rr - 2.6 or q.x + q.y < -4.0: continue
				var g := Ruis.vlek(h * 10.0 + 40.0, y * 0.14, 1.5, 11)
				var c: Color = Palet.ROTS[3]
				if g < 0.36: c = Palet.ROTS[4]
				elif g > 0.66: c = Palet.ROTS[2]
				if sin(h * 8.0 + y * 0.06) < -0.62: c = Palet.ROTS[4]
				if Ruis.vlek(x + 50.0, z + y * 0.5, 7.0, 8) > 0.60 + y * 0.004: c = Palet.MOS[3 if Ruis.punt(x, y, 3) > 0.35 else 2]
				var u := q.x - q.y
				if q.x + q.y > 0.0:
					var e := Vector2((u + 9.0) / 5.4, maxf(0.0, y - 9.0) / 7.0).length()
					if e < 1.0: c = (Palet.LICHT_D if e < 0.7 else Palet.VUUR) if gloei else DONKER
					if e < 1.0 and u < -6.0: c = Palet.MINT[3 if roundi(u) % 3 else 4]      # de deur staat op een kier
					if roundi(u) == -7 and y == 8 and q.x + q.y > 14.0: c = Palet.GEEL[1]
					if e >= 1.0 and e < 1.34: c = Palet.HOUT[1]
					e = Vector2(u + 8.0, y - 32.0).length()
					if e < 2.7: c = Palet.LICHT if gloei else Palet.BLAUW[0]
					elif e < 4.0: c = Palet.HOUT[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# elfenbankjes, als een trapje langs de stam omhoog
	for q in [[-6, 22, 11, 3.4], [-8, 40, 7, 3.0], [-3, 46, 11, 3.6]]:
		Vorm.ell(v, q[0], q[1], q[2], q[3], 1.0, q[3], Palet.HERFST[1])
		Vorm.ell(v, q[0], q[1] + 1, q[2], q[3] - 1.0, 0.6, q[3] - 1.0, Palet.HERFST[0])
	for q in [[-2, 22], [-19, 6]]: Vorm.tak(v, Vector3(q[0] * 0.5, 5, q[1] * 0.5), Vector3(q[0], 0, q[1]), 1.6, Palet.ROTS[3])
	for q in [[-8, 74, 8, 9, 6], [-2, 82, 4, 11, 7], [-16, 82, 12, 8, 5]]:
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[3], Palet.LOOF.slice(1), {"zaad": 5 + int(q[0]), "ruw": 0.4})
	return v

# ------------------------------------------------------------------ de aardbei die wegloopt

## Een bosaardbei. 0 ligt stil, 1 gaat omhoog: er zitten mieren onder, 2 en 3 ze lopen ermee weg.
static func aardbei(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var y0 := 0 if k == 0 else 5
	for y in 13:
		var t := y / 12.0
		var s := (1.6 + 4.2 * pow(minf(1.0, t / 0.66), 0.8)) if t < 0.66 else 5.8 * sqrt(maxf(0.0, 1.0 - pow((t - 0.66) / 0.50, 2.4)))
		for x in range(-6, 7):
			for z in range(-6, 7):
				if Vector2(x, z).length() > s + 0.2: continue
				var pit := y % 2 == 0 and y > 1 and y < 11 and posmod(x - z + (y / 2) % 2 * 2, 4) == 0
				v.append({"x": x, "y": y0 + y, "z": z, "k": Palet.GEEL[0] if pit else (Palet.ROOD[1] if t > 0.72 and x - z > 0 else Palet.ROOD[2] if t > 0.3 else Palet.ROOD[3])})
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		for j in 6: Vorm.bx(v, roundi(cos(a) * j), y0 + 13 - maxi(0, j - 2), roundi(sin(a) * j), 2 if j < 3 else 1, 1, 2 if j < 3 else 1, Palet.LOOF[2 if j > 3 else 3])
	Vorm.tak(v, Vector3(0, y0 + 13, 0), Vector3(2, y0 + 17, -2), 0.0, Palet.LOOF[3])
	if k == 0: return v
	var stap := [0, 0, 1, -1][k] as int
	for q in [[4, 4, 1], [5, -2, -1], [-2, 5, -1]]:
		var n := v.size()
		Vorm.ell(v, q[0], 3.0, q[1], 2.3, 1.9, 2.3, Palet.HOUT[5], {"e": 2.2})
		for z: int in [-1, 1]:
			Vorm.bx(v, q[0] + z + stap * q[2], 0, q[1] - z, 1, 2, 1, Palet.HOUT[6])
			Vorm.bx(v, q[0] - z * 2, 0, q[1] - z * 2 - stap * q[2], 1, 2, 1, Palet.HOUT[6])
		for z: int in [-1, 1]: Vorm.tak(v, Vector3(q[0] + z + 1, 4, q[1] - z + 1), Vector3(q[0] + z * 2 + 2, 7, q[1] - z * 2 + 2), 0.0, Palet.HOUT[6])
		for q2 in v.slice(n):
			if q2["y"] == 3 and absi((q2["x"] - q2["z"]) - (q[0] - q[1])) == 2 and q2["x"] + q2["z"] >= q[0] + q[1] + 2: q2["k"] = Palet.WITHOUT[0]
	return v

# ------------------------------------------------------------------ de notendop

## Een halve notendop met een lieveheersbeestje als kapitein; het zeil is een sok. 0 vaart, 1 kijkt uit, 2 wiebelt, 3 plons,
## 4 drijft op zijn rug, 5 weer aan boord en spuugt water.
static func notendop(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-7, 8):
		for y in range(0, 6):
			for z in range(-5, 6):
				var d := Vector3(x / 7.3, (y - 5) / 5.6, z / 5.4).length()
				if d > 1.0 or (d < 0.78 and y > 1): continue
				var c: Color = Palet.HOUT[3 if (x + (y >> 1) + 40) % 4 else 4]
				if y == 5: c = Palet.HOUT[1]
				elif d < 0.84: c = Palet.HOUT[2]
				v.append({"x": x, "y": y + (roundi(-z * 0.4) if k == 2 else 0), "z": z, "k": c})
	# de mast met de sok: er is geen wind, dus hij hangt slap
	Vorm.bx(v, -4, 2, 0, 1, 18, 1, Palet.HOUT[4])
	Vorm.bx(v, -4, 18, 0, 1, 1, 6, Palet.HOUT[4])
	Vorm.bx(v, -4, 17, 1, 1, 1, 4, Palet.WITHOUT[0])
	Vorm.bx(v, -4, 11, 1, 1, 6, 4, Palet.MINT[2])
	Vorm.bx(v, -4, 15, 1, 1, 1, 4, Palet.MINT[0])
	Vorm.bx(v, -4, 10, 1, 1, 3, 6, Palet.MINT[2])
	var los := k in [3, 4]
	if k == 3:
		for i in 9:
			var a := TAU * i / 9.0
			Vorm.bx(v, 11 + roundi(cos(a) * 4), 1 + i % 3 * 3, 4 + roundi(sin(a) * 4), 1, 2, 1, Palet.WATER[0])
		return v
	var x0 := 11 if los else 0
	var z0 := 5 if los else 0
	var y0: int = [4, 7, 5, 0, -1, 4][k]
	var n := v.size()
	Vorm.ell(v, x0 + 1, y0 + 1, z0, 4.2, 4.3, 4.0, Palet.ROOD[2], {"e": 2.4, "ymin": maxi(0, y0 - 1)})
	for q in v.slice(n):
		var w := Vector3(q["x"] - x0 - 1, q["y"] - y0 - 1, q["z"] - z0)
		if [Vector3(-1.5, 4, 1), Vector3(1, 3.6, -2.4), Vector3(-0.5, 0.8, 4), Vector3(-2.5, 1.6, -3)].any(func(g): return w.distance_to(g) < 1.25): q["k"] = OOG
	n = v.size()
	Vorm.ell(v, x0 + 5, y0 + 1, z0, 2.2, 2.6, 2.7, OOG, {"e": 2.4, "ymin": maxi(0, y0 - 1)})
	for z: int in [-2, 1]:
		Vorm.bx(v, x0 + 7, y0 + 1, z0 + z, 1, 2, 2, Palet.WITHOUT[0])
		Vorm.bx(v, x0 + 7, y0 + 1, z0 + z + int(z < 0), 1, 1, 1, OOG)
		Vorm.bx(v, x0 + 5, y0 + 4, z0 + z + int(z < 0), 1, 2, 1, OOG)
	if k == 1: Vorm.tak(v, Vector3(5, y0 + 1, 3), Vector3(9, y0 + 5, 3), 0.0, OOG)
	if los:
		for i in 22:
			var a := TAU * i / 22.0
			Vorm.bx(v, x0 + 2 + roundi(cos(a) * 7), 0, z0 + roundi(sin(a) * 5), 1, 1, 1, Palet.WATER[0])
	if k == 5:
		for i in 7: Vorm.bx(v, 8 + i, y0 + roundi(4.0 * sin(i / 6.0 * PI)) + 1 - i / 3, 0, 1, 1, 1, Palet.WATER[1 if i % 2 else 0])
	return v

# ------------------------------------------------------------------ licht, bord, planten

## Dwaallichtjes. 0..3 zweven rond, 4 ze zoeken elkaar op, 5 een cirkel, 6 een lachend gezicht, 7 het knipoogt.
static func dwaallicht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(60, 48, false, Image.FORMAT_RGBA8)
	var gezicht: Array = []
	for i in 12: gezicht.append(Vector2(30 + 20.5 * sin(TAU * i / 12.0), 24 - 20.5 * cos(TAU * i / 12.0)))
	gezicht += [Vector2(23, 18), Vector2(37, 18), Vector2(20, 28), Vector2(25, 33), Vector2(31, 34), Vector2(37, 32), Vector2(41, 27)]
	for i in gezicht.size():
		var los := Vector2(6 + 48 * Ruis.punt(i, 1, 5), 5 + 38 * Ruis.punt(i, 2, 5))
		var a := TAU * (k / 4.0 + Ruis.punt(i, 3, 5))
		los += Vector2(cos(a) * 3.0, sin(a) * 2.2)
		var naar: Vector2 = gezicht[i]
		var groot := 0
		var plek: Vector2
		match k:
			4:
				plek = los.lerp(naar, 0.5)
				groot = 1 if i % 2 else 0
			5:
				if i >= 12: continue
				plek = naar
				groot = 1
			6, 7:
				plek = naar
				groot = 2 if i in [12, 13] else 1
			_:
				if i % 2: continue
				plek = los
				groot = [1, 2, 1, 0][(k + i / 2) % 4]
		if k == 7 and i == 13:
			for x in range(-3, 4):
				_licht(img, int(plek.x) + x, int(plek.y) + absi(x) / 2 - 1, Palet.LICHT)
				_licht(img, int(plek.x) + x, int(plek.y) + absi(x) / 2, Palet.VUUR)
			continue
		_vlam(img, roundi(plek.x), roundi(plek.y), groot)
	return Art.Plaat.new(img, -30, -24)

static func _licht(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _vlam(img: Image, x0: int, y0: int, groot: int) -> void:
	var r: float = [1.0, 2.0, 2.9][groot]
	for x in range(-3, 4):
		for y in range(-3, 4):
			var d := Vector2(x, y).length()
			if d <= r: _licht(img, x0 + x, y0 + y, Palet.LICHT if d < r - 0.8 else (Palet.LICHT_D if groot and d < r - 0.3 else Palet.VUUR))

## Het raadselbord: drie regels op een plank, onder een dakje van bast. Het kijkt naar rechts.
static func raadselbord(_p := {}) -> Array:
	var v: Array = []
	for z: int in [-8, 7]:
		Vorm.bx(v, -1, 0, z, 2, 22, 2, Palet.HOUT[4])
		Vorm.bx(v, -2, 0, z - 1, 4, 2, 4, Palet.HOUT[5])
	Vorm.bx(v, 0, 5, -7, 2, 16, 15, Palet.HOUT[3])
	Vorm.bx(v, 2, 6, -6, 1, 14, 13, Palet.PLEISTER[0])
	var breed := [[3, 4, 2], [2, 5, 2], [4, 3]]
	for r in 3:
		var z := 5
		for w: int in breed[r]:
			Vorm.bx(v, 2, 15 - r * 4, z - w + 1, 1, 2, w, Palet.HOUT[5])
			z -= w + 1
	# het dakje: bast met mos erop
	for j in 4:
		for z in range(-10, 10):
			for kant in 2:
				var mos := Ruis.vlek(z + 30.0, j * 2.0 + kant * 9.0, 4.0, 3) > 0.5
				Vorm.bx(v, -3 + j if kant == 0 else 5 - j, 21 + j, z, 1, 2, 1, Palet.MOS[2 + (j + z & 1)] if mos else Palet.HOUT[4 if j % 2 else 5])
	Vorm.bx(v, 1, 25, -10, 1, 1, 20, Palet.HOUT[3])
	return v

## Voor vooraan(): grote varenbladeren die van onder in beeld komen, in pixels getekend. n (bladeren), lang (px), zaad.
static func varen_voor(p := {}) -> Art.Plaat:
	var zaad: int = p.get("zaad", 1)
	var n: int = p.get("n", 5)
	var lang: float = p.get("lang", 46.0)
	var b := int(lang * 2.4)
	var h := int(lang * 1.1) + 4
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for i in n:
		var u := ((i * 3) % n + 0.5) / n * 2.0 - 1.0          # door elkaar, dan liggen ze over en onder elkaar
		var l := lang * (0.80 + 0.35 * Ruis.punt(i, 1, zaad))
		var voet := Vector2(b * 0.5 + u * 8.0, h + 2)
		var knie := voet + Vector2(u * l * 0.30, -l * (0.98 - 0.25 * absf(u)))
		var eind := voet + Vector2(u * l * 1.05, -l * (0.84 - 0.50 * absf(u)))
		var blad := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		var m := int(l * 2.2)
		for j in m + 1:
			var t := float(j) / m
			var q := voet.lerp(knie, t).lerp(knie.lerp(eind, t), t)
			var r := (knie - voet).lerp(eind - knie, t).normalized()
			var dwars := Vector2(-r.y, r.x)
			var tand := int(t * l / 3.2)
			var w := lang * 0.20 * pow(sin(PI * clampf(t * 0.84 + 0.15, 0.0, 1.0)), 0.8) * (1.0 - 0.45 * fposmod(t * l / 3.2, 1.0))
			for kant: float in [-1.0, 1.0]:
				for s in int(w * 2.0) + 1:
					var x := q + dwars * kant * s * 0.5 + r * s * 0.30
					var toon := 0.44 - 0.14 * t + (0.0 if dwars.y * kant < 0.0 else 0.16) + (0.13 if tand % 2 else 0.0)
					_licht(blad, int(x.x), int(x.y), Palet.tint(Palet.LOOF, clampf(toon, 0.0, 0.99)))
		for j in m + 1:
			var t := float(j) / m
			var q := voet.lerp(knie, t).lerp(knie.lerp(eind, t), t)
			_licht(blad, int(q.x), int(q.y), Palet.LOOF[1])
		var rand := blad.duplicate()                 # een donker randje, dan blijven de bladeren los van elkaar
		for x in b:
			for y in h:
				if blad.get_pixel(x, y).a > 0.5: continue
				for d: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
					var g := Vector2i(x, y) + d
					if g.x >= 0 and g.y >= 0 and g.x < b and g.y < h and blad.get_pixelv(g).a > 0.5: rand.set_pixel(x, y, Palet.LOOF[6])
		img.blend_rect(rand, Rect2i(0, 0, b, h), Vector2i.ZERO)
	return Art.Plaat.new(img, -b / 2, -h + 1)

## Tintelingen in de kring, 4 beeldjes: hier en daar flonkert iets.
static func tinteling(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(64, 34, false, Image.FORMAT_RGBA8)
	for i in 8:
		var f := posmod(k + i, 4)
		if f == 3: continue
		var x := 6 + int(52 * Ruis.punt(i, 1, 12))
		var y := 28 - int(20 * Ruis.punt(i, 2, 12)) - f * 2
		_licht(img, x, y, Palet.LICHT)
		if f == 1:
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _licht(img, x + d.x, y + d.y, Palet.WITHOUT[0])
	return Art.Plaat.new(img, -32, -22)
