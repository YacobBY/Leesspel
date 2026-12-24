# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De treinen van Rem: alle 47 tijden, alle zaden, welke trein er komt, en het spel uitgespeeld op telefoon en staande tablet.
const MATEN := [Vector2i(360, 640), Vector2i(360, 780), Vector2i(540, 720), Vector2i(540, 640)]
const VAST := [{"deel": "half", "uur": 6}, {"deel": "over", "uur": 11}, {"deel": "half", "uur": 6, "later": 2}]

var h: Hoofd
var uit: Array = []
var bewaard: Array = []

func regels() -> GDScript: return load("res://schermen/treinen/regels.gd")
func st() -> Dictionary: return h.stand()
func spel() -> Dictionary: return st().get("spel", {})

static func los() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://schermen/treinen/los.json"))[0]

func open(in_: Dictionary, meer := {}, maat := Vector2i(360, 640)) -> Node:
	h = await hoofd(maat)
	Oor.nu = "klaar"
	PratendPortret.figuren = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/aflevering2/aflevering.json"))["figuren"]
	uit = []
	bewaard = []
	var hints: Array = los()["hints"].map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})
	var b := h.leg_op("treinen", {"id": "treinen", "in": in_, "hints": hints, "speler": "hond@speler", "maatje": "muis@komma"}.merged(meer, true))
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.connect("bewaar", func(t: Dictionary) -> void: bewaard.append(t))
	await beelden(3)
	return b

func vinger(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = p
	e.global_position = p
	_vp.push_input(e, true)

func midden(naam: String) -> Vector2:
	var k: Dictionary = st()["knoppen"]
	if not k.has(naam):
		fout("%s is er niet; wel %s; %s" % [naam, k.keys(), spel()])
		return Vector2(-9, -9)
	if minf(k[naam][2], k[naam][3]) < 47.9 and not naam.begins_with("woord") and not naam.begins_with("zin"): fout("vlak %s is te klein: %s" % [naam, k[naam]])
	return Rect2(k[naam][0], k[naam][1], k[naam][2], k[naam][3]).get_center()

func tik(naam: String) -> void:
	var p := midden(naam)
	vinger(p, true)
	vinger(p, false)
	await beelden(2)

func stap(b: Node, z: Dictionary) -> void:
	if z.has("tik"): await tik(z["tik"])
	elif z.has("lees"):
		lees_zin(b.get("strook").ronde, int(z["lees"]) - 1)
		await beelden(2)

## Speelt met zet() tot het uit is, of tot `tot`. De eerste `om` keer met omweg().
func speel(b: Node, om := 0, tot := Callable()) -> bool:
	for i in 3000:
		if not uit.is_empty() or not is_instance_valid(b): return true
		if tot.is_valid() and tot.call(): return true
		var z: Dictionary = spel().get("zet", {})
		if om > 0 and not (spel().get("omweg", {}) as Dictionary).is_empty():
			z = spel()["omweg"]
			om -= 1
		if z.is_empty(): await beelden()
		else: await stap(b, z)
	fout("nog niet uit: %s" % [spel()])
	return false

func leggen() -> bool: return spel().get("deel") == "leggen" and not (spel()["zet"] as Dictionary).is_empty() and st()["knoppen"].has("deel_half")

## Hangt deze tijd op en roept hem om, tot er weer gelegd kan worden.
func roep(b: Node, deel: String, uur: int) -> void:
	await speel(b, 0, leggen)
	for i in 6:
		var z: Dictionary = b.call("_naar", [deel, uur])
		await stap(b, z)
		if z["tik"] == "roep": break
	await speel(b, 0, func() -> bool: return spel()["zet"].has("lees"))
	await stap(b, {"lees": 1})

func net() -> void:
	PratendPortret.figuren = {}
	ruim_op()

# ------------------------------------------------------------------ de regels

func test_alle_tijden() -> void:
	var r := regels()
	var gehad := {}
	for q: Array in [["half", 6, 330, "half zes"], ["heel", 9, 540, "negen uur"], ["over", 11, 675, "kwart over elf"], ["voor", 7, 405, "kwart voor zeven"], ["half", 1, 30, "half één"], ["voor", 1, 45, "kwart voor één"], ["heel", 12, 0, "twaalf uur"], ["over", 12, 15, "kwart over twaalf"]]:
		gelijk(r.call("minuten", q[0], q[1]), q[2], q[3])
		gelijk(r.call("tijd", q[0], q[1]), q[3], "zo zeg je het")
	for d: String in r.get("DELEN"):
		for u in range(1, 13):
			var m: int = r.call("minuten", d, u)
			waar(not gehad.has(m), "elke tijd heet maar op een manier: %s %d" % [d, u])
			gehad[m] = true
			if d == "heel" and u == 4: continue
			var o := {"deel": d, "uur": u}
			gelijk(r.call("keur_opgave", o), "", "%s %d mag" % [d, u])
			var vier: Array = r.call("uren", o)
			waar(vier.size() == 4 and u in vier and vier == _op_volgorde(vier), "vier uren van laag naar hoog: %s" % [vier])
	gelijk(gehad.size(), 48, "vier delen, twaalf uren")

func _op_volgorde(l: Array) -> Array:
	var k := l.duplicate()
	k.sort()
	return k

func test_welke_trein() -> void:
	var r := regels()
	for q: Array in [["half", 5, "half", 5, "goed"], ["half", 5, "half", 4, "slaap"], ["over", 11, "voor", 11, "strand"], ["voor", 7, "over", 7, "strand"], ["over", 11, "voor", 10, "pompoen"], ["half", 5, "heel", 4, "vier"], ["heel", 5, "heel", 4, "vier"],
			["half", 5, "over", 5, "pompoen"], ["heel", 9, "half", 9, "pompoen"]]:
		gelijk(r.call("trein", {"deel": q[0], "uur": q[1]}, q[2], q[3]), q[4], "%s" % [q])
	var later := {"deel": "half", "uur": 6, "later": 2}
	gelijk(r.call("trein", later, "half", 8), "goed", "twee uur later")
	gelijk(r.call("trein", later, "half", 6), "slaap", "wat er op de klok staat")
	waar(6 in r.call("uren", later), "het uur van de klok ligt erbij")

func test_elk_zaad() -> void:
	var r := regels()
	var soorten := {}
	for z in range(1, 301):
		var l: Array = r.call("opgaven", {"zaad": z})
		gelijk(l, r.call("opgaven", {"zaad": z}), "zelfde zaad, zelfde opgaven")
		gelijk(r.call("keur", {"opgaven": l}), [], "zaad %d" % z)
		gelijk(l.size(), 3, "drie treinen")
		for i in 3: waar(r.call("soort", l[i]) in r.get("STAPPEN")[i], "stap %d van zaad %d: %s" % [i, z, l[i]])
		for o: Dictionary in l:
			soorten[r.call("soort", o)] = true
			var vier: Array = r.call("uren", o)
			waar(vier.size() == 4 and r.call("antwoord", o)[1] in vier and int(o["uur"]) in vier, "de plankjes van %s: %s" % [o, vier])
		var op: Array = r.call("los_op", {"opgaven": l})
		gelijk(op.size(), 13, "vier stappen per trein, en het lied")
	gelijk(soorten.size(), 5, "alle soorten komen voor")
	for z in range(1, 40):
		var l: Array = r.call("opgaven", {"zaad": z, "ging": ["half", "over", "later"]})
		gelijk([r.call("soort", l[0]), r.call("soort", l[1]), r.call("soort", l[2])], ["heel", "voor", "later"], "eerst wat het nog niet deed")
	gelijk((r.call("opgaven", {"kies": 14, "zaad": 3}) as Array).size(), 14, "meer mag ook")

func test_keur() -> void:
	var r := regels()
	for o: Dictionary in [{"deel": "heel", "uur": 4}, {"deel": "heel", "uur": 3, "later": 1}, {"deel": "half", "uur": 11, "later": 2}, {"deel": "over", "uur": 3, "later": 1}, {"deel": "tien", "uur": 3}, {"deel": "half", "uur": 13}]:
		waar(not (r.call("keur", {"opgaven": [o]}) as Array).is_empty(), "keur ziet %s" % [o])
	for t: Array in r.call("teksten", {}): waar(t[0] in ["kind", "dier"] and t[1] != "", "tekst %s" % [t])

# ------------------------------------------------------------------ op het scherm

func test_uitgespeeld() -> void:
	for maat: Vector2i in MATEN:
		for z in 3:
			var b := await open({"zaad": z + 1, "keer": z}, {}, maat)
			await speel(b, 0, leggen)
			past(h, "%s" % maat)
			waar(await speel(b), "%s zaad %d" % [maat, z])
			gelijk(uit[0]["uit"], "goed", "uit")
			gelijk((uit[0]["gevonden"] as Array).filter(func(v: String) -> bool: return v.begins_with("treinen/") and v.ends_with("/zelf")).size(), 3, "drie keer zelf")
			net()

func test_met_omwegen() -> void:
	var b := await open({"opgaven": VAST})
	waar(await speel(b, 99), "steeds eerst een andere trein")
	gelijk(uit[0]["gevonden"], ["treinen/half/hulp", "treinen/over/hulp", "treinen/later/hulp"], "wat er lukte")
	gelijk(bewaard[-1]["gezien"], ["pompoen", "strand", "weg"], "pompoenen en het strand")
	net()

func test_elke_andere_trein() -> void:
	for q: Array in [["half", 5, "slaap"], ["heel", 6, "pompoen"], ["voor", 6, "pompoen"]]:
		var b := await open({"opgaven": [{"deel": "half", "uur": 6}]})
		for keer in 2:
			await roep(b, q[0], q[1])
			await speel(b, 0, leggen)
			gelijk(b.get("gezien").has(q[2]), true, "%s" % [q])
			gelijk(b.get("ligt"), {"deel": q[0], "uur": q[1]}, "de plankjes hangen er nog")
			gelijk(b.get("nr"), 0, "dezelfde opgave")
		waar(await speel(b), "en dan goed")
		net()
	var b := await open({"opgaven": [{"deel": "half", "uur": 5}]})
	await roep(b, "heel", 4)
	await speel(b, 0, leggen)
	waar(b.get("gezien").has("vier"), "die van Tinus")
	gelijk(b.get("toneel").trein.position.x, 0.0, "er kwam geen trein")
	net()

func test_plankjes() -> void:
	var b := await open({"opgaven": [{"deel": "heel", "uur": 9}], "begin": []})
	await speel(b, 0, leggen)
	var goed: Dictionary = spel()["zet"]
	gelijk(goed, {"tik": "deel_heel"}, "eerst het deel")
	waar(not st()["knoppen"].has("roep"), "nog niets te roepen")
	await tik("uur1")
	waar(b.get("ligt")["uur"] > 0, "het hangt")
	await tik("uur1")
	gelijk(b.get("ligt")["uur"], 0, "en weer eraf")
	await tik("uur2")
	await tik("uur3")
	gelijk(b.get("ligt")["uur"], b.get("_uren")[2], "ruilen mag")
	await tik("deel_heel")
	var p: Dictionary = b.get("_planken")
	waar(p["uur3"].position.x < p["deel_heel"].position.x, "negen uur: het uur komt eerst")
	await tik("deel_half")
	waar(p["uur3"].position.x > p["deel_half"].position.x, "half negen: het deel komt eerst")
	waar(p["deel_heel"].position == p["deel_heel"].thuis, "wat geruild is ligt weer op de bank")
	# slepen: van het bord naar de bank, en terug
	for q: Array in [["deel_half", "roep", ""], ["deel_over", "haak_a", "over"]]:
		var van := midden(q[0])
		var naar := midden(q[1])
		vinger(van, true)
		for i in range(1, 7):
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.position = van.lerp(naar, i / 6.0)
			e.global_position = e.position
			_vp.push_input(e, true)
		vinger(naar, false)
		await beelden(2)
		gelijk(b.get("ligt")["deel"], q[2], "slepen van %s naar %s" % [q[0], q[1]])
	net()

func test_hints() -> void:
	var b := await open({"opgaven": [VAST[2]], "begin": []})
	for i in 3:
		await speel(b, 0, leggen)
		gelijk(b.get("toneel").bordje, "twee uur later", "wat Rem vroeg blijft hangen")
		await tik("hint")
		var tekst: String = st()["tekst"]
		await speel(b, 0, func() -> bool: return leggen() and int(spel()["hint"]) == i + 1)
		var k: Node = b.get("toneel").klok
		if i < 2: gelijk([tekst, k.gloed_klein, k.naar, k.later], [regels().get("HINTS")["later"][i][3], false, 0, 2 * i], "eerst het bordje, dan loopt de lichte wijzer vooruit")
	gelijk(b.get("ligt")["deel"], "half", "Komma hing het deel op")
	waar(b.get("_planken")["uur%d" % (b.get("_uren").find(8) + 1)].wijst, "en wijst het uur")
	waar(await speel(b), "uit")
	gelijk(uit[0]["gevonden"], ["treinen/later/hulp"], "met hulp")
	net()

## Bij half en kwart voor is de kleine wijzer nog op weg: dat uur licht op, bij een hint en na een andere trein.
func test_waar_de_kleine_wijzer_heen_gaat() -> void:
	for q: Array in [[{"deel": "half", "uur": 6}, 6, "Kijk, waar gaat de kleine wijzer heen?"], [{"deel": "voor", "uur": 7}, 7, "Kijk, waar gaat de kleine wijzer heen?"], [{"deel": "over", "uur": 7}, 0, los()["hints"][0][3]], [{"deel": "heel", "uur": 9}, 0, los()["hints"][0][3]]]:
		var b := await open({"opgaven": [q[0]], "begin": []})
		await speel(b, 0, leggen)
		await tik("hint")
		gelijk([st()["tekst"], b.get("toneel").klok.naar], [q[2], q[1]], "%s" % [q[0]])
		net()
		b = await open({"opgaven": [q[0]], "begin": []})
		await roep(b, q[0]["deel"], b.get("_uren")[0] if b.get("_uren")[0] != q[0]["uur"] else b.get("_uren")[1])
		await speel(b, 0, leggen)
		gelijk([b.get("toneel").klok.naar, b.get("hint_nr")], [q[1], 0], "ook na een andere trein: %s" % [q[0]])
		waar(await speel(b), "uit")
		gelijk(b.get("toneel").klok.naar if is_instance_valid(b) else 0, 0, "en daarna weer gewoon")
		net()

## Wat er geroepen is hangt onder de klok van de trein; aan de andere hangt "nu". Alles blijft in beeld.
func test_het_bord_onder_de_goede_klok() -> void:
	for maat: Vector2i in MATEN:
		var b := await open({"opgaven": [{"deel": "half", "uur": 6}], "begin": []}, {}, maat)
		await speel(b, 0, leggen)
		var t: Node2D = b.get("toneel")
		waar(t.position.y + (t.klok.position.y - t.klok.r) * t.scale.y > 0.0, "%s: de klok (%d) staat helemaal in beeld" % [maat, t.klok.r])
		await t.naast_elkaar()
		await beelden(2)
		waar(absf(t.bord.get_center().x - t.roep_klok.position.x) < 18.0 and t.bord.end.x <= 268.0 and t.bord.position.x > 137.0 - 2.0 * t.klok.r + 26.0, "%s: het bord hangt rechts: %s" % [maat, t.bord])
		for naam: String in ["deel_half", "uur1"]: waar(b.get("_planken")[naam].size.x * 2.0 < maat.x, "de plankjes passen")
		net()

func test_drie_keer_mis_geeft_vanzelf_een_hint() -> void:
	var b := await open({"opgaven": [{"deel": "half", "uur": 6}], "begin": []})
	for i in 3: await roep(b, "heel", 6)
	await speel(b, 0, leggen)
	gelijk(spel()["hint"], 1, "hint 1")
	net()

func test_weg_en_terug() -> void:
	var b := await open({"opgaven": VAST})
	await speel(b, 0, func() -> bool: return int(b.get("nr")) == 1 and leggen())
	await tik("deel_voor")
	b.call("terug")
	gelijk(uit[0], {"weg": true, "gevonden": ["treinen/half/zelf"]}, "wat lukte telt")
	var stand: Dictionary = JSON.parse_string(JSON.stringify(bewaard[-1]))
	net()
	b = await open({"zaad": 9}, {"stand": stand})
	await speel(b, 0, leggen)
	gelijk([b.get("nr"), b.get("ligt")["deel"], b.get("lijst").size()], [1, "voor", 3], "verder waar het was, met wat er hing")
	gelijk(b.get("toneel").spelers.size(), 1, "en de trommel zit er nog")
	waar(await speel(b), "uit")
	gelijk(uit[0]["gevonden"], ["treinen/over/zelf", "treinen/later/zelf"], "alleen wat er nu bij kwam")
	net()
	for kapot: Dictionary in [{"nr": 99}, {"opgaven": [{"deel": "maan", "uur": 77}], "nr": 1, "deel": "zon", "uur": 45}, {"opgaven": VAST, "nr": -4, "uur": 3, "deel": "zon"}]:
		b = await open({"zaad": 4}, {"stand": kapot})
		waar(await speel(b), "een kapotte stand speelt uit: %s" % [kapot])
		net()

# ------------------------------------------------------------------ liggend: het opengeslagen boek

const LIGGEND := [Vector2i(852, 640), Vector2i(1280, 720)]

func test_liggend() -> void:
	for maat: Vector2i in LIGGEND:
		var b := await open({"opgaven": VAST}, {}, maat)
		var wat := "treinen op %s" % maat
		var kijk := func() -> bool:
			if not is_instance_valid(b) or h.blad() != b: return true
			var hangt: Array = b.get("_planken").keys().filter(func(n: String) -> bool: return b.get("_planken")[n].hangt)
			op_zijn_bladzij(h, ["haak"] + hangt, wat)
			var t: Node2D = b.get("toneel")
			gelijk(roundf(t.position.y + 330.0 * t.scale.y), float(maat.y), wat + ": het perron staat op de onderrand")
			for n: String in ["deel_half", "uur1"]: waar(b.get("_planken")[n].size.y >= 56.0, "%s: %s is groot" % [wat, n])
			return false
		waar(await speel(b, 1, kijk), wat)
		gelijk(uit.size() and uit[0]["uit"] == "goed", true, wat)
		net()

## Een plankje over de vouw naar het bord, en weer terug; en midden in het leggen draaien.
func test_liggend_slepen_en_draaien() -> void:
	var b := await open({"opgaven": VAST}, {}, LIGGEND[0])
	await speel(b, 0, leggen)
	var sleep := func(van: Vector2, naar: Vector2) -> void:
		vinger(van, true)
		for i in range(1, 9):
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.position = van.lerp(naar, i / 8.0)
			e.global_position = e.position
			_vp.push_input(e, true)
			await beelden(1)
		vinger(naar, false)
		await beelden(2)
	await sleep.call(midden("deel_half"), midden("haak_a"))
	gelijk(spel_ligt(b), ["half", 0], "van rechts naar links over de vouw")
	await sleep.call(midden("deel_over"), Hoofd.rechts.get_center() + Vector2(0, -200))
	gelijk(spel_ligt(b), ["half", 0], "wie op zijn eigen bladzij blijft hangt niet")
	for maat: Vector2i in [Vector2i(480, 640), LIGGEND[1], Vector2i(360, 640), LIGGEND[0]]:
		await draai(maat)
		past(h, "gedraaid naar %s" % maat)
		gelijk(spel_ligt(b), ["half", 0], "het plankje hangt er nog")
		var k := midden("deel_half")
		waar(b.call("_haken")[0].has_point(k - (b as Control).global_position), "%s: en wel aan het bord" % maat)
	await sleep.call(midden("deel_half"), midden("uur1"))
	gelijk(spel_ligt(b), ["", 0], "en terug naar de werkbank")
	waar(await speel(b), "en dan rijdt de laatste trein")
	net()

func spel_ligt(b: Node) -> Array: return [b.get("ligt")["deel"], b.get("ligt")["uur"]]
