# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De woordstenen (schermen/stenen): de regels, elke zin, de oplossing, omwegen, weg en terug, en dat de plek haar spullen heel terugkrijgt.

const Regels := preload("res://schermen/stenen/regels.gd")
const Toneel := preload("res://schermen/stenen/toneel.gd")
const LEREN := {"plek": "markt", "la": ["put", "kaas", "danst", "groeit", "zingt"], "echt": {"put": "markt/put", "kaas": "markt/kaas"}, "na": 2,
	"begin": [["b1", "komma", "neutraal", "Vijf stenen. Rond is wie."]], "zeg": [{"zin": ["put", "danst"], "zeg": [["pd", "dons", "lacht", "Wat is de markt vol vandaag."]]},
	{"zin": ["put", "zingt"], "dan": [["wijsje", "put"]], "zeg": []}, {"zin": ["kaas", "zingt"], "roep": ["kz", "La la la! Wij zijn de gaten."]}], "slot": [["s1", "komma", "blij", "Een la vol woorden."]]}
const ALLES := ["put", "kaas", "danst", "groeit", "zingt", "kar", "vliegt", "gat", "loopt_weg", "muis", "slaapt", "soep", "hoed"]
const KAR := {"plek": "tunnel", "la": ALLES, "echt": {"kar": "tunnel/kar", "muis": "maatje"}, "hobbel": {"ding": "tunnel/kar", "goed": [["kar", "danst"], ["kar", "vliegt"], ["kar", "loopt_weg"]]},
	"zeg": [{"zin": ["kar", "slaapt"], "zeg": [["ks", "komma", "neutraal", "Hij sliep al. Nu slaapt hij harder."]]}]}
const STENEN := ["st_a", "st_b", "st_p", "gelegd"]        ## de vlaggen waarmee ze in de la komen
const HOL := {"plek": "hol", "la": [], "echt": {"muis": "maatje"}, "legt": {"wie": "mol", "lot": "legt", "aantal": 3, "kring": [["soep", "vliegt"], ["hoed", "zingt"],
	["kaas", "loopt_weg"], ["gat", "zingt"], ["muis", "danst"], ["put", "groeit"], ["kar", "slaapt"], ["hoed", "loopt_weg"]]}, "eerste": [["e1", "mol", "lacht", "Ha! Deed ik dat?"]]}
const NAAM := {"plek": "hol", "la": [], "letters": {"wie": "mol", "leg": ["S", "t", "o", "e", "r"], "brief": true, "zin": ["a6_steen_naam", "Hier staat een naam, en dat is Stoer."]}}
const HINTS := [["h1", "komma", "denkt", "De kar moet van het pad."], ["h2", "komma", "neutraal", "Slapen doet hij al."], ["h3", "komma", "blij", "Kijk, ik leg: de kar danst."]]

func _init() -> void: verhaal = "aflevering6"

# ------------------------------------------------------------------ de regels

func test_tweeenveertig_zinnen() -> void:
	var alle := Regels.zinnen(Regels.WIE.keys() + Regels.DOET.keys())
	gelijk(alle.size(), 42, "zeven keer zes")
	gelijk(Regels.la(spelen()["stenen_vrij"]["in"]), ALLES, "dertien stenen in de hele la")
	gelijk(Regels.zin(["gat", "loopt_weg"]), "Kijk, het gat loopt weg!", "met kijk ervoor")
	gelijk(Regels.zin_id(["gat", "loopt_weg"]), "a6_steen_gat_loopt_weg", "het id")
	for z: Array in alle:
		var n := Regels.zin(z).split(" ").size()
		waar(n >= 4 and n <= 5 and Regels.bestaat(z), "%s is een zin" % Regels.zin(z))

## Een steen met een `mits` die niet klopt ligt er nog niet; dat regelt het verhaal, voor elke vorm.
func test_stenen_die_er_nog_niet_zijn() -> void:
	var b := await open("stenen_kar", {"vlaggen": ["st_a", "beek_door", "beek_val"]})
	gelijk(Regels.la(b.invoer), ["put", "kaas", "danst", "groeit", "zingt", "kar", "vliegt", "gat", "loopt_weg"], "muis, slaapt, soep en hoed komen later")
	ruim_op()
	b = await open("stenen_markt_vrij", {"vlaggen": ["boven"]})
	waar(b.invoer["zeg"].all(func(r: Dictionary) -> bool: return not r.has("mits") and r["zin"] != ["gat", "zingt"]), "ook een grap die niet meer klopt")
	ruim_op()

func test_hobbel() -> void:
	var la := Regels.la(KAR)
	gelijk(Regels.doel(KAR, la, []), ["kar", "danst"], "de eerste goede zin")
	gelijk(Regels.doel(KAR, ["put", "kar", "groeit", "vliegt"], []), ["kar", "vliegt"], "of de eerste die kan met deze stenen")
	gelijk(Regels.grap(KAR, la, []), ["kar", "slaapt"], "eerst waar een grap bij hoort")
	waar(not Regels.grap(KAR, la, [["kar", "slaapt"]]) in Regels.goed(KAR), "een omweg lost nooit iets op")
	gelijk(Regels.los_op(KAR), [{"tik": "steen_kar"}, {"tik": "steen_danst"}, {"lees": 1}], "de oplossing")

func test_kring_in_alle_standen() -> void:
	var samen := {}
	for n in range(1, 9):
		var rij := Regels.legt(HOL, n)
		gelijk(rij.size(), 3, "drie zinnen bij %d" % n)
		gelijk(rij[0], HOL["legt"]["kring"][n - 1], "de eerste bij %d" % n)
		waar(rij[0] != rij[1] and rij[1] != rij[2] and rij[0] != rij[2], "drie verschillende")
		for z: Array in rij: for s: String in z: samen[s] = true
	gelijk(samen.size(), 13, "samen alle dertien stenen")

func test_keur() -> void:
	for in_: Dictionary in [LEREN, KAR, HOL, NAAM]: gelijk(Regels.keur(in_), [], "in orde")
	waar(not Regels.keur(KAR.merged({"la": ["put", "danst"]}, true)).is_empty(), "een hobbel zonder oplossing")
	waar(not Regels.keur(LEREN.merged({"la": ["put", "danst", "vis"]}, true)).is_empty(), "een steen die niet bestaat")
	waar(not Regels.keur(LEREN.merged({"zeg": [{"zin": ["put", "eet"], "zeg": []}]}, true)).is_empty(), "een grap bij een zin die niet bestaat")

func test_regels_van_het_verhaal() -> void:
	var rij := [{"zin": ["muis", "groeit"], "plek": "markt", "zeg": ["a"]}, {"zin": ["muis", "groeit"], "zeg": ["b"]}, {"zin": ["*", "*"], "zeg": ["d"]}]
	gelijk(Regels.regel(rij, ["muis", "groeit"], "markt")["zeg"], ["a"], "op de markt")
	gelijk(Regels.regel(rij, ["muis", "groeit"], "tunnel")["zeg"], ["b"], "ergens anders")
	gelijk(Regels.regel(rij, ["put", "groeit"], "tunnel")["zeg"], ["d"], "en anders de laatste")

# ------------------------------------------------------------------ op het scherm

func test_vinger_past_overal() -> void:
	for q: Array in [["stenen_markt", LEREN], ["stenen_kar", KAR]]:
		var b := await open(q[0], {"maat": KLEIN, "in": q[1].merged({"begin": []}), "stand": {"geweest": [["put", "danst"], ["put", "groeit"]]}})
		var v := b.vlakken()
		for k: String in v:
			if not (k.begins_with("steen_") or k.begins_with("vak_") or k == "klaar"): continue
			waar(v[k].size.x >= 43.9 and v[k].size.y >= 43.9, "%s is groot genoeg: %s" % [k, v[k]])
			waar(Rect2(0, 0, 360, 640).encloses(v[k]), "%s ligt in beeld: %s" % [k, v[k]])
			for m: String in v: if m > k and m.begins_with("steen_") and k.begins_with("steen_"): waar(v[k].grow(-1.5).intersection(v[m].grow(-1.5)).get_area() < 1.0, "%s en %s over elkaar" % [k, m])
		ruim_op()

func test_wisselen_en_terug() -> void:
	var b := await open("stenen_markt", {"in": LEREN.merged({"begin": []}, true)})
	await stap({"sleep": ["steen_put", "vak_wie"]})
	gelijk(b.la.zin(), ["put", ""], "slepen legt hem erin")
	await stap({"sleep": ["steen_danst", "vak_wie"]})
	gelijk(b.la.zin(), ["put", "danst"], "een hoekige gaat ook boven het ronde vakje naar zijn eigen vakje")
	gelijk(st()["spel"]["zet"], {"lees": 1}, "dan is er iets te lezen")
	await speel_uit(b, 0, 0, func() -> bool: return b.deel == "leg" and b.toneel.wie != "")
	gelijk(b.toneel.wie, "put", "en weer leggen; de put danst door")
	await tik("steen_danst")
	gelijk(b.la.zin(), ["put", ""], "een tik haalt hem eruit")
	gelijk(b.toneel.wie, "", "en het houdt op")
	await tik("steen_kaas")
	gelijk(b.la.zin(), ["kaas", ""], "een andere ronde steen neemt de plaats in")
	gelijk(bewaard.back()["geweest"], [["put", "danst"]], "onthouden")
	await tik("weg")
	gelijk(uit, [{"weg": true}], "weggaan mag altijd")
	await beelden(3)
	b = await nog_eens("stenen_markt")
	gelijk(b._geweest, [["put", "danst"]], "en daar gaat het verder")
	ruim_op()

## Een steen die terug in de la schuift houdt niets op, ook als er daarna niets meer gelegd wordt.
func test_een_steen_terug_in_de_la() -> void:
	var b := await open("stenen_markt_vrij", {"vlaggen": STENEN, "stand": {"geweest": [["put", "danst"]]}})
	Hoofd.rust = false
	b.la.leg_neer(b.la.steen("put"))
	b.la.pak_terug(b.la.steen("put"))
	for i in 200: if b.la.onderweg(): await beelden()
	gelijk(st()["spel"]["zet"], {"tik": "klaar"}, "klaar mag meteen")
	Hoofd.rust = true
	ruim_op()

func test_drie_keer_mis_en_dan_een_hint() -> void:
	var b := await open("stenen_kar", {"vlaggen": STENEN, "in": KAR.merged({"zeg": [], "begin": [], "slot": []}, true)})
	var hints: Array = spelen()["stenen_kar"]["hints"]
	for z: Array in [["put", "danst"], ["kar", "slaapt"], ["kaas", "groeit"]]:
		for i in 6: if Regels.steen_naar(z, b.la.zin()[0], b.la.zin()[1]) != "": await tik("steen_" + Regels.steen_naar(z, b.la.zin()[0], b.la.zin()[1]))
		for i in 9: if st()["spel"]["zet"].has("lees"): await stap({"lees": 1})
		await beelden(3)
	gelijk(st().get("tekst"), hints[0][3], "Komma zegt vanzelf de eerste hint")
	await tik("verder")
	for i in 2:
		await tik("hint")
		gelijk(st().get("tekst"), hints[i + 1][3], "hint %d" % (i + 2))
		await tik("verder")
	await beelden(20)
	gelijk(b.la.zin(), ["kar", "danst"], "bij de derde legt hij de zin")
	await speel_uit(b)
	gelijk(uit, [{"uit": "goed"}], "en het kind leest hem")
	ruim_op()

## Alle 42 zinnen echt laten bewegen, tien tellen lang, op een plek met echte dingen; daarna staat alles er weer.
func test_elke_beweging_loopt_en_ruimt_op() -> void:
	h = await hoofd()
	var w: Scherm = await h.ga("wereld", {"plek": "markt", "speler": "hond@speler", "maatje": "muis@komma", "leven": false})
	await beelden(3)
	var t := Toneel.new()
	h.add_child(t)
	t.begin(w, {"echt": {"put": "markt/put", "kaas": "markt/kaas", "kar": "markt/kar", "muis": "maatje"}})
	var toneel_: Node = w.toneel()
	var was := toneel_.get_child_count()
	Hoofd.rust = false
	for z: Array in Regels.zinnen(Regels.WIE.keys() + Regels.DOET.keys()):
		t.start(z, {"noten": "lhmhl" if z[0] == "put" else ""})
		waar(t._pop != null, "%s: er doet iemand mee" % Regels.zin(z))
		for i in 200:
			t._process(0.05)
			t._pop._process(0.05)
		waar(absf(t._pop.opzij) < 400.0 and t._pop.hoog < 300.0 and t._pop.hoog > -20.0, "%s: blijft in de buurt (%s, %s)" % [Regels.zin(z), t._pop.opzij, t._pop.hoog])
		t.laat_los()
	Hoofd.rust = true
	await beelden(2)
	for id: String in ["put", "haan", "kaas", "kar"]:
		waar(w.dingen()[id]["s"].visible and not w.dingen()[id]["bezig"], "%s staat er weer" % id)
	waar(w.dier("maatje").lijf().visible, "Komma ook")
	var rest := toneel_.get_children().filter(func(n: Node) -> bool: return not n is Toneel.Noot).size()          # de noten zweven nog even door en ruimen zichzelf op
	waar(rest <= was, "geen rommel: %d erbij" % (rest - was))
	t.free()
	_vrij()

## De oplossing van een hobbel laat het ding staan waar het hoort, ook als het eerst ergens anders stond.
func test_de_kar_komt_op_zijn_plaats() -> void:
	for doet: String in ["danst", "vliegt", "loopt_weg"]:
		h = await hoofd()
		var w: Scherm = await h.ga("wereld", {"plek": "tunnel", "speler": "hond@speler", "maatje": "muis@komma", "leven": false})
		await beelden(3)
		var kar: Dictionary = w.dingen()["kar"]
		kar["schuif"] = Vector2(-60, 30)
		w.schuif_op(kar)
		var t := Toneel.new()
		h.add_child(t)
		t.begin(w, {"echt": {"kar": "tunnel/kar"}})
		Hoofd.rust = false
		t.start(["kar", doet], {"goed": {"ding": "tunnel/kar"}})
		for i in 240:
			t._process(0.05)
			if t.klaar: break
		waar(t.klaar, doet + ": hij komt aan")
		t.laat_los()
		Hoofd.rust = true
		await beelden(2)
		waar(kar["s"].visible, doet + ": hij staat er")
		gelijk(kar["s"].position, (kar["px"] as Vector2).round(), doet + ": op zijn plaats")
		t.free()
		_vrij()

## `naar`: de kar die dwars staat is een eigen ding; na de zin is die weg en staat de kar op het spoor. `beeld`: hetzelfde ding in een ander beeld.
func test_een_ander_ding_of_een_ander_beeld() -> void:
	h = await hoofd()
	Platen.leg_erbij("tunnel", {"dingen": [{"id": "kar_dwars", "plaat": "kar#0", "beeld": ["kar#0"], "x": 58.0, "z": 78.0, "y": 0, "d": 0, "ver": false, "ms": 120, "lus": false},
		{"id": "gat", "atlas": "stenen", "plaat": "gat#0", "beeld": ["gat#0"], "x": 60.0, "z": 106.0, "y": 0, "d": 0, "ver": false, "ms": 120, "lus": false}]})
	var w: Scherm = await h.ga("wereld", {"plek": "tunnel", "speler": "hond@speler", "maatje": "muis@komma", "leven": false})
	await beelden(3)
	var d: Dictionary = w.dingen()
	w.zet_beeld("kar", "kar#leeg")
	var t := Toneel.new()
	h.add_child(t)
	t.begin(w, {"echt": {"kar": "tunnel/kar_dwars", "gat": "tunnel/gat"}})
	for q: Array in [[["kar", "vliegt"], {"naar": ["tunnel/kar", "kar#0"]}], [["gat", "groeit"], {"beeld": "put#0"}], [["gat", "danst"], {"beeld": "put#0"}]]:
		w.zet_beeld("gat", "gat#0")
		for rustig: bool in [false, true]:
			Hoofd.rust = rustig
			t.start(q[0], {"goed": q[1]})
			for i in 240:
				t._process(0.05)
				if t.klaar: break
			waar(t.klaar, "%s komt aan" % [q[0]])
			t.laat_los()
			if q[0][0] == "kar":
				waar(not d["kar_dwars"]["s"].visible and d["kar_dwars"]["weg"], "de dwarse kar is weg")
				gelijk(d["kar"]["naam"], "kar#0", "en staat op het spoor")
				waar(d["kar"]["s"].visible and not d["kar"]["bezig"], "te zien, en los")
				w.zet_beeld("kar_dwars", "kar#0")
			else: gelijk(d["gat"]["naam"], "put#0", "het gat heeft zijn nieuwe beeld")
	Hoofd.rust = true
	Platen.leg_erbij()
	t.free()
	_vrij()

## Deze drie spelen zonder verhaal.
func _vrij() -> void:
	Platen.leg_erbij()
	_vp.free()
	Hoofd.rust = false

func test_liggend() -> void:
	for q: Array in [["stenen_markt", LEREN], ["stenen_kar", KAR], ["stenen_hol", HOL], ["stenen_naam", NAAM], ["stenen_vrij", {}]]: for maat in BOEK:
		if maat == BOEK[1] and q[0] in ["stenen_hol", "stenen_naam"]: continue
		var b := await open(q[0], {"maat": maat, "in": q[1], "vlaggen": STENEN})
		gelijk(b.bovenkant(), b.size.y, "er ligt niets over de plek")
		if not b.toneel.klein: gelijk(b.til(), 0.0, "en ze wordt niet opgetild")
		waar(await speel_liggend(b, [], "%s op %s" % [q[0], maat], 1, true), "%s speelt uit op %s" % [q[0], maat])
		ruim_op()
