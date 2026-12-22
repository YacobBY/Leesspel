# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Hoe wil jij spelen? Voorlezen of tikken, allebei even goed.

const MATEN: Array[Vector2i] = [Vector2i(360, 780), Vector2i(360, 640), Vector2i(412, 915)]

var _uit := []

func _open(h: Hoofd, g := {"eerste": true}) -> Scherm:
	_uit = []
	Oor.met_pagina = func() -> bool: return true
	Oor.mic_nee = ""
	var b := h.leg_op("hoe", g)
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return b

func _sluit() -> void:
	Oor.met_pagina = func() -> bool: return Brug.aan()
	Oor.mic_nee = ""
	Staat.stel_in("liever_tikken", false)
	Staat.stel_in("mic_gevraagd", true)
	ruim_op()

func _tik(b: Scherm, id: String) -> void:
	b._kaarten[id].pressed.emit()

func test_twee_kaarten_even_groot() -> void:
	for maat in MATEN:
		for eerste: bool in [true, false]:
			var h := await hoofd(maat)
			var b := _open(h, {"eerste": eerste})
			for soort: String in b.TEKST:
				b._zeg(soort)
				await beelden(3)
				past(h, "hoe %s op %s" % [soort, maat])
				var ballon: Rect2 = b._ballon.get_global_rect()
				waar(ballon.position.y >= 0.0 and ballon.end.y <= b._kaarten["lees"].position.y, "de ballon (%s) past boven de kaarten op %s: %s" % [soort, maat, ballon])
				if not eerste: waar(not ballon.intersects(b._dicht.get_global_rect()), "en ligt niet onder het kruisje op %s: %s" % [maat, ballon])
			var k: Dictionary = h.stand()["knoppen"]
			waar(k.has("hoe_lees") and k.has("hoe_tik") and k.has("dicht") != eerste, "knoppen: %s" % [k.keys()])
			gelijk([k["hoe_lees"][2], k["hoe_lees"][3]], [k["hoe_tik"][2], k["hoe_tik"][3]], "even groot")
			waar(k["hoe_lees"][2] >= 312.0 and k["hoe_lees"][3] >= 150.0, "en groot genoeg: %s" % [k["hoe_lees"]])
			waar(k["hoe_lees"][1] < k["hoe_tik"][1], "voorlezen staat voorop")
			_sluit()

func test_tikken() -> void:
	var h := await hoofd()
	var b := _open(h)
	gelijk(b.stand()["keus"], "lees", "voorlezen heeft de dikke rand")
	_tik(b, "tik")
	gelijk([_uit, Staat.instelling("liever_tikken")], [[{"hoe": "tik"}], true], "gekozen")
	gelijk(Brug.verstuurd.any(func(m: Dictionary) -> bool: return m["soort"] == "mic"), false, "zonder iets te vragen")
	b = _open(h)
	gelijk(b.stand()["keus"], "tik", "de vorige keus")
	_sluit()

func test_voorlezen_en_de_microfoon_mag() -> void:
	var h := await hoofd()
	Staat.instellingen.erase("mic_gevraagd")
	var b := _open(h)
	_tik(b, "lees")
	gelijk([Brug.verstuurd[-1]["soort"], _uit], ["mic", []], "de browser wordt het gevraagd, in dezelfde tik")
	Brug.ontvang('{"soort":"mic","stand":"vraagt"}')
	gelijk([b.stand()["mic"], b.stand()["tekst"]], ["vraagt", b.TEKST["toestaan"]], "Komma legt het uit")
	b._process(60.0)
	gelijk(_uit, [], "de vraag van de browser mag zo lang duren als hij duurt")
	Brug.ontvang('{"soort":"mic","stand":"mag"}')
	gelijk([_uit, Staat.instelling("liever_tikken"), Staat.instelling("mic_gevraagd")], [[{"hoe": "lees"}], false, true], "hij mag")
	b = _open(h)
	Brug.verstuurd.clear()
	_tik(b, "lees")
	gelijk([_uit, Brug.verstuurd.any(func(m: Dictionary) -> bool: return m["soort"] == "mic")], [[{"hoe": "lees"}], false], "een volgende keer vraagt niemand iets")
	_sluit()

func test_de_microfoon_mag_niet() -> void:
	var h := await hoofd()
	Staat.instellingen.erase("mic_gevraagd")
	var b := _open(h)
	Hoofd.rust = false
	b._open_ms -= 1000
	_tik(b, "lees")
	Brug.ontvang('{"soort":"mic","stand":"nee","waarom":"geweigerd"}')
	gelijk([b.stand()["tekst"], b.stand()["keus"], Staat.instelling("liever_tikken")], [b.TEKST["nee"], "tik", true], "dan tikken we samen")
	b._process(8.0)
	gelijk(_uit, [], "het kind krijgt de tijd om dat te lezen")
	_tik(b, "lees")
	gelijk(Staat.instelling("liever_tikken"), true, "een tweede tik van dezelfde vinger is geen keus")
	b._open_ms -= 2000
	_tik(b, "lees")
	gelijk([Brug.verstuurd[-1]["soort"], Staat.instelling("liever_tikken"), _uit], ["mic", false, []], "nog eens proberen mag")
	Brug.ontvang('{"soort":"mic","stand":"nee","waarom":"geweigerd"}')
	b._gui_input(_druk())
	gelijk(_uit, [], "maar niet meteen: dan had niemand het gelezen")
	b._open_ms -= 1000
	b._process(1.0)
	waar(b._pijl.visible, "het pijltje wenkt")
	b._gui_input(_druk())
	gelijk(_uit, [{"hoe": "tik"}], "een tik gaat door")
	b.free()
	Hoofd.rust = true
	_sluit()

func _druk() -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	return e

func test_geen_antwoord_is_ook_goed() -> void:
	var h := await hoofd()
	Staat.instellingen.erase("mic_gevraagd")
	var b := _open(h)
	_tik(b, "lees")
	b._process(b.ANTWOORD_S - 1.0)
	gelijk(_uit, [], "nog even")
	b._process(1.5)
	gelijk([_uit, Staat.instelling("liever_tikken")], [[{"hoe": "tik"}], true], "dan verder met tikken")
	_sluit()

func test_toch_tikken_terwijl_de_browser_vraagt() -> void:
	var h := await hoofd()
	Staat.instellingen.erase("mic_gevraagd")
	var b := _open(h)
	_tik(b, "lees")
	Brug.ontvang('{"soort":"mic","stand":"vraagt"}')
	_tik(b, "tik")
	gelijk(_uit, [{"hoe": "tik"}], "gekozen")
	Brug.ontvang('{"soort":"mic","stand":"mag"}')
	gelijk([_uit.size(), Staat.instelling("liever_tikken")], [1, true], "een laat antwoord verandert dat niet")
	_sluit()

## Wat Komma na een keus zegt blijft een woord per seconde staan, en tot die tijd is de andere kaart gewoon een nieuwe keus.
func test_na_de_keus_is_er_tijd_om_te_lezen() -> void:
	var h := await hoofd()
	var b := _open(h)
	Hoofd.rust = false
	for q: Array in [["lees", "lees_ja", false], ["tik", "tik_ja", true], ["lees", "lees_ja", false]]:
		b._open_ms -= 2000
		_tik(b, q[0])
		gelijk([b.stand()["tekst"], b.stand()["keus"], Staat.instelling("liever_tikken"), _uit], [b.TEKST[q[1]], q[0], q[2], []], "gekozen: " + q[0])
		_tik(b, "tik" if q[0] == "lees" else "lees")
		gelijk(b.stand()["keus"], q[0], "een snelle misser op de andere kaart telt niet")
		b._process(b.TEKST[q[1]].split(" ").size())
		gelijk(_uit, [], "een woord per seconde")
	b._process(1.6)
	gelijk(_uit, [{"hoe": "lees"}], "dan vanzelf verder")
	b.free()
	Hoofd.rust = true
	_sluit()

func test_terug() -> void:
	var h := await hoofd()
	_open(h)
	h.terug()
	await beelden(2)
	gelijk([_uit, h.blad()], [[{}], null], "niets gekozen")
	_open(h, {})
	h.terug()
	gelijk([_uit, Staat.instelling("liever_tikken")], [[{}], false], "en niets veranderd")
	_sluit()
