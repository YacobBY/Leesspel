# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## EEN ROND DIER. In voxels wordt een groot rond dier op deze maat een doos met treden. Wie hiervan erft bouwt in `model()` geen voxels
## maar gladde vormen (_bol, _staf, _blad, _bus) die in elkaar overvloeien; per pixel wordt gekeken welke vorm je daar ziet. Tinten,
## omlijning en ogen zijn die van de andere dieren. Vormen in dezelfde groep `g` horen bij elkaar (`vloei` = hoe zacht ze overlopen);
## tussen twee groepen komt een lijntje waar de een voor de ander langs gaat. De kop heet altijd "kop".
## Maten: het raster van dier.gd, vanaf het voetpunt: x naar voren, y omhoog (0 = vloer), z opzij (+ = de kant die je ziet).
## Verplicht in model(): _wijs("oog_ver"), _wijs("oog"), _wijs("bek") en _wijs("rug"). Zitten, liggen en springen doe je zelf.
## Voorbeelden: dieren/beer.gd (rechtop) en dieren/olifant.gd (op vier poten).

# --------------------------------------------------------------------- vormen verzamelen

var _vorm: Array = []             ## {a, b, ra, rb} staaf of {inv, r} bol; altijd k (kleur), g (groep), vloei, m en straal (omhulling)
var _vlek: Array = []             ## [inv, r, kleur, groep]: kleurt wat erin valt
var _ruim: Array[Vector3] = []    ## tot hier moet er plaats zijn voor losse pixels
var _punt := {}                   ## punten om iets in pixels op te tekenen
var _T := Transform3D.IDENTITY    ## alles hierna staat ten opzichte van dit stelsel

func _bol(m: Vector3, r: Vector3, k: Color, g: String, vloei := 0.0, hoek := Vector3.ZERO) -> void:
	var t := _T * Transform3D(Basis.from_euler(hoek), m)
	_vorm.append({"inv": t.affine_inverse(), "r": r, "k": k, "g": g, "vloei": vloei, "m": t.origin, "straal": maxf(r.x, maxf(r.y, r.z)) + vloei * 0.3})

func _staf(a: Vector3, b: Vector3, ra: float, rb: float, k: Color, g: String, vloei := 0.0) -> void:
	a = _T * a
	b = _T * b
	_vorm.append({"a": a, "b": b, "ra": ra, "rb": rb, "k": k, "g": g, "vloei": vloei, "m": (a + b) * 0.5, "straal": a.distance_to(b) * 0.5 + maxf(ra, rb) + vloei * 0.3})

## Een plat blad (oor): langs = lengterichting, dwars = breedterichting, r = halve lengte, breedte en dikte.
func _blad(m: Vector3, langs: Vector3, dwars: Vector3, r: Vector3, k: Color, g: String, vloei := 0.0) -> void:
	var t := _T * Transform3D(_vlak(langs, dwars), m)
	_vorm.append({"inv": t.affine_inverse(), "r": r, "k": k, "g": g, "vloei": vloei, "m": t.origin, "straal": maxf(r.x, maxf(r.y, r.z)) + vloei * 0.3})

static func _vlak(langs: Vector3, dwars: Vector3) -> Basis:
	langs = langs.normalized()
	dwars = (dwars - langs * dwars.dot(langs)).normalized()
	return Basis(langs, dwars, langs.cross(dwars))

## Een ronde schijf of bus (hoed): `half_` = halve hoogte, ro en rb = straal onder en boven, `rond` = hoe rond de rand is.
func _bus(m: Vector3, half_: float, ro: float, rb: float, k: Color, g: String, rond := 0.5) -> void:
	var t := _T * Transform3D(Basis.IDENTITY, m)
	_vorm.append({"bus": t.affine_inverse(), "h": half_, "ro": ro, "rb": rb, "rond": rond, "k": k, "g": g, "vloei": 0.0, "m": t.origin, "straal": maxf(half_, maxf(ro, rb)) + 1.0})

func _kleur(m: Vector3, r: Vector3, k: Color, g: String, hoek := Vector3.ZERO) -> void:
	_vlek.append([(_T * Transform3D(Basis.from_euler(hoek), m)).affine_inverse(), r, k, g])

func _wijs(naam: String, q: Vector3) -> void: _punt[naam] = _T * q

## Draaien: knik = voorover, draai = het gezicht naar de kijker, scheef = opzij.
static func _stelsel(m: Vector3, knik := 0.0, draai := 0.0, scheef := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -draai) * Basis(Vector3.BACK, -knik) * Basis(Vector3.RIGHT, scheef), m)

# ------------------------------------------------------------------------- het beeld

var groot := 1.0                   ## 1 = de maten van het raster; een dier zet hem in _init(). Ogen en neus zijn pixels en blijven even groot
var SX: float:                     ## kunstpixels per maat opzij (Art.S op Maat.MAAT) en omhoog (Art.HG op Maat.MAAT)
	get: return 1.5 * groot
var SY: float:
	get: return 0.75 * groot

func _bouw(naam: String) -> Dictionary:
	if _kas[0] == naam: return _kas[1]
	p = houding(naam).duplicate()
	hx = int(p["hx"])
	hy = int(p["hy"])
	_vorm = []
	_vlek = []
	_punt = {}
	_ruim = []
	_T = Transform3D.IDENTITY
	model()
	var voet := Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y))
	var merken := {}
	for m: String in ["bek", "rug"]: merken[m] = voet + _punt[m] * Maat.MAAT * groot
	_kas = [naam, {"v": [], "ogen": [_punt["oog_ver"], _punt["oog"]], "merken": merken, "zicht": {}}]
	return _kas[1]

## Van een punt naar de pixel in aanzicht 0 (van voren) of 1 (van achteren); richting 3 en 2 zijn daarvan het spiegelbeeld.
func _naar(q: Vector3, zicht: int) -> Vector3:
	if zicht == 1: q = Vector3(q.z, q.y, -q.x)
	return Vector3((q.x - q.z) * SX, (q.x + q.z - 2.0 * q.y) * SY, (q.x + q.y + q.z) / 3.0)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var m := _bouw(naam)
	var zicht := 0 if rot in [0, 3] else 1
	if not m["zicht"].has(zicht): m["zicht"][zicht] = _kijk(zicht)
	return _teken(m["zicht"][zicht], zicht, rot in [2, 3])

## Wat zie je in elke pixel: {doos, wie (vorm), n (normaal), t (diepte), dicht (0..1: hoe diep in een plooi)}.
func _kijk(zicht: int) -> Dictionary:
	var draai := Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), Vector3.ZERO) if zicht == 1 else Transform3D.IDENTITY
	var terug := draai.affine_inverse()
	var vs: Array = []
	var groepen := {}
	var doos := Rect2()
	for q: Dictionary in _vorm:
		var w := q.duplicate()
		if q.has("inv"): w["inv"] = q["inv"] * terug
		elif q.has("bus"): w["bus"] = q["bus"] * terug
		else:
			w["a"] = draai * (q["a"] as Vector3)
			w["b"] = draai * (q["b"] as Vector3)
		if not groepen.has(q["g"]): groepen[q["g"]] = groepen.size()
		w["gn"] = groepen[q["g"]]
		var c := _naar(q["m"], zicht)
		var r: float = q["straal"]
		w["vlak"] = Rect2(c.x - r * 2.3 - 1, c.y - r * 2.0 - 1, r * 4.6 + 2, r * 4.0 + 2)
		w["t0"] = (q["m"] as Vector3).y - r          # langs een kijklijn loopt t gelijk op met y
		w["t1"] = (q["m"] as Vector3).y + r
		doos = w["vlak"] if vs.is_empty() else doos.merge(w["vlak"])
		vs.append(w)
	var vlekken: Array = []
	for q in _vlek: vlekken.append([q[0] * terug, q[1], q[2], groepen.get(q[3], -1)])
	for q: Vector3 in _ruim: doos = doos.expand(Vector2(_naar(draai * q, zicht).x, _naar(draai * q, zicht).y))
	var x0 := floori(doos.position.x)
	var y0 := floori(doos.position.y)
	var b := ceili(doos.end.x) - x0
	var h := ceili(doos.end.y) - y0
	var kl: Array = []
	var gr := PackedInt32Array()
	var n := PackedVector3Array()
	var t_ := PackedFloat32Array()
	var plooi := PackedFloat32Array()
	kl.resize(b * h)
	gr.resize(b * h)
	gr.fill(-1)
	n.resize(b * h)
	t_.resize(b * h)
	t_.fill(-999.0)
	plooi.resize(b * h)
	const TEGEL := 6
	for ty in range(0, h, TEGEL):
		for tx in range(0, b, TEGEL):
			var hier: Array = []
			var van := -999.0
			var tot := 999.0
			var tegel := Rect2(x0 + tx, y0 + ty, TEGEL, TEGEL)
			for w in vs:
				if not tegel.intersects(w["vlak"]): continue
				hier.append(w)
				van = maxf(van, w["t1"])
				tot = minf(tot, w["t0"])
			if hier.is_empty(): continue
			hier.sort_custom(func(a, c): return a["gn"] < c["gn"])
			for y in range(ty, mini(ty + TEGEL, h)):
				for x in range(tx, mini(tx + TEGEL, b)):
					var u := (x + x0 + 0.5) / SX
					var i := (y + y0 + 0.5) / SY
					var o := Vector3((i + u) * 0.5, 0.0, (i - u) * 0.5)
					var t := van
					var raak := -1
					for _s in 96:
						var d := _veld(hier, o + Vector3(t, t, t))
						if d < 0.04:
							raak = _wie
							break
						t -= maxf(d * 0.55, 0.03)
						if t < tot: break
					if raak < 0: continue
					var q := o + Vector3(t, t, t)
					if q.y < -0.15: continue
					var j := y * b + x
					var w: Dictionary = hier[raak]
					kl[j] = w["k"]
					gr[j] = w["gn"]
					t_[j] = (q.x + q.y + q.z) / 3.0
					var d0 := _veld(hier, q)
					var nn := Vector3(_veld(hier, q + Vector3(0.3, 0, 0)) - d0, _veld(hier, q + Vector3(0, 0.3, 0)) - d0, _veld(hier, q + Vector3(0, 0, 0.3)) - d0).normalized()
					n[j] = nn
					plooi[j] = 1.0 - clampf(_veld(hier, q + nn * 1.6) / 1.6, 0.0, 1.0)
					for f in vlekken:
						if f[3] == w["gn"] and ((f[0] * q) / (f[1] as Vector3)).length_squared() <= 1.0: kl[j] = f[2]
	# hoekpixels en gaatjes van een pixel
	for y in range(1, h - 1):
		for x in range(1, b - 1):
			var j := y * b + x
			var buur := -1
			var tel := 0
			for o: int in [1, -1, b, -b]:
				if gr[j + o] >= 0: tel += 1; buur = j + o
			if gr[j] >= 0 and tel <= 1: gr[j] = -1; t_[j] = -999.0
			elif gr[j] < 0 and tel == 4:
				kl[j] = kl[buur]
				gr[j] = gr[buur]
				n[j] = n[buur]
				t_[j] = t_[buur]
				plooi[j] = plooi[buur]
	return {"x0": x0, "y0": y0, "b": b, "h": h, "kl": kl, "gr": gr, "n": n, "t": t_, "plooi": plooi, "kopgroep": groepen["kop"]}

var _wie := -1                     ## de vorm die _veld het dichtst bij vond

## De afstand tot het dier. Vormen van dezelfde groep vloeien in elkaar over; `vs` staat op groep.
func _veld(vs: Array, q: Vector3) -> float:
	var beste := 1e9
	var som := 1e9
	var groep := -1
	var dicht := 1e9
	var wie := -1
	for i in vs.size():
		var w: Dictionary = vs[i]
		var d: float
		if w.has("inv"):
			var l: Vector3 = w["inv"] * q
			var r: Vector3 = w["r"]
			var a := (l / r).length()
			d = a * (a - 1.0) / maxf((l / (r * r)).length(), 1e-5)
		elif w.has("bus"):
			var l: Vector3 = w["bus"] * q
			var o: Vector2 = Vector2(Vector2(l.x, l.z).length() - lerpf(w["ro"], w["rb"], clampf(l.y / (2.0 * w["h"]) + 0.5, 0.0, 1.0)), absf(l.y) - w["h"]) + Vector2.ONE * w["rond"]
			d = minf(maxf(o.x, o.y), 0.0) + Vector2(maxf(o.x, 0.0), maxf(o.y, 0.0)).length() - w["rond"]
		else:
			var a: Vector3 = w["a"]
			var ab: Vector3 = w["b"] - a
			var s := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-5), 0.0, 1.0)
			d = q.distance_to(a + ab * s) - lerpf(w["ra"], w["rb"], s)
		if w["gn"] != groep:
			if som < beste: beste = som; _wie = wie
			groep = w["gn"]
			som = d
			dicht = d
			wie = i
			continue
		if d < dicht: dicht = d; wie = i
		var k: float = w["vloei"]
		var o := maxf(k - absf(som - d), 0.0)
		som = minf(som, d) - (o * o / (4.0 * k) if k > 0.0 else 0.0)
	if som < beste: beste = som; _wie = wie
	return beste

## Dezelfde tinten als die van de kangoeroe: licht van rechtsboven, in stappen.
static func _toon(k: Color, l: float) -> Color:
	if l > 0.80: return k.lerp(Color.WHITE, 0.20)
	if l > 0.52: return k.lerp(Color.WHITE, 0.10)
	if l > 0.12: return k * Color(0.97, 0.97, 0.97)
	if l > -0.28: return k * Color(0.90, 0.89, 0.92)
	if l > -0.70: return k * Color(0.82, 0.80, 0.88)
	return k * Color(0.74, 0.71, 0.81)

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var b: int = z["b"]
	var h: int = z["h"]
	var gr: PackedInt32Array = z["gr"]
	var t: PackedFloat32Array = z["t"]
	# waar iets voor langs gaat komt een lijntje
	var lijn := {}
	for y in range(1, h - 1):
		for x in range(1, b - 1):
			var i := y * b + x
			if gr[i] < 0: continue
			for o: int in [1, -1, b, -b]:
				if gr[i + o] >= 0 and gr[i + o] != gr[i] and t[i + o] - t[i] > 0.65: lijn[Vector2i(x, y)] = true
	_zeef(lijn, 7)
	var bw := b + 4
	var bh := h + 4
	var kl := PackedInt32Array()
	kl.resize(bw * bh)
	kl.fill(-1)
	var soort := PackedByteArray()
	soort.resize(bw * bh)
	for y in h:
		for x in b:
			var i := y * b + x
			if gr[i] < 0: continue
			var n: Vector3 = z["n"][i]
			if spiegel: n = Vector3(n.z, n.y, n.x)
			var k: Color = z["kl"][i]
			var l := n.y * 0.72 + n.x * 0.52 - n.z * 0.58 - maxf(z["plooi"][i] - 0.35, 0.0) * 0.8
			if k == C["l"]: l = maxf(l, -0.6)
			var c := _toon(k, l) if not lijn.has(Vector2i(x, y)) else k * Color(0.70, 0.66, 0.74)
			kl[(y + 2) * bw + (b - 1 - x if spiegel else x) + 2] = Art.rgb(c)
	var x0: int = z["x0"] if not spiegel else -int(z["x0"]) - b
	var img := Art.naar_beeld(kl, soort, bw, bh, true)
	var dx := x0 - 2
	var dy: int = z["y0"] - 2
	if zicht == 0: _gezicht(img, z, Vector2i(dx, dy), spiegel)
	# strak om het dier heen snijden
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), dx + uit.position.x, dy + uit.position.y)

## Losse streepjes van minder dan `min_` pixels gaan weg.
static func _zeef(lijn: Dictionary, min_: int) -> void:
	var gezien := {}
	for q: Vector2i in lijn.keys():
		if gezien.has(q): continue
		var groep: Array[Vector2i] = [q]
		gezien[q] = true
		var i := 0
		while i < groep.size():
			for x in range(-1, 2):
				for y in range(-1, 2):
					var o := groep[i] + Vector2i(x, y)
					if lijn.has(o) and not gezien.has(o): gezien[o] = true; groep.append(o)
			i += 1
		if groep.size() < min_:
			for o in groep: lijn.erase(o)

# --------------------------------------------------------- ogen, neus en mond, in pixels

func _pix(naam: String, z: Dictionary, o: Vector2i, spiegel: bool) -> Vector2i:
	var q := _naar(_punt[naam], 0)
	return Vector2i(floori(-q.x if spiegel else q.x), floori(q.y)) - o

## Tekent `rijen` met het midden op een punt, alleen waar niets voor dat punt zit.
func _erop(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	var m := _pix(naam, z, o, spiegel)
	var diep := _naar(_punt[naam], 0).z
	for j in rijen.size():
		var b := (rijen[j] as String).length()
		for i in b:
			if rijen[j][i] == ".": continue
			var u := i - b / 2 + schuif.x
			var q := m + Vector2i(-u if spiegel else u, j - rijen.size() / 2 + schuif.y)
			if q.x < 1 or q.y < 1 or q.x >= img.get_width() - 1 or q.y >= img.get_height() - 1: continue
			if not vrij:
				var zx: int = q.x - 2
				if spiegel: zx = z["b"] - 1 - zx
				var zi: int = (q.y - 2) * z["b"] + zx
				if zx < 0 or zx >= z["b"] or q.y < 2 or q.y - 2 >= z["h"] or z["gr"][zi] < 0 or z["t"][zi] > diep + 1.0: continue
			img.set_pixelv(q, kl[rijen[j][i]])

## Neus, bek en wat er verder in pixels hoort; elk dier maakt dit zelf en begint met _ogen_erop().
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void: _ogen_erop(img, z, o, spiegel)

func _ogen_erop(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var ogen: Array = []
	for naam in ["oog_ver", "oog"]:
		var q := _pix(naam, z, o, spiegel)
		ogen.append([q.x, q.y])
	var ogen_img: Image = img.duplicate()
	if int(p["oog"]) != 4: Ogen.teken(ogen_img, "muis", p, C.merged({"b": geg.get("huid", C["b"])}, true), ogen)
	for y in range(2, mini(img.get_height(), z["h"] + 2)):          # wat voor het oog zit blijft ervoor
		for x in range(2, z["b"] + 2):
			var i: int = (y - 2) * z["b"] + (z["b"] + 1 - x if spiegel else x - 2)
			if z["gr"][i] == z["kopgroep"]: img.set_pixel(x, y, ogen_img.get_pixel(x, y))
	var K := {"z": Ogen.OOG, "w": Color.WHITE}
	if int(p["oog"]) == 4:             # schrik: ronde grote ogen (die van de andere dieren worden op deze kop vierkant)
		_erop(img, z, "oog_ver", ["..zz..", ".zwwz.", "zwwwwz", "zwzzwz", "zwzzwz", ".zwwz.", "..zz.."], K, o, spiegel)
		_erop(img, z, "oog", ["..zzz..", ".zwwwz.", "zwwwwwz", "zwwzzwz", "zwwzzwz", ".zwwwz.", "..zzz.."], K, o, spiegel)
