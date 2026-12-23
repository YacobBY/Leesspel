# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De rij kaartjes op de titel, en het halen van een verhaal. Zes verhalen passen op het kleinste scherm; kiezen verandert niets aan wat er bewaard is; een
## verhaal dat loopt gaat aan de kant en komt terug.

const ZES := ["aflevering1", "aflevering2", "aflevering3", "aflevering4", "aflevering5", "aflevering6"]
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 779), Vector2i(376, 640), Vector2i(480, 640), Vector2i(540, 720), Vector2i(600, 800)]
const RIJ := ["foto", "speel", "verder", "nogeens", "opnieuw", "mijn_dier", "spelletjes", "ouder"]

func _knop(h: Hoofd, naam: String) -> Button:
	return (h.blad() if h.blad() != null else h.scherm).find_child(naam, true, false) as Button

func _tik(h: Hoofd, naam: String) -> void:
	var k := _knop(h, naam)
	waar(k != null and not k.disabled, "knop " + naam)
	if k != null: k.pressed.emit()

func _tik_naast(h: Hoofd) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		if h.scherm._vakje != null: h.scherm._vakje.gui_input.emit(e)

func _loopt(plek := "molen", id := "aflevering1", dier := "vos") -> void:
	Staat.plek = plek
	Staat.zet("begin_klaar")
	Staat.verhaal = {"aflevering": id, "speler": dier, "zaad": 1, "begonnen": true, "intro": true}

func _uit(ids: Array) -> Dictionary:
	var uit := {}
	for id: String in ids: uit[id] = {"keer": 1, "lintjes": 4, "speler": "vos", "dader": "bol"}
	return uit

func _schoon() -> void:
	Staat.wis_alles()
	for id: String in Staat.geparkeerd(): DirAccess.remove_absolute(Staat._parkeerplek(id))
	Hoofd.dwing = []
	Pakket.in_kas = {}
	Pakket.mist = []
	Pakket.net = true
	Platen.zet_jaar("")

## Een titel met deze verhalen; er loopt er een, of niet.
func _titel(ids: Array, maat := Vector2i(360, 640), loopt := "", klaar := []) -> Hoofd:
	_schoon()
	var h := await hoofd(maat)
	for a in Aflevering.lijst(true): a["af"] = a["id"] in ids
	if loopt != "": _loopt({"aflevering2": "haven_kade", "aflevering3": "kas"}.get(loopt, "markt"), loopt)
	Staat.boek = {"klaar": _uit(klaar)}
	if loopt != "" or not klaar.is_empty(): Staat.boek["speler"] = "vos"
	await h.ga("titel")
	await beelden(4)
	return h

func test_zes_verhalen_passen_op_elke_maat() -> void:
	for maat in MATEN:
		for n: int in [1, 3, 4, 6]:
			var h := await _titel(ZES.slice(0, n), maat, "aflevering1", ZES.slice(1, 2))
			for id: String in ZES.slice(0, n):
				var wat := "%s, %d verhalen, %s" % [maat, n, id]
				h.scherm.kies(id)
				await beelden(2)
				var s := h.stand()
				gelijk(s["gekozen"], id, wat)
				var k: Dictionary = s["knoppen"]
				var hier: Array = k.keys().filter(func(q: String) -> bool: return q in RIJ or q.begins_with("afl_"))
				gelijk(hier.filter(func(q: String) -> bool: return q.begins_with("afl_")).size(), n - 1, "%s: elk ander verhaal is te kiezen" % wat)
				waar(k.has("foto") and k.has("ouder") and k.has("spelletjes") and k.has("mijn_dier"), "%s: %s" % [wat, hier])
				waar(k.has({"bezig": "verder", "uit": "nogeens"}.get(s["verhalen"][id], "speel")), "%s: de grote knop: %s" % [wat, hier])
				for q: String in hier: waar(k[q][2] >= 48.0 and k[q][3] >= 47.9 and Rect2(Vector2.ZERO, h.size).grow(0.6).encloses(_vlak(k[q])), "%s: %s is er helemaal en groot genoeg: %s" % [wat, q, k[q]])
				for q: String in hier: for r: String in hier: if q < r: waar(not _vlak(k[q]).grow(-0.6).intersects(_vlak(k[r])), "%s: %s en %s los van elkaar" % [wat, q, r])
				_naam_vrij(h, wat)
				past(h, wat)
			ruim_op()
	_schoon()

func _vlak(r: Array) -> Rect2: return Rect2(r[0], r[1], r[2], r[3])

## De naam in de lucht komt niet achter "volledig scherm" (rechtsboven, van de pagina) of je dier, en de vlieger hangt er niet voor.
func _naam_vrij(h: Hoofd, wat: String) -> void:
	var n: Control = h.scherm._naam
	var dal: Node2D = h.scherm._dal
	for r: Rect2 in n.vakken(n._regels(n.tekst), n.size.x, n.maat):
		r.position += n.position
		waar(r.position.x >= 0.0 and r.end.x <= h.size.x and r.position.y >= 0.0, "%s: de naam past: %s" % [wat, r])
		waar(not r.intersects(Rect2(h.size.x - 52.0, 0.0, 52.0, 56.0)), "%s: de naam loopt niet achter de knop rechtsboven: %s" % [wat, r])
		waar(not r.intersects(h.scherm._dier.get_rect()), "%s: en niet achter je dier" % wat)
		if dal._eigen != null: waar(not r.intersects(dal._naar(dal._eigen.vlak(), dal, 0.0)), "%s: de vlieger hangt niet voor de naam: %s, %s" % [wat, r, dal._naar(dal._eigen.vlak(), dal, 0.0)])
	waar(n.maat >= (22 if h.size.x == 480.0 else 24), "%s: en hij is groot: %d" % [wat, n.maat])

## De maan van verhaal 4 hangt niet achter de letters: eronder, of er is geen maan.
func test_de_maan_staat_vrij_van_de_naam() -> void:
	var gezien := 0
	for maat in MATEN:
		var h := await _titel(ZES.slice(0, 4), maat)
		h.scherm.kies("aflevering4")
		await beelden(2)
		var m: Rect2 = h.scherm._dal.maan_vlak()
		gezien += int(m.has_area())
		waar(not m.has_area() or m.position.y > h.scherm._naam.position.y + h.scherm._naam.size.y and not m.intersects(h.scherm._dal.vlieger_vlak()), "%s: de maan hangt onder de naam, en niet achter de vlieger: %s" % [maat, m])
		h.scherm.kies("aflevering1")
		await beelden(2)
		waar(not h.scherm._dal.maan_vlak().has_area(), "en overdag is er geen")
		ruim_op()
	waar(gezien > 0, "op een hoge telefoon is ze er")
	_schoon()

## Wie over de rand van zijn kaartje kijkt staat Komma en zichzelf op de heuvel niet in de weg, bij elk dier en elk verhaal.
func test_de_kop_staat_niet_voor_komma() -> void:
	for maat in MATEN + ([Vector2i(390, 844), Vector2i(600, 900)] as Array[Vector2i]):
		for n: int in [3, 4, 6]:
			var h := await _titel(ZES.slice(0, n), maat, "aflevering2")
			for d: String in ["hond", "poes", "konijn", "vos"]:
				Staat.boek["speler"] = d
				for id: String in ZES.slice(0, n):
					for v: String in ZES: h.scherm._stand[v] = "bezig" if v == id else ""
					h.scherm._held = d
					h.scherm.kies(id)
					h.scherm._zet_strook()
					h.scherm._dal.zet_held(d + "@speler", false)
					var kop: Rect2 = h.scherm._strook.kop_vlak(ZES.find(id))
					var wie: Dictionary = h.scherm._dal.vlakken()
					waar(kop.has_area() and not kop.intersects(wie["komma"].grow(-3.0)) and not kop.intersects(wie["held"].grow(-3.0)), "%s, %d verhalen, %s bezig in %s: %s, Komma %s, jij %s" % [maat, n, d, id, kop, wie["komma"], wie["held"]])
			ruim_op()
	_schoon()

## Komt het tabblad bijna bij de zijkant van de knop, dan precies erop: geen knikje in de lijn.
func test_het_tabblad_ligt_gelijk_met_de_knop() -> void:
	for maat in MATEN + ([Vector2i(390, 844)] as Array[Vector2i]):
		for n: int in [3, 4, 6]:
			var h := await _titel(ZES.slice(0, n), maat)
			var s: Control = h.scherm._strook
			for id: String in [ZES[0], ZES[n - 1]]:
				h.scherm.kies(id)
				await beelden(1)
				var b: float = s._foto + 10
				var af: float = s._x[s.gekozen] - b * 0.5 - s._links if id == ZES[0] else s._links + s._breed - s._x[s.gekozen] - b * 0.5
				waar(af == 0.0 or af >= s.HOEK, "%s, %d verhalen, %s: %s van de rand" % [maat, n, id, af])
			ruim_op()
	_schoon()

func test_de_tekens_en_wat_er_klaarstaat() -> void:
	var h := await _titel(ZES.slice(0, 3))
	gelijk([h.stand()["gekozen"], h.stand()["verhalen"]], ["aflevering1", {"aflevering1": "", "aflevering2": "", "aflevering3": ""}], "het eerste bezoek")
	var k: Dictionary = h.stand()["knoppen"]
	waar(k.has("speel") and k.has("ouder") and not k.has("mijn_dier") and not k.has("spelletjes") and not k.has("opnieuw"), "een grote knop, en verder rust: %s" % [k.keys()])
	ruim_op()
	h = await _titel(ZES.slice(0, 4), Vector2i(360, 640), "aflevering3", ["aflevering1"])
	gelijk([h.stand()["gekozen"], h.stand()["verhalen"]], ["aflevering3", {"aflevering1": "uit", "aflevering2": "", "aflevering3": "bezig", "aflevering4": ""}], "wat loopt staat klaar")
	Staat.verhaal = Staat.verhaal.merged({"klaar": true}, true)
	Staat.boek = {"speler": "vos", "klaar": _uit(["aflevering1", "aflevering3"])}
	await h.ga("titel")
	await beelden(2)
	gelijk([h.stand()["gekozen"], h.stand()["verhalen"]["aflevering3"]], ["aflevering2", "uit"], "is het uit, dan staat het eerste nieuwe klaar")
	Staat.wissel("aflevering4")
	Staat.boek["klaar"] = _uit(["aflevering1", "aflevering2", "aflevering3", "aflevering4"])
	Staat.wis_alles()
	Staat.boek = {"speler": "vos", "klaar": _uit(ZES)}
	for id: String in Staat.geparkeerd(): DirAccess.remove_absolute(Staat._parkeerplek(id))
	await h.ga("titel")
	await beelden(2)
	gelijk(h.stand()["gekozen"], "aflevering1", "alles uit: weer het eerste")
	ruim_op()
	_schoon()

## Bezig in 2, per ongeluk aan 1 begonnen en bij "Welk dier ben jij?" bedacht: 2 staat weer klaar, met Spelletjes erbij.
func test_wie_zich_bedenkt_vindt_zijn_verhaal_terug() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering2")
	Staat.wissel("aflevering1")
	Staat.verhaal = {"aflevering": "aflevering1"}
	await h.ga("titel")
	await beelden(2)
	gelijk([h.stand()["gekozen"], h.stand()["knoppen"].has("verder"), h.stand()["knoppen"].has("spelletjes")], ["aflevering2", true, true], "het verhaal waar je in bezig was")
	ruim_op()
	h = await _titel(ZES.slice(0, 3))
	Staat.verhaal = {"aflevering": "aflevering3"}
	await h.ga("titel")
	await beelden(2)
	gelijk([h.stand()["gekozen"], h.stand()["knoppen"].has("spelletjes")], ["aflevering3", false], "nergens bezig: dan wat je net koos")
	ruim_op()
	_schoon()

## Komt een verhaal niet binnen, of ga je terug tijdens "Vorige keer": hetzelfde verhaal blijft gekozen.
func test_wat_niet_begint_blijft_gekozen() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "", ["aflevering1"])
	await h.ga("vorige", {"aflevering": "aflevering3"})
	h.terug()
	await beelden(4)
	gelijk([h.naam, h.stand()["gekozen"]], ["titel", "aflevering3"], "terug uit Vorige keer")
	Pakket.mist = Pakket.van("aflevering3")
	var lijn: Array = Pakket.mist.map(func(_n: String) -> Pakket: return Pakket.new())                      # een lijn die niets doorgeeft
	for i in lijn.size(): Pakket._loopt[Pakket.mist[i]] = lijn[i]
	h.start("aflevering3", "nieuw")
	await beelden(4)
	gelijk(h.naam, "vorige", "het verhaal komt van ver: intussen Vorige keer")
	_tik(h, "overslaan")
	await beelden(4)
	gelijk(h.stand()["blad"], "ophalen", "en dan wachten")
	h.blad()._mis(h.blad().MIS)
	await beelden(2)
	_tik(h, "terug")
	await beelden(4)
	gelijk([h.naam, h.stand()["gekozen"], h.stand()["verhalen"]["aflevering3"], Staat.verhaal], ["titel", "aflevering3", "wolk", {}], "het halen mislukt: er is niets veranderd")
	Pakket.mist = []
	Pakket._loopt.clear()
	for p: Pakket in lijn: p.free()
	ruim_op()
	_schoon()

## Na een uitgespeeld verhaal: het volgende staat al klaar. En aan de kant ligt er een half: dat gaat voor.
func test_het_volgende_verhaal_staat_klaar() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering1", ["aflevering1"])
	Staat.verhaal = Staat.verhaal.merged({"klaar": true}, true)
	h.kies()
	await beelden(3)
	gelijk([h.naam, h.stand()["gekozen"], h.stand()["knoppen"].has("speel")], ["titel", "aflevering2", true], "van de knop Andere verhalen naar het volgende")
	_loopt("markt", "aflevering3")
	Staat.wissel("aflevering1")
	Staat.verhaal = {"aflevering": "aflevering1"}
	Staat.boek = {"speler": "vos", "klaar": _uit(["aflevering1"])}
	await h.ga("titel")
	await beelden(2)
	gelijk([h.stand()["gekozen"], h.stand()["verhalen"]["aflevering3"]], ["aflevering3", "bezig"], "een half verhaal dat aan de kant ligt")
	ruim_op()
	_schoon()

## Komt er een verhaal bij, dan hoeft alleen verhaal/index.json dat te zeggen.
func test_een_vierde_verhaal_komt_vanzelf() -> void:
	var h := await _titel(ZES.slice(0, 3))
	waar(not h.stand()["verhalen"].has("aflevering4"), "wat niet af is staat er niet")
	for a in Aflevering.lijst(true): if a["id"] == "aflevering4": a["af"] = true
	await h.ga("titel")
	await beelden(3)
	_tik(h, "afl_aflevering4")
	await beelden(2)
	gelijk([h.stand()["titel"], Platen.jaar, h.scherm._dal.nacht], ["De zon komt later", "winter", 1.0], "zijn naam en zijn winternacht")
	for id: String in ZES: for m: int in [32, 40, 48, 56, 72]: waar(Platen.heeft("kies_groot", "%s/%d" % [id, m]) and Platen.plaat("kies_groot", "%s/%d" % [id, m]).maat() == Vector2(m, m), "de foto van %s op %d" % [id, m])
	for n: String in ["wolk", "wolk_klein", "geen", "geen_klein", "start"]: waar(Platen.heeft("kies_groot", n), "het teken " + n)
	ruim_op()
	_schoon()

## Een ander kaartje: alles in beeld verandert, en verder niets. Pas de grote knop begint.
func test_kiezen_verandert_niets_aan_wat_bewaard_is() -> void:
	var h := await _titel(ZES.slice(0, 4), Vector2i(360, 640), "aflevering2", ["aflevering1"])
	var was := [Staat.als_tekst(), Staat.geparkeerd(), Spellen.lijst()]
	var vel := Platen.plaat("kies_groot", "kop/vos").tex.atlas.get_rid()
	Brug.verstuurd.clear()
	for q: Array in [["aflevering3", "speel", "winter", "Het sneeuwt binnen"], ["aflevering1", "nogeens", "", "De wind is weg"], ["aflevering4", "speel", "winter", "De zon komt later"], ["aflevering2", "verder", "herfst", "Wat zei je?"]]:
		_tik(h, "afl_" + q[0])
		await beelden(2)
		var s := h.stand()
		gelijk([s["gekozen"], s["knoppen"].has(q[1]), Platen.jaar, s["titel"], h.scherm._naam.tekst], [q[0], true, q[2], q[3], q[3]], "gekozen: " + q[0])
		gelijk(s["held"], "vos@speler", "je dier blijft staan")
		gelijk(Platen.plaat("kies_groot", "kop/vos").tex.atlas.get_rid(), vel, "het vel met de koppen blijft hetzelfde, anders wordt de knop met je dier leeg")
		gelijk([Staat.als_tekst(), Staat.geparkeerd(), Spellen.lijst()], was, "en er is niets veranderd")
	gelijk([h.naam, h.blad(), Pakket._loopt], ["titel", null, {}], "er begint niets, en er wordt niets gehaald")
	ruim_op()
	_schoon()

func test_een_dubbele_tik_speelt_nog_niet() -> void:
	var h := await _titel(ZES.slice(0, 3))
	Hoofd.rust = false
	_tik(h, "afl_aflevering2")
	gelijk(str(h.scherm._strook._knoppen[1].name), "foto", "het kaartje is nu het tabblad")
	_tik(h, "foto")
	gelijk([h.scherm._bezig, Staat.verhaal], [false, {}], "de tweede tik van een dubbele tik")
	h.scherm._keus_ms -= h.scherm.DUBBEL_MS
	Hoofd.rust = true
	_tik(h, "foto")
	await beelden(3)
	gelijk(Staat.verhaal.get("aflevering", ""), "aflevering2", "daarna is de foto hetzelfde als de grote knop")
	h.stop_verhaal()
	ruim_op()
	_schoon()

## Met de overgang aan: het oude dal ligt als plaatje over het nieuwe, en een nieuwe keuze maakt dat meteen af. De grote knop doet het de hele tijd.
func test_het_dal_vervloeit() -> void:
	var h := await _titel(ZES.slice(0, 4))
	Hoofd.rust = false
	var eerst: Node2D = h.scherm._dal
	_tik(h, "afl_aflevering2")
	gelijk([h.scherm._dal == eerst, Platen.jaar], [true, ""], "eerst schuiven de kaartjes")
	h.scherm._process(0.05)
	for i in 5: h.scherm._process(0.05)
	waar(h.scherm._dal != eerst and is_instance_valid(h.scherm._vorig) and Platen.jaar == "herfst", "dan komt de herfst")
	waar(h.scherm._vorig.is_ancestor_of(eerst) and eerst.process_mode == Node.PROCESS_MODE_DISABLED, "het oude dal staat stil in een plaatje")
	h.scherm._vorig._process(0.05)
	waar(h.scherm._vorig.modulate.a < 1.0 and h.scherm._vorig.modulate.a > 0.3, "dat verdwijnt in treden")
	_tik(h, "afl_aflevering3")
	waar(not is_instance_valid(h.scherm._vorig) or h.scherm._vorig.is_queued_for_deletion(), "een nieuwe keuze maakt de wissel af")
	waar(h.stand()["knoppen"].has("speel"), "en de grote knop is er de hele tijd")
	for i in 6: h.scherm._process(0.05)
	gelijk(Platen.jaar, "winter", "de laatste keuze telt")
	await beelden(3)
	Hoofd.rust = true
	_tik(h, "afl_aflevering4")
	await beelden(2)
	gelijk([Platen.jaar, h.scherm._dal.nacht], ["winter", 1.0], "van winter naar winternacht wisselt het ook")
	ruim_op()
	_schoon()

## De kaartjes komen een voor een op, en intussen is alles al te tikken.
func test_de_kaartjes_komen_een_voor_een_op() -> void:
	var h := await _titel(ZES.slice(0, 3))
	var s: Control = h.scherm._strook
	gelijk(range(3).map(s._zak), [0, 0, 0], "met rust staan ze er meteen")
	Hoofd.rust = false
	s.kom_op()
	var hoog: Array = range(3).map(s._zak)
	waar(hoog.min() > 60, "eerst zitten ze achter de knop: %s" % [hoog])
	s._process(0.05)
	gelijk(range(3).map(s._zak), hoog, "en daar wachten ze tot het scherm er is")
	s.los()
	var er := []
	for i in 40:
		s._process(0.016)
		for nr in 3: if s._zak(nr) < 20 and not nr in er: er.append(nr)
	gelijk([er, range(3).map(s._zak)], [[1, 2, 0], [0, 0, 0]], "het gekozen tabblad als laatste")
	waar(h.stand()["knoppen"].has("afl_aflevering2") and h.stand()["knoppen"].has("speel"), "te tikken zijn ze steeds")
	ruim_op()
	_schoon()

func test_wat_de_grote_knop_doet() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering1", ["aflevering2", "aflevering3"])
	_tik(h, "afl_aflevering3")                               # lang geleden uit, en er is geen plek om naar terug te gaan: meteen opnieuw
	await beelden(2)
	_tik(h, "nogeens")
	await beelden(3)
	gelijk([Staat.verhaal["aflevering"], Staat.geparkeerd(), h.scherm == null or h.stand().get("vakje", "") == ""], ["aflevering3", ["aflevering1"], true], "een ander verhaal: dat van nu gaat aan de kant")
	h.stop_verhaal()
	await h.ga("titel")
	await beelden(2)
	_tik(h, "afl_aflevering1")
	await beelden(2)
	_tik(h, "verder")
	await beelden(3)
	gelijk([Staat.verhaal["aflevering"], Staat.plek], ["aflevering1", "markt"], "en het komt terug waar het was")
	h.stop_verhaal()
	ruim_op()
	_schoon()

## Uit: een vakje met wat er nog kan. Bezig: een vraag voor er iets weggaat.
func test_opnieuw_vraagt_eerst() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering1", ["aflevering1"])
	Staat.verhaal = Staat.verhaal.merged({"klaar": true}, true)
	await h.ga("titel")
	await beelden(2)
	_tik(h, "afl_aflevering1")
	await beelden(2)
	_tik(h, "nogeens")
	await beelden(3)
	var k: Dictionary = h.stand()["knoppen"]
	gelijk([h.stand()["vakje"], k.has("nieuw"), k.has("rond"), k.has("feest"), k.has("foto"), k.has("afl_aflevering2")], ["aflevering1", true, true, true, false, false], "het vakje, en eronder is niets te tikken: %s" % [k.keys()])
	past(h, "het vakje")
	h.terug()
	await beelden(2)
	gelijk([h.stand()["vakje"], h.naam, h.stand()["knoppen"].has("nogeens")], ["", "titel", true], "de terugknop sluit het")
	_tik(h, "nogeens")
	await beelden(2)
	_tik_naast(h)
	await beelden(2)
	gelijk(h.stand()["vakje"], "", "een tik ernaast ook")
	_tik(h, "nogeens")
	await beelden(2)
	_tik(h, "rond")
	await beelden(3)
	waar(h.naam == "wereld" and Staat.is_uit(), "rondlopen gaat verder in het dal van nu")
	h.stop_verhaal()
	ruim_op()
	h = await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering2")
	_tik(h, "opnieuw")
	await beelden(2)
	k = h.stand()["knoppen"]
	waar(k.has("ja") and k.has("nee") and k.has("toch") and Staat.plek == "haven_kade", "eerst de vraag: %s" % [k.keys()])
	past(h, "de vraag")
	_tik(h, "nee")
	gelijk(Staat.plek, "haven_kade", "een keer nee doet nog niets")
	_tik(h, "nee_ja")
	await beelden(3)
	gelijk([Staat.plek, Staat.verhaal["aflevering"]], ["", "aflevering2"], "twee keer: dit verhaal van voren af aan")
	h.stop_verhaal()
	ruim_op()
	_schoon()

## Een ongeduldig kind tikt altijd twee keer: het vakje blijft staan, en de knop die onder de vinger ligt doet nog niets.
func test_een_dubbele_tik_laat_het_vakje_staan() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering2", ["aflevering1"])
	for q: Array in [["aflevering1", "nogeens", "nieuw"], ["aflevering1", "foto", "nieuw"], ["aflevering2", "opnieuw", "toch"]]:
		h.scherm.kies(q[0])
		await beelden(2)
		Hoofd.rust = false
		h.scherm._keus_ms -= 1000
		_tik(h, q[1])
		_tik_naast(h)
		_tik(h, q[2])
		await beelden(1)
		gelijk([h.stand()["vakje"], h.scherm._bezig], [q[0], false], "%s: de tweede tik telt niet" % q[1])
		h.scherm._vakje_ms -= h.scherm.VERS_MS
		_tik_naast(h)
		Hoofd.rust = true
		await beelden(2)
		gelijk(h.stand()["vakje"], "", "daarna sluit een tik ernaast het wel")
	ruim_op()
	_schoon()

## Ook een verhaal dat aan de kant ligt kan opnieuw, en dan blijft het andere zoals het is.
func test_opnieuw_in_een_verhaal_aan_de_kant() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 640), "aflevering3")
	Staat.wissel("aflevering2")
	_loopt("haven", "aflevering2")
	await h.ga("titel")
	await beelden(2)
	_tik(h, "afl_aflevering3")
	await beelden(2)
	waar(h.stand()["knoppen"].has("verder") and h.stand()["knoppen"].has("opnieuw"), "elk verhaal dat bezig is")
	_tik(h, "opnieuw")
	await beelden(2)
	_tik(h, "nee")
	_tik(h, "nee_ja")
	await beelden(3)
	gelijk([Staat.verhaal["aflevering"], Staat.plek, Staat._ligt_er("aflevering2").get("plek", "")], ["aflevering3", "", "haven"], "3 is nieuw, en 2 ligt nog bij de haven")
	h.stop_verhaal()
	ruim_op()
	_schoon()

func test_zonder_internet_begint_er_niets() -> void:
	var h := await _titel(ZES.slice(0, 4), Vector2i(360, 640), "aflevering2", ["aflevering1"])
	var t: Scherm = h.scherm
	t._strook.zet_soort(2, "geen")
	gelijk(h.stand()["verhalen"]["aflevering3"], "geen", "het grijze wolkje")
	gelijk([t._strook._foto_van(2, 40) != null, t._strook.knop["dicht"]], [true, false], "de foto blijft gewoon, en de knop van een ander verhaal ook")
	t._strook.zet_soort(0, "wolk")
	gelijk([t._strook.kaarten[0]["uit"], t._strook.kaarten[2]["uit"]], [true, false], "wat uit is blijft goud, ook als het pakket er niet meer is")
	t._ververs()
	gelijk(h.stand()["verhalen"]["aflevering3"], "", "in de proeven ligt alles er: het teken gaat vanzelf weg")
	t._komma_zegt(t.NIET_HIER)
	await beelden(3)
	gelijk(h.stand()["tekst"], "Zonder internet kan ik dit verhaal niet halen.", "Komma zegt het")
	past(h, "Komma zegt het")
	ruim_op()
	_schoon()

func test_een_ander_dier() -> void:
	var h := await _titel(ZES.slice(0, 3), Vector2i(360, 780), "aflevering2")
	_tik(h, "mijn_dier")
	await beelden(2)
	gelijk(h.stand()["blad"], "kiesdier", "het blad met de dieren")
	_tik(h, "dier_poes")
	await beelden(3)
	gelijk([Staat.boek["speler"], Staat.verhaal["speler"], h.stand()["dier"], h.stand()["held"], h.scherm._strook.dier], ["poes", "poes", "poes", "poes@speler", "poes"], "en dat ben je dan overal")
	_tik(h, "mijn_dier")
	await beelden(2)
	_tik(h, "terug")
	await beelden(2)
	gelijk([h.blad(), Staat.boek["speler"]], [null, "poes"], "de pijl: toch niet: er verandert niets")
	ruim_op()
	_schoon()

## Een tablet die gedraaid wordt, of een venster dat groter wordt: het scherm legt zich zelf opnieuw, met hetzelfde verhaal.
func test_draaien() -> void:
	var h := await _titel(ZES, Vector2i(360, 780), "aflevering2")
	h.scherm.kies("aflevering5")
	await beelden(2)
	var t := h.scherm
	for maat: Vector2i in [Vector2i(540, 720), Vector2i(360, 640), Vector2i(600, 800), Vector2i(360, 780)]:
		_vp.size = maat
		await beelden(3)
		h._na_draaien()
		await beelden(2)
		waar(h.scherm == t and h.stand()["gekozen"] == "aflevering5", "%s: nog hetzelfde verhaal" % maat)
		var r := _vlak(h.stand()["knoppen"]["speel"])
		waar(absf(r.get_center().x - maat.x * 0.5) < 1.5 and r.end.y < maat.y - 60.0 and r.end.y > maat.y - 90.0, "%s: de knop ligt weer goed: %s" % [maat, r])
		_naam_vrij(h, "na draaien naar %s" % maat)
		past(h, "na draaien naar %s" % maat)
	ruim_op()
	_schoon()

func test_met_de_pijltjes() -> void:
	var h := await _titel(ZES.slice(0, 3))
	for q: Array in [[KEY_RIGHT, "aflevering2"], [KEY_RIGHT, "aflevering3"], [KEY_RIGHT, "aflevering3"], [KEY_LEFT, "aflevering2"]]:
		_toets(h, q[0])
		gelijk(h.stand()["gekozen"], q[1], "pijltje")
	_toets(h, KEY_ENTER)
	await beelden(3)
	gelijk(Staat.verhaal.get("aflevering", ""), "aflevering2", "Enter speelt")
	h.stop_verhaal()
	ruim_op()
	_schoon()

func _toets(h: Hoofd, k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	h.scherm._input(e)

## De wind van verhaal 1 is alleen weg als dat verhaal gekozen is, ook als het aan de kant ligt.
func test_de_wind_hoort_bij_het_verhaal() -> void:
	var h := await _titel(ZES.slice(0, 2), Vector2i(360, 640), "aflevering1")
	gelijk([h.stand()["waait"], h.scherm._naam.wind], [false, 0.0], "in verhaal 1 is de wind weg")
	_tik(h, "afl_aflevering2")
	await beelden(2)
	gelijk([h.stand()["waait"], h.scherm._naam.wind], [true, 1.0], "in verhaal 2 waait het")
	Staat.wissel("aflevering2")
	_loopt("markt", "aflevering2")
	await h.ga("titel")
	await beelden(2)
	_tik(h, "afl_aflevering1")
	await beelden(2)
	gelijk([h.stand()["verhalen"]["aflevering1"], h.stand()["waait"]], ["bezig", false], "ook als 1 aan de kant ligt")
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
	Platen.zet_jaar("herfst")
	h.begin_verhaal()
	await beelden(3)
	gelijk(Platen.jaar, "", "aflevering 1 begint altijd in de zomer")
	h.stop_verhaal()
	Platen.zet_jaar("herfst")
	Staat.wis_alles()
	await h.ga("titel")
	gelijk(Platen.jaar, "", "alles gewist: de titel is weer gewoon")
	h.scherm._dal._jaar = "winter"
	Platen.zet_jaar("lente")
	gelijk(h.scherm._dal._gras.size(), 15, "het dal houdt zijn eigen gras, ook als het spel al naar een ander jaargetijde gaat")
	ruim_op()
	_schoon()
