# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De motor: speelt verhalen na met alleen Aflevering en Staat, zonder scherm. tests/paden/*.json = de kortste oplossing van een loting
## uit toets_puzzels.js, met na elke zet de vlaggen, de tas en het gesprek. Zo klopt de motor met het model waarmee bewezen is dat
## niemand vastloopt. Daarna het ruwe werk: willekeurig spelen, de pagina steeds sluiten, een kapotte en een oude opslag. Die proeven
## gelden voor elke tekst van aflevering 1; de losse regels staan in een klein verzonnen verhaal (_proefje), onderaan. De paden en het maar wat doen
## gaan ook over elk verhaal van formaat 2 (proef2 en verder).

var a: Aflevering
var nu := ""                         ## "gesprek.knoop" waar het kind nu kiest, of ""
var weg_bij := ""                    ## sluit het eerstvolgende blad: "zeg" (ballonnen van een kaartje) of "lees"

func _init() -> void:
	Staat.begin_opnieuw()
	Staat.boek = {}
	Dal.dwing = {}
	a = Aflevering.laad("aflevering1")

func _verhalen() -> Array[String]:
	var uit: Array[String] = ["aflevering1"]
	for m in DirAccess.get_directories_at("res://verhaal"): if m != "aflevering1" and FileAccess.file_exists("res://verhaal/%s/aflevering.json" % m): uit.append(m)
	return uit

func _begin(lot := {}, zaad := 7) -> void:
	Aflevering.dwing = {}
	Dal.dwing = {}
	for l: String in lot:
		if l.begins_with("dal."): Dal.dwing[l.trim_prefix("dal.")] = lot[l]
		elif lot[l] != "": Aflevering.dwing[l] = lot[l]
	a.begin("hond", zaad)
	Aflevering.dwing = {}
	nu = ""
	_doe(a.gegevens["wereld"]["start"]["dan"])

# ------------------------------------------------------------------ een kleine regie, zoals kern/verhaal.gd

## false = weggegaan, of een ander gesprek nam het over.
func _doe(gevolgen: Array) -> bool:
	var rest := a.voer_uit(gevolgen)
	while not rest.is_empty():
		var g: Array = rest.pop_front()
		match g[0]:
			"lees":
				if weg_bij == "lees":
					weg_bij = ""
					return false
				if not _doe(a.leesding(g[1])["dan"]): return false
				rest = a.voer_uit(rest)
			"speel":
				if weg_bij == "lees":
					weg_bij = ""
					return false
				if not _doe(a.spel_uit(g[1])): return false
				rest = a.voer_uit(rest)
			"rust": rest = a.voer_uit(rest)
			"gesprek":
				_praat(g[1], g[2] if g.size() > 2 else a.begin_knoop(g[1]))
				return false
			"ga":
				Staat.plek = g[1]
				if a.formaat() > 1:                          # wat daar bij het binnenkomen gebeurt, gebeurt nu meteen
					Staat.zet("was:" + g[1])
					_doe(a.aankomst(g[1]))
					if nu != "": return false
			"zeg", "kijk": for z: Dictionary in g.slice(1): waar(z["tekst"] != "", "lege ballon")
	return true

func _praat(gesprek: String, k: String) -> void:
	nu = ""
	for i in 30:
		if k == "" or k == "einde": return
		var n := a.knoop(gesprek, k)
		if not _doe(n["dan"]): return
		if not a.kaartjes(gesprek, k).is_empty():
			nu = gesprek + "." + k
			return
		k = n["naar"]
	fout("gesprek %s draait in een kring" % gesprek)

func _kies(id: String) -> void:
	var g := nu.get_slice(".", 0)
	var k := nu.get_slice(".", 1)
	var r := a.kies(g, k, id)
	if weg_bij == "zeg":
		weg_bij = ""
		nu = ""
		return
	nu = ""
	if not _doe(r["dan"]): return
	if r["naar"] != "": _praat(g, r["naar"])
	else: nu = "%s.%s" % [g, k]

func _bewoner(figuur: String, plek: String) -> String:
	for d in a.dieren(plek): if d["id"] == figuur: return d["gesprek"]
	fout("%s is niet op %s" % [figuur, plek])
	return ""

func _pak(v: String) -> void:
	if v.begins_with("lint_"): Staat.zet("lint:" + v.trim_prefix("lint_"))
	else:
		Staat.pak(v)
		Staat.zet("ligt:" + v, "")

## Een zet uit toets_puzzels.js.
func _zet(zet: String) -> void:
	var w := zet.split(" ")
	match w[0]:
		"weg": nu = ""
		"pak":
			var d := w[1].split("@")
			waar(a.voorwerpen(d[1]).any(func(v: Dictionary) -> bool: return v["id"] == d[0]), zet + ": ligt er")
			_pak(d[0])
		"tik": _doe(a.tik(w[1].get_slice("/", 0), w[1].get_slice("/", 1)))
		"gebruik": _doe(a.tik(w[3].get_slice("/", 0), w[3].get_slice("/", 1), w[1]))
		"geef":
			var g := _bewoner(w[3].get_slice("@", 0), w[3].get_slice("@", 1))
			_praat(g, a.begin_knoop(g, w[1]))
		"praat":
			var g := _bewoner(w[1].get_slice("@", 0), w[1].get_slice("@", 1))
			_praat(g, a.begin_knoop(g))
		"uitgang":
			var u := a.uitgang(w[1].get_slice(">", 0), w[1].get_slice(">", 1))
			waar(not u["open"], zet + ": is dicht")
			_doe(u["dan"])
		"kom": _doe(a.aankomst(w[1]))
		"bekijk": _doe(a.gegevens["voorwerpen"][w[1]]["doe"])
		"kies":
			var c := w[1].get_slice(".", 2)
			gelijk(nu, w[1].trim_suffix("." + c), zet + ": het goede gesprek")
			for i in 12:                                     # ligt het er nog niet, dan eerst een ander kaartje
				var kk := a.kaartjes(nu.get_slice(".", 0), nu.get_slice(".", 1))
				if kk.any(func(x: Dictionary) -> bool: return x["id"] == c): break
				_kies(kk[0]["id"])
			waar(a.kaartjes(nu.get_slice(".", 0), nu.get_slice(".", 1)).any(func(x: Dictionary) -> bool: return x["id"] == c), zet + ": ligt er")
			_kies(c)
		_: fout("onbekende zet " + zet)

# ------------------------------------------------------------------ de paden

func test_de_paden_uit_het_puzzelbewijs() -> void:
	var gehad := {}
	var paden := DirAccess.get_files_at("res://tests/paden")
	waar(paden.size() >= 6, "minstens zes paden")
	for bestand in paden:
		var pad: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/paden/" + bestand))
		if a.id != pad["aflevering"]:
			Staat.begin_opnieuw()
			a = Aflevering.laad(pad["aflevering"])
		Staat.boek = {}
		_begin(pad["lot"])
		for l: String in pad["lot"]:
			gelijk(a.waarde(l), pad["lot"][l], bestand + ": loting " + l)
			gehad[a.id + l + ":" + pad["lot"][l]] = true
		var tellen := {}
		for z: Dictionary in pad["zetten"]: for v: String in z["vlaggen"]: tellen[v] = true
		for i in pad["zetten"].size():
			var z: Dictionary = pad["zetten"][i]
			var wat := "%s zet %d (%s)" % [bestand, i + 1, z["zet"]]
			waar(not a.is_klaar(), wat + ": nog niet klaar")
			waar(a.uitspeelbaar(), wat + ": uit te spelen")
			_zet(z["zet"])
			var vlaggen := tellen.keys().filter(Staat.heeft)
			vlaggen.sort()
			gelijk(vlaggen, z["vlaggen"], wat + ": vlaggen")
			var tas := Staat.tas.duplicate()
			tas.sort()
			gelijk(tas, z["tas"], wat + ": tas")
			gelijk(nu, z["gesprek"], wat + ": gesprek")
		waar(a.is_klaar(), bestand + ": het einde")
	for id in _verhalen():
		Staat.begin_opnieuw()
		a = Aflevering.laad(id)
		for l: Dictionary in a.gegevens["lotingen"]:
			for w: String in l["uit"]: if not l["id"].begins_with("plek_"): waar(gehad.has(id + l["id"] + ":" + w), "%s: een pad met %s=%s" % [id, l["id"], w])
	Dal.dwing = {}

# ------------------------------------------------------------------ willekeurig spelen

## Een kind dat maar wat doet: tikt overal op, loopt weg uit gesprekken en leesdingen, sluit de pagina. Op elk moment moet het einde te
## halen zijn, en het komt er ook. Er is altijd een hint die past, en nooit een gesprek zonder uitweg.
func test_maar_wat_doen_komt_er_ook() -> void:
	for id in _verhalen():
		Staat.wis_alles()
		a = Aflevering.laad(id)
		Platen.leg_erbij()                                   # zoals de regie: ook de uitgangen die er later bij kwamen
		var bij := a.erbij()
		for plek: String in bij: for stuk: Dictionary in bij[plek]: Platen.leg_erbij(plek, stuk)
		_maar_wat()
	Platen.leg_erbij()

func _maar_wat() -> void:
	var r := RandomNumberGenerator.new()
	var gezien := {}
	var meeste := 0
	for zaad in 8:
		r.seed = zaad
		_begin({}, zaad)
		var plek: String = a.gegevens["wereld"]["start"]["plek"]
		var n := 0
		while not a.is_klaar() and n < 20000:
			n += 1
			plek = _doe_maar_wat(r, plek)
			if n % 100 == 0:
				waar(a.uitspeelbaar(), "zaad %d na %d: vast! %s %s" % [zaad, n, Staat.vlaggen, Staat.tas])
				waar(a.is_klaar() or a._welke_hint(plek)["id"] != "rest", "zaad %d na %d: geen echte hint" % [zaad, n])
				gezien[a._welke_hint(plek)["id"]] = true
			if not meldingen.is_empty(): return
		waar(a.is_klaar(), "zaad %d: niet klaar na %d keer iets doen: %s %s" % [zaad, n, Staat.vlaggen, Staat.tas])
		meeste = maxi(meeste, n)
	print("      maar wat doen in %s: klaar na hoogstens %d keer; hints gezien: %d" % [a.id, meeste, gezien.size()])

func _doe_maar_wat(r: RandomNumberGenerator, plek: String) -> String:
	Staat.plek = plek
	if r.randf() < 0.04:                                     # de pagina dicht en weer open
		var tekst := Staat.als_tekst()
		Staat.begin_opnieuw()
		waar(Staat.uit_tekst(tekst), "opslag leesbaar")
		var voor := Staat.vlaggen.duplicate(true)
		a = Aflevering.laad(a.id)
		if str(Staat.vlaggen) != str(voor): fout("een goede opslag blijft zoals hij is: %s\n  werd %s" % [voor, Staat.vlaggen])
		nu = ""
	weg_bij = ["lees", "zeg", "", "", "", "", ""][r.randi() % 7]
	if nu != "":
		var kk := a.kaartjes(nu.get_slice(".", 0), nu.get_slice(".", 1))
		waar(kk.size() in [1, 2, 3], "%s: %d kaartjes" % [nu, kk.size()])
		if r.randf() < 0.1 or kk.is_empty(): nu = ""
		else: _kies(kk[r.randi() % kk.size()]["id"])
		return Staat.plek
	var kan: Array[Callable] = []
	for v in a.voorwerpen(plek): kan.append(func() -> void: _pak(v["id"]))
	var hand: String = Staat.tas[r.randi() % Staat.tas.size()] if not Staat.tas.is_empty() and r.randf() < 0.5 else ""
	for d in a.tikbaar(plek): kan.append(func() -> void: _doe(a.tik(plek, d, hand)))
	for d in a.dieren(plek): kan.append(func() -> void: _praat(d["gesprek"], a.begin_knoop(d["gesprek"], hand)))
	if hand != "": kan.append(func() -> void: _doe(a.gegevens["voorwerpen"][hand].get("doe", [])))
	var i := r.randi() % (kan.size() + 3)
	if i < kan.size():
		kan[i].call()
		return Staat.plek
	if r.randf() < 0.5:                                      # de kaart: overal heen waar je al was
		var was := Staat.vlaggen.keys().filter(func(v: String) -> bool: return v.begins_with("was:"))
		return str(was[r.randi() % was.size()]).trim_prefix("was:") if not was.is_empty() else plek
	var buren: Array = Platen.plek(plek)["uitgangen"].map(func(u: Dictionary) -> String: return u["naar"])
	var naar: String = buren[r.randi() % buren.size()]
	var u := a.uitgang(plek, naar)
	if u["open"]:
		Staat.zet("was:" + naar)
		Staat.plek = naar
		_doe(a.aankomst(naar))
		return Staat.plek
	_doe(u["dan"])
	return plek

func test_elke_loting_is_uit_te_spelen() -> void:
	var t := 0
	var n := 0
	for dader: String in ["knol", "dommel", "bol"]: for meel: String in ["takel", "ruil"]: for fles: String in ["poel", "toren"]:
		for bos: String in ["hut", "korf"]: for zaad in 6:
			_begin({"dader": dader, "meel": meel, "fles": fles, "bos": bos}, zaad)
			var t0 := Time.get_ticks_usec()
			var voor := Staat.als_tekst()
			waar(a.uitspeelbaar(), "%s %s %s %s" % [dader, meel, fles, bos])
			t += Time.get_ticks_usec() - t0
			n += 1
			gelijk(Staat.als_tekst(), voor, "nadenken verandert niets")
	print("      uitspeelbaar: %.1f ms per keer" % (t / 1000.0 / n))

# ------------------------------------------------------------------ een opslag die niet klopt

func _hersteld(tekst: String, wat: String) -> void:
	waar(Staat.uit_tekst(tekst), wat + ": leesbaar")
	a = Aflevering.laad("aflevering1")
	waar(a.uitspeelbaar(), wat + ": uit te spelen")
	var plek: String = Staat.plek if Staat.plek != "" else "markt"
	for f in [a.dieren(plek), a.voorwerpen(plek), a.toestanden(plek), a.hint(plek), a.doelen(), a.sporen()]: pass

func test_kapotte_opslag() -> void:
	_begin({"dader": "bol", "meel": "takel", "fles": "toren", "bos": "korf"})
	var goed: Dictionary = JSON.parse_string(Staat.als_tekst())
	var kapot := func(f: Callable) -> String:
		var d: Dictionary = goed.duplicate(true)
		f.call(d)
		return JSON.stringify(d)
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["vlaggen"] = {}), "alle vlaggen weg")
	waar(a.waarde("dader") != "", "opnieuw geloot")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["vlaggen"] = 5), "vlaggen is een getal")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["vlaggen"]["lot:meel"] = "karamel"), "een loting die niet bestaat")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["vlaggen"].merge({"lot:dader": [1], "spoor_ding": {}, "ligt:emmer": 3, "hint:begin": "x", "vroeg:roest.hub.zag": "ja"}, true)), "rommel in de vlaggen")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["vlaggen"]["ligt:zwengel"] = ""), "een kwijte zwengel")
	waar(["molen", "moestuin", "bijenwei", "vijver"].any(func(p: String) -> bool: return a.voorwerpen(p).any(func(v: Dictionary) -> bool: return v["id"] == "zwengel")), "de zwengel ligt er weer")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["vlaggen"]["ligt:zwengel"] = "vijver/nergens"), "een hoek die niet meer bestaat")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["tas"] = ["zeepbel", "lint_vijver", 4]), "vreemde spullen in de tas")
	gelijk(Staat.tas, [], "weg ermee")
	waar(Staat.heeft("lint:vijver"), "maar het lintje telt")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["verhaal"].merge({"speler": "olifant", "zaad": "zeven"}, true)), "een speler die niet bestaat")
	gelijk(Staat.verhaal["speler"], "hond", "dan de eerste")
	_hersteld(kapot.call(func(d: Dictionary) -> void: d["plek"] = "maan"), "een plek die niet bestaat")
	gelijk(Staat.plek, "markt", "dan de markt")

func test_een_nieuw_verhaal_is_geen_kapotte_opslag() -> void:
	Staat.begin_opnieuw()
	Staat.verhaal = {"aflevering": "aflevering1"}
	a = Aflevering.laad("aflevering1")
	gelijk([Staat.verhaal, Staat.vlaggen], [{"aflevering": "aflevering1"}, {}], "de titel koos alleen een aflevering")

# ------------------------------------------------------------------ loten

func test_vijfhonderd_zaden() -> void:
	var telt := {}
	for zaad in 500:
		var lot := a.loot(zaad)
		for l: Dictionary in a.gegevens["lotingen"]:
			var mee: bool = l.get("als") == null or lot[l["als"][1]] == l["als"][2]
			waar(l["uit"].has(lot[l["id"]]) if mee else lot[l["id"]] == "", "zaad %d: %s" % [zaad, lot])
			telt[l["id"] + lot[l["id"]]] = telt.get(l["id"] + lot[l["id"]], 0) + 1
	for d: String in ["knol", "dommel", "bol"]: waar(telt["dader" + d] in range(130, 205), "eerlijk verdeeld: %s" % telt)
	for zaad in 60:
		gelijk(a.loot(zaad, {"dader": ["knol", "bol"]})["dader"], "dommel", "liever niet")
		waar(a.loot(zaad, {"dader": ["knol", "bol", "dommel"]})["dader"] != "", "alles liever niet: dan toch iets")

func test_de_volgende_keer_is_anders() -> void:
	for zaad in 12:
		Staat.boek = {}
		var daders := []
		var vorige := {}
		for keer in 5:
			_begin({}, zaad * 10 + keer)
			var lot := {}
			for l: Dictionary in a.gegevens["lotingen"]: lot[l["id"]] = a.waarde(l["id"])
			if keer < 3: waar(not daders.has(lot["dader"]), "een dader die het kind nog niet had")
			for l: String in vorige: waar(vorige[l] != lot[l] or lot[l] == "", "%s is weer %s" % [l, lot[l]])
			daders.append(lot["dader"])
			vorige = lot
			Staat.boek = {"klaar": {"aflevering1": {"keer": keer + 1, "daders": daders, "laatste": lot}}}      # zoals Staat.rond_af
	Staat.boek = {"klaar": [3]}
	_begin()
	Staat.boek = {"klaar": {"aflevering1": {"daders": 5, "laatste": "x"}}}
	_begin()
	Staat.boek = {}

func test_waar_alles_ligt() -> void:
	for zaad in 40:
		_begin({"meel": "takel", "fles": "toren", "plek_zwengel": "vijver", "plek_emmer": "vijver"}, zaad)
		var v := a.voorwerpen("vijver")
		gelijk(v.map(func(x: Dictionary) -> Array: return [x["id"], x["plaat"]]), [["zwengel", "zwengel"], ["emmer", "emmer_leeg"], ["lint_vijver", "lint"]], "wat er ligt")
		waar(v[0]["verstop"] != v[1]["verstop"] and v[0]["verstop"] != v[2]["verstop"] and v[1]["verstop"] != v[2]["verstop"], "elk op een eigen hoek")
		gelijk(Staat.waarde("ligt:zwengel"), "vijver/" + v[0]["verstop"], "ligt:")
		gelijk(a.voorwerpen("vijver"), v, "blijft liggen")
	Staat.pak("zwengel")                                     # weggelopen terwijl het nog vloog: ligt: staat er nog
	gelijk(a.voorwerpen("vijver").size(), 2, "in de tas ligt niet meer op de grond")
	a.voer_uit([["neem", "zwengel"]])
	gelijk(a.voorwerpen("vijver").size(), 2, "en opgebruikt komt niet terug")
	Staat.zet("lint:vijver")
	gelijk(a.voorwerpen("vijver").size(), 1, "het lintje ook niet")
	var lintjes := 0
	for p in Platen.plekken(): for x in a.voorwerpen(p): if x["plaat"] == "lint": lintjes += 1
	gelijk(lintjes, a.gegevens["verzamel"].size() - 1, "de andere lintjes liggen er nog")

# ------------------------------------------------------------------ wat voor elke aflevering 1 geldt

## Bij iets wat het verhaal met een voorwerp of vlag doet mag in dezelfde regel geen leesding met gevolgen staan: gaat het kind daar
## weg, dan is de helft gebeurd. In een gesprek mag het wel; dat pakt de draad weer op. Een vlag die eindigt op `_gezien` mag juist meteen:
## het bord stond in beeld, en dat blijft waar als het kind het halverwege dichtdoet.
func test_geen_halve_regels() -> void:
	for d: String in a.gegevens["dingen"]:
		for r: Dictionary in a.gegevens["dingen"][d].get("doe", []):
			var dan: Array = r["dan"].filter(func(g: Array) -> bool: return g[0] != "zet" or not str(g[1]).ends_with("_gezien"))
			waar(not (a._doet(dan, false) and a._doet(dan.filter(a._is_lees))), d + ": eerst lezen, dan pas iets veranderen")

## Het wachtwoord van Tjilp. Wie het raadsel nog niet zag kan het woord niet zeggen (wel zeggen dat hij het weet); wie het zag wel, ook als hij
## het bord halverwege dichtdeed. Bij elk raadsel liggen er drie kaartjes, en een ervan laat de ladder zakken.
func test_het_wachtwoord() -> void:
	for w: String in ["hoed", "schaduw", "wind"]:
		_begin({"raadsel": w})
		var ids := func() -> Array: return a.kaartjes("ladder", "woord").map(func(k: Dictionary) -> String: return k["id"])
		gelijk(ids.call(), ["weet", "welk", "dag"], "nog niet gevonden")
		weg_bij = "lees"                                                       # het kind doet het bord meteen weer dicht
		_doe(a.tik("openplek", "raadselbord"))
		waar(Staat.heeft("raadsel_gezien") and not Staat.heeft("raadsel_gelezen"), "gezien, niet uitgelezen")
		var goed := []
		for k: String in ids.call(): if "ladder_neer" in str(a.kies("ladder", "woord", k)): goed.append(k)
		gelijk(ids.call().size(), 3, "drie kaartjes bij " + w)
		gelijk(goed, [{"hoed": "goed", "schaduw": "schaduw", "wind": "wind"}[w]], "een goed woord bij " + w)

func test_een_rustig_beeld() -> void:
	for dader: String in ["knol", "dommel", "bol"]:
		_begin({"dader": dader})
		for p in Platen.plekken(): waar(a.dieren(p).size() <= 2, p + ": hoogstens twee dieren")
		for v: String in ["begin_klaar", "regel1", "regel2", "regel3", "dader_bekend"]: Staat.zet(v)
		for p in Platen.plekken(): waar(a.dieren(p).size() <= 2, p + ": ook als de slaper bij de steen staat")
		waar(a.dieren("molen").any(func(d: Dictionary) -> bool: return d["id"] == dader), dader + " staat bij de steen")

## Het wolkje mag niet verraden wie het was: bij alle drie de verdachten gelijk.
func test_het_wolkje_verraadt_niets() -> void:
	for dader: String in ["knol", "dommel", "bol"]:
		_begin({"dader": dader, "meel": "takel", "fles": "poel", "bos": "hut"})
		for v: String in ["begin_klaar", "spoor_afdruk", "spoor_getuige", "spoor_ding", "regel1", "regel2", "regel3"]: Staat.zet(v)
		for g: String in ["knol", "dommel", "bol"]:
			for c: Dictionary in a.gegevens["gesprekken"][g]["knopen"]["hub"]["kies"]: if not c["id"].begins_with("was"): Staat.zet("vroeg:%s.hub.%s" % [g, c["id"]], 1)
			Staat.zet("zag:%s.hallo" % g)
		gelijk([a.dieren("moestuin")[0]["wacht"], a.dieren("vuurtoren")[0]["wacht"], a.dieren("bakkerij")[0]["wacht"]], [true, true, true], dader)

# ------------------------------------------------------------------ de regels, in een verzonnen verhaal van een paar knopen

const Z := ["z", "bol", "blij", "Dag."]

## Zo klein kan een aflevering zijn: alleen gegevens, geen code. Bol wil een koek en stuurt je om het recept.
func _proefje() -> void:
	var als := func(i: String, wie: String) -> Array: return [i, wie, "blij", "Dag."]
	a = Aflevering.new()
	a.id = "proefje"
	a.gegevens = {"formaat": 1, "id": "proefje", "figuren": {"bol": {"plaat": "kangoeroe@bakker"}, "komma": {"plaat": "muis", "volgt": true}},
		"spelers": [{"id": "vos", "plaat": "vos"}],
		"wereld": {"start": {"plek": "vijver", "staplek": "speler", "dan": []}, "plekken": ["vijver", "bosrand", "boomhut"], "uitstapjes": [],
			"wegen": [["vijver", "bosrand"], ["bosrand", "boomhut"], ["bosrand", "openplek"]],
			"dicht": [{"van": "bosrand", "naar": "boomhut", "tenzij": "ladder", "dan": [["lees", "bord"]]}]},
		"lotingen": [{"id": "kleur", "uit": ["rood", "blauw"]}],
		"afgeleid": {"op": [["ja", "op"], ["nee", null]]},
		"voorwerpen": {"koek": {"naam": "de koek", "plaat": "letterkoek"}, "vis": {"naam": "de vis"}},
		"liggen": [{"voorwerp": "koek", "plek": "vijver"}],
		"wonen": [{"figuur": "bol", "plek": "bosrand", "staplek": "gast", "gesprek": "", "als": "gehaald"}, {"figuur": "bol", "plek": "vijver", "staplek": "gast", "gesprek": "bol"}],
		"dingen": {"vijver/eend": {"naam": "de eend", "kijk": [{"per": "op", "ja": [als.call("eend_ja", "komma")], "nee": [als.call("eend_nee", "komma")]}],
				"doe": [{"met": "vis", "als": ["niet", "vis_op"], "dan": [["zeg", Z], ["neem", "vis"], ["zet", "vis_op"]]}, {"als": "vis_op", "dan": [["zeg", als.call("eend_vol", "komma")]]}]},
			"vijver/bord": {"naam": "het bord", "doe": [{"dan": [["lees", "bord"]]}]}},
		"toestanden": [{"ding": "vijver/eend", "beeld": "eend_dik", "lus": true, "als": "vis_op"}, {"ding": "vijver/eend", "beeld": "eend_dun"}],
		"verzamel": [{"id": "lint_vijver", "plek": "vijver"}],
		"gesprekken": {"bol": {"met": "bol", "start": [{"eens": true, "naar": "hallo"}, {"naar": "hub"}], "geef": [{"met": "koek", "naar": "eet"}], "knopen": {
			"hallo": {"zeg": [Z], "naar": "hub"},
			"hub": {"kies": [{"id": "dag", "zin": ["k0", "Dag."], "sluit": true, "naar": "einde"},
				{"id": "vis", "zin": ["k4", "Mag ik een vis?"], "eens": true, "als": "vraag", "zeg": [Z], "dan": [["geef", "vis"]]}, {"id": "a", "zin": ["k1", "Een."]}, {"id": "b", "zin": ["k2", "Twee."]},
				{"id": "c", "zin": ["k3", "Drie."], "eens": true}]},
			"eens": {"kies": [{"id": "brief", "zin": ["k5", "Geef mij de brief."], "eens": true, "dan": [["lees", "bord"]]},
				{"id": "ga", "zin": ["k6", "Ik haal het op."], "eens": true, "als": "bord", "naar": "haal"}]},
			"eet": {"zeg": [Z], "dan": [["neem", "koek"], ["zet", "op"]], "naar": "dank"},
			"dank": {"zeg": [Z], "naar": "haal"},
			"haal": {"zeg": [Z], "dan": [["lees", "recept"]], "naar": "klaar"},
			"klaar": {"zeg": [Z], "naar": "einde"}}}},
		"leesdingen": {"bord": {"soort": "bord", "titel": "Een bord", "regels": [["r1", "Dag."]], "voor": [Z], "dan": [["zet", "bord"]]},
			"recept": {"soort": "brief", "titel": "Het recept", "regels": [["r2", "Bak."]], "dan": [["zet", "gehaald"]]}},
		"hints": [{"id": "ver", "als": null, "gebied": "maan", "zeg": [["h1", "komma", "blij", "Een."], ["h2", "komma", "blij", "Twee."], {"per": "kleur", "rood": [["h3r", "komma", "blij", "Rood."]], "anders": [["h3", "komma", "blij", "Drie."]]}]},
			{"id": "water", "als": ["niet", "op"], "gebied": "water", "zeg": [Z, Z, Z]}, {"id": "nu", "als": "haast", "dringend": true, "zeg": [Z, Z, Z]}],
		"vast": {"weiger": [["w1", "komma", "blij", "Nee."], ["w2", "komma", "blij", "Neen."]], "dicht": [["d1", "komma", "blij", "Dicht."]]},
		"doelen": [{"id": "een", "tekst": "Een", "als": null, "klaar": "op"}, {"id": "twee", "tekst": "Twee", "als": "op", "klaar": "gehaald"}],
		"sporen": [{"id": "s", "als": "op", "per": "kleur", "tekst": {"rood": "Rood haar.", "blauw": "Blauw haar."}}],
		"einde": {"als": ["en", "op", "gehaald"], "tekst": []}}
	Aflevering.dwing = {"kleur": "rood"}
	a.begin("vos", 3)
	Aflevering.dwing = {}
	nu = ""

func _ids(k: String) -> Array:
	return a.kaartjes("bol", k).map(func(c: Dictionary) -> String: return c["id"] + ("*" if c["grijs"] else ""))

func _zin(gevolgen: Array) -> String:
	return a.voer_uit(gevolgen)[0][1]["id"]

func test_de_kaartjesregel() -> void:
	_proefje()
	gelijk(_ids("hub"), ["a", "b", "dag"], "drie, en sluiten is de laatste")
	gelijk(a.kies("bol", "hub", "a")["naar"], "", "blijft in de knoop")
	gelijk(_ids("hub"), ["b", "c", "dag"], "wat al gekozen is schuift naar achteren")
	for k: String in ["b", "c"]: a.kies("bol", "hub", k)
	gelijk(_ids("hub"), ["a*", "b*", "dag"], "eens is op, de rest is grijs")
	a.kies("bol", "hub", "a")
	gelijk(_ids("hub"), ["b*", "a*", "dag"], "om de beurt: niets blijft buiten beeld")
	Staat.zet("vraag")
	gelijk(_ids("hub"), ["vis", "b*", "dag"], "een nieuwe gaat voor")
	gelijk(a.kaartjes("bol", "hub")[0], {"id": "vis", "zin_id": "k4", "tekst": "Mag ik een vis?", "grijs": false}, "een kaartje")
	gelijk(a.kaartjes("bol", "bestaat_niet"), [], "geen knoop")
	gelijk(a.kies("bol", "hub", "bestaat_niet")["naar"], "einde", "geen keuze: eruit")
	gelijk(a.knoop("bol", "bestaat_niet")["naar"], "einde", "geen knoop: eruit")

func test_beginnen_en_begroeten() -> void:
	_proefje()
	gelijk([a.begin_knoop("bol"), a.begin_knoop("bol")], ["hallo", "hallo"], "vragen is nog niet begroeten")
	a.knoop("bol", "hallo")
	gelijk(a.begin_knoop("bol"), "hub", "daarna niet meer")
	gelijk(a.begin_knoop("bol", "koek"), "hub", "een koek die je niet hebt telt niet")
	Staat.pak("koek")
	Staat.pak("vis")
	gelijk([a.begin_knoop("bol", "koek"), a.begin_knoop("bol", "vis"), a.begin_knoop("nergens")], ["eet", "", ""], "geven, past niet, geen gesprek")

## Het kind kan overal weg: het antwoord afbreken, de brief dichtdoen, de pagina sluiten.
func test_halverwege_weg() -> void:
	_proefje()
	Staat.zet("vraag")
	var r := a.kies("bol", "hub", "vis")
	waar("vis" in _ids("hub"), "nog niets gekregen: het kaartje ligt er nog")
	a.voer_uit(r["dan"])
	waar(Staat.in_tas("vis") and not "vis" in _ids("hub"), "gekregen: nu is het op")
	weg_bij = "lees"
	nu = "bol.eens"
	_kies("brief")
	gelijk(_ids("eens"), ["brief*"], "de brief niet gelezen: het kaartje blijft, ook al mag het maar een keer")
	nu = "bol.eens"
	_kies("brief")
	gelijk(_ids("eens"), ["ga"], "gelezen: nu is het op")
	r = a.kies("bol", "eens", "ga")
	gelijk([r["naar"], _ids("eens")], ["haal", ["ga"]], "weg voor er iets gebeurd is: het ligt er nog")
	a.voer_uit(r["dan"])
	gelijk([_ids("eens"), a.begin_knoop("bol")], [[], "haal"], "weg erna: het is op, en het gesprek gaat daar verder")

func test_de_draad_weer_oppakken() -> void:
	_proefje()
	Staat.pak("koek")
	a.voer_uit(a.knoop("bol", a.begin_knoop("bol", "koek"))["dan"])
	gelijk([Staat.tas, a.begin_knoop("bol")], [[], "dank"], "de koek is op: hier gaat het verder")
	waar(a.uitspeelbaar(), "en uit te spelen")
	for keer in 3:
		weg_bij = "lees"
		_praat("bol", a.begin_knoop("bol"))
		gelijk(a.begin_knoop("bol"), "haal", "het recept niet gelezen: Bol legt het weer neer")
	_praat("bol", a.begin_knoop("bol"))
	waar(a.is_klaar(), "gelezen")
	gelijk(a.begin_knoop("bol"), "hallo", "daarna een gewoon gesprek")

## Een nieuwere aflevering kan een vlag anders noemen. Is het verhaal dan niet meer uit te spelen, dan begint het opnieuw.
func test_vastgelopen_opslag() -> void:
	_proefje()
	Staat.zet("ligt:koek", "")
	waar(not a.uitspeelbaar(), "een koek die nergens meer is")
	Staat.plek = "bosrand"
	Staat.zet("zag:bol.hallo")
	a.herstel()
	gelijk([a.voorwerpen("vijver")[0]["id"], Staat.plek, Staat.heeft("zag:bol.hallo")], ["koek", "bosrand", true], "ligt er weer, en verder blijft alles")
	a.gegevens["gesprekken"]["bol"]["geef"][0]["als"] = ["niet", "op"]
	Staat.verhaal["begonnen"] = true
	Staat.pak("koek")
	for v: String in ["op", "lint:vijver", "was:vijver"]: Staat.zet(v)
	waar(not a.uitspeelbaar(), "de koek is al gegeven, het recept is weg")
	a.herstel()
	waar(a.uitspeelbaar(), "nu wel")
	gelijk([Staat.plek, Staat.tas, Staat.heeft("op"), Staat.verhaal.has("begonnen"), Staat.heeft("lint:vijver"), Staat.waarde("lot:kleur")], ["", [], false, false, true, "rood"], "vooraan, met de lintjes")

func test_per_en_vaste_zinnen() -> void:
	_proefje()
	var z := a.zinnen([["a", "komma", "blij", "Een."], {"per": "kleur", "blauw": [["b", "komma", "blij", "Blauw."]], "anders": [["c", "bol", "sip", "Ander."]]}])
	gelijk(z, [{"id": "a", "wie": "komma", "gevoel": "blij", "tekst": "Een."}, {"id": "c", "wie": "bol", "gevoel": "sip", "tekst": "Ander."}], "per")
	gelijk(a.zinnen(z), z, "wat uitgewerkt is blijft zo")
	gelijk([a.waarde("kleur"), a.waarde("op"), a.waarde("bestaat_niet")], ["rood", "nee", ""], "loting, afgeleid, geen naam")
	gelijk([a.vaste_zin("weiger")["id"], a.vaste_zin("weiger")["id"], a.vaste_zin("weiger")["id"], a.vaste_zin("bestaat_niet")], ["w1", "w2", "w1", {}], "om de beurt")

func test_gevolgen_op_volgorde() -> void:
	_proefje()
	var per := {"per": "op", "nee": [["n", "komma", "blij", "Nee."]], "ja": [["j", "komma", "blij", "Ja."]]}
	var rest := a.voer_uit([["zeg", per], ["zet", "op"], ["kijk", per], ["geef", "vis"], ["geluid", "plop"], ["lees", "bord"], ["neem", "vis"], ["zeg", per]])
	gelijk(rest.slice(0, 3).map(func(g: Array) -> Array: return [g[0], g[1]["id"] if g[1] is Dictionary else g[1]]), [["zeg", "n"], ["kijk", "j"], ["geluid", "plop"]], "elke zin zoals het op dat moment is")
	gelijk([Staat.heeft("op"), Staat.tas, rest.slice(3)], [true, ["vis"], [["lees", "bord"], ["neem", "vis"], ["zeg", per]]], "tot het lezen; daar kan het kind weg")
	a.voer_uit([["wis", "op"], ["neem", "vis"]])
	gelijk([Staat.heeft("op"), Staat.tas], [false, []], "gewist en genomen")

func test_een_tik() -> void:
	_proefje()
	gelijk(a.tik("vijver", "bord"), [["lees", "bord"]], "een bord")
	gelijk(_zin(a.tik("vijver", "eend")), "eend_nee", "kijken")
	gelijk([a.tik("vijver", "kikker"), a.tikbaar("vijver"), a.namen("vijver")["eend"]], [[], ["eend", "bord"], "de eend"], "geen ding van het verhaal")
	gelijk(_zin(a.tik("vijver", "eend", "vis")), "eend_nee", "een vis die je niet hebt telt niet")
	Staat.pak("vis")
	gelijk(_zin(a.tik("vijver", "bord", "vis")), "w1", "past niet")
	gelijk(a.toestanden("vijver"), {"eend": {"beeld": "eend_dun", "lus": false}}, "voor")
	a.voer_uit(a.tik("vijver", "eend", "vis"))
	gelijk([Staat.tas, a.toestanden("vijver")], [[], {"eend": {"beeld": "eend_dik", "lus": true}}], "na")
	gelijk(_zin(a.tik("vijver", "eend")), "eend_vol", "nu een andere regel")

func test_uitgangen() -> void:
	_proefje()
	waar(a.uitgang("vijver", "bosrand")["open"], "gewoon open")
	gelijk(a.uitgang("bosrand", "boomhut"), {"open": false, "dan": [["lees", "bord"]]}, "de ladder")
	waar(a.uitgang("boomhut", "bosrand")["open"], "eruit mag altijd")
	gelijk(_zin(a.uitgang("bosrand", "openplek")["dan"]), "d1", "doet niet mee")
	waar(not a.uitgang("vijver", "nergens")["open"], "bestaat niet")
	waar("boomhut" in a.dicht("bosrand"), "dicht")
	Staat.zet("ladder")
	waar(a.uitgang("bosrand", "boomhut")["open"] and not "boomhut" in a.dicht("bosrand"), "ladder neer")

func test_wie_waar_is() -> void:
	_proefje()
	gelijk(a.dieren("vijver"), [{"id": "bol", "plaat": "kangoeroe@bakker", "staplek": "gast", "gesprek": "bol", "wacht": true}], "Bol, met een wolkje")
	a.knoop("bol", "hallo")
	gelijk(a.dieren("vijver")[0]["wacht"], false, "alleen kletspraat")
	Staat.zet("vraag")
	gelijk(a.dieren("vijver")[0]["wacht"], true, "iets nieuws te vragen")
	Staat.zet("gehaald")
	gelijk([a.dieren("vijver"), a.dieren("bosrand")[0]["gesprek"], a.dieren("bosrand")[0]["wacht"]], [[], "", false], "de eerste regel die klopt telt")

func test_leesding() -> void:
	_proefje()
	gelijk(a.leesding("bord"), {"id": "bord", "soort": "bord", "titel": "Een bord", "regels": [{"id": "r1", "tekst": "Dag."}],
		"voor": [{"id": "z", "wie": "bol", "gevoel": "blij", "tekst": "Dag."}], "na": [], "dan": [["zet", "bord"]]}, "bord")
	gelijk(a.leesding("bestaat_niet"), {}, "geen leesding")

func test_hints() -> void:
	_proefje()
	gelijk([a.hint("vijver")["id"], a.hint("boomhut")["id"]], ["water", "ver"], "eerst wat bij dit gebied hoort, anders de eerste die klopt")
	gelijk([a.hint("boomhut")["zin"]["id"], a.hint("boomhut")["zin"]["id"], a.hint("boomhut")["trede"]], ["h2", "h3r", 3], "een trede verder, met de loting, en daar blijft het")
	Staat.zet("haast")
	gelijk(a.hint("vijver")["id"], "nu", "dringend gaat voor")
	gelijk(a.hint("vijver")["trede"], 2, "elke hint houdt zijn eigen trede")

func test_doelen_en_sporen() -> void:
	_proefje()
	gelijk([a.doelen(), a.sporen()], [[{"id": "een", "tekst": "Een", "klaar": false}], [{"id": "s", "tekst": ""}]], "vooraan")
	Staat.zet("op")
	gelijk([a.doelen().map(func(d: Dictionary) -> bool: return d["klaar"]), a.sporen()], [[true, false], [{"id": "s", "tekst": "Rood haar."}]], "onderweg")

## Het verhaal kan uit zijn zonder dat Oma Dons alles vertelde. Dan stuurt Komma het kind niet meer naar haar toe.
func test_na_het_feest_geen_hint_van_het_begin() -> void:
	_begin()
	for v: String in ["regel1", "regel2", "regel3", "dader_bekend", "wind_terug", "feest_klaar"]: Staat.zet(v)
	Staat.zet("begin_klaar", false)
	gelijk(a._welke_hint("strand")["id"], "na", "loop maar lekker rond")

## Wie tikt krijgt niet te horen dat hij hardop moet lezen.
func test_een_zin_die_past_bij_hoe_het_kind_speelt() -> void:
	var laatste := func() -> String: return a.zinnen(a.knoop(str(a.gegevens["wereld"]["start"]["dan"][0][1]), a.begin_knoop(str(a.gegevens["wereld"]["start"]["dan"][0][1])))["zeg"])[-1]["tekst"]
	var was := Oor.nu
	Oor.nu = "klaar"
	Staat.stel_in("liever_tikken", false)
	waar(laatste.call().contains("hardop"), "voorlezen: %s" % laatste.call())
	Staat.stel_in("liever_tikken", true)
	waar(laatste.call().contains("hardop"), "tikken staat uit: %s" % laatste.call())
	Oor.tikken_mag = true
	waar(laatste.call().contains("tik erop"), "tikken: %s" % laatste.call())
	Staat.stel_in("liever_tikken", false)
	Oor.nu = "geen"
	waar(laatste.call().contains("tik erop"), "zonder oor: %s" % laatste.call())
	Oor.tikken_mag = false
	waar(laatste.call().contains("hardop"), "zonder oor wacht het verhaal: %s" % laatste.call())
	Oor.nu = was
