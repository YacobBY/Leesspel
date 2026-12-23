# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het plakboek: de foto's, de bladzijden en de leesbladen die meer doen.

func _plaatje(k: Color) -> Image:
	var i := Image.create_empty(200, 150, false, Image.FORMAT_RGB8)
	i.fill(k)
	return i

func test_foto_bewaren_en_welke_blijft() -> void:
	Bladzij.rond_af("proefje", "oud")
	waar(Bladzij.bewaar(_plaatje(Color.RED), "proefje"), "bewaard")
	gelijk(Bladzij.foto("proefje").get_size(), Vector2(200, 150), "terug te lezen")
	waar(Bladzij.bewaar(_plaatje(Color.BLUE), "proefje", 1, true), "een klad ernaast")
	Bladzij.rond_af("proefje", "oud")
	gelijk(Bladzij.foto("proefje").get_image().get_pixel(9, 9), Color.RED, "oud blijft")
	Bladzij.bewaar(_plaatje(Color.BLUE), "proefje", 1, true)
	Bladzij.rond_af("proefje", "nieuw")
	gelijk(Bladzij.foto("proefje").get_image().get_pixel(9, 9), Color.BLUE, "nieuw komt ervoor in de plaats")
	var f := FileAccess.open(Bladzij.pad("proefje"), FileAccess.WRITE)
	f.store_string("geen plaatje")
	f.close()
	waar(not Bladzij.bewaar(null, "proefje"), "geen beeld is geen fout")
	DirAccess.remove_absolute(Bladzij.pad("proefje"))
	waar(Bladzij.foto("proefje") == null, "weg is weg")

func test_plakboek_op_elke_maat() -> void:
	for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640)]:
		var h := await hoofd(maat)
		Staat.boek = {"klaar": {"aflevering1": {"keer": 1}, "aflevering2": {"keer": 1}, "aflevering3": {"keer": 1}, "aflevering4": {"keer": 1}, "aflevering5": {"keer": 1}}}
		Staat.verhaal = {"aflevering": "aflevering1"}
		var b := h.leg_op("boekje", {"blad": "jaar"})
		await beelden(3)
		gelijk(h.stand()["bladzijde"], "jaar", "het vijfde tabje")
		var soorten := {}
		for i in 12:
			past(h, "plakboek %s" % [h.stand().get("plakboek")])
			soorten[h.stand()["plakboek"]["soort"]] = true
			var k: Button = b.find_child("blad_verder", true, false)
			if k != null: k.pressed.emit()
			await beelden(2)
		gelijk(soorten.size(), 5 if Platen.heeft("plakboek_beestjes", "markt#0") else 4, "verhalen, regels, stenen, letters en (als ze getekend zijn) beestjes: %s" % [soorten.keys()])
		h.blad().terug()
		Staat.boek = {}
		ruim_op()

func test_zonder_een_verhaal_uit_vier_tabjes() -> void:
	var h := await hoofd()
	Staat.boek = {}
	Staat.verhaal = {"aflevering": "aflevering1"}
	h.leg_op("boekje", {})
	waar(not h.stand()["knoppen"].has("tab_jaar"), "zoals het was")
	ruim_op()

func _blad(h: Hoofd, g: Dictionary) -> Scherm:
	var b := h.leg_op("leesding", g)
	b.ronde._lees_over = 0.0
	b.ronde._mee_keer = 1
	return b

const DONKER := {"soort": "donker", "titel": "", "wie": "komma", "regels": [["d1", "Het is hier erg donker."], ["d2", "Ik ben niet bang, zei de muis."]]}

func test_twaalf_woorden_twaalf_tikken() -> void:
	tikken_mag = true
	var h := await hoofd()
	Oor.nu = "geen"
	var b := _blad(h, DONKER)
	var kwam := []
	var regels := []
	var uit := []
	b.ronde.woord.connect(func(z: int, n: int, ja: bool) -> void: kwam.append([z, n, ja]))
	b.ronde.regel.connect(func(n: int) -> void: regels.append(n))
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	var tikken := 0
	var brandt := 0
	while uit.is_empty() and tikken < 30:
		tikken += 1
		brandt = b._snoer.brandt()
		b.ronde.tik_zin(0)
		await beelden(2)
	gelijk(tikken, 12, "twaalf tikken")
	gelijk(kwam, range(5).map(func(n: int) -> Array: return [0, n, true]) + range(7).map(func(n: int) -> Array: return [1, n, true]), "elk woord een keer, op volgorde")
	gelijk(regels, [0, 1], "elke regel een keer")
	gelijk(brandt, 11, "elk woord een lampje")
	ruim_op()

func test_met_de_stem_hetzelfde_rijtje() -> void:
	var h := await hoofd()
	var b := _blad(h, DONKER)
	var kwam := []
	var regels := []
	b.ronde.woord.connect(func(z: int, n: int, ja: bool) -> void: kwam.append([z, n, ja]))
	b.ronde.regel.connect(func(n: int) -> void: regels.append(n))
	var j := true
	var n := false
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [[j, j, n, n, n, n, n, n, n, n, n, n]])
	oor_zegt("tussen", [[j, j, n, j, j, j, j, n, n, n, n, n]])
	gelijk(regels, [0], "de eerste regel is uit")
	gelijk(kwam.size(), 6, "zes gehoord")
	oor_zegt("uitslag", [[j, j, n, j, j, j, j, j, j, j, j, j]], 0)
	await beelden(2)
	gelijk(kwam.size(), 12, "twaalf keer `woord`")
	gelijk(kwam[-1], [0, 2, false], "het gemiste woord komt een keer, aan het eind")
	gelijk(regels, [0, 1], "elke regel een keer")
	ruim_op()

func test_leesbladen_op_360_bij_640() -> void:
	for soort: String in ["donker", "rug", "hoorn", "zak", "pot"]:
		for laag: bool in [false, true]:
			if laag and soort == "rug": continue
			var h := await hoofd(Vector2i(360, 640))
			var g := DONKER.duplicate()
			g.merge({"soort": soort, "laag": laag, "steen": "laatste", "leeg": "eerste", "nadert": {"figuur": "bol", "plaat": "kangoeroe@bakker", "speler": "hond@speler"}}, true)
			var b := _blad(h, g)
			await beelden(4)
			if laag: b._op_verder()
			await beelden(4)
			past(h, "%s laag=%s" % [soort, laag])
			waar(b.stand()["fase"] in ["luistert", "klaar"], "%s: het kind is aan de beurt" % soort)
			ruim_op()
