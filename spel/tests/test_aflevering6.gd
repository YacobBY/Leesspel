# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Aflevering 6 op haar nieuwe plekken (precies drie oude, geen pijl naar een plek die niet meedoet, in elke loting wie waar staat), en wat zij van de motor vraagt: zitten blijven
## boven het dal, twee stenen onder een paal, een beek die opengaat, Stoer die Stoer blijft, en verdergaan na een pauze om vier uur.

const A := "aflevering6"
const NIEUW := ["vliegers", "viersprong", "beek", "tunnel", "hol"]
const THEMA := {"markt_wit": "markt", "station_tijd": "station", "molen_feest": "molen"}
const KRING := ["bol", "knol", "olifant", "pinguin", "roest"]
## Wat er in elk stuk van het verhaal bijkomt: [naam, vlaggen, tas, waar het vol mag zijn].
const FASEN := [["begin", [], ["sleuteltje"], ""], ["geland", ["begin_klaar", "op_pad"], ["sleuteltje"], ""], ["la", ["gegroet", "lade_er"], ["sleuteltje", "lade"], ""], ["paal", ["pijlen_om", "st_a"], ["sleuteltje", "lade"], ""],
	["beek", ["beek_over", "beek_door", "beek_val"], ["sleuteltje", "lade"], ""], ["perron", ["st_p", "tunnel_open"], ["sleuteltje", "lade"], ""], ["tunnel", ["kar_weg", "lampjes_aan", "licht_aan", "gat_groot"], ["sleuteltje", "lade"], ""],
	["doos", ["weet_zak", "doos_gezien", "doos_open", "adres_gelezen", "brief_1_gelezen", "brief_2_gelezen"], ["lade"], ""], ["stoer", ["brieven_gelezen", "gelegd", "naam_gelezen", "naam_gezegd", "kast_open", "hoed_gekozen", "helm_gekregen"], ["lade"], ""],
	["vier", ["boven"], ["lade"], "markt_wit"], ["thuis", ["voorgesteld", "kan_gezegd", "zak_gelezen", "woorden_thuis"], ["lade"], "markt_wit"], ["feest", ["doek_gelezen", "dal_las", "feest_begint"], ["lade"], "molen_feest"], ["gevierd", ["feest_gevierd"], ["lade"], "molen_feest"],
	["nacht", ["feest_klaar"], ["lade"], "molen_feest"], ["ochtend", ["wind_slaapt", "ochtend"], ["lade"], "wagon"], ["slot", ["post_gehad", "deur_geschreven", "slot_klaar"], ["lade", "postbrief"], ""]]

var h: Hoofd

func _in(plek: String, vlaggen: Dictionary = {}, tas: Array = [], lot: Dictionary = {}) -> Aflevering:
	Staat.vlaggen = {"lot:spoor": "bol", "lot:hobbels": "kar", "lot:legt": "1"}.merged(vlaggen, true)
	for k: String in lot: Staat.vlaggen["lot:" + k] = lot[k]
	Staat.tas.assign(tas)
	Staat.plek = plek
	Staat.verhaal = {"aflevering": A, "speler": "poes", "zaad": 5, "begonnen": true, "intro": true, "staplek": ""}
	return Aflevering.laad(A)

func _tot(naam: String) -> Array:
	var vlaggen := {}
	for f: Array in FASEN:
		for v: String in f[1]: vlaggen[v] = true
		if f[0] == naam: return [vlaggen, f[2]]
	return [vlaggen, []]

func _erbij(a: Aflevering) -> void:
	Platen.leg_erbij()
	var bij := a.erbij()
	for plek: String in bij: for stuk: Dictionary in bij[plek]: Platen.leg_erbij(plek, stuk)
	Platen.zet_mee(a.pijlen())

func test_precies_drie_oude_plekken() -> void:
	await hoofd()
	var w: Dictionary = _in("vliegers").gegevens["wereld"]
	var was := {}
	for q: Dictionary in Aflevering.lijst(true): if int(q["nummer"]) < 6:
		var v: Dictionary = Platen._json("res://verhaal/%s/aflevering.json" % q["id"])["wereld"]
		for p: String in v["plekken"] + v.get("uitstapjes", []): was[p] = true
	var thuis: String = w["thuis"]
	gelijk(w["plekken"].filter(func(p: String) -> bool: return p != thuis).size(), 8, "acht plekken")
	gelijk(w["uitstapjes"], [], "en geen uitstapjes")
	gelijk(w["bekend"], [], "voor elke plek hangt eerst een wolkje")
	for p: String in w["plekken"]: if p != thuis:
		waar(not was.has(p), "%s: die plek was er nog niet, of hij heeft een ander thema" % p)
		waar(THEMA.has(p) != (p in NIEUW), "%s: nieuw, of een oude plek met een thema" % p)
	gelijk(w["plekken"].filter(func(p: String) -> bool: return THEMA.has(p)).map(func(p: String) -> bool: return was.has(THEMA[p])), [true, true, true], "drie keer een oude plek in een ander thema")
	gelijk(w["start"]["plek"], "vliegers", "het begint op een nieuwe plek")
	for v: Dictionary in _in("vliegers").gegevens["verzamel"]: waar(v["plek"] in w["plekken"], "een lintje op %s" % v["plek"])
	ruim_op()

func test_pijlen_alleen_naar_plekken_van_dit_verhaal() -> void:
	await hoofd()
	var a := _in("vliegers")
	_erbij(a)
	var w: Dictionary = a.gegevens["wereld"]
	for plek: String in w["plekken"]:
		var naar: Array = Platen.plek(plek)["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"])
		waar(not naar.is_empty(), "%s: je kunt er weer weg" % plek)
		for n: String in naar:
			waar(n in w["plekken"], "%s wijst naar %s" % [plek, n])
			waar(w["wegen"].any(func(v: Array) -> bool: return plek in v and n in v), "%s en %s hebben een weg op de kaart" % [plek, n])
		for v: Array in w["wegen"]: if plek in v: waar(v[1 - v.find(plek)] in naar, "%s: een pijl naar %s" % [plek, v[1 - v.find(plek)]])
	Platen.leg_erbij()
	ruim_op()

## De wegen gaan open in de volgorde van het verhaal, en boven het dal is weg zodra Stoer boven is.
func test_wat_dicht_is() -> void:
	await hoofd()
	var a := _in("vliegers", {}, ["sleuteltje"])
	waar(not a.uitgang("vliegers", "markt_wit")["open"], "eerst praat Tjilp")
	gelijk(a.uitgang("vliegers", "markt_wit")["dan"], [["gesprek", "begin"]], "een tik op de lijn begint het gesprek")
	Staat.zet("begin_klaar")
	gelijk(a.uitgang("vliegers", "markt_wit")["dan"], [["gesprek", "begin", "omlaag"]], "of haalt je omlaag")
	Staat.zet("op_pad")
	for q: Array in [["markt_wit", "vliegers"], ["markt_wit", "viersprong"], ["viersprong", "molen_feest"], ["viersprong", "beek"]]: waar(a.uitgang(q[0], q[1])["open"] and a.uitgang(q[1], q[0])["open"], "%s is open" % [q])
	for q: Array in [["beek", "station_tijd", "beek_over", ["gesprek", "beek"]], ["station_tijd", "tunnel", "tunnel_open", ["lees", "tunnelbord"]], ["tunnel", "hol", "gat_groot", []]]:
		waar(not a.uitgang(q[0], q[1])["open"], "%s nog niet" % [q])
		if not q[3].is_empty(): gelijk(a.uitgang(q[0], q[1])["dan"], [q[3]], "%s: wat er dan gebeurt" % q[1])
		Staat.zet(q[2])
		waar(a.uitgang(q[0], q[1])["open"], "%s is open" % q[1])
	var u := a.uitgang("station_tijd", "wagon")
	waar(not u["open"], "naar huis: nog niet")
	gelijk(a.thuis_dicht()[0], u["dan"][0], "de kaart zegt hetzelfde als de pijl")
	waar(not a.verdwenen("vliegers"), "je bed hangt er nog")
	Staat.zet("boven")
	waar(a.verdwenen("vliegers"), "de lijn is weg")
	Staat.zet("wind_slaapt")
	waar(a.uitgang("station_tijd", "wagon")["open"], "nu mag je naar huis")
	ruim_op()

## Overdag nergens meer dan twee dieren, op het plein om vier uur en op het feest meer, 's nachts bij de steen hoogstens drie; en niemand op twee plekken tegelijk. In elke loting en met elke dader.
func test_niemand_twee_keer() -> void:
	await hoofd()
	for spoor: String in KRING: for dader: String in ["niemand", "bol", "knol", "dommel"]:
		var vlaggen := {}
		for f: Array in FASEN:
			for v: String in f[1]: vlaggen[v] = true
			var a := _in("markt_wit", vlaggen, f[2], {"spoor": spoor})
			Staat.boek = {"speler": "poes", "klaar": {}, "dal": {"dader": dader}}
			var tel := {}
			for plek: String in a.gegevens["wereld"]["plekken"]:
				var hier: Array = a.dieren(plek).map(func(d: Dictionary) -> String: return d["id"])
				waar(hier.size() <= (2 if plek != f[3] else 3 if f[0] in ["nacht", "ochtend"] else 20), "%s, %s: op %s staan er %s" % [f[0], spoor, plek, hier])
				for wie: String in hier: tel[wie] = int(tel.get(wie, 0)) + 1
				var staan: Array = a.dieren(plek).map(func(d: Dictionary) -> String: return d["staplek"])
				for s: String in staan: gelijk(staan.count(s), 1, "%s, %s, %s: op staplek %s staat er een" % [f[0], spoor, plek, s])
			for wie: String in tel: gelijk(tel[wie], 1, "%s, %s: %s is er een keer" % [f[0], spoor, wie])
			waar(tel.has("dons") or tel.has("donsbril"), "%s: waar is Dons?" % f[0])
			if f[0] in ["la", "slot"]:
				var een: Array = a.dieren("viersprong").filter(func(d: Dictionary) -> bool: return d["staplek"] == "gast").map(func(d: Dictionary) -> String: return d["id"])
				gelijk([een, a.dieren("beek").map(func(d: Dictionary) -> String: return d["id"]).filter(func(q: String) -> bool: return q in KRING)], [[spoor], [KRING[(KRING.find(spoor) + 1) % 5]]], "de buur in de kring staat bij de beek")
	Staat.boek = {}
	ruim_op()

## Elk van de vijf doet zijn gebaar op beide platen: wat er beweegt bestaat daar, en waar hij heen loopt ook.
func test_elk_gebaar_op_twee_plekken() -> void:
	await hoofd()
	for wie: String in KRING: for eerst: bool in [true, false]:
		var plek := "viersprong" if eerst else "beek"
		var a := _in(plek, {"op_pad": true}, [], {"spoor": wie if eerst else KRING[posmod(KRING.find(wie) - 1, 5)]})
		gelijk(a.dieren(plek)[0]["id"], wie, "%s staat er" % wie)
		var stappen := a.knoop(wie, "gebaar")["dan"] as Array
		waar(stappen.size() > 3, "%s doet iets" % wie)
		for g: Array in stappen:
			if g[0] == "toon": waar(str(g[1]).begins_with(plek + "/") and Platen.plek(plek)["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == str(g[1]).get_slice("/", 1)), "%s: %s hoort op %s" % [wie, g[1], plek])
			if g[0] == "loop" and g[2] is String: waar(Platen.plek(plek)["staan"].has(g[2]), "%s: staplek %s op %s" % [wie, g[2], plek])
		waar(str(stappen[-1]).contains("Nu wijst"), "%s wijst waar er iets ligt" % wie)
		Staat.zet("st_a"); Staat.zet("beek_door"); Staat.zet("beek_val")
		waar(not str(a.knoop(wie, "gebaar")["dan"]).contains("Nu wijst"), "en niet meer als je dat al hebt")
	ruim_op()

func test_de_stenen_van_het_spoor() -> void:
	await hoofd()
	var a := _in("viersprong", {"op_pad": true}, [])
	gelijk(a.toestanden("viersprong")["spoorstenen"]["beeld"], "", "de stenen zijn er nog niet")
	waar(a.tik("viersprong", "paal").any(func(g: Array) -> bool: return g == ["zet", "pijlen_om"]), "een tik op de paal")
	Staat.zet("pijlen_om")
	waar(not a.toestanden("viersprong").has("spoorstenen"), "nu liggen ze er")
	gelijk(a.waarde("mist"), "viersprong", "de hint wijst naar de viersprong")
	Staat.zet("st_a")
	gelijk(a.toestanden("viersprong")["spoorstenen"]["beeld"], "", "opgeraapt")
	gelijk(a.waarde("mist"), "beek", "en dan naar de beek")
	var la: Callable = func() -> Array: return a.spel("stenen_markt_vrij")["in"]["la"].map(func(q: Variant) -> String: return q if q is String else str(q["id"]))
	waar(not "gat" in la.call() and not "loopt_weg" in la.call(), "nog niets uit het water")
	Staat.zet("beek_door")
	waar("gat" in la.call() and not "loopt_weg" in la.call(), "eerst de ene natte rij")
	Staat.zet("beek_val")
	waar("loopt_weg" in la.call(), "dan de andere")
	ruim_op()

## Wie waar woont verandert pas op een volgende plek: na de derde brief hangt het gesprek van de lamp nog aan hem. Hij is dan toch Stoer.
func test_stoer_wordt_nooit_weer_een_lamp() -> void:
	await hoofd()
	var s := _tot("doos")
	var a := _in("hol", s[0], s[1])
	waar(a.begin_knoop("lamp") != "stoer", "nog een lamp")
	for f: Array in [["brieven_gelezen", "leg"], ["gelegd", "naam"], ["naam_gelezen", "stoer"], ["naam_gezegd", "kast"], ["kast_open", "kies"], ["hoed_gekozen", "helm"], ["helm_gekregen", "boven"]]:
		Staat.zet(f[0])
		gelijk(a.begin_knoop("lamp"), "stoer", "na %s" % f[0])
		gelijk(a.begin_knoop("mol"), f[1], "na %s gaat hij verder waar hij was" % f[0])
	ruim_op()

## Om vier uur kan het kind overal stoppen: het gaat verder waar het was, en de vlucht van de woorden slaat niemand over.
func test_vier_uur_gaat_verder_waar_het_was() -> void:
	await hoofd()
	var s := _tot("vier")
	var a := _in("markt_wit", s[0], s[1])
	gelijk(a.begin_knoop("vier"), "boven", "Stoer komt boven")
	Staat.zet("voorgesteld")
	gelijk(a.begin_knoop("vier"), "kan", "dan wat iedereen niet kan")
	a.kies("vier", "kan", "stil").get("dan").map(func(g: Array) -> void: if g[0] == "zet": Staat.zet(g[1], g[2] if g.size() > 2 else true))
	a.knoop("vier", "stoer")
	a.knoop("vier", "zak")
	gelijk(a.begin_knoop("vier"), "stoer", "voor de keuze bij de zak: nog een keer dat hij niet kan lezen")
	gelijk(a.kaartjes("vier", "zak").map(func(k: Dictionary) -> String: return k["id"]), ["ergens", "precies"], "zomaar roepen, of precies wat er staat")
	Staat.zet("roept")
	gelijk(a.begin_knoop("vier"), "roep", "de zak is nog niet gelezen")
	Staat.zet("zak_gelezen")
	gelijk(a.begin_knoop("vier"), "zwerm", "wie midden in de zwerm stopt ziet hem nog eens")
	for g: Array in a.knoop("vier", "zwerm")["dan"]: if g[0] == "zet": Staat.zet(g[1], g[2])
	gelijk(a.toestanden("markt_wit")["brilbord"]["beeld"], "brilbord_kras", "elk bord wordt pas vol als zijn letter landt")
	Staat.zet("woorden_thuis")
	gelijk(a.begin_knoop("vier"), "lezen", "de woorden zijn thuis: nu de drie beelden en het doek")
	Staat.zet("doek_gelezen")
	Staat.zet("half:vier", "")
	gelijk(a.begin_knoop("vier"), "gasten", "en dan de trein")
	ruim_op()

func test_de_treinen_zijn_een_extraatje() -> void:
	await hoofd()
	var a := _in("station_tijd", {"op_pad": true, "beek_over": true})
	var tekst := JSON.stringify([a.gegevens["hints"], a.gegevens["doelen"]])
	waar(not tekst.contains("trein"), "geen hint en geen doel stuurt naar het spelletje")
	gelijk(a.spel("treinen_vroeg")["vorm"], "treinen", "het spelletje is er")
	for t: Array in [["treinen_uit", "vertrekbord", "vertrekbord_drie"], ["treinen_uit", "bank", "bank_muziek"], ["woorden_thuis", "vertrekbord", "vertrekbord_vol"], ["woorden_thuis", "klok", "klok_vier"], ["slot_klaar", "klok", "klok_vijf"]]:
		Staat.zet(t[0])
		gelijk(a.toestanden("station_tijd")[t[1]]["beeld"], t[2], "%s na %s" % [t[1], t[0]])
	ruim_op()
