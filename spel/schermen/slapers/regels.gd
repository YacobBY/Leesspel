# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de slapers, zonder beeld: wie staat waar, wat doet een kaartje, en wat is de kortste weg naar bed. De gegevens (`in`) staan in de
## bouwtekening van aflevering 4, hoofdstuk 6.
##   waar      per slaper hoeveel van zijn `pad` hij gehad heeft: [0, 1]; is het pad op, dan ligt hij in bed. Bij het stuk: [het nummer van de akte]
##   kaartjes(in, waar)      de kaartjes die nu op de strook liggen, in de volgorde van de strook
##   doe(in, waar, kaart)    {"waar": hoe het er dan bij staat, "doen": [wat er te zien is, per slaper]}
##   weg(in, waar)           de kortste weg vanaf hier: kaartjes
## Een slaper loopt nooit terug, en elke hindernis heeft een kaartje dat past: vastlopen kan niet.

## Wat een slaper kan doen; hoe dat eruitziet staat in kunstjes.gd.
const DOET: Array[String] = ["spring", "buk", "buig", "om", "zit", "val", "schud", "wijs", "loop", "geeft_poot", "geeft"]
## Wat hij kan overhouden (of vanaf het begin bij zich heeft): zie wereld/dracht.gd.
const HOUDT: Array[String] = ["glas", "pan_maan", "touw", "tak", "tandwiel", "steen", "kleed", "broek", "mus", "sneeuwmuts", "eend", "wol", "kroon"]
const KAARTJES := 3                ## hoogstens zoveel op de strook

static func stuk(in_: Dictionary) -> bool: return bool(in_.get("stuk", false))
static func rond(in_: Dictionary) -> bool: return bool(in_.get("rond", false))
static func slapers(in_: Dictionary) -> Array: return in_.get("slapers", [])
static func pad(in_: Dictionary, i: int) -> Array: return slapers(in_)[i].get("pad", [])

static func begin(in_: Dictionary) -> Array:
	var uit := []
	for i in (1 if stuk(in_) else slapers(in_).size()): uit.append(0)
	return uit

static func in_bed(in_: Dictionary, waar: Array, i: int) -> bool:
	return not rond(in_) and int(waar[i]) >= pad(in_, i).size()

static func klaar(in_: Dictionary, waar: Array) -> bool:
	if rond(in_): return false
	if stuk(in_): return int(waar[0]) >= in_.get("akten", []).size()
	return range(waar.size()).all(func(i: int) -> bool: return in_bed(in_, waar, i))

## Voor welke hindernis staat slaper i? "" = hij ligt in bed.
static func hinder(in_: Dictionary, waar: Array, i: int) -> String:
	var p := pad(in_, i)
	return "" if p.is_empty() or in_bed(in_, waar, i) else str(p[int(waar[i]) % p.size()])

## Wat hier te lezen valt: {"kaartje": wat er dan gebeurt}.
static func bij(in_: Dictionary, waar: Array, i := 0) -> Dictionary:
	if stuk(in_): return in_["akten"][int(waar[0])]["bij"] if not klaar(in_, waar) else {}
	return in_["hinder"].get(hinder(in_, waar, i), {}).get("bij", {})

static func kaartjes(in_: Dictionary, waar: Array) -> Array:
	if klaar(in_, waar): return []
	if stuk(in_): return in_["akten"][int(waar[0])].get("kaartjes", bij(in_, waar).keys())
	var er := {}
	var vaker := true
	for i in waar.size():
		for k: String in bij(in_, waar, i):
			er[k] = true
			vaker = vaker and in_["hinder"].values().filter(func(h: Dictionary) -> bool: return h["bij"].has(k)).size() > 1
	var uit: Array = in_["kaartjes"].keys().filter(func(k: String) -> bool: return er.has(k))
	if vaker or uit.size() < 2: return uit                              # steeds dezelfde drie: die blijven liggen waar ze lagen
	for k: String in uit:                                               # anders ligt het goede kaartje de ene keer boven, de andere keer onder; en altijd op dezelfde plek
		if not bij(in_, waar).get(k, {}).get("past", false): continue
		var n: int = (uit.find(k) - (1 + in_["hinder"].keys().find(hinder(in_, waar, 0)) + str(in_["kaartjes"][k][1]).length()) % uit.size() + uit.size()) % uit.size()
		return uit.slice(n) + uit.slice(0, n)
	return uit

## Elke slaper die nog loopt voert het uit. Wat hij niet kan gebruiken doet hij toch: dan blijft hij staan en houdt hij er misschien iets aan over.
static func doe(in_: Dictionary, waar: Array, kaart: String) -> Dictionary:
	var straks := waar.duplicate()
	var doen: Array = []
	if stuk(in_):
		var d: Dictionary = bij(in_, waar).get(kaart, {})
		straks[0] = int(waar[0]) + 1
		return {"waar": straks, "doen": [d.merged({"nr": 0, "past": true, "figuur": str(d.get("wie", ""))}, true)]}
	for i in waar.size():
		var h := hinder(in_, waar, i)
		var d: Dictionary = bij(in_, waar, i).get(kaart, {})
		if h == "" or d.is_empty(): continue
		var wie := str(slapers(in_)[i]["figuur"])
		if d.get("past", false): straks[i] = (int(waar[i]) + 1) % pad(in_, i).size() if rond(in_) else int(waar[i]) + 1
		var zeg: Array = d.get("zeg", []).filter(func(z: Array) -> bool: return z[1] == wie or not slapers(in_).any(func(s: Dictionary) -> bool: return s["figuur"] == z[1]))
		doen.append(d.merged({"nr": i, "figuur": wie, "hinder": h, "zeg": zeg, "past": bool(d.get("past", false)), "bed": in_bed(in_, straks, i)}, true))
	return {"waar": straks, "doen": doen}

## De kortste weg: kaartjes. Een spel dat rond gaat heeft geen eind; dat van een heel rondje is dan genoeg.
static func weg(in_: Dictionary, waar: Array) -> Array:
	if klaar(in_, waar): return []
	if rond(in_):
		var uit := []
		for i in pad(in_, 0).size():
			var goed := kaartjes(in_, waar).filter(func(k: String) -> bool: return bool(bij(in_, waar).get(k, {}).get("past", false)))
			uit.append(goed[i % goed.size()])
			waar = doe(in_, waar, uit[-1])["waar"]
		return uit
	var gezien := {waar: []}
	var rij := [waar]
	while not rij.is_empty():
		var nu: Array = rij.pop_front()
		for k: String in kaartjes(in_, nu):
			var straks: Array = doe(in_, nu, k)["waar"]
			if gezien.has(straks): continue
			gezien[straks] = gezien[nu] + [k]
			if klaar(in_, straks): return gezien[straks]
			rij.append(straks)
	return []

## Alles wat er kan zijn, vanaf het begin: {waar: true}.
static func toestanden(in_: Dictionary) -> Dictionary:
	var gezien := {begin(in_): true}
	var rij := [begin(in_)]
	while not rij.is_empty():
		var nu: Array = rij.pop_front()
		for k: String in kaartjes(in_, nu):
			var straks: Array = doe(in_, nu, k)["waar"]
			if gezien.has(straks): continue
			gezien[straks] = true
			rij.append(straks)
	return gezien

## Een kaartje dat nu voor niemand past; "" = dat is er niet.
static func omweg(in_: Dictionary, waar: Array) -> String:
	if stuk(in_) or rond(in_): return ""
	for k: String in kaartjes(in_, waar): if doe(in_, waar, k)["doen"].all(func(d: Dictionary) -> bool: return not d["past"]): return k
	return ""

## Het nummer op de strook, vanaf 1.
static func nummer(in_: Dictionary, waar: Array, kaart: String) -> int: return kaartjes(in_, waar).find(kaart) + 1

static func los_op(in_: Dictionary) -> Array:
	var waar := begin(in_)
	var uit := []
	for k: String in weg(in_, waar):
		uit.append({"lees": nummer(in_, waar, k)})
		waar = doe(in_, waar, k)["waar"]
	return uit + ([{"tik": "klaar"}] if rond(in_) else [])

# ------------------------------------------------------------------ keuren

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var kaart: Dictionary = in_.get("kaartjes", {})
	for k: String in kaart: if not _zin(kaart[k], 2): uit.append("kaartje %s: geen [id, tekst]" % k)
	if str(in_.get("plek", "")) == "": uit.append("plek: welke?")
	if slapers(in_).is_empty() or slapers(in_).size() > 2: uit.append("slapers: een of twee")
	var blokken := {}
	if stuk(in_):
		for i in in_.get("akten", []).size():
			var a: Dictionary = in_["akten"][i]
			blokken["akte %d" % (i + 1)] = a.get("bij", {})
			for k: String in a.get("kaartjes", []): if not a.get("bij", {}).has(k): uit.append("akte %d: er gebeurt niets bij %s" % [i + 1, k])
		if blokken.is_empty(): uit.append("akten: geen")
	else:
		for h: String in in_.get("hinder", {}):
			var d: Dictionary = in_["hinder"][h]
			blokken[h] = d.get("bij", {})
			if str(d.get("staplek", "")) == "": uit.append("%s: geen staplek" % h)
			for z: Variant in d.get("hint", []): if not _zin(z, 4): uit.append("%s: een kapotte hint" % h)
			var past: Array = d.get("bij", {}).keys().filter(func(k: String) -> bool: return bool(d["bij"][k].get("past", false)))
			if past.size() != 1 and not rond(in_) or past.is_empty(): uit.append("%s: %d kaartjes passen" % [h, past.size()])
		for s: Dictionary in slapers(in_):
			if s.get("pad", []).is_empty(): uit.append("%s: geen pad" % s.get("figuur", "?"))
			for h: String in s.get("pad", []): if not in_.get("hinder", {}).has(h): uit.append("%s: hindernis %s bestaat niet" % [s["figuur"], h])
			if not rond(in_) and (not s.has("bed") or s["bed"] is Dictionary and not (s["bed"].has("uitgang") or s["bed"].has("zakt") or s["bed"].has("bult"))): uit.append("%s: geen bed" % s["figuur"])
			if str(s.get("heeft", "")) != "" and not s["heeft"] in HOUDT: uit.append("%s: %s ken ik niet" % [s["figuur"], s["heeft"]])
	for h: String in blokken:
		for k: String in blokken[h]:
			var d: Dictionary = blokken[h][k]
			if not kaart.has(k): uit.append("%s: kaartje %s bestaat niet" % [h, k])
			if not d.has("beeld") and not str(d.get("doet", "")) in DOET: uit.append("%s: %s doet '%s'" % [h, k, d.get("doet", "")])
			if d.has("houdt") and not d["houdt"] in HOUDT: uit.append("%s: %s ken ik niet" % [h, d["houdt"]])
			if d.has("eerst") and (d["eerst"] != "buig" or not stuk(in_)): uit.append("%s: eerst %s kan niet" % [h, d["eerst"]])
			for z: Variant in d.get("zeg", []) + (([d["roep"][1]] if d["roep"].size() > 1 else [null]) if d.has("roep") else []): if not _zin(z, 4): uit.append("%s: %s heeft een kapotte ballon" % [h, k])
	for r: Dictionary in in_.get("rondes", []): if r.get("zeg", []).is_empty(): uit.append("rondes: een ronde zonder ballon")
	for z: Variant in in_.get("begin", []) + in_.get("slot", []) + _bedzinnen(in_): if not _zin(z, 4): uit.append("begin, slot of bedzin: een kapotte ballon")
	if not uit.is_empty(): return uit
	for waar: Array in toestanden(in_):
		if kaartjes(in_, waar).size() > KAARTJES: uit.append("%s: %d kaartjes tegelijk" % [waar, kaartjes(in_, waar).size()])
		if not klaar(in_, waar) and weg(in_, waar).is_empty(): uit.append("%s: vastgelopen" % [waar])
	return uit

static func _zin(z: Variant, n: int) -> bool:
	return z is Array and z.size() >= n and z.all(func(q: Variant) -> bool: return q is String) and str(z[n - 1]) != ""

static func _bedzinnen(in_: Dictionary) -> Array:
	var uit := []
	for soort: String in ["bedzin", "weer"]: for f: String in in_.get(soort, {}): uit.append_array(in_[soort][f])
	for r: Dictionary in in_.get("rondes", []): uit.append_array(r.get("zeg", []))
	for s: Dictionary in slapers(in_): if s.get("bed") is Dictionary: uit.append_array(s["bed"].get("zeg", []))
	return uit

## [["kind" of "dier", tekst], ...]: elke zin die eruit kan rollen.
static func teksten(in_: Dictionary) -> Array:
	var uit := []
	for k: String in in_["kaartjes"]: uit.append(["kind", in_["kaartjes"][k][1]])
	var dier: Array = in_.get("begin", []) + in_.get("slot", []) + _bedzinnen(in_)
	for b: Dictionary in (in_["akten"] if stuk(in_) else in_["hinder"].values()):
		for d: Dictionary in b["bij"].values(): dier += d.get("zeg", []) + ([d["roep"][1]] if d.has("roep") else [])
	for h: Dictionary in in_.get("hinder", {}).values(): dier += h.get("hint", [])
	for z: Array in dier: if not ["dier", z[3]] in uit: uit.append(["dier", z[3]])
	return uit
