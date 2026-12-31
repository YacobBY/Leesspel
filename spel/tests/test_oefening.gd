# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat het spel onthoudt van de losse spelletjes (kern/oefening.gd), en wat een groot mens daarvan ziet.

## Een lijst die niet van de gebouwde spellen afhangt.
const LIJST: Array[Dictionary] = [
	{"id": "mutsen", "vorm": "mutsen", "na": "", "in": {"kies": 3, "begin": ["b"]}, "hints": [["h1", "komma", "denkt", "Kijk."]], "cadeau": {"kleed": "vergiet", "zeg": ["c", "knol", "blij", "Hier."]}, "pakketten": []},
	{"id": "slakken", "vorm": "race", "na": "", "in": {"loop": "slak"}, "hints": [], "cadeau": {}, "pakketten": []},
	{"id": "draf", "vorm": "race", "na": "aflevering1", "in": {"loop": "paard"}, "hints": [], "cadeau": {}, "pakketten": []},
	{"id": "letterbord", "vorm": "letterbord", "na": "", "in": {}, "hints": [], "cadeau": {}, "pakketten": []},
	{"id": "wolken", "vorm": "wolken", "na": "", "in": {}, "hints": [], "cadeau": {}, "pakketten": []},
	{"id": "stokken", "vorm": "stokken", "na": "", "in": {}, "hints": [], "cadeau": {}, "pakketten": []},
	{"id": "treinen", "vorm": "treinen", "na": "", "in": {}, "hints": [], "cadeau": {}, "pakketten": []}]

func _begin() -> void:
	Oefening._lijst = LIJST.duplicate(true)
	Staat.boek = {}

func _klaar() -> void:
	Oefening._lijst = []
	Staat.boek = {}

func test_tellen_en_kiezen() -> void:
	_begin()
	Oefening.tel(["mutsen/4x7/zelf", "mutsen/4x7/hulp", "mutsen/2x6/hulp", "letters/r/stip", "letters/r/hoofd", "slee/wak"])
	var g: Dictionary = Staat.boek["geoefend"]
	gelijk([g["mutsen"]["4x7"]["zelf"], g["mutsen"]["4x7"]["hulp"], g["letters"]["r"]["hoofd"]], [1, 1, 1], "elk soort telt apart")
	waar(g["mutsen"]["4x7"]["dag"] == Time.get_date_string_from_system(), "met de dag erbij")
	gelijk(Staat.boek["gevonden"], ["slee/wak"], "wat geen spelletje is gaat naar het plakboek")
	waar(not g.has("slee"), "en staat hier niet")
	var in_ := Oefening.invoer("mutsen", {"opgaven": [[4, 7]], "begin": []})
	gelijk([in_["ging"], in_["keer"], in_["kies"], in_["begin"], in_["opgaven"]], [["4x7"], 0, 3, [], [[4, 7]]], "wat zelf ging, en het verhaal gaat voor los.json")
	waar(not in_.has("letters"), "letters alleen voor wie daarop kiest")
	gelijk(Oefening.invoer("letterbord")["letters"], {"r": 2}, "alle keren samen")
	gelijk(Oefening.invoer("wolken", {"zaad": 5})["zaad"], 5, "een zaad van het verhaal blijft staan")
	gelijk(Oefening.invoer("slee", {"a": 1}), {"a": 1}, "een andere speelvorm merkt er niets van")
	gelijk(LIJST[0]["in"], {"kies": 3, "begin": ["b"]}, "de lijst zelf verandert niet")
	_klaar()

func test_de_race_heeft_twee_gedaanten() -> void:
	_begin()
	gelijk([Oefening.van("race", {"loop": "paard"})["id"], Oefening.van("race", {"loop": "slak"})["id"], Oefening.van("race")["id"], Oefening.van("lijn")], ["draf", "slakken", "slakken", {}], "de goede regel")
	await Oefening.uit("race", {"loop": "slak"})
	gelijk([Oefening.invoer("race", {"loop": "slak"})["keer"], Oefening.invoer("race", {"loop": "paard"})["keer"]], [1, 0], "elk telt zijn eigen keren")
	waar(not Oefening.te_spelen().any(func(s: Dictionary) -> bool: return s["id"] == "draf"), "Draf komt pas na aflevering 1")
	Staat.boek["klaar"] = {"aflevering1": {"keer": 1}}
	waar(Oefening.te_spelen().any(func(s: Dictionary) -> bool: return s["id"] == "draf"), "en dan is hij er")
	_klaar()

func test_een_kapotte_opslag() -> void:
	_begin()
	for kapot: Variant in [[], "x", {"mutsen": [], "letters": {"r": 3}, "keer": "veel", "lucht": {}}, {"mutsen": {"4x7": {"zelf": "ja"}}, "lucht": [3, "vis"]}]:
		Staat.boek["geoefend"] = kapot
		gelijk([Oefening.invoer("mutsen")["ging"], Oefening.invoer("mutsen")["keer"]], [[], 0], "onzin telt niet")
		Oefening.regels()
		Oefening.tel(["mutsen/4x7/zelf", "letters/r/over", "wolken/sok/zelf"])
		gelijk(Oefening.invoer("mutsen")["ging"], ["4x7"], "en daarna doet het het weer")
		gelijk(Oefening.lucht()[-1], "sok", "ook de lucht")
	verwacht_fout()
	Oefening.tel(["mutsen/4x7/goed"])
	_klaar()

func test_de_laatste_drie_wolken() -> void:
	_begin()
	Oefening.tel(["wolken/vis/zelf", "wolken/sok/hulp"])
	Oefening.tel(["wolken/pan/zelf", "wolken/vis/zelf", "wolken/hoed/zelf"])
	gelijk(Oefening.lucht(), ["pan", "vis", "hoed"], "de nieuwste achteraan, elk een keer")
	Staat.uit_tekst(Staat.als_tekst())
	gelijk(Oefening.lucht(), ["pan", "vis", "hoed"], "ook na het bewaren")
	_klaar()

func test_voor_grote_mensen() -> void:
	_begin()
	gelijk(Oefening.regels(), [], "nog niets")
	Oefening.tel(["letters/t/hoofd", "letters/r/hoofd", "letters/z/over", "wolken/vis/zelf", "mutsen/5x10/zelf", "mutsen/4x7/hulp", "mutsen/4x10/zelf", "stokken/29/zelf", "stokken/12/hulp", "stokken/38/zelf",
		"stokken/-19/zelf", "treinen/half/zelf", "treinen/heel/zelf", "treinen/over/hulp", "race/slak_plas/zelf"])
	gelijk(Oefening.regels(), ["Letters die uit het hoofd geschreven zijn: r, t.", "Letters die met een voorbeeld geschreven zijn: z.", "Hele woorden: vis.", "Keersommen: 4 x 7, 4 x 10, 5 x 10.",
		"Sprongen tot 100: 12, 29 en 38 verder, 19 terug.", "Klok: hele uren, halve uren en kwart over."], "gewone zinnen, zonder cijfer of percentage")
	var h := await hoofd()
	Staat.boek["speler"] = "vos"
	Oefening.tel(["mutsen/2x6/zelf"])
	var b := h.leg_op("ouder")
	await beelden(3)
	waar(str(h.stand()["tekst"]).contains("Wat er geoefend is") and str(h.stand()["tekst"]).contains("Dit is geen toets."), "het vak staat er")
	b.terug()
	Staat.boek.erase("geoefend")
	h.leg_op("ouder")
	await beelden(3)
	waar(not str(h.stand()["tekst"]).contains("geoefend"), "is er niets, dan is het vak er niet")
	ruim_op()
	_klaar()

func test_het_cadeau_komt_een_keer() -> void:
	_begin()
	var h := await hoofd()
	Staat.boek = {"speler": "poes"}
	var kreeg := []
	var klaar := func() -> void: kreeg.append(await Oefening.uit("mutsen"))
	klaar.call()
	await beelden(3)
	gelijk([h.stand()["blad"], h.stand()["kleed"], h.stand()["tekst"]], ["cadeau", "vergiet", "Hier."], "wie het geeft, en wat")
	past(h, "cadeau")
	waar(Kleren.heeft("vergiet") and not "vergiet" in Kleren.draagt("speler").values(), "het hangt al in de kast")
	(h.blad().find_child("trek_aan", true, false) as Button).pressed.emit()
	await beelden(3)
	gelijk([kreeg, Kleren.draagt("speler").get("hoofd")], [["vergiet"], "vergiet"], "aan")
	klaar.call()
	await beelden(3)
	gelijk([kreeg, h.blad() == null, Oefening.invoer("mutsen")["keer"]], [["vergiet", ""], true, 2], "de tweede keer niet meer")
	ruim_op()
	_klaar()

## Vaker spelen geeft meer, nooit twee dingen tegelijk; en wie al vaker speelde krijgt het de volgende keer.
func test_vaker_spelen_geeft_meer() -> void:
	_begin()
	var h := await hoofd()
	Staat.boek = {"speler": "poes"}
	var kreeg := []
	for i in 6:
		var klaar := func() -> void: kreeg.append(await Oefening.beloon("lijst_bestaat_niet" if i == 5 else "slee"))
		klaar.call()
		await beelden(3)
		if h.blad() != null:
			waar(str(h.stand()["tekst"]).length() > 5, "er zegt iemand iets bij")
			(h.blad().find_child("straks", true, false) as Button).pressed.emit()
			await beelden(3)
	gelijk(kreeg, ["sjaal", "", "kraag", "", "", ""], "de eerste en de derde keer")
	Staat.boek = {"speler": "poes", "geoefend": {"keer": {"stenen": 9}}}
	var nog := []
	for i in 3:
		var klaar := func() -> void: nog.append(await Oefening.beloon("stenen"))
		klaar.call()
		await beelden(3)
		if h.blad() != null:
			(h.blad().find_child("straks", true, false) as Button).pressed.emit()
			await beelden(3)
	gelijk(nog, ["sleutel", "paddenstoel", ""], "een voor een")
	ruim_op()
	_klaar()

## Wat als schaduw in de kast van je eigen dier hangt is ook echt te krijgen: van een verhaal of van een spelletje, en van maar een spelletje.
func test_alles_in_de_kast_is_te_krijgen() -> void:
	var was := Oefening._lijst
	Oefening._lijst = []
	var uit_verhaal := {}
	for n in range(1, 7):
		var zoek := func(w: Variant, zelf: Callable) -> void:
			if w is Array and w.size() > 1 and w[0] is String and w[0] == "kleed" and w[1] is String: uit_verhaal[w[1].get_slice("/", 0)] = true
			for x: Variant in (w if w is Array else w.values() if w is Dictionary else []): zelf.call(x, zelf)
		zoek.call(JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/aflevering%d/aflevering.json" % n)), zoek)
	var van := {}
	var ids: Array = Oefening.lijst().map(func(s: Dictionary) -> String: return s["id"]) + Oefening.MEER.keys()
	for id: String in ids: for c: Dictionary in Oefening.cadeaus(id):
		waar(not Kleren.stuk(c["kleed"]).is_empty() and "speler" in Kleren.stuk(c["kleed"])["voor"], "%s: %s past je" % [id, c["kleed"]])
		waar(van.get(c["kleed"], id) == id, "%s: %s geeft %s al" % [id, c["kleed"], van.get(c["kleed"])])
		van[c["kleed"]] = id
	for kleed: String in Kleren.alles():
		if not "speler" in Kleren.stuk(kleed).get("voor", []) or kleed in Kleren.VAST: continue
		waar(uit_verhaal.has(kleed) or van.has(kleed), "%s hangt in de kast, maar niemand geeft het" % kleed)
		if van.has(kleed): waar(Oefening.geeft(kleed), kleed + ": de kast zegt waar het te krijgen is")
	Oefening._lijst = was

## Waar een ouder naar kan vragen: het verhaal waar het kind in zit, en anders het laatste dat uit is.
func test_praat_er_eens_over() -> void:
	_begin()
	var o: GDScript = load("res://schermen/ouder/ouder.gd")
	var over := func(klaar: Array, nu: String, uit: bool, las: bool) -> String:
		Staat.begin_opnieuw()
		if nu != "":
			Staat.verhaal = {"aflevering": nu, "klaar": uit}
			Staat.plek = "markt"
		var k := {}
		for id: String in klaar: k[id] = {"keer": 1}
		return o.call("_vraag_over", k, las)
	var v: Dictionary = o.get_script_constant_map()["VRAGEN"]
	gelijk(v.size(), 6, "elk verhaal heeft zijn vragen")
	gelijk(over.call([], "", false, false), "Vraag straks eens wat Komma allemaal in zijn tas bewaart.", "nog niets gelezen")
	gelijk(over.call([], "aflevering4", false, true), v["aflevering4"][0], "midden in verhaal vier")
	gelijk(over.call(["aflevering1"], "aflevering2", false, true), v["aflevering2"][0], "niet meer over het eerste")
	gelijk(over.call(["aflevering1", "aflevering3"], "", false, true), v["aflevering3"][1], "het laatste dat uit is")
	gelijk(over.call(["aflevering6"], "aflevering6", true, true), v["aflevering6"][1], "net uit")
	Staat.begin_opnieuw()
	_klaar()
