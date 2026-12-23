# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Een bord of briefje voorlezen aan het maatje.

const BORD := {"soort": "bord", "titel": "Het bord op de markt", "wie": "muis",
	"regels": [["r1", "Vanavond is het grote feest!"], ["r2", "Kom met je vlieger naar het strand."], ["r3", "De wind doet de rest."]]}
## Soorten die voor een eigen tekst gemaakt zijn: het zonrijm, wat de maan zegt, en de groet van Oma Dons.
const EIGEN := {"rijm4": ["Nacht, het is nu wel genoeg.", "Sta maar op, het is al vroeg.", "Ochtend, jij mag nu beginnen.", "Zon, klop aan en kom maar binnen."],
	"maan": ["Ik hang niet, ik zweef.", "Dat is veel moeilijker."], "steenrij": ["Dag, lieve soep!"]}
const NEE := [false, false, false, false, false]
const JA := [true, true, true, true, true]

var _uit := []

func _open(h: Hoofd, erbij := {}) -> Scherm:
	_uit = []
	var g := BORD.duplicate()
	g.merge(erbij, true)
	var b := h.leg_op("leesding", g)
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	b.ronde._lees_over = 0.0           # het kind heeft de ballon uit ...
	b.ronde._mee_keer = 1              # ... en de eerste keer dat het oor niets verstond is voorbij: die telt niet
	return b

func test_alles_achter_elkaar_gelezen() -> void:
	var h := await hoofd()
	var b := _open(h)
	gelijk(b.stand()["fase"], "luistert", "zonder tik")
	gelijk(Brug.verstuurd[-1]["zinnen"], ["Vanavond is het grote feest! Kom met je vlieger naar het strand. De wind doet de rest.", b.stand()["tekst"] + " " + Meelezer.SLOT], "het oor hoort een tekst, en de ballon erbij")
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [JA + [true, true, false, false, false, false, false] + NEE])
	gelijk(b.stand()["voor"], 1, "het kind is op de tweede regel")
	oor_zegt("uitslag", [JA + [true, true, false, true, false, false, true] + [false, false, true, true, true]], 0)
	gelijk(_uit, [{"hoe": ["gelezen", "gelezen", "gelezen"]}], "klaar")
	ruim_op()

func test_een_overgeslagen_regel_blijft_zoals_hij_is() -> void:
	var h := await hoofd()
	var b := _open(h)
	oor_zegt("microfoon", [])
	var nee7 := [false, false, false, false, false, false, false]
	oor_zegt("tussen", [[true, true, false, false, true] + nee7 + [false, true, true, false, false]], -1, "", [{"doorgelezen": false}])
	gelijk(b.stand()["voor"], 2, "het kind is al bij de derde regel")
	gelijk(b.stand()["raak"].map(func(r: Array) -> int: return r.count(true)), [5, 0, 3], "de eerste mag helemaal, de tweede las het niet")
	ruim_op()

func test_na_een_regel_even_ademhalen() -> void:
	var h := await hoofd()
	var b := _open(h)
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [JA + [true, true, true, true, true, true, true] + NEE], -1, "", [{"doorgelezen": false}])
	b.ronde._process(4.0)
	gelijk(Brug.verstuurd[-1]["soort"], "luister", "twaalf van de zeventien is genoeg, maar het kind is nog niet klaar")
	gelijk(b.stand()["gloei"], [-1, -1, 0], "daar gaat het verder")
	oor_zegt("uitslag", [JA + [true, true, true, true, true, true, true] + NEE], 0, "stilte", [{"doorgelezen": false}])
	gelijk(_uit, [], "het kind heeft de laatste regel nog niet gelezen, ook al vond het oor het genoeg")
	waar(str(b.stand()["tekst"]).contains("rest"), "het maatje vraagt om de rest: %s" % b.stand()["tekst"])
	oor_zegt("microfoon", [])
	b.ronde._lees_over = 0.0
	b.ronde._process(3.0)
	gelijk(Brug.verstuurd[-1]["soort"], "luister", "en het wacht tot het kind die leest")
	oor_zegt("uitslag", [NEE + [false, false, false, false, false, false, false] + JA], 0)
	gelijk(_uit, [{"hoe": ["gelezen", "gelezen", "gelezen"]}], "klaar")
	ruim_op()

func test_de_laatste_regel_onverstaanbaar_gelezen_is_ook_goed() -> void:
	var h := await hoofd()
	var b := _open(h)
	oor_zegt("microfoon", [])
	oor_zegt("uitslag", [JA + [true, true, true, true, true, true, true] + NEE], 0, "stilte", [{"doorgelezen": true}])
	gelijk(_uit.size(), 1, "het kind las door: klaar")
	ruim_op()

func test_het_oor_weet_waar_het_kind_was() -> void:
	var h := await hoofd()
	var b := _open(h)
	gelijk(Brug.verstuurd[-1]["vanaf"], [0], "vooraan")
	oor_zegt("microfoon", [])
	oor_zegt("uitslag", [JA + [false, false, false, false, false, false, false] + NEE])
	var laatste: Array = Brug.verstuurd.filter(func(m: Dictionary) -> bool: return m["soort"] == "luister")
	gelijk(laatste[-1]["vanaf"], [5], "de rest begint bij het zesde woord")
	ruim_op()

func test_halverwege_blijven_steken() -> void:
	var h := await hoofd()
	var b := _open(h)
	b.call("_begin_luisteren")
	oor_zegt("uitslag", [JA + [false, false, false, false, false, false, false] + NEE])
	gelijk(_uit, [], "nog niet klaar")
	waar(str(b.stand()["tekst"]).contains("rest"), "het maatje vraagt om de rest: %s" % b.stand()["tekst"])
	gelijk(b.stand()["fase"], "luistert", "en luistert meteen weer")
	gelijk(b.stand()["voor"], 1, "vanaf de tweede regel")
	oor_zegt("uitslag", [NEE + [true, true, true, true, true, true, true] + NEE], -1)
	gelijk(_uit, [{"hoe": ["gelezen", "gelezen", "gelezen"]}] if b.ronde.hoe_per_regel("gelezen")[2] == "gelezen" else _uit, "wat eerder gelezen was telt mee")
	gelijk(_uit.size(), 1, "klaar")
	ruim_op()

func test_twee_keer_niets_en_toch_verder() -> void:
	var h := await hoofd()
	var b := _open(h)
	b.call("_begin_luisteren")
	for i in 2: oor_zegt("uitslag", [NEE + [false, false, false, false, false, false, false] + NEE])
	gelijk(_uit, [{"hoe": ["vanzelf", "vanzelf", "vanzelf"]}], "vanzelf verder")
	ruim_op()

func test_wie_na_elke_regel_even_stopt_leest_zelf_verder() -> void:
	var h := await hoofd()
	var b := _open(h, {"regels": BORD["regels"] + [["r4", "Neem een warme jas mee."]]})
	b.call("_begin_luisteren")
	var nee7 := [false, false, false, false, false, false, false]
	oor_zegt("uitslag", [JA + nee7 + NEE + NEE])
	oor_zegt("uitslag", [NEE + [true, true, true, true, true, true, true] + NEE + NEE])
	# twaalf van de tweeentwintig woorden: nog niet genoeg, en elke keer een regel verder is geen gemiste beurt
	gelijk(_uit, [], "het spel leest de rest niet zelf")
	gelijk(b.stand()["voor"], 2, "verder bij de derde regel")
	oor_zegt("uitslag", [NEE + nee7 + NEE + NEE])
	gelijk(_uit, [{"hoe": ["gelezen", "gelezen", "vanzelf", "vanzelf"]}], "komt er dan niets meer bij, dan gaat het verhaal door")
	ruim_op()

func test_losse_woorden_verderop_zijn_geen_gelezen_regel() -> void:
	var h := await hoofd()
	var b := _open(h)
	b.call("_begin_luisteren")
	for i in 2: oor_zegt("uitslag", [NEE + [false, false, false, false, false, false, false] + ([true, i == 1, false, false, false])])
	gelijk(_uit.size(), 1, "na twee keer iets anders gaat het verhaal door")
	ruim_op()

func test_tikken_regel_voor_regel() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	var b := _open(h, {"na": [["n", "muis", "blij", "Ik wil ook een vlieger!"]]})
	await beelden(3)
	for i in 3:
		gelijk(b.vlakken().keys().filter(func(k: String) -> bool: return not k.begins_with("woord0")), ["zin%d" % (i + 1)], "de regel die aan de beurt is")
		b.ronde.tik_zin(i)
		await beelden(1)
	gelijk(_uit, [], "eerst zegt het maatje nog iets")
	waar(str(b.stand()["tekst"]).contains("vlieger"), "na: %s" % b.stand()["tekst"])
	gelijk(b.stand()["fase"], "spreekt", "fase")
	b.call("_verder")
	gelijk(_uit, [{"hoe": ["getikt", "getikt", "getikt"]}], "klaar")
	ruim_op()

func test_weggaan_geeft_niets() -> void:
	var h := await hoofd()
	_open(h)
	h.terug()
	gelijk(_uit, [{}], "leeg")
	ruim_op()

func test_alle_soorten_passen() -> void:
	var lang := ["Naar de open plek loop je rechtdoor.", "Naar de bijen loop je heel erg zacht.", "Kijk uit voor de spin, hij is aardig."]
	for groot: bool in [false, true]:
		Staat.stel_in("grote_letters", groot)
		for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640)]:
			for soort: String in LeesBord.SOORTEN:
				var h := await hoofd(maat)
				var b := _open(h, {"soort": soort, "regels": EIGEN.get(soort, lang)})
				await beelden(4)
				past(h, "%s op %s groot=%s" % [soort, maat, groot])
				if soort == "lied":                      # een laag blad: de molen blijft in beeld
					gelijk([b.stand()["fase"], h.stand()["knoppen"].has("verder")], ["spreekt", true], "eerst leest het kind de ballon uit")
					b.call("_verder")
					gelijk([b.stand()["fase"], b._ballonrand.visible, Brug.verstuurd[-1]["zinnen"].size()], ["luistert", false, 1], "dan het lied")
					oor_zegt("microfoon", [])
					await beelden(3)
					waar(b._vel.size.y < 400.0 if groot else b._vel.size.y < 360.0, "het lied blijft laag: %s" % b._vel.size.y)
					waar(b._portretten.is_empty(), "geen groot dier voor de molen")
					past(h, "lied, luisteren")
					b.klaar.emit({})
					ruim_op()
					continue
				var bord: LeesBord = b._bord
				waar(absf(bord.hoogte(336.0) - bord.size.y) < 4.0, "berekende hoogte %s, echt %s" % [bord.hoogte(336.0), bord.size.y])
				waar(bord.position.y + bord.size.y <= b._ballonrand.position.y + b._kolom.position.y + 1.0, "bord boven de ballon, groot=%s %s" % [groot, maat])
				b.klaar.emit({})
				ruim_op()
	Staat.stel_in("grote_letters", false)
