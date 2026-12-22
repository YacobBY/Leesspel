# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grot in aflevering 4: er komt niets bij. Het gat van de slaper met de muts is leeg; het roept alleen terug.
const N := preload("res://erbij4/_modellen.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel()
static func bouw(_e) -> void: pass
static func gegevens() -> Dictionary:
	return {"grapjes": [{"id": "gat", "ding": "gat", "geluid": "hee", "zin": "Hallo, hallo, hallo!", "doet": [{"wacht": 420}, {"geluid": "hee"}, {"wacht": 420}, {"geluid": "hee"}, {"wacht": 400}],
		"derde_zin": "Niemand thuis, thuis, thuis.", "derde": [{"wacht": 700}, {"geluid": "hee"}, {"wacht": 900}, {"deeltjes": "stof"}, {"wacht": 400}]}]}
const STANDEN := [
	{"naam": "Schildje is wakker", "licht": "avond", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"]]}]
