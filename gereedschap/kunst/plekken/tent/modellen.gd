# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de grote tent staat: de kermis is ingepakt voor de herfst. De beesten van de draaimolen slapen onder een deken, de ballonnen zitten
## tegen het doek, en verder een lachspiegel, een kanon vol blad, het bord en de paal van de lijn.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Penseel := preload("res://tas/penseel.gd")
const M := preload("res://erbij/_modellen.gd")
const Das := preload("res://erbij/_das.gd")
const Zolder := preload("res://erbij/zolder.gd")
const Kermis := preload("res://plekken/kermis/modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const GOUD: Array = Palet.GEEL
const ROOD: Array = Palet.ROOD
const HOUT: Array = Palet.HOUT
const DOEK := [Color("#FFF3D8"), Color("#F9E3C4"), Color("#EBCBAF"), Color("#D3AEA0")]          ## de witte banen van de tent, van binnen gezien
const MUIS := [Color("#D9D2DC"), Color("#BDB4C4"), Color("#A098AC"), Color("#857C94")]

static func tabel() -> Dictionary:
	return {"mast": mast, "rand": rand, "beesten": beesten, "ballonnen": ballonnen, "spiegel": spiegel, "kanon": kanon, "kermisbord": Kermis.kermisbord, "bakjes": bakjes,
		"paal": M.paal, "paalvorm": M.paalvorm, "lampjes": lampjes, "blaadje": blaadje, "lap": lap, "hoopje": M.hoopje, "kist": kist, "dasberg": Zolder.dasberg, "dasslinger": Das.das}

static func _vel(l: int, bo: int, r: int, on: int) -> Penseel:
	var t := Penseel.new(l + r, bo + on)
	t.schuif = Vector2(l, bo)
	return t

static func _af(t: Penseel, omlijn := true) -> Art.Plaat:
	var img := t.klaar(omlijn)
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - int(t.schuif.x), u.position.y - int(t.schuif.y))

static func _bij(uit: Array, v: Array, x: int, y: int, z: int) -> void:
	for q in v: uit.append({"x": int(q["x"]) + x, "y": int(q["y"]) + y, "z": int(q["z"]) + z, "k": q["k"]})

# ------------------------------------------------------------------ de tent zelf

## De mast: rood met een witte band die eromheen draait, een gouden voet, touwen om een klamp. Hij loopt het beeld uit.
static func mast(p := {}) -> Art.Plaat:
	var hoog: int = p.get("hoog", 200)
	var t := _vel(16, hoog, 16, 12)
	t.ov(0, 4, 12, 5, HOUT, {"toon": 4})
	t.bk(-7, -7, 7, 4, GOUD, {"toon": 2, "rond": 2})
	t.bk(-4, -hoog, 4, -6, ROOD, {"toon": 2, "glad": true})
	t.verf(Rect2i(12, 0, 8, hoog - 6), func(x: int, y: int, k: Color) -> Color:
		var u := x - 12
		var wit := posmod(y * 2 + u * 3, 44) < 20
		var rij: Array = WIT if wit else ROOD
		return rij[[3, 2, 1, 1, 1, 0, 0, 1][u]] if wit else rij[[4, 3, 2, 2, 2, 1, 1, 2][u]])
	t.st([[-5, -30], [5, -27]], 2.4, HOUT, {"toon": 1})
	t.st([[-5, -34], [5, -31]], 2.4, HOUT, {"toon": 2})
	t.st([[5, -29], [9, -22], [8, -12]], 1.6, HOUT, {"toon": 1})
	return _af(t)

## Een stuk van de rand om de ring: een gebogen blok van `stap` graden, om en om rood en wit, met een gouden bovenkant.
static func rand(p := {}) -> Array:
	var v: Array = []
	var a0: float = p.a
	var r: float = p.r
	var half := deg_to_rad(p.get("half", 14.0))
	var m := Vector2(cos(a0), sin(a0)) * r
	for x in range(-9, 10):
		for z in range(-9, 10):
			var q := m + Vector2(x, z)
			var d := q.length()
			if d < r - 1.7 or d > r + 1.7: continue
			var u := angle_difference(a0, q.angle())
			if absf(u) > half: continue
			for y in 4:
				var k: Color = GOUD[1] if y == 3 else ((ROOD[2] if y else ROOD[3]) if p.rood else (WIT[0] if y else WIT[2]))
				if y < 3 and absf(absf(u) - half) < 0.03: k = GOUD[3]
				v.append({"x": x, "y": y, "z": z, "k": k})
	return v

# ------------------------------------------------------------------ de beesten van de draaimolen

const DEKEN := [Palet.LILA, Palet.MINT]

## De slak, de eend en de walvis liggen op een rij onder een dikke deken in een wit bed; alleen de koppen steken eruit (naar +x).
## 0 slapen, 1 deken omhoog (snurken), 2 de slak kijkt, 3 alle drie kijken, 4 en 5 ze draaien een rondje in hun droom
static func beesten(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var hup: Array = [[0, 0, 0], [0, 0, 0], [1, 0, 0], [1, 1, 1], [3, 0, 3], [0, 3, 0]][k]
	Vorm.bx(v, -11, 0, -18, 24, 2, 36, WIT[1])
	Vorm.bx(v, -11, 2, -18, 23, 1, 36, WIT[0])
	for z in range(-18, 18): if posmod(z, 9) == 0: Vorm.verf(v, 12, 12, 0, 1, z, z, WIT[3])
	for q in [[13, -18], [13, 17]]: Vorm.bx(v, q[0], 0, q[1], 1, 4, 1, GOUD[2])
	for q in [12, 0, -12]: Vorm.bx(v, 3, 3, q - 5, 8, 1, 10, Palet.ROZE[0])            # drie kussens
	var slak := Kermis._slak("slaapt" if k < 2 else ("wakker" if k == 2 else ("schrikt" if k == 3 else "duizelt")))
	_bij(v, slak, 1, 3 + hup[0], 12)
	_bij(v, _dicht(Kermis._eend(), k < 3), 3, 3 + hup[1], 0)
	_bij(v, _dicht(Kermis._walvis().filter(func(q: Dictionary) -> bool: return int(q["x"]) > -7), k < 3), 1, 3 + hup[2], -12)
	# de deken: een bult per beest, een gouden zoom
	var bol: int = 1 if k == 1 else 0
	for x in range(-11, 2):
		for z in range(-18, 19):
			var top := 5
			for q in [[12, 7.0, 11, 0], [0, 6.5, 6, 1], [-12, 7.0, 8, 2]]:
				var t := 1.0 - pow(absf(z - q[0]) / q[1], 2.0)
				if t > 0.0: top = maxi(top, 4 + roundi((q[2] + bol + hup[q[3]]) * sqrt(t) * (1.0 - pow(maxf(0.0, (-4.0 - x) / 9.0), 2.0) * 0.7)))
			var ruit := posmod(floori((x + 12) / 4.0) + floori((z + 18) / 4.0), 2)
			var c: Color = GOUD[2] if x >= 0 else ([Palet.LILA[1], Palet.LILA[2]] if ruit else [Palet.MINT[1], Palet.MINT[2]])[0 if posmod(x, 4) else 1]
			var onder := top - 3 if absi(z) < 18 and x > -11 and x < 1 else 3
			for y in range(maxi(3, onder), top + 1): v.append({"x": x, "y": y, "z": z, "k": c})
	return v

## Hetzelfde beest met de ogen dicht: de oogjes worden een streepje.
static func _dicht(v: Array, slaapt: bool) -> Array:
	if not slaapt: return v
	var uit: Array = []
	for q in v:
		if q["k"] == OOG and int(q["y"]) in [6, 12]: q = q.merged({"k": GOUD[2] if int(q["y"]) == 12 else WIT[0]}, true)
		uit.append(q)
	return uit

# ------------------------------------------------------------------ de ballonnen tegen het doek

## Vijf ballonnen die omhoog wilden. 0 .. 3 ze duwen tegen het doek, 4 ze zakken, 5 plop, 6 er is er een plat
static func ballonnen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(44, 22, 44, 78)
	var bal := [[-26, 6, Palet.MINT, 9], [-9, -1, Palet.GEEL, 10], [10, 3, Palet.ROZE, 10], [27, 10, Palet.BLAUW, 9], [2, 15, Palet.LILA, 9]]
	var zak: int = {4: 12, 5: 8, 6: 3}.get(k, 0)
	for i in 5:
		if i == 2 and k in [5, 6]: continue
		var y: int = bal[i][1] + zak + ([0, 1, 1, 0][(k + i) % 4] if k < 4 else 0)
		var x: int = bal[i][0]
		var lang := 26 + (i * 7) % 15
		t.slinger([[x, y + 10], [x + 2 + (k + i) % 2, y + 10 + lang * 0.4], [x - 1, y + 10 + lang * 0.7], [x + 2, y + 10 + lang]], 1.0, [Palet.STEEN[4]], {"toon": 0, "lijn": false})
	for i in 5:
		var y: int = bal[i][1] + zak + ([0, 1, 1, 0][(k + i) % 4] if k < 4 else 0)
		var x: int = bal[i][0]
		var r: int = bal[i][3]
		if i == 2 and k == 5:
			for h in 8: t.st([[x + cos(h * TAU / 8) * 5, y + sin(h * TAU / 8) * 5], [x + cos(h * TAU / 8) * 11, y + sin(h * TAU / 8) * 11]], 1.8, Palet.ROZE, {"toon": 2})
			continue
		if i == 2 and k == 6: continue
		t.vh([[x - 2, y + r + 3], [x, y + r - 1], [x + 3, y + r + 3]], bal[i][2], {"toon": 3})
		t.ov(x, y, r, r + (0 if k < 4 else 1), bal[i][2], {"bol": true, "toon": 1})
		t.stip([[x + r / 2 - 1, y - r / 2], [x + r / 2, y - r / 2], [x + r / 2, y - r / 2 + 1]], Color.WHITE)
		if k == 4:
			t.stip([[x - 3, y], [x - 3, y + 1], [x + 2, y], [x + 2, y + 1]], OOG)
	return _af(t)

# ------------------------------------------------------------------ de lachspiegel

## Een hoge spiegel met een gouden golfrand. 0 leeg met een glans, 1 Komma heel lang, 2 zijn oren wuiven, 3 Komma als een bol, 4 de bol stuitert,
## 5 de spiegel knipoogt zelf
static func spiegel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(26, 84, 26, 8)
	for s in [-1, 1]: t.vh([[s * 9, -6], [s * 17, 3], [s * 11, 4], [s * 4, -4]], HOUT, {"toon": 4})
	# de lijst golft
	var om: Array = []
	for i in 33:
		var h := TAU * i / 32.0
		var g := 1.0 + 0.05 * cos(h * 6.0)
		om.append([signf(sin(h)) * pow(absf(sin(h)), 0.7) * 19.5 * g, -40.0 - signf(cos(h)) * pow(absf(cos(h)), 0.8) * 37.0 * g])
	t.vh(om, GOUD, {"toon": 2})
	var ruit: Array = []
	for i in 33:
		var h := TAU * i / 32.0
		var g := 1.0 + 0.05 * cos(h * 6.0)
		ruit.append([signf(sin(h)) * pow(absf(sin(h)), 0.7) * 14.5 * g, -40.0 - signf(cos(h)) * pow(absf(cos(h)), 0.8) * 32.0 * g])
	t.vh(ruit, Palet.WATER, {"toon": 1})
	t.verf(Rect2i(0, 0, 52, 92), func(x: int, y: int, c: Color) -> Color:
		if not c.is_equal_approx(Palet.WATER[1]): return c
		var s := posmod(x + y, 34)
		return Palet.WATER[0] if s in [4, 5, 6, 9] else (Palet.WATER[1] if y < 50 else Palet.WATER[2]))
	for i in 12:
		var h := TAU * i / 12.0
		var g := 1.0 + 0.05 * cos(h * 6.0)
		t.ov(signf(sin(h)) * pow(absf(sin(h)), 0.7) * 17.0 * g, -40.0 - signf(cos(h)) * pow(absf(cos(h)), 0.8) * 34.6 * g, 1.6, 1.6, [Palet.LICHT, Palet.ROOD[2]], {"toon": i % 2, "lijn": false})
	match k:
		1, 2: _muis(t, 0, -13, 0.62, 2.2, k == 2)
		3, 4: _muis(t, 0, -18 if k == 3 else -30, 1.5, 0.74, k == 4)
		5:
			t.ov(-6, -48, 3, 4, [WIT[0]], {"toon": 0})
			t.stip([[-6, -49], [-5, -49], [-6, -48], [-5, -48], [-6, -47], [-5, -47]], OOG)
			t.st([[3, -47], [6, -49], [9, -47]], 1.6, [OOG], {"toon": 0, "lijn": false})
			t.vh([[-8, -36], [8, -36], [5, -29], [0, -27], [-5, -29]], ROOD, {"toon": 3})
			t.ov(1, -29, 4, 2.4, Palet.ROZE, {"toon": 2, "op": true})
	return _af(t)

## Komma in de spiegel: b = hoe breed, l = hoe lang. (0, y) is zijn voet.
static func _muis(t: Penseel, x: float, y: float, b: float, l: float, wuift: bool) -> void:
	var o := 2.0 if wuift else 0.0
	t.st([[x + 5 * b, y - 2], [x + 9 * b, y - 5 * l]], 1.4, Palet.ROZE, {"toon": 2})
	t.ov(x, y - 6 * l, 6 * b, 6 * l, MUIS, {"bol": true, "toon": 1})
	t.ov(x, y - 5 * l, 3.4 * b, 4 * l, [WIT[1]], {"toon": 0, "lijn": false})
	for s in [-1, 1]:
		t.ov(x + s * (6.5 * b + (o if s > 0 else 0.0)), y - 20 * l, 4.2 * b, 4.6 * l, MUIS, {"toon": 2, "bol": true})
		t.ov(x + s * (6.5 * b + (o if s > 0 else 0.0)), y - 19.6 * l, 2.4 * b, 2.8 * l, Palet.ROZE, {"toon": 1, "lijn": false})
	t.ov(x, y - 14.5 * l, 7 * b, 5.4 * l, MUIS, {"bol": true, "toon": 1})
	t.bk(x - 4.5 * b, y - 10.4 * l, x + 4.5 * b, y - 8.6 * l, GOUD, {"toon": 2})
	var ey := roundi(y - 14.6 * l)
	for s in [-1, 1]:
		var ex := roundi(x + s * 3.0 * b) - (1 if s < 0 else 0)
		t.stip([[ex, ey], [ex, ey + 1], [ex + (1 if s > 0 else 0), ey]], OOG)
	t.stip([[roundi(x), roundi(y - 12.4 * l)]], Palet.ROZE[4])

# ------------------------------------------------------------------ het kanon vol blad

## Een confettikanon op twee gouden wielen; de loop wijst naar rechtsboven. 0 stil, 1 slikt in, 2 boem, 3 een pluim blad, 4 rook,
## 5 een muis kijkt uit de loop, 6 en trekt zijn deken op
static func kanon(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(34, 66, 48, 12)
	var in_: float = [0.0, -4.0, 3.0, 1.0, 0.0, 0.0, 0.0][k]
	var r := Vector2(0.80, -0.60)
	var c := Vector2(-2, -20)
	var w := Vector2(-r.y, r.x)
	var mond := c + r * (27.0 + in_)
	t.ov(10, -7, 8, 9, HOUT, {"toon": 4})
	t.vh([[-22, 0], [-14, -14], [2, -12], [6, 0]], HOUT, {"toon": 3})
	if k in [5, 6]:                                               # de muis zit in de loop: eerst hij, dan de rand ervoor
		var q := mond + r * (7.0 if k == 5 else 5.0)
		for s in [-1, 1]:
			t.ov(q.x + s * 6, q.y - 7, 4.4, 4.6, MUIS, {"toon": 2, "bol": true})
			t.ov(q.x + s * 6, q.y - 6.6, 2.4, 2.8, Palet.ROZE, {"toon": 1, "lijn": false})
		t.ov(q.x, q.y, 7.4, 6.2, MUIS, {"bol": true, "toon": 1})
		for s in [-1, 1]:
			var ex := roundi(q.x + s * 3)
			if k == 5: t.stip([[ex, int(q.y) - 1], [ex, int(q.y)], [ex + 1, int(q.y) - 1], [ex + 1, int(q.y)]], OOG)
			else: t.stip([[ex - 1, int(q.y)], [ex, int(q.y) + 1], [ex + 1, int(q.y)]], OOG)
		t.stip([[roundi(q.x), int(q.y) + 2]], Palet.ROZE[4])
		if k == 6: t.ov(q.x + 1, q.y + 6, 9, 4, Palet.LILA, {"toon": 2})
	# de loop
	var a := c - r * 15.0
	t.ov(a.x, a.y, 11.5, 11.5, Palet.BLAUW, {"bol": true, "toon": 2})
	t.ov(a.x - r.x * 12.0, a.y - r.y * 12.0, 3.4, 3.4, GOUD, {"bol": true, "toon": 2})
	t.vh([[(a + w * 11).x, (a + w * 11).y], [(a - w * 11).x, (a - w * 11).y], [(mond - w * 9).x, (mond - w * 9).y], [(mond + w * 9).x, (mond + w * 9).y]], Palet.BLAUW, {"toon": 2})
	for d in [[-8.0, 11.2], [8.0, 10.4]]:
		var m0: Vector2 = c + r * (d[0] + in_ * 0.5)
		t.st([[(m0 + w * d[1]).x, (m0 + w * d[1]).y], [(m0 - w * d[1]).x, (m0 - w * d[1]).y]], 4.0, GOUD, {"toon": 2})
	for s in [[-1, 6.0], [2, 5.0], [15, 4.5]]:                       # sterren op de loop
		var m1: Vector2 = c + r * float(s[0]) + w * -1.0
		t.ov(m1.x, m1.y, 1.7, 1.7, [WIT[0]], {"toon": 0, "lijn": false})
	t.st([[(mond + w * 10.4).x, (mond + w * 10.4).y], [(mond - w * 10.4).x, (mond - w * 10.4).y]], 5.0, ROOD, {"toon": 2})
	if k < 5: t.st([[(mond + r * 2 + w * 7).x, (mond + r * 2 + w * 7).y], [(mond + r * 2 - w * 7).x, (mond + r * 2 - w * 7).y]], 2.6, [Palet.GROT[5]], {"toon": 0, "lijn": false})
	# het wiel ervoor
	t.ov(-8, -8, 11, 11, GOUD, {"toon": 3})
	t.ov(-8, -8, 8.4, 8.4, HOUT, {"toon": 5})
	for i in 4: t.st([[-8 + cos(i * PI / 4) * 8, -8 + sin(i * PI / 4) * 8], [-8 - cos(i * PI / 4) * 8, -8 - sin(i * PI / 4) * 8]], 2.2, GOUD, {"toon": 2, "lijn": false})
	t.ov(-8, -8, 3, 3, ROOD, {"toon": 2})
	var blad := [Jaar.ORANJE, Jaar.GOUD, Jaar.ROOD]
	if k in [2, 3]:
		if k == 2: for i in 7: t.st([[(mond + r * 5).x, (mond + r * 5).y], [(mond + r.rotated(-0.9 + i * 0.3) * 15).x, (mond + r.rotated(-0.9 + i * 0.3) * 15).y]], 3.0, GOUD, {"toon": 1})
		for i in 22:
			var h := -0.85 + Ruis.punt(i, 1, 6) * 1.7
			var ver := (6.0 + Ruis.punt(i, 2, 6) * 14.0) * (1.0 if k == 2 else 1.5)
			var q := mond + r.rotated(h) * ver + Vector2(0, (k - 2) * 5)
			t.ov(q.x, q.y, 2.4, 1.6, blad[i % 3], {"toon": 1 + i % 2, "hoek": i * 40})
	if k == 4:
		for q in [[5, 0, 4], [10, -3, 3], [14, 1, 2]]: t.ov((mond + r * q[0]).x, (mond + r * q[0]).y + q[1], q[2], q[2], [WIT[1], WIT[0], WIT[1], WIT[2]], {"bol": true, "toon": 1})
	return _af(t)

# ------------------------------------------------------------------ de rest

## Twee bakjes van het reuzenrad, op elkaar gestapeld.
static func bakjes(_p := {}) -> Array:
	var v: Array = []
	for i in 2:
		var rij: Array = [Palet.ROZE, Palet.MINT][i]
		var y := i * 11
		var s := i * 2
		for x in range(-9, 10):
			for z in range(-7, 8):
				var rand := absi(x) > 7 or absi(z) > 5
				if absi(x) == 9 and absi(z) == 7: continue
				for h in range(0, 9 if rand else 2):
					var c: Color = rij[2]
					if h == 8: c = GOUD[2]
					elif h in [3, 4] and posmod(x + z, 6) < 3: c = WIT[0]
					elif h == 0: c = rij[3]
					v.append({"x": x + s, "y": y + h, "z": z - s, "k": c})
	Vorm.bx(v, -4, 13, -6, 11, 3, 8, Palet.LILA[2])
	return v

## Een grote kist. 0 dicht, 1 het deksel gaat op een kier, 2 er kijken ogen uit, 3 de egel van de ballonnen komt eruit, 4 hij wuift
static func kist(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var open: int = [0, 2, 4, 9, 9][k]
	var v: Array = []
	Vorm.bx(v, -8, 0, -6, 17, 9, 13, HOUT[2])
	for y in [0, 8]: Vorm.verf(v, -8, 8, y, y, -6, 6, HOUT[4])
	for x in [-8, -7, 7, 8]: Vorm.verf(v, x, x, 0, 8, -6, 6, HOUT[4])
	Vorm.verf(v, 8, 8, 0, 8, -6, -5, HOUT[4])
	Vorm.verf(v, 8, 8, 0, 8, 5, 6, HOUT[4])
	for q in [[-2, 4], [-1, 5], [0, 5], [1, 4], [-1, 3], [0, 3], [0, 4], [-1, 4]]: Vorm.verf(v, q[0], q[0], q[1], q[1], 6, 6, ROOD[2])         # een geverfde ster
	if open > 0:
		Vorm.verf(v, -6, 6, 8, 8, -4, 4, Palet.GROT[5])
		if k == 2: Vorm.bx(v, -8, 9, -6, 17, 3, 11, Palet.GROT[5])
	if k >= 3:
		Vorm.ell(v, 0, 13, 0, 5.4, 6.0, 4.6, Kermis.STEKEL[1], {"e": 2.25, "ymin": 9})
		for q in v:
			if q["k"] == Kermis.STEKEL[1] and posmod(int(q["x"]) * 3 + int(q["y"]) * 2 + int(q["z"]), 5) == 0: q["k"] = Kermis.STEKEL[0]
		Vorm.ell(v, 0, 13, 2.6, 4.2, 3.4, 3.0, Color("#FFE3C2"), {"e": 3.2, "ymin": 9})
		for x in [-2, 2]: Vorm.bx(v, x, 13, 6, 1, 2, 1, OOG)
		Vorm.bx(v, 0, 12, 6, 1, 1, 1, OOG)
		if k == 4: Vorm.bx(v, 6, 13, 3, 2, 5, 2, Kermis.STEKEL[0])
	var dz := 0 if k < 3 else -9
	for x in range(-9, 10): for z in range(-7, 8):                      # het deksel; ver open staat het achter de kist
		if k < 3: Vorm.bx(v, x, 9 + open, z, 1, 2, 1, HOUT[1] if absi(x) < 8 and absi(z) < 6 else HOUT[3])
		else: Vorm.bx(v, x, 9 + z + 7, dz, 1, 1, 2, HOUT[3] if absi(x) < 8 and absi(z) < 6 else HOUT[4])
	if k < 3: for x in range(-9, 10): Vorm.verf(v, x, x, 9 + open, 10 + open, 0, 0, WIT[1])
	var uit := Art.bak(v)
	if k == 2:
		for x in [-3, 2]:
			var q := Vector2i((x - 6) * 2 - 1, x + 6 - 20)
			uit = Kermis._erop(uit, Teken.vel(["ww.", "wkk", "wkk"], {"k": OOG}, q.x, q.y))
	return uit

## Lampjes van de mast naar het doek. (0, 0) = de top van de mast in beeld; `aan` = 0 uit, 1 en 2 om en om aan.
static func lampjes(p := {}) -> Art.Plaat:
	var aan: int = p.get("aan", 0)
	if aan > 0: aan += int(p.get("beeld", 0))
	var t := _vel(140, 10, 140, 150)
	var gloed: Array = []
	for q in [[-139, 104, 20], [-66, 86, 12], [66, 86, 12], [139, 104, 20]]:
		var vorig := Vector2(0, 6)
		var n := roundi(Vector2(q[0], q[1]).length() / 14.0)
		for i in range(1, 41):
			var u := i / 40.0
			var nu := Vector2(q[0] * u, 6 + q[1] * u + sin(PI * u) * q[2])
			t.st([[vorig.x, vorig.y], [nu.x, nu.y]], 1.0, [Palet.LILA[5]], {"toon": 0, "lijn": false})
			vorig = nu
		for i in range(1, n):
			var u := float(i) / n
			var x := roundi(q[0] * u)
			var y := roundi(6 + q[1] * u + sin(PI * u) * q[2]) + 2
			var rij: Array = [Palet.ROZE, Palet.GEEL, Palet.MINT, Palet.BLAUW][i % 4]
			var licht: bool = aan > 0 and (i + aan) % 2 == 0
			if licht: gloed.append(Vector2(x + 0.5, y + 2.5))
			t.ov(x + 0.5, y + 2.5, 2.4 if not licht else 3.0, 3.0 if not licht else 3.6, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D, Palet.VUUR] if aan > 0 and licht else (rij if aan == 0 else [Palet.LICHT_D, Palet.LICHT_D, Palet.VUUR, Palet.VUUR]), {"toon": 2 if aan == 0 else 1, "bol": aan == 0})
	var uit := _af(t, false)
	for y in uit.img.get_height():                               # een krans van licht om elk lampje dat aan is
		for x in uit.img.get_width():
			if uit.img.get_pixel(x, y).a > 0.0: continue
			var d := 99.0
			for q: Vector2 in gloed: d = minf(d, q.distance_to(Vector2(x + uit.dx, y + uit.dy)))
			if d < 9.0: uit.img.set_pixel(x, y, Color(Palet.LICHT, 0.62 if d < 5.5 else 0.30))
	return uit

## Een blad dat door het gat naar binnen dwarrelt (12 beeldjes); (0, 0) = het gat.
static func blaadje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(20, 6, 90, 230)
	for i in 2:
		var u := fposmod(k / 14.0 + i * 0.5, 1.0)
		var x := u * 46.0 + sin(u * 11.0 + i) * 9.0
		var y := u * 196.0
		t.ov(x, y, 2.6, 1.7, [Jaar.ORANJE, Jaar.GOUD][i], {"toon": 1, "hoek": u * 420.0})
	return _af(t)

## De gebreide lap van Wolle over de scheur: banen in de kleuren van haar das, een losse steek hier en daar. (0, 0) = het midden van de scheur, `as` = de richting van de naad.
static func lap(p := {}) -> Art.Plaat:
	var as_: Vector2 = p.as
	var dwars := Vector2(-as_.y, as_.x)
	var img := Image.create_empty(84, 84, false, Image.FORMAT_RGBA8)
	for y in 84:
		for x in 84:
			var u := Vector2(x - 42, y - 42).dot(as_)
			var w := Vector2(x - 42, y - 42).dot(dwars)
			var br := 15.0 - 0.6 * sin(u * 0.55)
			if absf(u) > 35.0 or absf(w) > br: continue
			var rij: Array = [ROOD, GOUD, Palet.BLAUW][posmod(floori((u + 40.0) / 9.0), 3)]
			var c: Color = rij[2] if posmod(roundi(w) + (roundi(u) >> 1), 4) else rij[1]
			if absf(u) > 34.0 or absf(w) > br - 1.2: c = rij[3]
			img.set_pixel(x, y, c)
	for i in 14:                                             # grote witte steken langs de rand
		for s in [-1, 1]:
			var m: Vector2 = as_ * (-32.0 + i * 5.0) + dwars * 14.0 * s
			for j in range(-3, 4):
				var q: Vector2 = m + dwars * float(j * s)
				img.set_pixel(clampi(roundi(q.x) + 42, 0, 83), clampi(roundi(q.y) + 42, 0, 83), WIT[0])
	Kermis._omlijn(img, 0.7)
	return Art.Plaat.new(img, -42, -42)
