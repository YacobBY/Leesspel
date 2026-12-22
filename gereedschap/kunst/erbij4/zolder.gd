# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zolder in aflevering 4 (uitstapje): woont Vries hier (dal.sneeuw = kist), dan slaapt hij in de kist vol sneeuw, met een lichtje aan.
const N := preload("res://erbij4/_modellen.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel()
static func bouw(e) -> void: N.vries(e, 176, 228, 60, "kist")
static func gegevens() -> Dictionary: return {"grapjes": [N.vriesgrap("kist")]}
const STANDEN := [{"naam": "nacht, Vries slaapt in de kist", "met": ["sneeuwplek", "sneeuwwolk", "vries"], "lamp": ["speler"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]}]
