# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de tunnel. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Rijden := preload("res://voorwerpen/rijden.gd")
const Wand := preload("res://plekken/tunnel/wand.gd")
const HOUT: Array = Palet.HOUT
const OOG := Color("#4A3F47")
const NACHT := Color("#4C4364")

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["rook", "snoer"]

static func tabel() -> Dictionary:
	return {"stut": stut, "hoekpaal": hoekpaal, "borden": borden, "sjaal": sjaal, "paddos": paddos, "slang": slang, "houweel": houweel, "karretje": karretje, "stootblok": stootblok, "dasluik": dasluik, "pijpje": pijpje, "rook": rook,
		"potten3": potten3, "snoer": snoer, "lamp_t": lamp, "wortels_t": wortels, "donker": donker, "fonkel": fonkel, "brok": brok}

# ------------------------------------------------------------------ hout

static func _balk(v: Array, x: int, y: int, z: int, b: int, h: int, d: int, zaad := 1) -> void:
	var n := v.size()
	Vorm.bx(v, x, y, z, b, h, d, HOUT[2])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var langs: int = q["y"] if h >= b and h >= d else (q["x"] if b >= d else q["z"])
		var dwars: int = q["x"] + q["z"] if h >= b and h >= d else (q["y"] + q["z"] if b >= d else q["y"] + q["x"])
		var r := Ruis.punt(langs >> 2, dwars, zaad)
		if r < 0.22: q["k"] = HOUT[3]
		elif r > 0.90: q["k"] = HOUT[1]

## Een paal met een balk naar de hoek toe, langs x (draai: 1 = langs z). lang = tot waar de balk loopt, paal = waar de paal staat, hoog = onderkant balk.
static func stut(p := {}) -> Array:
	var v: Array = []
	var x: int = p.get("paal", 48)
	var ho: int = p.get("hoog", 34)
	var d := 5
	_balk(v, x, 0, 0, d, ho, d, 3)
	Vorm.bx(v, x - 1, 0, 0, d + 2, 3, d + 1, Palet.ROTS[3])
	for k in 8: Vorm.bx(v, x - 2 - k, ho - 9 + k, 1, 2, 2, 3, HOUT[3])                  # de schoor
	_balk(v, 0, ho, 0, int(p.get("lang", 57)), d, d, 9)
	Vorm.bx(v, x + 2, ho + 2, d, 1, 1, 1, HOUT[4])
	var e := int(p.get("lang", 57)) - 1
	Vorm.verf(v, e, e, ho, ho + d - 1, 0, d - 1, HOUT[1])
	Vorm.verf(v, e, e, ho + 1, ho + d - 2, 1, d - 2, HOUT[3])
	return v

## De paal in de hoek, waar de borden aan zitten.
static func hoekpaal(p := {}) -> Array:
	var v: Array = []
	var ho: int = p.get("hoog", 46)
	_balk(v, 0, 0, 0, 6, ho, 6, 5)
	Vorm.bx(v, 0, 0, 0, 8, 3, 8, Palet.ROTS[3])
	return v

## Een gestreepte das die over een balk hangt (langs x), of over iets anders. rij1, rij2, lang.
static func sjaal(p := {}) -> Array:
	var v: Array = []
	var a: Color = p.get("a", Palet.ROOD[2])
	var c: Color = p.get("c", Palet.GEEL[1])
	var lang: int = p.get("lang", 14)
	for i in 6: Vorm.bx(v, 0, lang, i, 5, 1, 1, a if (i / 2) % 2 else c)
	for i in lang: Vorm.bx(v, 0, lang - 1 - i, 5, 5, 1, 1, a if (i / 3) % 2 else c)
	for x in [0, 2, 4]: Vorm.bx(v, x, -2, 5, 1, 2, 1, c)
	return v

## Een blauwe das aan de balk. Of niet? 0 das, 1 de punt krult op, 2 er zit een kop aan, 3 tong uit.
static func slang(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var a: Color = Palet.BLAUW[2]
	var c: Color = Palet.WITHOUT[0]
	if k == 0: return sjaal({"a": a, "c": c, "lang": 12})
	var v: Array = []
	for i in 6: Vorm.bx(v, 0, 12, i, 5, 1, 1, a if (i / 2) % 2 else c)
	# het lijf hangt eerst, en buigt dan naar voren en weer omhoog
	var baan: Array = [Vector2(5, 11), Vector2(5, 6), Vector2(6, 2), Vector2(9, 0), Vector2(12, 2), Vector2(13, 6), Vector2(13, 10)]
	if k == 1: baan = [Vector2(5, 11), Vector2(5, 5), Vector2(6, 1), Vector2(9, 0), Vector2(11, 2)]
	var af := 0.0
	for i in baan.size() - 1:
		for j in 6:
			var q: Vector2 = (baan[i] as Vector2).lerp(baan[i + 1], j / 6.0)
			af += (baan[i] as Vector2).distance_to(baan[i + 1]) / 6.0
			var smal := 1 if i > baan.size() - 3 else 0
			Vorm.bx(v, smal, roundi(q.y), roundi(q.x), 5 - smal, 2, 2, a if int(af / 3.0) % 2 else c)
	if k >= 2:
		var n := v.size()
		Vorm.ell(v, 2.6, 13, 14.6, 3.8, 3.0, 4.0, Palet.BLAUW[1], {"e": 2.6})
		Vorm.verf(v, -2, 8, 9, 11, 10, 20, Palet.WITHOUT[0])
		for x in [0, 5]:
			Vorm.bx(v, x, 15, 16, 2, 2, 2, Palet.WITHOUT[0])
			Vorm.bx(v, x + (1 if x == 0 else 0), 15, 18, 1, 2, 1, OOG)
		if k == 3:
			Vorm.bx(v, 2, 11, 19, 1, 1, 3, Palet.ROOD[2])
			Vorm.bx(v, 1, 10, 22, 1, 1, 1, Palet.ROOD[2])
			Vorm.bx(v, 3, 10, 22, 1, 1, 1, Palet.ROOD[2])
	return v

## Een houweel, rechtop in een hoop steen. De kop ligt plat op het scherm, dus je herkent hem van ver.
static func houweel(_p := {}) -> Array:
	var v: Array = []
	for q in [[0, 0, 5.4, 4.2, 0], [7, 3, 3.6, 2.8, 1], [-4, 6, 4.2, 3.0, 2], [3, 8, 2.6, 2.0, 0], [-7, -3, 3.0, 2.4, 1]]:
		Vorm.ell(v, q[0], q[3] * 0.4, q[1], q[2], q[3], q[2], [Color("#C49AA6"), Color("#B0889A"), Color("#D9A48E")][q[4]], {"e": 2.8, "ymin": 0})
	for y in range(3, 25): Vorm.bx(v, 0, y, 0, 2, 1, 2, HOUT[1 if y % 5 else 2])
	for i in range(-6, 7):
		var y := 21.0 - i * i * 0.17
		var dun := absi(i) > 3
		Vorm.bx(v, i, y, -i, 2, 1 if absi(i) > 5 else (2 if dun else 3), 2, Palet.STEEN[1 if absi(i) > 4 else 3])
	Vorm.bx(v, -1, 20, -1, 4, 4, 4, Palet.STEEN[4])
	Vorm.bx(v, 0, 24, 0, 2, 2, 2, HOUT[2])
	return v

## Paddenstoeltjes die van de schemer houden.
static func paddos(_p := {}) -> Array:
	var v: Array = []
	for q in [[0, 0, 11, 4.6], [8, 4, 6, 3.4], [-3, 8, 5, 2.8]]:
		Vorm.cil(v, q[0], 0, q[1], 1.2, q[2], Palet.PLEISTER[2])
		Vorm.ell(v, q[0], q[2], q[1], q[3], q[3] * 0.72, q[3], Palet.MINT[2], {"e": 2.4, "ymin": q[2]})
		Vorm.bx(v, q[0] + 1, q[2] + int(q[3] * 0.72), q[1], 1, 1, 1, Palet.MINT[0])
	return v

# ------------------------------------------------------------------ het karretje

const KAR := [Color("#D3F0E2"), Color("#A5DCC8"), Color("#7CC3B0"), Color("#5FA79A"), Color("#4C8A84")]

## Het karretje, langs x, met lampen als ogen. ogen: 0 slaapt, 1 kijkt, 2 schijnt. gast: "" of "pinguin" (met gy = hoe hoog hij zit).
static func kar_voxels(ogen := 0, gast := "", gy := 0) -> Array:
	var v: Array = []
	for x in [-7, 7]:
		for z in [-8, 7]:
			Rijden.wiel(v, x, 3.6, z, 3.0, Palet.STEEN[5], 2, 0, Palet.STEEN[2])
			Vorm.verf(v, x - 1, x + 1, 3, 4, z, z + 1, Palet.STEEN[0])
	Vorm.bx(v, -10, 4, -5, 21, 2, 11, Palet.STEEN[4])
	for y in 11:
		var u := 0 if y < 3 else (1 if y < 7 else 2)
		for x in range(-10 - u, 11 + u):
			for z in range(-7 - u, 8 + u):
				var buiten := x in [-10 - u, 10 + u] or z in [-7 - u, 7 + u]
				var wand := buiten or x in [-9 - u, 9 + u] or z in [-6 - u, 6 + u]
				if not wand and y > 1: continue
				var k: Color = KAR[2]
				if y == 10: k = KAR[0]
				elif not buiten: k = KAR[4]
				elif y in [3, 4]: k = Palet.GEEL[2]
				elif y == 0: k = KAR[3]
				elif absi(x) == 10 + u and absi(z) == 7 + u: k = KAR[1]
				elif (y == 8 or y == 6) and posmod(x + z, 5) == 0: k = KAR[1]
				v.append({"x": x, "y": 6 + y, "z": z, "k": k})
	# het gezicht op de voorkant: lampen en een bumper die lacht
	for z in [-4, 4]:
		for y in range(-3, 4):
			for dz in range(-3, 4):
				var d := Vector2(y, dz).length()
				if d > 3.4: continue
				var k: Color = Palet.WITHOUT[0]
				if d > 2.7: k = Palet.GEEL[4]
				elif ogen == 0: k = KAR[1] if y > -1 else (OOG if y == -1 else Palet.WITHOUT[1])
				elif ogen == 1: k = OOG if dz in [0, 1] and y in [-1, 0, 1] else Palet.WITHOUT[0]
				else: k = Palet.LICHT if d > 1.5 else Color("#FFFBE6")
				Vorm.bx(v, 13, 12 + y, z + dz, 1, 1, 1, k)
	for z in range(-4, 5): Vorm.bx(v, 12, 7 + (1 if absi(z) > 2 else 0), z, 1, 1, 1, OOG)          # hij lacht
	if gast == "pinguin": _pinguin(v, gy)
	return v

static func _pinguin(v: Array, y: int) -> void:
	var a := 11 + y
	Vorm.ell(v, 0, a + 3, 0, 5.4, 9.0, 5.4, NACHT, {"e": 2.5, "ymin": 8})
	Vorm.verf(v, 3, 6, a - 4, a + 7, -3, 3, Palet.WITHOUT[0])
	var n := v.size()
	Vorm.ell(v, 0.4, a + 12, 0, 5.2, 4.8, 5.0, NACHT, {"e": 2.6})
	Vorm.verf(v, 4, 6, a + 9, a + 13, -4, 4, Palet.WITHOUT[0])
	Vorm.verf(v, 4, 6, a + 12, a + 13, -1, 1, NACHT)
	Vorm.bx(v, 6, a + 10, -1, 3, 2, 3, Palet.HERFST[2])
	for z in [-3, 3]: Vorm.oog(v, a + 12, z, 2, OOG, n)
	# muts met een bolletje
	Vorm.ell(v, -0.2, a + 16.5, 0, 5.0, 3.6, 4.9, Palet.ROOD[2], {"e": 2.6, "ymin": a + 15})
	Vorm.verf(v, -6, 6, a + 15, a + 15, -6, 6, Palet.WITHOUT[0])
	Vorm.bx(v, -1, a + 20, -1, 3, 3, 3, Palet.WITHOUT[0])
	for z in [-7, 6]: Vorm.bx(v, -2, a + 1, z, 4, 6, 2, NACHT)

## `naar` = zoveel voxels langs x opgeschoven. Voorbij de wand (x < 0) zie je alleen wat in de boog valt, en steeds donkerder.
static func karretje(p := {}) -> Art.Plaat:
	var v := kar_voxels(int(p.get("ogen", 0)), str(p.get("gast", "")), int(p.get("gy", 0)))
	var naar: int = p.get("naar", 0)
	if naar == 0: return Art.bak(v)
	var x0: int = p.get("x0", 70)
	var z0: int = p.get("z0", 44)
	if x0 + naar < -8: return _diep(Art.bak(v), -float(x0 + naar), Wand.O + Vector2i((x0 - z0) * 2, x0 + z0))
	var voor: Array = []
	var achter: Array = []
	for q in v:
		q["x"] += naar
		(voor if q["x"] + x0 >= 0 else achter).append(q)
	var a := Art.bak(achter) if not achter.is_empty() else null
	var f := Art.bak(voor) if not voor.is_empty() else null
	if a == null: return f
	var voet := Wand.O + Vector2i((x0 - z0) * 2, x0 + z0)
	var donk := clampf(1.0 + (naar + x0) / 40.0, 0.35, 1.0)
	for y in a.img.get_height():
		for x in a.img.get_width():
			var c := a.img.get_pixel(x, y)
			if c.a < 0.5: continue
			var m := Wand.waar(voet.x + a.dx + x, voet.y + a.dy + y)
			if not m[0] or not Wand.in_boog(m[1] - Wand.BOOG_A, maxf(0.0, m[2])): a.img.set_pixel(x, y, Color(0, 0, 0, 0))
			else: a.img.set_pixel(x, y, Wand.DONKER.lerp(c, donk))
	return a if f == null else _samen([a, f])

## Het karretje `diep` voxels de tunnel in: kleiner, dichter bij het vluchtpunt, en in de kleur van het licht daar.
static func _diep(pl: Art.Plaat, diep: float, voet: Vector2i) -> Art.Plaat:
	var s := Wand.OOG / (Wand.OOG + diep)
	var begin := Vector2(Wand.O) + Vector2(-Wand.BOOG_A * 2.0, Wand.BOOG_A)
	var ver := Vector2(Wand.O) + Vector2(-(Wand.BOOG_A + Wand.VLUCHT.x) * 2.0, Wand.BOOG_A + Wand.VLUCHT.x - Wand.VLUCHT.y * 2.0)
	var m := ver.lerp(begin, s)
	var b := ceili(pl.img.get_width() * s)
	var h := ceili(pl.img.get_height() * s)
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var hoek := Vector2i((m + Vector2(pl.dx, pl.dy) * s).round())
	var tint := Color("#8A6072") if diep < 40.0 else Color("#E8B88E")
	for y in h:
		for x in b:
			var c := pl.img.get_pixel(mini(pl.img.get_width() - 1, int((x + 0.5) / s)), mini(pl.img.get_height() - 1, int((y + 0.5) / s)))
			if c.a < 0.5: continue
			var w := Wand.waar(hoek.x + x, hoek.y + y)
			if not w[0] or not Wand.in_boog(w[1] - Wand.BOOG_A, maxf(0.0, w[2])): continue
			img.set_pixel(x, y, c.lerp(tint, 0.30) if c.v < 0.96 or c.s > 0.4 else c)
	return Art.Plaat.new(img, hoek.x - voet.x, hoek.y - voet.y)

## Legt platen over elkaar.
static func _samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i(lijst[0].dx, lijst[0].dy, lijst[0].img.get_width(), lijst[0].img.get_height())
	for q in lijst: r = r.merge(Rect2i(q.dx, q.dy, q.img.get_width(), q.img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q in lijst: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx, q.dy) - r.position)
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), r.position.x + u.position.x, r.position.y + u.position.y)

## Hier houdt het spoor op.
static func stootblok(_p := {}) -> Array:
	var v: Array = []
	for z in [-6, 4]:
		_balk(v, 0, 0, z, 3, 9, 3, 4)
		for k in 6: Vorm.bx(v, 3 + k, 0, z, 1, 6 - k, 3, HOUT[4])
	for z in range(-9, 10): Vorm.bx(v, -2, 6, z, 2, 5, 1, Palet.ROOD[2] if posmod(z, 6) < 3 else Palet.WITHOUT[0])
	return v

# ------------------------------------------------------------------ de wegwijzer op de splitsing

## Twee borden aan de hoekpaal. 0 wijst goed; 1 .. 4 draait rond; 5 duizelig, de borden hangen.
static func borden(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var links := Vector3(0.12, 0, 1).normalized()
	var rechts := Vector3(1, 0, 0.12).normalized()
	if k in [1, 2, 3, 4]:
		var h := k * TAU / 5.0
		links = links.rotated(Vector3.UP, h)
		rechts = rechts.rotated(Vector3.UP, -h)
	elif k == 5:
		links = Vector3(0, -1, 0.35).normalized()
		rechts = Vector3(0.35, -1, 0).normalized()
	_bord(v, links, 25, Palet.GEEL, 0)
	_bord(v, rechts, 17, Palet.MINT, 1)
	return v

static func _bord(v: Array, r: Vector3, y: int, rij: Array, wat: int) -> void:
	var op := Vector3.UP if absf(r.y) < 0.5 else (Vector3(0, 0, 1) if absf(r.z) < absf(r.x) else Vector3(1, 0, 0))
	if absf(r.y) > 0.5: op = Vector3(0.9, 0.2, -0.3) if wat == 0 else Vector3(-0.3, 0.2, 0.9)
	var al := {}
	for i in range(6, 43):
		var s := i * 0.5
		var half := 3.9 if s < 16.0 else (21.4 - s) * 0.74
		for j in range(-7, 8):
			var w := j * 0.5
			if absf(w) > half: continue
			var q := r * s + op.normalized() * w + Vector3(0, y, 0)
			var g := Vector3i(roundi(q.x), roundi(q.y), roundi(q.z))
			for dik in 2:
				var h := g + (Vector3i(dik, 0, 0) if absf(r.z) > absf(r.x) else Vector3i(0, 0, dik)) + (Vector3i(1, 0, 0) if absf(r.z) > absf(r.x) else Vector3i(0, 0, 1))
				if al.has(h): continue
				al[h] = true
				var es := (Vector3(g) - Vector3(0, y, 0)).dot(r)                # de streepjes per voxel, dan blijven ze heel
				var ew := (Vector3(g) - Vector3(0, y, 0)).dot(op.normalized())
				var kl: Color = rij[1]
				if half - absf(w) < 0.9 or s < 3.8: kl = rij[3]
				elif absf(ew) < 0.75 and es > 5.5 and es < 17.0 and int(es) % 6 != 4: kl = rij[5]
				v.append({"x": h.x, "y": h.y, "z": h.z, "k": kl})

# ------------------------------------------------------------------ de das onder het luik

const DAS := [Color("#B3A9B4"), Color("#94899A"), Color("#766B80")]

## 0 dicht, 1 kier met oogjes, 2 kop, 3 helemaal, 4 trots met de das omhoog.
static func dasluik(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	# de rand in de grond
	Vorm.bx(v, -11, 0, -10, 22, 1, 20, HOUT[4])
	Vorm.bx(v, -9, 0, -8, 18, 1, 16, Palet.LICHT_D if k > 0 else HOUT[5])
	if k > 0:
		Vorm.verf(v, -9, 8, 0, 0, -8, -5, Palet.GEEL[4])
		Vorm.verf(v, -9, -6, 0, 0, -8, 7, Palet.GEEL[4])
	# het luik: planken met een ring; het klapt open naar achteren (-z)
	var hoek: float = [0.0, 0.35, 1.45, 1.75, 1.75][k]
	for a in 16:
		for x in range(-9, 9):
			for dik in 2:
				var z := -8.0 + a * cos(hoek) - dik * sin(hoek)
				var y := 1.0 + a * sin(hoek) + dik * cos(hoek)
				var plank := posmod(x + 9, 5)
				var kl: Color = HOUT[3] if plank == 4 else HOUT[1 if (x + 9) / 5 % 2 else 2]
				if a in [3, 12]: kl = Palet.STEEN[3] if dik == 1 or k > 1 else kl
				v.append({"x": x, "y": roundi(y), "z": roundi(z), "k": kl})
	if k < 2: Vorm.bx(v, -1, 3 + (4 if k == 1 else 0), 2, 3, 1, 1, Palet.GEEL[3])
	if k == 1:
		for x in [-3, 2]:
			Vorm.bx(v, x, 2, 6, 2, 2, 2, Palet.WITHOUT[0])
			Vorm.bx(v, x + 1, 2, 7, 1, 2, 1, OOG)
	if k < 2: return Art.bak(v)
	var hoog: int = [0, 0, -5, 3, 5][k]
	_das(v, hoog, k)
	var pl := Art.bak(v)
	# de ogen in pixels: rond en vriendelijk, midden op de donkere strepen
	for kant in [-1, 1]:
		for y in 5:
			for x in 4:
				var r: String = [".ww.", "wwww", "wkgw", "wkkw", ".ww."][y]
				if r[x] == ".": continue
				pl.img.set_pixel(kant * 12 - 2 + x - pl.dx, 8 - 2 * (hoog + 14) + y - 3 - pl.dy, {"w": Palet.WITHOUT[0], "k": OOG, "g": Color("#8A7F92")}[r[x]])
	return pl

static func _das(v: Array, y: int, k: int) -> void:
	var van := v.size()
	# lijf
	Vorm.ell(v, 0, y + 3, 0, 6.0, 8.0, 6.0, DAS[1], {"e": 2.6, "ymin": 1})
	# kop: breed en plat, wit met twee donkere strepen over de ogen
	var c := y + 14
	Vorm.ell(v, 1.0, c, 1.0, 6.6, 5.2, 6.6, Palet.WITHOUT[0], {"e": 2.6, "ymin": 1})
	Vorm.ell(v, 5.6, c - 2, 5.6, 3.4, 2.8, 3.4, Palet.WITHOUT[0], {"e": 2.4, "ymin": 1})
	for i in range(van, v.size()):
		var q: Dictionary = v[i]
		if q["y"] < c - 5: continue
		var dw: int = q["x"] - q["z"]                 # het gezicht kijkt recht naar voren: tussen x en z in
		if absi(dw) in [4, 5, 6, 7] and q["y"] > c - 4: q["k"] = NACHT
		if absi(dw) > 9: q["k"] = DAS[1]
	Vorm.bx(v, 8, c - 2, 8, 2, 2, 2, OOG)
	for q in [[4, -5], [-5, 4]]:
		Vorm.bx(v, q[0] - 1, c + 4, q[1] - 1, 3, 3, 3, NACHT)
		Vorm.bx(v, q[0], c + 5, q[1], 2, 1, 2, Palet.WITHOUT[0])
	if k >= 3:
		# de das om zijn nek: rood met geel, met een lange punt
		for x in range(-8, 10):
			for z in range(-8, 10):
				var d := Vector2(x - 0.5, z - 0.5).length()
				if d > 6.2 and d < 8.4:
					for h in 3: Vorm.bx(v, x, y + 7 + h, z, 1, 1, 1, Palet.ROOD[2] if posmod(int(rad_to_deg(atan2(z, x))) / 22, 2) else Palet.GEEL[2])
		for h in 10: Vorm.bx(v, 7, y + 6 - h if k == 3 else y + 8 + h, 1 if k == 3 else -6, 2, 1, 4, Palet.GEEL[2] if h / 2 % 2 else Palet.ROOD[2])
		if k == 4:
			Vorm.tak(v, Vector3(5, y + 4, -4), Vector3(8, y + 11, -7), 1.0, DAS[0])
		Vorm.tak(v, Vector3(-4, y + 4, 6), Vector3(-6, y + 1, 9), 1.0, DAS[0])

## De kachelpijp van de das, die uit de grond steekt: een dunne pijp met een puntdakje.
static func pijpje(_p := {}) -> Array:
	var v: Array = []
	var k: Array = Palet.BAKSTEEN
	Vorm.cil(v, 0, 0, 0, 3.6, 1, Palet.ROTS[3])
	Vorm.cil(v, 0, 1, 0, 1.6, 11, k[2])
	Vorm.cil(v, 0, 5, 0, 2.2, 1, k[3])
	Vorm.cil(v, 0, 11, 0, 2.6, 1, k[1])
	Vorm.cil(v, 0, 12, 0, 1.4, 1, OOG)
	for q in [[-2, 0], [2, 0], [0, 2], [0, -2]]: Vorm.bx(v, q[0], 12, q[1], 1, 2, 1, k[3])
	for y in 4: Vorm.cil(v, 0, 14 + y, 0, 3.8 - y * 1.15, 1, k[2] if y else k[1])
	return v

## Rookwolkjes, 6 beeldjes; het voetpunt is de opening van de pijp.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(24, 46, false, Image.FORMAT_RGBA8)
	for i in 3:
		var t := (k / 6.0 + i) / 3.0
		var m := Vector2(11.0 + sin(t * 7.0) * 3.4, 43.0 - t * 40.0)
		var r := 2.5 + t * 4.7 if t < 0.7 else 5.8 - (t - 0.7) * 14.0
		for y in range(maxi(0, int(m.y - r - 1)), mini(46, int(m.y + r + 2))):
			for x in range(maxi(0, int(m.x - r - 1)), mini(24, int(m.x + r + 2))):
				var d := Vector2(x - m.x, y - m.y)
				if d.length() > r: continue
				img.set_pixel(x, y, Color("#F4EAE8", 0.9) if (d + Vector2(-0.8, 1.0)).length() < r * 0.8 else Color("#D6C6D0", 0.9))
	return Art.Plaat.new(img, -11, -44)

# ------------------------------------------------------------------ de potten onder de lekkende balk

const POT_X := [-3, 1, 2]
const POT_Z := [-11, 0, 12]
const POT_R := [3.2, 4.2, 5.6]
const POT_H := [8, 5, 9]

## Drie potten langs z. 0 .. 5: om de beurt valt er een druppel in. 6, 7, 8: ping, pang, pong. 9: een hoedje, 10: kikker, 11: met paraplu.
static func potten3(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for i in 3:
		var x: int = POT_X[i]
		var z: int = POT_Z[i]
		var r: float = POT_R[i]
		var h: int = POT_H[i]
		var rij: Array = [Palet.STEEN, Palet.ROOD, Palet.BLAUW][i]                  # een emmertje, een pannetje en een soeppan
		Vorm.cil(v, x, 0, z, r - (1.0 if i == 0 else 0.4), h, rij[2], r)
		if i == 0: Vorm.cil(v, x, 4, z, r - 0.2, 1, rij[3])
		if i == 1: Vorm.bx(v, x + 4, h - 2, z, 7, 1, 2, HOUT[4])
		if i == 2:
			for q in v:
				if q["z"] > 5 and q["y"] in [3, 4] and posmod(q["x"] - q["z"], 5) < 2: q["k"] = Palet.WITHOUT[0]
			for zz in [-1]: Vorm.bx(v, x + 6, h - 3, z + zz, 2, 1, 3, rij[4])
		Vorm.cil(v, x, h, z, r + 0.5, 1, Palet.WITHOUT[0] if i > 0 else rij[0])
		Vorm.cil(v, x, h, z, r - 0.9, 1, Palet.WATER[2])
	if k == 9 or k == 10: _kikker(v, POT_X[2], POT_H[2] - (3 if k == 9 else 0), POT_Z[2])
	if k == 11:
		_kikker(v, POT_X[2], POT_H[2], POT_Z[2])
		Vorm.bx(v, 6, 10, 9, 1, 16, 1, HOUT[4])
		for y in 6:
			var rr := 8.6 - y * y * 0.29
			for x in range(-10, 11):
				for z in range(-10, 11):
					var d := Vector2(x, z).length()
					if d <= rr and (d > rr - 2.4 or y == 5): v.append({"x": 5 + x, "y": 24 + y, "z": 10 + z, "k": Palet.ROZE[2] if posmod(int(rad_to_deg(atan2(z, x)) + 360.0) / 45, 2) else Palet.WITHOUT[0]})
	var pl := Art.bak(v)
	# druppels en spetters, in pixels
	var los := Image.create_empty(90, 130, false, Image.FORMAT_RGBA8)
	var waar := func(i: int, y: float) -> Vector2i: return Vector2i(45 + (POT_X[i] - POT_Z[i]) * 2, 110 + POT_X[i] + POT_Z[i] - int(y * 2.0))
	if k < 6:
		var i := k / 2
		var m: Vector2i = waar.call(i, POT_H[i] + 1)
		if k % 2 == 0: _druppel(los, m + Vector2i(0, -34))
		else: _druppel(los, m + Vector2i(0, -12))
		if k % 2 == 0: _spet(los, waar.call((i + 2) % 3, POT_H[(i + 2) % 3] + 1), false)
	elif k < 9: _spet(los, waar.call(k - 6, POT_H[k - 6] + 1), true)
	return _samen([pl, Art.Plaat.new(los, -45, -110)])

static func _druppel(img: Image, m: Vector2i) -> void:
	for q in [[0, -2, 1], [0, -1, 1], [-1, 0, 1], [0, 0, 0], [1, 0, 1], [-1, 1, 1], [0, 1, 1], [1, 1, 1], [0, 2, 2]]: img.set_pixel(m.x + q[0], m.y + q[1], [Color("#FFFFFF"), Palet.WATER[1], Palet.WATER[3]][q[2]])

static func _spet(img: Image, m: Vector2i, hard: bool) -> void:
	var l := [[-4, -2], [4, -2], [-2, -4], [2, -4]] if not hard else [[-7, -5], [7, -5], [-4, -10], [4, -10], [0, -13], [-3, -3], [3, -3], [0, -6]]
	for q in l:
		img.set_pixel(m.x + q[0], m.y + q[1], Palet.WATER[0])
		if hard: img.set_pixel(m.x + q[0], m.y + q[1] + 1, Palet.WATER[2])

static func _kikker(v: Array, x: int, y: int, z: int) -> void:
	var g: Array = Palet.GRAS
	var n := v.size()
	Vorm.ell(v, x, y + 2, z, 4.0, 4.0, 4.0, g[2], {"e": 2.6, "ymin": POT_H[2]})
	Vorm.verf(v, x + 3, x + 5, y - 1, y + 1, z - 4, z + 4, Palet.WEI[0])
	for d in [-3, 2]:
		Vorm.bx(v, x + 1, y + 6, z + d, 2, 2, 2, g[2])
		Vorm.oog(v, y + 6, z + d + 1, 2, OOG, n)

# ------------------------------------------------------------------ licht

## Het snoer langs de balken, met de vaste lampjes. In pixels van het beeld; het voetpunt is linksboven.
static func snoer(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 110, false, Image.FORMAT_RGBA8)
	var punten := [Vector2(-6, 40), Vector2(20, 46), Vector2(90, 26), Vector2(160, 18), Vector2(256, 58), Vector2(276, 54)]
	for i in punten.size() - 1:
		var a: Vector2 = punten[i]
		var c: Vector2 = punten[i + 1]
		var zak := a.distance_to(c) * 0.10
		for x in range(int(a.x), int(c.x) + 1):
			var t := (x - a.x) / (c.x - a.x)
			var y := int(lerpf(a.y, c.y, t) + sin(t * PI) * zak)
			if x >= 0 and x < 270 and y >= 0: 
				img.set_pixel(x, y, Color("#5B4562"))
				img.set_pixel(x, y + 1, Color("#7A5E78"))
	for q: Vector2 in [punten[1], punten[2], punten[4]]: _peertje(img, int(q.x), int(q.y))
	return Art.Plaat.new(img, 0, 0)

static func _peertje(img: Image, x: int, y: int) -> void:
	var r := ["...KKK...", "..mmMMM..", ".mmmMMMM.", "mmmmMMMMM", "..lyyyY..", "..llyyY..", "..lllyY..", "...lyY..."]
	var p := Teken.vel(r, {"l": Color("#FFFBE6"), "y": Palet.LICHT, "Y": Palet.LICHT_D})
	img.blend_rect(p.img, Rect2i(0, 0, 9, 8), Vector2i(x - 4, y))

## De grote lamp in het midden; zwaait: 0 midden, 1 rechts, 2 midden, 3 links. Voetpunt: waar het snoer vastzit.
static func lamp(p := {}) -> Art.Plaat:
	var s: int = [0, 1, 0, -1][int(p.get("beeld", 0))]
	var img := Image.create_empty(48, 44, false, Image.FORMAT_RGBA8)
	for y in 12: img.set_pixel(23 + roundi(s * y * 0.14), y, Color("#5B4562"))
	var kap := ["..........nnnnn..........", ".........nKKKKKn.........", "........nnmmMMMnn........", ".......nmmmmMMMMMn.......", "......nhmmmmmMMMMMn......", ".....nhhmmmmmmMMMMMn.....", "....nhhmmmmmmmMMMMMMn....", "...nhhmmmmmmmmmMMMMMMn...", "..nhhmmmmmmmmmmMMMMMMMn..", ".nhhmmmmmmmmmmmmMMMMMMMn.", "nwwwwwwwwwwwwwwwwwwwWWWWn", ".nnnnnllllllyyyyyynnnnn..", "......lllllllyyyyy.......", "......lllllllyyyyY.......", "......lllllllyyyyY.......", ".......llllllyyyY........", "........llllyyyY.........", "..........lyyY..........."]
	var q := Teken.vel(kap, {"l": Color("#FFFCEB"), "y": Palet.LICHT, "Y": Palet.LICHT_D, "h": Palet.MINT[0], "m": Palet.MINT[2], "M": Palet.MINT[3], "n": Color("#4F7A78")})
	img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(11 + s * 2, 11 - absi(s) / 2))
	return Art.Plaat.new(img, -23, 0)

## Glinsters in de poort naar de grot, 4 beeldjes.
static func fonkel(p := {}) -> Art.Plaat:
	return Teken.vel([["..w..", "..w..", "wwwww", "..w..", "..w.."], [".....", "..w..", ".www.", "..w..", "....."], [".....", ".....", "..w..", ".....", "....."], [".....", ".....", ".....", ".....", "....."]][int(p.get("beeld", 0)) % 4], {}, -2, -2)

## Hoe dicht het donkere vel is. De boog achter je blijft helder, en vandaar loopt een baan licht over de vloer naar waar jij en Komma staan: zo zie je ze ook met het scherm op halve helderheid.
## [van, naar, straal aan het begin, straal aan het eind, licht aan het begin, licht aan het eind], in pixels van het beeld.
const BANEN := [[Vector2(60, 126), Vector2(60, 126), 40.0, 40.0, 1.0, 1.0], [Vector2(66, 146), Vector2(130, 246), 20.0, 46.0, 0.84, 0.72], [Vector2(130, 246), Vector2(136, 306), 46.0, 40.0, 0.72, 0.62]]
const DICHT := [0.87, 0.80, 0.71, 0.60, 0.46, 0.30, 0.10]      ## treden, met losse pixels ertussen
static func _duister(x: int, y: int) -> float:
	var licht := 0.0
	for b: Array in BANEN:
		var q := Vector2(x, y)
		var ab: Vector2 = b[1] - b[0]
		var t := clampf((q - b[0]).dot(ab) / maxf(ab.length_squared(), 1.0), 0.0, 1.0)
		var d: float = q.distance_to(b[0] + ab * t) / lerpf(b[2], b[3], t)
		licht = maxf(licht, lerpf(b[4], b[5], t) * clampf((1.0 - d) * 1.9, 0.0, 1.0))
	var trede := licht * (DICHT.size() - 1)
	return DICHT[mini(int(trede) + (1 if fmod(trede, 1.0) > [0.2, 0.7, 0.9, 0.45][(x & 1) + (y & 1) * 2] else 0), DICHT.size() - 1)]

## Alle lampen uit. 0 niets, 1 donker, 2 ogen overal, 3 ze kijken naar jou, 4 een knippert niet mee. Bedekt het hele beeld; `voet` = de pixel van het ding.
const OGEN := [[106, 122, 3, 0], [214, 116, 3, 1], [206, 34, 2, 0], [22, 190, 2, 2], [232, 214, 4, 1], [166, 98, 2, 2], [228, 300, 3, 0], [82, 222, 2, 1], [52, 262, 4, 3], [140, 330, 6, 1], [20, 318, 2, 0], [100, 60, 2, 1]]
static func donker(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	var voet: Vector2i = p["voet"]
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for y in 360: for x in 270: img.set_pixel(x, y, Color("#2B2242", _duister(x, y)))
	if k > 1:
		for i in OGEN.size():
			var o: Array = OGEN[i]
			if k == 2 and i % 3 == 1: continue
			var r: int = o[2]
			var dicht: bool = k == 4 and i != 9
			for kant in [-1, 1]:
				var m := Vector2i(o[0] + kant * (r + 1), o[1])
				for y in range(-r - 1, r + 2):
					for x in range(-r, r + 1):
						var d := Vector2(x, y * 0.8).length()
						if d > r + 0.2: continue
						if dicht:
							if y == 0 or (y == -1 and absi(x) == r): img.set_pixel(m.x + x, m.y + y, Color("#B9A9D0"))
							continue
						var kl: Color = [Palet.LICHT, Palet.WITHOUT[0], Palet.MINT[1], Palet.ROZE[0]][o[3]]
						var naar := Vector2(0.0, 0.0) if k != 2 else Vector2([-1, 1, 0][i % 3], [0, 0, 1][i % 3]) * r * 0.4
						if (absf(x - naar.x) < 0.6 and absf(y - naar.y - 0.4) < 1.0 if r < 3 else Vector2(x - naar.x, y - naar.y).length() < r * 0.55): kl = Color("#2B2242")
						img.set_pixel(m.x + x, m.y + y, kl)
	return Art.Plaat.new(img, -voet.x, -voet.y)

# ------------------------------------------------------------------ de wortels van iemand boven

## 0 drie wortels, 1 de middelste gaat omhoog, 2 nog hoger, 3 weg: een gat met licht, 4 twee oren, 5 het konijn kijkt ondersteboven, 6 en kauwt.
static func wortels(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(62, 56, false, Image.FORMAT_RGBA8)
	var e := {"o": Palet.HERFST[2], "O": Palet.HERFST[3], "y": Palet.HERFST[0], "n": Palet.HERFST[5]}
	var groot := _peen(15, 34)
	_plak(img, _peen(11, 22), Vector2i(3, 6), e)
	_plak(img, _peen(10, 18), Vector2i(48, 5), e)
	if k < 3: _plak(img, groot, Vector2i(23, [6, -1, -13][k]), e)
	# ze komen uit de aarde: een paar kluitjes over de bovenrand
	for x in 62:
		var tot := (8 if x > 20 and x < 42 else 6) + int(Ruis.vlek(x, 0.0, 3.0, 5) * 4.0)
		for y in tot:
			if img.get_pixel(x, y).a > 0.5: img.set_pixel(x, y, Color("#543C4D") if y < tot - 1 else Color("#7B5A62"))
	if k >= 3:
		for y in 16:
			for x in range(14, 48):
				var d := Vector2((x - 30.5) / 14.5, (y - 4) / 10.5).length()
				if d < 1.0: img.set_pixel(x, y, Color("#D9F0F6") if d < 0.84 else Color("#7B5A62"))
	var g := {"g": Color("#EDE4E8"), "G": Color("#CDBFCC"), "p": Palet.ROZE[1], "k": OOG, "n": Color("#8A7A8C"), "w": Palet.WITHOUT[0], "o": Palet.HERFST[2], "O": Palet.HERFST[3]}
	var oor := ["..nggGn....nggGn..", "..ngpGn....ngpGn..", "..ngpGn....ngpGn..", ".ngppGn....ngppGn.", ".ngppGn....ngppGn.", ".ngppGn....ngppGn.", ".ngppGn....ngppGn.", ".nggpGn....nggpGn.", "..nggGn....nggGn..", "...nnn......nnn..."]
	if k == 4: _plak(img, oor, Vector2i(21, 8), g)
	if k >= 5:
		# ondersteboven: kin boven, oren onder
		var kop := ["......nnnnnn......", "....nnggggGGnn....", "...ngggwwwwgGGn...", "..nggwwwwwwwwGGn..", ".nggwwwwppwwwwGGn.", ".ngwwwwwkkwwwwwGn.", "nggwwwwkwwkwwwwGGn", "ngggwwwwwwwwwwgGGn", "nggkkgwwwwwwgkkGGn", "nggkkgggwwgggkkGGn", "nggkwgggggggGkwGGn", ".nggggggggggGGGGn.", ".nggggggggggGGGGn.", "..nggGnnnnnnggGn.."]
		if k == 6:
			kop[3] = "..nggwwwOOwwwGGn.."
			kop[4] = ".nggwwwoooOwwwGGn."
			kop[5] = ".ngwwwwoooOwwwwGn."
			kop[6] = "nggwwwwwoOwwwwwGGn"
			kop[8] = "ngggggwwwwwwgggGGn"
			kop[9] = "nggkkgggwwgggkkGGn"
			kop[10] = "ngggggggggggGggGGn"
		_plak(img, kop + oor.slice(1), Vector2i(21, 3), g)
	return Art.Plaat.new(img, -31, 0)

## Een wortel, punt naar beneden, met ribbeltjes.
static func _peen(breed: int, hoog: int) -> Array:
	var uit: Array = []
	for y in hoog:
		var t := float(y) / hoog
		var half := (breed / 2.0) * (pow(1.0 - t, 0.62) if t < 0.86 else 0.16)
		var m := breed / 2.0 + (0.7 if t > 0.55 else 0.0) + (0.7 if t > 0.9 else 0.0)
		var r := ""
		for x in breed:
			var u := x + 0.5 - m
			if absf(u) > half + 0.35: r += "."
			elif absf(u) > half - 0.75: r += "n"
			elif y % 6 == 3 and u < 0.0 and u > -half * 0.8: r += "O"
			elif y % 6 == 0 and u > half * 0.1: r += "n" if y % 12 == 0 and u > half * 0.4 else "O"
			elif u > half * 0.35: r += "O"
			elif u < -half * 0.45 and t < 0.6: r += "y"
			else: r += "o"
		uit.append(r)
	return uit

static func _plak(img: Image, rijen: Array, op: Vector2i, letters: Dictionary) -> void:
	var p := Teken.vel(rijen, letters)
	var van := maxi(0, -op.y)
	img.blend_rect(p.img, Rect2i(0, van, p.img.get_width(), p.img.get_height() - van), Vector2i(op.x, maxi(0, op.y)))

## Een hoop rots; zaad, maat.
static func brok(p := {}) -> Array:
	var v: Array = []
	var z: int = p.get("zaad", 1)
	var m: float = p.get("maat", 1.0)
	var rij: Array = p.get("rij", [Color("#B48E9A"), Color("#A07C8C"), Color("#8E6E84")])
	for i in int(p.get("n", 4)):
		var a := i * 2.4 + z
		var r := (3.4 + Ruis.punt(i, 1, z) * 3.4) * m
		Vorm.ell(v, cos(a) * 5.0 * m * minf(1.0, i), r * 0.35, sin(a) * 5.0 * m * minf(1.0, i), r, r * 0.95, r, rij[i % rij.size()], {"e": 2.7, "ymin": 0})
	return v
