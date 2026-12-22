# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De vijver met de brug en het rode bootje: de voorbeeldplek. Kijk hier hoe een plek is opgebouwd.
## Van achter naar voren: lucht, heuvels, dorpje, bosrand, weiland, vijver met riet en wilg, beek met brug, pad, bloemen vooraan.

func gegevens() -> Dictionary:
	return {
		"naam": "De vijver", "gebied": "water", "geluid": "water", "avond": true, "vloer_op_water": true,
		"vloer": [[50, 117], [68, 104], [73, 92], [68, 85], [38, 85], [38, 75], [72, 75], [82, 78], [84, 68], [76, 60], [76, 20], [89, 20], [89, 62], [124, 59], [160, 94], [94, 160]],
		"staan": {"speler": [98, 114, 0], "maatje": [122, 118, 3], "gast": [112, 84, 3], "steiger": [56, 80, 0], "brug": [81, 62, 3]},
		"uitgangen": [
			{"id": "dorp", "naar": "markt", "vlak": [0, 252, 34, 84], "loop": [66, 120], "richting": "links"},
			{"id": "bos", "naar": "bosrand", "vlak": [226, 150, 44, 62], "loop": [82, 26], "richting": "achter"},
			{"id": "kust", "naar": "haven", "vlak": [236, 262, 34, 84], "loop": [128, 72], "richting": "rechts"}],
		"grapjes": [
			{"id": "eend", "ding": "eend", "geluid": "kwak", "zin": "Kwak! Ik zoek een visje.",
				"doet": [{"beeld": "eend#1", "ms": 350}, {"geluid": "plons"}, {"beeld": "eend#2", "ms": 700}, {"deeltjes": "druppel"}, {"beeld": "eend#3", "ms": 200}, {"schud": 2}, {"beeld": "eend#0", "ms": 100}],
				"derde": [{"geluid": "plons"}, {"beeld": "eend#2", "ms": 1100}, {"geluid": "plop"}, {"deeltjes": "druppel"}, {"beeld": "eend#4", "ms": 900}, {"geluid": "kwak"}, {"beeld": "eend#5", "ms": 450}, {"beeld": "eend#4", "ms": 900}, {"beeld": "eend#2", "ms": 500}, {"beeld": "eend#0", "ms": 100}]},
			{"id": "kikker", "ding": "kikker", "geluid": "kwaak",
				"doet": [{"beeld": "kikker#1", "ms": 160}, {"beeld": "kikker#2", "ms": 420}, {"beeld": "kikker#0", "ms": 120}, {"beeld": "kikker#3", "ms": 200}, {"hop": 14}, {"deeltjes": "druppel"}, {"beeld": "kikker#0", "ms": 100}],
				"derde": [{"beeld": "kikker#1", "ms": 250}, {"geluid": "tring"}, {"beeld": "kikker#4", "ms": 700}, {"geluid": "kwaak"}, {"beeld": "kikker#5", "ms": 500}, {"deeltjes": "noot", "aantal": 4}, {"beeld": "kikker#4", "ms": 200}, {"geluid": "kwaak"}, {"beeld": "kikker#5", "ms": 500}, {"beeld": "kikker#4", "ms": 700}, {"beeld": "kikker#0", "ms": 100}]},
			{"id": "vis", "ding": "vis", "vlak": [146, 176, 38, 34], "geluid": "plons",
				"doet": [{"beeld": "vis#1", "ms": 110}, {"beeld": "vis#2", "ms": 110}, {"beeld": "vis#3", "ms": 130}, {"beeld": "vis#4", "ms": 110}, {"beeld": "vis#5", "ms": 110}, {"geluid": "plons"}, {"beeld": "vis#6", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "vis#0", "ms": 100}]},
			{"id": "bootje", "ding": "bootje", "geluid": "gaap", "zin": "Stil, ik slaap hier!",
				"doet": [{"schud": 2}, {"beeld": "bootje#1", "ms": 400}, {"beeld": "bootje#2", "ms": 500}, {"beeld": "bootje#3", "ms": 900}, {"beeld": "bootje#2", "ms": 250}, {"beeld": "bootje#1", "ms": 250}, {"beeld": "bootje#0", "ms": 100}]},
			{"id": "kei", "ding": "kei", "geluid": "plop",
				"doet": [{"schud": 1}, {"beeld": "schildpad#1", "ms": 500}, {"beeld": "schildpad#2", "ms": 400}, {"beeld": "schildpad#3", "ms": 100}, {"schuif": [10, 5], "ms": 1200}, {"wacht": 300}, {"schuif": [-10, -5], "ms": 1200}, {"beeld": "schildpad#0", "ms": 100}]},
			{"id": "stronk", "ding": "stronk", "geluid": "snuif",
				"doet": [{"beeld": "stronk_egel#1", "ms": 300}, {"beeld": "stronk_egel#2", "ms": 350}, {"beeld": "stronk_egel#3", "ms": 800}, {"deeltjes": "noot"}, {"beeld": "stronk_egel#1", "ms": 200}, {"beeld": "stronk_egel#0", "ms": 100}]},
			{"id": "riet", "ding": "riet_voor", "geluid": "ritsel",
				"doet": [{"schud": 3}, {"deeltjes": "blad"}, {"wacht": 200}, {"schud": 2}]}],
		"verstop": [
			{"id": "bank", "x": 126, "z": 84, "y": 0, "achter": ""},
			{"id": "steigereind", "x": 40, "z": 80, "y": 0, "achter": ""},
			{"id": "bij_stronk", "x": 132, "z": 112, "y": 0, "achter": "stronk"},
			{"id": "bij_riet", "x": 76, "z": 100, "y": 0, "achter": "riet_voor"},
			{"id": "pad_links", "x": 80, "z": 122, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg
	lucht("dag", 112, {"zon": Vector2i(86, 34), "maan": Vector2i(86, 34)})
	wolk(140, 24, 40, 3)
	wolk(34, 60, 34, 5)
	wolk(118, 66, 24, 8)
	verte("bergen", 100, 44, {"nevel": 0.42, "zaad": 4, "schuif": 60})
	verte("heuvels/ver", 102, 34, {"nevel": 0.25, "zaad": 6})
	verte("heuvels/velden", 110, 34, {"zaad": 3, "nevel": 0.06, "schuif": 30})
	verte("huizen/toren", 107, 30, {"zaad": 5, "schuif": 90, "nevel": 0.06})
	verte("bos", 114, 15, {"zaad": 8, "schuif": 40})
	# --- de grond
	grond("gras", 106, {"golf": 3.0})
	verhoog(ovaal(4, -34, 60, 40), 22, 34.0)          # een heuveltje rechtsachter, waar de bomen op staan
	var vijver := ovaal(34, 55, 40, 40).ruw(4.0, 22.0, 3)
	var beek := strook([[60, 50], [82, 43], [112, 40], [160, 46]], 15).ruw(1.5, 12.0)
	vlak(vijver, "gras/nat", {"rand": "gras/bos", "randbreed": 7.0, "rafel": 0.5})
	water(samen(vijver, beek), {"diep": 6, "oeverbreed": 3.0})
	pad([[40, 142], [72, 118], [98, 106], [116, 90], [134, 72], [170, 52]], 13)
	pad([[100, 104], [90, 84], [82, 62], [82, 56]], 11)
	pad([[82, 30], [82, 14], [76, -10]], 10)
	pad([[92, 88], [80, 82], [66, 80]], 9)
	# --- planten en stenen op de grond
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 190, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], overal(), 34, {"op": ["gras"], "groep": 4})
	strooi(["klaproos", "korenbloem"], vak(110, 90, 170, 170), 9, {"op": ["gras"], "groep": 3})
	strooi(["klokje", "tulp_roze"], vak(40, 110, 100, 180), 8, {"op": ["gras"], "groep": 3})
	strooi(["kiezel", "kiezels"], overal(), 26, {"op": ["zand", "aarde"]})
	# --- achter de vijver
	zet("struik", -12, 16, {"p": {"zaad": 3, "maat": 0.5}})
	zet("struik", -16, 42, {"p": {"zaad": 5, "kleur": "geel", "maat": 0.6}})
	zet("berk", -26, 36, {"p": {"zaad": 2, "maat": 0.75}})
	zet("den", 40, -24, {"p": {"zaad": 1, "maat": 0.8}})
	zet("den", 60, -14, {"p": {"zaad": 4, "maat": 0.95}})
	zet("loofboom", 66, -4, {"p": {"zaad": 3, "maat": 0.95}})
	zet("struik", 60, 10, {"p": {"zaad": 7, "bloem": Palet.ROZE[1], "maat": 0.8}})
	ding("wilg", "wilg", 38, 6, 4, {"p": {"zaad": 2, "maat": 0.8}, "ms": 420, "blok": false})
	# --- in en om het water
	for q in [[-3, 40, 1], [2, 30, 2]]: ding("riet%d" % q[2], "riet", q[0], q[1], 4, {"p": {"zaad": q[2], "hoog": 13, "n": 12}, "als": "riet_%d" % q[2], "ms": 260 + q[2] * 30, "y": -2})
	ding("lisdodde", "lisdodde", 62, 26, 4, {"ms": 300, "y": -2})
	ding("riet_voor", "lisdodde", 60, 99, 4, {"p": {"zaad": 6}, "als": "lisdodde_voor", "ms": 340, "y": -1})
	zet("riet", 46, 99, {"p": {"zaad": 9, "hoog": 13}, "y": -2})
	zet("kei_mos", 20, 96, {"p": {"zaad": 4}, "y": -2})
	zet("kei", 52, 18, {"p": {"zaad": 5, "maat": 0.7}, "y": -1})
	for q in [[14, 60, 4.0, "roze"], [8, 68, 3.0, ""], [22, 70, 4.0, ""], [18, 78, 3.0, "wit"], [54, 34, 4.0, "wit"], [48, 28, 3.0, ""], [2, 52, 3.4, ""]]:
		zet("lelie", q[0], q[1], {"y": -3, "p": {"maat": q[2], "bloem": q[3]}, "schaduw": false, "spiegel": false})
	zet("steiger", 37, 74, {"p": {"lang": 36, "breed": 13, "diep": 6}, "blok": false, "los": false})
	zet("brug", 82, 43, {"p": {"lang": 34, "breed": 18, "draai": 1, "deel": "achter"}, "blok": false, "los": false})
	ding("leuning", "brug", 82, 43, 1, {"p": {"lang": 34, "breed": 18, "draai": 1, "deel": "voor"}, "als": "leuning", "d": 17, "blok": false})
	# --- op de wei
	zet("wegwijzer", 88, 146, {"p": {"armen": 2}})
	zet("bankje", 122, 62)
	zet("lantaarn", 100, 60)                            # naast de brug, niet voor wie er staat
	zet("boomstam", 168, 116, {"p": {"lang": 30, "zaad": 2}})
	ding("stronk", "stronk_egel", 138, 104, 4, {"lus": false})
	for k in 5: beeldje("stronk_blad#%d" % k, "stronk_blad", {"beeld": k})                                     # aflevering 2: een hoop blad, en daar zit iemand in
	zet("struik", 118, 160, {"p": {"zaad": 9, "bloem": Palet.GEEL[1]}})
	zet("bloempol", 114, 140, {"p": {"zaad": 3, "kleur": Palet.LILA[2]}, "blok": false})      # het midden blijft vrij
	zet("bloempol", 66, 142, {"p": {"zaad": 5}, "blok": false})
	# --- wat beweegt en wat je kunt aantikken
	ding("bootje", "otterboot", 40, 58, 4, {"als": "bootje", "lus": false, "y": -5, "deint": 1, "ms": 260, "d": -2, "blok": false})
	ding("eend", "eend", 14, 44, 4, {"lus": false, "y": -3, "blok": false, "schaduw": false, "spiegel": true})
	ding("kikker", "kikker", 58, 62, 4, {"lus": false, "y": -3, "blok": false, "schaduw": false})
	for i in [4, 5]:                                                          # alleen voor de verrassing bij elke derde tik
		beeldje("eend#%d" % i, "eend", {"beeld": i})
		beeldje("kikker#%d" % i, "kikker", {"beeld": i})
	ding("vis", "vis", 60, 45, 7, {"lus": false, "y": -3})
	ding("kei", "schildpad", 90, 128, 4, {"lus": false})
	ding("libel", "libel", 50, 92, 2, {"y": 15, "ms": 70, "d": 20})
	ding("vlinder", "vlinder", 128, 112, 2, {"y": 12, "ms": 160, "d": 20})
	for i in 4: ding("rimpel%d" % i, "rimpel", [14, 30, 48, 104][i], [44, 88, 30, 40][i], 6, {"ver": true, "y": -3, "ms": [240, 300, 270, 330][i]})
	for i in 5: ding("glans%d" % i, "glans", [2, 22, 34, 50, 10][i], [62, 34, 44, 50, 80][i], 4, {"ver": true, "y": -3, "ms": [380, 460, 420, 510, 440][i]})
	# --- helemaal vooraan
	vooraan("tak_voor", -16, 0, {"zaad": 4, "lang": 20})
	vooraan("gras_voor", -14, 366, {"zaad": 2, "breed": 24, "bloem": Palet.ROZE[1]})
	vooraan("gras_voor", 196, 367, {"zaad": 6, "breed": 26, "bloem": Palet.GEEL[0]})
	# --- 's avonds
	lichtje(100, 60, 33, 70)
	lichtje(100, 60, 0, 60)
