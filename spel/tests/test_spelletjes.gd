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
				Oor.nu = "geen"
				Staat.stel_in("liever_tikken", true)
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
		Oor.nu = "geen"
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
	Oor.nu = "geen"
	Staat.stel_in("liever_tikken", true)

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
	h.blad().ronde.tik_zin(0)
	await beelden(4)
	gelijk([h.stand()["blad"], h.stand()["spel"]["deel"]], ["proefspel", "lezen"], "ja: van voren af aan")
	await _speel_bal()
	gelijk(h.stand()["blad"], "gesprek", "het cadeau komt een keer")
	h.blad().ronde.tik_zin(1)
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
	Oor.nu = "geen"
	Staat.stel_in("liever_tikken", true)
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
			h.blad().ronde.tik_zin(Verhaal.nu._kaartjes.find(id))
			await beelden(5)
			return
		if s["knoppen"].has("verder"): await tik("verder")
		else: await beelden()
	fout("kaartje %s komt niet: %s" % [id, Verhaal.nu._kaartjes])
