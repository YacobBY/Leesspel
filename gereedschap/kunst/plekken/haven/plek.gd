# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De haven: een houten kade die schuin door het beeld loopt, de boot van schipper Roest met zijn roestbruine zeil, een kraan, en ver weg
## de vuurtoren op de kaap. Van achter naar voren: lucht, zee, kaap, strekdam, havenwater met het eilandje, boot, kade, water vooraan.
const Water := preload("res://texturen/water.gd")
const Zee := preload("res://texturen/zee.gd")

func gegevens() -> Dictionary:
	return {
		"naam": "De haven", "gebied": "water", "geluid": "zee", "avond": true,
		"vloer": [[47, 40], [66, 22], [96, 22], [113, 40], [113, 100], [104, 150], [70, 150], [47, 118]],
		"staan": {"speler": [88, 92, 0], "maatje": [88, 117, 0], "gast": [72, 52, 3], "gast2": [60, 82, 0]},
		"uitgangen": [
			{"id": "vijver", "naar": "vijver", "vlak": [0, 262, 34, 86], "loop": [74, 120], "richting": "links"},
			{"id": "strand", "naar": "strand", "vlak": [236, 186, 34, 72], "loop": [93, 38], "richting": "rechts"}],
		# "derde" en "derde_zin": bij elke derde tik in plaats van "doet" en "zin"
		"grapjes": [
			# de raampjes van het hok zijn ogen: de boot wordt wakker, kijkt rond, en toetert
			{"id": "boot", "ding": "bootogen", "vlak": [22, 56, 78, 150], "geluid": "toet",
				"doet": [{"beeld": "bootogen#1", "ms": 260}, {"beeld": "bootogen#2", "ms": 700}, {"beeld": "bootogen#1", "ms": 130}, {"beeld": "bootogen#3", "ms": 700}, {"beeld": "bootogen#1", "ms": 130}, {"geluid": "toet"}, {"beeld": "bootogen#4", "ms": 500},
					{"geluid": "plons"}, {"deeltjes": "druppel"}, {"beeld": "bootogen#1", "ms": 420}, {"beeld": "bootogen#0", "ms": 100}]},
			# hij schrikt zich een hoedje en maakt een rondje boven zee
			{"id": "meeuw", "ding": "meeuw", "geluid": "krijs", "zin": "Hé, dit is mijn kraan!",
				"doet": [{"beeld": "meeuw#2", "ms": 420}, {"hop": 4}, {"beeld": "meeuw#3", "schuif": [-8, -14], "ms": 170}, {"beeld": "meeuw#4", "schuif": [-14, -10], "ms": 170},
					{"beeld": "meeuw#3", "schuif": [-18, -6], "ms": 190}, {"beeld": "meeuw#4", "schuif": [-20, 0], "ms": 190}, {"beeld": "meeuw#3", "schuif": [-14, 8], "ms": 190},
					{"beeld": "meeuw#4", "schuif": [4, 8], "ms": 190}, {"beeld": "meeuw#3", "schuif": [22, 2], "ms": 200}, {"beeld": "meeuw#4", "schuif": [24, -4], "ms": 200},
					{"beeld": "meeuw#3", "schuif": [18, 2], "ms": 180}, {"terug": true}, {"beeld": "meeuw#0", "ms": 260}, {"beeld": "meeuw#1", "ms": 500}, {"beeld": "meeuw#0", "ms": 100}]},
			# hij vist een sok op; de derde keer komt de baas van die sok mee
			{"id": "kraan", "ding": "haak", "vlak": [192, 104, 78, 74], "geluid": "kraak",
				"doet": [{"beeld": "haak#1", "ms": 300}, {"geluid": "plons"}, {"beeld": "haak#2", "ms": 800}, {"geluid": "kraak"}, {"beeld": "haak#3", "ms": 300}, {"deeltjes": "druppel"},
					{"schud": 2}, {"wacht": 900}, {"beeld": "haak#1", "ms": 250}, {"beeld": "haak#0", "ms": 100}],
				"derde_zin": "Ho, dat is mijn sok!",
				"derde": [{"beeld": "haak#1", "ms": 300}, {"geluid": "plons"}, {"beeld": "haak#2", "ms": 900}, {"geluid": "kraak"}, {"beeld": "haak#4", "ms": 500}, {"deeltjes": "druppel"},
					{"beeld": "haak#5", "ms": 350}, {"beeld": "haak#4", "ms": 250}, {"beeld": "haak#5", "ms": 350}, {"geluid": "giechel"}, {"beeld": "haak#4", "ms": 250}, {"beeld": "haak#5", "ms": 600},
					{"beeld": "haak#1", "ms": 200}, {"geluid": "plons"}, {"beeld": "haak#2", "ms": 600}, {"beeld": "haak#0", "ms": 100}]},
			# de ton krijgt pootjes en wandelt weg
			{"id": "ton", "ding": "ton", "geluid": "klop", "zin": "Ik ben maar een ton, hoor!",
				"doet": [{"schud": 2}, {"wacht": 200}, {"beeld": "ton#1", "ms": 600}, {"geluid": "trippel"},
					{"beeld": "ton#2", "schuif": [-8, -4], "ms": 130}, {"beeld": "ton#1", "schuif": [-8, -4], "ms": 130}, {"beeld": "ton#2", "schuif": [-8, -4], "ms": 130}, {"beeld": "ton#1", "schuif": [-8, -4], "ms": 130},
					{"wacht": 500}, {"geluid": "trippel"},
					{"beeld": "ton#2", "schuif": [8, 4], "ms": 130}, {"beeld": "ton#1", "schuif": [8, 4], "ms": 130}, {"beeld": "ton#2", "schuif": [8, 4], "ms": 130}, {"beeld": "ton#1", "schuif": [8, 4], "ms": 130},
					{"geluid": "klop"}, {"beeld": "ton#0", "ms": 60}, {"deeltjes": "stof"}]},
			# een eilandje dat water spuit? De derde keer blijkt wat het is
			{"id": "eiland", "ding": "eiland", "geluid": "pruttel",
				"doet": [{"schud": 1}, {"beeld": "eiland#1", "ms": 260}, {"geluid": "plons"}, {"beeld": "eiland#2", "ms": 650}, {"beeld": "eiland#1", "ms": 200}, {"beeld": "eiland#0", "ms": 100}, {"deeltjes": "druppel"}],
				"derde_zin": "Dag! Ik ben geen eiland.",
				"derde": [{"schud": 2}, {"geluid": "plons"}, {"beeld": "eiland#3", "ms": 700}, {"deeltjes": "druppel"}, {"beeld": "eiland#4", "ms": 450}, {"geluid": "zingt"}, {"beeld": "eiland#3", "ms": 250},
					{"beeld": "eiland#4", "ms": 450}, {"deeltjes": "hart"}, {"beeld": "eiland#3", "ms": 250}, {"beeld": "eiland#4", "ms": 900}, {"beeld": "eiland#3", "ms": 250}, {"geluid": "plons"}, {"beeld": "eiland#0", "ms": 100}]},
			# het licht zwaait rond, en er zwaait iemand terug
			{"id": "vuurtoren", "ding": "vuurlicht", "vlak": [158, 34, 32, 72], "geluid": "misthoorn",
				"doet": [{"beeld": "vuurlicht#1", "ms": 320}, {"beeld": "vuurlicht#2", "ms": 320}, {"beeld": "vuurlicht#3", "ms": 320}, {"beeld": "vuurlicht#2", "ms": 320}, {"beeld": "vuurlicht#1", "ms": 320},
					{"beeld": "vuurlicht#2", "ms": 320}, {"beeld": "vuurlicht#3", "ms": 320}, {"beeld": "vuurlicht#2", "ms": 320}, {"beeld": "vuurlicht#0", "ms": 100}]},
			# de onderbroek danst
			{"id": "was", "ding": "was", "geluid": "muziek",
				"doet": [{"beeld": "was#1", "ms": 220}, {"beeld": "was#2", "ms": 220}, {"deeltjes": "noot"}, {"beeld": "was#1", "ms": 220}, {"beeld": "was#2", "ms": 220}, {"beeld": "was#3", "ms": 420},
					{"beeld": "was#0", "ms": 160}, {"beeld": "was#3", "ms": 420}, {"deeltjes": "noot"}, {"beeld": "was#1", "ms": 220}, {"beeld": "was#2", "ms": 220}, {"beeld": "was#0", "ms": 100}]},
			# het sterke verhaal van de schipper is waar: in de laars woont een vis, en hij betaalt huur
			{"id": "laars", "ding": "laars", "geluid": "plop", "zin": "Bezet! Ik woon hier.",
				"doet": [{"schud": 1}, {"beeld": "laars#1", "ms": 550}, {"geluid": "plop"}, {"beeld": "laars#2", "ms": 1100}, {"beeld": "laars#1", "ms": 250}, {"beeld": "laars#0", "ms": 100}],
				"derde_zin": "Hier is de huur, schipper!",
				"derde": [{"beeld": "laars#1", "ms": 250}, {"beeld": "laars#2", "ms": 350}, {"geluid": "plop"}, {"beeld": "laars#3", "ms": 500}, {"deeltjes": "ster"}, {"hop": 5}, {"hop": 3}, {"wacht": 900},
					{"beeld": "laars#2", "ms": 250}, {"beeld": "laars#1", "ms": 200}, {"beeld": "laars#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_paal", "x": 56, "z": 40, "y": 0, "achter": ""},
			{"id": "bij_kraan", "x": 72, "z": 25, "y": 0, "achter": ""},
			{"id": "bij_net", "x": 60, "z": 84, "y": 0, "achter": ""},
			{"id": "bij_ton", "x": 101, "z": 62, "y": 0, "achter": ""},
			{"id": "bij_laars", "x": 108, "z": 110, "y": 0, "achter": ""},
			{"id": "op_het_pad", "x": 100, "z": 138, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg
	lucht("dag", 98, {"zon": Vector2i(132, 28), "maan": Vector2i(132, 28)})
	wolk(222, 30, 44, 3)
	wolk(18, 40, 34, 5)
	verte("zee", 124, 28, {"zaad": 3})
	verte("eigen/kaap", 117, 90, {"nevel": 0.06})
	# --- water en kade
	grond("water/zee", 117)
	water(overal(), {"soort": "water/zee", "diep": 10, "oever": ""})
	water(vak(118, -400, 800, 800), {"soort": "water/zee", "diep": 20, "oever": ""})      # vooraan staat de kade hoger op zijn palen
	_kade(vak(40, 12, 120, 400))
	vlak(vak(20, 126, 121, 400).ruw(3.0), "gras", {"rand": "zand", "randbreed": 2.5, "rafel": 0.5})
	pad([[84, 122], [92, 136], [90, 180]], 24, "aarde/pad")
	strooi(["spriet", "pol", "helm"], vak(20, 128, 118, 400), 40, {"op": ["gras"]})
	strooi(["madelief", "boterbloem", "klokje"], vak(20, 130, 118, 400), 9, {"op": ["gras"], "groep": 3})
	strooi(["schelp_wit", "kiezel", "schelp"], vak(20, 118, 118, 400), 9, {"op": ["zand", "aarde"]})
	Water.beweeg(self, {"soort": "zee", "dicht": 12, "ms": 520})
	_vast()
	_los()
	vooraan("gras_voor", -16, 367, {"zaad": 2, "breed": 24, "bloem": Palet.GEEL[1]})

## De kade ligt op het water: maak het water daar weer dicht en leg er planken op.
func _kade(g: Gebied) -> void:
	var dek := _stof("eigen/kade")
	var zij := _stof("eigen/palen")
	_elke(g, 12.0, func(i: int, a: float, x: int, _z: int) -> void:
		if a >= 0.0:
			_oev[i] = clampi(int(a * 4.0) + (1 if x < 100 else 7), 1, 48)          # langs de kade is het water lichter, met een randje schuim
			return
		_mt[i] = dek
		_hg[i] = 0
		_oev[i] = 0
		_zy[i] = zij)

func _vast() -> void:
	zet("kraan", 57, 20)
	zet("havenbord", 57, 107, {"los": true})
	zet("meerpaal", 45, 42, {"p": {"hoog": 9}})
	zet("tros", 45, 42, {"p": {"van": [-4, -12], "naar": [-34, -30], "zak": 9.0}, "blok": false, "los": true, "d": 1})
	zet("loopplank", 46, 64, {"blok": false, "los": true, "p": {"lang": 16, "op": 4}})
	zet("nethoop", 49, 80, {"blok": [42, 72, 56, 92]})
	zet("viskrat", 111, 77)

func _los() -> void:
	_boot()
	ding("bootogen", "bootogen", 21, 49, 5, {"lus": false, "y": -7, "d": 1, "blok": false, "schaduw": false})
	ding("was", "was", 22, 21, 4, {"lus": false, "y": 14, "d": 30, "blok": false})
	ding("rook", "rook", 18, 61, 6, {"y": 17, "ms": 420, "d": -20, "blok": false})
	ding("meeuw", "meeuw", 63, 14, 5, {"lus": false, "y": 38, "d": 9, "blok": false, "schaduw": false})
	dingen[-1].beeld = ["meeuw#0", "meeuw#0", "meeuw#0", "meeuw#0", "meeuw#1", "meeuw#1"]       # af en toe kijkt hij om
	dingen[-1].ms = 750
	dingen[-1].lus = true
	ding("haak", "haak", 67, 10, 6, {"lus": false, "y": 34, "d": 6, "blok": false})
	ding("ton", "tonpoot", 112, 59, 3, {"als": "ton", "lus": false})
	ding("laars", "laars", 111, 95, 4, {"lus": false})
	ding("eiland", "walvis", 23, 8, 5, {"als": "eiland", "lus": false, "y": -5, "blok": false, "schaduw": false})
	ding("boei", "boei", 131, 84, 1, {"y": -11, "deint": 1, "ms": 420, "blok": false, "spiegel": false})
	var l := voxel(TOREN, 53)
	ding("vuurlicht", "vuurlicht", l.x, l.y, 4, {"lus": false, "ver": true})
	var w := voxel(210, 54)
	ding("vogel", "vogel", w.x, w.y, 12, {"ver": true, "ms": 260})
	lichtje(61, 20, 23, 44)
	lichtje(68, 108, 28, 58)
	lichtjes.append([Vector2i(TOREN, 53), 30, Palet.LICHT_D])

const TOREN := 174

## Het verhaal kent het bord als "havenbord"; met zet() krijgt het vanzelf ook een avondplaat, dus alleen de naam moet nog goed.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	for d in dingen:
		if d.plaat.begins_with("havenbord"): d.id = "havenbord"

## De boot: boot_slap (het zeil hangt) en boot_bol (er is wind), elk 4 beeldjes die dobberen. Zonder nummer = het eerste beeldje.
func _boot() -> void:
	const X := 21.0
	const Z := 49.0
	ding("boot", "vissersboot", X, Z, 1, {"als": "boot_slap", "p": {"zeil": "slap"}, "y": -7, "blok": false, "schaduw": false, "spiegel": true})
	var slap: Art.Plaat = platen["boot_slap#0"]
	var gang := [0, 1, 0, -1]
	for k in 4:
		platen["boot_slap#%d" % k] = Art.Plaat.new(slap.img, slap.dx, slap.dy + gang[k])
		var q := _plaat("vissersboot", {"zeil": "bol", "beeld": k})
		platen["boot_bol#%d" % k] = Art.Plaat.new(q.img, q.dx, q.dy + gang[k])
	platen["boot_slap"] = slap
	platen["boot_bol"] = platen["boot_bol#0"]
	var d: Dictionary = dingen[-1]
	d.beeld = ["boot_slap#0", "boot_slap#1", "boot_slap#2", "boot_slap#3"]
	d.ms = 520
	d.lus = true
