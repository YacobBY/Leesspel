# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt in aflevering 6. Overdag: slingers in jouw kleur, de kale mat van Dons, vijf woordstenen om de put, kiezels naar de weg die je op moet. Om vier uur (S1): de zak,
## Stoer, iedereen kijkt, de stoet van Tinus. Daarna: de mat is heel, de S staat weer op het stoeltje, en Stoer zit erop.
const M := preload("res://erbij6/_modellen.gd")
const Markt := preload("res://plekken/markt/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const WEG := ["feestbord", "ballonnen"]
const LEVEND := ["stoet", "mussennest"]
const REGELS := {"alle": {"kaal": ["mat6", "slinger6", "stenen", "kiezels"]}}
const PUT := [54, 60]

static func tabel() -> Dictionary:
	return M.tabel().merged({"mat6": mat, "stoet": stoet, "put_ballon": put_ballon, "zonnebloem6": zonnebloem, "belboom": belboom, "mussennest": mussennest})

static func bouw(e) -> void:
	M.krasje(e, "kraam")
	M.vreemd_bord(e, "brilbord", "dal", "brilbord")
	var q: Vector2 = e.p.voxel(84, 283)
	e.ding("mat", [["mat_leeg", "mat6", {"stand": "leeg"}], ["mat_soep", "mat6", {"stand": "soep"}], ["mat_heel", "mat6", {}], ["mat_heel#1", "mat6", {"glans": 1}], ["mat_heel#2", "mat6", {"glans": 2}]], q.x, q.y, {"atlas": "dal6", "d": -12, "schaduw": false})
	q = e.p.voxel(132, 272)
	e.ding("putstenen", [["putstenen", "stenen", {"lijst": [[-6, 0, "hoekig"], [-3, -8, "rond"], [3, 2, "hoekig"], [1, 11, "rond"], [5, -9, "hoekig"]]}]], q.x, q.y, {"d": -10, "schaduw": false, "wanneer": ["niet", "lade_er"]})
	for r: Array in [["kermis", 38, 262, true], ["bakkerij", 98, 184, ["lot", "spoor", ["bakkerij", "haven"]]], ["molen", 158, 172, ["lot", "spoor", ["bakkerij", "moestuin"]]], ["vijver", 232, 276, ["lot", "spoor", ["kermis", "vijver", "haven"]]]]:
		q = e.p.voxel(r[1], r[2])
		e.ding("kiezels" if r[0] == "kermis" else "kiezels_" + r[0], [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["niet", "woorden_thuis"] if r[3] is bool else ["en", ["niet", "woorden_thuis"], r[3]]})
	# --- slingers: van het dak van de put naar beide kramen
	q = e.p.voxel(138, 150)
	e.ding("slingers", [["slingers_goud", "slinger6", _slinger("goud")], ["slingers_rood", "slinger6", _slinger("rood")], ["slingers_roze", "slinger6", _slinger("roze")]], q.x, q.y, {"d": 220, "schaduw": false, "vlak": [40, 132, 190, 40]})
	# --- wat er uit je sneeuwdier kwam, een zomer groter
	e.ding("uit_buik", [["buik_zaadje", "zonnebloem6", {}], ["buik_zaadje#1", "zonnebloem6", {"beeld": 1}], ["buik_zaadje#2", "zonnebloem6", {"beeld": 2}], ["buik_bel", "belboom", {}], ["buik_bel#1", "belboom", {"beeld": 1}], ["buik_bel#2", "belboom", {"beeld": 2}],
		["buik_koek", "mussennest", {}], ["buik_koek#1", "mussennest", {"beeld": 1}], ["buik_koek#2", "mussennest", {"beeld": 2}], ["buik_koek#3", "mussennest", {"beeld": 3}]], 104, 62, {"atlas": "dal6", "schaduw": ["zuil", {"r": 1.4, "h": 26, "bol": 6.0}], "blok": [101, 59, 108, 66]})
	# --- om vier uur
	q = e.p.voxel(24, 262)
	e.ding("zak", [["zak_dicht", "zak", {}], ["zak_regel", "zak", {"regel": true}], ["zak_leeg", "zak", {"leeg": true}]], q.x, q.y, {"als": "boven"})
	e.ding("stoeltje", [["stoeltje_kaal", "stoeltje", {}], ["stoeltje_s", "stoeltje_s", {}]], 77, 62, {"atlas": "dal6", "d": -12})
	q = e.p.voxel(-150, 196)
	e.ding("stoet", [["stoet#0", "stoet", {"beeld": 0}], ["stoet#1", "stoet", {"beeld": 1}]], q.x, q.y, {"lus": 2, "ms": 220, "schaduw": false, "als": "slot_bezig"})
	e.bij("put", [["put_ballon#0", "put_ballon", {"beeld": 0}], ["put_ballon#1", "put_ballon", {"beeld": 1}]])
	e.staat_in_de_weg("zak", [50, 96, 66, 112])
	e.her("put", {"d": -24})
	e.her("kar", {"d": -32})
	e.dingen.append({"id": "tafel", "atlas": "dal", "plaat": "tafel_dag", "x": 54, "z": 60, "y": 0, "d": -22, "ver": false, "beeld": ["tafel_dag"], "ms": 200, "lus": false, "avond": "tafel_dag@avond"})

static func _slinger(k: String) -> Dictionary: return {"kleur": k, "zak": 9.0, "punten": [[-92, -12], [-36, 4], [0, -8], [36, 4], [88, 8]]}

static func gegevens() -> Dictionary:
	return {
		"staan": {"gast2": [90, 60, 3], "stoeltje": [72.5, 56.5, 0], "mol": [49, 105, 0], "steen": [123, 118, 0], "vier_1": [47.5, 54.5, 0], "vier_2": [41, 74, 0], "vier_3": [119, 81, 3], "vier_4": [53, 36, 3], "vier_5": [133.5, 106.5, 2]},
		"wissel": ["gast2"], "eigen_zit": ["stoeltje", "mol", "steen", "vier_1", "vier_2", "vier_3", "vier_4", "vier_5"],
		"niet_samen": ["zak", "stoet"], "blok_ook": ["uit_buik", "stoeltje"],
		"toestanden": M.krasstand(["kraam", "brilbord"]).merged({
			"mat": [{"als": "woorden_thuis", "beeld": "mat_heel"}, {"als": "gegroet", "beeld": "mat_soep"}, {"beeld": "mat_leeg"}],
			"slingers": [{"als": ["dal", "kleur", "rood"], "beeld": "slingers_rood"}, {"als": ["dal", "kleur", "roze"], "beeld": "slingers_roze"}, {"beeld": "slingers_goud"}],
			"uit_buik": [{"als": ["dal", "buik", "bel"], "beeld": "buik_bel"}, {"als": ["dal", "buik", "koek"], "beeld": "buik_koek"}, {"beeld": "buik_zaadje"}],
			"zak": [{"als": "woorden_thuis", "beeld": "zak_leeg"}, {"als": "slot_bezig", "beeld": "zak_dicht"}],
			"stoeltje": [{"als": "woorden_thuis", "beeld": "stoeltje_s"}, {"beeld": "stoeltje_kaal"}]}),
		"grapjes": [
			{"id": "vlinder", "ding": "vlinder", "vlak": [217, 193, 34, 34], "geluid": "vleugels", "zin": "Ik ben een puntje. Waar is mijn i?", "doet": [{"hop": 6}, {"schuif": [-14, -10], "ms": 300}, {"schuif": [18, 4], "ms": 300}, {"schuif": [-4, 6], "ms": 260}],
				"derde_zin": "Is dit een i? Nee. Het kietelt wel.", "derde": [{"schuif": [-50, 24], "ms": 420}, {"schuif": [-56, 66], "ms": 520}, {"wacht": 1500}, {"schuif": [60, -70], "ms": 480}, {"schuif": [46, -20], "ms": 420}]},
			{"id": "stoet", "ding": "stoet", "als": "slot_bezig", "geluid": "hee", "doet": [{"hop": 4}, {"hop": 3}]},
			{"id": "put", "ding": "put", "geluid": "kraak", "doet": [{"beeld": "put#1", "ms": 260}, {"beeld": "put#2", "ms": 260}, {"geluid": "plonsje"}, {"beeld": "put#3", "ms": 500}, {"beeld": "put_ballon#0", "ms": 900}, {"beeld": "put_ballon#1", "ms": 500}, {"beeld": "put_ballon#0", "ms": 900}, {"beeld": "put#3", "ms": 260}, {"beeld": "put#1", "ms": 260}, {"beeld": "put#0", "ms": 100}],
				"derde_zin": "O! Praten is geen schrijven. Hallo!", "derde": [{"beeld": "put#3", "ms": 400}, {"beeld": "put_ballon#0", "ms": 700}, {"beeld": "put_ballon#1", "ms": 260}, {"geluid": "hee"}, {"beeld": "put#4", "ms": 300}, {"beeld": "put#5", "ms": 300}, {"beeld": "put#4", "ms": 300}, {"beeld": "put#5", "ms": 700}, {"beeld": "put#3", "ms": 260}, {"beeld": "put#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "dag: de groet", "beeld": {"kraam": "kraam_kras", "brilbord": "brilbord_kras", "slingers": "slingers_goud", "uit_buik": "buik_zaadje"}, "met": [], "weg": ["kopje"],
		"dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["schildpad", "gast2"]]},
	{"naam": "vier uur", "beeld": {"mat": "mat_soep", "slingers": "slingers_rood", "uit_buik": "buik_bel", "brilbord": "brilbord_kras", "kraam": "kraam_kras"}, "met": ["zak"], "weg": ["putstenen", "kopje"],
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["mol", "mol", "sip"], ["vogel", "vier_1"], ["leeuw", "vier_2"], ["poes@dommel", "vier_3", "lig"], ["olifant", "vier_4"], ["konijn@knol", "vier_5"]]},
	{"naam": "de stoet", "beeld": {"mat": "mat_heel", "stoeltje": "stoeltje_s", "zak": "zak_leeg", "slingers": "slingers_roze", "uit_buik": "buik_koek"}, "met": ["zak"], "weg": ["putstenen", "kiezels", "kiezels_bakkerij", "kiezels_molen", "kiezels_vijver", "kopje"], "los": [["afl6", "stoet#0", 128, 196, 86]],
		"dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["mol", "mol", "blijA"], ["vogel", "vier_1", "juichA"], ["leeuw", "vier_2", "blijA"], ["poes@dommel", "vier_3", "lig"], ["olifant", "vier_4", "blijA"], ["kangoeroe@bakker", "vier_5"]]},
	{"naam": "na het slot", "beeld": {"mat": "mat_heel", "stoeltje": "stoeltje_s", "slingers": "slingers_goud", "uit_buik": "buik_zaadje"}, "weg": ["putstenen", "kiezels", "kiezels_bakkerij", "kiezels_molen", "kiezels_vijver", "kopje"],
		"dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["mol", "stoeltje", "zit"]]},
	{"naam": "avond", "licht": "avond", "beeld": {"mat": "mat_heel", "stoeltje": "stoeltje_s", "slingers": "slingers_roze", "uit_buik": "buik_bel"}, "weg": ["putstenen", "kiezels", "kiezels_bakkerij", "kiezels_molen", "kiezels_vijver", "kopje"],
		"dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["mol", "stoeltje", "zit"]]}]

# ------------------------------------------------------------------ modellen

## De mat van Dons: gevlochten, met franje. leeg: kaal met een krasje in de rand; soep: drie woordstenen erop; anders glinsterende streepjes (glans 0 tot 2).
static func mat(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v: Array = []
	for x in range(-6, 7):
		for z in range(-11, 12):
			var c: Color = Palet.ZAND[3 if (x + (z / 2)) % 2 else 2]
			if absi(x) == 6 or absi(z) >= 10: c = Palet.MINT[3]
			elif absi(x) == 5 or absi(z) == 9: c = Palet.ZAND[1]
			if absi(z) == 11: c = Palet.ZAND[1] if x % 2 else Palet.ZAND[4]
			v.append({"x": x, "y": 0, "z": z, "k": c})
	if stand == "":
		var g: int = p.get("glans", 0)
		for r: Array in [[-2, [[-7, -4], [-2, 3], [5, 7]]], [2, [[-6, -1], [1, 6]]]]:
			for w: Array in r[1]:
				for z in range(w[0], w[1] + 1):
					for dx in 2: Vorm.verf(v, r[0] + dx, r[0] + dx, 0, 0, z, z, Palet.GEEL[0] if posmod(z * 2 + g * 3 + r[0], 9) == 0 else Palet.HOUT[5])
	if stand == "leeg":
		for q in [[3, -8], [3, -6], [4, -7], [5, -7], [3, -3], [3, -1], [4, -3], [4, -2], [4, -1], [5, -2]]: Vorm.verf(v, q[0], q[0], 0, 0, q[1], q[1], Palet.HOUT[4])
	if stand == "soep":
		M.steen(v, 0, 7, "rond", 0, 1)
		M.steen(v, 0, -1, "zacht", 0, 1)
		M.steen(v, 0, -8, "hoekig", 1, 1)
	return M.op_schaduw(Art.bak(v), [Vector2(-10, 5), Vector2(8, -3)], Vector2(16, 9))

## De inktvis hangt over de rand van de put en houdt een lege tekstballon omhoog: er staat niets in.
static func put_ballon(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(50, 38)
	t.bk(3, 2, 47, 26, WIT, {"rond": 7, "toon": 0})
	t.vh([[28, 24], [38, 24], [34, 35]], WIT, {"toon": 0, "lijn": false})
	t.stip([[17, 14], [18, 14], [25, 14], [26, 14], [33, 14], [34, 14]] if k == 1 else [], WIT[3])
	return M.samen([[Art.bak(Markt.marktput({"beeld": 4 + k})), 0, 0], [Art.Plaat.new(t.klaar(), -34, -36), -38 if k == 0 else 38, -42]])

## De zonnebloem die uit het zaadje kwam: zo hoog als de put. 1 en 2: hij buigt.
static func zonnebloem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(70, 118)
	var top := Vector2([38, 27, 17][k], [24, 27, 36][k])
	t.slinger([[36, 114], [37, 84], [36 - k * 1.5, 56], [top.x + 1, top.y + 6]], 4.4, Palet.LOOF, {"toon": 4})
	for q in [[37, 96, 14, -1], [36, 82, 15, 1], [36 - k, 66, 12, -1], [36 - k * 2, 54, 10, 1]]:
		var s: float = q[3]
		t.vh([[q[0], q[1]], [q[0] + s * q[2] * 0.5, q[1] - 7], [q[0] + s * q[2], q[1] - 2], [q[0] + s * q[2] * 0.7, q[1] + 4]], Palet.LOOF, {"toon": 2 if s > 0 else 3})
		t.st([[q[0] + s * 2, q[1] - 1], [q[0] + s * q[2] * 0.75, q[1] - 2]], 1, [Palet.LOOF[4]], {"lijn": false, "glad": true})
	for i in 14:
		var h := TAU * i / 14.0
		t.ov(top.x + cos(h) * 13.0, top.y + sin(h) * 13.0, 6.4, 3.6, Palet.GEEL, {"toon": 2 + i % 2, "hoek": rad_to_deg(h)})
	for i in 14:
		var h := TAU * (i + 0.5) / 14.0
		t.ov(top.x + cos(h) * 10.5, top.y + sin(h) * 10.5, 5.4, 3.0, Palet.GEEL, {"toon": 1, "hoek": rad_to_deg(h)})
	t.ov(top.x, top.y, 9.5, 9.5, Palet.AARDE, {"toon": 4, "bol": true})
	t.verf(Rect2i(int(top.x) - 9, int(top.y) - 9, 19, 19), func(x: int, y: int, c: Color): return Palet.AARDE[2] if (x + y) % 3 == 0 and (x - y) % 3 == 0 and Vector2(x - top.x, y - top.y).length() < 7.5 else c)
	t.ov(37, 114, 9, 2.8, Palet.AARDE, {"toon": 3})
	t.zet(26, 109, ["g..g", "gGgG", ".GG."])
	t.zet(43, 110, ["g..g", "gGgG", ".GG."])
	return Art.Plaat.new(t.klaar(), -37, -114)

## Het belletje: de tak werd een boompje, en het belletje hangt er nog. 1 en 2: het luidt.
static func belboom(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.tak(v, Vector3(0, 0, 0), Vector3(1, 13, 0), 1.0, Palet.HOUT[4])
	Vorm.tak(v, Vector3(1, 10, 0), Vector3(8, 16, -6), 0.4, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 12, 0), Vector3(-4, 17, 4), 0.4, Palet.HOUT[4])
	Vorm.loof(v, 0, 21, 1, 6.6, 5.6, 6.6, Palet.LOOF, {"zaad": 4, "licht": 0.05})
	Vorm.loof(v, 6, 19.5, -6, 4.2, 3.6, 4.2, Palet.LOOF, {"zaad": 7, "licht": 0.1})
	for q in [[-3, 0, 2], [3, 0, 3], [2, 0, -3]]: Vorm.ell(v, q[0], 0.6, q[2], 2.0, 1.4, 2.0, Palet.GRAS[3])
	var t := Penseel.new(28, 30)
	var dx: float = [0, -4, 4][k]
	t.st([[14, 0], [14 + dx * 0.5, 10]], 1.2, [Palet.ROOD[2]], {"lijn": false, "glad": true})
	t.vh([[14 + dx * 0.5 - 2, 9], [14 + dx * 0.5 + 2, 9], [14 + dx + 6.5, 21], [14 + dx - 6.5, 21]], Palet.GEEL, {"toon": 2})
	t.ov(14 + dx, 21, 7.4, 2.0, Palet.GEEL, {"toon": 3})
	t.ov(14 + dx * 1.7, 23.6, 2.0, 2.0, Palet.GEEL, {"toon": 4})
	return M.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -14, 0), 25, -25]])

## Het nest in het gras: drie dikke mussen op de rand. 1 een zingt, 2 en 3 ze vliegen op.
static func mussennest(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d > 10.4: continue
			var h: int = 5 if d > 6.4 else 2
			if d > 9.2: h = 3
			for y in h: v.append({"x": x, "y": y, "z": z, "k": [Palet.HOUT[4], Palet.HOUT[3], Palet.ZAND[4], Palet.HOUT[5]][Ruis.heel((x + z) >> 1, y + (x - z), 5) % 4] if d > 6.4 else Palet.ZAND[3]})
	for i in 14:
		var h := TAU * i / 14.0
		Vorm.bx(v, cos(h) * 11.0, 0, sin(h) * 11.0, 1, 2 + i % 3, 1, Palet.GRAS[3 + i % 3])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var mus := func(vlucht: bool, zingt: bool, links: bool) -> Art.Plaat:
		var t := Penseel.new(26, 24)
		var b := [Color("#D9A877"), Color("#C08D62"), Color("#A27150"), Color("#835A45")]
		if vlucht: t.ov(9, 6, 4.0, 7, b, {"toon": 2, "hoek": -30.0})
		t.vh([[1, 12], [7, 13], [7, 17], [2, 15]], b, {"toon": 3})
		t.ov(13, 14, 8.0, 7.2, b, {"toon": 1, "bol": true})
		t.ov(15.5, 17, 5.0, 4.0, WIT, {"toon": 1, "lijn": false})
		t.ov(17, 9, 5.2, 4.8, b, {"toon": 2, "bol": true})
		t.ov(19, 11.2, 2.6, 2.0, WIT, {"toon": 0, "lijn": false})
		t.vh([[21.4, 8], [25.4, 9.6 if not zingt else 7.4], [21.4, 11]], Palet.GEEL, {"toon": 3})
		t.stip([[18, 8], [18, 9], [19, 8], [19, 9]], M.OOG)
		t.stip([[19, 8]], WIT[0])
		t.ov(10, 14, 4.6, 3.4, b, {"toon": 3, "hoek": 20.0} if not vlucht else {"toon": 2, "hoek": 60.0})
		var img := t.klaar()
		if links: img.flip_x()
		return Art.Plaat.new(img, -13, -22)
	var waar: Array = [[-19, 2, true], [2, 8, false], [19, -2, false]] if k < 2 else ([[-26, -16, true], [0, -22, false], [24, -20, false]] if k == 2 else [[-40, -44, true], [4, -56, false], [38, -48, false]])
	for i in 3: lijst.append([mus.call(k >= 2, k == 1 and i == 1, waar[i][2]), waar[i][0], waar[i][1]])
	return M.samen(lijst)

## De gasten van vier uur, van links naar rechts lopend, Tinus voorop: twee rijen, elk met een gebreide pet. Voetpunt = het midden van de stoet, op de voorste rij.
static func stoet(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijst: Array = []
	for g: Array in [["giraf", 58, -9], ["opa", -4, -10], ["boswachter", -62, -9], ["tinus", 104, 0], ["kuiken", 76, 2], ["rem", 28, 0], ["egel", -30, 1], ["chef", -92, 0]]:
		var i := lijst.size()
		lijst.append([M.Fig.stoetgast({"wie": g[0], "beeld": (k + i) % 2}), g[1], g[2]])
	return M.samen(lijst)
