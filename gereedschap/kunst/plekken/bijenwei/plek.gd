# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bijenwei: een bijendorp op een groen heuveltje, een oude scheve appelboom met een schommel, en een honingkraampje.
## Van achter naar voren: honingkleurige lucht, bloemheuvels met de molen, de heuvel met huisjes achter een stapelmuurtje met de
## oude korf erop, rijen lavendel, de appelboom, het pad, de open wei met de stronk, en grote bloemen vooraan.
## Verhaal (tmp/plan/PLAN.md): uitgangen naar moestuin (links) en bosrand (rechts), dingen "bijenbord", "stronk", "korf" en "bijen".
## "bijen" staat op "bijen_korf" (een zwerm voor het bordje van de korf); na de bloemen op de stronk op "bijen_stronk": dan zit de
## zwerm op de stronk, met de vaas bloemen erbij, en is het bordje op de korf te lezen. Geen wind in dit verhaal: niets wappert.
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").
const Licht := preload("res://texturen/licht.gd")

const HEUVEL := Vector2(1, 49)
const BOOM := Vector2(69, 23)
const KORF := Vector2(33, 41)
const STRONK := Vector2(119, 79)

## Een plek op het beeld (pixels) als hele voxels op de grond.
static func _vx(px: float, py: float) -> Array:
	return [roundi((py - 96 + (px - 135) / 2.0) / 2.0), roundi((py - 96 - (px - 135) / 2.0) / 2.0)]

func gegevens() -> Dictionary:
	var vloer := []
	for q in [[4, 280], [28, 284], [82, 256], [112, 238], [126, 212], [150, 196], [178, 218], [200, 212], [226, 200], [240, 222], [266, 238], [266, 304], [236, 336], [150, 348], [84, 348], [60, 318], [4, 308]]: vloer.append(_vx(q[0], q[1]))
	return {
		"naam": "De bijenwei", "gebied": "heuvels", "geluid": "weide", "avond": true,
		"vloer": vloer,
		"staan": {"speler": _vx(140, 298) + [0], "maatje": _vx(174, 338) + [3], "gast": _vx(172, 248) + [3]},
		"uitgangen": [
			{"id": "moestuin", "naar": "moestuin", "vlak": [0, 262, 36, 56], "loop": _vx(18, 294), "richting": "links"},
			{"id": "bosrand", "naar": "bosrand", "vlak": [234, 228, 36, 58], "loop": _vx(252, 262), "richting": "rechts"}],
		"grapjes": [
			{"id": "schommel", "ding": "schommel", "geluid": "touw",
				"doet": _zwaai([[1, 200], [0, 90], [3, 200], [0, 90], [1, 200], [0, 90], [3, 180], [0, 100]]),
				# de derde keer gaat het te hard: over de kop, en het touw draait om de tak
				"derde_zin": "Hoger! Nog veel hoger!",
				"derde": _zwaai([[1, 180], [0, 80], [3, 180], [0, 70], [2, 200], [0, 70], [4, 220], [0, 60], [2, 90]]) + [{"geluid": "zoef"}] + _zwaai([[5, 90], [6, 90], [7, 110], [8, 90], [9, 90], [1, 70], [2, 60], [5, 60], [6, 60], [7, 70], [8, 60], [9, 60]])
					+ [{"geluid": "boing"}] + _zwaai([[10, 300]]) + [{"schud": 2}] + _zwaai([[10, 1100]]) + [{"geluid": "schuiffluit_neer"}] + _zwaai([[11, 260], [12, 200]]) + [{"deeltjes": "ster"}] + _zwaai([[11, 160], [12, 1300], [0, 100]])},
			{"id": "deurtje", "ding": "deurtje", "vlak": [2, 110, 48, 60], "geluid": "klop", "zin": "Doe de deur dicht, ik slaap nog.",
				"doet": [{"beeld": "deurtje#1", "ms": 350}, {"beeld": "deurtje#2", "ms": 900}, {"geluid": "gaap"}, {"beeld": "deurtje#3", "ms": 800}, {"beeld": "deurtje#4", "ms": 500}, {"beeld": "deurtje#2", "ms": 200}, {"geluid": "deur_dicht"}, {"beeld": "deurtje#1", "ms": 120}, {"beeld": "deurtje#0", "ms": 100}]},
			{"id": "toren", "ding": "koor", "vlak": [18, 34, 58, 84], "geluid": "bij",
				"doet": [{"beeld": "koor#1", "ms": 260}, {"beeld": "koor#2", "ms": 260}, {"beeld": "koor#3", "ms": 420}, {"deeltjes": "noot"}, {"beeld": "koor#4", "ms": 260}, {"beeld": "koor#5", "ms": 260}, {"beeld": "koor#4", "ms": 260}, {"deeltjes": "noot"}, {"beeld": "koor#5", "ms": 260}, {"beeld": "koor#3", "ms": 500}, {"beeld": "koor#0", "ms": 100}]},
			{"id": "was", "ding": "was", "geluid": "bij", "zin": "Hé, dat is mijn trui!",
				"doet": [{"beeld": "was#1", "ms": 900}, {"beeld": "was#2", "ms": 500}, {"geluid": "plop"}, {"beeld": "was#3", "ms": 300}, {"beeld": "was#4", "ms": 260}, {"beeld": "was#3", "ms": 300}, {"beeld": "was#4", "ms": 260}, {"deeltjes": "ster"}, {"beeld": "was#3", "ms": 500}, {"beeld": "was#0", "ms": 100}]},
			{"id": "vat", "ding": "vat", "geluid": "druppel",
				"doet": [{"beeld": "vat#1", "ms": 500}, {"beeld": "vat#2", "ms": 500}, {"beeld": "vat#3", "ms": 500}, {"beeld": "vat#4", "ms": 700}, {"geluid": "boing"}, {"beeld": "vat#5", "ms": 700}, {"geluid": "plof"}, {"beeld": "vat#6", "ms": 160}, {"schud": 1}, {"beeld": "vat#7", "ms": 900}, {"beeld": "vat#0", "ms": 100}]},
			{"id": "appel", "ding": "appel", "vlak": [172, 58, 92, 74], "geluid": "blaadjes",
				"doet": [{"schud": 2}, {"deeltjes": "blad"}, {"beeld": "appel#1", "ms": 110}, {"beeld": "appel#2", "ms": 90}, {"beeld": "appel#3", "ms": 60}, {"geluid": "stuiter"}, {"beeld": "appel#4", "ms": 130}, {"beeld": "appel#3", "ms": 500}, {"beeld": "appel#5", "ms": 350}, {"beeld": "appel#6", "ms": 450}, {"geluid": "hee"}, {"beeld": "appel#7", "ms": 1000}, {"beeld": "appel#6", "ms": 150}, {"beeld": "appel#5", "ms": 200}, {"beeld": "appel#0", "ms": 100}]},
			{"id": "mol", "ding": "mol", "geluid": "grind", "zin": "Hoor jij ook steeds gezoem?",
				"doet": [{"beeld": "mol#1", "ms": 200}, {"beeld": "mol#0", "ms": 150}, {"beeld": "mol#1", "ms": 200}, {"beeld": "mol#2", "ms": 450}, {"beeld": "mol#3", "ms": 900}, {"beeld": "mol#4", "ms": 700}, {"geluid": "oei"}, {"beeld": "mol#5", "ms": 400}, {"beeld": "mol#2", "ms": 120}, {"beeld": "mol#0", "ms": 100}],
				"derde_zin": "Zit er iets op mijn hoed?",
				"derde": [{"beeld": "mol#1", "ms": 200}, {"beeld": "mol#2", "ms": 400}, {"beeld": "mol#3", "ms": 500}, {"geluid": "bij"}, {"beeld": "mol#6", "ms": 1100}, {"beeld": "mol#7", "ms": 180}, {"beeld": "mol#6", "ms": 180}, {"beeld": "mol#7", "ms": 180}, {"geluid": "giechel"}, {"beeld": "mol#6", "ms": 900}, {"beeld": "mol#2", "ms": 120}, {"geluid": "poef"}, {"deeltjes": "stof"}, {"beeld": "mol#0", "ms": 100}]}],
		"verstop": [
			_verstop("bij_muur", 104, 216), _verstop("onder_schommel", 188, 226), _verstop("bij_bord", 224, 250), _verstop("bij_stronk", 186, 306), _verstop("bij_molshoop", 128, 334),
			{"id": "holle_boom", "x": 76, "z": 23, "y": 12, "achter": ""}],
	}

static func _verstop(naam: String, px: float, py: float) -> Dictionary:
	var q := _vx(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": ""}

## Een rij beeldjes van de schommel: [[beeld, ms], ...]
static func _zwaai(rij: Array) -> Array:
	return rij.map(func(q: Array) -> Dictionary: return {"beeld": "schommel#%d" % q[0], "ms": q[1]})

func _pad(punten: Array, breed: float) -> void:
	pad(punten.map(func(q: Array) -> Array: return _vx(q[0], q[1])), breed)

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg: een zachte honinglucht, bloemheuvels en de molen
	lucht([Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#DFF0EE"), Color("#F1F3E2"), Color("#FCF0D8"), Color("#FFE9C6")], 112, {"zon": Vector2i(150, 74), "maan": Vector2i(132, 40)})
	wolk(120, 26, 46, 3)
	wolk(20, 40, 30, 5)
	wolk(214, 34, 34, 8)
	verte("heuvels/ver", 106, 34, {"nevel": 0.45, "zaad": 6, "schuif": 20})
	verte("eigen/bloemheuvel", 112, 36, {"nevel": 0.22, "zaad": 5, "schuif": 60})
	_molen(148, 84)
	verte("eigen/bloemheuvel", 124, 30, {"nevel": 0.05, "zaad": 9, "schuif": 10})
	# --- de grond
	grond("eigen/weide", 112, {"golf": 3.0, "zij": "eigen/weidekant"})
	vlak(samen(ovaal(70, -8, 40, 24), ovaal(20, 16, 14, 12)).ruw(5.0, 14.0, 3), "eigen/bloemzee", {"rafel": 0.6})
	verhoog(ovaal(HEUVEL.x + 5, HEUVEL.y, 30, 32), 14, 9.0)
	verhoog(ovaal(HEUVEL.x - 1, HEUVEL.y - 5, 15, 15), 16, 8.0)
	vlak(veelhoek([[122, 100], [186, 100], [214, 140], [176, 164], [150, 178], [132, 166], [124, 130]].map(func(q: Array) -> Array: return _vx(q[0], q[1]))).ruw(1.5), "eigen/lavendel", {"rafel": 0.2})
	_pad([[300, 262], [250, 260], [205, 250], [160, 247], [118, 264], [70, 286], [20, 294], [-20, 296]], 13)
	_pad([[112, 266], [92, 262], [78, 266]], 9)
	vlak(samen(ovaal(64, 146, 26, 14), ovaal(150, 88, 14, 24)).ruw(5.0, 14.0, 8), "eigen/bloemzee", {"rafel": 0.6})
	Licht.vlekjes(self, ovaal(74, 44, 24, 24), {"dicht": 0.34, "sterk": 0.24})
	var weide := ["gras", "eigen"]
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 130, {"op": weide})
	strooi(["wei_wit", "madelief_klein", "wei_geel"], vak(60, 60, 170, 190), 14, {"op": weide, "groep": 3})
	strooi(["wei_lila", "klokje", "wei_roos"], samen(vak(56, 124, 100, 190), vak(120, 100, 170, 150)), 12, {"op": weide, "groep": 4})
	strooi(["wei_wit", "wei_geel", "wei_lila"], ovaal(HEUVEL.x + 5, HEUVEL.y, 28, 30), 14, {"op": weide, "groep": 3})
	strooi(["kiezel", "kiezels"], overal(), 16, {"op": ["aarde"]})
	# --- het bijendorp
	var brand := {"licht": avond}
	zet("toren", HEUVEL.x - 1, HEUVEL.y - 5, {"p": brand})
	zet("huisje", 13, 66, {"p": brand.merged({"rij": Palet.ROZE, "dak": Palet.LILA})})
	zet("huisje", 17, 38, {"p": brand.merged({"rij": Palet.LILA, "dak": Palet.MINT, "schoorsteen": true})})
	ding("rook", "rook", 15, 42, 8, {"y": hoogte(17, 38) / 2.0 + 22, "d": 2, "ms": 240})
	ding("koor", "koor", HEUVEL.x - 1, HEUVEL.y - 5, 6, {"lus": false, "d": 1, "schaduw": false, "blok": false})
	ding("deurtje", "deurtje", 13, 66, 5, {"lus": false, "d": 1, "schaduw": false, "blok": false})
	ding("was", "was", 20, 52, 5, {"lus": false, "y": 7, "d": 4})
	# --- het muurtje met de oude korf
	zet("stapelmuur", KORF.x, KORF.y + 31, {"p": {"lang": 48, "zaad": 3}})
	ding("korf", "oude_korf", KORF.x, KORF.y)
	_schaduw_en_blok("korf_vorm", KORF.x, KORF.y, {}, {})
	# --- de boom
	zet("den", 60, -22, {"p": {"zaad": 4, "maat": 0.8}})
	zet("loofboom", 92, 4, {"p": {"zaad": 3, "maat": 0.9}})
	zet("oude_boom", BOOM.x, BOOM.y, {"blok": [62, 17, 77, 31]})
	blok.append([67, 46, 72, 51])
	ding("schommel", "schommel", BOOM.x, BOOM.y + 15, 13, {"lus": false, "d": 6})
	ding("appel", "valappel", _vx(200, 226)[0], _vx(200, 226)[1], 8, {"als": "appel", "lus": false, "blok": false, "d": 22, "p": {"hoog": 57}})
	# --- het kraampje
	zet("kraam", 57, 105)
	ding("vat", "vat", 61, 86, 8, {"lus": false})
	# --- op de wei
	ding("bijenbord", "bijenbord", 99, 43)
	_schaduw_en_blok("bord_vorm", 99, 43, {}, {})
	ding("stronk", "platte_stronk", STRONK.x, STRONK.y)
	ding("mol", "mol", _vx(94, 318)[0], _vx(94, 318)[1], 8, {"lus": false})
	# --- wat vliegt. De zwerm hangt voor het bordje van de korf (bijen_korf) of zit op de bloemen op de stronk (bijen_stronk)
	var bij := pixel(KORF.x + 9, KORF.y, 17)
	var weg := pixel(STRONK.x, STRONK.y, 9) - bij
	ding("bijen", "zwerm", KORF.x + 9, KORF.y, 8, {"p": {"bij": "korf"}, "als": "bijen_korf", "y": 17, "d": STRONK.x + STRONK.y - KORF.x - KORF.y - 5, "ms": 130})
	for k in 8: beeldje("bijen_stronk#%d" % k, "zwerm", {"bij": "stronk", "naar": [weg.x, weg.y], "beeld": k})
	ding("bij1", "bijtje", HEUVEL.x + 10, HEUVEL.y - 5, 20, {"y": 34, "d": 30, "ms": 130, "p": {"n": 20, "baan": [[0, 0], [14, -8], [30, 2], [24, 14], [8, 10], [-10, 14], [-22, 4], [-14, -8]]}})
	ding("bij2", "bijtje", 116, 118, 24, {"y": 10, "d": 30, "ms": 130, "als": "bij_wei", "p": {"n": 24, "baan": [[0, 0], [0, -1], [12, -12], [30, -14], [44, -4], [44, -3], [34, -16], [16, -20], [2, -12]]}})
	ding("vlinder", "bijtje", _vx(232, 320)[0], _vx(232, 320)[1], 20, {"d": 30, "ms": 170, "als": "vlinder", "p": {"wie": "vlinder", "n": 20, "baan": [[0, 0], [1, 0], [0, 1], [-14, -16], [-30, -8], [-34, 6], [-33, 7], [-34, 6], [-20, -10]]}})
	# --- helemaal vooraan
	vooraan("wei_voor", -30, 366, {"breed": 84, "zaad": 2, "top": 0.2, "bloemen": [["roze", 42, 32, 6, 7.0], ["wit", 15, 56, 6, 12.0], ["blauw", 60, 23, 6, 8.0]]})
	vooraan("wei_voor", 186, 366, {"breed": 84, "zaad": 6, "top": 0.8, "bloemen": [["wit", 40, 26, -6, 10.0], ["blauw", 78, 25, 2, 8.0], ["rood", 66, 50, -5, 11.0]]})
	# --- 's avonds
	lichtje(24, 40, 14, 36)
	lichtje(66, 105, 10, 38)

## Een molentje op de verre heuvel, met stille wieken. (x, y) = de voet.
func _molen(x: int, y: int) -> void:
	var rijen := ["b...........b", ".b.........b.", ".wb.......bw.", "..wb.RRR.bw..", "...wbRRRbw...", "....wbkbw....", "....ddkcc....", "....wbkbw....", "...wbdccbw...", "..wbddcccbw..", ".wb.ddccc.bw.", ".b..ddccc..b.", "b..dddcccc..b", "...ddddccc...", "...dddkkcc...", "..ddddkkccc.."]
	var kl := {"b": Palet.HOUT[4], "w": Palet.WITHOUT[0], "R": Palet.DAKPAN[2], "k": Palet.HOUT[5], "c": Palet.PLEISTER[1], "d": Palet.PLEISTER[3]}
	for j in rijen.size():
		for i in rijen[j].length():
			if rijen[j][i] != ".": punt(x - 6 + i, y - rijen.size() + 1 + j, kl[rijen[j][i]].lerp(Color("#DDEBF2") if not avond else Color("#B493BC"), 0.15))
