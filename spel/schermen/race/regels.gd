# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de race, zonder beeld. Een race is een rij stappen, en die rij zelf wordt bewaard:
##   {"soort": "juich", "zin": 0..7, "na": 0..3 of -1}                       een zin die vaart geeft, en wie daarna iets zegt
##   {"soort": "hindernis", "wat": "plas", "kaarten": ["ander", "goed"]}     "lol" erbij = het derde kaartje, met "lol": 0..2
##   {"soort": "vlag", "alles": "jij" of "samen", "anders": "samen" of "ander"}      wie wint als elke tip paste, en wie als dat niet zo was
## `in`: {"loop": "slak" | "paard", "hindernissen": [...], "zaad", "keer", "ging": ["slak_plas"], "begin" "weer" "slot": Z[]}; alles mag weg. De zinnen: zinnen.json.

const LAATST := [6, 7]                ## deze juichzinnen gaan over de vlag: die zijn voor het eind

static var _zinnen := {}
static func zinnen(loop: String) -> Dictionary:
	if _zinnen.is_empty(): _zinnen = JSON.parse_string(FileAccess.get_file_as_string("res://schermen/race/zinnen.json"))
	return _zinnen.get(loop, {})

static func loop(in_: Dictionary) -> String: return str(in_.get("loop", "slak"))

static func opgaven(in_: Dictionary) -> Array:
	var r := RandomNumberGenerator.new()
	if in_.has("zaad"): r.seed = int(in_["zaad"])
	var z := zinnen(loop(in_))
	var wat: Array = in_.get("hindernissen", []).duplicate()
	if wat.is_empty():                # eerst wat dit kind nog niet had
		var ging: Array = in_.get("ging", [])
		var alle := _schud(z["hindernissen"].keys(), r)
		wat = (alle.filter(func(h: String) -> bool: return not _id(in_, h) in ging) + alle.filter(func(h: String) -> bool: return _id(in_, h) in ging)).slice(0, 3)
	var juich := _schud(range(z["juich"].size()).filter(func(i: int) -> bool: return not i in LAATST), r)
	var na := _schud(range(z["na"].size()), r)
	var lol := _schud(range(z["lol"].size()), r)
	var uit := []
	for i in wat.size():
		uit.append({"soort": "juich", "zin": juich[i % juich.size()], "na": na[i % na.size()]})
		var kaarten := ["goed", "ander"] + (["lol"] if i > 0 else [])
		uit.append({"soort": "hindernis", "wat": wat[i], "kaarten": _schud(kaarten, r), "lol": lol[i % lol.size()]})
	uit.append({"soort": "juich", "zin": LAATST[r.randi() % LAATST.size()], "na": -1})
	uit.append({"soort": "vlag", "alles": "samen" if r.randi() % 4 == 0 else "jij", "anders": "ander" if int(in_.get("keer", 0)) % 2 else "samen"})
	return uit

static func _schud(rij: Array, r: RandomNumberGenerator) -> Array:
	var over := rij.duplicate()
	var uit := []
	while not over.is_empty(): uit.append(over.pop_at(r.randi() % over.size()))
	return uit

## De naam van een hindernis in wat het spel onthoudt.
static func _id(in_: Dictionary, wat: String) -> String: return loop(in_) + "_" + wat
static func vondst(in_: Dictionary, wat: String, zelf: bool) -> String: return "race/%s/%s" % [_id(in_, wat), "zelf" if zelf else "hulp"]

## [id, zin] van elk kaartje dat er ligt; `gehad` = het kaartje voor de lol is al geweest.
static func kaartjes(in_: Dictionary, stap: Dictionary, gehad := false) -> Array:
	var h: Array = zinnen(loop(in_))["hindernissen"][stap["wat"]]
	return soorten(stap, gehad).map(func(s: String) -> Array:
		return ["sp_race_%s_%s" % [_id(in_, stap["wat"]), s], zinnen(loop(in_))["lol"][int(stap["lol"])][0] if s == "lol" else h[0 if s == "goed" else 1]])

static func soorten(stap: Dictionary, gehad := false) -> Array:
	return stap["kaarten"].filter(func(s: String) -> bool: return not gehad or s != "lol")

## Een zin van een dier uit zinnen.json: [wie, gevoel, tekst] met een id ervoor.
static func dier(in_: Dictionary, id: String, z: Array) -> Array: return ["sp_race_%s_%s" % [loop(in_), id]] + z

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var z := zinnen(loop(in_))
	if z.is_empty(): return ["loop: slak of paard, niet %s" % loop(in_)]
	var wat: Array = in_.get("hindernissen", [])
	for h: Variant in wat: if not z["hindernissen"].has(h): uit.append("hindernissen: %s is er niet" % h)
	for h: Variant in wat: if wat.count(h) > 1: uit.append("hindernissen: %s ligt er twee keer" % h)
	if wat.size() > 3: uit.append("hindernissen: hoogstens drie")
	return uit

static func getal(w: Variant, tot: int, van := 0) -> bool: return (w is int or w is float) and int(w) >= van and int(w) < tot

## Kan een kind met deze bewaarde rij verder?
static func heel(in_: Dictionary, stappen: Variant) -> bool:
	if not stappen is Array or stappen.size() < 3: return false
	var z := zinnen(loop(in_))
	return stappen.all(func(s: Variant) -> bool:
		if not s is Dictionary: return false
		match s.get("soort"):
			"juich": return getal(s.get("zin"), z["juich"].size()) and getal(s.get("na"), z["na"].size(), -1)
			"hindernis": return z["hindernissen"].has(s.get("wat")) and s.get("kaarten") is Array and s["kaarten"].has("goed") and s["kaarten"].has("ander") and getal(s.get("lol"), z["lol"].size())
			"vlag": return z["vlag"].has(s.get("alles")) and z["vlag"].has(s.get("anders"))
		return false)

static func los_op(in_: Dictionary) -> Array:
	var uit := []
	for s: Dictionary in opgaven(in_): if s["soort"] != "vlag": uit.append({"lees": 1 if s["soort"] == "juich" else s["kaarten"].find("goed") + 1})
	return uit + [{"lees": 1}]

static func teksten(in_: Dictionary) -> Array:
	var z := zinnen(loop(in_))
	var dieren: Array = z["begin"] + z["weer"] + z["na"] + z["slot"] + z["na_lees"] + z["vlag"].values() + z["lol"].map(func(l: Array) -> Array: return l.slice(1))
	var kind: Array = z["juich"] + [z["lees"]] + z["lol"].map(func(l: Array) -> String: return l[0])
	for h: Array in z["hindernissen"].values():
		kind.append_array(h.slice(0, 2))
		dieren.append(h[2])
	var eigen := []
	for k: String in ["begin", "weer", "slot"]: for d: Variant in in_.get(k, []): eigen.append(["dier", d[3] if d is Array else d["tekst"]])
	return kind.map(func(t: String) -> Array: return ["kind", t]) + dieren.map(func(d: Array) -> Array: return ["dier", d[2]]) + eigen
