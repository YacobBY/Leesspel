# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De dieren praten in dierentaal: elk op zijn eigen manier, kort, en stil als het kind leest. Of het goed klinkt meet gereedschap/geluid/taalkeur.py,
## en of er echt niets te verstaan is gereedschap/stemmen/taaloor.py.

const GEVOELENS := ["neutraal", "blij", "sip", "schrik", "denkt", "lacht", "boos", "vraag"]

func _afl(speler := "vos") -> Aflevering:
	Geluid.demp(false)
	Staat.begin_opnieuw()
	Staat.verhaal = {"aflevering": "aflevering1", "speler": speler}
	return Paneel.aflevering()

func _duur() -> float:
	return Geluid.stem_duur()

func test_elk_dier_in_elk_gevoel() -> void:
	var a := _afl()
	var wie: Array = a.gegevens["figuren"].keys()
	for s: Dictionary in a.gegevens["spelers"]: wie.append("speler_" + s["id"])
	for f: Dictionary in a.gegevens["figuren"].values(): wie.append(f["dier"])
	for w: String in wie:
		for g: String in GEVOELENS:
			for woorden: int in [1, 5, 12]:
				waar(Geluid.dier(w, g, woorden) and Geluid.praat(), "%s %s %d" % [w, g, woorden])
				waar(_duur() > 0.25 and _duur() <= 2.15, "%s %s duurt %.2f s" % [w, g, _duur()])
	waar(not Geluid.dier("eenhoorn", "blij") and not Geluid.praat(), "wie er niet is zegt niets")
	Geluid.zwijg()

func test_elke_zin_uit_het_verhaal() -> void:
	var a := _afl("poes")
	waar(Geluid.stem("a1_dons_welkom_1"), "een zin van Oma Dons")
	gelijk(Geluid._zinnen["a1_dons_welkom_1"][0], "dons", "van wie")
	waar(Geluid._zinnen.size() > 700, "alle zinnen gevonden: %d" % Geluid._zinnen.size())
	for id: String in Geluid._zinnen:
		var z: Array = Geluid._zinnen[id]
		waar(z[0] == "speler" or a.gegevens["figuren"].has(z[0]), "%s is van %s" % [id, z[0]])
		if not Geluid.stem(id): fout(id + " klinkt niet")
	for g: Dictionary in a.gegevens["gesprekken"].values():
		for k: Dictionary in g["knopen"].values():
			for keus: Dictionary in k.get("kies", []): gelijk(Geluid._zinnen.get(keus["zin"][0], [""])[0], "speler", "wat het kind leest")
	gelijk(Geluid._zinnen["a1_lees_feestbord_1"][0], "speler", "een regel op een bord")
	gelijk(Geluid._zinnen["a1_lees_windlied_1"][0], "speler", "een regel van het lied")
	gelijk(Geluid._zinnen["a1_hint_begin_1"][0], "komma", "een hint")
	waar(not Geluid.stem("bestaat_niet") and not Geluid.stem(""), "onbekend: stil")
	Geluid.zwijg()

## Dezelfde zin klinkt elke keer hetzelfde, en de volgende van hetzelfde dier net anders. Een langere zin duurt langer.
func test_vast_en_toch_afwisselend() -> void:
	_afl()
	Geluid.stem("a1_dons_welkom_1")
	var een: Array = [Geluid._stem_vast.get_meta("pad"), Geluid._stem.pitch_scale]
	Geluid.stem("a1_roest_hallo_1")
	Geluid.stem("a1_dons_welkom_1")
	gelijk([Geluid._stem_vast.get_meta("pad"), Geluid._stem.pitch_scale], een, "dezelfde zin")
	var gehad := {}
	for i in 9:
		Geluid.dier("komma", "neutraal", 10)
		gehad[[Geluid._stem_vast.get_meta("pad"), Geluid._stem.pitch_scale]] = true
	gelijk(gehad.size(), 9, "negen keer Komma is negen keer iets anders")
	for w: String in ["komma", "dons", "beer", "speler_poes"]:
		var duur := []
		for woorden: int in [2, 6, 11]:
			var som := 0.0
			for i in 6: if Geluid.dier(w, "neutraal", woorden, i + 1): som += _duur()
			duur.append(som)
		waar(duur[0] < duur[1] and duur[1] < duur[2], "%s: een langere zin duurt langer %s" % [w, duur])
	Geluid.zwijg()

func test_het_kind_klinkt_als_zijn_dier() -> void:
	var paden := {}
	for s: String in ["hond", "poes", "konijn", "vos"]:
		_afl(s)
		waar(Geluid.dier("speler", "blij", 6, 1), s)
		paden[Geluid._stem_vast.get_meta("pad")] = s
	gelijk(paden.size(), 4, "vier dieren, vier geluiden")
	Geluid.dier("flap", "blij", 6, 1)
	waar(not paden.has(Geluid._stem_vast.get_meta("pad")), "Flap klinkt anders dan het hondje van het kind")
	Geluid.zwijg()

## Tikt het kind een zin aan, dan zegt zijn eigen dier hem: een vraag klinkt als een vraag. Ook bij een bord, en bij een zin die niet in het verhaal staat.
func test_een_getikte_zin() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 780), "geen")
	Oor.reden = "microfoon"
	_afl("hond")
	var klonk := []
	var hoor := func(id: String) -> void: klonk.append(id)
	Geluid.stem_klaar.connect(hoor)
	h.leg_op("gesprek", {"met": "dons", "kies": [{"id": "wie", "zin": ["a1_dons_vragen_k_wie", "Wie doet nou zoiets geks?"]}]}).ronde.tik_zin(0)
	gelijk(klonk, ["a1_dons_vragen_k_wie"], "de zin zelf")
	gelijk(Geluid._zinnen["a1_dons_vragen_k_wie"].slice(0, 2), ["speler", "vraag"], "van het kind, en het is een vraag")
	klonk.clear()
	var b := h.leg_op("leesding", {"soort": "bord", "titel": "", "regels": [["a1_lees_feestbord_1", "Vanavond is het grote feest!"], ["a1_lees_feestbord_3", "De wind doet de rest."]]})
	b.ronde.tik_zin(0)
	b.ronde.tik_zin(1)
	gelijk(klonk.back(), "a1_lees_feestbord_3", "bij een bord de regel die het kind het laatst aantikte")
	klonk.clear()
	h.leg_op("lezen", {"zinnen": ["De wind is weg!"], "ids": ["a1_titel"]}).ronde.tik_zin(0)
	gelijk(klonk, ["dier"], "de naam van het verhaal staat niet in het verhaal, en klinkt toch")
	Geluid.stem_klaar.disconnect(hoor)
	ruim_op()

func test_stil_als_het_kind_leest() -> void:
	_afl()
	waar(Geluid.dier("dons", "blij", 8), "Oma Dons praat")
	Geluid.demp(true)
	waar(not Geluid.praat(), "het oor luistert: ze houdt op")
	for i in 11: Geluid._stap(0.033)
	waar(Geluid.stil() and AudioServer.is_bus_mute(0), "en na 0,33 s is het echt stil")
	waar(not Geluid.dier("dons", "blij", 8) and not Geluid.stem("a1_dons_welkom_1") and not Geluid.stem("woord/wind"), "zolang het luistert zegt niemand iets")
	Geluid.demp(false)

func test_schakelaar_en_de_hulp_bij_een_woord() -> void:
	_afl()
	Geluid.stemmap = "res://verhaal/aflevering1/stemmen/"
	Geluid.zet_aan("dierengeluiden", false)
	waar(not Geluid.dier("komma") and not Geluid.stem("a1_dons_welkom_1"), "uit is uit")
	waar(Geluid.stem("woord/wind") and Geluid.praat(), "de hulp bij een woord blijft")
	Staat.instellingen.erase("dierengeluiden")
	Staat.stel_in("stemmen", false)
	waar(not Geluid.dier("komma"), "wie vroeger de stemmen uitzette houdt het stil")
	Staat.instellingen.erase("stemmen")
	waar(Geluid.dier("komma"), "anders staat het aan")
	waar(not Geluid.stem("woord/bestaatniet"), "geen opname van dat woord")
	Geluid.stemmap = "res://stemmen/"
	Geluid.zwijg()

## Elk woord dat het kind leest heeft hulp, op een paar na die niet goed te verstaan waren.
func test_de_losse_woorden_zijn_er_nog() -> void:
	var a := _afl()
	var mist := {}
	var alle := {}
	for g: Dictionary in a.gegevens["gesprekken"].values():
		for k: Dictionary in g["knopen"].values():
			for keus: Dictionary in k.get("kies", []):
				for w: String in str(keus["zin"][1]).split(" "):
					if Voorzeg.kaal(w) == "": continue
					alle[Voorzeg.kaal(w)] = true
					if not ResourceLoader.exists("res://verhaal/aflevering1/stemmen/woord/%s.ogg" % Voorzeg.kaal(w)): mist[Voorzeg.kaal(w)] = true
	waar(alle.size() > 150 and mist.size() <= alle.size() / 20, "%d van de %d woorden zonder opname: %s" % [mist.size(), alle.size(), mist.keys()])
