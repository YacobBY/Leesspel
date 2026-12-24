# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Aflevering 4 op haar nieuwe plekken: precies drie oude plekken, geen pijl naar een plek die niet meedoet, en in elke loting is iedereen ergens en niemand twee keer (figuur of bult).

const A := "aflevering4"
const NIEUW := ["kristalgang", "sporenveld", "sterrenwacht", "koepel", "zonhalte"]
const THEMA := {"markt_zaal": "markt", "molen_deken": "molen", "ruine_toneel": "ruine"}
## Wat er in elk stuk van het verhaal bijkomt: [naam, vlaggen, tas].
const FASEN := [["begin", [], []], ["nacht", ["begin_klaar"], []], ["zoek", ["tuur_verteld"], []], ["brom", ["brom_in_bed"], ["tandwiel"]], ["droom", ["droom_klaar"], ["tandwiel"]], ["touw", ["touw_los"], ["tandwiel", "touw"]],
	["kring", ["kring_klaar"], ["tandwiel", "touw", "glas"]], ["kijk", ["wiel_erin", "touw_erin", "glas_erin", "ster_gekozen", "zon_gezien"], []], ["klein", ["klein_weg"], ["steen_binnen"]],
	["rijm", ["sterbord_gelezen", "rijm_goed", "rijm_gelezen", "klop_klaar"], ["steen_later"]], ["zon", ["zon_op"], ["steen_later"]], ["wakker", ["markt_wakker"], ["steen_later"]], ["ochtend", ["wakker_gezien"], ["steen_later"]],
	["stuk", ["koning_gekozen", "rol_olifant", "akten_klaar", "draak_los", "stuk_klaar"], ["steen_later"]], ["halte", ["halte_gezien"], ["steen_later"]], ["put", ["geheim_gekozen"], ["steen_later"]], ["slot", ["regel_gekozen", "slot_klaar"], []]]
## Wie er in bed ligt (of als rug in de zaal zit): ding -> {deel van het beeld: wie}; "" = zoals het ding er vanzelf staat.
const BULT := {"markt_zaal": {"bed_tinus": {"_leeg": [], "": ["wasbeer"]}, "bed_soes": {"_leeg": [], "": ["dommel"]}, "bed_wol": {"_dot": ["dot"], "": ["schaap", "dot"]}, "bed_kluit": {"_leeg": [], "": ["kluit"]}, "ebbe": {"": ["olifant"]},
		"bed_brom": {"_bult": ["beer"], "_op": ["beer"], "": []}, "mand_achter": {"_bult": ["bol"], "_op": ["bol"], "": []}, "mand": {"_leunt": ["bol"], "": []}, "tent": {"_bult": ["knol"], "_leunt": ["knol"], "_op": ["knol"], "": []},
		"kar_achter": {"_bult": ["flap"], "_op": ["flap"], "": []}, "boot_achter": {"_bult": ["roest"], "_op": ["roest"], "": []}, "bed_tuur": {"_slaapt": ["uil"], "": []}, "vliegers": {"_leeg": [], "": ["tjilp"]}},
	"ruine_toneel": {"rug_ebbe": {"rug_": ["olifant"], "": []}, "rug_tjilp": {"rug_": ["tjilp"], "": []}, "draak": {"_leeg": [], "": ["draak"]}}}

func _in(plek: String, vlaggen: Dictionary = {}, tas: Array = [], lot: Dictionary = {}) -> Aflevering:
	Staat.vlaggen = {"lot:droom": "bol", "lot:tweede": "flap", "lot:vos": "kristalgang", "lot:loop": "bank"}.merged(vlaggen, true)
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
	var w: Dictionary = _in("kristalgang").gegevens["wereld"]
	var was := {}
	for q: Dictionary in Aflevering.lijst(true): if int(q["nummer"]) < 4:
		var v: Dictionary = Platen._json("res://verhaal/%s/aflevering.json" % q["id"])["wereld"]
		for p: String in v["plekken"] + v.get("uitstapjes", []): was[p] = true
	var thuis: String = w["thuis"]
	gelijk(w["plekken"].filter(func(p: String) -> bool: return p != thuis).size(), 8, "acht plekken")
	gelijk(w["uitstapjes"], [], "en geen uitstapjes")
	for p: String in w["plekken"]: if p != thuis:
		waar(not was.has(p), "%s: die plek was er nog niet, of hij heeft een ander thema" % p)
		waar(THEMA.has(p) != (p in NIEUW), "%s: nieuw, of een oude plek met een thema" % p)
	gelijk(w["plekken"].filter(func(p: String) -> bool: return THEMA.has(p)).map(func(p: String) -> bool: return was.has(THEMA[p])), [true, true, true], "drie keer een oude plek in een ander thema")
	gelijk(w["start"]["plek"], "kristalgang", "het begint op een nieuwe plek")
	for v: Dictionary in _in("kristalgang").gegevens["verzamel"]: waar(v["plek"] in w["plekken"] and v["plek"] != thuis, "een lintje op %s" % v["plek"])
	ruim_op()

func test_pijlen_alleen_naar_plekken_van_dit_verhaal() -> void:
	await hoofd()
	var a := _in("kristalgang")
	_erbij(a)
	var w: Dictionary = a.gegevens["wereld"]
	for plek: String in w["plekken"]:
		var naar: Array = Platen.plek(plek)["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"])
		waar(not naar.is_empty(), "%s: je kunt er weer weg" % plek)
		for n: String in naar:
			waar(n in w["plekken"] or w["dicht"].any(func(d: Dictionary) -> bool: return d["van"] == plek and d["naar"] == n), "%s wijst naar %s" % [plek, n])
			waar(w["wegen"].any(func(v: Array) -> bool: return plek in v and n in v), "%s en %s hebben een weg op de kaart" % [plek, n])
	Platen.leg_erbij()
	ruim_op()

## De gang gaat pas open als Tuur er is, en naar huis kan pas als het geheim gekozen is. Bij elke stap zegt iemand waarom, elke keer iets anders.
func test_dichte_wegen() -> void:
	await hoofd()
	var a := _in("kristalgang")
	waar(not a.uitgang("kristalgang", "sporenveld")["open"], "eerst komt Tuur")
	gelijk(a.uitgang("kristalgang", "sporenveld")["dan"], [["gesprek", "begin", "buiten"]], "een tik op de spleet laat hem landen")
	Staat.zet("begin_klaar")
	waar(a.uitgang("kristalgang", "sporenveld")["open"], "met een lamp mag je naar buiten")
	waar(not a.uitgang("kristalgang", "tunnel")["open"], "de tunnel blijft dicht")
	gelijk(a.uitgang("kristalgang", "tunnel")["dan"][0], ["lees", "tunnelbord"], "met een bord ervoor")
	var gezegd := {}
	for vlag: String in ["", "zon_op", "stuk_klaar", "halte_gezien"]:
		if vlag != "": Staat.zet(vlag)
		var u := a.uitgang("markt_zaal", "wagon")
		waar(not u["open"], "naar huis: nog niet (%s)" % vlag)
		gezegd[u["dan"][0][1][0]] = true
		gelijk(a.thuis_dicht()[0], u["dan"][0], "de kaart zegt hetzelfde als de pijl (%s)" % vlag)
		waar(not a.thuis_vol(), "je wagon zit niet vol sneeuw")
	gelijk(gezegd.size(), 4, "vier redenen")
	gelijk(a.uitgang("markt_zaal", "wagon")["dan"][1], ["gesprek", "geheim"], "en de laatste brengt je bij de put")
	Staat.zet("geheim_gekozen")
	waar(a.uitgang("markt_zaal", "wagon")["open"] and a.thuis_dicht().is_empty(), "nu mag je naar huis")
	ruim_op()

## In elke loting, in elk stuk van het verhaal en bij elk bezoek: tot de zon er is ligt, loopt of zit heel het dal ergens, en niemand is op twee plekken tegelijk.
func test_iedereen_is_ergens_en_niemand_twee_keer() -> void:
	await hoofd()
	const DAL := ["bol", "knol", "flap", "roest", "dons", "beer", "leeuw", "tjilp", "olifant", "wasbeer", "dommel", "kluit", "schaap", "dot", "schildpad", "draak"]
	for droom: String in ["bol", "knol"]: for tweede: String in ["flap", "roest"]: for bezoek: String in ["schaap", "dommel", "wasbeer", "kluit"]:
		var vlaggen := {}
		for f: Array in FASEN:
			for v: String in f[1]: vlaggen[v] = true
			var a := _in("sporenveld", vlaggen, f[2], {"droom": droom, "tweede": tweede})
			waar(Dal.zet("bezoek", bezoek), "op bezoek: " + bezoek)
			var hoe := "%s, %s, %s, bezoek %s" % [f[0], droom, tweede, bezoek]
			var tel := {}
			for plek: String in a.gegevens["wereld"]["plekken"]:
				var hier: Array = a.dieren(plek).map(func(d: Dictionary) -> String: return d["id"])
				waar(hier.size() <= 2 or a.vol(), "%s: op %s staan er %s" % [hoe, plek, hier])
				var t := a.toestanden(plek)
				if plek == "kristalgang" and t.get("bezoek", {}).get("beeld", "") != "": hier.append(bezoek)
				if BULT.has(plek): for ding: String in BULT[plek]:
					if plek == "markt_zaal" and vlaggen.has("wakker_gezien") and ding != "bed_tuur": continue      # de dag erna: elk bed is leeg (de plaat zelf)
					var beeld: String = t.get(ding, {}).get("beeld", "")
					if plek == "ruine_toneel" and ding != "draak" and beeld == "": continue
					for deel: String in BULT[plek][ding]: if deel in beeld or deel == "":
						hier.append_array(BULT[plek][ding][deel])
						break
				for wie: String in hier: tel[wie.replace("beerwiel", "beer")] = int(tel.get(wie.replace("beerwiel", "beer"), 0)) + 1
			for wie: String in tel: gelijk(tel[wie], 1, "%s: %s is er een keer" % [hoe, wie])
			if not vlaggen.has("wakker_gezien"): for wie: String in DAL: waar(tel.has(wie), "%s: waar is %s?" % [hoe, wie])
			waar(tel.has("uil") or f[0] in ["begin"], "%s: waar is Tuur?" % hoe)
			gelijk(tel.has("mol"), vlaggen.has("zon_gezien") and not vlaggen.has("klein_weg"), hoe + ": het kleintje zit er pas als jullie weten wat er mist")
	ruim_op()

## Van elke keuze uit een eerder verhaal is er een plaat: wie er op bezoek is, waar Vries slaapt, en jouw dier van sneeuw.
func test_wat_je_eerder_koos_staat_er() -> void:
	await hoofd()
	var a := _in("markt_zaal", {"begin_klaar": true})
	_erbij(a)
	for naam: String in ["bezoek", "sneeuw", "bril", "baan"]:
		for w: String in Dal.lijst()["waarden"][naam]["uit"]:
			Dal.zet(naam, w)
			for plek: String in ["kristalgang", "markt_zaal"]:
				var t := a.toestanden(plek)
				for ding: String in t: if t[ding]["beeld"] != "": waar(Platen.heeft_ding(plek, t[ding]["beeld"]) or Platen.heeft_ding(plek, t[ding]["beeld"] + "#0"), "%s %s: %s/%s = %s" % [naam, w, plek, ding, t[ding]["beeld"]])
	for kop: String in ["oren", "slurf", "snavel"]: for lijf: String in ["rond", "lang", "vleugels"]: for hoed: String in ["muts", "hoog", "pan"]:
		waar(Dal.zet("dier.1", kop) and Dal.zet("dier.2", lijf) and Dal.zet("dier.3", hoed), "%s %s %s" % [kop, lijf, hoed])
		var t := a.toestanden("markt_zaal")
		for ding: String in ["sneeuwdier", "sneeuwdier_kop", "sneeuwdier_hoed", "sneeuwdier_buik"]: waar(Platen.heeft_ding("markt_zaal", t[ding]["beeld"] + "#0") or Platen.heeft_ding("markt_zaal", t[ding]["beeld"]), "%s = %s" % [ding, t[ding]["beeld"]])
	Platen.leg_erbij()
	ruim_op()

## De knuffel Vos: op elke van de vier plekken een eigen plekje, met de vuurvlieg en de grote poten erbij, en nergens anders.
func test_vos_ligt_waar_het_lichtje_vliegt() -> void:
	await hoofd()
	for waar_: String in ["sporenveld", "molen_deken", "ruine_toneel", "kristalgang"]:
		var a := _in(waar_, {"begin_klaar": true}, [], {"vos": waar_})
		_erbij(a)
		for plek: String in ["sporenveld", "molen_deken", "ruine_toneel", "kristalgang"]:
			waar((a.voorwerpen(plek).any(func(v: Dictionary) -> bool: return v["id"] == "vos")) == (plek == waar_), "Vos op %s: %s" % [waar_, plek])
			gelijk(a.toestanden(plek).get("vuurvlieg", {}).get("beeld", "vlieg") != "", plek == waar_, "het lichtje op %s als Vos op %s ligt" % [plek, waar_])
		Staat.tas.append("vos")
		gelijk(a.toestanden(waar_)["vuurvlieg"]["beeld"], "", "opgeraapt: het lichtje is weg")
	Platen.leg_erbij()
	ruim_op()

## Bij Tuur leest het kind nooit iets dat niet meer klopt: zoeken zolang er iets te zoeken is, en daarna het woord, het rijm of welterusten.
func test_wat_je_tegen_tuur_zegt() -> void:
	await hoofd()
	const HEEL := ["begin_klaar", "tuur_verteld", "wiel_erin", "touw_erin", "glas_erin"]
	const STANDEN := [["koepel", ["begin_klaar"], [], ["zon", "dag"]], ["koepel", HEEL, [], ["kijk", "dag"]], ["sterrenwacht", HEEL + ["zon_gezien"], [], ["dag"]],
		["sterrenwacht", HEEL + ["zon_gezien", "klein_weg"], ["steen_binnen"], ["woord"]], ["sterrenwacht", HEEL + ["zon_gezien", "klein_weg", "rijm_goed"], [], ["rijm"]],
		["sterrenwacht", HEEL + ["zon_gezien", "klein_weg", "rijm_goed", "rijm_gelezen", "klop_klaar", "zon_op", "wakker_gezien"], [], ["dag2"]]]
	for q: Array in STANDEN:
		var vlaggen := {}
		for v: String in q[1]: vlaggen[v] = true
		var a := _in(q[0], vlaggen, q[2])
		var alle := a.kaartjes("tuur", "hub").map(func(k: Dictionary) -> String: return str(k["id"]))
		gelijk(alle.filter(func(k: String) -> bool: return k in ["zon", "kijk", "woord", "rijm", "dag", "dag2"]), q[3], "tuur in %s met %s" % [q[0], q[1].slice(-1)])
		gelijk("regel" in alle, not vlaggen.has("zon_op"), "van slapers lezen gaat het alleen in de nacht")
	ruim_op()

## Wie herlaadt terwijl de slaper al bij zijn bed staat, hoort eerst iets over hem, en niet over Tuur of de kijker. En zitten alle drie de delen in de tas, dan is dat niet "een onderdeel".
func test_de_hint_gaat_over_wat_er_naast_je_staat() -> void:
	for wie: String in ["bol", "knol"]:
		for tas: Array in [[], ["tandwiel"]]:
			var h := _in("markt_zaal", {"begin_klaar": true, "droom_klaar": true}, tas, {"droom": wie}).hint("markt_zaal")
			gelijk(h["id"], "h_huis_droom", "%s staat naast zijn bed" % wie)
			waar(str(h["zin"]["tekst"]).begins_with(wie.capitalize()), "met zijn naam: %s" % h["zin"]["tekst"])
	var klaar := {"begin_klaar": true, "droom_klaar": true, "touw_los": true, "kring_klaar": true, "brom_in_bed": true}
	waar("Alle onderdelen" in str(_in("markt_zaal", klaar, ["tandwiel", "touw", "glas"]).hint("markt_zaal")["zin"]["tekst"]), "alle drie")
	waar("een onderdeel" in str(_in("markt_zaal", klaar.merged({"wiel_erin": true, "glas_erin": true}), ["touw"]).hint("markt_zaal")["zin"]["tekst"]), "een ervan")

## Is de zon er, dan is het overal dag, ook bij de sterrenwacht: geen maan en geen sterren meer.
func test_na_de_nacht_is_het_overal_dag() -> void:
	for plek: String in ["markt_zaal", "molen_deken", "ruine_toneel", "sporenveld", "sterrenwacht", "zonhalte", "wagon"]:
		gelijk(_in(plek, {"begin_klaar": true, "rijm_gelezen": true, "klop_klaar": true, "zon_op": true}).tijd(plek)["licht"], "dag", plek)
	var t := _in("sterrenwacht", {"rijm_gelezen": true, "zon_op": true}).toestanden("sterrenwacht")
	gelijk(t["gloed"]["beeld"], "gloed_dag", "een lucht zonder sterren")
	for d: String in ["maan", "kip", "valster", "fonkel0"]: gelijk(t[d]["beeld"], "", d + " is weg")

## Een plek heet in een doel of hint wel, wat er te vinden is niet; en bij dag leest niemand dat ze zo fijn dromen.
func test_waar_en_niet_wat() -> void:
	await hoofd()
	var a := _in("markt_zaal", {"begin_klaar": true, "tuur_verteld": true})
	for d: Dictionary in a.doelen(): for woord: String in ["knuffel", "Vos", "naar bed"]: waar(not woord in str(d["tekst"]), "het boekje verklapt niets: %s" % d["tekst"])
	var kaart := func(dag: bool) -> Array: return _in("markt_zaal", {"begin_klaar": true, "zon_op": dag, "wakker_gezien": dag} if dag else {"begin_klaar": true}).kaartjes("botletter", "vraag").map(func(k: Dictionary) -> String: return str(k["id"]))
	gelijk(kaart.call(false), ["o", "laat"], "het bord op de boot in de nacht")
	gelijk(kaart.call(true), ["o", "laat_dag"], "en bij dag")
	ruim_op()

## De foto aan het slot staat er heel op, op een telefoon en op een tablet: bovenaan hangt jouw sterrenbeeld.
func test_de_slotfoto_is_heel() -> void:
	await hoofd()
	for maat: Vector2 in [Vector2(360, 640), Vector2(390, 844), Vector2(768, 1024), Vector2(1024, 1366)]:
		var b := Bladzij.schermbreed("aflevering4", maat.x, maat.y - 164.0, 48.0)
		waar(b._hoogte >= Bladzij.FOTO.y - Bladzij.KIER, "%s: er gaat boven hoogstens een randje af (%s van %s)" % [maat, b._hoogte, Bladzij.FOTO.y])
		waar(b._zien * b._pixel <= maat.x + b._pixel and b.size.y <= maat.y - 164.0 + 1.0, "%s: hij past (%s)" % [maat, b.size])
		b.free()
	ruim_op()
