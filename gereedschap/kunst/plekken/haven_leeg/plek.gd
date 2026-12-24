# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De haven is leeg (aflevering 5). Het water is weg en je loopt over de bodem, waar je nooit kon komen. Links de kade als een hoge muur met wier,
## met een trap omlaag; in het midden een zandbank met het grote anker; daarachter ligt de boot van Roest op zijn buik; rechts de laatste poel.
## Een rij ronde hoopjes loopt van de boot naar achteren, naar het paaltje waar het eiland lag.
## TWEE STANDEN, een indeling. A = leeg (alles wat hier staat). B = de zee is terug: `vol` bouwt dezelfde plek nog eens met water, en alles wat
## dan anders is wordt de laag `zee` (vier beeldjes: het water komt van achteren aanlopen; het laatste is vol). Wat alleen in B te zien is (zee,
## golven, eiland, vuurlicht) staat er altijd, met een leeg beeld: het script zet het aan met een toestand, ook midden in een scene. Zie standen.json.
const Mod := preload("res://plekken/haven_leeg/modellen.gd")
const Vijf := preload("res://erbij5/_modellen.gd")
const Water := preload("res://texturen/water.gd")

const HOOG := 34                   ## de kade, in px boven de zandbank
const DIEP := 10                   ## de bodem, in px onder de zandbank
const PEIL := 4                    ## het water in B, in px onder de zandbank
const RAND := 30                   ## x van de kademuur
const EIND := 46                   ## z waar de kade ophoudt
const BOOT := Vector2(187, 179)    ## in pixels
const ANKER := Vector2(82, 258)
const POEL := Vector2(246, 232)
const KRAB := Vector2(217, 246)
const STOP := Vector2(112, 336)
const EILAND := Vector2(146, 131)
const FLAP := Vector2(62, 280)
const HOOPJES := [[122, 226, 1.0], [107, 208, 0.95], [110, 188, 0.88], [121, 171, 0.80], [116, 155, 0.72], [122, 141, 0.62]]
const VOL := ["of", "kade_klaar", "dag_klaar"]
const LEEG_ := ["niet", VOL]

var vol := false

func v(px: float, py: float) -> Array:
	var q := voxel(px, py)
	return [snappedf(q.x, 0.25), snappedf(q.y, 0.25)]

func staat(px: float, py: float, kijkt: int) -> Array: return v(px, py) + [kijkt]
func schuil(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": ""}
func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]} if q is Array else q)

func gegevens() -> Dictionary:
	o = Vector2i(135, 96)
	return {
		"naam": "De haven", "gebied": "water", "geluid": "wind", "avond": true,
		"vloer": [[56, 234], [84, 242], [114, 250], [150, 234], [190, 226], [204, 250], [206, 276], [214, 298], [230, 314], [262, 318], [262, 338], [226, 334], [190, 314], [130, 316], [66, 306], [32, 290], [28, 262], [42, 240]].map(func(q): return v(q[0], q[1])),
		"staan": {"speler": staat(131, 293, 0), "maatje": staat(181, 307, 3), "gast": staat(153, 245, 0), "gast2": staat(FLAP.x, FLAP.y, 0)},
		"eigen_zit": ["gast2"],                                            # Flap zit daar IN de wol; Vries staat er vrij
		"uitgangen": [
			{"id": "markt", "naar": "markt_papier", "vlak": [0, 176, 58, 62], "loop": v(60, 238), "richting": "links"},
			{"id": "wolk", "naar": "wolk", "vlak": [226, 302, 44, 50], "loop": v(246, 324), "richting": "rechts"}],
		"grapjes": [
			{"id": "boot", "ding": "bootogen", "vlak": [128, 60, 118, 146], "geluid": "kraak", "zin": "Ik lig op mijn buik op het droge. Het zand kriebelt vreselijk.",
				"doet": b_("bootogen", [[1, 260], [3, 700], [1, 130], [2, 900], {"geluid": "kraak"}, [1, 130], [4, 800], [1, 200], [0, 60]]),
				"derde_zin": "Duw maar niet. Ik wacht wel op water.",
				"derde": b_("bootogen", [[1, 260], [2, 600], [1, 120], [3, 500], {"geluid": "gaap"}, [1, 900], [3, 300], [1, 500], [0, 60]])},
			{"id": "was", "ding": "was", "geluid": "muziek", "zin": "De was is droog. Voor het eerst.",
				"doet": b_("was_droog", [[2, 220], [3, 220], {"deeltjes": "noot"}, [2, 220], [3, 220], [2, 360], [3, 220], [0, 100]])},
			{"id": "anker", "ding": "anker", "geluid": "tring", "zin": "Ik lig hier al honderd jaar. Eindelijk bezoek.",
				"doet": b_("anker", [[1, 500], [2, 900], [1, 140], [2, 700], [4, 900], [0, 60]]),
				"derde_zin": "Til mij eens op. Nee? Dat dacht ik al.",
				"derde": b_("anker", [[2, 700], {"schud": 2}, {"geluid": "kraak"}, [3, 700], [2, 300], [3, 500], [4, 800], [0, 60]])},
			{"id": "poel", "ding": "poel", "vlak": [172, 194, 98, 58], "geluid": "klik", "zin": "Dit is de allerlaatste poel. Daarom is hij van mij.",
				"doet": b_("krab", [[2, 240], [3, 130], {"geluid": "klik"}, [2, 140], [3, 130], [0, 400], [1, 200], [0, 100]]),
				"derde_zin": "Kijken mag. Knijpen doe ik. Post lees ik niet.",
				"derde": b_("krab", [[4, 220], [5, 120], {"geluid": "klik"}, [4, 140], [5, 120], {"geluid": "klik"}, [4, 140], [5, 120], {"deeltjes": "druppel"}, [0, 200], [1, 600], [0, 100]])},
			{"id": "stop", "ding": "stop", "geluid": "plop", "zin": "Ik zit er nog in. Het ligt niet aan mij.",
				"doet": b_("stop", [[1, 500], [2, 900], [3, 800], [0, 60]]),
				"derde_zin": "Niet trekken! Straks loopt het zand ook weg.",
				"derde": b_("stop", [{"schud": 2}, [2, 500], {"geluid": "kraak"}, [1, 200], [2, 700], {"deeltjes": "stof"}, [3, 900], [0, 60]])},
			{"id": "schelp", "ding": "schelp", "geluid": "zee", "zin": "Houd mij bij je oor. Hoor je de zee?",
				"doet": b_("schelp", [[1, 260], [2, 900], [3, 300], [2, 700], [1, 200], [0, 60]]),
				"derde_zin": "Nee? Ik ook niet. Hij is weg.",
				"derde": b_("schelp", [[1, 300], [3, 700], [2, 900], [1, 700], [0, 60]])},
			{"id": "zeester", "ding": "zeester", "geluid": "tinkel", "zin": "Ik zon. Vandaag ben ik een ster op het droge.",
				"doet": b_("zeester", [[1, 240], [2, 240], [1, 240], [2, 240], [1, 400], {"deeltjes": "ster"}, [0, 100]]),
				"derde_zin": "Niet omdraaien. Deze kant is nog niet bruin.",
				"derde": b_("zeester", [[3, 1100], {"schud": 1}, [3, 700], [0, 100]])},
			{"id": "laars", "ding": "laars", "geluid": "plop", "zin": "Bezet! Ik woon hier. En ik schrijf brieven.",
				"doet": b_("laars", [{"schud": 1}, [1, 550], {"geluid": "plop"}, [2, 1100], [1, 250], [0, 100]]),
				"derde_zin": "Hier is de huur, schipper!",
				"derde": b_("laars", [[1, 250], [2, 350], {"geluid": "plop"}, [3, 500], {"deeltjes": "ster"}, {"hop": 5}, {"hop": 3}, {"wacht": 900}, [2, 250], [1, 200], [0, 100]])},
			{"id": "meeuw", "ding": "meeuw", "geluid": "krijs", "zin": "Hé, dit is mijn kraan!",
				"doet": b_("meeuw", [[2, 420], [0, 160], [2, 420], [0, 300], [1, 700], [0, 100]]),
				"derde_zin": "Beet! Een brief. Daar eet ik niet van.",
				"derde": b_("meeuw", [{"geluid": "kraak"}, [3, 360], [4, 900], {"geluid": "kraak"}, [3, 300], [5, 700], {"geluid": "krijs"}, [6, 300], [5, 900], [6, 300], [0, 100]])},
			{"id": "ton", "ding": "ton", "geluid": "klop", "zin": "Ik ben maar een ton, hoor!",
				"doet": b_("ton", [{"schud": 2}, {"wacht": 200}, [1, 600], {"geluid": "trippel"}, [2, 130], [1, 130], [2, 130], [1, 130], {"wacht": 400}, {"geluid": "klop"}, [0, 60], {"deeltjes": "stof"}])}],
		"verstop": [schuil("bij_anker", 106, 272), schuil("naast_de_boot", 118, 248), schuil("bij_trap", 34, 254), schuil("bij_schelp", 58, 310), schuil("bij_ketting", 30, 280), schuil("op_de_zandbank", 154, 312)],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	tint = Vector3(0.74, 0.79, 0.89)                                          # niet hoger: anders loopt wit over
	_ver_weg()
	# --- de bodem: overal nat zand, met een zandbank en een duin die hoger liggen, en de kade als muur
	grond("eigen/bodem", 111, {"zij": "eigen/bodem"})
	verhoog(overal(), -DIEP)
	var bank := _bank()
	_op_nul(bank, 7.0, "eigen/bank")
	var duin := _pixels([[222, 310], [246, 300], [300, 292], [300, 400], [200, 400], [206, 352], [226, 342]]).ruw(2.5)
	_op_nul(duin, 6.0, "eigen/duin")
	var gras := _pixels([[244, 306], [258, 298], [300, 290], [300, 312], [258, 313]]).ruw(2.0)
	vlak(gras, "gras", {"rand": "eigen/duin", "randbreed": 1.5, "rafel": 0.6})
	var gras2 := _pixels([[214, 356], [232, 344], [300, 340], [300, 400], [200, 400]]).ruw(2.0)
	vlak(gras2, "gras", {"rand": "eigen/duin", "randbreed": 1.5, "rafel": 0.6})
	verhoog(_pixels([[252, 308], [264, 298], [300, 288], [300, 312], [264, 312]]).ruw(2.0), 12, 5.0)
	_kade()
	if vol: _vol_water()
	else:
		var q := voxel(POEL.x, POEL.y)
		vlak(ovaal(q.x, q.y, 17.5, 15.5).ruw(2.5), "zand/nat", {"rafel": 0.3})
		_poel(ovaal(q.x, q.y, 15.0, 13.0).ruw(2.5))
	strooi(["schelp_s", "schelp_r", "steentje"], _pixels([[24, 246], [90, 216], [200, 236], [214, 300], [120, 312], [40, 300]]), 14, {"op": ["eigen"], "zaad": 9})
	if not vol:
		strooi(["schelp_s", "schelp_r", "wiertje", "wormpje", "wormpje", "mossel", "steentje"], overal(), 74, {"op": ["eigen"], "zaad": 4})
	strooi(["spriet", "pol", "helm", "madelief"], samen(gras, gras2), 26, {"op": ["gras"]})
	_los()
	vooraan("gras_voor", 246, 369, {"zaad": 5, "breed": 26, "bloem": Palet.GEEL[1]})

func _pixels(rij: Array) -> Gebied: return veelhoek(rij.map(func(q): return v(q[0], q[1])))

func _bank() -> Gebied:
	return _pixels([[36, 236], [60, 228], [90, 236], [114, 242], [140, 232], [158, 216], [196, 214], [214, 238], [214, 272], [222, 296], [240, 306], [250, 346], [216, 340], [188, 322], [130, 324], [62, 316], [18, 296], [14, 262]]).ruw(2.0)

## Breng een gebied terug op hoogte 0, met een glooiing naar de bodem eromheen.
func _op_nul(g: Gebied, glooi: float, naam: String) -> void:
	var m := _stof(naam)
	_elke(g, glooi, func(i: int, a: float, x: int, z: int) -> void:
		if a <= 0.0:
			_hg[i] = 0
			_mt[i] = m
		else:
			var t := a / glooi
			_hg[i] = maxi(_hg[i], -roundi(DIEP * t * t * (3.0 - 2.0 * t)))
			if a + (Ruis.punt(x, z, 5) - 0.5) * 2.0 < glooi * 0.35: _mt[i] = m)

func _kade() -> void:
	var dek := _stof("eigen/dek")
	var wand := _stof("eigen/wand")
	_elke(vak(-3, EIND, RAND + 1, 400), 0.0, func(i: int, _a: float, _x: int, _z: int) -> void:
		_hg[i] = HOOG
		_mt[i] = dek
		_zy[i] = wand)

func _poel(g: Gebied) -> void:
	var m := _stof("eigen/poel")
	_stoffen[m]["water"] = true
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void:
		_mt[i] = m
		_hg[i] = -DIEP - 2
		_oev[i] = clampi(int(-a * 4.0) + 1, 1, 60))

## Stand B: alles wat lager ligt dan PEIL staat onder water. Hoe verder van de kant, hoe dieper van kleur.
func _vol_water() -> void:
	var m := _stof("water/zee")
	_stoffen[m]["water"] = true
	var onder := PackedByteArray()
	onder.resize(_nx * _nz)
	for i in _nx * _nz: if _mt[i] >= 0 and _hg[i] < -PEIL: onder[i] = 1
	var af := PackedInt32Array()                                            # stapjes tot de kant
	af.resize(_nx * _nz)
	for i in af.size(): af[i] = 0 if _mt[i] >= 0 and onder[i] == 0 else 99
	for ronde in 2:
		var bereik := range(af.size()) if ronde == 0 else range(af.size() - 1, -1, -1)
		var s := -1 if ronde == 0 else 1
		for i in bereik:
			var x: int = i / _nz
			var z: int = i % _nz
			if x + s >= 0 and x + s < _nx: af[i] = mini(af[i], af[i + s * _nz] + 1)
			if z + s >= 0 and z + s < _nz: af[i] = mini(af[i], af[i + s] + 1)
	for i in _nx * _nz:
		if onder[i] == 0: continue
		_mt[i] = m
		_hg[i] = -PEIL
		_oev[i] = clampi(af[i] * 4 - 2, 1, 255)

func _ver_weg() -> void:
	lucht("dag", 112, {"zon": Vector2i(140, 30), "maan": Vector2i(140, 30)})
	wolk(30, 44, 38, 3)
	wolk(196, 26, 30, 6)
	verte("zee", 113, 9, {"zaad": 3})
	verte("eigen/kaap", 124, 90, {"nevel": 0.04})

func ding_px(id_: String, naam: String, px: float, py: float, n := 1, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], n, op)

func _los() -> void:
	const LAAG := -DIEP / 2.0
	# --- op de kade
	zet("kraan", 9, 51, {"y": HOOG / 2.0, "blok": false, "los": false})
	ding("meeuw", "meeuwhaak", 20, 40, 3, {"als": "meeuw", "lus": false, "y": HOOG / 2.0 + 38 - Mod.KORTER, "d": 40, "blok": false, "schaduw": false})
	for k in range(3, 7): beeldje("meeuw#%d" % k, "meeuwhaak", {"beeld": k})
	_lus(["meeuw#0", "meeuw#0", "meeuw#0", "meeuw#0", "meeuw#1", "meeuw#1"], 750)
	ding("havenbord", "havenbord", 13, 65, 1, {"y": HOOG / 2.0, "blok": false})
	ding("ton", "tonpoot", 24, 54, 3, {"als": "ton", "lus": false, "y": HOOG / 2.0, "blok": false})
	ding("laars", "laars", 26, 71, 4, {"lus": false, "y": HOOG / 2.0, "blok": false})
	zet("trap", 47, 87, {"blok": [27, 78, 50, 96], "los": false})
	# --- de boot, met alles eraan op hetzelfde voetpunt
	var b := v(BOOT.x, BOOT.y)
	var bl := [b[0] - 12, b[1] - 29, b[0] + 13, b[1] + 28]
	ding("boot", "boot", b[0], b[1], 1, {"als": "boot_droog", "p": {"droog": not vol}, "y": LAAG if not vol else -PEIL / 2.0 - 3.0, "blok": bl, "spiegel": vol})
	_naam("boot_droog")
	var hoger := Vector2i(0, roundi(2.0 * (LAAG - (-PEIL / 2.0 - 3.0))))                     # drijvend ligt hij net iets anders dan op het zand
	platen["boot"] = _verschuif(_plaat("boot", {}), hoger)
	ding("bootogen", "bootogen", b[0], b[1], 5, {"lus": false, "y": LAAG, "d": 1, "blok": false, "schaduw": false, "p": {"droog": true}})
	for k in 5: platen["bootogen_vol#%d" % k] = _verschuif(_plaat("bootogen", {"beeld": k}), hoger)
	ding("was", "was", b[0], b[1], 2, {"als": "was_droog", "y": LAAG, "d": 3, "ms": 900, "blok": false, "schaduw": false, "p": {"droog": true}})
	for k in [2, 3]: beeldje("was_droog#%d" % k, "was", {"beeld": k, "droog": true})
	for k in 4: platen[["was_vol#0", "was_vol#1", "was_vol_dans#0", "was_vol_dans#1"][k]] = _verschuif(_plaat("was", {"beeld": k}), hoger)
	ding("botbord", "botbord", b[0], b[1], 1, {"y": LAAG, "d": 2, "blok": false, "schaduw": false, "p": {"droog": true}})
	_naam("botbord")
	for w: Array in [["botbord", {}], ["bootbord", {"heel": true}]]:
		for g in 3: platen[w[0] + ("" if g == 0 else "#%d" % g)] = _plaat("botbord", w[1].merged({"droog": true, "glans": g}))
		platen[w[0] + "_vol"] = _verschuif(_plaat("botbord", w[1]), hoger)
	# --- op de zandbank
	ding_px("ketting", "ketting", 46, 270, 1, {"ver": true, "p": {"punten": [[-24, 12], [-16, 4], [-6, 4], [6, -6], [20, -4], [30, -10]]}})
	ding_px("anker", "anker", ANKER.x, ANKER.y, 5, {"lus": false, "blok": [v(ANKER.x, ANKER.y)[0] - 3, v(ANKER.x, ANKER.y)[1] - 14, v(ANKER.x, ANKER.y)[0] + 5, v(ANKER.x, ANKER.y)[1] + 7]})
	ding_px("schelp", "schelp", 32, 312, 4, {"lus": false})
	blok.append([v(32, 312)[0] - 5, v(32, 312)[1] - 5, v(32, 312)[0] + 5, v(32, 312)[1] + 5])
	ding_px("poel", "krab", KRAB.x, KRAB.y, 6, {"als": "krab", "lus": false})
	_lus(["krab#0", "krab#0", "krab#0", "krab#0", "krab#0", "krab#1"], 320)
	# --- alleen als de haven leeg is
	if not vol:
		ding_px("poelglans", "poelglans", POEL.x + 4, POEL.y + 12, 4, {"ver": true, "ms": 460})
		for i in HOOPJES.size():
			var h: Array = HOOPJES[i]
			zet("hoopje", v(h[0], h[1])[0], v(h[0], h[1])[1], {"y": LAAG, "blok": false, "los": false, "p": {"maat": h[2], "zaad": i + 1}})
		ding("hoopjes", "niets", 0, 0, 1, {"ver": true, "schaduw": false})
		for w in [[40, 334, 2], [226, 206, 4], [156, 344, 7], [94, 216, 3]]: zet("wier", v(w[0], w[1])[0], v(w[0], w[1])[1], {"ver": true, "p": {"zaad": w[2]}})
		for f: Array in [["fles_1", 212, 288, 0, 1.0], ["fles_2", 231, 296, 1, -1.0], ["fles_3", 255, 284, 2, 1.0]]:
			ding_px("flessen" if f[0] == "fles_2" else f[0], "fles", f[1], f[2], 1, {"als": f[0], "y": hoogte(v(f[1], f[2])[0], v(f[1], f[2])[1]) / 2.0, "p": {"kleur": f[3], "scheef": f[4]}})
			_naam(f[0])
			for k in 2: beeldje("%s_drijft#%d" % [f[0], k], "dobber", {"beeld": k, "kleur": f[3], "scheef": f[4]})      # als de zee eronder komt: hij dobbert, en drijft weg
		ding_px("stopketting", "ketting", STOP.x + 30, STOP.y + 4, 1, {"als": "stopketting", "ver": true, "p": {"punten": [[-12, -2], [2, 4], [16, 1], [30, 7], [44, 3]]}})
		ding_px("stop", "stop", STOP.x, STOP.y, 4, {"lus": false, "y": LAAG})
		platen["leeg"] = _plaat("niets", {})                              # hier vloeit iets in weg als het water komt
		ding_px("zeester", "zeester", 58, 340, 4, {"lus": false, "ver": true})
		ding_px("eilandbrief", "eilandbrief", EILAND.x, EILAND.y, 2, {"y": LAAG, "ms": 900})
		for i in 3:
			ding("brief_%d" % i, "vliegbrief", v([58, 140, 246][i], [10, 4, 0][i])[0], v([58, 140, 246][i], [10, 4, 0][i])[1], 12, {"als": "vliegbrief" if i == 0 else "vliegbrief", "ver": true, "ms": 330, "schaduw": false})
			dingen[-1]["beeld"] = range(12).map(func(k): return "vliegbrief#%d" % ((k + i * 5) % 12))
			dingen[-1]["als"] = ["niet", "rijm_goed"]
		_bij("poel")["loop"] = [102.75, 85.25]      # voor de poel, links van de flessen: zo staat niemand voor Hik
		for id_ in ["poelglans", "hoopjes", "flessen", "fles_1", "fles_3", "stop", "stopketting", "zeester", "eilandbrief"]: _bij(id_)["als"] = LEEG_
	# --- alleen als de zee terug is
	ding_px("eiland", "niets", EILAND.x, EILAND.y + 6, 1, {"y": -PEIL / 2.0, "ms": 420, "blok": false, "schaduw": false})
	for k in 4: beeldje("eiland#%d" % k, "eiland", {"beeld": k})
	ding("vuurlicht", "niets", v(256, 60)[0], v(256, 60)[1], 1, {"ver": true, "ms": 700, "schaduw": false})
	for k in 4: beeldje("vuurlicht#%d" % k, "vuurlicht", {"beeld": k})
	# --- Flap en de wol
	ding("wolpak", "wolpak", v(FLAP.x, FLAP.y)[0], v(FLAP.x, FLAP.y)[1], 3, {"lus": false, "d": 9, "blok": false, "schaduw": false, "p": {"anker": [ANKER.x - FLAP.x, ANKER.y - FLAP.y]}})
	_bij("wolpak")["als"] = ["en", "flap_rent", ["niet", "muts_af"]]
	verschoven("wolpak", "wolpak#0", Vector2i.ZERO)
	for k in 3: beeldje("flaprol#%d" % k, "flaprol", {"beeld": k})
	ding("woldraad", "woldraad", v(0, 0)[0], v(0, 0)[1], 1, {"ver": true, "schaduw": false})
	_naam("woldraad")
	_bij("woldraad")["als"] = ["en", "flap_rent", LEEG_]
	zet("duinhek", v(228, 338)[0], v(228, 338)[1], {"los": false})
	zet("duinhek", v(262, 346)[0], v(262, 346)[1], {"los": false})
	zet("tros", v(228, 338)[0], v(228, 338)[1], {"los": false, "blok": false, "d": 1, "p": {"van": [2, -16], "naar": [36, -8], "zak": 5.0}})
	lichtjes.append([Vector2i(256, 62), 34, Palet.LICHT_D])
	lichtjes.append([Vector2i(63, 98), 58, Palet.LICHT_D])                    # de lantaarn aan de kraan
	lichtjes.append([Vector2i(218, 176), 52, Palet.LICHT_D])                  # de raampjes van de boot

func _bij(id_: String) -> Dictionary:
	for d in dingen: if d.id == id_: return d
	push_error("geen ding " + id_)
	return {}

func _verschuif(q: Art.Plaat, px: Vector2i) -> Art.Plaat: return Art.Plaat.new(q.img, q.dx + px.x, q.dy + px.y)

func _lus(beeld: Array, ms: int) -> void:
	dingen[-1].beeld = beeld
	dingen[-1].ms = ms
	dingen[-1].lus = true

## Een ding met een beeldje heet in het verhaal zonder nummer.
func _naam(naam: String) -> void:
	platen[naam] = platen[naam + "#0"]
	platen.erase(naam + "#0")
	dingen[-1].plaat = naam
	dingen[-1].beeld = [naam]

# ------------------------------------------------------------------ de zee komt terug

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	var w = get_script().new()
	w.id = id
	w.map = map
	w.vol = true
	w.bouw()
	Water.beweeg(w, {"soort": "zee", "dicht": 10, "ms": 520, "id": "golven"})
	w.maak_af()
	var a: Image = _naar_image()
	var z: Image = w._naar_image()
	# hoe laat het water ergens komt: 0 bij de einder, 1 vooraan; in de luwte van de bank later
	for k in 4:
		var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in b:
				var c := z.get_pixel(x, y)
				if c == a.get_pixel(x, y): continue
				var nat: bool = w._laag[y * b + x] == WATER
				if k < 3:
					var t: float = (y - 111) / 249.0 + (Ruis.vlek(x, y * 2.0, 40.0, 7) - 0.5) * 0.16 + (Ruis.vlek(x, y * 2.0, 12.0, 8) - 0.5) * 0.04
					var kom: float = [0.16, 0.42, 0.72][k]
					if t > kom: continue
					if nat and t > kom - 0.022: c = Color("#F8FFFC")
					elif nat and t > kom - 0.05: c = c.lerp(Palet.ZEE[0], 0.6)
				img.set_pixel(x, y, c)
		var r := img.get_used_rect()
		platen["zee#%d" % k] = Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)
	var golven: Array = w.dingen.filter(func(d): return d.id == "golven")
	for d in golven:
		for n: String in d.beeld: platen[n] = w.platen[n]
		d["plaat"] = "niets#0"
		d["beeld"] = ["niets#0"]
		d["lus"] = false
	dingen = [{"id": "zee", "plaat": "niets#0", "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": ["niets#0"], "ms": 420, "lus": false}] + golven + dingen
