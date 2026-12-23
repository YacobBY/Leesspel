# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De gewone stem: een keuze in "Voor grote mensen". Is er van een zin een opname, dan klinkt die; anders dierentaal. Uit is alles zoals het was.

const MAP := "res://verhaal/aflevering1/stemmen/"

func _begin(gewoon: bool) -> void:
	Geluid.demp(false)
	Staat.begin_opnieuw()
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "vos"}
	Geluid.stemmap = MAP
	Staat.stel_in("gewone_stem", gewoon)

func _klaar() -> void:
	Geluid.zwijg()
	Geluid.demp(false)
	Geluid.stemmap = "res://stemmen/"
	Staat.instellingen.erase("gewone_stem")
	Staat.instellingen.erase("dierengeluiden")

## Wat er nu klinkt: de naam van de opname, of "dier".
func _klinkt() -> String:
	if not Geluid.praat(): return ""
	var pad := str(Geluid._stem_vast.get_meta("pad"))
	return pad.trim_prefix(MAP) if pad.begins_with("res://") else "dier"

func test_de_opname_of_anders_dierentaal() -> void:
	_begin(false)
	waar(Geluid.stem("a1_dons_welkom_1"), "Oma Dons")
	gelijk(_klinkt(), "dier", "dierentaal, want zo is het spel")
	Staat.stel_in("gewone_stem", true)
	waar(not Geluid.praat(), "omzetten midden in een zin: die houdt op")
	waar(Geluid.stem("a1_dons_welkom_1") and Geluid.stem_duur() > 0.5, "nu met haar gewone stem")
	gelijk(_klinkt(), "a1_dons_welkom_1.ogg", "de opname van die zin")
	gelijk(Geluid._stem.pitch_scale, 1.0, "op zijn eigen hoogte")
	Geluid._zinnen["a1_dons_nieuw_1"] = Geluid._zinnen["a1_dons_welkom_1"]
	waar(Geluid.stem("a1_dons_nieuw_1"), "een zin zonder opname")
	gelijk(_klinkt(), "dier", "klinkt in dierentaal")
	waar(Geluid.stem("markt_put"), "een grapje van de plek")
	gelijk(_klinkt(), "markt_put.ogg", "heeft ook een stem")
	waar(not Geluid.stem("bestaat_niet") and not Geluid.stem(""), "onbekend: stil")
	Geluid.zet_aan("dierengeluiden", false)
	waar(Geluid.stem("a1_dons_welkom_1") and not Geluid.stem("a1_dons_nieuw_1"), "zonder dierengeluiden blijft de stem, en is er geen dierentaal")
	Staat.stel_in("gewone_stem", false)
	waar(not Geluid.stem("a1_dons_welkom_1"), "allebei uit: stil")
	_klaar()

func test_stil_als_het_kind_leest() -> void:
	_begin(true)
	waar(Geluid.stem("a1_dons_welkom_1"), "ze praat")
	Geluid.demp(true)
	waar(not Geluid.praat() and not Geluid.stem("a1_dons_welkom_1"), "het oor luistert: ook een gewone stem zwijgt")
	_klaar()

## In "Dit is {wagon}." klinkt de naam die het kind koos: <zin-id>.<waarde>.ogg.
func test_een_zelfgekozen_naam() -> void:
	_begin(true)
	Geluid.stem("a1_dons_welkom_1")
	Geluid._zinnen.erase("a2_x")
	Geluid._onthoud("a2_x", "komma", "blij", "{wagon} is {kleur}.", {})
	gelijk(Geluid._zinnen["a2_x"][4], ["wagon", "kleur"], "de namen in die zin")
	gelijk(Geluid._zinnen["a1_dons_welkom_1"][4], [], "meestal geen")
	_klaar()

func test_wat_het_eerst_komt() -> void:
	var alle := ["taal", "stem-hallo", "stem-aflevering1-bakkerij", "stem-aflevering1-begin", "stem-aflevering1-haven", "stem-aflevering1-onderweg", "stem-aflevering2-begin"]
	var gehad := []
	while true:
		var n := Stemmen.volgende(alle, "aflevering1", "haven" if gehad.size() < 3 else "zee", gehad.has)
		if n == "": break
		gehad.append(n)
	gelijk(gehad, ["stem-aflevering1-begin", "stem-aflevering1-haven", "stem-aflevering1-onderweg", "stem-aflevering1-bakkerij"], "het begin, waar het kind is, onderweg, de rest; niets van een ander verhaal")
	gelijk(Stemmen.volgende(alle, "", "", gehad.has), "", "zonder verhaal niets")

func test_de_keus_voor_grote_mensen() -> void:
	_begin(false)
	var h := await hoofd()
	h.leg_op("ouder", {})
	await beelden(3)
	waar(str(h.stand()["tekst"]).contains("Hoe praten de dieren?"), "de vraag staat er")
	_druk(h, "praat_stem")
	await beelden(2)
	waar(Geluid.gewone_stem(), "gewone stem")
	gelijk(_klinkt(), "a1_begin_a_2.ogg", "meteen te horen")
	_druk(h, "praat_dier")
	await beelden(2)
	waar(not Geluid.gewone_stem(), "dierentaal")
	gelijk(_klinkt(), "dier", "ook meteen te horen")
	waar(Brug.verstuurd.any(func(b: Dictionary) -> bool: return b["soort"] == "pakketten_weg" and b["begin"] == "stem-"), "de opnames gaan van het toestel")
	ruim_op()
	_klaar()

## Een getikt kaartje klinkt helemaal voor het verdergaat.
func test_een_getikt_kaartje() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	Hoofd.rust = false
	_begin(true)
	var ronde: LeesRonde = h.leg_op("gesprek", {"met": "dons", "kies": [{"id": "dag", "zin": ["a1_begin_a_k_dag", "Dag Oma Dons, daar ben ik!"]}]}).ronde
	var goed := []
	ronde.gebeurt.connect(func(wat: String) -> void: if wat == "goed": goed.append(Geluid.praat()))
	var t0 := Time.get_ticks_msec()
	ronde.tik_zin(0)
	gelijk(_klinkt(), "a1_begin_a_k_dag.ogg", "Komma leest het kaartje")
	while goed.is_empty() and Time.get_ticks_msec() - t0 < 5000: await beelden(1)
	gelijk(goed, [false], "pas als hij uitgepraat is gaat het verder")
	Hoofd.rust = true
	ruim_op()
	_klaar()

func _druk(h: Hoofd, naam: String) -> void:
	(h.find_child(naam, true, false) as Button).pressed.emit()

func test_de_uitleg_noemt_de_verhalen_met_een_stem() -> void:
	var o: GDScript = load("res://schermen/ouder/ouder.gd")
	var drie := ["aflevering1", "aflevering2", "aflevering3"]
	waar("alleen in het eerste verhaal" in o.stem_uitleg(["stem-hallo", "stem-aflevering1-begin", "stem-aflevering1-haven"], drie), "alleen het eerste")
	waar("alleen in de eerste twee verhalen" in o.stem_uitleg(["stem-aflevering1-begin", "stem-aflevering2-heg"], drie), "de eerste twee")
	waar("in elk verhaal" in o.stem_uitleg(drie.map(func(v: String) -> String: return "stem-%s-begin" % v), drie), "allemaal")
	waar("eerste verhaal" in o.stem_uitleg([], drie), "nog niet bekend")
