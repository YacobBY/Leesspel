# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein beeld van aflevering 6 in de atlas `gemeen`:
##   dracht/kap#0..1  dracht/kap_licht#0..1    de lampenkap over Stoer (hij ademt), met zijn helm erop; kap_licht met jouw lantaarn eronder
##   dracht/<hoed>  dracht/<hoed>@achter       de vijf hoeden over zijn helm: hoed_punt oren_mol hoed_hoog hoed_kijker hoed_imker; @achter = op de rug gezien
##   dracht/lint  dracht/lint@achter           jouw lint om zijn helm
##   (alles ten opzichte van het punt `kop` van `mol`, richting 0; voor 2 en 3 spiegelen. Bron: kern/mol_dracht.gd)
##   groetstenen  lade  postbrief              tas/<id> van 32 x 32 (hieronder als functie met die naam) en zoals het in de wereld ligt (<id>_v)
##   bewijs/<spoor>                            de zeven sporen in het boekje, 40 x 32: krasje deeg tel bonk tast poten tikje (ook als bewijs/<spoor>_, zo zoekt het boekje)
##   bewijs/bezemsteen                         de steen op het hoogste plankje, groot, voor in de ballon: er staat bezem op; 72 x 44
##   staart/hart                               het hart aan de vliegerstaart, 21 x 18, op hetzelfde punt als strik/0..5
##   (geen plaat) letterstuk(), bordstuk()     de vijf letters die van een bord verdwenen, elk nog in het hout van dat bord: op het plankje in het hol, op de bladzij Letters en in de la
##   deeltje/woord#0..2                        kleine lichte strookjes, voor de zwerm en het late woord; woord_vliegt#0..1 = een strookje met vleugeltjes
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Teken := preload("res://kern/teken.gd")
const Helm := preload("res://kern/mol_helm.gd")
const VONDSTEN := ["groetstenen", "lade", "postbrief"]
const SPOREN := ["krasje", "deeg", "tel", "bonk", "tast", "poten", "tikje"]
const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const KOPER := [Color("#FFE0BC"), Color("#F6C096"), Color("#E3A078"), Color("#C67F60"), Color("#A06352")]
const JUTE := [Color("#F0DDB4"), Color("#E2C795"), Color("#D0AF7C"), Color("#B69163"), Color("#94724F")]
const DEEG := [Color("#FFF6E2"), Color("#FBE8C8"), Color("#F2D6AC"), Color("#DDB98A"), Color("#C09A6E")]
const POOT := [Color("#FFD9DC"), Color("#F9BFC6"), Color("#F2A5AF"), Color("#D98694"), Color("#B8697C")]
const KRAS := Color("#5C5570")

const KAP := [Color("#FFF6DC"), Color("#F9E4B0"), Color("#EFCB86"), Color("#D6A868"), Color("#AC7E50")]
const KAP_RAND := [Color("#CFE0B4"), Color("#A9C690"), Color("#86AA76"), Color("#648A62"), Color("#4B6B52")]

static func dracht() -> Dictionary:
	var D = load("res://kern/mol_dracht.gd")
	var uit := {}
	for s in ["kap", "kap_licht"]:
		for k in 2: uit["dracht/%s#%d" % [s, k]] = D.plaat_van(s, 0, k)
	for s: String in D.HOEDEN.keys() + ["lint"]:
		if D.HOEDEN.has(s) and not D.Kleren.STUKKEN.has(D.HOEDEN[s][0]): print("MELDING LET OP: %s bestaat nog niet in kleren/lijst.gd" % s); continue
		uit["dracht/" + s] = D.plaat_van(s, 0)
		uit["dracht/%s@achter" % s] = D.plaat_van(s, 1)
	return uit

static func alle() -> Dictionary:
	var uit := {"staart/hart": Art.Plaat.new(hart(), -10, -8), "bewijs/bezemsteen": Art.Plaat.new(bezemsteen(), -36, -22)}
	var ik = load("res://tas/afl6.gd")
	for s in SPOREN:
		var t := Penseel.new(40, 32)
		ik.call("spoor_" + s, t)
		uit["bewijs/" + s] = Art.Plaat.new(t.klaar(), -20, -16)
	var str_ := {"w": Color("#FFFDF6"), "l": Color("#F3E6CF"), "k": Color("#8E839B"), "v": Color("#FFFFFF"), "V": Color("#B9D6EC"), "r": Color("#B7A48E")}
	var rijen := [["rrrrrrrrrrr", "rwwwwwwwwwr", "rwkkwkkkwlr", "rlllllllllr", "rrrrrrrrrrr"], ["..rrrrrr", "rrwwwwlr", "rwwkkllr", "rwkwllrr", "rrrrrr.."], ["rrrrrrr", "rwwwwwr", "rwkkwlr", "rrrrrrr"]]
	for i in 3: uit["deeltje/woord#%d" % i] = Teken.vel(rijen[i], str_, -(rijen[i][0].length() / 2), -(rijen[i].size() / 2))
	uit["woord_vliegt#0"] = Teken.vel([".VV.......VV.", ".VvV.....VvV.", "..VvrrrrrvV..", "..rwwwwwwwr..", "..rwkkwkkwr..", "..rllllllrr..", "...rrrrrr...."], str_, -6, -4)
	uit["woord_vliegt#1"] = Teken.vel([".............", ".............", "..rrrrrrrrr..", "..rwwwwwwwr..", "VVrwkkwkkwrVV", "VvvrlllllrvvV", ".VVVrrrrrVVV."], str_, -6, -4)
	uit.merge(dracht())
	return uit

# ------------------------------------------------------------------ de vijf letters van zijn naam

## Zo herken je ze: r van het bord van Oma Dons (lichtblauw met een parelrandje), t van dat van Dot (een gebreid randje), o van dat van Roest (wrakhout met touw),
## e van dat van Knol (een krijtbord met roet), S van het stoeltje (warm hout, de letter blauw).
const LEI := [Color("#8A9AA0"), Color("#6E8088"), Color("#5A6B75"), Color("#495863"), Color("#3B4752")]
const WRAK := [Color("#DAD3C4"), Color("#C2B9AB"), Color("#A79D93"), Color("#8A8080"), Color("#6D6569")]
const BORDJE := {"r": [Palet.BLAUW, 1, "#44658F"], "t": [Palet.ZAND, 0, "#985572"], "o": [WRAK, 1, "#4A4450"], "e": [LEI, 2, "#FFFDF6"], "S": [Palet.HOUT, 1, "#44658F"]}

## Het bordje zelf, van (x0, y0) tot (x1, y1), met de rand die erbij hoort; `licht` maakt het vlak binnen de rand licht, voor een letter in inkt.
static func bordstuk(t: Penseel, l: String, x0: float, y0: float, x1: float, y1: float, licht := false) -> void:
	var b: Array = BORDJE[l]
	var rij: Array = b[0]
	var groot := x1 - x0 > 20.0
	var r := 3.4 if groot else 1.6
	if groot: t.bk(x0, y0 + 3, x1, y1 + 3, rij, {"rond": r, "toon": mini(4, b[1] + 3)})
	t.bk(x0, y0, x1, y1, rij, {"rond": r, "toon": b[1]})
	match l:
		"o": t.verf(Rect2i(int(x0), int(y0), int(x1 - x0) + 1, int(y1 - y0) + 1), func(x: int, y: int, k: Color): return WRAK[2] if k == WRAK[1] and (y - int(y0)) % (7 if groot else 5) == (5 if groot else 3) else k)
		"S": t.verf(Rect2i(int(x0), int(y0), int(x1 - x0) + 1, int(y1 - y0) + 1), func(x: int, y: int, k: Color): return Palet.HOUT[2] if k == Palet.HOUT[1] and (x * 3 + y * 7 + y / 3) % 11 < 2 else k)
		"e": for q in [[0.22, 0.25, 0.14], [0.8, 0.8, 0.16], [0.74, 0.2, 0.1]]: t.ov(lerpf(x0, x1, q[0]), lerpf(y0, y1, q[1]), (x1 - x0) * q[2], (y1 - y0) * q[2] * 0.7, [LEI[1]], {"lijn": false, "op": true})
	if licht: t.bk(x0 + 4.4, y0 + 4.4, x1 - 4.4, y1 - 4.4, [PAPIER[1]], {"rond": 2.4, "lijn": false})
	# de rand: om de zoveel een parel, een steek, een slag touw; het krijtbord heeft een lijst van hout
	var d := 2.4 if groot else 1.0
	var om := func(stap: float, f: Callable) -> void:
		var nx := roundi((x1 - x0 - 2 * d) / stap)
		var ny := roundi((y1 - y0 - 2 * d) / stap)
		for i in nx + 1: for y in [y0 + d, y1 - d]: f.call(lerpf(x0 + d, x1 - d, float(i) / nx), y, i, true)
		for i in range(1, ny): for x in [x0 + d, x1 - d]: f.call(x, lerpf(y0 + d, y1 - d, float(i) / ny), i, false)
	match l:
		"r": om.call(4.0 if groot else 2.5, func(x: float, y: float, _i: int, _h: bool) -> void:
			if groot: t.ov(x, y, 1.5, 1.5, [Color.WHITE, Color("#FFFDF6"), Color("#D9CFE0"), Color("#B9AEC8")], {"toon": 1, "op": true})
			else: t.stip([[int(x), int(y)]], Color.WHITE))
		"t": om.call(2.9 if groot else 2.0, func(x: float, y: float, i: int, h: bool) -> void:
			var k: Color = Palet.ROZE[2] if i % 2 else Palet.ROOD[1]
			if groot: t.st([[x - 0.9, y - 1.3], [x + 0.6, y + 1.1]] if h else [[x - 1.3, y - 0.9], [x + 1.1, y + 0.6]], 1.7, [k], {"lijn": false, "op": true})
			else: t.stip([[int(x), int(y)]], k))
		"o": if groot:
			for q in [[x0 + 3.4, y0 + 3.4], [x1 - 3.4, y1 - 3.4]]:
				t.ov(q[0], q[1], 2.0, 2.0, Palet.HOUT, {"toon": 5})
			t.slinger([[x0 + 3.4, y0 + 3.0], [x0 + 1.0, y0 + 8], [x0 + 2.6, y0 + 13]], 2.0, Palet.ZAND, {"toon": 2})
			t.slinger([[x1 - 3.4, y1 - 3.0], [x1 - 1.4, y1 - 8], [x1 - 3.0, y1 - 12]], 2.0, Palet.ZAND, {"toon": 2})
		else: t.stip([[int(x0) + 1, int(y0) + 1], [int(x0) + 1, int(y0) + 2], [int(x0) + 2, int(y0) + 1]], Palet.ZAND[1])
		"e": if groot: for q in [[[x0 + 1.4, y0 + 1.4], [x1 - 1.4, y0 + 1.4]], [[x0 + 1.4, y1 - 1.4], [x1 - 1.4, y1 - 1.4]], [[x0 + 1.4, y0 + 1.4], [x0 + 1.4, y1 - 1.4]], [[x1 - 1.4, y0 + 1.4], [x1 - 1.4, y1 - 1.4]]]: t.st(q, 2.6, [Palet.HOUT[3]], {"lijn": false, "op": true})
		"S": if groot: for q in [[x0 + 3.4, y0 + 3.4], [x1 - 3.4, y0 + 3.4], [x0 + 3.4, y1 - 3.4], [x1 - 3.4, y1 - 3.4]]: t.ov(q[0], q[1], 1.1, 1.1, [Palet.HOUT[5]], {"lijn": false, "op": true})

const KLEINE_LETTER := {"S": [".kkkk", "kk...", ".kkk.", "...kk", "kkkk."], "t": [".kk..", "kkkk.", ".kk..", ".kk..", "..kk."], "o": [".kkk.", "kk.kk", "kk.kk", "kk.kk", ".kkk."], "e": [".kkk.", "kk.kk", "kkkkk", "kk...", ".kkk."], "r": ["kk.kk", "kkk..", "kk...", "kk...", "kk..."]}
## Klein, voor op het plankje in het hol: 13 x 15 met de omlijning erbij.
static func letterstuk(l: String) -> Image:
	var t := Penseel.new(13, 15)
	bordstuk(t, l, 1, 1, 12, 14)
	t.zet(4, 5, KLEINE_LETTER[l], {"k": Color(BORDJE[l][2])})
	return t.klaar()

# ------------------------------------------------------------------ voorwerpen

## Drie platte stenen op elkaar; op elke steen staat iets gekrast.
static func groetstenen(t: Penseel) -> void:
	var r: Array = Palet.STEEN
	for q in [[16.0, 24.4, 13.6, 5.6], [15.0, 16.6, 11.6, 5.2], [16.4, 8.6, 12.0, 6.0]]:
		t.ov(q[0], q[1] + 1.8, q[2], q[3], r, {"toon": 4})
		t.ov(q[0], q[1] - 0.6, q[2], q[3], r, {"toon": 2})
		t.ov(q[0], q[1] - 1.4, q[2] - 2.0, q[3] - 1.9, [r[0] if q[1] < 10 else r[1]], {"lijn": false})
	# de letters: groot op de bovenste, een randje op de andere
	t.zet(8, 5, ["xxx.............", "x..x..xx..xx....", "x..x.x.x.x.x....", "x..x.x.x..xx....", "xxx...xx...x..x.", "..........xx..x."], {"x": KRAS})
	for q in [[7, 19], [9, 19], [10, 19], [13, 20], [15, 20], [16, 20], [19, 20], [21, 19], [22, 19]]: t.stip([[q[0], q[1]]], r[5])
	for q in [[6, 27], [8, 28], [9, 28], [12, 28], [14, 28], [15, 28], [18, 28], [20, 28], [22, 28], [24, 27]]: t.stip([[q[0], q[1]]], r[5])
	t.ov(27.4, 21.0, 1.8, 1.2, Palet.MOS, {"op": true, "lijn": false, "toon": 1})

## Een ondiepe houten la met een koperen knopje, vol stenen: ronde en hoekige.
static func lade(t: Penseel) -> void:
	var h: Array = Palet.HOUT
	t.vh([[5, 9], [27, 9], [30.4, 19], [1.6, 19]], h, {"toon": 4})
	t.vh([[6.4, 10.4], [25.6, 10.4], [28, 18.6], [4, 18.6]], [h[5]], {"lijn": false})
	var st: Array = Palet.STEEN
	for q in [[11.0, 9.6, 0], [20.8, 9.4, 1], [7.6, 14.6, 1], [16.2, 14.4, 0], [24.6, 14.8, 0]]:
		if q[2] == 0: t.ov(q[0], q[1], 4.6, 4.0, st, {"bol": true, "toon": 1})
		else: t.bk(q[0] - 4.2, q[1] - 3.6, q[0] + 4.2, q[1] + 3.6, st, {"rond": 1, "toon": 2})
		t.stip([[int(q[0]) - 2, int(q[1]) - 1], [int(q[0]) - 1, int(q[1]) - 1], [int(q[0]) + 1, int(q[1]) - 1]], st[5])
	t.bk(1.4, 18, 30.6, 28.4, h, {"rond": 1, "toon": 2})
	t.bk(3.6, 20.4, 28.4, 26.2, h, {"toon": 1, "rond": 1})
	for q in [[6, 22, 12, 22], [19, 24, 26, 24]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [h[2]], {"lijn": false})
	t.ov(16, 23.6, 3.1, 2.9, KOPER, {"bol": true})

## De brief van Stoer: dicht, een beetje scheef, met een rode zegel en een veeg aarde van zijn poot.
static func postbrief(t: Penseel) -> void:
	t.vh([[2, 9.4], [27.4, 5.0], [30.4, 22.4], [5, 27.4]], PAPIER, {"toon": 2})
	t.vh([[2.6, 9.8], [27, 5.4], [18.4, 17.6], [14.6, 18.4]], PAPIER, {"toon": 1})
	for q in [[[5, 26.6], [13.4, 17.6]], [[29.6, 21.8], [19.6, 16.6]]]: t.st(q, 1.0, [PAPIER[3]], {"lijn": false, "op": true})
	for q in [[24.0, 21.6, 2.0, 1.5], [21.6, 19.2, 0.8, 0.8], [23.6, 18.4, 0.8, 0.8], [25.8, 18.4, 0.8, 0.8], [27.4, 20.0, 0.7, 0.7]]: t.ov(q[0], q[1], q[2], q[3], [Palet.AARDE[1]], {"op": true, "lijn": false})
	t.ov(16.4, 16.8, 5.4, 5.0, Palet.ROOD, {"bol": true})
	t.zet(14, 15, ["x.x", "xxx", ".x."], {"x": Palet.ROOD[0]})
	t.stip([[7, 23], [8, 22], [9, 23], [10, 22], [11, 21], [12, 22]], KRAS)

static func groetstenen_v(_p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.STEEN
	for q in [[0, 0, 0, 7.4, 5.8], [-1, 3, 1, 6.4, 5.2], [0, 6, 0, 5.4, 4.6]]:
		var w: Array = []
		Vorm.ell(w, q[0], q[1] + 0.6, q[2], q[3], 2.0, q[4], r[3], {"e": 2.6, "ymin": q[1]})
		var top := 0
		for u in w: top = maxi(top, u["y"])
		for u in w: if u["y"] == top: u["k"] = r[1]
		if q[1] == 6: for l in [[-4, -2], [0, 1], [3, 3]]: Vorm.verf(w, l[0], l[1], top, top, 0, 0, r[5])
		v.append_array(w)
	return v

static func lade_v(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	Vorm.bx(v, -7, 0, -9, 15, 1, 19, h[4])
	Vorm.bx(v, -7, 1, -9, 15, 4, 1, h[2])
	Vorm.bx(v, -7, 1, 9, 15, 4, 1, h[2])
	Vorm.bx(v, -7, 1, -9, 1, 4, 19, h[2])
	Vorm.bx(v, 8, 0, -9, 1, 6, 19, h[1])
	var st: Array = Palet.STEEN
	for q in [[-4, -6, 0], [-3, 0, 1], [-4, 6, 0], [2, -5, 1], [3, 1, 0], [2, 6, 1]]:
		if q[2] == 0: Vorm.ell(v, q[0], 2.6, q[1], 2.9, 2.6, 2.9, st[1], {"ymin": 1})
		else: Vorm.bx(v, q[0] - 1, 1, q[1] - 2, 4, 3, 4, st[3])
		Vorm.verf(v, q[0], q[0] + 1, 3, 6, q[1], q[1], st[5])
	Vorm.ell(v, 10, 3, 0, 1.6, 1.6, 1.6, KOPER[3])
	return v

static func postbrief_v(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -6, 0, -8, 13, 1, 17, PAPIER[1])
	for i in 7:
		Vorm.verf(v, -6 + i, -6 + i, 0, 0, -8 + i, -8 + i, PAPIER[3])
		Vorm.verf(v, -6 + i, -6 + i, 0, 0, 8 - i, 8 - i, PAPIER[3])
	Vorm.cil(v, 0, 1, 0, 2.7, 1, Palet.ROOD[2])
	Vorm.verf(v, 0, 0, 1, 1, -1, 0, Palet.ROOD[0])
	Vorm.verf(v, 4, 4, 0, 0, 4, 5, Palet.AARDE[1])
	Vorm.verf(v, 3, 3, 0, 0, 3, 6, Palet.AARDE[1])
	return v

static func hart() -> Image:
	var t := Penseel.new(21, 18)
	t.vh([[10.4, 16.8], [3.4, 10.6], [1.6, 6.6], [2.6, 3.0], [5.6, 1.4], [8.6, 2.2], [10.4, 4.8], [12.4, 2.2], [15.4, 1.4], [18.4, 3.0], [19.4, 6.6], [17.6, 10.6]], Palet.ROOD, {"toon": 2})
	t.ov(14.8, 5.0, 2.2, 1.7, [Palet.ROOD[0]], {"op": true, "lijn": false, "hoek": 30})
	t.st([[8.4, 7.4], [12.6, 7.4]], 1.0, [Palet.ROOD[3]], {"op": true, "lijn": false})
	t.stip([[9, 9], [11, 9]], Palet.ROOD[3])
	return t.klaar()

## De steen die prikt: hoekig en puntig, met het woord bezem erin gekrast. Niemand leest het voor.
static func bezemsteen() -> Image:
	var letter := {"b": ["x...", "x...", "xxx.", "x..x", "x..x", "xxx."], "e": ["....", "....", ".xx.", "xxxx", "x...", ".xx."], "z": ["....", "....", "xxxx", "..x.", ".x..", "xxxx"], "m": [".....", ".....", "xxxx.", "x.x.x", "x.x.x", "x.x.x"]}
	var r: Array = Palet.STEEN
	var t := Penseel.new(72, 44)
	var p := [[3, 22], [9, 11], [15, 12], [20, 4], [27, 9], [38, 5], [45, 9], [53, 3], [58, 10], [66, 11], [69, 23], [63, 34], [54, 36], [41, 33], [28, 37], [16, 35], [8, 32]]
	t.vh(p.map(func(q): return [q[0], q[1] + 4]), r, {"toon": 4})
	t.vh(p, r, {"toon": 2})
	t.vh(p.map(func(q): return [36 + (q[0] - 36) * 0.90, 21 + (q[1] - 21) * 0.84]), [r[1]], {"lijn": false})
	t.st([[20, 6], [23, 11], [21, 14]], 1.0, [r[4]], {"lijn": false})
	t.st([[60, 31], [57, 28], [58, 25]], 1.0, [r[4]], {"lijn": false})
	var b := -1
	for c in "bezem": b += (letter[c][0] as String).length() + 1
	var x := 36 - b
	for c in "bezem":
		var rij: Array = letter[c]
		for j in rij.size():
			for i in (rij[j] as String).length():
				if rij[j][i] == "x": t.stip([[x + i * 2, 14 + j * 2], [x + i * 2 + 1, 14 + j * 2], [x + i * 2, 15 + j * 2], [x + i * 2 + 1, 15 + j * 2]], KRAS)
		x += (rij[0] as String).length() * 2 + 2
	return t.klaar()

# ------------------------------------------------------------------ de sporen in het boekje

static func _vel(t: Penseel, licht: Color, donker: Color) -> void:
	t.vh([[2, 2], [37.6, 1.4], [38.4, 29.6], [1.4, 30.4]], [licht.lightened(0.3), licht, licht, donker], {"toon": 2})

static func _kop(t: Penseel, x: float, y: float, r: float) -> void:                # zijn helm van opzij, klein
	t.ov(x, y, r, r * 0.95, Palet.BLAUW, {"bol": true, "toon": 2})
	t.gum(x, y + r * 0.95, 0.1)
	t.bk(x - r - 1.6, y + r * 0.42, x + r + 1.6, y + r * 0.42 + 2.6, Palet.BLAUW, {"rond": 1, "toon": 3})

static func spoor_krasje(t: Penseel) -> void:
	t.st([[9, 1], [9, 7]], 1.6, Palet.ZAND, {"toon": 3})
	t.st([[31, 1], [31, 7]], 1.6, Palet.ZAND, {"toon": 3})
	t.bk(2, 6, 38, 29, Palet.HOUT, {"rond": 2, "toon": 2})
	t.bk(4.6, 8.6, 35.4, 26.4, Palet.HOUT, {"rond": 1, "toon": 0, "lijn": false})
	t.zet(9, 12, [".xx..xx..........", ".xx..xx..xx...xx.", "xx.xx.xx.xxx.xxxx", "xx.xx.xx.xxxxxxxx", "..xxxx...xxxxxxxx", ".xxxxxx...xxxxxx.", ".xxxxxx....xxxx..", ".xx..xx.....xx..."], {"x": Palet.HOUT[5]})
	t.st([[8, 23.4], [18, 23.4]], 1.0, [Palet.HOUT[2]], {"lijn": false})
	t.st([[21, 23.4], [31, 23.4]], 1.0, [Palet.HOUT[2]], {"lijn": false})

static func spoor_deeg(t: Penseel) -> void:
	t.ov(20, 26, 18.4, 4.6, Palet.HOUT, {"toon": 2})
	for q in [[4, 24], [7, 26], [10, 25], [12, 27], [8, 23], [5, 27]]: t.ov(q[0], q[1], 1.5, 1.0, [DEEG[0]], {"lijn": false})
	t.ov(12.6, 16, 6.4, 7.0, DEEG, {"bol": true, "toon": 3})
	t.st([[11, 9.4], [16, 10.6]], 2.0, DEEG, {"toon": 4})
	t.ov(23, 19, 9.0, 8.0, DEEG, {"bol": true, "toon": 1})
	t.ov(19, 27, 3.2, 1.7, DEEG, {"toon": 2})
	t.ov(28, 27, 3.2, 1.7, DEEG, {"toon": 2})
	t.ov(32.4, 18.6, 2.0, 1.7, DEEG, {"toon": 2})
	t.stip([[25, 16], [26, 17], [27, 17], [28, 16]], DEEG[4])
	t.vh([[15.4, 11.6], [17, 5.6], [21, 2.8], [26, 2.8], [30, 5.6], [31.4, 11.6]], Palet.BLAUW, {"toon": 2})
	t.bk(13.8, 10.4, 33, 13.4, Palet.BLAUW, {"rond": 1, "toon": 3})
	for i in 6: t.st([[16 + i * 3.1, 11], [16 + i * 3.1, 13]], 0.9, [Palet.BLAUW[5]], {"op": true, "lijn": false})

static func spoor_tel(t: Penseel) -> void:
	_vel(t, Palet.GRAS[1], Palet.GRAS[4])
	t.vh([[14, 29], [17, 22], [24, 18.6], [32, 21], [37, 29]], Palet.AARDE, {"toon": 2})
	for q in [[18, 27, 2.0], [33, 27.4, 1.8], [27, 28, 2.2]]: t.ov(q[0], q[1], q[2], q[2] * 0.8, Palet.AARDE, {"toon": 3})
	t.bk(18.4, 15.4, 33, 19.6, Palet.AARDE, {"rond": 2, "toon": 5})
	t.ov(25.6, 13.6, 6.6, 6.2, Palet.BLAUW, {"bol": true, "toon": 2})
	t.bk(17.4, 15.6, 33.8, 18.4, Palet.BLAUW, {"rond": 1, "toon": 3})
	t.st([[7.4, 8], [9.6, 5], [9.6, 14]], 2.4, [KRAS], {"lijn": false})
	for q in [[5, 25, 5.0], [10.6, 26.4, 4.0]]: t.ov(q[0], q[1], q[2], q[2] * 0.72, Palet.LOOF, {"bol": true, "toon": 2})

static func spoor_bonk(t: Penseel) -> void:
	t.vh([[4, 8.4], [25, 1.8], [28.6, 11.4], [7.4, 18]], Palet.HOUT, {"toon": 2})
	t.vh([[6.4, 9.6], [23.8, 4.2], [26.2, 10.4], [8.6, 15.8]], [Palet.HOUT[0]], {"lijn": false})
	for q in [[9, 19.4, 15], [15, 18.4, -10], [21, 15.6, 20], [12, 23.6, -20], [18.6, 21.6, 10]]: t.bk(q[0] - 2.6, q[1] - 1.1, q[0] + 2.6, q[1] + 1.1, [Color("#FFFDF6")], {"hoek": q[2]})
	t.ov(25, 28, 7.6, 7.6, Palet.BLAUW, {"bol": true, "toon": 2})
	t.bk(15.6, 27.6, 34.4, 30.6, Palet.BLAUW, {"rond": 1, "toon": 3})
	for q in [[[30, 18], [32.4, 14]], [[33.4, 21], [37.4, 18.6]], [[34.6, 25], [38.6, 25.4]]]: t.st(q, 1.8, Palet.GEEL, {"toon": 3})

static func spoor_tast(t: Penseel) -> void:
	_vel(t, Palet.GROT[1], Palet.GROT[3])
	t.st([[29, 30], [29, 11]], 3.4, Palet.HOUT, {"toon": 4})
	t.bk(24.4, 4, 33.6, 12.4, Palet.HOUT, {"rond": 1, "toon": 4})
	t.bk(26, 5.6, 32, 11, [Palet.LICHT, Palet.LICHT_D, Palet.LICHT_D], {"toon": 0, "lijn": false})
	t.st([[3, 24], [18, 20.6]], 5.0, [Color("#8F88A6"), Color("#847D9B"), Color("#77708E"), Color("#565070")], {"toon": 2})
	for q in [[23.6, 13.6], [26.6, 16.4], [27.0, 20.0], [25.4, 23.4]]:
		t.st([[20.0, 19.2], q], 3.4, POOT, {"toon": 2})
		t.ov(q[0] + 1.0, q[1] - 0.2, 1.3, 1.2, [Color("#FFF3EE")], {"lijn": false})
	t.ov(19.0, 19.4, 5.2, 5.6, POOT, {"toon": 2, "lijn": false})

static func spoor_poten(t: Penseel) -> void:
	_vel(t, Palet.WATER[1], Palet.WATER[4])
	t.vh([[2, 25], [38, 23.6], [38.2, 29.8], [1.6, 30.2]], Palet.HOUT, {"toon": 2})
	t.vh([[10, 8], [17, 5.4], [24, 7], [30, 13], [30, 20], [24, 25], [12, 25.4], [7, 19], [7, 12]], JUTE, {"toon": 2})
	t.verf(Rect2i(6, 5, 26, 21), func(x: int, y: int, k: Color): return JUTE[4] if k in [JUTE[1], JUTE[2], JUTE[3]] and ((x + y) % 5 == 0 or (x - y + 60) % 5 == 0) else k)
	t.st([[11, 8.4], [16, 5.8], [24, 7.0]], 2.4, Palet.HOUT, {"toon": 4})
	t.ov(29, 20, 2.6, 3.2, [JUTE[4]], {"lijn": false})
	for q in [[32.4, 21.4, 30], [34.4, 27.0, -10]]:
		t.ov(q[0], q[1], 3.6, 1.9, Palet.BLAUW, {"toon": 1, "hoek": q[2]})
		t.vh([[q[0] - 3, q[1] - 0.6], [q[0] - 5.4, q[1] - 2.8], [q[0] - 5.0, q[1] + 1.2]], Palet.BLAUW, {"toon": 2})
		t.stip([[int(q[0]) + 1, int(q[1]) - 1 + (1 if q[2] > 0 else 0)]], KRAS)

static func spoor_tikje(t: Penseel) -> void:
	t.vh([[2, 22], [18.6, 19], [19, 5], [3.6, 7.4]], PAPIER, {"toon": 1})                 # het open boek
	t.vh([[36, 22], [19.4, 19], [19, 5], [34.6, 7.4]], PAPIER, {"toon": 1})
	for i in 4:
		t.st([[5.4, 10.6 + i * 2.8], [16.4 if i < 3 else 11.0, 8.8 + i * 2.8]], 1.0, [Palet.STEEN[3]], {"lijn": false})
		t.st([[21.6, 8.8 + i * 2.8], [32.4 if i < 2 else 27.0, 10.6 + i * 2.8]], 1.0, [Palet.STEEN[3]], {"lijn": false})
	t.vh([[1.4, 31], [6, 25.6], [13, 23.4], [20, 25.6], [24.6, 31]], Palet.AARDE, {"toon": 2})     # eronder iemand die meetikt
	for q in [[26.6, 26.4, 3.0], [31.6, 23.6, 2.4], [29.4, 21.8, 1.7]]: t.ov(q[0], q[1], q[2], q[2] * 0.8, Palet.WITHOUT, {"toon": 1})
	for q in [[6, 29, 1.7], [15, 28.4, 1.5], [20, 29.4, 1.6]]: t.ov(q[0], q[1], q[2], q[2] * 0.8, Palet.AARDE, {"toon": 3})
