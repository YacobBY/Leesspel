# SPDX-License-Identifier: GPL-3.0-or-later
## Wat er van de wagon op het kijkvel van aflevering 2 komt (erbij/vel.gd).
const BORD := {"bord_a": "bord_a#0"}
const STANDEN := [
	{"naam": "avond, hij komt aan", "kleur": "goud", "avond": true, "beeld": {"naambord": "naambord_leeg"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast2"]]},
	{"naam": "ochtend, soep", "kleur": "goud", "beeld": BORD, "met": ["steen", "blikje_plank", "klusser"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"], ["wasbeer", "gast2"]]},
	{"naam": "rood, langs", "kleur": "rood", "beeld": {"bord_a": "bord_a#0", "deur": "deur_rood"}, "met": ["steen", "blikje_plank", "snor"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]},
	{"naam": "roze, blad", "kleur": "roze", "beeld": {"bord_a": "bord_a#0", "deur": "deur_roze"}, "met": ["steen", "blikje_plank", "bladkring"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "winter", "jaar": "winter", "beeld": {"raam": "raam_sneeuw", "bord_a": "bord_a#0"}, "met": ["steen", "blikje_plank"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"]]},
	{"naam": "lente", "jaar": "lente", "beeld": {"bord_a": "bord_a#0"}, "met": ["steen", "blikje_plank"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "zomer", "jaar": "", "beeld": {"bord_a": "bord_a#0"}, "met": ["steen", "blikje_plank"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["beer", "gast"]]}]
