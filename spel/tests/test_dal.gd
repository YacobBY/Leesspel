# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het geheugen van het dal (kern/dal.gd) en de opslag van versie 3 (kern/staat.gd): wat blijft, wat gaat mee, en wat er met een oude opslag gebeurt.

func _schoon(aflevering := "", opnieuw := false) -> void:
	Dal.dwing = {}
	Staat.wis_alles()
	if aflevering != "": Staat.verhaal = {"aflevering": aflevering, "speler": "hond", "opnieuw": opnieuw}

## Een nummer bij een verhaal dat er nog niet is: de lijst van afleveringen even langer.
func _met_nummers() -> Array[Dictionary]:
	Aflevering.lijst()
	var was := Aflevering._alle.duplicate()
	for i in range(2, 7): if not Aflevering._alle.any(func(a: Dictionary) -> bool: return a["id"] == "aflevering%d" % i): Aflevering._alle.append({"id": "aflevering%d" % i, "nummer": i, "titel": ""})
	return was

func test_elke_waarde_heen_en_terug() -> void:
	_schoon()
	for naam: String in Dal.namen():
		var d: Dictionary = Dal.lijst()["waarden"][naam]
		var gewoon := str(d["gewoon"])
		gelijk(Dal.waarde(naam), gewoon, naam + " gewoon")
		waar(not Dal.gekozen(naam), naam + ": nog niets gekozen")
		var alle: Array = d["uit"] if d.has("uit") else ["mmmmm", "hhhhh"]
		if d.has("delen"):
			alle = [""]
			for deel: Dictionary in d["delen"]:
				var nieuw := []
				for begin: String in alle: for w: String in deel: nieuw.append((begin + "_" if begin != "" else "") + w)
				alle = nieuw
				waar(deel.keys().all(func(w: String) -> bool: return not w.contains("_")), naam + ": een deel zonder streepje")
		for w: String in alle:
			waar(Dal.zet(naam, w), "%s:%s mag" % [naam, w])
			gelijk(Dal.waarde(naam), w, naam)
			waar(Dal.gekozen(naam), naam + " gekozen")
			waar(Dal.tekst(naam) != "" and not Dal.tekst(naam).contains("{"), "%s als tekst: '%s'" % [naam, Dal.tekst(naam)])
		waar(not Dal.zet(naam, "bestaat niet"), naam + ": onzin mag niet")
		gelijk(Dal.waarde(naam), alle[-1], naam + " blijft")
		if gewoon == "": waar(naam in ["dader", "lid"], naam + ": alleen dader en lid hebben geen gewoon geval")
	gelijk(Dal.namen().size(), 27, "27 waarden")
	_schoon()

## Wat in dal.json staat over hoe iets er voortaan bij staat, en wat een aflevering er zelf over zegt gaat voor.
func test_wat_blijft() -> void:
	var was := _met_nummers()
	var a := Aflevering.new()
	a.gegevens = {"formaat": 2, "toestanden": [{"ding": "wagon/bord_a", "beeld": "eigen", "als": "nu_even"}]}
	_schoon("aflevering2")
	waar(not a.toestanden("station").has("hoorn"), "in 2 hangt de hoorn nog scheef")
	_schoon("aflevering3")
	gelijk(a.toestanden("station")["hoorn"], {"beeld": "hoorn_recht", "lus": false}, "daarna staat hij recht")
	Dal.zet("kleur", "roze")
	gelijk(a.toestanden("wagon")["deur"]["beeld"], "deur_roze", "in jouw kleur")
	gelijk(a.toestanden("wagon")["bord_a"]["beeld"], "bord_a", "je bord staat er")
	Staat.zet("nu_even")
	gelijk(a.toestanden("wagon")["bord_a"]["beeld"], "eigen", "de aflevering zelf gaat voor")
	Aflevering._alle = was
	_schoon()

func test_een_naam_uit_delen() -> void:
	_schoon()
	gelijk(Dal.tekst("wagon"), "De Trage Slak", "gewoon")
	Dal.zet("wagon.2", "sok")
	gelijk(Dal.waarde("wagon"), "trage_sok", "het andere deel is het gewone")
	waar(Dal.gekozen("wagon") and Dal.gekozen("wagon.2") and not Dal.gekozen("wagon.1"), "welk deel is gekozen")
	Dal.zet("wagon.1", "stille")
	gelijk([Dal.waarde("wagon"), Dal.waarde("wagon.2"), Dal.tekst("wagon.1")], ["stille_sok", "sok", "Stille"], "allebei")
	gelijk(Dal.vul("{wagon} vertrekt nooit. De {wagon.1} {wagon.2}, deur_{kleur#}."), "De Stille Sok vertrekt nooit. De Stille Sok, deur_goud.", "in een zin")
	gelijk(Dal.vul("Geen naam."), "Geen naam.", "niets te vullen")
	gelijk(Dal.vul_alles({"a": ["{draak}", 3, {"b": "{kleur}"}]}), {"a": ["Lauw", 3, {"b": "goud"}]}, "in alles")
	_schoon()

func test_onbekende_naam_valt_op() -> void:
	_schoon()
	verwacht_fout(3)
	gelijk([Dal.waarde("kluer"), Dal.zet("kluer", "roze"), Dal.waarde("wagon.3")], ["", false, ""], "bestaat niet")

func test_volgorde_en_onzin() -> void:
	_schoon()
	Staat.boek["dal"] = {"kleur": "rood", "wagon": "stille", "wijsje": "lhx", "draak": 7}
	gelijk(Dal.waarde("kleur"), "rood", "uit het boek")
	gelijk(Dal.waarde("wagon"), "stille_slak", "een halve naam")
	gelijk(Dal.waarde("wijsje"), "lhmhl", "onzin telt niet")
	gelijk(Dal.waarde("draak"), "lauw", "een getal ook niet")
	Staat.verhaal = {"aflevering": "", "opnieuw": true, "dal": {"kleur": "roze"}}
	gelijk(Dal.waarde("kleur"), "roze", "het klad gaat voor")
	Dal.dwing = {"kleur": "goud"}
	gelijk(Dal.waarde("kleur"), "goud", "een proef gaat voor alles")
	Dal.zet("kleur", "rood")
	gelijk(Dal.waarde("kleur"), "rood", "maar wat het kind kiest telt")
	_schoon()

func test_later_gekozen_bestaat_nog_niet() -> void:
	var was := _met_nummers()
	_schoon("aflevering2")
	Staat.boek["dal"] = {"ster": "oma", "kleur": "roze"}
	gelijk([Dal.waarde("ster"), Dal.gekozen("ster"), Dal.waarde("kleur")], ["", false, "roze"], "in aflevering 2 is er geen sterrenbeeld")
	gelijk(Dal.waarde("ster", 5), "oma", "voor het plakboek wel")
	Staat.verhaal = {"aflevering": "aflevering4"}
	gelijk(Dal.waarde("ster"), "oma", "vanaf 4")
	gelijk(Dal.bladzij("aflevering2")[0]["tekst"], "De herfst werd roze.", "een bladzij")
	gelijk(Dal.bladzij("aflevering2")[2]["tekst"], "Ebbe roept nu de trein om.", "met het gewone geval")
	gelijk(Dal.bladzij("aflevering9"), [], "geen bladzij")
	Aflevering._alle = was
	_schoon()

func test_eerste_keer_en_opnieuw() -> void:
	_schoon("aflevering2")
	Dal.zet("kleur", "roze")
	gelijk(Staat.boek["dal"], {"kleur": "roze"}, "de eerste keer meteen in het boek")
	for blijft: String in ["oud", "nieuw"]:
		Staat.boek["dal"] = {"kleur": "roze", "wagon": "stille_sok", "dader": "bol"}
		Staat.verhaal = {"aflevering": "aflevering2", "opnieuw": true}
		Dal.zet("kleur", "rood")
		Dal.zet("wagon.1", "stille")
		Dal.zet("dader", "knol")
		gelijk(Staat.boek["dal"]["kleur"], "roze", "opnieuw: eerst in het klad")
		gelijk(Dal.waarde("kleur"), "rood", "maar in het verhaal telt het")
		gelijk(Dal.verschil(), [{"naam": "kleur", "oud": "roze", "nieuw": "rood"}], "alleen wat echt anders is, en niet de dader")
		Dal.rond_af(blijft)
		gelijk(Staat.boek["dal"], {"kleur": "roze" if blijft == "oud" else "rood", "wagon": "stille_sok", "dader": "knol"}, "daarna, " + blijft)
		gelijk(Dal.verschil(), [], "niets meer te vragen")
		Dal.zet("kleur", "goud")
		gelijk(Staat.boek["dal"]["kleur"], "goud", "wie daarna nog rondloopt schrijft in het boek")
	Staat.boek["dal"] = {"kleur": "roze"}
	Staat.verhaal = {"aflevering": "aflevering2", "opnieuw": true, "dal": {"kleur": "rood"}}
	Staat.verhaal = {"aflevering": "aflevering3"}
	gelijk(Dal.waarde("kleur"), "roze", "halverwege opgehouden: zo was het")
	_schoon()

func _los() -> Node:
	return load("res://kern/staat.gd").new()

func test_oude_opslag() -> void:
	_schoon()
	var S := _los()
	S.uit_tekst('{"versie": 2, "plek": "markt", "vlaggen": {"wind_terug": true}, "verhaal": {"aflevering": "aflevering1", "speler": "vos"}, "boek": {}}')
	gelijk(S.boek, {"speler": "vos"}, "aflevering 1 nooit uit: alleen je dier")
	S.uit_tekst('{"versie": 2, "plek": "markt", "verhaal": {"aflevering": "aflevering1", "speler": "vos"}, "boek": {"klaar": {"aflevering1": {"keer": 1, "speler": "hond"}}}}')
	gelijk([S.boek["speler"], S.verhaal["speler"]], ["vos", "vos"], "uit als hond, en nu halverwege als vos: dan ben je een vos")
	S.uit_tekst('{"versie": 2, "boek": {"klaar": {"aflevering1": {"keer": 1, "dader": "knol", "speler": "hond", "laatste": {"dader": "bol", "bos": "hut"}}}, "leven": {"x": 1}}}')
	gelijk([S.boek["dal"], S.boek["speler"], S.boek["leven"]], [{"dader": "bol", "lid": "ja"}, "hond", {"x": 1}], "uit: dader, lid en je dier")
	S.uit_tekst('{"versie": 1, "boek": {"klaar": {"aflevering1": {"keer": 1, "dader": "knol", "laatste": {"bos": "korf"}}}}}')
	gelijk(S.boek["dal"], {"dader": "knol"}, "ouder: alleen het veld dader; geen lid")
	S.uit_tekst('{"versie": 2, "vlaggen": {"zag:tjilp.hallo": true}, "verhaal": {"aflevering": "aflevering1"}, "boek": {"klaar": {"aflevering1": {"laatste": {"dader": "knol", "bos": "korf"}}}}}')
	gelijk(S.boek["dal"], {"dader": "knol", "lid": "ja"}, "wie nog rondloopt en bij Tjilp was is lid")
	S.uit_tekst('{"versie": 3, "boek": {"dal": {"dader": "dommel", "weg": "x"}, "klaar": {"aflevering1": {"laatste": {"dader": "knol"}}}}}')
	gelijk(S.boek["dal"], {"dader": "dommel", "weg": "x"}, "wat er al stond blijft, ook wat niemand meer kent")
	for kapot: String in ['{"boek": {"dal": [1], "grapjes": 3, "staart": {}, "speler": 4}, "verhaal": {"dal": 5, "spel": {"id": 3}, "opnieuw": "x"}}', '{"boek": {"dal": "x", "klaar": {"aflevering1": {"laatste": {"dader": [2]}, "dader": 8}}}}']:
		waar(S.uit_tekst(kapot), "een kapot dal is te lezen")
		gelijk(S.boek.get("dal", {}), {}, "en dan leeg")
		waar(not S.verhaal.has("dal") and not S.verhaal.has("spel") and not S.verhaal.has("opnieuw") and not S.boek.has("grapjes"), "rommel weg")
	S.free()

func test_versie_3_heen_en_terug() -> void:
	_schoon("aflevering2", true)
	Dal.zet("kleur", "roze")
	Staat.verhaal["spel"] = {"id": "lijn", "stand": {"palen": ["olifant", ""], "n": 2}}
	waar(Staat.grapje("markt/haan") and not Staat.grapje("markt/haan"), "een grapje telt een keer")
	Staat.staart("blad")
	var t: String = Staat.als_tekst()
	var S := _los()
	S.uit_tekst(t)
	waar(S.verhaal == Staat.verhaal, "verhaal met klad en speelvorm: %s" % S.verhaal)
	gelijk([S.boek["grapjes"], S.boek["staart"], int(JSON.parse_string(t)["versie"])], [["markt/haan"], ["blad"], 3], "grapjes en staart")
	S.free()
	_schoon()

func test_de_pagina_ging_dicht_bij_de_vraag() -> void:
	_schoon()
	Bladzij.bewaar(Image.create(4, 4, false, Image.FORMAT_RGB8), "aflevering2", 1, true)
	Staat.uit_tekst('{"versie": 3, "verhaal": {"aflevering": "aflevering2", "klaar": true, "opnieuw": true, "dal": {"kleur": "rood"}}, "boek": {"dal": {"kleur": "roze"}}}')
	gelijk([Dal.waarde("kleur"), Dal.verschil()], ["roze", []], "dan blijft het zoals het was")
	waar(not FileAccess.file_exists(Bladzij.pad("aflevering2", 1, true)), "en de foto van deze keer is weg")
	_schoon()

## Aflevering 1 schrijft alleen dader en lid, en elke keer opnieuw.
func test_aflevering_1() -> void:
	_schoon()
	var a := Aflevering.laad("aflevering1")
	for dader: String in ["knol", "bol"]:
		Aflevering.dwing = {"dader": dader, "bos": "hut"}
		a.begin("poes", 5)
		Staat.rond_af()
		gelijk(Staat.boek["dal"], {"dader": dader, "lid": "ja"}, "de laatste dader telt")
	gelijk(Staat.boek["speler"], "poes", "je dier")
	Aflevering.dwing = {}
	_schoon()

func test_parkeren() -> void:
	_schoon()
	var was := Staat.bestand
	DirAccess.make_dir_recursive_absolute("user://park")
	Staat.bestand = "user://park/spel.json"
	Spellen.wis_bijlagen()
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "vos", "zaad": 4, "spel": {"id": "x", "stand": {"a": [1]}}}
	Staat.plek = "vijver"
	Staat.pak("emmer")
	Staat.zet("vroeg:bol.hub.x", 2)
	var stand := [Staat.verhaal.duplicate(true), Staat.vlaggen.duplicate()]
	waar(not Staat.wissel("aflevering2"), "2 is nieuw")
	gelijk([Staat.verhaal, Staat.plek, Staat.tas, Staat.vlaggen], [{"aflevering": "aflevering2"}, "", [], {}], "leeg begin")
	gelijk(Staat.geparkeerd(), ["aflevering1"], "1 ligt aan de kant")
	Staat.verhaal["speler"] = "hond"
	Staat.plek = "markt"
	waar(Staat.wissel("aflevering1"), "terug naar 1")
	gelijk([Staat.verhaal, Staat.vlaggen, Staat.plek, Staat.tas], stand + ["vijver", ["emmer"]], "precies zoals het was")
	gelijk(Staat.geparkeerd(), ["aflevering2"], "wat nu loopt staat er niet bij")
	waar(Staat.wissel("aflevering1"), "naar zichzelf")
	var f := FileAccess.open("user://park/verhaal_aflevering2.json", FileAccess.WRITE)
	f.store_string("{half")
	f.close()
	waar(not Staat.wissel("aflevering2"), "onleesbaar: dat verhaal begint opnieuw")
	# een vol toestel: hier een map die geen map kan zijn
	f = FileAccess.open("user://park/dicht", FileAccess.WRITE)
	f.store_string("x")
	f.close()
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "vos"}
	Staat.plek = "vijver"
	Staat.bestand = "user://park/dicht/spel.json"
	waar(not Staat.wissel("aflevering2"), "parkeren lukt niet")
	gelijk([Staat.verhaal["aflevering"], Staat.plek], ["aflevering1", "vijver"], "dan blijft het lopende verhaal")
	Staat.bestand = "user://park/spel.json"
	Spellen.wis_bijlagen()
	Staat.verhaal = {}
	gelijk(Staat.geparkeerd(), [], "alles vergeten")
	Staat.bestand = was
	_schoon()

## Een verhaal nog eens, en anders gekozen: blijft het oude, dan gaan de vlaggen die ernaast staan mee terug. En er wordt alleen iets gevraagd als het kind het verschil op de bladzij ziet.
func test_blijft_het_oude_dan_ook_de_vlaggen() -> void:
	var boek := Staat.boek
	var verhaal := Staat.verhaal
	var vlaggen := Staat.vlaggen
	for blijft: String in ["oud", "nieuw"]:
		Staat.boek = {"klaar": {"aflevering5": {"keer": 1}}, "dal": {"bord5": "bad"}}
		Staat.vlaggen = {"regel_mat": true}
		Staat.verhaal = {"aflevering": "aflevering5", "opnieuw": true, "dal": {"bord5": "mat"}}
		Dal.rond_af(blijft)
		var wil := "bad" if blijft == "oud" else "mat"
		gelijk([Dal.waarde("bord5"), Staat.heeft("regel_bad"), Staat.heeft("regel_mat")], [wil, blijft == "oud", blijft == "nieuw"], blijft)
	Staat.boek = {"klaar": {"aflevering2": {"keer": 1}}, "dal": {"kleur": "goud", "bril": "bil"}}
	Staat.verhaal = {"aflevering": "aflevering2", "opnieuw": true, "dal": {"bril": "bril"}}
	waar(not Dal.verschil().is_empty() and not Dal.anders_op_de_bladzij("aflevering2"), "de bril staat niet op de bladzij: niets te vragen")
	Staat.verhaal["dal"] = {"kleur": "roze"}
	waar(Dal.anders_op_de_bladzij("aflevering2"), "de kleur wel")
	gelijk(Staat.verhaal["dal"], {"kleur": "roze"}, "en het klad is nog heel")
	Staat.vlaggen = vlaggen
	Staat.boek = boek
	Staat.verhaal = verhaal
