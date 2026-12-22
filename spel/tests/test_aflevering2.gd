# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Aflevering 2 zelf, op de plekken waar de regie iets bijzonders doet: wie maar doorgaat tot hij zit, een dichte weg met een bord, een bewoner die komt aanlopen,
## de laatste wagon op het lege zijspoor, en de gast die bij elk bezoek een ander is.

var h: Hoofd

func st() -> Dictionary: return h.stand()

func klaar() -> void:
	h.stop_verhaal()
	Platen.leg_erbij()
	Platen.zet_jaar("")
	Staat.boek = {}
	ruim_op()

const KLAAR := ["begin_klaar", "ebbe_blij", "gelezen_roest", "gelezen_dommel", "weet_bord", "steen_los", "door_gezegd", "lijn_geleerd", "opdracht_gehoord", "trein_goed", "boom_op",
	"hoorn_recht", "baan_gekozen", "steen_erin", "rijm_goed", "kleur_gekozen"]

func op(plek: String, vlaggen: Array, tas: Array = [], dal := {}, lot := {}) -> Node:
	h = await hoofd()
	Oor.nu = "geen"
	Staat.boek = {"speler": "hond", "klaar": {"aflevering1": {"keer": 1, "dader": "knol", "laatste": {"dader": "knol"}}}, "dal": {"dader": "knol"}.merged(dal)}
	Staat.verhaal = {"aflevering": "aflevering2"}
	Aflevering.dwing = {"door": "roest", "bord": "kermis", "opdracht": "terug", "nacht": "flap"}.merged(lot, true)
	Aflevering.laad("aflevering2").begin("hond", 5)
	Aflevering.dwing = {}
	for v: String in vlaggen: Staat.zet(v)
	for v: String in tas: Staat.pak(v)
	Staat.plek = plek
	Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true, "dal": dal})
	h.begin_verhaal()
	await beelden(10)
	return h.scherm

func test_wie_de_steen_heeft_gaat_door_tot_hij_zit() -> void:
	var w: Node = await op("haven", ["begin_klaar"], ["kaartje", "stopbord"])
	gelijk(w.dier("roest").houding, "praat", "hij praat aan een stuk door")
	await Verhaal.nu.doe([["zet", "steen_los"]])
	gelijk(w.dier("roest").houding, "", "en dan is het stil")
	await klaar()

func test_een_dichte_weg_heeft_een_bord() -> void:
	await op("molen", ["begin_klaar"], ["kaartje"])
	var u := Verhaal.nu.afl.uitgang("molen", "ruine")
	gelijk([u["open"], u["dan"]], [false, [["lees", "kasteelbord"]]], "het kasteel is dicht, en daar hangt een bord")
	await klaar()

func test_iemand_komt_aanlopen_en_gaat_weer() -> void:
	var w: Node = await op("wagon", KLAAR + ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar", "naam_gekozen", "op_plank", "regel_gekozen", "slot_klaar", "zag:einde"], [], {"bord2": "blad"})
	waar(w.dier("knol") == null, "Knol is er niet")
	waar(await w.loop("knol", "gast"), "zij komt aanlopen")
	waar(w.dier("knol").voxel.distance_to(w.staplek("gast")) < 2.0, "tot op de stoep")
	waar(await w.loop("knol", "weg"), "en gaat weer")
	waar(w.dier("knol") == null, "dan is zij weg")
	waar(not await w.loop("knol", "weg"), "wie er niet is kan niet weg")
	waar(not await w.loop("eenhoorn", "gast"), "wie niet bestaat komt niet")
	await klaar()

func test_de_laatste_wagon() -> void:
	var w: Node = await op("wagon", KLAAR + ["trein_weg"], ["steen_buiten", "blikje"], {"kleur": "roze"})
	for i in 40:
		if Staat.heeft("wagon_staat"): break
		await beelden(3)
	waar(Staat.heeft("wagon_staat"), "hij rolt vanzelf het zijspoor op")
	waar(w.ding("bed")["s"].visible and not w.ding("spoor_kaal")["s"].visible and not w.ding("wagon_rolt")["s"].visible, "daarna staat alles er gewoon")
	gelijk(st()["blad"], "gesprek", "en Tinus zegt er iets van")
	await klaar()
	w = await op("wagon", KLAAR + ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar"], ["steen_buiten", "blikje"])
	gelijk(w.stand()["tijd"]["licht"], "dag", "de volgende ochtend is het dag")
	await klaar()

func test_kom_maar_langs() -> void:
	var gezien := {}
	for i in 6:
		var w: Node = await op("wagon", KLAAR + ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar", "naam_gekozen", "op_plank", "regel_gekozen", "slot_klaar", "zag:einde"], [], {"bord2": "langs"})
		Staat.zet("keer:wagon", i)
		await Verhaal.nu.naar("wagon")
		await beelden(4)
		w = h.scherm
		for f: String in ["flap", "bol", "schaap", "roest", "pinguin", "tjilp"]:
			if w.dier(f) == null: continue
			gezien[f] = true
			waar(Verhaal.nu.afl.dieren("wagon").any(func(d: Dictionary) -> bool: return d["id"] == f and Verhaal.nu.afl.begin_knoop(d["gesprek"]) == "een"), "%s heeft iets te zeggen op je stoep" % f)
		await klaar()
	gelijk(gezien.size(), 6, "bij elk bezoek een ander: %s" % [gezien.keys()])

func test_wie_het_blad_dichtdoet_mist_het_vertrek_niet() -> void:
	var a: Aflevering
	await op("station", KLAAR, ["steen_buiten", "blikje"], {"kleur": "goud"})
	a = Verhaal.nu.afl
	a.knoop("slot", "rijden")
	a.voer_uit(a.knoop("slot", "pet")["dan"])                       # tot het leesblad; en dan loopt het kind weg
	gelijk(a.begin_knoop("slot"), "pet", "de zin ligt er nog")
	Staat.zet("gezegd_rijden")
	gelijk(a.begin_knoop("slot"), "vertrek", "gelezen, en midden in het vertrek weg: dan zie je het nog eens")
	Staat.zet("trein_weg")
	gelijk(a.begin_knoop("slot"), "wagon", "en daarna komt de wagon")
	await klaar()

func test_wat_je_rem_geeft() -> void:
	await op("station", ["begin_klaar", "ebbe_blij", "lijn_geleerd", "opdracht_gehoord", "rem_gezien"], ["kaartje", "blikje", "stopbord"])
	gelijk(Verhaal.nu.afl.tik("station", "rem", "blikje"), [["gesprek", "das", "lijn"]], "het blikje is de lijn")
	gelijk(Verhaal.nu.afl.tik("station", "rem", "stopbord")[0], ["lees", "stopbord"], "en het bord lees je hem voor")
	await klaar()

func test_de_ballonnen_van_ebbe() -> void:
	var w: Node = await op("station", KLAAR, ["steen_buiten"], {"baan": "ballon"})
	waar(w.ding("ballonnen")["s"].visible, "bij opnieuw spelen hangen ze nog aan het bord, wat hij de vorige keer ook deed")
	await Verhaal.nu.doe([["zet", "ebbe_ballon"]])
	waar(not w.ding("ballonnen")["s"].visible, "nu niet meer")
	gelijk(Verhaal.nu.afl.dracht("station").get("olifant"), "ballonnen", "want hij houdt ze vast")
	await klaar()

func test_ik_wil_door() -> void:
	await op("vijver", ["begin_klaar", "steen_los"], ["kaartje"])
	waar(not Verhaal.nu.afl._aankomsten("markt").any(func(r: Dictionary) -> bool: return str(r["dan"]).contains("a2_wil_door")), "wie de steen niet meer heeft wil nergens heen")
	Staat.pak("steen_door")
	for p: String in ["markt", "station"]: waar(Verhaal.nu.afl._aankomsten(p).any(func(r: Dictionary) -> bool: return str(r["dan"]).contains("a2_wil_door")), "met de steen wel, ook op %s" % p)
	await klaar()
