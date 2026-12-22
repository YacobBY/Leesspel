# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het stationnetje op het platteland, vroeg in de ochtend. Alles loopt schuin door het beeld, van de tunnel rechtsboven naar
## linksonder: het gele gebouw met de klokkentoren, de rode trein, en het perron waar je staat. Vooraan links gaat het spoor
## met een wissel uit elkaar. In de verte draait het reuzenrad van de kermis.

const X := 40                       ## het midden van het spoor

func gegevens() -> Dictionary:
	return {
		"naam": "Het perron", "gebied": "feest", "geluid": "trein", "avond": true,
		"vloer": [[56, 0], [64, 0], [120, 57], [150, 92], [104, 142], [92, 126], [89, 112], [86, 102], [78, 94], [70, 86], [62, 78], [56, 70]],
		"staan": {"speler": [96, 103, 0], "maatje": [124, 107, 3], "gast": [95, 64, 3], "gast2": [71, 81, 1]},
		"uitgangen": [
			{"id": "tunnel", "naar": "tunnel", "vlak": [200, 74, 56, 66], "loop": [59, 6], "richting": "achter"},
			{"id": "kermis", "naar": "kermis", "vlak": [208, 196, 62, 100], "loop": [112, 58], "richting": "rechts"}],
		# "derde" en "derde_zin": bij elke derde tik in plaats van "doet" en "zin"
		"grapjes": [
			# de das fluit en stoomt; de derde keer woont er iemand in de pijp
			{"id": "loco", "ding": "loco", "geluid": "treinfluit", "zin": "Tuut! Wie gaat er mee?",
				"doet": [{"beeld": "loco#1", "ms": 700}, {"beeld": "loco#2", "ms": 300}, {"geluid": "stoom"}, {"beeld": "loco#3", "ms": 160}, {"deeltjes": "stof"}, {"hop": 4}, {"beeld": "loco#1", "ms": 200}, {"beeld": "loco#3", "ms": 200}, {"beeld": "loco#1", "ms": 300}, {"beeld": "loco#0", "ms": 100}],
				"derde_zin": "Kuch! Hier woon ik, hoor!",
				"derde": [{"beeld": "loco#2", "ms": 300}, {"geluid": "schuiffluit_op"}, {"beeld": "loco#4", "ms": 350}, {"schud": 1}, {"beeld": "loco#5", "ms": 500}, {"schud": 2}, {"geluid": "poef"}, {"beeld": "loco#7", "ms": 140}, {"deeltjes": "stof"}, {"beeld": "loco#6", "ms": 1300}, {"geluid": "tjilp"}, {"beeld": "loco#7", "ms": 160}, {"beeld": "loco#6", "ms": 900}, {"beeld": "loco#8", "ms": 260}, {"beeld": "loco#0", "ms": 100}]},
			# wie zit er met zo'n lange hals in de trein?
			{"id": "wagon", "ding": "wagon", "geluid": "klop", "zin": "Zijn we er al?",
				"doet": [{"schud": 1}, {"geluid": "deur"}, {"beeld": "wagon#1", "ms": 450}, {"beeld": "wagon#2", "ms": 900}, {"beeld": "wagon#3", "ms": 140}, {"beeld": "wagon#2", "ms": 800}, {"beeld": "wagon#1", "ms": 250}, {"geluid": "bonk"}, {"beeld": "wagon#0", "ms": 100}],
				"derde_zin": "Ja! Ik zie de kermis al!",
				"derde": [{"geluid": "deur"}, {"beeld": "wagon#1", "ms": 300}, {"beeld": "wagon#2", "ms": 300}, {"geluid": "schuiffluit_op"}, {"beeld": "wagon#4", "ms": 700}, {"beeld": "wagon#5", "ms": 1500}, {"deeltjes": "hart"}, {"beeld": "wagon#4", "ms": 500}, {"geluid": "schuiffluit_neer"}, {"beeld": "wagon#2", "ms": 200}, {"beeld": "wagon#1", "ms": 200}, {"geluid": "bonk"}, {"beeld": "wagon#0", "ms": 100}, {"schud": 2}]},
			# een muis hangt aan de grote wijzer: het wordt weer vroeger
			{"id": "klok", "ding": "klok", "geluid": "tiktak", "zin": "Zo! Nu is het weer vroeg.",
				"doet": [{"beeld": "klok#1", "ms": 600}, {"beeld": "klok#2", "ms": 450}, {"geluid": "schuiffluit_neer"}, {"beeld": "klok#3", "ms": 180}, {"beeld": "klok#4", "ms": 150}, {"beeld": "klok#5", "ms": 320}, {"beeld": "klok#6", "ms": 320}, {"beeld": "klok#5", "ms": 320}, {"beeld": "klok#6", "ms": 900}, {"geluid": "piep"}, {"beeld": "klok#7", "ms": 160}, {"geluid": "klok"}, {"schud": 1}, {"beeld": "klok#0", "ms": 100}]},
			# de schijf klapt om en steekt zijn tong uit
			{"id": "wissel", "ding": "wissel", "geluid": "knars",
				"doet": [{"beeld": "wissel#1", "ms": 160}, {"beeld": "wissel#2", "ms": 110}, {"geluid": "boing"}, {"beeld": "wissel#3", "ms": 260}, {"schud": 2}, {"beeld": "wissel#3", "ms": 500}, {"geluid": "giechel"}, {"beeld": "wissel#4", "ms": 260}, {"beeld": "wissel#3", "ms": 500}, {"beeld": "wissel#2", "ms": 110}, {"beeld": "wissel#1", "ms": 110}, {"geluid": "klik"}, {"beeld": "wissel#0", "ms": 100}]},
			# er zit iemand in; de derde keer gaan de koffers er zelf vandoor
			{"id": "koffers", "ding": "koffers", "geluid": "klik", "zin": "Sst! Er is niemand thuis.",
				"doet": [{"schud": 1}, {"beeld": "koffers#1", "ms": 900}, {"beeld": "koffers#2", "ms": 1100}, {"beeld": "koffers#1", "ms": 200}, {"geluid": "bonk"}, {"beeld": "koffers#0", "ms": 100}],
				"derde_zin": "Kom, we gaan vast!",
				"derde": [{"schud": 2}, {"geluid": "plop"}, {"beeld": "koffers#3", "ms": 500}, {"beeld": "koffers#4", "ms": 60}, {"schuif": [8, -4], "ms": 160}, {"beeld": "koffers#5", "ms": 60}, {"schuif": [8, -4], "ms": 160}, {"beeld": "koffers#4", "ms": 60}, {"schuif": [8, -4], "ms": 160}, {"beeld": "koffers#5", "ms": 60}, {"schuif": [8, -4], "ms": 160}, {"beeld": "koffers#3", "ms": 500}, {"geluid": "oei"},
					{"beeld": "koffers#4", "ms": 40}, {"schuif": [-10, 5], "ms": 130}, {"beeld": "koffers#5", "ms": 40}, {"schuif": [-11, 5], "ms": 130}, {"beeld": "koffers#4", "ms": 40}, {"schuif": [-11, 6], "ms": 130}, {"geluid": "plof"}, {"beeld": "koffers#0", "ms": 100}, {"deeltjes": "stof"}]},
			# hooikoorts
			{"id": "tulpen", "ding": "tulpen", "geluid": "snuif", "zin": "Ha! Ha! Hatsjoe!",
				"doet": [{"beeld": "tulpen#1", "ms": 500}, {"beeld": "tulpen#0", "ms": 160}, {"beeld": "tulpen#1", "ms": 260}, {"beeld": "tulpen#2", "ms": 600}, {"geluid": "nies"}, {"beeld": "tulpen#3", "ms": 220}, {"deeltjes": "blad"}, {"deeltjes": "hart"}, {"beeld": "tulpen#4", "ms": 1300}, {"geluid": "plop"}, {"beeld": "tulpen#5", "ms": 220}, {"beeld": "tulpen#0", "ms": 100}]},
			# een schaap dat liever een wolk is
			{"id": "schaap", "ding": "schaap", "geluid": "bee", "zin": "Kijk, ik ben een wolk!",
				"doet": [{"beeld": "schaap#2", "ms": 600}, {"geluid": "schuiffluit_op"}, {"beeld": "schaap#3", "ms": 250}, {"beeld": "schaap#4", "ms": 300}, {"schuif": [-16, -2], "ms": 1100}, {"schuif": [-14, -2], "ms": 900}, {"wacht": 400}, {"geluid": "poef"}, {"beeld": "schaap#2", "ms": 120}, {"deeltjes": "stof"}, {"schuif": [0, 4], "ms": 160}, {"geluid": "boing"}, {"hop": 7}, {"wacht": 500}, {"schuif": [15, 0], "ms": 300}, {"hop": 4}, {"schuif": [15, 0], "ms": 300}, {"beeld": "schaap#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_tunnel", "x": 64, "z": 20, "y": 0, "achter": ""},
			{"id": "perronrand", "x": 60, "z": 62, "y": 0, "achter": ""},
			{"id": "onder_bord", "x": 103, "z": 54, "y": 0, "achter": "stationsbord"},
			{"id": "bij_koffers", "x": 114, "z": 134, "y": 0, "achter": "koffers"},
			{"id": "bij_tulpen", "x": 146, "z": 104, "y": 0, "achter": "tulpen"}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg: een roze ochtend, en daar is de kermis
	lucht("ochtend", 112, {"zon": Vector2i(158, 32), "maan": Vector2i(158, 30)})
	wolk(194, 13, 30, 3)
	verte("heuvels/ver", 104, 30, {"nevel": 0.25, "zaad": 6})
	verte("heuvels/velden", 110, 22, {"zaad": 3, "schuif": 30, "nevel": 0.1})
	verte("bos", 113, 11, {"zaad": 8, "schuif": 40})
	# --- de grond
	grond("gras", 108, {"golf": 2.0})
	_heuvel()
	var bed := samen(vak(X - 12, -3, X + 11.5, 200), _zijspoor())            # het spoor ligt in een geul
	vlak(bed, "eigen/spoor")
	verhoog(bed, -6, 0.0, {"zij": "steen/blok"})
	vlak(vak(6, 0, X - 12, 80), "eigen/perron")
	pad([[104, 40], [116, 58], [150, 78]], 22)
	pad([[114, 56], [110, 96], [103, 130], [98, 170]], 18)
	vlak(zonder(veelhoek([[X + 11.5, -2], [104, -2], [104, 124], [84, 124], [X + 11.5, 70]]), _zijspoor()), "eigen/perron")
	vlak(vak(101, -2, 104.5, 124.5), "steen/tegel", {"kleur": Palet.ROTS[1]})                # een nette stoeprand langs het pad
	vlak(zonder(vak(X + 11.5, -2, X + 15, 84), _zijspoor()), "steen/tegel", {"kleur": Palet.WITHOUT[0]})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 150, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem", "klaproos"], overal(), 26, {"op": ["gras"], "groep": 4})
	# --- het gebouw en de tunnel
	zet("stationshuis", 8, 40, {"d": -60, "los": false, "p": {"nacht": avond}})
	zet("tunnelmond", X, -2, {"los": false})
	for q in [["struik", 48, -17, 0.55, 5], ["struik", 58, -9, 0.4, 2]]:
		zet(q[0], q[1], q[2], {"p": {"zaad": q[4], "maat": q[3]}, "los": false, "d": -24})
	# --- wat beweegt en wat je kunt aantikken
	ding("rad", "reuzenrad", _bij(160, 74).x, _bij(160, 74).y, 16, {"ver": true, "ms": 420})
	ding("schaap", "schaap", 25, -19, 2, {"ms": 700, "blok": false})
	for i in [2, 3, 4]: beeldje("schaap#%d" % i, "schaap", {"beeld": i})
	ding("klok", "klokplaat", 12, 40, 8, {"als": "klok", "ver": true, "y": 36, "lus": false})
	ding("wagon", "wagon", X, 26, 6, {"y": -2, "d": -14, "lus": false, "blok": false})
	ding("loco", "loco", X, 61, 9, {"y": -2, "d": -14, "lus": false, "blok": false})
	ding("rook", "rook", X, 73, 8, {"y": 32, "d": -28, "ms": 230, "blok": false, "schaduw": false})
	ding("wissel", "wisselstand", 74, 102, 5, {"als": "wissel", "lus": false, "y": -3, "blok": [69, 97, 80, 108]})
	ding("koffers", "koffers", 102, 148, 6, {"lus": false})
	_terug()
	for k in 4: beeldje("ballonnen_twee#%d" % k, "ballonnen", {"beeld": k, "n": 2})                         # Ebbe hield er een vast (aflevering 2)
	if not "loco" in zonder_dingen: _schaduw_en_blok("locovorm", X, 61, {"y": -2, "blok": false}, {})
	_schaduw_en_blok("wisselvorm", 74, 102, {"y": -3, "blok": false}, {})
	_schaduw_en_blok("bordvorm", 98, 47, {"blok": false}, {})
	ding("tulpen", "tulpenbak", 143, 92, 6, {"als": "tulpen", "lus": false})
	ding("stationsbord", "kermisbord", 98, 47, 1, {"blok": [94, 43, 102, 51], "lus": false})
	ding("ballonnen", "ballonnen", 98, 47, 4, {"y": 28, "ms": 300, "d": 1, "blok": false, "schaduw": false})
	# --- helemaal vooraan
	vooraan("gras_voor", 234, 374, {"zaad": 6, "breed": 24, "bloem": Palet.GEEL[0]})
	# --- 's avonds
	lichtje(13, 40, 36, 46)
	for z in [23, 58]: lichtje(16, z, 10, 34)
	lichtje(X, 89, 12, 44)
	for z in [12, 26, 40]: lichtje(X + 17, z, 0, 30)               # de raampjes van de wagon schijnen op het perron
	lichtje(98, 47, 6, 74)                                         # de lampjes van het kermisbord
	_gloed("stationsbord", "kermisbord", {}, Vector3(98, 47, 6))
	_gloed("klok", "klokplaat", {"beeld": 0}, Vector3(13, 40, 36))
	_gloed("loco", "loco", {"beeld": 0}, Vector3(X, 89, 12))
	_gloed("wagon", "wagon", {"beeld": 0, "nacht": true}, Vector3.ZERO)
	for n in ["loco#0", "wagon#0"]: verschoven(n.replace("#", "_terug#") + "@avond", n + "@avond", TERUG)

const TERUG := Vector2i(20, -10)
## De trein een stukje terug, 20 pixels naar de tunnel: loco_terug#0.., wagon_terug#0.. en rook_terug#0.. zijn dezelfde platen, verschoven (aflevering 2).
func _terug() -> void:
	for n: String in platen.keys():
		if n.get_slice("#", 0) in ["loco", "wagon", "rook"]: verschoven(n.replace("#", "_terug#"), n, TERUG)

func _bij(px: float, py: float) -> Vector2: return voxel(px, py)

func _zijspoor() -> Gebied:
	var punten: Array = []
	for i in 16:
		var z := 70.0 + i * 8.0
		punten.append([_texturen().zij(z).x, z])
	return strook(punten, 24)

## De heuvel boven de tunnel.
func _heuvel() -> void:
	var m = load(map + "/modellen.gd")
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var i := _i(x, z)
			var hoog_: float = m.heuvel(x, z)
			if _mt[i] < 0:                                     # de top steekt boven de einder uit
				if hoog_ < 18.0: continue
				_mt[i] = _stof("gras")
				_zy[i] = _stof("aarde")
			_hg[i] = roundi(hoog_)

## Wat 's avonds licht geeft krijgt een eigen avondplaat; alleen het lichtje op `bij` (x, z, y) schijnt erop.
func _gloed(ding_id: String, naam: String, p: Dictionary, bij: Vector3) -> void:
	for d in dingen:
		if d.id != ding_id: continue
		var alle := lichtjes
		lichtjes = alle.filter(func(l): return l[0] == pixel(bij.x, bij.y, bij.z))
		platen[d.plaat + "@avond"] = uitsnede(_plaat(naam, p), pixel(d.x, d.z, d.y))
		lichtjes = alle
		d["avond"] = d.plaat + "@avond"
