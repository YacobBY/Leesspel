# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De moestuin van Knol, op de heuvel achter de molen. Achter: een hoge tuin achter een stenen muur, met de stroman, het kasje, de
## wortels en een lijn met vliegers voor het feest. Voor: het erf, met de reuzenpompoen, de regenton, de slaaptent van bonenstaken en
## drie kroppen sla (Knol telt ze elk uur: vandaar de stokjes met een, twee en drie streepjes).
## Verhaal (tmp/plan/PLAN.md): uitgangen naar molen en bijenwei, Knol staat op "gast", dingen "tuinbord" en "stroman".
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").
## Na het windlied: zet het ding "vliegers" op "vliegers_waait" (een lusje van 4 beeldjes).

const TERRAS := 20      ## zo hoog (px) ligt de tuin boven het erf

## Een plek in pixels, als voxels op hele getallen.
static func _vx(px: float, py: float) -> Array:
	return [roundi((py - 96 + (px - 135) / 2.0) / 2.0), roundi((py - 96 - (px - 135) / 2.0) / 2.0)]

static func _verstop(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _vx(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	var vloer := []
	for q in [[4, 208], [58, 236], [106, 252], [150, 244], [178, 246], [222, 262], [266, 256], [266, 304], [196, 300], [158, 304], [134, 344], [78, 344], [68, 300], [30, 276], [4, 252]]: vloer.append(_vx(q[0], q[1]))
	return {
		"naam": "De moestuin", "gebied": "heuvels", "geluid": "weide", "avond": true,
		"vloer": vloer,
		"staan": {"gast2": [120, 124, 2], "speler": _vx(100, 294) + [0], "gast": _vx(208, 270) + [3], "maatje": _vx(150, 260) + [3]},
		"uitgangen": [
			{"id": "molen", "naar": "molen", "vlak": [0, 196, 36, 60], "loop": _vx(22, 234), "richting": "links"},
			{"id": "bijenwei", "naar": "bijenwei", "vlak": [234, 244, 36, 60], "loop": _vx(248, 280), "richting": "rechts"}],
		"grapjes": [
			{"id": "pompoen", "ding": "pompoen", "geluid": "klop", "zin": "Burp! O, pardon.",
				"doet": [{"schud": 1}, {"beeld": "pompoen#1", "ms": 350}, {"geluid": "hap"}, {"deeltjes": "kruimel"}, {"beeld": "pompoen#2", "ms": 650}, {"beeld": "pompoen#3", "ms": 900}, {"geluid": "toeter"}, {"beeld": "pompoen#4", "ms": 700},
					{"beeld": "pompoen#3", "ms": 350}, {"beeld": "pompoen#2", "ms": 250}, {"geluid": "plop"}, {"beeld": "pompoen#5", "ms": 1200}, {"beeld": "pompoen#0", "ms": 100}]},
			{"id": "stroman", "ding": "stroman", "geluid": "ritsel",
				"doet": [{"schud": 1}, {"beeld": "stroman#2", "ms": 260}, {"geluid": "piep"}, {"beeld": "stroman#3", "ms": 1100}, {"beeld": "stroman#2", "ms": 160}, {"beeld": "stroman#0", "ms": 100}],
				"derde_zin": "Boe! Nu schrik jij!",
				"derde": [{"wacht": 250}, {"geluid": "hee"}, {"beeld": "stroman#4", "ms": 900}, {"geluid": "vleugels"}, {"deeltjes": "blad"}, {"beeld": "stroman#5", "ms": 350}, {"geluid": "lach"}, {"hop": 4}, {"hop": 4}, {"beeld": "stroman#5", "ms": 400}, {"beeld": "stroman#6", "ms": 1100}, {"beeld": "stroman#0", "ms": 100}]},
			{"id": "kas", "ding": "kas", "geluid": "ritsel", "zin": "Ha, ha, hatsjoe!",
				"doet": [{"beeld": "kas#1", "ms": 550}, {"geluid": "schuiffluit_op"}, {"beeld": "kas#2", "ms": 550}, {"beeld": "kas#3", "ms": 1100}, {"geluid": "nies"}, {"beeld": "kas#4", "ms": 300}, {"deeltjes": "ster"}, {"schud": 2}, {"beeld": "kas#4", "ms": 200}, {"beeld": "kas#3", "ms": 500}, {"beeld": "kas#2", "ms": 220}, {"beeld": "kas#1", "ms": 220}, {"beeld": "kas#0", "ms": 100}]},
			{"id": "wortels", "ding": "wortels", "geluid": "schuif",
				"doet": [{"beeld": "wortelbed#1", "ms": 600}, {"beeld": "wortelbed#2", "ms": 700}, {"geluid": "piep"}, {"beeld": "wortelbed#3", "ms": 900}, {"geluid": "plop"}, {"beeld": "wortelbed#4", "ms": 900}, {"deeltjes": "stof"}, {"wacht": 300}, {"beeld": "wortelbed#5", "ms": 700}, {"beeld": "wortelbed#0", "ms": 100}]},
			{"id": "ton", "ding": "ton", "geluid": "bubbel", "zin": "Niet kijken, ik zit in bad!",
				"doet": [{"beeld": "regenton#1", "ms": 500}, {"beeld": "regenton#2", "ms": 350}, {"geluid": "tjilp"}, {"beeld": "regenton#3", "ms": 1300}, {"deeltjes": "druppel"}, {"beeld": "regenton#4", "ms": 800}, {"beeld": "regenton#1", "ms": 400}, {"beeld": "regenton#0", "ms": 100}]},
			{"id": "sla", "ding": "sla", "geluid": "hap", "zin": "Ja, ja, ik wied al.",
				"doet": [{"beeld": "slabed#1", "ms": 500}, {"beeld": "slabed#2", "ms": 1000}, {"geluid": "zucht"}, {"beeld": "slabed#3", "ms": 350}, {"beeld": "slabed#4", "ms": 350}, {"beeld": "slabed#3", "ms": 350}, {"beeld": "slabed#4", "ms": 350}, {"beeld": "slabed#3", "ms": 350}, {"deeltjes": "druppel"}, {"beeld": "slabed#1", "ms": 400}, {"beeld": "slabed#0", "ms": 100}]},
			{"id": "molshoop", "ding": "molshoop", "geluid": "schuif",
				"doet": [{"beeld": "molshoop#1", "ms": 250}, {"geluid": "schuiffluit_op"}, {"beeld": "molshoop#2", "ms": 700}, {"beeld": "molshoop#3", "ms": 700}, {"beeld": "molshoop#4", "ms": 900}, {"geluid": "plop"}, {"beeld": "molshoop#1", "ms": 200}, {"beeld": "molshoop#0", "ms": 100}],
				"derde_zin": "Stil toch! Ik drink thee.",
				"derde": [{"schud": 2}, {"beeld": "molshoop#1", "ms": 300}, {"deeltjes": "stof"}, {"beeld": "molshoop#5", "ms": 1300}, {"geluid": "slurp"}, {"beeld": "molshoop#6", "ms": 800}, {"beeld": "molshoop#5", "ms": 700}, {"beeld": "molshoop#1", "ms": 200}, {"beeld": "molshoop#0", "ms": 100}]},
			{"id": "pruimenboom", "ding": "pruimenboom", "geluid": "ritsel",
				"doet": [{"schud": 1}, {"deeltjes": "blad", "aantal": 5}, {"geluid": "tjilp"}, {"beeld": "pruimenboom#1", "ms": 800}, {"beeld": "pruimenboom#2", "ms": 220}, {"geluid": "plop"}, {"beeld": "pruimenboom#3", "ms": 1100}, {"beeld": "pruimenboom#0", "ms": 100}]}],
		"verstop": [_verstop("bij_tent", 74, 312), _verstop("bij_muur", 98, 242), _verstop("bij_pompoen", 158, 242), _verstop("bij_sla", 238, 310, "sla"), _verstop("bij_pad", 72, 262)],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg: een warme oogstlucht en akkers op de heuvels
	lucht([Color("#A3D3EC"), Color("#B5DDEE"), Color("#C9E7EA"), Color("#DDEEDD"), Color("#EFF2CC"), Color("#FAECBC"), Color("#FFE2AC")], 112, {"zon": Vector2i(176, 44), "maan": Vector2i(176, 44)})
	wolk(112, 30, 44, 5)
	wolk(136, 60, 24, 9)
	verte("heuvels/ver", 84, 34, {"nevel": 0.40, "zaad": 11, "nevelkleur": Color("#F4EFC8") if not avond else Color("#B493BC")})
	verte("heuvels/velden", 94, 32, {"zaad": 7, "nevel": 0.05, "schuif": 150, "nevelkleur": Color("#F4EFC8") if not avond else Color("#B493BC")})
	verte("bos", 98, 9, {"zaad": 5, "schuif": 60, "nevel": 0.06})
	# --- de grond
	grond("gras", 106, {"golf": 3.0})
	var tuin := veelhoek([[-80, -80], [58, -80], [60, -20], [60, 68], [57, 75], [50, 77], [-80, 77]])
	verhoog(tuin, TERRAS, 0.0, {"zij": "natuursteen/mos"})
	verhoog(ovaal(-17, 41, 42, 36), 33, 32.0)          # de heuvel waar de molen op staat
	vlak(vak(14, 24, 57, 74).ruw(2.0), "aarde/akker", {"rand": "gras/kort", "rafel": 0.4})
	pad([[-12, 42], [-3, 50], [-8, 62], [-22, 78]], 5)
	pad([[20, 106], [46, 100], [66, 94], [84, 84], [108, 74], [146, 60]], 14)
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 120, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], vak(60, 100, 170, 190), 14, {"op": ["gras"], "groep": 4})
	strooi(["klaproos", "boterbloem"], vak(-30, -30, 60, 24), 10, {"op": ["gras"], "groep": 3})
	# --- de hoge tuin
	zet("molentje", -17, 41, {"p": {"zonder_rand": true}})
	ding("stroman", "stroman", 25, 65, 2, {"ms": 1700})
	for k in range(2, 7): beeldje("stroman#%d" % k, "stroman", {"beeld": k})
	ding("kas", "kas", 38, 36, 5, {"lus": false})
	ding("wortels", "wortelbed", 47, 66, 6, {"lus": false})
	zet("lampje", 52, 34, {"y": 27, "schaduw": false, "blok": false, "d": 6})
	ding("pruimenboom", "pruimenboom", 50, -6, 4, {"lus": false})       # pruimen: de appels hangen in de bijenwei
	ding("vliegers", "vliegers", 53, 27, 1, {"als": "vliegers_slap", "schaduw": false, "blok": false})
	for k in 4: beeldje("vliegers_waait#%d" % k, "vliegers", {"waait": true, "beeld": k})
	# --- het erf
	ding("pompoen", "pompoen", 78, 41, 6, {"lus": false})
	ding("ton", "regenton", 68, 58, 5, {"lus": false})
	ding("druppel", "druppel", 69, 68, 5, {"y": 5, "ms": 420, "d": 4, "schaduw": false})
	zet("bonentent", 72, 128)
	ding("sla", "slabed", 135, 95, 5, {"lus": false})
	ding("tuinbord", "bord", 120, 112, 1)
	ding("molshoop", "molshoop", 107, 125, 7, {"lus": false})
	ding("koolwit", "koolwit", 134, 90, 2, {"y": 14, "ms": 170, "d": 20})
	ding("bij", "bij", 116, 48, 2, {"y": 16, "ms": 90, "d": 20})
	# --- helemaal vooraan
	vooraan("gras_voor", -16, 367, {"zaad": 2, "breed": 24, "bloem": Palet.HERFST[2]})
	vooraan("gras_voor", 222, 370, {"zaad": 6, "breed": 18, "bloem": Palet.HERFST[1]})
	# --- 's avonds: het lampje in de tent en dat bij de deur van het kasje
	lichtje(54, 36, 24, 50)
	if not avond: _licht_in_de_kas()
	lichtje(83, 128, 18, 60)

## 's Avonds brandt er licht in het kasje (alleen als het stilstaat; tijdens het grapje is het donker).
func _licht_in_de_kas() -> void:
	for d in dingen:
		if d.id != "kas": continue
		platen["kas@avond"] = uitsnede(_plaat("kas", {"licht": true}), pixel(d.x, d.z, d.y))
		d["avond"] = "kas@avond"
