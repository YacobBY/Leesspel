# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt als huiskamer. Binnen ligt een pak sneeuw, dus woont het dal buiten: een bank met rozen, een lamp, een stoel bij het vuur.
## Van de oude markt bleven de put (nu een boekenkast), de haan (met een slaapmuts) en de gevels. Links de schouw en het vuur, rechts de kapstok,
## achter de weg naar het oude kasteel en de berg.
## Twee standen: de gewone plaat is de herfst (grijs, droog, sneeuw in de twee deuren); in de winter (jaargetijden.gd) ligt de sneeuw buiten.
const PUT := [58, 43]
const TOP := 41                    ## hoogte van de piek van het putdak, in voxels
const DIER := [127.5, 94.5]           ## hier komt het dier van sneeuw
const WIT_DAG := {"lijf": ["rond", "lang", "vleugels", "bal"], "kop": ["oren", "slurf", "snavel"], "hoed": ["muts", "hoog", "pan"], "buik": ["zaadje", "bel", "koek"]}

func gegevens() -> Dictionary:
	return {
		"naam": "De markt", "gebied": "dorp", "geluid": "vuur", "avond": true,
		"vloer": [[4, 4], [22, 4], [40, 6], [84, 8], [150, 60], [168, 96], [142, 132], [112, 142], [84, 122], [48, 104], [22, 88], [4, 40]],
		"staan": {"speler": [94.5, 113.5, 1], "maatje": [118, 116, 1], "gast": [55, 66, 0], "vuur": [45, 89, 0], "bank": [95, 82, 0, 10, 9], "gast2": [71, 98, 0]},
		"eigen_zit": ["gast", "bank"],
		"uitgangen": [
			{"id": "kasteel", "naar": "ruine", "vlak": [108, 88, 44, 56], "loop": [14, 14], "richting": "achter"},
			{"id": "bakkerij", "naar": "bakkerij_winter", "vlak": [68, 92, 38, 48], "loop": [11, 24], "richting": "deur"},
			{"id": "zolder", "naar": "zolder_helling", "vlak": [190, 86, 38, 66], "loop": [50, 14], "richting": "deur"},
			{"id": "kas", "naar": "kas", "vlak": [234, 240, 36, 56], "loop": [124, 62], "richting": "rechts"}],
		"grapjes": [
			{"id": "put", "ding": "put", "geluid": "ketting", "zin": "Plons! Ik las een boek. Het was nat.",
				"doet": [{"beeld": "put#1", "ms": 260}, {"geluid": "plons"}, {"beeld": "put#2", "ms": 240}, {"beeld": "put#1", "ms": 260}, {"geluid": "plop"}, {"beeld": "put#3", "ms": 420}, {"beeld": "put#4", "ms": 900}, {"geluid": "druppel"}, {"beeld": "put#5", "ms": 420}, {"beeld": "put#4", "ms": 700}, {"beeld": "put#3", "ms": 260}, {"geluid": "plons"}, {"beeld": "put#2", "ms": 260}, {"beeld": "put#0", "ms": 100}],
				"derde_zin": "Dit boek heet: de put. Het is diep.",
				"derde": [{"beeld": "put#1", "ms": 260}, {"geluid": "plop"}, {"beeld": "put#3", "ms": 360}, {"beeld": "put#6", "ms": 1700}, {"beeld": "put#3", "ms": 240}, {"geluid": "plons"}, {"beeld": "put#2", "ms": 260}, {"beeld": "put#0", "ms": 100}]},
			{"id": "haan", "ding": "haan", "geluid": "gaap", "zin": "Sst! Ik ben nu de wekker. Nog niet.",
				"doet": [{"beeld": "haan#1", "ms": 500}, {"beeld": "haan#2", "ms": 900}, {"beeld": "haan#1", "ms": 300}, {"beeld": "haan#0", "ms": 100}],
				"derde_zin": "Hé! Wie deed het licht uit?",
				"derde": [{"beeld": "haan#2", "ms": 400}, {"geluid": "zwiep"}, {"beeld": "haan#3", "ms": 220}, {"geluid": "plof"}, {"beeld": "haan#4", "ms": 700}, {"beeld": "haan#5", "ms": 260}, {"beeld": "haan#4", "ms": 260}, {"beeld": "haan#5", "ms": 700}, {"geluid": "plop"}, {"beeld": "haan#3", "ms": 260}, {"beeld": "haan#2", "ms": 400}, {"beeld": "haan#0", "ms": 100}]},
			{"id": "bank", "ding": "bank", "geluid": "boing", "zin": "Ga maar zitten. Ik veer. Boing!",
				"doet": [{"beeld": "bank#1", "ms": 160}, {"beeld": "bank#2", "ms": 180}, {"beeld": "bank#1", "ms": 140}, {"beeld": "bank#2", "ms": 160}, {"beeld": "bank#1", "ms": 120}, {"beeld": "bank#0", "ms": 100}],
				"derde_zin": "Boing! Hé, daar is die sok.",
				"derde": [{"beeld": "bank#1", "ms": 260}, {"geluid": "boing"}, {"beeld": "bank#3", "ms": 220}, {"beeld": "bank#4", "ms": 260}, {"beeld": "bank#3", "ms": 220}, {"beeld": "bank#4", "ms": 1200}, {"geluid": "plop"}, {"beeld": "bank#1", "ms": 160}, {"beeld": "bank#0", "ms": 100}]},
			{"id": "lamp", "ding": "lamp", "geluid": "klik", "zin": "Klik. Aan. Klik. Uit. Ik kan het nog.",
				"doet": [{"beeld": "lamp#1", "ms": 700}, {"geluid": "klik"}, {"beeld": "lamp#0", "ms": 500}, {"geluid": "klik"}, {"beeld": "lamp#1", "ms": 700}, {"geluid": "klik"}, {"beeld": "lamp#0", "ms": 100}],
				"derde_zin": "Klik. Nu ben ik de maan.",
				"derde": [{"beeld": "lamp#1", "ms": 300}, {"geluid": "klik"}, {"beeld": "lamp#2", "ms": 1900}, {"deeltjes": "ster"}, {"beeld": "lamp#1", "ms": 300}, {"beeld": "lamp#0", "ms": 100}]},
			{"id": "schilderij", "ding": "schilderij", "geluid": "giechel", "zin": "Sst! Wij zijn de gaten. Buiten is het frisser.",
				"doet": [{"beeld": "schilderij#1", "ms": 500}, {"beeld": "schilderij#2", "ms": 600}, {"beeld": "schilderij#3", "ms": 160}, {"beeld": "schilderij#2", "ms": 800}, {"beeld": "schilderij#0", "ms": 100}],
				"derde_zin": "Hang ik recht? Nee? Mooi zo.",
				"derde": [{"beeld": "schilderij#2", "ms": 400}, {"geluid": "knars"}, {"beeld": "schilderij#4", "ms": 1800}, {"schud": 1}, {"beeld": "schilderij#2", "ms": 300}, {"beeld": "schilderij#0", "ms": 100}]},
			{"id": "kleed", "ding": "kleed", "vlak": [48, 232, 46, 33], "geluid": "veeg", "zin": "Veeg je poten! O. Jij hebt geen schoenen.",
				"doet": [{"beeld": "kleed#1", "ms": 160}, {"beeld": "kleed#2", "ms": 160}, {"beeld": "kleed#3", "ms": 160}, {"beeld": "kleed#1", "ms": 160}, {"beeld": "kleed#2", "ms": 160}, {"beeld": "kleed#3", "ms": 160}, {"beeld": "kleed#0", "ms": 100}]},
			{"id": "bakdeur", "ding": "bakdeur", "vlak": [74, 126, 46, 34], "geluid": "piepmuis", "zin": "Deur dicht! Het tocht naar buiten.",
				"doet": [{"beeld": "bakdeur#1", "ms": 400}, {"beeld": "bakdeur#2", "ms": 900}, {"beeld": "bakdeur#1", "ms": 300}, {"geluid": "plop"}, {"beeld": "bakdeur#0", "ms": 100}, {"deeltjes": "sneeuw"}],
				"derde_zin": "Daar rolt een brood. In een jas van sneeuw.",
				"derde": [{"beeld": "bakdeur#2", "ms": 400}, {"geluid": "rommel"}, {"beeld": "bakdeur#3", "ms": 220}, {"beeld": "bakdeur#4", "ms": 220}, {"beeld": "bakdeur#5", "ms": 220}, {"geluid": "plof"}, {"beeld": "bakdeur#6", "ms": 1500}, {"beeld": "bakdeur#0", "ms": 100}]},
			{"id": "leunstoel", "ding": "leunstoel", "geluid": "poef", "zin": "Zucht. Ik ben moe van het zitten.",
				"doet": [{"schud": 1}, {"beeld": "leunstoel_puf", "ms": 700}, {"deeltjes": "stof"}, {"beeld": "leunstoel#0", "ms": 100}]},
			{"id": "tent", "ding": "tent", "geluid": "klop", "zin": "Ik ben een kamer voor één gast. Klop maar.",
				"doet": [{"schud": 1}, {"beeld": "tent#1", "ms": 500}, {"beeld": "tent#2", "ms": 1500}, {"beeld": "tent#1", "ms": 300}, {"beeld": "tent#0", "ms": 100}]},
			{"id": "rode_draad", "ding": "rode_draad", "vlak": [173, 219, 44, 36], "geluid": "touw", "zin": "Kriebel! Er trekt iemand aan mij.",
				"doet": [{"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 160}, {"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 260}, {"beeld": "rode_draad#0", "ms": 100}],
				"derde_zin": "Mee! Mee!",
				"derde": [{"geluid": "bee"}, {"beeld": "rode_draad#2", "ms": 300}, {"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 700}, {"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#0", "ms": 100}]}],
		"verstop": [
			{"id": "achter_bank", "x": 108, "z": 63, "y": 0, "achter": ""},
			{"id": "onder_lamp", "x": 97, "z": 52, "y": 0, "achter": ""},
			{"id": "bij_boeken", "x": 78, "z": 52, "y": 0, "achter": ""},
			{"id": "bij_kapstok", "x": 72, "z": 24, "y": 0, "achter": ""},
			{"id": "bij_schouw", "x": 17, "z": 40, "y": 0, "achter": ""},
			{"id": "bij_tent", "x": 107, "z": 131, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(130, 104))
	var n := avond
	var wit: bool = Jaar.nu == "winter"
	_ver_weg()
	# --- de grond: keien in zand, een stoep langs de gevels, een zandweg naar het kasteel en een naar de kas
	grond("gras/herfst", 100)
	vlak(vak(0, 0, 400, 400), "eigen/keien")
	pad([[18, 18], [6, 6], [-6, -8], [-10, -26]], 17, "eigen/zand", {"rafel": 0.0, "ruw": 0.0})
	vlak(vak(0, 14, 7, 200), "eigen/stoep")
	vlak(vak(29, 0, 200, 7), "eigen/stoep")
	vlak(samen(ovaal(172, 88, 26, 20).ruw(3.0), ovaal(122, 36, 14, 16).ruw(3.0)), "gras/herfst", {"rand": "gras/kort", "rafel": 0.3})
	pad([[108, 82], [133, 63], [164, 38]], 13, "eigen/zand")
	vlak(ovaal(84, 168, 44, 26).ruw(4.0), "gras/herfst", {"rand": "gras/kort", "rafel": 0.3})
	strooi(["spriet", "pol", "paddo_bruin"], samen(samen(ovaal(170, 88, 24, 18), ovaal(122, 38, 13, 14)), ovaal(84, 168, 40, 22)), 26, {"op": ["gras"]})
	strooi(["blad_oranje", "blad_geel"], overal(), 34, {"groep": 3, "zaad": 7})
	# --- gevels
	zet("gevel", 0, 41, {"los": false, "p": {"om": true, "breed": 29, "hoog": 45, "top": "klok", "muur": Palet.MINT, "dak": Palet.BLAUW, "soort": "behang", "nacht": n, "zaad": 3, "schoorsteen": true}})
	zet("gevel", 0, 70, {"los": false, "p": {"om": true, "breed": 28, "hoog": 38, "top": "tuit", "muur": Palet.LILA, "dak": Palet.DAKPAN, "luik": Palet.MINT, "nacht": n, "zaad": 4}})
	zet("gevel", 0, 14, {"los": false, "p": {"om": true, "breed": 27, "hoog": 46, "top": "trap", "muur": [Palet.GEEL[0], Palet.GEEL[0], Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "soort": "bakker", "nacht": n, "zaad": 2}})
	zet("gevel", 29, 0, {"los": false, "p": {"breed": 30, "hoog": 43, "top": "trap", "muur": Palet.BAKSTEEN, "dak": Palet.LILA, "luik": Palet.BLAUW, "soort": "post", "nacht": n, "zaad": 5}})
	zet("gevel", 59, 0, {"los": false, "p": {"breed": 24, "hoog": 38, "top": "klok", "muur": Palet.PLEISTER, "dak": Palet.DAKPAN, "luik": Palet.MINT, "nacht": n, "zaad": 6}})
	# --- de twee deuren vol sneeuw
	ding("bakdeur", "bakdeur", 1, 15, 7, {"d": 2, "lus": false, "blok": false, "schaduw": false})
	ding("postdeur", "postdeur", 33, 1, 1, {"d": 2, "lus": false, "blok": false, "schaduw": false})
	# --- links: de schouw en het vuur
	ding("schouw", "schouw", 3, 54, 1, {"p": {"om": true}})
	ding("sokken", "sokken", 13, 54, 4, {"y": 17, "d": 6, "ms": 420, "p": {"om": true}, "blok": false, "schaduw": false})
	ding("schilderij", "schilderij", 2, 53, 5, {"y": 25, "d": 10, "lus": false, "blok": false, "schaduw": false})
	ding("kampvuur", "vuur", 33, 72, 3, {"als": "kampvuur", "ms": 190, "blok": false})
	if not wit: _schaduw_en_blok("vuurvorm", 33, 72, {}, {})
	beeldje("kampvuur_plof", "vuur", {"beeld": 3})
	# --- de stoel van Dons op het rode kleed
	ding("kleed", "kleed", 55, 66, 4, {"ver": true, "lus": false, "schaduw": false})
	ding("leunstoel", "zetel", 55, 66, 1, {"als": "leunstoel", "d": -8, "p": {"kant": 0}})
	beeldje("leunstoel_puf", "zetel", {"kant": 0, "puf": true})
	ding("leunstoel_voor", "zetel", 55, 66, 1, {"als": "leunstoel_voor", "d": 8, "p": {"kant": 1}, "schaduw": false})
	# --- midden: de put
	ding("put", "boekenput", PUT[0], PUT[1], 7, {"als": "put", "lus": false})
	ding("haan", "haan", PUT[0], PUT[1], 6, {"y": TOP, "d": 14, "lus": false, "blok": false, "schaduw": false})
	# --- de bank met de lamp
	ding("bank", "bank", 94, 80, 5, {"lus": false})
	_ruimte("bank#", 12)
	ding("lamp", "lamp", 88, 47, 3, {"lus": false})
	_ruimte("lamp#", 4)
	ding("mat", "mat" if not wit else "niets", 112, 95, 1, {"ver": true, "schaduw": false})      # in de winter is hier een open plek voor het dier van sneeuw
	# --- rechts: de kapstok en het stoeltje
	ding("kraam", "kapstok", 76, 13, 1, {})
	zet("pompoenhoop", 158, 90, {"los": false, "blok": false, "p": {"maat": 0.7}})
	zet("kleed_blauw", 92, 35, {"ver": true})
	ding("stoeltje", "stoeltje", 92, 34, 1, {})
	ding("hoopje", "hoopje", 139, 84, 5, {"lus": false})
	for i in 3: beeldje("hoopje_puf_wit#%d" % i, "puf", {"beeld": i})
	# --- vooraan links: het tentje en het bord
	ding("tent", "tent", 91, 139, 3, {"lus": false})
	_ruimte("tent#", 4)
	ding("tentvlag", "tentvlag", 91, 139, 4, {"d": 1, "ms": 260, "blok": false, "schaduw": false})
	for i in 3:
		beeldje("sneeuwtent#%d" % i, "sneeuwtent", {"beeld": i})
		beeldje("sneeuwtent_muts#%d" % i, "sneeuwtent", {"beeld": i, "muts": true})
	ding("brilbord", "brilbord", 68, 120, 1, {"blok": [65, 109, 72, 131]})
	beeldje("brilbord_r", "brilbord", {"r": true})
	# --- de rode draad: over de grond naar het kasteel, en door de lucht naar het dak van de post
	ding("rode_draad_grond", "draad_grond", 0, 0, 1, {"ver": true, "schaduw": false})
	ding("rode_draad", "draad", 94, 80, 3, {"als": "rode_draad", "d": 12, "lus": false, "blok": false, "schaduw": false})
	# --- wat het verhaal nodig heeft; staat leeg tot het zover is
	ding("slee_dak", "niets", 94, 80, 1, {"als": "slee_leeg", "d": 40, "blok": false, "schaduw": false})
	for i in 4: beeldje("slee_dak#%d" % i, "sleerit", {"beeld": i})
	ding("sneeuwkudde", "niets", 0, 0, 1, {"als": "kudde_leeg", "d": 400, "blok": false, "schaduw": false})
	beeldje("sneeuwdeuren", "deurwolk")
	for i in 2:
		beeldje("sneeuwschaap#%d" % i, "sneeuwschaap", {"beeld": i})
	var hoog := {"lijf": 0.0, "kop": 0.2, "buik": 0.3, "hoed": 0.4}
	for deel: String in hoog:
		ding("sneeuwdier" if deel == "lijf" else "sneeuwdier_" + deel, "niets", DIER[0], DIER[1], 1, {"als": deel + "_leeg", "d": hoog[deel], "blok": false, "schaduw": false})
		for soort: String in WIT_DAG[deel]: beeldje("%s_%s" % [deel, soort], "dier_" + deel, {"soort": soort})
	for soort: String in WIT_DAG.kop: beeldje("kop_%s_knipoog" % soort, "dier_kop", {"soort": soort, "knipoog": true})
	# --- licht
	lichtje(88, 47, 24, 78)
	lichtje(88, 47, 0, 60)
	lichtje(4, 32, 12, 44)
	lichtje(43, 3, 12, 40)
	if not wit: lichtje(33, 72, 6, 62, Palet.VUUR)
	lichtje(76, 12, 24, 34)
	if not avond: _avondplaten()

## Een rand lucht om deze platen: in de winter ligt er sneeuw op, en die moet in dezelfde rechthoek passen.
func _ruimte(begin: String, px: int) -> void:
	if Jaar.nu != "": return
	for n: String in platen:
		if not n.begins_with(begin): continue
		var pl: Art.Plaat = platen[n]
		var g := pl.img.get_size()
		var img := Image.create_empty(g.x + 16, g.y + px + 6, false, Image.FORMAT_RGBA8)
		var bron: Image = pl.img.duplicate()
		bron.convert(Image.FORMAT_RGBA8)
		img.blit_rect(bron, Rect2i(Vector2i.ZERO, g), Vector2i(8, px))
		platen[n] = Art.Plaat.new(img, pl.dx - 8, pl.dy - px)

## Wat ver weg is: een grijze lucht, de witte berg, en het oude kasteel op zijn heuvel.
func _ver_weg() -> void:
	lucht("mist", 104, {"avond": "avond", "maan": Vector2i(150, 18)} if avond else {})
	if not avond: verte("wolken", 58, 40, {"zaad": 5, "nevel": 0.45, "nevelkleur": Color("#D9E2E6")})
	_berg()
	verte("heuvels/ver", 98, 20, {"nevel": 0.25, "zaad": 6, "schuif": 60})
	_kasteel(Vector2i(127, 90))
	verte("bos/herfst", 106, 10, {"zaad": 8, "schuif": 30})

func _ver_punt(x: int, y: int, k: Color) -> void:
	if x < 0 or x >= b or y < 0: return
	punt(x, y, k)
	_laag[y * b + x] = VERTE

## De witte berg: een hoge top rechts van het midden, met een lagere schouder links.
func _berg() -> void:
	var s: Array = Palet.SNEEUW
	for x in range(60, 236):
		var top := 26.0 + absf(x - 163) * (0.78 if x < 163 else 0.92)
		top = minf(top, 60.0 + absf(x - 112) * 0.66)
		top += (Ruis.vlek(x, 3, 7.0, 4) - 0.5) * 7.0
		for y in range(roundi(top), 100):
			var graat := 163.0 + (y - 26) * 0.20 + sin(y * 0.33) * 3.0
			var kl: Color = s[0] if x > graat else s[3]
			if Ruis.vlek(x + y * 0.8, y * 0.7, 8.0, 9) > 0.60: kl = s[1] if x > graat else s[4]
			if y > 62 and Ruis.vlek(x * 1.2, y, 6.0, 12) > 0.66: kl = Palet.LILA[1] if x > graat else Palet.LILA[2]
			if y - top < 1.4: kl = s[4] if not avond else s[0]
			_ver_punt(x, y, kl.lerp(Color("#DDE6EE"), clampf((y - 56) / 60.0, 0.0, 0.7)))

## Het oude kasteel, klein: een ronde toren met een punt, een kapotte muur met tanden, een poort. (x, y) = midden van de voet.
func _kasteel(m: Vector2i) -> void:
	var wit: bool = Jaar.nu == "winter"
	var steen: Array = Palet.STEEN
	var blok_ := func(x0: int, x1: int, y0: int, tand: bool) -> void:
		for x in range(x0, x1):
			for y in range(y0 - (2 if tand and posmod(x - x0, 4) < 2 else 0), m.y + 10):
				var t := float(x - x0) / (x1 - x0)
				var kl: Color = steen[1] if t > 0.6 else (steen[2] if t > 0.25 else steen[3])
				if posmod(y, 4) == 0 and posmod(x + y, 5) < 3: kl = steen[3]
				if wit and (y == y0 or y < y0): kl = Palet.SNEEUW[0]
				_ver_punt(x, y, kl.lerp(Color("#D9DEE8"), 0.16))
	blok_.call(m.x - 21, m.x - 8, m.y - 6, true)
	blok_.call(m.x - 8, m.x + 4, m.y - 13, true)
	blok_.call(m.x - 26, m.x - 19, m.y - 16, true)
	blok_.call(m.x + 4, m.x + 14, m.y - 28, true)                              # de toren van de draak, met een kapotte punt
	for y in 12:
		for x in range(-1 - y / 2, 2 + y / 2):
			_ver_punt(m.x + 9 + x, m.y - 42 + y, (Palet.SNEEUW[0] if wit and y < 8 else Palet.DAKPAN[2 if x > 0 else 3]).lerp(Color("#D9DEE8"), 0.12))
	for q in [[m.x + 9, m.y - 21], [m.x - 2, m.y - 7], [m.x - 23, m.y - 10]]:
		for y in 4: for x in 2: _ver_punt(q[0] + x, q[1] + y, Palet.LICHT_D if avond else Palet.GROT[3])
	for x in range(-17, -11): for y in 8: if y > 1 or absi(x + 14) < 2: _ver_punt(m.x + x, m.y - 1 + y, Palet.GROT[3])
	for x in 5: _ver_punt(m.x + 10 + x, m.y - 45 + (x / 3), Palet.ROOD[2])
	for y in 4: _ver_punt(m.x + 9, m.y - 45 + y, Palet.HOUT[5])

## Wat in het licht staat krijgt een avondplaat; de lamp brandt dan.
func _avondplaten() -> void:
	for d in dingen:
		if not d.id in ["put", "haan", "bank", "lamp", "schilderij", "schouw", "leunstoel", "leunstoel_voor", "kleed", "kraam", "stoeltje", "rode_draad", "rode_draad_grond", "mat", "bakdeur", "postdeur", "brilbord", "hoopje"]: continue
		var naam: String = d.beeld[0]
		platen[naam + "@avond"] = uitsnede(platen["lamp#1" if d.id == "lamp" else naam], pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
