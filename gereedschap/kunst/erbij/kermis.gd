# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kermis in aflevering 2: een paal van de lijn, het omgewaaide hek naast de weg naar het perron, en na het slot duizend lampjes.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const LEVEND := ["feestlampjes"]
const REGELS := {"alle": {"bomen": M.BOMEN}}

static func tabel() -> Dictionary: return M.tabel().merged({"hek_om": hek_om, "feestlampjes": feestlampjes})

static func bouw(e) -> void:
	var p := {"links": [-24, -12], "rechts": [66, -14]}
	e.ding("paal", [["paal_kermis", "paal", p], ["paal_kermis_blad", "paal", p.merged({"blad": true})]], 8, 68, {"schaduw": ["paalvorm"]})
	e.ding("hek", [["hek", "hek_om", {}]], 31, 83, {"d": -14})
	e.ding("feestlampjes", [["feestlampjes#0", "feestlampjes", {"beeld": 0}], ["feestlampjes#1", "feestlampjes", {"beeld": 1}]], 21, 63, {"lus": 2, "ms": 520, "d": 60, "als": "kermis_licht", "schaduw": false, "gloed": true})

static func gegevens() -> Dictionary: return {"blok_ook": [], "niet_samen": ["feestlampjes"]}

const STANDEN := [
	{"naam": "Ebbe durft niet", "kleur": "dof", "beeld": {"paal": "paal_kermis_blad"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast"]]},
	{"naam": "na het slot, de lampjes aan", "kleur": "rood", "avond": true, "beeld": {"kermisbord": "kermisbord_licht"}, "met": ["feestlampjes"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast"]]}]

## Een houten hek dat plat ligt, half in het gras: twee liggers met zes latten, een lat is los.
static func hek_om(_p := {}) -> Array:
	var v: Array = []
	for z in [-4, 3]: Vorm.bx(v, -11, 0, z, 23, 1, 2, Palet.HOUT[4])
	for i in 6:
		var x := -10 + i * 4
		if i == 4: continue
		Vorm.bx(v, x, 1, -8, 2, 1, 15, Palet.WITHOUT[0])
		Vorm.bx(v, x, 1, -9, 1, 1, 1, Palet.WITHOUT[1])
		Vorm.verf(v, x, x + 1, 1, 1, 6, 6, Palet.WITHOUT[3])
	Vorm.tak(v, Vector3(5, 1, 7), Vector3(13, 3, -3), 0.7, Palet.WITHOUT[1])
	for q in [[-12, 5], [-7, 6], [1, 7], [9, -8], [13, 2], [-3, -9]]: Vorm.bx(v, q[0], 0, q[1], 1, 3, 1, Palet.GRAS[3])
	return v

## Snoeren vol lampjes, van het bord naar de paal, de wagen en de draaimolen. beeld 0 en 1 knipperen om en om.
static func feestlampjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = []
	for q: Array in [[-2, -52, -40, -66, 8], [2, -52, 74, -92, 14], [0, -50, -18, 48, 6], [74, -92, 150, -66, 12], [150, -66, 206, 20, 18]]:
		lijst.append([M.draad(q[0], q[1], q[2], q[3], q[4], Palet.LILA[4]), 0, 0])
		var n := maxi(2, int(Vector2(q[2] - q[0], q[3] - q[1]).length() / 9.0))
		for i in range(1, n + 1):
			var t := float(i) / n
			var aan := (i + k) % 2 == 0
			var kl := {"a": Palet.LICHT, "b": Palet.LICHT_D if aan else [Palet.ROZE[2], Palet.MINT[2], Palet.BLAUW[2]][i % 3], "h": Palet.LILA[5]}
			lijst.append([Teken.vel([".h.", "aab", "abb", ".b."] if aan else [".h.", ".b.", "bab", ".b."], kl, -1, 0), roundi(lerpf(q[0], q[2], t)), roundi(lerpf(q[1], q[3], t) + sin(PI * t) * q[4])])
	return M.samen(lijst)
