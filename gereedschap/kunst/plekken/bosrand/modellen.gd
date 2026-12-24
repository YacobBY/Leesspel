# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de bosrand. `beeld` kiest het bewegingsplaatje.
## Grote dingen zijn voxels; de kleine bewoners zijn getekend met letters (kleuren in K).
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")

const SCHORS := [Color("#A98566"), Color("#8E6B53"), Color("#775848"), Color("#614740")]
const DONKER := Color("#54403F")
const HOL := Color("#5B4540")

## Letters van de tekeningen, naast die van Palet.LETTERS.
const K := {
	"x": Color("#4A3F47"), "0": Color("#7D5F55"), "1": Color("#EBD3B5"), "2": Color("#D2AF8E"), "3": Color("#B78F72"),
	"4": Color("#FBEBD8"), "5": Color("#F3A9BA"), "6": Color("#E0879E"), "n": Color("#5F5068"), "N": Color("#7E6C88"), "M": Color("#9A88A3"),
	"q": Color("#5B4A55"), "h": Color("#54403F"), "D": Color("#5D9E8D"), "d": Color("#7ABCA6"), "f": Color("#9DD5BF"), "F": Color("#4B7F77"),
	"7": Palet.BLAUW[2], "8": Palet.BLAUW[3], "9": Palet.BLAUW[5], "L": Palet.LICHT, "l": Palet.LICHT_D, "u": Color("#A9763F"), "U": Color("#7A5B45"), "j": Color("#D0A87A"), "J": Color("#B98F62"),
}

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["rook", "specht", "eekhoorn", "stof", "vuurvlieg", "vlieger", "bij"]

static func tabel() -> Dictionary:
	return {"reus": reus, "ladder": ladder, "wijzer": wijzer, "holen": holen, "deur": deur, "wortels": wortels, "pijp": pijp, "rook": rook,
		"specht": specht, "eekhoorn": eekhoorn, "raam": raam, "paddohuis": paddohuis, "paddo_klein": paddo_klein, "stof": stof, "vuurvlieg": vuurvlieg, "vlieger": vlieger, "bij": bij, "varens": varens, "vingerhoed": vingerhoed}

# ------------------------------------------------------------------ hulpjes

static func _doek(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

## Teken letters op een doek; (x, y) = linksboven. `masker` (Callable(x, y) -> bool) laat pixels weg.
static func _zet(img: Image, x: int, y: int, rijen: Array, masker = null) -> void:
	for j in rijen.size():
		var r: String = rijen[j]
		for i in r.length():
			if r[i] == "." or r[i] == " ": continue
			_stip(img, x + i, y + j, K.get(r[i], Palet.LETTERS.get(r[i])), masker)

static func _stip(img: Image, x: int, y: int, k: Color, masker = null) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	if masker != null and not masker.call(x, y): return
	img.set_pixel(x, y, k)

static func _plak(img: Image, q: Art.Plaat, x: int, y: int) -> void:
	img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(x + q.dx, y + q.dy))

## Letters met een randje eromheen, als los plaatje; het beeld is aan elke kant een pixel groter.
static func _figuur(rijen: Array, eigen := {}) -> Image:
	var b := 0
	for r: String in rijen: b = maxi(b, r.length())
	var img := _doek(b + 2, rijen.size() + 2)
	for y in rijen.size():
		var r: String = rijen[y]
		for x in r.length():
			if r[x] != ".": img.set_pixel(x + 1, y + 1, eigen.get(r[x], K.get(r[x], Palet.LETTERS.get(r[x]))))
	_omlijn(img)
	return img

static func _leg(img: Image, q: Image, x: int, y: int, masker = null) -> void:
	for yy in q.get_height():
		for xx in q.get_width():
			if q.get_pixel(xx, yy).a > 0.0: _stip(img, x + xx, y + yy, q.get_pixel(xx, yy), masker)

## Snij de lege randen eraf: kleiner, en een tik telt alleen waar iets te zien is.
static func _knip(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Een randje om een tekening, net als om de voxeldingen: de pixel erbinnen, maar donker.
static func _omlijn(img: Image) -> void:
	var oud := img.duplicate() as Image
	var b := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in b:
			if oud.get_pixel(x, y).a > 0.0: continue
			for o: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + o
				if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h or oud.get_pixel(q.x, q.y).a == 0.0: continue
				var c := oud.get_pixel(q.x, q.y)
				img.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58))
				break

# ------------------------------------------------------------------ de oude boom met de hut

## De reus: dikke stam, een tak over het bospad, en de boomhut van de Vliegers.
static func reus(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 4)
	# stam met wortels
	Vorm.cil(v, 0, 0, 0, 11.0, 3, SCHORS[1], 10.0)
	Vorm.cil(v, 0, 3, 0, 9.6, 8, SCHORS[1], 8.4)
	Vorm.cil(v, 0, 11, 0, 8.4, 46, SCHORS[1], 6.0)
	for q in [[1.0, 0.25, 19], [0.35, 1.0, 18], [-0.6, 0.9, 16], [0.95, -0.5, 17]]:
		var r := Vector3(q[0], 0, q[1]).normalized()
		Vorm.tak(v, r * 7.0 + Vector3(0, 8, 0), r * 13.0 + Vector3(0, 2, 0), 2.4, SCHORS[1])
		Vorm.tak(v, r * 12.0 + Vector3(0, 2, 0), r * float(q[2]) + Vector3(0, 0, 0), 1.4, SCHORS[1])
	# takken; de lange buigt over het pad en rust in de berk
	Vorm.tak(v, Vector3(0, 48, 0), Vector3(-14, 62, -2), 3.0, SCHORS[1])
	Vorm.tak(v, Vector3(0, 50, 0), Vector3(4, 68, -8), 3.0, SCHORS[1])
	var boog := [Vector3(0, 40, -3), Vector3(10, 46, -15), Vector3(21, 48, -27), Vector3(30, 46, -36), Vector3(39, 40, -44)]
	for i in 4: Vorm.tak(v, boog[i], boog[i + 1], [3.4, 3.0, 2.4, 1.7][i], SCHORS[1])
	Vorm.tak(v, Vector3(24, 48, -30), Vector3(26, 64, -33), 1.6, SCHORS[1])
	Vorm.tak(v, Vector3(14, 48, -19), Vector3(12, 62, -22), 1.8, SCHORS[1])
	# schors: lange strepen omhoog
	for q in v:
		var s := Ruis.punt(int(q["x"]) - int(q["z"]) * 3, int(q["y"]) / 9, zaad)
		q["k"] = SCHORS[0 if s > 0.80 else (2 if s < 0.34 else 1)]
		if q["y"] < 7 and Ruis.vlek(q["x"], q["z"] + q["y"], 4.0, zaad) > 0.62: q["k"] = Palet.MOS[3]
	# het gebladerte; achter en boven de hut
	for q in [[-22, 60, 6, 13, 10, 0.0], [-16, 72, -4, 15, 11, 0.05], [0, 84, -6, 15, 11, 0.09], [-10, 62, -14, 12, 9, -0.06], [-6, 72, 12, 12, 9, 0.03],
			[14, 81, -18, 12, 9, 0.02], [6, 70, -26, 10, 8, -0.08], [27, 66, -30, 12, 9, 0.05], [20, 60, -34, 9, 7, -0.06], [36, 58, -40, 9, 7, 0.0],
			[-28, 50, 10, 9, 8, -0.05], [12, 86, -26, 12, 9, 0.10]]:
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[3], Palet.LOOF, {"zaad": zaad + int(q[0]), "licht": q[5] - 0.10, "ruw": 0.34})
	_hut(v)
	return v

static func _hut(v: Array) -> void:
	# het plateau, met schoren naar de stam
	for x in range(5, 34):
		for z in range(-13, 14):
			var naad := posmod(z, 5) == 0
			Vorm.bx(v, x, 40, z, 1, 2, 1, Palet.HOUT[3] if naad else Palet.HOUT[2 if posmod(z, 10) < 5 else 1])
	for x in range(5, 34): Vorm.bx(v, x, 38, 13, 1, 2, 1, Palet.HOUT[4])
	for z in range(-13, 14): Vorm.bx(v, 33, 38, z, 1, 2, 1, Palet.HOUT[4])
	Vorm.tak(v, Vector3(4, 22, 4), Vector3(24, 39, 9), 1.2, Palet.HOUT[4])
	Vorm.tak(v, Vector3(6, 22, 0), Vector3(31, 39, -6), 1.2, Palet.HOUT[4])
	# het huisje
	for y in range(42, 57):
		for x in range(9, 28):
			for z in range(-10, 11):
				if x > 9 and x < 27 and z > -10 and z < 10: continue
				var s := x if z == 10 else z
				var hoek := (x == 27 or x == 9) and (z == 10 or z == -10)
				v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[3] if hoek else (Palet.HOUT[4] if posmod(s, 4) == 0 else Palet.HOUT[1 + Ruis.heel(s >> 2, 3, 7) % 2])})
	_bootdak(v)
	# de deur, met een maantje erin
	Vorm.verf(v, 27, 27, 42, 53, -9, -2, Palet.HOUT[5])
	Vorm.verf(v, 27, 27, 42, 52, -8, -3, Palet.MINT[3])
	for z in [-6, -4]: Vorm.verf(v, 27, 27, 42, 52, z, z, Palet.MINT[4])
	Vorm.verf(v, 27, 27, 46, 46, -4, -4, Palet.GEEL[2])
	# het raam
	Vorm.verf(v, 27, 27, 44, 53, 0, 8, Palet.WITHOUT[1])
	Vorm.verf(v, 27, 27, 45, 52, 1, 7, DONKER)
	# leuning langs de open kant
	for z in [-13, -5, 13]: Vorm.bx(v, 33, 42, z, 1, 8, 1, Palet.HOUT[3])
	for z in range(3, 14): Vorm.bx(v, 33, 48, z, 1, 1, 1, Palet.HOUT[1])
	Vorm.bx(v, 33, 42, 3, 1, 8, 1, Palet.HOUT[3])
	for x in range(5, 34): Vorm.bx(v, x, 48, 13, 1, 1, 1, Palet.HOUT[1])
	for x in [5, 14, 24]: Vorm.bx(v, x, 42, 13, 1, 8, 1, Palet.HOUT[3])

	# een lampje op de achterste paal
	Vorm.bx(v, 32, 50, -14, 3, 1, 3, Palet.HOUT[5])
	Vorm.bx(v, 32, 51, -14, 3, 3, 3, Palet.LICHT)
	for q in [[32, -12], [34, -12], [34, -14]]: Vorm.verf(v, q[0], q[0], 51, 53, q[1], q[1], Palet.HOUT[5])
	Vorm.bx(v, 32, 54, -14, 3, 1, 3, Palet.DAKPAN[3])
	Vorm.bx(v, 33, 55, -13, 1, 1, 1, Palet.DAKPAN[2])

## Halve breedte van de boot op plek t (0 = boeg, 1 = spiegel) en hoogte j (0 = boord, 1 = kiel); zie `_romp` van de boomhut.
static func _romp(t: float, j: float) -> float:
	return 11.0 * pow(clampf(t / 0.62, 0.0, 1.0), 0.62) * (1.0 - 0.14 * pow(maxf(0.0, t - 0.6) / 0.4, 2.0)) * pow(maxf(0.0, 1.0 - pow(j, 2.3)), 0.5)

## Hetzelfde dak als bij de boomhut van dichtbij, maar kleiner: een rode roeiboot op zijn kop, boeg naar rechtsachter.
static func _bootdak(v: Array) -> void:
	var lang := 33
	for i in lang:
		var t := (i + 0.5) / lang
		var h := 10.0 + 2.0 * pow(1.0 - t, 2.0)
		var y0 := 56 - roundi(2.0 * pow(1.0 - t, 3.0))
		for j in ceili(h):
			var w := _romp(t, j / h)
			var w2 := _romp(t, (j + 1.0) / h) if j + 1 < h else -1.0
			for x in range(ceili(18 - w), floori(18 + w) + 1):
				var af := absf(x - 18)
				if af < w - 1.6 and af < w2 - 0.2 and i > 1 and i < lang - 2: continue
				var c: Color = Palet.WITHOUT[0]
				if j > 0:
					var baan := (j - 1) / 3
					c = Palet.ROOD[1] if baan % 2 == 0 else Palet.ROOD[2]
					if (j - 1) % 3 == 0: c = Palet.ROOD[3]
					if Ruis.punt(i / 7 + baan * 7, baan, 5) < 0.16: c = c.lerp(Palet.ROOD[0], 0.55)
				if x > 18 and i in range(8, 14) and j in range(4, 8): c = Palet.HOUT[4] if i in [8, 13] else Palet.HOUT[2]      # de lap op het lek
				if i == lang - 1: c = Palet.HOUT[3] if j % 4 == 0 else Palet.HOUT[2]
				v.append({"x": x, "y": y0 + j, "z": i - 18, "k": c})
		Vorm.bx(v, 18, y0 + ceili(h) - 1, i - 18, 1, 2, 1, Palet.WITHOUT[0] if i % 7 else Palet.WITHOUT[2])
	# het roer, en de schoorsteen met zijn hoed
	for y in range(57, 73):
		for z in range(15, 17 + (0 if y < 66 else mini(3, (y - 64) / 2))): v.append({"x": 18, "y": y, "z": z, "k": Palet.WITHOUT[0] if y > 70 else Palet.BLAUW[3]})
	Vorm.cil(v, 18, 66, 9, 1.6, 6, Palet.STEEN[4])
	Vorm.cil(v, 18, 72, 9, 2.7, 1, Palet.GEEL[4])
	Vorm.cil(v, 18, 73, 9, 1.4, 1, Palet.GEEL[2])

## De touwladder, langs z, hangt aan (0, 40, 0) naar beneden. neer: true hangt hij tot de grond, anders ligt hij opgerold.
static func ladder(p := {}) -> Array:
	var v: Array = []
	if p.get("neer", false):
		for y in range(0, 41):
			var w := 1 if y % 9 in [4, 5] else 0
			for z in [-4, 4]: v.append({"x": 0, "y": y, "z": z + w, "k": Palet.ZAND[2 if y % 3 else 3]})
			if y % 5 == 1: Vorm.bx(v, 0, y, -3 + w, 1, 2, 7, Palet.HOUT[1])
		return v
	# opgehaald: drie sporten hangen er nog, de rest ligt boven op een rol
	for y in range(27, 41):
		for z in [-4, 4]: v.append({"x": 0, "y": y, "z": z, "k": Palet.ZAND[2 if y % 3 else 3]})
		if y % 5 == 2: Vorm.bx(v, 0, y, -3, 1, 2, 7, Palet.HOUT[1])
	Vorm.bx(v, 0, 23, 4, 1, 4, 1, Palet.ZAND[3])
	Vorm.bx(v, 0, 25, -4, 1, 2, 1, Palet.ZAND[3])
	for z in range(-5, 6):
		for q in [[-2, 0], [-1, 0], [-3, 1], [-2, 1], [-1, 1], [0, 1], [-2, 2], [-1, 2]]:
			v.append({"x": q[0], "y": 42 + q[1], "z": z, "k": Palet.HOUT[2] if posmod(z, 3) else Palet.ZAND[3]})
	return v

## Een vlieger die in de boom is blijven hangen, met zijn staart.
## Zij zit vast in het blad: links en rechtsonder steekt er een toefje overheen.
## beeld: 0 rust, 1 een jong vogeltje kijkt over de rand, 2 snavel open, 3 ogen dicht.
static func vlieger(p := {}) -> Art.Plaat:
	var pl := Teken.vel([
		"..........q..........", ".........qrq.........", "........qrryq........", ".......qrrryyq.......", "......qrrrryyyq......", ".....qrrrrryyyyq.....",
		"....qrrrrrryyyyyq....", "...qRRRRRRRYYYYYYq...", "....qyyyyyybbbbbq....", ".....qyyyyybbbbq.....", ".....qyyyyybbbbq.....", "......qyyyybbbq......", "......qyyyybbbq......",
		".......qyyybbq.......", ".......qyyybbq.......", "........qyybq........", "........qyybq........", ".........qyq.........", ".........qyq.........", "..........q..........", "..........U..........", ".........pU..........",
		"........ppUp.........", ".........pUpp........", "...........Up........", "...........U.........", "..........bUb........", ".........bbUbb.......", "..........U..........", ".........U...........", "........rUr..........", ".......rrUrr........."], K)
	var img := _doek(31, 40)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(5, 2))
	var toef := _doek(31, 40)
	for q: Array in [[5, 9, 3.6], [9, 12, 3.0], [3, 13, 3.0], [23, 17, 3.4], [27, 14, 2.8], [20, 20, 2.6]]:
		for y in 40:
			for x in 31:
				var d := Vector2(x - q[0], (y - q[1]) * 1.25)
				if d.length() > q[2]: continue
				var t := 2.6 - (d.x - d.y) * 0.22 + (Ruis.punt(x >> 1, y, 7) - 0.5) * 1.6
				toef.set_pixel(x, y, Palet.LOOF[clampi(roundi(t), 1, 4)])
	_omlijn(toef)
	_leg(img, toef, 0, 0)
	var k := int(p.get("beeld", 0))
	if k == 0: return Art.Plaat.new(img, pl.dx - 5, pl.dy - 2)
	var groot := _doek(31, 46)
	groot.blend_rect(img, Rect2i(0, 0, 31, 40), Vector2i(0, 6))
	_leg(groot, _figuur([
		"...bb.b..", "..bbbbb..", ".bbbbbbb.", ".bwbbbwb.", ".wxwbwxw." if k != 3 else ".xxxbxxx.", ".wwwywww.", ".wwyyyww." if k != 2 else ".wyRRRyw.", "..wwyww.." if k != 2 else "..wyyyw.."]), 11, 0)
	return Art.Plaat.new(groot, pl.dx - 5, pl.dy - 8)

# ------------------------------------------------------------------ de wegwijzer

## Drie armen: naar het bos (boompje), naar voren naar de vijver (visje) en naar links naar de bijen (streepjes).
static func wijzer(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 0, -1, 3, 35, 3, Palet.HOUT[3])
	Vorm.spikkel(v, 0, [Palet.HOUT[4], Palet.HOUT[2]], 0.16, 3)
	Vorm.bx(v, -2, 0, -2, 5, 2, 5, Palet.HOUT[4])
	Vorm.bx(v, -2, 35, -2, 5, 1, 5, Palet.HOUT[4])
	Vorm.bx(v, -1, 36, -1, 3, 1, 3, Palet.HOUT[2])
	# naar het bos: langs -z, op de zonkant
	Vorm.bx(v, 2, 26, -13, 1, 7, 17, Palet.HOUT[1])
	for k in 4: Vorm.bx(v, 2, 26 + k, -14 - k, 1, 7 - 2 * k, 1, Palet.HOUT[1])
	Vorm.verf(v, 2, 2, 26, 26, -14, 4, Palet.HOUT[2])
	Vorm.bx(v, 3, 28, 0, 1, 3, 3, Palet.LOOF[4])
	Vorm.bx(v, 3, 31, 1, 1, 1, 1, Palet.LOOF[4])
	Vorm.bx(v, 3, 27, 1, 1, 1, 1, Palet.HOUT[5])
	for k in 3: Vorm.bx(v, 3, 29, -4 - k * 4, 1, 1, 3, Palet.HOUT[5])
	# naar de vijver: langs +x
	Vorm.bx(v, -4, 17, 2, 18, 7, 1, Palet.HOUT[1])
	for k in 4: Vorm.bx(v, 14 + k, 17 + k, 2, 1, 7 - 2 * k, 1, Palet.HOUT[1])
	# een visje: vlak op het hout geverfd, dan blijft de vorm scherp
	for q in [[-1, 20, 4, 1], [0, 21, 2, 1], [0, 19, 2, 1], [-2, 20, 1, 1], [-3, 19, 1, 1], [-3, 21, 1, 1]]: Vorm.verf(v, q[0], q[0] + q[2] - 1, q[1], q[1], 2, 2, Palet.BLAUW[3])
	Vorm.verf(v, 1, 1, 20, 20, 2, 2, Palet.WITHOUT[0])
	for k in 2: Vorm.bx(v, 5 + k * 4, 20, 3, 3, 1, 1, Palet.HOUT[5])
	# naar de bijen: langs +z
	Vorm.bx(v, 2, 8, -4, 1, 7, 17, Palet.HOUT[1])
	for k in 4: Vorm.bx(v, 2, 8 + k, 13 + k, 1, 7 - 2 * k, 1, Palet.HOUT[1])
	for k in 5: Vorm.bx(v, 3, 10, 7 + k, 1, 3, 1, Palet.GEEL[2] if k % 2 == 0 else Palet.HOUT[6])
	Vorm.bx(v, 3, 13, 8, 1, 1, 2, Palet.WATER[0])
	for k in 2: Vorm.bx(v, 3, 11, k * 4 - 2, 1, 1, 3, Palet.HOUT[5])
	return v

# ------------------------------------------------------------------ de konijnenberg

const KONIJN := [
	".22.....22.", "2222...2222", "2552...2552", "2552...2552", "2552...2552", "2552...2552", ".252...252.", ".222222222.", "22222222222", "2wx22222xw2", "2xx22222xx2", "2xx22622xx2",
	"52111611125", "21111x11112", ".2111w1112.", "..2222222..", ".222222222.", ".222444222.", "22244444222", "22244444222", "22244444222", "22244444222"]
## Mevrouw Konijn in haar badjas, met krulspelden. MEV_ZEGT is met haar mond open.
const MEV := [
	"...656.656.656...", "...5w5.5w5.5w5...", "...656.656.656...", "....222222222....", "..0222222222220..", ".022200222002220.", ".0520xx222xx0250.", ".0520xw222wx0250.", ".052022666220250.", ".00.0211x1120.00.", "....021111120....",
	"...05555555550...", "..0555w555w5550..", "..05w555w555w50..", "..0555w555w5550..", "..05w555w555w50..", "..0555w555w5550..", "..05w555w555w50.."]
const MEV_ZEGT := [
	"...656.656.656...", "...5w5.5w5.5w5...", "...656.656.656...", "....222222222....", "..0202222222020..", ".022220222022220.", ".0520xx222xx0250.", ".0520xw222wx0250.", ".052022666220250.", ".00.021xxx120.00.", "....021x6x120....",
	"...05551115550...", "..0555w555w5550..", "..05w555w555w50..", "..0555w555w5550..", "..05w555w555w50..", "..0555w555w5550..", "..05w555w555w50.."]
## De mol die ook graag een konijn wil zijn: kartonnen oren op een band, over zijn blauwe helm. MOL_KAAL is hij zonder oren (vanaf aflevering 2).
const MOL_LIJF := [
	"NNNNNNNNNNNNN", "NNwwNNNNNwwNN", "NNwxNNNNNxwNN", "NNNNN555NNNNN", "NNNNN565NNNNN", ".NNNNNNNNNNN.", ".MNNxxxxxNNM.", "..NNNNNNNNN..", ".NNNMMMMMNNN.", "NNNMMMMMMMNNN", "NNNMMMMMMMNNN", "NNNMMMMMMMNNN"]
const MOL := [
	".ww.......ww.", "wwww.....wwww", "w55w.....w55w", "w55w.....w55w", "w55w.....w55w", "w55w.....w55w", ".w5w88777w5w.", ".jjjjjjjjjjj.", ".88889988877.", "8888879888887", "9999999999999"] + MOL_LIJF
const MOL_KAAL := [
	"....88777....", "..888888777..", ".88999888877.", ".88879988877.", "8888877888887", "9999999999999"] + MOL_LIJF

static func _gat(img: Image, cx: int, cy: int, rx: float, ry: float) -> void:
	for y in range(-ceili(ry) - 2, ceili(ry) + 3):
		for x in range(-ceili(rx) - 2, ceili(rx) + 3):
			var d := Vector2(x / rx, y / ry).length()
			var rand := Vector2(x / (rx + 1.6), y / (ry + 1.6)).length()
			if d < 1.0: _stip(img, cx + x, cy + y, HOL if y > -ry * 0.35 or Vector2(x / rx, (y + 2.5) / ry).length() < 1.0 else Color("#47353A"))
			elif rand < 1.0: _stip(img, cx + x, cy + y, Palet.AARDE[1] if y > 0 else Palet.AARDE[3])
	# het hoopje zand dat eruit is gegooid
	for y in range(0, 7):
		var w := rx * 0.9 + y * 1.1
		for x in range(-int(w), int(w) + 1):
			if y > 4 and absf(x) > w - 3.0: continue
			_stip(img, cx + x, cy + int(ry * 0.72) + y, Palet.ZAND[1] if x > 1 and y < 4 else (Palet.ZAND[2] if y < 5 else Palet.ZAND[4]))

## Wie uit een gat komt: onder de rand van het gat zie je hem niet. `op` = zoveel pixels steekt hij eruit.
static func _uit_gat(img: Image, cx: int, cy: int, rx: float, ry: float, rijen: Array, op: int) -> void:
	var q := _figuur(rijen)
	var bodem := cy + int(ry * 0.72)
	_leg(img, q, cx - q.get_width() / 2, bodem - op, func(x: int, y: int) -> bool: return y < bodem and (y < cy or absf(x - cx) < rx))

## Twee gaten. 0 leeg, 1 oren links, 2 kop links, 3 oren rechts, 4 kop rechts, 5 weer oren links, en rechts heel witte oren,
## 6 dat is een mol, 7 de mol zwaait, 8 rechts een blauwe helm, 9 de mol zonder oren, 10 en hij zwaait.
static func holen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _doek(58, 50)
	const L := [15, 30, 8.0, 8.0]
	const R := [38, 35, 9.0, 9.0]
	_gat(img, L[0], L[1], L[2], L[3])
	_gat(img, R[0], R[1], R[2], R[3])
	if k in [1, 5]: _uit_gat(img, L[0], L[1], L[2], L[3], KONIJN, 8)
	if k == 8: _uit_gat(img, L[0], L[1], L[2], L[3], KONIJN, 8)
	if k in [2, 6, 7, 9, 10]: _uit_gat(img, L[0], L[1], L[2], L[3], KONIJN, 19)
	if k in [3, 5]: _uit_gat(img, R[0], R[1], R[2], R[3], KONIJN if k == 3 else MOL, 8)
	if k == 4: _uit_gat(img, R[0], R[1], R[2], R[3], KONIJN, 20)
	if k in [6, 7]: _uit_gat(img, R[0], R[1], R[2], R[3], MOL, 24)
	if k == 8: _uit_gat(img, R[0], R[1], R[2], R[3], MOL_KAAL, 8)
	if k in [9, 10]: _uit_gat(img, R[0], R[1], R[2], R[3], MOL_KAAL, 19)
	if k in [7, 10]: _leg(img, _figuur(["5.5.", "555.", ".NN.", "..NN"]), R[0] - 13, R[1] - 7)
	return _knip(img, -28, -48)

## De voordeur. 0 dicht, 1 op een kier, 2 open: mevrouw Konijn met krulspelden, 3 ze praat, 4 dicht en het licht is uit.
static func deur(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _doek(28, 36)
	const CX := 14
	var boog := func(x: int, y: int, r: float) -> bool:
		if y >= 14: return absf(x - CX + 0.5) < r and y < 33
		return Vector2(x - CX + 0.5, y - 14).length() < r
	for y in 36:
		for x in 28:
			if boog.call(x, y, 11.6) and not boog.call(x, y, 8.6):
				var steen := (y / 4 if y >= 14 else int(atan2(y - 14.0, x - CX + 0.5) * 3.4)) % 2 == 0
				_stip(img, x, y, Palet.STEEN[1] if steen else Palet.STEEN[2])
			elif boog.call(x, y, 12.6) and not boog.call(x, y, 8.6): _stip(img, x, y, Palet.STEEN[5])
			elif boog.call(x, y, 8.6): _stip(img, x, y, (Color("#8E6B53") if y < 24 else Color("#775848")) if k in [1, 2, 3] else (Palet.MINT[4] if x % 4 == 1 else Palet.MINT[3]))
	if k in [2, 3]: _leg(img, _figuur(MEV if k == 2 else MEV_ZEGT), CX - 10, 13, func(x: int, y: int) -> bool: return boog.call(x, y, 8.6))
	elif k == 1:
		for y in 36:
			for x in range(CX - 3, 28):
				if boog.call(x, y, 8.6): _stip(img, x, y, Palet.MINT[4] if x % 4 == 1 or x == CX - 3 else Palet.MINT[3])
		_zet(img, CX - 7, 18, ["wx", "xx", "xx"])
	else:
		# ruitje
		for y in range(9, 16):
			for x in range(CX - 4, CX + 3): _stip(img, x, y, Palet.WITHOUT[1] if y in [9, 15] or x in [CX - 4, CX + 2] or x == CX - 1 else (Palet.LICHT if k == 0 else Palet.MINT[5]))
	if not k in [2, 3]: _zet(img, CX + 4, 22, ["yy", "YY"])
	# stoepje
	for x in range(2, 26):
		_stip(img, x, 33, Palet.STEEN[1])
		_stip(img, x, 34, Palet.STEEN[2])
		_stip(img, x, 35, Palet.STEEN[4])
	return Art.Plaat.new(img, -14, -34)

## Worteltjes die op het dak groeien. 0 drie op een rij, 1 de middelste schudt, 2 zakt, 3 weg, 4 er komt een steeltje omhoog, 5 een kaal steeltje.
static func wortels(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _doek(44, 30)
	var wortel := ["H..G...G.", ".HG.g.GH.", ".gHGgGHg.", "..GgGgG..", "...GgG...", "..oooOO..", ".oyyoooO.", ".oyooooO.", ".OOoooOO.", ".ooooOOO."]
	for i in 3:
		var x: int = [2, 17, 32][i]
		var voet: int = [23, 27, 22][i]
		var zak: int = {1: 0, 2: 6, 3: 11}.get(k, 0) if i == 1 else 0
		var een := _doek(44, 30)
		if i == 1 and k >= 4:
			_zet(een, x, voet - (5 if k == 4 else 11), ["...H.....", "...Hg.H..", "....gH...", "....g....", "....G....", "...uGu...", "....w....", "....w....", "...www...", "....w....", "...www..."], func(_x: int, yy: int) -> bool: return yy < voet)
		elif zak < 11: _zet(een, x + (1 if i == 1 and k == 1 else 0), voet - 10 + zak, wortel, func(_x: int, yy: int) -> bool: return yy < voet)
		_omlijn(een)
		_zet(img, x - 1, voet - 1, [".AAAAAAAAA.", "AaaaaaaaaaA", ".AAaaaaaAA."])
		for y in voet:
			for xx in 44: if een.get_pixel(xx, y).a > 0.0: img.set_pixel(xx, y, een.get_pixel(xx, y))
	return Art.Plaat.new(img, -22, -26)

## Kacheltje onder de grond, dus een pijp erboven.
static func pijp(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, -3, 0, 2, 8, 2, Palet.DAKPAN[2])
	Vorm.bx(v, -1, 5, -1, 4, 1, 4, Palet.DAKPAN[1])
	Vorm.bx(v, 0, 6, 0, 2, 1, 2, Palet.HOUT[6])
	return v

## Rook die recht omhoog gaat, want het waait hier niet. 6 beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _doek(17, 46)
	for i in 4:
		var t := fposmod(i / 4.0 + k / 24.0, 1.0)
		var r := 1.6 + t * 3.6
		var c := Vector2(8 + sin(t * 7.0 + i) * 1.6, 43.0 - t * 38.0)
		for y in 46:
			for x in 17:
				var d := (Vector2(x, y) - c).length()
				if d > r or (t > 0.55 and (x + y) % 2 == 0 and d > r * (1.6 - t * 1.4)) or (t > 0.86 and (x + y) % 2 == 0): continue
				_stip(img, x, y, Palet.WITHOUT[1] if x + y * -1 > c.x - c.y - 0.5 else Palet.WITHOUT[2])
	return Art.Plaat.new(img, -8, -44)

# ------------------------------------------------------------------ de bewoners van de bomen

const SPECHT := [
	"......RRRr......", ".....RrrrRR.....", "....qrrrqqqq....", "...qqwwwwwqq....", "...qwwwxwwqqKKKK", "...qwwwwwwqqKK..", "...qqwwwqqq.....", "..qqqqwwwwq.....", ".qqwwqqwwwwq....",
	".qwqqwqwwwwq....", ".qqwwqqqwwwwq...", ".qwqqwqqwwwwq...", ".qqwwqqqwwwwq...", ".qqqqwqqwwwqKK..", "..qwwqqqwwwqK...", "..qqqqqwwrqqKK..", "...qqqqrrrq.....", "...qqqqrrq......", "..qqqqqqq.......", "..qqqq..........", ".qqq............", ".qq............."]
const SPECHT_ACHTER := [
	"...RRRr.........", "..RrrrRR........", ".qrrrqqqq.......", "qqwwwwwqq.......", "qwwwxwwqqKKKK...", "qwwwwwwqqKK.....", ".qqwwwqqq.......", "..qqqqwwwwq.....", ".qqwwqqwwwwq....",
	".qwqqwqwwwwq....", ".qqwwqqqwwwwq...", ".qwqqwqqwwwwq...", ".qqwwqqqwwwwq...", ".qqqqwqqwwwqKK..", "..qwwqqqwwwqK...", "..qqqqqwwrqqKK..", "...qqqqrrrq.....", "...qqqqrrq......", "..qqqqqqq.......", "..qqqq..........", ".qqq............", ".qq............."]
## vast met zijn snavel: het lijf hangt achterover
const SPECHT_VAST := [
	"...........RRr....", "..........RrrRR...", ".........qrrqqqq..", "........qqwwwwqq..", "........qwwxwwqqKK", "........qwwwwwqqK.", ".......qwwwwwqq...", ".....qqwwwqqq.....", "....qwwwwqqq......", "...qwwwqqwq.......", "..qrwqqwqwq.......",
	".qrrrqqwqq........", "qqrrqqqqq.........", "qqqqqq............", ".qqqq............."]
const VLEUGEL_OP := ["qqq........", "qwwqq......", ".qqwwqq....", "..qwqqwqq..", "...qqwwqqq.", "....qqqwwqq", "......qqqqq"]
const VLEUGEL_NEER := ["....qqqq...", "..qqwwqqq..", ".qqwqqwqqq.", ".qwqqwqqqqq", ".qqwqqwq...", "..qqwqq....", "...qqq....."]

## De specht. 0 rust, 1 kop naar achteren, 2 tik, 3 vast, 4 en 5 flapperen, 6 los: zijn snavel zit in de knoop.
static func specht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _doek(28, 30)
	match k:
		0: _zet(img, 7, 6, SPECHT)
		1: _zet(img, 6, 6, SPECHT_ACHTER)
		2:
			_zet(img, 10, 6, SPECHT)
			_zet(img, 23, 4, ["j...", "..j.", "....", "j..j"])
		3: _zet(img, 9, 8, SPECHT_VAST)
		4:
			_zet(img, 9, 8, SPECHT_VAST)
			_zet(img, 4, 8, VLEUGEL_OP)
		5:
			_zet(img, 9, 8, SPECHT_VAST)
			_zet(img, 8, 17, VLEUGEL_NEER)
		6:
			_zet(img, 6, 6, SPECHT_ACHTER)
			for y in range(9, 13):
				for x in range(15, 20): img.set_pixel(x, y, Color(0, 0, 0, 0))
			_zet(img, 14, 7, ["....KK...", "KK.KKKK..", "KKKK..KKK", ".KK...KK.", "......K.."])
			_zet(img, 1, 0, ["..y.......y..", ".yly.....yly.", "..y.......y.."])
	return Art.Plaat.new(img, -21, -26)

const EIKEL := [".U.", "uUu", "ojO", ".O."]

const EEK := [
	"................TTT.....", "..............TTSSSTT...", ".............TSSSSSSST..", "....R........TSS11SSSST.", "...RR.R......TS1..11SSST", "..RRRRR......TS1...1SSST", ".RRRRRRR.....TSS1..1SSST",
	"RRRxRRRRR.....TSS111SSST", "RRRxRRRRR.....TTSSSSSST.", "0R55RRRRR......TTSSSST..", ".444RRRRR.......TSSST...", "..444RRRRR......TSSST...", "...44RRRRRR....TTSST....",
	"uuuTRR4RRRRR...TSSST....", "uUuTTTR4RRRRR.TTSSST....", "jJj..444RRRRRTTSSST.....", "jJj..444RRRTTRTSST......", ".j...444RTTTRRTST.......", "......44TRRRRRTT........", "....TTTTTRRRRT..........", "....TTTTTTTTT..........."]
const EEK_HAP := [
	"................TTT.....", "..............TTSSSTT...", ".............TSSSSSSST..", "............TTSS11SSSST.", "....R.......TSS1..11SSST", "...RR.R......TS1...1SSST", "..RRRRR......TSS1..1SSST",
	".RRRRRRR......TSS111SSST", "RRRRRRRRR.....TTSSSSSST.", "RR0xRRRRR......TTSSSST..", "0R55RRRRR.......TSSST...", "uuu4RRRRRR......TSSST...", "uUuTRRRRRRR....TTSST....",
	"jJjTTTRRRRRR...TSSST....", "jJj..4R4RRRRR.TTSSST....", ".j...444RRRRRTTSSST.....", ".....444RRRTTRTSST......", ".....444RTTTRRTST.......", "......44TRRRRRTT........", "....TTTTTRRRRT..........", "....TTTTTTTTT..........."]
## zonder eikel, een poot omhoog, mondje open
const EEK_OEPS := [
	"................TTT.....", "..............TTSSSTT...", ".............TSSSSSSST..", "....R........TSS11SSSST.", "...RR.R......TS1..11SSST", "..RRRRR......TS1...1SSST", ".RRRRRRR.....TSS1..1SSST",
	"RRwxRRRRR.....TSS111SSST", "RRxxRRRRR.....TTSSSSSST.", "0R55RRRRR......TTSSSST..", ".4x4RRRRR.......TSSST...", "..444RRRRR......TSSST...", "...44RRRRRR....TTSST....",
	"TTTTRR4RRRRR...TSSST....", ".TTTTTR4RRRRR.TTSSST....", ".....444RRRRRTTSSST.....", ".....444RRRTTRTSST......", ".....444RTTTRRTST.......", "......44TRRRRRTT........", "....TTTTTRRRRT..........", "....TTTTTTTTT..........."]

## De eekhoorn op de tak. 0 en 1 knabbelt, 2 kijkt op, 3 laat zijn eikel vallen, 4 .. 6 dan valt de hele voorraad, 7 een berg eikels. Oeps.
static func eekhoorn(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var eek := {"R": Color("#E08E5C"), "S": Color("#D27C50"), "T": Color("#B9643F"), "1": Color("#F2B27F"), "0": Color("#6E4A40")}
	var klein := _doek(26, 23)
	for y in 21:
		var r: String = [EEK, EEK_HAP, EEK][k][y] if k < 3 else EEK_OEPS[y]
		for x in r.length():
			if r[x] != ".": klein.set_pixel(x + 1, y + 1, eek.get(r[x], K.get(r[x], Palet.LETTERS.get(r[x]))))
	_omlijn(klein)
	if k < 3: return Art.Plaat.new(klein, -13, -20)
	var img := _doek(56, 140)
	img.blit_rect(klein, Rect2i(0, 0, 26, 23), Vector2i(15, 8))
	# een hoop die naar boven smaller wordt; de onderste liggen vooraan
	var hoop := func(n: int, hoog: int) -> void:
		for i in n:
			var t := 1.0 - float(i) / n
			_zet(img, 25 + int((fposmod(i * 0.6180 + 0.23 * Ruis.punt(i * 13, 5, 7), 1.0) - 0.5) * 48.0 * (1.0 - t * 0.86)), 134 - int(t * hoog + 2.4 * Ruis.punt(i * 17, 9, 4)), EIKEL)
	match k:
		3: _zet(img, 14, 60, EIKEL)
		4, 5, 6:
			if k == 5: hoop.call(16, 5)
			if k == 6: hoop.call(48, 14)
			if k == 4: _zet(img, 12, 134, EIKEL)
			for i in ([46, 46, 16][k - 4] as int):
				var x := 2 + int(48 * fposmod(i * 0.6180 + k * 0.31, 1.0))
				var y := ([8, 44, 60][k - 4] as int) + int(84 * fposmod(i * 0.3820 * 1.977 + 0.2 * Ruis.punt(i * 5, 7, 3), 1.0))
				if y < 132 and not (y < 34 and x > 8 and x < 42): _zet(img, x, y, EIKEL)
		7: hoop.call(90, 23)
	return _knip(img, -28, -28)

const KUIKEN := [
	"......4.....", ".....444....", "....4444W...", "...44444WW..", "..444444WWW.", "444444444WWW", "..yyyyyyyy..", ".yyyyyyyyyy.", ".ywxyyyyxwy.", ".yxxyooyxxy.", ".y5yyooyy5y.", ".yyyyyyyyyy.", "yyyyyyyyyyyy", "yYYyyyyyyYYy", "yYYyyyyyyYYy", "yYYyyyyyyYYy"]
## met zijn vleugels voor zijn ogen
const KUIKEN_OEPS := [
	"......4.....", ".....444....", "....4444W...", "...44444WW..", "..444444WWW.", "444444444WWW", "..yyyyyyyy..", ".YYYyyyyYYY.", "YYYYYyyYYYYY", ".YYYYooYYYY.", ".YYYyooyYYY.", ".YYyyyyyyYY.", "yyyyyyyyyyyy", "yyyyyyyyyyyy", "yyyyyyyyyyyy", "yyyyyyyyyyyy"]
const PIJL := ["w..............", "4www...........", ".4wwwww........", "..44wwwwwww....", "WWWWWWWwwwwwwww", "....4WWWWWW....", ".....4WW......."]

## Het raam van de hut. 0 leeg, 1 een kuiken met een papieren hoed, 2 met een vliegtuigje, 3 en 4 het vliegt! 5 recht omlaag, 6 plof, 7 oeps.
## licht: true: er brandt een lamp.
static func raam(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var licht: bool = p.get("licht", false)
	var img := _doek(98, 142)
	# het gat loopt schuin mee met de gevel
	var gat := func(x: int, y: int) -> bool: return x >= 5 and x < 19 and y >= 35 - (x - 5) / 2 and y < 51 - (x - 5) / 2
	for y in range(20, 60):
		for x in range(4, 20):
			if not gat.call(x, y): continue
			_stip(img, x, y, Palet.LICHT if licht else (Color("#47353A") if not gat.call(x, y - 3) else HOL))
			# gordijntjes, onderin opgebonden
			var c := x - 5
			var hoog := y - (35 - c / 2)
			if c < (4 if hoog < 8 else 2) or c > (9 if hoog < 8 else 11): _stip(img, x, y, Palet.BLAUW[1] if (c + hoog / 2) % 3 else Palet.BLAUW[2])
	if k > 0: _leg(img, _figuur(KUIKEN_OEPS if k in [6, 7] else KUIKEN), 5, 27, func(x: int, y: int) -> bool: return x < 5 or y < 49 - (x - 5) / 2)
	var vlieg := _figuur(PIJL)
	match k:
		2: _leg(img, vlieg, 16, 36)
		3: _leg(img, vlieg, 42, 20)
		4: _leg(img, vlieg, 68, 17)
		5, 6, 7:
			vlieg.rotate_90(CLOCKWISE)
			_leg(img, vlieg, 76, 74 if k == 5 else 118, func(_x: int, y: int) -> bool: return y < 131)
			if k == 6: _zet(img, 67, 116, ["y.......................y", ".y.....................y.", "..y...................y..", ".........................", "yyy...................yyy"])
	return _knip(img, -13, -39)

# ------------------------------------------------------------------ in het gras

const KEVER := ["....bbb.....", "..bbBbbbb...", ".bbbbBbbbb..", ".fFffFffFf..", "ffqwwqqwwff.", "fFqwxqqwxFf.", "ffqqqqqqqff.", "brrrrqrrrrb.", "rrqrrqrrqrr.", "rrrrrqrrrrr.", "rqrrrqrrrqr.", ".rrrqqrrrr..", "..rrrqrrr...", "...q...q...."]

## Een paddenstoel met een deurtje. 0 uit, 1 aan, 2 iemand kijkt uit het raam, 3 een kever met een bontmuts staat voor de deur.
static func paddohuis(p := {}) -> Art.Plaat:
	var q := Art.bak(_paddohuis(p))
	if int(p.get("beeld", 0)) != 3: return q
	var img := _doek(q.img.get_width() + 6, q.img.get_height() + 8)
	img.blit_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(6, 0))
	_leg(img, _figuur(KEVER, {"f": Bontmuts.BONT[1], "F": Bontmuts.BONT[2]}), 6 - q.dx - 18, -q.dy - 10)
	return Art.Plaat.new(img, q.dx - 6, q.dy)

## Zo een, maar dan klein en zonder deur.
static func paddo_klein(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -1, 0, -1, 3, 5, 3, Palet.PLEISTER[0])
	for y in 4: Vorm.cil(v, 0, 5 + y, 0, [4.4, 4.2, 3.4, 2.0][y], 1, Palet.ROOD[2] if y else Palet.ROOD[3])
	for w in v:
		if w["y"] > 5 and [Vector2i(2, 3), Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, -1), Vector2i(4, 0), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(0, -1), Vector2i(-1, 4), Vector2i(-2, 4), Vector2i(1, -4)].has(Vector2i(w["x"], w["z"])): w["k"] = Palet.WITHOUT[0]
	return v

static func _paddohuis(p: Dictionary) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var aan := k > 0
	# een vierkante steel, dan zijn deur en raam goed te zien
	for y in 12:
		var r := 5 if y < 2 else 4
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) + absi(z) > r * 2 - 2 + int(y < 2): continue
				v.append({"x": x, "y": y, "z": z, "k": Palet.PLEISTER[1 if y < 2 else 0]})
	Vorm.cil(v, 0, 11, 0, 7.6, 1, Palet.PLEISTER[3])
	var van := v.size()
	for y in range(12, 20):
		var r: float = [9.6, 10.0, 9.8, 9.2, 8.2, 6.8, 5.0, 2.6][y - 12]
		Vorm.cil(v, 0, y, 0, r, 1, Palet.ROOD[2] if y > 12 else Palet.ROOD[3])
	for q in [[6, 5, 2.0], [-3, 7, 1.9], [8, -4, 1.9], [1, 0, 2.2], [-7, 1, 1.8], [2, -8, 1.8], [7.5, 0.5, 0.0], [0, 9.5, 0.0]]:
		for i in range(van, v.size()):
			var w: Dictionary = v[i]
			if w["y"] > 13 and Vector2(w["x"] - q[0], w["z"] - q[1]).length() < q[2]: w["k"] = Palet.LICHT if aan else Palet.WITHOUT[0]
	for i in van:
		var w: Dictionary = v[i]
		if w["z"] == 4 and absi(w["x"]) <= 2 and w["y"] < 9 and not (absi(w["x"]) == 2 and w["y"] == 8): w["k"] = (Palet.HOUT[3] if absi(w["x"]) != 1 else Palet.HOUT[4]) if k != 3 else (DONKER if absi(w["x"]) < 2 and w["y"] < 8 else Palet.HOUT[4])
		if w["z"] == 4 and w["x"] == 1 and w["y"] == 4 and k != 3: w["k"] = Palet.GEEL[2]
		if w["x"] == 4 and absi(w["z"]) <= 2 and w["y"] in [4, 5, 6, 7, 8]:
			w["k"] = Palet.HOUT[4] if absi(w["z"]) == 2 or w["y"] in [4, 8] else (Palet.LICHT if aan else Palet.HOUT[6])
			if k == 2 and w["z"] in [0, 1] and w["y"] in [5, 6]: w["k"] = DONKER
	return v

## Een pol varens, getekend: veren met blaadjes die uit het midden omhoog komen en omvallen.
## lang (px), n (veren), zaad, rij (kleuren licht naar donker).
static func varens(p := {}) -> Art.Plaat:
	var lang: float = p.get("lang", 26.0)
	var n: int = p.get("n", 9)
	var zaad: int = p.get("zaad", 1)
	var rij: Array = p.get("rij", Palet.LOOF)
	var b := int(lang * 2.4) + 8
	var h := int(lang * 1.25) + 8
	var img := _doek(b, h)
	var voet := Vector2(b / 2, h - 4)
	var nrs := range(n)
	# de rechte veren achteraan, de zijkanten ervoor
	nrs.sort_custom(func(i, j): return absf(i - (n - 1) / 2.0) < absf(j - (n - 1) / 2.0))
	for i: int in nrs:
		var u := (i - (n - 1) / 2.0) / ((n - 1) / 2.0)
		var kant := 1.0 if u > 0.0 or (u == 0.0 and zaad % 2 == 0) else -1.0
		var hoek := deg_to_rad(u * 58.0 + (Ruis.punt(i, 1, zaad) - 0.5) * 12.0)
		var l := lang * (0.88 + 0.22 * Ruis.punt(i, 2, zaad)) * (1.0 - 0.10 * absf(u))
		var bocht := deg_to_rad(kant * (58.0 + 26.0 * absf(u)))
		# eerst de nerf, dan per pixel hoe ver die ervan af ligt
		var nerf: Array = []
		var c := voet + Vector2(u * lang * 0.16, 0)
		for s in int(l * 2):
			var t := s / (l * 2)
			var a := hoek + bocht * t * t
			c += Vector2(sin(a), -cos(a)) * 0.5
			nerf.append([c, a, t])
		var veer := {}
		for y in h:
			for x in b:
				var beste := 1e9
				var bij := []
				for q: Array in nerf:
					var d: float = (q[0] as Vector2).distance_squared_to(Vector2(x, y))
					if d < beste:
						beste = d
						bij = q
				var t: float = bij[2]
				if t <= 0.02 or t >= 0.995 and beste > 1.0: continue
				var d := sqrt(beste)
				var half := lang * 0.125 * pow(sin(PI * clampf(t * 0.93 + 0.07, 0.0, 1.0)), 0.75) + 0.6
				# blaadjes: kerfjes in de rand die naar voren wijzen
				var langs: float = t * l - d * 0.55
				var kerf := fposmod(langs, 3.0) < 1.0
				if d > half or kerf and d > 1.1: continue
				var ri := Vector2(sin(bij[1]), -cos(bij[1]))
				var opzij: float = (Vector2(x, y) - (bij[0] as Vector2)).dot(Vector2(ri.y, -ri.x)) * (1.0 if ri.x > 0 else -1.0)
				var k := 0.42 + (0.12 if opzij < 0.0 else -0.06) - ri.x * 0.06 - t * 0.10 + 0.05 * absf(u)
				if d < 0.7: k -= 0.16
				veer[Vector2i(x, y)] = k
		var rand: Color = rij[rij.size() - 2]
		for w: Vector2i in veer:
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
				if not veer.has(w + o): _stip(img, w.x + o.x, w.y + o.y, rand)
		for w: Vector2i in veer: _stip(img, w.x, w.y, Palet.tint(rij, clampf(veer[w], 0.05, 0.95)))
	_omlijn(img)
	return Art.Plaat.new(img, -b / 2, -h + 5)

## Vingerhoedskruid: hoge stengels met klokjes, van dik onderin naar een knop bovenin. n, zaad, rij.
static func vingerhoed(p := {}) -> Art.Plaat:
	var zaad: int = p.get("zaad", 1)
	var rij: Array = p.get("rij", Palet.ROZE)
	var img := _doek(40, 50)
	# blaadjes onderaan
	for i in 9:
		var a := deg_to_rad(-78.0 + i * 19.5)
		for s in 11:
			var q := Vector2(20, 47) + Vector2(sin(a), -cos(a) * 0.7) * s
			for w in (3 if s in range(3, 9) else 2): _stip(img, int(q.x), int(q.y) + w - 1, Palet.LOOF[4 if w > 1 else (3 if i % 2 else 2)])
	for i in int(p.get("n", 3)):
		var x: int = [20, 12, 27][i] + Ruis.heel(i, 1, zaad) % 3 - 1
		var hoog: int = [42, 30, 34][i] + Ruis.heel(i, 2, zaad) % 5 - 2
		var voet := 46
		for y in hoog: _stip(img, x, voet - y, Palet.LOOF[3])
		var y := 9
		var beurt := i
		while y < hoog - 2:
			var t := float(y - 9) / (hoog - 9)
			var kant := 1 if beurt % 2 == 0 else -1
			var w := 4 if t < 0.35 else (3 if t < 0.7 else 2)
			for j in w:
				for k in (3 if w > 2 else 2):
					if j == w - 1 and k == 0: continue
					_stip(img, x + kant * (j + (0 if kant > 0 else 1)) + (0 if kant > 0 else 1) - (1 if kant < 0 else 0), voet - y - 1 + k + j / 2, rij[1 if k == 0 or kant > 0 and k == 1 else (2 if j < w - 1 else 3)])
			y += 2 if t < 0.7 else 1
			beurt += 1
		_stip(img, x, voet - hoog, Palet.LOOF[1])
	_omlijn(img)
	return Art.Plaat.new(img, -20, -46)

## Stof en zaadjes die in het licht zweven, 6 beeldjes.
static func stof(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := _doek(50, 62)
	for i in 9:
		var t := fposmod(Ruis.punt(i, 1, 5) + k / 6.0, 1.0)
		var x := int(4 + 42 * Ruis.punt(i, 2, 5) + sin(t * TAU + i) * 2.5)
		var y := int(58 - t * 54)
		if t < 0.12 or t > 0.90: continue
		_stip(img, x, y, Color("#FFFDF0"))
		if i % 3 == 0:
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _stip(img, x + q.x, y + q.y, Color("#FFF4C4"))
	return Art.Plaat.new(img, -25, -58)

static func bij(p := {}) -> Art.Plaat: return Beestjes.plaat("bij", ["vliegA", "vliegB"][int(p.get("beeld", 0)) % 2], int(p.get("kant", 3)))

## Een gloeiend stipje, alleen in de avondversie van de achtergrond.
static func vuurvlieg(_p := {}) -> Art.Plaat:
	return Teken.vel([".l.", "lLl", ".l."], K, -1, -1)
