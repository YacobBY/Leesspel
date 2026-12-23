# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De kaart van het dal: wolkjes over wat je niet kent, en meteen reizen naar wat je wel kent.

var k: Scherm
var uit := []

func _kaart(maat := Vector2i(360, 780), was := ["markt", "bakkerij", "vijver", "bosrand"], hier := "markt") -> Hoofd:
	var h := await hoofd(maat)
	for p: String in was: Staat.zet("was:" + p)
	k = h.leg_op("kaart", {"hier": hier})
	uit = []
	k.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	await beelden(2)
	return h

## Per kaart: de gewone, en die van een verhaal met eigen plekken. Alleen wat samen op een kaart staat mag niet over elkaar liggen.
func test_alle_plekken_passen_en_liggen_los_van_elkaar() -> void:
	var kaarten := {"kaart": ""}
	for a in Aflevering.lijst(): kaarten[Aflevering.laad(a["id"]).gegevens["wereld"].get("kaart", "kaart")] = a["id"]
	kaarten["kaart"] = ""
	waar(kaarten.has("kaart_afl2"), "aflevering 2 heeft een eigen kaart")
	for naam: String in kaarten:
		var alles: Array = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % naam))["plekken"].keys()
		for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640), Vector2i(412, 915)]:
			var h := await hoofd(maat)
			if kaarten[naam] != "": Aflevering.laad(kaarten[naam]).begin("hond", 5)
			for p: String in alles: Staat.zet("was:" + p)
			k = h.leg_op("kaart", {"hier": alles[0]})
			await beelden(2)
			_past_blad(k, h, "%s %s" % [naam, maat])
			var v: Dictionary = h.stand()["knoppen"]
			for id: String in alles:
				waar(v.has("plek_" + id), "%s staat op de kaart" % id)
				if not v.has("plek_" + id): continue
				var r: Array = v["plek_" + id]
				waar(r[2] >= 44.0 and r[3] >= 44.0, "%s is groot genoeg: %s" % [id, r])
				for ander: String in alles:
					if ander > id and v.has("plek_" + ander):
						var q: Array = v["plek_" + ander]
						waar(not Rect2(r[0], r[1], r[2], r[3]).grow(-0.6).intersects(Rect2(q[0], q[1], q[2], q[3])), "%s ligt niet over %s" % [id, ander])
			ruim_op()
	Paneel._los = null                                          # de andere proeven gaan weer over de gewone kaart

func test_alleen_waar_je_was_is_te_tikken() -> void:
	var h := await _kaart()
	var v: Dictionary = h.stand()["knoppen"]
	for id: String in ["markt", "bakkerij", "vijver", "bosrand"]: waar(v.has("plek_" + id), id + " is open")
	for id: String in ["haven", "molen", "grot", "station"]: waar(not v.has("plek_" + id), id + " zit onder een wolk")
	k.call("reis", "haven")
	gelijk(uit, [], "naar een onbekende plek ga je niet")
	ruim_op()

func test_een_tik_brengt_je_er_meteen() -> void:
	var h := await _kaart()
	(k.find_child("plek_bosrand", true, false) as Button).pressed.emit()
	gelijk(uit, [{"plek": "bosrand"}], "de uitkomst")
	await beelden(2)
	waar(h.blad() == null, "de kaart is weg")
	ruim_op()

func test_hier_en_dicht_geven_niets() -> void:
	await _kaart()
	k.call("reis", "markt")
	gelijk(uit, [{}], "je bent er al")
	ruim_op()
	await _kaart()
	(k.find_child("dicht", true, false) as Button).pressed.emit()
	gelijk(uit, [{}], "dicht")
	ruim_op()

func test_de_speld_loopt_langs_de_wegen() -> void:
	await _kaart()
	gelijk(k.call("_route", "bosrand"), ["vijver", "bosrand"], "via de vijver")
	gelijk(k.call("_route", "bakkerij"), ["bakkerij"], "de deur uit")
	ruim_op()
	await _kaart(Vector2i(360, 780), ["markt", "strand"])
	gelijk(k.call("_route", "strand"), ["strand"], "geen bekende weg: in een sprong")
	ruim_op()

func test_wat_erbij_kwam_waait_open() -> void:
	(load("res://schermen/kaart/kaart.gd") as GDScript).set("_gezien_bij", "-")
	await _kaart()
	gelijk(k._nieuw, [], "de eerste keer is er niets nieuws")
	k.klaar.emit({})
	Staat.zet("was:haven")
	k = Hoofd.nu.leg_op("kaart", {"hier": "haven"})
	gelijk(k._nieuw, ["haven"], "nieuw sinds de vorige keer")
	gelijk(k._vlakbij.has("strand"), true, "het strand schemert door zijn wolk")
	gelijk(k._vlakbij.has("sneeuwtop"), false, "ver weg niet")
	ruim_op()

func test_elke_plek_van_het_verhaal_staat_op_de_kaart() -> void:
	for a in Aflevering.lijst():
		var w: Dictionary = Aflevering.laad(a["id"]).gegevens["wereld"]
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % w.get("kaart", "kaart")))
		for id: String in w["plekken"] + w["uitstapjes"]: waar(d["plekken"].has(id), "%s: %s" % [a["id"], id])

## Als past(), maar alleen voor dit blad: wat eronder ligt is van een ander.
func _past_blad(van: Control, h: Hoofd, wat: String) -> void:
	var alles := Rect2(Vector2.ZERO, h.size).grow(0.5)
	for c: Control in van.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is BaseButton) and not alles.encloses(c.get_global_rect()):
			fout("%s: '%s' valt buiten beeld: %s" % [wat, c.name, c.get_global_rect()])

func test_een_wolkje_wijst_de_weg() -> void:
	await _kaart()
	var v: Array = k._plekken["haven"]["vlak"]
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(v[0] + v[2] * 0.5, v[1] + v[3] * 0.5) * k.PX
	k.call("_op_tik", e)
	waar(k.stand()["zegt"] != "", "het maatje zegt dat je er eerst heen moet lopen")
	gelijk(k.stand()["pad"], 3, "het pad: markt, vijver, haven")
	gelijk(uit, [], "en je gaat nergens heen")
	k._process(k.PAD_S + 10.0)                              # lang genoeg om het te lezen
	gelijk([k.stand()["zegt"], k.stand()["pad"]], ["", 0], "daarna is het weer rustig")
	k.call("_wijs", "sneeuwtop")
	gelijk(k.stand()["pad"], 0, "een plek van een later verhaal heeft geen pad")
	waar(k.stand()["zegt"] != "", "maar wel een zin")
	ruim_op()

func test_een_plek_van_later_staat_er_pas_als_je_ervan_weet() -> void:
	await _kaart()
	waar(not k._plekken.has("wagon") and not k._plekken.has("hol"), "in dit verhaal bestaan de wagon en het hol nog niet: ook geen wolkje")
	k.klaar.emit({})
	Staat.zet("was:hol")
	k = Hoofd.nu.leg_op("kaart", {"hier": "hol"})
	waar("hol" in k._open and Platen.heeft("kaart", "plek/hol"), "wie er was, ziet het staan")
	await beelden()
	ruim_op()
