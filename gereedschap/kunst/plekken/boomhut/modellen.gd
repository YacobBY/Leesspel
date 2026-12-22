# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de boomhut: het huis met de omgekeerde boot als dak, de boom, de hangbrug, en alles van de klikgrapjes.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const TOUW := [Color("#EBD3A4"), Color("#D3B384"), Color("#B08F68")]
const BAST := [Color("#C9A184"), Color("#B48A6C"), Color("#9C7459"), Color("#83604F"), Color("#6B4E45")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["vlag", "molentje", "uil", "vlieger_lach", "vlinder", "zwerm", "dwarrel"]

static func tabel() -> Dictionary:
	return {"huis_boot": huis_boot, "huisdeur": huisdeur, "oude_boom": oude_boom, "kruin": kruin, "blad_boven": blad_boven, "buurboom": buurboom, "hangbrug": hangbrug,
		"touwleuning": touwleuning, "touwladder": touwladder, "vlag": vlag, "pijp": pijp, "molentje": molentje, "uil": uil, "vlieger_lach": vlieger_lach,
		"mand": mand, "bloembak": bloembak, "blik": blik, "katrol": katrol, "kijker": kijker, "nest": nest, "vlinder": vlinder, "zwerm": zwerm, "molen_ver": molen_ver, "potlicht": potlicht, "dwarrel": dwarrel}

# ------------------------------------------------------------------ het huis

## De halve breedte van de boot op plek t (0 = boeg, 1 = spiegel) en op hoogte j (0 = boord, 1 = kiel).
static func _romp(t: float, j: float) -> float:
	return 15.5 * pow(clampf(t / 0.62, 0.0, 1.0), 0.62) * (1.0 - 0.14 * pow(maxf(0.0, t - 0.6) / 0.4, 2.0)) * pow(maxf(0.0, 1.0 - pow(j, 2.3)), 0.5)

## Houten huis van 27 x 34, met een omgekeerde rode roeiboot als dak. Boeg naar rechtsachter, spiegel naar linksvoor.
static func huis_boot(_p := {}) -> Array:
	var v: Array = []
	var hoog := 26
	# muren: staande planken, om en om van tint en niet even breed
	for y in hoog:
		for z in 34: v.append({"x": 26, "y": y, "z": z, "k": _wand(z, y, 3)})
		for x in 27: v.append({"x": x, "y": y, "z": 33, "k": _wand(x, y, 8)})
	# hoekpalen en balken
	for q in [[25, 32], [25, 0], [0, 32]]: Vorm.bx(v, q[0], 0, q[1], 3, hoog, 3, Palet.HOUT[4])
	Vorm.bx(v, 27, 0, 0, 1, 2, 34, Palet.HOUT[4])
	Vorm.bx(v, 0, 0, 34, 27, 2, 1, Palet.HOUT[4])
	# de deur: rond van boven, mintgroen, met een kozijn; ernaast hoog een piepklein deurtje voor een vogel
	_deur(v, 27, 9, 14, 22)
	_rondje(v, 27, 28.0, 15.0, 2.8, Palet.WITHOUT[1], Palet.MINT[4])
	Vorm.bx(v, 28, 14, 28, 1, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, 27, 10, 28, 4, 1, 1, Palet.HOUT[1])
	# raam in de schaduwkant, met blauwe luiken
	for x in range(8, 19):
		for y in range(9, 20):
			var rand := x == 8 or x == 18 or y == 9 or y == 19 or x == 13 or y == 14
			v.append({"x": x, "y": y, "z": 34, "k": Palet.WITHOUT[1] if rand else Palet.LICHT})
	for x0 in [3, 19]:
		for x in 5:
			for y in range(8, 21): v.append({"x": x0 + x, "y": y, "z": 34, "k": Palet.BLAUW[3] if y % 3 == 0 else Palet.BLAUW[2]})
	# het dak: een roeiboot op zijn kop
	var z0 := -9
	var lang := 51
	for i in lang:
		var t := (i + 0.5) / lang
		var h := 14.0 + 2.5 * pow(1.0 - t, 2.0)
		var y0 := hoog - 1 - roundi(3.0 * pow(1.0 - t, 3.0))
		for j in ceili(h):
			var w := _romp(t, j / h)
			var w2 := _romp(t, (j + 1.0) / h) if j + 1 < h else -1.0
			for x in range(ceili(13 - w), floori(13 + w) + 1):
				var af := absf(x - 13)
				if af < w - 1.6 and af < w2 - 0.2 and i > 1 and i < lang - 2: continue
				var c: Color
				if j < 2: c = Palet.WITHOUT[0 if j == 1 else 1]
				else:
					var baan := (j - 2) / 3
					c = Palet.ROOD[1] if baan % 2 == 0 else Palet.ROOD[2]
					if (j - 2) % 3 == 0: c = Palet.ROOD[3]
					if Ruis.punt(i / 9 + baan * 7, baan, 5) < 0.16: c = c.lerp(Palet.ROOD[0], 0.55)
				# een lap van oud hout op een lek
				if x > 13 and i in range(12, 21) and j in range(6, 11): c = Palet.HOUT[4] if i in [12, 20] or j in [6, 10] else (Palet.HOUT[1] if j < 8 else Palet.HOUT[2])
				if i == lang - 1: c = Palet.HOUT[3] if j % 4 == 0 else Palet.HOUT[2]
				v.append({"x": x, "y": y0 + j, "z": z0 + i, "k": c})
		# de kiel is de nok
		var top := y0 + ceili(h)
		Vorm.bx(v, 12, top - 1, z0 + i, 2, 2 if i > 3 else 3, 1, Palet.WITHOUT[0] if i % 9 else Palet.WITHOUT[2])
	# het roer steekt nu omhoog, met ijzeren banden
	for y in range(27, 50):
		var br := 3 if y < 38 else 3 + mini(4, (y - 37) / 2)
		for z in range(42, 42 + br): v.append({"x": 13, "y": y, "z": z, "k": Palet.STEEN[4] if y in [30, 36] else (Palet.WITHOUT[0] if y > 46 else Palet.BLAUW[3])})
	# de naam van de boot, op zijn kop: twee streepjes
	Vorm.bx(v, 3, 31, 42, 7, 3, 1, Palet.WITHOUT[1])
	Vorm.bx(v, 17, 31, 42, 6, 3, 1, Palet.WITHOUT[1])
	Vorm.verf(v, 4, 8, 32, 32, 42, 42, Palet.HOUT[4])
	Vorm.verf(v, 18, 19, 32, 32, 42, 42, Palet.HOUT[4])
	Vorm.verf(v, 21, 21, 32, 32, 42, 42, Palet.HOUT[4])
	# de balk waar de vlag aan hangt
	Vorm.bx(v, 27, 24, -21, 2, 2, 22, Palet.HOUT[4])
	Vorm.bx(v, 27, 26, -21, 2, 1, 1, Palet.HOUT[1])
	return v

static func _wand(a: int, y: int, zaad: int) -> Color:
	var rest := posmod(a, 17)
	var nr := a / 17 * 3
	for b: int in [6, 5, 6]:
		if rest < b: break
		rest -= b
		nr += 1
	if rest == 0: return Palet.HOUT[5]
	var c: Color = Palet.HOUT[2].lerp(Palet.HOUT[3], 0.2 + 0.7 * Ruis.punt(nr, 1, zaad))
	if Ruis.punt(rest + nr * 9, y >> 2, zaad) < 0.12: return c.lerp(Palet.HOUT[4], 0.5)
	return c

static func _deur(v: Array, x: int, z0: int, breed: int, hoog: int) -> void:
	var mid := z0 + (breed - 1) / 2.0
	var r := breed / 2.0
	for z in range(z0 - 2, z0 + breed + 2):
		for y in range(0, hoog + 3):
			var d := Vector2(z - mid, y - (hoog - r)).length() if y > hoog - r else absf(z - mid)
			if d > r + 1.6: continue
			if d > r - 0.2: v.append({"x": x + 1, "y": y, "z": z, "k": Palet.WITHOUT[1]})
			else:
				var k: Color = Palet.MINT[3] if int(z - z0) % 4 else Palet.MINT[4]
				v.append({"x": x, "y": y, "z": z, "k": k})
	# een rond ruitje, net een patrijspoort
	for z in range(-3, 4):
		for y in range(-3, 4):
			var d := Vector2(z, y).length()
			if d < 3.3: v.append({"x": x, "y": hoog - 8 + y, "z": roundi(mid) + z, "k": Palet.LICHT if d < 2.3 else Palet.WITHOUT[0]})
	Vorm.bx(v, x + 1, 9, z0 + 2, 1, 2, 2, Palet.GEEL[3])

## De deur van het huis, over de geverfde deur heen. 0 dicht (een pixel: de deur zelf zit in het huis), 1 op een kier met twee oogjes, 2 open: het
## jongste lid van de bende, met zijn sjaaltje, 3 hij piept.
static func huisdeur(p := {}):
	var k := int(p.get("beeld", 0))
	if k == 0:
		var niets := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		niets.set_pixel(0, 0, Palet.MINT[3])
		return Art.Plaat.new(niets, 27 * 2 - 16 * 2, 27 + 16 - 20)
	var v: Array = []
	_deur(v, 27, 9, 14, 22)
	var donker: Color = Palet.HOUT[6]
	for q in v:
		if q["x"] != 27 and q["k"] != Palet.GEEL[3]: continue
		q["x"] = 27
		if q["z"] < (11 if k > 1 else 17): q["k"] = Palet.MINT[4] if q["z"] % 4 else Palet.MINT[5]        # de deur draait naar binnen
		else: q["k"] = donker
	var kozijn := v.filter(func(q: Dictionary) -> bool: return q["k"] == Palet.WITHOUT[1])
	if k == 1:
		for z in [18, 21]: Vorm.bx(v, 27, 8, z, 1, 2, 1, Palet.WITHOUT[0])
		return v
	var n := v.size()
	Vorm.ell(v, 27, 6, 16, 2.2, 6.0, 4.6, Palet.GEEL[1], {"e": 2.4, "ymin": 0})
	Vorm.ell(v, 28, 12, 16, 2.6, 3.8, 4.2, Palet.GEEL[2], {"e": 2.6})
	Vorm.verf(v, 28, 32, 7, 8, 10, 22, Palet.ROOD[1])
	for z in [14, 18]: Vorm.oog(v, 12, z, 2, OOG, n)
	Vorm.bx(v, 30, 11, 15, 2, 1 if k == 2 else 2, 3, Palet.HERFST[2])
	if k == 3:
		Vorm.verf(v, 31, 31, 11, 11, 16, 16, Palet.ROOD[3])
		for z in [10, 21]: Vorm.bx(v, 28, 8, z, 1, 3, 2, Palet.GEEL[2])
	v.append_array(kozijn)
	return v

static func _rondje(v: Array, x: int, z: float, y: float, r: float, rand: Color, glas: Color) -> void:
	for a in range(floori(z - r - 1), ceili(z + r + 1) + 1):
		for b in range(floori(y - r - 1), ceili(y + r + 1) + 1):
			var d := Vector2(a - z, b - y).length()
			if d <= r + 1.0: v.append({"x": x, "y": b, "z": a, "k": rand if d > r - 0.4 else glas})

# ------------------------------------------------------------------ de boom

static func _schors(q: Dictionary, cx: float, cz: float, zaad: int) -> Color:
	var hoek := atan2(q["z"] - cz, q["x"] - cx) * 9.0
	var n := Ruis.vlek(hoek + 40.0 + sin(q["y"] * 0.11) * 1.2, q["y"] * 0.12 + 50.0, 2.0, zaad)
	return BAST[1] if n > 0.72 else (BAST[2] if n > 0.40 else (BAST[3] if n > 0.22 else BAST[4]))

## De oude boom die dwars door het huis groeit: stam en de dikke tak boven het platform. Voetpunt = het midden van de stam.
static func oude_boom(_p := {}) -> Array:
	var v: Array = []
	for y in range(20, 104):
		var r := 8.6 - (y - 20) * 0.022 + (Ruis.vlek(y, 3.0, 20.0, 4) - 0.5) * 1.0
		if y > 92: r -= (y - 92) * 0.3
		var mx := sin(y * 0.05) * 1.6
		for x in range(-12, 13):
			for z in range(-12, 13):
				var hoek := atan2(z, x)
				var rr := r + sin(hoek * 5.0) * 0.9
				var d := Vector2(x - mx, z + mx).length()
				if d > rr or d < rr - 2.4: continue
				var q := {"x": x, "y": y, "z": z, "k": BAST[2]}
				q["k"] = _schors(q, mx, -mx, 3)
				v.append(q)
	# de knoest waar de uil in woont, aan de kant die je ziet
	for q in v:
		var u: float = (q["x"] - q["z"]) * 0.7071
		if q["x"] + q["z"] < 4: continue
		var d := Vector2((u - 0.4) / 5.4, (q["y"] - 62.0) / 6.6).length()
		if d < 1.0: q["k"] = Color("#4E3B39")
		elif d < 1.36: q["k"] = BAST[0]
	_tak(v, [[4, -4, 72], [16, -16, 79], [30, -32, 82], [46, -46, 80]], 5.0, 1.8)
	_tak(v, [[30, -32, 82], [36, -30, 88], [44, -34, 95]], 2.2, 1.2)
	_tak(v, [[-3, 4, 78], [-12, 13, 88], [-22, 22, 92]], 4.4, 2.0)
	return v

static func _tak(v: Array, punten: Array, r0: float, r1: float) -> void:
	var n := punten.size() - 1
	var al := {}
	for i in n:
		var a := Vector3(punten[i][0], punten[i][2], punten[i][1])
		var b := Vector3(punten[i + 1][0], punten[i + 1][2], punten[i + 1][1])
		var stap := ceili(a.distance_to(b))
		for s in stap + 1:
			var t := (i + float(s) / stap) / n
			var p := a.lerp(b, float(s) / stap)
			var r := lerpf(r0, r1, t)
			for x in range(floori(p.x - r), ceili(p.x + r) + 1):
				for y in range(floori(p.y - r), ceili(p.y + r) + 1):
					for z in range(floori(p.z - r), ceili(p.z + r) + 1):
						var k := Vector3i(x, y, z)
						if al.has(k) or Vector3(k).distance_to(p) > r + 0.2: continue
						al[k] = true
						var nerf := Ruis.vlek(x - z + 200.0, y * 3.0 + 60.0, 6.0, 6)
						v.append({"x": x, "y": y, "z": z, "k": BAST[1] if nerf > 0.62 else (BAST[2] if nerf > 0.36 else BAST[3])})

## Een boomkruin van boven gezien, voor de zee van bomen onder de hut. maat, zaad, kleur ("groen" "geel" "blauw").
static func kruin(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = {"groen": Palet.LOOF, "geel": Palet.WILG, "blauw": Palet.NAALD, "mos": Palet.MOS, "roze": Palet.BLOESEM}[p.get("kleur", "groen")]
	for i in 5:
		var h := i * 1.35 + zaad
		var af := 0.0 if i == 0 else 6.5
		var r := 9.5 if i == 0 else 5.6 + Ruis.punt(i, 2, zaad) * 2.0
		Vorm.loof(v, cos(h) * af * m, (4.0 if i == 0 else Ruis.punt(i, 3, zaad) * 3.0 - 1.0) * m, sin(h) * af * m, r * m, r * 0.82 * m, r * m, rij, {"zaad": zaad * 7 + i, "ruw": 0.45})
	return v

## Bladerbollen van onze eigen boom, boven in beeld. bollen = [[x, y, z, r], ...].
static func blad_boven(p := {}) -> Array:
	var v: Array = []
	var i := 0
	for q: Array in p.get("bollen", []):
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[3] * 0.72, q[3], Palet.LOOF, {"zaad": int(p.get("zaad", 1)) + i, "ruw": 0.5, "licht": p.get("licht", -0.06)})
		i += 1
	return v

## De boom aan de overkant van de hangbrug. van, tot (voxels hoog): het stuk onder het platform wordt apart getekend.
static func buurboom(p := {}) -> Array:
	var v: Array = []
	for y in range(int(p.get("van", 0)), int(p.get("tot", 84))):
		var r := 5.2 - y * 0.012
		for x in range(-9, 10):
			for z in range(-9, 10):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.0: continue
				var q := {"x": x, "y": y, "z": z, "k": BAST[2]}
				q["k"] = _schors(q, 0, 0, 9)
				v.append(q)
	return v

# ------------------------------------------------------------------ touw en hout

## Hangbrug langs z, van z = 0 naar achteren (-z). Plankjes met kieren aan twee touwen. lang; deel "achter" of "voor" (de leuning aan de voorkant).
static func hangbrug(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 40)
	var voor: bool = p.get("deel", "") == "voor"
	for i in lang:
		var z := -i
		if not voor:
			if i % 5 != 4:
				var c: Color = Palet.HOUT[1] if Ruis.heel(i / 5, 1, 4) % 3 else Palet.HOUT[2]
				Vorm.bx(v, -6, -1, z, 12, 1, 1, c)
			Vorm.bx(v, -5, -2, z, 1, 1, 1, TOUW[2])
			Vorm.bx(v, 5, -2, z, 1, 1, 1, TOUW[2])
		var x := 6 if voor else -7
		# de leuning zakt door tussen de palen
		var t := float(i) / lang
		var y := 13 - roundi(4.0 * sin(PI * t))
		Vorm.bx(v, x, y, z, 1, 1, 1, TOUW[0])
		if i % 8 == 5: Vorm.bx(v, x, 0, z, 1, y, 1, TOUW[2])
	var x := 6 if voor else -8
	for z in [0, -lang]:
		Vorm.bx(v, x, -2, z, 2, 18, 2, Palet.HOUT[4])
		Vorm.bx(v, x, 16, z, 2, 1, 2, Palet.HOUT[1])
	return v

## Paaltjes met een slap touw ertussen. punten = [[x, z], ...], hoog.
static func touwleuning(p := {}) -> Array:
	var v: Array = []
	var hoog: int = p.get("hoog", 13)
	var punten: Array = p.get("punten", [[0, 0], [16, 0]])
	for i in punten.size():
		var q: Array = punten[i]
		Vorm.bx(v, q[0], -2, q[1], 2, hoog + 2, 2, Palet.HOUT[4])
		Vorm.bx(v, q[0], hoog, q[1], 2, 1, 2, Palet.HOUT[1])
		Vorm.bx(v, q[0], hoog - 3, q[1], 2, 1, 2, TOUW[0])
		if i == 0: continue
		var a: Array = punten[i - 1]
		var n := maxi(absi(q[0] - a[0]), absi(q[1] - a[1]))
		for s in range(1, n):
			var t := float(s) / n
			Vorm.bx(v, roundi(lerpf(a[0], q[0], t)), hoog - 3 - roundi(3.4 * sin(PI * t)), roundi(lerpf(a[1], q[1], t)), 1, 1, 1, TOUW[1] if s % 3 else TOUW[0])
	return v

## Touwladder die langs x over de rand hangt: twee paaltjes en sporten naar beneden. lang.
static func touwladder(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 40)
	for x in [-6, 5]:
		Vorm.bx(v, x, 0, -3, 2, 15, 2, Palet.HOUT[4])
		Vorm.bx(v, x, 15, -3, 2, 1, 2, Palet.HOUT[1])
		Vorm.bx(v, x, 9, -3, 2, 2, 2, TOUW[0])
		Vorm.tak(v, Vector3(x, 9, -1), Vector3(x, 0, 1), 0.0, TOUW[0])
		for y in lang: Vorm.bx(v, x, -y, 1, 1, 1, 1, TOUW[0] if y % 3 else TOUW[2])
	Vorm.bx(v, 7, 13, -3, 3, 1, 1, Palet.STEEN[4])
	for y in range(5, lang, 7): Vorm.bx(v, -7, -y, 1, 15, 2, 2, Palet.HOUT[2] if y % 14 == 5 else Palet.HOUT[3])
	return v

## De vlag van de Vliegers, langs z aan een balk. beeld 0 = slap, 1..3 = wappert.
static func vlag(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var b := 17
	var h := 25
	for z in b:
		for y in h:
			var golf := 0
			if k == 0: golf = [0, 0, 0, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, -1, -1, 0, 0][z] if y > 3 else 0
			else: golf = roundi(sin((y * 0.42) + k * TAU / 3.0) * (y / 9.0)) + roundi(y * 0.18)
			if y == h - 1 and z in [2, 3, 8, 9, 14, 15]: continue
			var c: Color = Palet.WITHOUT[0]
			if y == 0 or y >= h - 2 or z == 0 or z == b - 1: c = Palet.BLAUW[2]
			# het teken van de bende: een vlieger in vier kleuren met een staartje (net zo een hangt er in de boom op de bosrand)
			var d := absi(z - 8)
			var half: int = [-1, -1, 0, 1, 2, 3, 4, 5, 5, 4, 4, 3, 2, 2, 1, 0][y] if y < 16 else -1
			if d <= half:
				if y < 8: c = Palet.GEEL[2] if z < 8 else Palet.ROOD[2]          # z loopt hier van rechts naar links
				else: c = Palet.BLAUW[2] if z < 8 else Palet.GEEL[2]
				if d == half: c = c.lerp(Palet.HOUT[6], 0.72)
			if [z, y] in [[8, 16], [8, 18]]: c = Palet.HOUT[5]
			elif [z, y] in [[7, 17], [8, 17], [9, 17]]: c = Palet.ROZE[3]
			# daaronder een regel tekst
			if y == 21 and z > 2 and z < b - 3 and z % 5 != 1: c = Palet.HOUT[5]
			v.append({"x": golf, "y": -y, "z": -z, "k": c})
	return v

## Rol op een poot: het wiel van de katrol, plat gezien.
static func katrol(_p := {}) -> Art.Plaat:
	return Teken.vel(["..nn..", "..nn..", ".nssn.", "nsSSsn", "nsSSsn", ".nssn."], {"n": Palet.STEEN[5], "s": Palet.STEEN[2], "S": Palet.STEEN[4]}, -3, -5)

# ------------------------------------------------------------------ op het platform

## Verrekijker op een poot, kijkt het dal in (-z, dus naar rechtsachter).
static func kijker(_p := {}) -> Array:
	var v: Array = []
	for q in [[4, 4], [-5, 2], [1, -6]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(0, 11, 0), 0.0, Palet.HOUT[4])
	Vorm.bx(v, -1, 10, -1, 3, 4, 3, Palet.GEEL[4])
	for i in 16:
		var r := 1.2 if i < 4 else (1.9 if i < 10 else 2.4)
		var z := 6 - i
		var y := 14.0 + i * 0.24
		var c: Color = Palet.MINT[4] if i < 4 else Palet.MINT[3]
		if i in [0, 4, 10, 14, 15]: c = Palet.GEEL[2]
		for x in range(-3, 4):
			for dy in range(-3, 4):
				if Vector2(x, dy).length() <= r + 0.2: v.append({"x": x, "y": roundi(y) + dy, "z": z, "k": c})
	return v

## Een groot nest met een kussen: hier slaapt de baas.
static func nest(_p := {}) -> Array:
	var v: Array = []
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := Vector2(x, z).length()
			if d > 8.6: continue
			var h := 1 if d < 5.4 else (4 if d < 7.6 else 3)
			for y in h: v.append({"x": x, "y": y, "z": z, "k": [Palet.HOUT[1], Palet.HOUT[3], Palet.HOUT[2], Palet.HOUT[4]][Ruis.heel(x + y * 3, z >> 1, 5) % 4]})
	Vorm.ell(v, 0, 2, 0, 4.6, 2.0, 4.2, Palet.MINT[1], {"e": 2.8, "ymin": 1})
	for i in 7:
		var h := i * 0.9
		Vorm.tak(v, Vector3(cos(h) * 7, 3, sin(h) * 7), Vector3(cos(h + 0.5) * 9.5, 4 + i % 2, sin(h + 0.5) * 9.5), 0.0, Palet.HOUT[3])
	return v

# ------------------------------------------------------------------ klikgrapjes

## De kachelpijp op het dak. Of is het een kijkbuis? 0 pijp, 1 schuift omhoog, 2 klapt open en kijkt, 3 kijkt de andere kant op, 4 knippert.
static func pijp(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var h: int = [8, 15, 15, 15, 15][k]
	Vorm.cil(v, 0, 0, 0, 2.4, 1, Palet.STEEN[4])
	Vorm.cil(v, 0, 0, 0, 1.4, h, Palet.STEEN[4])
	Vorm.verf(v, -3, 3, 4, 4, -3, 3, Palet.STEEN[2])
	if k < 2:
		# een puntig hoedje van koper, met een kier eronder
		Vorm.cil(v, 0, h, 0, 0.4, 2, Palet.STEEN[5])
		for i in 4: Vorm.cil(v, 0, h + 2 + i, 0, [3.6, 2.6, 1.6, 0.4][i], 1, Palet.GEEL[4] if i != 0 else Palet.GEEL[3])
		return v
	var naar_x := k != 3
	for i in range(-2, 6):
		for a in range(-3, 4):
			for b in range(-3, 4):
				var d := Vector2(a, b).length()
				if d > 3.2: continue
				var c: Color = Palet.GEEL[3] if i == 4 else Palet.STEEN[4]
				if i == 5:
					if d > 2.6: c = Palet.GEEL[3]
					elif k == 4: c = Palet.STEEN[2] if b != 0 else OOG
					else: c = OOG if a in [0, 1] and b in [0, 1] else Palet.WITHOUT[0]
				v.append({"x": i if naar_x else a, "y": h + 2 + b, "z": a if naar_x else i, "k": c})
	return v

## Het windmolentje op de boeg. 0 stil, 1 een achtste slag, 2 en 3 suist, 4 en 5 vliegt (zonder stok).
static func molentje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(33, 46, false, Image.FORMAT_RGBA8)
	var c := Vector2(16, 14)
	if k < 4:
		for y in range(15, 45):
			for x in 2: img.set_pixel(16 + x, y, Palet.HOUT[1] if x else Palet.HOUT[3])
			img.set_pixel(15, y, Palet.HOUT[5])
			img.set_pixel(18, y, Palet.HOUT[5])
	var kl := [[Palet.ROOD[1], Palet.ROOD[2]], [Palet.GEEL[1], Palet.GEEL[2]], [Palet.BLAUW[1], Palet.BLAUW[2]], [Palet.WITHOUT[0], Palet.WITHOUT[2]]]
	var draai: float = [0.35, 0.35 + PI / 4.0, 0.0, 0.0, 0.0, 0.0][k]
	var wit := func(x: int, y: int) -> Color:
		var q := Vector2(x, y) - c
		var d := q.length()
		if d > 14.2: return Color(0, 0, 0, 0)
		if d < 2.0: return Palet.GEEL[3]
		if k > 1:
			# een draaiende schijf: ringen van kleur met veegjes
			if d > 13.4: return Color(0, 0, 0, 0)
			var ring := int(d / 3.6)
			var veeg := fposmod(q.angle() * 1.3 + d * 0.12 + (k % 2) * 1.6, 1.7) < 0.5
			return kl[ring % 4][0 if veeg else 1]
		var hoek := fposmod(q.angle() + draai, TAU)
		var nr := int(hoek / (PI / 2.0))
		var u := (hoek - nr * PI / 2.0) / (PI / 2.0)
		# elk blad is een gevouwen punt: vol aan de ene kant, weg aan de andere
		if d > 14.0 * (1.0 - 0.72 * u) + 1.0: return Color(0, 0, 0, 0)
		return kl[nr][0 if u < 0.42 else 1]
	for y in 30:
		for x in 33:
			var q: Color = wit.call(x, y)
			if q.a > 0.5: img.set_pixel(x, y, q)
	return Art.Plaat.new(_rand(img), -17, -45)

## Zet een donkere rand van een pixel om een getekend plaatje, net als bij de voxels.
static func _rand(img: Image) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := img.get_pixelv(q)
				if c.a > 0.5:
					uit.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58))
					break
	return uit

## Een ovaal in een plaatje.
static func _bol(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(maxi(0, floori(cy - ry)), mini(img.get_height(), ceili(cy + ry) + 1)):
		for x in range(maxi(0, floori(cx - rx)), mini(img.get_width(), ceili(cx + rx) + 1)):
			if Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0: img.set_pixel(x, y, c)

static func _punten(img: Image, l: Array, c: Color) -> void:
	for q in l: if q[0] >= 0 and q[1] >= 0 and q[0] < img.get_width() and q[1] < img.get_height(): img.set_pixel(q[0], q[1], c)

## Voxels achter, dan een getekende bewoner (midden op px, onderkant op py ten opzichte van het voetpunt), dan voxels ervoor.
static func _erin(achter: Array, wie: Image, px: int, py: int, voor: Array) -> Art.Plaat:
	var a := Art.bak(achter)
	var c := Art.bak(voor)
	var vak := Rect2i(a.dx, a.dy, a.img.get_width(), a.img.get_height()).merge(Rect2i(c.dx, c.dy, c.img.get_width(), c.img.get_height()))
	var w := Rect2i(px - wie.get_width() / 2, py - wie.get_height(), wie.get_width(), wie.get_height())
	vak = vak.merge(w)
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	img.blend_rect(a.img, Rect2i(Vector2i.ZERO, a.img.get_size()), Vector2i(a.dx, a.dy) - vak.position)
	img.blend_rect(wie, Rect2i(Vector2i.ZERO, wie.get_size()), w.position - vak.position)
	img.blend_rect(c.img, Rect2i(Vector2i.ZERO, c.img.get_size()), Vector2i(c.dx, c.dy) - vak.position)
	return Art.Plaat.new(img, vak.position.x, vak.position.y)

const UIL := {"b": Color("#C9A184"), "B": Color("#9C7459"), "c": Color("#F9EAD2"), "C": Color("#C4A78E"), "o": Color("#FBD673"), "w": Color("#FFFDF6")}

## De uil in de knoest. 0 slaapt, 1 slaapt (ademt in), 2 een oog open, 3 wakker, 4 kop opzij, 5 kop achterstevoren.
static func uil(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(22, 25, false, Image.FORMAT_RGBA8)
	var om := 1 if k == 1 else 0
	var bol := func(cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
		for y in 25:
			for x in 22:
				if Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0: img.set_pixel(x, y, c)
	# lijf
	bol.call(11, 19 - om * 0.5, 8.0 + om * 0.5, 7.5, UIL.B)
	bol.call(11, 20 - om * 0.5, 5.4 + om * 0.5, 6.5, UIL.c)
	for q in [[8, 17], [12, 17], [10, 19], [14, 19], [8, 21], [12, 21]]: if q[1] < 25: img.set_pixel(q[0], q[1] - om, UIL.C)
	# kop met oorpluimen
	var y0 := 1 + om
	bol.call(11, 8.6 + om, 8.6, 6.6, UIL.b)
	for q in [[3, 0], [3, 1], [4, 1], [4, 2], [5, 2], [3, 2], [3, 3], [4, 3], [18, 0], [18, 1], [17, 1], [17, 2], [16, 2], [18, 2], [18, 3], [17, 3]]: img.set_pixel(q[0], q[1] + y0, UIL.B)
	if k == 5:
		for q in [[6, 6], [10, 5], [14, 6], [8, 9], [12, 9], [16, 9], [6, 11], [10, 12], [14, 11]]: img.set_pixelv(Vector2i(q[0], q[1]), UIL.B)
	else:
		var s := 3 if k == 4 else 0
		for i in 2:
			var cx := 7.2 + i * 7.6 + s
			if k == 4: cx -= i * 1.6
			bol.call(cx, 9.0 + om, 3.9, 4.0, UIL.c)
			var open := k in [3, 4] or (k == 2 and i == 1)
			if open:
				bol.call(cx, 8.8 + om, 2.6, 2.7, UIL.o)
				bol.call(cx + (0.6 if k == 4 else 0.0), 8.8 + om, 1.5, 1.6, OOG)
				img.set_pixel(int(cx), 7 + om, UIL.w)
			else:
				for x in 5: img.set_pixel(int(cx) - 2 + x, 9 + om + (1 if x in [1, 2, 3] else 0), OOG)
		for q in [[10, 10], [11, 10], [10, 11], [11, 11], [10, 12]]: img.set_pixel(q[0] + s, q[1] + om, UIL.o)
	return Art.Plaat.new(_rand(img), -11, -20)

## De vlieger in de tak, met een gezicht. 0 lacht, 1 staart opzij, 2 knijpt de ogen dicht, 3 schatert.
static func vlieger_lach(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(44, 74, false, Image.FORMAT_RGBA8)
	var top := Vector2(22, 2)
	var mid := 17.0
	var onder := 44.0
	for y in range(2, 45):
		var half := (y - 2) / (mid - 2) * 15.0 if y <= mid else (onder - y) / (onder - mid) * 15.0
		for x in range(ceili(top.x - half), floori(top.x + half) + 1):
			var links := x < 22
			var boven := y <= mid
			var c: Color = (Palet.GEEL[1] if links else Palet.GEEL[2]) if boven else (Palet.GEEL[2] if links else Palet.GEEL[1])
			if absf(x - top.x) > half - 2.4: c = Palet.ROOD[1] if (boven == links) else Palet.ROOD[2]
			img.set_pixel(x, y, c)
	var zet := func(l: Array, c: Color) -> void: for q in l: img.set_pixel(q[0], q[1], c)
	# gezicht
	if k < 2:
		for x in [16, 26]: zet.call([[x, 16], [x + 1, 16], [x, 17], [x + 1, 17], [x, 18], [x + 1, 18]], OOG)
	else:
		for x in [15, 26]: zet.call([[x, 18], [x + 1, 17], [x + 2, 17], [x + 3, 18]], OOG)
	zet.call([[13, 20], [14, 20], [13, 21], [14, 21], [29, 20], [30, 20], [29, 21], [30, 21]], Palet.ROZE[2])
	if k == 3:
		for y in range(21, 28):
			var w := 6 - maxi(0, y - 23) * 1.2
			for x in range(ceili(22 - w), floori(22 + w)): img.set_pixel(x, y, Palet.ROOD[4] if y < 25 else Palet.ROZE[3])
	else: zet.call([[17, 21], [18, 22], [19, 23], [20, 23], [21, 23], [22, 23], [23, 23], [24, 22], [25, 21]], OOG)
	# staart met strikken
	var sl: float = [0.0, 1.3, 2.6, 3.9][k]
	for y in range(44, 72):
		var t := (y - 44) / 28.0
		var x := roundi(22 + sin(y * 0.24 + sl) * 4.5 * t)
		img.set_pixel(x, y, Palet.HOUT[4])
		if y in [51, 59, 67]:
			var kl: Color = [Palet.BLAUW[2], Palet.ROZE[3], Palet.MINT[3]][(y - 51) / 8]
			for d in [[-3, -1], [-3, 0], [-3, 1], [-2, 0], [-1, 0], [1, 0], [2, 0], [3, -1], [3, 0], [3, 1], [-2, 1], [2, 1], [-2, -1], [2, -1]]: img.set_pixel(x + d[0], y + d[1], kl)
	var uit := Image.create_empty(44, 82, false, Image.FORMAT_RGBA8)
	for y in 10: uit.set_pixel(22, y, Palet.WITHOUT[2])
	uit.blend_rect(_rand(img), Rect2i(0, 0, 44, 74), Vector2i(0, 8))
	return Art.Plaat.new(uit, -22, -8)

## De mand aan de katrol. De plaat loopt van de tak (y = 0) tot de mand. opzij = px, laag = px lager, in = "" "laars" "staart" "eekhoorn" "zwaai".
static func mand(p := {}) -> Art.Plaat:
	var opzij: int = p["opzij"] if p.has("opzij") else [0, 1, 0, -1][int(p.get("beeld", 0)) % 4]
	var laag: int = p.get("laag", 0)
	var touw: int = int(p.get("touw", 230)) + laag
	var v: Array = []
	for y in 9:
		var r := 4.6 + y * 0.24
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r + 0.2: continue
				if d < r - 1.4 and y != 0 and y != 5: continue
				if d < r - 1.4: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[4]})
				else: v.append({"x": x, "y": y, "z": z, "k": TOUW[0] if y == 8 else ([Palet.HOUT[1], Palet.HOUT[3], Palet.HOUT[2]][(x - z + y * 2 + 60) % 3])})
	var wie := str(p.get("in", ""))
	if wie == "laars":
		Vorm.bx(v, -2, 6, -2, 4, 9, 4, Palet.ROOD[2])
		Vorm.bx(v, -2, 14, -2, 4, 1, 4, Palet.WITHOUT[0])
		Vorm.bx(v, 2, 6, -2, 3, 4, 4, Palet.ROOD[2])
	var pl: Art.Plaat
	if wie in ["staart", "eekhoorn", "zwaai"]:
		var voorkant := v.filter(func(q): return q["x"] + q["z"] > 2 and Vector2(q["x"], q["z"]).length() > 3.0 + q["y"] * 0.24)
		pl = _erin(v, _eekhoorn(["staart", "eekhoorn", "zwaai"].find(wie)), 0, -6, voorkant)
	else: pl = Art.bak(v)
	var x0 := -pl.dx
	var boven := Art.scherm(0, 0, 21).y as float
	var img := Image.create_empty(pl.img.get_width() + 4, touw + pl.dy + pl.img.get_height(), false, Image.FORMAT_RGBA8)
	var my := touw + int(boven)
	# het hengsel: twee touwen naar een knoop
	var hengsel := func(sx: int) -> void:
		for i in 25:
			var x := x0 + 2 + opzij + roundi(sx * i / 24.0 * 17.0)
			var y := my + roundi(i / 24.0 * 25.0)
			for d in [[0, 0, TOUW[0]], [1, 0, TOUW[1]], [0, 1, TOUW[1]], [1, 1, TOUW[2]]]: img.set_pixel(x + d[0], y + d[1], d[2])
	hengsel.call(-1)
	hengsel.call(1)
	img = _rand(img)
	for y in range(0, my + 2):
		var x := x0 + 2 + roundi(opzij * float(y) / my)
		img.set_pixel(x, y, TOUW[0] if (y / 2) % 2 else TOUW[1])
		img.set_pixel(x + 1, y, Palet.HOUT[4])
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(2 + opzij, touw + pl.dy))
	for q in 4: for d in 4: if absi(q * 2 - 3) + absi(d * 2 - 3) < 6: img.set_pixel(x0 + 1 + opzij + q, my - 2 + d, TOUW[0] if d < 2 else TOUW[2])
	# het wiel boven aan de tak
	var wiel := Teken.vel(["....nn....", "....nn....", "...nssn...", "..nssssn..", ".nssSSssn.", "nssSnnSssn", "nssSnnSssn", ".nssSSssn.", "..nssssn..", "...nnnn..."], {"n": Palet.HOUT[6], "s": Palet.GEEL[2], "S": Palet.GEEL[4]})
	img.blend_rect(wiel.img, Rect2i(0, 0, 10, 10), Vector2i(x0 - 2, 0))
	return Art.Plaat.new(img, pl.dx - 2, 0)

## De eekhoorn, van voren getekend. 0 alleen het puntje van de staart, 1 kijkt, 2 lacht en zwaait.
static func _eekhoorn(k: int) -> Image:
	var r: Array = Palet.HERFST
	var img := Image.create_empty(34, 36, false, Image.FORMAT_RGBA8)
	var y := 14 if k == 0 else 0
	# de staart krult achter hem omhoog
	_bol(img, 8.5, 18 + y, 6.0, 12.0, r[3])
	_bol(img, 8.0, 9 + y, 6.6, 7.0, r[2])
	_bol(img, 8.0, 7.5 + y, 4.0, 4.0, r[1])
	if k == 0: return _rand(img)
	# lijf en kop
	_bol(img, 19.5, 29, 7.4, 9.0, r[3])
	_bol(img, 19.5, 31, 4.6, 8.0, Palet.PLEISTER[1])
	for q in [[13, 4], [23, 4]]:
		for j in 6: for i in 4: if j > 0 or i in [1, 2]: img.set_pixel(q[0] + i, q[1] + j, r[4] if i in [1, 2] and j > 2 else r[3])
	_punten(img, [[14, 2], [14, 3], [25, 2], [25, 3]], r[4])
	_bol(img, 19.5, 15.5, 9.0, 7.6, r[3])
	_bol(img, 19.5, 13.0, 6.6, 3.8, r[2])
	_bol(img, 19.5, 19.0, 5.4, 3.8, Palet.PLEISTER[0])
	for x in [13, 24]:
		for j in 4: for i in 3: img.set_pixel(x + i - (0 if x == 13 else 0), 13 + j, OOG)
		img.set_pixel(x, 13, Palet.WITHOUT[0])
		img.set_pixel(x + 1, 13, Palet.WITHOUT[0])
	_punten(img, [[18, 17], [19, 17], [20, 17], [19, 18]], OOG)
	_punten(img, [[11, 18], [12, 18], [27, 18], [26, 18]], Palet.ROZE[2])
	if k == 2:
		for x in range(17, 22): img.set_pixel(x, 20, Palet.ROOD[4])
		_punten(img, [[18, 21], [19, 21], [20, 21]], Palet.ROZE[3])
		_bol(img, 30.0, 17.0, 2.6, 2.8, r[2])
		_bol(img, 28.5, 22.0, 2.2, 4.6, r[3])
	else:
		_punten(img, [[17, 20], [18, 21], [20, 21], [21, 20]], OOG)
		_punten(img, [[19, 20], [19, 21], [19, 22]], Palet.WITHOUT[0])
	return _rand(img)

## De bloembak onder het raam, langs x. 0 stil, 1 scheef, 2 aarde vliegt op, 3 een helm, 4 de mol, 5 de mol zwaait.
static func bloembak(p := {}):
	var v: Array = []
	var voor: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-9, 10):
		for y in 6:
			for z in 7:
				var rand := absi(x) == 9 or z in [0, 6] or y == 0
				if not rand and y != 4: continue
				if y == 5 and not rand: continue
				var q := {"x": x, "y": y, "z": z, "k": Palet.AARDE[4] if not rand else (Palet.WITHOUT[0] if y == 5 else (Palet.BLAUW[2] if y != 2 else Palet.BLAUW[1]))}
				v.append(q)
				if z == 6 or x == 9: voor.append(q)
	if k >= 2: Vorm.ell(v, 0, 4, 3, 4.6, 2.4, 2.6, Palet.AARDE[3], {"e": 2.0, "ymin": 4})
	if k == 2:
		for q in [[-6, 13, 3], [5, 15, 4], [2, 11, 6], [-2, 16, 2]]: Vorm.bx(v, q[0], q[1], q[2], 2, 2, 2, Palet.AARDE[3])
	var scheef: int = [0, 2, -2, 0, 0, 0][k]
	for i in 5:
		if i == 2 and k > 2: continue                       # die staat nu op zijn helm
		if p.has("plant"): _bol_plant(voor if i == 4 else v, [-6, -4, 0, 4, 6][i] + scheef / 2, [3, 2, 4, 2, 4][i], p.plant, i)
		else: _tulp(voor if i == 4 else v, [-7, -4, 0, 4, 7][i], [3, 2, 4, 2, 4][i], [6, 9, 7, 8, 5][i], scheef, [Palet.ROZE, Palet.GEEL, Palet.ROOD, Palet.LILA, Palet.GEEL][i])
	if k < 3: return v + voor
	return _erin(v, _mol(k - 3), -7, 0, voor)

## In plaats van een tulp (jaargetijden.gd): een bolletje asters in de herfst, hulst met bessen in de winter.
static func _bol_plant(v: Array, x: int, z: int, plant: String, i: int) -> void:
	var n := v.size()
	Vorm.ell(v, x, 7 + i % 2, z, 2.9, 2.9, 2.9, Color("#5E8F72"), {"e": 2.2, "ymin": 5})
	for q in v.slice(n):
		var w := Ruis.heel(q["x"] * 3 + q["y"], q["z"] * 5 - q["y"], i)
		if plant == "aster" and w % 5 < 3: q["k"] = [Palet.HERFST[2], Palet.LILA[2], Palet.ROOD[2]][i % 3] if w % 5 else Palet.GEEL[1]
		elif plant == "hulst": q["k"] = Palet.ROOD[2] if w % 6 == 0 else [Color("#4F8068"), Color("#5E9474"), Color("#46735F")][w % 3]

static func _tulp(v: Array, x: int, z: int, hoog: int, scheef: int, kl: Array) -> void:
	for j in hoog: v.append({"x": x + roundi(float(scheef * j) / hoog), "y": 5 + j, "z": z, "k": Palet.GRAS[4]})
	Vorm.bx(v, x - 1, 6, z + 1, 3, 1, 1, Palet.GRAS[3])
	var bx := x + scheef
	Vorm.bx(v, bx - 1, 5 + hoog, z - 1, 3, 2, 3, kl[2])
	for q in [[-1, -1], [1, 1], [-1, 1], [1, -1]]: Vorm.bx(v, bx + q[0], 7 + hoog, z + q[1], 1, 1, 1, kl[1])

## De mol, van voren getekend: een gele helm met een lamp, een bril, en een tulp op zijn hoofd. 0 alleen de helm, 1 kijkt, 2 lacht en zwaait.
static func _mol(k: int) -> Image:
	var img := Image.create_empty(36, 48, false, Image.FORMAT_RGBA8)
	var y := 18 if k == 0 else 0
	var vacht := [Color("#B9B0C2"), Color("#9A90A6"), Color("#807690")]
	if k > 0:
		_bol(img, 17.5, 42, 10.4, 12.0, vacht[1])
		_bol(img, 17.5, 28, 10.8, 10.0, vacht[1])
		_bol(img, 17.5, 34.5, 7.0, 4.8, vacht[0])
		# mollen zien niet veel: een bril met dikke glazen
		for cx: float in [11.5, 23.5]:
			_bol(img, cx, 26.0, 5.0, 5.0, OOG)
			_bol(img, cx, 26.0, 4.0, 4.0, Palet.WITHOUT[0])
			_bol(img, cx + (0.6 if cx < 17 else -0.6), 26.6, 2.0, 2.2, OOG)
			img.set_pixel(int(cx), 25, Palet.WITHOUT[0])
		_punten(img, [[17, 25], [16, 25], [18, 25]], OOG)
		_bol(img, 17.5, 31.6, 3.2, 2.4, Palet.ROZE[3])
		_punten(img, [[16, 30], [17, 30]], Palet.ROZE[1])
		if k == 1: _punten(img, [[14, 36], [15, 37], [16, 37], [17, 37], [18, 37], [19, 37], [20, 36]], OOG)
		else:
			for x in range(14, 21): img.set_pixel(x, 36, Palet.ROOD[4])
			for x in range(15, 20): img.set_pixel(x, 37, Palet.ROZE[3])
	# de helm: een halve bol met een rand
	var helm := Image.create_empty(36, 48, false, Image.FORMAT_RGBA8)
	_bol(helm, 17.5, 19 + y, 11.4, 11.0, Palet.GEEL[2])
	_bol(helm, 13.5, 14 + y, 4.6, 3.0, Palet.GEEL[1])
	img.blend_rect(helm, Rect2i(0, 0, 36, 19 + y), Vector2i.ZERO)
	img.fill_rect(Rect2i(5, 19 + y, 26, 2), Palet.GEEL[4])
	_bol(img, 17.5, 15.0 + y, 3.4, 3.4, Palet.STEEN[4])
	_bol(img, 17.5, 15.0 + y, 2.4, 2.4, Palet.LICHT)
	# de tulp staat er nog op
	img.fill_rect(Rect2i(17, 6 + y, 2, 3), Palet.GRAS[4])
	img.fill_rect(Rect2i(14, 2 + y, 8, 4), Palet.ROOD[2])
	img.fill_rect(Rect2i(15, 3 + y, 3, 3), Palet.ROOD[1])
	_punten(img, [[14, 1 + y], [15, 1 + y], [17, 1 + y], [18, 1 + y], [20, 1 + y], [21, 1 + y]], Palet.ROOD[1])
	if k == 2:
		_bol(img, 32.0, 24.0, 3.2, 3.6, Palet.ROZE[1])
		_bol(img, 29.5, 32.0, 2.8, 6.0, vacht[1])
	return _rand(img)

## Blikje aan de paal van de ladder: de telefoon naar beneden. 0 hangt, 1 trilt, 2 trilt de andere kant op.
static func blik(p := {}) -> Array:
	var v: Array = []
	var s: int = [0, 1, -1][int(p.get("beeld", 0))]
	for y in 7: Vorm.cil(v, s, y + absi(s), 0, 2.5, 1, Palet.STEEN[1] if y in [0, 6] else (Palet.ROZE[2] if y != 3 else Palet.WITHOUT[0]))
	Vorm.bx(v, s, 7 + absi(s), 0, 1, 3, 1, TOUW[0])
	return v

## Een glazen potje met licht erin, aan een touwtje. lang (px).
static func potlicht(p := {}) -> Art.Plaat:
	var lang: int = p.get("lang", 12)
	var img := Image.create_empty(9, lang + 12, false, Image.FORMAT_RGBA8)
	for y in lang: img.set_pixel(4, y, Palet.HOUT[4])
	var pl := Teken.vel(["..hhhhh..", "..HHHHH..", ".nggggGn.", ".nglllGn.", ".nlLLLln.", ".nlLLLln.", ".nglLlGn.", ".nggggGn.", "..nnnnn.."], {"h": Palet.HOUT[2], "H": Palet.HOUT[4], "n": Palet.BLAUW[4], "g": Palet.WATER[1], "G": Palet.WATER[2], "l": Palet.LICHT, "L": Palet.LICHT_D})
	img.blend_rect(pl.img, Rect2i(0, 0, 9, 9), Vector2i(0, lang))
	return Art.Plaat.new(img, -4, 0)

## Een blaadje dat uit de boom dwarrelt, 12 beeldjes; de laatste zijn leeg.
static func dwarrel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(24, 88, false, Image.FORMAT_RGBA8)
	if k < 9:
		var x := 11 + roundi(sin(k * 1.1) * 8.0)
		var y := 3 + k * 9
		var pl := Teken.vel([["gG.", ".gG"], ["ggG"], [".gG", "gG."]][k % 3], {"g": Palet.LOOF[1], "G": Palet.LOOF[3]})
		img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(x, y))
	return Art.Plaat.new(img, -12, -88)

## De molen in de verte.
static func molen_ver(_p := {}) -> Art.Plaat:
	return Teken.vel(["w.....w....", ".w...w.....", "..w.w......", "...wrr.....", "..w.wrr....", ".w.tTTw....", "w..tTT.w...", "...tTT.....", "...tTTT....", "..ttTTT....", "..ttTTT....", "..ttTTT...."], {"t": Palet.PLEISTER[0], "T": Palet.PLEISTER[2], "r": Palet.DAKPAN[2], "w": Palet.HOUT[4]}, -5, -11)

static func vlinder(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Teken.vel(["ooo...ooo", "oyyo.oyyo", "oylyAyloo", ".ooyAyoo.", ".oyoAoyo.", "..oo.oo.."], {}, -4, -5)
	return Teken.vel(["..o...o..", ".oyo.oyo.", ".olyAylo.", "..oyAyo..", "..ooAoo..", "...o.o..."], {}, -4, -5)

## Drie vogels heel ver weg, vleugels op en neer.
static func zwerm(p := {}) -> Art.Plaat:
	var k := {"s": Palet.STEEN[4], "S": Palet.STEEN[5]}
	if int(p.get("beeld", 0)) % 2 == 0: return Teken.vel(["s...s..........", ".sSs.....s...s.", "..........sSs..", "...............", "....s...s......", ".....sSs......."], k, -7, -5)
	return Teken.vel(["...............", ".sSs...........", "s...s.....sSs..", ".........s...s.", ".....sSs.......", "....s...s......"], k, -7, -5)
