# SPDX-License-Identifier: GPL-3.0-or-later
class_name Spellen
extends RefCounted
## Meer spellen naast elkaar op een toestel. Elk spel heeft een eigen map, user://spellen/<id>/, met spel.json erin (dat is Staat) en wat het
## verhaal er verder in legt (Staat.map()). index.json zegt welk spel loopt (`nu`) en houdt per spel een regel bij voor het blad "Mijn spellen".
##   Spellen.lijst()                 [{id, nu, naam, kopie, dier, draagt, aflevering, plek, lintjes, uit, leeg, stuk, wanneer}], dat van nu voorop
##   Spellen.nieuw("Sam")            een nieuw spel ernaast, en erin        Spellen.kies(id)        verder in een ander spel
##   Spellen.kopieer(id)             een bewaarpunt: zet je er zelf in verder, dan is het weer een gewoon spel
##   Spellen.gooi_weg(id)            naar de bak; daar blijven er BAK liggen   Spellen.zet_terug(id)   Spellen.leeg_bak()
##   Spellen.als_bestand([id])       alles in een tekst   Spellen.uit_bestand(tekst)   Spellen.zet_erbij(...)
##   Spellen.schrijf(pad, tekst)     zo schrijft alles wat in Staat.map() komt: naast het oude, dan omdopen; false = het lukt niet
##   await Spellen.zeker(id)         staat dat spel nu echt op het toestel? In de browser kan dat pas na het schrijven mislukken (vol)
##
## Niets raakt kwijt: eerst staat het nieuwe er, dan pas wisselt de index; elk bestand wordt naast het oude geschreven en dan pas omgedoopt; en is de
## index weg of kapot, dan vertellen de mappen zelf welke spellen er zijn. Het spel van voor er meer konden zijn (user://spel.json) wordt een keer
## overgenomen en blijft als kopie staan.

class Sein extends RefCounted:
	signal vol(is_vol: bool)            ## bewaren lukt niet meer, of juist weer wel
	signal ligt(nr: int, ja: bool)      ## het antwoord van de pagina op zeker()

const HOOGSTENS := 8
const BAK := 8                          ## zoveel weggegooide spellen blijven nog liggen
const LETTERS := 10                     ## van een naam
const VERSIE := 1
const GROOTST := 32 << 20               ## een bestand met spellen; ook met foto's erin blijft het daar ver onder
const DAGEN := ["zondag", "maandag", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag"]
const MAANDEN := ["januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september", "oktober", "november", "december"]
const VAN_HET_TOESTEL := ["geluid", "dierengeluiden", "stemmen", "gewone_stem", "achtergrond", "muziek", "mic_gevraagd"]      ## een nieuw spel neemt deze instellingen over

static var wortel := "user://spellen/"           ## proeven kiezen een eigen map
static var oud := "user://spel.json"
static var nu := ""
static var sein := Sein.new()
static var vol := false:
	set(w):
		if vol == w: return
		vol = w
		sein.vol.emit(w)
static var _alle := {}                           ## id -> regel, ook wat in de bak ligt (dan staat er `weg`: wanneer)
static var _vraag_nr := 0

static func map(id: String) -> String: return wortel + id + "/"
static func bestand(id: String) -> String: return map(id) + "spel.json"

# ------------------------------------------------------------------ beginnen

## Welk bestand is van het spel dat loopt? Staat roept dit een keer, bij het begin.
static func begin() -> String:
	if not Brug.bericht.is_connected(_van_pagina): Brug.bericht.connect(_van_pagina)
	vol = OS.has_feature("web") and not OS.is_userfs_persistent()
	var wist := _lees_index()
	var er := {}
	if DirAccess.dir_exists_absolute(wortel):
		for id in DirAccess.get_directories_at(wortel):       # een map zonder spel.json is een kopie die nooit afkwam: die telt niet
			if FileAccess.file_exists(bestand(id)) or FileAccess.file_exists(bestand(id) + ".nieuw"): er[id] = true
	for id: String in _alle.keys(): if not er.has(id): _alle.erase(id)
	for id: String in er: if not _alle.has(id): _alle[id] = _regel_uit(_lees(id), FileAccess.get_modified_time(bestand(id)))
	while not nu in _speelbaar() or not _heel(nu):
		if not _speelbaar().is_empty():
			nu = _speelbaar()[0]
			continue
		var t := _lees_pad(oud) if not wist and _levend().is_empty() else ""
		if t == "":
			nu = _leg_neer("", {})
			if nu == "": return oud                              # hier valt niets te schrijven
			break
		# Het spel van vroeger. Breekt dit af, dan gaat het de volgende keer opnieuw, in dezelfde map. Lukt het niet, dan spelen we in het oude verder.
		if not schrijf(bestand("eerste"), t) or _lees("eerste") != t: return oud
		_alle["eerste"] = _regel_uit(t, FileAccess.get_modified_time(oud))
		nu = "eerste"
	_neem_later()
	_schrijf_index()
	return bestand(nu)

## Een raam met een oude versie speelde nog door nadat deze alles overnam; web/bewaar.js zag dat en legde het klaar. Dat komt erbij. Is er in het
## overgenomen spel nog niets gebeurd, dan komt het daarvoor in de plaats, en ligt het vorige in de bak.
static func _neem_later() -> void:
	var pad := oud + ".later"
	var d := _woorden(_tekst(pad))
	var r := _regel_uit(_tekst(pad), int(Time.get_unix_time_from_system()))
	if not d.is_empty() and not r["stuk"] and not r["leeg"] and not _levend().any(func(a: String) -> bool: return _zelfde(_woorden(_lees(a)), d)):
		var vorig := _woorden(_lees_pad(oud))
		var id := _verse_id()
		var weg := _levend().filter(func(a: String) -> bool: return not _alle[a]["kopie"] and not vorig.is_empty() and _zelfde(_woorden(_lees(a)), vorig))
		for a: String in weg: _alle[a]["weg"] = _nu_in_bak()
		if naam_van(r) != vrije_naam(naam_van(r)): d["wie"] = {"naam": vrije_naam(naam_van(r))}
		if not schrijf(bestand(id), JSON.stringify(d)):
			for a: String in weg: _alle[a].erase("weg")
			return
		_alle[id] = _regel_uit(JSON.stringify(d), r["wanneer"])
		if _alle[nu]["leeg"] and _alle[nu]["naam"] == "": _wis_map(nu)
		if not nu in _levend(): nu = id
		schrijf(oud, _tekst(pad))
	if FileAccess.file_exists(pad): DirAccess.remove_absolute(pad)

## Is dit spel te lezen? Zo niet, dan blijft het liggen zoals het is, en komt het zo in de lijst.
static func _heel(id: String) -> bool:
	if _woorden(_tekst(bestand(id))).is_empty():
		if _lees(id) == "": _alle[id]["stuk"] = true
		else: DirAccess.rename_absolute(bestand(id) + ".nieuw", bestand(id))
	return not _alle[id]["stuk"]

static func _lees_index() -> bool:
	_alle = {}
	nu = ""
	var d := _woorden(_tekst(wortel + "index.json"))
	if not d.get("spellen") is Dictionary: return false
	for id in d["spellen"]: if d["spellen"][id] is Dictionary and _goede_id(str(id)): _alle[str(id)] = _nette_regel(d["spellen"][id])
	nu = str(d.get("nu", ""))
	return true

static func _schrijf_index() -> bool:
	return schrijf(wortel + "index.json", JSON.stringify({"versie": VERSIE, "nu": nu, "spellen": _alle}, " "))

# ------------------------------------------------------------------ wat er is

## Wat niet in de bak ligt, het laatst gespeelde eerst.
static func _levend(stuk_ook := false) -> Array:
	var ids := _alle.keys().filter(func(id: String) -> bool: return not _alle[id].has("weg") and (stuk_ook or not _alle[id]["stuk"]))
	ids.sort_custom(func(a: String, b: String) -> bool: return _alle[a]["wanneer"] > _alle[b]["wanneer"] if _alle[a]["wanneer"] != _alle[b]["wanneer"] else a < b)
	return ids

## Kan dit toestel het spelen? Een spel uit een nieuwere versie, of met een verhaal dat hier niet is, blijft liggen zoals het is.
static func hier(r: Dictionary) -> bool:
	return not r["stuk"] and r["versie"] <= Staat.VERSIE and (r["aflevering"] == "" or Aflevering.lijst(true).any(func(a: Dictionary) -> bool: return a["id"] == r["aflevering"]))

## Waar het vanzelf in verder mag gaan. Niet in een kopie: die moet blijven zoals hij is tot het kind er zelf voor kiest.
static func _speelbaar() -> Array:
	return _levend().filter(func(id: String) -> bool: return hier(_alle[id]) and not _alle[id]["kopie"])

## Een leeg spel zonder naam staat er niet bij: daar valt niets aan te kiezen.
static func lijst() -> Array[Dictionary]:
	if _alle.has(nu): _alle[nu] = _regel_nu()
	var ids := _levend(true).filter(func(id: String) -> bool: return not _alle[id]["leeg"] or _alle[id]["naam"] != "" or _alle[id]["stuk"])
	if nu in ids:
		ids.erase(nu)
		ids.push_front(nu)
	return _als_lijst(ids)

## Is er nog een ander spel dan dat van nu?
static func te_kiezen() -> bool:
	return lijst().any(func(r: Dictionary) -> bool: return not r["nu"])

static func bak() -> Array[Dictionary]:
	var ids := _alle.keys().filter(func(id: String) -> bool: return _alle[id].has("weg"))
	ids.sort_custom(func(a: String, b: String) -> bool: return _alle[a]["weg"] > _alle[b]["weg"])
	return _als_lijst(ids)

static func _als_lijst(ids: Array) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for id: String in ids: uit.append(_alle[id].merged({"id": id, "nu": id == nu}))
	return uit

static func is_vol() -> bool: return lijst().size() >= HOOGSTENS

## Zo heet het voor het kind: zijn naam, en anders het dier.
static func naam_van(r: Dictionary) -> String:
	if str(r.get("naam", "")) != "": return r["naam"]
	return str(r.get("dier", "")).capitalize() if str(r.get("dier", "")) != "" else "Nieuw spel"

## Een plaats op de kaart, of hoe het ermee staat.
static func waar(r: Dictionary) -> String:
	if r["stuk"]: return "Ik kan dit niet lezen."
	if not hier(r): return "Nog niet hier."
	if r["uit"]: return "Het verhaal is uit."
	if r["plek"] == "": return "Nog niet begonnen."
	var naam := str(Platen.plekken().get(r["plek"], {}).get("naam", "Klaverdal"))      # een plek die er niet is: het spel begint daar straks op de markt
	var alle := Aflevering.lijst(true)
	if alle.size() < 2: return naam
	for a: Dictionary in alle: if a["id"] == r["aflevering"]: return str(a["titel"])
	return naam

## "vandaag", "gisteren", "zaterdag", en verder terug "3 december".
static func dag_van(unix: int, nu_unix := int(Time.get_unix_time_from_system()), zone := int(Time.get_time_zone_from_system()["bias"])) -> String:
	var dag := floori((unix + zone * 60) / 86400.0)
	var terug := floori((nu_unix + zone * 60) / 86400.0) - dag
	var d := Time.get_datetime_dict_from_unix_time(dag * 86400)
	if terug <= 0: return "vandaag"
	if terug == 1: return "gisteren"
	return DAGEN[d["weekday"]] if terug < 7 else "%d %s" % [d["day"], MAANDEN[d["month"] - 1]]

# ------------------------------------------------------------------ de regel van een spel

## Staat bewaarde zich: hoort er iets anders in het overzicht? Anders hoeft de index niet elke keer mee.
static func bij() -> void:
	if not _alle.has(nu): return
	var r := _regel_nu(int(Time.get_unix_time_from_system()))
	var was: Dictionary = _alle[nu]
	if r["wanneer"] - was["wanneer"] < 300 and r.merged({"wanneer": 0}, true) == was.merged({"wanneer": 0}, true): return
	_alle[nu] = r
	_schrijf_index()

static func _regel_nu(wanneer := -1) -> Dictionary:
	return _regel(Staat, wanneer if wanneer >= 0 else int(_alle[nu]["wanneer"]))

static func _regel(s: Node, wanneer: int) -> Dictionary:
	var kleren = s.boek.get("kleren")
	var draagt = kleren.get("draagt") if kleren is Dictionary else null
	return _nette_regel({"naam": s.wie.get("naam", ""), "kopie": s.wie.get("kopie", false), "dier": s.verhaal.get("speler", ""), "draagt": draagt.get("speler") if draagt is Dictionary else null,
		"aflevering": s.verhaal.get("aflevering", ""), "plek": s.plek, "lintjes": s.aantal_lintjes(), "uit": s.is_uit(), "leeg": not s.bezig() and s.boek.is_empty(), "wanneer": wanneer, "versie": s.VERSIE})

static func _regel_uit(tekst: String, wanneer: int) -> Dictionary:
	var s: Node = (load("res://kern/staat.gd") as GDScript).new()
	var goed: bool = not _woorden(tekst).is_empty() and s.uit_tekst(tekst)
	var r := _regel(s, wanneer)
	r["stuk"] = not goed
	if _woorden(tekst).get("versie") is int: r["versie"] = _woorden(tekst)["versie"]
	s.free()
	return r

## Alleen wat erin hoort, elk van zijn eigen soort: een index kan ook half kapot zijn.
static func _nette_regel(d: Dictionary) -> Dictionary:
	var uit := {}
	for k: String in ["naam", "dier", "aflevering", "plek"]: uit[k] = d[k] if d.get(k) is String else ""
	for k: String in ["kopie", "uit", "leeg", "stuk"]: uit[k] = d[k] if d.get(k) is bool else false
	uit["naam"] = nette_naam(uit["naam"])
	for k: String in ["lintjes", "wanneer", "versie"]: uit[k] = int(d[k]) if d.get(k) is int or d.get(k) is float else 0
	if d.get("weg") is int or d.get("weg") is float: uit["weg"] = int(d["weg"])
	if d.get("draagt") is Dictionary:                        # anders koos het kind nog nooit iets, en draagt het dier zijn gewone kleren
		uit["draagt"] = {}
		for s in d["draagt"]: if d["draagt"][s] is String: uit["draagt"][str(s)] = d["draagt"][s]
	return uit

# ------------------------------------------------------------------ wisselen

static func kies(id: String) -> bool:
	if not id in _levend() or not hier(_alle[id]): return false
	if id != nu:
		if not _heel(id) or not Staat.bewaar(): return false
		_ruim_leeg()
		_wissel(id)
	if Staat.wie.has("kopie"):                                # je speelt er nu in: dan is het geen bewaarpunt meer
		Staat.wie.erase("kopie")
		Staat.wie = Staat.wie
	return true

## Een nieuw spel, en erin. "" als er geen meer bij kan. Is dit spel zelf nog leeg en van niemand, dan krijgt dat de naam.
static func nieuw(naam: String) -> String:
	naam = vrije_naam(naam)
	if _is_vers():
		Staat.wie = {"naam": naam} if naam != "" else {}
		Staat.bewaar()
		return nu
	if is_vol() or not Staat.bewaar(): return ""
	var inst := {}
	for k: String in VAN_HET_TOESTEL: if Staat.instellingen.has(k): inst[k] = Staat.instellingen[k]
	var id := _leg_neer(naam, inst)
	if id != "": _wissel(id)
	return id

## Hetzelfde spel nog eens, om te laten staan zoals het nu is.
static func kopieer(id: String, naar_bak := false) -> String:
	if not _alle.has(id) or _alle[id]["stuk"] or not naar_bak and is_vol() or id == nu and not Staat.bewaar(): return ""
	var d := _woorden(_lees(id))
	var nieuw_id := _verse_id()
	if d.is_empty() or not _kopieer_map(map(id), map(nieuw_id)): return ""
	var wie: Dictionary = d["wie"] if d.get("wie") is Dictionary else {}
	if not naar_bak: wie = {"naam": vrije_naam(naam_van(_alle[id])), "kopie": true}
	d["wie"] = wie
	if not schrijf(bestand(nieuw_id), JSON.stringify(d)): return ""
	_alle[nieuw_id] = _regel_uit(JSON.stringify(d), int(Time.get_unix_time_from_system()))
	if naar_bak: _alle[nieuw_id]["weg"] = _nu_in_bak()
	_schrijf_index()
	_ruim_bak()
	return nieuw_id

static func noem(id: String, naam: String) -> void:
	naam = vrije_naam(naam, id)
	if id == nu:
		Staat.wie["naam"] = naam
		Staat.wie = Staat.wie
		Staat.bewaar()
		return
	var d := _woorden(_lees(id))
	if d.is_empty(): return
	var wie: Dictionary = d["wie"] if d.get("wie") is Dictionary else {}
	wie["naam"] = naam
	d["wie"] = wie
	if not schrijf(bestand(id), JSON.stringify(d)): return
	_alle[id]["naam"] = naam
	_schrijf_index()

## Weg uit de lijst, maar nog niet van het toestel: een kind tikt overal op. Loopt dit spel, dan gaat het verder in het vorige, of in een leeg (niet in een kopie).
static func gooi_weg(id: String) -> void:
	if not _alle.has(id): return
	var leeg: bool = _alle[id]["leeg"]
	if id == nu:
		Staat.bewaar()
		leeg = _regel_nu()["leeg"]
		var ander := _speelbaar().filter(func(a: String) -> bool: return a != id)
		var naar: String = ander[0] if not ander.is_empty() else _leg_neer("", {})
		if naar == "": return
		_wissel(naar)
	if leeg: _wis_map(id)
	else: _alle[id]["weg"] = _nu_in_bak()
	_schrijf_index()
	_ruim_bak()

static func zet_terug(id: String) -> bool:
	if not _alle.has(id) or is_vol(): return false
	_alle[id].erase("weg")
	return _schrijf_index()

## Nu echt weg, ook de kopie van het spel van vroeger.
static func leeg_bak() -> void:
	for r in bak(): _wis_map(r["id"])
	if FileAccess.file_exists(oud) and Staat.bestand != oud: DirAccess.remove_absolute(oud)
	_schrijf_index()

## Een kopie van dit spel ligt daarna in de bak: voor wie dit spel zelf opnieuw begint of wist.
static func naar_bak() -> void:
	if _alle.has(nu) and not _regel_nu()["leeg"]: kopieer(nu, true)

## Wat er behalve spel.json in de map van dit spel ligt (andere verhalen, foto's): weg.
static func wis_bijlagen() -> void:
	for p in _bestanden(Staat.map()): if p != "spel.json": DirAccess.remove_absolute(Staat.map() + p)

static func vrije_naam(naam: String, behalve := "") -> String:
	naam = nette_naam(naam)
	var bezet := _levend(true).filter(func(id: String) -> bool: return id != behalve).map(func(id: String) -> String: return naam_van(_alle[id]).to_lower())
	if naam == "" or not naam.to_lower() in bezet: return naam
	var kaal := naam.rstrip("0123456789").strip_edges() if naam.rstrip("0123456789").strip_edges() != "" else naam
	for i in range(2, 100): if not ("%s %d" % [kaal, i]).to_lower() in bezet: return "%s %d" % [kaal, i]
	return naam

## Letters die ons lettertype kent, cijfers, een spatie, een streepje; hoogstens zo lang als een kind hier kan typen, met een nummer erachter.
static func nette_naam(naam: String) -> String:
	var uit := ""
	for c in naam.strip_edges(): if c == " " and not uit.ends_with(" ") or c in "-'" or c >= "0" and c <= "9" or c.to_lower() != c.to_upper() and Stijl.LEES_VET.has_char(c.unicode_at(0)): uit += c
	return uit.left(LETTERS + 3).strip_edges()

static func _wissel(id: String) -> void:
	nu = id
	_schrijf_index()
	Staat.open_spel(bestand(id))
	for d: String in Kleren.BEGIN:                             # de kleren van een ander kind
		Kleren._vergeet(d)
		Kleren.nu.veranderd.emit(d)

## Zet een leeg spel klaar.
static func _leg_neer(naam: String, instellingen: Dictionary) -> String:
	var id := _verse_id()
	var t := JSON.stringify({"versie": Staat.VERSIE if Staat != null else 2, "wie": {"naam": naam} if naam != "" else {}, "instellingen": instellingen})
	if not schrijf(bestand(id), t): return ""
	_alle[id] = _regel_uit(t, int(Time.get_unix_time_from_system()))
	return id

## Is het spel van nu nog leeg, en van niemand? Met een naam erop is het van een kind dat nog geen dier koos.
static func _is_vers() -> bool: return _alle.has(nu) and _regel_nu()["leeg"] and str(Staat.wie.get("naam", "")) == ""

## Zo een hoeft niet te blijven als je naar een ander gaat.
static func _ruim_leeg() -> void: if _is_vers(): _wis_map(nu)

static func _nu_in_bak() -> int:
	var laatst := 0
	for r in bak(): laatst = maxi(laatst, r["weg"])
	return maxi(int(Time.get_unix_time_from_system()), laatst + 1)      # ook binnen een seconde op volgorde

static func _ruim_bak() -> void:
	var over := bak().slice(BAK)
	for r: Dictionary in over: _wis_map(r["id"])
	if not over.is_empty(): _schrijf_index()

# ------------------------------------------------------------------ is het echt bewaard?

## In de browser staat alles eerst in het geheugen, en gaat het daarna in een keer naar de opslag; past dat niet, dan gaat er niets heen. De pagina
## kijkt voor ons (web/bewaar.js). Is het antwoord nee, haal dan weg wat je erbij zette: anders past het gewone bewaren straks ook niet meer.
static func zeker(id: String) -> bool:
	if not Brug.aan(): return not vol and FileAccess.file_exists(bestand(id))
	if not OS.is_userfs_persistent(): return false
	_vraag_nr += 1
	var nr := _vraag_nr
	Brug.stuur("ligt", {"nr": nr, "pad": OS.get_user_data_dir() + bestand(id).trim_prefix("user:/")})
	while true:
		var u: Array = await sein.ligt
		if u[0] == nr: return u[1]
	return false

static func _van_pagina(soort: String, b: Dictionary) -> void:
	match soort:
		"ligt": sein.ligt.emit(int(b.get("nr", 0)), bool(b.get("ja", false)))
		"opslag": vol = not bool(b.get("goed", true))
		"elders": Staat.dicht = true

## Het blijkt niet te passen: weg ermee, en terug naar `naar` als het al liep.
static func maak_ongedaan(id: String, naar := "") -> void:
	if id == nu and _alle.has(naar): _wissel(naar)
	if id != nu: _wis_map(id)
	_schrijf_index()

# ------------------------------------------------------------------ naar een bestand, en terug

## De bestanden van een spel gaan mee zoals ze zijn: JSON als tekst, de rest (foto's) in base64.
static func als_bestand(ids: Array) -> String:
	if nu in ids: Staat.bewaar()
	var uit := []
	for id: String in ids:
		if not _alle.has(id) or _lees(id) == "": continue
		var tekst := {"spel.json": _lees(id)}
		var bytes := {}
		for p in _bestanden(map(id)):
			if p == "spel.json" or not _goed_pad(p): continue
			if p.ends_with(".json"): tekst[p] = FileAccess.get_file_as_string(map(id) + p)
			else: bytes[p] = Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(map(id) + p))
		uit.append({"naam": _alle[id]["naam"], "wanneer": _alle[id]["wanneer"], "tekst": tekst, "bytes": bytes})
	return JSON.stringify({"soort": "leesspel", "versie": VERSIE, "gemaakt": Time.get_date_string_from_system(), "spellen": uit}, " ")

static func bestandsnaam() -> String: return "leesspel-%s.json" % Time.get_date_string_from_system()

## {"fout": "" | "vreemd" | "groot" | "nieuwer" | "leeg", "spellen": [regel met `inhoud`]}. Er verandert nog niets.
static func uit_bestand(tekst: String) -> Dictionary:
	if tekst.length() > GROOTST: return {"fout": "groot", "spellen": []}
	var d := _woorden(tekst)
	if str(d.get("soort", "")) != "leesspel" or not d.get("spellen") is Array or not (d.get("versie") is int): return {"fout": "vreemd", "spellen": []}
	if d["versie"] > VERSIE: return {"fout": "nieuwer", "spellen": []}
	var uit := []
	for s in d["spellen"]:
		if uit.size() >= 50: break
		if not s is Dictionary or not s.get("tekst") is Dictionary or not s["tekst"].get("spel.json") is String: continue
		var r := _regel_uit(s["tekst"]["spel.json"], int(s["wanneer"]) if s.get("wanneer") is int else 0)
		if r["stuk"]: continue
		r["inhoud"] = {"tekst": s["tekst"], "bytes": s["bytes"] if s.get("bytes") is Dictionary else {}}
		uit.append(r)
	return {"fout": "" if not uit.is_empty() else "leeg", "spellen": uit}

## Zet een spel uit een bestand erbij, nooit over een ander heen. Geeft zijn nieuwe id, of "vol", "er al" of "".
static func zet_erbij(r: Dictionary) -> String:
	var inhoud: Dictionary = r["inhoud"]
	if nu != "": Staat.bewaar()
	var d := _woorden(inhoud["tekst"]["spel.json"])
	for id: String in _levend(): if _zelfde(_woorden(_lees(id)), d): return "er al"
	if is_vol(): return "vol"
	var id := _verse_id()
	for soort: String in ["tekst", "bytes"]:
		for p in inhoud[soort]:
			if str(p) == "spel.json" or not _goed_pad(str(p)) or not inhoud[soort][p] is String: continue
			var b: PackedByteArray = inhoud[soort][p].to_utf8_buffer() if soort == "tekst" else Marshalls.base64_to_raw(inhoud[soort][p])
			if not schrijf_bytes(map(id) + str(p), b): return ""
	var wie: Dictionary = d["wie"] if d.get("wie") is Dictionary else {}
	wie.erase("naam")
	if r["naam"] != "": wie["naam"] = vrije_naam(r["naam"])
	d["wie"] = wie
	var t := JSON.stringify(d)
	if not schrijf(bestand(id), t): return ""                 # als laatste: tot nu was het nog geen spel
	_alle[id] = _regel_uit(t, r["wanneer"])
	return id if _schrijf_index() else ""

static func _zelfde(a: Dictionary, b: Dictionary) -> bool:
	for k: String in ["plek", "tas", "vlaggen", "verhaal", "boek"]: if a.get(k) != b.get(k): return false
	return true

# ------------------------------------------------------------------ bestanden

static func _woorden(tekst: String) -> Dictionary:
	var j := JSON.new()                  # niet parse_string: die meldt een ERROR
	return Staat._heel(j.data) if tekst != "" and j.parse(tekst) == OK and j.data is Dictionary else {}

## De tekst van een spel. Ging het schrijven precies tussen weghalen en omdopen mis, dan ligt hij er nog als .nieuw.
static func _lees(id: String) -> String: return _lees_pad(bestand(id))

static func _lees_pad(pad: String) -> String:
	for p: String in [pad, pad + ".nieuw"]: if not _woorden(_tekst(p)).is_empty(): return _tekst(p)
	return ""

static func _tekst(pad: String) -> String: return FileAccess.get_file_as_string(pad) if FileAccess.file_exists(pad) else ""

static func schrijf(pad: String, tekst: String) -> bool: return schrijf_bytes(pad, tekst.to_utf8_buffer())

## Eerst een nieuw bestand, dan pas op zijn plaats: afbreken maakt het oude niet stuk. In een raam dat niet meer meedoet: niets.
static func schrijf_bytes(pad: String, b: PackedByteArray) -> bool:
	if Staat.dicht: return false
	DirAccess.make_dir_recursive_absolute(pad.get_base_dir())
	var f := FileAccess.open(pad + ".nieuw", FileAccess.WRITE)
	var goed := f != null and (b.is_empty() or f.store_buffer(b))
	if f != null: f.close()
	goed = goed and DirAccess.rename_absolute(pad + ".nieuw", pad) == OK
	if not goed: push_warning("Spellen: %s schrijven lukt niet" % pad)
	if not goed or not Brug.aan(): vol = not goed               # in de browser gaat het later mis; dan zegt de pagina het
	return goed

static func _bestanden(m: String, onder := "") -> Array[String]:
	var uit: Array[String] = []
	if not DirAccess.dir_exists_absolute(m + onder): return uit
	for f in DirAccess.get_files_at(m + onder): if not f.get_extension() == "nieuw": uit.append(onder + f)
	for d in DirAccess.get_directories_at(m + onder): uit.append_array(_bestanden(m, onder + d + "/"))
	return uit

## Alles behalve spel.json: zolang dat er niet is, is het nog geen spel.
static func _kopieer_map(van: String, naar: String) -> bool:
	for p in _bestanden(van): if p != "spel.json" and not schrijf_bytes(naar + p, FileAccess.get_file_as_bytes(van + p)): return false
	return true

static func _wis_map(id: String) -> void:
	_alle.erase(id)
	if not _goede_id(id): return
	_wis_onder(map(id))

static func _wis_onder(m: String) -> void:
	if not DirAccess.dir_exists_absolute(m): return
	for f in DirAccess.get_files_at(m): DirAccess.remove_absolute(m + f)
	for d in DirAccess.get_directories_at(m): _wis_onder(m + d + "/")
	DirAccess.remove_absolute(m)

static func _verse_id() -> String:
	var n := int(Time.get_unix_time_from_system() * 1000.0)
	while DirAccess.dir_exists_absolute(map("s%x" % n)) or _alle.has("s%x" % n): n += 1
	return "s%x" % n

static func _goede_id(id: String) -> bool:
	return id != "" and id.length() < 40 and id.is_valid_ascii_identifier()

## Een pad uit een bestand van buiten mag nergens anders heen: "verhaal_aflevering2.json" en "plak/aflevering2_1.png" wel, "../x" niet.
static func _goed_pad(p: String) -> bool:
	if p.length() > 80 or p.count("/") > 2 or not p.get_extension() in ["json", "png", "jpg", "webp"]: return false
	for deel in p.split("/"):
		if deel == "" or deel.begins_with("."): return false
		for c in deel: if not (c >= "a" and c <= "z" or c >= "A" and c <= "Z" or c >= "0" and c <= "9" or c in "_-."): return false
	return true
