# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt in de lange nacht. Oma Dons en een tweede lopen er te slapen: een bankje met drie mussen, een waslijn met stijf bevroren was, een plas waar de maan in staat.
## De hoedenkraam is opgeruimd: daar staat nu jouw sneeuwdier (het slaapwandelde ook, kijk maar naar de sleep in de sneeuw). De hoedenkar is een bed, en achter het open
## luik staat het lege bed van Tuur. Alle hindernissen liggen voor de put of rechts ernaast; erachter zou je de slapers niet zien.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const Drie := preload("res://erbij3/markt.gd")           ## de leunstoel van aflevering 3
const Markt := preload("res://plekken/markt/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const WEG := ["feestbord", "ballonnen", "duif", "kraam"]            ## en uit aflevering 3 haar vier dingen van het sneeuwdier: dezelfde ids staan hieronder op een andere plek
const LEVEND := N.LEVEND + ["was_kleed", "was_broek", "hoopje_slaap", "luik4", "kopje"]
const REGELS := {"winter": {"dun": {"karbed": 0.25, "bank": 0.8}, "kaal": ["luik4"]}}

const DIER := [94, 42]                ## hier staat het sneeuwdier in aflevering 4 (in 3: 93, 67)
const WAS_DIER := [93, 67]
const PAAL := [77, 21]               ## de paal van de waslijn
const LIJN := [-81, 9, 9.0]          ## van de top van de paal naar het putdak: dx, dy, hoe diep hij hangt (px)
const TOP := -62                     ## hoogte van de lijn aan de paal, in px
const KAR := [134, 96]

static func tabel() -> Dictionary:
	return N.tabel().merged({"bank": bank, "waspaal": waspaal, "waspaalvorm": waspaalvorm, "was_kleed": was_kleed, "was_broek": was_broek, "zetel": Drie.zetel, "sleep": sleep,
		"karbed": karbed, "luik4": luik, "hoopje_slaap": hoopje_slaap, "kopje": kopje})

static func bouw(e) -> void:
	e.sporen("sporen", [["gans", _ring(138, 226, 68, 41, 40.0, 398.0)], ["streep", [[166, 112], [178, 140], [188, 176], [188, 214], [198, 250], [226, 270], [262, 286]]], ["beer", [[158, 112], [184, 150], [198, 190], [197, 226], [212, 254], [240, 268], [268, 276]]]],
		{"wanneer": ["niet", "zon_op"], "vlak": [184, 226, 60, 50]})
	e.sporen("molspoor", [["mol", [[2, 262], [30, 268], [66, 274], [84, 258], [86, 232], [88, 196], [92, 164], [116, 146], [150, 126], [160, 110]]]], {"wanneer": ["niet", "zon_op"], "vlak": [58, 252, 40, 34], "sterk": 1.15})
	e.ding("plas", [["plas#0", "plas", {"beeld": 0}], ["plas#1", "plas", {"beeld": 1}], ["plas_nacht#0", "plas", {"beeld": 0, "diep": true}], ["plas_nacht#1", "plas", {"beeld": 1, "diep": true}]], 97, 70, {"ver": true, "lus": 2, "ms": 900})      # plas_nacht: donkerblauw ijs dat zelf licht geeft
	# --- het sneeuwdier is een eind opgeschoven; ernaast staat een lantaarn
	e.sporen("diersleep", [["baan", [[204, 262], [216, 250], [236, 246]]]])
	for q: Array in [["sneeuwdier", "lijf_rond", 0.0], ["sneeuwdier_kop", "kop_oren", 0.2], ["sneeuwdier_buik", "buik_zaadje", 0.3], ["sneeuwdier_hoed", "hoed_muts", 0.4]]: e.vreemd(q[0], "dal3", [q[1]], DIER[0], DIER[1], {"d": q[2]})
	e.ding("sneeuwlantaarn", [["sneeuwlantaarn", "lantaarn4", {}], ["sneeuwlantaarn_uit", "lantaarn4", {"aan": false}, {"avond": {"aan": false}}]], DIER[0] + 8, DIER[1] + 12, {"avond": {"model": "lantaarnlicht"}})
	# --- het bankje, vooraan links; je stapt er overheen
	e.ding("bank", [["bank", "bank", {}]], 103, 128)
	for q: Array in [["mus_1", -7, {"kleur": "bruin", "bel": 1}], ["mus_2", 0, {"kleur": "grijs", "om": true}], ["mus_3", 6, {"kleur": "rood"}]]:
		e.ding(q[0], [["mus_slaapt_" + q[0].right(1), "mus", q[2]], ["mus_kijkt_" + q[0].right(1), "mus", q[2].merged({"kijk": true})]], 103 + q[1], 128, {"y": 8, "d": 14, "schaduw": false, "vlak": _vak(103 + q[1], 128, 8)})
	# --- de was, stijf bevroren, tussen het putdak en een paal
	e.ding("waslijn", [["waslijn", "waspaal", {}]], PAAL[0], PAAL[1], {"schaduw": ["waspaalvorm"], "vlak": [184, 158, 72, 34]})
	var t := 0.115
	for q: Array in [["kleed_1", "was_kleed", {"scheef": 1}], ["broek_1", "was_broek", {"kleur": "blauw"}], ["kleed_2", "was_kleed", {"scheef": -1}], ["broek_2", "was_broek", {"kleur": "mint", "schop": true}], ["kleed_3", "was_kleed", {"scheef": 0}]]:
		var x := roundi(LIJN[0] * t)
		var y := TOP + roundi(LIJN[1] * t + sin(PI * t) * LIJN[2])
		e.ding(q[0], [["was_" + q[0], q[1], q[2].merged({"dx": x, "dy": y})]], PAAL[0], PAAL[1], {"d": 1, "schaduw": false})
		t += 0.193
	# --- de bedden
	e.ding("leunstoel", [["leunstoel4", "zetel", {"kant": 0}]], 64, 91, {"d": -8})
	e.ding("leunstoel_voor", [["leunstoel4_voor", "zetel", {"kant": 1}]], 64, 91, {"d": 8, "schaduw": false})
	e.ding("kar_achter", [["kar_achter", "karbed", {"kant": 0}], ["leeg4", "leeg4", {}]], KAR[0], KAR[1], {"d": -32, "schaduw": false})
	e.ding("kar", [["kar_bed", "karbed", {"kant": 1}]], KAR[0], KAR[1], {"schaduw": false})
	# --- het bed achter het luik, het hoopje, en wat later blijft
	e.bij("luik", [["luik_open", "luik4", {}], ["luik_leeg", "luik4", {"stand": "leeg"}], ["luik_tuur", "luik4", {"stand": "tuur"}], ["luik_tuur#1", "luik4", {"stand": "tuur", "beeld": 1}]], {"avond": {"nacht": true}, "lichtje": [-15, -8, 40]})
	e.bij("hoopje", [["hoopje_slaap", "hoopje_slaap", {}]])
	e.ding("kopje", [["theekopje#0", "kopje", {"beeld": 0}], ["theekopje#1", "kopje", {"beeld": 1}], ["theekopje#2", "kopje", {"beeld": 2}]], 54, 60, {"atlas": "dal4", "y": 15, "d": 22, "lus": 3, "ms": 380, "schaduw": false, "als": ["en", ["dal", "geheim", "kopje"], "slot_klaar"]})

static func _vak(x: float, z: float, y: float) -> Array:
	return [roundi(150 + (x - z) * 2.0) - 12, roundi(112 + x + z - y * 2.0) - 16, 24, 24]

static func _ring(cx: float, cy: float, rx: float, ry: float, van: float, tot: float) -> Array:
	var uit: Array = []
	for i in 25: uit.append([cx + cos(deg_to_rad(lerpf(van, tot, i / 24.0))) * rx, cy + sin(deg_to_rad(lerpf(van, tot, i / 24.0))) * ry])
	return uit

static func gegevens() -> Dictionary:
	return {
		"staan": {"maatje": [113, 112, 3], "bij_bank": [84, 113, 3], "bij_waslijn": [71, 45, 2], "bij_plas": [90, 65, 0], "kijk": [101, 92, 2], "kijk_maatje": [113, 112, 3], "kar": [KAR[0] - 10, KAR[1] - 10, 0]},
		"eigen_zit": ["kar", "gast"], "wissel": ["kijk", "kijk_maatje", "bij_bank", "bij_waslijn", "bij_plas"],
		"samen": [["speler", "maatje", "bij_bank", "bij_waslijn"], ["speler", "maatje", "bij_waslijn", "bij_plas"], ["speler", "maatje", "bij_bank", "bij_plas"], ["speler", "gast", "bij_plas"]],
		"blok_ook": ["bank"], "blok": [[75, 19, 80, 24]],
		"grapjes": [
			{"id": "kar", "ding": "kar", "geluid": "krak", "zin": "Ik ben nu een bed. Op wielen.", "doet": [{"schud": 2}, {"hop": 2}, {"geluid": "gaap"}, {"schud": 1}],
				"derde_zin": "Wie erin ligt, betaalt met een hoed.", "derde": [{"schud": 1}, {"geluid": "rommel"}, {"hop": 4}, {"schud": 2}, {"geluid": "snurk"}]},
			{"id": "bank", "ding": "bank", "geluid": "krak", "zin": "Zij zitten. Ik sta. Zo is het eerlijk.", "doet": [{"schud": 1}, {"geluid": "tjilp"}, {"wacht": 300}, {"schud": 1}],
				"derde_zin": "Sst! Wij zijn drie bolletjes wol.", "derde": [{"geluid": "snurk"}, {"schud": 1}, {"deeltjes": "sneeuw"}]},
			{"id": "waslijn", "ding": "waslijn", "geluid": "krak", "zin": "Pas op! Wij zijn nu planken.", "doet": [{"schud": 2}, {"geluid": "rinkel"}, {"schud": 1}, {"deeltjes": "sneeuw"}]},
			{"id": "plas", "ding": "plas", "geluid": "tinkel", "zin": "Ik ben de maan. Ik lig even plat.", "doet": [{"beeld": "plas#1", "ms": 300}, {"beeld": "plas#0", "ms": 300}, {"beeld": "plas#1", "ms": 700}, {"beeld": "plas#0", "ms": 100}, {"deeltjes": "ster"}]}],
	}

const LIGT := "slaaptA"
const STANDEN := [
	{"naam": "nacht, twee slapers", "beeld": {"luik": "luik_open"}, "lamp": ["speler", "bij_bank", "bij_waslijn"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "bij_bank"], ["hond@postbode", "bij_waslijn"]]},
	{"naam": "bij de plas, een mus en een kleed weg", "weg": ["mus_2", "kleed_2"], "beeld": {"luik": "luik_leeg", "hoopje": "hoopje_slaap"}, "lamp": ["speler", "bij_plas", "bij_bank"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "bij_plas"], ["vos@schipper", "bij_bank"]]},
	{"naam": "zij liggen in bed", "weg": ["mus_2", "kleed_2"], "beeld": {"luik": "luik_leeg"}, "lamp": ["speler", "gast", "kar"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast", "zit"], ["hond@postbode", "kar", LIGT]]},
	{"naam": "de zon is op", "licht": "dag", "weg": ["sporen", "molspoor", "kleed_2"], "beeld": {"luik": "luik_leeg"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast", "blijA"], ["vos@schipper", "kar", "juichA"]]},
	{"naam": "na het slot", "met": ["kopje"], "licht": "dag", "weg": ["sporen", "molspoor", "kleed_3", "kar_achter"], "beeld": {"luik": "luik_tuur", "kar": ["", "kar#0"]}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast", "zit"]]}]

# ------------------------------------------------------------------ modellen

## Een houten bankje zonder leuning, langs x.
static func bank(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for x in [-9, 7]:
		for z in [-2, 2]: Vorm.bx(v, x, 0, z, 2, 6, 1, h[4])
		Vorm.bx(v, x, 3, -1, 2, 1, 3, h[5])
	Vorm.bx(v, -7, 3, 0, 14, 1, 1, h[4])
	for z in [-3, -1, 1]:
		Vorm.bx(v, -11, 6, z, 23, 2, 2, h[2])
		Vorm.verf(v, -11, 11, 7, 7, z, z, h[1])
	Vorm.verf(v, 11, 11, 6, 7, -3, 2, h[3])
	Vorm.verf(v, -11, 11, 6, 6, 2, 2, h[3])
	for x in [-8, 8]: Vorm.verf(v, x, x, 7, 7, -3, 2, h[4])
	return v

## Een paal met een haak en een touw naar het putdak.
static func waspaalvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 32, 2, Palet.HOUT[3])
	Vorm.verf(v, 0, 0, 0, 40, 0, 1, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[2], Palet.HOUT[4]], 0.24, 4)
	Vorm.bx(v, -2, 28, 0, 6, 1, 2, Palet.HOUT[4])
	Vorm.bx(v, 0, 32, 0, 2, 1, 2, Palet.HOUT[1])
	Vorm.ell(v, 0.5, 0.8, 0.5, 3.6, 2.2, 3.6, Palet.STEEN[2], {"ymin": 0})
	return v

static func waspaal(_p := {}) -> Art.Plaat:
	return M.samen([[M.draad(0, TOP, LIJN[0], TOP + LIJN[1], LIJN[2], Palet.HOUT[4]), 0, 0], [Art.bak(waspaalvorm()), 0, 0]])

## Een doek op de pixel: `vorm` zegt per pixel de kleur (of niets), met een rand in donker, een rijp randje boven en ijspegeltjes onder.
static func _doek(b: int, h: int, scheef: float, vorm: Callable, rand: Color, p: Dictionary) -> Art.Plaat:
	var img := Image.create_empty(b + 6, h + 9, false, Image.FORMAT_RGBA8)
	var vol := {}
	for y in h:
		for x in b:
			var c = vorm.call(x, y)
			if c != null: vol[Vector2i(x + 3 + roundi(y * scheef), y + 3)] = c
	for q: Vector2i in vol:
		for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]: if not vol.has(q + s): img.set_pixelv(q + s, rand)
	for q: Vector2i in vol: img.set_pixelv(q, vol[q])
	for q: Vector2i in vol:                                                      # pegeltjes aan de onderrand
		if not vol.has(q + Vector2i(0, 1)) and q.y > h * 0.7:
			var l := [0, 3, 1, 0, 2, 0, 1][posmod(q.x * 3 + b, 7)] as int
			for i in l: img.set_pixelv(q + Vector2i(0, 1 + i), Color("#DDF1F6") if i < l - 1 else Color("#B5D8F2"))
	for x in b:                                                                 # sneeuw op de lijn, over de rand
		if vorm.call(x, 0) == null: continue
		img.set_pixel(x + 3, 2, Color("#FFFFFF"))
		if posmod(x * 5 + b, 7) < 3: img.set_pixel(x + 3, 3, Color("#F4F8FC"))
	for x: int in [4, b]:                                                       # knijpers
		for y in 4: img.set_pixel(x, y, Palet.HOUT[1] if y < 3 else Palet.HOUT[4])
	return Art.Plaat.new(img, int(p.dx) - (b + 6) / 2, int(p.dy) - 2)

## Een rood geruit tafelkleed, stijf als een plank.
static func was_kleed(p := {}) -> Art.Plaat:
	return _doek(15, 19, float(p.get("scheef", 0)) * 0.10, func(x: int, y: int):
		var a := x / 3 % 2 == 0
		var b := y / 3 % 2 == 0
		var c: Color = Palet.ROOD[2] if a and b else (Palet.ROZE[1] if a or b else WIT[0])
		return c.darkened(0.10) if x > 12 or (x in [6, 7] and y > 8) else c, Palet.ROOD[4], p)

## Een gestreepte broek. schop: een been bleef stijf opzij staan.
static func was_broek(p := {}) -> Art.Plaat:
	var rij: Array = Palet.BLAUW if p.get("kleur", "blauw") == "blauw" else Palet.MINT
	var schop: bool = p.get("schop", false)
	return _doek(13, 21, 0.0, func(x: int, y: int):
		var xx := x
		if y > 7:
			if x == 6: return null
			if x > 6 and schop: xx = x - (y - 7) / 4
			if x > 6 and (xx < 7): return null
			if x < 6 and y > 19: return null
		var streep: Color = rij[3] if posmod(xx, 4) < 2 else WIT[0]
		if y < 2: return rij[4]
		return streep.darkened(0.12) if x > 10 else streep, rij[5], p)

## De sleep van het sneeuwdier: een brede baan van platgedrukte sneeuw, van waar het stond naar waar het staat, met bolletjes sneeuw ernaast.
static func sleep(_p := {}) -> Art.Plaat:
	var v: Array = []
	for i in 7:
		var t := i / 6.0
		var k := 1.0 if i % 2 else -1.0
		Vorm.ell(v, lerpf(0, DIER[0] - WAS_DIER[0], t) + k * 6.5, 0.4, lerpf(0, DIER[1] - WAS_DIER[1], t) + k * 1.5, 1.6 + i % 3 * 0.5, 1.4, 1.6, Palet.SNEEUW[0 if i % 2 else 1], {"ymin": 0})
	return Art.bak(v)

## De hoedenkar als bed: een dekentje, een kussen van een hoed, twee hoeden aan het voeteneind. kant 0 = binnenkant en verste rand, 1 = de voorste planken, de wielen en de bomen.
static func karbed(p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.MINT
	var voor: bool = p.get("kant", 0) == 1
	for z in ([7] if voor else [-9]):                                                 # wielen met spaken
		for x in range(-7, 8):
			for y in range(-7, 8):
				var d := Vector2(x, y).length()
				if d > 6.4: continue
				var spaak := d < 1.6 or x == 0 or y == 0 or absi(x) == absi(y)
				Vorm.bx(v, x - 2, y + 6, z, 1, 1, 2, Palet.HOUT[5] if d > 5.2 else (Palet.HOUT[1] if spaak else Palet.HOUT[4]))
	if voor:
		Vorm.bx(v, -11, 6, 5, 22, 2, 1, Palet.HOUT[3])
		Vorm.bx(v, -11, 7, 6, 22, 5, 1, m[3])
		Vorm.bx(v, -11, 11, 6, 22, 1, 1, m[1])
		Vorm.bx(v, 11, 7, -7, 1, 5, 14, m[2])
		Vorm.bx(v, 11, 11, -7, 1, 1, 14, m[1])
		for z in [-5, 4]: Vorm.bx(v, 12, 8, z, 7, 1, 1, Palet.HOUT[3])
		Vorm.bx(v, 18, 8, -5, 1, 1, 10, Palet.HOUT[2])
		Vorm.bx(v, 9, 0, -1, 2, 7, 2, Palet.HOUT[4])
		for x in range(-6, 8):                                                     # de deken hangt over de rand
			for y in range(8 + (1 if posmod(x, 3) == 0 else 0), 13): Vorm.bx(v, x, y, 7 if y < 12 else 6, 1, 1, 1, _lap(x, y))
		return v
	Vorm.bx(v, -11, 6, -6, 22, 2, 12, Palet.HOUT[3])
	Vorm.bx(v, -11, 7, -7, 22, 5, 1, m[3])
	Vorm.bx(v, -11, 11, -7, 22, 1, 1, m[1])
	Vorm.bx(v, -12, 7, -7, 1, 5, 14, m[2])
	Vorm.bx(v, -12, 11, -7, 1, 1, 14, m[1])
	Vorm.bx(v, -10, 8, -5, 20, 1, 10, Palet.HOUT[1])
	for x in range(-10, 10): for z in range(-5, 6): Vorm.bx(v, x, 9, z, 1, 1, 1, _lap(x, z + 40))
	Markt._hoed(v, -8, 11, -2, "bol")
	Markt._hoed(v, 8, 10, -3, "hoog")
	Vorm.ell(v, -7.6, 10, 3.4, 2.6, 1.8, 3.0, WIT[0], {"e": 2.8})
	return v

static func _lap(x: int, y: int) -> Color:
	return [Palet.BLAUW[1], Palet.ROOD[1], Palet.ROZE[1], WIT[0]][posmod(floori(x / 3.0) + floori(y / 3.0) * 2, 4)]

## Het smalle huis met de luiken open: een bedje met een sterrendeken, een kussen en een briefje aan de muur. stand: "" (leeg bed, kussen erop), "leeg" (het kussen is weg), "tuur" (hij slaapt; 2 beeldjes).
static func luik(p := {}) -> Array:
	var v: Array = []
	var stand: String = p.get("stand", "")
	var g: Array = Palet.GROT
	Vorm.bx(v, -1, -1, 0, 16, 15, 1, WIT[0])
	Vorm.bx(v, -1, -2, 0, 16, 1, 3, WIT[1])
	Vorm.bx(v, 0, 0, 0, 14, 13, 1, Palet.BLAUW[5].lerp(g[4], 0.5))
	for x in [-6, 15]:
		Markt._luik(v, x, 0, 5, 13, Palet.BLAUW)
	var kl := {"h": [Palet.HOUT[3], 0, 3], "H": [Palet.HOUT[1], 0, 3], "w": [WIT[0], 0, 3], "b": [Palet.BLAUW[2], 0, 3], "d": [Palet.BLAUW[4], 0, 2], "D": [Palet.BLAUW[3], 0, 2], "y": [Palet.GEEL[1], 0, 2], "s": Palet.LICHT if p.get("nacht", false) else Palet.GEEL[2],
		"l": [WIT[1], 0, 2], "n": [WIT[0], 0, 2], "t": [Palet.HOUT[4], 0, 2], "o": g[2], "u": [Color("#C9BAE0"), 0, 3], "U": [Palet.LILA[3], 0, 3], "k": [N.OOG, 0, 3], "B": [Palet.GEEL[3], 0, 3], "z": [Palet.BLAUW[1], 0, 3]}
	var rij: Array = ["..............", "...s......nnn.", "..sss.....ntn.", "...s......nnn.", "..o.o.........", "h.............", "Hwwww........h", "hwbwwwDDDDDDDH", "hwwwbwDDyDDdDh", "hbwwwwdDDDDyDh", "hlllllDDdDDDDh", "hhhhhhhhhhhhhh", "h............h"]
	if stand == "leeg":
		rij[6] = "H............h"
		rij[7] = "h.....DDDDDDDH"
		rij[8] = "hlllllDDyDDdDh"
		rij[9] = "hllllldDDDDyDh"
	if stand == "tuur":
		var in_: bool = int(p.get("beeld", 0)) == 0
		rij[3] = "...s.dd...nnn."
		rij[4] = "...uDDDDy....."
		rij[5] = "h.uuuuDDDD...."
		rij[6] = "Huuuuuuu.DDD.h" if in_ else "Huuuuuuu.....h"
		rij[7] = "hkkuukkuDDDDDH"
		rij[8] = "huuBBuuwDyDdDh"
		rij[9] = "hUuBuuUwDDDyDh"
	Markt._plat(v, rij, 0, 0, 1, kl)
	return Vorm.draai(v)

## Het hoopje puft een slaperig wolkje uit: met ogen die dicht zijn.
static func hoopje_slaap(_p := {}) -> Art.Plaat:
	var kl := {"a": Palet.AARDE[0], "A": Color("#EFD8BC"), "b": Palet.AARDE[1], "c": Palet.AARDE[3], "k": N.OOG, "p": Palet.ROZE[2]}
	return M.samen([[M.hoopje({"beeld": 1}), 0, 0], [Teken.vel([".....bbbb......", "...bbAAAAbbb...", "..bAAAAAAAAab..", ".bAAAAAAAAAAab.", "bbAkAAkAkAAkab.", "bAAAkkAAAkkAaab", "bapAAAAccAAApab", ".baaaAAccAaaab.", "..bbbaaaaabbb..", "....cbb.bb.....", "......b........", "....b..........", "......c........"], kl), 2, -12]])

## Een tweede kopje op de rand van de put, met een dampje. 3 beeldjes.
static func kopje(p := {}) -> Art.Plaat:
	var kop: Array = []
	Vorm.cil(kop, 0, 0, 0, 2.2, 1, WIT[1])
	Vorm.cil(kop, 0, 1, 0, 1.4, 3, Palet.MINT[2])
	Vorm.verf(kop, -9, 9, 3, 3, -9, 9, Palet.MINT[0])
	Vorm.bx(kop, 0, 3, 0, 1, 1, 1, Palet.HERFST[3])
	Vorm.bx(kop, 0, 1, 2, 1, 2, 1, Palet.MINT[3])
	return M.samen([[Art.bak(kop), 0, 0], [N.damp(int(p.get("beeld", 0)), 11), 0, -8]]) if false else _op_tafel(kop, int(p.get("beeld", 0)))

static func _op_tafel(kop: Array, k: int) -> Art.Plaat:
	var x := 4.6                       # waar het kopje op de tafel om de put staat (voxels vanaf het midden van de put)
	var z := 14.0
	var dx := roundi((x - z) * 2.0)
	var dy := roundi(x + z)
	return M.samen([[Art.bak(kop), dx, dy], [N.damp(k, 11), dx, dy - 8]])
