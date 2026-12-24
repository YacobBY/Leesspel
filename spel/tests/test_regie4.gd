# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De grote momenten van aflevering 4: een dier houdt zijn houding vast, de tas gaat weg voor een groot moment, de dromer wordt een bult in zijn eigen bed,
## de zaal is dan van hem alleen, en het kleintje tikt eerst met zijn helm in de hap.
const Regels := preload("res://schermen/slapers/regels.gd")
const LEEG := {"begin": []}

func _init() -> void: verhaal = "aflevering4"

func st() -> Dictionary: return h.stand()

func test_een_dier_houdt_zijn_houding() -> void:
	await open("droom_bol")
	var n: Node2D = Verhaal.nu._wereld().dier("speler")
	n.vast(true)
	n.toon("sip")
	n._leef(0.5)
	n._leef(0.5)
	gelijk(n.beeld(), "sip", "zolang een ander hem vasthoudt blijft hij zo staan")
	n.vast(false)
	n._leef(0.1)
	waar(n.beeld() != "sip", "en daarna is hij weer van zichzelf")
	ruim_op()

## Wie in de laatste ronde naar bed gaat heeft de zaal voor zich alleen: ook wie daar woont staat even niet in beeld, en daarna wel weer.
func test_de_dromer_wordt_een_bult() -> void:
	for q: Array in [["thuis_bol", "bol", "mand", "mand_achter"], ["thuis_knol", "knol", "tent", "tent"]]:
		var lot := {"droom": q[1], "tweede": "flap", "loop": "bank", "vos": "kristalgang"}
		var b := await open(q[0], {"plek": "markt_zaal", "lot": lot, "vlaggen": ["begin_klaar", "droom_klaar"], "in": {"begin": [], "slot": []}, "door": true})
		var w := Verhaal.nu._wereld()
		for f: String in ["dons", "flap"]: waar(w.dier(f) != null and not w.dier(f).visible, "%s: %s is er even niet" % [q[0], f])
		waar(not str(w.ding(q[2])["naam"]).ends_with("_leunt"), "%s: hij leunt niet ook nog als plaatje tegen zijn bed" % q[0])
		await speel_uit(b)
		waar(str(w.ding(q[3])["naam"]).begins_with(q[2] + "_bult"), "%s ligt onder zijn deken, niet %s" % [q[1], w.ding(q[3])["naam"]])
		for f: String in ["dons", "flap"]: waar(w.dier(f) != null and w.dier(f).visible, "%s: %s staat er weer" % [q[0], f])
		ruim_op()

func test_weggaan_voor_hij_ligt() -> void:
	var b := await open("thuis_bol", {"plek": "markt_zaal", "lot": {"droom": "bol", "tweede": "flap", "loop": "bank", "vos": "kristalgang"}, "vlaggen": ["begin_klaar", "droom_klaar"], "in": LEEG})
	var w := Verhaal.nu._wereld()
	b.terug()
	await beelden(6)
	gelijk(w.ding("mand")["naam"], "mand_leunt", "dan staat hij weer tegen zijn mand te slapen")
	ruim_op()

## Eerst de deuk in de hap, en dan pas de grond in. De zin erover komt terwijl hij er nog staat.
func test_het_kleintje_tikt_eerst() -> void:
	var in_: Dictionary = spelen()["klein"]["in"]
	var bed: Dictionary = in_["slapers"][0]["bed"]
	gelijk([bed.get("zakt"), bed.get("tikt"), bed.get("gat")], ["bij_steen", "slaapsteen", "hoopje"], "zijn bed")
	gelijk(bed["zeg"][0][0], "a4_slaap_mol_s4", "de deuk past in de hap: die zin hoort bij het tikken")
	var kapot := in_.duplicate(true)
	kapot["slapers"][0]["bed"]["zeg"] = [["x"]]
	waar(not Regels.keur(kapot).is_empty(), "een kapotte zin bij het bed wordt gezien")
	waar(Regels.teksten(in_).any(func(t: Array) -> bool: return t[1] == bed["zeg"][0][3]), "en zijn zin wordt gekeurd zoals elke andere")
	var b := await open("klein", {"plek": "molen_deken", "vlaggen": ["begin_klaar", "zon_gezien"]})
	await speel_uit(b)
	gelijk(uit.size(), 1, "hij komt uit")
	waar(not b.wereld.dier("mol").visible if is_instance_valid(b) and b.wereld.dier("mol") != null else true, "en dan is hij weg")
	ruim_op()

## Waar een slaper ook staat: de andere staat een dierbreedte verder, en wie kijkt staat er niet voor.
func test_ze_staan_vrij() -> void:
	for id: String in spelen("slapers"):
		if not id.begins_with("kring_"): continue
		var i: Dictionary = spelen()[id]["in"]
		for q: Array in Regels.toestanden(i):
			if Regels.klaar(i, q): continue
			var b := await open(id, {"stand": {"waar": q}, "vlaggen": ["begin_klaar"], "lot": {"tweede": id.get_slice("_", 1), "loop": id.get_slice("_", 2), "droom": "bol", "vos": "kristalgang"}})
			var a: Vector2 = b._s[0].voet()
			var c: Vector2 = b._s[1].voet()
			if not b._s[0].bed and not b._s[1].bed: waar(((a - c) * Vector2(1.0, 1.1)).length() >= 42.0, "%s %s: ze staan op elkaar (%s en %s)" % [id, q, a, c])
			for wie: String in ["speler", "maatje"]:
				var p: Vector2 = b.wereld.dier(wie).voet()
				for s: Variant in b._s: if not s.bed: waar(absf(p.x - s.voet().x) >= 26.0 or p.y <= s.voet().y or p.y - s.voet().y >= 34.0, "%s %s: %s staat voor %s" % [id, q, wie, s.figuur])
			ruim_op()

## Een groot moment: geen tas, geen knoppen, geen pijlen. En daarna is alles terug.
func test_bios() -> void:
	await open("droom_bol", {"in": LEEG})
	h.blad().terug()
	await beelden(6)
	var v := Verhaal.nu
	waar(v.paneel.visible, "eerst is de tas er")
	await v.doe([["doek", "bios"]])
	await beelden(2)
	waar(not v.paneel.visible, "dan is hij weg")
	await v.doe([["toon", "lantaarn", [{"dichtbij": 2}]]])
	gelijk(v._wereld()._zoom.z, 2.0, "de camera komt erbij")
	await v.doe([["doek", "tas"]])
	await beelden(2)
	waar(v.paneel.visible, "en weer terug")
	gelijk(v._wereld()._zoom.z, 1.0, "en de camera ook")
	for g: String in ["kijken", "rijm", "slot", "wekken"]: waar(bool(gegevens()["gesprekken"][g].get("bios", false)), "%s is een groot moment" % g)
	ruim_op()

## Het zonlicht: na het laatste woord staat de zon er echt, en het blad blijft zo lang liggen.
func test_de_zon_blijft_staan() -> void:
	var d: Dictionary = gegevens()["leesdingen"]["kom_binnen"]
	var ms := 0.0
	for g: Array in d["per_regel"][0]: if g[0] == "toon": for s: Dictionary in g[2]: ms += float(s.get("ms", 0))
	waar(ms - 600.0 <= float(d["blijft"]) + 700.0 and float(d["blijft"]) >= 2000.0, "het blad blijft (%s ms) tot de zon er is (%s ms)" % [d["blijft"], ms])

## Slapen is een nacht met een maan, wakker zijn is donker met drie lichtjes; en je komt van het een in het ander zonder dat het doek open gaat.
func test_doek_donker() -> void:
	await open("droom_bol", {"in": LEEG})
	h.blad().terug()
	await beelden(6)
	var v := Verhaal.nu
	await v.doe([["doek", "nacht"]])
	gelijk(v._doek.get_meta("hoe"), "nacht", "eerst slapen")
	await v.doe([["doek", "donker"]])
	gelijk([v._doek.get_meta("hoe"), v._doek.get_meta("wakker"), v._doek.color.a], ["donker", 1.0, 1.0], "dan wakker, en nog steeds dicht")
	gelijk(v._lichtjes(v._doek).size(), 3, "drie lichtjes")
	await v.doe([["doek", "nacht"]])
	gelijk([v._doek.get_meta("hoe"), v._doek.get_meta("wakker")], ["nacht", 0.0], "en weer in slaap")
	await v.doe([["doek", "open"]])
	waar(v._doek == null, "en open")
	v._doek = v._vlak(Color("2b2547"))                      # zo laat een speelvorm het achter die in het donker eindigt (de slee): zonder te zeggen hoe
	await v.doe([["doek", "nacht"], ["doek", "open"]])
	waar(v._doek == null, "ook dat doek gaat gewoon open")
	gelijk(gegevens()["wereld"]["start"].get("doek"), "nacht", "dit verhaal begint met een dicht doek: waar je bent zie je pas bij de derde keer")
	ruim_op()

## Na de tik in de hap staat het kleintje weer op de grond voor iemand er iets over zegt.
func test_het_kleintje_landt() -> void:
	var b := await open("klein", {"plek": "molen_deken", "vlaggen": ["begin_klaar", "zon_gezien"], "in": LEEG})
	var s: Variant = b._s[0]
	await s.tik_tegen("slaapsteen")
	waar(s.n.lijf().position != Vector2.ZERO or Hoofd.rust, "hij leunt met zijn helm in de hap")
	await s.overeind()
	gelijk(s.n.lijf().position, Vector2.ZERO, "en staat daarna op zijn poten")
	waar(s.n.lijf().z_as_relative, "in zijn eigen laag")
	ruim_op()

## In het stuk duikt het maatje van schrik in de tas: weg terwijl hij dat zegt, en er weer als het stuk uit is. En niemand heeft een wolkje dat zegt: tik mij.
func test_het_maatje_duikt() -> void:
	for id: String in ["stuk_leeuw", "stuk_olifant", "stuk_tjilp"]:
		var bij: Dictionary = spelen()[id]["in"]["akten"][1]["bij"]
		for k: String in bij: waar(bool(bij[k].get("duikt", false)) and bij[k]["zeg"][-1][1] == "komma", "%s %s: de laatste zin is van wie duikt" % [id, k])
	var b := await open("stuk_leeuw", {"plek": "ruine_toneel", "vlaggen": ["begin_klaar", "zon_op", "wakker_gezien", "koning_gekozen", "rol_leeuw"], "in": LEEG})
	var m: Node2D = b.wereld.dier("maatje")
	await b._duik(true)
	waar(not m.visible, "hij zit in de tas")
	await b._duik(false)
	waar(m.visible and m.lijf().position == Vector2.ZERO, "en is er weer")
	b.wereld._zet_wolkjes()
	for n: Node2D in b.wereld.dieren().values(): waar(n.get("_wolk") == null or not n.get("_wolk").visible, "%s: geen wolkje tijdens het stuk" % n.name)
	ruim_op()
