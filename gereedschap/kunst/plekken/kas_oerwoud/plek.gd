# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kas van Knol als oerwoud (aflevering 5): de sneeuw smolt en alles groeide in een nacht door het dak. Je staat er nu middenin.
## Een plaat met losse lagen: dag, en vanaf `rijm_goed` avond met regen door het gat (regen_binnen, regen_buiten, plas, tomaten_aan); de ochtend erna glimt alles (glim).
## De maten van het glas staan in glas.gd. Alles hieronder is in pixels van het beeld, omgerekend met _vx().
const Glas := preload("res://plekken/kas_oerwoud/glas.gd")
const NAT := ["en", "rijm_goed", ["niet", "dag_klaar"]]

static func _vx(px: float, py: float) -> Array:
	return [roundi((py - 160 + (px - 135) / 2.0) / 2.0), roundi((py - 160 - (px - 135) / 2.0) / 2.0)]

static func _verstop(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _vx(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

const SLA := [172, 226]
const TENT := [231, 280]
const KROPPEN := preload("res://plekken/kas_oerwoud/modellen.gd").KROPPEN
const VUUR := [29, 289]
const BORD := [62, 326]
const TON := [54, 201]

func gegevens() -> Dictionary:
	var vloer := []
	for q in [[20, 220], [40, 206], [84, 222], [118, 236], [178, 236], [204, 212], [222, 192], [250, 198], [256, 212], [214, 250], [206, 300], [196, 344], [84, 348], [90, 304], [40, 262], [14, 240]]: vloer.append(_vx(q[0], q[1]))
	return {
		"naam": "De kas", "gebied": "heuvels", "binnen": true, "geluid": "kas", "avond": true,
		"vloer": vloer,
		"staan": {"speler": _vx(112, 302) + [0], "maatje": _vx(162, 318) + [3], "gast": _vx(66, 269) + [0], "gast2": _vx(105, 233) + [0], "kikker": _vx(140, 262) + [0]},
		"eigen_zit": ["kikker"],
		"uitgangen": [
			{"id": "markt", "naar": "markt_papier", "vlak": [0, 140, 34, 92], "loop": _vx(34, 224), "richting": "links"},
			{"id": "moeras", "naar": "moeras", "vlak": [214, 122, 44, 84], "loop": _vx(228, 204), "richting": "rechts"}],
		"grapjes": [
			{"id": "sla", "ding": "sla", "als": ["niet", "rijm_goed"], "geluid": "papier", "zin": "Sst! Wij lezen. Het wordt net spannend.",
				"doet": [{"beeld": "sla_leest#1", "ms": 500}, {"beeld": "sla_leest#0", "ms": 300}, {"beeld": "sla_leest#1", "ms": 900}, {"beeld": "sla_leest#0", "ms": 100}],
				"derde_zin": "Lees jij voor? Dan rust mijn blad.",
				"derde": [{"beeld": "sla_slaat#0", "ms": 260}, {"geluid": "papier"}, {"beeld": "sla_slaat#1", "ms": 260}, {"beeld": "sla_leest#1", "ms": 1200}, {"beeld": "sla_leest#0", "ms": 100}]},
			{"id": "ton", "ding": "ton", "geluid": "bubbel", "zin": "Ik zit vol. Smeltwater. Van de sneeuw.",
				"doet": [{"beeld": "ton#1", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "ton#0", "ms": 260}, {"beeld": "ton#1", "ms": 260}, {"beeld": "ton#0", "ms": 700}],
				"derde_zin": "De vis is wakker. Hij wil zijn ijs terug.",
				"derde": [{"beeld": "ton#1", "ms": 200}, {"geluid": "plons"}, {"beeld": "ton#2", "ms": 900}, {"beeld": "ton#3", "ms": 180}, {"beeld": "ton#2", "ms": 1300}, {"beeld": "ton#0", "ms": 100}]},
			{"id": "tomaten", "ding": "tomaten", "geluid": "ritsel", "zin": "Wij zijn overdag tomaten. Straks zijn wij lampen.",
				"doet": [{"beeld": "tomaten#1", "ms": 260}, {"beeld": "tomaten#0", "ms": 260}, {"beeld": "tomaten#1", "ms": 260}, {"beeld": "tomaten#0", "ms": 700}],
				"derde_zin": "Boing. Ik ben nog niet rijp. Ik stuiter.",
				"derde": [{"beeld": "tomaten#1", "ms": 160}, {"beeld": "tomaten#2", "ms": 130}, {"beeld": "tomaten#3", "ms": 110}, {"geluid": "boing"}, {"beeld": "tomaten#4", "ms": 110}, {"beeld": "tomaten#5", "ms": 220}, {"geluid": "boing"}, {"beeld": "tomaten#6", "ms": 110}, {"beeld": "tomaten#7", "ms": 180}, {"beeld": "tomaten#8", "ms": 2400}, {"beeld": "tomaten#0", "ms": 100}]},
			{"id": "dak", "ding": "dak", "geluid": "glas", "zin": "De sla tilde mij op. Zo hoog was ik nooit.",
				"doet": [{"beeld": "dak#1", "ms": 220}, {"beeld": "dak#0", "ms": 220}, {"beeld": "dak#1", "ms": 220}, {"beeld": "dak#0", "ms": 700}],
				"derde_zin": "Zet mij maar terug. Na de zomer.",
				"derde": [{"beeld": "dak#1", "ms": 160}, {"beeld": "dak#2", "ms": 260}, {"geluid": "rinkel"}, {"beeld": "dak#1", "ms": 160}, {"beeld": "dak#2", "ms": 260}, {"beeld": "dak#0", "ms": 800}]},
			{"id": "tent", "ding": "tent", "geluid": "ritsel", "zin": "Rits! Ik hang. Knol slaapt nu met een ladder.",
				"doet": [{"beeld": "tent#1", "ms": 160}, {"beeld": "tent#0", "ms": 160}, {"beeld": "tent#1", "ms": 160}, {"beeld": "tent#0", "ms": 300}, {"schud": 1}, {"beeld": "tent#0", "ms": 500}],
				"derde_zin": "Sst! Ik pas weer op de tent.",
				"derde": [{"schud": 1}, {"geluid": "plop"}, {"beeld": "tent#2", "ms": 900}, {"beeld": "tent#3", "ms": 1500}, {"beeld": "tent#2", "ms": 600}, {"beeld": "tent#0", "ms": 100}]},
			{"id": "stroman", "ding": "stroman", "geluid": "ritsel", "zin": "Ik sta buiten. De sla duwt tegen het glas.",
				"doet": [{"beeld": "stroman#2", "ms": 300}, {"beeld": "stroman#0", "ms": 300}, {"beeld": "stroman#2", "ms": 300}, {"beeld": "stroman#1", "ms": 900}, {"beeld": "stroman#0", "ms": 100}],
				"derde_zin": "Boe! O. Het is maar een brief.",
				"derde": [{"geluid": "wind"}, {"beeld": "stroman#1", "ms": 400}, {"geluid": "papier"}, {"beeld": "stroman#3", "ms": 1200}, {"beeld": "stroman#4", "ms": 1300}, {"beeld": "stroman#0", "ms": 100}]},
			{"id": "pepers", "ding": "pepers", "geluid": "ritsel", "zin": "Niet aan ons ruiken. Echt niet.",
				"doet": [{"beeld": "pepers#2", "ms": 160}, {"beeld": "pepers#0", "ms": 160}, {"beeld": "pepers#2", "ms": 160}, {"beeld": "pepers#0", "ms": 700}],
				"derde_zin": "Ha… ha… tsjoe! Dat was de bij.",
				"derde": [{"beeld": "pepers#3", "ms": 700}, {"beeld": "pepers#4", "ms": 900}, {"geluid": "nies"}, {"beeld": "pepers#5", "ms": 700}, {"beeld": "pepers#1", "ms": 500}, {"beeld": "pepers#0", "ms": 100}]},
			{"id": "gieter", "ding": "gieter", "geluid": "piep", "zin": "Ik heb vakantie. In dit oerwoud giet alles zichzelf.",
				"doet": [{"beeld": "gieter#1", "ms": 220}, {"beeld": "gieter#2", "ms": 260}, {"beeld": "gieter#1", "ms": 260}, {"beeld": "gieter#2", "ms": 260}, {"beeld": "gieter#0", "ms": 500}],
				"derde_zin": "Buiten is het droog. Daar durf ik niet.",
				"derde": [{"beeld": "gieter#1", "ms": 90}, {"beeld": "gieter#2", "ms": 90}, {"beeld": "gieter#1", "ms": 90}, {"beeld": "gieter#2", "ms": 90}, {"beeld": "gieter#1", "ms": 90}, {"beeld": "gieter#0", "ms": 700}]},
			{"id": "plas", "ding": "plas", "als": NAT, "geluid": "plons", "doet": [{"schud": 2}, {"deeltjes": "druppel", "aantal": 14}, {"geluid": "spetter"}, {"schud": 1}, {"deeltjes": "druppel"}]}],
		"verstop": [_verstop("achter_tent", 196, 262, "tent"), _verstop("bij_ton", 86, 214), _verstop("tussen_sla", 124, 230), _verstop("bij_achterdeur", 246, 210), _verstop("bij_gieter", 46, 214), _verstop("onder_pepers", 190, 212)],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 160))
	tint = Vector3(0.74, 0.80, 0.92)
	# --- buiten: een droog, vaal lenteland onder een bleke lucht; in de avond hangt er regen
	var nu := avond
	avond = false                                                      # zo komen er geen sterren: het regent dan
	lucht([Color("#5A6494"), Color("#66709E"), Color("#757EAA"), Color("#878DB4"), Color("#9D9DBE"), Color("#B8AEC4")] if nu else
		[Color("#B9DDEB"), Color("#C6E3EA"), Color("#D4E8E4"), Color("#E2ECDB"), Color("#EEEED2"), Color("#F5EECF")], 128)
	avond = nu
	grond("eigen/land", 118)
	na_grond(_buiten)
	# --- de vloer: tot onder in beeld, want je staat er middenin
	var rond := []
	for i in 40:
		var t := PI + PI * i / 39.0
		var q := voxel(Glas.MX + (Glas.RX + 3) * cos(t), Glas.MY + Glas.RY * sin(t))
		rond.append([q.x, q.y])
	for q in [[330, 420], [-60, 420]]: rond.append([voxel(q[0], q[1]).x, voxel(q[0], q[1]).y])
	var vloer: Gebied = veelhoek(rond)
	vlak(vloer, "eigen/vloer")
	na_grond(_glas)
	var naast: Gebied = vloer
	for lijn: Array in preload("res://plekken/kas_oerwoud/texturen.gd").PAD: naast = zonder(naast, strook(lijn.map(func(q): return [voxel(q[0], q[1]).x, voxel(q[0], q[1]).y]), 34))
	strooi(["klaver", "hartjesblad", "plantje", "kiem"], naast, 46, {"groep": 3, "zaad": 5})
	strooi(["madelief_klein", "boterbloem"], naast, 18, {"groep": 3, "zaad": 11})
	# --- wat tegen het glas groeit
	_plant("laag", 86, 178)
	_plant("banaan", 44, 190)
	_plant("varen", 206, 186)
	_plant("gaten", 264, 236)
	_plant("varen", 12, 264)
	_plant("banaan", 268, 322)
	_plant("laag", 250, 352)
	for q in [[22, 158, "roze", 9], [60, 146, "geel", 7], [252, 224, "roze", 9], [262, 300, "lila", 8], [10, 256, "geel", 7]]:
		var v := voxel(q[0], q[1])
		zet("bloem", v.x, v.y, {"ver": q[1] < 180, "d": 40, "p": {"kleur": q[2], "r": float(q[3])}, "blok": false, "los": false, "schaduw": false})
	# --- tegen de achterwand
	_achter("druppels", "druppels", 135, 160, 4, {"ms": 420})
	_achter("regen_buiten", "regen_buiten", 135, 160, 4, {"ms": 110})
	dingen[-1]["als"] = NAT
	_achter("stroman", "stroman", 108, 152, 2, {"ms": 1900})
	for k in range(2, 5): beeldje("stroman#%d" % k, "stroman", {"beeld": k})
	_achter("dak", "dak", 135, 160, 3, {"lus": false})
	_achter("gieter", "gieter", 70, 118, 3, {"lus": false})
	_achter("tomaten", "tomaten", 135, 160, 9, {"lus": false})
	beeldje("tomaten_aan", "tomaten", {"aan": true})
	if not avond: dingen[-1]["avond"] = "tomaten_aan"
	# --- de spullen
	_ding("ton", "ton", TON[0], TON[1], 2, {"ms": 700})
	for k in [2, 3]: beeldje("ton#%d" % k, "ton", {"beeld": k})
	_ding("sla", "sla", SLA[0], SLA[1], 2, {"als": "sla_leest", "ms": 1700, "p": {"doe": "lees"}, "blok": false, "schaduw": false})
	for q in KROPPEN.map(func(k): return [k[0], k[1], int(9 * k[2])]):
		var m := _vx(SLA[0] + q[0], SLA[1] + q[1] - 4)
		blok.append([m[0] - q[2] + 3, m[1] - q[2] + 3, m[0] + q[2] - 3, m[1] + q[2] - 3])
	for k in 2:
		beeldje("sla_slaat#%d" % k, "sla", {"doe": "slaat", "beeld": k})
		beeldje("sla_schuilt#%d" % k, "sla", {"doe": "schuilt", "beeld": k})
		beeldje("sla_wip#%d" % k, "sla", {"doe": "wip", "beeld": k})
		beeldje("sla#%d" % k, "sla", {"doe": "rust", "beeld": k})
	beeldje("sla_buigt", "sla", {"doe": "buigt"})
	_ding("pepers", "pepers", 210, 196, 2, {"ms": 420, "blok": false, "schaduw": false})
	for k in range(2, 6): beeldje("pepers#%d" % k, "pepers", {"beeld": k})
	_ding("tent", "tent", TENT[0], TENT[1], 4, {"lus": false})
	_ding("kookvuur", "kookvuur", VUUR[0], VUUR[1], 3, {"ms": 240})
	_blok_van("vuurvorm", VUUR)
	_ding("sop", "sop", VUUR[0], VUUR[1], 3, {"ms": 320, "d": 2, "schaduw": false, "blok": false})
	dingen[-1]["als"] = ["en", "sop_gelezen", ["niet", "dag_klaar"]]
	_ding("soepbord", "soepbord", BORD[0], BORD[1], 1, {"als": "soepbord"})
	_blok_van("bordvorm", BORD)
	beeldje("soepbord_hoed", "soepbord", {"hoed": true})
	for k in [1, 2]: beeldje("soepbord#%d" % k, "soepbord", {"glans": k})
	_ding("tuinbord", "tuinbord", 222, 338, 1, {"d": 0})
	# --- wat er maar even is
	_ding("woldraad", "woldraad", 135, 160, 1, {"ver": true, "schaduw": false, "blok": false})
	dingen[-1]["als"] = ["en", ["lot", "muts", "draad"], "flap_rent"]
	_ding("plas", "plas", 138, 264, 3, {"ms": 260, "ver": true, "schaduw": false, "blok": false})
	dingen[-1]["als"] = NAT
	if not avond: dingen[-1]["avond"] = dingen[-1]["beeld"][0]              # warm licht maakt van blauw water zand: de plas houdt zijn eigen kleur
	_ding("regen_binnen", "regen_binnen", 135, 262, 4, {"ms": 90, "schaduw": false, "blok": false})
	dingen[-1]["als"] = NAT
	_ding("glim", "glim", 135, 160, 4, {"ms": 380, "d": 400, "schaduw": false, "blok": false})
	dingen[-1]["als"] = "dag_klaar"
	vooraan("hoek", -14, 374, {"waar": "links"})
	vooraan("hoek", 186, 378, {"waar": "rechts"})
	for q in Glas_TOMAAT(): lichtje_px(q[0], q[1], 40 if q[1] > 80 else 34)
	for q in [[136, 262, 70], [160, 206, 62], [70, 250, 52], [120, 312, 58], [214, 232, 50]]: lichtje_px(q[0], q[1], q[2])
	lichtje_px(VUUR[0], VUUR[1] - 14, 60, Palet.VUUR)

func Glas_TOMAAT() -> Array: return preload("res://plekken/kas_oerwoud/modellen.gd").TOMAAT
func lichtje_px(px: float, py: float, straal: int, kleur := Palet.LICHT_D) -> void: lichtjes.append([Vector2i(int(px), int(py)), straal, kleur])

func _blok_van(vorm: String, bij: Array) -> void:                       # een getekend ding met de schaduw en het blok van zijn vorm in voxels
	var q := voxel(bij[0], bij[1])
	_schaduw_en_blok(vorm, roundi(q.x), roundi(q.y), {}, {})

func _plant(soort: String, px: float, py: float) -> void:
	var q := voxel(px, py)
	zet("plant", q.x, q.y, {"p": {"soort": soort}, "blok": false, "los": false})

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
	var ver: Array = [Color("#DFE0BE"), Color("#D2D4AE"), Color("#C4C8A0")]
	var bij: Array = [Color("#EADBAA"), Color("#DECB98"), Color("#CFBB88"), Color("#BFA97A")]
	for x in b:
		var y1 := 104.0 - 12.0 * sin((x + 34) / 270.0 * PI * 1.25) - 2.0 * sin(x / 17.0)
		for y in range(int(y1), 136): _verf(x, y, ver[clampi(int((y - y1) / 9.0 + Ruis.vlek(x, y * 2, 9.0, 4) * 1.4 - 0.4), 0, 2)])
	_neer("molen", 84, 98)
	for x in b:
		var y1 := 120.0 - 9.0 * sin((x - 60) / 270.0 * PI * 1.1) + 1.5 * sin(x / 11.0)
		for y in range(int(y1), mini(230, int(Glas.vloer_y(x)))): _verf(x, y, bij[clampi(int((y - y1) / 12.0 + Ruis.vlek(x, y * 2, 7.0, 8) * 1.8 - 0.5), 0, 3)])
	_neer("boom", 206, 146)
	for d in [[[34, 212], [10, 206], [-12, 214]], [[232, 190], [246, 172], [262, 160], [284, 156]]]:          # de paden naar buiten
		Glas.lijn(d.map(func(q): return Vector2(q[0], q[1])), 24.0, func(x: int, y: int, dw: float) -> void:
			var rand := absf(dw) + Ruis.vlek(x, y * 2, 5.0, 3) * 0.5
			if rand <= 1.15 and y < Glas.vloer_y(x): _verf(x, y, Palet.ZAND[1] if rand < 0.8 else Palet.ZAND[3]))

func _neer(naam: String, px: int, py: int, p := {}, laag := VERTE) -> void:
	var q := _plaat(naam, p)
	_plak(q.img, px + q.dx, py + q.dy, laag)

# ------------------------------------------------------------------ het glas

const IJZER := [Color("#E2F6EA"), Color("#C2E8D6"), Color("#9DD5BF"), Color("#7ABCA6"), Color("#5D9E8D"), Color("#4B7F77")]

func _spijl(punten: Array, dik: float) -> void:
	Glas.lijn(punten, dik + 1.6, func(x: int, y: int, _d: float) -> void: _verf(x, y, IJZER[5], 1.0, MUUR))
	Glas.lijn(punten, dik, func(x: int, y: int, d: float) -> void: _verf(x, y, IJZER[1 if d < -0.2 else (2 if d < 0.4 else 3)], 1.0, MUUR))

func _boog(hoek: float, van := 0.0, tot := Glas.OPEN) -> Array:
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
	# het glas: beslagen, met schuine banen licht; boven het gat is er geen
	for x in b:
		var d := Glas.dak_y(x)
		if d > 9000: continue
		var gat := 9999.0
		for q: Vector2 in _ring(Glas.OPEN): if absf(q.x - x) < 1.6: gat = q.y
		var v := Glas.vloer_y(x)
		for y in range(maxi(0, int(d)), int(v)):
			if _in_deur(x, y) or (gat < 9000 and y < gat): continue
			var s := posmod(x * 2 + y * 3 / 2, 150)
			var t := 0.20 + 0.16 * Ruis.vlek(x, y, 16.0, 3)
			if s < 16 or s in range(22, 27): t += 0.24 if (x + y) % 2 == 0 or s < 11 else 0.12
			var i := y * b + x
			var laag := _laag[i]
			punt(x, y, Color("#E4F6E6") if not avond else Color("#A9AFCF"), t if not avond else t * 0.6)
			_laag[i] = laag
	# waas van blad dat tegen het glas drukt, van binnen
	for q in [["banaan", 30, 176, 0.42], ["gaten", 152, 160, 0.45], ["varen", 66, 170, 0.35], ["gaten", 236, 176, 0.40], ["varen", 176, 166, 0.30], ["laag", 128, 162, 0.30]]: _neer("plant", q[1], q[2], {"soort": q[0], "waas": q[3]}, MUUR)
	# de stenen voet, met mos
	for x in b:
		var v := Glas.vloer_y(x)
		if absf(x - Glas.MX) >= Glas.RX: continue
		for q in 9:
			var y := int(v) - q
			if _in_deur(x, y): continue
			_verf(x, y, Palet.STEEN[1 if q > 6 else (2 if (x + (q / 4) * 5) % 11 else 3)], 1.0, MUUR)
			if Ruis.vlek(x, 3, 9.0, 6) * 11.0 > 10.0 - q: _verf(x, y, Palet.LOOF[2 if q > 6 else 3], 1.0, MUUR)
	for i in Glas.HOEKEN.size() - 1: _spijl(_boog((Glas.HOEKEN[i] + Glas.HOEKEN[i + 1]) / 2.0, 0.0, 0.46), 1.0)
	_spijl(_ring(0.42), 1.6)
	_spijl(_ring(0.0), 3.0)
	for hk: float in Glas.HOEKEN: _spijl([Glas.wand(hk, 0), Glas.wand(hk, Glas.H)] + _boog(hk), 3.0)
	_spijl(_ring(Glas.OPEN), 3.2)
	for q in [[14, 128, -1], [258, 124, 1], [40, 74, -1], [232, 72, 1]]: _neer("uitblad", q[0], q[1], {"kant": q[2], "zaad": q[1]}, MUUR)      # ook opzij groeit het naar buiten
	for q in [[44, 108, 34, 1], [30, 122, 26, 4], [232, 112, 40, 2], [92, 90, 24, 3], [214, 98, 22, 6]]: _neer("liaan", q[0], q[1], {"lang": q[2], "zaad": q[3]}, MUUR)
	_neer("dakblad", 135, 88, {}, MUUR)
	_deuren()
	_neer("rank", 135, 160, {}, MUUR)
	_zonlicht()

## Het licht dat door het gat naar binnen valt: twee banen, en een vlek op het pad voor de sla.
func _zonlicht() -> void:
	if avond: return
	for y in range(60, 300):
		for x in b:
			var f := (y - 60) / 200.0
			var m := 150.0 - 14.0 * f
			var u := absf(x - m) / (22.0 + 34.0 * f)
			if y > 262 and Vector2((x - 136) / 56.0, (y - 262) / 20.0).length() > 1.0: continue
			if u < 1.0 and y <= 262: punt(x, y, Color("#FFFBD8"), (0.24 if u < 0.55 else 0.13) + (0.04 if (x + y) % 2 == 0 else 0.0))
			if Vector2((x - 136) / 56.0, (y - 262) / 20.0).length() < 1.0: punt(x, y, Color("#FFF9D2"), 0.26 if (x + y) % 2 == 0 else 0.20)

const LAK := [Color("#FFFDF6"), Color("#F5EFE4"), Color("#E4DCD4"), Color("#CBC2C2")]

func _deuren() -> void:
	for d in Glas.DEUREN:
		var links: bool = d[0] > 90
		var p0 := Glas.wand(d[1] - 2.0, 0)
		var p1 := Glas.wand(d[0] + 3.0, 0)
		var sch := p1 if links else p0                                     # de open deur staat naar binnen tegen de wand
		var uit := Vector2(12, -2) if links else Vector2(-12, -2)
		for i in 13:
			var q := sch + uit * (i / 12.0)
			for y in 50:
				var rand := i in [0, 1, 11, 12] or y < 10 or y > 46 or y == 29
				_verf(int(q.x), int(q.y) - y, IJZER[1 if i > 0 else 3] if rand else Color("#DDF3EC"), 1.0 if rand else 0.6, MUUR)
		var boog := [p0]
		for i in 13:
			var f := i / 12.0
			boog.append(Vector2(lerpf(p0.x, p1.x, f), lerpf(p0.y, p1.y, f) - 47.0 - sin(f * PI) * 7.0))
		boog.append(p1)
		Glas.lijn(boog, 6.4, func(x: int, y: int, _d: float) -> void: _verf(x, y, Color("#7C8C86"), 1.0, MUUR))
		Glas.lijn(boog, 4.6, func(x: int, y: int, dw: float) -> void: _verf(x, y, LAK[0 if dw < 0.1 else 2], 1.0, MUUR))
		Glas.lijn([p0, p1], 3.0, func(x: int, y: int, _d: float) -> void: _verf(x, y, Palet.STEEN[1], 1.0, MUUR))
