# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het boekje: vier bladzijden, bladeren, en een gevonden regel nog eens lezen.

## Antwoorden zoals de motor ze geeft, los van de motor zelf.
class Nep extends Aflevering:
	func waarde(naam: String) -> String: return "bol" if naam == "dader" else ""
	func sporen() -> Array[Dictionary]:
		return [{"id": "afdruk", "tekst": "Twee heel grote voeten en een streep."}, {"id": "ding", "tekst": ""}, {"id": "getuige", "tekst": "Iemand hijgde en rook naar koek."}]
	func doelen() -> Array[Dictionary]:
		var uit: Array[Dictionary] = []
		for d: Dictionary in gegevens["doelen"]: uit.append({"id": d["id"], "tekst": d["tekst"], "klaar": d["id"] != "slot"})
		return uit

var b: Scherm

func _boekje(maat := Vector2i(360, 780), blad := "lied") -> Hoofd:
	var h := await hoofd(maat)
	var echt := Aflevering.laad("aflevering1")
	var a := Nep.new()
	a.id = echt.id
	a.gegevens = echt.gegevens
	Paneel._los = a
	Staat.zet("regel1")
	if maat.y != 640: Staat.zet("lint:markt")          # op het kleine scherm: nog geen enkel lintje
	b = h.leg_op("boekje", {"blad": blad})
	await beelden(2)
	return h

func _klaar() -> void:
	Paneel._los = null
	ruim_op()

func _knop(naam: String) -> Button:
	return b.find_child(naam, true, false)

func test_vier_bladzijden_passen_en_zijn_te_tikken() -> void:
	for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640), Vector2i(412, 915)]:
		var h := await _boekje(maat)
		for blad: String in ["sporen", "watnu", "lintjes", "lied"]:
			_knop("tab_" + blad).pressed.emit()
			await beelden(2)
			gelijk(h.stand()["bladzijde"], blad, "bladzijde")
			_past_blad(b, h, "boekje %s %s" % [blad, maat])
			var k: Dictionary = h.stand()["knoppen"]
			for naam: String in ["tab_lied", "tab_sporen", "tab_watnu", "tab_lintjes", "dicht"]:
				waar(k.has(naam) and k[naam][2] >= 44.0 and k[naam][3] >= 44.0, "%s is groot genoeg: %s" % [naam, k.get(naam)])
			var vel: Rect2 = b._pagina.get_global_rect()
			for c: Control in b._pagina.get_children():
				waar(vel.grow_individual(2, 2, 2, 50).encloses(c.get_global_rect()), "%s: %s blijft op het papier" % [blad, c.get_global_rect()])
		_klaar()

func test_alleen_gevonden_regels_zijn_te_lezen() -> void:
	var h := await _boekje()
	var k: Dictionary = h.stand()["knoppen"]
	waar(k.has("regel1"), "regel 1 is gevonden")
	waar(not k.has("regel2") and not k.has("regel3"), "de andere nog niet")
	waar(k["regel1"][3] >= 44.0, "groot genoeg")
	_klaar()

func test_een_regel_nog_eens_lezen() -> void:
	var h := await _boekje()
	_knop("regel1").pressed.emit()
	await beelden(3)
	gelijk(h.stand()["blad"], "leesding", "het leesblad ligt erop")
	h.terug()
	await beelden(2)
	gelijk(h.stand()["blad"], "boekje", "en daarna weer het boekje")
	_knop("regel1").pressed.emit()
	await beelden(3)
	h.blad().klaar.emit({"hoe": ["gelezen"]})
	await beelden(2)
	gelijk(h.stand()["blad"], "boekje", "ook na het lezen")
	var p := Paneel.new()
	h.scherm.add_child(p)
	_knop("dicht").pressed.emit()
	waar(p.molentje_draait(), "hardop gelezen: het molentje draait")
	_klaar()

func test_vegen_bladert_en_stopt_aan_de_rand() -> void:
	await _boekje()
	for stap: Array in [[300, 100, "sporen"], [300, 100, "watnu"], [100, 300, "sporen"], [100, 300, "lied"], [100, 300, "lied"], [200, 190, "lied"]]:
		for neer: bool in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = neer
			e.position = Vector2(stap[0] if neer else stap[1], 300)
			b._kaft.gui_input.emit(e)
		gelijk(b.stand()["bladzijde"], stap[2], "na vegen van %d naar %d" % [stap[0], stap[1]])
	_klaar()

func test_sluiten_en_een_onbekende_bladzijde() -> void:
	var h := await _boekje(Vector2i(360, 780), "bestaat_niet")
	gelijk(b.stand()["bladzijde"], "lied", "dan de eerste")
	_knop("dicht").pressed.emit()
	await beelden(2)
	waar(h.blad() == null, "dicht")
	_klaar()

## Als past(), maar alleen voor dit blad: wat eronder ligt is van een ander.
func _past_blad(van: Control, h: Hoofd, wat: String) -> void:
	var alles := Rect2(Vector2.ZERO, h.size).grow(0.5)
	for c: Control in van.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is BaseButton) and not alles.encloses(c.get_global_rect()):
			fout("%s: '%s' valt buiten beeld: %s" % [wat, c.name, c.get_global_rect()])
