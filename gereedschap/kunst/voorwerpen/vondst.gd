# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat je kunt oppakken, zoals het in de wereld ligt (de naam is dezelfde als het tasplaatje in tas/tas.gd). Iets groter dan
## echt, dan zie je het op een telefoon. Voetpunt in het midden. In een plek leg je ze niet neer: het spel zet ze op een verstopplek.
const Afl6 := preload("res://tas/afl6.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const CHOCO := [Color("#AD7A5C"), Color("#8E6049"), Color("#734C3F")]
const ROEST := [Color("#D9A07C"), Color("#BE7C5A"), Color("#9A5F4C")]
const PAPIER := [Color("#FFFDF6"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const GLAS := Color("#C2E9EE")
const INKT := Color("#5B4A55")

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["ballon", "vlieger"]

static func tabel() -> Dictionary:
	return {"taart": taart, "taart_hap": func(_p := {}): return taart({"hap": true}), "taartpunt": taartpunt, "leeg_bord": leeg_bord, "koek": koek,
		"brood": brood, "appel": appel, "wortel": wortel, "honingpot": honingpot, "kaas": kaas, "chocomunt": chocomunt, "vergrootglas": vergrootglas,
		"sleutel_goud": func(_p := {}): return sleutel(Palet.GEEL.slice(1), 14), "sleutel_roest": func(_p := {}): return sleutel(ROEST, 14),
		"sleutel_klein": func(_p := {}): return sleutel(Palet.STEEN, 9), "brief": brief, "brief_open": brief_open,
		"kaartstuk1": func(_p := {}): return kaart(0, 9), "kaartstuk2": func(_p := {}): return kaart(8, 17), "kaartstuk3": func(_p := {}): return kaart(16, 25),
		"kaart_heel": func(_p := {}): return kaart(0, 25), "treinkaartje": treinkaartje, "verrekijker": verrekijker, "kompas": kompas,
		"flessenpost": flessenpost, "zaklamp": zaklamp, "zaklamp_aan": func(_p := {}): return zaklamp({"aan": true}), "handlantaarn": handlantaarn,
		"handlantaarn_aan": func(_p := {}): return handlantaarn({"aan": true}), "kaars": kaars, "kaars_aan": func(p := {}): return kaars(p.merged({"aan": true})),
		"touw": touw, "emmer_leeg": emmer_leeg, "emmer_vol": func(_p := {}): return emmer_leeg({"vol": true}), "schep": schep, "tandwiel": tandwiel,
		"hamer": hamer, "verfpot": verfpot, "kwast": kwast, "laddertje": laddertje, "visnet": visnet, "hengel": hengel, "zaadjes": zaadjes,
		"veer": veer, "schelp": schelp, "parel": parel, "glinster_blauw": glinster_blauw, "glinster_roze": glinster_roze, "glinster_groen": glinster_groen,
		"bloem": bloem, "paraplu": paraplu, "ballon": ballon, "fluit": fluit, "belletje": belletje, "muziekblad": muziekblad, "hoed": hoed, "sjaal": sjaal,
		"bril": bril, "vlieger": vlieger, "medaille": medaille, "knoop": knoop, "bolwol": bolwol, "kussen": kussen, "kroon": kroon, "strandbal": strandbal, "tuingieter": tuingieter,
		"zwengel": zwengel, "meel": meel, "kaartje": kaartje, "stopbord": stopbord, "steen_door": func(_p := {}): return woordsteen([[-4, -2], [0, 1], [3, 4]]),
		"steen_buiten": func(_p := {}): return woordsteen([[-5, -4], [-2, -1], [1, 2], [4, 5]]), "blikje": blikje,
		"glas": func(_p := {}): return load("res://tas/afl4.gd").glas_v(), "kussen_ster": func(_p := {}): return load("res://tas/afl4.gd").kussen_ster_v(), "steen_later": func(_p := {}): return woordsteen([[-4, -3], [-1, 0], [2, 4]]),
		"steen_bericht": func(_p := {}): return load("res://tas/afl5.gd").steen_v(), "steen_bericht_thee": func(_p := {}): return load("res://tas/afl5.gd").steen_v(true),
		"brief_s": func(_p := {}): return load("res://tas/afl5.gd").brief_s_v(), "draad": func(_p := {}): return load("res://tas/afl5.gd").draad_v(),
		"peper": func(_p := {}): return load("res://tas/afl5.gd").peper_v(), "tulp": func(_p := {}): return load("res://tas/afl5.gd").tulp_v(),
		"brieven3": func(_p := {}): return load("res://tas/afl5.gd").brieven_v(3), "brieven2": func(_p := {}): return load("res://tas/afl5.gd").brieven_v(2),
		"groetstenen": func(p := {}): return Afl6.groetstenen_v(p), "lade": func(p := {}): return Afl6.lade_v(p), "postbrief": func(p := {}): return Afl6.postbrief_v(p)}

## Een tekening van letters (Palet.LETTERS) als voxels. as "x": staat rechtop en kijkt naar rechts; "z": naar links; "y": ligt plat.
## (x, y, z) = het midden onderaan (staand) of het midden (plat). dik = voxels naar achteren (plat: omlaag).
static func plaat(v: Array, rijen: Array, x: int, y: int, z: int, as_: String, dik := 1, eigen := {}) -> void:
	var b: int = rijen[0].length()
	var h: int = rijen.size()
	for r in h:
		for c in rijen[r].length():
			var l: String = rijen[r][c]
			if l == "." or l == " ": continue
			var k: Color = eigen.get(l, Palet.LETTERS.get(l, Color.WHITE))
			for d in dik:
				if as_ == "x": v.append({"x": x - d, "y": y + h - 1 - r, "z": z + b / 2 - c, "k": k})
				elif as_ == "z": v.append({"x": x - b / 2 + c, "y": y + h - 1 - r, "z": z - d, "k": k})
				else: v.append({"x": x - b / 2 + c, "y": y - d, "z": z - h / 2 + r, "k": k})

## Een liggende rol langs x; `r` = lijst van stralen, een per voxel.
static func rol(v: Array, x: int, y: float, z: float, r: Array, k) -> void:
	for i in r.size():
		var s: float = r[i]
		for yy in range(floori(y - s), ceili(y + s) + 1):
			for zz in range(floori(z - s), ceili(z + s) + 1):
				if Vector2(yy - y, zz - z).length() <= s + 0.15: v.append({"x": x + i, "y": yy, "z": zz, "k": k[i] if k is Array else k})

## Een hengsel: een boog boven (0, y, 0), langs x of z.
static func hengsel(v: Array, y: int, r: float, hoog: float, k: Color, langs_z := true) -> void:
	var n := int(r * 5)
	for i in n + 1:
		var h := PI * i / n
		var a := roundi(cos(h) * r)
		Vorm.bx(v, 0 if langs_z else a, y + roundi(sin(h) * hoog), a if langs_z else 0, 1, 1, 1, k)

# ------------------------------------------------------------------ eten

## hap (true): er is een stuk uit, aan de voorkant.
static func taart(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 1, 0, 6.4, 7, Palet.GEEL[1])
	for q in v:
		var r := Vector2(q["x"], q["z"]).length()
		var h := Vector2(q["x"], q["z"]).angle()
		if q["y"] == 3: q["k"] = Palet.ROZE[1]
		elif q["y"] == 7: q["k"] = Palet.ROZE[2]
		elif r > 5.4 and (q["y"] == 6 or (q["y"] == 5 and int(roundi((h + PI) * 5.6)) % 3 != 0) or (q["y"] == 4 and int(roundi((h + PI) * 5.6)) % 3 == 1)): q["k"] = Palet.ROZE[2]
	for i in 6:
		var h := TAU * i / 6.0 + 0.26
		var x := roundi(cos(h) * 4.4)
		var z := roundi(sin(h) * 4.4)
		Vorm.bx(v, x - 1, 8, z - 1, 2, 1, 2, Palet.WITHOUT[0])
		Vorm.bx(v, x, 9, z, 1, 1, 1, Palet.ROOD[2])
	Vorm.bx(v, -1, 8, -1, 3, 1, 3, Palet.WITHOUT[0])
	Vorm.bx(v, -1, 9, -1, 2, 2, 2, Palet.ROOD[2])
	if p.get("hap", false):
		v = v.filter(func(q): return not (q["x"] + q["z"] > 1 and absf(q["x"] - q["z"]) < (q["x"] + q["z"]) * 0.75 + 1.0))
		for q in [[3, 5], [6, 3], [5, 6]]: Vorm.bx(v, q[0], 1, q[1], 1, 1, 1, Palet.GEEL[2])
	Vorm.cil(v, 0, 0, 0, 8.2, 1, Palet.WITHOUT[0])
	return v

static func taartpunt(_p := {}) -> Array:
	var v: Array = []
	for x in 10:
		for z in range(-x / 2, x / 2 + 1):
			for y in 6: v.append({"x": 4 - x, "y": 1 + y, "z": z, "k": [Palet.GEEL[1], Palet.GEEL[1], Palet.ROZE[1], Palet.GEEL[1], Palet.GEEL[1], Palet.ROZE[2]][y]})
	Vorm.bx(v, -4, 7, -1, 3, 1, 3, Palet.WITHOUT[0])
	Vorm.bx(v, -4, 8, -1, 2, 2, 2, Palet.ROOD[2])
	Vorm.cil(v, 0, 0, 0, 7.2, 1, Palet.WITHOUT[0])
	return v

static func leeg_bord(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.4, 1, Palet.WITHOUT[0])
	for q in v.duplicate():
		var r := Vector2(q["x"], q["z"]).length()
		if r > 6.2: v.append({"x": q["x"], "y": 1, "z": q["z"], "k": Palet.BLAUW[1]})
		elif r > 5.0: q["k"] = Palet.WITHOUT[2]
	for q in [[-2, 1], [1, 2], [2, -2], [-1, -3], [3, 1], [0, 0]]: Vorm.bx(v, q[0], 1, q[1], 1, 1, 1, Palet.HOUT[3 if q[0] % 2 else 2])
	return v

static func koek(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.2, 2, Palet.HOUT[2])
	for q in v:
		if q["y"] == 1 and Vector2(q["x"], q["z"]).length() < 5.2: q["k"] = Palet.HOUT[1]
	for q in [[-4, -1, 2, 1], [-1, -4, 1, 2], [3, -3, 2, 1], [0, 0, 2, 2], [-3, 3, 2, 1], [1, 4, 1, 1], [4, 1, 1, 2]]: Vorm.bx(v, q[0], 2, q[1], q[2], 1, q[3], CHOCO[1])
	return v

static func brood(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 2.4, 0, 8.4, 4.4, 4.4, Palet.HOUT[3], {"e": 2.4, "ymin": 0})
	for q in v:
		if q["y"] <= 1: q["k"] = Palet.HOUT[2]
		elif q["y"] >= 4 and posmod(int(q["x"]) + int(q["z"]), 5) < 2 and absi(q["x"]) < 7: q["k"] = Palet.HOUT[0]
	return v

static func appel(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 3.4, 0, 4.4, 3.9, 4.4, Palet.ROOD[2], {"ymin": 0})
	for q in v:
		if q["y"] >= 5 and q["x"] > 0 and q["z"] < 1: q["k"] = Palet.ROOD[1]
	Vorm.bx(v, 0, 7, 0, 1, 1, 1, Palet.ROOD[3])
	Vorm.bx(v, 0, 8, 0, 1, 2, 1, Palet.HOUT[5])
	Vorm.bx(v, 1, 9, -1, 3, 1, 2, Palet.LOOF[2])
	Vorm.bx(v, 2, 10, -1, 1, 1, 1, Palet.LOOF[1])
	return v

static func wortel(_p := {}) -> Array:
	var v: Array = []
	var o := [Color("#F2A05F"), Color("#DB8450")]
	rol(v, -4, 2.0, 0, [2.6, 2.6, 2.5, 2.4, 2.2, 2.0, 1.8, 1.6, 1.3, 1.0, 0.7, 0.3], [o[0], o[0], o[1], o[0], o[0], o[1], o[0], o[0], o[1], o[0], o[0], o[1]])
	for q in [[-10, 5, -3], [-12, 3, 0], [-10, 5, 3], [-9, 8, 0], [-11, 1, -4], [-11, 1, 4], [-8, 7, -3]]: Vorm.tak(v, Vector3(-5, 2, 0), Vector3(q[0], q[1], q[2]), 0.0, Palet.LOOF[2 if q[2] else 3])
	return v

static func honingpot(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4, 0, 5.2, 5.0, 5.2, Palet.GEEL[3], {"e": 2.8, "ymin": 0})
	Vorm.verf(v, 3, 9, 1, 5, -3, 3, PAPIER[0])
	Vorm.verf(v, 3, 9, 3, 4, -1, 1, Palet.GEEL[2])
	Vorm.verf(v, 3, 9, 3, 4, 0, 0, INKT)
	Vorm.cil(v, 0, 8, 0, 4.4, 1, Palet.GEEL[2])
	for q in [[4, 7, 2], [4, 6, 2], [2, 7, 4], [2, 6, 4], [2, 5, 5], [-1, 7, 4]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.GEEL[1])
	Vorm.cil(v, 0, 9, 0, 3.6, 2, Palet.HOUT[2])
	Vorm.tak(v, Vector3(0, 10, 0), Vector3(3, 15, -3), 0.4, Palet.HOUT[3])
	return v

static func kaas(_p := {}) -> Array:
	var v: Array = []
	for x in 12:
		var half := 1 + int((11 - x) * 0.42)
		for z in range(-half, half + 1):
			for y in 6:
				if y == 5: v.append({"x": x - 6, "y": y, "z": z, "k": Palet.GEEL[1]})
				else: v.append({"x": x - 6, "y": y, "z": z, "k": Palet.GEEL[2]})
	v = v.filter(func(q): return not (Vector2(q["x"] + 2, q["z"] - 1).length() < 1.5 and q["y"] == 5))
	for q in v:
		if (Vector2(q["x"] - 1, q["y"] - 2).length() < 1.5 or Vector2(q["x"] + 4, q["y"] - 3).length() < 1.2) and q["z"] > 0: q["k"] = Palet.GEEL[4]
	return v

static func chocomunt(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.4, 2, Palet.GEEL[3])
	for q in v:
		var r := Vector2(q["x"], q["z"]).length()
		if q["y"] == 1: q["k"] = Palet.GEEL[1] if r > 4.4 else Palet.GEEL[2]
	for q in [[0, 1], [1, 0], [1, 1], [0, 0], [-1, 2], [-2, 0], [0, -2], [2, -1]]: Vorm.verf(v, q[0], q[0], 1, 1, q[1], q[1], Palet.GEEL[4])
	for q in v:
		if q["x"] + q["z"] > 5: q["k"] = CHOCO[1]
	return v

# ------------------------------------------------------------------ speuren en op pad

static func _ring(v: Array, cx: float, y: int, cz: float, r: float, dik: float, h: int, k: Color) -> void:
	for x in range(floori(cx - r), ceili(cx + r) + 1):
		for z in range(floori(cz - r), ceili(cz + r) + 1):
			var d := Vector2(x - cx, z - cz).length()
			if d <= r + 0.15 and d > r - dik: Vorm.bx(v, x, y, z, 1, h, 1, k)

static func vergrootglas(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, -4, 0, 0, 4.6, 1, GLAS)
	for q in v:
		if q["x"] - q["z"] in [-5, -4, -1]: q["k"] = Color.WHITE
	_ring(v, -4, 0, 0, 5.8, 1.5, 2, Palet.GEEL[3])
	Vorm.bx(v, 2, 0, -1, 2, 2, 2, Palet.GEEL[4])
	Vorm.bx(v, 4, 0, -1, 7, 2, 2, Palet.HOUT[4])
	return v

static func sleutel(rij: Array, lang := 14) -> Array:
	var v: Array = []
	var groot := lang > 10
	var r := 4.4 if groot else 3.2
	var x0 := -8 if groot else -5
	_ring(v, x0 + r, 0, 0, r, 1.8 if groot else 1.4, 1, rij[1])
	var x1 := x0 + int(r * 2)
	var eind := x1 + (10 if groot else 7)
	Vorm.bx(v, x1, 0, 0 if not groot else -1, eind - x1, 1, 1 if not groot else 2, rij[1])
	Vorm.bx(v, x1, 0, -1, 1, 2, 3 if not groot else 2, rij[2])
	for q in ([[eind - 2, 4, 2], [eind - 6, 3, 2]] if groot else [[eind - 1, 3, 1], [eind - 3, 2, 1]]): Vorm.bx(v, q[0], 0, 1, q[2], 1, q[1], rij[1])
	if not groot: Vorm.bx(v, x0 + 3, 0, 0, 1, 1, 1, Palet.ROZE[3])
	if rij == ROEST: Vorm.spikkel(v, 0, [ROEST[0], ROEST[2]], 0.4, 4)
	return v

static func brief(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -6, 0, -4, 13, 1, 9, PAPIER[0])
	for x in range(-6, 7):
		var z := -4 + roundi((6.5 - absf(x)) * 0.7)
		for k in range(-4, z): Vorm.verf(v, x, x, 0, 0, k, k, PAPIER[1])
		Vorm.verf(v, x, x, 0, 0, z, z, PAPIER[3])
	Vorm.bx(v, -1, 1, 0, 3, 1, 2, Palet.ROOD[2])
	return v

static func brief_open(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -7, 0, -1, 14, 2, 9, PAPIER[1])
	for x in range(-7, 7): Vorm.verf(v, x, x, 1, 1, 7 - (absi(x * 2 + 1) * 3) / 7, 7 - (absi(x * 2 + 1) * 3) / 7, PAPIER[3])
	Vorm.bx(v, -5, 2, -9, 10, 1, 11, PAPIER[0])
	for z in [-7, -5, -3, -1]: Vorm.verf(v, -4, 1 + posmod(z * 3, 4), 2, 2, z, z, Palet.BLAUW[3])
	return v

## Een strook van de kaart, van kolom `van` tot `tot` (heel = 0 tot 25), met scheurranden.
static func kaart(van: int, tot: int) -> Array:
	var v: Array = []
	var m := (van + tot) / 2
	for x in range(van - 1, tot + 1):
		for z in 14:
			var scheur := int([0, 1, 0, -1, 1, 0, 1, -1, 0, 1, 0, -1, 0, 0][z])
			if x < van + (scheur if van > 0 else 0) or x >= tot + (scheur if tot < 25 else 0): continue
			var k: Color = Palet.ZAND[1]
			if Vector2(x, z).length() < 6.5: k = Palet.WATER[3]
			elif absi(x - 12) + (6 - z) < 4 and z <= 6 and z > 1: k = Palet.LOOF[3]
			elif x > 2 and x < 20 and z == 10 + roundi(sin(x * 0.6)) and x % 3 != 0: k = Palet.AARDE[4]
			elif (x == 21 or z == 9) and absi(x - 21) < 3 and absi(z - 9) < 3: k = Palet.ROOD[3]
			var krul := 1 if z == 0 or z == 13 else 0
			Vorm.bx(v, x - m, 0, z - 7, 1, 1 + krul, 1, Palet.ZAND[2] if krul else k)
	return v

static func treinkaartje(_p := {}) -> Array:
	var v: Array = []
	plaat(v, ["yyyyyyyyyyyyyy", "yBB..yyyyYyyyy".replace(".", "y"), "yBlByyyByYyOOy", "yBBBBBBByYyyyy", "yBBBBBBByYyOyy", "yyRyyRyRyYyyyy", "yyyyyyyyyyyyyy"], 0, 0, 0, "y")
	return v.filter(func(q): return not (q["z"] == 0 and (q["x"] == -7 or q["x"] == 6)))

static func verrekijker(_p := {}) -> Array:
	var v: Array = []
	for z in [-4, 4]:
		Vorm.cil(v, 0, 0, z, 3.6, 3, Palet.BLAUW[4])
		Vorm.cil(v, 0, 3, z, 3.2, 6, Palet.BLAUW[3], 2.2)
		Vorm.cil(v, 0, 9, z, 2.6, 2, Palet.STEEN[5])
		Vorm.verf(v, -1, 1, 10, 10, z - 1, z + 1, GLAS)
	Vorm.bx(v, -1, 4, -1, 3, 3, 3, Palet.GEEL[2])
	return v

static func kompas(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.2, 2, Palet.GEEL[3])
	for q in v:
		if q["y"] == 1 and Vector2(q["x"], q["z"]).length() < 5.0: q["k"] = PAPIER[0]
	Vorm.verf(v, 0, 2, 1, 1, -1, 0, Palet.ROOD[2])
	Vorm.verf(v, 3, 4, 1, 1, 0, 0, Palet.ROOD[2])
	Vorm.verf(v, -3, -1, 1, 1, -1, 0, Palet.BLAUW[4])
	Vorm.verf(v, -4, -4, 1, 1, -1, -1, Palet.BLAUW[4])
	_ring(v, -8, 0, 0, 2.0, 1.1, 1, Palet.GEEL[4])
	return v

static func flessenpost(_p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.MINT
	rol(v, -8, 3.0, 0, [2.6, 3.4, 3.4, 3.4, 3.4, 3.4, 3.4, 3.4, 3.4, 3.0, 2.2, 1.5, 1.4, 1.4, 1.9, 1.2, 1.2],
		[m[2], m[1], m[0], PAPIER[1], PAPIER[0], Palet.ROOD[2], PAPIER[0], PAPIER[1], m[0], m[1], m[1], m[2], m[1], m[1], m[3], Palet.HOUT[2], Palet.HOUT[2]])
	for q in v:
		if q["x"] < 3 and q["y"] >= 6 and q["z"] in [-1]: q["k"] = Color.WHITE
	return v

static func zaklamp(p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.ROOD
	var l: Color = Palet.LICHT if p.get("aan", false) else GLAS
	rol(v, -8, 3.0, 0, [1.8, 2.3, 2.3, 2.3, 2.3, 2.3, 2.3, 2.3, 2.3, 2.6, 3.0, 3.6, 3.6], [Palet.STEEN[2], r[2], r[2], r[1], r[2], r[2], r[2], r[1], r[2], r[2], r[2], Palet.STEEN[1], Palet.STEEN[1]])
	Vorm.verf(v, 4, 4, 1, 5, -2, 2, l)
	Vorm.bx(v, -3, 5, 0, 2, 1, 1, Palet.GEEL[2])
	if p.get("aan", false):
		for q in [[7, 3, 0, 3], [6, 6, 2, 2], [6, 6, -3, 2], [7, 1, 3, 2], [7, 1, -4, 2]]: Vorm.bx(v, q[0], q[1], q[2], q[3], 1, 1, Palet.LICHT)
	return v

static func handlantaarn(p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.MINT
	var aan: bool = p.get("aan", false)
	Vorm.bx(v, -4, 0, -4, 8, 2, 8, m[3])
	Vorm.bx(v, -3, 2, -3, 6, 7, 6, Palet.LICHT if aan else GLAS)
	if aan:
		Vorm.verf(v, 2, 2, 3, 6, -1, 0, Palet.VUUR)
		Vorm.verf(v, -1, 0, 3, 6, 2, 2, Palet.VUUR)
	else:
		Vorm.verf(v, 2, 2, 2, 5, -1, 0, PAPIER[0])
		Vorm.verf(v, -1, 0, 2, 5, 2, 2, PAPIER[0])
	for q in [[-3, -3], [2, -3], [-3, 2], [2, 2]]: Vorm.bx(v, q[0], 2, q[1], 1, 7, 1, m[4])
	Vorm.bx(v, -4, 9, -4, 8, 1, 8, m[3])
	Vorm.bx(v, -3, 10, -3, 6, 1, 6, m[2])
	Vorm.bx(v, -1, 11, -1, 2, 1, 2, m[3])
	hengsel(v, 11, 4, 5, Palet.STEEN[4])
	return v

## Met p.beeld 0..2 flakkert de vlam van kaars_aan.
static func kaars(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.2, 1, Palet.GEEL[3])
	_ring(v, 0, 1, 0, 5.2, 1.1, 1, Palet.GEEL[2])
	_ring(v, 6, 1, -1, 2.0, 1.1, 1, Palet.GEEL[3])
	Vorm.bx(v, -1, 1, -1, 3, 8, 3, PAPIER[0])
	Vorm.bx(v, 2, 5, 0, 1, 3, 1, PAPIER[0])
	Vorm.bx(v, 0, 9, 0, 1, 1, 1, INKT)
	if p.get("aan", false):
		var b: int = p.get("beeld", 0) % 3
		Vorm.bx(v, -1, 10, -1, 3, 2, 3, Palet.VUUR)
		Vorm.verf(v, 1, 1, 10, 11, 0, 0, Palet.LICHT)
		Vorm.verf(v, 0, 0, 10, 11, 1, 1, Palet.LICHT)
		Vorm.bx(v, [0, 0, -1][b], 12, [0, -1, 0][b], 2, 1, 2, Palet.LICHT_D)
		Vorm.bx(v, [0, 1, -1][b], 13, [0, -1, 1][b], 1, [2, 1, 1][b], 1, Palet.LICHT_D)
	return v

# ------------------------------------------------------------------ gereedschap

static func touw(_p := {}) -> Array:
	var v: Array = []
	for y in 5:
		_ring(v, 0, y, 0, 6.2 if y % 2 == 0 else 5.6, 3.0, 1, Palet.ZAND[2] if y % 2 == 0 else Palet.ZAND[4])
	for q in v:
		if q["y"] % 2 == 0 and posmod(int(q["x"]) - int(q["z"]), 4) == 0: q["k"] = Palet.ZAND[3]
	Vorm.tak(v, Vector3(3, 1, 5), Vector3(9, 0, 6), 0.0, Palet.ZAND[2])
	Vorm.tak(v, Vector3(9, 0, 6), Vector3(11, 0, 2), 0.0, Palet.ZAND[3])
	return v

static func emmer_leeg(p := {}) -> Array:
	var v: Array = []
	var vol: bool = p.get("vol", false)
	for y in 8:
		var r := 3.6 + y * 0.24
		for x in range(-6, 7):
			for z in range(-6, 7):
				var d := Vector2(x, z).length()
				if d > r: continue
				if d > r - 1.2 or y == 0: v.append({"x": x, "y": y, "z": z, "k": Palet.BLAUW[1] if y in [4, 7] else Palet.BLAUW[2]})
				elif y == 6 and vol: v.append({"x": x, "y": y, "z": z, "k": Color.WHITE if x - z in [1, 2] else Palet.WATER[1]})
				elif y == 1 and not vol: v.append({"x": x, "y": y, "z": z, "k": Palet.BLAUW[4]})
	hengsel(v, 7, 5, 6, Palet.STEEN[3])
	Vorm.bx(v, 0, 13, -1, 1, 1, 3, Palet.HOUT[2])
	return v

static func schep(_p := {}) -> Array:
	var v: Array = []
	plaat(v, ["..HHHHH..", "....h....", "....h....", "....h....", "....h....", "....h....", "....h....", "....h....", "....h....", ".wwwwwww.", ".ssssssS.", ".ssssssS.", ".ssssssS.", "..ssssS..", "...ssS..."], 0, 0, 0, "x", 2, {"H": Palet.HOUT[4], "h": Palet.HOUT[2]})
	for q in [[-2, -2], [2, 2], [-2, 1], [1, -3], [-3, 3], [2, 0], [2, -3], [1, 4]]: Vorm.bx(v, q[0], 0, q[1], 2, 1, 2, Palet.AARDE[2 if q[0] > 0 else 3])
	return v

static func tandwiel(_p := {}) -> Array:
	var v: Array = []
	for x in range(-8, 9):
		for z in range(-8, 9):
			var q := Vector2(x, z)
			var d := q.length()
			var tand := cos(q.angle() * 8.0) > 0.1
			if d < 2.3 or d > (8.0 if tand else 5.8): continue
			Vorm.bx(v, x, 0, z, 1, 2 + int(d < 4.0), 1, Palet.GEEL[3] if d > 5.8 or d < 4.0 else Palet.GEEL[2])
	return v

static func hamer(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 0, -1, 12, 2, 2, Palet.HOUT[2])
	Vorm.verf(v, -8, -4, 0, 2, -1, 1, Palet.ROOD[2])
	Vorm.bx(v, 4, 0, -4, 3, 3, 6, Palet.STEEN[2])
	Vorm.bx(v, 3, 0, 2, 5, 4, 3, Palet.STEEN[3])
	Vorm.bx(v, 4, 0, -7, 2, 2, 3, Palet.STEEN[2])
	return v

static func verfpot(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.6, 8, Palet.STEEN[1])
	Vorm.verf(v, -9, 9, 2, 5, -9, 9, PAPIER[0])
	Vorm.verf(v, 3, 9, 3, 4, -1, 1, Palet.ROOD[2])
	for q in v:
		if q["y"] == 7 and Vector2(q["x"], q["z"]).length() < 3.9: q["k"] = Palet.ROOD[2]
	for q in [[3, 4, 7], [2, 5, 7], [1, 5, 7]]: Vorm.bx(v, q[0], [3, 5, 4][q[1] - 3 if q[1] < 5 else q[0] % 2 + 1] , q[1], 1, q[2] - [3, 5, 4][q[1] - 3 if q[1] < 5 else q[0] % 2 + 1] + 1, 1, Palet.ROOD[1])
	hengsel(v, 7, 5, 5, Palet.STEEN[3])
	return v

static func kwast(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -9, 0, -1, 9, 2, 2, Palet.HOUT[2])
	Vorm.verf(v, -9, -8, 0, 1, -1, 0, Palet.HOUT[1])
	Vorm.bx(v, 0, 0, -3, 2, 3, 6, Palet.STEEN[2])
	Vorm.bx(v, 2, 0, -3, 2, 2, 6, Palet.ZAND[2])
	Vorm.bx(v, 4, 0, -3, 3, 2, 6, Palet.ROOD[2])
	Vorm.bx(v, 7, 0, -2, 1, 1, 4, Palet.ROOD[2])
	for z in [-2, 1]: Vorm.verf(v, 2, 8, 0, 2, z, z, Palet.ROOD[1])
	return v

static func laddertje(_p := {}) -> Array:
	var v: Array = []
	for y in 18:
		var x := 2 - y / 4
		for z in [-4, 3]: Vorm.bx(v, x, y, z, 2, 1, 2, Palet.HOUT[3])
		if y % 4 == 3: Vorm.bx(v, x, y, -2, 2, 1, 5, Palet.HOUT[1])
	for y in 14:
		for z in [-4, 3]: Vorm.bx(v, -7 + y / 3, y, z, 1, 1, 1, Palet.HOUT[4])
	return v

static func visnet(_p := {}) -> Array:
	var v: Array = []
	for x in range(-13, 1):
		for z in range(-5, 6):
			var lap := Vector2((x + 6) / 7.4, z / 4.8).length() < 1.0
			if not lap: continue
			Vorm.bx(v, x, 0, z, 1, 1 + (1 if x < -8 and absi(z) < 3 else 0), 1, PAPIER[0] if posmod(x, 3) == 0 or posmod(z, 3) == 0 else PAPIER[3])
	_ring(v, -4, 2, 0, 5.8, 1.3, 1, Palet.BLAUW[3])
	Vorm.bx(v, 1, 1, 0, 14, 2, 1, Palet.HOUT[3])
	Vorm.verf(v, 11, 15, 0, 2, 0, 0, Palet.HOUT[4])
	return v

static func hengel(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 0, 5, 2, 6, 2, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 6, 5), Vector3(0, 18, 0), 0.0, Palet.HOUT[2])
	Vorm.tak(v, Vector3(0, 18, 0), Vector3(0, 23, -7), 0.0, Palet.HOUT[2])
	Vorm.bx(v, 1, 4, 4, 1, 3, 3, Palet.STEEN[3])
	Vorm.bx(v, 0, 8, -8, 1, 15, 1, Palet.STEEN[1])
	Vorm.bx(v, -1, 6, -9, 3, 2, 3, Palet.ROOD[2])
	Vorm.bx(v, -1, 4, -9, 3, 2, 3, PAPIER[0])
	return v

static func zaadjes(_p := {}) -> Array:
	var v: Array = []
	plaat(v, ["hhhhhhhh", "gggggggg", "wwwwwwww", "wwpppwww", "wwpypwww", "wwpppwww", "wwwGwwww", "wGwGwGww", "wwGGGwww", "wwwGwwww", "wwwwwwww"], 0, 0, 0, "x", 2)
	for q in [[4, -2], [5, 1], [3, 4], [6, 4], [4, 2]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, CHOCO[0])
	return v

# ------------------------------------------------------------------ uit de natuur

static func veer(_p := {}) -> Array:
	var v: Array = []
	plaat(v, [".........bb.", ".......bbbwb", "......bbbwBB", ".....bbbwBBB", "....bbbwBBBB", "...bbbwBBBB.", "...bbwBBBB..", "...bwBBBB...", "...wBBBB....", "..wBB.......", ".w..........", "w..........."], 0, 0, 0, "x", 1, {"b": Palet.BLAUW[1], "B": Palet.BLAUW[2], "w": Color.WHITE})
	for q in v:
		if q["z"] < -2: q["x"] += 1
	return v

static func schelp(_p := {}) -> Array:
	var v: Array = []
	# een waaier die schuin achterover ligt, met de punt naar ons toe
	for x in range(-9, 10):
		for z in range(-9, 10):
			var naar := (-x - z) * 0.7071 + 5.6
			var opzij := (x - z) * 0.7071
			var d := Vector2(naar, opzij).length()
			var h := Vector2(naar, opzij).angle()
			if naar < 0.6 or absf(h) > 1.12 or d > 10.8 - absf(h) * 2.4 + 0.5 * cos(h * 11.0): continue
			var y := int(naar * 0.42 + 1.4 * sin(PI * clampf(d / 11.0, 0.0, 1.0)))
			Vorm.bx(v, x, 0 if d > 9.0 else maxi(0, y - 1), z, 1, y + 1 if d > 9.0 else mini(2, y + 1), 1, Palet.ROZE[3] if cos(h * 11.0) < -0.45 else (Palet.ROZE[0] if d > 9.4 else Palet.ROZE[1]))
	for q in [[3, 5], [4, 4], [5, 3]]: Vorm.bx(v, q[0], 0, q[1], 2, 2, 2, Palet.ROZE[3])
	return v

static func parel(_p := {}) -> Array:
	var v: Array = []
	var s: Array = Palet.LILA
	Vorm.ell(v, 0, 2.6, 0, 6.6, 3.0, 6.6, s[3], {"ymin": 0})
	v = v.filter(func(q): return q["y"] <= 2)
	for q in v:
		if q["y"] == 2: q["k"] = s[1] if Vector2(q["x"], q["z"]).length() > 5.4 else Palet.ROZE[1]
	# het deksel staat open naar achteren
	for y in 9:
		for a in range(-6, 7):
			if Vector2(a, y - 2).length() > 6.6: continue
			var bol := int((1.0 - Vector2(a, y - 2).length() / 6.6) * 2.4)
			Vorm.bx(v, -4 - bol - y / 3, 2 + y, a, 2, 1, 1, s[2] if a % 2 else s[1])
	Vorm.ell(v, 1, 4.4, 1, 2.7, 2.7, 2.7, Color("#FFFDFB"))
	Vorm.verf(v, -1, 1, 2, 3, 0, 4, Color("#E9DDEC"))
	return v

static func glinster_blauw(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.BLAUW
	for y in 13:
		var s: int = [0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 4, 3][y]
		for x in range(-s, s + 1):
			for z in range(-s, s + 1):
				var k: Color = r[0] if y == 12 else r[1]
				if y < 10:                                  # de facetten onder: links donker, rechts licht
					if z == s: k = r[4] if x < 0 else r[3]
					else: k = r[2] if z > 0 else r[1]
				v.append({"x": x, "y": y, "z": z, "k": k})
	Vorm.verf(v, 0, 1, 12, 12, -2, 0, Color.WHITE)
	return v

static func glinster_roze(_p := {}) -> Array:
	var v: Array = []
	plaat(v, [".pp...pp.", "pwpp.pppp", "wwppppppP", "pwppppppP", "ppppppppP", ".pppppPP.", "..pppPP..", "...pPP...", "....P...."], 1, 0, 0, "x", 4, {"p": Palet.ROZE[2], "P": Palet.ROZE[3]})
	return v

static func glinster_groen(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.MINT
	for q in [[0, 0, 13, 2.6], [4, 2, 8, 1.8], [-3, 4, 7, 1.7], [1, -4, 6, 1.6]]:
		var h: int = q[2]
		for y in h:
			var s: float = q[3] * (1.0 if y < h - 4 else (h - y) / 4.6)
			for x in range(-3, 4):
				for z in range(-3, 4):
					if absf(x) > s or absf(z) > s: continue
					v.append({"x": q[0] + x, "y": y, "z": q[1] + z, "k": r[1] if y >= h - 4 else (r[2] if x + z + y / 2 != 1 else r[1])})
	Vorm.cil(v, 0, 0, 1, 5.6, 1, Palet.STEEN[3])
	return v

static func bloem(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 9, 1, Palet.LOOF[4])
	for q in [[1, 3, 0], [2, 4, 0], [3, 4, 0], [0, 2, 1], [0, 3, 2], [0, 3, 3]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.LOOF[2])
	plaat(v, [".pp.pp.", "ppp.ppp", "pppypPP", "..yyy..", "ppPyPPP", "ppp.PPP", ".pp.PP."], 1, 8, 0, "x", 1, {"p": Palet.ROZE[2], "P": Palet.ROZE[2], "y": Palet.GEEL[2]})
	Vorm.bx(v, 2, 10, -1, 1, 3, 3, Palet.GEEL[2])
	return v

# ------------------------------------------------------------------ van iemand

static func paraplu(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 18, 1, Palet.HOUT[4])
	Vorm.bx(v, 0, 0, 1, 1, 1, 2, Palet.HOUT[4])
	Vorm.bx(v, 0, 0, 3, 1, 3, 1, Palet.HOUT[4])
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := Vector2(x, z).length()
			if d > 8.8: continue
			var part := posmod(int(floor((Vector2(x, z).angle() + 0.39) / (TAU / 8.0))), 2)
			Vorm.bx(v, x, 16 - int(d * d / 13.0), z, 1, 1 if d < 5 else 2, 1, Palet.ROOD[2] if part else PAPIER[0])
	return v

## beeld 0..2: het touwtje wiegt.
static func ballon(p := {}) -> Array:
	var v: Array = []
	var b: int = [0, 1, -1][int(p.get("beeld", 0)) % 3]
	for y in 12: Vorm.bx(v, roundi(sin(y * 0.9) * 0.8), y, roundi(b * (1.0 - y / 11.0) * 2.0), 1, 1, 1, Palet.STEEN[3])
	Vorm.bx(v, -1, 12, -1, 2, 1, 2, Palet.ROZE[4])
	Vorm.ell(v, 0, 18.4, 0, 5.2, 6.0, 5.2, Palet.ROZE[2])
	Vorm.verf(v, 3, 9, 19, 21, -3, -1, Color.WHITE)
	return v

static func fluit(_p := {}) -> Array:
	var v: Array = []
	rol(v, -9, 1.4, 0, [1.4, 1.8, 1.8, 1.4, 1.4, 1.4, 1.4, 1.4, 1.4, 1.4, 1.4, 1.8, 1.4, 1.4, 1.4, 1.1, 1.0, 0.8],
		[Palet.ROOD[2], Palet.ROOD[2], Palet.ROOD[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.ROOD[2], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[1], Palet.HOUT[3], Palet.HOUT[3], Palet.HOUT[4]])
	for x in [-5, -3, -1, 1, 4]: Vorm.bx(v, x, 2, 0, 1, 1, 1, Palet.HOUT[6])
	return v

static func belletje(_p := {}) -> Array:
	var v: Array = []
	var g: Array = Palet.GEEL
	Vorm.cil(v, 0, 0, 0, 1.4, 2, g[4])
	var r := [5.6, 5.4, 4.4, 4.0, 4.0, 4.0, 3.8, 3.4, 2.4]
	for y in 9: Vorm.cil(v, 0, y + 1, 0, r[y], 1, g[3] if y in [0, 1] else g[2])
	Vorm.verf(v, 3, 5, 4, 7, -2, -1, g[0])
	Vorm.bx(v, -1, 10, -1, 2, 6, 2, Palet.HOUT[4])
	Vorm.bx(v, -1, 15, -1, 2, 1, 2, Palet.HOUT[2])
	return v

static func muziekblad(_p := {}) -> Array:
	var v: Array = []
	plaat(v, ["wwwwwwwwwwww", "wwwwwkkkkkww", "wwwwwkwwwkww", "wWWWWkWWWkWw", "wwwwwkwwwkww", "wWWWkkWWkkWw", "wwwwkkwwkkww", "wwwwwwwwwwww", "wWWWWWWWWWWw", "wwwwwwwwwwww"], 0, 0, 0, "x", 1)
	for q in v:
		if q["y"] < 3: q["x"] = 1
		if q["y"] == 9: q["x"] = -1
	return v

static func hoed(_p := {}) -> Array:
	var v: Array = []
	var l: Array = Palet.LILA
	Vorm.cil(v, 0, 0, 0, 7.4, 1, l[3])
	Vorm.cil(v, 0, 1, 0, 4.6, 2, Palet.GEEL[2])
	Vorm.cil(v, 0, 3, 0, 4.4, 5, l[2])
	v = v.filter(func(q): return not (q["y"] == 7 and absi(q["z"]) < 2 and Vector2(q["x"], q["z"]).length() < 3.4))
	Vorm.tak(v, Vector3(4, 2, -3), Vector3(3, 11, -6), 0.6, Palet.MINT[2])
	return v

static func sjaal(_p := {}) -> Array:
	var v: Array = []
	for x in 20:
		var z := roundi(sin(x * 0.42) * 3.4)
		var y := 1 if x > 5 and x < 12 else 0
		Vorm.bx(v, x - 10, 0, z - 2, 1, 2 + y, 5, PAPIER[0] if x % 5 in [3, 4] else Palet.ROOD[2])
	for q in [[-11, 0], [10, 19]]:
		var z := roundi(sin(q[1] * 0.42) * 3.4)
		for k in 3: Vorm.bx(v, q[0], 0, z - 2 + k * 2, 1, 1, 1, PAPIER[0])
	return v

static func bril(_p := {}) -> Array:
	var v: Array = []
	plaat(v, [".rrrr...rrrr.", "rcccwr.rcccwr", "rccwcrrrccwcr", "rcwccr.rcwccr", "rwcccr.rwcccr", ".rrrr...rrrr."], 3, 0, 0, "x", 1, {"r": Palet.ROOD[2], "c": GLAS, "w": Color.WHITE})
	for z in [6, -6]:
		Vorm.bx(v, -5, 4, z, 8, 1, 1, Palet.ROOD[2])
		Vorm.bx(v, -6, 2, z, 1, 3, 1, Palet.ROOD[3])
	return v

static func vlieger(_p := {}) -> Array:
	var v: Array = []
	for y in range(0, 17):
		var half := (y * 6) / 11 if y <= 11 else 6 - (y - 11) * 6 / 5
		for z in range(-half, half + 1):
			var k: Color = Palet.HOUT[4] if z == 0 or y == 11 else ([Palet.BLAUW[2], Palet.ROZE[2]][int(z < 0)] if y < 11 else [Palet.GEEL[2], Palet.BLAUW[1]][int(z < 0)])
			Vorm.bx(v, 2 - y / 3, y, z, 1, 1, 1, k)
	for i in 4:
		var x := 3 + i * 2
		var z := [1, 2, 0, 2][i] as int
		Vorm.bx(v, x, 0, z, 2, 1, 1, Palet.STEEN[3])
		Vorm.bx(v, x + 1, 0, z - 1, 1, 2, 3, [Palet.ROZE[2], Palet.GEEL[2]][i % 2])
	return v

static func medaille(_p := {}) -> Array:
	var v: Array = []
	for i in 8:
		Vorm.bx(v, -10 + i, 0, -6 + i / 2, 1, 1, 4, Palet.BLAUW[2])
		Vorm.bx(v, -10 + i, 0, 3 - i / 2, 1, 1, 4, Palet.ROZE[2])
	Vorm.cil(v, 2, 0, 0, 5.6, 2, Palet.GEEL[3])
	for q in v:
		var d := Vector2(q["x"] - 2, q["z"])
		if q["y"] == 1 and d.length() < 4.6: q["k"] = Color.WHITE if d.length() < 1.5 or (d.length() < 3.6 and (d.x == 0 or d.y == 0)) else Palet.GEEL[2]
	return v

static func knoop(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.4, 1, Palet.ROOD[2])
	_ring(v, 0, 1, 0, 5.4, 1.6, 1, Palet.ROOD[1])
	for q in [[-2, -2], [1, -2], [-2, 1], [1, 1]]: Vorm.verf(v, q[0], q[0] + 1, 0, 0, q[1], q[1] + 1, Palet.ROOD[4])
	return v

static func bolwol(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4.8, 0, 5.2, 5.2, 5.2, Palet.LILA[2], {"ymin": 0})
	for q in v:
		var s := posmod(int(q["x"]) * 2 + int(q["y"]) - int(q["z"]), 5) if q["y"] > 5 or q["x"] > 2 else posmod(int(q["y"]) * 2 + int(q["x"]), 5)
		if s == 0: q["k"] = Palet.LILA[3]
		elif s == 2: q["k"] = Palet.LILA[1]
	Vorm.tak(v, Vector3(3, 0, 4), Vector3(9, 0, 6), 0.4, Palet.LILA[2])
	Vorm.tak(v, Vector3(9, 0, 6), Vector3(10, 0, 1), 0.4, Palet.LILA[2])
	return v

static func kussen(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 2.5, 0, 6.6, 3.0, 6.6, Palet.ROZE[1], {"e": 3.2, "ymin": 0})
	Vorm.verf(v, -9, 9, 2, 2, -9, 9, Palet.ROZE[3])
	for q in [[-7, -7], [6, -7], [-7, 6], [6, 6]]: Vorm.bx(v, q[0], 1, q[1], 2, 3, 2, Palet.GEEL[2])
	Vorm.verf(v, -1, 1, 5, 5, -1, 1, Palet.ROZE[2])
	return v

static func kroon(_p := {}) -> Array:
	var v: Array = []
	var g: Array = Palet.GEEL
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length()
			if d > 5.8 or d < 4.6: continue
			var h := fposmod(Vector2(x, z).angle() / TAU * 6.0 + 0.5, 1.0)
			Vorm.bx(v, x, 0, z, 1, 4 + int(5.0 * (1.0 - absf(h - 0.5) * 2.0)), 1, g[2])
	Vorm.verf(v, -9, 9, 0, 1, -9, 9, g[3])
	for i in 6:
		var h := TAU * i / 6.0
		Vorm.bx(v, roundi(cos(h) * 5.2), 8, roundi(sin(h) * 5.2), 1, 2, 1, Palet.ROOD[2])
	for q in [[5, 1], [1, 5], [4, 4]]: Vorm.verf(v, q[0], 9, 3, 4, q[1] - 1, q[1], [Palet.BLAUW[3], Palet.BLAUW[3], Palet.ROZE[3]][[5, 1, 4].find(q[0])])
	return v

static func strandbal(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 5, 0, 5.6, 5.4, 5.6, Color.WHITE, {"ymin": 0})
	for q in v:
		var part := posmod(int(floor((Vector2(q["x"], q["z"]).angle() + 0.2) / (TAU / 6.0))), 6)
		q["k"] = Color.WHITE if Vector2(q["x"], q["z"]).length() < 1.6 and q["y"] > 8 else [Palet.ROZE[2], PAPIER[0], Palet.BLAUW[2], PAPIER[0], Palet.GEEL[2], PAPIER[0]][part]
	return v

static func tuingieter(_p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.MINT
	Vorm.cil(v, -2, 0, 0, 4.2, 8, m[2], 3.6)
	Vorm.verf(v, -9, 4, 3, 3, -9, 9, m[1])
	Vorm.verf(v, -4, 0, 7, 7, -2, 2, m[4])
	for i in 5: Vorm.bx(v, 2 + i, 2 + i * 2, 0, 1, 3, 1, m[3])
	Vorm.bx(v, 7, 10, -1, 1, 3, 3, m[2])
	Vorm.bx(v, 8, 10, -1, 1, 3, 3, m[1])
	for i in 9:
		var h := PI * i / 8.0
		Vorm.bx(v, -3 + roundi(cos(h) * 4.0), 7 + roundi(sin(h) * 5.0), 0, 2, 1, 1, m[4])
	return v

# ------------------------------------------------------------------ voor het verhaal

static func zwengel(_p := {}) -> Array:
	var v: Array = []
	var ij: Array = Palet.STEEN
	# de bus ligt voor, de arm loopt langs x, het handvat staat rechtop
	Vorm.cil(v, -7, 0, 0, 3.4, 3, ij[2])
	Vorm.verf(v, -8, -6, 2, 2, -1, 1, ij[5])
	Vorm.bx(v, -4, 1, -1, 11, 2, 3, ij[3])
	Vorm.verf(v, -4, 7, 2, 2, 0, 0, ij[1])
	Vorm.cil(v, 7, 0, 0, 2.2, 4, ij[3])
	Vorm.cil(v, 7, 4, 0, 2.2, 7, Palet.ROOD[2])
	Vorm.cil(v, 7, 5, 0, 2.2, 1, Palet.ROOD[3])
	Vorm.cil(v, 7, 9, 0, 2.2, 1, Palet.ROOD[3])
	Vorm.cil(v, 7, 11, 0, 1.6, 1, Palet.ROOD[1])
	return v

static func meel(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.ZAND
	Vorm.ell(v, 0, 4.4, 0, 5.4, 6.4, 5.0, r[1], {"e": 2.7, "ymin": 0})
	Vorm.spikkel(v, 0, [r[0], r[2]], 0.12, 2)
	Vorm.cil(v, 0, 10, 0, 2.0, 2, Palet.ROOD[2])
	Vorm.cil(v, 0, 12, 0, 2.6, 1, r[1])
	Vorm.cil(v, 0, 13, 0, 3.2, 1, r[2])
	for q in [[3, 0], [0, 3], [-3, 0], [0, -3], [2, 2], [-2, -2], [2, -2], [-2, 2]]: Vorm.bx(v, q[0], 13, q[1], 1, 2 if (q[0] + q[1]) % 2 else 1, 1, r[0])
	for q in [[2, 0], [3, 0], [4, 0], [5, 0], [6, 0], [4, 1], [4, -1], [6, 1], [6, -1], [7, 0]]: Vorm.oog(v, q[0], q[1], 1, Palet.GEEL[4])
	return v

# ------------------------------------------------------------------ aflevering 2

## Het kaartje van Dons: wit met een gouden rand, een veertje eraan.
static func kaartje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -6, 0, -4, 13, 1, 9, Palet.GEEL[3])
	Vorm.verf(v, -5, 5, 0, 0, -3, 3, PAPIER[0])
	for q in [[-2, 3], [0, 2], [2, 0]]: Vorm.verf(v, -4, q[1], 0, 0, q[0], q[0], Palet.LILA[3])
	for i in 7: Vorm.bx(v, 3 + i / 2, 1, 5 - i, 2 if i in [0, 6] else 3, 1, 1, Palet.WITHOUT[1 if i % 2 else 0])
	for i in 7: Vorm.verf(v, 4 + i / 2, 4 + i / 2, 1, 1, 5 - i, 5 - i, Palet.WITHOUT[3])
	Vorm.bx(v, 3, 1, 3, 1, 1, 1, Palet.GEEL[2])
	return v

## Het ronde bord van Tinus op zijn korte steel.
static func stopbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 8, 2, Palet.HOUT[3])
	for y in range(-7, 8):
		for z in range(-7, 8):
			var d := Vector2(y, z).length()
			if d > 7.4: continue
			var k: Color = Palet.WITHOUT[0] if d > 6.1 else Palet.ROOD[2]
			if d < 5.2 and ((y == 2 and absi(z) < 4) or (y == 0 and absi(z) < 3) or (y == -2 and z > -2 and z < 4)): k = Palet.WITHOUT[0]
			v.append({"x": 2, "y": 13 + y, "z": z + 1, "k": k})
			if d > 5.0: v.append({"x": 1, "y": 13 + y, "z": z + 1, "k": Palet.WITHOUT[2]})
	return v

## Een platte steen met krassen; `letters` = [[van, tot], ...] langs x.
static func woordsteen(letters: Array) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 0.6, 0, 7.4, 2.0, 5.6, Palet.STEEN[3], {"e": 2.6, "ymin": 0})
	for q in v: if q["y"] == 2: q["k"] = Palet.STEEN[1]
	var top := 0
	for q in v: top = maxi(top, q["y"])
	for l in letters:
		Vorm.verf(v, l[0], l[1], top, top, 1, 1, Palet.STEEN[5])
		Vorm.verf(v, l[0], l[0], top, top, -1, 1, Palet.STEEN[5])
		Vorm.verf(v, l[1], l[1], top, top, 0, 1, Palet.STEEN[5])
	return v

## Een blikje op zijn kant, met een eind draad.
static func blikje(_p := {}) -> Array:
	var v: Array = []
	for x in range(-5, 5):
		for y in range(-4, 5):
			for z in range(-4, 5):
				var d := Vector2(y, z).length()
				if d > 4.2 or (x == 4 and d < 3.0) or (x < 4 and x > -5 and d < 3.0): continue
				var k: Color = Palet.STEEN[1] if x in [-5, 4] or d < 3.0 else (Palet.WITHOUT[0] if x in [-1, 0] else Palet.ROZE[2])
				v.append({"x": x, "y": y + 4, "z": z, "k": k})
	for y in range(-2, 3): for z in range(-2, 3): v.append({"x": 2, "y": y + 4, "z": z, "k": Palet.GROT[4]})
	for q in [[-6, 4, 0], [-7, 2, 0], [-7, 1, 1], [-7, 0, 2], [-6, 0, 3], [-5, 0, 4], [-4, 0, 5], [-3, 0, 6], [-2, 0, 6], [-1, 0, 7], [0, 0, 7], [1, 0, 7], [2, 0, 6], [3, 0, 6], [4, 0, 7]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.HOUT[2])
	return v
