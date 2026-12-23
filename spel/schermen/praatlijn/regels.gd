# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de praatlijn, zonder beeld: een zin in stukken, zeven dieren met elk een vaste kwaal, en wie er luistert.
##
## Een zin: {"id", "rij": ["kop", "ding", "tal", "staart"], "kop": "Rijd", "ding": "de trein", "tal": "een stukje", "meer": "twee stukjes",
##   "stok": "een stok", "lekker": "een koek", "staart": ["terug"]}. `tal`, `meer`, `stok`, `lekker` mogen ontbreken; zonder `rij` geldt RIJ.
##   var z := begin(zin) ; z = door(z, "olifant") ; z = door(z, "dommel") ; tekst(z) ; merken(z)
## Een merk zegt wat er met de zin gebeurd is; `doet` kiest daarop de grap. Geen merk = de zin kwam heel aan ("echt").

const RIJ := ["kop", "ding", "tal", "staart"]
const DIEREN: Array[String] = ["flap", "bol", "knol", "roest", "olifant", "dons", "dommel"]
const MERKEN: Array[String] = ["stok", "lekker", "meer", "maan", "liever", "kuiken", "kort", "echt"]
## Wat een dier van de zin maakt, voor het plaatje bij zijn kop. Het kind ziet het pas als dat dier het een keer gedaan heeft.
const KWAAL := {"flap": "stok", "bol": "lekker", "knol": "meer", "roest": "maan", "olifant": "liever", "dons": "kuiken", "dommel": "kort"}
const LUISTERT := {"boomhut": ["wacht", "stok", "houdt", "maan", "omhoog", "beneden", "doet"],
	"perron": ["terug_1", "lamp_1", "niets", "stok_terug", "stok_vooruit", "bots", "tunnel", "stoklamp", "stok_kaal", "eraf", "fel", "kuiken"]}
## `in.leeg` = sturen terwijl er een paal leeg is. Met `valt` gebeurt dat een keer echt: het woord valt en de luisteraar krijgt `hoort` (vorm 1). Zonder `valt`
## zegt het maatje een keer `leeg.zeg`; staat dat er niet, dan dit. `in.vol.zeg`: tikt het kind op een kop terwijl elke paal vol is, dan zegt het maatje hoe je wisselt.
const VOL := ["", "komma", "neutraal", "Er is nog een paal leeg. Daar valt een woord."]

# ------------------------------------------------------------------ de zin

static func begin(zin: Dictionary) -> Dictionary:
	var z := {"rij": zin.get("rij", RIJ), "staart": (zin.get("staart", []) as Array).duplicate(), "plak": [], "voor": "", "merk": {},
		"stok": zin.get("stok", "een stok"), "lekker": zin.get("lekker", "een koek"), "meer": zin.get("meer", "")}
	for s: String in ["kop", "ding", "tal"]: z[s] = str(zin.get(s, ""))
	return z

## De zin gaat door een dier; `z` zelf blijft zoals hij was.
static func door(z: Dictionary, dier: String) -> Dictionary:
	var n := z.duplicate(true)
	match dier:
		"flap": _ruil(n, "ding", n["stok"], "stok")
		"bol": _ruil(n, "ding", n["lekker"], "lekker")
		"knol":
			if n["tal"] != "": _ruil(n, "tal", n["meer"], "meer")
			else: n["plak"].append(["en nog een keer", "meer"])
		"roest": n["plak"].append(["tot aan de maan", "maan"])
		"olifant": n["plak"].append(["maar liever niet", "liever"])
		"dons":
			n["voor"] = "Kuiken,"
			n["merk"]["kuiken"] = "voor"
		"dommel":                                  # het laatste stuk valt weg; was dat er net aan geplakt, dan merkt niemand er iets van
			if not n["plak"].is_empty(): n["plak"].pop_back()
			else:
				n["merk"]["kort"] = ""
				if not n["staart"].is_empty(): n["staart"].pop_back()
				else:
					for s: String in _om(n["rij"]):
						if s == "staart" or n[s] == "": continue
						n[s] = ""
						for m: String in n["merk"].keys(): if n["merk"][m] == s: n["merk"].erase(m)
						break
	return n

static func _ruil(n: Dictionary, stuk: String, door_: String, merk: String) -> void:
	for m: String in n["merk"].keys(): if n["merk"][m] == stuk: n["merk"].erase(m)
	n[stuk] = door_
	n["merk"][merk] = stuk

static func _om(rij: Array) -> Array:
	var uit := rij.duplicate()
	uit.reverse()
	return uit

static func merken(z: Dictionary) -> Array[String]:
	var er := {}
	for m: String in z["merk"]: er[m] = true
	for p: Array in z["plak"]: er[p[1]] = true
	var uit: Array[String] = []
	for m in MERKEN: if er.has(m): uit.append(m)
	return uit

## De zin als woorden, elk met het stuk waar het bij hoort: [["Rijd", "kop"], ["de", "ding"], ...].
static func woorden(z: Dictionary) -> Array:
	var stukken: Array = []
	for s: String in z["rij"]:
		if s == "staart": for i in z["staart"].size(): stukken.append([z["staart"][i], "staart%d" % i])
		elif z[s] != "": stukken.append([z[s], s])
	for p: Array in z["plak"]:
		if not stukken.is_empty(): stukken[-1] = [stukken[-1][0] + ",", stukken[-1][1]]
		stukken.append([p[0], "plak_" + p[1]])
	var uit: Array = []
	if z["voor"] != "": uit.append([z["voor"], "voor"])
	for s: Array in stukken: for w: String in str(s[0]).split(" ", false): uit.append([w, s[1]])
	if uit.is_empty(): return uit
	var eerste := 1 if z["voor"] != "" and uit.size() > 1 else -1
	if eerste > 0: uit[1][0] = str(uit[1][0]).left(1).to_lower() + str(uit[1][0]).substr(1)
	uit[-1][0] = str(uit[-1][0]) + "."
	return uit

static func tekst(z: Dictionary) -> String:
	return " ".join(woorden(z).map(func(w: Array) -> String: return w[0]))

static func zin(z: Dictionary) -> String:
	return tekst(begin(z))

## Welke woorden van `na` maakte het dier erbij of anders? Een hoofdletter of leesteken telt niet: het gaat om wat je hoort.
static func anders(voor: Dictionary, na: Dictionary) -> Array[bool]:
	var oud := {}
	for w: Array in woorden(voor): oud[w[1]] = str(oud.get(w[1], "")) + _kaal(w[0]) + " "
	var nieuw := {}
	for w: Array in woorden(na): nieuw[w[1]] = str(nieuw.get(w[1], "")) + _kaal(w[0]) + " "
	var uit: Array[bool] = []
	for w: Array in woorden(na): uit.append(oud.get(w[1], "") != nieuw[w[1]])
	return uit

## Wat er wegviel ("terug", "maar liever niet"), of "".
static func weg(voor: Dictionary, na: Dictionary) -> String:
	var er := {}
	for w: Array in woorden(na): er[w[1]] = true
	return " ".join(woorden(voor).filter(func(w: Array) -> bool: return not er.has(w[1])).map(func(w: Array) -> String: return _kaal(w[0])))

static func _kaal(w: String) -> String:
	return w.to_lower().rstrip(".,")

# ------------------------------------------------------------------ wie luistert

## De eerste regel uit `doet` die klopt; {} als er geen is.
static func regel(doet: Array, merk: Array) -> Dictionary:
	for r: Dictionary in doet: if klopt(r.get("als", []), merk): return r
	return {}

static func klopt(als: Array, merk: Array) -> bool:
	for a: String in als:
		if a == "echt":
			if not merk.is_empty(): return false
		elif a.begins_with("!"):
			if a.substr(1) in merk: return false
		elif not a in merk: return false
	return true

## Een zin langs een rijtje dieren: {"zinnen": [z, z, ...] (voor, na elk dier), "tekst", "merk", "regel"}.
static func stuur(in_: Dictionary, zin_: Dictionary, rijtje: Array) -> Dictionary:
	var zinnen: Array = [begin(zin_)]
	for d: String in rijtje: zinnen.append(door(zinnen[-1], d))
	var m := merken(zinnen[-1])
	return {"zinnen": zinnen, "tekst": tekst(zinnen[-1]), "merk": m, "regel": regel(in_.get("doet", []), m)}

## Alle manieren om de palen vol te zetten, in de volgorde van `dieren`.
static func rijtjes(in_: Dictionary) -> Array:
	var uit: Array = [[]]
	for i in int(in_.get("palen", 1)):
		var langer: Array = []
		for r: Array in uit: for d: String in in_.get("dieren", []): if not d in r: langer.append(r + [d])
		uit = langer
	return uit

## Is er iets op te lossen? (Vorm 2; in de andere vormen is alles raak.)
static func puzzel(in_: Dictionary) -> bool:
	return in_.get("doet", []).any(func(r: Dictionary) -> bool: return r.has("uit"))

## Alle rijtjes die het verhaal verder brengen.
static func goede(in_: Dictionary) -> Array:
	return rijtjes(in_).filter(func(r: Array) -> bool: return stuur(in_, in_["zinnen"][0], r)["regel"].has("uit"))

## Welk rijtje eerst? Het goede; is alles raak, dan een dier dat nog niet aan de beurt was.
static func doel(in_: Dictionary, geweest := []) -> Array:
	var g := goede(in_)
	if not g.is_empty(): return g[0]
	var alle := rijtjes(in_)
	for r: Array in alle: if not r[0] in geweest: return r
	return alle[0]

## De volgende tik vanaf wat er op de palen staat ("" = leeg): een kop, een paal die leeg moet, of "stuur".
static func tik(palen: Array, naar: Array) -> String:
	if palen.size() == 1: return "stuur" if palen[0] == naar[0] else "kop_" + str(naar[0])        # op de enige paal lost de een de ander af
	for i in palen.size(): if palen[i] != "" and palen[i] != naar[i]: return "paal%d" % (i + 1)
	for i in palen.size(): if palen[i] == "": return "kop_" + str(naar[i])
	return "stuur"

## Het rijtje dat het grappigst mis gaat vanaf hier: voor de automatische speler, die ook moet zien dat mis kan.
static func mis(in_: Dictionary, nr := 0) -> Array:
	if not puzzel(in_): return []
	var f := rijtjes(in_).filter(func(r: Array) -> bool: return not stuur(in_, in_["zinnen"][0], r)["regel"].has("uit"))
	return f[(nr * 7 + 1) % f.size()] if not f.is_empty() else []

## Laat dit spel een keer zien hoe een woord van een lege paal valt?
static func toont_leeg(in_: Dictionary) -> bool:
	return in_.get("leeg", {}).has("valt")

static func vol(in_: Dictionary) -> Array:
	return in_.get("leeg", {}).get("zeg", [VOL])

# ------------------------------------------------------------------ het contract: keur, teksten, los_op

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var palen := int(in_.get("palen", 0))
	if not palen in [1, 2]: uit.append("palen: %d kan niet" % palen)
	if not LUISTERT.has(in_.get("achter", "")): uit.append("achter: '%s' ken ik niet" % in_.get("achter", ""))
	for d in in_.get("dieren", []): if not d in DIEREN: uit.append("dier '%s' heeft geen kwaal" % d)
	if in_.get("dieren", []).size() < maxi(palen, 1): uit.append("te weinig dieren voor de palen")
	if in_.get("zinnen", []).is_empty(): return uit + (["geen zinnen"] as Array[String])
	for z: Dictionary in in_["zinnen"]:
		if str(z.get("id", "")) == "" or str(z.get("kop", "")) == "" or str(z.get("ding", "")) == "": uit.append("zin zonder id, kop of ding: %s" % z)
		if z.has("tal") and str(z.get("meer", "")) == "": uit.append("zin %s: `tal` vraagt ook `meer`" % z.get("id"))
		for s in z.get("rij", RIJ): if not s in RIJ: uit.append("zin %s: stuk '%s' ken ik niet" % [z.get("id"), s])
	var doet: Array = in_.get("doet", [])
	if doet.is_empty(): return uit + (["geen `doet`"] as Array[String])
	for r: Dictionary in doet + in_.get("vooraf", []) + ([in_["leeg"]] if toont_leeg(in_) else []):
		for a: String in r.get("als", []): if not a.trim_prefix("!") in MERKEN: uit.append("merk '%s' ken ik niet" % a)
		if not str(r.get("toon", "")) in LUISTERT.get(in_.get("achter", ""), []): uit.append("toon '%s' is er niet in %s" % [r.get("toon", ""), in_.get("achter", "")])
	if not uit.is_empty(): return uit
	for z: Dictionary in in_["zinnen"]: for r: Array in rijtjes(in_):
		if stuur(in_, z, r)["regel"].is_empty(): uit.append("%s via %s: geen regel in `doet`" % [z["id"], " en ".join(r)])
	if toont_leeg(in_) and (not str(in_["leeg"]["valt"]) in zin(in_["zinnen"][0]) or str(in_["leeg"].get("hoort", "")) == ""): uit.append("leeg: `valt` staat niet in de zin, of `hoort` ontbreekt")
	if in_.get("rij", RIJ) != RIJ: uit.append("zet een andere `rij` in de zin zelf")
	if puzzel(in_) and goede(in_).is_empty(): uit.append("geen rijtje geeft een uitkomst")
	if not puzzel(in_) and not in_.has("na") and not in_.has("kies"): uit.append("zonder `uit` in `doet` hoort er `na` of `kies` bij")
	return uit

## Alles wat uit deze vorm kan rollen, voor de toets van de zinnen: [["kind" of "dier", tekst], ...].
static func teksten(in_: Dictionary) -> Array:
	var uit: Array = []
	var er := {}
	var bij := func(wie: String, t: String) -> void:
		if t == "" or er.has(wie + t): return
		er[wie + t] = true
		uit.append([wie, t])
	for z: Dictionary in in_.get("zinnen", []):
		bij.call("kind", zin(z))
		for r: Array in rijtjes(in_): for tussen: Dictionary in stuur(in_, z, r)["zinnen"].slice(1): bij.call("dier", tekst(tussen))
	var los: Array = [in_.get("begin", []), in_.get("slot", []), in_.get("wissel", []), vol(in_), in_.get("vol", {}).get("zeg", [])]
	for r: Dictionary in in_.get("doet", []): los.append(r.get("zeg", []))
	for l: Array in los: for q: Array in l: bij.call("dier", str(q[3]))
	bij.call("dier", str(in_.get("leeg", {}).get("hoort", "")))
	for r: Dictionary in in_.get("vooraf", []): if r.has("roep"): bij.call("dier", str(r["roep"][1]))
	return uit

## De hele oplossing als stappen, zoals een kind haar speelt: elke ballon is een tik op `verder`.
static func los_op(in_: Dictionary) -> Array:
	var uit: Array = []
	var verder := func(n: int) -> void: for i in n: uit.append({"tik": "verder"})
	verder.call(in_.get("begin", []).size())
	uit.append({"lees": 1})
	if toont_leeg(in_):
		uit.append({"tik": "stuur"})
		verder.call(in_["leeg"].get("zeg", []).size() + 1)
	var palen: Array = []
	palen.resize(int(in_.get("palen", 1)))
	palen.fill("")
	var geweest: Array = []
	var keren := 1 if puzzel(in_) or in_.has("kies") else int(in_.get("na", 1))
	for k in keren:
		var naar := doel(in_, geweest)
		while true:
			var t := tik(palen, naar)
			uit.append({"tik": t})
			if t == "stuur": break
			if t.begins_with("paal"): palen[int(t.right(1)) - 1] = ""
			else: palen[maxi(palen.find(""), 0)] = t.trim_prefix("kop_")
		var u := stuur(in_, in_["zinnen"][0], naar)
		for v: Dictionary in in_.get("vooraf", []): if klopt(v.get("als", []), u["merk"]): verder.call(1)
		verder.call(palen.size() + u["regel"].get("zeg", []).size())
		geweest.append_array(naar)
	verder.call(in_.get("slot", []).size())
	if in_.has("kies"): uit.append({"tik": "klaar"})
	return uit
