# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Formaat 2 in de motor (kern/aflevering.gd), met de proefaflevering verhaal/proef2: elke voorwaarde, elk gevolg en elke sleutel komt daar een keer in voor.
## Dat zij uit te spelen is en dat niemand vastloopt staat in test_aflevering.gd (de paden).

const GEVOLGEN := ["zet", "geef", "neem", "zeg", "gesprek", "lees", "ga", "dal", "kleed", "staart", "als", "speel", "blad", "toon", "doe", "loop", "opdracht", "draag", "weer", "muziek", "wijsje", "foto", "rust"]
const VOORWAARDEN := ["niet", "en", "of", "heeft", "dal", "klaar", "draagt", "kleed", "grapjes", "grapje", "lintjes", "hier"]
const SLEUTELS := ["motor", "aankomst", "na_lezen", "dracht", "spelen", "gesprekjes", "kleedpraat", "beloning", "begin", "bekend", "tijd", "erbij", "vol", "grapjes", "rammelt", "per_regel", "steen", "ijs", "laag", "leeg", "nadert", "echo", "vrij", "geeft", "vorm", "slaapt"]

var a: Aflevering

func _init() -> void:
	Dal.dwing = {}
	Staat.wis_alles()
	a = Aflevering.laad("proef2")
	a.begin("hond", 3)

func _zoek(x: Variant, woorden: Dictionary, sleutels: Dictionary) -> void:
	if x is Array:
		if not x.is_empty() and x[0] is String: woorden[x[0]] = true
		for y in x: _zoek(y, woorden, sleutels)
	elif x is Dictionary:
		for k in x:
			sleutels[k] = true
			_zoek(x[k], woorden, sleutels)

func test_alles_komt_voor() -> void:
	var woorden := {}
	var sleutels := {}
	_zoek(a.gegevens, woorden, sleutels)
	for w: String in GEVOLGEN + VOORWAARDEN: waar(woorden.has(w), "proef2 gebruikt %s" % w)
	for s: String in SLEUTELS: waar(sleutels.has(s), "proef2 heeft de sleutel %s" % s)

func test_alleen_wat_af_is_staat_in_de_lijst() -> void:
	waar(Aflevering.lijst().any(func(x: Dictionary) -> bool: return x["id"] == "aflevering1"), "aflevering 1 is af")
	waar(not Aflevering.lijst().any(func(x: Dictionary) -> bool: return x["id"] == "proef2"), "een kind ziet het niet")
	waar(Aflevering.lijst(true).any(func(x: Dictionary) -> bool: return x["id"] == "proef2"), "een proef wel")

func test_voorwaarden() -> void:
	Dal.zet("kleur", "roze")
	Staat.boek["klaar"] = {"aflevering1": {"keer": 1}}
	Staat.grapje("markt/haan")
	Staat.zet("lint:markt")
	Staat.plek = "markt"
	Kleren.geef("toverhoed")
	Kleren.draag("speler", "hoofd", "toverhoed/blauw")
	for v: Array in [["dal", "kleur", "roze"], ["dal", "kleur"], ["dal", "wagon", "trage_slak"], ["dal", "wagon.2", "slak"], ["klaar", "aflevering1"], ["draagt", "speler", "toverhoed"], ["draagt", "speler", "toverhoed/blauw"],
			["draagt", "komma", "knapzak"], ["kleed", "toverhoed"], ["grapjes", 1], ["grapje", "markt/haan"], ["lintjes", 1], ["hier", "markt"]]: waar(a.klopt(v), "%s klopt" % [v])
	for v: Array in [["dal", "kleur", "goud"], ["dal", "wagon"], ["klaar", "aflevering2"], ["draagt", "speler", "pet"], ["draagt", "speler", "toverhoed/rood"], ["kleed", "pet"], ["grapjes", 2], ["grapje", "markt/put"], ["lintjes", 2],
			["hier", "bakkerij"]]: waar(not a.klopt(v), "%s klopt niet" % [v])
	gelijk([a.waarde("dal.kleur"), a.waarde("dal.wagon.1")], ["roze", "trage"], "per over het dal")

func test_platslaan() -> void:
	var l := [["zet", "x"], ["als", "x", [["zet", "ja"]], [["zet", "nee"], ["als", ["niet", "x"], [["geef", "lepel"]]]]], ["als", "x", [["zet", "nooit"]]], ["lees", "broodrijm"], ["zet", "later"]]
	gelijk(a.plat(l), [["zet", "x"], ["zet", "nee"], ["geef", "lepel"], ["lees", "broodrijm"], ["zet", "later"]], "allemaal zoals het voor de lijst was")
	gelijk(a.voer_uit(l), [["lees", "broodrijm"], ["zet", "later"]], "tot waar het kind weg kan")
	gelijk([Staat.heeft("x"), Staat.heeft("nee"), Staat.in_tas("lepel"), Staat.heeft("later")], [true, true, true, false], "gedaan")

func test_wat_blijft() -> void:
	gelijk(a.voer_uit([["dal", "kleur", "rood"], ["kleed", "slaapmuts"], ["kleed", "bloempot", "aan"], ["staart", "blad_{kleur#}"], ["foto", 1], ["speel", "kar_los"], ["zet", "kar_los"]]),
		[["foto", 1], ["speel", "kar_los"], ["zet", "kar_los"]], "de regie krijgt de rest")
	gelijk([Dal.waarde("kleur"), Kleren.heeft("slaapmuts"), Kleren.draagt("speler").get("hoofd", ""), Staat.boek["staart"]], ["rood", true, "bloempot", ["blad_rood"]], "in het boek")
	gelijk(a.voer_uit([["rust"], ["zet", "x"]]), [["rust"], ["zet", "x"]], "bij een rustpunt wacht de rest")
	var voor := Staat.als_tekst()
	waar(a.uitspeelbaar(), "uit te spelen")
	gelijk(Staat.als_tekst(), voor, "in gedachten spelen verandert niets, ook niet in het dal of de kast")

func test_namen_in_alles() -> void:
	Dal.zet("wagon", "stille_sok")
	Dal.zet("kleur", "roze")
	waar(a.zinnen(a.gegevens["dingen"]["markt/kar"]["kijk"])[0]["tekst"].begins_with("Dat is De Stille Sok."), "een dierzin")
	gelijk(a.kaartjes("feest", "zing")[0]["tekst"], "De Stille Sok rijdt voorop!", "een kaartje")
	gelijk(a.spel("kar_los")["in"]["zin"][1], "Duw De Stille Sok de markt op.", "een speelvorm")
	gelijk(Dal.bladzij("proef2")[1]["tekst"], "De kar heet nu De Stille Sok.", "de bladzij")
	Staat.zet("kar_los")
	for g in [a.slot(), a.vooraf(), a.doelen(), a.sporen(), a.hint("markt"), a.namen("markt"), a.grapjes("markt"), a.erbij(), a.leesding("broodrijm"), a.toestanden("bakkerij")]: waar(not str(g).contains("{wagon") and not str(g).contains("{kleur"), "geen accolade: %s" % [g])

func test_tijd() -> void:
	gelijk(a.tijd("markt"), {"jaar": "herfst", "weer": "blad", "licht": "dag", "kleur": "dof", "wind": "ja"}, "het begin")
	gelijk(a.tijd("bakkerij")["weer"], "", "binnen geen blad: per eigenschap telt de eerste regel die hem noemt")
	Dal.zet("kleur", "rood")
	Staat.zet("kleur_gekozen")
	Staat.zet("nacht_er")
	gelijk(a.tijd("markt"), {"jaar": "herfst", "weer": "blad", "licht": "nacht", "kleur": "rood", "wind": "ja"}, "jouw kleur, in de nacht")
	waar(a.is_avond("markt") and a.waait("markt"), "nacht en wind")
	var een := Aflevering.laad("aflevering1")
	Staat.begin_opnieuw()
	gelijk(een.tijd("markt"), {"jaar": "", "weer": "", "licht": "dag", "kleur": "", "wind": "nee"}, "aflevering 1 vraagt geen jaargetijde, en de wind slaapt")
	Staat.zet("wind_terug")
	gelijk([een.waait(), een.is_avond()], [true, true], "tot hij terug is")

func test_binnenkomen() -> void:
	gelijk(a.aankomst("markt"), [], "niets")
	gelijk(a.aankomst("bakkerij")[0][0], "zeg", "de eerste keer")
	gelijk(a.aankomst("bakkerij"), [], "eens is eens")
	Staat.zet("brood_op")
	gelijk(a.aankomst("markt").map(func(g: Array) -> String: return g[0]), ["toon", "draag", "blad", "lees"], "de eerste plek waar het klopt")
	gelijk(a.aankomst("bakkerij"), [], "en daarna nergens meer")
	gelijk(a.na_lezen("markt"), [], "nog niet")
	Staat.zet("weet_lepel")
	gelijk([a.na_lezen("markt").size(), a.na_lezen("bakkerij").size()], [1, 0], "de put puft")

func test_om_de_beurt() -> void:
	var wie := func(p: String) -> Array: return a.dieren(p).map(func(d: Dictionary) -> String: return d["id"])
	gelijk(wie.call("bakkerij"), ["bol", "roest"], "de eerste keer")
	a.aankomst("bakkerij")
	gelijk(wie.call("bakkerij"), ["bol", "roest"], "hij blijft zolang jij blijft")
	a.aankomst("markt")
	gelijk(wie.call("bakkerij"), ["bol", "dommel"], "de volgende keer een ander")

func test_wat_bewoners_ervan_vinden() -> void:
	gelijk(a.dracht("markt"), {}, "niemand draagt iets")
	Staat.zet("brood_op")
	Staat.zet("nacht_er")
	gelijk(a.dracht("markt"), {"dons": "slaapmuts", "flap": "pet", "bol": "pet"}, "eigen regel eerst, dan iedereen")
	waar(a.vol(), "en het mag vol zijn")
	gelijk(a.kleedpraat("dons"), [], "gewone kleren: niets te zeggen")
	Kleren.draag("speler", "hoofd", "toverhoed")
	gelijk(a.kleedpraat("dons").size(), 1, "iets op je kop")
	Kleren.draag("speler", "hoofd", "bloempot")
	gelijk(a.kleedpraat("dons"), [], "een keer per verhaal")
	gelijk(a.kleedpraat("bol"), [], "Bol zegt er niets van")

func test_wat_iemand_bij_zich_houdt() -> void:
	Staat.plek = "markt"
	Staat.zet("brood_op")
	gelijk([a.klopt(["draagt", "bol", "tulp"]), a.klopt(["draagt", "bol", "pet"])], [false, true], "ook bij een bewoner te vragen")
	a.houdt("bol", "tulp", "kar_los")
	waar(Staat.uit_tekst(Staat.als_tekst()), "het gaat mee in de opslag")
	gelijk([a.dracht("markt")["bol"], a.klopt(["draagt", "bol", "tulp"]), a.klopt(["draagt", "bol", "pet"])], ["tulp+pet", true, true], "bij wat hij toch al op heeft")
	Staat.zet("kar_los")
	gelijk(a.dracht("markt")["bol"], "pet", "tot die vlag")

func test_klikgrapjes_van_nu() -> void:
	gelijk([a.grapjes("markt").has("kaas"), a.grapjes("markt")["luik"]["uit"]], [true, false], "eerst")
	Staat.zet("brood_op")
	Staat.zet("weet_lepel")
	gelijk([a.grapjes("markt").has("kaas"), a.grapjes("markt")["luik"]["uit"], a.grapjes("markt")["haan"]["uit"]], [false, true, false], "`als` klopt niet meer: het gewone grapje; `uit`: niemand thuis")

func test_een_gesprekje_met_een_ding() -> void:
	Staat.zet("brood_op")
	a.houdt("bol", "tulp", "kar_los")
	Staat.plek = "markt"
	for id: String in ["putjes", "stok"]: a.gesprekje_gehoord(id)
	gelijk(a.gesprekje("markt").get("wie"), ["dons", "taart"], "de taart woont nergens, maar zij staat hier")

func test_gesprekje() -> void:
	Dal.dwing = {"dader": "knol"}
	var g := a.gesprekje("markt")
	gelijk([g["id"], g["wie"], g["zeg"].size()], ["putjes", ["dons", "knol"], 4], "Dons en Knol")
	a.gesprekje_gehoord("putjes")
	gelijk(a.gesprekje("markt"), {}, "een keer")
	Dal.dwing = {}
	gelijk(a.gesprekje("markt")["id"], "stok", "staat Flap er, dan die")
	gelijk(a.gesprekje("bakkerij"), {}, "daar niet")

func test_rammelen_en_lintjes() -> void:
	Staat.pak("steen_genoeg")
	Staat.plek = "markt"
	gelijk(a.rammelt(), [], "hier hoort hij niet")
	Staat.plek = "bakkerij"
	gelijk(a.rammelt(), ["steen_genoeg"], "hier wel")
	gelijk(a.beloning(), [], "nog geen lintjes")
	Staat.zet("lint:markt")
	Staat.zet("lint:bakkerij")
	gelijk(a.beloning()[0], ["kleed", "toverhoed"], "genoeg")
	gelijk(a.beloning(), [], "een keer")

func test_speelvorm() -> void:
	var s := a.spel("kar_los")
	gelijk([s["vorm"], s["hints"].size(), s["geeft"], s["vrij"]], ["proefspel", 2, ["baan"], false], "gegevens")
	gelijk([a.spel_uit("kar_los", "goed", {"baan": "ballon", "kleur": "rood"})[0], Dal.waarde("baan"), Dal.gekozen("kleur")], [["zet", "kar_los"], "ballon", false], "alleen wat hij mag geven")
	gelijk(a.spel_uit("kar_los", "onzin")[0], ["zet", "kar_los"], "een onbekende uitkomst is de eerste")
	gelijk([a.spel_uit("kar_vrij", "goed"), a.spel("bestaat_niet")], [[], {}], "voor de lol: geen gevolgen")
	Staat.verhaal["spel"] = {"id": "weg", "stand": {}}
	a.herstel()
	waar(not Staat.verhaal.has("spel"), "een speelvorm die er niet meer is")

func test_leesding_met_meer() -> void:
	var l := a.leesding("broodrijm_goed")
	gelijk([l["steen"], l["laag"], l["per_regel"].size(), l["regels"].size()], ["laatste", true, 2, 2], "per regel een rijtje")
	gelijk([a.leesding("natbord")["leeg"], a.leesding("natbord")["ijs"], a.leesding("brief")["nadert"]["figuur"]], ["eerste", "laatste", "bol"], "leeg, ijs en nadert")
	waar(not Aflevering.laad("aflevering1").leesding("slaaprijm").has("per_regel"), "aflevering 1 niet")

func test_opnieuw() -> void:
	Staat.boek["klaar"] = {"proef2": {"keer": 1}}
	Staat.boek["dal"] = {"kleur": "roze"}
	a.begin("vos", 4)
	waar(Staat.verhaal["opnieuw"], "het was al eens uit")
	a.voer_uit([["dal", "kleur", "rood"]])
	gelijk([Staat.boek["dal"]["kleur"], Dal.waarde("kleur"), Staat.boek["speler"]], ["roze", "rood", "vos"], "eerst in het klad")
