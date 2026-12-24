# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De wolk: een wolk van brieven werd te zwaar en is op een heuvel gaan liggen, met Soes erop en een raket ernaast. Twee standen met één indeling:
##   A  de wolk ligt op de heuvel en bedekt hem (`wolk`, met zijn voorste rand `zoom`); door het gat zie je diep beneden de put
##   B  de wolk is leeg geregend en hangt erboven (`wolk_los`), met schaduw eronder; dan zie je de groene heuvel, en daarin een kuil op de plek van het gat
## achter.png is de heuvel zonder wolk; wat wisselt is een los ding met een toestand. De namen van alle beelden staan bij `_lagen`.
const M := preload("res://plekken/wolk/modellen.gd")
const O := M.O

const SOES := Vector2(112, 146)               ## hier ligt Soes, in pixels
const OP := 27                                ## zoveel voxels (54 pixels) hoger hangt ze in stand B
const RAKET := Vector2(224, 252)
const KNOP := Vector2(203, 285)
const WEGER := Vector2(234, 303)
const LOS := ["of", "wolk_klaar", "dag_klaar"]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func sta(px: float, py: float, kant: int, y := 0) -> Array: return v(px, py) + [kant] + ([y] if y else [])
static func schuil(naam: String, px: float, py: float) -> Dictionary:
	var q := v(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": ""}
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})
## Iemand springt op of gaat ergens op zitten: [y erbij, ms] per stap; daarna staat hij weer waar hij stond.
static func hup(wie: String, px: float, py: float, houding: String, kijkt: int, rij: Array) -> Array:
	return rij.map(func(q): return {"zit": wie, "x": px, "y": py + q[0], "houding": houding, "kijkt": kijkt, "wacht": q[1]})
static func af(wie: String) -> Array: return [{"zit": wie, "wacht": 60}]

func gegevens() -> Dictionary:
	var hoog := v(SOES.x, 214)
	var y := int((214 - SOES.y) / 2)
	const BOOG := [[-7, 50], [-14, 50], [-19, 60], [-21, 80], [-19, 60], [-14, 50], [-7, 50], [2, 90]]
	return {
		"naam": "De wolk", "gebied": "heuvels", "geluid": "wind", "avond": true,
		"vloer": vv([[92, 252], [184, 252], [192, 266], [188, 296], [222, 314], [268, 318], [268, 350], [90, 352], [10, 350], [8, 318], [30, 298], [84, 294]]),
		"staan": {"speler": sta(113, 274, 0), "maatje": sta(171, 278, 3), "gast": hoog + [0, y], "gast_hoog": hoog + [0, y + OP], "gast2": sta(56, 301, 0), "knop": sta(KNOP.x, KNOP.y, 3, 12)},
		"eigen_zit": ["gast", "gast_hoog", "knop"],
		"bij": {"gast": v(113, 274), "gast_hoog": v(113, 274)},
		"uitgangen": [
			{"id": "markt", "naar": "markt_papier", "vlak": [0, 298, 42, 56], "loop": v(26, 332), "richting": "links"},
			{"id": "haven", "naar": "haven_leeg", "vlak": [226, 314, 44, 46], "loop": v(248, 336), "richting": "rechts"}],
		"grapjes": [
			{"id": "wolk", "ding": "wolk", "vlak": [66, 158, 104, 100], "als": ["niet", LOS], "geluid": "boing", "zin": "Boing! Ik ben zacht. Spring nog eens.",
				"doet": hup("speler", 113, 270, "juich", 0, BOOG) + [{"geluid": "boing", "beeld": "wolk_veert", "ms": 90}] + hup("speler", 113, 270, "juich", 0, BOOG) + [{"beeld": "wolk_veert", "ms": 120}, {"beeld": "wolk", "ms": 60}] + af("speler"),
				"derde_zin": "Plof. Nu zie ik alleen jouw oren.",
				"derde": hup("speler", 113, 270, "juich", 0, BOOG) + [{"geluid": "plof", "beeld": "wolk_veert", "ms": 60}] + hup("speler", 113, 270, "rust", 0, [[8, 70], [16, 70], [24, 90]]) + [{"deeltjes": "stof"}] + hup("speler", 113, 270, "rust", 0, [[27, 1700], [16, 90], [6, 90]]) + [{"beeld": "wolk", "ms": 60}] + af("speler")},
			{"id": "pakjes", "ding": "pakjes", "geluid": "klop", "zin": "Stap maar op ons. Wij zijn een trap van pakjes.",
				"doet": b_("pakjes", [[1, 180], [0, 120], [2, 180], [0, 120], [1, 180], [2, 180], [0, 500]]),
				"derde_zin": "Au! Ik ben breekbaar. Dat staat erop.",
				"derde": [{"beeld": "pakjes#2", "ms": 160}, {"geluid": "rinkel"}, {"beeld": "pakjes#3", "ms": 300}, {"schud": 1}, {"beeld": "pakjes#3", "ms": 1500}, {"beeld": "pakjes#0", "ms": 100}]},
			{"id": "wolkjes", "ding": "wolkjes", "als": ["niet", LOS], "geluid": "ritsel", "zin": "Ik ben een wolk van papier. Er staat niets op.",
				"doet": b_("wolkjes", [[1, 900], [2, 160], [1, 900], [0, 100]]),
				"derde_zin": "Schrijf eens wat op mij. Vraag het aan Soes.",
				"derde": b_("wolkjes", [[1, 400], [2, 140], [1, 300]]) + [{"schuif": [16, 4], "ms": 900}, {"beeld": "wolkjes#1", "ms": 700}, {"schuif": [-16, -4], "ms": 900}, {"beeld": "wolkjes#0", "ms": 100}]},
			{"id": "nest", "ding": "nest", "geluid": "piep", "zin": "Tjilp! Dit nest kwam met de post.",
				"doet": b_("nest", [[2, 240], [0, 160], [2, 240], [3, 160], [0, 160], [2, 500], [0, 100]]),
				"derde_zin": "Er stond geen naam op. Dus is het van mij.",
				"derde": [{"beeld": "nest#4", "ms": 700}, {"geluid": "plop"}, {"beeld": "nest#5", "ms": 1900}, {"beeld": "nest#3", "ms": 160}, {"beeld": "nest#0", "ms": 100}]},
			{"id": "raket", "ding": "raket", "vlak": [200, 128, 48, 74], "als": ["niet", "maan_klaar"], "geluid": "ratel", "zin": "Ik sta klaar. Ik tel alvast af. Tien. Morgen negen.",
				"doet": [{"beeld": "raket#1", "ms": 260}, {"beeld": "raket#0", "ms": 200}, {"schud": 1}, {"beeld": "raket#1", "ms": 260}, {"beeld": "raket#0", "ms": 200}, {"beeld": "raket#1", "ms": 700}, {"beeld": "raket#0", "ms": 100}],
				"derde_zin": "Dag wolk. Jij mag niet mee. Jij bent te zwaar.",
				"derde": b_("raket", [[2, 420], [3, 500], [4, 900], [5, 500], [0, 100]])},
			{"id": "knop", "ding": "knop", "als": ["niet", "maan_klaar"], "geluid": "plop", "zin": "Niet op de knop zitten. Daar zit ik al.",
				"doet": hup("maatje", KNOP.x, KNOP.y - 24, "zit", 3, [[-8, 70], [-12, 80], [-6, 60], [0, 2200]]) + af("maatje"),
				"derde_zin": "Vandaag niet. Morgen. Zo staat het op het bord.",
				"derde": b_("knop", [[1, 260], [0, 200], [1, 260], [0, 200], [1, 700], [0, 100]])},
			{"id": "weger", "ding": "weger", "geluid": "tinkel", "zin": "Ga maar staan. Jij weegt drie koeken.",
				"doet": hup("speler", WEGER.x, WEGER.y - 10, "juich", 3, [[-14, 70], [-18, 80], [-8, 60]]) + [{"beeld": "weger#2", "ms": 120}] + hup("speler", WEGER.x, WEGER.y - 5, "rust", 3, [[0, 160]]) + b_("weger", [[1, 160], [2, 1500]]) + af("speler") + b_("weger", [[3, 160], [0, 100]]),
				"derde_zin": "De muis weegt één kruimel. Met tas.",
				"derde": hup("maatje", WEGER.x, WEGER.y - 10, "juich", 3, [[-12, 70], [-15, 80], [-6, 60]]) + [{"beeld": "weger#4", "ms": 120}] + hup("maatje", WEGER.x, WEGER.y - 8, "rust", 3, [[0, 200]]) + b_("weger", [[3, 200], [4, 1500]]) + af("maatje") + b_("weger", [[0, 100]])},
			{"id": "maanzak", "ding": "maanzak", "vlak": [206, 204, 34, 40], "als": ["niet", "maan_klaar"], "geluid": "snurk", "zin": "Morgen vlieg ik. Nu lig ik.",
				"doet": b_("maanzak", [[1, 500], [2, 700], [1, 400], [0, 400], [1, 500], [2, 700], [0, 100]])}],
		"verstop": [
			schuil("bij_pakjes", 94, 314),
			schuil("bij_bordje", 100, 344),
			schuil("bij_weger", 210, 316),
			schuil("onder_het_nest", 186, 262),
			schuil("in_het_gras", 142, 334),
			schuil("bij_het_pad", 224, 340)]}

func bouw() -> void:
	tint = Vector3(0.80, 0.82, 0.90)
	maat(270, 360, O)
	_lucht()
	grond("eigen/gras", 214, {"golf": 2.0, "zij": "eigen/gras"})
	var top := v(112, 226)
	verhoog(ovaal(top[0], top[1], 30, 30), 16, 20.0, {"zij": "eigen/gras"})
	top = v(22, 226)
	verhoog(ovaal(top[0], top[1], 22, 22), 38, 38.0, {"zij": "eigen/gras"})
	pad(vv([[-20, 334], [26, 330], [70, 322], [124, 318], [182, 322], [232, 334], [300, 350]]), 12, "aarde/pad", {"rafel": 0.45})
	strooi(["madelief_klein", "spriet", "boterbloem"], overal(), 60, {"op": ["eigen/gras", "gras"], "groep": 3, "zaad": 4})
	# --- de lagen van de wolk (alle plat achter de dieren, behalve de zoom)
	_lagen()
	# --- links
	var q := v(42, 280)
	_ding("pakjes", "pakjes", 42, 280, 4, {"lus": false})
	blok.append([q[0] - 6, q[1] - 18, q[0] + 8, q[1] + 16])
	_ding("wolkbord", "wolkbord", 74, 350, 2, {"lus": false})
	_blok(74, 350, 3)
	# --- rechts
	var bo := v(264, 218)
	zet("bloesemboom", bo[0], bo[1], {"y": 0, "los": false, "p": {"maat": 1.02, "kleur": "roze", "zaad": 3}})
	_ding("nest", "nest", 158, 230, 2, {"ms": 1700})
	for k in range(2, 6): beeldje("nest#%d" % k, "nest", {"beeld": k})
	_ding("raket", "raket", RAKET.x, RAKET.y, 6, {"lus": false})
	_blok(RAKET.x, RAKET.y, 9)
	beeldje("raket_rookt#0", "rook", {"beeld": 0})
	beeldje("raket_rookt#1", "rook", {"beeld": 1})
	beeldje("raket_weg", "kring")
	_stuk("brandplek", "leeg", true, RAKET.x, RAKET.y)                  # bij het vertrek: ligt onder de damp zodra de raket loskomt (beeld raket_weg)
	_vlak([0, 0, 1, 1])
	_stuk("raketdamp", "leeg", true, RAKET.x, RAKET.y)                  # damp op de grond: raketdamp#0..4
	for k in 5: beeldje("raketdamp#%d" % k, "damp", {"beeld": k})
	dingen[-1].merge({"ver": false, "d": 8}, true)
	_vlak([int(RAKET.x) - 40, int(RAKET.y) + 2, 80, 20])
	_ding("vlaggetje", "vlag", RAKET.x + 1, RAKET.y - 122, 4, {"ms": 210})
	_ding("maanzak", "maanzak", RAKET.x - 1, RAKET.y - 10, 3, {"lus": false})
	_ding("raketbord", "raketbord", RAKET.x + 27, RAKET.y - 58, 3, {"lus": false})
	for i in [-3, -2, -1]: dingen[i]["d"] = int(RAKET.y) - O.y + 6 + i - int(dingen[i].x + dingen[i].z)          # ze hangen hoog, maar horen bij de raket
	_ding("knop", "knop", KNOP.x, KNOP.y, 2, {"lus": false})
	beeldje("knop_in", "knop", {"in": true})
	_ding("weger", "weger", WEGER.x, WEGER.y, 5, {"lus": false})
	_blok(WEGER.x, WEGER.y, 7)
	vooraan("straal", 14, 366, {"n": 4, "zaad": 2})
	vooraan("straal", 262, 372, {"n": 4, "zaad": 5})
	# --- 's avonds
	lichtjes.append([Vector2i(int(RAKET.x), int(RAKET.y) - 78), 46, Palet.LICHT_D])
	lichtjes.append([Vector2i(int(RAKET.x), int(RAKET.y) - 36), 60, Palet.LICHT_D])
	lichtjes.append([Vector2i(150, 286), 124, Color("#FFF0DC")])
	if not avond:                              # achter het raam van de raket brandt dan licht
		for d in dingen:
			if d.id != "raket": continue
			platen["raket_avond"] = uitsnede(_plaat("raket", {"beeld": 1}), pixel(d.x, d.z))
			d["avond"] = "raket_avond"

## Wat er wisselt. Zonder toestand is het stand A. In het script (LOS = wolk_klaar of dag_klaar):
##   wolk         wolk | wolk_veert | wolk_stijgt#0..3 | wolk_los
##   zoom, wolkbrief, wolkjes, wolkje2, wolkje3, flapjes     weg in B
##   wolkschaduw  leeg | wolkschaduw           regen_onder  leeg | regen_onder (lus, 6 beeldjes)
##   tulpen       leeg | tulpen (lus) | tulpen#2 | tulpen#3      tulp_los  leeg | tulp_los#0, #1
##   regenboog    leeg | regenboog (vanaf dag_klaar)
##   brandplek    leeg | raket_weg              raketdamp    leeg | raketdamp#0..4 (allebei alleen tijdens het vertrek)
##   kijkgat      kijkgat | kijkgat_pot        raket_vliegt  leeg | raket_vliegt#0..4
func _lagen() -> void:
	platen["leeg"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	_stuk("regenboog", "leeg", true)
	beeldje("regenboog", "regenboog")
	_vlak([0, 0, 1, 1])
	_stuk("kijkgat", "kijkgat")
	beeldje("kijkgat_pot", "kijkgat", {"pot": 1})
	_vlak([14, 180, 38, 38])
	_stuk("wolkschaduw", "schaduw", true)
	_stuk("raket_vliegt", "leeg", true)
	for k in 5: beeldje("raket_vliegt#%d" % k, "vlucht", {"beeld": k})
	for w in [["wolkjes", 84, 92, 0], ["wolkje2", 196, 74, 1], ["wolkje3", 176, 118, 2]]:
		var q := voxel(w[1], w[2])
		ding(w[0], "wolkje", q.x, q.y, 1, {"als": w[0], "p": {"soort": w[3]}, "deint": 1, "ms": [620, 760, 540][w[3]], "ver": true, "blok": false, "spiegel": false})
	for k in [1, 2]: beeldje("wolkjes#%d" % k, "wolkje", {"soort": 0, "oog": k})
	_stuk("wolk", "wolk")
	_vlak([66, 158, 104, 100])
	beeldje("wolk_veert", "wolk", {"veer": 5.0})
	for k in 4: beeldje("wolk_stijgt#%d" % k, "wolk", {"t": [0.15, 0.4, 0.68, 0.9][k]})
	beeldje("wolk_los", "wolk", {"t": 1.0})
	var f := v(O.x, O.y)
	ding("flapjes", "flapjes", f[0], f[1], 4, {"ms": 330, "ver": true, "schaduw": false, "blok": false})
	_vlak([0, 0, 1, 1])
	_ding("wolkbrief", "wolkbrief", 126, 214, 2, {"ms": 900})
	# de tulpen op de heuvel, en de voorste rand van de wolk (daar zak je in)
	_stuk("tulpen", "leeg", true, 112, 236)
	for k in 4: beeldje("tulpen#%d" % k, "tulpen", {"beeld": k})
	for k in 2: verschoven("tulpen_wiegt#%d" % k, "tulpen#%d" % k, Vector2i.ZERO)
	_vlak([86, 202, 46, 42])
	_stuk("tulp_los", "leeg", true, 140, 294)
	for k in 2: beeldje("tulp_los#%d" % k, "tulp_los", {"beeld": k})
	_vlak([122, 278, 36, 26])
	ding("zoom", "zoom", 0, 0, 1, {"als": "zoom", "schaduw": false, "blok": false, "y": 0, "d": 284 - O.y})
	_vlak([0, 0, 1, 1])
	_stuk("regen_onder", "leeg", true)
	for k in 6: beeldje("regen_onder#%d" % k, "regen", {"beeld": k})
	dingen[-1].merge({"ver": false, "d": 330 - O.y}, true)
	_vlak([0, 0, 1, 1])

func _vlak(r: Array) -> void: dingen[-1]["vlak"] = r

## Een grote laag met één beeld; `leeg`: hij is er pas met een toestand.
func _stuk(id_: String, naam: String, leeg := false, px := float(O.x), py := float(O.y)) -> void:
	var q := v(px, py)
	if naam != "leeg": platen[id_ if naam != "schaduw" else "wolkschaduw"] = _plaat(naam, {})
	var beeld: String = "leeg" if leeg else id_
	dingen.append({"id": id_, "plaat": beeld, "x": q[0], "z": q[1], "y": 0, "d": 0, "ver": true, "beeld": [beeld], "ms": 300, "lus": false})

func _ding(id_: String, naam: String, px: float, py: float, n: int, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], n, {"y": 0, "blok": naam == "knop"}.merged(op, true))

func _blok(px: float, py: float, r: int) -> void:
	var q := v(px, py)
	blok.append([q[0] - r, q[1] - r, q[0] + r, q[1] + r])

# ------------------------------------------------------------------ lucht en kuil

## Veel licht: de gloed zit achter Soes, en waaiert in brede banen uit. Links hangt een bleke dagmaan.
func _lucht() -> void:
	lucht([Color("#8FC7F0"), Color("#A3D2F3"), Color("#B8DEF6"), Color("#CDE9F7"), Color("#E0F2F5"), Color("#EFF6EC"), Color("#FBF5DF"), Color("#FFEFCF")], 236, {
		"avond": [Color("#5A61A8"), Color("#6C6FB3"), Color("#8280BD"), Color("#9D92C5"), Color("#BBA3C6"), Color("#D9B4C0"), Color("#F0C6B8")], "maan": Vector2i(int(M.MAAN.x), int(M.MAAN.y))} if avond else {})
	if avond: return
	var m := Vector2(114, 132)
	for y in 236:
		for x in b:
			var a := Vector2(x + 0.5 - m.x, (y + 0.5 - m.y) * 1.08)
			var d := a.length()
			var t := clampf(1.0 - d / 112.0, 0.0, 1.0)
			t = floorf(t * 7.0 + (0.42 if (x + y) & 1 else 0.0)) / 7.0
			if fposmod(a.angle() * 13.0 / TAU + 0.18, 1.0) < 0.44 and d > 30.0: t = maxf(t, 0.0) + 0.26 * clampf(1.0 - (d - 60.0) / 110.0, 0.0, 1.0)
			if t > 0.0: punt(x, y, Color("#FFFCEC"), minf(0.96, t))
	for y in range(-12, 13):
		for x in range(-12, 13):
			if Vector2(x, y).length() > 11.4: continue
			var schijf := Vector2(x + 5, y - 3).length() < 11.5
			var vlek := Vector2(x + 3, y + 3).length() < 2.6 or Vector2(x + 1, y - 5).length() < 1.9 or Vector2(x - 4, y - 1).length() < 1.4
			punt(int(M.MAAN.x) + x, int(M.MAAN.y) + y, Color("#FFFFFF") if not vlek else Color("#DDEBF7"), 0.86 if schijf else 0.34)
