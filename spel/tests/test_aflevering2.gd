# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Aflevering 2 zelf, op de plekken waar de regie iets bijzonders doet: wie maar doorgaat tot hij zit, een dichte weg met een bord, een bewoner die komt aanlopen,
## de laatste wagon op het lege zijspoor, en de gast die bij elk bezoek een ander is.

var h: Hoofd

func st() -> Dictionary: return h.stand()

func klaar() -> void:
	h.stop_verhaal()
	Platen.leg_erbij()
	Platen.zet_jaar("")
	Staat.boek = {}
	ruim_op()

const KLAAR := ["begin_klaar", "ebbe_blij", "gelezen_roest", "gelezen_dommel", "weet_bord", "steen_los", "door_gezegd", "lijn_geleerd", "opdracht_gehoord", "trein_goed", "boom_op",
	"hoorn_recht", "baan_gekozen", "steen_erin", "rijm_goed", "kleur_gekozen"]

func op(plek: String, vlaggen: Array, tas: Array = [], dal := {}, lot := {}) -> Node:
	h = await hoofd()
	Oor.nu = "geen"
	Staat.boek = {"speler": "hond", "klaar": {"aflevering1": {"keer": 1, "dader": "knol", "laatste": {"dader": "knol"}}}, "dal": {"dader": "knol"}.merged(dal)}
	Staat.verhaal = {"aflevering": "aflevering2"}
	Aflevering.dwing = {"door": "roest", "bord": "tent", "opdracht": "terug", "nacht": "flap"}.merged(lot, true)
	Aflevering.laad("aflevering2").begin("hond", 5)
	Aflevering.dwing = {}
	for v: String in vlaggen: Staat.zet(v)
	for v: String in tas: Staat.pak(v)
	Staat.plek = plek
	Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true, "dal": dal})
	h.begin_verhaal()
	await beelden(10)
	return h.scherm

func test_wie_de_steen_heeft_gaat_door_tot_hij_zit() -> void:
	var w: Node = await op("haven_kade", ["begin_klaar"], ["kaartje", "stopbord"])
	gelijk(w.dier("roest").houding, "praat", "hij praat aan een stuk door")
	await Verhaal.nu.doe([["zet", "steen_los"]])
	gelijk(w.dier("roest").houding, "", "en dan is het stil")
	await klaar()

func _pijlen(w: Node) -> Array: return w.plek["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"])

func test_bij_de_tunnel_hangt_een_bord_en_er_is_geen_pijl() -> void:
	var w: Node = await op("station", ["begin_klaar"], ["kaartje"])
	gelijk(Verhaal.nu.afl.tik("station", "tunnelbord"), [["lees", "tunnelbord"]], "het bord bij de donkere tunnel")
	waar(not "tunnel" in _pijlen(w), "die plek is er in dit verhaal niet")
	waar("loc" in _pijlen(w), "je kunt de trein in")
	await klaar()

func test_de_heg_rijdt_weg() -> void:
	const NA := ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar", "naam_gekozen", "op_plank", "regel_gekozen", "slot_klaar", "zag:einde"]
	for na: bool in [false, true]:
		var w: Node = await op("markt_tafel", KLAAR + (NA if na else []), ["kaartje"], {"kleur": "rood"})
		var a := Verhaal.nu.afl
		gelijk(a.verdwenen("heg"), na, "weg pas als de trein rijdt")
		gelijk(["heg" in _pijlen(w), a.uitgang("markt_tafel", "heg")["open"], a.uitgang("heg", "markt_tafel")["open"]], [not na, not na, true], "de pijl en de weg erheen; wie er nog staat komt er wel uit")
		Staat.zet("was:heg")
		var k := h.leg_op("kaart", {"hier": "markt_tafel"})
		await beelden(2)
		gelijk([k._plekken.has("heg"), k._plekken.has("wagon"), k._plekken.has("vijver"), k._plekken.size()], [not na, na, false, 7], "op de kaart staan alleen de plekken van dit verhaal, en de wagon pas als hij er is")
		k.klaar.emit({})
		await klaar()
	await op("heg", KLAAR + NA, [], {"kleur": "rood"})
	gelijk(Staat.plek, "markt_tafel", "wie met een oud spel in de weggereden heg stond begint op de markt")
	await klaar()

## Zo zag een half spel eruit van voor aflevering 2 nieuwe plekken kreeg (23 december). Niets mag weg zijn.
func test_een_half_spel_van_voor_de_verhuizing() -> void:
	for q: Array in [["vijver", "vijver", "haven_kade", "haven_kade"], ["post", "moestuin", "markt_tafel", "heg"], ["boomhut", "bosrand", "boomhut_lijn", "boomhut_lijn"], ["kermis", "kermis", "tent", "tent"], ["zolder", "kermis", "tent", "tent"], ["markt", "vijver", "markt_tafel", "haven_kade"]]:
		h = await hoofd()
		Staat.verhaal = {"aflevering": "aflevering2", "speler": "poes", "zaad": 5, "staplek": "speler", "begonnen": true, "intro": true}
		Staat.vlaggen = {"lot:door": "bol", "lot:bord": q[1], "lot:opdracht": "terug", "lot:nacht": "flap", "ligt:stopbord": q[1] + "/ergens", "begin_klaar": true, "ebbe_blij": true, "weet_bord": true,
			"was:markt": true, "was:post": true, "was:vijver": true, "keer:markt": 3, "lint:markt": true, "lint:bakkerij": true, "lint:vuurtoren": true, "lint:kermis": true}
		Staat.tas = ["kaartje"]
		Staat.plek = q[0]
		var a := Aflevering.laad("aflevering2")
		gelijk([Staat.plek, Staat.waarde("lot:bord")], [q[2], q[3]], "van %s, met het bord bij %s" % [q[0], q[1]])
		waar(str(Staat.waarde("ligt:stopbord")).begins_with(q[3] + "/"), "het bord ligt op zijn nieuwe plek: %s" % Staat.waarde("ligt:stopbord"))
		gelijk([Staat.tas, Staat.heeft("ebbe_blij"), Staat.heeft("was:markt_tafel"), Staat.aantal_lintjes()], [["kaartje"], true, true, 4], "alles wat het kind had is er nog, ook vier lintjes")
		waar(a.uitspeelbaar(), "en het is uit te spelen")
		await klaar()
	h = await hoofd()                                          # met het bord al in de tas, en nog in het allereerste gesprek
	Staat.verhaal = {"aflevering": "aflevering2", "speler": "poes", "zaad": 5, "staplek": "speler", "intro": true}
	Staat.vlaggen = {"lot:door": "roest", "lot:bord": "moestuin", "lot:opdracht": "terug", "lot:nacht": "knol", "ligt:stopbord": ""}
	Staat.tas = ["stopbord"]
	Staat.plek = "markt"
	Aflevering.laad("aflevering2")
	gelijk([Staat.plek, Staat.tas, Staat.waarde("ligt:stopbord")], ["", ["stopbord"], ""], "die begint in de heg, met het bord nog in de tas")
	gelijk([Staat.waarde("lot:bord"), Staat.waarde("lot:nacht")], ["heg", "olifant"], "een loting wijst nooit naar iets ouds")
	await klaar()

func test_iemand_komt_aanlopen_en_gaat_weer() -> void:
	var w: Node = await op("wagon", KLAAR + ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar", "naam_gekozen", "op_plank", "regel_gekozen", "slot_klaar", "zag:einde"], [], {"bord2": "blad"})
	waar(w.dier("knol") == null, "Knol is er niet")
	waar(await w.loop("knol", "gast"), "zij komt aanlopen")
	waar(w.dier("knol").voxel.distance_to(w.staplek("gast")) < 2.0, "tot op de stoep")
	waar(await w.loop("knol", "weg"), "en gaat weer")
	waar(w.dier("knol") == null, "dan is zij weg")
	waar(not await w.loop("knol", "weg"), "wie er niet is kan niet weg")
	waar(not await w.loop("eenhoorn", "gast"), "wie niet bestaat komt niet")
	await klaar()

func test_de_laatste_wagon() -> void:
	var w: Node = await op("wagon", KLAAR + ["trein_weg"], ["steen_buiten", "blikje"], {"kleur": "roze"})
	for i in 40:
		if Staat.heeft("wagon_staat"): break
		await beelden(3)
		if st()["knoppen"].has("verder") and str(st().get("naam", "")) == "Kluit":
			waar(w.dier("kluit") != null, "Kluit loopt zijn heg achterna")
			waar(w.ding("wagon_rolt")["s"].visible and not w.ding("bed")["s"].visible, "het blad is eraf, en eronder zat een wagon")
			(h.find_child("verder", true, false) as BaseButton).pressed.emit()
	await beelden(6)
	waar(Staat.heeft("wagon_staat"), "hij rolt vanzelf het zijspoor op")
	waar(w.ding("bed")["s"].visible and not w.ding("spoor_kaal")["s"].visible and not w.ding("wagon_rolt")["s"].visible and not w.ding("heg_over")["s"].visible, "daarna staat alles er gewoon")
	gelijk(st()["blad"], "gesprek", "en Tinus zegt er iets van")
	await klaar()
	w = await op("wagon", KLAAR + ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar"], ["steen_buiten", "blikje"])
	gelijk(w.stand()["tijd"]["licht"], "dag", "de volgende ochtend is het dag")
	await klaar()

func test_kom_maar_langs() -> void:
	var gezien := {}
	for i in 7:
		var w: Node = await op("wagon", KLAAR + ["trein_weg", "wagon_staat", "wagon_er", "tafel_klaar", "naam_gekozen", "op_plank", "regel_gekozen", "slot_klaar", "zag:einde"], [], {"bord2": "langs"})
		Staat.zet("keer:wagon", i)
		await Verhaal.nu.naar("wagon")
		await beelden(4)
		w = h.scherm
		for f: String in ["flap", "bol", "schaap", "roest", "pinguin", "tjilp", "kluit"]:
			if w.dier(f) == null: continue
			gezien[f] = true
			waar(Verhaal.nu.afl.dieren("wagon").any(func(d: Dictionary) -> bool: return d["id"] == f and Verhaal.nu.afl.begin_knoop(d["gesprek"]) == "een"), "%s heeft iets te zeggen op je stoep" % f)
		await klaar()
	gelijk(gezien.size(), 7, "bij elk bezoek een ander: %s" % [gezien.keys()])

func test_wie_het_blad_dichtdoet_mist_het_vertrek_niet() -> void:
	var a: Aflevering
	await op("station", KLAAR, ["steen_buiten", "blikje"], {"kleur": "goud"})
	a = Verhaal.nu.afl
	a.knoop("slot", "rijden")
	a.voer_uit(a.knoop("slot", "pet")["dan"])                       # tot het leesblad; en dan loopt het kind weg
	gelijk(a.begin_knoop("slot"), "pet", "de zin ligt er nog")
	Staat.zet("gezegd_rijden")
	gelijk(a.begin_knoop("slot"), "vertrek", "gelezen, en midden in het vertrek weg: dan zie je het nog eens")
	Staat.zet("trein_weg")
	gelijk(a.begin_knoop("slot"), "wagon", "en daarna komt de wagon")
	await klaar()

func test_wat_je_rem_geeft() -> void:
	const WEET := ["begin_klaar", "ebbe_blij", "lijn_geleerd", "opdracht_gehoord", "rem_gezien"]
	await op("station", WEET, ["kaartje", "blikje", "stopbord"])
	var a := Verhaal.nu.afl
	gelijk(a.tik("station", "rem", "blikje"), [["ga", "loc", "speler"], ["gesprek", "das", "lijn"]], "het blikje op het raam brengt je in de trein, bij de lijn")
	gelijk(a.tik("station", "rem"), [["ga", "loc", "speler"]], "een tik op het raam is de deur")
	await klaar()
	var w: Node = await op("loc", WEET, ["kaartje", "blikje", "stopbord"])
	a = Verhaal.nu.afl
	waar(w.dier("das") != null, "Rem staat er zelf")
	gelijk([a.begin_knoop("das", "blikje"), a.begin_knoop("das", "stopbord")], ["lijn", "zit"], "het blikje is de lijn, en het bord lees je hem voor")
	await klaar()

func test_de_ballonnen_van_ebbe() -> void:
	var w: Node = await op("station", KLAAR, ["steen_buiten"], {"baan": "ballon"})
	waar(w.ding("ballonnen")["s"].visible, "bij opnieuw spelen hangen ze nog aan het bord, wat hij de vorige keer ook deed")
	await Verhaal.nu.doe([["zet", "ebbe_ballon"]])
	waar(not w.ding("ballonnen")["s"].visible, "nu niet meer")
	gelijk(Verhaal.nu.afl.dracht("station").get("olifant"), "ballonnen", "want hij houdt ze vast")
	await klaar()

func test_ik_wil_door() -> void:
	const PLEKKEN := ["heg", "markt_tafel", "station", "haven_kade", "loc"]
	var wil := func(p: String) -> bool: return Verhaal.nu.afl._aankomsten(p).any(func(r: Dictionary) -> bool: return str(r["dan"]).contains("a2_wil_door"))
	await op("tent", ["begin_klaar", "steen_los"], ["kaartje"])
	for p: String in PLEKKEN: waar(not wil.call(p), "wie de steen niet meer heeft wil nergens heen, ook niet op %s" % p)
	Staat.pak("steen_door")
	for p: String in PLEKKEN: waar(wil.call(p), "met de steen wel, op welke plek ook: %s" % p)
	await klaar()

func test_de_stoelen_aan_tafel() -> void:
	var w: Node = await op("markt_tafel", ["begin_klaar"], ["kaartje"])
	var er := func() -> Array: return ["stoel_ebbe", "stoel_roest", "stoel_soes"].map(func(s: String) -> bool: return w.ding(s)["s"].visible)
	gelijk(er.call(), [false, false, false], "eerst staat er geen stoel")
	await Verhaal.nu.doe([["zet", "ebbe_blij"], ["zet", "gelezen_dommel"]])
	gelijk(er.call(), [true, false, true], "bij elke gast die het weet komt er een bij")
	await klaar()

func test_een_hint_stuurt_je_niet_naar_waar_je_al_bent() -> void:
	await op("haven_kade", ["begin_klaar", "ebbe_blij", "weet_bord", "gelezen_roest", "gelezen_dommel"], ["kaartje"], {}, {"bord": "haven_kade"})
	var a := Verhaal.nu.afl
	a.hint("haven_kade")
	gelijk(a.hint("haven_kade")["zin"]["tekst"], "Het is hier. Kijk maar goed rond.", "het bord ligt naast je")
	Staat.zet("hint:h_bord", 1)
	Staat.plek = "loc"
	gelijk(a.hint("loc")["zin"]["tekst"], "Zoek eens in de haven.", "en ergens anders hoor je waar je heen moet")
	await klaar()

## Wie de opdracht al hoorde hoeft niet terug naar Tinus, en over Rem gaat het pas als het kind hem zag. Ligt het bord op de plek zelf, dan stuurt niemand je weg.
func test_een_hint_weet_wat_je_al_weet() -> void:
	const WEET := ["begin_klaar", "ebbe_blij", "gelezen_roest", "gelezen_dommel", "weet_bord", "steen_los", "door_gezegd"]
	for q: Array in [[WEET, [], "Er zit iemand in de trein. Ken jij hem al?"], [WEET + ["rem_gezien"], [], "In de trein hoort Rem alleen de lijn. Wie kent die?"],
			[WEET + ["lijn_geleerd"], ["blikje"], "Wat moet de trein doen? Tinus weet het."], [WEET + ["lijn_geleerd", "opdracht_gehoord"], ["blikje"], "De lijn staat klaar. Rem wacht op ons."]]:
		await op("markt_tafel", q[0], ["steen_door"] + q[1])
		gelijk(Verhaal.nu.afl.hint("markt_tafel")["zin"]["tekst"], q[2], str(q[0].slice(7)))
		await klaar()
	await op("markt_tafel", ["begin_klaar"], ["kaartje"])
	for q: Array in [["roest", "haven_kade"], ["schaap", "tent"], ["bol", ""]]:
		var dan: Array = Verhaal.nu.afl.gegevens["gesprekken"][q[0]]["knopen"]["door"]["kies"][0]["dan"]
		for bord: String in ["tent", "heg", "haven_kade", "boomhut_lijn"]:
			gelijk(_zin_bij(dan, bord).begins_with("Er ligt hier iets."), q[1] == bord, "%s, het bord in %s" % [q[0], bord])
	await klaar()

func _zin_bij(dan: Array, bord: String) -> String:
	for g: Variant in dan:
		if not g is Array: continue
		if g.size() > 2 and str(g.slice(0, 2)) == str(["als", ["lot", "bord", bord]]): return str(g[2][0][1][3])
		var diep := _zin_bij(g, bord)
		if diep != "": return diep
	return ""

func test_na_het_eten_mag_je_blijven() -> void:
	const AAN := ["trein_weg", "wagon_staat", "wagon_er", "zit_aan", "stoelen_gezien", "gegeten"]
	var w: Node = await op("markt_tafel", KLAAR + AAN, [], {"kleur": "goud"})
	var a := Verhaal.nu.afl
	gelijk([st()["blad"], w.stand()["tijd"]["licht"]], ["", "avond"], "het gesprek is klaar en het is nog avond")
	gelijk([a.begin_knoop("tafel"), w.dier("roest") != null, w.dier("dommel") != null], ["laat", true, true], "iedereen zit er nog, en Dons stuurt je naar bed als je dat wilt")
	Staat.zet("tafel_klaar")
	waar(a.dieren("markt_tafel").all(func(d: Dictionary) -> bool: return not str(d["gesprek"]).begins_with("toe_")), "de volgende ochtend is het feest voorbij")
	await klaar()
	w = await op("tent", KLAAR + AAN + ["tafel_klaar"], [], {"kleur": "goud"})
	gelijk(w.stand()["tijd"]["licht"], "dag", "wakker is wakker: dan is het overal dag")
	await klaar()
