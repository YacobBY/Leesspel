# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijver in aflevering 2: een paal van de lijn naast het pad naar het bos, en de vlaggetjes van het feest, verwaaid in de wilg.
const M := preload("res://erbij/_modellen.gd")
const LEVEND := ["vlagsnoer"]
const REGELS := {"alle": {"bomen": M.BOMEN}}
static func tabel() -> Dictionary: return M.tabel()

static func bouw(e) -> void:
	var p := {"links": [-34, -20], "rechts": [24, -10], "zak": 9.0}
	e.ding("paal", [["paal_vijver", "paal", p], ["paal_vijver_blad", "paal", p.merged({"blad": true})]], 127, 68, {"schaduw": ["paalvorm"]})
	e.ding("vlaggetjes", [["vlaggetjes_wilg", "vlagsnoer", {"punten": [[-43, -44], [-20, -70], [12, -62], [40, -34]], "zak": 9.0}]], 38, 6, {"d": 4, "schaduw": false})

static func gegevens() -> Dictionary: return {}

const STANDEN := [
	{"naam": "Vries heeft het warm", "kleur": "dof", "beeld": {"stronk": "stronk_blad#0", "paal": "paal_vijver_blad"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]},
	{"naam": "na K1, de egel staat op", "kleur": "goud", "beeld": {"stronk": "stronk_blad#3"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]},
	{"naam": "avond", "kleur": "goud", "avond": true, "beeld": {"stronk": "stronk_blad#0"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]}]
