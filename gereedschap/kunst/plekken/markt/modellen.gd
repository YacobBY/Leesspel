# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de markt: de gevels, de put, de kramen, de hoedenkar, en de grapjes die daarin zitten.
## Alles met een voorkant kijkt naar +z (linksonder); met "om": true naar +x (rechtsonder).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Helm := preload("res://kern/mol_helm.gd")
const Rijden := preload("res://voorwerpen/rijden.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["duif", "vlag", "slinger", "rook", "vlinder", "ballonnen", "molentje"]

static func tabel() -> Dictionary:
	return {"gevel": gevel, "luiken": luiken, "marktput": marktput, "haan": haan, "kraam": kraam, "kazen": kazen, "hoedenkar": hoedenkar,
		"feestbord": feestbord, "gulzig": gulzig, "duif": duif, "vlag": vlag, "slinger": slinger, "rook": rook, "drup": drup,
		"vlinder": vlinder, "ballonnen": ballonnen, "molentje": molentje, "hoopje": preload("res://erbij/_modellen.gd").hoopje}

static func _om(v: Array, p: Dictionary) -> Array:
	return Vorm.draai(v) if p.get("om", false) else v

## Een plat plaatje van voxels: regels letters, `kl` geeft per letter een kleur of [kleur, z, dik]. Linksonder in (x, y).
static func _plat(v: Array, rijen: Array, x: int, y: int, z: int, kl: Dictionary) -> void:
	for j in rijen.size():
		var r: String = rijen[j]
		for i in r.length():
			var k = kl.get(r[i])
			if k == null: continue
			if k is Array: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z + k[1], 1, 1, k[2], k[0])
			else: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z, 1, 1, 1, k)

## Twee grote ogen, op elke zijde van een kop een: je ziet ze allebei. Naar de hoek toe lopen ze op, anders kijkt hij boos.
## `voor` = hoe ver naar voren, `van` = de buitenkant van het oog, b en h de maat. pupil: 1 groot, 2 klein (schrik). dz: de kop staat zoveel scheef.
static func _ogen(v: Array, voor: int, van: int, b: int, y: int, h: int, pupil: int, dz := 0) -> void:
	for i in b:
		var op := (i + 1) / 2
		var y0 := y + op
		var hoog := h if i > 0 and i < b - 1 or b < 4 else h - 1
		for j in hoog:
			var k: Color = WIT[0]
			if pupil == 1 and i >= b - 2 and j < 2 or pupil == 2 and i == b / 2 and j == 1: k = OOG
			Vorm.bx(v, voor, y0 + j, van + i, 1, 1, 1, k)
			Vorm.bx(v, van + i + dz, y0 + j, voor - dz, 1, 1, 1, k)

# ------------------------------------------------------------------ gevels

## Een huis van het plein: de voorkant staat op z = 0, breed langs x, het lijf erachter (z onder nul).
## breed, hoog (muur), top ("trap" "klok" "tuit"), muur, dak, luik (rijen uit Palet), soort ("bakker" "post" "" ), nacht (ramen aan), zaad.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 28)
	var h: int = p.get("hoog", 40)
	var vorm: String = p.get("top", "trap")
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik: Array = p.get("luik", Palet.MINT)
	var nacht: bool = p.get("nacht", false)
	var zaad: int = p.get("zaad", 1)
	var diep := 15
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		var y := h + _top(vorm, x, b)
		tops.append(y)
		hoogst = maxi(hoogst, y)
	# het dak achter de gevel, met de nok naar achteren
	var nok := hoogst - 4
	for z in range(-diep, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			var k: Color = dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2]
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, k)
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 16, z, 1, h - 4 if z > -3 else 12, 1, muur[2])
	# de voorkant
	for x in b:
		for y in tops[x]:
			var k: Color = muur[1]
			if y < 4: k = Palet.STEEN[3 if (x + zaad) % 6 == 0 or y == 3 else 2]
			elif Ruis.vlek(x + zaad * 40, y, 10.0, zaad) < 0.30: k = muur[1].lerp(muur[2], 0.55)
			elif y % 4 == 1 and Ruis.punt(x / 3, y, zaad) < 0.10: k = muur[2]
			v.append({"x": x, "y": y, "z": 0, "k": k})
		# witte rand op de top, een voxel naar voren
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	# een klein rond raampje boven in de top
	if hoogst - h > 9:
		for x in b:
			for y in range(h, hoogst):
				var d := Vector2(x - c, y - h - 4.0).length()
				if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, _glas(nacht, x, y))
				elif d < 3.4: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.has("muis"):                                       # een deurtje voor de muizen, met een eigen stoepje
		Vorm.bx(v, p["muis"], 4, 1, 5, 8, 1, WIT[0])
		Vorm.bx(v, int(p["muis"]) + 1, 4, 1, 3, 6, 1, Palet.ROOD[2])
		Vorm.bx(v, int(p["muis"]) + 3, 6, 2, 1, 1, 1, Palet.GEEL[2])
		Vorm.bx(v, int(p["muis"]) - 1, 2, 1, 7, 2, 2, Palet.STEEN[1])
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 12, 5, Palet.BAKSTEEN[2])
		Vorm.bx(v, b - 8, h + 10, -11, 7, 2, 7, Palet.STEEN[2])
	match p.get("soort", ""):
		"bakker": _bakker(v, b, nacht)
		"post": _post(v, b, luik, nacht)
		"uil": _uilhuis(v, b, luik, nacht)
		_:
			_deur(v, b - 14, luik, nacht)
			_raam(v, 6, 9, 8, 10, luik, nacht)
			_raam(v, 7, 27, 7, 9, luik, nacht)
			if b > 24: _raam(v, b - 12, 27, 7, 9, luik, nacht)
	return _om(v, p)

static func _top(vorm: String, x: int, b: int) -> int:
	var r := mini(x, b - 1 - x)
	match vorm:
		"trap": return mini(r / 3, (b / 2 - 3) / 3) * 4
		"klok":
			var t := (r + 1.0) / (b / 2.0)
			if t < 0.34: return roundi(1 + t * 6.0)
			return roundi(4.0 + 11.0 * sqrt(clampf((t - 0.34) / 0.60, 0.0, 1.0)))
		"tuit": return mini(r + 1, b / 2 - 2)
	return 0

static func _glas(nacht: bool, x: int, y: int) -> Color:
	if nacht: return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Palet.BLAUW[0] if posmod(x - y, 7) in [0, 1] else Palet.BLAUW[1]

## Raam met kruis, vensterbank en (als `luik` er is) twee open luiken met een ruit erin.
static func _raam(v: Array, x: int, y: int, b: int, h: int, luik, nacht: bool, bloem := false) -> void:
	Vorm.bx(v, x - 1, y - 1, 1, b + 2, h + 2, 1, WIT[0])
	for i in b:
		for j in h:
			if i == b / 2 or j == h * 2 / 3: continue
			Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, _glas(nacht, x + i, y + j))
	Vorm.bx(v, x - 1, y - 2, 1, b + 2, 1, 2, WIT[1])
	if luik != null:
		for x0 in [x - 5, x + b + 1]: _luik(v, x0, y - 1, 4, h + 2, luik)
	if bloem:
		Vorm.bx(v, x - 1, y - 3, 2, b + 2, 3, 2, Palet.HOUT[3])
		for i in b + 2: Vorm.bx(v, x - 1 + i, y, 2 + i % 2, 1, 1 + int(i % 3 == 0), 1, [Palet.LOOF[3], Palet.ROOD[1], Palet.LOOF[2], Palet.ROZE[1]][Ruis.heel(i, x, 2) % 4])

static func _luik(v: Array, x: int, y: int, b: int, h: int, rij: Array) -> void:
	Vorm.bx(v, x, y, 1, b, h, 1, rij[3])
	for i in range(1, b - 1):
		for j in range(1, h - 1):
			if j != h / 2: Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, rij[2])

static func _deur(v: Array, x: int, rij: Array, nacht: bool, b := 12) -> void:
	Vorm.bx(v, x, 0, 1, b, 25, 1, WIT[0])
	Vorm.bx(v, x + 1, 0, 1, b - 2, 19, 1, rij[3])
	for i in range(1, b - 3):
		for j in range(2, 17):
			if j in [8, 9] or i == (b - 2) / 2: continue
			Vorm.bx(v, x + 1 + i, j, 1, 1, 1, 1, rij[2])
	for i in b - 2:                                         # bovenlicht
		for j in 3: Vorm.bx(v, x + 1 + i, 20 + j, 1, 1, 1, 1, _glas(nacht, i, j))
	Vorm.bx(v, x + b - 4, 9, 2, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, x - 1, 0, 1, b + 2, 1, 4, Palet.STEEN[1])

## De bakkerij: een roze luifel over de hele breedte, etalage met brood, een grote krakeling, en een deurtje voor de muizen.
static func _bakker(v: Array, b: int, nacht: bool) -> void:
	_deur(v, 1, Palet.ROZE, nacht)
	var x0 := 20
	var br := b - x0 - 2
	Vorm.bx(v, x0 - 1, 5, 1, br + 2, 17, 1, WIT[0])
	for i in br:
		for j in range(8, 21): Vorm.bx(v, x0 + i, j, 1, 1, 1, 1, Palet.LICHT if nacht else (Palet.GEEL[0] if posmod(i - j, 9) in [0, 1] else Palet.PLEISTER[2]))
	Vorm.bx(v, x0 - 1, 6, 1, br + 2, 2, 3, Palet.HOUT[2])
	for q in [[0, 2, 2], [3, 2, 1]]:                        # broden op de plank
		Vorm.bx(v, x0 + q[0], 8, 2, q[1], 2 + q[2], 1, Palet.HERFST[2])
		Vorm.bx(v, x0 + q[0], 9 + q[2], 2, q[1], 1, 1, Palet.HERFST[1])
	for z in range(1, 7):                                   # luifel
		var y := 28 - (z - 1) * 2 / 3
		for x in b:
			var kl: Color = Palet.ROZE[2] if (x + 1) / 4 % 2 == 0 else WIT[0]
			Vorm.bx(v, x, y, z, 1, 1, 1, kl)
			if z == 6:
				Vorm.bx(v, x, y - 2, z, 1, 2, 1, kl)
				if (x + 1) % 4 in [1, 2]: Vorm.bx(v, x, y - 3, z, 1, 1, 1, kl)
	_plat(v, ["...ooo...ooo...", "..oOwOo.oOwOo..", ".oOO.OOoOO.OOo.", ".oO...OwO...Oo.", "oOO...OOO...OOo", "oO...OO.OO...Oo", "oOw.OO...OO.wOo", "oOOOO.....OOOOo",
		".oOOO.....OOOo.", "..OOwOOOOOwOO..", "....OOOOOOO...."], b / 2 - 7, 32, 1, {"o": Palet.HERFST[2], "O": Palet.HERFST[3], "w": WIT[0]})

static func _krakeling(v: Array, cx: int, cy: int, z: int) -> void:
	var beeld := ["..ooo...ooo..", ".oOOOo.oOOOo.", "oOO.OOoOO.OOo", "oO...OOO...Oo", "oO..OO.OO..Oo", "oOOOO...OOOOo", ".oOO.....OOo.", "..OOO...OOO..", "...oOOOOOo..."]
	for j in beeld.size():
		for i in 13:
			var c: String = beeld[j][i]
			if c == ".": continue
			Vorm.bx(v, cx - 6 + i, cy + 4 - j, z, 1, 1, 2, Palet.GEEL[2] if c == "o" else Palet.GEEL[3])

## Het postkantoor: een brede blauwe deur, een raam, en een groot bord met een brief.
static func _post(v: Array, b: int, luik: Array, nacht: bool) -> void:
	_deur(v, 4, luik, nacht, 13)
	_raam(v, 21, 9, 6, 11, null, nacht)
	Vorm.bx(v, 0, 26, 1, b, 1, 2, WIT[1])
	Vorm.bx(v, 5, 29, 1, 19, 12, 1, Palet.BLAUW[4])
	Vorm.bx(v, 6, 30, 2, 17, 10, 1, WIT[0])
	for i in 9:                                             # de klep van de brief
		for x in [6 + i, 22 - i]:
			var y := 39 - i * 2 / 3
			Vorm.bx(v, x, y, 2, 1, 40 - y, 1, WIT[1])
			Vorm.bx(v, x, y, 2, 1, 1, 1, WIT[4])
	_plat(v, ["r.r", "rrr", ".r."], 13, 32, 3, {"r": Palet.ROOD[2]})

## Het smalle huis van de uil: beneden een deur, boven dichte luiken (die zijn een los ding: "luiken").
static func _uilhuis(v: Array, b: int, luik: Array, nacht: bool) -> void:
	_deur(v, b - 14, luik, nacht)
	Vorm.bx(v, 0, 26, 1, b, 1, 1, WIT[1])

## De luiken van het smalle huis, met de uil erachter. 0 dicht, 1 op een kier, 2 open: hij slaapt, 3 hij kijkt, 4 hij gaapt.
static func luiken(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var rij: Array = p.get("luik", Palet.BLAUW)
	Vorm.bx(v, -1, -1, 0, 16, 15, 1, WIT[0])
	Vorm.bx(v, -1, -2, 0, 16, 1, 3, WIT[1])
	if k < 2:
		var kier := 1 if k == 1 else 0
		Vorm.bx(v, 0, 0, 0, 14, 13, 1, Palet.GROT[5])
		for x in [0, 7 + kier]:
			var br := 7 - kier
			_luik(v, x, 0, br, 13, rij)
			_plat(v, [".ww..", "ww...", "ww...", "ww..w", ".www."] if x > 0 else ["..w..", "wwwww", ".www.", ".w.w."], x + 1, 7 if x > 0 else 8, 1, {"w": Palet.GEEL[1]})
		Vorm.bx(v, 6, 0, 1, 1, 13, 1, Palet.GROT[5] if kier else rij[4])
		if kier:
			Vorm.bx(v, 6, 7, 1, 1, 2, 1, WIT[0])
		return _om(v, p)
	Vorm.bx(v, 0, 0, 0, 14, 13, 1, Palet.GROT[4])
	for x in [-6, 15]: _luik(v, x, 0, 5, 13, rij)
	var h: Array = Palet.HOUT
	var kl := {"r": Palet.LILA[3], "w": Palet.LILA[1], "b": [Palet.GEEL[2], 0, 2], "a": h[4], "h": h[1], "y": [Palet.GEEL[3], 0, 2], "l": h[0], "Z": h[3],
		"o": [WIT[0], 0, 2], "k": [OOG, 0, 2], "m": Palet.ROOD[3]}
	var ogen: Array = [["hhhhhhhhhh", "hhhhhhhhhh", "hkkkhhkkkh", "hhhhhhhhhh"], ["hooohhoooh", "ookohhokoo", "ookohhokoo", "hooohhoooh"], ["hhhhhhhhhh", "hkkkhhkkkh", "hhhhhhhhhh", "hhhhhhhhhh"]][k - 2]
	var bek: Array = [["ahhhyyhhha", "aahhyyhhaa"], ["ahhhyyhhha", "aahhyyhhaa"], ["ahhyyyyhha", "aahymmyhaa"]][k - 2]
	_plat(v, ["....rrr...", "..rrrrrr..", ".rrrrrrrr.", "wwwwwwwwbb"] + ogen + bek + ["aalZllZlaa", "aallZllZaa", "aalZllZlaa"], 2, 0, 1, kl)
	return _om(v, p)

# ------------------------------------------------------------------ de put

## De put midden op het plein: twee ronde treden, een muurtje van keien en een puntdak op vier palen. Het water zit laag.
## beeld: 0 emmer hangt, 1 emmer zakt weg, 2 plons, 3 er komt iets paars boven, 4 en 5 een inktvis op de rand, die zwaait.
static func marktput(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 14.0, 2, Palet.STEEN[1])
	for q in v:
		var d := Vector2(q["x"], q["z"]).length()
		if q["y"] == 0: q["k"] = Palet.STEEN[2]
		elif int(rad_to_deg(Vector2(q["x"], q["z"]).angle()) + 360) % 30 < 5 and d > 10.0: q["k"] = Palet.STEEN[2]
	if p.get("tulpen", false):                              # lente (jaargetijden.gd): bloemen op de stoep rond de put
		for i in 24:
			var h := TAU * i / 24.0
			var m := Vector2i(roundi(cos(h) * 12.0), roundi(sin(h) * 12.0))
			var kl: Array = [Palet.ROOD, Palet.GEEL, Palet.ROZE, Palet.WITHOUT][i % 4]
			Vorm.bx(v, m.x, 2, m.y, 1, 3 + i % 2, 1, Color("#578C63"))
			Vorm.bx(v, m.x + 1, 2, m.y, 1, 2, 1, Color("#8ABF74"))
			Vorm.bx(v, m.x, 5 + i % 2, m.y, 2, 2, 2, kl[2 if kl != Palet.WITHOUT else 0])
			Vorm.bx(v, m.x, 7 + i % 2, m.y, 1, 1, 1, kl[1])
	for x in range(-10, 11):
		for z in range(-10, 11):
			var d := Vector2(x, z).length()
			if d > 10.4: continue
			if d < 7.2:
				Vorm.bx(v, x, 7, z, 1, 1, 1, Palet.WATER[4] if (x + z * 2 + 40) % 9 > 1 else Palet.WATER[2])
				continue
			var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
			for y in range(2, 13):
				var laag := (y - 2) / 4
				var voeg := (y - 2) % 4 == 3 or fposmod(a + laag * 17.0, 34.0) < 5.0
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[4] if voeg else [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1]][Ruis.heel(int((a + laag * 17.0) / 34.0), laag, 5) % 3]})
			Vorm.bx(v, x, 13, z, 1, 1, 1, Palet.STEEN[0] if int(a) % 36 > 5 else Palet.STEEN[2])
	for q in [[-9, -1], [8, -1], [-1, -9], [-1, 8]]: Vorm.bx(v, q[0], 13, q[1], 2, 19, 2, Palet.HOUT[3])
	Vorm.bx(v, -8, 29, -1, 17, 2, 2, Palet.HOUT[4])
	# puntdak: elke rij pannen een halve steen verschoven
	for j in 13:
		var r := 13.6 - j * 1.02
		for x in range(-14, 15):
			for z in range(-14, 15):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.6: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j / 2 % 2) * 11.0
				var naad := fposmod(a, 22.0) < 3.0 or (j % 2 == 0 and d > r - 0.6)
				Vorm.bx(v, x, 31 + j, z, 1, 1, 1, Palet.DAKPAN[3] if naad else Palet.DAKPAN[1 if Ruis.heel(int(a / 22.0), j / 2, 4) % 4 == 0 else 2])
	Vorm.cil(v, 0, 44, 0, 1.4, 2, Palet.GEEL[3])
	# het touw en de emmer
	var y0: int = [17, 8, 6, 14, 14, 14][k]
	Vorm.bx(v, 0, y0 + 5, 0, 1, 29 - y0 - 5, 1, Palet.ZAND[3])
	if k == 2:
		for q in [[4, 14, 4], [7, 16, 5], [5, 17, 7], [6, 19, 4], [4, 18, 7], [6, 14, 6]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, Palet.WATER[0])
	if k in [1, 2]: return v
	Vorm.cil(v, 0, y0 - 1, 0, 3.4, 5, Palet.HOUT[2])
	Vorm.cil(v, 0, y0 + 1, 0, 3.6, 1, Palet.STEEN[3])
	if k == 3:
		Vorm.ell(v, 0, y0 + 6, 0, 4.0, 4.0, 4.0, Palet.LILA[2], {"e": 2.4, "ymin": y0 + 4})
		for q in [[4, 1], [1, 4]]: Vorm.bx(v, q[0], y0 + 6, q[1], 1, 2, 1, OOG)
	if k > 3:
		# de inktvis hangt met zijn armen over de voorste rand
		Vorm.ell(v, 7, 18.4, 7, 5.0, 5.6, 5.0, Palet.LILA[2], {"e": 2.4, "ymin": 14})
		_ogen(v, 12, 7, 3, 16, 4, 1)
		for q in [[11, 13], [12, 12], [13, 11]]: Vorm.bx(v, q[0] - 1, 14, q[1] - 1, 1, 1, 1, Palet.ROZE[3])
		for q in [[11, 4], [4, 11], [12, 8], [8, 12]]:
			Vorm.bx(v, q[0], 9 if q[0] + q[1] > 16 else 11, q[1], 2, 6, 2, Palet.LILA[3])
			Vorm.bx(v, q[0], 9 if q[0] + q[1] > 16 else 11, q[1], 2, 1, 2, Palet.ROZE[2])
		for kant in 2:                                      # om en om een arm omhoog
			var hoog := kant == k - 4
			var a := Vector3(11, 16, 3) if kant else Vector3(3, 16, 11)
			var b := (Vector3(17, 25, -2) if hoog else Vector3(17, 14, 0)) if kant else (Vector3(-2, 25, 17) if hoog else Vector3(0, 14, 17))
			Vorm.tak(v, a, b, 0.9, Palet.LILA[3])
			Vorm.bx(v, roundi(b.x) - 1, roundi(b.y), roundi(b.z) - 1, 2, 2, 2, Palet.ROZE[2])
	return v

## De windhaan op de put. 0 van goud; 1, 2, 3 een kwartslag verder (hij tolt), 4 hij is wakker: een echte haan, 5 hij kraait,
## 6 hij perst, 7 er ligt een ei, 8 het ei rolt van het dak, 9 het valt, 10 krak, 11 een kuiken.
static func haan(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var g: Array = Palet.GEEL
	var kl := {"w": [g[2], -1, 3], "v": [g[3], -2, 5], "r": Palet.ROOD[2], "t": g[3], "T": g[2], "o": [OOG, -1, 3], "b": Palet.HERFST[3], "p": [g[3], -1, 2]}
	if k >= 4: kl = {"w": [WIT[0], -1, 3], "v": [Palet.HERFST[2], -2, 5], "r": Palet.ROOD[2], "t": Palet.MINT[4], "T": Palet.BLAUW[3], "o": [OOG, -1, 3], "b": g[3], "p": [g[3], -1, 2]}
	var kop: Array = ["..ttt.....r.r.r", ".tTTTt....rrrr.", "tTt.tTt...wwww.", "tt...tT...wwow.", ".ttt.tTt..wwwwb", "tTTTt.TT..wwwwb", "tt.tTtTT.wwwwr.", "t..tTTTwwwwwr.."]
	if k == 5: kop = ["..........r.rbb", "..ttt.....rrrwb", ".tTTTt....wwow.", "tTt.tTt...wwwwb", "tt...tT...wwwrb", ".ttt.tTt..wwww.", "tTTTt.TT..wwww.", "tt.tTtTT.wwwww.", "t..tTTTwwwwww.."]
	var lijf: Array = ["....wwwvvwwww..", "....wwvvvwwww..", ".....wvvvwww...", "......wwwww....", ".......ww......"]
	var y := 3 if k != 6 else 1
	if k < 4:                                               # een windhaan is plat, een echte haan niet
		for c in kl: if kl[c] is Array: kl[c] = kl[c][0]
	_plat(v, kop + lijf, -7, y, 0, kl)
	Vorm.bx(v, 0, 0, 0, 1, y, 1, g[3])
	for i in range(-6, 8): Vorm.bx(v, i, 0, 0, 1, 1, 1, g[4])
	for q in [[5, 1], [6, 1], [-6, 1], [-5, 1]]: Vorm.bx(v, q[0], q[1], 0, 1, 1, 1, g[4])
	for _i in (1 + k if k < 4 else 3): v = Art.kwartslag(v)      # van goud kijkt hij naar de molen, wakker kijkt hij jou aan
	# het ei: rolt over het dak naar rechts, valt op de klinkers en breekt
	if k == 7: Vorm.ell(v, 4.5, -1, -3.5, 1.9, 2.4, 1.9, Palet.PLEISTER[0], {"e": 2.0})
	if k == 8: Vorm.ell(v, 10, -9, -6, 2.1, 2.1, 2.4, Palet.PLEISTER[0], {"e": 2.0})
	if k == 9: Vorm.ell(v, 15, -24, -8, 1.9, 2.4, 1.9, Palet.PLEISTER[0], {"e": 2.0})
	if k >= 10:
		var grond := -46
		var ei: Array = []
		Vorm.ell(ei, 17, grond + 3, -8, 2.8, 3.2, 2.8, Palet.PLEISTER[0], {"e": 2.0, "ymin": grond})
		if k == 10:
			for q in ei:
				if q["y"] == grond + 3 + (int(q["x"]) + int(q["z"]) & 1): q["k"] = Palet.HOUT[4]
			return v + ei
		v.append_array(ei.filter(func(q): return q["y"] <= grond + 2 + (int(q["x"]) + int(q["z"]) & 1)))
		Vorm.ell(v, 17, grond + 5, -8, 2.3, 2.6, 2.3, g[2], {"e": 2.4, "ymin": grond + 2})
		Vorm.ell(v, 17, grond + 9, -8, 2.4, 2.2, 2.4, g[1], {"e": 2.4})
		Vorm.bx(v, 19, grond + 8, -6, 2, 1, 2, Palet.HERFST[2])
		for q in [[19, -8], [17, -6]]: Vorm.bx(v, q[0], grond + 9, q[1], 1, 2, 1, OOG)
		Vorm.ell(v, 17, grond + 11, -8, 2.4, 1.6, 2.4, Palet.PLEISTER[0], {"e": 2.4, "ymin": grond + 11})     # de schaal als hoedje
	return v

# ------------------------------------------------------------------ kramen en koopwaar

## Marktkraam, 26 breed en 13 diep, voorkant naar +z. rij (de kleur van de strepen), waar ("hoeden" "kaas").
static func kraam(p := {}) -> Array:
	var v: Array = []
	var rij: Array = p.get("rij", Palet.ROOD)
	Vorm.bx(v, -12, 0, 0, 24, 9, 5, Palet.HOUT[2])
	for x in range(-12, 12, 4): Vorm.bx(v, x, 0, 4, 1, 9, 1, Palet.HOUT[3])
	Vorm.verf(v, -12, 11, 0, 0, 0, 5, Palet.HOUT[4])
	Vorm.bx(v, -13, 9, -1, 26, 1, 7, Palet.HOUT[1])
	for x in [-13, 12]:
		Vorm.bx(v, x, 0, -7, 1, 29, 1, Palet.HOUT[4])
		Vorm.bx(v, x, 10, 4, 1, 16, 1, Palet.HOUT[4])
	Vorm.bx(v, -12, 26, -3, 24, 1, 1, Palet.HOUT[4])
	# een bol doek met brede strepen; hoog genoeg om de waren te zien
	for z in range(-8, 7):
		var y := 32 - roundi(pow((z + 8) / 14.0, 1.6) * 5.0)
		for x in range(-15, 15):
			var k: Color = rij[2] if posmod(x + 15, 10) < 5 else WIT[0]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, k)
			if z == 6:
				Vorm.bx(v, x, y - 2, z, 1, 1, 1, rij[2] if k != WIT[0] else WIT[1])
				if posmod(x + 15, 5) in [1, 2, 3]: Vorm.bx(v, x, y - 3, z, 1, 1, 1, rij[2] if k != WIT[0] else WIT[1])
	# een lampje onder het doek
	Vorm.bx(v, 0, 24, -3, 1, 2, 1, Palet.HOUT[5])
	Vorm.ell(v, 0, 22, -3, 1.4, 1.8, 1.4, Palet.LICHT_D, {"e": 2.2})
	match p.get("waar", ""):
		"hoeden":
			_hoed(v, -8, 10, 2, "zon")
			_hoed(v, 0, 10, 2, "hoog")
			_hoed(v, 8, 10, 2, "feest")
			Vorm.bx(v, -9, 1, 5, 9, 7, 1, WIT[0])           # het kaartje aan de kraam
			for q in [[-8, 6, 5], [-8, 4, 7], [-8, 2, 4]]: Vorm.bx(v, q[0], q[1], 5, q[2], 1, 1, WIT[4])
		"kaas":
			for j in 3: _kaasje(v, -9, 10 + j * 3, 2, Palet.GEEL if j != 1 else Palet.HERFST)
			for j in 2: _kaasje(v, 9, 10 + j * 3, 2, Palet.ROOD if j == 0 else Palet.GEEL)
			# een kaasje op het bord aan de voorkant
			Vorm.bx(v, -9, 1, 5, 9, 7, 1, WIT[0])
			_plat(v, ["....yy.", "..yyyyy", "yyyYyyy", "yYyyyYy"], -8, 2, 5, {"y": Palet.GEEL[2], "Y": Palet.GEEL[4]})
	if p.get("tulpen", false): _lentekraam(v)
	return _om(v, p)

## Lente (jaargetijden.gd): een bak tulpen aan de toonbank en een slinger van bloemen langs het doek.
static func _lentekraam(v: Array) -> void:
	Vorm.bx(v, 1, 2, 5, 11, 3, 3, WIT[0])
	Vorm.bx(v, 1, 2, 7, 11, 1, 1, WIT[2])
	for i in 4:
		var kl: Array = [Palet.ROOD, Palet.GEEL, Palet.ROZE, Palet.ROOD][i]
		Vorm.bx(v, 2 + i * 3, 5, 6, 1, 3, 1, Color("#578C63"))
		Vorm.bx(v, 1 + i * 3, 5, 7, 1, 2, 1, Color("#8ABF74"))
		Vorm.bx(v, 2 + i * 3 - i % 2, 8 - i % 2, 6, 2, 2, 2, kl[2])
		Vorm.bx(v, 2 + i * 3 - i % 2, 10 - i % 2, 6, 1, 1, 1, kl[0])
	for i in 10:
		var x := -15 + i * 3
		Vorm.bx(v, x, 25 + i % 2, 7, 3, 1, 1, Color("#6FA76B"))
		Vorm.bx(v, x, 25 + i % 2, 7, 2, 2, 1, [Palet.ROZE[1], WIT[0], Palet.ROZE[2], Palet.GEEL[1]][i % 4])

static func _kaasje(v: Array, x: float, y: int, z: float, rij: Array) -> void:
	Vorm.cil(v, x, y, z, 3.4, 3, rij[2])
	Vorm.cil(v, x, y + 2, z, 2.4, 1, rij[1].lerp(rij[2], 0.3))

## De grote kaas met gaten op de toonbank. 0 gewoon, 1 een paar oogjes, 2 drie paar, 3 ze knipperen, 4 ze kijken naar elkaar.
static func kazen(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const R := 7.0
	for x in range(-7, 8):
		for y in range(0, 14):
			var d := Vector2(x, y - 6.6).length()
			if d > R: continue
			Vorm.bx(v, x, y, 1, 1, 1, 3, Palet.GEEL[3])
			if d < R - 1.2: Vorm.bx(v, x, y, 3, 1, 1, 1, Palet.GEEL[1])
	# gaten: drie grote (daar wonen de oogjes) en een paar kleintjes, zo verspreid dat het geen gezicht wordt
	var groot := [[-4, 7], [1, 9], [1, 3]]
	for g in groot:
		for q in [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2] if g[1] != 3 else [1, -1]]: Vorm.bx(v, g[0] + q[0], g[1] + q[1], 3, 1, 1, 1, Palet.GEEL[4])
	for q in [[-3, 3], [-2, 3], [-1, 6], [4, 6], [4, 7]]: Vorm.bx(v, q[0], q[1], 3, 1, 1, 1, Palet.GEEL[3])
	for i in [0, 1, 3, 3, 3][k]:
		var g: Array = groot[i]
		for x in 3: Vorm.bx(v, g[0] + x, g[1], 3, 1, 2, 1, Palet.GEEL[5])
		if k == 3: continue
		for x in [0, 2]: Vorm.bx(v, g[0] + x, g[1], 3, 1, 2, 1, WIT[0])
		var kijk := 0 if k != 4 else 1
		for x in [0, 2]: Vorm.bx(v, g[0] + x, g[1] + kijk, 3, 1, 1, 1, OOG)
	return _om(v, p)

static func _hoed(v: Array, x: float, y: int, z: float, soort: String) -> void:
	match soort:
		"zon":                                              # brede roze hoed met een wit lint en een bloem
			Vorm.cil(v, x, y, z, 5.0, 1, Palet.ROZE[2])
			Vorm.cil(v, x, y + 1, z, 3.0, 1, WIT[0])
			Vorm.ell(v, x, y + 2, z, 2.9, 3.6, 2.9, Palet.ROZE[1], {"e": 2.0, "ymin": y + 2})
			for q in [[3, 1, 1], [3, 1, 3], [3, 2, 2], [4, 1, 2]]: Vorm.bx(v, x + q[0], y + q[1], z + q[2] - 1, 1, 1, 1, Palet.GEEL[2] if q[1] == 1 else WIT[0])
		"bol":                                              # groen jagershoedje met een veer
			Vorm.cil(v, x, y, z, 4.0, 1, Palet.NAALD[3])
			Vorm.ell(v, x, y + 1, z, 3.0, 4.4, 3.0, Palet.NAALD[2], {"e": 2.0, "ymin": y + 1})
			for i in 6: Vorm.bx(v, x + 1 - i / 3, y + 2 + i, z - 4 - i / 3, 1, 1, 1, Palet.ROOD[1] if i < 4 else Palet.ROOD[0])
		"hoog":
			Vorm.cil(v, x, y, z, 4.2, 1, Palet.LILA[4])
			Vorm.cil(v, x, y + 1, z, 2.6, 7, Palet.LILA[3])
			Vorm.cil(v, x, y + 1, z, 2.8, 1, Palet.GEEL[2])
		"feest":                                            # punthoed, blauw met gele stippen
			for j in 10:
				var n := v.size()
				Vorm.cil(v, x, y + j, z, 3.4 - j * 0.32, 1, Palet.BLAUW[2] if j else Palet.GEEL[2])
				for i in range(n, v.size()): if j in [2, 5, 8] and (int(v[i]["x"]) * 2 + int(v[i]["z"]) + j + 60) % 5 == 0: v[i]["k"] = Palet.GEEL[1]
			Vorm.ell(v, x, y + 10.4, z, 1.4, 1.4, 1.4, Palet.GEEL[2], {"e": 2.2})
		"pot":
			Vorm.cil(v, x, y, z, 2.4, 4, Palet.HERFST[3], 3.0)
			Vorm.cil(v, x, y + 4, z, 3.5, 1, Palet.HERFST[2])
			Vorm.bx(v, x, y + 5, z, 1, 4, 1, Palet.LOOF[4])
			for q in [[1, 0, 0], [2, 1, 0], [0, 0, 1], [0, 1, 2]]: Vorm.bx(v, x + q[0], y + 5 + q[1], z + q[2], 1, 1, 1, Palet.LOOF[3])
			for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: Vorm.bx(v, x + q[0] * 2 - int(q[0] > 0), y + 9, z + q[1] * 2 - int(q[1] > 0), 2 if q[0] else 1, 2, 2 if q[1] else 1, Palet.ROZE[1])
			Vorm.bx(v, x, y + 9, z, 1, 2, 1, Palet.GEEL[2])

## De kar vol hoeden. 0 gewoon, 1 er wiebelt iets, 2 een mol met een hoge hoed, 3 met een feestmuts, 4 met een bloempot, 5 hij schrikt.
static func hoedenkar(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.bx(v, -11, 6, -6, 22, 2, 12, Palet.HOUT[3])
	for z in [-7, 6]:
		Vorm.bx(v, -11, 7, z, 22, 5, 1, Palet.MINT[3])
		Vorm.bx(v, -11, 11, z, 22, 1, 1, Palet.MINT[1])
	for x in [-12, 11]:
		Vorm.bx(v, x, 7, -7, 1, 5, 14, Palet.MINT[2])
		Vorm.bx(v, x, 11, -7, 1, 1, 14, Palet.MINT[1])
	for z in [-9, 7]:                                        # wielen met spaken
		for x in range(-7, 8):
			for y in range(-7, 8):
				var d := Vector2(x, y).length()
				if d > 6.4: continue
				var spaak := d < 1.6 or x == 0 or y == 0 or absi(x) == absi(y)
				Vorm.bx(v, x - 2, y + 6, z, 1, 1, 2, Palet.HOUT[5] if d > 5.2 else (Palet.HOUT[1] if spaak else Palet.HOUT[4]))
	for z in [-5, 4]: Vorm.bx(v, 12, 8, z, 7, 1, 1, Palet.HOUT[3])
	Vorm.bx(v, 18, 8, -5, 1, 1, 10, Palet.HOUT[2])
	Vorm.bx(v, 9, 0, -1, 2, 7, 2, Palet.HOUT[4])
	Vorm.bx(v, -10, 8, -5, 20, 2, 10, Palet.HOUT[1])
	_hoed(v, -7, 10, -2, "bol")
	_hoed(v, 7, 12, -3, "hoog")
	if k < 2:
		if k == 1:
			Vorm.ell(v, 0, 12, 0, 3.6, 3.4, 3.6, Palet.GROT[2], {"e": 2.4, "ymin": 9})
			for q in [[3, 1], [1, 3]]: Vorm.bx(v, q[0], 12, q[1], 1, 2, 1, WIT[0])
		_hoed(v, -1, 11 + k * 5, 1, "feest")
		_hoed(v, 5, 12, 2, "zon")
		return _om(v, p)
	# een mol met een grote neus; onder elke hoed zit zijn blauwe helm
	var y := 13
	var m: Array = Palet.GROT
	Vorm.ell(v, -1, y, 0, 4.4, 6.0, 4.4, m[2], {"e": 2.6, "ymin": 9})
	Vorm.ell(v, -1, y + 7, 0, 5.0, 4.6, 5.0, m[1], {"e": 2.6})
	Vorm.ell(v, 2.6, y + 5.6, 3.6, 2.6, 2.0, 2.6, m[0], {"e": 2.4})
	Vorm.ell(v, 5.0, y + 6.4, 6.0, 1.5, 1.5, 1.5, Palet.ROZE[2], {"e": 2.2})
	var schrik := k == 5
	_ogen(v, 4, -3, 4, y + 7, 4, 2 if schrik else 1, -1)
	if schrik: Vorm.bx(v, 2, y + 3, 5, 2, 2, 1, Palet.ROOD[3])
	for q in [[4, -4], [-5, 5]]: Vorm.ell(v, q[0], y + (5 if schrik else 0), q[1], 1.6, 1.6, 1.6, Palet.ROZE[1], {"e": 2.4})
	Helm.vox(v, -1.4, y + 12, -0.4, 4.2, schrik)
	_hoed(v, -1, y + 15 + (6 if schrik else 0), 0, ["hoog", "feest", "pot", "pot"][k - 2])
	return _om(v, p)

# ------------------------------------------------------------------ op het plein

## Het hoge bord voor het feest, met een dakje en een tekening van een vlieger.
static func feestbord(p := {}) -> Array:
	var v: Array = []
	for x in [-9, 8]:
		Vorm.bx(v, x, 0, 0, 2, 32, 2, Palet.HOUT[4])
		Vorm.bx(v, x - 1, 0, -1, 4, 2, 4, Palet.STEEN[2])
	Vorm.bx(v, -8, 10, 0, 17, 21, 2, Palet.HOUT[3])
	Vorm.bx(v, -7, 11, 2, 15, 19, 1, Palet.PLEISTER[0])
	_plat(v, ["....r....", "...rry...", "..rrryy..", ".rrrryyy.", ".bbbbmmm.", "..bbbmm..", "...bbm...", "....m....", "....k....", "..vk.....", "..kpp....", "...k....."],
		-4, 17, 2, {"r": Palet.ROOD[2], "y": Palet.GEEL[2], "b": Palet.BLAUW[3], "m": Palet.MINT[3], "k": WIT[4], "v": Palet.LILA[3], "p": Palet.ROZE[3]})
	for q in [[-5, 15, 11], [-5, 13, 8]]: Vorm.bx(v, q[0], q[1], 2, q[2], 1, 1, WIT[4])
	for j in 4:
		for z in [-3 + j, 4 - j]: Vorm.bx(v, -11, 32 + j, z, 22, 1, 1, Palet.LILA[3 if j % 2 else 4])
	return _om(v, p)

## Drie ballonnen aan de punt van het feestbord, getekend: van voxels worden de touwtjes te dik. beeld 0 tot 3: ze wiegen een pixel.
static func ballonnen(p := {}) -> Art.Plaat:
	var img := Image.create_empty(44, 60, false, Image.FORMAT_RGBA8)
	var w: int = [0, 1, 0, -1][int(p.get("beeld", 0)) % 4]
	var rij := [[Vector2(17 + w, 10), Palet.BLAUW], [Vector2(31 + w, 17), Palet.GEEL], [Vector2(14 + w, 25), Palet.ROZE]]
	for q: Array in rij:
		var m: Vector2 = q[0]
		for y in range(-8, 10):
			for x in range(-7, 8):
				var d := Vector2(x / 7.0, y / (8.0 if y < 0 else 9.0)).length()
				if d > 1.0: continue
				var licht := Vector2(x - 2.5, y + 3.0).length()          # het licht komt van rechtsboven
				_zet(img, int(m.x) + x, int(m.y) + y, q[1][1] if licht < 3.6 else (q[1][2] if licht < 9.0 else q[1][3]))
		for z in 2: _zet(img, int(m.x) + 2 + z, int(m.y) - 5 + z, WIT[0])
		_zet(img, int(m.x), int(m.y) + 10, q[1][3])
	_omlijn(img)
	for q: Array in rij:
		var van: Vector2 = q[0] + Vector2(0, 10)
		for j in 41:
			var s := j / 40.0
			var r := van.lerp(Vector2(22, 58), s) + Vector2(1.5 * sin(s * TAU), 0)
			if img.get_pixelv(Vector2i(r.round())).a < 0.5: _zet(img, roundi(r.x), roundi(r.y), WIT[4])
	return Art.Plaat.new(img, -22, -58)

## Een rode brievenbus die echt van brieven houdt. 0 gewoon, 1 ogen open, 2 bek open, 3 kauwen, 4 dikke wangen, 5 een boer met snippers.
static func gulzig(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var r: Array = Palet.ROOD
	var dik := 1 if k == 4 else 0
	var mond := Color("#5A3A40")
	Vorm.bx(v, -1, 0, -1, 3, 7, 3, Palet.STEEN[4])
	for y in 12:
		for x in range(-6, 7):
			for z in range(-4, 5):
				var bol: int = 4 + (dik if y > 1 and y < 8 else 0) - maxi(0, y - 9)
				if absi(x) > bol or absi(z) > 3 + dik: continue
				v.append({"x": x, "y": 6 + y, "z": z, "k": r[1] if y > 9 else r[2]})
	var zv := 3 + dik
	Vorm.verf(v, -4, 4, 14, 14, zv, zv, r[1])
	match k:
		0, 1, 4: Vorm.bx(v, -2, 11, zv, 5, 1, 1, mond)
		2:
			Vorm.bx(v, -3, 7, zv, 7, 6, 1, mond)
			Vorm.bx(v, -1, 7, zv, 3, 2, 2, Palet.ROZE[2])
			Vorm.bx(v, -2, 12, zv, 5, 1, 1, WIT[0])
		3:
			Vorm.bx(v, -2, 10, zv, 5, 1, 1, mond)
			Vorm.bx(v, 0, 8, zv + 1, 4, 3, 1, WIT[0])
		5:
			Vorm.bx(v, -1, 8, zv, 4, 4, 1, mond)
			for q in [[2, 10, 8], [-3, 13, 9], [4, 15, 7], [0, 17, 10], [-2, 9, 11]]: Vorm.bx(v, q[0], q[1], q[2], 2, 1, 1, WIT[0])
	if k == 0: Vorm.bx(v, -2, 8, zv, 5, 2, 1, WIT[0])
	else:
		for x in [-3, 2]:
			if k in [4, 5]: Vorm.bx(v, x, 14, zv, 2, 1, 1, mond)
			else:
				Vorm.bx(v, x, 13, zv, 2, 3, 1, WIT[0])
				Vorm.bx(v, x + (0 if x > 0 else 1), 13 + int(k == 1), zv, 1, 2, 1, mond)
	return _om(v, p)

## Een duif. 0, 1, 2 pikken kruimels; 3 schrikt, 4 vliegt, 5 komt terug met een krakeling om, 6 is dik, 7 hikt.
static func duif(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var g: Array = Palet.LILA
	var s: Array = Palet.STEEN
	var dik := 1.7 if k >= 6 else 0.0
	var y := 1 if k != 4 else 3
	if k != 4:
		for z in [-1, 1]: Vorm.bx(v, 0, 0, z, 1, y + 1, 1, Palet.ROZE[3])
	Vorm.ell(v, 0, y + 2.4 + dik * 0.5, 0, 3.7 + dik * 0.6, 2.3 + dik * 0.7, 2.1 + dik, s[2], {"e": 2.4, "ymin": y})
	Vorm.bx(v, -6, y + 2, -1, 3, 1, 3, s[4])
	var hx: float = [3.0, 4.4, 4.8, 2.6, 4.0, 3.0, 3.6, 3.6][k]
	var hy: float = [6.4, 2.6, 1.6, 8.0, 6.0, 6.4, 7.2, 8.0][k] + y - 1
	Vorm.tak(v, Vector3(2, y + 3, 0), Vector3(hx, hy, 0), 0.8, Palet.MINT[3])
	Vorm.ell(v, hx, hy, 0, 1.8, 1.6, 1.6, s[3], {"e": 2.4})
	Vorm.bx(v, roundi(hx) + 2, roundi(hy) - (1 if k in [1, 2] else 0), 0, 1, 1, 1, Palet.GEEL[3])
	for z in [-1, 1]: Vorm.bx(v, roundi(hx) + 1, roundi(hy) + 1, z, 1, 1, 1, OOG)
	if k == 4:
		for z in [-1, 1]: Vorm.tak(v, Vector3(-1, y + 4, z * 2), Vector3(-2, y + 8, z * 6), 1.0, s[1])
	elif k == 3:
		for z in [-1, 1]: Vorm.tak(v, Vector3(-1, y + 3, z * 2), Vector3(-1, y + 4, z * 5), 0.9, s[1])
	else:
		for z in [-1, 1]: Vorm.ell(v, -0.8, y + 2.6 + dik * 0.5, z * (2.0 + dik), 2.8, 1.5, 0.8, g[2], {"e": 2.4})
	if k == 5:
		for a in 16:
			var h := a * TAU / 16.0
			Vorm.bx(v, roundi(2.4 + cos(h) * 0.8), roundi(y + 4 + sin(h) * 3.4), roundi(cos(h) * 4.4), 1, 1, 1, Palet.GEEL[3 if a % 3 else 1])
	return v if not p.get("om", false) else Vorm.draai(v)

# ------------------------------------------------------------------ getekend

const _RAND := 0.62

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _omlijn(img: Image) -> void:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a < 0.5: continue
				img.set_pixel(x, y, Color(c.r * _RAND, c.g * _RAND, c.b * (_RAND + 0.04)))
				break

## De vlag van het dal (groen met een wit klaverblad) aan een schuine stok, vast aan de gevel links van de straat.
## wind: hoe hij wappert (0..3), of -1 = slap.
static func vlag(p := {}) -> Art.Plaat:
	var w: int = p.get("wind", -1)
	var img := Image.create_empty(56, 52, false, Image.FORMAT_RGBA8)
	var o := Vector2i(3, 24)
	var g: Array = Palet.MINT
	var klaver := ["...www...", "..wwwww..", "..wwwww..", ".w.www.w.", "www.w.www", "wwwwwwwww", "www.w.www", ".w..w..w.", "....ww..."]
	var kop := o + Vector2i(20, -13)
	if w < 0:
		# slap: het doek hangt in plooien recht omlaag, je ziet nog net een blaadje
		for x in 11:
			for y in 29:
				if y > 27 - absi(x - 5) / 2 + (x % 3): continue
				var k: Color = Palet.GEEL[1] if x in [0, 10] or y > 24 - absi(x - 5) / 2 + (x % 3) else g[3]
				if k == g[3] and x in [3, 7]: k = g[4]
				if k == g[3] and x in [1, 5, 9]: k = g[2]
				if (Vector2(x - 4, y - 10).length() < 1.9 or Vector2(x - 6, y - 13).length() < 1.9 or Vector2(x - 4, y - 15).length() < 1.6) and x < 8: k = WIT[0]     # een stuk klaver in de plooi
				_zet(img, kop.x - 7 + x + int(sin(y * 0.24) * 1.3), kop.y + 1 + y, k)
	else:
		for x in 27:
			var golf := roundi(sin(x * 0.42 - w * PI / 2.0) * minf(2.6, x * 0.22))
			for y in 19:
				var k: Color = Palet.GEEL[1] if y in [0, 18] or x > 25 else g[2]
				var i := x - 9
				var j := y - 5
				if i >= 0 and i < 9 and j >= 0 and j < 9 and klaver[j][i] == "w": k = WIT[0]
				if cos(x * 0.42 - w * PI / 2.0) < -0.3: k = k.darkened(0.12)
				_zet(img, kop.x + 1 + x, kop.y - 2 + y + golf + x / 9, k)
	for i in 23:
		for j in 2: _zet(img, o.x + i, o.y - roundi(i * 0.66) + j, Palet.HOUT[2 if j == 0 else 4])
	for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: _zet(img, kop.x + 2 + q[0], kop.y - 3 + q[1], Palet.GEEL[2])
	_omlijn(img)
	return Art.Plaat.new(img, -o.x, -o.y)

## Een touw met vlaggetjes van (0, 0) naar (dx, dy) px, met een bocht van `zak` px. lampjes: true = 's avonds, met lichtjes ertussen.
static func slinger(p := {}) -> Art.Plaat:
	var dx: int = p.get("dx", 90)
	var dy: int = p.get("dy", -50)
	var zak: float = p.get("zak", 16.0)
	var lamp: bool = p.get("lampjes", false)
	var x0 := mini(0, dx) - 6
	var y0 := mini(0, dy) - 6
	var img := Image.create_empty(absi(dx) + 12, absi(dy) + roundi(zak) + 26, false, Image.FORMAT_RGBA8)
	var kl := [Palet.ROZE[2], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[2]]
	var n := absi(dx)
	var pt := func(t: float) -> Vector2i: return Vector2i(roundi(dx * t) - x0, roundi(dy * t + sin(PI * t) * zak) - y0)
	var stap := 12.0 / n
	var i := 0
	var t := stap * 0.7
	while t < 1.0 - stap * 0.4:
		var q: Vector2i = pt.call(t)
		for y in 9:
			for x in range(-4 + y / 2, 5 - y / 2): _zet(img, q.x + x, q.y + 1 + y + roundi(x * float(dy) / n), kl[i % 4] if y else (kl[i % 4] as Color).lightened(0.25))
		t += stap
		i += 1
	_omlijn(img)
	for s in n * 2 + 1:
		var q: Vector2i = pt.call(s / (n * 2.0))
		_zet(img, q.x, q.y, Palet.HOUT[4])
	if lamp:
		t = stap * 1.2
		while t < 1.0:
			var q: Vector2i = pt.call(t)
			for y in 4:
				for x in 4:
					if (x in [0, 3]) and (y in [0, 3]): continue
					_zet(img, q.x - 1 + x, q.y + 1 + y, Palet.LICHT if x + y < 5 else Palet.LICHT_D)
			t += stap
	return Art.Plaat.new(img, x0, y0)

## Rook die recht omhoog gaat, want er is geen wind. 4 beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(16, 44, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := (i + k / 4.0) / 5.0
		var r := 1.6 + sin(t * PI) * 3.4
		var m := Vector2(8 + sin(i * 2.2) * 1.2, 42 - t * 38.0)
		for y in 44:
			for x in 16:
				var d := Vector2(x - m.x, y - m.y).length()
				if d < r: _zet(img, x, y, WIT[0] if x - m.x + (m.y - y) > -1.0 else WIT[2])
	return Art.Plaat.new(img, -8, -43)

## Een druppel die van de emmer in de put valt, 6 beeldjes.
static func drup(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var w: Color = Palet.WATER[0]
	var c: Color = Palet.WATER[1]
	var img := Image.create_empty(17, 22, false, Image.FORMAT_RGBA8)
	match k:
		0, 1:
			_zet(img, 8, 1, w)
			if k: _zet(img, 8, 2, c)
		2, 3:
			for j in 3: _zet(img, 8, [6, 13][k - 2] + j, w if j else c)
		4:
			for x in [5, 6, 7, 9, 10, 11]: _zet(img, x, 18, w)
			for q in [[6, 15], [10, 14]]: _zet(img, q[0], q[1], c)
		5:
			for x in [1, 2, 3, 4, 12, 13, 14, 15]: _zet(img, x, 18, c)
			for x in range(5, 12):
				_zet(img, x, 16, c)
				_zet(img, x, 20, c)
	return Art.Plaat.new(img, -8, 0)

static func vlinder(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Teken.vel(["yy..yy", "ylOOly", ".yOOy.", ".y..y."], {}, -3, -3)
	return Teken.vel(["......", ".yOy..", ".lOl..", "..O..."], {}, -3, -3)

## De molen op de heuvel in de verte. beeld 0 = stil; 1, 2, 3 = verder gedraaid (voor als de wind terug is).
static func molentje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(37, 45, false, Image.FORMAT_RGBA8)
	for y in range(17, 44):
		var half := 3.0 + (y - 17) * 0.17
		for x in range(-9, 10):
			if absf(x) > half: continue
			var c: Color = WIT[0] if x > -1 else WIT[2]
			if y > 38: c = Palet.BAKSTEEN[1 if x > -1 else 2]
			if y > 37 and absi(x) < 2: c = Palet.HOUT[4]
			if y in [25, 26, 27] and absi(x - 1) < 1: c = Palet.BLAUW[3]
			_zet(img, 18 + x, y, c)
	for y in range(11, 17):
		for x in range(-6, 7):
			if absi(x) <= 1 + (y - 11): _zet(img, 18 + x, y, Palet.DAKPAN[2 if x > -1 else 3])
	_omlijn(img)
	var m := Vector2(18, 17)
	for i in 4:
		var a := PI / 4.0 + i * PI / 2.0 + k * PI / 8.0
		var r := Vector2(cos(a), sin(a))
		var opzij := Vector2(-r.y, r.x)
		for s in range(2, 17):
			for q in 5:
				var pt := (m + r * s + opzij * q).round()
				if s < 5 and q > 0: continue
				_zet(img, int(pt.x), int(pt.y), Palet.HOUT[4] if q == 0 else (WIT[1] if (s + q) % 4 else Palet.HOUT[2]))
	_zet(img, 18, 17, Palet.GEEL[3])
	return Art.Plaat.new(img, -18, -43)
