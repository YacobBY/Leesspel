# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Klein leven en weer: klopt leven.json met het beeld, en is het rustig, nooit in de weg en netjes weer weg?

const STAPPEN := ["beeld", "lus", "wacht", "draai", "kijk", "geluid", "deeltjes", "spat", "zeg", "keer", "kies", "kom", "loop", "hup", "vlieg", "dwaal", "drijf",
	"volg", "weg", "schud", "spring", "klim", "valt", "hoog", "dut", "zak", "val", "wijs"]

func _data() -> Dictionary: return Platen._json(Leven.REGELS)

## Een plek met Leven erop, waar de proef zelf de tijd vooruit zet.
func _plek(plek: String, g := {}) -> Array:
	var h := await hoofd()
	Staat.boek = {}
	await h.ga("wereld", {"plek": plek, "speler": "hond@speler", "maatje": "muis@komma", "leven": []}.merged(g))
	var l: Leven = h.scherm._leven
	Hoofd.rust = false
	l.set_process(false)
	l.weer.set_process(false)
	return [h, l]

func _loop_door(l: Leven, s: float, dt := 0.05) -> void:
	for i in int(s / dt):
		if l.wereld._ballon != null:                         # in een proef loopt de klok van een ballonnetje niet
			l.wereld._ballon.free()
			l.wereld._ballon = null
		l._process(dt)
		l.weer._process(dt)

func _alle_stappen(rij: Array, doe: Callable) -> void:
	for st: Array in rij:
		doe.call(st)
		if st[0] == "keer": _alle_stappen(st[2], doe)
		elif st[0] == "kies": for k: Array in st.slice(1): _alle_stappen(k, doe)

func test_de_regels_kloppen_met_het_beeld() -> void:
	var d := _data()
	var namen := {}
	var plekken := Platen.plekken()
	for n: String in d["soorten"]:
		var s: Dictionary = d["soorten"][n]
		for h: String in (s.get("loop", []) as Array) + s.get("vlieg", ["vliegA", "vliegB"] if s.has("vlieg_ms") else []) + s.get("volgt", {}).values() + ([s.get("rust", "rust")] if s.has("loop") or s.has("hup") else []):
			waar(Platen.heeft("leven", ("%s#%s" if s.get("ding", false) else "%s/%s/0") % [s["plaat"], h]), "%s heeft geen plaat voor %s" % [n, h])
	for r: Dictionary in d["regels"]:
		var id: String = r["id"]
		waar(not namen.has(id), id + " staat er twee keer")
		namen[id] = true
		waar(r.has("wie") != r.has("soort"), id + ": een wie of een soort")
		var soorten: Array = [] if r.has("wie") else r["soort"] if r["soort"] is Array else [r["soort"]]
		for q: Array in r.get("erbij", []): soorten = soorten + [q[0]]
		for s: String in soorten: waar(d["soorten"].has(s), "%s: soort %s" % [id, s])
		for p: String in r.get("waar", {}).get("plek", []) + r.get("waar", {}).get("niet", []): waar(plekken.has(p), "%s: plek %s" % [id, p])
		for g: String in r.get("waar", {}).get("grond", []): waar(Leven.LETTERS.has(g), "%s: grond %s" % [id, g])
		for j: String in r.get("wanneer", {}).get("jaar", []): waar(j in ["lente", "zomer", "herfst", "winter"], "%s: jaargetijde %s" % [id, j])
		for w: String in r.get("wanneer", {}).get("weer", []): waar(w in ["droog", "regen", "sneeuw", "mist", "blad", "na_regen", "alle"], "%s: weer %s" % [id, w])
		if r.get("wanneer", {}).has("na"): waar(d["regels"].any(func(q: Dictionary) -> bool: return q["id"] == r["wanneer"]["na"]), id + ": na wat?")
		_alle_stappen(r["doet"] + r.get("schrik", []) + r.get("tik", []), func(st: Array) -> void:
			waar(st[0] in STAPPEN, "%s: stap %s" % [id, st[0]])
			if st[0] == "zeg": waar(str(st[1]).split(" ").size() <= 12 and not "ë" in st[1] and not "ï" in st[1], "%s: '%s' is te lang of te moeilijk" % [id, st[1]])
			for h: String in ([st[1]] if st[0] == "beeld" else st[1] if st[0] == "lus" else []):
				if r.has("wie"): waar(Platen.heeft("dieren", "muis@komma/%s/0" % h) or Platen.heeft("dieren", "muis@komma/%sA/0" % h), "%s: Komma kent %s niet" % [id, h])
				else: for s: String in soorten.slice(0, soorten.size() - r.get("erbij", []).size()):
					waar(Platen.heeft("leven", ("%s#%s" if d["soorten"][s].get("ding", false) else "%s/%s/0") % [d["soorten"][s]["plaat"], h]), "%s: %s kent %s niet" % [id, s, h]))

func test_elke_plek_heeft_een_kaart_van_de_grond() -> void:
	var g := Platen._json(Leven.GROND)
	for id: String in Platen.plekken():
		waar(g["plekken"].has(id), "%s staat niet in leven_grond.json (bak.sh leven_grond)" % id)
		if not g["plekken"].has(id): continue
		var maat: Array = Platen.plek(id)["maat"]
		gelijk(g["plekken"][id]["grond"].size(), int(maat[1]) / int(g["vak"]), id + " hoog")
		gelijk(g["plekken"][id]["grond"][0].length(), int(maat[0]) / int(g["vak"]), id + " breed")
	for id: String in _data()["punten"]: waar(Platen.plekken().has(id), "punten: plek %s" % id)

## Elke regel hoort ergens te kunnen: anders ziet geen kind hem ooit.
func test_elke_regel_kan_ergens() -> void:
	var over := {}
	for r: Dictionary in _data()["regels"]: if not r.has("wie"): over[r["id"]] = r
	for id: String in Platen.plekken():
		if over.is_empty(): break
		var hl := await _plek(id)
		var l: Leven = hl[1]
		for rid: String in over.keys():
			var r: Dictionary = over[rid]
			var w: Dictionary = r.get("wanneer", {})
			l._jaar = w["jaar"][0] if w.has("jaar") else "zomer"
			l.weer._doet = "" if not w.has("weer") or w["weer"][0] in ["droog", "na_regen", "alle"] else w["weer"][0]
			l.wereld.avond = bool(w.get("avond", false))
			Weer._nat_ms = Time.get_ticks_msec() if w.has("weer") and w["weer"][0] == "na_regen" else -1000000
			if w.has("na"): Staat.boek["leven"] = {"gezien": {w["na"]: 1}, "waar": {w["na"]: id if r["waar"].get("daar", false) else "ergens"}}
			Staat.verhaal = {"aflevering": "aflevering%d" % maxi(2, int(w.get("vanaf", 2)))}
			if not l.mag(r): continue
			for i in 6: if over.has(rid) and l._start(r): over.erase(rid)
			while not l._bezig.is_empty(): l._ruim(l._bezig[0])
		l.weer._doet = ""
		Weer._nat_ms = -1000000
		ruim_op()
	gelijk(over.keys(), [], "nergens plaats voor")

func test_hoogstens_twee_en_niets_tijdens_een_gesprek() -> void:
	var hl := await _plek("markt")
	var l: Leven = hl[1]
	var meest := 0
	var ooit := {}
	for i in 1600:
		_loop_door(l, 0.1)
		meest = maxi(meest, l._bezig.size())
		for w: Leven.Wezen in l._bezig: ooit[w.regel["id"]] = true
	waar(meest <= Leven.MEEST, "er zijn er %d tegelijk" % meest)
	waar(ooit.size() >= 4, "in bijna drie minuten maar %s" % [ooit.keys()])
	hl[0].leg_op("ouder")
	var voor := l._bezig.map(func(w: Leven.Wezen) -> String: return w.regel["id"])
	_loop_door(l, 40.0)
	waar(l._bezig.all(func(w: Leven.Wezen) -> bool: return w.regel["id"] in voor and w.dier == null), "er begon iets onder een blad: %s" % [l.stand()])
	waar(l.weer.rustig, "het weer is dan rustig")
	ruim_op()

func test_met_rust_gebeurt_er_niets() -> void:
	var h := await hoofd()
	await h.ga("wereld", {"plek": "markt"})
	await beelden(4)
	gelijk(h.scherm._leven._bezig.size(), 0, "met rust")
	await h.ga("wereld", {"plek": "molen", "leven": false})
	waar(h.scherm._leven == null, "leven: false zet alles uit")
	ruim_op()

func test_een_mus_schrikt_en_vliegt_weg() -> void:
	var hl := await _plek("molen")
	var l: Leven = hl[1]
	for i in 9: if l._bezig.is_empty(): l.speel("mus_pikt")
	gelijk(l._bezig.size(), 1, "er is plaats voor een mus")
	_loop_door(l, 3.0)
	var w: Leven.Wezen = l._bezig[0]
	var n: Node2D = l.wereld.dier("speler")
	n.voxel = Platen.van_plek(l.plek, w.p + Vector2(20, 2))
	n._plaats()
	n._loopt = true
	_loop_door(l, 0.3)
	waar(w.geschrokken, "wie vlak langs komt laat hem schrikken")
	_loop_door(l, 4.0)
	n._loopt = false
	waar(not w in l._bezig, "en dan is hij weg")
	ruim_op()

func test_een_tik_op_een_beestje_en_niet_ernaast() -> void:
	var hl := await _plek("molen")
	var l: Leven = hl[1]
	for i in 9: if l._bezig.is_empty(): l.speel("slak")
	l._over = 999.0
	_loop_door(l, 1.0)
	var w: Leven.Wezen = l._bezig[0]
	waar(not l.tik(w.p + Vector2(60, -60)), "ernaast is ernaast")
	waar(l.tik(w.p - Vector2(0, 6)), "de slak zelf")
	_loop_door(l, 0.2)
	gelijk(w.houding, "weg", "hij kruipt in zijn huisje")
	_loop_door(l, 6.0)
	waar(w in l._bezig and not w.tikt, "en gaat daarna verder")
	ruim_op()

func test_komma_laat_los_als_het_kind_iets_wil() -> void:
	var hl := await _plek("molen")
	var l: Leven = hl[1]
	var m: Node2D = l.wereld.dier("maatje")
	waar(l.speel("komma_klimt"), "Komma heeft niets te doen")
	_loop_door(l, 2.2)
	waar(l._bezig[0].lucht.y < -8.0, "hij zit op je rug: %s" % l._bezig[0].lucht)
	l.wereld._nieuw("loop")
	_loop_door(l, 0.1)
	gelijk(l._bezig.size(), 0, "meteen los")
	gelijk(m.houding, "", "zijn houding is weer van hemzelf")
	waar(m._schaduw.visible, "zijn schaduw is terug")
	m.houding = "slaapt"
	waar(not l.speel("komma_niest"), "houdt het verhaal hem vast, dan blijft Leven van hem af")
	ruim_op()

func test_een_grapje_groeit_door() -> void:
	var hl := await _plek("haven")
	var l: Leven = hl[1]
	Staat.verhaal = {"aflevering": "aflevering2"}
	var paal: Dictionary = l._data["regels"].filter(func(r: Dictionary) -> bool: return r["id"] == "hoed_paal")[0]
	waar(not l.mag(paal), "nog geen hoed gezien")
	Staat.boek["leven"] = {"gezien": {"hoed_waait": 1}, "waar": {"hoed_waait": "haven"}}
	waar(not l.mag(paal), "niet waar hij net voorbij waaide")
	Staat.boek["leven"]["waar"]["hoed_waait"] = "markt"
	waar(l.mag(paal), "ergens anders ligt hij op een paal")
	l._leg_vast()
	gelijk(l._bezig.size(), 1, "daar ligt hij dan meteen")
	gelijk(l._tel(), 0, "en hij telt niet mee")
	gelijk(Leven.gezien("hoed_paal"), 0, "nog niet echt gezien")
	_loop_door(l, 4.0)
	gelijk([Leven.gezien("hoed_paal"), Staat.boek["leven"]["waar"]["hoed_paal"]], [1, "haven"], "nu wel, en dit is zijn plek")
	Staat.boek["leven"]["waar"]["hoed_paal"] = "vijver"
	waar(not l.mag(paal), "hij ligt maar op een plek tegelijk")
	Staat.boek["leven"]["waar"]["hoed_paal"] = "haven"
	Staat.verhaal = {"aflevering": "aflevering3"}
	while not l._bezig.is_empty(): l._ruim(l._bezig[0])
	l._leg_vast()
	gelijk(l._bezig.map(func(w: Leven.Wezen) -> String: return w.regel["id"]), ["hoed_nest"], "vanaf aflevering 3 woont er op die paal een mus in")
	Staat.boek["leven"] = "stuk"
	gelijk(Leven.gezien("hoed_waait"), 0, "een kapot boek is een leeg boek")
	ruim_op()

func test_in_het_verhaal_slaapt_de_wind() -> void:
	var hl := await _plek("markt")
	var l: Leven = hl[1]
	Staat.verhaal = {"aflevering": "aflevering1"}
	waar(not l._waait(), "de wind is weg")
	Staat.zet("wind_terug")
	waar(l._waait(), "en weer terug")
	ruim_op()

func test_regen_geeft_plassen_en_daarna_een_regenboog() -> void:
	var hl := await _plek("vijver", {"weer": "regen"})
	var l: Leven = hl[1]
	l.weer._straks = ""
	_loop_door(l, 14.0)
	gelijk(l.weer.nu(), "regen", "het regent")
	waar(l.weer.plassen.size() >= 2, "plassen")
	waar(not l.weer.plas_bij(l.weer.plassen[0]["p"]).is_empty(), "je kunt erin staan")
	waar(l.weer._los.size() <= Weer.SPATTEN + 4, "niet te veel spatten: %d" % l.weer._los.size())
	l.zet_weer("", 1.0)
	_loop_door(l, 9.0)
	gelijk(l.weer.nu(), "na_regen", "het is net droog")
	waar(not l.weer._boog.is_empty() and l.weer._lagen.is_empty(), "een regenboog, en geen druppels meer")
	gelijk(l.wereld._toneel.modulate, Color.WHITE, "het licht is weer gewoon")
	Weer._nat_ms = -1000000
	Weer._was = ""
	ruim_op()

func test_plassen_liggen_vast_en_op_de_grond() -> void:
	for id: String in ["markt", "molen", "station", "strand", "kermis"]:
		var hl := await _plek(id)
		var a: Array = hl[1].kies_plassen()
		gelijk(str(a), str(hl[1].kies_plassen()), id + ": steeds dezelfde plassen")
		waar(a.size() >= 2, "%s: %d plassen" % [id, a.size()])
		ruim_op()

func _tikbaar(plek: String) -> Array:
	var d: Dictionary = Platen._json("res://verhaal/aflevering1/aflevering.json")["dingen"]
	return d.keys().filter(func(k: String) -> bool: return k.get_slice("/", 0) == plek).map(func(k: String) -> String: return k.get_slice("/", 1))

## Wie de kat, de hoed of de spin aantikt moet die krijgen, en geen uitgang of ander grapje.
func test_op_een_punt_ligt_niets_anders() -> void:
	for id: String in _data()["punten"]:
		var hl := await _plek(id, {"tikbaar": _tikbaar(id), "speler": "", "maatje": ""})
		var l: Leven = hl[1]
		for soort: String in ["raam", "paal", "draad"]:
			for q: Array in l.punt(soort):
				for af: Vector2 in ([Vector2(0, -3), Vector2(0, -9)] if soort != "draad" else [Vector2(0, 26), Vector2(0, 38)]):
					l.wereld._cam = clampf(q[0] - 135.0, 0.0, l.plek["maat"][0] - 270.0)
					l.wereld._zet_camera()
					var p := Vector2(q[0], q[1]) + af
					var doel: String = l.wereld._wat(l.wereld._naar_scherm(Rect2(p, Vector2.ZERO)).position)
					waar(doel == "" or soort != "raam" and doel.begins_with("ding:") and l._wijkt(doel, p), "%s %s %s ligt op %s" % [id, soort, p, doel])
		ruim_op()

func test_een_beestje_voor_een_grapje_maar_niet_voor_een_pijl() -> void:
	var hl := await _plek("bijenwei")
	var l: Leven = hl[1]
	var w: Object = l.wereld
	waar(l.speel("slak", Vector2(110, 252)), "een slak midden op een klikgrapje")
	_loop_door(l, 1.0)
	waar(not l.tik(Vector2(95, 236), "ding:vat"), "ernaast is het grapje")
	waar(l.tik(Vector2(110, 246), "ding:vat"), "op de slak zelf is het de slak")
	var s: Leven.Wezen = l._bezig[0]
	for i in 4: l.tik(Vector2(110, 246), "ding:vat")
	_loop_door(l, 0.1)
	gelijk(s.rij.filter(func(st: Array) -> bool: return st[0] == "klaar").size(), 1, "vijf keer tikken is een keer schrikken, geen vijf: %s" % [s.rij])
	waar(not l.tik(Vector2(110, 246), "dier:bol"), "een dier gaat voor")
	w.gegevens["tikbaar"] = Array(["vat"], TYPE_STRING, "", null)      # zo geeft de aflevering ze
	w.gegevens["ongelezen"] = ["bord"]
	l._open(Rect2(0, 0, 9, 9), 200.0)
	waar(not l.tik(Vector2(110, 246), "ding:vat"), "en wat het verhaal nodig heeft ook")
	var id: String = w._pijlen.keys()[0]
	waar(not l.tik(w._pijlen[id].get_meta("px"), "uitgang:" + id), "en een pijl")
	ruim_op()

## De eendenstoet, de egels en de eekhoorn lopen om je dier heen, ook als het er net voor gaat staan.
func test_wie_dwars_loopt_loopt_om_je_dier_heen() -> void:
	var gelopen := 0
	for id: String in ["molen", "strand", "kermis", "openplek", "station"]:
		var hl := await _plek(id)
		var l: Leven = hl[1]
		for regel: String in ["eendenstoet", "egelfamilie", "eekhoorn_rent", "bladegel"]:
			if not l.speel(regel): continue
			gelopen += 1
			l._over = 999.0
			var w: Leven.Wezen = l._bezig[-1]
			var op := 0.0
			for i in 700:
				if i == 60:                                  # daar staat ineens je dier in de weg
					var n: Node2D = l.wereld.dier("speler")
					n.voxel = Platen.van_plek(l.plek, Vector2(clampf(w.p.x + (75.0 if w.kijkt == 0 else -75.0), l.cam() + 40.0, l.cam() + 230.0), w.p.y + 6.0))
					n._plaats()
				_loop_door(l, 0.05)
				if w.af or not w in l._bezig: break
				var allen: Array = [l._vlak_van(w)]
				for d: Dictionary in w.erbij: allen.append(Rect2(d["s"].position + d["s"].offset, d["s"].texture.get_size()))
				for d: Node2D in l.wereld._dieren.values(): if allen.any(func(r: Rect2) -> bool: return d.vlak().grow_individual(-7, -6, -7, -4).intersects(r.grow(-3.0))): op += 0.05
			waar(op < 0.6, "%s op %s: %.1f s over een dier heen" % [regel, id, op])
			while not l._bezig.is_empty(): l._ruim(l._bezig[0])
		ruim_op()
	waar(gelopen >= 6, "er liepen er maar %d" % gelopen)

func test_wat_stilzit_houdt_de_rest_niet_tegen() -> void:
	var hl := await _plek("molen")
	var l: Leven = hl[1]
	for i in 9: if l._bezig.is_empty(): l.speel("slak")
	var ooit := {}
	for i in 900:
		_loop_door(l, 0.1)
		waar(l._tel(true) <= 1 and l._tel() <= Leven.MEEST, "%s" % [l.stand()])
		for w: Leven.Wezen in l._bezig: ooit[w.regel["id"]] = true
	waar(ooit.size() >= 4, "naast een slak gebeurt er in anderhalve minuut maar %s" % [ooit.keys()])
	ruim_op()

func test_zeldzaam_is_pas_gezien_als_het_te_zien_was() -> void:
	var hl := await _plek("vijver")
	var l: Leven = hl[1]
	l._bijzonder = true
	Staat.boek["leven"] = {"sinds": 30, "staat_klaar": true}
	_loop_door(l, 2.0)
	gelijk(l._bezig.filter(func(w: Leven.Wezen) -> bool: return w.regel.get("zeldzaam", false)).size(), 0, "eerst moet het kind even stilstaan")
	_loop_door(l, 3.0)
	var bijzonder := l._bezig.filter(func(w: Leven.Wezen) -> bool: return w.regel.get("zeldzaam", false))
	gelijk(bijzonder.size(), 1, "dan komt het")
	var id: String = bijzonder[0].regel["id"]
	gelijk([Leven.gezien(id), Staat.boek["leven"]["staat_klaar"]], [0, true], "loopt het kind nu weg, dan komt het op de volgende plek weer")
	for i in 60: if Leven.gezien(id) == 0: _loop_door(l, 0.5)
	gelijk([Leven.gezien(id), Staat.boek["leven"]["staat_klaar"], Staat.boek["leven"]["sinds"]], [1, false, 0], id + " is nu gezien")
	ruim_op()

func test_niemand_praat_door_een_zin_in_het_paneel_heen() -> void:
	var hl := await _plek("markt")
	var l: Leven = hl[1]
	l._stil = 60.0
	var potlood: Dictionary = l._data["regels"].filter(func(r: Dictionary) -> bool: return r["id"] == "komma_potlood")[0]
	waar(l.mag(potlood), "anders mag het")
	var p := Paneel.new()
	l.wereld.hang_op(p)
	p.zet_tekst("Een emmer. Hij ruikt naar vis.", "komma")
	waar(not l._mag_praten() and not l.mag(potlood), "eerst mag het kind dat uitlezen")
	p.zet_tekst("")
	waar(l.mag(potlood), "en daarna weer wel")
	ruim_op()

func test_binnen_leeft_het_ook() -> void:
	for id: String in Platen.plekken():
		if not Platen.plek(id).get("binnen", false): continue
		var hl := await _plek(id)
		var l: Leven = hl[1]
		var kan: Array = l._data["regels"].filter(func(r: Dictionary) -> bool: return not r.has("wie") and not r.get("zeldzaam", false) and l.mag(r))
		waar(kan.size() >= (1 if id == "zolder" else 3), "%s: %s" % [id, kan.map(func(r: Dictionary) -> String: return r["id"])])
		ruim_op()

## De regenboog staat in een vrij stuk lucht, en de sneeuwtop kent geen regen.
func test_de_regenboog_past_in_de_lucht() -> void:
	for id: String in _data()["punten"]:
		var b: Array = _data()["punten"][id].get("boog", [])
		if b.is_empty(): continue
		var lucht: Array = Platen._json(Leven.GROND)["plekken"][id]["lucht"]
		var vrij := 0
		for g in 31:
			var p := Vector2(b[0], b[1]) + Vector2.from_angle(-PI * g / 30.0) * 68.0
			var k := int(p.x) / 2
			if k < 0 or k >= lucht.size() or p.y < lucht[k]: vrij += 1
		waar(vrij >= 16, "%s: maar %d van de 31 stukjes boog zijn te zien" % [id, vrij])
	var hl := await _plek("sneeuwtop")
	Weer._nat_ms = Time.get_ticks_msec()
	gelijk(hl[1].weer.nu(), "droog", "op de sneeuwtop is het nooit na de regen")
	Weer._nat_ms = -1000000
	ruim_op()
