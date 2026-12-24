# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Titel, je dier kiezen, het slotfeest en het blad voor grote mensen.

const Ouder := preload("res://schermen/ouder/ouder.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 780), Vector2i(360, 640), Vector2i(360, 840)]

func _tik(h: Hoofd, naam: String) -> void:
	var b := (h.blad() if h.blad() != null else h.scherm).find_child(naam, true, false) as Button
	waar(b != null, "knop " + naam)
	if b != null: b.pressed.emit()

func _spelers() -> Array:
	return Aflevering.laad("aflevering1").gegevens["spelers"]

func _loopt() -> void:
	Staat.plek = "molen"
	Staat.zet("begin_klaar")
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "vos", "zaad": 1}

func test_eerste_keer() -> void:
	Staat.boek = {}
	var h := await hoofd()
	var k: Dictionary = h.stand()["knoppen"]
	waar(k.has("speel") and k.has("ouder") and not k.has("verder") and not k.has("feest"), "knoppen: %s" % [k.keys()])
	waar(h.stand()["waait"], "het waait")
	ruim_op()

func test_met_een_verhaal_dat_loopt() -> void:
	var h := await hoofd()
	_loopt()
	await h.ga("titel")
	await beelden(3)
	waar(h.stand()["knoppen"].has("verder") and not h.stand()["knoppen"].has("speel"), "verder spelen")
	gelijk([h.stand()["waait"], h.stand()["held"]], [false, "vos@speler"], "geen wind, en je eigen dier")
	_tik(h, "opnieuw")
	await beelden(2)
	gelijk(Staat.plek, "molen", "eerst vragen")
	waar(h.stand()["knoppen"].has("ja") and h.stand()["knoppen"].has("nee"), "ja en nee")
	h.terug()
	await beelden(2)
	waar(not h.stand()["knoppen"].has("ja") and h.naam == "titel", "terugknop sluit het vraagje")
	_tik(h, "opnieuw")
	await beelden(2)
	_tik(h, "nee")
	_tik(h, "nee_ja")                                # niet bewaren: twee keer tikken (bewaren staat in test_spellen.gd)
	await beelden(3)
	gelijk([Staat.plek, h.stand()["blad"]], ["", "kiesdier"], "opnieuw begonnen")
	h.stop_verhaal()
	ruim_op()

func test_alles_past_en_is_groot_genoeg() -> void:
	for maat in MATEN:
		var h := await hoofd(maat)
		_loopt()
		Staat.boek = {"klaar": {"aflevering1": {"keer": 1, "lintjes": 18, "speler": "vos", "dader": "bol"}}, "hulpwoorden": {"zwengel": 1}}
		await h.ga("titel")
		await beelden(4)
		_groot(h, "titel %s" % maat, ["verder", "opnieuw", "ouder", "foto", "mijn_dier"])
		_tik(h, "opnieuw")
		await beelden(4)
		_groot(h, "vraagje %s" % maat, ["ja", "nee"])
		h.terug()
		var b := h.leg_op("kiesdier", {"spelers": _spelers()})
		await beelden(4)
		_groot(h, "kiesdier %s" % maat, ["dier_hond", "dier_poes", "dier_konijn", "dier_vos"])
		b.klaar.emit({})
		await h.ga("einde", {"lintjes": 18, "dader": "knol", "speler": "hond"})
		await beelden(4)
		_groot(h, "einde %s" % maat, ["nogeens", "rond", "titel"])
		await h.ga("einde", {"lintjes": 18, "dader": "knol", "speler": "hond", "nogeens": true})
		await beelden(4)
		_groot(h, "van de titel %s" % maat, ["titel"])
		waar(not h.stand()["knoppen"].has("nogeens"), "terugkijken wist geen lopend verhaal")
		h.leg_op("ouder", {})
		await beelden(4)
		waar(h.stand()["knoppen"].has("dicht"), "ouder dicht")
		Staat.boek = {}
		ruim_op()

func _groot(h: Hoofd, wat: String, namen: Array) -> void:
	past(h, wat)
	var s := h.stand()["knoppen"] as Dictionary
	for n: String in namen:
		waar(s.has(n) and s[n][2] >= 44.0 and s[n][3] >= 44.0, "%s: %s is er en is groot genoeg: %s" % [wat, n, s.get(n)])
	for a: String in namen:
		for c: String in namen:
			if a < c and s.has(a) and s.has(c): waar(not Rect2(s[a][0], s[a][1], s[a][2], s[a][3]).intersects(Rect2(s[c][0], s[c][1], s[c][2], s[c][3])), "%s: %s en %s los van elkaar" % [wat, a, c])

func test_dier_kiezen() -> void:
	var h := await hoofd()
	var kreeg := []
	var b := h.leg_op("kiesdier", {"spelers": _spelers()})
	b.klaar.connect(func(u: Dictionary) -> void: kreeg.append(u))
	await beelden(2)
	_tik(h, "dier_konijn")
	await beelden(2)
	gelijk(kreeg, [{"speler": "konijn"}], "een keer gemeld")
	ruim_op()

## Een punt van dit vlak waar niets voor staat, het liefst het midden: de eenden zwemmen heen en weer, soms half achter een dier.
func _bloot(v: Dictionary, id: String) -> Vector2:
	var voor: Array = v.keys().slice(v.keys().find(id) + 1)
	for f: Vector2 in [Vector2(0.5, 0.5), Vector2(0.15, 0.5), Vector2(0.85, 0.5), Vector2(0.5, 0.15), Vector2(0.5, 0.85), Vector2(0.15, 0.15), Vector2(0.85, 0.15)]:
		var p: Vector2 = v[id].position + v[id].size * f
		if voor.all(func(k: String) -> bool: return not v[k].has_point(p)): return p
	return v[id].get_center()

func test_op_het_dal_tikken() -> void:
	var h := await hoofd()
	await beelden(4)
	var eend: Dictionary = h.scherm.get("_dal")._dingen["eend2"]      # hij zwemt heen en weer, soms half achter Komma: nu ligt hij in het midden
	eend["s"].position.x = eend["px"].x
	var v := h.scherm.vlakken()
	for id: String in ["molen", "schaap1", "schaap3", "toren", "held", "komma", "vlieger", "boot1", "eend2"]:
		waar(v.has(id), id + " is er")
		if v.has(id) and id not in ["boot1"]: gelijk(h.scherm.get("_dal").tik(_bloot(h.scherm.vlakken(), id)), id, "tik op " + id)
	gelijk(h.scherm.get("_dal").tik(Vector2(4, h.size.y - 4.0)), "", "gras")
	ruim_op()

func test_het_einde_rondt_af() -> void:
	var h := await hoofd()
	Staat.boek = {}
	_loopt()
	Staat.zet("lot:dader", "dommel")
	for p: String in ["markt", "post"]: Staat.zet("lint:" + p)
	await h.ga("einde", {"lintjes": 2, "tekst": [["a1_einde_1", "Einde van het eerste verhaal."], ["a1_einde_2", "Speel nog eens, dan zit alles anders."]]})
	await beelden(3)
	var s := h.stand()
	gelijk([s["dader"], s["lintjes"]], ["dommel", 2], "uit de staat")
	waar(str(s["tekst"]).begins_with("Einde van het eerste"), "tekst: %s" % s["tekst"])
	gelijk(Staat.klaar_met("aflevering1")["keer"], 1, "in het boek")
	for id: String in ["held", "komma", "dons", "bol", "knol", "dommel", "roest", "flap", "tjilp", "vlieger"]: waar(h.scherm.vlakken().has(id), id + " is op het feest")
	_tik(h, "titel")
	await beelden(4)
	gelijk(h.naam, "titel", "terug naar de titel")
	_tik(h, "nogeens")
	await beelden(3)
	waar(h.stand()["knoppen"].has("rond") and h.stand()["knoppen"].has("feest"), "je mag nog rondlopen, en het feest is terug te zien")
	_tik(h, "feest")
	await beelden(4)
	gelijk([h.naam, h.stand()["dader"], Staat.klaar_met("aflevering1")["keer"]], ["einde", "dommel", 1], "nog eens kijken telt niet mee")
	_tik(h, "titel")
	await beelden(4)
	_tik(h, "nogeens")
	await beelden(4)
	_tik(h, "nieuw")
	await beelden(4)
	gelijk(h.stand()["blad"], "kiesdier", "het verhaal was uit: een nieuw begint zonder te vragen")
	h.stop_verhaal()
	Staat.boek = {}
	ruim_op()

func test_einde_zonder_gegevens_of_met_rare() -> void:
	var h := await hoofd()
	for g: Dictionary in [{}, {"lintjes": 40, "dader": "niemand", "speler": "draak"}, {"tekst": ["Een.", {"tekst": "Twee."}]}]:
		await h.ga("einde", g)
		await beelden(2)
		waar(h.stand()["knoppen"].has("titel"), "staat er: %s" % g)
	ruim_op()

func test_ouder_toont_geen_gemiste_woorden_en_geen_score() -> void:
	var o := Ouder.overzicht({"dagen": {"2026-12-22": {"gelezen": 5, "getikt": 2, "vanzelf": 3, "hulp": 1, "s": 100, "woorden": 40}},
		"hulpwoorden": {"zwengel": 1}, "gemist": ["korf"], "fout": {"korf": 2}}, "2026-12-22")
	var alles := JSON.stringify(o)
	for w: String in ["korf", "%", "fout", "goed", "vanzelf", "score", "mist"]: waar(not alles.contains(w), "'%s' staat er niet: %s" % [w, alles])
	gelijk(o["woorden"], ["zwengel"], "alleen wat het kind zelf vroeg")
	gelijk(o["week"].size(), 7, "zeven dagen")
	gelijk([o["week"][6]["zinnen"], o["week"][6]["dag"]], [5, "di"], "vandaag staat rechts")
	var h := await hoofd()
	Staat.boek = {"dagen": {Time.get_date_string_from_system(): {"gelezen": 1, "vanzelf": 9}}, "gemist": ["korf"]}
	h.leg_op("ouder", {})
	await beelden(3)
	var t := str(h.stand()["tekst"])
	waar(not t.contains("korf") and not t.contains("vanzelf 9") and t.contains("Dit is geen toets"), "het blad zelf")
	Staat.boek = {}
	ruim_op()

func test_tempo_pas_als_er_genoeg_is() -> void:
	gelijk(Ouder.overzicht({"dagen": {"2026-12-01": {"woorden": 299, "s": 300}}})["tempo"], [], "te weinig")
	gelijk(Ouder.overzicht({"dagen": {"2026-12-07": {"woorden": 200, "s": 200}, "2026-12-13": {"woorden": 200, "s": 200}, "2026-12-14": {"woorden": 400, "s": 300}}})["tempo"], [60, 80], "maandag tot en met zondag is een week")

## CC BY vraagt om de namen zelf: het blad voor grote mensen loopt gelijk met de lijst van het gereedschap.
func test_ouder_zegt_voor_welk_moment_een_verhaal_is() -> void:
	var v := func(rij: Array) -> Array: return rij.map(func(i: int) -> Dictionary: return {"id": "aflevering%d" % i, "nummer": i})
	gelijk(Ouder.voor_wie(v.call([1, 2, 3])), "", "nog niets van groep 5: dan staat er niets extra's")
	waar("verhaal 4 is voor begin groep 5." in Ouder.voor_wie(v.call([1, 2, 3, 4])), Ouder.voor_wie(v.call([1, 2, 3, 4])))
	waar("verhaal 4 is voor begin groep 5, 5 voor midden groep 5, 6 voor eind groep 5." in Ouder.voor_wie(v.call([6, 1, 4, 5])), Ouder.voor_wie(v.call([6, 1, 4, 5])))

func test_ouder_noemt_wie_de_dieren_opnam() -> void:
	var f := ProjectSettings.globalize_path("res://").path_join("../gereedschap/geluid/opname/HERKOMST.md")
	if not FileAccess.file_exists(f): return
	gelijk(Ouder.OPNAMES + ".", FileAccess.get_file_as_string(f).get_slice("wie genoemd moet worden: ", 1).get_slice("\n", 0), "dezelfde namen als in HERKOMST.md")
	var h := await hoofd()
	h.leg_op("ouder", {})
	waar(str(h.stand()["tekst"]).contains(Ouder.OPNAMES), "en ze staan er")
	ruim_op()

func test_ouder_instellingen_en_wissen() -> void:
	tikken_mag = true                    # dan is de schakelaar daarvoor er ook
	var h := await hoofd()
	var voor: Dictionary = Staat.instellingen.duplicate()
	h.leg_op("ouder", {})
	await beelden(3)
	for q: Array in [["geluid", false], ["dierengeluiden", false], ["achtergrond", false], ["muziek", false], ["grote_letters", true], ["liever_tikken", true]]:
		_tik(h, q[0])
		gelijk(Staat.instelling(q[0]), q[1], q[0])
	Staat.stel_in("mic_gevraagd", true)
	_tik(h, "microfoon_opnieuw")
	gelijk([Staat.instelling("mic_gevraagd"), Staat.instelling("liever_tikken")], [false, false], "Komma vraagt het nog eens")
	_loopt()
	_tik(h, "wis")
	gelijk(Staat.plek, "molen", "een tik is nog niets")
	_tik(h, "wis_ja")
	await beelden(3)
	gelijk([Staat.plek, Staat.boek, h.naam], ["", {}, "titel"], "alles weg")
	gelijk(Staat.instelling("grote_letters"), true, "de instellingen niet")
	Staat.instellingen = voor
	Geluid.aan = true
	ruim_op()

## Oma Dons belooft het, dus het moet er zijn, wie het ook deed.
func test_er_is_altijd_taart() -> void:
	for dader: String in ["knol", "dommel", "bol"]:
		var h := await hoofd()
		await h.ga("einde", {"lintjes": 1, "dader": dader, "speler": "hond"})
		await beelden(2)
		var v: Dictionary = h.scherm.vlakken()
		waar(v.has("taart") and v["taart"].size.x >= 44.0 and v["taart"].size.y >= 44.0, "taart bij %s" % dader)
		h.scherm.call("_druk", v["taart"].get_center())
		gelijk(h.scherm.stand()["hapjes"], 1, "aangesneden")
		ruim_op()

func test_dubbel_tikken_kiest_nog_geen_dier() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	var b := h.leg_op("kiesdier", {"spelers": _spelers()})
	b.call("_kies", "poes")
	gelijk(b.stand()["gekozen"], "", "de tweede tik van een dubbele tik")
	b.set("_open_ms", Time.get_ticks_msec() - 1000)
	b.call("_kies", "poes")
	gelijk(b.stand()["gekozen"], "poes", "daarna wel")
	b.free()
	ruim_op()
