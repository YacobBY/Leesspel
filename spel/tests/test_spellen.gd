# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Meer spellen naast elkaar: niets raakt kwijt, ook niet bij een afgebroken overgang, een kapotte index of een raar bestand; en de bladen erbij.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780)]
const OUD := '{"versie":2,"plek":"vijver","tas":["koek"],"vlaggen":{"was:markt":true,"lint:markt":true},"verhaal":{"aflevering":"aflevering1","speler":"vos","zaad":4294967295},"boek":{"dagen":{"2026-12-01":{"gelezen":4}}},"instellingen":{"muziek":false}}'
static var _nr := 0

## Een leeg toestel, met misschien een spel van vroeger.
func _toestel(oud := "") -> void:
	_nr += 1
	Spellen.wortel = "user://toestel%d/spellen/" % _nr
	Spellen.oud = "user://toestel%d/spel.json" % _nr
	DirAccess.make_dir_recursive_absolute("user://toestel%d" % _nr)
	if oud != "": _leg(Spellen.oud, oud)
	_start()

func _start() -> void: Staat.open_spel(Spellen.begin())

func _klaar() -> void:
	Spellen.wortel = "user://spellen/"
	Spellen.oud = "user://spel.json"
	_start()

func _leg(pad: String, t: String) -> void:
	DirAccess.make_dir_recursive_absolute(pad.get_base_dir())
	var f := FileAccess.open(pad, FileAccess.WRITE)
	f.store_string(t)
	f.close()

func _speel(dier: String, plek: String) -> void:
	Staat.verhaal = {"aflevering": "aflevering1", "speler": dier, "zaad": 3, "begonnen": true, "intro": true}
	Staat.plek = plek
	Staat.zet("was:" + plek)
	Staat.bewaar()

func _namen() -> Array: return Spellen.lijst().map(func(r: Dictionary) -> String: return Spellen.naam_van(r))

func _tik(h: Hoofd, naam: String) -> void:
	var b := (h.blad() if h.blad() != null else h.scherm).find_child(naam, true, false) as Button
	waar(b != null and not b.disabled, "knop " + naam)
	if b != null: b.pressed.emit()

# ------------------------------------------------------------------ de overgang

func test_het_spel_van_vroeger_gaat_mee() -> void:
	_toestel(OUD)
	gelijk([Staat.plek, Staat.tas, Staat.verhaal["zaad"], Staat.instelling("muziek"), Spellen.nu], ["vijver", ["koek"], 4294967295, false, "eerste"], "alles is er")
	gelijk(FileAccess.get_file_as_string(Spellen.oud), OUD, "en het oude bestand staat er nog")
	gelijk(Staat.map(), Spellen.wortel + "eerste/", "de map van dit spel")
	waar(not Spellen.te_kiezen(), "nog niets te kiezen")
	Staat.plek = "haven"
	Staat.bewaar()
	_start()
	gelijk([Staat.plek, Spellen.lijst().size()], ["haven", 1], "de tweede keer niet nog eens overnemen")
	_klaar()

func test_de_overgang_brak_af() -> void:
	for half: Array in [["spel.json.nieuw", OUD.left(60)], ["spel.json", ""], ["spel.json", OUD.left(80)]]:
		_nr += 1
		Spellen.wortel = "user://toestel%d/spellen/" % _nr
		Spellen.oud = "user://toestel%d/spel.json" % _nr
		_leg(Spellen.oud, OUD)
		_leg(Spellen.wortel + "eerste/" + half[0], half[1])           # het toestel ging uit, midden in het schrijven; er is nog geen index
		_start()
		gelijk([Staat.plek, Staat.tas], ["vijver", ["koek"]], "opnieuw overgenomen na %s" % [half])
		gelijk(Spellen.lijst().size(), 1, "een spel")
	_klaar()

func test_overnemen_lukt_niet() -> void:
	_nr += 1
	Spellen.wortel = "user://toestel%d/dicht/spellen/" % _nr
	Spellen.oud = "user://toestel%d/spel.json" % _nr
	_leg(Spellen.oud, OUD)
	_leg("user://toestel%d/dicht" % _nr, "hier staat een bestand in de weg")
	verwacht_fout()
	_start()
	gelijk([Staat.plek, Staat.bestand], ["vijver", Spellen.oud], "dan spelen we in het oude bestand verder")
	Staat.plek = "haven"
	waar(Staat.bewaar() and FileAccess.get_file_as_string(Spellen.oud).contains("haven"), "en dat bewaart gewoon")
	gelijk(Staat.map(), "user://toestel%d/" % _nr, "met een map")
	_klaar()

func test_een_kapotte_index() -> void:
	_toestel()
	Spellen.nieuw("Sam")
	_speel("hond", "markt")
	Spellen.nieuw("Noor")
	_speel("poes", "haven")
	Spellen.kopieer(Spellen.nu)
	var voor := _namen()
	voor.sort()
	for t: String in ["", "{", "[]", '{"spellen":[1]}', '{"nu":[],"spellen":{"../weg":{},"x":3}}', '{"nu":"er_niet","spellen":{}}']:
		_leg(Spellen.wortel + "index.json", t)
		_start()
		var na := _namen()
		na.sort()
		gelijk(na, voor, "de mappen vertellen het zelf na %s" % t)
		waar(Staat.bezig(), "en er loopt er een")
	gelijk(Spellen.lijst().filter(func(r: Dictionary) -> bool: return r["kopie"]).size(), 1, "de kopie is nog een kopie")
	DirAccess.remove_absolute(Spellen.wortel + "index.json")
	_start()
	gelijk(_namen().size(), 3, "ook zonder index")
	_klaar()

func test_een_kapot_spel_houdt_de_rest_niet_op() -> void:
	_toestel()
	Spellen.nieuw("Sam")
	_speel("hond", "markt")
	var sam := Spellen.nu
	Spellen.nieuw("Noor")
	_speel("poes", "haven")
	_leg(Spellen.bestand(sam), '{"plek":"mar')
	waar(not Spellen.kies(sam), "er is niet in te spelen")
	gelijk([Staat.plek, Spellen.lijst()[1]["stuk"]], ["haven", true], "het andere loopt door, en dit staat er als stuk")
	gelijk(FileAccess.get_file_as_string(Spellen.bestand(sam)), '{"plek":"mar', "en er is niet overheen geschreven")
	_leg(Spellen.bestand(Spellen.nu), "")                                 # en nu ook het spel dat liep
	_start()
	waar(not Staat.bezig() and Spellen.lijst().size() == 2, "een leeg spel, en de twee kapotte blijven liggen")
	_leg(Spellen.bestand(sam) + ".nieuw", OUD)                            # afgebroken tussen schrijven en omdopen
	DirAccess.remove_absolute(Spellen.wortel + "index.json")
	_start()
	gelijk(Staat.plek, "vijver", "dan telt het nieuwe")
	_klaar()

# ------------------------------------------------------------------ naast elkaar

func test_elk_kind_zijn_eigen_spel() -> void:
	_toestel(OUD)
	Staat.stel_in("grote_letters", true)
	Staat.stel_in("geluid", false)
	var eerste := Spellen.nu
	var kreeg := []
	var hoor := func(n: String, w: Variant) -> void: if n == "geluid": kreeg.append(w)
	Staat.instelling_veranderd.connect(hoor)
	waar(Spellen.nieuw("Sam") != "", "erbij")
	gelijk([Staat.plek, Staat.tas, Staat.boek, Staat.wie], ["", [], {}, {"naam": "Sam"}], "een nieuw spel is leeg")
	gelijk([Staat.instelling("geluid"), Staat.instelling("grote_letters")], [false, null], "het geluid is van het toestel, grote letters zijn van het kind")
	_speel("hond", "molen")
	Kleren.geef("strohoed")
	Kleren.draag("speler", "hoofd", "strohoed")
	Staat.bewaar()
	Staat.stel_in("geluid", true)
	waar(Spellen.kies(eerste), "terug")
	gelijk([Staat.plek, Staat.verhaal["speler"], Staat.instelling("grote_letters"), Staat.instelling("geluid")], ["vijver", "vos", true, false], "alles zoals het was")
	gelijk(kreeg, [false, true, false], "en het geluid hoort het")
	gelijk(Kleren.draagt("speler"), Kleren.BEGIN["speler"], "ook de kleren zijn van dit kind")
	var r: Dictionary = Spellen.lijst()[1]
	gelijk([r["naam"], r["dier"], r["plek"], r["draagt"].get("hoofd")], ["Sam", "hond", "molen", "strohoed"], "Sam staat in het overzicht zoals hij gekleed is")
	Staat.instelling_veranderd.disconnect(hoor)
	_start()
	gelijk([Staat.plek, Spellen.lijst().size()], ["vijver", 2], "ook na sluiten en terugkomen")
	_klaar()

func test_een_kopie_blijft_zoals_hij_is() -> void:
	_toestel(OUD)
	_leg(Staat.map() + "plak/aflevering1_1.png", "foto")
	_leg(Staat.map() + "verhaal_aflevering2.json", "{}")
	var hier := Spellen.nu
	var k := Spellen.kopieer(hier)
	gelijk([Spellen.nu, FileAccess.get_file_as_string(Spellen.map(k) + "plak/aflevering1_1.png")], [hier, "foto"], "je speelt gewoon verder, en de hele map is mee")
	Staat.plek = "haven"
	Staat.bewaar()
	waar(Spellen.lijst()[1]["kopie"] and Spellen.lijst()[1]["plek"] == "vijver", "de kopie staat nog bij de vijver")
	gelijk(_namen(), ["Vos", "Vos 2"], "met een eigen naam")
	waar(Spellen.kies(k), "terugzetten")
	gelijk([Staat.plek, Staat.verhaal["zaad"], Staat.wie], ["vijver", 4294967295, {"naam": "Vos 2"}], "verder bij de vijver, en het is nu een gewoon spel")
	gelijk(Spellen.lijst()[1]["plek"], "haven", "het andere spel is er ook nog")
	_klaar()

func test_weggooien_kan_terug() -> void:
	_toestel(OUD)
	Spellen.nieuw("Sam")
	_speel("hond", "molen")
	var sam := Spellen.nu
	Spellen.gooi_weg(sam)
	gelijk([Spellen.nu, Staat.plek, _namen()], ["eerste", "vijver", ["Vos"]], "het vorige spel gaat verder")
	Spellen.gooi_weg("eerste")
	waar(not Staat.bezig() and Spellen.lijst().is_empty(), "alles weg: een leeg spel")
	_start()
	waar(not Staat.bezig() and Spellen.bak().size() == 2, "het spel van vroeger komt niet stiekem terug, en in de bak liggen er twee")
	waar(Spellen.zet_terug(sam) and Spellen.kies(sam), "Sam is terug")
	gelijk(Staat.plek, "molen", "waar hij was")
	Spellen.leeg_bak()
	gelijk([Spellen.bak().size(), FileAccess.file_exists(Spellen.oud), DirAccess.dir_exists_absolute(Spellen.map("eerste"))], [0, false, false], "de bak leeg is echt weg")
	for i in Spellen.BAK + 3:
		Spellen.nieuw("Kind")
		_speel("poes", "markt")
		Spellen.gooi_weg(Spellen.nu)
	gelijk([Spellen.bak().size(), _namen()], [Spellen.BAK, ["Sam"]], "er blijven er acht liggen")
	_klaar()

func test_een_kopie_wordt_nooit_vanzelf_het_spel() -> void:
	_toestel()
	Spellen.nieuw("Sam")
	_speel("hond", "markt")
	var sam := Spellen.nu
	var k := Spellen.kopieer(sam)
	var was := FileAccess.get_file_as_string(Spellen.bestand(k))
	Spellen.gooi_weg(sam)
	waar(not Staat.bezig() and Spellen.nu != k, "alleen een kopie over: een leeg spel staat klaar")
	gelijk([Spellen.lijst().size(), Spellen.lijst()[0]["kopie"], Spellen.te_kiezen()], [1, true, true], "en de kopie staat in de lijst")
	DirAccess.remove_absolute(Spellen.wortel + "index.json")
	_start()
	waar(Spellen.nu != k, "ook zonder index begint het niet in de kopie")
	_speel("vos", "haven")
	gelijk(FileAccess.get_file_as_string(Spellen.bestand(k)), was, "de kopie is nog precies zoals hij was")
	waar(Spellen.kies(k) and Staat.plek == "markt", "zelf kiezen kan wel")
	_klaar()

func test_een_spel_dat_hier_nog_niet_kan() -> void:
	for t: String in ['{"versie":2,"wie":{"naam":"Noor"},"plek":"markt","vlaggen":{"a":true},"verhaal":{"aflevering":"aflevering99","speler":"poes"}}', '{"versie":99,"wie":{"naam":"Noor"},"plek":"markt","vlaggen":{"a":true},"verhaal":{"aflevering":"aflevering1","speler":"poes"},"later":{"x":[1]}}']:
		_toestel()
		Spellen.nieuw("Sam")
		_speel("hond", "markt")
		var sam := Spellen.nu
		var id := Spellen.zet_erbij(Spellen.uit_bestand(JSON.stringify({"soort": "leesspel", "versie": 1, "spellen": [{"wanneer": 4000000000, "tekst": {"spel.json": t}}]}))["spellen"][0])
		var was := FileAccess.get_file_as_string(Spellen.bestand(id))
		gelijk([Spellen.waar(Spellen.lijst()[1]), Spellen.kies(id), Spellen.nu], ["Nog niet hier.", false, sam], "het staat erbij, en is niet te spelen")
		Spellen.gooi_weg(sam)
		waar(not Staat.bezig() and Spellen.nu != id, "het wordt ook niet vanzelf het spel")
		DirAccess.remove_absolute(Spellen.wortel + "index.json")
		_leg(Spellen.oud, OUD)
		_start()
		waar(Spellen.nu != id and FileAccess.get_file_as_string(Spellen.bestand(id)) == was, "ook niet na herladen, en er is niets aan veranderd")
	_klaar()

func test_een_naam_zonder_dier_blijft() -> void:
	_toestel(OUD)
	Spellen.nieuw("Bo")
	var bo := Spellen.nu
	Spellen.nieuw("Zus")
	waar("Bo" in _namen() and _namen().size() == 3 and _namen()[0] == "Zus" and Spellen.nu != bo, "Bo koos nog geen dier, maar het is zijn spel")
	Spellen.nieuw("bo")
	gelijk(_namen()[0], "bo 2", "nog een Bo heet anders")
	_klaar()

## Het oude raam stond nog open toen de nieuwe versie alles overnam, en speelde door.
func test_een_oud_raam_speelde_door() -> void:
	var later := OUD.replace("vijver", "bakkerij")
	_toestel(OUD)
	_leg(Spellen.oud + ".later", later)
	_start()
	gelijk([Staat.plek, Spellen.lijst().size(), Spellen.bak().size(), Spellen.bak()[0]["plek"]], ["bakkerij", 1, 1, "vijver"], "hier was nog niets gebeurd: verder waar het kind was")
	waar(not FileAccess.file_exists(Spellen.oud + ".later"), "een keer")
	Staat.plek = "molen"
	Staat.bewaar()
	_leg(Spellen.oud + ".later", OUD.replace("vijver", "haven"))
	_start()
	gelijk([Staat.plek, _namen(), Spellen.lijst()[1]["plek"]], ["molen", ["Vos", "Vos 2"], "haven"], "hier is ook gespeeld: het komt ernaast")
	_leg(Spellen.oud + ".later", OUD.replace("vijver", "haven"))
	_start()
	gelijk(_namen().size(), 2, "hetzelfde niet nog eens")
	for t: String in ["", "{", '{"versie":2,"instellingen":{"muziek":false}}']:
		_leg(Spellen.oud + ".later", t)
		_start()
		gelijk([_namen().size(), Staat.plek, FileAccess.file_exists(Spellen.oud + ".later")], [2, "molen", false], "niets aan: %s" % t)
	_toestel()
	_leg(Spellen.oud + ".later", later)
	_start()
	gelijk([Staat.plek, DirAccess.get_directories_at(Spellen.wortel).size()], ["bakkerij", 1], "er was hier nog geen spel")
	_klaar()

func test_wat_het_dier_draagt() -> void:
	_toestel(OUD)
	waar(not Spellen.lijst()[0].has("draagt"), "nooit iets gekozen: dan zijn gewone kleren")
	for d: Dictionary in [{"hals": 5}, {"hals": 5, "hoofd": "strohoed", "<b>": "x"}, {"hoofd": "bestaat/niet"}]:
		var t: Dictionary = JSON.parse_string(OUD)
		t["boek"] = {"kleren": {"draagt": {"speler": d}, "heeft": 7}}
		var r := Spellen._regel_uit(JSON.stringify(t), 0)
		gelijk([r["stuk"], r["draagt"].has("hals"), r["draagt"].get("hoofd", "")], [false, false, d.get("hoofd", "")], str(d))
		(load("res://schermen/spellen/speldier.gd") as GDScript).new(r).free()
	_klaar()

func test_hoogstens_acht_en_geen_lege() -> void:
	_toestel()
	for i in 20:
		Spellen.nieuw("Kind")
		if i % 2: _speel("vos", "markt")                      # de andere keren kwam het kind niet verder dan zijn naam
	gelijk([Spellen.lijst().size(), Spellen.is_vol(), Spellen.nieuw("Sam"), Spellen.kopieer(Spellen.nu)], [8, true, "", ""], "vol is vol")
	gelijk(_namen().duplicate().filter(func(n: String) -> bool: return _namen().count(n) > 1), [], "allemaal een andere naam")
	waar(FileAccess.file_exists(Staat.bestand) and Staat.bezig(), "en het spel loopt nog")
	_toestel(OUD)
	Spellen.nieuw("")                                            # geen naam en niets gedaan
	Spellen.kies("eerste")
	gelijk(DirAccess.get_directories_at(Spellen.wortel).size(), 1, "een leeg spel zonder naam blijft niet slingeren")
	_klaar()

func test_het_andere_raam_schrijft_niet_meer() -> void:
	_toestel(OUD)
	Brug.ontvang('{"soort":"elders"}')
	Staat.plek = "haven"
	waar(not Staat.bewaar() and FileAccess.get_file_as_string(Staat.bestand).contains("vijver"), "dicht")
	gelijk([Spellen.nieuw("Sam"), Spellen.kopieer("eerste")], ["", ""], "ook geen nieuw spel")
	Staat.dicht = false
	Brug.ontvang('{"soort":"opslag","goed":false}')
	waar(Spellen.vol, "de pagina zegt dat het niet past")
	Brug.ontvang('{"soort":"opslag","goed":true}')
	waar(not Spellen.vol, "en dat het weer gaat")
	_klaar()

func test_dagen_en_namen() -> void:
	var nu := int(Time.get_unix_time_from_datetime_string("2026-12-22T00:30:00"))       # in Nederland is het dan half twee
	for g: Array in [["2026-12-21T23:30:00", "vandaag"], ["2026-12-21T22:30:00", "gisteren"], ["2026-12-19T12:00:00", "zaterdag"], ["2026-12-16T12:00:00", "woensdag"], ["2026-12-15T12:00:00", "15 december"], ["2027-01-01T12:00:00", "vandaag"]]:
		gelijk(Spellen.dag_van(int(Time.get_unix_time_from_datetime_string(g[0])), nu, 60), g[1], g[0])
	for g: Array in [["  Sam ", "Sam"], ["a<b>\n[url]", "aburl"], ["Zoë-Ann", "Zoë-Ann"], ["", ""], ["Abcdefghijklmnopq", "Abcdefghijklm"], ["R2  D2", "R2 D2"], ["\U01F4A9\u540D", ""], ["<img src=x>", "img srcx"], ["a".repeat(20000), "a".repeat(13)]]: gelijk(Spellen.nette_naam(g[0]), g[1], g[0])

# ------------------------------------------------------------------ naar een bestand en terug

func test_mee_naar_een_ander_toestel() -> void:
	_toestel(OUD)
	_leg(Staat.map() + "verhaal_aflevering2.json", '{"plek":"grot"}')
	var foto := PackedByteArray(range(256))
	Spellen.schrijf_bytes(Staat.map() + "plak/aflevering1_1.png", foto)
	Spellen.nieuw("Sam")
	_speel("hond", "molen")
	var tekst := Spellen.als_bestand(Spellen.lijst().map(func(r: Dictionary) -> String: return r["id"]))
	_toestel()                                                   # de tablet
	Spellen.nieuw("Sam")
	_speel("poes", "strand")
	var u := Spellen.uit_bestand(tekst)
	gelijk([u["fout"], u["spellen"].map(func(r: Dictionary) -> String: return Spellen.naam_van(r))], ["", ["Sam", "Vos"]], "wat erin zit")
	gelijk(Spellen.lijst().size(), 1, "kijken verandert niets")
	var ids: Array = u["spellen"].map(Spellen.zet_erbij)
	gelijk([Spellen.lijst().size(), Staat.plek], [3, "strand"], "erbij, en het spel dat liep loopt nog")
	waar("Sam 2" in _namen(), "twee keer Sam heet anders")
	waar(Spellen.kies(ids[1]), "in Vos verder")
	gelijk([Staat.plek, Staat.tas, Staat.verhaal["zaad"], FileAccess.get_file_as_bytes(Staat.map() + "plak/aflevering1_1.png") == foto, FileAccess.get_file_as_string(Staat.map() + "verhaal_aflevering2.json")],
		["vijver", ["koek"], 4294967295, true, '{"plek":"grot"}'], "met alles wat in de map lag")
	gelijk(u["spellen"].map(Spellen.zet_erbij), ["er al", "er al"], "hetzelfde bestand nog eens doet niets")
	_klaar()

func test_een_raar_bestand_verandert_niets() -> void:
	_toestel(OUD)
	var goed := Spellen.als_bestand(["eerste"])
	var voor := DirAccess.get_directories_at(Spellen.wortel)
	for g: Array in [["", "vreemd"], ["hoi", "vreemd"], [goed.left(goed.length() / 2), "vreemd"], [OUD, "vreemd"], ["[1]", "vreemd"], ['{"soort":"leesspel","versie":1,"spellen":[]}', "leeg"],
			['{"soort":"leesspel","versie":1,"spellen":[1,{},{"tekst":[]},{"tekst":{"spel.json":4}},{"tekst":{"spel.json":"{"}}]}', "leeg"], ['{"soort":"leesspel","versie":"x","spellen":[{}]}', "vreemd"],
			['{"soort":"leesspel","versie":9,"spellen":[]}', "nieuwer"], ['{"soort":["leesspel"],"versie":1,"spellen":[]}', "vreemd"]]:
		gelijk(Spellen.uit_bestand(g[0])["fout"], g[1], str(g[0]).left(60))
	var stout := {"soort": "leesspel", "versie": 1, "spellen": [{"wanneer": "x", "tekst": {"spel.json": '{"plek":"markt","wie":{"naam":["x"]},"vlaggen":[]}', "../../spel.json": "weg", "/etc/x.json": "a", "a/../b.json": "a", "goed.json": "{}", "x.gd": "a", "y.json": 3},
		"bytes": {".x.png": "aaaa", "plak/ok_1.png": "aGk=", "c.png": [1]}}]}
	var u := Spellen.uit_bestand(JSON.stringify(stout))
	var id := Spellen.zet_erbij(u["spellen"][0])
	var er := Spellen._bestanden(Spellen.map(id))
	er.sort()
	gelijk(er, ["goed.json", "plak/ok_1.png", "spel.json"], "alleen paden die mogen")
	gelijk([FileAccess.get_file_as_string(Spellen.oud), DirAccess.get_directories_at(Spellen.wortel).size()], [OUD, voor.size() + 1], "en nergens anders")
	waar(Spellen.kies(id), "er is in te spelen")
	gelijk(Staat.plek, "markt", "en wat klopt is er")
	_klaar()

# ------------------------------------------------------------------ de bladen

func test_de_titel_vraagt_en_bewaart() -> void:
	_toestel()
	var h := await hoofd()
	waar(not h.stand()["knoppen"].has("mijn_dier"), "nog geen spel: geen knop")
	_speel("vos", "molen")
	await h.ga("titel")
	_tik(h, "opnieuw")
	await beelden(2)
	_tik(h, "ja")
	await beelden(2)
	gelijk(h.stand()["blad"], "naam", "een naam")
	for l: String in ["s", "a", "m", "x", "wis"]: _tik(h, "letter_" + l)
	gelijk(h.stand()["naam"], "Sam", "getypt")
	_tik(h, "klaar")
	await beelden(3)
	gelijk([h.stand()["blad"], Staat.wie["naam"], _namen()], ["kiesdier", "Sam", ["Sam", "Vos"]], "en het nieuwe spel begint, naast het oude")
	h.blad().klaar.emit({})
	await beelden(3)
	gelijk(h.naam, "titel", "toch niet: terug")
	waar(h.stand()["knoppen"].has("mijn_dier") and h.stand()["knoppen"].has("speel"), "nu valt er te kiezen")
	_tik(h, "mijn_dier")
	await beelden(3)
	gelijk(h.stand()["blad"], "spellen", "mijn spellen")
	_tik(h, "spel_" + Spellen.lijst()[1]["id"])
	await beelden(8)
	gelijk([h.naam, Staat.plek], ["wereld", "molen"], "een tik en het verhaal van Vos gaat verder")
	h.stop_verhaal()
	ruim_op()
	_klaar()

func test_nee_laat_een_kopie_in_de_bak() -> void:
	_toestel()
	var h := await hoofd()
	_speel("vos", "molen")
	await h.ga("titel")
	_tik(h, "opnieuw")
	await beelden(2)
	_tik(h, "nee")
	gelijk(Staat.plek, "molen", "een keer tikken doet nog niets")
	_tik(h, "nee_ja")
	await beelden(3)
	gelijk([Staat.plek, h.stand()["blad"], Spellen.lijst().size(), Spellen.bak()[0]["plek"]], ["", "kiesdier", 0, "molen"], "opnieuw, en het oude is nog te halen")
	h.stop_verhaal()
	ruim_op()
	_klaar()

func test_weggooien_vraagt_twee_losse_tikken() -> void:
	_toestel(OUD)
	Spellen.nieuw("Sam")
	_speel("hond", "molen")
	Spellen.gooi_weg("eerste")
	var h := await hoofd()
	_speel("hond", "molen")
	h.leg_op("ouder", {})
	await beelden(2)
	waar(NogEens.TEL_MS >= 500 and NogEens.ZEKER_S > NogEens.TEL_MS / 1000.0, "er is tijd voor")
	Hoofd.rust = false
	_tik(h, "bak_leeg")
	_tik(h, "bak_leeg_ja")
	_tik(h, "bak_leeg_ja")
	gelijk(Spellen.bak().size(), 1, "een dubbele tik gooit niets weg")
	var k := h.blad().find_child("bak_leeg_ja", true, false) as Button
	k.get_node("NogEens")._process(NogEens.ZEKER_S)
	gelijk([str(k.name), k.text, k.has_theme_color_override("font_color")], ["bak_leeg", "Gooi ze echt weg", false], "wie zich bedenkt heeft weer de gewone knop")
	_tik(h, "bak_leeg")
	k.get_node("NogEens")._ms -= NogEens.TEL_MS
	_tik(h, "bak_leeg_ja")
	await beelden(2)
	gelijk(Spellen.bak().size(), 0, "twee losse tikken wel")
	_tik(h, "wis")
	_tik(h, "wis_ja")
	gelijk(Staat.plek, "molen", "\"Wis dit spel\" ook niet met een dubbele tik")
	Hoofd.rust = true
	ruim_op()
	_klaar()

func test_mijn_spellen() -> void:
	_toestel(OUD)
	Spellen.nieuw("Sam")
	_speel("hond", "molen")
	var h := await hoofd()
	_speel("hond", "molen")
	await h.ga("titel")
	waar(h.scherm._strook.knop["tekst"] == "Verder als Sam", "met meer spellen zegt de grote knop van wie het is")
	_tik(h, "mijn_dier")
	await beelden(3)
	gelijk(h.stand()["blad"], "spellen", "je dier: mijn spellen")
	_tik(h, "meer_" + Spellen.nu)
	await beelden(2)
	_tik(h, "ander_dier")
	await beelden(2)
	_tik(h, "dier_poes")
	await beelden(3)
	gelijk([Staat.boek["speler"], h.stand()["blad"], h.stand()["spel"]], ["poes", "spellen", Spellen.nu], "een ander dier kan ook hier")
	_tik(h, "lijst")
	_tik(h, "meer_eerste")
	await beelden(2)
	_tik(h, "kopie")
	await beelden(4)
	var k: Dictionary = Spellen.lijst().filter(func(r: Dictionary) -> bool: return r["kopie"])[0]
	_tik(h, "spel_" + k["id"])
	await beelden(2)
	waar(h.stand()["blad"] == "spellen" and h.stand()["knoppen"].has("verder_spel"), "een kopie begint niet zomaar")
	_tik(h, "weg_spel")
	gelijk(Spellen.lijst().size(), 3, "een keer: nog niets weg")
	_tik(h, "weg_ja")
	await beelden(2)
	gelijk([Spellen.lijst().size(), Spellen.bak().size()], [2, 1], "de tweede keer wel")
	_tik(h, "meer_eerste")
	await beelden(2)
	_tik(h, "andere_naam")
	await beelden(2)
	for l: String in ["n", "o", "o", "r"]: _tik(h, "letter_" + l)
	_tik(h, "klaar")
	await beelden(2)
	gelijk(_namen(), ["Sam", "Noor"], "een andere naam")
	h.terug()
	h.terug()
	await beelden(6)
	gelijk([h.naam, h.blad()], ["titel", null], "terug sluit alles")
	ruim_op()
	_klaar()

## Wie een spel wil meenemen zoekt dat bij het spel zelf, niet alleen bij "Voor grote mensen".
func test_een_spel_naar_een_bestand_vanaf_zijn_eigen_blad() -> void:
	_toestel(OUD)
	Spellen.nieuw("Sam")
	_speel("hond", "molen")
	var h := await hoofd()
	_speel("hond", "molen")
	await h.ga("titel")
	h.leg_op("spellen", {})
	await beelden(4)
	_tik(h, "meer_eerste")
	await beelden(2)
	Brug.verstuurd.clear()
	_tik(h, "in_bestand")
	var b: Dictionary = Brug.verstuurd[-1] if not Brug.verstuurd.is_empty() else {}
	gelijk([b.get("soort"), b.get("naam")], ["naar_bestand", Spellen.bestandsnaam()], "de pagina krijgt een bestand")
	var u := Spellen.uit_bestand(str(b.get("tekst", "")))
	gelijk([u["fout"], u["spellen"].map(func(r: Dictionary) -> String: return Spellen.naam_van(r))], ["", ["Vos"]], "met alleen dit spel erin")
	Brug.bericht.emit("naar_bestand", {"hoe": "gedownload"})
	gelijk([h.stand()["tekst"], Spellen.lijst().size()], ["Klaar. Het bestand staat bij de downloads.", 2], "het blad zegt waar het is, en er is niets veranderd")
	h.terug()
	h.terug()
	await beelden(4)
	ruim_op()
	_klaar()

## Als app op het toestel: het vak staat er pas als de pagina zegt hoe het hier kan, en alleen Chromium krijgt een knop.
func test_als_app_op_het_toestel() -> void:
	_toestel(OUD)
	var h := await hoofd()
	await h.ga("titel")
	Brug.verstuurd.clear()
	h.leg_op("ouder", {})
	await beelden(4)
	var vak: Control = h.blad()._thuis.get_parent()
	waar(not vak.visible, "de pagina zei nog niets: geen vak")
	waar(Brug.verstuurd.any(func(b: Dictionary) -> bool: return b["soort"] == "thuis"), "het blad vraagt het de pagina")
	Brug.bericht.emit("thuis", {"hoe": "chromium", "kan": true})
	await beelden(2)
	waar(vak.visible and h.blad().find_child("zet_thuis", true, false) != null, "Chromium: een knop")
	_tik(h, "zet_thuis")
	gelijk(Brug.verstuurd[-1]["soort"], "zet_thuis", "de tik gaat naar de pagina")
	Brug.bericht.emit("thuis", {"hoe": "chromium", "kan": false})
	await beelden(2)
	waar(vak.visible and h.blad().find_child("zet_thuis", true, false) == null, "de browser laat het ons niet vragen: dan staat er hoe het in het menu gaat")
	Brug.bericht.emit("thuis", {"hoe": "ios", "kan": false})
	await beelden(2)
	waar((h.blad()._thuis.get_child(1) as Label).text.contains("deel-knopje"), "een iPhone: via het deel-knopje")
	Brug.bericht.emit("thuis", {"hoe": "thuis", "kan": false})
	await beelden(2)
	waar(not vak.visible, "het staat er al: geen vak")
	h.terug()
	await beelden(4)
	ruim_op()
	_klaar()

func test_de_bladen_passen() -> void:
	for maat in MATEN:
		_toestel(OUD)
		Spellen.nieuw("Wwwwwwwwww")
		_speel("hond", "sterrenwacht")
		var bestand := Spellen.als_bestand(["eerste", Spellen.nu])
		var h := await hoofd(maat)
		_speel("hond", "sterrenwacht")
		await h.ga("titel")
		await beelden(3)
		past(h, "titel %s" % maat)
		_groot(h, "titel %s" % maat)
		_tik(h, "opnieuw")
		await beelden(3)
		past(h, "vraagje %s" % maat)
		h.terug()
		for b: Array in [["naam", {}], ["spellen", {}], ["bestand", {"wat": "heen"}], ["bestand", {"wat": "terug", "tekst": bestand}], ["bestand", {"wat": "terug", "fout": "groot"}]]:
			h.leg_op(b[0], b[1])
			await beelden(4)
			_groot(h, "%s %s" % [b, maat])
			if b[0] == "naam": past(h, "naam %s" % maat)
			if b[0] == "spellen":
				_tik(h, "meer_eerste")
				await beelden(3)
				past(h, "een spel %s" % maat)
				_groot(h, "een spel %s" % maat)
				h.terug()
			h.terug()
			await beelden(2)
			waar(h.blad() == null, "%s gaat dicht" % b[0])
		ruim_op()
	_klaar()

func _groot(h: Hoofd, wat: String) -> void:
	var s := h.stand()["knoppen"] as Dictionary
	for n: String in s: if h.blad() != null or n in ["verder", "opnieuw", "foto", "mijn_dier", "ouder"]: waar(s[n][2] >= 42.0 and s[n][3] >= 44.0, "%s: %s is groot genoeg: %s" % [wat, n, s[n]])

func test_erbij_zetten_met_knoppen() -> void:
	_toestel(OUD)
	Spellen.nieuw("Sam")
	_speel("hond", "molen")
	var t := Spellen.als_bestand(["eerste", Spellen.nu])
	_toestel()
	var h := await hoofd()
	h.leg_op("ouder", {})
	await beelden(2)
	Brug.ontvang(JSON.stringify({"soort": "bestand", "tekst": t}))
	await beelden(3)
	gelijk(h.stand()["blad"], "bestand", "het laat zien wat erin zit")
	gelijk(Spellen.lijst().size(), 0, "nog niets erbij")
	_tik(h, "erbij_1")
	await beelden(2)
	gelijk(_namen(), ["Vos"], "een")
	_tik(h, "erbij_alles")
	await beelden(4)
	gelijk(_namen().size(), 2, "allemaal, en Vos niet dubbel")
	ruim_op()
	_klaar()

## Een kind dat overal op tikt, op de titel en in alle bladen. Alleen de bak leegmaken doet het hier niet: dat is van een groot mens.
func test_overal_op_tikken_raakt_niets_kwijt() -> void:
	var geraakt := {}
	for zaad in 3:
		_toestel(OUD)
		for g: Array in [["Sam", "hond", "molen"], ["Noor", "poes", "haven"]]:
			Spellen.nieuw(g[0])
			_speel(g[1], g[2])
		var h := await hoofd()
		_speel("poes", "haven")                                  # hoofd() begon een nieuw verhaal
		await h.ga("titel")
		var dobbel := RandomNumberGenerator.new()
		dobbel.seed = zaad
		for i in 150:
			var k: Array = h.stand()["knoppen"].keys().filter(func(n: String) -> bool: return not n.begins_with("bak_leeg"))
			if dobbel.randf() < 0.3: k = k.filter(func(n: String) -> bool: return n in ["weg_spel", "weg_ja", "nee", "nee_ja"] or n.begins_with("meer_") or n in ["mijn_dier", "spellen", "opnieuw"])      # graag daar waar iets weg kan
			var top: Scherm = h.blad() if h.blad() != null else h.scherm
			var b := top.find_child(k[dobbel.randi() % k.size()], true, false) as Button if not k.is_empty() else null
			if b != null and dobbel.randf() > 0.1:
				geraakt[str(b.name).get_slice("_s1", 0)] = int(geraakt.get(str(b.name).get_slice("_s1", 0), 0)) + 1
				b.pressed.emit()
			else: h.terug()
			await beelden(3)
			if h.naam != "titel" or Verhaal.nu != null:
				h.stop_verhaal()
				await beelden(1)
				await h.ga("titel")
		var plekken := {}
		for id in DirAccess.get_directories_at(Spellen.wortel): plekken[Spellen._woorden(Spellen._lees(id)).get("plek", "")] = true
		for p: String in ["vijver", "molen", "haven"]: waar(plekken.has(p), "%d: het spel bij %s is er nog; er zijn %s" % [zaad, p, plekken.keys()])
		waar(Spellen.lijst().size() <= Spellen.HOOGSTENS, "%d: hoogstens acht" % zaad)
		ruim_op()
	for n: String in ["weg_ja", "kopie", "nieuw_spel", "verder_spel"]: waar(geraakt.has(n), "%s is ook geraakt: %s" % [n, geraakt])
	_klaar()

func test_het_potloodje() -> void:
	_toestel(OUD)
	var h := await hoofd()
	var p: Potlood = h.find_children("*", "Potlood", true, false)[0] if not h.find_children("*", "Potlood", true, false).is_empty() else null
	for c in h.get_children(): if c is Potlood: p = c
	await h.ga("wereld", {"plek": "vijver"})
	Staat.plek = "vijver"
	Staat.bewaar()
	var b := h.leg_op("gesprek", {"zin": "Hoi."})
	p._process(0.1)
	waar(not p.schrijft(), "niet als er iets te lezen ligt")
	b.klaar.emit({})
	await beelden(2)
	p._process(0.1)
	waar(not p.schrijft(), "niet meteen: misschien zegt er nog iemand iets")
	p._process(Potlood.STIL_S)
	waar(p.schrijft() and p.visible, "een nieuwe plek: het schrijft")
	for i in 30: p._process(0.1)
	waar(not p.schrijft(), "en het is weer weg")
	Staat.plek = "haven"
	Staat.bewaar()
	p._process(0.1)
	waar(not p.schrijft(), "hoogstens eens per minuut")
	p._process(60.0)
	p._process(0.1)
	waar(p.schrijft(), "daarna mag het weer")
	h.scherm.zeg("Hoi, ik ben er ook.", Rect2(100, 300, 20, 20))
	waar(not Potlood.rustig(), "niet als een dier in de wereld iets zegt")
	p._process(0.1)
	waar(not p.schrijft(), "dan houdt het meteen op")
	h.scherm._ballon = null
	for i in 9: p._process(0.1)
	waar(p.schrijft(), "en het komt terug, want niemand had het gezien")
	ruim_op()
	_klaar()
