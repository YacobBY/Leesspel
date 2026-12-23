# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de treinen van Rem, zonder beeld. Een opgave is {"deel": "half", "uur": 6}: half zes, met `uur` zoals je het zegt. Met "later": 2 erbij
## wijst de klok half zes en vraagt Rem naar half acht. Vier uur is nooit het antwoord: die trein is van Tinus.

const DELEN := ["half", "heel", "over", "voor"]
const PLANK := {"half": "half", "heel": "uur", "over": "kwart over", "voor": "kwart voor"}
const MINUUT := {"half": -30, "heel": 0, "over": 15, "voor": -15}
const UREN := ["één", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen", "tien", "elf", "twaalf"]
const STAPPEN := [["heel", "half"], ["over", "voor"], ["later"]]

const BEGIN := [["sp_treinen_b1", "das", "neutraal", "Ik heb drie treinen. In elke trein zit een stukje muziek."], ["sp_treinen_b2", "das", "neutraal", "Ik hoor alleen wat er in de hoorn komt."],
	["sp_treinen_b3", "komma", "neutraal", "Er staat niets op het bord. De klok doet het wel."]]
const WEER := [["sp_treinen_w1", "das", "neutraal", "Drie treinen. Ik sta klaar. Op de rem."]]
const VRAAG := [["sp_treinen_v1", "das", "neutraal", "Zeg maar welke trein er nu mag komen."], ["sp_treinen_v2", "das", "neutraal", "De volgende staat te wachten. Hoe laat is het nu?"]]
const NU := ["sp_treinen_nu", "das", "neutraal", "Kijk eerst goed op de klok. Zo laat is het nu."]
const LATER := [["sp_treinen_l1", "das", "neutraal", "De laatste komt pas één uur later. Hoe laat is dat?"], ["sp_treinen_l2", "das", "neutraal", "De laatste komt pas twee uur later. Hoe laat is dat?"],
	["sp_treinen_l3", "das", "neutraal", "De laatste komt pas drie uur later. Hoe laat is dat?"]]
## Dat blijft bij de klok hangen zolang het kind legt.
const BORDJE := ["één uur later", "twee uur later", "drie uur later"]
## Deze hints komen in plaats van die uit los.json: de kleine wijzer is bij half en kwart voor nog op weg, en bij `later` gaat het eerst om het bordje.
const HINTS := {"weg": [["sp_treinen_h1w", "komma", "denkt", "Kijk, waar gaat de kleine wijzer heen?"]],
	"later": [["sp_treinen_h1l", "komma", "denkt", "Kijk eens naar het bordje bij de klok."], ["sp_treinen_h2l", "komma", "neutraal", "Zie je de lichte wijzer? Die loopt vast vooruit."]]}
const ANDERS := {"slaap": ["sp_treinen_slaap", "slaper", "neutraal", "Zachtjes, graag. Bij ons is het nog nacht."], "strand": ["sp_treinen_strand", "strandgast", "neutraal", "Is dit het strand? Nee? Dan rijden wij door."],
	"pompoen": ["sp_treinen_pompoen", "das", "neutraal", "Pompoenen. Dat zei de hoorn."], "vier": ["sp_treinen_vier", "das", "neutraal", "Vier uur? Die trein is van Tinus. Die bewaar ik."]}
const WEG := ["sp_treinen_weg", "das", "neutraal", "Ik doe wat ik hoor. Dus ik rij weer weg."]
const GOED := [["sp_treinen_g1", "das", "blij", "Eén trommel. Hij tikt mooi. Net een wiel."], ["sp_treinen_g2", "das", "blij", "Eén toeter. Die hoor ik door mijn watten heen."],
	["sp_treinen_g3", "das", "blij", "En daar is het lied. Nu is het af."]]
const TINUS := [["sp_treinen_t1", "wasbeer", "neutraal", "Dat is de vroege."], ["sp_treinen_t2", "wasbeer", "neutraal", "Die is ook te vroeg."], ["sp_treinen_t3", "wasbeer", "neutraal", "Nog een vroege. Druk vandaag."]]
const LIED := "Alles klaar, speel maar een vrolijk lied!"
const SLOT := [["sp_treinen_slot", "das", "blij", "Ik hoor het niet. Ik voel het in mijn voeten."]]

## Wat er omgeroepen moet worden: [deel, uur].
static func antwoord(o: Dictionary) -> Array: return [str(o["deel"]), int(o["uur"]) + int(o.get("later", 0))]
static func minuten(deel: String, uur: int) -> int: return posmod(uur * 60 + int(MINUUT[deel]), 720)
## Het uur waar de kleine wijzer naar op weg is; 0 = hij is er al of net voorbij.
static func op_weg(o: Dictionary) -> int: return int(o["uur"]) if o["deel"] in ["half", "voor"] else 0
static func hints(o: Dictionary, gewoon: Array) -> Array:
	var eigen: Array = HINTS["later"] if int(o.get("later", 0)) > 0 else HINTS["weg"] if op_weg(o) > 0 else []
	return eigen.map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]}) + gewoon.slice(eigen.size())
static func soort(o: Dictionary) -> String: return "later" if int(o.get("later", 0)) > 0 else str(o["deel"])

## Zoals het op het bord hangt: "half zes", maar "zes uur".
static func tijd(deel: String, uur: int) -> String: return "%s uur" % UREN[uur - 1] if deel == "heel" else "%s %s" % [PLANK[deel], UREN[uur - 1]]
static func zin(deel: String, uur: int) -> Array: return ["sp_treinen_%s_%d" % [deel, uur], "De trein van %s mag komen." % tijd(deel, uur)]

## Vier uren op de plankjes: het goede, dat van de klok, een eerder, een later, en een dat drie verder ligt. Van laag naar hoog.
static func uren(o: Dictionary) -> Array:
	var goed: int = antwoord(o)[1]
	var uit := [goed]
	for u: int in [int(o["uur"]), goed - 1, goed + 1, goed + 3 if goed < 10 else goed - 3]:
		var v := posmod(u - 1, 12) + 1
		if not v in uit and uit.size() < 4: uit.append(v)
	uit.sort()
	return uit

## Welke trein er komt: "goed", of een grap die laat zien wat er niet klopt.
static func trein(o: Dictionary, deel: String, uur: int) -> String:
	var a := antwoord(o)
	if deel == a[0] and uur == a[1]: return "goed"
	if deel == "heel" and uur == 4: return "vier"
	if deel == a[0]: return "slaap"
	return "strand" if uur == a[1] and deel in STAPPEN[1] and a[0] in STAPPEN[1] else "pompoen"

static func opgaven(in_: Dictionary) -> Array:
	if in_.has("opgaven"): return in_["opgaven"].duplicate(true)
	var r := RandomNumberGenerator.new()
	r.seed = int(in_.get("zaad", randi()))
	var ging: Array = in_.get("ging", [])
	var gehad := []
	var uit := []
	for i in int(in_.get("kies", 3)):
		var stap: Array = STAPPEN[i % 3]
		var nieuw := stap.filter(func(s: String) -> bool: return not s in ging)
		var wat: String = _een(r, nieuw if not nieuw.is_empty() else stap)
		var o := {}
		while o.is_empty() or antwoord(o)[1] in gehad or not keur_opgave(o).is_empty():       # elk uur een keer
			o = {"deel": wat if wat != "later" else _een(r, STAPPEN[0]), "uur": r.randi_range(1, 12)}
			if wat == "later": o["later"] = r.randi_range(1, 3)
			if gehad.size() >= 10: gehad.clear()
		gehad.append(antwoord(o)[1])
		uit.append(o)
	return uit

static func _een(r: RandomNumberGenerator, l: Array) -> Variant: return l[r.randi_range(0, l.size() - 1)]

static func keur_opgave(o: Dictionary) -> String:
	if not DELEN.has(o.get("deel")) or not int(o.get("uur", 0)) in range(1, 13): return "deel of uur bestaat niet"
	var later := int(o.get("later", 0))
	if later < 0 or later > 3 or later > 0 and not o["deel"] in STAPPEN[0]: return "later kan een, twee of drie zijn, bij heel of half"
	if int(o["uur"]) + later > 12: return "over de twaalf heen"
	return "vier uur is van Tinus" if o["deel"] == "heel" and (antwoord(o)[1] == 4 or int(o["uur"]) == 4) else ""

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var l := opgaven(in_)
	if l.is_empty(): uit.append("geen opgaven")
	for i in l.size():
		var f := keur_opgave(l[i])
		if f != "": uit.append("opgave %d: %s" % [i + 1, f])
	return uit

static func teksten(in_: Dictionary) -> Array:
	var uit := []
	for l: Array in [in_.get("begin", []), in_.get("weer", []), in_.get("slot", []), BEGIN, WEER, VRAAG, [NU], LATER, HINTS["weg"], HINTS["later"], ANDERS.values(), [WEG], GOED, TINUS, SLOT]:
		for z: Variant in l: if z is Array: uit.append(["dier", z[3]])
	for d: String in DELEN: for u in range(1, 13): uit.append(["kind", zin(d, u)[1]])
	return uit + [["kind", LIED]]

static func los_op(in_: Dictionary) -> Array:
	var uit := []
	for o: Dictionary in opgaven(in_):
		var a := antwoord(o)
		uit += [{"tik": "deel_" + a[0]}, {"tik": "uur%d" % (uren(o).find(a[1]) + 1)}, {"tik": "roep"}, {"lees": 1}]
	return uit + [{"lees": 1}]
