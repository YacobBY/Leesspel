# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat het spel onthoudt: vlaggen van het verhaal, de tas, waar je bent, het boek voor later, en de instellingen. Alles is gewone JSON.
## Elke verandering wordt aan het eind van het beeld bewaard; een kind sluit de pagina op elk moment.
##
##   Staat.zet("kreeg_koek")            Staat.heeft("kreeg_koek")        Staat.waarde("aantal", 0)
##   Staat.pak("sleutel")               Staat.in_tas("sleutel")          Staat.leg_weg("sleutel")
##   Staat.stel_in("grote_letters", true)   Staat.instelling("grote_letters", false)
##   Staat.verhaal = {"aflevering": ...}
##   Staat.tel_zin("gelezen", 6, 4.2)   Staat.tel_hulp("zwengel")        voor het blad "Voor grote mensen"
##   Staat.rond_af(9)                   Staat.daders("aflevering1")      Staat.klaar_met("aflevering1")
##   Staat.grapje("markt/haan")         Staat.wissel("aflevering3")      Staat.geparkeerd()
##   Staat.map()                        de map van dit spel: geparkeerde verhalen (verhaal_<id>.json) en de foto's van het plakboek (plak/)

signal vlag_veranderd(naam: String, waarde: Variant)
signal tas_veranderd()
signal instelling_veranderd(naam: String, waarde: Variant)
signal bewaard()                        ## er is iets nieuws opgeschreven

const VERSIE := 3
const DAGEN := 120                      ## zoveel dagen blijven in het boek

## Tests en gereedschap mogen een ander bestand kiezen.
var bestand := "user://spel.json"        ## van het spel dat loopt; Spellen zegt welk
## Het spel staat nu in een ander raam open: hier wordt niets meer opgeschreven.
var dicht := false
## Van wie dit spel is: {"naam": "Sam"}, en "kopie": true zolang het een bewaarpunt is. Allebei mogen ontbreken.
var wie := {}:
	set(w):
		wie = w
		_straks()
var plek := "":
	set(w):
		if plek != w:
			plek = w
			_straks()
var vlaggen := {}
var tas: Array[String] = []
## Welk verhaal er loopt: {"aflevering", "speler", "zaad", "staplek", "intro" (de film is geweest), "begonnen", "klaar", "opnieuw" (het was al eens uit),
## "dal" (het klad van kern/dal.gd), "spel": {"id", "stand"} (een speelvorm die half is)}; leeg = geen. Alleen een toewijzing bewaart vanzelf.
var verhaal := {}:
	set(w):
		verhaal = w
		_straks()
## Wat over verhalen heen blijft: {"klaar": {aflevering: {keer, daders, lintjes, dader, speler, laatste}}, "dagen": {datum: {gelezen, getikt, vanzelf,
## hulp, s, woorden}}, "hulpwoorden": {woord: keer}, "speler": je dier, "dal": {naam: waarde} (kern/dal.gd), "grapjes": ["markt/haan"], "gevonden": ["slee/wak"], "staart": wat er
## aan de vlieger hangt, "kleren", "leven"}. Er staat nooit in wat het oor verstond of miste.
var boek := {}:
	set(w):
		boek = w
		_straks()
var instellingen := {}

var _wacht := false
var _geleend := {}                      ## het echte lopende verhaal, zolang er een spel uit een verhaal los gespeeld wordt
var _staat_er := ""                     ## wat er in het bestand staat

func _ready() -> void:
	bestand = Spellen.begin()
	laad()

func map() -> String:
	return bestand.get_base_dir().trim_suffix("/") + "/"

## Een ander spel. Alleen Spellen roept dit: die schreef eerst op wat hier liep.
func open_spel(naar: String) -> void:
	bestand = naar
	_geleend = {}
	wie = {}
	instellingen = {}
	wis_alles()
	laad()
	for naam: String in ["geluid", "dierengeluiden", "grote_letters"]: instelling_veranderd.emit(naam, instelling(naam, naam != "grote_letters"))
	tas_veranderd.emit()

## Is er een verhaal om in verder te gaan? Ook als het uit is: dan loopt het kind nog rond in het dal.
func bezig() -> bool:
	return plek != "" or not vlaggen.is_empty()

## Is het lopende verhaal uit?
func is_uit() -> bool:
	return bezig() and bool(verhaal.get("klaar", false))

func zet(naam: String, w: Variant = true) -> void:
	if vlaggen.has(naam) and typeof(vlaggen[naam]) == typeof(w) and vlaggen[naam] == w: return
	vlaggen[naam] = w
	_straks()
	vlag_veranderd.emit(naam, w)

func waarde(naam: String, anders: Variant = null) -> Variant:
	return vlaggen.get(naam, anders)

func heeft(naam: String) -> bool:
	var w: Variant = vlaggen.get(naam, false)
	return w != "" if w is String else bool(w)          # "ligt:" en "lot:" zijn tekst; bool() van tekst is een fout

func pak(ding: String) -> void:
	if tas.has(ding): return
	tas.append(ding)
	_straks()
	tas_veranderd.emit()

func leg_weg(ding: String) -> void:
	if not tas.has(ding): return
	tas.erase(ding)
	_straks()
	tas_veranderd.emit()

func in_tas(ding: String) -> bool:
	return tas.has(ding)

func stel_in(naam: String, w: Variant) -> void:
	instellingen[naam] = w
	_straks()
	instelling_veranderd.emit(naam, w)

func instelling(naam: String, anders: Variant = null) -> Variant:
	return instellingen.get(naam, anders)

## Telt op bij vandaag, voor het blad voor ouders: "gelezen", "getikt", "vanzelf", "hulp" of "s".
func tel(dag_veld: String, n := 1) -> void:
	var dagen: Dictionary = boek.get_or_add("dagen", {})
	var dag: Dictionary = dagen.get_or_add(Time.get_date_string_from_system(), {})
	dag[dag_veld] = int(dag.get(dag_veld, 0)) + n
	if dagen.size() > DAGEN:
		var oudst: Array = dagen.keys()
		oudst.sort()
		dagen.erase(oudst[0])
	_straks()

## Een zin is af. `hoe` = "gelezen", "getikt" of "vanzelf"; bij "gelezen" tellen ook de woorden en hoe lang het lezen duurde (s).
func tel_zin(hoe: String, woorden := 0, s := 0.0) -> void:
	tel(hoe)
	if hoe != "gelezen": return
	tel("woorden", woorden)
	tel("s", roundi(s))

## Het kind tikte op een woord om het te horen.
func tel_hulp(woord: String) -> void:
	tel("hulp")
	woord = woord.to_lower().strip_edges().rstrip(".,!?:;\"'").lstrip("\"'")
	if woord == "": return
	var h: Dictionary = boek.get_or_add("hulpwoorden", {})
	h[woord] = int(h.get(woord, 0)) + 1

## Het lopende verhaal is uit: zet het in het boek. Telt een verhaal maar een keer, hoe vaak je dit ook roept.
## Zonder `lintjes` telt het de vlaggen "lint:<plek>".
func rond_af(lintjes := -1) -> void:
	var id := str(verhaal.get("aflevering", ""))
	if id == "" or bool(verhaal.get("klaar", false)): return
	if lintjes < 0: lintjes = aantal_lintjes()
	verhaal["klaar"] = true
	var k: Dictionary = boek.get_or_add("klaar", {}).get_or_add(id, {})
	k["keer"] = int(k.get("keer", 0)) + 1
	k["lintjes"] = maxi(int(k.get("lintjes", 0)), lintjes)
	k["speler"] = str(verhaal.get("speler", ""))
	k["dader"] = str(waarde("lot:dader", ""))
	k["laatste"] = {}                                   # de loting van nu: Aflevering.begin() kiest de volgende keer iets anders
	for v: String in vlaggen: if v.begins_with("lot:"): k["laatste"][v.substr(4)] = vlaggen[v]
	var wie: Array = k.get_or_add("daders", [])
	if k["dader"] != "" and not wie.has(k["dader"]): wie.append(k["dader"])
	if id == "aflevering1": Dal.neem_over(self, true)       # wie het was en of je lid bent, onthoudt het dal
	_straks()

func aantal_lintjes() -> int:
	return vlaggen.keys().filter(func(v: String) -> bool: return v.begins_with("lint:") and heeft(v)).size()

## {"keer", "daders", "lintjes", "dader", "speler", "laatste"} van een verhaal dat al eens uit was; {} als dat nog niet zo is.
func klaar_met(aflevering: String) -> Dictionary:
	var alle = boek.get("klaar", {})
	var k = alle.get(aflevering, {}) if alle is Dictionary else {}
	return k if k is Dictionary else {}

## Wie het kind al vond. Voor `Aflevering.loot`: die komen liever niet nog eens.
func daders(aflevering: String) -> Array:
	var d = klaar_met(aflevering).get("daders", [])
	return d if d is Array else []

## Een klikgrapje is gevonden: "markt/haan". true = voor het eerst.
func grapje(id: String) -> bool:
	return _bij("grapjes", id)

## Iets dat het kind in een speelvorm vond, voor een vakje in het plakboek: "slee/wak".
func vondst(id: String) -> bool:
	return _bij("gevonden", id)

## Iets aan de staart van de vlieger. Er hangt maar een blad: speelt het kind nog eens met een andere kleur, dan beslist de bladzij die blijft (Dal.rond_af).
func staart(ding: String) -> bool:
	if ding.begins_with("blad_") and boek.get("staart") is Array and boek["staart"].any(func(s: Variant) -> bool: return str(s).begins_with("blad_")): return false
	return _bij("staart", ding)

func _bij(lijst: String, id: String) -> bool:
	if not boek.get(lijst) is Array: boek[lijst] = []
	if boek[lijst].has(id): return false
	boek[lijst].append(id)
	_straks()
	return true

# ------------------------------------------------------------------ meer verhalen naast elkaar

func _parkeerplek(id: String) -> String: return map() + "verhaal_%s.json" % id

## De afleveringen die half (of uit) aan de kant staan, zonder die nu loopt.
func geparkeerd() -> Array[String]:
	var uit: Array[String] = []
	for f in DirAccess.get_files_at(map()):
		if f.begins_with("verhaal_") and f.ends_with(".json") and f != "verhaal_%s.json" % verhaal.get("aflevering", ""): uit.append(f.trim_prefix("verhaal_").trim_suffix(".json"))
	return uit

## Zet het lopende verhaal aan de kant en ga naar `id`. true = daar lag er een klaar, het kind gaat verder; false = een nieuw verhaal (`verhaal` is dan
## {"aflevering": id}). Lukt het parkeren niet (het toestel is vol), dan verandert er niets: `verhaal["aflevering"]` is dan nog het oude.
func wissel(id: String) -> bool:
	var nu := str(verhaal.get("aflevering", ""))
	if nu == id and bezig(): return true
	if nu != "" and nu != id and bezig() and not Spellen.schrijf(_parkeerplek(nu), JSON.stringify({"plek": plek, "tas": tas, "vlaggen": vlaggen, "verhaal": verhaal})): return false
	var d := _ligt_er(id)
	begin_opnieuw()
	verhaal = {"aflevering": id}
	if d.is_empty(): return false
	_verhaal_uit(d)
	_straks()
	tas_veranderd.emit()
	return true

## Het verhaal dat daar geparkeerd staat; {} = geen, of niet te lezen.
func _ligt_er(id: String) -> Dictionary:
	var json := JSON.new()
	if not FileAccess.file_exists(_parkeerplek(id)) or json.parse(FileAccess.get_file_as_string(_parkeerplek(id))) != OK or not json.data is Dictionary: return {}
	var d: Dictionary = _heel(json.data)
	return d if d.get("verhaal") is Dictionary and d["verhaal"].get("aflevering") == id and str(d["verhaal"].get("speler", "")) != "" else {}

## Alles vergeten, ook het boek (en dus het dal). De instellingen blijven.
func wis_alles() -> void:
	boek = {}
	begin_opnieuw()

## Een nieuw verhaal. Het boek en de instellingen blijven.
func begin_opnieuw() -> void:
	vlaggen = {}
	tas = []
	plek = ""
	verhaal = {}
	_straks()
	tas_veranderd.emit()

## Leg het lopende verhaal opzij en begin met een lege stand, om een spel uit een verhaal los te spelen (Verhaal.speel_los). Opgeschreven wordt steeds het
## echte verhaal: ook wie midden in zo'n spel de pagina sluit is niets kwijt. Het boek loopt gewoon door.
func leen() -> void:
	if _geleend.is_empty(): _geleend = {"plek": plek, "tas": tas.duplicate(), "vlaggen": vlaggen.duplicate(true), "verhaal": verhaal.duplicate(true)}
	begin_opnieuw()

func geef_terug() -> void:
	if _geleend.is_empty(): return
	var g := _geleend
	_geleend = {}
	vlaggen = g["vlaggen"]
	tas = g["tas"]
	verhaal = g["verhaal"]
	plek = g["plek"]
	_straks()
	tas_veranderd.emit()

## Zette dit kind `vlag` al in dat verhaal? Ook als het uit is, of aan de kant staat.
func kwam_tot(id: String, vlag: String) -> bool:
	if not klaar_met(id).is_empty(): return true
	if verhaal.get("aflevering", "") == id: return heeft(vlag)
	var v = _ligt_er(id).get("vlaggen")
	return v is Dictionary and v.get(vlag) is bool and v[vlag]

func als_tekst() -> String:
	var nu := _geleend if not _geleend.is_empty() else {"plek": plek, "tas": tas, "vlaggen": vlaggen, "verhaal": verhaal}
	return JSON.stringify({"versie": VERSIE, "voorlezen": true, "wie": wie, "plek": nu["plek"], "tas": nu["tas"], "vlaggen": nu["vlaggen"], "verhaal": nu["verhaal"], "boek": boek,
		"instellingen": instellingen})

## Neemt over wat leesbaar is en laat de rest zoals het was. Onleesbaar: false. Versie 1 had nog geen `verhaal` en `boek`.
func uit_tekst(tekst: String) -> bool:
	var json := JSON.new()
	if json.parse(tekst) != OK or not json.data is Dictionary: return false
	var d: Dictionary = _heel(json.data)
	if d.get("instellingen") is Dictionary: instellingen = _plat(d["instellingen"], true)
	if not d.has("voorlezen"): instellingen.erase("liever_tikken")        # van voor voorlezen gewoon was: toen koos het kind dit zelf. Een keer terug, daarna blijft het zoals een groot mens het zet
	wie = _plat(d.get("wie"))
	if not wie.get("naam", "") is String: wie.erase("naam")
	_verhaal_uit(d)
	var b = d.get("boek")
	boek = b if b is Dictionary else {}
	for naam: String in ["klaar", "dagen", "hulpwoorden", "dal"]:
		if not boek.get(naam, {}) is Dictionary: boek.erase(naam)
	for naam: String in ["grapjes", "gevonden", "staart"]: if not boek.get(naam, []) is Array: boek.erase(naam)
	if not boek.get("speler", "") is String: boek.erase("speler")
	for id in boek.get("klaar", {}).keys():
		var k = boek["klaar"][id]
		if not k is Dictionary:
			boek["klaar"].erase(id)
			continue
		if k.has("lot"):                                    # zo heette `laatste` eerst; Aflevering zocht het daar niet
			k.get_or_add("laatste", k["lot"])
			k.erase("lot")
		for naam: String in k.keys():
			if naam == "daders" and k[naam] is Array or naam == "laatste" and k[naam] is Dictionary: continue
			if k[naam] is Array or k[naam] is Dictionary or k[naam] == null or naam in ["daders", "laatste"]: k.erase(naam)
	for dag in boek.get("dagen", {}).keys():
		if boek["dagen"][dag] is Dictionary: boek["dagen"][dag] = _plat(boek["dagen"][dag], true)
		else: boek["dagen"].erase(dag)
	if boek.has("hulpwoorden"): boek["hulpwoorden"] = _plat(boek["hulpwoorden"], true)
	Dal.neem_over(self)
	return true

## Het lopende verhaal: plek, tas, vlaggen en `verhaal`.
func _verhaal_uit(d: Dictionary) -> void:
	vlaggen = _plat(d.get("vlaggen"))
	var bron: Dictionary = d["verhaal"] if d.get("verhaal") is Dictionary else {}
	var w := _plat(bron)
	for naam: String in ["klaar", "begonnen", "intro", "opnieuw"]: if w.get(naam) is String: w.erase(naam)
	for naam: String in ["dal", "spel"]: w.erase(naam)
	if bron.get("dal") is Dictionary: w["dal"] = _plat(bron["dal"])
	if bron.get("spel") is Dictionary and bron["spel"].get("id") is String and bron["spel"].get("stand", {}) is Dictionary: w["spel"] = bron["spel"]
	verhaal = w
	tas = []
	var t = d.get("tas")
	if t is Array:
		for x in t: tas.append(str(x))
	plek = str(d.get("plek", ""))

## Alleen losse waarden: een lijst of niets op zo'n plaats komt uit een kapotte opslag, en bool() van een lijst is een fout.
static func _plat(w: Variant, zonder_tekst := false) -> Dictionary:
	var uit := {}
	if w is Dictionary:
		for k in w: if w[k] is bool or w[k] is int or w[k] is float or w[k] is String and not zonder_tekst: uit[k] = w[k]
	return uit

## JSON kent alleen kommagetallen; een heel getal wordt hier weer een int, dan is 3 overal gewoon 3.
static func _heel(w: Variant) -> Variant:
	if w is float and is_finite(w) and w == floorf(w) and absf(w) < 9.0e15: return int(w)
	if w is Array: return w.map(_heel)
	if w is Dictionary: for k in w: w[k] = _heel(w[k])
	return w

func laad() -> void:
	_staat_er = ""
	if not FileAccess.file_exists(bestand): return
	if uit_tekst(FileAccess.get_file_as_string(bestand)): _staat_er = als_tekst()
	else: push_warning("Staat: %s is onleesbaar, we beginnen opnieuw" % bestand)

## Eerst een nieuw bestand, dan pas op zijn plaats: een afgebroken bewaring maakt het oude niet stuk. false = het lukte niet.
func bewaar(ook_hetzelfde := false) -> bool:
	_wacht = false
	var tekst := als_tekst()
	if tekst == _staat_er and not ook_hetzelfde: return true
	if not Spellen.schrijf(bestand, tekst): return false
	_staat_er = tekst
	if self == Staat:
		Spellen.bij()
		bewaard.emit()
	return true

func _straks() -> void:
	if _wacht or not is_inside_tree(): return
	_wacht = true
	bewaar.call_deferred()
