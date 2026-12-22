# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De zeven bewoners die alleen een praatje maken: ze wonen op de uitstapjes, veranderen niets aan de puzzels, en er staat er nooit meer
## dan een tegelijk (behalve op het feest).

const THUIS := {"holleboom": "beer", "zolder": "schaap", "grot": "schildpad"}
const NIEUW: Array[String] = ["beer", "schaap", "schildpad", "olifant", "pinguin", "leeuw", "wasbeer"]
const REGELS: Array[String] = ["regel1", "regel2", "regel3"]

var a: Aflevering

func _init() -> void:
	Staat.begin_opnieuw()
	Staat.boek = {}
	a = Aflevering.laad("aflevering1")
	a.begin("hond", 7)

func _wie(plek: String) -> Array:
	return a.dieren(plek).map(func(d: Dictionary) -> String: return d["id"])

func test_wie_waar_woont() -> void:
	for n in 5:                                              # 0 tot 3 regels gevonden, en dan de wind terug
		for i in mini(n, 3): Staat.zet(REGELS[i])
		if n == 4: Staat.zet("wind_terug")
		for plek: String in THUIS: gelijk(_wie(plek), [THUIS[plek]], "%s bij stand %d" % [plek, n])
		gelijk(_wie("kermis"), [["olifant"], ["pinguin"], ["olifant"], ["pinguin"], ["olifant"]][n], "kermis bij stand %d" % n)
		gelijk(_wie("vijver"), ["pinguin"] if n == 4 else [], "vijver bij stand %d" % n)
		gelijk(_wie("strand").has("leeuw"), n == 4, "Krul komt alleen op het feest, stand %d" % n)

func test_op_het_feest_staan_twee_achteraan() -> void:
	Staat.zet("wind_terug")
	for id: String in ["leeuw", "wasbeer"]:
		var d: Dictionary = a.dieren("strand").filter(func(q: Dictionary) -> bool: return q["id"] == id)[0]
		waar(d.has("x") and d.has("z"), id + " heeft een eigen plaats")
		gelijk(d["gesprek"], "feest", id + " begint het feest, net als ieder ander")
	Staat.zet("feest_klaar")
	for id: String in ["leeuw", "wasbeer"]:
		gelijk(a.dieren("strand").filter(func(q: Dictionary) -> bool: return q["id"] == id)[0]["gesprek"], id, id + " vertelt daarna iets over zichzelf")

func test_een_praatje_verandert_niets_en_de_tweede_keer_is_anders() -> void:
	for id in NIEUW:
		var g: Dictionary = a.gegevens["gesprekken"][id]
		for k: String in g["knopen"]:
			waar(not g["knopen"][k].has("dan"), "%s.%s heeft geen gevolgen" % [id, k])
			for c: Dictionary in g["knopen"][k].get("kies", []): waar(not c.has("dan"), "%s.%s.%s heeft geen gevolgen" % [id, k, c["id"]])
		gelijk(a.begin_knoop(id), "hallo", id + " stelt zich voor")
		a.knoop(id, "hallo")
		gelijk(a.begin_knoop(id), "weer", id + " kent je nu")
		var eerst := a.kaartjes(id, "hub").map(func(c: Dictionary) -> String: return c["id"])
		waar(eerst.size() in [2, 3] and eerst[-1] == "dag", "%s: twee of drie kaartjes, het laatste sluit (%s)" % [id, eerst])
		a.kies(id, "hub", eerst[0])
		waar(a.kaartjes(id, "hub").map(func(c: Dictionary) -> String: return c["id"]) != eerst, id + ": daarna liggen er andere kaartjes")
		for v: String in a.gegevens["voorwerpen"]:
			Staat.pak(v)
			waar(a.begin_knoop(id, v) != "", "%s zegt iets over %s" % [id, v])
			Staat.leg_weg(v)

func test_een_zin_voor_jouw_dier() -> void:
	for q: Array in [["poes", 4], ["hond", 3]]:
		a.begin(q[0], 7)
		gelijk(a.knoop("leeuw", "hallo")["zeg"].size(), q[1], "Krul tegen een %s" % q[0])
		gelijk(a.knoop("flap", "hallo")["zeg"].size(), 4 if q[0] == "hond" else 3, "Flap tegen een %s" % q[0])
