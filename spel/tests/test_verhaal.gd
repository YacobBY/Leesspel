# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De regie, met het echte spel eromheen: elke zet is een tik op een vlak uit stand(), en het oor zegt wat het hoort. De zetten komen
## uit tests/paden/ (gereedschap/spel/toets_puzzels.js --paden). Klopt er een zet niet, dan staat er waar het verhaal toen was.

const PADEN := "res://tests/paden/"
const GEDULD := 400                ## beelden dat iets hoogstens mag duren

var h: Hoofd
var tikken := false                ## alles tikken in plaats van lezen
var gelezen := 0
var log: Array[String] = []
var knal := -1                     ## na zoveel tikken gaat de pagina dicht, midden in wat er dan ook gebeurt
var geknald := false

# ------------------------------------------------------------------ een kind dat speelt

func st() -> Dictionary: return h.stand()
func blad() -> String: return str(st()["blad"])
func wereld() -> Scherm: return h.scherm

## Een echte tik, midden op het vlak. In de wereld liggen vlakken over elkaar: dan op een plek waar dit ding wint.
func tik(naam: String, moet := true) -> bool:
	for i in GEDULD:
		var er: Dictionary = st()["knoppen"]
		if er.has(naam): break
		for kant: String in ["schuif:rechts", "schuif:links"]:            # een brede plek: even opzij kijken
			if naam.contains(":") and i > 3 and er.has(kant) and i % 20 == (4 if kant == "schuif:rechts" else 14): await tik(kant)
		await beelden()
	var k: Dictionary = st()["knoppen"]
	if not k.has(naam):
		if moet: fout("knop '%s' is er niet; wel: %s (blad '%s', plek %s)\n        %s" % [naam, k.keys(), blad(), Staat.plek, log.slice(-8)])
		return false
	var r := Rect2(k[naam][0], k[naam][1], k[naam][2], k[naam][3])
	var p := r.get_center()
	if blad() == "" and naam.contains(":"):
		p = Vector2.INF
		var woorden: Array = st()["woorden"].values()
		for q: Vector2 in [Vector2(.5, .5), Vector2(.5, .7), Vector2(.5, .3), Vector2(.3, .5), Vector2(.7, .5), Vector2(.25, .25), Vector2(.75, .25), Vector2(.25, .75), Vector2(.75, .75), Vector2(.5, .1), Vector2(.5, .9), Vector2(.1, .5), Vector2(.9, .5)]:
			var op_woord: bool = woorden.any(func(w: Array) -> bool: return Rect2(w[0], w[1], w[2], w[3]).grow(4.0).has_point(r.position + r.size * q))      # een tik daarop spelt het woord
			if not op_woord and wereld().call("_wat", r.position + r.size * q) == naam:
				p = r.position + r.size * q
				break
		if p == Vector2.INF:
			fout("'%s' in %s is nergens te raken: er ligt iets overheen" % [naam, Staat.plek])
			return false
	log.append(naam)
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		e.global_position = p
		_vp.push_input(e, true)
	await beelden(2)
	if knal > 0:
		knal -= 1
		if knal == 0: await herstart()
	return true

## De pagina gaat dicht en weer open; alleen wat bewaard is blijft.
func herstart() -> void:
	knal = -1
	geknald = true
	log.append("KNAL")
	var bewaard := Staat.als_tekst()
	h.stop_verhaal()
	ruim_op()
	h = await hoofd()
	Staat.uit_tekst(bewaard)
	h.begin_verhaal()
	await beelden(4)

## Het kind leest zin `nr` (0 = de eerste) voor, of tikt erop.
func lees(nr: int) -> void:
	gelezen += 1
	var zinnen: Array = st().get("zinnen", [])
	if tikken:
		if blad() == "leesding":
			for i in zinnen.size(): if st().get("fase") == "tikken": await tik("zin%d" % (i + 1))
		else: await tik("zin%d" % (nr + 1))
		await beelden(2)
		return
	var al := geknald
	if st().get("fase") != "luistert" and not await tik("lees"): return
	if geknald != al or st().get("fase") != "luistert": return
	var raak := zinnen.map(func(z: String) -> Array: return _hoort(z, true))
	if blad() == "leesding": raak = [_hoort(" ".join(zinnen), true)]
	else: for i in raak.size(): if i != nr: raak[i].fill(false)
	oor_zegt("uitslag", raak, nr)
	await beelden(3)

func _hoort(zin: String, ja: bool) -> Array:
	var a := []
	a.resize(zin.split(" ").size())
	a.fill(ja)
	return a

## Alles weglezen tot het kind weer iets te kiezen heeft: kaartjes, of de wereld. `wil`: het kaartje waar we op wachten.
func verder() -> void:
	for i in GEDULD:
		await beelden()
		var s := st()
		if s["scherm"] == "einde": return
		if s["wisselt"]: continue
		match str(s["blad"]):
			"": if not s.get("verhaal", {}).get("bezig", false): return
			"leesding": if s["fase"] in ["klaar", "luistert", "tikken"] and not s["knoppen"].has("verder"): await lees(0)
			else: await tik("verder")
			"gesprek":
				if s["fase"] in ["klaar", "luistert", "tikken"]: return
				if s["knoppen"].has("verder"): await tik("verder")
			_: return
	fout("verder: er komt geen eind aan; %s" % [st().get("verhaal")])

func kies(id: String) -> void:
	for keer in 12:
		var k: Array = st()["verhaal"]["kaartjes"]
		if k.is_empty():
			if not geknald: fout("geen kaartjes, '%s' gezocht; %s" % [id, log.slice(-8)])
			return
		var i := k.find(id)
		log.append("kies " + (id if i >= 0 else str(k[0])))
		await lees(maxi(i, 0))
		await verder()
		if i >= 0 or geknald: return
	fout("kaartje '%s' komt niet" % id)

## Te voet, uitgang voor uitgang.
func reis(naar: String) -> void:
	for keer in 12:
		if Staat.plek == naar: return
		var van := {Staat.plek: ""}
		var rij := [Staat.plek]
		while not rij.is_empty() and not van.has(naar):
			var p: String = rij.pop_front()
			for u: Dictionary in Platen.plek(p)["uitgangen"]:
				if van.has(u["naar"]) or not Platen.plekken().has(u["naar"]) or not Verhaal.nu.afl.uitgang(p, u["naar"])["open"]: continue
				van[u["naar"]] = p
				rij.append(u["naar"])
		if not van.has(naar):
			fout("van %s is %s niet te bereiken" % [Staat.plek, naar])
			return
		var stap := naar
		while van[stap] != Staat.plek: stap = van[stap]
		for u: Dictionary in Platen.plek(Staat.plek)["uitgangen"]:
			if u["naar"] == stap:
				if not await tik("uitgang:" + u["id"]): return
				break
		for i in GEDULD:
			if Staat.plek == stap and not st()["wisselt"]: break
			await beelden()
		await verder()

func in_hand(id: String) -> void:
	if st()["knoppen"].has("tas_" + id): await tik("tas_" + id)
	else: Verhaal.nu.paneel.voorwerp.emit(id)                       # het paneel is nog leeg, of de tas moet eerst schuiven

## `erna`: het gesprek waar we dan in horen te staan. Wie voor het eerst groet staat eerst bij de gewone kaartjes: dan nog een keer aanspreken.
func zet(z: String, erna := "?") -> void:
	log.append("[%s]" % z)
	var d := z.split(" ")
	match d[0]:
		"weg": await tik("weg")
		"kies": await kies(d[1].get_slice(".", 2))
		"pak":
			await reis(d[1].get_slice("@", 1))
			await tik("voorwerp:" + d[1].get_slice("@", 0))
		"tik":
			await reis(d[1].get_slice("/", 0))
			await tik("ding:" + d[1].get_slice("/", 1))
		"gebruik":
			await reis(d[3].get_slice("/", 0))
			await in_hand(d[1])
			await tik("ding:" + d[3].get_slice("/", 1))
		"geef":
			await reis(d[3].get_slice("@", 1))
			await in_hand(d[1])
			await tik("dier:" + d[3].get_slice("@", 0))
		"praat":
			await reis(d[1].get_slice("@", 1))
			await tik("dier:" + d[1].get_slice("@", 0))
		"uitgang":
			await reis(d[1].get_slice(">", 0))
			for u: Dictionary in Platen.plek(Staat.plek)["uitgangen"]: if u["naar"] == d[1].get_slice(">", 1): await tik("uitgang:" + u["id"])
		"bekijk":
			await in_hand(d[1])
			if st()["knoppen"].has("kijk"): await tik("kijk")
			else: Verhaal.nu.paneel.kijk.emit(d[1])
		_: fout("zet '%s' ken ik niet" % z)
	await verder()
	if d[0] == "praat" and erna != "?" and not geknald and st().get("verhaal", {}).get("gesprek", erna) != erna and st()["verhaal"]["gesprek"] != "":
		await tik("weg")
		await tik("dier:" + d[1].get_slice("@", 0))
		await verder()

func klopt(z: Dictionary) -> void:
	var s: Dictionary = st().get("verhaal", {})
	for v: String in z.get("vlaggen", []): if not Staat.heeft(v): fout("na '%s' hoort vlag %s te staan" % [z["zet"], v])
	var tas: Array = s.get("tas", []).duplicate()
	tas.sort()
	gelijk(tas, z.get("tas", []), "na '%s' de tas" % z["zet"])
	if z.has("gesprek"): gelijk(s.get("gesprek", ""), z["gesprek"], "na '%s' het gesprek" % z["zet"])

func pad(nr: int) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("%s%d.json" % [PADEN, nr]))

## Nieuw spel met een vaste loting, tot de eerste kaartjes.
func begin(lot: Dictionary, oor := "klaar") -> void:
	Aflevering.dwing = lot.duplicate()
	for l: String in lot: if lot[l] == "": Aflevering.dwing.erase(l)
	tikken = oor != "klaar"
	h = await hoofd(Vector2i(360, 780), oor)
	if tikken: Oor.reden = "microfoon"
	h.begin_verhaal()
	await beelden(2)
	gelijk(blad(), "kiesdier", "eerst een dier kiezen")
	h.blad().klaar.emit({"speler": "vos"})
	await naam_lezen()
	await verder()

## De film staat meteen op zijn slotbeeld; het kind leest de naam van het verhaal, en dan zijn we op de markt.
func naam_lezen() -> void:
	if not Hoofd.bestaat("intro"): return
	for i in GEDULD:
		if blad() == "lezen" or st()["scherm"] == "wereld": break
		await beelden()
	gelijk([st()["scherm"], blad(), st().get("zinnen")], ["intro", "lezen", ["De wind is weg!"]], "de naam van het verhaal")
	waar(not bool(Staat.verhaal.get("intro", false)), "nog niet onthouden")
	await lees(0)
	for i in GEDULD:
		if st()["scherm"] == "wereld" and not st()["wisselt"]: break
		await beelden()
	gelijk([st()["scherm"], Staat.verhaal.get("intro")], ["wereld", true], "en dan naar het dal")

## Het laatste gesprek uitpraten, tot het slotbeeld.
func slot() -> void:
	for i in 12:
		if st()["scherm"] == "einde" or st().get("verhaal", {}).get("kaartjes", []).is_empty(): break
		await kies(str(st()["verhaal"]["kaartjes"][0]))
	for i in 30:
		if st()["scherm"] == "einde": return
		await beelden()

func sluit() -> void:
	h.stop_verhaal()
	Aflevering.dwing = {}
	ruim_op()

func speel_pad(nr: int, oor := "klaar") -> void:
	var p := pad(nr)
	await begin(p["lot"], oor)
	for z: Dictionary in p["zetten"]:
		await zet(z["zet"], z["gesprek"])
		if st()["scherm"] == "einde": break
		klopt(z)
		if not meldingen.is_empty(): break
	if meldingen.is_empty():
		await slot()
		gelijk(st()["scherm"], "einde", "pad %d komt aan het eind" % nr)
		waar(Staat.boek["klaar"][p["aflevering"]]["daders"].has(p["lot"]["dader"]), "het boek kent de dader")
	sluit()

# ------------------------------------------------------------------ de proeven

func test_elke_dader() -> void:
	for nr: int in [4, 5, 3]: if meldingen.is_empty(): await speel_pad(nr)
	print("      voorgelezen: %d" % gelezen)

func test_alles_met_tikken() -> void:
	tikken_mag = true
	await speel_pad(7, "geen")

## Tien keer valt de pagina weg, midden in een zet: tijdens een ballon, op een leesblad, onderweg. Daarna gaat het kind gewoon verder.
func test_tien_keer_sluiten() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var p := pad(4)
	await begin(p["lot"])
	var keer := 0
	var i := 0
	var zetten: Array = p["zetten"]
	while i < zetten.size() and meldingen.is_empty():
		geknald = false
		if keer < 10 and i > 0: knal = r.randi_range(1, 5)
		var z: Dictionary = zetten[i]
		var d := str(z["zet"]).split(" ")
		var g := d[1].get_slice(".", 0)
		if d[0] in ["kies", "weg"] and st()["verhaal"]["gesprek"] == "":       # we stonden midden in dat gesprek: opnieuw aanspreken
			if d[0] == "weg" or _gedaan(z):
				i += 1
				continue
			if g == "ladder": await zet("uitgang bosrand>boomhut")
			else:
				for w: Dictionary in Verhaal.nu.afl.gegevens["wonen"]:
					if w["gesprek"] == g and Verhaal.nu.afl.klopt(w.get("als")):
						await zet("praat %s@%s" % [w["figuur"], w["plek"]])
						break
			if geknald:
				keer += 1
				continue
			if st()["verhaal"]["gesprek"] == "": continue
		if not d[0] in ["kies", "weg"] and st()["verhaal"]["gesprek"] != "":
			await tik("weg")
			if geknald:
				keer += 1
				await verder()
				continue
		await zet(z["zet"], z["gesprek"])
		if st()["scherm"] == "einde": break
		if geknald:
			keer += 1
			await verder()
			if not _gedaan(z): continue                                          # nog een keer
		i += 1
	await slot()
	gelijk(keer, 10, "tien keer dicht")
	gelijk(st()["scherm"], "einde", "en toch het einde; %s" % [log.slice(-12)])
	sluit()

func _gedaan(z: Dictionary) -> bool:
	return z["vlaggen"].all(func(v: String) -> bool: return Staat.heeft(v)) and Staat.tas.all(func(v: String) -> bool: return z["tas"].has(v)) and z["tas"].all(func(v: String) -> bool: return Staat.in_tas(v))

## Het begin zoals een kind het speelt: Komma, het eerste kaartje, het bord, de vragen, en dan los.
func test_het_begin() -> void:
	await begin({"dader": "knol"})
	var tel := 0
	while st()["scherm"] == "wereld" and st()["verhaal"]["gesprek"] != "" and tel < 14:
		await kies(str(st()["verhaal"]["kaartjes"][0]))
		tel += 1
	waar(Staat.heeft("begin_klaar"), "het begin is klaar na %d kaartjes" % tel)
	gelijk(Staat.verhaal.get("begonnen"), true, "en dat is onthouden")
	print("      begin: %d kaartjes, %d keer lezen" % [tel, gelezen])
	sluit()

## Weglopen van een leesblad: wat erna kwam gebeurt niet, en het kan opnieuw.
func test_weg_van_een_leesblad() -> void:
	await begin({"meel": "ruil"})
	await zet("weg begin")
	await tik("ding:feestbord")
	gelijk(blad(), "leesding", "het bord gaat open")
	h.terug()
	await verder()
	gelijk(blad(), "", "en dicht")
	await tik("ding:feestbord")
	gelijk(blad(), "leesding", "en weer open")
	sluit()

func test_kaart_boekje_hint_en_titel() -> void:
	await begin({})
	await zet("weg begin")
	for naam: String in ["boekje", "kaart"]:
		await tik(naam)
		gelijk(blad(), naam, "knop " + naam)
		h.terug()
		await verder()
	Verhaal.nu.afl.hint(Staat.plek)
	var hints := [0]
	Verhaal.nu.stap.connect(func(soort: String, _wat: String) -> void: if soort == "hint": hints[0] += 1)
	await tik("maatje")
	gelijk(hints[0], 1, "een hint")
	gelijk(blad(), "", "een hint houdt niets op")
	Verhaal.nu.call("_op_dier", "maatje")
	await verder()
	gelijk(st()["verhaal"]["gesprek"], "komma.hub", "praten met het maatje")
	await tik("weg")
	await tik("menu")
	await beelden(3)
	gelijk(h.naam, "titel", "naar de titel")
	sluit()

## Een lintje gaat meteen aan de vlieger, ook als je wegloopt terwijl het nog vliegt.
func test_een_lintje() -> void:
	await begin({})
	await zet("weg begin")
	await tik("voorwerp:lint_markt")
	await verder()
	waar(Staat.heeft("lint:markt"), "lint:markt")
	gelijk(Staat.tas, [], "niet in de tas")
	waar(not st()["knoppen"].has("voorwerp:lint_markt"), "en weg van de plek")
	sluit()

func test_iets_op_de_verkeerde_plek() -> void:
	await begin({"meel": "takel", "plek_zwengel": "vijver"})
	await zet("weg begin")
	await zet("pak zwengel@vijver")
	gelijk(Staat.waarde("ligt:zwengel"), "", "ligt nergens meer")
	await reis("markt")
	await in_hand("zwengel")
	await tik("dier:dons")
	await verder()
	waar(Staat.in_tas("zwengel"), "blijft in de tas")
	gelijk(blad(), "", "geen gesprek")
	sluit()

# ------------------------------------------------------------------ het begin: mag ik luisteren, dier, film, naam

func _met_pagina(ja: bool) -> void:
	Oor.met_pagina = (func() -> bool: return true) if ja else (func() -> bool: return Brug.aan())

func test_eerst_vraagt_komma_of_hij_mag_luisteren() -> void:
	h = await hoofd()
	Staat.boek = {}
	_met_pagina(true)
	Staat.instellingen.erase("mic_gevraagd")
	h.begin_verhaal()
	await beelden(2)
	gelijk(blad(), "luister", "mag ik luisteren?")
	h.terug()
	await beelden(3)
	gelijk([h.naam, blad(), Verhaal.nu], ["titel", "", null], "de terugknop: weer naar de titel")
	h.begin_verhaal()
	await beelden(2)
	await tik("luister")
	Brug.ontvang('{"soort":"mic","stand":"mag"}')
	await beelden(2)
	gelijk(blad(), "kiesdier", "het mag: dan een dier")
	h.terug()
	await beelden(3)
	gelijk([h.naam, Staat.bezig()], ["titel", false], "ook daar kun je terug, en er is nog geen verhaal")
	h.begin_verhaal()
	await beelden(2)
	gelijk(blad(), "kiesdier", "en de volgende keer vraagt niemand iets")
	h.terug()
	await beelden(3)
	Staat.instellingen.erase("mic_gevraagd")
	Oor.mag = false
	h.begin_verhaal()
	await beelden(2)
	await tik("luister")
	Brug.ontvang('{"soort":"mic","stand":"nee","waarom":"geweigerd"}')
	await beelden(3)
	gelijk([blad(), st()["knoppen"].keys()], ["luister", ["luister", "weg"]], "het mag niet: het verhaal wacht")
	Brug.ontvang('{"soort":"mic","stand":"mag"}')
	Brug.ontvang('{"soort":"geladen","draden":4}')
	await beelden(3)
	await tik("dier_poes")
	for i in GEDULD:
		if blad() == "lezen" or st()["scherm"] == "wereld": break
		await beelden()
	if Hoofd.bestaat("intro"):
		gelijk([st()["fase"], st()["kop"]], ["luistert", "Lees de naam van het verhaal."], "en nu het mag leest het kind")
		await lees(0)
		gelijk(Staat.boek["dagen"][Time.get_date_string_from_system()]["gelezen"], 1, "die zin telt al mee")
	Staat.stel_in("mic_gevraagd", true)
	_met_pagina(false)
	sluit()

func test_herladen_in_het_begin() -> void:
	if not Hoofd.bestaat("intro"): return
	h = await hoofd()
	Staat.boek = {}
	h.begin_verhaal()
	await beelden(2)
	h.blad().klaar.emit({"speler": "vos"})
	for i in GEDULD:
		if blad() == "lezen": break
		await beelden()
	await herstart()                                            # midden in de titelronde dicht: de film komt nog eens
	gelijk([st()["scherm"], Staat.verhaal.get("speler")], ["intro", "vos"], "de film opnieuw, zonder weer te kiezen")
	for i in GEDULD:
		if blad() == "lezen": break
		await beelden()
	h.terug()                                                   # wie de naam niet leest loopt weg: terug naar de titel, en de volgende keer weer de film
	for i in GEDULD:
		if st()["scherm"] == "titel" and not st()["wisselt"]: break
		await beelden()
	gelijk([st()["scherm"], Staat.verhaal.get("intro", false)], ["titel", false], "het verhaal begon nog niet")
	h.begin_verhaal()
	await naam_lezen()
	gelijk([Staat.plek, Staat.verhaal.get("intro")], ["markt", true], "naar de markt")
	await verder()
	await herstart()
	gelijk(st()["scherm"], "wereld", "en daarna geen film meer")
	sluit()

func test_een_oud_verhaal_krijgt_geen_film() -> void:
	h = await hoofd()
	_met_pagina(true)
	Staat.uit_tekst('{"versie":2,"plek":"molen","tas":[],"vlaggen":{"begin_klaar":true,"lot:dader":"bol"},"verhaal":{"aflevering":"aflevering1","speler":"hond","zaad":3,"begonnen":true}}')
	h.begin_verhaal()
	await beelden(4)
	gelijk([st()["scherm"], blad(), Staat.plek], ["wereld", "", "molen"], "gewoon verder waar het was")
	_met_pagina(false)
	sluit()

func test_het_lampje() -> void:
	await begin({})
	await zet("weg begin")
	_met_pagina(true)
	Oor.geef_op()
	Verhaal.nu.paneel.oor.emit()
	await beelden(2)
	gelijk([blad(), st()["verhaal"]["bezig"], Verhaal.nu.paneel._lampje.wat()], ["luister", true, "doof"], "nog eens proberen")
	await tik("luister")
	Brug.ontvang('{"soort":"mic","stand":"mag"}')
	Brug.ontvang('{"soort":"geladen","draden":4}')
	await beelden(2)
	gelijk([blad(), Verhaal.nu.paneel._lampje.wat()], ["", "oor"], "het lampje is weer een oor")
	_met_pagina(false)
	sluit()

# ------------------------------------------------------------------ vier vaste gevallen: weglopen op het slechtste moment

## Zet het verhaal neer vlak voor iets, met deze vlaggen en tas.
func _sta(lot: Dictionary, plek: String, vlaggen: Array, tas := []) -> void:
	await begin(lot)
	await zet("weg begin")
	for v: String in vlaggen: Staat.zet(v)
	for t: String in tas: Staat.pak(t)
	await Verhaal.nu.naar(plek)
	await verder()

func _tot_blad(naam: String) -> void:
	for i in 20:
		if blad() == naam or not st()["knoppen"].has("verder"): return
		await tik("verder")

## Bol heeft het meel al en de koek is niet gelezen: hij ligt er de volgende keer nog.
func test_terug_op_de_letterkoek() -> void:
	await _sta({"meel": "takel"}, "bakkerij", ["begin_klaar", "zak_neer", "zag:bol.hallo"], ["meel"])
	await tik("dier:bol")
	await _tot_blad("leesding")
	gelijk(blad(), "leesding", "de letterkoek ligt er")
	waar(not Staat.in_tas("meel"), "het meel is op")
	h.terug()
	await verder()
	waar(not Staat.heeft("regel1"), "nog niet gelezen")
	await herstart()
	await verder()
	await tik("dier:bol")
	await _tot_blad("leesding")
	gelijk(blad(), "leesding", "de koek ligt er nog")
	await verder()
	waar(Staat.heeft("regel1"), "en nu wel")
	sluit()

## Weg tijdens het antwoord van Roest: het schepnet heb je dan al.
func test_weg_tijdens_het_antwoord() -> void:
	await _sta({"fles": "poel"}, "haven", ["begin_klaar", "zag:roest.hallo"])
	await tik("dier:roest")
	await verder()
	var k: Array = st()["verhaal"]["kaartjes"]
	log.append("kies regel")
	await lees(k.find("regel"))
	gelijk(blad(), "gesprek", "Roest antwoordt")
	await tik("weg")
	await verder()
	waar(Staat.in_tas("schepnet"), "het schepnet zit in de tas")
	sluit()

## Wie bekent terwijl alle regels er al zijn, hoort daarna bij de molen. Tot je weggaat staat hij hier nog, en dan praat hij ook nog.
func test_de_dader_blijft_praten_tot_je_weggaat() -> void:
	await _sta({"dader": "bol"}, "bakkerij", ["begin_klaar", "zag:bol.hallo", "regel1", "regel2", "regel3", "spoor_afdruk", "spoor_ding"])
	Staat.zet("dader_bekend")
	await tik("dier:bol")
	await beelden(4)
	gelijk(blad(), "gesprek", "hij zegt nog iets")
	sluit()

func test_dicht_na_het_lied_en_na_het_feest() -> void:
	await _sta({"dader": "knol"}, "molen", ["begin_klaar", "regel1", "regel2", "regel3", "dader_bekend", "spoor_afdruk"])
	await tik("ding:slaapsteen")
	await _tot_blad("leesding")
	gelijk(blad(), "leesding", "het windlied")
	h.terug()                                                      # weglopen: dan slaapt de wind gewoon door
	await verder()
	waar(not Staat.heeft("wind_terug"), "niet gelezen, geen wind")
	await tik("ding:slaapsteen")
	await _tot_blad("leesding")
	await tik("verder")                                            # eerst wat Komma zegt; dan maakt de ballon plaats voor de molen
	gelijk(st()["fase"], "luistert", "nu het lied")
	await lees(0)
	for i in 60:
		if Staat.heeft("wind_terug"): break
		if st()["knoppen"].has("verder"): await tik("verder")
		await beelden()
	waar(Staat.heeft("wind_terug"), "de wind is terug; blad '%s' %s %s" % [st()["verhaal"], st().get("tekst"), log.slice(-10)])
	await herstart()
	await verder()
	gelijk(st()["scherm"], "wereld", "we lopen gewoon weer rond")
	await reis("strand")
	await tik("dier:dons")
	await verder()
	waar(st()["verhaal"]["gesprek"].begins_with("feest"), "daar begint het feest")
	geknald = false
	await kies("klaar")
	await slot()
	gelijk(st()["scherm"], "einde", "het slotbeeld")
	var keer: int = Staat.boek["klaar"]["aflevering1"]["keer"]
	var bewaard := Staat.als_tekst()
	await herstart()                                               # het slotbeeld is geweest: nu mag je rondlopen
	await verder()
	gelijk(st()["scherm"], "wereld", "rondlopen in het dal met wind")
	gelijk(Staat.boek["klaar"]["aflevering1"]["keer"], keer, "en dat telt niet nog eens")
	h.stop_verhaal()                                               # en andersom: dicht voor het slotbeeld, dan komt het alsnog
	Staat.uit_tekst(bewaard)
	Staat.vlaggen.erase("zag:einde")
	h.begin_verhaal()
	for i in 30:
		if st()["scherm"] == "einde": break
		await beelden()
	gelijk(st()["scherm"], "einde", "het slotbeeld komt alsnog")
	sluit()

# ------------------------------------------------------------------ na de keuring van 22 december

## De fles: een tik in de tas en de brief ligt er.
func test_de_fles_gaat_bij_een_tik_open() -> void:
	await _sta({"fles": "poel"}, "strand", ["begin_klaar", "net_gekregen", "fles_gepakt"], ["fles"])
	await tik("tas_fles")
	await beelden(3)
	gelijk(blad(), "leesding", "de brief")
	await verder()
	waar(Staat.heeft("regel2"), "de tweede regel")
	sluit()

func test_een_bord_glinstert_tot_het_gelezen_is() -> void:
	await begin({})
	await zet("weg begin")
	waar(wereld().get("gegevens")["ongelezen"].has("feestbord") and wereld().get("gegevens")["ongelezen"].has("kraam"), "ongelezen: %s" % [wereld().get("gegevens")["ongelezen"]])
	await tik("ding:feestbord")
	await verder()
	waar(not wereld().get("gegevens")["ongelezen"].has("feestbord"), "gelezen is gelezen")
	waar(wereld().get("gegevens")["ongelezen"].has("kraam"), "de kraam nog niet")
	sluit()

## Wie het gevraagde al bij zich heeft hoeft niets nog eens te vragen, ook niet bij de eerste ontmoeting.
func test_met_het_gevraagde_in_de_tas() -> void:
	for q: Array in [["bol", "bakkerij", {"meel": "takel"}, "meel", "koek_klaar"], ["knol", "moestuin", {"meel": "ruil"}, "gieter", "meel_geruild"],
			["roest", "haven", {"fles": "toren"}, "emmer", "vis_gekregen"], ["dommel", "vuurtoren", {"fles": "toren"}, "vis", "fles_gepakt"]]:
		await _sta(q[2], q[1], ["begin_klaar"], [q[3]])
		await tik("dier:" + q[0])
		await beelden(3)
		waar(Staat.heeft(q[4]), "%s ziet %s meteen" % [q[0], q[3]])
		sluit()

func test_op_het_feest_eerst_roepen_dan_klaar() -> void:
	await _sta({"dader": "knol"}, "strand", ["begin_klaar", "regel1", "regel2", "regel3", "dader_bekend", "wind_terug"])
	await tik("dier:dons")
	await verder()
	var k: Array = st()["verhaal"]["kaartjes"]
	waar(k.size() == 3 and not k.has("klaar"), "drie keer roepen: %s" % [k])
	await kies("hoed")
	waar(st()["verhaal"]["kaartjes"].has("klaar"), "na een roep mag het feest uit")
	await kies("klaar")
	await slot()
	gelijk(st()["scherm"], "einde", "het slotbeeld")
	await tik("rond")
	await verder()
	gelijk(st()["scherm"], "wereld", "nog even rondlopen")
	waar(str(st()["verhaal"]["paneel"]["paneel"]).begins_with("Alles is klaar"), "Komma zegt dat het klaar is: %s" % st()["verhaal"]["paneel"])
	gelijk(wereld().get("_over").get_children().filter(func(n: Node) -> bool: return n is Paneel and not n.is_queued_for_deletion()).size(), 1, "een paneel, niet twee over elkaar")
	sluit()
