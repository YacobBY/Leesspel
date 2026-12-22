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

signal vlag_veranderd(naam: String, waarde: Variant)
signal tas_veranderd()
signal instelling_veranderd(naam: String, waarde: Variant)

const VERSIE := 2
const DAGEN := 120                      ## zoveel dagen blijven in het boek

## Tests en gereedschap mogen een ander bestand kiezen.
var bestand := "user://spel.json"
var plek := "":
	set(w):
		if plek != w:
			plek = w
			_straks()
var vlaggen := {}
var tas: Array[String] = []
## Welk verhaal er loopt: {"aflevering", "speler", "zaad", "staplek"}; leeg = geen. Alleen een toewijzing bewaart vanzelf.
var verhaal := {}:
	set(w):
		verhaal = w
		_straks()
## Wat over verhalen heen blijft: {"klaar": {aflevering: {keer, daders, lintjes, dader, speler, laatste}}, "dagen": {datum: {gelezen, getikt, vanzelf,
## hulp, s, woorden}}, "hulpwoorden": {woord: keer}}. Er staat nooit in wat het oor verstond of miste.
var boek := {}:
	set(w):
		boek = w
		_straks()
var instellingen := {}

var _wacht := false

func _ready() -> void:
	laad()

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

## Alles vergeten, ook het boek. De instellingen blijven.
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

func als_tekst() -> String:
	return JSON.stringify({"versie": VERSIE, "plek": plek, "tas": tas, "vlaggen": vlaggen, "verhaal": verhaal, "boek": boek,
		"instellingen": instellingen})

## Neemt over wat leesbaar is en laat de rest zoals het was. Onleesbaar: false. Versie 1 had nog geen `verhaal` en `boek`.
func uit_tekst(tekst: String) -> bool:
	var json := JSON.new()
	if json.parse(tekst) != OK or not json.data is Dictionary: return false
	var d: Dictionary = _heel(json.data)
	vlaggen = _plat(d.get("vlaggen"))
	if d.get("instellingen") is Dictionary: instellingen = _plat(d["instellingen"], true)
	var w := _plat(d.get("verhaal"))
	for naam: String in ["klaar", "begonnen"]: if w.get(naam) is String: w.erase(naam)
	verhaal = w
	var b = d.get("boek")
	boek = b if b is Dictionary else {}
	for naam: String in ["klaar", "dagen", "hulpwoorden"]:
		if not boek.get(naam, {}) is Dictionary: boek.erase(naam)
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
	tas = []
	var t = d.get("tas")
	if t is Array:
		for x in t: tas.append(str(x))
	plek = str(d.get("plek", ""))
	return true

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
	if FileAccess.file_exists(bestand) and not uit_tekst(FileAccess.get_file_as_string(bestand)):
		push_warning("Staat: %s is onleesbaar, we beginnen opnieuw" % bestand)

## Eerst een nieuw bestand, dan pas op zijn plaats: een afgebroken bewaring maakt het oude niet stuk.
func bewaar() -> void:
	_wacht = false
	var f := FileAccess.open(bestand + ".nieuw", FileAccess.WRITE)
	if f == null:
		push_warning("Staat: bewaren lukt niet (%s)" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(als_tekst())
	f.close()
	DirAccess.rename_absolute(bestand + ".nieuw", bestand)

func _straks() -> void:
	if _wacht or not is_inside_tree(): return
	_wacht = true
	bewaar.call_deferred()
