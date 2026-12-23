# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het station: het gebouw met de klokkentoren, de tunnel, de trein, en wat er leeft.
## Alles wat langs het spoor staat loopt langs z; de kant naar ons toe is +x (die vangt het licht).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Rijden := preload("res://voorwerpen/rijden.gd")

const OOG := Color("#4A3F47")
const MUUR := [Color("#FFF1BE"), Color("#FFE9A8"), Color("#FBDD94")]
const LEI: Array = Palet.LILA
const DONKER := Color("#5D5670")

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["rook", "reuzenrad", "ballonnen", "schaap"]

static func tabel() -> Dictionary:
	return {"stationshuis": stationshuis, "tunnelmond": tunnelmond, "loco": loco, "wagon": wagon, "rook": rook, "klokplaat": klokplaat,
		"reuzenrad": reuzenrad, "wisselstand": wisselstand, "koffers": koffers, "tulpenbak": tulpenbak, "kermisbord": kermisbord,
		"ballonnen": ballonnen, "schaap": schaap,
		# alleen voor de slagschaduw van wat hieronder een plaatje is
		"locovorm": _locovorm, "wisselvorm": _wisselvorm, "bordvorm": _bordvorm}

# ------------------------------------------------------------------ gereedschap

## Plaatjes over elkaar: [[Plaat, dx, dy], ...] wordt een Plaat met hetzelfde voetpunt.
static func _samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for i in lijst.size():
		var p: Art.Plaat = lijst[i][0]
		var q := Rect2i(p.dx + lijst[i][1], p.dy + lijst[i][2], p.img.get_width(), p.img.get_height())
		r = q if i == 0 else r.merge(q)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for l in lijst:
		var p: Art.Plaat = l[0]
		img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx + l[1], p.dy + l[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een plat vlak met de voorkant naar +x, op de pixel precies: `f(z, y)` geeft een kleur of null. Voetpunt = midden (0, 0).
static func _plat(r: float, f: Callable) -> Art.Plaat:
	var n := ceili(r * 2.0) + 2
	var hoog := ceili(r * 3.0) + 4
	var img := Image.create_empty(n * 2 + 1, hoog * 2 + 1, false, Image.FORMAT_RGBA8)
	for px in range(-n, n + 1):
		for py in range(-hoog, hoog + 1):
			var z := -px / 2.0
			var k = f.call(z, (z - py) / 2.0)
			if k != null: img.set_pixel(px + n, py + hoog, k)
	return Art.Plaat.new(img, -n, -hoog)

static func _lijn(z: float, y: float, a: Vector2, b: Vector2) -> float:
	return Vector2(z, y).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(z, y), a, b))

# ------------------------------------------------------------------ het gebouw

## Voorkant op x = 0, van z = -27 tot 27. Voetpunt: midden van de voorkant.
static func stationshuis(p := {}) -> Array:
	var v: Array = []
	const L := 27
	const H := 27
	for y in H:
		for z in range(-L, L + 1):
			if absi(z) < 10: continue
			v.append({"x": 0, "y": y, "z": z, "k": _muur(z, y, H)})
		for x in range(-24, 0): v.append({"x": x, "y": y, "z": L, "k": _muur(x, y, H)})
	for z in [-L, L]: Vorm.bx(v, 1, 3, z - (1 if z > 0 else 0), 1, H - 5, 2, Palet.WITHOUT[0])
	Vorm.bx(v, 1, H - 3, -L, 1, 2, L * 2 + 1, Palet.WITHOUT[1])
	for j in 13:
		for x in range(-24 + j, 1 - j): v.append({"x": x, "y": H + j, "z": L, "k": MUUR[1]})
	# het dak: leien, met een lichte rand
	for j in 15:
		for z in range(-L - 2, L + 3):
			var c: Color = _lei(z, j)
			if z > L: c = Palet.WITHOUT[1]
			elif z < -L: c = LEI[4]
			for k in 2:
				v.append({"x": 3 - j - k, "y": H - 1 + j, "z": z, "k": c})
				v.append({"x": -27 + j + k, "y": H - 1 + j, "z": z, "k": c})
	Vorm.bx(v, 3, H - 2, -L - 2, 1, 1, L * 2 + 5, Palet.MINT[3])                        # de goot
	Vorm.bx(v, -13, H + 13, -L - 2, 3, 2, L * 2 + 4, LEI[4])
	Vorm.bx(v, -11, H + 6, 15, 6, 15, 6, Palet.BAKSTEEN[2])
	Vorm.verf(v, -11, -5, H + 9, H + 9, 14, 21, Palet.BAKSTEEN[1])
	Vorm.bx(v, -12, H + 20, 14, 8, 2, 8, Palet.WITHOUT[1])
	var nacht: bool = p.get("nacht", false)
	for z in [-19, 18]: _raam(v, z, nacht)
	_toren(v, nacht)
	return v

static func _muur(a: int, y: int, h: int) -> Color:
	if y < 4: return Palet.STEEN[1 if posmod(a + (3 if y > 1 else 0), 6) else 2]
	if y == h - 1: return MUUR[2]
	return MUUR[0] if Ruis.vlek(a, y, 9.0, 3) > 0.5 else MUUR[1]

static func _lei(a: int, j: int) -> Color:
	if j % 2 == 0: return LEI[3]
	return LEI[2].lerp(LEI[3], 0.55 * (Ruis.heel(floori((a + (j >> 1 & 1) * 2) / 4.0), j >> 1, 3) % 3) / 2.0)

## Een breed boograam met een bloembak eronder.
static func _ruit(z: int, y: int, nacht: bool) -> Color:
	if nacht: return Palet.LICHT
	return Palet.BLAUW[0] if posmod(z * 2 - y, 9) < 3 else Palet.BLAUW[1]

static func _raam(v: Array, m: int, nacht: bool) -> void:
	for z in range(-6, 7):
		for y in range(0, 16):
			var boog := 10.0 + sqrt(maxf(0.0, 36.0 - z * z)) * 0.8
			if y > boog: continue
			var rand := absi(z) >= 5 or y > boog - 1.3 or y == 0
			var c: Color = Palet.WITHOUT[0] if rand or z == 0 or y == 8 else _ruit(z, y, nacht)
			v.append({"x": 1, "y": 8 + y, "z": m + z, "k": c})
	Vorm.bx(v, 1, 5, m - 6, 4, 3, 13, Palet.MINT[2])
	Vorm.verf(v, 4, 4, 7, 7, m - 6, m + 6, Palet.MINT[1])
	for i in 7:
		Vorm.bx(v, 2, 8, m - 6 + i * 2, 3, 1 + i % 2, 1, Palet.GRAS[4])
		Vorm.bx(v, 2 + i % 2, 9 + i % 2, m - 6 + i * 2, 2, 2, 2 if i < 6 else 1, [Palet.ROZE[2], Palet.ROZE[1], Palet.ROOD[2]][i % 3])

## De toren steekt een stukje naar voren en draagt de klok (die is een los ding).
static func _toren(v: Array, nacht: bool) -> void:
	const T := 45
	for y in T:
		for z in range(-10, 11): v.append({"x": 3, "y": y, "z": z, "k": _muur(z, y, T)})
		for x in range(-17, 3): v.append({"x": x, "y": y, "z": 10, "k": _muur(x, y, T)})
		if y > 3 and y / 3 % 2 == 0:
			for z in [-10, 9]: Vorm.bx(v, 4, y, z, 1, 1, 2, Palet.WITHOUT[0])
			Vorm.bx(v, 1, y, 11, 3, 1, 1, Palet.WITHOUT[0])
	for y in [26, T - 1]:
		Vorm.bx(v, 4, y, -11, 2, 2, 23, Palet.WITHOUT[0])
		Vorm.bx(v, -17, y, 11, 22, 2, 2, Palet.WITHOUT[0])
	# de spits: eerst wijd uit, dan steil
	for j in 18:
		var r: float = 13.0 - j if j < 3 else 10.4 - (j - 3) * 0.7
		var q := roundi(r)
		for a in range(-q, q + 1):
			var c: Color = _lei(a, j)
			for k in 2:
				v.append({"x": -7 + q - k, "y": T + 1 + j, "z": a, "k": c})
				v.append({"x": -7 + a, "y": T + 1 + j, "z": q - k, "k": c})
	Vorm.bx(v, -7, T + 18, 0, 1, 6, 1, Palet.GEEL[3])
	Vorm.ell(v, -7, T + 20, 0, 1.6, 1.6, 1.6, Palet.GEEL[2])
	# de deur
	for z in range(-7, 8):
		for y in range(0, 23):
			var boog := 14.0 + sqrt(maxf(0.0, 49.0 - z * z))
			if y > boog: continue
			var rand := absi(z) >= 6 or y > boog - 1.5
			var c: Color = Palet.WITHOUT[0] if rand else Palet.MINT[3]
			if not rand:
				if z == 0: c = Palet.MINT[4]
				elif y > 13: c = _ruit(z, y, nacht)
				elif absi(z) in [2, 3, 4] and y > 6 and y < 12: c = _ruit(z, y, nacht)
				elif y == 4 or y == 13: c = Palet.MINT[2]
			v.append({"x": 4, "y": y, "z": z, "k": c})
	for z in [-2, 2]: Vorm.bx(v, 5, 7, z - (1 if z > 0 else 0) + (1 if z < 0 else 0), 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, 4, 0, -7, 4, 1, 15, Palet.STEEN[1])

## De klok, op de pixel precies. 0 gewoon, 1 een muis kijkt over de rand, 2 hij stapt op de grote wijzer,
## 3, 4 de wijzer zakt terug, 5, 6 de muis bungelt eraan, 7 hij is eraf en de wijzer schiet omhoog.
static func klokplaat(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var groot: float = [0, 0, -5, -56, -110, -192, -170, 18][k]            # graden van de grote wijzer, 0 = boven, rechtsom; stil is het vier uur
	var klein: float = 120.0 if k < 4 else 112.0
	var tik := func(g: float, l: float) -> Vector2: return Vector2(-sin(deg_to_rad(g)), cos(deg_to_rad(g))) * l   # -z is rechts
	var plaat := _plat(9.5, func(z: float, y: float):
		var d := Vector2(z, y).length()
		if d > 8.6: return null
		if d > 7.6: return Palet.GEEL[4] if d > 8.1 else Palet.GEEL[2]
		if _lijn(z, y, Vector2.ZERO, tik.call(groot, 6.0)) < 0.42 or _lijn(z, y, Vector2.ZERO, tik.call(klein, 4.4)) < 0.6: return DONKER
		if d < 1.0: return Palet.ROOD[2]
		var hoek := fposmod(rad_to_deg(atan2(-z, y)), 30.0)
		if d > 5.9 and d < 7.0 and minf(hoek, 30.0 - hoek) < 4.4: return LEI[3]
		return Palet.LICHT)
	if k == 0 or k == 7: return plaat
	var grijs := {"g": Palet.STEEN[2], "G": Palet.STEEN[3], "d": Palet.STEEN[5], "p": Palet.ROZE[2], "x": OOG, "w": Palet.WITHOUT[0]}
	if k == 1:
		return _samen([[Teken.vel([".ddd...ddd.", "dgpgd.dgpgd", "dgpggdggpgd", ".dgggggggd.", "dggxgggxggd", "dgggggggggd", "dggggpggggd", "dgggggggggd", ".ddddddddd."], grijs), 5, -17], [plaat, 0, 0]])
	var t: Vector2 = tik.call(groot, 5.6)
	var px := roundi(-t.x * 2.0)
	var py := roundi(t.x - 2.0 * t.y)
	var muis: Art.Plaat
	if k == 2: muis = Teken.vel(["..dd.dd...", ".dgpdgpd..", ".dggggggd.", "dgxggxgggd", "dgggggggGd", "pgggggGGd.", ".dgggGGGdd", "..dgwgGd.p", "..dgddgd..", "..dd..dd.."], grijs)
	else: muis = Teken.vel(["..dg..gd..", "..dgddgd..", ".dgpdgpgd.", ".dggggggd.", "dgxggxgggd", "dggpgggggd", ".dgggggGd.", ".dgwwggGd.", ".dgwwgGGd.", "..dgggGdd.", "..dGddGd.p", "..dd..dd.p", "........p."] if k != 5 else ["..dg..gd..", "..dgddgd..", ".dgpdgpgd.", ".dggggggd.", "dgxggxgggd", "dggpgggggd", ".dgggggGd.", "..dgwwgGGd", "...dgwwGGd", "....dggGd.", "....dGGdGd", "..pp.dd.dd"], grijs, -5, 0)
	return _samen([[plaat, 0, 0], [muis, px, py + (1 if k == 2 else -1)]])

# ------------------------------------------------------------------ de tunnel

## Hoe hoog de heuvel is (px) op een plek; de tunnel en de grond gebruiken dezelfde vorm.
static func heuvel(x: float, z: float) -> float:
	if z > -4.0: return 0.0
	var breed := smoothstep(2.0, 38.0, x)
	var achter := 1.0 - smoothstep(0.0, 1.0, (-22.0 - z) / 32.0)
	var voor := smoothstep(0.0, 1.0, (-3.0 - z) / 17.0)
	return 86.0 * breed * achter * lerpf(voor, 0.88 + 0.12 * voor, smoothstep(17.0, 26.0, x))

## Stenen boog tegen de heuvel. Voetpunt: midden van het spoor op de voorkant (x = 40, z = -2); y = -3 is het spoorbed.
static func tunnelmond(_p := {}) -> Array:
	var v: Array = []
	for x in range(-23, 41):
		var top := 35 - maxi(0, (x - 18) / 2)
		if x < -15: top = [26, 26, 26, 26, 31, 31, 31, 31][x + 23]
		for y in range(-3, top + 1):
			var d := Vector2(x, maxf(0.0, y - 16.0)).length()
			if d < 12.5: continue
			var c := _steen(x, y)
			if d < 16.0:
				var h := floori(rad_to_deg(atan2(maxf(0.0, y - 16.0), x)) / 16.0) if y > 16 else floori(y / 5.0)
				c = Palet.WITHOUT[1] if posmod(h, 2) else Palet.STEEN[1]
				v.append({"x": x, "y": y, "z": 0, "k": c})
			if y >= top - 1: c = Palet.STEEN[0]
			for z in [-1, -2, -3]:
				if z == -1 or d < 14.0 or y >= top - 1: v.append({"x": x, "y": y, "z": z, "k": c})
	# de opening: een plat vlak waarop de diepte geschilderd is (binnenmuur, rails, donker)
	for x in range(-13, 14):
		for y in range(-3, 30):
			if not _open(x, y): continue
			var t := 0
			while t < 9 and _open(x - t, y - t): t += 1
			var c: Color = Palet.GROT[5]
			if t < 9:
				var vloer_ := y - t < -3
				var o := absi(x - t)
				c = Palet.GROT[4] if t < 5 or (vloer_ and t < 7) else Palet.GROT[5].lerp(Palet.GROT[4], 0.5)
				if vloer_ and o in [5, 6]: c = Palet.STEEN[3] if t < 4 else Palet.STEEN[5]
			v.append({"x": x, "y": y, "z": -1, "k": c})
	# een sluitsteen met een hartje
	Vorm.bx(v, -3, 26, 1, 7, 8, 1, Palet.WITHOUT[0])
	for q in [[-2, 31, 2], [1, 31, 2], [-2, 30, 5], [-1, 29, 3], [0, 28, 1]]: Vorm.bx(v, q[0], q[1], 2, q[2], 1, 1, Palet.ROZE[3])
	return v

static func _open(x: int, y: int) -> bool:
	return y >= -3 and Vector2(x, maxf(0.0, y - 16.0)).length() < 12.5

static func _steen(x: int, y: int) -> Color:
	var rij := floori(y / 4.0)
	var a := x + (4 if posmod(rij, 2) else 0) + Ruis.heel(rij, 1, 4) % 3
	if posmod(y, 4) == 0 or posmod(a, 8) == 0: return Palet.ROTS[3]
	return [Palet.ROTS[1], Palet.ROTS[2], Palet.STEEN[2], Palet.ROTS[1]][Ruis.heel(floori(a / 8.0), rij, 6) % 4]

# ------------------------------------------------------------------ de trein (gebouwd langs x, daarna omgeklapt)

## De locomotief, neus naar +z, met een das met een blauwe pet in het raam. 0 staat, 1 en 3 hangt de das naar buiten en zwaait, 2 de pijp krimpt,
## 4 en 5 de pijp zwelt op, 6 vogel komt eruit, 7 vogel kijkt boos, 8 vogel duikt weg.
static func loco(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijst := [[Art.bak(_locovorm(p)), 0, 0]]
	var buiten := k in [1, 3, 6, 7]
	var kl := {"b": Palet.BLAUW[3], "B": Palet.BLAUW[5], "c": Palet.BLAUW[2], "y": Palet.GEEL[2], "w": Palet.WITHOUT[0], "W": Palet.WITHOUT[2], "d": DONKER, "n": OOG, "s": Palet.STEEN[4], "p": Palet.ROZE[1]}
	var das := ["....ccccccc....", "..cbbbbybbbbb..", "..bbbbyyybbbb..", ".BBBBBBBBBBBBB.", ".swdddwwwdddws.", ".swdddwwwdddws.", ".swdwnwwwnwdws.", ".swdnnwwwnndws.", ".sWddwwwwwddWs.", "..sWwwnnnwwWs..", "..sWwwwnwwwWs..", "...sWwwwwwWs..."]
	if buiten: das.append_array(["...bbbbbbbbb...", "..Bbbbbbbbbbb..", "..Bbbbbbbbbbb.."])
	lijst.append([Teken.vel(das, kl, -7, 0), 41 if buiten else 39, -48 if buiten else -49])
	if k in [1, 3]:
		var zwaai := ["..sws", ".swww", ".swwW", "..sWs", ".bbb.", "bbb..", "bb..."] if k == 1 else [".....", "bb.ss", "bbbww", ".bbwW", "...sW"]
		lijst.append([Teken.vel(zwaai, kl, 0, 0), 49, -43 if k == 1 else -36])
	elif k in [6, 7]: lijst.append([Teken.vel([".nn.", "nWWn", ".nn."], kl, 0, 0), 39, -39])          # zijn mond valt open
	return _samen(lijst)

static func _locovorm(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var r: Array = Palet.ROOD
	# onderstel en wielen
	Vorm.bx(v, -18, 4, -6, 36, 3, 12, DONKER)
	for x in [-11, 0]: Rijden.wiel(v, x, 5, 6, 5.0, r[3], 2, 8, Palet.GEEL[2])
	Rijden.wiel(v, 11, 3, 6, 3.0, r[3], 2, 6, Palet.GEEL[2])
	Vorm.bx(v, -11, 4, 8, 12, 1, 1, Palet.STEEN[0])
	Vorm.bx(v, 1, 5, 8, 10, 1, 1, Palet.STEEN[2])
	Vorm.bx(v, 8, 5, 6, 7, 5, 3, r[2])
	Vorm.bx(v, 8, 9, 6, 7, 1, 3, Palet.GEEL[2])
	Vorm.bx(v, -18, 8, -8, 37, 2, 16, r[3])
	Vorm.bx(v, -18, 9, 7, 37, 1, 1, Palet.GEEL[2])
	# de ketel
	for x in range(-6, 17):
		var rook_: bool = x > 9
		var str_ := 6.5 if rook_ else 6.0
		for y in range(-7, 8):
			for z in range(-7, 8):
				var d := Vector2(y, z).length()
				if d > str_ + 0.2 or (d < str_ - 1.4 and x < 16): continue
				var c: Color = DONKER if rook_ else (Palet.GEEL[2] if x in [-1, 4, 9] else r[2])
				if x == 16: c = DONKER if d > 5.3 else (Palet.STEEN[4] if d > 3.6 and d < 4.5 else (Palet.STEEN[3] if d > 1.2 and not (y == 0 and z > 0) else Palet.GEEL[2]))
				v.append({"x": x, "y": 16 + y, "z": z, "k": c})
	Vorm.ell(v, 1, 22.0, 0, 2.6, 3.4, 2.6, Palet.GEEL[2], {"ymin": 21})
	# de lamp en de bumper
	Vorm.bx(v, 15, 22, -2, 3, 5, 5, Palet.GEEL[3])
	Vorm.bx(v, 18, 23, -1, 1, 3, 3, Palet.LICHT)
	Vorm.bx(v, 18, 4, -8, 2, 4, 16, r[2])
	Vorm.verf(v, 19, 19, 4, 4, -8, 8, r[3])
	for z in [-6, 4]:
		Vorm.bx(v, 20, 5, z, 1, 2, 2, Palet.STEEN[4])
		Vorm.bx(v, 21, 4, z - 1, 1, 4, 4, Palet.GEEL[2])
	for j in 4: Vorm.bx(v, 18, j, -7 + j / 2, 4 - j, 1, 14 - j / 2 * 2, Palet.STEEN[3] if j % 2 else Palet.STEEN[4])
	# het hok van de machinist
	Vorm.bx(v, -16, 12, -6, 10, 13, 1, Palet.AARDE[4])
	Vorm.bx(v, -16, 12, -6, 1, 13, 13, Palet.AARDE[4])
	for y in range(10, 27):
		for z in [-8, 7]:
			for x in range(-18, -5):
				var gat := x > -17 and x < -7 and y > 14 and y < 25
				if not gat: v.append({"x": x, "y": y, "z": z, "k": Palet.GEEL[2] if y == 14 and x > -18 and x < -6 else r[2]})
		for z in range(-7, 7):
			v.append({"x": -6, "y": y, "z": z, "k": r[2] if not (y > 18 and y < 24 and absi(z) in range(2, 6)) else Palet.LICHT})
			if y < 16: v.append({"x": -17, "y": y, "z": z, "k": r[3]})
	for x in range(-20, -3):
		for z in range(-10, 10):
			var y := 27 + int(1.9 - absf(z + 0.5) * 0.2)
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, Palet.WITHOUT[0] if x > -20 and x < -4 and absf(z + 0.5) < 9 else Palet.WITHOUT[2])
	_pijp(v, k)
	return Vorm.draai(v)

static func _pijp(v: Array, k: int) -> void:
	var dik: float = [0.0, 0.0, 0.6, 0.0, 1.6, 3.0, 0.4, 0.0, 0.0][k]
	var hoog: int = [12, 12, 8, 14, 12, 12, 13, 12, 12][k]
	for j in hoog:
		var t := float(j) / (hoog - 1)
		var r := 2.3 + dik * sin(t * PI)
		if j > hoog - 5: r = 2.8 + (j - hoog + 5) * 0.5 + dik * 0.3
		Vorm.cil(v, 12, 22 + j, 0, r, 1, Palet.GEEL[2] if j == hoog - 2 else (Palet.GEEL[1] if j == hoog - 1 else DONKER))
	Vorm.cil(v, 12, 22 + hoog - 1, 0, 2.6, 1, Palet.GROT[5])
	if k < 6: return
	# het vogeltje dat in de pijp woont, zwart van het roet
	var y: float = 22 + hoog + [1.0, 4.0, -1.0][k - 6]
	Vorm.ell(v, 12, y - 1, 0, 3.2, 3.4, 3.2, Palet.STEEN[5], {"ymin": 22 + hoog - 1})
	Vorm.ell(v, 12.4, y + 3, 0, 3.4, 3.2, 3.4, Palet.STEEN[5], {"ymin": 22 + hoog - 1})
	if k == 8: return
	for s in [-1, 1]:
		Vorm.bx(v, 15, roundi(y) + 3, s * 2 - (1 if s > 0 else 0), 1, 2, 2, Palet.WITHOUT[0])
		Vorm.bx(v, 16, roundi(y) + 3, s * 2 - (1 if s > 0 else 0) + (0 if s > 0 else 1), 1, 1, 1, OOG)
	Vorm.bx(v, 15, roundi(y) + 1, -1, 3, 2, 3, Palet.GEEL[3])
	for i in 3: Vorm.bx(v, 11 + i, roundi(y) + 6, i - 1, 1, 2 + i % 2, 1, Palet.STEEN[4])

## De wagon. Achter het raam zie je een stuk hals: 0. 1 dakluik open met oren, 2 kop eruit, 3 knippert, 4 hogerop met zonnebril, 5 nog hoger.
static func wagon(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var b: Array = Palet.MINT
	Vorm.bx(v, -14, 4, -6, 28, 3, 12, DONKER)
	for x in [-9, 9]: Rijden.wiel(v, x, 3, 6, 3.4, DONKER, 2, 6, Palet.GEEL[2])
	for y in range(7, 24):
		var c: Color = b[3] if y < 13 else Palet.WITHOUT[0]
		if y in [7, 13]: c = Palet.GEEL[2]
		elif y == 23: c = b[4]
		for x in range(-15, 15):
			for z in [-8, 7]:
				var m := posmod(x + 15, 10)
				if y > 14 and y < 22 and m > 1 and m < 8: continue
				v.append({"x": x, "y": y, "z": z, "k": c})
		for z in range(-7, 7):
			for x in [-15, 14]: v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.bx(v, -14, 7, -7, 28, 7, 13, Palet.LICHT_D if p.get("nacht", false) else Palet.PLEISTER[2])       # banken
	Vorm.bx(v, -14, 14, -6, 28, 9, 1, Palet.LICHT if p.get("nacht", false) else Palet.ROZE[1])      # de wand aan de overkant
	for x in [-13, 10]:                                                    # gordijntjes
		for z in [6]: Vorm.bx(v, x, 15, z, 3, 7, 1, Palet.ROZE[3])
	var open_ := k > 0
	for x in range(-17, 17):
		for z in range(-9, 9):
			if open_ and absi(x) < 5 and absi(z) < 5: continue
			var y := 24 + int(2.9 - absf(z + 0.5) * 0.33)
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, b[1] if x > -17 and x < 16 and absf(z + 0.5) < 8 else b[2])
	if open_:
		for z in range(-5, 6): Vorm.bx(v, -7, 27, z, 1, 10, 1, b[2] if absi(z) < 5 else b[3])
	else:
		Vorm.bx(v, -5, 27, -5, 10, 1, 10, b[2])
		Vorm.bx(v, -1, 28, 2, 3, 1, 1, Palet.GEEL[2])
	v = Vorm.draai(v)
	_giraf(v, k)
	Vorm.bx(v, -1, 5, 15, 2, 2, 5, DONKER)                                 # koppeling
	return v

## In de gewone stand: x = naar ons toe, z = langs de wagon. De hals staat vlak achter het middelste raam.
static func _giraf(v: Array, k: int) -> void:
	var geel: Color = Palet.GEEL[2]
	var vlek: Color = Palet.HERFST[4]
	var top: int = [22, 24, 32, 32, 42, 52][k]
	var n := v.size()
	Vorm.cil(v, 2, 8, 0, 3.4, maxi(1, top - 8), geel)
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var a: int = q["z"] - q["x"] + 40 + (2 if q["y"] / 5 % 2 else 0)      # vlekken om en om, met een lichte rand ertussen
		if q["y"] % 5 > 1 and a % 4 > 0: q["k"] = vlek if q["y"] % 5 > 2 else Palet.HERFST[3]
	if k == 0: return
	var y := top + 1 if k > 1 else 23
	n = v.size()
	Vorm.ell(v, 2.5, y + 2.5, 0, 4.6, 4.4, 4.4, geel, {"e": 2.5})
	Vorm.ell(v, 7.0, y + 0.8, 0, 3.6, 2.8, 3.8, Palet.GEEL[0], {"e": 2.6})
	for s in [-1, 1]:
		var a := func(m: int, breed: int) -> int: return m if s > 0 else 1 - m - breed      # links en rechts gelijk om z = 0,5
		Vorm.bx(v, 1, y + 6, s * 2, 1, 3, 1, geel)
		Vorm.bx(v, 0, y + 9, s * 2 - (1 if s < 0 else 0), 2, 2, 2, vlek)
		Vorm.bx(v, 0, y + 3, 4 if s > 0 else -7, 2, 2, 4, geel)
		Vorm.verf(v, 10, 11, y + 1, y + 1, s * 2, s * 2, vlek)
		if k == 4:
			Vorm.bx(v, 7, y + 3, -5 if s < 0 else 1, 1, 3, 4, LEI[5])
			Vorm.bx(v, 8, y + 4, -4 if s < 0 else 2, 1, 1, 1, LEI[1])
		else:
			for i in range(n, v.size()):
				if v[i]["z"] == s * 3 and v[i]["y"] in ([y + 3, y + 4, y + 5] if k != 3 else [y + 4]) and v[i]["x"] >= 5: v[i]["k"] = OOG
	if k == 4: Vorm.bx(v, 7, y + 5, -5, 1, 1, 10, Palet.ROZE[3])
	if k in [2, 5]: for s in [-1, 1]: Vorm.verf(v, 5, 9, y + 5, y + 5, s * 3, s * 3, Palet.WITHOUT[0])

## Rookwolkjes uit de pijp, 8 beeldjes achter elkaar.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const B := 60
	const H := 84
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var bol: Array = []
	for i in 3:
		var t := fposmod(k / 8.0 + i / 3.0, 1.0)
		var r := (2.5 + 9.0 * sqrt(t)) * (1.0 if t < 0.72 else maxf(0.0, 1.0 - (t - 0.72) * 3.4))
		var m := Vector2(42 - 10.0 * t - 25.0 * t * t + sin(t * 7.0 + i) * 1.5, H - 5 - 66.0 * t)      # naar links, dan blijft de klok vrij
		if r < 1.6: continue
		for q in [[0.0, 0.0, 1.0], [-0.75, 0.25, 0.66], [0.8, 0.15, 0.7], [0.15, -0.6, 0.62]]: bol.append(Vector3(m.x + q[0] * r, m.y + q[1] * r, r * q[2]))
	for y in H:
		for x in B:
			var d := -9.0
			var laag := 0.0
			var rand := 9.0
			for q: Vector3 in bol:
				var a := 1.0 - Vector2(x - q.x, y - q.y).length() / q.z
				if a > d:
					d = a
					rand = a * q.z
					laag = (y - q.y) / q.z - (x - q.x) / q.z * 0.5
			if d < 0.0: continue
			img.set_pixel(x, y, Color("#B9B0CC") if rand < 1.0 else Color("#D9D3E2") if laag > 0.42 else (Color("#EFEBF1") if laag > 0.0 else Color("#FFFFFF")))
	return Art.Plaat.new(img, -42, -H + 1)

# ------------------------------------------------------------------ in de verte

## Een reuzenrad, ver weg: daar is de kermis. 16 beeldjes is een halve slag; dan staan de kleuren weer gelijk.
static func reuzenrad(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const R := 15
	var img := Image.create_empty(R * 2 + 9, R * 2 + 18, false, Image.FORMAT_RGBA8)
	var m := Vector2(R + 4, R + 4)
	var zet := func(x: int, y: int, c: Color) -> void:
		if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, c)
	var bleek := Color("#DDEBF2")
	var poot: Color = Palet.LILA[3].lerp(bleek, 0.35)
	for i in 28:
		for s in [-1, 1]: zet.call(int(m.x + s * i * 0.36), int(m.y + i), poot)
	var ring: Color = Palet.WITHOUT[0]
	for a in 160:
		var t := TAU * a / 160.0
		zet.call(roundi(m.x + cos(t) * R), roundi(m.y + sin(t) * R), Palet.ROZE[3].lerp(bleek, 0.25))
		if a % 2: zet.call(roundi(m.x + cos(t) * (R - 5)), roundi(m.y + sin(t) * (R - 5)), ring)
	for i in 8:
		var t := TAU * (i + k / 4.0) / 8.0
		for j in range(2, R): zet.call(roundi(m.x + cos(t) * j), roundi(m.y + sin(t) * j), ring)
	for i in 8:
		var t := TAU * (i + k / 4.0) / 8.0
		var c: Color = [Palet.ROOD[2], Palet.GEEL[2], Palet.BLAUW[3], Palet.MINT[3]][i % 4].lerp(bleek, 0.12)
		var x := roundi(m.x + cos(t) * R)
		var y := roundi(m.y + sin(t) * R)
		for a in range(-1, 2):
			zet.call(x + a, y, c.lightened(0.25))
			zet.call(x + a, y + 1, c)
			zet.call(x + a, y + 2, c)
	for a in range(-1, 2):
		for c in range(-1, 2): zet.call(int(m.x) + a, int(m.y) + c, Palet.GEEL[3])
	return Art.Plaat.new(img, -R - 4, -R - 4)

## Een schaap boven op de heuvel. 0 kijkt rond, 1 graast, 2 kijkt op, 3 boller, 4 zo bol als een wolk, met bungelende pootjes.
static func schaap(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var bol: float = [0.0, 0.0, 0.0, 1.5, 2.9][k]
	for q in [[-3, -2], [2, -2], [-3, 2], [2, 2]]: Vorm.bx(v, q[0], 0, q[1], 1, 3, 1, Palet.STEEN[5])
	var n := v.size()
	Vorm.ell(v, 0, 5 + bol, 0, 5.2 + bol, 3.8 + bol, 4.0 + bol, Palet.WITHOUT[0], {"e": 2.2, "ymin": 2})
	Vorm.spikkel(v, n, [Palet.WITHOUT[1]], 0.22, 3)
	var x := 6 + int(bol)
	var y: int = [6, 2, 7, 8, 9][k]
	Vorm.ell(v, x, y, 0, 2.3, 2.5, 2.0, Palet.ROTS[4], {"e": 2.6, "ymin": 0})
	for z in [-3, 2]: Vorm.bx(v, x - 1, y + 1, z, 1, 1, 2, Palet.ROTS[4])
	if k != 1:
		Vorm.bx(v, x - 1, y + 2, -1, 2, 2, 3, Palet.WITHOUT[0])
		for z in [-1, 1]: Vorm.verf(v, x + 1, x + 3, y + 1, y + 1, z, z, Palet.WITHOUT[0])
	return v

# ------------------------------------------------------------------ op het perron

## De hendel van de wissel met een ronde schijf. 0 staat, 1 half om, 2 om (schijf van opzij), 3 achterkant: een gek gezicht, 4 knipoog.
static func wisselstand(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var paal := Art.bak(_wisselvorm(p))
	var schijf: Art.Plaat
	if k in [1, 2]:
		schijf = _plat(7.0, func(z: float, y: float): return null if Vector2(z * (2.0 if k == 1 else 5.0), y).length() > 6.4 else (Palet.ROOD[3] if Vector2(z * (2.0 if k == 1 else 5.0), y).length() > 5.2 else Palet.ROOD[2]))
	else:
		schijf = _plat(7.0, func(z: float, y: float):
			var d := Vector2(z, y).length()
			if d > 6.8: return null
			if d > 6.1: return Palet.ROOD[4] if k == 0 else Palet.GEEL[4]
			if k == 0: return Palet.ROOD[2] if absf(y) > 1.9 else Palet.WITHOUT[0]
			# het gezicht: ogen, mond, tong
			if k == 4 and Vector2(z - 2.2, y - 1.4).length() < 1.6: return Palet.GEEL[4] if absf(y - 1.2) < 0.5 else Palet.GEEL[2]
			for s in [-2.2, 2.2]:
				if Vector2(z - s, y - 1.6).length() < 0.9: return OOG
				if Vector2(z - s, y - 1.6).length() < 1.7: return Palet.WITHOUT[0]
			if absf(z + 0.4) < 1.5 and y < -1.6 and y > -4.6: return Palet.ROZE[2]
			if absf(z) < 3.2 and absf(y + 1.6 - z * z * 0.09) < 0.55: return DONKER
			return Palet.GEEL[2])
	return _samen([[paal, 0, 0], [schijf, 4, -40]])

static func _wisselvorm(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -5, 0, -5, 10, 2, 10, Palet.STEEN[3])
	Vorm.bx(v, -4, 2, -4, 8, 4, 8, Palet.BLAUW[4])
	Vorm.bx(v, -4, 6, -4, 8, 1, 8, Palet.BLAUW[3])
	Vorm.bx(v, 0, 7, 0, 2, 13, 2, Palet.WITHOUT[1])
	var hoek: float = [-6, 0, 6, 6, 6][k]
	Vorm.tak(v, Vector3(3, 6, 1), Vector3(3, 14, 1 - hoek), 0.6, Palet.STEEN[4])
	Vorm.ell(v, 3, 15, 1 - hoek, 1.9, 1.9, 1.9, Palet.ROOD[2])
	return v

## Een berg koffers. 0 dicht, 1 kier met oogjes, 2 verder open, 3 pootjes, 4 en 5 loopt.
static func koffers(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var op := 0
	if k >= 3:
		op = 4
		for q in [[-8, -5, 0], [6, -5, 1], [-8, 4, 1], [6, 4, 0]]:
			var til: int = 1 if (k == 4 and q[2] == 0) or (k == 5 and q[2] == 1) else 0
			Vorm.bx(v, q[0], til, q[1], 2, 4, 2, Palet.HERFST[2])
			Vorm.bx(v, q[0], til, q[1] - 1, 5, 1, 4, Palet.HERFST[2])
	_koffer(v, -12, op, -8, 24, 11, 16, Palet.HOUT, Palet.GEEL)
	_koffer(v, -9, op + 11, -6, 19, 8, 13, Palet.BLAUW, Palet.WITHOUT)
	var kier: int = [0, 2, 5, 0, 0, 0][k]
	if kier > 0:
		# het deksel van de blauwe koffer gaat omhoog: erin is het donker, met oogjes
		for q in v: if q["y"] >= op + 17: q["y"] += kier
		Vorm.bx(v, -8, op + 17, -5, 17, kier, 11, Palet.GROT[5])
		for x in [-3, 2]:
			Vorm.bx(v, x, op + 17 + (1 if k == 2 else 0), 6, 3, mini(3, kier), 1, Palet.WITHOUT[0])
			Vorm.bx(v, x + 1, op + 17 + (1 if k == 2 else 0), 7, 1, mini(2, kier), 1, OOG)
	_koffer(v, -6, op + 19 + kier, -4, 12, 7, 9, Palet.ROZE, Palet.GEEL)
	return v

static func _koffer(v: Array, x: int, y: int, z: int, b: int, h: int, d: int, rij: Array, band: Array) -> void:
	var n := v.size()
	Vorm.bx(v, x, y, z, b, h, d, rij[2])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var a: int = q["x"] - x
		var c: int = q["y"] - y
		var e: int = q["z"] - z
		if c == h * 2 / 3: q["k"] = rij[4]
		if (a in [0, b - 1]) and (e in [0, d - 1]) or (c in [0, h - 1] and (a in [0, b - 1] or e in [0, d - 1])): q["k"] = rij[3]
		if a in [4, b - 5]: q["k"] = band[3]
	for a in [4, b - 5]: Vorm.bx(v, x + a, y + h * 2 / 3 - 1, z + d, 1, 2, 1, Palet.GEEL[1])
	Vorm.bx(v, x + b / 2 - 2, y + h / 2, z + d, 5, 1, 1, rij[4])

## Een lange bak tulpen. 0 staan, 1 en 2 ademen in, 3 niezen: blaadjes eraf, 4 kaal, 5 half terug.
static func tulpenbak(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -16, 0, -5, 32, 7, 10, Palet.WITHOUT[1])
	Vorm.bx(v, -17, 6, -6, 34, 2, 12, Palet.WITHOUT[0])
	Vorm.verf(v, -16, 16, 2, 4, 4, 4, Palet.MINT[2])
	Vorm.verf(v, 15, 15, 2, 4, -5, 4, Palet.MINT[2])
	Vorm.bx(v, -15, 7, -4, 30, 1, 8, Palet.AARDE[3])
	var buig: float = [0.0, -2.0, -4.0, 5.0, 1.0, 0.0][k]
	for i in 6:
		var x := -13 + i * 5
		var z: int = [-2, 2, -1, 2, -2, 1][i]
		if p.has("plant"):                                       # jaargetijden.gd: asters in de herfst, hulst in de winter
			_struikje(v, x + roundi(buig * 0.5), z, p.plant, i, k)
			continue
		var h: int = [11, 7, 12, 8, 13, 8][i]
		var kl: Array = [Palet.ROOD, Palet.GEEL, Palet.ROZE, Palet.LILA, Palet.ROOD, Palet.GEEL][i]
		var top := Vector3(x + buig, 8 + h, z)
		Vorm.tak(v, Vector3(x, 8, z), top, 0.0, Palet.GRAS[4])
		Vorm.tak(v, Vector3(x, 8, z), Vector3(x - 2, 12 + i % 2, z), 0.0, Palet.GRAS[3])
		Vorm.tak(v, Vector3(x, 8, z), Vector3(x + 2, 11 + i % 3, z + 1), 0.0, Palet.GRAS[2])
		if k in [3, 4]: Vorm.bx(v, roundi(top.x), roundi(top.y), roundi(top.z), 1, 1, 1, Palet.GEEL[1])
		else:
			var r := 1.3 if k == 5 else 1.9 + (0.5 if k == 2 else 0.0)
			Vorm.ell(v, top.x, top.y + 1.5, top.z, r, r + 0.8, r, kl[2], {"e": 2.8})
			for q in [[-1, -1], [1, 1], [-1, 1], [1, -1]]: Vorm.bx(v, top.x + q[0], roundi(top.y + 1.5 + r), top.z + q[1], 1, 2, 1, kl[1])
	return v

## Wat er in de bak staat als er geen tulpen zijn: een bolletje asters of hulst. Niest net zo hard (k = 2 en 3).
static func _struikje(v: Array, x: int, z: int, plant: String, i: int, k: int) -> void:
	var r := 3.4 + (0.5 if k == 2 else 0.0) - (0.8 if k in [3, 4] else 0.0)
	var n := v.size()
	Vorm.ell(v, x, 10 + i % 2, z, r, r, r, Color("#5E8F72"), {"e": 2.2, "ymin": 8})
	var kl: Array = [Palet.HERFST[2], Palet.LILA[2], Palet.ROOD[2]]
	for q in v.slice(n):
		var w := Ruis.heel(q["x"] * 3 + q["y"], q["z"] * 5 - q["y"], i)
		if plant == "aster" and w % 5 < 3: q["k"] = kl[i % 3] if w % 5 else Palet.GEEL[1]
		elif plant == "hulst": q["k"] = Palet.ROOD[2] if w % 6 == 0 and not k in [3, 4] else [Color("#4F8068"), Color("#5E9474"), Color("#46735F")][w % 3]

## De wegwijzer naar de kermis: een paal als een zuurstok, met een pijl waar een tent op staat.
static func _bordvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.4, 2, Palet.STEEN[2])
	for y in range(2, 27):
		for x in range(-1, 2):
			for z in range(-1, 2): v.append({"x": x, "y": y, "z": z, "k": Palet.ROOD[2] if posmod(y + x - z, 6) < 3 else Palet.WITHOUT[0]})
	Vorm.ell(v, 0, 27, 0, 2.2, 2.0, 2.2, Palet.GEEL[2])
	for x in range(-10, 15):
		var half := 7 if x < 8 else 14 - x
		for y in range(-half, half + 1): v.append({"x": x, "y": 14 + y, "z": 2, "k": Palet.LICHT if absi(y) == half and posmod(x, 4) == 2 or x == -10 and posmod(y, 4) == 1 else Palet.LILA[3]})      # met lampjes in de rand
	return v

## Het bord met het plaatje erop: een tent en een pijl naar rechts.
static func kermisbord(p := {}) -> Art.Plaat:
	# de voorkant kijkt naar +z; het plaatje staat er op de pixel precies op
	var img := Image.create_empty(56, 64, false, Image.FORMAT_RGBA8)
	for px in 56:
		for py in 64:
			var x := (px - 26) / 2.0
			var y := (x - (py - 32)) / 2.0
			var half := 6.4 if x < 8.0 else 13.8 - x
			if x < -9.6 or absf(y) > half: continue
			var c: Color = Palet.WITHOUT[1]
			var a := x + 2.0
			var dak := (4.6 - y) * 1.35                                   # halve breedte van het tentdak op deze hoogte
			if y > 0.6 and absf(a) < dak and y < 4.6: c = Palet.ROOD[2] if posmod(floori(a / maxf(dak, 0.5) * 2.5 + 0.5), 2) == 0 or y > 3.0 else Palet.ROZE[1]
			elif y > 0.0 and y <= 0.6 and absf(a) < 5.8: c = Palet.GEEL[2]
			elif y <= 0.0 and y > -4.8 and absf(a) < 4.6: c = DONKER if absf(a) < 1.3 - (y + 4.8) * 0.2 else (Palet.ROOD[1] if posmod(floori((a + 20.0) / 1.5), 2) else Palet.WITHOUT[0])
			elif a > -0.3 and a < 2.2 and y >= 4.8 and y < 6.0: c = Palet.GEEL[3]
			elif x > 6.4 and absf(y) < 3.4 and absf(absf(y) - (11.0 - x)) < 0.9: c = Palet.LILA[4]
			img.set_pixel(px, py, c)
	return _samen([[Art.bak(_bordvorm(p)), 0, 0], [Art.Plaat.new(img, -26, -32), -6, 3 - 28]])

## Drie ballonnen aan touwtjes, 4 beeldjes. n: 2 = er is er een weg.
static func ballonnen(p := {}) -> Art.Plaat:
	var t := int(p.get("beeld", 0)) / 4.0 * TAU
	var img := Image.create_empty(64, 60, false, Image.FORMAT_RGBA8)
	var lijst: Array = []
	for i in int(p.get("n", 3)):
		var kl: Array = [Palet.ROZE, Palet.BLAUW, Palet.GEEL][i]
		var m := Vector2([-13, 1, 15][i] + sin(t + i) * 1.5, [-20, -33, -18][i] + cos(t + i * 2) * 1.2).round()
		for j in 40:
			var q := Vector2.ZERO.lerp(m, j / 39.0)
			img.set_pixel(32 + roundi(q.x + sin(j / 39.0 * PI) * [2, -1, -2][i]), 58 + roundi(q.y), Palet.STEEN[4])
		var v: Array = []
		Vorm.ell(v, 0, 5, 0, 3.9, 4.6, 3.9, kl[2], {"e": 2.1})
		Vorm.ell(v, 2, 7, 0, 1.5, 1.5, 1.5, kl[0], {"e": 2.2})
		Vorm.bx(v, 0, 0, 0, 1, 1, 1, kl[3])
		lijst.append([Art.bak(v), int(m.x), int(m.y)])
	if lijst.size() < 3: return _samen([[Art.Plaat.new(img, -32, -58), 0, 0], lijst[0], lijst[1]])
	return _samen([[Art.Plaat.new(img, -32, -58), 0, 0], lijst[0], lijst[2], lijst[1]])
