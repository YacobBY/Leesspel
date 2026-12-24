# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De molen op de dag van het vliegerfeest. Rondom staat het koren rijp; daarin is een rond veld gemaaid, als een kamer zonder muren. Links achter de molen, met lampions
## langs zijn wieken; rechts boven zijn kap een grote bleke maan met twee regels erop. In het veld de lange en de ronde tafel, de soep, de hooiwagen als bank en de wasteil.
##
## Twee standen met dezelfde indeling:
##   A  overdag en na het slot: klaarzetten. De gewone plaat, zonder iets extra.
##   B  het feest en de nacht erna: het licht staat op avond of nacht (avond.png), en wat erbij komt heeft een `als` (FEEST, GASTEN).
## Toestanden die het verhaal zet: lampjes (lampjes_half, lampjes_aan), wieken (wieken_draait, wieken_aan, wieken_traag, wieken_stil), slingers (feest_goud, _rood, _roze),
## slaapsteen (slaapsteen#0, steen_poot#0, #1, steen_heel), bed_lucht (vanzelf; bed_zakt#0 tot #3, bed_koren) en bed_lijn (lijn_stoel, lijn_poot).
## Punten op de grond staan hier als pixels van het beeld: g(px, py).
const M := preload("res://plekken/molen_feest/modellen.gd")
const Tex := preload("res://plekken/molen_feest/texturen.gd")
const O := Vector2i(135, 110)
const MOLEN := Vector2(58, 206)
const FEEST := ["en", "feest_begint", ["niet", "slot_klaar"]]
const GASTEN := ["en", "feest_begint", ["niet", "feest_klaar"]]

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]

static func rij(punten: Array) -> Array: return punten.map(func(q): return g(q[0], q[1]))
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
## Een staplek op iets: (px, py) is de grond eronder, `y` hoe hoog (voxels), `d` hoeveel dichterbij dan waar hij op zit.
static func op(px: float, py: float, kant: int, y: float, d := 0.0) -> Array: return g(px, py) + [kant, y, d]
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

const STOEL := Vector2(142, 300)

func gegevens() -> Dictionary:
	return {
		"naam": "De molen", "gebied": "heuvels", "geluid": "wind", "avond": true,
		"vloer": rij([[14, 272], [44, 246], [96, 240], [196, 240], [226, 250], [254, 290], [262, 312], [268, 324], [268, 348], [230, 352], [60, 352], [40, 334], [14, 300]]),
		"staan": {"speler": sta(118, 316, 0), "maatje": sta(174, 330, 3), "gast": sta(180, 254, 3), "gast2": sta(204, 300, 3), "steen": sta(72, 286, 3), "feest": sta(102, 308, 0),
			"feest_mol": op(STOEL.x + 2, STOEL.y - 10, 0, 0.0), "feest_dons": sta(200, 296, 3), "feest_bol": sta(96, 250, 0), "feest_knol": sta(66, 352, 0), "feest_dommel": op(122, 211, 0, 13.0, 8),
			"feest_roest": sta(238, 320, 3), "feest_flap": sta(208, 353, 3), "feest_tjilp": op(213, 209, 3, 16.0, 4), "feest_leeuw": sta(212, 256, 3), "feest_wasbeer": sta(24, 350, 0),
			"feest_pinguin": sta(62, 292, 0), "feest_beer": op(244, 234, 3, 13.0, 8), "feest_uil": op(60, 254, 0, 12.0, 6), "feest_draak": op(28, 226, 0, 27.0, 140), "feest_olifant": sta(147, 250, 0), "feest_schildpad": sta(120, 353, 0)},
		"eigen_zit": ["feest", "feest_mol", "feest_dons", "feest_bol", "feest_knol", "feest_dommel", "feest_roest", "feest_flap", "feest_tjilp", "feest_leeuw", "feest_wasbeer", "feest_pinguin", "feest_beer", "feest_uil", "feest_draak", "feest_olifant", "feest_schildpad"],
		"uitgangen": [{"id": "viersprong", "naar": "viersprong", "vlak": [234, 306, 36, 46], "loop": g(256, 330), "richting": "rechts"}],
		"grapjes": [
			{"id": "wieken", "ding": "wieken", "vlak": [44, 22, 92, 116], "geluid": "zwiep", "zin": "Wij draaien. De lampjes worden er duizelig van.",
				"doet": [{"hop": 2}, {"deeltjes": "ster"}, {"hop": 2}],
				"derde_zin": "Ik oefen alvast. Aan. Uit. Aan.",
				"derde": [{"beeld": "wieken_een", "ms": 700}, {"geluid": "tinkel"}, {"beeld": "wieken_draait#0", "ms": 500}, {"beeld": "wieken_een", "ms": 1200}, {"geluid": "tinkel"}, {"beeld": "wieken_draait#0", "ms": 100}]},
			{"id": "tafel", "ding": "tafel", "geluid": "glas", "zin": "Ik ben gedekt. Twintig borden. Eén is voor de muis.",
				"doet": [{"hop": 2}, {"geluid": "rinkel"}, {"schud": 1}],
				"derde_zin": "Proeven mag. Ik keur het feest.",
				"derde": [{"beeld": "tafel#1", "ms": 700}, {"beeld": "tafel#2", "ms": 180}, {"deeltjes": "kruimel"}, {"beeld": "tafel#1", "ms": 260}, {"beeld": "tafel#2", "ms": 180}, {"beeld": "tafel#1", "ms": 900}, {"beeld": "tafel#0", "ms": 100}]},
			{"id": "pan", "ding": "pan", "geluid": "pruttel", "zin": "Blub. Ik ben soep. Dat weet ik zonder bord.",
				"doet": [{"beeld": "deksel#0", "ms": 160}, {"beeld": "pan#1", "ms": 160}, {"beeld": "deksel#0", "ms": 160}, {"beeld": "pan#2", "ms": 160}, {"beeld": "deksel#0", "ms": 200}, {"beeld": "pan#0", "ms": 100}],
				"derde_zin": "Kwak. Ik proef alleen. Niet verder zeggen.",
				"derde": [{"beeld": "deksel#0", "ms": 260}, {"beeld": "deksel#1", "ms": 700}, {"geluid": "kwaak"}, {"beeld": "deksel#2", "ms": 360}, {"beeld": "deksel#1", "ms": 300}, {"beeld": "deksel#2", "ms": 360}, {"beeld": "deksel#1", "ms": 900}, {"beeld": "deksel#0", "ms": 160}, {"beeld": "pan#0", "ms": 100}]},
			{"id": "teil", "ding": "teil", "geluid": "plonsje", "zin": "Ik ben sop. Echt sop. Geen soep.",
				"doet": [{"schud": 1}, {"deeltjes": "druppel"}, {"hop": 2}],
				"derde_zin": "Plop! Dat was ik. Kort, maar heel mooi.",
				"derde": [{"beeld": "bel#1", "ms": 320}, {"beeld": "bel#2", "ms": 380}, {"beeld": "bel#3", "ms": 800}, {"geluid": "plop"}, {"deeltjes": "druppel"}, {"beeld": "teil#0", "ms": 100}]},
			{"id": "vliegers_koren", "ding": "vliegers_koren", "geluid": "vlag", "zin": "Wij liggen klaar. Net vogels in het gras.",
				"doet": _klap("vliegers_koren"), "derde_zin": "Nog niet! Eerst het feest. Dan vliegen.", "derde": _klapper("vliegers_koren")},
			{"id": "vlieger_rechts", "ding": "vlieger_rechts", "geluid": "vlag", "zin": "Wij liggen klaar. Net vogels in het gras.",
				"doet": _klap("vlieger_rechts"), "derde_zin": "Nog niet! Eerst het feest. Dan vliegen.", "derde": _klapper("vlieger_rechts")},
			{"id": "hooiwagen", "ding": "hooiwagen", "geluid": "ritsel", "zin": "Hooi! Vandaag ben ik een bank. Ga maar zitten.",
				"doet": [{"schud": 2}, {"beeld": "hooiwagen#1", "ms": 600}, {"beeld": "hooiwagen#0", "ms": 200}, {"hop": 2}],
				"derde_zin": "Vol! Wij zaten hier al. Sinds gisteren.",
				"derde": [{"schud": 2}, {"beeld": "hooiwagen#1", "ms": 400}, {"geluid": "piepmuis"}, {"beeld": "hooiwagen#2", "ms": 1500}, {"beeld": "hooiwagen#1", "ms": 260}, {"beeld": "hooiwagen#0", "ms": 100}]},
			{"id": "molshoop", "ding": "molshoop", "geluid": "graaf", "zin": "Dag! Ik ben het. Stoer. Ik oefen het groeten.",
				"doet": [{"beeld": "molshoop#1", "ms": 180}, {"beeld": "molshoop#0", "ms": 180}, {"beeld": "molshoop#1", "ms": 180}, {"deeltjes": "kruimel"}, {"beeld": "molshoop#2", "ms": 450}, {"beeld": "molshoop#3", "ms": 900}, {"beeld": "molshoop#4", "ms": 700}, {"beeld": "molshoop#3", "ms": 600}, {"beeld": "molshoop#2", "ms": 200}, {"beeld": "molshoop#1", "ms": 160}, {"beeld": "molshoop#0", "ms": 100}]}],
		"verstop": [
			plekje("onder_de_tafel", 120, 246, "tafel"),
			plekje("bij_de_teil", 214, 284),
			plekje("in_het_koren", 250, 300),
			plekje("achter_de_steen", 46, 300, "slaapsteen"),
			plekje("bij_de_wagen", 206, 236),
			plekje("bij_de_ladder", 184, 226)],
	}

static func _klap(n: String) -> Array: return [{"beeld": n + "#1", "ms": 200}, {"beeld": n + "#0", "ms": 160}, {"beeld": n + "#1", "ms": 260}, {"beeld": n + "#0", "ms": 100}]
static func _klapper(n: String) -> Array:
	var uit := []
	for k in [1, 2, 1, 2]: uit.append({"beeld": "%s#%d" % [n, k], "ms": 130})
	return uit + [{"geluid": "windvlaag"}, {"beeld": n + "#2", "ms": 500}, {"beeld": n + "#1", "ms": 160}, {"beeld": n + "#0", "ms": 100}]

func bouw() -> void:
	if Jaar.nu == "": pass
	maat(270, 360, O)
	tint = Vector3(0.60, 0.66, 0.90)
	_ver_weg()
	_grond()
	_molen()
	_veld()
	_lucht()
	_feest()
	_lichtjes()

func _als(id_: String, wat) -> void:
	for d in dingen: if d.id == id_: d["als"] = wat

# ------------------------------------------------------------------ ver weg

const NACHTLUCHT := [Color("#3F4A8A"), Color("#4A5698"), Color("#5865A6"), Color("#6A78B4"), Color("#838FC3"), Color("#A3A9D2")]

func _ver_weg() -> void:
	lucht("dag", 134, {"avond": NACHTLUCHT})
	if not avond:
		wolk(34, 34, 34, 5)
		wolk(118, 20, 26, 9)
	var nevel := Color("#E3ECF0") if not avond else Color("#8F97C6")
	verte("bergen/groen", 120, 26, {"nevel": 0.55, "zaad": 7, "schuif": 90, "nevelkleur": nevel})
	verte("heuvels/ver", 124, 20, {"nevel": 0.30, "zaad": 5, "schuif": 40, "nevelkleur": nevel})
	verte("eigen/velden", 160, 42, {"zaad": 3, "nevel": 0.08, "nevelkleur": nevel})
	verte("eigen/dorp", 126, 20, {"nevel": 0.06, "nevelkleur": nevel})

# ------------------------------------------------------------------ de grond en het koren

const PAD := [[214, 312], [240, 324], [272, 338], [330, 362]]

func _veldgebied():
	var m := g(Tex.MIDDEN.x, Tex.MIDDEN.y)
	return veelhoek(rij(range(40).map(func(i): return [Tex.MIDDEN.x + cos(i * TAU / 40.0) * 124.0, Tex.MIDDEN.y + sin(i * TAU / 40.0) * (82.0 if i > 20 else 92.0)]))).ruw(1.6)

func _grond() -> void:
	grond("eigen/graan", 140)
	var veld = _veldgebied()
	vlak(veld, "eigen/stoppel")
	pad(rij(PAD), 11, "eigen/stoppel")
	strooi(["spriet", "pol"], veld, 34, {"zaad": 4, "op": ["eigen"]})
	strooi(["klaproos", "korenbloem", "madelief"], veld, 12, {"zaad": 8, "op": ["eigen"], "groep": 3})
	na_grond(_koren)

## Alle halmen, van ver naar dichtbij, overal waar niet gemaaid is. Zo staat er vanzelf een muur van koren om het veld.
func _koren() -> void:
	var veld = _veldgebied()
	var weg = strook(rij(PAD), 14)
	var img := M._nieuw(b, h)
	var open := func(x: float, y: float) -> bool:
		var q := voxel(x, y)
		return veld.af(q.x, q.y) < 0.0 or weg.af(q.x, q.y) < 0.0
	var y := 144.0
	var nr := 0
	while y < h + 30:
		var s := clampf((y - 140.0) / 110.0, 0.0, 1.0)
		var x := -4.0
		while x < b + 4:
			nr += 1
			var px := x + Ruis.punt(nr, 1, 3) * 3.0
			var py := y + Ruis.punt(nr, 2, 3) * 3.0
			if not open.call(px, py) and Vector2(px - MOLEN.x, (py - MOLEN.y) * 2.0).length() > 34.0:
				M._halm(img, int(px), int(py), int(lerpf(8.0, 25.0, s) * (0.86 + 0.28 * Ruis.punt(nr, 3, 3))), nr, s)
			x += lerpf(2.4, 3.4, s)
		y += lerpf(2.2, 3.4, s)
	for py in h:
		for px in b:
			var c := img.get_pixel(px, py)
			if c.a > 0.5:
				var golf := Ruis.vlek(px * 0.7 - py, py * 2.2, 52.0, 9)
				if golf > 0.62: c = c.lerp(Tex.KOREN[0], 0.34)
				elif golf < 0.36: c = c.lerp(Tex.KOREN[4], 0.20)
				punt(px, py, c)
			elif py > 190:                                           # de voet van het koren geeft schaduw op de stoppels
				for j in range(1, 8):
					if img.get_pixel(px, py - j).a > 0.5 and (j < 5 or (px + py) % 2 == 0):
						punt(px, py, Color("#A98C62"), 0.42)
						break

# ------------------------------------------------------------------ de molen

func _molen() -> void:
	var m := g(MOLEN.x, MOLEN.y)
	zet("molen", m[0], m[1], {"los": false})
	ding("deurlampion", "deurlampion", m[0] + 19, m[1] - 4, 1, {"als": "deurlampion", "y": 11, "d": 2, "schaduw": false, "blok": false})
	ding("wieken", "wieken", m[0] + 17, m[1], 8, {"als": "wieken_draait", "y": M.NAAF, "d": 8, "ms": 210, "schaduw": false, "blok": false})
	for k in 8: beeldje("wieken_aan#%d" % k, "wieken", {"beeld": k, "aan": true})
	for k in 24: verschoven("wieken_traag#%d" % k, "wieken_aan#%d" % (k / 3), Vector2i.ZERO)
	beeldje("wieken_stil", "wieken", {"stand": 53.0, "aan": true})
	beeldje("wieken_een", "wieken", {"beeld": 0, "een": 9})

# ------------------------------------------------------------------ in het veld

const TAFEL := Vector2(148, 224)
const ROND := Vector2(60, 254)
const WAGEN := Vector2(246, 232)
const TEIL := Vector2(238, 274)
const LADDER := Vector2(214, 206)
const PALEN := [Vector2(150, 200), Vector2(264, 200)]

func _veld() -> void:
	var q := g(PALEN[0].x, PALEN[0].y)
	zet("paal", q[0], q[1], {"los": false})
	q = g(PALEN[1].x, PALEN[1].y)
	zet("paal", q[0], q[1], {"los": false})
	q = g(LADDER.x, LADDER.y)
	ding("ladder", "ladder", q[0], q[1], 1, {"schaduw": false, "blok": [q[0] - 5, q[1] - 5, q[0] + 5, q[1] + 5]})
	q = g(PALEN[0].x, PALEN[0].y)
	var lijn := [[98 - 150, 162 - 200], [0, -58], [64, -56], [114, -58]]
	var los := [[1, -57], [14, -34], [34, -26], [52, -34], [58, -42], [54, -20], [48, 6], [40, 26], [50, 34], [60, 28], [52, 20], [38, 30], [34, 40], [48, 44]]
	ding("lampjes", "snoer", q[0], q[1], 1, {"als": "lampjes_half", "d": 6, "p": {"punten": lijn, "los": los, "half": true}, "schaduw": false, "blok": false})
	for k in 2: beeldje("lampjes_aan#%d" % k, "snoer", {"punten": lijn, "aan": true, "beeld": k})
	dingen[-1]["vlak"] = [150, 144, 70, 78]
	q = g(TAFEL.x, TAFEL.y)
	ding("tafel", "tafel", q[0], q[1], 3, {"lus": false})
	q = g(ROND.x, ROND.y)
	ding("tafel_rond", "tafel_rond", q[0], q[1], 1)
	q = g(22, 254)
	zet("vuurtje", q[0], q[1], {"p": {"aan": true}})
	ding("pan", "pan", q[0], q[1], 3, {"ms": 300, "d": 1, "blok": false})
	for k in 3: beeldje("deksel#%d" % k, "pan", {"deksel": k + 1})
	q = g(WAGEN.x, WAGEN.y)
	ding("hooiwagen", "hooiwagen", q[0], q[1], 3, {"p": {"draai": 0}, "lus": false})
	q = g(TEIL.x, TEIL.y)
	ding("teil", "teil", q[0], q[1], 1, {"als": "teil"})
	dingen[-1]["beeld"] = ["teil#0"]
	for k in range(1, 4): beeldje("bel#%d" % k, "teil", {"bel": k})
	q = g(30, 318)
	ding("slaapsteen", "slaapsteen", q[0], q[1], 1)
	beeldje("steen_heel", "steen_heel")
	for k in 2: beeldje("steen_poot#%d" % k, "steen_heel", {"poot": k + 1})
	q = g(94, 341)                                       # niet voor het stuk van de slaapsteen
	ding("molshoop", "molshoop", q[0], q[1], 5, {"lus": false})
	q = g(STOEL.x, STOEL.y)
	ding("kleedje", "kleedje", q[0], q[1], 1, {"ver": true, "schaduw": false, "blok": false})
	# --- vliegers in het koren
	q = g(18, 346)
	ding("vliegers_koren", "vliegers_koren", q[0], q[1], 3, {"p": {"lijst": [[0, 0, 0]]}, "d": 0, "lus": false, "schaduw": false, "blok": false})
	q = g(170, 172)
	ding("vlieger_rechts", "vliegers_koren", q[0], q[1], 3, {"als": "vlieger_rechts", "p": {"lijst": [[0, 0, 3], [25, 9, 1]]}, "lus": false, "schaduw": false, "blok": false})
	# --- het koren dat wiegt, en de hoeken vooraan
	for w in [["links", 6, 302, 0], ["achter", 186, 190, 160], ["rechts", 256, 366, 80]]:
		q = g(w[1], w[2])
		ding("halmen_" + w[0], "halmen", q[0], q[1], 4, {"als": "halmen", "ms": 420 + w[3] / 2, "p": {"zaad": 2, "b": 22, "h": 30}, "schaduw": false, "blok": false})
	vooraan("koren_voor", 226, 366, {"b": 44, "kant": 1})

	# --- lampions aan een stok
	for l in [["links", 10, 284, 1, 1], ["rechts", 266, 306, -1, 4]]:
		q = g(l[1], l[2])
		ding("stoklamp_" + l[0], "stoklamp", q[0], q[1], 1, {"als": "stok_" + l[0], "p": {"kant": l[3], "kleur": l[4]}, "schaduw": false, "blok": false})
		beeldje("stok_%s@avond" % l[0], "stoklamp", {"kant": l[3], "kleur": l[4], "aan": true})
		dingen[-1]["avond"] = "stok_%s@avond" % l[0]
	beeldje("deurlampion@avond", "deurlampion", {"aan": true})
	for d in dingen: if d.id == "deurlampion": d["avond"] = "deurlampion@avond"

func _lucht() -> void:
	var q := g(172, 80)                                 # zo laag dat hij ook op een lage tablet heel is, en links van de vliegers van je bed
	ding("maan", "maan", q[0], q[1], 1, {"ver": true, "schaduw": false, "blok": false})
	platen["maan@avond"] = M.maan({"nacht": true})
	dingen[-1]["avond"] = "maan@avond"

# ------------------------------------------------------------------ het feest

const BED := Vector2(229, 110)                        ## laag genoeg om onder de knoppen rechts boven te blijven
const KOREN := Vector2(177, 185)

func _feest() -> void:
	var q := g(TAFEL.x, TAFEL.y)
	ding("eten", "eten", q[0], q[1], 1, {"d": 1, "schaduw": false, "blok": false})
	q = g(ROND.x, ROND.y)
	ding("eten_rond", "eten_rond", q[0], q[1], 1, {"d": 1, "schaduw": false, "blok": false})
	q = g(TEIL.x, TEIL.y)
	ding("koor", "koor", q[0], q[1], 2, {"d": 1, "ms": 640, "schaduw": false, "blok": false})
	q = g(STOEL.x, STOEL.y)
	ding("stoeltje_s", "stoel", q[0], q[1], 1, {"als": "stoel_feest", "d": -12, "blok": false})
	dingen[-1]["blok"] = [q[0] - 7, q[1] - 7, q[0] + 18, q[1] + 10]              # zolang het er staat: niemand voor het gezicht van wie erop zit
	ding("sok", "sok", q[0], q[1], 1, {"d": -11, "schaduw": false, "blok": false})
	q = g(26, 290)
	ding("koelte", "koelte", q[0], q[1], 2, {"ms": 1100, "blok": false})
	q = g(200, 104)
	var sl := func(kl: String) -> Dictionary: return {"kleur": kl, "zak": 16.0, "punten": [[-118, -44], [-20, 14], [52, 62]]}
	for kl: String in ["goud", "rood", "roze"]: beeldje("feest_" + kl, "slinger", sl.call(kl))
	ding("slingers", "slinger", q[0], q[1], 1, {"als": "feest_goud", "p": sl.call("goud"), "d": 108, "schaduw": false, "blok": false})
	dingen[-1].merge({"plaat": "feest_goud", "beeld": ["feest_goud"]}, true)
	platen.erase("feest_goud#0")
	q = g(BED.x, BED.y)
	ding("bed_lucht", "bed_lucht", q[0], q[1], 4, {"als": "bed_lucht", "ms": 420, "d": 262, "schaduw": false, "blok": false})
	dingen[-1]["vlak"] = [202, 50, 62, 58]
	var naar := func(p: Vector2, buik: Vector2) -> Dictionary: return {"van": [-2, -3], "naar": [p.x - BED.x, p.y - BED.y], "buik": buik}
	ding("bed_lijn", "bed_lijn", q[0], q[1], 1, {"als": "lijn_stoel", "d": 260, "p": naar.call(STOEL + Vector2(-2, -38), Vector2(52, -34)), "schaduw": false, "blok": false})
	beeldje("lijn_poot", "bed_lijn", naar.call(STOEL + Vector2(20, -40), Vector2(30, -50)))
	dingen[-2]["avond"] = "bed_lucht#0"                                # geeft zelf licht: elk beeldje blijft helder
	for k in [2, 3]: beeldje("bed_zakt#%d" % k, "bed_lucht", {"beeld": k, "zak": k})
	beeldje("bed_koren", "bed_koren")
	for k in 4:                                                    # van de lucht naar het koren
		var p := BED.lerp(KOREN, [0.2, 0.45, 0.72, 0.95][k]) + Vector2([6, 8, 5, 0][k], 0) - BED
		if k < 2: verschoven("bed_zakt#%d" % k, "bed_lucht#%d" % (k + 1), Vector2i(p.round()))
		else: platen["bed_zakt#%d" % k] = Art.Plaat.new(platen["bed_zakt#%d" % k].img, platen["bed_zakt#%d" % k].dx + roundi(p.x), platen["bed_zakt#%d" % k].dy + roundi(p.y))
	var n: Art.Plaat = platen["bed_koren"]
	platen["bed_koren"] = Art.Plaat.new(n.img, n.dx + int(KOREN.x - BED.x), n.dy + int(KOREN.y - BED.y))
	for i in ["eten", "eten_rond", "stoeltje_s", "slingers", "bed_lucht"]: _als(i, FEEST)
	_als("bed_lijn", ["en", FEEST, ["niet", "wind_slaapt"]])
	for i in ["koor", "sok", "koelte"]: _als(i, GASTEN)
	_beestjes()

## De vierentwintig vaste beestjes van het plakboek, elk op een eigen plek: [naam, x, y, d]; `d` zet ze voor het ding waar ze op zitten en achter de gasten. Nummer k is er als het kind 3k grapjes vond.
const BEESTJES := [["bakkerij", 165, 343, 8], ["bijenwei", 40, 200, 56], ["boomhut", 34, 254, 68], ["bosrand", 222, 198, 38], ["grot", 124, 40, 70], ["haven", 238, 256, 22], ["holleboom", 60, 314, 20], ["kermis", 76, 228, 28], ["markt", 151, 134, 70], ["moeras", 96, 226, 4], ["moestuin", 176, 222, 22],
	["molen", 96, 152, 40], ["molenbinnen", 236, 158, 40], ["openplek", 14, 218, 40], ["post", 263, 132, 70], ["ruine", 10, 336, 12], ["sneeuwtop", 258, 204, 32], ["station", 24, 60, 70], ["sterrenwacht", 118, 166, 70], ["strand", 142, 326, 12], ["tunnel", 176, 176, 40], ["vijver", 256, 262, 20], ["vuurtoren", 172, 146, 10], ["zolder", 200, 184, 28]]

func _beestjes() -> void:
	for k in BEESTJES.size():
		var e: Array = BEESTJES[k]
		var q := g(e[1], e[2])
		ding("beestje_%d" % k, "beestje", q[0], q[1], 1, {"als": "beestje_" + e[0], "p": {"naam": e[0]}, "d": e[3], "schaduw": false, "blok": false})
		_als("beestje_%d" % k, GASTEN if k < 3 else ["en", GASTEN, ["grapjes", 3 * k]])
	var q := g(150, 350)
	ding("beestjes", "leeg", q[0], q[1], 1, {"als": "leeg_beestjes", "d": 400, "schaduw": false, "blok": false})
	dingen[-1]["vlak"] = [140, 324, 40, 32]
	_als("beestjes", GASTEN)

# ------------------------------------------------------------------ het licht

func _lichtjes() -> void:
	var l := func(px: float, py: float, r: int, kl := Palet.LICHT_D) -> void:
		var q := g(px, py)
		lichtje(q[0], q[1], 0, r, kl)
	l.call(142, 300, 96)
	l.call(100, 186, 60)
	l.call(150, 190, 64)
	l.call(210, 178, 62)
	l.call(258, 184, 52)
	l.call(22, 246, 42)
	l.call(76, 126, 46)
	l.call(20, 262, 54)
	l.call(38, 316, 56)
	l.call(252, 288, 58)
