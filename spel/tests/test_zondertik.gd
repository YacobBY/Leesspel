# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Spelen door te tikken is uit (eigenaar, 23 december 2026; Oor.tikken_mag). Er is geen enkele weg waarop een kind verder komt door een zin aan te tikken: het verhaal
## wacht tot het oor het doet. Vergevend blijft het: wie echt leest en niet verstaan wordt komt na twee keer verder, en merkt daar niets van.

const DRIE := ["We gaan naar het bos.", "Ik wil in de boot.", "Kom mee."]
const EEN := ["De eend zoekt een visje."]
const HOOR_NIET := "Ik hoor jou niet. Vraag een groot mens om hulp."

var _uit := []

func _pagina(ja: bool) -> void:
	Oor.met_pagina = func() -> bool: return ja or Brug.aan()
	Oor.mic_nee = ""

func _lees(h: Hoofd, zinnen: Array, erbij := {}) -> Scherm:
	_uit = []
	Staat.stel_in("mic_gevraagd", true)
	LeesRonde._hoort_iets = false
	var b := h.leg_op("lezen", {"zinnen": zinnen, "vraag": "Waar gaan we heen?", "wie": "vos"}.merged(erbij))
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return b

func _leeg() -> Array: return DRIE.map(func(z: String) -> Array: return Array(z.split(" ")).map(func(_w: String) -> bool: return false))

func _stuur(soort: String, wat := {}) -> void: Brug.ontvang(JSON.stringify({"soort": soort}.merged(wat)))

func _tik(k: LeesKaart, punt: Vector2, i: int, r: LeesRonde) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = punt
		r._op_kaart(e, i)

## Er staat nergens iets over tikken, en er is geen zin aan te tikken.
func _geen_tikken(h: Hoofd, wat: String) -> void:
	var s := h.stand()
	waar(not s["knoppen"].keys().any(func(k: String) -> bool: return k.begins_with("zin")), "%s: geen zin om op te tikken: %s" % [wat, s["knoppen"].keys()])
	var tekst := " ".join(h.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree()).map(func(l: Label) -> String: return l.text))
	waar(not tekst.contains("tik erop") and not tekst.contains("Tik erop") and not tekst.contains("tikken"), "%s: %s" % [wat, tekst])
	gelijk(s.get("fase", "") == "tikken", false, wat)

# ------------------------------------------------------------------ rij 1: de schakelaar

func test_een_groot_mens_kan_het_niet_aanzetten() -> void:
	var h := await hoofd()
	Staat.stel_in("liever_tikken", true)                 # uit een eerdere uitgave
	gelijk([Oor.liever_tikken(), _lees(h, DRIE).get("fase")], [false, "luistert"], "een oude instelling telt niet meer")
	h.blad().klaar.emit({})
	await beelden(2)
	var o := h.leg_op("ouder")
	await beelden(2)
	waar(o.find_child("liever_tikken", true, false) == null, "de schakelaar is weg")
	waar(not str(o.stand()["tekst"]).contains("tikken") and not str(o.stand()["tekst"]).contains("Als voorlezen niet kan"), "en het hele vak ook")
	o.call("_mic_opnieuw")
	o.klaar.emit({})
	await beelden(2)
	Oor.nu = "geen"
	waar(str(h.scherm.call("oor_tekst")).contains("oren"), "Komma op de titel zegt niets over tikken")
	gelijk(h.scherm.call("oor_tekst").contains("ik "), false, h.scherm.call("oor_tekst"))
	Staat.stel_in("liever_tikken", false)
	ruim_op()

## Een vers oor, zoals het spel het bij het begin maakt: een proef zet hem voor zichzelf steeds goed.
func test_standaard_staat_hij_uit() -> void:
	var o: Node = (load("res://kern/oor.gd") as GDScript).new()
	gelijk(o.get("tikken_mag"), false, "de schakelaar")
	o.call("_ready")
	gelijk(o.get("tikken_mag"), false, "ook als het spel begint, zonder iets in het adres")
	o.free()

func test_met_de_schakelaar_aan_werkt_het_als_vroeger() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "geen")
	var b := _lees(h, DRIE)
	gelijk(b.get("fase"), "tikken", "de code is er nog")
	b.ronde.tik_zin(1)
	gelijk(_uit, [{"keuze": 1, "hoe": "getikt"}], "en doet het")
	ruim_op()

# ------------------------------------------------------------------ rij 2: het oor laadt nog

func test_het_oor_laadt_en_het_kind_wacht() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	for geduld: bool in [true, false]:
		Oor.nu = "laadt"
		Oor.voortgang = 0.0
		var b := _lees(h, DRIE, {"geduld": geduld})
		gelijk([b.get("fase"), b.stand()["kop"]], ["slaapt", "Even wachten. Komma wordt wakker."], "wachten")
		_stuur("voortgang", {"binnen": 30, "totaal": 40})
		gelijk(b.ronde._meter.vol, 0.75, "de meter loopt")
		for i in 600: b.ronde._process(0.5)
		await beelden(2)
		gelijk(b.get("fase"), "slaapt", "ook na vijf minuten")
		waar(b.ronde._meter.is_visible_in_tree(), "de meter staat er nog")
		_geen_tikken(h, "het oor laadt")
		b.ronde.tik_zin(0)
		_tik(b.ronde._kaarten[0], Vector2(3, 3), 0, b.ronde)
		gelijk(_uit, [], "een tik doet niets")
		_stuur("geladen", {"draden": 4})
		gelijk([b.get("fase"), Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "is het oor er, dan begint het lezen vanzelf")
		b.klaar.emit({})
		await beelden(2)
	ruim_op()

# ------------------------------------------------------------------ rij 3: er kan niet geluisterd worden

## Het verhaal wacht op het wachtblad: geen knop om door te gaan, en ook niet vanzelf. Mag de microfoon weer, dan gaat het verder waar het was.
func test_zonder_microfoon_wacht_het_verhaal() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(600, 800)]:
		var h := await hoofd(maat)
		_pagina(true)
		var b := _lees(h, DRIE)
		Oor.geef_op("geweigerd")
		await beelden(3)
		var w := h.blad()
		gelijk([h.stand()["blad"], w.stand()["tekst"], b.ronde.fase], ["luister", HOOR_NIET, "wacht"], "Komma zegt het")
		gelijk(h.stand()["knoppen"].keys(), ["luister", "weg"], "nog eens proberen, of weglopen")
		waar(w._groot.is_visible_in_tree() and w._groot.text.contains("slotje") and w._groot.text.contains("Chrome"), "voor een groot mens staat er wat hij moet doen")
		waar(w._groot.get_global_rect().end.y <= h.size.y and w._knop.get_global_rect().end.y <= w._groot.position.y, "en dat past op %s: %s" % [maat, w._groot.get_global_rect()])
		past(h, "wachtblad op %s" % maat)
		_geen_tikken(h, "wachtblad")
		for i in 3000: w._process(0.1)
		gelijk([h.stand()["blad"], _uit], ["luister", []], "het gaat nooit vanzelf door")
		waar(Brug.verstuurd.any(func(m: Dictionary) -> bool: return m["soort"] == "mic" and m.get("zacht", false)), "maar het probeert het zelf steeds")
		_stuur("mic", {"stand": "mag"})
		_stuur("geladen", {"draden": 4})
		w._process(0.1)
		await beelden(3)
		gelijk([h.stand()["blad"], b.get("fase"), b.stand()["tekst"], b.get("pogingen")], ["lezen", "luistert", "Waar gaan we heen?", 0], "en zodra het mag leest het kind verder")
		_pagina(false)
		ruim_op()

func test_de_knop_probeert_het_opnieuw() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, DRIE)
	Oor.geef_op("geweigerd")
	await beelden(2)
	h.blad()._op_luister()
	gelijk([Brug.verstuurd[-1]["soort"], Brug.verstuurd[-1].get("zacht", false)], ["mic", false], "met een tik vraagt de browser het weer")
	_stuur("mic", {"stand": "nee", "waarom": "geweigerd"})
	await beelden(2)
	gelijk([h.stand()["blad"], h.blad().stand()["tekst"]], ["luister", HOOR_NIET], "nee: het blijft staan")
	h.blad()._op_luister()
	_stuur("mic", {"stand": "mag"})
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase")], ["lezen", "slaapt"], "ja: het oor wordt wakker")
	_stuur("geladen", {"draden": 4})
	gelijk(b.get("fase"), "luistert", "en luistert")
	_pagina(false)
	ruim_op()

## Bezet is geen nee: het oor staat er nog. Ook dan wacht het verhaal.
func test_een_microfoon_die_bezet_is() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, DRIE)
	_stuur("oorfout", {"nr": Oor._nr, "fout": "microfoon", "waarom": "NotReadableError: Could not start audio source"})
	await beelden(2)
	gelijk([h.stand()["blad"], b.ronde.waarom, Oor.nu], ["luister", "bezet", "klaar"], "wachten")
	h.blad()._process(1.0)
	gelijk(h.stand()["blad"], "luister", "dat het oor er is, is niet genoeg")
	for i in 70: h.blad()._process(0.1)
	gelijk(Brug.verstuurd[-1], {"zacht": true, "stil": false, "soort": "mic"}, "het probeert het zelf")
	_stuur("mic", {"stand": "mag"})
	h.blad()._process(0.1)
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase")], ["lezen", "luistert"], "vrij: verder")
	_pagina(false)
	ruim_op()

func test_het_oor_kan_niet_laden() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	_pagina(true)
	var b := _lees(h, DRIE)
	_stuur("oorfout", {"fout": "Error: geen net"})
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase"), Oor.nu], ["lezen", "slaapt", "laadt"], "eerst stil nog een keer")
	_stuur("oorfout", {"fout": "Error: geen net"})
	await beelden(2)
	gelijk(h.stand()["blad"], "luister", "wachten")
	for i in 70: h.blad()._process(0.1)
	gelijk([Oor.nu, Brug.verstuurd[-1]["soort"]], ["laadt", "laad"], "het probeert het weer, zonder iets aan de microfoon te vragen")
	_stuur("geladen", {"draden": 4})
	h.blad()._process(0.1)
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase")], ["lezen", "luistert"], "gelukt")
	_pagina(false)
	ruim_op()

## Gaat het oor midden in een zin stuk, dan wordt het opnieuw wakker, en leest het kind gewoon verder. Niemand hoeft er iets voor te doen.
func test_het_oor_gaat_stuk() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, DRIE)
	oor_zegt("microfoon", [])
	_stuur("oorfout", {"nr": Oor._nr, "fout": "gestopt"})
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase"), b.stand()["kop"]], ["lezen", "slaapt", "Even wachten. Komma wordt wakker."], "even wachten")
	_stuur("geladen", {"draden": 4})
	gelijk([b.get("fase"), b.get("pogingen")], ["luistert", 0], "en verder, zonder poging")
	_pagina(false)
	ruim_op()

## De browser wil een tik, en intussen zet een groot mens de microfoon aan bij het slotje: dan gaat het vanzelf.
func test_aangezet_terwijl_de_knop_er_staat() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, DRIE)
	_stuur("oorfout", {"nr": Oor._nr, "fout": "microfoon", "waarom": "NotAllowedError: needs a user gesture"})
	gelijk([b.get("fase"), b.stand()["kop"]], ["klaar", "Tik eerst op Lees voor."], "de knop")
	_stuur("mic", {"stand": "mag"})
	gelijk([b.get("fase"), Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "zonder tik")
	_pagina(false)
	ruim_op()

## Zegt de browser dat de microfoon geweigerd is, dan helpt een tik niet: meteen het wachtblad, ook als hij hier vroeger wel mocht.
func test_later_geweigerd_is_meteen_het_wachtblad() -> void:
	var h := await hoofd()
	_pagina(true)
	_lees(h, DRIE)
	_stuur("oorfout", {"nr": Oor._nr, "fout": "microfoon", "waarom": "NotAllowedError: Permission denied", "vast": true})
	await beelden(2)
	gelijk([h.stand()["blad"], h.blad().stand()["tekst"]], ["luister", HOOR_NIET], "zonder eerst een knop die niets kan doen")
	_pagina(false)
	ruim_op()

## Een telefoongesprek: het toestel dempt de microfoon. Het verhaal wacht tot er weer geluid uit komt, en springt niet heen en weer.
func test_het_toestel_dempt_de_microfoon() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, DRIE)
	oor_zegt("microfoon", [])
	_stuur("oorfout", {"nr": Oor._nr, "fout": "microfoon", "waarom": "stil"})
	await beelden(2)
	gelijk([h.stand()["blad"], Oor.mic_nee], ["luister", "stil"], "wachten")
	Brug.verstuurd.clear()
	for i in 300: h.blad()._process(0.1)
	gelijk(h.stand()["blad"], "luister", "en blijven wachten")
	waar(Brug.verstuurd.size() >= 4 and Brug.verstuurd.all(func(m: Dictionary) -> bool: return m["soort"] == "mic" and m["zacht"] and m["stil"]), "er moet weer geluid uit komen: %s" % [Brug.verstuurd])
	_stuur("mic", {"stand": "mag"})
	_stuur("geladen", {"draden": 4})
	h.blad()._process(0.1)
	await beelden(2)
	gelijk([h.stand()["blad"], b.get("fase"), b.get("pogingen")], ["lezen", "luistert", 0], "dan verder")
	_pagina(false)
	ruim_op()

## Niemand antwoordt op de vraag van de browser: het wachtblad, en zegt iemand later ja, dan gaat het verder.
func test_niemand_zegt_ja_of_nee() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, DRIE)
	_stuur("microfoon", {"nr": Oor._nr, "stand": "vraagt"})
	b.ronde._process(LeesRonde.VRAAGT_S + 0.1)
	await beelden(2)
	gelijk([h.stand()["blad"], b.ronde.fase, _uit], ["luister", "wacht", []], "wachten")
	_pagina(false)
	ruim_op()

## Weglopen kan altijd: met het kruisje en met de terugknop. Dan is ook het gesprek uit, en is er niets gelezen.
func test_weglopen_van_het_wachtblad() -> void:
	for knop: bool in [true, false]:
		var h := await hoofd()
		_pagina(true)
		_lees(h, DRIE)
		Oor.geef_op("geweigerd")
		await beelden(3)
		if knop: h.blad()._weg.pressed.emit()
		else: h.terug()
		await beelden(2)
		gelijk([_uit, h.stand()["blad"]], [[{"weg": true, "keuze": -1}], ""], "weg")
		_pagina(false)
		ruim_op()

func test_een_bord_wacht_ook() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := h.leg_op("leesding", {"soort": "bord", "regels": ["Vandaag is er feest.", "Neem je vlieger mee."]})
	await beelden(2)
	Oor.geef_op("geweigerd")
	await beelden(2)
	gelijk([h.stand()["blad"], b.ronde.fase], ["luister", "wacht"], "wachten")
	b.ronde.tik_zin(0)
	gelijk(b.ronde._regel_uit, 0, "geen regel met een tik")
	_pagina(false)
	ruim_op()

## Het eerste blad, voor het verhaal begint: `verder` en het vanzelf doorgaan zijn weg.
func test_de_eerste_vraag_gaat_niet_vanzelf_door() -> void:
	var h := await hoofd()
	_pagina(true)
	Staat.instellingen.erase("mic_gevraagd")
	var uit := []
	var b := h.leg_op("luister")
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	await beelden(2)
	gelijk(h.stand()["knoppen"].keys(), ["luister"], "een ding tegelijk")
	b._op_luister()
	_stuur("mic", {"stand": "vraagt"})
	b._process(b.ANTWOORD_S + 1.0)
	gelijk([b._verder.visible, b._weg.visible], [false, true], "weglopen mag")
	_stuur("mic", {"stand": "nee", "waarom": "geweigerd"})
	for i in 1200: b._process(0.1)
	gelijk([uit, b._verder.visible], [[], false], "het wacht")
	_stuur("mic", {"stand": "mag"})
	gelijk(uit, [{"hoort": true}], "tot het mag")
	_pagina(false)
	ruim_op()

## Uit een speelvorm weglopen vanaf het wachtblad is het hele spelletje uit.
func test_weglopen_in_een_spelletje() -> void:
	var h := await hoofd()
	_pagina(true)
	var s := SpelStrook.new()
	h.scherm.add_child(s)
	var weg := [0]
	s.weg.connect(func() -> void: weg[0] += 1)
	s.vraag(DRIE)
	Oor.geef_op("geweigerd")
	await beelden(3)
	gelijk(h.stand()["blad"], "luister", "wachten")
	h.terug()
	await beelden(2)
	gelijk(weg, [1], "net als het kruisje")
	_pagina(false)
	ruim_op()

# ------------------------------------------------------------------ rij 4: twee keer gelezen en niet verstaan

func _twee_keer(b: Scherm, eerst: Array, dan: Array) -> void:
	for wat: Array in [eerst, dan]:
		b.call("_begin_luisteren")
		oor_zegt("uitslag", wat)

func test_twee_keer_niet_verstaan_gaat_vanzelf_door() -> void:
	var bijna := _leeg()
	bijna[1][3] = true                                   # een woord van de tweede zin
	for g: Array in [[bijna, [], 1, "de zin die er het meest op leek"], [_leeg(), [true, false, false], 1, "niets gehoord: een zin die het kind nog niet koos"],
			[_leeg(), [true, true, false], 2, "... de eerste die nog kan"], [_leeg(), [], 0, "of gewoon de eerste"], [bijna, [false, true, false], 1, "wat er te horen was gaat voor"]]:
		var h := await hoofd()
		var b := _lees(h, DRIE, {"grijs": g[1]})
		var teksten := []
		_twee_keer(b, _leeg(), g[0])
		teksten.append(str(b.stand()["tekst"]))
		gelijk(_uit, [{"keuze": g[2], "hoe": "vanzelf"}], g[3])
		waar(not teksten[0].contains("ik er"), "het kind merkt er niets van: %s" % [teksten])
		_geen_tikken(h, g[3])
		ruim_op()

# ------------------------------------------------------------------ rij 5: de knop Klaar

## s seconden waarin het kind niets doet. Zegt het dier intussen iets anders, dan gaat het oor even opnieuw open.
func _tijd(b: Scherm, s: float) -> LeesRonde:
	for i in int(s * 10.0):
		if b.ronde.fase == "klaar": b.call("_begin_luisteren")
		if Oor.nu == "opent": oor_zegt("microfoon", [])
		b.ronde._process(0.1)
	return b.ronde

func test_klaar_zonder_stem_telt_niet() -> void:
	var h := await hoofd()
	var b := _lees(h, DRIE)
	var r := _tijd(b, 40.0)
	waar(r._klaar.visible, "de knop staat er")
	for i in 8:
		r._tik_klaar()
		oor_zegt("uitslag", _leeg(), -1, "knop")
		gelijk([_uit, b.get("pogingen")], [[], 0], "keer %d: wie niets las komt niet verder" % (i + 1))
		if i == 0: gelijk(b.stand()["tekst"], "Lees maar hardop. Ik luister naar jou.", "dat zegt Komma")
		if i < 4: gelijk([b.get("fase"), Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "en het oor luistert door")
		_tijd(b, 13.0)
	ruim_op()

## Een klap, of de vinger zelf op het glas, is geen stem. Ook niet als het vaak gebeurt. Het oor zegt er nog bijna een halve tel van dat er iemand praat.
func test_een_klap_is_geen_stem() -> void:
	for sterk: float in [0.4, 0.015]:                      # hard, of zo zacht dat alleen het oor het merkt
		var h := await hoofd()
		var b := _lees(h, DRIE)
		var r := _tijd(b, 13.0)
		for i in 12:
			_geluid(b, r, sterk, 4)
			r._tik_klaar()
			oor_zegt("uitslag", _leeg(), -1, "knop")
			gelijk([_uit, b.get("pogingen")], [[], 0], "klap %d, zo hard: %s" % [i + 1, sterk])
		ruim_op()

func _geluid(b: Scherm, r: LeesRonde, sterk: float, tienden: int) -> void:
	if b.ronde.fase == "klaar" or Oor.nu == "opent": _tijd(b, 0.2)
	r._ruis = 0.01
	for deel in 2 * tienden + 2:
		Oor.tussenstand.emit({"sterkte": sterk if deel == 0 else 0.0, "praat": deel < 2 * tienden, "zinnen": []})
		r._process(0.05)
	_tijd(b, 1.0)

## Fluisteren hoort alleen het oor, en in stukjes: gemeten op 2 % is een zin twee keer een halve tel.
func test_fluisteren_telt() -> void:
	var h := await hoofd()
	var b := _lees(h, EEN)
	var r := _tijd(b, 13.0)
	for i in 2: _geluid(b, r, 0.011, 5)
	r._tik_klaar()
	oor_zegt("uitslag", [[false, false, false, false, false]], -1, "knop")
	gelijk(b.get("pogingen"), 1, "er las iemand")
	ruim_op()

## Ook wie pas na een paar tellen op Klaar tikt, of heel zacht las: er was een stem, dus dat telt.
func test_klaar_na_een_stem_telt() -> void:
	for zacht: bool in [false, true]:
		var h := await hoofd()
		var b := _lees(h, EEN)
		for keer in 2:
			var r := _tijd(b, 30.0)
			for i in 6:
				if zacht: r._praat = true                # alleen het oor hoort hem
				else:
					r._ruis = 0.01
					Oor.tussenstand.emit({"sterkte": 0.4, "praat": false, "zinnen": []})
				r._process(0.1)
			r._praat = false
			_tijd(b, 6.0)                                # stil genoeg om een kuch te vergeten
			gelijk(b.get("pogingen"), keer, "te kort voor een zin: het oor luistert nog")
			r._tik_klaar()
			oor_zegt("uitslag", [[false, false, false, false, false]], -1, "knop")
			gelijk(b.get("pogingen"), keer + 1, "%s: er klonk een stem, dus dat telt" % ("zacht" if zacht else "gewoon"))
		gelijk(_uit, [{"keuze": 0, "hoe": "vanzelf"}], "en na twee keer gaat het door")
		ruim_op()

## Een microfoon waar precies niets uit komt: het verhaal wacht, en het spel kijkt of er weer geluid is.
func test_een_microfoon_op_stil() -> void:
	var h := await hoofd()
	_pagina(true)
	var b := _lees(h, EEN)
	b.call("_begin_luisteren")
	oor_zegt("microfoon", [])
	for i in 200:
		if b.ronde.fase != "luistert": break
		_stuur("tussen", {"nr": Oor._nr, "sterkte": 0.0, "zinnen": [{"raak": [false, false, false, false, false]}]})
		b.ronde._process(0.1)
	await beelden(2)
	gelijk([h.stand()["blad"], Oor.mic_nee], ["luister", "stil"], "wachten")
	for i in 70: h.blad()._process(0.1)
	gelijk(Brug.verstuurd.filter(func(m: Dictionary) -> bool: return m["soort"] == "mic")[-1].get("stil"), true, "het let op of er geluid komt")
	_pagina(false)
	ruim_op()

# ------------------------------------------------------------------ rij 6: teksten

func test_nergens_iets_over_tikken_op_een_zin() -> void:
	for kop: String in ["", "t_kop"]:
		var h := await hoofd()
		_lees(h, EEN if kop != "" else DRIE, {"kop": kop})
		oor_zegt("microfoon", [])
		await beelden(2)
		_geen_tikken(h, "lezen " + kop)
		ruim_op()
	var h := await hoofd(Vector2i(360, 780), "geen")
	var a := Aflevering.laad("aflevering1")
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "hond"}
	gelijk(a.waarde("hoe"), "lees", "een zin voor wie tikt komt niet meer in beeld")
	var l := Paneel.Lampje.new()
	gelijk([l.wat(), Oor.hoort_niet()], ["doof", true], "geen handje; een tik erop is het wachtblad")
	l.free()
	ruim_op()
