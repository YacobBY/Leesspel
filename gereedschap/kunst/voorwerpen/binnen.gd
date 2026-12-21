# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Huisraad. Wat tegen de muur hoort staat met zijn rug naar de rechter achterwand (z = 0) en kijkt naar linksonder; geef
## "draai": 1 in p voor de linker muur. Een stoel kijkt naar rechtsonder. Voetpunt in het midden.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const PROEF := [["stoel", {"draai": 3}], ["tafel", {"kleed": Palet.ROZE}], ["schatkist", {"beeld": 2}], ["schatkist", {"beeld": 1}], ["kachel", {"beeld": 1, "draai": 1}], ["rietmand", {"met": "appels"}], ["rietmand", {"met": "brood"}],
	["lijst", {"wat": "berg"}], ["lijst", {"wat": "vis"}], ["lijst", {"wat": "schip"}], ["staande_klok", {"beeld": 1, "draai": 1}], ["boekenkast", {"draai": 1}], ["gordijn", {"open": true}], ["kleed", {"rond": true, "b": 26}], ["luik", {"open": true}], ["wereldbol", {"beeld": 2}]]
const HOUT: Array = Palet.HOUT
const INKT := Color("#5B4A55")

static func tabel() -> Dictionary:
	return {"stoel": stoel, "krukje": krukje, "tafel": tafel, "tafel_rond": tafel_rond, "leunstoel": leunstoel, "kachel": kachel, "boekenkast": boekenkast,
		"boekenstapel": boekenstapel, "schatkist": schatkist, "meelzak": meelzak, "rietmand": rietmand, "staande_klok": staande_klok,
		"staande_spiegel": staande_spiegel, "lijst": lijst, "kleed": kleed, "gereedschapsbord": gereedschapsbord, "klusbank": klusbank,
		"bezem": bezem, "hark": hark, "wereldbol": wereldbol, "gordijn": gordijn, "hanglamp": hanglamp, "luik": luik, "potten": potten}

static func stoel(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", HOUT.slice(1))
	for q in [[-5, -5], [4, -5], [-5, 4], [4, 4]]: Vorm.bx(v, q[0], 0, q[1], 2, 8, 2, r[2])
	Vorm.bx(v, -5, 8, -5, 11, 2, 11, r[1])
	Vorm.bx(v, -4, 10, -4, 9, 1, 9, p.get("kussen", Palet.ROOD[1]))
	for z in [-5, 4]: Vorm.bx(v, -5, 10, z, 2, 13, 2, r[2])
	for y in [13, 19]: Vorm.bx(v, -5, y, -3, 1, 3, 7, r[1])
	return v

static func krukje(p := {}) -> Array:
	var v: Array = []
	for q in [[-4, -3], [3, -3], [0, 4]]: Vorm.tak(v, Vector3(q[0] * 1.2, 0, q[1] * 1.2), Vector3(q[0] * 0.6, 8, q[1] * 0.6), 0.6, HOUT[4])
	Vorm.cil(v, 0, 8, 0, 5.4, 2, p.get("kleur", HOUT[1]))
	return v

## Tafel. b (langs x), d (langs z), hoog, kleed (een rij uit Palet: een tafelkleed erover).
static func tafel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 26)
	var d: int = p.get("d", 18)
	var h: int = p.get("hoog", 12)
	for x in [-b / 2 + 1, b / 2 - 3]:
		for z in [-d / 2 + 1, d / 2 - 3]: Vorm.bx(v, x, 0, z, 2, h - 2, 2, HOUT[4])
	Vorm.bx(v, -b / 2, h - 2, -d / 2, b, 2, d, HOUT[2])
	for z in range(-d / 2, d / 2, 5): Vorm.verf(v, -b, b, h - 1, h - 1, z, z, HOUT[3])
	if p.has("kleed"):
		var r: Array = p["kleed"]
		for x in range(-b / 2 - 1, b / 2 + 1):
			for z in range(-d / 2 - 1, d / 2 + 1):
				var ruit := (posmod(x, 6) < 3) != (posmod(z, 6) < 3)
				v.append({"x": x, "y": h, "z": z, "k": r[1] if ruit else Palet.WITHOUT[0]})
				if x == b / 2 or z == d / 2:
					for y in 4 + ((x + z + 60) / 3) % 2: v.append({"x": x, "y": h - 1 - y, "z": z, "k": r[2] if y == 3 else r[1]})
	return v

static func tafel_rond(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("straal", 11.0)
	Vorm.cil(v, 0, 0, 0, 5.0, 1, HOUT[4])
	Vorm.cil(v, 0, 1, 0, 1.6, 10, HOUT[4])
	Vorm.cil(v, 0, 11, 0, r, 2, HOUT[2])
	for q in v:
		if q["y"] == 12 and Vector2(q["x"], q["z"]).length() > r - 1.2: q["k"] = HOUT[1]
	return v

## Dikke stoel om in te lezen. rij.
static func leunstoel(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.MINT)
	for q in [[-7, -8], [6, -8], [-7, 7], [6, 7]]: Vorm.bx(v, q[0], 0, q[1], 2, 2, 2, HOUT[4])
	Vorm.ell(v, 0, 6, 0, 9.0, 4.4, 9.4, r[3], {"e": 3.6, "ymin": 2})
	Vorm.ell(v, 2, 10, 0, 7.4, 2.4, 6.4, r[1], {"e": 3.4})
	Vorm.ell(v, -6, 15, 0, 3.4, 9.4, 9.0, r[2], {"e": 3.2, "ymin": 4})
	for z in [-8, 8]: Vorm.ell(v, 1, 11, z, 8.0, 4.4, 2.6, r[2], {"e": 3.0, "ymin": 3})
	for q in [[18, -4], [18, 0], [18, 4], [14, -2], [14, 2]]: Vorm.oog(v, q[0], q[1], 1, r[4])
	return v

## Potkachel met een pijp. beeld 0..2 (het vuur), uit (true), pijp (hoog, 26).
static func kachel(p := {}) -> Array:
	var v: Array = []
	var g: Array = Palet.STEEN
	var b: int = p.get("beeld", 0)
	for q in [[-6, -5], [4, -5], [-6, 4], [4, 4]]: Vorm.bx(v, q[0], 0, q[1], 2, 3, 2, g[5])
	Vorm.ell(v, 0, 11, 0, 8.2, 9.4, 7.4, g[4], {"e": 4.0, "ymin": 3})
	Vorm.bx(v, -8, 18, -7, 17, 2, 15, g[5])
	Vorm.bx(v, -5, 5, 7, 11, 11, 1, g[5])
	for x in range(-3, 5):
		for y in range(8, 14):
			var k: Color = Color("#6B4A48")
			if not p.get("uit", false):
				var top: int = 10 + [2, 3, 1, 3, 2, 3, 1, 2][(x + 3 + b * 3) % 8]
				k = Palet.LICHT if y < top - 2 else (Palet.VUUR if y < top else Color("#A85F4E"))
			v.append({"x": x, "y": y, "z": 8, "k": k})
	Vorm.bx(v, 7, 10, 8, 2, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, -2, 5, 8, 6, 1, 1, g[3])
	Vorm.cil(v, 1, 20, -2, 2.4, p.get("pijp", 26), g[4])
	for y in [24, 34]: Vorm.cil(v, 1, y, -2, 3.0, 1, g[5])
	Vorm.cil(v, -4, 20, 2, 2.6, 4, Palet.BLAUW[2])
	Vorm.bx(v, -8, 22, 2, 2, 1, 1, Palet.BLAUW[3])
	Vorm.cil(v, -4, 24, 2, 1.4, 1, Palet.BLAUW[1])
	return v

## Hoge boekenkast. b (24), planken (4), zaad.
static func boekenkast(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 26)
	var n: int = p.get("planken", 4)
	var zaad: int = p.get("zaad", 1)
	var hoog := n * 10 + 3
	Vorm.bx(v, -b / 2, 0, -4, b, hoog, 1, HOUT[5])
	for x in [-b / 2, b / 2 - 1]: Vorm.bx(v, x, 0, -4, 1, hoog, 9, HOUT[3])
	Vorm.bx(v, -b / 2 - 1, hoog, -5, b + 2, 2, 11, HOUT[2])
	Vorm.bx(v, -b / 2, 0, -4, b, 2, 9, HOUT[3])
	var kl := [Palet.ROOD[2], Palet.BLAUW[3], Palet.GEEL[2], Palet.MINT[3], Palet.LILA[2], Palet.ROZE[2], Palet.HERFST[2], Palet.BLAUW[1]]
	for i in n:
		var y := 2 + i * 10
		if i: Vorm.bx(v, -b / 2 + 1, y - 1, -3, b - 2, 1, 8, HOUT[2])
		var x := -b / 2 + 1
		var nr := 0
		while x < b / 2 - 2:
			var r := Ruis.heel(i * 13 + nr, 3, zaad)
			nr += 1
			var br := mini(1 + r % 3, b / 2 - 1 - x)
			if r / 8 % 7 == 0:
				x += 2
				continue
			var h := 5 + r / 16 % 4
			var k: Color = kl[r / 64 % 8]
			Vorm.bx(v, x, y, -3, br, h, 6, k)
			if br > 1: Vorm.verf(v, x, x + br - 1, y + h - 2, y + h - 2, 2, 2, Palet.GEEL[0])
			x += br
	return v

static func boekenstapel(p := {}) -> Array:
	var v: Array = []
	var kl := [Palet.BLAUW[3], Palet.ROOD[2], Palet.GEEL[2], Palet.MINT[3], Palet.LILA[2]]
	for i in int(p.get("n", 4)):
		var o := [0, 1, -1, 1, 0][i] as int
		Vorm.bx(v, -5 + o, i * 3, -4 - o, 11, 3, 8, kl[i % 5])
		Vorm.verf(v, -4 + o, 9, i * 3 + 1, i * 3 + 1, -4 - o, 3 - o, Palet.WITHOUT[0])
		Vorm.verf(v, -5 + o, 9, i * 3 + 1, i * 3 + 1, 3 - o, 3 - o, kl[i % 5])
	return v

## Kist met beslag. beeld 0 dicht, 1 op een kier, 2 open. leeg (true: geen goud en stenen).
static func schatkist(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("beeld", 0)
	Vorm.bx(v, -10, 0, -6, 20, 9, 13, HOUT[3])
	for y in [3, 6]: Vorm.verf(v, -10, 9, y, y, -6, 6, HOUT[4])
	if b:
		v = v.filter(func(q): return q["y"] < 7 or q["x"] in [-10, 9] or q["z"] in [-6, 6])
		Vorm.verf(v, -9, 8, 6, 6, -5, 5, Color("#6B4F48"))
		if not p.get("leeg", false):
			for i in 40:
				var x := -8 + Ruis.heel(i, 1, 3) % 16
				var z := -4 + Ruis.heel(i, 2, 3) % 9
				Vorm.bx(v, x, 7, z, 2, 1 + int(absi(x) < 5 and absi(z) < 3), 1, Palet.GEEL[1 + i % 3])
			for q in [[-4, 1, Palet.ROZE[2]], [3, -1, Palet.BLAUW[2]], [0, 3, Palet.MINT[2]], [6, 2, Palet.ROOD[2]]]: Vorm.bx(v, q[0], 9 if absi(q[0]) < 5 else 8, q[1], 2, 2, 2, q[2])
	var dek: Array = []
	for x in range(-10, 10):
		for y in 7:
			for z in range(-6, 7):
				if Vector2(z / 6.6, y / 6.4).length() > 1.0: continue
				if b and Vector2(z / 5.4, y / 5.2).length() < 1.0 and x > -10 and x < 9: continue
				dek.append({"x": x, "y": y, "z": z, "k": HOUT[2 if y != 3 else 3]})
	for q in dek:
		if q["x"] in [-7, -6, 5, 6]: q["k"] = Palet.GEEL[3]
	var h: float = [0.0, 0.35, 1.45][b]
	var al := {}
	for q in dek:
		# scharnier achter bovenaan: (y 9, z -6)
		var w := Vector2(q["z"] + 6, q["y"]).rotated(h)
		var c := Vector3i(q["x"], 9 + roundi(w.y), -6 + roundi(w.x))
		if al.has(c): continue
		al[c] = true
		v.append({"x": c.x, "y": c.y, "z": c.z, "k": q["k"]})
	for x in [-7, -6, 5, 6]: Vorm.verf(v, x, x, 0, 8, -6, 6, Palet.GEEL[3])
	if b == 0: Vorm.bx(v, -2, 6, 7, 4, 5, 1, Palet.GEEL[2])
	else: Vorm.bx(v, -2, 4, 7, 4, 4, 1, Palet.GEEL[2])
	Vorm.bx(v, -1, 7 if b == 0 else 5, 8, 1, 2, 1, INKT)
	return v

## Zak meel of graan. open (true), rij.
static func meelzak(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.ZAND)
	Vorm.ell(v, 0, 5.4, 0, 6.8, 7.8, 6.0, r[2], {"e": 2.7, "ymin": 0})
	Vorm.spikkel(v, 0, [r[1], r[3]], 0.12, 2)
	if p.get("open", false):
		v = v.filter(func(q): return q["y"] < 12)
		for q in v:
			if q["y"] == 11: q["k"] = Palet.WITHOUT[0] if Vector2(q["x"], q["z"]).length() < 4.4 else r[1]
	else:
		Vorm.cil(v, 0, 13, 0, 2.4, 3, Palet.ROOD[2])
		Vorm.cil(v, 0, 16, 0, 3.0, 1, r[2])
		Vorm.cil(v, 0, 17, 0, 4.2, 2, r[1])
		Vorm.cil(v, 0, 18, 0, 2.4, 1, r[3])
	# een aar op de voorkant
	for q in [[3, 0], [4, 0], [5, 0], [6, 0], [7, 0], [8, 0], [5, 1], [5, -1], [7, 1], [7, -1], [6, 2], [6, -2], [8, 2], [8, -2], [9, 0]]: Vorm.oog(v, q[0], q[1], 1, Palet.GEEL[4])
	return v

## Rieten mand met een hengsel. met ("" "appels" "brood" "bloemen" "eieren").
static func rietmand(p := {}) -> Array:
	var v: Array = []
	for y in 8:
		var r := 5.6 + y * 0.32
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > r or (d < r - 1.5 and y > 0): continue
				var k: Color = HOUT[1] if y == 7 else (HOUT[2] if (int(Vector2(x, z).angle() * 6.0 + 20) + y / 2) % 2 else HOUT[3])
				v.append({"x": x, "y": y, "z": z, "k": k})
	var met: String = p.get("met", "")
	if met != "": Vorm.cil(v, 0, 5, 0, 6.2, 1, HOUT[4])
	match met:
		"appels":
			for q in [[-3, -3], [2, -4], [4, 1], [-1, 1], [-4, 2], [1, 4]]: Vorm.ell(v, q[0], 7.6, q[1], 2.5, 2.5, 2.5, Palet.ROOD[1 if q[0] > 1 else 2])
		"eieren":
			for q in [[-3, -3], [2, -4], [4, 1], [-1, 1], [-4, 2], [1, 4]]: Vorm.ell(v, q[0], 7, q[1], 2.0, 2.5, 2.0, Palet.PLEISTER[0 if q[0] > 0 else 1])
		"brood":
			for z in [-4, 1, 5]:
				var n := v.size()
				Vorm.ell(v, 1 - absi(z) / 3, 9, z, 6.4 - absi(z) * 0.3, 2.8, 2.5, Palet.GEEL[4])
				for i in range(n, v.size()):
					if v[i]["y"] >= 10 and posmod(v[i]["x"] + v[i]["z"], 4) == 0: v[i]["k"] = Palet.PLEISTER[0]
		"bloemen":
			for i in 11:
				var x := roundi(cos(i * 2.4) * (1.0 + i * 0.42))
				var z := roundi(sin(i * 2.4) * (1.0 + i * 0.42))
				var y := 11 - i / 3
				Vorm.bx(v, x, 5, z, 1, y - 5, 1, Palet.GRAS[4])
				Vorm.bx(v, x - 1, y, z - 1, 3, 1, 3, [Palet.ROZE[2], Palet.GEEL[1], Palet.LILA[2]][i % 3])
				Vorm.bx(v, x, y + 1, z, 1, 1, 1, Palet.GEEL[2])
	for i in 40:
		var h := PI * i / 39.0
		Vorm.bx(v, 0, 6 + roundi(sin(h) * 11.0), roundi(cos(h) * 7.4), 2, 1, 1, HOUT[2 if i % 4 < 2 else 3])
	return v

## Staande klok. beeld 0..1 (de slinger), rij.
static func staande_klok(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("beeld", 0)
	Vorm.bx(v, -7, 0, -4, 14, 5, 9, HOUT[4])
	Vorm.bx(v, -5, 5, -3, 10, 24, 7, HOUT[3])
	Vorm.bx(v, -7, 29, -4, 14, 15, 9, HOUT[3])
	Vorm.bx(v, -8, 44, -5, 16, 2, 11, HOUT[4])
	for x in range(-6, 6): Vorm.bx(v, x, 46, -3, 1, int(4.0 * sin(PI * (x + 6.5) / 12.0)), 6, HOUT[3])
	for x in range(-6, 6):
		for y in range(-6, 6):
			var d := Vector2(x + 0.5, y + 0.5).length()
			if d < 5.8: v.append({"x": x, "y": 36 + y, "z": 5, "k": Palet.GEEL[3] if d > 4.7 else Palet.WITHOUT[0]})
	Vorm.verf(v, 0, 0, 36, 39, 5, 5, INKT)
	Vorm.verf(v, 0, 2, 36, 36, 5, 5, INKT)
	Vorm.bx(v, -3, 8, 4, 6, 19, 1, Color("#5F473D"))
	for y in 13: Vorm.bx(v, roundi((12 - y) * (0.16 if b else -0.16)) + (0 if b else -1), 12 + y, 5, 1, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, 1 if b else -3, 10, 5, 2, 3, 1, Palet.GEEL[2])
	return v

## Ovale spiegel op poten. rij (de lijst).
static func staande_spiegel(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.GEEL.slice(1))
	for x in range(-9, 10):
		for y in range(-14, 15):
			var d := Vector2(x / 9.0, y / 14.0).length()
			if d > 1.02: continue
			var glans := posmod(x - y, 11) in [2, 3, 6]
			v.append({"x": x, "y": 19 + y, "z": 0, "k": r[2] if d > 0.80 else (Color("#EAF7F8") if glans else Color("#C6E4EC"))})
			if d > 0.80: v.append({"x": x, "y": 19 + y, "z": 1, "k": r[1] if y > 0 else r[2]})
	for x in [-10, 9]:
		Vorm.bx(v, x, 2, -1, 2, 20, 2, HOUT[4])
		Vorm.bx(v, x, 22, -1, 2, 2, 2, Palet.GEEL[2])
		Vorm.bx(v, x, 0, -6, 2, 2, 12, HOUT[4])
	return v

## Schilderij voor aan de muur (ver: true, y: 20). wat ("zee" "berg" "vis" "schip" "poot" "bloem"), rij (de lijst).
static func lijst(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.GEEL.slice(1))
	const B := 20
	const H := 15
	Vorm.bx(v, -B / 2, 0, 0, B, H, 1, r[2])
	for x in range(1, B - 1):
		for y in range(1, H - 1):
			var k: Color
			var c := Vector2(x - 9.5, y - 7.0)
			match p.get("wat", "zee"):
				"berg":
					k = Palet.LUCHT.ochtend[3]
					if y < 11 - absi(x - 7) * 1.1: k = Palet.SNEEUW[0] if y > 7 else Palet.LILA[3]
					if y < 8 - absi(x - 14) * 0.9: k = Palet.LILA[2]
					if y < 3: k = Palet.GRAS[3]
				"vis":
					k = Palet.WATER[2 if (y + x / 5) % 4 else 1]
					if Vector2(c.x / 6.0, c.y / 3.6).length() < 1.0 or (c.x < -4 and absf(c.y) < -c.x - 4 and c.x > -9): k = Palet.HERFST[2] if x % 4 else Palet.HERFST[1]
					if x == 13 and y == 8: k = INKT
				"schip":
					k = Palet.LUCHT.dag[4]
					if y < 4: k = Palet.ZEE[3 if (x + y) % 5 else 1]
					elif y < 6 and x > 4 + (5 - y) and x < 16 - (5 - y): k = Palet.ROOD[3]
					elif x == 10 and y < 13: k = HOUT[4]
					elif x > 10 and x < 11 + (13 - y) * 0.8: k = Color.WHITE
					elif x < 10 and x > 9 - (12 - y) * 0.6 and y < 12: k = Palet.GEEL[1]
				"poot":
					k = Palet.ROZE[0]
					if Vector2(c.x / 3.6, (c.y + 2) / 2.8).length() < 1.0: k = Palet.ROZE[3]
					for q in [[-5, 1], [-2, 4], [2, 4], [5, 1]]:
						if Vector2(c.x - q[0], (c.y - q[1]) * 0.8).length() < 1.5: k = Palet.ROZE[3]
				"bloem":
					k = Palet.MINT[0]
					if absf(c.x) < 1 and y < 7: k = Palet.LOOF[4]
					if Vector2(c.x, c.y - 1.5).length() < 4.4 and cos(Vector2(c.x, c.y - 1.5).angle() * 6.0) > -0.5: k = Palet.ROZE[2]
					if Vector2(c.x, c.y - 1.5).length() < 1.6: k = Palet.GEEL[2]
				_:
					k = Palet.LUCHT.avond[5 if y < 9 else 4]
					if Vector2(c.x - 2, c.y - 1).length() < 3.4: k = Palet.GEEL[1]
					if y < 7: k = Palet.ZEE[3 if (x + y * 3) % 7 > 1 else 1]
					if y < 6 and absi(x - 11) < 2 and y % 2: k = Palet.GEEL[1]
			v.append({"x": x - B / 2, "y": y, "z": 0, "k": k})
	for x in [-B / 2, B / 2 - 1]: Vorm.bx(v, x, 0, 1, 1, H, 1, r[1])
	for y in [0, H - 1]: Vorm.bx(v, -B / 2, y, 1, B, 1, 1, r[1 if y else 3])
	return v

## Plat kleed: zet het met "ver": true, dan staat alles erop. b, d, rond (true: b is de doorsnee), rij (kleur), patroon ("rand" "streep" "ruit").
static func kleed(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 34)
	var d: int = p.get("d", 24)
	var r: Array = p.get("rij", Palet.ROOD)
	var pat: String = p.get("patroon", "rand")
	if p.get("rond", false):
		for x in range(-b / 2, b / 2 + 1):
			for z in range(-b / 2, b / 2 + 1):
				var a := Vector2(x, z).length()
				if a > b / 2.0: continue
				v.append({"x": x, "y": 0, "z": z, "k": [r[1], Palet.PLEISTER[0], r[2], Palet.PLEISTER[1]][int((b / 2.0 - a) / 2.6) % 4]})
		return v
	for x in b:
		for z in d:
			var rand := mini(mini(x, b - 1 - x), mini(z, d - 1 - z))
			var k: Color = r[1]
			if pat == "streep": k = [r[1], Palet.PLEISTER[0], r[2], Palet.GEEL[1]][x / 3 % 4]
			elif pat == "ruit": k = r[1] if (absi(x - b / 2) + absi(z - d / 2)) / 4 % 2 else r[2]
			elif rand == 2: k = Palet.GEEL[1]
			elif rand > 4 and (absi(x - b / 2) + absi(z - d / 2)) % 9 < 2: k = Palet.PLEISTER[0]
			if rand < 2 and pat != "streep": k = r[3]
			v.append({"x": x - b / 2, "y": 0, "z": z - d / 2, "k": k})
	for z in range(0, d, 2):
		for x in [-b / 2 - 1, b - b / 2]: v.append({"x": x, "y": 0, "z": z - d / 2, "k": Palet.PLEISTER[0]})
	return v

## Bord met gereedschap voor aan de muur (ver: true, y: 18).
static func gereedschapsbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -16, 0, 0, 32, 19, 1, HOUT[2])
	for x in [-16, 15]: Vorm.bx(v, x, 0, 0, 1, 19, 2, HOUT[4])
	for y in [0, 18]: Vorm.bx(v, -16, y, 0, 32, 1, 2, HOUT[4])
	# hamer
	Vorm.bx(v, -11, 3, 1, 2, 9, 1, Palet.ROOD[2])
	Vorm.bx(v, -13, 12, 1, 6, 3, 2, Palet.STEEN[2])
	# zaag
	for x in 9: Vorm.bx(v, -5 + x, 9 - x / 3, 1, 1, 4 - x / 4 + x / 3, 1, Palet.STEEN[1 + x % 2])
	Vorm.bx(v, -5, 12, 1, 4, 4, 2, HOUT[4])
	# tang en schroevendraaier
	for q in [[6, 4], [9, 4]]: Vorm.bx(v, q[0], q[1], 1, 1, 6, 1, Palet.BLAUW[3])
	Vorm.bx(v, 6, 10, 1, 4, 2, 1, Palet.STEEN[3])
	for q in [6, 9]: Vorm.bx(v, q, 12, 1, 1, 3, 1, Palet.STEEN[3])
	Vorm.bx(v, 12, 3, 1, 1, 6, 1, Palet.STEEN[1])
	Vorm.bx(v, 12, 9, 1, 2, 5, 1, Palet.GEEL[3])
	return v

## Werkbank met een bankschroef, een plank en krullen.
static func klusbank(_p := {}) -> Array:
	var v: Array = []
	for x in [-15, 12]:
		for z in [-7, 4]: Vorm.bx(v, x, 0, z, 3, 12, 3, HOUT[4])
	Vorm.bx(v, -13, 3, -6, 26, 1, 12, HOUT[3])
	Vorm.bx(v, -16, 12, -8, 32, 3, 16, HOUT[2])
	for z in [-3, 2]: Vorm.verf(v, -16, 15, 14, 14, z, z, HOUT[3])
	Vorm.bx(v, 7, 12, 8, 6, 5, 3, Palet.STEEN[3])
	Vorm.bx(v, 9, 13, 11, 2, 2, 3, Palet.STEEN[2])
	Vorm.bx(v, 7, 12, 13, 6, 1, 1, Palet.STEEN[1])
	Vorm.bx(v, -13, 15, -4, 17, 1, 6, HOUT[0])
	Vorm.bx(v, -6, 16, -3, 7, 3, 3, HOUT[4])
	Vorm.bx(v, -4, 19, -2, 2, 2, 1, HOUT[5])
	for q in [[-14, 4], [-10, 5], [6, -2], [9, 1], [1, 5]]: Vorm.bx(v, q[0], 15, q[1], 2, 1, 1, HOUT[0])
	Vorm.bx(v, -9, 4, -4, 10, 6, 8, Palet.ROOD[2])
	Vorm.verf(v, -9, 0, 8, 8, -4, 3, Palet.ROOD[1])
	return v

## Bezem, leunt naar achteren.
static func bezem(_p := {}) -> Array:
	var v: Array = []
	for y in 26: Vorm.bx(v, 0, 8 + y, 3 - y / 6, 1, 1, 1, HOUT[2])
	Vorm.bx(v, -3, 7, 2, 7, 2, 3, Palet.ROOD[2])
	for y in 7: Vorm.bx(v, -3 - (6 - y) / 3, y, 3 - (0 if y > 3 else 1), 7 + (6 - y) / 3 * 2, 1, 2, Palet.GEEL[2 + y % 2])
	return v

static func hark(_p := {}) -> Array:
	var v: Array = []
	for y in 28: Vorm.bx(v, 0, y, 3 - y / 6, 1, 1, 1, HOUT[2])
	Vorm.bx(v, -5, 28, -2, 11, 2, 1, Palet.STEEN[3])
	for x in range(-5, 6, 2): Vorm.bx(v, x, 28, -1, 1, 1, 3, Palet.STEEN[2])
	return v

## Wereldbol op een voet. beeld 0..3 (hij draait).
static func wereldbol(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 4.4, 1, HOUT[4])
	Vorm.cil(v, 0, 1, 0, 1.4, 4, HOUT[4])
	var n := v.size()
	Vorm.ell(v, 0, 11, 0, 6.2, 6.2, 6.2, Palet.WATER[4])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var a := (Vector2(q["x"], q["z"]).angle() + PI + b * TAU / 4.0 + 2.4) / TAU
		if Ruis.wolk(fposmod(a, 1.0) * 24.0, q["y"] * 1.0, 6.0, 5) > 0.49: q["k"] = Palet.GRAS[2 if q["y"] % 5 else 3]
		if q["y"] >= 16: q["k"] = Palet.WITHOUT[0]
	Vorm.bx(v, 0, 17, 0, 1, 2, 1, Palet.GEEL[3])
	for i in 22:
		var h := -PI / 2 + PI * i / 21.0
		Vorm.bx(v, roundi(-cos(h) * 7.4), 11 + roundi(sin(h) * 7.4), 0, 1, 1, 1, Palet.GEEL[3])
	return v

## Gordijn aan een roe voor aan de muur (ver: true). b, hoog, rij, open (true: opzij geschoven).
static func gordijn(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("b", 28)
	var h: int = p.get("hoog", 30)
	var r: Array = p.get("rij", Palet.ROOD)
	Vorm.bx(v, -b / 2 - 2, h, 1, b + 4, 1, 1, Palet.GEEL[3])
	for x in [-b / 2 - 3, b / 2 + 2]: Vorm.bx(v, x, h - 1, 0, 1, 3, 3, Palet.GEEL[2])
	for x in b:
		if p.get("open", false) and x > 6 and x < b - 7: continue
		var golf := roundi(sin(x * 1.25) * 0.9) + 1
		for y in h: v.append({"x": x - b / 2, "y": y, "z": golf, "k": Palet.GEEL[2] if y == 2 else (r[2] if golf > 0 else r[3])})
	return v

## Hangende lamp: het voetpunt is de onderkant (geef "y" mee). aan (true), snoer (hoog).
static func hanglamp(p := {}) -> Array:
	var v: Array = []
	var r: Array = p.get("rij", Palet.ROOD)
	Vorm.ell(v, 0, 2, 0, 2.2, 2.2, 2.2, Palet.LICHT if p.get("aan", true) else Palet.STEEN[1])
	for y in 7: Vorm.cil(v, 0, 2 + y, 0, 7.4 - y * 0.95, 1, r[2 if y else 1])
	Vorm.bx(v, 0, 9, 0, 1, p.get("snoer", 20), 1, Palet.STEEN[4])
	return v

## Luik in de vloer. open (true): je ziet een trapje naar beneden.
static func luik(p := {}) -> Array:
	var v: Array = []
	if p.get("open", false):
		Vorm.bx(v, -9, 0, -8, 18, 1, 17, HOUT[4])
		Vorm.verf(v, -8, 7, 0, 0, -7, 7, Color("#5A4540"))
		for z in [-2, 3]: Vorm.verf(v, -6, 5, 0, 0, z, z + 1, HOUT[3])
		for x in 18:
			for y in 16: v.append({"x": x - 9, "y": 1 + y, "z": -9 - y / 6, "k": HOUT[3] if x % 5 == 4 else (HOUT[4] if y in [3, 12] else HOUT[2])})
		Vorm.bx(v, -2, 13, -10, 4, 1, 1, Palet.STEEN[3])
	else:
		for x in 18:
			for z in 17: v.append({"x": x - 9, "y": 0, "z": z - 8, "k": HOUT[3] if x % 5 == 4 else (HOUT[4] if z in [3, 13] else HOUT[2])})
		Vorm.bx(v, -2, 1, 5, 5, 1, 1, Palet.STEEN[3])
	return v

## Plank met potten voor aan de muur (ver: true, y: 24).
static func potten(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -13, 0, 0, 26, 1, 7, HOUT[2])
	for x in [-10, 8]: Vorm.bx(v, x, -3, 0, 2, 3, 3, HOUT[4])
	var kl := [Palet.ROOD[1], Palet.GEEL[2], Palet.LILA[2], Palet.MINT[2]]
	for i in 4:
		var x := -9 + i * 6
		var h := [7, 6, 8, 6][(i + int(p.get("zaad", 1)) - 1) % 4] as int
		Vorm.cil(v, x, 1, 3, 2.4, h, kl[(i + int(p.get("zaad", 1)) - 1) % 4])
		Vorm.verf(v, x - 3, x + 3, h - 1, h, 0, 9, Color("#DDF1F0"))
		Vorm.cil(v, x, h + 1, 3, 2.0, 1, HOUT[4])
		Vorm.verf(v, x - 1, x + 1, 2, 3, 5, 6, Palet.WITHOUT[0])
	return v
