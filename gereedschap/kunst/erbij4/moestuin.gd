# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De moestuin in aflevering 4: hier slaapt Knol, half uit de opening van haar tent van bonen. Er komt alleen een kleedje bij, voor de opening op de sneeuw. Speler, maatje en gast staan iets
## anders dan in de andere afleveringen, zodat de slaper voor de tent er alleen staat.
const N := preload("res://erbij4/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel().merged({"tentmat": tentmat})

static func bouw(e) -> void:
	e.ding("tentmat", [["tentmat", "tentmat", {}]], 90, 126, {"ver": true, "schaduw": false})
	e.her("tuinbord", {"x": 128.0, "z": 104.0})                        # een stap opzij: hier staan nu drie dieren

static func gegevens() -> Dictionary:
	return {"staan": {"speler": [104, 94, 0], "maatje": [96.5, 75, 3], "gast": [113.5, 62.5, 3], "tent": [88, 125, 0], "bij_tent": [80, 107, 1], "bij_sla": [127, 78, 0], "kijk": [104, 94, 0], "kijk_maatje": [96.5, 75, 3]}, "eigen_zit": ["tent"], "wissel": ["bij_tent", "bij_sla", "gast2", "kijk", "kijk_maatje"],
		"samen": [["speler", "maatje", "bij_tent"], ["speler", "maatje", "bij_sla"], ["speler", "maatje", "gast"]]}

const STANDEN := [
	{"naam": "Knol komt thuis", "lamp": ["speler", "bij_tent"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "bij_tent"]]},
	{"naam": "ze slaapt", "lamp": ["speler", "tent"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "tent", "slaaptA"]]},
	{"naam": "niet op de sla", "lamp": ["speler", "bij_sla"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "bij_sla"]]},
	{"naam": "de zon is op", "licht": "dag", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "tent", "juichA"]]}]

## Een geruit kleedje met een kussen, uit de tent getrokken.
static func tentmat(_p := {}) -> Array:
	var v: Array = []
	for x in range(-9, 10):
		for z in range(-8, 9):
			var rand := absi(x) == 9 or absi(z) == 8
			var ruit := posmod(x, 5) == 0 or posmod(z, 5) == 0
			v.append({"x": x, "y": 0, "z": z, "k": Palet.ROOD[3] if rand and (x + z) % 2 == 0 else (Palet.ROOD[1] if ruit else Palet.WITHOUT[0])})
	return v
