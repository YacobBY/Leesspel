# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er na aflevering 2 bij de vijver blijft: een paal van de praatlijn naast het pad naar het bos.
const M := preload("res://erbij/_modellen.gd")
const REGELS := {"alle": {"bomen": M.BOMEN}}
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void: M.zet_paal(e, "paal_vijver", {"links": [-34, -20], "rechts": [24, -10], "zak": 9.0}, 127, 68, false)
static func gegevens() -> Dictionary: return {}
const STANDEN := [{"naam": "wat er blijft", "kleur": "goud", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]}]
