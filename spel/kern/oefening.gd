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
	if s.is_empty(): return ""
	var b := _boek()
	var keer: Dictionary = b["keer"] if b.get("keer") is Dictionary else {}
	keer[s["id"]] = _aantal(keer, s["id"]) + 1
	b["keer"] = keer
	_bewaar(b)
	var stuk := str(s["cadeau"].get("kleed", ""))
	if stuk == "" or not Kleren.geef(stuk): return ""
	await Hoofd.nu.vraag("cadeau", s["cadeau"])
	return stuk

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
