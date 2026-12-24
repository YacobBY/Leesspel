# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De halte van de zon (aflevering 4): de rand van de wereld in het eerste licht. Een tong van sneeuw steekt uit in de lucht; daarachter is niets,
## alleen goud, roze en wolken. Er staat een bank, zoals bij een bus, maar hier wachtte de zon: rondom is de sneeuw gesmolten en staan gele bloemen.
## Van ver naar dichtbij: lucht, wolkenzee, de klif, de rand, de bank met bord en lantaarn, het pad met de wegwijzer, sneeuwpollen vooraan.
## Alles hieronder is in pixels van het beeld, omgerekend met v().
const O := Vector2i(135, 96)
const Tex := preload("res://plekken/zonhalte/texturen.gd")
const BANK := [100, 218]            ## het midden van de bank
const ZIT := 10                     ## hoogte van de zitting, in voxels
const KIM := 150                    ## rij waar de wolkenzee begint
const GLOED := Vector2(204, 152)    ## hier komt het licht vandaan
## De rand van het land, met de klok mee vanaf linksachter.
const RAND := [[-30, 178], [40, 172], [96, 167], [146, 169], [192, 176], [228, 187], [252, 202], [263, 219], [260, 238], [244, 256], [231, 274], [226, 294], [211, 314], [188, 330], [176, 348], [170, 392], [-30, 392]]

## Van pixel naar voxel op de vlakke grond.
static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func b_(naam: String, rij: Array) -> Array:
	return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var bk := v(BANK[0], BANK[1])
	return {
		"naam": "De halte van de zon", "gebied": "hoog", "geluid": "wind", "avond": false,
		"vloer": vv([[14, 254], [48, 250], [112, 256], [168, 226], [186, 242], [234, 242], [232, 254], [216, 274], [212, 294], [196, 312], [172, 328], [160, 350], [40, 350], [14, 332]]),
		"staan": {"speler": v(92, 294) + [0], "maatje": v(146, 308) + [3], "gast": v(190, 282) + [3],
			"bank": [bk[0] + 1, bk[1] + 12, 0, ZIT + 1, 14], "bank_maatje": [bk[0] + 1, bk[1] - 9, 0, ZIT + 1, 14]},
		"eigen_zit": ["bank", "bank_maatje"],
		"uitgangen": [{"id": "pad", "naar": "sterrenwacht", "vlak": [0, 240, 40, 56], "loop": v(22, 272), "richting": "links"}],
		"grapjes": [
			{"id": "bank", "ding": "bank", "geluid": "knars", "zin": "Ga maar zitten. Hij wachtte hier drie nachten geduldig.",
				"doet": b_("bank", [[1, 300], [2, 300], [1, 300], [2, 300], [0, 400]]),
				"derde_zin": "Warm hè? Ik koel maar niet af.",
				"derde": b_("bank", [[1, 260], [2, 260], [3, 300], [4, 300], [3, 300], [4, 900], [2, 260], [0, 100]])},
			{"id": "koffer", "ding": "koffer", "geluid": "kristal", "zin": "Hier stond zijn koffer, loodzwaar van al het licht.",
				"doet": b_("koffer", [[1, 260], [2, 700], [1, 300], [0, 200]]),
				"derde_zin": "Hij is mee. Er zat een dag in.",
				"derde": b_("koffer", [[1, 260], [2, 300], [3, 700], [4, 260], [5, 1800], [4, 200], [3, 300], [1, 260], [0, 100]])},
			{"id": "paal", "ding": "paal", "geluid": "knars", "zin": "Ik hoef niet aan. Hier woont het licht.",
				"doet": b_("paal", [[1, 160], [0, 160], [1, 160], [0, 600]]),
				"derde_zin": "Klik. Toch even. Dat staat zo leuk.",
				"derde": [{"geluid": "klik"}] + b_("paal", [[2, 180], [0, 140], [2, 2600], [0, 100]])},
			{"id": "rand", "ding": "rand", "vlak": [204, 256, 62, 84], "geluid": "windvlaag", "zin": "Verder is er niets. Dat is ook mooi.",
				"doet": b_("rand", [[1, 300], [2, 300], [1, 300], [0, 300]]),
				"derde_zin": "Hallo! Ik ben een wolk. Ik woon hier onder.",
				"derde": b_("rand", [[3, 200], [4, 200], [5, 900], [6, 160], [5, 1500], [4, 200], [3, 200], [0, 100]])},
			{"id": "bloemen", "ding": "bloemen", "geluid": "ritsel", "zin": "Wij groeiden in één nacht, want de zon zat zo dichtbij.",
				"doet": b_("bloemen", [[1, 200], [2, 200], [1, 200], [2, 200], [0, 400]]),
				"derde_zin": "Sst. Wij draaien mee. Daar gaat hij.",
				"derde": b_("bloemen", [[3, 460], [4, 460], [5, 460], [6, 1500], [0, 100]])},
			{"id": "vogel", "ding": "vogel", "geluid": "tjilp", "zin": "Tjiep. Ik ben de eerste. Ik zing alvast.",
				"doet": b_("vogel", [[4, 200], [5, 200]]) + [{"deeltjes": "noot"}] + b_("vogel", [[4, 200], [5, 200], [4, 260], [0, 300]]),
				"derde_zin": "Tjiep! Nu jij. Zing maar wat je leest.",
				"derde": b_("vogel", [[6, 160], [7, 160], [6, 160], [7, 160]]) + [{"deeltjes": "noot"}] + b_("vogel", [[4, 200], [5, 200], [4, 200], [5, 1100], [0, 100]])}],
		"verstop": [
			schuil("achter_bank", 142, 186, "bank"),
			schuil("bij_bord", 164, 204),
			schuil("bij_paal", 236, 242),
			schuil("bij_wijzer", 26, 238),
			schuil("tussen_bloemen", 124, 262),
			schuil("bij_rand", 204, 308)]}

# ------------------------------------------------------------------ hulpjes

## (px, py) is het voetpunt op het scherm als de grond daar vlak is.
func los(id_: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], beeld, op.merged({"als": id_}))
	# zachte modellen zijn een plaatje; hun schaduw en hun plek op de vloer komen uit de voxels ernaast (<naam>_vorm)
	if _tabel_eigen().has(naam + "_vorm"): _schaduw_en_blok(naam + "_vorm", q[0], q[1], op, op.get("p", {}))

func erbij(naam: String, model_: String, van: int, tot: int, p := {}) -> void:
	for k in range(van, tot + 1): beeldje("%s#%d" % [naam, k], model_, p.merged({"beeld": k}))

func rond(px: float, py: float, r: float) -> Gebied:
	var q := voxel(px, py)
	return ovaal(q.x, q.y, r, r)

func land() -> Gebied: return veelhoek(RAND.map(func(q): var w := voxel(q[0], q[1]); return [w.x, w.y])).ruw(1.6, 11.0, 6)

func bouw() -> void:
	maat(270, 360, O)
	_hemel()
	_wolkenzee()
	# --- het land: alles buiten de rand is lucht
	var l := land()
	_klif(l)
	grond("eigen/sneeuw", 150)
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if l.af(x, z) > 0.0: _mt[_i(x, z)] = -1
	verhoog(rond(-6, 206, 30), 20, 26)
	pad([v(-20, 262), v(16, 268), v(50, 268), v(88, 258)], 10, "eigen/pad", {"rafel": 0.45, "ruw": 2.2})
	vlak(rond(112, 234, 28.5).ruw(2.6, 9.0, 3), "eigen/kring", {"rand": "eigen/nat", "randbreed": 2.2, "rafel": 0.35})
	for q in [[198, 250, 3.4], [214, 257, 2.8], [230, 250, 3.0], [244, 239, 2.4]]:
		vlak(rond(q[0], q[1], q[2]), "eigen/kring", {"rand": "eigen/nat", "randbreed": 1.0, "rafel": 0.3})
	strooi(["narcis", "boterbloem", "krokus", "boterbloem", "spriet"], rond(112, 236, 24), 46, {"groep": 3})
	na_grond(_licht)
	# --- de halte
	los("bord", "haltebord", 176, 198, 1)
	dingen[-1]["id"] = "haltebord"
	los("bank", "bank", BANK[0], BANK[1], 5, {"lus": false})
	var bk := v(BANK[0], BANK[1])
	ding("brief", "brief", bk[0] + 1, bk[1] - 12, 4, {"y": ZIT + 1, "d": 14, "ms": 320, "blok": false, "schaduw": false})
	los("koffer", "koffer", 204, 231, 6, {"lus": false, "ver": true, "blok": false, "schaduw": false})
	los("paal", "paal", 243, 220, 3, {"lus": false})
	var pl := v(243, 220)
	ding("vogel", "vogel", pl[0], pl[1], 4, {"y": 53, "d": 2, "ms": 700, "blok": false, "schaduw": false})
	erbij("vogel", "vogel", 4, 7)
	los("bloemen", "bloemen", 154, 250, 3, {"ms": 420, "blok": false, "schaduw": false})
	erbij("bloemen", "bloemen", 3, 6)
	los("wijzer", "wijzer", 30, 218, 1)
	los("rand", "rand", 236, 340, 3, {"ms": 700, "blok": false, "schaduw": false, "d": -60})
	erbij("rand", "rand", 3, 6)
	los("stofjes", "stofjes", 118, 262, 8, {"ms": 360, "d": 40, "blok": false, "schaduw": false})
	for q in [[70, 62, 1], [196, 40, 2]]:
		var w := voxel(q[0], q[1])
		ding("wolkje%d" % q[2], "wolkje", w.x, w.y, 1, {"als": "wolkje%d" % q[2], "ver": true, "deint": 1, "ms": 1400, "p": {"zaad": q[2]}, "blok": false, "spiegel": false})
	# --- vooraan
	vooraan("pol", 10, 366, {"zaad": 1})
	vooraan("pol", 52, 372, {"zaad": 2})

# ------------------------------------------------------------------ lucht, wolken en klif

const HEMEL := [Color("#A6CFF0"), Color("#B6D8F3"), Color("#C9DFF3"), Color("#DEE1F0"), Color("#F2DDE6"), Color("#FCDCD6"), Color("#FFE0C0"), Color("#FFE6AE"), Color("#FFEFBE"), Color("#FFF8DC")]

## De lucht wordt een trap lichter in ringen om het punt waar het licht vandaan komt, met brede stralen.
func _hemel() -> void:
	lucht(HEMEL, KIM + 20)
	for y in KIM + 20:
		for x in b:
			var d := (Vector2(x, y) - GLOED) * Vector2(1.0, 1.2)
			var r := d.length()
			var t := float(y) / (KIM + 6) * (HEMEL.size() - 2)
			t += 4.2 * pow(maxf(0.0, 1.0 - r / 170.0), 1.8)
			t += 0.75 * maxf(0.0, sin(atan2(-d.y, d.x) * 14.0 + 0.4)) * smoothstep(26.0, 60.0, r) * (1.0 - smoothstep(90.0, 200.0, r))
			var i := clampi(floori(t + [0.0, 0.5, 0.75, 0.25][(x % 2) + 2 * (y % 2)] * 0.55 - 0.2), 0, HEMEL.size() - 1)
			if r < 24.0: i = HEMEL.size() - 1
			punt(x, y, HEMEL[i])

## Een zee van wolken tot onder in beeld: verre rijen klein en goud, dichtbij groot en roze.
func _wolkenzee() -> void:
	# [rij, straal, rand, vlak, schaduw]
	var rijen := [
		[KIM + 3, 5.0, "#FFF8DC", "#FFEBC0", "#FCDDB6"], [KIM + 12, 8.0, "#FFF6DA", "#FFE4C4", "#F9D3BC"], [KIM + 25, 11.0, "#FFF4DC", "#FDDCCB", "#F4CBC8"],
		[KIM + 44, 15.0, "#FFF2E0", "#F9D8D6", "#EBC6D3"], [KIM + 72, 19.0, "#FFF1E6", "#F3D6E0", "#DFC3DC"], [KIM + 110, 23.0, "#FFEFEA", "#EBD3E6", "#D3BEDF"],
		[KIM + 152, 26.0, "#FBEDF0", "#DFCDE8", "#C6B8DE"], [KIM + 196, 28.0, "#F2E8F4", "#D3C8E9", "#BBB3DC"]]
	for r in rijen.size():
		var maat_: float = rijen[r][1]
		var stap := maat_ * 1.55
		var bol: Array = []
		for c in range(-1, ceili(b / stap) + 2):
			var h_ := Ruis.heel(c, r * 7, 11)
			var s := maat_ * (0.72 + (h_ % 7) * 0.075)
			var mx := (c + (h_ >> 4) % 10 * 0.05) * stap
			for q: Vector2 in [Vector2(mx, s), Vector2(mx + s * 0.95, s * 0.6), Vector2(mx - s * 0.85, s * 0.45)]: bol.append(q)
		var voet: float = rijen[r][0]
		var kl := [Color(rijen[r][2]), Color(rijen[r][3]), Color(rijen[r][4])]
		for x in b:
			var top := voet + 2.0
			var licht := 0.0
			for q: Vector2 in bol:
				var dx := (x - q.x) / q.y
				if absf(dx) >= 1.0: continue
				var t := voet - q.y * 0.8 * sqrt(1.0 - dx * dx)
				if t < top:
					top = t
					licht = 1.6 + maat_ * 0.06 + dx * (1.6 if q.x < GLOED.x else -1.6)
			for y in range(maxi(0, roundi(top)), h):
				var k: Color = kl[0] if y - top < licht else (kl[1] if y - top < maat_ * 0.62 + (x + y) % 2 * 1.5 else kl[2])
				punt(x, y, k)
				_laag[y * b + x] = VERTE

const KLIF := [Color("#F4C9A0"), Color("#E5AF8C"), Color("#D29A84"), Color("#BC8582"), Color("#A67788")]

## Onder de rand: aarde en rots, in banen, die naar onder toe in de wolken verdwijnt.
func _klif(l: Gebied) -> void:
	for x in range(150, b):
		var y0 := -1
		for y in range(170, h):
			var q := voxel(x, y)
			if l.af(q.x, q.y) <= 0.0: y0 = y
		if y0 < 0 or y0 > h - 2: continue
		var lang := 74.0 + 14.0 * Ruis.vlek(x, 3.0, 13.0, 4) - maxf(0.0, x - 236.0) * 1.7
		# rechts kijkt de klif naar het licht; bij elke bocht een vlak
		var vlak_ := floori((x + 6.0 * Ruis.vlek(x, 9.0, 10.0, 2)) / 11.0)
		for r in range(0, int(lang)):
			var y := y0 + 1 + r
			if y >= h: break
			var baan := r + 5.0 * Ruis.vlek(x, 1.0, 16.0, 7) + x * 0.12
			var i := 0 if fposmod(baan, 17.0) < 8.0 else 1
			if r > 30: i += 1
			i += [0, 1, 0, 1, 1][posmod(vlak_, 5)]
			if fposmod(baan, 17.0) < 1.2: i += 1
			if Ruis.vlek(x * 1.4, r * 0.9, 5.0, 8) > 0.74: i -= 1
			var k: Color = KLIF[clampi(i, 0, 4)]
			var weg := clampf((r - lang * 0.45) / (lang * 0.55), 0.0, 1.0)
			if weg > 0.0 and weg * 1.05 > 0.25 + 0.75 * Ruis.wolk(x, r * 2.0, 12.0, 5) + ((x + y) % 2) * 0.10: continue
			punt(x, y, k, 1.0 - 0.45 * weg)
		# de sneeuw hangt in tongen over de rand
		var tong := 4 + int(7.0 * Ruis.vlek(x, 2.0, 7.0, 12)) + int(2.0 * sin(x * 0.7))
		for r in tong:
			if y0 + 1 + r < h: punt(x, y0 + 1 + r, Tex.S[0] if r < 2 else (Tex.S[2] if r < tong - 1 else Tex.S[4]))

## Het eerste licht strijkt over de sneeuw: naar rechtsachter goud, naar linksvoor een zweem lila; en de rand licht op.
func _licht() -> void:
	var l := land()
	for y in range(160, h):
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND: continue
			var d := Vector2(x, y).distance_to(GLOED + Vector2(0, 30))
			var t := clampf(1.0 - d / 150.0, 0.0, 1.0)
			if t > 0.0: punt(x, y, Color("#FFE3A6"), 0.34 * floorf(t * 5.0 + (x + y) % 2 * 0.5) / 5.0)
			var w := voxel(x, y)
			var a := l.af(w.x, w.y)
			if a > -1.6 and a < 2.0: punt(x, y, Color("#FFF7D6"), 0.8)
