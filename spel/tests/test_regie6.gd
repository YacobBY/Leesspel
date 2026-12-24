# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De grote momenten van aflevering 6: het bed aan de vliegers, de sprongen over de beek, de kap die valt, zijn naam in de lucht, en wat er gebeurt als het kind
## midden in vier uur wegloopt of de pagina sluit.

func _init() -> void: verhaal = "aflevering6"

const LOT := {"spoor": "roest", "hobbels": "kar", "legt": "1"}

## Op een plek, zonder dat er een spel ligt.
func sta(plek: String, vlaggen := []) -> Verhaal:
	await open("stenen_markt", {"plek": "markt_wit", "vlaggen": ["begin_klaar", "op_pad", "gegroet"] + vlaggen, "lot": LOT})
	h.blad().terug()
	await beelden(6)
	if plek != "markt_wit": await Verhaal.nu.naar(plek)
	await beelden(4)
	return Verhaal.nu

## Boven het dal loopt niemand: wie van de markt weer omhoog komt zit er meteen, jij op bed en Komma op het kussen.
func test_boven_zit_je() -> void:
	var v := await sta("markt_wit")
	await v.naar("vliegers", "", "markt_wit")
	await beelden(4)
	var w := v._wereld()
	var bed: Vector2 = w.staplek("bed")
	gelijk(w.dier("speler").voxel, bed, "jij zit op het bed")
	gelijk(w.dier("maatje").voxel, w.staplek("kussen"), "Komma op het kussen")
	gelijk(w.dier("speler").houding, "zit", "en je slaapt niet meer")
	await v.naar("vliegers", "bed")
	await beelden(3)
	gelijk(v._wereld().dier("speler").houding, "zit", "ook niet als het verhaal je er even heen brengt")
	gelijk(gegevens()["wereld"]["start"].get("doek"), "dicht", "alleen het begin is in het donker")
	ruim_op()

## Met een boog naar een staplek: daar staat hij dan echt. Naar een punt op het beeld: daar blijft hij, tot hij verder gaat.
func test_met_een_boog() -> void:
	var v := await sta("beek")
	var w := v._wereld()
	var n: Node2D = w.dier("speler")
	await v.doe([["toon", "rij_over", [{"boog": "speler", "x": 109, "y": 231, "ms": 60, "hoog": 12}]]])
	gelijk(n.voet(), Vector2(109, 231), "op de steen")
	await v.doe([["toon", "rij_over", [{"boog": "speler", "naar": "overkant", "ms": 60, "hoog": 12}]]])
	gelijk(n.voxel, w.staplek("overkant"), "aan de overkant")
	waar(w.vrij(n.voxel), "daar kan hij lopen")
	waar(w.vrij(w.staplek("overkant_m")), "en Komma ook")
	waar(absf(n.voet().x - Platen.op_plek(w.plek, w.staplek("overkant_m").x, w.staplek("overkant_m").y).x) >= 48.0, "ver genoeg uit elkaar")
	ruim_op()

## Een steen op je kop gaat mee waar je heen gaat, en gaat er weer af.
func test_een_steen_op_je_kop() -> void:
	var v := await sta("beek")
	var w := v._wereld()
	var d: Dictionary = w.ding("kopsteen")
	await v.doe([["toon", "kopsteen", [{"beeld": "kopsteen"}, {"op": "speler"}]]])
	var n: Node2D = w.dier("speler")
	waar(d["s"].position.distance_to(n.voet() + Vector2(0, -26)) < 26.0, "hij ligt op je kop: %s bij %s" % [d["s"].position, n.voet()])
	n.zet_neer(w.staplek("overkant"))
	await beelden(3)
	waar(d["s"].position.distance_to(n.voet() + Vector2(0, -26)) < 26.0, "en hij gaat mee")
	await v.doe([["toon", "kopsteen", [{"terug": true}, {"beeld": "kopsteen_uit"}]]])
	await beelden(2)
	waar(str(d["naam"]).begins_with("kopsteen_uit"), "daarna is hij er niet meer: %s" % d["naam"])
	waar(not d.has("op"), "en laat hij je los")
	ruim_op()

## De kap valt pas als het verhaal hem laat vallen, niet al bij de vlag.
func test_de_kap_valt() -> void:
	var v := await sta("hol", ["lade_er", "pijlen_om", "st_a", "beek_over", "beek_door", "beek_val", "st_p", "tunnel_open", "kar_weg", "lampjes_aan", "licht_aan", "gat_groot", "weet_zak", "doos_gezien", "doos_open",
		"adres_gelezen", "brief_1_gelezen", "brief_2_gelezen"])
	var w := v._wereld()
	var mol: Node2D = w.dier("mol")
	waar(mol.dracht().begins_with("kap"), "eerst is hij een lamp")
	var zag := [""]
	v.stap.connect(func(soort: String, wat: String) -> void: if soort == "zet" and wat == "brieven_gelezen": zag[0] = mol.dracht())
	var los: Array = gegevens()["leesdingen"]["brief_3"]["dan"]
	var i := range(los.size()).filter(func(k: int) -> bool: return los[k][0] == "zet")[0] as int
	var toon: Array = los.filter(func(g: Array) -> bool: return g[0] == "toon" and g[2].any(func(q: Dictionary) -> bool: return q.has("valt")))[0]
	waar(toon[2].any(func(q: Dictionary) -> bool: return q.get("valt", "") == "mol"), "het script laat hem vallen")
	await v.doe([los[i], toon])
	waar(zag[0].begins_with("kap"), "bij de vlag heeft hij hem nog op")
	gelijk(mol.dracht().contains("kap"), false, "daarna niet meer")
	waar(w.ding("kap_los")["s"].visible and str(w.ding("kap_los")["naam"]).begins_with("kap_los"), "hij ligt op de grond")
	ruim_op()

## Zijn naam hangt in de lucht, en elke letter vliegt naar zijn eigen bord.
func test_zijn_naam_in_de_lucht() -> void:
	var g: Dictionary = gegevens()["gesprekken"]["vier"]["knopen"]["zwerm"]
	waar(bool(g.get("heel", false)), "wie halverwege wegloopt ziet de vlucht nog eens")
	var rij: Array = []
	for q: Array in g["dan"]: if q[0] == "toon": for s: Dictionary in q[2]: if s.has("landt") and s["landt"] != "woorden": rij.append([s["landt"], str(q[1]).get_file()])
	gelijk(rij, [["r", "brilbord"], ["t", "mutsbord"], ["o", "botbord"], ["e", "soepbord"], ["S", "stoeltje"]], "van links naar rechts over de lijn, en de S op zijn stoel")
	for c: String in "Stoer": waar(Platen.heeft("plakboek", "letter/" + c), "letter %s heeft een plaat" % c)
	for c: String in "Stoer": waar(Platen.heeft("stenen", "lettertegel_" + c), "tegel %s is van zijn eigen bord" % c)

## Midden in vier uur sluit het kind de pagina, of het loopt weg: dan gaat het gesprek verder bij de knoop waar het was, en slaat niets over.
func test_vier_uur_slaat_niets_over() -> void:
	await sta("markt_wit", ["boven", "voorgesteld", "kan_gezegd"])
	var a := Aflevering.laad(verhaal)
	gelijk(a.begin_knoop("vier"), "stoer", "nog niet geroepen")
	Staat.zet("zak_gelezen")
	gelijk(a.begin_knoop("vier"), "zwerm", "geroepen, maar nog niet geland")
	var k := a.knoop("vier", "zwerm")
	for q: Array in k["dan"]: if q[0] == "zet": a.voer_uit([q])
	gelijk(a.begin_knoop("vier"), "zwerm", "halverwege de vlucht: weer de vlucht")
	k = a.knoop("vier", "lezen")
	for q: Array in k["dan"]: if q[0] == "zet": a.voer_uit([q])
	gelijk(a.begin_knoop("vier"), "lezen", "bij de korte beelden: weer die")
	Staat.zet("doek_gelezen")
	gelijk(a.begin_knoop("vier"), "gasten", "en daarna de gasten")
	ruim_op()

## Een kort beeld van een andere plek: wie dan wegloopt of de pagina sluit staat weer op de markt.
func test_even_ergens_anders() -> void:
	var v := await sta("markt_wit", ["boven", "voorgesteld", "kan_gezegd", "zak_gelezen", "woorden_thuis"])
	v._diep += 1
	await v._voer([["ga", "vliegers", "bed", "even"]])
	gelijk(Staat.plek, "vliegers", "even boven het dal")
	waar(not v._wereld().dier("speler").visible, "maar jij staat op de markt: het bed is leeg")
	gelijk(str(Staat.verhaal.get("terug", "")), "markt_wit", "met onthouden waarheen terug")
	await v._voer([["ga", "station_tijd", "speler", "even"]])
	gelijk(str(Staat.verhaal.get("terug", "")), "markt_wit", "ook na nog een plek")
	await v._klaar_met()
	gelijk(Staat.plek, "markt_wit", "weer terug")
	gelijk(str(Staat.verhaal.get("terug", "")), "", "en vergeten")
	ruim_op()

## De stenen die in de la gaan liggen niet meer om de put; loopt het kind weg, dan liggen ze er weer.
func test_de_stenen_liggen_in_de_la() -> void:
	await open("stenen_markt", {"plek": "markt_wit", "vlaggen": ["begin_klaar", "op_pad", "gegroet"], "lot": LOT})
	var w := Verhaal.nu._wereld()
	waar(not w.ding("putstenen")["s"].visible, "in de la")
	h.blad().terug()
	await beelden(6)
	waar(w.ding("putstenen")["s"].visible, "en weer op de grond")
	ruim_op()

## Iedereen rent naar het feest; jij en Komma lopen er zelf heen.
func test_iedereen_rent_weg() -> void:
	var v := await sta("markt_wit", ["boven", "voorgesteld", "kan_gezegd", "zak_gelezen", "woorden_thuis", "dal_las"])
	var w := v._wereld()
	waar(w.dieren().size() > 4, "het plein is vol")
	await v.doe([["loop", "*", "viersprong"]])
	gelijk(w.dieren().keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"]), [], "iedereen is weg")
	var a: Array = gegevens()["aankomst"].filter(func(q: Dictionary) -> bool: return q["plek"] == "molen_feest" and str(q["dan"]).contains("feest"))
	waar(not a.is_empty(), "en bij de molen begint het feest als jij er bent")
	ruim_op()

## Het bed zakt langs zijn eigen beeldjes en ligt dan in het koren.
func test_het_bed_landt() -> void:
	var v := await sta("markt_wit")
	Staat.zet("boven")
	Staat.zet("feest_begint")
	Staat.zet("feest_klaar")
	await v.naar("molen_feest", "speler")
	await beelden(3)
	var d: Dictionary = v._wereld().ding("bed_lucht")
	await v.doe([["zet", "wind_slaapt"], ["toon", "bed_lucht", [{"drijft": "bed_zakt", "ms": 200}]]])
	gelijk(d["schuif"], Vector2.ZERO, "hij hangt nergens tussenin")
	await beelden(2)
	gelijk(d["naam"], "bed_koren", "en ligt in het koren")
	ruim_op()

## Een regel van het kind midden in een gesprek (`meteen`): het is meteen aan de beurt, en wie net praatte blijft in beeld.
func test_meteen_lezen() -> void:
	var v := await sta("markt_wit")
	for id: String in gegevens()["leesdingen"]: if id.begins_with("gedicht_"): waar(bool(gegevens()["leesdingen"][id].get("meteen", false)), "%s begint meteen" % id)
	v._sprak = "wasbeer"
	v._gesprek = "feest.gedicht"                            # midden in een gesprek; los gelezen staat er niemand bij
	v._lees("gedicht_a_soep")
	await beelden(8)
	var b := h.blad()
	waar(b != null and b._in_ronde, "het kind is aan de beurt, zonder Verder")
	waar(b != null and b._portretten.has("wasbeer"), "met Tinus in beeld")
	ruim_op()

## Loopt het kind weg terwijl zijn naam in de lucht hangt, dan waaien de letters weg.
func test_letters_blijven_niet_hangen() -> void:
	var v := await sta("markt_wit", ["boven"])
	var w := v._wereld()
	Hoofd.rust = false
	w.bios(true, true)
	w.toon("zak", [{"zweeft": "Stoer", "ms": 60}])
	await beelden(4)
	gelijk(w._hangt.size(), 5, "vijf letters")
	w.bios(false, true)
	gelijk(w._hangt.size(), 0, "en weer weg")
	Hoofd.rust = true
	ruim_op()

## Wie hier al niet meer woont maar nog op het toneel staat houdt op wat hij op had: Stoer zijn hoed, als de wind net slaapt.
func test_zijn_hoed_blijft_op() -> void:
	var v := await sta("markt_wit", ["hoed_gekozen", "boven", "feest_begint", "feest_gevierd", "feest_klaar"])
	Dal.zet("hoed", "hoog")
	await v.naar("molen_feest")
	await beelden(4)
	gelijk(v._dracht.get("mol", ""), "hoed_hoog", "hij heeft hem op")
	Staat.zet("wind_slaapt")
	v._ververs()
	waar(v.afl.dracht("molen_feest").get("mol", "") == "", "hij woont hier niet meer")
	gelijk(v._dracht.get("mol", ""), "hoed_hoog", "en hij houdt hem op tot het beeld weg is")
	ruim_op()

## Is er geen schaduw (`licht`), dan tekent `helder` niets dubbel over je dier heen, en schuift de wereld op tot je jezelf ziet.
func test_bij_de_beek_zie_je_jezelf() -> void:
	var v := await sta("beek")
	v.praat("beek", "rijen")
	await beelden(8)
	var b := h.blad()
	waar(b != null and b._helder != null and not b._helder.visible, "geen stenen over je kop")
	waar(b != null and b.bovenkant() < b.size.y, "en de wereld maakt plaats")
	ruim_op()

## "'s" staat nooit alleen aan het eind van een regel, en de hoogte die vooraf berekend wordt klopt daarmee.
func test_een_losse_s_plakt() -> void:
	await sta("markt_wit")                                  # in het spel zelf: daar staan de letters goed
	var tekst := "Dat hoorde ik 's avonds bij de waterput."
	for breed in range(90, 330, 12):
		var z := LeesZin.maak(tekst, 20)
		z.size = Vector2(breed, 10)
		h.add_child(z)
		await beelden(3)
		var s: Control = z.get_child(3)
		var w: Control = z.get_child(4)
		if breed > s.size.x + w.size.x + 12.0: gelijk(s.position.y, w.position.y, "breed %d: 's staat bij avonds" % breed)
		gelijk(LeesZin.hoogte(tekst, 20, breed), z.get_combined_minimum_size().y, "breed %d: even hoog als berekend" % breed)
		z.queue_free()
	ruim_op()

## Wie herlaadt terwijl hij wakker wordt begint verderop in het gesprek; het doek van het begin is dan nog dicht, en gaat vanzelf open.
func test_achter_een_dicht_doek_praat_niemand() -> void:
	var v := await sta("vliegers")
	await v._donker(1.0, "dicht")
	waar(v._doek != null, "het doek is dicht")
	v.praat("begin", "hub")
	await beelden(8)
	waar(h.blad() != null, "Tjilp zegt iets")
	waar(v._doek == null or not is_instance_valid(v._doek), "en het doek is open")
	ruim_op()
