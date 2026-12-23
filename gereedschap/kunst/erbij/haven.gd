# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er na aflevering 2 in de haven blijft: een paal van de praatlijn op de kade. (In aflevering 2 zelf is de haven een eigen plek: plekken/haven_kade.)
const M := preload("res://erbij/_modellen.gd")
const REGELS := {"alle": {"bomen": M.BOMEN}}
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void: M.zet_paal(e, "paal_haven", {"links": [-34, -4], "rechts": [40, -20], "zak": 5.0}, 79, 27, false)
static func gegevens() -> Dictionary: return {"blok_ook": ["paal"]}
const STANDEN := [{"naam": "wat er blijft", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]}]
