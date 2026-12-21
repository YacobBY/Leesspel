# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de sterrenwacht: de toren met de open koepel, de grote kijker, het planetenmodel, de rolkaart, de raket
## van de kikker, en wat er aan de hemel staat. `beeld` kiest het bewegingsplaatje. Alles in dagkleuren; plek.gd maakt het nacht.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")

const OOG := Color("#4A3F47")
const L := Palet.LICHT
const LD := Palet.LICHT_D
const LV := Palet.VUUR
const LEEG := Color(0, 0, 0, 0)

static func tabel() -> Dictionary:
	return {"toren": toren, "kijker": kijker, "deurlamp": deurlamp, "deur": deur, "rolkaart": rolkaart, "voet": voet, "planeten": planeten, "raket": raket, "lanceerplank": lanceerplank,
		"ogenstruik": ogenstruik, "maan": maan, "kip": kip, "valster": valster, "fonkel": fonkel, "baken": baken, "lantaarn_laag": lantaarn,
		"sterrenbord": sterrenbord, "boeken": boeken, "mat_ster": mat}

# ------------------------------------------------------------------ de toren met de koepel

const A := 19            ## halve breedte van de toren
const HOEK := 4          ## zoveel is er van de hoeken af
const H := 28            ## zo hoog is de muur
const KR := 18.0         ## straal van de koepel
const SPLEET := 7        ## halve breedte van de opening
const AS := H + 9        ## hoogte van de spil van de kijker

static func _acht(x: int, z: int, a: int, c: int) -> int:
	return maxi(maxi(absi(x), absi(z)) - a, absi(x) + absi(z) - 2 * a + c)      # 0 = op de rand, < 0 = binnen

## `deel` "koepel" geeft alleen de koepel: die is nodig om te weten welk stuk van de kijker je ziet.
static func toren(p := {}) -> Array:
	var v: Array = []
	if p.get("deel", "") != "koepel": _muur(v)
	_koepel(v)
	return v

static func _muur(v: Array) -> void:
	for x in range(-A - 2, A + 3):
		for z in range(-A - 2, A + 3):
			for q: Array in [[0, 4, 1, Palet.STEEN], [H - 3, H, 1, Palet.WITHOUT]]:
				if _acht(x, z, A + q[2], HOEK) == 0 and (x > 0 or z > 0):
					for y in range(q[0], q[1]):
						var k: Color = q[3][1]
						if q[0] == 0:
							var u := x - z + (3 if y > 1 else 0)
							k = q[3][3] if y == 1 or posmod(u, 7) == 0 else q[3][2 if Ruis.punt(floori(u / 7.0), y >> 1, 4) < 0.5 else 1]
						elif y == q[0]: k = q[3][3]
						v.append({"x": x, "y": y, "z": z, "k": k})
			var d := _acht(x, z, A, HOEK)
			if d > 0: continue
			if d == 0 and (x > 0 or z > 0):
				for y in range(3, H - 2): v.append({"x": x, "y": y, "z": z, "k": _muurkleur(x, y, z)})
			if d <= 1: v.append({"x": x, "y": H - 1, "z": z, "k": Palet.WITHOUT[1]})
	# de deur zit in de linker muur (+z), met een halfronde bovenkant
	for x in range(-9, 8):
		for y in range(0, 26):
			var r := Vector2(x + 1, maxi(0, y - 16)).length()
			if r > 8.2: continue
			var rand := r > 6.6
			v.append({"x": x, "y": y, "z": A + 1, "k": Palet.STEEN[1 if (x + y) % 4 else 2] if rand else LEEG})
			if rand: continue
			v[-1] = {"x": x, "y": y, "z": A, "k": Palet.HOUT[6]}          # hierachter; het blad zelf is het losse ding "deur"
	Vorm.bx(v, -10, 0, A + 1, 19, 2, 5, Palet.STEEN[1])
	Vorm.bx(v, -8, 0, A + 6, 15, 1, 3, Palet.STEEN[2])

static func _muurkleur(x: int, y: int, z: int) -> Color:
	var u := x if z >= A - 1 else z + 60
	# hoekstenen om en om lang en kort
	var af := A - absi(x) if z >= A - HOEK + 1 and absi(x) < A else A - absi(z)
	if absi(x) + absi(z) >= 2 * A - HOEK or af < (5 if (y / 4) % 2 else 8):
		return Palet.STEEN[2] if y % 4 == 3 else (Palet.STEEN[0] if (y / 4) % 2 else Palet.STEEN[1])
	var vlek := Ruis.wolk(u, y, 9.0, 6)
	if vlek > 0.66:
		return Palet.PLEISTER[3] if y % 3 == 0 or posmod(u + (2 if y / 3 % 2 else 0), 5) == 0 else Palet.PLEISTER[2]
	return Palet.PLEISTER[0] if vlek > 0.36 else Palet.PLEISTER[1]

static func _koepel(v: Array) -> void:
	# de ring waar de koepel op draait
	for x in range(-19, 20):
		for z in range(-19, 20):
			var d := Vector2(x, z).length()
			if d <= 19.2 and d > 16.5:
				for y in 3: v.append({"x": x, "y": H + y, "z": z, "k": Palet.GEEL[3] if y == 1 and posmod(x - z, 4) == 0 else Palet.GEEL[4 if y == 0 else 2]})
			elif d <= 16.5: v.append({"x": x, "y": H, "z": z, "k": LV})
	var y0 := H + 3
	for x in range(-18, 19):
		for z in range(-18, 19):
			for y in 19:
				var d := Vector3(x, y * 0.98, z).length()
				if d > KR + 0.2 or d < KR - 2.6: continue
				var open := absi(x) <= SPLEET and z > -7
				if open: continue
				var k: Color
				if d < KR - 1.0:
					# de binnenkant, waar licht brandt
					k = LD if y < 13 and fposmod(rad_to_deg(atan2(z, x)), 30.0) > 5.0 else LV
				elif absi(x) <= SPLEET + 1 and z > -8: k = Palet.GEEL[2]              # koperen rand langs de opening
				else:
					# naden: zeven banen van de top naar de ring
					var hk := rad_to_deg(atan2(z, x))
					var naad := y < 16 and absf(sin(deg_to_rad(hk - roundf(hk / 30.0) * 30.0))) * Vector2(x, z).length() < 0.55
					k = Palet.WITHOUT[2] if naad or y == 7 else Palet.WITHOUT[0]
				v.append({"x": x, "y": y0 + y, "z": z, "k": k})
	Vorm.ell(v, 0, y0 + 19.5, -10, 1.6, 2.2, 1.6, Palet.GEEL[2])

## Een buis van a naar b; r(t) = straal en kl(t, d) = kleur, met t = 0 .. 1 langs de buis en d = 0 .. 1 vanaf het midden.
static func _buis(v: Array, a: Vector3, b: Vector3, r: Callable, kl: Callable, groot: float) -> void:
	var ab := b - a
	var l2 := ab.length_squared()
	var lo := a.min(b) - Vector3.ONE * (groot + 1.0)
	var hi := a.max(b) + Vector3.ONE * (groot + 1.0)
	for x in range(floori(lo.x), ceili(hi.x) + 1):
		for y in range(floori(lo.y), ceili(hi.y) + 1):
			for z in range(floori(lo.z), ceili(hi.z) + 1):
				var q := Vector3(x, y, z)
				var t := (q - a).dot(ab) / l2
				if t < 0.0 or t > 1.0: continue
				var d := (q - (a + ab * t)).length()
				var s: float = r.call(t)
				if d > s or d < s - 2.6 and t > 0.03 and t < 0.955: continue
				v.append({"x": x, "y": y, "z": z, "k": kl.call(t, d / s)})

const LANG := 50.0
const STAND := [52.0, 30.0, 8.0, 0.0, 0.0, 0.0, 0.0, 0.0]        ## hoe hoog de kijker wijst, in graden, per beeldje

static func _kijkbuis(beeld: int) -> Array:
	var v: Array = []
	var e := deg_to_rad(STAND[beeld])
	var r := Vector3(0, sin(e), cos(e))
	var as_ := Vector3(0, AS, 0)
	var straal := func(t: float) -> float:
		if t > 0.90: return 7.4
		if t > 0.62: return 6.0
		if t > 0.58: return 6.6
		if t > 0.30: return 5.0
		if t > 0.26: return 5.6
		return 4.2
	var kleur := func(t: float, d: float) -> Color:
		if t > 0.985: return _lens(d, beeld)
		if t > 0.955: return Palet.GEEL[1]
		if t > 0.90 or (t > 0.58 and t <= 0.62) or (t > 0.26 and t <= 0.30): return Palet.GEEL[2]
		return Palet.BLAUW[2] if t > 0.62 else (Palet.BLAUW[3] if t > 0.30 else Palet.BLAUW[4])
	_buis(v, as_ - r * 10.0, as_ + r * LANG, straal, kleur, 7.4)
	# het zoekertje: een klein kijkertje boven op het grote
	var op := Vector3(0, cos(e), -sin(e)) * 7.6
	_buis(v, as_ + r * 20.0 + op, as_ + r * 34.0 + op, func(_t: float) -> float: return 1.7,
		func(t: float, _d: float) -> Color: return Palet.GEEL[2] if t < 0.14 or t > 0.86 else Palet.ROOD[1], 1.7)
	if beeld >= 3: _oogvak(v, beeld)
	return v

static func _lens(d: float, beeld: int) -> Color:
	if d > 0.80: return Palet.GEEL[3]
	if beeld >= 3: return Palet.WITHOUT[0]
	return Palet.WATER[1] if d < 0.35 else Palet.WATER[2]

## Als de kijker omlaag wijst, zie je wie er aan de andere kant zit te kijken: een heel groot oog.
## 3 dicht, 4 open, 5 kijkt naar links, 6 kijkt naar rechts, 7 half dicht (het lacht)
static func _oogvak(v: Array, beeld: int) -> void:
	var z0 := -1000
	for q in v: z0 = maxi(z0, q["z"])
	for q in v:
		if q["z"] < z0 - 1: continue
		var m := Vector2(q["x"], q["y"] - AS)
		if m.length() > 5.9: continue
		var k: Color = Palet.WITHOUT[0]
		var kijk: Vector2 = [Vector2.ZERO, Vector2(0, -0.4), Vector2(-2.2, -0.6), Vector2(2.2, -0.6), Vector2(0, 0)][beeld - 3]
		var i := (m - kijk).length()
		if i < 1.7: k = OOG
		elif i < 3.4: k = Palet.MINT[3]
		elif i < 3.9: k = Palet.MINT[5]
		if (m - kijk - Vector2(1.0, 1.2)).length() < 0.8: k = Palet.WITHOUT[0]
		var lid := Palet.HERFST[1]
		if beeld == 3: k = lid if m.y > -1.6 or m.y < -2.6 else OOG
		elif beeld == 7 and (m.y > 1.6 - absf(m.x) * 0.2 or m.y < -2.2 - absf(m.x) * 0.1): k = lid if absf(m.y - 1.6) > 0.7 else Palet.HERFST[3]
		elif m.y > 4.4: k = lid
		q["k"] = k

## Alleen het stuk van de kijker dat je ziet: de rechterhelft van de koepel zit ervoor.
static func kijker(p := {}) -> Art.Plaat:
	var beeld := int(p.get("beeld", 0))
	var buis := _kijkbuis(beeld)
	var koepel: Array = []
	_koepel(koepel)
	var los := Art.bak(koepel, false)
	var samen_ := Art.bak(koepel + buis, false)
	var kaal := Art.bak(buis, false)
	var rond := Art.bak(buis, true)
	var uit := rond.img.duplicate() as Image
	var zicht := func(x: int, y: int) -> bool:           # (x, y) ten opzichte van het voetpunt
		var a := _pix(kaal, x, y)
		if a.a < 0.5: return false
		return _pix(samen_, x, y) != _pix(los, x, y)
	for y in uit.get_height():
		for x in uit.get_width():
			if uit.get_pixel(x, y).a < 0.5: continue
			var q := Vector2i(x + rond.dx, y + rond.dy)
			if zicht.call(q.x, q.y): continue
			var naast: bool = _pix(kaal, q.x, q.y).a < 0.5 and (zicht.call(q.x, q.y + 1) or zicht.call(q.x, q.y - 1) or zicht.call(q.x + 1, q.y) or zicht.call(q.x - 1, q.y))
			if not naast: uit.set_pixel(x, y, LEEG)
	return knip(Art.Plaat.new(uit, rond.dx, rond.dy))

static func _pix(p: Art.Plaat, x: int, y: int) -> Color:
	x -= p.dx
	y -= p.dy
	return p.img.get_pixel(x, y) if x >= 0 and y >= 0 and x < p.img.get_width() and y < p.img.get_height() else LEEG

## Haalt de lege randen van een plaatje weg.
static func knip(p: Art.Plaat) -> Art.Plaat:
	var r := p.img.get_used_rect()
	if r.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(p.img.get_region(r), p.dx + r.position.x, p.dy + r.position.y)

## Lampje aan een krul boven de deur.
static func deurlamp(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 8, 0, 1, 1, 4, Palet.HOUT[5])
	Vorm.bx(v, 0, 6, 4, 1, 3, 1, Palet.HOUT[5])
	Vorm.bx(v, -1, 5, 3, 3, 1, 3, Palet.GEEL[3])
	Vorm.bx(v, -1, 2, 3, 3, 3, 3, L)
	Vorm.bx(v, -1, 1, 3, 3, 1, 3, Palet.GEEL[4])
	return v

## De deur, los van de toren. 0 dicht, 1 open, 2 en 3 een spook (boe!), 4 het laken glijdt eraf, 5 en 6 het is een kuiken
static func deur(p := {}) -> Art.Plaat:
	var beeld := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-8, 7):
		for y in range(0, 25):
			if Vector2(x + 1, maxi(0, y - 16)).length() > 6.6: continue
			var k := _deurkleur(x, y)
			if beeld > 0: k = LV if y < 1 else (LD if posmod(x, 5) else LV)
			v.append({"x": x, "y": y, "z": 0, "k": k})
	if beeld == 0:
		Vorm.bx(v, 2, 10, 1, 1, 2, 1, Palet.GEEL[2])
		return Art.bak(v)
	# het deurblad staat naar buiten open
	for x in range(-8, 7):
		for y in range(0, 25): if Vector2(x + 1, maxi(0, y - 16)).length() <= 6.6: v.append({"x": -8, "y": y, "z": x + 9, "k": _deurkleur(x, y)})
	if beeld == 1: return Art.bak(v)
	var w: Array = []
	var op := 1 if beeld in [3, 6] else 0
	if beeld in [4, 5, 6]:
		Vorm.ell(w, 0, 5 + op, 0, 4.4, 4.4, 4.2, Palet.GEEL[1], {"e": 2.2, "ymin": 1})
		Vorm.ell(w, 1, 11 + op, 0, 3.8, 3.8, 3.8, Palet.GEEL[1], {"e": 2.2})
		Vorm.bx(w, -1, 14 + op, 0, 1, 2, 1, Palet.GEEL[2])
		for z: int in [-5, 4]: Vorm.bx(w, -1, 5 + 2 * op, z, 3, 3, 1, Palet.GEEL[2])
		if beeld == 4: Vorm.ell(w, -1, 15, 0, 5.0, 2.6, 5.0, Palet.WITHOUT[0], {"e": 2.4, "ymin": 13})
		if beeld > 3: Vorm.ell(w, -3, 1, 0, 3.0, 2.0, 6.4, Palet.WITHOUT[1], {"e": 2.4, "ymin": 0})
	else:
		Vorm.cil(w, 0, 2 + op, 0, 5.2, 9, Palet.WITHOUT[0], 4.8)
		Vorm.ell(w, 0, 11 + op, 0, 5.0, 5.2, 5.0, Palet.WITHOUT[0], {"e": 2.2, "ymin": 11 + op})
		for q in w:
			if q["y"] == 2 + op and posmod(q["x"] - q["z"], 5) < 2: q["y"] = 3 + op
		if beeld == 3: for z: int in [-7, 5]: Vorm.bx(w, 1, 9, z, 2, 5, 3, Palet.WITHOUT[0])
	for z: int in [-3, 1]: Vorm.bx(w, 0, 0, z, 4, 1, 3, Palet.HERFST[2])
	for _i in 3: w = Art.kwartslag(w)                          # hij kijkt naar buiten, naar +z
	var ver := 4 if beeld == 2 else 6
	for q in w: v.append({"x": q["x"] - 1, "y": q["y"], "z": q["z"] + ver, "k": q["k"]})
	var uit := Art.bak(v)
	# zijn gezicht, in pixels: hij kijkt naar het terras
	var o := Vector2i((-1 - ver) * 2 - 3 - uit.dx, -1 + ver - 2 * ((11 if beeld < 4 else 10) + op) - uit.dy)
	if beeld < 4:
		for s: int in [-6, 5]:
			for y in range(-3, 4): for x in range(-1, 2): if absi(y) < 3 or x == 0: uit.img.set_pixel(o.x + s + x, o.y + y, OOG)
		if beeld == 3: for y in range(5, 11): for x in range(-2, 3): if (absi(x) < 2 or y in [6, 7, 8, 9]): uit.img.set_pixel(o.x + x, o.y + y, OOG if y < 9 else Palet.ROZE[3])
	else:
		for s: int in [-5, 5]:
			for y in range(-1, 3): for x in 2: uit.img.set_pixel(o.x + s + x, o.y + y, OOG)
			uit.img.set_pixel(o.x + s + 1, o.y - 1, Palet.WITHOUT[0])
			for x in range(-1, 2): uit.img.set_pixel(o.x + s + x + signi(s) * 2, o.y + 5, Palet.ROZE[2])
		for q: Array in [[-1, 2, 4], [-2, 3, 6], [-1, 4, 4]]: for x in q[2]: uit.img.set_pixel(o.x + q[0] + x, o.y + q[1], Palet.HERFST[2] if q[1] < 4 else Palet.HERFST[3])
	return uit

static func _deurkleur(x: int, y: int) -> Color:
	var k: Color = Palet.BLAUW[2] if posmod(x, 3) else Palet.BLAUW[3]
	if y in [5, 14]: k = Palet.GEEL[4]
	var r := Vector2(x + 1, y - 18).length()
	if r < 2.6: return L                                        # een rond raampje waar licht brandt
	return Palet.GEEL[3] if r < 3.6 else k

# ------------------------------------------------------------------ de sterrenkaart aan de muur

const KB := 13           ## halve breedte van de kaart
const KH := 21           ## hoogte
## een vis: van de bek langs de rug naar de staart en terug; de laatste drie sterren zijn belletjes
const STERREN := [[9, 9], [4, 14], [-2, 14], [-6, 10], [-10, 14], [-10, 5], [-6, 9], [-2, 5], [4, 5], [5, 11], [10, 14], [8, 17], [-7, 17]]
const LIJNEN := [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [8, 0]]

## De kaart hangt aan een rol, op de rechter muur (+x). 0 hangt, 1 wordt uitgetrokken, 2 en 3 schiet omhoog, 4 opgerold: erachter staan
## drie kazen als manen op een plank, 5 de hamster hapt, 6 hij ziet je, 7 hij lacht en zijn wangen zijn bol
static func rolkaart(p := {}) -> Array:
	var beeld := int(p.get("beeld", 0))
	var v: Array = []
	var onder: int = [1, -2, 7, 13, 17, 17, 17, 17][beeld]
	if beeld >= 2: _kaasplank(v, beeld)
	for z in range(-KB, KB + 1):
		for y in range(onder, KH):
			var k: Color = Palet.BLAUW[4]
			if absi(z) == KB or y == onder: k = Palet.ZAND[1]
			else:
				var yy := y - onder
				if _op_lijn(z, yy): k = Palet.BLAUW[1]
				for s: Array in STERREN:
					var d := absi(z - s[0]) + absi(yy - s[1])
					if d == 0: k = Palet.GEEL[1]
					
			v.append({"x": 1, "y": y, "z": z, "k": k})
	Vorm.bx(v, 1, onder - 1, -KB - 1, 2, 1, 2 * KB + 3, Palet.HOUT[3])
	if beeld < 2: Vorm.bx(v, 2, onder - 4, 0, 1, 3, 1, Palet.ROOD[2])
	else: Vorm.bx(v, 2, onder - 3, 0, 1, 2, 1, Palet.ROOD[2])
	var dik := 2 if beeld < 2 else 4
	Vorm.cil(v, 2, KH, 0, 0.5, 1, Palet.HOUT[3])
	Vorm.bx(v, 0, KH + (0 if beeld < 2 else -2), -KB - 2, dik + 1, dik + (0 if beeld < 2 else 1), 2 * KB + 5, Palet.HOUT[2])
	if beeld >= 2: Vorm.verf(v, 1, 9, KH - 2, KH + 9, -KB, KB, Palet.BLAUW[4])
	for z: int in [-KB - 3, KB + 3]: Vorm.bx(v, 0, KH - 1, z, 3, 3, 1, Palet.GEEL[3])
	return v

static func _op_lijn(z: int, y: int) -> bool:
	for q: Array in LIJNEN:
		var a := Vector2(STERREN[q[0]][0], STERREN[q[0]][1])
		var b := Vector2(STERREN[q[1]][0], STERREN[q[1]][1])
		var n := int(maxf(absf(a.x - b.x), absf(a.y - b.y)))
		for i in n + 1:
			var c := a.lerp(b, float(i) / n).round()
			if int(c.x) == z and int(c.y) == y: return true
	return false

static func _kaasplank(v: Array, beeld: int) -> void:
	for z in range(-KB, KB + 1):
		for y in range(1, KH): v.append({"x": 0, "y": y, "z": z, "k": Palet.HOUT[5] if y % 5 else Palet.HOUT[6]})
	Vorm.bx(v, 0, 1, -KB, 5, 2, 2 * KB + 1, Palet.HOUT[2])
	# vol, half en een dun maantje; de kaart rolt er nog overheen, dus alleen wat eronder uit komt
	var tot: int = 7 if beeld == 2 else (13 if beeld == 3 else 99)
	for i in 3:
		var cz: int = [-8, 1, 9][i]
		for z in range(-4, 5):
			for y in range(-4, 5):
				var m := Vector2(z, y).length()
				if m > 4.3 or 7 + y >= tot: continue
				if i == 1 and z > 0: continue
				if i == 2 and (Vector2(z - 2.4, y).length() < 4.4 or beeld >= 5): continue
				var gat := [z, y] in [[-2, 1], [1, 2], [2, -2], [-1, -2], [-3, -1]]
				v.append({"x": 1, "y": 7 + y, "z": cz + z, "k": Palet.GEEL[3] if m > 3.3 else Palet.GEEL[4 if gat else 1]})
				if m > 3.3: v.append({"x": 0, "y": 7 + y, "z": cz + z, "k": Palet.GEEL[4]})
	if beeld < 5: return
	# de hamster die de laatste op heeft
	var bont := Palet.HERFST[1]
	var w := 1.0 if beeld == 7 else 0.0
	Vorm.ell(v, 3, 6, 8, 3.0, 4.6, 4.2, bont, {"e": 2.4, "ymin": 3})
	Vorm.ell(v, 4, 10, 8, 3.2, 3.4, 4.4 + w, bont, {"e": 2.6})
	Vorm.verf(v, 5, 9, 3, 9, 5, 11, Palet.WITHOUT[0])
	for z: int in [4, 10]: Vorm.bx(v, 3, 13, z, 1, 2, 2, Palet.HERFST[3])
	for z: int in [6, 10]:
		if beeld != 7: Vorm.oog(v, 10, z, 2 if beeld == 6 else 1, OOG)
		else: Vorm.oog(v, 11, z, 1, Palet.HERFST[4])
	Vorm.bx(v, 7, 9, 8, 1, 1, 1, Palet.ROZE[3])
	if beeld != 7:
		for z in range(6, 11): Vorm.bx(v, 7, 5 + absi(z - 8) / 2, z, 1, 2, 1, Palet.GEEL[2])
	else:
		for z: int in [3, 12]: Vorm.ell(v, 5, 8, z, 2.0, 2.0, 1.6, Palet.WITHOUT[0], {"e": 2.4})

# ------------------------------------------------------------------ het planetenmodel

const ZON_Y := 21

static func voet(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 9.0, 2, Palet.STEEN[2])
	Vorm.cil(v, 0, 2, 0, 7.5, 2, Palet.STEEN[1])
	for x in range(-9, 10):
		for z in range(-9, 10):
			if Vector2(x, z).length() <= 7.6 and Vector2(x, z).length() > 6.0 and posmod(roundi(rad_to_deg(atan2(z, x)) / 15.0), 2) == 0: v.append({"x": x, "y": 4, "z": z, "k": Palet.GEEL[2]})
	Vorm.cil(v, 0, 4, 0, 3.4, 3, Palet.GEEL[3], 2.2)
	Vorm.cil(v, 0, 7, 0, 1.6, 6, Palet.GEEL[2])
	Vorm.cil(v, 0, 9, 0, 2.6, 1, Palet.GEEL[4])
	return v

const RONDE := 24
## 0 .. 23 een rondje; 24 .. 27 de planeet met de ring draait haar ring rond als een hoepel.
static func planeten(p := {}) -> Art.Plaat:
	var beeld := int(p.get("beeld", 0))
	var hoep := beeld - RONDE if beeld >= RONDE else -1
	var t := 0.0 if hoep >= 0 else float(beeld) / RONDE
	var v: Array = []
	Vorm.cil(v, 0, 13, 0, 1.6, 4, Palet.GEEL[2])
	Vorm.cil(v, 0, 14, 0, 3.0, 1, Palet.GEEL[3])
	Vorm.ell(v, 0, ZON_Y, 0, 4.4, 4.4, 4.4, LD, {"e": 2.0})
	for q in v:
		if q["y"] >= ZON_Y - 4 and (q["x"] * 3 + q["y"] * 2 + q["z"] * 5 + 90) % 13 == 0: q["k"] = LV
		elif q["y"] >= ZON_Y + 2: q["k"] = L
	# [afstand, ronden, beginhoek, straal, hoogte, kleurenrij, tint]
	var wie := [[8.0, 3, 170.0, 1.9, 15, Palet.ROOD, 1], [12.0, 2, 112.0, 2.9, 17, Palet.BLAUW, 2], [16.5, 1, -8.0, 4.6, 19, Palet.LILA, 2]]
	var gezicht := Vector3.ZERO
	for i in 3:
		var q: Array = wie[i]
		var hk := deg_to_rad(q[2] - 360.0 * t * q[1])
		var c := Vector3(cos(hk) * q[0], q[4], sin(hk) * q[0])
		if i == 2 and hoep >= 0: c += Vector3([1.2, 0, -1.2, 0][hoep], [0, 1, 0, 1][hoep], [-1.2, 0, 1.2, 0][hoep])
		var voetje: int = q[4] - (6 if i else 3)
		Vorm.tak(v, Vector3(0, 14, 0), Vector3(c.x, 14, c.z), 0.4, Palet.GEEL[3])
		Vorm.tak(v, Vector3(c.x, 14, c.z), Vector3(c.x, c.y, c.z), 0.4, Palet.GEEL[3])
		var n := v.size()
		Vorm.ell(v, c.x, c.y, c.z, q[3], q[3], q[3], q[5][q[6]], {"e": 2.0})
		for j in range(n, v.size()):
			var y: int = v[j]["y"] - roundi(c.y)
			if i == 2 and y in [3, 0, -3]: v[j]["k"] = Palet.LILA[1]
			if i == 1 and Ruis.vlek(v[j]["x"] - c.x + 20.0, y * 1.4 + v[j]["z"] - c.z, 3.0, 5) > 0.66: v[j]["k"] = Palet.GRAS[2]
			if i == 0 and y == 0: v[j]["k"] = Palet.ROOD[2]
		if i == 1:
			var m := hk * 1.0 + deg_to_rad(360.0 * t * 4.0)
			Vorm.ell(v, c.x + cos(m) * 5.0, c.y + 1, c.z + sin(m) * 5.0, 1.1, 1.1, 1.1, Palet.WITHOUT[0])
		if i == 2:
			gezicht = c
			var schuin: Vector2 = Vector2(0.44, 0.16) if hoep < 0 else [Vector2(0.50, 0.06), Vector2(0.42, 0.42), Vector2(0.06, 0.50), Vector2(0.10, 0.10)][hoep]
			var schuif: Vector2 = Vector2.ZERO if hoep < 0 else [Vector2(-1.6, 0.6), Vector2(0.6, -1.6), Vector2(1.6, -0.6), Vector2(-0.6, 1.6)][hoep]
			for a in 96:
				var w := TAU * a / 96.0
				for r: float in [7.4, 8.2]:
					var rx := cos(w) * r + schuif.x
					var rz := sin(w) * r + schuif.y
					v.append({"x": roundi(c.x + rx), "y": roundi(c.y - (1 if hoep >= 0 else 0) + rx * schuin.x + rz * schuin.y), "z": roundi(c.z + rz), "k": Palet.GEEL[1 if r < 8.0 else 2]})
	var uit := Art.bak(v)
	if hoep < 0: return uit
	# haar gezicht, in pixels
	var o := Vector2i(roundi((gezicht.x - gezicht.z) * 2.0) - uit.dx, roundi(gezicht.x + gezicht.z - gezicht.y * 2.0) - uit.dy)
	for s: int in [-5, 4]:
		for y in 3: uit.img.set_pixel(o.x + s, o.y - 4 + y, OOG)
		uit.img.set_pixel(o.x + s + 1, o.y - 4, OOG)
		uit.img.set_pixel(o.x + s + 1, o.y - 2, OOG)
		uit.img.set_pixel(o.x + s + 1, o.y - 3, Palet.WITHOUT[0])
	for q: Array in [[-2, -1], [-1, 0], [0, 0], [1, 0], [2, -1]]: uit.img.set_pixel(o.x + q[0], o.y + q[1], Palet.LILA[5])
	return uit

# ------------------------------------------------------------------ de raket van de kikker

static func lanceerplank(_p := {}) -> Array:
	var v: Array = []
	for x in range(-9, 10):
		for z in range(-9, 10):
			if Vector2(x, z).length() > 9.3: continue
			v.append({"x": x, "y": 1, "z": z, "k": Palet.HOUT[1] if posmod(x, 4) else Palet.HOUT[3]})
			if Vector2(x, z).length() > 7.6: v.append({"x": x, "y": 0, "z": z, "k": Palet.HOUT[4]})
			if Vector2(x, z).length() < 4.0: v[-1 if Vector2(x, z).length() <= 7.6 else -2]["k"] = Palet.HOUT[5]
	return v

## 0 staat klaar, 1 en 2 pfff: alleen een rookwolkje, 3 en 4 vuur, 5 aan een parachute, 6 de punt is open: de kikker met een vergiet op
static func raket(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var y := 4
	var wit := Palet.WITHOUT
	var rood := Palet.ROOD
	for q in [[0, -1], [-1, 0], [1, 0], [0, 1]]:
		for i in 9:
			var ver := 8 - (i * 4) / 9
			for r in range(4, ver + 1):
				var j := y - 3 + i
				if j >= 0 and not (i > 5 and r > 6): Vorm.bx(v, q[0] * r, j, q[1] * r, 1, 1, 1, rood[2 if r < ver else 1])
	Vorm.cil(v, 0, y - 2, 0, 3.0, 2, Palet.STEEN[4])
	Vorm.cil(v, 0, y, 0, 4.0, 3, wit[1], 5.0)
	Vorm.cil(v, 0, y + 3, 0, 5.2, 12, wit[0])
	for w in v:
		if w["y"] in [y + 4, y + 13] and Vector2(w["x"], w["z"]).length() > 4.2: w["k"] = rood[1]
	Vorm.cil(v, 0, y + 15, 0, 5.0, 1, rood[2])
	# een patrijspoort en een lap die erop genaaid is
	for w in v:
		if w["y"] < y + 4: continue
		var u := Vector2(w["z"] - w["x"], (w["y"] - y - 9) * 1.35)
		if w["x"] + w["z"] > 2 and u.length() < 4.6: w["k"] = Palet.GEEL[3] if u.length() > 3.2 else (Palet.WATER[1] if u.x < 0.0 and u.y > 0.0 else Palet.BLAUW[3])
	Vorm.verf(v, 5, 6, y + 5, y + 7, -4, -2, Palet.GEEL[1])
	if k == 6: _kikkerkop(v, y + 16)
	else:
		Vorm.cil(v, 0, y + 16, 0, 5.0, 4, rood[1], 3.8)
		Vorm.cil(v, 0, y + 20, 0, 3.4, 4, rood[1], 1.4)
		Vorm.bx(v, 0, y + 24, 0, 1, 2, 1, Palet.GEEL[2])
	if k in [1, 2]:
		for i in 5:
			var w := i * 1.35 + k
			var ver := 5.5 + k * 2.2
			Vorm.ell(v, cos(w) * ver, 2.0 + (i % 2) * k, sin(w) * ver, 2.6 + 0.7 * k, 2.4 + 0.6 * k, 2.6 + 0.7 * k, wit[i % 2], {"e": 2.0, "ymin": 0})
	if k in [3, 4]:
		for i in 10 + (k - 3) * 3: Vorm.cil(v, 0, y - 3 - i, 0, maxf(0.6, 3.2 - i * 0.26 + (k - 3) * 0.3), 1, L if i < 4 else (LD if i < 8 else LV))
	if k == 5:
		for x in range(-14, 15):
			for z in range(-14, 15):
				for yy in range(0, 10):
					var d := Vector3(x, yy * 1.45, z).length()
					if d > 14.0 or d < 12.2: continue
					v.append({"x": x, "y": y + 38 + yy, "z": z, "k": [Palet.BLAUW[1], wit[0]][posmod(floori(rad_to_deg(atan2(z, x)) / 30.0), 2)]})
		for q in [[-9, 9], [9, 9], [9, -9], [-12, 0]]: Vorm.tak(v, Vector3(0, y + 25, 0), Vector3(q[0], y + 38, q[1]), 0.3, wit[2])
	return v

static func _kikkerkop(v: Array, y: int) -> void:
	var g := Palet.GRAS
	Vorm.ell(v, 0, y + 2, 0, 4.6, 4.4, 4.6, g[3], {"e": 2.4, "ymin": y})
	Vorm.verf(v, 2, 9, y, y + 3, -3, 3, Palet.WEI[0])
	Vorm.ell(v, 0.5, y + 7, 0, 5.4, 3.8, 6.4, g[2], {"e": 2.6})
	Vorm.verf(v, 3, 9, y + 5, y + 5, -5, 5, g[6])
	# het vergiet als helm, scheef op het hoofd
	var n := v.size()
	Vorm.ell(v, -1, y + 11, 0, 5.6, 4.4, 6.0, Palet.STEEN[1], {"e": 2.2, "ymin": y + 10})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if q["y"] > y + 10 and posmod(q["x"] + q["y"], 3) == 0 and posmod(q["z"] + q["y"], 3) == 0: q["k"] = Palet.STEEN[5]
	for z: int in [-8, 6]: Vorm.bx(v, -2, y + 10, z, 2, 1, 3, Palet.STEEN[2])
	# grote ogen onder de rand
	for z: int in [-5, 2]:
		Vorm.bx(v, 4, y + 7, z, 3, 4, 4, g[2])
		Vorm.bx(v, 7, y + 7, z, 1, 3, 4, Palet.WITHOUT[0])
		Vorm.bx(v, 7, y + 7, z + 1, 1, 2, 2, OOG)

# ------------------------------------------------------------------ de struik vol ogen

const OGEN := [[34, 14, 2], [15, 22, 2], [51, 23, 2], [32, 29, 2]]
## 0 een struik, 1 een paar ogen, 2 ze knipperen, 3 allemaal, 4 om de beurt dicht, 5 allemaal scheel, 6 allemaal dicht
static func ogenstruik(p := {}) -> Art.Plaat:
	var beeld := int(p.get("beeld", 0))
	var s := Art.bak(Natuur.struik({"zaad": 4, "maat": 1.0, "bloem": Palet.ROZE[1]}))
	var img := s.img.duplicate() as Image
	if beeld > 0:
		for i in OGEN.size():
			if beeld < 3 and i > 0: break
			var q: Array = OGEN[i]
			var dicht: bool = beeld in [2, 6] or (beeld == 4 and i % 2 == 0)
			for kant: int in [-1, 1]:
				var cx: int = q[0] + kant * (2 + q[2])
				_oogbal(img, cx, q[1], q[2], dicht, -kant if beeld == 5 else 0)
	return Art.Plaat.new(img, s.dx, s.dy)

static func _oogbal(img: Image, cx: int, cy: int, r: int, dicht: bool, scheel: int) -> void:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if absi(x) + absi(y) > r + (r - 1): continue
			if cx + x < 0 or cy + y < 0 or cx + x >= img.get_width() or cy + y >= img.get_height() or img.get_pixel(cx + x, cy + y).a < 0.5: continue
			if dicht:
				if y == 0: img.set_pixel(cx + x, cy + y, Palet.NAALD[5].darkened(0.35))
				continue
			var pupil := (x == scheel * (r - 1) or (r == 2 and x == scheel * (r - 1) - 1 + (1 if scheel < 0 else 0))) and absi(y) <= r - 1 and (r > 1 or y == 0)
			img.set_pixel(cx + x, cy + y, OOG if pupil else L)

# ------------------------------------------------------------------ aan de hemel (in pixels)

## De maan met een wolkje. 0 gewoon, 1 ogen open, 2 gaapt, 3 trekt de wolk op, 4 tot de neus, ogen dicht, 5 slaapt met een belletje
static func maan(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(72, 52, false, Image.FORMAT_RGBA8)
	var c := Vector2(36, 20)
	for y in 52:
		for x in 72:
			var d := Vector2(x, y).distance_to(c)
			if d > 16.3: continue
			var m := (Vector2(x, y) - c) / 16.3
			var kl := Color("#FFF5D6")
			if (m - Vector2(0.30, -0.26)).length() > 1.02: kl = Color("#F2E3C4")
			if (m - Vector2(0.42, -0.36)).length() > 1.30: kl = Color("#E2CFB6")
			for q in [Vector3(-0.42, -0.42, 0.17), Vector3(0.52, 0.34, 0.20), Vector3(-0.60, 0.22, 0.12), Vector3(0.34, -0.62, 0.11), Vector3(-0.1, 0.62, 0.14)]:
				if (m - Vector2(q.x, q.y)).length() < q.z: kl = Color("#EBD9B4") if kl != Color("#E2CFB6") else Color("#D4BFA8")
			img.set_pixel(x, y, kl)
	var donker := Color("#8A6F72")
	if k > 0:
		for s: int in [-6, 6]:
			var ox := 36 + s
			if k in [1, 2, 3]:
				var open: Array = [".XX.", "XXoX", "XXXX", ".XX."] if k != 2 else ["....", "X..X", ".XX.", "...."]
				for y in 4:
					for x in 4: if open[y][x] != ".": img.set_pixel(ox - 2 + x, 15 + y, donker if open[y][x] == "X" else Palet.WITHOUT[0])
			else:
				for q: Array in [[-2, 0], [-1, 1], [0, 1], [1, 0]]: img.set_pixel(ox + q[0], 17 + q[1], donker)
			for x in 3: img.set_pixel(ox - 1 + x + signi(s) * 3, 21, Palet.ROZE[2])
		if k == 2:
			for y in 6:
				for x in 7: if Vector2(x - 3, (y - 2.5) * 1.1).length() < 3.2: img.set_pixel(33 + x, 23 + y, donker if y < 4 else Palet.ROOD[1])
		elif k in [1, 3]: for q: Array in [[-2, 0], [-1, 1], [0, 1], [1, 1], [2, 0]]: img.set_pixel(36 + q[0], 24 + q[1], donker)
	# het wolkje: eerst eronder, later als deken
	var wy: int = [42, 42, 42, 36, 31, 31][k]
	var bollen := [[12, 0, 8], [24, -3, 9], [37, -2, 10], [50, -1, 9], [60, 1, 7]]
	for y in 52:
		for x in 72:
			var beste := -9.0
			for q: Array in bollen: beste = maxf(beste, 1.0 - Vector2(x - q[0], (y - wy - q[1]) * 1.5).length() / q[2])
			if beste < 0.0 or y > wy + 4: continue
			img.set_pixel(x, y, Palet.LILA[1] if y > wy + 1 else (Palet.LILA[0] if beste < 0.45 and y > wy - 3 else Color("#F7F2FC")))
	if k == 5:
		for y in 5:
			for x in 5: if Vector2(x - 2, y - 2).length() < 2.4: img.set_pixel(41 + x, 19 + y, Palet.WATER[0] if x + y < 5 else Palet.WATER[2])
	return knip(Art.Plaat.new(img, -36, -20))

const KIP := [[4, 14], [20, 33], [42, 26], [48, 8], [56, 4], [62, 11], [72, 16], [62, 21], [64, 42], [44, 56], [16, 47]]
## Het sterrenbeeld de Kip. 0 sterren, 1 en 2 lijnen, 3 tok (snavel open), 4 door de poten, 5 een ei, 6 het ei barst, 7 en 8 een kuiken erbij
static func kip(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(86, 78, false, Image.FORMAT_RGBA8)
	var zak := 5 if k in [4, 5] else 0
	var pt := func(i: int) -> Vector2: return Vector2(KIP[i][0] + 3, KIP[i][1] + 3 + zak)
	var lijn := Color("#A9BCE8")
	var n: int = [0, 6, 11, 11, 11, 11, 11, 11, 11][k]
	for i in n:
		if i in [5, 6] and k in [3, 8]: continue        # dan staat de snavel open
		_streep(img, pt.call(i), pt.call((i + 1) % KIP.size()), Palet.GEEL[2] if i in [5, 6] else lijn)
	var poten := [[[38, 58], [36, 70], [42, 70]], [[50, 55], [51, 69], [57, 69]]]
	if k >= 2:
		for q: Array in poten:
			_streep(img, Vector2(q[0][0] + 3, q[0][1] + 3 + zak), Vector2(q[1][0] + 3, q[1][1] + 3), lijn)
			_streep(img, Vector2(q[1][0] + 3, q[1][1] + 3), Vector2(q[2][0] + 3, q[2][1] + 3), lijn)
		_streep(img, Vector2(26, 38 + zak), Vector2(36, 48 + zak), lijn)      # de vleugel
		_streep(img, Vector2(36, 48 + zak), Vector2(50, 38 + zak), lijn)
		var kam := [[50, 9], [49, 3], [54, 6], [57, 0], [60, 6], [65, 3], [65, 11]]
		for i in 6: _streep(img, Vector2(kam[i][0], kam[i][1] + zak), Vector2(kam[i + 1][0], kam[i + 1][1] + zak), Palet.ROOD[1])
		for q: Array in [[[66, 26], [69, 31]], [[69, 31], [65, 32]], [[65, 32], [65, 27]]]: _streep(img, Vector2(q[0][0], q[0][1] + zak), Vector2(q[1][0], q[1][1] + zak), Palet.ROOD[1])
	if k in [3, 8]:
		for q: Array in [[[66, 14], [77, 11]], [[77, 11], [68, 19]], [[68, 19], [76, 26]], [[76, 26], [65, 25]]]: _streep(img, Vector2(q[0][0], q[0][1]), Vector2(q[1][0], q[1][1]), Palet.GEEL[2])
	for i in KIP.size(): if i != 6 or not k in [3, 8]: _ster(img, pt.call(i), i in [0, 3, 6, 9], L)
	for q: Array in poten: for i in [1, 2]: _ster(img, Vector2(q[i][0] + 3, q[i][1] + 3), false, L)
	_ster(img, Vector2(60, 16 + zak), k >= 3, Palet.WITHOUT[0])                              # het oog
	if k in [5, 6]:
		for y in 13:
			for x in 11:
				var d := Vector2((x - 5) / 5.2, (y - 7) / (6.4 if y < 7 else 5.4)).length()
				if d < 1.02: img.set_pixel(12 + x, 62 + y, L if d < 0.8 else LD)
		if k == 6: for x in 11: img.set_pixel(12 + x, 68 + (x % 3) - 1, Color("#465489"))
	if k >= 7:
		var kk := [[10, 60], [16, 57], [21, 60], [19, 65], [21, 70], [13, 74], [6, 70], [7, 64]]
		var hup := -2 if k == 8 else 0
		for i in kk.size(): _streep(img, Vector2(kk[i][0], kk[i][1] + hup), Vector2(kk[(i + 1) % 8][0], kk[(i + 1) % 8][1] + hup), LD)
		for i in [1, 4, 6]: _ster(img, Vector2(kk[i][0], kk[i][1] + hup), false, L)
		img.set_pixel(16, 61 + hup, Palet.WITHOUT[0])
		for x in 3: img.set_pixel(22 + x, 62 + hup, Palet.GEEL[3])
	return Art.Plaat.new(img, 0, 0)

static func _streep(img: Image, a: Vector2, b: Vector2, k: Color) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in range(3, n - 2) if n > 9 else range(0, n + 1):
		var q := a.lerp(b, float(i) / maxi(1, n)).round()
		if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height(): img.set_pixel(int(q.x), int(q.y), k)

static func _ster(img: Image, q: Vector2, groot: bool, k: Color) -> void:
	for y in range(-2, 3):
		for x in range(-2, 3):
			var d := absi(x) + absi(y)
			if d > (2 if groot else 1) or (d == 2 and absi(x) == 1): continue
			var w := q.round() + Vector2(x, y)
			if w.x >= 0 and w.y >= 0 and w.x < img.get_width() and w.y < img.get_height(): img.set_pixel(int(w.x), int(w.y), Color("#FFFDF0") if d == 0 or groot and d == 1 else k.lerp(Color("#5E62A6"), 0.45))

## De vallende ster: 0 .. 5 onderweg, 6 weg.
static func valster(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k > 5: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	var img := Image.create_empty(120, 60, false, Image.FORMAT_RGBA8)
	var kop := Vector2(106, 8).lerp(Vector2(14, 44), k / 5.0)
	var lang: float = [10, 26, 38, 38, 26, 12][k]
	var r := Vector2(92, -36).normalized()
	for i in int(lang):
		var q := kop + r * i
		var t := i / lang
		var kl := Color("#FFFDF0") if t < 0.25 else (L if t < 0.5 else (Color("#C9B6D6") if t < 0.75 else Color("#7C73B5")))
		img.set_pixelv(Vector2i(q.round()), kl)
		if t < 0.45: img.set_pixelv(Vector2i(q.round()) + Vector2i(0, 1), kl)
	if k < 5: _ster(img, kop, true, L)
	return knip(Art.Plaat.new(img, -60, -30))

static func fonkel(p := {}) -> Art.Plaat:
	return Teken.vel([[".....", "..w..", ".www.", "..w..", "....."], ["..v..", "..w..", "vwwwv", "..w..", "..v.."], [".....", ".....", "..w..", ".....", "....."]][int(p.get("beeld", 0)) % 3], {"v": Color("#A9B0DA")}, -2, -2)

## De vuurtoren, heel ver weg. 0 donker, 1 aan, 2 de bundel.
static func baken(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lamp: Color = [Color("#D9A884"), LD, L][k]
	var r := ["...........www...........", "...........LLL...........", "...........www...........", "...........rrr...........", "...........www...........", "...........rrr...........", "..........wwwww.........."]
	if k == 1: r[1] = ".........gLLLLLg........."
	if k == 2: r = ["gg.........www.........gg", "ggGGGGGGGLLLLLLLGGGGGGGgg", "gg.........www.........gg"] + r.slice(3)
	return Teken.vel(r, {"L": lamp, "G": Color("#C9A9A6"), "g": Color("#8E7FA8"), "w": Color("#8D8DC0"), "r": Color("#8C5F8E")}, -12, -6)

# ------------------------------------------------------------------ op en om het terras

## Een lantaarn met een dakje op een paal; `hoog` = de paal.
static func lantaarn(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("hoog", 12)
	Vorm.bx(v, -2, 0, -2, 5, 2, 5, Palet.STEEN[3])
	Vorm.bx(v, 0, 2, 0, 1, h, 1, Palet.HOUT[4])
	_kap(v, 0, h + 1, 0)
	return v

static func _kap(v: Array, x: int, y: int, z: int) -> void:
	Vorm.bx(v, x - 2, y, z - 2, 5, 1, 5, Palet.GEEL[4])
	Vorm.bx(v, x - 1, y + 1, z - 1, 3, 5, 3, L)
	for q: Array in [[-2, 2], [2, 2], [2, -2]]: Vorm.bx(v, x + q[0], y + 1, z + q[1], 1, 5, 1, Palet.GEEL[4])
	Vorm.bx(v, x - 3, y + 6, z - 3, 7, 1, 7, Palet.GEEL[3])
	Vorm.bx(v, x - 2, y + 7, z - 2, 5, 1, 5, Palet.GEEL[3])
	Vorm.bx(v, x, y + 8, z, 1, 2, 1, Palet.GEEL[4])

static func sterrenbord(_p := {}) -> Array:
	var v: Array = []
	for z: int in [-7, 7]: Vorm.bx(v, 0, 0, z, 2, 17, 1, Palet.HOUT[4])
	Vorm.bx(v, 0, 7, -8, 2, 9, 17, Palet.HOUT[2])
	Vorm.verf(v, 1, 1, 8, 14, -7, 7, Palet.PLEISTER[0])
	for q in [[13, -5, 4], [11, -5, 1], [9, -5, 3]]: Vorm.verf(v, 1, 1, q[0], q[0], q[1], q[2], Palet.HOUT[5])
	for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: Vorm.bx(v, 1, 18 + q[0], q[1], 1, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, 0, 16, -9, 2, 1, 19, Palet.HOUT[3])
	return v

## Een stapel dikke boeken met een kop chocola erop; de damp kringelt, 4 beeldjes.
static func boeken(p := {}) -> Array:
	var v: Array = []
	var y := 0
	for q: Array in [[Palet.ROOD, -6, -5, 12, 10, 4], [Palet.MINT, -5, -6, 11, 10, 3], [Palet.GEEL, -5, -5, 10, 9, 3]]:
		Vorm.bx(v, q[1], y, q[2], q[3], q[5], q[4], q[0][3])
		Vorm.verf(v, q[1] + q[3] - 1, 99, y + 1, y + q[5] - 2, q[2], q[2] + q[4] - 2, Palet.WITHOUT[1])
		Vorm.verf(v, q[1] + 2, q[1] + 2, y, y + q[5], -99, 99, q[0][1])
		y += q[5]
	Vorm.cil(v, -1, y, 0, 2.8, 5, Palet.BLAUW[1])
	Vorm.cil(v, -1, y + 4, 0, 2.0, 1, Palet.HOUT[5])
	Vorm.bx(v, 2, y + 1, 0, 2, 3, 1, Palet.BLAUW[2])
	var k := int(p.get("beeld", 0))
	for i in 7:
		if (i + 2 * k) % 8 > 5: continue
		Vorm.bx(v, -1 + roundi(sin((i + 2 * k) * 0.8) * 1.3), y + 7 + i, 0, 1, 1, 1, Palet.LILA[0] if i < 4 else Palet.LILA[2])
	return v

## De deurmat: nachtblauw met een maantje en wat sterren.
static func mat(_p := {}) -> Array:
	var v: Array = []
	for x in range(-8, 9):
		for z in range(-4, 5):
			var rand := absi(x) == 8 or absi(z) == 4
			var ster := Vector2(x, z).length() < 3.3 and Vector2(x - 1.5, z + 1.0).length() > 2.3
			var stip := [x, z] in [[-6, -2], [6, 2], [5, -2], [-5, 2]]
			v.append({"x": x, "y": 0, "z": z, "k": Palet.GEEL[2] if ster or stip else (Palet.BLAUW[1] if rand else Palet.BLAUW[4])})
	return v
