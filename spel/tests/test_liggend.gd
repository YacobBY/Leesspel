# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Liggend is het spel een opengeslagen boek: links de plaat, rechts de bladzij waar het kind leest. Waar alles dan ligt, en dat draaien altijd kan.
## Komt er een scherm bij, dan hoeft hier niets bij: de proeven gaan alle mappen langs.

const LIGGEND: Array[Vector2i] = [Vector2i(852, 640), Vector2i(920, 640), Vector2i(1024, 640), Vector2i(1280, 720), Vector2i(1368, 720)]
const RECHTOP: Array[Vector2i] = [Vector2i(800, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(600, 800), Vector2i(360, 640)]      # de eerste is net niet breed genoeg
const FIG := {"dons": {"naam": "Oma Dons", "dier": "gans", "portret": "gans@dons"}, "komma": {"naam": "Komma", "dier": "muis", "portret": "muis@komma", "volgt": true}}
const DRIE := ["De oude visser vangt een heel grote vis.", "Zullen we samen de sleutel zoeken?", "Ik loop liever over het smalle pad."]

func _vlak(c: Control) -> Rect2: return c.get_global_rect()

## Alle tekst en knoppen van dit blad liggen op zijn eigen bladzij.
func _past_op(s: Scherm, r: Rect2, wat: String) -> void:
	for c: Control in s.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is BaseButton) and not r.grow(1.0).encloses(_vlak(c)): fout("%s: '%s' ligt niet op de bladzij: %s in %s" % [wat, c.name if c is BaseButton else c.get("text"), _vlak(c), r])

func test_wanneer_het_een_boek_is() -> void:
	for m in LIGGEND:
		var h := await hoofd(m)
		waar(Hoofd.boek, "%s is een boek" % m)
		gelijk(Hoofd.links.size, Vector2(roundf(m.y * 0.75), m.y), "%s: de plaat is 3 bij 4 en zo hoog als het scherm" % m)
		waar(Hoofd.rechts.size.x >= 356.0 and Hoofd.rechts.size.x <= Hoofd.BLADZIJ, "%s: rechts is zo breed als een telefoon: %s" % [m, Hoofd.rechts.size.x])
		gelijk(Hoofd.links.end.x, Hoofd.rechts.position.x, "%s: ze liggen tegen elkaar" % m)
		waar(absf(Hoofd.links.position.x - (m.x - Hoofd.rechts.end.x)) <= 1.0, "%s: in het midden van de tafel" % m)
		waar(Hoofd.rechts.size.x < Scherm.TABLET, "%s: een blad rechts legt zich als op een telefoon" % m)
		gelijk(h.stand()["boek"], true, "en dat staat in de stand")
		ruim_op()
	for m in RECHTOP:
		var h := await hoofd(m)
		gelijk(Hoofd.boek, false, "%s is geen boek" % m)
		gelijk([Hoofd.links, Hoofd.rechts], [Rect2(), Rect2()], "%s: dan zijn er geen bladzijden" % m)
		await h.ga("wereld", {"plek": "haven"})
		var b := h.leg_op("gesprek", {"figuren": FIG.duplicate(true), "zin": "Hoi!", "wie": "dons"})
		await beelden(2)
		for s: Scherm in [h.scherm, b]: gelijk(_vlak(s), Rect2(Vector2.ZERO, m), "%s: %s is het hele scherm" % [m, s.get_meta("naam")])
		ruim_op()

func test_elk_scherm_en_elk_blad_ligt_op_zijn_bladzij() -> void:
	var h := await hoofd(Vector2i(1024, 640))
	await h.ga("wereld", {"plek": "haven"})
	gelijk(_vlak(h.scherm), Hoofd.links, "de wereld is de plaat")
	for naam in DirAccess.get_directories_at("res://schermen"):
		var s := Hoofd._maak(naam)
		waar(s.bladzij() in ["", "links", "rechts", "midden", "heel"], "%s: '%s' is geen bladzij" % [naam, s.bladzij()])
		if s is Speelvorm: gelijk(s.bladzij(), "links", "%s: een speelvorm is het toneel, dus links" % naam)
		s.free()
	for q: Array in [["gesprek", {"figuren": FIG.duplicate(true), "zin": "Hoi!", "wie": "dons"}], ["lezen", {"zinnen": DRIE}], ["leesding", {"titel": "Een bord", "regels": ["Vanavond is het feest!"]}], ["rust", {}], ["luister", {}], ["cadeau", {"kleed": "vergiet", "zeg": ["x", "knol", "blij", "Je zit vol spetters!"]}]]:
		var b := h.leg_op(q[0], q[1])
		await beelden(4)
		gelijk(h.waar(b), "rechts", "%s ligt naast de plaat" % q[0])
		gelijk(_vlak(b), Hoofd.rechts, "%s: zijn hele maat is die bladzij" % q[0])
		_past_op(b, Hoofd.rechts, q[0])
		b.klaar.emit({})
		await beelden(2)
	ruim_op()

## Wie niets van het boek weet: een scherm staat in het midden, en een blad daarop ook.
func test_wat_niets_van_het_boek_weet_staat_in_het_midden() -> void:
	var h := await hoofd(Vector2i(1024, 640))
	var s := Scherm.new()
	var b := Scherm.new()
	h.get("_onder").add_child(s)
	h.get("_boven").add_child(b)
	gelijk(h.waar(s), "midden", "een scherm")
	var oud := h.scherm
	h.scherm = s
	gelijk(h.waar(b), "midden", "een blad op zo een scherm")
	h.scherm = oud
	var m := Hoofd.vlak_van("midden")
	gelijk([m.size, m.get_center().x], [Hoofd.links.size, 512.0], "zo groot als een bladzij, in het midden")
	s.free()
	b.free()
	ruim_op()

func _tik(h: Hoofd, p: Vector2) -> void:
	for d: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = d
		e.position = p
		e.global_position = p
		h.get("_naast").gui_input.emit(e)

func test_een_tik_naast_een_gesprek_is_verder() -> void:
	var h := await hoofd(Vector2i(852, 640))
	await h.ga("wereld", {"plek": "haven"})
	var b := h.leg_op("gesprek", {"figuren": FIG.duplicate(true), "zinnen": [["a", "dons", "blij", "Dag kuiken!"], ["b", "komma", "blij", "Zij bedoelt jou."]]})
	await beelden(2)
	waar(h.get("_naast").visible, "naast het blad wordt een tik gevangen")
	_tik(h, Vector2(200, 300))
	gelijk(b.stand()["tekst"], "Zij bedoelt jou.", "een tik op de plaat")
	b.klaar.emit({})
	await beelden(2)
	waar(not h.get("_naast").visible, "ligt er geen blad, dan is de plaat weer van de wereld")
	var l := h.leg_op("lezen", {"zinnen": DRIE, "vraag": "Waarheen?", "wie": "dons"})
	await beelden(2)
	_tik(h, Vector2(200, 300))
	gelijk([l.stand()["fase"], l.stand()["pogingen"]], ["luistert", 0], "is het kind aan de beurt, dan doet zo een tik niets")
	ruim_op()

## Van staand naar liggend en terug, op elk moment: er verandert niets aan wat er staat of waar het kind is, en alles past.
func test_draaien_met_een_gesprek_een_leesding_en_een_kaart() -> void:
	for q: Array in [["gesprek", {"figuren": FIG.duplicate(true), "met": "dons", "zeg": [["a", "komma", "blij", "Kijk, daar komt oma al aan!"], ["b", "dons", "blij", "Wat een mooie dag om samen naar de haven te lopen."]]}],
			["lezen", {"zinnen": DRIE, "vraag": "Waarheen?", "wie": "dons"}], ["leesding", {"titel": "Het bord op de markt", "regels": ["Vanavond is het feest!", "Kom je ook mee?"], "wie": "komma"}],
			["leesding", {"soort": "lied", "regels": ["Waai maar, wind.", "Neem de vlieger mee."], "wie": "komma"}], ["leesding", {"soort": "zak", "laag": true, "regels": ["Woorden, ga naar huis."], "wie": "komma", "meteen": true}],
			["leesding", {"soort": "rug", "regels": ["Lieve Stoer, kom je ook?"], "wie": "komma", "nadert": {"speler": "vos@speler"}}], ["kaart", {}]]:
		var h := await hoofd(Vector2i(480, 640))
		PratendPortret.figuren = FIG.duplicate(true)
		await h.ga("wereld", {"plek": "haven"})
		var b := h.leg_op(q[0], q[1])
		await beelden(3)
		var wat := func() -> Array: return [b.stand().get("tekst", ""), b.stand().get("fase", ""), b.stand().get("zinnen", []), Staat.plek]
		var wel := func() -> Array: return h.stand()["knoppen"].keys().filter(func(n: String) -> bool: return not n.contains(":"))
		var was: Array = wat.call()
		var knoppen: Array = wel.call()
		for m: Vector2i in [Vector2i(852, 640), Vector2i(480, 640), Vector2i(1280, 720), Vector2i(540, 960), Vector2i(1024, 640)]:
			await draai(m)
			var n := "%s %s na draaien naar %s" % [q[0], q[1].get("soort", ""), m]
			waar(is_instance_valid(b) and h.blad() == b, n + ": het blad ligt er nog")
			gelijk(wat.call(), was, n + ": er verandert niets")
			gelijk(wel.call(), knoppen, n + ": wat te tikken was")
			var hier := Hoofd.vlak_van(h.waar(b)) if Hoofd.boek else Rect2(Vector2.ZERO, m)
			gelijk(_vlak(b), hier if hier.has_area() else Rect2(Vector2.ZERO, m), n + ": op zijn bladzij")
			_past_op(b, Rect2(Vector2.ZERO, m) if q[0] == "kaart" or not Hoofd.boek else hier, n)
		ruim_op()

## Draait een echt toestel, dan heeft het spel even een maat die nergens op slaat. Daarna is een blad weer precies zo groot als het was.
func test_na_het_draaien_ligt_alles_weer_op_zijn_plaats() -> void:
	for maat: Vector2i in [Vector2i(480, 640), Vector2i(540, 720), Vector2i(852, 640)]:
		for q: Array in [["gesprek", {"zinnen": [["b", "dons", "blij", "Wat een mooie dag om samen naar de haven te lopen."]]}], ["lezen", {"zinnen": DRIE, "vraag": "Waarheen?", "wie": "dons"}],
				["leesding", {"soort": "brief", "titel": "Een brief", "regels": ["Beste teller, ik kan niet slapen zolang ik wakker ben.", "Daarom tel ik schapen, maar na elf begin ik te gapen."], "wie": "komma"}],
				["leesding", {"soort": "zak", "laag": true, "regels": ["Woorden, ga maar weer naar huis."], "wie": "komma", "meteen": true}], ["leesding", {"soort": "lied", "regels": ["Waai maar, wind.", "Neem de vlieger mee."], "wie": "komma"}]]:
			var h := await hoofd(maat)
			PratendPortret.figuren = FIG.duplicate(true)
			await h.ga("wereld", {"plek": "haven"})
			var b := h.leg_op(q[0], q[1])
			await beelden(6)
			var meet := func() -> Array:
				var uit := [_vlak(b.get("_vel")), _vlak(b.get("_ballon"))]
				if b.get("_blad") != null: uit.append(_vlak(b.get("_blad")))
				for p: PratendPortret in _portretten(b): uit.append(_vlak(p))
				return uit.map(func(r: Rect2) -> Rect2: return Rect2(r.position.round(), r.size.round()))
			var eerst: Array = meet.call()
			await draai(Vector2i(1024, 640) if maat.x < maat.y else Vector2i(480, 640))
			await draai(Vector2i(1024, 1365))
			await draai(maat)
			await beelden(4)
			gelijk(meet.call(), eerst, "%s %s op %s, na heen en weer draaien" % [q[0], q[1].get("soort", ""), maat])
			ruim_op()

func _portretten(b: Scherm) -> Array: return b.get("_portretten").values().filter(func(p: PratendPortret) -> bool: return p.visible)

func test_wie_er_praat_staat_op_de_rechterbladzij() -> void:
	var h := await hoofd(Vector2i(852, 640))
	await h.ga("wereld", {"plek": "haven"})
	for g: Dictionary in [{"zin": "Hoi!", "wie": "dons"}, {"zin": "Hoi!", "wie": "dons", "opzij": true}, {"zin": "Hoi!", "wie": "dons", "helder": ["ton"]}]:
		var b := h.leg_op("gesprek", g.merged({"figuren": FIG.duplicate(true)}))
		await beelden(4)
		var p := _portretten(b)
		gelijk(p.size(), 1, "het dier is te zien: %s" % g)
		if not p.is_empty(): waar(absf(_vlak(p[0]).get_center().x - Hoofd.rechts.get_center().x) < 3.0, "in het midden van de bladzij, ook met `opzij`: %s" % g)
		waar(not b.get("_sluier").visible, "er ligt geen schaduw over de plaat")
		b.klaar.emit({})
		await beelden(2)
	# rechtop staat er bij een laag blad geen dier voor de plek; in het boek is er plaats
	var l := h.leg_op("leesding", {"soort": "lied", "regels": ["Waai maar, wind."], "wie": "komma"})
	await beelden(3)
	gelijk(_portretten(l).size(), 1, "bij het lied staat Komma er in het boek wel")
	await draai(Vector2i(480, 640))
	gelijk(_portretten(l).size(), 0, "en rechtop niet")
	await draai(Vector2i(852, 640))
	gelijk(_portretten(l).size(), 1, "en weer terug wel")
	ruim_op()

## Een stem van heel diep: het grijze ballonnetje hangt bij het gat op de plaat, niet op de bladzij waar het kind leest.
func test_een_stem_uit_een_gat_hangt_bij_de_plaat() -> void:
	var h := await hoofd(Vector2i(1024, 640))
	await h.ga("wereld", {"plek": "markt"})
	var ding: String = h.scherm.call("stand")["knoppen_van"][0] if h.scherm.call("stand").has("knoppen_van") else ""
	if ding == "":
		for n: String in h.stand()["knoppen"]: if n.begins_with("ding:"): ding = n.trim_prefix("ding:")
	var b := h.leg_op("gesprek", {"figuren": FIG.merged({"diep": {"naam": "", "ver": [ding]}}), "zinnen": [["a", "diep", "neutraal", "Hallo daar boven!"], ["b", "komma", "blij", "Wie zei dat?"]]})
	await beelden(3)
	var los: Control = b.get("_ballon")
	waar(Hoofd.links.grow(1.0).encloses(_vlak(los)), "bij %s op de plaat: %s" % [ding, _vlak(los)])
	await draai(Vector2i(600, 800))
	waar(Rect2(0, 0, 600, 800).encloses(_vlak(los)), "rechtop ook in beeld: %s" % _vlak(los))
	await draai(Vector2i(1024, 640))
	b.call("_verder")
	await beelden(3)
	waar(Hoofd.rechts.grow(1.0).encloses(_vlak(los)), "wat Komma zegt staat weer rechts")
	ruim_op()

## Cameragat en veegbalk: opzij ligt in het boek tafel, dus daar telt het niet; boven en onder wel.
func test_de_randen_in_het_boek() -> void:
	var h := await hoofd(Vector2i(852, 640))
	h.call("_op_bericht", "randen", {"breed": 852, "vier": [30, 20, 30, 16]})
	gelijk(Hoofd.randen, [0.0, 20.0, 0.0, 16.0], "opzij niet")
	await h.ga("wereld", {"plek": "haven"})
	var b := h.leg_op("gesprek", {"figuren": FIG.duplicate(true), "zin": "Hoi!", "wie": "dons"})
	await beelden(3)
	gelijk(b.veilig(), Rect2(0, 20, Hoofd.rechts.size.x, 640 - 36), "wat veilig is op de bladzij")
	for n: String in ["verder", "weg"]:
		var k: Control = b.find_child(n, true, false)
		waar(_vlak(k).position.y >= 20.0 and _vlak(k).end.y <= 624.0, "%s ligt vrij: %s" % [n, _vlak(k)])
	await draai(Vector2i(480, 640))
	gelijk(Hoofd.randen, [30.0, 20.0, 30.0, 16.0], "rechtop tellen ze weer allemaal")
	ruim_op()

## De nacht valt over de plaat; de bladzij ernaast is zolang leeg papier, en er is niets te tikken.
func test_de_nacht_ligt_op_de_plaat() -> void:
	var h := await hoofd(Vector2i(1024, 640))
	var v := Verhaal.Vlak.new(Color.BLACK, true)
	h.add_child(v)
	await beelden(2)
	gelijk(_vlak(v), Hoofd.links, "over de plaat")
	var blad: Control = v.get("_blad")
	gelijk([_vlak(blad), blad.visible, blad.mouse_filter, blad.modulate.a], [Rect2(Vector2.ZERO, h.size), true, Control.MOUSE_FILTER_STOP, 1.0], "en een lege bladzij")
	await draai(Vector2i(480, 640))
	gelijk([_vlak(v), blad.visible], [Rect2(0, 0, 480, 640), false], "rechtop over alles")
	v.free()
	ruim_op()

## Wat zich niet zelf opnieuw legt komt na het draaien opnieuw, met dezelfde gegevens, hoe vaak het toestel ook draait. Wie op het eerste blad wacht krijgt antwoord.
func test_een_paar_keer_draaien_bij_het_kiezen_van_een_dier() -> void:
	var h := await hoofd(Vector2i(480, 640))
	var b := h.leg_op("kiesdier", {"spelers": Aflevering.laad("aflevering1").gegevens["spelers"]})
	var kreeg := []
	b.klaar.connect(func(u: Dictionary) -> void: kreeg.append(u))
	for m: Vector2i in [Vector2i(852, 640), Vector2i(480, 640), Vector2i(852, 640)]:
		await draai(m)
		h.call("_na_draaien")
		await beelden(3)
		for d: String in ["hond", "poes", "konijn", "vos"]: waar(h.blad().find_child("dier_" + d, true, false) != null, "%s staat er op %s" % [d, m])
		h.call("_na_draaien")
	gelijk(h.get("_boven").get_child_count(), 2, "er blijft er maar een onder liggen, en bij dezelfde maat komt er geen nieuw")
	h.blad().klaar.emit({"speler": "vos"})
	await beelden(3)
	gelijk([kreeg, h.blad()], [[{"speler": "vos"}], null], "het antwoord komt aan, en alles is weg")
	ruim_op()

## Een laptop: Escape sluit het blad dat open ligt, en doet zonder blad niets.
func test_escape_sluit_een_blad() -> void:
	var h := await hoofd(Vector2i(852, 640))
	await h.ga("wereld", {"plek": "haven"})
	h.leg_op("kaart", {})
	await beelden(3)
	var e := InputEventKey.new()
	e.keycode = KEY_ESCAPE
	e.pressed = true
	h.call("_unhandled_key_input", e)
	await beelden(3)
	gelijk([h.blad(), h.naam], [null, "wereld"], "de kaart is dicht")
	h.call("_unhandled_key_input", e)
	await beelden(3)
	gelijk(h.naam, "wereld", "zonder blad blijft het kind waar het is")
	ruim_op()

## Ook op de smalste tablet zie je aan elke kant een randje kaft, en begint de plaat op een hele pixel van het canvas (2,25 of 1,5 per eenheid).
func test_er_is_altijd_kaft_te_zien() -> void:
	for q: Array in [[Vector2i(852, 640), 2.25], [Vector2i(920, 640), 2.25], [Vector2i(948, 640), 2.25], [Vector2i(1024, 640), 2.25], [Vector2i(1280, 720), 1.5], [Vector2i(1368, 720), 1.5]]:
		var h := await hoofd(q[0])
		var x := Hoofd.links.position.x
		waar(x >= 8.0 and q[0].x - Hoofd.rechts.end.x >= 8.0, "%s: kaft links %s en rechts %s" % [q[0], x, q[0].x - Hoofd.rechts.end.x])
		gelijk(fmod(x * q[1], 1.0), 0.0, "%s: de plaat begint op %s" % [q[0], x])
		waar(Hoofd.rechts.size.x >= 352.0 and Hoofd.rechts.size.x <= 456.0, "%s: de bladzij is %s breed" % [q[0], Hoofd.rechts.size.x])
		ruim_op()
