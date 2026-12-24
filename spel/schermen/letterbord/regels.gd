# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De borden van "De letter is weg", zonder beeld. Er is een letter van een bord gevallen, en in Klaverdal gebeurt wat er staat.
##   letter   de letter die het kind schrijft      plek   de achtergrond      wie   van wie het bord is ("" = niemand)
##   voor/na  wat het kind leest; ze verschillen precies die ene letter      zeg_voor/zeg_na   [wie, gevoel, tekst], na het lezen
## `verhaal`: alleen in een verhaal, nooit los.

const ZEG := "sp_letterbord_"
const BORDEN := {
	"stok": {"letter": "t", "plek": "post", "wie": "flap", "voor": "Wie vindt mijn mooie sok?", "na": "Wie vindt mijn mooie stok?",
		"zeg_voor": [["flap", "schrik", "Een sok? Ik schreef stok! Met een t!"]], "zeg_na": [["flap", "blij", "Ik! Ik vond hem! Hij is van mij! Dat komt goed uit!"]]},
	"klok": {"letter": "l", "plek": "kermis", "wie": "olifant", "voor": "De kok slaat elk uur.", "na": "De klok slaat elk uur.",
		"zeg_voor": [["olifant", "sip", "O. Een kok. Het spijt me. Ik schreef klok."]], "zeg_na": [["olifant", "blij", "Hij slaat heel zacht. Zo schrikt er niemand."]]},
	"kast": {"letter": "s", "plek": "zolder", "wie": "schaap", "voor": "Al mijn wol zit in de kat.", "na": "Al mijn wol zit in de kast.",
		"zeg_voor": [["schaap", "schrik", "In de kat? Ik schreef kast! Met een s!"]], "zeg_na": [["schaap", "neutraal", "Zo. De deur gaat niet meer dicht. Dan is hij vol."]]},
	"broek": {"letter": "r", "plek": "haven", "wie": "roest", "voor": "Mijn natte boek hangt aan de lijn.", "na": "Mijn natte broek hangt aan de lijn.",
		"zeg_voor": [["roest", "schrik", "Mijn boek? Ik schreef broek! Hij was zo groot als een zeil!"]], "zeg_na": [["roest", "blij", "Kijk! Ik voer er eens een week mee. Echt waar. Bijna."]]},
	"kaars": {"letter": "r", "plek": "vuurtoren", "wie": "dommel", "voor": "Steek vanavond de kaas maar aan.", "na": "Steek vanavond de kaars maar aan.",
		"zeg_voor": [["komma", "schrik", "Stop! Blaas uit! Dat is mijn kaas!"], ["dommel", "neutraal", "Kaas geeft geen licht. Ik schreef kaars."]], "zeg_na": [["dommel", "blij", "Mooi. Nu zie ik dat ik slaap."]]},
	"slak": {"letter": "k", "plek": "moestuin", "wie": "knol", "voor": "Pas op, hier woont een sla.", "na": "Pas op, hier woont een slak.",
		"zeg_voor": [["knol", "schrik", "Een sla woont niet! Een sla groeit! Ik schreef slak!"]], "zeg_na": [["knol", "neutraal", "Eén slak. Ik tel hem elk uur. Hij is altijd thuis."]]},
	"bank": {"letter": "n", "plek": "holleboom", "wie": "beer", "voor": "Ga hier lekker op de bak zitten.", "na": "Ga hier lekker op de bank zitten.",
		"zeg_voor": [["beer", "sip", "Dit is een bak. Mijn staart is nat. Ik schreef bank."]], "zeg_na": [["beer", "slaap", "Eén been past er niet op. De rest... zzz."]]},
	"druif": {"letter": "r", "plek": "bakkerij", "wie": "bol", "voor": "Op elke taart hoort een duif.", "na": "Op elke taart hoort een druif.",
		"zeg_voor": [["bol", "schrik", "Ach en wee! Een duif! Ik schreef druif!"]], "zeg_na": [["bol", "sip", "Daar gaat hij. De duif lust ook druif. Ach en wee."]]},
	"muis": {"letter": "i", "plek": "markt", "wie": "komma", "voor": "In deze tas woont een mus.", "na": "In deze tas woont een muis.",
		"zeg_voor": [["komma", "schrik", "Een mus? Ik piep niet. Ik spreek. Ik mis een i!"]], "zeg_na": [["komma", "neutraal", "Zo. Eén letter, en ik ben weer helemaal ik."]]},
	"zeep": {"letter": "p", "plek": "molen", "wie": "leeuw", "voor": "Ik was elk bord met zee.", "na": "Ik was elk bord met zeep.",
		"zeg_voor": [["leeuw", "schrik", "Zee? Er vaart een boot door mijn teil!"]], "zeg_na": [["leeuw", "blij", "Bellen! Kijk, in die ene zit een vis. Dat is pas deftig."]]},
	"bril": {"verhaal": true, "letter": "r", "plek": "markt_tafel", "wie": "dons", "voor": "Wie heeft mijn bil gezien?", "na": "Wie heeft mijn bril gezien?", "zeg_voor": [], "zeg_na": []},
	"boot": {"verhaal": true, "letter": "o", "plek": "markt_zaal", "wie": "", "voor": "Dit is mijn bot.", "na": "Dit is mijn boot.", "zeg_voor": [], "zeg_na": []},
}
const STUK := [ZEG + "stuk", "komma", "neutraal", "Kijk, daar gloeit nog een stukje."]
const ANDERS := [[ZEG + "krul", "komma", "lacht", "Een mooie krul! Nu de letter nog."], [ZEG + "schoon", "komma", "neutraal", "Het bord is weer schoon. Mijn potlood kan nog uren."]]
const KIES := 3

static func zin(id: String, wat: String) -> Array: return [ZEG + id + "_" + wat, BORDEN[id][wat]]

## `wat` = "zeg_voor" of "zeg_na": dierzinnen voor de strook.
static func zeg(id: String, wat: String) -> Array:
	return range(BORDEN[id][wat].size()).map(func(i: int) -> Array: return ["%s%s_%s%d" % [ZEG, id, wat, i + 1]] + BORDEN[id][wat][i])

## Waar de letter hoort: x = welk woord, y = de hoeveelste letter daarin.
static func gat(id: String) -> Vector2i:
	var voor: PackedStringArray = BORDEN[id]["voor"].split(" ")
	var na: PackedStringArray = BORDEN[id]["na"].split(" ")
	for w in mini(voor.size(), na.size()):
		if voor[w] == na[w]: continue
		for i in na[w].length(): if voor[w] == na[w].left(i) + na[w].substr(i + 1): return Vector2i(w, i)
	return Vector2i(-1, -1)

## De borden van deze ronde: [{"id": "stok", "gelezen": false}, ...]. `borden` of `opgaven` = vaste borden (een naam, of {"id", "gelezen"}).
static func opgaven(in_: Dictionary) -> Array:
	var vast: Array = in_.get("borden", in_.get("opgaven", []))
	if not vast.is_empty(): return vast.map(func(b: Variant) -> Dictionary: return {"id": str(b["id"]), "gelezen": bool(b.get("gelezen", false))} if b is Dictionary else {"id": str(b), "gelezen": false})
	var lot := RandomNumberGenerator.new()
	lot.seed = int(in_.get("zaad", 1))
	var rij := []
	for id: String in BORDEN: if not BORDEN[id].has("verhaal"):
		rij.append([1 if id in in_.get("ging", []) else 0, int(in_.get("letters", {}).get(BORDEN[id]["letter"], 0)), lot.randf(), id])
	rij.sort()                                              # eerst wat het kind nog niet deed, dan de letter die het het minst schreef
	var uit := []
	var gehad := {}
	for r: Array in rij:
		var letter: String = BORDEN[r[3]]["letter"]
		if uit.size() >= int(in_.get("kies", KIES)) or gehad.has(letter): continue
		gehad[letter] = true
		uit.append({"id": r[3], "gelezen": false})
	return uit

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	var borden := opgaven(in_)
	if borden.is_empty(): uit.append("geen borden")
	var gehad := {}
	for b: Dictionary in borden:
		var id: String = b["id"]
		if not BORDEN.has(id):
			uit.append("het bord %s bestaat niet" % id)
			continue
		var q: Dictionary = BORDEN[id]
		var g := gat(id)
		if g.x < 0 or q["na"].split(" ")[g.x][g.y] != q["letter"]: uit.append("%s: voor en na verschillen niet precies de %s" % [id, q["letter"]])
		if not Schrijver.bron()["letters"].has(q["letter"]): uit.append("%s: de %s kan het vlak niet" % [id, q["letter"]])
		if gehad.has(q["letter"]): uit.append("%s: de %s komt twee keer" % [id, q["letter"]])
		gehad[q["letter"]] = true
	return uit

static func teksten(in_: Dictionary) -> Array:
	var uit := []
	for b: Dictionary in opgaven(in_):
		var q: Dictionary = BORDEN[b["id"]]
		for w: String in ["voor", "na"]: uit.append(["kind", q[w]])
		for z: Array in q["zeg_voor"] + q["zeg_na"]: uit.append(["dier", z[2]])
	for w: String in ["begin", "weer", "slot"]: for z: Array in in_.get(w, []): uit.append(["dier", z[3]])
	return uit + ([STUK] + ANDERS).map(func(z: Array) -> Array: return ["dier", z[3]])

static func los_op(in_: Dictionary) -> Array:
	var uit := []
	for b: Dictionary in opgaven(in_): uit.append_array(([] if b["gelezen"] else [{"lees": 1}]) + [{"schrijf": BORDEN[b["id"]]["letter"]}, {"lees": 1}])
	return uit
