# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Opslaan en laden, en het boek dat over verhalen heen blijft.

func _los() -> Node:
	return load("res://kern/staat.gd").new()

func test_opslag_van_versie_1_laadt() -> void:
	var s := _los()
	waar(s.uit_tekst('{"versie":1,"plek":"vijver","tas":["koek"],"vlaggen":{"a":true},"instellingen":{"geluid":false}}'), "leesbaar")
	gelijk([s.plek, s.tas, s.vlaggen, s.verhaal, s.boek, s.instellingen], ["vijver", ["koek"], {"a": true}, {}, {}, {"geluid": false}], "alles over")
	waar(s.bezig(), "en het verhaal loopt")
	s.tel("gelezen")
	gelijk(s.boek["dagen"].size(), 1, "het boek begint vanzelf")
	s.free()

## Koos het kind in een eerdere versie zelf voor tikken, dan is het een keer weer voorlezen. Wat een groot mens daarna aanzet blijft.
func test_een_keer_terug_naar_voorlezen() -> void:
	var s := _los()
	s.uit_tekst('{"versie":3,"instellingen":{"liever_tikken":true,"geluid":false}}')
	gelijk(s.instellingen, {"geluid": false}, "weer voorlezen")
	s.instellingen["liever_tikken"] = true
	s.uit_tekst(s.als_tekst())
	gelijk(s.instellingen["liever_tikken"], true, "daarna blijft het zo")
	s.free()

func test_kapotte_opslag_is_geen_ramp() -> void:
	for t: String in ["", "{", "[1]", "null", '"x"', '{"tas":{},"vlaggen":3,"boek":[],"verhaal":"x","instellingen":0,"plek":null}',
			'{"boek":{"dagen":[1],"klaar":7,"hulpwoorden":"x"}}', '{"boek":{"dagen":{"2026-12-01":4},"klaar":{"aflevering1":[]}}}']:
		var s := _los()
		s.uit_tekst(t)
		s.tel_zin("gelezen", 5, 3.0)
		s.tel_hulp("Koek!")
		s.verhaal = {"aflevering": "aflevering1", "speler": "hond"}
		s.rond_af(2)
		gelijk(s.klaar_met("aflevering1").get("keer"), 1, "werkt gewoon door na %s" % t)
		waar(s.uit_tekst(s.als_tekst()), "en is weer op te slaan")
		waar(Ouder.overzicht(s.boek)["regels"].size() > 0, "het ouderblad kan erbij")
		s.free()

const Ouder := preload("res://schermen/ouder/ouder.gd")

func test_rare_waarden_vallen_weg() -> void:
	var s := _los()
	waar(s.uit_tekst('{"vlaggen":{"a":[1],"b":true,"c":null,"lot:dader":"knol"},"instellingen":{"geluid":[1],"muziek":false,"stemmen":"x"},'
		+ '"verhaal":{"aflevering":"aflevering1","klaar":[2],"begonnen":"x","intro":"ja"},"boek":{"klaar":{"aflevering1":{"lintjes":[3],"keer":2,"daders":"x"}},"dagen":{"2026-12-01":{"s":{},"gelezen":4}},"hulpwoorden":{"koek":[]}}}'), "leesbaar")
	gelijk([s.vlaggen, s.instellingen, s.verhaal], [{"b": true, "lot:dader": "knol"}, {"muziek": false}, {"aflevering": "aflevering1"}], "alleen wat klopt blijft")
	gelijk(s.boek, {"klaar": {"aflevering1": {"keer": 2}}, "dagen": {"2026-12-01": {"gelezen": 4}}, "hulpwoorden": {}}, "ook in het boek")
	gelijk([s.heeft("a"), s.is_uit(), bool(s.instelling("geluid", true))], [false, false, true], "en niets struikelt erover")
	waar(s.uit_tekst('{"boek":{"klaar":{"aflevering1":{"lot":{"meel":"ruil"},"daders":["bol"]}}}}'), "een opslag van voor 22 december")
	gelijk(s.klaar_met("aflevering1"), {"daders": ["bol"], "laatste": {"meel": "ruil"}}, "de vorige loting heet nu laatste")
	s.free()

## De hele weg: rond_af schrijft, begin leest. (Ze gebruikten allebei een andere naam, en dan was elke zoektocht een muntworp.)
func test_na_het_einde_komt_een_ander_verhaal() -> void:
	Staat.boek = {}
	var a := Aflevering.laad("aflevering1")
	for zaad in 20:
		Staat.boek = {}
		var vorige := {}
		var daders: Array[String] = []
		for keer in 4:
			a.begin("hond", zaad * 7 + keer)
			for l: String in ["dader", "meel", "fles", "bos"]: waar(a.waarde(l) != vorige.get(l, ""), "zaad %d, verhaal %d: weer %s %s" % [zaad, keer + 1, l, vorige.get(l, "")])
			for l: String in ["dader", "meel", "fles", "bos"]: vorige[l] = a.waarde(l)
			if keer < 3: waar(not vorige["dader"] in daders, "een dader die het kind nog niet had")
			daders.append(vorige["dader"])
			Staat.rond_af(3)
			Staat.uit_tekst(Staat.als_tekst())              # ook na sluiten en terugkomen
	Staat.boek = {}
	Staat.begin_opnieuw()

func test_een_kapot_bestand_blijft_niet_in_de_weg() -> void:
	var s := _los()
	s.bestand = "user://kapot.json"
	var f := FileAccess.open(s.bestand, FileAccess.WRITE)
	f.store_string('{"plek":"mar')
	f.close()
	s.laad()
	gelijk(s.plek, "", "leeg begin")
	s.plek = "markt"
	s.bewaar()
	var t := _los()
	t.bestand = s.bestand
	t.laad()
	gelijk(t.plek, "markt", "en daarna bewaart het weer")
	s.free()
	t.free()

func test_hele_getallen_blijven_heel() -> void:
	var s := _los()
	s.zet("vroeg:bol.hub.regel", 1)
	s.zet("half", 0.5)
	s.verhaal = {"zaad": 4294967295}
	s.boek["lijst"] = [1, 2.5, {"n": 3}]
	var t := _los()
	t.uit_tekst(s.als_tekst())
	waar(t.waarde("vroeg:bol.hub.regel") is int and t.waarde("half") is float, "getallen")
	gelijk(t.verhaal["zaad"], 4294967295, "zaad")
	gelijk(t.boek["lijst"], [1, 2.5, {"n": 3}], "ook dieper")
	s.free()
	t.free()

func test_heeft_kan_tegen_tekst() -> void:
	var s := _los()
	s.zet("ligt:zwengel", "vijver/riet")
	s.zet("ligt:koek", "")
	gelijk([s.heeft("ligt:zwengel"), s.heeft("ligt:koek"), s.heeft("niets")], [true, false, false], "tekst")
	s.free()

func test_boek_overleeft_een_nieuw_verhaal() -> void:
	var s := _los()
	s.verhaal = {"aflevering": "aflevering1", "speler": "vos", "zaad": 1}
	s.zet("lot:dader", "knol")
	for p: String in ["markt", "haven", "molen"]: s.zet("lint:" + p)
	s.zet("lint:post", false)
	waar(s.bezig(), "loopt")
	s.rond_af()
	s.rond_af()
	waar(s.is_uit() and s.bezig(), "uit, maar het kind mag nog rondlopen")
	gelijk(s.klaar_met("aflevering1"), {"keer": 1, "lintjes": 3, "speler": "vos", "dader": "knol", "laatste": {"dader": "knol"}, "daders": ["knol"]}, "een keer geteld")
	s.stel_in("grote_letters", true)
	s.begin_opnieuw()
	gelijk([s.plek, s.tas, s.vlaggen, s.verhaal], ["", [], {}, {}], "verhaal leeg")
	s.verhaal = {"aflevering": "aflevering1", "speler": "hond", "zaad": 2}
	s.zet("lot:dader", "bol")
	s.zet("lint:markt")
	s.rond_af()
	gelijk([s.klaar_met("aflevering1")["keer"], s.daders("aflevering1"), s.klaar_met("aflevering1")["lintjes"]], [2, ["knol", "bol"], 3], "erbij, en de meeste lintjes blijven")
	gelijk(s.instelling("grote_letters"), true, "instelling blijft")
	gelijk(s.daders("aflevering9"), [], "een ander verhaal")
	s.wis_alles()
	gelijk([s.boek, s.instelling("grote_letters")], [{}, true], "wissen laat de instellingen staan")
	s.free()

func test_het_boek_groeit_niet_eindeloos() -> void:
	var s := _los()
	var dagen := {}
	for i in s.DAGEN + 5: dagen["2025-%02d-%02d" % [1 + i / 28, 1 + i % 28]] = {"gelezen": 1}
	s.boek = {"dagen": dagen}
	for i in 10: s.tel("gelezen")
	gelijk(s.boek["dagen"].size(), s.DAGEN, "oude dagen vallen eraf")
	waar(s.boek["dagen"].has(Time.get_date_string_from_system()), "vandaag blijft")
	s.free()
