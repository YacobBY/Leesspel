# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De voorleesronde: nooit straf, nooit vast. Wat hier `tikken_mag = true` zet gaat over tikken in plaats van lezen, dat nu uit staat (Oor.tikken_mag);
## hoe het zonder tikken gaat staat in test_zondertik.gd, en een woord spellen in test_voorzeg.gd.

const EEN := ["De eend zoekt een visje."]
const DRIE := ["We gaan naar het bos.", "Ik wil in de boot.", "Kom mee."]
const ZONDER := ["We gaan naar het zwoembos.", "Ik zwoef in de boot.", "Kom mee."]      ## met woorden die niet bestaan, en waar dus nooit een opname van is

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

func test_bij_drie_zinnen_wijs_je_dan_aan_wat_je_las() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _lees(h, DRIE)
	waar(not b.vlakken().has("zin1"), "eerst lezen")
	for i in 2:
		oor_zegt("uitslag", [[false], [false], [false]])
	gelijk(b.get("fase"), "tikken", "fase")
	await beelden(3)
	gelijk(h.stand()["knoppen"].keys().filter(func(k: String) -> bool: return not k.begins_with("woord0")), ["weg", "zin1", "zin2", "zin3"], "de zinnen zijn te tikken, zonder nog een knop")
	gelijk(b.stand()["kop"], "Welke zin las je? Tik erop.", "want het las al")
	b.ronde.tik_zin(2)
	gelijk(_uit, [{"keuze": 2, "hoe": "getikt"}], "gekozen")
	ruim_op()

func test_zonder_oor_is_alles_te_tikken() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	gelijk(_lees(h, DRIE).get("fase"), "tikken", "fase")
	ruim_op()

## Laadt het oor nog, dan wacht de ronde even. Duurt dat, dan mag de zin getikt, zonder knop, tot het oor er is.
func test_het_oor_slaapt_nog() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _lees(h, DRIE)
	gelijk(b.get("fase"), "slaapt", "de ronde wacht")
	waar(str(b.stand()["kop"]).contains("wakker"), "kop: %s" % b.stand()["kop"])
	Brug.ontvang('{"soort":"voortgang","binnen":30,"totaal":40}')
	gelijk(b.ronde._meter.vol, 0.75, "de meter loopt vol")
	b.ronde._process(LeesRonde.SLAAPT_S - 0.1)
	gelijk(b.get("fase"), "slaapt", "nog even")
	b.ronde._process(0.2)
	await beelden(3)
	gelijk([b.get("fase"), b.stand()["waarom"], b.ronde._meter.visible, h.stand()["knoppen"].has("hoorniet")], ["tikken", "slaapt", true, false], "niemand wacht langer")
	past(h, "het oor slaapt")
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk([b.get("fase"), Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "en dan meteen voorlezen")
	ruim_op()

func test_op_het_oor_wacht_je_een_keer() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _lees(h, DRIE)
	b.ronde._process(LeesRonde.SLAAPT_S + 0.1)
	b.ronde.tik_zin(1)
	gelijk(_uit, [{"keuze": 1, "hoe": "getikt"}], "getikt")
	b = _lees(h, EEN)
	gelijk(b.get("fase"), "tikken", "de volgende zin wacht niet weer")
	b.klaar.emit({})
	Brug.ontvang('{"soort":"geladen","draden":4}')
	b = _lees(h, EEN)
	gelijk(b.get("fase"), "luistert", "en als het oor er is gaat het weer met voorlezen")
	ruim_op()

func test_zonder_geduld_niet_wachten() -> void:
	tikken_mag = true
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
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _lees(h, DRIE)
	Brug.ontvang('{"soort":"oorfout","fout":"Error: geen net"}')
	gelijk(b.get("fase"), "tikken", "wachten heeft geen zin meer")
	ruim_op()

func test_microfoon_mag_niet() -> void:
	tikken_mag = true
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

func test_de_browser_vraagt_en_niemand_antwoordt() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _lees(h, DRIE)
	var nr: int = Brug.verstuurd[-1]["nr"]
	Brug.ontvang(JSON.stringify({"soort": "microfoon", "nr": nr, "stand": "vraagt"}))
	waar(str(b.stand()["tekst"]).contains("toestaan"), "het maatje legt het uit: %s" % b.stand()["tekst"])
	b.ronde._process(LeesRonde.VRAAGT_S - 1.0)
	gelijk(b.get("fase"), "luistert", "even de tijd")
	b.ronde._process(1.1)
	gelijk([b.get("fase"), b.stand()["waarom"], Oor.reden, bool(Staat.instelling("liever_tikken", false))], ["tikken", "doof", "microfoon", false], "dan gaat het verhaal door")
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
	tikken_mag = true
	var h := await hoofd()
	var b := _lees(h, EEN)
	b.call("_begin_luisteren")
	b.get("ronde")._process(LeesRonde.OPEN_KNOP + 0.1)
	gelijk([b.get("fase"), Oor.bezig()], ["klaar", false], "vanzelf lukt het niet: dan de knop, misschien wil de browser een tik")
	b.ronde._tik_lees()
	b.get("ronde")._process(LeesRonde.OPEN_KNOP + 0.1)
	gelijk(b.get("fase"), "luistert", "na een tik wachten we langer")
	b.get("ronde")._process(LeesRonde.OPEN_S)
	gelijk([b.get("fase"), Oor.nu], ["tikken", "geen"], "dan doet hij het niet")
	b.klaar.emit({})
	gelijk(_lees(h, EEN).get("fase"), "tikken", "en de volgende zin wacht daar niet nog eens op")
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

## Het oor wacht even met het laatste woord (VAST_S in oor/beurt.js). Zolang ziet het kind een gele laadbalk: gehoord, het wordt nog goedgekeurd.
func test_het_laatste_woord_is_eerst_geel() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, ["Kom maar bij de grote boot."]))
	oor_zegt("tussen", [[true, true, true, false, false, false]])
	gelijk(r.stand()["komt"], [[false, false, false, false, false, false]], "er wordt nog niets gekeurd")
	oor_zegt("tussen", [[true, true, true, false, false, false]], -1, "", [{"komt": [false, false, false, true, false, true]}])
	gelijk(r.stand()["komt"], [[false, false, false, true, true, true]], "het laatste woord is gehoord: geel, met wat er dan vanzelf bij kleurt")
	gelijk(r.stand()["raak"], [[true, true, true, false, false, false]], "blauw is het nog niet")
	r._process(1.0)
	gelijk(_gevraagd("klaar"), 0, "en de zin is er niet eerder door uit")
	oor_zegt("tussen", [[true, true, true, false, false, true]])
	gelijk([r.stand()["raak"], r.stand()["komt"]], [[[true, true, true, true, true, true]], [[false, false, false, false, false, false]]], "goedgekeurd: blauw")
	ruim_op()

func test_geel_dat_niet_blijft_staan_gaat_stil_weg() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, false, false]], -1, "", [{"komt": [false, false, false, false, true]}])
	gelijk(r.stand()["komt"], [[false, false, false, true, true]], "geel")
	oor_zegt("tussen", [[true, true, true, false, false]])
	gelijk([r.stand()["raak"], r.stand()["komt"]], [[[true, true, true, false, false]], [[false, false, false, false, false]]], "het oor hoorde het toch niet: het woord is weer gewoon")
	oor_zegt("tussen", [[true, true, true, false, false]], -1, "", [{"komt": [false, false, false, true, false]}])
	gelijk(r.stand()["komt"], [[false, false, false, false, false]], "alleen het laatste woord: een woord middenin kleurt toch al snel")
	oor_zegt("tussen", [[true, true, true, false, false]], -1, "", [{"komt": [false, false, false, false, true]}])
	r.pauze()
	gelijk(r.stand()["komt"], [[false, false, false, false, false]], "het oor gaat dicht: er blijft geen geel staan")
	ruim_op()

func test_geel_alleen_bij_de_zin_die_je_leest() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, DRIE))
	oor_zegt("tussen", [[false, false, false, false, false], [false, false, false, false, false], [false, false]], -1, "", [{}, {}, {"komt": [false, true]}])
	gelijk(r.stand()["komt"][2], [false, false], "nog niets gekozen: dan ook geen geel")
	oor_zegt("tussen", [[false, false, false, false, false], [true, true, true, true, false], [false, false]], -1, "", [{}, {"komt": [false, false, false, false, true]}, {"komt": [false, true]}])
	gelijk(r.stand()["komt"], [[false, false, false, false, false], [false, false, false, false, true], [false, false]], "alleen de zin die voor ligt")
	ruim_op()

## Het oor verstond het laatste woord niet, maar het kind las wel door en is nu stil. De zin is dan dadelijk af; tot die tijd loopt de gele laadbalk.
func test_het_eind_gelezen_en_niet_verstaan_is_ook_geel() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, true, false]])
	r._process(0.3)
	gelijk(r.stand()["komt"], [[false, false, false, false, false]], "nog maar net stil")
	r._process(0.15)
	gelijk(r.stand()["komt"], [[false, false, false, false, true]], "stil na het doorlezen: het laatste woord wordt gekeurd")
	oor_zegt("tussen", [[true, true, true, true, false]])
	gelijk([r.stand()["komt"], r.stand()["raak"]], [[[false, false, false, false, true]], [[true, true, true, true, false]]], "het oor meldt zich weer, zonder nieuws: het geel knippert niet")
	r._process(1.2)
	gelijk(_gevraagd("klaar"), 0, "de zin is er niet eerder door uit")
	r._process(0.1)
	gelijk(_gevraagd("klaar"), 1, "na dezelfde stilte als altijd")
	oor_zegt("uitslag", [[true, true, true, true, false]])
	gelijk([_uit, r.stand()["raak"], r.stand()["komt"]], [[{"keuze": 0, "hoe": "gelezen"}], [[true, true, true, true, true]], [[false, false, false, false, false]]], "goedgekeurd: blauw")
	ruim_op()

func test_wie_nadenkt_krijgt_geen_geel() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": false}])
	r._process(1.5)
	gelijk(r.stand()["komt"], [[false, false, false, false, false]], "het kind is nog niet bij het laatste woord")
	oor_zegt("tussen", [[true, true, true, true, false]])
	r._process(0.5)
	gelijk(r.stand()["komt"], [[false, false, false, false, true]], "nu las het door")
	oor_zegt("tussen", [[true, true, true, true, false]], -1, "", [{"doorgelezen": false}])
	r._process(0.1)
	gelijk(r.stand()["komt"], [[false, false, false, false, false]], "het oor denkt er anders over: het geel gaat stil weg")
	ruim_op()

func test_geen_geel_als_er_meer_mist_dan_het_eind() -> void:
	var h := await hoofd()
	var r := _luister(_lees(h, ["Kom maar bij de grote boot op het stille water."]))
	oor_zegt("tussen", [[true, true, true, true, true, true, false, false, false, false]])
	r._process(1.0)
	gelijk(r.stand()["komt"][0].has(true), false, "vier woorden niet gehoord: dat is niet alleen het eind")
	r._process(0.8)
	gelijk(_gevraagd("klaar"), 1, "de zin gaat wel gewoon door")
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

## Wie leest en niet gehoord wordt, hoeft nergens te blijven hangen: na een tijdje is er de knop Klaar, en die telt.
func test_wie_lang_stil_is_krijgt_rust_en_de_knop_klaar() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _lees(h, DRIE)
	var r := _luister(b)
	r._process(8.5)
	gelijk(r.stand()["gloei"], [0, 0, 0], "het begin van elke zin gloeit")
	await beelden(2)
	waar(not h.stand()["knoppen"].has("klaar"), "nog geen Klaar")
	r._process(4.0)
	await beelden(2)
	gelijk(h.stand()["knoppen"].keys().filter(func(k: String) -> bool: return not k.begins_with("woord")), ["klaar", "weg"], "nu wel, en verder niets")
	r._process(8.0)
	waar(str(b.stand()["tekst"]).contains("Kies maar"), "kies maar: %s" % b.stand()["tekst"])
	oor_zegt("microfoon", [])                             # bij een andere ballon gaat het oor even opnieuw open
	for i in 3: r._process(6.0)                           # eerst leest het die ballon
	waar(str(b.stand()["tekst"]).contains("Klaar"), "en dan wijst het dier op de knop: %s" % b.stand()["tekst"])
	gelijk(b.get("fase"), "luistert", "het luisteren gaat door")
	for i in 2:
		r._tik_klaar()
		oor_zegt("uitslag", [[false], [false], [false]], -1, "knop")
		gelijk(b.get("pogingen"), i + 1, "het las, dus dat telt")
	gelijk(b.stand()["waarom"], "wijs", "na twee keer wijst het de zin aan")
	ruim_op()

## De microfoon deed het, en halverwege zet iemand hem op stil: het kind leest, tikt op Klaar, en dan gaat het meteen door met tikken.
func test_een_microfoon_die_stil_valt() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _lees(h, DRIE)
	var r := _luister(b)
	LeesRonde._hoort_iets = true
	for i in 7:
		r._process(2.0)
		Brug.ontvang(JSON.stringify({"soort": "tussen", "nr": Oor._nr, "sterkte": 0.0, "zinnen": [{"raak": [false]}, {"raak": [false]}, {"raak": [false]}]}))
	gelijk(b.get("fase"), "luistert", "stil zijn mag")
	r._tik_klaar()
	gelijk([Oor.nu, b.get("fase")], ["geen", "tikken"], "maar wie las en niet te horen is, wacht niet")
	LeesRonde._hoort_iets = false
	ruim_op()

## Een microfoon waar niets uit komt, zelfs geen ruis.
func test_een_dode_microfoon() -> void:
	tikken_mag = true
	var h := await hoofd()
	var r := _luister(_lees(h, EEN))
	LeesRonde._hoort_iets = false
	for i in 148:
		Brug.ontvang(JSON.stringify({"soort": "tussen", "nr": Oor._nr, "sterkte": 0.0, "zinnen": [{"raak": [false, false, false, false, false]}]}))
		if r.fase == "luistert": r._process(0.1)
	gelijk(r.fase, "luistert", "misschien slaapt hij nog")
	r._process(0.4)
	gelijk([r.fase, r.waarom], ["tikken", "doof"], "die doet het niet")
	Oor.nu = "klaar"
	r = _luister(_lees(h, EEN))
	oor_zegt("tussen", [[true, false, false, false, false]])
	waar(LeesRonde._hoort_iets, "een die ooit geluid gaf is niet dood")
	ruim_op()

func test_vanzelf_luisteren() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	oor_zegt("microfoon", [])
	b.klaar.emit({})
	Brug.ontvang('{"soort":"afgebroken"}')                 # en de microfoon ging intussen dicht
	b = _lees(h, DRIE)
	gelijk(b.get("fase"), "luistert", "zonder knop")
	b.klaar.emit({})
	b = h.leg_op("lezen", {"zinnen": DRIE, "vanzelf": false})
	gelijk(b.get("fase"), "klaar", "tenzij het verhaal dat niet wil")
	ruim_op()

## De schakelaar in "Voor grote mensen".
func test_liever_tikken_als_instelling() -> void:
	tikken_mag = true
	var h := await hoofd()
	Oor.met_pagina = func() -> bool: return true
	Staat.stel_in("liever_tikken", true)
	var b := _lees(h, DRIE)
	await beelden(3)
	gelijk([b.get("fase"), b.stand()["waarom"], h.stand()["knoppen"].has("hoorniet"), LeesRonde.gezegd], ["tikken", "", false, {}], "gewoon tikken, en niemand zegt er iets van")
	Staat.stel_in("liever_tikken", false)
	Oor.met_pagina = func() -> bool: return Brug.aan()
	ruim_op()

## Er kan niet geluisterd worden: het verhaal gaat door met tikken, het maatje zegt een keer waarom, en er is een knop om het nog eens te proberen.
func test_het_maatje_hoort_je_niet() -> void:
	tikken_mag = true
	var h := await hoofd()
	Oor.met_pagina = func() -> bool: return true
	Staat.stel_in("mic_gevraagd", true)
	var vraag := {"zinnen": DRIE, "vraag": "Waar gaan we heen?", "wie": "vos"}
	var b := h.leg_op("lezen", vraag)
	Oor.geef_op()
	gelijk([b.get("fase"), b.stand()["tekst"]], ["tikken", LeesRonde.VAST["hoorniet"][0][3]], "hij zegt het")
	await beelden(3)
	waar(h.stand()["knoppen"].has("hoorniet") and h.stand()["knoppen"].has("zin1"), "de knop, en de zinnen: %s" % [h.stand()["knoppen"].keys()])
	past(h, "ik hoor jou niet")
	b._process(20.0)
	gelijk(b.stand()["tekst"], "Waar gaan we heen?", "daarna staat de vraag er weer")
	b.klaar.emit({})
	b = h.leg_op("lezen", vraag)
	gelijk([b.get("fase"), b.stand()["tekst"]], ["tikken", "Waar gaan we heen?"], "en dat zegt hij niet elke zin")
	b.ronde._hoorniet.pressed.emit()
	await beelden(2)
	gelijk(h.stand()["blad"], "luister", "nog eens proberen")
	h.blad()._knop.pressed.emit()
	Brug.ontvang('{"soort":"mic","stand":"mag"}')
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase")], ["lezen", "slaapt"], "het mag: het oor wordt wakker")
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk([b.get("fase"), b.get("pogingen")], ["luistert", 0], "en het is meteen weer voorlezen")
	Oor.met_pagina = func() -> bool: return Brug.aan()
	ruim_op()

func _muis(k: LeesKaart, woord: int, neer: bool, i: int, r: LeesRonde) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = k.zin.position + k.zin.get_child(woord).position + Vector2(4, 8)
	r._op_kaart(e, i)

func test_een_woord_vasthouden_zegt_het_voor() -> void:
	var h := await hoofd()
	var b := _lees(h, ZONDER)
	await beelden(3)
	waar(b.vlakken().has("woord1_5"), "de woorden zijn te vinden")
	var r: LeesRonde = b.ronde
	oor_zegt("microfoon", [])
	Brug.ontvang('{"soort":"afgebroken"}')                 # het oor is even dicht
	_muis(r._kaarten[0], 4, true, 0, r)
	r._process(LeesRonde.HOUD_S + 0.1)
	_muis(r._kaarten[0], 4, false, 0, r)
	gelijk([Voorzeg.nu.woord, Voorzeg.nu.fase], ["zwoembos", "letters"], "het wordt gespeld")
	Voorzeg.nu.meteen()
	gelijk([Brug.verstuurd[-1]["soort"], Brug.verstuurd[-1]["tekst"]], ["zeg", "zwoembos"], "zonder opname zegt de telefoon het")
	gelijk([b.get("fase"), b.get("pogingen")], ["klaar", 0], "verder verandert er niets")
	Voorzeg.nu.free()
	_luister(b)
	_muis(r._kaarten[1], 1, true, 1, r)
	r._process(LeesRonde.HOUD_S + 0.1)
	_muis(r._kaarten[1], 1, false, 1, r)
	gelijk(Voorzeg.nu.woord, "zwoef", "ook tijdens het luisteren")
	gelijk([b.get("fase"), Oor.nu], ["luistert", "klaar"], "het oor hoort het voorzeggen niet")
	past(h, "hulp bij een woord")
	Voorzeg.nu.queue_free()
	await beelden(2)
	gelijk([Brug.verstuurd[-1]["soort"], b.get("fase"), b.get("pogingen")], ["luister", "luistert", 0], "en luistert daarna vanzelf verder")
	ruim_op()

## Een tik op een kaartje, naast de woorden, kiest niet: het wijst waar het lezen begint, en het maatje zegt het een keer.
func test_een_tik_op_een_kaartje_wil_gelezen_worden() -> void:
	var h := await hoofd()
	var b := h.leg_op("lezen", {"zinnen": DRIE, "vraag": "Waar gaan we heen?", "wie": "vos"})
	await beelden(3)
	var r := _luister(b)
	for neer: bool in [true, false]:                       # op de rand, naast de woorden
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = Vector2(3, 3)
		r._op_kaart(e, 1)
	gelijk([b.get("fase"), b.get("pogingen"), r.stand()["gloei"], Voorzeg.nu], ["luistert", 0, [-1, 0, -1], null], "er is niets gekozen; het begin gloeit")
	gelijk(b.stand()["tekst"], LeesRonde.VAST["leesmaar"][0][3], "en dat zegt hij")
	b._process(20.0)
	gelijk(b.stand()["tekst"], "Waar gaan we heen?", "de vraag staat er weer")
	r.wijs_aan(0)
	gelijk(b.stand()["tekst"], "Waar gaan we heen?", "een keer zeggen is genoeg")
	Brug.ontvang('{"soort":"afgebroken"}')
	gelijk(b.get("fase"), "klaar", "de app was even weg")
	r.wijs_aan(0)
	gelijk(b.get("fase"), "luistert", "dan is een tik op een kaartje ook de tik op Lees voor")
	ruim_op()

func test_met_je_vinger_langs_de_woorden() -> void:
	tikken_mag = true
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
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	var b := _lees(h, ZONDER)
	await beelden(3)
	var r: LeesRonde = b.ronde
	_muis(r._kaarten[0], 4, true, 0, r)
	r._process(LeesRonde.HOUD_S + 0.1)
	_muis(r._kaarten[0], 4, false, 0, r)
	gelijk(_uit, [], "vasthouden is om hulp vragen")
	gelijk(Voorzeg.nu.woord, "zwoembos", "en die komt")
	ruim_op()

## Klaar staat waar net Verder stond. Wie doortikt zonder iets te zeggen heeft niets geprobeerd: het dier zegt wat er te doen is, en het oor luistert door.
## Tikt het kind het nog eens, dan vindt het dat het gelezen heeft: dan hoorde het oor het gewoon niet.
func test_te_vroeg_klaar_is_geen_poging() -> void:
	tikken_mag = true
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
