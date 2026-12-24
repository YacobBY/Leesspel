# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het hol is een eigen plek (plekken/hol); hier staan alleen de toestanden en de kijkvellen. Donker (avond) tot de brieven gelezen zijn, daarna licht.
static func tabel() -> Dictionary: return {}
static func bouw(e) -> void:                                      # wat er niet staat is er dan ook echt niet: een leeg beeld vangt nog een tik
	e.her("kopje2", {"als": ["dal", "geheim", "kopje"]})
	e.her("bed_tekening", {"als": ["dal", "hoopje", "tekening"]})
	e.her("zak", {"als": ["niet", "boven"]})
static func gegevens() -> Dictionary:
	return {"niet_samen": ["kap_los"], "eigen_zit": ["steen"], "toestanden": {
		"zak": [{"als": "boven", "beeld": "leeg"}],
		"doos": [{"als": "brieven_gelezen", "beeld": "doos_leeg"}, {"als": "doos_open", "beeld": "doos_open"}],
		"kap_los": [{"als": ["niet", "brieven_gelezen"], "beeld": "leeg"}],
		"planken": [{"als": "woorden_thuis", "beeld": "planken_leeg"}],
		"plankje": [{"als": "naam_gelezen", "beeld": "plankje_leeg"}],
		"bezem": [{"als": "woorden_thuis", "beeld": "bezem_leeg"}],
		"mooiste": [{"als": ["dal", "hoopje", "lint"], "beeld": "mooiste_lint"}, {"als": ["dal", "hoopje", "tekening"], "beeld": "mooiste_tekening"}],
		"lichtje": [{"als": ["niet", ["dal", "geheim", "zwijg"]], "beeld": "lichtje_uit"}]}}
const STANDEN := [
	{"naam": "schemer: een lamp met een helm", "licht": "avond", "met": ["zak"], "weg": ["kap_los", "bed_tekening", "kopje2"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["mol@lamp", "lamp"]]},
	{"naam": "met je rug naar hem toe", "licht": "avond", "met": ["zak", "bed_tekening"], "weg": ["kap_los", "kopje2", "lichtje"], "beeld": {"doos": "doos_open", "mooiste": "mooiste_tekening"}, "dieren": [["hond@speler", "rug", "zit"], ["muis@komma", "maatje"], ["mol@lamp", [100, 58, 3]]]},
	{"naam": "licht: vijf hoeden", "licht": "dag", "met": ["zak", "kopje2"], "weg": ["bed_tekening"], "beeld": {"doos": "doos_leeg", "plankje": "plankje_leeg", "haak_1": "haak_punt", "haak_2": "haak_oren", "haak_3": "haak_hoog", "haak_4": "haak_kijker", "haak_5": "haak_imker"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["mol", "gast", "blijA"]]},
	{"naam": "alle woorden weer thuis", "licht": "dag", "weg": ["bed_tekening", "zak"], "beeld": {"doos": "doos_leeg", "plankje": "plankje_leeg", "planken": "planken_leeg", "bezem": "bezem_leeg", "mooiste": "mooiste_lint", "haak_2": "haak_oren"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]}]
