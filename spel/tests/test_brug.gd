# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De brug en het oor aan de kant van Godot: wat de pagina stuurt, en wat het spel daarvan merkt.

var gezien: Array[String] = []

func _begin() -> void:
	Brug.verstuurd.clear()
	Oor.nu = "klaar"
	Oor.reden = ""
	Oor._los_over = 0.0
	Oor.toestand.connect(_op)

func _eind() -> void:
	Oor.toestand.disconnect(_op)
	Oor.stop()
	Oor.nu = "uit"
	Oor.reden = ""
	Oor._los_over = 0.0
	Engine.max_fps = 0
	Geluid.demp(false)

func _op(naam: String) -> void:
	gezien.append(naam)

func _zegt(soort: String, b := {}) -> void:
	b["soort"] = soort
	Brug.ontvang(JSON.stringify(b))

func _soorten() -> Array:
	return Brug.verstuurd.map(func(b: Dictionary) -> String: return b["soort"])

func test_een_hele_beurt() -> void:
	_begin()
	var nr := Oor.luister(["De hond rent."], {"stilteS": 2.0, "maxS": 20.0})
	gelijk(Brug.verstuurd[-1], {"nr": nr, "zinnen": ["De hond rent."], "stilteS": 2.0, "maxS": 20.0, "soort": "luister"}, "de vraag aan de pagina")
	_zegt("microfoon", {"nr": nr, "stand": "vraagt"})
	_zegt("microfoon", {"nr": nr, "stand": "open"})
	gelijk(gezien, ["opent", "vraagt", "luistert"], "toestanden")
	gelijk(Engine.max_fps, Oor.LUISTER_FPS, "minder beelden tijdens het luisteren")
	var tussen := []
	var uit := []
	var a := func(s: Dictionary) -> void: tussen.append(s)
	var b := func(u: Dictionary) -> void: uit.append([u["keuze"], Oor.nu])
	Oor.tussenstand.connect(a)
	Oor.uitslag.connect(b)
	_zegt("tussen", {"nr": nr, "zinnen": [{"raak": [true, false, false]}], "praat": true, "sterkte": 0.3})
	gelijk(tussen[0]["zinnen"], [{"raak": [true, false, false], "anders": [false, false, false], "komt": [false, false, false], "doorgelezen": true, "aantal": 1, "totaal": 3}], "tussenstand")
	_zegt("tussen", {"nr": nr, "zinnen": [{"raak": [false, true, false], "anders": [true, false, false], "doorgelezen": false}]})
	gelijk([tussen[1]["zinnen"][0]["anders"], tussen[1]["zinnen"][0]["doorgelezen"]], [[true, false, false], false], "een ander lidwoord, en het kind denkt na")
	Oor.klaar()
	gelijk(_soorten()[-1], "klaar", "het kind is klaar")
	_zegt("uitslag", {"nr": nr, "zinnen": [{"raak": [true, true, true]}], "keuze": 0, "reden": "knop"})
	gelijk(uit, [[0, "luistert"]], "de uitslag komt voor de toestand klaar")
	gelijk([Oor.nu, Oor._los_over > 0.0, Engine.max_fps], ["klaar", true, 0], "na de beurt blijft de microfoon nog even open")
	Oor.tussenstand.disconnect(a)
	Oor.uitslag.disconnect(b)
	_eind()

func test_microfoon_mag_niet() -> void:
	_begin()
	var nr := Oor.luister(["Hoi."])
	_zegt("oorfout", {"nr": nr - 1, "fout": "microfoon"})
	gelijk(Oor.nu, "opent", "een oude beurt doet niets")
	var mis := []
	var a := func(nee: bool) -> void: mis.append(nee)
	Oor.mic_mis.connect(a)
	Staat.stel_in("mic_gevraagd", true)
	Oor.met_tik = false
	_zegt("oorfout", {"nr": nr, "fout": "microfoon", "waarom": "NotReadableError: bezet"})
	gelijk([Oor.nu, Oor.reden, Oor.mic_nee, mis, Engine.max_fps], ["klaar", "", "kan niet", [false], 0], "bezet: een volgende beurt probeert het weer")
	nr = Oor.luister(["Hoi."])
	_zegt("oorfout", {"nr": nr, "fout": "microfoon", "waarom": "NotAllowedError: geen tik"})
	gelijk([Oor.nu, Oor.mic_nee, mis], ["klaar", "geweigerd", [false, true]], "hij mocht al eens: misschien wil de browser alleen een tik")
	Oor.met_tik = true
	nr = Oor.luister(["Hoi."])
	_zegt("oorfout", {"nr": nr, "fout": "microfoon", "waarom": "NotAllowedError: nee"})
	gelijk([Oor.nu, Oor.reden, Oor.kan(), mis.size()], ["geen", "microfoon", false, 2], "ook na een tik niet: dan tikken")
	gelijk(Oor.luister(["Hoi."]), 0, "geen beurt zonder oor")
	Oor.met_tik = false
	Oor.mic_nee = ""
	Oor.mic_mis.disconnect(a)
	_eind()

## Alleen om toestemming vragen, voor het blad "luister".
func test_toestemming_vragen() -> void:
	_begin()
	var kreeg := []
	var a := func(s: String) -> void: kreeg.append(s)
	Oor.microfoon.connect(a)
	Oor.vraag_microfoon()
	gelijk(kreeg, ["nee"], "zonder pagina is het antwoord meteen nee")
	Oor.met_pagina = func() -> bool: return true
	kreeg.clear()
	Staat.instellingen.erase("mic_gevraagd")
	Oor.mag = false
	waar(Oor.te_kiezen() and Oor.moet_vragen(), "het kan hier, en het is nog niet gevraagd")
	Oor.vraag_microfoon()
	gelijk(_soorten()[-1], "mic", "de vraag aan de pagina")
	_zegt("mic", {"stand": "vraagt"})
	_zegt("mic", {"stand": "mag"})
	gelijk([kreeg, Oor.moet_vragen(), Oor.nu], [["vraagt", "mag"], false, "klaar"], "hij mag, en dat hoeft niet nog eens")
	Staat.instellingen.erase("mic_gevraagd")
	Oor.mag = false
	_zegt("mic", {"stand": "nee", "waarom": "geweigerd"})
	gelijk([kreeg[-1], Oor.mic_nee, Oor.moet_vragen()], ["nee", "geweigerd", true], "hij mag niet")
	gelijk([Oor.nu, Oor.reden], ["geen", "microfoon"], "dan is er nu geen oor")
	_zegt("mic", {"stand": "mag"})
	gelijk(Oor.nu, "laadt", "mag hij later wel, dan doet het oor weer mee")
	gelijk(Oor.mic_nee, "", "en is het nee vergeten")
	Oor.met_pagina = func() -> bool: return Brug.aan()
	Oor.microfoon.disconnect(a)
	_eind()

func test_oor_gaat_stuk() -> void:
	_begin()
	var uit := []
	var b := func(u: Dictionary) -> void: uit.append(u)
	Oor.uitslag.connect(b)
	var nr := Oor.luister(["Hoi."])
	_zegt("microfoon", {"nr": nr, "stand": "open"})
	_zegt("oorfout", {"nr": nr, "fout": "gestopt"})
	gelijk([Oor.nu, Oor._los_over > 0.0, uit.size()], ["geen", false, 0], "geen poging, geen open microfoon")
	_zegt("uitslag", {"nr": nr, "keuze": 0, "zinnen": []})
	gelijk(uit.size(), 0, "wat daarna nog komt telt niet")
	Oor.nu = "laadt"                         # de volgende ronde probeert het (Oor.laad)
	_zegt("geladen", {"draden": 4})
	gelijk([Oor.kan(), Oor.draden], [true, 4], "opnieuw geladen")
	Oor.uitslag.disconnect(b)
	_eind()

func test_app_even_weg() -> void:
	_begin()
	var nr := Oor.luister(["Hoi."])
	_zegt("microfoon", {"nr": nr, "stand": "open"})
	_zegt("afgebroken")
	gelijk([Oor.nu, Oor._los_over > 0.0], ["klaar", false], "de microfoon is los")
	# ook tussen twee beurten: de microfoon stond nog open, de pagina sloot hem
	Oor._los_over = 20.0
	_zegt("afgebroken")
	waar(Oor._los_over <= 0.0, "ook dan is hij los")
	_eind()

func test_microfoon_gaat_na_een_tijd_los() -> void:
	_begin()
	Oor._los_over = 0.5
	Oor._process(0.4)
	gelijk(_soorten().has("sluit"), false, "nog even open")
	Oor._process(0.2)
	gelijk(_soorten().count("sluit"), 1, "dan los")
	Oor._process(5.0)
	gelijk(_soorten().count("sluit"), 1, "een keer")
	_eind()

func test_laden_met_voortgang() -> void:
	_begin()
	Oor.nu = "laadt"
	_zegt("voortgang", {"binnen": 10, "totaal": 40})
	gelijk(Oor.voortgang, 0.25, "een kwart")
	_zegt("oorfout", {"fout": "Error: geen net"})
	gelijk(Oor.nu, "geen", "laden mislukt")
	gelijk(Oor.reden, "Error: geen net", "en waarom")
	_eind()
