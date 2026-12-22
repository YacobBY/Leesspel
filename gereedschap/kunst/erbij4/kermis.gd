# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kermis in aflevering 4: de kleine sporen, van het perron langs het bord naar de markt. En woont Vries hier (dal.sneeuw = tent), dan slaapt hij: door de kier zie je een lichtje en de punt van een muts.
const N := preload("res://erbij4/_modellen.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel()
static func bouw(e) -> void:
	e.sporen("molspoor", [["mol", [[2, 172], [34, 190], [60, 208], [84, 236], [112, 262], [150, 272], [190, 262], [228, 248], [268, 246]]]], {"wanneer": ["niet", "zon_op"], "vlak": [92, 240, 60, 40], "sterk": 1.15})
	N.vries(e, 217, 142, 40, "tent")
static func gegevens() -> Dictionary: return {"grapjes": [N.vriesgrap("tent")]}
const STANDEN := [
	{"naam": "nacht, Vries slaapt in de tent", "met": ["sneeuwplek", "sneeuwwolk", "vries"], "lamp": ["speler"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de ochtend", "licht": "dag", "met": ["sneeuwplek", "sneeuwwolk"], "weg": ["molspoor", "vries"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"]]}]
