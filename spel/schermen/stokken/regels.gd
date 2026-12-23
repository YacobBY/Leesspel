# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van de stokken van Flap, zonder beeld. Een opgave is [van, naar], twee deuren van 1 tot en met 99. Wat er ligt is een woordenboek:
##   {"gh": 3, "gt": 0, "kh": 0, "kt": 1}      grote en kleine stokken, heen en terug; samen hoogstens ZES
## `in`: kies, opgaven, zaad, ging, keer, begin, weer, slot (tmp/plan/minigames/MINIGAMES.md 1.2)

const ZES := 6
const STAP := {"gh": 10, "gt": -10, "kh": 1, "kt": -1}
const LEEG := {"gh": 0, "gt": 0, "kh": 0, "kt": 0}
## Per stap: de afstanden, en tussen welke deuren Flap begint.
const STAPPEN := [
	[[12, 13, 21, 22, 23, 31, 32], 11, 60],               # heen, geen tiental over
	[[18, 19, 28, 29, 38, 39, 14, 15, 24], 11, 60],       # heen, over het tiental: te ver gooien en dan terug is slim
	[[-12, -13, -19, -21, -22, -28, -29, -38, -39], 41, 98]]

## De eerste keer gaat het over het tiental met stokken die gewoon passen; terugrennen komt daarna.
const EERST := [14, 15, 24]

const GEWOON := {"kies": 3, "begin": [
		["sp_stokken_begin_af", "flap", "blij", "Stokken! Ja! Maar ik heb ook post! Dan doen wij het allebei!"],
		["sp_stokken_brief", "flap", "", "Deze brief moet naar een hol. Het getal staat erop."],
		["sp_stokken_uitleg", "flap", "", "Een grote stok is tien deuren ver. Een kleine is één deur."]],
	"weer": [["sp_stokken_weer", "flap", "blij", "Post, post! En ik heb mijn stokken nog!"]],
	"slot": [["sp_stokken_slot_af", "flap", "blij", "Voel je dat? Mijn oren wapperen! Zonder wind!"]]}

const VAST := ["sp_stokken_vast", "komma", "schrik", "Daar gaat hij. Ik hou me vast!"]
const VOL := ["sp_stokken_vol", "flap", "schrik", "Zes stokken! Mijn bek is vol. Ik kan ook terug rennen."]
const STAPZIN := {2: ["sp_stokken_over", "flap", "", "Gooi ik te ver? Dan ren ik een stukje terug. Dat mag."],
	3: ["sp_stokken_terug", "flap", "", "Deze brief moet die kant op. Ik ben er al langs!"]}
const KIND := [["sp_stokken_k1", "Haal die stokken maar, Flap!"], ["sp_stokken_k2", "Ren maar achter de stokken aan, Flap!"], ["sp_stokken_k3", "Vooruit Flap, de post kan niet wachten!"]]
## Wie er opendoet als het een ander hol is: beeld, geluid, zin.
const ANDER := {
	"borstel": ["klop", ["sp_stokken_hiernaast", "buur", "", "Nee, dat is hiernaast. Ik hoor ze al lachen."]],
	"bad": ["bubbel", ["sp_stokken_bad", "buur", "", "Post? Ik zit in bad. Hier kwam nog nooit een brief."]],
	"slaap": ["snurk", ["sp_stokken_slaap", "buur", "slaap", "Zzz. Leg maar op de mat. Zzz."]],
	"feest": ["trommel", ["sp_stokken_feest", "buur", "", "Kom binnen! O. Jij bent de taart niet."]],
	"bezem": ["rommel", ["sp_stokken_bezem", "komma", "", "Een kast vol bezems. Die krijgen nooit post."]],
	"beek": ["plons", ["sp_stokken_beek", "komma", "", "Hier zijn geen deuren meer. Wel een heel koude beek."]]}
const NOG_EENS := ["sp_stokken_nog", "flap", "blij", "Niet hier? Dan nog een keer! Hoera!"]
const OPEN := [["sp_stokken_open1", "buur", "blij", "Post! Lees jij hem voor? Mijn poten zijn nat."], ["sp_stokken_open2", "buur", "blij", "Een brief! Voor ons! Wat staat erin?"]]
const BRIEVEN := [
	["Lieve buur, er hangt een sok in onze boom.", "buur", "", "Dat is mijn sok! Daarom was mijn poot zo koud."],
	["Kom maar eten, wij hebben drie bessen.", "buur", "", "Drie! Dan eet ik er één vooraf."],
	["Wie heeft onze deur roze gemaakt?", "buur", "", "Ik niet. Nou ja. Ik had verf over."],
	["Oma komt morgen, dus verstop de koekjes!", "buur", "", "Te laat. Oma zit hier al. Met de trommel."],
	["Wij graven een gang naar jouw hol.", "buur", "schrik", "O! Dus daarom loopt mijn bad leeg."],
	["Dank je wel voor de trui met zes mouwen.", "buur", "", "Die kreeg ik van Wolle. Ik gaf hem gauw weg."],
	["Jouw slak staat alweer voor onze deur.", "buur", "", "Hij ging vorige week weg. Wat gaat hij hard."],
	["Er is feest, maar wij weten niet waar.", "buur", "blij", "Hier! Nu weten wij het ook."],
	["Wil jij wat zachter zingen in het bad?", "buur", "", "Nee. Maar ik ken wel een ander lied."],
	["Wij hebben een stok te veel, wil jij hem?", "flap", "blij", "Ja! Ik! Nee, hij is voor jou. Ja! Ik!"]]

static func vul(in_: Dictionary) -> Dictionary: return GEWOON.merged(in_, true)

static func som(ligt: Dictionary) -> int:
	var n := 0
	for k: String in STAP: n += STAP[k] * int(ligt[k])
	return n

static func aantal(ligt: Dictionary) -> int: return ligt["gh"] + ligt["gt"] + ligt["kh"] + ligt["kt"]

## Het kleinste rijtje van `van` naar `naar`; {} = het kan niet met zes stokken.
static func rijtje(van: int, naar: int) -> Dictionary:
	var beste := {}
	for g in range(-ZES, ZES + 1):
		var k := naar - van - 10 * g
		if absi(g) + absi(k) <= ZES and (beste.is_empty() or absi(g) + absi(k) < aantal(beste)): beste = {"gh": maxi(g, 0), "gt": maxi(-g, 0), "kh": maxi(k, 0), "kt": maxi(-k, 0)}
	return beste

## Waar Flap langskomt: [[stok, deur], ...], eerst alle grote en dan alle kleine. Een deur onder 1 of boven 99 is de beek, en dan is het uit. Kan het ook zonder
## natte poten (eerst terug, dan heen), dan gaat het zo.
static func loop(van: int, ligt: Dictionary) -> Array:
	var eerst := []
	for volg: Array in [["gh", "gt", "kh", "kt"], ["gt", "gh", "kh", "kt"], ["gh", "gt", "kt", "kh"], ["gt", "gh", "kt", "kh"]]:
		var uit := []
		var hier := van
		for k: String in volg:
			for i: int in ligt[k]:
				if hier < 1 or hier > 99: break
				hier += STAP[k]
				uit.append([k, hier])
		if hier >= 1 and hier <= 99: return uit
		if eerst.is_empty(): eerst = uit
	return eerst

## Wie doet er open: "goed", of een naam uit ANDER. `gehad` = hoeveel keer het al een ander hol was.
static func wie(naar: int, eind: int, gehad: int) -> String:
	if eind < 1 or eind > 99: return "beek"
	var af := absi(eind - naar)
	return "goed" if af == 0 else "borstel" if af <= 2 else "bad" if af == 10 else ["slaap", "feest", "bezem"][gehad % 3]

# ------------------------------------------------------------------ kiezen

static func _mag(van: int, naar: int, stap: int) -> bool:
	if mini(van, naar) < 1 or maxi(van, naar) > 99 or van % 10 == 0 or naar % 10 == 0: return false
	return stap == 2 or (van % 10 < naar % 10) == (stap == 0)      # de eerste gaat geen tiental over, de tweede wel

## De stap van een opgave (1 tot en met 3).
static func stap_van(o: Array) -> int: return 3 if o[1] < o[0] else 1 if _mag(o[0], o[1], 0) else 2

static func opgaven(in_: Dictionary) -> Array:
	var g := vul(in_)
	if g.has("opgaven"): return g["opgaven"].map(func(o: Array) -> Array: return [int(o[0]), int(o[1])])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(g.get("zaad", 0)), "stokken"])
	var n := int(g["kies"])
	var uit := []
	var gehad: Array = (g.get("ging", []) as Array).map(func(d: Variant) -> int: return int(d))
	for i in n:
		var stap := i % 3 if n > 1 else rng.randi() % 3
		var s: Array = STAPPEN[stap]
		var ver: Array = s[0].filter(func(d: int) -> bool: return not d in gehad and (stap != 1 or int(g.get("keer", 0)) > 0 or d in EERST))
		if ver.is_empty(): ver = s[0]
		var d: int = ver[rng.randi() % ver.size()]
		var van: Array = range(s[1], s[2] + 1).filter(func(v: int) -> bool: return _mag(v, v + d, stap) and v + d >= 3 and v + d <= 98 and not uit.any(func(o: Array) -> bool: return v in o or v + d in o))
		uit.append([van[rng.randi() % van.size()], 0])
		uit[-1][1] = uit[-1][0] + d
		gehad.append(d)
	return uit

## Welke brief er bij opgave `nr` hoort: zo komen ze allemaal langs voor er een terugkomt.
static func brief(in_: Dictionary, nr: int) -> int: return (int(in_.get("keer", 0)) * 3 + nr + int(in_.get("zaad", 0)) % 3 * 3) % BRIEVEN.size()

# ------------------------------------------------------------------ keur en oplossing

static func keur(in_: Dictionary) -> Array[String]:
	var g := vul(in_)
	var uit: Array[String] = []
	if not int(g["kies"]) in [1, 2, 3]: uit.append("kies: 1, 2 of 3")
	for o: Variant in g.get("opgaven", []):
		if not o is Array or o.size() != 2 or not o.all(func(n: Variant) -> bool: return n is int or n is float): uit.append("een opgave is [van, naar]")
		elif not _mag(int(o[0]), int(o[1]), 2) or int(o[0]) == int(o[1]): uit.append("%s: twee deuren van 1 tot en met 99, niet op een nul" % [o])
		elif rijtje(int(o[0]), int(o[1])).is_empty(): uit.append("%s kan niet met zes stokken" % [o])
	return uit

## De volgende stap als dit er ligt: weghalen wat te veel is, neerleggen wat mist, en dan gaan.
static func zet(o: Array, ligt: Dictionary) -> Dictionary:
	var goed := {} if som(ligt) != o[1] - o[0] or aantal(ligt) == 0 else ligt
	if goed.is_empty(): goed = rijtje(o[0], o[1])
	for k: String in STAP: if ligt[k] > goed[k]: return {"weg": k}
	for k: String in STAP: if ligt[k] < goed[k]: return {"sleep": ["groot" if k[0] == "g" else "klein", "heen" if k[1] == "h" else "terug"], "leg": k}
	return {"tik": "klaar"}

static func los_op(in_: Dictionary) -> Array:
	var uit := []
	for o: Array in opgaven(in_):
		var ligt := LEEG.duplicate()
		while true:
			var z := zet(o, ligt)
			if z.has("leg"): ligt[z["leg"]] += 1
			z.erase("leg")
			uit.append(z)
			if z.has("tik"): break
		uit.append_array([{"lees": 1}, {"lees": 1}])
	return uit

static func teksten(in_: Dictionary) -> Array:
	var g := vul(in_)
	var dier: Array = g["begin"] + g["weer"] + g["slot"] + [VAST, NOG_EENS, VOL] + STAPZIN.values() + OPEN + ANDER.values().map(func(a: Array) -> Array: return a[1])
	var uit := dier.map(func(z: Variant) -> Array: return ["dier", z[3] if z is Array else z["tekst"]])
	for k: Array in KIND: uit.append(["kind", k[1]])
	for b: Array in BRIEVEN: uit.append_array([["kind", b[0]], ["dier", b[3]]])
	return uit
