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
	gelijk(tussen[0]["zinnen"], [{"raak": [true, false, false], "aantal": 1, "totaal": 3}], "tussenstand")
	Oor.klaar()
	gelijk(_soorten()[-1], "klaar", "het kind is klaar")
	_zegt("uitslag", {"nr": nr, "zinnen": [{"raak": [true, true, true]}], "keuze": 0, "reden": "knop"})
	gelijk(uit, [[0, "luistert"]], "de uitslag komt voor de toestand klaar")
	gelijk([Oor.nu, Oor.microfoon_open(), Engine.max_fps], ["klaar", true, 0], "na de beurt")
	Oor.tussenstand.disconnect(a)
	Oor.uitslag.disconnect(b)
	_eind()

func test_microfoon_mag_niet() -> void:
	_begin()
	var nr := Oor.luister(["Hoi."])
	_zegt("oorfout", {"nr": nr - 1, "fout": "microfoon"})
	gelijk(Oor.nu, "opent", "een oude beurt doet niets")
	_zegt("oorfout", {"nr": nr, "fout": "microfoon"})
	gelijk([Oor.nu, Oor.reden, Oor.kan(), Engine.max_fps], ["geen", "microfoon", false, 0], "dan tikken")
	gelijk(Oor.luister(["Hoi."]), 0, "geen beurt zonder oor")
	_eind()

func test_oor_gaat_stuk() -> void:
	_begin()
	var uit := []
	var b := func(u: Dictionary) -> void: uit.append(u)
	Oor.uitslag.connect(b)
	var nr := Oor.luister(["Hoi."])
	_zegt("microfoon", {"nr": nr, "stand": "open"})
	_zegt("oorfout", {"nr": nr, "fout": "gestopt"})
	gelijk([Oor.nu, Oor.microfoon_open(), uit.size()], ["geen", false, 0], "geen poging, geen open microfoon")
	_zegt("uitslag", {"nr": nr, "keuze": 0, "zinnen": []})
	gelijk(uit.size(), 0, "wat daarna nog komt telt niet")
	_zegt("geladen", {"draden": 4})
	gelijk([Oor.kan(), Oor.draden], [true, 4], "opnieuw geladen")
	Oor.uitslag.disconnect(b)
	_eind()

func test_app_even_weg() -> void:
	_begin()
	var nr := Oor.luister(["Hoi."])
	_zegt("microfoon", {"nr": nr, "stand": "open"})
	_zegt("afgebroken")
	gelijk([Oor.nu, Oor.microfoon_open()], ["klaar", false], "de microfoon is los")
	# ook tussen twee beurten: de microfoon stond nog open, de pagina sloot hem
	Oor._los_over = 20.0
	_zegt("afgebroken")
	gelijk(Oor.microfoon_open(), false, "de volgende beurt vraagt weer een tik")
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
