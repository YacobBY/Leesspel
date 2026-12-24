# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het hol van Stoer, onder de markt: een ronde kamer, met de poten gegraven en daarna heel netjes gemaakt. Wortels zijn de balken, langs de wand loopt een
## touw op pootjeshoogte. Een schuine straal daglicht valt uit een rond gat in het dak (naast de put) precies op de bolle zak in het midden.
## Twee beelden: het gewone beeld is LICHT (alles warm, de kaarsen branden: na de brieven), avond.png is SCHEMER (alleen de straal en de zak zijn licht, de hoeken bruin).
## De ronde wand en het dak teken ik zelf (_wand), net als in de holle boom.
const Mijn := preload("res://plekken/hol/modellen.gd")
const Tex := preload("res://plekken/hol/texturen.gd")
const Licht := preload("res://texturen/licht.gd")

const M := 60.0                          ## midden van de kamer, voxel (60, 60) = pixel (135, 258)
const R := 53.0
const GANG := {"g": -36.0, "b": 18.5, "h": 31.0}
const GAT := Vector2(152, 37)            ## het gat in het dak: midden en stralen, in pixels
const GAT_R := Vector2(30, 17)
const ZAK := Vector2(140, 268)           ## waar de straal de vloer raakt
const SCHEMER := Vector3(0.55, 0.47, 0.50)
const WORTELS := [[-58.0, 6.5], [-21.0, 6.0], [-1.5, 6.0], [37.5, 7.0], [62.0, 6.0]]      ## [graad langs de wand, dikte in px]

func gegevens() -> Dictionary:
	return {
		"naam": "Het hol", "gebied": "diep", "binnen": true, "geluid": "hol", "avond": true,
		"vloer": [[23, 63], [23, 46], [31, 32], [44, 23], [60, 19], [76, 19], [90, 27], [100, 40], [105, 54], [106, 72], [102, 88], [93, 101], [80, 114], [64, 114], [44, 102], [29, 85]],
		"staan": Mijn.STAAN,
		"eigen_zit": ["rug", "steen"],
		"uitgangen": [{"id": "tunnel", "naar": "tunnel", "vlak": [22, 142, 48, 70], "loop": [26, 64], "richting": "deur"}],
		"grapjes": [
			{"id": "theepot", "ding": "theepot", "geluid": "stoom", "zin": "Pff. Ik trek nog. Niet storen.",
				"doet": [{"schud": 1}, {"beeld": "theepot#4", "ms": 260}, {"beeld": "theepot#5", "ms": 420}, {"beeld": "theepot#6", "ms": 700}, {"beeld": "theepot#0", "ms": 100}],
				"derde_zin": "Hij weet het niet. Sst.",
				"derde": [{"schud": 1}, {"geluid": "klik"}, {"beeld": "theepot#7", "ms": 450}, {"geluid": "plonsje"}, {"beeld": "theepot#8", "ms": 800}, {"beeld": "theepot#9", "ms": 300}, {"beeld": "theepot#8", "ms": 260}, {"beeld": "theepot#9", "ms": 900}, {"beeld": "theepot#7", "ms": 260}, {"geluid": "klik"}, {"beeld": "theepot#0", "ms": 100}]},
			{"id": "gat_dak", "ding": "gat_dak", "geluid": "piep", "zin": "Hallo daar beneden! Is er post?",
				"doet": [{"beeld": "gat_dak#1", "ms": 420}, {"beeld": "gat_dak#2", "ms": 260}, {"beeld": "gat_dak#3", "ms": 260}, {"beeld": "gat_dak#2", "ms": 260}, {"beeld": "gat_dak#3", "ms": 1000}, {"beeld": "gat_dak#1", "ms": 260}, {"beeld": "gat_dak#0", "ms": 100}],
				"derde_zin": "Zo. Dus hier woont het tikje.",
				"derde": [{"geluid": "krak"}, {"beeld": "gat_dak#4", "ms": 500}, {"beeld": "gat_dak#5", "ms": 700}, {"geluid": "tok"}, {"beeld": "gat_dak#6", "ms": 200}, {"beeld": "gat_dak#5", "ms": 260}, {"beeld": "gat_dak#6", "ms": 200}, {"beeld": "gat_dak#5", "ms": 1100}, {"beeld": "gat_dak#4", "ms": 260}, {"deeltjes": "stof"}, {"beeld": "gat_dak#0", "ms": 100}]},
			{"id": "putwand", "ding": "putwand", "vlak": [232, 88, 38, 150], "geluid": "klop", "zin": "Wie woont er naast mijn zee?",
				"doet": [{"beeld": "putwand#1", "ms": 130}, {"beeld": "putwand#0", "ms": 260}, {"geluid": "klop"}, {"beeld": "putwand#1", "ms": 130}, {"beeld": "putwand#0", "ms": 500}, {"geluid": "druppel"}, {"beeld": "putwand#2", "ms": 900}, {"beeld": "putwand#0", "ms": 100}],
				"derde_zin": "Mag ik een klontje lenen, buur?",
				"derde": [{"geluid": "klop"}, {"beeld": "putwand#1", "ms": 160}, {"geluid": "krak"}, {"beeld": "putwand#2", "ms": 450}, {"beeld": "putwand#3", "ms": 350}, {"geluid": "plop"}, {"beeld": "putwand#4", "ms": 500}, {"beeld": "putwand#5", "ms": 280}, {"beeld": "putwand#4", "ms": 280}, {"beeld": "putwand#5", "ms": 900}, {"beeld": "putwand#3", "ms": 220}, {"beeld": "putwand#0", "ms": 100}]},
			{"id": "bed", "ding": "bed", "geluid": "ritsel", "zin": "Ik lag er het eerst.",
				"doet": [{"beeld": "bed#1", "ms": 240}, {"beeld": "bed#2", "ms": 240}, {"beeld": "bed#1", "ms": 240}, {"geluid": "plop"}, {"beeld": "bed#3", "ms": 500}, {"beeld": "bed#4", "ms": 1300}, {"beeld": "bed#3", "ms": 260}, {"beeld": "bed#0", "ms": 100}],
				"derde_zin": "Au. Dat is een hard woord.",
				"derde": [{"beeld": "bed#3", "ms": 350}, {"geluid": "schuiffluit_neer"}, {"beeld": "bed#5", "ms": 140}, {"beeld": "bed#6", "ms": 140}, {"beeld": "bed#7", "ms": 140}, {"beeld": "bed#8", "ms": 140}, {"geluid": "bonk"}, {"beeld": "bed#9", "ms": 600}, {"beeld": "bed#10", "ms": 1500}, {"beeld": "bed#7", "ms": 200}, {"beeld": "bed#6", "ms": 200}, {"beeld": "bed#5", "ms": 200}, {"beeld": "bed#0", "ms": 100}]},
			{"id": "kast", "ding": "kast", "geluid": "kraak", "zin": "Vijf haakjes. Nul hoeden. Ik tel elke dag.",
				"doet": [{"beeld": "kast#1", "ms": 260}, {"beeld": "kast#2", "ms": 500}, {"geluid": "kraak"}, {"beeld": "kast#1", "ms": 260}, {"beeld": "kast#0", "ms": 700}],
				"derde_zin": "Deze is van mij. Niet te leen.",
				"derde": [{"beeld": "kast#3", "ms": 500}, {"beeld": "kast#4", "ms": 600}, {"geluid": "plop"}, {"beeld": "kast#5", "ms": 900}, {"beeld": "kast#6", "ms": 220}, {"beeld": "kast#5", "ms": 220}, {"beeld": "kast#6", "ms": 900}, {"beeld": "kast#3", "ms": 300}, {"beeld": "kast#0", "ms": 100}]},
			{"id": "kap_los", "ding": "kap_los", "geluid": "zwiep", "zin": "Ik ben een kap. Zonder lamp. Ook goed.",
				"doet": [{"beeld": "kap_los#1", "ms": 160}, {"beeld": "kap_los#2", "ms": 160}, {"beeld": "kap_los#1", "ms": 160}, {"geluid": "plof"}, {"beeld": "kap_los#0", "ms": 100}],
				"derde_zin": "Ik ben een lamp. Let maar niet op mij.",
				"derde": [{"beeld": "kap_los#2", "ms": 260}, {"geluid": "piep"}, {"beeld": "kap_los#3", "ms": 800}, {"beeld": "kap_los#4", "ms": 200}, {"beeld": "kap_los#3", "ms": 260}, {"beeld": "kap_los#4", "ms": 200}, {"beeld": "kap_los#3", "ms": 1200}, {"geluid": "giechel"}, {"beeld": "kap_los#2", "ms": 200}, {"beeld": "kap_los#0", "ms": 100}]}],
		"verstop": [
			{"id": "achter_zak", "x": 73, "z": 55, "y": 0, "achter": "zak"},
			{"id": "onder_tafel", "x": 45, "z": 38, "y": 0, "achter": "theepot"},
			{"id": "bij_bed", "x": 47, "z": 87, "y": 0, "achter": ""},
			{"id": "bij_gang", "x": 38, "z": 57, "y": 0, "achter": ""},
			{"id": "onder_plank", "x": 26, "z": 41, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 138))
	tint = SCHEMER
	lucht("dag", 150)
	grond("eigen/leem", 150)
	_elke(overal(), 0.0, func(i: int, _a: float, x: int, z: int) -> void:
		if x + z < 2.0 * M and Vector2(x - M, z - M).length() > R + 1.0: _mt[i] = -1)
	vlak(ovaal(Tex.KLEED.x, Tex.KLEED.y, 25.4, 25.4), "eigen/kleed")
	strooi(["kiezel", "kiezels"], samen(ovaal(28, 70, 8, 12), ovaal(98, 98, 12, 12)), 7, {"op": ["eigen"], "zaad": 4})
	na_grond(_wand)
	# --- aan de wand, van links naar rechts
	op_("bed_tekening", "tekening", 12, 196, 1)
	op_("lichtje", "kaarsnis", 13, 142, 4, {"ms": 320})
	beeldje("lichtje_uit", "kaarsnis", {"uit": true})
	beeldje("leeg", "niets")
	op_("planken", "planken", 97, 188, 1)
	beeldje("planken_leeg", "planken", {"leeg": true})
	op_("mooiste", "mooiste", 108, 116, 1, {"als": "mooiste_koek"})
	beeldje("mooiste_lint", "mooiste", {"soort": "leeg"})
	beeldje("mooiste_tekening", "mooiste", {"soort": "leeg"})
	op_("bezem", "bezem", 76, 104, 1)
	beeldje("bezem_leeg", "bezem", {"leeg": true})
	op_("kast", "kast", 172, 191, 7, {"lus": false})
	for i in Mijn.HAKEN.size():
		var q: Array = Mijn.HAKEN[i]
		op_("haak_%d" % (i + 1), "haak", 172 + q[0], 191 + q[1], 1, {"als": "haak_leeg", "vlak": [172 + q[0] - 16, 191 + q[1] - 6, 33, 33]})
	for h: String in Mijn.HOEDEN: beeldje("haak_" + h, "haak", {"hoed": h})
	op_("blikje", "blikje", 214, 108, 1)
	op_("putwand", "putwand", 270, 238, 6, {"lus": false})
	op_("gaatje", "gaatje", Mijn.GAATJE.x, Mijn.GAATJE.y, 1, {"vlak": [Mijn.GAATJE.x - 15, Mijn.GAATJE.y - 15, 30, 30]})
	op_("gat_dak", "gat_dak", int(GAT.x), int(GAT.y), 7, {"lus": false})
	dingen[-1]["avond"] = "gat_dak#0"                         # buiten is het gewoon dag
	# --- op de vloer
	var v := voxel(112, 223)
	zet("stronktafel", v.x, v.y, {"los": false})
	zet("kopje", v.x + 5, v.y + 6, {"y": 10, "d": 1, "blok": false, "schaduw": false, "los": false})
	ding("theepot", "theepot", v.x - 1.5, v.y + 2, 10, {"y": 10, "d": 2, "lus": false, "ms": 340, "blok": false, "schaduw": false})
	dingen[-1].merge({"beeld": ["theepot#0", "theepot#1", "theepot#2", "theepot#3"], "lus": true}, true)
	ding("kopje2", "kopje", v.x + 5, v.y - 3, 1, {"y": 10, "d": 3, "blok": false, "schaduw": false, "p": {"roos": true}})
	v = voxel(166, 217)
	ding("plankje", "plankje", v.x, v.y, 1, {"als": "plankje_letters", "blok": false})
	beeldje("plankje_leeg", "plankje", {"leeg": true})
	v = voxel(25, 270)
	ding("bed", "bed", v.x, v.y, 11, {"lus": false})
	v = voxel(ZAK.x, ZAK.y - 2)
	ding("zak", "zak", v.x, v.y, 1, {"als": "zak_dicht"})
	beeldje("zak_regel", "zak", {"regel": true})
	beeldje("zak_leeg", "zak", {"leeg": true})
	v = voxel(128, 334)
	ding("doos", "doos", v.x, v.y, 1, {"als": "doos_dicht"})
	beeldje("doos_half", "doos", {"open": 1})
	beeldje("doos_open", "doos", {"open": 2})
	beeldje("doos_leeg", "doos", {"open": 2, "leeg": true})
	v = voxel(78, 206)
	zet("schep", v.x, v.y, {"blok": false, "los": false})
	v = voxel(239, 331)
	ding("kap_los", "kap_los", v.x, v.y, 5, {"lus": false, "blok": false, "schaduw": false})
	for k in 6: beeldje("kap_val#%d" % k, "kap_val", {"beeld": k})
	for k in 2: beeldje("kap_staat#%d" % k, "kap_staat", {"beeld": k})
	for k in 2: beeldje("kap_licht#%d" % k, "kap_staat", {"beeld": k, "licht": true})
	# --- kaarsen: in de schemer zijn ze uit
	for q in [[52, 118, "nis"], [152, 109, ""], [160, 109, "kort"], [8, 262, ""]]: op_("", "kaars", q[0], q[1], 1, {"p": {"aan": not avond, "soort": q[2]}, "vast": true})
	# --- de straal over alles heen, met stofjes erin
	_straal()
	var s := voxel(GAT.x, GAT.y)
	ding("stofjes", "stofjes", s.x, s.y, 4, {"ms": 420, "d": 260, "blok": false, "schaduw": false})
	# --- het licht
	if not avond:
		Licht.schijn(self, voxel(ZAK.x, ZAK.y).x, voxel(ZAK.x, ZAK.y).y, 62, {"sterk": 0.42, "kleur": Licht.WARM})
		for q in [[52, 108, 38], [156, 96, 46], [112, 196, 46], [232, 280, 60]]: Licht.schijn(self, voxel(q[0], q[1]).x + 0.01, voxel(q[0], q[1]).y, q[2], {"sterk": 0.30, "y": 0.01})
	_lampje(ZAK.x, ZAK.y - 8, 88)
	_lampje(ZAK.x + 4, ZAK.y - 80, 40)
	_lampje(GAT.x, GAT.y + 6, 50)
	_lampje(38, 178, 44, Palet.MINT[1])
	vooraan("aardrand", 0, 360, {"kant": 0})
	vooraan("aardrand", 270, 360, {"kant": 1})

func _lampje(px: float, py: float, straal: int, k := Palet.LICHT_D) -> void:
	lichtjes.append([Vector2i(roundi(px), roundi(py)), straal, k])

## Iets plat aan de wand, op een pixel (midden onder, of wat het model zelf als voetpunt neemt). vast = in de achtergrond.
func op_(ding_id: String, naam: String, px: int, py: int, n: int, opties := {}) -> void:
	var v := voxel(px, py)
	if opties.get("vast", false): zet(naam, v.x, v.y, {"ver": true, "p": opties.get("p", {})})
	else:
		var vl = opties.get("vlak")
		opties.erase("vlak")
		ding(ding_id, naam, v.x, v.y, n, {"ver": true}.merged(opties, true))
		if vl != null and not dingen.is_empty() and dingen[-1].id == ding_id: dingen[-1]["vlak"] = vl

# ------------------------------------------------------------------ de straal

func _straal() -> void:
	for k in 2:
		var img := Image.create_empty(130, 270, false, Image.FORMAT_RGBA8)
		var hoek := Vector2i(80, 26)
		for y in 270:
			for x in 130:
				var q := Vector2(x + hoek.x + 0.5, y + hoek.y + 0.5)
				var t := (q.y - GAT.y) / (ZAK.y - GAT.y)
				if t < 0.0: continue
				var m := lerpf(GAT.x, ZAK.x, minf(t, 1.0))
				var br := lerpf(GAT_R.x - 7.0, 40.0, minf(t, 1.0))
				var u := absf(q.x - m) / br
				if t > 1.0: if Vector2((q.x - ZAK.x) / 40.0, (q.y - ZAK.y) / 17.0).length() > 1.0: continue
				if t < 0.06: if Vector2((q.x - GAT.x) / (GAT_R.x - 4.0), (q.y - GAT.y) / (GAT_R.y - 3.0)).length() > 1.0 and u > 1.0: continue
				if u > 1.0: continue
				# drie banen in de straal, zachter naar de kant
				var st := 0.62 + 0.38 * sin((q.x - m) / br * 5.0 + 1.0)
				var s := (1.0 - pow(u, 3.0)) * (0.75 + 0.25 * st)
				s = ceilf(s * 4.0 + (0.45 if (x + y) % 2 else 0.0) - 0.22) / 4.0
				if s <= 0.0: continue
				img.set_pixel(x, y, Color(Licht.WARM, minf(1.0, s) * ((0.24 if k == 0 else 0.36) + 0.14 * t)))
		platen["straal" if k == 0 else "straal@avond"] = Art.Plaat.new(img, hoek.x - o.x, hoek.y - o.y)
	dingen.append({"id": "straal", "plaat": "straal", "x": 0, "z": 0, "y": 0, "d": 124, "ver": false, "beeld": ["straal"], "ms": 0, "lus": false, "avond": "straal@avond"})

# ------------------------------------------------------------------ de ronde wand en het dak

func _in_gang(a: float, y: float, groei := 0.0) -> bool:
	var u: float = (a - deg_to_rad(GANG.g) * R) / (GANG.b / 2.0 + groei)
	if absf(u) >= 1.0: return false
	return y < (GANG.h + groei) * (0.55 + 0.45 * sqrt(1.0 - u * u))

## De lijst om de gang: twee dikke wortels, glad van alle keren dat hij erlangs streek.
func _lijst(a: float, y: float) -> Color:
	if not _in_gang(a, y, 2.0): return Palet.HOUT[6]
	if not _in_gang(a, y, 0.5): return Palet.HOUT[4]
	var links := a < deg_to_rad(GANG.g) * R
	return Palet.HOUT[(3 if links else 2) - (1 if _in_gang(a, y, 1.3) else 0) + (1 if Ruis.vlek(a * 2.0, y, 3.0, 5) > 0.62 else 0)]

func _wand() -> void:
	for px in b:
		var u := (px - o.x + 0.5) / 2.0
		var s := sqrt(2.0 * R * R - u * u)
		var voet := roundi(o.y + 2.0 * M - s)
		var t := asin(u / (sqrt(2.0) * R))
		var a := t * R
		var lijn := _kroon(px)
		for py in range(0, voet):
			var i := py * b + px
			var yp := voet - 1 - py
			_laag[i] = MUUR
			if py < lijn: _kl[i] = Art.rgb(_dak(px, py))
			elif _in_gang(a, yp / 2.0): _kl[i] = _gang(i, px, py, a, yp / 2.0)
			elif _in_gang(a, yp / 2.0, 2.4): _kl[i] = Art.rgb(_lijst(a, yp / 2.0))
			else: _kl[i] = Art.rgb(_muur(px, py, a, yp, t, py - lijn))
	for w: Array in WORTELS: _wortel(w[0], w[1])
	_touw()

func _kroon(px: float) -> int:
	return roundi(84.0 + 26.0 * pow((px - 135.0) / 135.0, 2.0) + (Ruis.vlek(px, 0, 7.0, 12) - 0.5) * 5.0)

## Het dak: donkere aarde, in bogen om het gat glad gestreken en lichter naar het licht toe, met klonten, steentjes en witte worteltjes.
func _dak(px: int, py: int) -> Color:
	var q := Vector2(px - GAT.x, (py - GAT.y) * 1.5)
	var d := q.length() + (Ruis.vlek(px, py, 26.0, 31) - 0.5) * 16.0
	var baan := floori(d / 13.0)
	var in_baan := fposmod(d, 13.0)
	var stuk := Ruis.vlek(q.angle() * 14.0 + 90.0, baan * 5.0, 2.6, 33)
	var t := 3.55 + clampf((d - 50.0) / 60.0, -0.6, 1.25)
	if in_baan < 1.6 and stuk > 0.52: t += 0.62
	elif in_baan < 3.2 and stuk > 0.52: t -= 0.35
	t += (Ruis.vlek(px * 1.2, py * 1.6, 11.0, 35) - 0.5) * 1.3
	t += 0.28 if (px + py) % 2 else 0.0
	var kx := px / 17
	var ky := py / 13
	var h := Ruis.heel(kx, ky, 14)
	if h % 5 == 0:                                           # een steentje dat in de aarde zit
		var m := Vector2(kx * 17 + 4 + (h >> 5) % 9, ky * 13 + 3 + (h >> 9) % 7)
		var e := Vector2((px - m.x) / (2.6 + (h >> 13) % 2), (py - m.y) / 2.0)
		if e.length() < 1.0: return Palet.ROTS[2 if e.x - e.y > 0.1 else 3].lerp(Tex.LEEM[4], 0.25)
		if e.length() < 1.5 and e.y > 0.0: t += 0.7
	return Tex.LEEM[clampi(int(t), 2, 6)]

## De wand: leem in lagen, met bij elkaar drie strepen van een graafpoot, en onderin een rij ronde stenen als plint.
func _muur(px: int, py: int, a: float, yp: int, t: float, onder: int) -> Color:
	var A := a * 2.83 + 400.0
	if yp < 8:                                              # plint van keitjes
		var nr := floori(A / 10.0)
		var hh := 5.0 + Ruis.punt(nr, 1, 5) * 2.4
		var q := Vector2((fposmod(A, 10.0) - 5.0) / 5.2, (yp + 0.5 - hh * 0.35) / (hh * 0.68))
		if q.length() < 1.0:
			var rij: Array = Palet.ROTS
			var l := q.x * 0.5 + q.y * 0.8
			return rij[1 if l > 0.45 else (2 if l > -0.35 else 4)].lerp(Tex.LEEM[3], 0.22)
		if yp < 5: return Tex.LEEM[5]
	var toon := 1.6 + (Ruis.wolk(A * 0.5, yp * 1.4, 20.0, 3) - 0.5) * 1.1
	var golf := yp + (Ruis.vlek(A, 0.0, 34.0, 4) - 0.5) * 10.0
	if golf > 82.0: toon += 1.0
	elif golf > 78.0: toon += 0.5
	elif golf > 41.0 and golf < 45.0: toon += 0.35
	# de graafpoot
	var kx := floori(A / 25.0)
	var ky := floori((yp - 8) / 21.0 + (kx % 2) * 0.5)
	var h := Ruis.heel(kx, ky, 9)
	if h % 100 < 62:
		var m := Vector2((kx + 0.5) * 25.0 + (h >> 7) % 7 - 3, 8 + (ky + 0.5 - (kx % 2) * 0.5) * 21.0 + (h >> 11) % 5 - 2)
		var q := (Vector2(A, yp) - m).rotated(-0.55 if (h >> 15) % 3 else 0.5)
		var bocht := q.y + q.x * q.x * 0.035
		for k in 3:
			var lang := 7.5 - absf(k - 1.0) * 1.6
			if absf(q.x) > lang: continue
			var e := bocht - (k - 1) * 4.2
			if absf(e) < 0.75: toon += 1.3
			elif e < -0.75 and e > -1.9: toon -= 0.8
	# het licht: links vangt hij de straal, rechts en hoog wordt hij donkerder
	if t > 0.62: toon += 0.9
	elif t > 0.25: toon += 0.45
	if onder < 5: toon += 1.6 - onder * 0.3
	elif onder < 18: toon += 0.7
	elif onder < 32: toon += 0.3
	if yp < 11: toon += 0.6
	toon += 0.32 if (px + py) % 2 else 0.0
	var mos := Ruis.wolk(A * 0.8, yp * 1.2, 19.0, 17) + maxf(0.0, 0.30 - yp * 0.012) + maxf(0.0, 0.16 - onder * 0.008)
	if mos > 0.80: return Palet.MOS[clampi(int(1.9 + (toon - 1.6) * 0.5 + (0.95 - mos) * 4.0), 1, 5)]
	var st := Ruis.heel(int(A) >> 2, yp / 3, 21)
	if st % 53 == 0 and toon < 3.2: return Palet.ROTS[1 if yp % 3 else 2]
	return Tex.LEEM[clampi(int(toon), 0, 6)]

## De ronde gang: ringen aarde de diepte in, een glad pad, en ver weg het groene licht van de tunnellamp.
func _gang(i: int, px: int, py: int, a: float, y: float) -> int:
	var v := Vector2(a - deg_to_rad(GANG.g) * R - 1.2, (y - 12.5) * 0.74)
	var d := v.length() / 9.8 + (Ruis.vlek(px, py, 5.0, 8) - 0.5) * 0.07
	var om := 0.05 if (px + py) % 2 else 0.0
	if d + om < 0.44:
		_laag[i] = LUCHT
		return Art.rgb(Palet.MINT[0] if d < 0.14 else (Palet.MINT[1] if d < 0.26 else (Palet.MINT[2] if d < 0.35 else Palet.MINT[3].lerp(Tex.LEEM[5], 0.35))))
	var pad := y < 12.5 - d * 6.0 and absf(v.x) < 1.6 + (12.0 - y) * 0.42
	if pad: return Art.rgb(Tex.LEEM[2 if y < 3.0 else 3].lerp(Palet.MINT[2], clampf(y * 0.03, 0.0, 0.35)))
	var t := 6 if d < 0.66 else (5 if d < 0.95 else 4)
	if fposmod(d * 8.0, 2.0) < 0.5: t = mini(6, t + 1)
	elif fposmod(d * 8.0, 2.0) < 0.9: t -= 1
	return Art.rgb(Tex.LEEM[t].lerp(Palet.MINT[4], 0.22 if d < 0.66 else 0.0))

## Een wortel als balk: van de vloer langs de wand omhoog, en dan over het dak naar het gat.
func _wortel(graad: float, dik: float) -> void:
	var t := deg_to_rad(graad)
	var px := o.x + 2.0 * sqrt(2.0) * R * sin(t)
	var u := (px - o.x) / 2.0
	var voet := o.y + 2.0 * M - sqrt(maxf(0.0, 2.0 * R * R - u * u)) - 2.0
	var top := float(_kroon(px))
	var c := Curve2D.new()
	c.add_point(Vector2(px, voet))
	c.add_point(Vector2(px + 1.5, top + 16.0), Vector2(0, 26), Vector2(0, -20))
	var naar := (Vector2(px, top) - GAT).normalized()
	c.add_point(GAT + Vector2(naar.x * (GAT_R.x + 7.0), naar.y * (GAT_R.y + 5.0)), Vector2(naar.x * 40.0, 4.0))
	var lang := c.get_baked_length()
	var n := int(lang * 2.0)
	for k in n:
		var f := float(k) / n
		var m := c.sample_baked(f * lang)
		var r := dik * (1.25 - 0.45 * smoothstep(0.0, 0.12, f) - 0.42 * f) * (0.94 + 0.16 * sin(f * 21.0 + graad))
		var ri := (c.sample_baked(minf(lang, f * lang + 1.0)) - m).orthogonal()
		if ri.length() < 0.01: continue
		ri = ri.normalized()
		if ri.x < 0.0: ri = -ri
		for e in range(-ceili(r), ceili(r) + 1):
			if absf(e) > r + 0.6: continue
			var q := (m + ri * e).round()
			var l := e / r + (Ruis.vlek(e * 2.0 + graad * 3.0, f * lang * 0.22, 2.4, 6) - 0.5) * 0.9
			var k_: Color = Palet.HOUT[1 if l > 0.55 else (2 if l > 0.0 else (3 if l > -0.6 else 4))]
			if absf(e) > r - 0.5: k_ = Palet.HOUT[6]
			if f > 0.55: k_ = k_.lerp(Tex.LEEM[5], 0.28)
			_stip(q, k_)
			if e <= -ceili(r) + 1 and q.y > top: _schaduwstip(q + Vector2(-2, 0))

func _stip(q: Vector2, k: Color) -> void:
	var x := int(q.x)
	var y := int(q.y)
	if x < 0 or y < 0 or x >= b or y >= h or _laag[y * b + x] in [LUCHT, GROND]: return
	_kl[y * b + x] = Art.rgb(k)

func _schaduwstip(q: Vector2) -> void:
	var i := int(q.y) * b + int(q.x)
	if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h or _laag[i] != MUUR: return
	_kl[i] = Art._donker(_kl[i], Vector3(0.90, 0.88, 0.92))

## Het touw langs de wand, op pootjeshoogte: om de zoveel een houten pen, ertussen hangt het een beetje door.
func _touw() -> void:
	const STAP := 40.0
	for px in b:
		var u := (px - o.x + 0.5) / 2.0
		var voet := roundi(o.y + 2.0 * M - sqrt(2.0 * R * R - u * u))
		var a := asin(u / (sqrt(2.0) * R)) * R
		if _in_gang(a, 6.0, 1.0): continue
		var A := a * 2.83 + 400.0
		var f := fposmod(A, STAP) / STAP
		var y := voet - 24 + roundi(sin(f * PI) * 4.0)
		for k in 3: _stip(Vector2(px, y + k), [Palet.HOUT[0], Palet.HOUT[1] if int(A) % 4 < 2 else Palet.HOUT[3], Palet.HOUT[4]][k])
		_schaduwstip(Vector2(px, y + 4))
		if f < 0.075 or f > 0.95:
			for k in range(-2, 5): _stip(Vector2(px, voet - 24 + k), Palet.HOUT[2] if k > -2 else Palet.HOUT[0])
