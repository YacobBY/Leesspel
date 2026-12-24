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

## In eenheden, zoals web/shell.html ze maakt: 390x664 is 376 breed, een tablet rechtop 480, 540 of 600 (de lage zijn een iPad met de balk van Safari).
const TELEFOONS: Array[Vector2i] = [Vector2i(360, 780), Vector2i(360, 640), Vector2i(376, 640)]
const TABLETS: Array[Vector2i] = [Vector2i(480, 640), Vector2i(480, 768), Vector2i(540, 671), Vector2i(540, 720), Vector2i(600, 768), Vector2i(600, 863), Vector2i(600, 960)]

func test_alles_past() -> void:
	for maat: Vector2i in TELEFOONS + TABLETS:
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
		for soort: String in ["bord", "brief", "steenrij", "donker"]:
			var l := h.leg_op("leesding", {"soort": soort, "titel": "Het bord op de markt", "regels": ["Vanavond is het feest!", "Kom je ook mee?", "De wind doet de rest."]})
			await beelden(4)
			past(h, "leesding %s %s" % [soort, maat])
			l.klaar.emit({})
		ruim_op()

func test_elk_blad_past() -> void:
	var spelers := ["hond", "poes", "konijn", "vos"].map(func(d: String) -> Dictionary: return {"id": d, "naam": "de " + d, "plaat": d + "@speler"})
	for maat: Vector2i in TELEFOONS + TABLETS:
		var h := await hoofd(maat)
		Staat.plek = "markt"
		for q: Array in [["luister", {}], ["luister", {"nee": true}], ["spelletjes", {}], ["cadeau", {"kleed": "vergiet", "zeg": ["x", "knol", "blij", "Je zit vol spetters! Dat komt van het rennen. Mooi!"]}], ["kiesdier", {"spelers": spelers}], ["naam", {}], ["spellen", {}], ["kleerkast", {"speler": "vos"}], ["rust", {}], ["boekje", {}], ["ophalen", {"vol": true}]]:
			Oor.nu = "geen" if q[1].has("nee") else "klaar"          # doet het oor het, dan gaat het wachtblad meteen weg
			var b := h.leg_op(q[0], q[1])
			await beelden(4)
			past(h, "%s %s" % [q[0], maat])
			b.klaar.emit({})
			await beelden(1)
		ruim_op()

## Een staande tablet: het toneel vult de breedte, de tas ligt over de onderrand, en toch is alles te zien wat te tikken is en waar je kunt staan.
func test_de_wereld_op_een_tablet() -> void:
	for maat: Vector2i in [Vector2i(480, 640), Vector2i(480, 768), Vector2i(540, 671), Vector2i(600, 863)]:
		var h := await hoofd(maat)
		for plek: String in Platen.plekken():
			if Platen.plek(plek).is_empty(): continue
			var w := await h.ga("wereld", {"plek": plek})
			var p := Paneel.new()
			w.call("hang_op", p)
			await beelden(3)
			var wat := "%s %s" % [plek, maat]
			var f: float = maat.x / 270.0
			var vrij: float = p._rand_y
			waar(w._raam.size.x >= maat.x - 0.5 and w._raam.position.y <= 0.0, wat + ": het toneel vult de breedte")
			waar(not p._balk or w._raam.position.y + 360.0 * f >= vrij - 0.5, wat + ": geen lege rand boven de tas")      # past het hele toneel erboven, dan is het paneel als op een telefoon
			for s: Array in w.plek.get("staan", {}).values():
				var y: float = w.op_scherm(Platen.op_plek(w.plek, s[0], s[1])).y
				waar(y > 60.0 and y <= vrij + 0.5, "%s: een staplek op %d van %d" % [wat, y, vrij])
			for id: String in w._pijlen:
				var y: float = w.op_scherm(w._pijlen[id].position).y
				waar(y > 12.0 and y < vrij - 8.0, "%s: de pijl %s op %d" % [wat, id, y])
				waar(not p._balk or not p._kop.get_rect().has_point(w.op_scherm(w._pijlen[id].position)), "%s: de pijl %s zit achter het maatje" % [wat, id])
			var mis := _niet_te_tikken(w, vrij)
			if w._zak_schuift():                                     # dan schuif je het toneel met je vinger omlaag
				w._zak_hand = maxf(0.0, w._zak_rand.x)
				await beelden(2)
				var ook := _niet_te_tikken(w, vrij)
				mis = mis.filter(func(id: String) -> bool: return id in ook)
			waar(mis.is_empty(), "%s: te tikken: %s" % [wat, mis])
			w._zak_hand = -1.0
			p.zet_tekst("Daar ben je weer! Ik heb op de tas gepast.", "komma")      # zijn ballon ligt ook over het toneel: jij blijft te zien
			await beelden(3)
			for id: String in w._pijlen:                         # de pijl die voor de ballon opzij ging: een tik erop is een tik op de weg (behalve als er iets van het verhaal voor staat)
				var tik_: Vector2 = w.op_scherm(w._pijlen[id].get_meta("hier"))
				var raak: String = w._wat(tik_)
				waar(raak == "uitgang:" + id or raak.get_slice(":", 0) in ["voorwerp", "schuif", "praatje"], "%s: een tik op de pijl %s raakt %s" % [wat, id, raak])
			for wie: String in ["speler", "maatje"]:
				var n: Node2D = w.dier(wie)
				waar(n == null or w.op_scherm(n.voet()).y <= p._zeg.position.y, "%s: %s staat niet achter de ballon" % [wat, wie])
			past(h, wat)
		ruim_op()

## Wat er minder dan een halve vingertop van in beeld is.
func _niet_te_tikken(w: Scherm, vrij: float) -> Array:
	var v := w.vlakken()
	return v.keys().filter(func(id: String) -> bool: return minf(v[id].end.y, vrij) - maxf(v[id].position.y, 0.0) < 24.0)

## Een tablet die gedraaid wordt: een blad dat zich niet zelf opnieuw legt komt er opnieuw, en wie erop wacht krijgt nog steeds antwoord.
func test_draaien_met_een_blad_open() -> void:
	var h := await hoofd(Vector2i(360, 780))
	var kreeg := []
	var wacht := func() -> void: kreeg.append(await h.vraag("kiesdier", {"spelers": [{"id": "hond", "naam": "de hond", "plaat": "hond@speler"}, {"id": "poes", "naam": "de poes", "plaat": "poes@speler"}]}))
	wacht.call()
	await beelden(2)
	_vp.size = Vector2i(540, 720)
	await beelden(2)
	h._na_draaien()
	await beelden(2)
	past(h, "kiesdier na draaien")
	waar(h.blad().find_child("dier_poes", true, false).get_global_rect().end.x > 380.0, "de vakken staan nu weer in het midden")
	h.terug()
	await beelden(2)
	gelijk([kreeg, h.blad()], [[{}], null], "het blad is dicht en het antwoord kwam aan")
	var b := h.leg_op("leesding", {"soort": "bord", "titel": "", "regels": ["Vanavond is het feest!", "Kom je ook mee?"]})
	await beelden(3)
	var groot: float = b._bord.size.x
	_vp.size = Vector2i(360, 780)
	await beelden(3)
	waar(groot > 400.0 and b._bord.size.x < 350.0, "het bord past zich aan: %d en %d" % [groot, b._bord.size.x])
	past(h, "leesding na draaien")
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
