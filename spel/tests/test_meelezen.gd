# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het kind leest wat het dier zegt hardop mee. Dat telt nooit als een poging, en niemand vraagt het nog een keer.

const VRAAG := "Oma Dons zoekt haar bril. Weet jij waar hij is?"          # 10 woorden
const KIES := ["Oma Dons heeft hem op.", "Ik zoek mee in de tas.", "Dag, ik kom zo terug."]

var SLOT := " " + Meelezer.SLOT
var _uit := []

func _open(h: Hoofd, kies := KIES) -> Scherm:
	_uit = []
	Staat.stel_in("mic_gevraagd", true)
	var b := h.leg_op("gesprek", {"zeg": [["", "vos", "blij", VRAAG]], "kies": kies})
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	oor_zegt("microfoon", [])
	return b

func _rij(n: int, raak := []) -> Array:
	var a := []
	a.resize(n)
	a.fill(false)
	for i: int in raak: a[i] = true
	return a

func _alles(n: int) -> Array:
	return _rij(n, range(n))

## Per zin een rij, met de ballon als laatste.
func _hoort(k1: Array, k2: Array, k3: Array, ballon: Array) -> Array:
	return [_rij(5, k1), _rij(6, k2), _rij(5, k3), _rij(10, ballon)]

func test_de_ballon_gaat_mee_naar_het_oor() -> void:
	var h := await hoofd()
	var b := _open(h)
	gelijk(Brug.verstuurd[-1]["zinnen"], KIES + [VRAAG + SLOT], "als laatste zin, met een woord erachter dat niemand zegt")
	waar(Brug.verstuurd[-1]["maxS"] >= 14.0 + 2.5 * 6 + 10.0, "en er is tijd om hem te lezen: %s" % Brug.verstuurd[-1]["maxS"])
	b.klaar.emit({})
	b = h.leg_op("gesprek", {"zeg": [["", "vos", "blij", "Hoi!"]], "kies": KIES})
	gelijk(Brug.verstuurd[-1]["zinnen"], KIES, "een los woord niet")
	b.klaar.emit({})
	b = h.leg_op("lezen", {"zinnen": KIES})
	gelijk(Brug.verstuurd[-1]["zinnen"], KIES, "en zonder ballon ook niet")
	ruim_op()

func test_alleen_de_ballon_gelezen_is_geen_poging() -> void:
	var h := await hoofd()
	var b := _open(h)
	var gebeurd := []
	b.ronde.gebeurt.connect(func(w: String) -> void: gebeurd.append(w))
	oor_zegt("tussen", _hoort([], [], [], [0, 1, 3]))
	gelijk(b.stand()["mee"], _rij(10, [0, 1, 2, 3]), "de ballon kleurt mee, ook het gemiste woord")
	await beelden(2)
	waar(not h.stand()["knoppen"].has("klaar"), "Klaar is er pas als er iets van een kaartje gehoord is")
	b.ronde._lees_over = 0.0
	oor_zegt("uitslag", _hoort([], [], [], range(10)), 3, "alles")            # het oor wijst de ballon aan
	gelijk([b.get("pogingen"), b.stand()["tekst"], b.stand()["fase"], _uit], [0, VRAAG, "luistert", []], "geen poging, geen nog een keer, en verder luisteren")
	waar(gebeurd.has("meegelezen") and not gebeurd.has("nog_eens"), "het dier knikt: %s" % [gebeurd])
	gelijk(b.stand()["mee"], _alles(10), "gekleurd blijft gekleurd")
	oor_zegt("microfoon", [])
	oor_zegt("uitslag", _hoort([], range(6), [], []), 1, "alles")
	gelijk(_uit, [{"keuze": 1, "hoe": "gelezen"}], "dan het kaartje")
	ruim_op()

func test_gedeelde_woorden_kleuren_het_kaartje_niet() -> void:
	var h := await hoofd()
	var b := _open(h)
	oor_zegt("tussen", _hoort([0, 1], [1], [], [0, 1, 2]))                       # "Oma Dons zoekt": staat ook op de kaartjes
	gelijk([b.stand()["raak"][0].count(true), b.stand()["raak"][1].count(true), b.stand()["voor"]], [0, 0, -1], "nog geen kaartje")
	oor_zegt("uitslag", _hoort([0, 1], [1], [], [0, 1, 2]), 0)                   # ook als het oor dat kaartje aanwijst
	gelijk([_uit, b.get("pogingen")], [[], 0], "niet gekozen, geen poging")
	oor_zegt("microfoon", [])
	oor_zegt("tussen", _hoort([0, 1, 2, 3], [], [], [0, 1]))                      # "heeft" en "hem" staan er niet in
	gelijk([b.stand()["raak"][0], b.stand()["voor"]], [[true, true, true, true, false], 0], "met eigen woorden erbij tellen ze wel")
	ruim_op()

func test_ballon_en_kaartje_in_een_adem() -> void:
	var h := await hoofd()
	var b := _open(h)
	oor_zegt("tussen", _hoort([], [], [], range(10)))
	oor_zegt("uitslag", _hoort([0, 1], [], range(5), range(10)))                 # allebei helemaal: het oor kiest zelf niet
	gelijk(_uit, [{"keuze": 2, "hoe": "gelezen"}], "het kaartje wint")
	waar(b.stand()["mee"].count(true) == 10, "en de ballon is gekleurd")
	ruim_op()

## Zo gaat het het vaakst: het kind leest de ballon hardop, haalt adem, en leest zijn zin. Een beurt, zonder gat ertussen.
func test_ballon_en_dan_de_zin_in_een_beurt() -> void:
	var h := await hoofd()
	var b := _open(h)
	gelijk(Brug.verstuurd[-1]["stilteS"], LeesRonde.MEE_STIL, "het oor houdt niet op als de ballon uit is")
	oor_zegt("tussen", _hoort([], [0, 1], [], range(10)))                           # "Ik zoek": zoek lijkt op zoekt, en een los woord zegt niets
	b.ronde._process(2.5)
	gelijk([b.stand()["fase"], b.stand()["voor"], _uit], ["luistert", -1, []], "nog geen kaartje, en het oor blijft open")
	oor_zegt("tussen", _hoort([], [0, 1, 2, 3, 4, 5], [], range(10)))
	gelijk(b.stand()["voor"], 1, "nu wel")
	b.ronde._process(0.1)
	b.ronde._process(0.3)
	gelijk([_uit, b.get("pogingen")], [[{"keuze": 1, "hoe": "gelezen"}], 0], "en meteen door, zonder het oor alles nog eens te laten narekenen")
	ruim_op()

func test_na_de_ballon_nog_iets_onverstaanbaars() -> void:
	var h := await hoofd()
	var b := _open(h)
	oor_zegt("tussen", _hoort([], [], [], range(10)))
	b.ronde._lees_over = 0.0
	b.ronde._process(4.0)
	gelijk(_gevraagd("klaar"), 0, "alleen de ballon: het kind mag nu rustig kiezen")
	b.ronde._stil = 0.0
	for i in 6: b.ronde._process(0.2)                                            # het praat nog, en er komt geen woord uit
	b.ronde._stil = LeesRonde.NIETS_NA
	b.ronde._klonk_na = 1.2
	b.ronde._process(0.1)
	gelijk(_gevraagd("klaar"), 1, "er klonk nog iets na de ballon")
	oor_zegt("uitslag", _hoort([], [], [], range(10)), -1, "knop")
	gelijk(b.get("pogingen"), 1, "dat was zijn eigen zin: vraag het nog eens")
	ruim_op()

func _gevraagd(soort: String) -> int:
	return Brug.verstuurd.filter(func(m: Dictionary) -> bool: return m["soort"] == soort).size()

func test_na_drie_keer_luistert_het_zonder_de_ballon() -> void:
	var h := await hoofd()
	var b := _open(h)
	b.ronde._lees_over = 0.0
	for i in 3:
		gelijk(Brug.verstuurd[-1]["zinnen"].size(), 4, "beurt %d met de ballon" % i)
		oor_zegt("uitslag", _hoort([], [], [], range(3 * i, 3 * i + 3)))
		oor_zegt("microfoon", [])
	gelijk([Brug.verstuurd[-1]["zinnen"].size(), b.get("pogingen")], [3, 0], "de vierde keer alleen de kaartjes")
	oor_zegt("tussen", [_rij(5), _rij(6), _rij(5)])
	b.ronde._sprak = true
	oor_zegt("uitslag", [_rij(5), _rij(6), _rij(5)])
	gelijk(b.get("pogingen"), 1, "en dan telt het gewoon")
	waar(b.stand()["tekst"] != VRAAG, "het dier vraagt het nog eens")
	gelijk(Brug.verstuurd[-1]["zinnen"], KIES + [b.stand()["tekst"] + SLOT], "wat het dier nu zegt luistert weer mee")
	ruim_op()

func test_ook_bij_een_tekst() -> void:
	var h := await hoofd()
	_uit = []
	var b := h.leg_op("leesding", {"soort": "bord", "wie": "muis", "regels": ["Vanavond is het grote feest!", "De wind doet de rest."], "voor": [["", "muis", "blij", "Kijk, het grote bord! Wat staat er?"]]})
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	oor_zegt("microfoon", [])
	b.ronde._lees_over = 0.0
	# "Kijk het grote bord": "het" en "grote" staan ook op het bord
	oor_zegt("uitslag", [_rij(10, [2, 3]), _rij(7, [0, 1, 2, 3])], 1)
	gelijk([b.stand()["raak"][0].count(true), b.get("pogingen"), _uit], [0, 0, []], "het bord kleurt niet, geen poging")
	gelijk(b.stand()["mee"].count(true), 4, "de ballon wel")
	oor_zegt("microfoon", [])
	oor_zegt("uitslag", [_alles(10), _rij(7)], 0)
	gelijk(_uit, [{"hoe": ["gelezen", "gelezen"]}], "en dan het bord")
	ruim_op()

## Zegt het dier iets nieuws terwijl het oor al open is ("Neem de tijd"), dan leest het kind dat misschien ook hardop.
func test_een_nieuwe_ballon_tijdens_het_luisteren() -> void:
	var h := await hoofd()
	var b := _open(h)
	b.ronde._lees_over = 0.0
	b.ronde._process(LeesRonde.WACHT_NA + 0.1)
	waar(b.stand()["tekst"] != VRAAG, "neem de tijd: %s" % b.stand()["tekst"])
	gelijk([Brug.verstuurd[-1]["zinnen"], b.stand()["fase"]], [KIES + [b.stand()["tekst"] + SLOT], "luistert"], "het oor kent de nieuwe tekst")
	b.klaar.emit({})
	b = _open(h)                                                                  # ook als het kind de ballon al las, en toen lang stil was
	oor_zegt("tussen", _hoort([], [], [], range(10)))
	b.ronde._lees_over = 0.0
	for i in 5: b.ronde._process(4.2)
	waar(b.stand()["tekst"] != VRAAG, "neem de tijd: %s" % b.stand()["tekst"])
	gelijk([Brug.verstuurd[-1]["zinnen"], b.stand()["mee"].has(true), b.get("pogingen")], [KIES + [b.stand()["tekst"] + SLOT], false, 0], "een nieuwe tekst, een nieuwe beurt, geen poging")
	# en komt er toch nog iets over de oude ballon binnen, dan wijst dat nooit een kaartje aan dat er niet is
	oor_zegt("microfoon", [])
	b.ronde._mee.aan = false
	b.ronde._sprak = true
	b.ronde._klonk = 2.0
	oor_zegt("uitslag", _hoort([], [], [], range(10)), 3, "alles")
	gelijk([_uit, b.get("pogingen")], [[], 1], "geen vierde kaartje")
	ruim_op()

## Terwijl het kind de ballon leest verhoort het oor zich weleens in een kaartje. Pas wat er NA de ballon komt is een keus.
func test_verhoord_tijdens_de_ballon() -> void:
	var h := await hoofd()
	var b := _open(h)
	b.ronde._lees_over = 0.0
	oor_zegt("tussen", _hoort([], [], [], range(4)))
	oor_zegt("tussen", _hoort([], [], [1, 4], range(4)))                            # "ik" en "terug", ergens uit de ballon verstaan
	gelijk(b.stand()["voor"], 2, "even lijkt het een kaartje")
	oor_zegt("tussen", _hoort([], [], [1, 4], range(8)))
	b.ronde._process(0.1)
	b.ronde._process(3.2)
	gelijk(_uit, [], "maar de ballon ging door: niets gekozen")
	oor_zegt("uitslag", _hoort([], [], [1, 4], range(8)), 2)
	gelijk([_uit, b.get("pogingen")], [[], 0], "ook niet als het oor dat vindt, en geen poging")
	ruim_op()

func test_de_meelezer_zelf() -> void:
	var m := Meelezer.new()
	m.zet("Kijk!")
	gelijk(m.begin(["Ik wil koek."]), "", "een los woord luistert niet mee")
	m.zet("Kijk, Oma Dons zoekt iets.")
	gelijk(m.begin(["Dag Oma Dons, daar ben ik!", "Ik zoek mee."]), "Kijk, Oma Dons zoekt iets. qqq", "de zin voor het oor")
	waar(not m.telt(0, [false, true, true, false, false, false]), "Oma Dons kan uit de ballon komen")
	waar(m.telt(0, [true, true, true, false, false, false]), "met Dag erbij niet")
	waar(m.neem([false, true, true, false, false, false], [[false, false, false, false, false, false], [false, false, false]]), "er kwam iets bij")
	waar(not m.las(), "Oma Dons staat ook op een kaartje: dat zegt niet dat het kind de ballon las")
	m.neem([true, true, true, false, true, false], [[false, false, false, false, false, false], [false, false, false]])
	waar(m.las() and m.uit(), "Kijk en iets: nu wel, tot het eind")
	waar(m.leest() and m.rest() == 0, "vier van de vijf: het kind las hem voor")
	m.zet("Zoek sporen bij de slaapsteen, en vraag het rond.")
	m.begin(["Dag!"])
	m.neem([false, false, false, true, false, false, false, true, false, false], [[false]])
	waar(not m.leest(), "twee losse woorden zeggen niets: dat hoort het oor ook in een andere zin")
	m.neem([true, true, false, true, false, false, false, true, false, false], [[false]])
	waar(m.leest() and m.rest() == 1, "vier van de acht wel, en er komt nog een woord")
	m.begin(["Dag!"])
	waar(not m.leest(), "een nieuwe beurt")
	m.zet("Kijk maar goed. Er staat een heel lang stuk tekst.")
	m.begin(["Dag!"])
	m.neem([true, true, true, true, true, false, false, false, false, false], [[false]])
	m.begin(["Dag!"])
	m.neem([false, false, false, false, false, false, true, true, false, false], [[false]])
	waar(m.leest(), "en wie verder leest waar hij was hoeft niet opnieuw te beginnen")
	m.zet("Kijk, Oma Dons zoekt iets.")
	m.begin(["Dag Oma Dons, daar ben ik!", "Ik zoek mee."])
	m.neem([true, true, true, false, true, false], [[false, false, false, false, false, false], [false, false, false]])
	gelijk(m.rijen([[true, true, true, false, false, false], [false, true, false]]), [[true, false, false, false], [false, false]], "dan tellen alleen de eigen woorden")
	gelijk(m.keuze([[true, true, true, true, false, false], [false, false, false]]), 0, "Dag ... daar: twee eigen woorden na de ballon")

func test_alle_woorden_gedeeld() -> void:
	var h := await hoofd()
	var b := _open(h, ["Oma Dons zoekt.", "Kom mee."])
	oor_zegt("uitslag", [_alles(3), _rij(2), _rij(10, [0, 1, 2])], 0)
	gelijk(_uit, [{"keuze": 0, "hoe": "gelezen"}], "een kaartje zonder eigen woorden telt als het helemaal klinkt en de ballon niet")
	b = _open(h, ["Oma Dons zoekt.", "Kom mee."])
	b.ronde._lees_over = 0.0
	oor_zegt("uitslag", [_alles(3), _rij(2), _alles(10)], -1)
	gelijk(_uit, [], "maar niet als het kind de ballon las")
	ruim_op()

func test_lijkt() -> void:
	for r: Array in [["vlieger", "Vliegers!", true], ["bril.", "bril", true], ["de", "te", false], ["wind", "wint", true], ["molen", "tas", false], ["Eén", "een", true], ["een", "eens", false]]:
		gelijk(LeesRegels.lijkt(r[0], r[1]), r[2], "%s en %s" % [r[0], r[1]])
