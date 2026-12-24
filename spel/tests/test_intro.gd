# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De film van het begin, het speelplekje tot het oor wakker is, en het slotbeeld dat blijft staan.

const Intro := preload("res://schermen/intro/intro.gd")
const Film := preload("res://schermen/intro/film.gd")
const Plekje := preload("res://schermen/intro/plekje.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 780), Vector2i(360, 640), Vector2i(360, 860)]

var _uit := []

## De film op gewone snelheid; de tijd zetten we zelf.
func _intro(h: Hoofd, g := {}) -> Intro:
	Hoofd.rust = false
	_uit = []
	var s := await h.ga("intro", {"speler": "poes@speler", "titel": "De wind is weg!"}.merged(g, true)) as Intro
	s.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return s

## Overslaan, en wachten tot de naam van het verhaal er hangt.
func _sla_over(s: Intro) -> void:
	_tik(s, "overslaan")
	(s.find_child("overslaan", true, false) as Button).pressed.emit()          # dubbel getikt
	gelijk(s.stand()["fase"], "film", "eerst vallen de letters van het naambord")
	s._process(Intro.NAAM_S + 0.1)
	await beelden(1)

func _tik(s: Scherm, naam: String) -> void:
	var b := s.find_child(naam, true, false) as Button
	waar(b != null and b.visible, "knop " + naam)
	if b != null: b.pressed.emit()

func test_vijf_beelden_op_volgorde_en_op_tijd() -> void:
	var h := await hoofd()
	var s := await _intro(h)
	var zag := []
	s.film.wissel.connect(func(nr: int) -> void: zag.append(nr))
	var t := 0.0
	var samen := 0.0
	for i in 5:
		s.film.zet_tijd(t + 0.2)
		gelijk([s.stand()["fase"], s.stand()["beeld"]], ["film", i + 1], "op %s s" % (t + 0.2))
		if i < 4: gelijk(s.stand()["tekst"], Intro.ZINNEN[i], "de zin van beeld %d" % (i + 1))
		waar(Film.DUUR[i] >= Intro.ZINNEN[i].split(" ", false).size() + 1.0, "genoeg tijd om zin %d te lezen" % (i + 1))
		t += Film.DUUR[i]
		samen += Film.DUUR[i]
	waar(samen >= 20.0 and samen <= 30.0, "20 tot 30 s: %s" % samen)
	if zag.size() > 0 and zag[0] == 1: zag.pop_front()          # op een drukke machine begint het eerste beeld pas als wij al luisteren
	gelijk(zag, [2, 3, 4, 5], "elk beeld een keer")
	gelijk(s.stand()["tekst"], "De wind is weg!", "het naambord")
	gelijk(_uit, [], "nog niet uit")
	s.film.zet_tijd(samen + 0.1)
	s._process(Intro.NAAM_S + 0.1)
	await beelden(1)
	gelijk(_uit, [{"hoe": "uit", "geduld": true}], "uit, een keer")
	gelijk([s.stand()["fase"], h.scherm == s], ["titel", true], "het slotbeeld blijft staan")
	ruim_op()

func test_het_scherm_blijft_aan() -> void:
	var h := await hoofd()
	var wakker := func() -> Array: return Brug.verstuurd.filter(func(b: Dictionary) -> bool: return b["soort"] == "wakker").map(func(b: Dictionary) -> bool: return b["aan"])
	await _intro(h)
	gelijk(wakker.call(), [true], "zolang de film speelt")
	await h.ga("titel")
	await beelden(1)
	gelijk(wakker.call(), [true, false], "en daarna niet meer")
	ruim_op()

func test_de_wind_valt_weg_in_de_nacht() -> void:
	var h := await hoofd()
	var s := await _intro(h)
	var d: Node2D = s.get("_dal")
	s.film.zet_tijd(2.0)
	gelijk([d.wind, d.nacht, s.waait], [1.0, 0.0, true], "dag, en het waait")
	gelijk(Geluid._bij_plek()[0], "wind", "en dat hoor je, ook al slaapt de wind straks in het verhaal")
	s.film.zet_tijd(9.5)
	gelijk(s.film.vlakken().has("slinger") and s.film.vlakken().has("dons") and s.film.vlakken().has("flap"), true, "Dons en Flap hijsen de slinger")
	s.film.zet_tijd(17.5)
	gelijk([d.wind, d.nacht, s.waait], [0.0, 1.0, false], "nacht, en stil")
	gelijk(Geluid._bij_plek()[0], "nacht", "geen wind meer te horen")
	for v: Node2D in s.film.vliegers: waar(v.ligt, "elke vlieger ligt in het gras")
	waar(not s.film.vlakken().has("dons") and not s.film.vlakken().has("held"), "er is niemand te zien: niets verklapt")
	waar(s.vlakken().has("ster"), "wel een ster")
	gelijk(s.tik(s.vlakken()["ster"].get_center()), "ster", "tik op de ster")
	s.film.zet_tijd(23.5)
	gelijk([d.wind, d.nacht, s.film.held.visible, s.film.held.soort], [0.0, 0.0, true, "poes"], "ochtend, en jij bent er")
	ruim_op()

func test_tikken_op_een_ding_gaat_niet_verder_en_de_strook_wel() -> void:
	var h := await hoofd()
	var s := await _intro(h)
	s.film.zet_tijd(1.0)
	var v := s.vlakken()
	for id: String in ["molen", "vlieger1", "vlieger2", "vlieger3", "schaap1", "schaap3", "boot1", "was", "bloem1", "bloem3"]:
		waar(v.has(id), id + " is er")
		if v.has(id): gelijk(s.tik(v[id].get_center()), id, "tik op " + id)
	gelijk(s.stand()["beeld"], 1, "nog steeds het eerste beeld")
	for nr in [2, 3, 4, 5]:
		s._process(0.5)
		_tik(s, "door")
		if nr < 5: _tik(s, "door")
		gelijk(s.stand()["beeld"], nr, "door, en een dubbele tik telt een keer")
		await beelden(1)
	waar(s.vlakken().has("tas"), "de tas is er")
	gelijk(s.tik(s.vlakken()["tas"].get_center()), "tas", "tik op de tas")
	gelijk(s.stand()["beeld"], 5, "tikken op de tas gaat niet verder")
	ruim_op()

## In de nacht en als jij aankomt kijkt de camera van dichtbij: dan moet een vinger nog steeds raken wat hij aanwijst.
func test_tikken_van_dichtbij() -> void:
	var h := await hoofd()
	var s := await _intro(h)
	for q: Array in [[18.0, ["molen", "schaap1", "was"]], [22.2, ["vlieger3", "bloem2", "held", "tas"]]]:
		s.film.zet_tijd(q[0])
		var d: Node2D = s.get("_dal")
		waar(d.schaal > 2.0, "van dichtbij op %s s: %s" % [q[0], d.schaal])
		var v := s.vlakken()
		for id: String in q[1]:
			waar(v.has(id) and Rect2(Vector2.ZERO, h.size).has_point(v[id].get_center()), "%s is in beeld: %s" % [id, v.get(id)])
			var p: Vector2 = v[id].get_center() if id != "held" else v[id].position + v[id].size * Vector2(0.2, 0.6)
			gelijk(s.tik(p), id, "tik op " + id)
	s.film.zet_tijd(25.0)
	gelijk((s.get("_dal") as Node2D).position.x, 0.0, "en daarna weer het hele dal")
	ruim_op()

func test_overslaan_mag_altijd() -> void:
	for t: float in [0.3, 7.0, 13.0, 21.0, 26.0]:
		var h := await hoofd()
		var s := await _intro(h)
		s.film.zet_tijd(t)
		await beelden(1)
		var k: Array = h.stand()["knoppen"].get("overslaan", [0, 0, 0, 0])
		waar(k[2] >= 44.0 and k[3] >= 44.0 and k[2] < 60.0, "klein, maar groot genoeg voor een vinger: %s" % [k])
		await _sla_over(s)
		gelijk(_uit, [{"hoe": "overgeslagen", "geduld": true}], "een keer gemeld, vanaf %s s" % t)
		var d: Node2D = s.get("_dal")
		gelijk([s.stand()["fase"], d.wind, d.nacht, s.film.held.visible, s.film.vliegers.all(func(v: Node2D) -> bool: return v.ligt)], ["titel", 0.0, 0.0, true, true], "het slotbeeld")
		ruim_op()
	var h2 := await hoofd()
	var s2 := await _intro(h2, {"gezien": true})
	var b := s2.find_child("overslaan", true, false) as Button
	gelijk(b.text, "Sla over", "wie hem al zag leest het meteen")
	waar(b.size.x > 100.0, "en de knop is groot")
	ruim_op()

func test_rust_is_meteen_uit() -> void:
	var h := await hoofd()
	_uit = []
	var s := await h.ga("intro", {"speler": "draak@speler"}) as Intro
	s.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	await beelden(4)
	gelijk(_uit, [{"hoe": "uit", "geduld": true}], "zonder wachten, en wie ons net vroeg hoort het nog")
	gelijk([s.stand()["fase"], s.uitkomst, s.film.speler], ["titel", _uit[0] if _uit else {}, "hond@speler"], "een onbekend dier wordt de hond")
	ruim_op()

func test_plekje_volgt_het_oor() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	Oor.voortgang = 0.0
	var s := await _intro(h, {"wacht_op_oor": true})
	await _sla_over(s)
	gelijk([s.stand()["fase"], s.stand()["tekst"], _uit], ["plekje", Plekje.ZIN["wacht"], []], "wachten op het oor")
	waar(not h.stand()["knoppen"].has("begin"), "nog geen knop")
	var p: Plekje = s.get("_plekje")
	var hoog := []
	for deel: float in [0.0, 0.5, 0.95]:
		Oor.voortgang = deel
		for i in 60:
			p._process(0.05)
			s.film.tas._process(0.05)
		hoog.append(s.film.tas.kop().y)
	waar(hoog[0] > hoog[1] and hoog[1] > hoog[2], "Komma klimt uit de tas: %s" % [hoog])
	waar(p.get("_meter").vol < Plekje.KLAVERS, "het laatste klavertje pas als het echt klaar is")
	for id: String in ["komma", "vlieger1", "vlieger2", "vlieger3", "bloem1", "bloem2", "bloem3", "schaap1", "molen"]:
		waar(s.vlakken().has(id), id + " is er")
		gelijk(s.tik(s.vlakken()[id].get_center()), id, "tik op " + id)
	for i in 20: gelijk(s.tik(Vector2(20.0 + 16.0 * i, 700.0)), "gras", "ook in het lege gras gebeurt er iets")
	gelijk(s.film._klavers.size(), Film.KLAVERS, "maar het wordt geen bos")
	gelijk(s.tik(Vector2(200, 20)), "", "in de lucht groeit niets")
	Oor.nu = "klaar"
	Oor.toestand.emit("klaar")
	gelijk(s.stand()["tekst"], Plekje.ZIN["klaar"], "Komma is wakker")
	for i in 80: p._process(0.05)
	gelijk(_uit, [], "vier woorden, dus na vier tellen staat het er nog")
	await beelden(2)
	waar(h.stand()["knoppen"].has("begin") and p.get("_knop").text == Plekje.DOOR, "wie het al las kan verder")
	past(h, "plekje klaar")
	for i in 40: p._process(0.05)
	gelijk(_uit, [{"hoe": "overgeslagen", "geduld": true}], "vanzelf door")
	gelijk(s.stand()["fase"], "titel", "klaar voor het blad")
	ruim_op()

func test_plekje_duurt_lang() -> void:
	var h := await hoofd(Vector2i(360, 640), "laadt")
	var s := await _intro(h, {"wacht_op_oor": true})
	await _sla_over(s)
	var p: Plekje = s.get("_plekje")
	for i in 590: p._process(0.05)
	waar(not h.stand()["knoppen"].has("begin"), "na 29 s nog niet")
	for i in 40: p._process(0.05)
	gelijk(s.stand()["tekst"], Plekje.ZIN["nog"], "na 30 s")
	waar(not h.stand()["knoppen"].has("begin"), "vast beginnen heeft geen zin: zonder oor kan het kind de naam niet lezen")
	past(h, "plekje duurt lang")
	Oor.nu = "klaar"
	Oor.toestand.emit("klaar")
	for i in 160: p._process(0.05)
	gelijk(_uit, [{"hoe": "overgeslagen", "geduld": true}], "is het er, dan gaat het door")
	ruim_op()

func test_plekje_duurt_lang_en_tikken_mag() -> void:
	tikken_mag = true
	var h := await hoofd(Vector2i(360, 640), "laadt")
	var s := await _intro(h, {"wacht_op_oor": true})
	await _sla_over(s)
	var p: Plekje = s.get("_plekje")
	for i in 630: p._process(0.05)
	gelijk(s.stand()["tekst"], Plekje.ZIN["lang"], "na 30 s")
	await beelden(3)
	waar(h.stand()["knoppen"].has("begin"), "Begin maar")
	past(h, "plekje met knop")
	gelijk(_uit, [], "het kind beslist zelf")
	_tik(s, "begin")
	(s.find_child("begin", true, false) as Button).pressed.emit()
	gelijk(_uit, [{"hoe": "overgeslagen", "geduld": false}], "dan met tikken, een keer gemeld")
	Oor.nu = "klaar"
	Oor.toestand.emit("klaar")
	await beelden(2)
	gelijk(_uit.size(), 1, "het oor komt te laat: niets meer")
	ruim_op()

func test_het_oor_lukt_niet() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var s := await _intro(h, {"wacht_op_oor": true})
	await _sla_over(s)
	Oor.nu = "geen"
	Oor.toestand.emit("geen")
	await beelden(2)
	gelijk(s.stand()["tekst"], Plekje.ZIN["doof"], "vriendelijk")
	past(h, "plekje zonder oor")
	waar(h.stand()["knoppen"].has("begin"), "meteen een knop")
	_tik(s, "begin")
	gelijk(_uit, [{"hoe": "overgeslagen", "geduld": false}], "naar de naam, en daar wacht het verhaal")
	ruim_op()
	# lukte het al tijdens de film niet, dan is er geen plekje
	h = await hoofd(Vector2i(360, 780), "geen")
	s = await _intro(h, {"wacht_op_oor": true})
	await _sla_over(s)
	gelijk(_uit, [{"hoe": "overgeslagen", "geduld": false}], "meteen door")
	ruim_op()

func test_wie_tikt_wacht_nergens_op() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var s := await _intro(h, {"wacht_op_oor": false})
	await _sla_over(s)
	gelijk([_uit.size(), s.stand()["fase"]], [1, "titel"], "geen plekje")
	ruim_op()

func test_alles_past() -> void:
	for maat in MATEN:
		var h := await hoofd(maat, "laadt")
		var s := await _intro(h, {"wacht_op_oor": true})
		for t: float in [0.5, 6.0, 14.0, 22.0, 27.0]:
			s.film.zet_tijd(t)
			await beelden(3)
			past(h, "film %s op %s s" % [maat, t])
			var k := h.stand()["knoppen"] as Dictionary
			waar(k.has("overslaan"), "overslaan op %s s" % t)
			waar(k.has("door") == (t < 25.0), "door op %s s" % t)
			if k.has("door"):
				waar(k["door"][3] >= 64.0, "de strook is een grote knop: %s" % [k["door"]])
				waar(not Rect2(k["door"][0], k["door"][1], k["door"][2], k["door"][3]).intersects(Rect2(k["overslaan"][0], k["overslaan"][1], k["overslaan"][2], k["overslaan"][3])), "los van elkaar")
		s.film.zet_tijd(30.5)
		s._process(Intro.NAAM_S + 0.1)
		await beelden(3)
		past(h, "plekje %s" % maat)
		# het blad van de titelronde ligt straks onder 4/3 van de breedte (op een hoog scherm lager): jij en de tas moeten daarboven staan
		var v := s.vlakken()
		waar(v["held"].end.y <= maxf(maat.x * 4.0 / 3.0 + 6.0, maat.y - 230.0), "%s: jij staat boven het blad: %s" % [maat, v["held"]])
		waar((s.get("_naam") as Control).get_global_rect().end.y < maat.x * 0.5, "het naambord hangt in de lucht")
		ruim_op()

func test_grote_letters_passen_ook() -> void:
	Staat.stel_in("grote_letters", true)
	var h := await hoofd(Vector2i(360, 640), "laadt")
	var s := await _intro(h, {"wacht_op_oor": true})
	for t: float in [0.5, 6.0, 14.0, 22.0]:
		s.film.zet_tijd(t)
		await beelden(3)
		past(h, "grote letters op %s s" % t)
	ruim_op()
	Staat.stel_in("grote_letters", false)

func test_terug_gaat_naar_de_titel() -> void:
	var h := await hoofd()
	var s := await _intro(h)
	s.film.zet_tijd(8.0)
	Hoofd.rust = true
	h.terug()
	await beelden(4)
	gelijk(h.naam, "titel", "de terugknop")
	ruim_op()

func test_op_de_titel_waait_het_nog() -> void:
	var h := await hoofd()
	await beelden(3)
	var d: Node2D = h.scherm.get("_dal")
	gelijk([d.waait, d.wind], [true, 1.0], "wind")
	waar(d.vlakken().has("was"), "de was hangt er ook")
	gelijk(d.tik(d.vlakken()["was"].get_center()), "was", "tik op de was")
	ruim_op()
