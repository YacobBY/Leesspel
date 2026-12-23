# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het oude kasteel in aflevering 3: een berg vuile borden voor de weg naar boven, honderd schone op de troon (Krul noemt het zijn rek), drie bevroren doeken
## aan een lijn, en het bord van Dot waar "muts" stond en nu "mus" staat (het stond eerst bij de molen: ./_mutsbord.gd tekent het), met de mussen die komen
## zodra je het leest. De naam van de draak hangt boven in zijn toren (plekken/drakentoren).
const N := preload("res://erbij3/_modellen.gd")
const Bord := preload("res://erbij3/_mutsbord.gd")
const Ruine := preload("res://plekken/ruine/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT
const WEG := ["vast_6", "bij_het_bord"]
const LEVEND := ["sop", "mussen", "draad"]
const REGELS := {"winter": {"dun": {"mutsbord": 0.8}}}

static func tabel() -> Dictionary:
	return {"stapel": stapel, "sop": sop, "rek": rek, "doeklijn": doeklijn, "mutsbord": Bord.mutsbord, "bordvorm": Bord.bordvorm, "mussen": Bord.mussen, "draad": draad, "niets": N.M.niets}

static func bouw(e) -> void:
	e.ding("stapel", [["stapel", "stapel", {}], ["stapel_kiept", "stapel", {"scheef": true}], ["stapel_sop#0", "sop", {"beeld": 0}], ["stapel_sop#1", "sop", {"beeld": 1}], ["stapel_sop#2", "sop", {"beeld": 2}],
		["stapel_sop#3", "sop", {"beeld": 3}]], 65, 111, {"wanneer": ["niet", "weg_vrij"]})
	e.ding("rek", [["leeg", "niets", {}], ["rek_vol", "rek", {}], ["rek_vol#1", "rek", {"beeld": 1}]], 38, 48, {"y": 6, "d": 6.5, "schaduw": false})
	e.ding("doeklijn", [["doeklijn", "doeklijn", {}], ["doeklijn#1", "doeklijn", {"beeld": 1}]], 91, 40, {"schaduw": false})
	Bord.zet_bord(e, 75, 115)
	for q: Array in [["mussen_bord", "mussen_bord", 75, 115, 1.0, 0.0], ["mussen_rek", "mussen_wiek", 22, 70, 40.0, 14.0], ["mussen_harnas", "mussen_steen", 139.5, 89, 8.0, 3.0]]:
		var l := [["leeg", "niets", {}]]
		for i in 3: l.append(["%s#%d" % [q[1], i], "mussen", {"waar": q[1], "beeld": i}])
		e.ding(q[0], l, q[2], q[3], {"d": q[4], "y": q[5], "schaduw": false})
	e.ding("rode_draad_grond", [["draad_grond", "draad", {"grond": true}]], 40, 40, {"ver": true, "schaduw": false})
	e.ding("rode_draad", [["draad", "draad", {}], ["draad#1", "draad", {"beeld": 1}], ["draad#2", "draad", {"beeld": 2}]], 40, 40, {"d": 40, "schaduw": false})
	e.leeg()

static func gegevens() -> Dictionary:
	return {"staan_blijft": {"speler": [84, 99.5, 0]}, "blok_ook": ["mutsbord"], "niet_samen": ["mussen_bord", "mussen_rek", "mussen_harnas"], "grapjes": [
		{"id": "rode_draad", "ding": "rode_draad", "vlak": [120, 92, 42, 36], "geluid": "touw", "zin": "Kriebel! Er trekt iemand aan mij.",
			"doet": [{"beeld": "draad#1", "ms": 160}, {"beeld": "draad#2", "ms": 160}, {"beeld": "draad#1", "ms": 160}, {"beeld": "draad", "ms": 300}],
			"derde_zin": "Mee! Mee!", "derde": [{"beeld": "draad#1", "ms": 200}, {"beeld": "draad#2", "ms": 200}, {"beeld": "draad#1", "ms": 200}, {"beeld": "draad#2", "ms": 200}, {"beeld": "draad", "ms": 500}]},
		{"id": "stapel", "ding": "stapel", "geluid": "rinkel", "zin": "Niet ademen, graag. Wij staan net.",
			"doet": [{"schud": 1}, {"beeld": "stapel_kiept", "ms": 700}, {"geluid": "rinkel"}, {"beeld": "stapel", "ms": 260}, {"beeld": "stapel_kiept", "ms": 200}, {"beeld": "stapel", "ms": 100}]},
		{"id": "doeklijn", "ding": "doeklijn", "geluid": "klop", "zin": "Klop maar. Ik ben nu een deur.",
			"doet": [{"schud": 1}, {"geluid": "klop"}, {"beeld": "doeklijn#1", "ms": 900}, {"deeltjes": "sneeuw"}, {"beeld": "doeklijn", "ms": 100}]}]}

const STANDEN := [
	{"naam": "de weg staat vol", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "Krul wast", "kleur": "rood", "beeld": {"stapel": "stapel_sop#1"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "honderd borden schoon, zes mussen", "kleur": "roze", "weg": ["stapel"], "beeld": {"rek": "rek_vol", "mussen_bord": "mussen_bord#2", "mussen_rek": "mussen_wiek#2", "mussen_harnas": "mussen_steen#2"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "winterochtend", "jaar": "winter", "weg": ["stapel"], "beeld": {"rek": "rek_vol", "mutsbord": "mutsbord"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "winteravond", "jaar": "winter", "avond": true, "weg": ["stapel"], "beeld": {"rek": "rek_vol"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]}]

## De rode draad, in pixels van het beeld. `grond`: van de markt over de vloer onder de blauwe deur door (de trap op, zie plekken/drakentoren). Anders: hij komt
## boven uit de toren, hangt van de kantelen naar de kroon van de troon en over de trap naar links, naar de berg. 0 stil, 1 en 2 er trekt iemand aan.
static func draad(p := {}) -> Art.Plaat:
	var w: float = [0.0, 3.0, -3.0][p.get("beeld", 0)]
	var l: Array = [[170, 101], [150, 117 + w], [131, 112 - w], [118, 99], [105, 111 + w], [86, 107], [75, 121 - w], [62, 127], [45, 131], [24, 139 + w], [0, 129]]
	if p.get("grond", false): l = [[136, 359], [127, 344], [139, 322], [157, 301], [159, 274], [170, 250], [186, 226]]
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var baan := PackedVector2Array()
	for i in l.size() - 1:
		var a := Vector2(l[i][0], l[i][1])
		var b := Vector2(l[i + 1][0], l[i + 1][1])
		var v0 := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var v1 := Vector2(l[mini(l.size() - 1, i + 2)][0], l[mini(l.size() - 1, i + 2)][1])
		for t in int(a.distance_to(b) * 2.0): baan.append(a.cubic_interpolate(b, v0, v1, t / (a.distance_to(b) * 2.0)))
	for q in baan: N.stip(img, roundi(q.x), roundi(q.y) + 1, Palet.ROOD[4])
	for i in baan.size(): N.stip(img, roundi(baan[i].x), roundi(baan[i].y), Palet.ROOD[2] if i % 9 else Palet.ROOD[0])
	return N.snij(Art.Plaat.new(img, -135, -190))

const RAND := [Palet.BLAUW, Palet.ROZE, Palet.MINT, Palet.GEEL]

## Een plat bord met een gekleurde rand; vies = een veeg en een kruimel.
static func _bord(v: Array, x: float, y: int, z: float, r: float, rij: Array, nr := 0, vies := false) -> void:
	Vorm.cil(v, x, y, z, r - 1.2, 1, WIT[1])
	var n := v.size()
	Vorm.cil(v, x, y + 1, z, r, 1, WIT[0])
	for i in range(n, v.size()):
		var d := Vector2(v[i]["x"] - x, v[i]["z"] - z)
		if d.length() > r - 1.0: v[i]["k"] = rij[2]
		elif vies and Ruis.vlek(v[i]["x"], v[i]["z"], 3.0, nr) > 0.62: v[i]["k"] = [Palet.HERFST[2], Palet.AARDE[1], Palet.GRAS[3]][nr % 3]

static func _kom(v: Array, x: float, y: int, z: float, r: float, rij: Array) -> void:
	Vorm.cil(v, x, y, z, r * 0.5, 1, rij[3])
	Vorm.cil(v, x, y + 1, z, r * 0.7, 3, rij[2], r)
	Vorm.cil(v, x, y + 4, z, r, 1, rij[1])
	Vorm.cil(v, x, y + 4, z, r - 1.4, 1, Palet.HERFST[3])

## De berg vuile borden: drie torens borden en kommen tegen elkaar, een pan bovenop, bekers en lepels ervoor. deel = hoeveel er nog staat (1,0 = alles).
static func stapel(p := {}) -> Array:
	var v: Array = []
	var deel: float = p.get("deel", 1.0)
	var kiep := 1.7 if p.get("scheef", false) else 1.0
	for t: Array in [[-4, -4, 7.0, 26, 1], [6, -6, 5.8, 17, 2], [-4, 7, 5.6, 14, 3], [6, 5, 5.0, 8, 4]]:
		var y := 0
		var n := int(t[3] * deel)
		for i in n:
			var s: float = float(i) / t[3]
			var dx: float = t[0] + sin(i * 0.55 + t[4]) * 1.1 * kiep + s * s * 3.4 * kiep
			var dz: float = t[1] + cos(i * 0.43 + t[4] * 2.0) * 1.0 * kiep + (s * s * 2.2 * kiep if t[4] == 1 else 0.0)
			if i % 6 == 5:
				_kom(v, dx, y, dz, t[2] - 1.8, RAND[(i + t[4]) % 4])
				y += 3
			else:
				_bord(v, dx, y, dz, t[2] - 0.8 * Ruis.punt(i, t[4], 6), RAND[(i * 3 + t[4]) % 4], i + t[4], i % 3 == 1 or i == n - 1)
				y += 2
		if t[4] == 1 and deel >= 1.0:                                   # de pan, met een lepel erin
			var px: float = t[0] + 3.2 * kiep
			var pz: float = t[1] + 2.0 * kiep
			Vorm.cil(v, px, y, pz, 5.4, 6, Palet.ROOD[3])
			Vorm.cil(v, px, y + 5, pz, 5.8, 1, Palet.ROOD[1])
			Vorm.cil(v, px, y + 5, pz, 4.4, 1, Palet.HERFST[2])
			for z in [-8, 6]: Vorm.bx(v, px - 1, y + 3, pz + z, 3, 2, 2, Palet.ROOD[4])
			Vorm.tak(v, Vector3(px, y + 4, pz), Vector3(px + 6, y + 13, pz - 4), 0.0, Palet.HOUT[2])
	if deel >= 1.0:
		for q in [[14, -3, Palet.LILA], [3, 13, Palet.GEEL]]:        # bekers
			Vorm.cil(v, q[0], 0, q[1], 2.4, 5, q[2][2])
			Vorm.cil(v, q[0], 5, q[1], 2.4, 1, q[2][1])
			Vorm.bx(v, q[0] + 3, 1, q[1], 1, 3, 1, q[2][3])
		for q in [[5, 16, 1, 0]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(q[0] + 4, 0, q[1] - q[3] * 0.4), 0.3, Palet.STEEN[3])
	return v

## Krul wast: 0 schuim onderaan, 1 borden vliegen, 2 bijna klaar, 3 alleen nog bellen.
static func sop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = []
	if k < 3: lijst.append([Art.bak(stapel({"deel": [0.99, 0.62, 0.25][k], "scheef": k == 1})), 0, 0])
	var img := N.leeg_beeld(150, 150)
	var m := Vector2(68, 118)
	for i in [26, 40, 34, 14][k]:                                       # het schuim
		var h := Ruis.punt(i, 1, 3) * TAU
		var r := sqrt(Ruis.punt(i, 2, 3))
		var hoog: float = [16.0, 34.0, 26.0, 10.0][k] * Ruis.punt(i, 3, 3 + k)
		var g := 3.0 + Ruis.punt(i, 4, 3) * 4.6
		N.bol(img, m.x + cos(h) * r * 40.0, m.y + sin(h) * r * 17.0 - hoog, g, g * 0.86, [Color("#FFFFFF"), Color("#EDF5FB"), Color("#CBDDEF")])
	img = N.omlijn(img, Color("#9FB4D6"))
	lijst.append([Art.Plaat.new(img, -68, -112), 0, 0])
	for i in [7, 12, 14, 9][k]:                                          # losse bellen met een glimmertje
		var x := roundi((Ruis.punt(i, 5, 4 + k) - 0.5) * 104.0)
		var y := roundi(-14.0 - Ruis.punt(i, 6, 4 + k) * [44.0, 82.0, 88.0, 70.0][k])
		lijst.append([Teken.vel([[".bb.", "bw.b", "b..b", ".bb."], [".bbb.", "bw..b", "b...b", "b..lb", ".bbb."], ["bb", "bb"]][i % 3], {"b": Palet.BLAUW[2], "w": WIT[0], "l": Palet.ROZE[1]}, 0, 0), x, y])
	for i in [0, 5, 4, 0][k]:                                            # borden in de lucht
		var q: Array = [[-44, -52], [-20, -84], [16, -92], [44, -62], [56, -30]][i]
		if k == 2: q = [[30, -70], [52, -50], [-40, -40], [8, -84]][i]
		lijst.append([_vliegbord(i, RAND[i % 4]), q[0], q[1]])
	return N.M.samen(lijst)

static func _vliegbord(i: int, rij: Array) -> Art.Plaat:
	var v: Array = []
	if i % 3 == 0: _bord(v, 0, 0, 0, 5.0, rij)
	else:
		for a in range(-5, 6):
			for b in range(-5, 6):
				var d := Vector2(a, b).length()
				if d > 5.2: continue
				var q := {"x": a, "y": b, "z": roundi(b * 0.5) if i % 3 == 1 else 0, "k": rij[2] if d > 4.2 else WIT[0]}
				if i % 3 == 2: q = {"x": 0, "y": b, "z": a, "k": q.k}
				v.append(q)
	return Art.bak(v)

## Honderd schone borden: rechtop naast elkaar op de zitting, op beide leuningen en op de treden. Alleen de borden, dus het gezicht van de troon blijft vrij.
static func rek(p := {}) -> Array:
	var v: Array = []
	var glim: int = p.get("beeld", 0)
	var staand := func(x: float, y: float, z: float, r: float, nr: int) -> void:
		for a in range(-ceili(r), ceili(r) + 1):
			for b in range(-ceili(r), ceili(r) + 1):
				var d := Vector2(a, b).length()
				if d > r + 0.3: continue
				var k: Color = RAND[nr % 4][2] if d > r - 0.8 else (Color.WHITE if (nr + a + b + glim * 3) % 7 == 0 else WIT[0])
				v.append({"x": roundi(x + a), "y": roundi(y + r + b), "z": roundi(z), "k": k})
	for i in 4: staand.call(0.5, 10, -3.6 + i * 2.4, 4.0, i)
	for i in 5:
		staand.call(-3.0 + i * 2.2, 13, -7, 2.4, i + 1)
		staand.call(-3.0 + i * 2.2, 13, 7, 2.4, i + 2)
	# de treden: het voetstuk van de troon is 9 hoog; de bovenste trede steekt 2 uit, de onderste 6
	for i in 6: _bord(v, 6.6, -1 + i * 2, -11.6, 3.4, RAND[i % 4], i)
	for i in 4: _bord(v, 6.6, -1 + i * 2, 11.0, 3.4, RAND[(i + 2) % 4], i)
	for i in 5: staand.call(10.4, -3, 5.6 + i * 1.6 - (0 if i < 3 else 14), 2.6, i)
	# een torentje met een kopje erop, naast de kroon
	for i in 5: _bord(v, -6.6, 26 + i * 2, -11.4, 0.1, RAND[i % 4], i)
	return v.filter(func(q): return q["y"] >= -3)

## Een lijn van de lantaarn aan de toren naar het pijlbord, met drie theedoeken die stijf bevroren zijn. Een vierde staat rechtop op de grond, los.
## beeld 1: een deurtje in de staande doek gaat op een kier; er kijkt niemand uit.
static func doeklijn(p := {}) -> Art.Plaat:
	var lijst: Array = [[N.M.draad(-22, -57, 22, -43, 3.0, Palet.HOUT[5]), 0, 0]]
	var rijen := [Palet.BLAUW, Palet.GEEL, Palet.MINT]
	for i in 3:
		var img := N.leeg_beeld(12, 26)
		for x in 9:
			for y in 17:
				var py := y + 2 + x / 3 + (1 if y > 11 and i == 1 else 0)
				var k: Color = [WIT[0], rijen[i][1]][int((x % 4 == 1) or (y % 5 == 2))]
				if x % 4 == 1 and y % 5 == 2: k = rijen[i][3]
				if x == 0: k = rijen[i][2]
				if y > 14: k = Palet.SNEEUW[[1, 3][x % 2]]
				N.stip(img, x + 1, py, k)
			if x % 3 == 1: for y in 1 + Ruis.heel(x, i, 4) % 3: N.stip(img, x + 1, 19 + x / 3 + y, Palet.WATER[0])
		img = N.omlijn(img, Palet.LILA[5])
		for q in [[2, 1], [2, 2], [8, 3], [8, 4]]: N.stip(img, q[0], q[1], Palet.HOUT[3])
		lijst.append([Art.Plaat.new(img, -6, 0), -13 + i * 13, -55 + i * 4])
	var v: Array = []                                                    # de staande doek
	for y in 11:
		for z in range(-4, 5):
			var ruit := (z + 8) % 4 == 1 or y % 5 == 2
			v.append({"x": roundi(sin(z * 0.9) * 0.6), "y": y, "z": z, "k": Palet.LILA[2] if ruit else WIT[0]})
	for z in range(-4, 5): Vorm.bx(v, 0, 11, z, 1, 1, 1, Palet.SNEEUW[0])
	Vorm.bx(v, -1, 0, -4, 3, 1, 9, Palet.SNEEUW[1])
	if p.get("beeld", 0) == 1:
		Vorm.verf(v, -2, 2, 1, 7, -2, 1, Palet.GROT[4])
		Vorm.bx(v, 1, 1, 2, 3, 7, 1, Palet.LILA[1])
		Vorm.bx(v, 3, 4, 3, 1, 1, 1, Palet.GEEL[2])
	lijst.append([Art.bak(v), -22, 8])
	return N.M.samen(lijst)

## Het kaartje onder de tekening van de draak, met een punaise; de streepjes glinsteren.
static func naambriefje(p := {}) -> Art.Plaat:
	return N.M.samen([[N.kaartje({"kant": "z", "b": 15, "h": 9}), 0, 0], [N.woorden("z", 0, -7, [[-5, 0, 10]], Palet.LILA[4], 2, p.get("beeld", 0)), 0, 0]])

## De draak lacht in zijn slaap: 0 een lach, 1 er komt een bloem uit zijn neus.
static func draak_lacht(p := {}) -> Array:
	var v: Array = Ruine.draak({"beeld": 1})
	for q in [[-3, 1], [-2, 0], [-1, 0], [0, 0], [1, 0], [2, 0], [3, 1]]:
		var m := -99
		for w in v: if w["y"] == 3 + q[1] and w["z"] == q[0]: m = maxi(m, w["x"])
		Vorm.bx(v, m + 1, 3 + q[1], q[0], 1, 1, 1, Palet.ROOD[4])
	for z in [-5, 4]: Vorm.bx(v, 11, 5, z, 1, 2, 2, Palet.ROZE[1])
	if p.get("beeld", 0) == 1:
		Vorm.tak(v, Vector3(13, 6, 1), Vector3(17, 10, 2), 0.0, Palet.GRAS[4])
		Vorm.bx(v, 15, 8, 3, 1, 1, 2, Palet.GRAS[3])
		for q in [[0, 3], [3, 0], [-3, 0], [0, -3]]: Vorm.bx(v, 18, 10 + q[0], 1 + q[1], 1, 3, 3, Palet.ROZE[1])
		Vorm.bx(v, 19, 10, 1, 1, 3, 3, Palet.GEEL[1])
	return v
