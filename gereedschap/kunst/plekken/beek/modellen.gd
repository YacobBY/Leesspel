# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de beek: de knotwilg met zijn ijsvogel, de drie rijen stenen en hun woorden, de stapeltjes, het riet met de libel, de eend, de vis,
## en ver weg de klok van het perron. `beeld` kiest het beeldje. Alles in pixels vanaf het voetpunt, tenzij er iets anders bij staat.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Tex := preload("res://plekken/beek/texturen.gd")
const Oud := preload("res://erbij/_modellen.gd")
const Zes := preload("res://erbij6/_modellen.gd")
const Zand := preload("res://plekken/viersprong/modellen.gd")       ## het lage bord en de platte steen zijn daar dezelfde
const Vijver := preload("res://plekken/vijver/modellen.gd")
const OOG := Color("#4A3F47")
const LEVEND := ["wilg", "eend", "vis", "libel", "rook"]

const SCHORS := [Color("#D9CDB8"), Color("#BDAE9E"), Color("#9C8D86"), Color("#7D6F72"), Color("#61565F")]
## grijsgroen wilgenblad, van zon naar schaduw
const BLAD := [Color("#F1F6C2"), Color("#DCEAA6"), Color("#BFD795"), Color("#9FC189"), Color("#80A97E"), Color("#648F77"), Color("#4F7770")]
const RIETK := [Color("#EFEFAE"), Color("#CFDE8E"), Color("#A9C77C"), Color("#86AD72"), Color("#688F6B"), Color("#50755F")]
const PLUIM := [Color("#F3DDB9"), Color("#D9B48E"), Color("#B58A70"), Color("#8E6A5E")]
const DROOG := [Color("#FBF6EC"), Color("#E9E2DA"), Color("#CFC6C6"), Color("#ADA4AF"), Color("#8A8199"), Color("#6B647F")]

static func tabel() -> Dictionary:
	return {"wilg_stam": wilg_stam, "lok": lok, "wilg": wilg, "rij": rij, "woorden": woorden, "stapels": stapels, "riet": riet, "eend": eend, "vis": vis, "waad": waad, "plons": plons,
		"kopsteen": kopsteen, "klok": klok, "rook": rook, "pol": pol, "libel": Vijver.libel,
		"bord": Zand.bord, "steen": func(_p := {}) -> Art.Plaat: return Zand.mijlpaal({}), "deegje": func(p := {}) -> Art.Plaat: return load("res://erbij6/bakkerij.gd").deegje(p),
		"hoopje": Oud.hoopje, "niets": Oud.niets, "kiezels": Zes.kiezels, "zuil": Zes.zuil}

static func _vel(x0: int, y0: int, x1: int, y1: int) -> Penseel: return Zand._vel(x0, y0, x1, y1)
static func _af(t: Penseel, omlijn := true) -> Art.Plaat: return Zand._af(t, omlijn)

# ------------------------------------------------------------------ de knotwilg

## Een hangende sliert: een steeltje met blaadjes om en om. toon: 0 = in de zon; waai: pixels opzij onderaan.
static func _sliert(t: Penseel, x0: float, y0: float, lang: int, toon: int, waai: float, zaad: int) -> void:
	for j in lang:
		var f := float(j) / lang
		var x := int(round(x0 + waai * f * f + sin(j * 0.09 + zaad) * 1.1))
		var y := int(y0) + j
		var licht := toon + (0 if f > 0.12 else 1) + (1 if f > 0.86 else 0)
		t._stip(x, y, BLAD[clampi(licht + 2, 0, 6)])
		var kant := 1 if (j / 2 + zaad) % 2 else -1
		if f > 0.90 and j % 2: continue
		if j % 2 == 0:
			t._stip(x + kant, y, BLAD[clampi(licht + (0 if kant > 0 else 1), 0, 6)])
			t._stip(x + kant * 2, y + 1, BLAD[clampi(licht + (0 if kant > 0 else 1), 0, 6)])
			t._stip(x + kant, y + 1, BLAD[clampi(licht + 1, 0, 6)])

const KNOT := Vector2(30, -122)
## De takken: van de knot omhoog en opzij. [bocht x, y, eind x, y] vanaf de knot
const TAK := [[-38, -26, -62, -8], [-32, -44, -46, -34], [-20, -56, -26, -56], [-8, -62, -10, -72], [6, -64, 8, -74], [18, -60, 26, -60], [32, -50, 46, -44], [42, -32, 64, -26], [44, -20, 72, -6]]

static func _bocht(q: Array, f: float) -> Vector2:
	var a := KNOT + Vector2(q[0] * 0.36, -5.0)
	var m := KNOT + Vector2(q[0], q[1])
	var e := KNOT + Vector2(q[2], q[3])
	return a.lerp(m, f).lerp(m.lerp(e, f), f)

const MIDDEN := 34.0                                              ## de kruin is een koepel: hier is hij het hoogst
const HALF := 82.0
static func _koepel(x: float) -> float:
	var u := absf(x - MIDDEN) / HALF
	return -218.0 + 74.0 * pow(u, 2.3)

## De stam, de knot, de takken en al het blad dat stil hangt. Voetpunt = waar hij uit de oever komt.
static func wilg_stam(_p := {}) -> Art.Plaat:
	var maat := Vector2i(190, 254)
	var achter := _vel(-60, -238, 130, 16)
	# de binnenkant van de kruin: donker, en verder naar onder dan de voorkant
	for i in 60:
		var x := MIDDEN - 74.0 + i * 2.5
		var n := Ruis.heel(i, 4, 3)
		var top := _koepel(x) + 26.0
		var eind := -128.0 + n % 17 + 34.0 * smoothstep(20.0, 74.0, absf(x - MIDDEN))
		_sliert(achter, x, top, int(maxf(12.0, eind - top)), 3 + n / 9 % 2, 0.0, n % 7)
	var img := achter.klaar(false)
	var t := _vel(-60, -238, 130, 16)
	# de stam: dik, krom en over het water gebogen
	t.vh([[-20, 10], [-13, -3], [-11, -30], [-3, -62], [7, -88], [9, -104], [12, -118], [49, -118], [48, -104], [40, -86], [29, -62], [20, -34], [19, -8], [30, 8], [14, 5], [3, 10]], SCHORS, {"toon": 2})
	t.verf(Rect2i(38, 118, 70, 138), func(x: int, y: int, c: Color):                 # groeven in de schors, met de stam mee
		if not c in SCHORS: return c
		var s := x - (238 - y) * 0.26
		var r := Ruis.punt(int(s) / 2, (y + int(s) * 3) / 11, 5)
		if y > 232 and Ruis.punt(x / 2, y / 2, 9) < 0.5: return Palet.MOS[3]
		if s < 54.0 and r > 0.3: return SCHORS[mini(4, SCHORS.find(c) + 1)]
		if r < 0.24: return SCHORS[mini(4, SCHORS.find(c) + 1)]
		if r > 0.80: return SCHORS[maxi(0, SCHORS.find(c) - 1)]
		return c)
	t.ov(9, -52, 4.8, 8.0, SCHORS, {"toon": 1, "lijn": false})                  # een holletje
	t.ov(8.4, -52, 3.4, 6.4, [Color("#4A414E")], {"lijn": false})
	for q: Array in TAK:
		var l: Array = []
		for k in 10:
			var z := _bocht(q, k / 9.0)
			l.append([z.x, z.y])
		t.st(l.slice(0, 5), 3.0 + fmod(absf(q[0]), 3.0) * 0.6, SCHORS, {"toon": 2})
		t.st(l.slice(4), 2.2, SCHORS, {"toon": 2})
	# de knot: een dikke, bultige kop waar elk jaar nieuwe takken uit kwamen
	var kop: Array = []
	for i in 22:
		var h := TAU * i / 22.0
		var bult := 1.0 + 0.07 * sin(h * 7.0 + 0.8)
		kop.append([KNOT.x + cos(h) * 21.5 * bult, KNOT.y + 1 + sin(h) * 12.0 * bult])
	t.vh(kop, SCHORS, {"toon": 2})
	t.verf(Rect2i(62, 98, 58, 38), func(x: int, y: int, c: Color):                   # rond geschaduwd, met groeven die om de bulten lopen
		if not c in SCHORS: return c
		var q := Vector2(x - 60 - KNOT.x, y - 238 - KNOT.y)
		var d := (q / Vector2(21, 14)).length()
		if d > 1.15 or SCHORS.find(c) == 4: return c
		var licht := 2.0 - (q.x * 0.045 - q.y * 0.055)
		var g := sin(q.x * 0.55 + 2.2 * sin(q.y * 0.35 + 0.6)) + 0.5 * sin(q.y * 0.8 + q.x * 0.2)
		if g > 1.05: licht += 1.0
		elif g < -1.05: licht -= 0.8
		return SCHORS[clampi(int(round(licht)), 0, 4)])
	for q in [[-9, 3, 3.6, 2.8], [10, -2, 3.2, 2.6]]:                              # waar vroeger een tak zat
		t.ov(KNOT.x + q[0], KNOT.y + q[1], q[2], q[3], SCHORS, {"toon": 3, "lijn": false})
		t.ov(KNOT.x + q[0] + 0.4, KNOT.y + q[1] - 0.4, q[2] - 1.4, q[3] - 1.2, SCHORS, {"toon": 0, "lijn": false})
	img.blend_rect(t.klaar(), Rect2i(Vector2i.ZERO, maat), Vector2i.ZERO)
	# de voorkant in lagen, als dakstro: de onderste het eerst. In het midden onder blijft een raam open voor de knot en de vogel.
	var voor := _vel(-60, -238, 130, 16)
	for laag in 6:
		var diep := (5 - laag) * 14.0
		var i := 0
		var x := MIDDEN - HALF
		while x <= MIDDEN + HALF:
			var n := Ruis.heel(i, laag, 17)
			var u := (x - MIDDEN) / HALF
			var y := _koepel(x) + diep * (1.0 - 0.45 * absf(u)) + n % 6 - 2
			var lang := 30 + n / 6 % 13
			if laag == 0: lang += int(34.0 * smoothstep(0.42, 0.92, absf(u)) * (1.25 if u < 0.0 else 0.72)) + n / 5 % 9
			var open := x > KNOT.x - 16.0 and x < KNOT.x + 38.0 and y + lang > -141.0
			if open: lang = int(-141.0 - y - n % 15)
			if lang > 8:
				var toon := clampi(int(round(1.6 - u * 1.5 + (5 - laag) * 0.22 + (n / 11 % 3 - 1) * 0.7)), 0, 4)
				_sliert(voor, x, y, lang, toon, u * 4.0, n % 9)
			x += 4.2 + n % 3 * 0.5
			i += 1
	img.blend_rect(voor.klaar(false), Rect2i(Vector2i.ZERO, maat), Vector2i.ZERO)
	return Zand._snij(img, -60, -238)

## Een lok die wuift, vier beeldjes. lijst: [[x, y, lang, toon], ...]
static func lok(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-60, -10, 60, 120)
	var i := 0
	for q: Array in p.lijst:
		_sliert(t, q[0], q[1], q[2], q[3], [0.0, 2.6, 4.2, 2.2][(k + i / 3) % 4] * p.get("sterk", 1.0), i * 3 + 1)
		i += 1
	return _af(t, false)

const VOGEL := {
	"zit": ["....bbbb....", "...bcbcbb...", "..bbbbbbwb..", ".bcbbkbbow..", ".bbbbbbokkkk", "bbCbboooo...", "bCCbbooooo..", "bbCCbooooo..", ".bbCBboooo..", "..bBBbooo...", "..bBB.r.r...", "..BB........", "..B........."],
	"laag": ["............", "....bbbb....", "...bcbcbb...", "..bbbbbbwb..", ".bcbbkbbow..", ".bbbbbbokk..", "bbCbbooookk.", "bCCbbooooo..", "bbCCbooooo..", ".bbCBboooo..", "..bBBbooo...", "..BBB.r.r...", "..B........."],
	"duik": ["...BB....", "...bBB...", "..bCCB...", ".bbCCbb..", "bb.bbooo.", "...bbooo.", "...bbkoo.", "....bbw..", "....kk...", ".....k...", ".....k..."],
	"op": ["cb.....bc", "Cbb...bbC", ".CbbbbbC.", "..bbkbb..", "..bowobkk", "...ooo...", "...ooo...", "....o...."]}
const VOGELK := {"b": Color("#3FA6D6"), "c": Color("#A6ECF7"), "C": Color("#79D9EE"), "B": Color("#2F78B5"), "o": Color("#F29A55"), "w": Color("#FFFDF6"), "k": OOG, "r": Color("#D9694F"),
	"s": Palet.STEEN[1], "S": Palet.STEEN[3]}
const STEENTJE := [".sssss.", "sssssSs", "ssSssSS", ".SSSSS."]

## De lage tak met de ijsvogel, en een paar slierten. 0 tot 3 wuift; 4 hij kijkt omlaag, 5 het haar zwaait; 6 duikt, 7 plons, 8 komt boven, 9 zit met een steen, 10 laat hem vallen, 11 plop.
static func wilg(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-50, -60, 50, 60)
	var waai: float = [0.0, 2.0, 3.4, 1.8, 0.0, 9.0, 0, 0, 0, 0, 0, 0][k]
	t.st([[-34, 8], [-14, 1], [6, -3], [26, -3]], 3.4, SCHORS, {"toon": 2})
	t.st([[6, -3], [20, -9]], 2.0, SCHORS, {"toon": 1})
	var pl := _af(t)
	var s := _vel(-50, -60, 50, 60)
	for q in [[-26, 6, 34, 3], [-19, 4, 42, 2], [-12, 2, 30, 2], [-5, 0, 38, 1], [2, -1, 24, 2], [27, -3, 15, 1]]: _sliert(s, q[0], q[1], q[2], q[3], waai, int(q[0]) + 40)
	var l: Array = [[pl, 0, 0], [_af(s, false), 0, 0]]
	var vogel := func(naam: String, x: int, y: int) -> void: l.append([Teken.vel(VOGEL[naam], VOGELK), x, y])
	var steentje := func(x: int, y: int) -> void: l.append([Teken.vel(STEENTJE, VOGELK), x, y])
	match k:
		6: vogel.call("duik", 20, 14)
		7: l.append([_spat(1.0), 22, 54])
		8:
			vogel.call("op", 16, 22)
			steentje.call(25, 27)
			l.append([_spat(0.5), 22, 54])
		9, 10:
			vogel.call("zit" if k == 9 else "laag", 18, -7)
			steentje.call(28 if k == 9 else 26, -4 if k == 9 else 22)
		11:
			vogel.call("laag", 18, -7)
			l.append([_spat(0.55), 28, 54])
		_: vogel.call("zit" if k != 4 else "laag", 18, -7)
	return Oud.samen(l)

## Opspattend water: maat 1 is groot.
static func _spat(maat: float) -> Art.Plaat:
	var t := _vel(-30, -44, 30, 12)
	t.ring(0, 0, 14 * maat + 3, 5 * maat + 1.4, 1.6, [Tex.B[0]], {"lijn": false})
	for i in 11:
		var h := PI * (0.10 + 0.80 * i / 10.0)
		var ver := (18.0 + 8.0 * Ruis.punt(i, 1, 3)) * maat
		var q := Vector2(-cos(h) * ver * 0.9, -sin(h) * ver * 1.35)
		t.st([[q.x * 0.45, q.y * 0.5], [q.x * 0.8, q.y * 0.86]], 2.0 if maat > 0.6 else 1.2, [Tex.B[1]], {"lijn": false})
		t.ov(q.x, q.y, 1.5, 1.9, [Tex.B[0] if i % 3 else Tex.B[2]], {"lijn": false})
	return _af(t, false)

# ------------------------------------------------------------------ de drie rijen; voetpunt = Tex.O (de pixel van voxel nul)

static func _naar_o(pl: Art.Plaat) -> Art.Plaat: return Art.Plaat.new(pl.img, pl.dx - Tex.O.x, pl.dy - Tex.O.y)

## De omtrek van een platte steen: hoekig, elke keer anders.
static func _plat(m: Vector2, rx: float, ry: float, zaad: int, hoeken := 9, scherp := 0.20) -> Array:
	var uit: Array = []
	for i in hoeken:
		var h := TAU * (i + 0.35 * Ruis.punt(i, 1, zaad)) / hoeken
		var r := 1.0 - scherp * Ruis.punt(i, 2, zaad)
		uit.append([m.x + cos(h) * rx * r, m.y + sin(h) * ry * r])
	return uit

static func _op(l: Array, dy: float) -> Array: return l.map(func(q): return [q[0], q[1] + dy])

## Een hele rij. soort: over (hoog en droog), door (net onder water), val (rond en scheef; de vierde plaats is leeg).
## beeld (alleen over): -1 stil, 0 tot 3 = zover is wie erover stapt: die stenen zakken een pixel en er lopen kringen.
static func rij(p := {}) -> Art.Plaat:
	var soort: String = p.soort
	var k: int = p.get("beeld", -1)
	var t := _vel(0, 0, 270, 300)
	var los := _vel(0, 0, 270, 300)
	var n: int = Tex.RIJ[soort][4]
	for j in n:
		var i := n - 1 - j                                                          # van ver naar dichtbij
		var s := Tex.steen(soort, i)
		var m := Vector2(s.x, s.y)
		match soort:
			"over":
				var nu: bool = k >= 0 and i in [[0, 1], [1, 2, 3], [3, 4], [5]][k]
				var hoog := 6.0 * s.z - (2.0 if nu else 0.0)
				t.ov(m.x, m.y + 4, 17.5 * s.z, 7.6 * s.z, [Tex.B[1]], {"lijn": false})             # de kring om de steen
				if nu: t.ring(m.x, m.y + 4, 22 * s.z, 10 * s.z, 1.4, [Tex.B[0]], {"lijn": false})
				t.ov(m.x - 2, m.y + 5, 15.5 * s.z, 6.6 * s.z, [Tex.B[5]], {"lijn": false})
				var vorm := _plat(m, 15.5 * s.z, 7.4 * s.z, 20 + i)
				t.vh(_op(vorm, 4.0), DROOG, {"toon": 4, "glad": true})
				t.vh(_op(vorm, 1.0), DROOG, {"toon": 3, "glad": true, "lijn": false})
				t.vh(_op(vorm, 4.0 - hoog), DROOG, {"toon": 1})
				if i % 2 == 0: t.ov(m.x - 9 * s.z, m.y + 2.4, 3.4, 1.8, Palet.MOS, {"toon": 2, "lijn": false})
			"door":
				var vorm := _plat(m, 16.0 * s.z, 7.2 * s.z, 40 + i, 9, 0.16)
				t.vh(_op(vorm, 3.0), [Tex.B[5].lerp(Color("#4F7F96"), 0.5)], {"lijn": false})
				t.vh(vorm, [Tex.B[2].lerp(DROOG[2], 0.50)], {"lijn": false})
				t.vh(_plat(m + Vector2(1.5, -1), 12.4 * s.z, 5.0 * s.z, 40 + i, 9, 0.16), [Tex.B[1].lerp(DROOG[1], 0.40)], {"lijn": false})
				t.st([[m.x - 18 * s.z, m.y + 4], [m.x - 8 * s.z, m.y + 6.4], [m.x + 3 * s.z, m.y + 6]], 1.2, [Tex.B[1]], {"lijn": false})      # het water kabbelt eroverheen
				t.st([[m.x + 6 * s.z, m.y - 5.6 * s.z], [m.x + 17 * s.z, m.y - 3]], 1.0, [Tex.B[0]], {"lijn": false})
			"val":
				if i == 3:                                                          # leeg: alleen een kringetje boven een donker gat
					t.ov(m.x, m.y + 1, 11 * s.z, 4.8 * s.z, [Tex.B[5]], {"lijn": false})
					t.ov(m.x + 1, m.y + 1, 7 * s.z, 2.8 * s.z, [Tex.B[6]], {"lijn": false})
					for h in 14: if h % 4 != 3: t._stip(int(m.x + cos(h * TAU / 14) * 13 * s.z), int(m.y + 1 + sin(h * TAU / 14) * 6.0 * s.z), Tex.B[1])
					continue
				var g := 0.86 + 0.24 * Ruis.punt(i, 5, 4)
				var hel := (Ruis.punt(i, 6, 8) - 0.5) * 36.0
				t.ov(m.x, m.y + 3.4, 14.4 * s.z * g, 6.6 * s.z * g, [Tex.B[1]], {"lijn": false})
				t.ov(m.x - 2, m.y + 4, 12.6 * s.z * g, 5.6 * s.z * g, [Tex.B[5]], {"lijn": false})
				t.ov(m.x, m.y, 12.0 * s.z * g, 7.6 * s.z * g, Palet.STEEN, {"toon": 2, "bol": true, "hoek": hel})
				if i % 3 == 1: t.ov(m.x - 6 * s.z, m.y + 3.4, 3.2, 1.8, Palet.MOS, {"toon": 2, "lijn": false})
	return _naar_o(_af(t, false))

## De gekraste woorden op de stenen, per rij: even lang als het woord dat er staat. Een letter is een krasje.
const LANG := {"over": [2, 4, 5, 4, 2, 8], "door": [3, 5, 4, 3, 4, 4], "val": [5, 4, 3, 0, 2, 2, 4]}
const KRAS := [["x..", "x..", "x..", "x.."], ["..x", ".x.", ".x.", "x.."], ["...", "x..", "x..", "x.."], ["x..", ".x.", ".x.", "..x"], ["x..", "x..", "x..", "..."], ["...", "...", "xx.", "..."]]      ## geen letters: wie goed kan lezen moet er niets in zien
static func woorden(_p := {}) -> Art.Plaat:
	var t := _vel(0, 0, 270, 300)
	for soort: String in LANG:
		for i in LANG[soort].size():
			var n: int = mini(LANG[soort][i], 5)                                    # meer past er niet op een steen
			if n == 0: continue
			var s := Tex.steen(soort, i)
			var stap := 4 if n < 4 else 3
			var x0 := int(round(s.x - (n * stap - 1) / 2.0))
			var y0 := int(round(s.y)) - 2 + (int(round(4.0 - 6.0 * s.z)) if soort == "over" else 0)
			var kl: Color = {"over": Color("#5E5470"), "door": Color("#356379"), "val": Color("#4E4666")}[soort]
			for a in n:
				var r: Array = KRAS[Ruis.heel(a, i, 6 + n) % KRAS.size()]
				for y in 4: for x in 3: if r[y][x] == "x": t._stip(x0 + a * stap + x, y0 + y - (1 if n < 5 and i < 2 else 0), kl)
	return _naar_o(_af(t, false))

## Een strook water voor de poten van wie er tot zijn knieen in staat: vier beeldjes. Voetpunt = waar hij staat.
static func waad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-40, -14, 40, 14)
	t.ov(0, -1, 29, 11.0, [Tex.B[4]], {"lijn": false})
	t.ov(0, 1, 25, 8.0, [Tex.B[3]], {"lijn": false})
	for r in 2:
		var u: float = 21.0 + fmod(k * 2.6 + r * 5.0, 10.4)
		for h in 48:
			var a := h * TAU / 48
			if sin(a) < -0.1 or (h + k) % 9 < 2: continue
			t._stip(int(cos(a) * u), int(sin(a) * u * 0.36), Tex.B[0 if r == 0 else 1])
	var img := t.klaar(false)
	for x in img.get_width():                                              # de waterlijn kabbelt; daarboven is alles open
		var lijn := 14 - 9 + int(round(sin((x - 40) * 0.42 + k * PI / 2.0)))
		for y in range(0, lijn): img.set_pixel(x, y, Color(0, 0, 0, 0))
		if img.get_pixel(x, lijn).a > 0.0: img.set_pixel(x, lijn, Tex.B[0] if (x + k) % 6 else Tex.B[1])
	return Zand._snij(img, -40, -14)

## De plons op de lege plaats: 0 een kring en een poot te ver, 1 een muur van water, 2 het valt terug, 3 kringen.
static func plons(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-50, -70, 50, 20)
	if k == 1:
		for i in 17:
			var x := -30.0 + i * 3.75
			var h := (54.0 - absf(x) * 0.9) * (0.74 + 0.36 * Ruis.punt(i, 2, 5))
			t.vh([[x - 5, 4], [x + 5, 4], [x * 1.22 + 2, -h], [x * 1.22 - 2, -h]], [Tex.B[2 + i % 2]], {"lijn": false})
			t.st([[x + 1, 0], [x * 1.18, -h * 0.9]], 2.0, [Tex.B[0]], {"lijn": false})
			t.ov(x * 1.4, -h - 4 - i % 3 * 3, 2.0, 2.4, [Tex.B[0] if i % 2 else Tex.B[1]], {"lijn": false})
		t.ov(0, 4, 34, 9, [Tex.B[1]], {"lijn": false})
	elif k == 2:
		for i in 15:
			var x := -36.0 + i * 5.1
			var y := -14.0 - 26.0 * Ruis.punt(i, 4, 6)
			t.st([[x, y], [x, y + 5]], 2.0, [Tex.B[0 if i % 3 else 2]], {"lijn": false})
			t.vh([[x - 4, 4], [x + 4, 4], [x, -6 - 12 * Ruis.punt(i, 8, 2)]], [Tex.B[1 + i % 2]], {"lijn": false})
	for r in 3:
		var u := 9.0 + k * 9.0 + r * 9.0
		if u > 42.0: continue
		t.ring(0, 4, u, u * 0.36, 1.5, [Tex.B[0 if r < 2 else 1]], {"lijn": false})
	return _af(t, false)

## De woordsteen die op je kop ligt.
static func kopsteen(_p := {}) -> Art.Plaat:
	var t := _vel(-10, -10, 10, 4)
	t.ov(0, -3, 7.4, 4.0, DROOG, {"toon": 1, "bol": true})
	for q in [[-4, -5], [-4, -4], [-4, -3], [-2, -4], [-2, -3], [0, -5], [0, -4], [0, -3], [2, -4], [3, -3], [4, -4]]: t.stip([q], Color("#5E5470"))
	return _af(t)

# ------------------------------------------------------------------ op de oever

## Twee stapeltjes die over waren: links ronde keien, rechts hoekige platen.
static func stapels(_p := {}) -> Art.Plaat:
	var t := _vel(-30, -40, 32, 12)
	for q in [[-20, -3, 6.6, 5.2, 2], [-8, -3, 6.4, 5.0, 1], [-15, 1, 6.8, 5.2, 2], [-14, -10, 6.4, 5.0, 1], [-13.6, -17, 4.8, 3.9, 1]]: t.ov(q[0], q[1], q[2], q[3], Palet.STEEN, {"toon": q[4], "bol": true})
	for q in [[12, 1, 14, 6.2, 60], [10, -5, 12.6, 5.8, 63], [13, -11, 11.4, 5.2, 66], [11, -17, 9.4, 4.6, 69]]:
		var vorm := _plat(Vector2(q[0], q[1]), q[2], q[3], q[4], 7, 0.16)
		t.vh(_op(vorm, 3.0), DROOG, {"toon": 4, "glad": true})
		t.vh(_op(vorm, -1.0), DROOG, {"toon": 1})
	return Zes.op_schaduw(_af(t), [Vector2(-14, 2), Vector2(12, 4)], Vector2(16, 6))

## Riet. 0 tot 3 wuift; 4 er komt een libel aan, 5 en 6 hij zit op een pluim.
static func riet(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-40, -86, 40, 10)
	var waai: float = [0.0, 1.6, 2.8, 1.4, 0.0, 0.0, 0.0][k]
	var n: int = p.get("n", 26)
	var br: float = p.get("breed", 26.0)
	for i in n:
		var r := Ruis.heel(i, 3, p.get("zaad", 1))
		var x := -br + 2.0 * br * fposmod(i * 0.381966, 1.0)
		var y := -6.0 + 10.0 * i / n
		var h := 34.0 + r % 26 - absf(x) * 0.25
		var naar := (r / 7 % 9 - 4) + waai * (0.7 + r % 5 * 0.15)
		var toon := 1 + r % 3 + (1 if i < n / 2 else 0)
		var vorig := Vector2(x, y)
		for j in int(h):
			var f := j / h
			var q := Vector2(x + naar * f * f, y - j)
			t._stip(int(q.x), int(q.y), RIETK[clampi(toon + (1 if f < 0.3 else 0), 0, 5)])
			if f < 0.55: t._stip(int(q.x) + 1, int(q.y), RIETK[clampi(toon - 1, 0, 5)])
			vorig = q
		for b in 2:                                                                # een blad dat knikt
			var kant := 1 if (r + b) % 2 else -1
			var y1 := y - h * (0.34 + 0.24 * b)
			for j in 9: t._stip(int(x + naar * 0.3 + kant * j), int(y1 - 5.0 * sin(j * 0.42)), RIETK[clampi(toon + b, 0, 5)])
		if i % 3 != 1:                                                              # een pluim
			for j in 11:
				var w := 1 if j < 2 or j > 8 else 2
				for z in range(-w, w): t._stip(int(vorig.x + z + waai * 0.12 * j * 0.3), int(vorig.y - j + 3), PLUIM[clampi((1 if z >= 0 else 2) - (1 if j > 7 else 0) + (j + z) % 2, 0, 3)])
	var pl := _af(t)
	if k < 4: return pl
	var kl := {"b": Color("#4FB3CF"), "B": Color("#2F78A5"), "c": Color(0.93, 1, 1, 0.92), "C": Color(0.72, 0.90, 0.95, 0.92), "k": OOG}
	var open := ["..ccc...ccc..", "ccCCc...cCCcc", "...cCc.cCc...", "bBbBbBbBbBbkk", "...cCc.cCc...", ".cCCc...cCCc."]
	var dicht := [".............", "...........c.", ".....cccCCc..", "bBbBbBbBbBbkk", "....cCCCCc...", "............."]
	var hier: Array = [[-34, -74], [-20, -56], [-20, -56]][k - 4]
	return Oud.samen([[pl, 0, 0], [Teken.vel(open if k != 6 else dicht, kl), hier[0], hier[1]]])

## De eend; 0 drijft, 1 kwak!, 2 naar rechts, 3 om de steen heen, 4 naar links, 5 weer thuis. Er steekt een eigen steentje uit het water waar hij omheen zwemt.
static func eend(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kop := ["....gggg....", "...gGgggg...", "yyygkgggg...", ".YYgggggg...", "....wwww....", "....bbbbb.bb", "...bbbbbbbbb", "..blwwwlbbB.", "..bbwwwwbBB.", "...bbbbBBB.."]
	var kwak := ["....gggg....", "yy.gGgggg...", ".yygkgggg...", ".YYgggggg...", "YY..wwww....", "....bbbbb.bb", "...bbbbbbbbb", "..blwwwlbbB.", "..bbwwwwbBB.", "...bbbbBBB.."]
	var kl := {"g": Color("#4F9E84"), "G": Color("#86CDB0"), "k": Color("#FFFDF6"), "w": Color("#FFFDF6"), "y": Palet.GEEL[2], "Y": Palet.HERFST[2], "b": Color("#CDB6A2"), "B": Color("#9A8076"), "l": Color("#E9DCCB")}
	var r: Array = (kwak if k == 1 else kop).map(func(s: String) -> String: return s)
	var om := k in [2, 3]
	if om: r = Zand._om(r)
	var hier: Array = [[0, 0], [0, 0], [8, 4], [2, 9], [-14, 9], [-18, 2]][k]
	var groot := _groot(Teken.vel(r, kl).img)
	var t := _vel(-40, -30, 40, 22)
	t.ov(hier[0] + 1, hier[1] + 1, 13, 3.4, [Tex.B[2]], {"lijn": false})
	t.st([[hier[0] - 12, hier[1] + 2], [hier[0], hier[1] + 4], [hier[0] + 12, hier[1] + 2]], 1.2, [Tex.B[0]], {"lijn": false})
	var steen := _vel(-40, -30, 40, 22)
	steen.ov(-13, 8, 6.4, 2.6, [Tex.B[1]], {"lijn": false})
	steen.ov(-13, 6, 5.0, 3.4, Palet.STEEN, {"toon": 2, "bol": true})
	var l: Array = [[_af(t, false), 0, 0]]
	if hier[1] < 7: l.append([_af(steen, false), 0, 0])
	l.append([Art.Plaat.new(groot, -groot.get_width() / 2, -groot.get_height() + 3), hier[0], hier[1]])
	if hier[1] >= 7: l.insert(1, [_af(steen, false), 0, 0])
	return Oud.samen(l)

## Anderhalf keer zo groot met de omlijning van het spel.
static func _groot(img: Image) -> Image:
	var t := Penseel.new(int(img.get_width() * 1.5) + 4, int(img.get_height() * 1.5) + 4)
	for y in int(img.get_height() * 1.5): for x in int(img.get_width() * 1.5):
		var c := img.get_pixel(int(x / 1.5), int(y / 1.5))
		if c.a > 0.0: t._stip(x + 2, y + 2, c)
	return t.klaar()

## De vis. 0 alleen een schim en een kring, 1 tot 5 de sprong over een steen, 6 plons, 7 zijn kop boven water, 8 hij knippert.
static func vis(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-44, -46, 44, 14)
	var plaats: Array = [[20, 2], [17, -10], [9, -24], [-3, -29], [-15, -22], [-22, -8], [-24, 2], [20, 2], [20, 2]][k]
	var oranje := [Color("#FFD3A0"), Color("#F9B273"), Color("#EF9159"), Color("#D27150"), Color("#A9574C")]
	if k in [0, 7, 8]:
		t.ring(20, 2, 12, 4.2, 1.2, [Tex.B[1]], {"lijn": false})
		if k == 0:
			t.ov(20, 2, 7, 2.2, [Tex.B[5].lerp(oranje[2], 0.35)], {"lijn": false})
			t.vh([[12, 2], [8, -1], [8, 5]], [Tex.B[5].lerp(oranje[2], 0.35)], {"lijn": false})
			return _af(t, false)
		t.ov(20, -5, 6.8, 7.4, oranje, {"toon": 2, "bol": true})
		t.ov(20, 0, 4.4, 3.0, oranje, {"toon": 0, "lijn": false})
		for x in [16, 24]:
			if k == 7:
				t.ov(x, -7, 1.7, 2.1, [Color("#FFFDF6")], {"lijn": false})
				t.stip([[x, -7], [x, -8]], OOG)
			else: t.stip([[x - 1, -7], [x, -7], [x + 1, -7]], OOG)
		t.stip([[19, -2], [20, -1], [21, -2]], OOG)
		t.vh([[17, -11], [23, -11], [20, -17]], oranje, {"toon": 3})
		for x in range(11, 30): for y in range(2, 8): if Vector2((x - 20) / 10.0, (y - 2) / 4.0).length() < 1.0: t._stip(x, y, Tex.B[3 if y > 3 else 0])
		return _af(t)
	if k == 6:
		var s := _spat(0.8)
		return Art.Plaat.new(s.img, s.dx - 24, s.dy + 3)
	var hoek := deg_to_rad([112.0, 150.0, 182.0, 216.0, 250.0][k - 1])
	var d := Vector2(cos(hoek), -sin(hoek))
	var n := Vector2(-d.y, d.x)
	if n.y > 0: n = -n                                                              # n wijst naar zijn rug
	var m := Vector2(plaats[0], plaats[1])
	var pt := func(l: Array) -> Array: return l.map(func(q): var r: Vector2 = m + d * q[0] + n * q[1]; return [r.x, r.y])
	t.vh(pt.call([[-7, 0], [-14, 5], [-12, 0], [-14, -5]]), oranje, {"toon": 3})
	t.vh(pt.call([[-3, 4], [3, 4], [-3, 8]]), oranje, {"toon": 3})
	t.vh(pt.call([[9, 0], [6, 4], [0, 5], [-6, 3], [-9, 0], [-6, -3], [0, -4], [6, -3]]), oranje, {"toon": 2})
	t.vh(pt.call([[7, -1], [5, -3], [0, -4], [-5, -2.6], [0, -1.4]]), oranje, {"toon": 0, "lijn": false})
	var oog: Vector2 = m + d * 5.0 + n * 1.0
	t.stip([[int(oog.x), int(oog.y)], [int(oog.x), int(oog.y) - 1]], OOG)
	var img := _af(t)
	return Oud.samen([[_spat(0.5), 20, 4], [img, 0, 0]]) if k == 1 else (Oud.samen([[img, 0, 0], [_spat(0.4), -24, 4]]) if k == 5 else img)

# ------------------------------------------------------------------ ver weg, en vooraan

## Het perron boven de dijk uit, zoals het er echt uitziet (plekken/station_tijd): het lila torentje met de klok in de gevel, het afdak, en een loc die staat te wachten.
static func klok(p := {}) -> Art.Plaat:
	var t := _vel(-48, -58, 48, 8)
	var licht: bool = p.get("licht", false)
	var ruit = Palet.LICHT if licht else Color("#A9C8DE")
	# de loc die staat te wachten: daar komt de rook uit
	t.bk(-38, -9, -14, 1, Palet.MINT, {"toon": 3})
	t.bk(-23, -17, -13, -8, Palet.MINT, {"toon": 2})
	t.bk(-21, -14, -16, -10, [ruit], {"lijn": false})
	t.bk(-35, -15, -31, -8, Palet.MINT, {"toon": 4})
	for x in [-34, -26, -18]: t.ov(x, 2, 2.6, 2.6, [Color("#7D6F8C")], {})
	# het dak boven het perron, op twee witte palen
	for x in [22, 36]: t.bk(x, -13, x + 2, 3, Palet.WITHOUT, {"toon": 0})
	t.vh([[12, -12], [42, -12], [38, -20], [12, -20]], Palet.LILA, {"toon": 2})
	# het torentje, met de klok in de gevel
	t.bk(-9, -28, 13, 3, Palet.PLEISTER, {"toon": 1})
	t.vh([[-13, -27], [-4, -44], [8, -44], [17, -27]], Palet.LILA, {"toon": 2})
	t.ov(2, -46, 1.8, 1.8, Palet.GEEL, {"toon": 2})
	t.ov(2, -25, 7.6, 7.6, Palet.GEEL, {"toon": 2})
	t.ov(2, -25, 6.0, 6.0, [Palet.LICHT if licht else Color("#FFFDF6")], {"lijn": false})
	t.st([[2, -25], [2, -29.4]], 1.2, [Color("#5F5A78")], {"lijn": false})
	t.st([[2, -25], [-0.8, -26.6]], 1.2, [Color("#5F5A78")], {"lijn": false})
	t.bk(-6, -13, -1, -7, [ruit], {"lijn": false})
	t.bk(4, -12, 10, 3, Palet.BLAUW, {"toon": 3})
	# de rand van het perron
	t.bk(-11, 2, 44, 5, Palet.STEEN, {"toon": 1})
	return _af(t)

## Het pluimpje rook van een trein, vier beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(-40, -44, 10, 6)
	for i in 5:
		var f := i + k / 4.0
		var r := 2.2 + f * 1.25
		if f > 4.6: continue
		t.ov(-f * f * 1.25, -f * 7.0, r * 1.15, r, [Color("#FFFFFF"), Color("#F6F3F6"), Color("#E3E0EC")], {"toon": 1, "bol": true, "lijn": false})
	return _af(t, false)

## Een pol hoog gras met wat bloemen, om vooraan te zetten.
static func pol(p := {}) -> Art.Plaat:
	var t := _vel(-50, -44, 50, 10)
	var br: float = p.get("breed", 30.0)
	var h: float = p.get("hoog", 24.0)
	var z: int = p.get("zaad", 1)
	for i in int(br * 1.7):
		var r := Ruis.heel(i, 1, z)
		var x := -br + 2.0 * br * fposmod(i * 0.618, 1.0)
		var lang := h * (0.55 + 0.45 * Ruis.punt(i, 2, z)) * (1.0 - 0.45 * absf(x) / br)
		var naar := (r % 13 - 6) * 0.9
		var toon := 2 + r / 13 % 3
		for j in int(lang):
			var f := j / lang
			for w in (2 if f < 0.6 else 1): t._stip(int(x + naar * f * f) + w, 6 - j, Palet.GRAS[clampi(toon + (1 if f < 0.35 else 0) - w, 0, 6)])
		if p.has("bloem") and i % 9 == 0:
			var b: Array = p.bloem
			t.ov(x + naar, 6 - lang, 2.6, 2.2, b, {"toon": 1, "lijn": false})
			t._stip(int(x + naar), int(6 - lang), Palet.GEEL[2])
	return _af(t, false)
