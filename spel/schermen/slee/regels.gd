# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de slee, zonder beeld: een boom van splitsingen met steeds twee borden. Het laatste bord is het einde.
##
## `in` (aflevering 3, hoofdstuk 6 van de tekening):
##   "bobbels": [2, 1, 1, 1]        hoeveel bobbels voor elke splitsing, en na de laatste
##   "borden": [[A, B], {"a": [A, B], ...}, ...]      per splitsing twee borden [id, zin-id, tekst]; vanaf de tweede per vorig bord
##   "eindes": {id: {"plek", "beeld", "zeg": Z[], "bij": Z[]}}      `bij` als het pakje daar hoort
##   "doel": "bed" of "" (elk einde is goed)     "briefje": [[id, tekst], ...], een regel per splitsing     "last": "pakje"
##   "mee": {bord: beeld}     "onthoud": {bord: uitkomst}     "lang": [figuur, ...]     "roept", "wint", "verliest": {bord: Z[]}
##   "terug_kort": Z[] = in plaats van "terug", als de rit pas later misging: de volgende begint bij het bord waar het misging (goed_begin)
##   "namen": {zin-id: naam} = wie er roept bij een losse ballon      "kijkers": [figuur, ...] = wie langs de lange slee staat te zwaaien
##   "nacht": true = na het slot wordt het donker; het verhaal gaat dan verder met `ga <plek> <staplek> nacht`
##   "begin", "vanzelf", "kies", "terug", "slot": Z[]      Z = [zin-id, figuur, gevoel, tekst]; figuur "roep" = een losse ballon van het beeld
##   "onderweg": Z[] = op de lange slee roept er na elke hop een iets, zonder dat iemand stopt; de laatste uit de rij komt na de splitsing
##   "meeroep": {bord: Z[]} = wat er roept als het op de slee springt      "achteraan": {"mits": voorwaarde} = het maatje glijdt erachteraan op een bakblik
## Een `weg` is de lijst van gekozen borden.

const EINDES: Array[String] = ["einde_wak", "einde_hut", "einde_oven", "einde_zolder", "einde_troon", "einde_meel", "einde_tent", "einde_bed", "einde_zaal", "einde_hoop"]
const MEE: Array[String] = ["mee_pop", "mee_sjaal", "mee_broek", "mee_vis", "mee_bord", "mee_egel", "mee_kussen", "mee_klok", "bal"]
const OMWEG_KEER := 2

static func splitsingen(in_: Dictionary) -> int:
	return (in_.get("borden", []) as Array).size()

## De twee borden die je ziet als je deze weg gekomen bent; [] = er zijn er geen meer.
static func paar(in_: Dictionary, weg: Array) -> Array:
	var b: Array = in_.get("borden", [])
	if weg.size() >= b.size(): return []
	var hier: Variant = b[weg.size()]
	return hier if hier is Array else (hier as Dictionary).get(weg[-1], []) if not weg.is_empty() else []

## Alle wegen van boven naar beneden.
static func wegen(in_: Dictionary, vanaf: Array = []) -> Array:
	if vanaf.size() >= splitsingen(in_): return [vanaf]
	var uit: Array = []
	for b: Array in paar(in_, vanaf): uit.append_array(wegen(in_, vanaf + [b[0]]))
	return uit

## De eerste weg die op `doel` uitkomt; zonder doel gewoon de eerste. [] = er is er geen.
static func weg_naar(in_: Dictionary, doel: String) -> Array:
	for w: Array in wegen(in_): if doel == "" or not w.is_empty() and w[-1] == doel: return w
	return []

## Het kaartje (1 of 2) van het bord op de goede weg; 0 = van hier kom je er niet meer.
static func goed_bord(in_: Dictionary, weg: Array) -> int:
	var p := paar(in_, weg)
	for i in p.size():
		for w: Array in wegen(in_, weg + [p[i][0]]): if in_.get("doel", "") == "" or w[-1] == in_["doel"]: return i + 1
	return 0

## Het begin van deze weg dat nog op de goede weg lag: tot aan het eerste verkeerde bord.
static func goed_begin(in_: Dictionary, weg: Array) -> Array:
	if in_.get("doel", "") == "": return []
	for i in weg.size():
		var hier := weg.slice(0, i)
		var g := goed_bord(in_, hier)
		if g == 0 or paar(in_, hier)[g - 1][0] != weg[i]: return hier
	return []

## Een bord dat niet naar het doel gaat; 0 = elk bord is goed.
static func omweg(in_: Dictionary, weg: Array) -> int:
	if in_.get("doel", "") == "" or paar(in_, weg).size() < 2: return 0
	var g := goed_bord(in_, weg)
	return 3 - g if g > 0 else 0

## Is dit het einde waar het om ging? Dan de naam van de uitkomst, anders "". `gehad` = elk bord dat in deze beurt ooit gekozen is.
static func uitkomst(in_: Dictionary, einde: String, gehad: Array) -> String:
	if in_.get("doel", "") != "" and einde != in_["doel"]: return ""
	if in_.has("lang"): return einde
	for b: String in in_.get("onthoud", {}): if b in gehad: return in_["onthoud"][b]
	return "goed"

## Alle uitkomsten die er kunnen zijn.
static func uitkomsten(in_: Dictionary) -> Array:
	if in_.has("lang"): return wegen(in_).map(func(w: Array) -> String: return w[-1])
	return ["goed"] + in_.get("onthoud", {}).values()

## De stappen van een hele rit: elke bobbel een hop, elke splitsing een bord.
static func los_op(in_: Dictionary) -> Array:
	var uit: Array = []
	var weg: Array = []
	for i in splitsingen(in_) + 1:
		for _j in int(in_["bobbels"][i]): uit.append({"tik": "hop"})
		if i == splitsingen(in_): break
		var g := goed_bord(in_, weg)
		if g == 0: return []
		uit.append({"lees": g})
		weg.append(paar(in_, weg)[g - 1][0])
	return uit

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var n := splitsingen(in_)
	if n < 1: return ["borden: er is geen splitsing"]
	if not in_["borden"][0] is Array: return ["borden: de eerste splitsing is een lijst van twee borden"]
	if (in_.get("bobbels", []) as Array).size() != n + 1: uit.append("bobbels: %d getallen nodig (voor elke splitsing een, en een na de laatste)" % (n + 1))
	var eindes: Dictionary = in_.get("eindes", {})
	var ids := {}
	for i in n:
		var paren: Array = [in_["borden"][i]] if in_["borden"][i] is Array else (in_["borden"][i] as Dictionary).values()
		for p: Array in paren:
			if p.size() != 2: uit.append("borden: bij splitsing %d staan %d borden, het zijn er altijd twee" % [i + 1, p.size()])
			for b: Array in p:
				if b.size() != 3 or str(b[2]).strip_edges() == "": uit.append("borden: %s is geen [id, zin-id, tekst]" % [b])
				ids[b[0]] = true
			if p.size() == 2 and p[0][2] == p[1][2]: uit.append("borden: twee keer '%s'" % p[0][2])
	for w: Array in wegen(in_):
		if w.size() < n: uit.append("borden: na %s is er geen splitsing %d" % [w, w.size() + 1])
		elif not eindes.has(w[-1]): uit.append("eindes: '%s' is er niet" % w[-1])
	for e: String in eindes:
		if not eindes[e].get("beeld", "") in EINDES: uit.append("eindes: beeld '%s' van %s ken ik niet; wel %s" % [eindes[e].get("beeld", ""), e, EINDES])
		if str(eindes[e].get("plek", "")) == "": uit.append("eindes: %s heeft geen plek" % e)
	for b: String in in_.get("mee", {}):
		if not in_["mee"][b] in MEE: uit.append("mee: '%s' ken ik niet; wel %s" % [in_["mee"][b], MEE])
		if not ids.has(b): uit.append("mee: er is geen bord '%s'" % b)
	for b: String in in_.get("onthoud", {}): if not ids.has(b): uit.append("onthoud: er is geen bord '%s'" % b)
	var doel := str(in_.get("doel", ""))
	if doel != "" and weg_naar(in_, doel).is_empty(): uit.append("doel: geen enkele weg komt uit bij '%s'" % doel)
	if in_.has("briefje") and (in_["briefje"] as Array).size() != n: uit.append("briefje: %d regels bij %d splitsingen" % [(in_["briefje"] as Array).size(), n])
	if in_.has("briefje") and doel == "": uit.append("briefje: zonder doel is er geen weg om op te schrijven")
	for soort: String in ["roept", "wint", "verliest", "meeroep"]: for b: String in in_.get(soort, {}): if not ids.has(b): uit.append("%s: er is geen bord '%s'" % [soort, b])
	return uit

static func teksten(in_: Dictionary) -> Array:
	var uit: Array = []
	for laag: Variant in in_.get("borden", []):
		for p: Array in ([laag] if laag is Array else (laag as Dictionary).values()): for b: Array in p: uit.append(["kind", b[2]])
	for r: Array in in_.get("briefje", []): uit.append(["kind", r[1]])
	var zinnen: Array = []
	for k: String in ["begin", "vanzelf", "kies", "terug", "terug_kort", "slot", "onderweg"]: zinnen.append_array(in_.get(k, []))
	for k: String in ["roept", "wint", "verliest", "meeroep"]: for z: Array in in_.get(k, {}).values(): zinnen.append_array(z)
	for e: Dictionary in in_.get("eindes", {}).values(): zinnen.append_array(e.get("zeg", []) + e.get("bij", []))
	for z: Variant in zinnen: uit.append(["dier", z[3] if z is Array else z["tekst"]])
	return uit
