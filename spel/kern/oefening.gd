# SPDX-License-Identifier: GPL-3.0-or-later
class_name Oefening
extends RefCounted
## De losse spelletjes, en wat het kind er al mee deed. Alleen dit bestand schrijft in Staat.boek["geoefend"]:
##   {"letters": {"r": {"hoofd": 2, "stip": 1, "over": 1, "dag": "2026-12-23"}}, "mutsen": {"4x7": {"zelf": 1, "hulp": 1, "dag": ...}}, "keer": {"mutsen": 3},
##    "lucht": ["vis", "sok", "pan"]}        (lucht = de laatste wolken die het kind schreef)
## Er staat nooit in wat er niet goed ging, hoe lang iets duurde of wat het oor verstond. Het kind ziet hier niets van; het spel kiest ermee wat er de volgende keer komt.
##   Oefening.lijst()                    elk spel uit elke schermen/<vorm>/los.json dat er is. Een nieuw spel is een map met een los.json, meer niet
##   Oefening.invoer("mutsen", in)       het hele `in` voor een vorm: dat van los.json, daarover wat het verhaal zegt, en "ging", "keer", "zaad" en "letters" van dit kind
##   Oefening.tel(u["gevonden"])         wat een vorm meldt: "mutsen/4x7/zelf" komt hier, de rest ("slee/wak") gaat naar het plakboek
##   await Oefening.uit("mutsen", in)    het spel is uit: tellen, en de eerste keer het cadeau. Geeft het nieuwe stuk, of ""
##   Oefening.regels()                   gewone zinnen voor het blad "Voor grote mensen"

const MAP := "res://schermen/"
const PAKKET := "p-spelletjes"
## Wie er praat en in geen aflevering woont.
const GASTEN := {"das": {"naam": "Rem"}, "haast": {"naam": "Haast"}, "vlug": {"naam": "Vlug"}, "draf": {"naam": "Draf"}, "buur": {"naam": "Een buur"}, "mier": {"naam": "Een mier"},
	"beestje": {"naam": "Een beestje"}, "slaper": {"naam": "Een gast"}, "strandgast": {"naam": "Een gast"}}
const NOG_NIET := "Dit spel ligt nog niet in mijn tas."
## Zo liggen ze op het blad. Wat een aflevering nodig heeft komt achteraan, en een spel dat hier niet staat ook.
const VOLGORDE := ["letterbord", "race", "stokken", "mutsen", "wolken", "treinen"]
const HOE_LETTER := ["hoofd", "stip", "over"]
const HOE := ["zelf", "hulp"]
const MET_LETTERS := ["letterbord"]          # die kiest de letter die het kind het minst schreef
## Wat je nog krijgt als je een spel vaker speelt: [vanaf zoveel keer, stuk, zin]. Het eerste cadeau van een los spelletje staat in zijn los.json; de spellen uit de verhalen
## (schermen/spelletjes/regels.gd) hebben alleen dit. Zo is alles wat er in de kleerkast als schaduw hangt ook echt te krijgen (test_oefening.gd kijkt dat na).
const MEER := {
	"letterbord": [[3, "bril", ["sp_meer_bril", "komma", "blij", "Een ronde bril. Nu zie jij elke letter."]], [5, "wenkbrauwen", ["sp_meer_wenkbrauwen", "komma", "neutraal", "Dikke wenkbrauwen. Zo kijkt een echte meester."]]],
	"slakken": [[3, "stippenschild", ["sp_meer_stippenschild", "komma", "blij", "Een schild met stippen. Dat kroop achter ons aan."]]],
	"stokken": [[3, "das", ["sp_meer_das", "flap", "blij", "Een das met strepen. Zo ziet post er netjes uit."]], [5, "rugzak", ["sp_meer_rugzak", "flap", "lacht", "Een rugzak! Er past net een stok in."]]],
	"mutsen": [[3, "strohoed", ["sp_meer_strohoed", "knol", "blij", "Een strohoed. Ik heb er één. Nu zijn het er twee."]], [5, "vlindervleugels", ["sp_meer_vlindervleugels", "knol", "neutraal", "Die lagen op de sla. Ik telde er twee."]]],
	"wolken": [[3, "kroon", ["sp_meer_kroon", "dommel", "blij", "Een kroon met sterren. Die viel zo naar beneden."]]],
	"draf": [[3, "ooglapje", ["sp_meer_ooglapje", "draf", "blij", "Een lapje voor je oog. Ik ren er zo mee!"]], [5, "piraat", ["sp_meer_piraat", "draf", "blij", "Die hoed lag op het strand. De piraat niet."]]],
	"treinen": [[3, "rodeneus", ["sp_meer_rodeneus", "das", "blij", "Een rode neus. Net de lamp van mijn trein."]]],
	"lijn": [[1, "raket", ["sp_meer_raket", "tjilp", "blij", "Van karton. Zelf gemaakt. Hij vliegt bijna. Ja ja."]]],
	"slee": [[1, "sjaal", ["sp_meer_sjaal", "dot", "neutraal", "Een sjaal. Van de berg af waait het."]], [3, "kraag", ["sp_meer_kraag", "dot", "neutraal", "Ik knipte een vlok. Hij is te groot. Dus een kraag."]]],
	"droom": [[1, "theemuts", ["sp_meer_theemuts", "komma", "lacht", "De theemuts van Bol. Hij slaapt, dus het mag."]], [3, "eierschaal", ["sp_meer_eierschaal", "komma", "neutraal", "Een halve schaal. De rest zit in het brood."]]],
	"schaap": [[1, "strik", ["sp_meer_strik", "komma", "blij", "Een strik! Die is voor wie het langst wacht."]]],
	"kring": [[1, "cape", ["sp_meer_cape", "komma", "neutraal", "Een mantel. Zo loop je als in een droom."]]],
	"koor": [[1, "vlinderdas", ["sp_meer_vlinderdas", "boem", "blij", "Wie met ons zingt, draagt een strik."]], [3, "kralen", ["sp_meer_kralen", "boem", "blij", "Een ketting. Net een rij druppels."]]],
	"stenen": [[1, "sleutel", ["sp_meer_sleutel", "komma", "denkt", "Een sleutel aan een touw. Waar past hij op?"]], [3, "paddenstoel", ["sp_meer_paddenstoel", "komma", "blij", "Hij groeide naast de put. Nu groeit hij op jou."]]]}
const UREN := {"heel": "hele uren", "half": "halve uren", "over": "kwart over", "voor": "kwart voor", "later": "een paar uur later"}

static var _lijst: Array[Dictionary] = []

# ------------------------------------------------------------------ welke spellen er zijn

static func lijst() -> Array[Dictionary]:
	if _lijst.is_empty():
		for vorm in DirAccess.get_directories_at(MAP):
			var pad := MAP + vorm + "/los.json"
			if not FileAccess.file_exists(pad): continue
			var l = JSON.parse_string(FileAccess.get_file_as_string(pad))
			if l is Array: for s: Dictionary in l: _lijst.append({"na": "", "in": {}, "hints": [], "cadeau": {}, "pakketten": []}.merged(s, true))
			else: push_error("Oefening: %s is geen goede lijst" % pad)
		var plaats := func(s: Dictionary) -> int: return (VOLGORDE.find(s["vorm"]) if s["vorm"] in VOLGORDE else 9) + (10 if s["na"] != "" else 0)
		_lijst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return plaats.call(a) < plaats.call(b))
	return _lijst

## Wat dit kind al mag: een spel dat iets van een aflevering verklapt wacht tot die uit is.
static func te_spelen() -> Array[Dictionary]:
	return lijst().filter(func(s: Dictionary) -> bool: return s["na"] == "" or not Staat.klaar_met(s["na"]).is_empty())

static func is_spelletje(vorm: String) -> bool:
	return lijst().any(func(s: Dictionary) -> bool: return s["vorm"] == vorm)

## De regel uit los.json die bij deze vorm hoort; {} = geen spelletje. De race heeft er twee, en `loop` zegt welke.
static func van(vorm: String, in_ := {}) -> Dictionary:
	var l := lijst().filter(func(s: Dictionary) -> bool: return s["vorm"] == vorm)
	for s: Dictionary in l: if s["in"].get("loop") == in_.get("loop"): return s
	return l[0] if not l.is_empty() else {}

static func hints(vorm: String, in_ := {}) -> Array:
	return van(vorm, in_).get("hints", []).map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})

## Haalt op wat een speelvorm nodig heeft, ook een die niet los te spelen is; is het er nog niet, dan pakt Komma zijn tas in. false = het lukt nu niet.
static func haal(vorm: String, in_ := {}) -> bool:
	var nodig: Array = Pakket.van_vorm(vorm) + van(vorm, in_).get("pakketten", [])
	return nodig.all(Pakket.open) or bool((await Hoofd.nu.vraag("ophalen", {"pakketten": nodig, "mis": NOG_NIET})).get("goed", false))

# ------------------------------------------------------------------ onthouden

static func invoer(vorm: String, in_ := {}) -> Dictionary:
	var s := van(vorm, in_)
	return in_ if s.is_empty() else s["in"].merged(in_, true).merged(_van_dit_kind(vorm, s["id"]))

static func _van_dit_kind(vorm: String, id: String) -> Dictionary:
	var w := _vak(vorm)
	var uit := {"ging": w.keys().filter(func(k: String) -> bool: return _aantal(w[k], "zelf") > 0), "keer": _aantal(_boek().get("keer"), id), "zaad": randi() % 1000000}
	if vorm in MET_LETTERS:
		var l := _vak("letters")
		uit["letters"] = {}
		for k: String in l: uit["letters"][k] = HOE_LETTER.reduce(func(som: int, h: String) -> int: return som + _aantal(l[k], h), 0)
	return uit

static func tel(gevonden: Array) -> void:
	var b := _boek()
	for v: String in gevonden:
		var d := v.split("/")
		var soort := d[0]
		if soort != "letters" and not is_spelletje(soort):
			Staat.vondst(v)
			continue
		if d.size() != 3 or not d[2] in (HOE_LETTER if soort == "letters" else HOE):
			push_error("Oefening: '%s' begrijp ik niet; zo hoort het: mutsen/4x7/zelf, letters/r/stip" % v)
			continue
		var vak := _vak(soort, b)
		var w: Dictionary = vak.get_or_add(d[1], {})
		w[d[2]] = _aantal(w, d[2]) + 1
		w["dag"] = Time.get_date_string_from_system()
		b[soort] = vak
		if soort == "wolken": b["lucht"] = (lucht(b).filter(func(x: String) -> bool: return x != d[1]) + [d[1]]).slice(-3)
	_bewaar(b)

static func uit(vorm: String, in_ := {}) -> String:
	var s := van(vorm, in_)
	return "" if s.is_empty() else await beloon(s["id"])

## Dit spel is weer een keer uit: tellen, en als er iets te krijgen valt een cadeau. Nooit twee tegelijk.
static func beloon(id: String) -> String:
	var b := _boek()
	var al: Dictionary = b["keer"] if b.get("keer") is Dictionary else {}
	al[id] = _aantal(al, id) + 1
	b["keer"] = al
	_bewaar(b)
	for c: Dictionary in cadeaus(id):
		if al[id] < int(c["vanaf"]) or not Kleren.geef(c["kleed"]): continue
		await Hoofd.nu.vraag("cadeau", c)
		return c["kleed"]
	return ""

## Zo vaak was dit spel al uit.
static func keer(id: String) -> int: return _aantal(_boek().get("keer"), id)

## Alles wat dit spel te geven heeft: [{"vanaf", "kleed", "zeg"}].
static func cadeaus(id: String) -> Array[Dictionary]:
	var uit_: Array[Dictionary] = []
	for s: Dictionary in lijst(): if s["id"] == id and str(s["cadeau"].get("kleed", "")) != "": uit_.append({"vanaf": 1}.merged(s["cadeau"]))
	for c: Array in MEER.get(id, []): uit_.append({"vanaf": c[0], "kleed": c[1], "zeg": c[2]})
	return uit_

## Is dit stuk bij een van de spelletjes te krijgen?
static func geeft(kleed: String) -> bool:
	return MEER.keys().any(func(id: String) -> bool: return cadeaus(id).any(func(c: Dictionary) -> bool: return c["kleed"] == kleed)) or lijst().any(func(s: Dictionary) -> bool: return s["cadeau"].get("kleed", "") == kleed)

## Zoveel zinnen las dit kind vandaag (Staat.tel_zin).
static func gelezen_vandaag() -> int:
	var d = Staat.boek.get("dagen", {}).get(Time.get_date_string_from_system(), {})
	return ["gelezen", "getikt", "vanzelf"].reduce(func(n: int, k: String) -> int: return n + _aantal(d, k), 0)

## De laatste drie wolken die dit kind schreef, de nieuwste achteraan.
static func lucht(b := _boek()) -> Array:
	var l = b.get("lucht")
	return l.filter(func(x: Variant) -> bool: return x is String) if l is Array else []

## De opslag kan van een ander toestel komen of stuk zijn: wat geen woordenboek is telt niet.
static func _boek() -> Dictionary:
	var b = Staat.boek.get("geoefend")
	return b if b is Dictionary else {}

static func _vak(soort: String, b := _boek()) -> Dictionary:
	var uit_ := {}
	var w = b.get(soort)
	if w is Dictionary: for k: String in w: if w[k] is Dictionary: uit_[k] = w[k]
	return uit_

static func _aantal(w: Variant, k: String) -> int:
	return maxi(0, int(w[k])) if w is Dictionary and (w.get(k) is int or w.get(k) is float) else 0

static func _bewaar(b: Dictionary) -> void:
	if b.is_empty(): return
	Staat.boek["geoefend"] = b
	Staat.boek = Staat.boek                                 # alleen een toewijzing bewaart

# ------------------------------------------------------------------ voor grote mensen

static func regels() -> Array[String]:
	var r: Array[String] = []
	var l := _vak("letters")
	var hoofd: Array = l.keys().filter(func(k: String) -> bool: return _aantal(l[k], "hoofd") > 0)
	var voorbeeld: Array = l.keys().filter(func(k: String) -> bool: return not k in hoofd)
	hoofd.sort()
	voorbeeld.sort()
	if not hoofd.is_empty(): r.append("Letters die uit het hoofd geschreven zijn: %s." % ", ".join(hoofd))
	if not voorbeeld.is_empty(): r.append("Letters die met een voorbeeld geschreven zijn: %s." % ", ".join(voorbeeld))
	var w: Array = _vak("wolken").keys()
	w.sort()
	if not w.is_empty(): r.append("Hele woorden: %s." % ", ".join(w))
	var m: Array = _vak("mutsen").keys()
	m.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	if not m.is_empty(): r.append("Keersommen: %s." % ", ".join(m.map(func(k: String) -> String: return k.replace("x", " x "))))
	var s: Array = _vak("stokken").keys().map(func(k: String) -> int: return int(k))
	s.sort_custom(func(a: int, b: int) -> bool: return absi(a) < absi(b))
	var stukken := []
	for q: Array in [[s.filter(func(n: int) -> bool: return n > 0), "verder"], [s.filter(func(n: int) -> bool: return n < 0), "terug"]]:
		if not q[0].is_empty(): stukken.append("%s %s" % [_rij(q[0].map(func(n: int) -> String: return str(absi(n)))), q[1]])
	if not stukken.is_empty(): r.append("Sprongen tot 100: %s." % ", ".join(stukken))
	var t := _vak("treinen")
	var uren := UREN.keys().filter(func(k: String) -> bool: return t.has(k)).map(func(k: String) -> String: return UREN[k])
	if not uren.is_empty(): r.append("Klok: %s." % _rij(uren))
	return r

static func _rij(l: Array) -> String:
	return str(l[0]) if l.size() == 1 else ", ".join(l.slice(0, -1)) + " en " + str(l[-1])
