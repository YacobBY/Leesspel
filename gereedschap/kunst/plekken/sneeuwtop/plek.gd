# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De sneeuwtop: een hut als een punt, boven de wolken. Wie hier woont breit alles wat het koud heeft iets warms: de schoorsteen een
## muts, de den een sjaal, de sneeuwpop oorwarmers. Van achter naar voren: ochtendlucht, bergen, de slapende berg, een zee van wolken,
## de rand met de waslijn, de hut en de den, de bevroren vijver, het pad naar beneden, en toppen van dennen die van lager komen.
const O := Vector2i(135, 96)

## Van pixel naar voxel op de vlakke grond.
static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func b_(naam: String, rij: Array) -> Array:
	return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De sneeuwtop", "gebied": "hoog", "geluid": "wind", "avond": not OS.has_environment("SNEL"),
		"vloer": vv([[84, 226], [112, 212], [132, 222], [146, 252], [200, 264], [256, 256], [256, 326], [178, 340], [162, 354], [104, 354], [100, 330], [70, 312], [64, 250]]),
		"staan": {"speler": v(112, 290) + [0], "maatje": v(158, 324) + [3], "gast": v(176, 266) + [3], "deur": v(110, 240) + [3]},
		"uitgangen": [{"id": "ruine", "naar": "ruine", "vlak": [96, 318, 76, 42], "loop": v(130, 342), "richting": "voor"}],
		"grapjes": [
			{"id": "muts", "ding": "muts", "geluid": "stoom",
				"doet": b_("muts", [[4, 350], [5, 600]]) + [{"geluid": "poef"}] + b_("muts", [[6, 200], [7, 700], [8, 260]]) + [{"geluid": "plof"}, {"deeltjes": "stof"}] + b_("muts", [[9, 1000], [0, 100]])},
			# na een nies is het een gewone sneeuwpop; de derde keer blijkt hij benen te hebben
			{"id": "sneeuwpop", "ding": "sneeuwpop", "geluid": "snuif",
				"doet": b_("sneeuwpop", [[1, 700]]) + [{"geluid": "nies"}, {"deeltjes": "sneeuw"}] + b_("sneeuwpop", [[2, 420], [3, 900]]) + [{"geluid": "plop"}] + b_("sneeuwpop", [[4, 800], [0, 100]]),
				"derde_zin": "Sst! Jij zag niets, toch?",
				"derde": b_("sneeuwpop", [[3, 500]]) + [{"geluid": "schuiffluit_op"}] + b_("sneeuwpop", [[5, 700], [6, 240], [7, 240], [6, 240], [7, 240], [6, 240], [7, 240], [5, 400]]) + [{"geluid": "plof"}, {"deeltjes": "sneeuw"}] + b_("sneeuwpop", [[0, 100]])},
			{"id": "slee", "ding": "slee", "geluid": "zoef", "zin": "Nog een keer! Nog een keer!",
				"doet": [{"schuif": [96, 48], "ms": 700}, {"wacht": 700}, {"geluid": "schuif"}, {"beeld": "slee#1", "ms": 50}, {"schuif": [-96, -48], "ms": 1500}, {"beeld": "slee#1", "ms": 500}, {"schud": 2}, {"deeltjes": "sneeuw"}, {"geluid": "giechel"},
					{"beeld": "slee#2", "ms": 260}, {"beeld": "slee#3", "ms": 900}, {"geluid": "zoef"}, {"schuif": [96, 48], "ms": 700}, {"wacht": 500}, {"beeld": "slee#0", "ms": 50}, {"terug": true}]},
			{"id": "wak", "ding": "wak", "geluid": "bubbel", "zin": "Hee! Ik lig in mijn bed!",
				"doet": b_("wak", [[1, 200], [0, 200], [1, 260], [2, 500]]) + [{"geluid": "plons"}, {"deeltjes": "druppel"}] + b_("wak", [[3, 700], [4, 900], [5, 1000], [4, 200]]) + [{"geluid": "plonsje"}] + b_("wak", [[6, 260], [0, 100]])},
			{"id": "was", "ding": "was", "vlak": [124, 126, 94, 46], "geluid": "kristal",
				"doet": b_("was", [[1, 160], [3, 160], [1, 160]]) + [{"geluid": "noot"}, {"deeltjes": "noot"}] + b_("was", [[4, 260], [5, 260], [4, 260], [5, 260], [6, 160], [4, 260], [5, 260], [6, 500], [2, 200]]) + [{"geluid": "kristal"}]},
			{"id": "raam", "ding": "raam", "geluid": "piep",
				"doet": b_("raam", [[1, 500], [2, 450], [3, 450], [4, 800], [5, 260], [4, 500]]) + [{"geluid": "veeg"}] + b_("raam", [[6, 900], [7, 200], [6, 700], [1, 200], [0, 100]])},
			{"id": "berg", "ding": "berg", "vlak": [146, 60, 66, 58], "geluid": "rommel", "zin": "Is het al zomer?",
				"doet": b_("berg", [[1, 700], [2, 900], [3, 700], [2, 500]]) + [{"geluid": "gaap"}] + b_("berg", [[4, 1300], [0, 100]])}],
		"verstop": [
			schuil("wolmand", 140, 208),
			schuil("achter_pop", 28, 268, "sneeuwpop"),
			schuil("aan_het_ijs", 150, 226),
			schuil("hoek_van_de_hut", 84, 222),
			schuil("bij_de_slee", 250, 270),
			schuil("achter_bord", 72, 330, "topbord")]}

# ------------------------------------------------------------------ hulpjes

## (px, py) is het voetpunt op het scherm als de grond daar vlak is.
func neer(naam: String, px: float, py: float, op := {}) -> void:
	var q := v(px, py)
	zet(naam, q[0], q[1], op)
	_vorm(naam, q, op)

func los(id_: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], beeld, op.merged({"als": id_}))
	_vorm(naam, q, op)

## Zachte modellen zijn een plaatje; hun schaduw en hun plek op de vloer komen uit de voxels ernaast (<naam>_vorm).
func _vorm(naam: String, q: Array, op: Dictionary) -> void:
	if not _tabel_eigen().has(naam + "_vorm"): return
	_schaduw_en_blok(naam + "_vorm", q[0], q[1], _op_hoogte(q[0], q[1], op), op.get("p", {}))

func ov(px: float, py: float, r: float) -> Gebied:
	var q := voxel(px, py)
	return ovaal(q.x, q.y, r, r)

## Het poollicht: groene en lila gordijnen in de avondlucht.
func _poollicht() -> void:
	for x in b:
		for i in 3:
			var voet: float = [66.0, 50.0, 84.0][i] + 13.0 * sin(x * [0.034, 0.026, 0.045][i] + i * 2.1) + 5.0 * sin(x * 0.11 + i)
			var hoog: float = [40.0, 30.0, 22.0][i] * (0.65 + 0.35 * sin(x * 0.21 + i * 1.7 + sin(x * 0.05) * 3.0))
			for j in int(hoog):
				var t := 1.0 - j / hoog
				if t < 0.35 and (x + j) % 2: continue
				punt(x, int(voet) - j, Palet.MINT[1].lerp(Palet.LILA[1], 1.0 - t), 0.10 + 0.34 * ceilf(t * 4.0) / 4.0)

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: ochtendlucht, een kam van bergen, de slapende berg, en overal wolken onder ons
	lucht("ochtend", 134, {"zon": Vector2i(222, 30), "maan": Vector2i(222, 30)})
	if avond: _poollicht()
	else:
		wolk(132, 40, 34, 3)
		wolk(8, 30, 40, 5)
	verte("bergen/hoog", 128, 52, {"nevel": 0.52, "nevelkleur": Color("#F6DFE4") if not avond else Color("#9A80B8"), "zaad": 7, "schuif": 20})
	verte("eigen/berg", 136, 84, {"zaad": 3, "schuif": -182})
	verte("eigen/ruine", 136, 15, {"schuif": -161})
	verte("eigen/wolkenzee", 160, 40, {"zaad": 9})
	# --- de grond
	grond("eigen/sneeuw", 156, {"golf": 3.0})
	pad([v(104, 204), v(114, 226), v(140, 250), v(152, 278), v(140, 306), v(128, 332), v(136, 380)], 14, "eigen/pad", {"rafel": 0.5, "ruw": 3.0})
	var meer := ov(200, 226, 18.5).ruw(1.6, 13.0, 4)
	vlak(meer, "eigen/ijs", {"rand": "eigen/pad", "randbreed": 1.6, "rafel": 0.2})
	na_grond(_sporen)
	# --- achteraan
	los("was", "waslijn", 118, 188, 4, {"y": 0, "ms": 340, "blok": false, "schaduw": false, "d": -12})
	for i in 3: beeldje("was#%d" % (4 + i), "waslijn", {"beeld": 4 + i})
	los("den", "sneeuwden", 252, 184, 4, {"p": {"maat": 0.95, "zaad": 2, "sjaal": true}, "ms": 300})
	# --- de hut
	neer("hut", 94, 196, {"los": false})
	var hx: int = v(94, 196)[0]
	var hz: int = v(94, 196)[1]
	ding("raam", "raam", hx + 1, hz - 1, 1, {"y": 25, "als": "raam", "d": 3, "blok": false, "schaduw": false, "p": {"beeld": 0, "zonder_rand": true}})
	for i in range(1, 8): beeldje("raam#%d" % i, "raam", {"beeld": i})
	ding("muts", "muts", hx - 19, hz + 7, 4, {"y": 40, "ms": 420, "d": 30, "blok": false, "schaduw": false})
	for i in range(4, 10): beeldje("muts#%d" % i, "muts", {"beeld": i})
	los("wolmand", "wolmand", 144, 192)
	# --- vooraan
	los("sneeuwpop", "sneeuwpop", 44, 290, 8, {"lus": false})
	los("slee", "sleetje", 224, 296, 4, {"lus": false, "schaduw": false, "blok": [v(224, 296)[0] - 12, v(224, 296)[1] - 7, v(224, 296)[0] + 14, v(224, 296)[1] + 7]})
	los("topbord", "topbord", 84, 344)
	los("wak", "wak", 202, 228, 7, {"lus": false, "blok": false, "schaduw": false})
	los("berg", "berg", 180, 104, 5, {"lus": false, "ver": true})
	# --- vlokken, op een paar plekken en in verschillend tempo
	for i in 4:
		var q := v([40, 104, 164, 236][i], 300)
		ding("vlok%d" % i, "vlokken", q[0], q[1], 8, {"p": {"zaad": i % 3 + 1}, "als": "vlokken%d" % (i % 3), "ms": [150, 190, 170, 210][i], "y": [76, 58, 80, 62][i], "d": 300, "blok": false, "schaduw": false})
	# --- helemaal vooraan: toppen van dennen die lager staan
	vooraan("sneeuwden", 2, 400, {"maat": 0.80, "zaad": 3})
	vooraan("sneeuwden", 266, 404, {"maat": 0.76, "zaad": 6})
	vooraan("sneeuwden", 226, 412, {"maat": 0.60, "zaad": 5})
	# --- 's avonds
	lichtje(hx + 4, hz, 14, 74)
	lichtje(hx + 12, hz, 0, 66)

## Sporen in de sneeuw: van de slee, die naar rechts beneden is gegaan, en van kleine voeten naar de sneeuwpop.
func _sporen() -> void:
	for s in [-5, 5]:
		for i in 40:
			var q := v(224, 296)
			var p := pixel(q[0] + 10 + i, q[1] + s)
			for a in 2: punt(p.x + a, p.y, Color("#C4CFE8"))
			punt(p.x + 1, p.y + 1, Color("#FFFDF8"))
	# een draad rode wol: van de mand, met een lus, achter de hengel langs naar de sjaal om de den, die nog niet af is
	var w: Array = [Vector2(144, 194), Vector2(152, 197), Vector2(163, 196), Vector2(171, 188), Vector2(166, 180), Vector2(159, 184), Vector2(164, 190),
		Vector2(173, 184), Vector2(182, 175), Vector2(195, 172), Vector2(208, 175), Vector2(217, 183), Vector2(226, 184), Vector2(232, 182)]
	var lijn: Array[Vector2i] = []
	for i in range(1, w.size() - 2):
		for j in 24:
			var q := Vector2i((w[i] as Vector2).cubic_interpolate(w[i + 1], w[i - 1], w[i + 2], j / 24.0).round())
			if lijn.is_empty() or lijn[-1] != q: lijn.append(q)
	for q in lijn: punt(q.x, q.y + 1, Color("#B7C2E0"), 0.6)
	for q in lijn: punt(q.x, q.y, Palet.ROOD[2])
