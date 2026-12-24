# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De ruine op de kasteelberg, vroeg in de ochtend, boven de wolken. Rechts de kapotte toren: bovenin slaapt een klein draakje, zijn
## staart hangt naar buiten. Midden achter de stenen troon, links de trap naar nergens. De troonzaal heeft geen dak meer; daar is ruimte.
## Punten op de grond staan hier als pixels van het beeld: g(px, py).
##
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").

const O := Vector2i(135, 110)
const TOREN := Vector2(67, 28)
const TROON := Vector2(38, 48)
const TRAP := Vector2(36, 98)

## De voxel bij een pixel op de grond, op halven.
static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf((s + d)) / 2.0, roundf((s - d)) / 2.0]

static func rij(punten: Array) -> Array:
	return punten.map(func(q): return g(q[0], q[1]))

static func sta(px: float, py: float, kant: int) -> Array:
	return g(px, py) + [kant]

static func plekje(naam: String, px: float, py: float, achter := "", y := 0) -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": y, "achter": achter}

## Het kuiken klimt: per trede een sprongetje schuin omhoog, om en om met de linker en de rechter poot.
static func _klim(treden: int, ms: int) -> Array:
	var uit := []
	for i in treden:
		uit.append({"beeld": "kuiken#%d" % (1 + i % 2), "ms": 30})
		uit.append({"schuif": [0, -12], "ms": ms / 2})
		uit.append({"schuif": [8, -4], "ms": ms / 2})
	return uit

func gegevens() -> Dictionary:
	return {
		"naam": "Het oude kasteel", "gebied": "hoog", "geluid": "wind", "avond": true,
		"vloer": rij([[2, 268], [34, 262], [62, 246], [86, 234], [118, 230], [158, 208], [166, 218], [212, 242], [246, 226], [258, 214], [268, 222], [268, 292], [240, 304], [226, 326], [226, 350], [64, 350], [52, 324], [2, 306]]),
		"staan": {"gast2": [72, 58, 0], "speler": sta(96, 292, 0), "maatje": sta(142, 330, 3), "gast": sta(180, 284, 3)},
		"uitgangen": [
			{"id": "molen", "naar": "molen", "vlak": [104, 324, 70, 36], "loop": g(138, 344), "richting": "voor"},
			{"id": "sneeuwtop", "naar": "sneeuwtop", "vlak": [0, 254, 36, 52], "loop": g(18, 286), "richting": "links"},
			{"id": "sterrenwacht", "naar": "sterrenwacht", "vlak": [224, 204, 46, 54], "loop": g(256, 266), "richting": "rechts"}],
		"grapjes": [
			{"id": "draak", "ding": "draak", "geluid": "gaap", "zin": "Boe! Ik ben een draak.",
				"doet": [{"beeld": "draak_op#0", "ms": 700}, {"beeld": "draak_op#1", "ms": 500}, {"geluid": "snuif"}, {"beeld": "draak_op#2", "ms": 700}, {"schud": 2}, {"geluid": "plop"}, {"beeld": "draak_op#3", "ms": 200}, {"deeltjes": "blad"}, {"beeld": "draak_op#3", "ms": 1200}, {"beeld": "draak_op#1", "ms": 300}, {"beeld": "draak_op#0", "ms": 400}, {"beeld": "draak#0", "ms": 100}],
				"derde_zin": "Zo, mijn brood is warm!",
				"derde": [{"beeld": "draak_op#1", "ms": 300}, {"geluid": "snuif"}, {"beeld": "draak_op#2", "ms": 800}, {"schud": 3}, {"geluid": "stoom"}, {"beeld": "draak_op#4", "ms": 900}, {"schud": 1}, {"geluid": "tring"}, {"beeld": "draak_op#5", "ms": 300}, {"deeltjes": "kruimel"}, {"beeld": "draak_op#5", "ms": 1200}, {"geluid": "hap"}, {"beeld": "draak_op#0", "ms": 400}, {"beeld": "draak#0", "ms": 100}]},
			{"id": "vlag", "ding": "vlag", "geluid": "windvlaag", "zin": "Oei! Dat is mijn vlag niet.",
				"doet": [{"beeld": "vlag#1", "ms": 70}, {"beeld": "vlag#3", "ms": 70}, {"beeld": "vlag#5", "ms": 70}, {"beeld": "vlag#6", "ms": 160}, {"schud": 2}, {"beeld": "vlag#6", "ms": 160}, {"geluid": "vlag"}, {"beeld": "vlag#7", "ms": 200}, {"beeld": "vlag#8", "ms": 200}, {"beeld": "vlag#9", "ms": 200}, {"beeld": "vlag#7", "ms": 200}, {"beeld": "vlag#8", "ms": 200}, {"beeld": "vlag#9", "ms": 200}, {"beeld": "vlag#7", "ms": 200}, {"geluid": "zwiep"}, {"beeld": "vlag#6", "ms": 200}, {"beeld": "vlag#0", "ms": 100}]},
			{"id": "troon", "ding": "troon", "geluid": "steen", "zin": "Ga maar zitten. Ik bijt niet!",
				"doet": [{"schud": 1}, {"deeltjes": "stof"}, {"beeld": "troon#1", "ms": 500}, {"beeld": "troon#2", "ms": 500}, {"beeld": "troon#3", "ms": 500}, {"beeld": "troon#1", "ms": 250}, {"beeld": "troon#4", "ms": 1100}, {"beeld": "troon#0", "ms": 100}],
				"derde_zin": "Kijk eens, zo lang is mijn tong!",
				"derde": [{"beeld": "troon#1", "ms": 300}, {"beeld": "troon#4", "ms": 400}, {"geluid": "slurp"}, {"beeld": "troon#5", "ms": 200}, {"schud": 2}, {"beeld": "troon#5", "ms": 1200}, {"geluid": "boer"}, {"beeld": "troon#4", "ms": 700}, {"beeld": "troon#0", "ms": 100}]},
			{"id": "trap", "ding": "kuiken", "vlak": [0, 126, 52, 112], "geluid": "tjilp", "zin": "Waar gaat deze trap heen?",
				"doet": _klim(4, 280) + [{"beeld": "kuiken#3", "ms": 700}, {"beeld": "kuiken#4", "ms": 500}, {"geluid": "schuiffluit_neer"}, {"beeld": "kuiken#5", "ms": 50}, {"schuif": [-32, 64], "ms": 480}, {"deeltjes": "stof"}, {"hop": 5}, {"beeld": "kuiken#0", "ms": 100}],
				"derde_zin": "Kijk, ik kan al vliegen!",
				"derde": _klim(4, 220) + [{"beeld": "kuiken#3", "ms": 400}, {"geluid": "plop"}, {"beeld": "kuiken_paraplu#0", "ms": 300}, {"hop": 8}, {"schuif": [14, 12], "ms": 420}, {"beeld": "kuiken_paraplu#1", "ms": 40}, {"schuif": [6, 30], "ms": 520}, {"beeld": "kuiken_paraplu#0", "ms": 40}, {"schuif": [14, 28], "ms": 520}, {"beeld": "kuiken_paraplu#1", "ms": 40}, {"schuif": [4, 32], "ms": 520}, {"beeld": "kuiken_paraplu#0", "ms": 40}, {"schuif": [13, 30], "ms": 520}, {"geluid": "gelukt"}, {"deeltjes": "ster"}, {"wacht": 900}, {"weg": true}]},
			{"id": "harnas", "ding": "harnas", "geluid": "rinkel", "zin": "Kwaak! Ik ben een ridder.",
				"doet": [{"schud": 2}, {"beeld": "harnas#1", "ms": 350}, {"geluid": "piep"}, {"beeld": "harnas#2", "ms": 700}, {"geluid": "kwaak"}, {"beeld": "harnas#3", "ms": 500}, {"beeld": "harnas#2", "ms": 600}, {"geluid": "bonk"}, {"beeld": "harnas#0", "ms": 100}],
				"derde_zin": "Oeps! Mijn hoed zit scheef.",
				"derde": [{"schud": 3}, {"geluid": "boing"}, {"beeld": "harnas#4", "ms": 220}, {"beeld": "harnas#5", "ms": 900}, {"geluid": "kwaak"}, {"beeld": "harnas#4", "ms": 160}, {"geluid": "bonk"}, {"beeld": "harnas#6", "ms": 1200}, {"schud": 3}, {"geluid": "rinkel"}, {"beeld": "harnas#0", "ms": 100}]},
			{"id": "spin", "ding": "spin", "vlak": [52, 172, 42, 50], "geluid": "noot", "zin": "Luister! Ik speel op mijn harp.",
				"doet": [{"beeld": "spin#1", "ms": 200}, {"deeltjes": "noot"}, {"geluid": "noot"}, {"beeld": "spin#2", "ms": 200}, {"geluid": "noot"}, {"beeld": "spin#1", "ms": 160}, {"geluid": "noot"}, {"beeld": "spin#2", "ms": 260}, {"geluid": "tring"}, {"beeld": "spin#0", "ms": 300}, {"beeld": "spin#3", "ms": 1000}, {"beeld": "spin#0", "ms": 100}]},
			{"id": "deur", "ding": "deur", "geluid": "klop", "zin": "Nog een deur? En nog een!",
				"doet": [{"schud": 1}, {"geluid": "deur"}, {"beeld": "deur#1", "ms": 800}, {"geluid": "deur"}, {"beeld": "deur#2", "ms": 800}, {"geluid": "deur"}, {"beeld": "deur#3", "ms": 500}, {"geluid": "piepmuis"}, {"beeld": "deur#3", "ms": 900}, {"geluid": "deur_dicht"}, {"beeld": "deur#2", "ms": 160}, {"geluid": "deur_dicht"}, {"beeld": "deur#1", "ms": 160}, {"geluid": "bonk"}, {"beeld": "deur#0", "ms": 100}, {"deeltjes": "stof"}]}],
		"verstop": [
			plekje("onder_de_boog", 74, 230),
			plekje("naast_de_troon", 100, 224),
			plekje("bij_de_torendeur", 162, 232),
			plekje("bij_het_harnas", 210, 322),
			plekje("bij_het_bord", 54, 292),
			plekje("bij_de_zuil", 78, 326)],
	}

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: de toppen steken uit een zee van wolken
	lucht("ochtend", 150, {"zon": Vector2i(112, 44), "maan": Vector2i(112, 44)})
	verte("wolken/sluier", 58, 40, {"zaad": 5, "schuif": 40})
	verte("eigen/sneeuwberg", 152, 106, {"nevel": 0.22, "nevelkleur": Color("#F2DCE4") if not avond else Color("#B493BC")})
	verte("eigen/sterrenberg", 152, 66, {"nevel": 0.10, "nevelkleur": Color("#F2DCE4") if not avond else Color("#B493BC")})
	verte("eigen/wolkenzee", 226, 98, {"zaad": 4})
	# --- de grond: de berg houdt op achter de muren
	grond("gras/wei", 128)
	_rand_van_de_berg()
	vlak(veelhoek(rij([[70, 220], [122, 180], [180, 190], [262, 226], [246, 300], [216, 330], [150, 346], [88, 334], [48, 310], [30, 268]])).ruw(3.5), "eigen/zaal", {"rafel": 0.5})
	var t := TROON
	vlak(vak(t.x + 12, t.y - 5.5, t.x + 25, t.y + 5.5).ruw(1.6, 4.0), "eigen/loper", {"zaad": int(t.y), "rafel": 0.4})
	pad(rij([[-20, 300], [20, 286], [50, 280]]), 11)
	pad(rij([[222, 272], [248, 256], [262, 226], [300, 190]]), 10)
	pad(rij([[137, 344], [140, 390]]), 15, "aarde/pad", {"rafel": 0.5, "ruw": 2.0})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 120, {"op": ["gras"]})
	strooi(["hei", "hei_klein", "hei_licht"], overal(), 34, {"op": ["gras"], "groep": 3})
	strooi(["gruis", "brok"], overal(), 12, {"op": ["eigen"]})
	# --- de muren om de zaal
	zet("ringmuur", 6, 28, {"p": {"lang": 30, "zaad": 3, "hoog": 9}})
	zet("ringmuur", 10, 25, {"p": {"lang": 45, "zaad": 8, "hoog": 8, "kant": 1}})
	# --- de grote dingen
	zet("toren", TOREN.x, TOREN.y, {"los": false})
	zet("torenlamp", TOREN.x + 11, TOREN.y + 14, {"y": 14, "blok": false, "schaduw": false, "d": 4, "los": false})
	zet("podium", t.x, t.y, {"los": false})
	ding("troon", "troon", t.x, t.y, 6, {"y": 6, "lus": false, "d": 6})
	zet("trap_nergens", TRAP.x, TRAP.y, {"d": -12})
	# --- wie hier woont
	ding("draak", "draak", TOREN.x, TOREN.y, 4, {"y": 32, "ms": 420, "d": 14, "blok": false, "schaduw": false})
	for k in 6: beeldje("draak_op#%d" % k, "draak_op", {"beeld": k})
	ding("vlag", "vlag", TOREN.x - 11, TOREN.y - 11, 6, {"y": 71, "ms": 150, "blok": false, "schaduw": false})
	for k in [6, 7, 8, 9]: beeldje("vlag#%d" % k, "vlag", {"beeld": k})
	ding("rook", "rook", TOREN.x + 14, TOREN.y - 1, 8, {"y": 38, "ms": 300, "d": 10})
	var q := g(236, 338)
	ding("harnas", "harnas", q[0], q[1], 7, {"p": {"draai": 3}, "lus": false})
	ding("deur", "torendeur", TOREN.x, TOREN.y + 13, 4, {"als": "deur", "lus": false, "blok": false, "schaduw": false})
	ding("web", "web", TRAP.x + 6, TRAP.y - 21, 1, {"blok": false, "d": 4})
	ding("spin", "spin", TRAP.x + 6, TRAP.y - 21, 4, {"y": 14, "lus": false, "d": 5})
	ding("kuiken", "kuiken", TRAP.x, TRAP.y - 8, 6, {"y": 18, "lus": false, "d": 8, "blok": false, "schaduw": false})
	for k in 2: beeldje("kuiken_paraplu#%d" % k, "kuiken_paraplu", {"beeld": k})
	# --- borden en brokken langs de rand
	q = g(26, 298)
	zet("pijlbord", q[0], q[1], {"p": {"icoon": "sneeuw"}})
	q = g(246, 252)
	zet("pijlbord", q[0], q[1], {"p": {"icoon": "ster", "om": true}})
	q = g(20, 336)
	zet("zuil_om", q[0], q[1])
	for l in [[78, 354, 7, 0.9]]:
		q = g(l[0], l[1])
		zet("hei", q[0], q[1], {"p": {"zaad": l[2], "maat": l[3]}, "blok": false})
	# --- wat zachtjes beweegt
	q = g(48, 34)
	ding("kauwen", "kauwen", q[0], q[1], 12, {"ver": true, "ms": 170})
	q = g(30, 176)
	ding("wolkje_links", "wolkje", q[0], q[1], 8, {"als": "wolkje_links", "p": {"zaad": 3, "breed": 50}, "ver": true, "ms": 700})
	# --- helemaal vooraan
	vooraan("gras_voor", 214, 374, {"zaad": 6, "breed": 24, "bloem": Palet.LILA[2]})
	# --- 's avonds
	lichtje(TOREN.x + 4, TOREN.y + 4, 44, 52)
	lichtje(TOREN.x + 11, TOREN.y + 16, 18, 50)
	for l in [[74, 204, 50], [30, 262, 38]]:                         # er brandt iets in de poort: dan zie je waar de trap ophoudt en het bord begint
		q = g(l[0], l[1])
		lichtje(q[0], q[1], 0, l[2])

## Achter de muren gaat het steil naar beneden: daar is geen grond meer.
func _rand_van_de_berg() -> void:
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var r := (Ruis.wolk(x + 300.0, z + 300.0, 9.0, 3) - 0.5) * 7.0
			if x < 2.0 + r or (z < 21.0 + r and x < 66) or (x >= 66 and z < 2.0 + r): _mt[(x - _x0) * _nz + z - _z0] = -1
