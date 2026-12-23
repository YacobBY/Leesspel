# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De mutsen zonder beeld: welke bedden er zijn, wat er gebeurt bij elk getal dat het kind schrijft, en alle zinnen. Een bed is [rijen, lang]: zoveel rijen
## naar achteren, zoveel kroppen op een rij.
##   "in": {"kies": 3, "opgaven": [[4, 7]], "zaad": 5, "ging": ["4x7"], "keer": 0, "begin": Z[], "weer": Z[], "slot": Z[], "toneel": "kas"}      alles mag weg
## toneel: "tuin" (de moestuin bij nacht, in de sneeuw; dat is het gewone) of "kas" (overdag in de kas van Knol, aflevering 3)

const BEDDEN := [[[2, 6], [2, 7], [2, 8], [2, 9], [2, 10], [3, 10], [4, 10], [5, 5], [5, 10]],
	[[3, 5], [4, 5], [5, 6], [5, 7], [5, 8], [5, 9], [3, 4], [3, 6], [4, 4]],
	[[3, 7], [3, 8], [3, 9], [4, 6], [4, 7], [4, 8], [4, 9]]]
const OVER := 6                            ## zoveel mutsen te veel krijgen nog een eigen kop; daarboven sneeuwt het mutsen
const WACHT := ["sp_mutsen_wacht", "Wacht even, ik tel nog een keer."]
const KOP := "Hoeveel mutsen?"
## Wat Komma zegt als het vlak een getal niet kan lezen: de eerste keer, en als de rij voorbeelden erbij komt. En als er een cijfer in spiegelschrift stond.
const NOG := [["sp_mutsen_krul", "komma", "lacht", "Een mooie krul! Nu het getal nog."], ["sp_mutsen_rijtje", "komma", "blij", "Kijk, zo schrijf ik ze. Nu jij weer."]]
const OM := ["sp_mutsen_om", "komma", "blij", "Eén keek de andere kant op. Ik draaide hem om."]
const DOEN := [["sp_mutsen_doe1", "Knol, geef elke krop een warme muts!"], ["sp_mutsen_doe2", "Pak de mutsen maar, de deken mag eraf!"], ["sp_mutsen_doe3", "Gooi alle mutsen maar hoog in de lucht!"]]
const LAATST := ["sp_mutsen_slaap", "Slaap maar lekker, lieve kroppen sla!"]
const ZINNEN := {
	"begin": [["sp_mutsen_b1", "knol", "sip", "Het wordt koud vannacht. Mijn sla heeft niets op."], ["sp_mutsen_b2", "knol", "neutraal", "Wolle breide mutsen. Geen dier past erin. Een krop sla wel!"],
		["sp_mutsen_b3", "knol", "neutraal", "Hoeveel mutsen moet ik pakken? De deken blijft nog dicht."]],
	"weer": [["sp_mutsen_weer", "knol", "neutraal", "Weer een koude nacht. En weer kale sla."]],
	"slot": [["sp_mutsen_slot", "komma", "blij", "Er past eindelijk iets van Wolle. Dat mag zij horen."]],
	"bed1": [["sp_mutsen_bed2", "knol", "neutraal", "Dit bed ook nog. Hoeveel mutsen zijn het hier?"]],
	"bed2": [["sp_mutsen_bed3", "knol", "neutraal", "En dan het laatste bed. Zij bibberen al."]],
	"rij": [["sp_mutsen_rij", "knol", "schrik", "Eén hele rij is nog kaal. Die rij kijkt boos."]],
	"weinig": [["sp_mutsen_weinig", "knol", "schrik", "Brr! Ik hoor blaadjes klapperen. Deken erop, gauw!"]],
	"over1": [["sp_mutsen_over1", "knol", "neutraal", "Er is een muts over. De slak wil hem wel!"]],
	"over2": [["sp_mutsen_over2", "knol", "neutraal", "Er zijn mutsen over. De slak heeft er nu twee."]],
	"over3": [["sp_mutsen_over3", "knol", "neutraal", "Er zijn mutsen over. De slak heeft er nu drie."]],
	"sneeuw": [["sp_mutsen_sneeuw", "knol", "schrik", "Help! Het sneeuwt mutsen! Waar ben ik?"]],
	"klopt0": [["sp_mutsen_klopt1", "knol", "blij", "Elke krop een muts! Ik telde mee. Het klopt."]],
	"klopt1": [["sp_mutsen_klopt2", "knol", "blij", "Kijk, die ene zet hem scheef. Dat vindt hij mooi."]],
	"klopt2": [["sp_mutsen_klopt3", "knol", "neutraal", "Hoor je dat? Zij snurken. Heel zacht en heel groen."]],
}

static func naam(bed: Array) -> String: return "%dx%d" % [bed[0], bed[1]]
static func hoeveel(bed: Array) -> int: return int(bed[0]) * int(bed[1])

static func is_bed(b: Variant) -> bool:
	return b is Array and b.size() == 2 and b.all(func(n: Variant) -> bool: return n is float or n is int) and BEDDEN.any(func(l: Array) -> bool: return l.has([int(b[0]), int(b[1])]))

## De bedden van deze ronde: eerst makkelijk, dan lastiger. Wat het kind al zelf kon komt alleen als er niets anders meer is.
static func opgaven(in_: Dictionary) -> Array:
	if in_.has("opgaven"): return in_["opgaven"].map(func(b: Array) -> Array: return [int(b[0]), int(b[1])])
	var lot := RandomNumberGenerator.new()
	lot.seed = int(in_.get("zaad", 1))
	var uit := []
	for i in int(in_.get("kies", 3)):
		var kan: Array = BEDDEN[mini(i, 2)].filter(func(b: Array) -> bool: return not b in uit)
		var nieuw := kan.filter(func(b: Array) -> bool: return not naam(b) in in_.get("ging", []))
		if not nieuw.is_empty(): kan = nieuw
		uit.append(kan[lot.randi() % kan.size()])
	return uit

## Wat er gebeurt met n mutsen: "klopt", "rij" (de achterste rij is kaal), "weinig", "over" of "sneeuw".
static func uitkomst(bed: Array, n: int) -> String:
	var over := n - hoeveel(bed)
	return "klopt" if over == 0 else "rij" if over == -int(bed[1]) else "weinig" if over < 0 else "over" if over <= OVER else "sneeuw"

## Waar muts i terechtkomt: ["krop", rij, plaats], ["slak", de hoeveelste], ["stroman"], ["knol"], ["komma"], ["maan"] of ["hoop", de hoeveelste].
static func waar(bed: Array, i: int, n: int) -> Array:
	var e := i - hoeveel(bed)
	if e < 0: return ["krop", i / int(bed[1]), i % int(bed[1])]
	if uitkomst(bed, n) == "sneeuw": return ["maan"] if e == 0 else ["hoop", e - 1]
	return ["slak", e] if e < 3 else [["stroman", "knol", "komma"][e - 3]]

## De zinnen bij een uitkomst; `nr` = het hoeveelste bed.
static func zeg(bed: Array, n: int, nr: int) -> Array:
	var u := uitkomst(bed, n)
	return ZINNEN["klopt%d" % mini(nr, 2) if u == "klopt" else "over%d" % mini(n - hoeveel(bed), 3) if u == "over" else u]

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	if in_.has("opgaven"):
		if not in_["opgaven"] is Array or in_["opgaven"].is_empty(): uit.append("opgaven: een lijst van [rijen, lang]")
		else: for b: Variant in in_["opgaven"]: if not is_bed(b): uit.append("opgaven: %s is geen bed dat mag" % [b])
	if not int(in_.get("kies", 3)) in range(1, 6): uit.append("kies: 1 tot en met 5")
	if not in_.get("toneel", "tuin") in ["tuin", "kas"]: uit.append("toneel: tuin of kas")
	return uit

static func teksten(in_: Dictionary) -> Array:
	var uit := (DOEN + [WACHT, LAATST]).map(func(z: Array) -> Array: return ["kind", z[1]])
	for k: String in ZINNEN: for z: Variant in in_.get(k, ZINNEN[k]): uit.append(["dier", z[3] if z is Array else z["tekst"]])
	for z: Array in NOG + [OM]: uit.append(["dier", z[3]])
	return uit + [["dier", KOP]]

## Per bed: het getal schrijven en de bovenste zin lezen; aan het eind nog een zin.
static func los_op(in_: Dictionary) -> Array:
	var uit := []
	for b: Array in opgaven(in_): uit.append_array([{"schrijf": hoeveel(b)}, {"lees": 1}])
	return uit + [{"lees": 1}]
