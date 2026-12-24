# SPDX-License-Identifier: GPL-3.0-or-later
class_name Aflevering
extends RefCounted
## De motor van een verhaal: de gegevens van een aflevering (verhaal/<id>/aflevering.json) lezen en bevragen. Wie staat waar, wat doet
## een tik, welke kaartjes liggen er. Geen beeld, geen wachten. De vorm van de JSON: tmp/plan/PLAN.md hoofdstuk 6.
## Leest Staat, en schrijft erin bij laad(), begin(), voer_uit(), knoop(), kies() en hint().
##
## Zo gebruikt de regie (kern/verhaal.gd) hem:
##   een tik        doe(tik(plek, ding, met))
##   doe(lijst)     rest = voer_uit(lijst); dan een voor een: zeg (de zinnen zijn al klaar), ga, hint, ... Bij een lees: gelezen, dan
##                  weer voer_uit() met wat erachter staat; weggegaan, dan vervalt dat
##   leesding(x)    is het kind klaar met lezen: doe(leesding(x)["dan"]). Ging het weg: niets doen, het bord blijft te lezen
##   een gesprek    k = begin_knoop(g, met); "" = een vaste_zin("weiger")
##                  n = knoop(g, k): zeg, doe(n.dan), dan kaartjes(g, k). Liggen er geen, dan verder met n.naar
##                  r = kies(g, k, keuze): zeg, doe(r.dan), dan r.naar; "" = dezelfde kaartjes opnieuw, zonder knoop()
##                  Start een gevolg een ander gesprek, dan neemt dat het over
##
## Niemand loopt vast, ook niet als het kind de pagina midden in iets dichtdoet:
##   - voer_uit() doet wat onthouden moet worden in een keer, voor er iets te zien is, tot waar het kind weg kan lopen;
##   - een keuze die maar een keer mag en iets geeft, telt pas als haar gevolgen gedaan zijn;
##   - wordt een gesprek afgebroken tussen twee dingen die bij elkaar horen (het meel is weg, de koek nog niet gelezen), dan
##     begint het volgende gesprek daar (vlag half:<gesprek>). Een speelvorm (`speel`) telt daarbij als een leesding;
##   - laad() heelt een opslag die niet klopt, en rekent na of het einde nog te halen is (uitspeelbaar).

##
## Formaat 2 (aflevering 2 en verder; tmp/plan/seizoen/MOTOR.md hoofdstuk 3) heeft erbij: het dal (kern/dal.gd), `als` in een lijst gevolgen (plat), speelvormen
## (spel, spel_uit), tijd, aankomst, na_lezen, dracht, gesprekje, kleedpraat, rammelt, beloning. Elke tekst die hier vandaan komt heeft de zelfgekozen namen
## al ingevuld; wie rechtstreeks in `gegevens` kijkt krijgt "{wagon}" te zien.

const FORMATEN: Array[int] = [1, 2]
const MOTOR := 2                 ## `motor` in de json mag niet hoger zijn: dan is dit spel te oud voor dat verhaal
const TOESTAND: Array[String] = ["zet", "wis", "geef", "neem", "dal", "kleed", "staart"]      ## staat meteen vast
const BREEKT: Array[String] = ["lees", "gesprek", "speel", "rust"]                              ## hier kan het kind weglopen; wat erna komt wacht daarop
const KAARTJES := 3
const DIEP := 40                 ## zoveel knopen of gevolgen achter elkaar is een kring

## Een afgedwongen loting, lotnaam -> waarde. Hoofd vult dit uit ?lot=dader:knol,meel:ruil (alleen debug); loot() houdt zich eraan.
static var dwing := {}
static var _alle: Array[Dictionary] = []

var id: String
var gegevens: Dictionary

var _lot := {}                   ## de loting tijdens loot(); anders staat hij in Staat onder "lot:"
var _beurt := {}                 ## soort vaste zin -> hoe vaak gevraagd
var _droom := {}                 ## {"vlaggen", "tas"} tijdens uitspeelbaar(): dan raakt niets de echte Staat
var _hier := ["", 0]             ## [plek, het hoeveelste bezoek]: wie er om de beurt staat, blijft staan tot je weggaat

## [{id, nummer, titel}], uit res://verhaal/index.json (gebakken door gereedschap/spel/verhaal.sh). Wat nog niet af is (geen `"af": true`) alleen met `ook_onaf`.
static func lijst(ook_onaf := false) -> Array[Dictionary]:
	if _alle.is_empty():
		var pad := "res://verhaal/index.json"
		var d = JSON.parse_string(FileAccess.get_file_as_string(pad)) if FileAccess.file_exists(pad) else null
		if d is Dictionary: _alle.assign(d.get("afleveringen", []))
	return _alle.filter(func(a: Dictionary) -> bool: return ook_onaf or a.get("af", false))

## Loopt dit verhaal al, dan is de opslag daarna ook heel: zie herstel().
static func laad(id_: String) -> Aflevering:
	var pad := "res://verhaal/%s/aflevering.json" % id_
	var d = JSON.parse_string(FileAccess.get_file_as_string(pad)) if FileAccess.file_exists(pad) else null
	if not d is Dictionary or not int(d.get("formaat", 0)) in FORMATEN or int(d.get("motor", 1)) > MOTOR:
		push_error("Aflevering: %s ontbreekt, of is voor een ander spel" % pad)
		return null
	var a := Aflevering.new()
	a.id = id_
	a.gegevens = d
	if a.formaat() > 1: for ding: String in Dal.lijst().get("dingen", {}): if a._in_deze(Dal.lijst()["dingen"][ding]): d["dingen"].get_or_add(ding, Dal.lijst()["dingen"][ding])      # wat blijft doet het in elke aflevering
	if str(Staat.verhaal.get("aflevering", "")) == id_ and str(Staat.verhaal.get("speler", "")) != "": a.herstel()
	return a

# ------------------------------------------------------------------ begin

## lotnaam -> waarde. `liever_niet`: {"dader": ["knol"]}, die komen alleen als er niets anders is.
func loot(zaad: int, liever_niet := {}) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = zaad
	_lot = {}
	for l: Dictionary in gegevens["lotingen"]:
		var naam: String = l["id"]
		var uit: Array = l["uit"].filter(func(w: Variant) -> bool: return not liever_niet.get(naam, []).has(w))
		if uit.is_empty(): uit = l["uit"]
		var w: String = uit[r.randi() % uit.size()]        # ook trekken als de loting niet meedoet: zo verschuift de rest niet
		if dwing.has(naam):
			if l["uit"].has(dwing[naam]): w = dwing[naam]
			else: push_error("Aflevering: ?lot= kent %s:%s niet" % [naam, dwing[naam]])
		_lot[naam] = w if klopt(l.get("als")) else ""
	var klaar := _lot
	_lot = {}
	return klaar

## Een nieuw verhaal: Staat leeg, de loting erin en de losse voorwerpen op hun plek. Wie al speelde krijgt een andere dader en waar het
## kan de andere kant van elke zoektocht.
func begin(speler: String, zaad: int) -> void:
	Staat.begin_opnieuw()
	var lot := loot(zaad, _liever_niet())
	Staat.verhaal = {"aflevering": id, "speler": speler, "zaad": zaad, "staplek": gegevens["wereld"]["start"]["staplek"], "opnieuw": not Staat.klaar_met(id).is_empty()}
	Staat.boek["speler"] = speler
	for naam: String in lot: Staat.zet("lot:" + naam, lot[naam])
	_leg_neer()

## Uit het boek dat de regie bij het einde bijwerkt: {"daders": [alle die al gevonden zijn], "laatste": de loting van de vorige keer}.
func _liever_niet() -> Dictionary:
	var uit := {}
	var klaar = Staat.boek.get("klaar")
	klaar = klaar.get(id) if klaar is Dictionary else null
	if not klaar is Dictionary: return uit
	var vorige = klaar.get("laatste")
	if vorige is Dictionary:
		for naam: String in vorige: uit[naam] = [str(vorige[naam])]
	var gehad = klaar.get("daders")
	for l: Dictionary in gegevens["lotingen"]:
		if l["id"] != "dader" or not gehad is Array: continue
		var niet: Array = gehad + uit.get("dader", [])
		if l["uit"].any(func(w: Variant) -> bool: return not niet.has(w)): uit["dader"] = niet      # alle drie gehad: alleen niet weer dezelfde
	return uit

## ligt:<voorwerp> = "plek/verstop" voor alles wat ergens los ligt. `alles` = false: alleen wat nog geen plek heeft.
func _leg_neer(alles := true) -> void:
	for l: Dictionary in gegevens["liggen"]:
		var plek := _plek_van(l)
		if plek != "" and (alles or not Staat.vlaggen.get("ligt:" + l["voorwerp"]) is String): _zet("ligt:" + l["voorwerp"], "%s/%s" % [plek, _verdeel(plek).get(l["voorwerp"], "")])

func _plek_van(l: Dictionary) -> String:
	return l["plek"] if l["plek"] is String else waarde(l["plek"]["lot"])

## {voorwerp of lintje: verstopplek} op een plek. Zelfde verhaal, zelfde antwoord, en nooit twee dingen op een hoop. Een lintje ligt
## liefst half achter iets; wat het verhaal nodig heeft juist niet.
func _verdeel(plek: String) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d/%s" % [_zaad(), plek])
	var open: Array[String] = []
	var achter: Array[String] = []
	for v: Dictionary in Platen.plek(plek).get("verstop", []):
		var rij := open if str(v.get("achter", "")) == "" else achter
		rij.insert(r.randi() % (rij.size() + 1), v["id"])
	var over := open + achter
	var uit := {}
	for l: Dictionary in gegevens["liggen"]:
		if _plek_van(l) != plek or uit.has(l["voorwerp"]) or over.is_empty(): continue
		var hier: String = l.get("bij", {}).get(plek, "")          # het verhaal wil het juist daar: er cirkelt een vuurvlieg boven
		if hier in over:
			over.erase(hier)
			uit[l["voorwerp"]] = hier
		else: uit[l["voorwerp"]] = over.pop_front()
	for v: Dictionary in gegevens["verzamel"]:
		if v["plek"] == plek and not over.is_empty(): uit[v["id"]] = over.pop_back()
	return uit

func _zaad() -> int:
	var z = Staat.verhaal.get("zaad", 0)
	return int(z) if z is int or z is float else 0

# ------------------------------------------------------------------ lezen en schrijven in Staat (of in de droom van uitspeelbaar)

func _vlaggen() -> Dictionary:
	return Staat.vlaggen if _droom.is_empty() else _droom["vlaggen"]

func _tas() -> Array:
	return Staat.tas if _droom.is_empty() else _droom["tas"]

## Ook een rare waarde uit een kapotte opslag is dan gewoon aan of uit.
func _aan(vlag: String) -> bool:
	var w = _vlaggen().get(vlag)
	return w if w is bool else w != 0 if w is int or w is float else w != "" if w is String else false

func _tekst(vlag: String) -> String:
	var w = _vlaggen().get(vlag, "")
	return w if w is String else ""

func _aantal(vlag: String) -> int:
	var w = _vlaggen().get(vlag, 0)
	return maxi(0, int(w)) if w is int or w is float or w is bool else 0

func _zet(vlag: String, w: Variant = true) -> void:
	if _droom.is_empty(): Staat.zet(vlag, w)
	else: _droom["vlaggen"][vlag] = w

func _geef(voorwerp: String) -> void:
	if _tekst("ligt:" + voorwerp) != "": _zet("ligt:" + voorwerp, "")
	if _droom.is_empty(): Staat.pak(voorwerp)
	elif not _droom["tas"].has(voorwerp): _droom["tas"].append(voorwerp)

func _neem(voorwerp: String) -> void:
	if _tekst("ligt:" + voorwerp) != "": _zet("ligt:" + voorwerp, "")
	if _droom.is_empty(): Staat.leg_weg(voorwerp)
	else: _droom["tas"].erase(voorwerp)

# ------------------------------------------------------------------ voorwaarden

func klopt(v: Variant) -> bool:
	if v == null: return true
	if v is String: return _aan(v)
	match v[0]:
		"niet": return not klopt(v[1])
		"en": return v.slice(1).all(klopt)
		"of": return v.slice(1).any(klopt)
		"min": return v.slice(2).filter(klopt).size() >= int(v[1])
		"heeft": return _tas().has(v[1])
		"lot": return str(_lot[v[1]] if _lot.has(v[1]) else _tekst("lot:" + v[1])) == str(v[2])
		"was": return _aan("was:" + v[1])
		"dal": return Dal.waarde(v[1]) == str(v[2]) if v.size() > 2 else Dal.gekozen(v[1])
		"klaar": return not Staat.klaar_met(v[1]).is_empty()
		"draagt" when not v[1] in ["speler", "komma"]: return v[2] in heeft_op(v[1], Staat.plek).split("+")
		"draagt": return Kleren.draagt(v[1]).values().any(func(k: String) -> bool: return k == v[2] or k.get_slice("/", 0) == v[2])
		"kleed": return Kleren.heeft(v[1])
		"grapjes": return _gevonden().size() >= int(v[1])
		"grapje": return _gevonden().has(v[1])
		"lintjes": return Staat.aantal_lintjes() >= int(v[1])
		"hier": return Staat.plek == v[1]
	push_error("Aflevering: onbekende voorwaarde %s" % [v])
	return false

func _gevonden() -> Array:
	var g = Staat.boek.get("grapjes")
	return g if g is Array else []

## Een loting, een naam uit `afgeleid`, "speler" (het dier dat het kind koos), "hoe": "lees" of "tik", zoals het nu speelt, of "dal.kleur".
func waarde(naam: String) -> String:
	if naam == "speler": return str(Staat.verhaal.get("speler", ""))
	if naam.begins_with("dal."): return Dal.waarde(naam.trim_prefix("dal."))
	if naam == "hoe": return "tik" if Oor.tikken_mag and (Oor.liever_tikken() or Oor.nu == "geen") else "lees"
	for r: Array in gegevens.get("afgeleid", {}).get(naam, []):
		if klopt(r[1]): return r[0]
	return _tekst("lot:" + naam)

func is_klaar() -> bool:
	return klopt(gegevens["einde"]["als"])

## Is het al avond (of nacht)? `wereld.avond` is een voorwaarde; zonder die sleutel blijft het dag. Formaat 2: `licht` uit wereld.tijd.
func is_avond(plek := Staat.plek) -> bool:
	if formaat() > 1: return tijd(plek)["licht"] != "dag"
	return gegevens["wereld"].has("avond") and klopt(gegevens["wereld"]["avond"])

# ------------------------------------------------------------------ zinnen en gevolgen

## Z[] met `per` uitgewerkt: [{id, wie, gevoel, tekst}], en `plaat` als de zin er een vijfde veld voor heeft. Wat al uitgewerkt is blijft zo.
func zinnen(lijst_: Array) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for z: Variant in lijst_:
		if z is Array:
			uit.append({"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": Dal.vul(z[3])})
			if z.size() > 4: uit[-1]["plaat"] = Dal.vul(z[4])                            # een plaatje uit beeld/gemeen erbij
		elif z.has("per"): uit.append_array(zinnen(z.get(waarde(z["per"]), z.get("anders", []))))
		elif z.has("tekst"): uit.append(z)
	return uit

## De volgende uit vast[soort], om de beurt; {} als de aflevering die soort niet heeft.
func vaste_zin(soort: String) -> Dictionary:
	var rij := zinnen(gegevens["vast"].get(soort, []))
	if rij.is_empty(): return {}
	var n := int(_beurt.get(soort, 0))
	_beurt[soort] = n + 1
	return rij[n % rij.size()]

## Elke `als` in een lijst gevolgen vervangen door het goede rijtje, allemaal bekeken zoals het NU is. Alles wat hier een lijst teruggeeft (tik, knoop, kies,
## leesding, spel_uit ...) is al plat; alleen wie een lijst uit `gegevens` haalt moet dit nog doen, voor het eerste gevolg.
func plat(gevolgen: Array) -> Array:
	var uit := []
	for g: Array in gevolgen:
		if g[0] != "als": uit.append(g)
		else: uit.append_array(plat(g[2] if klopt(g[1]) else g[3] if g.size() > 3 else []))
	return uit

## Doet alles uit TOESTAND zelf, allemaal nu meteen, en geeft de rest terug voor de regie, met in elke `zeg` de zinnen uitgewerkt
## zoals ze op die plaats in de lijst horen te zijn. Bij de eerste uit BREEKT houdt hij op: daar kan het kind weglopen. Wat
## daarna komt staat nog onaangeraakt in de rest; is het lezen gelukt, geef dat dan opnieuw aan voer_uit.
## Een gevolg ["zet", vlag, waarde] komt van de motor zelf.
func voer_uit(gevolgen: Array) -> Array:
	var rest := []
	gevolgen = plat(gevolgen)
	for i in gevolgen.size():
		var g: Array = gevolgen[i]
		match g[0]:
			"zet": _zet(g[1], g[2] if g.size() > 2 else true)
			"wis": _zet(g[1], false)
			"geef": _geef(g[1])
			"neem": _neem(g[1])
			"zeg", "kijk":
				var z := zinnen(g.slice(1))
				if not z.is_empty(): rest.append([g[0]] + z)
			"dal", "kleed", "staart": if _droom.is_empty(): _blijvend(g)
			_:
				if g[0] in BREEKT: return rest + gevolgen.slice(i)
				rest.append(g)
	return rest

## Wat over dit verhaal heen blijft; in de naam mag een keuze zitten: ["staart", "blad_{kleur#}"]. ["kleed", stuk, "aan"] trekt het meteen aan; wat van Komma is ("voor" in beeld/kleren.json), bij Komma. "komma": hij trekt het aan, ook als het jou ook past.
func _blijvend(g: Array) -> void:
	if g[0] == "dal": Dal.zet(g[1], str(g[2]))
	elif g[0] == "staart": Staat.staart(Dal.vul(str(g[1])))
	else:
		var stuk := Dal.vul(str(g[1]))
		Kleren.geef(stuk)
		if g.size() > 2: Kleren.draag("speler" if g[2] == "aan" and Kleren.past("speler", stuk) else "komma", str(Kleren.stuk(stuk).get("soort", "")), stuk)

# ------------------------------------------------------------------ een plek

## [{id, plaat, staplek, gesprek, wacht}] voor wereld.begin. `wacht`: dit dier heeft iets nieuws te zeggen of te horen (het wolkje). Bij
## de vraag aan een verdachte is dat voor alle drie gelijk: het wolkje verraadt niets.
func dieren(plek: String) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for w in _bewoners(plek):
		# delen er meer dieren een gesprek (het feest), dan heeft alleen wie het voert een wolkje; de lamp in het hol woont nergens: daar staat Stoer
		var met: String = gegevens["gesprekken"][w["gesprek"]]["met"] if w.get("gesprek", "") != "" else ""
		var eigen: bool = met != "" and (met == w["figuur"] or formaat() > 1 and not gegevens["wonen"].any(func(q: Dictionary) -> bool: return met in ([q["figuur"]] if q["figuur"] is String else q["figuur"])))
		uit.append({"id": w["figuur"], "plaat": gegevens["figuren"][w["figuur"]]["plaat"], "staplek": w.get("staplek", ""), "gesprek": w.get("gesprek", ""),
			"wacht": eigen and _iets_nieuws(w["gesprek"])})
		for k: String in ["x", "z", "kijkt", "slaapt", "houding", "lamp"]: if w.has(k): uit[-1][k] = w[k]            # staat waar geen staplek is, zoals boven op de rots; slaapt = waar hij van droomt; houding = hij zit of ligt
	return uit

func _bewoners(plek: String) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var gehad := {}
	for w: Dictionary in gegevens["wonen"]:
		if w["figuur"] is Array:                                                           # om de beurt: bij elk bezoek een ander, en nooit wie al ergens staat
			w = w.duplicate()
			w["figuur"] = w["figuur"][_bezoek(w["plek"]) % w["figuur"].size()]
			if gegevens["gesprekken"].has("gast_" + w["figuur"]): w["gesprek"] = "gast_" + w["figuur"]
		if gehad.has(w["figuur"]) or not klopt(w.get("als")): continue
		gehad[w["figuur"]] = true
		if w["plek"] == plek: uit.append(w)
	return uit

func _iets_nieuws(gesprek: String) -> bool:
	var k := begin_knoop(gesprek)
	if k == "" or k == "einde": return false
	if _is_groet(gesprek, k) and not _aan("zag:%s.%s" % [gesprek, k]): return true
	for i in DIEP:
		var n := _knoop(gesprek, k)
		if _doet(n.get("dan", [])): return true
		if n.has("kies") or not n.has("naar"): break
		k = n["naar"]
	for c: Dictionary in _knoop(gesprek, k).get("kies", []):
		if (c.get("als") != null or _doet(c.get("dan", []))) and klopt(c.get("als")) and _aantal("vroeg:%s.%s.%s" % [gesprek, k, c["id"]]) == 0: return true
	return false

## [{id, plaat, verstop}]; een lintje heet "lint_<plek>".
func voorwerpen(plek: String) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var gehad := {}
	var plaats := _verdeel(plek)
	var bestaat: Array = Platen.plek(plek).get("verstop", []).map(func(v: Dictionary) -> String: return v["id"])
	for l: Dictionary in gegevens["liggen"]:
		var v: String = l["voorwerp"]
		if gehad.has(v) or _tas().has(v) or _plek_van(l) != plek or not klopt(l.get("als")): continue
		if _vlaggen().has("ligt:" + v) and _tekst("ligt:" + v) == "": continue          # al gepakt
		gehad[v] = true
		var waar := _tekst("ligt:" + v).get_slice("/", 1)
		uit.append({"id": v, "plaat": gegevens["voorwerpen"][v].get("plaat", v), "verstop": waar if bestaat.has(waar) else plaats.get(v, "")})
	for l: Dictionary in gegevens["verzamel"]:
		if l["plek"] == plek and not _aan("lint:" + plek) and not _tas().has(l["id"]):
			uit.append({"id": l["id"], "plaat": "lint", "verstop": plaats.get(l["id"], "")})
	return uit

## {ding: {beeld, lus}}
func toestanden(plek: String) -> Dictionary:
	var uit := {}
	for t: Dictionary in gegevens["toestanden"] + Dal.lijst().get("toestanden", []).filter(_in_deze):      # eerst die van nu, dan hoe het in het dal gebleven is
		var ding: String = t["ding"].get_slice("/", 1)
		if t["ding"].get_slice("/", 0) == plek and not uit.has(ding) and klopt(t.get("als")):
			uit[ding] = {"beeld": Dal.vul(t["beeld"]), "lus": bool(t.get("lus", false))}
	return uit

func tikbaar(plek: String) -> Array[String]:
	var uit: Array[String] = []
	uit.assign(namen(plek).keys())
	return uit

## {ding: "de takel"}, voor het naamkaartje.
func namen(plek: String) -> Dictionary:
	var uit := {}
	for d: String in gegevens["dingen"]:
		if d.get_slice("/", 0) == plek: uit[d.get_slice("/", 1)] = Dal.vul(gegevens["dingen"][d]["naam"])
	return uit

## De gevolgen van een tik; kijkzin en weigerzin als ["zeg", ...]. [] = hier heeft het verhaal niets over te zeggen.
func tik(plek: String, ding: String, met := "") -> Array:
	if met != "" and not _tas().has(met): met = ""                                       # net gebruikt: dan is het een gewone tik
	var d: Dictionary = gegevens["dingen"].get(plek + "/" + ding, {})
	for r: Dictionary in d.get("doe", []):
		if str(r.get("met", "")) == met and klopt(r.get("als")): return plat(r["dan"])
	if met != "": return [["zeg", vaste_zin("weiger")]]
	return [["zeg"] + d["kijk"]] if d.has("kijk") else []

## {open: bool, dan: gevolgen}. Een plek die niet meedoet of nog niet gebakken is, is dicht.
func uitgang(van: String, naar: String) -> Dictionary:
	if _open(van, naar): return {"open": true, "dan": []}
	for d: Dictionary in gegevens["wereld"].get("dicht", []):
		if d["van"] == van and d["naar"] == naar and (formaat() > 1 or _doet_mee(naar)) and not (d.has("tenzij") and klopt(d["tenzij"])): return {"open": false, "dan": plat(d["dan"])}
	return {"open": false, "dan": [["zeg", vaste_zin("dicht")]]}

## De uitgangen van een plek (id's uit plek.json) waar je nu niet door kunt, voor "dicht" van wereld.begin.
func dicht(plek: String) -> Array[String]:
	var uit: Array[String] = []
	for u: Dictionary in Platen.plek(plek).get("uitgangen", []):
		if not _open(plek, str(u.get("naar", ""))): uit.append(u["id"])
	return uit

## Uitgangen waar nu geen pijl hoort: de regel in `dicht` heeft een `zolang`, en die klopt nu niet. In het donker van de tunnel is het gat er nog niet te zien.
func geen_pijl(plek: String) -> Array[String]:
	var uit: Array[String] = []
	for u: Dictionary in Platen.plek(plek).get("uitgangen", []):
		if gegevens["wereld"].get("dicht", []).any(func(d: Dictionary) -> bool: return d["van"] == plek and d["naar"] == u.get("naar", "") and d.has("zolang") and not klopt(d["zolang"])): uit.append(u["id"])
	return uit

## Jouw wagon staat als "Thuis" op de kaart (`wereld.thuis`), en is zolang dicht als de regel van `dicht` die erheen gaat het zegt. Geeft de gevolgen van die
## regel (iemand zegt waarom), of [] als het kind er heen kan.
func thuis_dicht() -> Array:
	return plat(_thuis_regel().get("dan", []))

## Hoort op de kaart nog het plaatje van een volle wagon? Met `"leeg": true` in de regel niet meer: hij is leeg, maar je kunt er nog niet heen.
func thuis_vol() -> bool: return not _thuis_regel().get("leeg", true)

func _thuis_regel() -> Dictionary:
	for d: Dictionary in gegevens["wereld"].get("dicht", []): if d["naar"] == gegevens["wereld"].get("thuis", "") and not klopt(d.get("tenzij")): return {"leeg": false}.merged(d, true)
	return {}

func _open(van: String, naar: String) -> bool:
	return _doet_mee(naar) and not gegevens["wereld"].get("dicht", []).any(func(d: Dictionary) -> bool:
		return d["van"] == van and d["naar"] == naar and not klopt(d.get("tenzij")))

## Is die plek er op dit moment helemaal niet meer (een regel in `dicht` met `"weg": true`)? Dan staat er geen pijl en ligt hij niet op de kaart: de heg reed weg.
func verdwenen(plek: String) -> bool:
	return gegevens["wereld"].get("dicht", []).any(func(d: Dictionary) -> bool: return d["naar"] == plek and d.get("weg", false) and not klopt(d.get("tenzij")))
## Waar een pijl heen mag wijzen: de plekken van dit verhaal, en waar een weg dicht is met een bord ervoor. [] = overal (aflevering 1).
func pijlen() -> Array:
	if formaat() == 1: return []
	var w: Dictionary = gegevens["wereld"]
	return w["plekken"] + w["uitstapjes"] + w.get("dicht", []).map(func(d: Dictionary) -> String: return d["naar"])

func _doet_mee(plek: String) -> bool:
	var w: Dictionary = gegevens["wereld"]
	return (w["plekken"].has(plek) or w["uitstapjes"].has(plek)) and not Platen.plek(plek).is_empty()

# ------------------------------------------------------------------ gesprekken

func _knoop(gesprek: String, knoop_: String) -> Dictionary:
	return gegevens["gesprekken"].get(gesprek, {}).get("knopen", {}).get(knoop_, {})

func _is_groet(gesprek: String, knoop_: String) -> bool:
	return gegevens["gesprekken"][gesprek]["start"].any(func(s: Dictionary) -> bool: return s.get("eens", false) and s["naar"] == knoop_)

## Waar een gesprek begint. "" = er is niets te zeggen; met een voorwerp erbij: het past niet, zeg een vaste_zin("weiger").
func begin_knoop(gesprek: String, met := "") -> String:
	var g: Dictionary = gegevens["gesprekken"].get(gesprek, {})
	if met != "" and _tas().has(met):
		for r: Dictionary in g.get("geef", []):
			if r["met"] == met and klopt(r.get("als")): return r["naar"]
		return ""
	var half := _tekst("half:" + gesprek)
	if _is_open(gesprek, half): return half
	for s: Dictionary in g.get("start", []):
		if s.get("eens", false) and _aan("zag:%s.%s" % [gesprek, s["naar"]]): continue
		if klopt(s.get("als")): return s["naar"]
	return ""

## {zeg, dan, naar}, een keer vragen bij het binnengaan. `naar` ("einde" of een knoop) geldt als er geen kaartjes liggen.
func knoop(gesprek: String, knoop_: String) -> Dictionary:
	var k := _knoop(gesprek, knoop_)
	if k.is_empty():
		if knoop_ != "einde": push_warning("Aflevering: knoop %s.%s bestaat niet" % [gesprek, knoop_])
		return {"zeg": zinnen([]), "dan": [], "naar": "einde"}
	if _is_groet(gesprek, knoop_): _zet("zag:%s.%s" % [gesprek, knoop_])
	var dan := plat(k.get("dan", []))
	var naar: String = k.get("naar", "einde")
	# Waar gaan we verder als het gesprek hierna afbreekt? Alleen van belang als er al iets gebeurd is dat niet terug kan.
	var vlag := "half:" + gesprek
	if _aan(vlag) and not _leest_nog(_knoop(gesprek, _tekst(vlag))): _zet(vlag, knoop_ if _keten_doet(gesprek, knoop_) else "")
	if _aan(vlag) and _tekst(vlag) != knoop_: pass                                       # er is eerder een brief blijven liggen
	elif k.get("heel", false):                                                            # hier wordt iets voorgespeeld (de woorden vliegen naar huis): wie halverwege weggaat ziet het de volgende keer helemaal. Waar het dan verder gaat zegt `start`
		if _aan(vlag): dan.push_front(["zet", vlag, ""])
	elif _aan(vlag) or _doet(dan, false):
		var straks := knoop_ if _doet(dan.filter(_is_lees)) else naar if not k.has("kies") and _keten_doet(gesprek, naar) else ""
		if straks != _tekst(vlag): dan.insert(0 if straks == knoop_ else _na_het_laatste(dan), ["zet", vlag, straks])
	return {"zeg": zinnen(k.get("zeg", [])), "dan": dan, "naar": naar}

## Hoogstens drie: [{id, zin_id, tekst, grijs}]. Wat nog niet gekozen is eerst, dan wat het minst gekozen is (zo komt alles aan de
## beurt), en de keuze die sluit als laatste. `voorop`: ligt altijd bovenaan, ook als hij al eens gekozen is (het volgende pakje van Dot).
func kaartjes(gesprek: String, knoop_: String) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var sluit: Array[Dictionary] = []
	var rijen := {}
	for c: Dictionary in _knoop(gesprek, knoop_).get("kies", []):
		var keer := _aantal("vroeg:%s.%s.%s" % [gesprek, knoop_, c["id"]])
		if not klopt(c.get("als")) or (c.get("eens", false) and keer > 0 and not _leest_nog(c)): continue
		var kaart := {"id": c["id"], "zin_id": c["zin"][0], "tekst": Dal.vul(c["zin"][1]), "grijs": keer > 0 and not c.get("voorop", false)}
		if c.get("sluit", false): sluit.append(kaart)
		else: rijen.get_or_add(-1 if c.get("voorop", false) else keer, []).append(kaart)
	var keren := rijen.keys()
	keren.sort()
	for keer: int in keren: uit.append_array(rijen[keer])
	uit.resize(mini(uit.size(), KAARTJES - mini(1, sluit.size())))
	return uit + sluit.slice(0, 1)

## Dit kaartje telt niet als gekozen.
func toch_niet(gesprek: String, knoop_: String, keuze: String) -> void:
	var vlag := "vroeg:%s.%s.%s" % [gesprek, knoop_, keuze]
	_zet(vlag, maxi(0, _aantal(vlag) - 1))

## Wat er na het voorlezen van een kaartje gebeurt: {zeg, dan, naar}; naar "" = dezelfde kaartjes liggen er weer.
func kies(gesprek: String, knoop_: String, keuze: String) -> Dictionary:
	for c: Dictionary in _knoop(gesprek, knoop_).get("kies", []):
		if c["id"] != keuze: continue
		var dan := plat(c.get("dan", []))
		var naar: String = c.get("naar", "")
		var vlag := "vroeg:%s.%s.%s" % [gesprek, knoop_, keuze]
		var verder := naar != "" and _keten_doet(gesprek, naar)
		if verder and (c.get("eens", false) or _doet(dan, false)): dan.insert(_na_het_laatste(dan), ["zet", "half:" + gesprek, naar])
		# Eerst praat het dier. Doet het kind dan de pagina dicht, dan moet het kaartje er de volgende keer nog liggen.
		if _doet(dan): dan.push_front(["zet", vlag, _aantal(vlag) + 1])
		else: _zet(vlag, _aantal(vlag) + 1)
		return {"zeg": zinnen(c.get("zeg", [])), "dan": dan, "naar": naar}
	push_warning("Aflevering: keuze %s.%s.%s bestaat niet" % [gesprek, knoop_, keuze])
	return {"zeg": zinnen([]), "dan": [], "naar": "einde"}

## {id, soort, titel, regels: [{id, tekst}], voor, na, dan}; {} als het niet bestaat. `dan` is voor de regie, als alles gelezen is. Formaat 2 kan er
## `per_regel` (G[] per regel), `steen`, `ijs`, `laag`, `leeg` en `nadert` bij hebben.
func leesding(id_: String) -> Dictionary:
	var l: Dictionary = gegevens["leesdingen"].get(id_, {})
	if l.is_empty(): return {}
	var uit := {"id": id_, "soort": l["soort"], "titel": Dal.vul(l["titel"]), "regels": l["regels"].map(func(r: Array) -> Dictionary: return {"id": r[0], "tekst": Dal.vul(r[1])}),
		"voor": zinnen(l.get("voor", [])), "na": zinnen(l.get("na", [])), "dan": plat(l.get("dan", []))}
	for k: String in ["steen", "ijs", "laag", "leeg", "nadert", "blijft", "naam", "meteen"]: if l.has(k): uit[k] = l[k]
	if l.has("per_regel"): uit["per_regel"] = l["per_regel"].map(plat)
	return uit

## Verandert deze lijst iets dat onthouden wordt? `ook_lezen`: iets dat pas na het voorlezen verandert telt ook.
func _doet(gevolgen: Array, ook_lezen := true) -> bool:
	return plat(gevolgen).any(func(g: Array) -> bool: return g[0] in TOESTAND or (ook_lezen and (g[0] == "gesprek" or (_is_lees(g) and _doet(_erna(g))))))

## De plaats direct achter het laatste gevolg dat iets onthoudt (is er geen: het eind). Wat daar staat gebeurt in een adem mee.
func _na_het_laatste(gevolgen: Array) -> int:
	for i in range(gevolgen.size(), 0, -1): if _doet([gevolgen[i - 1]], false): return i
	return gevolgen.size()

## Ook een speelvorm: die moet uit zijn voor er iets van komt.
func _is_lees(g: Array) -> bool:
	return g[0] in ["lees", "speel"]

## Wat er gebeurt als dit gelezen of gespeeld is. Alle uitkomsten van een speelvorm doen voor een puzzel hetzelfde (de toets keurt dat): de eerste telt.
func _erna(g: Array) -> Array:
	if g[0] == "speel": return spel_uit(g[1])
	return gegevens["leesdingen"].get(g[1], {}).get("dan", [])

## Gebeurt er nog iets vanaf deze knoop, tot er weer iets te kiezen is?
func _keten_doet(gesprek: String, knoop_: String) -> bool:
	for i in DIEP:
		var k := _knoop(gesprek, knoop_)
		if _doet(k.get("dan", [])): return true
		if k.is_empty() or k.has("kies"): return false
		knoop_ = k.get("naar", "einde")
	return false

## Zit er in deze knoop of keuze een brief of bord dat iets doet en nog niet gelezen is?
func _leest_nog(k: Dictionary) -> bool:
	for g: Array in plat(k.get("dan", [])).filter(_is_lees):
		for d: Array in plat(_erna(g)):
			if d[0] == "zet" and not _aan(d[1]): return true
	return false

## Opent dit voorwerp een brief die nog niet gelezen is? Dan is een tik erop in de tas genoeg.
func leest_nog(voorwerp: String) -> bool:
	return _leest_nog({"dan": gegevens["voorwerpen"].get(voorwerp, {}).get("doe", [])})

## Is hier nog iets af te maken?
func _is_open(gesprek: String, knoop_: String) -> bool:
	var k := _knoop(gesprek, knoop_)
	return _leest_nog(k) if _doet(plat(k.get("dan", [])).filter(_is_lees)) else _keten_doet(gesprek, knoop_)

# ------------------------------------------------------------------ formaat 2: het dal, het jaar en wie er wat van vindt

func formaat() -> int: return int(gegevens.get("formaat", 1))

## Het leesniveau: E4 (eind groep 4), B5, M5 of E5 (begin, midden en eind groep 5).
func niveau() -> String: return str(gegevens.get("niveau", "E4"))

## {jaar, weer, licht, kleur, wind}. Per eigenschap telt de eerste regel van `wereld.tijd` die klopt en die eigenschap noemt.
## jaar "" = zomer; licht = dag, avond of nacht; kleur = "", "dof", "goud", "rood" of "roze"; wind = ja of nee.
func tijd(plek: String) -> Dictionary:
	var w: Dictionary = gegevens["wereld"]
	var uit := {"jaar": "", "weer": "", "licht": "avond" if w.has("avond") and klopt(w["avond"]) else "dag", "kleur": "", "wind": "ja" if formaat() > 1 or _aan("wind_terug") else "nee"}
	var gehad := {}
	for r: Dictionary in w.get("tijd", []):
		if not _op_plek(r, plek) or not klopt(r.get("als")): continue
		for k: String in uit: if r.has(k) and not gehad.has(k):
			gehad[k] = true
			uit[k] = Dal.waarde(r[k].trim_prefix("dal.")) if str(r[k]).begins_with("dal.") else str(r[k])
	return uit

## Waait het in het dal? Formaat 1: na de vlag wind_terug. Formaat 2: `wind` uit wereld.tijd, standaard ja.
func waait(plek := Staat.plek) -> bool: return tijd(plek)["wind"] == "ja"

## `plek` in een regel: een naam, een lijst, "*" of niets (overal).
func _op_plek(r: Dictionary, plek: String) -> bool:
	var p: Variant = r.get("plek", "*")
	return p.has(plek) if p is Array else p == plek or p == "*"

## Mogen er nu meer dan twee dieren op een plek staan?
func vol() -> bool: return gegevens["wereld"].has("vol") and klopt(gegevens["wereld"]["vol"])

## {id: {"zin", "derde_zin", "uit"}}: wat een klikgrapje op deze plek dit jaargetijde zegt in plaats van het gewone. `als`: alleen dan, anders zegt het
## het gewone. `uit`: zolang dat klopt is er niemand thuis (wat `als` ook zegt), en is een tik een gewone tik.
func grapjes(plek: String) -> Dictionary:
	var uit := {}
	var alle: Dictionary = gegevens["wereld"].get("grapjes", {})
	for g: String in alle:
		if g.get_slice("/", 0) != plek: continue
		if alle[g].has("uit") and klopt(alle[g]["uit"]): uit[g.get_slice("/", 1)] = {"uit": true}
		elif klopt(alle[g].get("als")): uit[g.get_slice("/", 1)] = Dal.vul_alles(alle[g]).merged({"uit": false}, true)
	return uit

## Wat er in deze aflevering bij staat: {plek: [stuk, ...]}, uit dal.json en uit `wereld.erbij`. Een stuk heeft de velden van plek.json. In dal.json mag er `van` en `tot`
## bij staan (de aflevering waarin het er voor het eerst en het laatst is), ook bij wat weg is ({"id": "duif", "van": 4}) en bij een staplek ({"op": [x, z, kijkt], "van": 4}).
## Zelfgekozen namen en `als` vult de wereld in: die hangen van het moment af.
func erbij() -> Dictionary:
	var uit := {}
	for bron: Dictionary in [Dal.lijst().get("erbij", {}), gegevens["wereld"].get("erbij", {})]:
		for plek: String in bron:
			var stuk: Dictionary = bron[plek].duplicate()
			for k: String in stuk: if stuk[k] is Array: stuk[k] = stuk[k].filter(_in_deze)
			if stuk.has("weg"): stuk["weg"] = stuk["weg"].map(func(x: Variant) -> String: return x["id"] if x is Dictionary else x)
			var staan := {}
			for s: String in stuk.get("staan", {}): if _in_deze(stuk["staan"][s]): staan[s] = stuk["staan"][s]["op"] if stuk["staan"][s] is Dictionary else stuk["staan"][s]
			if not staan.is_empty(): stuk["staan"] = staan
			else: stuk.erase("staan")
			uit.get_or_add(plek, []).append(stuk)
	return uit

## Is dit er in deze aflevering?
func _in_deze(x: Variant) -> bool:
	var nu := int(gegevens.get("nummer", Dal.nummer()))                   # niet Dal.nummer(): een verhaal dat nog moet beginnen heeft er nog geen
	return not x is Dictionary or int(x.get("van", 0)) <= nu and int(x.get("tot", 999)) >= nu

## Het hoeveelste bezoek aan deze plek is dit?
func _bezoek(plek: String) -> int: return _hier[1] if _hier[0] == plek else _aantal("keer:" + plek)

## Wat er bij het binnenkomen gebeurt, een keer vragen, na wereld.begin. Mag ook een gesprek zijn, of iets waar een puzzel naar kijkt. Een regel met `eens` komt daarna niet meer. `plek` mag een lijst zijn, of ontbreken:
## dan is het de eerste plek waar het klopt.
func aankomst(plek: String) -> Array:
	_hier = [plek, _aantal("keer:" + plek)]
	if formaat() > 1: _zet("keer:" + plek, _hier[1] + 1)
	var uit := []
	for r in _aankomsten(plek):
		if r.has("vlag"): _zet(r["vlag"])
		uit.append_array(plat(r["dan"]))
	return uit

func _aankomsten(plek: String) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var alle: Array = gegevens.get("aankomst", [])
	for i in alle.size():
		var r: Dictionary = alle[i].duplicate()
		if r.get("eens", false): r["vlag"] = "zag:aankomst.%s" % r.get("id", i)
		if _op_plek(r, plek) and not _aan(r.get("vlag", "")) and klopt(r.get("als")): uit.append(r)
	return uit

## Wat er gebeurt na elke kindzin die op deze plek gelezen of getikt is.
func na_lezen(plek: String) -> Array:
	var uit := []
	for r: Dictionary in gegevens.get("na_lezen", []): if _op_plek(r, plek) and klopt(r.get("als")): uit.append_array(plat(r["dan"]))
	return uit

## {figuur: stuk}: wat de bewoners van deze plek op hebben; "glas+pan" zijn er twee.
func dracht(plek: String) -> Dictionary:
	var uit := {}
	for w in _bewoners(plek):
		var stuk := heeft_op(w["figuur"], plek)
		if stuk != "": uit[w["figuur"]] = stuk
	return uit

## De eerste regel van `dracht` die klopt ("*" is elke bewoner), met wat hij ergens overhield (houdt).
func heeft_op(figuur: String, plek: String) -> String:
	var h := _tekst("houdt:" + figuur)                                                    # "kleed tot wakker_gezien"
	var uit: Array[String] = []
	if h != "" and not klopt(h.get_slice(" tot ", 1)): uit.append(h.get_slice(" tot ", 0))
	for r: Dictionary in gegevens.get("dracht", []):
		if not r["figuur"] in [figuur, "*"] or not _op_plek(r, plek) or not klopt(r.get("als")): continue
		if r["stuk"] != "" and not r["stuk"] in uit: uit.append(Dal.vul(r["stuk"]))
		break
	return "+".join(uit)

## ["draag", figuur, stuk, vlag]: hij houdt dit bij zich tot die vlag, waar hij ook heen gaat.
func houdt(figuur: String, stuk: String, vlag: String) -> void: _zet("houdt:" + figuur, "%s tot %s" % [stuk, vlag])

## {id, vorm, in, hints, geeft, draagt, vrij} van een speelvorm; {} als hij niet bestaat. Een stuk van `in` met `mits` = een voorwaarde die nu niet klopt valt weg.
func spel(id_: String) -> Dictionary:
	var s: Dictionary = gegevens.get("spelen", {}).get(id_, {})
	if s.is_empty(): return {}
	return {"id": id_, "vorm": s["vorm"], "in": Dal.vul_alles(_wat_geldt(s.get("in", {}))), "hints": zinnen(s.get("hints", [])), "geeft": s.get("geeft", []), "draagt": str(s.get("draagt", "")), "vrij": bool(s.get("vrij", false))}

func _wat_geldt(w: Variant) -> Variant:
	var telt := func(q: Variant) -> bool: return not (q is Dictionary and q.has("mits")) or klopt(q["mits"])
	if w is Array: return w.filter(telt).map(_wat_geldt)
	if not w is Dictionary: return w
	var uit := {}
	for k: Variant in w: if str(k) != "mits" and telt.call(w[k]): uit[k] = _wat_geldt(w[k])
	return uit

## De gevolgen van een uitkomst (een onbekende telt als de eerste). `dal` = wat het kind in de vorm koos: alleen wat in `geeft` staat wordt onthouden.
func spel_uit(id_: String, uitkomst := "", dal := {}) -> Array:
	var s: Dictionary = gegevens.get("spelen", {}).get(id_, {})
	var uit: Dictionary = s.get("uit", {})
	if s.is_empty() or s.get("vrij", false) or uit.is_empty(): return []
	if _droom.is_empty(): for naam: String in dal: if naam in s.get("geeft", []): Dal.zet(naam, str(dal[naam]))
	return plat(uit.get(uitkomst, uit.values()[0]))

## Het gesprekje dat hier nu klaarhangt: {id, wie: [a, b], zeg}; {} = geen. Heeft het kind het gehoord: gesprekje_gehoord(id). Een van de twee mag een ding
## zijn: een figuur met als portret "haven/laars" is er op die plek altijd bij.
func gesprekje(plek: String) -> Dictionary:
	var hier := _bewoners(plek).map(func(w: Dictionary) -> String: return w["figuur"])
	for g: Dictionary in gegevens.get("gesprekjes", []):
		if g["plek"] == plek and not _aan("zag:praatje." + g["id"]) and g["wie"].all(func(f: String) -> bool: return f in hier or str(gegevens["figuren"][f].get("portret", "")).begins_with(plek + "/")) and klopt(g.get("als")): return {"id": g["id"], "wie": g["wie"], "zeg": zinnen(g["zeg"])}
	return {}

func gesprekje_gehoord(id_: String) -> void: _zet("zag:praatje." + id_)

## Wat deze figuur van je kleren vindt; telt meteen als gezegd, en komt dan deze aflevering niet meer. Eerst de regels van de aflevering, dan die van het dal.
func kleedpraat(figuur: String) -> Array[Dictionary]:
	if formaat() < 2 or _aan("zag:kleed." + figuur): return zinnen([])
	var aan := Kleren.draagt("speler")
	for r: Dictionary in gegevens.get("kleedpraat", {}).get(figuur, []) + Dal.lijst().get("kleedpraat", {}).get(figuur, []).filter(_in_deze):
		if r.has("soort") and aan.get(r["soort"], "") in ["", Kleren.BEGIN["speler"].get(r["soort"], "")] or not klopt(r.get("als")): continue
		_zet("zag:kleed." + figuur)
		return zinnen(r["zeg"])
	return zinnen([])

## De voorwerpen in de tas die op zijn: hun `zolang` klopt niet meer.
func op() -> Array[String]:
	var uit: Array[String] = []
	for v: String in Staat.tas:
		var d: Dictionary = gegevens["voorwerpen"].get(v, {})
		if d.has("zolang") and not klopt(d["zolang"]): uit.append(v)
	return uit

## De voorwerpen in de tas die nu rammelen.
func rammelt() -> Array[String]:
	var uit: Array[String] = []
	for v: String in _tas():
		var d: Dictionary = gegevens["voorwerpen"].get(v, {})
		if d.has("rammelt") and klopt(d["rammelt"]): uit.append(v)
	return uit

## De gevolgen van genoeg lintjes, een keer; [] = nog niet, of al gehad.
func beloning() -> Array:
	var b: Dictionary = gegevens.get("beloning", {})
	if b.is_empty() or _aan("zag:beloning") or Staat.aantal_lintjes() < int(b["lintjes"]): return []
	_zet("zag:beloning")
	return plat(b["dan"])

## {scherm: "film" of "vorige", zinnen}: hoe de aflevering begint.
func vooraf() -> Dictionary:
	var b: Dictionary = gegevens.get("begin", {})
	return {"scherm": b.get("scherm", "film"), "zinnen": zinnen(b.get("zinnen", []))}

## {vorm: "feest" of "blad", tekst: [[id, tekst]]}: het slotscherm.
func slot() -> Dictionary:
	var e: Dictionary = gegevens["einde"]
	return {"vorm": e.get("vorm", "feest" if formaat() == 1 else "blad"), "tekst": Dal.vul_alles(e.get("tekst", []))}

# ------------------------------------------------------------------ hulp en boekje

## {id, trede, zin}: eerst wat dringt, dan wat bij dit gebied hoort, dan de rest. Elke keer een trede verder, tot 3.
func hint(plek: String) -> Dictionary:
	var h := _welke_hint(plek)
	if h.is_empty(): return {}
	var trede := mini(3, _aantal("hint:" + h["id"]) + 1)
	_zet("hint:" + h["id"], trede)
	var z := zinnen([h["zeg"][trede - 1]])
	if trede == 2 and h.has("hier") and klopt(h["hier"]) and gegevens["vast"].has("hier"): z = zinnen([gegevens["vast"]["hier"][0]])      # je staat er al: dan niet "ga erheen"
	return {"id": h["id"], "trede": trede, "zin": z[0] if not z.is_empty() else {}}

func _welke_hint(plek: String) -> Dictionary:
	var gebied := str(Platen.plek(plek).get("gebied", ""))
	var uit := {}
	var best := 3
	for h: Dictionary in gegevens["hints"]:
		var rang := 0 if h.get("dringend", false) else 1 if str(h.get("gebied", "-")) == gebied else 2
		if rang < best and klopt(h.get("als")):
			best = rang
			uit = h
	return uit

## [{id, tekst, klaar}]
func doelen() -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for d: Dictionary in gegevens["doelen"]:
		if klopt(d.get("als")): uit.append({"id": d["id"], "tekst": Dal.vul(d["tekst"]), "klaar": klopt(d["klaar"])})
	return uit

## [{id, tekst}]; tekst "" = nog niet gevonden.
func sporen() -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for s: Dictionary in gegevens["sporen"]:
		uit.append({"id": s["id"], "tekst": Dal.vul(str(s["tekst"].get(waarde(s["per"]), ""))) if klopt(s.get("als")) else ""})
	return uit

# ------------------------------------------------------------------ een opslag die niet klopt

## Maakt een lopend verhaal weer heel: na een kapotte opslag, of als de aflevering intussen veranderd is. Is het einde dan nog niet te
## halen, dan komen de losse voorwerpen terug, en helpt dat ook niet, dan begint dit verhaal opnieuw; de lintjes blijven.
func herstel() -> void:
	var w: Dictionary = gegevens["wereld"]
	var spelers: Array = gegevens["spelers"].map(func(s: Dictionary) -> String: return s["id"])
	if not Staat.verhaal.get("speler") in spelers: Staat.verhaal["speler"] = spelers[0]
	Staat.verhaal["zaad"] = _zaad()
	for vlag in Staat.vlaggen.keys():
		if not (Staat.vlaggen[vlag] is bool or Staat.vlaggen[vlag] is String or Staat.vlaggen[vlag] is int or Staat.vlaggen[vlag] is float): Staat.vlaggen.erase(vlag)
	_verhuis()
	var vers := loot(_zaad())
	for l: Dictionary in gegevens["lotingen"]:                                            # op volgorde: een loting kijkt naar de vorige
		var vlag: String = "lot:" + l["id"]
		if not klopt(l.get("als")): _zet(vlag, "")
		elif not l["uit"].has(_tekst(vlag)): _zet(vlag, vers[l["id"]] if vers[l["id"]] != "" else l["uit"][_zaad() % l["uit"].size()])
	for v: String in Staat.tas.duplicate():
		if gegevens["voorwerpen"].has(v): continue
		for l: Dictionary in gegevens["verzamel"]: if l["id"] == v: _zet("lint:" + l["plek"])     # het vloog nog toen de pagina dichtging
		Staat.leg_weg(v)
	for l: Dictionary in gegevens["liggen"]:
		if Staat.tas.has(l["voorwerp"]): _zet("ligt:" + l["voorwerp"], "")
	_leg_neer(false)
	if Staat.verhaal.get("spel") is Dictionary and not gegevens.get("spelen", {}).has(Staat.verhaal["spel"].get("id")): Staat.verhaal.erase("spel")
	_zet_ergens()
	if uitspeelbaar(): return
	var schoon := {}
	for vlag: String in Staat.vlaggen:
		if vlag.get_slice(":", 0) in ["lot", "lint", "was"] and vlag.contains(":"): schoon[vlag] = Staat.vlaggen[vlag]
	_leg_neer()
	if uitspeelbaar(): return
	for vlag: String in Staat.vlaggen: if vlag.begins_with("ligt:"): schoon[vlag] = Staat.vlaggen[vlag]
	if not uitspeelbaar(schoon, []): return                                               # dan ligt het niet aan de opslag
	push_warning("Aflevering: deze opslag is niet uit te spelen, het verhaal begint opnieuw")
	Staat.vlaggen = schoon
	for v: String in Staat.tas.duplicate(): Staat.leg_weg(v)
	Staat.verhaal.erase("begonnen")
	Staat.plek = ""

## Dit verhaal had andere plekken toen het kind begon: `wereld.verhuisd` = {"markt": "markt_kamer", ..., "*": waar je anders uitkomt}. Waar het kind was, waar het op de kaart al heen
## mocht, zijn lintjes, wat ergens ligt en een loting die naar iets ouds wijst verhuizen mee; vlaggen en tas blijven zoals ze zijn. Een lintje van een plek die er niet meer is telt
## voor zijn nieuwe plek, of als het daar al gevonden is voor de eerste die nog leeg is: het blijven er evenveel. Een loting: ook een ander woord ("knol": "olifant") mag erin.
func _verhuis() -> void:
	var naar: Dictionary = gegevens["wereld"].get("verhuisd", {})
	if naar.is_empty(): return
	for l: Dictionary in gegevens["lotingen"]:
		var w := _tekst("lot:" + l["id"])
		if not l["uit"].has(w) and naar.has(w) and l["uit"].has(naar[w]): _zet("lot:" + l["id"], naar[w])
	var lint: Array = gegevens["verzamel"].map(func(l: Dictionary) -> String: return l["plek"])
	for vlag: String in Staat.vlaggen.keys():
		var oud := vlag.get_slice(":", 1)
		if vlag.begins_with("ligt:"):
			var plek := _tekst(vlag).get_slice("/", 0)
			if plek != "" and not _doet_mee(plek): Staat.vlaggen.erase(vlag)      # _leg_neer legt het op zijn nieuwe plek
		elif vlag.begins_with("was:") and naar.has(oud) and not _doet_mee(oud):
			if _aan(vlag): _zet("was:" + str(naar[oud]))
			Staat.vlaggen.erase(vlag)
		elif vlag.begins_with("lint:") and not oud in lint and _aan(vlag):
			var leeg := lint.filter(func(p: String) -> bool: return not _aan("lint:" + p))
			var plaats := str(naar.get(oud, ""))
			Staat.vlaggen.erase(vlag)
			if not leeg.is_empty(): _zet("lint:" + (plaats if plaats in leeg else str(leeg[0])))

## Staat het kind op een plek die er niet (meer) is, of thuis terwijl dat nog dicht zit? Dan gaat het verder waar `verhuisd` dat zegt, of bij het begin van het verhaal. Wie nog in het
## allereerste gesprek zat begint daar opnieuw mee: dat speelt nu op een andere plek.
func _zet_ergens() -> void:
	var w: Dictionary = gegevens["wereld"]
	if Staat.plek == "" or _doet_mee(Staat.plek) and not verdwenen(Staat.plek) and (Staat.plek != w.get("thuis", "") or thuis_dicht().is_empty()): return
	var naar: Dictionary = w.get("verhuisd", {})
	if naar.is_empty():
		Staat.plek = w["start"]["plek"]
		Staat.verhaal["staplek"] = w["start"]["staplek"]
	else:
		var heen := str(naar.get(Staat.plek, naar["*"]))
		Staat.plek = "" if not Staat.verhaal.get("begonnen", false) and not verdwenen(Staat.plek) else heen if not verdwenen(heen) else str(naar["*"])
		Staat.verhaal["staplek"] = ""

## Is het einde te halen vanaf hier (of vanaf deze vlaggen en tas)? Speelt het verhaal in gedachten uit, met de functies hierboven, door
## alles te doen wat kan tot er niets meer verandert. Dat is genoeg omdat niets in een verhaal een weg afsluit (toets_puzzels.js).
func uitspeelbaar(vlaggen := Staat.vlaggen, tas: Array = Staat.tas) -> bool:
	_droom = {"vlaggen": vlaggen.duplicate(), "tas": tas.duplicate()}
	var beurt := _beurt.duplicate()
	var voor := -1
	while not is_klaar() and voor != _afdruk():
		voor = _afdruk()
		for plek in _bereikbaar(): _doe_alles(plek)
	var uit := is_klaar()
	_droom = {}
	_beurt = beurt
	return uit

func _afdruk() -> int:
	var alles: Array = _vlaggen().keys().filter(_aan) + _tas()
	alles.sort()
	return hash(alles)

func _bereikbaar() -> Array[String]:
	var uit: Array[String] = [gegevens["wereld"]["start"]["plek"]]
	if _doet_mee(Staat.plek) and not uit.has(Staat.plek): uit.append(Staat.plek)
	var i := 0
	while i < uit.size():
		var plek := uit[i]
		i += 1
		for weg: Array in gegevens["wereld"]["wegen"]:
			var naar: String = weg[1] if weg[0] == plek else weg[0] if weg[1] == plek else ""
			if naar != "" and not uit.has(naar) and _open(plek, naar): uit.append(naar)
	return uit

func _doe_alles(plek: String) -> void:
	for v in voorwerpen(plek): if v["plaat"] != "lint": _geef(v["id"])
	for ding in tikbaar(plek):
		_droom_doe(tik(plek, ding))
		for v: String in _tas().duplicate(): _droom_doe(tik(plek, ding, v))
	for w in _bewoners(plek):
		if w.get("gesprek", "") == "": continue
		_droom_praat(w["gesprek"], begin_knoop(w["gesprek"]))
		for v: String in _tas().duplicate(): _droom_praat(w["gesprek"], begin_knoop(w["gesprek"], v))
	for d: Dictionary in gegevens["wereld"].get("dicht", []):
		if d["van"] == plek and not klopt(d.get("tenzij")): _droom_doe(d["dan"])
	for v: String in _tas().duplicate(): _droom_doe(gegevens["voorwerpen"].get(v, {}).get("doe", []))
	for r in _aankomsten(plek): _droom_doe(r["dan"])

## true = een ander gesprek nam het over.
func _droom_doe(gevolgen: Array, diep := 0) -> bool:
	var rest := voer_uit(gevolgen)
	while not rest.is_empty():
		var g: Array = rest.pop_front()
		if diep > DIEP: return true
		if g[0] == "gesprek":
			_droom_praat(g[1], g[2] if g.size() > 2 else begin_knoop(g[1]), diep + 1)
			return true
		if not g[0] in BREEKT: continue
		if _is_lees(g) and _droom_doe(_erna(g), diep + 1): return true
		rest = voer_uit(rest)
	return false

func _droom_praat(gesprek: String, k: String, diep := 0) -> void:
	var gehad := {}
	for i in DIEP:
		if k == "" or k == "einde" or diep > DIEP: return
		var n := knoop(gesprek, k)
		if _droom_doe(n["dan"], diep): return
		var kaart := _droom_kaart(gesprek, k, gehad)
		if kaart == "" and _knoop(gesprek, k).has("kies"): return
		if kaart == "": k = n["naar"]
		while kaart != "":
			gehad[k + "." + kaart] = true
			var r := kies(gesprek, k, kaart)
			if _droom_doe(r["dan"], diep): return
			if r["naar"] != "":
				k = r["naar"]
				break
			kaart = _droom_kaart(gesprek, k, gehad)
			if kaart == "": return

## Het volgende kaartje: een nieuw, of een grijs dat iets doet of ergens heen gaat; elk hoogstens een keer per gesprek.
func _droom_kaart(gesprek: String, k: String, gehad: Dictionary) -> String:
	for grijs: bool in [false, true]:
		for c: Dictionary in _knoop(gesprek, k).get("kies", []):
			if gehad.has(k + "." + c["id"]) or not klopt(c.get("als")): continue
			var keer := _aantal("vroeg:%s.%s.%s" % [gesprek, k, c["id"]])
			if not grijs and keer == 0: return c["id"]
			if grijs and (not c.get("eens", false) or _leest_nog(c)) and (_doet(c.get("dan", [])) or c.get("naar", "einde") != "einde"): return c["id"]
	return ""
