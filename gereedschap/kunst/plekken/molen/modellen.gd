# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de molen: de molen zelf met zijn wieken, de hooiwagen met de ezel, de slaapsteen, de modder
## en alles wat op een tik wacht. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const NAAF := 72                      ## zo hoog zit het midden van de wieken
const EZEL := [Color("#B7AFBC"), Color("#9D94A6"), Color("#837A8F")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["wieken", "schaapwolk", "vlinder"]

static func tabel() -> Dictionary:
	return {"molen": molen, "wieken": wieken, "hooiwagen": hooiwagen, "slaapsteen": slaapsteen, "modder": modder, "muisdeur": muisdeur,
		"windhaan": windhaan, "molshoop": molshoop, "molenslak": molenslak, "waslijntje": waslijntje, "schaapwolk": schaapwolk, "drijfwolk": drijfwolk,
		"meelzakken": meelzakken, "vlinder": vlinder, "halmen_voor": halmen_voor}

# ------------------------------------------------------------------ de molen

static func _acht(x: float, z: float, r: float) -> bool:
	return maxf(absf(x), absf(z)) <= r and absf(x) + absf(z) <= r * 1.42

## Ring van een achthoek: van straal r tot r - dik.
static func _ring(v: Array, y: int, r: float, dik: float, f: Callable) -> void:
	var n := ceili(r)
	for x in range(-n, n + 1):
		for z in range(-n, n + 1):
			if _acht(x, z, r) and not _acht(x, z, r - dik): v.append({"x": x, "y": y, "z": z, "k": f.call(x, z)})

static func molen(_p := {}) -> Array:
	var v: Array = []
	# de stenen voet
	for y in 26:
		var r := lerpf(15.4, 13.4, y / 25.0)
		_ring(v, y, r, 1.8, func(x: int, z: int) -> Color:
			var a := z if absi(x) > absi(z) else x
			if y < 3: return Palet.STEEN[2 if (a + 40) / 4 % 2 else 3]
			if y % 3 == 2: return Palet.BAKSTEEN[1]
			return Palet.BAKSTEEN[2] if posmod(a + (y / 3 % 2) * 3, 6) == 0 else Palet.BAKSTEEN[1 if Ruis.punt(a >> 2, y / 3, 5) < 0.4 else 0])
	# het rieten lijf
	for y in range(26, 70):
		var t := (y - 26) / 43.0
		var r := lerpf(12.6, 8.0, pow(t, 0.8))
		_ring(v, y, r, 1.8, func(x: int, z: int) -> Color:
			var a := z - x
			var laag := posmod(y + Ruis.heel(a >> 1, 1, 3) % 2, 7)
			if y > 66: return WIT[1]
			if laag == 0: return HOUT[3]
			if laag == 6: return HOUT[0]
			return HOUT[0].lerp(HOUT[1], 0.5) if Ruis.punt(a >> 1, y / 7, 8) < 0.66 else (HOUT[1] if Ruis.punt(a, y / 3, 9) < 0.7 else HOUT[0]))
	# de omloop met zijn schoren en hek
	for y in [25, 26]: _ring(v, y, 19.4, 7.5, func(x: int, z: int) -> Color: return HOUT[2 if (x + z + 60) % 5 else 3] if y == 26 else HOUT[4])
	for q in [[1, 0], [0, 1], [0.72, 0.72], [0.72, -0.72], [-0.72, 0.72]]:
		Vorm.tak(v, Vector3(q[0] * 13.5, 16, q[1] * 13.5), Vector3(q[0] * 18.4, 24, q[1] * 18.4), 0.6, HOUT[4])
	_ring(v, 32, 19.4, 1.0, func(_x: int, _z: int) -> Color: return WIT[0])
	_ring(v, 31, 19.4, 1.0, func(_x: int, _z: int) -> Color: return WIT[1])
	for y in range(27, 31):
		_ring(v, y, 19.4, 1.0, func(x: int, z: int) -> Color: return WIT[1] if posmod(x - z, 6) == 0 else LEEG)
	for i in range(v.size() - 1, -1, -1): if v[i]["k"] == LEEG: v.remove_at(i)
	# de kap
	var n := v.size()
	Vorm.ell(v, -0.5, 70, 0, 12.5, 11.5, 9.6, Palet.DAKPAN[1], {"e": 2.3, "ymin": 69})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var laag := posmod(int(q["y"]) + (int(q["x"]) + 40) / 5 % 2, 4)
		if q["y"] <= 70: q["k"] = WIT[1]
		elif laag == 0: q["k"] = Palet.DAKPAN[2]
		elif Ruis.punt((int(q["x"]) + int(q["z"])) >> 1, int(q["y"]) / 4, 2) < 0.3: q["k"] = Palet.DAKPAN[0]
	Vorm.bx(v, 11, NAAF - 3, -4, 2, 7, 9, WIT[1])
	Vorm.bx(v, 13, NAAF - 1, -1, 3, 3, 3, HOUT[4])
	Vorm.bx(v, 0, 81, 0, 1, 3, 1, Palet.STEEN[3])
	# de deur: groen met witte lijst, boven in een warm ruitje
	Vorm.bx(v, 15, 0, -7, 2, 23, 15, WIT[1])
	Vorm.bx(v, 16, 1, -5, 2, 19, 11, Palet.MINT[3])
	for z in [-3, 0, 3]: Vorm.verf(v, 17, 17, 1, 9, z, z, Palet.MINT[4])
	Vorm.verf(v, 17, 17, 10, 10, -5, 5, Palet.MINT[1])
	Vorm.bx(v, 17, 12, -3, 1, 6, 7, Palet.LICHT)
	Vorm.verf(v, 17, 17, 12, 17, 0, 0, Palet.MINT[1])
	Vorm.bx(v, 18, 8, 4, 1, 2, 1, Palet.GEEL[3])
	Vorm.bx(v, 16, 0, -7, 5, 1, 15, Palet.STEEN[1])
	# ramen: rechts twee boven elkaar, links een
	for q in [[40, 10.9], [56, 9.4]]: _raam(v, true, int(q[1]), q[0], -3)
	_raam(v, false, 11, 42, -3)
	_raam(v, false, 9, 57, -3)
	return v

const LEEG := Color(0, 0, 0, 0)

static func _raam(v: Array, rechts: bool, diep: int, y: int, a: int) -> void:
	for q in [[0, 0, 7, 9, WIT[0], 1], [1, 1, 5, 7, Palet.LICHT, 2], [3, 1, 1, 7, WIT[0], 2], [1, 4, 5, 1, WIT[0], 2], [-1, -1, 9, 1, HOUT[2], 2]]:
		if rechts: Vorm.bx(v, diep, y + q[1], a + q[0], q[5], q[3], q[2], q[4])
		else: Vorm.bx(v, a + q[0], y + q[1], diep, q[2], q[3], q[5], q[4])

## De wieken, in het vlak x = 0; het voetpunt is de naaf. Een kwartslag is acht beeldjes; ze draaien linksom.
## `beeld` of `stand` (graden).
static func wieken(p := {}) -> Array:
	var v: Array = []
	var lang := 35
	var hoek := deg_to_rad(float(p.get("stand", 8.0 + 11.25 * int(p.get("beeld", 0)))))
	var al := {}
	for w in 4:
		var h := hoek + w * PI / 2.0
		var u := Vector2(-cos(h), sin(h))               # (z, y)
		var m := Vector2(sin(h), cos(h))                # de kant waar hij heen draait
		for a2 in lang * 2 + 1:
			var a := a2 / 2.0
			for b2 in range(-19, 4):
				var b := b2 / 2.0
				var k = null
				var rang := 0
				if absf(b) <= 0.8:
					k = HOUT[5]
					rang = 3
				elif a >= 9.0 and b > 0.8 and b <= 1.6:
					k = HOUT[4]
					rang = 1
				elif a >= 9.0 and b < 0.0 and b >= -8.6:
					var dwars := fposmod(a - 9.0, 8.5) < 0.6
					if b < -8.0 or dwars or a > lang - 0.6:
						k = HOUT[4]
						rang = 2
					else: k = Palet.ROOD[1] if a > lang - 8.6 else WIT[0]
				if k == null: continue
				var q := u * a + m * b
				var c := Vector2i(roundi(q.x), roundi(q.y))
				if al.has(c) and al[c][1] >= rang: continue
				al[c] = [k, rang]
	for c in al:
		v.append({"x": 0, "y": c.y, "z": c.x, "k": al[c][0]})
		if al[c][1] == 3: v.append({"x": 1, "y": c.y, "z": c.x, "k": HOUT[4]})
	Vorm.bx(v, -1, -2, -2, 4, 5, 5, HOUT[5])
	Vorm.bx(v, 3, -1, -1, 1, 3, 3, Palet.GEEL[2])
	return v

## Zakken meel naast de deur; op elke zak een korenaar.
static func meelzakken(_p := {}) -> Array:
	var v: Array = []
	var jute: Array = Palet.ZAND
	for q in [[0, 0, 4], [-1, 0, -5]]:
		var n := v.size()
		Vorm.ell(v, q[0], q[1] + 3, q[2], 3.6, 4.4, 4.0, jute[1], {"e": 2.6, "ymin": q[1]})
		Vorm.spikkel(v, n, [jute[2], jute[0]], 0.35, 4 + int(q[2]))
		Vorm.bx(v, q[0] - 1, q[1] + 8, q[2] - 1, 3, 1, 3, Palet.ROOD[2])
		Vorm.bx(v, q[0] - 2, q[1] + 9, q[2] - 2, 4, 2, 5, jute[0])
		Vorm.verf(v, q[0] - 1, q[0], q[1] + 10, q[1] + 10, q[2] - 1, q[2] + 1, jute[3])
		for i in range(n, v.size()):
			var s: Dictionary = v[i]
			var dz: int = int(s["z"]) - q[2]
			if s["x"] >= q[0] + 3 and ((dz == 0 and s["y"] in [1, 3, 5]) or (absi(dz) == 1 and s["y"] in [4, 6])): s["k"] = Palet.GEEL[4]
	return v

# ------------------------------------------------------------------ de hooiwagen met de ezel (kijkt naar +x)

## 0 alleen hooi, 1 twee oren, 2 een kop die kauwt, 3 kauwt andersom, 4 staat rechtop met een pruik van hooi, 5 knipoogt.
static func hooiwagen(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	# bak en wielen
	Vorm.bx(v, -12, 6, -6, 24, 2, 12, HOUT[3])
	for z in [-7, 6]:
		for x in 24: Vorm.bx(v, x - 12, 8, z, 1, 5, 1, HOUT[3] if x % 8 == 0 or x == 23 else HOUT[1])
		Vorm.bx(v, -12, 13, z, 24, 1, 1, HOUT[0])
	for z in range(-7, 7): Vorm.bx(v, 12, 8, z, 1, 5, 1, Palet.MINT[2 if posmod(z, 4) else 3])
	Vorm.bx(v, 12, 13, -7, 1, 1, 14, Palet.MINT[1])
	for z in [-9, 7]:
		for x in [-7, 7]: _wiel(v, x, 5, z)
	for x in [-7, 7]: Vorm.bx(v, x, 4, -8, 1, 2, 16, HOUT[5])
	# het hooi
	var n := v.size()
	var laag := k >= 4
	Vorm.ell(v, -1.0 if not laag else -3.6, 13, 0, 12.6 if not laag else 9.6, 10.5 if not laag else 6.0, 8.8, Palet.GEEL[2], {"e": 2.4, "ymin": 12})
	_hooi(v, n, 2)
	for q in [[-10, 12, 8], [-2, 11, 9], [6, 12, 8], [12, 13, 3], [12, 12, -4]]: Vorm.bx(v, q[0], q[1] - 2, q[2], 1, 4, 1, Palet.GEEL[3])
	# de hooivork, met de tanden omhoog
	Vorm.tak(v, Vector3(-7, 16, 4), Vector3(-8, 29, 5), 0.0, HOUT[3])
	Vorm.bx(v, -8, 30, 2, 1, 1, 7, Palet.STEEN[4])
	for z in [2, 5, 8]: Vorm.bx(v, -8, 31, z, 1, 4, 1, Palet.STEEN[3])
	if k == 0: return v
	var y: float = [0, 20, 21, 21, 25, 25][k]
	if k == 1:
		for z in [-4, 2]: _oor(v, 6, 18, z, 8)
		return v
	# nek en kop
	n = v.size()
	Vorm.ell(v, 5, y - 5, 0, 4.4, 7.0, 4.2, EZEL[1], {"e": 2.6, "ymin": 12})
	Vorm.ell(v, 7.5, y, 0, 5.4, 4.6, 4.8, EZEL[1], {"e": 2.8})
	Vorm.ell(v, 12.4, y - 2.4, 0, 3.4, 2.6, 3.8, WIT[1], {"e": 2.8})
	for z in [-2, 2]: Vorm.verf(v, 15, 20, y - 2, y - 2, z, z, EZEL[2])
	for z in [-4, 3]:
		Vorm.bx(v, 12, y + 1, z, 1, 3, 2, WIT[0])
		if k == 5 and z == 3: Vorm.bx(v, 13, y + 2, z, 1, 1, 2, OOG)
		else: Vorm.bx(v, 13, y + 1, z + (1 if z < 0 else 0), 1, 2, 1, OOG)
	if k in [2, 3]:
		# een pluk hooi in de bek
		var s := 1 if k == 2 else -1
		for q in [[17, -4, -4 * s], [17, -5, -2], [17, -5, 1], [18, -3, 5 * s], [17, -6, 2 * s]]: Vorm.tak(v, Vector3(16, y - 3, 0), Vector3(q[0], y + q[1], q[2]), 0.0, Palet.GEEL[2])
	else: Vorm.verf(v, 14, 18, y - 5, y - 5, -2, 2, Palet.ROOD[3])
	if laag:
		for z in [-8, 6]: _oor(v, 6, int(y) + 1, z, 9)
		n = v.size()
		Vorm.ell(v, 6.0, y + 5, 0, 6.0, 5.4, 5.6, Palet.GEEL[2], {"e": 2.3, "ymin": y + 4})
		for z in range(-4, 5, 2): Vorm.bx(v, 12, y + 4 - absi(z) % 3, z, 1, 3, 1, Palet.GEEL[2])
		_hooi(v, n, 7)
	else:
		for z in [-4, 2]: _oor(v, 5, int(y) + 4, z, 8)
	return v

static func _oor(v: Array, x: int, y: int, z: int, hoog: int) -> void:
	for j in hoog:
		var b := 1 if j == hoog - 1 else 2
		Vorm.bx(v, x, y + j, z, 2, 1, b, EZEL[2] if j == hoog - 1 else EZEL[1])
	Vorm.verf(v, x + 1, x + 1, y + 1, y + hoog - 3, z, z, Palet.ROZE[1])

static func _hooi(v: Array, van: int, zaad: int) -> void:
	for i in range(van, v.size()):
		var q: Dictionary = v[i]
		var r := Ruis.punt((int(q["x"]) - int(q["z"])) >> 1, int(q["y"]) + int(q["z"]) / 3, zaad)
		q["k"] = Palet.GEEL[1] if r < 0.30 else (Palet.GEEL[3] if r > 0.80 else Palet.GEEL[2])

static func _wiel(v: Array, cx: int, cy: int, z: int) -> void:
	for x in range(-5, 6):
		for y in range(-5, 6):
			var d := Vector2(x, y).length()
			if d > 5.4: continue
			var spaak := x == 0 or y == 0
			if d < 3.8 and d > 1.5 and not spaak: continue
			Vorm.bx(v, cx + x, cy + y, z, 1, 1, 2, HOUT[4] if d >= 3.8 else (HOUT[2] if d > 1.5 else Palet.GEEL[3]))

# ------------------------------------------------------------------ de slaapsteen

## De oude steen met het slaaprijm, met de voorkant naar +x: een windkrul en twee regels. Het laatste stuk is eraf.
static func slaapsteen(_p := {}) -> Array:
	var v: Array = []
	var st: Array = Palet.STEEN
	for y in 29:
		var half := 8.6 - 0.06 * y if y < 18 else 7.6 * sqrt(maxf(0.0, 1.0 - pow((y - 18) / 11.2, 2.4)))
		for z in range(-9, 10):
			var af := absf(z + 0.6 * sin(y * 0.45 + 1.0))
			if af > half: continue
			var diep := 3.4 if af < half - 1.2 else 2.4
			for x in range(-3, 4):
				if absf(x) > diep: continue
				# hier brak het stuk met het laatste woord af: een hap uit de rechterkant
				var hap := -2.4 - absf(y - 7.5) * 0.9 - x * 0.35
				if y < 12 and z < hap: continue
				var r := Ruis.punt(z >> 1, y / 3, 6)
				var k: Color = st[1] if r < 0.55 else (st[2] if r < 0.85 else st[0])
				if y < 13 and y > 2 and z < hap + 1.6: k = Palet.PLEISTER[1]
				v.append({"x": x, "y": y, "z": z, "k": k})
	# het teken van de wind, en twee regels schrift
	for r: Array in [[25, ".....xx..."], [24, "....x..x.."], [23, ".......x.."], [22, "xxxxxxx..."], [20, "xxxxxxxx.."], [19, "........x."], [18, ".....x..x."], [17, "......xx.."],
			[13, "xx.xxx.xx.x"], [9, "xxx.xx"]]:
		var t: String = r[1]
		for i in t.length():
			if t[i] == "x": _kras(v, r[0], (4 if r[0] > 14 else 6) - i, Palet.BLAUW[4] if r[0] > 14 else st[5])
	# mos en een paar keitjes
	for q in v:
		if q["y"] < 2 + Ruis.heel(q["z"], 2, 3) % 3 and Ruis.punt(q["z"], q["y"], 8) < 0.7: q["k"] = Palet.MOS[2 if q["y"] % 2 else 3]
		elif q["y"] > 22 and q["z"] > 1 and q["x"] < 2 and Ruis.punt(q["z"], q["x"] + q["y"], 9) < 0.55: q["k"] = Palet.MOS[2]
	for q in [[7, -9, 2.4], [8, 8, 2.8], [1, 12, 2.0]]: Vorm.ell(v, q[0], 0.4, q[1], q[2], q[2] * 0.75, q[2], st[2], {"e": 2.2, "ymin": 0})
	return v

static func _kras(v: Array, y: int, z: int, k: Color) -> void:
	var wie := -1
	for i in v.size():
		if v[i]["y"] == y and v[i]["z"] == z and (wie < 0 or v[i]["x"] > v[wie]["x"]): wie = i
	if wie >= 0: v[wie]["k"] = k

# ------------------------------------------------------------------ de modder met een afdruk

## wie: "" geen afdruk, "knol" twee lange voeten, "dommel" vier ronde pootjes, "bol" twee heel grote voeten met de streep van zijn dikke staart ertussen.
static func modder(p := {}) -> Art.Plaat:
	var b := 62
	var h := 30
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var m := func(x: int, y: int) -> float: return Vector2((x - b / 2 + 0.5) / 30.0, (y - h / 2 + 0.5) / 14.0).length() + (Ruis.vlek(x, y * 2.0, 13.0, 6) - 0.5) * 0.24
	for y in h:
		for x in b:
			var d: float = m.call(x, y)
			if d > 0.98 or (d > 0.92 and (x + y) % 2): continue
			var k: Color = Palet.AARDE[2]
			if d > 0.84: k = Palet.AARDE[1]
			elif m.call(x, y - 2) > 0.84: k = Palet.AARDE[3]           # de rand geeft schaduw: het ligt lager
			elif Ruis.vlek(x, y * 2.0, 9.0, 9) > 0.60: k = Palet.AARDE[1].lerp(Palet.AARDE[2], 0.6)
			img.set_pixel(x, y, k)
	# plasjes die glimmen
	for q in [[6, 13, 5], [5, 14, 8], [7, 15, 5], [47, 9, 5], [46, 10, 8], [48, 11, 5]]:
		for i in q[2]: img.set_pixel(q[0] + i, q[1], Palet.WATER[1] if i > 1 and i < q[2] - 2 else Palet.WATER[2])
	var druk: Array = {
		"knol": [["..kkk.........", ".kkkkkk.......", "kkkkkkkkk.....", ".kkkkkkkkkk...", "...kkkkkkkkkk.", ".....kkkkkkkkk", "........kkkk.."], [[27, 5], [17, 14]]],
		"dommel": [["..k.k..", "k.....k", "..kkk..", ".kkkkk.", ".kkkkk.", "..k.k.."], [[13, 4], [22, 9], [31, 14], [40, 18]]],
		"bol": [_kangoeroevoeten(b, h), [[0, 0]]]}.get(p.get("wie", ""), [[], []])
	for plek: Array in druk[1]:
		var r: Array = druk[0]
		for y in r.size():
			for x in str(r[y]).length():
				if r[y][x] != "k": continue
				img.set_pixel(plek[0] + x, plek[1] + y, Palet.AARDE[4 if y > 0 and r[y - 1][x] == "k" else 5])
				if y + 1 >= r.size() or r[y + 1][x] != "k": img.set_pixel(plek[0] + x, plek[1] + y + 1, Palet.AARDE[0])
	return Art.Plaat.new(img, -b / 2, -h / 2)

## De afdruk van een kangoeroe die naar rechtsonder hupt, over het hele vlak van b x h: twee lange voeten met een grote teen, en zijn staart.
static func _kangoeroevoeten(b: int, h: int) -> Array:
	var ov := func(x: float, z: float, mx: float, mz: float, rx: float, rz: float) -> bool: return Vector2((x - mx) / rx, (z - mz) / rz).length() <= 1.0
	var uit: Array = []
	for py in h:
		var r := ""
		for px in b:
			var x := (py - h / 2 + (px - b / 2) / 2.0) / 2.0          # naar voren, in voxels
			var z := (py - h / 2 - (px - b / 2) / 2.0) / 2.0          # opzij
			var a := absf(z)
			var raak: bool = ov.call(x, a, -0.6, 3.6, 3.9, 1.55) or ov.call(x, a, 4.9, 3.6, 1.35, 0.8) or ov.call(x, a, 3.5, 5.6, 1.1, 0.6)
			if x > -9.0 and x < 0.5 and absf(z - sin(x * 0.5) * 0.35) < 0.75 + (x + 9.5) * 0.02: raak = true
			r += "k" if raak else "."
		uit.append(r)
	return uit

# ------------------------------------------------------------------ de klikgrapjes

## Een deurtje voor muizen (kijkt naar +x). 0 dicht, 1 oogjes in het donker, 2 muis met een kom meel, 3 neus omhoog, 4 niest: wolk van meel, 5 helemaal wit.
static func muisdeur(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for y in 12:
		for z in range(-5, 6):
			var rand := absf(z) > 3.4 or y > 9
			if y > 8 and absf(z) > 13 - y: continue
			Vorm.bx(v, 0, y, z, 1, 1, 1, WIT[0] if rand else HOUT[6])
	if k == 0:
		Vorm.bx(v, 1, 0, -3, 1, 10, 7, Palet.ROZE[3])
		Vorm.verf(v, 1, 1, 0, 9, 0, 0, Palet.ROZE[4])
		Vorm.bx(v, 2, 4, -2, 1, 1, 1, Palet.GEEL[2])
	else: Vorm.bx(v, 1, 0, 4, 6, 10, 1, Palet.ROZE[3])        # open deurtje
	Vorm.bx(v, 1, 0, -4, 3, 1, 9, Palet.ROOD[1])
	if k == 0: return v
	if k == 1:
		for z in [-2, 1]: Vorm.bx(v, 0, 5, z, 1, 2, 1, WIT[0])
		return v
	var vacht: Array = [HOUT[1], HOUT[2]] if k < 5 else [WIT[0], WIT[1]]
	var kx := 5
	var ky := 8 if k != 3 else 9
	var n := v.size()
	Vorm.ell(v, kx - 1, 3, 0, 2.6, 3.6, 2.8, Palet.BLAUW[2] if k < 5 else WIT[1], {"e": 2.6, "ymin": 1})
	Vorm.ell(v, kx, ky, 0, 3.0, 2.6, 3.0, vacht[0], {"e": 2.6})
	for z in [-4, 3]: Vorm.ell(v, kx - 1, ky + 3, z + 0.5, 1.2, 2.2, 1.9, vacht[1], {"e": 2.4})
	Vorm.bx(v, kx + 3, ky - (1 if k != 3 else -1), 0, 2, 1, 1, Palet.ROZE[3])
	if k in [3, 4]: for z in [-2, 2]: Vorm.verf(v, kx + 2, kx + 3, ky, ky, z, z, OOG)
	else: for z in [-2, 2]: Vorm.oog(v, ky, z, 2, OOG, n)
	if k < 4:
		Vorm.ell(v, kx + 3, 3, 0, 2.2, 1.6, 2.4, Palet.ROOD[2], {"e": 2.8, "ymin": 2})
		Vorm.bx(v, kx + 2, 5, -1, 3, 1, 3, WIT[0])
	if k == 4:
		for q in [[9, 7, 0, 3.0], [12, 6, 3, 2.6], [12, 9, -3, 2.6], [15, 8, 1, 2.0], [10, 3, -4, 2.0]]: Vorm.loof(v, q[0], q[1], q[2], q[3], q[3], q[3], [WIT[0], WIT[0], WIT[1]], {"ruw": 0.5})
	return v

## De gouden haan op de kap. 0 kijkt naar rechts, 1 half gedraaid, 2 kijkt naar links, 3 half terug, 4 opeens een echte haan, 5 die kraait.
static func windhaan(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var goud := {"a": Palet.GEEL[1], "b": Palet.GEEL[2], "c": Palet.GEEL[3], "r": Palet.GEEL[3], "o": Palet.GEEL[3], "k": Palet.GEEL[4], "t": Palet.GEEL[2], "T": Palet.GEEL[3], "n": Palet.GEEL[5], "d": Palet.GEEL[3], "e": Palet.GEEL[5], "s": Palet.STEEN[3], "S": Palet.STEEN[4]}
	var echt := goud.merged({"a": WIT[0], "b": WIT[0], "c": WIT[2], "r": Palet.ROOD[2], "o": Palet.HERFST[2], "k": OOG, "n": Palet.STEEN[5], "t": Palet.MINT[3], "T": Palet.MINT[4]}, true)
	var paal := ["....e....sS....e....", "....edddddddddddde..", "....e....sS....e....", ".........sS.........", ".........sS........."]
	var lijf := ["nTnttbbbnnabbbn.....", ".nntbbbbbabbbbn.....", "..nabbbbbbbbbcn.....", "..nnabbbcccbbcn.....", "....nabbbbbbcn......", ".....nnccccnn.......", ".......noon........."]
	var kop := ["...............nn...", "..............nrrn..", "...nn........nrrrrn.", "..nttn.......nabbn..", ".nttTtn......nabkboo", "nttTnttn.....nabbbo.", "ntTnttTn....nabbrrn.", "nTnntttbn...nabbrn.."]
	var kraai := ["...............rr.oo", "..............nrrboo", "...nn.........nabbo.", "..nttn.......nabkbon", ".nttTtn......nabbboo", "nttTnttn.....nabbrro", "ntTnttTn....nabbbrn.", "nTnntttbn...nabbbn.."]
	var smal := ["....................", ".........nn.........", ".........rr.........", "........nbbn........", "........nbbn........", "........nbbn........", ".......nabbcn.......", ".......nabbcn.......", ".......nabbcn.......", ".......nabbcn.......", ".......nabbcn.......", "........nbcn........", "........nbcn........", ".........nn.........", ".........oo........."]
	if k in [1, 3]: return Teken.vel(smal + paal, goud, -10, -19)
	if k == 2: return Teken.vel((kop + lijf).map(func(t: String) -> String: return t.reverse()) + paal, goud, -10, -19)
	return Teken.vel((kraai if k == 5 else kop) + lijf + paal, echt if k > 3 else goud, -10, -19)

## Een molshoop. 0 hoop, 1 bult die beeft, 2 neus en handen, 3 mol met een helm met een lampje, 4 kijkt de andere kant op.
static func molshoop(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.loof(v, 0, 0, 0, 7.4, 6.6 if k != 1 else 8.6, 7.0, Palet.AARDE.slice(1, 6), {"ruw": 0.42, "zaad": 5})
	for i in range(v.size() - 1, -1, -1): if v[i]["y"] < 0: v.remove_at(i)
	for q in [[8, 0, 5], [2, 0, 9], [9, 0, -3]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.AARDE[3])
	if k < 2: return v
	var vacht := [Color("#6E5F86"), Color("#867699")]
	var links := k == 4
	var y := 7 if k == 2 else 11
	Vorm.ell(v, 0, y - 2, 0, 4.4, 7.0, 4.6, vacht[0], {"e": 2.6, "ymin": 3})
	Vorm.ell(v, 0 if links else 4.4, y - 0.4, 4.4 if links else 0, 2.0 if links else 2.8, 1.8, 2.8 if links else 2.0, vacht[1], {"e": 2.6, "ymin": 3})
	if links: Vorm.bx(v, -1, y, 7, 2, 2, 2, Palet.ROZE[3])
	else: Vorm.bx(v, 7, y, -1, 2, 2, 2, Palet.ROZE[3])
	for q in [[5, -5], [4, 4]]: Vorm.bx(v, q[0], 5, q[1], 2, 3, 3, Palet.ROZE[1])
	if k == 2: return v
	# een ronde bril, en een gele helm met een lampje
	for a in [-4, 1]:
		if links:
			Vorm.bx(v, a, y + 1, 5, 3, 2, 1, WIT[0])
			Vorm.bx(v, a + 1, y + 1, 5, 1, 1, 1, OOG)
		else:
			Vorm.bx(v, 5, y + 1, a, 1, 2, 3, WIT[0])
			Vorm.bx(v, 5, y + 1, a + 1, 1, 1, 1, OOG)
	Vorm.ell(v, 0, y + 4, 0, 5.0, 4.0, 5.0, Palet.GEEL[2], {"e": 2.5, "ymin": y + 4})
	Vorm.verf(v, -6, 6, y + 4, y + 4, -6, 6, Palet.GEEL[3])
	if links: Vorm.bx(v, -1, y + 5, 5, 3, 3, 1, Palet.LICHT)
	else: Vorm.bx(v, 5, y + 5, -1, 1, 3, 3, Palet.LICHT)
	return v

## Een molentje in het gras. Of is het een slak? 0 molentje, 1 en 2 oogjes erbij en de wieken draaien, 3 .. 6 wieken op volle kracht, plat boven op het dak.
static func molenslak(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var y0 := 2 if k > 0 else 0
	if k > 0:
		# het lijf van de slak onder het molentje
		Vorm.ell(v, 1, 1, 0, 8.6, 2.2, 3.6, Palet.ZAND[2], {"e": 2.4, "ymin": 0})
		Vorm.ell(v, 9, 3.4, 0, 2.6, 3.4, 2.6, Palet.ZAND[1], {"e": 2.6, "ymin": 0})
		for z in [-2, 2]:
			Vorm.bx(v, 9, 6, z, 1, 4, 1, Palet.ZAND[2])
			Vorm.bx(v, 9, 10, z, 2, 2, 1, WIT[0])
			Vorm.bx(v, 10, 10, z, 1, 1, 1, OOG)
		Vorm.verf(v, 11, 12, 2, 2, -1, 1, Palet.ROZE[3])
	for y in 11:
		var r := lerpf(5.2, 3.4, y / 10.0)
		_ring(v, y0 + y, r, 2.4, func(x: int, z: int) -> Color:
			var a := z - x
			return Palet.MINT[2] if y == 0 else (WIT[0] if posmod(y + a / 3, 4) else WIT[1]))
	Vorm.ell(v, 0, y0 + 11, 0, 4.8, 4.4, 4.4, Palet.ROOD[1], {"e": 2.2, "ymin": y0 + 11})
	Vorm.bx(v, 5, y0 + 1, -1, 1, 5, 3, Palet.MINT[3])
	Vorm.bx(v, 4, y0 + 7, -1, 1, 2, 2, Palet.LICHT)
	if k < 3:
		var h := 0.4 + k * 0.5
		for w in 4:
			var u := Vector2(cos(h + w * PI / 2), sin(h + w * PI / 2))
			for a in range(1, 9):
				var q := u * a
				var m := Vector2(-u.y, u.x) * 1.4
				Vorm.bx(v, 6, roundi(y0 + 12 + q.y), roundi(q.x), 1, 1, 1, HOUT[4])
				if a > 2: Vorm.bx(v, 6, roundi(y0 + 12 + q.y + m.y), roundi(q.x + m.x), 1, 1, 1, Palet.GEEL[1])
		Vorm.bx(v, 5, y0 + 12, 0, 2, 1, 1, Palet.ROOD[3])
	else:
		# een wiek als van een hefschroefvliegtuig
		Vorm.bx(v, 0, y0 + 15, 0, 1, 3, 1, HOUT[4])
		var h := (k - 3) * PI / 4.0
		for a in range(-13, 14):
			var q := Vector2(cos(h), sin(h)) * a
			for d in 2: Vorm.bx(v, roundi(q.x) + (d if absf(sin(h)) > 0.7 else 0), y0 + 18, roundi(q.y) + (d if absf(sin(h)) <= 0.7 else 0), 1, 1, 1, Palet.GEEL[1] if absi(a) > 3 else HOUT[4])
	return v

## Was aan de omloop, langs x: een broek met stippen, een gestreepte sok en nog een sok. 1 die sok doet zijn ogen open, 2 en 3 vleugels: een vleermuis.
static func waslijntje(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -13, 0, 0, 27, 1, 1, WIT[2])
	var kl := {"w": WIT[0], "r": Palet.ROOD[2], "y": Palet.GEEL[1], "b": Palet.BLAUW[2], "c": WIT[1], "v": Palet.LILA[4], "V": Palet.LILA[5], "p": Palet.LILA[3], "o": Palet.GEEL[0], "k": OOG, "z": Palet.ROZE[2]}
	var teken := func(r: Array, x0: int, y0: int) -> void:
		for y in r.size():
			for x in str(r[y]).length():
				if r[y][x] != ".": Vorm.bx(v, x0 + x, y0 - y, 1, 1, 1, 1, kl[r[y][x]])
	# een reuzebroek met rode stippen
	teken.call(["rrrrrrrrr", "wrwwwwrww", "wwwwwwwww", "wwrwwwwrw", "wwww.wwww", "wrw...wrw", "www...www", "rrr...rrr"], -12, 0)
	teken.call(["bbbb", "yyyy", "bbbb", "yyyy", "bbbb", "yyyyyy", "bbbbbb"], -1, 0)
	if k == 0: teken.call([".kk.", "vvvv", "vVpv", "vVpv", "vVpv", "vVpv", "vvvv", ".vv."], 7, 0)
	elif k == 1: teken.call([".kk.", "vvvv", "vVpv", "vVpv", "vvvv", "okok", "vzzv", "v..v"], 7, 0)
	else:
		var op := k == 3
		teken.call([".kk.", "vvvv", "vppv", "vppv", "vvvv", "okok", "vzzv", "v..v"], 7, 0)
		teken.call(["......", ".V....", ".VVV..", ".VVVVV", ".VVVVV", "..V.V."] if op else ["......", "......", "..VVVV", ".VVVVV", ".V.V.V", "......"], 1, 0)
		teken.call(["......", "....V.", "..VVV.", "VVVVV.", "VVVVV.", ".V.V.."] if op else ["......", "......", "VVVV..", "VVVVV.", "V.V.V.", "......"], 11, 0)
	return v

## Een wolkje, stil in de lucht. 1 er komt een snoet uit, 2 een schaap, 3 het rent, 4 het blaat.
static func schaapwolk(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var b := 48
	var h := 34
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	_bollen(img, [Vector3(17, 17, 7.5), Vector3(24, 13, 8.5), Vector3(32, 14, 8.0), Vector3(38, 18, 6.0), Vector3(26, 19, 8.0)], 24 if k == 0 else 26)
	var zet := func(r: Array, x0: int, y0: int) -> void:
		for y in r.size():
			for x in str(r[y]).length():
				var c: String = r[y][x]
				if c != ".": img.set_pixel(x0 + x, y0 + y, {"k": OOG, "n": Palet.LILA[4], "s": Palet.LILA[2], "p": Palet.ROZE[2], "w": WIT[0], "l": Palet.LILA[1]}[c])
	if k >= 2:
		var poot: Array = ["ss..ss.....ss..ss", "ss..ss.....ss..ss", "ss..ss.....ss..ss", "nn..nn.....nn..nn"] if k != 3 else [".ss..ss....ss.ss.", "ss....ss..ss...ss", "s......s.ss.....s", "n......nnn......n"]
		zet.call(poot, 18, 25)
	if k >= 1:
		zet.call([".nn....", "nlln.nn", ".nsssln", ".sskssn", ".ssksss", "ssssss.", "pssss..", ".sss..."] if k != 4 else [".nn....", "nlln.nn", ".nsssln", ".snsssn", ".ssssss", "ssssss.", "pkks...", ".pkks..", "..ss..."], 8, 12)
	return Art.Plaat.new(img, -24, -24)

static func _bollen(img: Image, bol: Array, voet: int, licht := Color("#FFFFFF"), schaduw := Color("#DDE7F4")) -> void:
	for y in img.get_height():
		for x in img.get_width():
			if y > voet: continue
			var beste := -9.0
			for q: Vector3 in bol: beste = maxf(beste, 1.0 - Vector2(x - q.x, y - q.y).length() / q.z)
			if beste < 0.0: continue
			img.set_pixel(x, y, schaduw if y > voet - 3 or (beste < 0.3 and y > voet - 8 and x < bol[1].x) else licht)

## Een wolk die voorbijdrijft: elk beeldje staat `stap` px verder, van links buiten beeld naar rechts. Het voetpunt is midden boven in beeld.
static func drijfwolk(p := {}) -> Art.Plaat:
	var klein: bool = p.get("klein", false)
	var b := 32 if klein else 58
	var h := 12 if klein else 22
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	if klein: _bollen(img, [Vector3(8, 9, 5.5), Vector3(15, 6, 6.0), Vector3(23, 8, 5.5), Vector3(27, 10, 4)], 10, Color("#F9FCFF"), Color("#E3ECF6"))
	else: _bollen(img, [Vector3(11, 16, 8.0), Vector3(22, 11, 10.5), Vector3(34, 9, 9.0), Vector3(43, 14, 9.0), Vector3(51, 17, 5.5)], 20)
	return Art.Plaat.new(img, -135 - b + int(p.get("beeld", 0)) * int(p.get("stap", 2)), -h)

static func vlinder(p := {}) -> Art.Plaat:
	var k: Dictionary = {"o": Palet.GEEL[1], "O": Palet.HERFST[2]} if p.get("soort", 0) == 0 else {"o": Palet.BLAUW[1], "O": Palet.BLAUW[3]}
	return Teken.vel([["oo..oo", "oOoOOo", ".oOOo.", ".o..o."], [".o..o.", ".oOOo.", "..OO..", "..oo.."], ["......", ".oOo..", ".OOo..", "..O..."]][[0, 1, 2, 1][int(p.get("beeld", 0)) % 4]], k, -3, -3)

## Koren en klaprozen helemaal vooraan, tegen de onderrand: 88 breed, links hoog en naar rechts lager. zaad.
static func halmen_voor(p := {}) -> Art.Plaat:
	var zaad: int = p.get("zaad", 1)
	var img := Image.create_empty(96, 64, false, Image.FORMAT_RGBA8)
	var zet := func(x: int, y: int, k: Color) -> void: if x >= 0 and y >= 0 and x < 96 and y < 64: img.set_pixel(x, y, k)
	for i in 46:                                        # gras aan de voet
		var x := Ruis.heel(i, 20, zaad) % 92
		var hoog := int((5 + Ruis.heel(i, 21, zaad) % 11) * (1.0 - 0.5 * x / 92.0))
		for j in hoog:
			for d in 2: zet.call(x + d + j / 6, 63 - j, Palet.GRAS[(5 if j < hoog * 0.4 else 4) - d])
	var aar := ["..l.", ".lb.", "nbba", "ncba", ".nca", "nbca", "ncba", ".nca", "nbca", "ncba", ".ncc", ".ns."]
	var roos := ["..aaaa...", ".aabbaaa.", "abbbbbbaa", "abbkkbbba", "nbbkkbbbn", ".nbbbbbn.", "..nnsnn.."]
	var kl := {"l": Palet.GEEL[0], "a": Palet.GEEL[1], "b": Palet.GEEL[2], "c": Palet.GEEL[3], "n": Palet.GEEL[5], "s": Palet.WEI[4]}
	var kr := {"a": Palet.ROOD[1], "b": Palet.ROOD[2], "n": Palet.ROOD[4], "k": OOG, "s": Palet.GRAS[5]}
	for rang in 2:                                      # eerst de achterste halmen
		for i in 11:
			var x := i * 8 + rang * 4 + Ruis.heel(i, 1 + rang, zaad) % 4
			var hoog := int((36 + Ruis.heel(i, 3 + rang, zaad) % 12 - rang * 8) * (1.0 - 0.70 * x / 92.0))
			var bloem: bool = rang == 1 and i in [1, 4, 8]
			var buig := (Ruis.punt(i, 5 + rang, zaad) - 0.4) * 7.0
			if i > 8 and not bloem: continue
			var top := 0
			for j in hoog:
				top = roundi(x + pow(float(j) / hoog, 2.0) * buig)
				zet.call(top, 63 - j, (Palet.GRAS[5] if bloem else Palet.WEI[5]) if j < hoog / 2 else (Palet.GRAS[4] if bloem else Palet.WEI[4]))
				zet.call(top + 1, 63 - j, Palet.GRAS[3] if bloem else Palet.WEI[2])
			var t: Array = roos if bloem else aar
			for y in t.size():
				for q in str(t[y]).length():
					var c: String = t[y][q]
					if c != ".": zet.call(top - (4 if bloem else 1) + q, 63 - hoog - t.size() + 1 + y, (kr if bloem else kl)[c])
	return Art.Plaat.new(img, 0, -63)
