# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het moeras in aflevering 5, eindelijk open. Droog: de thee staat laag, langs de kant ligt gebarsten modder, de theepot trok zijn muts omlaag tegen de vallende post en het koor is weg.
## Onder de muts is de pot veel hoger dan je dacht: daar staat het regenrijm op zijn buik.
const M := preload("res://erbij5/_modellen.gd")
const Moeras := preload("res://plekken/moeras/modellen.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const WIT: Array = Palet.WITHOUT

const WEG := ["koor"]
const LEVEND := ["potbuik", "pompon", "reiger5", "draadje5"]
const REGELS := {"alle": {"bomen": []}}

static func tabel() -> Dictionary:
	return M.tabel().merged({"hut5": hut5, "bladen": bladen, "lelies": lelies, "pompon": pompon, "potbuik": potbuik, "reiger5": reiger5, "kopje5": kopje5, "natte_poten": natte_poten, "blad_komma": func(p := {}): return load("res://erbij5/wagon.gd").blad_komma(p)})

const HUT := [207, 198]
const BLAD := [119, 286]                      ## hier houdt Komma zijn blad open: vlak naast hem
static func bouw(e) -> void:
	var h: Vector2 = e.v(HUT[0], HUT[1])
	# --- de theepot
	var vormen: Array = [["hut_laag", "hut5", {"stand": "laag"}]]
	for k in range(1, 5): vormen.append(["hut_laag#%d" % k, "hut5", {"stand": "laag", "beeld": k}])
	for k in 5: vormen.append(["hut_rafel#%d" % k, "hut5", {"stand": "rafel", "beeld": k}])
	for k in 3: vormen.append(["hut_niest#%d" % k, "hut5", {"stand": "niest", "beeld": k}])
	for k in 6: vormen.append(["hut_kaal" + ("" if k == 0 else "#%d" % k), "hut5", {"stand": "kaal", "beeld": k}])
	e.los("hut", vormen.filter(func(q): return not q[0].begins_with("hut_kaal")))        # die zie je alleen overdag
	e.los("hut", vormen.filter(func(q): return q[0].begins_with("hut_kaal")), {"gloed": true})
	e.ding("natte_poten", [["natte_poten", "natte_poten"]], h.x, h.y, {"d": 1, "schaduw": false, "als": ["niet", "rijm_goed"]})
	e.ding("pompon", [["pompon", "pompon"]], h.x, h.y, {"d": 2, "schaduw": false, "als": ["en", "muts_af", ["lot", "muts", "draad"]]})
	e.ding("potbuik", [["potbuik", "potbuik", {"stand": "steen"}], ["potbuik_gat", "potbuik", {"stand": "gat"}], ["potbuik_gloeit#0", "potbuik", {"stand": "gloeit", "beeld": 0}], ["potbuik_gloeit#1", "potbuik", {"stand": "gloeit", "beeld": 1}],
		["potbuik_gloeit#2", "potbuik", {"stand": "gloeit", "beeld": 2}]], h.x, h.y, {"atlas": "dal5", "d": 3, "schaduw": false, "gloed": true, "als": "muts_af"})
	# --- het water: waar het koor hoort
	var b: Vector2 = e.v(244, 240)
	e.ding("bladen", [["bladen", "bladen"]], b.x, b.y, {"y": -3, "d": -8, "schaduw": false, "vlak": [194, 228, 76, 48]})
	var l: Vector2 = e.v(243, 287)
	e.ding("lelies", [["lelies", "lelies"]], l.x, l.y, {"atlas": "dal5", "y": -3, "d": -6, "schaduw": false, "vlak": [208, 276, 62, 33]})
	var m: Vector2 = e.v(BLAD[0], BLAD[1])                                       # Komma houdt zijn blad naast de steen (gewoon is het er niet)
	e.ding("blad_komma", range(5).map(func(n): return ["blad_komma#%d" % n, "blad_komma", {"beeld": n}]), m.x, m.y, {"schaduw": false, "d": 60, "vlak": [BLAD[0] - 22, BLAD[1] - 48, 44, 48], "als": ["later"]})
	for n in 5: if e.platen.afl5.has("blad_komma#%d" % n): e.platen.afl5["blad_komma#%d@avond" % n] = _schemer(e.platen.afl5["blad_komma#%d" % n], Vector3(0.96, 0.92, 0.98))
	if e.dingen[-1].id == "blad_komma": e.dingen[-1]["avond"] = "blad_komma#0@avond"
	if e.jaar == "lente": for n: String in ["blad", "stuk", "heel"]: e.platen.afl5["prent/" + n] = load("res://erbij5/wagon.gd").prent(n)          # hetzelfde groot in beeld
	# --- los spul
	var q: Vector2 = e.v(244, 182)
	e.ding("brievenhoop", M.hoop(), q.x + 12, q.y + 12, {"y": 12, "d": 24, "schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x + 12, q.y + 12, 12, [["brievenpap", "brievenpap"]])
	q = e.v(112, 266)
	e.teken("draadje", [["draadje#0", _draadje(e, 0)], ["draadje#1", _draadje(e, 1)]], {"x": h.x, "z": h.y, "d": 6, "lus": 2, "ms": 420, "vlak": [134, 178, 34, 44], "als": ["en", ["lot", "muts", "draad"], ["niet", "draad_gepakt"], ["niet", "muts_af"]]})
	e.teken("krul", [["krul#0", _krul(e, 0)], ["krul#1", _krul(e, 1)]], {"x": h.x, "z": h.y, "d": 30, "lus": 2, "ms": 900, "vlak": [196, 172, 34, 34], "als": ["niet", "muts_af"]})
	e.teken("veer", [["veer", _veer(e, 113, 263)]], {"x": q.x, "z": q.y, "vlak": [96, 246, 34, 34], "als": "veer_ligt"})
	e.teken("woldraad", [["woldraad_moeras", _woldraad(e)]], {"als": ["en", "muts_af", ["lot", "muts", "draad"]]})
	e.teken("muts_wilg", [["muts_wilg", _muts_wilg(e, 0)], ["muts_wilg#1", _muts_wilg(e, 1)]], {"x": e.v(41, 130).x, "z": e.v(41, 130).y, "d": 60, "vlak": [10, 52, 74, 76], "als": ["en", "muts_af", ["lot", "muts", "kriebel"]]})
	for n in ["muts_wilg", "muts_wilg#1"]: if e.platen.afl5.has(n): e.platen.afl5[n + "@avond"] = _schemer(e.platen.afl5[n])
	if e.dingen[-1].id == "muts_wilg": e.dingen[-1]["avond"] = "muts_wilg@avond"
	e.teken("natte_rand", [["natte_rand", _modder(e)]], {"als": ["niet", "rijm_goed"]})
	e.los("kopje", [["kopje_brief", "kopje5"]])
	e.los("reiger", [["reiger_sok#0", "reiger5", {"beeld": 0}], ["reiger_sok#1", "reiger5", {"beeld": 1}], ["reiger_veer#0", "reiger5", {"beeld": 2}], ["reiger_veer#1", "reiger5", {"beeld": 3}]])
	# --- klein leven (voor elke plek): een brief die valt, en een die als een vogel landt en openklapt
	e.los_op(q.x, q.y, 0, range(3).map(func(k): return ["brief_valt#%d" % k, "briefje", {"beeld": k}]) + range(5).map(func(k): return ["brief_vogel#%d" % k, "briefje", {"beeld": 3 + k}]))
	# --- het koord: strak naar Piep, en later met een bordje
	e.teken("", [["koord_strak", _koord_strak(e)], ["koordbord", _koordbord(e, 0)], ["koordbord#1", _koordbord(e, 1)], ["koordbord#2", _koordbord(e, 2)]], {"x": e.v(139, 200).x, "z": e.v(139, 200).y, "atlas": "dal5"})
	# --- het koor zelf (platen van FIGUREN)
	e.van("kikkers", "boem", ["boem/zit#0"], b.x, b.y, {"y": -2, "d": 0, "vlak": [224, 204, 42, 40], "als": "boem_thuis"})
	e.los_op(b.x + 14, b.y + 1, -2, [["brief_stoep", "brief_stoep"]])
	e.van("afl5", "fanbrief", ["brief_stoep"], b.x + 14, b.y + 1, {"y": -2, "d": 6, "vlak": [246, 236, 24, 30], "als": ["en", "wijsje_klaar", ["niet", "proef_klaar"]]})      # post voor het koor zelf
	q = e.v(212, 258)
	e.van("kikkers", "hik", ["hik/zit#0"], q.x, q.y, {"y": -2, "d": 0, "vlak": [194, 228, 36, 34], "als": "hik_thuis"})
	q = e.v(139, 99)
	e.van("kikkers", "piep", ["piep/hangt#0", "piep/hangt#1", "piep/hangt#2", "piep/hangt#1"], e.v(139, 200).x, e.v(139, 200).y, {"y": 53, "d": 905, "ms": 420, "vlak": [122, 90, 36, 42]})
	e.van("kikkers", "piep_zit", ["piep/knop@r#0"], l.x, l.y, {"y": -2, "d": 2, "vlak": [226, 256, 36, 36], "als": "piep_geland"})

static func gegevens() -> Dictionary:
	return {
		"verstop_weg": ["bij_kikkers"],
		"niet_samen": ["piep_zit", "muts_wilg", "potbuik", "pompon"],
		"toestanden": {
			"hut": [{"als": "muts_af", "beeld": "hut_kaal"}, {"beeld": "hut_laag"}],
			"potbuik": [{"als": "steen_erin", "beeld": "potbuik_gloeit", "lus": true}, {"beeld": "potbuik"}],
			"brievenhoop": [{"als": "rijm_goed", "beeld": "brievenpap"}, {"beeld": "brievenhoop"}],
			"koord": [{"als": "slot_klaar", "beeld": "koordbord"}, {"als": ["en", "piep_geland", ["niet", "klik_klaar"]], "beeld": "koord_strak"}],
			"blad_komma": [{"beeld": ""}],
			"kopje": [{"als": ["niet", "rijm_goed"], "beeld": "kopje_brief"}]},
		"grapjes": [
			# de pad heeft zijn huis dichtgetrokken; de derde keer wil hij de muts weer omhoog, en die wil niet
			{"id": "hut", "ding": "hut", "vlak": [146, 66, 122, 158], "als": ["niet", "muts_af"], "geluid": "klop", "zin": "Het regende post. Ik trok de muts omlaag.",
				"doet": [{"wacht": 250}, {"geluid": "deur"}, {"beeld": "hut_laag#1", "ms": 700}, {"beeld": "hut_laag#2", "ms": 1900}, {"beeld": "hut_laag#1", "ms": 260}, {"geluid": "deur_dicht"}, {"beeld": "hut_laag", "ms": 100}],
				"derde_zin": "Nu zit hij klem. Ik trok te hard.",
				"derde": [{"beeld": "hut_laag#1", "ms": 300}, {"beeld": "hut_laag#3", "ms": 420}, {"geluid": "touw"}, {"beeld": "hut_laag#4", "ms": 420}, {"beeld": "hut_laag#3", "ms": 300}, {"geluid": "touw"}, {"beeld": "hut_laag#4", "ms": 500}, {"schud": 2}, {"geluid": "boing"}, {"beeld": "hut_laag#2", "ms": 1300}, {"beeld": "hut_laag#1", "ms": 200}, {"beeld": "hut_laag", "ms": 100}]},
			{"id": "hut", "ding": "hut", "vlak": [146, 66, 122, 158], "als": "muts_af", "geluid": "klop", "zin": "Mmm! Het moeras smaakt goed.",
				"doet": [{"wacht": 250}, {"geluid": "deur"}, {"beeld": "hut_kaal#1", "ms": 350}, {"beeld": "hut_kaal#2", "ms": 600}, {"beeld": "hut_kaal#3", "ms": 600}, {"geluid": "slurp"}, {"beeld": "hut_kaal#4", "ms": 900}, {"beeld": "hut_kaal#5", "ms": 900}, {"beeld": "hut_kaal#2", "ms": 400}, {"geluid": "deur_dicht"}, {"beeld": "hut_kaal#1", "ms": 250}, {"beeld": "hut_kaal", "ms": 100}]},
			# bij het wisselen van been zie je dat het ene been een sok aan heeft
			{"id": "reiger", "ding": "reiger", "geluid": "zwiep", "zin": "Wat kijk je? Het is een warme sok.",
				"doet": [{"beeld": "reiger_sok#0", "ms": 500}, {"geluid": "zwiep"}, {"beeld": "reiger_sok#1", "ms": 1900}, {"geluid": "zwiep"}, {"beeld": "reiger#1", "ms": 400}, {"beeld": "reiger#0", "ms": 100}],
				"derde": [{"beeld": "reiger_sok#0", "ms": 300}, {"geluid": "schuiffluit_op"}, {"beeld": "reiger#3", "ms": 800}, {"beeld": "reiger#4", "ms": 500}, {"geluid": "schuiffluit_neer"}, {"schuif": [0, 22], "ms": 240}, {"geluid": "plons"}, {"beeld": "reiger#5", "ms": 10}, {"schuif": [0, -22], "ms": 10}, {"deeltjes": "druppel"}, {"wacht": 280}, {"beeld": "reiger#6", "ms": 1100}, {"geluid": "vleugels"}, {"beeld": "reiger_veer#0", "ms": 500}, {"beeld": "reiger_veer#1", "ms": 500}, {"beeld": "reiger#0", "ms": 100}]},
			M.hoopgrap(),
			{"id": "koord_hang", "ding": "koord", "vlak": [122, 60, 34, 32], "als": ["niet", "piep_geland"], "geluid": "touw", "zin": "Niet trekken! Ik hang eraan!", "doet": [{"beeld": "koord#1", "ms": 200}, {"geluid": "boing"}, {"beeld": "koord#0", "ms": 160}, {"schud": 2}]},
			# voor het verhaal: alleen met ["grapje", ...]; bij een tik komt een van de twee hierboven
			{"id": "hut_klem", "ding": "hut", "geluid": "touw", "zin": "Nu zit hij klem. Ik trok te hard.", "doet": [{"beeld": "hut_laag#3", "ms": 420}, {"beeld": "hut_laag#4", "ms": 420}, {"geluid": "touw"}, {"beeld": "hut_laag#3", "ms": 300}, {"beeld": "hut_laag#4", "ms": 500}, {"geluid": "boing"}, {"beeld": "hut_laag#2", "ms": 1300}, {"beeld": "hut_laag#1", "ms": 200}, {"beeld": "hut_laag", "ms": 100}]},
			# de eerste keer durft hij niet: de nies gaat weer weg
			{"id": "hut_haa", "ding": "hut", "geluid": "snuif", "zin": "Ha… ha… Nee. Hij is weg.", "doet": [{"schud": 1}, {"beeld": "hut_niest#0", "ms": 900}, {"schud": 1}, {"beeld": "hut_laag", "ms": 200}, {"geluid": "snuif"}, {"beeld": "hut_niest#0", "ms": 1200}, {"geluid": "zucht"}, {"beeld": "hut_laag", "ms": 100}]},
			{"id": "hut_durft", "ding": "hut", "geluid": "deur", "zin": "Hij durft niet. Hij is bang voor zijn deksel.", "doet": [{"beeld": "hut_laag#1", "ms": 500}, {"beeld": "hut_laag#2", "ms": 2100}, {"beeld": "hut_laag#1", "ms": 260}, {"geluid": "deur_dicht"}, {"beeld": "hut_laag", "ms": 100}]},
			{"id": "reiger_dank", "ding": "reiger", "geluid": "zwiep", "zin": "Mooi. Nog iets zachter, dan is het stil.", "doet": [{"beeld": "reiger#1", "ms": 700}, {"beeld": "reiger_sok#1", "ms": 1500}, {"geluid": "zwiep"}, {"beeld": "reiger#1", "ms": 400}, {"beeld": "reiger#0", "ms": 100}]},
			{"id": "hut_huis", "ding": "hut", "geluid": "deur", "zin": "Gezondheid. O, dat was mijn huis.", "doet": PAD_KIJKT},
			{"id": "hut_draad", "ding": "hut", "geluid": "deur", "zin": "Mijn huis is nu een bol wol. De pompon bleef over.", "doet": PAD_KIJKT},
			{"id": "hut_dak", "ding": "hut", "geluid": "druppel", "zin": "Die is nu mijn dak. Het lekt wel.", "doet": [{"beeld": "hut_kaal#3", "ms": 700}, {"deeltjes": "druppel"}, {"beeld": "hut_kaal#5", "ms": 1500}, {"beeld": "hut_kaal#1", "ms": 250}, {"beeld": "hut_kaal", "ms": 100}]}]}

const PAD_KIJKT := [{"beeld": "hut_kaal#1", "ms": 500}, {"beeld": "hut_kaal#2", "ms": 1900}, {"beeld": "hut_kaal#1", "ms": 300}, {"geluid": "deur_dicht"}, {"beeld": "hut_kaal", "ms": 100}]

const STANDEN := [
	{"naam": "droog, Piep hangt", "beeld": {"hut": "hut_laag", "kopje": "kopje_brief"}, "met": ["natte_poten", "natte_rand", "brievenhoop", "draadje", "krul"],
		"dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "het koor is thuis", "beeld": {"hut": "hut_kaal", "kopje": "kopje_brief", "koord": "koord_strak"}, "weg": ["piep"], "met": ["natte_poten", "natte_rand", "brievenhoop", "boem", "hik", "piep_zit", "potbuik", "pompon", "woldraad"],
		"dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "regen, met de gast", "avond": true, "nat": true, "beeld": {"hut": "hut_kaal", "koord": "koord_strak", "potbuik": "potbuik_gloeit#1", "brievenhoop": "brievenpap", "blad_komma": "blad_komma#4"}, "weg": ["piep"], "met": ["blad_komma", "boem", "hik", "piep_zit", "potbuik", "brievenhoop", "muts_wilg"],
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast", "juichA"]]},
	{"naam": "de ochtend erna", "beeld": {"hut": "hut_kaal", "koord": "koordbord", "piep_zit": "piep/zit#0"}, "weg": ["piep"], "met": ["boem", "hik", "piep_zit", "potbuik", "muts_wilg"],
		"dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]

# ------------------------------------------------------------------ de theepot, hoger dan je dacht

const HOOG := 40                                   ## zo hoog is de pot zelf; tot 23 is hij wat je altijd al zag
const HEL := 0.13

static func _straal(h: float) -> float:
	var r := Moeras._potstraal(h)
	if h > 12.0: r = lerpf(r, 14.0, clampf((h - 12.0) / 6.0, 0.0, 1.0))
	if h > 30.0: r = 14.0 - pow((h - 30.0) / 10.0, 1.8) * 4.6
	return r

## Waar een voxel van de pot terechtkomt als de pot een beetje naar zijn tuit helt.
static func _hel(x: int, h: int, z: int, hel: float) -> Vector3i:
	var s := Vector2(cos(Moeras.TUIT), sin(Moeras.TUIT))
	var a := x + roundi(hel * s.x * h)
	var b := z + roundi(hel * s.y * h)
	return Vector3i(a, h - roundi(hel * 0.6 * (a * s.x + b * s.y)) + Moeras.DEK + 1, b)

## stand: laag (0 dicht, 1 de deur op een kier, 2 de pad, 3 en 4 hij sjort aan de muts), rafel (0 tot 4: de muts loopt van onder af leeg), niest (0 hap adem, 1 hatsjoe, 2 daar gaat de muts),
## kaal (zonder muts; 0 dicht, 1 kier, 2 tot 5 de pad met zijn kopje).
static func hut5(p := {}):
	var stand: String = p.stand
	var k: int = p.get("beeld", 0)
	var v: Array = []
	Moeras._onderstel(v)
	var deur: int = mini(k, 2) if stand == "laag" else (k if stand == "kaal" else 0)
	var pot: Array = []
	_pot5(pot, deur)
	var hel: float = [0.02, 0.24, 0.16][k] if stand == "niest" else HEL
	match stand:
		"laag": _muts5(pot, {"op": 3 if k == 4 else 0, "bol": 0.7 if k == 3 else 0.0})
		"rafel": _muts5(pot, {"van": 13 + k * 6, "op": -roundi(1.5 * k)})
		"niest": if k < 2: _muts5(pot, {"op": 9 * k, "bol": 1.6 - 1.6 * k})
	# wat onder de muts zit teken je niet: de pot helt net iets anders en zou er dan doorheen steken
	var tot: int = {"laag": 22, "rafel": [22, 22, 24, 28, 33][mini(k, 4)], "niest": 22 if k < 2 else 99}.get(stand, 99)
	pot = pot.filter(func(q): return q["y"] < tot or q.has("muts") or Vector2(q["x"], q["z"]).length() > 16.2)
	for q in pot:
		var w := _hel(q["x"], q["y"], q["z"], hel)
		q["x"] = w.x
		q["y"] = w.y
		q["z"] = w.z
	v.append_array(pot)
	if stand == "niest" and k == 2:                     # de muts vliegt omhoog, scheef, al half weg naar de wilg
		var los: Array = []
		_muts5(los, {})
		for q in los:
			var y: int = q["y"]
			var x: int = q["x"] + roundi((y - 10) * 0.35)
			var z: int = q["z"] - roundi((y - 10) * 0.35)
			v.append({"x": x + 4, "y": y + Moeras.DEK + 30 + roundi((q["z"] - q["x"]) * 0.3), "z": z - 4, "k": q["k"]})
	var ogen: Array = []
	if deur == 1: ogen = [[Vector3(4, Moeras.DEK + 12, 18), "stipgroot", 3, false]]
	elif deur >= 2:
		var bij := Vector3i(3, Moeras.DEK + 1, 13) if deur == 2 and stand == "kaal" else Vector3i(4, Moeras.DEK, 18)
		var pad := Moeras._pad(2 if stand == "laag" else deur)
		if k in [3, 4] and stand == "laag":               # met twee pootjes aan de rand van de muts
			for z in [-4, 4]: Vorm.tak(pad, Vector3(2, 5, z * 1.2), Vector3(0, 17 + (3 if k == 4 else 0), z), 0.7, Color("#C2CF80"))
		Moeras._erbij(v, pad, bij.x, bij.y, bij.z, 3)
		for z in [-3, 3]: ogen.append([Vector3(bij.x + z, bij.y + 12, bij.z + 4), "snoezig" if deur == 5 or k in [3, 4] and stand == "laag" else "midden", 3, z < 0])
	if deur == 1: ogen = []
	var pl: Art.Plaat = Moeras._met_ogen(v, ogen)
	if deur == 1: pl = _oogjes(pl)
	if stand == "rafel": pl = _loper(pl, k)
	if stand == "niest" and k == 1: pl = _hatsjoe(pl)
	return pl

## Twee oogjes in de kier van de deur.
static func _oogjes(pl: Art.Plaat) -> Art.Plaat:
	var q := _op_pot(Moeras.DEUR - 0.10, 11.0, 0.0)
	for dx in [0, 4]:
		for a in 3:
			for b in 3:
				var x: int = q.x - pl.dx + dx + a - 3
				var y: int = q.y - pl.dy + b
				if x >= 0 and y >= 0 and x < pl.img.get_width() and y < pl.img.get_height(): pl.img.set_pixel(x, y, M.OOG if a == 0 and b == 1 or a == 1 and b == 1 else Color("#FFFDF6"))
	return pl

## De pot: zoals altijd tot hoogte 23 (deur, raam als een citroen, tuit, oor), en daarboven een ronde buik, schouders en een deksel met een koperen rand.
static func _pot5(v: Array, k: int) -> void:
	var oud: Array = []
	Moeras._pot(oud, k)
	for q in oud:
		if q["y"] < 12 or q.has("tuit") or Vector2(q["x"], q["z"]).length() > 15.6: v.append(q)         # onderkant, tuit en oor
	var verf: Array = Palet.BLAUW
	for h in range(12, HOOG):
		var r := _straal(h)
		for x in range(-16, 17):
			for z in range(-16, 17):
				var d := Vector2(x, z).length()
				if d > r + 0.2 or d < r - (2.6 if h < HOOG - 2 else 20.0): continue
				var a := atan2(z, x)
				var u := (a + PI) * 14.0
				var c: Color = verf[2].lerp(verf[1], 0.75 if floori(u / 5.0) % 2 else 0.35)
				if posmod(floori(u), 5) == 0: c = verf[2].lerp(verf[3], 0.35)
				if h in [19, 20, 37, 38]: c = Palet.HERFST[2 if h % 2 else 3]
				if h > 20 and h < 37: c = verf[1] if h in [21, 36] else verf[1].lerp(verf[2], 0.35 if (floori(u / 5.0) + h / 5) % 2 else 0.12)
				var ud: float = Moeras._hoekverschil(a, Moeras.DEUR) * 14.0
				var bd := Vector2(ud, maxf(0.0, h - 10.0)).length()
				if bd < 6.7: c = WIT[0] if bd >= 5.3 else Moeras._deur(ud, h, k)
				var ur: float = Moeras._hoekverschil(a, Moeras.RAAM) * 14.0
				var br := Vector2(ur, h - 11.5).length()
				if br < 5.7: c = WIT[0] if br >= 4.3 else (WIT[1] if absf(ur) < 0.6 or absf(h - 11.0) < 0.6 else (Palet.LICHT if h > 11 else Palet.LICHT_D))
				v.append({"x": x, "y": h, "z": z, "k": c})
	Vorm.cil(v, 0, HOOG, 0, 9.4, 1, Palet.HERFST[2])                       # het deksel
	Vorm.cil(v, 0, HOOG + 1, 0, 8.6, 2, verf[1])
	Vorm.cil(v, 0, HOOG + 3, 0, 6.2, 1, verf[1])
	Vorm.cil(v, 0, HOOG + 4, 0, 3.0, 1, verf[2])
	Vorm.ell(v, 0, HOOG + 6.4, 0, 2.2, 2.2, 2.2, Palet.HERFST[2], {"e": 2.2})

## De reuzenmuts, van de plank tot over het deksel. van: wat onder die hoogte zat is al uitgetrokken; op: zoveel omhoog; bol: opgeblazen.
static func _muts5(v: Array, o: Dictionary) -> void:
	var H: int = o.get("hoog", 49)
	var m0: float = 49.0 / H                                                      # de banen blijven op hun plaats in een lagere muts
	var s := Vector2(cos(Moeras.TUIT), sin(Moeras.TUIT))
	var van: int = o.get("van", 0)
	var op: int = o.get("op", 0)
	var top := Vector3.ZERO
	for h in range(van, H):
		var t := h / float(H)
		var r: float = 17.6 * pow(1.0 - pow(t, 3.6), 0.62) + float(o.get("bol", 0.0)) * sin(PI * t)
		if h > 4 and h < 34: r += 0.55 * sin(h * 0.95)                    # hij is naar beneden gestroopt: het breiwerk ligt in plooien
		if h < 3: r = 17.4
		var m := s * (pow(t, 5.0) * 5.0)
		for x in range(floori(m.x - r) - 1, ceili(m.x + r) + 2):
			for z in range(floori(m.y - r) - 1, ceili(m.y + r) + 2):
				var d := Vector2(x - m.x, z - m.y).length()
				if d > r + 0.2 or d < r - (3.4 if h < H - 6 else 9.0): continue
				var a := atan2(z - m.y, x - m.x)
				var boog := 99.0                                                # om de deur is hij opgetild, met de boord mee
				if h < 26 and not o.has("kaal"): boog = Vector2(Moeras._hoekverschil(a, Moeras.DEUR) * 15.0, maxf(0.0, h + op - 10.0)).length() if van == 0 else 99.0
				if boog < 7.6: continue
				var kol := floori((a + PI) / TAU * 34.0)
				var rib := kol % 2
				var c: Color = Moeras.MUTS[1 if rib else 0]
				if h < 4 or boog < 10.2 or van > 0 and h < van + 1: c = Palet.GEEL[4 if rib else 3]
				elif h == 4: c = Moeras.MUTS[2]
				elif roundi(h * m0) in [13, 14, 24, 33]: c = WIT[0]
				elif roundi(h * m0) in range(25, 33): c = Palet.ROZE[2].lerp(Palet.ROZE[3], 0.35 if rib else 0.0)
				if not (h < 4 or boog < 10.2) and sin(h * 0.95) < -0.75: c = c.darkened(0.07)
				v.append({"x": x, "y": h + op, "z": z, "k": c, "muts": 1})
		top = Vector3(m.x, h + op, m.y)
	if o.has("kaal"): return
	var n := v.size()
	Vorm.loof(v, top.x + s.x * 1.5, top.y + 2.5, top.z + s.y * 1.5, 4.4, 4.2, 4.4, [Palet.ROZE[1], Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]], {"zaad": 3, "ruw": 0.7})
	for i in range(n, v.size()): v[i]["muts"] = 1

## Een plek op de pot (hoek en hoogte) in pixels vanaf het voetpunt; uit = zoveel voxels ervoor.
static func _op_pot(a: float, h: float, uit := 0.4) -> Vector2i:
	var r := _straal(h) + uit
	var x := cos(a) * r
	var z := sin(a) * r
	var s := Vector2(cos(Moeras.TUIT), sin(Moeras.TUIT))
	x += HEL * s.x * h
	z += HEL * s.y * h
	var y := h - HEL * 0.6 * (x * s.x + z * s.y) + Moeras.DEK + 1.0
	return Vector2i(roundi((x - z) * 2.0), roundi(x + z - y * 2.0))

## Het rijm op de buik: twee regels van wit emaille en aan het eind van de tweede een losse steen. stand: steen, gat, gloeit (3 beeldjes).
static func potbuik(p := {}) -> Art.Plaat:
	var stand: String = p.stand
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(80, 98, false, Image.FORMAT_RGBA8)
	var o := Vector2i(40, 96)
	var gloeit := stand == "gloeit"
	for r: Array in [[33.0, [[1.50, 0.34], [1.06, 0.50], [0.46, 0.30]]], [26.6, [[1.50, 0.52], [0.88, 0.22]]]]:
		for w: Array in r[1]:
			var n := int(w[1] * 34.0)
			for i in n:
				var a: float = w[0] - w[1] * i / n
				var q := _op_pot(a, r[0]) + o
				var letter := i % 5 == 4                                      # een streepje van losse letters
				for dy in 4:
					if letter and dy != 3: continue
					var licht: bool = gloeit and posmod(i + int(r[0]) + k * 5, 15) < 6
					var c: Color = WIT[0] if dy < 3 else WIT[2]
					if gloeit: c = Palet.LICHT if licht else (WIT[0] if dy < 3 else Palet.LICHT_D)
					_zet(img, q.x, q.y + dy, Palet.BLAUW[4] if dy == 3 and not gloeit else c)
	# de windkrul: geschilderd op de voet van de pot (het begin stak onder de muts uit), achter het raam langs omhoog naar het vakje
	var kr: Color = Palet.LICHT_D if gloeit else Palet.BLAUW[4]
	_lijn(img, KRUL.map(func(w): return [w[0] - HUT[0] + o.x, w[1] - HUT[1] + o.y - 6]), 2, kr)
	# de losse steen in zijn vakje
	var st := _op_pot(0.36, 26.6) + o
	for y in range(-6, 8):
		for x in range(-9, 10):
			var d := pow(absf(x / 9.4), 3.2) + pow(absf((y - 0.5) / 6.8), 3.2)
			var h := roundi(-x * 0.16)                                          # mee met de ronding van de pot
			if d > 1.0: continue
			var c: Color = Palet.BLAUW[4] if d > 0.62 else Palet.STEEN[1]
			if stand == "gat" and d <= 0.62: c = Palet.BLAUW[5] if y < 0 or x < -5 else Palet.BLAUW[4].darkened(0.12)
			elif d <= 0.62:
				if y < -3: c = Palet.STEEN[0]
				elif y > 3 or x > 6: c = Palet.STEEN[2]
				if y in [0, 1] and absi(x) < 5 and x != 1: c = Palet.STEEN[5]
				if not gloeit and [x, y] in [[-6, -2], [-5, -2], [-4, -3], [-3, -3], [-2, -3], [-1, -2], [0, -2], [1, -3], [2, -4], [3, -4], [4, -3], [3, -2]]: c = Palet.BLAUW[3]
				if gloeit: c = [Color("#FFFDEB"), Palet.LICHT, Palet.LICHT_D][clampi(absi(y) / 3 + (1 if k == 0 else 0), 0, 2)] if not (y in [0, 1] and absi(x) < 5 and x != 1) else Palet.HERFST[4]
			elif gloeit: c = Palet.VUUR
			_zet(img, st.x + x, st.y + y + h, c)
	return Art.Plaat.new(img, -o.x, -o.y)

static func _zet(img: Image, x: int, y: int, k: Color) -> void: M._zet(img, x, y, k)

## De pompon die op het deksel bleef liggen.
static func pompon(_p := {}) -> Array:
	var v: Array = []
	var w := _hel(0, HOOG + 7, 0, HEL)
	Vorm.loof(v, w.x, w.y + 2, w.z, 4.6, 4.2, 4.6, [Palet.ROZE[1], Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]], {"zaad": 3, "ruw": 0.7})
	return v

## De draad die uit de muts loopt terwijl Flap rent.
static func _loper(pl: Art.Plaat, k: int) -> Art.Plaat:
	pl = Moeras._ruimte(pl, 70, 0, 4, 20)
	var q := _op_pot(1.9, [14.0, 19.0, 24.0, 28.5, 33.0][k], 3.5)
	M.wol(pl.img, [[q.x - pl.dx, q.y - pl.dy], [q.x - pl.dx - 14, q.y - pl.dy + 26 + k * 2], [-52 - pl.dx, 22 - pl.dy], [-100 - pl.dx, 46 - pl.dy]], 1.2 + k * 0.2)
	return pl

## HATSJOE: een wolk uit de tuit, met druppels.
static func _hatsjoe(pl: Art.Plaat) -> Art.Plaat:
	pl = Moeras._ruimte(pl, 46, 6, 0, 0)
	var o := Vector2(-58 - pl.dx, -58 - pl.dy)
	for q: Array in [[0, 0, 6.0], [-9, 1, 8.0], [-20, -1, 10.0], [-31, 4, 7.0], [-14, 9, 7.0], [-26, -9, 6.0]]:
		for y in range(-11, 12):
			for x in range(-11, 12):
				var d := Vector2(x, y).length()
				if d > q[2]: continue
				var px := int(o.x + q[0]) + x
				var py := int(o.y + q[1]) + y
				var c := Color.WHITE if y < q[2] * 0.25 else Color("#DCD6EA")
				if d > q[2] - 1.0 and px >= 0 and py >= 0 and px < pl.img.get_width() and py < pl.img.get_height() and pl.img.get_pixel(px, py).a > 0.5: continue
				_zet(pl.img, px, py, c)
	for q in [[-38, -10], [-42, 6], [-34, 16], [-24, 20], [-40, 14], [-12, 19], [-30, -18]]:
		for y in 4: for x in 2: _zet(pl.img, int(o.x) + q[0] + x, int(o.y) + q[1] + y, Moeras.STRAAL[0 if y < 2 else 1])
	return pl

## De palen waar het water stond: een donkere natte rand met wat mos.
static func natte_poten(_p := {}) -> Array:
	var v: Array = []
	for q in [[12, 9, 14, 12], [1, 15, 1, 16], [14, -3, 16, -4]]:
		var n := v.size()
		Vorm.tak(v, Vector3(q[0], Moeras.DEK - 3, q[1]), Vector3(q[2], Moeras.WATER_Y, q[3]), 1.0, Palet.HOUT[6])
		for i in range(v.size() - 1, n - 1, -1):
			var w: Dictionary = v[i]
			if w["y"] > 2: v.remove_at(i)
			elif w["y"] == 2: w["k"] = Palet.HOUT[5]
			elif w["y"] == 1 and (w["x"] + w["z"]) % 3 == 0: w["k"] = Palet.MOS[4]
			elif w["y"] == -3: w["k"] = Palet.HOUT[5]
	return v

# ------------------------------------------------------------------ het water

## Waar het koor hoort te zitten: een groot blad, een kleiner blad en een schijf citroen. Leeg, met een natte afdruk van wie er zat.
static func bladen(_p := {}) -> Array:
	var v: Array = []
	Moeras._erbij(v, Natuur.lelie({"maat": 8.0}), 0, 0, 0)
	Moeras._erbij(v, Natuur.lelie({"maat": 6.2}), 0, 0, 16)
	for q in [[-2, 1], [-2, 3], [-1, 2], [1, 2], [2, 1], [2, 3], [0, -1], [1, -2]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.LOOF[4])
	for q in [[-2, 17], [-1, 18], [1, 18], [2, 17], [0, 15]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.LOOF[4])
	Moeras._citroen(v, 14, 0, 8, 5.8)
	return v

## Vijf kleine lelies op een rij: dezelfde die je straks van dichtbij ziet.
static func lelies(_p := {}) -> Array:
	var v: Array = []
	for i in 5:
		var x := (i - 2) * 3 + int(i % 2 == 1)
		var z := -(i - 2) * 3 + int(i % 2 == 1)
		Moeras._erbij(v, Natuur.lelie({"maat": 2.1}), x, 0, z)
		Vorm.bx(v, x, 1, z, 1, 1, 1, Palet.GEEL[2])
		for q in [[-1, 0], [1, 0], [0, -1], [0, 1]]: Vorm.bx(v, x + q[0], 1, z + q[1], 1, 1 + int(q[0] + q[1] < 0), 1, Palet.ROZE[1] if i % 2 else WIT[0])
	return v

## Gebarsten modder langs de oever vooraan: overal waar het water vlak bij het gras kwam.
static func _modder(e) -> Image:
	var p = e.p
	var img: Image = e.vel()
	var water := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < p.b and y < p.h and p._laag[y * p.b + x] == Bouw.WATER
	var grond := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < p.b and y < p.h and p._laag[y * p.b + x] == Bouw.GROND
	for y in range(232, 344):
		for x in p.b:
			if not water.call(x, y) or x > 60 and x < 190 and y < 246: continue
			var breed := 5.0 + Ruis.vlek(x, y * 2.0, 22.0, 5) * 9.0
			if y > 272: breed = 3.6 + Ruis.vlek(x, y * 2.0, 14.0, 5) * 1.6
			var d := 99.0
			for r in range(1, 15):                                            # hoe ver is het gras?
				for q: Vector2i in [Vector2i(-r * 2, 0), Vector2i(r * 2, 0), Vector2i(0, -r), Vector2i(0, r), Vector2i(-r, -r / 2), Vector2i(r, r / 2), Vector2i(-r, r / 2), Vector2i(r, -r / 2)]:
					if grond.call(x + q.x, y + q.y): d = minf(d, r)
				if d < 99.0: break
			if d > breed: continue
			var g: Vector2 = p.voxel(x, y)
			var k: Color = Palet.AARDE[1].lerp(Palet.MOERAS[1], 0.25)
			if d > breed - 2.0: k = Palet.AARDE[4].lerp(Palet.MOERAS[4], 0.35)               # aan de waterkant nog nat
			elif d > breed - 4.0: k = Palet.AARDE[2].lerp(Palet.MOERAS[3], 0.30)
			elif Ruis.punt(int(g.x), int(g.y), 6) > 0.8: k = Palet.AARDE[0].lerp(Palet.MOERAS[1], 0.2)
			if d <= breed - 1.0 and _barst(g): k = Palet.AARDE[4].lerp(Palet.MOERAS[4], 0.2)
			img.set_pixel(x, y, k)
	return img

## De barsten: grenzen tussen vakjes met een scheef midden.
static func _barst(g: Vector2) -> bool:
	const V := 3.6
	var c := Vector2i(floori(g.x / V), floori(g.y / V))
	var a := 99.0
	var b := 99.0
	for i in range(-1, 2):
		for j in range(-1, 2):
			var q := c + Vector2i(i, j)
			var d := g.distance_to(Vector2((q.x + 0.15 + 0.7 * Ruis.punt(q.x, q.y, 2)) * V, (q.y + 0.15 + 0.7 * Ruis.punt(q.x, q.y, 3)) * V))
			if d < a:
				b = a
				a = d
			elif d < b: b = d
	return b - a < 0.62

## Het kopje, met een brief als passagier.
static func kopje5(_p := {}) -> Art.Plaat:
	var pl: Art.Plaat = Moeras.kopje({"beeld": 0})
	M.brief(pl.img, -4 - pl.dx, -12 - pl.dy, 2.6, "rood", 6.0)
	return pl

# ------------------------------------------------------------------ de reiger

## 0 hij wisselt van been, 1 het been dat uit het water komt heeft een rood-witte sok aan, 2 een veer springt los, 3 de veer dwarrelt weg naar het pad.
static func reiger5(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var pl: Art.Plaat = Moeras.reiger({"beeld": [2, 2, 4, 1][k]})
	pl = Moeras._ruimte(pl, 0, 6, 40, 6)
	if k < 2:                                               # de sok zit om het opgetrokken been: rood, wit, rood, met een hiel en een teen
		var o := Vector2i(-pl.dx + 4, -pl.dy - 13 + (4 if k == 0 else 0))
		var sok: Array = ["..RrwW....", "..RrRr....", "..WwwW....", "..RrRr....", "..WwwWWw..", "..RrRrrRr.", "..dRrRrRrr", "...ddddddd"]
		var kl := {"R": Palet.ROOD[2], "r": Palet.ROOD[1], "w": WIT[0], "W": WIT[1], "d": Palet.ROOD[4]}
		for y in sok.size(): for x in sok[y].length(): if sok[y][x] != ".": _zet(pl.img, o.x + x, o.y + y, kl[sok[y][x]])
	else:
		var v := veer([0.5, 1.2][k - 2])
		pl.img.blend_rect(v, Rect2i(Vector2i.ZERO, v.get_size()), Vector2i(-pl.dx, -pl.dy) + [Vector2i(18, -78), Vector2i(26, -44)][k - 2])
	return pl

## Een grijsblauwe veer, 22 x 22; hoek in radialen.
static func veer(hoek: float) -> Image:
	var img := Image.create_empty(26, 26, false, Image.FORMAT_RGBA8)
	var r := [Color("#DDE3EE"), Color("#B9C4DB"), Color("#94A1C3"), Color("#66709A")]
	for y in 26:
		for x in 26:
			var q := (Vector2(x, y) - Vector2(13, 13)).rotated(-hoek)
			var t := (q.x + 10.0) / 20.0
			if t < 0.0 or t > 1.0: continue
			var bocht := sin(t * PI) * 1.5
			var half := (sin(clampf((t - 0.18) / 0.82, 0.0, 1.0) * PI * 0.92 + 0.12) * 3.6) if t > 0.18 else 0.0
			var d := q.y + bocht
			if absf(d) < 0.6: img.set_pixel(x, y, Color("#FFFDF6"))
			elif absf(d) < half:
				if posmod(int(q.x * 1.4 + absf(d)), 7) == 0 and absf(d) > 1.6: continue
				img.set_pixel(x, y, r[0] if d < -half * 0.45 else (r[1] if d < 0 else r[2]))
	Moeras._rand(img, r[3])
	return img

static func _veer(e, x: int, y: int) -> Image:
	var img: Image = e.vel()
	for i in 20: for j in 3: if absf(i - 9.5) / 10.0 + absf(j - 1.0) / 3.0 < 1.0: img.set_pixel(x - 11 + i, y + 3 + j, Color(0.07, 0.07, 0.47, 0.22))
	var v := veer(-0.35)
	img.blend_rect(v, Rect2i(Vector2i.ZERO, v.get_size()), Vector2i(x - 13, y - 13))
	return img

# ------------------------------------------------------------------ wol en koord

## Het losse draadje onder aan de muts, twee standen in de wind.
static func _draadje(e, k: int) -> Image:
	var img: Image = e.vel()
	M.wol(img, [[168, 187], [157, 195], [149 - k * 3, 205], [152 - k * 6, 213], [143 - k * 4, 218 - k * 3]], 1.0, 3)
	for q in [[-1, 0], [0, 1], [1, 2], [0, 2], [2, 1]]: M._zet(img, 143 - k * 4 + q[0] - 1, 218 - k * 3 + q[1], M.WOL[1])
	return img

static func _woldraad(e) -> Image:
	var img: Image = e.vel()
	M.wol(img, [[158, 176], [152, 206], [136, 238], [112, 256], [92, 262], [66, 276], [42, 296], [24, 322], [16, 362]], 2.4, 3)
	return img

## De krul die onder de boord van de muts uit steekt, op de plank rechts van de deur: het begin van de windkrul die ook op de steen en op het blad van Komma staat. 1: hij glimt.
const KRUL := [[204, 187], [206, 191], [210, 194], [215, 194], [219, 191], [219, 187], [215, 185], [212, 187], [213, 190]]
static func _krul(e, k: int) -> Image:
	var img: Image = e.vel()
	_lijn(img, KRUL.map(func(q): return [q[0], q[1] + 1]), 3, Color("#3E4C7E"))          # een donker randje eronder: het ligt ergens op
	_lijn(img, KRUL, 2, Palet.BLAUW[3])
	for i in range(1, 6): _zet(img, KRUL[i][0], KRUL[i][1], Color.WHITE if k == 1 and i in [2, 3] else Palet.BLAUW[1])
	return img

## Een vloeiende lijn van dik x dik pixels door de punten.
static func _lijn(img: Image, punten: Array, dik: int, k: Color) -> void:
	for i in punten.size() - 1:
		var p := func(n: int) -> Vector2: return Vector2(punten[clampi(n, 0, punten.size() - 1)][0], punten[clampi(n, 0, punten.size() - 1)][1])
		var a: Vector2 = p.call(i)
		var b: Vector2 = p.call(i + 1)
		for j in 17:
			var q := a.cubic_interpolate(b, p.call(i - 1), p.call(i + 2), j / 16.0)
			for dx in dik: for dy in dik: _zet(img, roundi(q.x) + dx, roundi(q.y) + dy, k)

## De reuzenmuts op de grote wilg links, als een hoed: scheef, met zijn boord, zijn roze band en een merel die eronderuit kijkt. Zonder pompon: die heeft het kind. 1: de merel kijkt weg.
static func _muts_wilg(e, k: int) -> Image:
	var img: Image = e.vel()
	var v: Array = []
	_muts5(v, {"hoog": 28, "kaal": true})
	for q in v:                                                                # een beetje naar rechts gezakt
		var y: int = q["y"]
		q["x"] += roundi(y * 0.10)
		q["z"] -= roundi(y * 0.10)
		q["y"] = y - roundi((q["x"] - q["z"]) * 0.10)
	var pl := Art.bak(v)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(47 + pl.dx, 112 + pl.dy))
	var merel := Teken.vel(["...ddd....", "..dkddo...", "..dddd....", ".ddddddd..", "dddddddddd", ".dddddddd."] if k == 0 else ["....ddd...", "...ddkd...", "...dddd...", ".ddddddd..", "dddddddddd", ".dddddddd."], {"d": Palet.HOUT[6], "k": WIT[0], "o": Palet.GEEL[3]}, 0, 0)
	img.blend_rect(merel.img, Rect2i(Vector2i.ZERO, merel.img.get_size()), Vector2i(44, 122))
	return img

## In de regenavond iets donkerder en blauwer, maar nog goed te zien.
static func _schemer(pl: Art.Plaat, m := Vector3(0.80, 0.76, 0.96)) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x, y, Color(c.r * m.x, c.g * m.y, c.b * m.z, c.a))
	return Art.Plaat.new(img, pl.dx, pl.dy)

const POOT := [238, 286]                      ## waar Piep het knopje vasthoudt als ze op de middelste lelie zit
static func _koord_strak(e) -> Image:
	var img: Image = e.vel()
	var a := Vector2(139, 0)
	var b := Vector2(POOT[0], POOT[1])
	for i in 541:
		var q := a.lerp(b, i / 540.0).round()
		img.set_pixel(int(q.x), int(q.y), Palet.HOUT[1] if int(q.y) % 4 < 2 else Palet.HOUT[2])
		if q.x > 0: img.set_pixel(int(q.x) - 1, int(q.y), Palet.HOUT[4] if int(q.y) % 4 < 2 else Palet.HOUT[3])
	return img

## Het koord met een klein houten bord eraan; 1 en 2 zwaaien.
static func _koordbord(e, k: int) -> Image:
	var img: Image = e.vel()
	var touw: Image = Image.create_empty(13, 106, false, Image.FORMAT_RGBA8)
	Moeras._touwtje(touw, 6, 82)
	img.blend_rect(touw, Rect2i(Vector2i.ZERO, touw.get_size()), Vector2i(133, 0))
	var sch: float = [0.0, 0.10, -0.10][k]
	for y in range(94, 116):
		for x in range(108, 171):
			var q := (Vector2(x, y) - Vector2(139, 80)).rotated(sch) + Vector2(139, 80)
			if absf(q.x - 139) > 21.0 or q.y < 98.0 or q.y > 112.0: continue
			var rand := absf(q.x - 139) > 19.6 or q.y < 99.4 or q.y > 110.6
			var c: Color = Palet.HOUT[5] if rand else (Palet.HOUT[0] if q.y < 101.0 else Palet.HOUT[1])
			if not rand and (absf(q.y - 103.4) < 0.9 and absf(q.x - 138) < 15.0 and int(q.x) % 9 > 1 or absf(q.y - 107.6) < 0.9 and q.x < 147.0 and q.x > 124.0 and int(q.x) % 8 > 1): c = Palet.HOUT[5]
			img.set_pixel(x, y, c)
	for s in [-1, 1]:
		for i in 14:
			var q := Vector2(139 + s * i * 1.3, 90 + i * 0.65)
			q = (q - Vector2(139, 80)).rotated(-sch) + Vector2(139, 80)
			if img.get_pixel(int(q.x), int(q.y)).a < 0.5: img.set_pixel(int(q.x), int(q.y), Palet.HOUT[4])
	return img
