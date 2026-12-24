# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De praatlijn: de zeven kwalen, alle uitkomsten van de vier spelen, en het hele spel nagespeeld op het scherm.
const Regels := preload("res://schermen/praatlijn/regels.gd")

static func spelen() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/aflevering2/aflevering.json"))["spelen"]

func _in(id: String) -> Dictionary:
	return spelen()[id]["in"]

func _zegt(id: String, rijtje: Array, nr := 0) -> String:
	return Regels.stuur(_in(id), _in(id)["zinnen"][nr], rijtje)["tekst"]

func _toon(id: String, rijtje: Array) -> String:
	var i := _in(id)
	var u := Regels.stuur(i, i["zinnen"][0], rijtje)
	var v: Array = i.get("vooraf", []).filter(func(r: Dictionary) -> bool: return Regels.klopt(r["als"], u["merk"])).map(func(r: Dictionary) -> String: return r["toon"])
	return "+".join(v + [u["regel"]["toon"]])

func test_kwalen() -> void:
	gelijk(Regels.zin(_in("lijn_terug")["zinnen"][0]), "Rijd de trein een stukje terug.", "de zin")
	gelijk(Regels.zin(_in("lijn_lamp")["zinnen"][0]), "Doe één lamp van de trein aan.", "de zin van de lamp")
	for q: Array in [["flap", "Gooi een stok naar beneden."], ["olifant", "Gooi de bal naar beneden, maar liever niet."], ["dommel", "Gooi de bal."], ["roest", "Gooi de bal naar beneden, tot aan de maan."],
			["bol", "Gooi een koek naar beneden."], ["knol", "Gooi de bal naar beneden, en nog een keer."], ["dons", "Kuiken, gooi de bal naar beneden."]]: gelijk(_zegt("lijn_boomhut", [q[0]]), q[1], q[0])
	gelijk(_zegt("lijn_vrij", ["dommel"], 3), "Tel de veren.", "Soes zonder staart: het laatste stuk dat er is")
	gelijk(_zegt("lijn_vrij", ["knol"], 5), "Trek de mand drie keer omhoog.", "Knol telt er een bij")

func test_wat_veranderde() -> void:
	var z := Regels.begin(_in("lijn_terug")["zinnen"][0])
	var kijk := func(d: String) -> String:
		var n := Regels.door(z, d)
		var a := Regels.anders(z, n)
		return " ".join(range(a.size()).filter(func(i: int) -> bool: return a[i]).map(func(i: int) -> String: return Regels.woorden(n)[i][0]))
	gelijk(kijk.call("flap"), "een stok", "Flap")
	gelijk(kijk.call("knol"), "twee stukjes", "Knol")
	gelijk(kijk.call("dons"), "Kuiken,", "Dons: de kleine letter telt niet mee")
	gelijk(kijk.call("olifant"), "maar liever niet.", "Ebbe: de komma voor hem telt niet mee")
	gelijk(kijk.call("dommel"), "", "Soes maakt er niets bij")
	gelijk(Regels.weg(z, Regels.door(z, "dommel")), "terug", "... maar er viel wel iets weg")
	var e := Regels.door(z, "olifant")
	gelijk(Regels.weg(e, Regels.door(e, "dommel")), "maar liever niet", "en na Ebbe valt precies dat weg")
	gelijk(Regels.merken(Regels.door(e, "dommel")), "[]", "zodat de zin heel is")

## De tabel uit de bouwtekening (hoofdstuk 6): elk rijtje, wat Rem hoort en wat er te zien is.
const TERUG := {
	"olifant dommel": ["Rijd de trein een stukje terug.", "terug_1"], "dommel olifant": ["Rijd de trein een stukje, maar liever niet.", "niets"],
	"flap olifant": ["Rijd een stok een stukje terug, maar liever niet.", "niets"], "knol olifant": ["Rijd de trein twee stukjes terug, maar liever niet.", "niets"],
	"dons olifant": ["Kuiken, rijd de trein een stukje terug, maar liever niet.", "kuiken+niets"], "flap knol": ["Rijd een stok twee stukjes terug.", "stok_terug"],
	"flap dons": ["Kuiken, rijd een stok een stukje terug.", "kuiken+stok_terug"], "flap dommel": ["Rijd een stok een stukje.", "stok_vooruit"],
	"knol dommel": ["Rijd de trein twee stukjes.", "bots"], "dons dommel": ["Kuiken, rijd de trein een stukje.", "kuiken+bots"], "knol dons": ["Kuiken, rijd de trein twee stukjes terug.", "kuiken+tunnel"]}
const LAMP := {
	"olifant dommel": ["Doe één lamp van de trein aan.", "lamp_1"], "dommel olifant": ["Doe één lamp van de trein, maar liever niet.", "niets"],
	"flap olifant": ["Doe één lamp van een stok aan, maar liever niet.", "niets"], "knol olifant": ["Doe twee lampen van de trein aan, maar liever niet.", "niets"],
	"dons olifant": ["Kuiken, doe één lamp van de trein aan, maar liever niet.", "kuiken+niets"], "flap knol": ["Doe twee lampen van een stok aan.", "stoklamp"],
	"flap dons": ["Kuiken, doe één lamp van een stok aan.", "kuiken+stoklamp"], "flap dommel": ["Doe één lamp van een stok.", "stok_kaal"],
	"knol dommel": ["Doe twee lampen van de trein.", "eraf"], "dons dommel": ["Kuiken, doe één lamp van de trein.", "kuiken+eraf"], "knol dons": ["Kuiken, doe twee lampen van de trein aan.", "kuiken+fel"]}

func test_tabel() -> void:
	for q: Array in [["lijn_terug", TERUG], ["lijn_lamp", LAMP]]:
		var uitkomst := {}
		for r: Array in Regels.rijtjes(_in(q[0])):
			var t := _zegt(q[0], r)
			uitkomst[t] = true
			var naam := " ".join(r)
			var ook := "%s %s" % [r[1], r[0]]
			var hoort: Array = q[1].get(naam, q[1].get(ook, []))
			gelijk([t, _toon(q[0], r)], hoort, "%s via %s" % [q[0], naam])
		gelijk(uitkomst.size(), 11, q[0] + ": uitkomsten")
		gelijk(Regels.rijtjes(_in(q[0])).size(), 20, q[0] + ": rijtjes")
		gelijk(Regels.goede(_in(q[0])), [["olifant", "dommel"]], q[0] + ": een goed rijtje")

func test_boomhut() -> void:
	for q: Array in [["flap", "stok"], ["olifant", "houdt"], ["dommel", "omhoog"], ["roest", "maan"]]: gelijk(_toon("lijn_boomhut", [q[0]]), q[1], q[0])
	gelijk(Regels.stuur(_in("lijn_boomhut"), _in("lijn_boomhut")["zinnen"][0], ["roest"])["regel"]["onthoud"], "maan", "de bal bij de maan wordt onthouden")

func test_vrij() -> void:
	var i := _in("lijn_vrij")
	var er := {}
	for z: Dictionary in i["zinnen"]: for d: String in i["dieren"]:
		var u := Regels.stuur(i, z, [d])
		er[u["tekst"]] = true
		gelijk(u["merk"], [Regels.KWAAL[d]], "%s via %s" % [z["id"], d])
		waar(u["regel"]["zeg"].size() == 1, "%s via %s: Tjilp zegt er iets van" % [z["id"], d])
	gelijk(er.size(), 84, "vierentachtig verschillende zinnen")

func test_keur() -> void:
	for id: String in spelen(): if spelen()[id].get("vorm") == "praatlijn": gelijk(Regels.keur(_in(id)), "[]", id)
	var kapot := func(f: Callable) -> bool:
		var i := _in("lijn_terug").duplicate(true)
		f.call(i)
		return not Regels.keur(i).is_empty()
	waar(kapot.call(func(i: Dictionary) -> void: i["dieren"] = ["flap", "knol", "dons"]), "zonder Ebbe en Soes is er geen oplossing")
	waar(kapot.call(func(i: Dictionary) -> void: i["doet"] = i["doet"].slice(0, 2)), "een rijtje zonder regel")
	waar(kapot.call(func(i: Dictionary) -> void: i["doet"][0]["toon"] = "vliegt"), "een toon die er niet is")
	waar(kapot.call(func(i: Dictionary) -> void: i["zinnen"][0].erase("meer")), "een tal zonder meer")
	waar(kapot.call(func(i: Dictionary) -> void: i["dieren"][0] = "beer"), "een dier zonder kwaal")

## Alle zinnen naar tmp/spel/, voor gereedschap/spel/toets_e4.mjs.
func test_teksten() -> void:
	for id: String in spelen():
		if spelen()[id].get("vorm") != "praatlijn": continue
		var t := Regels.teksten(_in(id))
		waar(t.size() > 8, id + ": teksten")
		for q: Array in t: waar(q[0] in ["kind", "dier"] and str(q[1]) != "" and not "{" in str(q[1]), "%s: %s" % [id, q])

## Een plaat die er niet is geeft alleen een waarschuwing, en dan speelt het kind op een leeg toneel. Daarom hier elke naam die de code kan vragen.
func test_platen() -> void:
	var namen: Array = ["paal", "blik", "stronk", "hoorn", "pijl", "loc", "wagon", "lamp_los", "lamp_los_aan", "bal", "stok", "koek", "maan", "ster", "kop/leeg"]
	for q: Array in [["bobbel", 3], ["woordblad", 3], ["blaadje", 6], ["stoom", 3], ["boom", 2], ["kruin", 3], ["raam", 2], ["kuiken", 2], ["lamp1", 2], ["lamp2", 2]]:
		for i: int in q[1]: namen.append("%s/%d" % [q[0], i])
	for d in Regels.DIEREN:
		namen.append("kwaal/" + Regels.KWAAL[d])
		for i in 3: namen.append("kop/%s/%d" % [d, i])
	for h: String in ["luister", "nietsA", "nietsB", "rijdtA", "rijdtB", "hoogA", "hoogB", "kijktA", "kijktB", "schroefA", "schroefB", "legt"]: namen.append("rem/" + h)
	for z: Dictionary in _in("lijn_vrij")["zinnen"]: namen.append("ding/" + str(z["id"]).get_slice("_", 2))
	for n: String in namen: waar(Platen.heeft("lijn", n), "plaat lijn " + n)
	for a: String in Regels.LUISTERT: waar(ResourceLoader.exists("res://beeld/lijn.%s.png" % a), "achtergrond " + a)
	waar(Platen.heeft("dieren", "das/rust/3"), "Rem zelf")

# ------------------------------------------------------------------ op het scherm

var _uit := {}
var _standen: Array = []

func _open(id: String, maat := Vector2i(360, 640), stand := {}) -> Scherm:
	var h := await hoofd(maat)
	_uit = {}
	_standen = []
	var sp: Dictionary = spelen()[id]
	var b := h.leg_op("praatlijn", {"id": id, "in": sp["in"], "vrij": sp.get("vrij", false), "hints": sp.get("hints", []).map(preload("res://schermen/gesprek/gesprek.gd").regel), "stand": stand, "speler": "hond@speler", "maatje": "muis@komma"})
	b.klaar.connect(func(u: Dictionary) -> void: _uit = u)
	b.connect("bewaar", func(s: Dictionary) -> void: _standen.append(s))
	await beelden(3)
	return b

## Een echte vinger op een vlak met deze naam.
func _tik(naam: String) -> bool:
	var k: Dictionary = Hoofd.nu.stand()["knoppen"]
	if not k.has(naam):
		fout("geen vlak '%s'; wel %s" % [naam, k.keys()])
		return false
	var r: Array = k[naam]
	if minf(r[2], r[3]) < 43.9 and not naam.begins_with("woord"): fout("vlak '%s' is te klein: %s" % [naam, r])
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = Vector2(r[0] + r[2] * 0.5, r[1] + r[3] * 0.5)
		e.global_position = e.position
		Hoofd.nu.get_viewport().push_input(e, true)
		await beelden(1)
	await beelden(2)
	return true

func _doe(stap: Dictionary) -> bool:
	if stap.has("tik"): return await _tik(stap["tik"])
	if stap.has("lees"):
		var s: SpelStrook = Hoofd.nu.blad().get("strook")
		if s.leest(): lees_zin(s.ronde, int(stap["lees"]) - 1)
		await beelden(3)
	return true

func test_oplossing_op_het_scherm() -> void:
	for id: String in ["lijn_boomhut", "lijn_terug", "lijn_lamp", "lijn_vrij"]:
		await _open(id)
		var h := Hoofd.nu
		past(h, id)
		for stap: Dictionary in Regels.los_op(_in(id)):
			if not await _doe(stap):
				fout("%s: vastgelopen bij %s, stand %s" % [id, stap, h.stand().get("spel")])
				break
		await beelden(4)
		gelijk(_uit, {"uit": "goed"}, id)
		ruim_op()

## Alleen op zet(): zo speelt de automatische speler hem, zonder iets van de vorm te weten. Eerst een paar stappen omweg.
func test_zet_en_omweg() -> void:
	for id: String in ["lijn_boomhut", "lijn_terug", "lijn_lamp"]:
		for eerst: int in [0, 1, 3, 9]:
			var b := await _open(id, Vector2i(360, 780))
			var over := eerst
			for i in 120:
				if not _uit.is_empty() or not is_instance_valid(b): break
				var om: Dictionary = b.call("omweg") if over > 0 else {}
				if not om.is_empty(): over -= 1
				var stap: Dictionary = om if not om.is_empty() else b.call("zet")
				if stap.is_empty(): await beelden(1)
				elif not await _doe(stap): break
			gelijk(_uit.get("uit"), "goed", "%s na %d stappen omweg" % [id, eerst])
			ruim_op()

## Elk rijtje op het echte toneel: wat er in de ballonnen staat, en dat alles daarna weer staat zoals het stond.
func test_elk_rijtje_op_het_toneel() -> void:
	for id: String in ["lijn_terug", "lijn_lamp"]:
		var b := await _open(id)
		for n in _in(id)["begin"].size(): await _tik("verder")
		await _doe({"lees": 1})
		for r: Array in Regels.rijtjes(_in(id)):
			if Regels.stuur(_in(id), _in(id)["zinnen"][0], r)["regel"].has("uit"): continue
			for i in 2:
				while true:
					var t: String = Regels.tik(b.stand()["spel"]["palen"], r)
					if t == "stuur": break
					if not await _tik(t): return
			gelijk(b.stand()["spel"]["palen"], r, id + ": op de palen")
			await _tik("stuur")
			var gezien: Array = []
			for k in 12:
				if b.stand()["spel"]["deel"] == "zet" and b.stand()["spel"]["zet"].get("tik") != "verder": break          # na drie keer zegt het maatje er iets van
				if b.stand()["spel"]["deel"] == "wolk": gezien.append(b.stand()["tekst"])
				await _tik("verder")
			var u := Regels.stuur(_in(id), _in(id)["zinnen"][0], r)
			gelijk(gezien.slice(0, 2), u["zinnen"].slice(1).map(Regels.tekst), "%s: ballonnen" % " ".join(r))
			gelijk(b.stand()["spel"]["deel"], "zet", "%s: het kind mag weer" % " ".join(r))
			var rem: Node2D = b.get("toneel").get("rem")
			waar(rem.visible and rem.houding == "rust" and rem.position == b.get("toneel").get_script().get_script_constant_map()["PLEK"], "%s: Rem staat weer op zijn plek" % " ".join(r))
			gelijk(b.get("toneel").get("_rij"), 0.0, "%s: de trein ook" % " ".join(r))
		waar(b.get("bank").get("gezien").size() == 5, "van elk dier is de kwaal nu bekend")
		ruim_op()

func test_maan_en_vol() -> void:
	var b := await _open("lijn_boomhut")
	for s: Dictionary in Regels.los_op(_in("lijn_boomhut")).slice(0, 8): await _doe(s)      # tot en met de lege paal
	gelijk(b.stand()["spel"]["deel"], "zet", "nu mogen de koppen")
	for d: String in ["roest", "flap"]:
		await _tik("kop_" + d)
		gelijk(b.stand()["spel"]["palen"], [d], "op de enige paal lost de een de ander af")
		await _tik("stuur")
		for i in 2: await _tik("verder")
		if d == "roest": await _tik("verder")
	await _tik("verder")
	await beelden(3)
	gelijk(_uit, {"uit": "maan"}, "de bal bleef bij de maan")
	ruim_op()
	b = await _open("lijn_terug")
	for i in 2: await _tik("verder")
	await _doe({"lees": 1})
	await _tik("stuur")
	gelijk(b.stand().get("tekst"), _in("lijn_terug")["leeg"]["zeg"][0][3], "nog een paal leeg: het maatje zegt het")
	await _tik("verder")
	await _tik("stuur")
	gelijk(b.stand().get("tekst"), _in("lijn_terug")["leeg"]["zeg"][-1][3], "tik je nog eens op het blikje, dan zegt hij het weer")
	await _tik("verder")
	gelijk(b.stand()["spel"]["deel"], "zet", "en je kunt gewoon verder")
	for d: String in ["flap", "knol", "dons"]: await _tik("kop_" + d)
	gelijk(b.stand()["spel"]["palen"], ["flap", "knol"], "een derde past er niet bij")
	gelijk(b.stand().get("tekst"), _in("lijn_terug")["vol"]["zeg"][0][3], "en het maatje zegt hoe je wisselt")
	await _tik("verder")
	await _tik("kop_flap")
	gelijk(b.stand()["spel"]["palen"], ["", "knol"], "nog een tik haalt hem weg")
	ruim_op()

## Slepen: een kop naar een paal, en twee op palen ruilen.
func test_slepen() -> void:
	var b := await _open("lijn_terug")
	for i in 2: await _tik("verder")
	await _doe({"lees": 1})
	for q: Array in [["kop_dons", "paal2", ["", "dons"]], ["kop_flap", "paal1", ["flap", "dons"]], ["paal1", "paal2", ["dons", "flap"]], ["kop_knol", "paal2", ["dons", "knol"]], ["paal1", "kop_flap", ["", "knol"]]]:
		await _sleep(q[0], q[1])
		gelijk(b.stand()["spel"]["palen"], q[2], "van %s naar %s" % [q[0], q[1]])
	ruim_op()

func _sleep(van: String, naar: String) -> void:
	var k: Dictionary = Hoofd.nu.stand()["knoppen"]
	var m := func(n: String) -> Vector2: return Vector2(k[n][0] + k[n][2] * 0.5, k[n][1] + k[n][3] * 0.5)
	for i in 8:
		var e: InputEventMouse = InputEventMouseMotion.new() if i in range(1, 7) else InputEventMouseButton.new()
		if e is InputEventMouseButton:
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = i == 0
		else: e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.position = (m.call(van) as Vector2).lerp(m.call(naar), clampf(i / 6.0, 0.0, 1.0))
		e.global_position = e.position
		Hoofd.nu.get_viewport().push_input(e, true)
		await beelden(1)

func test_hints() -> void:
	var b := await _open("lijn_terug")
	for i in 2: await _tik("verder")
	await _doe({"lees": 1})
	for i in 3:
		await _tik("hint")
		gelijk(b.stand().get("tekst"), spelen()["lijn_terug"]["hints"][i][3], "hint %d" % (i + 1))
		await _tik("verder")
	await beelden(4)
	gelijk(b.stand()["spel"]["palen"], ["olifant", "dommel"], "bij de derde zet het maatje ze neer")
	ruim_op()

func test_weg_en_terug() -> void:
	var b := await _open("lijn_terug")
	for i in 2: await _tik("verder")
	await _doe({"lees": 1})
	for t: String in ["kop_flap", "kop_dommel", "stuur"]: await _tik(t)
	for i in 12: if b.stand()["spel"]["deel"] != "zet": await _tik("verder")
	gelijk(_standen.size(), 4, "bewaren na het lezen, na elk dier op een paal, en na elke poging")
	var st: Dictionary = JSON.parse_string(JSON.stringify(_standen[-1]))
	await _tik("weg")
	gelijk(_uit, {"weg": true}, "weg mag altijd")
	ruim_op()
	b = await _open("lijn_terug", Vector2i(360, 640), st)
	gelijk(b.stand()["spel"]["deel"], "zet", "de zin zit nog in het blikje: niet nog eens lezen")
	gelijk(b.get("bank").get("gezien"), ["flap", "dommel"], "en wat je zag weet je nog")
	gelijk(b.stand()["spel"]["palen"], ["flap", "dommel"], "wie op een paal stond staat er weer")
	for t: String in ["paal1", "kop_olifant", "stuur", "verder", "verder", "verder"]: await _tik(t)
	await beelden(3)
	gelijk(_uit, {"uit": "goed"}, "en dan lukt het")
	ruim_op()

func test_weg_voor_het_sturen() -> void:
	var b := await _open("lijn_terug")
	for i in 2: await _tik("verder")
	await _doe({"lees": 1})
	await _tik("kop_flap")
	var st: Dictionary = JSON.parse_string(JSON.stringify(_standen[-1]))
	await _tik("weg")
	ruim_op()
	b = await _open("lijn_terug", Vector2i(360, 640), st)
	gelijk([b.stand()["spel"]["deel"], b.stand()["spel"]["palen"]], ["zet", ["flap", ""]], "de zin zit nog in het blikje en Flap staat nog op zijn paal, ook al was er nog niets gestuurd")
	ruim_op()

func test_kleur_van_de_herfst() -> void:
	var b := await _open("lijn_terug")
	waar(b.get("toneel").get("_verf") == null, "zonder gekozen kleur blijft het blad zoals het gebakken is")
	ruim_op()
	for vel: String in ["lijn", "lijn.perron", "lijn.boomhut"]: waar(Platen._textuur("res://beeld/%s.blad.png" % vel) != null and Platen._textuur("res://beeld/%s.blad.png" % vel).get_size() == Platen._textuur("res://beeld/%s.png" % vel).get_size(), "het masker van %s past erop" % vel)

func test_maten() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(412, 915), Vector2i(480, 640), Vector2i(1138, 640)]:
		for id: String in ["lijn_vrij", "lijn_terug"]:
			var b := await _open(id, maat)
			for i in _in(id).get("begin", []).size(): await _tik("verder")
			await _doe({"lees": 1})
			past(Hoofd.nu, "%s op %s" % [id, maat])
			var k: Dictionary = Hoofd.nu.stand()["knoppen"]
			for n: String in k: waar(minf(k[n][2], k[n][3]) >= 43.9, "%s op %s: %s is %s" % [id, maat, n, k[n]])
			for i in 3: if k.has("paal%d" % i) and k.has("stuur"): waar(not Rect2(k["stuur"][0], k["stuur"][1], k["stuur"][2], k["stuur"][3]).intersects(Rect2(k["paal%d" % i][0], k["paal%d" % i][1], k["paal%d" % i][2], k["paal%d" % i][3])), "%s: paal %d en het blikje overlappen" % [maat, i])
			ruim_op()

# ------------------------------------------------------------------ liggend: het opengeslagen boek

const LIGGEND := [Vector2i(852, 640), Vector2i(1280, 720)]
const LINKS := ["stuur", "paal"]

## Het toneel is de hele linkerbladzij, de koppen en de ballonnen liggen rechts, en de oplossing komt tot het eind.
func test_liggend() -> void:
	for maat: Vector2i in LIGGEND:
		for id: String in ["lijn_boomhut", "lijn_terug", "lijn_vrij"]:
			var b := await _open(id, maat)
			var naam := "%s op %s" % [id, maat]
			var t: Node2D = b.get("toneel")
			var beeld := Rect2(t.position, Vector2(405, 452) * t.scale)
			waar(beeld.grow(0.6).encloses(Rect2(Vector2.ZERO, b.size)), "%s: het toneel vult de linkerbladzij: %s van %s" % [naam, beeld, b.size])
			for i in 160:
				if not _uit.is_empty() or not is_instance_valid(b): break
				op_zijn_bladzij(Hoofd.nu, LINKS, naam)
				var w: Variant = b.get("_wolk")
				if w != null and is_instance_valid(w): waar(Hoofd.rechts.encloses((w as Control).get_global_rect()) and w.links, "%s: de ballon van een dier staat rechts en wijst naar links" % naam)
				var stap: Dictionary = b.call("zet")
				if stap.is_empty(): await beelden(1)
				elif not await _doe(stap): break
			gelijk(_uit.get("uit"), "goed", naam)
			ruim_op()

## Slepen over de vouw, en midden in het spel draaien.
func test_liggend_slepen_en_draaien() -> void:
	var b := await _open("lijn_terug", LIGGEND[0])
	for i in 2: await _tik("verder")
	await _doe({"lees": 1})
	for q: Array in [["kop_dons", "paal2", ["", "dons"]], ["kop_flap", "paal1", ["flap", "dons"]], ["paal1", "paal2", ["dons", "flap"]], ["paal1", "kop_flap", ["", "flap"]]]:
		await _sleep(q[0], q[1])
		gelijk(b.stand()["spel"]["palen"], q[2], "van %s naar %s" % [q[0], q[1]])
	gelijk((b.get("toneel").get("vlucht") as Node2D).get_child_count(), 0, "er blijft niets boven de vouw hangen")
	for maat: Vector2i in [Vector2i(480, 640), LIGGEND[1], Vector2i(360, 780), LIGGEND[0]]:
		await draai(maat)
		past(Hoofd.nu, "gedraaid naar %s" % maat)
		gelijk(b.stand()["spel"]["palen"], ["", "flap"], "en alles staat er nog")
		if Hoofd.boek: op_zijn_bladzij(Hoofd.nu, LINKS, "gedraaid naar %s" % maat)
	for t: String in ["paal2", "kop_olifant", "kop_dommel", "stuur"]: await _tik(t)
	await draai(Vector2i(480, 640))
	past(Hoofd.nu, "gedraaid met een ballon")
	waar(not (b.get("_wolk") as Ballon).links, "staand wijst de ballon weer omlaag")
	for i in 3: await _tik("verder")
	await beelden(3)
	gelijk(_uit, {"uit": "goed"}, "en het komt goed")
	ruim_op()
