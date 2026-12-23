# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Komma vraagt een keer of hij mag luisteren. Mag of kan het niet, dan gaat het verhaal toch door, en is nog eens proberen een tik. Met `tikken_mag = true`: zoals het was met tikken; hoe het
## nu gaat (het wachtblad) staat in test_zondertik.gd.

const MATEN: Array[Vector2i] = [Vector2i(360, 780), Vector2i(360, 640), Vector2i(412, 915), Vector2i(480, 640)]

var _uit := []

func _open(h: Hoofd, g := {}) -> Scherm:
	_uit = []
	Oor.met_pagina = func() -> bool: return true
	Oor.mag = false
	Oor.mic_nee = ""
	Staat.instellingen.erase("mic_gevraagd")
	var b := h.leg_op("luister", g)
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return b

func _sluit() -> void:
	Oor.met_pagina = func() -> bool: return Brug.aan()
	Oor.mic_nee = ""
	Staat.stel_in("mic_gevraagd", true)
	ruim_op()

func _mic(stand_: String) -> void:
	Brug.ontvang(JSON.stringify({"soort": "mic", "stand": stand_, "waarom": "geweigerd"}))

func test_een_vraag_en_een_knop() -> void:
	tikken_mag = true
	for maat in MATEN:
		for nee: bool in [false, true]:
			var h := await hoofd(maat)
			var b := _open(h, {"nee": true} if nee else {})
			for soort: String in b.TEKST:
				b._zeg(soort, "blij")
				await beelden(3)
				past(h, "luister %s op %s" % [soort, maat])
				waar(b._komma.position.y >= 0.0 and b._ballon.get_global_rect().end.y <= b._knop.position.y, "Komma en de ballon (%s) passen op %s" % [soort, maat])
			var k: Dictionary = h.stand()["knoppen"]
			gelijk(k.keys(), ["luister", "verder"] if nee else ["luister"], "knoppen op %s" % maat)
			waar(k["luister"][2] >= 312.0 and k["luister"][3] >= 150.0, "een grote knop: %s" % [k["luister"]])
			_sluit()

func test_de_microfoon_mag() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _open(h)
	waar(Oor.moet_vragen(), "nog nooit gevraagd")
	b._knop.pressed.emit()
	gelijk([Brug.verstuurd[-1]["soort"], _uit], ["mic", []], "de browser wordt het gevraagd, in dezelfde tik")
	_mic("vraagt")
	gelijk([b.stand()["mic"], b.stand()["tekst"]], ["vraagt", b.TEKST["toestaan"]], "Komma legt het uit")
	waar(not b._verder.visible, "een ding tegelijk")
	b._process(30.0)
	gelijk([_uit, b._verder.visible], [[], true], "een groot mens erbij halen mag, en doorgaan ook")
	_mic("mag")
	gelijk([_uit, Oor.nu, Staat.instelling("mic_gevraagd"), Oor.moet_vragen()], [[{"hoort": true}], "klaar", true, false], "hij mag: meteen door, en niemand vraagt het nog eens")
	_sluit()

func test_de_microfoon_mag_niet() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _open(h)
	b._knop.pressed.emit()
	_mic("nee")
	gelijk([b.stand()["tekst"], Oor.nu, bool(Staat.instelling("liever_tikken", false)), _uit], [b.TEKST["nee"], "geen", false, []], "hij zegt het, en het blijft geen keus van het kind")
	await beelden(2)
	waar(h.stand()["knoppen"].has("verder"), "door kan altijd")
	b._knop.pressed.emit()
	gelijk([Brug.verstuurd[-1]["soort"], Oor.nu], ["mic", "laadt"], "nog eens proberen")
	_mic("nee")
	b._verder.pressed.emit()
	gelijk([_uit, Oor.nu, Oor.hoort_niet()], [[{"hoort": false}], "geen", true], "verder met tikken")
	waar(LeesRonde.gezegd.has("hoorniet"), "en dat zegt hij niet meteen nog eens")
	waar(Oor.moet_vragen(), "bij een volgend verhaal vraagt hij het wel weer")
	_sluit()

func test_niemand_hoeft_te_wachten() -> void:
	tikken_mag = true
	for vraagt: bool in [false, true]:
		var h := await hoofd()
		var b := _open(h)
		b._knop.pressed.emit()
		if vraagt: _mic("vraagt")
		b._process((b.VRAAGT_S if vraagt else b.ANTWOORD_S) + 0.1)
		gelijk([b.stand()["mic"], Oor.nu], ["nee", "geen"], "geen antwoord is ook een antwoord")
		b._process(b.VERDER_S + 0.1)
		gelijk(_uit, [{"hoort": false}], "en dan gaat het vanzelf verder")
		_mic("mag")
		gelijk([Oor.nu, _uit.size()], ["laadt", 1], "zegt iemand later toch ja, dan luistert het spel weer")
		_sluit()

## Een groot mens zet de microfoon aan bij het slotje: de pagina meldt dat zelf.
func test_aangezet_bij_het_slotje() -> void:
	var h := await hoofd()
	_open(h)
	_mic("mag")
	gelijk(_uit, [{"hoort": true}], "dan is de vraag beantwoord")
	Oor.geef_op("geweigerd")
	_mic("mag")
	gelijk(Oor.nu, "laadt", "ook midden in het verhaal")
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk(Oor.nu, "klaar", "en het model stond er nog")
	_sluit()

## Mag de microfoon niet terwijl het model nog laadt, dan maakt het laden dat niet goed.
func test_geladen_is_niet_genoeg() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := _open(h)
	b._knop.pressed.emit()
	_mic("nee")
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk(Oor.nu, "geen", "nog steeds geen oor")
	_sluit()

func test_nog_eens_midden_in_het_verhaal() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _open(h, {"nee": true})
	b._process(b.VERDER_S * 3.0)
	gelijk(_uit, [], "daar vroeg iemand zelf om: het blijft staan")
	h.terug()
	gelijk(_uit, [{}], "terug kan ook")
	_sluit()
