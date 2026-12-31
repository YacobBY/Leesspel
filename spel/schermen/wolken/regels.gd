# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De woorden, de wensen en de zinnen van De wolken van Soes, zonder beeld. Een opgave is [wens, [woord, woord, woord]]: precies een woord past bij de wens.
## Een verhaal mag er een eigen vraag bij geven: [wens, [woord x 3], [id, wie, gevoel, tekst]]. Dan vraagt Soes dat; wat past blijft van de wens.

const PER := 3
const FIGUUR := "dommel"
## Per woord: de toverzin die het kind leest, en wat iemand zegt als de wolk het geworden is: [wie, gevoel, tekst].
const WOORDEN := {
	"vis": ["Kom wolk, word maar een dikke vis!", ["dommel", "neutraal", "Dag vis. Kom eens wat lager."]],
	"sok": ["Kom wolk, word maar een oude sok!", ["dommel", "neutraal", "Eén sok. De andere ligt vast in zee."]],
	"pan": ["Kom wolk, word maar een grote pan!", ["dommel", "neutraal", "Een pan vol lucht. Dat is licht eten."]],
	"jas": ["Kom wolk, word maar een warme jas!", ["dommel", "neutraal", "Een lege jas. Wie loopt er nu in zijn hemd?"]],
	"hoed": ["Kom wolk, word maar een hoge hoed!", ["dommel", "neutraal", "Een hoed zonder hoofd. Die denkt vast ook na."]],
	"slak": ["Kom wolk, word maar een snelle slak!", ["dommel", "neutraal", "Snel? Hij hangt er nog. Dat is snel genoeg."]],
	"kaas": ["Kom wolk, word maar een ronde kaas!", ["komma", "blij", "Kaas! Zo groot! En ik heb geen ladder."]],
	"muis": ["Kom wolk, word maar een dappere muis!", ["komma", "blij", "Dat ben ik. Maar dan zo groot als ik me voel."]],
	"beer": ["Kom wolk, word maar een lieve beer!", ["dommel", "slaap", "Hij gaapt. Nu moet ik ook."]],
	"gans": ["Kom wolk, word maar een deftige gans!", ["dommel", "neutraal", "Hij lijkt op Oma Dons. Zeg het haar niet."]],
	"fiets": ["Kom wolk, word maar een rode fiets!", ["dommel", "neutraal", "Rood? Ik zie wit. Ik zeg er niets van."]],
	"zwaan": ["Kom wolk, word maar een mooie zwaan!", ["dommel", "neutraal", "Hij buigt. Eindelijk iemand met manieren."]],
}
## Per wens: wat Soes vraagt, wat past, wat er nooit naast hangt (daar zegt een kind terecht ook ja op), en wat ze zegt als het niet past.
const WENSEN := {
	"zwemt": ["Ik wil iets zien dat zwemt.", ["vis", "gans", "zwaan"], ["beer", "muis", "slak"], "Zwemmen doet hij niet. Drijven wel."],
	"warm": ["Ik wil iets zien dat lekker warm is.", ["sok", "jas"], ["beer", "muis", "pan", "hoed"], "Warm? Het is een wolk. Hij is nat."],
	"kop": ["Ik wil iets voor op mijn kop.", ["hoed"], ["pan"], "Te groot voor mijn kop. Te nat ook."],
	"soep": ["Ik wil iets zien waar soep in past.", ["pan"], ["hoed"], "Soep valt erdoor. Het blijft een wolk."],
	"kruipt": ["Ik wil iets zien dat kruipt.", ["slak"], ["muis", "beer"], "Kruipen doet hij niet. Hij hangt. Dat kan ik ook."],
	"eten": ["Ik heb trek. Ik wil iets lekkers zien.", ["kaas"], ["muis", "gans", "vis", "zwaan", "pan"], "Eten kan ik het niet. Kijken wel."],
	"piept": ["Ik wil iets zien dat piept. Heel zacht, graag.", ["muis"], ["fiets"], "Hij piept niet. Hij is stil. Ook goed."],
	"bromt": ["Ik wil iets zien dat bromt.", ["beer"], ["fiets"], "Ik hoor niets. Misschien bromt hij straks."],
	"rijdt": ["Ik wil iets zien dat rijdt.", ["fiets"], [], "Hij rijdt niet. Hij wacht op de wind."],
}
const ZINNEN := {
	"begin": [["sp_wolken_b1", "dommel", "neutraal", "Ik lig hier al een uur. Elke wolk is gewoon een wolk."], ["sp_wolken_b2", "dommel", "neutraal", "Schrijf jij er iets van? Dan heb ik wat te zien."]],
	"papier": [["sp_wolken_p1", "dommel", "neutraal", "Kijk. Wolken van papier. Er staat niets op."], ["sp_wolken_p2", "dommel", "neutraal", "Dat leest niet fijn. Schrijf jij er iets van?"]],
	"weer": [["sp_wolken_weer", "dommel", "neutraal", "Er drijven weer nieuwe wolken. Ze zeggen mij niets."]],
	"slot": [["sp_wolken_s1", "dommel", "blij", "Nu lijkt alles ergens op. Zelfs ik."]],
}
const WELTERUSTEN := ["sp_wolken_nacht", "Slaap lekker, Soes, en droom maar mooi."]
const DENKT := [["sp_wolken_s2", "dommel", "slaap", "Ik slaap niet, ik denk."]]
## Per deel van het spel drie hints van Komma. Die van het schrijven staan ook in los.json.
const HINTS := {
	"kies": [["sp_wolken_k1", "komma", "denkt", "Lees elke wolk nog eens. Wat wil Soes zien?"], ["sp_wolken_k2", "komma", "neutraal", "Kijk in de ballon van Soes. Daar staat het nog."],
		["sp_wolken_k3", "komma", "blij", "Zie je die ene wolk? Die wil graag omhoog."]],
	"schrijf": [["sp_wolken_h1", "komma", "denkt", "Kijk eens goed naar de letters op de wolk."], ["sp_wolken_h2", "komma", "neutraal", "Kijk waar het lichtje vliegt. Volg het met je vinger."],
		["sp_wolken_h3", "komma", "blij", "Kijk, mijn potlood doet het voor. Nu jij."]],
}

static func past(wens: String, woord: String) -> bool: return woord in WENSEN[wens][1]

## Mag dit rijtje? Precies een woord past, en er hangt niets naast waar je ook ja op kunt zeggen.
static func mag(wens: String, rij: Array) -> bool:
	return rij.filter(func(w: String) -> bool: return past(wens, w)).size() == 1 and not rij.any(func(w: String) -> bool: return w in WENSEN[wens][2])

## Zo lang mogen de woorden van stap 1, 2 en 3 zijn; in stap 3 hangt hoogstens een woord van vijf.
static func _in_stap(woord: String, stap: int) -> bool: return stap == 2 or woord.length() == 3 + stap

## [[wens, [woord x 3]], ...]: gegeven, of gekozen met het zaad. Geen woord hangt er in een ronde twee keer, en wat het kind al schreef komt achteraan.
static func opgaven(in_: Dictionary) -> Array:
	var vast: Array = in_.get("opgaven", in_.get("woorden", []))
	if not vast.is_empty(): return vast.duplicate(true)
	var lot := RandomNumberGenerator.new()
	lot.seed = int(in_.get("zaad", 1))
	var ging: Array = in_.get("ging", [])
	var uit := []
	var op := []
	var kies := int(in_.get("kies", 3))
	for nr in kies:
		var stap := mini(nr, 2) if kies > 1 else 1
		var kan := _rijtjes(stap, op, uit.map(func(o: Array) -> String: return o[0]))
		if kan.is_empty(): kan = _rijtjes(stap, [], [uit[-1][0]])
		for eis: Callable in [func(o: Array) -> bool: return o[1].all(func(w: String) -> bool: return not w in ging), func(o: Array) -> bool: return not goed(o) in ging]:
			var beter := kan.filter(eis)
			if beter.is_empty(): continue
			kan = beter
			break
		var wensen := {}                                   # eerst de wens, dan het rijtje: anders wint een wens waar veel naast mag
		for o: Array in kan: wensen[o[0]] = true
		var wens: String = wensen.keys()[lot.randi() % wensen.size()]
		kan = kan.filter(func(o: Array) -> bool: return o[0] == wens)
		var rij: Array = kan[lot.randi() % kan.size()][1]
		for i in [2, 1]:
			var j := lot.randi_range(0, i)
			var w: String = rij[i]
			rij[i] = rij[j]
			rij[j] = w
		op.append_array(rij)
		uit.append([wens, rij])
	return uit

static func _rijtjes(stap: int, op: Array, gehad: Array) -> Array:
	var w := WOORDEN.keys().filter(func(q: String) -> bool: return _in_stap(q, stap) and not q in op)
	var uit := []
	for wens: String in WENSEN:
		if wens in gehad: continue
		for a in w.size(): for b in range(a + 1, w.size()): for c in range(b + 1, w.size()):
			var rij := [w[a], w[b], w[c]]
			if mag(wens, rij) and rij.filter(func(q: String) -> bool: return q.length() > 4).size() < 2: uit.append([wens, rij])
	return uit

## Het woord dat past.
static func goed(o: Array) -> String: return o[1].filter(func(w: String) -> bool: return past(o[0], w))[0]

static func keur(in_: Dictionary) -> Array[String]:
	var uit: Array[String] = []
	if not in_.get("stof", "wolk") in ["wolk", "papier"]: uit.append("stof: wolk of papier")
	for o: Variant in opgaven(in_):
		if not (o is Array and o.size() in [2, 3] and WENSEN.has(o[0]) and o[1] is Array and o[1].size() == PER): uit.append("%s: geen [wens, [drie woorden]]" % [o])
		elif o.size() == 3 and not (o[2] is Array and o[2].size() == 4): uit.append("%s: een eigen vraag is [id, wie, gevoel, tekst]" % [o])
		elif not o[1].all(func(w: String) -> bool: return WOORDEN.has(w)): uit.append("%s: een woord zonder plaat" % [o])
		elif not mag(o[0], o[1]): uit.append("%s: er moet precies een woord passen" % [o])
	return uit

## Na het kiezen: wat er gezegd wordt als de wolk het geworden is.
static func na(wens: String, woord: String) -> Array:
	var z: Array = WOORDEN[woord][1]
	return ([] if past(wens, woord) else [["sp_wolken_n_" + wens, FIGUUR, "neutraal", WENSEN[wens][3]]]) + [["sp_wolken_z_" + woord, z[0], z[1], z[2]]]

## Wat Soes vraagt: van het verhaal, of gewoon bij de wens.
static func vraag(o: Array) -> Array: return o[2] if o.size() > 2 else ["sp_wolken_w_" + o[0], FIGUUR, "neutraal", WENSEN[o[0]][0]]

static func teksten(in_: Dictionary) -> Array:
	var dier := []
	for k: String in ZINNEN: dier.append_array(in_.get(k, []) if in_.get(k, []) else ZINNEN[k])
	for k: String in HINTS: dier.append_array(HINTS[k])
	dier.append_array(DENKT)
	for o: Array in in_.get("opgaven", []): if o.size() > 2: dier.append(o[2])
	var uit := [["kind", WELTERUSTEN[1]]]
	for w: String in WENSEN: uit.append_array([["dier", WENSEN[w][0]], ["dier", WENSEN[w][3]]])
	for w: String in WOORDEN: uit.append_array([["kind", WOORDEN[w][0]], ["dier", WOORDEN[w][1][2]]])
	return uit + dier.map(func(z: Variant) -> Array: return ["dier", z[3] if z is Array else z["tekst"]])
