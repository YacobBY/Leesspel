# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef

func test_rommel_op_de_brug_doet_niets() -> void:
	Brug.ontvang("[1,2]")
	Brug.ontvang("{}")
	Brug.ontvang("geen json")
	gelijk(Brug.aan(), false, "geen browser")

func test_genoeg_is_vergevend() -> void:
	var w := true
	var n := false
	waar(LeesRegels.genoeg([w, w, w, n, n]), "3 van 5 is genoeg")
	waar(not LeesRegels.genoeg([w, w, n, n, n]), "2 van 5 niet")
	waar(LeesRegels.genoeg([w, n, n, w]), "2 van 4 is genoeg")
	waar(LeesRegels.genoeg([n, w, n, n, w]), "het laatste woord en nog een")
	waar(not LeesRegels.genoeg([n, n, n, n, w]), "alleen het laatste woord niet")
	waar(not LeesRegels.genoeg([n, n]), "stilte")

func _z(raak: Array) -> Dictionary:
	return {"raak": raak}

func test_kiezen_met_een_klein_voorsprongetje() -> void:
	gelijk(LeesRegels.keuze({"keuze": 2, "zinnen": [_z([false]), _z([false]), _z([false])]}), 2, "het oor weet het zelf")
	gelijk(LeesRegels.keuze({"keuze": -1, "zinnen": [_z([true, true, false, true]), _z([true, false, false, true])]}), 0, "duidelijk meer")
	gelijk(LeesRegels.keuze({"keuze": -1, "zinnen": [_z([true, true]), _z([true, true])]}), -1, "gelijk op")
	gelijk(LeesRegels.keuze({"keuze": -1, "zinnen": []}), -1, "niets")

func test_oude_beurt_telt_niet_meer() -> void:
	Oor.nu = "klaar"
	var gehoord := []
	var op := func(u: Dictionary) -> void: gehoord.append(u["nr"])
	Oor.uitslag.connect(op)
	var een := Oor.luister(["De hond rent."])
	var twee := Oor.luister(["De poes slaapt."])
	Brug.ontvang(JSON.stringify({"soort": "uitslag", "nr": een, "keuze": 0, "zinnen": []}))
	gelijk(gehoord, [], "de eerste beurt is voorbij")
	Brug.ontvang(JSON.stringify({"soort": "uitslag", "nr": twee, "keuze": 0, "zinnen": []}))
	gelijk(gehoord, [twee], "de tweede telt")
	gelijk(Oor.nu, "klaar", "toestand")
	gelijk(Engine.max_fps, 0, "beelden per seconde weer vrij")
	Oor.uitslag.disconnect(op)
	Oor.nu = "uit"

func test_staat_bewaart_en_laadt() -> void:
	var S: Node = load("res://kern/staat.gd").new()
	S.bestand = "user://proefstaat.json"
	S.zet("kreeg_koek")
	S.zet("aantal", 3)
	S.pak("sleutel")
	S.pak("sleutel")
	S.plek = "vijver"
	S.bewaar()
	var T: Node = load("res://kern/staat.gd").new()
	T.bestand = S.bestand
	T.laad()
	waar(T.heeft("kreeg_koek"), "vlag")
	gelijk(int(T.waarde("aantal")), 3, "getal")
	gelijk(T.tas, ["sleutel"], "tas")
	gelijk(T.plek, "vijver", "plek")
	T.leg_weg("sleutel")
	waar(not T.in_tas("sleutel"), "weggelegd")
	S.free()
	T.free()

func test_kapotte_opslag_is_geen_ramp() -> void:
	var S: Node = load("res://kern/staat.gd").new()
	waar(not S.uit_tekst("{kapot"), "onleesbaar")
	waar(S.uit_tekst('{"tas":5,"vlaggen":[]}'), "rare inhoud")
	gelijk(S.tas, [], "tas leeg")
	gelijk(S.vlaggen, {}, "vlaggen leeg")
	S.free()

func test_opslag_versie_2_en_1() -> void:
	var S: Node = load("res://kern/staat.gd").new()
	S.verhaal = {"aflevering": "aflevering1", "speler": "hond", "zaad": 7, "staplek": "speler"}
	S.tel("gelezen")
	S.tel("gelezen", 2)
	S.boek["klaar"] = {"aflevering1": {"keer": 1}}
	var T: Node = load("res://kern/staat.gd").new()
	waar(T.uit_tekst(S.als_tekst()), "leesbaar")
	gelijk(T.verhaal["speler"], "hond", "verhaal")
	gelijk(int(T.boek["dagen"].values()[0]["gelezen"]), 3, "geteld")
	T.begin_opnieuw()
	gelijk(T.verhaal, {}, "verhaal is weg")
	waar(T.boek.has("klaar"), "het boek blijft")
	waar(T.uit_tekst('{"versie":1,"plek":"vijver","vlaggen":{"a":true},"tas":["koek"],"instellingen":{}}'), "versie 1")
	gelijk([T.plek, T.tas, T.verhaal, T.boek], ["vijver", ["koek"], {}, {}], "versie 1 laadt")
	S.free()
	T.free()

func test_vroeg_klaar() -> void:
	var s := {"praat": false, "zinnen": [_z([true, true, true, false])]}
	waar(LeesRegels.vroeg_klaar(s, 0.8), "genoeg en stil")
	waar(not LeesRegels.vroeg_klaar(s, 0.3), "nog niet lang genoeg stil")
	s["praat"] = true
	waar(not LeesRegels.vroeg_klaar(s, 0.8), "praat nog")

func test_lotingen_zijn_geldig() -> void:
	waar(Aflevering.lijst().size() >= 1, "de lijst is gebakken")
	var a := Aflevering.laad("aflevering1")
	for zaad in 50:
		var lot := a.loot(zaad)
		gelijk(a.loot(zaad), lot, "zelfde zaad, zelfde loting")
		waar((lot["plek_zwengel"] == "") == (lot["meel"] == "ruil"), "de zwengel hoort bij de takel: %s" % lot)
	verwacht_fout()
	waar(Aflevering.laad("bestaat_niet") == null, "geen aflevering")
