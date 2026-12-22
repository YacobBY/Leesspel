# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Jouw wagon. Het eind van een zijspoor waar al jaren niets rijdt: hoog gras en klaver tussen de bielzen, een roestig stootblok, en daartegen een
## wagon die blijft. De lange zijwand is open, je kijkt naar binnen: bed, spiegel, plank, een klompje voor Komma. Ervoor een stoep van bielzen,
## rechts vier paaltjes voor de borden, in de verte het perron en het reuzenrad.

const W := [61, 58]                  ## het midden van de wagon; modellen.gd rekent van hieruit

func gegevens() -> Dictionary:
	return {
		"naam": "De wagon", "gebied": "dorp", "geluid": "wind", "avond": true,
		"vloer": [[28, 74], [104, 74], [122, 76], [126, 90], [114, 104], [100, 116], [74, 112], [48, 100], [28, 88]],
		"staan": {"speler": [83, 98, 0], "maatje": [101, 108, 3], "gast": [56, 92, 0], "gast2": [113, 84, 3]},
		"uitgangen": [{"id": "perron", "naar": "station", "vlak": [0, 156, 46, 62], "loop": [34, 82], "richting": "links"}],
		"grapjes": [
			# hier houdt alles op, en dat vindt het blok heerlijk; de derde keer wacht er een slak op de trein
			{"id": "stootblok", "ding": "stootblok", "geluid": "gaap", "zin": "Hier stopt alles. Heerlijk rustig.",
				"doet": [{"beeld": "stootblok#1", "ms": 500}, {"beeld": "stootblok#2", "ms": 1300}, {"beeld": "stootblok#1", "ms": 400}, {"schud": 1}, {"beeld": "stootblok#0", "ms": 100}],
				"derde_zin": "Ik wacht op de trein van vier uur.",
				"derde": [{"beeld": "stootblok#4", "ms": 900}, {"geluid": "klop"}, {"beeld": "stootblok#5", "ms": 900}, {"geluid": "tiktak"}, {"beeld": "stootblok#4", "ms": 1500}, {"beeld": "stootblok#0", "ms": 100}]},
			{"id": "wiel", "ding": "wiel", "geluid": "tjilp", "zin": "Dit wiel draait nooit. Daarom wonen wij hier.",
				"doet": [{"beeld": "wiel#1", "ms": 500}, {"beeld": "wiel#2", "ms": 260}, {"beeld": "wiel#1", "ms": 220}, {"beeld": "wiel#2", "ms": 900}, {"beeld": "wiel#1", "ms": 500}, {"beeld": "wiel#0", "ms": 100}],
				"derde_zin": "Zijn we er al?",
				"derde": [{"beeld": "wiel#3", "ms": 600}, {"schud": 1}, {"beeld": "wiel#4", "ms": 200}, {"beeld": "wiel#3", "ms": 200}, {"beeld": "wiel#4", "ms": 300}, {"geluid": "krak"}, {"beeld": "wiel#5", "ms": 1500}, {"geluid": "tjilp"}, {"beeld": "wiel#0", "ms": 100}]},
			# een mot die op het gordijn past, en er ook van leeft
			{"id": "gordijn", "ding": "gordijn", "geluid": "zwiep", "zin": "Sst! Ik pas op het gordijn.",
				"doet": [{"beeld": "gordijn#1", "ms": 160}, {"beeld": "gordijn#2", "ms": 600}, {"beeld": "gordijn#1", "ms": 160}, {"geluid": "vleugels"}, {"beeld": "gordijn#3", "ms": 400}, {"beeld": "gordijn#4", "ms": 200}, {"beeld": "gordijn#3", "ms": 1100}, {"beeld": "gordijn#0", "ms": 100}],
				"derde_zin": "Nu past het nog beter.",
				"derde": [{"beeld": "gordijn#3", "ms": 400}, {"geluid": "hap"}, {"beeld": "gordijn#5", "ms": 700}, {"geluid": "hik"}, {"schud": 1}, {"beeld": "gordijn#5", "ms": 1200}, {"beeld": "gordijn#0", "ms": 100}]},
			{"id": "mat", "ding": "mat", "geluid": "zwiep", "zin": "Voeten vegen. Ook de muis.",
				"doet": [{"beeld": "mat#1", "ms": 130}, {"beeld": "mat#2", "ms": 130}, {"beeld": "mat#1", "ms": 130}, {"deeltjes": "stof"}, {"beeld": "mat#2", "ms": 130}, {"beeld": "mat#1", "ms": 130}, {"geluid": "plof"}, {"beeld": "mat#0", "ms": 100}],
				"derde_zin": "Ik veeg zelf al, hoor!",
				"derde": [{"beeld": "mat#3", "ms": 500}, {"beeld": "mat#4", "ms": 600}, {"geluid": "veeg"}, {"beeld": "mat#5", "ms": 220}, {"beeld": "mat#4", "ms": 220}, {"deeltjes": "stof"}, {"beeld": "mat#5", "ms": 220}, {"beeld": "mat#4", "ms": 900}, {"beeld": "mat#3", "ms": 200}, {"beeld": "mat#0", "ms": 100}]},
			{"id": "bed", "ding": "bed", "geluid": "boing", "zin": "Boing! Ik ben een bed, geen trein.",
				"doet": [{"beeld": "bed#1", "ms": 120}, {"beeld": "bed#2", "ms": 160}, {"beeld": "bed#1", "ms": 140}, {"geluid": "boing"}, {"beeld": "bed#2", "ms": 160}, {"beeld": "bed#1", "ms": 120}, {"beeld": "bed#0", "ms": 100}],
				"derde": [{"beeld": "bed#1", "ms": 300}, {"geluid": "boing"}, {"beeld": "bed#3", "ms": 700}, {"schud": 3}, {"beeld": "bed#3", "ms": 1200}, {"geluid": "schuiffluit_neer"}, {"beeld": "bed#1", "ms": 200}, {"beeld": "bed#0", "ms": 100}]},
			{"id": "klompje", "ding": "klompje", "geluid": "klop", "zin": "Bezet! Dit is het bed van de muis.",
				"doet": [{"beeld": "klompje#1", "ms": 160}, {"beeld": "klompje#0", "ms": 160}, {"beeld": "klompje#1", "ms": 160}, {"beeld": "klompje#0", "ms": 700}],
				"derde_zin": "Ik huur de kleine kamer.",
				"derde": [{"geluid": "plop"}, {"beeld": "klompje#2", "ms": 700}, {"geluid": "piep"}, {"beeld": "klompje#3", "ms": 1700}, {"beeld": "klompje#2", "ms": 400}, {"beeld": "klompje#0", "ms": 100}]},
			{"id": "pijp", "ding": "pluim", "vlak": [108, 74, 30, 58], "geluid": "stoom", "zin": "Pff! Ik rook niet. Ik zucht.",
				"doet": [{"beeld": "wolk#0", "ms": 1100}, {"beeld": "wolk#2", "ms": 350}, {"beeld": "pluim#0", "ms": 100}],
				"derde": [{"beeld": "wolk#0", "ms": 500}, {"geluid": "poef"}, {"beeld": "wolk#1", "ms": 1900}, {"beeld": "wolk#2", "ms": 400}, {"beeld": "pluim#0", "ms": 100}]},
			{"id": "brievenbus", "ding": "brievenbus", "geluid": "klik",
				"doet": [{"beeld": "brievenbus#1", "ms": 140}, {"beeld": "brievenbus#2", "ms": 260}, {"beeld": "brievenbus#1", "ms": 140}, {"beeld": "brievenbus#0", "ms": 140}, {"beeld": "brievenbus#2", "ms": 500}, {"geluid": "klik"}, {"beeld": "brievenbus#0", "ms": 100}],
				"derde": [{"beeld": "brievenbus#2", "ms": 300}, {"geluid": "blad"}, {"beeld": "brievenbus#3", "ms": 1300}, {"deeltjes": "blad"}, {"beeld": "brievenbus#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_wagon", "x": 62, "z": 70, "y": 0, "achter": ""},
			{"id": "bij_stootblok", "x": 111, "z": 68, "y": 0, "achter": ""},
			{"id": "achter_bord", "x": 131, "z": 94, "y": 0, "achter": "bord_a"},
			{"id": "in_het_gras", "x": 111, "z": 110, "y": 0, "achter": ""},
			{"id": "bij_de_paal", "x": 118, "z": 66, "y": 0, "achter": ""},
			{"id": "op_de_trede", "x": 95, "z": 69, "y": 3, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	lucht("dag", 112, {"zon": Vector2i(204, 34), "maan": Vector2i(204, 30), "wolken": 0})
	wolk(60, 30, 44, 3)
	wolk(128, 16, 26, 6)
	wolk(250, 62, 30, 9)
	verte("heuvels/ver", 104, 26, {"nevel": 0.25, "zaad": 5})
	verte("heuvels/velden", 110, 20, {"zaad": 4, "schuif": 60, "nevel": 0.08})
	verte("bos", 113, 9, {"zaad": 3, "schuif": 20})
	# --- de grond: een wei, het spoor, het paadje en de stoep van oude bielzen
	grond("gras", 107, {"golf": 2.0})
	vlak(ovaal(60, 6, 60, 26).ruw(4.0), "gras/wei", {"rand": "gras", "rafel": 0.5})
	vlak(vak(-90, 47, 106, 69), "spoor", {"zaad": W[1], "rafel": 0.0})
	pad([[-6, 82], [30, 83], [58, 88]], 10)
	pad([[96, 100], [118, 84], [136, 78]], 9)
	vlak(vak(42, 71, 101, 103), "planken/steiger")
	vlak(vak(42, 102, 101, 104), "planken/donker")
	vlak(vak(100, 71, 102, 104), "planken/steiger", {"kleur": Palet.HOUT[2]})
	strooi(["klaver", "pol", "spriet_hoog", "klaver", "graspluim", "madelief_klein"], vak(-20, 48, 34, 70), 60, {"op": ["spoor"], "zaad": 21})
	strooi(["klaver", "pol", "spriet_hoog", "boterbloem"], vak(92, 47, 108, 70), 16, {"op": ["spoor"], "zaad": 22})
	strooi(["klaver", "pol", "spriet_hoog"], vak(34, 66, 92, 71), 14, {"zaad": 23})
	strooi(["spriet", "spriet_hoog", "pol", "graspluim"], overal(), 190, {"op": ["gras"], "zaad": 24})
	strooi(["madelief", "klaproos", "boterbloem", "korenbloem", "klaver"], overal(), 40, {"op": ["gras"], "groep": 4, "zaad": 25})
	zet("draadje", voxel(40, 121).x, voxel(40, 121).y, {"los": false, "schaduw": false, "blok": false, "d": 90})
	zet("stapelhout", 86, 138, {"p": {"maat": 0.8}, "los": false})
	# --- ver weg: het perron, waar het spoor naartoe loopt, en het reuzenrad
	var v := voxel(1, 148)
	zet("perronver", v.x, v.y, {"ver": true, "p": {"nacht": avond}})
	v = voxel(242, 74)
	ding("rad", "rad", v.x, v.y, 16, {"ver": true, "ms": 460})
	# --- achter de wagon: bomen en zonnebloemen
	zet("loofboom", 30, 24, {"p": {"zaad": 9, "maat": 0.86}, "los": false})
	zet("berk", 53, 24, {"p": {"zaad": 5, "maat": 0.78}, "los": false})
	zet("struik", 94, 33, {"p": {"zaad": 3, "maat": 0.8}, "los": false})
	zet("zonnebloemen", 100, 43, {"p": {"zaad": 2}, "los": false})
	# --- de wagon
	zet("wagonhuis", W[0], W[1], {"los": false})
	zet("wagondak", W[0], W[1], {"los": false, "d": 1})
	zet("trede", W[0], W[1], {"los": false, "d": 20})
	in_("raam", "raam", -18, -8, 15, 1, {"als": "raam_dag", "ster": [-10, -24]})
	for s in ["avond", "nacht", "sneeuw"]: beeldje("raam_" + s, "raam", {"stand": s})
	in_("gordijn", "gordijn", -18, -8, 15, 6, {"als": "gordijn", "lus": false, "d": 1})
	in_("plank", "plank", -29, -2, 26, 1, {"d": 1})
	in_("hoorntje", "hoorntje", -29, 6, 19, 3, {"als": "hoorntje", "lus": false, "d": 14})
	in_("bed", "bed", -19, -2, 8, 4, {"als": "bed", "lus": false, "d": 8})
	in_("spiegel", "spiegel", -4, -8, 8, 4, {"ms": 700, "d": 2})
	zet("haken", W[0] + 7, W[1] - 8, {"y": 8, "los": false, "d": 40, "blok": false, "schaduw": false})
	in_("klompje", "klompje", 13, 2, 8, 4, {"als": "klompje", "lus": false, "d": 6})
	in_("lamp", "binnenlamp", 2, 3, 31, 1, {"d": 8})
	in_("deur", "deur", 30, -1, 8, 1, {"als": "deur_goud", "d": 30, "p": {"nacht": avond}})
	for k in ["rood", "roze"]: beeldje("deur_" + k, "deur", {"kleur": k})
	in_("naambord", "naambord", 31, -1, 32, 3, {"ms": 900, "d": 34})
	beeldje("naambord_leeg", "naambord", {"leeg": true})
	in_("pijp", "pijp", -16, -7, 39, 3, {"als": "pijp", "lus": false, "d": 20})
	in_("pluim", "pluim", -16, -7, 51, 4, {"ms": 420, "d": 21})
	for k in 3: beeldje("wolk#%d" % k, "pluim", {"beeld": 4 + k})
	in_("wiel", "wiel", -22, 9, 4, 6, {"als": "wiel", "lus": false, "d": 4})
	# --- de stoep en wat eromheen staat
	ding("stootblok", "stootblok", 105, W[1], 6, {"als": "stootblok", "lus": false, "blok": [102, 47, 115, 70]})
	ding("mat", "mat", 92, 80, 6, {"als": "mat", "lus": false, "blok": false, "d": -12, "schaduw": false})
	ding("brievenbus", "brievenbusje", 47, 107, 4, {"als": "brievenbus", "lus": false})
	for q in [[123, 106], [130, 99], [137, 92], [144, 85]]:
		if q[0] == 123: ding("bord_a", "bordje", q[0], q[1], 1, {"als": "paaltje"})
		else: zet("bordje", q[0], q[1], {"p": {"nr": q[0]}, "los": false})
	for k in 3: beeldje("bord_a#%d" % k, "bordje", {"bord": true, "glans": k})
	ding("paal", "paal", 120, 60, 1, {"p": {"links": [-20, -44], "rechts": [20, 6], "zak": 5.0}})
	_schaduw_en_blok("paalvorm", 120, 60, {}, {})
	ding("hoopje", "hoopje", 127, 73, 5, {"als": "hoopje", "lus": false})
	for k in 4: beeldje("bladkring#%d" % k, "bladkring", {"beeld": k})
	beeldje("steen_buiten", "steen_buiten")
	beeldje("blikje_plank", "blikje")
	for k in 3: beeldje("klusser#%d" % k, "klusser", {"beeld": k, "r": 3})
	beeldje("snor", "plaksnor")
	beeldje("leeg", "niets")
	ding("vlinder", "vlinder", 112, 96, 2, {"y": 14, "ms": 190, "d": 30, "blok": false})
	vooraan("gras_voor", 58, 372, {"zaad": 3, "breed": 26, "bloem": Palet.ROOD[2]})
	vooraan("gras_voor", 228, 374, {"zaad": 8, "breed": 30, "bloem": Palet.GEEL[2]})
	# --- 's avonds: de lamp binnen, en het licht dat als een vlak op de stoep valt
	lichtje(W[0], W[1] - 2, 18, 74)
	lichtje(W[0] - 20, W[1], 16, 50)
	lichtje(70, 82, 0, 58)
	lichtje(W[0] + 32, W[1] + 2, 28, 46)
	_gloed("deur", "deur", {"nacht": true})
	_gloed("naambord", "naambord", {"beeld": 0, "aan": true})

## Iets in de wagon of eraan: x, z en y in de maten van de wagon.
func in_(id_: String, naam: String, x: float, z: float, y: float, n: int, opties := {}) -> void:
	ding(id_, naam, W[0] + x, W[1] + z, n, {"y": y, "blok": false, "schaduw": false}.merged(opties, true))

## Wat 's avonds licht geeft krijgt een eigen avondplaat.
func _gloed(ding_id: String, naam: String, p: Dictionary) -> void:
	for d in dingen:
		if d.id != ding_id: continue
		platen[d.plaat + "@avond"] = uitsnede(_plaat(naam, p), pixel(d.x, d.z, d.y))
		d["avond"] = d.plaat + "@avond"
