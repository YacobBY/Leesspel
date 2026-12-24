# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De oude tunnel. Het spoor komt van het station (links: licht aan het eind van de boog) en splitst zich bij de wegwijzer; de andere
## kant op gaat het naar de grot (rechts: zeegroen licht). Het karretje slaapt, en onder het luik woont een das.
## Van achter naar voren: twee tunnels, de wanden met aardlagen, het spoor met het karretje, de aangestampte vloer, het luik, en rots vooraan.
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").
const Wand := preload("res://plekken/tunnel/wand.gd")
const Licht := preload("res://texturen/licht.gd")

const SCHEMER := [Color("#5A4766"), Color("#4F3E5B"), Color("#62506E")]
const KAR := Vector2i(70, 44)
## Hoe ver het karretje per beeldje de tunnel in is.
const RIT := [-8, -22, -40, -58, -73, -92, -112, -142]

func gegevens() -> Dictionary:
	return {
		"naam": "De oude tunnel", "gebied": "diep", "binnen": true, "geluid": "grot", "avond": false,
		"vloer": [[4, 8], [18, 8], [38, 4], [42, 20], [62, 20], [92, 26], [110, 40], [112, 66], [132, 96], [96, 138], [58, 116], [28, 84], [4, 62]],
		"staan": {"speler": [58, 94, 0], "maatje": [95, 111, 0], "gast": [88, 80, 3]},
		"uitgangen": [
			{"id": "station", "naar": "station", "vlak": [28, 70, 84, 88], "loop": [8, 44], "richting": "links"},
			{"id": "grot", "naar": "grot", "vlak": [188, 102, 56, 52], "loop": [28, 10], "richting": "achter"}],
		"grapjes": [
			{"id": "kar", "ding": "kar", "geluid": "toeter", "zin": "Tuut! Wie wil er mee?", "doet": _rit()},
			{"id": "luik", "ding": "luik", "geluid": "klop", "zin": "Dag! Ik ben een das met een das.",
				"doet": [{"beeld": "luik#1", "ms": 700}, {"geluid": "deur"}, {"beeld": "luik#2", "ms": 450}, {"beeld": "luik#3", "ms": 900}, {"geluid": "giechel"}, {"beeld": "luik#4", "ms": 900}, {"beeld": "luik#3", "ms": 500}, {"beeld": "luik#2", "ms": 220}, {"beeld": "luik#1", "ms": 200}, {"geluid": "deur_dicht"}, {"beeld": "luik#0", "ms": 100}, {"deeltjes": "stof"}]},
			# de eerste twee keer knippert het licht even. De derde keer gaat het echt uit, en dan blijk je niet alleen te zijn
			{"id": "lamp", "ding": "donker", "vlak": [136, 10, 48, 46], "geluid": "klik",
				"doet": [{"beeld": "donker#1", "ms": 90}, {"beeld": "donker#0", "ms": 140}, {"beeld": "donker#1", "ms": 70}, {"geluid": "lamp"}, {"beeld": "donker#0", "ms": 100}],
				"derde_zin": "Sst! Nu ziet niemand ons.",
				"derde": [{"beeld": "donker#1", "ms": 900}, {"beeld": "donker#2", "ms": 900}, {"geluid": "giechel"}, {"beeld": "donker#3", "ms": 1100}, {"beeld": "donker#4", "ms": 260}, {"beeld": "donker#3", "ms": 700}, {"beeld": "donker#4", "ms": 200}, {"geluid": "klik"}, {"beeld": "donker#0", "ms": 100}]},
			{"id": "potten", "ding": "potten", "vlak": [0, 160, 66, 64], "geluid": "druppel", "zin": "Bah! Het regent alweer.",
				"doet": [{"beeld": "potten#6", "ms": 260}, {"geluid": "noot"}, {"beeld": "potten#7", "ms": 260}, {"geluid": "noot"}, {"beeld": "potten#8", "ms": 260}, {"geluid": "noot"}, {"deeltjes": "noot"}, {"beeld": "potten#7", "ms": 200}, {"geluid": "noot"}, {"beeld": "potten#6", "ms": 260}, {"geluid": "noot"}, {"beeld": "potten#9", "ms": 350}, {"geluid": "kwaak"}, {"beeld": "potten#10", "ms": 600}, {"geluid": "plop"}, {"beeld": "potten#11", "ms": 1400}, {"beeld": "potten#9", "ms": 220}, {"geluid": "plonsje"}, {"beeld": "potten#0", "ms": 100}]},
			{"id": "wegwijzer", "ding": "tunnelbord", "geluid": "zwiep", "zin": "Ho, ik word er draaierig van!",
				"doet": _draai() + [{"geluid": "krak"}, {"beeld": "wijzer#5", "ms": 300}, {"deeltjes": "ster"}, {"schud": 1}, {"wacht": 900}, {"geluid": "boing"}, {"beeld": "wijzer#0", "ms": 100}, {"schud": 2}]},
			# de rode is echt een das. De blauwe niet
			{"id": "slang", "ding": "slang", "geluid": "zucht", "zin": "Ik ben geen das, hoor!",
				"doet": [{"beeld": "slang#1", "ms": 350}, {"beeld": "slang#2", "ms": 600}, {"beeld": "slang#3", "ms": 160}, {"beeld": "slang#2", "ms": 160}, {"beeld": "slang#3", "ms": 160}, {"beeld": "slang#2", "ms": 900}, {"geluid": "gaap"}, {"beeld": "slang#1", "ms": 350}, {"beeld": "slang#0", "ms": 100}]},
			{"id": "wortels", "ding": "wortels", "geluid": "ritsel", "zin": "Hé! Die wortel is van mij.",
				"doet": [{"beeld": "wortels#1", "ms": 260}, {"beeld": "wortels#0", "ms": 160}, {"beeld": "wortels#2", "ms": 200}, {"geluid": "plop"}, {"deeltjes": "kruimel"}, {"beeld": "wortels#3", "ms": 600}, {"beeld": "wortels#4", "ms": 450}, {"beeld": "wortels#5", "ms": 700}, {"geluid": "knaag"}, {"beeld": "wortels#6", "ms": 260}, {"beeld": "wortels#5", "ms": 220}, {"beeld": "wortels#6", "ms": 260}, {"beeld": "wortels#5", "ms": 500}, {"beeld": "wortels#4", "ms": 200}, {"beeld": "wortels#3", "ms": 300}, {"beeld": "wortels#2", "ms": 160}, {"beeld": "wortels#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_luik", "x": 100, "z": 98, "y": 0, "achter": ""},
			{"id": "splitsing", "x": 22, "z": 24, "y": 0, "achter": ""},
			{"id": "bij_potten", "x": 30, "z": 76, "y": 0, "achter": "potten"},
			{"id": "bij_kar", "x": 66, "z": 62, "y": 0, "achter": ""},
			{"id": "bij_houweel", "x": 76, "z": 124, "y": 0, "achter": ""}],
	}

## Wakker worden, wegrijden, bonk, en terug met iemand die uit de kou komt.
func _rit() -> Array:
	var uit: Array = [{"beeld": "kar#wakker", "ms": 500}, {"beeld": "kar#aan", "ms": 350}, {"schud": 1}, {"geluid": "karretje"}]
	for i in RIT.size(): uit.append({"beeld": "kar#weg%d" % i, "ms": [170, 150, 130, 120, 120, 140, 160, 260][i]})
	uit += [{"beeld": "kar#leeg", "ms": 700}, {"geluid": "bonk"}, {"wacht": 700}, {"geluid": "karretje"}]
	for i in range(RIT.size() - 1, -1, -1): uit.append({"beeld": "kar#terug%d" % i, "ms": 190})
	uit += [{"beeld": "kar#gast", "ms": 300}, {"geluid": "hee"}, {"hop": 3}, {"beeld": "kar#gast", "ms": 1500}, {"beeld": "kar#duik", "ms": 300}, {"geluid": "plop"}, {"beeld": "kar#wakker", "ms": 700}, {"beeld": "kar#0", "ms": 100}]
	return uit

func _draai() -> Array:
	var uit: Array = []
	for i in 10: uit.append({"beeld": "wijzer#%d" % ((i + 1) % 5), "ms": 80 + i * 14})
	return uit

func bouw() -> void:
	maat(270, 360, Wand.O)
	Wand.schilder(self)
	for q in [[7, 14, 34, 3, 2.6], [15, 14, 17, 9, 1.4], [44, 14, 20, 5, 1.8], [121, 12, 15, 8, 1.6], [262, 14, 40, 6, 2.8], [254, 14, 18, 7, 1.4]]: Wand.wortel(self, q[0], q[1], q[2], q[3], q[4])
	grond("eigen/vloer", 0, {"kamer": true, "zij": "aarde"})
	# --- hout: een paal in de hoek, en vandaar een balk langs elke wand
	zet("stut", 0, 0, {"p": {"paal": 74, "lang": 86, "hoog": 46, "draai": 3}, "d": -20, "blok": false, "los": false, "schaduw": false})
	zet("stut", 0, 0, {"p": {"paal": 47, "lang": 58, "hoog": 33}, "d": -20, "blok": false, "los": false, "schaduw": false})
	zet("hoekpaal", 0, 0, {"d": -10, "los": false})
	ding("sjaal", "sjaal", 19, 0, 1, {"y": 27, "p": {"lang": 11}, "schaduw": false, "blok": false, "lus": false})      # los: in aflevering 6 heeft de slang hem om
	ding("slang", "slang", 32, 0, 4, {"y": 26, "lus": false, "schaduw": false, "blok": false})
	ding("tunnelbord", "borden", 4, 4, 6, {"als": "wijzer", "lus": false, "schaduw": false, "blok": false})
	zet("stootblok", 95, 44)
	# --- licht aan snoeren
	var hoek := voxel(0, 0)
	zet("snoer", hoek.x, hoek.y, {"d": 900, "blok": false, "schaduw": false, "los": false})
	var haak := voxel(160, 18)
	ding("lamp", "lamp_t", haak.x, haak.y, 4, {"d": 200, "ms": 460, "blok": false, "schaduw": false})
	# --- het karretje
	ding("kar", "karretje", KAR.x, KAR.y, 1, {"als": "kar", "lus": false, "blok": [KAR.x - 12, KAR.y - 9, KAR.x + 13, KAR.y + 9]})
	_kar_beeldjes()
	# --- wie er woont
	ding("luik", "dasluik", 112, 90, 5, {"als": "luik", "lus": false})
	zet("pijpje", 129, 83)
	ding("rook", "rook", 129, 83, 6, {"y": 18, "ms": 300, "blok": false, "schaduw": false, "d": 1})
	zet("houweel", 74, 143)                                    # in de hoek vooraan: in aflevering 6 komt er links een deur in de aarde, daar mag niets voor staan
	ding("potten", "potten3", 14, 74, 6, {"als": "potten", "ms": 380, "blok": [8, 60, 24, 92]})
	for k in range(6, 12): beeldje("potten#%d" % k, "potten3", {"beeld": k})
	var wo := voxel(214, 3)
	ding("wortels", "wortels_t", wo.x, wo.y, 7, {"als": "wortels", "ver": true, "lus": false})
	var fo := voxel(228, 106)
	ding("fonkel", "fonkel", fo.x, fo.y, 4, {"ver": true, "ms": 340})
	# --- vooraan: rots in de schemer. Niet met vooraan(): dan blijft ze licht als de lamp uitgaat. De paddenstoeltjes mogen dat wel: die gloeien
	_rots(4, 372, 2, 1.5, 6)
	_rots(262, 372, 5, 1.4, 4)
	vooraan("paddos", 22, 364)
	# --- het licht uit: een donker vel over alles heen
	ding("donker", "donker", 60, 60, 5, {"p": {"voet": pixel(60, 60)}, "d": 3000, "lus": false, "blok": false, "schaduw": false})

func _rots(px: int, py: int, zaad: int, groot: float, n: int) -> void:
	var v := voxel(px, py)
	zet("brok", v.x, v.y, {"p": {"zaad": zaad, "maat": groot, "n": n, "rij": SCHEMER}, "blok": false, "los": false, "schaduw": false})

func _kar_beeldjes() -> void:
	var p0 := {"x0": KAR.x, "z0": KAR.y}
	beeldje("kar#0", "karretje")
	beeldje("kar#wakker", "karretje", {"ogen": 1})
	beeldje("kar#aan", "karretje", {"ogen": 2})
	beeldje("kar#gast", "karretje", {"ogen": 1, "gast": "pinguin"})
	beeldje("kar#duik", "karretje", {"ogen": 1, "gast": "pinguin", "gy": -8})
	for i in RIT.size():
		beeldje("kar#weg%d" % i, "karretje", p0.merged({"naar": RIT[i], "ogen": 2}))
		beeldje("kar#terug%d" % i, "karretje", p0.merged({"naar": RIT[i], "ogen": 2, "gast": "pinguin"}))
	platen["kar#leeg"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
