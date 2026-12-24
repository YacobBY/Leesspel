# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Jaargetijde, weer, licht en kleur van een plek: wat de wereld ervan laat zien, en dat aflevering 1 er niets van merkt.

const B := {"plek": "vijver", "speler": "hond@speler", "maatje": "muis@komma"}

static func _t(jaar := "", licht := "dag", kleur := "", weer := "") -> Dictionary:
	return {"jaar": jaar, "licht": licht, "kleur": kleur, "weer": weer, "wind": "ja"}

## Een masker dat nergens op schijf hoeft te staan.
func _masker(vel: String) -> void:
	var img := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	Platen._texturen["res://jaargetijden/blad/vijver/%s.png" % vel] = ImageTexture.create_from_image(img)

func _klaar() -> void:
	Platen.zet_jaar("")
	Platen.leg_erbij()
	ruim_op()

func test_zonder_tijd_is_alles_zoals_het_was() -> void:
	var h := await hoofd()
	await h.ga("wereld", B)
	var w := h.scherm
	waar(w._achter.material == null and w._voor.material == null, "overdag geen materiaal")
	gelijk(Platen.jaar, "", "het is zomer")
	waar(w._dingen.values().all(func(d: Dictionary) -> bool: return d["s"].material == null), "dingen ook niet")
	waar(w._toneel.get_node_or_null("sterren") == null, "en geen sterren")
	_klaar()

func test_jaar_licht_en_terug() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"tijd": _t("winter", "avond", "", "sneeuw")}))
	var w := h.scherm
	waar("/winter/" in w._achter.texture.resource_path, "de winterplaat")
	waar(w.avond, "avond")
	gelijk(w.stand()["tijd"], {"jaar": "winter", "licht": "avond", "kleur": "", "weer": "sneeuw"}, "stand")
	gelijk(w._leven.stand()["jaargetijde"], "winter", "het leven weet het")
	gelijk(w._leven.weer.soort, "sneeuw", "en het sneeuwt")
	waar(not w._dingen.has("kikker") or w._dingen["kikker"]["weg"], "geen kikker op het ijs")
	w.zet_tijd(_t(), "zacht")
	waar(not "/winter/" in w._achter.texture.resource_path and not w.avond, "midden op de plek weer zomer")
	waar(w._dingen.has("kikker") and w._dingen["kikker"]["s"].visible, "de kikker is er weer")
	waar(w.vlakken().has("ding:kikker") or Platen.plek("vijver")["grapjes"].all(func(g: Dictionary) -> bool: return g["id"] != "kikker"), "en te tikken")
	w.zet_tijd(_t("winter"), "")
	waar(not w._dingen["kikker"]["s"].visible, "en weer weg, niet dood")
	_klaar()

func test_een_jaar_dat_er_niet_is_wordt_zomer() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"tijd": _t("binnensneeuw")}))
	waar(h.scherm._achter.texture != null and not "jaargetijden" in h.scherm._achter.texture.resource_path, "gewoon de zomer")
	_klaar()

func test_kleur_van_het_blad() -> void:
	var h := await hoofd()
	_masker("achter")
	await h.ga("wereld", B.merged({"tijd": _t("herfst", "dag", "roze")}))
	_masker("achter")                                    # zet_jaar vergat het
	_masker("dingen")
	var w := h.scherm
	w._schilder()
	waar(w._achter.material != null and w._achter.material.get_shader_parameter("verft"), "de achtergrond kleurt")
	waar(w._dingen.values().any(func(d: Dictionary) -> bool: return d["s"].material != null), "en de dingen")
	gelijk(w._achter.material.get_shader_parameter("rij")[0], Vector3(Color("ffe9ec").r, Color("ffe9ec").g, Color("ffe9ec").b), "roze")
	w.zet_tijd(_t("herfst", "avond", "roze"))
	waar(w._achter.material != null and w._achter.material.get_shader_parameter("gebakken"), "de avondplaat ook, met het licht dat er al in zit")
	w.zet_tijd(_t("", "dag", "roze"))
	waar(w._achter.material == null, "in de zomer is er geen blad om te verven")
	_klaar()

func test_de_maskers_gaan_mee_weg_met_hun_plek() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"tijd": _t("herfst", "dag", "roze")}))
	_masker("achter")
	await h.ga("wereld", B.merged({"plek": "markt", "tijd": _t("herfst", "dag", "roze")}, true))
	await beelden(2)
	var blijft := Platen._texturen.keys().filter(func(k: String) -> bool: return k.contains("/vijver/"))
	gelijk(blijft, [], "van de vorige plek blijft niets in het geheugen")
	_klaar()

func test_golf_en_vloeien_lopen_af() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"tijd": _t("herfst", "dag", "dof")}))
	_masker("achter")
	var w := h.scherm
	var n: int = w._toneel.get_child_count()
	Hoofd.rust = false
	Engine.time_scale = 20.0
	w.zet_tijd(_t("herfst", "dag", "goud"), "golf")
	gelijk(w._kleur_was, "dof", "rechts van de golf is het nog dof")
	waar(w._achter.material.get_shader_parameter("golf") == null or w._achter.material.get_shader_parameter("golf") < 300.0, "de golf loopt")
	await _wacht(func() -> bool: return w._kleur_was == "")
	gelijk(w._kleur_was, "", "en is er dan")
	w.zet_tijd(_t("winter", "avond"), "zacht")
	waar(w._toneel.get_child_count() > n + 5, "het oude beeld ligt er nog overheen")
	waar(w._materiaal_dier.get_shader_parameter("sterk") < 0.5, "de dieren worden zacht donker")
	await _wacht(func() -> bool: return w._materiaal_dier.get_shader_parameter("sterk") >= 1.0 and w._toneel.get_child_count() < n + 8)
	waar(w._toneel.get_child_count() < n + 8, "en is daarna weg")
	w.zet_tijd(_t("winter", "dag"), "zacht")
	await _wacht(func() -> bool: return w.dier("speler").lijf().material == null)
	waar(w.dier("speler").lijf().material == null, "weer gewoon dag")
	Engine.time_scale = 1.0
	_klaar()

func _wacht(tot: Callable) -> void:
	for i in 600:
		await beelden()
		if tot.call(): return

func test_nacht_met_lampje_en_sterren() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"tijd": _t("winter", "nacht"), "dieren": [{"id": "pinguin", "plaat": "pinguin", "staplek": "gast"}]}))
	var w := h.scherm
	waar(w._achter.material != null, "de avondplaat wordt donkerder")
	await beelden(2)
	gelijk(w._materiaal_dier.get_shader_parameter("lampen"), 2, "je eigen dier heeft een lampje, en het maatje een kleintje")
	w.zet_lampje("pinguin")
	await beelden(2)
	gelijk(w._materiaal_dier.get_shader_parameter("lampen"), 3, "en nu de slaper ook")
	waar(w._toneel.get_node_or_null("sterren") != null, "er staan sterren")
	await h.ga("wereld", B.merged({"plek": "grot", "tijd": _t("winter", "nacht")}, true))
	waar(h.scherm._toneel.get_node_or_null("sterren") == null, "in de grot niet")
	_klaar()

func test_het_sterrenbeeld_past_in_de_lucht() -> void:
	var g: Dictionary = Platen._json("res://beeld/leven_grond.json")
	for id: String in Sterrenbeeld.WAAR:
		var s := Sterrenbeeld.new()
		s._lucht = g["plekken"][id]["lucht"]
		waar(s._past(Vector2(Sterrenbeeld.WAAR[id][0], Sterrenbeeld.WAAR[id][1])) >= Sterrenbeeld.GENOEG, "%s: genoeg lucht (%.2f)" % [id, s._past(Vector2(Sterrenbeeld.WAAR[id][0], Sterrenbeeld.WAAR[id][1]))])
		s.free()
	for naam: String in Dal.lijst()["waarden"]["ster"]["uit"]: waar(Sterrenbeeld.BEELD.has(naam), "sterrenbeeld %s is getekend" % naam)
	for naam: String in Sterrenbeeld.BEELD: for p: Array in Sterrenbeeld.BEELD[naam]["stippen"]: waar(Rect2i(Vector2i.ZERO, Sterrenbeeld.MAAT).has_point(Vector2i(p[0] + 1, p[1] + 1)), naam)

func test_je_sterrenbeeld_in_de_lucht_en_in_een_raam() -> void:
	var h := await hoofd()
	Dal.dwing = {"ster": "pan"}
	Platen.leg_erbij("vijver", {"dingen": [{"id": "raam", "atlas": "gemeen", "beeld": ["taart"], "x": 90, "z": 90, "ster": [-8, -20]}]})
	await h.ga("wereld", B.merged({"tijd": _t("winter", "avond")}))
	waar(h.scherm._toneel.get_node_or_null("sterren") != null, "aan de lucht")
	waar(h.scherm._dingen["raam"]["s"].get_node_or_null("ster") != null, "en in het raam")
	h.scherm.zet_tijd(_t("winter", "dag"))
	waar(h.scherm._toneel.get_node_or_null("sterren") == null and h.scherm._dingen["raam"]["s"].get_node_or_null("ster") == null, "overdag niet")
	Dal.dwing = {}
	_klaar()

func test_op_een_lage_tablet_hangt_het_sterrenbeeld_lager() -> void:
	var h := await hoofd()
	Dal.dwing = {"ster": "sok"}
	await h.ga("wereld", {"plek": "beek", "speler": "hond@speler", "maatje": "", "tijd": _t("zomer", "avond")})
	var w: Scherm = h.scherm
	var s := w._toneel.get_node("sterren") as Sterrenbeeld
	var hoort: Vector2 = s._hoort
	w.zet_vrij(w.HOOG * w._f + 4.0)
	gelijk(s.get_node("beeld").position, hoort, "het hele toneel in beeld: op zijn plaats")
	w.zet_vrij((w.HOOG - 40.0) * w._f)
	gelijk(s.get_node("beeld").position, hoort + Vector2(0.0, 40.0), "veertig eraf: veertig lager")
	s.helder(true)
	gelijk(s.get_node("beeld").position, hoort, "op een foto hangt het op zijn plaats")
	s.helder(false)
	gelijk(s.get_node("beeld").position, hoort + Vector2(0.0, 40.0), "en daarna weer lager")
	w.zet_vrij((w.HOOG - 90.0) * w._f)
	gelijk(s.get_node("beeld").position, hoort, "past het daar niet, dan blijft het waar het hoort")
	Dal.dwing = {}
	_klaar()

func test_elk_weer_kan() -> void:
	var h := await hoofd()
	for s: String in Weer.SOORTEN:
		await h.ga("wereld", B.merged({"tijd": _t("winter", "dag", "", s)}))
		Hoofd.rust = false
		h.scherm._leven.weer.meteen()
		await beelden(3)
		Hoofd.rust = true
	await h.ga("wereld", {"plek": "bakkerij", "speler": "hond@speler", "maatje": "", "tijd": _t("binnensneeuw", "dag", "", "sneeuw")})
	waar(not h.scherm._leven.weer._lagen.is_empty(), "het sneeuwt binnen, als het verhaal dat wil")
	await h.ga("wereld", {"plek": "bakkerij", "speler": "hond@speler", "maatje": "", "tijd": _t("winter", "dag", "", "sneeuw")})
	waar(h.scherm._leven.weer._lagen.is_empty(), "en anders niet")
	_klaar()

## Het wolkendek ligt precies waar hemel is: ook onder een slinger met lampjes door, en nooit over een dak.
func test_het_wolkendek_volgt_de_hemel() -> void:
	var g: Dictionary = Platen._json("res://beeld/dal_dek.json")["plekken"]
	for id: String in ["wagon", "station", "markt", "molen", "ruine", "sneeuwtop", "haven", "kermis", "moestuin", "openplek", "boomhut", "vuurtoren"]:
		waar(g.has(id), "%s heeft een masker (bak.sh dek)" % id)
		for j: String in ["herfst", "winter", "lente"]:
			var t := Weer.dek(id, j, false, int(Platen.plek(id)["maat"][0]))
			waar(t != null and t.get_height() < 200, "%s in de %s" % [id, j])
	waar(Weer.dek("bakkerij", "winter", false, 270) == null, "binnen is er geen")
	var img := Weer.dek("ruine", "herfst", false, 270).get_image()
	var onder_de_wolk := 0
	for x in 270: if img.get_pixel(x, 20).a > 0.0: onder_de_wolk += 1
	waar(onder_de_wolk > 150, "ook achter de sliert wolken: %d van de 270" % onder_de_wolk)
	waar(Weer.dek("markt", "herfst", true, 270).get_image().get_pixel(134, 4).r < 0.5, "'s avonds is het donker")

func test_een_stoet_komt_voorbij() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"plek": "markt"}, true))
	Hoofd.rust = false
	var w := h.scherm
	var n: int = w._toneel.get_child_count()
	await w._stoet({"stoet": "hoopje", "aantal": 3, "ms": 60, "wegen": [[[100, 140], [120, 250], [150, 20]]]}, {})
	await beelden(2)
	Hoofd.rust = true
	gelijk(w._toneel.get_child_count(), n, "en daarna is alles weer weg")
	waar(w._pijlen.values().all(func(p: Node2D) -> bool: return p.visible), "de pijlen zijn er weer")
	_klaar()

func test_de_kaart_volgt_het_jaar() -> void:
	var h := await hoofd()
	var k: Scherm = h.leg_op("kaart", {"hier": "markt"})
	waar(not "jaargetijden" in k._beeld.resource_path, "in aflevering 1 de gewone")
	var a := Aflevering.new()
	a.gegevens = {"formaat": 2, "wereld": {"tijd": [{"plek": "bakkerij", "jaar": "binnensneeuw"}, {"jaar": "herfst", "kleur": "roze"}]}}
	k._kies_beeld(a, "")
	waar("/herfst/" in k._beeld.resource_path and k._blad != null, "herfst op de kaart, in de gekozen kleur")
	_klaar()

func test_poollicht() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"plek": "sneeuwtop", "tijd": _t("winter", "poollicht", "", "sneeuw")}, true))
	var w := h.scherm
	waar(w.avond and w._achter.texture == Platen.beeld("sneeuwtop", "avond"), "het is avond")
	var p: Node = w._toneel.get_node_or_null("poollicht")
	waar(p != null and p.size.x == 270.0, "en het danst over de hele lucht")
	w.zet_tijd(_t("winter", "dag"))
	gelijk(p._wil, 0.0, "overdag gaat het weg")
	await h.ga("wereld", B.merged({"plek": "grot", "tijd": _t("winter", "poollicht")}, true))
	waar(h.scherm._toneel.get_node_or_null("poollicht") == null, "in de grot is geen lucht")
	_klaar()

func test_de_zon_komt_op_een_trede_per_regel() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"tijd": _t("winter", "nacht")}))
	var w := h.scherm
	var donker: Vector3 = w._materiaal.get_shader_parameter("dieper")
	w.zet_licht("gloed_1")
	await beelden(2)
	gelijk([w.licht, w.donkerte(), w.gloed], ["gloed_1", "nacht", 0.25], "nog nacht, met een beetje licht")
	var een: Vector3 = w._materiaal.get_shader_parameter("dieper")
	w.zet_licht("gloed_4")
	await beelden(2)
	var vier: Vector3 = w._materiaal.get_shader_parameter("dieper")
	waar(donker.x < een.x and een.x < vier.x and vier.x < 1.0, "elke trede lichter: %s %s %s" % [donker, een, vier])
	waar(w._toneel.get_node("sterren").modulate.a < 0.3, "de sterren verbleken")
	w.zet_tijd(_t("winter", "dag"))
	await beelden(2)
	gelijk([w.gloed, w._materiaal], [0.0, null], "en dan is het dag")
	_klaar()

func test_wat_je_hoort_past_bij_het_jaar() -> void:
	var h := await hoofd()
	var hoor := func(plek: String, t: Dictionary) -> Array:
		await h.ga("wereld", {"plek": plek, "speler": "hond@speler", "maatje": "", "tijd": t})
		Hoofd.rust = false                                   # het weer meldt zich pas als er een beeld voorbij is
		await beelden(3)
		var tot := Time.get_ticks_msec() + 4000              # regende het net nog in een vorige proef, dan is het eerst "na_regen"
		while t["weer"] != "" and not Geluid._weer in [t["weer"], "binnen" + t["weer"]] and Time.get_ticks_msec() < tot: await beelden(1)
		Hoofd.rust = true
		return [Geluid._bij_plek()[0], Geluid._bij_weer(Geluid._plek(plek)).get("los", [])]
	gelijk((await hoor.call("markt", _t("", "nacht")))[0], "nacht", "in de zomer krekels")
	gelijk((await hoor.call("markt", _t("winter", "avond", "", "sneeuw")))[0], "sneeuw", "op een sneeuwavond niet")
	var nacht: Array = await hoor.call("markt", _t("winter", "nacht"))
	waar(nacht[0] == "sneeuw" and "uil" in nacht[1] and not "vogel" in nacht[1], "een winternacht: een uil, geen dagvogels: %s" % [nacht])
	gelijk((await hoor.call("bakkerij", _t("binnensneeuw", "dag", "", "sneeuw")))[0], "binnensneeuw", "sneeuw binnen")
	gelijk((await hoor.call("markt", _t("lente", "avond", "", "regen")))[0], "regen", "regen gaat voor de avond")
	waar("brief_land" in (await hoor.call("markt", _t("lente", "dag", "", "post")))[1], "er landt een brief")
	_klaar()

func test_een_plas_van_het_verhaal_droogt_niet_op() -> void:
	var h := await hoofd()
	Platen.leg_erbij("markt", {"dingen": [{"id": "plas", "atlas": "leven", "plaat": "plas#0", "beeld": ["plas#0"], "x": 111, "z": 107, "y": 0, "d": 0, "ver": true}]})
	await h.ga("wereld", B.merged({"plek": "markt", "tijd": _t("lente", "dag")}, true))
	var l: Leven = h.scherm._leven
	waar(not l.weer.plas_bij(Platen.op_plek(h.scherm.plek, 111, 107)).is_empty(), "je springt er ook in als het droog is")
	h.scherm.zet_beeld("plas", "")
	waar(l.weer.plas_bij(Platen.op_plek(h.scherm.plek, 111, 107)).is_empty(), "tot hij weg is")
	_klaar()
