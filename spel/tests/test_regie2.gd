# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De regie van aflevering 2 en verder, aan de proefaflevering: het begin, aankomsten, gesprekjes, kleren, een speelvorm, de nacht, een rustpunt en het slot.

var h: Hoofd

func st() -> Dictionary: return h.stand()

func tik(naam: String) -> void:
	var k: Dictionary = {}
	for i in 60:
		k = st()["knoppen"]
		if k.has(naam): break
		await beelden()
	if not k.has(naam):
		fout("%s is er niet; wel %s (scherm %s, blad %s, tekst %s)" % [naam, k.keys(), st()["scherm"], st()["blad"], st().get("tekst")])
		return
	var p := Rect2(k[naam][0], k[naam][1], k[naam][2], k[naam][3]).get_center()
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		e.global_position = p
		_vp.push_input(e, true)
	await beelden(3)

## Verder tot het kind aan de beurt is of er niets meer ligt. Geeft wat er gezegd is.
func praat_uit() -> Array:
	var uit := []
	for i in 40:
		await beelden(3)
		if not st()["knoppen"].has("verder") or st()["blad"] == "": return uit
		uit.append(st().get("tekst"))
		await tik("verder")
	fout("er komt geen eind aan: %s" % [uit])
	return uit

func kies(nr: int) -> void:
	var b := h.blad()
	var r: LeesRonde = (b as Speelvorm).strook.ronde if b is Speelvorm else b.get("ronde")
	if r != null: lees_zin(r, nr - 1)
	await beelden(3)

func start(vlaggen := {}, plek := "", erbij := {}) -> void:
	h = await hoofd()
	Staat.boek = {"speler": "hond", "klaar": {"aflevering1": {"keer": 1, "dader": "knol", "laatste": {"dader": "knol"}}}, "dal": {"dader": "knol"}}
	Staat.verhaal = {"aflevering": "proef2"}
	if plek != "":
		var a := Aflevering.laad("proef2")
		a.begin("hond", 5)
		for v: String in vlaggen: Staat.zet(v, vlaggen[v])
		Staat.plek = plek
		Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true}.merged(erbij))
	h.begin_verhaal()
	await beelden(8)

func klaar() -> void:
	h.stop_verhaal()
	Platen.leg_erbij()
	Platen.zet_jaar("")
	Staat.boek = {}
	ruim_op()

func test_het_begin_met_de_vorige_bladzij() -> void:
	await start()
	gelijk(st()["scherm"], "vorige", "eerst de bladzij van de vorige keer")
	gelijk(st()["bladzij"]["zinnen"].size(), 3, "drie zinnen")
	past(h, "vorige")
	for i in 3: await tik("verder")
	await beelden(6)
	gelijk(st()["blad"], "gesprek", "het maatje zegt er iets over")
	await praat_uit()
	gelijk(st()["blad"], "lezen", "dan leest het kind de naam")
	await kies(1)
	await beelden(20)
	gelijk(st()["scherm"], "wereld", "en dan de markt")
	gelijk(Staat.verhaal["speler"], "hond", "je dier blijft je dier")
	gelijk(st()["tijd"]["jaar"], "herfst", "het is herfst")
	await praat_uit()
	gelijk(st()["zinnen"].size(), 2, "de eerste kaartjes")
	klaar()

func test_een_aankomst_en_een_gesprekje() -> void:
	await start({}, "markt")
	var v := h.verhaal as Verhaal
	waar(st()["knoppen"].has("praatje:putjes"), "er hangt een wolkje: %s" % [st()["knoppen"].keys()])
	await tik("praatje:putjes")
	gelijk(st()["blad"], "gesprek", "het kind luistert mee")
	gelijk((await praat_uit()).size(), 4, "vier ballonnen, Komma als laatste")
	waar(Staat.heeft("zag:praatje.putjes"), "gehoord")
	waar(not st()["knoppen"].has("praatje:putjes"), "het wolkje is weg")
	await v._reis("bakkerij", "markt")
	waar(st()["verhaal"]["paneel"]["paneel"].begins_with("Dat gebrom"), "bij het binnenkomen zegt Komma iets: %s" % st()["verhaal"]["paneel"]["paneel"])
	klaar()

## Een zin van een klikgrapje, bij het ding zelf en zonder portret: het verhaal wacht tot hij gelezen is.
func test_een_klikzin_en_foto_s_die_voorbij_waaien() -> void:
	await start({}, "markt")
	var v := h.verhaal as Verhaal
	Hoofd.rust = false
	v.doe([["grapje", "markt/haan"], ["zet", "erna"], ["speel", "bestaat_niet"]])
	var w: Scherm = h.scherm
	for i in 400:
		await beelden()
		if is_instance_valid(w.get("_wacht_op_lezen")): break
	waar(is_instance_valid(w.get("_wacht_op_lezen")), "de zin hangt er nog")
	waar(v.stand()["bezig"], "en het verhaal wacht")
	w.tik(Vector2(5, 5))
	verwacht_fout()                                          # het spel dat er niet is: zover is het dan
	await beelden(4)
	waar(not v.stand()["bezig"], "een tik en het gaat verder")
	Hoofd.rust = true
	Staat.boek["klaar"] = {"aflevering1": {"keer": 1}}
	await v.doe([["blad", "plakboek", {"waai": true}]])
	await beelden(2)
	waar(h.blad() == null and h.find_children("*", "Voorbij", true, false).is_empty(), "de foto's zijn voorbij, er ligt geen boekje")
	klaar()

func test_een_ding_in_de_ballon() -> void:
	await start({"brood_op": true, "zag:aankomst.1": true, "zag:praatje.putjes": true, "zag:praatje.stok": true, "houdt:bol": "tulp tot kar_los"}, "markt")
	waar(st()["knoppen"].has("praatje:taart"), "het wolkje hangt tussen Dons en de taart: %s" % [st()["knoppen"].keys()])
	await tik("praatje:taart")
	await tik("verder")
	var p: PratendPortret = h.blad().get("_portretten")["taart"]
	waar(p.heeft() and p.get("_plaat").texture == PratendPortret.ding("taart").tex, "de taart zelf")
	klaar()

func test_iets_krijgen_en_de_kast() -> void:
	await start({}, "markt")
	var v := h.verhaal as Verhaal
	v.praat("dons")
	await beelden(4)
	await kies(2)
	gelijk(h.blad().get("_plaat"), "kleed/slaapmuts", "je ziet wat je krijgt")
	await praat_uit()
	waar(Kleren.heeft("slaapmuts"), "in de kast")
	gelijk(Staat.boek["staart"], ["blad"], "en iets aan de vlieger")
	await tik("weg")
	waar(st()["knoppen"].has("kast"), "daarna staat de knop van de kast er even")
	await tik("kast")
	gelijk(st()["blad"], "kleerkast", "die opent de kast")
	klaar()

func test_een_speelvorm_in_het_verhaal() -> void:
	await start({"rijm_goed": true, "bol_roert": true, "brood_op": true, "zag:aankomst.1": true}, "markt")
	var v := h.verhaal as Verhaal
	v.doe([["speel", "kar_los"]])
	await beelden(4)
	gelijk(st()["spel"]["vorm"], "proefspel", "hij staat er")
	waar(not h.scherm.visible, "de wereld eronder is weg")
	await tik("weg")
	await beelden(3)
	waar(h.scherm.visible, "en weer terug")
	waar(not Staat.heeft("kar_los"), "weggaan verandert niets")
	v.doe([["speel", "kar_los"]])
	await beelden(4)
	await praat_uit()
	var n := str(Array(st()["zinnen"])[0]).split(" ").size()
	for i in n: await kies(1)
	await beelden(4)
	gelijk(Staat.verhaal["spel"], {"id": "kar_los", "stand": {"gelezen": true, "ligt": 0}, "hint": 0}, "halverwege bewaard")
	waar(Staat.uit_tekst(Staat.als_tekst()), "de opslag kan het lezen")
	gelijk(Staat.verhaal["spel"]["stand"]["gelezen"], true, "en houdt het vast")
	(h.blad() as Speelvorm).af("goed")
	await beelden(4)
	waar(Staat.heeft("kar_los"), "de uitkomst telt")
	waar(not Staat.verhaal.has("spel"), "en er staat niets meer half")
	klaar()

func test_een_rustpunt() -> void:
	await start({}, "markt")
	var v := h.verhaal as Verhaal
	v.doe([["zeg", ["x", "komma", "blij", "Even zitten."]], ["rust"], ["zet", "kleur_gekozen"], ["lees", "natbord"]])
	await beelden(4)
	await praat_uit()
	gelijk(st()["blad"], "rust", "verder of stoppen")
	waar(not Staat.heeft("kleur_gekozen"), "wat erna komt wacht")
	past(h, "rust")
	await tik("stoppen")
	await beelden(10)
	gelijk(st()["scherm"], "titel", "een andere keer")
	Staat.uit_tekst(Staat.als_tekst())
	h.begin_verhaal()
	await beelden(20)
	waar(Staat.heeft("kleur_gekozen"), "terug: het gaat verder waar het was")
	gelijk(st()["blad"], "leesding", "met wat er nog kwam")
	klaar()

func test_nacht_licht_en_na_lezen() -> void:
	await start({"weet_lepel": true}, "markt")
	var v := h.verhaal as Verhaal
	v.doe([["zet", "nacht_er"], ["ga", "markt", "speler", "nacht"], ["wijsje", "put"], ["weer", "regen", 1], ["draag", "dons", "pet"], ["doe", "komma", "juich", 300]])
	await beelden(20)
	gelijk(st()["tijd"]["licht"], "nacht", "het is nacht")
	gelijk(st()["tijd"]["weer"], "regen", "het regent")
	waar(v._doek == null, "het donkere doek is weg")
	klaar()

func test_het_slot_met_een_bladzij() -> void:
	await start({}, "markt")
	Dal.zet("kleur", "roze")
	Dal.zet("wagon", "stille_sok")
	var v := h.verhaal as Verhaal
	v.doe([["zet", "feest_klaar"]])
	await beelden(30)
	gelijk(st()["scherm"], "uit", "de bladzij")
	gelijk(st()["bladzij"]["zinnen"][0], "De taart werd roze.", "met wat het kind koos")
	gelijk(st()["bladzij"]["zinnen"][1], "De kar heet nu De Stille Sok.", "ook de naam")
	past(h, "uit")
	for k: String in ["volgende", "rond", "titel", "lees"]: waar(st()["knoppen"].has(k), "knop " + k)
	await tik("rond")
	await beelden(20)
	gelijk(st()["scherm"], "wereld", "rondlopen kan nog")
	klaar()

func test_opnieuw_gespeeld_welke_bladzij_blijft() -> void:
	await start({}, "markt")
	Staat.boek["dal"] = {"kleur": "roze", "wagon": "stille_sok"}
	Staat.boek["klaar"]["proef2"] = {"keer": 1}
	Staat.verhaal = Staat.verhaal.merged({"opnieuw": true}, true)
	Dal.zet("kleur", "goud")
	var v := h.verhaal as Verhaal
	v.doe([["zet", "feest_klaar"]])
	await beelden(10)
	gelijk(st()["blad"], "blijft", "een vraag voor alles samen")
	waar(not Staat.is_uit() and not Staat.heeft("zag:einde"), "tot het antwoord telt het einde nog niet: wie nu herlaadt krijgt het slot straks alsnog")
	past(h, "blijft")
	await tik("blijft_oud")
	await beelden(20)
	gelijk(Dal.waarde("kleur"), "roze", "het blijft zoals het was")
	gelijk(st()["bladzij"]["zinnen"][0], "De taart werd roze.", "ook op de bladzij")
	waar(Staat.is_uit(), "nu telt het")
	klaar()

func test_een_blad_aan_de_vliegerstaart() -> void:
	await start({}, "markt")
	Staat.boek["dal"] = {"kleur": "goud"}
	Staat.boek["staart"] = ["vlok", "blad_goud", "blad_roze", "ster"]
	Staat.staart("blad_rood")
	gelijk(Staat.boek["staart"].size(), 4, "er komt geen tweede blad bij")
	Dal.zet("kleur", "rood")
	Dal.rond_af("nieuw")
	gelijk(Staat.boek["staart"], ["vlok", "blad_rood", "ster"], "een blad, in de kleur die in het boek staat")
	klaar()

func test_een_blad_dat_meteen_klaar_is() -> void:
	await start({}, "markt")
	var b: Scherm = h.leg_op("rust", {})
	b.klaar.emit({"uit": "goed"})
	gelijk(await h.uitkomst(b), {"uit": "goed"}, "ook als het sein al geweest is")
	klaar()
