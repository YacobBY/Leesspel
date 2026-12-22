# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bakkerij van Bakker Bol. De grote ronde oven slaapt (geen meel, geen vuur) en wordt in het verhaal wakker: `oven_uit` en `oven_aan`.
## Links het broodrek en de werktafel met het deeg, achteraan het raam op de markt, rechts de toonbank, linksvoor de lege meelzakken.
## Voor het verhaal: oven, prijsbord en koekplank zijn losse dingen (geef de laatste twee mee als "tikbaar"). Een grapje met "derde" doet bij
## elke derde tik die stappen in plaats van "doet", en zegt dan "derde_zin".

func gegevens() -> Dictionary:
	return {
		"naam": "De bakkerij", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[34, 10], [80, 10], [100, 30], [128, 62], [128, 76], [100, 102], [80, 100], [56, 98], [56, 60], [30, 58], [14, 60], [14, 42], [34, 40]],
		"staan": {"speler": [77, 77, 1], "maatje": [101, 78, 3], "gast": [57, 40, 3], "gast2": [36, 16, 0]},
		"uitgangen": [{"id": "deur", "naar": "markt", "vlak": [226, 146, 44, 84], "loop": [68, 12], "richting": "deur"}],
		"grapjes": [
			{"id": "deeg", "ding": "deeg", "geluid": "boing",
				"doet": [{"beeld": "deeg#2", "ms": 260}, {"beeld": "deeg#3", "ms": 180}, {"beeld": "deeg#1", "ms": 160}, {"beeld": "deeg#0", "ms": 100}],
				"derde": [{"geluid": "schuiffluit_op"}, {"beeld": "deeg#3", "ms": 200}, {"beeld": "deeg#4", "ms": 420}, {"beeld": "deeg#5", "ms": 500}, {"geluid": "gaap"}, {"beeld": "deeg#6", "ms": 900}, {"beeld": "deeg#5", "ms": 300}, {"geluid": "plof"}, {"beeld": "deeg#7", "ms": 500}, {"deeltjes": "stof"}, {"beeld": "deeg#2", "ms": 200}, {"beeld": "deeg#0", "ms": 100}],
				"derde_zin": "Niet prikken! Ik rijs nog."},
			{"id": "klok", "ding": "klok", "geluid": "tiktak", "zin": "Koek! Koek!",
				"doet": [{"beeld": "klok#2", "ms": 220}, {"geluid": "koekoek"}, {"beeld": "klok#3", "ms": 160}, {"beeld": "klok#4", "ms": 420}, {"beeld": "klok#3", "ms": 200}, {"beeld": "klok#4", "ms": 420}, {"deeltjes": "kruimel"}, {"beeld": "klok#3", "ms": 160}, {"beeld": "klok#2", "ms": 260}, {"beeld": "klok#0", "ms": 100}]},
			{"id": "tegel", "ding": "tegel", "vlak": [160, 128, 46, 40], "geluid": "gak",
				"doet": [{"beeld": "tegel#1", "ms": 420}, {"beeld": "tegel#2", "ms": 320}, {"geluid": "hap"}, {"beeld": "tegel#3", "ms": 620}, {"beeld": "tegel#4", "ms": 700}, {"geluid": "hik"}, {"hop": 3}, {"beeld": "tegel#5", "ms": 420}, {"beeld": "tegel#6", "ms": 1100}, {"beeld": "tegel#0", "ms": 100}]},
			{"id": "raam", "ding": "raam", "vlak": [170, 66, 54, 72], "geluid": "klop",
				"doet": [{"beeld": "raam#1", "ms": 500}, {"beeld": "raam#2", "ms": 800}, {"beeld": "raam#3", "ms": 260}, {"geluid": "slurp"}, {"beeld": "raam#4", "ms": 520}, {"beeld": "raam#5", "ms": 380}, {"beeld": "raam#6", "ms": 900}, {"beeld": "raam#0", "ms": 100}]},
			{"id": "taart", "ding": "toonbank", "geluid": "giechel", "zin": "Ik ben geen taart, hoor!",
				"doet": [{"beeld": "toonbank#1", "ms": 700}, {"geluid": "hoeven"}, {"beeld": "toonbank#2", "ms": 180}, {"beeld": "toonbank#3", "ms": 180}, {"beeld": "toonbank#4", "ms": 180}, {"geluid": "glas"}, {"beeld": "toonbank#5", "ms": 200}, {"schud": 1}, {"beeld": "toonbank#6", "ms": 500}, {"beeld": "toonbank#3", "ms": 180}, {"beeld": "toonbank#2", "ms": 180}, {"beeld": "toonbank#1", "ms": 500}, {"beeld": "toonbank#0", "ms": 100}]},
			{"id": "zak", "ding": "zak", "geluid": "schuiffluit_neer",
				"doet": [{"beeld": "zak#1", "ms": 200}, {"beeld": "zak#2", "ms": 260}, {"beeld": "zak#3", "ms": 260}, {"geluid": "poef"}, {"beeld": "zak#4", "ms": 300}, {"deeltjes": "stof"}, {"wacht": 900}, {"geluid": "schuiffluit_op"}, {"beeld": "zak#3", "ms": 220}, {"beeld": "zak#2", "ms": 220}, {"beeld": "zak#1", "ms": 240}, {"beeld": "zak#0", "ms": 100}]},
			{"id": "broden", "ding": "broden", "vlak": [174, 156, 50, 70], "geluid": "hee",
				"doet": [{"beeld": "broden#1", "ms": 380}, {"geluid": "hee"}, {"beeld": "broden#2", "ms": 380}, {"geluid": "hee"}, {"beeld": "broden#3", "ms": 380}, {"beeld": "broden#0", "ms": 160}, {"geluid": "draaiorgel"}, {"beeld": "broden#4", "ms": 500}, {"deeltjes": "noot"}, {"beeld": "broden#0", "ms": 180}, {"beeld": "broden#4", "ms": 700}, {"deeltjes": "noot"}, {"beeld": "broden#0", "ms": 100}]},
			{"id": "oma", "ding": "oma", "geluid": "giechel",
				"doet": [{"beeld": "oma#1", "ms": 450}, {"beeld": "oma#0", "ms": 250}, {"beeld": "oma#2", "ms": 900}, {"beeld": "oma#0", "ms": 100}],
				"derde": [{"beeld": "oma#1", "ms": 300}, {"geluid": "plop"}, {"beeld": "oma#3", "ms": 700}, {"geluid": "hap"}, {"beeld": "oma#4", "ms": 900}, {"deeltjes": "kruimel"}, {"beeld": "oma#3", "ms": 400}, {"beeld": "oma#0", "ms": 100}]},
			{"id": "appels", "ding": "appels", "geluid": "knaag",
				"doet": [{"schud": 1}, {"beeld": "appelkist#1", "ms": 350}, {"geluid": "plop"}, {"beeld": "appelkist#2", "ms": 700}, {"beeld": "appelkist#3", "ms": 700}, {"beeld": "appelkist#4", "ms": 500}, {"beeld": "appelkist#1", "ms": 200}, {"beeld": "appelkist#0", "ms": 100}]},
			{"id": "oven", "ding": "ovenogen", "vlak": [62, 112, 88, 92], "geluid": "rommel",
				"doet": [{"wacht": 350}, {"beeld": "ovenogen#1", "ms": 500}, {"beeld": "ovenogen#2", "ms": 450}, {"beeld": "ovenogen#3", "ms": 450}, {"beeld": "ovenogen#1", "ms": 300}, {"geluid": "gaap"}, {"deeltjes": "stof"}, {"beeld": "ovenogen#0", "ms": 200}]}],
		"verstop": [
			{"id": "rek", "x": 7, "z": 50, "y": 15, "achter": ""},
			{"id": "bij_zakken", "x": 80, "z": 104, "y": 0, "achter": ""},
			{"id": "naast_oven", "x": 37, "z": 15, "y": 0, "achter": ""},
			{"id": "bij_tafel", "x": 61, "z": 62, "y": 0, "achter": ""},
			{"id": "vensterbank", "x": 38, "z": 3, "y": 30, "achter": ""},
			{"id": "bij_toonbank", "x": 84, "z": 59, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(110, 150))
	# --- de markt, door raam en deur
	lucht(Palet.LUCHT.dag.slice(0, 5), 150)
	wolk(188, 88, 22, 3)
	verte("huizen/daken", 156, 60, {"zaad": 11, "schuif": 12, "nevel": 0.10})
	verte("eigen/plein", 236, 88)
	verte("eigen/kraam", 184, 80)
	# --- de ruimte
	kamer("pleister", "eigen/vloer", {"kleur": WAND, "kleur_z": WAND_Z, "lambri": "eigen/delft", "lambrihoog": 27, "plint": Palet.BLAUW[2]})
	gat("z", 31, 30, 24, 28, {"ruit": [2, 2], "lijst": Palet.WITHOUT[1]})
	gat("z", 61, 0, 14, 33, {"vorm": "boog", "lijst": Palet.ROZE[3]})       # roze, net als de deur op de markt
	na_grond(_zonvlek)
	# --- oven, rek en wat aan de muur hangt
	zet("schoorsteen", 11, 21, {"y": 36, "schaduw": false, "blok": false, "los": false})
	_stand("oven", "oven", 14, 21, "oven_uit", {})
	beeldje("oven_aan", "oven", {"aan": true})
	for i in 3: beeldje("oven_aan#%d" % i, "oven", {"aan": true, "beeld": i})      # met "lus": true flakkert het vuur
	ding("ovenogen", "ovenogen", 14, 21, 4, {"lus": false, "d": 0.5, "blok": false, "schaduw": false})
	zet("broodrek", 0, 48, {"los": false})
	ding("prijsbord", "prijsbord", 1, 45, 1, {"y": 46, "ver": true})
	zet("ovenpaal", 24, 1, {"los": false, "blok": false})
	ding("klok", "koekklok", 17, 1, 2, {"y": 50, "ver": true, "ms": 620, "als": "klok"})
	for i in [2, 3, 4]: beeldje("klok#%d" % i, "koekklok", {"beeld": i})
	ding("raam", "koeraam", 31, 0, 7, {"y": 30, "ver": true, "als": "raam", "lus": false})
	ding("tegel", "tegelgans", 24, 0, 7, {"y": 15, "ver": true, "als": "tegel", "lus": false})
	zet("vensterbank", 29, 1, {"y": 28, "ver": true, "p": {"b": 28, "zonder_rand": true}})
	ding("oma", "oma", 72, 1, 5, {"y": 45, "ver": true, "lus": false, "blok": false})
	# --- werktafel, toonbank, zakken
	zet("werktafel", 45, 77)
	ding("deeg", "deeg", 46, 68, 2, {"y": 13, "d": 20, "ms": 1100, "blok": false})
	for i in range(2, 8): beeldje("deeg#%d" % i, "deeg", {"beeld": i})
	ding("koekplank", "koekplank", 45, 88, 1, {"y": 13, "d": 20, "blok": false})
	ding("toonbank", "toonbank", 105, 51, 7, {"lus": false, "schaduw": false})
	_schaduw_vak(90, 45, 118, 64)
	ding("broden", "broodkoor", 53, 9, 5, {"als": "broden", "lus": false})
	blok.append([45, 1, 62, 18])             # een getekend plaatje geeft zelf geen schaduw en geen vak
	_schaduw_rond(50, 14, 9)
	zet("zak", 62, 110, {"p": {"beeld": 2}})
	ding("zak", "zak", 70, 102, 5, {"lus": false})
	# --- lamp, stof in het zonlicht, pannen vooraan
	zet("hanglamp", 98, 41, {"y": 116, "schaduw": false, "blok": false, "los": false, "p": {"aan": avond}})
	ding("stofjes", "stofjes", 42, 28, 8, {"ms": 420, "d": 40, "blok": false})
	vooraan("pannen", 22, 40)
	var hoek := voxel(250, 368)               # half buiten beeld, dus voor iedereen langs
	ding("appels", "appelkist", hoek.x, hoek.y, 5, {"y": 0, "d": 60, "lus": false, "blok": false, "schaduw": false})
	lichtje(98, 41, 112, 60)
	lichtje(98, 41, 0, 150)
	lichtje(30, 21, 20, 84, Palet.VUUR)
	lichtje(42, 26, 0, 74, Palet.VUUR)
	if not avond:
		_in_avondlicht("oven", "oven_aan")           # 's avonds brandt de oven
		for d in ["toonbank", "broden", "oma"]: _in_avondlicht(d)
		_minder_kleuren()

## Geef een ding een plaat die al avondkleurig is, met het licht van de lamp of de oven erop.
func _in_avondlicht(ding_id: String, bron := "") -> void:
	for d in dingen:
		if d["id"] != ding_id: continue
		var naam: String = bron if bron != "" else d["beeld"][0]
		var q := uitsnede(platen[naam], pixel(d["x"], d["z"], d["y"]))
		platen[naam + "@avond"] = q
		d["avond"] = naam + "@avond"

## In dingen.png passen 256 kleuren. Geef de avondplaten samen een klein eigen palet en rond de donkere omlijning af: dat zie je
## niet, en dan hoeven de lichte kleuren van overdag niet in elkaar op te gaan.
func _minder_kleuren() -> void:
	var avondpalet: Array = Palet.GLOEI.duplicate()
	var naar := {}
	var namen: Array = platen.keys()
	namen.sort()
	for naam: String in namen:
		var img: Image = platen[naam].img
		for y in img.get_height():
			for x in img.get_width():
				var k := img.get_pixel(x, y)
				if k.a < 0.5: continue
				if naam.ends_with("@avond"):
					if not naar.has(k):
						var beste := 0.055
						for q: Color in avondpalet:
							var af := Vector3(k.r - q.r, k.g - q.g, k.b - q.b).length()
							if af < beste:
								beste = af
								naar[k] = q
						if not naar.has(k):
							avondpalet.append(k)
							naar[k] = k
					img.set_pixel(x, y, naar[k])
				elif maxf(k.r, maxf(k.g, k.b)) < 0.66: img.set_pixel(x, y, Color8(roundi(k.r8 / 14.0) * 14, roundi(k.g8 / 14.0) * 14, roundi(k.b8 / 14.0) * 14))

## Een ding met een vaste stand: de plaat heet precies `als` (zonder #0), zo noemt het verhaal haar.
func _stand(ding_id: String, naam: String, x: float, z: float, als: String, p: Dictionary) -> void:
	ding(ding_id, naam, x, z, 1, {"als": als, "p": p})
	platen[als] = platen[als + "#0"]
	platen.erase(als + "#0")
	dingen[-1]["plaat"] = als
	dingen[-1]["beeld"] = [als]

const WAND := Color("#CBEADB")
const WAND_Z := Color("#D8F5E0")

## Een rustige slagschaduw voor de toonbank: het glas zelf geeft er geen.
func _schaduw_vak(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1):
		for z in range(z0, z1): _sch[_i(x, z)] = 1

func _schaduw_rond(x0: int, z0: int, r: int) -> void:
	for x in range(x0 - r, x0 + r + 1):
		for z in range(z0 - r, z0 + r + 1):
			if Vector2(x - x0, z - z0).length() <= r: _sch[_i(x, z)] = 1

## De zon valt door het raam op de vloer: vier lichte vakken, met de schaduw van de spijlen ertussen.
func _zonvlek() -> void:
	if avond: return
	for y in h:
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var v := voxel(x, y)
			# hoe hoog ging de straal door het raam, en waar
			var hoog := v.y / 0.72
			var langs := v.x + (hoog - 30.0) * 0.08
			var fa := (langs - 32.5) / 21.5
			var fy := (hoog - 31.0) / 26.0
			if fa < 0.0 or fa > 1.0 or fy < 0.0 or fy > 1.0: continue
			if absf(fa - 0.5) < 0.035 or absf(fy - 0.5) < 0.04: continue
			punt(x, y, Palet.GEEL[0], 0.66)
