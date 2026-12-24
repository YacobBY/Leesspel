# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de sneeuwtop. Wie hier woont breit alles wat het koud heeft een jas: de schoorsteen, de den, de sneeuwpop.
## `beeld` kiest het bewegingsplaatje. Wat in losse pixels getekend is staat onderaan.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Rijden := preload("res://voorwerpen/rijden.gd")

const S := [Color("#FFFDF8"), Color("#F6F8FD"), Color("#E9EEF9"), Color("#D9E1F2"), Color("#C4CFE8"), Color("#A9B7DA")]
const OOG := Color("#4A3F47")
const ROOD: Array = Palet.ROOD
## Wat Dot breide is paars met lila, ook de rand en de bol (de losse draad blijft rood). Nooit rood met wit: dat is een kerstmuts.
const PAARS: Array = Palet.LILA
const HOUT: Array = Palet.HOUT
const LICHT := Palet.LICHT

## Alleen voor het dak: in `zacht` worden deze twee een rustige schaduwkleur, anders krijgt het schuine dak strepen.
const DAK := [Color("#FEFCFA"), Color("#F5F7FB")]

# maten van de hut: halve breedte, hoogte van de nok, lengte
const HB := 20.0
const HH := 48
const HL := 32

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["vlokken"]

static func tabel() -> Dictionary:
	# van wat er zacht uit moet zien staat de vorm (voxels, voor schaduw en blok) apart: <naam>_vorm
	var uit := {"raam": raam, "muts": muts, "sleetje": sleetje, "wak": wak, "waslijn": waslijn, "berg": berg, "vlokken": vlokken, "wolmand": wolmand, "wolmand_vorm": mand}
	for q in {"hut": hut, "sneeuwden": sneeuwden, "sneeuwpop": sneeuwpop, "topbord": topbord}.keys():
		var f: Callable = {"hut": hut, "sneeuwden": sneeuwden, "sneeuwpop": sneeuwpop, "topbord": topbord}[q]
		uit[q + "_vorm"] = f
		uit[q] = func(p := {}): return zacht(f.call(p))
	return uit

# ------------------------------------------------------------------ hulpjes

## Plaatjes op elkaar, van achter naar voren: [[Plaat, dx, dy], ...].
static func op_elkaar(lagen: Array) -> Art.Plaat:
	var r := Rect2i()
	var eerst := true
	for l in lagen:
		var q: Art.Plaat = l[0]
		var k := Rect2i(q.dx + l[1], q.dy + l[2], q.img.get_width(), q.img.get_height())
		r = k if eerst else r.merge(k)
		eerst = false
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for l in lagen:
		var q: Art.Plaat = l[0]
		img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx + l[1], q.dy + l[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static var _zacht := {}

## Bakt voxels, en maakt daarna de sneeuw zachter: minder verschil tussen boven en opzij, en een blauwe in plaats van een grijze rand.
static func zacht(v: Array) -> Art.Plaat:
	var pl := Art.bak(v)
	if _zacht.is_empty():
		for i in 6:
			var c: int = Art.rgb((S.slice(0, 4) + DAK)[i])
			var boven := Art._licht(c, Art.P_TOP)
			var rand := Art._licht(boven, Art.P_RAND)
			var rechts := Art._donker(c, Art.P_RECHTS)
			var links := Art._donker(c, Art.P_LINKS)
			for q in [boven, rand, rechts]: _zacht[Art._donker(q, Art.P_OMLIJN)] = 0x929DC9
			_zacht[Art._donker(links, Art.P_OMLIJN)] = 0x808CBD
			if i < 4: _zacht[links] = Art._donker(c, Vector3(0.895, 0.895, 0.955))
			else:
				_zacht[links] = [0xD9DCF1, 0xE2E4F5][i - 4]
				_zacht[boven] = [0xE2E4F5, 0xE9EBF8][i - 4]
				_zacht[rand] = [0xE4E6F6, 0xECEEF9][i - 4]
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var k := pl.img.get_pixel(x, y)
			if k.a < 0.5: continue
			var c := Art.rgb(k)
			if _zacht.has(c):
				var n: int = _zacht[c]
				pl.img.set_pixel(x, y, Color8(n >> 16 & 255, n >> 8 & 255, n & 255))
	return pl

## Een lijn van `dik` pixels langs punten (in pixels vanaf het voetpunt), met een donkere rand.
static func lijn(punten: Array, dik: int, k: Color, rand: Color) -> Art.Plaat:
	var r := Rect2(punten[0], Vector2.ZERO)
	for q in punten: r = r.expand(q)
	var x0 := floori(r.position.x) - 2
	var y0 := floori(r.position.y) - 2
	var img := Image.create_empty(ceili(r.size.x) + dik + 5, ceili(r.size.y) + dik + 5, false, Image.FORMAT_RGBA8)
	for keer in 2:
		for i in punten.size() - 1:
			var n := maxi(1, ceili((punten[i] as Vector2).distance_to(punten[i + 1])))
			for j in n + 1:
				var q: Vector2i = Vector2i(((punten[i] as Vector2).lerp(punten[i + 1], float(j) / n)).round()) - Vector2i(x0, y0)
				img.fill_rect(Rect2i(q - Vector2i.ONE, Vector2i(dik + 2, dik + 2)) if keer == 0 else Rect2i(q, Vector2i(dik, dik)), rand if keer == 0 else k)
	return Art.Plaat.new(img, x0, y0)

## De halve breedte van de gevel op hoogte y.
static func half(y: float) -> float:
	return HB * (1.0 - y / HH)

# ------------------------------------------------------------------ de hut

## Een hut als een punt: het dak loopt tot in de sneeuw. Voetpunt: midden onder de gevel. De gevel kijkt naar +x.
static func hut(p := {}) -> Array:
	var v: Array = []
	var warm: bool = p.get("licht", true)
	# de gevel van staande planken
	for y in HH - 2:
		var b := half(y) - 0.4
		for z in range(-ceili(b), ceili(b) + 1):
			if absf(z) > b: continue
			var plank := floori((z + 60) / 4.0)
			var c: Color = HOUT[1 + Ruis.heel(plank, 1, 4) % 2]
			if posmod(z + 60, 4) == 0: c = HOUT[3]
			elif Ruis.punt(plank, y >> 2, 6) > 0.88: c = HOUT[2]
			if y < 2: c = Palet.STEEN[2 if (z + 40) % 5 else 3]
			v.append({"x": -1, "y": y, "z": z, "k": c})
	# een balk onder de zolder
	for z in range(-ceili(half(23)), ceili(half(23)) + 1): Vorm.bx(v, 0, 21, z, 1, 2, 1, HOUT[4])
	# het dak: planken, met een dikke laag sneeuw
	for y in range(0, HH + 1):
		var b := half(y)
		for x in range(-HL, 2):
			for s: int in [-1, 1]:
				for t in 2:
					var k: Color = HOUT[4 if posmod(y, 5) else 5]
					if x >= 0: k = HOUT[2] if posmod(y, 6) else HOUT[3]
					v.append({"x": x, "y": y, "z": roundi(s * (b + t)), "k": k})
				# de onderrand van de sneeuw golft
				var rand := 8.0 + 5.0 * Ruis.vlek(x + 40.0, 0.0, 7.0, 3 if s > 0 else 8) + 1.5 * sin(x * 0.9)
				if y < rand: continue
				var dik := 3 + int(Ruis.vlek(x + 50.0, y * 1.0, 9.0, 5) > 0.45) + int(y > rand + 3) - int(y < rand + 1)
				if x == 1: dik -= 1
				for t in range(2, 2 + dik):
					v.append({"x": x, "y": y, "z": roundi(s * (b + t)), "k": DAK[0 if Ruis.wolk(x * 1.0, y * 1.6 + x * 0.5, 13.0, 2) > 0.47 else 1]})
	# de nok: een dikke rol sneeuw
	for x in range(-HL, 3):
		var r := 3.6 + 0.9 * Ruis.vlek(x + 9.0, 4.0, 6.0, 3)
		Vorm.bx(v, x, HH - 1, -3, 1, 3, 7, S[0])
		Vorm.bx(v, x, HH + 2, -2, 1, 1 + int(r > 4.1), 5, S[0])
	# ijspegels aan de sneeuwrand
	for i in 9:
		var x := -HL + 2 + i * 3 + Ruis.heel(i, 5, 2) % 2
		var y := 9 + int(5.0 * Ruis.vlek(x + 40.0, 0.0, 7.0, 3) + 1.5 * sin(x * 0.9))
		var lang := 2 + Ruis.heel(i, 6, 2) % 4
		for j in lang: Vorm.bx(v, x, y - 1 - j, roundi(half(y) + 3), 1, 1, 1, Palet.WATER[0 if j < lang - 1 else 1])
	# sneeuw die tegen de voet van het dak ligt
	for x in range(-HL - 2, 3):
		var hoog := 2 + int(4.0 * Ruis.vlek(x + 70.0, 3.0, 11.0, 6)) - int(x > -1) * 2
		for y in hoog:
			for z in range(int(HB), int(HB) + 4 + int(1.5 * (hoog - y))): v.append({"x": x, "y": y, "z": z, "k": DAK[0]})      # DAK: zonder strepen op de helling
	# de deur: rond van boven, rood, met een hartje van licht
	for y in 22:
		for z in range(-6, 7):
			var rond := Vector2(z, maxf(0.0, y - 15.0)).length()
			if rond > 6.2: continue
			var c: Color = Palet.WITHOUT[1]
			var x := 0
			if rond < 5.2 and y < 20:
				x = 1
				c = ROOD[2 if posmod(z, 3) else 3]
				if [[13, 0], [14, -1], [14, 1], [15, -1], [15, 1], [15, -2], [15, 2], [14, 0], [16, -1], [16, 1], [16, -2], [16, 2], [15, 0], [14, -2], [14, 2]].has([y, z]) and not (y == 14 and absi(z) == 2): c = LICHT
				if y == 9 and z == 3: c = Palet.GEEL[2]
				if y == 10 and z == 3: c = Palet.GEEL[2]
			v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.bx(v, 1, 0, -7, 5, 1, 15, Palet.STEEN[1])
	# het ronde raam; `raam` legt er de spijlen en het grapje overheen
	for y in range(22, 39):
		for z in range(-9, 7):
			var d := Vector2(z + 1.0, y - 30.0).length()
			if d < 6.9: Vorm.bx(v, 0, y, z, 1, 1, 1, Palet.WITHOUT[1] if d > 5.6 else LICHT)
	for z in range(-5, 4): Vorm.bx(v, 1, 23, z, 1, 1, 1, S[0])
	return v

## Wat er op het ronde raam te zien is (vlak x = 0, 11 bij 11). 0 alleen de spijlen (het licht zit in de hut, zodat het 's avonds brandt),
## 1 beslagen, 2 .. 4 iemand tekent een gezicht, 5 het gezicht knipoogt, 6 en 7 weggeveegd: daar zit een schaap te breien.
static func raam(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var beslagen := ["...FFFFF...", ".FFFFFFFFF.", ".FFFfFFFFF.", "FFFFFFFFFFF", "FFFFFFFFFFF", "FfFFFFFFfFF", "FFFFFFFFFFF", "FFFFFfFFFFF", ".FFFFFFFFF.", ".FFFFFFFFF.", "...FFFFF..."]
	var g: Array = beslagen
	match k:
		0: g = [".....W.....", ".....W.....", ".....W.....", ".....W.....", ".....W.....", "WWWWWWWWWWW", ".....W.....", ".....W.....", ".....W.....", ".....W.....", ".....W....."]
		2: g = _over(beslagen, [[2, "..D"], [3, "...D"], [4, "...D"]])
		3: g = _over(beslagen, [[2, "...D...D"], [3, "...D...D"], [4, "...D...D"]])
		4: g = _over(beslagen, [[2, "...D...D"], [3, "...D...D"], [4, "...D...D"], [6, "..D.....D"], [7, "...D...D"], [8, "....DDD"]])
		5: g = _over(beslagen, [[2, "...D"], [3, "...D..DDD"], [4, "...D"], [6, "..D.....D"], [7, "...D...D"], [8, "....DDD"]])
		6: g = ["...FFFFF...", ".LLwwwwwLL.", ".LwwwwwwwL.", "LwwwwwwwwwL", "vvwvvvvvwvv", "LLvowvowvLL", "LLvoovoovLL", "LLvvvvvvvLL", ".LLvvnvvLL.", ".FFFvvvFFF.", "...FFFFF..."]
		7: g = ["...FFFFF...", ".LLwwwwwLL.", ".LwwwwwwwL.", "LwwwwwwwwwL", "vvwvvvvvwvv", "LLvvvvvvvLL", "LLvoovoovLL", "LLvvvvvvvLL", ".LLvvnvvLL.", ".FFrvvvyFF.", "...FFFFF..."]
	var kl := {"L": LICHT, "W": Palet.WITHOUT[0], "F": Color("#DCE0F2"), "f": Color("#F3F2F8"), "D": Color("#C98F52"), "v": Color("#E2B79A"), "w": Color("#FFFDF6"), "o": OOG, "n": Color("#B0776B"), "r": ROOD[2], "y": Palet.GEEL[2]}
	for r in g.size():
		for c in 11:
			var t: String = g[r][c]
			if t != ".": Vorm.bx(v, 0, 10 - r, 5 - c, 1, 1, 1, kl[t])
	return v

## Legt losse letters over een tekening: [[rij, "..D"], ...]; een punt laat staan wat er was.
static func _over(g: Array, erbij: Array) -> Array:
	var uit := g.duplicate()
	for q in erbij:
		var r: String = uit[q[0]]
		for i in (q[1] as String).length():
			if q[1][i] != ".": r = r.substr(0, i) + q[1][i] + r.substr(i + 1)
		uit[q[0]] = r
	return uit

## De schoorsteen met zijn gebreide muts. 0 .. 3 er kringelt rook onderuit; 4 en 5 de muts loopt vol, 6 .. 8 ploep met een hart van rook,
## 9 hij landt scheef.
static func muts(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var st: Array = []
	for y in range(-6, 12):
		for x in range(-3, 4):
			for z in range(-3, 4):
				if absi(x) < 3 and absi(z) < 3 and y < 11: continue
				var c: Color = Palet.STEEN[[1, 2, 2][Ruis.heel((x + z + 20) / 3 + y / 3, y / 3, 3) % 3]]
				if posmod(y, 3) == 0: c = Palet.STEEN[3]
				st.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.ell(st, 0.5, -4, 3.5, 5.2, 2.6, 3.6, DAK[0], {"e": 2.2, "ymin": -6})
	Vorm.bx(st, -4, 11, -4, 9, 2, 9, Palet.STEEN[1])
	Vorm.bx(st, -2, 13, -2, 5, 1, 5, Palet.STEEN[4])
	var m: Array = []
	var y0: int = [13, 13, 14, 13, 13, 13, 25, 32, 24, 13][k]
	_muts(m, y0, [1.0, 1.0, 1.0, 1.0, 1.2, 1.5, 1.1, 1.0, 1.0, 1.0][k], 2 if k == 9 else 0)
	var lagen: Array = [[zacht(st), 0, 0]]
	# [x, y, straal]
	var achter: Array = {6: [[0, -40, 6.0]], 7: [[0, -34, 4.0]]}.get(k, [])
	var voor: Array = {1: [[11, -26, 2.2]], 2: [[14, -31, 3.4], [10, -25, 2.0]], 3: [[18, -38, 2.8], [14, -30, 1.8]], 4: [[-12, -25, 2.6], [12, -25, 2.6]],
		5: [[-17, -26, 3.0], [17, -26, 3.0], [0, -20, 2.4]], 6: [[-8, -34, 4.6], [8, -35, 5.0], [0, -32, 5.4]], 7: [[-5, -30, 2.6], [5, -31, 3.0]], 9: [[-13, -24, 2.6], [13, -25, 3.2]]}.get(k, [])
	for q in achter: lagen.append([_wolkje(q[2]), q[0], q[1]])
	if k == 7: lagen.append([Teken.vel(HART, HART_KL), 0, -40])
	lagen.append([zacht(m), 0, 0])
	for q in voor: lagen.append([_wolkje(q[2]), q[0], q[1]])
	if k == 8: lagen.append([Teken.vel(HART, HART_KL), 25, -62])
	if k == 9: lagen.append([Teken.vel(HARTJE, HART_KL), 32, -78])
	return op_elkaar(lagen)

## Een gebreide muts: een geribde rand, banen en een pluim. `bol` rekt hem op.
static func _muts(v: Array, y0: int, bol := 1.0, scheef := 0) -> void:
	var r := 5.9 * bol
	for y in 3:
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > 6.3 + (bol - 1.0) * 2.0 or d < 4.0: continue
				v.append({"x": x + (scheef * y) / 3, "y": y0 + y, "z": z, "k": PAARS[2 if posmod(x + z, 3) else 3]})
	var hoog := int(9 * bol)
	for y in range(0, hoog + 1):
		var t := float(y) / hoog
		var s := r * sqrt(maxf(0.0, 1.0 - t * t * 0.96))
		for x in range(-ceili(s), ceili(s) + 1):
			for z in range(-ceili(s), ceili(s) + 1):
				var d := Vector2(x, z).length()
				if d > s + 0.2 or (d < s - 3.0 and y < hoog - 1): continue
				var c: Color = PAARS[4 if (x + z + y) % 2 else 3]
				if posmod(int(y / bol), 6) in [2, 3]: c = PAARS[1 if (x + z + y) % 2 else 2]
				v.append({"x": x + scheef * (3 + y) / 3, "y": y0 + 3 + y, "z": z, "k": c})
	Vorm.ell(v, scheef * (hoog + 5) / 3.0, y0 + 5 + hoog, 0, 2.7, 2.5, 2.7, PAARS[2], {"e": 2.2})

static func _wolkje(r: float) -> Art.Plaat:
	var n := ceili(r) + 2
	var img := Image.create_empty(n * 2 + 1, n * 2 + 1, false, Image.FORMAT_RGBA8)
	for y in range(-n, n + 1):
		for x in range(-n, n + 1):
			var d := Vector2(x, y).length()
			if d > r + 1.0: continue
			img.set_pixel(x + n, y + n, HART_KL["f"] if d > r + 0.2 else (HART_KL["w"] if x - y > -r * 0.3 else HART_KL["g"]))
	return Art.Plaat.new(img, -n, -n)

const HART_KL := {"f": Color("#A9AED6"), "w": Color("#FFFFFF"), "g": Color("#DCDDF1")}
const HART := ["...ffff....ffff...", ".ffwwwwf..fwwwwff.", "fgwwwwwwffwwwwwwwf", "fgwwwwwwwwwwwwwwwf", "fgwwwwwwwwwwwwwwwf", "fgwwwwwwwwwwwwwwwf", ".fgwwwwwwwwwwwwwf.", "..fgwwwwwwwwwwwf..", "...fgwwwwwwwwwf...", "....fgwwwwwwwf....", ".....fgwwwwwf.....", "......fggwwf......", ".......fggf.......", "........ff........"]
const HARTJE := [".fff..fff.", "fgwwffwwwf", "fgwwwwwwwf", ".fgwwwwwf.", "..fgwwwf..", "...fgwf...", "....ff...."]

# ------------------------------------------------------------------ bomen

## Een den met een dikke laag sneeuw op elke krans. maat, zaad; sjaal = true en beeld 0 .. 3: de punten van de sjaal waaien.
static func sneeuwden(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	Vorm.cil(v, 0, 0, 0, 2.6 * m, int(11 * m), HOUT[5])
	var lagen := 5
	for i in lagen:
		var t := float(i) / lagen
		var r := lerpf(14.0, 5.6, t) * m
		var y0 := (7.0 + 9.4 * i) * m
		var hoog := int((14 if i < lagen - 1 else 16) * m)
		for j in hoog:
			var f := float(j) / hoog
			var s := r * (1.0 - f)
			for x in range(-ceili(s) - 1, ceili(s) + 2):
				for z in range(-ceili(s) - 1, ceili(s) + 2):
					var d := Vector2(x, z).length()
					var hoek := atan2(z, x)
					# de takken hangen in tongen; de sneeuw ligt erbovenop, dik en rond
					var golf := absf(sin(hoek * 3.5 + i * 1.3 + zaad))
					var sneeuw := f > 0.16 + 0.16 * golf and (f < 0.86 or i == lagen - 1)
					if i == lagen - 1 and f > 0.40 + 0.12 * (1.0 - golf) and f < 0.56 + 0.06 * golf: sneeuw = false
					if d > s - 1.6 * m * golf * (1.0 - f) + (1.1 if sneeuw else 0.5) or (d < s - 4.5 and j > 0): continue
					var c: Color = S[0]
					if not sneeuw:
						var rr := Ruis.punt(x >> 1, (z >> 1) + j * 17, zaad + i)
						c = Palet.tint(Palet.NAALD, clampf(0.50 + 0.30 * (1.0 - f) - x * 0.012 / m + z * 0.012 / m + (rr - 0.5) * 0.24, 0.2, 0.95))
					elif Ruis.vlek(x + z * 1.0, y0 + j * 1.5, 7.0, zaad) > 0.66: c = S[1]
					v.append({"x": x, "y": int(y0) + j, "z": z, "k": c})
	if p.get("sjaal", false): _sjaal(v, m, int(p.get("beeld", 0)))
	return v

static func _streep(n: int) -> Color:
	return [PAARS[4], PAARS[4], PAARS[3], PAARS[4], PAARS[1], PAARS[2], PAARS[1]][posmod(n, 7)]

const KNOOP := Vector2i(6, 12)

## Een brede band om de boom, en twee einden die aan de voorkant hangen en waaien.
static func _sjaal(v: Array, m: float, beeld: int) -> void:
	var y0 := int(20 * m)
	for y in 7:
		var r: float = (10.6 + [0.0, 0.7, 1.0, 1.0, 1.0, 0.7, 0.0][y]) * m
		for x in range(-14, 15):
			for z in range(-14, 15):
				var d := Vector2(x, z).length()
				if d > r + 0.2 or d < 5.0 * m: continue
				v.append({"x": x, "y": y0 + y, "z": z, "k": _streep(int((atan2(z, x) + PI) * 5.6))})
	for e in 2:
		var lang := 17 if e == 0 else 11
		for j in lang:
			var t := float(j) / lang
			# opzij op het scherm is (1, -1)
			var opzij: float = -1.0 - e * 4.0 - t * t * [1.0, 2.6, 3.4, 2.0][beeld] - sin(t * 5.0 - beeld * TAU / 4.0) * 1.0 * t
			for q in 7:
				var u := opzij + q * 0.5
				var a := floori(u)
				var half_ := int(u - a >= 0.5)
				Vorm.bx(v, KNOOP.x + a + half_, y0 + 2 - j, KNOOP.y - a, 1, 1, 1, _streep(j + e * 3) if j < lang - 1 or q % 2 else PAARS[3])
	# de knoop
	Vorm.ell(v, KNOOP.x, y0 + 3, KNOOP.y, 2.6, 2.8, 2.6, PAARS[4], {"e": 2.4})

# ------------------------------------------------------------------ de sneeuwpop

## 0 staat, 1 haalt adem, 2 hatsjie (de neus vliegt weg), 3 scheel zonder neus, 4 neus terug maar scheef; 5 .. 7 hij heeft benen!
static func sneeuwpop(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var op := 7 if k >= 5 else 0
	var hx: float = [0.0, -1.5, 2.0, 0.0, 0.0, 0.0, 0.0, 0.0][k]
	var hy: float = [0.0, 0.6, -1.0, 0.0, 0.0, 0.0, 0.0, 0.0][k] + op
	var wieg: float = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.6, -1.6][k]
	if op:
		for s: int in [-1, 1]:
			var til := 3 if (k == 6 and s > 0) or (k == 7 and s < 0) else 0
			for y in range(til, 9): Vorm.cil(v, 0, y, s * 4, 2.0, 1, PAARS[4] if (y / 2) % 2 else PAARS[1])
			Vorm.bx(v, 0, til, s * 4 - 2, 5, 3, 5, PAARS[4])
			Vorm.bx(v, 5, til, s * 4 - 2, 2, 2, 5, PAARS[2])
	var sn := v.size()
	Vorm.ell(v, 0, 6.4 + op, wieg * 0.3, 8.6, 7.2, 8.6, S[0], {"e": 2.3, "ymin": op})
	Vorm.ell(v, 0, 16.0 + op, wieg * 0.7, 6.5, 5.6, 6.5, S[0], {"e": 2.3})
	Vorm.ell(v, hx, 25.6 + hy, wieg, 5.9, 5.4, 5.9, S[0], {"e": 2.5})
	for i in range(sn, v.size()):
		if v[i]["y"] < 2 + op: v[i]["k"] = S[2]
		elif v[i]["y"] < 5 + op or (v[i]["y"] > 10 + op and v[i]["y"] < 13 + op): v[i]["k"] = S[1]
	var w := roundi(wieg)
	var h := 26 + roundi(hy)
	# ogen
	for z: int in [-3, 2] if k != 3 else [-1, 1]:
		if k in [1, 2]:
			for zz in 2: Vorm.oog(v, h + 1, z + w + zz, 1, OOG, sn)
		else: Vorm.oog(v, h + 1, z + w, 2, OOG, sn)
	# mond
	if k in [1, 2, 3]:
		for z in ([-1, 0] if k != 2 else [-2, -1, 0, 1]): Vorm.oog(v, h - 3, w + z, 1 if k == 3 else 2, ROOD[4], sn)
	else:
		for q in [[-4, -2], [-3, -3], [-2, -3], [-1, -3], [0, -3], [1, -3], [2, -3], [3, -2]]: Vorm.oog(v, h + q[1], w + q[0], 1, OOG, sn)
	# neus: een wortel
	var scheef := k in [1, 4]
	if not k in [2, 3]:
		for i in 6: Vorm.bx(v, 5 + i + int(hx), h - 1 + (i / 2 if scheef else 0), w - 1 + int(i > 3), 1, 2 if i < 4 else 1, 2 if i < 4 else 1, Palet.HERFST[2 if i % 2 else 3])
	elif k == 2:
		for i in 6: Vorm.bx(v, 17 + i, h + 1 + i / 3, w + 1, 1, 2 if i < 4 else 1, 2 if i < 4 else 1, Palet.HERFST[2 if i % 2 else 3])
		for q in [[11, -3, 2], [13, 0, -2], [14, -5, 0], [12, 3, 1], [16, -2, 3], [15, 4, -1]]: Vorm.bx(v, q[0], h + q[1], q[2], 1, 1, 1, S[0])
	# oorwarmers
	for i in 15:
		var a := PI * i / 14.0
		Vorm.bx(v, roundi(hx), roundi(h + sin(a) * 6.2), roundi(cos(a) * 6.4) + w, 2, 1, 1, Palet.MINT[3])
	for s: int in [-1, 1]: Vorm.ell(v, hx, h, s * 6.4 + w, 2.6, 2.8, 1.6, Palet.MINT[2 if s > 0 else 1], {"e": 2.4})
	# sjaal
	for y in 3:
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d < 6.6 and d > 4.0: v.append({"x": x, "y": 19 + op + y, "z": z + w, "k": Palet.GEEL[2] if posmod(int((atan2(z, x) + PI) * 3.6), 3) else Palet.WITHOUT[0]})
	for j in 8: Vorm.bx(v, 5, 18 + op - j, 3 + w, 2, 1, 4, Palet.GEEL[2] if j % 4 < 2 else Palet.WITHOUT[0])
	# knopen
	for y in [16, 12]: Vorm.oog(v, y + op, w - 1, 2, HOUT[5], sn)
	# armen van takjes
	var a1: float = [0.0, 1.0, -4.0, 2.0, 5.0, 3.0, 6.0, -2.0][k]
	var a2: float = [0.0, 1.0, -4.0, 2.0, 0.0, 3.0, -2.0, 6.0][k]
	Vorm.tak(v, Vector3(0, 16 + op, 5 + w), Vector3(3, 20 + op + a1, 13 + w), 0.0, HOUT[5])
	Vorm.tak(v, Vector3(2, 19 + op + a1 * 0.7, 10 + w), Vector3(4, 17 + op + a1, 14 + w), 0.0, HOUT[5])
	# aan de andere arm een want; de tweede van het paar hangt aan de waslijn
	Vorm.tak(v, Vector3(0, 14 + op, -5 + w), Vector3(0, 8 + op + a2, -12 + w), 0.0, HOUT[5])
	Vorm.ell(v, 0, 8 + op + a2, -14 + w, 1.9, 2.4, 2.2, Palet.GEEL[2], {"e": 2.4})
	Vorm.bx(v, 1, 9 + op + a2, -12 + w, 2, 2, 1, Palet.GEEL[2])
	return v

# ------------------------------------------------------------------ de slee

## 0 leeg, 1 een hoop sneeuw met oren en ogen, 2 de haas schudt zich uit, 3 de haas juicht.
static func sleetje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v := Rijden.slee({"rij": Palet.MINT})
	# een gebreid kussen
	for x in range(-9, 6):
		for z in range(-5, 6): Vorm.bx(v, x, 6, z, 1, 2, 1, PAARS[4] if posmod(x, 5) < 3 else PAARS[1])
	if k > 0:
		var vacht := [Color("#D9B48F"), Color("#C49A74"), Color("#A87F5F")]
		if k == 1:
			Vorm.ell(v, -2, 9, 0, 7.5, 9.0, 6.0, S[1], {"e": 2.3, "ymin": 8})
			for i in range(v.size()):
				if v[i]["k"] == S[1] and Ruis.punt(v[i]["x"] >> 1, v[i]["y"] >> 1, 3) > 0.5: v[i]["k"] = S[0]
			Vorm.oog(v, 13, -2, 2, OOG)
			Vorm.oog(v, 13, 2, 2, OOG)
			for s: int in [-1, 1]:
				Vorm.bx(v, -3, 17, s * 3 - 1, 2, 8, 2, vacht[1])
				Vorm.bx(v, -3, 23, s * 3 - 1, 2, 3, 2, S[0])
		else:
			var hy := 2 if k == 3 else 0
			Vorm.ell(v, -3, 12, 0, 4.6, 5.0, 4.0, vacht[1], {"e": 2.3, "ymin": 8})
			Vorm.verf(v, 0, 3, 9, 16, -2, 2, Palet.WITHOUT[1])
			var n := v.size()
			Vorm.ell(v, -1.5, 20 + hy, 0, 4.4, 4.0, 4.2, vacht[0], {"e": 2.4})
			Vorm.ell(v, 1.8, 18.6 + hy, 0, 2.2, 1.8, 2.4, Palet.WITHOUT[0], {"e": 2.4})
			Vorm.oog(v, 21 + hy, -2, 2, OOG, n)
			Vorm.oog(v, 21 + hy, 2, 2, OOG, n)
			Vorm.oog(v, 20 + hy, 0, 1, Palet.ROZE[3], n)
			for s: int in [-1, 1]:
				if k == 3: Vorm.tak(v, Vector3(-2, 24, s * 2), Vector3(-4, 34, s * 4), 0.8, vacht[1])
				else: Vorm.tak(v, Vector3(-2, 22, s * 2), Vector3(-5, 29, s * 6), 0.8, vacht[1])
				if k == 3: Vorm.tak(v, Vector3(-1, 14, s * 4), Vector3(3, 21, s * 8), 0.7, vacht[1])
				else: Vorm.tak(v, Vector3(0, 13, s * 3), Vector3(5, 12, s * 3), 0.7, vacht[2])
			if k == 2: for q in [[-8, 28, 6], [4, 30, -6], [6, 25, 7], [-6, 24, -9], [8, 20, -7], [-9, 18, 9], [2, 33, 2]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, S[0])
	# de schaduw zit in het plaatje, zodat hij meeglijdt
	var sch := Image.create_empty(96, 50, false, Image.FORMAT_RGBA8)
	for x in range(-13, 15):
		for z in range(-5, 9):
			var q := Art.scherm(x - 1, z + 1)
			for a in 4:
				for b in 2: sch.set_pixelv(Vector2i(int(q.x) + 46 + a, int(q.y) + 22 + b), S[4])
	return op_elkaar([[Art.Plaat.new(sch, -46, -22), 0, 0], [zacht(v), 0, 0]])

# ------------------------------------------------------------------ het gat in het ijs

## De sok met een vis erin; het is de sok die aan de waslijn ontbreekt.
const VISSOK := [
	"......nnnnnnnn..........", "....nnbbbbbbbbnn........", "...nbbbbbbbbbbbbn.......", "..nbbwwwbbbbwwwbbn......", "..nbwwwwwbbwwwwwbn......", "..nbwweewbbweewwbn......",
	"..nbwweewbbweewwbn......", "..nabwwwbbbbwwwban......", "..naabbbmmmmbbbaan......", "..nnaabbbbbbbbaann......",
	".nwwwwwwwwwwwwwwwwn.....", "nwWwWwWwWwWwWwWwWwWn....", "nwWwWwWwWwWwWwWwWwWn....", ".nnnnnnnnnnnnnnnnnn.....",
	"..nrrrrrrrrrrrrrrn......", "..nrrrrrrrrrrrrrrn......", "..nwwwwwwwwwwwwwwn......", "..nwwwwwwwwwwwwwwn......", "..nrrrrrrrrrrrrrrnnn....", "..nrrrrrrrrrrrrrrrrrnn..",
	"..nwwwwwwwwwwwwwwwwwwwn.", "..nwwwwwwwwwwwwwwwwwwwn.", "..nRrrrrrrrrrrrrrrrrrrn.", "...nRRRrrrrrrrrrrrrrRn..", "....nnnnnnnnnnnnnnnnn..."]

## Een hengel boven een rond gat. 0 rust, 1 de dobber gaat onder, 2 de hengel buigt, 3 een sok, 4 er zit een vis in, 5 de vis moppert, 6 plons.
static func wak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := Vector2(x, z).length() + (Ruis.punt(x, z, 4) - 0.5) * 0.7
			if d < 6.4: v.append({"x": x, "y": -2, "z": z, "k": Palet.WATER[5 if d < 5.0 else 4]})
			elif d < 8.2: v.append({"x": x, "y": -1, "z": z, "k": S[0] if (x + z) % 3 else S[1]})
	for q in [[6, -4], [-3, 6], [-6, 2]]: Vorm.bx(v, q[0], 0, q[1], 2, 1, 2, S[0])
	# een hoop sneeuw met de hengel erin
	Vorm.ell(v, -15, 0, -3, 4.6, 3.8, 4.6, S[0], {"e": 2.2, "ymin": 0})
	var lagen: Array = [[zacht(v), 0, 0]]
	var buig: float = [0.0, 4.0, 14.0, -2.0, -2.0, -2.0, 2.0][k]
	var voet := Art.scherm(-15, -3, 4)
	var tip := Vector2(0, -49 + buig)
	var hengel: Array = []
	for i in 13:
		var t := i / 12.0
		hengel.append(voet.lerp(tip, t) + Vector2(-5.0, -9.0 - buig * 0.35) * sin(t * PI) * (0.6 + 0.4 * t))
	lagen.append([lijn(hengel, 2, HOUT[2], HOUT[5]), 0, 0])
	lagen.append([lijn([voet + Vector2(0, 0), voet + (Vector2(hengel[2]) - voet)], 3, ROOD[2], ROOD[4]), 0, 0])
	# het snoer
	var onder: int = {0: -3, 1: 0, 2: 0, 3: -15, 6: 0}.get(k, -27)
	var snoer := Image.create_empty(1, maxi(1, onder - int(tip.y) - 2), false, Image.FORMAT_RGBA8)
	snoer.fill(Color("#8E86AC"))
	lagen.append([Art.Plaat.new(snoer, 1, int(tip.y) + 2), 0, 0])
	if k == 0: lagen.append([Teken.vel([".nn.", "nrrn", "nrrn", "nwwn", ".ww."], {"n": ROOD[4]}, -1, -5), 0, 0])
	if k == 1: lagen.append([Teken.vel([".nn.", "nrrn", "cccc"], {"n": ROOD[4]}, -1, -1), 0, 0])
	if k in [3, 4, 5]:
		var sok: Array = VISSOK.duplicate()
		if k == 5:
			for q in [[2, "..nbeebbbbbbbbeebn......"], [3, "..nbbeeebbbbeeebbn......"], [7, "..nabwwbmmmmbwwban......"], [8, "..naabbmmmmmmbbaan......"], [9, "..nnaabmmmmmmbaann......"]]: sok[q[0]] = q[1]
		for i in range(10, sok.size()): sok[i] = (sok[i] as String).replace("w", "q").replace("W", "Q")      # de sok is lila, de ogen van de vis blijven wit
		if k == 3: sok = sok.slice(10)
		lagen.append([Teken.vel(sok, {"n": Color("#54487A"), "r": PAARS[4], "R": PAARS[5], "q": PAARS[1], "Q": PAARS[2], "a": Palet.HERFST[1], "b": Palet.HERFST[2], "e": OOG, "m": Palet.ROOD[4]}, -9, -2 - sok.size()), 1, 0])
	if k in [2, 6]: lagen.append([Teken.vel(["...w......w...", ".w..w....w..w.", "w....w..w....w", "..w..wccw..w..", ".cc..c..c..cc."], {}, -6, -6), 1, 0])
	return op_elkaar(lagen)

# ------------------------------------------------------------------ de waslijn (in pixels)

const SOK := ["nnnnnnnnnn....", "nwWwWwWwWn....", "nwWwWwWwWn....", "nrrrrrrrrn....", "nrrrrrrrrn....", "nwwwwwwwwn....", "nwwwwwwwwn....", "nrrrrrrrrn....", "nrrrrrrrrnnn..", "nwwwwwwwwwwwn.", "nwwwwwwwwwwwwn", "nrrrrrrrrrrrrn", ".nrrrrrrrrrrn.", "..nnnnnnnnnn..", "..c..c...c...."]
const WANT := ["..nnnnnnnn....", "..nwWwWwWn....", "..nwWwWwWn....", "..nyyyyyyn.nn.", ".nyyyyyyyynyyn", ".nyyllyyyyyyyn", ".nylyylyyyyyn.", ".nyyllyyyynn..", ".nyyyyyyyyn...", ".nYyyyyyyyn...", "..nYyyyyyn....", "...nnnnnn.....", "....c..c......"]

## De lange broek: elke pijp is een baan met een eigen hoek (graden, 0 = recht naar beneden).
static func _broek(links: float, rechts: float) -> Art.Plaat:
	const B := 60
	const H := 40
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var m: Array = Palet.MINT
	for y in H:
		for x in B:
			var k = null
			if y < 8 and absi(x - 30) <= 10: k = m[2]
			for s: int in [-1, 1]:
				var hoek := deg_to_rad(links if s < 0 else rechts)
				var as_ := Vector2(sin(hoek), cos(hoek))
				var q := Vector2(x - 30 - s * 6, y - 5)
				var t := q.dot(as_)
				var d := q.dot(Vector2(as_.y, -as_.x))
				if t < 0.0 or t > 20.0 or absf(d) > 4.0: continue
				k = m[2] if d > -2.0 else m[3]
				if t > 17.0: k = Palet.WITHOUT[1 if int(d + 9) % 2 else 0]
				elif posmod(int(t), 6) == 3 and posmod(int(d + 9 + int(t / 6.0) * 2), 5) == 1: k = m[0]
			if y < 3 and absi(x - 30) <= 10: k = Palet.WITHOUT[1 if x % 2 else 0]
			if k != null: img.set_pixel(x, y + 1, k)
	var rand := img.duplicate() as Image
	for y in H:
		for x in B:
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < B and q.y < H and img.get_pixelv(q).a > 0.5: rand.set_pixel(x, y, m[5])
	return Art.Plaat.new(rand, -30, 0)

## De was hangt stijf bevroren te wiegen. 0 .. 3 wiegen; 4 .. 6 de lange broek danst: links hoog, rechts hoog, benen wijd.
## Voetpunt: linksonder; de lijn loopt van het dak van de hut naar de den.
static func waslijn(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const B := 110
	const H := 60
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var y_op := func(x: float) -> int: return 2 + roundi((1.0 - pow(x / B * 2.0 - 1.0, 2.0)) * (4.0 if k == 6 else 7.0)) + int(x / 13.0)
	for x in range(0, B - 3): img.set_pixel(x, y_op.call(x), Color("#8E86AC"))
	var schuin: int = [0, 1, 0, -1, -1, 1, 0][k]
	for s in [[Teken.vel(SOK, {"n": Color("#54487A"), "w": PAARS[1], "W": PAARS[2], "r": PAARS[4], "R": PAARS[5]}, 0, 0), 14, schuin, [2, 7]], [Teken.vel(WANT, {"n": Color("#96693F")}, 0, 0), 84, -schuin, [4, 8]]]:
		var pl: Art.Plaat = s[0]
		var yy: int = y_op.call(s[1] + 6.0) - (2 if k == 6 else 0)
		for y in pl.img.get_height():
			for x in pl.img.get_width():
				var c := pl.img.get_pixel(x, y)
				if c.a > 0.5: img.set_pixel(s[1] + x + int(s[2] * y / 6.0), yy + y, c)
		for kx in s[3]: for y in 4: img.set_pixel(s[1] + kx, maxi(0, yy - 2 + y), HOUT[1 if y < 3 else 3])
	var br := _broek([0.0, 7.0, 0.0, -7.0, -78.0, 12.0, -48.0][k], [0.0, 7.0, 0.0, -7.0, -12.0, 78.0, 48.0][k])
	var by: int = y_op.call(52.0)
	img.blend_rect(br.img, Rect2i(Vector2i.ZERO, br.img.get_size()), Vector2i(52 + br.dx, by))
	for kx in [44, 59]: for y in 4: img.set_pixel(kx, by - 1 + y, HOUT[1 if y < 3 else 3])
	return Art.Plaat.new(img, 0, -H)

# ------------------------------------------------------------------ de slapende berg: alleen zijn gezicht

## 0 slaapt, 1 een oog open, 2 twee ogen open, 3 kijkt opzij, 4 gaapt.
static func berg(p := {}) -> Art.Plaat:
	var kl := {"d": Color("#8574AE"), "w": Color("#FFFDF6"), "o": Color("#5B4A78"), "r": Color("#EBB4CB"), "t": Color("#E58FA8"), "m": Color("#6B5890")}
	var g: Array = [
		["", "", "", "", "d.....d......d.....d", ".d...d........d...d.", "..ddd..........ddd..", "", "", ".rrr............rrr.", ".rrr.....dd.....rrr.", "", ""],
		["", "", "..............ddddd.", ".............dwwwwwd", "d.....d......dwwoowd", ".d...d.......dwwoowd", "..ddd.........ddddd.", "", "", ".rrr............rrr.", ".rrr.....dd.....rrr.", "", ""],
		["", "", ".ddddd........ddddd.", "dwwwwwd......dwwwwwd", "dwwoowd......dwwoowd", "dwwoowd......dwwoowd", ".ddddd........ddddd.", "", "", ".rrr.....dd.....rrr.", ".rrr....d..d....rrr.", ".........dd.........", ""],
		["", "", ".ddddd........ddddd.", "dwwwwwd......dwwwwwd", "doowwwd......doowwwd", "doowwwd......doowwwd", ".ddddd........ddddd.", "", "", ".rrr............rrr.", ".rrr....dddd....rrr.", "", ""],
		["", "", "", "", ".d...d........d...d.", "..d.d..........d.d..", ".d...d........d...d.", "........dddd........", ".rrr...dmmmmd...rrr.", ".rrr..dmmmmmmd..rrr.", "......dmmttmmd......", ".......dttttd.......", "........dddd........"]][int(p.get("beeld", 0))]
	return Teken.vel(g, kl, -10, -6)

# ------------------------------------------------------------------ klein spul

## Dwarrelende vlokken in een baan van 64 x 160 pixels. 8 beeldjes: na 8 stappen valt elke vlok op de plek van de volgende.
static func vlokken(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var zaad: int = p.get("zaad", 1)
	const PER := 40
	const H := 160
	var wit := Color("#FFFFFF")
	var blauw := Color("#C9D3EC")
	var img := Image.create_empty(64, H, false, Image.FORMAT_RGBA8)
	for i in 5:
		var soort := Ruis.heel(i, 1, zaad) % 3
		for n in range(-1, H / PER + 1):
			var y := n * PER + Ruis.heel(i, 2, zaad) % PER + k * PER / 8
			var x := 7 + i * 11 + Ruis.heel(i, 3, zaad) % 6 + roundi(sin(y * TAU / PER + i) * 3.0)
			if y < 3 or y >= H - 4: continue
			var klein := y < 12 or y > H - 16
			if soort == 0 and not klein:
				for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]: img.set_pixel(x + d.x, y + d.y, wit)
				img.set_pixel(x + 1, y + 1, blauw)
				img.set_pixel(x - 1, y + 1, blauw)
			elif soort == 1 and not klein:
				img.fill_rect(Rect2i(x, y, 2, 2), wit)
				img.fill_rect(Rect2i(x, y + 2, 2, 1), blauw)
			else:
				img.set_pixel(x, y, wit)
				img.set_pixel(x, y + 1, blauw)
	return Art.Plaat.new(img, -32, -H)

## Een mand vol bollen wol, met breinaalden erin.
static func wolmand(p := {}) -> Art.Plaat:
	var lagen := [[Art.bak(mand(p)), 0, 0]]
	for q in [[Vector2(-7, -34), Vector2(9, -19)], [Vector2(10, -35), Vector2(-3, -19)]]:
		lagen.push_front([lijn([q[0], q[1]], 1, HOUT[0], HOUT[4]), 0, 0])
		lagen.push_front([Teken.vel([".nnn.", "nrrrn", "nrrrn", ".nnn."], {"n": ROOD[4]}, -2, -2), int(q[0].x), int(q[0].y)])
	return op_elkaar(lagen)

static func mand(_p := {}) -> Array:
	var v: Array = []
	for y in 6:
		var r := 5.2 + y * 0.22
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r + 0.2 or (d < r - 1.4 and y > 0): continue
				v.append({"x": x, "y": y, "z": z, "k": HOUT[1 if posmod(int((atan2(z, x) + PI) * 4.0) + y, 2) else 3] if y < 5 else HOUT[2]})
	for q in [[-2, -2, 3.3, ROOD], [2.2, 1.4, 3.2, Palet.GEEL], [-1.8, 2.8, 2.9, Palet.MINT]]:
		var n := v.size()
		Vorm.ell(v, q[0], 6.6, q[1], q[2], q[2], q[2], q[3][2], {"e": 2.1, "ymin": 5})
		for i in range(n, v.size()):
			if posmod(v[i]["x"] + v[i]["y"] - v[i]["z"], 4) == 0: v[i]["k"] = q[3][3]
			elif posmod(v[i]["x"] + v[i]["y"] - v[i]["z"], 4) == 2: v[i]["k"] = q[3][1]
	return v

## Het bord bij het pad: een berg met zijn ogen dicht. Wie goed kijkt, kijkt daarna nog eens naar de echte berg.
static func topbord(_p := {}) -> Array:
	var v: Array = []
	var plaat := ["bbbbbbbbbbbbbbbb", "bbbbbbwwwbbbbbbb", "bbbbbwwwwwbbbbbb", "bbbbwwwwwwwbbbbb", "bbblwwwlwwwlbbbb", "bbllllllllllllbb", "blldddlllldddllb", "llllllllllllllll", "llllllddllllllll", "llllllllllllllll"]
	for x in [-6, 5]: Vorm.bx(v, x, 0, -1, 2, 9, 2, HOUT[5])
	Vorm.ell(v, -5, 0, 0, 3.6, 2.0, 3.0, S[0], {"e": 2.2, "ymin": 0})
	Vorm.ell(v, 6, 0, 0, 3.6, 2.4, 3.0, S[0], {"e": 2.2, "ymin": 0})
	Vorm.bx(v, -9, 7, 0, 18, 13, 2, HOUT[2])
	Vorm.verf(v, -9, 8, 7, 7, 0, 2, HOUT[4])
	Vorm.verf(v, -9, -9, 7, 20, 0, 2, HOUT[3])
	Vorm.verf(v, 8, 8, 7, 20, 0, 2, HOUT[3])
	var kl := {"w": S[0], "l": Palet.LILA[2], "d": Color("#4F4172"), "b": Palet.BLAUW[0]}
	for r in plaat.size():
		for x in 16:
			var c: String = plaat[r][x]
			if c != ".": Vorm.verf(v, x - 8, x - 8, 18 - r, 18 - r, 1, 1, kl[c])
	for x in range(-10, 10):
		var hoog := 2 + int(1.6 * sin((x + 10) * PI / 19.0)) + int(Ruis.punt(x >> 1, 2, 3) > 0.6)
		Vorm.bx(v, x, 20, -1, 1, hoog, 4, S[0])
	for q in [[-7, 19], [-6, 19], [-5, 19], [-6, 18], [3, 19], [4, 19]]: Vorm.bx(v, q[0], q[1], 2, 1, 1, 1, S[0])
	return v
