# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Onder in de put: je bent in de grote emmer gezakt en kijkt omhoog. Hoog boven je een cirkel daglicht met het dakje, de katrol en het kopje van Oma Dons op de rand;
## dezelfde cirkel ligt als een maan in het water. Links op kniehoogte een rond gaatje waar een grijze draad in verdwijnt, rechts op een richel de inktvis met zijn post.
## Het is hier altijd even licht: er is geen avondplaat en dieren houden hun volle kleur. Vanaf `rijm_goed` komen er losse lagen bij: het water staat een steen hoger,
## er vallen druppels, en de cirkel is avondblauw met een ster (tot `dag_klaar`). Punten op de grond staan hier als pixels van het beeld.
const Schacht := preload("res://plekken/putbodem/schacht.gd")
const Mod := preload("res://plekken/putbodem/modellen.gd")

const NUL := Vector2i(135, 96)
const EMMER := [138, 262]             ## het midden van de bodem van de emmer
const SPELER := [90, 312]
const MAATJE := [36, 298]
const GAATJE := [36, 214]
const VIS := [229, 243]               ## de inktvis op zijn richel
const KIKKER := [194, 300]
const MAAN := [148, 324]              ## de cirkel in het water
const MUNT := [40, 330]

const NAT := "rijm_goed"
const DROOG := ["niet", "rijm_goed"]
const AVOND := ["en", "rijm_goed", ["niet", "dag_klaar"]]

func _xz(px: float, py: float) -> Array:
	return [roundi((py - NUL.y + (px - NUL.x) / 2.0) / 2.0), roundi((py - NUL.y - (px - NUL.x) / 2.0) / 2.0)]
func _sta(q: Array, kijkt := -1) -> Array: return _xz(q[0], q[1]) + ([kijkt] if kijkt >= 0 else [])
func _leg(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _xz(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	var zit := _xz(EMMER[0] + 18, EMMER[1] + 9)
	return {
		"naam": "Onder in de put", "gebied": "diep", "binnen": true, "geluid": "grot", "galm": true, "avond": false, "vloer_op_water": true, "eigen_zit": ["op_emmer"],
		"vloer": [[14, 266], [46, 256], [82, 262], [100, 284], [176, 284], [188, 272], [252, 278], [250, 306], [214, 340], [150, 350], [70, 342], [26, 312]].map(func(q): return _xz(q[0], q[1])),
		"staan": {"speler": _sta(SPELER, 0), "maatje": _sta(MAATJE, 0), "op_emmer": zit + [3, Mod.RAND_Y + 1, 34], "bij_gaatje": _sta([58, 268], 3)},
		"uitgangen": [{"id": "emmer", "naar": "markt_papier", "vlak": [106, 72, 64, 204], "loop": _sta([112, 290]), "richting": "achter"}],
		"grapjes": [
			{"id": "rand", "ding": "rand", "geluid": "gak", "zin": "Joehoe, kuiken! Ik zie je. Jij bent heel klein.",
				"doet": [{"beeld": "rand#2", "ms": 220}, {"beeld": "rand#3", "ms": 220}, {"beeld": "rand#2", "ms": 220}, {"beeld": "rand#3", "ms": 220}, {"beeld": "rand#2", "ms": 220}, {"beeld": "rand#3", "ms": 600}, {"beeld": "rand#0", "ms": 100}],
				"derde_zin": "Ik houd het touw vast. Met één vleugel.",
				"derde": [{"beeld": "rand#4", "ms": 500}, {"geluid": "touw"}, {"beeld": "rand#5", "ms": 300}, {"beeld": "rand#4", "ms": 260}, {"beeld": "rand#5", "ms": 1200}, {"beeld": "rand#0", "ms": 100}]},
			{"id": "inktvis", "ding": "inktvis", "geluid": "papier", "zin": "Post! Acht brieven tegelijk. Ik lees met elke arm een andere.",
				"doet": [{"beeld": "inktvis#2", "ms": 700}, {"geluid": "papier"}, {"beeld": "inktvis#3", "ms": 900}, {"beeld": "inktvis#0", "ms": 100}],
				"derde_zin": "Dit is de zee. Hij is vandaag wat smal.",
				"derde": [{"beeld": "inktvis#2", "ms": 400}, {"beeld": "inktvis#4", "ms": 900}, {"geluid": "plonsje"}, {"beeld": "inktvis#5", "ms": 900}, {"beeld": "inktvis#0", "ms": 100}]},
			{"id": "water", "ding": "water", "geluid": "plons", "zin": "Plons! Niet diep. Wel nat.",
				"doet": [{"beeld": "water#4", "ms": 150}, {"beeld": "water#5", "ms": 160}, {"beeld": "water#6", "ms": 180}, {"beeld": "water#7", "ms": 260}, {"beeld": "water#0", "ms": 100}],
				"derde_zin": "Dag! Ik ben jou. Ik was even laat.",
				"derde": [{"beeld": "water#1", "ms": 500}, {"geluid": "tover"}, {"beeld": "water#8", "ms": 320}, {"beeld": "water#9", "ms": 260}, {"beeld": "water#8", "ms": 260}, {"beeld": "water#9", "ms": 260}, {"beeld": "water#8", "ms": 260}, {"beeld": "water#9", "ms": 700}, {"beeld": "water#0", "ms": 100}]},
			{"id": "varens", "ding": "varens", "geluid": "ritsel", "zin": "Wij groeien in het donker. Dat zijn wij gewend.",
				"doet": [{"beeld": "varens#4", "ms": 240}, {"beeld": "varens#5", "ms": 240}, {"beeld": "varens#4", "ms": 240}, {"beeld": "varens#5", "ms": 240}, {"beeld": "varens#0", "ms": 100}],
				"derde_zin": "Klik. Zo. Nu kun je lezen.",
				"derde": [{"beeld": "varens#6", "ms": 700}, {"geluid": "klik"}, {"beeld": "varens#7", "ms": 900}, {"geluid": "ster"}, {"beeld": "varens#8", "ms": 1400}, {"beeld": "varens#0", "ms": 100}]},
			{"id": "muntje", "ding": "muntje", "geluid": "munt", "zin": "Iemand deed een wens. Ik weet welke. Ik zeg niets.",
				"doet": [{"beeld": "muntje#1", "ms": 260}, {"beeld": "muntje#3", "ms": 110}, {"beeld": "muntje#4", "ms": 110}, {"beeld": "muntje#5", "ms": 110}, {"beeld": "muntje#2", "ms": 600}, {"beeld": "muntje#0", "ms": 100}],
				"derde_zin": "Goed dan. Het was een koek.",
				"derde": [{"beeld": "muntje#1", "ms": 300}, {"geluid": "tover"}, {"beeld": "muntje#6", "ms": 1900}, {"beeld": "muntje#0", "ms": 100}]}],
		"verstop": [
			_leg("achter_emmer", 100, 246), _leg("bij_gaatje", 30, 266), _leg("op_de_richel", 252, 252), _leg("bij_varens", 186, 262), _leg("in_het_water", 112, 336), _leg("bij_muntje", 66, 334)],
	}

func bouw() -> void:
	maat(270, 360, NUL)
	Schacht.schilder(self)
	grond("eigen/bodem", 205)
	_elke(overal(), 0.0, func(i: int, _a: float, x: int, z: int) -> void:
		var p := pixel(x, z)
		if p.y < Schacht.voet(p.x) + 1.0: _mt[i] = -1)
	var zwak: WeakRef = weakref(self)
	na_grond(func() -> void:
		Schacht.naad(zwak.get_ref())
		Schacht.bundel(zwak.get_ref()))
	# --- boven: het dakje in de cirkel; na de regen een blauwe hemel met een ster
	_plat("dakje", "dakje", 0, 0)
	_plat("hemel_avond", "hemel_avond", 0, 0, 2, {"ms": 900})
	_als("hemel_avond", AVOND)
	_plat("rand", "dons", 163, 92, 6, {"als": "rand", "lus": false})
	_lus("rand", [0, 0, 0, 0, 1, 0, 0, 0, 2, 3, 2, 3], 330)
	_als("rand", DROOG)
	# --- aan de wand
	op_wand("varen_los", 14, 158, {"maat": 0.62})
	op_wand("varen_los", 176, 206, {"maat": 0.50})
	op_wand("varen_los", 262, 88, {"maat": 0.60})
	_plat("varens", "varens", 222, 150, 9, {"lus": false})
	_lus("varens", [0, 3, 1, 3, 2, 3], 620)
	# --- het water: eerst hoger, dan alles wat erin ligt
	_plat("water_hoog", "water_hoog", 0, 0, 2, {"ms": 900})
	_als("water_hoog", NAT)
	_plat("water", "spiegel", MAAN[0], MAAN[1], 10, {"als": "water", "lus": false})
	_lus("water", [0, 1, 2, 3], 360)
	_plat("water_avond", "spiegel", MAAN[0], MAAN[1], 4, {"ms": 360, "p": {"avond": true}, "als": "water_avond"})
	_als("water_avond", AVOND)
	_plat("muntje", "muntje", MUNT[0], MUNT[1], 7, {"lus": false})
	_lus("muntje", [0, 0, 0, 0, 0, 1, 2], 260)
	_plat("draad", "draad", GAATJE[0], GAATJE[1], 3, {"lus": false})
	_plat("gaatje", "gaatje", GAATJE[0], GAATJE[1], 4, {"lus": false})
	_plat("straaltje", "straaltje", GAATJE[0], GAATJE[1] + 9, 3, {"ms": 130, "p": {"hoog": 14}})
	_als("straaltje", NAT)
	# --- de emmer aan zijn touw
	var e := _xz(EMMER[0], EMMER[1])
	ding("emmer", "emmer", e[0], e[1], 1, {"schaduw": false, "blok": false})
	blok.append([e[0] - 14, e[1] - 14, e[0] + 15, e[1] + 15])
	_los("touw", "touw", EMMER[0], EMMER[1], 1, {"d": -1, "y": Mod.RAND_Y + 18, "p": {"hoog": 130}})
	_los("nat_emmer", "nat", EMMER[0], EMMER[1] + 1, 2, {"d": 30, "ms": 700, "p": {"rx": 33.0, "ry": 17.0, "hap": 0.30}})
	_als("nat_emmer", DROOG)
	_los("nat_emmer_hoog", "nat", EMMER[0], EMMER[1] - 3, 2, {"d": 30, "ms": 700, "p": {"rx": 36.0, "ry": 22.0, "hap": 0.72, "dek": 0.74, "kleur": Color("#5FA3B8")}, "als": "nat_emmer_hoog"})
	_als("nat_emmer_hoog", NAT)
	# --- rechts: de richel met de inktvis, en een kikker in het water
	_los("richel", "richel", 184, 261, 1, {"d": -40})
	_los("nat_richel", "nat_richel", 184, 261, 2, {"d": -39, "ms": 800})
	_als("nat_richel", NAT)
	blok.append(_xz(228, 246) + _xz(228, 262))
	_los("inktvis", "inktvis", VIS[0], VIS[1], 6, {"d": -20, "lus": false})
	_lus("inktvis", [0, 0, 1, 1], 420)
	for w in ["boem", "hik"]:
		_los(w, "kikker", KIKKER[0], KIKKER[1], 2, {"ms": 900, "p": {"wie": w}, "als": w})
	_als("boem", ["en", ["lot", "water", "put"], ["niet", "boem_mee"]])
	_als("hik", ["en", ["lot", "water_hik", "over"], ["lot", "water", "ton"], ["niet", "hik_mee"]])
	blok.append(_xz(KIKKER[0], KIKKER[1] - 12) + _xz(KIKKER[0], KIKKER[1] + 12))           # niemand gaat voor de kikker staan
	# --- water om je poten
	_los("nat_speler", "nat", SPELER[0], SPELER[1] - 1, 2, {"d": 14, "ms": 800, "p": {"rx": 28.0, "ry": 10.0, "dek": 0.45}, "als": "nat_speler"})
	_als("nat_speler", DROOG)
	_los("nat_speler_hoog", "nat", SPELER[0], SPELER[1] - 2, 2, {"d": 14, "ms": 800, "p": {"rx": 31.0, "ry": 13.0, "dek": 0.49, "kleur": Color("#6FB2C2")}, "als": "nat_speler_hoog"})
	_als("nat_speler_hoog", NAT)
	_los("nat_maatje", "nat", MAATJE[0], MAATJE[1] - 1, 2, {"d": 14, "ms": 900, "p": {"rx": 18.0, "ry": 7.0, "dek": 0.45}, "als": "nat_maatje"})
	_als("nat_maatje", DROOG)
	_los("nat_maatje_hoog", "nat", MAATJE[0], MAATJE[1] - 2, 2, {"d": 14, "ms": 900, "p": {"rx": 21.0, "ry": 9.0, "dek": 0.49, "kleur": Color("#6FB2C2")}, "als": "nat_maatje_hoog"})
	_als("nat_maatje_hoog", NAT)
	# --- wat zachtjes beweegt: stofjes in het licht, een druppel; na de regen een heleboel
	_los("stofjes", "stofjes", 136, 170, 6, {"d": 90, "ms": 420})
	_als("stofjes", DROOG)
	_los("druppel", "druppel", 181, 286, 12, {"ms": 190, "p": {"hoog": 190}, "als": "druppel"})
	for k in 12: beeldje("regen#%d" % k, "druppel", {"beeld": k, "hoog": 210})
	var nr := 0
	for q in [[112, 286], [178, 272], [206, 332], [60, 286], [120, 340], [172, 346], [262, 312], [92, 262], [28, 300]]:
		nr += 1
		_los("regen_%d" % nr, "leeg", q[0], q[1])
		for d in dingen: if d.id == "regen_%d" % nr: d.merge({"plaat": "regen#9", "beeld": range(12).map(func(k): return "regen#%d" % ((k + nr * 5) % 12)), "lus": true, "ms": 62 + nr % 4 * 9}, true)
		_als("regen_%d" % nr, NAT)
	vooraan("rand_voor", 0, 360, {"kant": 0})
	vooraan("rand_voor", 270, 360, {"kant": 1})
	vooraan("varen_los", 256, 344, {"maat": 0.62, "diep": false})
	vooraan("varen_los", 8, 352, {"maat": 0.46, "diep": false})

func _als(id_: String, wat) -> void:
	for d in dingen: if d.id == id_: d["als"] = wat

## Een volgorde voor een ding dat ook beeldjes voor een grapje heeft.
func _lus(id_: String, volg: Array, ms: int) -> void:
	for d in dingen: if d.id == id_: d.merge({"beeld": volg.map(func(k): return "%s#%d" % [str(d.plaat).get_slice("#", 0), k]), "lus": true, "ms": ms}, true)

## Iets plats aan de wand of op het water, op een pixel van het beeld.
func _plat(ding_id: String, naam: String, px: int, py: int, n := 1, opties := {}) -> void:
	var v := voxel(px, py)
	ding(ding_id, naam, v.x, v.y, n, {"ver": true}.merged(opties, true))
func _los(ding_id: String, naam: String, px: int, py: int, n := 1, opties := {}) -> void:
	var v := voxel(px, py)
	ding(ding_id, naam, v.x, v.y, n, {"schaduw": false, "blok": false}.merged(opties, true))
func op_wand(naam: String, px: int, py: int, p := {}) -> void:
	var v := voxel(px, py)
	zet(naam, v.x, v.y, {"ver": true, "p": p})
