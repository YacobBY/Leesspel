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

const MATEN: Array[Vector2i] = [Vector2i(360, 780), Vector2i(360, 640), Vector2i(412, 915), Vector2i(768, 1024)]

## Alles wat op de kaart staat en open is: groot genoeg om te tikken, in beeld, en niet over een ander heen.
func _keur(h: Hoofd, alles: Array, wat: String) -> void:
	_past_blad(k, h, wat)
	var v: Dictionary = h.stand()["knoppen"]
	for id: String in alles:
		waar(v.has("plek_" + id), "%s: %s staat op de kaart" % [wat, id])
		if not v.has("plek_" + id): continue
		var r: Array = v["plek_" + id]
		waar(r[2] >= 44.0 and r[3] >= 44.0, "%s: %s is groot genoeg: %s" % [wat, id, r])
		for ander: String in alles:
			if ander > id and v.has("plek_" + ander):
				var q: Array = v["plek_" + ander]
				waar(not Rect2(r[0], r[1], r[2], r[3]).grow(-0.6).intersects(Rect2(q[0], q[1], q[2], q[3])), "%s: %s ligt niet over %s" % [wat, id, ander])

func test_alle_plekken_passen_en_liggen_los_van_elkaar() -> void:
	var alles: Array = Platen._json("res://beeld/kaart.json")["plekken"].keys()
	for maat in MATEN:
		_keur(await _kaart(maat, alles), alles, "kaart %s" % maat)
		ruim_op()

## De kaart in een verhaal dat al loopt.
func _kaart_van(id: String, vlaggen: Array, maat: Vector2i, hier: String) -> Hoofd:
	var h := await hoofd(maat)
	Staat.verhaal = {"aflevering": id, "speler": "poes", "zaad": 1, "begonnen": true}
	var v := (load("res://kern/verhaal.gd") as GDScript).new() as Node
	v.set("afl", Aflevering.laad(id))
	h.add_child(v)
	for vlag: String in vlaggen: Staat.zet(vlag, true)
	k = h.leg_op("kaart", {"hier": hier})
	uit = []
	k.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	await beelden(2)
	return h

## Aflevering 2 en later hebben eigen plekken, en dus een eigen kaart: gereedschap/kunst/onderdelen/kaarten.gd. Klopt hier de lijst niet, bak die dan opnieuw.
func test_een_verhaal_met_een_eigen_kaart() -> void:
	var keer := 0
	for a in Aflevering.lijst(true):
		var bron: Dictionary = Platen._json("res://beeld/kaart_afl%d.json" % int(a["nummer"]))
		if bron.is_empty(): continue
		keer += 1
		var afl := Aflevering.laad(a["id"])
		var w: Dictionary = afl.gegevens["wereld"]
		var alles: Array = w["plekken"] + w["uitstapjes"]
		var geweest: Array = alles.map(func(p: String) -> String: return "was:" + p)
		gelijk(_op_volgorde(bron["plekken"].keys()), _op_volgorde(alles), "%s: precies de plekken van dit verhaal" % a["id"])
		var open: Array = w.get("dicht", []).map(func(d: Dictionary) -> Variant: return d.get("tenzij")).filter(func(t: Variant) -> bool: return t is String)
		var gezien := {}
		for vlaggen: Array in [[], open]:                       # aan het begin, en als elke weg open is
			for maat in MATEN:
				var h := await _kaart_van(a["id"], geweest + vlaggen, maat, str(w["start"]["plek"]) if vlaggen.is_empty() else str(alles[1]))
				gelijk(k._vel_naam, "kaart_afl%d" % int(a["nummer"]), "%s: zijn eigen kaart" % a["id"])
				_keur(h, k._open, "%s %s, %s" % [a["id"], "open" if not vlaggen.is_empty() else "begin", maat])
				for p: String in alles:
					if k._plekken.has(p): gezien[p] = true
					else: waar(Paneel.aflevering().verdwenen(p) or bron["plekken"][p].get("later", false), "%s: %s hoort op de kaart" % [a["id"], p])
				ruim_op()
		gelijk(gezien.size(), alles.size(), "%s: elke plek komt er een keer op" % a["id"])
	waar(keer >= 2, "aflevering 2 en 3 hebben een eigen kaart")

func _op_volgorde(l: Array) -> Array:
	var u := l.duplicate()
	u.sort()
	return u

func test_thuis_is_eerst_dicht() -> void:
	await _kaart_van("aflevering3", ["was:kas"], Vector2i(390, 844), "kas")
	waar(k._plekken.has("wagon") and not "wagon" in k._open, "thuis staat erop, maar je kunt er nog niet heen")
	var v: Array = k._plekken["wagon"]["vlak"]
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(v[0] + v[2] * 0.5, v[1] + v[3] * 0.5) * k.PX
	k.call("_op_tik", e)
	waar("sneeuw" in k.stand()["zegt"], "iemand zegt waarom: %s" % k.stand()["zegt"])
	gelijk([k.stand()["pad"], uit], [0, []], "geen pad, en je gaat nergens heen")
	gelijk(k._plaat("wagon"), "plek/wagon_vol", "vol met sneeuw")
	ruim_op()
	await _kaart_van("aflevering3", ["was:kas", "sneeuw_buiten"], Vector2i(390, 844), "kas")
	k.call("_op_tik", e)
	gelijk(k.stand()["zegt"], "Naar huis? Straks. Dot wacht op de berg.", "de sneeuw is de deur uit, maar de slee gaat voor")
	gelijk(k._plaat("wagon"), "plek/wagon", "en hij is niet meer vol")
	ruim_op()
	await _kaart_van("aflevering3", ["was:kas", "sleep_klaar"], Vector2i(390, 844), "kas")
	k.call("reis", "wagon")
	if uit.is_empty(): await k.klaar
	gelijk(uit, [{"plek": "wagon"}], "later wel")
	ruim_op()

## Op de berg is het altijd winter, maar de kaart laat zien hoe het in het dal is.
func test_de_kaart_kijkt_niet_naar_waar_je_staat() -> void:
	for stap: Array in [["winter", [], "kaart_afl3.png"], ["binnensneeuw", [], "kaart_afl3.png"], ["winter", ["sneeuw_buiten"], "kaart_afl3_winter.png"]]:
		await _kaart_van("aflevering3", ["was:kas"] + stap[1], Vector2i(390, 844), "sneeuwtop")
		Platen.zet_jaar(stap[0])                                 # een nieuw spel begint in de zomer
		k._kies_beeld(Paneel.aflevering(), "")
		gelijk(k._beeld.resource_path.get_file(), stap[2], "%s %s" % stap.slice(0, 2))
		ruim_op()
		Platen.zet_jaar("")

func test_een_tik_ernaast_sluit_bij_het_loslaten() -> void:
	await _kaart()
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		k._sluier.gui_input.emit(e)
		gelijk(uit, [] if neer else [{}], "neer: %s" % neer)
	ruim_op()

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

## Een verhaal dat in de nacht speelt heeft ook een kaart in de nacht, tot de zon op is.
func test_in_de_nacht_is_de_kaart_donker() -> void:
	for stap: Array in [[[], "kaart_afl4_nacht.png"], [["zon_op"], "kaart_afl4.png"]]:
		await _kaart_van("aflevering4", ["was:sporenveld"] + stap[0], Vector2i(360, 640), "sporenveld")
		gelijk(k._beeld.resource_path.get_file(), stap[1], str(stap[0]))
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
	for a in Aflevering.lijst(true):
		var w: Dictionary = Aflevering.laad(a["id"]).gegevens["wereld"]
		var eigen: Dictionary = Platen._json("res://beeld/kaart_afl%d.json" % int(a["nummer"]))
		var d: Dictionary = eigen if not eigen.is_empty() else Platen._json("res://beeld/kaart.json")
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
