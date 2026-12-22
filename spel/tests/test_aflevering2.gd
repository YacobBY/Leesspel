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
		for f: String in ["flap", "bol", "schaap", "roest", "pinguin", "tjilp"]: if w.dier(f) != null: gezien[f] = true
		await klaar()
	gelijk(gezien.size(), 6, "bij elk bezoek een ander: %s" % [gezien.keys()])
