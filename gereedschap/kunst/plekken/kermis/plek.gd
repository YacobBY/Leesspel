# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kermis: een draaimolen die op de wind draait, een rode tent, een reuzenrad in de verte, een suikerspinwagen, een
## kop-van-jut en een egel met ballonnen. Er is geen wind, dus alles staat stil: de vlag hangt slap, het windrad op de draaimolen
## ook. Alleen de lampjes knipperen, de ballonnen wiegen. 's Avonds gloeit alles.
## Van achter naar voren: lucht, heuvels, reuzenrad, tent, draaimolen, kop-van-jut en bord, open plein, wagen en egel vooraan.
## "derde" en "derde_zin" in een grapje: bij elke derde tik in plaats van "doet" en "zin".

const MOLEN := [40, 40]
const TENT := [22, -12]
const JUT := [79, 30]
const WAGEN := [73, 132]
const BORD := [21, 63]
const EGEL := [141, 94]

func gegevens() -> Dictionary:
	return {
		"naam": "De kermis", "gebied": "feest", "geluid": "kermis", "avond": true,
		"vloer": [[18, 62], [60, 62], [62, 24], [70, 22], [78, 44], [104, 44], [150, 92], [156, 100], [116, 140], [84, 120], [84, 108], [50, 108], [14, 82]],
		"staan": {"speler": [95, 107, 0], "maatje": [123, 114, 3], "gast": [80, 73, 3]},
		"uitgangen": [
			{"id": "markt", "naar": "markt", "vlak": [234, 224, 36, 44], "loop": [102, 50], "richting": "rechts"},
			{"id": "station", "naar": "station", "vlak": [0, 126, 34, 58], "loop": [19, 79], "richting": "links"}],
		"grapjes": [
			# hij kraakt een stukje vooruit en zakt terug. De derde keer gaat de slak zelf duwen
			{"id": "draaimolen", "ding": "draaimolen", "vlak": [86, 92, 120, 116], "geluid": "knars", "zin": "Ho! Niet zo snel!",
				"doet": [{"beeld": "draaimolen#1", "ms": 350}, {"beeld": "draaimolen#2", "ms": 380}, {"beeld": "draaimolen#3", "ms": 700}, {"geluid": "piep"}, {"beeld": "draaimolen#2", "ms": 380}, {"beeld": "draaimolen#1", "ms": 900}, {"beeld": "draaimolen#0", "ms": 100}],
				"derde_zin": "Dan duw ik zelf wel.",
				"derde": [{"beeld": "draaimolen#4", "ms": 600}, {"beeld": "draaimolen#5", "ms": 400}, {"beeld": "draaimolen#4", "ms": 250}, {"beeld": "draaimolen#5", "ms": 300}, {"geluid": "draaiorgel"}]
					+ _rondjes() + [{"geluid": "plof"}, {"beeld": "draaimolen#6", "ms": 1500}, {"deeltjes": "ster"}, {"beeld": "draaimolen#0", "ms": 100}]},
			# een roffel, een groot woord, en dan ...
			{"id": "tent", "ding": "tentdeur", "vlak": [176, 58, 64, 92], "geluid": "trommel", "zin": "Hier komt de sterke reus!",
				"doet": [{"beeld": "tentdeur#1", "ms": 700}, {"beeld": "tentdeur#2", "ms": 500}, {"beeld": "tentdeur#3", "ms": 800}, {"geluid": "piep"}, {"beeld": "tentdeur#4", "ms": 700}, {"geluid": "toeter"}, {"beeld": "tentdeur#5", "ms": 600},
					{"beeld": "tentdeur#6", "ms": 260}, {"beeld": "tentdeur#5", "ms": 500}, {"deeltjes": "ster"}, {"beeld": "tentdeur#7", "ms": 900}, {"beeld": "tentdeur#1", "ms": 200}, {"beeld": "tentdeur#0", "ms": 100}]},
			{"id": "suikerspin", "ding": "suikerspin", "vlak": [2, 186, 78, 130], "geluid": "bee", "zin": "Bee! Niet aan mij likken!",
				"doet": [{"beeld": "suikerspin#1", "ms": 160}, {"beeld": "suikerspin#3", "ms": 700}, {"beeld": "suikerspin#4", "ms": 900}, {"geluid": "slurp"}, {"beeld": "suikerspin#5", "ms": 450}, {"beeld": "suikerspin#4", "ms": 200}, {"beeld": "suikerspin#5", "ms": 450}, {"deeltjes": "hart"}, {"beeld": "suikerspin#2", "ms": 700}, {"beeld": "suikerspin#1", "ms": 200}, {"beeld": "suikerspin#0", "ms": 100}]},
			{"id": "ballonnen", "ding": "ballonnen", "geluid": "plof", "zin": "Hé! Wie prikt daar steeds?",
				"doet": [{"beeld": "ballonnen#4", "ms": 180}, {"beeld": "ballonnen#5", "ms": 1500}, {"geluid": "zucht"}, {"beeld": "ballonnen#6", "ms": 500}, {"beeld": "ballonnen#7", "ms": 700}, {"geluid": "plop"}, {"beeld": "ballonnen#0", "ms": 100}, {"hop": 3}]},
			# niet hoog genoeg; de derde keer vliegt de bel eraf en komt als een hoed terug
			{"id": "jut", "ding": "jut", "vlak": [220, 88, 50, 136], "geluid": "zwiep",
				"doet": [{"beeld": "jut#1", "ms": 260}, {"geluid": "bonk"}, {"beeld": "jut#2", "ms": 110}, {"geluid": "schuiffluit_op"}, {"beeld": "jut#3", "ms": 160}, {"beeld": "jut#4", "ms": 700}, {"geluid": "schuiffluit_neer"}, {"beeld": "jut#5", "ms": 420}, {"beeld": "jut#0", "ms": 100}],
				"derde_zin": "Wie deed het licht uit?",
				"derde": [{"beeld": "jut#1", "ms": 260}, {"geluid": "bonk"}, {"beeld": "jut#2", "ms": 80}, {"beeld": "jut#3", "ms": 80}, {"beeld": "jut#4", "ms": 80}, {"geluid": "tring"}, {"beeld": "jut#6", "ms": 160}, {"beeld": "jut#7", "ms": 380}, {"deeltjes": "ster"}, {"geluid": "bonk"}, {"beeld": "jut#8", "ms": 1500}, {"beeld": "jut#9", "ms": 900}, {"beeld": "jut#8", "ms": 400}, {"beeld": "jut#0", "ms": 100}]},
			{"id": "reuzenrad", "ding": "reuzenrad", "geluid": "krak",
				"doet": [{"schud": 2}, {"hop": 6}, {"geluid": "rommel"}] + _rol(-1, 9) + [{"wacht": 900}, {"geluid": "boing"}] + _rol(1, 9) + [{"hop": 4}, {"beeld": "reuzenrad_draait#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_molen", "x": 60, "z": 58, "y": 0, "achter": ""},
			{"id": "onder_bord", "x": 32, "z": 76, "y": 0, "achter": "kermisbord"},
			{"id": "bij_jut", "x": 91, "z": 49, "y": 0, "achter": ""},
			{"id": "bij_wagen", "x": 86, "z": 118, "y": 0, "achter": ""},
			{"id": "bij_ballonnen", "x": 134, "z": 104, "y": 0, "achter": ""}],
	}

## De draaimolen draait drie rondjes: steeds sneller, en weer langzamer.
func _rondjes() -> Array:
	var uit: Array = []
	for i in 36: uit.append({"beeld": "draaimolen_draait#%d" % (i % 12), "ms": 130 - mini(i, 9) * 8 if i < 24 else 58 + (i - 24) * 12})
	return uit

## Het reuzenrad rolt weg over de boomtoppen (kant -1 = naar links) en komt terug.
func _rol(kant: int, n: int) -> Array:
	var uit: Array = []
	for i in n:
		uit.append({"beeld": "reuzenrad_draait#%d" % posmod(kant * (i + 1), 4), "ms": 20})
		uit.append({"schuif": [kant * 9, 0], "ms": 70})
	return uit

## Dingen die je op een pixel neerzet, ver weg.
func _op(px: int, py: int) -> Array:
	var q := voxel(px, py)
	return [q.x, q.y]

func bouw() -> void:
	maat(270, 360, Vector2i(146, 98))
	var n := avond
	# --- ver weg: heuvels, het reuzenrad achter de heg, woonwagens op het veld
	lucht("dag", 112, {"zon": Vector2i(106, 50), "maan": Vector2i(106, 50)})
	wolk(150, 40, 30, 6)
	wolk(20, 34, 34, 3)
	verte("heuvels/ver", 104, 34, {"nevel": 0.3, "zaad": 9, "schuif": 20})
	verte("heuvels/velden", 108, 24, {"zaad": 5, "schuif": 60, "nevel": 0.05})
	_teken_ver("radvoet", 48, 110)
	verte("bos", 113, 13, {"zaad": 4, "schuif": 10})
	# --- de grond: platgelopen gras met confetti, een zandplein, paden naar de tent en de twee uitgangen
	grond("gras/confetti", 108, {"golf": 2.0})
	pad([[-6, 72], [20, 74], [40, 78], [70, 78], [96, 62], [130, 26]], 20)
	pad([[92, 66], [74, 40], [50, 14]], 14)
	vlak(ovaal(98, 92, 34, 30).ruw(3.0), "eigen/plein", {"rafel": 0.4})
	for q in [[11, Palet.GEEL[3]], [8, Palet.ROOD[1].lerp(Palet.ROOD[2], 0.6)]]:       # een loper voor de grote ster in de tent
		vlak(strook([[TENT[0] + 14, TENT[1] + 14], [TENT[0] + 31, TENT[1] + 31]], q[0] - 1), "tapijt", {"kleur": q[1]})
	strooi(["spriet", "pol", "spriet_hoog"], overal(), 70, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 14, {"op": ["gras"], "groep": 3})
	strooi(["confetti_r", "confetti_b", "confetti_y", "confetti_p"], zonder(overal(), ovaal(98, 92, 30, 26)), 30, {"op": ["aarde"]})      # het midden blijft rustig
	# --- op het veld achter staan de woonwagens
	for q in [[72, 119, Palet.MINT], [14, 128, Palet.BLAUW]]:
		var w := _op(q[0], q[1])
		zet("woonwagen", w[0], w[1], {"ver": true, "p": {"rij": q[2], "nacht": n}})
	na_grond(_slakkenspoor)
	# --- de tent, de draaimolen, de kop-van-jut
	zet("tent", TENT[0], TENT[1], {"p": {"nacht": n}})
	ding("tentdeur", "tentdeur", TENT[0], TENT[1], 8, {"lus": false, "d": 36, "blok": false})
	zet("molenvoet", MOLEN[0], MOLEN[1], {"d": -2, "los": false})
	ding("draaimolen", "draaimolen", MOLEN[0], MOLEN[1], 7, {"lus": false, "blok": false, "schaduw": false})
	for k in 12: beeldje("draaimolen_draait#%d" % k, "draaimolen", {"rond": k})
	zet("molendak", MOLEN[0], MOLEN[1], {"p": {"nacht": n}, "y": 28, "d": 2, "schaduw": false, "blok": false, "los": true})
	zet("jut_toren", JUT[0], JUT[1])
	ding("jut", "jut", JUT[0], JUT[1], 10, {"lus": false, "d": 8, "blok": false})
	# --- vooraan: de suikerspinwagen, het bord, de egel
	ding("kermisbord", "kermisbord", BORD[0], BORD[1], 1, {"p": {"om": true}})
	beeldje("kermisbord_licht", "kermisbord", {"om": true, "licht": true})                     # aflevering 2: Ebbe stootte ertegen, er viel iets af, en nu brandt het
	zet("suikerwagen", WAGEN[0], WAGEN[1], {"p": {"nacht": n}})
	ding("suikerspin", "suikerspin", WAGEN[0] - 1, WAGEN[1], 6, {"y": 32, "d": 4, "lus": false, "blok": false, "schaduw": false})
	zet("kistje", EGEL[0], EGEL[1])
	ding("ballonnen", "ballonnen", EGEL[0], EGEL[1], 4, {"y": 5, "d": 2, "ms": 420})
	for k in range(4, 8): beeldje("ballonnen#%d" % k, "ballonnen", {"beeld": k})
	# --- het rad is een los ding: het rolt weg
	var rad := _op(48, 70)
	ding("reuzenrad", "reuzenrad", rad[0], rad[1], 4, {"als": "reuzenrad_draait", "ver": true, "lus": false})
	# --- lampjes: ze knipperen om en om
	ding("daklampjes", "daklampjes", MOLEN[0], MOLEN[1], 3, {"y": 28, "d": 3, "ms": 420, "p": {"zonder_rand": true}, "blok": false, "schaduw": false})
	_snoer("snoer_a", Vector2i(-4, 2), Vector2i(214, 14), 26.0)
	_snoer("snoer_b", Vector2i(214, 14), Vector2i(276, 26), 10.0)
	vooraan("gras_voor", -12, 368, {"zaad": 3, "breed": 20, "bloem": Palet.GEEL[0]})
	# --- 's avonds: de draaimolen gloeit van binnen, en alles eromheen krijgt daar wat van mee
	lichtje(MOLEN[0], MOLEN[1], 14, 92)
	lichtje(MOLEN[0] + 24, MOLEN[1] + 24, 0, 96)
	lichtje(TENT[0] + 17, TENT[1] + 17, 8, 48)
	lichtje(TENT[0], TENT[1], 30, 66)
	lichtje(WAGEN[0] + 8, WAGEN[1], 18, 66)
	lichtje(WAGEN[0], WAGEN[1], 46, 44)
	lichtje(JUT[0], JUT[1], 48, 50)
	lichtje(MOLEN[0], MOLEN[1], 58, 40)
	lichtje(JUT[0], JUT[1], 14, 40)
	lichtje(rad[0], rad[1], 0, 50)
	if not avond: _avondplaten()

## Een getekend plaatje meteen in de verte, tussen lucht() en verte() in; (px, py) is zijn voetpunt.
func _teken_ver(naam: String, px: int, py: int) -> void:
	var q := _plaat(naam, {})
	for y in q.img.get_height():
		for x in q.img.get_width():
			var c := q.img.get_pixel(x, y)
			if c.a < 0.5: continue
			var i := (py + q.dy + y) * b + px + q.dx + x
			punt(px + q.dx + x, py + q.dy + y, c)
			if i >= 0 and i < _laag.size(): _laag[i] = VERTE

## Wat verraadt wie er woont: een zilveren slakkenspoor naar de draaimolen.
func _slakkenspoor() -> void:
	var weg := [Vector2(30, 122), Vector2(40, 104), Vector2(28, 94), Vector2(44, 84), Vector2(34, 74), Vector2(38, 63)]
	var stap := 0
	for i in weg.size() - 1:
		for t in 30:
			var q: Vector2 = (weg[i] as Vector2).cubic_interpolate(weg[i + 1], weg[maxi(0, i - 1)], weg[mini(weg.size() - 1, i + 2)], t / 30.0)
			var p := pixel(q.x, q.y)
			stap += 1
			var glim := (stap / 5) % 4 == 0
			for x in 3: punt(p.x + x, p.y, Palet.SNEEUW[0], 0.85 if glim and x == 1 else 0.42)

## Een draad met lampjes van pixel a naar pixel c; de lampjes die even uit zijn liggen er als lusje overheen.
func _snoer(naam: String, a: Vector2i, c: Vector2i, zak: float) -> void:
	var q := _op(a.x, a.y)
	var p := {"dx": c.x - a.x, "dy": c.y - a.y, "zak": zak}
	zet("snoer", q[0], q[1], {"ver": true, "p": p})
	ding(naam, "snoer", q[0], q[1], 3, {"als": naam, "ver": true, "p": p, "ms": 640})

## De vaste dingen die ook los meegaan krijgen hun avondplaat uit de avondversie zelf: daar branden de lampjes.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if not d.has("avond") or not str(d.id).begins_with("vast_"): continue
		var s: Array = avond_._spullen[int(str(d.id).substr(5))]
		platen[d.avond] = avond_.uitsnede(avond_._plaat(s[0], s[3].get("p", {})), avond_.pixel(s[1], s[2], s[3].get("y", 0.0)))

## De losse dingen die in het licht staan krijgen ook een avondplaat. Wat vanzelf beweegt (de ballonnen) niet, dat zou knipperen.
func _avondplaten() -> void:
	for d in dingen:
		if not d.id in ["draaimolen", "tentdeur", "jut", "suikerspin", "kermisbord", "reuzenrad"]: continue
		var naam: String = d.beeld[0]
		var q: Art.Plaat = platen[naam]
		if d.id in ["draaimolen", "reuzenrad"]: q = _plaat(d.id, {"beeld": 0, "nacht": true})
		platen[naam + "@avond"] = uitsnede(q, pixel(d.x, d.z, d.y))
		if d.id == "kermisbord": platen["kermisbord_licht@avond"] = uitsnede(platen["kermisbord_licht"], pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
