# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het onderpaneel: de tas, het maatje, het tekstvak en het molentje.

var w: Scherm
var p: Paneel
var kreeg := []

func _paneel(maat := Vector2i(360, 780), tas := []) -> Hoofd:
	var h := await hoofd(maat)
	for x: String in tas: Staat.pak(x)
	w = await h.ga("wereld", {"plek": "markt", "dieren": [{"id": "dons", "plaat": "gans@dons", "staplek": "gast"}]})
	p = Paneel.new()
	w.call("hang_op", p)
	kreeg = []
	p.voorwerp.connect(func(id: String) -> void: kreeg.append("hand " + id))
	p.voorwerp.connect(Callable(w, "kies_voorwerp"))
	p.kijk.connect(func(id: String) -> void: kreeg.append("kijk " + id))
	for s: String in ["hint", "kaart", "boekje", "menu"]: p.connect(s, func() -> void: kreeg.append(s))
	await beelden(2)
	return h

func _knop(naam: String) -> Button:
	return p.find_child(naam, true, false)

func test_elk_vlak_is_groot_genoeg_en_past() -> void:
	for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640), Vector2i(412, 915)]:
		var h := await _paneel(maat, ["gieter", "emmer", "zwengel"])
		_knop("tas_emmer").pressed.emit()
		await beelden(2)
		var knoppen: Dictionary = h.stand()["knoppen"]
		for naam: String in ["menu", "boekje", "kaart", "maatje", "lampje", "kijk", "tas_gieter", "tas_emmer", "tas_zwengel"]:
			waar(knoppen.has(naam), "%s is er op %s" % [naam, maat])
			if knoppen.has(naam): waar(knoppen[naam][2] >= 44.0 and knoppen[naam][3] >= 44.0, "%s is groot genoeg op %s: %s" % [naam, maat, knoppen[naam]])
		_past_blad(p, h, "paneel %s" % maat)
		for a: String in ["kijk", "tas_gieter", "tas_emmer", "tas_zwengel", "maatje"]:
			for b: String in ["kijk", "tas_gieter", "tas_emmer", "tas_zwengel", "maatje"]:
				if a < b: waar(not _knop(a).get_global_rect().grow(-1.0).intersects(_knop(b).get_global_rect()), "%s ligt niet over %s op %s" % [a, b, maat])
		ruim_op()

func test_een_voorwerp_pakken_en_loslaten() -> void:
	await _paneel(Vector2i(360, 780), ["gieter", "emmer"])
	waar(not _knop("kijk").visible, "zonder iets in de hand geen kijk")
	_knop("tas_emmer").pressed.emit()
	gelijk(p.hand, "emmer", "in de hand")
	gelijk(p.tekst(), "de emmer", "de naam staat erbij")
	_knop("kijk").pressed.emit()
	_knop("tas_gieter").pressed.emit()
	_knop("tas_gieter").pressed.emit()
	gelijk(kreeg, ["hand emmer", "kijk emmer", "hand gieter", "hand "], "signalen")
	gelijk(p.hand, "", "weer in de tas")
	waar(not _knop("kijk").visible, "kijk is weg")
	ruim_op()

func test_gebruikt_of_weg_dan_is_de_hand_leeg() -> void:
	await _paneel(Vector2i(360, 780), ["gieter", "emmer"])
	_knop("tas_emmer").pressed.emit()
	Staat.leg_weg("emmer")
	gelijk(p.hand, "", "uit de tas is uit de hand")
	waar(_knop("tas_emmer") == null or _knop("tas_emmer").is_queued_for_deletion(), "het vakje is leeg")
	_knop("tas_gieter").pressed.emit()
	w.emit_signal("gebruikt", "gieter", "dier:dons")
	gelijk(p.hand, "", "na gebruiken laat het paneel zelf los")
	ruim_op()

func test_meer_dan_vijf_dingen_schuift() -> void:
	var h := await _paneel(Vector2i(360, 780), ["gieter", "emmer", "zwengel", "meel", "fles", "bloemen", "schepnet"])
	var breed: Dictionary = h.stand()["knoppen"]
	waar(breed.has("tas_gieter") and breed.has("tas_fles"), "de eerste vijf zijn te zien")
	var v := _knop("tas_fles")
	var x := v.position.x
	var c := v.get_global_rect().get_center()
	_vinger(v, c, true)
	_schuif(v, c - Vector2(180, 0))
	_vinger(v, c - Vector2(180, 0), false)
	v.pressed.emit()
	waar(v.position.x < x - 100.0, "de rij schoof mee: %s -> %s" % [x, v.position.x])
	gelijk(p.hand, "", "schuiven pakt niets")
	var r := _knop("tas_schepnet").get_global_rect()
	waar(r.end.x <= 349.0, "het laatste vakje is helemaal te zien: %s" % r)
	Staat.leg_weg("schepnet")
	Staat.pak("vis")
	await beelden(1)
	waar(_knop("tas_vis").get_global_rect().end.x <= 349.0, "wat erbij komt is meteen te zien")
	ruim_op()

func _vinger(v: Control, q: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.global_position = q
	v.gui_input.emit(e)

func _schuif(v: Control, q: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.global_position = q
	v.gui_input.emit(e)

func test_een_tik_op_het_pijltje_schuift_de_tas() -> void:
	await _paneel(Vector2i(360, 640), ["gieter", "emmer", "zwengel", "koek", "touw"])
	p.set("_schuif", 0.0)
	p.call("_bouw_rij")
	var strook: Control = p.get("_strook")
	var tik := func(x: float) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = Vector2(x, strook.position.y + strook.size.y * 0.5) - (p.get("_tas") as Control).position
		p.call("_op_tas", e)
	tik.call(strook.position.x + strook.size.x + 8.0)
	await beelden(40)
	waar(p.get("_schuif") > 1.0, "naar rechts")
	tik.call(strook.position.x - 8.0)
	await beelden(40)
	waar(p.get("_schuif") < 1.0, "en weer terug")
	ruim_op()

func test_slepen_naar_een_dier_gebruikt_het() -> void:
	await _paneel(Vector2i(360, 780), ["emmer"])
	var op := []
	w.connect("gebruikt", func(v: String, d: String) -> void: op.append([v, d]))
	var v := _knop("tas_emmer")
	var c := v.get_global_rect().get_center()
	var doel: Vector2 = w.vlakken()["dier:dons"].get_center()
	_vinger(v, c, true)
	_schuif(v, c - Vector2(0, 40))
	gelijk(p.hand, "emmer", "eruit getrokken is in de hand")
	_schuif(v, doel)
	_vinger(v, doel, false)
	for i in 200:
		if not op.is_empty(): break
		await beelden(1)
	gelijk(op, [["emmer", "dier:dons"]], "gebruikt op het dier")
	gelijk(p.hand, "", "en de hand is leeg")
	# naast alles: terug in het vakje
	v = _knop("tas_emmer")
	_vinger(v, c, true)
	_schuif(v, c - Vector2(0, 40))
	_vinger(v, Vector2(180, 700), false)
	gelijk(p.hand, "", "naast alles losgelaten: terug in de tas")
	waar(Staat.in_tas("emmer"), "en niet kwijt")
	ruim_op()

func test_de_vier_knoppen_en_het_maatje() -> void:
	await _paneel()
	for naam: String in ["menu", "boekje", "kaart", "maatje"]: _knop(naam).pressed.emit()
	gelijk(kreeg, ["menu", "boekje", "kaart", "hint"], "signalen")
	p.wip_maatje(true)
	waar(p.stand()["wipt"], "hij wipt")
	_knop("maatje").pressed.emit()
	waar(not p.stand()["wipt"], "na een hint is hij rustig")
	ruim_op()

func test_het_molentje_draait_en_staat_dan_stil() -> void:
	await _paneel()
	waar(not p.molentje_draait(), "er staat geen wind")
	p.draai_molentje(6)
	waar(p.molentje_draait(), "het draait")
	p._molen._process(10.0)
	waar(not p.molentje_draait(), "en houdt weer op")
	ruim_op()

func test_tekst() -> void:
	await _paneel()
	gelijk(p.tekst(), "De markt", "in rust: waar je bent")
	p.zet_tekst("Een schepnet. Niet voor muizen, hoop ik.", "komma")
	gelijk(p.tekst(), "Een schepnet. Niet voor muizen, hoop ik.", "ballon")
	p.zet_tekst("")
	gelijk(p.tekst(), "De markt", "weer in rust")
	# de langste dierzin van elke aflevering past naast het maatje, boven de tas en onder de knoppen
	for a in Aflevering.lijst():
		p.zet_tekst("W".repeat(3) + " woordje".repeat(9), "komma")
		var r := p._zeg.get_global_rect()
		waar(r.position.x >= 80.0 and r.end.x <= 356.0 and r.position.y > 64.0, "ballon past: %s" % r)
	ruim_op()

func test_spullen_vliegen_naar_het_eerste_lege_vakje() -> void:
	await _paneel(Vector2i(360, 780), ["gieter"])
	var d: Control = boom().get_nodes_in_group("tas_doel").filter(func(n: Node) -> bool: return p.is_ancestor_of(n))[0]
	waar(d.get_global_rect().grow(1.0).intersects(Rect2(81, 580, 60, 70)), "naast de gieter: %s" % d.get_global_rect())
	ruim_op()

## Als past(), maar alleen voor dit blad: wat eronder ligt is van een ander.
func _past_blad(van: Control, h: Hoofd, wat: String) -> void:
	var alles := Rect2(Vector2.ZERO, h.size).grow(0.5)
	for c: Control in van.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is BaseButton) and not alles.encloses(c.get_global_rect()):
			fout("%s: '%s' valt buiten beeld: %s" % [wat, c.name, c.get_global_rect()])

## De fles met de brief: een kind tikt erop en verwacht de brief.
func test_een_brief_gaat_bij_de_eerste_tik_open() -> void:
	await _paneel(Vector2i(360, 780), ["fles", "gieter"])
	_knop("tas_fles").pressed.emit()
	gelijk([kreeg, p.hand], [["kijk fles"], ""], "meteen lezen, niets in de hand")
	Staat.zet("regel2")
	_knop("tas_fles").pressed.emit()
	gelijk(p.hand, "fles", "is hij gelezen, dan kun je hem gebruiken")
	ruim_op()

func test_het_molentje_en_het_oor_vertellen_wat_ze_zijn() -> void:
	await _paneel()
	var soorten := []
	p.vast.connect(func(s: String) -> void: soorten.append(s))
	for c: Control in [p._molen, p._lampje]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		c.gui_input.emit(e)
	gelijk(soorten, ["molentje", "oor_oor"], "soorten")
	waar(p.molentje_draait(), "en het molentje draait even")
	for a in Aflevering.lijst():
		if a["id"] == "aflevering1": for s: String in ["molentje", "oor_oor", "oor_laadt", "oor_hand"]: waar(Aflevering.laad(a["id"]).gegevens["vast"].has(s), "zin voor " + s)
	ruim_op()

func test_het_lampje_probeert_het_nog_eens() -> void:
	await _paneel()
	var keer := [0]
	p.oor.connect(func() -> void: keer[0] += 1)
	Oor.met_pagina = func() -> bool: return true
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	p._lampje.gui_input.emit(e)
	gelijk(keer[0], 0, "het oor doet het")
	Oor.nu = "geen"
	p._lampje.gui_input.emit(e)
	gelijk(keer[0], 1, "het oor doet het niet")
	Oor.met_pagina = func() -> bool: return Brug.aan()
	ruim_op()

## Het kind leest zelf: de zin blijft staan tot de volgende tik, maar altijd lang genoeg.
func test_de_zin_van_het_maatje_blijft_staan() -> void:
	await _paneel()
	Hoofd.rust = false
	p.zet_tekst("Hier woont een mol.", "komma")
	p._process(30.0)
	gelijk(p.tekst(), "Hier woont een mol.", "na een halve minuut staat hij er nog")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	p._input(e)
	p._process(0.1)
	gelijk(p.tekst(), "De markt", "gelezen, en een tik ruimt hem op")
	p.zet_tekst("Hier woont een mol.", "komma")
	p._input(e)
	p._process(2.0)
	gelijk(p.tekst(), "Hier woont een mol.", "een snelle tik haalt hem niet weg voor hij uit is")
	p._process(5.0)
	gelijk(p.tekst(), "De markt", "daarna wel")
	p.zet_tekst("Hier woont een mol.", "komma")
	p._process(61.0)
	gelijk(p.tekst(), "De markt", "en na een minuut vanzelf")
	ruim_op()

func test_een_plaatje_bij_de_hint() -> void:
	await _paneel()
	p.zet_tekst("Er zit een gat in de takel. Daar hoort dit in.", "komma", "tas/zwengel")
	var r := p._zeg.get_global_rect()
	waar(p._zeg.plaatje == "tas/zwengel" and r.end.x <= 356.0 and r.position.y > 64.0, "past: %s" % r)
	p.zet_tekst("Een zin.", "komma", "tas/bestaat_niet")
	gelijk(p._zeg.plaatje, "", "een plaat die er niet is geeft niets")
	ruim_op()

## Ook wat het maatje buiten een gesprek zegt leest het kind zelf: een tik op een woord spelt het, en loopt niet naar wat erachter ligt.
func test_een_woord_van_het_maatje_spellen() -> void:
	await _paneel()
	Hoofd.rust = false
	p.zet_tekst("Hier woont een mol.", "komma")
	await beelden(3)
	var punt: Vector2 = p._zeg.zin.woord_vlak(3).get_center()
	waar(p._zeg.get_global_rect().encloses(p._zeg.zin.woord_vlak(3)), "de zin staat in de ballon")
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = punt
		e.global_position = punt
		_vp.push_input(e, true)
	gelijk(Voorzeg.nu.woord if Voorzeg.nu != null else "", "mol", "gespeld")
	p._process(60.0)
	gelijk(p.stand()["paneel"], "Hier woont een mol.", "de ballon blijft zolang staan")
	Voorzeg.stop_nu()
	ruim_op()
