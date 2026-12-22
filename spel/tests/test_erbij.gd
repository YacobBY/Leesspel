# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat er in een latere aflevering op een plek bij staat: erbij, weg, en weer zoals het was. En wat de regie ermee doet.

const B := {"plek": "markt", "speler": "hond@speler", "maatje": "muis@komma"}
const STUK := {"weg": ["feestbord"], "staan": {"gast2": [60, 120, 0]}, "blok": [[96, 86, 108, 98]],
	"dingen": [{"id": "taart", "atlas": "gemeen", "beeld": ["taart"], "x": 102, "z": 92}],
	"grapjes": [{"id": "taart", "ding": "taart", "zin": "Dag taart.", "doet": [{"hop": 3}]}],
	"uitgangen": [{"id": "gat", "naar": "grot", "vlak": [120, 300, 40, 40], "loop": [100, 130], "richting": "voor"}]}

func _klaar() -> void:
	Platen.leg_erbij()
	ruim_op()

func test_erbij_en_weer_weg() -> void:
	var h := await hoofd()
	Platen.leg_erbij("markt", STUK)
	await h.ga("wereld", B)
	var w := h.scherm
	waar(w._dingen.has("taart") and w._dingen["taart"]["s"].texture != null, "de taart staat er, uit een ander vel")
	waar(not w._dingen.has("feestbord"), "het bord is weg")
	waar(w.vlakken().has("ding:taart") and w.vlakken().has("uitgang:gat"), "te tikken, en een uitgang erbij")
	waar(not w._vloer.vrij(Vector2(102, 92)), "er staat iets")
	for p: Vector2 in w._vloer.route(Vector2(101, 70), Vector2(101, 112)): waar(w._vloer.vrij(p), "je loopt eromheen")
	gelijk(w._staplek("gast2"), [60, 120, 0], "staplek")
	Platen.leg_erbij()
	await h.ga("wereld", B)
	waar(not h.scherm._dingen.has("taart") and h.scherm._dingen.has("feestbord") and h.scherm._vloer.vrij(Vector2(102, 92)), "alles weer zoals het was")
	_klaar()

func test_twee_met_een_naam_en_een_eigen_blok() -> void:
	var h := await hoofd()
	var w: Scherm = load("res://schermen/wereld/wereld.tscn").instantiate()
	var p := {"dingen": [{"id": "a", "plaat": "oud", "beeld": ["oud"], "x": 1, "z": 1, "y": 0}, {"id": "a", "plaat": "nieuw", "beeld": ["nieuw"], "x": 1, "z": 1, "y": 0, "als": "x", "blok": [1, 2, 3, 4]}, {"id": "b", "beeld": ["b"], "x": 1, "z": 1, "van": 100}],
		"grapjes": [{"id": "b", "ding": "b", "doet": []}, {"id": "raam", "vlak": [0, 0, 9, 9], "doet": []}]}
	var uit: Dictionary = w._wat_er_is(p)
	gelijk(uit["dingen"].map(func(d: Dictionary) -> String: return d["plaat"]), ["nieuw"], "die met een als die klopt gaat voor; van 100 is er nog niet")
	gelijk(uit["blok"], [[1, 2, 3, 4]], "zijn eigen blok")
	gelijk(uit["grapjes"].map(func(d: Dictionary) -> String: return d["id"]), ["raam"], "een grapje zonder zijn ding is er niet")
	waar(is_same(w._wat_er_is(Platen.plek("vijver")), Platen.plek("vijver")), "een gewone plek blijft dezelfde")
	w.free()
	_klaar()

func test_toon_en_een_beeld_dat_leeg_is() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"toestanden": {"kar": {"beeld": "", "lus": false}}}))
	var w := h.scherm
	waar(not w._dingen["kar"]["s"].visible and w._vlak_ding("kar") == Rect2(), "leeg beeld: hij is er niet")
	await w.toon("markt/kar", [{"schuif": [12, 0]}, {"geluid": "plof"}])
	waar(w._dingen["kar"]["s"].visible, "tevoorschijn")
	gelijk(w._dingen["kar"]["schuif"], Vector2(12, 0), "en hij blijft staan waar hij heen schoof")
	await w.toon("kar", [{"terug": true}])
	gelijk(w._dingen["kar"]["schuif"], Vector2.ZERO, "terug")
	await w.toon("kar", [{"weg": true}])
	waar(not w._dingen["kar"]["s"].visible and w._dingen["kar"]["weg"], "weg is weg")
	w._schilder()
	waar(not w._dingen["kar"]["s"].visible, "ook als het avond wordt")
	Platen.leg_erbij("markt", {"dingen": [{"id": "taart", "atlas": "gemeen", "beeld": ["taart"], "x": 102, "z": 92, "blok": [96, 86, 108, 98]}]})
	await h.ga("wereld", B.merged({"toestanden": {"taart": {"beeld": "", "lus": false}}}))
	w = h.scherm
	waar(w._vloer.vrij(Vector2(102, 92)), "wat er niet is staat niet in de weg")
	w.zet_beeld("taart", "taart")
	waar(not w._vloer.vrij(Vector2(102, 92)), "en als het komt wel")
	await w.toon("bestaat_niet", [{"hop": 3}])
	w.zet_beeld("kar", w._dingen["kar"]["g"]["plaat"])
	waar(w._dingen["kar"]["s"].visible, "en met een gewoon beeld is hij er weer")
	w.zet_beeld("haan", "haan")
	gelijk(w._dingen["haan"]["lus"], ["haan#0"], "een naam zonder nummer is het eerste beeldje")
	_klaar()

func test_een_andere_zin_bij_een_grapje() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"zinnen": {"put": {"zin": "Is dit de zee?"}}}))
	var zei := []
	h.scherm._over.child_entered_tree.connect(func(b: Node) -> void: if b is Ballon: zei.append(b.tekst()))
	h.scherm._grapje(h.scherm._grapje_van("put"))
	await beelden(2)
	gelijk(zei, ["Is dit de zee?"], "de put zegt nu iets anders")
	_klaar()

func test_gesprekje() -> void:
	var h := await hoofd()
	var d := [{"id": "dons", "plaat": "gans@dons", "staplek": "gast"}, {"id": "flap", "plaat": "hond@postbode", "x": 60, "z": 120}]
	await h.ga("wereld", B.merged({"dieren": d, "gesprekje": {"id": "stok", "wie": ["dons", "flap"]}}))
	var w := h.scherm
	waar(w.vlakken().has("praatje:stok"), "er hangt een wolkje")
	var kreeg := []
	w.gesprekje_getikt.connect(func(id: String) -> void: kreeg.append(id))
	w.tik(w.vlakken()["praatje:stok"].get_center())
	gelijk(kreeg, ["stok"], "een tik erop")
	w.zet_gesprekje({})
	await beelden()
	waar(not w.vlakken().has("praatje:stok"), "gehoord, dus weg")
	w.zet_gesprekje({"id": "x", "wie": ["dons", "roest"]})
	waar(not w.vlakken().has("praatje:x"), "is een van de twee er niet, dan hangt er niets")
	_klaar()

func test_wat_je_net_koos_staat_er_bij_het_volgende_bezoek() -> void:
	var h := await hoofd()
	Platen.leg_erbij("markt", {"dingen": [{"id": "dier", "atlas": "gemeen", "beeld": ["staart/blad_{kleur#}"], "x": 102, "z": 92}]})
	for k: String in ["goud", "roze"]:
		Dal.dwing = {"kleur": k}
		await h.ga("wereld", B)
		gelijk(h.scherm._dingen["dier"]["naam"], "staart/blad_" + k, "zonder opnieuw neerleggen")
	Dal.dwing = {}
	_klaar()

func test_een_beeld_uit_een_later_vel_bij_het_binnenkomen() -> void:
	var h := await hoofd()
	Platen.leg_erbij("markt", {"dingen": [{"id": "hoed", "atlas": "gemeen", "beeld": ["koek"], "x": 102, "z": 92}]})
	await h.ga("wereld", B.merged({"toestanden": {"kar": {"beeld": "taart", "lus": false}}}))
	gelijk(h.scherm._dingen["kar"]["naam"], "taart", "ook een ding van de plek zelf kent dat vel meteen")
	_klaar()

func test_in_bed() -> void:
	var h := await hoofd()
	Platen.leg_erbij("wagon", {"staan": {"bed": [43, 58, 0, 15, 14]}})
	await h.ga("wereld", {"plek": "wagon", "staplek": "bed", "speler": "hond@speler", "maatje": "muis@komma", "dieren": [{"id": "soes", "plaat": "poes@dommel", "x": 92, "z": 80, "houding": "lig"}]})
	var n: Node2D = h.scherm.dier("speler")
	gelijk([n.hoogte, n.houding, n.voet()], [15.0, "zit", Platen.op_plek(h.scherm.plek, 43, 58, 15)], "je zit rechtop in bed")
	waar(n.z_index > h.scherm._dingen["bed"]["s"].z_index, "op het bed, niet erachter")
	gelijk(h.scherm.dier("soes").houding, "lig", "en Soes ligt op de mat")
	await h.scherm.loop("speler", "speler")
	gelijk([n.hoogte, n.houding, h.scherm._vloer.vrij(n.voxel)], [0.0, "", true], "en stapt eruit")
	Hoofd.rust = false
	Engine.time_scale = 15.0
	await h.ga("wereld", {"plek": "wagon", "staplek": "bed", "speler": "hond@speler", "maatje": "muis@komma"})
	n = h.scherm.dier("speler")
	waar(n.houding in ["slaapt", "zit"], "slapend, of net wakker")
	await h.scherm.loop("speler", "speler")
	gelijk([n.hoogte, n.lijf().position], [0.0, Vector2.ZERO], "met een sprongetje")
	Engine.time_scale = 1.0
	await beelden()
	_klaar()

func test_van_tot_en_een_staplek_van_later() -> void:
	var a := Aflevering.new()
	var bij := {"markt": {"weg": ["duif", {"id": "kraam", "van": 4}], "staan": {"vuur": [1, 2, 3], "later": {"op": [4, 5, 0], "van": 4}},
		"dingen": [{"id": "dier", "beeld": ["x"], "x": 1, "z": 1, "van": 3, "tot": 4}]}}
	a.gegevens = {"formaat": 2, "wereld": {"erbij": bij}}
	var was := Staat.verhaal
	for q: Array in [["aflevering2", ["duif"], ["vuur"], 0], ["aflevering4", ["duif", "kraam"], ["vuur", "later"], 1], ["aflevering5", ["duif", "kraam"], ["vuur", "later"], 0]]:
		Staat.verhaal = {"aflevering": q[0]}
		var stuk: Dictionary = a.erbij()["markt"][-1]
		gelijk([stuk["weg"], stuk["staan"].keys(), stuk["dingen"].size()], q.slice(1), q[0])
	Staat.verhaal = was

func test_een_verstopplek_die_weg_is_en_een_vaste() -> void:
	var a := Aflevering.new()
	a.gegevens = {"formaat": 2, "liggen": [{"voorwerp": "vos", "plek": "vijver", "bij": {"vijver": "bij_riet"}}], "voorwerpen": {"vos": {}}, "verzamel": [{"id": "lint_vijver", "plek": "vijver"}]}
	var was := Staat.verhaal
	Platen.leg_erbij("vijver", {"weg": ["steigereind"]})
	waar(not Platen.plek("vijver")["verstop"].any(func(v: Dictionary) -> bool: return v["id"] == "steigereind"), "daar staat nu iets")
	for zaad in 20:
		Staat.verhaal = {"aflevering": "aflevering4", "zaad": zaad}
		var uit := {}
		for v: Dictionary in a.voorwerpen("vijver"): uit[v["id"]] = v["verstop"]
		gelijk(uit["vos"], "bij_riet", "onder de vuurvlieg")
		waar(not uit["lint_vijver"] in ["bij_riet", "steigereind", ""], "het lintje ligt ergens anders")
	Staat.verhaal = was
	Platen.leg_erbij()

func test_geen_regel_die_klopt_is_weer_gewoon() -> void:
	var h := await hoofd()
	await h.ga("wereld", {"plek": "markt", "van": "", "toestanden": {"kar": {"beeld": "", "lus": false}, "drup": {"beeld": "", "lus": false}}, "dieren": [], "voorwerpen": []})
	var w: Scherm = h.scherm
	waar(not w._dingen["kar"]["s"].visible, "de kar is er niet")
	w.zet_gewoon("kar")
	w.zet_gewoon("drup")
	waar(w._dingen["kar"]["s"].visible and w._dingen["kar"]["naam"] == "kar#0", "en nu weer wel")
	waar(w._dingen["drup"]["lus"].size() > 1, "de druppels lopen weer rond")
	_klaar()
