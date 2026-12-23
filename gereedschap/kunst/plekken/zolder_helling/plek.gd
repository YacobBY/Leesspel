# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De zolder als glijbaan (aflevering 3): een gladde baan van sneeuw van links boven naar het grote ronde raam, dat wijd openstaat.
## Twee standen met dezelfde indeling: de gewone plaat (sneeuw binnen, herfst buiten) en "winter" = na het rijm (sneeuw weg, alles nat, buiten wit).
## De sneeuw is een heuvel (heuvel.gd) die hieronder per pixelkolom getekend wordt (_sneeuw). De loopvloer ligt vooraan, op hoogte 0. Alles staat op een PIXEL (vp):
## ook wat half in de helling steekt, dus dieper in beeld is altijd dieper gesorteerd.
const Oud := preload("res://plekken/zolder/modellen.gd")
const Tex := preload("res://plekken/zolder_helling/texturen.gd")
const O := Vector2i(70, 140)
const HK := 12.0                 ## zo hoog is het lage muurtje links (voxels)
const T := 1.55                  ## het dak stijgt zoveel voxels per voxel naar rechts
const SPAR := 6.0
const SPAR_OM := 26.0
const RAAM := Vector2(72, 31)    ## midden van het ronde raam op de gevel: x en hoogte
const R := 25.0
const S: Array = Palet.SNEEUW
const Heuvel := preload("res://plekken/zolder_helling/heuvel.gd")
const HALF := Heuvel.HALF
const GAT := [70, 86, 81]          ## het trapgat: x van, x tot, z van; het loopt links onder uit beeld

static func vp(px: float, rij: float) -> Vector2:
	return Vector2(roundf((rij - O.y + (px - O.x) / 2.0) / 2.0), roundf((rij - O.y - (px - O.x) / 2.0) / 2.0))

static func _st(px: float, rij: float, r: int) -> Array:
	var v := vp(px, rij)
	return [int(v.x), int(v.y), r]

static func _vs(id_: String, px: float, rij: float) -> Dictionary:
	var v := vp(px, rij)
	return {"id": id_, "x": int(v.x), "z": int(v.y), "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	var vloer := []
	for q in [[90, 300], [100, 284], [128, 288], [150, 280], [176, 296], [206, 300], [218, 312], [204, 340], [150, 350], [90, 350], [70, 340], [84, 316]]:
		var v := vp(q[0], q[1])
		vloer.append([int(v.x), int(v.y)])
	return {
		"naam": "De rommelzolder", "gebied": "dorp", "binnen": true, "geluid": "binnensneeuw", "avond": true,
		"vloer": vloer, "eigen_zit": ["gast"],
		"staan": {"speler": _st(134, 334, 0), "maatje": _st(98, 306, 0), "gast": _st(58, 142, 0), "gast2": _st(152, 292, 0)},
		"uitgangen": [{"id": "helling", "naar": "markt_kamer", "vlak": [0, 256, 62, 88], "loop": [int(vp(88, 316).x), int(vp(88, 316).y)], "richting": "links"}],
		"grapjes": [
			{"id": "raam", "ding": "duif", "vlak": [170, 90, 90, 72], "geluid": "tjilp", "zin": "Roekoe. Het tocht hier. Doe het dak dicht.",
				"doet": [{"beeld": "duif#1", "ms": 260}, {"beeld": "duif#0", "ms": 160}, {"beeld": "duif#1", "ms": 260}, {"beeld": "duif#2", "ms": 160}, {"beeld": "duif#3", "ms": 160}, {"beeld": "duif#2", "ms": 160}, {"beeld": "duif#3", "ms": 160}, {"beeld": "duif#0", "ms": 100}],
				"derde_zin": "Roekoe! Daar ging mijn veer. Naar buiten.",
				"derde": [{"beeld": "duif#2", "ms": 160}, {"geluid": "vleugels"}, {"beeld": "duif#4", "ms": 220}, {"beeld": "duif#5", "ms": 320}, {"beeld": "duif#6", "ms": 320}, {"beeld": "duif#7", "ms": 320}, {"beeld": "duif#8", "ms": 900}, {"beeld": "duif#0", "ms": 100}]},
			{"id": "paard", "ding": "paard", "geluid": "hoeven", "zin": "Hop! Vandaag ben ik een slee.",
				"doet": [{"beeld": "paard#1", "ms": 180}, {"beeld": "paard#0", "ms": 110}, {"beeld": "paard#2", "ms": 180}, {"geluid": "zoef"}, {"beeld": "paard#3", "ms": 260}, {"beeld": "paard#4", "ms": 700}, {"beeld": "paard#3", "ms": 220}, {"beeld": "paard#0", "ms": 100}]},
			{"id": "spin", "ding": "spin", "geluid": "touw", "zin": "Ik brei een want. Met acht duimen.",
				"doet": [{"beeld": "spin#1", "ms": 260}, {"beeld": "spin#3", "ms": 260}, {"beeld": "spin#1", "ms": 260}, {"beeld": "spin#3", "ms": 700}, {"beeld": "spin#0", "ms": 100}]},
			{"id": "kist", "ding": "kist", "geluid": "klop", "zin": "Help! Ik zit tot mijn slot in de sneeuw.",
				"doet": [{"schud": 2}, {"beeld": "kist#1", "ms": 800}, {"beeld": "kist#2", "ms": 160}, {"beeld": "kist#1", "ms": 700}, {"geluid": "bonk"}, {"beeld": "kist#0", "ms": 100}, {"deeltjes": "sneeuw"}],
				"derde_zin": "Boe! Ik ben maar een sok.",
				"derde": [{"schud": 3}, {"geluid": "boing"}, {"deeltjes": "sneeuw"}, {"beeld": "kist#3", "ms": 260}, {"beeld": "kist#4", "ms": 200}, {"beeld": "kist#5", "ms": 200}, {"beeld": "kist#4", "ms": 180}, {"beeld": "kist#5", "ms": 180}, {"beeld": "kist#3", "ms": 1200}, {"beeld": "kist#6", "ms": 200}, {"geluid": "bonk"}, {"beeld": "kist#0", "ms": 100}]},
			{"id": "spiegel", "ding": "spiegel", "geluid": "zucht", "zin": "Ik zie jou. Met een baard van sneeuw.",
				"doet": [{"beeld": "spiegel#1", "ms": 350}, {"beeld": "spiegel#2", "ms": 900}, {"beeld": "spiegel#3", "ms": 220}, {"beeld": "spiegel#2", "ms": 900}, {"beeld": "spiegel#1", "ms": 260}, {"beeld": "spiegel#0", "ms": 100}],
				"derde_zin": "Vang! O nee. Ik ben van glas.",
				"derde": [{"beeld": "spiegel#1", "ms": 260}, {"beeld": "spiegel#4", "ms": 500}, {"geluid": "zoef"}, {"beeld": "spiegel#5", "ms": 220}, {"geluid": "plof"}, {"beeld": "spiegel#6", "ms": 700}, {"beeld": "spiegel#7", "ms": 700}, {"beeld": "spiegel#0", "ms": 100}]},
			{"id": "woltrap", "ding": "woltrap", "geluid": "touw", "zin": "Ik ben een trap van wol. Ik rek.",
				"doet": [{"beeld": "woltrap#1", "ms": 260}, {"beeld": "woltrap#2", "ms": 400}, {"beeld": "woltrap#1", "ms": 200}, {"beeld": "woltrap#2", "ms": 400}, {"beeld": "woltrap#1", "ms": 160}, {"beeld": "woltrap#0", "ms": 100}],
				"derde_zin": "Boing! Nu ben ik weer kort.",
				"derde": [{"beeld": "woltrap#1", "ms": 200}, {"beeld": "woltrap#2", "ms": 260}, {"beeld": "woltrap#3", "ms": 700}, {"geluid": "boing"}, {"beeld": "woltrap#4", "ms": 160}, {"beeld": "woltrap#5", "ms": 160}, {"beeld": "woltrap#4", "ms": 160}, {"beeld": "woltrap#0", "ms": 100}]},
			{"id": "paspop", "ding": "paspop", "geluid": "zwiep", "zin": "Ik was een pop. Nu ben ik van sneeuw.",
				"doet": [{"beeld": "paspop#1", "ms": 180}, {"beeld": "paspop#0", "ms": 140}, {"beeld": "paspop#2", "ms": 180}, {"beeld": "paspop#0", "ms": 140}, {"beeld": "paspop#3", "ms": 800}, {"beeld": "paspop#0", "ms": 100}],
				"derde_zin": "Lekker koel. Ik had het zo warm.",
				"derde": [{"beeld": "paspop#4", "ms": 220}, {"beeld": "paspop#5", "ms": 220}, {"beeld": "paspop#4", "ms": 220}, {"beeld": "paspop#5", "ms": 220}, {"beeld": "paspop#4", "ms": 220}, {"beeld": "paspop#3", "ms": 700}, {"beeld": "paspop#0", "ms": 100}]},
			{"id": "helling", "ding": "helling", "vlak": [84, 128, 84, 54], "geluid": "zoef", "zin": "Glad! Hier bleef geen trede over.",
				"doet": [{"deeltjes": "sneeuw"}, {"schud": 1}, {"wacht": 300}]},
			{"id": "rode_draad", "ding": "rode_draad", "vlak": [92, 108, 74, 24], "geluid": "touw", "zin": "Kriebel! Er trekt iemand aan mij.",
				"doet": [{"schud": 2}, {"wacht": 400}, {"schud": 1}], "derde_zin": "Mee! Mee!", "derde": [{"schud": 2}, {"hop": 3}, {"schud": 2}]}],
		"verstop": [_vs("onder_paard", 88, 280), _vs("bij_spiegel", 62, 276), _vs("voor_kist", 184, 298), _vs("in_licht", 122, 278), _vs("bij_paspop", 214, 318), _vs("bij_tapijt", 186, 348)]}

func bouw() -> void:
	maat(270, 360, O)
	var na := Jaar.nu == "winter"
	# --- buiten
	lucht(["#A9B6C6", "#B7C2CF", "#C6CFD9", "#D5DBE2", "#E3E5E7"].map(func(k): return Color(k)) if not na else ["#8FB9DA", "#A9CDE6", "#C5DFEF", "#DFEDF5", "#F1F6FA"].map(func(k): return Color(k)), 170)
	_buiten(na)
	# --- het huis
	kamer("eigen/gevel", "eigen/vloer", {"zij": "eigen/kant"})
	gat("z", RAAM.x - R, RAAM.y - R, R * 2, R * 2, {"vorm": "rond", "lijst": Palet.WITHOUT[1], "dik": 3.0})
	na_grond(_dak)
	na_grond(_raamlijst)
	if na: na_grond(_nat)
	else: na_grond(_sneeuw)
	na_grond(_trapgat)
	na_grond(_sporen)
	zet("balk", 46, 1, {"y": 68, "d": -390, "p": {"as": "x", "lang": 60, "zaad": 3, "donker": 0.25}, "schaduw": false, "blok": false, "los": false})
	_vast("pegels", 70, 140, -300, {"los": false})
	_vast("vlieger", 82, 0, -380, {"los": false})
	# --- de baan en de draad
	_los("rode_draad", "rode_draad", 70, 140, 1, -300)
	beeldje("rode_draad_los", "rode_draad", {"los": true})
	_los("helling", "helling", 70, 140, 1, -290)
	beeldje("helling_spoor", "helling", {"spoor": true})
	_los("duif", "duif", 176, 172, 9, -40, {"lus": false})
	_los("woltrap", "woltrap", 234, 230, 6, -40, {"lus": false})
	_los("slee_raam", "sleerit", 70, 140, 1, 12, {"p": {"beeld": -1}, "als": "slee_leeg"})
	for i in 4: beeldje("slee_raam#%d" % i, "sleerit", {"beeld": i})
	# --- links voor: hier kom je boven
	_vast("paal", 13, 292, 0, {"blok": true})
	_los("zolderbrief", "zolderbrief", 23, 222, 1, 72)
	_los("lamp", "lamp", 24, 146, 1, 156)
	_vast("leuning", 70, 140, 176)
	# --- half in de sneeuw
	_los("spiegel", "spiegel", 58, 254, 8, 0, {"lus": false})
	_los("paard", "paard", 112, 252, 5, 0, {"lus": false})
	_los("kist", "kist", 192, 262, 7, 0, {"lus": false})
	_los("paspop", "paspop", 246, 325, 6, 0, {"lus": false, "blok": [int(vp(246, 325).x) - 8, int(vp(246, 325).y) - 8, int(vp(246, 325).x) + 8, int(vp(246, 325).y) + 8]})
	# --- wat hangt en beweegt
	_los("spin", "spin", 146, 0, 4, 100, {"ms": 300})
	for i in 4: _los("glim%d" % i, "glim", [100, 176, 40, 236][i], [30, 66, 108, 84][i], 6, [40, 20, -20, 40][i], {"ms": [230, 260, 310, 280][i], "p": {"nr": i}, "als": "glim%d" % (i + 1)})
	if na:                                                        # achteraan in de lijst: de nummers van de vaste dingen moeten in beide standen gelijk zijn
		_vast("waslijn", 70, 140, -200, {"los": false})
		_vast("dweil", 148, 186, 0, {"los": false})
		for q in [[102, 186, Palet.BLAUW], [178, 208, Palet.MINT], [44, 238, Palet.GEEL]]: _vast("emmer", q[0], q[1], 0, {"p": {"rij": q[2]}, "los": false})
	vooraan("dozen", 0, 0)
	if avond:
		var q := vp(214, 150)
		lichtje(q.x, q.y, 0, 74, Color("#BFD4F2"))
		q = vp(34, 164)
		lichtje(q.x, q.y, 0, 78)
	_gloeit("lamp")

## 's Avonds blijft dit ding branden: geef er een plaat bij die al avondkleurig is.
func _gloeit(wat: String) -> void:
	for d in dingen:
		if d.id == wat:
			platen[wat + "@avond"] = uitsnede(platen[d.plaat], pixel(d.x, d.z, d.y))
			d["avond"] = wat + "@avond"

## Een los ding op een pixel; d = diepte erbij.
func _los(id_: String, naam: String, px: float, rij: float, n: int, d := 0, o_ := {}) -> void:
	var v := voxel(px, rij)
	ding(id_, naam, v.x, v.y, n, {"d": d, "y": 0, "schaduw": false, "blok": false}.merged(o_, true))
	if n == 1 and not o_.get("lus", false): aliassen[o_.get("als", naam)] = [o_.get("als", naam) + "#0", Vector2i.ZERO]

func _vast(naam: String, px: float, rij: float, d := 0, o_ := {}) -> void:
	var v := voxel(px, rij)
	zet(naam, v.x, v.y, {"d": d, "y": 0, "schaduw": false, "blok": false}.merged(o_, true))

# ------------------------------------------------------------------ buiten

func _buiten(na: bool) -> void:
	verte("huizen/daken", 172, 52, {"zaad": 3, "nevel": 0.18, "nevelkleur": Color("#C9D3DE")})
	var klei := [Color("#D8C6AF"), Color("#CBB69F"), Color("#BBA48F")] if not na else [S[0], S[1], S[3]]
	for y in range(168, 226):                                      # het plein, van boven gezien
		for x in range(158, 270):
			var schuin := posmod(x / 2 + y, 6) == 0 or posmod(x / 2 - y, 6) == 0
			punt(x, y, klei[1] if schuin and not na else (klei[1] if Ruis.vlek(x, y * 2, 8.0, 4) > 0.62 else klei[0]))
			_laag[y * b + x] = VERTE
	for q in [[254, 178, 8, 2]]:                  # twee bomen: goud in de herfst, kaal met sneeuw erna
		for j in 6: for a in 2: punt(q[0] + a, q[1] + j, Palet.HOUT[4])
		for y in range(-q[2], q[2]): for x in range(-q[2], q[2] + 1):
			if Vector2(x, y).length() < q[2] - 0.6 + Ruis.punt(x, y, q[3]) and (not na or Ruis.punt(x, y, 3) < 0.45): punt(q[0] + x, q[1] - 5 + y, (Palet.HERFST[1] if x + Ruis.punt(x, y, 4) * 5.0 > y + 1 else Palet.HERFST[2]) if not na else S[0 if y < 0 else 2])
	# de put: een ring van steen met een dakje
	for y in range(-4, 5): for x in range(-9, 10): if Vector2(x / 9.0, y / 4.2).length() < 1.0: punt(226 + x, 184 + y, Palet.STEEN[2] if Vector2(x / 6.0, (y + 1) / 2.4).length() > 1.0 else Palet.STEEN[5])
	for y in 5: for x in range(-9, 10): if absf(x) <= 9.0 - y * 0.5 and (y > 1 or absi(x) > 6): punt(226 + x, 185 + y, Palet.STEEN[3 if posmod(x + y / 2 * 2, 5) else 4])
	for j in 11: for x in [-7, 7]: punt(226 + x, 174 + j, Palet.HOUT[4])
	for y in 7: for x in range(-3 - y, 4 + y): punt(226 + x, 168 + y, (Palet.ROOD[2] if (x + 20) % 3 else Palet.ROOD[3]) if not na or y > 3 else S[0])
	# de bank uit de huiskamer, heel klein
	for y in 5: for x in 13: punt(203 + x, 178 + y, (Palet.MINT[3] if y < 3 else Palet.MINT[4]) if not na else S[0 if y < 2 else 2])
	for y in 3: for x in 9: punt(205 + x, 182 + y, Palet.MINT[2])
	for y in 5: for x in [0, 1, 11, 12]: punt(203 + x, 181 + y, Palet.MINT[4])

# ------------------------------------------------------------------ de heuvel

func _sneeuw() -> void:
	for px in b:
		var u := (px - o.x) / 2.0
		var onder := h
		var w := float(h - o.y) + 2.0
		while w >= absf(u):
			var rij := floori(o.y + w - 2.0 * Heuvel.hoog(u, w))
			if rij < onder:
				for py in range(maxi(0, rij), onder):
					var i := py * b + px
					_kl[i] = Art.rgb(_sneeuwkleur(u, w, px, py))
					_laag[i] = GROND
				onder = maxi(0, rij)
			w -= 0.5

func _sneeuwkleur(u: float, w: float, px: int, py: int) -> Color:
	var hh := Heuvel.hoog(u, w)
	var hu := (Heuvel.hoog(u + 1.0, w) - Heuvel.hoog(u - 1.0, w)) / 2.0
	var hw := (Heuvel.hoog(u, w + 1.0) - Heuvel.hoog(u, w - 1.0)) / 2.0
	var n := Vector3(-(hu + hw), 1.0, hu - hw).normalized()
	var licht := n.dot(Vector3(0.35, 0.7, -0.6).normalized())
	var t := (0.98 - licht) * 5.2 + 0.9
	var d := w - Heuvel.midden(u)
	var baan := absf(d) < HALF
	if baan:                                                       # glad: lange strepen mee met de baan
		var s := Ruis.vlek(u * 0.16, w * 1.1 + 40.0, 2.4, 11)
		t += (-0.9 if s > 0.72 else (0.7 if s < 0.26 else 0.0))
	else: t += (Ruis.wolk(px, py * 1.6, 19.0, 5) - 0.5) * 1.5
	# het licht door het raam strijkt over de baan
	var a := w - RAAM.x
	var y := hh + 0.30 * maxf(0.0, w - u)
	var q := Vector2(a, (y - RAAM.y) * 0.9).length()
	var in_licht := q < R - 1.0
	if in_licht: t -= 2.2
	elif q < R + 1.5: t -= 1.0
	var cel := voxel(px, py)
	if _in(int(cel.x), int(cel.y)) and _sch[_i(int(cel.x), int(cel.y))] == 1: t += 1.4
	t += (((px + py) % 2) - 0.5) * 0.16
	var k: Color = S[clampi(roundi(t), 0, 5)]
	if in_licht and t < 0.5: k = Color("#FFF9E9")
	return k

## Het trapgat: een kijklijn gaat schuin omlaag tot een trede, een wand of de rand. Met de rode loper van beneden.
func _trapgat() -> void:
	var na := Jaar.nu == "winter"
	for py in range(o.y, h):
		for px in range(0, 90):
			var v := voxel(px, py)
			if v.x < GAT[0] or v.x >= GAT[1] or v.y < GAT[2]: continue
			var k := 0.0
			var c := S[4]
			while k < 60.0:
				k += 0.5
				var x := v.x - k
				var z := v.y - k
				if x < GAT[0]:                                        # de linker wand kijkt naar het licht
					c = (S[1] if k < 5.0 else (S[2] if k < 9.0 + Ruis.punt(int(z), 1, 4) * 3.0 else S[3])) if not na or k < 0.0 else Tex.WAND[1]
					if na: c = Tex.WAND[1] if posmod(int(k), 6) else Tex.WAND[3]
					break
				if z < GAT[2]:
					c = (S[3] if k < 6.0 else S[4]) if not na else Tex.WAND[2]
					if na and posmod(int(k), 6) == 0: c = Tex.WAND[3]
					break
				var trede := floori((z - GAT[2]) / 6.0) + 1
				if k >= trede * 4.0:
					var a := x - GAT[0]
					c = Palet.HOUT[2]
					if a > 3.0 and a < 13.0: c = Palet.ROOD[2] if a > 4.0 and a < 12.0 else Palet.GEEL[2]
					var neus := fposmod(z - GAT[2], 6.0)
					if neus > 5.0: c = c.lerp(Color.WHITE, 0.35)
					elif k > trede * 4.0 + 0.6: c = c.lerp(Palet.HOUT[6], 0.35)
					elif not na and Ruis.vlek(x * 1.4, z, 4.0, 6) > 0.76: c = S[1]
					if trede < 4: c = c.lerp(Palet.GROT[4], trede * 0.09)
					else: c = c.lerp(Palet.GEEL[2], minf(0.45, (trede - 3) * 0.15))
					break
			punt(px, py, c)
			_laag[py * b + px] = GROND

## Pootafdrukken van de trap naar de kist, en een paar kleintjes ernaast.
func _sporen() -> void:
	var na := Jaar.nu == "winter"
	for q in [[78, 326, 0], [90, 316, 1], [97, 325, 0], [108, 313, 1], [116, 321, 0], [128, 308, 1], [136, 315, 0], [146, 303, 1], [156, 309, 0], [166, 299, 1], [186, 310, 0], [199, 306, 1], [203, 316, 0], [214, 326, 1]]:
		for l: Array in [[-1, 0], [0, 0], [1, 0], [-1, 1], [0, 1], [1, 1], [2, 1], [-2, 1], [-3, -1], [-1, -2], [1, -2], [3, -1]]:
			if na: punt(q[0] + l[0], q[1] + l[1], Tex.NAT[4], 0.5)
			else: punt(q[0] + l[0], q[1] + l[1], S[4] if l[1] < 1 else S[3])
		if not na: for x in range(-1, 3): punt(q[0] + x, q[1] + 2, S[0])

## Na het rijm: natte plekken en plassen waar het raam in glimt.
func _nat() -> void:
	var plas := [[128, 236, 34, 10, 1], [74, 214, 22, 8, 2], [196, 236, 26, 9, 3], [150, 326, 40, 11, 4], [232, 292, 24, 9, 5], [110, 288, 20, 6, 6], [96, 346, 26, 8, 7]]
	for y in range(o.y, h):
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND: continue
			var best := -9.0
			for q in plas: best = maxf(best, 1.0 - Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length() + (Ruis.vlek(x, y * 2, 11.0, q[4]) - 0.5) * 0.55)
			if best > 0.0:
				# het raam en de balken staan op hun kop in de plas
				var licht := Vector2((x - 190) / 62.0, (y - 262) / 60.0).length() < 1.0
				var k: Color = Palet.WATER[2] if not licht else Palet.WATER[0]
				if best < 0.07: k = S[0] if (x + y) % 3 else Palet.WATER[1]
				elif Ruis.vlek(x * 0.4, y * 2.0, 4.0, 8) > 0.66: k = Palet.WATER[1] if not licht else S[0]
				punt(x, y, k, 0.72)
			elif best > -0.16: punt(x, y, Tex.NAT[4], 0.42)
			elif Ruis.vlek(x * 0.5, y, 9.0, 12) > 0.74: punt(x, y, S[1], 0.16)
	# tot hier stond de sneeuw: een natte rand op de planken van de gevel
	for x in range(o.x, b):
		var u := (x - o.x) / 2.0
		var top := Heuvel.pixel(u, u).y
		for y in range(maxi(0, int(top)), h):
			if _laag[y * b + x] != MUUR: continue
			if Vector2(u - RAAM.x, (u - (y - o.y)) / 2.0 - RAAM.y).length() < R + 5.6: continue
			punt(x, y, Tex.WAND[4], 0.45 if y > top + 3 + Ruis.vlek(x, 0, 6.0, 2) * 5.0 else 0.2)

# ------------------------------------------------------------------ het dak

func _dak() -> void:
	for py in h:
		for px in b:
			var i := py * b + px
			if _laag[i] == GROND: continue
			var u := (px - o.x) / 2.0
			var uv := (u + py - o.y) / 2.0
			var xo := -(HK + uv) / (T - 1.0)
			var xi := -(HK - SPAR + uv) / (T - 1.0)
			var zo := xo - u
			var zi := xi - u
			var c := Color(0, 0, 0, 0)
			var x := xi
			var z := zi
			var nr := floori(zi / SPAR_OM)
			var in_spar := zi - nr * SPAR_OM
			var hout: Array = Tex.WAND
			if xi > 0.0 and zi >= 0.0 and in_spar < 6.0 and xi - uv > HK - 1.0:
				c = hout[0].lerp(hout[1], 0.2 + 0.4 * Ruis.punt(nr, int(xi) >> 4, 4))
				if in_spar < 1.0: c = c.lerp(Palet.HOUT[1], 0.3)
			else:
				var ze := nr * SPAR_OM + 6.0
				var xe := ze + u
				if ze >= maxf(0.0, zo) and ze <= zi and xe > 0.0 and xe - uv > HK - 1.0:
					c = hout[4]
					x = xe
				elif xo >= 0.0 and zo >= 0.0:
					x = xo
					z = zo
					var s := x * sqrt(1.0 + T * T)
					var pl := floori(s / 12.0)
					c = hout[2].lerp(hout[3], 0.15 + 0.6 * Ruis.punt(pl, floori((z + pl * 17) / 34.0), 3))
					if s - pl * 12.0 < 1.5: c = hout[4]
			if c.a <= 0.0: continue
			_laag[i] = MUUR
			_kl[i] = Art.rgb(c)

func _raamlijst() -> void:
	for px in range(o.x, b):
		for py in h:
			var i := py * b + px
			if _laag[i] != MUUR and _laag[i] != VERTE and _laag[i] != LUCHT: continue
			var a := (px - o.x) / 2.0
			var q := Vector2(a, (a - (py - o.y)) / 2.0) - RAAM
			var d := q.length()
			if d < R or d > R + 5.6: continue
			var hoek := fposmod(q.angle() + 0.2, TAU / 12.0) * d
			var c: Color = Palet.WITHOUT[1]
			if d > R + 4.8: c = Tex.WAND[4]
			elif hoek < 0.9: c = Palet.WITHOUT[4]
			elif d > R + 3.8: c = Palet.WITHOUT[0] if q.y > 0.0 else Palet.WITHOUT[3]
			elif d < R + 1.0: c = Palet.WITHOUT[3]
			elif q.y < -6.0: c = Palet.WITHOUT[2]
			_kl[i] = Art.rgb(c)
			_laag[i] = MUUR
