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

## "zet" "geef" "neem" "plek" "gesprek" "kaartje" "lees" "hint" "einde": voor proeven en speler.js.
signal stap(soort: String, wat: String)

const DIRECT: Array[String] = ["zet", "wis", "geef", "neem"]
const BREEKT: Array[String] = ["lees", "gesprek"]      ## hier kan het kind weglopen; wat erna komt wacht daarop
const WIP_NA := 100.0             ## s zonder iets nieuws: het maatje wipt, hij weet wel iets
const LOF_OM_DE := 5              ## na zoveel voorgelezen zinnen zegt het maatje er iets aardigs over
const GRAPJE_MAX := 2.6           ## s: zo lang wacht een tekst hoogstens op het grapje van hetzelfde ding
const RONDKIJKEN := 3500          ## ms: zo lang schuift een brede plek langs als het verhaal je er brengt
## Hoe het maatje kijkt bij een zin.
const HOUDING := {"blij": "blij", "lacht": "juich", "schrik": "schrik", "sip": "sip", "denkt": "kijk", "neutraal": "praat"}

static var nu: Verhaal

var afl: Aflevering
var paneel: Paneel

var _gesprek := ""                 ## "bol.hub", of "" buiten een gesprek
var _kaartjes: Array[String] = []  ## de keuze-id's die er nu liggen
var _met := ""                     ## met wie we praten
var _rij: Array[Dictionary] = []   ## zinnen die nog gezegd moeten worden
var _diep := 0                     ## > 0: de regie is bezig, tikken op de wereld tellen even niet
var _aansluit := -1                ## het beeld waarin het vorige blad dichtging
var _maatje := ""                  ## de figuur die meeloopt
var _beelden := {}                 ## hoe de dingen er nu bij staan
var _hier: Array = []              ## wie er op deze plek staan. Wie waar woont verandert pas bij een volgende plek: niemand verdwijnt onder je neus
var _noten := 0                    ## voorgelezen woorden sinds het molentje draaide
var _gelezen := 0
var _tikte := false                ## er is getikt omdat het oor nog sliep
var _stil_s := 0.0
var _lied := false                 ## het windlied: de wereld waait mee met hoe hard het kind leest
var _begon_ms := 0                 ## toen het oor het eerste woord van deze zin hoorde; nadenken telt niet mee als lezen
var _boekblad := "watnu"           ## waar het boekje opengaat: bij wat er het laatst bij kwam
var _tekst_nr := 0
var _tik_nr := 0                   ## elke tik krijgt een nummer: wie nog op een grapje wacht en een ander nummer ziet, houdt op
var _gestart := false

func _enter_tree() -> void:
	nu = self

func _exit_tree() -> void:
	if nu != self: return                                   # er loopt al een ander verhaal
	nu = null
	LeesRonde.vast = {}
	PratendPortret.figuren = {}
	Geluid.stemmap = "res://stemmen/"
	Geluid.muziek("vanzelf")

# ------------------------------------------------------------------ beginnen en verdergaan

func speel() -> void:
	var id := str(Staat.verhaal.get("aflevering", ""))
	if id == "":
		var alle := Aflevering.lijst()
		id = str(alle[0]["id"]) if not alle.is_empty() else ""
	afl = Aflevering.laad(id)
	if afl == null:
		_naar_titel()
		return
	_zet_klaar()
	# Nieuw is een verhaal zonder speler: de titel mag alvast een aflevering kiezen met Staat.verhaal = {"aflevering": id}.
	if str(Staat.verhaal.get("speler", "")) == "":
		var kiezen := Oor.te_kiezen()
		if kiezen and str((await Hoofd.nu.vraag("hoe", {"eerste": true})).get("hoe", "")) == "":      # voorlezen of tikken?
			_naar_titel()
			return
		var spelers: Array = afl.gegevens["spelers"]
		var u: Dictionary = await Hoofd.nu.vraag("kiesdier", {"spelers": spelers, "stil": kiezen, "blijft": true})
		if str(u.get("speler", "")) == "":
			_naar_titel()
			return
		afl.begin(str(u["speler"]), Hoofd.zaad())
	if not bool(Staat.verhaal.get("begonnen", false)) and not bool(Staat.verhaal.get("intro", false)) and Hoofd.bestaat("intro"): await _intro()
	var start: Dictionary = afl.gegevens["wereld"]["start"]
	if _is_uit():                                           # de pagina ging dicht tussen het feest en het slotbeeld
		await _einde()
		return
	if Staat.plek == "" or not Platen.plekken().has(Staat.plek): await naar(str(start["plek"]), str(start["staplek"]))
	else: await naar(Staat.plek, str(Staat.verhaal.get("staplek", "")))
	if not bool(Staat.verhaal.get("begonnen", false)):      # ook als het kind halverwege het begin de pagina sloot
		_diep += 1
		await _wacht(1300)                                  # eerst even zien waar je bent
		_diep -= 1
		await doe(start.get("dan", []))
		_onthoud("begonnen", true)
		_stil_s = WIP_NA - 12.0                             # het kind is nu vrij: het maatje laat gauw zien dat hij helpen kan
	elif afl.is_klaar():                                    # het verhaal is uit: het kind mag gewoon rondlopen
		var h := _hint()
		if not h.is_empty(): _zeg_los(h[0])
	else: _zeg_vast("welkomterug")

## Het filmpje, en dan leest het kind de naam van het verhaal voor: daarmee begint het. Pas daarna is het onthouden; wie eerder weggaat ziet
## de film nog eens.
func _intro() -> void:
	var g := {"speler": "", "titel": str(afl.gegevens["titel"]) + "!", "gezien": bool(Staat.instelling("film_gezien", false)),
		"wacht_op_oor": not bool(Staat.instelling("liever_tikken", false)) and Oor.nu in ["uit", "laadt"]}
	for s: Dictionary in afl.gegevens["spelers"]: if s["id"] == Staat.verhaal.get("speler", ""): g["speler"] = s["plaat"]
	var film: Scherm = await Hoofd.nu.ga("intro", g)
	var uit: Dictionary = film.get("uitkomst")              # hij kan al klaar zijn voor de overgang om is
	if uit.is_empty(): uit = await film.klaar
	Staat.stel_in("film_gezien", true)
	var u := await _blad("lezen", {"zinnen": [g["titel"]], "ids": ["%s_titel" % afl.id.replace("aflevering", "a")], "kop": "t_kop", "licht": true,
		"geduld": bool(uit.get("geduld", true))})
	_tel(str(u.get("hoe", "")), g["titel"])
	_onthoud("intro", true)

## Wat andere onderdelen van deze aflevering moeten weten.
func _zet_klaar() -> void:
	PratendPortret.figuren = afl.gegevens["figuren"]
	LeesRonde.vast = afl.gegevens["vast"]
	Geluid.stemmap = "res://verhaal/%s/stemmen/" % afl.id
	Stemmen.haal(afl.id)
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
	Hoofd.nu.ga("titel")
	Hoofd.nu.stop_verhaal()

# ------------------------------------------------------------------ een plek

func naar(plek: String, staplek := "", van := "") -> void:
	if not Platen.plekken().has(plek):
		_zeg_vast("dicht")
		return
	Staat.plek = plek
	Staat.zet("was:" + plek)
	_onthoud("staplek", staplek)
	var g := {"plek": plek, "dieren": afl.dieren(plek), "voorwerpen": afl.voorwerpen(plek), "toestanden": afl.toestanden(plek),
		"tikbaar": afl.tikbaar(plek), "namen": afl.namen(plek), "dicht": afl.dicht(plek), "maatje": _plaat_van(_maatje),
		"avond": afl.is_avond(), "ongelezen": _ongelezen(plek)}
	for s: Dictionary in afl.gegevens["spelers"]:
		if s["id"] == Staat.verhaal.get("speler", ""): g["speler"] = s["plaat"]
	if staplek != "": g["staplek"] = staplek
	if van != "": g["van"] = van
	_beelden = g["toestanden"].duplicate(true)
	_hier = g["dieren"]
	_nieuws("plek", plek)
	Geluid.muziek("feest" if g["dieren"].size() > 2 else "vanzelf")         # zoveel dieren bij elkaar: dat is het feest
	await Hoofd.nu.ga("wereld", g)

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
	paneel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paneel.voorwerp.connect(func(id: String) -> void: s.call("kies_voorwerp", id))
	paneel.kijk.connect(_op_kijk)
	paneel.hint.connect(_op_hint)
	paneel.kaart.connect(_op_kaart)
	paneel.boekje.connect(_op_boekje)
	paneel.menu.connect(_naar_titel)
	paneel.hoe.connect(_op_hoe)
	paneel.vast.connect(func(soort: String) -> void:
		_tik_nr += 1
		if _diep == 0: _zeg_vast(soort))
	s.connect("getikt", _op_ding)
	s.connect("dier_getikt", _op_dier)
	s.connect("gebruikt", _op_gebruikt)
	s.connect("gepakt", _op_gepakt)
	s.connect("uitgang", _op_uitgang)

## Zet wat er veranderd is in beeld. true = er was iets te zien.
func _ververs() -> bool:
	var w := _wereld()
	if w == null: return false
	var plek := Staat.plek
	var anders := false
	var t := afl.toestanden(plek)
	for ding: String in t:
		if _beelden.get(ding) == t[ding]: continue
		w.call("zet_beeld", ding, str(t[ding].get("beeld", "")), bool(t[ding].get("lus", false)))
		anders = true
	_beelden = t.duplicate(true)
	var g: Dictionary = w.get("gegevens")                   # de wereld leest deze lijsten bij elke tik
	g["tikbaar"] = afl.tikbaar(plek)
	g["dicht"] = afl.dicht(plek)
	g["ongelezen"] = _ongelezen(plek)
	for d: Dictionary in afl.dieren(plek):                  # het wolkje van wie uitgepraat is gaat weg
		var n: Node2D = w.call("dier", d["id"])
		if n != null and n.get("wacht_op_je") != d["wacht"]: n.call("zet_wolk", d["wacht"])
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
	for g: Array in gevolgen:                               # "loopt het kind weg, begin dan weer bij deze knoop": dat moet vaststaan voor het zover is
		if g[0] == "zet" and str(g[1]).begins_with("half:") and g.size() > 2 and str(g[2]) == _gesprek.get_slice(".", 1): _direct(g)
	for i in gevolgen.size():
		var g: Array = gevolgen[i]
		if i == 0 or gevolgen[i - 1][0] in BREEKT:
			for j in range(i, gevolgen.size()):
				if gevolgen[j][0] in BREEKT: break
				if gevolgen[j][0] in DIRECT: _direct(gevolgen[j])
			var lied: bool = i > 0 and gevolgen[i - 1][0] == "lees" and afl.leesding(str(gevolgen[i - 1][1])).get("soort", "") == "lied"
			if _ververs() and _rij.is_empty() and Hoofd.nu.blad() == null:       # eerst zien, dan pas praten
				Geluid.speel("gelukt")
				if lied: await _wind_op()
				else: await _wacht(700)
		match str(g[0]):
			"zeg": _rij.append_array(_zinnen(g.slice(1)))
			"kijk":
				if _gesprek != "": _rij.append_array(_zinnen(g.slice(1)))
				else: for z in _zinnen(g.slice(1)): _zeg_los(z)
			"waai":
				wind(float(g[1]) if g.size() > 1 else 1.0)
				await _duik(900 + int(900.0 * (float(g[1]) if g.size() > 1 else 1.0)))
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
				await naar(str(g[1]), str(g[2]) if g.size() > 2 else "")
				await _kijk_rond()
				if _met != "": _let_op(_met)
			"hint": _rij.append_array(_hint())
			"geluid": Geluid.speel(str(g[1]))
			"grapje":
				if not await _spreek(): return false
				if _wereld() != null: await _wereld().call("speel_grapje", str(g[1]).get_file())
			"wacht":
				if not await _spreek(): return false
				await _wacht(float(g[1]))
			_: if not g[0] in DIRECT: push_error("Verhaal: onbekend gevolg %s" % [g])
	return true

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
	_ververs()
	if _is_uit(): await _einde()
	else: _draai()

## Uit, en het slotbeeld is nog niet geweest. Daarna mag het kind in het dal blijven rondlopen.
func _is_uit() -> bool:
	return afl.is_klaar() and not Staat.heeft("zag:einde")

func _einde() -> void:
	_diep += 1                                              # vanaf hier telt geen tik meer
	Staat.rond_af()                                         # in het boek, een keer
	Staat.zet("zag:einde")
	_nieuws("einde", afl.id)
	if _wereld() != null: await _wacht(1200)                # nog even naar het feest kijken
	Geluid.muziek("feest")
	await Hoofd.nu.ga("einde", {"lintjes": Staat.aantal_lintjes(), "tekst": afl.gegevens["einde"].get("tekst", []), "speler": str(Staat.verhaal.get("speler", "")),
		"dader": afl.waarde("dader")})

# ------------------------------------------------------------------ praten en lezen

## Laat alles zien wat in de rij staat. true = uitgelezen, false = het kind ging weg.
func _spreek() -> bool:
	if _rij.is_empty(): return true
	if _gesprek == "" and _rij.size() == 1 and _rij[0]["wie"] == _maatje and _wereld() != null:       # een losse zin houdt niets op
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
	if _aansluit == Engine.get_process_frames(): g["stil"] = true
	if paneel != null and is_instance_valid(paneel): paneel.zet_tekst("")
	_tekst_nr += 1
	_begon_ms = 0
	if _gesprek != "" and bool(afl.gegevens["gesprekken"].get(_gesprek.get_slice(".", 0), {}).get("licht", false)): g["licht"] = true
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
	_met = str(afl.gegevens["gesprekken"][gesprek]["met"])
	_let_op(_met)
	while knoop != "" and knoop != "einde":
		_gesprek = gesprek + "." + knoop
		_nieuws("gesprek", _gesprek)
		knoop = await _knoop(gesprek, knoop)
	if knoop == "einde": await _spreek()
	_rij.clear()
	_gesprek = ""
	_met = vorige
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
		_nieuws("kaartje", "%s.%s.%s" % [gesprek, knoop, kaarten[i]["id"]])
		var c := afl.kies(gesprek, knoop, kaarten[i]["id"])
		_rij.append_array(_zinnen(c["zeg"]))
		if not await _voer(c["dan"]): return ""
		if str(c.get("naar", "")) != "": return str(c["naar"])
	return ""

func lees(id: String) -> void:
	await doe([["lees", id]])

## Het leesblad. Pas als alles gelezen is telt wat erna komt. false = weggegaan.
func _lees(id: String) -> bool:
	var d := afl.leesding(id)
	if d.is_empty(): return true
	var regels: Array = d["regels"]
	var g := {"id": id, "soort": d.get("soort", "bord"), "titel": d.get("titel", ""), "regels": regels, "voor": _zinnen(d.get("voor", [])), "na": _zinnen(d.get("na", [])),
		"wie": _maatje}
	_nieuws("lees", id)
	_lied = g["soort"] == "lied"
	if _lied: _let_op("")                                   # het toneel blijft staan: het gaat om de molen
	var u := await _blad("leesding", g)
	if _lied: _let_op(_met)
	_lied = false
	var hoe: Array = u.get("hoe", [])
	if hoe.is_empty(): return false
	Staat.zet("las:" + id)
	for i in mini(hoe.size(), regels.size()):
		var r: Variant = regels[i]
		_tel(str(hoe[i]), str(r["tekst"] if r is Dictionary else r[1]))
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

## Dit dier blijft zichtbaar boven het blad.
func _let_op(figuur: String) -> void:
	if _wereld() != null: _wereld().call("let_op", "maatje" if figuur == _maatje else figuur)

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
	Geluid.stem(z["id"])                                    # zonder stem is er alleen tekst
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
		if Oor.nu == "laadt" and not bool(Staat.instelling("liever_tikken", false)): _tikte = true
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
	if naam == "klaar" and _tikte:                          # tot nu toe moest het kind tikken; nu kan het lezen
		_tikte = false
		while not _vrij():
			await _wacht(500)
			if Hoofd.rust: return
		_zeg_vast("oorklaar")

func _process(delta: float) -> void:
	if not _vrij(): return
	_stil_s += delta
	if _stil_s >= WIP_NA:
		_stil_s = -INF                                      # een keer; daarna pas weer als er iets gebeurd is
		paneel.wip_maatje(true)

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
		return
	var nr := _tik_nr
	var gevolgen := afl.tik(Staat.plek, id)
	var los: bool = gevolgen.size() == 1 and gevolgen[0][0] in ["zeg", "kijk"] and _zinnen(gevolgen[0].slice(1)).size() == 1
	for g: Dictionary in Platen.plek(Staat.plek).get("grapjes", []): if g["id"] == id and str(g.get("zin", "")) != "": los = false
	if not los: await _grapje_af(id)
	if nr == _tik_nr and _diep == 0: await doe(gevolgen)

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
	if _diep > 0 or id == "speler": return
	if id == "maatje":
		if _maatje_gesprek() != "": await praat(_maatje_gesprek())
		return
	for d: Dictionary in _hier:
		if d["id"] != id: continue
		var gesprek := str(d.get("gesprek", ""))
		if gesprek != "" and afl.begin_knoop(gesprek) != "": await praat(gesprek)
		else: _juich(id)
		return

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
		_zeg_vast("lint")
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
		if r["open"] and Platen.plekken().has(doel): await naar(doel, "", Staat.plek)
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
	paneel.wip_maatje(false)
	_stil_s = 0.0
	await doe([["hint"]])

func _op_kaart() -> void:
	_tik_nr += 1
	if _diep > 0: return
	_diep += 1
	var u := await _blad("kaart", {"hier": Staat.plek})
	_diep -= 1
	var doel := str(u.get("plek", ""))
	if doel != "" and doel != Staat.plek: await naar(doel)

## Het lampje: voorlezen of tikken. Wat het kind kiest geldt vanaf de volgende zin.
func _op_hoe() -> void:
	_tik_nr += 1
	if _diep > 0: return
	_diep += 1
	await _blad("hoe", {})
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
	return {"aflevering": afl.id if afl != null else "", "lot": lot, "vlaggen": vlaggen, "tas": Staat.tas,
		"gesprek": _gesprek, "kaartjes": _kaartjes, "bezig": _diep > 0, "paneel": paneel.stand() if is_instance_valid(paneel) and paneel.is_inside_tree() else {}}
