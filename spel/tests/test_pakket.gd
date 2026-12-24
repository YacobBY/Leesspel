# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Pakketten: de lijst klopt met wat er is, een pakket gaat open en dan is wat er eerst niet was er wel, en de berichten van de pagina.

func _lijst() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(Pakket.LIJST))

func test_de_lijst() -> void:
	var l := _lijst()
	for id: String in l["afleveringen"]:
		for n: String in l["afleveringen"][id]: waar(l["pakketten"].has(n), "%s: pakket %s bestaat" % [id, n])
	gelijk(Pakket.van("aflevering1"), [], "aflevering 1 heeft niets nodig")
	waar(Pakket.van("aflevering2").has("p-afl2"), "aflevering 2 wel")
	gelijk([Pakket.van_vorm("slee"), Pakket.van_vorm("race"), Pakket.van_vorm("kaart"), Pakket.van_vorm("")], [["p-afl3"], ["p-spelletjes"], [], []], "waar de code van een speelvorm zit")
	for v: String in l["vormen"]: waar(l["pakketten"].has(l["vormen"][v]["pakket"]) and Hoofd.bestaat(v), "%s: de vorm en zijn pakket bestaan" % v)
	waar(Pakket.op_toestel("aflevering1") and Pakket.op_toestel("aflevering2"), "in de editor staat alles er")
	waar(await Pakket.zorg(["p-dal"]), "en zorg() is dan meteen klaar")

## Maakt een pakket zoals gereedschap/spel/pakket.gd, opent het, en kijkt of een leeg antwoord van daarvoor weg is.
func test_openen_en_lege_antwoorden_vergeten() -> void:
	gelijk(Platen.plek("proefplek"), {}, "die plek is er nog niet")
	waar(not Platen.heeft("proefvel", "x"), "en dit vel ook niet")
	waar(Platen.beeld("proefplek") == null, "geen beeld")
	var tmp := "user://p_proef"
	for f: Array in [["plek.json", '{"id": "proefplek", "naam": "Proef", "dingen": []}'], ["vel.json", '{"platen": {"x": {"x": 0, "y": 0, "b": 1, "h": 1, "dx": 0, "dy": 0}}}'],
			["geluid.json", '{"geluiden": {"proefplop": ["grap", 1]}, "muziek": {"proefwals": {"duur": 3.0, "delen": ["a"]}}, "weer": {"regen": {"sfeer": "water", "los": ["druppel"]}}, "bestanden": []}']]:
		var w := FileAccess.open(tmp + "_" + f[0], FileAccess.WRITE)
		w.store_string(f[1])
		w.close()
	var p := PCKPacker.new()
	p.pck_start(tmp + ".pck")
	p.add_file("res://plekken/proefplek/plek.json", tmp + "_plek.json")
	p.add_file("res://beeld/proefvel.json", tmp + "_vel.json")
	p.add_file("res://geluid/geluid_proef.json", tmp + "_geluid.json")
	p.flush()
	var los := FileAccess.get_file_as_bytes(tmp + ".pck")
	waar(not Pakket.maak_open("p-stuk", PackedByteArray([1, 2, 3])), "drie bytes zijn geen pakket")
	var weer: Dictionary = Geluid._lijst.get("weer", {}).duplicate()      # het proefpakket heeft eigen regen
	waar(Pakket.maak_open("p-proef", los.compress(FileAccess.COMPRESSION_GZIP)), "door gzip gaat het open")
	gelijk(Platen.plek("proefplek").get("naam"), "Proef", "nu is de plek er")
	waar(Platen.heeft("proefvel", "x"), "en het vel")
	waar(Geluid.bestaat("proefplop") and Geluid._muziek.gegevens.has("proefwals"), "zijn geluid doet mee")
	waar(Pakket._open.has("p-proef") and not Pakket._open.has("p-stuk"), "alleen dit staat als open")
	Geluid._lijst["weer"] = weer

func test_wat_de_pagina_zegt() -> void:
	Pakket.vraag_kas()
	gelijk(Brug.verstuurd[-1]["soort"], "pakketten", "de vraag")
	Brug.ontvang(JSON.stringify({"soort": "pakketten", "heb": ["p-dal"], "net": false}))
	waar(Pakket.in_kas.has("p-dal") and not Pakket.in_kas.has("p-afl2") and not Pakket.net, "wat er ligt, en geen internet")
	Brug.ontvang(JSON.stringify({"soort": "pakket", "naam": "p-afl2.pck.gz", "binnen": 50, "totaal": 200}))
	gelijk(Pakket._deel["p-afl2"], 0.25, "een kwart binnen")
	Brug.ontvang(JSON.stringify({"soort": "pakket_vol", "naam": "p-dal.pck.gz"}))
	waar(Pakket.vol and not Pakket.in_kas.has("p-dal"), "het past niet op dit toestel")
	Pakket.vol = false
	Pakket.net = true
	Pakket.in_kas = {}

func test_erbij_op_een_plek() -> void:
	Platen.leg_erbij()
	var was := Platen.plek("markt")
	var n: int = was["dingen"].size()
	Platen.leg_erbij("markt", {"weg": ["put"], "dingen": [{"id": "koekje", "atlas": "gemeen", "beeld": ["koek"], "plaat": "koek", "x": 46, "z": 92}],
		"blok": [[1, 2, 3, 4], null], "staan": {"gast2": [60, 96, 0]}, "grapjes": [{"id": "haan", "ding": "haan", "zin": "Ik wijs."}, {"id": "koekje", "ding": "koekje", "zin": "Puf."}]})
	var p := Platen.plek("markt")
	gelijk(p["dingen"].size(), n, "een weg en een erbij")
	waar(not p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == "put"), "de put is weg")
	waar(Platen.ding("markt", "koek") != null and Platen.ding("markt", "koek").tex.atlas == Platen.plaat("gemeen", "koek").tex.atlas, "de plaat komt uit zijn eigen vel")
	gelijk(p["staan"]["gast2"], [60, 96, 0], "een staplek erbij")
	waar(p["blok"].has([1.0, 2.0, 3.0, 4.0]) or p["blok"].has([1, 2, 3, 4]), "een blok erbij")
	gelijk(p["grapjes"].filter(func(g: Dictionary) -> bool: return g["id"] == "haan").map(func(g: Dictionary) -> String: return g["zin"]), ["Ik wijs."], "hetzelfde grapje met een andere zin, niet twee keer")
	Platen.leg_erbij()
	gelijk(Platen.plek("markt")["dingen"].size(), n, "terug naar gewoon")
	waar(Platen.plek("markt")["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == "put"), "de put staat er weer")

func test_het_eigen_wijsje() -> void:
	Geluid._rij.clear()
	Staat.stel_in("muziek", true)
	gelijk(Geluid.eigen("lhmhl", "put"), 5 * Geluid.WIJSJE_MS, "vijf noten")
	gelijk(Geluid._rij.size(), 5, "in de rij")
	waar(Geluid._rij[0][2] < Geluid._rij[2][2] and Geluid._rij[2][2] < Geluid._rij[1][2] and Geluid._rij[0][2] == Geluid._rij[4][2], "laag, midden, hoog")
	for k: String in Geluid.KLANK: waar(Geluid._geluid(Geluid.KLANK[k][0] + ("l" if Geluid.KLANK[k][0].ends_with("_") else "")) != null, "de klank %s bestaat" % k)
	Geluid.zwijg()
	Geluid._rij.clear()
