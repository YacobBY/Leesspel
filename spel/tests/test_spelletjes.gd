# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De proef voor alle losse spelletjes samen: elke regel van elke los.json die er is. Eerst de regels zonder beeld (elke opgave die kan komen is goed en op te lossen),
## dan drie ronden echt uitgespeeld op een telefoon en een staande tablet. Daarna het blad Spelletjes zelf, en een spelletje midden in een verhaal, met het proefspel.

const TABLET := Vector2i(540, 720)
const ZADEN := 200
const MAX_MS := 40000                  ## zo lang mag een ronde duren, zonder overgangen; daarna hangt hij
## Zo heten vaste opgaven bij deze vormen; bij de andere is het gewoon `opgaven`.
const VAST := {"letterbord": "borden", "wolken": "woorden", "race": "hindernissen"}
const CADEAU := {"kleed": "vergiet", "zeg": ["x_cadeau", "knol", "blij", "De mutsen zijn op."]}
const NEP: Array[Dictionary] = [{"id": "bal", "vorm": "proefspel", "naam": "De bal", "regel": "Rol de bal in de mand.", "kop": "muis@komma", "na": "", "in": {"manden": 3, "goed": 2}, "pakketten": [], "cadeau": CADEAU,
	"hints": [["x_h1", "komma", "denkt", "Welke mand is het?"], ["x_h2", "komma", "neutraal", "Kijk eens goed."], ["x_h3", "komma", "blij", "Kijk, ik doe het voor."]]}]

## null (en een fout) als hij niet eens laadt: dan heeft spelen geen zin.
func script_van(s: Dictionary) -> GDScript:
	var scr: GDScript = load("res://schermen/%s/%s.gd" % [s["vorm"], s["vorm"]])
	if scr != null and scr.can_instantiate(): return scr
	fout("%s: het script laadt niet" % s["id"])
	return null

func test_elke_opgave_klopt() -> void:
	var zinnen := []
	for s: Dictionary in Oefening.lijst():
		var wat := str(s["id"])
		var scr := script_van(s)
		var r: GDScript = load("res://schermen/%s/regels.gd" % s["vorm"])
		if scr == null or r == null: continue
		gelijk(scr.call("keur", s["in"]), [], wat + ": keur()")
		var kan := {}
		for zaad in range(1, ZADEN + 1):
			var in_: Dictionary = s["in"].merged({"zaad": zaad, "ging": [], "letters": {}, "keer": zaad % 2})
			var o: Array = r.call("opgaven", in_)
			if str(o) != str(r.call("opgaven", in_)): fout("%s: zaad %d geeft twee keer iets anders" % [wat, zaad])
			if o.is_empty(): fout("%s: zaad %d geeft niets" % [wat, zaad])
			for een: Variant in o: kan[str(een)] = een
			var vast: Dictionary = _vast(s, o)
			var goed: Array = scr.call("keur", vast)
			if not goed.is_empty(): fout("%s: zaad %d geeft %s: %s" % [wat, zaad, o, goed])
			if (scr.call("los_op", vast) as Array).is_empty(): fout("%s: zaad %d is niet op te lossen: %s" % [wat, zaad, o])
			if meldingen.size() > 20: return
		waar(not kan.is_empty(), wat + ": er zijn opgaven")
		var alles: Array = kan.values().map(func(een: Variant) -> String: return _naam(een))
		waar(not (r.call("opgaven", s["in"].merged({"zaad": 1, "ging": alles})) as Array).is_empty(), wat + ": ook als het kind alles al kon")
		for z: Array in scr.call("teksten", s["in"]): zinnen.append("%s\t%s\t%s" % [wat, z[0], z[1]])
	zinnen.append_array((load("res://schermen/spelletjes/regels.gd") as GDScript).call("teksten").map(func(z: Array) -> String: return "blad\t%s\t%s" % z))
	_langs_de_toets(zinnen)

func _vast(s: Dictionary, o: Array) -> Dictionary:
	if s["vorm"] == "race": o = o.filter(func(x: Dictionary) -> bool: return x.has("wat")).map(func(x: Dictionary) -> String: return x["wat"])      # tussen de hindernissen wordt gejuicht
	return s["in"].merged({VAST.get(s["vorm"], "opgaven"): o}, true)
func _naam(een: Variant) -> String: return str(een.get("id", een)) if een is Dictionary else "%sx%s" % een if een is Array and een.size() == 2 and not een[1] is Array else str(een)

## Elke zin die eruit kan rollen langs de E4-toets, en wat er in los.json staat. Zonder node (dat is er in een proef altijd) zegt hij dat.
func _langs_de_toets(zinnen: Array) -> void:
	var pad := ProjectSettings.globalize_path("user://spelletjes.txt")
	var f := FileAccess.open(pad, FileAccess.WRITE)
	for z: String in zinnen: f.store_line(z)
	f.close()
	var zegt := []
	var code := OS.execute("node", [ProjectSettings.globalize_path("res://").path_join("../gereedschap/spel/toets_spelletjes.mjs"), "--zinnen", pad], zegt, true)
	if code != 0: fout("toets_spelletjes.mjs (%d): %s" % [code, "".join(zegt)])

## Drie ronden van elk spel, met twee omwegen; de eerste keer ook weg en terug.
func test_elk_spel_uitgespeeld() -> void:
	for s: Dictionary in Oefening.lijst():
		var al := meldingen.size()
		if script_van(s) == null: continue
		for maat: Vector2i in [KLEIN, TABLET]:
			for ronde in 3:
				if meldingen.size() > al: continue                # een spel dat blijft hangen hangt elke ronde
				var eind := Time.get_ticks_msec() + MAX_MS
				var om := func() -> bool: return Time.get_ticks_msec() > eind
				var wat := "%s op %d x %d, ronde %d" % [s["id"], maat.x, maat.y, ronde + 1]
				h = await hoofd(maat)
				Staat.boek = {}
				PratendPortret.figuren = Aflevering.laad("aflevering1").gegevens["figuren"].merged(Oefening.GASTEN)
				var in_: Dictionary = s["in"].merged({"zaad": 100 * ronde + maat.x, "ging": [], "letters": {}, "keer": ronde}, true)
				var b := leg(s, in_)
				if b == null:
					ruim_op()
					continue
				await beelden(3)
				if ronde == 0:
					var begin: String = st()["tekst"]
					await _tot_bewaard(b)
					await tik("weg")
					waar(not uit.is_empty() and uit[0].get("weg", false), wat + ": weggaan mag altijd")
					await beelden(3)
					b = leg(s, in_, bewaard[-1] if not bewaard.is_empty() else {})
					await beelden(3)
					waar(begin != "" and st()["tekst"] != begin, wat + ": het begin hoort het kind maar een keer")
				past(h, wat)
				if await speel_uit(b, 2, 0, om) and not uit.is_empty():
					gelijk(uit[0].get("uit", uit), "goed", wat + ": de uitkomst")
					for v: String in uit[0].get("gevonden", []): waar(v.split("/").size() == 3 and (v.begins_with("letters/") or v.begins_with(s["vorm"] + "/")), "%s: vondst %s" % [wat, v])
					waar(not uit[0].get("gevonden", []).is_empty(), wat + ": er is iets om te onthouden")
				else: fout("%s: komt niet uit in %d s: %s" % [wat, MAX_MS / 1000, st().get("spel")])
				ruim_op()

func test_elke_gast_heeft_een_stem() -> void:
	Geluid.erbij("p-spelletjes")
	for wie: String in Oefening.GASTEN: waar(Geluid._taal["stem"].has(wie) or Geluid._taal["stem"].has(Geluid._taal["dier"].get(wie, "")), wie + " is stil")

## Leest het kind een zin waar niets te kiezen valt, dan is er niets te raden: Komma zegt in elk spel hetzelfde, en het telt niet als hulp.
func test_een_hint_bij_het_voorlezen() -> void:
	for s: Dictionary in Oefening.lijst():
		h = await hoofd(KLEIN)
		PratendPortret.figuren = Aflevering.laad("aflevering1").gegevens["figuren"].merged(Oefening.GASTEN)
		var b := leg(s, s["in"].merged({"zaad": 3, "ging": [], "letters": {}, "keer": 0}, true))
		var leest := func() -> bool: return b.strook.leest() and b.strook.ronde.kaart(1) == null
		await speel_uit(b, 0, 0, leest)
		waar(leest.call(), s["id"] + ": er ligt een zin om te lezen")
		await tik("hint")
		await beelden(2)
		gelijk([st()["tekst"], b.hint_nr], [Speelvorm.LEES_MAAR["tekst"], 0], s["id"])
		var al := _gelezen()
		waar(await speel_uit(b, 0, 0), s["id"] + ": en dan gaat het gewoon door")
		waar(_gelezen() > al, s["id"] + ": wat het kind hier leest telt mee voor de grote mensen")
		waar(not uit[0]["gevonden"].any(func(v: String) -> bool: return v.ends_with("/hulp")), "%s: dat was geen hulp: %s" % [s["id"], uit])
		ruim_op()

func _gelezen() -> int:
	var d: Dictionary = Staat.boek.get("dagen", {}).get(Time.get_date_string_from_system(), {})
	return int(d.get("gelezen", 0)) + int(d.get("getikt", 0)) + int(d.get("vanzelf", 0))

func leg(s: Dictionary, in_: Dictionary, stand := {}) -> Speelvorm:
	uit = []
	bewaard = []
	var b := h.leg_op(s["vorm"], {"id": s["id"], "in": in_, "stand": stand, "hints": Oefening.hints(s["vorm"], s["in"])}) as Speelvorm
	if b == null:
		fout("%s ligt er niet" % s["id"])
		return null
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(st_: Dictionary) -> void: bewaard.append(JSON.parse_string(JSON.stringify(st_))))      # zoals het uit de opslag terugkomt
	return b

## Speelt tot er een keer iets bewaard is.
func _tot_bewaard(b: Speelvorm) -> void:
	var eind := Time.get_ticks_msec() + MAX_MS
	await speel_uit(b, 0, 0, func() -> bool: return not bewaard.is_empty() or Time.get_ticks_msec() > eind)

# ------------------------------------------------------------------ het blad

func _met_nep() -> void:
	Oefening._lijst = NEP.duplicate(true)
	h = await hoofd(KLEIN)
	Staat.boek = {"speler": "vos", "klaar": {"aflevering1": {"keer": 1}}}

func _los() -> void:
	Oefening._lijst = []
	Staat.boek = {}
	ruim_op()

func test_op_de_titel_pas_na_het_begin() -> void:
	await _met_nep()
	for q: Array in [[{}, {}, false], [{}, {"intro": true, "aflevering": "aflevering1"}, true], [{"aflevering1": {"keer": 1}}, {}, true]]:
		Staat.boek = {"klaar": q[0]}
		Staat.verhaal = q[1]
		await h.ga("titel")
		gelijk(h.stand()["knoppen"].has("spelletjes"), q[2], "eerst het avontuur: %s" % [q])
		waar(h.stand()["knoppen"].has("ouder"), "de grote mensen staan er altijd")
		past(h, "de titel")
	_los()

func test_een_spel_van_het_blad() -> void:
	await _met_nep()
	await h.ga("titel")
	await beelden(3)                                        # de knoppen liggen pas een beeld later goed
	await tik("spelletjes")
	gelijk(h.stand()["spelletjes"], ["bal"], "elk spel met een los.json")
	past(h, "het blad")
	await tik("spel_bal")
	await beelden(2)
	gelijk(h.stand()["blad"], "proefspel", "het spel ligt erop")
	await _speel_bal("slepen")                              # de zin is uit: dat blijft bewaard
	await tik("weg")
	await beelden(3)
	gelijk([h.stand()["blad"], Staat.boek["spelletje"]["id"], Staat.boek["spelletje"]["stand"]["gelezen"]], ["spelletjes", "bal", true], "half, en weer op het blad")
	waar(not Kleren.heeft("vergiet"), "nog geen cadeau")
	await tik("spel_bal")
	await beelden(3)
	gelijk(h.stand()["spel"]["deel"], "slepen", "en het gaat verder waar het was")
	await _speel_bal()
	gelijk([h.stand()["blad"], h.stand()["kleed"]], ["cadeau", "vergiet"], "uit: het cadeau")
	await tik("straks")
	await beelden(4)
	gelijk([h.stand()["blad"], h.stand()["wie"], Staat.boek.has("spelletje")], ["gesprek", "komma", false], "nog een keer?")
	past(h, "nog een keer")
	lees_zin(h.blad().ronde, 0)
	await beelden(4)
	gelijk([h.stand()["blad"], h.stand()["spel"]["deel"]], ["proefspel", "lezen"], "ja: van voren af aan")
	await _speel_bal()
	gelijk(h.stand()["blad"], "gesprek", "het cadeau komt een keer")
	lees_zin(h.blad().ronde, 1)
	await beelden(4)
	gelijk([h.stand()["blad"], h.stand()["bezig"], Staat.boek["geoefend"]["keer"]["bal"], PratendPortret.figuren], ["spelletjes", false, 2, {}], "nee: terug op het blad, en alles is weer zoals het was")
	waar(h.scherm.visible and h.scherm.process_mode == Node.PROCESS_MODE_INHERIT, "de titel eronder doet het weer")
	h.terug()
	await beelden(3)
	gelijk([h.naam, h.stand()["blad"]], ["titel", ""], "terug")
	_los()

## Speelt het spel dat erop ligt uit, of tot dit deel.
func _speel_bal(tot := "") -> void:
	uit = []
	h.blad().klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	await speel_uit(h.blad(), 0, 0, func() -> bool: return tot != "" and h.stand().get("spel", {}).get("deel") == tot)
	await beelden(4)

func test_een_kapot_half_spel() -> void:
	await _met_nep()
	for kapot: Variant in ["x", {"id": "bal"}, {"id": "bal", "in": [], "stand": {}}, {"id": "bal", "in": {}, "stand": {}, "hint": "veel"}, {"id": "ander", "in": {}, "stand": {}}]:
		Staat.boek["spelletje"] = kapot
		gelijk((load("res://schermen/spelletjes/regels.gd") as GDScript).call("half", "bal"), {}, "onzin: dan gewoon opnieuw")
	_los()

## Een spelletje in een verhaal: het kruisje brengt je terug in het gesprek met hetzelfde kaartje, en pas als het uit is gaat het verhaal verder.
func test_midden_in_een_verhaal() -> void:
	Oefening._lijst = NEP.duplicate(true)
	verhaal = "aflevering1"
	spelen()                                                # leest de json; hieronder krijgt Knol het proefspel
	h = await hoofd(KLEIN)
	Staat.boek = {"speler": "vos"}
	Staat.verhaal = {"aflevering": verhaal}
	Aflevering.laad(verhaal).begin("vos", 5)
	Staat.plek = "moestuin"
	Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true})
	h.begin_verhaal()
	for i in 60: if h.scherm == null or h.naam != "wereld": await beelden()
	await beelden(4)
	var a := Verhaal.nu.afl
	a.gegevens["spelen"] = {"race_tuin": {"vorm": "proefspel", "in": {"manden": 2}, "uit": {"goed": []}}, "race_vrij": {"vorm": "proefspel", "vrij": true}}
	for k: String in ["meel", "maak", "nacht"]: Staat.zet("vroeg:knol.hub." + k, 1)      # daar is het kind al klaar mee
	var kaart: Dictionary = a.gegevens["gesprekken"]["knol"]["knopen"]["hub"]["kies"].filter(func(c: Dictionary) -> bool: return c["id"] == "slak")[0]
	kaart["zeg"] = [["x_mee", "knol", "blij", "Kom maar mee."]]
	Verhaal.nu.praat("knol", "hub")
	await _kaartje("slak")
	gelijk([h.stand()["blad"], h.stand()["tekst"]], ["gesprek", "Kom maar mee."], "wat er bij het kaartje gezegd wordt komt voor het spel, niet erna")
	await tik("verder")
	await beelden(5)
	kaart["zeg"] = []
	gelijk([h.stand()["blad"], (h.blad() as Speelvorm).invoer["manden"], (h.blad() as Speelvorm).invoer["goed"], (h.blad() as Speelvorm).invoer["zaad"], (h.blad() as Speelvorm).hints.size()],
		["proefspel", 2, 2, Staat.verhaal["zaad"], 3], "wat het verhaal zegt gaat voor, de rest komt uit los.json")
	await tik("weg")
	await beelden(4)
	waar(not Staat.heeft("race_uit") and "slak" in Verhaal.nu._kaartjes, "het kruisje: het kaartje ligt er nog")
	await _kaartje("slak")
	await _speel_bal()
	gelijk(h.stand()["blad"], "cadeau", "ook in een verhaal het cadeau")
	await tik("trek_aan")
	await beelden(4)
	waar(Staat.heeft("race_uit") and "slak2" in Verhaal.nu._kaartjes and not "slak" in Verhaal.nu._kaartjes, "uit: nu ligt er een kaartje voor nog een keer")
	gelijk(Kleren.draagt("speler").get("hoofd"), "vergiet", "en je hebt hem op")
	_los()

func _kaartje(id: String) -> void:
	for i in 200:
		var s := h.stand()
		if s["blad"] == "gesprek" and id in Verhaal.nu._kaartjes and s.get("fase") != "spreekt":
			while s["knoppen"].has("meer") and h.blad().ronde.kaart(Verhaal.nu._kaartjes.find(id)) == null:
				await tik("meer")
				s = h.stand()
			lees_zin(h.blad().ronde, Verhaal.nu._kaartjes.find(id))
			await beelden(5)
			return
		if s["knoppen"].has("verder"): await tik("verder")
		else: await beelden()
	fout("kaartje %s komt niet: %s" % [id, Verhaal.nu._kaartjes])

# ------------------------------------------------------------------ de spellen uit de verhalen

const UitVerhaal := preload("res://schermen/spelletjes/regels.gd")

const ALLES: Array[String] = ["aflevering1", "aflevering2", "aflevering3", "aflevering4", "aflevering5", "aflevering6"]

func test_een_spel_uit_een_verhaal_gaat_open() -> void:
	h = await hoofd(KLEIN)
	Hoofd.dwing = PackedStringArray(ALLES)
	Staat.boek = {"speler": "vos"}
	var open := func() -> Array: return UitVerhaal.UIT_VERHAAL.filter(UitVerhaal.mag).map(func(s: Dictionary) -> String: return s["id"])
	gelijk(open.call(), [], "eerst het verhaal")
	Staat.verhaal = {"aflevering": "aflevering4", "speler": "vos", "intro": true}
	Staat.plek = "markt_zaal"
	Staat.zet("droom_klaar")
	gelijk(open.call(), ["droom", "schaap"], "het kind kwam er al")
	Staat.wissel("aflevering1")
	gelijk(open.call(), ["droom", "schaap"], "ook als dat verhaal aan de kant staat")
	Staat.boek = Staat.boek.merged({"klaar": {"aflevering3": {"keer": 1}}})
	gelijk(open.call(), ["slee", "droom", "schaap"], "of als het uit is")
	await h.ga("titel")
	h.leg_op("spelletjes")
	await beelden(4)
	var k: Button = h.blad().find_child("spel_koor", true, false)
	waar(k != null and k.disabled, "wat nog dicht is staat er wel, maar doet niets")
	waar(k.get_parent().get_parent() is ScrollContainer, "het blad schuift")
	DirAccess.remove_absolute(Staat.map() + "verhaal_aflevering4.json")
	Hoofd.dwing = PackedStringArray()
	ruim_op()

## Er liggen altijd meer spellen dan er passen: onderaan steekt er dan een halve kaart uit, of je ziet het kopje al. Anders weet een kind niet dat er nog meer is.
func test_je_ziet_dat_er_meer_is() -> void:
	for maat: Vector2i in [KLEIN, Vector2i(360, 660), Vector2i(360, 780), Vector2i(390, 844), TABLET, Vector2i(853, 640), Vector2i(1138, 640)]:
		h = await hoofd(maat)
		Hoofd.dwing = PackedStringArray(ALLES)
		var klaar := {}
		for a: String in ALLES: klaar[a] = {"keer": 1}
		Staat.boek = {"speler": "vos", "klaar": klaar}
		await h.ga("titel")
		h.leg_op("spelletjes")
		await beelden(4)
		var b := h.blad()
		var onder: float = b._rol.size.y
		var half: Array = b._kolom.get_children().filter(func(k: Control) -> bool: return k.position.y < onder - 14.0 and k.position.y + k.size.y > onder + 14.0)
		waar(half.size() == 1, "op %s steekt er een kaart half uit" % maat)
		ruim_op()
	Hoofd.dwing = PackedStringArray()

## Elk spel echt gestart vanaf het blad, uitgespeeld, en terug. Wat het kind aan het spelen was verandert intussen niet, ook niet in het bestand.
func test_elk_spel_uit_een_verhaal() -> void:
	for s: Dictionary in UitVerhaal.UIT_VERHAAL:
		for maat: Vector2i in [KLEIN, Vector2i(1138, 640)]:
			var wat := "%s op %s" % [s["id"], maat]
			h = await hoofd(maat)
			Hoofd.dwing = PackedStringArray(ALLES)
			var klaar := {}
			for a: Dictionary in Hoofd.verhalen(): klaar[a["id"]] = {"keer": 1}
			Staat.boek = {"speler": "vos", "klaar": klaar}
			Staat.verhaal = {"aflevering": s["verhaal"], "begonnen": true, "intro": true, "speler": "vos", "zaad": 3}
			Staat.vlaggen = {"eigen": true, "lot:droom": "knol"}
			Staat.tas = ["sleutel"] as Array[String]
			Staat.plek = "wagon"
			var echt := [Staat.plek, Staat.tas.duplicate(), Staat.vlaggen.duplicate(true), Staat.verhaal.duplicate(true)]
			await h.ga("titel")
			h.leg_op("spelletjes")
			await beelden(4)
			var k: Button = h.blad().find_child("spel_" + s["id"], true, false)
			k.pressed.emit()
			for i in 200: if not h.blad() is Speelvorm: await beelden()
			var b := h.blad() as Speelvorm
			if b == null:
				fout(wat + ": het spel komt niet")
				ruim_op()
				continue
			gelijk(b.id, s["spel"] if s["id"] != "kring" else "kring_flap_bank", wat)
			await beelden(5)
			past(h, wat)
			waar(Staat.verhaal != echt[3], wat + ": een geleende stand")
			var d: Dictionary = Staat._heel(JSON.parse_string(Staat.als_tekst()))
			gelijk([d["plek"], d["tas"], d["vlaggen"], d["verhaal"]], echt, wat + ": in het bestand staat het echte verhaal")
			uit = []
			await tik("weg")
			await _op_het_blad()
			gelijk([h.naam, h.stand()["blad"]], ["titel", "spelletjes"], wat + ": het kruisje brengt je terug op het blad")
			gelijk([Staat.plek, Staat.tas, Staat.vlaggen, Staat.verhaal], echt, wat + ": en alles is weer van het kind")
			gelijk(Verhaal.nu, null, wat + ": het verhaal is weg")
			waar(h.stand()["knoppen"].has("spel_" + s["id"]), wat + ": en je ziet de kaart van dat spel")
			k = h.blad().find_child("spel_" + s["id"], true, false)
			k.pressed.emit()
			for i in 200: if not h.blad() is Speelvorm: await beelden()
			var eind := Time.get_ticks_msec() + MAX_MS
			while h.blad() is Speelvorm and Time.get_ticks_msec() < eind:       # de droom gaat op een tweede plek verder
				uit = []
				b = h.blad()
				b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
				await speel_uit(b, 1, 0, func() -> bool: return Time.get_ticks_msec() > eind)
				for i in 200: if h.blad() == null or h.blad() == b: await beelden()
			for i in 60: if h.blad() == null or h.stand()["blad"] != "cadeau": await beelden()
			gelijk([h.stand()["blad"], h.stand().get("kleed")], ["cadeau", Oefening.MEER[s["id"]][0][1]], wat + ": de eerste keer een cadeau")
			await tik("straks")
			await beelden(4)
			if h.stand()["blad"] == "gesprek": lees_zin(h.blad().ronde, 1)
			await _op_het_blad()
			gelijk([h.stand()["blad"], Staat.verhaal], ["spelletjes", echt[3]], wat + ": uit, en terug op het blad")
			ruim_op()
	Hoofd.dwing = PackedStringArray()

func _op_het_blad() -> void:
	for i in 200: if h.blad() == null or h.stand()["blad"] != "spelletjes": await beelden()
	await beelden(3)

## De terugknop midden in zo'n spel, en dan nog eens op de plek zelf: op de titel, met het echte verhaal.
func test_weg_uit_een_spel_uit_een_verhaal() -> void:
	h = await hoofd(KLEIN)
	Staat.boek = {"speler": "vos", "klaar": {"aflevering4": {"keer": 1}}}
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "vos", "intro": true}
	Staat.plek = "markt"
	await h.ga("titel")
	h.speel_los(UitVerhaal.UIT_VERHAAL.filter(func(s: Dictionary) -> bool: return s["id"] == "droom")[0])
	for i in 200: if h.naam != "wereld": await beelden()
	h.stop_verhaal()
	await h.ga("titel")
	await beelden(4)
	gelijk([h.naam, h.blad() == null, Staat.plek, Staat.verhaal["aflevering"]], ["titel", true, "markt", "aflevering1"], "op de titel met het echte verhaal")
	ruim_op()

## Een spel dat doorgaat tot je stopt: ook wie met het kruisje stopt speelde het, als er maar iets gelezen is. En in een geleend verhaal ligt er niets om op te rapen.
func test_stoppen_met_het_kruisje_telt() -> void:
	h = await hoofd(KLEIN)
	Hoofd.dwing = PackedStringArray(ALLES)
	Staat.boek = {"speler": "vos", "klaar": {"aflevering4": {"keer": 1}, "aflevering5": {"keer": 1}}}
	await h.ga("titel")
	h.speel_los(UitVerhaal.UIT_VERHAAL.filter(func(s: Dictionary) -> bool: return s["id"] == "koor")[0])
	for i in 200: if not h.blad() is Speelvorm: await beelden()
	gelijk(h.scherm.gegevens["voorwerpen"], [], "er liggen geen lintjes")
	uit = []
	var las := Oefening.gelezen_vandaag()
	await speel_uit(h.blad(), 0, 0, func() -> bool: return Oefening.gelezen_vandaag() > las)
	for i in 60: if not h.stand()["knoppen"].has("weg"): await beelden()
	await tik("weg")
	for i in 60: if h.blad() == null or h.stand()["blad"] != "cadeau": await beelden()
	gelijk([h.stand()["blad"], h.stand().get("kleed")], ["cadeau", "vlinderdas"], "gelezen en dan gestopt")
	await tik("straks")
	await _op_het_blad()
	gelijk([h.stand()["blad"], Staat.boek["geoefend"]["keer"]["koor"]], ["spelletjes", 1], "een keer gespeeld")
	Hoofd.dwing = PackedStringArray()
	ruim_op()

## De slapers op de markt: zes puzzels, en je ziet ze alle zes voor er een terugkomt.
func test_de_markt_is_elke_keer_anders() -> void:
	var s: Dictionary = UitVerhaal.UIT_VERHAAL.filter(func(x: Dictionary) -> bool: return x["id"] == "kring")[0]
	var was := {}
	verhaal = "aflevering4"
	for i in 6:
		Staat.boek = {"geoefend": {"keer": {"kring": i}}}
		var lot := {}
		for naam: String in s["rij"]: lot[naam] = s["rij"][naam][Oefening.keer("kring") % s["rij"][naam].size()]
		var spel := str(s["spel"]).format(lot)
		waar(spelen("slapers").has(spel), spel + " bestaat")
		was[spel] = true
	gelijk(was.size(), 6, "zes verschillende")
	Staat.boek = {}
