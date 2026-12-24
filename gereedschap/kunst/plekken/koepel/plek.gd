# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Binnen in de koepel van de sterrenwacht (aflevering 4): rond, van hout en koper. De grote blauwe kijker vult de halve plaat. Eerst hangt hij naar de vloer en mist hij een wiel, een
## touw en een glas; is hij heel, dan wijst hij door de spleet in het dak. Het is hier altijd lamplicht; alleen in de spleet zie je of het nacht is.
##
## Voor het verhaal: `kijker` (kijker_scheef, kijker_vol = scheef met alles erin, kijker_draait#0..2, kijker_goed, kijker_glimt), `kijkerwiel`, `kijkertouw`, `kijkerglas` (leeg4 of hun eigen
## naam, voor de scheve kijker), `spleet` (spleet_nacht#0..2, spleet_warm#0..2, spleet_dag), `kijkrond` en `kijkrand` (atlas kijkrond; dicht tot het verhaal ze opent).
const Schil := preload("res://plekken/koepel/schil.gd")
const O := Vector2i(135, 96)
const VOET := [136, 214]
const ROND := [123, 61]            ## het midden van het ronde beeld

static func _q(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func _verstop(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _q(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func _b(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De koepel", "gebied": "hoog", "binnen": true, "geluid": "klok",
		"vloer": [[14, 204], [60, 198], [92, 214], [110, 236], [160, 240], [196, 224], [226, 214], [262, 226], [266, 296], [236, 312], [190, 326], [135, 332], [80, 326], [34, 308], [8, 288], [8, 220]].map(func(q): return _q(q[0], q[1])),
		"staan": {"speler": _q(150, 318) + [0], "maatje": _q(98, 306) + [0], "gast": _q(232, 290) + [3], "gast2": _q(36, 213) + [0]},
		"uitgangen": [{"id": "deur", "naar": "sterrenwacht", "vlak": [8, 118, 36, 70], "loop": _q(40, 214), "richting": "deur"}],
		"grapjes": [
			{"id": "stoel", "ding": "stoel", "geluid": "knars", "zin": "Ga zitten. Ik draai. Hou je vast!",
				"doet": _b("stoel", [[1, 160], [0, 160], [7, 160], [0, 500]]),
				"derde_zin": "Wie! Nu is de lucht duizelig. Ik niet.",
				"derde": [{"geluid": "zoef"}] + _b("stoel", [[1, 110], [2, 90], [3, 80], [4, 80], [5, 80], [6, 80], [7, 80], [0, 80], [1, 80], [2, 80], [3, 80], [4, 90], [5, 100], [6, 120], [7, 150], [0, 180], [8, 500], [0, 200], [8, 400], [0, 100]])},
			{"id": "katrol", "ding": "katrol", "geluid": "piep", "zin": "Piep. Wij tillen de lucht op. Elke nacht.",
				"doet": _b("katrol", [[1, 220], [2, 220], [1, 220], [2, 220], [0, 400]]),
				"derde_zin": "Hijs! O nee. Zonder touw til ik niets.",
				"derde": [{"geluid": "touw"}] + _b("katrol", [[2, 200], [3, 700]]) + [{"geluid": "plof"}] + _b("katrol", [[4, 900], [1, 200], [0, 100]])},
			{"id": "spook", "ding": "spook", "vlak": [44, 132, 44, 62], "geluid": "hee", "zin": "Boe! Ik ben een spook, dus ik mag 's nachts opblijven.",
				"doet": _b("spook", [[1, 220], [2, 260], [3, 260], [2, 260], [3, 900], [1, 160], [0, 100]]),
				"derde": [{"geluid": "gaap"}] + _b("spook", [[4, 1500], [1, 180], [2, 600], [0, 100]])},
			{"id": "beker", "ding": "beker", "geluid": "tinkel", "zin": "Ik sta al drie nachten koud te worden. Blaas eens.",
				"doet": _b("beker", [[1, 110], [2, 110], [1, 110], [2, 110], [1, 110], [2, 110], [0, 500]]),
				"derde_zin": "Dank je. Nu ben ik lauw. Dat is al wat.",
				"derde": [{"geluid": "stoom"}] + _b("beker", [[3, 300], [4, 300], [5, 300], [3, 300], [4, 300], [5, 900], [0, 100]])},
			{"id": "telraam", "ding": "telraam", "geluid": "tik", "zin": "Elf kralen. Bij elf valt hij in slaap.",
				"doet": _b("telraam", [[1, 260], [2, 260], [1, 260], [0, 400]]),
				"derde_zin": "Tik. Twaalf! Die haalde hij nog nooit.",
				"derde": _b("telraam", [[3, 500]]) + [{"geluid": "tik"}] + _b("telraam", [[4, 2000], [0, 100]])},
			{"id": "boeken", "ding": "boeken", "geluid": "papier", "zin": "Wij zijn een trap van boeken. Lees ons later maar.",
				"doet": _b("boeken", [[1, 400], [2, 1100], [1, 300], [0, 100]]),
				"derde_zin": "Au. Niet op mijn rug staan. Daar staat het eind.",
				"derde": [{"geluid": "oei"}] + _b("boeken", [[3, 260], [4, 260], [3, 260], [4, 1200], [0, 100]])},
			{"id": "spleet", "ding": "ster", "vlak": [164, 14, 78, 58], "geluid": "ster", "zin": "Ik ben een kier in het dak. De lucht past er net door.",
				"doet": _b("ster", [[1, 260], [0, 200], [1, 260], [2, 260], [1, 200], [0, 300]]),
				"derde_zin": "Dag! Ik ben een ster. Mag ik ook kijken?",
				"derde": _b("ster", [[1, 260], [2, 260]]) + [{"geluid": "giechel"}] + _b("ster", [[3, 1000], [4, 260], [3, 900], [2, 220], [1, 220], [0, 100]])}],
		"verstop": [_verstop("achter_stoel", 62, 258), _verstop("bij_boeken", 104, 240), _verstop("bij_telraam", 206, 194), _verstop("onder_kijker", 178, 236), _verstop("bij_spook", 50, 207), _verstop("bij_deur", 20, 210)],
	}

func bouw() -> void:
	maat(270, 360, O)
	lucht("nacht", 200)
	grond("planken", 160)
	na_grond(_teken_schil)
	# --- tegen de wand
	_ver("spleet", "spleet", 195, 70, 3, {"als": "spleet_nacht", "ms": 620})
	_reeks("spleet_warm", "spleet", 3, {"licht": "warm"}, "fonkel")
	beeldje("spleet_dag", "spleet", {"licht": "dag"})
	for k in 3: platen["spleet_nacht#%d" % k] = _plaat("spleet", {"fonkel": k})
	_ver("ster", "ster", 197, 52, 5, {"lus": false})
	_ver("lampjes", "lampjes", 135, 96, 4, {"ms": 520})
	_ver("klokje", "klokje", 200, 146, 4, {"ms": 420})
	_ver("katrol", "katrol", 36, 62, 5, {"lus": false})
	# --- de kijker op zijn voet
	var v := _q(VOET[0], VOET[1])
	zet("voet", v[0], v[1], {"los": false, "spiegel": false})
	_schaduw_en_blok("voetvorm", v[0], v[1], {}, {})
	var op := {"d": 18, "blok": false, "schaduw": false}
	ding("kijker", "kijker", v[0], v[1], 1, op.merged({"als": "kijker_scheef", "p": {"stand": 0}}))
	dingen[-1]["loop"] = _q(166, 298)                         # op de vrije vloer, niet in de stapel boeken
	platen["kijker_scheef"] = platen["kijker_scheef#0"]
	beeldje("kijker_vol", "kijker", {"stand": 0, "heel": true})
	for k in 3: beeldje("kijker_draait#%d" % k, "kijker", {"stand": k + 1, "heel": true})
	beeldje("kijker_goed", "kijker", {"stand": 4, "heel": true})
	beeldje("kijker_glimt", "kijker", {"stand": 4, "heel": true, "glim": true})
	platen["leeg4"] = _plaat("leeg", {})
	for q: String in ["wiel", "touw", "glas"]:
		ding("kijker" + q, "leeg", v[0], v[1], 1, op.merged({"als": "leeg4", "d": 19}, true))
		beeldje("kijker" + q, "kijker", {"stand": 0, "deel": q})
	var w := _q(168, 222)
	ding("zwengel", "zwengel", w[0], w[1], 6, {"lus": false, "y": 6, "d": 24, "blok": false, "schaduw": false})
	w = _q(138, 215)
	ding("kaartje", "kaartje", w[0], w[1], 1, {"d": 60, "blok": false, "schaduw": false})
	# --- wat eromheen staat
	_neer("spook", "spook", 58, 190, 5, "spookvorm")
	_neer("boeken", "boekentrap", 92, 232, 5)
	_neer("stoel", "stoel", 36, 282, 9, "stoelvorm")
	_neer("telraam", "telraam", 238, 192, 5)
	w = _q(238, 193)
	blok.append([w[0] - 12, w[1] - 4, w[0] + 12, w[1] + 4])
	w = _q(249, 244)
	zet("tafeltje", w[0], w[1], {"spiegel": false})
	ding("beker", "beker", w[0], w[1], 6, {"lus": false, "y": 13, "d": 4, "blok": false, "schaduw": false})
	# --- het ronde beeld en zijn rand: leeg tot het verhaal ze opent
	w = _q(ROND[0], ROND[1])
	for n: Array in [["kijkrond", 2000, "sterren#0"], ["kijkrand", 2001, "rand"]]:      # hier een lege plaat; het spel neemt de echte uit beeld/kijkrond
		ding(n[0], "leeg", w[0], w[1], 1, {"als": "leeg4", "d": n[1], "blok": false, "schaduw": false})
		platen[n[2]] = _plaat("leeg", {})
		dingen[-1].merge({"atlas": "kijkrond", "plaat": n[2], "beeld": [n[2]]}, true)
	w = _q(250, 338)
	ding("lantaarn", "lantaarn", w[0], w[1], 4, {"ms": 260, "blok": false, "schaduw": false})
	vooraan("kaartenmand", 14, 350)

func _reeks(als: String, naam: String, n: int, p: Dictionary, sleutel: String) -> void:
	for k in n: beeldje("%s#%d" % [als, k], naam, p.merged({sleutel: k}))

func _ver(id_: String, naam: String, px: int, py: int, n: int, op := {}) -> void:
	var q := voxel(px, py)
	ding(id_, naam, q.x, q.y, n, {"ver": true, "schaduw": false, "blok": false}.merged(op))

func _neer(id_: String, naam: String, px: int, py: int, n: int, vorm := "") -> void:
	var q := _q(px, py)
	ding(id_, naam, q[0], q[1], n, {"als": id_, "lus": false} if vorm == "" else {"als": id_, "lus": false, "blok": false})
	if vorm != "": _schaduw_en_blok(vorm, q[0], q[1], {}, {})

func _teken_schil() -> void: Schil.teken(self)
