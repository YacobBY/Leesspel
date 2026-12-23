# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De aansluiting voor speelvormen: het proefspel, de strook, en daarna elk spel uit elke aflevering, op zijn eigen plek, met zijn eigen zet().

const ZIN := ["proefspel_zin", "Rol de bal in de mand."]
const MUIS := [["x1", "komma", "blij", "Hier ligt een bal."]]
const HINTS := [["h1", "komma", "denkt", "Welke mand is het?"], ["h2", "komma", "neutraal", "Het is de mand in het midden."], ["h3", "komma", "blij", "Kijk, ik doe het voor."]]

## Los, zonder verhaal.
func leg(vorm: String, g: Dictionary) -> Speelvorm:
	uit = []
	bewaard = []
	var b := h.leg_op(vorm, g) as Speelvorm
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(s: Dictionary) -> void: bewaard.append(s))
	return b

func test_een_kapotte_stand() -> void:
	h = await hoofd()
	for kapot: Dictionary in [{"gelezen": "ja", "ligt": 99}, {"gelezen": [], "ligt": {}}]:
		var b := leg("proefspel", {"id": "x", "in": {"zin": ZIN}, "stand": kapot})
		await beelden(2)
		gelijk([b._lees_uit, b._ligt <= 3], [false, true], "onzin in de opslag: lezen begint opnieuw, en de bal ligt ergens")
		h.terug()
		await beelden(2)
	ruim_op()

func test_het_proefspel_met_de_stem() -> void:
	h = await hoofd()
	Staat.stel_in("liever_tikken", false)
	var b := leg("proefspel", {"id": "p", "in": {"zin": ZIN, "begin": MUIS}})
	await beelden()
	gelijk(st()["spel"]["zet"], {"tik": "verder"}, "eerst praat het maatje")
	await stap({"tik": "verder"})
	gelijk(st()["fase"], "luistert", "dan leest het kind")
	gelijk(st()["spel"]["zet"], {"lees": 1}, "lezen is de volgende stap")
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [[true, true, false, false, true, false]])
	gelijk(b._lampjes, [true, true, false, false, true, false], "elk gehoord woord een lampje; een gemist woord nog niet")
	oor_zegt("uitslag", [[true, true, true, false, true, true]], 0)
	await beelden(3)
	gelijk(b._lampjes, [true, true, true, true, true, true], "het gemiste woord komt aan het eind")
	gelijk(bewaard, [{"gelezen": true, "ligt": 0}], "bewaard")
	waar(await speel_uit(b), "speelt uit")
	gelijk(uit, [{"uit": "goed"}], "goed")
	ruim_op()

func test_mis_is_nooit_fout_en_dan_een_hint() -> void:
	h = await hoofd()
	var b := leg("proefspel", {"id": "p", "in": {"zin": ZIN, "mis": MUIS}, "stand": {"gelezen": true, "ligt": 1}, "hints": Array(HINTS.map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]}))})
	await beelden()
	gelijk(b._ligt, 1, "de bal ligt waar hij de vorige keer lag")
	for i in 3:
		await stap({"tik": "rol"})
		await beelden(3)
		gelijk(st()["tekst"], MUIS[0][3], "de grap")
		await stap({"tik": "verder"})
	await beelden(2)
	gelijk(st().get("tekst"), HINTS[0][3], "na drie keer zegt het maatje vanzelf iets")
	await stap({"tik": "verder"})
	await stap({"tik": "hint"})
	gelijk(st().get("tekst"), HINTS[1][3], "de tweede op verzoek")
	await stap({"tik": "verder"})
	await stap({"tik": "hint"})
	gelijk(st().get("tekst"), HINTS[2][3], "de derde")
	await stap({"tik": "verder"})
	await beelden(20)
	gelijk(b._ligt, 2, "en dan doet hij het voor")
	waar(uit.is_empty(), "maar de laatste tik is voor het kind")
	waar(await speel_uit(b), "speelt uit")
	ruim_op()

func test_een_hint_tijdens_het_lezen() -> void:
	h = await hoofd()
	var b := leg("proefspel", {"id": "p", "in": {"zin": ZIN}, "hints": [{"id": "", "wie": "komma", "gevoel": "blij", "tekst": "Lees maar rustig."}]})
	await beelden()
	await stap({"tik": "hint"})
	gelijk(st()["tekst"], "Lees maar rustig.", "de hint staat boven de zin")
	gelijk(st()["zinnen"], [ZIN[1]], "de zin ligt er nog")
	waar(b.strook.leest(), "het kind is nog aan de beurt")
	await stap({"tik": "weg"})
	gelijk(uit, [{"weg": true}], "en weggaan mag altijd")
	ruim_op()

func test_per_woord_tikken() -> void:
	tikken_mag = true
	h = await hoofd()
	Oor.nu = "geen"
	var b := leg("proefspel", {"id": "p", "in": {"zin": ZIN}})
	await beelden()
	var kwam := []
	b.strook.woord.connect(func(z: int, n: int, ja: bool) -> void: kwam.append([z, n, ja]))
	for i in 6: await stap({"lees": 1})
	gelijk(kwam, range(6).map(func(n: int) -> Array: return [0, n, true]), "zes tikken, zes woorden, op volgorde")
	await beelden(3)
	gelijk(b.deel, "slepen", "en dan is de zin uit")
	ruim_op()

## Elk spel van elke aflevering (ook de proefaflevering), met twee omwegen, en een keer weg en terug.
func test_elk_spel_is_uit_te_spelen() -> void:
	var zinnen := []
	for a: Dictionary in Aflevering.lijst(true):
		verhaal = a["id"]
		for id: String in spelen():
			var wat := "%s.%s" % [verhaal, id]
			var s: Dictionary = spelen()[id]
			waar(Hoofd.bestaat(s["vorm"]), wat + ": de vorm %s bestaat" % s["vorm"])
			if not Hoofd.bestaat(s["vorm"]): continue
			var scr: GDScript = load("res://schermen/%s/%s.gd" % [s["vorm"], s["vorm"]])
			var in_: Dictionary = s.get("in", {})
			gelijk(scr.call("keur", in_), [], wat + ": keur()")
			waar(not (scr.call("los_op", in_) as Array).is_empty() or s.get("vrij", false), wat + ": er is een oplossing")
			for z: Array in scr.call("teksten", in_): zinnen.append("%s\t%s" % [z[0], z[1]])
			for maat: Vector2i in [Vector2i(360, 780), KLEIN]:
				var b := await open(id, {"maat": maat, "vlaggen": vlaggen_van(in_)})
				if b == null:
					ruim_op()
					continue
				past(h, wat)
				if maat == KLEIN:
					await volgende(b)
					await tik("weg")
					waar(not uit.is_empty() and uit[0].get("weg", false), wat + ": weggaan mag altijd")
					await beelden(3)
					b = await nog_eens(id)
				if await speel_uit(b, 2) and not s.get("vrij", false):
					waar(uit[0].has("uit") and s["uit"].has(uit[0]["uit"]), "%s: uitkomst %s staat in `uit`" % [wat, uit])
				ruim_op()
	if zinnen.is_empty(): return
	var f := FileAccess.open("user://speelvormen.txt", FileAccess.WRITE)
	for z: String in zinnen: f.store_line(z)

## Wat de wereld voor een vorm doet die in haar speelt, en dat ze daarna weer van zichzelf is.
func test_de_wereld_uitgeleend() -> void:
	verhaal = "aflevering6"
	var b := await open("stenen_vrij", {"maat": KLEIN})
	var w: Scherm = b.wereld
	var pijlen := func() -> bool: return w._pijlen.values().any(func(p: Node2D) -> bool: return p.visible)
	waar(not pijlen.call(), "geen pijlen")
	gelijk(w.maat(), 2.0 * 360.0 / 270.0, "van dichtbij")
	for p: Vector2 in [Vector2(40, 100), Vector2(200, 300)]: waar(w.van_scherm(w.op_scherm(p)).distance_to(p) < 0.01, "heen en terug: %s" % p)
	waar(w._raam.position.x <= 0.0 and w._raam.position.x + w._raam.size.x * 2.0 >= w.size.x, "je kijkt niet voorbij de rand")
	waar(w.op_scherm(b.toneel.plaats_los()[0]).y < b.bovenkant() and w.op_scherm(b.toneel.plaats_los()[0]).y > 0.0, "de plank is te zien")
	await tik("weg")
	await beelden(4)
	gelijk([w._raam.scale, w._raam.position, w.maat(), pijlen.call()], [Vector2.ONE, Vector2.ZERO, 360.0 / 270.0, true], "alles staat weer zoals het stond")
	ruim_op()

func test_wie_praat_doet_zijn_mond_open() -> void:
	verhaal = "aflevering4"
	var b := await open("droom_bol")
	await speel_uit(b, 0, 0, func() -> bool: return b.strook.wie() == "komma")
	var komma: Node2D = b.wereld.wie("komma")
	Hoofd.rust = false
	b._laat_praten()
	waar(b.mond("bol") == null, "wie slaapt praat met zijn mond dicht")
	waar(b.mond("komma") == komma, "Komma niet")
	waar(absf(b.wijs("komma") - b.wereld.op_scherm(komma.voet()).x) < 1.0, "en zijn ballon wijst naar hem")
	Hoofd.rust = true
	ruim_op()

## Wat een vorm meldt gaat naar het boek (een vakje) en naar het verhaal (wat iemand ophoudt), ook als het kind weggaat.
func test_vondsten_en_wat_iemand_ophoudt() -> void:
	verhaal = "aflevering3"
	var b := await open("slee_los")
	b.gevonden = ["wak", "oven"]
	await tik("weg")
	await beelden(3)
	gelijk(Staat.boek.get("gevonden"), ["slee/wak", "slee/oven"], "twee vakjes in het plakboek")
	b = await nog_eens("slee_los")
	b.gevonden = ["wak"]
	await tik("weg")
	await beelden(3)
	gelijk(Staat.boek["gevonden"].size(), 2, "elk vakje een keer")
	var boekje := h.leg_op("boekje", {"blad": "jaar"})
	await beelden(3)
	var soorten: Array = (load("res://schermen/boekje/jaar.gd") as GDScript).call("bladen").map(func(q: Dictionary) -> String: return q["soort"])
	waar("slee" in soorten, "en een bladzij: %s" % [soorten])
	boekje.terug()
	ruim_op()
	verhaal = "aflevering4"
	b = await open("kring_flap_bank")
	b.draagt = {"flap": "kleed"}
	b.af("goed", {}, b.draagt)
	await beelden(3)
	waar(Verhaal.nu.afl.dracht("post").get("flap", "").contains("kleed") or Staat.heeft("houdt:flap"), "Flap houdt zijn kleed om, waar hij ook heen gaat")
	ruim_op()

## Wat er los op het toneel gezegd wordt (een hint) leest het kind ook: een tik op een woord spelt het, en de zin blijft zolang staan.
func test_een_woord_van_een_losse_zin_spellen() -> void:
	h = await hoofd()
	var b := leg("proefspel", {"id": "p", "in": {"zin": ZIN}, "stand": {"gelezen": true, "ligt": 0}})
	await beelden(2)
	b.zeg_los({"id": "", "wie": "komma", "gevoel": "blij", "tekst": "Kijk eens goed."})
	await beelden(2)
	var r: Rect2 = b._losse.zin().woord_vlak(1)
	vinger(r.get_center(), true)
	vinger(r.get_center(), false)
	gelijk([Voorzeg.nu.woord if Voorzeg.nu != null else "", b._losse.visible], ["eens", true], "gespeld")
	b._losse_s = 0.01
	Hoofd.rust = false
	b._process(1.0)
	waar(b._losse.visible, "de zin wacht tot het woord uit is")
	Voorzeg.stop_nu()
	await beelden(2)
	b._process(1.0)
	waar(not b._losse.visible, "en gaat dan weg")
	Hoofd.rust = true
	ruim_op()
