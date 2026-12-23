# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bakkerij in de winter (aflevering 3). De winter woont hier binnen: een glad wit veld, de oven als iglo met een bed in zijn mond, en buiten herfst.
## Tweede stand (Jaar.nu == "winter"): de sneeuw is naar buiten, de vloer staat vol plassen, emmers onder de lekken, en de oven brandt weer.
## Alle modellen kennen beide standen (modellen.gd: twee()).

func gegevens() -> Dictionary:
	return {
		"naam": "De bakkerij", "gebied": "dorp", "binnen": true, "geluid": "binnensneeuw", "avond": true,
		"vloer": [[38, 6], [54, 6], [54, 20], [54, 42], [92, 42], [104, 46], [124, 60], [124, 84], [104, 100], [84, 108], [62, 104], [48, 96], [44, 70], [46, 30]],
		"staan": {"speler": [70, 76, 1], "maatje": [93, 85, 3], "gast": [57, 50, 3], "gast2": [94, 57, 2], "bij_kast": [37, 89, 0]}, "eigen_zit": ["bij_kast"],
		"uitgangen": [{"id": "deur", "naar": "markt_kamer", "vlak": [220, 88, 46, 82], "loop": [46, 9], "richting": "deur"}],
		"grapjes": [
			{"id": "oven", "ding": "oven", "vlak": [58, 88, 100, 58], "geluid": "kristal", "zin": "Kijk! Een pegel aan mijn neus. Die had ik nog nooit.",
				"doet": [{"beeld": "oven_kijkt", "ms": 900}, {"schud": 1}, {"beeld": "oven_kijkt", "ms": 700}, {"beeld": "oven_pegel", "ms": 100}],
				"derde_zin": "Koud! Dat ken ik niet. Nog een keer.",
				"derde": [{"beeld": "oven_kijkt", "ms": 400}, {"geluid": "slurp"}, {"beeld": "oven_likt", "ms": 700}, {"geluid": "oei"}, {"schud": 3}, {"beeld": "oven_kijkt", "ms": 600}, {"beeld": "oven_likt", "ms": 500}, {"beeld": "oven_pegel", "ms": 100}]},
			{"id": "klok", "ding": "klok", "geluid": "tiktak", "zin": "Koek! Koek! Sneeuwkoek!",
				"doet": [{"beeld": "klok#2", "ms": 220}, {"geluid": "koekoek"}, {"beeld": "klok#3", "ms": 160}, {"beeld": "klok#4", "ms": 420}, {"beeld": "klok#3", "ms": 200}, {"beeld": "klok#4", "ms": 420}, {"deeltjes": "sneeuw"}, {"beeld": "klok#3", "ms": 160}, {"beeld": "klok#2", "ms": 260}, {"beeld": "klok#0", "ms": 100}],
				"derde": [{"beeld": "klok#2", "ms": 300}, {"geluid": "koekoek"}, {"beeld": "klok#5", "ms": 900}, {"beeld": "klok#6", "ms": 900}, {"beeld": "klok#5", "ms": 700}, {"deeltjes": "sneeuw"}, {"beeld": "klok#2", "ms": 260}, {"beeld": "klok#0", "ms": 100}]},
			{"id": "sneeuwveld", "ding": "sneeuwveld", "geluid": "knisper", "zin": "Stap maar. Ik kraak zo graag.",
				"doet": [{"deeltjes": "sneeuw"}, {"hop": 2}, {"wacht": 300}],
				"derde_zin": "Kijk! Een engel met jouw oren.",
				"derde": [{"geluid": "plof"}, {"deeltjes": "sneeuw"}, {"beeld": "veld_engel", "ms": 2600}]},
			{"id": "stokbrood", "ding": "stokbrood", "geluid": "hee", "zin": "Wij glijden nu. Hard genoeg zijn wij.",
				"doet": [{"beeld": "stokbrood#1", "ms": 220}, {"beeld": "stokbrood#0", "ms": 160}, {"beeld": "stokbrood#1", "ms": 220}, {"beeld": "stokbrood#0", "ms": 100}],
				"derde_zin": "Joehoe! Ik ga alvast.",
				"derde": [{"beeld": "stokbrood#1", "ms": 260}, {"geluid": "schuiffluit_neer"}, {"beeld": "stokbrood#2", "ms": 180}, {"beeld": "stokbrood#3", "ms": 180}, {"deeltjes": "sneeuw"}, {"beeld": "stokbrood#4", "ms": 1300}, {"beeld": "stokbrood#3", "ms": 240}, {"beeld": "stokbrood#2", "ms": 240}, {"beeld": "stokbrood#0", "ms": 100}]},
			{"id": "toonbank", "ding": "toonbank", "vlak": [176, 148, 40, 62], "geluid": "plop", "zin": "Vers van vandaag. En koud van binnen.",
				"doet": [{"beeld": "toonbank#1", "ms": 260}, {"beeld": "toonbank#0", "ms": 160}, {"beeld": "toonbank#1", "ms": 260}, {"beeld": "toonbank#0", "ms": 100}],
				"derde_zin": "Eén bol is echt brood. Raad maar welke.",
				"derde": [{"beeld": "toonbank#1", "ms": 300}, {"beeld": "toonbank#0", "ms": 300}, {"beeld": "toonbank#2", "ms": 400}, {"geluid": "plop"}, {"beeld": "toonbank#3", "ms": 500}, {"beeld": "toonbank#4", "ms": 1100}, {"beeld": "toonbank#2", "ms": 240}, {"beeld": "toonbank#0", "ms": 100}]},
			{"id": "taart", "ding": "taart", "geluid": "giechel", "zin": "Ik ben geen taart, hoor!",
				"doet": [{"beeld": "taart#1", "ms": 600}, {"beeld": "taart#2", "ms": 180}, {"beeld": "taart#1", "ms": 160}, {"beeld": "taart#2", "ms": 180}, {"beeld": "taart#3", "ms": 700}, {"beeld": "taart#0", "ms": 100}],
				"derde_zin": "Ik ben een taart met een muts. Dat wel.",
				"derde": [{"beeld": "taart#1", "ms": 400}, {"geluid": "plop"}, {"beeld": "taart#4", "ms": 700}, {"beeld": "taart#5", "ms": 200}, {"beeld": "taart#4", "ms": 200}, {"beeld": "taart#5", "ms": 200}, {"beeld": "taart#4", "ms": 900}, {"beeld": "taart#0", "ms": 100}]},
			{"id": "raam", "ding": "raam", "geluid": "zucht", "zin": "Buiten ligt niets. Ik kijk ernaar. Saai.",
				"doet": [{"beeld": "raam#1", "ms": 700}, {"beeld": "raam#2", "ms": 700}, {"beeld": "raam#3", "ms": 900}, {"beeld": "raam#0", "ms": 100}],
				"derde_zin": "Kijk, ik teken een bloem van ijs.",
				"derde": [{"geluid": "kristal"}, {"beeld": "raam#4", "ms": 320}, {"beeld": "raam#5", "ms": 320}, {"beeld": "raam#6", "ms": 700}, {"beeld": "raam#7", "ms": 1400}, {"beeld": "raam#6", "ms": 300}, {"beeld": "raam#5", "ms": 260}, {"beeld": "raam#0", "ms": 100}]},
			{"id": "kuil", "ding": "kuil", "geluid": "schep", "zin": "Hier ligt vast iets. Ik weet alleen nog niet wat.",
				"doet": [{"beeld": "kuil#2", "ms": 260}, {"deeltjes": "sneeuw"}, {"beeld": "kuil#0", "ms": 260}, {"beeld": "kuil#2", "ms": 260}, {"beeld": "kuil#0", "ms": 100}]},
			{"id": "rode_draad", "ding": "rode_draad", "vlak": [158, 78, 34, 80], "geluid": "giechel", "zin": "Kriebel! Er trekt iemand aan mij.",
				"doet": [{"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 160}, {"beeld": "rode_draad#3", "ms": 160}, {"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 160}, {"beeld": "rode_draad#0", "ms": 100}],
				"derde_zin": "Mee! Mee!",
				"derde": [{"beeld": "rode_draad#1", "ms": 130}, {"beeld": "rode_draad#2", "ms": 130}, {"beeld": "rode_draad#3", "ms": 130}, {"schuif": [6, 0], "ms": 300}, {"beeld": "rode_draad#1", "ms": 130}, {"beeld": "rode_draad#2", "ms": 130}, {"beeld": "rode_draad#3", "ms": 130}, {"beeld": "rode_draad#0", "ms": 100}]}],
		"verstop": [
			{"id": "rek", "x": 9, "z": 63, "y": 17, "achter": ""},
			{"id": "bij_zakken", "x": 76, "z": 98, "y": 0, "achter": ""},
			{"id": "naast_oven", "x": 34, "z": 18, "y": 0, "achter": ""},
			{"id": "bij_tafel", "x": 52, "z": 88, "y": 0, "achter": ""},
			{"id": "vensterbank", "x": 20, "z": 3, "y": 28, "achter": ""},
			{"id": "bij_toonbank", "x": 62, "z": 44, "y": 0, "achter": ""}],
	}

const OVEN := Vector2(22, 44)
var na := false

func bouw() -> void:
	na = Jaar.nu == "winter"
	maat(270, 360, Vector2i(150, 112))
	# --- buiten: herfst zonder een vlok; na het rijm winter
	lucht(Jaar.LUCHT.herfst if Jaar.nu == "" else "winter", 150)
	verte("huizen/daken", 128, 62, {"zaad": 11, "schuif": 40, "nevel": 0.10})
	verte("bos/herfst", 98, 24, {"zaad": 4})
	verte("eigen/plein", 190, 62)
	# --- de ruimte
	kamer("eigen/natwand" if na else "eigen/rijpwand", "eigen/natvloer" if na else "eigen/pak", {"plint": Palet.BLAUW[2]})
	gat("z", 9, 24, 23, 29, {"ruit": [2, 2], "lijst": Palet.WITHOUT[0]})
	gat("z", 39, 0, 15, 34, {"vorm": "boog", "lijst": Palet.ROZE[2]})
	if not na: pad([[46, -2], [47, 20], [50, 44], [66, 66], [86, 74], [100, 66]], 13, "eigen/spoor", {"rafel": 0.4})
	na_grond(_sporen)
	# --- de muur
	zet("vensterbank", 7, 1, {"y": 22, "ver": true, "p": {"b": 27}})
	ding("raam", "raam", 9, 0, 8, {"y": 24, "ver": true, "lus": false})
	ding("klok", "klok", 1, 14, 2, {"y": 32, "ver": true, "ms": 620})
	for i in range(2, 7): beeldje("klok#%d" % i, "klok", {"beeld": i})
	zet("schoorsteen", 15, 46, {"y": 34, "los": false})
	zet("broodrek", 0, 72, {"los": false})
	zet("lamp", 46, 6, {"y": 72, "los": false, "p": {"aan": avond}})
	# --- opgewaaide sneeuw
	zet("wal", 0, 0, {"los": false, "p": {"langs": "x", "lang": 38, "hoog": 14.0, "diep": 13.0, "zaad": 2, "hoek": true}})
	zet("wal", 0, 0, {"los": false, "p": {"langs": "z", "lang": 40, "hoog": 14.0, "diep": 9.0, "zaad": 5, "hoek": true}})
	zet("wal", 55, 0, {"los": false, "p": {"langs": "x", "lang": 30, "hoog": 12.0, "diep": 12.0, "zaad": 8}})
	zet("bult", 15, 72, {"los": false, "p": {"rx": 9.0, "rz": 14.0, "hoog": 7, "zaad": 3}})
	zet("bult", 47, 1, {"los": false, "blok": false, "p": {"rx": 9.0, "rz": 6.0, "hoog": 3, "zaad": 6}})      # hij puilt de deur uit
	# --- de oven
	_stand("oven", "oven", OVEN.x, OVEN.y, "oven_pegel", {"pegel": 1})
	beeldje("oven_kijkt", "oven", {"pegel": 1, "ogen": "pegel"})
	beeldje("oven_likt", "oven", {"pegel": 2, "ogen": "pegel"})
	beeldje("oven_zucht", "oven", {"pegel": 0, "ogen": "blij", "zucht": true})
	_stand("ovenbed", "ovenbed", OVEN.x, OVEN.y, "ovenbed", {}, {"d": 0.6})
	beeldje("ovenbed_vol", "ovenbed", {"bult": true})
	ding("rode_draad", "rode_draad", OVEN.x, OVEN.y, 4, {"d": 0.9, "lus": false})
	blok.append([1, 22, 44, 66])
	_schaduw_rond(18, 48, 24)
	# --- links
	_stand("sneeuwhoop", "sneeuwhoop", 32, 88, "sneeuwhoop", {})
	beeldje("bordsneeuw", "sneeuwhoop", {"borden": true})
	blok.append([18, 74, 46, 103])
	_schaduw_rond(29, 92, 13)
	ding("prijsbord", "prijsbord", 62, 122, 1)
	ding("stokbrood", "stokbrood", 82, 118, 5, {"lus": false})
	# --- het veld
	_stand("sneeuwveld", "veld", 62, 92, "veld", {}, {"ver": true})
	beeldje("veld_engel", "veld", {"engel": true})
	# --- rechts
	ding("toonbank", "toonbank", 71, 29, 5, {"lus": false})
	ding("taart", "taart", 77, 29, 6, {"y": 11, "d": 9, "lus": false})
	blok.append([56, 19, 86, 39])
	_schaduw_vak(53, 22, 83, 44)
	ding("kuil", "kuil", 116, 73, 2, {"ms": 420})
	beeldje("kuil#2", "kuil", {"beeld": 2})
	blok.append([107, 64, 125, 82])
	# --- na het rijm: emmers onder de lekken
	ding("emmer", "emmer", 109, 104, 1, {"p": {"kleur": "ROZE"}})
	ding("druppels", "druppels", 109, 104, 6, {"y": 6, "d": 1, "ms": 240, "p": {"val": 150}})
	if na: zet("emmer", 34, 12, {"los": false, "p": {"kleur": "BLAUW"}})
	# --- onder het dak
	ding("wolk", "wolk", 36, 76, 1, {"y": 116, "d": 60, "deint": 1, "ms": 520, "p": {"b": 150, "zaad": 3}})
	vooraan("vooraan", 0, 0, {"soort": "boven"})
	vooraan("vooraan", 14, 366, {"soort": "links"})
	vooraan("vooraan", 266, 362, {"soort": "rechts"})
	lichtje(46, 6, 70, 60)
	lichtje(46, 30, 0, 130)
	if na: lichtje(40, 44, 18, 92, Palet.VUUR)

## Een ding met een vaste stand: de plaat heet precies `als` (zonder #0), zo noemt het verhaal haar.
func _stand(ding_id: String, naam: String, x: float, z: float, als: String, p: Dictionary, op := {}) -> void:
	ding(ding_id, naam, x, z, 1, {"als": als, "p": p}.merged(op))
	platen[als] = platen[als + "#0"]
	platen.erase(als + "#0")
	dingen[-1]["plaat"] = als
	dingen[-1]["beeld"] = [als]

func _schaduw_vak(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1):
		for z in range(z0, z1): _sch[_i(x, z)] = 1

func _schaduw_rond(x0: int, z0: int, r: int) -> void:
	for x in range(x0 - r, x0 + r + 1):
		for z in range(z0 - r, z0 + r + 1):
			if Vector2(x - x0, z - z0).length() <= r and _in(x, z): _sch[_i(x, z)] = 1

## Pootafdrukken in het pad.
func _sporen() -> void:
	if na: return
	var punten := [Vector2(46, 4), Vector2(47, 22), Vector2(51, 44), Vector2(66, 64), Vector2(84, 72), Vector2(100, 66)]
	var kant := 1
	for i in punten.size() - 1:
		var r: Vector2 = (punten[i + 1] - punten[i]).normalized()
		for k in int(punten[i].distance_to(punten[i + 1]) / 6.0):
			kant = -kant
			var m: Vector2 = punten[i] + r * (k + 0.5) * 6.0 + Vector2(-r.y, r.x) * kant * 2.2
			var q := pixel(m.x, m.y)
			for l in [[-1, 0, 4], [0, 0, 5], [1, 0, 4], [-1, 1, 4], [0, 1, 4], [1, 1, 4], [2, 1, 4], [-2, 1, 4], [-3, -1, 4], [-1, -2, 5], [1, -2, 5], [3, -1, 4], [0, 2, 0], [-1, 2, 0], [1, 2, 0]]:
				punt(q.x + l[0], q.y + l[1], Palet.SNEEUW[l[2]])
