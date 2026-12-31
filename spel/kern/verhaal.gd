# SPDX-License-Identifier: GPL-3.0-or-later
class_name Verhaal
extends Node
## De regie: leidt een aflevering langs schermen en bladen. Hoofd.begin_verhaal() maakt er een en roept speel(). Wat er kan staat in
## Aflevering; hier staat alleen wie wanneer in beeld komt. Zie tmp/plan/PLAN.md hoofdstuk 3 en 6.
##
## Drie regels houden het vlot en veilig:
##  - Wat een gevolg verandert (vlaggen, tas) staat meteen vast, nog voor de eerste ballon. Weggaan of de pagina sluiten slaat dus
##    alleen tekst over. Uitzondering: wat na een leesding komt, gebeurt pas als het gelezen is.
##  - Een losse zin van het maatje komt in het tekstvak en houdt niets op. Alleen een gesprek vraagt om een tik.
##  - Zinnen sparen zich op (`_rij`) tot er iets anders moet gebeuren: een antwoord en de volgende kaartjes zijn zo een blad.
##
## Formaat 2 (aflevering 2 en verder, MOTOR.md): speelvormen (_speel), de tijd van het jaar, aankomsten, gesprekjes, kleedpraat, foto's voor het plakboek,
## een rustpunt, en het slot met een bladzij (schermen/uit). Daar gaat alles in de volgorde waarin het er staat: wat gezegd is, is eerst gelezen.

## "zet" "geef" "neem" "plek" "gesprek" "kaartje" "lees" "hint" "einde": voor proeven en speler.js.
signal stap(soort: String, wat: String)

const DIRECT := Aflevering.TOESTAND
const BREEKT := Aflevering.BREEKT                       ## hier kan het kind weglopen; wat erna komt wacht daarop
const WIP_NA := 100.0             ## s zonder iets nieuws: het maatje wipt, hij weet wel iets
const LOF_OM_DE := 5              ## na zoveel voorgelezen zinnen zegt het maatje er iets aardigs over
const GRAPJE_MAX := 2.6           ## s: zo lang wacht een tekst hoogstens op het grapje van hetzelfde ding
const DOEK := {"nacht": ["2b2547", 1.1, 1.1], "wit": ["fff9ea", 0.5, 1.2], "donker": ["1d1937", 0.6, 1.1], "dicht": ["1b1020", 0.5, 1.6], "gleuf": ["1b1020", 0.5, 1.6]}      ## de kleur van het doek, en s dicht en open: `ga plek staplek nacht`, `doek wit` ... `doek open`; `donker` = wakker, maar er is niets te zien, op drie lichtjes na; `dicht` = helemaal niets, en jullie slapen door tot het doek opengaat; `gleuf` = er valt een streep licht op je bed
const KIER := preload("res://ui/kier.gdshader")
const KIER_BIJ: Array[String] = ["flapgleuf", "gleuf"]      ## daar komt dat licht door
const KLEURGOLF := 2400           ## ms: een nieuwe kleur loopt over het toneel
const RONDKIJKEN := 3500          ## ms: zo lang schuift een brede plek langs als het verhaal je er brengt
## Hoe het maatje kijkt bij een zin.
const HOUDING := {"blij": "blij", "lacht": "juich", "schrik": "schrik", "sip": "sip", "denkt": "kijk", "neutraal": "praat"}

const Schermregels := preload("res://schermen/spelletjes/regels.gd")

static var nu: Verhaal

var afl: Aflevering
var paneel: Paneel

var _gesprek := ""                 ## "bol.hub", of "" buiten een gesprek
var _kaartjes: Array[String] = []  ## de keuze-id's die er nu liggen
var _met := ""                     ## met wie we praten
var _sprak := ""                   ## wie er het laatst iets zei, op het maatje na: die blijft in beeld als het kind meteen daarna leest (leesding `meteen`)
var _dut := ""                     ## wie midden in het gesprek in slaap viel
var _rij: Array[Dictionary] = []   ## zinnen die nog gezegd moeten worden
var _diep := 0                     ## > 0: de regie is bezig, tikken op de wereld tellen even niet
var _aansluit := -1                ## het beeld waarin het vorige blad dichtging
var _maatje := ""                  ## de figuur die meeloopt
var _beelden := {}                 ## hoe de dingen er nu bij staan
var _hier: Array = []              ## wie er op deze plek staan. Wie waar woont verandert pas bij een volgende plek: niemand verdwijnt onder je neus. Welk gesprek hij voert wel
var _noten := 0                    ## voorgelezen woorden sinds het molentje draaide
var _gelezen := 0
var _tikte := false                ## er is getikt omdat het oor nog sliep
var _stil_s := 0.0
var _voor_s := 0.0                 ## zo lang speelt de regie al iets voor zonder dat er een blad open ligt
var _pijlen_weg := false            ## de pijlen zijn weg zolang het verhaal iets voorspeelt, ook als er dan iemand praat
var _pijl_wereld: Node
var _lied := false                 ## het windlied: de wereld waait mee met hoe hard het kind leest
var _begon_ms := 0                 ## toen het oor het eerste woord van deze zin hoorde; nadenken telt niet mee als lezen
var _boekblad := "watnu"           ## waar het boekje opengaat: bij wat er het laatst bij kwam
var _tekst_nr := 0
var _tik_nr := 0                   ## elke tik krijgt een nummer: wie nog op een grapje wacht en een ander nummer ziet, houdt op
var _gestart := false
var _tijd := {}                    ## jaar, weer, licht, kleur en wind zoals ze er nu bij staan
var _dracht := {}                  ## wat de bewoners hier van de gegevens op hebben
var _kleed := ""                   ## net gekregen kleding: het plaatje komt bij de volgende zin, en daarna de knop van de kast
var _golft := false                ## er loopt net een nieuwe kleur over het toneel
var _kaart_was := ""                ## de kleur van voor die golf: de kaart laat hem de eerste keer ook nog over het dal lopen
var _speelt := false               ## er loopt een speelvorm
var _bios := false                 ## een groot moment (gesprek met `bios`): geen tas en geen knoppen, alleen het toneel
var _spaar: Array[String] = []     ## dingen die het verhaal zo pas laat veranderen (de kikker springt eerst in de emmer): die blijven tot dan zoals ze waren
const SPEELT_VOOR: Array[String] = ["emmer", "vloei", "stijgt", "onthul", "drijft", "landt", "valt"]
var _los := {}                     ## er wordt maar een spel uit dit verhaal gespeeld (speel_los)
var _liep_weg := false             ## uit dat spel, met het kruisje
var _terug := false                ## net weggegaan uit een spelletje: het gesprek gaat verder met dezelfde kaartjes

func _enter_tree() -> void:
	nu = self

func _exit_tree() -> void:
	if _doek != null and is_instance_valid(_doek): _doek.get_parent().queue_free()
	if nu != self: return                                   # er loopt al een ander verhaal
	nu = null
	LeesRonde.vast = {}
	Stijl.niveau = "E4"
	PratendPortret.figuren = {}
	Geluid.stemmap = "res://stemmen/"
	Geluid.muziek("vanzelf")

# ------------------------------------------------------------------ beginnen en verdergaan

func speel() -> void:
	var id := str(Staat.verhaal.get("aflevering", ""))
	if id == "": id = Hoofd.verhaal_nu()
	afl = Aflevering.laad(id)
	if afl == null:
		_naar_titel()
		return
	_zet_klaar()
	LeesRonde.gezegd = {}
	Oor.probeer()                                           # deed het oor of de microfoon het eerst niet: nu misschien wel
	var gevraagd := Oor.moet_vragen()
	if gevraagd and not (await Hoofd.nu.vraag("luister")).has("hoort"):
		_naar_titel()
		return
	if _oud(): Platen.zet_jaar("")                          # daar is het altijd zomer; in een latere aflevering zegt `tijd` het
	# Nieuw is een verhaal zonder speler: de titel mag alvast een aflevering kiezen met Staat.verhaal = {"aflevering": id}.
	if str(Staat.verhaal.get("speler", "")) == "":
		var dier := str(Staat.boek.get("speler", ""))           # je dier blijft je dier; een ander kies je op het blad met de verhalen
		var bekend: bool = not _oud() and afl.gegevens["spelers"].any(func(s: Dictionary) -> bool: return s["id"] == dier)
		if not bekend:
			dier = str((await Hoofd.nu.vraag("kiesdier", {"spelers": afl.gegevens["spelers"], "stil": gevraagd, "blijft": _oud()})).get("speler", ""))
			if dier == "":
				_naar_titel()
				return
		afl.begin(dier, Hoofd.zaad())
	if not _oud(): Kleren.alvast(str(Staat.verhaal["speler"]))
	if not bool(Staat.verhaal.get("begonnen", false)) and not bool(Staat.verhaal.get("intro", false)) and Hoofd.bestaat("intro"):
		if not (await _vorige() if afl.vooraf()["scherm"] == "vorige" else await _intro()):
			_naar_titel()                                   # het kind liep weg van de naam, of van het wachtblad erover: dan begint het nog niet
			return
	var start: Dictionary = afl.gegevens["wereld"]["start"]
	if _is_uit():                                           # de pagina ging dicht tussen het feest en het slotbeeld
		await _einde()
		return
	if str(Staat.verhaal.get("terug", "")) != "":           # de pagina ging dicht bij een kort beeld van een andere plek
		Staat.plek = str(Staat.verhaal["terug"])
		_onthoud("staplek", "speler")
		_onthoud("terug", "")
	var dicht := not bool(Staat.verhaal.get("begonnen", false)) and start.has("doek")
	if dicht: await _donker(1.0, str(start["doek"]))        # het verhaal begint in het donker: waar je bent zie je pas als het doek open gaat
	if Staat.plek == "" or not Platen.plekken().has(Staat.plek): await naar(str(start["plek"]), str(start["staplek"]))
	else: await naar(Staat.plek, str(Staat.verhaal.get("staplek", "")))
	if not bool(Staat.verhaal.get("begonnen", false)):      # ook als het kind halverwege het begin de pagina sloot
		_diep += 1
		if not dicht: await _wacht(1300)                    # eerst even zien waar je bent
		_diep -= 1
		await doe(start.get("dan", []))
		_onthoud("begonnen", true)
		await _kom_aan()
		_stil_s = WIP_NA - 12.0                             # het kind is nu vrij: het maatje laat gauw zien dat hij helpen kan
	elif str(Staat.verhaal.get("rust", "")) != "": await _na_rust()
	elif afl.is_klaar():                                    # het verhaal is uit: het kind mag gewoon rondlopen
		var h := _hint()
		if not h.is_empty(): _zeg_los(h[0])
		if not _oud(): Staat.zet("keer:" + Staat.plek, int(Staat.waarde("keer:" + Staat.plek, 0)) + 1)      # ook dit was een bezoek: de volgende keer staat er een ander op je stoep
	else:
		_zeg_vast("welkomterug")
		await _kom_aan()

## Alleen een spel uit dit verhaal, vanaf het blad Spelletjes: {"verhaal", "spel", "plek", "staplek", "vlaggen", "lot"} (schermen/spelletjes/regels.gd). Het verhaal
## draait met een geleende stand (Staat.leen), dus van wat het kind echt aan het spelen was verandert niets. Klaar als het kind er genoeg van heeft.
func speel_los(s: Dictionary) -> void:
	_los = s
	while true:
		Staat.leen()
		afl = Aflevering.laad(s["verhaal"])
		if afl == null: return
		_zet_klaar()
		for id: String in s.get("anders", {}): (afl.gegevens["spelen"][id]["in"] as Dictionary).merge(s["anders"][id], true)
		var was := Aflevering.dwing
		var lot: Dictionary = s.get("lot", {}).duplicate()
		for naam: String in s.get("rij", {}): lot[naam] = s["rij"][naam][Oefening.keer(s["id"]) % s["rij"][naam].size()]
		Aflevering.dwing = was.merged(lot, true)
		afl.begin(Schermregels.dier(), Hoofd.zaad())
		Aflevering.dwing = was
		for v: String in s.get("vlaggen", []): Staat.zet(v)
		Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true, "opnieuw": true}, true)      # opnieuw: wat er blijft in het dal gaat naar het klad
		Kleren.alvast(str(Staat.verhaal["speler"]))
		LeesRonde.gezegd = {}
		_diep += 1                                          # het kind loopt hier niet rond
		await naar(str(s["plek"]), str(s.get("staplek", "speler")))
		_liep_weg = false
		var las := Oefening.gelezen_vandaag()
		var spel := str(s["spel"]).format(lot)
		await doe([["speel", spel]])
		var vrij := bool(afl.spel(spel)["vrij"])          # dat gaat door tot het kind stopt: met Klaar of met het kruisje, dat maakt niet uit
		if (vrij or not _liep_weg) and Oefening.gelezen_vandaag() != las: await Oefening.beloon(s["id"])      # wie meteen stopt speelde nog niet
		if _liep_weg or vrij: return
		var u: Dictionary = await Hoofd.nu.vraag("gesprek", {"zeg": Schermregels.UIT, "kies": Schermregels.NOG_EENS, "licht": true})
		_diep -= 1
		if int(u.get("keuze", -1)) != 0: return

## Loopt er een aflevering van de eerste soort? Die speelt precies zoals hij was.
func _oud() -> bool:
	return afl.formaat() == 1

## Het filmpje, en dan leest het kind de naam van het verhaal voor: daarmee begint het. Pas daarna is het onthouden; wie eerder weggaat ziet
## de film nog eens. false = het kind liep weg.
func _intro() -> bool:
	var g := {"speler": "", "titel": str(afl.gegevens["titel"]) + "!", "gezien": bool(Staat.instelling("film_gezien", false)),
		"wacht_op_oor": not Oor.liever_tikken() and Oor.nu in ["uit", "laadt"]}
	for s: Dictionary in afl.gegevens["spelers"]: if s["id"] == Staat.verhaal.get("speler", ""): g["speler"] = s["plaat"]
	var film: Scherm = await Hoofd.nu.ga("intro", g)
	var uit: Dictionary = film.get("uitkomst")              # hij kan al klaar zijn voor de overgang om is
	if uit.is_empty(): uit = await film.klaar
	Staat.stel_in("film_gezien", true)
	return await _lees_titel(g, uit)

## Een latere aflevering begint met de bladzij van de vorige, wat het maatje erover zegt, en dan de naam. Moest er iets opgehaald worden, dan kreeg het
## kind die bladzij toen al te zien.
func _vorige() -> bool:
	var gezien := Hoofd.nu.al_gezien == afl.id
	Hoofd.nu.al_gezien = ""
	if not gezien or Hoofd.nu.naam != "vorige":
		var s: Scherm = await Hoofd.nu.ga("vorige", {"aflevering": afl.id, "stil": gezien})
		if not bool(s.get("af")): await s.klaar
	var z: Array = afl.vooraf()["zinnen"]
	if not z.is_empty(): await _blad("gesprek", {"zeg": z, "licht": true})
	if Hoofd.nu.naam == "vorige": Hoofd.nu.scherm.call("nu")
	var titel := Dal.vul(str(afl.gegevens["titel"]))
	return await _lees_titel({"titel": titel + ("" if titel.right(1) in ["?", "!", "."] else "!")}, {})

func _lees_titel(g: Dictionary, uit: Dictionary) -> bool:
	var u := await _blad("lezen", {"zinnen": [g["titel"]], "ids": ["%s_titel" % afl.id.replace("aflevering", "a")], "kop": "t_kop", "licht": true,
		"geduld": bool(uit.get("geduld", true))})
	if u.get("weg", false) and not Oor.tikken_mag: return false
	_tel(str(u.get("hoe", "")), g["titel"])
	_onthoud("intro", true)
	return true

## Wat andere onderdelen van deze aflevering moeten weten.
func _zet_klaar() -> void:
	PratendPortret.figuren = afl.gegevens["figuren"]
	LeesRonde.vast = afl.gegevens["vast"]
	Stijl.niveau = afl.niveau()
	Geluid.stemmap = "res://verhaal/%s/stemmen/" % afl.id
	Pakket.zorg(["woorden-aflevering1"], Callable(), true)      # de losse woorden, na de start. Een latere aflevering heeft haar nieuwe woorden in haar eigen pakket
	Stemmen.haal()
	Platen.leg_erbij()
	var bij := afl.erbij()
	for plek: String in bij: for stuk: Dictionary in bij[plek]: Platen.leg_erbij(plek, stuk)
	Platen.zet_mee(afl.pijlen())
	for f: String in afl.gegevens["figuren"]: if afl.gegevens["figuren"][f].get("volgt", false): _maatje = f
	if _gestart: return
	_gestart = true
	Hoofd.nu.opgebouwd.connect(_op_opgebouwd)
	Staat.tas_veranderd.connect(_op_tas)
	Oor.toestand.connect(_op_oor)
	Oor.tussenstand.connect(func(s: Dictionary) -> void:
		if _begon_ms == 0 and s["zinnen"].any(func(z: Dictionary) -> bool: return z["aantal"] > 0): _begon_ms = Time.get_ticks_msec()
		if _lied and _wereld() != null and _wereld().has_method("waai"): _wereld().call("waai", clampf(float(s["sterkte"]) * 2.0, 0.0, 1.0)))

func _onthoud(naam: String, w: Variant) -> void:
	var v := Staat.verhaal.duplicate()
	v[naam] = w
	Staat.verhaal = v                                       # alleen een toewijzing bewaart

func _naar_titel() -> void:
	Staat.geef_terug()
	Hoofd.nu.ga("titel")
	Hoofd.nu.stop_verhaal()

# ------------------------------------------------------------------ een plek

var _kom_later := false                                     ## `ga plek staplek meteen`: de aankomst komt als het gesprek uit is
var _even := false                                          ## `ga vliegers bed even`: een kort beeld van een andere plek. Wie dan weggaat of herlaadt staat weer waar hij was
var _straks := false                                        ## `ga markt speler straks`: jullie komen er zo pas aan, op de slee (stap `zit`)
func naar(plek: String, staplek := "", van := "") -> void:
	if not Platen.plekken().has(plek):
		_zeg_vast("dicht")
		return
	if _even and str(Staat.verhaal.get("terug", "")) == "": _onthoud("terug", Staat.plek)
	elif not _even and str(Staat.verhaal.get("terug", "")) != "": _onthoud("terug", "")
	_even = false
	Staat.plek = plek
	Staat.zet("was:" + plek)
	Stemmen.haal()
	_onthoud("staplek", staplek)
	var g := {"plek": plek, "dieren": afl.dieren(plek), "voorwerpen": afl.voorwerpen(plek) if _los.is_empty() else [], "toestanden": afl.toestanden(plek),
		"tikbaar": afl.tikbaar(plek), "namen": afl.namen(plek), "dicht": afl.dicht(plek), "geen_pijl": afl.geen_pijl(plek), "maatje": _plaat_van(_maatje),
		"avond": afl.is_avond(), "ongelezen": _ongelezen(plek)}
	for s: Dictionary in afl.gegevens["spelers"]:
		if s["id"] == Staat.verhaal.get("speler", ""): g["speler"] = s["plaat"]
	_tijd = afl.tijd(plek)
	_dracht = afl.dracht(plek)
	if not _oud(): g.merge({"tijd": _tijd, "dracht": _dracht, "gesprekje": afl.gesprekje(plek), "zinnen": afl.grapjes(plek)})
	if staplek != "": g["staplek"] = staplek
	if van != "": g["van"] = van
	if _straks: g["straks"] = true
	if not bool(Staat.verhaal.get("begonnen", false)): g["wakker_worden"] = true
	if _bios and _doek == null: g["vloeit"] = true          # midden in een groot moment: de ene plek vloeit over in de andere
	if _doek != null and is_instance_valid(_doek) and _doek.get_meta("hoe", "") == "dicht": g["slaapt_door"] = true
	_straks = false
	_beelden = g["toestanden"].duplicate(true)
	_hier = g["dieren"]
	_nieuws("plek", plek)
	if _oud(): Geluid.muziek("feest" if g["dieren"].size() > 2 else "vanzelf")         # zoveel dieren bij elkaar: dat is het feest
	await Hoofd.nu.ga("wereld", g)

## Na de eerste stappen op een plek: wat het verhaal daar laat gebeuren.
func _kom_aan() -> void:
	if not _los.is_empty(): return
	var a := afl.aankomst(Staat.plek)
	if a.is_empty(): return
	var g := _gesprek                                       # we kunnen hier midden in een gesprek zijn: `ga`
	if g == "" and _diep == 0 and a.size() == 1 and a[0][0] == "grapje":      # een ding roept iets: daar hoeft het kind niet op te wachten, tikken en weglopen mag gewoon
		var hier := _wereld()
		await _wacht(700)
		if hier != null and is_instance_valid(hier) and hier == _wereld() and _vrij(): hier.call("speel_grapje", str(a[0][1]).get_file(), true)
		return
	_diep += 1
	if _doek == null: await _wacht(700)                     # achter een dicht doek is er niets te zien
	_diep -= 1
	if _wereld() != null: await doe(a)
	_gesprek = g

## Naar een andere plek omdat het kind dat wil.
func _reis(plek: String, van := "") -> void:
	await naar(plek, "", van)
	await _kom_aan()

## De borden en briefjes op deze plek die het kind nog niet las: die glinsteren.
func _ongelezen(plek: String) -> Array[String]:
	var uit: Array[String] = []
	for ding in afl.tikbaar(plek):
		for g: Array in afl.tik(plek, ding): if g[0] == "lees" and not Staat.heeft("las:" + str(g[1])): uit.append(ding)
	return uit

func _plaat_van(figuur: String) -> String:
	return str(afl.gegevens["figuren"].get(figuur, {}).get("plaat", ""))

func _wereld() -> Scherm:
	return Hoofd.nu.scherm if Hoofd.nu.naam == "wereld" or Hoofd.nu.scherm != null and Hoofd.nu.scherm.has_signal("dier_getikt") else null

## Er hangt een nieuwe wereld: zet het paneel erop en luister.
func _op_opgebouwd(s: Scherm) -> void:
	if nu != self or not s.has_signal("dier_getikt"): return      # een vorig verhaal dat nog niet weg is hangt er geen tweede paneel op
	paneel = Paneel.new()
	s.call("hang_op", paneel)
	paneel.leg_neer()
	paneel.voorwerp.connect(func(id: String) -> void: s.call("kies_voorwerp", id))
	paneel.kijk.connect(_op_kijk)
	paneel.hint.connect(_op_hint)
	paneel.kaart.connect(_op_kaart)
	paneel.boekje.connect(_op_boekje)
	paneel.menu.connect(func() -> void: if not Hoofd.nu._wisselt: _naar_titel())
	paneel.oor.connect(_op_lampje)
	paneel.vast.connect(func(soort: String) -> void:
		_tik_nr += 1
		if _diep == 0: _zeg_vast(soort))
	s.connect("getikt", _op_ding)
	s.connect("dier_getikt", _op_dier)
	s.connect("gebruikt", _op_gebruikt)
	s.connect("gepakt", _op_gepakt)
	s.connect("uitgang", _op_uitgang)
	s.connect("gesprekje_getikt", _op_gesprekje)
	paneel.kast.connect(func(drager: String, soort: String) -> void: if _diep == 0: await _open_kast({"drager": drager, "soort": soort}))
	if not _oud():
		paneel.verberg(afl.op())
		paneel.rammel(afl.rammelt())
	if _bios: _zet_bios(true, true)

## Een groot moment begint of is voorbij: de tas en de knoppen gaan weg of komen terug.
func _zet_bios(ja: bool, meteen := false) -> void:
	_bios = ja
	if paneel != null and is_instance_valid(paneel) and not _speelt: paneel.zet_weg(ja, meteen)
	if _wereld() != null and _wereld().has_method("bios"): _wereld().call("bios", ja, meteen)

## Zet wat er veranderd is in beeld. true = er was iets te zien.
func _ververs() -> bool:
	var w := _wereld()
	if w == null: return false
	var plek := Staat.plek
	var anders := false
	var t := afl.toestanden(plek)
	for ding: String in t:
		if ding in _spaar:
			if _beelden.has(ding): t[ding] = _beelden[ding]
			else: t.erase(ding)
			continue
		if _beelden.get(ding) == t[ding]: continue
		w.call("zet_beeld", ding, str(t[ding].get("beeld", "")), bool(t[ding].get("lus", false)))
		anders = true
	for ding: String in _beelden: if not t.has(ding):          # geen enkele regel klopt meer: weer zoals het gewoon staat
		if ding in _spaar:                                  # ... maar het verhaal laat het zo pas zien: de kap ligt er pas als hij gevallen is
			t[ding] = _beelden[ding]
			continue
		w.call("zet_gewoon", ding)
		anders = true
	_beelden = t.duplicate(true)
	var g: Dictionary = w.get("gegevens")                   # de wereld leest deze lijsten bij elke tik
	g["tikbaar"] = afl.tikbaar(plek)
	g["dicht"] = afl.dicht(plek)
	g["geen_pijl"] = afl.geen_pijl(plek)
	g["ongelezen"] = _ongelezen(plek)
	for d: Dictionary in afl.dieren(plek):                  # het wolkje van wie uitgepraat is gaat weg
		var n: Node2D = w.call("dier", d["id"])
		if n != null and n.get("wacht_op_je") != d["wacht"]: n.call("zet_wolk", d["wacht"])
		for h: Dictionary in _hier: if h["id"] == d["id"]: h["gesprek"] = d["gesprek"]      # hij staat er nog, maar het verhaal is verder: bij een tik voert hij het gesprek van nu (de lamp in het hol wordt Stoer)
		for h: Dictionary in _hier: if n != null and h["id"] == d["id"] and h.get("houding", "") != d.get("houding", ""):      # wie maar doorging zit nu stil
			h["houding"] = d.get("houding", "")
			n.set("houding", h["houding"])
		if n != null and n.call("slaapt") and not d.has("slaapt"):          # wakker
			n.call("zet_droom", "")
			n.set("houding", str(d.get("houding", "")))
	if not _oud(): anders = _ververs_dal(w, plek) or anders
	return anders

## Hetzelfde voor wat een latere aflevering erbij heeft: het jaargetijde en het licht, wat iemand op heeft, het wolkje van een gesprekje, wat er rammelt.
func _ververs_dal(w: Scherm, plek: String) -> bool:
	var t := afl.tijd(plek)
	var anders := t != _tijd
	if anders:
		var golf: bool = t["kleur"] != _tijd["kleur"] and t["jaar"] == _tijd["jaar"] and t["licht"] == _tijd["licht"]
		w.call("zet_tijd", t, "golf" if golf else "zacht")
		_golft = golf
		if golf: _kaart_was = str(_tijd["kleur"])
	_tijd = t
	var dr := afl.dracht(plek)
	for h: Dictionary in _hier:                              # wie hier al niet meer woont maar nog op het toneel staat houdt op wat hij op heeft: de hoed van Stoer, de kroon
		if not dr.has(h["id"]) and w.call("dier", _id(str(h["id"]))) != null and afl.heeft_op(str(h["id"]), plek) != "": dr[h["id"]] = afl.heeft_op(str(h["id"]), plek)
	for f: String in dr.keys() + _dracht.keys():
		if "dracht:" + f in _spaar:
			dr[f] = _dracht.get(f, "")
			continue
		if dr.get(f, "") != _dracht.get(f, ""): w.call("draag", f, dr.get(f, ""))
	_dracht = dr
	w.get("gegevens")["dracht"] = dr                         # wie zo pas aan komt lopen heeft het ook op (de koning zijn kroon)
	w.get("gegevens")["zinnen"] = afl.grapjes(plek)
	var g := afl.gesprekje(plek)
	if g.get("id", "") != w.get("gegevens").get("gesprekje", {}).get("id", ""):
		w.get("gegevens")["gesprekje"] = g
		w.call("zet_gesprekje", g)
	if paneel != null and is_instance_valid(paneel):
		paneel.verberg(afl.op())
		paneel.rammel(afl.rammelt())
	return anders

# ------------------------------------------------------------------ gevolgen

## Voert een lijst gevolgen uit, opent bladen, ververst toestanden, bewaakt `einde`.
func doe(gevolgen: Array) -> void:
	_diep += 1
	if await _voer(gevolgen): await _spreek()
	_rij.clear()
	await _klaar_met()

## false = het kind ging weg, of een ander gesprek nam het over: wat hierna kwam vervalt.
func _voer(gevolgen: Array) -> bool:
	gevolgen = afl.plat(gevolgen)
	for g: Array in gevolgen:                               # "loopt het kind weg, begin dan weer bij deze knoop": dat moet vaststaan voor het zover is
		if g[0] == "zet" and str(g[1]).begins_with("half:") and g.size() > 2 and str(g[2]) == _gesprek.get_slice(".", 1): _direct(g)
	for i in gevolgen.size():
		var g: Array = gevolgen[i]
		if i == 0 or gevolgen[i - 1][0] in BREEKT:
			for j in range(i, gevolgen.size()):
				if gevolgen[j][0] in BREEKT: break
				if gevolgen[j][0] in DIRECT: _direct(gevolgen[j])
				elif gevolgen[j][0] == "toon" and gevolgen[j][2].any(func(q: Dictionary) -> bool: return SPEELT_VOOR.any(func(k: String) -> bool: return q.has(k))):
					_spaar.append(str(gevolgen[j][1]).get_file())
					for q: Dictionary in gevolgen[j][2]: if q.has("valt"): _spaar.append("dracht:" + str(q["valt"]))      # wat er straks van hem af valt heeft hij tot dan nog op
			var lied: bool = _oud() and i > 0 and gevolgen[i - 1][0] == "lees" and afl.leesding(str(gevolgen[i - 1][1])).get("soort", "") == "lied"
			if _ververs() and _rij.is_empty() and Hoofd.nu.blad() == null:       # eerst zien, dan pas praten
				if not _golft: Geluid.speel("gelukt")
				if lied: await _wind_op()
				else: await _wacht(KLEURGOLF if _golft else 700)
			_golft = false
		if not _oud() and not g[0] in DIRECT and not g[0] in ["zeg", "kijk", "hint"] and not await _spreek(g[0] in BREEKT or g[0] == "blad"): return false       # wat er gezegd is gaat voor
		match str(g[0]):
			"zeg": _rij.append_array(_zinnen(g.slice(1)))
			"kijk":
				if _gesprek != "": _rij.append_array(_zinnen(g.slice(1)))
				else: for z in _zinnen(g.slice(1)): _zeg_los(z)
			"waai":
				wind(float(g[1]) if g.size() > 1 else 1.0)
				await _duik(900 + int(900.0 * (float(g[1]) if g.size() > 1 else 1.0)))
			"beeld" when str(g[1]) == "vlokjes": _doe_los(g)
			"beeld" when str(g[1]).begins_with("prent_"): if _wereld() != null: await Prent.toon(str(g[1]), _wereld())
			"beeld": await _toon_beeld(str(g[1]))
			"gesprek":
				if not await _spreek(): return false
				var binnen := _gesprek != ""
				await praat(str(g[1]), str(g[2]) if g.size() > 2 else "")
				if binnen: return false
			"lees":
				if not await _spreek() or not await _lees(str(g[1])): return false
			"ga":
				if not await _spreek(): return false
				var nacht: bool = g.size() > 3 and g[3] == "nacht"
				_straks = g.size() > 3 and g[3] in ["straks", "meteen", "even"]      # `meteen`: en er wordt niet eerst rondgekeken; `even`: jullie zijn daar niet, je ziet alleen die plek
				_even = g.size() > 3 and g[3] == "even"
				if nacht: await _donker(1.0)
				await naar(str(g[1]), str(g[2]) if g.size() > 2 else "")
				if nacht: await _donker(0.0)
				if g.size() > 3 and g[3] == "meteen":              # wat er bij aankomst gezegd wordt komt als jullie er echt zijn
					_kom_later = true
					if _met != "": _let_op(_met)
					continue
				if _doek == null and str(Staat.verhaal.get("terug", "")) == "": await _kijk_rond()
				elif _doek == null: await _wacht(500)
				await _kom_aan()
				if _met != "": _let_op(_met)
			"doek" when str(g[1]) in ["bios", "tas"]: _zet_bios(g[1] == "bios")      # midden in een gesprek: de tas even weg voor een groot moment, en weer terug
			"doek": await _donker(0.0 if g[1] == "open" else 1.0, str(g[1]))
			"hint": _rij.append_array(_hint())
			"geluid": Geluid.speel(str(g[1]))
			"grapje":
				if not await _spreek(): return false
				if _wereld() != null: await _wereld().call("speel_grapje", str(g[1]).get_file())
			"wacht":
				if not await _spreek(): return false
				await _wacht(float(g[1]))
			"speel": if not await _spreek(true) or not await _speel(str(g[1])): return false
			"rust": if not await _rustpunt(gevolgen.slice(i + 1)): return false
			"foto": await _foto(int(g[1]), str(g[2]) if g.size() > 2 else "")
			"blad": await _open(str(g[1]), g[2] if g.size() > 2 else {})
			"muziek": Geluid.muziek(str(g[1]))
			"toon" when not g[2].is_empty() and g[2][0].has("mee"): _doe_los(g)      # beweegt mee met wat erna komt: de loc en zijn wagon
			"toon":
				if _wereld() != null: await _wereld().call("toon", str(g[1]), g[2])
				_spaar.erase(str(g[1]).get_file())
				for q: Dictionary in g[2]: if q.has("valt"): _spaar.erase("dracht:" + str(q["valt"]))
			"opdracht": if _wereld() != null: await _wereld().call("opdracht", str(g[1]), str(g[2]))
			"loop" when str(g[1]) == "*": if _wereld() != null: await _wereld().call("loop_allen", str(g[2]))
			"loop":
				if _wereld() != null:
					if g.size() > 3 and _wereld().call("dier", _id(str(g[1]))) == null:      # hij woont hier net, maar het kind zag hem nog niet: hij komt van die staplek
						for d: Dictionary in afl.dieren(Staat.plek): if d["id"] == g[1]: _wereld().call("zet_dier", d.merged({"staplek": str(g[3]), "wacht": false}, true))
					if not _hier.any(func(h: Dictionary) -> bool: return h["id"] == g[1]):      # hij woont hier sinds net: vanaf nu kun je hem aantikken
						_hier = _hier + afl.dieren(Staat.plek).filter(func(d: Dictionary) -> bool: return d["id"] == g[1])
					await _wereld().call("loop", _id(str(g[1])), g[2] if g[2] is String else Vector2(g[2][0], g[2][1]))
			"doe", "draag", "weer", "licht", "wijsje":
				_doe_los(g)
				await _duik({"doe": mini(1200, int(g[3]) if g.size() > 3 else 900), "wijsje": 1900}.get(g[0], 500))
			_: if not g[0] in DIRECT: push_error("Verhaal: onbekend gevolg %s" % [g])
	return true

## In de wereld heet het maatje "maatje".
func _id(figuur: String) -> String:
	return "maatje" if figuur == _maatje else figuur

## Wat gebeurt zonder dat iemand erop wacht: een houding, een hoed, het weer, het wijsje. Ook na een regel (per_regel) en na elke kindzin (na_lezen).
func _doe_los(g: Array) -> void:
	var w := _wereld()
	if g[0] == "toon": _spaar.erase(str(g[1]).get_file())
	if g[0] == "geluid": Geluid.speel(str(g[1]))
	if g[0] == "beeld" and g[1] == "vlokjes": Voorbij.vlokjes(_steen_in_tas())
	if w == null: return
	match str(g[0]):
		"waai": wind(float(g[1]) if g.size() > 1 else 1.0)
		"toon": w.call("toon", str(g[1]), g[2])
		"weer": w.call("zet_weer", str(g[1]), float(g[2]) if g.size() > 2 else 4.0)
		"licht": w.call("zet_licht", str(g[1]))
		"draag":
			if g.size() > 3: afl.houdt(str(g[1]), str(g[2]), str(g[3]))
			w.call("draag", str(g[1]), str(g[2]))
			_dracht = afl.dracht(Staat.plek)
		"doe":
			var n: Node2D = w.call("dier", _id(str(g[1])))
			if n != null and g.size() > 4: n.call("kijk_naar", (w.call("vlak_van", str(g[4]).get_file()) as Rect2).get_center(), true)      # naar een ding op deze plek
			if n != null: n.call("doe", str(g[2]), int(g[3]) if g.size() > 3 else 900)
		"wijsje":
			var noten := Dal.waarde("wijsje")
			Geluid.eigen(noten, str(g[1]))
			var b := RoepBeeld.new()
			w.get("_toneel").add_child(b)
			b.wijsje(noten, str(g[1]), w)

## Het woord dat zijn rijm nog zoekt: daar sneeuwt het uit.
func _steen_in_tas() -> String:
	for v: String in Staat.tas: if v.begins_with("steen_"): return str(afl.gegevens["voorwerpen"].get(v, {}).get("plaat", v))
	return "steen_buiten"

## Een regel van een leesblad is uit (leesding.gd meldt het).
func regel_af(gevolgen: Array) -> void:
	for g: Array in gevolgen: _doe_los(g)

func _na_lezen() -> void:
	if not _oud(): for g: Array in afl.na_lezen(Staat.plek): _doe_los(g)

# ------------------------------------------------------------------ speelvormen, foto's, een rustpunt en de nacht (formaat 2)

## Een speelvorm (kern/speelvorm.gd). Pas als hij uit is telt zijn uitkomst; wat het kind al deed wordt bewaard. false = weggegaan.
func _speel(id: String) -> bool:
	var d := afl.spel(id)
	var los := Oefening.is_spelletje(d.get("vorm", ""))     # ook los te spelen: dan zegt los.json wat het verhaal niet zegt
	if los: _terug = true
	if not d.is_empty() and not await Oefening.haal(d["vorm"], d["in"]): return false      # zijn code zit in een pakket (Pakket.van_vorm); bij het begin van het verhaal is dat al gehaald
	if d.is_empty() or not Hoofd.bestaat(d["vorm"]):
		push_error("Verhaal: speelvorm %s is er niet" % id)
		return false
	var was: Dictionary = Staat.verhaal["spel"] if Staat.verhaal.get("spel") is Dictionary and Staat.verhaal["spel"].get("id") == id else {}
	if los:
		d["hints"] = d["hints"] if not d["hints"].is_empty() else Oefening.hints(d["vorm"], d["in"])
		d["in"] = Oefening.invoer(d["vorm"], d["in"] if d["vrij"] else d["in"].merged({"zaad": Staat.verhaal.get("zaad", 0)}))
		PratendPortret.figuren = PratendPortret.figuren.merged(Oefening.GASTEN)
	var w := _wereld()
	var g := {"id": id, "in": d["in"], "stand": was.get("stand", {}), "hint": int(was.get("hint", 0)), "hints": d["hints"], "vrij": d["vrij"], "wereld": w,
		"speler": Staat.verhaal.get("speler", "hond") + "@speler", "maatje": _plaat_van(_maatje)}
	_nieuws("speel", id)
	_let_op("")
	if paneel != null and is_instance_valid(paneel):
		paneel.zet_tekst("")
		paneel.hide()
	_speelt = true
	var b := Hoofd.nu.leg_op(d["vorm"], g) as Speelvorm
	if not d["vrij"]: b.bewaar.connect(func(st: Dictionary) -> void: _onthoud("spel", {"id": id, "stand": st, "hint": b.hint_nr}))
	if b.dekt and w != null:                                # het toneel eronder is weg en staat stil
		w.hide()
		w.process_mode = Node.PROCESS_MODE_DISABLED
	var u: Dictionary = await Hoofd.nu.uitkomst(b)
	_speelt = false
	if u.get("donker", false): _doek = _vlak(Color("2b2547"))               # het was al nacht: de plek eronder komt niet nog even terug
	if w != null and is_instance_valid(w):
		w.show()
		w.process_mode = Node.PROCESS_MODE_INHERIT
		w.call("zet_woordwolkjes")
	if paneel != null and is_instance_valid(paneel) and not _bios: paneel.show()
	Oefening.tel(u.get("gevonden", []))
	for f: String in u.get("draagt", {}): afl.houdt(f, u["draagt"][f], d["draagt"])
	if u.get("weg", false):
		_liep_weg = true
		return bool(d["vrij"])
	_terug = false
	if los:
		var stuk := await Oefening.uit(d["vorm"], d["in"])
		if stuk != "": _kleed = stuk                         # daarna staat de knop van de kast er even
	if d["vrij"]: return true
	var over := Staat.verhaal.duplicate()
	over.erase("spel")
	Staat.verhaal = over
	return await _voer(afl.spel_uit(id, str(u.get("uit", "")), u.get("dal", {})))

## `lucht`: de lucht staat erop, met het sterrenbeeld. Komt de zon al op, dan is het voor de foto nog even avond (in de nacht zie je de toren en het doek bijna niet). Achter een dicht doek is er geen flits.
## `wat`: "lucht", of plek/ding waar het om gaat: dat staat er dan helemaal op.
func _foto(nr: int, wat: String) -> void:
	if _wereld() == null: return
	_let_op("")
	var flits := _vlak(Color.WHITE if not Hoofd.rust else Color.TRANSPARENT, false)
	var w := _wereld()
	var gloed: bool = wat == "lucht" and str(w.get("licht")).begins_with("gloed")
	if gloed: w.call("zet_tijd", _tijd.merged({"licht": "avond"}, true))
	var goed := await Bladzij.maak_foto(w, afl.id, nr, bool(Staat.verhaal.get("opnieuw", false)), wat)
	if gloed and is_instance_valid(w): w.call("zet_tijd", _tijd)
	if not goed or Hoofd.rust or _doek != null:
		flits.get_parent().queue_free()
		return
	Geluid.speel("foto" if Geluid.bestaat("foto") else "kaartje")
	var t := flits.create_tween()
	t.tween_property(flits, "color:a", 0.0, 0.45)
	t.tween_callback(flits.get_parent().queue_free)
	_maatje_doet("juich", 700)
	await _wacht(500)

## Een vlak over alles heen, in een eigen laag. Ligt het spel als een boek open, dan gaat het over de plaat; met `leeg` is de andere bladzij zolang leeg papier.
class Vlak extends ColorRect:
	var _blad := Boek.new()
	var _leeg := true
	func _init(kleur: Color, leeg: bool) -> void:
		color = kleur
		_leeg = leeg
		_blad.mouse_filter = Control.MOUSE_FILTER_STOP             # zolang het er hangt is er niets te tikken, ook niet op de andere bladzij
		add_child(_blad)
	func _ready() -> void:
		Hoofd.nu.gedraaid.connect(leg)
		leg()
	func leg() -> void:
		_blad.visible = Hoofd.boek
		if not Hoofd.boek:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			return
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Hoofd.links.position
		size = Hoofd.links.size
		_blad.position = -position
		_blad.size = Hoofd.nu.size
		_blad.zet(false, true, false)
		queue_redraw()
	func _process(_delta: float) -> void:
		_blad.modulate.a = color.a if _leeg else 0.0
		if _leeg: Boek.doek = Boek.NACHT if color.a > 0.5 and color.get_luminance() < 0.4 else []
	func _exit_tree() -> void: if _leeg: Boek.doek = []

func _vlak(kleur: Color, leeg := true) -> ColorRect:
	var l := CanvasLayer.new()
	l.layer = 20
	var r := Vlak.new(kleur, leeg)
	Hoofd.nu.add_child(l)
	l.add_child(r)
	return r

var _doek: ColorRect

## Er gaat een doek dicht (1.0) en weer open (0.0): donker met een maan en sterren, er gaat een nacht voorbij; of wit, dat is het licht van de zon.
func _donker(naar: float, hoe := "nacht") -> void:
	if _doek == null or not is_instance_valid(_doek):
		_doek = null
		if naar == 0.0: return                               # er hangt niets
		_doek = _vlak(Color(Color(DOEK[hoe][0]), 0.0))
		_doek.set_meta("hoe", hoe)
		if hoe == "donker": _doek.set_meta("wakker", 1.0)
		if not hoe in ["wit", "dicht", "gleuf"]: _doek.draw.connect(_teken_nacht.bind(_doek))
	elif naar > 0.0 and _doek.color.a >= naar:              # het hangt er al
		if hoe == "gleuf": await _kier()
		elif hoe == "donker" or _doek.get_meta("hoe", "nacht") == "donker": await _doek_wordt(hoe)
		return
	hoe = _doek.get_meta("hoe", "nacht")
	if naar == 0.0 and _wereld() != null: _wereld().call("wek")
	if not Hoofd.rust:
		var t := _doek.create_tween()
		t.tween_property(_doek, "color:a", naar, DOEK[hoe][1 if naar > 0.0 else 2])
		await t.finished
		if naar > 0.0 and hoe == "nacht": await _wacht(1100)  # de maan en de sterren mogen er even zijn
	else: _doek.color.a = naar
	if naar > 0.0: return
	_doek.get_parent().queue_free()
	_doek = null

## In het donker komt er een streep licht door de gleuf, en die valt op je bed.
func _kier() -> void:
	_doek.set_meta("hoe", "gleuf")
	var m := ShaderMaterial.new()
	m.shader = KIER
	m.set_shader_parameter("op", 1.0 if Hoofd.rust else 0.0)
	if not _leg_kier(m): return
	_doek.material = m
	Hoofd.nu.gedraaid.connect(func() -> void: if is_instance_valid(_doek) and _doek.material == m: _leg_kier(m))
	if Hoofd.rust: return
	var t := _doek.create_tween()
	t.tween_method(func(q: float) -> void: m.set_shader_parameter("op", q), 0.0, 1.0, 1.3).set_trans(Tween.TRANS_SINE)
	await t.finished

## Waar de gleuf is en waar je ligt, nu.
func _leg_kier(m: ShaderMaterial) -> bool:
	var w := _wereld()
	if w == null: return false
	var g := Rect2(115.0, 40.0, 40.0, 8.0)
	for id: String in KIER_BIJ:
		var q: Dictionary = w.call("ding", id)
		var beeld: Platen.Plaat = w.call("plaat_van", q, str(q["g"]["plaat"])) if not q.is_empty() else null      # het beeldje van de gleuf zelf, ook als er nu niets achter zit
		if beeld == null or beeld.maat().x < 8.0: continue
		g = Rect2(q["px"] + beeld.schuif + Vector2(beeld.maat().x * 0.22, 0.0), beeld.maat() * Vector2(0.56, 1.0))
		break
	var l: Node2D = w.call("dier", "speler")
	var op: Vector2 = l.voet() if l != null else Vector2(135.0, 250.0)
	var a: Vector2 = w.call("in_beeld", g.position + Vector2(0.0, g.size.y * 0.3)) - _doek.position
	var b: Vector2 = w.call("in_beeld", g.end) - _doek.position
	var c: Vector2 = w.call("in_beeld", op + Vector2(-52.0, 0.0)) - _doek.position
	var d: Vector2 = w.call("in_beeld", op + Vector2(44.0, 26.0)) - _doek.position
	m.set_shader_parameter("maat", _doek.size)
	m.set_shader_parameter("px", maxf(1.0, float(w.call("maat"))))
	m.set_shader_parameter("gleuf", Vector4(a.x, a.y, b.x, b.y))
	m.set_shader_parameter("voet", Vector4(c.x, d.y, d.x, d.y))
	return true

## In het donker: van slapen (de maan en de sterren) naar wakker (alleen drie lichtjes), en terug.
func _doek_wordt(hoe: String) -> void:
	if hoe == _doek.get_meta("hoe", "nacht"): return
	_doek.set_meta("hoe", hoe)
	if not _doek.draw.is_connected(_teken_nacht): _doek.draw.connect(_teken_nacht.bind(_doek))
	var van := float(_doek.get_meta("wakker", 0.0))
	var naar := 1.0 if hoe == "donker" else 0.0
	var zet := func(q: float) -> void:
		_doek.set_meta("wakker", q)
		_doek.color = Color(Color(DOEK["nacht"][0]).lerp(Color(DOEK["donker"][0]), q), _doek.color.a)
		_doek.queue_redraw()
	if Hoofd.rust:
		zet.call(naar)
		return
	var t := _doek.create_tween()
	t.tween_method(zet, van, naar, 0.7)
	await t.finished

## De lichtjes van een plek (het ding `glimworm`), of drie op een rij: door het donker heen op precies de plaats waar ze straks nog hangen.
func _lichtjes(doek: ColorRect) -> Array:
	var w := _wereld()
	var d: Dictionary = w.call("ding", "glimworm") if w != null else {}
	if d.is_empty(): return [Vector2(0.36, 0.24), Vector2(0.44, 0.20), Vector2(0.53, 0.25)].map(func(q: Vector2) -> Vector2: return q * doek.size)
	var r: Rect2 = w.call("vlak_van", "glimworm")
	return [Vector2(0.12, 0.5), Vector2(0.5, 0.25), Vector2(0.88, 0.6)].map(func(q: Vector2) -> Vector2: return w.call("in_beeld", r.position + r.size * q) - doek.position)

## Een maan, een paar sterren en een wolk voor de nacht die voorbijgaat. De sterren doen niets: niets knippert.
func _teken_nacht(doek: ColorRect) -> void:
	var p := PixelVak.PX * 2.0
	var wakker := float(doek.get_meta("wakker", 0.0))
	if wakker > 0.0: for q: Vector2 in _lichtjes(doek):
		var m := (q / p).round() * p
		var b := wakker * doek.color.a
		for s: Array in [[9.0, 0.08], [5.0, 0.16], [3.0, 0.45], [1.0, 1.0]]: doek.draw_rect(Rect2(m - Vector2(s[0], s[0]) * 0.5 * p, Vector2(s[0], s[0]) * p), Color(Color("ffe08a"), b * s[1]))
	var a := doek.color.a * (1.0 - wakker)
	if a <= 0.0: return
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for i in 46:
		var q := (Vector2(r.randf(), pow(r.randf(), 1.3) * 0.72) * doek.size / p).round() * p
		var groot := i % 7 == 0
		doek.draw_rect(Rect2(q, Vector2(p, p)), Color(Color("fff6d8"), a * (0.95 if groot else 0.5)))
		if groot: for w: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]: doek.draw_rect(Rect2(q + w * p, Vector2(p, p)), Color(Color("cfc4ee"), a * 0.55))
	var m := (Vector2(doek.size.x * 0.66, doek.size.y * 0.26) / p).round()
	for y in range(-13, 14): for x in range(-13, 14):          # een halve maan, met een rand die een tint donkerder is
		var v := Vector2(x, y)
		if v.length() > 12.6 or (v - Vector2(-5.5, -2.5)).length() < 10.6: continue
		doek.draw_rect(Rect2((m + v) * p, Vector2(p, p)), Color(Color("ffeeb0") if v.length() < 11.2 else Color("e9c98a"), a))
	for w: Array in [[-10.0, 11.0, 17.0, 2.0], [-6.0, 9.0, 11.0, 2.0], [-14.0, 13.0, 26.0, 2.0]]: doek.draw_rect(Rect2((m + Vector2(w[0], w[1])) * p, Vector2(w[2], w[3]) * p), Color(Color("7a6ea6"), a * 0.9))

## Een blad van de dingen in de wagon: de spiegel (kleerkast), het plakboek en de speelkist.
func _open(naam: String, g: Dictionary) -> void:
	if naam == "kleerkast": await _open_kast(g)
	elif naam == "plakboek" and g.get("waai", false): await Voorbij.fotos()
	elif naam == "plakboek": await _blad("boekje", g.merged({"blad": "jaar"}))
	elif naam == "spelletjes": await _blad("spelletjes", {})
	else: push_error("Verhaal: het blad %s ken ik niet" % naam)

func _open_kast(g: Dictionary) -> void:
	_diep += 1
	await _blad("kleerkast", g.merged({"speler": Staat.verhaal.get("speler", "hond")}))
	_diep -= 1

## Halverwege een lange aflevering: verder, of een andere keer. Wat nog moest gebeuren wacht dan, ook als de pagina dichtgaat.
func _rustpunt(rest: Array) -> bool:
	_onthoud("rust", JSON.stringify({"dan": rest, "gesprek": _gesprek}))
	var u := await _blad("rust", {})
	if str(u.get("keuze", "")) != "verder":                 # ook de terugknop: dan is er even genoeg gelezen
		_naar_titel()
		return false
	_onthoud("rust", "")
	return true

## Terug na een rustpunt: verder waar het kind was.
func _na_rust() -> void:
	var d: Variant = JSON.parse_string(str(Staat.verhaal["rust"]))
	_onthoud("rust", "")
	if not d is Dictionary: return
	await doe(d.get("dan", []))
	var g := str(d.get("gesprek", "")).split(".")           # het rustpunt stond in een knoop: dan komt nog wat daarna komt
	if g.size() < 2 or not afl.gegevens["gesprekken"].has(g[0]): return
	var k := afl.knoop(g[0], g[1])
	if not afl.gegevens["gesprekken"][g[0]]["knopen"].get(g[1], {}).has("kies") and k["naar"] != "einde": await praat(g[0], str(k["naar"]))

## Midden in een gesprek ligt er nu even geen blad: het kind ziet de wereld doen wat het zei.
func _duik(ms: int) -> void:
	if _gesprek != "" and _wereld() != null and Hoofd.nu.blad() == null: await _wacht(ms)

## Aangekomen: het kind kijkt eerst rustig rond. Een brede plek schuift langzaam langs, en komt dan terug bij het kind.
func _kijk_rond() -> void:
	var w := _wereld()
	if w == null or Hoofd.rust or not w.has_method("_zicht") or w.get("plek")["maat"][0] <= float(w.call("_zicht")) + 60.0:
		await _wacht(1300)
		return
	var thuis: float = w.get("_cam_doel")
	var t := w.create_tween()
	for x: float in [w.call("_klem", 0.0), w.call("_klem", 9999.0), thuis]:
		t.tween_property(w, "_cam_doel", x, RONDKIJKEN / 3000.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wacht(RONDKIJKEN + 100)

## Een roep naar de wind op het feest: hoeden die wegwaaien, een kaas die aanrolt, de vlieger die stijgt (ui/roepbeeld.gd).
func _toon_beeld(naam: String) -> void:
	var w := _wereld()
	if w == null: return
	wind({"kaas": 0.6, "vlieger": 0.8}.get(naam, 1.0))
	var b := RoepBeeld.new()
	w.get("_toneel").add_child(b)
	var ms := b.begin(naam, w)
	await _duik(ms)

## Het windlied is uit. Even niets, een zuchtje, en dan waait alles.
func _wind_op() -> void:
	for w: Array in [[0.3, 700], [0.6, 700], [1.0, 1500]]:
		wind(w[0])
		_maatje_doet("kijk" if w[0] < 1.0 else "juich", int(w[1]))
		await _wacht(w[1])

## De wind: 0 tot 1. Je hoort hem ook.
func wind(sterkte: float) -> void:
	Geluid.speel("windvlaag", linear_to_db(clampf(sterkte, 0.2, 1.0)))
	if _wereld() != null and _wereld().has_method("waai"): _wereld().call("waai", sterkte)

func _direct(g: Array) -> void:
	var nieuw: bool = g[0] == "zet" and not Staat.heeft(str(g[1]))
	afl.voer_uit([g])
	_nieuws(str(g[0]), str(g[1]))
	if g[0] == "kleed":
		_kleed = Dal.vul(str(g[1]))
		if not _rij.is_empty() and str(_rij[-1].get("plaat", "")) == "": _rij[-1]["plaat"] = "kleed/" + _kleed      # zo zie je wat je krijgt
	if not nieuw: return
	for r: Dictionary in afl.gegevens.get("lied", []): if r["vlag"] == g[1]: _boekblad = "lied"
	for s: Dictionary in afl.gegevens.get("sporen", []): if s["als"] is String and s["als"] == g[1]: _boekblad = "sporen"

## Er is iets gebeurd: het maatje hoeft niet te wippen.
func _nieuws(soort: String, wat: String) -> void:
	_stil_s = 0.0
	if paneel != null and is_instance_valid(paneel): paneel.wip_maatje(false)
	stap.emit(soort, wat)

## Terug bij de wereld: molentje, een aardig woord, en misschien is het verhaal uit.
func _klaar_met() -> void:
	_diep -= 1
	if _diep > 0: return
	_dut = ""
	_spaar.clear()
	if str(Staat.verhaal.get("terug", "")) != "" and _wereld() != null:      # het kind liep weg bij een kort beeld van een andere plek: terug naar waar het was
		_diep += 1
		await naar(str(Staat.verhaal["terug"]), "speler")
		_diep -= 1
	_ververs()
	if _kom_later:
		_kom_later = false
		if _wereld() != null: await _kom_aan()
	if _is_uit(): await _einde()
	else:
		_draai()
		if _kleed != "" and paneel != null and is_instance_valid(paneel): paneel.toon_kast(_kleed)
		_kleed = ""

## Uit, en het slotbeeld is nog niet geweest. Daarna mag het kind in het dal blijven rondlopen.
func _is_uit() -> bool:
	return afl.is_klaar() and not Staat.heeft("zag:einde")

func _einde() -> void:
	_diep += 1                                              # vanaf hier telt geen tik meer
	if _wereld() != null: await _wacht(1200)                # nog even naar het feest kijken
	var blijft := "nieuw"
	if not Dal.verschil().is_empty() and Dal.anders_op_de_bladzij(afl.id): blijft = str((await _blad("blijft", {"aflevering": afl.id})).get("blijft", "oud"))      # dit speelde je al eens, en nu ging het anders
	Staat.rond_af()                                         # in het boek, een keer. Pas hier: wie tot nu toe herlaadt of weggaat, krijgt het slot daarna gewoon nog
	Staat.zet("zag:einde")
	_nieuws("einde", afl.id)
	Bladzij.rond_af(afl.id, blijft)
	Dal.rond_af(blijft)
	if afl.slot()["vorm"] == "blad":
		await Hoofd.nu.ga("uit", {"aflevering": afl.id, "tekst": afl.slot()["tekst"], "lintjes": Staat.aantal_lintjes()})
		return
	Geluid.muziek("feest")
	await Hoofd.nu.ga("einde", {"lintjes": Staat.aantal_lintjes(), "tekst": afl.gegevens["einde"].get("tekst", []), "speler": str(Staat.verhaal.get("speler", "")),
		"dader": afl.waarde("dader")})

# ------------------------------------------------------------------ praten en lezen

## Laat alles zien wat in de rij staat. true = uitgelezen, false = het kind ging weg.
## `af` = er komt iets overheen: dan wacht ook een losse zin op een tik.
func _spreek(af := false) -> bool:
	if _rij.is_empty(): return true
	if not af and _gesprek == "" and _rij.size() == 1 and _rij[0]["wie"] == _maatje and _wereld() != null:       # een losse zin houdt niets op
		_zeg_los(_rij.pop_front())
		return true
	for stuk in _stukken():
		if (await _blad("gesprek", stuk)).get("weg", false): return false
	return true

## Haalt de rij leeg. Er passen twee portretten in beeld, het maatje en een ander: praat er een derde, dan is dat een volgend blad.
func _stukken() -> Array[Dictionary]:
	var uit: Array[Dictionary] = [{"met": _met, "zeg": []}]
	var ander := ""
	for z in _rij:
		if z["wie"] != _maatje:
			if ander != "" and z["wie"] != ander: uit.append({"met": z["wie"], "zeg": []})
			ander = z["wie"]
			uit[-1]["met"] = ander
		uit[-1]["zeg"].append(z)
	_rij.clear()
	return uit

func _blad(naam: String, g: Dictionary) -> Dictionary:
	if _doek != null and is_instance_valid(_doek) and _doek.get_meta("hoe", "") in ["dicht", "gleuf"]: await _donker(0.0)      # daarachter ziet het kind niets: wie herlaadde bij het wakker worden begint verderop, en dan is het doek nog dicht
	if _aansluit == Engine.get_process_frames(): g["stil"] = true
	if paneel != null and is_instance_valid(paneel): paneel.zet_tekst("")
	_tekst_nr += 1
	_begon_ms = 0
	var hier: Dictionary = afl.gegevens["gesprekken"].get(_gesprek.get_slice(".", 0), {})
	for k: String in ["licht", "opzij"]: if bool(hier.get(k, false)): g[k] = true
	if hier.has("zien"): g["zien"] = hier["zien"]
	elif PratendPortret.ver(str(hier.get("met", ""))) != "": g["zien"] = [PratendPortret.ver(str(hier["met"]))]      # wie diep onder de grond zit zie je niet; wel het gat waar zijn stem uit komt
	if naam == "gesprek":
		if _gesprek != "" and afl.gegevens["gesprekken"].get(_gesprek.get_slice(".", 0), {}).has("helder"): g["helder"] = afl.gegevens["gesprekken"][_gesprek.get_slice(".", 0)]["helder"]
		g["slaapt"] = _slaapt(str(g.get("met", "")))
		for z: Dictionary in g["zeg"]:
			if z["wie"] == _maatje: continue
			_dut = z["wie"] if z["gevoel"] == "slaap" else ""
			_sprak = z["wie"]
	var u: Dictionary = await Hoofd.nu.vraag(naam, g)
	_aansluit = Engine.get_process_frames()
	return u

## Een heel gesprek. Zonder `knoop` kiest de aflevering het begin; `met` is een voorwerp dat je geeft.
func praat(gesprek: String, knoop := "", met := "") -> void:
	if knoop == "": knoop = afl.begin_knoop(gesprek, met)
	if knoop == "":
		if met != "": _zeg_vast("weiger")
		return
	_diep += 1
	var vorige := _met
	var bios_was := _bios
	_zet_bios(bool(afl.gegevens["gesprekken"][gesprek].get("bios", false)))
	_met = str(afl.gegevens["gesprekken"][gesprek]["met"])
	if vorige == "" and _gesprek == "" and _wereld() != null: _wereld().call("zwijg")      # een ballonnetje van daarnet hangt niet grijs achter de koppen
	_let_op(_wie_voert(gesprek))
	while knoop != "" and knoop != "einde":
		_gesprek = gesprek + "." + knoop
		_nieuws("gesprek", _gesprek)
		knoop = await _knoop(gesprek, knoop)
	if knoop == "einde": await _spreek()
	elif _wereld() != null:                                 # het kind liep weg terwijl het door de kijker keek: dat ronde beeld blijft niet boven de kamer staan
		for d: String in afl.gegevens["gesprekken"][gesprek].get("helder", []): if d.begins_with("kijk"): await _wereld().call("toon", d, [{"weg": true}])
	_rij.clear()
	_gesprek = ""
	_met = vorige
	_zet_bios(bios_was)
	_let_op("")
	await _klaar_met()

## Een knoop: zeggen, doen, kiezen. Geeft de volgende knoop, "einde", of "" als het kind weg is.
func _knoop(gesprek: String, knoop: String) -> String:
	var k := afl.knoop(gesprek, knoop)
	_rij.append_array(_zinnen(k["zeg"]))
	if not await _voer(k["dan"]): return ""
	if not afl.gegevens["gesprekken"][gesprek]["knopen"][knoop].has("kies"): return str(k["naar"]) if str(k["naar"]) != "" else "einde"
	while true:
		var kaarten := afl.kaartjes(gesprek, knoop)
		if kaarten.is_empty(): return "einde"
		_kaartjes.assign(kaarten.map(func(c: Dictionary) -> String: return c["id"]))
		var stukken := _stukken()
		stukken[-1]["kies"] = kaarten.map(func(c: Dictionary) -> Dictionary: return {"id": c["id"], "zin": [c["zin_id"], c["tekst"]], "gehad": c["grijs"]})
		var u := {}
		for stuk in stukken:
			u = await _blad("gesprek", stuk)
			if u.get("weg", false): break
		_kaartjes.clear()
		var i := int(u.get("keuze", -1))
		if u.get("weg", false) or i < 0 or i >= kaarten.size(): return ""
		_tel(str(u.get("hoe", "")), str(kaarten[i]["tekst"]))
		_na_lezen()
		_nieuws("kaartje", "%s.%s.%s" % [gesprek, knoop, kaarten[i]["id"]])
		var c := afl.kies(gesprek, knoop, kaarten[i]["id"])
		_rij.append_array(_zinnen(c["zeg"]))
		_terug = false
		if not await _voer(c["dan"]):
			if _terug and _wereld() != null:                    # het kruisje van een spelletje: alsof dit kaartje niet gekozen is
				afl.toch_niet(gesprek, knoop, kaarten[i]["id"])
				continue
			return ""
		if str(c.get("naar", "")) != "": return str(c["naar"])
	return ""

func lees(id: String) -> void:
	await doe([["lees", id]])

## Het leesblad. Pas als alles gelezen is telt wat erna komt. false = weggegaan.
func _lees(id: String) -> bool:
	var d := afl.leesding(id)
	if d.is_empty(): return true
	var regels: Array = d["regels"]
	if str(d.get("leeg", "")) == "eerste":                  # de eerste regel is van het bord verdwenen
		regels = regels.slice(1)
		if d.has("per_regel"): d["per_regel"] = d["per_regel"].slice(1)
		if regels.is_empty(): regels = [{"id": "vast_niets", "tekst": "Er staat niets."}]
	var g := {"id": id, "soort": d.get("soort", "bord"), "titel": d.get("titel", ""), "regels": regels, "voor": _zinnen(d.get("voor", [])), "na": _zinnen(d.get("na", [])),
		"wie": _maatje}
	for k: String in ["steen", "ijs", "laag", "leeg", "blijft", "per_regel", "naam", "meteen"]: if d.has(k): g[k] = d[k]
	if d.get("meteen", false): g["bij"] = "" if _gesprek == "" else _sprak if _sprak != "" else _met      # los gelezen, met een tik op het blad: dan is er niemand die net praatte
	if d.has("nadert"):                                     # een figuur, of {"figuur", "zin", "van", "tot", "stappen"}
		var n: Dictionary = d["nadert"] if d["nadert"] is Dictionary else {"figuur": d["nadert"]}
		g["nadert"] = n.merged({"plaat": _plaat_van(str(n["figuur"])), "speler": Staat.verhaal.get("speler", "hond") + "@speler"})
		if n.has("zin"): g["nadert"]["zin"] = _zinnen([n["zin"]])[0]
	_nieuws("lees", id)
	_lied = g["soort"] == "lied" and _oud()
	var laag: bool = g["soort"] == "lied" or d.get("laag", false)
	if laag: _let_op("")                                   # het toneel blijft staan: het gaat om de molen
	var u := await _blad("leesding", g)
	if laag: _let_op(_met)
	_lied = false
	var hoe: Array = u.get("hoe", [])
	if hoe.is_empty(): return false
	Staat.zet("las:" + id)
	for i in mini(hoe.size(), regels.size()):
		var r: Variant = regels[i]
		_tel(str(hoe[i]), str(r["tekst"] if r is Dictionary else r[1]))
	_na_lezen()
	return await _voer(d.get("dan", []))

## Ballonnen, buiten een gesprek om.
func zeg(zinnen: Array) -> void:
	await doe([["zeg"] + zinnen])

## Z[] uit de JSON of al uitgewerkt: altijd [{id, wie, gevoel, tekst}].
func _zinnen(lijst: Array) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for z: Variant in lijst:
		if z is Dictionary and z.has("tekst"): uit.append(z)
		else: uit.append_array(afl.zinnen([z]))
	return uit

## Wie er in de wereld staat als dit gesprek gaat: soms is dat een ander dan wie er praat (de lamp in het hol is Stoer).
func _wie_voert(gesprek: String) -> String:
	if not _oud() and not _hier.any(func(d: Dictionary) -> bool: return d["id"] == _met):
		for d: Dictionary in _hier: if d["gesprek"] == gesprek: return d["id"]
	return _met

## Slaapt hij in de wereld, of viel hij in dit gesprek in slaap?
func _slaapt(figuur: String) -> bool:
	if figuur != "" and figuur == _dut: return true
	var n: Node2D = _wereld().call("dier", _id(figuur)) if _wereld() != null and figuur != "" else null
	return n != null and n.call("slaapt")

## Dit dier blijft zichtbaar boven het blad. In aflevering 1 komt wie hier niet staat er even bij vliegen (Tjilp onder zijn boom); later praat iemand ook van
## boven, door de hoorn of uit een ding, en dan blijft hij waar hij is.
func _let_op(figuur: String) -> void:
	if _wereld() == null: return
	var wie := _id(figuur)
	_wereld().call("let_op", wie if _oud() or _wereld().call("dier", wie) != null else "")

# ------------------------------------------------------------------ het maatje praat tussendoor

func _zeg_vast(soort: String) -> void:
	if not afl.gegevens["vast"].has(soort): return
	var z := _zinnen([afl.vaste_zin(soort)])
	if not z.is_empty(): _zeg_los(z[0])

## Een zin in het tekstvak, met stem. Hij houdt niets op; het paneel ruimt hem zelf op.
func _zeg_los(z: Dictionary) -> void:
	if paneel == null or not is_instance_valid(paneel): return
	_tekst_nr += 1
	paneel.zet_tekst(z["tekst"], z["wie"], str(z.get("plaat", "")))
	Geluid.stem(z["id"])                                    # zonder geluid is er alleen tekst
	_maatje_doet(HOUDING.get(z["gevoel"], "praat"), 1100)

func _maatje_doet(houding: String, ms: int) -> void:
	var m: Node2D = _wereld().call("dier", "maatje") if _wereld() != null else null
	if m != null: m.call("doe", houding, ms)

func _hint() -> Array[Dictionary]:
	var h := afl.hint(Staat.plek)
	if h.is_empty(): return []
	stap.emit("hint", str(h["id"]))
	return _zinnen([h["zin"]])

# ------------------------------------------------------------------ voorgelezen

## Een zin is af. Wat het oor niet goed verstond telt gewoon als gelezen: het kind merkt geen verschil.
func _tel(hoe: String, tekst: String) -> void:
	if hoe == "": return
	var woorden := tekst.split(" ").size()
	Staat.tel_zin(hoe, woorden, clampf((Time.get_ticks_msec() - _begon_ms) / 1000.0 + 0.5, 0.0, 60.0) if _begon_ms > 0 else 0.0)
	_begon_ms = 0
	if hoe == "getikt":
		if Oor.nu == "laadt" and not Oor.liever_tikken(): _tikte = true
		return
	_noten += woorden
	_gelezen += 1

## Het molentje aan de tas draait van alle woorden die net hardop klonken.
func _draai() -> void:
	if _noten == 0 or _wereld() == null or paneel == null: return
	var n := mini(_noten, 12)
	_noten = 0
	paneel.draai_molentje(n)
	if Hoofd.rust: return
	if not Geluid.praat(): Geluid.wijsje(n, str(Platen.plek(Staat.plek).get("gebied", "")))
	if _gelezen < LOF_OM_DE: return
	_gelezen = 0
	var nr := _tekst_nr
	await _wacht(1500)
	if nr == _tekst_nr and _vrij(): _zeg_vast("lof")

func _op_oor(naam: String) -> void:
	if naam == "klaar" and _tikte:                          # alleen als tikken mag: tot nu toe moest het kind tikken; nu kan het lezen
		_tikte = false
		while not _vrij():
			await _wacht(500)
			if Hoofd.rust: return
		_zeg_vast("oorklaar")

func _process(delta: float) -> void:
	if paneel != null and is_instance_valid(paneel) and not _oud():
		_voor_s = _voor_s + delta if _diep > 0 and not _speelt and Hoofd.nu.blad() == null else 0.0
		paneel.wijk(_voor_s > 0.9)
		var w := _wereld()
		if w != _pijl_wereld:
			_pijl_wereld = w
			_pijlen_weg = false
		var weg := _voor_s > 0.9 or _bios or _pijlen_weg and _diep > 0          # praat er iemand tussendoor, dan blijven de pijlen weg: er rijdt net een trein vandaan
		if weg != _pijlen_weg and w != null and not Hoofd.rust:
			_pijlen_weg = weg
			w.call("wijk", weg)
	if not _vrij(): return
	_stil_s += delta
	if _stil_s >= WIP_NA:
		_stil_s = -INF                                      # een keer; daarna pas weer als er iets gebeurd is
		paneel.wip_maatje(true)

## Speelt het verhaal nu iets? Dan heeft weglopen geen zin.
func bezig() -> bool: return _diep > 0

## Loopt het kind gewoon rond?
func _vrij() -> bool:
	return _diep == 0 and _wereld() != null and Hoofd.nu.blad() == null and paneel != null and is_instance_valid(paneel)

func _wacht(ms: float) -> void:
	if Hoofd.rust: await get_tree().process_frame
	else: await get_tree().create_timer(ms / 1000.0).timeout

# ------------------------------------------------------------------ wat het kind doet

func _op_ding(id: String) -> void:
	_tik_nr += 1
	if _diep > 0: return
	var sleutel := Staat.plek + "/" + id
	if not afl.gegevens["dingen"].has(sleutel):             # een klikgrapje: het maatje vindt er ook iets van
		_maatje_doet(["blij", "schrik", "kijk", "juich"].pick_random(), 700)
		_vond(id)
		return
	var nr := _tik_nr
	var gevolgen := afl.tik(Staat.plek, id)
	var los: bool = gevolgen.size() == 1 and gevolgen[0][0] in ["zeg", "kijk"] and _zinnen(gevolgen[0].slice(1)).size() == 1
	for g: Dictionary in Platen.plek(Staat.plek).get("grapjes", []): if g["id"] == id and str(g.get("zin", "")) != "": los = false
	_vond(id)
	if not los: await _grapje_af(id)
	if nr == _tik_nr and _diep == 0: await doe(gevolgen)

## Een klikgrapje gevonden: dat blijft onthouden, ook in een volgende aflevering.
func _vond(id: String) -> void:
	if not afl.grapjes(Staat.plek).get(id, {}).get("uit", false) and Platen.plek(Staat.plek).get("grapjes", []).any(func(g: Dictionary) -> bool: return g["id"] == id): Staat.grapje("%s/%s" % [Staat.plek, id])

## Speelt dit ding ook een grapje, dan eerst lachen en dan lezen: een blad ligt eroverheen, en twee zinnen tegelijk leest niemand. Een
## losse zin van het maatje hoeft niet te wachten.
func _grapje_af(id: String) -> void:
	var w := _wereld()
	if Hoofd.rust or w == null: return
	await get_tree().process_frame
	var t := 0.0
	while t < GRAPJE_MAX and is_instance_valid(w) and id in w.stand().get("grapjes", []):
		await get_tree().process_frame
		t += get_process_delta_time()

func _op_dier(id: String) -> void:
	_tik_nr += 1
	if _diep > 0: return
	if id == "speler":                                      # een tik op jezelf: is er iets in de kast, dan komt die knop erbij
		if Kleren._boek().get("heeft", []).size() > 0: paneel.toon_kast()
		return
	if id == "maatje":
		if _maatje_gesprek() != "": await praat(_maatje_gesprek())
		return
	for d: Dictionary in _hier:
		if d["id"] != id: continue
		var gesprek := str(d.get("gesprek", ""))
		if gesprek != "" and afl.begin_knoop(gesprek) != "":
			if not _oud() and not afl._is_groet(gesprek, afl.begin_knoop(gesprek)) and not Staat.heeft("half:" + gesprek): _rij.append_array(afl.kleedpraat(id))
			await praat(gesprek)
		else: _juich(id)
		return
	if afl.gegevens["gesprekken"].has("gast_" + id): await praat("gast_" + id)      # hij woont hier niet, maar liep met het verhaal mee (Krul in de toren van de draak)
	else: _juich(id)

## Het wolkje tussen twee bewoners. Het kind luistert mee, en het maatje schrijft het op. Loopt het kind weg, dan hangt het er de volgende keer weer.
func _op_gesprekje(id: String) -> void:
	_tik_nr += 1
	if _diep > 0: return
	var g := afl.gesprekje(Staat.plek)
	if g.get("id", "") != id: return
	_diep += 1
	_nieuws("gesprekje", id)
	var delen: Array[Dictionary] = [{"zeg": g["zeg"].filter(func(z: Dictionary) -> bool: return z["wie"] != _maatje), "met": g["wie"][1]},
		{"zeg": g["zeg"].filter(func(z: Dictionary) -> bool: return z["wie"] == _maatje), "met": _maatje}]
	var af := true
	for deel in delen: if af and not deel["zeg"].is_empty(): af = not (await _blad("gesprek", deel)).get("weg", false)
	if af: afl.gesprekje_gehoord(id)
	_ververs()
	_diep -= 1

## Wat een tik op het maatje opent.
func _maatje_gesprek() -> String:
	var g := str(afl.gegevens["figuren"].get(_maatje, {}).get("gesprek", _maatje))
	return g if afl.gegevens["gesprekken"].has(g) else ""

## Wie niets te zeggen heeft, is wel blij je te zien.
func _juich(id: String) -> void:
	var d: Node2D = _wereld().call("dier", id)
	if d != null: d.call("doe", "juich", 1200)
	_maatje_doet("blij", 900)
	Geluid.speel("giechel")
	_let_op("")

func _op_gebruikt(voorwerp: String, doel: String) -> void:
	_tik_nr += 1
	paneel.laat_los()
	if _diep > 0: return
	var id := doel.get_slice(":", 1)
	if doel.begins_with("ding:"):
		await doe(afl.tik(Staat.plek, id, voorwerp))
		return
	if id == "maatje":
		if _maatje_gesprek() != "" and afl.begin_knoop(_maatje_gesprek(), voorwerp) != "": await praat(_maatje_gesprek(), "", voorwerp)
		else: await _op_kijk(voorwerp)                      # het maatje vertelt wat het is
		return
	for d: Dictionary in _hier:
		if d["id"] == id: await praat(str(d.get("gesprek", "")), "", voorwerp) if str(d.get("gesprek", "")) != "" else _juich(id)

## Iets opgeraapt. De tas zelf en de vlaggen gaan via _op_tas; hier alleen wat het maatje ervan vindt.
func _op_gepakt(id: String) -> void:
	_tik_nr += 1
	_nieuws("geef", id)
	if id.begins_with("lint_"):
		Geluid.speel("lint")
		var b := afl.beloning()
		if not b.is_empty(): await doe(b)
		elif _vrij(): _zeg_vast("lint")                    # praat er net iemand, dan niet erdoorheen: het lintje zelf zegt genoeg
		return
	var z: Array = afl.gegevens["voorwerpen"].get(id, {}).get("pak", [])
	if not z.is_empty(): await zeg(z)

## Wat in de tas zit ligt nergens meer. Zo klopt het ook als je wegliep terwijl het nog vloog. Een lintje gaat meteen aan de vlieger.
func _op_tas() -> void:
	for id: String in Staat.tas.duplicate():
		if id.begins_with("lint_"):
			Staat.zet("lint:" + id.trim_prefix("lint_"))
			Staat.leg_weg(id)
		elif str(Staat.waarde("ligt:" + id, "")) != "": Staat.zet("ligt:" + id, "")

func _op_uitgang(id: String) -> void:
	_tik_nr += 1
	if _diep > 0: return
	for u: Dictionary in Platen.plek(Staat.plek).get("uitgangen", []):
		if u["id"] != id: continue
		var doel := str(u["naar"])
		var r := afl.uitgang(Staat.plek, doel)
		if r["open"] and Platen.plekken().has(doel): await _reis(doel, Staat.plek)
		elif r["dan"].is_empty(): _zeg_vast("dicht")
		else: await doe(r["dan"])
		return

func _op_kijk(id: String) -> void:
	_tik_nr += 1
	if _diep > 0: return
	var v: Dictionary = afl.gegevens["voorwerpen"].get(id, {})
	await doe(v["doe"] if v.has("doe") else [["zeg"] + v.get("kijk", [])])

func _op_hint() -> void:
	_tik_nr += 1
	if _diep > 0: return
	if _wereld() != null and _wereld().has_method("zwijg"): _wereld().call("zwijg")      # wat een ding net riep is dan uit: twee ballonnen samen liggen over de dieren heen
	paneel.wip_maatje(false)
	_stil_s = 0.0
	await doe([["hint"]])

func _op_kaart() -> void:
	_tik_nr += 1
	if _diep > 0: return
	_diep += 1
	var u := await _blad("kaart", {"hier": Staat.plek, "was": _kaart_was})
	_kaart_was = ""
	_diep -= 1
	var doel := str(u.get("plek", ""))
	if doel != "" and doel != Staat.plek: await _reis(doel)

## Het lampje, als het oor het niet doet: nog eens proberen.
func _op_lampje() -> void:
	_tik_nr += 1
	if _diep > 0: return
	_diep += 1
	await _blad("luister", {"nee": true})
	_diep -= 1

func _op_boekje() -> void:
	_tik_nr += 1
	if _diep > 0: return
	_diep += 1
	await _blad("boekje", {"blad": _boekblad})
	_boekblad = "watnu"
	_diep -= 1

# ------------------------------------------------------------------ voor proeven

## Voor speler.js en proeven; Hoofd zet het in een debug-export in stand() onder "verhaal". `vlaggen`: alleen die van het verhaal zelf,
## dus zonder lot:, ligt:, was: en zo.
func stand() -> Dictionary:
	var lot := {}
	var vlaggen: Array[String] = []
	for v: String in Staat.vlaggen:
		if v.begins_with("lot:"): lot[v.substr(4)] = Staat.vlaggen[v]
		elif not v.contains(":") and Staat.heeft(v): vlaggen.append(v)
	var dal := {}
	for naam: String in Dal.namen(): if Dal.waarde(naam) != "": dal[naam] = Dal.waarde(naam)
	# wat de voorwaarden van formaat 2 vragen, zodat de speler ze zelf kan narekenen
	var weet := {"klaar": Aflevering.lijst(true).map(func(a: Dictionary) -> String: return a["id"]).filter(func(a: String) -> bool: return not Staat.klaar_met(a).is_empty()),
		"gekozen": Dal.namen().filter(Dal.gekozen), "heeft": Kleren.alles().keys().filter(Kleren.heeft), "speler": Kleren.draagt("speler").values(), "komma": Kleren.draagt("komma").values(),
		"grapjes": Staat.boek.get("grapjes", []), "lintjes": Staat.aantal_lintjes(),
		"kwam": Staat.vlaggen.keys().filter(func(v: String) -> bool: return v.begins_with("zag:aankomst.")).map(func(v: String) -> String: return v.trim_prefix("zag:aankomst."))}
	return {"aflevering": afl.id if afl != null else "", "lot": lot, "dal": dal, "weet": weet, "vlaggen": vlaggen, "tas": Staat.tas,
		"gesprek": _gesprek, "kaartjes": _kaartjes, "bezig": _diep > 0, "paneel": paneel.stand() if is_instance_valid(paneel) and paneel.is_inside_tree() else {}}
