# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alleen het bord: de eerste regel is weg, en er staat een krasje (een poot en een hart).
const M := preload("res://erbij6/_modellen.gd")
static func tabel() -> Dictionary: return {}
static func bouw(e) -> void: M.krasje(e, "radenbord")
static func gegevens() -> Dictionary: return {"toestanden": M.krasstand(["radenbord"])}
const STANDEN := [{"naam": "leeg bord", "beeld": {"radenbord": "radenbord_kras"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]}]
