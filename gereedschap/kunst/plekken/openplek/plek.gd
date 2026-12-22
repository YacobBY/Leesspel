# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De open plek in het bos: een kring van paddenstoelen in alle kleuren onder een oude, scheve boom.
## Van achter naar voren: lucht en nevel, een poort van bomen, de kring, de beek met stapstenen, het pad, de holle stam.
## Alles staat hier in pixels: v(px, py) rekent om naar voxels op de grond.
const Water := preload("res://texturen/water.gd")
const Licht := preload("res://texturen/licht.gd")
const O := Vector2(135, 92)
const PAD := Color("#E0C498")
const GLOED := Color("#F3F4DC")
const KRING := Vector2(112, 186)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]

static func w(rij: Array) -> Array:
	return rij.map(func(q): return v(q[0], q[1]))

static func _rond(rij: Array) -> Array:
	return rij.map(func(q): return [roundi(q[0]), roundi(q[1])])

static func _sta(px: float, py: float, richting: int) -> Array:
	var q := v(px, py)
	return [roundi(q[0]), roundi(q[1]), richting]

static func _hier(id_: String, px: float, py: float, achter_ := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": roundi(q[0]), "z": roundi(q[1]), "y": 0, "achter": achter_}

func gegevens() -> Dictionary:
	return {
		"naam": "De open plek", "gebied": "bos", "geluid": "bos", "avond": true, "vloer_op_water": true,
		"vloer": _rond(w([[66, 244], [104, 226], [150, 222], [176, 206], [184, 180], [184, 150], [186, 126], [208, 126], [206, 160], [208, 196], [226, 204], [264, 190], [268, 204], [232, 226], [210, 242], [204, 270], [206, 300], [214, 330], [190, 356], [80, 356], [60, 300]])),
		"staan": {"speler": _sta(112, 310, 0), "maatje": _sta(82, 262, 0), "gast": _sta(166, 272, 3)},
		"uitgangen": [
			{"id": "bosrand", "naar": "bosrand", "vlak": [100, 324, 66, 36], "loop": v(130, 346), "richting": "voor"},
			{"id": "moeras", "naar": "moeras", "vlak": [176, 100, 40, 44], "loop": v(196, 134), "richting": "achter"},
			{"id": "holleboom", "naar": "holleboom", "vlak": [236, 150, 34, 62], "loop": v(256, 203), "richting": "rechts"}],
		"grapjes": [
			{"id": "kring", "ding": "kring", "vlak": [50, 88, 124, 128], "geluid": "plop",
				"doet": [{"beeld": "kring#1", "ms": 150}, {"beeld": "kring#2", "ms": 150}, {"beeld": "kring#3", "ms": 150}, {"deeltjes": "noot"}, {"beeld": "kring#1", "ms": 150}, {"beeld": "kring#2", "ms": 150}, {"beeld": "kring#3", "ms": 150}, {"beeld": "kring#0", "ms": 100}],
				"derde": [{"beeld": "kring#4", "ms": 700}, {"geluid": "muziek"}, {"deeltjes": "noot"},
					{"beeld": "kring#5", "ms": 170}, {"beeld": "kring#6", "ms": 170}, {"beeld": "kring#7", "ms": 170}, {"beeld": "kring#8", "ms": 170},
					{"beeld": "kring#5", "ms": 170}, {"beeld": "kring#6", "ms": 170}, {"deeltjes": "noot"}, {"beeld": "kring#7", "ms": 170}, {"beeld": "kring#8", "ms": 170},
					{"beeld": "kring#5", "ms": 170}, {"beeld": "kring#6", "ms": 170}, {"beeld": "kring#7", "ms": 170}, {"beeld": "kring#8", "ms": 170},
					{"beeld": "kring#9", "ms": 900}, {"beeld": "kring#10", "ms": 700}, {"geluid": "plop"}, {"beeld": "kring#0", "ms": 100}]},
			{"id": "stam", "ding": "stam", "vlak": [0, 262, 88, 84], "geluid": "ritsel", "zin": "Zo veel voeten, zo veel sokken!",
				"doet": [{"beeld": "stam#1", "ms": 500}, {"beeld": "stam#2", "ms": 500}, {"beeld": "stam#3", "ms": 700}, {"beeld": "stam#4", "ms": 900}, {"beeld": "stam#3", "ms": 300}, {"beeld": "stam#2", "ms": 250}, {"beeld": "stam#1", "ms": 400}, {"beeld": "stam#0", "ms": 100}]},
			{"id": "aardbei", "ding": "aardbei", "geluid": "plop", "zin": "Naar links! Nee, naar rechts!",
				"doet": [{"schud": 1}, {"beeld": "aardbei#1", "ms": 700}] + _loop(4, -1) + [{"beeld": "aardbei#1", "ms": 450}] + _loop(5, 1) + [{"beeld": "aardbei#1", "ms": 450}] + _loop(1, -1)
					+ [{"beeld": "aardbei#1", "ms": 350}, {"beeld": "aardbei#0", "ms": 60}, {"deeltjes": "stof"}]},
			{"id": "bootje", "ding": "bootje", "geluid": "fluit",
				"doet": [{"beeld": "bootje#1", "ms": 500}, {"beeld": "bootje#2", "ms": 160}, {"schud": 2}, {"geluid": "plons"}, {"beeld": "bootje#3", "ms": 240}, {"beeld": "bootje#4", "ms": 900}, {"beeld": "bootje#5", "ms": 800}, {"beeld": "bootje#0", "ms": 100}]},
			{"id": "ogen", "ding": "ogen", "vlak": [0, 94, 34, 36], "geluid": "klik", "zin": "Stil eens, ik lees een boek!",
				"doet": [{"beeld": "ogen#1", "ms": 250}, {"beeld": "ogen#0", "ms": 350}, {"geluid": "klik"}, {"beeld": "ogen#2", "ms": 1100}, {"beeld": "ogen#3", "ms": 1000}, {"beeld": "ogen#2", "ms": 400}, {"geluid": "ritsel"}, {"beeld": "ogen#4", "ms": 260}, {"beeld": "ogen#2", "ms": 900}, {"geluid": "klik"}, {"beeld": "ogen#0", "ms": 200}]},
			{"id": "hoeden", "ding": "hoeden", "geluid": "plop", "zin": "Dag! Wat een hoop hoeden.",
				"doet": [{"beeld": "hoeden#1", "ms": 350}, {"geluid": "plop"}, {"beeld": "hoeden#2", "ms": 350}, {"geluid": "plop"}, {"beeld": "hoeden#3", "ms": 350}, {"beeld": "hoeden#4", "ms": 500}, {"beeld": "hoeden#5", "ms": 800}, {"beeld": "hoeden#4", "ms": 250}, {"beeld": "hoeden#1", "ms": 120}, {"geluid": "plop"}, {"beeld": "hoeden#0", "ms": 100}]},
			{"id": "lichtjes", "ding": "lichtjes", "geluid": "glinster",
				"doet": [{"beeld": "lichtjes#4", "ms": 260}, {"beeld": "lichtjes#5", "ms": 450}, {"beeld": "lichtjes#6", "ms": 900}, {"beeld": "lichtjes#7", "ms": 350}, {"beeld": "lichtjes#6", "ms": 500}, {"deeltjes": "ster"}, {"beeld": "lichtjes#4", "ms": 260}, {"beeld": "lichtjes#0", "ms": 100}]}],
		"verstop": [
			_hier("onder_bord", 56, 246), _hier("bij_stenen", 208, 244), _hier("achterpad", 194, 180),
			_hier("bij_deur", 255, 229), _hier("voor_kring", 104, 232)],
	}

## De mieren lopen `n` stappen met de aardbei: kant 1 = naar rechts, -1 = naar links. Alle stappen samen eindigen waar ze begonnen.
static func _loop(n: int, kant: int) -> Array:
	var uit: Array = []
	for i in n: uit += [{"beeld": "aardbei#%d" % (2 + i % 2), "ms": 10}, {"schuif": [6 * kant, 3 * kant], "ms": 130}]
	return uit

func _zet(naam: String, px: float, py: float, opties := {}) -> void:
	var q := v(px, py)
	zet(naam, q[0], q[1], opties)

func _ding(ding_id: String, naam: String, px: float, py: float, beeld := 1, opties := {}) -> void:
	var q := v(px, py)
	ding(ding_id, naam, q[0], q[1], beeld, opties)

func _ov(px: float, py: float, r: float, r2 := -1.0) -> Gebied:
	var q := v(px, py)
	return ovaal(q[0], q[1], r, r if r2 < 0.0 else r2)

func bouw() -> void:
	maat(270, 360, Vector2i(135, 92))
	# --- ver weg: warm licht achter de bomen
	lucht([Color("#A9D9E8"), Color("#BFE3E4"), Color("#D6ECDC"), Color("#EBF3D3"), Color("#FBF3CB"), Color("#FFF0C2")], 118, {"zaad": 4})
	verte("bos/ver", 112, 36, {"nevel": 0.62, "zaad": 3, "nevelkleur": GLOED if not avond else Color("#B493BC")})
	verte("bos/den", 118, 32, {"nevel": 0.55, "zaad": 6, "nevelkleur": GLOED if not avond else Color("#B493BC")})
	verte("eigen/poort_ver", 118, 118, {"nevel": 0.48, "zaad": 5, "nevelkleur": GLOED if not avond else Color("#9C85BF")})
	verte("eigen/poort", 122, 122, {"zaad": 2})
	# --- de grond
	grond("mos", 112, {"golf": 2.0})
	vlak(_ov(136, 262, 54).ruw(6.0, 20.0), "gras", {"rand": "gras/bos", "randbreed": 6.0, "rafel": 0.6})
	var k := v(KRING.x, KRING.y)
	verhoog(ovaal(k[0], k[1], 26, 26), 4, 5.0)
	vlak(ovaal(k[0], k[1], 13, 13).ruw(1.5), "gras", {"rafel": 0.5, "kleur": Color("#CDE79F")})
	pad(w([[134, 380], [130, 338], [142, 294], [166, 258], [188, 226], [194, 180], [194, 146], [198, 112]]), 9, "aarde/bospad", {"kleur": PAD, "rafel": 0.5})
	pad(w([[184, 240], [212, 229], [250, 208], [290, 190]]), 7, "aarde/bospad", {"kleur": PAD, "rafel": 0.5})
	var beek := samen(strook(w([[232, 108], [222, 134], [214, 160], [224, 190], [232, 220], [244, 250]]), 13).ruw(1.6, 12.0), _ov(250, 272, 15).ruw(2.5, 12.0))
	water(samen(beek, strook(w([[250, 272], [300, 296]]), 18)), {"diep": 6, "soort": "water/beek", "oever": "steen/kiezel", "oeverbreed": 2.6})
	# --- op de grond
	strooi(["spriet", "spriet_hoog", "pol", "klaver"], overal(), 150, {"op": ["gras", "mos"]})
	strooi(["madelief", "madelief_klein", "klokje"], _ov(136, 270, 60), 16, {"op": ["gras"], "groep": 3})
	strooi(["paddo", "paddo_bruin", "blad_geel", "takje"], overal(), 16, {"op": ["mos"]})
	Licht.vlekjes(self, _ov(120, 250, 80), {"dicht": 0.4, "sterk": 0.30})
	Water.beweeg(self, {"soort": "beek"})
	# --- links: de oude boom met de ogen, het raadselbord en het huis van de duizendpoot
	_zet("oudeboom", 9, 182, {"los": false})
	_ding("ogen", "ogen", 16, 186, 2, {"y": 38, "ms": 420, "blok": false})
	dingen[-1]["beeld"] = ["ogen#0", "ogen#0", "ogen#0", "ogen#0", "ogen#0", "ogen#0", "ogen#1"]
	for i in range(2, 5): beeldje("ogen#%d" % i, "ogen", {"beeld": i})
	_ding("raadselbord", "raadselbord", 27, 234)
	_ding("stam", "stamhuis", 37, 326, 5, {"als": "stam", "lus": false})
	# --- midden: de kring
	ding("kring", "kring", k[0], k[1], 11, {"lus": false, "blok": [int(k[0]) - 17, int(k[1]) - 17, int(k[0]) + 17, int(k[1]) + 17]})
	# --- rechts: de beek
	for q in [[226, 223], [241, 214]]: _zet("stapsteen", q[0], q[1], {"y": -3, "p": {"maat": 4.0, "zaad": q[0]}, "blok": false, "los": false})
	_ding("bootje", "notendop", 243, 266, 6, {"als": "bootje", "lus": false, "y": -4, "deint": 1, "ms": 300, "blok": false})
	_ding("lichtjes", "dwaallicht", 214, 72, 4, {"als": "lichtjes", "ms": 420, "d": 60, "blok": false})
	for i in range(4, 8): beeldje("lichtjes#%d" % i, "dwaallicht", {"beeld": i})
	ding("tinteling", "tinteling", k[0], k[1], 4, {"y": 2, "d": 0.5, "ms": 360, "blok": false})
	_ding("aardbei", "aardbei", 186, 330, 4, {"lus": false})
	_ding("hoeden", "hoeden", 238, 332, 6, {"lus": false})
	_zet("holleboom", 273, 184, {"p": {"gloei": avond}, "los": false, "schaduw": false, "blok": [70, -4, 94, 18]})
	_zet("varen", 170, 140, {"p": {"zaad": 4}})
	# --- vooraan
	vooraan("varen_voor", 262, 362, {"zaad": 3, "lang": 36.0})
	vooraan("varen_voor", 0, 362, {"zaad": 5, "lang": 28.0})
	Licht.stralen(self, 236, -30, {"hoek": 0.55, "lang": 330, "sterk": 0.24, "over": false})
	# --- 's avonds
	lichtje(k[0], k[1], 3, 58, Palet.MINT[1])
	for q in [[96, 128, 34, Palet.ROOD[1]], [112, 122, 30, Palet.LILA[1]], [150, 124, 34, Palet.GEEL[1]], [158, 158, 30, Palet.HERFST[1]], [62, 160, 26, Palet.ROZE[1]], [150, 186, 24, Palet.MINT[1]], [70, 190, 24, Palet.BLAUW[1]], [112, 208, 24, Palet.LILA[1]]]:
		var g := v(q[0], q[1])
		lichtje(g[0], g[1], 0, q[2], q[3])
	var deur := v(256, 200)
	lichtje(deur[0], deur[1], 6, 36)
	var raam := v(39, 326)
	lichtje(raam[0], raam[1], 0, 34)
	if not avond:
		_avondplaat("kring", "kring", {"beeld": 0, "gloei": true})
		_avondplaat("stam", "stamhuis", {"beeld": 0, "gloei": true})
		_avondplaat("hoeden", "hoeden", {"beeld": 0})
		_avondplaat("ogen", "ogen", {"beeld": 0})
		_avondplaat("lichtjes", "dwaallicht", {"beeld": 0})

## Hoe een los ding er 's avonds uitziet: met licht erin, en beschenen door de lichtjes.
func _avondplaat(ding_id: String, naam: String, p: Dictionary) -> void:
	for d in dingen:
		if d.id != ding_id: continue
		platen[ding_id + "@avond"] = uitsnede(_plaat(naam, p), pixel(d.x, d.z, d.y))
		d["avond"] = ding_id + "@avond"
