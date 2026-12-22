# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De voorleesronde: nooit straf, nooit vast.

const EEN := ["De eend zoekt een visje."]
const DRIE := ["We gaan naar het bos.", "Ik wil in de boot.", "Kom mee."]

var _uit := []

func _lees(h: Hoofd, zinnen: Array) -> Scherm:
	_uit = []
	var b := h.leg_op("lezen", {"zinnen": zinnen})
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return b

func test_goed_gelezen_gaat_verder() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	gelijk(b.get("fase"), "luistert", "zonder tik")
	oor_zegt("microfoon", [])
	gelijk(Oor.nu, "luistert", "oor")
	oor_zegt("tussen", [[true, false, false, false, false]])
	gelijk(b.stand()["raak"][0].count(true), 1, "kleurt mee")
	oor_zegt("uitslag", [[true, true, false, true, false]])
	gelijk(_uit, [{"keuze": 0, "hoe": "gelezen"}], "60 % is genoeg")
	ruim_op()

func test_twee_keer_niet_verstaan_en_het_verhaal_gaat_door() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	for i in 2:
		gelijk(_uit, [], "nog niet klaar")
		b.call("_begin_luisteren")
		oor_zegt("uitslag", [[false, false, false, false, false]])
	gelijk(_uit, [{"keuze": 0, "hoe": "vanzelf"}], "vanzelf verder")
	ruim_op()

func test_bij_drie_zinnen_mag_je_dan_tikken() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	waar(not b.vlakken().has("zin1"), "eerst lezen")
	for i in 2:
		oor_zegt("uitslag", [[false], [false], [false]])
	gelijk(b.get("fase"), "tikken", "fase")
	await beelden(3)
	gelijk(h.stand()["knoppen"].keys().filter(func(k: String) -> bool: return not k.begins_with("woord0")), ["lees", "weg", "zin1", "zin2", "zin3"], "de zinnen zijn te tikken, voorlezen mag ook nog")
	b.ronde.tik_zin(2)
	gelijk(_uit, [{"keuze": 2, "hoe": "getikt"}], "gekozen")
	ruim_op()

func test_zonder_oor_is_alles_te_tikken() -> void:
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	gelijk(_lees(h, DRIE).get("fase"), "tikken", "fase")
	ruim_op()

## Laadt het oor nog, dan wacht de ronde, en gaat vanzelf luisteren. Pas na een paar tellen mag tikken ook.
func test_het_oor_slaapt_nog() -> void:
	LeesRonde._wachtte_niet = false
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _lees(h, DRIE)
	gelijk(b.get("fase"), "slaapt", "de ronde wacht")
	waar(str(b.stand()["kop"]).contains("wakker"), "kop: %s" % b.stand()["kop"])
	await beelden(3)
	waar(not h.stand()["knoppen"].has("tikken"), "nog geen Liever tikken")
	Brug.ontvang('{"soort":"voortgang","binnen":30,"totaal":40}')
	gelijk(b.ronde._meter.vol, 0.75, "de meter loopt vol")
	b.ronde._process(LeesRonde.SLAAPT_KNOP + 0.1)
	await beelden(3)
	waar(h.stand()["knoppen"].has("tikken"), "nu wel")
	past(h, "het oor slaapt")
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk([b.get("fase"), Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "en dan vanzelf voorlezen")
	ruim_op()

func test_liever_tikken_terwijl_het_oor_slaapt() -> void:
	LeesRonde._wachtte_niet = false
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _lees(h, DRIE)
	b.ronde._process(LeesRonde.SLAAPT_KNOP + 0.1)
	b.ronde._wil_tikken()
	gelijk(b.get("fase"), "tikken", "deze zin met tikken")
	gelijk(bool(Staat.instelling("liever_tikken", false)), false, "dat is geen keus voor altijd")
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk(b.get("fase"), "tikken", "het oor komt: deze ronde blijft zoals hij was")
	await beelden(3)
	waar(h.stand()["knoppen"].has("lees"), "voorlezen mag wel")
	b.ronde.tik_zin(1)
	gelijk(_uit, [{"keuze": 1, "hoe": "getikt"}], "getikt")
	b = _lees(h, EEN)
	gelijk(b.get("fase"), "luistert", "en de volgende zin gaat weer met voorlezen")
	b.klaar.emit({})
	Oor.nu = "laadt"
	LeesRonde._wachtte_niet = true
	b = _lees(h, EEN)
	b.ronde._process(0.1)
	await beelden(2)
	waar(h.stand()["knoppen"].has("tikken"), "wie al eens niet wilde wachten hoeft dat niet weer")
	LeesRonde._wachtte_niet = false
	ruim_op()

func test_zonder_geduld_niet_wachten() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := h.leg_op("lezen", {"zinnen": ["De wind is weg!"], "geduld": false, "kop": "t_kop", "licht": true})
	gelijk([b.get("fase"), b.stand()["kop"]], ["tikken", "Lees de naam en tik erop."], "meteen tikken")
	b.klaar.emit({})
	Oor.nu = "klaar"
	b = h.leg_op("lezen", {"zinnen": ["De wind is weg!"], "kop": "t_kop", "licht": true})
	gelijk([b.get("fase"), b.stand()["kop"]], ["luistert", "Lees de naam van het verhaal."], "of voorlezen")
	waar(not b._sluier.visible, "de film blijft licht")
	await beelden(3)
	waar(not h.stand()["knoppen"].has("weg") and b._vel.size.y < 190.0, "het naambord en het dal blijven vrij: %s" % b._vel.size.y)
	ruim_op()

func test_laden_mislukt_dan_tikken() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _lees(h, DRIE)
	Brug.ontvang('{"soort":"oorfout","fout":"Error: geen net"}')
	gelijk(b.get("fase"), "tikken", "wachten heeft geen zin meer")
	ruim_op()

func test_microfoon_mag_niet() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	b.call("_begin_luisteren")
	oor_zegt("oorfout", [])
	gelijk(b.get("fase"), "tikken", "dan tikken")
	gelijk(b.get("pogingen"), 0, "geen poging geteld")
	ruim_op()

func test_app_even_weg_telt_niet() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	b.call("_begin_luisteren")
	oor_zegt("microfoon", [])
	Brug.ontvang('{"soort":"afgebroken"}')
	gelijk(b.get("fase"), "klaar", "opnieuw")
	gelijk(b.get("pogingen"), 0, "geen poging geteld")
	b.ronde._process(5.0)
	await beelden(2)
	gelijk(b.get("fase"), "klaar", "de microfoon gaat niet vanzelf weer open")
	waar(h.stand()["knoppen"].has("lees"), "daar is een knop voor")
	b.ronde._tik_lees()
	gelijk(b.get("fase"), "luistert", "en die werkt")
	ruim_op()

func test_liever_tikken_terwijl_de_browser_vraagt() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	b.call("_begin_luisteren")
	var nr: int = Brug.verstuurd[-1]["nr"]
	Brug.ontvang(JSON.stringify({"soort": "microfoon", "nr": nr, "stand": "vraagt"}))
	await beelden(2)
	waar(h.stand()["knoppen"].has("tikken"), "knop")
	b.ronde._wil_tikken()
	gelijk(b.get("fase"), "tikken", "fase")
	gelijk(Staat.instelling("liever_tikken"), true, "wie dat zegt als de browser het vraagt, hoeft het niet elke zin te zeggen")
	Staat.stel_in("liever_tikken", false)
	ruim_op()

# ------------------------------------------------------------------ de ronde in het klein: tijd, hulp, vergeven

func _luister(b: Scherm) -> LeesRonde:
	b.call("_begin_luisteren")
	oor_zegt("microfoon", [])
	return b.get("ronde")

func _gevraagd(soort: String) -> int:
	return Brug.verstuurd.filter(func(m: Dictionary) -> bool: return m["soort"] == soort).size()

func test_na_vijf_seconden_gloeit_het_volgende_woord() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, false, false, false]])
	r._process(4.0)
	gelijk(r.stand()["gloei"], [-1], "nog niet")
	r._process(1.5)
	gelijk(r.stand()["gloei"], [2], "het derde woord")
	oor_zegt("tussen", [[true, true, true, false, false]])
	gelijk(r.stand()["gloei"], [-1], "gehoord: de gloed is weg")
	ruim_op()

func test_genoeg_en_stil_dan_door() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, false, true, false]])
	r._process(1.0)
	gelijk(_gevraagd("klaar"), 0, "het kind leest misschien nog")
	r._process(1.0)
	gelijk(_gevraagd("klaar"), 1, "genoeg gehoord en stil: afronden")
	oor_zegt("uitslag", [[true, true, false, true, false]])
	gelijk(_uit, [{"keuze": 0, "hoe": "gelezen"}], "af")
	ruim_op()

## Genoeg gehoord, maar het kind is stil voor het laatste, moeilijke woord: dan is de zin niet af.
func test_nadenken_voor_het_laatste_woord() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": false}])
	r._process(1.9)
	gelijk([_gevraagd("klaar"), r.stand()["gloei"]], [0, [-1]], "het kind denkt na")
	r._process(0.2)
	gelijk(r.stand()["gloei"], [4], "het laatste woord gloeit zacht")
	r._process(2.2)
	gelijk(_gevraagd("klaar"), 0, "vier tellen is niet te lang")
	r._process(0.4)
	gelijk(_gevraagd("klaar"), 1, "maar het blijft niet vastzitten")
	ruim_op()

func test_nadenken_en_dan_toch_het_laatste_woord() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": false}])
	r._process(4.0)
	oor_zegt("tussen", [[true, true, true, true, true]], -1, "", [{"doorgelezen": true}])
	gelijk([_gevraagd("klaar"), r.stand()["raak"]], [0, [[true, true, true, true, true]]], "het las het zelf")
	r._process(0.3)
	gelijk(_gevraagd("klaar"), 1, "en dan meteen door")
	ruim_op()

## Na lang nadenken begint het kind aan het laatste woord: het oor verstaat het nog niet, maar dat is geen geroezemoes.
func test_nadenken_en_dan_beginnen_te_lezen() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": false}])
	for i in 40: r._process(0.1)
	oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": true}])
	for i in 8: r._process(0.1)
	r._ruis = 0.01                           # de proef praat altijd even hard: anders is dat de ruis van de kamer
	gelijk(_gevraagd("klaar"), 0, "het krijgt de tijd om het woord uit te lezen")
	for i in 30:
		oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": true}])
		r._process(0.1)
	gelijk(_gevraagd("klaar"), 1, "maar in een kamer die nooit stil wordt gaat het door")
	ruim_op()

func test_een_ander_lidwoord_kleurt_niet_vanzelf() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, ["Kom maar bij de grote boot."]))
	oor_zegt("tussen", [[true, true, true, false, true, false]], -1, "", [{"anders": [false, false, false, true, false, false], "doorgelezen": false}])
	gelijk(r.stand()["raak"], [[true, true, true, false, true, false]], "er klonk 'het': dat ene woord blijft zoals het is")
	oor_zegt("tussen", [[true, true, true, true, true, false]], -1, "", [{"anders": [false, false, false, false, false, false], "doorgelezen": false}])
	gelijk(r.stand()["raak"], [[true, true, true, true, true, false]], "las het kind het nog eens, dan kleurt het alsnog")
	ruim_op()

func test_een_ander_lidwoord_houdt_de_zin_niet_op() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[false, true, true, true, true]], -1, "", [{"anders": [true, false, false, false, false]}])
	r._process(0.3)
	gelijk(_gevraagd("klaar"), 1, "de zin is gewoon uit")
	oor_zegt("uitslag", [[false, true, true, true, true]], 0, "knop", [{"anders": [true, false, false, false, false]}])
	gelijk([_uit, r.stand()["raak"]], [[{"keuze": 0, "hoe": "gelezen"}], [[true, true, true, true, true]]], "en helemaal gekleurd")
	ruim_op()

func test_alles_gehoord_dan_meteen_door() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, DRIE))
	oor_zegt("tussen", [[false, false, false, false, false], [true, true, true, true, true], [false, false]])
	r._process(0.3)
	gelijk(_gevraagd("klaar"), 1, "ook bij kiezen")
	ruim_op()

func test_een_oor_dat_hangt_houdt_niets_op() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, true, true]])
	r._process(0.3)
	r._process(LeesRonde.UITSLAG_S + 0.1)
	gelijk(_uit, [{"keuze": 0, "hoe": "gelezen"}], "dan maar met wat er gehoord is")
	ruim_op()

func test_de_microfoon_gaat_niet_open() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	b.call("_begin_luisteren")
	b.get("ronde")._process(LeesRonde.OPEN_KNOP + 0.1)
	gelijk([b.get("fase"), Oor.bezig()], ["klaar", false], "vanzelf lukt het niet: dan de knop, misschien wil de browser een tik")
	b.ronde._tik_lees()
	b.get("ronde")._process(LeesRonde.OPEN_KNOP + 0.1)
	gelijk(b.get("fase"), "luistert", "na een tik wachten we langer")
	b.get("ronde")._process(LeesRonde.OPEN_S)
	gelijk(b.get("fase"), "tikken", "dan tikken")
	ruim_op()

func test_de_zin_die_je_leest_komt_naar_voren() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, ["We gaan naar het bos.", "Ik wil naar de boot.", "Kom mee."]))
	oor_zegt("tussen", [[false, false, true, false, false], [false, false, true, false, false], [false, false]])
	gelijk(r.stand()["voor"], -1, "een woord dat in twee zinnen zit zegt nog niets")
	oor_zegt("tussen", [[false, false, true, false, false], [true, true, true, false, false], [false, false]])
	gelijk(r._kaarten.map(func(k: LeesKaart) -> String: return k.stand), ["wijkt", "voor", "wijkt"], "de rest wijkt")
	oor_zegt("tussen", [[false, false, true, true, false], [true, true, true, false, false], [false, false]])
	gelijk(r.stand()["raak"][0].count(true), 1, "een zin die wijkt kleurt niet verder")
	ruim_op()

func test_een_gemist_woord_kleurt_mee() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, false, true, false, false]])
	gelijk(r.stand()["raak"], [[true, true, true, false, false]], "het gat is dicht")
	r._process(6.0)
	gelijk(_uit, [], "maar het telt niet als gehoord")
	ruim_op()

func test_twee_halve_keren_zijn_samen_genoeg() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	_luister(b)
	oor_zegt("uitslag", [[true, true, false, false, false]])
	gelijk(b.get("pogingen"), 1, "een poging")
	waar(not str(b.stand()["tekst"]).is_empty(), "het dier vraagt het vriendelijk")
	gelijk(b.get("fase"), "luistert", "en luistert vanzelf weer")
	oor_zegt("uitslag", [[false, false, true, false, false]])
	gelijk(_uit, [{"keuze": 0, "hoe": "gelezen"}], "samen 3 van 5")
	ruim_op()

func test_tweede_keer_bijna_is_ook_een_keuze() -> void:
	var h := await hoofd()
	var b := _lees(h, ["We gaan met de oude visser mee.", "Ik wil liever naar de grote boot.", "Kom mee."])
	_luister(b)
	oor_zegt("uitslag", [[false], [true, false, false, false, false, false, false], [false]])
	oor_zegt("uitslag", [[false], [true, true, false, false, false, false, false], [false]])
	gelijk(_uit, [{"keuze": 1, "hoe": "vanzelf"}], "twee woorden en meer dan de rest")
	ruim_op()

func test_niets_gezegd_is_geen_poging() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	_luister(b)
	for i in LeesRonde.STIL_KEER:
		oor_zegt("uitslag", [[false], [false], [false]], -1, "te lang")
		gelijk([b.get("pogingen"), b.get("fase"), Brug.verstuurd[-1]["soort"]], [0, "luistert", "luister"], "geen poging, en het oor luistert gewoon verder")
	oor_zegt("uitslag", [[false], [false], [false]], -1, "te lang")
	gelijk([b.get("pogingen"), b.get("fase"), b.stand()["kop"]], [0, "klaar", "Tik eerst op Lees voor."], "pas na een paar minuten gaat het oor dicht, en dan staat dat er ook")
	ruim_op()

func test_wie_lang_stil_is_krijgt_rust_en_het_handje() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	var r := _luister(b)
	r._process(8.5)
	gelijk(r.stand()["gloei"], [0, 0, 0], "het begin van elke zin gloeit")
	await beelden(2)
	waar(not h.stand()["knoppen"].has("tikken"), "nog geen handje")
	r._process(4.0)
	await beelden(2)
	waar(h.stand()["knoppen"].has("tikken"), "het handje")
	r._process(8.0)
	waar(str(b.stand()["tekst"]).contains("Kies maar"), "kies maar: %s" % b.stand()["tekst"])
	gelijk(b.get("fase"), "luistert", "en het luisteren gaat door")
	r._wil_tikken()
	gelijk(b.get("pogingen"), 0, "tikken is geen poging")
	waar(b.vlakken().has("zin3"), "alles is te tikken")
	ruim_op()

func test_vanzelf_luisteren_ook_na_een_getikte_zin() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	oor_zegt("microfoon", [])
	b.ronde._wil_tikken()
	b.ronde.tik_zin(0)
	gelijk(_uit, [{"keuze": 0, "hoe": "getikt"}], "getikt")
	Brug.ontvang('{"soort":"afgebroken"}')                 # en de microfoon ging intussen dicht
	b = _lees(h, DRIE)
	gelijk(b.get("fase"), "luistert", "zonder knop")
	b.klaar.emit({})
	b = h.leg_op("lezen", {"zinnen": DRIE, "vanzelf": false})
	gelijk(b.get("fase"), "klaar", "tenzij het verhaal dat niet wil")
	ruim_op()

func test_liever_tikken_als_instelling() -> void:
	var h := await hoofd()
	Staat.stel_in("liever_tikken", true)
	gelijk(_lees(h, DRIE).get("fase"), "tikken", "fase")
	Staat.stel_in("liever_tikken", false)
	ruim_op()

func test_eerst_vraagt_het_dier_of_het_mag() -> void:
	var h := await hoofd()
	Staat.instellingen.erase("mic_gevraagd")
	var b := _lees(h, EEN)
	b.ronde.vraag_eerst()
	await beelden(3)
	var kn: Dictionary = h.stand()["knoppen"]
	waar(kn.has("ja") and kn.has("tikken") and not kn.has("lees"), "ja of liever tikken: %s" % [kn.keys()])
	past(h, "de vraag")
	b.ronde._zegt_ja()
	gelijk(b.get("fase"), "luistert", "dan luisteren")
	oor_zegt("microfoon", [])
	waar(bool(Staat.instelling("mic_gevraagd", false)), "de browser gaf hem: niet nog eens vragen")
	ruim_op()

## Een oud verhaal op een toestel waar de microfoon nog nooit mocht: Komma vraagt het in de eerste ronde, een keer.
func test_komma_vraagt_het_vanzelf_als_het_nog_nooit_mocht() -> void:
	var h := await hoofd()
	Oor.met_pagina = func() -> bool: return true
	Staat.instellingen.erase("mic_gevraagd")
	var b := _lees(h, DRIE)
	gelijk(b.get("fase"), "mag", "eerst vragen")
	b.ronde._wil_tikken()
	gelijk([b.get("fase"), Staat.instelling("liever_tikken")], ["tikken", true], "liever niet")
	b.klaar.emit({})
	b = _lees(h, DRIE)
	gelijk(b.get("fase"), "tikken", "en dan vraagt hij het niet elke zin")
	b.klaar.emit({})
	Staat.stel_in("liever_tikken", false)
	b = _lees(h, DRIE)
	b.ronde._zegt_ja()
	var nr: int = Brug.verstuurd[-1]["nr"]
	Brug.ontvang(JSON.stringify({"soort": "oorfout", "nr": nr, "fout": "microfoon", "waarom": "NotAllowedError: nee"}))
	gelijk([b.get("fase"), Staat.instelling("liever_tikken"), Oor.mic_nee], ["tikken", true, "geweigerd"], "de browser zegt nee: verder met tikken")
	Staat.stel_in("liever_tikken", false)
	Staat.stel_in("mic_gevraagd", true)
	Oor.met_pagina = func() -> bool: return Brug.aan()
	Oor.mic_nee = ""
	ruim_op()

func test_mag_niet_dan_staat_de_vraag_er_weer() -> void:
	var h := await hoofd()
	var b := h.leg_op("lezen", {"zinnen": DRIE, "vraag": "Waar gaan we heen?", "wie": "vos"})
	b.ronde.vraag_eerst()
	waar(b.stand()["tekst"] != "Waar gaan we heen?", "hij vraagt of het mag")
	b.ronde._wil_tikken()
	gelijk(b.stand()["tekst"], "Waar gaan we heen?", "zonder er iets van te zeggen")
	gelijk(b.stand()["fase"], "tikken", "fase")
	Staat.stel_in("liever_tikken", false)
	ruim_op()

func _muis(k: LeesKaart, woord: int, neer: bool, i: int, r: LeesRonde) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = k.zin.position + k.zin.get_child(woord).position + Vector2(4, 8)
	r._op_kaart(e, i)

func test_een_tik_op_een_woord_zegt_het_voor() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	await beelden(3)
	waar(b.vlakken().has("woord1_5"), "de woorden zijn te vinden")
	var r: LeesRonde = b.ronde
	oor_zegt("microfoon", [])
	Brug.ontvang('{"soort":"afgebroken"}')                 # het oor is even dicht
	_muis(r._kaarten[0], 4, true, 0, r)
	_muis(r._kaarten[0], 4, false, 0, r)
	gelijk([Brug.verstuurd[-1]["soort"], Brug.verstuurd[-1]["tekst"]], ["zeg", "bos"], "zonder opname zegt de telefoon het")
	gelijk(b.get("fase"), "klaar", "verder verandert er niets")
	gelijk(b.get("pogingen"), 0, "geen poging")
	r._hulp.free()
	_luister(b)
	_muis(r._kaarten[1], 1, true, 1, r)
	_muis(r._kaarten[1], 1, false, 1, r)
	gelijk(Brug.verstuurd[-1]["tekst"], "wil", "ook tijdens het luisteren")
	gelijk([b.get("fase"), Oor.nu], ["luistert", "klaar"], "het oor hoort het voorzeggen niet")
	past(h, "hulp bij een woord")
	r._hulp.queue_free()
	await beelden(2)
	gelijk([Brug.verstuurd[-1]["soort"], b.get("fase"), b.get("pogingen")], ["luister", "luistert", 0], "en luistert daarna vanzelf verder")
	ruim_op()

func test_met_je_vinger_langs_de_woorden() -> void:
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	var b := _lees(h, DRIE)
	await beelden(3)
	var r: LeesRonde = b.ronde
	var k := r._kaarten[0]
	_muis(k, 0, true, 0, r)
	for w in [1, 2]:
		var e := InputEventMouseMotion.new()
		e.position = k.zin.position + k.zin.get_child(w).position + Vector2(4, 8)
		r._op_kaart(e, 0)
	gelijk(k.zin.raak(), [true, true, true, false, false], "de woorden kleuren onder je vinger")
	gelijk(_uit, [], "nog bezig")
	_muis(k, 2, false, 0, r)
	gelijk(_uit, [{"keuze": 0, "hoe": "getikt"}], "loslaten = dit zeg ik")
	ruim_op()

func test_een_woord_vasthouden_kiest_niet() -> void:
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	var b := _lees(h, DRIE)
	await beelden(3)
	var r: LeesRonde = b.ronde
	_muis(r._kaarten[0], 4, true, 0, r)
	r._process(LeesRonde.HOUD_S + 0.1)
	_muis(r._kaarten[0], 4, false, 0, r)
	gelijk(_uit, [], "vasthouden is om hulp vragen")
	gelijk(Brug.verstuurd[-1]["tekst"], "bos", "en die komt")
	ruim_op()

func test_stukjes() -> void:
	for paar: Array in [["vliegerfeest,", "vlie-ger-feest"], ["bakker", "bak-ker"], ["Vanavond", "va-na-vond"], ["lachen", "la-chen"], ["meisje", "mei-sje"], ["venster", "ven-ster"],
			["bijen", "bij-en"], ["mooie", "mooi-e"], ["nieuwe", "nieu-we"], ["wind!", "wind"], ["paddenstoel", "pad-den-stoel"], ["ik", "ik"], ["eieren", "ei-e-ren"], ["sst", "sst"]]:
		gelijk("-".join(Voorzeg.stukjes(paar[0])).to_lower(), str(paar[1]).to_lower(), paar[0])

## Klaar staat waar net Verder stond. Wie doortikt zonder iets te zeggen heeft niets geprobeerd: het dier zegt wat er te doen is, en het oor luistert door.
## Tikt het kind het nog eens, dan vindt het dat het gelezen heeft: dan hoorde het oor het gewoon niet.
func test_klaar_zonder_iets_te_zeggen_is_geen_poging() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	_luister(b)
	await beelden(2)
	waar(not h.stand()["knoppen"].has("klaar"), "Klaar is er nog niet")
	b.ronde._tik_klaar()
	oor_zegt("uitslag", [[false], [false], [false]], -1, "knop")
	gelijk([b.get("pogingen"), b.get("fase")], [0, "luistert"], "gewoon verder luisteren")
	waar(str(b.stand()["tekst"]).contains("Kies maar"), "kies maar: %s" % b.stand()["tekst"])
	b.ronde._tik_klaar()
	oor_zegt("uitslag", [[false], [false], [false]], -1, "knop")
	gelijk([b.get("pogingen"), b.get("fase")], [1, "luistert"], "wie het nog eens zegt heeft gelezen")
	_luister(b)
	oor_zegt("tussen", [[true, false, false, false, false], [false], [false]])
	await beelden(2)
	waar(h.stand()["knoppen"].has("klaar"), "er is iets gehoord: nu kan het af")
	ruim_op()

func test_een_blad_dat_weggaat_laat_het_volgende_luisteren() -> void:
	var h := await hoofd()
	_luister(_lees(h, EEN))
	oor_zegt("uitslag", [[true, true, true, true, true]], 0)
	var b := h.leg_op("lezen", {"zinnen": DRIE})
	gelijk(b.get("fase"), "luistert", "vanzelf")
	await beelden(3)
	gelijk([b.get("fase"), Oor.bezig()], ["luistert", true], "en dat blijft zo als het oude blad weg is")
	ruim_op()
