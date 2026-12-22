# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alleen het bord: de eerste regel is weg, en er staat een krasje (een poot en een hart).
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return {}
static func bouw(e) -> void: M.krasje(e, "zolderbrief")
static func gegevens() -> Dictionary: return {"toestanden": M.krasstand(["zolderbrief"])}
const STANDEN := [{"naam": "leeg bord", "beeld": {"zolderbrief": "zolderbrief_kras"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]}]
