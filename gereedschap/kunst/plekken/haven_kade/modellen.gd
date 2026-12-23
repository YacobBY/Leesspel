# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen van de haven na de storm (aflevering 2). De boot ligt op twee tonnen op de kade; alles wat erop zit (net met meeuw, boei, was,
## wimpel, het gezicht) is een los ding op HETZELFDE voetpunt en gaat door dezelfde kantel(), dus het past vanzelf.
## `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Hout := preload("res://voorwerpen/hout.gd")
const M := preload("res://erbij/_modellen.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const IJZER := [Color("#A9A3B4"), Color("#8B8599"), Color("#706A80"), Color("#585268")]
const ROEST := [Color("#F2B08A"), Color("#E3936F"), Color("#CD7859"), Color("#AF604E"), Color("#8C4D48")]   # het zeil
const LEVEND := ["rook", "netmeeuw", "vogel", "eend", "plasvis"]

static func tabel() -> Dictionary:
	return {"kadeboot": kadeboot, "bootschaduw": bootschaduw, "bootgezicht": bootgezicht, "wimpel": wimpel, "netmeeuw": netmeeuw, "dakboei": dakboei, "was": was,
		"ligton": ligton, "staton": staton, "kraan": kraan, "anker": anker, "paal": paal, "plasvis": plasvis, "eend": eend, "laars": laars, "tonkrab": tonkrab,
		"scheefbord": scheefbord, "wier": wier, "touwrol": touwrol, "nethoop": nethoop, "meerpaal": meerpaal, "walvis": walvis, "vogel": vogel,
		"voorpaal": voorpaal}

# ------------------------------------------------------------------ de boot op de kade

const HALF := 33                  ## halve lengte; de boeg is +z (naar linksvoor), de achtersteven -z
const LIFT := 11                  ## zo hoog ligt hij op de tonnen
const DEK := 7

## Alles van de boot staat scheef: de boeg omhoog en de mast naar rechts. Drie keer schuiven, dus er vallen geen gaten.
static func kantel(v: Array) -> Array:
	for q in v:
		var y := int(q["y"])
		var op := maxi(0, y - 24)                                   # romp en hok blijven recht van vorm, de mast helt naar achteren en opzij
		q["y"] = y + LIFT + roundi(int(q["z"]) * 0.13 - int(q["x"]) * 0.05)
		q["z"] = int(q["z"]) - roundi(op * 0.17)
		q["x"] = int(q["x"]) + roundi(op * 0.10)
	return v

## Waar een punt van de boot in beeld komt, in px vanaf het voetpunt.
static func waar(x: float, y: float, z: float) -> Vector2i:
	var q: Dictionary = kantel([{"x": roundi(x), "y": roundi(y), "z": roundi(z)}])[0]
	return Vector2i((q["x"] - q["z"]) * 2, q["x"] + q["z"] - 2 * q["y"])

static func _boord(z: float) -> int:
	var t := z / HALF
	return roundi(12.0 + 8.0 * pow(maxf(0.0, t), 2.2) + 3.0 * pow(maxf(0.0, -t), 2.0))

static func _kiel(z: float) -> int:
	var t := z / HALF
	return roundi(9.0 * pow(maxf(0.0, t), 4.0) + 3.0 * pow(maxf(0.0, -t), 6.0))

static func _breed(z: float, y: float) -> float:
	var t := z / HALF
	var w := 12.0 * (1.0 - pow(absf(t), 1.9 if t > 0.0 else 5.0) * (1.0 if t > 0.0 else 0.38))
	return maxf(0.6, w * (0.56 + 0.44 * sqrt(clampf(y / _boord(z), 0.0, 1.0))))

## De schelpjes op zijn buik: [z, y].
const SCHELPEN := [[10, 5], [-7, 3], [-17, 4]]

static func kadeboot(p := {}) -> Art.Plaat:
	var v: Array = []
	for z in range(-HALF, HALF + 1):
		var boord := _boord(z)
		var kiel := _kiel(z)
		for y in range(kiel, boord + 1):
			var half := _breed(z, y)
			for x in range(-13, 14):
				if absf(x) > half: continue
				var schil := absf(x) > half - 1.6 or z <= -HALF + 1 or z >= HALF - 1 or y <= kiel + 1
				if y == boord:
					if schil: v.append({"x": x, "y": y, "z": z, "k": HOUT[1]})
				elif schil:
					var c: Color = Palet.BLAUW[4] if (z + 60) % 11 else Palet.BLAUW[5]
					if y == boord - 1: c = Palet.BLAUW[5]
					elif y == boord - 3: c = WIT[0]
					elif y < 7:
						c = Palet.ROOD[3]
						if y == 6: c = Palet.ROOD[2]
						# algen en pokken: hij lag jaren in het water
						elif Ruis.vlek(z, y * 2.0, 6.0, 4) > 0.64: c = Palet.MINT[4]
						elif Ruis.punt(z, y, 8) < 0.05: c = WIT[1]
					elif y < 9 and Ruis.vlek(z, y * 3.0, 7.0, 9) > 0.62: c = Palet.MINT[4]
					v.append({"x": x, "y": y, "z": z, "k": c})
				elif y == DEK: v.append({"x": x, "y": y, "z": z, "k": HOUT[2 if posmod(x, 3) else 3]})
	# de kiel eronder
	for z in range(-26, 22): Vorm.bx(v, -1, -2, z, 2, 3, 1, HOUT[5] if z % 7 else HOUT[6])
	for s in SCHELPEN: _schelp(v, s[0], s[1], false)
	# het hok, met twee ronde raampjes en een dak
	Vorm.bx(v, -7, DEK + 1, -26, 14, 13, 19, Palet.PLEISTER[0])
	Vorm.verf(v, -7, 6, DEK + 1, DEK + 2, -26, -8, Palet.PLEISTER[2])
	Vorm.bx(v, -3, DEK + 1, -8, 6, 10, 2, Palet.BLAUW[3])                                       # de deur kijkt naar de boeg
	Vorm.bx(v, 1, DEK + 5, -6, 1, 1, 1, Palet.GEEL[1])
	for zz: int in RAMEN:
		for y in range(-2, 3):
			for z in range(-2, 3):
				var d := Vector2(z, y).length()
				if d < 2.6: Vorm.verf(v, 6, 6, RAAM_Y + y, RAAM_Y + y, zz + z, zz + z, HOUT[4] if d > 1.5 else Palet.LICHT_D)
	Vorm.bx(v, -8, DAK, -28, 17, 2, 23, Palet.ROOD[2])
	Vorm.verf(v, -8, 8, DAK, DAK, -28, -6, Palet.ROOD[3])
	for zz in [-24, -19, -14, -9]: Vorm.verf(v, -8, 8, DAK + 1, DAK + 1, zz, zz, Palet.ROOD[1])
	# een lat van het dak is los, en er hangt wier over de rand
	for q in [[9, 0, -25, 3], [9, 0, -24, 5], [9, 0, -12, 4], [9, 0, -11, 2], [9, 0, -10, 5]]: Vorm.bx(v, q[0], DAK + 1 - q[3], q[2], 1, q[3], 1, Palet.MINT[4] if q[2] % 2 else Palet.MINT[5])
	# de schoorsteen
	Vorm.cil(v, -4, DAK + 2, -12, 1.6, 5, Palet.STEEN[4])
	Vorm.cil(v, -4, DAK + 7, -12, 2.3, 1, Palet.STEEN[3])
	# op het voordek: een luik en een opgerold touw
	Vorm.bx(v, -4, DEK + 1, 15, 7, 2, 7, HOUT[3])
	Vorm.bx(v, -3, DEK + 3, 16, 5, 1, 5, HOUT[1])
	# de mast, met een ra naar voren waar het net aan hangt
	Vorm.bx(v, -1, DEK, MAST, 2, 60, 2, HOUT[3])
	for y in [30, 38, 46]: Vorm.bx(v, -1, y, MAST, 3, 1, 3, HOUT[1])
	Vorm.bx(v, -1, 67, MAST, 2, 2, 2, Palet.GEEL[2])
	Vorm.tak(v, Vector3(0, 57, MAST + 1), Vector3(0, 55, NET_Z), 0.7, HOUT[2])
	Vorm.tak(v, Vector3(0, 24, MAST - 1), Vector3(1, 25, MAST - 24), 0.6, HOUT[2])
	Vorm.tak(v, Vector3(0, 48, MAST - 1), Vector3(1, 66, MAST - 20), 0.6, HOUT[2])
	_zeil(v)
	# de steven, en wier langs de romp
	for y in range(_kiel(HALF) - 1, _boord(HALF) + 3): Vorm.bx(v, -1, y, HALF, 2, 1, 2, HOUT[2 if y > _boord(HALF) else 4])
	for q in [[9, 5], [8, 3], [-10, 3], [-11, 6], [-29, 7], [-28, 4]]:
		for i in q[1]:
			var y: int = _boord(q[0]) - i
			Vorm.bx(v, roundi(_breed(q[0], y)) + (1 if i else 0), y, q[0], 1, 1, 1, Palet.MINT[4 if (i + q[0]) % 3 else 3])
	kantel(v)
	# de ladder van Roest staat op de kade, tegen de romp
	for z in [0, 6]: Vorm.tak(v, Vector3(21, 0, z), Vector3(13, 26, z), 0.4, HOUT[1])
	for i in 6: Vorm.bx(v, 20 - roundi(i * 1.3), 3 + i * 4, 1, 1, 1, 5, HOUT[2])
	var pl := Art.bak(v)
	_tuig(pl)
	if not p.get("touw", false): return pl
	# het sleeptouw: van de boeg naar een rol op de planken, met een strik
	var b := waar(0, _boord(HALF) - 2, HALF)
	var rol := Art.bak(touwrol())
	var r := Vector2i(-78, 44)
	var lijst: Array = [[pl, 0, 0], [rol, r.x, r.y]]
	for d in [0, 1, 2]: lijst.append([M.draad(b.x, b.y + d, r.x, r.y - 11 + d, 9.0, [Palet.GEEL[4], Palet.GEEL[2], Palet.GEEL[4]][d]), 0, 0])
	lijst.append([Teken.vel(["dd...dd", "dydddyd", "ddyyydd", "dydddyd", ".d...d."], {"d": Palet.GEEL[4], "y": Palet.GEEL[1]}, -3, -2), b.x, b.y])
	return M.samen(lijst)

const MAST := 9
const DAK := DEK + 14
const RAAM_Y := DEK + 8
const RAMEN := [-21, -13]
const NET_Z := 25

## Dunne touwen van de mast naar de boeg en de achtersteven, en een beetje van het zeil dat eraan trekt.
static func _tuig(pl: Art.Plaat) -> void:
	for t in [[Vector3(0, 66, MAST), Vector3(0, 21, HALF - 1)], [Vector3(0, 66, MAST), Vector3(0, 16, -HALF + 1)]]:
		var a := waar(t[0].x, t[0].y, t[0].z)
		var b := waar(t[1].x, t[1].y, t[1].z)
		var n := absi(a.x - b.x) + absi(a.y - b.y)
		for i in n:
			var q := Vector2(a).lerp(Vector2(b), float(i) / n).round()
			var x := int(q.x) - pl.dx
			var y := int(q.y) - pl.dy
			if x < 0 or y < 0 or x >= pl.img.get_width() or y >= pl.img.get_height(): continue
			if pl.img.get_pixel(x, y).a < 0.5: pl.img.set_pixel(x, y, HOUT[5])

## Een schelp op de buik. Dicht: een geribbeld bultje. Open: hij gaapt, met twee oogjes erin.
static func _schelp(v: Array, z: int, y: int, op: bool) -> void:
	var x := roundi(_breed(z, y)) + 1
	if not op:
		for q in [[-2, 0, 4], [-2, 1, 4], [-1, 2, 2]]: Vorm.bx(v, x, y + q[1], z + q[0], 1, 1, q[2], Palet.ROZE[1] if q[1] % 2 == 0 else WIT[0])
		return
	Vorm.bx(v, x, y - 2, z - 3, 2, 1, 6, WIT[0])
	Vorm.bx(v, x, y - 1, z - 3, 2, 1, 6, Palet.ROZE[1])
	Vorm.bx(v, x, y, z - 3, 1, 3, 6, Palet.ROZE[4])
	Vorm.bx(v, x, y + 3, z - 3, 2, 1, 6, Palet.ROZE[1])
	Vorm.bx(v, x, y + 4, z - 2, 2, 1, 4, WIT[0])
	for zz in [-2, 1]:
		Vorm.bx(v, x + 1, y, z + zz, 1, 2, 1, OOG)
		Vorm.bx(v, x + 1, y + 2, z + zz, 1, 1, 1, WIT[0])

## Het gezicht en de schelpen, over de boot heen. 0 niets, 1 ogen half dicht, 2 kijkt naar zijn buik, 3 kijkt naar ons, 4 blij, 5 de schelpen gaan open, 6 en roepen.
static func bootgezicht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k == 0: return M.niets()
	var v: Array = []
	for zz: int in RAMEN:
		for y in range(-3, 4):
			for z in range(-3, 4):
				var d := Vector2(z, y).length()
				if d > 3.3: continue
				var c: Color = WIT[0] if d < 2.6 else HOUT[5]
				if d < 2.6:
					if k == 1 and y > -1: c = Palet.ROOD[1]
					elif k == 4: c = OOG if (y == 0 and absi(z) == 1) or (y == 1 and z == 0) or (y == -1 and absi(z) == 2) else WIT[0]
					elif k == 2 and y in [-2, -1] and z in [0, 1]: c = OOG
					elif k in [3, 5, 6] and y in [-1, 0, 1] and z in [-1, 0]: c = OOG if not (y == 1 and z == -1) else WIT[0]
				Vorm.bx(v, 7, RAAM_Y + y, zz + z, 1, 1, 1, c)
	if k >= 5:
		for i in SCHELPEN.size(): _schelp(v, SCHELPEN[i][0], SCHELPEN[i][1] + (1 if k == 6 and i != 1 else 0), true)
	return Art.bak(kantel(v))

## Alleen voor de schaduw op de planken: de romp zonder mast.
static func bootschaduw(_p := {}) -> Array:
	var v: Array = []
	for z in range(-HALF, HALF + 1, 1):
		var w := int(_breed(z, 12))
		for x in range(-w, w + 1): v.append({"x": x, "y": 2, "z": z, "k": HOUT[3]})
	Vorm.bx(v, -8, 14, -28, 17, 1, 23, HOUT[3])
	return v

## Het gelapte zeil: gescheurd onderaan, bol van de wind.
static func _zeil(v: Array) -> void:
	for zi in range(0, 24):
		var u := zi / 23.0
		var z := MAST - 1 - zi
		var onder := 25.0 + 1.0 * u + (3.0 if zi in [14, 15] else (1.5 if zi in [13, 16] else 0.0))
		var boven := lerpf(48.0, 66.0, minf(1.0, u * 1.2))
		for y in range(roundi(onder), roundi(boven) + 1):
			var h := clampf((y - 25.0) / 40.0, 0.0, 1.0)
			var eind := lerpf(23.0, 18.0, h) + 1.5 * sin(h * PI)
			if zi > eind: continue
			var w := clampf(zi / (eind + 0.5), 0.0, 1.0)
			var b := sin(w * PI) * sin(clampf(0.08 + h * 0.92, 0.0, 1.0) * PI)
			var x := 1 + roundi(b * 4.6)
			var kl: Color = ROEST[1 if b > 0.66 else (2 if b > 0.24 else 3)]
			if posmod(y - roundi(w * 3.0), 11) == 0: kl = ROEST[3]                       # de banen van het doek
			for l in LAPJES:
				var a: int = zi - l[0]
				var c: int = y - l[1]
				if a >= 0 and a < l[2] and c >= 0 and c < l[3]: kl = l[5] if (a in [0, l[2] - 1] or c in [0, l[3] - 1]) and (a + c) % 2 == 0 else l[4]
			Vorm.bx(v, x - 1, y, z, 2, 1, 1, kl)
const LAPJES := [[13, 30, 8, 8, Palet.GEEL[2], Palet.GEEL[4]], [4, 41, 7, 7, Palet.BLAUW[2], Palet.BLAUW[4]], [14, 51, 5, 6, Palet.MINT[2], Palet.MINT[4]]]

## De wimpel boven in de mast wappert naar achteren. 4 beeldjes.
static func wimpel(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for i in 17:
		var hoog := maxi(1, 6 - i / 3)
		Vorm.bx(v, 1, 62 + i / 6 + roundi(sin(i * 0.5 - k * PI / 2.0) * minf(1.3, i * 0.16)), MAST - 1 - i, 1, hoog, 1, Palet.GEEL[2 if i % 6 < 3 else 1])
	return kantel(v)

## Meeuw in een net aan de ra. 0 hangt, 1 en 2 een zuchtje wind, 3 krijst, 4 en 5 hij schommelt ver, 6 hij geniet.
static func netmeeuw(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var zwaai: float = [0.0, 1.5, -1.5, 0.0, 9.0, -9.0, 3.0][k]
	var vogel_ := Art.bak(meeuw({"beeld": [0, 1, 0, 2, 0, 0, 0][k]}))
	const B := 64
	const H := 62
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var m := B / 2
	# het touw, dan de zak: een druppel van mazen, met de vogel erin
	var top := 14.0
	var bodem := 57.0
	var half := func(y: float) -> float:
		var t := clampf((y - top) / (bodem - top), 0.0, 1.0)
		return 19.0 * pow(sin(pow(t, 0.72) * PI * 0.5), 1.0) * sqrt(maxf(0.0, 1.0 - pow(t, 5.0)))
	var schuif := func(y: int) -> int: return roundi(zwaai * y / H)
	for y in H:
		if y < top: continue
		var w: float = half.call(y)
		for x in range(-20, 21):
			if absf(x) <= w and w > 2.0: img.set_pixel(clampi(m + x + schuif.call(y), 0, B - 1), y, Color(Palet.MINT[5], 0.22))
	img.blend_rect(vogel_.img, Rect2i(Vector2i.ZERO, vogel_.img.get_size()), Vector2i(m + vogel_.dx - 1 + schuif.call(44), 53 + vogel_.dy))
	for y in H:
		var sx: int = schuif.call(y)
		if y < top:
			img.set_pixel(m + sx, y, HOUT[1] if y % 4 < 2 else HOUT[2])
			img.set_pixel(m + 1 + sx, y, HOUT[5])
			continue
		var w: float = half.call(y)
		for x in range(-21, 22):
			var a := absf(x)
			if a > w + 0.5: continue
			var rand := a > w - 1.0
			var maas := posmod(x + y, 12) == 0 or posmod(x - y, 12) == 0
			if rand: img.set_pixel(clampi(m + x + sx, 0, B - 1), y, Palet.MINT[5])
			elif maas and (x < 1 or y < 34 or y > 52):                       # over zijn kop loopt geen touw: dan zie je hem
				var c := img.get_pixel(clampi(m + x + sx, 0, B - 1), y)
				img.set_pixel(clampi(m + x + sx, 0, B - 1), y, Palet.MINT[4] if c.a < 0.5 else c.lerp(Palet.MINT[4], 0.5))
	for q in [[-17, 33], [9, 27], [3, 55]]:                               # kurken
		for y in 3:
			for x in 4: img.set_pixel(clampi(m + q[0] + x + schuif.call(q[1]), 0, B - 1), q[1] + y, Palet.HERFST[2] if y < 2 else Palet.HERFST[4])
	var o := waar(0, 55, NET_Z - 1)
	return Art.Plaat.new(img, o.x - m, o.y)

## De boei op het dak. 0 staat stil, 1 kijkt naar ons, 2 mond open, 3 draait naar rechts, 4 van achteren, 5 draait naar links, 6 blij.
static func dakboei(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.4, 2, Palet.ROOD[2])
	Vorm.cil(v, 0, 2, 0, 5.0, 6, WIT[0])
	Vorm.cil(v, 0, 8, 0, 4.4, 2, Palet.ROOD[2])
	Vorm.cil(v, 0, 10, 0, 3.2, 3, Palet.ROOD[2], 2.4)
	Vorm.cil(v, 0, 13, 0, 1.0, 1, IJZER[1])
	Vorm.ell(v, 0, 15, 0, 1.7, 1.7, 1.7, Palet.GEEL[2], {"e": 2.4})
	for q in v: q["y"] += DAK + 2; q["z"] += -20; q["x"] += 1
	var pl := Art.bak(kantel(v))
	var schuif: int = {0: 99, 1: 0, 2: 0, 3: 8, 4: 99, 5: -8, 6: 0}[k]        # het gezicht draait mee, om de boei heen
	if schuif == 99: return pl
	var img: Image = pl.img.duplicate()
	var c := Vector2i(img.get_width() / 2 + schuif, img.get_height() - 13)
	var stip := func(x: int, y: int, kl: Color) -> void:
		var q := c + Vector2i(x, y)
		if q.x > 1 and q.x < img.get_width() - 2 and img.get_pixelv(q).a > 0.5: img.set_pixelv(q, kl)
	for s in [-5, 3]:
		if k == 6:
			for q in [[0, 0], [1, -1], [2, -1], [3, 0]]: stip.call(s + q[0], q[1] - 1, OOG)
			continue
		for y in range(-4, 0):
			for x in 3: stip.call(s + x, y, WIT[0] if x == 1 and y == -3 else OOG)
	if k == 2:
		for q in [[-1, 1], [0, 1], [1, 1], [-1, 2], [1, 2], [0, 2], [0, 3]]: stip.call(q[0], q[1], OOG)
	else:
		for q in [[-2, 1], [-1, 2], [0, 2], [1, 2], [2, 1]]: stip.call(q[0], q[1], OOG)
	for q in [[-7, 1], [-6, 1], [6, 1], [7, 1]]: stip.call(q[0], q[1], Palet.ROZE[2])
	return Art.Plaat.new(img, pl.dx, pl.dy)

## De was hangt over de boeg, buiten boord; de helft is eraf gewaaid. 4 beeldjes: de wind trekt eraan. Alles volgt de rand van de romp.
static func was(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var f := k * PI / 2.0
	const W := 84
	const H := 74
	var o := waar(0, 28, HALF) - Vector2i(6, 0)
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var zet := func(q: Vector2i, c: Color) -> void:
		q -= o
		if c.a > 0.5 and q.x >= 0 and q.y >= 0 and q.x < W and q.y < H: img.set_pixelv(q, c)
	var rand := func(z: float) -> Vector2i:                                 # een punt net buiten de rand, vloeiend tussen de voxels
		var x := _breed(z, _boord(z)) + 1.0
		var y := 12.0 + 8.0 * pow(z / HALF, 2.2) + LIFT + z * 0.13 - x * 0.05
		return Vector2i(roundi((x - z) * 2.0), roundi(x + z - 2.0 * y))
	# een kledingstuk als doek van b bij h px; de bovenrand volgt de romp
	var doek := func(z: float, b: int, h: int, zwaai: float, kleur: Callable) -> void:
		var m: Vector2i = rand.call(z)
		for u in range(-b, b + 1):
			var top: Vector2i = rand.call(z - u * 0.42)
			for y in h:
				var c: Color = kleur.call(u, y)
				var s := roundi(sin(f + y * 0.16 + u * 0.05) * zwaai * y / h)
				zet.call(Vector2i(m.x + u + s, top.y + y), c)
	doek.call(8.5, 6, 13, 2.0, func(x: int, y: int) -> Color:               # een losse gele sok: de andere hangt in de heg
		if (x < -3 or x > 2) if y < 9 else (x < -3 or x > 6 or y == 12 and x in [-3, 6]): return Color(0, 0, 0, 0)
		return WIT[0] if y in [1, 5] else (Palet.GEEL[3] if x == 2 and y < 9 or y == 12 else Palet.GEEL[2]))
	doek.call(17.5, 10, 25, 2.4, func(x: int, y: int) -> Color:             # de streepjestrui, een mouw omlaag
		if absi(x) > (10 if y < 7 else 6) and not (x > 5 and y < 17): return Color(0, 0, 0, 0)
		return Palet.BLAUW[3] if y % 6 in [3, 4] and y > 2 else (WIT[0] if x > -4 else WIT[1]))
	doek.call(27.5, 7, 21, 3.0, func(x: int, y: int) -> Color:              # de onderbroek met hartjes
		if y > 10 and absi(x) < 2: return Color(0, 0, 0, 0)
		if y in [0, 1, 20]: return Palet.ROZE[2]
		if [absi(x), y] in [[3, 6], [5, 6], [4, 7], [3, 7], [5, 7], [4, 8], [4, 15], [5, 14], [3, 14]]: return Palet.ROOD[2]
		return Palet.ROZE[0])
	for z in [31.5, 23.0, 22.0, 11.5]:                                       # knijpers, ook waar niets meer hangt
		var c: Vector2i = rand.call(z)
		for y in 5:
			for x in 2: zet.call(c + Vector2i(x, y - 2), HOUT[1] if x else HOUT[2])
	return Art.Plaat.new(_omlijn(img), o.x - 1, o.y - 1)

## Een donker randje om een tekening, net als om de modellen.
static func _omlijn(img: Image) -> Image:
	var uit := Image.create_empty(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	for y in uit.get_height():
		for x in uit.get_width():
			var c := _px(img, x - 1, y - 1)
			if c.a > 0.5:
				uit.set_pixel(x, y, c)
				continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := _px(img, x - 1 + d.x, y - 1 + d.y)
				if q.a > 0.5:
					uit.set_pixel(x, y, Color(q.r * 0.62, q.g * 0.56, q.b * 0.62))
					break
	return uit

static func _px(img: Image, x: int, y: int) -> Color:
	return img.get_pixel(x, y) if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() else Color(0, 0, 0, 0)

# ------------------------------------------------------------------ waar hij op ligt

static func staton(_p := {}) -> Array:
	var v := Hout.ton()
	for q in v:
		q["y"] = int(q["y"]) * 14 / 16
		if q["k"] == HOUT[1]: q["k"] = HOUT[2]
	return v

## Een ton op zijn kant, langs x. open: het voorste eind is een donker gat.
static func ligton(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 17)
	var band: Color = Palet.BLAUW[4] if p.get("open", false) else Palet.STEEN[4]
	for i in lang:
		var r := 5.2 + sin(PI * i / (lang - 1.0)) * 1.3
		for y in range(-7, 8):
			for z in range(-7, 8):
				var d := Vector2(y, z).length()
				if d > r: continue
				if p.get("open", false) and i > lang - 6 and d < r - 1.4: continue
				var c: Color = band if i in [3, lang - 4] else HOUT[3 if posmod(int(atan2(y, z) * 6.0 + 20.0), 4) else 4]
				if i in [0, lang - 1]: c = HOUT[1] if d > r - 1.5 else HOUT[3 if z % 4 else 4]
				if p.get("open", false) and i == lang - 6: c = HOUT[6]
				v.append({"x": i - lang / 2, "y": y + 6, "z": z, "k": c})
	return v

# ------------------------------------------------------------------ de kraan

## De houten havenkraan staat er nog, een tikje scheef, met wier in zijn wiel. De arm wijst naar rechts.
static func kraan(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, -5, 11, 2, 11, Palet.STEEN[2])
	Vorm.bx(v, -4, 2, -4, 9, 1, 9, HOUT[5])
	Vorm.bx(v, -2, 2, -2, 5, 37, 5, HOUT[3])
	Vorm.verf(v, -2, 2, 10, 10, -2, 2, HOUT[5])
	Vorm.verf(v, -2, 2, 30, 30, -2, 2, HOUT[5])
	for i in 15: Vorm.bx(v, -4 + i, 38 + i / 5, 3 - i, 2, 3, 2, HOUT[2 if i % 6 else 4])      # de arm, iets omhoog
	Vorm.bx(v, -5, 37, 3, 4, 5, 4, Palet.STEEN[3])
	Vorm.tak(v, Vector3(2, 26, -2), Vector3(8, 38, -8), 0.7, HOUT[4])
	Vorm.bx(v, 9, 37, -10, 3, 1, 3, Palet.STEEN[4])
	for y in range(-5, 6):
		for x in range(-5, 6):
			var d := Vector2(x, y).length()
			if d <= 5.2 and (d > 3.7 or absi(x) == absi(y) or d < 1.6): Vorm.bx(v, x, 14 + y, 3, 1, 1, 1, Palet.ROOD[2] if d > 3.7 else HOUT[1])
	Vorm.bx(v, 3, 17, 4, 1, 1, 3, Palet.STEEN[3])
	for q in [[-4, 14, 7], [-3, 11, 9], [0, 9, 5], [2, 10, 6]]:
		for i in q[2]: Vorm.bx(v, q[0] + (i / 3) % 2, q[1] - i, 4, 1, 1, 1, Palet.MINT[4 if i % 3 else 3])
	# de lantaarn
	Vorm.bx(v, 3, 28, 0, 4, 1, 1, Palet.STEEN[4])
	Vorm.bx(v, 5, 22, -1, 3, 5, 3, Palet.LICHT_D)
	Vorm.bx(v, 5, 26, -1, 3, 2, 3, Palet.STEEN[4])
	Vorm.bx(v, 5, 21, -1, 3, 1, 3, Palet.STEEN[4])
	return v

## Het anker hoog in de haak. 0 hangt, 1 en 2 wiegt, 3 kijkt, 4 lacht, 5 en 6 een stukje gezakt: hij schrikt.
static func anker(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lang: int = [16, 16, 16, 16, 16, 22, 24][k]
	var zw: int = [0, 1, -1, 0, 0, 1, 0][k]
	var v: Array = []
	var y3: Array = IJZER
	# in het vlak x = 0: van opzij gezien
	Vorm.bx(v, 0, 3, 0, 2, 15, 2, y3[1])
	Vorm.bx(v, 0, 14, -4, 2, 2, 10, HOUT[3])
	for z in [-5, 6]: Vorm.bx(v, 0, 14, z, 2, 2, 1, HOUT[1])
	for i in range(-8, 9):
		var y := roundi(i * i / 9.0)
		Vorm.bx(v, 0, y, i + 0, 2, 3, 2, y3[1 if absi(i) < 6 else 2])
	for s in [-1, 1]:
		Vorm.bx(v, 0, 6, (-10 if s < 0 else 7), 2, 2, 5, y3[2])
		Vorm.bx(v, 0, 8, (-9 if s < 0 else 8), 2, 2, 3, y3[2])
	for q in [[18, -1, 4], [19, -2, 2], [19, 2, 2], [20, -2, 2], [20, 2, 2], [21, -1, 4]]: Vorm.bx(v, 0, q[0], q[1], 1, 1, q[2], y3[2])
	for q in [[1, 5, 7], [0, 6, 5]]:                                                       # een sliert wier
		for i in q[2]: Vorm.bx(v, 2, q[1] - i, 5 + q[0], 1, 1, 1, Palet.MINT[4 if i % 3 else 3])
	for q in [[1, 3], [10, 0], [6, 1]]: Vorm.bx(v, 1, q[0], q[1], 1, 2, 1, Palet.HERFST[3])     # roest
	if k >= 3:
		for z in [-2, 2]:
			Vorm.bx(v, 2, 4, z, 1, 3 if k != 4 else 1, 2, WIT[0] if k != 4 else OOG)
			if k == 4: Vorm.bx(v, 2, 5, z, 1, 1, 1, OOG)
			else: Vorm.bx(v, 3, 4 if k == 3 else 5, z + (0 if k == 3 else 1), 1, 2 if k == 3 else 1, 1, OOG)
		Vorm.bx(v, 2, 1, 0 if k == 5 else -1, 1, 2 if k >= 5 else 1, 2 if k >= 5 else 4, OOG if k >= 5 else Palet.ROOD[4])
	var pl := Art.bak(v)
	var img := Image.create_empty(72, 84, false, Image.FORMAT_RGBA8)
	for y in lang:
		img.set_pixel(36 + zw * y / lang, y, HOUT[2] if y % 4 < 2 else HOUT[1])
		img.set_pixel(37 + zw * y / lang, y, HOUT[5])
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(35 + zw + pl.dx, lang + 42 + pl.dy))
	return Art.Plaat.new(img, -36, 0)

## De paal van de praatlijn: de klimop is al herfst. blad: er ligt een blad met een woord onder.
static func paal(p := {}) -> Art.Plaat:
	var pl := M.paal(p)
	var img: Image = pl.img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c.g > c.r + 0.04 and c.g > c.b + 0.06: img.set_pixel(x, y, Color(minf(1.0, c.g * 1.06), c.r * 0.86, c.b * 0.72))
	return Art.Plaat.new(img, pl.dx, pl.dy)

# ------------------------------------------------------------------ op de planken

## Een visje in een plas. 0, 1, 2 kijkt en peddelt; 3 kop omhoog, mond open; 4 onder; 5 hij springt; 6 spat.
static func plasvis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var r: Array = Palet.HERFST
	const W := 54
	const H := 58
	const M_ := Vector2i(27, 46)                                              # het midden van de plas
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var stip := func(x: int, y: int, c: Color) -> void:
		if x >= 0 and y >= 0 and x < W and y < H: img.set_pixel(x, y, c)
	if k != 4:
		var op: int = [0, 0, 1, 3, 0, 19, 2][k]                              # zoveel hoger dan gewoon
		var c := Vector2(M_.x + 3, M_.y - 5 - op)
		var water := M_.y + 3 if k != 5 else 999
		# de staart steekt achter hem uit het water en zwaait
		var st: int = [0, 2, -1, 1, 0, 2, -2][k]
		for i in 13:
			var u := i / 12.0
			var q := c + Vector2(-11 - i * 0.55 + st * u, -3 - i * 0.75)
			var half := 2.0 + maxf(0.0, u - 0.45) * 9.0
			for x in range(-7, 8):
				if absf(x) > half or (i > 9 and absi(x) < i - 9): continue
				stip.call(int(q.x) + x, int(q.y), r[1] if x > half - 2.0 else (r[4] if x % 3 == 0 and i > 5 else r[3]))
		# het lijf: rond, met een lichte buik en twee strepen
		for y in range(-11, 12):
			for x in range(-15, 13):
				var d := Vector2(x / (12.0 if x > 0 else 14.0), y / 9.6).length()
				if d > 1.0 or c.y + y > water: continue
				var kl: Color = r[2]
				if y < -5 or (x > 5 and y < -1): kl = r[1]
				if y > 3: kl = r[0]
				elif x in [-9, -8, -4, -3] and absi(y) < 8: kl = r[3]
				stip.call(int(c.x) + x, int(c.y) + y, kl)
		# rugvin en zijvin
		for i in 9:
			for y in range(0, 5 - absi(i - 4) / 1): stip.call(int(c.x) - 5 + i, int(c.y) - 9 - y, r[3] if i % 3 else r[4])
		for q in [[-3, 2], [-4, 3], [-3, 3], [-2, 3], [-5, 4], [-4, 4], [-3, 4], [-4, 5], [-5, 5]]: stip.call(int(c.x) + q[0], int(c.y) + q[1], r[3])
		# twee ogen, een mondje, een blos
		for z in [0, 8]:
			for y in range(-5, 0):
				for x in range(0, 4): stip.call(int(c.x) + z + x - 1, int(c.y) + y, WIT[0] if (y == -4 and x == 2) else OOG)
		if k in [3, 5, 6]:
			for q in [[3, 1], [4, 1], [5, 1], [3, 2], [5, 2], [3, 3], [4, 3], [5, 3], [4, 2]]: stip.call(int(c.x) + q[0], int(c.y) + q[1], OOG if q != [4, 3] else Palet.ROZE[2])
		else:
			for q in [[2, 1], [3, 2], [4, 2], [5, 1]]: stip.call(int(c.x) + q[0], int(c.y) + q[1], OOG)
		for q in [[-3, 0], [-2, 0], [9, 1], [10, 1]]: stip.call(int(c.x) + q[0], int(c.y) + q[1], Palet.ROZE[2])
		img = _omlijn(img).get_region(Rect2i(1, 1, W, H))
	# rimpels, voor hem langs
	var rim: Vector2 = [Vector2(16, 5), Vector2(18, 6), Vector2(17, 5.5), Vector2(18, 6), Vector2(9, 3), Vector2(11, 4), Vector2(21, 7)][k]
	for i in 120:
		var d := Vector2.from_angle(i * TAU / 120.0)
		if (i / 9) % 3 == 0 or (d.y < 0.1 and k != 4 and k != 5): continue
		stip.call(M_.x + roundi(d.x * rim.x), M_.y + roundi(d.y * rim.y), WIT[0])
	if k >= 5:
		for q in [[-17, 14], [-12, 5], [-21, 24], [15, 6], [20, 15], [10, -2], [22, 26], [-7, -1]]:
			var y: int = q[1] + (8 if k == 5 else 14)
			for e: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)]: stip.call(M_.x + q[0] + e.x, y + e.y, WIT[0] if e.y == 0 else Palet.WATER[4])
	return Art.Plaat.new(img, -M_.x, -M_.y)

## Een open ton op zijn kant, waar een krab in woont. 0 leeg, 1 twee ogen in het donker, 2 en 3 hij komt naar buiten en zwaait, 4 en 5 hij loopt met ton en al.
static func tonkrab(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v := ligton({"open": true, "lang": 18})
	for q in [[-4, 3], [-3, 5], [1, 4], [2, 2]]:
		for i in q[1]: Vorm.bx(v, q[0], 11 - i + (1 if i < 2 else 0), 6 if i > 3 else 3 + i, 1, 1, 1, Palet.MINT[4 if i % 2 else 3])
	if k == 0: return v
	var r: Array = Palet.ROOD
	if k == 1:
		for z in [-3, 1]:
			Vorm.bx(v, 6, 5, z, 1, 3, 2, WIT[0])
			Vorm.bx(v, 7, 5, z, 1, 2, 1, OOG)
		return v
	if k >= 4: for q in v: q["y"] += 3
	var x0 := 12 if k < 4 else 10
	var yy := 0 if k < 4 else 1
	Vorm.ell(v, x0, 4 + yy, 0, 4.4, 3.4, 5.4, r[2], {"e": 2.6, "ymin": 1})
	for z in [-3, 2]:
		Vorm.bx(v, x0 + 2, 7 + yy, z, 1, 3, 1, r[2])
		Vorm.bx(v, x0 + 2, 10 + yy, z - 1, 2, 3, 3, WIT[0])
		Vorm.bx(v, x0 + 4, 10 + yy, z, 1, 2, 1, OOG)
	Vorm.bx(v, x0 + 5, 4 + yy, -1, 1, 1, 3, r[4])
	var op := k == 3
	for s in [-1, 1]:
		var h := (9 if op != (s > 0) else 4) + yy
		Vorm.tak(v, Vector3(x0 + 1, 4 + yy, s * 5), Vector3(x0 + 3, h, s * 9), 0.6, r[2])
		Vorm.bx(v, x0 + 1, h, s * 9 - 2, 4, 4, 4, r[2])
		Vorm.bx(v, x0 + 2, h + 4, s * 9 - 2, 2, 2, 1, r[1])
		Vorm.bx(v, x0 + 2, h + 4, s * 9 + 1, 2, 2, 1, r[1])
	for i in 3:
		var stap := 1 if (i + k) % 2 else 0
		Vorm.bx(v, x0 - 2 + i * 2, 0, 5 + stap, 1, 2 + yy, 1, r[3])
		if k >= 4: Vorm.bx(v, -6 + i * 5 + stap, 0, 4, 1, 4, 1, r[3])
	return v

## Het bord van de haven, scheef gewaaid en aan een kant weggezakt. Kijkt naar rechtsvoor.
static func scheefbord(_p := {}) -> Array:
	var v := Vorm.draai(havenbord())
	for q in v: q["y"] = int(q["y"]) + roundi(int(q["z"]) * 0.16) + 1
	# wat onder de grond zit zie je niet
	v = v.filter(func(q): return q["y"] >= 0)
	for q in [[-6, 5], [-5, 8], [-4, 4], [8, 6], [9, 3]]:
		for i in q[1]: Vorm.bx(v, 5, 21 + roundi(q[0] * 0.16) - i, q[0], 1, 1, 1, Palet.MINT[4 if i % 3 else 3])
	return v

## Wier op de planken: slierten met bobbels. zaad, groot (aantal slierten).
static func wier(p := {}) -> Art.Plaat:
	var z0: int = p.get("zaad", 1)
	var n := int(p.get("groot", 5))
	const W := 60
	const H := 34
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var strepen: Array = []
	for i in n:
		var a := Ruis.punt(i, 1, z0) * TAU
		var q := Vector2(30, 17) + Vector2(Ruis.punt(i, 2, z0) - 0.5, (Ruis.punt(i, 3, z0) - 0.5) * 0.5) * 12.0
		for s in 16 + Ruis.heel(i, 4, z0) % 12:
			strepen.append([q, s, i])
			a += (Ruis.punt(i, s + 5, z0) - 0.5) * 1.1
			q += Vector2(cos(a), sin(a) * 0.5)
	var stip := func(x: int, y: int, c: Color) -> void:
		if x >= 0 and y >= 0 and x < W and y < H: img.set_pixel(x, y, c)
	for e in strepen:                                                        # eerst de schaduw, dan de sliert
		var q := Vector2i(e[0].round())
		for d: Vector2i in [Vector2i(0, 2), Vector2i(1, 2), Vector2i(-1, 1), Vector2i(2, 1)]: stip.call(q.x + d.x, q.y + d.y, Color("#6B6168"))
	for e in strepen:
		var q := Vector2i(e[0].round())
		var kl: Array = Palet.MINT if e[2] % 3 else Palet.MOS
		stip.call(q.x, q.y, kl[3]); stip.call(q.x + 1, q.y, kl[3])
		stip.call(q.x, q.y + 1, kl[4]); stip.call(q.x + 1, q.y + 1, kl[4])
		if e[1] % 5 == 3:                                                    # blaadje of bobbel
			var o: int = -2 if e[1] % 2 else 3
			stip.call(q.x + o, q.y, kl[3]); stip.call(q.x + o, q.y + 1, kl[4]); stip.call(q.x + o + signi(o), q.y, kl[2])
	return Art.Plaat.new(img, -30, -17)

## Een rol dik touw.
static func touwrol(p := {}) -> Array:
	var v: Array = []
	var r0: float = p.get("r", 5.6)
	for j in 3:
		for a in 48:
			var h := TAU * a / 48.0
			var r := r0 - j * 0.6
			Vorm.bx(v, roundi(cos(h) * r), j * 2, roundi(sin(h) * r), 1, 2, 1, Palet.GEEL[2] if (a + j) % 5 else Palet.GEEL[4])
	return v

## Helemaal vooraan: een dikke paal vol wier met een lus touw en een zeester.
static func voorpaal(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.4, 30, HOUT[4])
	Vorm.cil(v, 0, 30, 0, 5.8, 2, HOUT[2])
	for q in v:
		if q["k"] == HOUT[4] and (int(q["x"]) - int(q["z"]) + 40) % 4 == 0: q["k"] = HOUT[5]
	for y in [21, 23, 24]: Vorm.cil(v, 0, y, 0, 6.2, 1, Palet.ZAND[2 if y != 16 else 4])
	for i in 26:
		var a := i * 0.24 - 0.7
		for s in 3 + Ruis.heel(i, 2, 5) % 9: Vorm.bx(v, roundi(cos(a) * 6.0), 18 - s, roundi(sin(a) * 6.0), 1, 1, 1, Palet.MINT[4 if (s + i) % 3 else 5])
	return v

# ------------------------------------------------------------------ zoals in de gewone haven

## Een oude laars waar een visje in woont. 0 leeg, 1 twee ogen, 2 kop, 3 hij betaalt met een schelp.
static func laars(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var g: Array = Palet.GEEL
	Vorm.ell(v, 1.8, 0, -0.5, 6.6, 1.4, 3.6, HOUT[5], {"e": 4.0, "ymin": 0})
	Vorm.ell(v, 3.6, 2.4, -0.5, 4.6, 3.0, 3.1, g[2], {"e": 2.8, "ymin": 2})
	for y in range(2, 13):
		for x in range(-4, 4):
			for z in range(-4, 4):
				var d := Vector2(x + 0.5, z + 0.5).length()
				if d > 3.7: continue
				if d > 2.6 or y < 10: v.append({"x": x, "y": y, "z": z, "k": g[3] if y == 11 else (HOUT[6] if y == 9 and d <= 2.6 else g[2])})
	Vorm.bx(v, 3, 6, -1, 1, 2, 2, Palet.BLAUW[2])                    # een pleister
	if k == 0: return v
	var y0: int = [0, 10, 13, 17][k]
	var n := v.size()
	var b: Array = Palet.BLAUW
	Vorm.ell(v, 0, y0, -0.5, 2.9, 4.0, 2.5, b[2], {"e": 2.4, "ymin": 10})
	Vorm.verf(v, 2, 4, 10, y0 - 1, -2, 1, b[0])
	for i in range(n, v.size()):
		if v[i]["y"] < y0 - 1 and v[i]["x"] < 2 and (v[i]["y"] + v[i]["z"]) % 3 == 0: v[i]["k"] = b[3]
	for z in [-3, 2]:
		Vorm.bx(v, 1, y0 + 2, z, 1, 2, 1, Palet.WITHOUT[0])
		Vorm.bx(v, 2, y0 + 2, z, 1, 2, 1, OOG)
	if k > 1:
		Vorm.bx(v, 3, y0 - 1, -1, 1, 1, 2, Palet.ROZE[2])
		for i in 3: Vorm.bx(v, -2 - i, y0 + 3 + i, -1, 2, 2, 1, b[3])
	if k == 3:
		Vorm.bx(v, 0, y0 - 3, -5, 2, 2, 2, b[3])
		Vorm.bx(v, 0, y0 - 3, 3, 2, 2, 2, b[3])
		# de huur: een roze schelp
		for q in [[0, 3], [1, 5], [2, 5], [3, 3]]: Vorm.bx(v, 1, y0 - 4 + q[0], 5 + (5 - q[1]) / 2, 2, 1, q[1], Palet.ROZE[1 + q[0] % 2])
	return v

## Meeuw op een paal, kijkt naar rechtsonder. 0 zit, 1 kijkt opzij, 2 krijst, 3 vleugels hoog, 4 vleugels laag.
static func meeuw(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var wit: Array = Palet.WITHOUT
	var vlieg := k >= 3
	var y := 2
	if not vlieg:
		for z in [-2, 1]: Vorm.bx(v, 0, 0, z, 1, 2, 1, Palet.HERFST[2])
	Vorm.ell(v, -0.5, y + 2.0, -0.5, 4.4, 2.2, 2.4, wit[0], {"e": 2.4})
	Vorm.bx(v, -6, y + 2, -1, 2, 1, 2, wit[2])
	if not vlieg:
		for z in [-3, 2]:
			Vorm.bx(v, -4, y + 2, z, 6, 2, 1, Palet.STEEN[2])
			Vorm.bx(v, -7, y + 2, z, 3, 1, 1, Palet.STEEN[5])
	else:
		for kant in [-1, 1]:
			for i in 9:
				var h := y + 3 + (i * 0.8 if k == 3 else -i * 0.4)
				Vorm.bx(v, -3 - i / 4, h, (-0.5 + kant * (2.5 + i)), 5 - i / 4, 1, 1, Palet.STEEN[2] if i < 7 else Palet.STEEN[5])
	var hy := y + (7 if k == 2 else 6)
	Vorm.bx(v, 2, y + 3, -1, 2, hy - y - 3, 2, wit[0])
	var n := v.size()
	Vorm.ell(v, 3.4, hy, -0.5, 2.0, 1.9, 1.9, wit[0], {"e": 2.8})
	if k == 1:
		Vorm.bx(v, 3, hy, 1, 1, 1, 3, Palet.HERFST[1])
		Vorm.verf(v, 4, 5, hy + 1, hy + 1, 0, 1, OOG)
		return v
	Vorm.oog(v, hy + 1, 1, 1, OOG, n)
	Vorm.oog(v, hy + 1, -2, 1, OOG, n)
	Vorm.bx(v, 5, hy, -1, 3, 1, 1, Palet.HERFST[1])
	if k == 2: Vorm.bx(v, 5, hy - 2, -1, 2, 1, 1, Palet.HERFST[2])
	else: Vorm.bx(v, 7, hy - 1, -1, 1, 1, 1, Palet.ROOD[2])
	return v

## Bord van de haven: een groot blad met een visje erboven. Kijkt naar linksonder; op de rechter paal staat een lantaarn.
static func havenbord(_p := {}) -> Array:
	var v: Array = []
	for x in [-11, 10]:
		Vorm.bx(v, x, 0, 0, 3, 25, 3, HOUT[4])
		Vorm.bx(v, x, 25, 0, 3, 1, 3, HOUT[1])
	Vorm.bx(v, -12, 7, 2, 26, 15, 2, HOUT[3])
	Vorm.bx(v, -10, 9, 4, 22, 11, 1, Palet.PLEISTER[0])
	for q in [[-8, 17, 16], [-8, 14, 18], [-8, 11, 11]]: Vorm.verf(v, q[0], q[0] + q[2], q[1], q[1], 4, 4, HOUT[5])
	# een lantaarn op de rechter paal
	Vorm.bx(v, 10, 26, 0, 3, 5, 3, Palet.LICHT_D)
	Vorm.bx(v, 9, 31, -1, 5, 1, 5, Palet.STEEN[4])
	Vorm.bx(v, 11, 32, 1, 1, 1, 1, Palet.STEEN[3])
	# het visje
	for q in [[-4, 25, 9, 3], [-3, 24, 7, 5], [5, 24, 1, 1], [5, 28, 1, 1], [6, 23, 2, 7], [5, 25, 2, 3]]: Vorm.bx(v, q[0], q[1], 1, q[2], q[3], 2, Palet.BLAUW[2])
	Vorm.verf(v, -3, 3, 24, 24, 1, 3, Palet.BLAUW[1])
	Vorm.verf(v, -2, -2, 27, 27, 2, 2, OOG)
	Vorm.bx(v, 0, 21, 1, 2, 3, 2, HOUT[4])
	return v

## Meerpaal met een touw eromheen. hoog, touw (true).
static func meerpaal(p := {}) -> Array:
	var v: Array = []
	var hoog: int = p.get("hoog", 12)
	Vorm.cil(v, 0, 0, 0, 3.0, hoog, HOUT[3])
	Vorm.cil(v, 0, hoog, 0, 3.4, 1, HOUT[1])
	for q in v:
		if q["k"] == HOUT[3] and (int(q["x"]) - int(q["z"]) + 40) % 3 == 0: q["k"] = HOUT[4]
	if p.get("touw", true):
		for y in [4, 5, 7]: Vorm.cil(v, 0, y, 0, 3.7, 1, Palet.ZAND[1 if y != 5 else 3])
	return v

## Een eilandje. Of toch niet? 0 eiland, 1 spuit een beetje, 2 spuit hoog, 3 komt omhoog, 4 lacht en zwaait met zijn staart.
static func walvis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0)) + 1
	var v: Array = []
	var hoog: int = [0, 0, 0, 1, 5, 7][k]
	var r: Array = Palet.BLAUW
	Vorm.ell(v, 0, hoog - 4.0, 0, 10.0 + hoog * 0.2, 7.4, 6.6 + hoog * 0.15, r[3], {"e": 2.4, "ymin": 0})
	for q in v:
		var schil: float = q["y"] - hoog
		if k < 4: q["k"] = Palet.ROTS[2 if (int(q["x"]) * 3 + int(q["z"]) * 5 + int(q["y"])) % 7 else 3]      # het lijkt op steen
		elif q["y"] < hoog - 3 and q["x"] > 2: q["k"] = Palet.WITHOUT[0] if posmod(int(q["z"]), 3) else r[0]
		if schil > 1.5: q["k"] = Palet.GRAS[2 if (int(q["x"]) + int(q["z"]) * 2) % 5 else 1]
		elif schil > 0.5 and k < 4: q["k"] = Palet.ZAND[2]
	# een boompje en wat bloemen boven op zijn rug
	Vorm.bx(v, 2, hoog + 2, -2, 1, 6, 1, HOUT[4])
	Vorm.loof(v, 2, hoog + 9, -2, 3.2, 3.0, 3.2, Palet.HERFST, {"zaad": 4, "ruw": 0.4})
	Vorm.bx(v, -4, hoog + 3, 1, 1, 1, 1, Palet.ROZE[1])
	Vorm.bx(v, -2, hoog + 3, 3, 1, 1, 1, Palet.GEEL[1])
	if k >= 4:
		for z in [-5, 3]:
			for y in ([hoog - 3, hoog - 2, hoog - 1] if k == 4 else [hoog - 2, hoog - 1]):
				_erop(v, y, z, OOG)
				_erop(v, y, z + 1, OOG if y != hoog - 1 else Palet.WITHOUT[0])
		for z in range(-3, 4): _erop(v, hoog - 5 + (1 if absi(z) == 3 else 0), z, Palet.BLAUW[5] if k == 4 else Palet.ROZE[3])
	if k == 5:
		# de staart
		Vorm.tak(v, Vector3(-11, 0, 1), Vector3(-14, 7, 1), 1.4, r[3])
		for z in range(-5, 6): Vorm.bx(v, -15 + absi(z) / 3, 8 + absi(z) / 2, z + 1, 2, 2, 1, r[3 if absi(z) < 4 else 4])
	var pl := Art.bak(Vorm.draai(v))                                      # met zijn kop naar ons toe
	if not k in [2, 3, 5]: return pl
	var bij := 10 if k == 2 else 26
	var img := Image.create_empty(pl.img.get_width(), pl.img.get_height() + bij, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, bij))
	var mx := 7 - pl.dx                                                    # het spuitgat, rechts van het boompje
	var my := img.get_height() - (pl.img.get_height() + pl.dy) - hoog * 2 - 8
	var straal := 12 if k == 2 else 34
	for y in straal:
		var t := float(y) / straal
		var half := 1 if t < 0.55 else 1 + int((t - 0.55) * 9.0)
		for x in range(-half, half + 1):
			if t > 0.55 and absi(x) < half - 1 and (x + y) % 2: continue
			if my - y >= 0 and mx + x >= 0 and mx + x < img.get_width(): img.set_pixel(mx + x, my - y, Palet.WITHOUT[0] if (x + y) % 3 else Palet.ZEE[1])
	for s: int in ([] if k == 2 else [-1, 1]):
		for i in 9:
			var x := mx + s * (4 + i)
			var y := my - straal + 2 + i * i / 5
			if x >= 0 and x < img.get_width() and y >= 0: img.set_pixel(x, y, Palet.ZEE[0] if i % 2 else Palet.WITHOUT[0])
	return Art.Plaat.new(img, pl.dx, pl.dy - bij)

## Een voxel boven op de voorkant (+x) bij (y, z): zo valt een oog of mond niet weg achter de bolling.
static func _erop(v: Array, y: int, z: int, c: Color, van := 0) -> void:
	var x := -99
	for i in range(van, v.size()):
		if v[i]["y"] == y and v[i]["z"] == z and not v[i].has("op"): x = maxi(x, v[i]["x"])
	if x > -99: v.append({"x": x + 1, "y": y, "z": z, "k": c, "op": true})

## Een berg visnet met kurken en een dobber.
static func nethoop(_p := {}) -> Art.Plaat:
	var v: Array = []
	var net: Color = Palet.MINT[4]
	Vorm.ell(v, 0, 0, 0, 7.0, 6.0, 8.0, net, {"e": 2.0, "ymin": 0})
	Vorm.ell(v, 3, 0, 6, 6.0, 3.0, 6.0, net, {"e": 2.0, "ymin": 0})
	for q in [[-1, 5, 5], [5, 3, 1], [4, 2, 10], [-4, 5, -2]]: Vorm.ell(v, q[0], q[1], q[2], 1.4, 1.4, 1.4, Palet.HERFST[2], {"e": 3.0, "ymin": 0})
	var pl := Art.bak(v)
	# de mazen zijn fijner dan een voxel: schuine draadjes in pixels
	for y in range(1, pl.img.get_height() - 1):
		for x in range(1, pl.img.get_width() - 1):
			var c := pl.img.get_pixel(x, y)
			if c.a < 0.5 or c.g < c.r or c.get_luminance() < 0.36: continue
			if posmod(x + y * 2, 8) < 2 or posmod(x - y * 2, 8) < 2: pl.img.set_pixel(x, y, Palet.MINT[1] if c.get_luminance() > 0.5 else Palet.MINT[2])
	return pl

## Een meeuw die ver weg rondjes zweeft; `t` 0..1 is waar hij in het rondje is.
static func vogel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var a := k * TAU / 12.0
	var pl: Art.Plaat
	match k % 4:
		0: pl = Teken.vel(["ww.....ww", "..ww.ww..", "....s...."])
		1: pl = Teken.vel([".........", "wwwwswwww", "....w...."])
		2: pl = Teken.vel(["....w....", "..wwsww..", "ww.....ww"])
		_: pl = Teken.vel([".........", "wwwwswwww", "....w...."])
	return Art.Plaat.new(pl.img, pl.dx + roundi(cos(a) * 17.0), pl.dy + roundi(sin(a) * 6.0))

## De eend van de vijver, in haar plas. 0 drijft, 1 kwaakt, 2 kopje onder, 3 schudt haar vleugels.
static func eend(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var hoed := k >= 4
	if hoed: k -= 4
	var wit: Array = Palet.WITHOUT
	if k == 2:
		Vorm.ell(v, 0, 0.5, 0, 3.4, 4.2, 2.9, wit[1], {"e": 2.4, "ymin": 0})
		Vorm.bx(v, 0, 4, -1, 2, 3, 2, wit[0])
		for z in [-3, 2]: Vorm.bx(v, 2, 1, z, 2, 2, 1, Palet.HERFST[2])
		return v
	Vorm.ell(v, 0, 1.0, 0, 5.0, 2.8, 3.4, wit[0], {"e": 2.4, "ymin": 0})
	Vorm.bx(v, -6, 2, -1, 2, 2, 2, wit[1])
	var op := 1.0 if k == 3 else 0.0
	for z in [-3.6, 3.6]: Vorm.ell(v, -0.8, 1.8 + op, z, 3.2, 1.6 + op, 0.8, wit[2], {"e": 2.4, "ymin": 1})
	var hy := 1 if k == 1 else 0
	Vorm.bx(v, 2, 3, -1, 2, 3 + hy, 2, Palet.MINT[4])
	Vorm.verf(v, 2, 4, 3, 3, -1, 1, wit[0])
	var n := v.size()
	Vorm.ell(v, 3.6, 7.0 + hy, -0.5, 2.4, 2.2, 2.3, Palet.MINT[3], {"e": 2.6})
	Vorm.oog(v, 7 + hy, 1, 1, OOG, n)
	Vorm.bx(v, 6, 6 + hy, -1, 2, 1, 2, Palet.GEEL[3])
	if k == 1: Vorm.bx(v, 6, 5, -1, 1, 1, 2, Palet.GEEL[4])
	if hoed:
		Vorm.cil(v, 3, 9 + hy, 0, 3.4, 1, Palet.GRAS[3])
		Vorm.cil(v, 3, 10 + hy, 0, 2.5, 2, Palet.ROZE[1])
		Vorm.cil(v, 3, 12 + hy, 0, 1.2, 1, Palet.GEEL[1])
	return v

