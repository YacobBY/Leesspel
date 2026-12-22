# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de ruine: de toren waar het draakje woont, de trap naar nergens, de troon met het gezicht,
## en alles wat op een tik wacht. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const STEEN: Array = Palet.STEEN
const HOUT: Array = Palet.HOUT
const VLOER := 31                     ## zo hoog ligt de vloer van het draakje

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["draak", "draak_op", "rook", "vlag", "spin", "web", "kuiken", "kuiken_paraplu", "kauwen", "wolkje"]

static func tabel() -> Dictionary:
	return {"toren": toren, "ringmuur": ringmuur, "trap_nergens": trap_nergens, "podium": podium, "troon": troon, "draak": draak, "draak_op": draak_op,
		"rook": rook, "vlag": vlag, "harnas": harnas, "torendeur": torendeur, "spin": spin, "web": web, "kuiken": kuiken, "kuiken_paraplu": kuiken_paraplu,
		"pijlbord": pijlbord, "zuil_om": zuil_om, "hei": hei, "kauwen": kauwen, "wolkje": wolkje, "torenlamp": torenlamp}

# ------------------------------------------------------------------ steen en klimop

static func _muur(a: int, y: int, zaad := 1) -> Color:
	var rij := floori(y / 5.0)
	var x := a + (rij & 1) * 5 + 90
	var blok := floori(x / 10.0)
	if posmod(y, 5) == 0 or posmod(x, 10) == 0: return Palet.ROTS[2].lerp(STEEN[3], 0.5)
	var t := Ruis.punt(blok, rij, zaad)
	var c: Color = Palet.ROTS[0] if t < 0.30 else (Palet.ROTS[0].lerp(STEEN[1], 0.6) if t < 0.62 else (Palet.ROTS[1] if t < 0.84 else STEEN[2].lerp(Palet.ROTS[1], 0.4)))
	if posmod(y, 5) == 4 and t < 0.84: return c.lerp(Color.WHITE, 0.25)
	return c

## Klimop op een vlak. `stam` = lijnen [[a, y, breed], ...] van onder naar boven; `op` maakt van (a, y, laag) een voxelplek.
static func _klimop(v: Array, stammen: Array, op: Callable, zaad := 1, magier := Callable()) -> void:
	var gehad := {}
	for lijn: Array in stammen:
		for i in lijn.size() - 1:
			var p := Vector2(lijn[i][0], lijn[i][1])
			var q := Vector2(lijn[i + 1][0], lijn[i + 1][1])
			var rb := maxf(lijn[i][2], lijn[i + 1][2]) * 1.5 + 1.0
			for a in range(floori(minf(p.x, q.x) - rb), ceili(maxf(p.x, q.x) + rb) + 1):
				for y in range(maxi(0, floori(minf(p.y, q.y) - rb)), ceili(maxf(p.y, q.y) + rb) + 1):
					if gehad.has(Vector2i(a, y)): continue
					var punt := Vector2(a, y)
					var t := clampf((punt - p).dot(q - p) / maxf(0.1, (q - p).length_squared()), 0.0, 1.0)
					var d := punt.distance_to(p.lerp(q, t))
					var r: float = lerpf(lijn[i][2], lijn[i + 1][2], t) * (0.45 + 1.0 * Ruis.vlek(a, y, 4.0, zaad))
					if d > r: continue
					if magier.is_valid() and not magier.call(a, y): continue
					gehad[Vector2i(a, y)] = true
					# blaadjes van 2 breed en 3 hoog, die om en om verspringen; het onderste puntje van elk blad is donker
					var kol := floori(a / 2.0)
					var hoogte := y + (kol & 1) * 2 + Ruis.heel(kol, 3, zaad) % 2
					var blad := floori(hoogte / 3.0)
					var n := Ruis.punt(kol, blad, zaad + 3)
					var bol := Ruis.vlek(a, y, 7.0, zaad + 9)
					var k := 2 + int((1.0 - bol) * 2.6) + (1 if posmod(hoogte, 3) == 0 else 0) + (-1 if n < 0.28 else 0)
					var c: Color = Palet.LOOF[clampi(k, 1, 5)]
					var laag := 1 if d < r * 0.6 and n < 0.7 else 0
					for l in laag + 1:
						var w: Vector3i = op.call(a, y, l)
						v.append({"x": w.x, "y": w.y, "z": w.z, "k": c})

# ------------------------------------------------------------------ de toren

const HALF := 12
## Hoogte van de muur rondom, per vijf voxels: van de voorste hoek langs de linker kant (0 .. 24), achter langs, en rechts terug.
const TOP := [35, 30, 35, 40, 45, 50, 60, 70, 65, 70, 65, 60, 60, 50, 50, 40, 45, 35, 35, 30]

static func _top(u: float) -> int:
	return TOP[clampi(floori(u / 5.0), 0, TOP.size() - 1)]

static func toren(_p := {}) -> Array:
	var v: Array = []
	for x in range(-HALF, HALF + 1):
		for z in range(-HALF, HALF + 1):
			var rand := [HALF - z, x + HALF, z + HALF, HALF - x]
			var d: int = rand.min()
			if d > 2: continue
			var kant := rand.find(d)
			var u: float = [HALF - x, 24 + HALF - z, 48 + x + HALF, 72 + z + HALF][kant]
			var a := x if kant in [0, 2] else z
			var top := _top(u)
			for y in top:
				if y == top - 1 and Ruis.punt(x, z, 8) < 0.22: continue
				# van binnen zie je alleen wat boven de vloer uitkomt
				if d == 2 and y < VLOER: continue
				# het raam in de linker binnenmuur: daar kijk je door naar de lucht
				if kant == 1 and y >= 44 and y < 59:
					var q := Vector2(z + 2.0, maxf(0.0, y - 54.0))
					if absf(q.x) < 4.5 and q.length() < 4.9: continue
				var k := _muur(a, y, 2 + kant)
				if d == 0:
					# hoekstenen: groter en lichter
					var rij := floori(y / 5.0)
					var hoek := HALF - absi(a)
					if hoek < (8 if rij & 1 else 5) and posmod(y, 5) != 0:
						k = Palet.ROTS[0].lerp(STEEN[0], 0.55)
						if hoek == (7 if rij & 1 else 4): k = Palet.ROTS[2].lerp(STEEN[3], 0.5)
				v.append({"x": x, "y": y, "z": z, "k": k})
	# een paar stenen steken uit
	for q in [[-6, 26, 4], [5, 26, 4], [-10, 11, 3]]: _uit(v, true, q[0], q[1], q[2])
	for q in [[4, 9, 5], [-9, 31, 4], [5, 26, 4]]: _uit(v, false, q[0], q[1], q[2])
	# een voet van grote stenen
	for i in range(-HALF - 1, HALF + 2):
		for y in 4:
			var k: Color = STEEN[2].lerp(Palet.ROTS[1], 0.4) if posmod(i, 9) else Palet.ROTS[2]
			if y == 3: k = Palet.ROTS[0].lerp(STEEN[1], 0.5)
			v.append({"x": i, "y": y, "z": HALF + 1, "k": k})
			v.append({"x": HALF + 1, "y": y, "z": i, "k": k})
	# de vloer boven, met balken die er afgebroken uitsteken
	for x in range(-HALF + 3, HALF - 2):
		for z in range(-HALF + 3, HALF - 2):
			var k: Color = HOUT[4] if posmod(z, 4) == 0 else HOUT[2 if Ruis.punt(x >> 2, floori(z / 4.0), 3) < 0.6 else 1]
			v.append({"x": x, "y": VLOER, "z": z, "k": k})
	for q in [[-8, 4], [8, 5]]:
		Vorm.bx(v, HALF + 1, 28, q[0], q[1], 2, 2, HOUT[3])
		Vorm.verf(v, HALF + q[1], HALF + q[1], 28, 29, q[0], q[0] + 1, HOUT[1])
	# de deur links: rond van boven, met een klein raampje
	_deur(v)
	# het raam rechts, met licht erachter
	for y in range(9, 24):
		for z in range(-4, 5):
			var r := Vector2(z, maxf(0.0, y - 18.0)).length()
			if r > 4.6 or y < 9: continue
			var rand2 := r > 3.4 or y < 11
			v.append({"x": HALF + 1, "y": y, "z": z, "k": STEEN[0] if rand2 else (STEEN[3] if z == 0 or y == 17 else Palet.LICHT)})
	Vorm.bx(v, HALF + 1, 8, -5, 2, 1, 11, STEEN[1])
	# klimop: links om de hoek omhoog, rechts een lange sliert naar beneden
	var links := func(a: int, y: int, l: int) -> Vector3i: return Vector3i(a, y, HALF + 1 + l)
	var rechts := func(a: int, y: int, l: int) -> Vector3i: return Vector3i(HALF + 1 + l, y, a)
	var op_links := func(a: int, y: int) -> bool: return a >= -HALF - 1 and a <= HALF and y < _top(HALF - a) + 1
	var op_rechts := func(a: int, y: int) -> bool: return a >= -HALF and a <= HALF + 1 and y < _top(84.0 + a) + 1
	_klimop(v, [[[-12, 0, 4.0], [-12, 12, 2.6], [-10, 24, 3.2], [-10, 36, 4.2], [-7, 42, 4.0]], [[-10, 26, 2.4], [-3, 30, 2.0]]], links, 3, op_links)
	_klimop(v, [[[-12, 46, 4.8], [-10, 36, 3.6], [-9, 27, 2.6], [-10, 18, 1.8], [-9, 11, 1.0]], [[-10, 36, 3.0], [-3, 31, 2.4], [1, 28, 1.4]], [[12, 0, 3.6], [5, 0, 3.0], [-1, 0, 1.6]], [[11, 2, 3.0], [11, 8, 1.4]]], rechts, 7, op_rechts)
	# zijn eigen tekening aan de muur: een zon en een berg
	Vorm.bx(v, -5, 47, -9, 9, 8, 1, Palet.WITHOUT[0])
	Vorm.bx(v, 1, 51, -8, 2, 2, 1, Palet.GEEL[3])
	for i in 5: Vorm.bx(v, -4 + i, 48, -8, 1, [1, 2, 3, 2, 1][i], 1, HUID[2])
	# een nachtlampje in het raam: daar slaapt het draakje beter bij
	Vorm.bx(v, -11, 44, -3, 2, 1, 3, HOUT[4])
	Vorm.bx(v, -11, 45, -2, 1, 4, 1, Palet.WITHOUT[0])
	Vorm.bx(v, -11, 49, -2, 1, 2, 1, Palet.LICHT)
	return v

## Een steen van 9 breed die een voxel uitsteekt.
static func _uit(v: Array, links: bool, a: int, y: int, b: int) -> void:
	var k: Color = Palet.ROTS[0].lerp(STEEN[0], 0.4)
	if links: Vorm.bx(v, a, y, HALF + 1, b + 2, 4, 1, k)
	else: Vorm.bx(v, HALF + 1, y, a, 1, 4, b + 2, k)

static func _deur(v: Array) -> void:
	for y in 24:
		for x in range(-8, 9):
			var r := Vector2(x, maxf(0.0, y - 14.0)).length()
			if r > 8.6 or r <= 6.2: continue
			# een boog van losse stenen
			var hoek := y if y < 14 else 14 + int(rad_to_deg(atan2(y - 14.0, absf(x))) / 6.0)
			for z in 2: v.append({"x": x, "y": y, "z": HALF + 1 + z, "k": STEEN[0] if hoek % 5 else Palet.ROTS[2]})
	Vorm.bx(v, -8, 0, HALF + 1, 17, 1, 4, STEEN[1])

const DEUREN := [[6.2, 14], [4.4, 8], [2.8, 5]]        ## halve breedte, hoogte van het rechte stuk

static func _in_deur(x: float, y: float, d: Array) -> bool:
	return y >= 0.0 and Vector2(x, maxf(0.0, y - d[1])).length() <= d[0]

## De torendeur, vlak z = 0. 0 dicht; 1 open: er zit een rode deur achter; 2 die open: een gele; 3 ook die open: een muizengaatje met licht.
static func torendeur(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var kleuren := [[Palet.BLAUW[2], Palet.BLAUW[4]], [Palet.ROOD[1], Palet.ROOD[3]], [Palet.GEEL[1], Palet.GEEL[3]]]
	for y in 21:
		for x in range(-6, 7):
			if not _in_deur(x, y, DEUREN[0]): continue
			var c: Color = Palet.BLAUW[0]
			for i in 3:
				if not _in_deur(x, y, DEUREN[i]): continue
				if i < k:                                    # deze deur is open: je ziet een lijst en wat erachter zit
					c = [HOUT[4], HOUT[5], Palet.LICHT][i]
				else:
					c = kleuren[i][1 if posmod(x + 1, 4) == 0 or y == 0 else 0]
					if y == [4, 3, 2][i] or y == [15, 9, 5][i]: c = Palet.GEEL[4] if i != 2 else Palet.HOUT[3]
					break
			v.append({"x": x, "y": y, "z": 0, "k": c})
	# het kijkluikje en de knop van de voorste dichte deur
	if k == 0:
		Vorm.bx(v, -2, 8, 1, 5, 4, 1, Palet.BLAUW[5])
		Vorm.verf(v, -1, 1, 9, 10, 1, 1, Palet.LICHT)
	if k == 3:
		# helemaal achterin: een muisje dat zwaait
		Vorm.bx(v, 0, 0, 1, 3, 4, 1, Palet.WITHOUT[0])
		for x in [0, 2]:
			Vorm.bx(v, x, 4, 1, 1, 1, 1, Palet.ROZE[2])
			Vorm.verf(v, x, x, 2, 2, 1, 1, OOG)
		Vorm.verf(v, 1, 1, 1, 1, 1, 1, Palet.ROZE[3])
	if k < 3: Vorm.bx(v, [4, 2, 1][k], [6, 5, 3][k], 1, 1, 2, 1, Palet.GEEL[2] if k < 2 else HOUT[5])
	# de open deuren steken naar voren, scharnieren links
	for i in k:
		var b: int = [11, 6, 2][i]
		for y in range(0, 21):
			for d in b:
				if not _in_deur((d + 0.5) / b * DEUREN[i][0] * 2.0 - DEUREN[i][0], y, DEUREN[i]): continue
				var c: Color = kleuren[i][1 if posmod(d, 4) == 0 or y == 0 else 0]
				if y == [4, 3, 2][i] or y == [15, 9, 5][i]: c = Palet.GEEL[4] if i != 2 else Palet.HOUT[3]
				v.append({"x": -roundi(DEUREN[i][0]) + (1 if i > 0 else 0), "y": y, "z": 1 + d, "k": c})
	return v

## Een lantaarntje aan de muur naast de deur.
static func torenlamp(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 9, -3, 1, 1, 5, HOUT[5])
	Vorm.bx(v, -1, 6, 0, 3, 1, 3, HOUT[5])
	Vorm.bx(v, -1, 2, 0, 3, 4, 3, Palet.LICHT)
	Vorm.bx(v, -1, 1, 0, 3, 1, 3, HOUT[5])
	return v

# ------------------------------------------------------------------ het draakje (kijkt naar +x)

const HUID := [Color("#B9E6CF"), Color("#93D2B8"), Color("#72B9A0"), Color("#55978A")]
const BUIK := Color("#FFF1CC")

## Een lappendeken; `hoog` = zo bol ligt hij, en een wit kussen aan de voorkant.
static func _bed(v: Array, hoog: float) -> void:
	Vorm.ell(v, 6.5, 1.6, 0, 4.6, 2.6, 7.6, Palet.WITHOUT[0], {"e": 2.8, "ymin": 0})
	Vorm.verf(v, 2, 12, 0, 0, -8, 8, Palet.WITHOUT[2])
	var n := v.size()
	Vorm.ell(v, -2.5, 1, 0, 7.4, hoog, 8.4, Palet.LILA[2], {"e": 2.6, "ymin": 0})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var t := posmod(floori((q["x"] + 1) / 4.0) + floori((q["z"] + 2) / 4.0) * 2, 5)
		q["k"] = [Palet.LILA[1], Palet.ROZE[2], Palet.GEEL[1], Palet.BLAUW[1], Palet.LILA[2]][t]
		if q["y"] <= 1: q["k"] = Palet.LILA[3]

## De staart hangt over de rand naar buiten. `k` 0 .. 3: hij zwaait.
static func _staart(v: Array, k: int) -> void:
	var s: float = [0.0, 1.6, 2.6, 1.6][k % 4]
	var lijn := [Vector3(-3, 3, 7), Vector3(-3, 6, 11), Vector3(-2, 7, 14), Vector3(-1, 4, 16.4), Vector3(-1 + s * 0.2, 0, 17), Vector3(-1 + s * 0.8, -4, 17), Vector3(0 + s * 1.7, -7, 17)]
	var dik := [2.6, 2.3, 2.1, 1.9, 1.6, 1.2, 0.9]
	for i in lijn.size() - 1:
		for j in 6:
			var p: Vector3 = lijn[i].lerp(lijn[i + 1], j / 6.0)
			var r := lerpf(dik[i], dik[i + 1], j / 6.0)
			Vorm.ell(v, p.x, p.y, p.z, r, r, minf(1.7, r) if i > 2 else r, HUID[1 if (i * 6 + j) % 5 < 3 else 2], {"e": 2.2})
	# het puntje is een hartje
	var e: Vector3 = lijn[-1]
	for q in [[0, 3, -1], [1, 5, -2], [2, 5, -2], [3, 3, -1], [4, 1, 0]]: Vorm.bx(v, roundi(e.x) + q[2], e.y - q[0], e.z, q[1], 1, 1, Palet.GEEL[2] if q[0] < 3 else Palet.GEEL[3])

static func _vleugel(v: Array, x: float, y: float, z: int, uit: float) -> void:
	for i in 10:
		var lang := [2, 4, 5, 6, 7, 6, 6, 4, 3, 1][i] as int
		for j in lang:
			Vorm.bx(v, x - i * 0.8, y + i * 0.9 * uit - j, z + signi(z) * roundi(i * 0.4), 1, 1, 1, HUID[3] if j == 0 else (Palet.ROZE[1] if i % 3 else Palet.ROZE[2]))

static func _drakenkop(v: Array, x: float, y: float, ogen: String, wang := 0.0) -> void:
	var n := v.size()
	Vorm.ell(v, x, y, 0, 5.4, 5.2, 5.6 + wang * 0.4, HUID[1], {"e": 3.6})
	Vorm.ell(v, x + 4.4, y - 2.8, 0, 3.6, 2.4 + wang * 0.4, 4.4 + wang, HUID[0], {"e": 3.2})
	for z in [-2, 2]: Vorm.verf(v, x + 5, x + 9, roundi(y) - 1, roundi(y) - 1, z, z, HUID[2])
	# hoorntjes, oren en een kuif van stekels
	for z in [-4, 3]:
		Vorm.bx(v, x - 4, y + 5, z, 2, 2, 2, Palet.GEEL[0])
		Vorm.bx(v, x - 5, y + 7, z, 1, 2, 2, Palet.GEEL[1])
	for s in [-1, 1]:
		for i in 4: Vorm.bx(v, x - 2 - i, y + i * 0.8, s * (6 + i * 0.7), 2, 4 - i, 1, HUID[2] if i else HUID[1])
	for q in [[2, 5, 1], [-1, 5, 2]]: Vorm.bx(v, x + q[0], y + q[1], 0, 2, q[2], 1, Palet.ROOD[1])
	var kop: Array = v.slice(n)
	var voor := func(yy: int, zz: int) -> int:
		var m := -99
		for q in kop: if q["y"] == yy and q["z"] == zz: m = maxi(m, q["x"])
		return m
	var yy := roundi(y)
	for s in [-1, 1]:
		var z: int = 2 if s > 0 else -3            # het oog is 2 breed: z en z + 1
		var px: int = maxi(voor.call(yy + 1, z), voor.call(yy + 1, z + 1))
		match ogen:
			"dicht":
				Vorm.bx(v, px, yy, z if s > 0 else z - 1, 1, 1, 3, OOG)
			"blij":
				Vorm.bx(v, px, yy + 2, z, 1, 1, 2, OOG)
				Vorm.bx(v, px, yy + 1, z - 1, 1, 1, 1, OOG)
				Vorm.bx(v, px, yy + 1, z + 2, 1, 1, 1, OOG)
			"knijp":
				Vorm.bx(v, px, yy + 1, z if s > 0 else z - 1, 1, 1, 3, OOG)
			_:
				Vorm.bx(v, px, yy, z - 1, 1, 4, 4, Color("#FFFDF6"))
				Vorm.bx(v, px + 1, yy, z, 1, 3, 2, OOG)
				Vorm.bx(v, px + 1, yy + 2, z, 1, 1, 1, Color("#FFFDF6"))
		Vorm.bx(v, voor.call(yy - 1, s * 4), yy - 1, 3 if s > 0 else -4, 1, 1, 2, Palet.ROZE[2])

## Slapend onder zijn lappendeken, de staart hangt eruit. 4 beeldjes: hij ademt en zijn staart zwaait.
static func draak(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_bed(v, 7.6 if k < 2 else 8.4)
	_staart(v, k)
	_drakenkop(v, 5.0, 7.0, "dicht")
	return v

## Wakker: 0 gaapt, 1 kijkt, 2 bolle wangen, 3 er komt een bloem uit, 4 een echt vlammetje met een boterham ervoor, 5 trots met toast.
static func draak_op(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_bed(v, 4.4)
	_staart(v, [0, 1, 2, 3, 1, 0][k])
	var n := v.size()
	Vorm.ell(v, -0.5, 7.0, 0, 5.4, 7.4, 5.8, HUID[1], {"e": 2.6, "ymin": 1})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if q["x"] >= 2 and absi(q["z"]) <= 3: q["k"] = BUIK if posmod(q["y"], 3) else BUIK.lerp(Palet.GEEL[2], 0.5)
	for q in [[-7, 6], [-7, 9], [-6, 12]]: Vorm.bx(v, q[0], q[1], 0, 2, 2, 1, Palet.ROOD[1])
	var uit: float = [0.2, 0.5, 0.8, 1.1, 1.1, 0.6][k]
	_vleugel(v, -2, 12, 6, uit)
	_vleugel(v, -2, 12, -6, uit)
	if k < 4: for z in [-6, 4]: Vorm.bx(v, 3, 6, z, 4, 2, 3, HUID[0])
	var y := [17.0, 18.0, 19.0, 18.0, 18.0, 18.0][k] as float
	_drakenkop(v, 1.5, y, ["dicht", "open", "knijp", "open", "knijp", "blij"][k], [0.0, 0.0, 1.8, 0.0, 0.8, 0.0][k])
	var yy := roundi(y)
	if k == 0:
		Vorm.bx(v, 9, yy - 5, -2, 1, 3, 5, Palet.ROOD[4])
		Vorm.bx(v, 9, yy - 5, -1, 1, 1, 3, Palet.ROZE[2])
	if k == 5: Vorm.bx(v, 9, yy - 4, -2, 1, 1, 5, Palet.ROOD[4])
	if k == 3:
		Vorm.bx(v, 9, yy - 4, -1, 1, 2, 3, Palet.ROOD[4])
		Vorm.bx(v, 9, yy - 4, 0, 6, 1, 1, Palet.GRAS[4])
		for q in [[0, 3], [3, 0], [-3, 0], [0, -3]]: Vorm.bx(v, 15, yy - 5 + q[0], -1 + q[1], 1, 3, 3, Palet.ROOD[1])
		Vorm.bx(v, 16, yy - 5, -1, 1, 3, 3, Palet.GEEL[1])
		Vorm.bx(v, 11, yy - 5, 1, 3, 1, 2, Palet.GRAS[3])
	if k == 4:
		Vorm.bx(v, 9, yy - 4, -1, 1, 2, 3, Palet.ROOD[4])
		for i in 8:
			var r: float = [1.0, 1.5, 2.1, 2.6, 2.9, 2.6, 1.8, 1.0][i]
			Vorm.ell(v, 10 + i, yy - 3 + i * 0.15, 0, 0.9, r, r, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D, Palet.LICHT_D, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.ROOD[1]][i], {"e": 2.0})
	if k >= 4:
		# de boterham aan een lange vork
		var b := Vector3i(20, yy - 6, 0) if k == 4 else Vector3i(12, 5, 1)
		Vorm.tak(v, Vector3(4, 7, 6), Vector3(b.x, b.y, 5), 0.0, STEEN[4])
		for z in [-6, 4]: Vorm.bx(v, 3, 6, z, 4, 2, 3, HUID[0])
		var brood: Color = Palet.ZAND[0] if k == 4 else Palet.ZAND[3]
		Vorm.bx(v, b.x, b.y, b.z - 3, 1, 7, 7, brood)
		for z in [b.z - 4, b.z + 4]: Vorm.bx(v, b.x, b.y + 3, z, 1, 4, 1, Palet.HOUT[4])
		for z in [b.z - 3, b.z + 3]: Vorm.bx(v, b.x, b.y, z, 1, 3, 1, Palet.HOUT[4])
		Vorm.bx(v, b.x, b.y + 7, b.z - 3, 1, 1, 7, Palet.HOUT[4])
		Vorm.bx(v, b.x, b.y - 1, b.z - 3, 1, 1, 7, Palet.HOUT[4])
		if k == 5: for q in [[2, -1], [4, 1], [3, 2]]: Vorm.bx(v, b.x + 1, b.y + q[0], b.z + q[1], 1, 1, 1, Palet.HOUT[3])
	return v

## Rookwolkjes boven de toren, 8 beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(34, 56, false, Image.FORMAT_RGBA8)
	for i in 3:
		var t := fposmod(k / 8.0 + i / 3.0, 1.0)
		var m := Vector2(9.0 + sin(t * 5.0 + 0.6) * 3.0 + t * 12.0, 53.0 - t * 45.0)
		var r := 1.7 + t * 4.2
		for y in 56:
			for x in 34:
				var w := Vector2(x - m.x, y - m.y)
				var d := w.length()
				if d > r: continue
				if t > 0.72 and (x + y) % 2 == 0: continue
				if t > 0.88 and y % 2 == 0: continue
				img.set_pixel(x, y, Palet.LILA[2] if d > r - 1.0 else (Color("#FFFDF8") if w.x - w.y > -r * 0.5 else Color("#ECE2F2")))
	return Art.Plaat.new(img, -9, -53)

# ------------------------------------------------------------------ de vlag

## 0 .. 5 wappert (lus), 6 om de mast gerold, 7 .. 9 een onderbroek met stippen.
static func vlag(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, 0, -3, 0, 1, 20, 1, HOUT[4])
	Vorm.verf(v, 0, 0, 6, 17, 0, 0, HOUT[2])
	Vorm.bx(v, -1, 16, -1, 3, 2, 3, Palet.GEEL[2])
	if k == 6:
		for y in 13: Vorm.bx(v, -1 + (y / 2) % 2, 3 + y, 0, 2, 1, 3, Palet.ROOD[2] if y % 4 < 2 else Palet.WITHOUT[0])
		return v
	var fase := (k if k < 6 else (k - 7) * 2) * TAU / 6.0
	if k < 6:
		for a in 19:
			var golf := sin(a * 0.42 - fase) * minf(1.0, a / 5.0)
			var dy := roundi(golf * 1.3 - a * 0.10)
			var dx := roundi(cos(a * 0.42 - fase) * minf(1.0, a / 5.0) * 1.4)
			for y in 13:
				if a > 14 and absi(y - 6) < a - 14: continue
				var c: Color = Palet.ROOD[1] if golf > 0.35 else (Palet.ROOD[2] if golf > -0.5 else Palet.ROOD[3])
				if y in [0, 12]: c = Palet.GEEL[2] if golf > -0.5 else Palet.GEEL[3]
				var vlam := _vlam(a - 7, y - 6)
				if vlam > 0: c = [Palet.GEEL[2], Palet.GEEL[0]][vlam - 1]
				v.append({"x": dx, "y": 3 + y + dy, "z": 1 + a, "k": c})
		return v
	for a in 18:
		var golf := sin(a * 0.45 - fase) * minf(1.0, a / 4.0)
		var dy := roundi(golf * 1.4)
		var dx := roundi(cos(a * 0.45 - fase) * minf(1.0, a / 4.0) * 1.3)
		for y in 14:
			# de pijpen wijzen naar beneden, het elastiek zit boven
			if y < 6 and absi(a - 8) < 2 + (6 - y) / 3: continue
			var c: Color = Palet.WITHOUT[0] if golf > -0.4 else Palet.WITHOUT[2]
			if y >= 12: c = Palet.BLAUW[2]
			elif posmod(a + (y / 4) * 3, 6) < 2 and posmod(y, 4) < 2: c = Palet.ROOD[1]
			if y == 0: c = Palet.BLAUW[2]
			v.append({"x": dx, "y": 3 + y + dy, "z": 1 + a, "k": c})
	return v

static func _vlam(a: int, y: int) -> int:
	const T := ["...o...", "...oo..", "..oo...", ".ooooo.", ".oolooo", "oollloo", "oollloo", ".ollloo", "..ooo.."]
	var r := 4 - y
	if r < 0 or r >= T.size() or a < -3 or a > 3: return 0
	return {".": 0, "o": 1, "l": 2}[T[r][a + 3]]

# ------------------------------------------------------------------ de troon met het gezicht (kijkt naar +x)

const TROON := [Color("#F7F3EE"), Color("#E6E0E2"), Color("#CFC8D2"), Color("#B3ABBC"), Color("#8E869C")]

## 0 slaapt, 1 kijkt, 2 naar links, 3 naar rechts, 4 lacht, 5 steekt zijn tong uit.
static func troon(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	# zitting en voet
	Vorm.bx(v, -6, 0, -8, 12, 2, 17, TROON[2])
	Vorm.bx(v, -5, 2, -7, 10, 6, 15, TROON[1])
	for z in [-3, 3]: Vorm.verf(v, 4, 4, 2, 6, z, z, TROON[3])
	# leuningen met een krul
	for z in [-8, 6]:
		Vorm.bx(v, -5, 2, z, 10, 9, 3, TROON[1])
		Vorm.bx(v, -5, 11, z, 12, 2, 3, TROON[0])
		Vorm.bx(v, 5, 8, z, 2, 3, 3, TROON[0])
		Vorm.verf(v, 6, 6, 9, 9, z + 1, z + 1, TROON[4])
	# de rug: rond van boven, met een lijst
	for z in range(-8, 9):
		var af := absi(z)
		var top := 26 + [2, 2, 2, 2, 2, 1, 1, 0, -2][af] as int
		for y in range(2, top):
			for x in range(-9, -4):
				if x > -9 and x < -5 and y < top - 1 and af < 8: continue
				v.append({"x": x, "y": y, "z": z, "k": TROON[2] if af == 8 or y == top - 1 else TROON[1]})
	# de kroon staat er los bovenop: een band met stenen en drie punten
	for z in range(-8, 9):
		var bij := absi(posmod(z + 4, 8) - 4)
		for y in range(26, 27 + [9, 7, 5, 4, 3][bij]):
			for x in range(-7, -4 if y < 29 else -5):
				v.append({"x": x, "y": y, "z": z, "k": Palet.GEEL[3] if y == 26 else (Palet.GEEL[1] if y == 28 else Palet.GEEL[2])})
	for z in [-8, 0, 8]: Vorm.bx(v, -7, 35, z - (1 if z > 0 else 0), 2, 2, 2, Palet.ROOD[1])
	for q in [[-6, 1], [-1, 2], [4, 1]]: Vorm.bx(v, -4, 27, q[0], 1, 1, 2, Palet.BLAUW[3] if q[1] == 1 else Palet.ROOD[2])
	# het gezicht: wenkbrauwen, neus en snor zijn altijd te zien; dan lijkt het gewoon beeldhouwwerk
	var hoger := 1 if k in [1, 2, 3, 5] else 0
	for z in [-6, 2]:
		Vorm.bx(v, -4, 22 + hoger, z, 1, 2, 5, TROON[0])
		Vorm.bx(v, -4, 21 + hoger, z, 1, 1, 5, TROON[3])
	Vorm.bx(v, -4, 15, -1, 2, 7, 3, TROON[0])
	Vorm.bx(v, -2, 15, -1, 1, 3, 3, TROON[0])
	for s in [-1, 1]:
		for i in 6: Vorm.bx(v, -4, [13, 13, 12, 12, 13, 14][i], s * (1 + i), 2 if i < 4 else 1, 2, 1, TROON[2] if i % 2 else TROON[0])
	Vorm.verf(v, -4, -4, 12, 12, -6, 6, TROON[3])
	for z in [-4, 4]:
		if k == 0:
			Vorm.bx(v, -4, 18, z - 1, 1, 1, 3, TROON[4])
			for s in [-2, 2]: Vorm.bx(v, -4, 19, z + s, 1, 1, 1, TROON[4])
		elif k == 4:
			Vorm.bx(v, -4, 20, z - 1, 1, 1, 3, OOG)
			for s in [-2, 2]: Vorm.bx(v, -4, 19, z + s, 1, 1, 1, OOG)
		else:
			Vorm.bx(v, -4, 17, z - 2, 1, 5, 5, TROON[4])
			Vorm.bx(v, -4, 18, z - 1, 2, 3, 3, Color("#FFFDF6"))
			var dz: int = {1: 0, 2: 1, 3: -1, 5: -signi(z)}[k]
			Vorm.bx(v, -2, 18, z + mini(dz, 0), 1, 3, 2 if dz else 1, OOG)
	# de mond gaat open; het kussen is dan ineens een tong
	if k >= 4: Vorm.bx(v, -4, 9, -5, 1, 4, 11, Palet.ROOD[4])
	var lang := 0 if k < 5 else 7
	var rood := Palet.ROOD[1] if k < 4 else Palet.ROZE[2]
	Vorm.bx(v, -4, 8, -4, 10 + lang / 3, 2, 9, rood)
	Vorm.bx(v, 6 + lang / 3, 7 - lang, -3 if lang else -4, 1, 2 + lang, 7 if lang else 9, rood)
	Vorm.verf(v, -4, 8, 9, 9, 0, 0, Palet.ROOD[2] if k < 4 else Palet.ROZE[3])
	if lang: Vorm.verf(v, 6 + lang / 3, 6 + lang / 3, 2, 8, 0, 0, Palet.ROZE[3])
	if k < 4:
		for z in [-4, 4]: Vorm.verf(v, -4, 5, 8, 8, z, z, Palet.GEEL[3])
		for z in [-4, -2, 0, 2, 4]: Vorm.verf(v, 6, 6, 7, 7, z, z, Palet.GEEL[2])
	# mos in de hoeken
	for q in [[-5, 13, 7], [-9, 20, 8], [-6, 2, 8]]: Vorm.bx(v, q[0], q[1], q[2], 3, 1, 1, Palet.MOS[2])
	return v

## Twee treden van steen, met de rode loper eroverheen.
static func podium(_p := {}) -> Array:
	var v: Array = []
	for q in [[-10, 12, -13, 12, 0], [-9, 8, -10, 10, 3]]:
		for x in range(q[0], q[1] + 1):
			for z in range(q[2], q[3] + 1):
				var rand: bool = x == q[1] or z == q[3]
				if (x == q[1]) and absi(z) == q[3] and Ruis.punt(x, z, 2) < 0.9: continue
				for y in range(0 if rand else 2, 3):
					var a := z if x == q[1] else x
					var k := _muur(a, y + 1 + q[4], 5) if y < 2 else (Palet.ROTS[0].lerp(STEEN[0], 0.5) if posmod(x, 8) and posmod(z, 9) else Palet.ROTS[1])
					if absi(z) <= 5 and x > 3:
						k = Palet.ROOD[2].lerp(Palet.ROOD[1], 0.35)
						if absi(z) == 5: k = Palet.GEEL[3]
					v.append({"x": x, "y": y + q[4], "z": z, "k": k})
	for q in [[12, 3, -11], [8, 6, 9], [11, 3, 11]]: Vorm.bx(v, q[0] - 1, q[1], q[2], 2, 1, 2, Palet.MOS[2])
	return v

# ------------------------------------------------------------------ muren en trap

## De lage muur om de binnenplaats, langs z (of met draai langs x), met kantelen en gaten. `p`: lang, zaad, hoog, kant (1 = langs x).
static func ringmuur(p := {}) -> Array:
	var v: Array = []
	var lang := int(p.get("lang", 40))
	var zaad := int(p.get("zaad", 1))
	var hoog := int(p.get("hoog", 9))
	var langs_x := int(p.get("kant", 0)) == 1
	for a in lang:
		var stuk := floori(a / 5.0)
		var top := hoog - roundi(2.4 * Ruis.punt(stuk, 1, zaad)) * 2
		if posmod(stuk, 3) != 2 and Ruis.punt(stuk, 2, zaad) < 0.72: top += 5
		if Ruis.punt(floori(a / 10.0), 3, zaad) < float(p.get("gat", 0.0)): top = 2 + Ruis.heel(a, 1, zaad) % 2
		for d in 4:
			for y in top:
				if y == top - 1 and Ruis.punt(a, d, zaad) < 0.2: continue
				if d < 3 and y < top - 2 and a > 0 and a < lang - 1 and posmod(a, 5) in [1, 2, 3]: continue
				var k := _muur(a, y, zaad) if y < top - 1 else Palet.ROTS[0].lerp(STEEN[0], 0.4)
				if y >= top - 1 and Ruis.vlek(a, d, 5.0, zaad) > 0.62: k = Palet.MOS[2]
				v.append({"x": a, "y": y, "z": d, "k": k} if langs_x else {"x": d, "y": y, "z": a, "k": k})
	for s: Array in p.get("klimop", []):
		_klimop(v, [s], (func(a: int, y: int, l: int) -> Vector3i: return Vector3i(a, y, 4 + l)) if langs_x else (func(a: int, y: int, l: int) -> Vector3i: return Vector3i(4 + l, y, a)), zaad + 3)
	return v

const TREDE := Vector2i(4, 6)          ## diep en hoog
const TREDEN := 7
const BOOG := Vector2(-21, 15)         ## midden van de boog onder de trap (z, y)

static func _in_boog(z: float, y: float, r: float) -> bool:
	return absf(z - BOOG.x) < r and Vector2(z - BOOG.x, maxf(0.0, y - BOOG.y)).length() < r + 0.2

## De trap naar nergens. Hij klimt naar -z; het voetpunt is het midden van de onderste trede.
static func trap_nergens(_p := {}) -> Array:
	var v: Array = []
	for i in TREDEN + 1:
		var z0 := -i * TREDE.x - 2
		var laatste := i == TREDEN
		var top := i * TREDE.y if laatste else (i + 1) * TREDE.y
		for z in range(z0, z0 + TREDE.x):
			for x in range(-6, 7):
				var rand := x == 6 or x == -6
				for y in top:
					# binnenin zit niets te zien
					if not rand and not laatste and y < top - 7 and not _in_boog(z, y, 8.2): continue
					# de laatste trede is afgebrokkeld
					if laatste and y > top - 12 and z < z0 + 3 and Ruis.punt(floori((x + 20) / 3.0), floori(y / 3.0) + (z - z0) * 3, 4) < 0.35 + (z0 + 3 - z) * 0.12: continue
					if _in_boog(z, y, 6.6): continue
					var k: Color
					if y == top - 1: k = Palet.ROTS[0].lerp(STEEN[0], 0.55) if absi(x) < 6 else Palet.ROTS[1]
					elif rand:
						k = _muur(z, y, 9)
						if _in_boog(z, y, 9.0): k = STEEN[0] if int(y if y < BOOG.y else BOOG.y + floorf(rad_to_deg(atan2(y - BOOG.y, z - BOOG.x)) / 5.0)) % 5 else Palet.ROTS[2]
					elif _in_boog(z, y, 8.2): k = STEEN[5].lerp(Palet.GROT[3], 0.4) if posmod(y, 5) else Palet.GROT[3]
					else: k = Palet.ROTS[0].lerp(STEEN[1], 0.7) if y > top - 3 else (Palet.ROTS[1].lerp(STEEN[2], 0.3) if (posmod(x + i * 3, 7) or laatste) else Palet.ROTS[2])
					if y == top - 1 and Ruis.vlek(x * 1.3, z, 4.0, 11) > 0.7: k = Palet.MOS[2]
					v.append({"x": x, "y": y, "z": z, "k": k})
	# een paaltje met een bol onderaan
	Vorm.bx(v, 8, 0, 0, 4, 11, 4, Palet.ROTS[0].lerp(STEEN[1], 0.4))
	Vorm.bx(v, 7, 11, -1, 6, 1, 6, STEEN[0])
	Vorm.ell(v, 9.5, 14, 1.5, 2.6, 2.6, 2.6, Palet.ROTS[0], {"e": 2.2})
	_klimop(v, [[[-31, 42, 3.4], [-30, 30, 3.6], [-31, 16, 2.6], [-30, 4, 1.8]], [[-30, 36, 2.6], [-23, 33, 2.2], [-17, 27, 1.4]]],
		func(a: int, y: int, l: int) -> Vector3i: return Vector3i(7 + l, y, a), 5, func(a: int, y: int) -> bool: return a >= -30 and y < 42 and not _in_boog(a, y, 6.0))
	return v

## Een omgevallen stuk zuil, langs x: je kijkt tegen de ronde kant.
static func zuil_om(_p := {}) -> Array:
	var v: Array = []
	for i in 26:
		var kop := i > 21
		var r := 9.4 if kop else 7.6
		for y in range(0, 20):
			for z in range(-10, 11):
				var d := Vector2(y - 8.0, z).length()
				if d > r or (d < r - 2.0 and i > 0 and i < 25 and i != 22): continue
				if i < 5 and y > 16 - (5 - i) * 2 - int(Ruis.punt(floori(z / 3.0), 1, 4) * 5.0): continue
				var hoek := roundi(atan2(z, y - 8.0) * 5.0)
				var k: Color = STEEN[1] if posmod(hoek, 3) else STEEN[3]
				if kop: k = STEEN[0] if i < 25 else (STEEN[1] if d > 7.0 else (STEEN[2] if d > 5.6 else (STEEN[1] if d > 1.6 else STEEN[3])))
				elif y > 12 and Ruis.vlek(i, z, 5.0, 3) > 0.52: k = Palet.MOS[2 if Ruis.punt(i, z, 2) < 0.7 else 3]
				v.append({"x": i - 13, "y": y, "z": z, "k": k})
	return v

static func hei(p := {}) -> Array:
	var v: Array = []
	var zaad := int(p.get("zaad", 1))
	var m := float(p.get("maat", 1.0))
	Vorm.loof(v, 0, 1.0, 0, 6.5 * m, 4.0 * m, 6.0 * m, [Palet.GRAS[3], Palet.GRAS[4], Palet.GRAS[5]], {"zaad": zaad, "ruw": 0.5})
	for i in 26:
		var a := Ruis.punt(i, 1, zaad) * TAU
		var r := sqrt(Ruis.punt(i, 2, zaad)) * 6.4 * m
		var top := 4.6 * m * (1.0 - pow(r / (7.4 * m), 2.0)) + 1.0
		var k: Array = Palet.LILA if i % 3 else Palet.ROZE
		Vorm.bx(v, cos(a) * r, top, sin(a) * r, 1, 2 + i % 3, 1, k[2 if i % 2 else 1])
		Vorm.bx(v, cos(a) * r, top - 1, sin(a) * r, 1, 1, 1, k[3])
	for i in range(v.size() - 1, -1, -1): if v[i]["y"] < 0: v.remove_at(i)
	return v

# ------------------------------------------------------------------ het harnas met de bezem (kijkt naar +x)

const STAAL := [Color("#EEF1F6"), Color("#CFD7E4"), Color("#A9B5CB"), Color("#8390AD"), Color("#646F8E")]
const KIK := [Color("#A9D88C"), Color("#8CC474"), Color("#6BA562")]

## 0 staat stil, 1 klep half open, 2 er zit een kikker in, 3 de kikker kwaakt, 4 de helm springt op, 5 de kikker staat bovenop en zwaait, 6 helm achterstevoren.
static func harnas(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -6, 0, -8, 14, 1, 17, STEEN[2])
	for z in [-4, 2]:
		Vorm.bx(v, -2, 1, z, 6, 2, 3, STAAL[2])
		Vorm.bx(v, -1, 3, z, 3, 6, 3, STAAL[1])
		Vorm.bx(v, -1, 6, z, 4, 2, 3, STAAL[0])
	# rokje van maliën, borst, schouders
	Vorm.ell(v, 0, 10, 0, 4.0, 2.4, 5.0, STAAL[3], {"e": 3.0})
	for q in v: if q["k"] == STAAL[3] and (q["x"] + q["y"] + q["z"]) % 2: q["k"] = STAAL[2]
	Vorm.ell(v, 0, 15, 0, 4.6, 4.8, 5.4, STAAL[1], {"e": 2.8})
	Vorm.verf(v, 3, 6, 11, 19, 0, 0, STAAL[0])
	Vorm.verf(v, -5, 6, 11, 11, -6, 6, Palet.ROOD[2])
	Vorm.verf(v, 4, 6, 11, 11, -1, 1, Palet.GEEL[2])
	for s in [-1, 1]:
		Vorm.ell(v, 0, 17.5, s * 6.4, 3.0, 2.6, 2.4, STAAL[0], {"e": 2.6})
		Vorm.bx(v, -1, 11, s * 7 - 1, 3, 5, 3, STAAL[1])
		Vorm.bx(v, 0, 9, s * 7 - 1, 4, 3, 3, STAAL[2])
	# in zijn hand: geen lans maar een bezem
	Vorm.bx(v, 3, 1, 7, 1, 30, 1, HOUT[3])
	Vorm.bx(v, 2, 29, 5, 3, 2, 5, Palet.ROOD[2])
	for z in range(4, 11):
		for x in range(1, 6): Vorm.bx(v, x, 31, z, 1, 5 + Ruis.heel(x, z, 2) % 2, 1, Palet.GEEL[1 if (x + z) % 3 else 3])
	var hy: int = [0, 0, 0, 0, 11, 16, 0][k]
	if k >= 4 and k < 6:
		# de kikker zelf, uit de kraag
		var n := v.size()
		Vorm.ell(v, 0, 21.5 + (2 if k == 5 else 0), 0, 3.6, 4.0, 3.8, KIK[1], {"e": 2.4, "ymin": 19})
		Vorm.verf(v, 2, 5, 19, 23, -2, 2, Color("#F6F3CF"))
		var ky := 27 if k == 4 else 29
		Vorm.ell(v, 1, ky, 0, 4.2, 2.8, 4.6, KIK[1], {"e": 2.4})
		Vorm.verf(v, 3, 7, ky - 1, ky - 1, -4, 4, KIK[2])
		for z in [-3, 3]:
			Vorm.ell(v, 2, ky + 3, z, 1.8, 1.8, 1.6, KIK[0], {"e": 2.2})
			Vorm.oog(v, ky + 3, z, 2, OOG, n)
		if k == 5:
			for s in [-1, 1]: Vorm.tak(v, Vector3(0, 24, s * 4), Vector3(1, 31 if s > 0 else 22, s * 9), 0.7, KIK[2])
	# de helm met zijn pluim
	var y := 24.5 + hy
	var n2 := v.size()
	if not k in [2, 3]:
		Vorm.ell(v, 0, y, 0, 4.8, 5.0, 4.8, STAAL[1], {"e": 2.6})
	else:
		Vorm.ell(v, -0.6, y, 0, 4.4, 5.0, 4.8, STAAL[1], {"e": 2.6})
		for i in range(v.size() - 1, n2 - 1, -1):
			if v[i]["x"] >= 2 and v[i]["y"] < y + 2.5 and v[i]["y"] > y - 4.0 and absi(v[i]["z"]) < 4: v[i]["k"] = Palet.GROT[5]
		# de klep staat omhoog
		Vorm.bx(v, 3, y + 3, -3, 4, 1, 7, STAAL[0])
		var m := v.size()
		Vorm.ell(v, 1.4, y - 1.2, 0, 3.4, 2.6, 3.6, KIK[1], {"e": 2.6})
		if k == 3: Vorm.ell(v, 4.0, y - 3.0, 0, 2.0, 1.8, 3.0, Color("#F6F3CF"), {"e": 2.2})
		else: Vorm.verf(v, 3, 8, y - 2, y - 2, -3, 3, KIK[2])
		for z in [-2, 2]:
			Vorm.ell(v, 3.2, y + 1.2, z, 1.6, 1.6, 1.4, KIK[0], {"e": 2.2})
			Vorm.oog(v, roundi(y + 0.6), z, 2, OOG, m)
	var om := -1 if k == 6 else 1
	if not k in [2, 3]:
		var spleet := 1 if k == 1 else 0
		for i in range(n2, v.size()):
			var q: Dictionary = v[i]
			if q["x"] * om < 1: continue
			var dy: int = q["y"] - roundi(y)
			if dy in ([0, 1] if spleet == 0 else [-1, 0, 1, 2]) and absi(q["z"]) < 4: q["k"] = Palet.GROT[5] if absi(q["z"]) > 0 or spleet else STAAL[3]
			elif dy < 0 and dy > -4 and absi(q["z"]) in [1, 3]: q["k"] = STAAL[3]
			elif dy > 1 and q["z"] == 0: q["k"] = STAAL[0]
	for i in 7:
		Vorm.ell(v, (-0.5 - i * 1.0) * om, y + 6.0 + sin(i * 0.55) * 2.6 - i * 0.35, 0, 1.6, 1.8, 1.6, Palet.ROOD[1 if i % 2 else 2], {"e": 2.0})
	return v

# ------------------------------------------------------------------ klein spul

## Een pijl van hout met een plaatje: "sneeuw", "ster" of "molen". Staat langs z, wijst naar +z of (om) naar -z.
static func pijlbord(p := {}) -> Array:
	var v: Array = []
	var om := -1 if p.get("om", false) else 1
	Vorm.bx(v, -1, 0, -1, 3, 22, 3, HOUT[4])
	Vorm.bx(v, -1, 22, -1, 3, 1, 3, HOUT[2])
	for z in range(-9, 13):
		for y in range(12, 21):
			var punt := z - 8
			if punt > 0 and absi(y - 16) > 4 - punt: continue
			v.append({"x": 2, "y": y, "z": z * om, "k": HOUT[1] if y < 20 else HOUT[0]})
	var icoon: Array = {
		"sneeuw": ["b..b..b", ".b.b.b.", "..bbb..", "bbbwbbb", "..bbb..", ".b.b.b.", "b..b..b"],
		"ster": ["...y...", "...y...", "yyyyyyy", ".yyyyy.", "..yyy..", ".yy.yy.", ".y...y."],
		"molen": ["r.....r", ".r...r.", "..rar..", "...a...", "..rar..", ".raaar.", "r.aaa.r"]}[p.get("icoon", "ster")]
	var kl := {"b": Palet.BLAUW[3], "w": Palet.WITHOUT[0], "y": Palet.GEEL[3], "r": Palet.ROOD[2], "a": HOUT[5]}
	for r in 7:
		for a in 7:
			if icoon[r][a] != ".": v.append({"x": 3, "y": 19 - r, "z": (3 - a) if om > 0 else (4 - a) - 1, "k": kl[icoon[r][a]]})
	return v

## Het web in de boog onder de trap: vlak x = 0, midden op (y 14, z 0).
static func web(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(36, 56, false, Image.FORMAT_RGBA8)
	var pix := func(z: float, y: float, c: Color) -> void:
		var q := Vector2i(18 + roundi(-z * 2.0), 48 + roundi(z - y * 2.0))
		if q.x >= 0 and q.y >= 0 and q.x < 36 and q.y < 56: img.set_pixel(q.x, q.y, c)
	var m := Vector2(0.0, 14.0)
	var binnen := func(z: float, y: float) -> bool: return y > 3.0 and Vector2(z, maxf(0.0, y - BOOG.y)).length() < 6.8
	for i in 8:
		var h := i * TAU / 8.0 + 0.2
		for s in 60:
			var q := m + Vector2(cos(h), sin(h)) * s * 0.2
			if binnen.call(q.x, q.y): pix.call(q.x, q.y, Color("#FFFDF8"))
		for r: float in [4.4, 7.0]:
			var h2 := (i + 1) * TAU / 8.0 + 0.2
			for s in 24:
				var t := s / 24.0
				var q := m + (Vector2(cos(h), sin(h)) * r).lerp(Vector2(cos(h2), sin(h2)) * r, t) * (1.0 - 0.16 * sin(t * PI))
				if binnen.call(q.x, q.y): pix.call(q.x, q.y, Color("#EFE8F6"))
	return Art.Plaat.new(img, -18, -48)

## De spin: 0 hangt stil, 1 tokkelt links, 2 tokkelt rechts, 3 buigt met een hoed.
static func spin(p := {}) -> Art.Plaat:
	const V := [
		["...l.........l...", "..l..vvvvvvv..l..", "..l.vvvvvvvvv.l..", "l..vvwwwvwwwvv..l", ".lvvvwwkvkwwvvvl.", "..vvvwwkvkwwvvv..", "lllvvvwwvwwvvvlll", "...vvvvvvvvvvv...", "lllvpvvrrrvvpvlll", "....vvvvvvvvv....", "..l..vvvvvvv..l..", ".l.............l."],
		["l............l...", ".l...vvvvvvv..l..", "..l.vvvvvvvvv.l..", "ll.vvwwwvwwwvv..l", "..lvvkwwvkwwvvvl.", "llvvvkwwvkwwvvv..", "..lvvvwwvwwvvvlll", "ll.vvvvvvvvvvv...", "..lvpvrrrvvvpvlll", "....vvvvvvvvv....", "..l..vvvvvvv..l..", ".l.............l."],
		["...l............l", "..l..vvvvvvv...l.", "..l.vvvvvvvvv.l..", "l..vvwwwvwwwvv.ll", ".lvvvwwkvwwkvvl..", "..vvvwwkvwwkvvvll", "lllvvvwwvwwvvvl..", "...vvvvvvvvvvv.ll", "lllvpvvvrrrvpvl..", "....vvvvvvvvv....", "..l..vvvvvvv..l..", ".l.............l."],
		[".....BBBBBBB.....", ".....BBBBBBB.....", "...l.BYYYYYB.l...", "..lBBBBBBBBBBBl..", "l..vvvvvvvvvvv..l", ".lvvvkvkvkvkvvvl.", "..vvvvkvvvkvvvv..", "lllvpvvvvvvvpvlll", "...vvvrrrrrvvv...", "lll.vvvvvvvvv.lll", "..l..vvvvvvv..l..", ".l.............l."]]
	return Teken.vel(V[int(p.get("beeld", 0))], {"v": Palet.LILA[2], "l": Palet.LILA[3], "r": Palet.ROOD[3], "p": Palet.ROZE[2]}, -8, -6)

## Een klein kuiken op reis, met een blauwe rugzak en een stok. Kijkt naar +x.
static func _reiziger(stap: int, bek: bool, armen := false) -> Array:
	var v: Array = []
	var g: Array = Palet.GEEL
	for s in [-1, 1]:
		Vorm.bx(v, s * stap, 0, 1 if s > 0 else -2, 3, 1, 2, Palet.HERFST[3])
		Vorm.bx(v, s * stap, 1, 1 if s > 0 else -2, 1, 1, 1, Palet.HERFST[3])
	Vorm.ell(v, 0, 5, 0, 4.0, 3.6, 3.6, g[2], {"e": 2.4, "ymin": 2})
	Vorm.verf(v, 2, 5, 2, 6, -2, 2, g[1])
	Vorm.ell(v, 1.0, 10.4, 0, 3.8, 3.4, 3.6, g[2], {"e": 2.6})
	Vorm.bx(v, 0, 14, 0, 1, 2, 1, g[3])
	Vorm.bx(v, -1, 14, 0, 1, 1, 1, g[3])
	Vorm.bx(v, 5, 9, -1, 2, 1, 2, Palet.HERFST[2])
	if bek: Vorm.bx(v, 5, 8, -1, 1, 1, 2, Palet.ROOD[4])
	for z in [-3, 2]: Vorm.oog(v, 10, z, 2)
	for s in [-1, 1]:
		if armen: Vorm.tak(v, Vector3(0, 6, s * 3), Vector3(1, 9, s * 6), 0.6, g[3])
		else: Vorm.bx(v, -1, 4, 3 if s > 0 else -4, 3, 3, 1, g[3])
	# rugzak met een opgerold matje
	Vorm.bx(v, -6, 4, -3, 3, 5, 6, Palet.BLAUW[3])
	Vorm.bx(v, -7, 4, -2, 1, 3, 4, Palet.BLAUW[2])
	Vorm.bx(v, -6, 9, -4, 3, 2, 8, Palet.ROOD[1])
	return v

static func _keer(v: Array, slag: int) -> Array:
	for _i in slag: v = Art.kwartslag(v)
	return v

## 0 staat op de trede, 1 en 2 klimt, 3 kijkt bovenaan over de rand, 4 roept; 5 glijdt naar beneden.
static func kuiken(p := {}) -> Array:
	match int(p.get("beeld", 0)):
		1: return _keer(_reiziger(1, false), 1)
		2: return _keer(_reiziger(-1, false), 1)
		3: return _keer(_reiziger(0, false), 1)
		4: return _reiziger(0, true, true)
		5: return _keer(_reiziger(0, true, true), 3)
	return _reiziger(0, false)

## Het kuiken onder een paraplu: 0 en 1 zweeft (schommelt).
static func kuiken_paraplu(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var q := Art.bak(_reiziger(0, true, true))
	var img := Image.create_empty(48, 66, false, Image.FORMAT_RGBA8)
	var s := -2 if k == 0 else 2
	for y in range(16, 46): img.set_pixel(24 + s - roundi(s * (y - 14) / 30.0), y, HOUT[5])
	for y in range(-13, 1):
		for x in range(-19, 20):
			var r := Vector2(x / 19.0, y / 13.0).length()
			if r > 1.0 or (y == 0 and posmod(x + 19, 8) in [2, 3, 4, 5]) or (y == -1 and posmod(x + 19, 8) in [3, 4]): continue
			var baan := floori((x / maxf(0.35, sqrt(maxf(0.0, 1.0 - pow(y / 13.5, 2.0)))) + 19.0) / 7.8)
			var c: Color = Palet.ROOD[1] if posmod(baan, 2) == 0 else Palet.WITHOUT[0]
			if r > 0.92: c = Palet.ROOD[4]
			elif x < -9 and r > 0.6: c = c.lerp(Palet.LILA[3], 0.25)
			img.set_pixel(24 + x + s, 16 + y, c)
	img.set_pixel(24 + s, 2, HOUT[5])
	img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(22 + q.dx, 62 + q.dy))
	return Art.Plaat.new(img, -22, -62)

## Drie kauwen die om de toren zeilen, 12 beeldjes.
static func kauwen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(82, 34, false, Image.FORMAT_RGBA8)
	const V := [["#.....#", ".##.##.", "..###..", "...#..."], [".......", "###.###", "..###..", "...#..."], ["...#...", "..###..", ".##.##.", "#.....#"], [".......", "###.###", "..###..", "...#..."]]
	for i in 3:
		var t := (k / 12.0 + i * 0.27) * TAU
		var m := Vector2(41 + cos(t) * 34.0, 15 + sin(t) * 10.0)
		var vorm: Array = V[(k + i) % 4]
		for y in 4:
			for x in 7:
				if vorm[y][x] == "#": img.set_pixel(clampi(int(m.x) - 3 + x, 0, 81), clampi(int(m.y) + y, 0, 33), Palet.LILA[4])
	return Art.Plaat.new(img, -41, -17)

## Een pluk wolk die heel langzaam heen en weer schuift, 8 beeldjes.
static func wolkje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var zaad := int(p.get("zaad", 1))
	var b := int(p.get("breed", 46))
	var dx: int = [0, 1, 2, 3, 4, 3, 2, 1][k]
	var img := Image.create_empty(b + 8, 20, false, Image.FORMAT_RGBA8)
	var bol: Array = []
	for i in 5:
		var t := (i + 0.5) / 5.0
		bol.append(Vector3(b * t, 15.0 - 3.0 * sin(t * PI), b * (0.09 + 0.09 * sin(t * PI) + 0.04 * Ruis.punt(i, 1, zaad))))
	for y in 18:
		for x in b:
			var beste := -9.0
			var kant := 0.0
			for q: Vector3 in bol:
				var w := Vector2(x - q.x, (y - q.y) * 1.3)
				var d := 1.0 - w.length() / q.z
				if d > beste:
					beste = d
					kant = (w.x * 0.4 - w.y) / q.z
			if beste < 0.0: continue
			if y > 15 and (x + y) % 2: continue
			img.set_pixel(x + dx + 2, y, Color("#FFFDF8") if kant > 0.15 else (Color("#FFF0E8") if kant > -0.3 else Color("#F3D9E2")))
	return Art.Plaat.new(img, -b / 2 - 2, -16)
