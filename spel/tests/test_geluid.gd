# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Of het goed KLINKT meet gereedschap/geluid/keur.py; hier gaat het om wat er wanneer klinkt.

func _rust() -> void:
	Geluid.demp(false)
	Geluid.muziek("vanzelf")
	Geluid.zwijg()
	await beelden(1)
	Geluid.sfeer("")
	for b: Node in [Geluid._muziek, Geluid._sfeer]:
		b.wil = ""
		b.stap(9.0, 0.0, 1.0, 1.0)
	for p: AudioStreamPlayer in Geluid._spelers: p.stop()

func test_alles_uit_de_lijst_bestaat() -> void:
	var n := 0
	for naam: String in Geluid._lijst["geluiden"]:
		var keer := int(Geluid._lijst["geluiden"][naam][1])
		for i in keer:
			waar(ResourceLoader.exists("res://geluid/%s%s.ogg" % [naam, "" if keer == 1 else "_%d" % (i + 1)]), naam)
			n += 1
	waar(n >= 60, "zestig geluiden of meer")
	for b: Node in [Geluid._muziek, Geluid._sfeer]:
		for naam: String in b.gegevens:
			for d: String in b.gegevens[naam]["delen"]:
				var s := load(b.gegevens[naam]["pad"] % d) as AudioStream
				waar(s != null and s.get_length() > b.gegevens[naam]["duur"] + 0.5, "%s %s klinkt na de ronde nog uit" % [naam, d])
	var eerst: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/lijst.json"))      # een pakket (geluid_afl2.json) mag er muziek bij leggen
	gelijk(eerst["muziek"].keys(), ["titel", "feest"], "in het eerste pakket is er alleen muziek voor de titel en het slotfeest")

func test_tabellen_kloppen() -> void:
	for naam: String in Geluid.OOK: waar(Geluid.bestaat(naam), "OOK " + naam)
	var eigen := 0
	for id: String in Geluid._lijst["plekken"]:
		var p: Dictionary = Geluid._lijst["plekken"][id]
		waar(Geluid.bestaat("stap_" + p["grond"]), "grond bij " + id)
		for k: String in ["sfeer", "windstil"]: if p.has(k): waar(Geluid._sfeer.gegevens.has(p[k]), "%s: laag %s" % [id, p[k]])
		for naam: String in p["los"] + p.get("los_stil", []) + ([p["eigen"]] if p.has("eigen") else []):
			waar(Geluid._lijst["geluiden"].has(naam), "%s: geluid %s" % [id, naam])
			waar(Geluid._soort(naam) != "deun", "%s: geen deuntje op een plek" % id)
		eigen += int(p.has("eigen"))
	waar(eigen >= 3 and eigen <= 5, "drie tot vijf plekken hebben iets eigens")

## Een rondje langs alle plekken: elk geluid en elke sfeer die ze vragen bestaat (of heeft een andere naam in OOK).
func test_wat_de_plekken_vragen() -> void:
	for id: String in Platen.plekken():
		var p := Platen.plek(id)
		waar(Geluid._lijst["plekken"].has(id), "plek %s staat in gereedschap/geluid/plekken.py" % id)
		waar(str(p.get("geluid", "")) != "", "plek %s vraagt een sfeer" % id)
		for g: Dictionary in p.get("grapjes", []):
			var vraagt := [g.get("geluid", "")]
			for stap in g.get("doet", []): if stap is Dictionary: vraagt.append(stap.get("geluid", ""))
			for naam in vraagt: waar(str(naam) == "" or Geluid.bestaat(str(naam)), "plek %s vraagt geluid '%s'" % [id, naam])

func test_plek_heeft_haar_eigen_laag_en_geen_muziek() -> void:
	await _rust()
	Staat.begin_opnieuw()
	for id: String in Platen.plekken():
		Staat.plek = id
		Geluid.sfeer(str(Platen.plek(id)["geluid"]))
		Geluid.sfeer("")                       # de vorige plek ruimt zich in hetzelfde beeld op: de nieuwe blijft
		var p: Dictionary = Geluid._plek(id)
		gelijk(Geluid._bij_plek(), [p.get("windstil", p["sfeer"]), ""], id + ": de laag, en geen muziek")
		Staat.zet(Geluid.WIND)
		gelijk(Geluid._bij_plek()[0], p["sfeer"], id + ": met wind")
		Staat.zet(Geluid.WIND, false)
	Staat.plek = "post"
	Geluid.sfeer("zee")
	gelijk(Geluid._bij_plek()[0], "zee", "een scherm mag ook zelf iets vragen")
	Geluid.sfeer("wind")
	gelijk(Geluid._bij_plek()[0], "weide", "de wind slaapt nog")
	await beelden(2)
	gelijk(Geluid._sfeer.wat, "weide", "en die klinkt")
	Geluid.muziek("feest")
	gelijk(Geluid._bij_plek()[1], "feest", "het slotfeest")
	Geluid.muziek("vanzelf")
	Geluid.sfeer("")
	await beelden(1)
	gelijk(Geluid._sfeer.wil, "", "weg van de plek")
	Staat.plek = ""
	Staat.begin_opnieuw()
	await _rust()

func test_schakelaars() -> void:
	await _rust()
	Staat.plek = "vijver"
	Geluid.sfeer("water")
	Geluid.muziek("feest")
	gelijk(Geluid._bij_plek(), ["water", "feest"], "alles staat aan")
	Geluid.zet_aan("achtergrond", false)
	gelijk(Geluid._bij_plek(), ["", "feest"], "zonder achtergrondgeluid")
	Geluid.zet_aan("muziek", false)
	gelijk(Geluid._bij_plek(), ["", ""], "zonder muziek")
	Geluid.wijsje(4)
	waar(Geluid._rij.is_empty(), "dan ook geen wijsje")
	Geluid.zet_aan("dierengeluiden", false)
	waar(not Geluid.dier("komma"), "zonder dierengeluiden")
	Geluid.zet_aan("dierengeluiden", true)
	waar(Geluid.dier("komma"), "met dierengeluiden")
	Geluid.zet_aan("dierengeluiden", false)
	waar(not Geluid.praat(), "uitzetten stopt het dier meteen")
	for q: String in ["dierengeluiden", "achtergrond", "muziek"]:
		Geluid.zet_aan(q, true)
		waar(Geluid.staat_aan(q), q)
		Staat.instellingen.erase(q)
	Geluid.muziek("vanzelf")
	Staat.plek = ""
	await _rust()

## Van vol naar helemaal stil in 0,3 s, zonder sprong; de pagina wacht iets langer; daarna in een seconde terug.
func test_stil_als_het_oor_luistert() -> void:
	await _rust()
	Geluid.set_process(false)
	Staat.plek = "bosrand"
	Geluid.sfeer("bos")
	for i in 20: Geluid._stap(0.1)
	Geluid.speel("plons")
	Geluid.dier("dons", "blij", 10)
	waar(not Geluid.stil() and Geluid._sfeer.luid > 0.3, "er klinkt iets")
	var klok: float = Geluid._sfeer.klok
	Geluid.demp(true)
	waar(not Geluid.praat(), "wie op de stem wacht mag door")
	var vorige := 1.0
	for i in 9:
		Geluid._stap(0.033)
		waar(vorige - Geluid._hoofd < 0.12 and Geluid._hoofd < vorige, "zacht weg, stap %d" % i)
		vorige = Geluid._hoofd
	Geluid._stap(0.033)
	gelijk(Geluid._hoofd, 0.0, "dicht")
	waar(Geluid.stil() and AudioServer.is_bus_mute(0), "na 0,33 s is alles stil")
	waar(Geluid.STIL_MS >= Geluid.ZAKT * 1000.0 + 100.0, "en de pagina wacht iets langer dan dat")
	waar(FileAccess.get_file_as_string("res://web/brug.js").contains("const STIL_MS = %d;" % Geluid.STIL_MS), "brug.js wacht even lang")
	Geluid.speel("goed")
	Geluid.wijsje(4)
	Geluid.stap("hout")
	waar(not Geluid.dier("dons") and Geluid.stil(), "geen knop, geen dier, geen wijsje")
	for i in 100: Geluid._stap(1.0)
	waar(Geluid.stil(), "hoe lang het ook duurt")
	Geluid.speel("goed")
	Geluid.demp(false)
	waar(Geluid._spelers.any(func(p: AudioStreamPlayer) -> bool: return p.playing), "wat net gevraagd werd klinkt vlak erna")
	waar(not AudioServer.is_bus_mute(0) and AudioServer.get_bus_volume_db(0) == 0.0, "de kraan is open")
	Geluid._stap(0.2)
	waar(Geluid._sfeer.luid > 0.0 and Geluid._sfeer.luid < 0.3, "de laag begint zacht")
	waar(absf(Geluid._sfeer.klok - klok) < 0.8, "en gaat verder waar hij was")
	for i in 9: Geluid._stap(0.1)
	waar(Geluid._sfeer.luid > 0.95 or Geluid._deun_tot > Time.get_ticks_msec(), "na een seconde is hij terug")
	Geluid.set_process(true)
	Staat.plek = ""
	await _rust()

## Een uur op elke plek: losse geluidjes met rust ertussen, het eigen geluid zelden, nooit twee dingen vlak na elkaar.
func test_losse_geluidjes_met_rust() -> void:
	await _rust()
	Geluid.set_process(false)
	for id: String in Geluid._lijst["plekken"]:
		Staat.plek = id
		if Platen.plek(id).is_empty(): continue
		Geluid.sfeer(str(Platen.plek(id)["geluid"]))
		Geluid._los_plek = ""
		var keren: Array[float] = []
		var eigen := 0
		for i in 7200:
			Geluid._laatst_ms = -10000
			var was_eigen: float = Geluid._eigen_over
			Geluid._stap(0.5)
			if Geluid._laatst_ms >= 0: keren.append(i * 0.5)
			if Geluid._eigen_over > was_eigen and was_eigen != INF and keren.size() > 1: eigen += 1
		var kortst := INF
		for i in range(1, keren.size()): kortst = minf(kortst, keren[i] - keren[i - 1])
		waar(keren.size() > 80 and keren.size() < 230 and keren[0] >= 7.0, "%s: %d geluidjes in een uur, het eerste na %.0f s" % [id, keren.size(), keren[0]])
		waar(kortst >= 4.0, "%s: minstens vier tellen rust (%.1f)" % [id, kortst])
		waar((eigen > 15 and eigen < 40) if Geluid._plek(id).has("eigen") else eigen == 0, "%s: iets eigens %d keer" % [id, eigen])
	Geluid.set_process(true)
	Staat.plek = ""
	await _rust()

## Een half uur muziek in een oogwenk: nooit twee keer hetzelfde deel, altijd een ademhaling, en elke ronde begint op tijd.
func test_muziek_wisselt_en_rust() -> void:
	await _rust()
	var b: Node = Geluid._muziek
	for naam: String in b.gegevens:
		b.wil = naam
		b._wissel()
		var rij: Array[String] = []
		var stil := 0.0
		for i in 7200:
			var was: String = b.deel
			var klok: float = b.klok
			b.stap(0.25, 1.0, 1.0, 1.0)
			if b.klok < klok: rij.append(was)
			if b.deel == "": stil += 0.25
		for i in range(1, rij.size()): if rij[i] == rij[i - 1]: fout("%s: %s twee keer achter elkaar" % [naam, rij[i]])
		waar(rij.has("") and stil < 900.0 and stil > 200.0, "%s rust af en toe (%d s van 1800)" % [naam, stil])
		for d: String in b.gegevens[naam]["delen"]: waar(rij.has(d), "%s speelt ook deel %s" % [naam, d])
	await _rust()

func test_variaties_en_onbekend() -> void:
	await _rust()
	var vorige := ""
	for i in 12:
		var s: AudioStream = Geluid._geluid("stap_gras")
		waar(s.resource_path != vorige, "niet twee keer dezelfde stap")
		vorige = s.resource_path
	Geluid.speel("bestaat_niet")
	waar(Geluid.mist.has("bestaat_niet"), "wat ontbreekt staat in mist")
	waar(not Geluid.stem("bestaat_niet"), "geen stem")
	Geluid.sfeer("bestaat_ook_niet")
	waar(Geluid.mist.has("bestaat_ook_niet"), "ook een onbekende sfeer")
	await _rust()

func test_wie_wacht_mag_door_en_wijsje() -> void:
	await _rust()
	var af := []
	var hoor := func(id: String) -> void: af.append(id)
	Geluid.stem_klaar.connect(hoor)
	Geluid.stemmap = "res://verhaal/aflevering1/stemmen/"
	waar(Geluid.stem("woord/wind") and Geluid.praat(), "een los woord")
	waar(Geluid.stem_duur() > 0.2 and Geluid.stem_duur() < 2.0, "duurt %.2f s" % Geluid.stem_duur())
	Geluid.dier("komma")
	gelijk(af, ["woord/wind"], "wie op de vorige wachtte mag door")
	Geluid.zwijg()
	gelijk(af, ["woord/wind", "dier"], "en bij zwijgen ook")
	Geluid.wijsje(7, "bos")
	gelijk(Geluid._rij.size(), 4, "vier noten, hoe lang de zin ook was")
	gelijk(Geluid._rij[3][2], 1.0, "eindigt op de grondtoon")
	Geluid.demp(true)
	waar(Geluid._rij.is_empty(), "stil als het oor luistert")
	Geluid.demp(false)
	Geluid.stem_klaar.disconnect(hoor)
	Geluid.stemmap = "res://stemmen/"
	await _rust()

## Wat een dier zegt te horen klinkt ook echt: de zin staat in dat verhaal, en het geluid is er.
func test_wat_je_moet_horen_klinkt() -> void:
	for id: String in Geluid.HOOR:
		var tekst := FileAccess.get_file_as_string("res://verhaal/aflevering%s/aflevering.json" % id[1])
		waar(tekst.contains('"%s"' % id), "die zin is er: " + id)
		waar(Geluid.bestaat(Geluid.HOOR[id][0]), "dat geluid is er: %s" % [Geluid.HOOR[id]])
	Geluid._laatst_ms = 0
	Geluid.stem("a3_ding_kas_tent_snurkt_kijk_1")
	waar(Geluid._laatst_ms > 0, "er snurkt iemand, en dat hoor je")
	Geluid._laatst_ms = 0
	Geluid.stem("a3_draak_sst_1")
	gelijk(Geluid._laatst_ms, 0, "bij een andere zin niet")
	Geluid.zwijg()
