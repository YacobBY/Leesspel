# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het strand: een brede plek (405). Links een gestrand schip waar een inktvis en een meeuw wonen, rechts de vuurtoren op zijn stenen
## voet, met daarnaast de grot in de rots. Vooraan een rotspoel met een boze krab, een parasol met een zeehond, en een zandkasteel dat
## meer blijkt te zijn dan een zandkasteel. Het midden is leeg: daar is straks het feest.
## Er staat geen wind (dat hoort bij het verhaal), dus het zeil en het vlaggetje hangen slap. Alleen de zee gaat door.

const Water := preload("res://texturen/water.gd")
const Zee := preload("res://texturen/zee.gd")
const Eigen := preload("modellen.gd")

const WRAK := Vector2(28, 73)          ## het midden van het wrak
const TOREN := Vector2(88, 17)
const POEL := Vector2(110, 54)

var _zee: RefCounted                   ## het gebied van de zee; de branding rekent ermee

func gegevens() -> Dictionary:
	return {
		"naam": "Het strand", "gebied": "water", "geluid": "zee", "avond": true,
		"vloer": [[50, 24], [64, 24], [72, 36], [104, 36], [110, 74], [142, 78], [148, 104], [120, 134], [103, 150], [82, 171], [72, 165], [56, 148], [52, 108], [56, 84], [54, 50]],
		"staan": {"speler": [109, 103, 0], "maatje": [96, 121, 0], "gast": [84, 48, 3],
			# het feest: samen passen ze in een raam van 270 breed; wie vooraan staat kijkt naar het midden
			"feest": [94, 76, 0], "feest_dons": [66, 84, 0], "feest_bol": [58, 54, 0], "feest_knol": [128, 82, 3], "feest_dommel": [54, 25, 0],
			"feest_roest": [135, 111, 2], "feest_flap": [116, 132, 1], "feest_tjilp": [82, 106, 0]},
		"uitgangen": [
			{"id": "haven", "naar": "haven", "vlak": [0, 288, 34, 66], "loop": [79, 164], "richting": "links"},
			{"id": "grot", "naar": "grot", "vlak": [262, 96, 48, 64], "loop": [54, 28], "richting": "achter"},
			{"id": "vuurtoren", "naar": "vuurtoren", "vlak": [310, 60, 58, 150], "loop": [87, 40], "richting": "deur"}],
		"grapjes": [
			{"id": "poel", "ding": "krab", "vlak": [260, 214, 104, 74], "geluid": "klik", "zin": "Kijken mag. Knijpen doe ik.",
				"doet": [{"beeld": "krab#2", "ms": 240}, {"beeld": "krab#3", "ms": 130}, {"geluid": "klik"}, {"beeld": "krab#2", "ms": 140}, {"beeld": "krab#3", "ms": 130}, {"schuif": [10, 5], "ms": 260},
					{"beeld": "krab#4", "ms": 220}, {"beeld": "krab#5", "ms": 120}, {"geluid": "klik"}, {"beeld": "krab#4", "ms": 140}, {"beeld": "krab#5", "ms": 120}, {"deeltjes": "druppel"}, {"beeld": "krab#0", "ms": 200}, {"schuif": [-10, -5], "ms": 260}]},
			{"id": "wrakhout", "ding": "inktvis", "vlak": [62, 104, 122, 116], "geluid": "klop", "zin": "Stap in, we varen zo weg!",
				"doet": [{"beeld": "inktvis#1", "ms": 140}, {"beeld": "inktvis#0", "ms": 340}, {"geluid": "plop"}, {"beeld": "inktvis#2", "ms": 380}, {"hop": 4}, {"beeld": "inktvis#3", "ms": 420}, {"geluid": "scheepshoorn"},
					{"beeld": "inktvis#4", "ms": 260}, {"beeld": "inktvis#3", "ms": 200}, {"beeld": "inktvis#4", "ms": 600}, {"beeld": "inktvis#5", "ms": 600}, {"beeld": "inktvis#2", "ms": 260}, {"geluid": "bubbel"}, {"beeld": "inktvis#0", "ms": 100}]},
			{"id": "kasteel", "ding": "kasteel", "geluid": "plof",
				"doet": [{"schud": 1}, {"deeltjes": "stof"}, {"beeld": "kasteel#1", "ms": 700}, {"beeld": "kasteel#0", "ms": 300}, {"beeld": "kasteel#2", "ms": 900}, {"geluid": "piep"}, {"beeld": "kasteel#0", "ms": 100}],
				"derde_zin": "Stil! Ik ben een kasteel.",
				"derde": [{"beeld": "kasteel#2", "ms": 400}, {"geluid": "schuiffluit_op"}, {"schud": 2}, {"beeld": "kasteel#3", "ms": 300}, {"deeltjes": "stof"}, {"schuif": [-6, 3], "ms": 170}, {"beeld": "kasteel#4", "ms": 60}, {"schuif": [-6, 3], "ms": 170},
					{"beeld": "kasteel#3", "ms": 60}, {"schuif": [-6, 3], "ms": 170}, {"beeld": "kasteel#5", "ms": 500}, {"beeld": "kasteel#4", "ms": 60}, {"schuif": [6, -3], "ms": 170}, {"beeld": "kasteel#3", "ms": 60}, {"schuif": [6, -3], "ms": 170},
					{"beeld": "kasteel#4", "ms": 60}, {"schuif": [6, -3], "ms": 170}, {"beeld": "kasteel#5", "ms": 260}, {"geluid": "plof"}, {"beeld": "kasteel#0", "ms": 100}, {"deeltjes": "stof"}]},
			{"id": "parasol", "ding": "parasol", "geluid": "snurk", "zin": "Wie doet daar het licht uit?",
				"doet": [{"schud": 1}, {"beeld": "parasol#2", "ms": 160}, {"geluid": "plof"}, {"beeld": "parasol#3", "ms": 900}, {"beeld": "parasol#4", "ms": 500}, {"beeld": "parasol#5", "ms": 420}, {"beeld": "parasol#4", "ms": 420},
					{"geluid": "schuiffluit_op"}, {"beeld": "parasol#2", "ms": 130}, {"beeld": "parasol#6", "ms": 1200}, {"geluid": "gaap"}, {"beeld": "parasol#0", "ms": 100}]},
			{"id": "bal", "ding": "bal", "geluid": "bubbel",
				"doet": [{"beeld": "bal#1", "ms": 420}, {"beeld": "bal#2", "ms": 480}, {"geluid": "spetter"}, {"beeld": "bal#3", "ms": 170}, {"beeld": "bal#4", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "bal#3", "ms": 170}, {"beeld": "bal#4", "ms": 260},
					{"beeld": "bal#5", "ms": 170}, {"geluid": "stuiter"}, {"beeld": "bal#6", "ms": 1000}, {"beeld": "bal#1", "ms": 320}, {"geluid": "plons"}, {"beeld": "bal#0", "ms": 100}]},
			{"id": "meeuw", "ding": "meeuw", "geluid": "meeuw", "zin": "Dat is geen vis! Wel lekker.",
				"doet": [{"beeld": "meeuw#1", "ms": 420}, {"geluid": "vleugels"}, {"beeld": "meeuw#2", "ms": 20}, {"schuif": [-12, -8], "ms": 150}, {"beeld": "meeuw#3", "ms": 20}, {"schuif": [-14, -4], "ms": 150}, {"beeld": "meeuw#2", "ms": 20}, {"schuif": [-14, 8], "ms": 160},
					{"beeld": "meeuw#3", "ms": 20}, {"schuif": [-8, 32], "ms": 260}, {"geluid": "plons"}, {"deeltjes": "druppel"}, {"beeld": "meeuw#4", "ms": 20}, {"schuif": [8, -20], "ms": 190}, {"beeld": "meeuw#5", "ms": 20}, {"schuif": [14, -14], "ms": 170},
					{"beeld": "meeuw#4", "ms": 20}, {"schuif": [14, -2], "ms": 160}, {"beeld": "meeuw#5", "ms": 20}, {"schuif": [12, 8], "ms": 160}, {"beeld": "meeuw#6", "ms": 700}, {"hop": 5}, {"geluid": "plof"}, {"beeld": "meeuw#7", "ms": 1300}, {"geluid": "slurp"}, {"beeld": "meeuw#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_hout", "x": 62, "z": 70, "y": 0, "achter": ""},
			{"id": "op_zand", "x": 80, "z": 60, "y": 0, "achter": ""},
			{"id": "bij_kasteel", "x": 138, "z": 92, "y": 0, "achter": ""},
			{"id": "bij_bord", "x": 57, "z": 36, "y": 0, "achter": ""},
			{"id": "badlaken", "x": 92, "z": 138, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(405, 360, Vector2i(200, 96))
	lucht("dag", 96, {"zon": Vector2i(232, 38), "maan": Vector2i(232, 38)})
	verte("wolken", 93, 34, {"zaad": 3, "nevel": 0.2, "schuif": 40})
	if avond: _straal(Vector2(342, 71), Vector2(-10, 6), Vector2(-10, 70))
	verte("zee/zeilen", 122, 39, {"zaad": 4, "schuif": 20})
	grond("zand", 114)
	# --- de rots achteraan, met daarboven duingras
	verhoog(veelhoek([[34, 5], [120, 5], [120, -64], [84, -56], [62, -36], [42, -16]]).ruw(2.6, 9.0, 4), 58, 0.0, {"zij": "rots", "top": "gras/wei"})
	verhoog(veelhoek([[25, 8], [36, 8], [38, -12], [28, -8]]).ruw(2.0, 6.0, 7), 26, 0.0, {"zij": "rots", "top": "gras/wei"})
	verhoog(ovaal(158, 32, 42, 26), 20, 26.0, {"top": "zand/duin"})
	# --- de zee
	_zee = samen(veelhoek([[-200, -200], [60, -200], [36, -10], [27, 8], [26, 34], [30, 62], [27, 96], [23, 126], [20, 170], [20, 260], [-200, 260]]).ruw(2.2, 15.0, 2), ovaal(-200, -200, 1, 1))
	water(_zee, {"soort": "water/zee", "diep": 4, "oever": "zand/nat", "oeverbreed": 13.5})
	vlak(strook([[42, 26], [46, 64], [42, 100], [36, 150]], 5).ruw(2.0, 10.0), "zand/vloed", {"rafel": 0.6})
	strooi(["schelp", "schelp_wit", "zeester", "kiezel", "kiezels"], overal(), 34, {"op": ["zand"]})
	strooi(["helm", "helm_kort"], vak(70, -60, 130, 4), 40, {"op": ["gras"]})
	# --- vaste dingen
	zet("grotmond", 48, 9, {"y": 0, "blok": false, "schaduw": false})
	zet("vuurtoren", TOREN.x, TOREN.y, {"p": {"aan": avond}, "los": false})
	for q in [[128, 36, 34, 30, 1], [140, 46, 40, 34, 2], [146, 30, 34, 30, 3], [122, 28, 26, 24, 4]]: zet("helm", q[0], q[1], {"p": {"breed": q[2], "hoog": q[3], "n": 34, "zaad": q[4]}})
	for q in [[66, -28, 22, 18, 6], [83, -12, 30, 26, 7]]: zet("helm", q[0], q[1], {"p": {"breed": q[2], "hoog": q[3], "n": 26, "zaad": q[4]}})
	ding("strandbord", "krabbord", 50, 42)
	ding("wrakhout", "wrak", WRAK.x, WRAK.y, 1, {"d": -14})
	ding("poel", "poel", POEL.x, POEL.y, 1, {"als": "poel_leeg"})
	platen["poel_leeg"] = platen["poel_leeg#0"]
	platen.erase("poel_leeg#0")
	dingen[-1].plaat = "poel_leeg"
	dingen[-1].beeld = ["poel_leeg"]
	beeldje("poel_fles", "poel", {"fles": true})
	# --- wie er woont
	ding("krab", "krab", POEL.x - 4, POEL.y - 4, 6, {"y": 4, "d": 9, "p": {"draai": 3}, "lus": false, "blok": false})
	var g := Eigen.gat_plek()
	ding("inktvis", "inktvis", WRAK.x + g.x, WRAK.y + g.z, 6, {"y": g.y - 8.0, "d": 10, "lus": false, "blok": false, "schaduw": false})
	var n := Eigen.nest()
	ding("meeuw", "meeuw", WRAK.x + n.x, WRAK.y + n.z, 8, {"y": n.y, "d": 12, "lus": false, "blok": false, "schaduw": false})
	ding("kasteel", "kasteel", 156, 80, 6, {"p": {"draai": 3}, "lus": false})
	ding("parasol", "zonnebader", 74, 134, 7, {"als": "parasol", "lus": false})
	ding("bal", "walvis", -24, 58, 7, {"als": "bal", "y": -2, "lus": false, "deint": 1, "ms": 300, "blok": false})
	ding("vliegers", "leeg", -28, -28, 1, {"ver": true})
	ding("poelglans", "poel_glans", POEL.x + 4, POEL.y + 4, 4, {"y": 2, "d": 6, "ms": 460, "blok": false})
	ding("grotglans", "glinster", 50, 12, 4, {"y": 9, "ms": 520, "blok": false})
	# slapen, knipperen
	_lus("inktvis", [0, 0, 0, 0, 0, 1], 420)
	_lus("parasol", [0, 1], 900)
	_lus("krab", [0, 0, 0, 0, 0, 0, 1], 300)
	# het feest: een klein leeg stoeltje voor wie nooit komt (toestand "stoeltje_s"; anders is er niets te zien)
	ding("stoeltje_s", "leeg", 74, 60, 1, {"als": "stoeltje_weg", "blok": false, "schaduw": false})
	beeldje("stoeltje_s", "stoeltje_s")
	# het feest: vliegers in de lucht als de wind terug is (toestand "vliegers_op"), en 's avonds een snoer lampions
	for k in 4: beeldje("vliegers_op#%d" % k, "vliegers", {"beeld": k})
	if avond: zet("lampions", -11.5, 1.5, {"d": 100, "y": 0, "p": {"breed": 144, "val": 6, "zak": 36, "n": 8}})
	# --- helemaal vooraan
	vooraan("helm", 66, 382, {"breed": 34, "hoog": 40, "n": 50, "zaad": 11})
	vooraan("helm", 398, 374, {"breed": 44, "hoog": 52, "n": 70, "zaad": 12})
	# --- 's avonds: de lamp, het raampje in de deur, en onder de lampions
	lichtje(TOREN.x, TOREN.y, 65, 52)
	lichtje(TOREN.x, TOREN.y + 12, 18, 34)
	for q in [[196, 122, 22], [232, 134, 38], [268, 134, 38], [300, 118, 30], [206, 186, 42], [246, 206, 54], [286, 200, 36]]: lichtjes.append([Vector2i(q[0], q[1]), q[2], Palet.LICHT_D])
	# --- de zee beweegt
	na_grond(_pootjes)
	na_grond(_branding)
	Water.beweeg(self, {"soort": "zee", "schuim": false, "dicht": 12, "ms": 420})

## Laat een ding dat een grapje heeft tussendoor zachtjes bewegen: de beeldjes `rij` om de beurt.
func _lus(ding_id: String, rij: Array, ms: int) -> void:
	for d in dingen:
		if d.id != ding_id: continue
		var als: String = d.plaat.get_slice("#", 0)
		d.beeld = rij.map(func(k): return "%s#%d" % [als, k])
		d.ms = ms
		d.lus = true

## De lichtbundel van de vuurtoren, 's avonds: een driehoek van de lamp naar twee punten ver weg, in twee trapjes.
func _straal(lamp: Vector2, boven: Vector2, onder: Vector2) -> void:
	for x in range(0, int(lamp.x)):
		var t := (lamp.x - x) / (lamp.x - boven.x)
		var y0 := lerpf(lamp.y - 3.0, boven.y, t)
		var y1 := lerpf(lamp.y + 3.0, onder.y, t)
		for y in range(int(y0), int(y1) + 1):
			var m := minf(y - y0, y1 - y) / maxf(1.0, y1 - y0)
			punt(x, y, Palet.LICHT, (0.50 if m > 0.24 else 0.26) * (1.0 - t * 0.5))

## Een spoor van heel veel kleine pootjes, van de rand van het beeld naar het kasteel. Wie goed kijkt weet het dus al.
func _pootjes() -> void:
	var lijn := [Vector2(142, 132), Vector2(138, 116), Vector2(142, 102), Vector2(150, 90)]
	var stap := 0
	for i in lijn.size() - 1:
		var a: Vector2 = lijn[i]
		var n := int(a.distance_to(lijn[i + 1]) / 3.0)
		var dwars: Vector2 = (lijn[i + 1] - a).normalized().orthogonal()
		for k in n:
			stap += 1
			var kant := 1.0 if stap % 2 else -1.0
			var m: Vector2 = a.lerp(lijn[i + 1], float(k) / n)
			for d: float in [3.4, 5.6]:
				var p := pixel(m.x + dwars.x * d * kant, m.y + dwars.y * d * kant)
				for dx in 2:
					punt(p.x + dx, p.y, Palet.ZAND[4])
					punt(p.x + dx, p.y + 1, Palet.ZAND[0])

## De branding: een golf komt aanrollen, loopt het natte zand op en trekt weer terug. Acht beeldjes, schuin langs de kust verschoven.
func _branding() -> void:
	if avond: return
	const N := 8
	var bij: Array = []
	for k in N: bij.append({})
	var bezet := Water._bezet(self)
	for y in range(114, h):
		for x in b:
			var q := y * b + x
			if _cel[q] < 0 or bezet[q] or not (_laag[q] == GROND or _laag[q] == WATER): continue
			var i := _cel[q]
			if _hg[i] > 0: continue
			var p := voxel(x, y + _hg[i])
			var a: float = _zee.af(p.x, p.y)
			if a > 15.0 or a < -20.0: continue
			for k in N:
				var c = _golfkleur(a, fposmod(k + p.y / 24.0, float(N)) / N, x, y, p.y)
				if c != null: bij[k][Vector2i(x, y)] = c
	Water.los_ding(self, "branding", bij, 330)

## Kleur van een pixel op `a` voxels van de waterlijn (onder nul = zee) op tijdstip t (0..1), of null.
func _golfkleur(a: float, t: float, x: int, y: int, langs: float):
	var wat := (Ruis.vlek(langs, 3.0, 9.0, 40) - 0.5) * 3.0
	# de golf die op het strand loopt: snel op, langzaam terug
	var op := sin(minf(1.0, t / 0.42) * PI / 2.0) if t < 0.42 else 0.5 + 0.5 * cos((t - 0.42) / 0.58 * PI)
	var rand := -1.5 + op * (12.0 + wat)
	if a <= rand and a > -1.5:
		var d := rand - a
		if d < 1.1 or (d < 2.4 and t < 0.6 and Ruis.punt(x >> 1, y, 5) < 0.55): return Color("#FBFFFA")
		if d < 4.0: return Palet.ZEE[0].lerp(Palet.ZAND[2], 0.35)
		if Ruis.punt(x / 3, y, 8) < 0.10: return Color("#FBFFFA")
		return Palet.ZEE[0] if d < 7.0 else Palet.ZEE[1]
	if a > rand and a < rand + 1.0 and t > 0.5 and Ruis.punt(x >> 1, y, 9) < 0.5: return Palet.ZEE[0]      # wat er blijft liggen
	# de volgende golf rolt al aan
	var kam := -17.0 + t * 15.5 + wat * 0.6
	if a > kam and a < kam + 1.4: return Color("#FBFFFA")
	if a > kam + 1.4 and a < kam + 2.6: return Palet.ZEE[1]
	if a < kam and a > kam - 2.2: return Palet.ZEE[3]
	return null
