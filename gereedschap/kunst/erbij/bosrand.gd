# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bosrand in aflevering 2: Kluit graaft vierkante kuilen met een vlaggetje; het ronde hoopje ernaast is van iemand anders. Vlaggetjes van het feest in de reuzenboom.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const LEVEND := ["vlagsnoer"]
const REGELS := {"alle": {"bomen": M.BOMEN}}
static func tabel() -> Dictionary: return M.tabel().merged({"kuil": kuil})

static func bouw(e) -> void:
	e.ding("paal", [["paal_bosrand", "paal", {"links": [-24, -10], "rechts": [70, -30], "zak": 9.0}]], 50, 106, {"schaduw": ["paalvorm"]})
	e.ding("kuil", [["kuil", "kuil", {"lepel": true}]], 121, 98, {"d": -7})
	e.ding("kuil_b", [["kuil_b", "kuil", {"vlag": 1}]], 70, 52, {"d": -7})
	e.ding("hoopje", [["hoopje", "hoopje", {}], ["hoopje_puf#0", "hoopje", {"beeld": 1}], ["hoopje_puf#1", "hoopje", {"beeld": 2}], ["hoopje_puf#2", "hoopje", {"beeld": 3}], ["hoopje_oog", "hoopje", {"beeld": 4}]], 110, 125, {"atlas": "dal", "ms": 140, "blok": [105, 120, 115, 130]})
	e.ding("vlaggetjes", [["vlaggetjes_boom", "vlagsnoer", {"punten": [[-96, -10], [-70, -34], [-36, -22], [-6, -40]], "zak": 9.0}]], 40, 14, {"y": 34, "d": 60, "schaduw": false})

static func gegevens() -> Dictionary: return {"blok_ook": ["kuil", "kuil_b", "hoopje"]}

const STANDEN := [
	{"naam": "Kluit graaft", "kleur": "dof", "beeld": {"ladder": "ladder_neer"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast"]]},
	{"naam": "rood", "kleur": "rood", "beeld": {"ladder": "ladder_neer"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast"]]},
	{"naam": "avond", "kleur": "goud", "avond": true, "beeld": {"ladder": "ladder_neer"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast"]]}]

## Een vierkante kuil met rechte randen en een vlaggetje op een stokje. lepel: er ligt een lepel naast.
static func kuil(p := {}) -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-7, 8):
			var a := maxi(absi(x), absi(z))
			if a == 7: Vorm.bx(v, x, 0, z, 1, 2, 1, Palet.AARDE[1 + Ruis.heel(x, z, 3) % 2])
			elif a == 6: Vorm.bx(v, x, 0, z, 1, 1, 1, Palet.AARDE[2])
			else: Vorm.bx(v, x, 0, z, 1, 1, 1, Color("#6A4E49") if x < -2 or z < -2 else (Palet.AARDE[4] if x + z > 5 else Color("#775750")))
	# het zand ernaast, net zo recht aangeklopt
	Vorm.bx(v, -7, 0, -12, 9, 3, 4, Palet.AARDE[2])
	Vorm.verf(v, -7, 1, 2, 2, -12, -9, Palet.AARDE[1])
	Vorm.bx(v, 7, 0, -7, 1, 17, 1, Palet.HOUT[4])
	var kl: Array = Palet.ROOD if p.get("vlag", 0) == 0 else Palet.BLAUW
	for j in 5: Vorm.bx(v, 8, 12 + j, -7, 7 - absi(j - 2) * 2, 1, 1, kl[2] if j != 0 else kl[3])
	if p.get("lepel", false):
		for i in 7: Vorm.bx(v, 1 + i, 0, 10 - i / 3, 1, 1, 1, Palet.STEEN[1])
		Vorm.ell(v, 9, 0.6, 7.6, 1.9, 0.9, 1.5, Palet.STEEN[1])
		Vorm.verf(v, 9, 9, 0, 1, 7, 8, Palet.STEEN[3])
	return v
