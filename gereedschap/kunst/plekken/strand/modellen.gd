# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het strand. `beeld` kiest het bewegingsplaatje. Figuren kijken naar +x; `draai` 3 laat ze naar +z kijken.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const LEUN := 0.10                     ## zo scheef (radialen) ligt het wrak, van de kijker af

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["inktvis", "meeuw", "krab", "vliegers", "leeg"]

static func tabel() -> Dictionary:
	return {"stoeltje_s": func(_p := {}) -> Array: return preload("res://erbij/markt.gd").stoeltje({"letter": true}), "wrak": wrak, "inktvis": inktvis, "meeuw": meeuw, "krab": krab, "poel": poel, "poel_glans": poel_glans, "kasteel": kasteel,
		"zonnebader": zonnebader, "walvis": walvis, "vuurtoren": vuurtoren, "grotmond": grotmond, "krabbord": krabbord, "helm": helm,
		"lampions": lampions, "vliegers": vliegers, "leeg": leeg, "glinster": glinster}

static func leeg(_p := {}) -> Art.Plaat:
	return Teken.vel(["."])

# ------------------------------------------------------------------ het wrak

## Van scheepsmaten (x dwars, y omhoog, z langs) naar voxels: het schip helt een beetje van je af en zit een stuk in het zand.
static func scheef(x: float, y: float, z: float) -> Vector3:
	return Vector3(x * cos(LEUN) - y * sin(LEUN), x * sin(LEUN) + y * cos(LEUN) - 5.0, z)

static func _romp_b(t: float) -> float:
	return 13.0 * pow(sin(minf(1.0, t / 0.5) * PI / 2.0), 0.7) if t < 0.5 else 13.0 - 4.5 * pow((t - 0.5) / 0.5, 2.0)

static func _romp_h(t: float) -> float:
	return 23.0 + 14.0 * pow(maxf(0.0, 1.0 - t / 0.5), 1.6) + 5.0 * pow(maxf(0.0, (t - 0.7) / 0.3), 1.5)

## Het gat in de zij: hoe ver binnen (onder nul = in het gat). t langs het schip, a = hoe hoog.
static func _gat(t: float, a: float) -> float:
	return Vector2((t - 0.43) / 0.135, (a - 0.60) / 0.24).length() - 1.0 + (Ruis.vlek(t * 60.0 + 9.0, a * 30.0, 4.0, 6) - 0.5) * 0.5

## Een gestrand houten schip, met de boeg naar rechtsboven. Voor is het nog heel, met een gat in de zij waar iemand woont; achter staan
## alleen de spanten nog.
static func wrak(_p := {}) -> Array:
	var al := {}
	var ho: Array = Palet.HOUT
	for kant: float in [-1.0, 1.0]:
		var bij := kant > 0.0                                 # de zij die je ziet
		for iz in range(-64, 65):
			var z := iz / 2.0
			var t := (z + 32.0) / 64.0
			var b := _romp_b(t)
			var h := _romp_h(t)
			var rib := posmod(iz + 64, 16)                    # om de 8 voxels een spant
			var nr := floori((iz + 64) / 16.0)
			var top: float = 1.0 if t < 0.55 else [1.0, 0.86, 1.0, 0.72, 0.95, 0.78, 1.0, 0.9, 0.7][(nr + (0 if bij else 4)) % 9]
			for ia in range(0, 73):
				var a := ia / 60.0
				var f := minf(a, 1.0) * PI / 2.0
				var x := kant * b * pow(sin(f), 0.75) * (1.0 - 0.14 * maxf(0.0, a - 0.8) / 0.4)
				var y := h * pow(1.0 - cos(f), 0.8) + maxf(0.0, a - 1.0) * h
				var plank := int(a * 9.0)
				var naad := a * 9.0 - plank < 0.24
				var r := Ruis.vlek(z + 90.0, plank * 9.0, 7.0, 5 if bij else 3)
				var tot := 1.0
				if t > 0.60: tot = 0.20 + r * 0.42 if bij else 0.34 + r * 0.5
				elif t > 0.52: tot = 0.66 + (r - 0.5) * 0.7
				var gat := _gat(t, a) if bij else 9.0
				if a <= tot and gat > 0.0:
					var k: Color = ho[3 + Ruis.heel(plank, floori((z + plank * 5) / 15.0), 4) % 2]
					if naad or Ruis.heel(plank, iz >> 1, 8) % 23 == 0: k = ho[5]
					if plank == 8: k = Palet.MINT[3] if not naad else Palet.MINT[4]                     # een restje verf
					elif plank == 7: k = Palet.WITHOUT[2] if not naad else Palet.WITHOUT[3]
					elif a < 0.42 and Ruis.vlek(z + 40.0, a * 40.0, 5.0, 9) > 0.45 + a * 0.5: k = Palet.MOS[3 + iz % 2]    # wier
					if gat < 0.3: k = ho[1]                                                                 # versplinterde rand
					_zet(al, scheef(x, y, z), k)
					if t < 0.58 and a > 0.45 and a < 0.99: _zet(al, scheef(x - kant, y, z), ho[6])                     # binnen is het donker
				if gat <= 0.0:
					for d in [3.0, 4.0]: _zet(al, scheef(x - d, y, z), ho[6])                              # een donker hol achter het gat
				if rib < 4 and t > 0.52 and a <= top * 1.12:
					for d: float in [0.0, 1.0]: _zet(al, scheef(x - kant * d, y + 0.3, z), ho[1] if a > top * 1.12 - 0.06 else ho[2 if d == 0.0 else 3])
				if a >= 1.0 and a < 1.05 and t < 0.56: _zet(al, scheef(x, y, z), ho[1])                        # het boord
	# kiel, donkere binnenkant en dek
	for iz in range(-62, 64):
		var z := iz / 2.0
		var t := (z + 32.0) / 64.0
		for x in range(-2, 3): _zet(al, scheef(x, 0.6, z), ho[5])
		var b := _romp_b(t) - 1.4
		if t < 0.56:
			for i in range(int(-b * 2.0), int(b * 2.0) + 1):
				var x := i * 0.5
				_zet(al, scheef(x, _romp_h(t) - 4.0, z), ho[1] if posmod(i + 40, 7) else ho[3])
	# voorsteven met een stukje boegspriet
	for i in 84:
		var y := i * 0.5
		var z := -32.0 - pow(y / 38.0, 2.0) * 6.0
		for dx in [-1.0, 0.0, 1.0]:
			for dz in [0.0, 1.0, 2.0]: _zet(al, scheef(dx, y, z + dz), ho[4] if y < 38.0 else ho[2])
	# mast met ra, een lap zeil en het kraaiennest
	for i in 136:
		var y := i * 0.5
		var dik := 1.7 - y * 0.012
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				if Vector2(dx, dz).length() > dik or (y > 65.0 and dx + dz > 0): continue
				_zet(al, scheef(dx, y, MAST_Z + dz), ho[2] if int(y) % 17 > 1 else ho[4])
	for i in range(-30, 31):
		var x := i * 0.5
		for dy in [0.0, 1.0]: _zet(al, scheef(x, 51.0 + dy + x * 0.06, MAST_Z + 2.5), ho[4])
		if i > 26 or i < -25: continue
		# het zeil hangt stil naar beneden, met een rafelige onderkant en een lapje
		var lang := 20.0 + (Ruis.vlek(x + 30.0, 2.0, 3.6, 8) - 0.5) * 12.0 - absf(x) * 0.35
		var yy := 0.0
		while yy < lang:
			var plooi := 1.0 if posmod(i + 60, 11) < 4 else 0.0
			var k: Color = Palet.WITHOUT[0] if plooi > 0.0 else Palet.WITHOUT[1]
			if x > -8.0 and x < 0.0 and yy > 7.0 and yy < 15.0: k = Palet.MINT[2] if yy > 8.0 and yy < 14.0 and x > -7.0 and x < -1.0 else Palet.MINT[3]
			_zet(al, scheef(x, 50.5 + x * 0.06 - yy, MAST_Z + 3.0 + plooi), k)
			yy += 0.5
	for i in range(-12, 13):
		for j in range(-12, 13):
			var r := Vector2(i, j).length() * 0.5
			if r > 5.4: continue
			_zet(al, scheef(i * 0.5, NEST_Y, MAST_Z + j * 0.5), ho[4])
			if r > 4.4:
				for y in range(1, 6): _zet(al, scheef(i * 0.5, NEST_Y + y, MAST_Z + j * 0.5), ho[1] if y == 5 else ho[3 if (i + j + 60) % 5 else 4])
			elif r < 4.0: _zet(al, scheef(i * 0.5, NEST_Y + 4.0, MAST_Z + j * 0.5), Palet.GEEL[2 if (i * 3 + j * 5 + 90) % 4 else 3])
	return _lijst(al)

const MAST_Z := 2.0
const NEST_Y := 56.0

## Waar de meeuw zit: op de rand van het kraaiennest, ten opzichte van het midden van het wrak.
static func nest() -> Vector3:
	return scheef(4.5, NEST_Y + 5.0, MAST_Z + 1.0)

## Het midden van het gat in de zij.
static func gat_plek() -> Vector3:
	var t := 0.43
	var f := 0.60 * PI / 2.0
	return scheef(_romp_b(t) * pow(sin(f), 0.75), _romp_h(t) * pow(1.0 - cos(f), 0.8), t * 64.0 - 32.0)

static func _zet(al: Dictionary, q: Vector3, k: Color) -> void:
	var i := Vector3i(roundi(q.x), roundi(q.y), roundi(q.z))
	if i.y >= -1: al[i] = k

static func _lijst(al: Dictionary) -> Array:
	var v: Array = []
	for q: Vector3i in al: v.append({"x": q.x, "y": q.y, "z": q.z, "k": al[q]})
	return v

## Wie er in het wrak woont: een inktvis met een kapiteinspet. 0 alleen twee oogjes in het donker, 1 die knipperen; 2 komt tevoorschijn,
## 3 helemaal, 4 groet, 5 knipoogt.
static func inktvis(p := {}):
	var k := int(p.get("beeld", 0))
	if k < 2: return Teken.vel([".ww...ww.", "wwww.wwww", "wkkw.wkkw", ".kk...kk."] if k == 0 else [".........", ".........", "vvvv.vvvv", "........."], {}, -4, -20)
	var v: Array = []
	var l: Array = Palet.LILA
	var y: float = 9.0 if k == 2 else 14.0
	Vorm.ell(v, 0, y, 0, 6.2, 7.0, 6.4, l[2], {"e": 2.5, "ymin": 3})
	for q in v:
		if q["y"] > y + 3.0: q["k"] = l[1]
	Vorm.bx(v, 0, y + 5, -5, 5, 1, 11, l[1])
	var n := v.size()
	# de pet
	Vorm.cil(v, -1, int(y) + 6, 0, 4.4, 2, Palet.BLAUW[5])
	Vorm.cil(v, -1, int(y) + 8, 0, 5.4, 1, Palet.WITHOUT[0])
	Vorm.cil(v, -1, int(y) + 9, 0, 4.4, 1, Palet.WITHOUT[0])
	Vorm.bx(v, 3, y + 6, -3, 4, 1, 7, Palet.BLAUW[5])
	Vorm.bx(v, 4, y + 7, -1, 1, 2, 3, Palet.GEEL[2])
	for z in [-4, 2]:
		if k == 5 and z == 2:
			Vorm.bx(v, 6, y + 1, z, 1, 1, 3, l[5])
			continue
		Vorm.bx(v, 5, y, z, 2, 4, 3, Palet.WITHOUT[0])
		Vorm.bx(v, 6, y, z + 1, 1, 3, 2, OOG)
	if k > 2:
		Vorm.bx(v, 6, y - 3, -1, 1, 1, 3, l[4])
		for z in [-5, 5]: Vorm.bx(v, 5, y - 2, z - 1, 1, 1, 2, Palet.ROZE[2])
	# armen
	var hoog: float = 20.0 if k == 4 else 11.0
	Vorm.tak(v, Vector3(1, y - 5, 6), Vector3(3, y - 2, 11), 1.0, l[3])
	Vorm.tak(v, Vector3(3, y - 2, 11), Vector3(4, hoog, 13), 0.9, l[2])
	Vorm.tak(v, Vector3(4, hoog, 13), Vector3(4, hoog + 3, 10 if k != 4 else 7), 0.6, l[1])
	if k > 2:
		Vorm.tak(v, Vector3(1, y - 5, -6), Vector3(3, y - 3, -11), 1.0, l[3])
		Vorm.tak(v, Vector3(3, y - 3, -11), Vector3(3, y + 3, -13), 0.9, l[2])
		Vorm.tak(v, Vector3(3, y + 3, -13), Vector3(3, y + 5, -10), 0.6, l[1])
	return v

## De meeuw op het kraaiennest. 0 zit, 1 kijkt omhoog, 2 vleugels hoog, 3 vleugels laag, 4 en 5 net zo met een ijsje, 6 zit met ijsje,
## 7 heeft het ijsje op zijn kop.
static func meeuw(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var wit: Array = Palet.WITHOUT
	var vliegt := k >= 2 and k <= 5
	var y := 2.0
	Vorm.ell(v, 0, y + 3, 0, 5.6, 3.0, 3.2, wit[0], {"e": 2.4})
	Vorm.bx(v, -8, y + 3, -1, 3, 2, 3, wit[2])
	var kop := 2 if k == 1 else 0
	Vorm.ell(v, 4.4, y + 7 + kop, 0, 2.6, 2.8, 2.6, wit[0], {"e": 2.6})
	if kop: Vorm.bx(v, 3, y + 5, -1, 3, 3, 3, wit[0])
	for z in [-2, 2]: Vorm.oog(v, int(y) + 8 + kop, z, 1)
	Vorm.bx(v, 7, y + 6 + kop, -1, 3, 1, 2, Palet.GEEL[3])
	Vorm.bx(v, 9, y + 5 + kop, -1, 1, 1, 2, Palet.HERFST[3])
	if vliegt:
		var op := k == 2 or k == 4
		for s: float in [-1.0, 1.0]:
			var pols := Vector3(0, y + (10 if op else 4), s * 7)
			Vorm.tak(v, Vector3(0, y + 4, s * 3), pols, 1.0, Palet.STEEN[1])
			Vorm.tak(v, pols, Vector3(-3, y + (14 if op else 0), s * 13), 0.9, Palet.STEEN[2])
			Vorm.tak(v, Vector3(-3, y + (14 if op else 0), s * 13), Vector3(-4, y + (15 if op else -1), s * 15), 0.4, Palet.STEEN[5])
			Vorm.tak(v, Vector3(-3, y + 4, s * 3), pols + Vector3(-3, -1, 0), 0.8, Palet.STEEN[1])
	else:
		for z in [-3.4, 3.4]: Vorm.ell(v, -1.6, y + 3.6, z, 5.0, 2.0, 0.8, Palet.STEEN[2], {"e": 2.4})
		Vorm.bx(v, -8, y + 4, -3, 3, 1, 2, Palet.STEEN[5])
		Vorm.bx(v, -8, y + 4, 2, 3, 1, 2, Palet.STEEN[5])
		for z in [-1, 1]: Vorm.bx(v, 0, 0, z, 1, 2, 1, Palet.HERFST[2])
	if k in [4, 5, 6]:
		Vorm.bx(v, 9, y + 2, 0, 1, 4, 1, Palet.HOUT[2])
		Vorm.bx(v, 8, y + 5, -1, 3, 1, 3, Palet.HOUT[2])
		Vorm.ell(v, 9, y + 8, 0, 2.3, 2.3, 2.3, Palet.ROZE[1], {"e": 2.4})
	if k == 7:
		Vorm.ell(v, 4.4, y + 10, 0, 3.0, 1.6, 3.0, Palet.ROZE[1], {"e": 2.4})
		Vorm.bx(v, 7, y + 8, 2, 1, 2, 1, Palet.ROZE[1])
		Vorm.punt(v, 3, y + 11, -1, 4, 6, 3, Palet.HOUT[2])
	return v

# ------------------------------------------------------------------ de rotspoel

## Boze krab. 0 zit, 1 knippert, 2 schaar omhoog open, 3 schaar dicht, 4 twee scharen open, 5 twee scharen dicht.
static func krab(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var r: Array = Palet.ROOD
	Vorm.ell(v, 0, 3, 0, 3.3, 2.3, 4.6, r[1], {"e": 2.5, "ymin": 1})
	for q in v:
		if q["y"] <= 1: q["k"] = r[0]
		elif q["y"] >= 4 and (q["x"] * 2 + q["z"] * 3 + 60) % 7 == 0: q["k"] = r[0]
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var x := -2.0 + i * 1.8
			Vorm.tak(v, Vector3(x, 2, s * 4), Vector3(x - 0.5, 3, s * 6), 0.0, r[2])
			Vorm.tak(v, Vector3(x - 0.5, 3, s * 6), Vector3(x - 1, 0, s * 7), 0.0, r[3])
		var op := (k in [2, 3] and s > 0.0) or k >= 4
		var dicht := k in [3, 5]
		if op:
			var c := Vector3(3, 10, s * 7)
			Vorm.tak(v, Vector3(2, 3, s * 4), c, 0.6, r[2])
			Vorm.bx(v, c.x - 1, c.y, c.z - 2, 2, 2, 4, r[1])
			Vorm.bx(v, c.x - 1, c.y + 2, c.z - (1 if dicht else 2), 2, 3, 1, r[1])
			Vorm.bx(v, c.x - 1, c.y + 2, c.z + (0 if dicht else 1), 2, 3, 1, r[2])
		else:
			Vorm.tak(v, Vector3(2, 3, s * 4), Vector3(4, 2, s * 5), 0.6, r[2])
			Vorm.ell(v, 5, 2, s * 5, 2.2, 1.8, 2.0, r[1], {"e": 2.6})
	for z in [-4, 2]:
		Vorm.bx(v, 1, 5, z + 1, 1, 2, 1, r[2])
		Vorm.bx(v, 0, 7, z, 2, 3, 3, Palet.WITHOUT[0] if k != 1 else r[1])
		var binnen: int = z + 1 if z < 0 else z
		if k == 1: Vorm.bx(v, 1, 8, z, 1, 1, 3, r[3])
		else: Vorm.bx(v, 1, 7, binnen, 1, 2, 2, OOG)
		# een boos ooglid: hangt aan de binnenkant omlaag
		Vorm.bx(v, 0, 10, z, 2, 1, 3, r[1])
		Vorm.bx(v, 1, 9, binnen, 1, 1, 2, r[2])
	Vorm.bx(v, 3, 3, -1, 1, 1, 3, r[4])
	return v

## Een poel tussen de rotsen: zout water met een zeester, een roze anemoon en een platte steen voor de krab. fles: true = er ligt een
## fles met een brief onder de rand van die steen.
static func poel(p := {}) -> Array:
	var v: Array = []
	var ro: Array = Palet.ROTS
	for x in range(-16, 17):
		for z in range(-15, 16):
			var d := Vector2(x / 15.0, z / 14.0).length() + (Ruis.vlek(x + 60, z + 60, 6.0, 8) - 0.5) * 0.12
			if d < 1.0:
				var k: Color = Palet.ZEE[0] if d > 0.90 else (Palet.ZEE[1] if d > 0.74 else Palet.ZEE[2 if Ruis.vlek(x + 40, z + 40, 5.0, 2) > 0.42 else 3])
				v.append({"x": x, "y": 1, "z": z, "k": k})
	for i in 19:
		var h := i * TAU / 19.0
		var voor := cos(h) + sin(h)                       # de kant naar de kijker toe is laag, dan zie je het water
		var m := 0.7 + 0.5 * Ruis.punt(i, 3, 6)
		var hoog := (2.2 if voor > 0.2 else 5.0) * m + (2.6 if i in [10, 11, 13] else 0.0)
		Vorm.ell(v, cos(h) * 15.0, 0.2, sin(h) * 14.0, 3.1 * m, hoog, 3.2 * m, ro[2 + i % 2], {"e": 2.7, "ymin": 0})
	Vorm.ell(v, -4.0, 0.6, -4.0, 6.2, 3.4, 6.4, ro[3], {"e": 3.0, "ymin": 1})
	for q in v:
		if q["k"] == ro[2] or q["k"] == ro[3]:
			var r := Ruis.heel(q["x"] >> 1, q["y"] * 7 + (q["z"] >> 1), 12) % 9
			if r == 0: q["k"] = ro[1]
			elif r == 1: q["k"] = ro[4]
			elif q["y"] <= 1 and r < 6: q["k"] = Palet.MOS[3 + r % 2]        # wier bij de waterlijn
	# zeester op een steen vooraan
	Vorm.bx(v, 13, 0, 3, 3, 3, 4, ro[2])
	for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(-1, 0), Vector2i(-2, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, -1), Vector2i(0, -2)]:
		v.append({"x": 14 + d.x, "y": 3, "z": 5 + d.y, "k": Palet.HERFST[1 if d == Vector2i.ZERO else 2]})
	# anemonen
	for q in [[6, -9], [8, -10], [7, -7], [9, -8], [5, -11], [10, -6]]:
		Vorm.bx(v, q[0], 1, q[1], 1, 3 + q[0] % 2, 1, Palet.ROZE[2])
		Vorm.bx(v, q[0], 4 + q[0] % 2, q[1], 1, 1, 1, Palet.ROZE[0])
	# wier dat over de rand hangt
	for q in [[-2, 12], [0, 12], [1, 11], [-3, 11]]: Vorm.bx(v, q[0], 1, q[1], 1, 3, 1, Palet.MOS[3 + q[1] % 2])
	if p.get("fles", false):
		# schuin in het water, met de hals omhoog en de brief erin
		var gl: Array = Palet.LOOF
		for i in 11:
			var c := Vector3(-3 + i, 3.0 + i * 0.35, 9.0 - i * 0.2)
			Vorm.ell(v, c.x, c.y, c.z, 0.8, 2.9, 2.9, gl[3 if i in [0, 1, 10] else 2], {"e": 2.5, "ymin": 1})
			if i in [3, 4, 5, 6, 7]: Vorm.bx(v, c.x, c.y + 1, c.z - 1, 1, 3, 4, Palet.WITHOUT[0] if i % 2 else Palet.ZAND[0])
		Vorm.bx(v, 8, 6, 6, 4, 2, 2, gl[4])
		Vorm.bx(v, 12, 6, 6, 2, 2, 2, Palet.HOUT[3])
	return v

## Glinsters en luchtbelletjes in de poel.
static func poel_glans(p := {}) -> Art.Plaat:
	return Teken.vel([
		["..ww..........", "..............", "..........c...", "..............", ".....www......"],
		["...www........", "..........w...", ".........w.w..", "..........w...", "......ww......"],
		["....w.........", "..........w...", "..............", "...ww.........", ".............."],
		["..............", "..............", "..............", "..wwww........", "...........ww."]][int(p.get("beeld", 0)) % 4], {}, -7, -2)

# ------------------------------------------------------------------ het zandkasteel

const NAT := [Palet.ZAND[1], Palet.HOUT[0], Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[4]]      ## nat zand: de kleuren van het wrak

## 0 gewoon, 1 een oog uit de linker toren, 2 twee ogen, 3 en 4 het staat op pootjes en loopt, 5 ogen dicht op pootjes.
static func kasteel(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var z4: Array = NAT
	var hy := 5 if k >= 3 else 0
	Vorm.bx(v, -8, hy, -8, 16, 8, 16, z4[3])
	for i in range(-8, 8, 4):
		for q in [[i, 7], [i, -8], [7, i], [-8, i]]: Vorm.bx(v, q[0], hy + 8, q[1], 2 if q[1] in [7, -8] else 1, 2, 2 if not q[1] in [7, -8] else 1, z4[3])
	for q in [[-7, -7, 15], [-7, 7, 14], [7, -7, 13], [7, 7, 13]]: _toren(v, q[0], q[1], 3.4, q[2], hy)
	_toren(v, -1, 0, 4.6, 19, hy)
	# rijen zandkorrels en natte vlekken
	for q in v:
		var r := Ruis.heel(q["x"] * 3 + q["z"], q["y"], 7) % 11
		if q["y"] - hy <= 1: q["k"] = z4[4]
		elif r == 0: q["k"] = z4[4]
		elif r == 1: q["k"] = z4[2]
	# poort, raampjes, schelpen
	for y in 6: Vorm.bx(v, 7, hy + y, -2 if y < 5 else -1, 1, 1, 5 if y < 5 else 3, Palet.AARDE[4])
	for y in 7:
		for z in [-3, 3]: Vorm.bx(v, 8, hy + y, z, 1, 1, 1, z4[2])
	Vorm.bx(v, 8, hy + 6, -2, 1, 1, 5, z4[2])
	for q in [[3, 12, -1], [3, 12, 2]]: Vorm.bx(v, q[0], hy + q[1], q[2], 1, 3, 1, Palet.AARDE[4])
	for z in [-7, 7]:                                            # schelpen op de voorste torens
		Vorm.bx(v, 11, hy + 6, z - 1, 1, 2, 3, Palet.ROZE[1])
		Vorm.bx(v, 11, hy + 5, z, 1, 1, 1, Palet.ROZE[2])
	for q in [[-4, 4, Palet.WITHOUT[0]], [0, 5, Palet.ROZE[1]], [3, 3, Palet.WITHOUT[0]]]: Vorm.bx(v, q[0], hy + q[1], -9, 2, 2, 1, q[2])
	# vlaggetje van een stokje en een papiertje; het hangt slap, er is geen wind
	Vorm.bx(v, -1, hy + 21, 0, 1, 9, 1, Palet.HOUT[4])
	for i in 5: Vorm.bx(v, 0, hy + 28 - i, 0, 3 - i / 2, 1, 1, Palet.ROOD[1 + i % 2])
	if k == 0: return v
	for z: int in ([7] if k == 1 else [7, -7]):
		var oy := hy + 14
		Vorm.bx(v, 7, oy, z, 1, 3, 1, Palet.HERFST[2])
		Vorm.ell(v, 7, oy + 5, z, 2.4, 2.5, 2.4, Palet.WITHOUT[0] if k != 5 else Palet.HERFST[2], {"e": 2.4})
		if k == 5: Vorm.bx(v, 9, oy + 5, z - 1, 1, 1, 3, Palet.HERFST[5])
		else: Vorm.bx(v, 9, oy + 4, z - (1 if k != 4 else 0), 1, 3, 2, OOG)
	if k < 3: return v
	# de heremietkreeft eronder
	Vorm.ell(v, 0, 4, 0, 7, 2.4, 7, Palet.HERFST[3], {"e": 2.6})
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var stap := 1.6 if (i + int(k == 4) + int(s > 0.0)) % 2 else -1.0
			var x := -6.0 + i * 5.0
			Vorm.tak(v, Vector3(x, 4, s * 7), Vector3(x + stap * 0.5, 5, s * 10), 0.6, Palet.HERFST[2])
			Vorm.tak(v, Vector3(x + stap * 0.5, 5, s * 10), Vector3(x + stap, 0, s * 11.5), 0.4, Palet.HERFST[3])
		var c := Vector3(12, 5 + (2 if (k == 4) == (s > 0.0) else 0), s * 8)
		Vorm.tak(v, Vector3(6, 4, s * 6), c, 0.8, Palet.HERFST[3])
		Vorm.ell(v, c.x, c.y, c.z, 3.0, 2.6, 2.4, Palet.HERFST[2], {"e": 2.6, "ymin": 0})
		Vorm.bx(v, c.x + 2, c.y + 1, c.z - 1, 3, 1, 2, Palet.HERFST[1])
		Vorm.bx(v, c.x + 2, c.y - 1, c.z - 1, 3, 1, 2, Palet.HERFST[1])
	return v

static func _toren(v: Array, x: float, z: float, r: float, h: int, y0: int) -> void:
	Vorm.cil(v, x, y0, z, r, h, NAT[3])
	Vorm.cil(v, x, y0 + h - 3, z, r + 0.6, 2, NAT[2])
	for i in range(-6, 7):
		for j in range(-6, 7):
			var d := Vector2(i, j).length()
			if d <= r + 0.7 and d > r - 0.7 and posmod(int(atan2(j, i) / TAU * 12.0 + 24.0), 2) == 0: Vorm.bx(v, x + i, y0 + h - 1, z + j, 1, 2, 1, NAT[2])

# ------------------------------------------------------------------ onder de parasol

## Een zeehond op een badlaken onder een parasol. 0 en 1 slaapt (de buik gaat op en neer), 2 parasol half dicht, 3 helemaal dicht over
## hem heen, 4 en 5 alleen zijn ogen kijken eronderuit, 6 weer open: bril op zijn voorhoofd.
static func zonnebader(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-14, 17):
		for z in range(-6, 8): v.append({"x": x, "y": 0, "z": z, "k": Palet.MINT[2] if posmod(x + 14, 8) < 4 else Palet.WITHOUT[0]})
	var g: Array = Palet.STEEN
	var bol := 0.5 if k == 1 else 0.0
	var huid: Color = Palet.STEEN[2]
	Vorm.ell(v, 1, 3.6, 1, 8.6, 4.4 + bol, 5.0, huid, {"e": 2.2, "ymin": 1})
	Vorm.ell(v, -7, 3.0, 1, 5.0, 2.6, 2.8, huid, {"e": 2.2, "ymin": 1})
	for z in [-3, 5]: Vorm.tak(v, Vector3(-10, 4, 1), Vector3(-14, 8 if k != 1 else 9, z), 0.9, g[4])      # de staart in de lucht
	Vorm.tak(v, Vector3(4, 2, 5), Vector3(1, 1, 9), 0.9, g[4])
	var hy := 0 if k < 6 else 4
	if hy: Vorm.ell(v, 8, 6, 1, 3.6, 4.0, 3.6, huid, {"e": 2.4, "ymin": 1})
	var n := v.size()
	Vorm.ell(v, 10, 6 + hy, 1, 4.2, 5.2, 4.6, huid, {"e": 2.3, "ymin": 1})
	Vorm.ell(v, 13, 3.8 + hy, 1, 2.0, 2.2, 3.4, Palet.WITHOUT[0], {"e": 2.5, "ymin": 1})
	Vorm.bx(v, 15, 5 + hy, 0, 1, 1, 2, OOG)
	for i in range(0, n):
		if v[i]["k"] == huid and Ruis.heel(v[i]["x"] >> 1, (v[i]["z"] >> 1) + 40 * (v[i]["y"] >> 1), 3) % 7 == 0: v[i]["k"] = g[4]
	if k < 2 or k == 2:
		Vorm.bx(v, 13, 6, -3, 2, 3, 9, Palet.ROZE[3])
		for z in [-2, 2]: Vorm.bx(v, 14, 6, z, 1, 2, 3, Palet.BLAUW[5])
	elif k == 6:
		for z in [-1, 3]:
			Vorm.bx(v, 13, 6 + hy, z - 1, 1, 3, 2, Palet.WITHOUT[0])
			Vorm.bx(v, 14, 6 + hy, z - (1 if z < 0 else 1), 1, 2, 1, OOG)
		Vorm.bx(v, 10, 9 + hy, -3, 3, 2, 9, Palet.ROZE[3])
		for z in [-2, 2]: Vorm.bx(v, 12, 9 + hy, z, 1, 2, 3, Palet.BLAUW[5])
		Vorm.bx(v, 15, 3 + hy, 0, 1, 1, 2, Palet.ROZE[3])
	# de parasol: stok achter hem
	var px := -1
	var pz := -4
	if k in [3, 4, 5]:
		px += 3
		pz += 4
	Vorm.bx(v, px, 0, pz, 1, 31 if k < 3 or k == 6 else 23, 1, Palet.HOUT[2])
	match k:
		2: _doek(v, px, pz, 12.0, 13, 11.0)
		3, 4, 5: _doek(v, px, pz, 11.5, 2 if k == 3 else 3, 20.0)
		_: _doek(v, px, pz, 15.0, 22, 7.0)
	if k in [4, 5]:
		for z in [-2, 2]:
			Vorm.bx(v, 14, 6, z, 1, 3, 3, Palet.WITHOUT[0])
			Vorm.bx(v, 15, 6, z + (0 if k == 4 else 1), 1, 2, 2, OOG)
	return v

## Een parasoldoek met banen: `r` breed, onderrand op `y`, `h` hoog.
static func _doek(v: Array, cx: int, cz: int, r: float, y: int, h: float) -> void:
	for x in range(-16, 17):
		for z in range(-16, 17):
			var d := Vector2(x, z).length()
			if d > r + 0.2: continue
			var baan := posmod(int(floor((atan2(z, x) + 0.2) / TAU * 10.0)), 2) == 0
			var k: Color = Palet.ROZE[2] if baan else Palet.WITHOUT[0]
			var t := d / r
			var yy := y + int(round(h * (1.0 - pow(t, 1.7))))
			var dik := 2 if h < 9.0 else 3
			if t > 0.88: yy -= 1
			for j in dik + (1 if t > 0.88 and posmod(int(floor((atan2(z, x) + 0.2) / TAU * 20.0)), 2) else 0):
				if yy - j >= 0: v.append({"x": cx + x, "y": yy - j, "z": cz + z, "k": k if j == 0 or t > 0.85 else k.darkened(0.12)})
	Vorm.bx(v, cx, y + h, cz, 1, 4, 1, Palet.GEEL[3])

# ------------------------------------------------------------------ in zee

## Een strandbal die ronddobbert, en wie eronder zit. 0 bal, 1 rug, 2 kop met de bal erop, 3 straal, 4 hoge straal, 5 lage straal, 6 bal op de neus.
static func walvis(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	if k == 0:
		_bal(v, 0, 3, 0, 0)
		return v
	var b: Array = Palet.BLAUW
	var hoog: float = float([0, 3, 7, 8, 8, 8, 8][k])
	Vorm.ell(v, -4, hoog - 6.0, 0, 12.5, 9.0, 7.6, b[3], {"e": 2.4, "ymin": 0})
	for q in v:
		if q["x"] > -4 and q["y"] < hoog - 5.0: q["k"] = Palet.BLAUW[0] if q["y"] % 2 else Palet.BLAUW[1]
		elif q["x"] > -1 and q["y"] < hoog - 4.0: q["k"] = b[5]                                              # de mond
		elif Ruis.heel(q["x"] >> 1, (q["z"] >> 1) + (q["y"] >> 1) * 31, 5) % 17 == 0: q["k"] = b[2]
	var n := v.size()
	if k >= 2:
		for z in [-5, 5]:
			Vorm.oog(v, int(hoog) - 4, z, 2, OOG, 0)
		Vorm.bx(v, -19, 0, -1, 3, 4, 3, b[3])
		for s in [-1, 1]: Vorm.ell(v, -19, 5, s * 3.5, 2.0, 1.5, 3.4, b[4], {"e": 2.4})
	for i in 60:
		var h := i * TAU / 60.0
		if Ruis.heel(i, k, 3) % 5: Vorm.bx(v, -4 + cos(h) * 14.5, 0, sin(h) * 9.6, 1, 1, 1, Palet.ZEE[0])
	if k == 1: _bal(v, 2, 7, 0, 1)
	elif k == 2: _bal(v, 0, int(hoog) + 7, 0, 1)
	elif k == 6: _bal(v, 7, int(hoog) + 3, 0, 2)
	else:
		var op: int = {3: 8, 4: 16, 5: 6}[k]
		for i in op: Vorm.bx(v, -1 + (i / 3) % 2, hoog + 2 + i, -1, 2, 1, 2, Palet.ZEE[0] if i % 3 else Palet.ZEE[1])
		var top := int(hoog) + 2 + op
		for q in [[-5, -2], [4, 1], [-1, 5], [0, -5]]:
			Vorm.bx(v, q[0], top - 1, q[1], 1, 2, 1, Palet.ZEE[0])
			Vorm.bx(v, q[0] + signi(q[0]) , top - 4, q[1] + signi(q[1]), 1, 2, 1, Palet.ZEE[1])
		_bal(v, 0, top + 3, 0, k)
	return v

static func _bal(v: Array, x: int, y: int, z: int, draai: int) -> void:
	var n := v.size()
	Vorm.ell(v, x, y, z, 4.2, 4.2, 4.2, Palet.WITHOUT[0], {"e": 2.1})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var h := atan2(q["z"] - z, q["x"] - x) + draai * 0.7
		var s := posmod(int(floor(h / TAU * 6.0)), 6)
		if s % 2 == 0: q["k"] = [Palet.ROOD[1], Palet.GEEL[2], Palet.BLAUW[3]][s / 2]
		if absi(q["y"] - y) >= 4: q["k"] = Palet.GEEL[1]

# ------------------------------------------------------------------ vaste dingen

## De vuurtoren van dit strand, met de deur aan de +z-kant.
const ROODBAND := Color("#E7826F")      ## tussen ROOD[1] en ROOD[2]: hetzelfde rood als de vuurtoren die je vanaf de haven ziet

static func vuurtoren(p := {}) -> Array:
	var v: Array = []
	var aan: bool = p.get("aan", false)
	Vorm.cil(v, 0, 0, 0, 13.0, 2, Palet.STEEN[3])
	Vorm.cil(v, 0, 2, 0, 12.0, 2, Palet.STEEN[2])
	Vorm.spikkel(v, 0, [Palet.STEEN[1], Palet.STEEN[4], Palet.ROTS[1]], 0.35, 3)
	const H := 54
	for y in H:
		var r := lerpf(10.4, 6.6, pow(y / float(H), 0.8))
		var band := (y / 11) % 2 == 1
		var k: Color = ROODBAND if band else Palet.WITHOUT[0]
		for x in range(-11, 12):
			for z in range(-11, 12):
				var d := Vector2(x, z).length()
				if d <= r + 0.15 and d > r - 2.2: v.append({"x": x, "y": y + 4, "z": z, "k": k})
	# vegen op het witte pleister
	for q in v:
		if q["k"] == Palet.WITHOUT[0] and Ruis.vlek(q["x"] * 2 + 40, q["y"] + q["z"] * 2 + 60, 6.0, 4) > 0.72: q["k"] = Palet.WITHOUT[1]
		elif q["k"] == ROODBAND and Ruis.vlek(q["x"] * 2 + 40, q["y"] + q["z"] * 2 + 60, 6.0, 9) > 0.72: q["k"] = Palet.ROOD[1]
	# deur met een luifeltje en twee treden
	Vorm.bx(v, -8, 0, 11, 16, 2, 4, Palet.STEEN[1])
	Vorm.bx(v, -7, 2, 10, 14, 2, 3, Palet.STEEN[1])
	for y in 22:
		var smal := maxi(0, y - 18)
		Vorm.bx(v, -7 + smal, 4 + y, 9, 14 - smal * 2, 1, 2, Palet.WITHOUT[2])
	for y in 19:
		var smal := maxi(0, y - 16)
		Vorm.bx(v, -5 + smal, 4 + y, 11, 10 - smal * 2, 1, 1, Palet.MINT[4] if posmod(y, 1) == 0 else Palet.MINT[3])
	for x in [-3, 0, 3]: Vorm.bx(v, x, 4, 11, 1, 16, 1, Palet.MINT[5])
	Vorm.bx(v, 3, 12, 12, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, -1, 17, 12, 3, 3, 1, Palet.LICHT)
	# raampjes
	for q in [[-1, 34, 1], [-1, 46, 1], [-1, 27, 0], [-1, 40, 0]]:
		var r := lerpf(10.4, 6.6, pow((q[1] - 4) / float(H), 0.8))
		if q[2] == 1:
			Vorm.bx(v, -3, q[1] - 1, int(r) - 1, 6, 8, 2, Palet.WITHOUT[3])
			Vorm.bx(v, -2, q[1], int(r) + 1, 4, 6, 1, Palet.LICHT_D if aan and q[1] == 34 else Palet.BLAUW[3])
			Vorm.bx(v, -2, q[1] + 3, int(r) + 1, 4, 1, 1, Palet.WITHOUT[2])
		else:
			Vorm.bx(v, int(r) - 1, q[1] - 1, -3, 2, 8, 6, Palet.WITHOUT[3])
			Vorm.bx(v, int(r) + 1, q[1], -2, 1, 6, 4, Palet.LICHT if aan else Palet.BLAUW[3])
			Vorm.bx(v, int(r) + 1, q[1] + 3, -2, 1, 1, 4, Palet.WITHOUT[2])
	# omloop met hekje, lampenkamer en dak
	var y0 := H + 4
	Vorm.cil(v, 0, y0 - 2, 0, 7.6, 2, Palet.STEEN[3])
	Vorm.cil(v, 0, y0, 0, 9.6, 2, Palet.STEEN[2])
	for i in 14:
		var h := i * TAU / 14.0
		Vorm.bx(v, cos(h) * 9.0, y0 + 2, sin(h) * 9.0, 1, 3, 1, Palet.STEEN[5])
	for x in range(-10, 11):
		for z in range(-10, 11):
			var d := Vector2(x, z).length()
			if d <= 9.6 and d > 8.6: v.append({"x": x, "y": y0 + 5, "z": z, "k": Palet.STEEN[5]})
	# glas rondom, met de lamp als warme band erachter en witte stijlen ervoor
	for j in 14:
		var gloed := j > 5 and j < 11
		var glas: Color = (Palet.LICHT_D if j == 8 else Palet.LICHT) if gloed else (Palet.LICHT if aan else Palet.WATER[2 if j < 12 else 1])
		Vorm.cil(v, 0, y0 + 2 + j, 0, 5.8, 1, glas)
	for i in 8:
		var h := (i + 0.5) * TAU / 8.0
		Vorm.bx(v, cos(h) * 6.2, y0 + 2, sin(h) * 6.2, 1, 14, 1, Palet.WITHOUT[0])
	Vorm.cil(v, 0, y0 + 16, 0, 7.6, 1, Palet.ROOD[3])
	Vorm.ell(v, 0, y0 + 17, 0, 6.8, 5.6, 6.8, Palet.ROOD[2], {"e": 2.0, "ymin": y0 + 17})
	Vorm.ell(v, 0, y0 + 23, 0, 1.4, 1.4, 1.4, Palet.GEEL[3], {"e": 2.2})
	return v

## Grote ronde stenen om een donker gat in de rots; binnen glinsteren gekleurde stenen. Kijkt naar +z.
static func grotmond(_p := {}) -> Array:
	var v: Array = []
	for x in range(-9, 10):
		for y in 24:
			var d := Vector2(x / 9.4, (y - 6) / 17.0 if y > 6 else 0.0).length()
			if d > 1.0: continue
			# een gang die naar achteren donkerder wordt; de grond binnen is nog een beetje licht
			var kern := Vector2((x + 1.5) / 9.4, (y - 7) / 17.0 if y > 7 else 0.0).length()
			var k: Color = Palet.GROT[5] if kern < 0.52 else (Palet.GROT[4] if kern < 0.74 else Palet.GROT[3])
			if y < 3: k = Palet.GROT[3 if y == 0 else 4]
			v.append({"x": x, "y": y, "z": 0, "k": k})
	# glinsterstenen: groepjes spitse staafjes
	for q in [[-6, 0, 7, Palet.MINT], [-4, 0, 4, Palet.MINT], [5, 0, 5, Palet.ROZE], [7, 0, 8, Palet.ROZE], [3, 17, -5, Palet.BLAUW], [1, 19, -4, Palet.BLAUW]]:
		var rij: Array = q[3]
		for i in absi(q[2]): Vorm.bx(v, q[0], q[1] + (i if q[2] > 0 else -i), 0, 2 if i < absi(q[2]) - 2 else 1, 1, 1, rij[1] if i % 3 else rij[0])
	var ro: Array = Palet.ROTS
	var n := v.size()
	for q in [[-11, 0, 4.6, 5.0], [-11.5, 7, 3.6, 4.4], [-10, 13, 3.4, 3.8], [-7, 18.5, 3.8, 3.4], [-1.5, 22, 4.6, 3.4], [5, 20, 4.0, 3.6], [9, 15, 3.4, 4.0], [11, 8, 3.6, 4.6], [11.5, 0, 4.8, 5.2]]:
		Vorm.ell(v, q[0], q[1], 1, q[2], q[3], 3.6, ro[2], {"e": 2.7, "ymin": 0})
	Vorm.spikkel(v, n, [ro[1], ro[3], ro[1]], 0.4, 5)
	return v

## Bord van aangespoeld hout, met een krabje en streepjes. Kijkt naar +z.
static func krabbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(-7, 0, 0), Vector3(-7, 22, 0), 0.9, Palet.HOUT[4])
	Vorm.tak(v, Vector3(8, 0, 0), Vector3(8, 20, 0), 0.9, Palet.HOUT[4])
	Vorm.bx(v, -11, 9, 1, 24, 6, 2, Palet.HOUT[1])
	Vorm.bx(v, -10, 15, 1, 21, 6, 2, Palet.HOUT[2])
	for i in 24:
		if Ruis.heel(i, 2, 4) % 3 == 0: Vorm.bx(v, -11 + i, 9, 1, 1, 1, 2, Palet.HOUT[3])
	for q in [[-9, 18, 9], [-9, 12, 5]]: Vorm.bx(v, q[0], q[1], 3, q[2], 1, 1, Palet.HOUT[5])
	# het krabje
	var r: Color = Palet.ROOD[2]
	Vorm.bx(v, 3, 13, 3, 5, 3, 1, r)
	for q in [[2, 12], [8, 12], [1, 15], [9, 15], [1, 16], [9, 16], [4, 16], [6, 16]]: Vorm.bx(v, q[0], q[1], 3, 1, 1, 1, r)
	# een zeester als punaise
	for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: Vorm.bx(v, -9 + d[0], 20 + d[1], 3, 1, 1, 1, Palet.HERFST[2])
	return v

# ------------------------------------------------------------------ klein tekenwerk in pixels

## Een pol helmgras: dunne halmen die naar buiten buigen. breed (px), hoog (px), n, zaad, droog (0..1: hoeveel gele halmen).
static func helm(p := {}) -> Art.Plaat:
	var breed: int = p.get("breed", 26)
	var hoog: int = p.get("hoog", 24)
	var n: int = p.get("n", 24)
	var zaad: int = p.get("zaad", 1)
	var droog: float = p.get("droog", 0.35)
	var bw := breed * 2 + 2
	var img := Image.create_empty(bw, hoog + 3, false, Image.FORMAT_RGBA8)
	var groen := [Palet.WEI[5], Palet.LOOF[5], Palet.WEI[4], Palet.WEI[3], Palet.WEI[2]]
	var geel := [Palet.HOUT[4], Palet.ZAND[4], Palet.HOUT[2], Palet.WEI[1], Palet.WEI[0]]
	for i in n:
		var diep := float(i) / maxi(1, n - 1)                 # achterste halmen eerst: donker en hoog
		var x0 := bw / 2.0 + (Ruis.punt(i, 1, zaad) - 0.5) * breed * 0.55
		var buig := (Ruis.punt(i, 2, zaad) - 0.5) * 2.0 * breed * 0.75 + (x0 - bw / 2.0) * 0.6
		var h := hoog * lerpf(1.0, 0.55, diep) * (0.7 + 0.3 * Ruis.punt(i, 3, zaad))
		var rij: Array = geel if Ruis.punt(i, 4, zaad) < droog else groen
		var k: Color = rij[clampi(int(diep * 3.0) + Ruis.heel(i, 5, zaad) % 2, 0, 4)]
		var stap := int(h * 1.6)
		var voet := hoog + 1.0 - pow((x0 - bw / 2.0) / (breed * 0.28), 2.0) * 3.5 * (1.0 - diep * 0.5)      # een ronde pol, geen rechte rand
		for s in stap:
			var t := s / float(stap)
			var x := int(x0 + buig * t * t)
			var y := int(voet - h * (t - 0.18 * t * t * t))
			if x < 0 or y < 0 or x >= bw: continue
			img.set_pixel(x, y, k)
			if t < 0.45 and x + 1 < bw: img.set_pixel(x + 1, y, k.darkened(0.14))
	return Art.Plaat.new(img, -bw / 2, -hoog - 1)

## Een glinstering in de grot, 4 beeldjes.
static func glinster(p := {}) -> Art.Plaat:
	return Teken.vel([[".....", ".....", "..w..", ".....", "....."], ["..w..", "..w..", "wwwww", "..w..", "..w.."], [".....", "..w..", ".www.", "..w..", "....."], [".....", ".....", ".....", ".....", "....."]][int(p.get("beeld", 0)) % 4], {}, -2, -2)

## Een snoer lampions, alleen 's avonds: van (0, 0) naar (breed, val) met `zak` px doorhang.
static func lampions(p := {}) -> Art.Plaat:
	var breed: int = p.get("breed", 120)
	var val_: float = p.get("val", 0)
	var zak: float = p.get("zak", 34)
	var img := Image.create_empty(breed + 12, int(zak) + absi(int(val_)) + 22, false, Image.FORMAT_RGBA8)
	var boog := func(x: float) -> float: return val_ * x / breed + 4.0 * zak * (x / breed) * (1.0 - x / breed)
	for x in breed: img.set_pixel(x + 5, int(boog.call(x)) + 2, Palet.HOUT[4])
	var n: int = p.get("n", 7)
	for i in n:
		var x := int((i + 0.5) * breed / n)
		var y := int(boog.call(x)) + 3
		var k: Array = [[Palet.LICHT, Palet.LICHT_D], [Palet.LICHT_D, Palet.VUUR], [Palet.LICHT, Palet.VUUR]][i % 3]
		for yy in range(0, 10):
			var half: int = [2, 3, 4, 4, 5, 5, 4, 4, 3, 2][yy]
			for xx in range(-half, half + 1):
				var c: Color = k[1] if yy % 3 == 2 or xx == -half or xx == half else k[0]
				if yy in [0, 9]: c = Palet.ROOD[2]
				img.set_pixel(clampi(x + 5 + xx, 0, breed + 11), y + yy, c)
		img.set_pixel(x + 5, y + 10, Palet.ROOD[2])
		img.set_pixel(x + 5, y + 11, Palet.ROOD[2])
	return Art.Plaat.new(img, -5, -2)

## Vliegers in de lucht voor het feest (toestand `vliegers_op`), 4 beeldjes.
static func vliegers(p := {}) -> Art.Plaat:
	var f := int(p.get("beeld", 0))
	var img := Image.create_empty(150, 70, false, Image.FORMAT_RGBA8)
	for q in [[16, 22, 9, Palet.ROOD, 0], [66, 12, 7, Palet.GEEL, 1], [118, 26, 10, Palet.LILA, 2], [92, 44, 6, Palet.MINT, 3]]:
		var fase: float = (f + q[4]) * TAU / 4.0
		var cx: int = q[0] + int(round(cos(fase)))
		var cy: int = q[1] + int(round(sin(fase) * 1.4))
		var r: int = q[2]
		for y in range(-r, r + 5):
			var half := (r + y) * 0.72 if y < 0 else (r + 4 - y) * 0.72 * r / (r + 4.0)
			for x in range(-r, r + 1):
				if absf(x) > half: continue
				var rij: Array = q[3]
				var k: Color = rij[1] if (x < 0) == (y < 0) else rij[2]
				if absf(x) > half - 1.0: k = rij[3]
				img.set_pixelv(Vector2i(cx + x, clampi(cy + y, 0, 69)), k)
		for s in 22:
			var y := cy + r + 5 + s
			var x := cx + int(round(sin(s * 0.45 + fase) * 2.0)) - s / 5
			if y > 69 or x < 0: break
			img.set_pixel(x, y, Palet.WITHOUT[1])
			if s % 6 == 3:
				for d in [-1, 1]: img.set_pixel(clampi(x + d, 0, 149), y, (q[3] as Array)[1])
	return Art.Plaat.new(img, -75, -35)
