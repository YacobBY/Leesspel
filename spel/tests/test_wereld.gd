# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De wereld: lopen, tikken, grapjes, spullen, uitgangen. Op de vijver, en op een zelfgemaakte brede plek van 540 kunstpixels met
## een muur midden op de vloer.

const Dier := preload("res://schermen/wereld/dier.gd")
const Vloer := preload("res://schermen/wereld/vloer.gd")
const MET := {"plek": "vijver", "speler": "hond", "maatje": "muis"}

## Een brede plek die nergens op schijf staat: ze gaat rechtstreeks in de kas van Platen.
static func proefplek() -> Dictionary:
	var plek := {"id": "proefplek", "naam": "De proef", "gebied": "proef", "binnen": false, "maat": [540, 360], "oorsprong": [270, 60], "geluid": "",
		"vloer": [[20, 150], [150, 20], [280, 150], [150, 280]], "blok": [[140, 60, 150, 240]],
		"staan": {"speler": [60, 160, 0], "maatje": [80, 180, 0], "gast": [240, 140, 3]},
		"uitgangen": [{"id": "ver", "naar": "vijver", "vlak": [500, 150, 40, 80], "loop": [262, 142], "richting": "rechts"},
			{"id": "hier", "naar": "", "vlak": [0, 150, 40, 80], "loop": [40, 150], "richting": "links"}],
		"dingen": [{"id": "bal", "plaat": "bal", "x": 100, "z": 200, "y": 0, "d": 0, "beeld": ["bal"], "ms": 0, "lus": false},
			{"id": "vlag", "plaat": "vlag#slap", "x": 200, "z": 100, "y": 0, "d": 0, "beeld": ["vlag#slap"], "ms": 100, "lus": false}],
		"grapjes": [{"id": "bal", "ding": "bal", "doet": [{"hop": 10}, {"schuif": [30, 0], "ms": 200}, {"deeltjes": "stof"}, {"weg": true}]},
			{"id": "raam", "vlak": [100, 20, 40, 40], "doet": [{"wacht": 100}, {"deeltjes": "blad"}]}],
		"verstop": [{"id": "a", "x": 60, "z": 180, "y": 0, "achter": ""}, {"id": "b", "x": 230, "z": 150, "y": 0, "achter": ""}]}
	Platen._plekken["proefplek"] = plek
	var img := Image.create_empty(540, 360, false, Image.FORMAT_RGBA8)
	img.fill(Color("a8d490"))
	Platen._texturen["res://plekken/proefplek/achter.png"] = ImageTexture.create_from_image(img)
	Platen._texturen["res://plekken/proefplek/dingen.png"] = ImageTexture.create_from_image(img)
	var atlas := {}
	for n: String in ["bal", "vlag#slap", "vlag#wappert0", "vlag#wappert1"]: atlas[n] = {"x": 0, "y": 0, "b": 20, "h": 20, "dx": -10, "dy": -18}
	Platen._atlassen["res://plekken/proefplek/dingen"] = atlas
	return plek

func _lengte(van: Vector2, pad: PackedVector2Array) -> float:
	var som := 0.0
	for p in pad:
		som += van.distance_to(p)
		van = p
	return som

func _in(w: Scherm, id: String) -> Vector2:
	return w.vlakken()[id].get_center()

# ------------------------------------------------------------------ vloer

func test_vloer_is_die_van_keur() -> void:
	var p := Platen.plek("vijver")
	var v := Vloer.new(p)
	for naam: String in p["staan"]: waar(v.vrij(Vector2(p["staan"][naam][0], p["staan"][naam][1])), "staplek %s" % naam)
	waar(not v.vrij(Vector2(20, 50)), "in het water loop je niet")
	waar(not v.vrij(Vector2(75, 59)), "niet door de kei")
	waar(not v.vrij(Vector2(900, 900)), "ver weg")
	for u: Dictionary in p["uitgangen"]:
		var r := v.route(Vector2(104, 118), Vector2(u["loop"][0], u["loop"][1]))
		waar(not r.is_empty() and r[-1].distance_to(Vector2(u["loop"][0], u["loop"][1])) < 2.0, "naar %s: %s" % [u["id"], r])

func test_route_gaat_om_de_muur_heen() -> void:
	var v := Vloer.new(proefplek())
	var van := Vector2(60, 160)
	var r := v.route(van, Vector2(240, 140))
	waar(r[-1].distance_to(Vector2(240, 140)) < 1.0, "komt aan: %s" % r)
	waar(_lengte(van, r) > 200.0, "met een omweg")
	waar(r.size() < 8, "zonder kriebels: %d punten" % r.size())
	var vorig := van
	for p in r:                                            # nergens door de muur
		for i in 40: waar(v.vrij(vorig.lerp(p, i / 40.0)), "%s op de vloer" % vorig.lerp(p, i / 40.0))
		vorig = p

func test_route_om_een_ander_dier_en_naar_onbereikbaar() -> void:
	var v := Vloer.new(proefplek())
	var druk: Array[Rect2i] = [Rect2i(88, 158, 20, 20)]
	var r := v.route(Vector2(60, 168), Vector2(130, 168), druk)
	waar(r.size() > 1, "eromheen: %s" % r)
	var recht := v.route(Vector2(60, 168), Vector2(130, 168))
	gelijk(recht.size(), 1, "en daarna weer rechtuit")
	r = v.route(Vector2(60, 160), Vector2(-500, 2000))
	waar(not r.is_empty() and v.vrij(r[-1]), "zo dichtbij als het kan: %s" % r)
	gelijk(Vloer.new({}).route(Vector2.ZERO, Vector2.ONE).size(), 0, "geen vloer")

func test_kijkrichting() -> void:
	gelijk(Dier.richting(Vector2(10, 0)), 0, "naar rechts: van voren")
	gelijk(Dier.richting(Vector2(-10, 0)), 3, "naar links: van voren")
	gelijk(Dier.richting(Vector2(10, -9)), 1, "naar achter")
	gelijk(Dier.richting(Vector2(-10, -9)), 2, "naar achter links")
	gelijk(Dier.richting(Vector2(0, 9), 3), 3, "recht naar voren: blijf")

# ------------------------------------------------------------------ tikken

## Een plek met een nacht en een dag in dezelfde plaat (de molen van aflevering 4) heeft dingen die er nooit samen zijn: per stand een lijst met wat er dan niet is.
func _standen(id: String) -> Array:
	var d: Array = Platen.plek(id).get("dingen", [])
	var van := func(als: Variant) -> Array: return d.filter(func(x: Dictionary) -> bool: return str(x.get("als")) == str(als)).map(func(x: Dictionary) -> String: return x["id"])
	# wat er alleen voor en wat er alleen na een vlag is, staat er nooit samen: twee standen (de zon in 4, de trein van vier uur in 6)
	for vlag: String in ["zon_op", "dal_las"]:
		if d.any(func(x: Dictionary) -> bool: return x.get("als") is String and x["als"] == vlag): return [van.call(vlag), van.call(["niet", vlag])]
	return [[]]

func _elke_stand() -> Array:
	var uit := []
	for id: String in Platen.plekken(): for weg: Array in _standen(id): uit.append([id, weg])
	return uit

func _zet_stand(q: Array) -> void:
	Platen.leg_erbij()
	if not q[1].is_empty(): Platen.leg_erbij(q[0], {"weg": q[1]})

func test_alles_is_te_tikken_en_ruim_genoeg() -> void:
	var h := await hoofd()
	for q: Array in _elke_stand():
		var id: String = q[0]
		_zet_stand(q)
		var g := MET.duplicate()
		g["plek"] = id
		var w := await h.ga("wereld", g)                   # ook een half afgemaakte plek moet openen
		if Platen.plek(id)["vloer"].size() < 3: continue
		var v := w.vlakken()
		for k: String in v:
			if k.begins_with("dier:"): continue
			var kreeg: String = w.call("_wat", v[k].get_center())
			if kreeg != "dier:maatje": gelijk(kreeg, k, "%s: midden van %s" % [id, k])      # het maatje mag voor een grapje staan
			var r: Rect2 = v[k]
			var los := r.position.x > 1.0 and r.end.x < 359.0 and r.end.y < 479.0
			if los: waar(minf(r.size.x, r.size.y) >= 44.0, "%s: %s is te klein: %s" % [id, k, r.size])
	Platen.leg_erbij()
	ruim_op()

func test_tik_op_de_grond_en_een_uitgang() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", MET)
	var weg := []
	w.connect("uitgang", func(id: String) -> void: weg.append(id))
	var l: Node2D = w.call("dier", "speler")
	w.call("tik", Vector2(130, 340) )
	var p := Platen.van_plek(Platen.plek("vijver"), Vector2(130, 340) / (360.0 / 270.0))
	waar(l.voxel.distance_to(p) < 2.0, "loopt naar de tik: %s, %s" % [l.voxel, p])
	w.call("tik", _in(w, "uitgang:bos"))
	waar(l.voxel.distance_to(Vector2(82, 26)) < 2.0, "staat bij de uitgang: %s" % l.voxel)
	gelijk(weg, ["bos"], "en meldt hem")
	ruim_op()

func test_dier_en_maatje() -> void:
	var h := await hoofd()
	var g := MET.duplicate()
	g["dieren"] = [{"id": "bol", "plaat": "kangoeroe@bakker", "staplek": "gast", "wacht": true}]
	var w := await h.ga("wereld", g)
	var kreeg := []
	w.connect("dier_getikt", func(id: String) -> void: kreeg.append(id))
	w.call("tik", _in(w, "dier:bol"))
	var l: Node2D = w.call("dier", "speler")
	var b: Node2D = w.call("dier", "bol")
	waar(absf(l.voet().x - b.voet().x) > 40.0 and l.voet().distance_to(b.voet()) < 110.0, "staat ernaast: %s %s" % [l.voet(), b.voet()])
	gelijk(l.kijkt in [0, 1], b.voet().x > l.voet().x, "kijkt naar bol")
	gelijk(b.kijkt in [0, 1], b.voet().x < l.voet().x, "bol kijkt terug")
	w.call("tik", _in(w, "dier:maatje"))
	gelijk(kreeg, ["bol", "maatje"], "gemeld")
	w.call("haal_weg", "bol")
	waar(w.call("dier", "bol") == null and not w.vlakken().has("dier:bol"), "weg is weg")
	ruim_op()

func test_loop_naar_een_staplek() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", MET)
	var kreeg := []
	w.connect("aangekomen", func(naam: String) -> void: kreeg.append(naam))
	waar(await w.call("loop", "speler", "brug"), "aangekomen")
	waar(not await w.call("loop", "speler", "nergens"), "geen staplek")
	waar(not await w.call("loop", "niemand", "brug"), "geen dier")
	gelijk(kreeg, ["brug"], "een keer gemeld")
	gelijk(w.call("dier", "speler").kijkt, 3, "en de goede kant op")
	ruim_op()

func test_oppakken() -> void:
	var h := await hoofd()
	var g := MET.duplicate()
	g["voorwerpen"] = [{"id": "gieter", "verstop": "bank"}, {"id": "goud", "plaat": "sleutel_goud"}]
	var w := await h.ga("wereld", g)
	var kreeg := []
	w.connect("gepakt", func(id: String) -> void: kreeg.append(id))
	var p := _in(w, "voorwerp:gieter")
	w.call("tik", p)
	w.call("pak", "gieter")
	gelijk(kreeg, ["gieter"], "een keer")
	waar(Staat.in_tas("gieter") and not w.vlakken().has("voorwerp:gieter"), "in de tas")
	waar(w.vlakken().has("voorwerp:goud"), "de sleutel ligt er nog")
	ruim_op()

func test_zonder_dieren_kan_alles_ook() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "vijver", "speler": "", "maatje": "", "voorwerpen": [{"id": "gieter", "verstop": "bank"}],
		"dieren": [{"id": "vos", "plaat": "vos", "staplek": "gast"}]})
	var kreeg := []
	for s: String in ["getikt", "dier_getikt", "gepakt", "uitgang"]: w.connect(s, func(id: String) -> void: kreeg.append(id))
	for v: String in ["ding:eend", "dier:vos", "voorwerp:gieter", "uitgang:bos"]: w.call("tik", _in(w, v))
	w.call("tik", Vector2(180, 440))
	gelijk(kreeg, ["eend", "vos", "gieter", "bos"], "alles gemeld")
	ruim_op()

func test_grapje_zet_alles_terug() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": ""})
	var d: Dictionary = w.get("_dingen")["bal"]
	var waar_ := d["s"].position as Vector2
	var klaar := []
	w.connect("grapje_klaar", func(id: String) -> void: klaar.append(id))
	for keer in 3: w.call("tik", _in(w, "ding:bal"))
	gelijk(klaar.size(), 3, "drie keer gespeeld")
	waar(d["s"].visible and d["s"].position == waar_ and not d["bezig"], "staat er weer net zo bij")
	w.call("zet_beeld", "vlag", "vlag#wappert", true)
	gelijk(w.get("_dingen")["vlag"]["lus"], ["vlag#wappert0", "vlag#wappert1"], "de vlag wappert")
	ruim_op()

# ------------------------------------------------------------------ brede plek, wisselen, met echte tijd

func test_brede_plek_schuift_mee() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": "muis"})
	waar(not w.vlakken().has("uitgang:ver"), "rechts is nog niet te zien")
	waar(w.vlakken().has("schuif:rechts"), "maar er is meer")
	await w.call("loop", "speler", "gast")
	w.call("_kijk_camera", w.call("dier", "speler").voet().x)
	await beelden(3)
	waar(w.vlakken().has("uitgang:ver"), "meegeschoven")
	var r: Rect2 = w.call("_naar_scherm", w.call("dier", "speler").vlak())
	waar(r.position.x >= 0.0 and r.end.x <= 360.0, "de hond is in beeld: %s" % r)
	w.call("tik", _in(w, "schuif:links"))
	await beelden(3)
	waar(not w.vlakken().has("uitgang:ver"), "terug naar links")
	ruim_op()

func test_op_zijn_kant_en_op_een_tablet() -> void:
	proefplek()
	for maat: Vector2i in [Vector2i(780, 360), Vector2i(1280, 800), Vector2i(800, 1280), Vector2i(320, 640)]:
		var h := await hoofd(maat)
		for id: String in ["vijver", "proefplek"]:
			var w := await h.ga("wereld", {"plek": id})
			var raam: Control = w.get("_raam")
			waar(raam.size.y <= maat.y + 0.5 and raam.size.x <= maat.x + 0.5 and raam.size.y > maat.y * 0.45, "%s op %s: %s" % [id, maat, raam.size])
			waar(w.vlakken().size() > 4, "te tikken op %s" % maat)
		ruim_op()

func test_vanzelf_naar_de_volgende_plek() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "vos", "maatje": ""})
	await w.call("loop", "speler", "gast")
	w.call("_kijk_camera", 520.0)
	await beelden(2)
	w.call("tik", _in(w, "uitgang:ver"))
	await beelden(4)
	gelijk(h.scherm.stand()["plek"], "vijver", "op de vijver")
	gelijk(h.scherm.call("dier", "speler").soort, "vos", "met hetzelfde dier")
	ruim_op()

## Met overgangen en looptijd aan: wild tikken, en midden in alles een ander scherm.
func test_wild_tikken_en_snel_wisselen() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	var g := MET.duplicate()
	g["dieren"] = [{"id": "bol", "plaat": "kangoeroe@bakker", "staplek": "gast", "wacht": true}]
	g["voorwerpen"] = [{"id": "gieter", "verstop": "bank"}, {"id": "koek"}]
	var toeval := RandomNumberGenerator.new()
	toeval.seed = 3
	for ronde in 2:
		var w := await h.ga("wereld", g)
		w.connect("uitgang", func(_id: String) -> void: pass)
		for i in 40:
			var v := w.vlakken().values()
			var p: Vector2 = v[toeval.randi_range(0, v.size() - 1)].get_center() if i % 3 else Vector2(toeval.randf_range(0, 360), toeval.randf_range(0, 700))
			w.call("tik", p)
			if i % 4 == 0: w.call("tik", p)
			await beelden(toeval.randi_range(0, 3))
		waar(w.get("_opdracht") > 12, "de tikken kwamen aan")
		h.terug()
		await beelden(2)
		await h.ga("titel")
	await beelden(5)
	ruim_op()

func test_lopen_kost_tijd_en_komt_aan() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", MET)
	Hoofd.rust = false
	var l: Node2D = w.call("dier", "speler")
	var klok := Time.get_ticks_msec()
	var klaar := []
	var loop := func() -> void: klaar.append(await w.call("loop", "speler", "brug"))
	loop.call()
	waar(l.loopt(), "onderweg")
	while klaar.is_empty() and Time.get_ticks_msec() - klok < 6000: await beelden()
	gelijk(klaar, [true], "aangekomen")
	var ms := Time.get_ticks_msec() - klok
	waar(ms > 500 and ms < 3500, "vlot: %d ms" % ms)
	klaar.clear()
	loop = func() -> void: klaar.append(await w.call("loop", "speler", "steiger"))
	loop.call()
	await beelden(3)
	w.call("loop", "speler", "gast")
	gelijk(klaar, [false], "een nieuwe opdracht breekt de oude af")
	ruim_op()

func test_vinger_ingedrukt_en_slepen() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": ""})
	var kreeg := []
	w.connect("getikt", func(id: String) -> void: kreeg.append(id))
	var druk := func(p: Vector2, neer: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		w.call("_gui_input", e)
	var p := _in(w, "ding:bal")
	druk.call(p, true)
	gelijk(kreeg, [], "pas bij loslaten")
	druk.call(p, false)
	gelijk(kreeg, ["bal"], "en dan een keer")
	druk.call(p, true)
	var m := InputEventMouseMotion.new()
	m.position = p - Vector2(120, 0)
	w.call("_gui_input", m)
	druk.call(m.position, false)
	gelijk(kreeg, ["bal"], "slepen is geen tik")
	waar(w.get("_cam") > 80.0, "maar schuift het beeld: %s" % w.get("_cam"))
	ruim_op()

# ------------------------------------------------------------------ voor het verhaal

func test_ding_van_het_verhaal_en_iets_uit_de_tas() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": "muis", "tikbaar": ["vlag", "bal"],
		"toestanden": {"vlag": {"beeld": "vlag#wappert", "lus": true}}, "dieren": [{"id": "bol", "plaat": "kangoeroe@bakker", "x": 100, "z": 150}]})
	var kreeg := []
	w.connect("getikt", func(id: String) -> void: kreeg.append(id))
	w.connect("dier_getikt", func(id: String) -> void: kreeg.append("dier " + id))
	w.connect("gebruikt", func(v: String, d: String) -> void: kreeg.append(v + " op " + d))
	w.call("tik", _in(w, "ding:bal"))
	waar(w.call("dier", "speler").voet().distance_to(Vector2(70, 360)) < 70.0, "staat erbij: %s" % w.call("dier", "speler").voet())
	w.call("kies_voorwerp", "koek")
	w.call("tik", _in(w, "ding:bal"))
	w.call("tik", _in(w, "ding:bal"))
	w.call("kies_voorwerp", "koek")
	w.call("tik", _in(w, "dier:bol"))
	w.call("tik", _in(w, "dier:bol"))
	gelijk(kreeg, ["bal", "koek op ding:bal", "bal", "koek op dier:bol", "dier bol"], "gemeld")
	await w.call("speel_grapje", "bal")
	await w.call("speel_grapje", "bestaat_niet")
	ruim_op()

func test_dichte_uitgang() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": ""})
	var kreeg := []
	w.connect("uitgang", func(id: String) -> void: kreeg.append(id))
	w.call("tik", _in(w, "uitgang:hier"))
	gelijk(kreeg, ["hier"], "gemeld")
	waar(w.call("dier", "speler").modulate.a == 1.0, "en de hond blijft staan")
	ruim_op()

func test_paneel_en_blad() -> void:
	var h := await hoofd()
	var g := MET.duplicate()
	g["dieren"] = [{"id": "bol", "plaat": "kangoeroe@bakker", "staplek": "gast"}]
	var w := await h.ga("wereld", g)
	var k := Button.new()
	k.name = "boekje"
	k.size = Vector2(48, 48)
	w.call("hang_op", k)
	waar(h.stand()["knoppen"].has("boekje"), "een knop over de wereld is te tikken")
	w.call("tik", _in(w, "dier:bol"))
	var b := h.leg_op("lezen", {"wie": "konijn", "vraag": "Wat wil je?", "zinnen": ["Ik wil een koek.", "Mag ik een brood?", "Dag Bol, ik ga weer."]})
	await beelden(6)
	var voet: float = w.call("_naar_scherm", w.call("dier", "bol").vlak()).end.y
	var top := 780.0
	for c: Control in b.find_children("*", "PanelContainer", true, false): top = minf(top, c.global_position.y)
	waar(voet <= top + 8.0, "bol staat boven het blad: %s, %s" % [voet, top])
	b.klaar.emit({"keuze": 0})
	await beelden(4)
	gelijk(w.get("_til"), 0.0, "en daarna weer gewoon")
	ruim_op()

# ------------------------------------------------------------------ klikgrapjes

const WERELD := preload("res://schermen/wereld/wereld.gd")

## Hoe elk ding erbij staat: om te kijken of na de grappen alles weer op zijn plek is.
func _foto(w: Scherm) -> Dictionary:
	var uit := {}
	for id: String in w.get("_dingen"):
		var d: Dictionary = w.get("_dingen")[id]
		var s: Sprite2D = d["s"]
		uit[id] = [s.position, s.visible, s.self_modulate.a, d["naam"] if d["lus"].size() == 1 else "", d["bezig"], d["schuif"]]
	return uit

func _verschil(a: Dictionary, b: Dictionary) -> Array:
	return a.keys().filter(func(id: String) -> bool: return a[id] != b[id]).map(func(id: String) -> String: return "%s: %s -> %s" % [id, a[id], b[id]])

func test_derde_tik_is_de_verrassing() -> void:
	var plek := proefplek()
	plek["grapjes"][0]["derde"] = [{"beeld": "vlag#slap", "ms": 100}, {"schuif": [5, 5]}]
	plek["grapjes"][0]["zin"] = "Hoi!"
	plek["grapjes"][0]["derde_zin"] = "Ha, ik ben een vlag."
	WERELD._keren.clear()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": ""})
	var zinnen := []
	for keer in 6:
		w.call("tik", _in(w, "ding:bal"))
		zinnen.append(w.get("_ballon").tekst())
		gelijk(w.get("_lokt").has("bal"), keer % 3 == 1, "na tik %d wiebelt hij alleen als de verrassing eraan komt" % (keer + 1))
	gelijk(zinnen, ["Hoi!", "Hoi!", "Ha, ik ben een vlag.", "Hoi!", "Hoi!", "Ha, ik ben een vlag."], "elke derde keer")
	await w.call("speel_grapje", "bal")
	gelijk(WERELD._keren["proefplek/bal"], 6, "wat het verhaal speelt telt niet mee")
	w.call("tik", _in(w, "ding:bal"))
	w.call("tik", _in(w, "ding:bal"))
	w = await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": ""})
	waar(w.get("_lokt").has("bal"), "ook na even weggaan zit de verrassing er nog in")
	WERELD._keren.clear()
	ruim_op()

## Op elke plek: alle grapjes door elkaar, elk drie keer, met echte (snelle) tijd. Daarna staat alles zoals het stond.
func test_elk_grapje_drie_keer_door_elkaar() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	Engine.time_scale = 90.0
	WERELD._keren.clear()
	for id: String in Platen.plekken():
		var w := await h.ga("wereld", {"plek": id, "speler": "hond", "maatje": "muis", "avond": Platen.plek(id).has("avond")})
		var begin := _foto(w)
		var klaar := {}
		w.connect("grapje_klaar", func(g: String) -> void: klaar[g] = klaar.get(g, 0) + 1)
		var alle: Array = Platen.plek(id)["grapjes"].map(func(g: Dictionary) -> String: return g["id"])
		var tot := Time.get_ticks_msec() + 20000
		while Time.get_ticks_msec() < tot and alle.any(func(g: String) -> bool: return klaar.get(g, 0) < 3):
			for g: String in alle: if klaar.get(g, 0) < 3: w.call("_tik_ding", g)
			await beelden(3)
		gelijk(alle.filter(func(g: String) -> bool: return klaar.get(g, 0) != 3), [], "%s: elk drie keer klaar" % id)
		await beelden(40)
		gelijk(_verschil(begin, _foto(w)), [], "%s: alles staat weer op zijn plek" % id)
		for g: String in alle: w.call("_tik_ding", g)                     # en weglopen terwijl alles loopt
		await beelden(4)
	await h.ga("titel")
	await beelden(3)
	Engine.time_scale = 1.0
	WERELD._keren.clear()
	ruim_op()

func _schuif_naar(w: Scherm, px: float) -> void:
	w.call("_kijk_camera", px)
	w.set("_cam", w.get("_cam_doel"))
	w.call("_zet_camera")

## Een tik op wat je ziet geeft dat ding, ook waar tikvlakken over elkaar liggen.
func test_je_krijgt_wat_je_aantikt() -> void:
	var h := await hoofd()
	for q: Array in _elke_stand():
		var id: String = q[0]
		_zet_stand(q)
		var w := await h.ga("wereld", {"plek": id, "speler": "", "maatje": ""})
		for g: Dictionary in Platen.plek(id)["grapjes"]:
			if not g.has("ding"): continue                    # iets dat in de achtergrond zit (de achterdeur van de kas): daar is alleen een vlak van
			var d: Dictionary = w.get("_dingen")[g["ding"]]
			var s: Sprite2D = d["s"]
			_schuif_naar(w, w.call("_vlak_ding", g["id"]).get_center().x)
			var v := w.vlakken()
			var vak: Rect2 = v["ding:" + g["id"]]
			var goed := 0
			var alles := 0
			var wie := {}
			for y in range(1, int(s.texture.get_height()), 3):
				for x in range(1, int(s.texture.get_width()), 3):
					if not w.call("_raakt_plaat", s, s.position + s.offset + Vector2(x, y)): continue
					var p: Vector2 = (w.get("_toneel") as Node2D).transform * (s.position + s.offset + Vector2(x + 0.5, y + 0.5))
					if not vak.has_point(p): continue
					var kreeg: String = w.call("_wat", p)
					alles += 1
					if kreeg == "ding:" + g["id"]: goed += 1
					else: wie[kreeg] = wie.get(kreeg, 0) + 1
			if alles > 8: waar(goed >= alles * 0.7, "%s: %s is maar op %d van de %d punten zichzelf: %s" % [id, g["id"], goed, alles, wie])
		for u: Dictionary in Platen.plek(id)["uitgangen"]:
			if u["naar"] == "": continue
			_schuif_naar(w, u["vlak"][0] + u["vlak"][2] * 0.5)
			var v := w.vlakken()
			var r: Rect2 = v["uitgang:" + u["id"]]
			var goed := 0
			for i in 100: if w.call("_wat", r.position + r.size * Vector2((i % 10 + 0.5) / 10.0, (i / 10 + 0.5) / 10.0)) == "uitgang:" + u["id"]: goed += 1
			waar(goed >= 40, "%s: uitgang %s krijg je maar op %d %% van zijn vlak" % [id, u["id"], goed])
	Platen.leg_erbij()
	ruim_op()

func test_vlak_naast_iets_kleins_is_ook_raak() -> void:
	proefplek()
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "", "maatje": ""})
	var r: Rect2 = w.vlakken()["ding:bal"]
	gelijk(w.call("_wat", Vector2(r.get_center().x, r.end.y + 8.0)), "ding:bal", "net ernaast")
	gelijk(w.call("_wat", Vector2(r.get_center().x, r.end.y + 24.0)), "", "te ver")
	ruim_op()

func test_avondlicht_en_voetstappen() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", {"plek": "strand", "speler": "hond", "maatje": "", "avond": true})
	var m: ShaderMaterial = w.get("_materiaal")
	gelijk(m.get_shader_parameter("aantal"), Platen.plek("strand")["avond"]["lichtjes"].size(), "alle lichtjes")
	waar(absf(m.get_shader_parameter("schaal") - 360.0 / 270.0) < 0.01, "op de maat van het toneel")
	w.set("_cam_doel", 100.0)
	await beelden(3)
	waar(absf(m.get_shader_parameter("nul").x + 100.0 * 360.0 / 270.0) < 1.0, "en het schuift mee: %s" % m.get_shader_parameter("nul"))
	w.call("zet_beeld", "vliegers", "vliegers_op", true)
	gelijk(w.get("_dingen")["vliegers"]["lus"].size(), 4, "het verhaal kan de vliegers aanzetten")
	w = await h.ga("wereld", {"plek": "grot", "speler": "hond", "maatje": "", "avond": true})
	waar(w.get("_dingen")["kristal"]["licht"] == null, "een kristal geeft zelf licht, op elk beeldje")
	w = await h.ga("wereld", MET)
	Hoofd.rust = false
	var n := [0]
	w.call("dier", "speler").stapt.connect(func() -> void: n[0] += 1)
	await w.call("loop", "speler", "brug")
	waar(n[0] >= 3, "voetstappen onderweg: %d" % n[0])
	w.call("waai", 1.0)
	await beelden(30)
	waar(w.get("_deel").aantal() > 0, "er waait een blaadje voorbij")
	ruim_op()

## De stappen in dier.gd zijn een kopie; hier zie je het als de dieren van maat veranderen.
func test_lopen_zoals_de_dieren_gebakken_zijn() -> void:
	var rollen: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/dieren.json"))["rollen"]
	for r: String in Dier.LOOP:
		if not rollen.has(r): continue
		var a: Array = rollen[r]["loop"]
		waar(range(3).all(func(i: int) -> bool: return absf(a[i] - Dier.LOOP[r][i]) < 0.011), "%s: %s, gebakken met %s" % [r, Dier.LOOP[r], a])

## Waar je ook tikt: je dier blijft te zien. Het staat niet half buiten beeld en niet achter een kist of boom.
func test_je_dier_blijft_in_beeld() -> void:
	var h := await hoofd()
	for id: String in Platen.plekken():
		if Platen.plek(id)["vloer"].size() < 3: continue
		var g := MET.duplicate()
		g["plek"] = id
		var w := await h.ga("wereld", g)
		var l: Node2D = w.call("dier", "speler")
		var mis := []
		for y in range(230, 470, 24):
			for x in range(6, 360, 24):
				if w.call("_wat", Vector2(x, y)).begins_with("uitgang"): continue
				w.call("tik", Vector2(x, y))
				var p: Vector2 = l.voet()
				if p.x < 26.0 or p.x > Platen.plek(id)["maat"][0] - 26.0 or w.call("_bedekt", p) > 0.5: mis.append([x, y, p, w.call("_bedekt", p)])
		waar(mis.is_empty(), "%s: %d keer uit beeld, zoals %s" % [id, mis.size(), mis.slice(0, 3)])
	ruim_op()

## Op elke plek, uit elke richting: na binnenkomen, na een praatje en na oprapen staat niemand half achter iets, en Komma niet voor je dier.
func test_niemand_staat_half_achter_iets() -> void:
	var h := await hoofd()
	for id: String in Platen.plekken():
		var plek := Platen.plek(id)
		if not plek["staan"].has("gast"): continue
		var mis := []
		for u: Dictionary in plek["uitgangen"]:
			for v: Dictionary in plek["verstop"]:
				var g := {"plek": id, "speler": "hond", "maatje": "muis", "van": u["naar"], "dieren": [{"id": "gast", "plaat": "olifant", "staplek": "gast"}],
					"voorwerpen": [{"id": "knoop", "verstop": v["id"]}]}
				var w := await h.ga("wereld", g)
				for wat: String in ["in", "dier:gast", "voorwerp:knoop"]:
					if wat == "dier:gast": await w.call("_tik_dier", "gast")
					elif wat != "in": await w.call("_tik_voorwerp", "knoop")
					await w.call("_schik")                         # dat doet het spel zelf zodra iedereen stilstaat
					var l: Node2D = w.call("dier", "speler")
					var m: Node2D = w.call("dier", "maatje")
					if maxf(w.call("_bedekt", l.voet()), w.call("_bedekt", m.voet())) > 0.25: mis.append([u["naar"], v["id"], wat, "achter iets", l.voet(), m.voet()])
					if w.call("_over_elkaar", l.voet(), m.voet()): mis.append([u["naar"], v["id"], wat, "over elkaar", l.voet(), m.voet()])
		waar(mis.is_empty(), "%s: %d keer, zoals %s" % [id, mis.size(), mis.slice(0, 3)])
	ruim_op()

func test_wat_alleen_mooi_is_doet_ook_iets() -> void:
	var h := await hoofd()
	var w := await h.ga("wereld", MET)
	for d: String in ["vast_19", "vast_20", "vast_5"]:
		var r: Rect2 = w.call("_naar_scherm", w.call("_vlak_ding", d))
		var raak := ""
		for i in 400:                                        # ergens op zijn eigen pixels, waar verder niets ligt
			var p := r.position + r.size * Vector2((i % 20 + 0.5) / 20.0, (i / 20 + 0.5) / 20.0)
			if w.call("_wat", p) == "" and w.call("_los_ding", w.call("_naar_px", p)) == d: raak = d
		gelijk(raak, d, "%s is te raken" % d)
	var bord: Dictionary = w.call("_weg_bij", Vector2(20, 280))
	gelijk(bord["naar"], "markt", "de wegwijzer bij het pad naar de markt")
	var weg := []
	w.connect("uitgang", func(id: String) -> void: weg.append(id))
	w.call("tik", Vector2(28, 362))
	gelijk(weg, [], "een tik op het bord zelf: je blijft en leest waar het heen gaat")
	w.call("tik", w.get("_pijlen")["dorp"].get_meta("px") * 360.0 / 270.0)
	gelijk(weg, ["dorp"], "een tik op de pijl: je gaat")
	ruim_op()

## Je eigen dier en Komma staan vaak net voor degene die je bedoelt.
func test_je_eigen_dier_vangt_geen_tik_voor_een_ander() -> void:
	var h := await hoofd()
	var g := MET.duplicate()
	g["dieren"] = [{"id": "bol", "plaat": "kangoeroe@bakker", "staplek": "gast"}]
	var w := await h.ga("wereld", g)
	var b: Node2D = w.call("dier", "bol")
	w.call("dier", "speler").zet_neer(b.voxel + Vector2(5, 5))
	w.call("dier", "maatje").zet_neer(Vector2(98, 114))
	gelijk(w.call("_wat", _in(w, "dier:bol")), "dier:bol", "bol gaat voor, ook met de hond ervoor")
	var u: Dictionary = Platen.plek("vijver")["uitgangen"][1]
	w.call("dier", "speler").zet_neer(Vector2(u["loop"][0], u["loop"][1]))
	gelijk(w.call("_wat", _in(w, "uitgang:" + u["id"])), "uitgang:" + u["id"], "en de deur ook, als je er net voor staat")
	ruim_op()

func test_wie_praat_komt_erbij() -> void:
	var h := await hoofd()
	Staat.verhaal = {"aflevering": "aflevering1", "speler": "hond"}
	var v := Verhaal.new()
	v.afl = Aflevering.laad("aflevering1")
	h.add_child(v)
	var g := MET.duplicate()
	g["plek"] = "bosrand"
	var w := await h.ga("wereld", g)
	w.call("let_op", "tjilp")
	waar(w.call("dier", "tjilp") != null, "Tjilp is hier niet, maar hij praat wel: hij komt erbij")
	waar(w.call("dier", "tjilp").voet().distance_to(w.call("dier", "speler").voet()) > 40.0, "en niet boven op je")
	w.call("let_op", "tjilp")
	w.call("let_op", "")
	waar(w.call("dier", "tjilp") == null, "uitgepraat: weg")
	w.call("let_op", "maatje")
	waar(w.call("dier", "maatje") != null, "wie er woont blijft")
	v.free()
	ruim_op()

func test_een_ongelezen_bord_schittert() -> void:
	var h := await hoofd()
	var g := MET.duplicate()
	g["plek"] = "markt"
	g["ongelezen"] = ["feestbord"]
	var w := await h.ga("wereld", g)
	Hoofd.rust = false
	w.call("_wijs_borden", 9.0)
	gelijk(w.get("_deel").aantal(), 3, "drie twinkelingen")
	w.get("gegevens")["ongelezen"] = []
	w.call("_wijs_borden", 9.0)
	gelijk(w.get("_deel").aantal(), 3, "gelezen: stil")
	ruim_op()
