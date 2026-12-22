# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bijenwei in aflevering 5: de imker woont er nu en Brom weet niet wat hij moet met een hele dag. De mol op de hoop is zijn imkerhoed kwijt (die ligt bij het bord van Knol).
const M := preload("res://erbij5/_modellen.gd")
const Wei := preload("res://plekken/bijenwei/modellen.gd")
const Helm := preload("res://kern/mol_helm.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const WEG := []
const LEVEND := ["mol5"]
static func tabel() -> Dictionary: return M.tabel().merged({"mol5": mol})

static func bouw(e) -> void:
	e.los("mol", [["mol_kaal#0", "mol5", {"beeld": 0}], ["mol_kaal#1", "mol5", {"beeld": 1}], ["mol_kaal#2", "mol5", {"beeld": 2}], ["mol_kaal#3", "mol5", {"beeld": 3}]])

static func gegevens() -> Dictionary:
	return {"staan": {"gast2": [71, 95, 0]}, "grapjes": [
		{"id": "mol", "ding": "mol", "geluid": "grind", "zin": "Zijn de bijen al weg?",
			"doet": [{"beeld": "mol#1", "ms": 200}, {"beeld": "mol#0", "ms": 150}, {"beeld": "mol#1", "ms": 200}, {"beeld": "mol_kaal#0", "ms": 450}, {"beeld": "mol_kaal#1", "ms": 900}, {"beeld": "mol_kaal#2", "ms": 700}, {"geluid": "oei"}, {"beeld": "mol_kaal#0", "ms": 200}, {"beeld": "mol#0", "ms": 100}],
			"derde_zin": "Ik ben ook een imker. Vandaag zonder hoed.",
			"derde": [{"beeld": "mol#1", "ms": 200}, {"beeld": "mol_kaal#0", "ms": 400}, {"beeld": "mol_kaal#1", "ms": 700}, {"geluid": "klop"}, {"beeld": "mol_kaal#3", "ms": 260}, {"beeld": "mol_kaal#1", "ms": 260}, {"beeld": "mol_kaal#3", "ms": 1300}, {"beeld": "mol_kaal#0", "ms": 160}, {"geluid": "poef"}, {"deeltjes": "stof"}, {"beeld": "mol#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "de imker en Brom", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["poes@imker", "gast"], ["beer", "gast2"]]},
	{"naam": "een imker zonder hoed", "beeld": {"mol": "mol_kaal#1"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["poes@imker", "gast"]]},
	{"naam": "avond", "avond": true, "nat": true, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["poes@imker", "gast"]]}]

## De mol met alleen zijn blauwe helm. 0 net boven de rand, 1 hij kijkt, 2 hij kijkt de andere kant op, 3 hij klopt op zijn helm.
static func mol(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = Wei.mol({"beeld": 1 if k else 0})
	var y: int = -2 if k == 0 else 4
	var m: Array = []
	Vorm.ell(m, 0, 4 + y, 0, 4.6, 7.0, 4.6, Palet.GROT[2], {"e": 2.6})
	Vorm.ell(m, 3.8, 3 + y, 0, 1.9, 2.0, 3.2, Palet.GROT[0], {"e": 2.4})
	Vorm.ell(m, 5.8, 4 + y, 0, 1.4, 1.2, 1.4, Palet.ROZE[2], {"e": 2.4})
	for z in [-3, 3]:
		for q in [0, 1]: Vorm.oog(m, 6 + y, z - q * signi(z), 3, Palet.WITHOUT[0])
		Vorm.oog(m, 6 + y, z - signi(z), 2)
	if k > 0:
		for z in [-7, 5]: if not (k == 3 and z == 5): Vorm.bx(m, 3, 4, z, 3, 2, 3, Palet.ROZE[1])
	if k == 3:
		Vorm.tak(m, Vector3(1, 7, 5), Vector3(2, 17, 6), 0.7, Palet.GROT[2])
		Vorm.bx(m, 1, 18, 4, 3, 2, 3, Palet.ROZE[1])
	Helm.vox(m, -0.2, 10 + y, 0, 5.0)
	if k == 2: m = Vorm.draai(m)
	for q in m: if q["y"] >= 4: v.append(q)
	return v
