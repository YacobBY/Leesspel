# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er na aflevering 2 op de markt blijft: de tafel om de put, het stoeltje zonder letter, het bord over de bril en een paal van de praatlijn. In aflevering 2 zelf is de
## markt een eigen plek (plekken/markt_tafel); de hoed (`hoedrand`) hangt daar en in de heg.
const M := preload("res://erbij/_modellen.gd")
const Markt := preload("res://plekken/markt/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const LEVEND := ["dekglans"]
const REGELS := {"alle": {"bomen": M.BOMEN}, "winter": {"dun": {"tafel": 0.35, "brilbord": 0.5}}}

static func tabel() -> Dictionary:
	return M.tabel().merged({"stoeltje": stoeltje, "brilbord": brilbord, "hoedrand": hoedrand, "tafel": tafel})

static func bouw(e) -> void:
	e.ding("tafel", [["tafel_dag", "tafel", {}], ["tafel_avond", "tafel", {"avond": true}]], 54, 60, {"atlas": "dal", "d": 2, "gloed": true})
	e.ding("stoeltje", [["stoeltje", "stoeltje", {}], ["stoeltje_hoed", "stoeltje", {"hoed": true}]], 77, 62, {"atlas": "dal"})
	e.ding("brilbord", [["brilbord", "brilbord", {}], ["brilbord_r", "brilbord", {"r": true}], ["brilbord_oren", "brilbord", {"oren": true}], ["brilbord#1", "brilbord", {"glans": 1}], ["brilbord#2", "brilbord", {"glans": 2}]], 88, 140, {"atlas": "dal", "gloed": true, "blok": [86, 130, 93, 151]})
	M.zet_paal(e, "paal_markt", {"links": [-60, -30], "rechts": [24, -14]}, 23, 7, false)

static func gegevens() -> Dictionary: return {"blok_ook": ["stoeltje", "brilbord"]}

const STANDEN := [
	{"naam": "wat er blijft", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]},
	{"naam": "winter", "jaar": "winter", "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]}]

# ------------------------------------------------------------------ modellen

## Klein houten stoeltje (rug naar -x, dus zitten met je gezicht naar +x). Op de rug een lichte, kale plek in de vorm van een S. letter: de S zit er nog op (strand, aflevering 1). hoed: er ligt een blauwe punthoed met sterren op.
static func stoeltje(p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for q in [[-4, -4], [3, -4], [-4, 3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 5, 1, h[4])
	Vorm.bx(v, -4, 5, -4, 8, 1, 8, h[2])
	Vorm.bx(v, -4, 4, 3, 8, 1, 1, h[3])
	Vorm.bx(v, 3, 4, -4, 1, 1, 8, h[3])
	Vorm.bx(v, -4, 6, -4, 1, 13, 8, h[3])
	Vorm.bx(v, -4, 19, -3, 1, 1, 6, h[2])
	Vorm.verf(v, -4, -4, 6, 18, -4, -4, h[2])
	Vorm.verf(v, -4, -4, 6, 18, 3, 3, h[4])
	# de plek waar jaren een letter zat: licht hout, met twee spijkergaatjes. Rechts in beeld is -z.
	var s := ["###", "#..", "###", "..#", "###"]
	for r in 5:
		for a in 3: if s[r][a] == "#": Vorm.verf(v, -4, -4, 16 - r, 17 - r, 1 - a, 1 - a, h[0] if not p.get("letter", false) else Palet.BLAUW[3])
	if not p.get("letter", false): for q in [[8, 1], [8, -2]]: Vorm.verf(v, -4, -4, q[0], q[0], q[1], q[1], h[5])
	if p.get("hoed", false):
		Vorm.cil(v, 0, 6, 0, 4.6, 1, Palet.BLAUW[4])
		for j in 12:
			var n := v.size()
			Vorm.cil(v, 0.0 - j * 0.12, 7 + j, 0, 3.3 - j * 0.27, 1, Palet.BLAUW[3])
			for i in range(n, v.size()): if (int(v[i]["x"]) - int(v[i]["z"]) + j / 2 * 3 + 60) % 7 == 0 and j % 4 != 3: v[i]["k"] = Palet.GEEL[1]
	return v

## Het bord van Dons: op twee poten, met glinsterende streepjes (het rijm), eronder een rond hoopje. oren: er liggen twee nepoortjes aan een band op het hoopje;
## r: een piepkleine letter van potlood voor het tweede streepje; glans 1, 2: een glinster loopt over het bord. In de linker poot een krasje: een poot en een hart.
static func brilbord(p := {}) -> Art.Plaat:
	var v: Array = []
	for z in [-9, 8]:
		Vorm.bx(v, 0, 0, z, 2, 27, 2, Palet.HOUT[4])
		Vorm.bx(v, 0, 27, z, 2, 1, 2, Palet.HOUT[2])
		Vorm.bx(v, -1, 0, z - 1, 4, 1, 4, Palet.AARDE[2])
	Vorm.bx(v, 0, 11, -7, 2, 15, 15, Palet.HOUT[3])
	Vorm.bx(v, 2, 11, -8, 1, 15, 17, Palet.HOUT[1])
	Vorm.verf(v, 2, 2, 11, 11, -8, 8, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 25, 25, -8, 8, Palet.HOUT[0])
	for y in [15, 20]: Vorm.verf(v, 2, 2, y, y, -8, 8, Palet.HOUT[2])
	for q in [[24, -7], [24, 7], [12, -7], [12, 7]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], Palet.HOUT[5])
	var bord := Art.bak(v)
	# de streepjes: op de pixel, langs het bord (rechts in beeld loopt het omhoog); donker, met een glinster erin
	var img := Image.create_empty(64, 90, false, Image.FORMAT_RGBA8)
	var glans: int = p.get("glans", 0)
	var zet := func(r: float, z: float, dy: int, c: Color) -> void: img.set_pixel(roundi((3.0 - z) * 2.0) + 32, roundi(3.0 + z - r * 2.0) + dy + 80, c)
	for r: Array in [[24, [[6.5, 3.5], [1.0, 3.0], [-4.0, 2.5]]], [19, [[6.5, 2.0], [2.0, 4.5]]], [14, [[6.5, 5.5], [-1.0, 4.0]]]]:
		for w: Array in r[1]:
			for i in int(w[1] * 2.0):
				var z: float = w[0] - i / 2.0
				var licht := posmod(i * 5 + int(r[0]) * 3 + glans * 4, 13)
				for dy in 3: zet.call(r[0], z, dy, Palet.GEEL[0] if licht == 0 and dy < 2 else (Palet.GEEL[3] if licht in [1, 12] else Palet.HOUT[5]))
	for i in 5: for dy in 4: zet.call(19, 4.0 - i / 2.0, dy, Palet.HOUT[0])               # de kale plek: hier hoort nog een letter
	if p.get("r", false): for q in [[1, 0], [1, 1], [1, 2], [1, 3], [2, 1], [3, 0]]: zet.call(19, 4.0 - q[0] / 2.0, q[1], Palet.GROT[4])     # een r van potlood
	# het krasje op de linker poot: een hart, met drie teentjes erboven
	for q in [[0, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2], [0, -3], [1, -4], [2, -3]]: img.set_pixel(32 - 15 + q[0], 80 + 1 + q[1], Palet.HOUT[1])
	var hoop: Array = []
	for x in range(-4, 5):
		for z in range(-5, 6):
			var d := Vector2(x / 4.2, z / 5.0).length()
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * 4.4 + Ruis.punt(x, z, 3) - 0.4))
			for y in range(maxi(0, h - 2), h): hoop.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) + y * 3, 5) % 3]})
	var lijst: Array = [[bord, 0, 0], [Art.Plaat.new(img, -32, -80), 0, 0], [Art.bak(hoop), 12, 6]]
	if p.get("oren", false):
		var w := {"w": Palet.ROTS[0], "W": Palet.ROTS[2], "p": Palet.ROZE[2], "d": Palet.ROTS[5], "b": Palet.ROOD[3], "B": Palet.ROOD[4]}
		lijst.append([Teken.vel(["..dd........dd..", ".dwwd......dwwd.", ".dwpwd....dwpwd.", ".dwppd....dppwd.", "..dwpwd..dwpwd..", "..dwppd..dppwd..", "...dwpwddwpwd...", "...dWppddppWd...", "....bbbbbbbb....", "...bB......Bb...", "...bB......Bb..."], w, -8, -11), 13, 2])
	return M.samen(lijst)

## De grootste hoed van de kraam, op zijn kop: een roze bol met een rand als een schaal. kant 0 = de achterste helft en de binnenkant, 1 = de voorste rand; ertussen ligt Soes.
static func hoedrand(p := {}) -> Array:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	const R := 9.6
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if (x + z > 1) != voor: 
				if voor or d > 7.4: continue
			if d <= 7.4 and not voor: Vorm.bx(v, x, 1, z, 1, 2, 1, Palet.ROZE[3] if d < 6.5 else Palet.ROZE[2])        # de binnenkant: zacht en in de schaduw
			if d > 7.4 and d <= 8.6: for y in range(0, 5): Vorm.bx(v, x, y, z, 1, 1, 1, WIT[0] if y in [1, 2] else Palet.ROZE[2])
			elif d > 8.6 and d <= R + 1.0:
				var op := 5 if d < R else 6
				Vorm.bx(v, x, op - 1, z, 1, 1, 1, Palet.ROZE[1] if d < R else Palet.ROZE[2])
	if voor:                                                # het lint heeft een strik, en er zit een bloem op
		for q in [[8, 1, 2], [9, 1, 1], [9, 2, 3], [8, 3, 4]]: pass
		Vorm.ell(v, 6, 2, 8, 1.6, 1.8, 1.6, Palet.GEEL[2])
		for q in [[4, 2, 9], [8, 2, 7], [6, 0, 9], [6, 4, 8]]: Vorm.ell(v, q[0], q[1], q[2], 1.2, 1.2, 1.0, WIT[0])
	return v

## De tafel: een halve ring planken op de rand van de put, aan onze kant, met een geruit kleed en borden. avond: ook kaarsjes, een taart en een schaal.
static func tafel(p := {}) -> Array:
	var v: Array = []
	var av: bool = p.get("avond", false)
	const Y := 14
	for x in range(-17, 18):
		for z in range(-17, 18):
			var d := Vector2(x, z).length()
			if d > 16.4 or d < 8.6 or x + z < -3: continue
			Vorm.bx(v, x, Y, z, 1, 1, 1, _ruit(x, z))
			if d > 15.4:                                        # het kleed hangt over de rand, met een schulprand
				var a := rad_to_deg(Vector2(x, z).angle()) + 180.0
				var lang := 4 + roundi(absf(sin(deg_to_rad(a * 5.0))) * 2.0)
				for y in range(Y - lang, Y): Vorm.bx(v, x, y, z, 1, 1, 1, WIT[0] if y == Y - lang else _ruit(x + y, z + y))
	for q in [[13, -2], [-2, 13], [10, 10]]: Vorm.bx(v, q[0], 0, q[1], 2, Y, 2, Palet.HOUT[4])
	for q in [[13.0, 1.0], [9.6, 9.6], [1.0, 13.0]]:           # borden met een rand
		Vorm.cil(v, q[0], Y + 1, q[1], 2.6, 1, WIT[0])
		Vorm.cil(v, q[0], Y + 2, q[1], 1.2, 1, Palet.BLAUW[1])
	Vorm.cil(v, 12.4, Y + 1, 6.0, 1.0, 3, Palet.MINT[2])         # bekers
	Vorm.cil(v, 5.6, Y + 1, 12.6, 1.0, 3, Palet.ROZE[2])
	if av:
		for q in [[13.4, 4.0], [4.0, 13.6], [11.8, 8.0]]:
			Vorm.bx(v, roundi(q[0]), Y + 1, roundi(q[1]) - 1, 1, 3, 1, WIT[0])
			Vorm.bx(v, roundi(q[0]), Y + 4, roundi(q[1]) - 1, 1, 2, 1, Palet.VUUR)
		Vorm.cil(v, 7.4, Y + 1, 11.4, 2.0, 2, Palet.HERFST[1])
		Vorm.cil(v, 7.4, Y + 3, 11.4, 1.8, 1, Palet.ROZE[1])
	return v

static func _ruit(x: int, z: int) -> Color:
	var a := posmod(x, 4) < 2
	var b := posmod(z, 4) < 2
	return Palet.ROOD[2] if a and b else (Palet.ROZE[1] if a or b else WIT[0])

