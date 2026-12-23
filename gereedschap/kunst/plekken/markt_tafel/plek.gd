# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt na de storm (aflevering 2). Alle kramen zijn omgewaaid en Oma Dons schoof ze aan elkaar: een lange tafel dwars over het plein, van links voor
## naar rechts achter, met de put er middenin als soeppan. Dezelfde gevels, put en haan als plekken/markt; al het andere is anders.
## Van achter naar voren: lucht, heuvels met de molen, de gevels, Dons, de tafel, de stoelen, het bord van Dons.
## Wat komt en gaat (de stoelen, de boot, de hoed, de snoeren, de das, de broden) is een los ding zonder schaduw in de grond.

const PUT := [47, 57]
const TOP := 45                    ## hoogte van de piek van het putdak, in voxels
const STOEL := 68                  ## x van de rij stoelen langs de voorkant

func gegevens() -> Dictionary:
	return {
		"naam": "De markt", "gebied": "dorp", "geluid": "markt", "avond": true,
		"vloer": [[4, 2], [44, 2], [58, 3], [74, 6], [132, 62], [150, 90], [136, 112], [112, 140], [86, 150], [62, 136], [30, 114], [12, 88], [4, 74]],
		"staan": {"speler": [104, 94, 2], "maatje": [110, 118, 0], "gast": [20, 66, 0], "deur": [9, 40, 0],
			"tafel_jij": [91, 132, 0], "tafel_1": [STOEL, 105, 0], "tafel_2": [STOEL, 78, 3], "tafel_3": [STOEL, 51, 3], "hoed": [STOEL, 24, 3], "tafel_dons": [20, 66, 0]},
		"eigen_zit": ["deur", "tafel_jij", "tafel_1", "tafel_2", "tafel_3", "hoed", "tafel_dons"],
		"bij": {"gast": [82, 106], "deur": [78, 92]},                 # Dons en Bol staan achter de tafel: het kind praat eroverheen
		"uitgangen": [
			{"id": "boomhut", "naar": "boomhut_lijn", "vlak": [148, 88, 34, 48], "loop": [14, 9], "richting": "achter"},
			{"id": "haven", "naar": "haven_kade", "vlak": [234, 262, 36, 56], "loop": [116, 64], "richting": "rechts"},
			{"id": "tent", "naar": "tent", "vlak": [0, 192, 36, 52], "loop": [30, 98], "richting": "links"},
			{"id": "heg", "naar": "heg", "vlak": [186, 324, 62, 36], "loop": [121, 87], "richting": "voor"}],
		"grapjes": [
			{"id": "haan", "ding": "haan", "geluid": "zwiep", "zin": "Ik wijs waar de wind was. Dat weet ik zeker.",
				"doet": [{"beeld": "haan#1", "ms": 120}, {"beeld": "haan#2", "ms": 160}, {"beeld": "haan#3", "ms": 160}, {"beeld": "haan#0", "ms": 300}, {"schud": 2}],
				"derde_zin": "Draai mij niet om! Zo klopt het.",
				"derde": [{"beeld": "haan#1", "ms": 90}, {"beeld": "haan#2", "ms": 900}, {"geluid": "toeter"}, {"beeld": "haan#3", "ms": 90}, {"beeld": "haan#0", "ms": 90}, {"beeld": "haan#1", "ms": 90}, {"beeld": "haan#2", "ms": 90}, {"beeld": "haan#3", "ms": 90}, {"beeld": "haan#0", "ms": 100}, {"deeltjes": "ster"}]},
			{"id": "put", "ding": "put", "geluid": "plop", "zin": "Blub! Ik ben nu een pan. Wie roert er?",
				"doet": [{"beeld": "put#1", "ms": 260}, {"beeld": "put#2", "ms": 340}, {"geluid": "plop"}, {"beeld": "put#3", "ms": 220}, {"beeld": "put#1", "ms": 240}, {"beeld": "put#2", "ms": 300}, {"geluid": "plop"}, {"beeld": "put#3", "ms": 220}, {"beeld": "put#0", "ms": 100}],
				"derde_zin": "Ik roer al. Met acht lepels.",
				"derde": [{"beeld": "put#1", "ms": 260}, {"beeld": "put#4", "ms": 500}, {"geluid": "plons"}, {"beeld": "put#5", "ms": 300}, {"beeld": "put#6", "ms": 300}, {"beeld": "put#5", "ms": 300}, {"beeld": "put#6", "ms": 300}, {"beeld": "put#5", "ms": 300}, {"beeld": "put#6", "ms": 600}, {"beeld": "put#4", "ms": 300}, {"geluid": "plop"}, {"beeld": "put#3", "ms": 220}, {"beeld": "put#0", "ms": 100}]},
			{"id": "kleed", "ding": "kleed", "geluid": "zwiep", "zin": "Ik was een dak. Nu ben ik een kleed.",
				"doet": [{"beeld": "kleed#1", "ms": 220}, {"beeld": "kleed#2", "ms": 500}, {"beeld": "kleed#1", "ms": 200}, {"beeld": "kleed#0", "ms": 160}, {"beeld": "kleed#1", "ms": 220}, {"beeld": "kleed#0", "ms": 100}],
				"derde_zin": "Sst! Het is dag. Ik slaap onder het kleed.",
				"derde": [{"beeld": "kleed#1", "ms": 220}, {"beeld": "kleed#3", "ms": 900}, {"beeld": "kleed#4", "ms": 900}, {"geluid": "gaap"}, {"beeld": "kleed#5", "ms": 700}, {"beeld": "kleed#3", "ms": 700}, {"beeld": "kleed#1", "ms": 200}, {"beeld": "kleed#0", "ms": 100}]},
			{"id": "kaas", "ding": "kaas", "geluid": "giechel", "zin": "Sst! Wij zijn de gaten. Het tocht hier.",
				"doet": [{"beeld": "kaas#1", "ms": 500}, {"beeld": "kaas#2", "ms": 500}, {"beeld": "kaas#4", "ms": 600}, {"beeld": "kaas#3", "ms": 160}, {"beeld": "kaas#2", "ms": 700}, {"beeld": "kaas#3", "ms": 160}, {"beeld": "kaas#0", "ms": 100}]},
			{"id": "kraam_om", "ding": "kraam_om", "vlak": [168, 112, 57, 102], "geluid": "knars", "zin": "Ik sta op mijn kop. Zo draag ik beter.",
				"doet": [{"schud": 2}, {"beeld": "kraam_om#1", "ms": 220}, {"beeld": "kraam_om#0", "ms": 200}],
				"derde_zin": "Alles is nu boven. Ook mijn voeten.",
				"derde": [{"beeld": "kraam_om#3", "ms": 260}, {"beeld": "kraam_om#4", "ms": 260}, {"beeld": "kraam_om#3", "ms": 260}, {"beeld": "kraam_om#4", "ms": 260}, {"beeld": "kraam_om#3", "ms": 260}, {"beeld": "kraam_om#4", "ms": 500}, {"beeld": "kraam_om#0", "ms": 100}]},
			{"id": "stok_stoel", "ding": "stok_stoel", "geluid": "klop", "zin": "Ik ben een stoel. Vraag maar aan Flap.",
				"doet": [{"beeld": "stok_stoel#1", "ms": 160}, {"beeld": "stok_stoel#0", "ms": 160}, {"beeld": "stok_stoel#1", "ms": 160}, {"beeld": "stok_stoel#0", "ms": 100}],
				"derde_zin": "Tok tok. Zit hier al iemand?",
				"derde": [{"geluid": "vleugels"}, {"beeld": "stok_stoel#2", "ms": 500}, {"geluid": "klop"}, {"beeld": "stok_stoel#3", "ms": 110}, {"beeld": "stok_stoel#2", "ms": 110}, {"beeld": "stok_stoel#3", "ms": 110}, {"beeld": "stok_stoel#2", "ms": 500}, {"geluid": "klop"}, {"beeld": "stok_stoel#3", "ms": 110}, {"beeld": "stok_stoel#2", "ms": 110}, {"beeld": "stok_stoel#3", "ms": 110}, {"beeld": "stok_stoel#2", "ms": 700}, {"geluid": "vleugels"}, {"beeld": "stok_stoel#0", "ms": 100}]},
			{"id": "brievenbus", "ding": "brievenbus", "geluid": "hap", "zin": "Mmm! Een blad. Net een brief, maar bruin.",
				"doet": [{"beeld": "brievenbus#1", "ms": 300}, {"beeld": "brievenbus#2", "ms": 400}, {"beeld": "brievenbus#3", "ms": 400}, {"beeld": "brievenbus#4", "ms": 250}, {"beeld": "brievenbus#1", "ms": 200}, {"beeld": "brievenbus#4", "ms": 500}, {"geluid": "hik"}, {"beeld": "brievenbus#5", "ms": 700}, {"beeld": "brievenbus#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_de_tafel", "x": 61, "z": 88, "y": 0, "achter": ""},
			{"id": "bij_het_bord", "x": 82, "z": 128, "y": 0, "achter": ""},
			{"id": "achter_de_brievenbus", "x": 57, "z": 7, "y": 0, "achter": "brievenbus"},
			{"id": "bij_de_wielen", "x": 57, "z": 110, "y": 0, "achter": ""},
			{"id": "stoep_bakker", "x": 5, "z": 60, "y": 0, "achter": ""},
			{"id": "onder_het_kleed", "x": 61, "z": 37, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	# deze plek is er alleen in de herfst: de plaat zelf is meteen herfst (jaargetijden.gd zegt dat er geen andere zijn)
	if Jaar.nu == "": Jaar.zet("herfst", "res://plekken/markt_tafel")
	maat(270, 360, Vector2i(150, 112))
	_storm()
	verte("heuvels/ver", 104, 34, {"nevel": 0.25, "zaad": 6, "schuif": 30})
	verte("heuvels/velden", 108, 24, {"zaad": 3, "schuif": 130})
	verte("bos", 110, 11, {"zaad": 8, "schuif": 40})
	grond("gras", 104)
	vlak(vak(0, 0, 400, 400), "eigen/keien")
	pad([[12, 12], [-4, -5], [-12, -22]], 15, "aarde/pad", {"rafel": 0.4})
	vlak(vak(0, 19, 8, 200), "eigen/stoep")
	vlak(vak(15, 0, 200, 8), "eigen/stoep")
	var plas := samen(ovaal(113, 80, 8, 6).ruw(3.0), ovaal(119, 74, 6, 6).ruw(3.0))
	vlak(plas, "eigen/plas", {"rand": "eigen/nat", "randbreed": 2.2, "rafel": 0.2})
	# blad: opgewaaid tegen de stoepen, en in banen over het plein
	vlak(strook([[9, 14], [10, 60], [9, 120]], 5).ruw(3.0), "eigen/blad", {"rafel": 0.9})
	vlak(strook([[22, 9], [50, 9], [90, 9]], 5).ruw(3.0), "eigen/blad", {"rafel": 0.9})
	vlak(ovaal(63, 142, 12, 7).ruw(3.0), "eigen/blad", {"rafel": 1.0})
	vlak(ovaal(143, 118, 16, 9).ruw(3.0), "eigen/blad", {"rafel": 1.0})
	strooi(["blad_oranje", "blad_geel", "blad_rood", "blad_groot"], overal(), 90, {"zaad": 5, "op": ["eigen"]})
	zet("bladerhoop", 145, 88, {"los": false, "blok": false, "p": {"maat": 1.0, "zaad": 3}})
	zet("bladerhoop", 82, 156, {"los": false, "blok": false, "p": {"maat": 0.9, "zaad": 5}})
	zet("bladerhoop", 6, 70, {"los": false, "blok": false, "p": {"maat": 0.6, "zaad": 7}})
	# --- gevels: links kijken ze naar rechtsonder, rechts naar linksonder
	var n := avond
	zet("gevel", 0, 67, {"los": false, "p": {"om": true, "breed": 28, "hoog": 38, "top": "tuit", "muur": Palet.LILA, "dak": Palet.DAKPAN, "luik": Palet.MINT, "nacht": n, "zaad": 4}})
	zet("gevel", 0, 47, {"los": false, "p": {"om": true, "breed": 20, "hoog": 45, "top": "klok", "muur": Palet.MINT, "dak": Palet.BLAUW, "luik": Palet.BLAUW, "soort": "uil", "nacht": n, "zaad": 3, "schoorsteen": true}})
	zet("gevel", 0, 20, {"los": false, "p": {"om": true, "breed": 27, "hoog": 46, "top": "trap", "muur": [Palet.GEEL[0], Palet.GEEL[0], Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "soort": "bakker", "nacht": n, "zaad": 2}})
	zet("gevel", 16, 0, {"los": false, "p": {"breed": 30, "hoog": 43, "top": "trap", "muur": Palet.BAKSTEEN, "dak": Palet.LILA, "luik": Palet.BLAUW, "soort": "post", "nacht": n, "zaad": 5}})
	zet("gevel", 46, 0, {"los": false, "p": {"breed": 24, "hoog": 38, "top": "klok", "muur": Palet.PLEISTER, "dak": Palet.DAKPAN, "luik": Palet.MINT, "nacht": n, "zaad": 6}})
	ding("molentje", "molentje", 6, -3, 4, {"y": 6, "ver": true, "ms": 420})
	# --- de tafel, van rechts achter naar links voor
	ding("kraam_om", "kraam_om", PUT[0], 33, 5, {"lus": false, "p": {"om": true}, "blok": [36, 21, 58, 46]})
	zet("planken", PUT[0], 45, {"p": {"om": true, "lang": 9}, "blok": [36, 44, 58, 54], "los": true})
	ding("put", "pan", PUT[0], PUT[1], 7, {"als": "put", "lus": false, "blok": [37, 47, 58, 68]})
	zet("planken", PUT[0], 64, {"p": {"om": true, "lang": 9, "links": true}, "blok": [36, 62, 58, 74], "los": true})
	ding("kleed", "kleed", PUT[0], 85, 6, {"lus": false, "p": {"om": true}, "blok": [36, 72, 58, 99]})
	ding("dis_links", "dis", PUT[0], 85, 1, {"als": "dis_links", "y": 15, "d": 6, "blok": false, "schaduw": false, "p": {"om": true, "stuk": 0}})
	ding("dis_rechts", "dis", PUT[0], 33, 1, {"als": "dis_rechts", "y": 15, "d": 6, "blok": false, "schaduw": false, "p": {"om": true, "stuk": 1}})
	ding("kaas", "kazen", 50, 88, 5, {"als": "kaas", "y": 15, "d": 12, "lus": false, "p": {"om": true}, "blok": false, "schaduw": false})
	ding("kraam", "kaartje", 59, 40, 1, {"y": 4, "d": 2, "p": {"om": true}, "blok": false, "schaduw": false})
	ding("haan", "haan", PUT[0], PUT[1], 4, {"y": TOP + 1, "d": 14, "lus": false, "blok": false, "schaduw": false, "p": {"om": 2}})
	ding("stoom", "stoom", PUT[0] - 0.5, PUT[1] + 0.5, 6, {"y": 30, "d": 20, "ms": 240, "blok": false, "schaduw": false})
	for k in 6: beeldje("stoom_avond#%d" % k, "stoom", {"beeld": k, "nacht": true})
	zet("wiel", 59, 94, {"p": {"om": true}, "los": true, "blok": false})
	zet("wiel", 48, 106, {"p": {"plat": true}, "los": true})
	# --- los
	ding("brievenbus", "bus_om", 64, 12, 6, {"als": "brievenbus", "lus": false})
	ding("hoopje", "hoopje", 88, 104, 5, {"als": "hoopje", "lus": false, "blok": false})
	ding("stok_stoel", "stok", STOEL, 78, 5, {"als": "stok_stoel", "lus": false, "d": 1, "blok": false})
	_los("brilbord", "brilbord", 71, 135, {"blok": [68, 125, 76, 146]}, {"brilbord": {}, "brilbord_oren": {"oren": true}, "brilbord_r": {"r": true}, "brilbord#1": {"glans": 1}, "brilbord#2": {"glans": 2}})
	_los("stoeltje", "stoeltje", 94, 66, {}, {"stoeltje": {}, "stoeltje_hoed": {"hoed": true}})
	var draad := {"links": [-64, -28], "rechts": [48, -18]}
	_los("paal", "paal_t", 44, 3, {"schaduw": false}, {"paal": draad, "paal_blad": draad.merged({"briefje": true})})
	for d: Dictionary in dingen: if d.id == "paal": d["vlak"] = [221, 92, 22, 70]          # alleen de paal zelf: de draden hangen voor de deur naar zolder
	ding("trapdeur", "niets", 27, 9, 1, {"blok": false, "schaduw": false})          # de deur naar boven, naar Wolle: zij is niet thuis
	dingen[-1]["vlak"] = [186, 90, 34, 54]
	# --- wat komt en gaat
	_los("stoel_roest", "stoel_roest", STOEL, 105, KOMT, {"stoel_roest": {}})
	_los("stoel_ebbe", "stoel_ebbe", STOEL, 51, KOMT, {"stoel_ebbe": {}})
	_los("stoel_soes", "stoel_soes", STOEL, 24, KOMT, {"stoel_soes": {}})
	_los("boot_stoel", "boot", STOEL, 105, KOMT.merged({"d": -6}), {"boot_stoel": {"kant": 0}})
	_los("boot_stoel_voor", "boot", STOEL, 105, KOMT.merged({"d": 6}), {"boot_stoel_voor": {"kant": 1}})
	_los("krukje", "kruk", STOEL + 2, 34, KOMT.merged({"d": 6}), {"krukje": {}, "stoel_kaal": {"stoel": true}})
	_los("grote_hoed", "hoed", STOEL, 24, KOMT.merged({"d": -8}), {"hoed_achter": {"kant": 0}})
	_los("grote_hoed_voor", "hoed", STOEL, 24, KOMT.merged({"d": 6}), {"hoed_voor": {"kant": 1}})
	_los("snoer_a", "snoertje", PUT[0], PUT[1], KOMT.merged({"y": 43, "d": 12}), {"snoer_a": {"dx": -74, "dy": -26}})
	_los("snoer_b", "snoertje", PUT[0], PUT[1], KOMT.merged({"y": 43, "d": 12}), {"snoer_b": {"dx": 102, "dy": -32}})
	_los("broden", "brood", 22, 46, KOMT, {"broden": {}})
	_los("das", "das", 31, 1, KOMT.merged({"y": 49, "d": 60}), {"das_kort": {"punten": [[-2, 6], [-5, 16], [-4, 26]]}, "das_lang": {"punten": [[-2, 6], [2, 30], [14, 56], [12, 82], [2, 98]]}})
	# --- wat waait
	ding("gordijn", "gordijn", 31, 1, 4, {"y": 49, "ver": true, "ms": 180})
	ding("vlaggetjes", "sliert", 16, 1, 4, {"y": 40, "d": 4, "ms": 200, "blok": false, "schaduw": false})
	ding("waaiblad", "waaiblad", 108, 88, 6, {"y": 3, "d": 4, "ms": 210, "blok": false, "schaduw": false})
	# --- 's avonds
	lichtje(47, 85, 20, 60)
	lichtje(47, 33, 20, 60)
	lichtje(PUT[0], PUT[1], 20, 66)
	lichtje(STOEL, 24, 6, 46)
	lichtje(86, 98, 0, 96)
	lichtje(6, 36, 12, 34)
	lichtje(30, 3, 12, 40)
	lichtje(PUT[0], PUT[1], 52, 40)
	if not avond: _avondplaten()

const KOMT := {"blok": false, "schaduw": false}

## Een los ding met toestanden: `standen` = plaatnaam -> instellingen; de eerste staat er gewoon.
func _los(id_: String, model: String, x: float, z: float, op: Dictionary, standen: Dictionary) -> void:
	var namen := standen.keys()
	ding(id_, model, x, z, 1, op.merged({"p": standen[namen[0]], "als": namen[0], "lus": false}))
	var d: Dictionary = dingen[-1]
	platen[namen[0]] = platen[namen[0] + "#0"]
	platen.erase(namen[0] + "#0")
	d.plaat = namen[0]
	d.beeld = [namen[0]]
	for n in namen.slice(1): beeldje(n, model, standen[n])

## De lucht na de storm: een donkere bank bovenin die wegtrekt, met een warme rand, en licht dat laag tussen de daken doorbreekt.
func _storm() -> void:
	lucht(["#A9C0E4", "#B7CAE8", "#CBD3E8", "#E0D8E2", "#F4DECB", "#FFE4B6", "#FFE9A8"].map(func(q): return Color(q)), 112, {"zon": Vector2i(134, 78), "maan": Vector2i(150, 34)})
	var donker := [Color("#8790BA"), Color("#969DC4"), Color("#AAAED0"), Color("#C6BFD6"), Color("#EBCFC9"), Color("#FFE7C4")]
	if avond: donker = [Color("#5A5896"), Color("#68609C"), Color("#7C6CA6"), Color("#9A7DB0"), Color("#C793B4"), Color("#EFB3B0")]
	# stralen onder de bank vandaan
	if not avond:
		for y in range(30, 104):
			for x in b:
				var a := atan2(y - 6.0, x - 176.0)
				if sin(a * 26.0) > 0.35 and (x + y) % 2 == 0: punt(x, y, Color("#FFF3CC"), 0.34)
	# de bank: bolle wolken naast en over elkaar, elk met een warme onderrand
	for x in b: for y in 16 - x * 6 / b: punt(x, y, donker[0])
	for q: Array in [[8, 10, 30], [96, 4, 26], [262, 2, 26], [52, 8, 34], [128, 0, 22], [228, -2, 24], [160, -4, 20], [196, -4, 19], [26, 26, 17], [78, 24, 18], [246, 14, 15], [112, 14, 13], [146, 8, 11], [270, 24, 13], [214, 8, 11], [180, 6, 9]]:
		for y in range(maxi(0, q[1] - q[2]), q[1] + q[2]):
			for x in range(maxi(0, q[0] - q[2] * 3 / 2), mini(b, q[0] + q[2] * 3 / 2)):
				var v := Vector2((x - q[0]) / 1.35, y - q[1])
				var diep: float = q[2] - v.length() + (Ruis.vlek(x, y, 4.0, 5) - 0.5) * 1.6
				if diep < 0.0: continue
				var onder := clampf(v.normalized().y, 0.0, 1.0)
				var rond := diep / maxf(0.35, onder)
				var k := 5 if rond < 1.5 else (4 if rond < 3.4 else (3 if rond < 6.5 else (2 if rond < 11.0 else (1 if rond < 19.0 else 0))))
				k = mini(k, 0 if onder < 0.30 else (1 if onder < 0.46 else (3 if onder < 0.60 else 5)))
				punt(x, y, donker[k])
	# flarden die achterblijven
	for q: Array in [[150, 56, 46, 5], [98, 66, 30, 4], [176, 74, 34, 4], [120, 46, 22, 3]]:
		for x in range(q[0] - q[2] / 2, q[0] + q[2] / 2):
			var u: float = 1.0 - absf(x - q[0]) / (q[2] / 2.0)
			var dik: int = int(q[3] * sqrt(maxf(0.0, u)) * (0.6 + 0.6 * Ruis.vlek(x, q[1], 5.0, 3)))
			for y in range(q[1] - dik, q[1] + 1): punt(x, y, donker[3] if y < q[1] - 1 else donker[4], 0.85)

## De losse dingen die in het licht staan krijgen ook een avondplaat.
func _avondplaten() -> void:
	for d in dingen:
		if d.ver or d.id in ["stoom", "waaiblad", "vlaggetjes"]: continue
		var naam: String = d.beeld[0]
		if d.id.begins_with("snoer"):
			d["avond"] = naam
			continue
		var bron: Art.Plaat = platen[naam]
		if d.id.begins_with("dis_"): bron = _plaat("dis", {"om": true, "stuk": int(d.id == "dis_rechts"), "kaars": true})      # 's avonds branden de kaarsen
		platen[naam + "@avond"] = uitsnede(bron, pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
