# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het marktplein van het dorp. Klinkers in kringen om de put, een straatje naar de molen, links de bakker, rechts de post,
## een kaaskraam en een hoedenkraam. Er is geen wind: de vlag hangt slap, de rook gaat recht omhoog, de molen staat stil.
## Van achter naar voren: lucht, heuvel met de molen, twee rijen gevels, de put, de kramen, de hoedenkar vooraan.

const PUT := [54, 60]
const TOP := 45                    ## hoogte van de piek van het putdak, in voxels

func gegevens() -> Dictionary:
	return {
		"naam": "De markt", "gebied": "dorp", "geluid": "markt", "avond": true,
		"vloer": [[4, 2], [62, 2], [84, 24], [130, 60], [172, 104], [140, 136], [104, 160], [60, 126], [34, 102], [4, 70]],
		"staan": {"speler": [101, 92, 2], "maatje": [97, 117, 0], "gast": [64, 91, 0]},
		"uitgangen": [
			{"id": "molen", "naar": "molen", "vlak": [146, 56, 38, 74], "loop": [12, 12], "richting": "achter"},
			{"id": "bakkerij", "naar": "bakkerij", "vlak": [82, 86, 36, 56], "loop": [9, 25], "richting": "deur"},
			{"id": "post", "naar": "post", "vlak": [186, 86, 36, 56], "loop": [26, 9], "richting": "deur"},
			{"id": "vijver", "naar": "vijver", "vlak": [234, 246, 36, 56], "loop": [112, 62], "richting": "rechts"},
			{"id": "kermis", "naar": "kermis", "vlak": [0, 222, 36, 54], "loop": [44, 104], "richting": "links"}],
		"grapjes": [
			{"id": "haan", "ding": "haan", "geluid": "zwiep",
				"doet": [{"beeld": "haan#1", "ms": 90}, {"beeld": "haan#2", "ms": 90}, {"beeld": "haan#3", "ms": 90}, {"beeld": "haan#0", "ms": 90},
					{"beeld": "haan#1", "ms": 130}, {"beeld": "haan#2", "ms": 170}, {"beeld": "haan#3", "ms": 230}, {"beeld": "haan#0", "ms": 100}, {"schud": 2}, {"deeltjes": "ster"}],
				# "derde" en "derde_zin": bij elke derde tik in plaats van "doet" en "zin"
				"derde_zin": "Nu even niet kijken!",
				"derde": [{"beeld": "haan#1", "ms": 70}, {"beeld": "haan#2", "ms": 70}, {"beeld": "haan#3", "ms": 70}, {"beeld": "haan#4", "ms": 500}, {"geluid": "toeter"},
					{"beeld": "haan#5", "ms": 900}, {"beeld": "haan#6", "ms": 300}, {"schud": 1}, {"beeld": "haan#7", "ms": 500}, {"geluid": "plop"}, {"beeld": "haan#8", "ms": 160},
					{"beeld": "haan#9", "ms": 120}, {"geluid": "krak"}, {"beeld": "haan#10", "ms": 500}, {"geluid": "piep"}, {"beeld": "haan#11", "ms": 1600}, {"beeld": "haan#0", "ms": 100}]},
			{"id": "put", "ding": "put", "geluid": "ketting", "zin": "Dag! Is dit de zee?",
				"doet": [{"beeld": "put#1", "ms": 260}, {"geluid": "plons"}, {"beeld": "put#2", "ms": 220}, {"beeld": "put#1", "ms": 240}, {"beeld": "put#3", "ms": 300}, {"geluid": "plop"},
					{"beeld": "put#4", "ms": 260}, {"beeld": "put#5", "ms": 260}, {"beeld": "put#4", "ms": 260}, {"beeld": "put#5", "ms": 500}, {"beeld": "put#3", "ms": 200}, {"beeld": "put#1", "ms": 260}, {"geluid": "plons"}, {"beeld": "put#2", "ms": 260}, {"beeld": "put#0", "ms": 100}]},
			{"id": "kaas", "ding": "kaas", "geluid": "giechel", "zin": "Sst! Wij zijn de gaten.",
				"doet": [{"beeld": "kaas#1", "ms": 500}, {"beeld": "kaas#2", "ms": 500}, {"beeld": "kaas#4", "ms": 600}, {"beeld": "kaas#3", "ms": 160}, {"beeld": "kaas#2", "ms": 700}, {"beeld": "kaas#3", "ms": 160}, {"beeld": "kaas#0", "ms": 100}]},
			{"id": "kar", "ding": "kar", "geluid": "rommel", "zin": "Staat deze hoed mij goed?",
				"doet": [{"schud": 2}, {"beeld": "kar#1", "ms": 350}, {"beeld": "kar#2", "ms": 900}, {"geluid": "plop"}, {"beeld": "kar#3", "ms": 900}, {"geluid": "plop"}, {"beeld": "kar#4", "ms": 900}, {"beeld": "kar#5", "ms": 500}, {"beeld": "kar#1", "ms": 250}, {"beeld": "kar#0", "ms": 100}]},
			{"id": "luik", "ding": "luik", "geluid": "klop", "zin": "Het is dag. Dus ik slaap!",
				"doet": [{"beeld": "luik#1", "ms": 350}, {"geluid": "knars"}, {"beeld": "luik#2", "ms": 600}, {"beeld": "luik#3", "ms": 700}, {"geluid": "gaap"}, {"beeld": "luik#4", "ms": 600}, {"beeld": "luik#2", "ms": 500}, {"geluid": "bonk"}, {"beeld": "luik#0", "ms": 100}, {"schud": 1}]},
			{"id": "brievenbus", "ding": "brievenbus", "geluid": "hap", "zin": "Mmm! Die brief was lekker.",
				"doet": [{"beeld": "brievenbus#1", "ms": 300}, {"beeld": "brievenbus#2", "ms": 400}, {"beeld": "brievenbus#3", "ms": 300}, {"beeld": "brievenbus#4", "ms": 250}, {"beeld": "brievenbus#1", "ms": 200}, {"beeld": "brievenbus#4", "ms": 500}, {"geluid": "hik"}, {"beeld": "brievenbus#5", "ms": 700}, {"beeld": "brievenbus#0", "ms": 100}]},
			{"id": "duif", "ding": "duif", "geluid": "vleugels",
				"doet": [{"beeld": "duif#3", "ms": 160}, {"beeld": "duif#4", "ms": 60}, {"schuif": [-26, -60], "ms": 420}, {"weg": true}, {"wacht": 700}, {"beeld": "duif#5", "ms": 60}, {"terug": true}, {"wacht": 900}, {"geluid": "hap"}, {"beeld": "duif#6", "ms": 700}, {"geluid": "hik"}, {"beeld": "duif#7", "ms": 180}, {"hop": 5}, {"beeld": "duif#6", "ms": 500}, {"beeld": "duif#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_put", "x": 70, "z": 66, "y": 0, "achter": ""},
			{"id": "bij_kaas", "x": 50, "z": 99, "y": 0, "achter": ""},
			{"id": "onder_bord", "x": 98, "z": 140, "y": 0, "achter": ""},
			{"id": "bij_hoeden", "x": 78, "z": 58, "y": 0, "achter": ""},
			{"id": "bij_kar", "x": 112, "z": 100, "y": 0, "achter": "kar"},
			{"id": "stoep_bakker", "x": 4, "z": 34, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(150, 112))
	# --- ver weg: tussen de gevels door zie je de heuvel met de molen
	lucht("dag", 112, {"zon": Vector2i(206, 22), "maan": Vector2i(150, 22)})
	wolk(112, 13, 40, 3)
	wolk(160, 48, 26, 6)
	verte("heuvels/ver", 104, 34, {"nevel": 0.2, "zaad": 6, "schuif": 30})
	verte("heuvels/velden", 108, 24, {"zaad": 3, "schuif": 130})
	verte("bos", 110, 9, {"zaad": 8, "schuif": 40})
	# --- de grond: klinkers, stoepen langs de gevels, het straatje
	grond("gras", 104)
	vlak(vak(0, 0, 400, 400), "eigen/plein")
	pad([[14, 14], [-4, -4], [-14, -18]], 19, "eigen/plein", {"rafel": 0.0, "ruw": 0.0})
	vlak(vak(0, 15, 8, 200), "eigen/stoep")
	vlak(vak(15, 0, 200, 8), "eigen/stoep")
	vlak(ovaal(136, 50, 30, 30).ruw(2.0), "gras", {"rand": "gras/kort", "rafel": 0.3})
	pad([[118, 66], [128, 52], [150, 36]], 13)
	strooi(["spriet", "pol", "madelief"], ovaal(136, 50, 30, 30), 24, {"op": ["gras"]})
	strooi(["confetti_r", "confetti_b", "confetti_y", "confetti_p"], ovaal(50, 112, 17, 17), 26, {"zaad": 4})
	na_grond(_molenpad)
	# --- gevels: links kijken ze naar rechtsonder, rechts naar linksonder
	var n := avond
	zet("gevel", 0, 63, {"los": false, "p": {"om": true, "breed": 28, "hoog": 38, "top": "tuit", "muur": Palet.LILA, "dak": Palet.DAKPAN, "luik": Palet.MINT, "nacht": n, "zaad": 4}})
	zet("gevel", 0, 43, {"los": false, "p": {"om": true, "breed": 20, "hoog": 45, "top": "klok", "muur": Palet.MINT, "dak": Palet.BLAUW, "luik": Palet.BLAUW, "soort": "uil", "nacht": n, "zaad": 3, "schoorsteen": true}})
	zet("gevel", 0, 16, {"los": false, "p": {"om": true, "breed": 27, "hoog": 46, "top": "trap", "muur": [Palet.GEEL[0], Palet.GEEL[0], Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "soort": "bakker", "nacht": n, "zaad": 2, "muis": 14}})
	zet("gevel", 16, 0, {"los": false, "p": {"breed": 30, "hoog": 43, "top": "trap", "muur": Palet.BAKSTEEN, "dak": Palet.LILA, "luik": Palet.BLAUW, "soort": "post", "nacht": n, "zaad": 5}})
	zet("gevel", 46, 0, {"los": false, "p": {"breed": 24, "hoog": 38, "top": "klok", "muur": Palet.PLEISTER, "dak": Palet.DAKPAN, "luik": Palet.MINT, "nacht": n, "zaad": 6}})
	# --- de slingers van de put naar de gevels
	zet("slinger", PUT[0], PUT[1], {"y": TOP, "d": 1, "los": false, "p": {"dx": -78, "dy": -52, "lampjes": n}})
	zet("slinger", PUT[0], PUT[1], {"y": TOP, "d": 1, "los": false, "p": {"dx": 104, "dy": -50, "lampjes": n}})
	# --- het plein
	ding("put", "marktput", PUT[0], PUT[1], 6, {"als": "put", "lus": false, "blok": [44, 50, 65, 71]})
	ding("haan", "haan", PUT[0], PUT[1], 12, {"y": TOP + 1, "d": 14, "lus": false, "blok": false, "schaduw": false})
	zet("kraam", 28, 84, {"p": {"om": true, "waar": "kaas", "rij": Palet.GEEL}})
	ding("kaas", "kazen", 29, 84, 5, {"als": "kaas", "y": 10, "d": 4, "lus": false, "p": {"om": true}, "blok": false, "schaduw": false})
	ding("kraam", "kraam", 88, 46, 1, {"p": {"waar": "hoeden", "rij": Palet.MINT}})
	ding("kar", "hoedenkar", 134, 96, 6, {"als": "kar", "lus": false})
	ding("feestbord", "feestbord", 88, 140, 1, {"p": {"om": true}})
	ding("ballonnen", "ballonnen", 88, 151, 4, {"y": 33, "d": 2, "ms": 480, "blok": false, "schaduw": false})     # hierlangs naar de kermis
	ding("brievenbus", "gulzig", 40, 6, 6, {"als": "brievenbus", "lus": false})
	ding("hoopje", "hoopje", 46, 92, 5, {"als": "hoopje", "lus": false})                # een rond hoopje met een gat erin; niemand zegt van wie. Het puft: hoopje#1 tot #3, hoopje#4 kijkt
	# --- aan de gevels
	ding("luik", "luiken", 2, 46, 5, {"als": "luik", "y": 29, "ver": true, "lus": false, "p": {"om": true, "luik": Palet.BLAUW}})
	ding("vlag", "vlag", 1, 18, 1, {"als": "vlag_slap", "y": 42, "d": 12, "blok": false, "schaduw": false})
	beeldje("vlag_slap", "vlag")                                      # zo heet de stand in het verhaal
	for k in 4: beeldje("vlag_wappert#%d" % k, "vlag", {"wind": k})
	# --- wat beweegt
	ding("duif", "duif", 21, 77, 3, {"y": 32, "d": 24, "ms": 420, "blok": false, "schaduw": false})
	for k in range(3, 8): beeldje("duif#%d" % k, "duif", {"beeld": k})
	ding("drup", "drup", PUT[0], PUT[1], 6, {"y": 16, "d": 1, "ms": 260})
	ding("rook", "rook", -8, 57, 4, {"y": 58, "ver": true, "ms": 300})
	ding("vlinder", "vlinder", 92, 50, 2, {"y": 22, "ms": 170, "d": 10})
	ding("molentje", "molentje", 5, -3, 1, {"y": 8, "ver": true})
	for k in 4: beeldje("molentje_draait#%d" % k, "molentje", {"beeld": k})
	# --- 's avonds
	lichtje(PUT[0], PUT[1], 20, 70)
	lichtje(4, 38, 14, 46)
	lichtje(30, 3, 12, 46)
	lichtje(28, 84, 22, 52)
	lichtje(88, 46, 22, 52)
	lichtje(46, 84, 0, 54)
	lichtje(88, 62, 0, 54)
	lichtje(70, 76, 0, 60)
	if not avond: _avondplaten()

## Het straatje loopt achter de gevels door als paadje de heuvel op, tot aan de deur van de molen.
func _molenpad() -> void:
	for y in range(96, 107):
		var t := (106.0 - y) / 10.0
		var midden := 160.0 + 6.0 * t + 4.0 * sin(t * PI)
		var half := lerpf(9.0, 2.5, sqrt(t))
		for x in range(roundi(midden - half), roundi(midden + half) + 1):
			punt(x, y, Palet.PLEISTER[3] if absf(x - midden) > half - 1.0 else Palet.PLEISTER[1].lerp(Palet.BAKSTEEN[0], 0.3))

## De losse dingen die in het licht staan krijgen ook een avondplaat, anders blijft de put blauw naast zijn eigen lampjes.
func _avondplaten() -> void:
	for d in dingen:
		if not d.id in ["put", "kaas", "kraam", "kar", "feestbord", "brievenbus", "haan", "luik"]: continue
		var naam: String = d.beeld[0]
		platen[naam + "@avond"] = uitsnede(platen[naam], pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
