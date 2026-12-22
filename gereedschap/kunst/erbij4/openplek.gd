# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De open plek in aflevering 4: de grote poten van Brom lopen van het bos tot de deur van de holle boom.
const N := preload("res://erbij4/_modellen.gd")
const LEVEND := N.LEVEND
const REGELS := {"alle": {"laat": ["vlieg4"]}}
static func tabel() -> Dictionary: return N.tabel()
static func bouw(e) -> void:
	e.sporen("sporen", [["beer", [[132, 358], [130, 322], [138, 288], [156, 262], [182, 244], [206, 226], [232, 210], [262, 198]]]], {"wanneer": ["niet", "zon_op"], "vlak": [126, 240, 60, 60]})
	var q: Vector2 = e.p.voxel(103, 232)
	e.ding("vuurvlieg", range(6).map(func(k): return ["vlieg4#%d" % k, "vlieg4", {"beeld": k}]), q.x, q.y, {"lus": 6, "ms": 170, "d": 30, "schaduw": false, "als": ["en", ["lot", "vos", "openplek"], ["niet", "brom_in_bed"]]})
static func gegevens() -> Dictionary: return {}
const STANDEN := [
	{"naam": "nacht, hier ligt Vos", "lamp": ["speler"], "met": ["vuurvlieg"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de ochtend", "licht": "dag", "weg": ["sporen"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]}]
