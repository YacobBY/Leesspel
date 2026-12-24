# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De wolken van Soes: de regels zonder beeld, het spel uitgespeeld op telefoon en staande tablet, omwegen, hints, weg en terug, en een kapotte stand.

const Regels := preload("res://schermen/wolken/regels.gd")
const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(540, 720), Vector2i(480, 768), Vector2i(600, 800)]
const VAST := {"zaad": 4, "opgaven": [["zwemt", ["vis", "sok", "pan"]], ["rijdt", ["zwaan", "fiets", "kaas"]]]}

var h: Hoofd
var b: Speelvorm
var uit: Array = []
var bewaard: Array = []

func _vorm() -> GDScript: return load("res://schermen/wolken/wolken.gd")

func open(in_: Dictionary, g := {}, maat := Vector2i(360, 640)) -> void:
	h = await hoofd(maat)
	Oor.nu = "klaar"
	PratendPortret.figuren = {"dommel": {"naam": "Soes", "plaat": "poes@dommel", "portret": "poes@dommel"}, "komma": {"naam": "Komma", "plaat": "muis@komma", "portret": "muis@komma", "volgt": true}}
	await leg(in_, g)

func leg(in_: Dictionary, g := {}) -> void:
	uit = []
	bewaard = []
	b = h.leg_op("wolken", {"id": "wolken", "in": in_, "hints": [{"id": "", "wie": "komma", "gevoel": "blij", "tekst": "x"}], "maatje": "muis@komma"}.merged(g, true)) as Speelvorm
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(s: Dictionary) -> void: bewaard.append(JSON.parse_string(JSON.stringify(s))))
	await beelden(3)

func dicht() -> void:
	PratendPortret.figuren = {}
	ruim_op()

func st() -> Dictionary: return h.stand()

func vinger(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = p
	e.global_position = p
	_vp.push_input(e, true)

func midden(naam: String) -> Vector2:
	var r: Array = st()["knoppen"].get(naam, [-20, -20, 0, 0])
	if r[0] < -9: fout("%s is er niet; wel %s; %s" % [naam, st()["knoppen"].keys(), st().get("spel")])
	return Rect2(r[0], r[1], r[2], r[3]).get_center()

func stap(z: Dictionary) -> void:
	if z.has("lees"): lees_zin(b.strook.ronde, 0)
	elif z.has("tik"):
		var p := midden(z["tik"])
		vinger(p, true)
		vinger(p, false)
	else:
		var van := midden(z["sleep"][0])
		var naar := midden(z["sleep"][1])
		vinger(van, true)
		for i in range(1, 6):
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.position = van.lerp(naar, i / 5.0)
			e.global_position = e.position
			_vp.push_input(e, true)
		vinger(naar, false)
	await beelden(2)

func volgende() -> Dictionary:
	for i in 900:
		if not uit.is_empty() or not is_instance_valid(b): return {}
		var z: Dictionary = st().get("spel", {}).get("zet", {})
		if not z.is_empty(): return z
		await beelden()
	fout("er komt geen volgende zet: %s" % [st().get("spel")])
	return {}

func speel_tot(tot := Callable(), omwegen := 0) -> void:
	for i in 900:
		if tot.is_valid() and tot.call(): return
		var z := await volgende()
		if z.is_empty(): return
		if omwegen > 0 and not st()["spel"]["omweg"].is_empty():
			z = st()["spel"]["omweg"]
			omwegen -= 1
		await stap(z)
	fout("na 900 zetten nog niet uit: %s" % [st().get("spel")])

# ------------------------------------------------------------------ de regels

func test_elke_opgave_klopt() -> void:
	var wensen := {}
	var woorden := {}
	for zaad in range(1, 301):
		for in_: Dictionary in [{"zaad": zaad, "kies": 3}, {"zaad": zaad, "kies": 3, "ging": ["vis", "pan", "gans", "kaas", "slak"]}, {"zaad": zaad, "kies": 4}, {"zaad": zaad, "kies": 1}]:
			var op := Regels.opgaven(in_)
			gelijk([Regels.keur(in_), Regels.keur({"opgaven": op}), op.size()], [[], [], in_["kies"]], "zaad %d" % zaad)
			gelijk(op, Regels.opgaven(in_), "zelfde zaad, zelfde opgaven")
			gelijk(_vorm().call("los_op", in_).size(), op.reduce(func(n: int, o: Array) -> int: return n + Regels.goed(o).length() + 2, 1), "een stap per letter, een tik en een zin per wolk")
			if in_["kies"] != 3: continue
			var alle: Array = op.reduce(func(l: Array, o: Array) -> Array: return l + o[1], [])
			for w: String in alle: gelijk(alle.count(w), 1, "elk woord een keer in een ronde: %s" % [op])
			waar(op[0][1].all(func(w: String) -> bool: return w.length() == 3) and op[1][1].all(func(w: String) -> bool: return w.length() == 4), "eerst drie letters, dan vier: %s" % [op])
			waar(op[2][1].filter(func(w: String) -> bool: return w.length() > 4).size() < 2, "hoogstens een van vijf: %s" % [op])
			if in_.has("ging"): waar(not Regels.goed(op[1]) in in_["ging"], "eerst wat het kind nog niet schreef: %s" % [op])
			else: for o: Array in op:
				wensen[o[0]] = true
				for w: String in o[1]: woorden[w] = true
	gelijk([wensen.size(), woorden.size()], [Regels.WENSEN.size(), Regels.WOORDEN.size()], "alles komt voor")

func test_keur_en_beeld() -> void:
	gelijk(Regels.keur({"opgaven": [["zwemt", ["vis", "gans", "sok"]]]}).size(), 1, "twee die passen mag niet")
	gelijk(Regels.keur({"opgaven": [["eten", ["kaas", "muis", "sok"]]]}).size(), 1, "een muis naast eten ook niet")
	gelijk(Regels.keur({"stof": "x", "opgaven": [["vliegt", ["vis"]], ["zwemt", ["vis", "boom", "sok"]]]}).size(), 3, "onzin")
	var eigen := ["kruipt", ["hoed", "kaas", "slak"], ["x_huis", "dommel", "denkt", "Ik wil iets zien dat zijn huis nooit kwijtraakt."]]      # een vraag van het verhaal
	gelijk([Regels.keur({"opgaven": [eigen]}), Regels.vraag(eigen)[0], Regels.goed(eigen), Regels.vraag(["zwemt", []])[0]], [[], "x_huis", "slak", "sp_wolken_w_zwemt"], "een eigen vraag bij een gewone wens")
	waar(["dier", eigen[2][3]] in Regels.teksten({"opgaven": [eigen]}), "en die wordt ook gekeurd")
	gelijk(Regels.keur({"opgaven": [["kruipt", ["hoed", "kaas", "slak"], "slak"]]}).size(), 1, "een eigen vraag heeft een id en een stem")
	for w: String in Regels.WOORDEN:
		for l in w: waar(l in "abcdefghijklmnoprstuvwz" and l != "c", w)
		for stof in ["wolk", "papier"]: for naam in ["%s/%s#0", "%s/%s#1", "%s/%s#2", "%s/klein/%s"]: waar(Platen.heeft("wolken", naam % [stof, w]), naam % [stof, w])
	var ids := {}
	for z: Array in Regels.HINTS.values().reduce(func(a: Array, q: Array) -> Array: return a + q, []): ids[z[0]] = true
	gelijk(ids.size(), 6, "elke hint een eigen id")
	var los: Array = JSON.parse_string(FileAccess.get_file_as_string("res://schermen/wolken/los.json"))
	gelijk(los[0]["hints"], Regels.HINTS["schrijf"], "de hints van het schrijven staan ook in los.json")

# ------------------------------------------------------------------ op het scherm

func test_uitspelen_op_elke_maat() -> void:
	for maat in MATEN:
		await open({"zaad": maat.y, "stof": "papier" if maat.x == 480 else "wolk"}, {}, maat)
		await speel_tot(func() -> bool: return b.deel == "kies" and not b.lucht.wolken.is_empty() and not b.bezig)
		var scherm := Rect2(Vector2.ZERO, Vector2(maat))
		var v: Dictionary = b.vlakken()
		var bal := Rect2(b.ballon.position, b.ballon.size)
		for i in 3:
			var r: Rect2 = v["woord%d" % (i + 1)]
			waar(scherm.encloses(r) and minf(r.size.x, r.size.y) >= 48.0, "%s: wolk %d past: %s" % [maat, i, r])
			waar(not r.intersects(bal), "%s: wolk %d niet achter de ballon" % [maat, i])
			for j in i: waar(not r.intersects(v["woord%d" % (j + 1)]), "%s: wolken los van elkaar" % maat)
			waar(not r.intersects(Rect2(0, 0, 78, 68)) and not r.intersects(Rect2(maat.x - 54, 0, 54, 54)), "%s: wolk %d niet onder een knop" % [maat, i])
			waar(b.lucht.wolken[i].tekst.size.x / b.lucht.maat < 84.0, "%s past op zijn wolk" % b.lucht.wolken[i].woord)
		past(h, "%s kiezen" % maat)
		await speel_tot(func() -> bool: return b.deel == "schrijf" and b.vlak.visible)
		var wolk: Rect2 = b.lucht.groot.get_global_transform() * Rect2(-113, -54, 226, 108)
		waar(scherm.encloses(Rect2(b.vlak.position, b.vlak.size)), "%s: het tekenvlak past" % maat)
		waar(wolk.end.y < b.vlak.position.y and wolk.position.y > -12.0, "%s: de grote wolk past: %s" % [maat, wolk])
		await speel_tot(Callable(), 1)
		gelijk(uit.size() and uit[0]["uit"] == "goed", true, "%s: uit" % maat)
		gelijk((uit[0]["gevonden"] as Array).filter(func(g: String) -> bool: return g.begins_with("wolken/")).size(), 3, "drie woorden")
		dicht()

func test_een_woord_van_vijf_en_wat_het_onthoudt() -> void:
	await open(VAST.merged({"slot": [["x", "dommel", "blij", "Mooi zo."]]}))
	await speel_tot(func() -> bool: return b.deel == "schrijf" and b.vlak.visible)
	gelijk([b.vlak.hoe, b.lucht.groot.spiek], ["hoofd", 0.0], "een leeg plekje: het kind weet zelf welk woord het koos")
	b.vlak.nog_niet.emit("stuk")
	gelijk(b.lucht.groot.spiek, 0.0, "er mist nog een stuk: dat zegt genoeg")
	await speel_tot(func() -> bool: return b._af == 1)
	await speel_tot(func() -> bool: return b.vlak._fase == "schrijft" and b.vlak.teken == "i")
	b.vlak.nog_niet.emit("anders")
	gelijk(b.lucht.groot.spiek, 1.0, "waait er iets weg, dan staat het woord eronder")
	await speel_tot(func() -> bool: return b._nr == 1)
	await speel_tot(func() -> bool: return b._woord == "fiets" and b.vlak.visible)
	for i in 5: waar(Rect2(-86, -46, 172, 80).encloses(b.lucht.groot.vak(i)), "letter %d van fiets op de wolk: %s" % [i, b.lucht.groot.vak(i)])
	await speel_tot()
	gelijk(uit[0]["gevonden"], ["letters/v/hoofd", "letters/i/hoofd", "letters/s/hoofd", "wolken/vis/zelf", "letters/f/hoofd", "letters/i/hoofd", "letters/e/hoofd", "letters/t/hoofd", "letters/s/hoofd", "wolken/fiets/zelf"], "wat het kind deed")
	dicht()

func test_past_niet_is_een_grap() -> void:
	await open(VAST)
	await speel_tot(func() -> bool: return b.deel == "tover" and b.strook.zegt(), 1)
	gelijk(st()["tekst"], "Zwemmen doet hij niet. Drijven wel.", "eerst de grap")
	await stap({"tik": "verder"})
	waar(st()["tekst"] in [Regels.WOORDEN["sok"][1][2], Regels.WOORDEN["pan"][1][2]], "dan wat bij het woord hoort")
	await speel_tot(func() -> bool: return b._nr == 1)
	await stap(await volgende())
	b.terug()
	await beelden(2)
	waar(uit[0]["weg"] and uit[0]["gevonden"][-1].ends_with("/hulp"), "weggaan geeft wat er al lukte: %s" % [uit])
	dicht()

func test_hints() -> void:
	await open(VAST)
	await speel_tot(func() -> bool: return b.deel == "kies" and not b.bezig)
	for i in 3:
		await stap({"tik": "hint"})
		gelijk(st()["los"], Regels.HINTS["kies"][i][3], "hint %d bij het kiezen" % (i + 1))
		var hint := Rect2(b._losse.position, b._losse.size)
		waar(b.ballon.visible and not hint.intersects(Rect2(b.ballon.position, b.ballon.size)), "de ballon van Soes blijft staan")
		for k in 3: waar(not hint.intersects(b._vak(k)) and Rect2(Vector2.ZERO, b.size).encloses(b._vak(k)) and not b._vak(k).intersects(Rect2(b.ballon.position, b.ballon.size)), "hint %d: wolk %d is te lezen" % [i + 1, k + 1])
		await beelden(3)
	waar(b.lucht.wolken[0].hoger > 0.0, "de wolk die past drijft hoger")
	gelijk(b.deel, "kies", "maar kiezen doet het kind")
	await speel_tot(func() -> bool: return b.deel == "schrijf" and b.vlak._fase == "schrijft")
	for i in 3: b.vlak.nog_niet.emit("anders")
	await beelden(3)
	gelijk([st()["los"], b.strook.bezig()], [Regels.HINTS["schrijf"][0][3], false], "na drie keer wegwaaien zegt Komma vanzelf iets")
	waar(not Rect2(b._losse.position, b._losse.size).intersects(Rect2(b.vlak.position, b.vlak.size)), "en dan kan het kind gewoon schrijven")
	await speel_tot(func() -> bool: return b._nr == 1)
	gelijk(b._gevonden[-1], "wolken/vis/hulp", "met hulp")
	dicht()

func test_weg_en_terug_en_een_kapotte_stand() -> void:
	await open(VAST)
	await speel_tot(func() -> bool: return b._af == 2)
	var stand: Dictionary = bewaard[-1]
	b.terug()
	await beelden(2)
	await leg({"zaad": 99}, {"stand": stand})
	await speel_tot(func() -> bool: return b.deel == "schrijf" and b.vlak._fase == "schrijft")
	gelijk([b._woord, b._af, b.vlak.teken, b._gevonden], ["vis", 2, "s", []], "verder bij de laatste letter")
	await speel_tot(func() -> bool: return b._nr == 1 and b.deel == "kies" and not b.bezig)
	stand = bewaard[-1]
	b.terug()
	await beelden(2)
	await leg({}, {"stand": stand})
	gelijk(b.lucht.dingen.size(), 1, "de vis hangt er nog")
	await speel_tot()
	gelijk(uit[0]["uit"], "goed", "en het gaat gewoon uit")
	for kapot: Dictionary in [{"opgaven": "x"}, {"opgaven": [["zwemt", 3]], "nr": []}, {"opgaven": VAST["opgaven"], "nr": 77, "hangt": [3, "boom"]}, {"opgaven": VAST["opgaven"], "nr": "een", "woord": 4, "af": {}}]:
		await leg({"zaad": 2}, {"stand": kapot})
		await volgende()
		waar(is_instance_valid(b) and b._nr <= b._opgaven.size(), "kapotte stand %s" % [kapot])
		b.terug()
		await beelden(2)
	dicht()

## De wens van Soes leest het kind zelf: een tik op een woord spelt het, ernaast zegt Soes hem nog eens, en geen van beide kiest een wolk.
func test_een_woord_van_de_wens_spellen() -> void:
	await open({"zaad": 3, "kies": 1})
	await speel_tot(func() -> bool: return b.deel == "kies" and b.ballon.visible)
	await beelden(3)
	var p: Vector2 = b.ballon.zin().woord_vlak(1).get_center()
	vinger(p, true)
	vinger(p, false)
	gelijk([Voorzeg.nu.woord if Voorzeg.nu != null else "", b.deel], [Voorzeg.kaal(str(b.ballon.tekst()).split(" ")[1]), "kies"], "gespeld, en er is niets gekozen")
	Voorzeg.stop_nu()
	ruim_op()

# ------------------------------------------------------------------ liggend: het opengeslagen boek

const LIGGEND: Array[Vector2i] = [Vector2i(852, 640), Vector2i(1280, 720)]

func _links() -> Array: return ["woord1", "woord2", "woord3"] if b.deel == "kies" and not b.strook.bezig() else []

func test_liggend() -> void:
	for maat in LIGGEND:
		await open(VAST.merged({"stof": "papier" if maat.y == 720 else "wolk"}), {}, maat)
		var wat := "wolken op %s" % maat
		await speel_tot(func() -> bool:
			if not is_instance_valid(b) or h.blad() != b: return true
			op_zijn_bladzij(h, _links(), wat)
			waar(absf(b.lucht.diep - b.lucht.heel) < 0.1, "%s: het duin blijft onderaan" % wat)
			if b.ballon.visible: waar(Hoofd.rechts.encloses(b.ballon.get_global_rect()) and (b.ballon.links if b.strook.koppen.midden("dommel") < 0.0 else b.ballon.boven and not b.ballon.links), wat + ": de wens staat rechts, en wijst naar de kop van Soes, of naar de plaat")
			if b.vlak.visible: waar(Hoofd.rechts.encloses(b.vlak.get_global_rect()) and minf(b.vlak.size.x, b.vlak.size.y) >= 300.0, "%s: het tekenvlak ligt rechts: %s" % [wat, b.vlak.get_global_rect()])
			return false, 1)
		gelijk(uit.size() and uit[0]["uit"] == "goed", true, wat)
		dicht()

func test_liggend_draaien() -> void:
	await open(VAST, {}, LIGGEND[0])
	await speel_tot(func() -> bool: return b.deel == "schrijf" and b.vlak.visible and b._af == 1)
	for maat: Vector2i in [Vector2i(480, 640), LIGGEND[1], Vector2i(360, 780)]:
		await draai(maat)
		past(h, "gedraaid naar %s" % maat)
		var wolk: Rect2 = b.lucht.groot.get_global_transform() * Rect2(-113, -54, 226, 108)
		if Hoofd.boek: op_zijn_bladzij(h, [], "gedraaid naar %s" % maat)
		else: waar(wolk.end.y < b.vlak.position.y and b.lucht.diep < b.lucht.heel - 50.0, "%s: het duin ligt weer boven het tekenvlak: %s" % [maat, wolk])
	await speel_tot()
	gelijk(uit.size() and uit[0]["uit"] == "goed", true, "en de letter die er stond telt gewoon mee")
	dicht()
