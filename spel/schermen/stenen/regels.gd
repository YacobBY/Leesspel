# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de woordstenen, zonder beeld: dertien stenen, 42 zinnen, en wat er in een spel een goede zin is. Een zin is hier altijd [wie, doet].
## Een steen of een regel met een `mits` die niet klopt haalt het verhaal eruit (Aflevering.spel); hier telt alles wat er staat.
##   in: {"plek", "la": [id, {"id", "mits"}], "echt": {wie: "markt/put" | "maatje"}, "hobbel": {"ding", "goed": [[wie, doet]], "beeld", "opzij": staplek (daar springt het kind heen als het ding langskomt)}, "na": 2,
##        "begin": Z[], "zeg": [{"zin": [wie, doet], "zeg": Z[], "dan": G[], "roep": [id, tekst]}], "slot": Z[], "klein": ja,
##        "legt": {"wie", "lot", "aantal", "kring": [[wie, doet]]}, "eerste": Z[],        hij legt, jij leest
##        "letters": {"wie", "leg": ["S", "t"], "zin": [id, tekst]}}                       vijf letters in plaats van twee vakjes

const WIE := {"soep": "de soep", "put": "de put", "kaas": "de kaas", "kar": "de kar", "gat": "het gat", "muis": "de muis", "hoed": "de hoed"}
const DOET := {"danst": "danst", "groeit": "groeit", "slaapt": "slaapt", "zingt": "zingt", "vliegt": "vliegt", "loopt_weg": "loopt weg"}

static func is_wie(id: String) -> bool: return WIE.has(id)
static func woord(id: String) -> String: return str(WIE.get(id, DOET.get(id, id)))
## Met "Kijk," ervoor: drie korte woorden alleen verstaat het oor slecht (tmp/plan/seizoen/OOR-ZINNEN.md: van 80 naar 96 %). Dat woord heeft geen steen.
static func zin(z: Array) -> String: return "Kijk, %s %s!" % [woord(z[0]), woord(z[1])]
static func zin_id(z: Array) -> String: return "a6_steen_%s_%s" % [z[0], z[1]]
static func bestaat(z: Array) -> bool: return z.size() == 2 and WIE.has(z[0]) and DOET.has(z[1])

## De stenen in de la, wie en doet door elkaar, in vaste volgorde.
static func la(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	for q: Variant in in_.get("la", []): uit.append(q if q is String else str(q["id"]))
	return uit

static func zinnen(stenen: Array) -> Array:
	var uit := []
	for w: String in stenen: if is_wie(w): for d: String in stenen: if not is_wie(d): uit.append([w, d])
	return uit

static func goed(in_: Dictionary) -> Array: return in_.get("hobbel", {}).get("goed", [])

## Wat er bij een zin hoort: de eerste regel die past. "*" = maakt niet uit.
static func regel(rij: Array, z: Array, plek := "") -> Dictionary:
	for r: Dictionary in rij:
		if r["zin"][0] in ["*", z[0]] and r["zin"][1] in ["*", z[1]] and str(r.get("plek", plek)) == plek: return r
	return {}

## Welke zin nu verder helpt; [] = er is genoeg gelegd.
static func doel(in_: Dictionary, stenen: Array, geweest: Array, vrij := false) -> Array:
	for z: Array in goed(in_): if z[0] in stenen and z[1] in stenen: return z
	if geweest.size() >= (1 if vrij else int(in_.get("na", 1))): return []
	for z: Array in zinnen(stenen): if not z in geweest: return z
	return []

## Een zin die mag en niets oplost: eerst waar een grap bij hoort. [] = er is er geen.
static func grap(in_: Dictionary, stenen: Array, geweest: Array) -> Array:
	var kan := zinnen(stenen).filter(func(z: Array) -> bool: return not z in goed(in_) and not z in geweest)
	for r: Dictionary in in_.get("zeg", []): if r["zin"] in kan: return r["zin"]
	return kan[0] if not kan.is_empty() else []

## Van wat er in de vakjes ligt naar `z`: de volgende steen om op te tikken, of "" als hij er al ligt. Moeten ze allebei anders, dan gaat er eerst een uit:
## anders ligt er onderweg een zin die niemand bedoelde.
static func steen_naar(z: Array, wie: String, doet: String) -> String:
	if z.is_empty(): return ""
	if wie != "" and doet != "" and wie != z[0] and doet != z[1]: return doet
	return z[0] if wie != z[0] else z[1] if doet != z[1] else ""

## De zinnen die hij legt: `aantal` buren uit de kring, vanaf nummer `begin` (1 is de eerste).
static func legt(in_: Dictionary, begin := 1) -> Array:
	var l: Dictionary = in_["legt"]
	return range(int(l.get("aantal", 3))).map(func(i: int) -> Array: return l["kring"][posmod(begin - 1 + i, l["kring"].size())])

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	if in_.has("letters"):
		var l: Dictionary = in_["letters"]
		if l.get("leg", []).size() < 2 or l["leg"].size() > 6: uit.append("letters: 2 tot 6")
		if not l.get("zin") is Array or l["zin"].size() != 2: uit.append("letters: zin = [id, tekst]")
		return uit
	for r: Dictionary in in_.get("zeg", []):
		if r["zin"].size() != 2 or not (r["zin"][0] == "*" or WIE.has(r["zin"][0])) or not (r["zin"][1] == "*" or DOET.has(r["zin"][1])): uit.append("zeg: geen zin %s" % [r["zin"]])
	if in_.has("legt"):
		var l: Dictionary = in_["legt"]
		for z: Array in l.get("kring", []): if not bestaat(z): uit.append("legt: geen zin %s" % [z])
		if l.get("kring", []).size() < int(l.get("aantal", 3)): uit.append("legt: te weinig zinnen in de kring")
		return uit
	var stenen := la(in_)
	for s in stenen: if not WIE.has(s) and not DOET.has(s): uit.append("la: geen steen %s" % s)
	if stenen.filter(is_wie).size() > 8 or stenen.size() - stenen.filter(is_wie).size() > 8: uit.append("la: hoogstens acht van een soort")
	if zinnen(stenen).size() < int(in_.get("na", 1)): uit.append("la: te weinig zinnen")
	if in_.has("hobbel"):
		if str(in_["hobbel"].get("ding", "")) == "": uit.append("hobbel: geen ding")
		var kan := goed(in_).filter(func(z: Array) -> bool: return z[0] in stenen and z[1] in stenen)
		if kan.is_empty(): uit.append("hobbel: geen goede zin met deze stenen")
		for z: Array in goed(in_): if not bestaat(z): uit.append("hobbel: geen zin %s" % [z])
	for w: String in in_.get("echt", {}): if not WIE.has(w): uit.append("echt: geen steen %s" % w)
	return uit

## Alle zinnen die uit dit spel kunnen rollen, voor de toets: [["kind" of "dier", tekst]].
static func teksten(in_: Dictionary) -> Array:
	var uit := []
	var dier := func(rij: Array) -> void: for z: Variant in rij: uit.append(["dier", z[3] if z is Array else z.get("tekst", "")])
	for soort: String in ["begin", "eerste", "slot"]: dier.call(in_.get(soort, []))
	for r: Dictionary in in_.get("zeg", []):
		dier.call(r.get("zeg", []))
		if r.has("roep"): uit.append(["dier", r["roep"][1]])
	if in_.has("letters"): uit.append(["kind", in_["letters"]["zin"][1]])
	for z: Array in (in_["legt"]["kring"] if in_.has("legt") else zinnen(la(in_))): uit.append(["kind", zin(z)])
	return uit

## De hele oplossing als stappen; zonder de tikken op een ballon.
static func los_op(in_: Dictionary) -> Array:
	if in_.has("letters"): return [{"lees": 1}]
	if in_.has("legt"): return legt(in_).map(func(_z: Array) -> Dictionary: return {"lees": 1})
	var uit := []
	var stenen := la(in_)
	var ligt := ["", ""]
	var geweest := []
	while true:
		var z := doel(in_, stenen, geweest)
		if z.is_empty(): return uit + [{"tik": "klaar"}]
		while steen_naar(z, ligt[0], ligt[1]) != "":
			var s := steen_naar(z, ligt[0], ligt[1])
			uit.append({"tik": "steen_" + s})
			ligt[0 if is_wie(s) else 1] = s if not s in ligt else ""
		uit.append({"lees": 1})
		geweest.append(z)
		if z in goed(in_): return uit
	return uit
