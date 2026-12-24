# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het oude kasteel als schouwburg in de open lucht. Van de oude plek komen de troon met het gezicht, de draak, de vlag, het harnas met de bezem en de blauwe
## torendeur (die modellen worden daar geleend); de rest is nieuw: het podium, de zuilen met het doek van Krul, de loge, de stoelen, het voetlicht en de kassa.
## De troon en het publiek kijken langs x: +x is naar rechtsvoor. `dag` in p = de ochtend erna (stand B); anders ligt overal sneeuw.
const Oud := preload("res://plekken/ruine/modellen.gd")
const Vier := preload("res://erbij4/ruine.gd")
const N := preload("res://erbij4/_modellen.gd")
const Slaap := preload("res://slaap/platen.gd")
const Gasten := preload("res://kern/gasten.gd")
const Dier := preload("res://kern/dier.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const STEEN: Array = Palet.STEEN
const HOUT: Array = Palet.HOUT
const ROOD: Array = Palet.ROOD
const WIT: Array = Palet.WITHOUT
const OOG := Color("#4A3F47")

## Hier blijft geen sneeuw op liggen: het leeft, brandt, wappert, of het hangt.
const LEVEND := ["draak", "draak_op", "draak4", "vlag", "torendeur", "doek", "lijn", "licht", "das4", "vlieg4", "droog", "rek4", "bloem", "boterham", "rug_ebbe", "rug_tjilp", "slinger",
	"niets", "sprei", "torenlamp"]

static func tabel() -> Dictionary:
	return {"kantelmuur": kantelmuur, "zuil": zuil, "lijn": lijn, "doek": doek, "loge": loge, "sprei": sprei, "stoel": stoel, "licht": licht, "kassa": kassa,
		"kassabord": kassabord, "troontrede": troontrede, "rug_ebbe": rug_ebbe, "rug_tjilp": rug_tjilp, "slinger": slinger, "niets": N.leeg,
		"troon": Oud.troon, "draak": Oud.draak, "draak_op": Oud.draak_op, "draak4": Vier.draak, "vlag": Oud.vlag, "harnas": Oud.harnas, "torendeur": Oud.torendeur, "torenlamp": Oud.torenlamp,
		"pijlbord": Oud.pijlbord, "troonarm": Vier.troonarm, "rek4": Vier.rek, "droog": Vier.droog, "das4": N.das, "vlieg4": N.vuurvlieg, "bloem": bloem, "boterham": boterham}

# ------------------------------------------------------------------ de muur

## De muur van het kasteel, met kantelen, langs z (of met kant 1 langs x). p: lang, hoog, zaad, kant, klimop: [[begin, dik], ...].
static func kantelmuur(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 40)
	var hoog: int = p.get("hoog", 22)
	var zaad: int = p.get("zaad", 1)
	var langs_x: bool = p.get("kant", 0) == 1
	for a in lang:
		var tand := posmod(a + int(p.get("schuif", 0)), 12) < 7
		var top := hoog + (6 if tand else 0)
		if Ruis.punt(floori((a + int(p.get("schuif", 0))) / 12.0), 5, zaad) < 0.22: top -= 4
		for d in 4:
			for y in top:
				if d < 3 and y < top - 2 and y < hoog - 1 and a > 0 and a < lang - 1: continue
				var k := Oud._muur(a, y, zaad)
				if y >= top - 1: k = Palet.ROTS[0].lerp(STEEN[0], 0.5)
				elif y == hoog - 2 and d == 3: k = Palet.ROTS[2].lerp(STEEN[3], 0.4)
				v.append({"x": a, "y": y, "z": d, "k": k} if langs_x else {"x": d, "y": y, "z": a, "k": k})
	for s: Array in p.get("klimop", []):
		var m: float = s[0]
		var r: float = s[1]
		Oud._klimop(v, [[[m, 0, r], [m + 1.5, hoog * 0.45, r * 0.8], [m - 1.0, hoog * 0.9, r * 1.2]], [[m, hoog * 0.6, r * 0.7], [m + 7, hoog * 0.8, r * 0.6]]],
			(func(a: int, y: int, l: int) -> Vector3i: return Vector3i(a, y, 4 + l)) if langs_x else (func(a: int, y: int, l: int) -> Vector3i: return Vector3i(4 + l, y, a)), zaad + 3,
			func(a: int, y: int) -> bool: return a >= 0 and a < lang and y < hoog + 3)
	return v

# ------------------------------------------------------------------ de zuilen, de lijn en het doek

const LIJN_Y := 43                 ## zo hoog hangt de waslijn aan een zuil, boven het podium
const SPAN := 66.0                 ## van zuil tot zuil

## Hoe hoog de lijn hangt, `t` voxels van de zuil af.
static func lijnhoogte(t: float) -> int: return roundi(LIJN_Y - 5.0 * sin(PI * clampf(t / SPAN, 0.0, 1.0)))

static func zuil(_p := {}) -> Array:
	var v: Array = []
	for q: Array in [[0, 2, 5], [2, 1, 4]]: Vorm.bx(v, -q[2], q[0], -q[2], q[2] * 2 + 1, q[1], q[2] * 2 + 1, STEEN[1])
	for y in range(3, 45):
		var r := 3.3 if posmod(y, 11) != 3 else 3.6
		for x in range(-4, 5):
			for z in range(-4, 5):
				if Vector2(x, z).length() > r: continue
				var k: Color = STEEN[1] if posmod(x * 2 + z, 3) else STEEN[2]
				if posmod(y, 11) == 3: k = STEEN[3]
				elif posmod(y, 11) == 2: k = STEEN[0]
				v.append({"x": x, "y": y, "z": z, "k": k})
	Vorm.bx(v, -4, 45, -4, 9, 1, 9, STEEN[2])
	Vorm.bx(v, -4, 46, -4, 9, 1, 9, STEEN[0])
	Vorm.ell(v, 0, 49.5, 0, 3.6, 3.4, 3.6, Palet.GEEL[2], {"e": 2.2})
	return v

## De waslijn van de ene zuil naar de andere. Het voetpunt is de rechter zuil; hij loopt naar +z.
static func lijn(_p := {}) -> Array:
	var v: Array = []
	for z in range(3, int(SPAN) - 2):
		v.append({"x": 0, "y": lijnhoogte(z), "z": z, "k": HOUT[0]})
		if lijnhoogte(z) != lijnhoogte(z + 1): v.append({"x": 0, "y": mini(lijnhoogte(z), lijnhoogte(z + 1)), "z": z, "k": HOUT[1]})
	return v

const DOEK_B := 19.0                ## zo breed is een baan bovenaan
const KNIK := 15                    ## hier zit de theedoek eromheen

## Een baan van het doek, de was van Krul: boven een geruit kleed, onder een gestreept. kant 1 hangt naar +z van zijn zuil (rechts), -1 naar -z (links).
## beeld 0 tot 3: de zoom waait een beetje; 4 en 5: de theedoek gaat los en het doek hangt even dicht; 6: het rilt.
static func doek(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var kant: int = p.get("kant", 1)
	var los: float = {4: 0.55, 5: 1.0}.get(k, 0.0)
	var fase: float = {0: 0.0, 1: 0.5, 2: 0.9, 3: 0.5, 6: 1.6}.get(k, 0.0)
	var n := int(DOEK_B)
	for y in range(1, LIJN_Y + 1):
		var w: float
		if y >= KNIK: w = lerpf(7.0, DOEK_B, pow((y - KNIK) / float(LIJN_Y - KNIK), 0.62))
		else: w = lerpf(12.0, 7.0, pow(y / float(KNIK), 0.8))
		w = lerpf(w, DOEK_B, los)
		var waai := (1.0 - y / 22.0) * fase * 2.0 if y < 22 else 0.0
		for i in int(w * 2.0):
			var u := (i * 0.5 + 0.25) / w                      # 0 bij de zuil, 1 aan de open kant
			var a := u * DOEK_B
			var z := roundi((3.0 + u * w + waai * u) * 1.0)
			if y > lijnhoogte(z): continue
			var plooi := sin(a * TAU / 6.34 + fase * 0.5)
			var x := roundi(plooi * 1.1)
			var c: Color
			if y > 20:                                         # geruit: de banen kruisen
				var h := posmod(floori(a / 4.75), 2) == 0
				var d := posmod(floori((y + 3) / 6.0), 2) == 0
				c = ROOD[2] if h and d else (ROOD[1].lerp(ROOD[0], 0.4) if h or d else WIT[0])
			else: c = ROOD[2] if posmod(floori(a / 3.17), 2) == 0 else WIT[0]
			if y == 20 or y == 1: c = ROOD[3]                    # de naad en de zoom
			if u > 0.95: c = c.lerp(ROOD[3], 0.35)
			if plooi < -0.6: c = c.lerp(Palet.LILA[4], 0.20)
			elif plooi > 0.75: c = c.lerp(Color.WHITE, 0.12)
			v.append({"x": x, "y": y, "z": z * kant, "k": c})
	if los < 0.5:                                              # de theedoek eromheen, met een knoop en twee slippen
		for z in range(3, 12):
			for y in range(KNIK - 1, KNIK + 3): v.append({"x": 2, "y": y, "z": z * kant, "k": WIT[0] if y == KNIK + 1 else Palet.BLAUW[2]})
		Vorm.bx(v, 3, KNIK - 1, 8 * kant - (2 if kant < 0 else 0), 2, 4, 3, Palet.BLAUW[3])
		for q in [[7, 7], [10, 5]]:
			Vorm.bx(v, 3, KNIK - q[1], q[0] * kant, 1, q[1], 2, Palet.BLAUW[2])
			Vorm.bx(v, 3, KNIK - q[1] + 1, q[0] * kant, 1, 1, 2, WIT[0])
	for q in [4, 9, 14, 20]:                                    # knijpers
		var y := lijnhoogte(q)
		Vorm.bx(v, 1, y - 2, q * kant, 1, 4, 1, HOUT[1])
		Vorm.bx(v, 1, y + 1, q * kant, 1, 1, 1, HOUT[3])
	return v

# ------------------------------------------------------------------ de toren met de loge

const HALF := 12
const VLOER := 28                   ## de vloer van de loge
const TOP := [33, 32, 33, 33, 35, 39, 41, 44, 42, 46, 46, 44, 43, 41, 40, 38, 36, 34, 33, 33]

static func _top(u: float) -> int: return TOP[clampi(floori(u / 5.0), 0, TOP.size() - 1)]

## De halve toren, lager dan vroeger: bovenin een loge met een rand. Deur links, een raam met licht rechts.
static func loge(_p := {}) -> Array:
	var v: Array = []
	for x in range(-HALF, HALF + 1):
		for z in range(-HALF, HALF + 1):
			var rand := [HALF - z, x + HALF, z + HALF, HALF - x]
			var d: int = rand.min()
			if d > 2: continue
			var kant := rand.find(d)
			var u: float = [HALF - x, 24 + HALF - z, 48 + x + HALF, 72 + z + HALF][kant]
			var a := x if kant in [0, 2] else z
			var top := _top(u)
			for y in top:
				if y == top - 1 and top > 34 and Ruis.punt(x, z, 8) < 0.22: continue
				if d == 2 and y < VLOER: continue
				var k := Oud._muur(a, y, 2 + kant)
				if d == 0:
					var rij := floori(y / 5.0)
					var hoek := HALF - absi(a)
					if hoek < (8 if rij & 1 else 5) and posmod(y, 5) != 0:
						k = Palet.ROTS[0].lerp(STEEN[0], 0.55)
						if hoek == (7 if rij & 1 else 4): k = Palet.ROTS[2].lerp(STEEN[3], 0.5)
				if y == top - 1 and top < 35: k = STEEN[0]
				v.append({"x": x, "y": y, "z": z, "k": k})
	for q in [[-8, 24, 4]]: Oud._uit(v, true, q[0], q[1], q[2])
	for i in range(-HALF - 1, HALF + 2):                        # de voet, en een lijst onder de loge
		for y in 4:
			var k: Color = STEEN[2].lerp(Palet.ROTS[1], 0.4) if posmod(i, 9) else Palet.ROTS[2]
			if y == 3: k = Palet.ROTS[0].lerp(STEEN[1], 0.5)
			v.append({"x": i, "y": y, "z": HALF + 1, "k": k})
			v.append({"x": HALF + 1, "y": y, "z": i, "k": k})
		for y in [26, 27]:
			var k: Color = STEEN[0] if y == 27 else STEEN[2]
			v.append({"x": i, "y": y, "z": HALF + 1, "k": k})
			v.append({"x": HALF + 1, "y": y, "z": i, "k": k})
	for x in range(-HALF + 3, HALF - 2):
		for z in range(-HALF + 3, HALF - 2): v.append({"x": x, "y": VLOER, "z": z, "k": HOUT[4] if posmod(z, 4) == 0 else HOUT[2]})
	Oud._deur(v)
	for y in range(7, 21):                                       # het raam rechts, met licht erachter
		for z in range(-4, 5):
			var r := Vector2(z, maxf(0.0, y - 15.0)).length()
			if r > 4.6: continue
			v.append({"x": HALF + 1, "y": y, "z": z, "k": STEEN[0] if r > 3.4 or y < 9 else (STEEN[3] if z == 0 or y == 14 else Palet.LICHT)})
	Vorm.bx(v, HALF + 1, 6, -5, 2, 1, 11, STEEN[1])
	var links := func(a: int, y: int, l: int) -> Vector3i: return Vector3i(a, y, HALF + 1 + l)
	var rechts := func(a: int, y: int, l: int) -> Vector3i: return Vector3i(HALF + 1 + l, y, a)
	Oud._klimop(v, [[[-12, 0, 4.2], [-12, 12, 2.6], [-11, 24, 3.4], [-10, 33, 3.6]]], links, 3, func(a: int, y: int) -> bool: return a >= -HALF - 1 and a <= HALF and y < _top(HALF - a) + 1)
	Oud._klimop(v, [[[-12, 36, 4.2], [-11, 26, 3.4], [-12, 14, 2.4], [-12, 3, 2.0]], [[12, 0, 3.0], [6, 0, 2.4]]], rechts, 7, func(a: int, y: int) -> bool: return a >= -HALF and a <= HALF + 1 and y < _top(84.0 + a) + 1)
	return v

const LAP := [Palet.LILA, Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.MINT, Palet.ROOD]

## De lappendeken over de rand van de loge: hij hangt aan de voorste hoek naar beneden, met een kartelrand.
static func sprei(_p := {}) -> Array:
	var v: Array = []
	for s in 2:                                                 # 0 = de rechterkant (langs z), 1 = de linkerkant (langs x)
		for a in range(-9 if s == 0 else 1, HALF + 3):
			var laag := 21 + (0 if posmod(a + 40, 6) in [2, 3] else (1 if posmod(a + 40, 6) in [1, 4] else 2)) + (4 if s == 1 else 0)
			for y in range(laag, 35):
				var t := posmod(floori((a + 40) / 5.0) * 2 + floori(y / 5.0) * 3 + s, 6)
				var rij: Array = LAP[t]
				var c: Color = rij[1] if t in [0, 3, 4] else rij[2 if t == 2 else 1]
				if posmod(a + 40, 5) == 0 or posmod(y, 5) == 0: c = c.lerp(WIT[0], 0.55)
				elif posmod(a + 40, 5) in [2, 3] and posmod(y, 5) in [2, 3] and t % 2: c = c.lerp(WIT[0], 0.75)
				if y == laag: c = Palet.GEEL[3]
				var w := 2 if a < HALF + 2 else 1
				v.append({"x": HALF + w, "y": y, "z": a, "k": c} if s == 0 else {"x": a, "y": y, "z": HALF + w, "k": c})
		for a in range(-9 if s == 0 else 1, HALF + 2):               # over de rand heen naar binnen
			for d in 4:
				var t := posmod(floori((a + 40) / 5.0) * 2 + s + 21, 6)
				var c: Color = LAP[t][1]
				v.append({"x": HALF + 1 - d, "y": 34, "z": a, "k": c} if s == 0 else {"x": a, "y": 34, "z": HALF + 1 - d, "k": c})
	return v

# ------------------------------------------------------------------ de zaal

const ZIT := [Palet.HOUT, Palet.HERFST]

## Een houten stoel met de leuning naar +x: wie erop zit kijkt naar -x, naar het podium. deel: "" alles, 1 zonder leuning, 2 alleen de leuning.
static func stoel(p := {}) -> Array:
	var v: Array = []
	var deel: int = p.get("deel", 0)
	var h: Array = HOUT
	var verf: Array = [ROOD, Palet.MINT, Palet.BLAUW, Palet.GEEL][int(p.get("zaad", 0)) % 4]
	if deel != 2:
		for q in [[-5, -5], [-5, 4], [4, -5], [4, 4]]: Vorm.bx(v, q[0], 0, q[1], 2 if q[0] > 0 else 1, 7, 1, h[4])
		for z in [-5, 4]: Vorm.bx(v, -4, 3, z, 8, 1, 1, h[4])
		for z in range(-5, 5): Vorm.bx(v, -5, 7, z, 10, 1, 1, h[2 if posmod(z, 3) else 3])
	if deel != 1:
		for z in [-5, 4]: Vorm.bx(v, 4, 8, z, 1, 12, 1, h[3])
		Vorm.bx(v, 4, 11, -4, 1, 2, 8, h[2])
		Vorm.bx(v, 4, 15, -5, 1, 4, 10, h[1])
		Vorm.verf(v, 4, 4, 16, 17, -3, 2, verf[2])
		Vorm.verf(v, 4, 4, 18, 18, -5, 4, h[0])
		for z in [-5, 4]: Vorm.bx(v, 4, 19, z, 1, 1, 1, verf[3])
	return v

static func _boven(delen: Array) -> Art.Plaat:
	return N.M.samen(delen)

## Van achteren gezien: Ebbe op twee stoelen, met zijn hoge hoed op. Voetpunt = het midden tussen zijn stoelen. beeld 1: hij ademt in.
static func rug_ebbe(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var delen: Array = []
	for s in [-1, 1]: delen.append([Art.bak(stoel({"deel": 1, "zaad": s + 1})), s * -11, s * 5])
	delen.append([Dier.laad("olifant").plaat("zit", 2), 0, -15 - k])
	for s in [-1, 1]: delen.append([Art.bak(stoel({"deel": 2, "zaad": s + 1})), s * -11, s * 5])
	return _boven(delen)

## Tjilp zit op de leuning van zijn stoel, met zijn rug naar ons. beeld 1: een wipje.
static func rug_tjilp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _boven([[Art.bak(stoel({"zaad": 3})), 0, 0], [Gasten.plaat("vogel", "rust" if k == 0 else "wijs", 2), 8, -34 - k]])

## Een stallantaarn van het voetlicht. uit, of aan (beeld 0 en 1: hij flakkert) met een krans licht eromheen.
static func licht(p := {}):
	var aan: bool = p.get("aan", false)
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var g: Array = Palet.GROT
	Vorm.cil(v, 0, 0, 0, 1.6, 1, g[3])
	for y in range(1, 5): Vorm.cil(v, 0, y, 0, 1.2, 1, (Palet.LICHT if y + k < 4 else Palet.LICHT_D) if aan else Palet.BLAUW[0])
	for q in [[1, -1], [-1, 1]]: Vorm.bx(v, q[0], 1, q[1], 1, 4, 1, g[3])
	Vorm.cil(v, 0, 5, 0, 1.6, 1, ROOD[2])
	Vorm.bx(v, 0, 6, 0, 1, 1, 1, ROOD[1])
	for q in [[-1, 6], [-1, 7], [0, 8], [1, 7], [1, 6]]: Vorm.bx(v, 0, q[1], q[0], 1, 1, 1, g[3])
	if not aan: return v
	return _boven([[_schijn(17.0 + k * 1.5), 0, -7], [Art.bak(v), 0, 0]])

## De krans licht om een lantaarn: ook overdag te zien.
static func _schijn(r: float) -> Art.Plaat:
	var m := ceili(r)
	var img := Image.create_empty(m * 2 + 1, m * 2 + 1, false, Image.FORMAT_RGBA8)
	for y in m * 2 + 1:
		for x in m * 2 + 1:
			var d := Vector2(x - m, (y - m) * 1.12).length() / r
			if d > 1.0 or (d > 0.8 and (x + y) % 2 == 0): continue
			img.set_pixel(x, y, Color(Palet.LICHT_D if d < 0.62 else Palet.VUUR, 0.80 if d < 0.62 else (0.42 if d < 0.8 else 0.34)))
	return Art.Plaat.new(img, -m, -m)

# ------------------------------------------------------------------ de kassa

const KB := 7

## Een hokje van planken met een luik aan de rechterkant en een gestreept dakje. Voetpunt = het midden.
static func kassa(p := {}) -> Array:
	var v: Array = []
	var dag: bool = p.get("dag", false)
	for a in range(-KB, KB + 1):
		for y in 22:
			var plank := floori((a + 30) / 4.0)
			var k: Color = HOUT[4] if posmod(a + 30, 4) == 0 else HOUT[[1, 2, 2, 3][Ruis.heel(plank, 3, 5) % 4]]
			if y in [2, 20]: k = HOUT[4]
			v.append({"x": a, "y": y, "z": KB, "k": k})
			if absi(a) < 6 and y >= 10 and y < 19: continue       # hier zit het luik
			v.append({"x": KB, "y": y, "z": a, "k": k})
	Vorm.bx(v, KB - 3, 8, -6, 6, 2, 13, HOUT[0])                    # de toonbank
	for z in [-6, 6]: Vorm.bx(v, KB, 10, z, 1, 9, 1, HOUT[4])
	for y in range(10, 19): for z in range(-5, 6): v.append({"x": KB - 3, "y": y, "z": z, "k": Palet.GROT[4] if not dag else HOUT[4]})
	Vorm.cil(v, KB + 1, 10, 3, 1.6, 2, ROOD[1])                     # een rol kaartjes en een bel
	Vorm.bx(v, KB + 1, 12, 3, 1, 1, 1, WIT[0])
	Vorm.cil(v, KB + 1, 10, -3, 1.4, 1, Palet.GEEL[3])
	Vorm.bx(v, KB + 1, 11, -3, 1, 1, 1, Palet.GEEL[1])
	for x in range(-KB - 1, KB + 5):                                # het dak: schuin naar +x, rood met wit, en een kartelrand
		var y := 26 - int((x + KB + 1) * 0.26)
		for z in range(-KB - 2, KB + 3):
			var c: Color = ROOD[1] if posmod(floori((z + 30) / 3.0), 2) == 0 else WIT[0]
			v.append({"x": x, "y": y, "z": z, "k": c})
			if x == KB + 4: for d in (3 if posmod(z + 30, 3) == 1 else 2): v.append({"x": x, "y": y - 1 - d, "z": z, "k": c.lerp(Palet.LILA[3], 0.12)})
			if z == KB + 2: v.append({"x": x, "y": y - 1, "z": z, "k": ROOD[3]})
	return v

## Het bord op de kassa: een kroon, en streepjes. Kijkt naar +x.
static func kassabord(_p := {}) -> Array:
	var v: Array = []
	for z in range(-8, 9):
		for y in 11:
			if absi(z) == 8 and y in [0, 10]: continue
			v.append({"x": 0, "y": y, "z": z, "k": Palet.GEEL[3] if absi(z) == 8 or y in [0, 10] else Palet.LILA[5]})
	const M := ["y.y.y", "y.y.y", "yyyyy", "yryry", "yyyyy"]
	for r in 5: for c in 5: if M[r][c] != ".": v.append({"x": 1, "y": 8 - r, "z": 6 - c, "k": Palet.GEEL[2] if M[r][c] == "y" else ROOD[1]})
	for r in 3: for z in range(-6 + (r % 2) * 2, 1): v.append({"x": 1, "y": 8 - r * 3, "z": z, "k": Palet.GEEL[0]})
	for z in [-5, 5]: Vorm.bx(v, -1, -3, z, 1, 6, 1, HOUT[4])
	return v

## De tree onder de troon, met een rood kleed.
static func troontrede(_p := {}) -> Array:
	var v: Array = []
	for x in range(-10, 14):
		for z in range(-11, 12):
			for y in 2:
				if x < 13 and absi(z) < 11 and y < 1: continue
				var k: Color = STEEN[1] if posmod(x + z * 3, 11) else STEEN[2]
				if absi(z) <= 6: k = ROOD[2].lerp(ROOD[1], 0.4) if absi(z) < 6 else Palet.GEEL[3]
				v.append({"x": x, "y": y, "z": z, "k": k})
	return v

# ------------------------------------------------------------------ feest en klein leven

## Vlaggetjes van de zuil naar de toren (alleen in de ochtend). Punten in pixels vanaf het voetpunt.
static func slinger(p := {}) -> Art.Plaat:
	var n: Vector2 = p.get("naar", Vector2(60, 10))
	var zak: float = p.get("zak", 10.0)
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(absi(int(n.x)) + 12, absi(int(n.y)) + int(zak) + 22, false, Image.FORMAT_RGBA8)
	var o := Vector2(5 + maxf(0.0, -n.x), 4 + maxf(0.0, -n.y))
	var kl := [ROOD[2], Palet.GEEL[2], Palet.BLAUW[2], WIT[0], Palet.MINT[2]]
	var stappen := int(absf(n.x))
	for i in stappen + 1:
		var t := float(i) / stappen
		var q := o + n * t + Vector2(0, sin(PI * t) * zak)
		img.set_pixelv(Vector2i(q), Palet.HOUT[5])
		if posmod(i, 11) == 3 and i < stappen - 6:
			var c: Color = kl[(i / 11) % 5]
			for y in 8:
				var br := 3 - y / 2
				for x in range(-br, br + 1):
					var sch := int(sin((k * 1.6 + i) * 1.0) * y * 0.22)
					var pt := Vector2i(q) + Vector2i(x + sch, y + 1)
					img.set_pixelv(pt, c.darkened(0.28) if absi(x) == br or y == 7 else c)
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

static func bloem(p := {}) -> Art.Plaat: return Art.Plaat.new(Slaap.vliegbloem(p.get("beeld", 0)), -14, -14)
static func boterham(p := {}) -> Art.Plaat: return Art.Plaat.new(Slaap.boterham(p.get("beeld", 0)), -17, -28)
