# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het perron zonder tijd (aflevering 6, nazomer, helder). Het oude station van de andere kant: het spoor is leeg en je kijkt recht de tunnel in, het
## klapbord met de klok erboven staat achter een groot leeg perron van grijze tegels, en overal is wit waar woorden stonden.
## Twee standen met losse lagen en toestanden. (A) tot `woorden_thuis`; (B) daarna. De trein van vier uur (loco, wagon, rook) komt met `dal_las`.
## Punten op de grond staan als pixels van het beeld: g(px, py).
const O := Vector2i(135, 96)
const VOOR := 27                                   ## de gevel van de hal (x)
const HAL := 78                                    ## het midden van de toren (z)
const MOND := Vector2(9, 2)                        ## het midden van de tunnelmond (x, z)
const KUILEN := [[91, 27], [87, 45], [105, 45]]
const NIET_THUIS := ["niet", "woorden_thuis"]
const NIET_LAS := ["niet", "dal_las"]

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf((s + d)) / 2.0, roundf((s - d)) / 2.0]

static func rij(punten: Array) -> Array: return punten.map(func(q): return g(q[0], q[1]))
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func plekje(naam: String, x: float, z: float, achter := "") -> Dictionary: return {"id": naam, "x": x, "z": z, "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "Het perron", "gebied": "feest", "geluid": "trein", "avond": true,
		"vloer": [[20, 13], [74, 14], [114, 54], [114, 108], [94, 116], [86, 142], [74, 136], [78, 112], [50, 104], [46, 66], [48, 36], [22, 21]],
		"staan": {"speler": sta(112, 290, 0), "maatje": sta(164, 300, 3), "gast": sta(96, 240, 0), "gast2": sta(174, 246, 3), "bij_tunnel": [35, 21, 2]},
		"uitgangen": [
			{"id": "beek", "naar": "beek", "vlak": [0, 288, 48, 56], "loop": g(30, 314), "richting": "links"},
			{"id": "tunnel", "naar": "tunnel", "vlak": [124, 56, 42, 74], "loop": [22, 16], "richting": "achter"},
			{"id": "thuis", "naar": "wagon", "vlak": [232, 262, 38, 62], "loop": [112, 62], "richting": "rechts"}],
		"grapjes": [
			{"id": "vertrekbord", "ding": "vertrekbord", "geluid": "klik", "zin": "Klap, klap, klap. Niets. Ik blader maar wat.",
				"doet": [{"beeld": "klap#1", "ms": 130}, {"beeld": "klap#2", "ms": 130}, {"geluid": "klik"}, {"beeld": "klap#3", "ms": 130}, {"beeld": "klap#1", "ms": 130}, {"geluid": "klik"}, {"beeld": "klap#2", "ms": 130}, {"beeld": "klap#3", "ms": 130}, {"beeld": "vertrekbord_wit#0", "ms": 300}],
				"derde_zin": "O. Een vis. Die zat er nog tussen.",
				"derde": [{"beeld": "klap#1", "ms": 130}, {"beeld": "klap#2", "ms": 130}, {"geluid": "bubbel"}, {"beeld": "vis#0", "ms": 420}, {"beeld": "vis#1", "ms": 420}, {"beeld": "vis#2", "ms": 900}, {"geluid": "klik"}, {"beeld": "klap#3", "ms": 130}, {"beeld": "vertrekbord_wit#0", "ms": 100}]},
			{"id": "klok", "ding": "koekoek", "vlak": [16, 60, 54, 68], "geluid": "tiktak", "zin": "Tik. Tak. Ik doe het nog. Ik heb geen woorden.",
				"doet": [{"beeld": "koekoek#1", "ms": 130}, {"beeld": "koekoek#0", "ms": 700}, {"geluid": "tiktak"}, {"beeld": "koekoek#1", "ms": 130}, {"beeld": "koekoek#0", "ms": 300}],
				"derde_zin": "Koekoek! Vandaag loop ik goed. Dat komt van de schrik.",
				"derde": [{"beeld": "koekoek#1", "ms": 260}, {"beeld": "koekoek#2", "ms": 300}, {"geluid": "tjilp"}, {"beeld": "koekoek#3", "ms": 420}, {"beeld": "koekoek#2", "ms": 240}, {"geluid": "tjilp"}, {"beeld": "koekoek#3", "ms": 700}, {"beeld": "koekoek#2", "ms": 900}, {"beeld": "koekoek#1", "ms": 200}, {"geluid": "bonk"}, {"beeld": "koekoek#0", "ms": 100}]},
			{"id": "koffers", "ding": "koffertje", "vlak": [0, 198, 54, 74], "geluid": "klik", "zin": "Sst! Er staat geen naam op ons. Wij zijn vrij.", "doet": [{"schud": 1}, {"hop": 3}, {"wacht": 300}, {"hop": 2}],
				"derde_zin": "Ik ga op reis. Alleen. Dag!",
				"derde": [{"schud": 2}, {"geluid": "plop"}, {"beeld": "koffertje#1", "ms": 500}, {"beeld": "koffertje#2", "ms": 60}, {"schuif": [6, 3], "ms": 180}, {"beeld": "koffertje#3", "ms": 60}, {"schuif": [6, 3], "ms": 180}, {"geluid": "boing"}, {"beeld": "koffertje#2", "ms": 60}, {"schuif": [8, 34], "ms": 260}, {"deeltjes": "stof"},
					{"beeld": "koffertje#3", "ms": 60}, {"schuif": [8, 4], "ms": 190}, {"beeld": "koffertje#2", "ms": 60}, {"schuif": [8, 4], "ms": 190}, {"beeld": "koffertje#3", "ms": 60}, {"schuif": [8, 4], "ms": 190}, {"beeld": "koffertje#1", "ms": 900}, {"schuif": [-8, -4], "ms": 260}, {"beeld": "koffertje#2", "ms": 60}, {"schuif": [-16, -8], "ms": 260}, {"schuif": [-8, -34], "ms": 260}, {"schuif": [-12, -6], "ms": 260}, {"geluid": "plof"}, {"beeld": "koffertje#0", "ms": 100}, {"deeltjes": "stof"}]},
			{"id": "wissel", "ding": "wissel", "geluid": "knars", "zin": "Links of rechts? Er staat niets meer bij.",
				"doet": [{"beeld": "wissel#1", "ms": 260}, {"beeld": "wissel#0", "ms": 260}, {"beeld": "wissel#1", "ms": 260}, {"beeld": "wissel#0", "ms": 100}],
				"derde_zin": "Dan kies ik zelf. Vandaag ga ik rechtdoor.",
				"derde": [{"beeld": "wissel#1", "ms": 220}, {"geluid": "boing"}, {"beeld": "wissel#2", "ms": 200}, {"hop": 3}, {"beeld": "wissel#2", "ms": 1500}, {"beeld": "wissel#1", "ms": 200}, {"geluid": "klik"}, {"beeld": "wissel#0", "ms": 100}]},
			{"id": "locje", "ding": "locje", "vlak": [198, 66, 70, 28], "als": NIET_LAS, "geluid": "treinfluit", "zin": "Tsjoek! Ik ben de vroege. Ik oefen alvast.",
				"doet": [{"hop": 2}, {"hop": 2}],
				"derde_zin": "Tsjoek! Roep maar een tijd. Dan kom ik.",
				"derde": [{"geluid": "stoom"}, {"beeld": "locje_vraag", "ms": 1900}, {"beeld": "locje#0", "ms": 100}]},
			{"id": "doek", "ding": "doek", "geluid": "ritsel", "zin": "Ik hang hier voor de gasten. Ik zeg alleen niets.",
				"doet": [{"schud": 1}, {"wacht": 200}, {"schud": 1}], "derde_zin": "Lees mij straks nog eens. Dan sta ik vol.", "derde": [{"hop": 2}, {"schud": 1}, {"hop": 2}]},
			{"id": "tulpen", "ding": "tulpen", "geluid": "ritsel", "zin": "Wij staan in de rij. Voor de trein van vier uur.",
				"doet": [{"beeld": "tulpen#1", "ms": 260}, {"beeld": "tulpen#0", "ms": 260}, {"beeld": "tulpen#1", "ms": 260}, {"beeld": "tulpen#0", "ms": 100}],
				"derde_zin": "Eén van ons is een ui. Raad maar wie.",
				"derde": [{"beeld": "tulpen#1", "ms": 200}, {"geluid": "plop"}, {"beeld": "tulpen#2", "ms": 700}, {"beeld": "tulpen#3", "ms": 1500}, {"beeld": "tulpen#2", "ms": 300}, {"beeld": "tulpen#0", "ms": 100}]},
			{"id": "wagon", "ding": "wagon", "vlak": [168, 62, 44, 62], "als": "dal_las", "geluid": "klop", "zin": "Zijn we er al? Bijna. Ik oefen het zwaaien.",
				"doet": [{"geluid": "deur"}, {"beeld": "wagon#1", "ms": 450}, {"beeld": "wagon#2", "ms": 900}, {"beeld": "wagon#3", "ms": 140}, {"beeld": "wagon#2", "ms": 800}, {"beeld": "wagon#1", "ms": 250}, {"geluid": "bonk"}, {"beeld": "wagon#0", "ms": 100}]}],
		"verstop": [
			plekje("achter_de_koffers", 62, 98, "koffers"),
			plekje("onder_de_bank", 46, 47),
			plekje("bij_de_tulpen", 112, 114, "tulpen"),
			plekje("bij_de_wissel", 74, 27, "wissel"),
			plekje("onder_het_bord", 40, 70),
			plekje("bij_de_kuilen", 109, 76)],
	}

func bouw() -> void:
	maat(270, 360, O)
	_ver_weg()
	_grond()
	_gebouwen()
	_dingen()
	_licht()

func _ver_weg() -> void:
	lucht("dag", 104, {"zon": Vector2i(240, 30), "wolken": 0})
	wolk(222, 64, 28, 5)
	wolk(110, 22, 26, 2)
	verte("heuvels/ver", 98, 22, {"nevel": 0.3, "zaad": 6})
	verte("heuvels/velden", 104, 14, {"zaad": 3, "schuif": 30, "nevel": 0.12})

func _grond() -> void:
	grond("eigen/stoppel", 102, {"golf": 1.0})
	_heuvel()
	var kor := veelhoek([[16, -90], [90, -90], [90, -13], [22, -13]])
	verhoog(kor, 14, 0.0, {"zij": "eigen/halmen", "top": "eigen/koren"})
	vlak(vak(9, -13, 130, -8), "gras")
	vlak(vak(9, 12, 118, 112), "eigen/perron")
	vlak(vak(MOND.x, 12, 118, 15), "eigen/rand")
	vlak(vak(114, 12, 118, 112), "steen/tegel", {"kleur": Palet.WITHOUT[0]})
	vlak(vak(20, 109, 118, 112), "steen/tegel", {"kleur": Palet.WITHOUT[0]})
	# lager dan het perron: het spoor, en rechts en links ervoor
	var bed := vak(MOND.x - 1, -8, 180, 12)
	vlak(bed, "eigen/spoor")
	verhoog(bed, -6, 0.0, {"zij": "steen/blok"})
	var zij := vak(118, -8, 220, 220)
	var gras := vak(-60, 112, 118, 230)
	var weg := strook(rij([[-20, 300], [24, 312], [62, 304], [96, 298]]), 17)
	vlak(zij, "gras")
	vlak(vak(127, 30, 147, 118), "eigen/zijspoor")
	verhoog(zij, -10, 0.0, {"zij": "steen/blok"})
	vlak(gras, "gras")
	verhoog(zonder(gras, weg), -6, 0.0, {"zij": "steen/blok"})
	vlak(weg, "aarde/pad", {"rand": "gras/kort", "rafel": 0.3})
	vlak(vak(MOND.x, 15, 49, 24), "steen/tegel", {"kleur": Palet.STEEN[2]})
	vlak(vak(MOND.x, 15, 48, 23), "eigen/grind")                                          # het pad naar de mond: daar liggen de stenen
	for q in KUILEN:
		vlak(vak(q[0] - 8, q[1] - 8, q[0] + 8, q[1] + 8), "aarde/pad")
		vlak(vak(q[0] - 6, q[1] - 6, q[0] + 6, q[1] + 6), "aarde/akker")
		verhoog(vak(q[0] - 6, q[1] - 6, q[0] + 6, q[1] + 6), -14, 0.0, {"zij": "aarde"})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 120, {"op": ["gras"]})
	strooi(["klaproos", "korenbloem", "madelief_klein"], overal(), 30, {"op": ["gras"], "groep": 3})

func _gebouwen() -> void:
	zet("hal", VOOR, HAL, {"los": false, "d": -60, "p": {"nacht": avond}})
	zet("dakraam", VOOR + 4, HAL, {"y": 67, "los": false, "d": -58, "schaduw": false, "blok": false})
	zet("luifel", VOOR, 60, {"los": false, "d": -20, "p": {"lang": 20}})
	zet("tunnelmond", MOND.x, MOND.y, {"los": false, "d": -30, "blok": false})
	for q in [["struik", -2, -22, 0.6, 5], ["struik", 0, -34, 0.45, 2]]: zet(q[0], q[1], q[2], {"p": {"zaad": q[4], "maat": q[3]}, "los": false, "d": -24})
	zet("stootblok", X_ZIJ, 110, {"y": -5, "blok": false})
	zet("jouw_wagon", X_ZIJ, 68, {"y": -4, "blok": false, "p": {"nacht": avond}})
	for q in KUILEN: zet("leeg", q[0], q[1], {"los": false, "schaduw": false, "blok": [q[0] - 7, q[1] - 7, q[0] + 7, q[1] + 7]})

const X_ZIJ := 137

## Beelden voor een toestand hebben geen #0: `tunnelbord_kras` staat ook in de atlas van aflevering 6, en de motor kijkt eerst hier naar de hele naam.
func _dingen() -> void:
	# --- ver weg: het locje rijdt heen en weer
	var a := voxel(212, 90)
	ding("locje", "locje", a.x, a.y, 1, {"ver": true, "schaduw": false, "blok": false})
	beeldje("locje_vraag", "locje", {"vraag": true})
	_heen_en_weer()
	_als("locje", NIET_LAS)
	# --- de gevel: de klok, het luikje en het grote bord
	ding("klok", "klok", VOOR + 5, HAL, 1, {"als": "klok_tien", "y": 53, "d": -4, "lus": false, "schaduw": false, "blok": false})
	beeldje("klok_half", "klok", {"uur": 11, "min": 30})                # na de ochtendtreinen: half twaalf, net als de laatste trein
	for u in [["klok_vier", 4], ["klok_vijf", 5], ["klok_leeg", 0]]: beeldje(u[0], "klok", {"uur": u[1]})
	ding("seconde", "seconde", VOOR + 5, HAL, 12, {"y": 53, "d": -3, "ms": 1000, "schaduw": false, "blok": false})
	ding("koekoek", "koekoek", VOOR + 5, HAL, 4, {"y": 53, "d": -2, "lus": false, "schaduw": false, "blok": false})
	ding("vertrekbord", "klapbord", VOOR + 6, HAL, 1, {"als": "vertrekbord_wit", "lus": false, "blok": [VOOR, 40, VOOR + 13, 112]})
	beeldje("vertrekbord_drie", "klapbord", {"stand": "drie"})
	beeldje("vertrekbord_vol", "klapbord", {"stand": "vol"})
	for k in [1, 2, 3]: beeldje("klap#%d" % k, "klapbord", {"klap": k})
	for k in 3: beeldje("vis#%d" % k, "klapbord", {"vis": k})
	ding("plankjes", "plankjes", 43, 88, 1, {"als": "plankjes_wit", "lus": false})
	beeldje("plankjes_vol", "plankjes", {"vol": true})
	# --- onder de luifel
	ding("doek", "doek", VOOR + 13, 50, 4, {"als": "doek_leeg", "ms": 420, "d": -4, "schaduw": false, "blok": false})
	for k in 4: beeldje("doek_vol#%d" % k, "doek", {"beeld": k, "vol": true})
	ding("bank", "bank", VOOR + 15, 50, 1, {"als": "bank_leeg", "lus": false})
	for k in 3: beeldje("bank_muziek#%d" % k, "bank", {"beeld": k, "muziek": true})
	ding("hoorn", "hoorn", VOOR + 14, 55, 1, {"y": 37, "d": 2, "schaduw": false, "blok": false})
	# --- bij de tunnel
	ding("hart", "leeg", MOND.x, MOND.y, 1, {"ver": true, "schaduw": false, "blok": false})
	dingen[-1]["vlak"] = [138, 32, 26, 26]
	ding("spoorstenen", "stenen", 30, 17, 1, {"d": -8, "schaduw": false, "blok": false})
	_als("spoorstenen", ["niet", "st_p"])
	ding("kiezels_tunnel", "kiezels", 13, 3, 1, {"d": -4, "y": 0, "schaduw": false, "blok": false})
	_als("kiezels_tunnel", NIET_THUIS)
	ding("tunnelbord", "bord", 53, 17, 1, {"als": "tunnelbord", "p": {"soort": "tunnel"}, "lus": false})
	beeldje("tunnelbord_kras", "bord", {"soort": "tunnel", "kras": true})
	# --- de trein van vier uur
	ding("wagon", "wagon", 17, MOND.y, 6, {"y": -2, "d": -14, "p": {"van": -7}, "lus": false, "blok": false, "schaduw": false})
	ding("loco", "loco", 52, MOND.y, 2, {"y": -2, "d": -14, "ms": 900, "blok": false, "schaduw": false})
	ding("rook", "rook", 64, MOND.y, 8, {"y": 32, "d": -20, "ms": 230, "blok": false, "schaduw": false})
	for n in ["wagon", "loco", "rook"]: _als(n, "dal_las")
	# --- rechts: de kuilen en de wissel
	ding("wissel", "wissel", 74, 20, 3, {"lus": false})
	var m: Array = KUILEN[1]
	ding("kuilen", "vlaggetjes", m[0], m[1], 4, {"ms": 300, "p": {"plekken": KUILEN.map(func(q): return [q[0] - m[0] - 8, q[1] - m[1] + 6])}, "blok": false})
	ding("hoopje", "hoopje", 103, 62, 1, {"lus": false})
	# --- vooraan
	var q := g(18, 264)
	ding("koffers", "koffers", q[0], q[1], 1, {"lus": false})
	beeldje("koffers_kaart", "koffers", {"kaart": true})
	ding("koffertje", "koffertje", q[0] + 8, q[1], 4, {"y": 20, "d": 2, "lus": false, "schaduw": false, "blok": false})
	beeldje("koffertje_kaart", "koffertje", {"kaart": true})
	q = g(66, 332)
	ding("stationsbord", "bord", q[0], q[1], 1, {"p": {"soort": "perron"}, "als": "stationsbord", "lus": false})
	beeldje("stationsbord_kras", "bord", {"soort": "perron", "kras": true})
	vooraan("koren_voor", -6, 361, {"b": 50, "top": 0.1})
	vooraan("koren_voor", 236, 362, {"b": 40, "top": 0.95})
	q = g(132, 351)
	ding("tulpen", "tulpen", q[0], q[1], 4, {"lus": false})

## Het locje schuift van links naar rechts en weer terug; rook en plaats zijn losse beeldjes.
func _heen_en_weer() -> void:
	for r in 3: platen["locje_r#%d" % r] = _plaat("locje", {"rook": r})
	var namen: Array = []
	for i in 40:
		var t := pingpong(i, 20) / 20.0
		var n := "locje_rijdt#%d" % i
		verschoven(n, "locje_r#%d" % (i % 3), Vector2i(roundi(smoothstep(0.0, 1.0, t) * 40.0), 0))
		namen.append(n)
	dingen[-1].merge({"beeld": ["locje#0"] + namen.slice(1), "ms": 320, "lus": true}, true)

func _als(id_: String, wat) -> void:
	for d in dingen: if d.id == id_: d["als"] = wat

## De heuvel met de tunnel. Hij loopt naar rechts af, dan zie je daar het koren en de verte.
static func heuvel(x: float, z: float) -> float:
	var diep := MOND.x - x
	if diep < 2.0: return 0.0
	var u := z - MOND.y
	var breed := smoothstep(-44.0, -6.0, u)
	var achter := 1.0 - smoothstep(0.0, 1.0, (diep - 20.0) / 32.0)
	var voor := smoothstep(0.0, 1.0, (diep - 1.0) / 17.0)
	return 74.0 * breed * achter * lerpf(voor, 0.88 + 0.12 * voor, smoothstep(-23.0, -14.0, u))

func _heuvel() -> void:
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var i := _i(x, z)
			var h_ := heuvel(x, z)
			if h_ <= 0.0: continue
			if _mt[i] < 0 and h_ < 14.0: continue
			_mt[i] = _stof("gras")
			_zy[i] = _stof("aarde")
			_hg[i] = roundi(h_)

func _licht() -> void:
	tint = Vector3(0.66, 0.70, 0.90)
	lichtje(VOOR + 6, HAL, 53, 60)
	lichtje(VOOR + 8, HAL, 20, 66)
	lichtje(VOOR + 14, 50, 26, 54)
	for q in [[246, 262, 52], [150, 232, 46], [214, 330, 30]]:      # het raam van de trein, de lamp onder het afdak op de tegels, en het stootblok
		var hier := g(q[0], q[1])
		lichtje(hier[0], hier[1], 0, q[2])
