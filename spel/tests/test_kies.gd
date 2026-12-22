# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het blad met alle verhalen, en het halen van een verhaal. Zes verhalen passen op het kleinste scherm; een verhaal dat loopt gaat aan de kant en komt terug.

const ZES := ["De wind is weg", "De woorden vallen uit de draad", "Een heel lange naam voor een verhaal", "Vier", "Vijf", "Zes"]

func _verhalen() -> Array:
	return range(6).map(func(i: int) -> Dictionary: return {"id": "aflevering%d" % (i + 1), "nummer": i + 1, "titel": ZES[i]})

func _knop(h: Hoofd, naam: String) -> Button:
	return (h.blad() if h.blad() != null else h.scherm).find_child(naam, true, false) as Button

func _loopt(plek := "molen") -> void:
	Staat.plek = plek
	Staat.zet("begin_klaar")
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "vos", "zaad": 1, "begonnen": true, "intro": true}

func _schoon() -> void:
	Staat.wis_alles()
	for id: String in Staat.geparkeerd(): DirAccess.remove_absolute(Staat._parkeerplek(id))
	Hoofd.dwing = []
	Pakket.in_kas = {}
	Pakket.net = true

func test_zes_verhalen_en_hun_tekens() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780)]:
		_schoon()
		var h := await hoofd(maat)
		_loopt()
		Staat.boek = {"speler": "vos", "klaar": {"aflevering2": {"keer": 1, "lintjes": 4}}}
		var b := h.leg_op("kies", {"verhalen": _verhalen()})
		await beelden(4)
		var s := h.stand()
		gelijk(s["verhalen"], {"aflevering1": "bezig", "aflevering2": "uit", "aflevering3": "", "aflevering4": "", "aflevering5": "", "aflevering6": ""}, "de tekens")
		for i in 6:
			var k: Array = s["knoppen"].get("afl_aflevering%d" % (i + 1), [0, 0, 0, 0])
			waar(k[3] >= 77.0 and k[2] >= 300.0, "%s: rij %d is er helemaal: %s" % [maat, i + 1, k])
		waar(s["knoppen"].has("mijn_dier") and s["knoppen"].has("dicht"), "je dier en terug")
		for l: Label in b.find_children("*", "Label", true, false): waar(l.get_line_count() * l.get_line_height() <= l.size.y + 1.0, "'%s' past" % l.text)
		past(h, "kies %s" % maat)
		_knop(h, "afl_aflevering1").pressed.emit()
		await beelden(2)
		gelijk(h.stand()["vakje"], "aflevering1", "bij een verhaal dat loopt eerst: verder of opnieuw")
		waar(h.stand()["knoppen"].has("verder") and h.stand()["knoppen"].has("nieuw"), "met twee knoppen")
		h.terug()
		await beelden(2)
		gelijk([h.stand()["vakje"], h.stand()["blad"]], ["", "kies"], "terug: eerst het vakje")
		var uit := []
		b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
		_knop(h, "afl_aflevering3").pressed.emit()
		gelijk(uit, [{"aflevering": "aflevering3", "hoe": "nieuw"}], "een nieuw verhaal: meteen")
		ruim_op()
	_schoon()

func test_een_ander_dier() -> void:
	_schoon()
	var h := await hoofd()
	_loopt()
	Staat.boek = {"speler": "vos"}
	h.leg_op("kies", {"verhalen": _verhalen()})
	await beelden(2)
	_knop(h, "mijn_dier").pressed.emit()
	await beelden(2)
	gelijk(h.stand()["blad"], "kiesdier", "het blad met de dieren")
	_knop(h, "dier_poes").pressed.emit()
	await beelden(2)
	gelijk([Staat.boek["speler"], Staat.verhaal["speler"], h.stand()["dier"]], ["poes", "poes", "poes"], "en dat ben je dan overal")
	ruim_op()
	_schoon()

func test_de_titel_met_meer_verhalen() -> void:
	_schoon()
	var h := await hoofd()
	waar(not h.stand()["knoppen"].has("kies"), "een verhaal: de titel blijft zoals hij was")
	ruim_op()
	Hoofd.dwing = ["proef2"]
	if Hoofd.verhalen().size() < 2: return
	h = await hoofd(Vector2i(360, 640))
	var k: Dictionary = h.stand()["knoppen"]
	waar(k.has("speel") and k.has("kies"), "de eerste keer: Speel, en zacht de andere verhalen: %s" % [k.keys()])
	_loopt()
	await h.ga("titel")
	await beelden(2)
	k = h.stand()["knoppen"]
	waar(k.has("verder") and k.has("kies") and not k.has("speel"), "er loopt een verhaal: %s" % [k.keys()])
	Staat.verhaal = Staat.verhaal.merged({"klaar": true}, true)
	Staat.boek = {"klaar": {"aflevering1": {"keer": 1, "lintjes": 8, "speler": "vos", "dader": "bol"}}}
	await h.ga("titel")
	await beelden(2)
	k = h.stand()["knoppen"]
	waar(k.has("kies") and k.has("verder") and k.has("feest") and k["kies"][1] < k["verder"][1], "is het uit, dan zijn de andere verhalen de grote knop: %s" % [k.keys()])
	past(h, "titel met meer verhalen")
	ruim_op()
	_schoon()

func test_aan_de_kant_en_terug() -> void:
	_schoon()
	Hoofd.dwing = ["proef2"]
	if Hoofd.verhalen().size() < 2:
		_schoon()
		return
	var h := await hoofd()
	_loopt("haven")
	Staat.pak("zwengel")
	Staat.boek = {"speler": "vos"}
	await h.start("proef2", "nieuw")
	await beelden(3)
	gelijk(Staat.verhaal["aflevering"], "proef2", "het andere verhaal")
	gelijk([Staat.tas, Staat.geparkeerd()], [[], ["aflevering1"]], "met een lege tas; aflevering 1 ligt aan de kant")
	Staat.boek["speler"] = "poes"
	await h.start("aflevering1", "verder")
	await beelden(3)
	gelijk([Staat.verhaal["aflevering"], Staat.plek, Staat.tas], ["aflevering1", "haven", ["zwengel"]], "en terug: waar je was, met wat je had")
	gelijk(Staat.verhaal["speler"], "poes", "je dier blijft je dier")
	h.stop_verhaal()
	ruim_op()
	_schoon()

func test_zonder_internet_en_als_het_niet_lukt() -> void:
	_schoon()
	var h := await hoofd(Vector2i(360, 640))
	h.leg_op("ophalen", {"vol": true})
	await beelden(3)
	waar(h.stand()["knoppen"].has("terug") and not h.stand()["knoppen"].has("nogeens"), "het toestel is vol: alleen terug")
	past(h, "ophalen, vol")
	h.terug()
	await beelden(2)
	waar(h.blad() == null, "terug kan altijd")
	var b := h.leg_op("ophalen", {"pakketten": ["p-dal"]})
	await beelden(2)
	waar(h.blad() == null, "alles is er al: meteen klaar")
	b = h.leg_op("ophalen", {"vol": true})
	b._namen = ["p-dal"]
	b._mis(b.MIS)
	await beelden(3)
	gelijk(h.stand()["tekst"], "Ik kan het verhaal nu niet halen.", "wat Komma zegt")
	waar(h.stand()["knoppen"].has("nogeens") and h.stand()["knoppen"].has("terug"), "nog een keer, of terug")
	past(h, "ophalen, mis")
	_knop(h, "nogeens").pressed.emit()
	await beelden(3)
	waar(h.blad() == null, "en nog eens proberen helpt")
	b = h.leg_op("ophalen", {"vol": true})                 # een lijn die niets doorgeeft: zo ziet het blad er dan uit
	b._knoppen.hide()
	b._balk.show()
	b._bezig = true
	await beelden(3)
	waar(not h.stand()["knoppen"].has("terug"), "eerst alleen Komma met de tas")
	b._haalt_s = b.TERUG_NA
	await beelden(3)
	gelijk(h.stand()["knoppen"].keys(), ["terug"], "duurt het lang, dan kun je terug")
	waar(b._knoppen.position.y >= b._balk.position.y + b._balk.size.y, "onder de blokjes")
	past(h, "ophalen, duurt lang")
	_knop(h, "terug").pressed.emit()
	await beelden(3)
	waar(h.blad() == null, "en dan is het blad weg")
	ruim_op()
	_schoon()

## De herfst van een later verhaal komt niet in aflevering 1 terecht, en niet op een titel zonder verhaal.
func test_het_jaargetijde_blijft_bij_zijn_verhaal() -> void:
	_schoon()
	var h := await hoofd()
	_loopt()
	await h.ga("titel")
	await h._alvast_open("proef2")
	gelijk(Platen.jaar, "", "de pakketten van proef2 kwamen binnen, maar nu loopt aflevering 1")
	Platen.zet_jaar("herfst")
	h.begin_verhaal()
	await beelden(3)
	gelijk(Platen.jaar, "", "aflevering 1 begint altijd in de zomer")
	h.stop_verhaal()
	Platen.zet_jaar("herfst")
	Staat.wis_alles()
	await h.ga("titel")
	gelijk(Platen.jaar, "", "alles gewist: de titel is weer gewoon")
	ruim_op()
	_schoon()
