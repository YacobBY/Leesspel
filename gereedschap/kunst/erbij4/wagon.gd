# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jouw wagon na aflevering 4: in de nacht is het kind hier niet, zijn bed staat dan in de kristalgang. De ochtend erna staat het er weer, met aarde bij de poten (bed_aarde) en een krasje
## in het voeteneind (bed_kras; dat blijft, ook in aflevering 5 en 6). Blijft ook: het briefje van de zon in een potje, het derde bord, wat jouw regel doet (een schaal koek, een boek als bed,
## een natte broek die danst) en, naar je geheim, een lantaarntje bij het ronde hoopje. De poot die daar zwaait staat in het vel `slaap`.
## Kluit in zijn kuil (kuil hieronder) slaapt nu op de markt: alleen nog een model.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const Drie := preload("res://erbij3/wagon.gd")
const W := preload("res://plekken/wagon/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT
const LEVEND := N.LEVEND + ["plankkras", "kuil4", "zonpotje", "koekschaal", "boekbed", "broekdans", "kuilvorm", "pan4", "bedkras", "beduitkras", "bedaarde", "hooplicht"]
const REGELS := {"alle": {"laat": ["zonpotje", "broekdans", "bedkras", "beduitkras", "bedaarde"]}}
const HOOPJE := [117, 71]
const NA := "slot_klaar"

static func tabel() -> Dictionary:
	return N.tabel().merged({"plankkras": plankkras, "kuil4": kuil, "kuilvorm": Drie.kuil, "zonpotje": zonpotje, "bord3": bord, "koekschaal": koekschaal, "boekbed": boekbed, "broekdans": broekdans, "bedkras": bedkras, "beduitkras": beduitkras, "hooplicht": hooplicht, "bedaarde": bedaarde, "pan4": pan, "gewoon_hoopje": M.hoopje})

static func bouw(e) -> void:
	e.vreemd("hoopje", "", ["hoopje#0"], HOOPJE[0], HOOPJE[1])
	e.ding("kuil", [["kuil4", "kuilvorm", {"sneeuw": true}]], 130, 75, {"schaduw": false})
	# --- blijft
	e.bij("plank", [["plank_kras", "plankkras", {}]], {"atlas": "dal4", "avond": {"nacht": true}, "lichtje": [-3, -8, 30]})
	e.bij("bed", range(4).map(func(k): return ["bed_kras#%d" % k, "bedkras", {"beeld": k}]), {"atlas": "dal4", "avond": {}})
	var bed: Dictionary = e.p.dingen.filter(func(d): return d.id == "bed")[0]
	e.dingen.append({"id": "bed", "atlas": "dal4", "plaat": "bed_kras#0", "x": bed.x, "z": bed.z, "y": bed.y, "d": bed.d, "ver": false, "beeld": ["bed_kras#0"], "avond": "bed_kras#0@avond", "ms": 200, "lus": false})
	e.ding("bed_uit", [["bed_uit_kras", "beduitkras", {}]], 42, 56, {"atlas": "dal4", "y": 8, "d": 14, "schaduw": false, "avond": {}, "als": ["dal", "bord3", "bed"]})
	e.ding("bed_aarde", [["bed_aarde", "bedaarde", {}]], bed.x, bed.z, {"y": bed.y, "d": bed.d + 1, "schaduw": false, "als": ["wakker"]})
	e.ding("bed_aarde_", [["bed_aarde_uit", "bedaarde", {"uit": true}]], bed.x, bed.z, {"y": bed.y, "d": bed.d + 1, "schaduw": false, "als": ["wakker"]})
	e.dingen.pop_back()                                                    # hetzelfde ding, voor als je bed naar buiten steekt
	e.ding("zonpotje", [["zonpotje", "zonpotje", {}], ["zonpotje#1", "zonpotje", {"beeld": 1}], ["zonpotje#2", "zonpotje", {"beeld": 2}]], 61, 64, {"atlas": "dal4", "y": 8, "d": 10, "schaduw": false, "als": NA, "avond": {"nacht": true}})
	e.ding("bord_c", range(3).map(func(k): return ["bord_c#%d" % k, "bord3", {"glans": k}]), 137, 92, {"atlas": "dal4", "lus": 3, "ms": 560, "als": NA})
	e.ding("koekschaal", [["koekschaal", "koekschaal", {}], ["koekschaal#1", "koekschaal", {"beeld": 1}], ["koekschaal#2", "koekschaal", {"beeld": 2}]], 78, 74, {"atlas": "dal4", "schaduw": ["klos", {"r": 5.8, "h": 14}], "als": ["en", NA, ["dal", "bord4", "koek"]]})
	e.ding("klompje", [["boekbed", "boekbed", {}], ["boekbed#1", "boekbed", {"beeld": 1}]], 74, 60, {"atlas": "dal4", "y": 8, "d": 6, "schaduw": false, "als": ["en", NA, ["dal", "bord4", "boek"]]})
	e.ding("natte_broek", range(4).map(func(k): return ["natte_broek#%d" % k, "broekdans", {"beeld": k}]), 120, 60, {"atlas": "dal4", "lus": 4, "ms": 210, "d": 2, "schaduw": false, "als": ["en", NA, ["dal", "bord4", "was"]], "vlak": [212, 190, 40, 44]})
	# links van het hoopje, in de vrije sneeuw: los van het rode bordje, de kuil en de borden. Kluit staat daarom op zijn eigen plek (bij_kuil: [95, 80, 0])
	e.ding("lantaarntje", [["lantaarntje", "hooplicht", {}]], HOOPJE[0] - 9, HOOPJE[1] + 7, {"atlas": "dal4", "als": ["en", NA, ["dal", "geheim", "licht"]], "schaduw": false, "avond": {}})
	e.ding("pan", [["pan#0", "pan4", {"beeld": 0}], ["pan#1", "pan4", {"beeld": 1}], ["pan#2", "pan4", {"beeld": 2}]], 66, 82, {"atlas": "dal4", "lus": 3, "ms": 380, "schaduw": ["klos", {"r": 5.4, "h": 10}], "als": ["later"]})      # pas in aflevering 6

static func gegevens() -> Dictionary:
	return {"niet_samen": ["pan", "koekschaal", "klompje", "bed_uit"], "blok_ook": ["koekschaal"], "samen": [["speler", "maatje", "gast", "gast2"]], "grapjes": [
		{"id": "bed", "ding": "bed", "geluid": "boing", "zin": "Boing! Ik ben een bed, geen trein.",
			"doet": [{"beeld": "bed_kras#1", "ms": 120}, {"beeld": "bed_kras#2", "ms": 160}, {"beeld": "bed_kras#1", "ms": 140}, {"geluid": "boing"}, {"beeld": "bed_kras#2", "ms": 160}, {"beeld": "bed_kras#1", "ms": 120}, {"beeld": "bed_kras#0", "ms": 100}],
			"derde": [{"beeld": "bed_kras#1", "ms": 300}, {"geluid": "boing"}, {"beeld": "bed_kras#3", "ms": 700}, {"schud": 3}, {"beeld": "bed_kras#3", "ms": 1200}, {"geluid": "schuiffluit_neer"}, {"beeld": "bed_kras#1", "ms": 200}, {"beeld": "bed_kras#0", "ms": 100}]},
		{"id": "koekschaal", "ding": "koekschaal", "geluid": "tjilp", "zin": "Eén voor jou. En één voor mij. En nog één.", "doet": [{"beeld": "koekschaal#1", "ms": 260}, {"beeld": "koekschaal", "ms": 180}, {"beeld": "koekschaal#1", "ms": 260}, {"geluid": "hap"}, {"beeld": "koekschaal#2", "ms": 1100}, {"deeltjes": "kruimel"}, {"beeld": "koekschaal", "ms": 100}]},
		{"id": "klompje", "ding": "klompje", "als": ["en", NA, ["dal", "bord4", "boek"]], "geluid": "papier", "zin": "Ik lees mijzelf. Het wordt spannend.", "doet": [{"beeld": "boekbed#1", "ms": 700}, {"geluid": "papier"}, {"beeld": "boekbed", "ms": 200}, {"beeld": "boekbed#1", "ms": 700}, {"beeld": "boekbed", "ms": 100}]},
		{"id": "natte_broek", "ding": "natte_broek", "geluid": "vlag", "zin": "Ik dans tot ik droog ben.", "doet": [{"hop": 5}, {"hop": 3}, {"deeltjes": "druppel"}]},
		{"id": "lantaarntje", "ding": "lantaarntje", "geluid": "tinkel", "doet": [{"schud": 1}, {"deeltjes": "ster"}]}]}

const OUD := ["blikje_plank", "scherf", "bord_b"]
const STANDEN := [
	{"naam": "de ochtend erna: aarde bij je bed", "licht": "dag", "met": OUD + ["steen", "bed_aarde"], "beeld": {"bord_a": "bord_a#0", "raam": "raam_sneeuw", "plank": "plank_kras", "kuil": "kuil4"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "je bed steekt uit (keuze uit 3)", "licht": "dag", "met": OUD + ["steen", "bed_aarde", "bed_uit"], "beeld": {"bord_a": "bord_a#0", "raam": "raam_sneeuw", "plank": "plank_kras", "kuil": "kuil4", "bed_aarde": "bed_aarde_uit"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "thuis: koek, een poot", "licht": "dag", "met": OUD + ["zonpotje", "bord_c", "koekschaal", "steen", "bed_aarde"], "beeld": {"bord_a": "bord_a#0", "raam": "raam_sneeuw", "plank": "plank_kras", "kuil": "kuil4"}, "los": [["slaap", "poot_zwaait#2", 227, 284]], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "thuis: een boek, en een lichtje", "licht": "avond", "met": OUD + ["zonpotje", "bord_c", "klompje", "lantaarntje", "steen", "bed_aarde"], "beeld": {"bord_a": "bord_a#0", "raam": "raam_avond", "plank": "plank_kras", "kuil": "kuil4"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "thuis: een natte broek", "licht": "avond", "met": OUD + ["zonpotje", "bord_c", "natte_broek", "lantaarntje", "steen"], "beeld": {"bord_a": "bord_a#0", "raam": "raam_avond", "plank": "plank_kras", "kuil": "kuil4"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "in de lente", "licht": "dag", "jaar": "lente", "met": OUD + ["zonpotje", "bord_c", "koekschaal", "lantaarntje", "natte_broek", "steen"], "weg": ["kuil"], "beeld": {"bord_a": "bord_a#0"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "in de zomer", "licht": "dag", "jaar": "", "met": OUD + ["zonpotje", "bord_c", "klompje", "lantaarntje", "natte_broek", "steen"], "weg": ["kuil"], "beeld": {"bord_a": "bord_a#0"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]

## Het lichtje bij het hoopje: een lantaarntje dat ook overdag een warme krans in de sneeuw geeft.
static func hooplicht(_p := {}) -> Art.Plaat:
	var krans := Image.create_empty(51, 35, false, Image.FORMAT_RGBA8)
	for y in 35: for x in 51:
		var d := Vector2((x - 25) / 25.0, (y - 17) / 17.0).length()
		if d < 1.0 and (d < 0.84 or (x + y) % 2): krans.set_pixel(x, y, Color(Palet.VUUR, 0.42) if d < 0.42 else (Color(Palet.LICHT_D, 0.62) if d < 0.7 else Color(Palet.LICHT_D, 0.34)))
	return M.samen([[Art.Plaat.new(krans, -25, -22), 0, 0], [Art.bak(N.lantaarn({"klein": true})), 0, 0]])

## Je bed met het krasje in het voeteneind: een poot en een hart (N.krasje, zoals op de mijnkar in de gang). beeld 0 tot 3: de vier beeldjes van het bed.
static func bedkras(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return M.samen([[Art.bak(W.bed(p)), 0, 0], [N.krasje([0, 1, -3, 0][k]), 0, 0]])

static func beduitkras(_p := {}) -> Art.Plaat: return M.samen([[Art.bak(Drie.bed_uit({})), 0, 0], [N.krasje(), 0, 0]])

## Kruimels en kluitjes aarde bij de poten van je bed: het kwam vannacht terug door een gang. Voetpunt = dat van het bed.
static func bedaarde(p := {}) -> Array:
	var v: Array = []
	var ver := 19 if p.get("uit", false) else 0
	for q: Array in [[-9, 6, 2.0], [11, 6, 2.5], [15, 3, 1.4], [6, 8, 0.9], [2, 7, 0.5], [16, 8, 0.6], [-4, 8, 0.6], [13, 10, 0.5]]:
		for x in range(-4, 5):
			for z in range(-4, 5):
				var d := Vector2(x, z).length() / float(q[2])
				if d > 1.0: continue
				var h := maxi(1, roundi((1.0 - d * d) * 2.2))
				for y in h: v.append({"x": int(q[0]) + x, "y": y - (8 if ver else 0), "z": int(q[1]) + z + ver, "k": Palet.AARDE[2 + Ruis.heel(x + int(q[0]), z * 3 + y, 5) % 3]})
	return v

## De plank zonder steen: waar hij lag staat een krasje in de wand, een poot en een hart. Precies in de opening tussen de scherf en het blikje; in het donker valt het lamplicht erin.
static func plankkras(p := {}) -> Art.Plaat:
	return M.samen([[Teken.vel(["a.a.a", ".aaa.", ".aaa.", "..a..", "aa.aa", "aaaaa", ".aaa.", "..a.."], {"a": Palet.HOUT[6] if not p.get("nacht", false) else Palet.LICHT_D}, 0, 0), -6, -12], [Art.bak(W.plank()), 0, 0]])

## De kuil van Kluit met Kluit erin: zijn helm, twee oren, twee tanden, en een belletje dat groeit. 2 beeldjes.
static func kuil(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"d": Color("#5F587A"), "g": Palet.STEEN[3], "G": Palet.STEEN[4], "p": Palet.ROZE[2], "h": Palet.ZAND[1], "H": Palet.ZAND[3], "b": Palet.HOUT[4], "w": WIT[0], "k": N.OOG, "n": Palet.ROZE[3], "c": Palet.BLAUW[1], "o": Color("#FFFDF6")}
	var kop := Teken.vel(["...dd.......dd...", "..dggd.....dggd..", "..dgpgd...dgpgd..", "..dgppd...dppgd..", "...dppgdddgppd...", "...ddhhhhhhhdd...", "..dhhhhhhhhhhHd..", ".dbbbbbbbbbbbbbd.", "dhhhhhhhhhhhhhHHd", ".dddddddddddddHd.", "..dggggwwwggggGd.", "..dgkkgwwwgkkgGd.", "..dggggwnwggggGd.", "...dgwwwwwwwgGd..", "....dddwdwdddd..."], kl)
	var voor: Array = Drie.kuil({"sneeuw": true}).filter(func(q): return q["x"] >= 5 or q["z"] >= 5)
	var bel := Teken.vel([[".cc.", "co.c", "c..c", ".cc."], ["..ccc..", ".c...c.", "co....c", "c.....c", "c.....c", ".c...c.", "..ccc.."]][k], kl)
	var lamp := Teken.vel(["..h..", ".hrh.", "drrrd", "dyyyd", "dyvyd", "dyyyd", "ddddd"], {"h": Palet.HOUT[5], "r": Palet.ROOD[2], "d": Color("#5F587A"), "y": Palet.LICHT, "v": Palet.VUUR})
	var lijst: Array = [[Art.bak(Drie.kuil({"sneeuw": true})), 0, 0], [kop, 0, 4 - k], [Art.bak(voor, false), 0, 0], [bel, 10, -4], [lamp, -21, -2]]          # een lampje op de rand: ook een graver mag een lichtje aan
	if p.get("nacht", false): lijst.push_front([N.halo(24, 18), -21, -5])
	return M.samen(lijst)

## Een glazen potje op een kistje, met een briefje erin dat licht geeft. (De plank is vol: daar zou niemand het zien.) 1, 2: het briefje draait om.
static func zonpotje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"d": Color("#7A6A8E"), "g": Palet.BLAUW[0], "G": Palet.BLAUW[1], "l": Palet.LICHT, "L": Palet.LICHT_D, "v": Palet.VUUR, "r": Palet.ROOD[2], "R": Palet.ROOD[3]}
	var vel := Teken.vel([["..ddddd..", ".drrrrRd.", "..ddddd..", ".dggggGd.", "dggLLLgGd", "dgLlllLGd", "dgLvlvLGd", "dgLlllLGd", "dgLvvlLGd", "dggLLLgGd", ".ddddddd."],
		["..ddddd..", ".drrrrRd.", "..ddddd..", ".dggggGd.", "dgggLggGd", "dggLlLgGd", "dggLvLgGd", "dggLlLgGd", "dggLvLgGd", "dgggLggGd", ".ddddddd."],
		["..ddddd..", ".drrrrRd.", "..ddddd..", ".dggggGd.", "dgLgggLGd", "dgLLlLLGd", "dgLvlvLGd", "dgLLlLLGd", "dgLggLLGd", "dggggggGd", ".ddddddd."]][k], kl)
	var kist: Array = []
	Vorm.bx(kist, -2, 0, -2, 5, 4, 5, Palet.HOUT[3])
	Vorm.verf(kist, -2, 2, 1, 1, -2, 2, Palet.HOUT[4])
	Vorm.verf(kist, -2, 2, 3, 3, -2, 2, Palet.HOUT[1])
	return M.samen([[Art.bak(kist), 0, 0], [N.halo(24, 20) if p.get("nacht", false) else N.halo(13, 11), 0, -11], [vel, 0, -7]])

## Het derde bord op het derde paaltje, met een hartje waar de tweede regel ophoudt.
static func bord(p := {}) -> Array:
	var g: int = p.get("glans", 0)
	var v: Array = W.bordje({"bord": true, "glans": g})
	Vorm.verf(v, -4, 5, 9, 15, 2, 2, Palet.HOUT[1])
	for q in [[14, -4, -1], [14, 1, 4], [12, -4, 2], [10, -4, -2], [10, 0, 1]]:
		for x in range(q[1], q[2] + 1): Vorm.verf(v, x, x, q[0], q[0], 2, 2, Palet.GEEL[0] if posmod(x * 2 + q[0] + g * 3, 9) == 0 else Palet.HOUT[5])
	for q in [[4, 11], [5, 10], [3, 11], [4, 10], [5, 11], [4, 9]]: Vorm.verf(v, q[0], q[0], q[1], q[1], 2, 2, Palet.ROOD[2])
	return v

## Een krukje met een schaal koek; op de rand een roodborstje. 1: het pikt, 2: het heeft een koek in zijn bek.
static func koekschaal(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for q in [[-4, -4], [4, -4], [-4, 4], [4, 4]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(q[0] * 0.7, 8, q[1] * 0.7), 0.3, Palet.HOUT[4])
	Vorm.cil(v, 0, 8, 0, 5.8, 1, Palet.HOUT[2])
	Vorm.cil(v, 0, 9, 0, 5.8, 1, Palet.HOUT[1])
	Vorm.cil(v, 0, 10, 0, 3.0, 1, Palet.BLAUW[3])
	Vorm.cil(v, 0, 11, 0, 5.4, 1, Palet.BLAUW[2], 5.8)
	Vorm.cil(v, 0, 12, 0, 5.2, 1, WIT[0])
	for q: Array in [[-2, 12, -2, 0], [2, 12, -2, 1], [-2, 12, 2, 1], [2, 12, 2, 0], [0, 14, 0, 1], [-1, 14, -3, 0], [-1, 16, -1, 0]]:
		if k == 2 and q[1] == 16: continue
		Vorm.cil(v, q[0], q[1], q[2], 2.6, 2, Palet.HERFST[2] if q[3] == 0 else Palet.HERFST[3])
		for s in [[0, 0], [1, -1], [-1, 1], [2, 1]]: Vorm.bx(v, q[0] + s[0], q[1] + 1, q[2] + s[1], 1, 1, 1, Palet.HOUT[5])
	var kl := {"d": Color("#6E4F48"), "h": Color("#B08B72"), "H": Color("#8F6D5E"), "r": Color("#EE8A5C"), "w": Color("#FBEBD3"), "k": N.OOG, "y": Palet.HOUT[5], "c": Palet.HERFST[2], "C": Palet.HERFST[4]}
	var vogel: Array = [["..ddd......", ".dhhhd.....", "ydkhhhdd...", ".drrhhHHd..", ".drrrhHHHd.", ".dwrrhHHHdd", "..dwwwHHdhd", "...dddd..dd", "....y.y...."], ["...........", "......ddd..", "..dddhHHHd.", ".dhhhHHHHdd", "ydkhrHHHdhd", ".drrrwwdd.d", "..ddddd....", "....y.y....", "..........."],
		["..ddd......", ".dhhhd.....", "CdkhhhdD...", "cCrrhhHHd..", "Cdrrrhhhhd.", ".dwrrhHHHdd", "..dwwwHHdhd", "...dddd..dd", "....y.y...."]][k]
	if k == 2: vogel = vogel.map(func(r: String) -> String: return r.replace("D", "d"))
	return M.samen([[Art.bak(v), 0, 0], [Teken.vel(vogel, kl), 0, -36]])

## Een dik rood boek als bed voor Komma, met een kussentje en een lintje. 1: de kaft wipt een stukje op.
static func boekbed(p := {}) -> Array:
	var v: Array = []
	var op := int(p.get("beeld", 0) == 1)
	var r: Array = Palet.ROOD
	Vorm.bx(v, -6, 0, -4, 13, 1, 9, r[3])
	Vorm.bx(v, -6, 1, -4, 1, 3, 9, r[3])
	Vorm.bx(v, -5, 1, -4, 11, 3, 8, WIT[1])
	Vorm.verf(v, -5, 5, 2, 2, -4, 3, WIT[2])
	for x in range(-6, 7): Vorm.bx(v, x, 4 + (op * maxi(0, (x + 2) / 4)), -4, 1, 1, 9, r[2])
	for x in range(-4, 5, 8): for z in range(-3, 4): Vorm.bx(v, x, 5 + (op * maxi(0, (x + 2) / 4)), z, 1, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, 7, 2, 1, 2, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, 8, 1, 1, 1, 1, 1, Palet.GEEL[3])
	Vorm.ell(v, -2, 6, 0, 2.2, 1.5, 2.8, Palet.BLAUW[1], {"e": 2.6, "ymin": 5})
	Vorm.verf(v, -4, 0, 7, 7, 0, 0, WIT[0])
	for x in range(1, 5): for z in range(-3, 4): Vorm.bx(v, x, 5 + (op * maxi(0, (x + 2) / 4)), z, 1, 1, 1, Palet.MINT[2] if (x + z) % 2 else Palet.MINT[1])
	return v

## De groene broek danst aan een lijn van de wagon naar de paal; er vallen druppels af. 4 beeldjes. Voetpunt = dat van de paal.
static func broekdans(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g: Array = [Palet.MINT[0], Palet.MINT[1], Palet.MINT[2], Palet.MINT[3], Palet.MINT[5]]
	const B := 34
	const H := 34
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var vol := {}
	var wip: float = [0.0, 1.0, 0.0, -1.0][k]
	for y in 24:
		for x in 14:
			var been := 0 if x < 7 else 1
			if y > 8 and x in [6, 7]: continue
			var dx := wip * (y / 7.0) * (1.0 if y < 10 else 0.4)
			var dy := 0.0
			if y > 9:                                                         # om de beurt schopt er een been opzij
				var schop := 1.0 if (k == 1 and been == 1) or (k == 3 and been == 0) else 0.2
				dx += (y - 9) * 0.55 * schop * (1 if been else -1)
				dy -= (y - 9) * 0.35 * schop
			var c: Color = g[1] if posmod(x + y / 6, 5) else g[2]
			if y < 3: c = g[3]
			elif x in [0, 7]: c = g[0]
			elif x in [5, 13] or y > 21: c = g[3]
			if y in [10, 11, 12] and x in [2, 3, 4]: c = Palet.GEEL[2] if (x + y) % 2 else Palet.GEEL[3]       # een lapje
			vol[Vector2i(10 + x + roundi(dx), 4 + y + roundi(dy))] = c
	for q: Vector2i in vol: for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var w := q + s
		if not vol.has(w) and w.x >= 0 and w.y >= 0 and w.x < B and w.y < H: img.set_pixelv(w, g[4])
	for q: Vector2i in vol: if q.x >= 0 and q.x < B and q.y < H: img.set_pixelv(q, vol[q])
	for x: int in [12, 21]: for y in 4: img.set_pixel(x, 1 + y, Palet.HOUT[1] if y < 3 else Palet.HOUT[4])
	for d in [[9, 29 + k], [24, 28 + (k + 2) % 4]]: if d[1] < H: img.set_pixel(d[0], d[1], Palet.WATER[3])
	return M.samen([[M.draad(-6, -60, -52, -78, 9.0, Palet.HOUT[4]), 0, 0], [Art.Plaat.new(img, -17, 0), -27, -63]])

## De pan van Knol, zonder Knol: op drie stenen, met de lepel erin en een sliertje damp. 3 beeldjes.
static func pan(p := {}) -> Art.Plaat:
	var v: Array = []
	for q in [[-4, 3], [4, 3], [0, -4]]: Vorm.ell(v, q[0], 1, q[1], 2.0, 1.8, 2.0, Palet.STEEN[3], {"ymin": 0})
	for q in [[0, 1], [1, -1], [-1, 0]]: Vorm.bx(v, q[0], 0, q[1], 2, 1, 1, Palet.VUUR if q[0] else Palet.HOUT[5])
	Vorm.cil(v, 0, 3, 0, 5.4, 7, Palet.BLAUW[3])
	Vorm.cil(v, 0, 9, 0, 5.9, 1, Palet.BLAUW[1])
	Vorm.cil(v, 0, 9, 0, 4.6, 1, Palet.HERFST[2])
	Vorm.verf(v, -9, 9, 5, 5, -9, 9, WIT[0])
	for z in [-8, 6]: Vorm.bx(v, -1, 7, z, 3, 2, 2, Palet.BLAUW[4])
	for q in [[-2, -1], [1, 2], [2, -2]]: Vorm.bx(v, q[0], 10, q[1], 1, 1, 1, [Palet.HERFST[1], Palet.GRAS[3]][absi(q[0]) % 2])
	Vorm.tak(v, Vector3(1, 9, -1), Vector3(5, 17, -5), 0.0, Palet.HOUT[2])
	return M.samen([[Art.bak(v), 0, 0], [N.damp(int(p.get("beeld", 0)), 14, 2), -4, -20], [N.damp(int(p.get("beeld", 0)) + 1, 11, 4), 4, -18]])
