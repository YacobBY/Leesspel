# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De code van een speelvorm zit in een pakket ("vormen" in pakketten.json). Bij het begin van het verhaal is dat al open. Is het er toch niet, dan pakt Komma zijn
## tas in, net als bij een verhaal, en gaat het spel daarna gewoon open. Hier staat de code er altijd; of de rest er niet naar wijst keurt toets_pakketten.mjs.

const SPELEN := {"aflevering2": "lijn_lamp", "aflevering3": "slee_leer", "aflevering4": "droom_bol"}      ## praatlijn, slee, slapers
var _lijn: Array = []

## Deze pakketten zijn onderweg, en de lijn geeft niets door.
func _onderweg(namen: Array) -> void:
	Pakket.mist = namen
	for n: String in namen:
		_lijn.append(Pakket.new())
		Pakket._loopt[n] = _lijn[-1]

func _binnen() -> void:
	for n: String in Pakket.mist: Pakket._loopt.erase(n)
	Pakket.mist = []

func _vraag_om(id: String, blad: String) -> void:
	Verhaal.nu.doe([["speel", id]])
	await _tot(blad)

func _tot(blad: String) -> void:
	for i in 60: if st()["blad"] != blad: await beelden()

func _schoon() -> void:
	_binnen()
	for p: Pakket in _lijn: p.free()
	_lijn = []
	ruim_op()

func test_het_spel_wacht_op_zijn_pakket() -> void:
	for v: String in SPELEN:
		verhaal = v
		var id: String = SPELEN[v]
		var vorm: String = spelen()[id]["vorm"]
		await begin_verhaal(id)
		_onderweg(Pakket.van_vorm(vorm))
		waar(Pakket.van(v).has(Pakket.mist[0]), "%s: het pakket van %s hoort bij dit verhaal" % [v, vorm])
		await _vraag_om(id, "ophalen")
		await beelden(30)
		gelijk([st()["blad"], st()["haalt"], st().get("spel")], ["ophalen", true, null], "%s: Komma pakt de tas in, het spel is er nog niet" % vorm)
		_binnen()
		await _tot(vorm)
		gelijk([st()["blad"], st().get("spel", {}).get("id"), h.blad() is Speelvorm], [vorm, id, true], "%s: het pakket is er, en het spel gaat open" % vorm)
		_schoon()

func test_terug_tijdens_het_wachten() -> void:
	verhaal = "aflevering3"
	await begin_verhaal("slee_leer")
	var plek := Staat.plek
	_onderweg(["p-afl3"])
	await _vraag_om("slee_leer", "ophalen")
	h.terug()
	await _tot("")
	gelijk([st()["blad"], h.naam, Staat.plek, Verhaal.nu != null], ["", "wereld", plek, true], "terug: het kind staat weer in het dal, op dezelfde plek")
	waar(not Staat.verhaal.has("spel"), "en er is geen half spel bewaard")
	_binnen()
	await _vraag_om("slee_leer", "slee")
	gelijk(st()["blad"], "slee", "is het er later wel, dan gaat het spel open")
	_schoon()

func test_het_lukt_niet() -> void:
	verhaal = "aflevering4"
	await begin_verhaal("droom_bol")
	_onderweg(["p-afl4"])
	await _vraag_om("droom_bol", "ophalen")
	Pakket._loopt.erase("p-afl4")                            # niet gelukt: het pakket is er nog steeds niet
	await beelden(4)
	gelijk([st()["tekst"], st()["knoppen"].has("nogeens"), st()["knoppen"].has("terug")], [Oefening.NOG_NIET, true, true], "Komma zegt het, en er zijn twee knoppen")
	_onderweg(["p-afl4"])
	await tik("nogeens")
	gelijk(st()["haalt"], true, "nog een keer: het haalt weer")
	_binnen()
	await _tot("slapers")
	gelijk(st()["blad"], "slapers", "en dan gaat het open")
	_schoon()
