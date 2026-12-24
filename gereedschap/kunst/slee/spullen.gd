# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De slee, de lange slee, en alles wat je onderweg langs de helling ziet; naam -> Art.Plaat. Voetpunt = waar het op de baan staat.
## Een ding dat over de baan staat (was, poort, schoorsteen) heeft twee lagen: `achter` en `voor`; daar glijdt de slee tussendoor.
## Een `strook/<naam>` is recht getekend: het spel legt hem kolom voor kolom op de helling, met rij MID op het midden van de baan.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Top := preload("res://plekken/sneeuwtop/modellen.gd")
const Lagen := preload("res://slee/lagen.gd")

const S := Lagen.S
const ROOD: Array = Palet.ROOD
const WIT: Array = Palet.WITHOUT
const MINT: Array = Palet.MINT
const HOUT: Array = Palet.HOUT
const OOG := Color("#4A3F47")
const MID := 30

static func platen() -> Dictionary:
	var uit := {}
	_slee(uit)
	_lang(uit)
	_bomen(uit)
	_pop(uit)
	_huis(uit)
	_was(uit)
	_poort(uit)
	_bos(uit)
	_stroken(uit)
	_dak(uit)
	_bord(uit)
	_bal(uit)
	_klein(uit)
	return uit

static func mid(t: Penseel, omlijn := true) -> Art.Plaat:
	var img: Image = t.klaar(omlijn)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - img.get_width() / 2, r.position.y - img.get_height() / 2)

static func kwart(v: Array, n: int) -> Array:
	for i in n: v = v.map(func(q: Dictionary) -> Dictionary: return {"x": q["z"], "y": q["y"], "z": -int(q["x"]), "k": q["k"]})
	return v

# ------------------------------------------------------------------ de slee

const KUSSEN := 8                      ## zo hoog (voxels) zit je

static func slee_vox() -> Array:
	var v: Array = []
	for z: int in [-6, 6]:
		Vorm.bx(v, -18, 0, z, 35, 1, 1, ROOD[2])
		Vorm.bx(v, -18, 1, z, 35, 1, 1, ROOD[1])
		Vorm.tak(v, Vector3(16, 1, z), Vector3(21, 4, z), 0.0, ROOD[2])
		Vorm.tak(v, Vector3(21, 4, z), Vector3(22, 8, z), 0.0, ROOD[2])
		Vorm.tak(v, Vector3(22, 8, z), Vector3(20, 11, z), 0.0, ROOD[2])
		for x: int in [-14, 0, 13]: Vorm.bx(v, x, 2, z, 2, 3, 1, HOUT[4])
	Vorm.tak(v, Vector3(20, 11, -6), Vector3(20, 11, 6), 0.0, HOUT[3])
	for z: int in [-7, -3, 1, 5]: Vorm.bx(v, -19, 5, z, 36, 1, 3, MINT[2 if z in [-7, 5] else 1])
	for x in range(-17, 15):                                     # een gebreid kussen, paars met lila (dat breide Dot)
		for z in range(-5, 6): Vorm.bx(v, x, 6, z, 1, 1 if absi(z) == 5 or x in [-17, 14] else 2, 1, Palet.LILA[4] if posmod(x, 6) < 4 else Palet.LILA[1])
	return v

static func _slee(uit: Dictionary) -> void:
	for r in 4: uit["slee/%d" % r] = Art.bak(kwart(slee_vox(), r))
	var v: Array = slee_vox().filter(func(q: Dictionary) -> bool: return q["z"] >= 5 and q["y"] <= 6 or q["x"] > 16)
	uit["slee/voor"] = Art.bak(v)
	var sch := Image.create_empty(120, 64, false, Image.FORMAT_RGBA8)              # de schaduw; het spel legt hem op de helling
	for x in range(-19, 19):
		for z in range(-7, 8):
			var q := Art.scherm(x, z)
			for a in 4: for b in 2: sch.set_pixelv(Vector2i(int(q.x) + 60 + a, int(q.y) + 32 + b), Color("#6B6FA8"))
	uit["schaduw"] = Art.Plaat.new(sch, -60, -32)
	# de das van Wolle is het touw: van de neus naar je poten, in twee standen
	for k in 2:
		var pt: Array = []
		for i in 9:
			var t := i / 8.0
			pt.append(Vector2(48, -10).lerp(Vector2(20, -20), t) + Vector2(0, (13.0 - k * 5.0) * sin(t * PI)))
		uit["touw/%d" % k] = _das(pt, 4)

## De das van Wolle langs punten, met strepen blauw en geel (rood met wit is een zuurstok).
static func _das(pt: Array, dik: int) -> Art.Plaat:
	var pl: Art.Plaat = Top.lijn(pt, dik, Palet.BLAUW[3], Palet.BLAUW[5])
	var af := 0.0
	for i in pt.size() - 1:
		var n := ceili((pt[i] as Vector2).distance_to(pt[i + 1]))
		for j in n:
			af += 1.0
			if int(af / 4.0) % 2: continue
			var q := Vector2i(((pt[i] as Vector2).lerp(pt[i + 1], float(j) / n)).round()) - Vector2i(pl.dx, pl.dy)
			for a in dik: for b in dik: pl.img.set_pixel(q.x + a, q.y + b, Palet.GEEL[1 if b < dik - 1 else 3])
	return pl

# ------------------------------------------------------------------ de lange slee: recht getekend, hij buigt mee met de helling

const LANG := 236

static func _lang(uit: Dictionary) -> void:
	for laag in 2:
		var img := Image.create_empty(LANG + 26, 60, false, Image.FORMAT_RGBA8)
		var zet := func(x: int, y: int, k: Color) -> void: if x >= 0 and y >= 0 and x < img.get_width() and y < 60: img.set_pixel(x, y, k)
		for x in LANG:
			if laag == 0:                                  # de achterwand en de bodem
				for y in range(14, 40):
					var k: Color = HOUT[3] if y < 17 else HOUT[4] if (x / 2 + y) % 23 else HOUT[5]
					if y == 14: k = HOUT[6]
					zet.call(x, y, k)
			else:                                         # de voorwand: planken, een rode biesje, en de glijders
				for y in range(26, 48):
					var plank := (y - 26) / 6
					var k: Color = MINT[[1, 2, 1, 2][plank]]
					if (y - 26) % 6 == 5: k = MINT[4]
					if y in [28, 29, 30]: k = Palet.LILA[4] if posmod(x, 16) < 10 else Palet.LILA[1]
					if y == 26: k = MINT[0]
					if posmod(x, 47) in [2, 3] and y > 31: k = HOUT[4 if posmod(x, 47) == 3 else 3]
					if x < 2 or y == 47: k = MINT[5]
					zet.call(x, y, k)
				zet.call(x, 25, MINT[5])
				if x > 6:
					for y in range(48, 53): if posmod(x, 47) in range(8, 13): zet.call(x, y, HOUT[4])
					zet.call(x, 53, ROOD[1])
					zet.call(x, 54, ROOD[2])
					zet.call(x, 55, ROOD[3])
					zet.call(x, 56, ROOD[4])
		# de neus krult om
		for i in 40:
			var a := lerpf(PI * 0.5, -PI * 0.62, i / 39.0)
			var m := Vector2(LANG, 40) + Vector2(cos(a), sin(a)) * 14.0
			for d in 4:
				var q := Vector2(LANG, 40) + Vector2(cos(a), sin(a)) * (14.5 - d)
				if laag == 1: zet.call(int(q.x), int(q.y), [ROOD[4], ROOD[1], ROOD[2], ROOD[4]][d])
			if laag == 1 and i < 24 and m.x > LANG:
				for d in range(4, 13):
					var q := Vector2(LANG, 40) + Vector2(cos(a), sin(a)) * (14.5 - d)
					if q.y < 48: zet.call(int(q.x), int(q.y), MINT[2])
		uit["lang/%d" % laag] = Art.Plaat.new(img, 0, -40)

# ------------------------------------------------------------------ langs de helling

static func _dor(v: Array, zaad: int) -> Array:              # rijp op groen
	for q: Dictionary in v: if Ruis.punt(q["x"] >> 1, (q["y"] >> 1) + (q["z"] >> 1) * 9, zaad) > 0.74: q["k"] = Lagen.KOUD[0]
	return v

static func _bomen(uit: Dictionary) -> void:
	for i in 3: uit["spar/%d" % i] = Top.zacht(Top.sneeuwden({"maat": [0.95, 0.72, 0.52][i], "zaad": 2 + i}))
	for i in 2: uit["voorspar/%d" % i] = Top.zacht(Top.sneeuwden({"maat": [1.25, 1.05][i], "zaad": 7 + i}))
	for k in 4: uit["den/%d" % k] = Top.zacht(Top.sneeuwden({"maat": 1.12, "zaad": 2, "sjaal": true, "beeld": k}))
	for i in 3: uit["rijpden/%d" % i] = Art.bak(_dor(Art.model("den", {"maat": [0.95, 0.72, 0.55][i], "zaad": 3 + i}), 5 + i))
	for i in 2:
		var v: Array = []
		Vorm.loof(v, 0, 5, 0, 9 - i * 2, 6.5 - i, 9 - i * 2, [Lagen.DOR[0], Lagen.DOR[1], Lagen.DOR[2], Lagen.DOR[3], Lagen.DOR[4]], {"zaad": 4 + i, "ruw": 0.5})
		uit["struik/%d" % i] = Art.bak(_dor(v, 8 + i))
	var h: Array = []
	for x: int in [-14, 0, 14]:
		Vorm.bx(h, x, 0, 0, 3, 13, 3, HOUT[4])
		Vorm.bx(h, x - 1, 13, -1, 5, 2, 5, S[0])
	for y: int in [4, 9]: Vorm.bx(h, -16, y, 1, 34, 2, 1, HOUT[3])
	Vorm.bx(h, -16, 11, 1, 34, 1, 1, S[0])
	uit["hek"] = Top.zacht(h)
	for k in 2: uit["hekmus/%d" % k] = Top.op_elkaar([[uit["hek"], 0, 0]] + _mussen(k))
	for k in 3: uit["lampion/%d" % k] = _lampion(k)
	for i in 2:
		var k: Array = []
		Vorm.ell(k, 0, 1, 0, 9 - i * 3, 6 - i * 2, 7 - i * 2, S[0], {"e": 2.2, "ymin": 0})
		uit["hoop/%d" % i] = Top.zacht(k)
	var gr: Array = []
	Vorm.ell(gr, 0, 0, 0, 24, 19, 20, S[0], {"e": 2.2, "ymin": -3})
	Vorm.ell(gr, 15, 0, 10, 13, 10, 12, S[0], {"e": 2.2, "ymin": -3})
	Vorm.ell(gr, -17, 0, 6, 12, 11, 12, S[1], {"e": 2.2, "ymin": -3})
	uit["hoop/groot"] = Top.zacht(gr)

## Drie mussen op het hek: 0 zitten, 1 juichen.
static func _mussen(k: int) -> Array:
	var Fig3 = load("res://kern/figuren3.gd")
	var uit: Array = []
	for q: Array in [[-22, -29, 3], [-2, -19, 2], [20, -8, 3]]: uit.append([Fig3.mus3({"beeld": q[2] if k == 0 else (0 if q[2] == 3 else 1), "r": 0}), q[0], q[1] - (4 if k else 0)])
	return uit

## Een stok met een papieren lampje: geel, roze, groen. De gloed tekent het spel.
static func _lampion(k: int) -> Art.Plaat:
	var t := Penseel.new(40, 64)
	var r: Array = [Palet.GEEL, Palet.ROZE, Palet.MINT][k]
	t.st([[20, 61], [20, 12]], 2.4, HOUT, {"toon": 4})
	t.st([[20, 12], [29, 12], [29, 16]], 1.6, HOUT, {"toon": 4})
	t.ov(29, 24, 7.4, 8.4, r, {"toon": 0, "bol": true})
	for y: int in [20, 24, 28]: t.st([[23, y], [35, y]], 1.0, [r[2]], {"lijn": false, "glad": true, "toon": 0, "op": true})
	t.ov(29, 24, 3.0, 4.4, [Palet.LICHT], {"lijn": false, "glad": true, "toon": 0})
	t.ov(20, 61, 8, 3, [S[0], S[0], S[1], S[3], S[4]], {"toon": 1})
	var pl := mid(t)
	pl.dy = -pl.img.get_height() + 2
	return pl

static func _huis(uit: Dictionary) -> void:
	uit["hut"] = Top.zacht(Top.hut())

static func _pop(uit: Dictionary) -> void:
	for k: int in [0, 1, 5, 6, 7]: uit["pop/%d" % k] = Top.zacht(Top.sneeuwpop({"beeld": k}))

# ------------------------------------------------------------------ de was: drie lijnen dwars over de baan

static func _was(uit: Dictionary) -> void:
	for s: int in [-1, 1]:
		var v: Array = []
		Vorm.bx(v, -1, 0, s * 16, 3, 46, 3, HOUT[4])
		Vorm.bx(v, -2, 46, s * 16 - 1, 5, 2, 5, S[0])
		Vorm.ell(v, 0, 0, s * 16 + 1, 5, 3, 5, S[0], {"e": 2.2, "ymin": 0})
		uit["waspaal/%s" % ("achter" if s < 0 else "voor")] = Top.zacht(v)
	# een laken in het vlak dwars op de baan; 0 hangt, 1 bolt, 2 en 3 waait op
	for soort in 3:
		var rij: Array = [WIT, Palet.BLAUW, Palet.ROZE][soort]
		for k in 4:
			var v: Array = []
			var lang: int = 31
			for z in range(-15, 16):
				Vorm.bx(v, 0, 44, z, 1, 1, 1, Color("#8E86AC"))
				if absi(z) > 13: continue
				var y := 43.0
				var x := 0.0
				var bol: float = [0.0, 0.5, 1.2, 1.55][k]
				for j in lang:
					var hoek := bol * (0.35 + 0.65 * j / lang) + 0.16 * sin(j * 0.32 + z * 0.2 + k)
					x += sin(hoek)
					y -= cos(hoek)
					var kl: Color = rij[1 if posmod(z + 40, 8) > 1 else 2]
					if soort != 0 and (j / 5) % 2: kl = WIT[0] if posmod(z + 40, 8) > 1 else WIT[1]
					if j > lang - 3: kl = rij[2]
					v.append({"x": roundi(x), "y": roundi(y), "z": z, "k": kl})
					if bol > 0.4: v.append({"x": roundi(x) - 1, "y": roundi(y), "z": z, "k": kl})
			for z: int in [-11, 0, 11]: Vorm.bx(v, 0, 43, z, 2, 3, 1, HOUT[2])
			uit["laken/%d/%d" % [soort, k]] = Art.bak(v)

# ------------------------------------------------------------------ het oude kasteel

static func _steen(x: int, y: int, z: int) -> Color:
	var r := y / 4
	var kl := (x + z + r * 3 + 40) / 6
	if y % 4 == 0 or posmod(x + z + r * 3 + 40, 6) == 0: return Palet.STEEN[3]
	return Palet.STEEN[[0, 1, 1, 2][Ruis.heel(kl, r, 4) % 4]]

static func _poort(uit: Dictionary) -> void:
	# een boog dwars over de baan, tien voxels dik
	var hele: Array = []
	for x in range(-5, 6):
		for z in range(-21, 22):
			for y in range(0, 52):
				if absi(z) < 14 and (y < 28 or Vector2(z, (y - 28) * 1.05).length() < 14.0): continue
				if y > 46 and posmod(z + 21, 10) > 5: continue
				var k := _steen(x, y, z)
				if Vector2(z, maxf(0.0, y - 28.0) * 1.05).length() < 17.0 and y > 4: k = Palet.STEEN[0 if (y + absi(z)) % 5 else 2]
				if y > 44 and y < 47 and z % 3: k = Palet.STEEN[1]
				hele.append({"x": x, "y": y, "z": z, "k": k})
	for q: Array in [[-20, 40, 9], [15, 30, 12], [16, 50, 6]]:                                                # klimop
		for i in q[2] * 5: hele.append({"x": 6, "y": int(q[1] - Ruis.punt(i, 1, q[1]) * 20), "z": int(q[0] + Ruis.punt(i, 2, q[1]) * 6), "k": Palet.HERFST[2 + i % 3]})
	uit["poort/achter"] = Art.bak(hele)
	uit["poort/voor"] = Art.bak(hele.filter(func(q: Dictionary) -> bool: return q["z"] > 13))
	var m: Array = []
	for x in range(-20, 21):
		var top := 12 + Ruis.heel(x / 5, 2, 5) % 3 * 4
		for z in range(-2, 3): for y in top: if absi(z) == 2 or y > top - 3 or absi(x) == 20: m.append({"x": x, "y": y, "z": z, "k": _steen(x, y, z)})
	uit["muurtje"] = Art.bak(m)
	for k in 3:                                         # een stapel borden van Krul: staat, wankelt, vliegt
		var t := Penseel.new(64, 72)
		for i in 9:
			var y := 60 - i * 5
			var x: float = 32.0 + [0.8, 2.4, 0.0][k] * sin(i * 0.8) * (1.0 + i * [0.2, 0.7, 0.0][k])
			if k == 2:
				x = 32 + (Ruis.punt(i, 3, 5) - 0.5) * 48
				y = int(58 - Ruis.punt(i, 4, 5) * 48)
			t.ov(x, y, 12 - (i % 3), 4, WIT, {"toon": 1, "hoek": 0.0 if k < 2 else (Ruis.punt(i, 5, 5) - 0.5) * 70})
			t.ov(x, y - 1, 7 - (i % 3), 2, [Palet.BLAUW[1], Palet.BLAUW[1], Palet.BLAUW[2]], {"lijn": false, "glad": true, "hoek": 0.0 if k < 2 else (Ruis.punt(i, 5, 5) - 0.5) * 70})
		var pl := mid(t)
		pl.dy = -pl.img.get_height() + 4
		uit["borden/%d" % k] = pl

# ------------------------------------------------------------------ het donkere bos

const BLAD: Array = [Color("#8E7F9E"), Color("#786A8C"), Color("#645779"), Color("#524766"), Color("#443B57")]

static func _bos(uit: Dictionary) -> void:
	for i in 3:
		var v: Array = []
		var r: float = [6.0, 5.0, 7.5][i]
		for y in 92:
			var b := r + maxf(0.0, 5.0 - y) * 0.8 + 0.5 * sin(y * 0.3 + i)
			for x in range(-13, 14):
				for z in range(-13, 14):
					var d := Vector2(x, z).length()
					if d > b or d < b - 1.8: continue
					v.append({"x": x, "y": y, "z": z, "k": Palet.GROT[2 + int(Ruis.punt(x + z * 3, y / 7, 3 + i) > 0.5) + int((x + z + 40) % 5 == 0)]})
		for s: int in [-1, 1]: Vorm.tak(v, Vector3(0, 50 + i * 9, 0), Vector3(s * 3, 66 + i * 9, -s * 18), 1.4, Palet.GROT[4])
		uit["stam/%d" % i] = Art.bak(v)
	for i in 2:                                         # het dak van blad, bovenaan het beeld
		var t := Penseel.new(200, 76)
		for j in 26:
			var x := 8 + j * 7.4
			var y := 4 + 16 * Ruis.punt(j, i, 6)
			t.ov(x, y, 16 + 8 * Ruis.punt(j, i, 7), 12 + 8 * Ruis.punt(j, i, 8), BLAD, {"bol": true, "toon": 2, "lijn": false})
		for j in 40: t.ov(6 + j * 4.8, 24 + 12 * Ruis.punt(j, i, 9), 4, 2.4, BLAD, {"hoek": 60 * Ruis.punt(j, i, 10), "toon": 1 + j % 3, "lijn": false, "glad": true})
		var pl := mid(t, false)
		pl.dy = 0
		uit["kruin/%d" % i] = pl
	for k in 2:                                         # ogen tussen de stammen: open, en even dicht
		uit["ogen/%d" % k] = Teken.vel([[".lll...lll.", "lllll.lllll", "llkll.llkll", "llkll.llkll", ".lll...lll."], ["...........", "...........", "lllll.lllll", ".lll...lll.", "..........."]][k], {"k": Color("#443B57")}, -5, -2)

# ------------------------------------------------------------------ stroken die op de helling liggen

static func strook(b: int, f: Callable) -> Art.Plaat:
	var img := Image.create_empty(b, MID * 2, false, Image.FORMAT_RGBA8)
	for y in MID * 2:
		for x in b:
			var k: Variant = f.call(x, y - MID)
			if k != null: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, 0, -MID)

## Hoe ver een punt binnen een lange vlek ligt, met rafelige randen: 1 = midden, 0 = rand.
static func _in(x: float, y: float, b: float, half: float, zaad: int) -> float:
	var ex := minf(x, b - x) / 34.0
	return minf(1.0, sqrt(clampf(ex, 0.0, 1.0))) - absf(y) / half + (Ruis.vlek(x, y * 2.0, 13.0, zaad) - 0.5) * 0.34

static func _stroken(uit: Dictionary) -> void:
	uit["strook/ijs"] = strook(420, func(x: int, y: int) -> Variant:
		var q := _in(x, y - 2, 420, 27.0, 3)
		if q < 0.0: return null
		if q < 0.10: return S[0] if y < 2 else S[4]
		var v := Ruis.vlek(x, y * 2.4, 44.0, 5)
		var i := 1 if v > 0.6 else 2 if v > 0.3 else 3
		var g := posmod(x + y * 2 + int(Ruis.vlek(x, y, 60.0, 7) * 30.0), 110)
		if g < 13 or g > 18 and g < 22: i -= 1
		if absf(Ruis.vlek(x, y * 2.0, 52.0, 9) - 0.5) < 0.012: return Color("#F2FBFD")
		return Palet.WATER[maxi(0, i)].lerp(Color("#CFE0F6"), 0.2))
	uit["strook/plas"] = strook(190, func(x: int, y: int) -> Variant:
		var q := _in(x, y - 2, 190, 19.0, 13)
		if q < 0.0: return null
		if q < 0.12: return Palet.WATER[4] if y < 0 else S[0]
		var g := posmod(x + y * 3, 60)
		return Palet.WATER[1 if g < 5 else 2 if Ruis.vlek(x, y * 3.0, 24.0, 3) > 0.5 else 3])
	uit["strook/loper"] = strook(230, func(x: int, y: int) -> Variant:
		if absi(y - 1) > 17 or absi(y - 1) > 15 and Ruis.punt(x / 3, y, 4) > 0.5: return null
		if absi(y - 1) in [12, 13]: return Palet.GEEL[2]
		if x < 5 or x > 224: return Palet.GEEL[1 if y % 3 else 3] if (y + 60) % 3 else null
		return ROOD[2 if Ruis.vlek(x, y * 2.0, 20.0, 6) > 0.4 else 3])
	uit["strook/meel"] = strook(260, func(x: int, y: int) -> Variant:
		var q := _in(x, y - 1, 260, 25.0, 23)
		if q < 0.0: return null
		if q < 0.16 and (x + y) % 2: return null
		return WIT[0] if Ruis.vlek(x, y * 2.0, 18.0, 8) > 0.36 else WIT[1])
	uit["strook/blad"] = strook(260, func(x: int, y: int) -> Variant:
		var q := _in(x, y - 1, 260, 27.0, 33)
		var c := Ruis.heel(x / 4, (y + 60) / 3, 5)
		if q < 0.0 or q < 0.3 and c % 3: return null
		if (x % 4 == 0 and (y + 60) % 3 == 0) or c % 7 == 0: return Palet.HERFST[4]
		return Palet.HERFST[1 + c % 3])
	uit["strook/draad"] = strook(420, func(x: int, y: int) -> Variant:
		var w := sin(x * 0.045) * 9.0 + sin(x * 0.11) * 3.0 + 4.0
		if absf(y - w) < 1.3: return ROOD[2]
		if absf(y - w - 1.5) < 0.8: return ROOD[4]
		return null)
	uit["strook/kruimel"] = strook(260, func(x: int, y: int) -> Variant:
		var c := Vector2i(floori(x / 14.0), floori((y + 60) / 10.0))
		if absi(y) > 18 or Ruis.punt(c.x, c.y, 6) > 0.5: return null
		var m := Vector2(c.x * 14 + 3 + Ruis.heel(c.x, c.y, 7) % 7, c.y * 10 - 60 + 3 + Ruis.heel(c.x, c.y, 8) % 4)
		var d := Vector2(x - m.x, (y - m.y) * 1.4).length()
		return null if d > 3.4 else HOUT[4] if d > 2.5 else Palet.GEEL[3 if y > m.y else 2])
	# een trap van steen: de treden zitten ook in de helling zelf
	uit["strook/trap"] = strook(240, func(x: int, y: int) -> Variant:
		if absi(y - 1) > 26: return null
		var t := posmod(x, 24)
		if absi(y - 1) > 24: return Palet.STEEN[4]
		if t < 2: return Palet.STEEN[4]
		if t < 5: return Palet.STEEN[0]
		return _steen((x / 24) * 6 + (y + 40) / 3, 5 + x / 24 * 4, 0) if (y + 60) % 9 else Palet.STEEN[3])

# ------------------------------------------------------------------ de schoorsteen van de bakker, en het dak met het ronde raam

static func _dak(uit: Dictionary) -> void:
	for laag in 2:
		var v: Array = []
		for y in range(0, 26):
			for x in range(-13, 14):
				for z in range(-13, 14):
					var rand := maxi(absi(x), absi(z))
					var uitst := 1 if y > 20 else 0
					if rand > 12 + uitst or rand < 9: continue
					var k: Color = Palet.BAKSTEEN[[1, 2, 2, 3][Ruis.heel((x + z + 60 + (y / 3 % 2) * 3) / 6, y / 3, 3) % 4]]
					if y % 3 == 0: k = Palet.BAKSTEEN[4]
					if y > 23: k = S[0]
					if laag == 1 and not (x > 8 or z > 8): continue
					v.append({"x": x, "y": y, "z": z, "k": k})
		if laag == 0: for x in range(-9, 10): for z in range(-9, 10): v.append({"x": x, "y": 17, "z": z, "k": Palet.GROT[5]})
		uit["schoorsteen/%s" % ["achter", "voor"][laag]] = Top.zacht(v)
	# een schans van sneeuw: het laatste stukje voor het raam van Wolle, de zak meel, de tent, het bed
	var s: Array = []
	for x in range(-22, 23):
		var h := pow((x + 22) / 44.0, 1.7) * 17.0
		for z in range(-15, 16):
			for y in int(h + 1.0 + 1.2 * Ruis.vlek(x, z, 9.0, 3)): if y > h - 4 or absi(z) > 13 or x > 20: s.append({"x": x, "y": y, "z": z, "k": S[0]})
	uit["schans"] = Top.zacht(s)

# ------------------------------------------------------------------ een bord met twee rijen streepjes; de streepjes tekent het spel, een per woord

static func _bord(uit: Dictionary) -> void:
	for kant in 2:                                      # 0 wijst naar achteren (de linkse weg), 1 naar voren
		for k in 2:
			var t := Penseel.new(76, 80)
			var y0 := 14
			t.bk(35, 34, 40, 78, HOUT, {"toon": 4})
			var pt: Array = [[6, y0], [60, y0], [72, y0 + 13], [60, y0 + 27], [6, y0 + 27]]
			if kant == 1: pt = [[6, y0], [64, y0], [70, y0 + 8], [70, y0 + 20], [60, y0 + 27], [6, y0 + 27]]
			t.vh(pt, [HOUT[0], HOUT[1], HOUT[2], HOUT[3], HOUT[4]] if k == 0 else [Palet.GEEL[0], Palet.GEEL[1], Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3]], {"toon": 1})
			t.st([[9, y0 + 25], [58, y0 + 25]], 1.4, HOUT[4] if k == 0 else Palet.GEEL[3], {"lijn": false, "glad": true})
			t.vh([[4, y0 + 1], [8, y0 - 5], [20, y0 - 7], [30, y0 - 4], [44, y0 - 7], [58, y0 - 4], [64, y0 + 2], [50, y0 + 3], [42, y0 + 2], [30, y0 + 4], [16, y0 + 3]], [S[0], S[0], S[0], S[2], S[4]], {"toon": 1})
			t.ov(37, 78, 13, 5, [S[0], S[0], S[1], S[3], S[4]], {"toon": 1})
			var pl := mid(t)
			pl.dy = -pl.img.get_height() + 3
			uit["bord/%d/%d" % [kant, k]] = pl
	var t := Penseel.new(26, 24)                         # Komma wijst: deze
	t.vh([[13, 22], [2, 10], [9, 10], [9, 2], [17, 2], [17, 10], [24, 10]], Palet.GEEL, {"toon": 1})
	uit["pijl"] = mid(t)

# ------------------------------------------------------------------ de bal

const VACHT := {"hond": [Color("#8A5A44"), Color("#6E4636")], "poes": [Color("#E9A060"), Color("#F8C2B0")], "konijn": [Color("#B98D68"), Color("#F3BFC4")], "vos": [Color("#EEF0F6"), Color("#5C5F78")]}

static func _bal(uit: Dictionary) -> void:
	for soort: String in VACHT:
		for i in 8:
			var t := Penseel.new(92, 92)
			var h := i * TAU / 8.0
			var op := func(hoek: float, r: float) -> Vector2: return Vector2(46, 46) + Vector2.from_angle(h + hoek - PI / 2.0) * r
			for s: int in [-1, 1]:
				var a: Vector2 = op.call(s * 0.34, 30.0)
				var g := rad_to_deg(h + s * (1.15 if soort == "hond" else 0.30))
				var rij: Array = [VACHT[soort][0].lightened(0.2), VACHT[soort][0].lightened(0.1), VACHT[soort][0], VACHT[soort][0].darkened(0.12), VACHT[soort][0].darkened(0.25)]
				match soort:
					"hond": t.ov(a.x, a.y, 6, 11, rij, {"hoek": g, "toon": 2})
					"konijn":
						t.ov(a.x, a.y, 5, 16, rij, {"hoek": g, "toon": 2})
						t.ov(a.x, a.y, 2.4, 12, [VACHT[soort][1]], {"hoek": g, "lijn": false, "glad": true, "toon": 0})
					_:
						var u := Vector2.from_angle(h + s * 0.34 - PI / 2.0)
						var w := u.orthogonal()
						t.vh([[a.x + u.x * 13, a.y + u.y * 13], [a.x + w.x * 8 - u.x * 5, a.y + w.y * 8 - u.y * 5], [a.x - w.x * 8 - u.x * 5, a.y - w.y * 8 - u.y * 5]], rij, {"toon": 2})
						t.vh([[a.x + u.x * 7, a.y + u.y * 7], [a.x + w.x * 4 - u.x * 5, a.y + w.y * 4 - u.y * 5], [a.x - w.x * 4 - u.x * 5, a.y - w.y * 4 - u.y * 5]], [VACHT[soort][1]], {"lijn": false, "glad": true, "toon": 0})
				var b: Vector2 = op.call(PI + s * 0.42, 31.0)                                              # de ronde oren van Komma, aan de andere kant
				t.ov(b.x, b.y, 9, 9, [Color("#C9C2CF"), Color("#B7AFC0"), Color("#A79FB2"), Color("#958CA2"), Color("#837A92")], {"toon": 1})
				t.ov(b.x, b.y, 5.5, 5.5, [Palet.ROZE[1]], {"lijn": false, "glad": true, "toon": 0})
			var st: Vector2 = op.call(PI * 0.5, 30.0)                                                      # en de punt van een das
			t.st([[st.x, st.y], [st.x + (st.x - 46) * 0.42, st.y + (st.y - 46) * 0.42]], 5, ROOD)
			t.ov(46, 46, 27, 27, [S[0], S[0], S[1], S[2], S[4]], {"bol": true, "toon": 1})
			for j in 5:
				var q: Vector2 = op.call(j * 1.9 + 0.4, 8.0 + (j * 7) % 15)
				t.ov(q.x, q.y, 3.4, 2.2, [S[3]], {"lijn": false, "glad": true, "toon": 0, "hoek": rad_to_deg(h) + j * 40})
			uit["bal/%s/%d" % [soort, i]] = mid(t)

# ------------------------------------------------------------------ klein spul

static func _klein(uit: Dictionary) -> void:
	for i in 3: uit["stuif/%d" % i] = Top._wolkje([3.4, 5.0, 6.6][i])
	for i in 2:
		uit["roet/%d" % i] = Top._wolkje([6.0, 9.0][i])
		var pl: Art.Plaat = uit["roet/%d" % i]
		for y in pl.img.get_height(): for x in pl.img.get_width():
			var k := pl.img.get_pixel(x, y)
			if k.a > 0.0: pl.img.set_pixel(x, y, Palet.GROT[1 if k.r > 0.95 else 2 if k.r > 0.8 else 4])
	uit["vlok/0"] = Teken.vel([".w.", "www", ".w."], {"w": Color.WHITE}, -1, -1)
	uit["vlok/1"] = Teken.vel(["ww", "ww"], {"w": Color.WHITE}, -1, -1)
	uit["vlok/2"] = Teken.vel(["w"], {"w": Color.WHITE}, 0, 0)
	uit["glans/0"] = Teken.vel(["..w..", "..w..", "wwwww", "..w..", "..w.."], {"w": Color.WHITE}, -2, -2)
	uit["glans/1"] = Teken.vel([".w.", "www", ".w."], {"w": Color.WHITE}, -1, -1)
	uit["druppel"] = Teken.vel([".c.", "ccc", "cCc", ".C."], {}, -1, -2)
	uit["blad/0"] = Teken.vel([".oo.", "oOOo", ".oo."], {}, -2, -1)
	uit["blad/1"] = Teken.vel(["oo", "Oo", "oO"], {}, -1, -1)
	uit["zz"] = Teken.vel(["wwwww", "...w.", "..w..", ".w...", "wwwww"], {"w": Color("#B8D4F0")}, -2, -2)
	uit["roep"] = Teken.vel(["w....w", ".w..w.", "......", "ww..ww"], {"w": Color("#FFFDF6")}, -3, -3)
	uit["geur/0"] = Teken.vel(["..w.", ".w..", ".w..", "..w.", "...w", "...w", "..w.", ".w.."], {"w": Color("#FFF3D2")}, -2, -4)
	uit["geur/1"] = Teken.vel([".w..", "..w.", "..w.", ".w..", "w...", "w...", ".w..", "..w."], {"w": Color("#FFF3D2")}, -2, -4)
	var zon: Array = []
	Vorm.ell(zon, 0, 5, 0, 7, 5, 7, Palet.GRAS[2], {"e": 2.4, "ymin": 0})
	Vorm.spikkel(zon, 0, [Palet.GRAS[1], Palet.GRAS[3], Palet.GRAS[0]], 0.6, 4)
	uit["sla"] = Art.bak(zon)
