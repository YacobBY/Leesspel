# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt vol post. Het regende brieven: ze liggen als duinen tegen de huizen en over de kramen, en boven de put hangt een wolk van papier die vastzit aan de haan.
## Van achter naar voren: de weg omhoog naar de kas (tussen de bakkerij en de post), de put met de grote emmer, ernaast het hoopje en de dikke brievenbus, vooraan een open plein met vijf kuilen, en linksvoor het duin van Flap.
##
## TWEE STANDEN, een plaat. Droog (A) en na de regen (B, vanaf `rijm_goed`): losse lagen met een `als` (zie WANNEER). Looproute, staplekken, uitgangen en verstopplekken zijn gelijk. Regen is `weer`, avond is avond.png.
const M := preload("res://plekken/markt_papier/modellen.gd")
const O := Vector2i(158, 100)
const DROOG := ["niet", "rijm_goed"]
const PUT := Vector2(92, 214)                ## in schermpixels
const TOP := 43                              ## de piek van het putdak, in voxels
const WANNEER := {"post_grond": DROOG, "duin_kaas": DROOG, "duin_hoeden": DROOG, "duin_achter": DROOG, "duin_voor": DROOG, "duin": DROOG, "papierwolk": DROOG, "dwarrel_a": DROOG, "dwarrel_b": DROOG, "dwarrel_c": DROOG,
	"nat": "rijm_goed", "brievenpap": "rijm_goed", "plas_a": "rijm_goed", "plas_b": "rijm_goed", "plas_c": "rijm_goed", "plas_d": "rijm_goed", "plas_e": "rijm_goed", "bootjes": "rijm_goed", "drup": "rijm_goed", "bloempot": "rijm_goed",
	"regenboog": "dag_klaar", "antwoord": ["dal", "bril", "bil"], "kopje": ["dal", "geheim", "kopje"]}
const PLASSEN := {"plas_a": Vector2(112, 272), "plas_b": Vector2(184, 272), "plas_c": Vector2(114, 318), "plas_d": Vector2(212, 334), "plas_e": Vector2(232, 290)}

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}
static func b_(naam: String, r: Array) -> Array:                       ## beeldjes van een grapje: [nummer, ms], of iets anders zoals het is
	return r.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]} if q is Array else q)

func gegevens() -> Dictionary:
	return {
		"naam": "De markt", "gebied": "dorp", "geluid": "markt", "avond": true,
		"vloer": [g(142, 116), g(176, 116), g(182, 150), g(172, 200), g(216, 236), g(268, 254), g(268, 300), g(262, 350), g(20, 352), g(14, 330), g(34, 312), g(34, 288), g(24, 262), g(10, 240), g(40, 226), g(140, 186), g(144, 150)],
		"staan": {"speler": sta(152, 304, 2), "maatje": sta(204, 314, 3), "gast": sta(32, 248, 0), "gast2": sta(70, 298, 0), "dans_dons": sta(36, 252, 0), "dans_flap": sta(88, 286, 3)},
		"eigen_zit": ["gast2", "dans_dons", "dans_flap"],
		"uitgangen": [
			{"id": "kas", "naar": "kas_oerwoud", "vlak": [144, 94, 40, 46], "loop": g(160, 122), "richting": "achter"},
			{"id": "bus", "naar": "busbuik", "vlak": [178, 214, 50, 40], "loop": g(190, 250), "richting": "deur"},
			{"id": "put", "naar": "putbodem", "vlak": [66, 176, 54, 56], "loop": g(110, 240), "richting": "deur"},
			{"id": "haven", "naar": "haven_leeg", "vlak": [234, 252, 36, 42], "loop": g(258, 274), "richting": "rechts"},
			{"id": "wolk", "naar": "wolk", "vlak": [230, 308, 40, 48], "loop": g(252, 336), "richting": "rechts"},
			{"id": "thuis", "naar": "wagon", "vlak": [0, 306, 36, 50], "loop": g(24, 338), "richting": "links"}],
		"grapjes": [
			{"id": "haan", "ding": "haan", "geluid": "zwiep", "zin": "Ik wijs de wind. Vandaag wijs ik post.", "doet": b_("haan", [[1, 260], [0, 260], [1, 260], [0, 260], [2, 700], [0, 100]]),
				"derde_zin": "Een ei? Nee. Een brief. Ik broed hem uit.", "derde": b_("haan", [{"geluid": "papier"}, [3, 1500], [4, 700], [3, 1400], [0, 100]])},
			{"id": "papierwolk", "ding": "papierwolk", "geluid": "papier", "zin": "Ik hang vast. Aan een haan. Dit is niet deftig.", "doet": b_("papierwolk", [{"schud": 2}, [2, 300], [0, 300], [2, 300], [0, 100]]),
				"derde_zin": "Hatsjoe! Daar ging er weer een.", "derde": b_("papierwolk", [[1, 300], [3, 700], {"geluid": "nies"}, [4, 300], {"schud": 3}, {"geluid": "papier"}, [0, 100]])},
			{"id": "potten", "ding": "potten", "geluid": "ritsel", "zin": "Wij hebben dorst. Maar wij klagen niet.", "doet": b_("potten", [[1, 500], [0, 300], [1, 500], [0, 100]]),
				"derde_zin": "Wij zijn van oma. Die praat tegen ons.", "derde": b_("potten", [{"hop": 2}, [1, 400], [0, 300], {"hop": 2}, [1, 400], [0, 100]])},
			{"id": "duin", "ding": "duin", "vlak": [40, 286, 78, 42], "geluid": "papier", "zin": "Sst! Het wordt net spannend.", "doet": b_("duin", [[2, 300], [1, 900], [2, 260], [1, 900], [2, 200], [0, 100]]),
				"derde_zin": "Ik ga zelf wel. Dag post.", "derde": b_("duin", [[3, 420], {"geluid": "papier"}, [4, 300], {"geluid": "zwiep"}, {"schuif": [-40, -70], "ms": 900}, {"weg": true}, {"wacht": 700}, {"beeld": "duin#0", "ms": 60}, {"terug": true}])},
			{"id": "kaas", "ding": "kaas", "geluid": "giechel", "zin": "Sst! Wij zijn de gaten. Er waait post door.", "doet": b_("kaas", [[1, 400], [2, 400], [3, 800], [4, 1100], [3, 400], [1, 300], [0, 100]])},
			{"id": "kraam", "ding": "kraam", "geluid": "papier", "doet": [{"schud": 1}], "derde_zin": "Deze hoed is een brief. Hij staat mij ook.", "derde": b_("kraam", [{"schud": 1}, [2, 300], [1, 1500], [2, 260], [0, 100]])},
			{"id": "postdeur", "ding": "postdeur", "geluid": "klop", "zin": "Ik zit vol. Tot aan mijn klink.", "doet": b_("postdeur", [{"schud": 1}, [1, 260], [0, 200], [1, 260], [0, 100]]),
				"derde_zin": "Eén brief eruit. Zo. Nu pas ik weer.", "derde": b_("postdeur", [{"schud": 1}, [2, 400], {"geluid": "papier"}, [3, 400], [4, 1500], [0, 100]])},
			{"id": "duif", "ding": "duif", "geluid": "koer", "zin": "Roekoe. Ik heb vrij. De post vliegt zelf.", "doet": b_("duif", [[4, 900], [0, 200], [2, 600], [0, 100]]),
				"derde_zin": "Mijn poten zijn moe. Van het kijken.", "derde": b_("duif", [[3, 700], {"geluid": "spetter"}, [1, 200], [3, 600], [2, 700], [0, 100]])},
			{"id": "bootjes", "ding": "bootjes", "als": "rijm_goed", "geluid": "plons", "zin": "Lees mij niet. Ik vaar net zo lekker.", "doet": b_("bootjes", [[1, 260], [2, 260], [3, 260], {"schud": 1}, [0, 100]]),
				"derde_zin": "Ahoi! Ik vaar naar de overkant van de plas.", "derde": b_("bootjes_tor", [[0, 400], [1, 300], [2, 300], [3, 300], [0, 300], [1, 300], [2, 300]]) + b_("bootjes", [[0, 100]])}],
		"verstop": [plekje("achter_duin", 124, 300), plekje("bij_kaas", 54, 218), plekje("bij_zonnebloem", 220, 268), plekje("bij_hoeden", 232, 242), plekje("bij_potten", 138, 226), plekje("bij_wegwijzer", 72, 346)],
	}

## `woldraad` heeft geen `als`: hij komt terwijl het kind erbij staat, dus daar gaat het script over (toestand "").
func bouw() -> void:
	maat(270, 360, O)
	tint = Vector3(0.80, 0.84, 0.90)
	_ver_weg()
	grond("gras", 108)
	vlak(vak(0, 0, 400, 400), "eigen/kei")
	vlak(vak(0, 16, 7, 300), "eigen/stoep")
	vlak(vak(26, 0, 300, 7), "eigen/stoep")
	pad([[-10, -8], [6, 4], [22, 14], [44, 34], [70, 62], [92, 92]], 17, "eigen/loop", {"rafel": 0.2, "ruw": 1.5})                # van de weg omhoog over het plein
	_gevels()
	_boom()
	_midden()
	_links()
	_rechts()
	_regen()
	_licht()
	for d in dingen: if WANNEER.has(d.id): d["als"] = WANNEER[d.id]
	if not avond: _avondplaten()
	for n: String in platen.keys():                                      # wie maar een beeldje heeft, heet in het verhaal zonder nummer
		if n.ends_with("#0") and not platen.has(n.trim_suffix("#0")) and not platen.has(n.trim_suffix("0") + "1"): verschoven(n.trim_suffix("#0"), n, Vector2i.ZERO)

## Een los ding op een schermpixel. id en plaat heten hetzelfde, tenzij `als` erbij staat.
func los(id_: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var q := g(px, py)
	ding(id_, naam, q[0], q[1], beeld, {"als": id_}.merged(op, true))

func _gevels() -> void:
	var o_ := {"los": false}
	zet("gevel", 0, 66, o_.merged({"p": {"om": true, "breed": 24, "hoog": 20, "top": "tuit", "muur": Palet.LILA, "dak": Palet.DAKPAN, "luik": Palet.MINT, "zaad": 4, "nacht": avond, "ramen": [[8, 8, 8, 8]]}}))
	zet("gevel", 0, 44, o_.merged({"p": {"om": true, "breed": 22, "hoog": 26, "top": "klok", "muur": Palet.MINT, "dak": Palet.BLAUW, "luik": Palet.BLAUW, "zaad": 3, "schoorsteen": true, "nacht": avond, "ramen": [[7, 13, 8, 9]]}}))
	zet("gevel", 0, 18, o_.merged({"p": {"om": true, "breed": 26, "hoog": 27, "top": "trap", "muur": [Palet.GEEL[0], Palet.GEEL[0], Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "luik": Palet.ROZE, "zaad": 2, "krakeling": true, "nacht": avond, "deur": 13, "ramen": [[2, 7, 8, 10, 0]]}}))
	zet("gevel", 27, 0, o_.merged({"p": {"breed": 32, "hoog": 35, "top": "trap", "muur": Palet.BAKSTEEN, "dak": Palet.LILA, "luik": Palet.BLAUW, "zaad": 5, "brief": 5, "nacht": avond, "ramen": [[21, 9, 7, 10, 0]]}}))

## De bloesemboom achter de huizen: los, want zijn kleur is die van het dal (toestand boom_goud, boom_rood of boom_roze). Wat achter een gevel zit is eruit geknipt.
func _boom() -> void:
	var plek := pixel(-31, 37)
	for kl in ["roze", "goud", "rood"]:
		var pl: Art.Plaat = _plaat("boom", {"kleur": kl})
		var img: Image = pl.img.duplicate()
		for s: Array in _spullen:
			if s[0] != "gevel": continue
			var w := _plaat("gevel", s[3].p)
			var hoek := pixel(s[1], s[2]) + Vector2i(w.dx, w.dy) - plek - Vector2i(pl.dx, pl.dy)
			for y in img.get_height(): for x in img.get_width():
				var q := Vector2i(x, y) - hoek
				if q.x >= 0 and q.y >= 0 and q.x < w.img.get_width() and q.y < w.img.get_height() and w.img.get_pixelv(q).a > 0.5: img.set_pixel(x, y, Color(0, 0, 0, 0))
		var r := img.get_used_rect()
		platen["boom_" + kl] = Art.Plaat.new(img.get_region(r), pl.dx + r.position.x, pl.dy + r.position.y)
	dingen.append({"id": "boom", "plaat": "boom_roze", "x": -31, "z": 37, "y": 0, "d": 0, "ver": true, "beeld": ["boom_roze"], "ms": 0, "lus": false})

func _midden() -> void:
	los("put", "put", PUT.x, PUT.y, 1, {"blok": [g(92, 214)[0] - 12, g(92, 214)[1] - 12, g(92, 214)[0] + 12, g(92, 214)[1] + 12]})
	beeldje("put_zakt", "put", {"emmer": 1})
	beeldje("put_beneden", "put", {"emmer": 2})
	var q := g(PUT.x, PUT.y)
	ding("molendraad", "molendraad", q[0], q[1], 1, {"d": 13, "blok": false, "schaduw": false})
	ding("emmertje", "emmertje", q[0], q[1] + 9, 1, {"y": 12, "d": 6, "blok": false, "schaduw": false})
	ding("kopje", "kopje", q[0] + 9, q[1] - 2, 3, {"y": 12, "d": 10, "ms": 380, "blok": false, "schaduw": false})
	beeldje("kopje_leeg", "kopje_leeg")
	ding("haan", "haan", q[0], q[1], 5, {"y": TOP, "d": 14, "lus": false, "blok": false, "schaduw": false})
	ding("papierwolk", "papierwolk", q[0], q[1], 3, {"y": TOP + 14, "d": 13, "ms": 620, "blok": false, "schaduw": false})
	for k in [3, 4]: beeldje("papierwolk#%d" % k, "papierwolk", {"beeld": k})
	los("potten", "potten", 84, 236, 2, {"lus": false, "d": 4, "blok": false, "schaduw": false})
	los("bloempot", "bloempot", 122, 248, 1, {"als": "pot_dicht", "p": {"dicht": true}, "blok": false, "schaduw": false})
	for k in [1, 2]: beeldje("pot_dicht#%d" % k, "bloempot", {"dicht": true, "beeld": k})
	for k in 5: beeldje("bloempot#%d" % k, "bloempot", {"beeld": k})
	beeldje("pot_leeg", "bloempot", {"beeld": 5})
	los("stoeltje", "stoeltje", 158, 212)
	los("hoopje", "hoopje", 160, 250, 5, {"lus": false})
	beeldje("hoopje_nat", "hoopje_nat")
	for w: String in ["koek", "lint", "tekening"]: for k in 4: beeldje("hoopje_%s%s" % [w, "" if k == 0 else "_puf#%d" % (k - 1)], "hoopje5", {"wat": w, "beeld": k})

func _links() -> void:
	var k := g(24, 202)
	zet("kraamhout", k[0], k[1], {"p": {"om": true, "rij": Palet.GEEL}})
	ding("duin_kaas", "duin", k[0], k[1], 1, {"als": "duin_kaas", "d": 14, "p": {"wat": "kaas"}, "blok": false, "schaduw": false})
	ding("kaas", "kazen", k[0], k[1], 5, {"als": "kaas", "y": 6, "d": 15, "lus": false, "blok": false, "schaduw": false})
	los("brilbord", "brilbord", 14, 268, 3, {"lus": false, "blok": false, "schaduw": false})
	dingen[-1]["vlak"] = [-2, 246, 18, 24]                           # het bord links, het briefje dat erop hangt rechts: twee vingers ruimte
	beeldje("brilbord_r", "brilbord", {"r": true})
	los("antwoord", "antwoord", 14, 268, 1, {"d": 1, "blok": false, "schaduw": false})
	dingen[-1]["vlak"] = [18, 249, 22, 22]
	los("duin_achter", "duin", 70, 300, 1, {"d": -10, "p": {"wat": "achter"}, "blok": false, "schaduw": false})
	los("duin", "lezer", 98, 318, 7, {"d": 20, "lus": false, "blok": false, "schaduw": false})
	los("duin_voor", "duin", 70, 300, 1, {"d": 10, "p": {"wat": "voor"}, "blok": false, "schaduw": false})
	los("wegwijzer", "wegwijzer", 48, 354, 1, {"blok": false})

func _rechts() -> void:
	var k := g(247, 184)
	zet("toonbank", k[0], k[1])
	ding("duin_hoeden", "duin", k[0], k[1], 1, {"als": "duin_hoeden", "d": 14, "p": {"wat": "hoeden"}, "blok": false, "schaduw": false})
	ding("kraam", "hoeden", k[0] + 1, k[1] + 3, 3, {"als": "kraam", "y": 10, "d": 15, "lus": false, "blok": false, "schaduw": false})
	ding("postdeur", "postdeur", 30, 1, 5, {"lus": false, "d": 20, "blok": false, "schaduw": false})
	los("brievenbus", "bus", 214, 230, 1, {"als": "bus_dik", "blok": [g(214, 230)[0] - 9, g(214, 230)[1] - 8, g(214, 230)[0] + 9, g(214, 230)[1] + 8]})
	dingen[-1]["vlak"] = [176, 150, 66, 62]                          # zijn gezicht; op de klep eronder zit de uitgang
	_schaduw_en_blok("busvorm", g(214, 230)[0], g(214, 230)[1], {"blok": false}, {})
	for q: Array in [[1, {"bol": 1.6, "mond": "bol", "oog": "groot"}], [2, {"bol": -0.6, "mond": "open", "oog": "dicht"}], [3, {"bol": -1.2, "mond": "lach", "oog": "blij"}]]: beeldje("bus_dik#%d" % q[0], "bus", q[1])
	for q: Array in [["brievenbus", {"mond": "lach", "oog": "blij"}], ["brievenbus#1", {"mond": "dicht", "oog": "groot"}], ["brievenbus#2", {"mond": "open", "oog": "dicht", "bol": 0.8}]]: beeldje(q[0], "bus", q[1].merged({"dik": false}))
	var b_us := g(214, 230)
	ding("duif", "duif", b_us[0] - 3, b_us[1], 2, {"y": 33, "d": 4, "ms": 900, "blok": false, "schaduw": false})
	for i in [2, 3, 4]: beeldje("duif#%d" % i, "duif", {"beeld": i})
	los("dierhoed", "dierhoed", 256, 250, 1, {"als": "dierhoed_muts", "blok": false, "p": {"soort": "muts"}})
	for s in ["hoog", "pan"]: beeldje("dierhoed_" + s, "dierhoed", {"soort": s})
	los("uit_buik", "uit_buik", 240, 262, 1, {"als": "uit_zaadje", "d": 2, "blok": false, "schaduw": false, "p": {"soort": "zaadje"}})
	for s in ["zaadje", "bel", "koek"]:
		beeldje("uit_" + s, "uit_buik", {"soort": s})
		beeldje("uit_%s#1" % s, "uit_buik", {"soort": s, "beeld": 1})

func _regen() -> void:
	ding("regenboog", "regenboog", 0, 0, 1, {"ver": true, "schaduw": false})
	ding("post_grond", "post_grond", 0, 0, 1, {"ver": true, "schaduw": false})
	ding("nat", "nat", 0, 0, 1, {"ver": true, "schaduw": false})
	var n := 0
	for id_: String in PLASSEN:
		var q: Vector2 = PLASSEN[id_]
		los(id_, "plas", q.x, q.y, 3, {"ver": true, "ms": 420, "p": {"n": n}, "schaduw": false})
		dingen[-1]["vlak"] = [int(q.x) - 22, int(q.y) - 17, 44, 34]
		beeldje(id_ + "_spat", "plas", {"n": n, "spat": true})
		n += 1
	los("bootjes", "bootjes", 146, 348, 4, {"ver": true, "ms": 520, "schaduw": false})
	for k in 4: beeldje("bootjes_tor#%d" % k, "bootjes", {"beeld": k, "torretje": true})
	los("brievenpap", "brievenpap", 66, 302, 1, {"ver": true, "schaduw": false})
	ding("woldraad", "woldraad", 0, 0, 1, {"ver": true, "schaduw": false})
	var d := g(PUT.x, PUT.y)
	ding("drup", "drup", d[0], d[1], 8, {"y": 33, "d": 16, "ms": 110, "blok": false, "schaduw": false})
	for q: Array in [["dwarrel_a", 128, 236, 1, 150], ["dwarrel_b", 208, 268, 2, 190], ["dwarrel_c", 60, 236, 3, 160]]: los(q[0], "dwarrel", q[1], q[2], 16, {"ms": 190 + int(q[3]) * 20, "d": 40, "p": {"zaad": q[3], "hoog": q[4]}, "blok": false, "schaduw": false})

func _licht() -> void:
	lichtje(3, 31, 12, 74)
	lichtje(3, 56, 12, 60)
	lichtje(50, 3, 14, 70)
	var b_us := g(196, 250)
	lichtje(b_us[0], b_us[1], 8, 60)
	var m := g(150, 290)
	lichtje(m[0], m[1], 0, 150, Color(0.72, 0.78, 1.0))

func _ver_weg() -> void:
	lucht("dag", 108, {"zon": Vector2i(206, 30), "wolken": 0})
	wolk(24, 26, 34, 4)
	verte("heuvels/ver", 104, 30, {"nevel": 0.35, "zaad": 6, "schuif": 30})
	verte("heuvels/velden", 110, 22, {"zaad": 3, "schuif": 130})
	na_grond(_kas_en_wolk)

func _ver_punt(x: int, y: int, k: Color) -> void: if x >= 0 and x < b and y >= 0: punt(x, y, k)

## De weg slingert achter de gevels de heuvel op, naar het glazen dak van de kas met een groene pluim eruit; rechts op zijn heuvel de witte bult die is gaan liggen.
func _kas_en_wolk() -> void:
	for y in range(92, 109):
		var t := (108.0 - y) / 16.0
		var m := 158.0 - sin(t * PI * 1.3) * 5.0 + t * 7.0
		var half := lerpf(12.0, 2.0, sqrt(t))
		for x in range(roundi(m - half), roundi(m + half) + 1): _ver_punt(x, y, Palet.ZAND[1] if absf(x - m) < half - 1.0 else Palet.ZAND[3])
	for y in range(76, 93):                                                    # de kas
		for x in range(152, 177):
			var top := 76.0 + absf(x - 164) * 0.75
			if y < top: continue
			var rib := posmod(x, 5) == 0 or y == 86 or y - top < 1.0
			_ver_punt(x, y, WIT_[0] if rib else (Palet.MINT[1] if x > 164 else Palet.MINT[2]))
	for i in 5:                                                                # de pluim
		var a := -PI / 2.0 + (i - 2) * 0.5
		for j in 12:
			var q := Vector2(161, 77) + Vector2(cos(a), sin(a)) * j + Vector2(0, j * j * 0.05)
			for w in (2 if j < 9 else 1): _ver_punt(roundi(q.x), roundi(q.y) + w, Palet.LOOF[3 if w else 2])
	for q: Array in [[199, 84, 12, 8], [191, 87, 7, 5], [206, 87, 8, 5]]:       # de wolk
		for y in range(-9, 7): for x in range(-16, 17):
			if Vector2(x / float(q[2]), y / float(q[3])).length() < 1.0: _ver_punt(q[0] + x, q[1] + y, Color("#FFFFFF") if y < 1 - x * 0.2 else Palet.LILA[0])
const WIT_: Array = Palet.WITHOUT

func _avondplaten() -> void:
	pass
