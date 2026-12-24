# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de vuurtoren. Wat in de kamer staat is van voxels; wat buiten voor het raam gebeurt is getekend op een Doek.
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const GEEL: Array = Palet.GEEL
const ROOD: Array = Palet.ROOD
const BLAUW: Array = Palet.BLAUW

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["meeuw"]

static func tabel() -> Dictionary:
	return {"zuil": zuil, "lens": lens, "schijnsel": schijnsel, "deurblad": deurblad, "torenbord": torenbord, "kijker": kijker,
		"laarzen": laarzen, "zeekist": zeekist, "hangmat": hangmat, "visbord": visbord, "visjes": visjes, "vaas": vaas, "bootje": bootje, "walvis": walvis, "meeuw": meeuw, "nest": nest}

# ------------------------------------------------------------------ de zuil met de wenteltrap, en de lamp

const TREDEN := 13
const DRAAI := 35.0            ## graden per tree
const BEGIN := 104.0           ## hier begint de onderste tree: vooraan

static func zuil(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.4, 2, Palet.STEEN[2])
	Vorm.cil(v, 0, 2, 0, 5.4, 37, WIT[0])
	for q in v:
		if q["y"] in [20, 21]: q["k"] = WIT[2]
	for i in TREDEN:
		var y := 2 + i * 3 - (0 if i < TREDEN - 1 else 1)
		var a0 := BEGIN - i * DRAAI
		for x in range(-14, 15):
			for z in range(-14, 15):
				var r := Vector2(x, z).length()
				if r < 4.6 or r > 13.9: continue
				var d := fposmod(a0 - rad_to_deg(atan2(z, x)), 360.0)
				if d > DRAAI + 3.0: continue
				v.append({"x": x, "y": y, "z": z, "k": ROOD[1] if d > 7.0 else ROOD[0]})
				v.append({"x": x, "y": y - 1, "z": z, "k": ROOD[2] if r > 12.6 else ROOD[3]})
	# een koperen leuning op dunne spijlen langs de buitenkant
	for i in range(1, (TREDEN - 1) * 12):
		var t := i / 12.0
		var a := deg_to_rad(BEGIN - t * DRAAI)
		var y := 2.0 + t * 3.0
		if y > 23.0: break
		Vorm.bx(v, cos(a) * 13.2, y + 7, sin(a) * 13.2, 1, 1, 1, GEEL[3])
		if i % 12 == 6: Vorm.bx(v, cos(a) * 13.2, y + 1, sin(a) * 13.2, 1, 6, 1, GEEL[4])
	Vorm.cil(v, 0, 38, 0, 9.4, 1, HOUT[4])
	Vorm.cil(v, 0, 39, 0, 11.0, 2, HOUT[2])
	for q in v:
		if q["y"] == 40 and Vector2(q["x"], q["z"]).length() > 9.6: q["k"] = GEEL[2]
	return v

const LENSHOOG := 25
const KOPER := [8, 18]
## De straal van het glas op hoogte y (voxels boven de voet van de lamp).
static func _glas(y: float) -> float:
	return 5.6 + 3.9 * sin(PI * clampf((y - 1.0) / (LENSHOOG + 1.0), 0.0, 1.0))

## Een pixel van het peertje midden achter het glas, of null.
static func _peer(g: Vector2):
	var d := Vector2(g.x / 9.0, (g.y - 13.0) * 0.72).length()
	return WIT[0] if d < 1.1 else (Palet.LICHT if d < 2.5 else (Palet.LICHT_D if d < 3.2 else null))

static func lens(p := {}) -> Art.Plaat:
	var v: Array = []
	var aan: bool = p.get("aan", false)
	var rij: Array = [Palet.LICHT, Palet.LICHT_D, Palet.LICHT] if aan else [Palet.WATER[0], Palet.WATER[1], Palet.WATER[2]]
	Vorm.cil(v, 0, 0, 0, 7.6, 1, GEEL[4])
	Vorm.cil(v, 0, 1, 0, 6.8, 1, GEEL[3])
	for y in range(2, LENSHOOG):
		var band := absi(y - 13)
		if y in KOPER: Vorm.cil(v, 0, y, 0, _glas(y) + 0.5, 1, GEEL[3])               # drie ringen glas op elkaar, met koper ertussen
		else: Vorm.cil(v, 0, y, 0, _glas(y), 1, rij[1] if band < 4 else (rij[0] if band % 3 != 1 else rij[2]))
	Vorm.cil(v, 0, LENSHOOG, 0, 7.6, 1, GEEL[3])
	for j in 5: Vorm.cil(v, 0, LENSHOOG + 1 + j, 0, 7.4 - j * j * 0.28, 1, ROOD[1 if j else 2])
	Vorm.cil(v, 0, LENSHOOG + 6, 0, 1.4, 3, GEEL[2])
	var pl := Art.bak(v)
	var m := _lenskaart()
	for q: Vector2i in m:
		var c = _peer(m[q])
		if c != null: pl.img.set_pixelv(q - Vector2i(pl.dx, pl.dy), c)
	return pl

## Welk stukje glas zit er op een pixel? Geeft {Vector2i: Vector2(hoek in graden, hoogte)} voor de voorkant van de lens.
static var _kaart := {}
static func _lenskaart() -> Dictionary:
	if not _kaart.is_empty(): return _kaart
	for px in range(-27, 28):
		for i in range((LENSHOOG - 4) * 4):
			var y := 2.0 + i / 4.0
			var r := (_glas(y) + 0.3) * 1.41421356
			var s := (px + 0.5) / 2.0 / r
			if absf(s) > 0.98: continue
			var hk := asin(s)
			var rij := roundi(r * cos(hk) - 2.0 * y)
			var kap := sqrt(maxf(0.0, 118.0 - px * px / 4.0)) - 2.0 * LENSHOOG + 2.0        # wat onder de rode kap valt zie je niet
			if rij > kap: _kaart[Vector2i(px, rij)] = Vector2(rad_to_deg(hk), y)
	return _kaart

## Wat er in de lens te zien is; ligt over `lens` heen. 0 .. 4 = de lens draait rustig rond, 6 = aan, 7 .. 9 = een lichtstipje dat
## heen en weer loopt, 10 .. 13 = de glimworm die erin woont: kijkt, gaapt, gaapt heel erg, en doet zijn licht aan.
static func schijnsel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var m := _lenskaart()
	var img := Image.create_empty(60, 70, false, Image.FORMAT_RGBA8)
	var o := Vector2i(30, 56)
	if k < 5:
		for q: Vector2i in m:
			var g: Vector2 = m[q]
			var d := fposmod(g.x - k * 8.0, 40.0)                       # negen ruiten rondom, met een glans langs elke rand
			if _peer(g) != null: continue
			elif absf(g.y - 8.5) < 1.1 or absf(g.y - 18.5) < 1.1: continue
			elif d < 3.4 or (d > 7.0 and d < 10.0 and absf(g.y - 14.0) < 4.0): img.set_pixelv(q + o, WIT[0])
		return Art.Plaat.new(img, -o.x, -o.y)
	if k == 6 or k == 13:
		for q: Vector2i in m:
			var g: Vector2 = m[q]
			var ring := Vector2(g.x / 9.0, (g.y - 13.0) * 0.8).length()
			img.set_pixelv(q + o, WIT[0] if ring < 3.4 else (Palet.LICHT if ring < 6.5 else Palet.LICHT_D))
	elif k < 10:
		var hk: float = [-38.0, 4.0, 42.0][k - 7]
		for q: Vector2i in m:
			var g: Vector2 = m[q]
			var ring := Vector2((g.x - hk) / 9.0, (g.y - 9.0 - (2.0 if k == 8 else 0.0)) * 0.9).length()
			if _peer(g) != null: img.set_pixelv(q + o, Palet.WATER[1] if g.x > 0.0 else Palet.WATER[2])       # het peertje is uit: het licht loopt weg
			if ring < 1.5: img.set_pixelv(q + o, WIT[0])
			elif ring < 2.6: img.set_pixelv(q + o, Palet.LICHT_D)
	else:
		for q: Vector2i in m: img.set_pixelv(q + o, Palet.LICHT if m[q].y > 6.0 else Palet.LICHT_D)
	if k >= 10:
		# een glimworm met een bontmuts, reusachtig door het dikke glas
		var d := Doek.new(60, 70)
		for s: int in [-1, 1]:
			d.lijn(Vector2(30 + s * 6, 34), Vector2(30 + s * 13, 28), Palet.GRAS[5])
			d.vak(29 + s * 13, 26, 3, 3, GEEL[3])
		d.ei(30, 45, 16.0, 11.5, Palet.GRAS[2])
		d.ei(29, 43.5, 13.5, 8.5, Palet.GRAS[1])
		for s: int in [-1, 1]:                                       # de oorflappen, met een kwastje
			d.vak(29 + s * 15, 50, 2, 5, BLAUW[2])
			d.ei(30 + s * 15, 43, 3.8, 8.0, Bontmuts.BONT[1])
		d.ei(30, 28, 13.0, 9.0, BLAUW[2])
		d.ei(33, 26, 8.0, 6.0, BLAUW[1])
		d.vak(16, 33, 29, 5, Bontmuts.BONT[1])
		d.vak(16, 37, 29, 1, Bontmuts.BONT[2])
		for i in 7: d.vak(18 + i * 4, 34, 1, 3, Bontmuts.BONT[2])
		for s: int in [-1, 1]:
			var x := 30 + s * 8
			match k:
				11:                                                 # een oog half open
					d.ei(x, 43, 3.6, 3.4, WIT[0])
					d.vak(x - 1, 43, 3, 3, OOG)
					d.vak(x - 4, 39, 9, 3 if s < 0 else 5, Palet.GRAS[3])
				13:                                                 # blij: boogjes
					d.lijn(Vector2(x - 3, 44), Vector2(x, 41), OOG, 2)
					d.lijn(Vector2(x, 41), Vector2(x + 3, 44), OOG, 2)
				_: d.vak(x - 3, 43, 7, 2, OOG)
			d.ei(30 + s * 12, 48, 2.6, 1.8, Palet.ROZE[2])
		match k:
			12:
				d.ei(30, 49.5, 5.4, 5.6, OOG)
				d.ei(30, 52, 3.6, 2.6, ROOD[1])
			13:
				d.ei(30, 48, 5.0, 4.6, OOG)
				d.vak(24, 43, 13, 5, Palet.GRAS[1])
				d.vak(27, 50, 7, 2, ROOD[1])
			_: d.vak(28, 49, 4, 2, OOG)
		var g := d.plaat(0, 0)
		for q: Vector2i in m:
			var c := g.img.get_pixelv(q + o)
			if c.a > 0.5: img.set_pixelv(q + o, c)
	return Art.Plaat.new(img, -o.x, -o.y)

# ------------------------------------------------------------------ de deur en het bordje

## Het open deurblad: steekt langs x de kamer in, met een patrijspoort erin.
static func deurblad(_p := {}) -> Array:
	var v: Array = []
	for x in 15:
		for y in 31:
			if y > 24 and Vector2((x - 7.0) / 7.6, (y - 24.0) / 6.6).length() > 1.0: continue
			var k: Color = Palet.MINT[3] if x % 4 != 3 else Palet.MINT[4]
			if x in [0, 14] or y == 0: k = Palet.MINT[4]
			var d := Vector2(x - 7.0, y - 24.0).length()
			if d < 2.5: k = Palet.WATER[0]
			elif d < 3.9: k = GEEL[3]
			for z in 2: v.append({"x": x, "y": y, "z": z, "k": k})
	for y in [5, 19]: Vorm.bx(v, 0, y, 2, 5, 1, 1, GEEL[4])
	Vorm.bx(v, 12, 12, 2, 1, 2, 1, GEEL[2])
	return v

## Het bordje aan de deur: "Niet storen". Streepjes in plaats van letters.
static func torenbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, 0, 11, 7, 1, WIT[0])
	for x in [-5, 5]: Vorm.verf(v, x, x, 0, 6, 0, 0, HOUT[3])
	for y in [0, 6]: Vorm.verf(v, -5, 5, y, y, 0, 0, HOUT[3])
	Vorm.verf(v, -3, 3, 4, 4, 0, 0, HOUT[5])
	Vorm.verf(v, -3, 1, 2, 2, 0, 0, HOUT[5])
	return v

# ------------------------------------------------------------------ spullen van de wachter

## De koperen verrekijker op zijn driepoot, getekend in pixels: een schuine buis is in voxels een maiskolf.
## 0 gewoon, 1 .. 3 schuift steeds verder uit, 4 zakt door, 5 hangt slap naar beneden.
static func kijker(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lang: float = [17.0, 23.0, 29.0, 35.0, 35.0, 35.0][k]
	var o := Vector2(64, 96)
	var d := Doek.new(92, 108)
	for q in [[-17, -7], [12, 3], [-2, 9]]:                    # de poten, met een lichte kant
		d.lijn(o + Vector2(0, -20), o + Vector2(q[0], q[1]), HOUT[5], 3)
		d.lijn(o + Vector2(1, -20), o + Vector2(q[0] + 1, q[1]), HOUT[3], 1)
	# de baan van de buis, van het oogstuk naar de lens
	var baan: Array[Vector2] = []
	for i in int(lang) * 3 + 1:
		var t := i / 3.0
		var w := Vector2(3 - t * 0.55, 9.5 + t * 0.84)
		if k == 4: w = Vector2(3 - t * 0.62, 9.5 + t * 0.95 - t * t * 0.019)
		elif k == 5: w = Vector2(3 - 15.0 * (1.0 - cos(t / 35.0 * PI)) * 0.55, 9.5 + 17.0 * sin(minf(1.0, t / 27.0) * PI) - maxf(0.0, t - 27.0) * 0.8)
		baan.append(o + Vector2(w.x * 2.0, w.x - w.y * 2.0))
	var n := baan.size()
	for y in d.h:
		for x in d.b:
			var hier := Vector2(x, y)
			var bij := 0
			var af := 1e9
			for i in n:
				var e := hier.distance_squared_to(baan[i])
				if e < af:
					af = e
					bij = i
			var langs := (baan[mini(bij + 1, n - 1)] - baan[maxi(bij - 1, 0)]).normalized()
			var ver := hier - baan[bij]
			if (bij == 0 and ver.dot(langs) < -0.8) or (bij == n - 1 and ver.dot(langs) > 0.8): continue
			var deel := float(bij) / (n - 1)
			# drie kokers die in elkaar schuiven, met een ring op elke overgang, en een brede rand om de lens
			var half := 2.6 if deel < 0.30 else (4.0 if deel < 0.62 else 5.2)
			var ring := deel < 0.05 or absf(deel - 0.30) < 0.045 or absf(deel - 0.62) < 0.045 or deel > 0.93
			if ring: half += 1.0
			var dwars := ver.dot(Vector2(-langs.y, langs.x))      # min = links, plus = rechts (waar het licht vandaan komt)
			if absf(dwars) > half: continue
			var u := dwars / half
			var rij: Array = [HOUT[5], HOUT[4], HOUT[3], HOUT[2]] if ring else [GEEL[5], GEEL[4], GEEL[3], GEEL[2]]
			var c: Color = rij[0] if u < -0.6 else (rij[1] if u < -0.2 else (rij[2] if u < 0.25 else rij[3]))
			if u > 0.35 and u < 0.62: c = HOUT[0] if ring else GEEL[0]
			d.punt(x, y, c)
	d.ei(o.x, o.y - 20, 3.4, 3.0, HOUT[5])
	d.ei(o.x + 0.6, o.y - 20.6, 1.6, 1.4, GEEL[2])
	return d.plaat(int(o.x), int(o.y))

## De scheepskist van Dommel: de gedeelde schatkist, maar dan blauw geverfd, en zonder slot: anders zoekt een kind de sleutel.
static func zeekist(_p := {}) -> Array:
	var v := Art.model("schatkist", {}).filter(func(q: Dictionary) -> bool: return q["z"] < 7)
	for q in v:
		var i := HOUT.find(q["k"])
		if i >= 0: q["k"] = BLAUW[clampi(i, 2, 4)]
	return v

## Gele regenlaarzen. 0 staan, 1 links omhoog, 2 rechts omhoog, 3 tenen naar buiten, 4 er kijkt een kuiken uit.
static func laarzen(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for i in 2:
		var y := 3 if k == i + 1 else 0
		var z := -6 + i * 6
		var x := -2 if k != 3 or i == 1 else 0
		Vorm.bx(v, x, y, z, 9, 1, 5, HOUT[5])
		Vorm.bx(v, x, y + 1, z, 8, 2, 5, GEEL[2])
		Vorm.bx(v, x + 8, y + 1, z + 1, 1, 1, 3, GEEL[2])
		Vorm.bx(v, x + 5, y + 3, z + 1, 2, 1, 3, GEEL[2])
		for j in range(3, 9):
			for a in 5:
				for c in 5:
					var rand := a in [0, 4] or c in [0, 4]
					if rand or j < 6: v.append({"x": x + a, "y": y + j, "z": z + c, "k": (GEEL[3] if j > 6 else GEEL[2]) if rand else HOUT[6]})
	if k == 4:
		# een kuiken met een zuidwester op, net zo geel als de laars
		Vorm.ell(v, 0, 12, -4, 3.4, 6.0, 3.8, GEEL[1], {"e": 2.4, "ymin": 7})
		Vorm.bx(v, 3, 11, -5, 3, 1, 3, Palet.HERFST[2])
		Vorm.bx(v, 3, 10, -5, 2, 1, 3, Palet.HERFST[3])
		for z in [-7, -2]:
			Vorm.bx(v, 3, 12, z, 1, 3, 2, WIT[0])
			Vorm.bx(v, 4, 12, z, 1, 2, 1, OOG)
		for z in [-9, 0]: Vorm.bx(v, -1, 8, z, 3, 3, 2, GEEL[2])
		Vorm.cil(v, -1, 17, -4, 4.0, 1, BLAUW[4])
		Vorm.ell(v, -1, 18, -4, 2.8, 2.6, 2.8, BLAUW[3], {"e": 2.4, "ymin": 18})
	return v

const AS := 17.0          ## zo hoog hangen de uiteinden van de hangmat
const HALF := 17.0

## De kleur van de hangmat op een punt in rust; doorzichtig = lucht. Alles wat eraan vastzit draait mee.
static func _mat(x: float, y: float, z: float, vol: bool) -> Color:
	var t := x / HALF
	if absf(t) > 1.0: return Color(0, 0, 0, 0)
	var breed := 6.4 - 3.4 * t * t
	if absf(z) > breed: return Color(0, 0, 0, 0)
	var bodem := AS - 10.5 * (1.0 - t * t) + 2.6 * (z / 6.4) * (z / 6.4)
	var d := y - bodem
	if d >= -0.9 and d < 0.9: return [BLAUW[2], WIT[0], BLAUW[2], WIT[0], BLAUW[2]][posmod(floori((z + 7.0) / 2.6), 5)]
	if not vol or d < 0.0: return Color(0, 0, 0, 0)
	if x > -14 and x < -6 and absf(z) < 4.0 and d < 3.6: return ROOD[1] if d < 2.6 else ROOD[0]
	if x > -3 and x < 12 and d < 2.6: return GEEL[2] if posmod(floori(x + 3), 5) else GEEL[4]
	return Color(0, 0, 0, 0)

## De hangmat van Dommel. 0 rust, 1 en 2 zwaait, 3 op zijn kant, 4 ondersteboven, 5 valt er iets uit, 6 alles ligt op de grond.
static func hangmat(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var a := deg_to_rad([0.0, 32.0, -42.0, 95.0, 180.0, 180.0, 180.0][k])
	var vol := k < 5
	for x in range(-17, 18):
		for y in range(3, 33):
			for z in range(-14, 15):
				var dy := y - AS
				var c := _mat(x, AS + dy * cos(a) + z * sin(a), z * cos(a) - dy * sin(a), vol)
				if c.a > 0.0: v.append({"x": x, "y": y, "z": z, "k": c})
	for s: int in [-1, 1]:
		Vorm.tak(v, Vector3(s * 17, AS, 0), Vector3(s * 23, AS + 4, -1), 0.0, HOUT[2])
		Vorm.tak(v, Vector3(s * 17, AS, 2), Vector3(s * 20, AS + 2, 0), 0.0, HOUT[2])
	if vol: return v
	# kussen, deken, een visgraatje en een bol wol: eerst in de lucht, dan op de grond
	var y0 := 6 if k == 5 else 0
	Vorm.ell(v, -10, y0 + 1.5, 3, 4.4, 2.0, 3.8, ROOD[1], {"e": 3.0, "ymin": y0})
	Vorm.ell(v, 4, y0 + 1, 2, 7.0, 2.4 + y0 * 0.3, 4.6, GEEL[2], {"e": 2.4, "ymin": y0})
	Vorm.ell(v, -1, y0 + 2, 9, 2.6, 2.6, 2.6, Palet.LILA[2], {"e": 2.2, "ymin": y0})
	_graat(v, -14, y0, 12)
	return v

static func _graat(v: Array, x: int, y: int, z: int) -> void:
	Vorm.bx(v, x, y, z - 1, 3, 1, 3, WIT[0])
	Vorm.bx(v, x + 3, y, z, 7, 1, 1, WIT[0])
	for i in [4, 6, 8]: Vorm.bx(v, x + i, y, z - 1, 1, 1, 3, WIT[0])
	Vorm.bx(v, x + 10, y, z - 1, 1, 1, 3, WIT[0])

const GRAAT := ["..........w.....w", ".www..w.w.w..w.ww", "wwkww.w.w.w.w.ww.", "wwwwwwwwwwwwwwww.", "wwwww.w.w.w.w.ww.", ".kww..w.w.w..w.ww", "..........w.....w"]

## Een leeg bordje, met alleen nog een graat: Dommel is gek op vis.
## beeld: 0 rust, 1 de graat lacht en tilt zijn staart op, 2 springt, 3 hangt op zijn kop in de lucht, 4 valt terug.
static func visbord(p := {}) -> Art.Plaat:
	const LACHT := ["...............w.", ".www..w.w.w..w.ww", "wkwkw.w.w.w.w.ww.", "wwwwwwwwwwwwwwww.", "wkkww.w.w.w.w.w..", ".www..w.w.w..w...", "................."]
	var k := int(p.get("beeld", 0))
	var op: int = [0, 0, 9, 20, 11][k]                      # zoveel pixels hangt hij boven het bord
	var d := Doek.new(36, 22 + op)
	d.ei(17.5, 11.5 + op, 15.5, 8.6, BLAUW[3])
	d.ei(17.5, 10.0 + op, 15.5, 8.4, BLAUW[1])
	d.ei(17.5, 10.0 + op, 12.6, 6.4, BLAUW[3])
	var graat: Array = GRAAT if k == 0 else LACHT.duplicate()
	if k in [3, 4]: graat.reverse()
	if op > 0:                                               # los van het bord heeft hij een donkere rand nodig, anders zie je hem niet op het hout
		for q in [[-1, 0], [1, 0], [0, -1], [0, 1]]: d.stempel(graat.map(func(r: String) -> String: return r.replace("w", "B").replace("k", "B")), 9 + q[0], 7 + q[1])
	d.stempel(graat, 9, 7)
	return d.plaat(18, 11 + op)

## Papieren visjes aan een touwtje, helemaal vooraan boven in beeld.
static func visjes(_p := {}) -> Art.Plaat:
	var d := Doek.new(64, 64)
	for q in [[12, 24, GEEL], [32, 42, BLAUW], [51, 18, Palet.MINT]]:
		var x: int = q[0]
		var y: int = q[1]
		d.vak(x, 0, 1, y - 3, HOUT[1])
		d.ei(x, y, 7.4, 4.2, q[2][2])
		d.ei(x, y + 1.6, 5.4, 2.2, q[2][1])
		for i in 5: d.vak(x + 7 + i, y - i, 1, 1 + i * 2, q[2][3])
		d.vak(x - 1, y - 3, 1, 6, q[2][3])
		d.vak(x - 5, y - 1, 2, 2, OOG)
	return d.plaat(32, 1)

## Een bloem, in een pot of (met `fles`) in een groene fles met een opgerold briefje erin.
static func vaas(p := {}) -> Array:
	var v: Array = []
	var fles: bool = p.get("fles", false)
	if fles:
		var g: Array = Palet.MINT
		Vorm.cil(v, 0, 0, 0, 2.9, 7, g[3])
		Vorm.cil(v, 0, 7, 0, 2.2, 1, g[2])
		Vorm.cil(v, 0, 8, 0, 1.2, 3, g[2])
		for q in [[2, 3, -1, 0], [-1, 0, 2, 3]]:                 # het briefje, met een rood lintje
			Vorm.verf(v, q[0], q[1], 1, 5, q[2], q[3], WIT[0])
			Vorm.verf(v, q[0], q[1], 3, 3, q[2], q[3], ROOD[2])
	else:
		for y in 6: Vorm.cil(v, 0, y, 0, 1.8 + sin(PI * (y + 0.6) / 7.0) * 1.5, 1, BLAUW[2] if y != 3 else WIT[0])
		Vorm.cil(v, 0, 6, 0, 2.2, 1, BLAUW[1])
	var y1 := 11 if fles else 7
	Vorm.tak(v, Vector3(0, y1, 0), Vector3(0, y1 + 8, 0), 0.0, Palet.GRAS[5])
	Vorm.bx(v, 1, y1 + 3, 0, 2, 1, 1, Palet.GRAS[3])
	Vorm.bx(v, 0, y1 + 1, 1, 1, 1, 2, Palet.GRAS[3])
	for q in [[0, 2], [0, -2], [2, 0], [-2, 0]]: Vorm.ell(v, q[0], y1 + 9, q[1], 1.5, 1.8, 1.5, Palet.ROZE[2], {"e": 2.4})
	Vorm.bx(v, -1, y1 + 9, -1, 3, 2, 3, GEEL[2])
	return v

# ------------------------------------------------------------------ getekend: door het raam en aan de muur

## Een tekenvel in pixels, met dezelfde omlijning als de voxels.
class Doek:
	var b: int
	var h: int
	var kl := PackedInt32Array()
	func _init(breed: int, hoog: int) -> void:
		b = breed
		h = hoog
		kl.resize(b * h)
		kl.fill(-1)
	func punt(x: int, y: int, k: Color) -> void:
		if x > 0 and y > 0 and x < b - 1 and y < h - 1: kl[y * b + x] = Art.rgb(k)
	func vak(x: int, y: int, br: int, ho: int, k: Color) -> void:
		for i in br: for j in ho: punt(x + i, y + j, k)
	## Ellips; `tot` = onder deze rij niets (de waterlijn).
	func ei(cx: float, cy: float, rx: float, ry: float, k: Color, tot := 999) -> void:
		for y in range(floori(cy - ry), mini(tot, ceili(cy + ry) + 1)):
			for x in range(floori(cx - rx), ceili(cx + rx) + 1):
				if Vector2((x - cx) / rx, (y - cy) / ry).length() <= 1.0: punt(x, y, k)
	func lijn(a: Vector2, c: Vector2, k: Color, dik := 1) -> void:
		var n := int(maxf(absf(c.x - a.x), absf(c.y - a.y))) + 1
		for i in n + 1:
			var q := a.lerp(c, float(i) / n).round()
			vak(int(q.x), int(q.y), dik, dik, k)
	func stempel(rijen: Array, x: int, y: int) -> void:
		for j in rijen.size():
			for i in rijen[j].length():
				if rijen[j][i] != ".": punt(x + i, y + j, Palet.LETTERS[rijen[j][i]])
	## (vx, vy) = het voetpunt op het vel. Water en schuim (zonder rand) komen er daarna pas op.
	func plaat(vx: int, vy: int, na := {}) -> Art.Plaat:
		var s := PackedByteArray()
		s.resize(b * h)
		var img := Art.naar_beeld(kl, s, b, h, true)
		for q: Vector2i in na: if q.x >= 0 and q.y >= 0 and q.x < b and q.y < h: img.set_pixelv(q, na[q])
		return Art.Plaat.new(img, -vx, -vy)

const BOOT := [
	"..........r...", "..........w...", ".....www..k...", ".....wcw.rrr..", ".....www.www..", "r....www.www.r", "RRRRRRRRRRRRRR", ".wwwwwwwwwwww.", ".RRRRRRRRRRR..", "..RRRRRRRRR..."]

static func _schuim(y: int, x0: int, x1: int, k := 0) -> Dictionary:
	var uit := {}
	for x in range(x0, x1):
		uit[Vector2i(x, y + (1 if (x + k) % 6 < 3 else 0))] = Palet.ZEE[0]
		if (x + k) % 5 == 0: uit[Vector2i(x, y + 2)] = Palet.ZEE[1]
	return uit

## Het bootje aan de einder.
static func bootje(_p := {}) -> Art.Plaat:
	var d := Doek.new(36, 44)
	d.stempel(BOOT, 11, 23)
	return d.plaat(18, 34, _schuim(32, 8, 28))

## Onder het bootje komt een walvis boven. 0 een schaduw, 1 zijn rug, 2 hij kijkt, 3 en 4 hij spuit en het bootje danst op de straal.
static func walvis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new(36, 58)
	var na := {}
	if k == 0:
		d.stempel(BOOT, 11, 35)
		na = _schuim(46, 4, 32, 3)
		for q: Vector2i in _schuim(48, 7, 29, 1): na[q] = Palet.ZEE[4]
	else:
		var y: int = [0, 47, 42, 42, 42][k]
		var bl: Array = BLAUW
		d.ei(17, y, 14.5, 9.0, bl[3], 48)
		d.ei(16, y - 1.0, 12.5, 6.6, bl[2], 48)
		if k > 1:
			d.ei(20, y + 6, 10.0, 4.0, bl[0], 48)
			d.lijn(Vector2(4, y - 3), Vector2(1, y - 8), bl[3], 2)
			d.vak(24, y - 1, 2, 2, OOG)
			d.punt(24, y - 1, WIT[0])
			d.lijn(Vector2(26, y + 3), Vector2(30, y + 2), bl[4])
			d.vak(22, y + 2, 2, 1, Palet.ROZE[2])
		var by: int = [0, 28, 23, 4, 6][k]
		d.stempel(BOOT, 9 if k < 4 else 10, by)
		na = _schuim(47, 2, 34, k)
		for x in range(2, 34): na[Vector2i(x, 48)] = Palet.ZEE[0 if (x + k) % 5 else 1]
		if k > 2:
			for j in range(by + 10, 34):
				for x in range(15 - int(j < by + 14), 19 + int(j < by + 14)): na[Vector2i(x, j)] = [Palet.WATER[0], WIT[0], Palet.WATER[1]][(x + j + k) % 3]
			for q in [[-6, 2], [-4, 0], [-3, 1], [5, 0], [7, 1], [9, 3], [-8, 5], [10, 6]]: na[Vector2i(17 + q[0], by + 11 + q[1] + k % 2 * 2)] = WIT[0]
			for q in [[-6, 2], [9, 3]]: na[Vector2i(17 + q[0], by + 12 + q[1] + k % 2 * 2)] = Palet.WATER[1]
	return d.plaat(18, 46, na)

## De meeuw. 0 .. 3 vliegt in de verte, 4 .. 6 komt steeds dichterbij, 7 plat tegen het glas, 8 glijdt omlaag met zijn tong uit.
static func meeuw(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k < 4:
		return [Teken.vel(["SS.........SS", ".Sss.....ssS.", "...sswwwss...", ".....www.....", "............."], {}, -6, -3),
			Teken.vel([".............", "SSss.....ssSS", "..ssswwwsss..", ".....www.....", "............."], {}, -6, -3),
			Teken.vel([".............", ".....www.....", "..ssswwwsss..", "SSs..www..sSS", "S...........S"], {}, -6, -3),
			Teken.vel([".............", "SSss.....ssSS", "..ssswwwsss..", ".....www.....", "............."], {}, -6, -3)][k]
	var grijs: Color = Palet.STEEN[2]
	if k < 7:
		var m: float = [0.42, 0.66, 0.92][k - 4]
		var d := Doek.new(36, 40)
		var op := -1.0 if k % 2 == 0 else 0.6
		for s: int in [-1, 1]:
			for i in int(15 * m): d.vak(18 + s * i, int(20 + op * i * 0.45 - 2 * m), 1, maxi(1, int((5.0 - i / m * 0.24) * m)), grijs if i < 11 * m else OOG)
		d.ei(18, 20, 5.5 * m, 6.5 * m, WIT[0])
		d.ei(18, 14 + 2 * (1 - m), 4.6 * m, 4.4 * m, WIT[0])
		d.vak(17, int(15 + (1 - m)), 2 + int(m > 0.6), 1 + int(m > 0.6), GEEL[3])
		if k > 4: for s in [-1, 1]: d.vak(18 + s * int(3 * m) - int(s < 0) * 0, int(12 + 2 * (1 - m)), 1, 1 + int(k > 5), OOG)
		return d.plaat(18, 20)
	# tegen het glas: vleugels uit, wangen plat, pootjes gespreid
	var d := Doek.new(36, 44)
	for s: int in [-1, 1]:
		for i in 14:                                            # de vleugels plat omhoog tegen de ruit
			var x := 18 + s * mini(i + 2, 13) - int(s < 0)
			var y := 24 - i * 2
			d.vak(x - (2 if s < 0 else 0), y, 3, 7 - i / 4, grijs if i < 11 else OOG)
	d.ei(17.5, 24, 8.5, 10.0, WIT[0])
	d.ei(17.5, 13, 9.0, 7.4, WIT[0])
	d.ei(17.5, 27, 5.5, 5.0, WIT[1])
	for s: int in [-1, 1]:
		d.ei(17.5 + s * 5.0, 11, 2.2, 2.4, Palet.WATER[0])
		d.punt(int(17.5 + s * 4.0) + int(s > 0), 11 if s < 0 else 12, OOG)
		d.punt(int(17.5 + s * 4.0) + int(s > 0), 12 if s < 0 else 11, OOG)
		d.lijn(Vector2(17 + s * 4, 33), Vector2(17 + s * 5, 36), GEEL[4])
		for t in [-1, 0, 1]: d.lijn(Vector2(17 + s * 5, 36), Vector2(17 + s * 5 + t * 2, 39), GEEL[3])
	d.ei(17.5, 16, 4.2, 2.2, GEEL[2])
	d.lijn(Vector2(14, 16), Vector2(21, 16), GEEL[4])
	if k == 8: d.vak(17, 17, 2, 4, Palet.ROZE[2])
	return d.plaat(18, 22)

## Een plankje boven de deur met een nest. 0 alleen het nest, 1 .. 3 een, twee, drie jonge zwaluwen, 4 ze gapen alle drie.
static func nest(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := Doek.new(44, 46)
	var n: int = [0, 1, 2, 3, 3][k]
	d.ei(22, 28, 14.0, 4.0, HOUT[6])                          # het gat van het nest
	for i in 3:
		var x: int = [22, 13, 31][i]
		var wakker: bool = i < n
		if p.get("leeg", false):
			if i == 0:
				d.vak(17, 17, 11, 13, Palet.PLEISTER[0])
				d.vak(17, 17, 11, 1, Palet.PLEISTER[3])
				for r in 3: d.vak(19, 20 + r * 3, 7 - r % 2 * 2, 1, Palet.LILA[4])
			continue
		var y := (16 if i == 0 else 18) if wakker else 28
		if wakker: d.ei(x, y + 7, 4.6, 5.0, Palet.PLEISTER[1])
		d.ei(x, y, 5.0 if wakker else 4.0, 5.0 if wakker else 4.4, BLAUW[4])
		d.lijn(Vector2(x - 1, y - 6), Vector2(x - 2, y - 8), BLAUW[4])
		d.lijn(Vector2(x + 1, y - 6), Vector2(x + 2, y - 7), BLAUW[4])
		if not wakker: continue
		d.ei(x, y + 2.0, 4.0, 3.0, Palet.PLEISTER[0])
		for s: int in [-1, 1]: d.vak(x - 1 + s * 2 + int(s > 0), y, 2, 1, OOG)
		if k == 4:
			d.ei(x, y + 4, 2.6, 2.6, GEEL[2])
			d.ei(x, y + 4, 1.4, 1.5, ROOD[2])
		else: d.vak(x - 1, y + 2, 3, 2, GEEL[3])
	for y in range(28, 38):                                   # de voorkant: een komvorm van takjes
		var half := 15.0 - (y - 28) * (y - 28) * 0.085
		for x in range(int(22 - half), int(22 + half) + 1): d.punt(x, y, HOUT[3])
	for i in 22:
		var x := 8 + (i * 11) % 27
		var y := 28 + (i * 7) % 9
		d.lijn(Vector2(x, y), Vector2(x + 5, y + (i % 3) - 1), HOUT[[1, 5, 2, 4][i % 4]])
	for q in [[6, 28, 2, 25], [37, 28, 42, 26], [8, 31, 4, 31], [35, 31, 40, 32], [30, 28, 34, 24]]: d.lijn(Vector2(q[0], q[1]), Vector2(q[2], q[3]), HOUT[4])
	d.vak(3, 37, 38, 3, HOUT[2])
	d.vak(3, 39, 38, 1, HOUT[4])
	for x in [8, 33]:
		d.lijn(Vector2(x, 40), Vector2(x, 43), HOUT[4], 2)
	return d.plaat(22, 40)
