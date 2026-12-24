# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van het kikkerkoor, zonder beeld. Een wijsje is vijf letters: l (laag, Boem), m (midden, Hik) en h (hoog, Piep); in deel "lelies" is dat
## meteen hoe de vijf lelies erbij liggen: l groen, m oranje, h open.
##   `in`, deel "regel": {"zanger": "boem", "noot": "l" of "noten": wijsje, "vraag": {"zanger", "noot", "zin"}, "kaartjes": [{"id" = de uitkomst, "zin", "doet": uit DOET, "na": Z[]}],
##                        "begin", "slot": Z[], "regent": {kaartje: uit REGENT}, "klein": ja (op de plank)}
##        deel "lelies": {"stand": "lmlml", "open": 2, "begin", "vol", "krap", "alleen", "geland": Z[]}
##        deel "rijm":   {"leesding", "wijsje": "dal.wijsje", "zangers": {"l": "boem", ...}, "per_regel": [G[], ...], "gast": {figuur: {"doet": uit GAST, "zin"}}, "wip": {"mits": V} = Boem springt}
##        deel "proef":  {"wijsje", "zangers", "keer": 2, "kaartjes": [{"id", "zin", "doet": uit OEFEN, "na": Z[]}], "begin", "tussen", "slot": Z[]} = het hele koor oefent op het wijsje, zo als
##                        het kind zegt; `keer` keer, elk kaartje eens. Een uitkomst: "goed"
##        deel "regel" ook: "echo": {plek: {"ding", "wie"}} = daar komt van de gezongen zin het laatste woord terug, uit dat ding, met de stem van die figuur
##        overal: "mee": {plek: [ding, ...]} = wat er op de maat meewipt; "plek" = waar het speelt, als dat niet de plekken uit `mee` zijn

const NOTEN := "lmh"
const LANG := 5
const DELEN: Array[String] = ["regel", "lelies", "rijm", "proef"]
const GEWOON := "lhmhl"                      ## het wijsje als er nog geen is
## Wat een kikker bij zijn regel doet; "" = alleen zingen.
const DOET: Array[String] = ["", "lik", "wip", "stil", "hoed", "hik", "haast", "samen", "staar"]
## Hoe het koor oefent: zonder geluid, veel te snel, of op een poot.
const OEFEN: Array[String] = ["zacht", "snel", "poot"]
const GAST: Array[String] = ["roep", "snurk", "blaas"]
const REGENT: Array[String] = ["jam", "laars", "hoed"]

static func deel(in_: Dictionary) -> String:
	return str(in_.get("deel", "regel"))

static func is_wijsje(w: String) -> bool:
	return w.length() == LANG and Array(w.split("")).all(func(n: String) -> bool: return n in NOTEN)

## Een tik op lelie i (vanaf 0): groen, oranje, open, en weer groen.
static func tik(stand: String, i: int) -> String:
	return stand.left(i) + NOTEN[(NOTEN.find(stand[i]) + 1) % 3] + stand.substr(i + 1)

static func open(stand: String) -> int:
	return stand.count("h")

## Wat er bij `zing` gebeurt: "vol" (geen lelie open), "krap" (te weinig), "goed", of "alleen" (alles open: Piep zingt het zelf, en landt ook).
static func geval(stand: String, nodig: int) -> String:
	var n := open(stand)
	return "vol" if n == 0 else "krap" if n < nodig else "alleen" if n == stand.length() else "goed"

static func lukt(stand: String, nodig: int) -> bool:
	return open(stand) >= nodig

## Op welke lelie Piep landt: de `nodig`-ste die open is. -1 = ze blijft hangen.
static func landt(stand: String, nodig: int) -> int:
	var n := 0
	for i in stand.length():
		if stand[i] == "h": n += 1
		if n == nodig: return i
	return -1

## De noot bij woord n (vanaf 0): na de laatste begint het wijsje weer vooraan.
static func noot(wijsje: String, n: int) -> String:
	return wijsje[n % wijsje.length()]

## De volgende stap van de oplossing: eerst de oranje lelies open, tot er genoeg zijn, dan nog een plek voor Hik als hij er geen meer heeft, en zingen.
static func zet(stand: String, nodig: int) -> Dictionary:
	if open(stand) < nodig: return _tik(stand.find("m") if stand.contains("m") else stand.find("l"))
	if not stand.contains("m") and stand.count("l") > 1:
		var i := 0
		for j in stand.length(): if stand[j] == "l" and absi(j * 2 - LANG + 1) < absi(i * 2 - LANG + 1): i = j
		return _tik(i)
	return {"tik": "zing"}

## Iets dat mag en nog niet helpt: zingen terwijl er geen plek is (als dat nog niet gedaan is), of een groene lelie oranje.
static func omweg(stand: String, nodig: int, gezongen := "") -> Dictionary:
	if not lukt(stand, nodig) and gezongen != stand: return {"tik": "zing"}
	return _tik(stand.find("l")) if stand.contains("l") else {}

static func _tik(i: int) -> Dictionary:
	return {"tik": "lelie_%d" % (i + 1)}

## De hele oplossing, zonder beeld.
static func los_op(in_: Dictionary) -> Array:
	if deel(in_) == "proef": return range(int(in_.get("keer", 1))).map(func(_i: int) -> Dictionary: return {"lees": 1})
	if deel(in_) != "lelies": return [{"lees": 1}]
	var stand := str(in_.get("stand", "lmlml"))
	var uit := []
	while uit.size() < 12:
		var z := zet(stand, int(in_.get("open", 2)))
		uit.append(z)
		if z["tik"] == "zing": return uit
		stand = tik(stand, int(str(z["tik"]).get_slice("_", 1)) - 1)
	return []

# ------------------------------------------------------------------ de invoer

static func tekst(z: Variant) -> String:
	return str(z.get("tekst", "")) if z is Dictionary else str(z[-1]) if z is Array and not z.is_empty() else ""

## "Jam met heel veel brood." -> "Brood."
static func eind(zin: String) -> String:
	return zin.split(" ", false)[-1].rstrip(".!?,").capitalize() + "."

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var wat := deel(in_)
	if not wat in DELEN: return ["deel: %s ken ik niet; wel %s" % [wat, DELEN]] as Array[String]
	for rij: String in ["begin", "tussen", "slot", "vol", "krap", "alleen", "geland"]: for z: Variant in in_.get(rij, []): if not _is_zin(z, 4): uit.append("%s: geen zin: %s" % [rij, z])
	match wat:
		"regel":
			var k: Array = in_.get("kaartjes", [])
			if k.is_empty() or k.size() > 3: uit.append("kaartjes: 1 tot 3")
			var al := {}
			for q: Dictionary in k:
				if str(q.get("id", "")) == "" or al.has(q.get("id")): uit.append("kaartje zonder eigen id: %s" % [q])
				al[q.get("id")] = true
				if not _is_zin(q.get("zin"), 2): uit.append("kaartje %s: geen zin" % q.get("id"))
				if not str(q.get("doet", "")) in DOET: uit.append("kaartje %s: %s ken ik niet; wel %s" % [q.get("id"), q["doet"], DOET])
				for z: Variant in q.get("na", []): if not _is_zin(z, 4): uit.append("kaartje %s: na: geen zin" % q.get("id"))
				if in_.has("regent") and not str(in_["regent"].get(q.get("id"), "")) in REGENT: uit.append("regent: %s heeft geen bui; wel %s" % [q.get("id"), REGENT])
			if not in_.has("noten") and not str(in_.get("noot", "l")) in NOTEN: uit.append("noot: l, m of h")
			if in_.has("vraag") and not _is_zin(in_["vraag"].get("zin"), 2): uit.append("vraag: geen zin")
		"proef":
			var k: Array = in_.get("kaartjes", [])
			if k.size() < int(in_.get("keer", 1)) or k.size() > 3: uit.append("kaartjes: %d tot 3" % int(in_.get("keer", 1)))
			for q: Dictionary in k:
				if not _is_zin(q.get("zin"), 2): uit.append("kaartje %s: geen zin" % q.get("id"))
				if not str(q.get("doet", "")) in OEFEN: uit.append("kaartje %s: %s ken ik niet; wel %s" % [q.get("id"), q.get("doet"), OEFEN])
				for z: Variant in q.get("na", []): if not _is_zin(z, 4): uit.append("kaartje %s: na: geen zin" % q.get("id"))
		"lelies":
			var st := str(in_.get("stand", "lmlml"))
			if not is_wijsje(st): uit.append("stand: vijf letters uit l m h, niet '%s'" % st)
			elif lukt(st, int(in_.get("open", 2))): uit.append("stand: er zijn al genoeg lelies open")
			if int(in_.get("open", 2)) < 1 or int(in_.get("open", 2)) > LANG: uit.append("open: 1 tot 5")
			if uit.is_empty() and los_op(in_).is_empty(): uit.append("geen oplossing")
		"rijm":
			if str(in_.get("leesding", "")) == "" and in_.get("regels", []).is_empty(): uit.append("rijm: een leesding of regels")
			for n in NOTEN: if str(in_.get("zangers", {"l": "boem", "m": "hik", "h": "piep"}).get(n, "")) == "": uit.append("zangers: wie zingt %s?" % n)
			for wie: String in _gasten(in_):
				var g: Dictionary = in_["gast"][wie]
				if not str(g.get("doet", "")) in GAST: uit.append("gast %s: %s ken ik niet; wel %s" % [wie, g.get("doet"), GAST])
				elif g["doet"] == "roep" and not _is_zin(g.get("zin"), 4): uit.append("gast %s: roept niets" % wie)
	return uit

static func _is_zin(z: Variant, lang: int) -> bool:
	return tekst(z) != "" and (z is Dictionary or z is Array and z.size() >= lang)

static func _gasten(in_: Dictionary) -> Array:
	return in_.get("gast", {}).keys().filter(func(k: String) -> bool: return in_["gast"][k] is Dictionary)

## [["dier" of "kind", tekst], ...]: alles wat eruit kan rollen. De regels van een leesding staan bij de leesdingen zelf.
static func teksten(in_: Dictionary) -> Array:
	var uit := []
	var erbij := func(wie: String, zinnen: Array) -> void: for z: Variant in zinnen: uit.append([wie, tekst(z)])
	erbij.call("dier", in_.get("begin", []))
	if in_.has("vraag"): erbij.call("dier", [in_["vraag"]["zin"]])
	for k: Dictionary in in_.get("kaartjes", []):
		erbij.call("kind", [k["zin"]])
		erbij.call("dier", k.get("na", []))
		if in_.has("echo"): uit.append(["dier", eind(tekst(k["zin"]))])
	for soort: String in ["vol", "krap", "alleen", "geland", "tussen", "slot"]: erbij.call("dier", in_.get(soort, []))
	erbij.call("kind", in_.get("regels", []))
	for wie: String in _gasten(in_): if in_["gast"][wie].has("zin"): erbij.call("dier", [in_["gast"][wie]["zin"]])
	return uit
