# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kas van Knol: een ronde glazen kas als een sneeuwbol waar je in kunt lopen. Hier begint aflevering 3. Twee standen:
##   A  de gewone plaat, tot het rijm goed is: binnen ligt sneeuw, buiten is het droog en bruin (alleen dag)
##   B  spel/jaargetijden/winter/kas, erna: binnen geen vlok en groene sla, buiten sneeuwt het (dag en avond)
## De maten van het glas staan in glas.gd. Alles hieronder is in pixels van het beeld, omgerekend met _vx().
const Glas := preload("res://plekken/kas/glas.gd")

static func _vx(px: float, py: float) -> Array:
	return [roundi((py - 160 + (px - 135) / 2.0) / 2.0), roundi((py - 160 - (px - 135) / 2.0) / 2.0)]

static func _verstop(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _vx(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

const TENT := [213, 274]
const BED := [136, 236]

func gegevens() -> Dictionary:
	var vloer := []
	for q in [[34, 212], [52, 216], [86, 226], [186, 226], [222, 216], [240, 214], [252, 226], [250, 262], [226, 312], [186, 334], [135, 340], [90, 334], [44, 312], [20, 262], [20, 232]]: vloer.append(_vx(q[0], q[1]))
	return {
		"naam": "De kas", "gebied": "heuvels", "binnen": true, "geluid": "binnen", "avond": true, "eigen_zit": ["bed"],
		"vloer": vloer,
		"staan": {"speler": _vx(108, 298) + [0], "maatje": _vx(158, 312) + [3], "gast": _vx(153, 263) + [3], "gast2": _vx(64, 236) + [0], "bed": _vx(BED[0], BED[1]) + [0, 9]},
		"uitgangen": [
			{"id": "markt", "naar": "markt_kamer", "vlak": [4, 130, 50, 92], "loop": _vx(38, 222), "richting": "links"}],
		"grapjes": [
			{"id": "ijsbloem", "ding": "ijsbloem", "geluid": "glinster", "zin": "Ik ben een bloem van ijs. Niet plukken!",
				"doet": [{"beeld": "ijsbloem#1", "ms": 300}, {"beeld": "ijsbloem#0", "ms": 300}, {"beeld": "ijsbloem#1", "ms": 300}, {"deeltjes": "ster"}, {"beeld": "ijsbloem#0", "ms": 700}],
				"derde_zin": "Adem eens op mij. Kijk, een hart!",
				"derde": [{"beeld": "ijsbloem#0", "ms": 700}, {"geluid": "wind"}, {"beeld": "ijsbloem#2", "ms": 800}, {"beeld": "ijsbloem#3", "ms": 2000}, {"deeltjes": "hart"}, {"beeld": "ijsbloem#2", "ms": 400}]},
			{"id": "tent", "ding": "tent", "geluid": "ritsel", "zin": "Rits! Er is niemand thuis. Of toch?",
				"doet": [{"beeld": "tent#1", "ms": 160}, {"beeld": "tent#0", "ms": 160}, {"beeld": "tent#1", "ms": 160}, {"beeld": "tent#0", "ms": 600}, {"schud": 1}],
				"derde_zin": "Sst! Ik pas op de tent.",
				"derde": [{"schud": 1}, {"geluid": "plop"}, {"beeld": "tent#2", "ms": 900}, {"beeld": "tent#3", "ms": 1500}, {"beeld": "tent#2", "ms": 600}]},
			{"id": "sla", "ding": "sla", "geluid": "ritsel", "zin": "Brr! Ik ben sla. Geen ijs.",
				"doet": [{"beeld": "sla#1", "ms": 300}, {"schud": 1}, {"beeld": "sla#1", "ms": 300}, {"schud": 1}, {"beeld": "sla#1", "ms": 900}],
				"derde_zin": "Hatsjoe! Nu ben ik weer groen.",
				"derde": [{"beeld": "sla#1", "ms": 300}, {"geluid": "schuiffluit_op"}, {"beeld": "sla#2", "ms": 800}, {"geluid": "nies"}, {"beeld": "sla#3", "ms": 360}, {"deeltjes": "sneeuw", "aantal": 12}, {"beeld": "sla#4", "ms": 1900}]},
			{"id": "gieter", "ding": "gieter", "geluid": "piep", "zin": "Ik giet niet meer. Ik hang.",
				"doet": [{"beeld": "gieter#1", "ms": 220}, {"beeld": "gieter#2", "ms": 260}, {"beeld": "gieter#1", "ms": 260}, {"beeld": "gieter#2", "ms": 260}, {"beeld": "gieter#0", "ms": 500}],
				"derde_zin": "Tik! Daar ging mijn neus.",
				"derde": [{"beeld": "gieter#1", "ms": 260}, {"beeld": "gieter#2", "ms": 260}, {"beeld": "gieter#3", "ms": 160}, {"geluid": "rinkel"}, {"beeld": "gieter#4", "ms": 2200}]},
			{"id": "ton", "ding": "ton", "geluid": "klop", "zin": "Klop, klop! Mijn water is op slot.",
				"doet": [{"beeld": "ton#1", "ms": 160}, {"beeld": "ton#0", "ms": 160}, {"beeld": "ton#1", "ms": 160}, {"beeld": "ton#0", "ms": 900}],
				"derde_zin": "Zacht kloppen! Hier slaapt een vis.",
				"derde": [{"beeld": "ton#1", "ms": 160}, {"geluid": "bubbel"}, {"beeld": "ton#2", "ms": 1000}, {"beeld": "ton#3", "ms": 2000}]},
			{"id": "stroman", "ding": "stroman", "geluid": "ritsel", "zin": "Ik sta altijd buiten. Nu staat iedereen bij mij.",
				"doet": [{"beeld": "stroman#2", "ms": 300}, {"beeld": "stroman#0", "ms": 300}, {"beeld": "stroman#2", "ms": 300}, {"beeld": "stroman#1", "ms": 900}],
				"derde_zin": "Mag ik erin? Buiten is het zo droog.",
				"derde": [{"beeld": "stroman#3", "ms": 200}, {"geluid": "klop"}, {"beeld": "stroman#4", "ms": 200}, {"beeld": "stroman#3", "ms": 200}, {"geluid": "klop"}, {"beeld": "stroman#4", "ms": 200}, {"beeld": "stroman#2", "ms": 900}, {"beeld": "stroman#1", "ms": 700}]},
			{"id": "potten", "ding": "potten", "geluid": "rinkel", "zin": "Wij dragen een muts van sneeuw. Net echt.",
				"doet": [{"beeld": "potten#1", "ms": 220}, {"beeld": "potten#0", "ms": 160}, {"beeld": "potten#2", "ms": 220}, {"beeld": "potten#0", "ms": 160}, {"beeld": "potten#1", "ms": 220}, {"beeld": "potten#0", "ms": 700}],
				"derde_zin": "Boe! Ik ben maar een slak.",
				"derde": [{"beeld": "potten#2", "ms": 200}, {"beeld": "potten#1", "ms": 200}, {"geluid": "plop"}, {"beeld": "potten#3", "ms": 2000}, {"beeld": "potten#2", "ms": 160}]},
			{"id": "achterdeur", "vlak": [218, 130, 46, 88], "geluid": "klop", "zin": "Ik klem. Er ligt te veel blad voor mij.",      # de deur zit in de achtergrond
				"doet": [{"wacht": 260}, {"geluid": "krak"}, {"deeltjes": "stof"}, {"wacht": 700}]},
			{"id": "rode_draad", "ding": "rode_draad", "vlak": [96, 150, 84, 33], "geluid": "tik", "zin": "Kriebel! Er trekt iemand aan mij.",
				"doet": [{"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 160}, {"beeld": "rode_draad#1", "ms": 160}, {"beeld": "rode_draad#2", "ms": 160}, {"beeld": "rode_draad#0", "ms": 500}],
				"derde_zin": "Mee! Mee!",
				"derde": [{"beeld": "rode_draad#1", "ms": 200}, {"beeld": "rode_draad#2", "ms": 200}, {"beeld": "rode_draad#1", "ms": 200}, {"beeld": "rode_draad#0", "ms": 700}]}],
		"verstop": [_verstop("achter_tent", 236, 238, "tent"), _verstop("onder_tafel", 100, 334, "tafel"), _verstop("bij_ton", 56, 292), _verstop("tussen_sla", 134, 200), _verstop("bij_achterdeur", 228, 214), _verstop("bij_gieter", 56, 206)],
	}

func _A() -> bool: return Jaar.nu != "winter"

func bouw() -> void:
	maat(270, 360, Vector2i(135, 160))
	# --- buiten: een grijze lucht en een bruine heuvel, of (B) winter
	if _A(): lucht([Color("#B4BFCC"), Color("#C0C9D3"), Color("#CCD3D9"), Color("#D8DBDC"), Color("#E3E0DA"), Color("#EBE3D4")], 128, {"avond": "avond"})
	else: lucht("winter", 128, {"avond": "avond"})
	grond("eigen/land", 118)
	na_grond(_buiten)
	# --- de vloer van de kas
	var rond := []
	for i in 72:
		var t := TAU * i / 72.0
		var q := voxel(Glas.MX + Glas.RX * cos(t), Glas.MY + Glas.RY * sin(t))
		rond.append([q.x, q.y])
	vlak(veelhoek(rond), "eigen/vloer")
	na_grond(_glas)
	if _A(): strooi(["blad_goud", "blad_oranje", "blad_groot", "blad_geel", "blad_rood"], zonder(overal(), veelhoek(rond)), 90, {"groep": 3, "zaad": 5})
	# --- de spullen
	ding("sneeuw_buiten", "sneeuw_buiten", 0, 0, 6, {"ver": true, "ms": 170, "schaduw": false})
	_achter("stroman", "stroman", 114, 148, 2, {"ms": 1900})
	for k in range(2, 5): beeldje("stroman#%d" % k, "stroman", {"beeld": k})
	_achter("ijsbloem", "ijsbloem", 197, 126, 2, {"ms": 1300})
	for k in [2, 3]: beeldje("ijsbloem#%d" % k, "ijsbloem", {"beeld": k})
	_achter("flapruit", "flap", 197, 160, 2, {"als": "flapruit", "ms": 1500})
	_achter("lampjes", "lampjes", 135, 70, 1)
	beeldje("lampjes_aan", "lampjes", {"aan": true})
	_achter("gieter", "gieter", 75, 114, 5, {"lus": false})
	_ding("rode_draad", "draad", 135, 204, 3, {"als": "rode_draad", "lus": false, "schaduw": false, "blok": false, "d": 12})
	_ding("sla", "sla", 135, 198, 5, {"lus": false, "blok": false})
	for kant in [-1, 1]:
		var m := _vx(135 + kant * 48, 198)
		blok.append([m[0] - 9, m[1] - 9, m[0] + 10, m[1] + 10])
	for k in 2: beeldje("sla_mutsen#%d" % k, "sla", {"mutsen": true, "beeld": k})
	_ding("bed", "bed", BED[0], BED[1], 1, {"lus": false})
	_ding("ton", "ton", 32, 284, 4, {"lus": false})
	_ding("tent", "tent", TENT[0], TENT[1], 4, {"lus": false})
	_ding("tent_snurkt", "tent", TENT[0], TENT[1], 2, {"als": "tent_snurkt", "p": {"stand": "dicht"}, "ms": 1100, "d": 1, "schaduw": false, "blok": false})
	_ding("tentbord", "tentbord", TENT[0] - 25, TENT[1] - 13, 1, {"d": 40, "schaduw": false})
	_ding("tafel", "tafel", 76, 322, 1)
	_ding("potten", "potten", 68, 318, 4, {"y": 11, "d": 26, "lus": false, "blok": false})
	_ding("tuinbord", "tuinbord", 198, 330, 1, {"d": 0})
	vooraan("pluk", 14, 366, {"zaad": 3})
	vooraan("pluk", 256, 366, {"zaad": 8})
	for q in snoer(): lichtje(voxel(q[0], q[1]).x, voxel(q[0], q[1]).y, 0, q[2])
	if not avond: _lampjes_avond()

## [x, y, straal]: binnen is het warm, buiten blijft het blauw.
func snoer() -> Array: return [[135, 212, 92], [74, 214, 62], [196, 214, 62], [112, 292, 66], [170, 292, 60], [135, 150, 50]]

## In de avond van B branden de lampjes.
func _lampjes_avond() -> void:
	for d in dingen:
		if d.id == "lampjes": d["avond"] = "lampjes_aan"

func _ding(id_: String, naam: String, px: float, py: float, n: int, op := {}) -> void:
	var q := voxel(px, py)
	ding(id_, naam, roundi(q.x), roundi(q.y), n, op)

## Plat tegen de achterwand.
func _achter(id_: String, naam: String, px: float, py: float, n: int, op := {}) -> void:
	var q := voxel(px, py)
	ding(id_, naam, q.x, q.y, n, op.merged({"ver": true, "schaduw": false, "blok": false}))

# ------------------------------------------------------------------ buiten

func _verf(x: int, y: int, k: Color, t := 1.0, laag := VERTE) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	punt(x, y, k, t)
	_laag[y * b + x] = laag

func _buiten() -> void:
	# een verre heuvel met de molen, en een dichterbij
	var ver: Array = [Color("#C9B9A0"), Color("#BBA98F"), Color("#AC9A84")] if _A() else [Color("#EFF3F9"), Color("#DDE6F1"), Color("#CBD7E8")]
	var bij: Array = [Color("#C2A071"), Color("#B08C62"), Color("#9C7A58"), Color("#86684F")] if _A() else [Color("#FFFFFF"), Color("#F1F5FB"), Color("#E0E8F3"), Color("#C9D5E7")]
	for x in b:
		var y1 := 101.0 - 13.0 * sin((x + 34) / 270.0 * PI * 1.25) - 2.0 * sin(x / 17.0)
		for y in range(int(y1), 132): _verf(x, y, ver[clampi(int((y - y1) / 9.0 + Ruis.vlek(x, y * 2, 9.0, 4) * 1.4 - 0.4), 0, 2)])
	_neer("molen", 80, 98)
	for x in b:
		var y1 := 116.0 - 11.0 * sin((x - 60) / 270.0 * PI * 1.1) + 1.5 * sin(x / 11.0)
		for y in range(int(y1), 140): _verf(x, y, bij[clampi(int((y - y1) / 8.0 + Ruis.vlek(x, y * 2, 7.0, 8) * 1.8 - 0.5), 0, 3)])
	_neer("boom", 160, 142)
	_paden()

## De paden buiten: links naar de markt, rechts het bos in.
func _paden() -> void:
	for d in [[[34, 196], [14, 196], [-12, 210]], [[236, 192], [256, 190], [284, 200]]]:
		Glas.lijn(d.map(func(q): return Vector2(q[0], q[1])), 27.0, func(x: int, y: int, dw: float) -> void:
			var rand := absf(dw) + Ruis.vlek(x, y * 2, 5.0, 3) * 0.5
			if rand > 1.15: return
			var k: Color = (Palet.ZAND[1] if rand < 0.8 else Palet.ZAND[3]) if _A() else (Color("#D6D0DA") if rand < 0.9 else Palet.SNEEUW[4])
			if Ruis.heel(x, y, 6) % 23 == 0: k = k.darkened(0.10)
			_verf(x, y, k))

func _neer(naam: String, px: int, py: int, p := {}) -> void:
	var q := _plaat(naam, p)
	_plak(q.img, px + q.dx, py + q.dy, VERTE)

# ------------------------------------------------------------------ het glas

const IJZER := [Color("#E2F6EA"), Color("#C2E8D6"), Color("#9DD5BF"), Color("#7ABCA6"), Color("#5D9E8D"), Color("#4B7F77")]

func _spijl(punten: Array, dik: float) -> void:
	Glas.lijn(punten, dik + 1.6, func(x: int, y: int, _d: float) -> void: _verf(x, y, IJZER[5], 1.0, MUUR))
	Glas.lijn(punten, dik, func(x: int, y: int, d: float) -> void: _verf(x, y, IJZER[1 if d < -0.2 else (2 if d < 0.4 else 3)], 1.0, MUUR))

func _boog(hoek: float, van := 0.0, tot := 0.985) -> Array:
	var uit := []
	for i in 25: uit.append(Glas.koepel(hoek, lerpf(van, tot, i / 24.0)))
	return uit

func _ring(f: float, van := 0.0, tot := 180.0) -> Array:
	var uit := []
	for i in 61: uit.append(Glas.koepel(lerpf(van, tot, i / 60.0), f))
	return uit

func _in_deur(x: float, y: float) -> bool:
	for d in Glas.DEUREN:
		var x0: float = Glas.wand(d[1], 0).x
		var x1: float = Glas.wand(d[0], 0).x
		if x > x0 and x < x1 and y > Glas.vloer_y(x) - 56: return true
	return false

func _glas() -> void:
	# het glas: een zweem blauw, met schuine banen glans
	for x in b:
		var d := Glas.dak_y(x)
		if d > 9000: continue
		var v := Glas.vloer_y(x)
		for y in range(maxi(0, int(d)), int(v)):
			if _in_deur(x, y): continue
			var i := y * b + x
			var laag := _laag[i]
			var s := posmod(x * 2 + y * 3 / 2, 150)
			var t := 0.12
			if s < 16 or s in range(22, 27): t = 0.42 if (x + y) % 2 == 0 or s < 11 else 0.24
			t += 0.16 * clampf(1.0 - (y - d) / 26.0, 0.0, 1.0)
			punt(x, y, Color("#E6F6FA") if not avond else Color("#9FA5CF"), t if not avond else t * 0.6)
			_laag[i] = laag
	# de stenen voet, met sneeuw erop (A: binnen; B: buiten tegen het glas)
	for x in b:
		var v := Glas.vloer_y(x)
		if absf(x - Glas.MX) >= Glas.RX: continue
		for q in 9:
			var y := int(v) - q
			if _in_deur(x, y): continue
			_verf(x, y, Palet.STEEN[1 if q > 6 else (2 if (x + (q / 4) * 5) % 11 else 3)], 1.0, MUUR)
		var hoop := 1.0 + 5.0 * Ruis.vlek(x, 3, 13.0, 6)
		if _A():
			for q in int(hoop) + 2: if not _in_deur(x, v - 2): _verf(x, int(v) + 2 - q, Palet.SNEEUW[0 if q > 1 else 2], 1.0, MUUR)
		else:
			for q in int(hoop * 1.6) + 1: if not _in_deur(x, v - 2): _verf(x, int(v) - 9 - q, Palet.SNEEUW[1], 0.9, VERTE)
	# de dunne spijlen van het dak, dan de ringen, dan de dikke spijlen
	for i in Glas.HOEKEN.size() - 1: _spijl(_boog((Glas.HOEKEN[i] + Glas.HOEKEN[i + 1]) / 2.0, 0.0, 0.62), 1.0)
	for f in [0.30, 0.62]: _spijl(_ring(f), 1.6)
	_spijl(_ring(0.0), 3.0)
	for hk: float in Glas.HOEKEN:
		_spijl([Glas.wand(hk, 0), Glas.wand(hk, Glas.H)] + _boog(hk), 3.0)
	if not _A():                                                     # sneeuw op het dak, op de ringen
		for x in range(52, 219):
			var n := (1.0 - absf(x - 135) / 84.0) * 4.0 + 2.4 * Ruis.vlek(x, 5, 9.0, 5)
			for j in int(n): _verf(x, int(Glas.dak_y(x)) - 1 - j, Palet.SNEEUW[0 if j else 2], 1.0, MUUR)
		for q: Vector2 in _ring(0.0, 56, 124):
			var n := 1.6 + 2.6 * Ruis.vlek(q.x, 3, 8.0, 5)
			for j in int(n): for w in range(-2, 3): _verf(int(q.x) + w, int(q.y) - 2 - j, Palet.SNEEUW[0 if j else 2], 1.0, MUUR)
	_ruitje()
	_kroon()
	_deuren()
	_voorrand()

## Het ruitje rechts boven de deur staat open: daar komt de rode draad binnen.
func _ruitje() -> void:
	var m := Vector2(235, 107)
	var r := [m + Vector2(-9, -12), m + Vector2(6, -5), m + Vector2(6, 11), m + Vector2(-9, 4)]
	for y in range(int(m.y) - 10, int(m.y) + 13):
		for x in range(int(m.x) - 11, int(m.x) + 14):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), PackedVector2Array(r)): _verf(x, y, Color("#EEF9FC"), 0.62, MUUR)
	Glas.lijn(r + [r[0]], 3.2, func(x: int, y: int, _d: float) -> void: _verf(x, y, Color("#8A7F88"), 1.0, MUUR))
	Glas.lijn(r + [r[0]], 1.8, func(x: int, y: int, _d: float) -> void: _verf(x, y, WITHOUT_[0], 1.0, MUUR))

## Een matje binnen bij elke deur.
func _matje(px: float, py: float, links: bool) -> void:
	for y in range(-7, 8):
		for x in range(-15, 16):
			var a := (x + (y * 2 if links else -y * 2)) / 2.0
			var c := ((y * 2) - (x if links else -x)) / 2.0
			if absf(a) > 9.0 or absf(c) > 6.0: continue
			var rand := absf(a) > 7.6 or absf(c) > 4.6
			_verf(int(px) + x, int(py) + y, Palet.MINT[4] if rand else (Palet.ZAND[2] if int(absf(a)) % 3 else Palet.ZAND[4]), 1.0, GROND)

func _kroon() -> void:
	for y in range(6, 22):
		for x in range(120, 151):
			var d := Vector2((x - 135) / 13.0, (y - 18) / 4.0).length()
			if d < 1.0: _verf(x, y, IJZER[1 if y < 17 else 3], 1.0, MUUR)
			elif d < 1.18: _verf(x, y, IJZER[5], 1.0, MUUR)
			var e := Vector2(x - 135, y - 10).length()
			if e < 4.3: _verf(x, y, Palet.GEEL[1 if x > 135 and y < 10 else 3] if e < 3.4 else Palet.GEEL[5], 1.0, MUUR)

func _deuren() -> void:
	for d in Glas.DEUREN:
		var links: bool = d[0] > 90
		var a0: float = d[0] + 3.0
		var a1: float = d[1] - 3.0
		var p0 := Glas.wand(a1, 0)
		var p1 := Glas.wand(a0, 0)
		# de open deur: hij staat naar buiten, je ziet hem schuin
		var sch := p0 if links else p1
		var uit := Vector2(-9, -7) if links else Vector2(9, -7)
		for i in 10:
			var q := sch + uit * (i / 9.0)
			for y in 50:
				var rand := i in [0, 1, 8, 9] or y < 12 or y > 46 or y == 30
				_verf(int(q.x), int(q.y) - y, (WITHOUT_[1] if i > 0 else WITHOUT_[3]) if rand else Color("#D5EBF1"), 1.0 if rand else 0.5, MUUR)
		var boog := [p0]
		for i in 13:
			var f := i / 12.0
			var x := lerpf(p0.x, p1.x, f)
			boog.append(Vector2(x, Glas.vloer_y(x) - 46.0 - sin(f * PI) * 7.0))
		boog.append(p1)
		Glas.lijn(boog, 6.4, func(x: int, y: int, _d: float) -> void: _verf(x, y, Color("#8A7F88"), 1.0, MUUR))
		Glas.lijn(boog, 4.6, func(x: int, y: int, dw: float) -> void: _verf(x, y, WITHOUT_[0 if dw < 0.1 else 2], 1.0, MUUR))
		_matje((p0.x + p1.x) / 2.0 + (12 if links else -12), (p0.y + p1.y) / 2.0 + 16, links)
		Glas.lijn([p0, p1], 3.0, func(x: int, y: int, _d: float) -> void: _verf(x, y, Palet.STEEN[1], 1.0, MUUR))

const WITHOUT_ := [Color("#FFFDF6"), Color("#F5EFE4"), Color("#E4DCD4"), Color("#CBC2C2")]

## De voorste helft van de stenen rand, waar je overheen kijkt.
func _voorrand() -> void:
	for x in b:
		if absf(x - Glas.MX) >= Glas.RX: continue
		var v := Glas.vloer_y(x, true)
		for q in range(-3, 7):
			var y := int(v) + q
			var c: Color = Palet.STEEN[0 if q < 0 else (2 if (x + q / 4 * 5) % 12 else 4)] if q < 6 else Palet.STEEN[5]
			if _A() and q < 1 and Ruis.vlek(x, 1, 7.0, 5) < 0.7: c = Palet.SNEEUW[0]
			_verf(x, y, c, 1.0, GROND)
