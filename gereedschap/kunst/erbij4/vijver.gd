# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijver in aflevering 4: hier eindigt de streep van het touw. Bol ligt in een hoop sneeuw te rijzen (er komt damp af); of Knol staat er in de rij. De grote poten lopen door naar het bos.
const N := preload("res://erbij4/_modellen.gd")
const LEVEND := N.LEVEND + ["sneeuwkuil"]
const REGELS := {"alle": {"laat": ["vlieg4"]}}
static func tabel() -> Dictionary: return N.tabel()

static func bouw(e) -> void:
	e.sporen("sporen", [["streep", [[2, 296], [40, 304], [90, 296], [140, 288], [186, 294]]], ["beer", [[2, 282], [48, 288], [96, 280], [138, 270], [168, 252], [180, 236], [206, 220], [238, 204], [262, 190]]]], {"wanneer": ["niet", "zon_op"], "vlak": [120, 258, 60, 40]})
	var hoop: Array = [["hoop#0", "sneeuwkuil", {"damp": 0}], ["hoop#1", "sneeuwkuil", {"damp": 1}], ["hoop#2", "sneeuwkuil", {"damp": 2}], ["hoop_leeg", "sneeuwkuil", {"leeg": true, "hoog": 5.0}]]
	e.ding("hoop", hoop, 112, 84, {"d": -6, "lus": 3, "ms": 420, "wanneer": ["lot", "droom", "bol"]})
	e.ding("hoop_voor", [["hoop_voor", "sneeuwkuil", {"kant": 1}], ["hoop_voor_leeg", "sneeuwkuil", {"kant": 1, "hoog": 5.0}]], 112, 84, {"d": 8, "schaduw": false, "wanneer": ["lot", "droom", "bol"]})
	var q: Vector2 = e.p.voxel(87, 272)
	e.ding("vuurvlieg", range(6).map(func(k): return ["vlieg4#%d" % k, "vlieg4", {"beeld": k}]), q.x, q.y, {"lus": 6, "ms": 170, "d": 30, "schaduw": false, "als": ["en", ["lot", "vos", "vijver"], ["niet", "brom_in_bed"]]})

static func gegevens() -> Dictionary:
	return {"staan": {"bij_brug": [84, 64, 2], "kijk": [98, 114, 0], "kijk_maatje": [122, 118, 3]}, "eigen_zit": ["gast"], "wissel": ["bij_brug", "brug", "kijk", "kijk_maatje"], "samen": [["speler", "maatje", "bij_brug"], ["speler", "maatje", "gast"]],
		"grapjes": [{"id": "hoop", "ding": "hoop", "geluid": "stoom", "zin": "Pff. Het rijst hier goed.", "doet": [{"schud": 1}, {"geluid": "stoom"}, {"wacht": 400}, {"deeltjes": "sneeuw"}]}]}

const STANDEN := [
	{"naam": "Bol is een brood", "lamp": ["speler", "gast"], "met": ["vuurvlieg"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast", "zit"]]},
	{"naam": "voor de brug", "lamp": ["speler", "bij_brug"], "beeld": {"hoop": "hoop_leeg", "hoop_voor": "hoop_voor_leeg"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "bij_brug"]]},
	{"naam": "Knol is schaap tien", "lamp": ["speler", "gast"], "weg": ["hoop", "hoop_voor"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]},
	{"naam": "de ochtend", "licht": "dag", "beeld": {"hoop": "hoop_leeg", "hoop_voor": "hoop_voor_leeg"}, "weg": ["sporen", "eend"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"]]}]
