# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## Het kikkerkoor (schermen/koor), de speelvorm van aflevering 5: de regels, alle uitkomsten, de lelies, het rijm, hints, weg en terug.

var R: GDScript = load("res://schermen/koor/regels.gd")

func _init() -> void: verhaal = "aflevering5"

func spelen(vorm := "koor") -> Dictionary: return super(vorm)

func alle_standen() -> Array:
	var uit_ := [""]
	for i in 5:
		var nieuw := []
		for s: String in uit_: for n in "lmh": nieuw.append(s + n)
		uit_ = nieuw
	return uit_

## Tot het kind zelf aan zet is bij de lelies.
func tot_lelies(b) -> void:
	for i in 60:
		var z := await volgende(b)
		if b.deel == "lelies" and z != {"tik": "verder"}: return
		await stap(z)

# ------------------------------------------------------------------ de regels

func test_alle_standen() -> void:
	var alle := alle_standen()
	gelijk(alle.size(), 243, "zoveel wijsjes zijn er")
	for s: String in alle:
		var open_ := 0
		for n in s: if n == "h": open_ += 1
		gelijk(R.geval(s, 2), "vol" if open_ == 0 else "krap" if open_ == 1 else "alleen" if open_ == 5 else "goed", "zing bij " + s)
		var land: int = R.landt(s, 2)
		waar(land == -1 if open_ < 2 else s[land] == "h" and s.left(land).count("h") == 1, "Piep landt op de tweede open lelie van %s: %d" % [s, land])
		for i in 5: gelijk(R.tik(R.tik(R.tik(s, i), i), i), s, "drie tikken en hij is weer rond")
		var nu := s
		var n := 0
		while n < 12:
			var z: Dictionary = R.zet(nu, 2)
			n += 1
			if z["tik"] == "zing": break
			nu = R.tik(nu, int(z["tik"].right(1)) - 1)
		waar(n < 12 and R.lukt(nu, 2), "%s is op te lossen, en eindigt goed: %s in %d" % [s, nu, n])
		# twee omwegen, en dan toch nog
		var gezongen := ""
		nu = s
		for k in 2:
			var o: Dictionary = R.omweg(nu, 2, gezongen)
			if o.is_empty(): continue
			if o["tik"] == "zing":
				waar(not R.lukt(nu, 2), "een omweg helpt niet")
				gezongen = nu
			else: nu = R.tik(nu, int(o["tik"].right(1)) - 1)
		waar(R.is_wijsje(nu), "nog steeds vijf lelies")

func test_het_gewone_wijsje() -> void:
	var in_: Dictionary = spelen()["koor_lelies"]["in"]
	gelijk(R.los_op(in_).map(func(z: Dictionary) -> String: return z["tik"]), ["lelie_2", "lelie_4", "lelie_3", "zing"], "de oplossing vanaf het begin")
	var s := "lmlml"
	for i: int in [1, 3, 2]: s = R.tik(s, i)
	gelijk(s, "lhmhl", "laag, hoog, midden, hoog, laag")
	gelijk(R.omweg("lmlml", 2), {"tik": "zing"}, "eerst de grap: zingen zonder plek")
	gelijk(R.omweg("lmlml", 2, "lmlml"), {"tik": "lelie_1"}, "en dan een groene lelie oranje")
	gelijk(range(13).map(func(i: int) -> String: return R.noot("lhmhl", i)), "lhmhllhmhllhm".split(""), "dertien woorden, vijf noten: hij begint weer vooraan")

func test_keur() -> void:
	var s := spelen()
	gelijk(s.keys(), ["koor_boem", "koor_hik", "koor_vraag", "koor_lelies", "koor_proef", "koor_rijm", "koor_vrij", "koor_plank"], "acht spelen")
	for id: String in s:
		gelijk(R.keur(s[id]["in"]), [], id)
		waar(not R.los_op(s[id]["in"]).is_empty(), id + " is op te lossen")
		waar(R.teksten(s[id]["in"]).all(func(z: Array) -> bool: return z[0] in ["dier", "kind"] and z[1] != ""), id + ": teksten")
		for k: Dictionary in s[id]["in"].get("kaartjes", []): waar(s[id]["vrij"] or s[id]["in"]["deel"] == "proef" or s[id]["uit"].has(k["id"]), "%s: kaartje %s staat in uit" % [id, k["id"]])
	gelijk(R.teksten(s["koor_vraag"]["in"]).filter(func(z: Array) -> bool: return z[0] == "kind").size(), 3, "drie antwoorden voor het kind")
	for fout_: Array in [[{"deel": "dansen"}, "deel"], [{"deel": "lelies", "stand": "lhhml"}, "al genoeg"], [{"deel": "lelies", "stand": "lma"}, "vijf letters"], [{"deel": "regel", "kaartjes": []}, "kaartjes"],
			[{"deel": "regel", "kaartjes": [{"id": "a", "zin": ["x", "Kwaak."], "doet": "vliegt"}]}, "vliegt"], [{"deel": "rijm"}, "leesding"], [{"deel": "proef", "keer": 2, "kaartjes": [{"id": "a", "zin": ["x", "Kwaak."], "doet": "zacht"}]}, "2 tot 3"]]:
		waar(" ".join(R.keur(fout_[0])).contains(fout_[1]), "keur ziet %s: %s" % [fout_[1], R.keur(fout_[0])])

# ------------------------------------------------------------------ op het scherm

func test_elk_kaartje_is_een_uitkomst() -> void:
	for q: Array in [["koor_boem", "haven"], ["koor_boem", "moestuin"], ["koor_boem", "markt"], ["koor_hik", "ruine"], ["koor_hik", "strand"], ["koor_vraag", "moeras"]]:
		var kaartjes: Array = spelen()[q[0]]["in"]["kaartjes"]
		for i in kaartjes.size():
			var b := await open(q[0], {"plek": q[1], "maat": KLEIN if i == 1 else Vector2i(360, 780)})
			await speel_uit(b, 0, i + 1)
			gelijk(uit, [{"uit": kaartjes[i]["id"]}], "%s in %s" % [q[0], q[1]])
			ruim_op()

func test_oefenen() -> void:
	for eerst in 3:
		var b := await open("koor_proef", {"dal": {"wijsje": "hhmll"}, "vlaggen": ["boem_thuis", "hik_thuis", "piep_geland", "wijsje_klaar"], "maat": KLEIN if eerst == 1 else Vector2i(360, 780)})
		waar(b.z("piep").houding == "knop", "Piep zit al op haar lelie")
		await speel_uit(b, 0, eerst + 1, func() -> bool: return b._beurt == 1 and b.strook.leest())
		gelijk(st()["zinnen"].size(), 2, "het kaartje dat al was ligt er niet meer")
		await speel_uit(b, 0, 2)
		gelijk(uit, [{"uit": "goed"}], "twee keer oefenen, met kaartje %d eerst" % (eerst + 1))
		gelijk(spelen()["koor_proef"]["in"]["kaartjes"].size(), 3, "de kaartjes van het verhaal blijven heel")
		ruim_op()

func test_op_elke_maat() -> void:
	for id: String in ["koor_lelies", "koor_rijm", "koor_plank"]:
		for maat: Vector2i in [Vector2i(412, 915), Vector2i(780, 360)]:
			var b := await open(id, {"maat": maat})
			await beelden(2)
			past(h, id)
			await speel_uit(b, 2)
			gelijk(uit.size(), 1, "%s op %s is een keer uit" % [id, maat])
			ruim_op()

func test_de_lelies() -> void:
	var b := await open("koor_lelies", {"maat": KLEIN})
	await tot_lelies(b)
	for i in 5:
		var v: Array = st()["knoppen"]["lelie_%d" % (i + 1)]
		waar(v[2] >= 44 and v[3] >= 44 and v[0] >= 0 and v[0] + v[2] <= 360 and v[1] + v[3] <= st()["knoppen"]["zing"][1], "lelie %d is groot genoeg en ligt boven de knop: %s" % [i + 1, v])
	waar(st()["knoppen"]["zing"][3] >= 44, "de knop ook")
	gelijk(b._zit, {"boem": 0, "hik": 1}, "Boem op de eerste groene, Hik op de eerste oranje")
	await tik("lelie_1")
	gelijk(b._stand, "mmlml", "een tik: oranje")
	gelijk(b._zit, {"boem": 2, "hik": 0}, "Hik springt erop, Boem gaat naar een ander groen blad")
	await tik("lelie_1")
	await tik("lelie_1")
	gelijk(b._stand, "lmlml", "en weer groen")
	await tik("zing")
	await volgende(b)
	gelijk(st()["tekst"], "Zij zingen dwars over Piep heen. De reiger viel er verschrikt van om.", "geen plek: de grap")
	gelijk(bewaard, [], "bewaard wordt pas na de poging")
	await tik("verder")
	gelijk(bewaard, [{"stand": "lmlml", "gezongen": "lmlml"}], "na elke poging")
	await tik("lelie_2")
	await tik("zing")
	await volgende(b)
	gelijk(st()["tekst"], "Eén open plekje. Daar past hoogstens haar linkerpoot.", "een is te weinig")
	await tik("verder")
	await tik("lelie_4")
	await tik("lelie_3")
	await tik("zing")
	await volgende(b)
	gelijk(st()["tekst"], "Plek! Ik zak. Pff. Daar ben ik al.", "Piep landt")
	waar(b.z("piep").get_parent() == b._strook and b.z("piep").houding == "knop" and b.z("piep").position.x == b._strook.plek(3).x, "op de tweede open lelie, met het knopje in haar poot")
	await speel_uit(b)
	gelijk(uit, [{"uit": "goed", "dal": {"wijsje": "lhmhl"}}], "en dat is het wijsje")
	await beelden(2)
	gelijk(h.scherm.position, Vector2.ZERO, "de wereld staat weer op zijn plaats")
	ruim_op()

func test_alles_open_zingt_piep_alleen() -> void:
	var b := await open("koor_lelies", {"stand": {"stand": "hhhhl"}})
	await tot_lelies(b)
	for i in 2: await tik("lelie_5")
	gelijk(b._stand, "hhhhh", "alles open")
	gelijk(b._zit, {"boem": -1, "hik": -1}, "de groten zitten op de kant")
	await tik("zing")
	await volgende(b)
	var alleen: Array = Aflevering.laad("aflevering5").gegevens["spelen"]["koor_lelies"]["in"]["alleen"]
	gelijk(st()["tekst"], alleen[0][3], "eerst is het stil")
	await speel_uit(b)
	gelijk(uit, [{"uit": "goed", "dal": {"wijsje": "hhhhh"}}], "ook dat is een lied")
	ruim_op()

func test_weg_en_terug_en_na_een_nee() -> void:
	var b := await open("koor_lelies")
	await tot_lelies(b)
	await tik("lelie_5")
	await tik("zing")
	await volgende(b)
	await tik("verder")
	var stand: Dictionary = bewaard[-1] if not bewaard.is_empty() else {}
	await tik("weg")
	gelijk(uit, [{"weg": true}], "weggaan mag altijd")
	await beelden(2)
	gelijk(Staat.verhaal["spel"]["stand"], stand, "de regie heeft het onthouden")
	b = await nog_eens("koor_lelies")
	gelijk(b._stand, "lmlmm", "de lelies liggen zoals het kind ze liet")
	await tot_lelies(b)
	gelijk(b.deel, "lelies", "en er wordt niets nog eens uitgelegd")
	await tik("weg")
	await beelden(2)
	var boek: Dictionary = Staat.boek
	for q: Array in [[{}, {"wijsje": "hlhml"}, "hlhml", "na een nee begint het bij je eigen wijsje"], [{"opnieuw": true}, {"wijsje": "hlhml"}, "lmlml", "het wijsje van een vorig verhaal telt niet"],
			[{"opnieuw": true, "dal": {"wijsje": "mhhml"}}, {"wijsje": "hlhml"}, "mhhml", "een nee in een verhaal dat je opnieuw speelt"]]:
		Staat.verhaal = {"aflevering": verhaal, "speler": "hond", "zaad": 5}.merged(q[0])
		Staat.boek = {"dal": q[1]}
		b = await nog_eens("koor_lelies")
		gelijk(b._stand, q[2], q[3])
		await tik("weg")
		await beelden(2)
	Staat.boek = boek
	ruim_op()

## De uitkomst telt, het wijsje blijft in het dal, en het verhaal gaat verder.
func test_in_een_verhaal() -> void:
	var b := await open("koor_lelies", {"door": true})
	waar(h.scherm.visible and b.wereld == h.scherm, "in de wereld")
	await speel_uit(b)
	await beelden(6)
	for g: Array in spelen()["koor_lelies"]["uit"]["goed"]: if g[0] == "zet": waar(Staat.heeft(g[1]), "de uitkomst telt: %s" % g[1])
	gelijk(Staat.boek["dal"]["wijsje"], "lhmhl", "het wijsje blijft in het dal")
	waar(not Staat.verhaal.has("spel"), "niets is meer half")
	ruim_op()

func test_hints() -> void:
	var b := await open("koor_lelies")
	await tot_lelies(b)
	for i in 3:
		await tik("zing")
		await volgende(b)
		await tik("verder")
	gelijk(st().get("tekst"), "Bekijk de lelies eens aandachtig. Waar zou Piep kunnen passen?", "na drie keer zegt Komma vanzelf iets")
	await tik("verder")
	for i in 2:
		await volgende(b)
		await tik("hint")
		await tik("verder")
	await beelden(20)
	gelijk(b._stand, "lhlml", "bij de derde tikt hij er zelf een open")
	await speel_uit(b)
	gelijk(uit.size(), 1, "en verder doet het kind het")
	ruim_op()

func test_de_derde_hint_tijdens_het_lezen() -> void:
	for id: String in ["koor_boem", "koor_rijm"]:
		var b := await open(id, {"hint": 2})
		await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
		await tik("hint")
		gelijk(st()["tekst"], spelen()[id]["hints"][2][3], id + ": de derde hint")
		await beelden(4)
		gelijk(st()["gloei"][0], 0, "Komma wijst aan waar het kind kan beginnen")
		ruim_op()

func test_het_rijm_met_tikken() -> void:
	var b := await open("koor_rijm", {"maat": KLEIN, "oor": "geen"})
	await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
	gelijk(st()["zinnen"], ["Regen, tik maar op het water.", "Nu een drup, de rest komt later."], "twee regels")
	var noten := []
	b.strook.woord.connect(func(_r: int, _w: int, ja: bool) -> void: noten.append(ja))
	for i in 13: await stap({"lees": 1})
	gelijk(noten.size(), 13, "dertien tikken, dertien noten")
	await speel_uit(b)
	gelijk(uit, [{"uit": "goed"}], "uit")
	gelijk(h.scherm.gegevens.get("weer"), "regen", "en het regent")
	ruim_op()

func test_het_rijm_met_de_stem() -> void:
	var b := await open("koor_rijm", {"oor": "klaar"})
	await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
	gelijk(st()["fase"], "luistert", "het oor luistert")
	var raak := []
	raak.resize(13)
	raak.fill(true)
	raak[3] = false
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [raak.slice(0, 6) + range(7).map(func(_i: int) -> bool: return false)])
	await beelden(8)
	gelijk(b._n, 5, "vijf gehoorde woorden, vijf noten; het gemiste komt later")
	oor_zegt("uitslag", [raak], 0)
	await speel_uit(b)
	gelijk(uit, [{"uit": "goed"}], "uit")
	ruim_op()

func test_na_afloop_is_de_wereld_heel() -> void:
	for id: String in ["koor_boem", "koor_lelies", "koor_rijm", "koor_vrij"]:
		var b := await open(id)
		var w := h.scherm
		var zicht := func() -> Array: return w.dingen().keys().map(func(d: String) -> Array: return [d, w.dingen()[d]["s"].visible != w.dingen()[d].get("weg", false)])
		await tik("weg")
		await beelden(3)
		waar(not is_instance_valid(b) or b.is_queued_for_deletion(), "het blad is weg")
		gelijk(w.position, Vector2.ZERO, id + ": op zijn plaats")
		waar(zicht.call().all(func(d: Array) -> bool: return d[1]), id + ": alles is er weer")
		gelijk(w.toneel().find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_script() != null and str(n.get_script().resource_path).contains("/koor/")).size(), 0, id + ": er blijft geen kikker achter")
		ruim_op()

func test_vrij_kan_steeds_nog_een_keer() -> void:
	var b := await open("koor_vrij")
	for i in 3:
		for k in 60:
			var z := await volgende(b)
			if b.deel == "nog": break
			await stap({"lees": i + 1} if z.has("lees") else z)
		waar(st()["knoppen"].has("nog") and st()["knoppen"].has("klaar"), "nog een, of klaar")
		if i < 2: await tik("nog")
	await tik("klaar")
	gelijk(uit, [{"uit": "goed"}], "klaar")
	ruim_op()

func test_liggend() -> void:
	for id: String in ["koor_lelies", "koor_boem", "koor_rijm", "koor_plank", "koor_proef"]: for maat in BOEK:
		if maat == BOEK[1] and id != "koor_lelies": continue
		var b := await open(id, {"maat": maat})
		gelijk(b.bovenkant() >= b.size.y or id == "koor_lelies", true, id + ": er ligt niets over de plek")
		waar(id == "koor_lelies" or b.til() == 0.0, id + ": de plek wordt niet opgetild")
		waar(await speel_liggend(b, ["lelie"], "%s op %s" % [id, maat], 2, id in ["koor_lelies", "koor_plank"]), "%s speelt uit op %s" % [id, maat])
		gelijk(uit.size(), 1, id + " is een keer uit")
		ruim_op()
