# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De slapers (aflevering 4): de regels en de kortste weg, en elk van de vijftien spelen nagespeeld op zijn eigen plek.
const Regels := preload("res://schermen/slapers/regels.gd")
const KRING := ["kring_flap_bank", "kring_flap_waslijn", "kring_flap_plas", "kring_roest_bank", "kring_roest_waslijn", "kring_roest_plas"]

func _init() -> void: verhaal = "aflevering4"

func spelen(vorm := "slapers") -> Dictionary: return super(vorm)

func _in(id: String) -> Dictionary: return spelen()[id]["in"]

# ------------------------------------------------------------------ de regels

func test_keur() -> void:
	gelijk(spelen().size(), 15, "vijftien spelen")
	for id: String in spelen(): gelijk(Regels.keur(_in(id)), "[]", id)
	var kapot := func(id: String, f: Callable) -> bool:
		var i := _in(id).duplicate(true)
		f.call(i)
		return not Regels.keur(i).is_empty()
	waar(kapot.call("droom_bol", func(i: Dictionary) -> void: i["hinder"]["hoop"]["bij"]["klaar"].erase("past")), "een hindernis waar niets past")
	waar(kapot.call("droom_bol", func(i: Dictionary) -> void: i["hinder"]["hoop"]["bij"]["warm"]["past"] = true), "een hindernis waar twee kaartjes passen")
	waar(kapot.call("droom_bol", func(i: Dictionary) -> void: i["slapers"][0]["pad"][1] = "berg"), "een hindernis die er niet is")
	waar(kapot.call("droom_bol", func(i: Dictionary) -> void: i["hinder"]["hoop"]["bij"]["warm"]["doet"] = "vliegt"), "iets dat hij niet kan")
	waar(kapot.call("droom_bol", func(i: Dictionary) -> void: i["kaartjes"].erase("warm")), "een kaartje zonder zin")
	waar(kapot.call("droom_bol", func(i: Dictionary) -> void: i["slapers"][0].erase("bed")), "een slaper zonder bed")
	waar(kapot.call("stuk_leeuw", func(i: Dictionary) -> void: i["akten"] = []), "een stuk zonder akten")
	waar(kapot.call("kring_flap_bank", func(i: Dictionary) -> void: i["hinder"]["bank"]["bij"]["mee"] = {"doet": "loop"}), "vier kaartjes tegelijk")

## De puzzel van de markt, nagerekend in de tekening: vier zinnen, wie ook en waar ze ook beginnen; en niemand loopt vast.
func test_de_kring() -> void:
	const WEG := {"bank": ["over", "buk", "om", "over"], "waslijn": ["buk", "om", "over", "buk"], "plas": ["om", "over", "buk", "om"]}
	for id: String in KRING:
		var i := _in(id)
		gelijk(Regels.weg(i, Regels.begin(i)), WEG[id.get_slice("_", 2)], id)
		gelijk(Regels.kaartjes(i, Regels.begin(i)), ["over", "buk", "om"], id + ": altijd dezelfde drie, op dezelfde plek")
		var alle := Regels.toestanden(i)
		for q: Array in alle:
			waar(Regels.klaar(i, q) or not Regels.weg(i, q).is_empty(), "%s: vast op %s" % [id, q])
			waar(Regels.klaar(i, q) or Regels.weg(i, q).size() <= 5, "%s: nooit ver van huis (%s)" % [id, q])
		waar(alle.size() <= 16, "%s: %d toestanden" % [id, alle.size()])
		gelijk(Regels.doe(i, Regels.begin(i), Regels.weg(i, Regels.begin(i))[0])["doen"].map(func(d: Dictionary) -> bool: return d["past"]), [true, false], id + ": de eerste zin helpt alleen Dons")

func test_de_andere_vormen() -> void:
	for q: Array in [["droom_bol", ["klaar", "over"]], ["thuis_bol", ["mand"]], ["droom_knol", ["negen", "spring"]], ["thuis_knol", ["lig"]], ["klein", ["uit", "over", "om", "geef"]]]:
		gelijk(Regels.weg(_in(q[0]), Regels.begin(_in(q[0]))), q[1], q[0])
	var plaats := {}
	for id: String in ["droom_bol", "thuis_bol", "droom_knol", "thuis_knol", "klein"]:
		for i in Regels.pad(_in(id), 0).size():
			var k: Array = Regels.kaartjes(_in(id), [i])
			gelijk(k.size(), 3, "%s %d: drie kaartjes" % [id, i])
			plaats[k.find(Regels.weg(_in(id), [i])[0])] = true
	gelijk(plaats.size(), 3, "het goede kaartje ligt niet steeds op dezelfde plek")
	for id: String in ["stuk_leeuw", "stuk_olifant", "stuk_tjilp"]: gelijk(Regels.weg(_in(id), [0]).size(), 2, id + ": twee akten")
	gelijk(Regels.omweg(_in("stuk_leeuw"), [1]), "", "in het stuk past alles")
	gelijk(Regels.weg(_in("nacht_vrij"), [2]).size(), 3, "een heel rondje, waar hij ook staat")
	gelijk(Regels.doe(_in("nacht_vrij"), [2], "buk")["waar"], [0], "en dan weer van voren af aan")
	waar(not Regels.klaar(_in("nacht_vrij"), [7]), "het rondje houdt niet op")

## Wie iets niet kan gebruiken doet het toch, blijft staan, en houdt er iets aan over; alleen wie daar staat zegt er iets van.
func test_wat_ze_overhouden() -> void:
	var i := _in("kring_flap_bank")
	var u := Regels.doe(i, [0, 0], "over")
	gelijk(u["waar"], [1, 0], "Dons stapt over de bank; Flap blijft bij de waslijn")
	gelijk(u["doen"][1]["houdt"], "kleed", "en heeft een tafelkleed om")
	gelijk(u["doen"][1]["zeg"].map(func(z: Array) -> String: return z[1]), ["flap"], "daar zegt alleen Flap iets van")
	gelijk(Regels.doe(i, [3, 1], "over")["doen"].size(), 1, "wie in bed ligt hoort niets meer")
	for h: String in i["hinder"]: for k: String in i["hinder"][h]["bij"]:
		var d: Dictionary = i["hinder"][h]["bij"][k]
		waar(d.get("past", false) != d.has("houdt"), "%s, %s: past het, of houdt hij iets over" % [h, k])

func test_teksten() -> void:
	for id: String in spelen():
		var t := Regels.teksten(_in(id))
		waar(t.size() > 5, id + ": teksten")
		for q: Array in t: waar(q[0] in ["kind", "dier"] and str(q[1]) != "", "%s: %s" % [id, q])

# ------------------------------------------------------------------ op het scherm

func test_omwegen_en_dan_toch() -> void:
	for id: String in ["droom_bol", "droom_knol", "thuis_bol", "thuis_knol", "klein", "kring_roest_plas"]:
		var b := await open(id)
		waar(await speel_uit(b, 5), id)
		gelijk(uit.map(func(u: Dictionary) -> Variant: return u.get("uit")), ["goed"], id + " na vijf omwegen")
		ruim_op()

## Leest een kaartje en alles wat er dan gezegd wordt, tot het kind weer aan de beurt is.
func _lees(b: Speelvorm, kaart: String) -> void:
	await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
	var nr: int = Regels.nummer(b.invoer, b.waar, kaart)
	await stap({"lees": nr})
	await speel_uit(b, 0, 0, func() -> bool: return not is_instance_valid(b) or b.strook.leest())

func test_weg_en_terug() -> void:
	var b := await open("kring_flap_bank", {"maat": KLEIN})
	await _lees(b, "over")
	gelijk(b.waar, [1, 0], "Dons is een hindernis verder")
	gelijk(b.draagt, {"flap": "kleed"}, "Flap heeft een kleed om")
	var stand: Dictionary = JSON.parse_string(JSON.stringify(Staat.verhaal["spel"]))["stand"]
	await tik("weg")
	gelijk(uit, [{"weg": true}], "weg mag altijd")
	await beelden(3)
	waar(h.scherm._pijlen.values().all(func(p: Node2D) -> bool: return p.visible), "en de pijlen zijn er weer")
	b = await nog_eens("kring_flap_bank")
	gelijk(b.waar, [1, 0], "op dezelfde plek verder")
	ruim_op()
	b = await open("kring_flap_bank", {"maat": KLEIN, "stand": stand})
	gelijk(b.waar, [1, 0], "na herladen staan zij waar ze stonden")
	waar(b.strook.leest(), "en het kind mag meteen lezen")
	waar(b._s[1].heeft("kleed"), "Flap heeft zijn kleed nog om")
	waar(await speel_uit(b), "en dan lukt het")
	gelijk(uit, [{"uit": "goed", "draagt": {"flap": "kleed"}}], "en wat hij om heeft meldt de vorm")
	ruim_op()

## Waar ze ook staan: naast elkaar, in beeld, met een muts op en boven het vel.
func test_niemand_staat_in_de_weg() -> void:
	for id: String in ["kring_flap_bank", "kring_roest_waslijn"]:
		var i := _in(id)
		for q: Array in Regels.toestanden(i):
			if Regels.klaar(i, q): continue
			var b := await open(id, {"maat": KLEIN, "stand": {"waar": q}})
			var a: Vector2 = b._s[0].voet()
			var c: Vector2 = b._s[1].voet()
			if not b._s[0].bed and not b._s[1].bed: waar(absf(a.x - c.x) >= 24.0 or absf(a.y - c.y) >= 30.0, "%s %s: ze staan op elkaar (%s en %s)" % [id, q, a, c])
			for s: Variant in b._s:
				waar(s.heeft("slaapmuts"), "een slaper heeft een muts op")
				waar(b.wereld.op_scherm(s.voet()).y <= b.strook.top() + 1.0, "%s %s: %s staat achter het vel" % [id, q, s.figuur])
			ruim_op()

func test_hints() -> void:
	var b := await open("droom_bol")
	await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
	var hints: Array = spelen()["droom_bol"]["hints"]
	for i in 3:
		await tik("hint")
		gelijk(st().get("tekst"), hints[i][3], "hint %d" % (i + 1))
		waar(b.strook.leest(), "de kaartjes blijven liggen")
	await beelden(3)
	gelijk(st()["spel"]["wijst"], Regels.nummer(b.invoer, [0], "klaar"), "bij de derde wijst het maatje het goede kaartje aan")
	ruim_op()

## Een hindernis met eigen hints: drie keer op de knop geeft de vage, de precieze en dan het kaartje; en wie er een paar keer naast zit krijgt de vage vanzelf.
func test_hints_per_hindernis() -> void:
	var n := 0
	for id: String in spelen():
		var i := _in(id)
		if Regels.stuk(i) or i["slapers"].size() != 1: continue
		var pad: Array = i["slapers"][0]["pad"]
		for nr in pad.size():
			var eigen: Array = i["hinder"][pad[nr]].get("hint", [])
			if eigen.is_empty(): continue
			n += 1
			var wil: Array = eigen + [spelen()[id]["hints"][-1]]
			var b := await open(id, {"stand": {"waar": [nr]}})
			await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
			for t in 3:
				await tik("hint")
				gelijk(st().get("tekst"), wil[t][3], "%s, %s: hint %d" % [id, pad[nr], t + 1])
				waar(b.strook.leest(), "de kaartjes blijven liggen")
			ruim_op()
			b = await open(id, {"stand": {"waar": [nr]}})
			for q in Speelvorm.HINT_NA:
				await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
				await stap({"lees": Regels.nummer(b.invoer, b.waar, Regels.omweg(b.invoer, b.waar))})
			await speel_uit(b, 0, 0, func() -> bool: return b.hint_nr > 0)
			await beelden(3)
			gelijk(st().get("tekst"), wil[0][3], "%s, %s: vanzelf de vage" % [id, pad[nr]])
			ruim_op()
	gelijk(n, 5, "zoveel hindernissen hebben eigen hints")

func test_aantikken_maakt_niet_wakker() -> void:
	var b := await open("droom_knol")
	await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
	for i in 4: await tik("slaper:knol")
	gelijk(b.waar, [0], "er is niets veranderd")
	waar(b.strook.leest() and b._s[0].heeft("slaapmuts"), "zij slaapt door")
	ruim_op()

func test_maten() -> void:
	for maat: Vector2i in [KLEIN, Vector2i(360, 780), Vector2i(412, 915), Vector2i(480, 640), Vector2i(1138, 640)]:
		for id: String in ["kring_flap_bank", "droom_bol", "nacht_vrij"]:
			var b := await open(id, {"maat": maat})
			await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
			past(h, "%s op %s" % [id, maat])
			var k: Dictionary = st()["knoppen"]
			for n: String in k: waar(minf(k[n][2], k[n][3]) >= 43.9 or n.begins_with("woord"), "%s op %s: %s is %s" % [id, maat, n, k[n]])
			for s: Variant in b._s: waar(b.wereld.op_scherm(s.voet()).y <= (b.strook.top() if not Hoofd.boek else b.bovenkant()) + 1.0, "%s op %s: %s staat achter het vel" % [id, maat, s.figuur])
			ruim_op()

func test_liggend() -> void:
	for id: String in ["kring_flap_bank", "nacht_vrij", "stuk_leeuw", "droom_bol"]: for maat in BOEK:
		if maat == BOEK[1] and id != "kring_flap_bank": continue
		var b := await open(id, {"maat": maat})
		await speel_uit(b, 0, 0, func() -> bool: return b.strook.leest())
		gelijk(b.til(), 0.0, id + ": de plek vult haar bladzij en wordt niet opgetild")
		waar(await speel_liggend(b, ["slaper:"], "%s op %s" % [id, maat], 2, id == "kring_flap_bank"), "%s speelt uit op %s" % [id, maat])
		ruim_op()
