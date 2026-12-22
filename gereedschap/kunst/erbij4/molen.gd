# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen in aflevering 4: de sporen van drie slapers, de kleine sporen die ophouden bij de molshoop, de das van Wolle als een pad, en de modder als bevroren plas. Het kleintje loopt
## van de molshoop over de das en om de plas naar de slaapsteen; daar zakt het weg en blijft er een rond hoopje.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const LEVEND := N.LEVEND
const REGELS := {"alle": {"laat": ["vlieg4"]}}
static func g(px: float, py: float) -> Array: return [roundf((py - 110) + (px - 135) / 2.0) / 2.0, roundf((py - 110) - (px - 135) / 2.0) / 2.0]
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func tabel() -> Dictionary: return N.tabel()

static func bouw(e) -> void:
	var ijs := {"b": 62, "h": 30, "mx": 0.40}
	e.bij("modder", [["modder_ijs#0", "plas", ijs.merged({"beeld": 0})], ["modder_ijs#1", "plas", ijs.merged({"beeld": 1})]], {"avond": {"nacht": true}})
	e.sporen("sporen", [["beer", [[2, 236], [34, 246], [62, 252], [104, 256], [146, 248], [170, 226], [182, 196], [188, 176]]], ["gans", [[2, 246], [40, 262], [80, 284], [124, 276], [158, 256], [182, 226], [192, 196], [196, 178]]],
		["streep", [[2, 256], [34, 276], [72, 294], [128, 288], [170, 262], [194, 226], [200, 196], [204, 180]]]], {"wanneer": ["niet", "zon_op"], "niet": [[84, 266, 33, 16]], "vlak": [116, 240, 60, 40]})
	e.sporen("molspoor", [["mol", [[182, 176], [180, 204], [174, 234], [168, 262], [178, 292], [200, 308], [226, 312]]]], {"wanneer": ["niet", "zon_op"], "vlak": [164, 270, 50, 40], "sterk": 1.15})
	var q := g(150, 280)
	e.ding("das", [["das_molen", "das4", {"baan": [[42, -98], [32, -74], [24, -50], [16, -28], [2, -4], [-18, 20], [-44, 38], [-78, 50], [-112, 52], [-152, 42]], "breed": 5.5, "eind": [false, false]}]], q[0], q[1], {"ver": true, "schaduw": false, "vlak": [100, 270, 60, 60]})
	e.her("molshoop", {"d": -22})                                      # erop zit iemand: die staat ervoor
	q = g(72, 293)
	e.ding("hoopje", [["hoopje4", "hoopje", {}], ["hoopje4_puf#0", "hoopje", {"beeld": 1}], ["hoopje4_puf#1", "hoopje", {"beeld": 2}], ["hoopje4_puf#2", "hoopje", {"beeld": 3}]], q[0], q[1], {"ms": 140, "als": "klein_weg"})
	q = g(146, 246)
	e.ding("vuurvlieg", range(6).map(func(k): return ["vlieg4#%d" % k, "vlieg4", {"beeld": k}]), q[0], q[1], {"lus": 6, "ms": 170, "d": 30, "schaduw": false, "als": ["en", ["lot", "vos", "molen"], ["niet", "brom_in_bed"]]})

static func gegevens() -> Dictionary:
	return {
		"staan": {"hoop": [134 - 8, 82.5 - 8, 3], "bij_das": sta(176, 286, 2), "bij_plas": sta(128, 270, 2), "bij_steen": sta(84, 306, 2), "kijk": sta(202, 340, 2), "kijk_maatje": sta(144, 341, 2)},
		"eigen_zit": ["hoop"], "wissel": ["bij_das", "bij_plas", "bij_steen", "kijk", "kijk_maatje"], "samen": [["kijk", "kijk_maatje", "bij_das"], ["kijk", "kijk_maatje", "bij_plas"], ["kijk", "kijk_maatje", "bij_steen"]],
		"grapjes": [{"id": "hoopje", "ding": "hoopje", "geluid": "poef", "doet": [{"beeld": "hoopje4_puf#0", "ms": 140}, {"beeld": "hoopje4_puf#1", "ms": 160}, {"beeld": "hoopje4_puf#2", "ms": 180}, {"beeld": "hoopje4", "ms": 100}]}]}

const STANDEN := [
	{"naam": "nacht, voor de zon gezien is", "beeld": {"mutsbord": "mutsbord", "modder": "modder_ijs#0"}, "met": ["vuurvlieg"], "lamp": ["speler"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "het kleintje leest", "beeld": {"mutsbord": "mutsbord", "modder": "modder_ijs#1"}, "lamp": ["speler", "hoop"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["mol@slaap", "hoop", "leestA"]]},
	{"naam": "voor de das", "beeld": {"mutsbord": "mutsbord", "modder": "modder_ijs#0"}, "lamp": ["kijk", "bij_das"], "dieren": [["poes@speler", "kijk"], ["muis@komma", "kijk_maatje"], ["mol@slaap", "bij_das", "loopA"]]},
	{"naam": "bij de steen", "beeld": {"mutsbord": "mutsbord", "modder": "modder_ijs#0"}, "lamp": ["kijk", "bij_steen"], "dieren": [["hond@speler", "kijk"], ["muis@komma", "kijk_maatje"], ["mol@slaap", "bij_steen", "geeftA"]]},
	{"naam": "de ochtend, er ligt een hoopje", "licht": "dag", "beeld": {"mutsbord": "mutsbord", "modder": "modder_ijs#0"}, "met": ["hoopje"], "weg": ["sporen", "molspoor"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"]]}]
