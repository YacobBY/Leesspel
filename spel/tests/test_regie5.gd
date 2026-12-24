# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De grote momenten van aflevering 5: het donkere begin in de bus, de kikker in het emmertje, de stem uit het gat, de zee, de wolk die stijgt, de prent en de wolkjes met
## wat het kind schreef.

func _init() -> void: verhaal = "aflevering5"

const STIL := {"in": {"begin": []}}

## Op een plek, zonder dat er een spel ligt.
func sta(plek: String, vlaggen := [], lot := {}) -> Verhaal:
	await open("koor_boem", {"plek": "putbodem", "vlaggen": ["begin_klaar"] + vlaggen, "lot": {"water": "put", "water_hik": "over", "muts": "draad", "gast": "leeuw", "brieven": "knol"}.merged(lot, true), "in": {"begin": []}})
	h.blad().terug()
	await beelden(6)
	if plek != "putbodem": await Verhaal.nu.naar(plek)
	await beelden(4)
	return Verhaal.nu

## Eerst is er niets te zien en slapen jullie; dan valt er licht door de gleuf; dan gaat het doek open en worden jullie wakker.
func test_het_begin_in_de_bus() -> void:
	var v := await sta("putbodem")
	v.afl.voer_uit([["wis", "begin_klaar"]])
	await v._donker(1.0, "dicht")
	await v.naar("busbuik", "bed")
	var w := v._wereld()
	waar(bool(w.gegevens.get("slaapt_door", false)), "achter dit doek slapen jullie door")
	gelijk(w.dier("maatje").houding, "slaapt", "ook het maatje")
	await v.doe([["doek", "gleuf"]])
	gelijk(v._doek.get_meta("hoe"), "gleuf", "er valt een streep licht")
	waar(v._doek.material is ShaderMaterial, "door het doek heen")
	var g: Vector4 = v._doek.material.get_shader_parameter("gleuf")
	var voet: Vector4 = v._doek.material.get_shader_parameter("voet")
	waar(g.x < g.z and g.w < voet.w and voet.z - voet.x > g.z - g.x, "van de gleuf naar beneden, en breder: %s %s" % [g, voet])
	await v.doe([["doek", "open"]])
	waar(v._doek == null, "en open")
	waar(not bool(w.gegevens.get("slaapt_door", true)), "nu mogen jullie wakker worden")
	gelijk(gegevens()["wereld"]["start"].get("doek"), "dicht", "zo begint dit verhaal")
	ruim_op()

## Wie zo pas in de emmer springt staat er tot dan nog gewoon, ook al zegt de vlag al dat hij mee is.
func test_de_kikker_springt_eerst() -> void:
	var v := await sta("putbodem", ["boem_regel"])
	var d: Dictionary = v._wereld().ding("boem")
	waar(d["s"].visible, "Boem zit in de put")
	Staat.pak("emmer")
	var zag := [null]
	v.stap.connect(func(soort: String, wat: String) -> void: if soort == "zet" and wat == "boem_mee": zag[0] = d["s"].visible)
	await v.doe([["neem", "emmer"], ["geef", "emmer_boem"], ["zet", "boem_mee"], ["toon", "boem", [{"emmer": "in"}]]])
	gelijk(zag[0], true, "hij verdwijnt niet al bij de vlag")
	waar(not d["s"].visible, "daarna is hij weg")
	waar(Staat.tas.has("emmer_boem"), "en zit hij in de tas")
	ruim_op()

## De stem uit het gat: geen portret, geen naam, een klein grijs ballonnetje bij het gat, en Komma aan de andere kant.
func test_de_stem_uit_het_gat() -> void:
	for q: Array in [["putbodem", "molput", "gaatje"], ["markt_papier", "mol", "hoopje"]]:
		await sta(q[0])
		gelijk(PratendPortret.ver(q[1]), q[2], "%s: daar komt de stem uit" % q[0])
		gelijk(PratendPortret.ver("komma"), "", "Komma is gewoon te zien")
		var b := h.leg_op("gesprek", {"met": q[1], "zeg": [["", "komma", "neutraal", "Roep eens iets."], ["", q[1], "neutraal", "Nat."], ["", "komma", "schrik", "Hoorde je dat?"]]})
		await beelden(5)
		waar(not b._portretten.has(q[1]) and b._portretten.has("komma"), "%s: alleen Komma heeft een portret" % q[0])
		b._verder()
		await beelden(4)
		var bal: SpreekBallon = b._ballon
		waar(bal.grijs and bal.get_parent() == b._alles, "%s: het ballonnetje is grijs en hangt los" % q[0])
		waar(not b._naam.visible, "zonder naam")
		var gat: Rect2 = b._vlak_van(q[2])
		waar(bal.get_global_rect().grow(40.0).intersects(gat), "%s: vlak bij het gat (%s, %s)" % [q[0], bal.get_global_rect(), gat])
		waar(Rect2(Vector2.ZERO, b.size).encloses(Rect2(bal.position, bal.size)), "%s: in beeld" % q[0])
		b._verder()
		await beelden(4)
		waar(not bal.grijs and bal.get_parent() == b._ballonrand, "daarna praat Komma weer gewoon")
		ruim_op()

## Onder in de put klinkt alles nog eens; op de markt niet.
func test_galm() -> void:
	var v := await sta("putbodem")
	waar(Geluid.galm, "de put galmt")
	Geluid._na_rij.clear()
	Geluid.speel("plons")
	gelijk(Geluid._na_rij.size(), Geluid.NA_KLEIN.size(), "elk geluid komt terug")
	waar(Geluid._na_rij[-1][3] < Geluid._na_rij[0][3], "steeds zachter")
	await v.naar("markt_papier")
	waar(not Geluid.galm, "op het plein niet")
	ruim_op()

## De zee loopt binnen waar het kind bij staat, en blijft; de wolk gaat omhoog en neemt Soes mee.
func test_zee_en_wolk() -> void:
	var v := await sta("haven_leeg", ["rijm_goed", "klik_klaar"])
	var w := v._wereld()
	await v.doe([["toon", "zee", [{"vloei": "zee#2", "ms": 400}]], ["toon", "zee", [{"vloei": "zee#3", "ms": 400}]]])
	gelijk(w.ding("zee")["naam"], "zee#3", "de zee is er")
	waar(w.ding("zee")["s"].visible, "en te zien")
	await v.naar("wolk")
	w = v._wereld()
	var soes: Node2D = w.dier("dommel")
	waar(soes != null, "Soes ligt op de wolk")
	await v.doe([["toon", "wolk", [{"stijgt": "wolk_los", "hoog": 54, "ms": 500, "wie": "dommel"}]]])
	gelijk(w.ding("wolk")["naam"], "wolk_los", "de wolk hangt")
	gelijk(soes.offset_lucht, Vector2(0, -54), "met Soes erop")
	waar(not soes._schaduw.visible, "en haar schaduw blijft niet als een vlek op de buik van de wolk staan")
	ruim_op()

## De tekening met de hap: eerst alleen het blad of met de steen ernaast, dan past hij, dan is hij weg. Zolang staat er geen portret voor.
func test_de_prent() -> void:
	var v := await sta("moeras", ["muts_af", "rijm_goed"])
	for begin: String in ["prent_open", "prent_blad"]:
		await v.doe([["beeld", begin]])
		waar(Prent.ligt(), "%s: er ligt een prent" % begin)
		if not Prent.ligt(): break
		var b := h.leg_op("gesprek", {"met": "komma", "zeg": [["", "komma", "neutraal", "Zo een krul ken ik."]]})
		await beelden(4)
		waar(not b._portretten["komma"].visible, "geen portret ervoor")
		b._verder()
		await v.doe([["beeld", "prent_past"]])
		waar(Prent.nu._heel, "de steen past")
		await v.doe([["beeld", "prent_weg"]])
		await beelden(3)
		waar(not Prent.ligt(), "en opgeruimd")
	ruim_op()

## Wat het kind op de wolken schreef hangt er de volgende keer nog, tot het regent.
func test_de_wolkjes_blijven() -> void:
	var v := await sta("putbodem")
	v._onthoud("wolken", "vis+sok+hoed")
	gelijk(Staat._plat(Staat.verhaal).get("wolken"), "vis+sok+hoed", "ook na opnieuw openen")
	await v.naar("wolk")
	var n: Node2D = v._wereld().toneel().get_node_or_null("woordwolkjes")
	waar(n != null and n._s.size() == 3, "er hangen er drie")
	waar(not v._wereld().ding("wolkjes")["s"].visible, "in plaats van de lege")
	if n != null: waar(n.tik(n._s[1].position), "een tik laat er een springen")
	Staat.zet("rijm_goed")
	await v.naar("wolk")
	waar(v._wereld().toneel().get_node_or_null("woordwolkjes") == null, "de regen veegt de lucht leeg")
	ruim_op()

## Elk groot moment van het slot is er een zonder tas, en begint met kijken: hoogstens een ballon per beeld.
func test_het_slot_begint_met_kijken() -> void:
	var g: Dictionary = gegevens()["gesprekken"]
	for id: String in ["regen", "feest", "tuindans", "kadedans", "stijg", "plein"]: waar(bool(g[id].get("bios", false)), "%s: geen tas en geen knoppen" % id)
	for id: String in ["tuindans", "kadedans", "stijg", "plein"]:
		var eerst: Array = g[id]["knopen"][str(g[id]["start"][-1]["naar"])].get("dan", [])
		waar(not eerst.is_empty() and eerst[0][0] == "wacht" and float(eerst[0][1]) >= 1400.0, "%s: eerst twee tellen beeld (%s)" % [id, eerst.slice(0, 1)])
	for id: String in ["tuindans", "kadedans", "stijg"]:
		var n := 0
		for k: String in g[id]["knopen"]: for q: Array in g[id]["knopen"][k].get("dan", []): if q[0] == "zeg": n += q.size() - 1
		waar(n <= 1, "%s: hoogstens een ballon (%d)" % [id, n])

## Dansen: rond als een tol, en met een boog in een plas die van hem is.
func test_dansen() -> void:
	var v := await sta("markt_papier", ["rijm_goed", "klik_klaar"])
	for o: String in ["tol", "plons"]:
		await v.doe([["opdracht", "*", o]])
		for id: String in v._wereld().dieren(): waar(not v._wereld().dier(id)._druk, "%s staat na %s weer gewoon" % [id, o])
	ruim_op()

## Flap roept uit de wol terwijl het kind gewoon rondloopt: een tik op hem opent meteen het gesprek, een tik ernaast haalt alleen zijn ballon weg.
func test_wie_roept_is_meteen_aan_te_tikken() -> void:
	var v := await sta("haven_leeg", ["flap_rent"])
	var w := v._wereld()
	w.speel_grapje("wolpak", true)
	for i in 200:
		if is_instance_valid(w._wacht_op_lezen): break
		await beelden(1)
	waar(is_instance_valid(w._wacht_op_lezen), "hij roept")
	w.tik(Vector2(4, w.size.y * 0.5))
	await beelden(3)
	waar(not is_instance_valid(w._wacht_op_lezen) and h.blad() == null, "ernaast: alleen de ballon weg")
	w.speel_grapje("wolpak", true)
	for i in 200:
		if is_instance_valid(w._wacht_op_lezen): break
		await beelden(1)
	w.tik(w.vlakken()["ding:wolpak"].get_center())
	for i in 400:
		if h.blad() != null: break
		await beelden(1)
	waar(h.blad() != null, "op hem: het gesprek begint")
	ruim_op()

## Een woord in een ballon werd net gespeld en de ballon gaat weg: dan ruimt ook de spelling zich stil op.
func test_spellen_in_een_ballon_die_weggaat() -> void:
	var v := await sta("busbuik")
	var w := v._wereld()
	w.zeg("Jullie sliepen bovenop mij.", Rect2(100, 200, 40, 40))
	var b: Ballon = w._ballon
	b.woorden.spel(1)
	waar(Voorzeg.nu != null, "het woord wordt gespeld")
	b.free()
	w._ballon = null
	await beelden(4)
	Voorzeg.stop_nu()
	await beelden(4)
	waar(Voorzeg.nu == null or not is_instance_valid(Voorzeg.nu), "opgeruimd, zonder een fout in de motor")
	ruim_op()

## "'s" staat nooit alleen aan het eind van een regel, en de berekende hoogte klopt daarmee.
func test_s_hoort_bij_het_woord_erna() -> void:
	var zin := "Ik hoor jullie 's ochtends, 's middags en 's nachts."
	await sta("putbodem")
	for breed in range(170, 520, 14):
		var z := LeesZin.maak(zin, 25)
		z.size = Vector2(breed, 0)
		h.add_child(z)
		z.size = Vector2(breed, 0)
		await beelden(3)
		for i in z.get_child_count() - 1:
			if z.get_child(i).text == "'s": gelijk(z.get_child(i).position.y, z.get_child(i + 1).position.y, "%d breed: woord %d" % [breed, i])
		var regels := {}
		for k: Control in z.get_children(): regels[k.position.y] = true
		gelijk(roundi(LeesZin.hoogte(zin, 25, breed) / ceilf(Stijl.LEES.get_height(25))), regels.size(), "%d breed: zoveel regels" % breed)
		z.queue_free()
	ruim_op()

## Met zijn allen in een plas: niemand staat boven op een ander.
func test_samen_in_de_plas_zie_je_wie_wie_is() -> void:
	var w: GDScript = load("res://schermen/wereld/wereld.gd")
	var samen: Array = w.get_script_constant_map()["SAMEN"]
	for i in samen.size(): for j in i: waar((samen[i] as Vector2).distance_to(samen[j]) > 28.0, "%d en %d naast elkaar" % [i, j])

## In het slotlied ziet het kind zichzelf ook op een tablet: het toneel schuift daarvoor op, en de zangers blijven erop.
func test_jezelf_zien_bij_het_koor() -> void:
	var v := await sta("moeras", ["boem_thuis", "hik_thuis", "piep_gezien", "piep_geland", "wijsje_klaar", "proef_klaar", "muts_af", "steen_erin"])
	v._speel("koor_rijm")
	for i in 60: await beelden(1)
	var b := h.blad()
	waar(b != null and b.has_method("laagst"), "het koor staat er")
	if b != null and b.has_method("laagst"):
		var ruimte: float = b.bovenkant() / b.wereld.maat()
		waar(b.laagst() >= 260.0, "tot en met de kikkers")
		var jij: float = b.wereld.dier("speler").voet().y + 5.0
		if ruimte > 260.0: waar(b.laagst() >= jij - 1.0, "je staat er zelf ook op (%s van %s)" % [b.laagst(), jij])
	ruim_op()
