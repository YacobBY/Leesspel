# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De slee, de speelvorm van aflevering 3. De elf spelen staan in verhaal/aflevering3 (bron: aflevering3.txt). Hier: de regels zonder beeld, elk spel uitgespeeld op het scherm, elk einde, de omwegen, geluid als hop, weg en terug.

const VERHAAL := "res://verhaal/aflevering3/aflevering.json"
const EINDES := {"wak": ["pop", "was", "wak"], "hut": ["pop", "was", "hut"], "oven": ["pop", "ijs", "oven"], "zolder": ["pop", "ijs", "zolder"],
	"troon": ["den", "kasteel", "troon"], "meel": ["den", "kasteel", "meel"], "tent": ["den", "bos", "tent"], "bed": ["den", "bos", "bed"]}

var h: Hoofd
var uit: Array = []
var bewaard: Array = []
var _spelen := {}

func regels() -> GDScript: return load("res://schermen/slee/regels.gd")

func spelen() -> Dictionary:
	if _spelen.is_empty():
		_spelen = JSON.parse_string(FileAccess.get_file_as_string(VERHAAL))["spelen"]
		for id: String in _spelen.keys(): if _spelen[id]["vorm"] != "slee": _spelen.erase(id)      # ook de mutsen staan in dit verhaal
	return _spelen

func in_van(id: String) -> Dictionary: return spelen()[id]["in"].duplicate(true)

func st() -> Dictionary: return h.stand()

func open(id: String, meer := {}, maat := Vector2i(360, 640)) -> Node:
	h = await hoofd(maat)
	Oor.nu = "klaar"
	PratendPortret.figuren = JSON.parse_string(FileAccess.get_file_as_string(VERHAAL))["figuren"]
	uit = []
	bewaard = []
	var s: Dictionary = spelen()[id]
	var hints: Array = s.get("hints", []).map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})
	var b := h.leg_op("slee", {"id": id, "in": s["in"].duplicate(true), "vrij": s["vrij"], "hints": hints, "speler": "hond@speler", "maatje": "muis@komma"}.merged(meer, true))
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.connect("bewaar", func(t: Dictionary) -> void: bewaard.append(t))
	await beelden(2)
	return b

func tik(naam: String) -> void:
	var k: Dictionary = st()["knoppen"]
	if not k.has(naam):
		fout("%s is er niet; wel %s; %s" % [naam, k.keys(), st().get("spel")])
		return
	var p := Rect2(k[naam][0], k[naam][1], k[naam][2], k[naam][3]).get_center()
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		e.global_position = p
		_vp.push_input(e, true)

func stap(b: Node, z: Dictionary) -> void:
	if z.has("tik"): tik(z["tik"])
	elif z.has("lees"): lees_zin(b.get("strook").ronde, int(z["lees"]) - 1)
	await beelden(2)

## Speelt tot het uit is. `kies(b)` = welk kaartje; leeg = wat zet() zegt. false = hij blijft hangen.
func speel(b: Node, kies := Callable(), tot := Callable()) -> bool:
	for i in 1600:
		if not uit.is_empty() or not is_instance_valid(b): return true
		if tot.is_valid() and tot.call(): return true
		var z: Dictionary = st()["spel"]["zet"]
		if z.has("lees") and kies.is_valid() and st()["spel"]["deel"] == "kiest": z = {"lees": kies.call(b)}
		if z.is_empty(): await beelden()
		else: await stap(b, z)
	fout("na 1600 stappen nog niet uit: %s" % [st().get("spel")])
	return false

## Kiest de borden van een weg, en daarna (in een volgende rit) wat zet() zegt.
func langs(weg: Array) -> Callable:
	return func(b: Node) -> int:
		var paar: Array = regels().call("paar", b.get("invoer"), b.get("weg"))
		if int(b.get("ritten")) == 1 and (b.get("weg") as Array).size() < weg.size():
			for i in 2: if paar[i][0] == weg[(b.get("weg") as Array).size()]: return i + 1
		return maxi(1, regels().call("goed_bord", b.get("invoer"), b.get("weg")))

# ------------------------------------------------------------------ de regels

func test_de_regels_van_elk_spel() -> void:
	var r := regels()
	gelijk(spelen().size(), 11, "elf spelen")
	for id: String in spelen():
		var in_ := in_van(id)
		gelijk(r.call("keur", in_), [], id + ": keur()")
		var op: Array = r.call("los_op", in_)
		var hops := 0
		for n in in_["bobbels"]: hops += int(n)
		gelijk(op.filter(func(z: Dictionary) -> bool: return z.has("tik")).size(), hops, id + ": elke bobbel een hop")
		gelijk(op.filter(func(z: Dictionary) -> bool: return z.has("lees")).size(), r.call("splitsingen", in_), id + ": elke splitsing een bord")
		if not spelen()[id]["vrij"]: for u: String in r.call("uitkomsten", in_): waar(spelen()[id]["uit"].has(u), "%s: uitkomst %s staat in `uit`" % [id, u])
		for t: Array in r.call("teksten", in_): waar(t[0] in ["kind", "dier"] and t[1] is String and t[1] != "", "%s: tekst %s" % [id, t])

func test_acht_eindes_en_elk_pakje_een_weg() -> void:
	var r := regels()
	var in_ := in_van("slee_los")
	var wegen: Array = r.call("wegen", in_)
	gelijk(wegen.size(), 8, "acht wegen")
	for w: Array in wegen: gelijk(EINDES.get(w[-1]), w, "de weg naar " + w[-1])
	for q: Array in [["beer", "bed"], ["knol", "tent"], ["pinguin", "oven"], ["schaap", "zolder"]]:
		in_ = in_van("slee_" + q[0])
		gelijk(in_["doel"], q[1], q[0])
		gelijk(wegen.filter(func(w: Array) -> bool: return r.call("uitkomst", in_, w[-1], w) != "").size(), 1, "precies een weg brengt het pakje bij " + q[0])
		gelijk(r.call("weg_naar", in_, q[1]), EINDES[q[1]], "de weg naar " + q[1])
		gelijk((in_["briefje"] as Array).size(), 3, "een regel per splitsing")

func test_goed_bord_en_omweg() -> void:
	var r := regels()
	var in_ := in_van("slee_beer")
	gelijk(r.call("goed_bord", in_, []), 2, "de den")
	gelijk(r.call("omweg", in_, []), 1, "de pop is om")
	gelijk(r.call("goed_bord", in_, ["den"]), 2, "het bos")
	gelijk(r.call("goed_bord", in_, ["pop"]), 0, "langs de pop kom je er niet")
	gelijk(r.call("omweg", in_, ["pop"]), 0, "en dan is er ook geen omweg meer")
	gelijk(r.call("omweg", in_van("slee_los"), []), 0, "zonder doel is niets om")
	gelijk(r.call("uitkomst", in_, "bed", ["den", "bos", "bed"]), "goed", "gewoon")
	gelijk(r.call("uitkomst", in_, "bed", ["pop", "was", "wak", "den", "bos", "bed"]), "broek", "wie ooit onder de was door ging houdt de broek")
	gelijk(r.call("uitkomst", in_, "wak", ["pop", "was", "wak"]), "", "een ander einde is geen uitkomst")
	gelijk(r.call("uitkomst", in_van("lang_wasbeer"), "kluit", ["kluit"]), "kluit", "de lange slee heet naar het bord")

func test_keur_vindt_fouten() -> void:
	var r := regels()
	for q: Array in [["doel", "maan", "doel"], ["bobbels", [1], "bobbels"], ["briefje", [["x", "Een."]], "briefje"], ["mee", {"pop": "olifant"}, "mee"], ["onthoud", {"zee": "nat"}, "onthoud"]]:
		var in_ := in_van("slee_beer")
		in_[q[0]] = q[1]
		var f: Array = r.call("keur", in_)
		waar(f.size() == 1 and str(f[0]).begins_with(q[2]), "keur() ziet een fout in %s: %s" % [q[0], f])
	var in_ := in_van("slee_beer")
	in_["eindes"].erase("bed")
	waar(not (r.call("keur", in_) as Array).is_empty(), "een einde dat er niet is")
	gelijk((r.call("keur", {}) as Array).size(), 1, "niets is ook een fout")

# ------------------------------------------------------------------ op het scherm

func test_elk_einde() -> void:
	for e: String in EINDES:
		var b := await open("slee_los")
		waar(await speel(b, langs(EINDES[e])), e)
		gelijk(uit, [{"uit": "broek" if "was" in EINDES[e] else "goed", "gevonden": ["slee/" + e]}], "het einde " + e)
		ruim_op()

func test_een_pakje_verkeerd_en_dan_goed() -> void:
	var b := await open("slee_pinguin")
	gelijk(st()["zinnen"], in_van("slee_pinguin")["briefje"].map(func(r: Array) -> String: return r[1]), "eerst leest het kind het briefje")
	gelijk(st()["spel"]["zet"], {"lees": 1}, "dat is ook een zet")
	await speel(b, Callable(), func() -> bool: return st().has("tekst") and st().get("tekst", "").begins_with("Het pakje"))
	waar(st()["knoppen"].has("briefje"), "het briefje ligt klaar")
	waar(await speel(b, langs(EINDES["wak"]), func() -> bool: return st().get("tekst", "").begins_with("Het begin was goed")), "het wak, en weer boven")
	gelijk(bewaard[-1]["gevonden"], ["wak"], "bewaard na de rit")
	waar("pakje" in b.get("berg").wagen.mee, "het pakje is er nog")
	gelijk(b.get("kort"), ["pop"], "het eerste bord was goed: dat hoeft niet nog eens")
	waar(await speel(b), "en dan goed")
	gelijk(uit, [{"uit": "broek", "gevonden": ["slee/wak", "slee/oven"]}], "de broek zit nog op je hoofd")
	ruim_op()

func test_wat_al_goed_was_hoeft_niet_nog_eens() -> void:
	var r: GDScript = load("res://schermen/slee/regels.gd")
	var in_ := in_van("slee_knol")                          # den, bos, tent
	gelijk(r.call("goed_begin", in_, ["den", "bos", "bed"]), ["den", "bos"], "alleen het laatste bord was anders")
	gelijk(r.call("goed_begin", in_, ["pop", "was", "wak"]), [], "meteen de andere kant op")
	gelijk(r.call("goed_begin", in_van("slee_los"), ["pop", "was", "wak"]), [], "zonder pakje is er niets over te doen")

func test_herladen_als_de_lange_slee_er_al_is() -> void:
	var b := await open("lang_kluit", {"stand": {"aan": "kluit", "gevonden": ["kluit"], "ritten": 1, "gezegd": ["begin"]}})
	waar(await speel(b), "speelt uit")
	gelijk(uit.size(), 1, "een uitkomst")
	gelijk([uit[0]["uit"], uit[0].get("donker", false)], ["kluit", true], "zonder nog een rit, en het eindigt in de nacht")
	ruim_op()

func test_het_goede_einde_heeft_eigen_zinnen() -> void:
	var b := await open("slee_schaap")
	waar(await speel(b, Callable(), func() -> bool: return st().get("tekst", "").begins_with("Een pakje?")), "bij het doel spreekt `bij`")
	ruim_op()

func test_weg_en_terug() -> void:
	var b := await open("slee_knol")
	await speel(b, langs(EINDES["meel"]), func() -> bool: return not bewaard.is_empty() and not bewaard[-1]["gevonden"].is_empty())
	b.call("terug")
	gelijk(uit, [{"weg": true, "gevonden": ["slee/meel"]}], "weggaan mag altijd, en wat je vond telt")
	var stand: Dictionary = JSON.parse_string(JSON.stringify(bewaard[-1]))
	ruim_op()
	b = await open("slee_knol", {"stand": stand})
	waar(not st().has("tekst") or st()["tekst"] != "Het pakje ligt achterop. Het briefje zegt de weg.", "het begin komt niet nog eens")
	gelijk(b.get("gevonden"), ["meel"], "wat al gevonden was")
	waar(await speel(b), "speelt uit")
	ruim_op()

func test_een_geluid_is_ook_een_hop() -> void:
	var b := await open("slee_los")
	Oor.nu = "klaar"
	Staat.stel_in("liever_tikken", false)
	Staat.stel_in("mic_gevraagd", true)
	var kiezen := Oor.met_pagina
	Oor.met_pagina = func() -> bool: return true
	await speel(b, Callable(), func() -> bool: return st()["spel"]["deel"] == "hangt")
	gelijk(st()["spel"]["zet"], {"tik": "hop"}, "aan het randje")
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [[false]])
	await beelden(4)
	waar(st()["spel"]["deel"] != "hangt" or b.get("berg").s > 200.0, "een geluid, en weg is hij")
	Oor.met_pagina = kiezen
	ruim_op()

func test_het_briefje_en_de_hints() -> void:
	var b := await open("slee_beer")
	await speel(b, Callable(), func() -> bool: return st()["spel"]["deel"] == "kiest" and st()["spel"]["zet"].has("lees"))
	var br: Control = b.get("_brief")
	waar(not br.get("ligt"), "dicht")
	tik("briefje")
	waar(br.get("ligt"), "een tik legt het neer")
	tik("briefje")
	waar(not br.get("ligt"), "nog een tik en het is weg")
	for i in 2:
		tik("hint")
		await beelden(3)
	waar(br.get("ligt") and br.get("nu") == 0, "bij de tweede hint ligt het erbij, met de regel van nu vet")
	var vel: Control = br.get("_vel")
	waar(vel.size.y < 140.0 and vel.size.x <= 340.0, "het papier past: %s" % vel.size)
	tik("hint")
	await beelden(3)
	waar(not br.get("ligt"), "bij de derde gaat het papier weg")
	gelijk(b.get("berg").wijst, 1, "bij de derde wijst het maatje het goede bord")
	waar(b.get("strook").leest(), "en lezen doet het kind zelf")
	ruim_op()

func test_vrij_heeft_altijd_een_knop_klaar() -> void:
	var b := await open("slee_vrij")
	waar(st()["knoppen"].has("klaar"), "de knop klaar")
	var k: Dictionary = st()["knoppen"]
	var vlak := func(n: String) -> Rect2: return Rect2(k[n][0], k[n][1], k[n][2], k[n][3])
	for n: String in ["hint", "weg"]: if k.has(n): waar(not vlak.call("klaar").intersects(vlak.call(n)), "klaar ligt niet over %s" % n)
	tik("klaar")
	gelijk(uit[0]["uit"], "goed", "en dan is het klaar")
	ruim_op()
	b = await open("slee_vrij")
	await speel(b, Callable(), func() -> bool: return int(b.get("ritten")) > 1)
	gelijk(st()["spel"]["zet"] if not st()["spel"]["bezig"] else {"tik": "klaar"}, {"tik": "klaar"}, "na een rit zegt de speler klaar")
	ruim_op()

func test_tikvlakken_zijn_groot_genoeg() -> void:
	var b := await open("slee_beer")
	var klein := {}
	await speel(b, Callable(), func() -> bool:
		var k: Dictionary = st()["knoppen"]
		for n: String in k: if not n.begins_with("woord") and minf(k[n][2], k[n][3]) < 43.9: klein[n] = k[n]
		return false)
	gelijk(klein, {}, "elk tikvlak van ons minstens 44")
	ruim_op()

## Met het echte verhaal erbij weet de slee welk jaargetijde en welk licht het waar is, en of het maatje op het bakblik zit.
func test_in_het_verhaal() -> void:
	for q: Array in [[[], "grijs", {"bakkerij_winter": "binnensneeuw", "holleboom": "herfst", "sneeuwtop": "winter"}, 9.0],
			[["sneeuw_buiten", "sleep_klaar", "slot_klaar", "blik_geleend"], "winter", {"bakkerij_winter": "winter", "holleboom": "winter"}, -39.0]]:
		h = await hoofd()
		Staat.verhaal = {"aflevering": "aflevering3", "speler": "poes", "zaad": 1}
		var v := (load("res://kern/verhaal.gd") as GDScript).new() as Node
		var afl: RefCounted = (load("res://kern/aflevering.gd") as GDScript).call("laad", "aflevering3")
		v.set("afl", afl)
		h.add_child(v)
		for vlag: String in q[0]: Staat.zet(vlag, true)
		uit = []
		bewaard = []
		Oor.nu = "klaar"
		var g: Dictionary = afl.call("spel", "slee_los")
		PratendPortret.figuren = afl.get("gegevens")["figuren"]
		var b := h.leg_op("slee", {"id": "slee_los", "in": g["in"], "vrij": g["vrij"], "hints": g["hints"], "speler": "poes@speler", "maatje": "muis@komma"})
		b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
		await beelden(2)
		gelijk(b.get("berg").licht, q[1], "de lucht bij %s" % [q[0]])
		for p: String in q[2]: gelijk(b.call("tijd_van", p)["jaar"], q[2][p], "%s bij %s" % [p, q[0]])
		gelijk(b.get("berg").wagen.maatje.a, q[3], "het maatje op de slee, of op het blik erachter")
		waar(await speel(b, langs(EINDES["oven"])), "speelt uit")
		gelijk(uit, [{"uit": "goed", "gevonden": ["slee/oven"]}], "de oven")
		gelijk((load("res://kern/platen.gd") as GDScript).get("jaar"), "", "het jaargetijde staat weer zoals het stond")
		v.free()
		ruim_op()

## Het bord wil gelezen worden: een tik erop kiest niets. Alleen als er getikt mag worden is het een knop.
func test_een_bord_aantikken() -> void:
	for mag: bool in [false, true]:
		tikken_mag = mag
		Staat.stel_in("liever_tikken", mag)
		var b := await open("slee_los")
		await speel(b, Callable(), func() -> bool: return st()["spel"]["zet"].has("lees"))
		await beelden(2)
		tik("bord2")
		await beelden(3)
		gelijk(b.get("weg"), ["den"] if mag else [], "tikken mag: %s" % mag)
		Staat.stel_in("liever_tikken", false)
		ruim_op()

## Op de lange slee roept er na een hop iemand iets, onder de slee met de punt naar wie het roept, binnen het scherm, en niemand hoeft ervoor te stoppen.
func test_de_lange_slee_roept_onderweg() -> void:
	var in_ := in_van("lang_schaap")
	gelijk(in_["onderweg"].size(), 3, "drie losse kreten")
	for z: Array in in_["onderweg"]: waar(in_["lang"].has(z[1]), "%s zit op de slee" % z[1])
	var b := await open("lang_schaap", {}, Vector2i(360, 640))
	Hoofd.rust = false
	for z: Array in in_["onderweg"]:
		b.call("_roep_los", z)
		await beelden(3)
		var r := (b.get("_riep") as Control).get_global_rect()
		waar(r.position.x >= 0.0 and r.end.x <= 360.5 and r.position.y >= 0.0, "'%s' past: %s" % [z[3], r])
		gelijk(b.get("_riep_wie"), z[1], "hij hoort bij wie het roept")
	Hoofd.rust = true
	ruim_op()

# ------------------------------------------------------------------ liggend: het opengeslagen boek

func test_liggend() -> void:
	for maat: Vector2i in [Vector2i(852, 640), Vector2i(1280, 720)]:
		for id: String in ["slee_beer", "lang_schaap", "slee_vrij"]:
			var b := await open(id, {}, maat)
			var wat := "%s op %s" % [id, maat]
			await speel(b, Callable(), func() -> bool:
				if not is_instance_valid(b) or h.blad() != b: return true
				op_zijn_bladzij(h, ["bord"], wat)
				if b.get("einde") != null and b.visible: gelijk(b.get("einde").position.y, 0.0, wat + ": de plaat van het einde schuift niet op")
				return false)
			gelijk(uit.size() and uit[0]["uit"] != "", true, wat)
			ruim_op()

func test_liggend_draaien() -> void:
	var b := await open("slee_beer", {}, Vector2i(480, 640))
	await speel(b, Callable(), func() -> bool: return st()["spel"]["deel"] == "kiest" and b.get("strook").leest())
	for maat: Vector2i in [Vector2i(852, 640), Vector2i(1280, 720)]:
		await draai(maat)
		op_zijn_bladzij(h, ["bord"], "gedraaid naar %s" % maat)
		tik("briefje")
		await beelden(2)
		var papier: Control = b.get("_brief").get("_vel")
		waar(papier.visible and Hoofd.rechts.encloses(papier.get_global_rect()), "het briefje ligt open op de rechterbladzij: %s" % papier.get_global_rect())
		waar(papier.get_global_rect().end.y < (b.get("strook").kaart(0) as Rect2).position.y, "en niet over de kaartjes")
		tik("briefje")
		await beelden(2)
	await draai(Vector2i(360, 780))
	waar(b.get("strook").leest() and b.get("strook").position == Vector2.ZERO, "en weer staand")
	await speel(b)
	gelijk(uit.size() and uit[0]["uit"] != "", true, "en de slee komt aan")
	ruim_op()
