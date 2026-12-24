# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Aflevering 5 op haar nieuwe plekken (precies drie oude, geen pijl naar een plek die niet meedoet, elke kikker op een plek waar nog water is), en wat zij van de motor vraagt: een bus die
## maar een keer boert, een bundel die op is, een ballonnetje van gewone maat, samen dansen, en verdergaan na een pauze in de regen.

const A := "aflevering5"
const NIEUW := ["busbuik", "putbodem", "moeras", "wolk"]
const THEMA := {"markt_papier": "markt", "kas_oerwoud": "kas", "haven_leeg": "haven"}
## Wat er in elk stuk van het verhaal bijkomt: [naam, vlaggen, tas].
const FASEN := [["begin", [], ["steen_later"]], ["buiten", ["begin_klaar", "later_gezegd", "bus_leeg", "s_gelezen"], ["steen_later"]], ["boem", ["emmer_gehad", "boem_regel", "boem_mee"], ["steen_later", "emmer_boem"]],
	["hik", ["hik_regel", "hik_mee", "boem_thuis"], ["steen_later", "emmer_hik"]], ["koor", ["hik_thuis", "vraag_klaar", "piep_geland", "wijsje_klaar", "proef_klaar"], ["steen_later"]], ["gat", ["brief_bezorgd", "eind_gehoord"], ["steen_later"]],
	["ren", ["draad_gepakt", "flap_rent"], ["steen_later"]], ["muts", ["muts_af", "flap_er"], ["steen_later"]], ["flap", ["flap_klaar"], ["steen_later"]], ["erin", ["steen_erin"], ["steen_thee"]], ["regen", ["rijm_goed"], ["steen_thee"]],
	["klik", ["klik_klaar"], ["steen_bericht"]], ["zee", ["tuin_klaar", "kade_klaar"], ["steen_bericht"]], ["stijg", ["wolk_klaar"], ["steen_bericht"]], ["dag", ["dag_klaar"], ["steen_bericht"]], ["bord", ["steen_gezet", "bord_klaar"], ["steen_bericht"]],
	["raket", ["bij_raket"], ["steen_bericht"]], ["maan", ["maan_gekozen", "maan_klaar"], ["steen_bericht"]], ["slot", ["slot_klaar"], ["steen_bericht"]]]

var h: Hoofd

func _in(plek: String, vlaggen: Dictionary = {}, tas: Array = [], lot: Dictionary = {}) -> Aflevering:
	Staat.vlaggen = {"lot:water": "put", "lot:water_hik": "poel", "lot:muts": "draad", "lot:brieven": "knol", "lot:gast": "bol"}.merged(vlaggen, true)
	for k: String in lot: Staat.vlaggen["lot:" + k] = lot[k]
	Staat.tas.assign(tas)
	Staat.plek = plek
	Staat.verhaal = {"aflevering": A, "speler": "poes", "zaad": 5, "begonnen": true, "intro": true, "staplek": ""}
	return Aflevering.laad(A)

func _erbij(a: Aflevering) -> void:
	Platen.leg_erbij()
	var bij := a.erbij()
	for plek: String in bij: for stuk: Dictionary in bij[plek]: Platen.leg_erbij(plek, stuk)
	Platen.zet_mee(a.pijlen())

func test_precies_drie_oude_plekken() -> void:
	await hoofd()
	var w: Dictionary = _in("busbuik").gegevens["wereld"]
	var was := {}
	for q: Dictionary in Aflevering.lijst(true): if int(q["nummer"]) < 5:
		var v: Dictionary = Platen._json("res://verhaal/%s/aflevering.json" % q["id"])["wereld"]
		for p: String in v["plekken"] + v.get("uitstapjes", []): was[p] = true
	var thuis: String = w["thuis"]
	gelijk(w["plekken"].filter(func(p: String) -> bool: return p != thuis).size(), 7, "zeven plekken")
	gelijk(w["uitstapjes"], [], "en geen uitstapjes")
	gelijk(w["bekend"], [], "voor elke plek hangt eerst een wolkje")
	for p: String in w["plekken"]: if p != thuis:
		waar(not was.has(p), "%s: die plek was er nog niet, of hij heeft een ander thema" % p)
		waar(THEMA.has(p) != (p in NIEUW), "%s: nieuw, of een oude plek met een thema" % p)
	gelijk(w["plekken"].filter(func(p: String) -> bool: return THEMA.has(p)).map(func(p: String) -> bool: return was.has(THEMA[p])), [true, true, true], "drie keer een oude plek in een ander thema")
	gelijk(w["start"]["plek"], "busbuik", "het begint op een nieuwe plek")
	for v: Dictionary in _in("busbuik").gegevens["verzamel"]: waar(v["plek"] in w["plekken"], "een lintje op %s" % v["plek"])
	ruim_op()

func test_pijlen_alleen_naar_plekken_van_dit_verhaal() -> void:
	await hoofd()
	var a := _in("busbuik")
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

## Naar huis kan pas de ochtend erna: je bed staat in de brievenbus. De kaart zegt hetzelfde als de pijl. Alle andere wegen zijn altijd open.
func test_alleen_naar_huis_is_dicht() -> void:
	await hoofd()
	var a := _in("busbuik")
	for v: Array in a.gegevens["wereld"]["wegen"]: if not "wagon" in v: waar(a.uitgang(v[0], v[1])["open"] and a.uitgang(v[1], v[0])["open"], "%s is open" % [v])
	var u := a.uitgang("markt_papier", "wagon")
	waar(not u["open"], "naar huis: nog niet")
	gelijk(a.thuis_dicht()[0], u["dan"][0], "de kaart zegt hetzelfde als de pijl")
	waar(not a.thuis_vol(), "je wagon is niet vol, je bed is er alleen niet")
	Staat.zet("dag_klaar")
	waar(a.uitgang("markt_papier", "wagon")["open"] and a.thuis_dicht().is_empty(), "nu mag je naar huis")
	ruim_op()

## Boem en Hik zitten in elke loting op een eigen plek waar nog water is, en de brief op je bed zegt welke.
func test_elke_kikker_zit_in_het_water() -> void:
	await hoofd()
	const WAAR := {"put": "putbodem", "ton": "kas_oerwoud", "poel": "haven_leeg"}
	for water: String in ["put", "ton"]: for over: String in ["poel", "over"]:
		var a := _in("busbuik", {"begin_klaar": true}, [], {"water": water, "water_hik": over})
		_erbij(a)
		var hik: String = "poel" if over == "poel" else "ton" if water == "put" else "put"
		for wie: Array in [["boem", water], ["hik", hik]]:
			var op: Array = WAAR.values().filter(func(plek: String) -> bool:
				return Platen.plek(plek)["dingen"].any(func(d: Dictionary) -> bool: return d["id"] == wie[0] and a.klopt(d.get("als"))))
			gelijk(op, [WAAR[wie[1]]], "%s bij water %s, %s" % [wie[0], water, over])
			gelijk(a.tik(WAAR[wie[1]], wie[0]), [["gesprek", wie[0]]], "%s praat" % wie[0])
			var brief: Array = a.tik("busbuik", "brief_" + wie[0])
			waar(str(brief[0][1]).contains(wie[1]), "de brief %s hoort bij %s" % [brief[0][1], wie[1]])
	Platen.leg_erbij()
	ruim_op()

## Nergens meer dan twee dieren, en niemand op twee plekken tegelijk, in elke loting en elk stuk van het verhaal.
func test_niemand_twee_keer() -> void:
	await hoofd()
	for muts: String in ["draad", "kriebel"]: for gast: String in ["bol", "leeuw", "wasbeer", "olifant"]: for regel: String in ["regel_bad", "regel_schat", "regel_mat"]:
		var vlaggen := {}
		for f: Array in FASEN:
			for v: String in f[1]: if muts == "draad" or not v in ["draad_gepakt", "flap_rent", "flap_er", "flap_klaar"]: vlaggen[v] = true
			if f[0] == "bord": vlaggen[regel] = true
			var a := _in("markt_papier", vlaggen, f[2], {"muts": muts, "gast": gast})
			var tel := {}
			for plek: String in a.gegevens["wereld"]["plekken"]:
				var hier: Array = a.dieren(plek).map(func(d: Dictionary) -> String: return d["id"])
				waar(hier.size() <= 2, "%s, %s: op %s staan er %s" % [f[0], gast, plek, hier])
				for wie: String in hier: tel[wie] = int(tel.get(wie, 0)) + 1
			for wie: String in tel: gelijk(tel[wie], 1, "%s, %s, %s: %s is er een keer" % [f[0], muts, gast, wie])
			for wie: String in ["dons", "flap", "knol", "roest", "dommel"]: waar(tel.has(wie), "%s: waar is %s?" % [f[0], wie])
	ruim_op()

## Wie van heel diep antwoord geeft kan niet tegelijk boven in een pot zitten: de pot staat er precies als het gat en het gaatje stil zijn.
func test_de_pot_staat_er_pas_als_het_gat_zwijgt() -> void:
	await hoofd()
	for f: Array in [[["brief_bezorgd", "eind_gehoord", "put_gehoord"], false], [["brief_bezorgd", "eind_gehoord", "put_gehoord", "rijm_goed"], true]]:
		var a := _in("markt_papier", {"begin_klaar": true})
		for v: String in f[0]: Staat.zet(v)
		var pot: Array = Platen.plek("markt_papier")["dingen"].filter(func(d: Dictionary) -> bool: return d["id"] == "bloempot")
		gelijk(a.klopt(pot[0].get("als")), f[1], "de pot staat er: %s" % f[1])
		gelijk(a.begin_knoop("gat") == "stil", f[1], "het gat zwijgt")
		gelijk(a.begin_knoop("gaatje") == "stil", f[1], "het gaatje zwijgt")
		gelijk(a.na_lezen("markt_papier").is_empty(), f[1], "het hoopje puft niet meer")
	ruim_op()

func start(plek: String, vlaggen: Array, tas: Array = []) -> Verhaal:
	h = await hoofd()
	Staat.boek = {"speler": "hond", "klaar": {}, "dal": {}}
	Staat.verhaal = {"aflevering": "aflevering5"}
	Aflevering.dwing = {"water": "put", "water_hik": "poel", "muts": "kriebel", "brieven": "knol", "gast": "bol"}
	Aflevering.laad("aflevering5").begin("hond", 5)
	Aflevering.dwing = {}
	for v: String in ["begin_klaar"] + vlaggen: Staat.zet(v)
	for v: String in Staat.tas.duplicate(): Staat.leg_weg(v)
	for v: String in tas: Staat.pak(v)
	Staat.plek = plek
	Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true})
	h.begin_verhaal()
	await beelden(10)
	return h.verhaal as Verhaal

func klaar() -> void:
	h.stop_verhaal()
	Platen.leg_erbij()
	Platen.zet_jaar("")
	Staat.boek = {}
	ruim_op()

func test_de_bus_boert_een_keer() -> void:
	await hoofd()
	var a := _in("markt_papier", {"begin_klaar": true})
	gelijk(a.aankomst("markt_papier").filter(func(g: Array) -> bool: return g[0] == "grapje"), [["grapje", "markt_papier/brievenbus"]], "bij je eerste stap naar buiten boert de bus")
	Staat.zet("later_gezegd")
	gelijk(a.aankomst("markt_papier"), [], "en daarna niet meer")
	ruim_op()
	var v := await start("markt_papier", ["later_gezegd"])
	waar(not v.bezig(), "daarna is het kind meteen vrij")
	await v._op_uitgang("haven")
	gelijk(Staat.plek, "haven_leeg", "meteen door naar de haven")
	klaar()

func test_de_bundel_is_op() -> void:
	var v := await start("kas_oerwoud", ["later_gezegd", "kas_gezien", "bus_leeg", "post_gehad", "gaf_roest", "gaf_dons"], ["steen_later", "brieven"])
	gelijk(v.afl.op(), [], "nog een brief")
	waar(v.paneel.vlakken().size() > 0 if v.paneel.has_method("vlakken") else true, "het paneel staat er")
	Staat.zet("gaf_knol")
	gelijk(v.afl.op(), ["brieven"], "alle drie weg")
	v._ververs()
	waar(not "brieven" in v.paneel._namen, "het vakje is weg: %s" % [v.paneel._namen])
	waar("brieven" in Staat.tas, "voor de puzzel blijft hij in de tas")
	klaar()

func test_een_ballonnetje_is_nooit_een_half_scherm() -> void:
	var v := await start("moeras", ["later_gezegd", "piep_gezien", "muts_af"], ["steen_later"])
	await beelden(4)
	var w := v._wereld()
	for i in 40:                                             # eerst de aankomst uit: onder een gesprek gaat een ballonnetje meteen weg
		if h.blad() == null: break
		h.blad().call("_verder")
		await beelden(3)
	waar(h.blad() == null, "er ligt niets meer open")
	Hoofd.rust = false                                       # zo gaat het op een telefoon
	for plek: Array in [["Die is nu mijn dak. Het lekt wel. En er is ook geen deur meer, zie ik.", Rect2(146, 66, 122, 158)], ["Sst! Wij zijn er niet.", Rect2(122, 0, 34, 92)], ["Hier!", Rect2(140, 240, 54, 36)]]:
		w.call("zeg", plek[0], plek[1])
		await beelden(14)
		var b: Ballon = w.get("_ballon")
		waar(b != null and b.size.y < 130.0, "%s: %s" % [plek[0], b.size if b != null else "weg"])
		waar(b.position.y >= 62.0, "niet over de knoppen: %s" % b.position)
	Hoofd.rust = true
	klaar()

func test_iedereen_danst() -> void:
	var v := await start("markt_papier", ["later_gezegd", "bus_leeg", "brief_bezorgd", "rijm_goed", "klik_klaar", "dag_klaar"])
	var w := v._wereld()
	Hoofd.rust = false
	w.call("opdracht", "*", "spring")
	await beelden(3)
	var hoog := 0
	for i in 90:
		hoog = maxi(hoog, (w.get("_dieren") as Dictionary).values().filter(func(n: Node2D) -> bool: return n.lijf().position.y < -4.0).size())
		await beelden()
	waar(hoog >= 2, "er zijn er meer tegelijk in de lucht: %d" % hoog)
	var n: Node2D = w.call("dier", "speler")
	for i in 900:
		if not n._druk: break
		await beelden()
	await n.opdracht("rol")
	gelijk(n.lijf().rotation, 0.0, "na het rollen staat hij weer recht")
	gelijk(n.lijf().position, Vector2.ZERO, "en op zijn plaats")
	Hoofd.rust = true
	klaar()

func test_halverwege_de_regen_gaat_het_verder() -> void:
	var v := await start("moeras", ["later_gezegd", "rijm_goed", "steen_erin", "klik_klaar", "muts_af", "boem_thuis", "hik_thuis", "piep_geland", "wijsje_klaar", "proef_klaar"], ["steen_bericht"])
	await beelden(6)
	gelijk(v._gesprek, "feest.roep", "het kind roept het rond")
	klaar()

## Wie in het slot op een van de plekken de pagina dichtdeed, gaat daar verder; en de steen blijft in de tas van Komma: aflevering 6 begint ermee dat hij daar weg is.
func test_het_slot_hervat_op_elke_plek() -> void:
	var nat := ["later_gezegd", "kas_gezien", "rijm_goed", "steen_erin", "klik_klaar", "muts_af", "boem_thuis", "hik_thuis", "piep_geland", "wijsje_klaar", "proef_klaar"]
	for f: Array in [["kas_oerwoud", [], "tuindans"], ["haven_leeg", ["tuin_klaar"], "kadedans"], ["wolk", ["tuin_klaar", "kade_klaar"], "stijg"], ["markt_papier", ["tuin_klaar", "kade_klaar", "wolk_klaar"], "plein"]]:
		await hoofd()
		var a := _in(f[0], {}, ["steen_bericht"])
		for v: String in ["begin_klaar"] + nat + f[1]: Staat.zet(v)
		gelijk(a.aankomst(f[0]), [["gesprek", f[2]]], "%s: het gaat verder met %s" % [f[0], f[2]])
		ruim_op()
	var tekst := FileAccess.get_file_as_string("res://verhaal/aflevering5/aflevering.json")
	tekst = tekst.replace(" ", "").replace("\n", "")
	waar(tekst.contains('["geef","steen_bericht"]') and not tekst.contains('["neem","steen_bericht"]'), "de steen blijft in de tas")
