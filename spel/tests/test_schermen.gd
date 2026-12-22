# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Elke map in schermen/ laadt, en alles past, ook op een telefoon met een adresbalk (360 x 640).

const LANG := ["De oude visser vangt een heel grote vis.", "Zullen we samen de sleutel zoeken?", "Ik loop liever over het smalle pad."]

func test_elke_map_is_een_scherm() -> void:
	for naam in DirAccess.get_directories_at("res://schermen"):
		var s := Hoofd._maak(naam)
		waar(s != null, naam)
		if s != null: s.free()

func test_begint_met_de_titel_en_laadt_dan_het_oor() -> void:
	var h := await hoofd()
	gelijk(h.naam, "titel", "scherm")
	waar(h.stand()["knoppen"].has("speel"), "speel is meteen te tikken")
	ruim_op()

func test_onbekend_scherm_laat_alles_staan() -> void:
	var h := await hoofd()
	verwacht_fout()
	waar(await h.ga("bestaat_niet") == null, "null")
	gelijk(h.naam, "titel", "scherm")
	ruim_op()

func test_alles_past() -> void:
	for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640)]:
		var h := await hoofd(maat)
		await beelden(3)
		past(h, "titel %s" % maat)
		await h.ga("wereld", {"plek": "vijver"})
		for oor: String in ["klaar", "geen", "laadt"]:
			Oor.nu = oor
			Oor.reden = "pagina"
			var b := h.leg_op("lezen", {"zinnen": LANG})
			await beelden(4)
			past(h, "lezen %s %s" % [oor, maat])
			b.klaar.emit({})
		var g := h.leg_op("gesprek", {"zin": "Wat een mooie dag om samen naar de haven te lopen, vind je niet?"})
		await beelden(4)
		past(h, "gesprek %s" % maat)
		g.klaar.emit({})
		ruim_op()

func test_terug_sluit_het_spel_nooit() -> void:
	var h := await hoofd()
	await h.ga("wereld", {"plek": "vijver"})
	h.terug()
	await beelden(2)
	gelijk(h.naam, "titel", "terug naar de titel")
	h.terug()
	gelijk(h.naam, "titel", "en daar blijft het")
	ruim_op()

func test_wereld_meldt_tikken() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "vijver"})
	var kreeg := []
	w.connect("getikt", func(id: String) -> void: kreeg.append(id))
	w.connect("uitgang", func(id: String) -> void: kreeg.append("weg " + id))
	var v := w.vlakken()
	w.call("tik", v["ding:eend"].get_center())
	w.call("tik", v["uitgang:kust"].get_center())
	gelijk(kreeg.size(), 2, "twee tikken gemeld: %s" % [kreeg])
	gelijk(kreeg[0], "eend", "de eend")
	ruim_op()

func test_het_hele_proefverhaal() -> void:
	var h := await hoofd()
	h.begin_verhaal(Hoofd.PROEFVERHAAL)
	await beelden(3)
	h.blad().call("_verder")
	await beelden(2)
	h.scherm.emit_signal("getikt", "eend")
	await beelden(2)
	h.blad().call("_begin_luisteren")
	oor_zegt("uitslag", [[true, true, true, true, true]], 0)
	await beelden(2)
	gelijk(h.blad().stand()["zinnen"].size(), 3, "drie zinnen")
	h.blad().call("_begin_luisteren")
	oor_zegt("uitslag", [[false], [true], [false]], 1)
	await beelden(2)
	waar(str(h.stand()["tekst"]).contains("boot"), "het dier praat terug: %s" % h.stand()["tekst"])
	h.blad().call("_verder")
	await beelden(3)
	gelijk(h.naam, "titel", "klaar")
	ruim_op()

func test_een_blad_op_een_blad() -> void:
	var h := await hoofd()
	var a := h.leg_op("gesprek", {"zin": "Een."})
	var b := h.leg_op("gesprek", {"zin": "Twee."})
	waar(not a.visible and h.blad() == b, "het onderste wacht")
	h.terug()
	waar(a.visible and h.blad() == a, "en komt terug")
	ruim_op()

func test_elk_leeg_blad_gaat_dicht() -> void:
	var h := await hoofd()
	for naam: String in ["boekje", "kaart", "ouder"]:
		var b := h.leg_op(naam, {})
		await beelden(2)
		waar(h.stand()["knoppen"].has("dicht"), naam + " heeft een knop dicht")
		h.terug()
		await beelden(2)
		waar(h.blad() == null, naam + " gaat dicht met de terugknop")
	ruim_op()

func test_speel_begint_het_verhaal() -> void:
	Aflevering.dwing = Hoofd.lees_lot("dader:bol,meel:ruil")
	var h := await hoofd()
	h.begin_verhaal()
	await beelden(3)
	gelijk(h.stand()["blad"], "kiesdier", "eerst een dier kiezen")
	h.blad().klaar.emit({"speler": "vos"})
	await beelden(5)
	if Hoofd.bestaat("intro"):                                  # de film, en dan de naam van het verhaal
		for i in 60: if h.stand()["blad"] != "lezen": await beelden()
		gelijk([h.naam, h.stand()["zinnen"]], ["intro", ["De wind is weg!"]], "de naam van het verhaal")
		oor_zegt("uitslag", [[true, true, true, true]], 0)
		for i in 60: if h.naam != "wereld": await beelden()
	var s := h.stand()
	gelijk(s["scherm"], "wereld", "scherm")
	gelijk(Staat.plek, "markt", "plek")
	gelijk(Staat.verhaal.get("speler"), "vos", "speler")
	gelijk(s["verhaal"]["aflevering"], "aflevering1", "stand().verhaal")
	gelijk([s["verhaal"]["lot"]["dader"], s["verhaal"]["lot"]["meel"], s["verhaal"]["lot"]["plek_zwengel"]], ["bol", "ruil", ""], "?lot= dwingt af")
	h.stop_verhaal()
	Aflevering.dwing = {}
	ruim_op()
