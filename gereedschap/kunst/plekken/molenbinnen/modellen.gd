# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de molen binnen: de raderen, de takel, de maalstenen en wie daar tussen woont.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const HOUT := Palet.HOUT
const STEEN := Palet.STEEN
const MEEL := Color("#FFFDF6")
const STANDEN := 9               ## zoveel beeldjes voor drie tanden
const HART := 50                 ## zo hoog zit het midden van het grote rad

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["uil"]

static func tabel() -> Dictionary:
	return {"raderen": raderen, "steenbak": steenbak, "takel": takel, "radenbord": radenbord, "uil": uil,
		"klompen": klompen, "vliering": vliering, "kaas": kaas, "zak": zak, "schoof": schoof, "deurblad": deurblad, "lantaarn_haak": lantaarn_haak,
		"stofjes": stofjes, "wiek": wiek}

# ------------------------------------------------------------------ het raderwerk

## Het grote rad (rechtop, in het vlak x = -9), het kleine rad dat plat op de spil zit, en de loper (de bovenste steen).
## Het voetpunt is de voet van de spil. beeld 0..8 = drie tanden verder; daarna past het weer op het begin.
## rit 0..8 = de derde tik: er zit een muis op een tand, die een rondje meerijdt (van links onder, over de top, naar rechts).
static func raderen(p := {}) -> Array:
	var v: Array = []
	var fase: float = float(p.get("beeld", 0)) / STANDEN
	if p.has("rit"):
		var hoek := -0.25 + int(p["rit"]) * 4.0 / STANDEN * PI / 3.0
		fase = fposmod(int(p["rit"]) * 4.0 / STANDEN, 1.0)
		var my := HART + roundi(sin(hoek) * 23.0)
		var mz := roundi(cos(hoek) * 25.0)
		muis(v, -10, my, mz, false, true)
		# een feestmutsje en een vlaggetje, anders zie je hem niet tegen de donkere planken
		Vorm.bx(v, -10, my + 8, mz - 1, 2, 1, 3, Palet.ROOD[1])
		Vorm.bx(v, -10, my + 9, mz, 1, 2, 1, Palet.ROOD[1])
		Vorm.bx(v, -10, my + 11, mz, 1, 1, 1, Palet.GEEL[1])
		Vorm.bx(v, -9, my + 3, mz - 4, 1, 11, 1, HOUT[1])
		Vorm.bx(v, -9, my + 10, mz - 9, 1, 4, 5, Palet.GEEL[1])
		Vorm.bx(v, -9, my + 11, mz - 9, 1, 2, 1, Palet.GEEL[3])
	_loper(v, fase)
	Vorm.cil(v, 0, 14, 0, 1.6, 10, HOUT[3])
	for y in [16, 17]: Vorm.cil(v, 0, y, 0, 2.2, 1, STEEN[4])
	_plat_rad(v, fase, HART - 28)
	Vorm.cil(v, 0, HART - 24, 0, 2.4, 3, STEEN[4])
	Vorm.cil(v, 0, HART - 21, 0, 1.4, 2, STEEN[3])
	_groot_rad(v, fase, HART)
	return v

static func _groot_rad(v: Array, fase: float, cy: float) -> void:
	var draai := fase * PI / 3.0
	for dz in range(-26, 27):
		for dy in range(-26, 27):
			var r := Vector2(dz, dy).length()
			if r > 24.4: continue
			var h := atan2(dy, dz) - draai
			var tand := absf(fposmod(h / (TAU / 18.0) + 0.5, 1.0) - 0.5) * TAU / 18.0 * r        # afstand tot het hart van een tand
			var arm := absf(fposmod(h / (TAU / 6.0) + 0.5, 1.0) - 0.5) * TAU / 6.0
			var naast := r * sin(arm)
			var naad := absf(fposmod(h / (TAU / 6.0), 1.0) - 0.5) * TAU / 6.0 * r
			var x0 := -11
			var x1 := -8
			var k: Color
			if r > 20.6:
				if tand > 1.9: continue
				k = HOUT[0]
				x0 = -11
				x1 = -9
			elif r >= 15.4:
				k = HOUT[2]
				if r > 19.6 or r < 16.3: k = HOUT[3]
				elif naad < 0.8: k = HOUT[4]
				elif r > 17.4 and r < 18.8 and tand < 0.8: k = STEEN[4]
			elif r > 3.6:
				if naast > 1.9 and not (r > 12.4 and naast < 1.9 + (r - 12.4) * 0.9): continue
				k = HOUT[1] if naast < 1.3 else HOUT[2]
				x0 = -10
				x1 = -9
			else:
				k = HOUT[4]
				x0 = -13
				x1 = -6
			for x in range(x0, x1 + 1): v.append({"x": x, "y": roundi(cy) + dy, "z": dz, "k": k})
	# de as: een ijzeren ring met een houten hart, en naar achteren de muur in
	for dz in range(-3, 4):
		for dy in range(-3, 4):
			var r := Vector2(dz, dy).length()
			if r <= 3.4: v.append({"x": -5, "y": roundi(cy) + dy, "z": dz, "k": STEEN[3] if r > 2.2 else HOUT[2]})
	for x in range(-17, -13):
		for dz in range(-3, 4):
			for dy in range(-3, 4):
				if Vector2(dz, dy).length() <= 3.2: v.append({"x": x, "y": roundi(cy) + dy, "z": dz, "k": HOUT[4]})

static func _plat_rad(v: Array, fase: float, y0: int) -> void:
	var draai := fase * TAU / 3.0
	for x in range(-14, 15):
		for z in range(-14, 15):
			var r := Vector2(x, z).length()
			if r > 13.0: continue
			var h := atan2(z, x) + draai
			var tand := absf(fposmod(h / (TAU / 9.0) + 0.5, 1.0) - 0.5) * TAU / 9.0 * r
			if r > 9.6:
				if tand <= 1.9:
					for y in [1, 2, 3]: v.append({"x": x, "y": y0 + y, "z": z, "k": HOUT[0]})
				continue
			var vak := absf(fposmod(h / (TAU / 3.0) + 0.5, 1.0) - 0.5) * TAU / 3.0 * r
			var k: Color = Palet.ROOD[1] if r > 7.4 else (HOUT[1] if vak < 1.6 else HOUT[2])
			for y in 4: v.append({"x": x, "y": y0 + y, "z": z, "k": k if y == 3 else (Palet.ROOD[2] if y else HOUT[4])})

static func _loper(v: Array, fase: float) -> void:
	var draai := fase * TAU / 3.0
	for x in range(-11, 12):
		for z in range(-11, 12):
			var r := Vector2(x, z).length()
			if r > 10.6: continue
			var h := atan2(z, x) + draai + r * 0.07
			var groef := absf(fposmod(h / (TAU / 9.0) + 0.5, 1.0) - 0.5) * TAU / 9.0 * r
			for y in 5:
				var k: Color = STEEN[1] if groef > 0.8 or r < 3.6 else STEEN[2]
				if r < 3.0: k = STEEN[4]
				if y < 4: k = STEEN[2] if Ruis.punt(int(h * 5.0), y, 3) > 0.25 else STEEN[1]
				v.append({"x": x, "y": 10 + y, "z": z, "k": k})

## De ronde houten bak onder de stenen, met een gootje naar links en een lege zak eronder.
## 0 rust, 1 het klepje bolt op (de molen heeft de hik), 2 een wolkje, 3 een grotere, 4 het wolkje waait uit.
static func steenbak(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-15, 16):
		for z in range(-15, 16):
			var r := Vector2(x, z).length()
			if r > 14.2: continue
			var h := atan2(z, x)
			var duig := posmod(int(floor((h + PI) / TAU * 30.0)), 2)
			for y in 10:
				if r < 12.4 and y < 9: continue
				var c: Color = Palet.MINT[2] if duig else Palet.MINT[1]
				if y in [2, 7]: c = HOUT[3]
				if y == 9: c = Palet.MINT[1] if r > 12.6 else STEEN[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# het gootje aan de kant van +z
	for i in 7:
		for x in range(-3, 4):
			var rand := absi(x) == 3
			for y in (4 if rand else 1): v.append({"x": x, "y": 9 - i / 2 + y - 1, "z": 13 + i, "k": HOUT[3] if rand else HOUT[1]})
	if k == 1 or k == 2:
		Vorm.ell(v, 0, 10.5, 15, 3.4, 2.6, 3.0, MEEL, {"e": 2.2})
	# de zak: leeg en plat, want het meel is op. Bij een hik bolt hij even op
	var n := v.size()
	var bol := 1.4 if k in [2, 3] else 0.0
	Vorm.ell(v, 0, 0.6, 23, 6.2, 2.4 + bol, 5.6, Palet.WITHOUT[1], {"e": 2.4, "ymin": 0})
	Vorm.spikkel(v, n, [Palet.WITHOUT[0], Palet.WITHOUT[2]], 0.18, 2)
	var top := 0
	for i in range(n, v.size()):
		top = maxi(top, v[i]["y"])
		if v[i]["x"] in [3, 4]: v[i]["k"] = Palet.BLAUW[2]
	# de opening: een slappe rand met een donker gat erin
	for x in range(-4, 2):
		for z in range(-3, 4):
			var r := Vector2((x + 1.5) / 3.0, z / 3.4).length()
			if r <= 1.0: v.append({"x": x, "y": top + 1, "z": 23 + z, "k": Palet.WITHOUT[4] if r < 0.62 else Palet.WITHOUT[0]})
	if k >= 2:
		var hoog: int = [0, 0, 15, 21, 28][k]
		var r0: float = [0, 0, 4.5, 6.5, 8.5][k]
		for i in 9:
			var a := i * TAU / 9.0
			if k == 4 and i % 3 == 0: continue
			Vorm.ell(v, 0.0, hoog + sin(a) * r0 * 0.9, 23 + cos(a) * r0, 1.6, [0, 0, 2.4, 2.4, 1.6][k], [0, 0, 2.4, 2.4, 1.6][k], MEEL if i % 2 else Palet.WITHOUT[1], {"e": 2.0})
	return v

# ------------------------------------------------------------------ de takel

## Galg aan de rechter muur met een katrol, touw en een lier. zak: true = er hangt hoog een zak meel, en de zwengel is weg: je ziet alleen het vierkante
## eind van de as. Zonder zak zit de zwengel erop: wat het verhaal niet mist, hoort er gewoon te zijn (eigenaar, 22 december 2026).
static func takel(p := {}) -> Array:
	var v: Array = []
	var zak_: bool = p.get("zak", false)
	# de galg
	Vorm.bx(v, -1, 66, 0, 3, 3, 17, HOUT[2])
	Vorm.bx(v, -1, 68, 0, 3, 1, 17, HOUT[1])
	Vorm.tak(v, Vector3(0, 52, 1), Vector3(0, 65, 9), 1.0, HOUT[3])
	Vorm.bx(v, -1, 50, 0, 3, 18, 2, HOUT[3])
	# de katrol
	for y in range(-4, 5):
		for z in range(-4, 5):
			var r := Vector2(y, z).length()
			if r <= 4.2:
				for x in [0, 1]: v.append({"x": x, "y": 61 + y, "z": 12 + z, "k": STEEN[3] if r > 3.2 else (HOUT[5] if r < 1.2 else HOUT[0])})
	Vorm.bx(v, -1, 61, 12, 1, 6, 1, STEEN[4])
	# touw naar de lier en naar de haak
	var touw: Color = Palet.ZAND[0]
	for y in range(26, 62): v.append({"x": 1, "y": y, "z": 8, "k": touw if y % 3 else Palet.ZAND[3]})
	var haak := 55 if zak_ else 49
	for y in range(haak, 62): v.append({"x": 1, "y": y, "z": 16, "k": touw if y % 3 else Palet.ZAND[3]})
	if zak_:
		var n := v.size()
		Vorm.ell(v, 1, 45, 16, 4.6, 6.6, 4.4, Palet.WITHOUT[1], {"e": 2.7})
		Vorm.spikkel(v, n, [Palet.WITHOUT[0], Palet.WITHOUT[2]], 0.12, 5)
		for i in range(n, v.size()): if v[i]["y"] in [42, 43]: v[i]["k"] = Palet.BLAUW[2]
		Vorm.cil(v, 1, 51, 16, 1.8, 2, Palet.ROOD[2])
		Vorm.cil(v, 1, 53, 16, 3.0, 2, Palet.WITHOUT[0])
	else:
		# de lege haak, groot genoeg om op te vallen
		Vorm.bx(v, 0, 46, 15, 3, 3, 3, Palet.ROOD[2])
		for y in range(33, 46):
			for z in range(10, 23):
				var d := Vector2(z - 16, y - 38)
				var steel := y >= 42 and z in [16, 17]
				if steel or (d.length() > 3.3 and d.length() < 5.3 and not (d.x < 0 and d.y > -0.5) and not (d.y > 3.0 and d.x > 1.5)): v.append({"x": 1, "y": y, "z": z, "k": STEEN[4]})
	# de lier: een trommel tussen twee wangen, met een vierkant eind waar de zwengel op hoort
	for x in [-6, 5]: Vorm.bx(v, x, 17, 0, 2, 12, 11, HOUT[3])
	for x in [-6, 5]: Vorm.bx(v, x, 28, 0, 2, 1, 11, HOUT[1])
	for y in range(-4, 5):
		for z in range(-4, 5):
			if Vector2(y, z).length() > 4.0: continue
			for x in range(-4, 5): v.append({"x": x, "y": 23 + y, "z": 6 + z, "k": (Palet.ZAND[0] if x % 2 else Palet.ZAND[3]) if x > -3 and x < 4 else HOUT[1]})
	Vorm.bx(v, 7, 22, 5, 3, 3, 3, STEEN[2])
	Vorm.verf(v, 9, 9, 23, 23, 6, 6, STEEN[5])
	if not zak_:
		# de zwengel op de as: een bus, een arm schuin omhoog (weg van de ladder, anders zie je hem niet) en een rood handvat dat naar voren steekt
		for y in range(-3, 4):
			for z in range(-3, 4):
				if Vector2(y, z).length() <= 3.3: for x in [9, 10]: v.append({"x": x, "y": 23 + y, "z": 6 + z, "k": STEEN[2]})
		Vorm.verf(v, 10, 10, 22, 24, 5, 7, STEEN[5])
		Vorm.tak(v, Vector3(10, 25, 8), Vector3(10, 32, 15), 1.3, STEEN[3])
		for x in range(10, 17):
			for y in range(-2, 3):
				for z in range(-2, 3):
					if Vector2(y, z).length() <= 2.3: v.append({"x": x, "y": 33 + y, "z": 16 + z, "k": Palet.ROOD[1] if x == 16 else (Palet.ROOD[3] if x in [11, 14] else Palet.ROOD[2])})
	return v

# ------------------------------------------------------------------ aan de muur

## Het bordje naast het rad: een radje en twee regels streepjes, rood omrand.
static func radenbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 15, 17, Palet.ROOD[2])
	Vorm.bx(v, 1, 1, 1, 1, 13, 15, Palet.WITHOUT[0])
	for q in [[2, 3, 13], [4, 3, 10]]: Vorm.verf(v, 1, 1, q[0], q[0], q[1], q[2], Palet.HOUT[5])
	for y in range(6, 13):
		for z in range(4, 13):
			var d := Vector2(z - 8.0, y - 9.5).length()
			var t := absf(fposmod(atan2(y - 9.5, z - 8.0) / (TAU / 6.0) + 0.5, 1.0) - 0.5)
			if d < 1.1: continue
			if d < 2.7 or (d < 3.9 and t < 0.24): Vorm.verf(v, 1, 1, y, y, z, z, Palet.HERFST[3])
	Vorm.bx(v, 0, 15, 8, 1, 3, 1, STEEN[4])
	return v

## Een klein muisje dat naar +x kijkt, met een slaapmuts of niet; `wijst` = een pootje omhoog.
static func muis(v: Array, x: int, y: int, z: int, muts := false, wijst := false, rij := [Palet.STEEN[2], Palet.STEEN[3], Palet.STEEN[4]]) -> void:
	Vorm.ell(v, x, y + 2, z, 2.2, 2.6, 2.2, rij[0], {"e": 2.6, "ymin": y})
	var n := v.size()
	Vorm.ell(v, x + 0.6, y + 5.6, z, 2.6, 2.0, 2.4, rij[0], {"e": 2.6})
	Vorm.bx(v, x + 3, y + 5, z, 1, 1, 1, Palet.ROZE[3])
	Vorm.oog(v, y + 6, z - 2, 1, OOG, n)
	Vorm.oog(v, y + 6, z + 2, 1, OOG, n)
	for dz in [-3, 2]: Vorm.bx(v, x - 1, y + 7, z + dz, 1, 3, 2, rij[1])
	for dz in [-3, 2]: v.append({"x": x, "y": y + 8, "z": z + dz, "k": Palet.ROZE[1]})
	if muts:
		Vorm.bx(v, x - 1, y + 7, z - 1, 3, 1, 3, Palet.WITHOUT[0])
		Vorm.bx(v, x - 1, y + 8, z - 1, 2, 2, 2, Palet.BLAUW[2])
		Vorm.bx(v, x - 2, y + 10, z - 1, 2, 1, 1, Palet.BLAUW[2])
		Vorm.bx(v, x - 3, y + 9, z - 1, 1, 1, 1, Palet.GEEL[1])
	if wijst: Vorm.tak(v, Vector3(x + 2, y + 2, z + 2), Vector3(x + 3, y + 5, z + 1), 0.0, rij[1])

## Een lantaarn aan een haak. Hij hangt vast in de achtergrond, dan blijft hij ook 's avonds helder.
static func lantaarn_haak(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 15, 0, 1, 1, 5, STEEN[5])
	Vorm.bx(v, 0, 12, 4, 1, 4, 1, STEEN[5])
	Vorm.bx(v, -2, 11, 2, 5, 1, 5, STEEN[4])
	Vorm.bx(v, -1, 12, 3, 3, 1, 3, STEEN[3])
	Vorm.bx(v, -2, 4, 2, 5, 1, 5, STEEN[4])
	for q in [[-2, 2], [2, 2], [-2, 6], [2, 6]]: Vorm.bx(v, q[0], 5, q[1], 1, 6, 1, STEEN[4])
	Vorm.bx(v, -1, 5, 3, 3, 6, 3, Palet.LICHT)
	Vorm.verf(v, 1, 1, 5, 8, 4, 4, Palet.VUUR)
	Vorm.verf(v, 0, 0, 5, 8, 5, 5, Palet.VUUR)
	return v

# ------------------------------------------------------------------ wie er zit en wat er staat

## Een uil die onder het meel zit. 0 slaapt, 1 ademt, 2 een oog open, 3 twee ogen, 4 en 5 hij schudt zich uit, 6 schoon en trots, 7 daar komt het meel weer.
static func uil(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var bruin := k in [4, 5, 6]
	var lijf: Array = [Palet.WITHOUT[0], Palet.WITHOUT[1], Palet.WITHOUT[2]] if not bruin else [HOUT[2], HOUT[3], HOUT[4]]
	if k == 7: lijf = [HOUT[1], HOUT[2], HOUT[3]]
	var bol := 0.4 if k == 1 else (0.3 if k == 6 else 0.0)
	var scheef: int = {4: 1, 5: -1}.get(k, 0)
	Vorm.ell(v, 0, 3.6, 0, 3.2 + bol, 4.2, 3.2 + bol, lijf[0], {"e": 2.5, "ymin": 0})
	Vorm.spikkel(v, 0, [lijf[1], lijf[2]], 0.3, 4)
	for q in [[1, 4], [4, 1]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.HERFST[2])
	if k in [4, 5]:
		for q in [[-1, 4], [4, -1]]: Vorm.ell(v, q[0], 5, q[1], 1.4 if q[0] > 0 else 2.0, 2.6, 2.0 if q[0] > 0 else 1.4, lijf[1], {"e": 2.2})
	var n := v.size()
	var y := 9 if k != 6 else 10
	Vorm.ell(v, scheef, y, -scheef, 3.8, 3.0, 3.8, lijf[0], {"e": 2.9})
	for q in [[-3, 3, 3], [-2, 3, 1], [3, -3, 3], [3, -2, 1]]: Vorm.bx(v, q[0] + scheef, y + 2, q[1] - scheef, 1, q[2] + 1, 1, lijf[1])
	# het gezicht zit op de hoek die naar ons toe wijst: een oog op elke kant
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var qx: int = q["x"] - scheef
		var qz: int = q["z"] + scheef
		var a := 0
		if qx >= 3 and qz <= 2: a = qz
		elif qz >= 3 and qx <= 2: a = qx
		else: continue
		var dy: int = q["y"] - y
		if a >= -2 and a <= 2 and absi(dy) <= 1: q["k"] = lijf[0].lerp(Palet.PLEISTER[0], 0.8) if bruin or k == 7 else Color.WHITE
		var rechts: bool = qx >= 3
		var open: bool = k in [3, 6, 7] or (k == 2 and rechts)
		if a in [-1, 0, 1]:
			if open and dy in [0, 1]: q["k"] = Palet.GEEL[2] if a != 0 else OOG
		# een dicht oog is een boogje; de wand loopt schuin, dus de buitenste blokjes zitten een lager (anders kijkt hij boos)
		if not open and ((a in [0, 1] and dy == 0) or (a == -1 and dy == -1)): q["k"] = OOG
	Vorm.bx(v, 3 + scheef, y - 2, 3 - scheef, 1, 2, 1, Palet.GEEL[3])
	if k in [4, 5]:
		for i in 11:
			var a := (i + (0.5 if k == 5 else 0.0)) * TAU / 11.0
			var r := 8.0 if k == 4 else 10.5
			Vorm.ell(v, cos(a) * r, 7 + sin(a * 2.0 + k) * 4.0, sin(a) * r, 1.6 if k == 4 else 1.1, 1.4, 1.6 if k == 4 else 1.1, MEEL if i % 2 else Palet.WITHOUT[1], {"e": 2.0})
	if k == 7:
		for i in 14: Vorm.bx(v, Ruis.heel(i, 1, 5) % 11 - 5, 7 + Ruis.heel(i, 2, 5) % 14, Ruis.heel(i, 3, 5) % 11 - 5, 2, 1, 1, MEEL)
	return v

## Twee klompen waar muisjes in slapen. 0 en 1 de dekentjes gaan op en neer, 2 er komt een muis overeind, 3 de andere ook, 4 "sst!",
## 5 de dekens gaan over hun hoofd.
static func klompen(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for i in 2:
		var z := i * 9
		for x in 14:
			for dz in 7:
				if dz in [0, 6] and (x < 1 or x > 10): continue
				if x == 13 and dz in [1, 5]: continue
				if x == 0 and dz in [1, 5]: continue
				var hoog: int = [4, 4, 4, 4, 4, 4, 4, 5, 6, 6, 5, 4, 4, 5][x]
				var binnen: bool = x in range(1, 8) and dz in range(1, 6)
				for h in hoog:
					if binnen and h >= 2: continue
					var c: Color = Palet.GEEL[2] if h else Palet.GEEL[3]
					if x >= 9 and h == hoog - 1 and dz in [2, 3, 4]: c = Palet.ROOD[1] if (x + dz) % 2 else Palet.WITHOUT[0]
					if binnen: c = HOUT[4]
					v.append({"x": x, "y": h, "z": z + dz, "k": c})
		# het kussen, het dekentje en wie eronder ligt
		var wakker := (i == 1 and k in [2, 3, 4]) or (i == 0 and k in [3, 4])
		var rij: Array = Palet.BLAUW if i else Palet.ROZE
		Vorm.bx(v, 1, 3, z + 1, 2, 1, 5, Palet.WITHOUT[0])
		var bol: float = 0.9 if (k == 0 and i == 1) or (k == 1 and i == 0) else 0.0
		if k == 5: bol = 2.0
		var n := v.size()
		Vorm.ell(v, 4.6 if k != 5 else 3.8, 3.0, z + 3, 3.4 if k != 5 else 4.0, 1.7 + bol, 2.8, rij[1], {"e": 2.6, "ymin": 3})
		for j in range(n, v.size()):
			if posmod(v[j]["x"] + v[j]["z"], 4) == 0: v[j]["k"] = rij[2]
		if wakker: muis(v, 2, 4, z + 3, true, k == 4 and i == 1, [Palet.STEEN[2], Palet.STEEN[3], Palet.STEEN[4]] if i else [HOUT[2], HOUT[3], HOUT[4]])
		elif k != 5:
			# alleen de slaapmuts steekt eruit
			Vorm.bx(v, 1, 4, z + 2, 2, 2, 3, Palet.BLAUW[2] if i else Palet.MINT[2])
			Vorm.bx(v, 0, 5, z + 1, 1, 1, 1, Palet.GEEL[1])
		else: Vorm.bx(v, 0, 5, z + 5, 1, 1, 3, Palet.ROZE[2])
	return v

## De ladder door het luik naar de vliering.
static func vliering(_p := {}) -> Array:
	var v: Array = []
	# de vliering: planken, een gat, het luik staat open tegen de muur
	for x in range(-6, 14):
		for z in range(0, 16):
			if x >= 0 and x <= 11 and z >= 1 and z <= 8: continue
			for y in 3: v.append({"x": x, "y": 60 + y, "z": z, "k": (HOUT[3] if posmod(x, 5) == 0 else HOUT[2]) if y == 2 else HOUT[4]})
	Vorm.bx(v, -6, 57, 14, 20, 3, 2, HOUT[3])
	Vorm.tak(v, Vector3(-4, 44, 1), Vector3(-4, 57, 12), 1.0, HOUT[4])
	for x in 12:
		for y in 11: v.append({"x": x, "y": 63 + y, "z": 0, "k": HOUT[4] if x % 4 == 3 else (Palet.MINT[3] if y in [2, 8] else Palet.MINT[2])})
	for y in 72:
		var z := roundi(9.0 - y * 0.10)
		for x in [0, 10]: Vorm.bx(v, x, y, z, 2, 1, 2, HOUT[1])
		if y % 9 in [5, 6]: Vorm.bx(v, 2, y, z, 8, 1, 2, HOUT[0] if y % 9 == 6 else HOUT[1])
	return v

## Een kaas die van de ladder komt stuiteren (zelfde voetpunt als de vliering). 0 niets, 1 in het luik, 2 .. 7 steeds lager, 8 op de grond,
## 9 een muis zit erop. Los van de ladder, dan blijft die 's avonds in het lamplicht staan.
const KAAS := [[63, 7], [48, 12], [43, 8], [34, 12], [26, 9], [17, 13], [7, 17], [0, 14]]
static func kaas(p := {}):
	var k := int(p.get("beeld", 0))
	if k == 0: return Art.Plaat.new(Image.create_empty(2, 2, false, Image.FORMAT_RGBA8), 0, 0)
	var v: Array = []
	var q: Array = KAAS[mini(k, 8) - 1]
	for x in range(-1, 2):
		for dy in range(-4, 5):
			for dz in range(-4, 5):
				var r := Vector2(dy, dz).length()
				if r > 4.3: continue
				v.append({"x": 5 + x, "y": q[0] + 4 + dy, "z": q[1] + dz, "k": Palet.GEEL[3] if r > 3.3 else Palet.GEEL[1]})
	for g in [[1, -1], [-1, 1], [2, 2], [-2, -2]]: Vorm.verf(v, 6, 6, q[0] + 4 + g[0], q[0] + 4 + g[0], q[1] + g[1], q[1] + g[1], Palet.GEEL[4])
	if k == 9: muis(v, 5, 9, 14, false, true)
	return v

## Een dichtgebonden zak meel die kan lopen. 0 zak, 1 hij gluurt, 2 en 3 stappen, 4 met een sprong.
static func zak(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var y := 0 if k < 2 else 3
	var r: Array = Palet.WITHOUT
	if k >= 2:
		for i in 2:
			var z := -3 if i == 0 else 3
			var x: int = [[0, 0], [0, 0], [2, -2], [-2, 2], [0, 0]][k][i]
			Vorm.bx(v, x - 1, 1, z - 1, 2, 3, 2, Palet.HERFST[2])
			Vorm.bx(v, x - 1, 0, z - 1, 4, 1, 3, Palet.HERFST[3])
	var n := v.size()
	Vorm.ell(v, 0, 5.4 + y, 0, 5.8, 7.6, 5.4, r[1], {"e": 2.7, "ymin": y})
	Vorm.spikkel(v, n, [r[0], r[2]], 0.10, 2)
	for i in range(n, v.size()): if v[i]["y"] in [y + 2, y + 3]: v[i]["k"] = Palet.BLAUW[2]
	# dichtgebonden: een touwtje, en daarboven waaiert de stof uit in plooien (geen vlak deksel, dan is het een kruik)
	Vorm.cil(v, 0, 12 + y, 0, 2.6, 2, Palet.ROOD[2])
	for x in range(-5, 6):
		for z in range(-5, 6):
			var ver := Vector2(x, z).length()
			var plooi := posmod(roundi(atan2(z, x) * 8.0 / TAU), 2)
			for h in 5:
				if ver > 1.8 + h * (0.75 if plooi else 0.45) or h > 3 + plooi - (2 if ver < 1.5 else 0): continue
				v.append({"x": x, "y": 14 + y + h, "z": z, "k": r[0] if plooi else r[2]})
	if k == 0:
		# een aar op de voorkant
		for q in [[5, 0], [6, 0], [7, 0], [8, 0], [9, 0], [10, 0], [7, 1], [7, -1], [9, 1], [9, -1], [8, 2], [8, -2], [10, 2], [10, -2]]: Vorm.oog(v, q[0], q[1], 1, Palet.GEEL[4], n)
		return v
	for z in [-2, 2]: Vorm.oog(v, 8 + y, z, 2, OOG, n)
	if k >= 2:
		for z in [-1, 0, 1]: Vorm.oog(v, 6 + y, z, 1, Palet.ROOD[3], n)
	return v

## Een bos koren, met een touw eromheen: onderaan de halmen, bovenaan dikke aren.
static func schoof(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var hoog: int = p.get("hoog", 24)
	var dik: float = p.get("dik", 1.0)
	var knoop := hoog * 2 / 5
	for x in range(-11, 12):
		for z in range(-11, 12):
			var r := Vector2(x, z).length()
			var aar := posmod(x + (z >> 1) * 2 + (z & 1), 3) != 0
			var top := hoog - (0 if aar else 4) - Ruis.heel(x >> 1, z >> 1, zaad) % 4 - int(r * 0.35)
			for y in top:
				var t := float(y - knoop) / hoog
				var breed := dik * (4.0 + (absf(t) * 6.0 if t < 0.0 else minf(t * 13.0, 5.0)))
				if r > breed or r < breed - 2.4 and y < top - 2: continue
				var k: Color
				if y > hoog * 0.62 and aar: k = Palet.GEEL[1] if Ruis.punt(x, z, zaad) > 0.35 else Palet.GEEL[2]
				elif y > hoog * 0.62: k = Palet.GEEL[3]
				else: k = Palet.GEEL[2] if posmod(x - z, 3) else Palet.GEEL[3]
				if y in [knoop - 1, knoop, knoop + 1]: k = Palet.ROOD[2] if y == knoop else Palet.ROOD[1]
				v.append({"x": x, "y": y, "z": z, "k": k})
	return v

## Het deurblad, open de kamer in (langs x).
static func deurblad(p := {}) -> Array:
	var v: Array = []
	var breed: int = p.get("breed", 13)
	for x in breed:
		for y in 27:
			var k: Color = Palet.MINT[2] if (x / 3) % 2 else Palet.MINT[1]
			if y in [12, 13]: k = Palet.MINT[3]
			if x in [0, breed - 1]: k = Palet.MINT[3]
			if y in [4, 5, 21, 22] and x < breed - 4: k = STEEN[4]
			for z in 2: v.append({"x": x, "y": y, "z": z, "k": k})
	Vorm.bx(v, breed - 3, 14, 2, 1, 3, 1, Palet.GEEL[3])
	return v

# ------------------------------------------------------------------ getekend

## Meelstof in de lichtstraal, 8 beeldjes: puntjes die langzaam zakken. De straal loopt van (x0 .. x1, 0) naar (u0 .. u1, hoog).
static func stofjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var b: int = p.get("breed", 100)
	var h: int = p.get("hoog", 150)
	var baan: Array = p.get("baan", [0, b, 0, b])
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for i in 34:
		var t := fposmod(Ruis.punt(i, 1, 7) + float(k) / 8.0, 1.0)
		var y := h * (0.02 + 0.84 * Ruis.punt(i, 4, 7)) + 14.0 * t
		var f := y / h
		var x := lerpf(lerpf(baan[0], baan[2], f), lerpf(baan[1], baan[3], f), 0.08 + 0.84 * Ruis.punt(i, 2, 7)) + 3.0 * sin((t + Ruis.punt(i, 3, 7)) * TAU) - 5.0 * t
		var sterk := sin(t * PI)
		if sterk < 0.3 or x < 0 or y < 0 or x >= b - 1 or y >= h - 1: continue
		img.set_pixel(int(x), int(y), MEEL)
		if i % 3 == 0 and sterk > 0.55:
			img.set_pixel(int(x) + 1, int(y), MEEL)
			img.set_pixel(int(x), int(y) + 1, Palet.GEEL[0])
	return Art.Plaat.new(img, 0, 0)

## Een wiek die je door het ronde raam ziet, 9 beeldjes voor een kwart slag.
static func wiek(p := {}) -> Art.Plaat:
	var r: int = p.get("r", 18)
	var h0 := -float(p.get("beeld", 0)) / 9.0 * PI / 2.0 + 0.55
	var img := Image.create_empty(r * 2 + 1, r * 2 + 1, false, Image.FORMAT_RGBA8)
	var hart := Vector2(r + 30, r + 34)
	for y in r * 2 + 1:
		for x in r * 2 + 1:
			if Vector2(x - r, y - r).length() > r: continue
			for w in 4:
				var u := Vector2.from_angle(h0 + w * PI / 2.0)
				var q := Vector2(x, y) - hart
				var a := q.dot(u)
				var b := q.dot(Vector2(-u.y, u.x))
				if a < 4: continue
				var k = null
				if absf(b) < 1.6: k = HOUT[4]
				elif b > 0 and b < 13 and a > 9:
					k = Palet.WITHOUT[0]
					if b > 11.4: k = HOUT[3]
					elif int(a) % 7 == 0: k = Palet.WITHOUT[2]
					elif absf(b - 6.0) < 0.6: k = Palet.WITHOUT[2]
				if k != null: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -r, -r)
