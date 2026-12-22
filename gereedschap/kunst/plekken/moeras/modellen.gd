# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het moeras. Het hutje op palen is een theepot met een muts op, en het moeras is dus groene thee:
## vandaar het reuzenzakje, het kopje dat als bootje dient en de damp boven het water. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")

const OOG := Color("#4A3F47")
const WIT := Color("#FFFDF6")
const DONKER := Color("#5A4742")        # een open deur: warm bruin, geen zwart
const STRAAL := [Color("#EEF2B4"), Color("#DDE796"), Color("#C6D681")]      # thee die uit de tuit loopt
const MUTS := [Color("#FBD673"), Color("#F6CD69"), Color("#E3B057")]

const WATER_Y := -3

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["koor", "reiger", "dwaallicht", "stoom", "mist"]

static func tabel() -> Dictionary:
	return {"theehut": theehut, "zakje": zakje, "kopboot": kopboot, "kopje": kopje, "wilg_dichtbij": wilg_dichtbij, "rietpol": rietpol, "koor": koor, "reiger": reiger, "dwaallicht": dwaallicht,
		"koord": koord, "knuppels": knuppels, "kromtak": kromtak, "stoom": stoom, "mist": mist, "suiker": suiker, "slierten": slierten}

# ------------------------------------------------------------------ hulpjes

## Zet een los gebouwd model (neus naar +x) op zijn plek. kant 0 = kijkt naar rechtsonder, 3 = naar linksonder.
static func _erbij(v: Array, los: Array, x: int, y: int, z: int, kant := 0) -> void:
	for q in los:
		if kant == 3: v.append({"x": x + int(q["z"]), "y": y + int(q["y"]), "z": z + int(q["x"]), "k": q["k"]})
		else: v.append({"x": x + int(q["x"]), "y": y + int(q["y"]), "z": z + int(q["z"]), "k": q["k"]})

static func _lijn(v: Array, punten: Array, r: float, k: Color, r1 := -1.0) -> void:
	for i in punten.size() - 1:
		var t := float(i) / maxi(1, punten.size() - 2)
		Vorm.tak(v, punten[i], punten[i + 1], r if r1 < 0.0 else lerpf(r, r1, t), k)

## Oogjes in pixels, na het bakken. `ogen` = [[Vector3 plek (al op zijn plek gezet), soort, kant, ver], ...]; w = wit, X = pupil, o = glimlichtje.
const OOGJES := {
	"groot": [[".www.", "wXXow", "wXXXw", "wXXXw", ".www."], [".ww.", "wXow", "wXXw", "wXXw", ".ww."]],
	"reus": [["..ww..", ".wXXw.", "wXXoXw", "wXXXXw", ".wXXw.", "..ww.."], [".ww.", "wXXw", "wXow", "wXXw", "wXXw", ".ww."]],
	"midden": [[".ww.", "wXow", "wXXw", ".ww."], [".w.", "wXo", "wXX", ".w."]],
	"klein": [["wow", "wXw", "wXw"], ["ww", "Xw", "Xw"]],
	"dicht": [["XX.XX", ".XXX."], ["X..X", ".XX."]],
	"dichtklein": [["X.X", ".X."], ["X.X", ".X."]],
	"snoezig": [[".XXX.", "X...X"], [".XX.", "X..X"]],
	"stip": [["Xo", "XX", "XX"], ["Xo", "XX", "XX"]],
	"stipdicht": [["XX"], ["XX"]],
	"stipgroot": [["wwww", "wXXw", "wXXw", "wwww"], ["wwww", "wXXw", "wXXw", "wwww"]],
}

static func _met_ogen(v: Array, ogen: Array) -> Art.Plaat:
	var pl := Art.bak(v)
	for q in ogen:
		var g: Vector3 = q[0]
		var beeld: Array = OOGJES[q[1]][1 if q[3] else 0]
		var px := roundi((g.x - g.z) * 2.0) + (1 if q[2] == 0 else -1) - pl.dx
		var py := roundi(g.x + g.z - g.y * 2.0) + 1 - pl.dy
		for yy in beeld.size():
			var r: String = beeld[yy]
			for xx in r.length():
				var t := r[xx if q[2] == 0 else r.length() - 1 - xx]
				if t == ".": continue
				var x := px - r.length() / 2 + xx
				var y := py - beeld.size() / 2 + yy
				if x < 0 or y < 0 or x >= pl.img.get_width() or y >= pl.img.get_height() or pl.img.get_pixel(x, y).a < 0.5: continue
				pl.img.set_pixel(x, y, OOG if t == "X" else WIT)
	return pl

## Een groter vel om hetzelfde plaatje, zodat er iets bij getekend kan worden.
static func _ruimte(pl: Art.Plaat, l: int, b: int, r: int, o: int) -> Art.Plaat:
	var img := Image.create_empty(pl.img.get_width() + l + r, pl.img.get_height() + b + o, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(l, b))
	return Art.Plaat.new(img, pl.dx - l, pl.dy - b)

## Een lijn van `dik` pixels tussen twee plekken in voxels; `achter` = alleen waar nog niets staat.
static func _draad(pl: Art.Plaat, a: Vector3, b: Vector3, dik: int, k: Color, achter := true) -> void:
	var p0 := Vector2((a.x - a.z) * 2.0 - pl.dx, a.x + a.z - a.y * 2.0 - pl.dy)
	var p1 := Vector2((b.x - b.z) * 2.0 - pl.dx, b.x + b.z - b.y * 2.0 - pl.dy)
	var n := int(maxf(absf(p1.x - p0.x), absf(p1.y - p0.y))) + 1
	for i in n + 1:
		var q := p0.lerp(p1, float(i) / n).round()
		for d in dik:
			var x := int(q.x) + d
			var y := int(q.y)
			if x < 0 or y < 0 or x >= pl.img.get_width() or y >= pl.img.get_height(): continue
			if achter and pl.img.get_pixel(x, y).a > 0.5: continue
			pl.img.set_pixel(x, y, k if d < dik - 1 or dik == 1 else k.darkened(0.16))

static func _hoekverschil(a: float, b: float) -> float:
	return wrapf(a - b, -PI, PI)

# ------------------------------------------------------------------ het hutje: een theepot met een theemuts

const DEK := 12
const POTR := 13.0
const TUIT := 2.50        # richting van de tuit (hoek in het vlak x, z): op het scherm recht naar links
const DEUR := 1.32
const RAAM := 0.30

static func _potstraal(h: float) -> float:
	return POTR - 1.6 + 2.8 * sin(PI * clampf(h / 23.0 * 0.92 + 0.06, 0.0, 1.0))

## 0 rust, 1 deur op een kier, 2 de pad in de deur, 3 op de drempel met een kopje, 4 slurpt, 5 geniet,
## 6 de pot leunt, 7 en 8 schenkt.
static func theehut(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_onderstel(v)
	var pot: Array = []
	_pot(pot, k)
	_muts(pot)
	var hel: float = {6: 0.22, 7: 0.31, 8: 0.31}.get(k, 0.13)
	var s := Vector2(cos(TUIT), sin(TUIT))
	var tuit := Vector3i.ZERO
	for q in pot:
		var h: int = q["y"]
		var x: int = q["x"] + roundi(hel * s.x * h)
		var z: int = q["z"] + roundi(hel * s.y * h)
		var y := h - roundi(hel * (0.6 if k < 6 else 1.0) * (x * s.x + z * s.y))
		q["x"] = x
		q["y"] = y + DEK + (3 if k == 6 else (5 if k > 6 else 1))
		q["z"] = z
		if q.has("tuit"): tuit = Vector3i(x, q["y"], z)
	v.append_array(pot)
	if k >= 7:
		var n := tuit.y - roundi((tuit.x + tuit.z) / 2.0)          # tot in het kopje dat eronder ligt
		for j in n:
			var c: Color = STRAAL[(j + k * 2) / 3 % 3]
			Vorm.bx(v, tuit.x - 1, tuit.y - j, tuit.z, 1, 1, 1, c)
			if (j + k) % 5 < 3: Vorm.bx(v, tuit.x, tuit.y - j, tuit.z, 1, 1, 1, c)
		for i in 6:
			var a := i * 1.05 + k
			Vorm.bx(v, tuit.x + roundi(cos(a) * 2.6), tuit.y - n + (i + k) % 3 * 2, tuit.z + roundi(sin(a) * 2.6), 1, 1, 1, STRAAL[0])
	if k < 2 or k > 5: return v
	var bij := Vector3i(3, DEK + 1, 13) if k == 2 else Vector3i(4, DEK, 18)
	_erbij(v, _pad(k), bij.x, bij.y, bij.z, 3)
	var ogen: Array = []
	for z in [-3, 3]: ogen.append([Vector3(bij.x + z, bij.y + 12, bij.z + 4), "snoezig" if k == 5 else "midden", 3, z < 0])
	return _met_ogen(v, ogen)

## Palen, dek, stoepje en trap. De trap komt uit bij z = 37, op de grond.
static func _onderstel(v: Array) -> void:
	var hout: Array = Palet.HOUT
	for q in [[-12, -9, -13, -11], [12, 9, 14, 12], [-10, 12, -13, 13], [1, 15, 1, 16], [14, -3, 16, -4]]:
		Vorm.tak(v, Vector3(q[0], DEK - 3, q[1]), Vector3(q[2], WATER_Y, q[3]), 1.0, hout[4])
	Vorm.tak(v, Vector3(12, 8, 10), Vector3(2, -1, 16), 0.5, hout[5])
	Vorm.tak(v, Vector3(-11, 0, 13), Vector3(0, 8, 15), 0.5, hout[5])
	for x in range(-18, 19):
		for z in range(-18, 19):
			var d := Vector2(x, z).length() + Ruis.punt(x >> 2, 3, 4) * 1.2
			if d > 18.2: continue
			_plank(v, x, z)
	for x in range(-3, 11):
		for z in range(12, 24): _plank(v, x, z)
	# de trap
	for i in 5:
		var y := DEK - 3 - roundi(i * 2.3)
		Vorm.bx(v, -2, y, 24 + i * 3, 12, 1, 3, hout[2] if i % 2 else hout[1])
		Vorm.bx(v, -2, y - 1, 26 + i * 3, 12, 1, 1, hout[4])
	for x in [-3, 10]:
		for z in range(23, 39):
			var y := DEK - 2 - roundi((z - 23) * 0.77)
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, hout[4])

static func _plank(v: Array, x: int, z: int) -> void:
	var r := posmod(x + 60, 4)
	var k: Color = Palet.HOUT[3] if r == 0 else Palet.HOUT[1 + Ruis.heel(floori((x + 60) / 4.0), z / 9, 6) % 2]
	v.append({"x": x, "y": DEK - 1, "z": z, "k": k})
	v.append({"x": x, "y": DEK - 2, "z": z, "k": Palet.HOUT[4]})

## De pot zelf, vanaf hoogte 0. Geverfde planken met twee koperen hoepels, een deur, een rond raam, een tuit en een oor.
static func _pot(v: Array, k: int) -> void:
	var verf: Array = Palet.BLAUW
	for h in 24:
		var r := _potstraal(h)
		for x in range(-17, 18):
			for z in range(-17, 18):
				var d := Vector2(x, z).length()
				if d > r + 0.2 or d < r - (3.2 if h < 22 else 20.0): continue
				var a := atan2(z, x)
				var u := (a + PI) * 14.0
				var c: Color = verf[2].lerp(verf[1], 0.75 if floori(u / 5.0) % 2 else 0.35)
				if posmod(floori(u), 5) == 0: c = verf[2].lerp(verf[3], 0.35)
				if h in [3, 4, 19, 20]: c = Palet.HERFST[2 if h % 2 else 3]
				var ud := _hoekverschil(a, DEUR) * 14.0
				var hd := maxf(0.0, h - 10.0)
				var bd := Vector2(ud, hd).length()
				if bd < 6.7:
					c = Palet.WITHOUT[0]
					if bd < 5.3: c = _deur(ud, h, k)
				var ur := _hoekverschil(a, RAAM) * 14.0
				var br := Vector2(ur, h - 11.5).length()
				if br < 5.7:
					c = Palet.WITHOUT[0]
					if br < 4.3: c = Palet.WITHOUT[1] if absf(ur) < 0.6 or absf(h - 11.0) < 0.6 else (Palet.LICHT if h > 11 else Palet.LICHT_D)
				v.append({"x": x, "y": h, "z": z, "k": c})
	# de tuit: begint laag, buigt omhoog
	var s := Vector2(cos(TUIT), sin(TUIT))
	for i in 15:
		var t := i / 14.0
		var af := 12.0 + 12.0 * t - 1.5 * sin(t * PI)
		var hg := 5.0 + 13.0 * pow(t, 1.25)
		var r := lerpf(3.8, 2.0, t)
		Vorm.ell(v, s.x * af, hg, s.y * af, r, r, r, verf[1 if i % 4 else 2], {"e": 2.2})
	var tip := Vector2(s.x, s.y) * 24.3
	Vorm.ell(v, tip.x, 19.5, tip.y, 2.7, 1.2, 2.7, Palet.HERFST[2], {"e": 2.4})
	v.append({"x": roundi(tip.x + s.x * 2.2), "y": 18, "z": roundi(tip.y + s.y * 2.2), "k": Palet.HERFST[3], "tuit": 1})
	# het oor
	var punten: Array = []
	for i in 10:
		var a := -1.45 + i * 2.9 / 9.0
		var af := 13.0 + 8.5 * cos(a)
		punten.append(Vector3(-s.x * af, 11.5 + 8.0 * sin(a), -s.y * af))
	_lijn(v, punten, 1.3, verf[2])

static func _deur(u: float, h: int, k: int) -> Color:
	if k == 0 or k >= 6:
		if Vector2(u, h - 10.5).length() < 1.9: return Palet.LICHT_D
		if h in [5, 6] and u < -2.8 and u > -4.2: return Palet.GEEL[2]
		return Palet.MINT[4] if posmod(roundi(u + 20.0), 3) == 0 else Palet.MINT[3]          # mintgroen, zoals alle deuren in het bos
	if k == 1 and u < 1.5: return Palet.MINT[4] if posmod(roundi(u + 20.0), 3) == 0 else Palet.MINT[3]
	return DONKER.lerp(Palet.LICHT_D, 0.35 if h < 5 else 0.12)

## De theemuts: gebreid, met een boord, een zigzag, een roze baan en een pompon. De punt zakt naar links.
static func _muts(v: Array) -> void:
	var s := Vector2(cos(TUIT), sin(TUIT))
	var top := Vector3.ZERO
	const H := 26
	for h in H:
		var t := h / float(H)
		var r := 15.8 * pow(1.0 - pow(t, 1.7), 0.78)
		if h < 3: r = 15.6
		var m := s * (t * t * 5.0)
		for x in range(floori(m.x - r) - 1, ceili(m.x + r) + 2):
			for z in range(floori(m.y - r) - 1, ceili(m.y + r) + 2):
				var d := Vector2(x - m.x, z - m.y).length()
				if d > r + 0.2 or d < r - 4.2: continue
				var kol := floori((atan2(z - m.y, x - m.x) + PI) / TAU * 32.0)
				var rib := kol % 2
				var c: Color = MUTS[1 if rib else 0]
				if h < 4: c = Palet.WITHOUT[2 if rib else 0]
				elif h < 5: c = MUTS[2]
				elif h in [9, 10]: c = Palet.WITHOUT[0]
				elif h in range(16, 20): c = Palet.ROZE[2].lerp(Palet.ROZE[3], 0.35 if rib else 0.0)
				elif h == 20 or h == 15: c = Palet.WITHOUT[0]
				v.append({"x": x, "y": 23 + h, "z": z, "k": c})
		top = Vector3(m.x, 23 + h, m.y)
	var n := v.size()
	Vorm.loof(v, top.x + s.x * 1.5, top.y + 2.5, top.z + s.y * 1.5, 4.0, 3.8, 4.0, [Palet.WITHOUT[0], Palet.WITHOUT[0], Palet.WITHOUT[1], Palet.WITHOUT[2]], {"zaad": 3, "ruw": 0.7})

## De pad die er woont. Neus naar +x. 2 kijkt uit de deur, 3 kopje voor zich, 4 kopje aan de mond, 5 oogjes dicht van plezier.
static func _pad(k: int) -> Array:
	var v: Array = []
	var a := [Color("#DDE59A"), Color("#C2CF80"), Color("#9DB06D"), Color("#74895A")]
	Vorm.ell(v, 0, 3.6, 0, 4.2, 4.0, 4.8, a[1], {"e": 2.4, "ymin": 0})
	Vorm.verf(v, 2, 5, 1, 6, -3, 3, Palet.PLEISTER[1])
	Vorm.ell(v, 1.0, 9.0, 0, 4.4, 3.4, 5.2, a[0], {"e": 2.3})
	for z in [-3, 3]:
		Vorm.ell(v, 1.8, 12.4, z, 1.9, 1.8, 1.7, a[0], {"e": 2.3})
		Vorm.bx(v, 0, 0, z * 1.3, 5, 1, 2, a[2])
	Vorm.ell(v, 0.6, 6.0, 0, 4.4, 1.0, 5.0, Palet.ROOD[1], {"e": 2.6})
	Vorm.bx(v, 4, 3, 2, 1, 3, 2, Palet.ROOD[2])
	for q in [[-1, 11, 0], [-2, 9, 4], [-2, 10, -3], [0, 11, 1]]: Vorm.verf(v, q[0], q[0], q[1], q[1] + 1, q[2], q[2], a[2])
	Vorm.verf(v, 4, 7, 8, 8, -4, 4, a[3])
	if k >= 3:
		var y: int = [0, 0, 0, 3, 7, 3][k]
		var x: int = [0, 0, 0, 7, 7, 7][k]
		_kop(v, x, y, 0, 2.6, 4, Palet.ROZE)
		for z in [-3, 3]: Vorm.tak(v, Vector3(3, 5, z * 1.4), Vector3(x - 1, y + 1, z), 0.7, a[1])
	return v

## Een theekopje. r = straal, h = hoog.
static func _kop(v: Array, x: float, y: int, z: float, r: float, h: int, rij: Array) -> void:
	for j in h:
		var s := r * (0.62 + 0.38 * sqrt(float(j) / maxi(1, h - 1)))
		for xx in range(floori(x - s), ceili(x + s) + 1):
			for zz in range(floori(z - s), ceili(z + s) + 1):
				var d := Vector2(xx - x, zz - z).length()
				if d > s + 0.15: continue
				var rand := d > s - 1.0
				if j == h - 1 and not rand: continue
				var c: Color = WIT if j == h - 1 else (rij[2] if j == h - 2 else (Palet.WITHOUT[0]))
				if j == h - 2 and not rand: c = STRAAL[1]
				v.append({"x": xx, "y": y + j, "z": zz, "k": c})

# ------------------------------------------------------------------ om de hut heen

## Het kopje met zijn lepel. 0 er is niemand, 1 een kuiken kijkt over de rand, 2 en 3 het kuiken roeit.
static func kopje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = kopboot()
	var ogen: Array = []
	if k > 0:
		var y := 6 if k > 1 else 4
		var g: Array = Palet.GEEL
		Vorm.ell(v, 0, y, 1, 3.4, 3.2, 3.2, g[1], {"e": 2.2, "ymin": 5})
		Vorm.ell(v, 0, y + 5.0, 2.0, 3.0, 2.8, 2.9, g[1], {"e": 2.2, "ymin": 5})
		Vorm.bx(v, 0, y + 8, 1, 1, 2, 1, g[2])
		Vorm.bx(v, -1, y + 4, 5, 2, 1, 2, Palet.HERFST[2])
		if k > 1: for x in [-4, 3]: Vorm.bx(v, x, y + 1, 2, 2, 2, 2, g[2])
		for x in [-2, 2]: ogen.append([Vector3(x, y + 5.5, 5), "stip", 3, x < 0])
	var pl := _met_ogen(v, ogen)
	var l := lepel()
	if k == 2: l = Art.Plaat.new(l.img, l.dx - 25, l.dy + 9)
	elif k == 3:
		var om := l.img.duplicate()
		om.flip_x()
		l = Art.Plaat.new(om, l.dx + 13, l.dy + 6)
	return _stapel(pl, l)

## Een groot kopje dat aan een touwtje ligt te dobberen, met een theelepel als roeispaan.
static func kopboot(_p := {}) -> Array:
	var v: Array = []
	var r := 7.4
	for j in 9:
		var s := r * (0.58 + 0.42 * sqrt(j / 8.0))
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > s + 0.15: continue
				var rand := d > s - 1.5
				if not rand and j > 3: continue
				var c: Color = Palet.WITHOUT[0]
				if rand and j == 8: c = Palet.ROZE[2]
				elif rand and d < s - 0.7: c = Palet.WITHOUT[1]
				elif rand and j == 3: c = Palet.ROZE[1]
				elif not rand: c = Palet.HOUT[0]
				v.append({"x": x, "y": j, "z": z, "k": c})
	Vorm.bx(v, -5, 4, -1, 10, 1, 3, Palet.HOUT[2])          # een bankje
	# het oor, naar links voor
	for q in [[7, 7], [8, 7], [9, 7], [10, 6], [10, 5], [10, 4], [9, 3], [8, 3], [7, 3], [6, 3]]: Vorm.bx(v, -2, q[1], q[0], 1, 1, 1, Palet.WITHOUT[0])
	return v

## De theelepel die als roeispaan in het kopje staat (in pixels, dan is de steel dun).
static func lepel(_p := {}) -> Art.Plaat:
	return Teken.vel([".nnnn..", "nttssn.", "ntwssSn", "ntwssSn", "ntssSSn", "nssSSSn", ".nsSSn.", "..nsn..", "..nsn..", "..nsn..", "...nsn.", "...nsn.", "...nsn.", "...nsn.", "....nsn", "....nsn", "....nsn", "....nsn", ".....ns", ".....ns", ".....ns"],
		{"n": Palet.STEEN[5]}, 0, -36)

## Klontjes suiker, elk zo groot als een krukje.
static func suiker(_p := {}) -> Array:
	var v: Array = []
	for q in [[0, 0, 0, 7], [9, 0, 1, 6], [4, 7, 0, 6]]:
		var n := v.size()
		Vorm.bx(v, q[0], q[1], q[2], q[3], q[3], q[3], Palet.SNEEUW[0])
		for i in range(n, v.size()):
			var w: Dictionary = v[i]
			var h := Ruis.heel(w["x"] * 3 + w["z"], w["y"], 4) % 9
			if h == 0: w["k"] = Palet.SNEEUW[2]
			elif h == 1: w["k"] = Palet.WITHOUT[1]
			# de ribben iets donkerder: dan blijven het losse klontjes
			var rib := int(w["x"] in [q[0], q[0] + q[3] - 1]) + int(w["y"] == q[1]) + int(w["z"] in [q[2], q[2] + q[3] - 1])
			if rib >= 2: w["k"] = Palet.SNEEUW[3]
	return v

## De tak die uit de wilg steekt en waar het theezakje aan hangt, in pixels. Voetpunt: linksonder, in de kruin.
static func kromtak(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(64, 46, false, Image.FORMAT_RGBA8)
	for tak: Array in [[Vector2(0, 30), Vector2(26, 22), Vector2(44, 14), Vector2(60, 10), 6.0, 2.0], [Vector2(30, 20), Vector2(38, 10), Vector2(44, 5), Vector2(47, 2), 3.0, 1.0], [Vector2(46, 14), Vector2(52, 16), Vector2(56, 19), Vector2(58, 23), 2.0, 1.0]]:
		for i in 121:
			var t := i / 120.0
			var q: Vector2 = tak[0].bezier_interpolate(tak[1], tak[2], tak[3], t)
			var d := lerpf(tak[4], tak[5], t)
			for y in range(roundi(q.y - d / 2.0), roundi(q.y + d / 2.0)):
				if y < 0 or y >= 46: continue
				var u := (y - q.y) / d
				img.set_pixel(clampi(int(q.x), 0, 63), y, Palet.HOUT[3 if u < -0.2 else (4 if u < 0.2 else 5)])
	# een paar dunne slierten eraan
	for r: Array in [[33, 21, 17], [38, 19, 10], [54, 14, 13], [59, 11, 22]]:
		for j in r[2]:
			var x: int = r[0] + roundi(sin(j * 0.3) * 0.8)
			for dx in (2 if j < r[2] - 3 else 1): img.set_pixel(clampi(x + dx, 0, 63), r[1] + j, Palet.WILG[clampi(1 + j / 6 + dx + (1 if j % 4 == 0 else 0), 0, 5)])
	_rand(img, Palet.HOUT[6])
	return Art.Plaat.new(img, 0, -30)

const TOUW := 47          # zo hoog zit de tak boven het voetpunt van het zakje

## Het reuzenzakje. 0 hangt met zijn voet in het water, 1 en 2 omhoog, 3 plonst, 4 en 5: er zit een salamander op te slapen.
static func zakje(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var op: int = [0, 5, 11, -7, 11, 11][k]
	var y0 := -8 + op
	const HOOG := 25
	var nat: Array = [Color("#D9C489"), Color("#CDB479"), Color("#B0985F")]
	for z in range(-7, 8):
		for h in HOOG:
			var half := 7.0 if h < 17 else (7.0 - (h - 16) * 0.85 if h < 21 else 3.2)
			if absf(z) > half: continue
			for x in range(-1, 2):
				if x != 0 and (absi(z) > 4 or h < 2 or h > 12): continue        # bol in het midden, plat aan de randen
				var y := y0 + h
				if y < WATER_Y: continue
				var rand := h + (Ruis.heel(z >> 1, 1, 3) % 3)
				var c: Color = Palet.WITHOUT[0] if rand > 15 else nat[0]
				if h in range(2, 11) and absi(z) < 6: c = nat[[2, 1, 2, 0][Ruis.heel(z, h, 8) % 4]]      # de blaadjes schemeren erdoor
				elif absf(z) > half - 1.0 or h == 0: c = Palet.WITHOUT[2] if rand > 15 else nat[1]
				if h == 20: c = Palet.WITHOUT[2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	var top := y0 + HOOG
	Vorm.bx(v, 1, top - 3, 0, 1, 1, 2, Palet.STEEN[3])          # het nietje
	# het kaartje met een blaadje erop hangt aan het andere eind van het touw
	var zw: int = [0, 1, -1, 2, -1, 0][k]
	for z in 8:
		for h in 10:
			var rand := z in [0, 7] or h in [0, 9]
			var blad: bool = absf(z - 3.5) < [0.0, 0.0, 0.6, 1.6, 2.0, 1.6, 0.6, 0.0, 0.0, 0.0][h]
			Vorm.bx(v, 1, TOUW - 17 + h, -11 + zw + z, 1, 1, 1, Palet.WITHOUT[0] if rand else (Palet.LOOF[4] if blad else Palet.LOOF[1]))
	if k in [1, 2, 4, 5]:
		for i in 5: Vorm.bx(v, -1, maxi(WATER_Y, y0 - 2 - (i * 7 + k * 3) % maxi(1, op + 4)), -5 + i * 2 + i / 3, 1, 2, 1, STRAAL[0])
	if k == 3:
		for i in 9:
			var a := i * 0.75
			Vorm.bx(v, roundi(cos(a) * 7), WATER_Y + 1 + i * 5 % 7, roundi(sin(a) * 8), 1, 1 + i % 2, 1, STRAAL[0])
	var ogen: Array = []
	if k >= 4:
		# de salamander slaapt op zijn kussen
		var r: Array = [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3], Color("#DB8F5E"), Palet.HOUT[5]]
		Vorm.ell(v, 2.4, y0 + 7.0, 0.5, 1.9, 5.4, 2.8, r[1], {"e": 2.4})
		Vorm.ell(v, 3.0, y0 + 13.6, 0, 2.6, 2.8, 4.2, r[1], {"e": 2.6})
		for z in [-5, 4]:
			for i in 3: Vorm.bx(v, 2, y0 + 12 + i * 2, z - (1 if z < 0 else -1) * (i % 2), 1, 1, 2, r[3])
			Vorm.bx(v, 2, y0 + 9, z, 1, 2, 2, r[2])
			Vorm.bx(v, 2, y0 + 4, z, 1, 2, 2, r[2])
		_lijn(v, [Vector3(3, y0 + 2, 1), Vector3(3, y0 - 2, 2), Vector3(3, y0 - 5, 0)], 0.9, r[2])
		for z in [-2, 2]: ogen.append([Vector3(5, y0 + 14, z), "dichtklein" if k == 4 else "midden", 0, z < 0])
		Vorm.verf(v, 5, 7, y0 + 12, y0 + 12, 0, 0, r[4])
	if not p.has("beeld"): return v
	var pl := _ruimte(_met_ogen(v, ogen), 4, 40, 4, 4)
	var k0 := Palet.WITHOUT[0]
	_draad(pl, Vector3(0, TOUW, 0), Vector3(0, top - 1, 0), 2, k0)
	_draad(pl, Vector3(0, TOUW, 0), Vector3(1, TOUW - 7, -8 + zw), 1, k0)
	return pl

# ------------------------------------------------------------------ dieren

## Een kikker, neus naar +x. s = maat, rij = kleuren, st = {keel 0..1, open}. De ogen komen er later in pixels op, zie _oogplek.
static func _kikker(s: float, rij: Array, st := {}) -> Array:
	var v: Array = []
	for z in [-1, 1]:
		Vorm.ell(v, -s * 0.50, s * 0.48, z * s * 0.98, s * 0.80, s * 0.55, s * 0.42, rij[2], {"e": 2.3, "ymin": 0})
	Vorm.ell(v, -s * 0.15, s * 0.80, 0, s * 0.92, s * 0.95, s * 0.86, rij[1], {"e": 2.3, "ymin": 0})
	Vorm.verf(v, s * 0.15, s * 2, 0, s * 1.15, -s * 0.7, s * 0.7, rij[0].lerp(WIT, 0.5))
	for z in [-1, 1]: Vorm.bx(v, s * 0.62, 0, roundi(z * s * 0.70) - (1 if z < 0 else 0), 2 if s > 3.5 else 1, maxi(1, roundi(s * 0.55)), 2, rij[2])
	var n := v.size()
	Vorm.ell(v, s * 0.22, s * 1.74, 0, s * 0.88, s * 0.62, s * 1.08, rij[1], {"e": 2.5})
	for z in [-1, 1]: Vorm.ell(v, s * 0.40, s * 2.42, z * s * 0.64, maxf(1.1, s * 0.46), maxf(1.1, s * 0.50), maxf(1.1, s * 0.44), rij[1], {"e": 2.1})
	var my := roundi(s * 1.52)
	for q in v.slice(n): if q["y"] < my: q["k"] = rij[0].lerp(WIT, 0.35)
	if st.get("open", false): Vorm.verf(v, s * 0.7, s * 2, my - (1 if s > 3.5 else 0), my, -roundi(s * 0.55), roundi(s * 0.55), Palet.ROZE[4])
	else: Vorm.verf(v, s * 0.7, s * 2, my, my, -roundi(s * 0.65), roundi(s * 0.65), rij[3])
	for z in [-1, 1]: Vorm.verf(v, s * 0.6, s * 2, my + 1, my + 1, z * roundi(s * 0.9), z * roundi(s * 0.9), Palet.ROZE[2])
	var keel: float = st.get("keel", 0.0)
	if keel > 0.0: Vorm.ell(v, s * 0.95, s * 0.72, 0, s * 0.80 * keel, s * 0.72 * keel, s * 0.92 * keel, rij[0].lerp(WIT, 0.65), {"e": 2.1, "ymin": 0})
	return v

## Waar de ogen van een kikker zitten die op (x, y, z) naar linksonder zit te kijken.
static func _oogplek(x: int, y: int, z: int, s: float, soort: String) -> Array:
	var uit: Array = []
	for kant in [-1, 1]: uit.append([Vector3(x + kant * s * 0.58, y + s * 2.40, z + s * 0.40 + maxf(1.1, s * 0.46)), soort, 3, kant < 0])
	return uit

## De kleinste kikker als ballon. r = hoe dik.
static func _balkikker(r: float, rij: Array) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, r, 0, r, r, r, rij[1], {"e": 2.1})
	Vorm.verf(v, r * 0.25, r * 2, 0, r * 0.95, -r, r, rij[0].lerp(WIT, 0.6))
	for z in [-1, 1]:
		Vorm.bx(v, 0, roundi(r * 0.8), z * roundi(r + 1) - (1 if z < 0 else 0), 2, 1, 2, rij[2])
		Vorm.bx(v, 1, -1, z * 2, 2, 2, 1, rij[2])
		Vorm.ell(v, r * 0.45, r * 1.85, z * r * 0.46, 1.6, 1.6, 1.5, rij[1], {"e": 2.2})
	Vorm.verf(v, r * 0.6, r * 2, roundi(r * 1.0), roundi(r * 1.0) + 1, 0, 0, Palet.ROZE[4])
	return v

static func _balogen(x: int, y: int, z: int, r: float, soort: String) -> Array:
	var uit: Array = []
	for kant in [-1, 1]: uit.append([Vector3(x + kant * r * 0.46, y + r * 1.9, z + r * 0.45 + 1.6), soort, 3, kant < 0])
	return uit

const GROOT := [Color("#D6EA9C"), Color("#A9CF77"), Color("#82B064"), Color("#5B8758")]
const MIDDEL := [Color("#FFE2A0"), Color("#F6B871"), Color("#DB8F5E"), Color("#A9644F")]
const KLEIN := [Color("#D9ECFA"), Color("#8DBCE4"), Color("#6A9CCF"), Color("#44658F")]        # blauw: roze en rond leest als een ander dier
const PLEK_G := Vector3i(0, 1, 0)
const PLEK_M := Vector3i(3, 1, 18)
const PLEK_K := Vector3i(17, 1, 13)

## Drie kikkers die zingen: groot en laag, middel, klein en hoog. 0 stil, 1 2 3 om de beurt, 4 samen;
## 5 6 de kleinste zwelt op, 7 8 hij zweeft, 9 hij loopt leeg, 10 weer thuis, een beetje duizelig.
static func koor(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var zing := {"keel": 1.0, "open": true}
	var g := PLEK_G
	var m := PLEK_M
	var c := PLEK_K
	var ogen: Array = []
	_erbij(v, Natuur.lelie({"maat": 8.0}), g.x, 0, g.z)
	_erbij(v, _kikker(5.2, GROOT, zing if k in [1, 4] else {}), g.x, 1, g.z, 3)
	ogen += _oogplek(g.x, 1, g.z, 5.2, "dicht" if k in [1, 4] else "reus")
	_erbij(v, Natuur.lelie({"maat": 6.2}), m.x, 0, m.z)
	_erbij(v, _kikker(4.0, MIDDEL, zing if k in [2, 4] else {}), m.x, 1, m.z, 3)
	ogen += _oogplek(m.x, 1, m.z, 4.0, "dicht" if k in [2, 4] else "groot")
	_citroen(v, c.x, 0, c.z, 5.8)
	# de kleinste is een eigen laag: hij zit vooraan en vliegt er straks overheen
	var los: Array = []
	var oog: Array = []
	if k < 5 or k == 10:
		_erbij(los, _kikker(3.2, KLEIN, zing if k in [3, 4] else {}), c.x, 1, c.z, 3)
		oog = _oogplek(c.x, 1, c.z, 3.2, "dichtklein" if k in [3, 4, 10] else "midden")
	else:
		var b: Array = {5: [3.8, 0, 2, 0], 6: [5.2, 0, 2, 0], 7: [6.4, 0, 12, 0], 8: [6.4, -1, 24, 1], 9: [3.2, -8, 31, 3]}[k]
		_erbij(los, _balkikker(b[0], KLEIN), c.x + b[1], b[2], c.z + b[3], 3)
		oog = _balogen(c.x + b[1], b[2], c.z + b[3], b[0], "dichtklein" if k == 9 else "groot")
		if k == 9: for i in 5: Vorm.bx(los, c.x - 3 + i * 2, 33 + i % 2 * 2, c.z + 1 - i, 1, 1, 1, WIT)
	if not p.has("beeld"): return v + los
	return _stapel(_met_ogen(v, ogen), _met_ogen(los, oog))

## Twee plaatjes met hetzelfde voetpunt over elkaar.
static func _stapel(a: Art.Plaat, b: Art.Plaat) -> Art.Plaat:
	var x0 := mini(a.dx, b.dx)
	var y0 := mini(a.dy, b.dy)
	var x1 := maxi(a.dx + a.img.get_width(), b.dx + b.img.get_width())
	var y1 := maxi(a.dy + a.img.get_height(), b.dy + b.img.get_height())
	var img := Image.create_empty(x1 - x0, y1 - y0, false, Image.FORMAT_RGBA8)
	for q in [a, b]: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx - x0, q.dy - y0))
	return Art.Plaat.new(img, x0, y0)

## Een schijf citroen, die prima dienst doet als lelieblad.
static func _citroen(v: Array, cx: int, y: int, cz: int, r: float) -> void:
	for x in range(-7, 8):
		for z in range(-7, 8):
			var d := Vector2(x, z).length()
			if d > r + 0.2: continue
			var a := fposmod(atan2(z, x) + 0.2, TAU / 6.0) * maxf(d, 1.0)
			var c: Color = Palet.GEEL[2] if d > r - 1.1 else (WIT if d > r - 2.1 or a < 0.9 or d < 0.8 else Palet.GEEL[1])
			v.append({"x": cx + x, "y": y, "z": cz + z, "k": c})

## De reiger, neus naar +x. 0 op zijn ene been, 1 knippert, 2 op zijn andere been, 3 allebei opgetild: hij hangt in de lucht,
## 4 hij heeft het in de gaten, 5 plons, 6 alleen zijn kop, met een blad erop.
static func reiger(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var gr := [Color("#DDE3EE"), Color("#B9C4DB"), Color("#94A1C3"), Color("#66709A")]
	var geel: Color = Palet.GEEL[3]
	if k == 5:
		for i in 44:
			var a := i * 0.7
			var r := 3.0 + i % 4 * 2.0
			Vorm.bx(v, roundi(cos(a) * r), WATER_Y + (i * 5) % 13, roundi(sin(a) * r), 1, 1 + i % 3, 1, [WIT, STRAAL[0], Palet.WATER[1]][i % 3])
		return v
	var y := 13 if k < 5 else -13
	if k < 5:
		Vorm.ell(v, -2.0, y + 2.6, 0, 6.6, 3.2, 3.4, gr[1], {"e": 2.2})
		_lijn(v, [Vector3(-6, y + 2, 0), Vector3(-11, y - 2, 0)], 1.3, gr[3], 0.5)
		for z in [-3, 3]: Vorm.ell(v, -3.0, y + 3.2, z, 5.8, 2.4, 0.9, gr[2], {"e": 2.3})
		Vorm.verf(v, 1, 7, y - 2, y + 2, -2, 2, WIT)
		# de hals: een S
		_lijn(v, [Vector3(3, y + 4, 0), Vector3(6, y + 7, 0), Vector3(6, y + 10, 0), Vector3(4, y + 13, 0), Vector3(4, y + 18, 0)], 1.1, gr[0], 0.8)
	else: Vorm.cil(v, 4, WATER_Y, 0, 1.1, y + 18 - WATER_Y, gr[0])
	var hx := 5
	var hy := y + 20
	Vorm.ell(v, hx, hy, 0, 2.8, 2.2, 2.1, WIT, {"e": 2.3})
	Vorm.verf(v, hx - 3, hx + 1, hy + 1, hy + 3, -3, 3, gr[3])
	Vorm.bx(v, hx - 5, hy + 1, 0, 3, 1, 1, gr[3])
	Vorm.bx(v, hx - 8, hy, 0, 3, 1, 1, gr[3])
	for i in 9: Vorm.bx(v, hx + 2 + i, hy - 1 - i / 6, 0, 1, 1, 1, geel if i < 6 else Palet.GEEL[4])
	Vorm.bx(v, hx + 2, hy - 2, 0, 4, 1, 1, Palet.GEEL[4])
	if k == 6:
		var n := v.size()
		_erbij(v, Natuur.lelie({"maat": 4.2, "bloem": "roze"}), hx - 1, hy + 3, 0)
		for i in range(n, v.size()):
			if Vector2(v[i]["x"] - hx + 1, v[i]["z"]).length() > 3.4: v[i]["y"] -= 1
		for i in 18:
			var a := TAU * i / 18.0
			Vorm.bx(v, 4 + roundi(cos(a) * 5.0), WATER_Y, roundi(sin(a) * 5.0), 1, 1, 1, STRAAL[0])
	if not p.has("beeld"): return v
	var pl := _met_ogen(v, [[Vector3(hx + 1, hy + 0.5, 2), "stipdicht" if k == 1 else ("stipgroot" if k >= 4 else "stip"), 0, false]])
	if k == 6: return pl
	# de poten, dun
	pl = _ruimte(pl, 4, 0, 4, 34)
	for z in [-1.5, 1.5]:
		var op: bool = k >= 3 or (z > 0) == (k != 2)
		var knie := Vector3(1, y - 6, z)
		if op:
			_draad(pl, Vector3(-1, y - 1, z), Vector3(4, y - 4, z), 2, geel)
			_draad(pl, Vector3(4, y - 4, z), Vector3(-1, y - 8, z), 2, geel)
			_draad(pl, Vector3(-1, y - 8, z), Vector3(2, y - 9, z), 2, Palet.GEEL[4])
		else:
			_draad(pl, Vector3(0, y - 1, z), knie, 2, geel)
			_draad(pl, knie, Vector3(0, WATER_Y, z), 2, geel)
	return pl

# ------------------------------------------------------------------ licht

const VLAM := [Color("#FFFDEB"), Color("#FFF3B8"), Color("#FFE08A"), Color("#FBC46A")]

## Een dwaallichtje: een druppel licht met een gezichtje, en een zachte gloed eromheen. 0 1 2 3 wiebelt, 4 knippert,
## 5 schrikt, 6 uit (een kooltje met een rookpluim), 7 strijkt een lucifer af, 8 weer aan, extra groot.
static func dwaallicht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var m: float = p.get("maat", 1.0)
	var img := Image.create_empty(57, 61, false, Image.FORMAT_RGBA8)
	var c := Vector2(28, 34)
	var aan := not k in [6, 7]
	var r: float = (7.0 if k != 8 else 9.0) * m
	var gloed: float = (18.0 + [0, 1, 2, 1, 0, 3, 0, 0, 7][k]) * lerpf(m, 1.0, 0.3)
	if k == 7: gloed = 9.0
	if aan or k == 7:
		var gm := c if aan else c + Vector2(11, -5)
		for y in 61:
			for x in 57:
				var d: float = Vector2(x, y).distance_to(gm) / gloed
				var stip := 0.10 if (x + y) % 2 else 0.0
				if d < 1.0: img.set_pixel(x, y, Color(VLAM[2] if d + stip > 0.44 else VLAM[1], 0.20 if d + stip > 0.70 else (0.34 if d + stip > 0.44 else 0.55)))
	var zwaai: float = [0.0, 0.8, 0.0, -0.8, 0.0, 0.0, 0.0, 0.0, 0.0][k]
	if k == 6 or k == 7: r = 5.0 * m
	for y in 61:
		for x in 57:
			var q := Vector2(x, y) - c
			# een druppel: rond van onder, een krullende punt van boven
			var hoog := clampf(-q.y / (r * 2.1), 0.0, 1.0)
			var half := r * (sqrt(maxf(0.0, 1.0 - pow(q.y / r, 2.0))) if q.y > 0.0 else pow(1.0 - hoog, 0.9))
			var mx := sin(hoog * 2.6) * zwaai * 2.4 + hoog * hoog * 2.0
			if q.y > r or hoog >= 1.0 or absf(q.x - mx) > half: continue
			var rand := absf(q.x - mx) > half - 1.1 or q.y > r - 1.2
			if aan: img.set_pixel(x, y, VLAM[3] if rand else (VLAM[2] if q.x - mx < -half * 0.35 or q.y > r * 0.5 else (VLAM[0] if hoog < 0.35 else VLAM[1])))
			elif q.y > -r * 1.0: img.set_pixel(x, y, Palet.STEEN[4] if rand else Palet.STEEN[3])
	var ox := roundi(2.0 * m + 0.4)
	for kant: int in [-1, 1]:
		var x := int(c.x) + kant * ox + (0 if kant > 0 else -1) + 1
		if k == 4 or k == 8:
			for dx in 2: img.set_pixel(x + dx - 1, int(c.y), OOG)
		else:
			for dy in (3 if k == 5 or k == 6 else 2): img.set_pixel(x - (1 if kant > 0 else 0), int(c.y) - 1 + dy, OOG if aan else WIT)
	if k == 5 or k == 8:
		for q in [[0, 3], [1, 3], [0, 4], [1, 4]]: img.set_pixel(int(c.x) + q[0], int(c.y) + q[1], Palet.ROZE[4])
	if k == 6:
		for i in 9:
			var y := int(c.y) - 7 - i * 2
			var x := int(c.x) + roundi(sin(i * 0.9) * 2.5)
			for dx in (3 if i % 4 == 2 else 2): img.set_pixel(x + dx, y, Palet.STEEN[1])
			img.set_pixel(x, y - 1, Palet.STEEN[0])
	if k == 7:
		for i in 6: img.set_pixel(int(c.x) + 5 + i, int(c.y) + 2 - i / 2, Palet.HOUT[1])
		for q in [[11, -2], [12, -2], [11, -3], [12, -3], [11, -4], [12, -4], [12, -5], [11, -5], [12, -6]]: img.set_pixel(int(c.x) + q[0], int(c.y) + q[1], VLAM[0] if q[1] > -4 else VLAM[2])
	return Art.Plaat.new(img, -28, -34)

const GAT := Color(0.13, 0.15, 0.31, 0.88)

## Het trekkoord dat zomaar uit de lucht hangt. 0 hangt, 1 aangetrokken, 2 3 4 5 het licht is uit en overal gaan oogjes open.
## p.x en p.y = de pixel van het voetpunt, zodat het donker precies het hele beeld bedekt; lang = hoe ver het naar beneden hangt.
static func koord(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kx: int = p.x
	var lang: int = p.lang
	var trek := 7 if k == 1 else 0
	if k < 2:
		var klein := Image.create_empty(13, lang + 24, false, Image.FORMAT_RGBA8)
		_touwtje(klein, 6, lang + trek)
		return Art.Plaat.new(klein, -6, -int(p.y))
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	img.fill(GAT)
	for i in OGEN.size():
		var q: Array = OGEN[i]
		if k == 2 and i % 3 != 0: continue
		if k == 5 and i % 2 == 0: continue
		_ogen(img, q[0], q[1], q[2], q[3], -1 if k == 3 else (1 if k == 4 else 0), k == 5 and i % 4 == 1)
	return Art.Plaat.new(img, -kx, -int(p.y))

static func _touwtje(img: Image, x: int, lang: int) -> void:
	for y in lang:
		img.set_pixel(x, y, Palet.HOUT[1] if y % 4 < 2 else Palet.HOUT[2])
		img.set_pixel(x - 1, y, Palet.HOUT[4] if y % 4 < 2 else Palet.HOUT[3])
	for dy in 13:
		var half := 4.2 * sqrt(maxf(0.0, 1.0 - pow((dy - 7.0) / 6.6, 2.0)))
		for dx in range(-5, 6):
			if absf(dx) > half: continue
			var k: Color = Palet.ROOD[2] if dx < -1 else (Palet.ROOD[1] if dx < 2 or dy > 9 else Palet.ROOD[0])
			if absf(dx) > half - 1.0 or dy == 12: k = Palet.ROOD[4]
			img.set_pixel(x + dx, lang + dy, k)

## [x, y, grootte, kleur]; de grootte is de straal van een oog.
const OGEN := [
	[236, 241, 4, 0], [30, 112, 3, 1], [208, 266, 3, 2], [40, 166, 2, 0], [205, 172, 5, 1], [14, 150, 2, 2], [98, 190, 2, 1], [256, 126, 2, 0],
	[52, 138, 3, 2], [131, 130, 2, 0], [248, 278, 3, 1], [188, 222, 3, 2], [22, 268, 2, 0], [252, 336, 2, 1], [126, 190, 3, 2], [180, 74, 3, 0]]
const OOGKL := [Color("#FFF3B8"), Color("#E2F6EA"), Color("#FFE6EA")]

static func _ogen(img: Image, x: int, y: int, r: int, kl: int, kijk: int, dicht: bool) -> void:
	for kant: int in [-1, 1]:
		var mx := x + kant * (r + 1)
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if Vector2(dx, dy).length() > r + 0.3: continue
				var px := mx + dx
				var py := y + dy
				if px < 0 or py < 0 or px >= 270 or py >= 360: continue
				if dicht:
					if dy == 0: img.set_pixel(px, py, OOGKL[kl])
					continue
				var pr := maxf(0.8, r * 0.48)
				var pupil := Vector2(dx - kijk * r * 0.42, dy).length() <= pr
				img.set_pixel(px, py, Color("#3A3550") if pupil else OOGKL[kl])
		if not dicht and r > 2:
			var gx := mx + roundi(kijk * r * 0.42)
			if gx >= 0 and gx < 270 and y >= 1: img.set_pixel(gx, y - 1, WIT)

# ------------------------------------------------------------------ het knuppelpad

## Boomstammetjes op een rij, allemaal langs x; de rij slingert mee met p.punten = [[x, z], ...] (voxels, ten opzichte van het
## voetpunt, z loopt op). p.van en p.tot = welke stammen; `beeld` k: stam k - 1 springt op en zijn buren een beetje, 0 = alles ligt stil.
static func knuppels(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var lijn: Array = p.punten
	var van := int(p.get("van", 0))
	for nr in range(van, mini(int(p.get("tot", 99)), 40)):
		var z0 := roundi(lijn[0][1] + 1 + nr * 5)
		if z0 > lijn[-1][1]: break
		var mx := 0.0
		for i in lijn.size() - 1:
			if z0 >= lijn[i][1] and z0 <= lijn[i + 1][1]: mx = lerpf(lijn[i][0], lijn[i + 1][0], (z0 - lijn[i][1]) / (lijn[i + 1][1] - lijn[i][1]))
		var half := 8.4 + (Ruis.punt(nr, 1, 5) - 0.5) * 3.0
		var x0 := roundi(mx - half + (Ruis.punt(nr, 3, 5) - 0.5) * 2.0)
		var x1 := roundi(x0 + half * 2.0)
		var af := absi(nr - van - (k - 1))
		var op := 0 if k == 0 else (5 if af == 0 else (2 if af == 1 else 0))
		var c: int = Ruis.heel(nr, 4, 5) % 2
		var tak := x0 + 4 + Ruis.heel(nr, 6, 5) % 9
		for x in range(x0, x1 + 1):
			for z in 4:
				for y in range(-3, 1):
					if y == 0 and z in [0, 3]: continue
					var t: Color = Palet.HOUT[c + (1 if y == 0 else 2)]
					if x == x1: t = Palet.HOUT[0] if y in [-1, -2] and z in [1, 2] else Palet.HOUT[1]
					elif x == tak and z == 3 and y == -1: t = Palet.HOUT[5]
					elif Ruis.heel(x >> 2, nr * 5 + z, 7) % 9 == 0: t = Palet.HOUT[c + 2]
					elif nr % 4 == 1 and x < x0 + 5 and y == 0: t = Palet.MOS[2]
					v.append({"x": x, "y": y + op, "z": z0 + z, "k": t})
	return v

# ------------------------------------------------------------------ damp

## Damp uit de tuit, 5 beeldjes die in elkaar overlopen.
static func stoom(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(44, 70, false, Image.FORMAT_RGBA8)
	for i in 4:
		var t := (i + k / 5.0) / 4.0
		var m := Vector2(25.0 - t * 12.0 + sin(t * 7.0 + 1.0) * 4.0, 64.0 - t * 54.0)
		var r := 2.5 + 7.0 * t - 5.0 * maxf(0.0, t - 0.7)
		var alfa := 0.92 * (1.0 - t * 0.70)
		for b: Vector3 in [Vector3(0, 0, 1.0), Vector3(-r * 0.8, r * 0.3, 0.66), Vector3(r * 0.75, r * 0.25, 0.7)]:
			for y in range(maxi(0, int(m.y - 12)), mini(70, int(m.y + 12))):
				for x in range(maxi(0, int(m.x - 14)), mini(44, int(m.x + 14))):
					var d := (Vector2(x, y) - m - Vector2(b.x, b.y)).length()
					if d > r * b.z: continue
					var c := Color("#FFFFFF") if y < m.y + b.y + r * 0.2 else Color("#DCD6EA")
					if img.get_pixel(x, y).a < alfa: img.set_pixel(x, y, Color(c, alfa))
	return Art.Plaat.new(img, -25, -66)

## Een sliert nevel over de hele breedte die zachtjes golft; het laatste beeldje sluit weer aan op het eerste. p: h, zaad, n, sterk.
static func mist(p := {}) -> Art.Plaat:
	var h: int = p.get("h", 26)
	var zaad: float = p.get("zaad", 1)
	var sterk: float = p.get("sterk", 0.5)
	var f := TAU * int(p.get("beeld", 0)) / float(p.get("n", 6))
	var img := Image.create_empty(270, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var dy := (y / (h - 1.0) - 0.5) * 2.0
		for x in 270:
			var s := sin(x / 118.0 * TAU + zaad * 2.0 + y * 0.10 + f) * 0.42 + sin(x / 71.0 * TAU + zaad - y * 0.16 - f) * 0.30 + sin(x / 43.0 * TAU + zaad * 3.0 + y * 0.22) * cos(f + zaad) * 0.20
			var t := 0.50 + s * 0.46 - pow(absf(dy - s * 0.35), 1.6) * 0.62
			var stip := 0.05 if (x + y) % 2 else 0.0
			if t < 0.12: continue
			img.set_pixel(x, y, Color(Color("#FAF6EE"), sterk * (0.30 if t + stip < 0.32 else (0.62 if t + stip < 0.54 else 1.0))))
	return Art.Plaat.new(img, 0, -h / 2)

## Slierten van een wilg die net buiten beeld staat, hangend vanaf de bovenrand. breed en hoog in pixels.
static func slierten(p := {}) -> Art.Plaat:
	var b: int = p.get("breed", 60)
	var hoog: int = p.get("hoog", 96)
	var zaad: int = p.get("zaad", 1)
	var img := Image.create_empty(b, hoog, false, Image.FORMAT_RGBA8)
	var rand: Color = Palet.WILG[5].darkened(0.10)
	var n := b / 5
	for laag in 2:
		for i in n:
			var t := (i + 0.5) / n
			var x0 := int(t * b) + Ruis.heel(i, laag, zaad) % 4
			var l := int(hoog * (0.22 + 0.62 * pow(t, 1.3) * (0.55 + 0.45 * Ruis.punt(i, 3 + laag, zaad))) * (1.0 if laag else 0.86))
			for y in l:
				var x := x0 + roundi(sin(y * 0.045 + i) * 1.6)
				var tint := 1 + laag * -1 + int(y > l * 0.55) + Ruis.heel(i, y >> 2, zaad) % 2 + (2 if laag == 0 else 0)
				var k: Color = Palet.WILG[clampi(tint, 0, 5)]
				var w := 2 if y > l - 4 or y % 6 == 5 else 3
				for dx in range(-1, w + 1):
					if x + dx < 0 or x + dx >= b: continue
					if dx < 0 or dx == w:
						if img.get_pixel(x + dx, y).a < 0.5: img.set_pixel(x + dx, y, rand)
					else: img.set_pixel(x + dx, y, k if dx else k.lightened(0.10))
				if y == l - 1: for dx in w: if x + dx < b and x + dx >= 0: img.set_pixel(x + dx, y, rand)
	return Art.Plaat.new(img, 0, 0)

## De oude treurwilg links, in pixels: sluiers van slierten die over elkaar vallen, de voorste het lichtst. 78 x 160; het voetpunt is de stam.
static func wilg_dichtbij(_p := {}) -> Art.Plaat:
	const B := 84
	const H := 164
	const MX := 14.0
	const R := 62.0
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	# de stam
	for y in range(50, H):
		var half := 7.0 + maxf(0.0, (y - 140) * 0.28) + sin(y * 0.11) * 1.0
		var m := 10.0 + sin(y * 0.035) * 4.0
		for x in range(maxi(0, int(m - half)), mini(B, int(m + half) + 1)):
			var t := (x - m) / half
			var i := 3 if t > 0.45 else (4 if t > -0.35 else 5)
			if Ruis.heel(x, y >> 3, 6) % 5 == 0: i += 1
			if y > H - 4 - absf(t) * 3.0 and absf(t) > 0.85: continue
			img.set_pixel(x, y, Palet.HOUT[mini(6, i)])
	# van achter (donker) naar voren (licht)
	var tel := 0
	for laag in 4:
		var n: int = [22, 24, 24, 20][laag]
		for i in n:
			tel += 1
			var u := (i + 0.5) / n * 2.0 - 1.0 + (Ruis.punt(i, laag, 21) - 0.5) * 0.06
			var naar: float = MX + u * R * [1.0, 0.97, 0.86, 0.66][laag]
			var van := MX + u * R * 0.34
			var y0: float = 3.0 + [2.0, 0.0, 5.0, 12.0][laag] + absf(u) * 9.0 + Ruis.punt(i, 9, laag) * 4.0
			var eind: float = 96.0 + [48.0, 30.0, 14.0, -8.0][laag] * (1.0 - 0.35 * absf(u)) + (Ruis.punt(i, 7, laag + 3) - 0.5) * 34.0
			var zwaai := (Ruis.punt(i, 8, laag) - 0.5) * 3.0
			for y in range(int(y0), int(eind)):
				# eerst een boog naar buiten, dan recht naar beneden
				var t := clampf((y - y0) / (18.0 + 34.0 * absf(u)), 0.0, 1.0)
				var x: float = van + (naar - van) * sin(t * PI * 0.5) + sin(y * 0.05 + i) * 0.8 + zwaai * (y - y0) / 100.0
				var over := (y - y0) / (eind - y0)
				var w := 4 if over < 0.75 else (3 if over < 0.92 else 2)
				if t < 1.0: w += int((1.0 - t) * 3.0 * absf(u))
				for dx in w:
					var px := int(x) + dx - w / 2
					if px < 0 or px >= B: continue
					var tint := 3.6 - laag * 0.85 - u * 0.35 + over * 1.1 + (0.7 if dx == 0 else (-0.3 if dx == w - 1 else 0.0)) + (Ruis.punt(i * 7 + dx, y >> 2, laag) - 0.5) * 1.3
					if (y + i * 2) % 7 == 0 and dx > 0: tint += 0.8
					img.set_pixel(px, y, Palet.WILG[clampi(int(tint), 0, 5)])
	_rand(img, Color("#4F7257"))
	return Art.Plaat.new(img, -10, -H + 1)

## Een randje van een pixel om wat er getekend is.
static func _rand(img: Image, k: Color) -> void:
	var bij: Array = []
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var a := x + q.x
				var c := y + q.y
				if a >= 0 and c >= 0 and a < img.get_width() and c < img.get_height() and img.get_pixel(a, c).a > 0.5:
					bij.append(Vector2i(x, y))
					break
	for q: Vector2i in bij: img.set_pixelv(q, k)

## Een pol riet met lisdodden, in pixels; 4 beeldjes die zachtjes wuiven. p: breed, hoog, zaad, n (halmen), sigaren.
static func rietpol(p := {}) -> Art.Plaat:
	var b: int = p.get("breed", 34)
	var hoog: int = p.get("hoog", 46)
	var zaad: int = p.get("zaad", 1)
	var wuif: float = [0.0, 1.0, 0.0, -1.0][int(p.get("beeld", 0)) % 4] * p.get("wuif", 2.0)
	var img := Image.create_empty(b + 12, hoog + 2, false, Image.FORMAT_RGBA8)
	var n: int = p.get("n", 13)
	var sig: int = p.get("sigaren", 3)
	for i in n + sig:
		var is_sig := i >= n
		var u := (Ruis.punt(i, 1, zaad) if not is_sig else (i - n + 0.5) / sig) * b
		var l := int(hoog * (0.40 + 0.45 * Ruis.punt(i, 2, zaad)) if not is_sig else hoog * (0.72 + 0.28 * Ruis.punt(i, 2, zaad)))
		var kant := (Ruis.punt(i, 3, zaad) - 0.5) * (18.0 if not is_sig else 5.0)
		for j in l:
			var t := float(j) / l
			var x := int(6 + u + kant * t * t + wuif * t * t)
			var y := hoog - j - int(4.0 * pow(absf(u / b * 2.0 - 1.0), 2.0))
			if y < 0: break
			if is_sig:
				var zit := t > 0.66 and t < 0.92
				for dx in (4 if zit else 2):
					var px := x + dx - (1 if zit else 0)
					if px < 0 or px >= b + 12: continue
					img.set_pixel(px, y, Palet.HOUT[[6, 5, 4, 4][dx]] if zit else Palet.NAALD[3 if dx else 4])
			else:
				for dx in (3 if t < 0.55 else (2 if t < 0.85 else 1)):
					if x + dx < 0 or x + dx >= b + 12: continue
					img.set_pixel(x + dx, y, Palet.NAALD[clampi(4 - int(t * 2.6) - (1 if dx > 0 and i % 2 else 0) + (1 if i % 3 == 0 else 0), 1, 5)])
	_rand(img, Palet.NAALD[5].darkened(0.12))
	return Art.Plaat.new(img, -b / 2 - 6, -hoog + 2)
