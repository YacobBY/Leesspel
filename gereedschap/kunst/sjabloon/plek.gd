# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## SJABLOON voor een plek binnen. Kopieer de map:  cp -r sjabloon plekken/<id>   en bouw hem om.
## Een kale kamer met een raam, een deur, een lamp en vijf simpele grapjes; alles wat keur.sh wil zien zit erin.

func gegevens() -> Dictionary:
	return {
		"naam": "De kamer", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		# [x, z] in voxels. De kamerhoek is (0, 0); blijf 8 van de muren.
		"vloer": [[8, 8], [74, 8], [98, 34], [108, 60], [72, 98], [40, 84], [8, 74]],
		# [x, z, richting]: 0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder
		"staan": {"speler": [66, 66, 2], "maatje": [44, 74, 0], "gast": [44, 30, 3]},
		"uitgangen": [{"id": "deur", "naar": "", "vlak": [44, 116, 40, 74], "loop": [11, 32], "richting": "deur"}],
		"grapjes": [
			{"id": "bal", "ding": "bal", "geluid": "boing", "doet": [{"hop": 14}, {"hop": 7}, {"schuif": [6, 3], "ms": 300}, {"terug": true}]},
			{"id": "vaas", "ding": "bloemen", "geluid": "tik", "doet": [{"schud": 2}, {"deeltjes": "blad"}]},
			{"id": "kist", "ding": "kist", "geluid": "klop", "zin": "Klop, klop! Wie is daar?", "doet": [{"schud": 3}, {"wacht": 200}, {"schud": 3}, {"deeltjes": "stof"}]},
			{"id": "raam", "vlak": [150, 84, 58, 56], "geluid": "wind", "doet": [{"geluid": "wind"}, {"deeltjes": "blad"}]},
			{"id": "klok", "ding": "klok", "geluid": "tik", "doet": [{"beeld": "klok#1", "ms": 400}, {"beeld": "klok#0", "ms": 400}, {"deeltjes": "noot"}]}],
		"verstop": [
			{"id": "achter_kist", "x": 26, "z": 82, "y": 0, "achter": "kist"},
			{"id": "kleed", "x": 54, "z": 48, "y": 0, "achter": ""},
			{"id": "hoek", "x": 14, "z": 14, "y": 0, "achter": ""},
			{"id": "bij_tafel", "x": 76, "z": 50, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(128, 150))              # de hoek van de kamer staat op pixel (128, 150)
	# wat je door raam en deur ziet: gewoon lucht en verte
	lucht("dag", 150)
	verte("heuvels", 150, 40)
	verte("veld", 200, 50)
	# muren, vloer, gaten
	kamer("pleister", "planken", {"kleur": Palet.MINT[1], "lambri": "planken/wit", "lambrihoog": 14, "plint": Palet.HOUT[3]})
	gat("x", 23, 0, 16, 30, {"vorm": "boog"})
	gat("z", 13, 20, 24, 20, {"ruit": [2, 2], "lijst": Palet.WITHOUT[1]})
	vlak(ovaal(52, 50, 22, 22), "tapijt", {"kleur": Palet.LILA[1], "rand": "tapijt/ruit", "randbreed": 3.0})
	# spullen: zet() = vast, ding() = beweegt of is aan te tikken
	zet("lamp" if not avond else "lampaan", 78, 36, {"y": 14, "d": 2})
	zet("kast", 58, 7)
	zet("keukentafel", 76, 36)
	ding("kist", "kist", 16, 72)
	ding("bal", "bal", 62, 88)
	ding("bloemen", "bloemen", 72, 40, 1, {"y": 12, "d": 20})
	ding("klok", "klok_slinger", 2, 56, 2, {"y": 34, "ver": true, "als": "klok", "ms": 600})
	lichtje(78, 36, 20, 84)
