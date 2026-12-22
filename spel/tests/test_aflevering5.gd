# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat aflevering 5 van de motor vraagt: een aankomst die niets ophoudt, een bundel die op is, een ballonnetje van gewone maat, samen dansen, en verdergaan na een pauze in de regen.

var h: Hoofd

func start(plek: String, vlaggen: Array, tas: Array = []) -> Verhaal:
	h = await hoofd()
	Oor.nu = "geen"
	Staat.boek = {"speler": "hond", "klaar": {}, "dal": {}}
	Staat.verhaal = {"aflevering": "aflevering5"}
	Aflevering.dwing = {"water": "haven", "water_hik": "strand", "muts": "kriebel", "brieven": "knol", "gast": "bol"}
	Aflevering.laad("aflevering5").begin("hond", 5)
	Aflevering.dwing = {}
	for v: String in ["begin_klaar", "later_gezegd"] + vlaggen: Staat.zet(v)
	for v: String in Staat.tas.duplicate(): Staat.leg_weg(v)
	for v: String in tas: Staat.pak(v)
	Staat.plek = plek
	Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true})
	h.begin_verhaal()
	await beelden(10)
	return h.verhaal as Verhaal

func klaar() -> void:
	h.stop_verhaal()
	Platen.leg_erbij()
	Platen.zet_jaar("")
	Staat.boek = {}
	ruim_op()

func test_een_boer_houdt_het_kind_niet_op() -> void:
	var v := await start("markt", [])
	waar(not v.bezig(), "de bus boert, en het kind is vrij")
	await v._op_uitgang("molen")
	gelijk(Staat.plek, "molen", "meteen door naar de molen")
	klaar()

func test_de_bundel_is_op() -> void:
	var v := await start("moestuin", ["bus_leeg", "post_gehad", "gaf_pinguin", "gaf_schildpad"], ["steen_later", "brieven"])
	gelijk(v.afl.op(), [], "nog een brief")
	waar(v.paneel.vlakken().size() > 0 if v.paneel.has_method("vlakken") else true, "het paneel staat er")
	Staat.zet("gaf_knol")
	gelijk(v.afl.op(), ["brieven"], "alle drie weg")
	v._ververs()
	waar(not "brieven" in v.paneel._namen, "het vakje is weg: %s" % [v.paneel._namen])
	waar("brieven" in Staat.tas, "voor de puzzel blijft hij in de tas")
	klaar()

func test_een_ballonnetje_is_nooit_een_half_scherm() -> void:
	var v := await start("moeras", ["piep_gezien", "muts_af"], ["steen_later"])
	await beelden(4)
	var w := v._wereld()
	for i in 40:                                             # eerst de aankomst uit: onder een gesprek gaat een ballonnetje meteen weg
		if h.blad() == null: break
		h.blad().call("_verder")
		await beelden(3)
	waar(h.blad() == null, "er ligt niets meer open")
	Hoofd.rust = false                                       # zo gaat het op een telefoon
	for plek: Array in [["Die is nu mijn dak. Het lekt wel. En er is ook geen deur meer, zie ik.", Rect2(146, 66, 122, 158)], ["Sst! Wij zijn er niet.", Rect2(122, 0, 34, 92)], ["Hier!", Rect2(140, 240, 54, 36)]]:
		w.call("zeg", plek[0], plek[1])
		await beelden(14)
		var b: Ballon = w.get("_ballon")
		waar(b != null and b.size.y < 130.0, "%s: %s" % [plek[0], b.size if b != null else "weg"])
		waar(b.position.y >= 62.0, "niet over de knoppen: %s" % b.position)
	Hoofd.rust = true
	klaar()

func test_iedereen_danst() -> void:
	var v := await start("markt", ["bus_leeg", "brief_bezorgd", "rijm_goed", "klik_klaar", "dag_klaar"])
	var w := v._wereld()
	Hoofd.rust = false
	w.call("opdracht", "*", "spring")
	await beelden(3)
	var hoog := 0
	for i in 90:
		hoog = maxi(hoog, (w.get("_dieren") as Dictionary).values().filter(func(n: Node2D) -> bool: return n.lijf().position.y < -4.0).size())
		await beelden()
	waar(hoog >= 2, "er zijn er meer tegelijk in de lucht: %d" % hoog)
	var n: Node2D = w.call("dier", "speler")
	for i in 900:
		if not n._druk: break
		await beelden()
	await n.opdracht("rol")
	gelijk(n.lijf().rotation, 0.0, "na het rollen staat hij weer recht")
	gelijk(n.lijf().position, Vector2.ZERO, "en op zijn plaats")
	Hoofd.rust = true
	klaar()

func test_halverwege_de_regen_gaat_het_verder() -> void:
	var v := await start("moeras", ["rijm_goed", "steen_erin", "klik_klaar", "muts_af", "boem_thuis", "hik_thuis", "piep_geland", "wijsje_klaar", "proef_klaar"], ["steen_bericht"])
	await beelden(6)
	gelijk(v._gesprek, "feest.roep", "het kind roept het rond")
	klaar()
