# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het postkantoor van het dorp, waar Flap werkt. Van achter naar voren: de trap naar de zolder die ook de vakkenkast is,
## de slurper (een buizenpost met ogen), de deur naar de markt, een toren van pakjes; het loket; vooraan de kar vol brieven.
##
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").

func gegevens() -> Dictionary:
	return {
		"naam": "Het postkantoor", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[4, 54], [17, 54], [17, 30], [34, 26], [36, 6], [56, 6], [60, 20], [70, 30], [72, 52], [92, 52], [88, 76], [100, 100], [92, 112], [66, 104], [48, 100], [30, 88], [4, 66]],
		"staan": {"speler": [82, 86, 1], "maatje": [52, 78, 0], "gast": [56, 40, 3]},
		"uitgangen": [
			{"id": "markt", "naar": "markt", "vlak": [192, 106, 38, 84], "loop": [46, 9], "richting": "deur"},
			{"id": "zolder", "naar": "zolder", "vlak": [74, 6, 48, 76], "loop": [8, 58], "richting": "achter"}],
		"grapjes": [
			{"id": "slurper", "ding": "slurper", "geluid": "slurp", "zin": "Slurp! Nog een brief?",
				"doet": [{"beeld": "slurper#3", "ms": 260}, {"beeld": "slurper#4", "ms": 240}, {"beeld": "slurper#5", "ms": 200}, {"beeld": "slurper#6", "ms": 420}, {"geluid": "boer"}, {"hop": 3}, {"beeld": "slurper#6", "ms": 420}],
				"derde_zin": "Van wie is die broek?",
				"derde": [{"geluid": "gaap"}, {"beeld": "slurper#7", "ms": 520}, {"schud": 1}, {"beeld": "slurper#8", "ms": 620}, {"schud": 2}, {"geluid": "nies"}, {"beeld": "slurper#9", "ms": 170}, {"deeltjes": "stof"}, {"beeld": "slurper#10", "ms": 420}, {"beeld": "slurper#11", "ms": 700}, {"geluid": "giechel"}, {"beeld": "slurper#11", "ms": 700}, {"beeld": "slurper#12", "ms": 180}, {"beeld": "slurper#11", "ms": 700}, {"schud": 2}]},
			{"id": "vakkenkast", "ding": "vakkenkast", "vlak": [58, 92, 44, 108], "geluid": "ritsel", "zin": "Dit vakje is bezet!",
				"doet": [{"beeld": "vakkenkast#2", "ms": 420}, {"beeld": "vakkenkast#0", "ms": 160}, {"beeld": "vakkenkast#3", "ms": 420}, {"beeld": "vakkenkast#0", "ms": 160}, {"beeld": "vakkenkast#1", "ms": 350}, {"beeld": "vakkenkast#4", "ms": 220}, {"geluid": "vogel"}, {"beeld": "vakkenkast#5", "ms": 200}, {"beeld": "vakkenkast#6", "ms": 260}, {"beeld": "vakkenkast#5", "ms": 160}, {"beeld": "vakkenkast#6", "ms": 260}, {"beeld": "vakkenkast#5", "ms": 700}, {"beeld": "vakkenkast#4", "ms": 160}, {"beeld": "vakkenkast#7", "ms": 200}]},
			{"id": "pakje", "ding": "pakje", "geluid": "piep", "zin": "Mag ik er al uit?",
				"doet": [{"schud": 2}, {"beeld": "pakje#1", "ms": 450}, {"beeld": "pakje#2", "ms": 350}, {"beeld": "pakje#3", "ms": 700}, {"beeld": "pakje#4", "ms": 700}, {"beeld": "pakje#3", "ms": 400}, {"beeld": "pakje#2", "ms": 350}, {"beeld": "pakje#1", "ms": 300}, {"beeld": "pakje#0", "ms": 100}]},
			{"id": "stempel", "ding": "stempel", "geluid": "tik", "zin": "Kom terug, brief!",
				"doet": [{"beeld": "stempel#1", "ms": 260}, {"geluid": "stempel"}, {"beeld": "stempel#2", "ms": 260}, {"beeld": "stempel#3", "ms": 300}, {"geluid": "stempel"}, {"beeld": "stempel#4", "ms": 320}, {"beeld": "stempel#5", "ms": 900}, {"schud": 1}, {"beeld": "stempel#0", "ms": 100}]},
			{"id": "stok", "ding": "stok", "vlak": [180, 262, 44, 72], "geluid": "zoef",
				"doet": [{"hop": 8}, {"beeld": "stok#1", "schuif": [-34, -40], "ms": 110}, {"beeld": "stok#2", "schuif": [-36, -30], "ms": 110}, {"beeld": "stok#3", "schuif": [-36, -10], "ms": 110}, {"beeld": "stok#4", "schuif": [-26, 14], "ms": 110}, {"beeld": "stok#1", "schuif": [-4, 26], "ms": 110}, {"beeld": "stok#2", "schuif": [30, 26], "ms": 110}, {"beeld": "stok#3", "schuif": [40, 16], "ms": 110}, {"beeld": "stok#4", "schuif": [40, 4], "ms": 110}, {"beeld": "stok#1", "schuif": [26, -6], "ms": 110}, {"geluid": "bonk"}, {"beeld": "stok#0", "ms": 60}, {"schud": 2}, {"deeltjes": "ster"}]},
			{"id": "kar", "ding": "bootje", "vlak": [0, 268, 72, 74], "geluid": "papier",
				"doet": [{"beeld": "bootje#1", "ms": 260}, {"beeld": "bootje#2", "ms": 420}, {"beeld": "bootje#3", "ms": 360}, {"geluid": "scheepshoorn"}, {"beeld": "bootje#4", "ms": 420}, {"beeld": "bootje#3", "ms": 320}, {"beeld": "bootje#4", "ms": 420}, {"geluid": "bubbel"}, {"beeld": "bootje#5", "ms": 320}, {"beeld": "bootje#0", "ms": 100}]}],
		"verstop": [
			{"id": "op_de_trap", "x": 6, "z": 46, "y": 8, "achter": ""},
			{"id": "bij_de_slurper", "x": 37, "z": 15, "y": 0, "achter": ""},
			{"id": "voor_het_loket", "x": 80, "z": 53, "y": 0, "achter": ""},
			{"id": "op_het_loket", "x": 99, "z": 47, "y": 14, "achter": ""},
			{"id": "achter_de_kar", "x": 45, "z": 90, "y": 0, "achter": ""},
			{"id": "vooraan", "x": 97, "z": 98, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(118, 140))
	# --- buiten: door de deur en het ronde raam
	lucht("dag", 210)
	wolk(60, 74, 30, 4)
	verte("huizen/toren", 184, 46, {"zaad": 3, "schuif": 26})
	verte("eigen/plein", 196, 60)
	# --- de kamer
	kamer("eigen/muur", "eigen/vloer", {"plint": Palet.HOUT[4]})
	gat("x", 27, 51, 17, 17, {"vorm": "rond", "ruit": [2, 2], "lijst": Palet.HOUT[1]})
	gat("x", 2, 40, 13, 25, {"vorm": "boog", "lijst": Palet.HOUT[2], "achter": Color("#7D6878") if not avond else Palet.LICHT_D})
	gat("z", 39, 0, 15, 32, {"vorm": "boog", "lijst": Palet.BLAUW[3]})       # blauw, net als de deur op de markt
	na_grond(_licht_op_de_vloer)
	na_grond(_zolderdeur)
	# --- achterin
	zet("trapkast", 0, 0, {"blok": [0, 0, 13, 52], "los": false})
	var d := {}
	ding("vakkenkast", "duif", 0, 0, 8, {"als": "vakkenkast", "d": 62, "schaduw": false, "blok": false, "ms": 220})
	_in_rust("vakkenkast", [[0, 14], [1, 7], [7, 1], [1, 6], [7, 1], [1, 2]])
	zet("buis", 0, 0, {"ver": true})
	ding("koker", "koker", 0, 0, KOKERS + 1, {"ver": true, "ms": 70})
	dingen[-1].beeld = range(1, KOKERS + 1).map(func(k): return "koker#%d" % k)
	for _i in 22: dingen[-1].beeld.append("koker#0")
	ding("postbord", "postbord", 0, 45, 1, {"y": 25, "ver": true})
	ding("slurper", "slurper", 24, 8, 13, {"ms": 240})
	_in_rust("slurper", [[0, 9], [1, 1], [0, 6], [2, 7], [1, 1]])
	zet("toren", 78, 8, {"blok": [69, 0, 88, 15]})
	ding("pakje", "pakje", 78, 8, 5, {"y": 23, "d": 1, "lus": false, "blok": false})
	ding("torentop", "torentop", 78, 8, 3, {"d": 2, "blok": false, "ms": 640})
	dingen[-1].beeld = ["torentop#0", "torentop#1", "torentop#0", "torentop#2"]
	# --- het loket
	zet("loket", 78, 34)
	ding("stempel", "stempels", 80, 36, 6, {"als": "stempel", "y": 14, "d": 14, "lus": false})
	zet("loketlamp", 114, 40, {"y": 14, "d": 12, "p": {"draai": 1}})
	# --- van Flap
	for q in [[47, 12], [49, 22], [54, 31]]: zet("spoor", q[0], q[1], {"ver": true, "p": {"richting": 3}})
	zet("stokkenbak", 116, 74)
	ding("stok", "stok", 116, 74, 5, {"d": 1, "lus": false, "blok": false})
	beeldje("stok_leeg", "stokkenbak", {"leeg": true})                 # aflevering 2: hij nam ze allemaal mee; de bak zelf (vast_8) staat dan in erbij/post.gd onder WEG
	# --- vooraan
	zet("brievenkar", 73, 120)
	ding("bootje", "papierboot", 76, 117, 6, {"als": "bootje", "d": 12, "lus": false, "schaduw": false, "blok": false})
	vooraan("doos", 262, 374, {"maat": [22, 16, 18], "band": "blauw", "strik": true})
	# --- 's avonds
	lichtje(114, 40, 22, 100, Palet.VUUR)
	lichtje(4, 10, 44, 48, Palet.VUUR)
	lichtje(24, 20, 16, 48, Palet.VUUR)

const KOKERS := 15

## Laat een ding met rust: [[beeldje, zo lang], ...] in plaats van alle beeldjes achter elkaar.
func _in_rust(wie: String, rij: Array) -> void:
	for d in dingen:
		if d.id != wie: continue
		d.beeld = []
		for q in rij:
			for _i in q[1]: d.beeld.append("%s#%d" % [wie, q[0]])

## De zon valt door de deur naar binnen.
func _licht_op_de_vloer() -> void:
	if avond: return
	for y in h:
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var v := voxel(x, y)
			var mx := 46.5 - v.y * 0.10
			var af := absf(v.x - mx) - (7.0 + v.y * 0.05)
			if v.y > 34.0 or af > 0.0: continue
			var t := 0.55 if v.y < 24.0 and af < -1.5 else 0.32
			if v.y > 29.0 and (x + y) % 2: continue
			punt(x, y, Color("#FFF8DC"), t)

## Achter de deur boven aan de trap: een balk, een kist en wat zolderlicht.
func _zolderdeur() -> void:
	var diep := Art.rgb(Color("#7D6878") if not avond else Palet.LICHT_D)
	for y in range(0, 90):
		for x in range(70, 130):
			var i := y * b + x
			if _kl[i] != diep: continue
			var a := (o.x - 1 - x) / 2.0                         # langs de muur
			var hoog := (o.y + (o.x - 1 - x) / 2 - y) / 2.0 - 40.0   # boven de overloop
			if hoog < 3.0: punt(x, y, Color("#A98C82"))                       # de zoldervloer
			elif absf(hoog - 13.0 - (a - 4.0) * 0.8) < 1.1: punt(x, y, Color("#5F4E62"))    # een schuine balk
			elif hoog < 9.0 and a > 8.0: punt(x, y, Color("#94786F") if hoog < 8.0 else Color("#BB9C82"))   # een kist
			elif hoog > 13.0 + (a - 4.0) * 0.8: punt(x, y, Color("#6C586C"))
