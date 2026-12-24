# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt op de ochtend dat alle woorden weg zijn. Oma Dons hing de borden van het hele dal aan een lijn over het plein, van de linker gevels over het dakje van de put
## naar de post. Alles waar iets op stond is wit. De straat naar het koren ligt nu rechts; het plein voor de put is leeg.
## Twee standen met dezelfde indeling: tot `woorden_thuis` wit, daarna vol. Elk bord is een los ding met zijn eigen beelden, want de woorden landen een voor een:
##   brilbord, mutsbord, botbord, soepbord   <naam>_kras (gewoon) | <naam>_heel          rest       rest | rest_vol
##   spandoek   spandoek | spandoek_vol       slingers   slingers_wit | slingers_goud | slingers_rood | slingers_roze
##   kaartjes   kaartjes | kaartjes_vol       kraam (het kaartje aan de kar)   kraam_kras | kraam_heel       krant   krant | krant_vol
##   mat   mat_leeg | mat_soep | mat_heel     stoeltje   stoeltje_kaal | stoeltje_s     zak   zak_dicht | zak_regel | zak_leeg     uit_buik   buik_zaadje | buik_bel | buik_koek
## De woorden op de gevels (opschrift_1 tot 3) komen vanzelf bij `woorden_thuis`.
const M := preload("res://plekken/markt_wit/modellen.gd")
const Bord := preload("res://plekken/markt_wit/borden.gd")
const O := Vector2i(190, 98)
const PUT := [54, 68]                        ## pixel (162, 220)
const HANG := 214.0                          ## de borden hangen boven deze rij: wie er dichterbij staat, staat ervoor
const BORDEN := {"brilbord": ["bril", 19], "mutsbord": ["muts", 51], "botbord": ["bot", 83], "soepbord": ["soep", 114]}
const SLINGERS := [[Vector2(-2, 98), Vector2(131, 66), 9.0, 10], [Vector2(158, 62), Vector2(223, 62), 4.0, 5]]
const DOEK := Vector2(190, 30)

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]
static func st(px: float, py: float, kant: int, y := 0.0, d := 0.0) -> Array:
	var q := g(px, py)
	return [q[0], q[1], kant] if y == 0.0 else [q[0], q[1], kant, y, d]
static func rij(l: Array) -> Array: return l.map(func(q): return g(q[0], q[1]))
static func b_(l: Array) -> Array: return l.map(func(q): return {"beeld": q[0], "ms": q[1]})

const WIT := ["niet", "woorden_thuis"]
const SLOT := ["en", "boven", ["niet", "slot_klaar"]]

func gegevens() -> Dictionary:
	var plekje := func(naam: String, px: float, py: float) -> Dictionary:
		var q := g(px, py)
		return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": ""}
	return {
		"naam": "De markt", "gebied": "dorp", "geluid": "markt", "avond": true,
		"vloer": rij([[180, 106], [202, 106], [212, 150], [226, 196], [252, 262], [226, 316], [204, 340], [150, 350], [60, 356], [46, 340], [60, 322], [72, 292], [60, 262], [56, 214], [118, 206], [168, 184]]),
		"staan": {"speler": st(102, 317, 0), "maatje": st(62, 339, 0), "land": st(82, 318, 0), "land_maatje": st(52, 341, 0), "gast": st(92, 234, 0), "gast2": st(214, 290, 3), "mat": st(136, 272, 1), "mol": st(172, 262, 0),
			"stoeltje": st(210, 214, 0, 6.0, 4.0), "steen": st(150, 346, 0), "kietel": st(150, 296, 3),
			"vier_1": st(142, 232, 0, 12.0, 6.0), "vier_2": st(56, 270, 0), "vier_3": st(30, 314, 0, 7.0, 9.0), "vier_4": st(236, 270, 3), "vier_5": st(202, 312, 3)},
		"eigen_zit": ["stoeltje", "mol", "steen", "kietel", "mat", "land", "land_maatje", "vier_1", "vier_2", "vier_3", "vier_4", "vier_5"],
		"uitgangen": [
			{"id": "omhoog", "naar": "vliegers", "vlak": [122, 20, 34, 104], "loop": g(134, 248), "richting": "achter"},
			{"id": "viersprong", "naar": "viersprong", "vlak": [168, 80, 46, 50], "loop": g(191, 110), "richting": "achter"}],
		"grapjes": [
			{"id": "put", "ding": "put", "geluid": "kraak", "zin": "",
				"doet": b_([["put#1", 260], ["put#2", 260]]) + [{"geluid": "plonsje"}] + b_([["put#3", 500], ["put_ballon#0", 900], ["put_ballon#1", 500], ["put_ballon#0", 900], ["put#3", 260], ["put#1", 260], ["put#0", 100]]),
				"derde_zin": "O! Praten is geen schrijven. Hallo!",
				"derde": b_([["put#3", 400], ["put_ballon#0", 700], ["put_ballon#1", 260]]) + [{"geluid": "hee"}] + b_([["put#4", 300], ["put#5", 300], ["put#4", 300], ["put#5", 700], ["put#3", 260], ["put#0", 100]])},
			{"id": "haan", "ding": "haan", "geluid": "zwiep", "zin": "Ik wijs de wind. Dat kan zonder woorden.",
				"doet": b_([["haan#1", 160], ["haan#0", 220], ["haan#1", 260], ["haan#0", 100]]),
				"derde_zin": "Oost of west? De letters zijn eraf.",
				"derde": b_([["haan#1", 90], ["haan#2", 90], ["haan#3", 90], ["haan#0", 90], ["haan#1", 130], ["haan#2", 170], ["haan#3", 230], ["haan#0", 100]]) + [{"schud": 2}, {"deeltjes": "ster"}]},
			{"id": "kaas", "ding": "kaas", "geluid": "giechel", "zin": "Sst! Wij zijn de gaten. Uit ons viel niets.",
				"doet": b_([["kaas#1", 500], ["kaas#2", 500], ["kaas#4", 600], ["kaas#3", 160], ["kaas#2", 700], ["kaas#3", 160], ["kaas#0", 100]])},
			{"id": "kaartjes", "ding": "kaartjes", "vlak": [20, 217, 34, 34], "geluid": "tik", "zin": "Ik kost niets meer. Of alles. Wie weet het?", "doet": [{"schud": 1}, {"hop": 3}, {"schud": 1}],
				"derde_zin": "Ruil mij voor een knuffel. Dat doet Bol ook.", "derde": b_([["kaartjes#1", 160], ["kaartjes#2", 1800], ["kaartjes#1", 160], ["kaartjes", 100]])},
			{"id": "luik", "ding": "luik", "geluid": "klop", "zin": "Wek mij om vier uur. Voor de taart.",
				"doet": [{"beeld": "luik#1", "ms": 350}, {"geluid": "knars"}, {"beeld": "luik#2", "ms": 600}, {"beeld": "luik#3", "ms": 700}, {"geluid": "gaap"}, {"beeld": "luik#4", "ms": 600}, {"beeld": "luik#2", "ms": 500}, {"geluid": "bonk"}, {"beeld": "luik#0", "ms": 100}, {"schud": 1}]},
			{"id": "brievenbus", "ding": "brievenbus", "geluid": "hap", "zin": "Mmm! Een lege brief. Daar proef je niets van.",
				"doet": b_([["brievenbus#1", 300], ["brievenbus#2", 400], ["brievenbus#3", 300], ["brievenbus#4", 250], ["brievenbus#1", 200], ["brievenbus#4", 500]]) + [{"geluid": "hik"}] + b_([["brievenbus#5", 700], ["brievenbus#0", 100]])},
			{"id": "krant", "ding": "krant", "geluid": "ritsel", "zin": "Ik ben de krant. Vandaag is er geen nieuws.", "doet": [{"schud": 1}, {"hop": 2}, {"schud": 1}],
				"derde_zin": "Kijk! Een slak schrijft op mij. Het is een streep.", "derde": b_([["krant#1", 500], ["krant#2", 500], ["krant#3", 500], ["krant#4", 500], ["krant#5", 1800], ["krant", 100]])},
			{"id": "verf", "ding": "verf", "geluid": "plop", "zin": "Ik deed het niet! Ik ben geel.", "doet": b_([["verf#1", 140], ["verf#0", 140], ["verf#1", 140], ["verf#0", 100]]),
				"derde_zin": "Kijk maar. Geel. Ik zei het toch.", "derde": b_([["verf#1", 160], ["verf#2", 160], ["verf#4", 1500], ["verf#2", 120], ["verf#3", 120], ["verf#0", 100]])},
			{"id": "spandoek", "ding": "spandoek", "als": WIT, "geluid": "vlag", "zin": "Ik hang hier voor het feest. Wat stond er ook weer?", "doet": [{"schud": 1}, {"hop": 2}, {"schud": 1}],
				"derde_zin": "Iets met een f. Of was het een v?", "derde": [{"hop": 3}, {"schud": 2}, {"hop": 2}]},
			{"id": "vlinder", "ding": "vlinder", "vlak": [92, 184, 28, 24], "geluid": "vleugels", "zin": "Ik ben een puntje. Ik vlieg even los.",
				"doet": [{"hop": 6}, {"schuif": [-14, -10], "ms": 300}, {"schuif": [18, 4], "ms": 300}, {"schuif": [-4, 6], "ms": 260}],
				"derde_zin": "Is dit een i? Nee. Het kietelt wel.", "derde": [{"schuif": [-10, 44], "ms": 420}, {"schuif": [-22, 82], "ms": 620}, {"wacht": 1500}, {"schuif": [22, -90], "ms": 480}, {"schuif": [10, -36], "ms": 420}]}],
		"verstop": [
			plekje.call("bij_de_kaas", 70, 254),
			plekje.call("onder_de_lijn", 70, 212),
			plekje.call("achter_de_put", 122, 208),
			plekje.call("bij_de_verf", 180, 342),
			plekje.call("bij_het_luik", 200, 152),
			plekje.call("onder_het_bankje", 74, 304)]}

func bouw() -> void:
	maat(270, 360, O)
	tint = Vector3(0.68, 0.69, 0.92)
	_ver_weg()
	_grond()
	_gevels()
	_lijn()
	_plein()
	_licht()
	if not avond: _avondplaten()

func _ver_weg() -> void:
	lucht("dag", 100, {"zon": Vector2i(248, 22)})
	wolk(150, 24, 34, 4)
	verte("heuvels/ver", 96, 14, {"nevel": 0.35, "zaad": 6, "schuif": 30})
	verte("eigen/velden", 106, 18, {"nevel": 0.05, "zaad": 3})

func _grond() -> void:
	grond("eigen/graan", 100)
	vlak(vak(-6, -6, 400, 400), "eigen/plein")
	pad(rij([[190, 128], [191, 112], [198, 104], [194, 98], [200, 92]]), 15, "eigen/weg", {"rafel": 0.2, "ruw": 1.0})
	vlak(ovaal(PUT[0], PUT[1], 17, 17), "eigen/kring")
	vlak(vak(0, 15, 7, 200), "eigen/stoep")
	vlak(vak(15, 0, 200, 7), "eigen/stoep")
	na_grond(_schaduw_van_de_lijn)

## De borden hangen los: hun schaduw ligt zacht op de stenen, iets naar links.
func _schaduw_van_de_lijn() -> void:
	for q: Array in [[19, 31, 208], [51, 30, 208], [83, 31, 208], [114, 30, 208], [232, 68, 196]]:
		for y in 9:
			for x in q[1]:
				punt(int(q[0] - q[1] / 2.0) - 14 + x - y, q[2] + y - 4, Palet.LILA[4], 0.20)

func _gevels() -> void:
	var n := avond
	var a := {"los": false}
	# geel: de bakker; mint: de uil; lila: de winkel op de hoek; rechts de post
	zet("gevel", 0, 16, a.merged({"p": {"om": true, "breed": 27, "hoog": 37, "top": "trap", "muur": [Palet.GEEL[0], Palet.GEEL[0], Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "luik": Palet.ROZE, "zaad": 2, "deur": 3, "ramen": [[17, 9, 7, 10, false]], "wit": [[4, 27, 18, 6]], "krakeling": [13, 40], "top_dicht": true, "nacht": n}}))
	zet("gevel", 0, 43, a.merged({"p": {"om": true, "breed": 20, "hoog": 40, "top": "klok", "muur": Palet.MINT, "dak": Palet.BLAUW, "luik": Palet.BLAUW, "zaad": 3, "schoorsteen": true, "deur": 5, "nacht": n}}))
	zet("gevel", 0, 63, a.merged({"p": {"om": true, "breed": 34, "hoog": 32, "top": "tuit", "muur": Palet.LILA, "dak": Palet.DAKPAN, "luik": Palet.MINT, "zaad": 4, "deur": 2, "ramen": [[20, 9, 8, 9, false]], "wit": [[3, 24, 15, 7]], "nacht": n}}))
	zet("gevel", 16, 0, a.merged({"p": {"breed": 30, "hoog": 36, "top": "trap", "muur": Palet.BAKSTEEN, "dak": Palet.LILA, "luik": Palet.BLAUW, "zaad": 5, "deur": 3, "ramen": [[18, 9, 7, 10, false]], "wit": [[5, 27, 16, 7]], "nacht": n}}))
	for q: Array in [["opschrift_1", 0, 16, true, [[6, 30, 5, Palet.ROZE[4]], [12, 30, 8, Palet.ROZE[4]], [6, 28, 9, Palet.ROZE[4]], [16, 28, 4, Palet.ROZE[4]]]],
		["opschrift_2", 0, 63, true, [[5, 28, 4, Palet.LILA[5]], [10, 28, 6, Palet.LILA[5]], [5, 26, 9, Palet.LILA[5]]]],
		["opschrift_3", 16, 0, false, [[7, 31, 6, Palet.BLAUW[4]], [14, 31, 5, Palet.BLAUW[4]], [7, 29, 4, Palet.BLAUW[4]], [12, 29, 7, Palet.BLAUW[4]]]]]:
		ding(q[0], "opschrift", q[1], q[2], 1, {"als": q[0], "ver": true, "p": {"om": q[3], "woord": q[4]}, "schaduw": false, "blok": false})
		dingen[-1]["als"] = "woorden_thuis"
	ding("luik", "luiken", 2, 46, 5, {"als": "luik", "y": 30, "ver": true, "lus": false, "p": {"om": true, "luik": Palet.BLAUW}, "schaduw": false})

## Een plat ding op een pixel. `diep` = de rij waar het staat of hangt.
func _hang(id_: String, naam: String, px: float, py: float, diep: float, n: int, op := {}) -> void:
	var q := g(px, diep)
	var y := (diep - py) / 2.0
	ding(id_, naam, q[0], q[1], n, {"y": y, "blok": false, "schaduw": false}.merged(op, true))

func _een(naam: String) -> void: verschoven(naam, naam + "#0", Vector2i.ZERO)

func _lijn() -> void:
	var q := g(135, HANG)
	ding("waslijn", "lijn", q[0], q[1], 1, {"d": 0, "p": {"x": 135, "y": HANG}, "blok": false, "schaduw": false})
	dingen[-1]["vlak"] = [128, 138, 28, 14]
	for id_: String in BORDEN:
		var s: Array = BORDEN[id_]
		_hang(id_, "bord", s[1], roundf(Bord.lijn_y(s[1])), HANG, 1, {"als": id_ + "_kras", "d": 1, "p": {"soort": s[0]}})
		_een(id_ + "_kras")
		beeldje(id_ + "_heel", "bord", {"soort": s[0], "vol": true})
	_hang("rest", "groepje", 232, roundf(Bord.lijn_y(232)), 200, 1, {"als": "rest"})
	_een("rest")
	beeldje("rest_vol", "groepje", {"vol": true})
	# --- het doek en de vlaggetjes tussen de daken
	_hang("spandoek", "spandoek", DOEK.x, DOEK.y, 118, 3, {"als": "spandoek", "ms": 420, "d": -20})
	_een("spandoek")
	for k in 3: beeldje("spandoek_vol#%d" % k, "spandoek", {"beeld": k, "vol": true})
	_een("spandoek_vol")
	_hang("slingers", "slingers", 100, 100, 190, 4, {"als": "slingers_wit", "ms": 340, "d": -20, "p": {"banen": SLINGERS, "x": 100, "y": 100}})
	dingen[-1]["vlak"] = [2, 76, 116, 34]
	_een("slingers_wit")
	for kl in ["goud", "rood", "roze"]:
		for k in 4: beeldje("slingers_%s#%d" % [kl, k], "slingers", {"beeld": k, "kleur": kl, "banen": SLINGERS, "x": 100, "y": 100})
		_een("slingers_" + kl)
	# --- de lijn van je bed
	_hang("omhoog", "vliegerlijn", 136, 166, 222, 4, {"als": "omhoog", "ms": 130, "d": 2, "p": {"hoog": 170}})
	dingen[-1]["als"] = ["niet", "boven"]

func _plein() -> void:
	ding("put", "put", PUT[0], PUT[1], 6, {"lus": false, "blok": [42, 56, 66, 80]})
	ding("haan", "haan", PUT[0], PUT[1], 4, {"y": M.DAKHOOG + 13, "d": 14, "lus": false, "blok": false, "schaduw": false})
	for k in 2: beeldje("put_ballon#%d" % k, "put_ballon", {"beeld": k})
	# --- links
	var q := g(27, 238)
	zet("kaastafel", q[0], q[1], {"p": {"om": true}})
	ding("kaas", "kazen", q[0] + 1, q[1], 5, {"als": "kaas", "y": 10, "d": 4, "lus": false, "p": {"om": true}, "blok": false, "schaduw": false})
	ding("kaartjes", "kaartjes", q[0] + 5, q[1], 1, {"y": 10, "d": 6, "als": "kaartjes", "blok": false, "schaduw": false})
	_een("kaartjes")
	beeldje("kaartjes_vol", "kaartjes", {"vol": true})
	for k in [1, 2]: beeldje("kaartjes#%d" % k, "kaartjes", {"beeld": k})
	q = g(98, 260)
	ding("mat", "mat", q[0], q[1], 1, {"als": "mat_leeg", "p": {"stand": "leeg"}, "ver": true, "schaduw": false, "blok": false})
	_een("mat_leeg")
	beeldje("mat_soep", "mat", {"stand": "soep"})
	beeldje("mat_heel", "mat", {})
	for k in [1, 2]: beeldje("mat_heel#%d" % k, "mat", {"glans": k})
	q = g(30, 316)
	zet("bankje", q[0], q[1], {"p": {"om": true}})
	ding("krant", "krant", q[0] + 1, q[1], 1, {"y": 7, "d": 5, "als": "krant", "blok": false, "schaduw": false})
	_een("krant")
	beeldje("krant_vol", "krant", {"vol": true})
	for k in range(1, 6): beeldje("krant#%d" % k, "krant", {"slak": k})
	# --- midden
	ding("putstenen", "stenen", PUT[0], PUT[1], 1, {"als": "putstenen", "p": {"lijst": [[-10, 15, "rond"], [-1, 18, "hoekig"], [9, 16, "rond"], [16, 9, "hoekig"], [18, -1, "rond"]]}, "ver": true, "schaduw": false, "blok": false})
	q = g(153, 298)
	ding("stenen3", "stenen", q[0], q[1], 1, {"als": "stenen3", "p": {"lijst": [[-7, 7, "rond"], [0, 0, "zacht"], [7, -7, "hoekig"]]}, "ver": true, "schaduw": false, "blok": false})
	q = g(152, 328)
	ding("zak", "zak", q[0], q[1], 1, {"als": "zak_dicht", "blok": false, "schaduw": false})
	dingen[-1]["als"] = "boven"
	_een("zak_dicht")
	beeldje("zak_regel", "zak", {"regel": true})
	beeldje("zak_leeg", "zak", {"leeg": true})
	# --- rechts
	q = g(210, 214)
	ding("stoeltje", "stoeltje", q[0], q[1], 1, {"als": "stoeltje_kaal"})
	_een("stoeltje_kaal")
	beeldje("stoeltje_s", "stoeltje_s", {})
	q = g(214, 246)
	ding("hoopje", "hoopje", q[0], q[1], 5, {"lus": false})
	q = g(246, 210)
	ding("brievenbus", "brievenbus", q[0], q[1], 6, {"lus": false, "blok": [q[0] - 7, q[1] - 5, q[0] + 7, q[1] + 6]})
	q = g(259, 268)
	ding("uit_buik", "zonnebloem", q[0], q[1], 1, {"als": "buik_zaadje", "blok": [q[0] - 5, q[1] - 5, q[0] + 5, q[1] + 5]})
	_een("buik_zaadje")
	for k in [1, 2]: beeldje("buik_zaadje#%d" % k, "zonnebloem", {"beeld": k})
	for k in 3: beeldje("buik_bel#%d" % k, "belboom", {"beeld": k})
	_een("buik_bel")
	for k in 4: beeldje("buik_koek#%d" % k, "mussennest", {"beeld": k})
	_een("buik_koek")
	q = g(248, 324)
	ding("kar", "kar", q[0], q[1], 6, {"lus": false, "d": -6})
	ding("kraam", "karkaart", q[0], q[1] + 7, 1, {"als": "kraam_kras", "y": 9, "d": 2, "blok": false, "schaduw": false})
	_een("kraam_kras")
	beeldje("kraam_heel", "karkaart", {"vol": true})
	q = g(214, 350)
	ding("verf", "verf", q[0], q[1], 5, {"lus": false})
	# --- het spoor, de vlinder, en de gasten van vier uur
	q = g(204, 172)
	ding("kiezels", "kiezels", q[0], q[1], 1, {"ver": true, "schaduw": false, "blok": false})
	dingen[-1]["als"] = WIT
	_hang("vlinder", "vlinder", 106, 196, 240, 2, {"ms": 170, "d": 20})
	q = g(400, 286)
	ding("stoet", "stoet", q[0], q[1], 2, {"ms": 220, "schaduw": false, "blok": false})
	dingen[-1]["als"] = SLOT
	dingen[-1]["vlak"] = [0, 0, 0, 0]
	# --- het koren aan het eind van de straat
	q = g(168, 116)
	ding("halmen_links", "halmen", q[0], q[1], 4, {"als": "halmen_links", "ms": 420, "ver": true, "p": {"zaad": 2, "b": 16, "h": 20, "s": 0.6}, "schaduw": false, "blok": false})
	q = g(214, 116)
	ding("halmen_rechts", "halmen", q[0], q[1], 4, {"als": "halmen_rechts", "ms": 480, "ver": true, "p": {"zaad": 5, "b": 16, "h": 20, "s": 0.6}, "schaduw": false, "blok": false})
	q = g(222, 140)
	zet("schoof", q[0], q[1], {"p": {"zaad": 3}, "los": false})
	q = g(236, 147)
	zet("schoof", q[0], q[1], {"p": {"zaad": 7}, "los": false})
	q = g(200, 104)
	ding("molentje", "molentje", q[0], q[1], 4, {"ver": true, "ms": 260, "schaduw": false, "blok": false})

func _licht() -> void:
	lichtje(PUT[0] + 6, PUT[1] + 6, 14, 58)
	lichtje(4, 28, 12, 60)
	lichtje(4, 78, 12, 60)
	lichtje(36, 4, 14, 48)

func _avondplaten() -> void:
	for d in dingen:
		if not d.id in ["put", "haan", "luik"]: continue
		var naam: String = d.beeld[0]
		platen[naam + "@avond"] = uitsnede(platen[naam], pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
