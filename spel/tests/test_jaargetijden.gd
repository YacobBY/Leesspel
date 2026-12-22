# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Herfst, winter en lente: elk plaatje laadt op dezelfde maat, wat er dan niet is (uit.json) is ook echt weg, en geen verhaal heeft het nodig.

func test_elke_plek_in_elk_jaargetijde() -> void:
	for id: String in Platen.plekken():
		Platen.zet_jaar("zomer")
		var maat := {}
		for f: String in ["achter", "voor", "avond", "dingen"]:
			var t := Platen.beeld(id, f)
			maat[f] = t.get_size() if t != null else Vector2.ZERO
		for j: String in ["herfst", "winter", "lente"]:
			Platen.zet_jaar(j)
			var uit: Array = Platen._json("res://jaargetijden/uit.json").get(j, {}).get(id, [])
			for f: String in maat:
				var t := Platen.beeld(id, f)
				waar((t.get_size() if t != null else Vector2.ZERO) == maat[f], "%s in de %s: %s heeft de maat van de zomer" % [id, j, f])
			var p := Platen.plek(id)
			for d: Dictionary in p["dingen"]:
				waar(not d["id"] in uit, "%s in de %s: %s is weg" % [id, j, d["id"]])
				for n: String in d["beeld"]: waar(Platen.ding(id, n) != null, "%s in de %s: plaat %s" % [id, j, n])
			for g: Dictionary in p["grapjes"]: waar(not g.get("ding", "") in uit, "%s in de %s: grapje %s is weg" % [id, j, g["id"]])
			waar(p["grapjes"].size() >= 4, "%s in de %s: nog minstens vier grapjes" % [id, j])
	Platen.zet_jaar("")

func test_het_jaargetijde_staat_op_een_plek() -> void:
	var h := await hoofd()
	Staat.boek = {}
	Platen.zet_jaar("winter")
	gelijk(Platen.in_jaar("res://plekken/vijver/achter.png"), "res://jaargetijden/winter/vijver/achter.png", "de vijver in de winter")
	gelijk(Platen.in_jaar("res://beeld/gemeen.png"), "res://beeld/gemeen.png", "wat geen jaargetijde kent blijft gewoon")
	await h.ga("wereld", {"plek": "vijver", "speler": "hond@speler", "maatje": "muis@komma"})
	gelijk(h.scherm._leven.stand()["jaargetijde"], "winter", "het kleine leven weet het ook")
	waar(not Platen.plek("vijver")["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == "kikker"), "geen kikker op het ijs")
	Platen.zet_jaar("zomer")
	waar(Platen.plek("vijver")["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == "kikker"), "en in de zomer weer wel")
	gelijk(Platen.jaargetijde(), "zomer", "zomer heet zomer")
	ruim_op()                                              # anders loopt deze vijver door onder de proeven die volgen
