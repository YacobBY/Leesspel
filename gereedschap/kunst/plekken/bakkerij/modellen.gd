# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de bakkerij: de oven met het slaperige gezicht, de meubels, en alles wat iets doet als je erop tikt.
## `beeld` kiest het bewegingsplaatje. Wat aan de linker muur hangt kijkt naar +x, wat aan de rechter muur hangt naar +z.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

const OOG := Color("#4A3F47")
const ROET := Color("#6B4A48")
const ROET_L := Color("#85605A")
const HOUT: Array = Palet.HOUT
const KORST := [Color("#F0C68C"), Color("#E3AE70"), Color("#CF9259"), Color("#B57A4C"), Color("#96613F")]
const BOL := [Color("#F6C9A6"), Color("#EDB38E"), Color("#DD9A78")]
const DEEG := [Color("#FFF7E2"), Color("#FFEDCB"), Color("#F2D9AE"), Color("#DBBE95"), Color("#BE9A74")]

static func tabel() -> Dictionary:
	return {"oven": oven, "ovenogen": ovenogen, "schoorsteen": schoorsteen, "ovenpaal": ovenpaal, "broodrek": broodrek, "prijsbord": prijsbord, "koekklok": koekklok,
		"werktafel": werktafel, "deeg": deeg, "koekplank": koekplank, "toonbank": toonbank, "zak": zak, "broodkoor": broodkoor,
		"tegelgans": tegelgans, "koeraam": koeraam, "stofjes": stofjes, "oma": oma, "vensterbank": vensterbank, "pannen": pannen, "appelkist": appelkist}

# ------------------------------------------------------------------ de oven

static func _baksteen(a: int, y: int, zaad := 1) -> Color:
	var rij := floori(y / 2.0)
	var n := Ruis.punt(floori((a + (3 if rij & 1 else 0)) / 6.0), rij, zaad)
	return Palet.BAKSTEEN[0] if n > 0.72 else (Palet.BAKSTEEN[1] if n > 0.28 else Palet.BAKSTEEN[2])

const BOL_M := Vector3(-1, 13, 0)
const BOL_R := Vector3(14, 25, 15)
const BOL_E := 2.8

## Ronde broodoven, mond naar +x. aan (true): hij is wakker en warm; beeld 0..2 = het vuur. Zonder aan: koud, ogen dicht, as in de mond.
static func oven(p := {}) -> Array:
	var aan: bool = p.get("aan", false)
	var b := int(p.get("beeld", 0))
	var v: Array = []
	# voet met een houtvak
	for x in range(-14, 14):
		for z in range(-15, 16):
			for y in 11:
				if x < 13 and z < 15 and y < 10: continue
				if x == 13 and absi(z) < 9 and y < 8 and y > 0 and Vector2(z / 9.0, maxi(0, y - 3) / 5.0).length() < 1.0: continue
				v.append({"x": x, "y": y, "z": z, "k": _baksteen(z if x == 13 else x + 40, y)})
	Vorm.bx(v, 7, 0, -9, 1, 9, 19, ROET)
	for q in [[-6, 1], [-1, 1], [4, 1], [-4, 4], [2, 4], [-1, 6]]:
		for yy in range(-2, 3):
			for zz in range(-2, 3):
				var r := Vector2(yy, zz).length()
				if r < 2.3: Vorm.bx(v, 8, q[1] + 1 + yy, q[0] + zz, 4, 1, 1, HOUT[2] if r < 1.2 else (HOUT[1] if r < 2.0 else HOUT[4]))
	# het blad
	Vorm.bx(v, -15, 11, -16, 32, 2, 33, Palet.PLEISTER[1])
	for z in range(-16, 17, 8): Vorm.verf(v, 16, 16, 11, 12, z, z, Palet.PLEISTER[3])
	# de bol: glad gestuct, onderaan en hier en daar is het steen bloot
	var n := v.size()
	Vorm.ell(v, BOL_M.x, BOL_M.y, BOL_M.z, BOL_R.x, BOL_R.y, BOL_R.z, BOL[1], {"e": BOL_E, "ymin": 13})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var a := int(Vector2(q["x"], q["z"]).angle() * 13.0) + 60
		var kaal := Ruis.vlek(a, q["y"] * 1.3, 9.0, 21)
		if q["y"] < 29 and kaal > 0.72: q["k"] = _baksteen(a, q["y"], 7)
		elif q["y"] < 29 and kaal > 0.68: q["k"] = BOL[2]
		elif q["y"] > 35: q["k"] = BOL[0]
	v = v.filter(func(q): return not (q["x"] > 10 and q["y"] > 12 and q["y"] < 29 and Vector2(q["z"], maxf(0.0, q["y"] - 21.0)).length() < 9.0))
	# de mond: een boog van witte stenen
	for z in range(-10, 11):
		for y in range(13, 32):
			var rand := Vector2(z, maxf(0.0, y - 21.0)).length()
			if rand > 10.3: continue
			if rand < 6.6:
				Vorm.bx(v, 10, y, z, 1, 1, 1, ROET if y > 14 else ROET_L)
				continue
			var hoek := atan2(y - 21.0, z) if y > 21 else (0.0 if z > 0 else PI)
			var steen := floori(hoek / 0.45) if y > 21 else floori((y - 12) / 4.0) + 1
			var k: Color = Palet.PLEISTER[0] if posmod(steen, 2) else Palet.PLEISTER[2]
			for x in range(8, 15 if rand > 9.4 else 16): v.append({"x": x, "y": y, "z": z, "k": k})
	for z in range(-6, 7): Vorm.bx(v, 11, 12, z, 5, 1, 1, ROET_L if not aan else Color("#D98058"))
	if aan:
		for z in range(-6, 7):
			var top: int = 18 + [2, 4, 1, 5, 3, 6, 2, 4, 1, 5, 3, 4, 2][(z + 6 + b * 4) % 13]
			for y in range(13, top + 3):
				if Vector2(z, maxf(0.0, y - 21.0)).length() > 6.4: continue
				Vorm.bx(v, 11, y, z, 1, 1, 1, Palet.LICHT if y < top - 2 else (Palet.VUUR if y < top else Color("#D98058")))
		Vorm.bx(v, 12, 13, -5, 6, 1, 11, Palet.STEEN[3])         # de bakplaat met drie koeken
		for z in [-4, 0, 4]: Vorm.bx(v, 14, 14, z - 1, 3, 1, 3, KORST[1])
	else:
		for q in [[-4, 1], [-3, 1], [-2, 2], [-1, 3], [0, 3], [1, 3], [2, 2], [3, 1], [4, 1]]: Vorm.bx(v, 11, 13, q[0], 2, q[1], 1, Palet.STEEN[3 if q[0] % 2 else 2])
	_ogen(v, "blij" if aan else "dicht")
	return v

## De twee luchtgaten van de oven lijken op ogen. stand: dicht, blij (gloeit), of open met de blik "links", "rechts" of "recht".
static func _ogen(v: Array, stand: String) -> void:
	for z: int in [-7, 7]:
		for yy in range(-4, 5):
			for zz in range(-4, 5):
				var d := Vector2(yy, zz).length()
				if d > 4.2: continue
				var x := 11 - roundi(maxf(0.0, yy + 1.0) * 0.6)      # ze leunen met de bol mee achterover
				if d > 3.2:
					Vorm.bx(v, x - 2, 32 + yy, z + zz, 4, 1, 1, Palet.PLEISTER[0] if yy > -2 else Palet.PLEISTER[2])
					continue
				var k: Color = BOL[2]
				match stand:
					"dicht": if (yy == -1 and absi(zz) < 2) or (yy == 0 and absi(zz) in [2, 3]): k = OOG
					"blij": if yy > -1: k = Palet.LICHT
					_:
						var blik: int = {"links": 1, "rechts": -1}.get(stand, 0)
						k = OOG if Vector2(yy, zz - blik).length() < 1.6 else Palet.WITHOUT[0]
				Vorm.bx(v, x - 2, 32 + yy, z + zz, 3, 1, 1, k)

## Alleen de ogen, voor het grapje. Ze liggen over de oven heen, dus ze doen het bij een koude en bij een warme oven. beeld 0 = niets te zien.
static func ovenogen(p := {}):
	var k := int(p.get("beeld", 0))
	if k == 0: return Art.Plaat.new(Image.create_empty(8, 8, false, Image.FORMAT_RGBA8), 0, -80)
	var v: Array = []
	_ogen(v, ["", "recht", "links", "rechts"][k])
	return v

## De pijp van de oven: een brede kap die smal toeloopt, tot door het dak. In de achtergrond.
static func schoorsteen(_p := {}) -> Array:
	var v: Array = []
	for y in 72:
		var r := 9 - mini(4, y / 4)
		for a in range(-r, r + 1):
			var k := _baksteen(a, y, 3) if y > 15 or y % 4 else Palet.BAKSTEEN[1]
			v.append({"x": r, "y": y, "z": a, "k": k})
			v.append({"x": a, "y": y, "z": r, "k": k})
			if y < 17:
				for c in range(-r, r + 1): v.append({"x": a, "y": y, "z": c, "k": k})
	for y in [17, 18, 19]:
		for a in range(-6, 7):
			v.append({"x": 6, "y": y, "z": a, "k": Palet.PLEISTER[1 if y < 19 else 0]})
			v.append({"x": a, "y": y, "z": 6, "k": Palet.PLEISTER[1 if y < 19 else 0]})
	return v

## De platte schep waarmee je brood uit de oven haalt; leunt tegen de rechter muur.
static func ovenpaal(_p := {}) -> Array:
	var v: Array = []
	for y in 34: Vorm.bx(v, 0, y, 2 - y / 17, 1, 1, 1, HOUT[2])
	for y in 13:
		var r: int = [3, 4, 4, 5, 5, 5, 5, 5, 5, 5, 4, 4, 3][y]
		Vorm.bx(v, -r + 1, 30 + y, 0, r * 2, 1, 1, HOUT[1])
	Vorm.verf(v, -2, -2, 32, 40, 0, 0, HOUT[2])
	Vorm.verf(v, 2, 2, 33, 41, 0, 0, HOUT[2])
	return v

# ------------------------------------------------------------------ meubels

static func _brood(v: Array, x: float, y: float, z: float, rx: float, ry: float, rz: float, langs_z := true) -> void:
	var n := v.size()
	Vorm.ell(v, x, y + ry * 0.4, z, rx, ry, rz, KORST[2], {"e": 2.4, "ymin": roundi(y)})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var a: float = (q["z"] - z) if langs_z else (q["x"] - x)
		if q["y"] <= y + 0.5: q["k"] = KORST[3]
		elif q["y"] >= y + ry * 0.75: q["k"] = KORST[1] if posmod(roundi(a), 4) else DEEG[1]

## Open rek voor brood tegen de linker muur, bijna leeg.
static func broodrek(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -10, 1, 40, 20, HOUT[4])
	for z in range(-10, 10, 4): Vorm.verf(v, 0, 0, 0, 39, z, z, HOUT[5])
	for y in [1, 14, 27]:
		Vorm.bx(v, 1, y, -10, 11, 2, 20, HOUT[2])
		Vorm.verf(v, 11, 11, y, y, -10, 9, HOUT[3])
	Vorm.bx(v, 0, 40, -11, 13, 2, 22, HOUT[2])
	for q in [[10, -10], [10, 8], [1, 8]]: Vorm.bx(v, q[0], 0, q[1], 2, 40, 2, HOUT[3])
	_brood(v, 6, 29, 2.5, 4.0, 5.0, 5.6)
	_brood(v, 6, 29, -6.0, 3.6, 4.0, 3.0)
	_brood(v, 5, 16, -5.0, 3.6, 4.0, 4.0)
	for q in [[6, 2], [4, 5], [8, 4], [7, 0]]: Vorm.bx(v, q[0], 16, q[1], 1, 1, 1, KORST[2])
	# een blauwe kom onderin
	Vorm.cil(v, 6, 3, 1, 3.2, 1, Palet.BLAUW[3])
	Vorm.cil(v, 6, 4, 1, 4.4, 1, Palet.WITHOUT[1])
	Vorm.cil(v, 6, 5, 1, 5.0, 4, Palet.WITHOUT[0])
	Vorm.verf(v, 1, 11, 6, 6, -7, 7, Palet.BLAUW[2])
	return v

## Krijtbord aan de linker muur: een getekende koek en een paar regels krijt.
static func prijsbord(_p := {}) -> Array:
	var v: Array = []
	const VLAK := Color("#5F7F7C")
	const VLAK_D := Color("#557370")
	for z in range(-11, 11):
		for y in 17:
			var rand := z < -9 or z > 8 or y < 2 or y > 14
			v.append({"x": 1 if rand else 0, "y": y, "z": z, "k": HOUT[2 if y > 14 else 3] if rand else (VLAK if Ruis.punt(z >> 1, y >> 1, 4) > 0.3 else VLAK_D)})
	# x loopt van je af: links in beeld is een grote z
	for z in range(-9, 9):
		for y in range(2, 15):
			var r := Vector2(z - 4, y - 9).length()
			var k := 0
			if r < 4.3 and r > 3.2: k = 1
			elif r < 3.0 and [z, y] in [[3, 10], [5, 8], [5, 11], [3, 7]]: k = 1
			elif z < -1 and z > -9 and y == 12: k = 1
			elif z < -1 and z > -7 and y == 9: k = 1
			elif z < -1 and z > -8 and y == 6: k = 1
			if k: v.append({"x": 0, "y": y, "z": z, "k": Palet.WITHOUT[0]})
	Vorm.bx(v, 1, 1, -4, 2, 1, 8, HOUT[1])
	Vorm.bx(v, 2, 2, -2, 1, 1, 3, Palet.WITHOUT[0])
	return v

## De lange werktafel, langs z. Met een veeg meel op het blad en een kom eronder.
static func werktafel(_p := {}) -> Array:
	var v: Array = []
	for z in [-16, 13]:
		for x in [-8, 6]: Vorm.bx(v, x, 0, z, 3, 10, 3, HOUT[4])
	Vorm.bx(v, -7, 3, -15, 14, 1, 30, HOUT[3])
	Vorm.bx(v, -9, 10, -17, 19, 3, 34, HOUT[1])
	Vorm.verf(v, -9, 9, 10, 11, -17, 16, HOUT[2])
	for x in [-4, 2, 7]: Vorm.verf(v, x, x, 12, 12, -17, 16, HOUT[2])
	for x in range(-9, 10):
		for z in range(-17, 17):
			var r := Vector2(x / 8.6, (z + 7) / 9.6).length() + (Ruis.punt(x, z, 5) - 0.5) * 0.22
			if r < 0.93: v.append({"x": x, "y": 12, "z": z, "k": Palet.WITHOUT[0] if r < 0.8 else Palet.PLEISTER[0]})
	Vorm.cil(v, 1, 4, 5, 3.4, 1, Palet.GEEL[3])
	Vorm.cil(v, 1, 5, 5, 4.6, 2, Palet.GEEL[2])
	Vorm.cil(v, 1, 7, 5, 5.2, 2, Palet.GEEL[1])
	return v

## Plank met uitgesneden letters in spiegelschrift, een grote krul (wind) en een randje. Ligt plat, langs z.
static func koekplank(_p := {}) -> Array:
	var v: Array = []
	const RIJ := [
		"..aaaaaaaa..",
		".aaaaaaaaaa.",
		"aaaaaaaaaaaa",
		"aa.bbbbbb.aa",
		"aab......baa",
		"aab.bb.b.baa",
		"aab.b.b..baa",
		"aab.bb.b.baa",
		"aab......baa",
		"aab.b.bb.baa",
		"aab.bb.b.baa",
		"aab.b.bb.baa",
		"aab......baa",
		"aab.bbb..baa",
		"aab.b.b..baa",
		"aab.b..bbbaa",
		"aab.bb...baa",
		"aab......baa",
		"aa.bbbbbb.aa",
		"aaaaaaaaaaaa",
		".aaaaaaaaaa.",
		"....aaaa....",
		"....aaaa....",
		".....aa....."]
	for r in RIJ.size():
		for c in 12:
			var l: String = RIJ[r][c]
			if l == "." and (r < 3 or r > 19 or c < 2 or c > 9): continue
			for y in 2: v.append({"x": c - 6, "y": y, "z": r - 12, "k": HOUT[3] if y == 0 else (HOUT[5] if l == "b" else (HOUT[2] if l == "a" else HOUT[3].lerp(HOUT[2], 0.5)))})
	return v

## Toonbank met een glazen kast. beeld: 0 de taart staat stil, 1 hij kijkt onder zijn rand uit, 2 .. 4 loopt, 5 botst tegen het glas, 6 kijkt om.
static func toonbank(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	const G := [Color("#A5D8C6"), Color("#84C4AF"), Color("#6AAA98"), Color("#558C80")]
	# kast
	Vorm.bx(v, -13, 1, -7, 26, 8, 14, G[1])
	Vorm.bx(v, -12, 0, -6, 24, 1, 12, HOUT[5])
	for q in [[-12, 7], [-4, 7], [4, 7]]:
		Vorm.verf(v, q[0] + 1, q[0] + 7, 2, 7, 6, 6, G[0])
		Vorm.verf(v, q[0] + 2, q[0] + 6, 3, 6, 6, 6, G[1])
	Vorm.verf(v, 12, 12, 2, 7, -5, 5, G[0])
	Vorm.verf(v, 12, 12, 3, 6, -4, 4, G[1])
	Vorm.bx(v, -14, 9, -8, 28, 1, 16, HOUT[1])
	Vorm.verf(v, -12, 11, 9, 9, -6, 5, Palet.WITHOUT[0])
	# drie koeken van gisteren op een bord
	Vorm.cil(v, 8, 10, 0, 4.4, 1, Palet.BLAUW[1])
	for q in [[6, -2], [9, 1], [6, 2]]: Vorm.cil(v, q[0], 11, q[1], 2.1, 1, KORST[1])
	Vorm.cil(v, 8, 12, 0, 2.1, 1, KORST[0])
	for q in [[7, 0], [8, 1], [9, -1]]: Vorm.verf(v, q[0], q[0], 12, 12, q[1], q[1], KORST[4])
	# de taart
	var tx: int = [-6, -6, -4, -3, -1, 0, -3][k]
	var ty: int = 11 if k == 0 else (13 if k != 3 else 14)
	Vorm.cil(v, -6, 10, 0, 6.6, 1, Palet.WITHOUT[0])
	if k > 0:
		var stap: int = [0, 0, 1, -1, 1, 0, 0][k]
		for z in [-2, 2]: Vorm.bx(v, tx - 1 + stap * signi(z), 11 if k != 3 else 11 + int(z > 0), z - 1, 4, 1, 2, Palet.HERFST[2])
		Vorm.cil(v, tx, 12, 0, 4.2, ty - 12, OOG)
	_taart(v, tx, ty, k)
	# het glas: alleen de koperen lijst, dan blijft de taart goed te zien
	for x in [-13, 12]:
		for z in [-7, 6]: Vorm.bx(v, x, 10, z, 1, 13, 1, Palet.GEEL[3])
	for x in range(-13, 13):
		for z in [-7, 6]: v.append({"x": x, "y": 23, "z": z, "k": Palet.GEEL[2]})
	for z in range(-7, 7):
		for x in [-13, 12]: v.append({"x": x, "y": 23, "z": z, "k": Palet.GEEL[2]})
	return v

static func _taart(v: Array, tx: int, ty: int, k: int) -> void:
	var n := v.size()
	Vorm.cil(v, tx, ty, 0, 5.3, 6, Palet.GEEL[1])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var h := Vector2(q["x"] - tx, q["z"]).angle()
		var y: int = q["y"] - ty
		if y == 2: q["k"] = Palet.ROOD[1]
		if y == 5 or (y == 4 and int(roundi((h + PI) * 5.0)) % 3 != 0) or (y == 3 and int(roundi((h + PI) * 5.0)) % 3 == 1): q["k"] = Palet.ROZE[2]
		if y == 5 and Vector2(q["x"] - tx, q["z"]).length() < 4.0: q["k"] = Palet.ROZE[1]
	for i in 5:
		var h := TAU * i / 5.0 + 0.3
		Vorm.bx(v, tx + roundi(cos(h) * 3.6), ty + 6, roundi(sin(h) * 3.6), 1, 1, 1, Palet.WITHOUT[0])
	Vorm.bx(v, tx - 1, ty + 6, -1, 2, 2, 2, Palet.ROOD[2])
	Vorm.bx(v, tx, ty + 8, 0, 1, 2, 1, Palet.GRAS[5])
	if k > 0:
		# twee ogen in het glazuur, aan de voorkant (+z) en een beetje opzij
		for x in ([1, 4] if k != 6 else [-3, 0]):
			var z := 5 if absi(x) < 3 else 4
			Vorm.bx(v, tx + x - 1, ty + 1, z, 2, 3, 1, Palet.WITHOUT[0])
			Vorm.bx(v, tx + x - (0 if k != 6 else 1), ty + 1, z, 1, 2, 1, OOG)

## Meelzak. leeg (true): hij staat nog, maar er zit alleen lucht in. beeld: 0 staat, 1 wiebelt, 2 zakt in, 3 bijna plat, 4 pannenkoek.
static func zak(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var r: Array = Palet.ZAND
	var hoog: float = [8.4, 9.2, 5.6, 2.8, 1.0][k]
	var breed: float = [6.8, 6.0, 8.0, 9.4, 10.4][k]
	var mid := hoog * 0.62
	Vorm.ell(v, 0, mid, 0, breed, hoog, breed * 0.9, r[2], {"e": 2.8, "ymin": 0})
	Vorm.spikkel(v, 0, [r[1], r[3]], 0.10, 2)
	var top := floori(mid + hoog)
	for q in v:
		if q["y"] >= top and k > 1: q["k"] = r[1]
		if k > 1 and k < 4 and posmod(int(q["y"]) + int(q["x"]) / 4, 3) == 0: q["k"] = r[3]       # plooien
	if k < 4:
		Vorm.cil(v, 0, top, 0, 2.6, 2, Palet.BLAUW[3])
		Vorm.cil(v, 0, top + 2, 0, 3.0, 1, r[2])
		Vorm.cil(v, 0, top + 3, 0, 4.2 if k != 1 else 4.8, 2, r[1])
		Vorm.cil(v, 0, top + 4, 0, 2.4, 1, r[4])
	else:
		Vorm.cil(v, 4, 2, 3, 2.6, 1, Palet.BLAUW[3])
		Vorm.cil(v, 6, 2, 5, 3.2, 1, r[1])
	# een molentje op de voorkant
	if k < 3:
		var h := int(hoog * 0.5)
		for q in [[0, 0], [1, 1], [2, 2], [-1, -1], [-2, -2], [1, -1], [2, -2], [-1, 1], [-2, 2]]: Vorm.oog(v, h + 1 + q[0], q[1], 1, Palet.BLAUW[3])
	return v

# ------------------------------------------------------------------ grapjes

## Deeg met een buidel, net als bakker Bol: er steekt een koekje uit. beeld: 0 1 ademt, 2 ingedrukt (het koekje wipt omhoog), 3 veert op;
## na drie tikken: 4 rijst, 5 ogen en oren open, 6 roept, 7 zakt in (het koekje ligt bovenop).
## Het deeg kijkt schuin naar ons toe: f = naar voren, s = naar rechts.
static func deeg(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var rx: float = [8.4, 8.7, 9.6, 7.8, 8.2, 8.4, 8.4, 10.6][k]
	var hoog: int = [7, 8, 4, 10, 14, 17, 18, 2][k]
	var rand: int = [3, 4, 2, 4, 4, 4, 4][k] if k < 7 else -1                # hoe hoog de buidel is
	var koek_y: float = [4.6, 5.6, 6.0, 5.0, 5.0, 5.0, 5.0, 0.0][k]
	var oy := hoog - 5                                                        # de ogen
	for x in range(-12, 13):
		for z in range(-12, 13):
			var f := (x + z) / sqrt(2.0)
			var s := (x - z) / sqrt(2.0)
			var plat := Vector2(x, z).length()
			for y in range(0, 30):
				var lijf := pow(plat / (rx + 0.4), 2.8) + pow(y / (hoog + 0.8), 2.8)
				var c = null
				if lijf <= 1.0:
					c = DEEG[2] if y == 0 else (DEEG[0] if y >= hoog - 1 else DEEG[1])
					if k >= 4 and k < 7 and f > 3.0:
						var o := absf(s) - 4.0
						if k == 4 and y == oy - (1 if o > 0.4 else 0) and absf(o) < 1.7: c = DEEG[4]
						if k > 4 and y >= oy - 1 and y <= oy + 1 and absf(o) < 0.8: c = OOG
						if k > 4 and y == oy - 2 and absf(absf(s) - 5.4) < 1.0: c = BOL[1]
				if k < 7:
					# de buidel met een donkere rand, en daarachter het koekje
					if absf(f - rx) <= 0.8 and Vector2(s, y - koek_y).length() <= 3.4: c = _koekkleur(s, y - koek_y)
					var bol := rx + 2.4 - s * s * 0.07
					if f > rx - 2.0 and f <= bol and absf(s) <= 4.9 and y <= rand and (y > 0 or absf(s) < 4.0):
						c = DEEG[4] if y == rand and f < bol - 0.9 else (DEEG[0] if y == rand else (DEEG[3] if absf(s) > 4.2 else DEEG[1]))
				elif y in [3, 4] and Vector2(x, z).length() <= 3.4: c = _koekkleur(x, z)
				if k >= 4 and k < 7:
					# een smal snuitje met een donker neusje, en oren als blaadjes: eerst slap, dan rechtop
					if Vector3((f - rx + 0.6) / 2.6, (y - oy + 2.6) / 1.9, s / 2.7).length() <= 1.0:
						c = KORST[4] if y >= oy - 2 and f > rx and absf(s) < 1.5 else Palet.WITHOUT[0]
					if k == 6 and f > rx - 2.5 and f < rx + 0.8 and absf(s) < 1.6 and y in [oy - 6, oy - 5]: c = Color("#C0787A")
					var t := (y - hoog + 1.0) / 9.0 if k > 4 else (absf(s) - 5.0) / 6.0
					if t >= 0.0 and t <= 1.0 and absf(f) < 1.1:
						var breed := 2.3 * pow(sin(PI * (0.12 + 0.82 * t)), 0.7)
						var af := absf(absf(s) - 4.0 - t * 2.6) if k > 4 else absf(y - hoog + 1.0 + t * 2.0)
						if af <= breed: c = BOL[0] if k > 4 and f > 0.0 and af < breed - 1.0 and t > 0.12 else DEEG[1]
				if k in [5, 6]:
					var a := Vector2(absf(s), y)
					var punt := Geometry2D.get_closest_point_to_segment(a, Vector2(7, 6), Vector2(11.5, 6 if k == 5 else 12))
					if a.distance_to(punt) <= 1.4 and absf(f - 1.0) <= 1.3: c = DEEG[1]
				if c != null: v.append({"x": x, "y": y, "z": z, "k": c})
	return v

## Een rond koekje met stukjes chocola; a en b vanaf het midden.
static func _koekkleur(a: float, b: float) -> Color:
	for q in [Vector2(1.6, 1.4), Vector2(-1.4, 1.8), Vector2(0, 0), Vector2(-2.2, -0.6), Vector2(1.4, -1.6)]:
		if Vector2(a, b).distance_to(q) < 0.75: return KORST[4]
	return KORST[2] if Vector2(a, b).length() > 2.7 else KORST[1]

## Peperkoeken klok met suikerglazuur, aan de rechter muur. beeld 0 1 de slinger, 2 luikjes open, 3 de koek komt eruit, 4 de koek roept.
static func koekklok(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	const B := [Color("#D39A66"), Color("#BC8152"), Color("#9C6845")]
	Vorm.bx(v, -7, 0, 0, 14, 15, 3, B[1])
	Vorm.verf(v, -7, 6, 0, 1, 0, 2, B[2])
	for y in 10:                                    # het dak
		var w := 11 - y
		Vorm.bx(v, -w, 14 + y, 0, w * 2, 1, 3, B[1])
		for x in [-w, w - 1]: Vorm.bx(v, x, 14 + y, 0, 1, 2, 5, Palet.WITHOUT[0])
	for x in range(-10, 10):                        # druipend glazuur
		if posmod(x, 4) == 1: Vorm.bx(v, x, 12 - (posmod(x, 8) / 5), 3, 1, 3, 1, Palet.WITHOUT[0])
	for x in range(-5, 5):
		for y in range(-5, 5):
			var d := Vector2(x + 0.5, y + 0.5).length()
			if d < 4.9: Vorm.bx(v, x, 6 + y, 3, 1, 1, 1, Palet.ROZE[2] if d > 3.9 else Palet.WITHOUT[0])
	Vorm.verf(v, 0, 0, 6, 9, 3, 3, OOG)
	Vorm.verf(v, 0, 2, 6, 6, 3, 3, OOG)
	for q in [[-6, 12, Palet.ROOD[2]], [5, 12, Palet.GEEL[2]], [-6, 1, Palet.MINT[2]], [5, 1, Palet.LILA[2]]]: Vorm.bx(v, q[0], q[1], 3, 1, 1, 1, q[2])
	# het luikje onder de nok
	if k < 2:
		Vorm.bx(v, -3, 14, 3, 6, 6, 1, B[0])
		Vorm.bx(v, 0, 14, 4, 1, 6, 1, B[2])
	else:
		Vorm.bx(v, -3, 14, 2, 6, 6, 1, ROET)
		Vorm.bx(v, -4, 14, 3, 1, 6, 3, B[0])
		Vorm.bx(v, 3, 14, 3, 1, 6, 3, B[0])
	if k > 2:
		var z0 := 9 if k == 3 else 12
		for z in range(3, z0): Vorm.bx(v, -1 + z % 2, 16 + (z / 2) % 2, z, 1, 1, 1, Palet.STEEN[3])
		for x in range(-5, 5):
			for y in range(-5, 5):
				var d := Vector2(x + 0.5, y + 0.5).length()
				if d > 4.8: continue
				Vorm.bx(v, x, 17 + y, z0, 1, 1, 2, KORST[0] if d < 4.0 else KORST[2])
		for q in [[-3, 19], [2, 14], [-3, 14], [3, 17], [0, 20]]: Vorm.bx(v, q[0], q[1], z0 + 2, 1, 1, 1, KORST[4])
		for x in [-2, 1]: Vorm.bx(v, x, 17, z0 + 2, 1, 2, 1, OOG)
		if k == 4: Vorm.bx(v, -1, 14, z0 + 2, 2, 2, 1, Color("#A85F4E"))
		else: Vorm.bx(v, -1, 15, z0 + 2, 2, 1, 1, OOG)
	# slinger met een krakeling
	var s := -1 if k == 0 else (1 if k == 1 else 0)
	for i in 6: Vorm.bx(v, roundi(s * i / 3.0), -1 - i, 1, 1, 1, 1, Palet.GEEL[3])
	const KR := [".bb.bb.", "b..b..b", "b.b.b.b", ".b...b.", "..bbb.."]
	for r in KR.size():
		for c in 7:
			if KR[r][c] == "b": Vorm.bx(v, s * 2 - 3 + c, -7 - r, 1, 1, 1, 2, KORST[2])
	return v

## Mand met drie stokbroden die kunnen zingen. beeld 0 stil, 1 .. 3 om de beurt een brood omhoog, 4 allemaal.
## De broden zijn getekend, in blokjes van 2 px: als voxels werden het houten paaltjes.
static func broodkoor(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var mand: Array = []
	for y in 10:
		var r := 7.2 + y * 0.12
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > r or (d < r - 1.4 and y > 0): continue
				mand.append({"x": x, "y": y, "z": z, "k": HOUT[1] if y > 7 else (HOUT[2] if (int(Vector2(x, z).angle() * 7.0 + 25) + y / 2) % 2 else HOUT[3])})
	var achter := Art.bak(mand)
	var voor := Art.bak(mand.filter(func(q): return q["x"] + q["z"] >= 1))
	const B := 60
	const H := 84
	const O := Vector2i(30, 68)                 # het voetpunt in dit plaatje
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	img.blend_rect(achter.img, Rect2i(Vector2i.ZERO, achter.img.get_size()), O + Vector2i(achter.dx, achter.dy))
	# elk brood: voet (x, y), hoogte, hoe schuin, dikte
	var wie := [[-5, -10, 40, -0.16, 6.4], [6, -11, 46, 0.12, 6.8], [1, -3, 34, 0.03, 6.8]]
	for i in 3:
		var q: Array = wie[i]
		var zingt := k == i + 1 or k == 4
		_stokbrood(img, O + Vector2i(q[0], q[1]), q[2] + (12 if zingt else 0), q[3], q[4], zingt)
	img.blend_rect(voor.img, Rect2i(Vector2i.ZERO, voor.img.get_size()), O + Vector2i(voor.dx, voor.dy))
	return Art.Plaat.new(img, -O.x, -O.y)

static func _stokbrood(img: Image, voet: Vector2i, hoog: int, schuin: float, dik: float, zingt: bool) -> void:
	var rand := KORST[4].lerp(OOG, 0.25)
	for laag in 2:
		for y in range(-2, hoog + 3):
			for x in range(-16, 17):
				var by := (y >> 1) * 2 + 0.5
				var bx := x + 0.0
				var mid := by * schuin
				# een lang ovaal: overal even dik, bovenaan rond
				var r := dik
				var af := hoog - by
				if af < dik * 1.7: r = dik * sqrt(maxf(0.0, 1.0 - pow(1.0 - af / (dik * 1.7), 2.0)))
				var u := bx - mid
				var plek := voet + Vector2i(x, -y)
				if plek.x < 0 or plek.y < 0 or plek.x >= img.get_width() or plek.y >= img.get_height(): continue
				if laag == 0:
					if absf(u) < r + 1.0 and af > -1.5 and r > 0.0: img.set_pixelv(plek, rand)
					continue
				if absf(u) > r or af < 0.0: continue
				var t := u / dik                         # -1 links (schaduw) .. 1 rechts (licht)
				var k: Color = KORST[2] if t < -0.45 else (KORST[1] if t < 0.5 else KORST[0])
				# schuine sneden met een lichte binnenkant
				var s := posmod(int(af) + (int(floorf(u / 2.0)) * 1) - 5, 12)
				if af > 6.0 and absf(t) < 0.62 and not (zingt and af < 22.0):
					if s < 3: k = DEEG[1] if t > -0.4 else DEEG[2]
					elif s < 4: k = KORST[3]
				if zingt:
					var ox := absf(u - 0.5)
					if af > 8.0 and af < 13.0 and ox > 1.8 and ox < 4.4: k = OOG
					if af > 14.0 and af < 19.0 and Vector2(u, (af - 16.5) * 0.9).length() < 2.4: k = Color("#A85F4E")
				img.set_pixelv(plek, k)

# ------------------------------------------------------------------ platte plaatjes op de rechter muur

## Zet een vlak plaatje schuin op de rechter muur: a loopt naar rechts en b omhoog, in px vanaf de plek van het ding.
static func _op_muur(b: int, h: int, f: Callable) -> Art.Plaat:
	var img := Image.create_empty(b, h + b / 2 + 1, false, Image.FORMAT_RGBA8)
	for a in b:
		for y in h:
			var k = f.call(a, y)
			if k != null: img.set_pixel(a, h - 1 - y + a / 2, k)
	return Art.Plaat.new(img, 0, -h)

const GANS := [
	["...........bbbb...", "..........bbbbbb..", "..........bb.bbb..", "..........bbbbbbbb", "...........bbb....", "...........bbb....", "..........bbbb....", "bb......bbbbbb....", ".bbbbbbbbbbbbb....", ".bbbbccccbbbbb....", "..bbbbccccbbbb....", "..bbbbbbbbbbb.....", "....bbbbbbbb......", "......b...b.......", "......b...b.......", ".....bbb.bbb......"],
	["..................", "..................", "..................", "..................", "..................", ".............bbbb.", "............bbbbbb", "bb......bbbbbb.bbb", ".bbbbbbbbbbbbbbbbb", ".bbbbccccbbbbb.bb.", "..bbbbccccbbbb....", "..bbbbbbbbbbb.....", "....bbbbbbbb......", "......b...b.......", "......b...b.......", ".....bbb.bbb......"],
	["...........bbbb...", "..........bbbbbb..", "..........bb.bbb..", "..........bbbbbbbb", "...........bbb....", ".....bbbbbbbbb....", "...bbbbbbbbbbbb...", "bbbbbbbbbbbbbbbb..", ".bbbbbbbbbbbbbbb..", ".bbbbccccbbbbbbb..", ".bbbbbccccbbbbbb..", ".bbbbbbbbbbbbbbb..", "..bbbbbbbbbbbbb...", "....bbbbbbbbb.....", ".....bb...bb......", "....bbb..bbb......"],
]
const TEGELBROOD := ["....bbbbbbb....", "..bbccbccbccb..", ".bccbccbccbccb.", "bcccccccccccccb", "bcccccccccccccb", "bcccccccccccccb", ".bbbbbbbbbbbbb."]

## De gans op het ene tegeltje en het brood op het andere. beeld: 0 rust, 1 ruikt, 2 stapt over de rand, 3 hapt, 4 op en dik, 5 loopt terug, 6 dik op zijn eigen tegel.
static func tegelgans(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var l := Vector3(0.90, 0.88, 0.94)
	var blauw: Color = Palet.BLAUW[4].lerp(Palet.BLAUW[3], 0.45)
	var licht: Color = Palet.BLAUW[1]
	var kl := {"b": Color(blauw.r * l.x, blauw.g * l.y, blauw.b * l.z), "c": Color(licht.r * l.x, licht.g * l.y, licht.b * l.z)}
	var lagen: Array = []
	if k < 3: lagen.append([TEGELBROOD, 29, 5])
	elif k == 3: lagen.append([["bbbbb....", "ccbccb...", "bccbccb..", ".cccccb..", "..cccccb.", ".ccccccb.", "bbbbbbb.."], 35, 5])
	else: lagen.append([["b...b..b.b", "..b..b...b"], 31, 4])
	lagen.push_front([GANS[[0, 1, 0, 1, 2, 2, 2][k]], [3, 5, 12, 18, 22, 12, 3][k], [4, 4, 7, 4, 4, 5, 4][k]])
	return _op_muur(48, 25, func(a: int, y: int):
		for q in lagen:
			var rij: int = q[2] + q[0].size() - 1 - y
			var kol: int = a - q[1]
			if rij >= 0 and rij < q[0].size() and kol >= 0 and kol < q[0][rij].length() and q[0][rij][kol] != ".": return kl[q[0][rij][kol]]
		return null)

## Wat er voor het raam langs komt. beeld 0 niets; 1 oren, 2 een koe kijkt naar binnen, 3 tong onderaan, 4 tong omhoog, 5 veeg op het glas, 6 alleen de veeg.
static func koeraam(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var zak: float = [99, -22, 0, 0, 0, -10, 99][k]
	const B := 48
	const H := 56
	return _op_muur(B, H, func(a: int, y: int):
		if k == 0: return null
		# de spijlen van het raam blijven ervoor
		if a < 4 or a > 45 or a in [24, 25] or y < 3 or y in [28, 29]: return null
		var x := (a - 24.5) / 1.06
		var h := (y - zak) / 1.16
		# de tong op het glas
		if k == 3 and Vector2(x / 6.0, (h - 7.0) / 6.0).length() < 1.0: return Palet.ROZE[2] if absf(x) > 0.8 else Palet.ROZE[3]
		if k == 4:
			var tx := x - (h - 6.0) * 0.18
			if h > 4 and h < 36 and absf(tx) < 6.0 - maxf(0.0, h - 30.0): return Palet.ROZE[2] if absf(tx) > 0.8 else Palet.ROZE[3]
		if k >= 5:
			var tx := x - (y - 6.0) * 0.18
			if y > 6 and y < 46 and absf(tx) < 6.5 and posmod(int(tx * 1.0) + y / 6, 4) < 2: return Color("#EAF7F8")
		if k == 6: return null
		# snuit, zandkleurig: een roze neus met twee gaten leest als een ander dier
		var sn := Vector2(x / 13.0, (h - 9.0) / 8.0).length()
		if sn < 1.0:
			if Vector2((absf(x) - 6.0) / 2.2, (h - 11.0) / 1.7).length() < 1.0: return KORST[4]
			if h < 5.0 and h > 3.5 and absf(x) < 6.0: return KORST[4]
			return Palet.ZAND[2] if h > 6 else Palet.ZAND[3]
		# kop
		if absf(x) < 11.5 - maxf(0.0, h - 30.0) * 0.8 and h < 38 and h > 6:
			if absf(absf(x) - 7.0) < 2.2 and h > 21 and h < 27: return OOG if absf(x) > 6.0 or h < 25 else Palet.WITHOUT[0]
			if x > 2.0 + sin(h * 0.4) * 1.5 and h > 16: return KORST[4]
			return Palet.WITHOUT[0]
		# oren en hoorns
		if Vector2((absf(x) - 16.0) / 6.0, (h - 29.0 + absf(x) * 0.12) / 3.4).length() < 1.0: return KORST[4] if Vector2((absf(x) - 16.0) / 3.6, (h - 27.0) / 1.6).length() > 1.0 else Palet.ROZE[1]
		if absf(absf(x) - 9.0) < 2.0 and h >= 36 and h < 42: return Palet.PLEISTER[2]
		# lijf erachter
		if h < 22 and absf(x) < 20.0 and h > 0: return KORST[4] if sin(x * 0.4 + h * 0.2) > 0.2 else Palet.WITHOUT[1]
		return null)

## Stofjes meel in het zonlicht. 8 beeldjes; ze zakken langzaam en komen boven weer terug.
static func stofjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const H := 72
	var img := Image.create_empty(64, H, false, Image.FORMAT_RGBA8)
	for i in 15:
		var y := posmod(Ruis.heel(i, 1, 9) % H + k * 9 / (1 + i % 2), H) if i % 2 == 0 else (Ruis.heel(i, 1, 9) + k * 9) % H
		if i % 2 == 0: y = (Ruis.heel(i, 1, 9) + k * 9) % H
		var x := 14 + Ruis.heel(i, 2, 9) % 48 - y * 12 / H + int(2.0 * sin(k * TAU / 8.0 + i))
		if (k + i) % 4 == 3 or x < 0 or x > 62: continue
		img.set_pixel(x, y, Color("#FFF9E4"))
		if i % 5 == 0: img.set_pixel(x + 1, y, Color("#FFF9E4"))
	return Art.Plaat.new(img, -32, -H)

# ------------------------------------------------------------------ kleine dingen aan de muur

## Portret van oma kangoeroe, de eerste bakker, voor de rechter muur. Uit de zak van haar schort kijkt de kleine Bol.
## beeld: 0 rust, 1 knipoog, 2 tong uit, 3 de kleine Bol komt omhoog met een koek, 4 oma hapt erin.
static func oma(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var TEKEN := [
		"..Q..........Q..",
		".QuQ..wwww..QuQ.",
		".QuQ.wwwwww.QuQ.",
		".QuuqwwwwwwquuQ.",
		"..QuqWwwwwWquQ..",
		"....qqqqqqqq....",
		"...qqqqqqqqqq...",
		"...qqkqqqqkqq...",
		"...qqkqxxqkqq...",
		"...qpqxTTxqpq...",
		"....qqxxxxqq....",
		".....QxQQxQ.....",
		"..vvvvqqqqvvvv..",
		".vvvvvvwwvvvvvv.",
		".vvvvjvvvvjvvvv.",
		".vvvvjjvvjjvvvv.",
		".vvvvjjjjjjvvvv.",
		".vvvvjkjjkjvvvv.",
		".vQQvjxTTxjvQQv.",
		".vqqrrrrrrrrqqv.",
		".vvvwwrwwwrwvvv."]
	if k in [1, 4]:
		TEKEN[7] = "...qqqqqqqkqq..." if k == 1 else "...qqqqqqqqqq..."
		TEKEN[8] = "...qkkkxxqkqq..." if k == 1 else "...qkkkxxkkkq..."
	if k == 2:
		TEKEN[11] = ".....QxrrxQ....."
		TEKEN[12] = "..vvvvqrrqvvvv.."
	if k >= 3:
		TEKEN[11] = ".....QyyyyQ....." if k == 3 else ".....QxyQxQ....."
		TEKEN[12] = "..vvvjqyyqjvvv.." if k == 3 else "..vvvjqqqqjvvv.."
		TEKEN[13] = ".vvvvjjwwjjvvvv."
		TEKEN[14] = ".vvvvjjjjjjvvvv."
		TEKEN[15] = ".vvvvjkjjkjvvvv."
		TEKEN[16] = ".vvvvjxTTxjvvvv."
		TEKEN[17] = ".vvvvjjjjjjvvvv."
		TEKEN[18] = ".vQQvjjjjjjvQQv."
	const VACHT := {"q": Color("#CB8461"), "Q": Color("#A5654A"), "u": Color("#F2B3A6"), "x": Color("#FBE7D0"), "T": Color("#7F4B3A"), "j": Color("#E3AC86")}
	var hoog := TEKEN.size() + 4
	for r in hoog:
		for c in range(1, 19):
			var rand := r < 2 or r > hoog - 3 or c < 3 or c > 16
			var l: String = "." if rand else TEKEN[r - 2][c - 2]
			v.append({"x": c - 10, "y": hoog - 1 - r, "z": 1 if rand else 0, "k": Palet.GEEL[2 if r < 2 or c < 3 else 3] if rand else (Palet.MINT[1] if l == "." else (VACHT[l] if VACHT.has(l) else Palet.LETTERS[l]))})
	return v

## Brede vensterbank voor het raam.
static func vensterbank(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 30)
	Vorm.bx(v, 0, 0, 0, b, 2, 3, Palet.WITHOUT[0])
	return v

## Koperen pannen aan een balkje, helemaal vooraan boven in beeld. Het voetpunt is de onderkant van de langste pan.
static func pannen(_p := {}) -> Array:
	var v: Array = []
	for q: Array in [[-9, 14, 5.4], [3, 4, 6.4]]:
		var x: int = q[0]
		var y: int = q[1]
		var r: float = q[2]
		for a in range(-8, 9):
			for h in range(-8, 9):
				var d := Vector2(a, h).length()
				if d > r: continue
				var k: Color = Palet.HERFST[2] if d < r - 1.4 else Palet.HERFST[3]
				if a + h > 2 and a + h < 5 and d < r - 2.0: k = Palet.HERFST[1]
				Vorm.bx(v, x + a, y + h, 0, 1, 1, 2 if d < r - 1.0 else 3, k)
		Vorm.bx(v, x, y + int(r), 0, 1, 9, 2, Palet.HERFST[4])
		Vorm.bx(v, x, y + int(r) + 9, 0, 1, 26, 1, HOUT[5])
	return v

## Een houten kist vol appels, voor de appeltaart. Staat helemaal vooraan in de hoek.
## beeld: 0 rust, 1 een rupsje steekt zijn kop uit de voorste appel, 2 komt omhoog, 3 kijkt opzij, 4 kauwt.
static func appelkist(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -12, 0, -9, 25, 9, 19, HOUT[5])
	for y in [0, 5]:
		Vorm.bx(v, -12, y, 10, 25, 4, 1, HOUT[2])
		Vorm.bx(v, 13, y, -9, 1, 4, 20, HOUT[1])
	for q in [[-12, 10], [12, 10], [13, -9]]: Vorm.bx(v, q[0], 0, q[1], 1, 10, 1, HOUT[3])
	var nr := 0
	for q: Array in [[-8, 8, -4], [1, 9, -5], [9, 8, -4], [-7, 8, 6], [2, 9, 5]]:
		var rij: Array = Palet.LOOF if nr in [1, 3] else Palet.ROOD
		Vorm.ell(v, q[0], q[1], q[2], 3.7, 3.9, 3.7, rij[1 if nr in [1, 3] else 2])
		Vorm.bx(v, q[0], q[1] + 4, q[2], 1, 1, 1, HOUT[5])
		Vorm.bx(v, q[0] + 1, q[1] + 1, q[2] + 3, 1, 2, 1, rij[0])
		nr += 1
	var k := int(p.get("beeld", 0))
	if k == 0: return v
	var y: int = 12 + [0, 1, 6, 6, 5][k]
	Vorm.cil(v, -8, 11, -4, 2.0, y - 11, Palet.GRAS[2])
	for j in range(12, y, 2): Vorm.verf(v, -11, -5, j, j, -7, -1, Palet.GRAS[3])
	var n := v.size()
	Vorm.ell(v, -8, y + 2, -4, 3.0, 2.8, 3.0, Palet.GRAS[1], {"e": 2.6})
	for x in ([-9, -7] if k != 3 else [-8, -6]):
		var voor := -99
		for i in range(n, v.size()): if v[i]["x"] == x and v[i]["y"] == y + 3: voor = maxi(voor, v[i]["z"])
		Vorm.verf(v, x, x, y + 2, y + 3, voor, voor, OOG)
	for x in [-10, -6]: Vorm.bx(v, x, y + 5, -4, 1, 2, 1, Palet.GRAS[5])
	if k == 4: Vorm.bx(v, -9, y + 1, -1, 2, 1, 1, Palet.ROOD[2])
	return v
