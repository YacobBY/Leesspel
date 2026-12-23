# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Aflevering 3 op haar nieuwe plekken: een spel van voor de verbouwing gaat verder, en geen pijl wijst naar een plek die er niet meer is.

const W := "res://verhaal/aflevering3/aflevering.json"

## Zoals het in de opslag stond toen de aflevering nog op vijftien plekken speelde.
func _oud(plek: String, vlaggen: Dictionary, tas: Array = [], begonnen := true) -> Aflevering:
	Staat.vlaggen = {"lot:ijs": "brul", "lot:doek": "haven", "lot:pakjes": "beer", "lot:roepers": "schaap", "ligt:doek": "haven/bij_kist"}.merged(vlaggen, true)
	Staat.tas.assign(["steen_buiten", "sleuteltje"] + tas)
	Staat.plek = plek
	Staat.verhaal = {"aflevering": "aflevering3", "speler": "poes", "zaad": 5, "begonnen": begonnen, "intro": true, "staplek": "gast"}
	return Aflevering.laad("aflevering3")

func test_een_oud_spel_gaat_verder() -> void:
	await hoofd()
	var w: Dictionary = Platen._json(W)["wereld"]
	for plek: String in ["haven", "markt", "bakkerij", "post", "station", "moestuin", "kermis", "molenbinnen", "strand", "holleboom", "openplek"]:
		var a := _oud(plek, {"begin_klaar": true, "weet_doek": true, "was:markt": true, "was:bakkerij": true, "lint:markt": true, "lint:station": true, "lint:haven": true})
		waar(Staat.plek in w["plekken"] and Staat.plek != w["thuis"], "%s: je komt uit op %s" % [plek, Staat.plek])
		gelijk(Staat.plek, w["verhuisd"].get(plek, w["verhuisd"]["*"]), "%s: op zijn nieuwe plek" % plek)
		waar(Staat.heeft("begin_klaar") and Staat.heeft("weet_doek"), "wat je al wist weet je nog")
		waar(Staat.tas.has("steen_buiten") and Staat.tas.has("sleuteltje"), "de tas is nog vol")
		waar(Staat.heeft("was:markt_kamer") and Staat.heeft("was:bakkerij_winter"), "de kaart weet waar je was")
		gelijk(Staat.aantal_lintjes(), 3, "je lintjes heb je nog")
		waar(Staat.heeft("lint:markt_kamer"), "dat van de markt hangt bij de markt")
		var ligt := str(Staat.waarde("ligt:doek", ""))
		waar(ligt.get_slice("/", 0) == Staat.waarde("lot:doek") and ligt.get_slice("/", 0) in w["plekken"], "de doek ligt ergens waar je kunt komen: %s" % ligt)
		waar(a.uitspeelbaar(), "%s: het einde is te halen" % plek)
	ruim_op()

func test_de_doek_in_de_tas_blijft_in_de_tas() -> void:
	await hoofd()
	_oud("haven", {"begin_klaar": true, "weet_doek": true, "ligt:doek": ""}, ["doek"])
	waar(Staat.tas.has("doek"), "hij zat al in de tas")
	gelijk(Staat.waarde("ligt:doek", ""), "", "en ligt dus nergens meer")
	ruim_op()

func test_thuis_was_het_begin() -> void:
	await hoofd()
	_oud("wagon", {"begin_klaar": true})
	gelijk(Staat.plek, "markt_kamer", "je wagon zit vol met sneeuw: je staat op de markt")
	_oud("wagon", {}, [], false)
	gelijk(Staat.plek, "", "nog niet begonnen: het verhaal zet je zelf op zijn beginplek")
	ruim_op()

func test_pijlen_alleen_naar_plekken_van_dit_verhaal() -> void:
	await hoofd()
	var a := _oud("kas", {"begin_klaar": true})
	Platen.leg_erbij()
	var bij := a.erbij()
	for plek: String in bij: for stuk: Dictionary in bij[plek]: Platen.leg_erbij(plek, stuk)
	Platen.zet_mee(a.pijlen())
	var w: Dictionary = a.gegevens["wereld"]
	for plek: String in w["plekken"]:
		var naar: Array = Platen.plek(plek)["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"])
		waar(not naar.is_empty(), "%s: je kunt er weer weg" % plek)
		for n: String in naar: waar(n in w["plekken"] or w["dicht"].any(func(d: Dictionary) -> bool: return d["van"] == plek and d["naar"] == n), "%s wijst naar %s" % [plek, n])
	gelijk(Platen.plek("ruine")["uitgangen"].size(), 4, "het kasteel: markt, toren, berg, en de weg naar de kijker met een bord ervoor")
	gelijk(Platen.plek("markt_kamer")["uitgangen"].filter(func(u: Dictionary) -> bool: return u["naar"] == "wagon").map(func(u: Dictionary) -> Variant: return u.get("als")), ["sleep_klaar"], "van de markt loop je naar huis zodra het kan")
	Platen.leg_erbij()
	waar(Platen.plek("ruine")["uitgangen"].any(func(u: Dictionary) -> bool: return u["naar"] == "molen"), "in een ander verhaal is alles weer gewoon")
	ruim_op()

func test_wat_er_maar_even_staat() -> void:
	await hoofd()
	Platen.leg_erbij("kas", {"alleen": [{"id": "flapruit", "als": ["niet", "begin_klaar"]}, {"blok": [24, 31, 53, 46], "als": ["niet", "sneeuw_buiten"]}]})
	var p := Platen.plek("kas")
	waar(p["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == "flapruit" and d.has("als")), "Flap staat er alleen als dat klopt")
	waar(not p["blok"].has([24, 31, 53, 46]) and p["blok_als"].size() == 1, "het blok van het bed ook")
	Platen.leg_erbij()
	ruim_op()

## Van zolder glijden jij en Komma mee: jullie zitten op de slee die getekend is, en staan daarna weer op je plek.
func test_samen_op_de_slee_van_zolder() -> void:
	var h := await hoofd()
	_oud("zolder_helling", {"begin_klaar": true})
	var w: Scherm = await h.ga("wereld", {"plek": "markt_kamer", "speler": "poes@speler", "maatje": "muis@komma", "straks": true})
	waar(not w.dier("speler").visible and not w.dier("maatje").visible, "jullie zijn nog onderweg")
	var stond: Vector2 = w.dier("speler").position
	await w.toon("markt_kamer/slee_dak", [{"zit": "speler", "x": 152, "y": 244, "houding": "juich", "kijkt": 3}, {"zit": "maatje", "x": 131, "y": 254, "houding": "blij", "kijkt": 3}, {"beeld": "slee_dak#3"}])
	waar(w.dier("speler").visible and w.dier("maatje").visible, "daar komen jullie")
	gelijk(w.dier("speler").position, Vector2(152, 244), "je zit op de slee")
	waar(w.dier("speler").z_index > w.ding("slee_dak")["s"].z_index and w.dier("maatje").z_index > w.dier("speler").z_index, "Komma stuurt, en jij zit erachter")
	await w.toon("markt_kamer/slee_dak", [{"zit": "speler"}, {"zit": "maatje"}, {"weg": true}])
	gelijk(w.dier("speler").position, stond, "en je staat weer op je plek")
	await w.toon("markt_kamer/slee_dak", [{"zit": "speler", "x": 152, "y": 244, "houding": "juich", "kijkt": 3}])
	await w.dier("speler").ga(PackedVector2Array([Vector2(94, 110)]))
	waar(w.dier("speler").voxel.distance_to(Vector2(94, 110)) < 1.0, "wie wegloopt terwijl hij nog zit, stapt vanzelf af")
	ruim_op()

## De hut van Dot: de deur gaat pas open als de pakjes weg zijn, en van elke vlok die je kunt maken is er een plaat, overal waar hij terugkomt.
func test_de_hut_en_jouw_vlok() -> void:
	var h := await hoofd()
	var a := _oud("sneeuwtop", {"begin_klaar": true, "dot_gezien": true, "slee_geleerd": true})
	Platen.leg_erbij()
	var bij := a.erbij()
	for plek: String in bij: for stuk: Dictionary in bij[plek]: Platen.leg_erbij(plek, stuk)
	waar("rodedeur" in a.dicht("sneeuwtop"), "er staan nog pakjes voor de deur")
	gelijk(a.toestanden("sneeuwtop")["deur_kier"]["beeld"], "", "en hij is dicht")
	Staat.zet("pakjes_klaar")
	waar(not "rodedeur" in a.dicht("sneeuwtop"), "de pakjes zijn weg")
	gelijk(a.toestanden("sneeuwtop")["deur_kier"]["beeld"], "deur_kier", "de deur staat op een kier")
	waar(not a.toestanden("vlokken").has("muurvlok"), "aan de laatste spijker hangt nog niets")
	Staat.zet("vlok_gemaakt")
	for hart: String in ["ster", "rond", "hart"]:
		for rand: String in ["punt", "boog", "bol"]:
			waar(Dal.zet("vlok.1", hart) and Dal.zet("vlok.2", rand), "%s met %s" % [hart, rand])
			waar(Platen.heeft_ding("vlokken", Dal.vul(a.toestanden("vlokken")["muurvlok"]["beeld"])), "aan de muur: %s %s" % [hart, rand])
			for n: String in ["hart_{vlok.1#}", "vlok_{vlok.1#}_{vlok.2#}", "raam_vlok_{vlok.1#}_{vlok.2#}"]: waar(Platen.heeft_ding("vlokken", Dal.vul(n)), "in de hut: " + Dal.vul(n))
			for n: String in ["jouwvlok_{vlok.1#}_{vlok.2#}", a.gegevens["wereld"]["vlok"]["beeld"]]: waar(Platen.heeft("dal3", Dal.vul(n)), "buiten: " + Dal.vul(n))
	gelijk(Dal.tekst("vlok"), "hart met bolletjes", "zo zeg je het")
	var w: Scherm = await h.ga("wereld", {"plek": "markt_kamer", "speler": "poes@speler", "maatje": "muis@komma"})
	var d := {"g": {}, "s": Sprite2D.new(), "px": Vector2(135, 100), "schuif": Vector2.ZERO}
	w.toneel().add_child(d["s"])
	await w.call("_dwarrel", d, 200.0)
	var neus: Vector2 = d["s"].position - w.dier("maatje").position
	waar(absf(neus.x) == 15.0 and neus.y == -19.0 and w.dier("maatje").kijkt in [0, 3], "hij landt op de neus van Komma, en die kijkt naar ons: %s" % neus)
	Platen.leg_erbij()
	ruim_op()

func test_vorige_keer_is_wat_je_uit_hebt() -> void:
	await hoofd()
	var van: Callable = (load("res://schermen/vorige/vorige.gd") as GDScript).van
	Staat.boek = {}
	gelijk(van.call("aflevering3"), "", "nog niets uit: geen bladzij die het slot verklapt")
	Staat.boek = {"klaar": {"aflevering1": {"keer": 1}}}
	gelijk(van.call("aflevering3"), "aflevering1", "verhaal 2 is nog niet uit")
	Staat.boek = {}
	ruim_op()

## Dot vraagt om twee pakjes: het kaartje daarvoor ligt bovenaan tot ze allebei weg zijn, wat je ook al vroeg. En de want trekt Komma meteen aan.
func test_het_tweede_pakje_en_de_want() -> void:
	await hoofd()
	var a := _oud("sneeuwtop", {"begin_klaar": true, "dot_gezien": true, "slee_geleerd": true, "muts_gezien": true, "weet_muts": true})
	for keer in 3:
		var k := a.kaartjes("dot", "hub")
		gelijk([k.size(), k[0]["id"], k[0]["grijs"], k[-1]["id"]], [3, "pakje", false, "dag"], "keer %d: het pakje bovenaan, dag onderaan" % keer)
		a.kies("dot", "hub", "pakje")
		if keer == 0: Staat.zet("pakje_1")
	Staat.zet("pakje_2")
	waar(a.kaartjes("dot", "hub").all(func(k: Dictionary) -> bool: return k["id"] != "pakje"), "er zijn geen pakjes meer")
	a.voer_uit(a.gegevens["gesprekken"]["dot"]["knopen"]["klaar"]["dan"].filter(func(g: Array) -> bool: return g[0] == "kleed"))
	gelijk(Kleren.draagt("komma").get("hals"), "k_want", "Komma heeft zijn want aan")
	ruim_op()
