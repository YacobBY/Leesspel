# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de weg ligt, de vlag, en wat er opstuift. Voetpunt = het midden van de baan. Wat dwars over de baan staat heeft twee helften: `achter` en `voor`;
## de loper gaat ertussendoor.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const HOUT: Array = Palet.HOUT
const DWARS := Vector3(0.12, 0, 0.99)              ## zo loopt iets dwars over de baan: op het scherm naar linksonder
const OPZIJ := Vector3(0.707, 0, -0.707)           ## en zo loopt de baan

static func platen() -> Dictionary:
	var uit := {}
	var r = load("res://race/rondding.gd").new()
	_tuin(uit, r)
	_strand(uit, r)
	_klein(uit)
	return uit

## Een tekening met het voetpunt op (x, y) van het vel.
static func _op(t: Penseel, x: int, y: int) -> Art.Plaat:
	var img := t.klaar()
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - x, r.position.y - y)

## Water op de weg: een ovaal met een oever, licht en rimpels; `voor` is de onderste helft, die over de loper heen komt.
static func _plas(uit: Dictionary, naam: String, breed: int, hoog: int, rij: Array, oever: Array) -> void:
	var b := breed + 12
	var h := hoog + 10
	var m := Vector2(b, h) * 0.5
	for laag in 2:
		var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in b:
				var q := Vector2((x + 0.5 - m.x) / (breed * 0.5), (y + 0.5 - m.y) / (hoog * 0.5))
				var d := q.length() + 0.10 * (Ruis.vlek(x, y * 2.0, 15.0, 7) - 0.5)
				if laag == 0:
					if d < 1.0:
						var t := 0.5 + q.y * 0.5 + 0.22 * (Ruis.vlek(x, y * 3.0, 24.0, 3) - 0.5)
						var k: Color = rij[clampi(1 + int((1.0 - t) * 3.4), 0, 4)]
						if d > 0.93: k = rij[4]
						if Ruis.vlek(x * 0.5, y * 3.0, 7.0, 12) > 0.80 and d < 0.86: k = rij[0]
						img.set_pixel(x, y, k)
					elif d < 1.13: img.set_pixel(x, y, oever[3] if d < 1.06 else oever[2] if (x + y) % 2 else Color(0, 0, 0, 0))
				elif d < 0.97 and q.y > 0.10:
					var k2: Color = rij[2 if q.y > 0.5 else 3]
					if Ruis.vlek(x * 0.5, y * 3.0, 7.0, 12) > 0.80: k2 = rij[0]
					img.set_pixel(x, y, k2)
		uit[naam + ("_voor" if laag else "")] = Art.Plaat.new(img, -int(m.x), -int(m.y))

# ------------------------------------------------------------------ de tuin, van heel dichtbij

static func _tuin(uit: Dictionary, r) -> void:
	_plas(uit, "plas", 104, 30, Palet.WATER, Palet.AARDE)
	for gat in 2: uit["blad%d" % gat] = _sla(gat == 1)
	uit["tak"] = r.maak(func(v) -> void:
		v._staf(OPZIJ * -13.0 + Vector3(0, 3.0, 4), OPZIJ * 14.0 + Vector3(0, 4.4, -5), 2.5, 2.0, HOUT[3], "kop")
		v._staf(OPZIJ * 2.0 + Vector3(0, 4, -1), OPZIJ * 6.0 + Vector3(0, 11, 1), 1.5, 0.8, HOUT[3], "kop", 0.6)
		v._staf(OPZIJ * -6.0 + Vector3(0, 4, 2), OPZIJ * -10.0 + Vector3(0, 9, 4), 1.3, 0.8, HOUT[3], "kop", 0.6)
		v._blad(OPZIJ * 7.6 + Vector3(0, 14, 1), Vector3(0.5, 0.8, -0.3), Vector3(0, 0.3, 1), Vector3(4.6, 2.8, 0.7), Palet.LOOF[2], "blad")
		for i in 7: v._kleur(OPZIJ * (-11.0 + i * 3.7) + Vector3(0, 5.2, 3.4 - i * 1.4), Vector3(1.3, 0.8, 0.8), HOUT[4], "kop"))
	uit["gieter"] = r.maak(func(v) -> void:
		var rij: Array = Palet.MINT
		v._bus(Vector3(-22, 17, 0), 14.0, 15.0, 13.0, rij[2], "kop", 2.0)
		v._bus(Vector3(-22, 31, 0), 1.2, 13.8, 13.8, rij[1], "rand", 0.8)
		v._bus(Vector3(-22, 10, 0), 1.4, 15.3, 15.1, rij[3], "band", 0.6)
		v._staf(Vector3(-22, 12, 0) + OPZIJ * 13.0, Vector3(-22, 33, 0) + OPZIJ * 34.0, 3.6, 2.4, rij[2], "tuit")
		v._deel(Vector3(-22, 34.6, 0) + OPZIJ * 36.0, -0.9, 0.785)
		v._bus(Vector3.ZERO, 1.4, 3.0, 5.4, rij[1], "kopje", 0.6)
		v._terug()
		var vorig := Vector3(-22, 28, 0) - OPZIJ * 12.0
		for i in 10:
			var a := i / 9.0 * PI
			var q := Vector3(-22, 22, 0) - OPZIJ * (13.0 + sin(a) * 11.0) + Vector3(0, cos(a) * 12.0, 0)
			if i > 0: v._staf(vorig, q, 2.0, 2.0, rij[3], "hengsel")
			vorig = q)
	# een hek van sateprikkers: de palen dwars over de weg, met onderaan een kier. Wie klopt ontdekt een deurtje: voor0 = gewoon hek, voor1 = deurtje open, voor2 = dicht
	for deel: String in ["achter", "voor"]:
		for open in 3:
			if deel == "achter" and open: continue
			uit["prikhek_%s%s" % [deel, open if deel == "voor" else ""]] = r.maak(func(v) -> void:
				var van := -20.0 if deel == "achter" else 3.0
				for i in 4:
					var m := DWARS * (van + i * 5.4)
					var laag := 0.0 if i in ([0] if deel == "achter" else [3]) else 10.5
					if deel == "voor" and open > 0 and i in [0, 1]: continue
					v._staf(m + Vector3(0, laag, 0), m + Vector3(0, 39, 0), 1.25, 1.25, Palet.ZAND[2], "kop" if i in [0, 3] else "prik%d" % i)
					v._staf(m + Vector3(0, 39, 0), m + Vector3(0, 43.5, 0), 1.25, 0.2, Palet.ZAND[1], "punt%d" % i)
				for y: float in [12.0, 31.0]: v._staf(DWARS * (van - 1.0) + Vector3(1.2, y, 0), DWARS * (van + 17.4) + Vector3(1.2, y, 0), 1.25, 1.25, Palet.ZAND[3], "dwars%d" % int(y))
				if deel == "voor" and open > 0:
					var hoek := DWARS * 8.6 + Vector3(0, 12, 0)
					var dicht := DWARS if open == 2 else (OPZIJ * 0.9 + DWARS * 0.2)
					for i in 3: v._staf(hoek - dicht * (i * 2.6 + 1.0) + Vector3(1, 1.5, 0), hoek - dicht * (i * 2.6 + 1.0) + Vector3(1, 17, 0), 1.5, 1.5, Palet.ROOD[1], "deur%d" % i)
					v._bol(hoek - dicht * 6.6 + Vector3(2.8, 9, 0), Vector3.ONE * 1.1, Palet.GEEL[2], "knop"))
	for h: String in ["loop0", "loop1", "praat"]: uit["mier/" + h] = r.maak(func(v) -> void: _mier(v, h))
	for h: String in ["slaap0", "slaap1", "wakker", "blij"]: uit["beest/" + h] = r.maak(func(v) -> void: _beestje(v, h))
	uit["pompoen"] = r.maak(func(v) -> void:
		for i in 9:
			var a := i / 9.0 * TAU + 0.35
			v._bol(Vector3(cos(a) * 8.6, 15.6, sin(a) * 8.6), Vector3(9.4, 15.4, 9.4), Color("#F2A154") if i % 2 else Color("#E88F48"), "rib%d" % i if i else "kop")
		v._staf(Vector3(0, 29, 0), Vector3(1.5, 37, 1.0), 2.6, 1.8, Palet.LOOF[4], "steel")
		v._blad(Vector3(6, 31.5, 5), Vector3(1, -0.1, 0.4), Vector3(-0.4, 0, 1), Vector3(6.4, 4.4, 0.9), Palet.LOOF[2], "blad"))
	uit["tomaat"] = r.maak(func(v) -> void:
		v._bol(Vector3(0, 5.4, 0), Vector3(6.4, 5.4, 6.4), Palet.ROOD[2], "kop")
		for i in 5: v._blad(Vector3(0, 10.4, 0) + Vector3(cos(i * 1.256), -0.05, sin(i * 1.256)) * 2.4, Vector3(cos(i * 1.256), -0.25, sin(i * 1.256)), Vector3(-sin(i * 1.256), 0, cos(i * 1.256)), Vector3(3.0, 1.1, 0.6), Palet.LOOF[3], "groen")
		v._staf(Vector3(0, 10, 0), Vector3(0.6, 13.4, 0), 0.8, 0.6, Palet.LOOF[4], "steel"))
	uit["pijl"] = _wegwijzer()
	for i in 2: uit["vlag%d" % i] = _vlag(i, Palet.ROOD)
	uit["blok"] = r.maak(func(v) -> void:                          # waar het blad op ligt dat ze winnen
		v._bus(Vector3(0, 4.2, 0), 4.2, 12.5, 11.8, HOUT[3], "kop", 1.0)
		v._kleur(Vector3(0, 9.4, 0), Vector3(11.4, 1.6, 11.4), HOUT[1], "kop")
		v._kleur(Vector3(0, 9.6, 0), Vector3(7.2, 1.9, 7.2), HOUT[2], "kop")
		v._kleur(Vector3(0, 9.8, 0), Vector3(4.0, 2.2, 4.0), HOUT[1], "kop"))

static func _sla(gat: bool) -> Art.Plaat:
	var t := Penseel.new(80, 48)
	var rand: Array = []
	for i in 40:
		var a := i / 40.0 * TAU
		var g := 1.0 + 0.09 * sin(a * 9.0) + 0.05 * sin(a * 5.0 + 1.0)
		rand.append([40 + cos(a) * 34 * g, 24 + sin(a) * 17 * g])
	t.vh(rand, Palet.LOOF, {"toon": 1})
	t.ov(41, 23, 26, 11, Palet.LOOF, {"toon": 0, "lijn": false, "glad": true})
	t.st([[8, 27], [30, 25], [70, 22]], 3.0, [Color("#F4F8D8"), Color("#F4F8D8"), Color("#E6F0B8")], {"lijn": false})
	for q: Array in [[22, 26, 16, 14], [22, 26, 18, 36], [36, 25, 33, 11], [36, 25, 35, 38], [50, 23, 50, 11], [50, 23, 52, 36], [61, 23, 63, 15]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Color("#E6F0B8")], {"lijn": false, "toon": 0})
	if gat:                                          # een gat in de vorm van een slak
		for q: Array in [[37, 22, 9.5], [30, 31, 3.2], [35, 32, 3.2], [40, 32, 3.2], [45, 32, 3.2], [50, 31, 3.2], [54, 29, 3.4], [54, 25, 1.6], [54, 22, 1.6], [54, 18, 2.6], [59, 25, 1.4], [60, 22, 1.4], [60, 19, 2.4]]: t.gum(q[0], q[1], q[2])
	return _op(t, 40, 26)

## Drie bolletjes op een rij, en twee sprieten.
static func _mier(v, h: String) -> void:
	var k := Color("#D98F62")
	var w := 1.2 if h == "loop1" else -1.2 if h == "loop0" else 0.0
	v._lijf(0.35)
	v._bol(Vector3(-9.4, 6.4, 0), Vector3(5.2, 4.4, 4.2), k, "kont")
	v._bol(Vector3(-1.8, 5.2, 0), Vector3(2.8, 2.6, 2.4), k.lightened(0.12), "midden")
	for s: float in [-1.0, 1.0]:
		for i in 3: v._staf(Vector3(-3.6 + i * 1.8, 4.6, s * 1.4), Vector3(-6.6 + i * 4.6 + w * s * (1 if i % 2 else -1), 0.4, s * 5.0), 0.6, 0.5, Color("#8F5A48"), "poot")
		v._staf(Vector3(6.0, 11.6, s * 1.2), Vector3(8.6, 17.6, s * 3.4), 0.5, 0.5, Color("#8F5A48"), "spriet", 0.2)
		v._bol(Vector3(8.8, 18.2, s * 3.5), Vector3.ONE * 1.0, Color("#8F5A48"), "spriet")
	v._bol(Vector3(5.2, 8.4, 0), Vector3(4.3, 4.1, 4.3), k.lightened(0.18), "kop", 0.6)
	v._kijkers(Vector3(8.6, 9.6, 2.2), "open")
	v._stip(Vector3(9.0, 6.4, 0.3), ["mmm", "mrm", "mmm"] if h == "praat" else ["m..m", ".mm."], {"m": Color("#4F3036"), "r": Color("#EE93A0")})

static func _beestje(v, h: String) -> void:
	var slaapt := h.begins_with("slaap")
	var adem := 0.7 if h == "slaap1" else 0.0
	v._lijf(-0.3)
	v._bol(Vector3(-1.5, 4.6, 0), Vector3(9.4, 8.4 + adem, 8.4), Palet.ROOD[2], "schild")
	v._kleur(Vector3(-1.5, 13.0 + adem, 0), Vector3(9.6, 9.0, 0.5), Color("#5B4A55"), "schild")
	for q: Array in [[-5.0, 9.4, 5.6, 2.2], [1.6, 10.2, 5.4, 2.0], [-1.0, 5.6, 8.4, 2.2], [-8.6, 7.0, 3.0, 2.0], [-5.0, 11.4, -4.2, 2.0]]: v._kleur(Vector3(q[0], q[1] + adem, q[2]), Vector3.ONE * q[3], Color("#5B4A55"), "schild")
	v._bol(Vector3(8.0, 4.8 if slaapt else 7.0, 0), Vector3(4.2, 4.0, 4.6), Color("#5B4A55"), "kop")
	v._kleur(Vector3(11.4, 4.2 if slaapt else 6.4, 0), Vector3(2.6, 2.8, 3.6), Color("#F7DDB0"), "kop")
	for s: float in [-1.0, 1.0]:
		v._staf(Vector3(9.0, 8.0 if slaapt else 10.4, s * 1.8), Vector3(11.4 if slaapt else 10.6, 10.6 if slaapt else 14.4, s * 3.0), 0.6, 0.6, Color("#5B4A55"), "kop", 0.2)
		for i in 3: if not slaapt: v._staf(Vector3(-5.0 + i * 5.0, 2.4, s * 6.0), Vector3(-6.0 + i * 5.6, 0.4, s * 8.8), 0.9, 0.7, Color("#5B4A55"), "poot")
	v._kijkers(Vector3(11.6, 4.8 if slaapt else 7.2, 2.0), "dicht" if slaapt else "blij" if h == "blij" else "open")
	v._stip(Vector3(12.0, 2.8 if slaapt else 5.0, 0.3), ["m..m", ".mm."] if h != "blij" else ["mmmm", ".rr."], {"m": Color("#8C4650"), "r": Color("#EE93A0")})

## Twee planken op een stokje: de vlag en de tomaat.
static func _wegwijzer() -> Art.Plaat:
	var t := Penseel.new(80, 84)
	t.bk(37, 10, 42, 82, HOUT, {"toon": 3})
	t.vh([[14, 12], [58, 12], [68, 21], [58, 30], [14, 30]], HOUT, {"toon": 1})
	t.vh([[62, 38], [20, 38], [10, 47], [20, 56], [62, 56]], HOUT, {"toon": 1})
	t.st([[30, 16], [30, 27]], 1.6, HOUT, {"toon": 5, "lijn": false})
	t.vh([[31, 15], [42, 18], [31, 22]], Palet.ROOD, {"toon": 2, "lijn": false})
	t.ov(40, 48, 6, 5.4, Palet.ROOD, {"bol": true, "lijn": false})
	t.st([[37, 43], [40, 44], [43, 43]], 1.6, Palet.LOOF, {"toon": 3, "lijn": false})
	return _op(t, 39, 80)

static func _vlag(k: int, rij: Array) -> Art.Plaat:
	var t := Penseel.new(70, 104)
	t.bk(8, 4, 12, 102, HOUT, {"toon": 2})
	t.ov(10, 4, 3.4, 3.4, Palet.GEEL, {"bol": true})
	var boven: Array = []
	var onder: Array = []
	for i in 9:
		var g := sin(i * 0.9 + k * PI) * (0.5 + i * 0.34)
		boven.append([12 + i * 5.6, 10 + g + i * 0.6])
		onder.push_front([12 + i * 5.6, 38 + g - i * 0.4])
	t.vh(boven + onder, rij, {"toon": 2})
	t.verf(Rect2i(12, 0, 58, 50), func(x: int, y: int, c: Color) -> Color:          # witte blokjes: hier is het einde
		var g := sin((x - 12) / 5.6 * 0.9 + k * PI) * (0.5 + (x - 12) / 5.6 * 0.34)
		return (Palet.WITHOUT[0] if (x + y) % 5 else Palet.WITHOUT[1]) if posmod(int((x - 12) / 9.0) + int((y - g) / 9.0), 2) == 0 and c.r > 0.72 and c.g < 0.7 else c)
	return _op(t, 10, 100)

# ------------------------------------------------------------------ het strand

const ZAND := [Color("#FBE6BE"), Color("#F1D3A0"), Color("#E3BC86"), Color("#CDA06E")]

static func _strand(uit: Dictionary, r) -> void:
	_plas(uit, "poel", 150, 40, Palet.ZEE, Palet.ZAND)
	for deel: String in ["achter", "voor"]:
		uit["touw_" + deel] = r.maak(func(v) -> void:
			var s := -1.0 if deel == "achter" else 1.0
			var paal: Vector3 = DWARS * 17.0 * s
			v._staf(paal, paal + Vector3(0, 13, 0), 3.4, 3.0, HOUT[4], "kop")
			v._kleur(paal + Vector3(0, 15.4, 0), Vector3(3.4, 1.6, 3.4), HOUT[2], "kop")
			v._bus(paal + Vector3(0, 9.4, 0), 1.5, 4.2, 4.2, Palet.ZAND[1], "lus", 0.8)
			var vorig: Vector3 = paal + Vector3(0, 9.4, 0)
			for i in range(1, 7):
				var u := i / 6.0
				var q := DWARS * 17.0 * s * (1.0 - u) + Vector3(0, 9.4 - 3.4 * sin(u * PI * 0.5), 0)
				v._staf(vorig, q, 1.6, 1.6, Palet.ZAND[1] if i % 2 else Palet.ZAND[3], "touw")
				vorig = q)
		for gat in 2:                                          # wrakhek_achter1: met een gat voor de deur, die pas te zien is als je hem zoekt
			if deel == "voor" and gat: continue
			uit["wrakhek_" + deel + ("1" if gat else "")] = r.maak(func(v) -> void:
				var van := -21.0 if deel == "achter" else 5.0
				for i in 2:
					var m: Vector3 = DWARS * (van + 2.0 + i * 12.6)
					v._staf(m, m + Vector3(0, 27 - i * 2, 0), 2.4, 2.1, HOUT[4], "kop" if i == 0 else "paal")
				for q: Array in [[8.0, 0.6, 1], [19.0, -0.8, 2]]: v._staf(DWARS * van + Vector3(1.6, q[0], 0), DWARS * (van + (17.0 if deel == "voor" or gat else 29.0)) + Vector3(1.6, q[0] + q[1], 0), 2.0, 1.8, HOUT[q[2]], "plank%d" % q[2]))
	for open in 2: uit["wrakdeur%d" % open] = r.maak(func(v) -> void:
		var rij: Array = Palet.BLAUW
		var s := DWARS * -4.4
		var naar: Vector3 = DWARS if open == 0 else -OPZIJ * 0.94 + DWARS * 0.3
		for i in 3: v._staf(s + naar * (1.4 + i * 3.0) + Vector3(2, 2.5, 0), s + naar * (1.4 + i * 3.0) + Vector3(2, 24, 0), 1.8, 1.8, rij[1 + i % 2], "kop" if i == 0 else "p%d" % i)
		v._staf(s + naar * 0.6 + Vector3(3, 14, 0), s + naar * 8.2 + Vector3(3, 14, 0), 0.9, 0.9, rij[3], "lat")
		v._bol(s + naar * 7.6 + Vector3(4.2, 12, 0), Vector3.ONE * 1.3, Palet.GEEL[2], "knop"))
	for stuk in 2: uit["kasteel%d" % stuk] = r.maak(func(v) -> void: _kasteel(v, stuk == 1))
	for hoed in 2: uit["parasol%d" % hoed] = r.maak(func(v) -> void:
		if hoed == 0:
			v._staf(Vector3(-20, 0, 0), Vector3(3, 44, 0) , 1.5, 1.5, HOUT[1], "kop")
			v._deel(Vector3(3.6, 45, 0), 0.50, 0.0)
		else: v._bol(Vector3.ZERO, Vector3.ONE, Palet.ROOD[3], "kop")
		v._bol(Vector3.ZERO, Vector3(21, 9.4, 21), Palet.WITHOUT[0], "doek")
		for i in 6:
			var a := i / 6.0 * TAU + 0.4
			v._kleur(Vector3(cos(a) * 14.0, 3.0, sin(a) * 14.0), Vector3(12.5, 14.0, 4.4), Palet.ROOD[1], "doek", Vector3(0, -a, 0))
		v._bol(Vector3(0, 10.0, 0), Vector3.ONE * 1.9, Palet.ROOD[2], "bol"))
	uit["duin"] = _duin()
	for h: String in ["slaap0", "slaap1", "wakker", "vlieg0", "vlieg1", "zit"]: uit["meeuw/" + h] = r.maak(func(v) -> void: _meeuw(v, h))
	uit["stok"] = r.maak(func(v) -> void:
		v._staf(OPZIJ * -7.0 + Vector3(0, 1.8, 0), OPZIJ * 7.0 + Vector3(0, 2.2, 0), 1.5, 1.3, HOUT[3], "kop")
		v._staf(OPZIJ * 2.0 + Vector3(0, 2, 0), OPZIJ * 4.6 + Vector3(0, 5, 0), 0.9, 0.7, HOUT[3], "kop", 0.4))
	uit["halve"] = r.maak(func(v) -> void: v._staf(OPZIJ * -3.6 + Vector3(0, 1.8, 0), OPZIJ * 3.0 + Vector3(0, 2.0, 0), 1.5, 1.4, HOUT[3], "kop"))

static func _kasteel(v, stuk: bool) -> void:
	for q: Array in [[-9.0, -9.0, 5.6, 24.0], [9.0, -9.0, 5.6, 26.0], [-9.0, 9.0, 5.6, 21.0], [9.0, 9.0, 5.8, 24.0]]:
		var om: bool = stuk and q[1] > 0.0
		var h: float = q[3] * (0.34 if om else 1.0)
		v._bus(Vector3(q[0], h * 0.5, q[1]), h * 0.5, q[2] + (2.6 if om else 0.7), q[2] + (0.6 if om else 0.0), ZAND[0], "kop" if q[0] < 0 and q[1] < 0 else "toren%d%d" % [int(q[0]), int(q[1])], 0.8)
		if om:
			v._bol(Vector3(q[0] + 3.0, 1.5, q[1] + 4.4), Vector3(5.4, 3.2, 4.8), ZAND[1], "puin")
			continue
		for i in 5:
			var a := i / 5.0 * TAU + 0.5
			v._bol(Vector3(q[0] + cos(a) * (q[2] - 1.2), h + 0.6, q[1] + sin(a) * (q[2] - 1.2)), Vector3(1.5, 1.9, 1.5), ZAND[1], "tand%d%d" % [int(q[0]), int(q[1])])
		v._kleur(Vector3(q[0] + 4.0, h * 0.66, q[1] + 4.0), Vector3(2.0, 2.4, 2.0), ZAND[3], "toren%d%d" % [int(q[0]), int(q[1])])
	for w: Array in [[Vector3(9, 6.4, 0), Vector3(3.0, 7.4, 9.0)], [Vector3(0, 6.4, 9), Vector3(9.0, 7.4, 3.0)]]: if not stuk or w[0].x > 0: v._bol(w[0], w[1], ZAND[1], "muur%d" % int(w[0].x))
	v._kleur(Vector3(12, 3.0, 0), Vector3(3.0, 5.6, 3.4), HOUT[4], "muur9")
	v._staf(Vector3(9, 26, -9), Vector3(9, 37, -9), 0.6, 0.6, HOUT[4], "stok")
	v._blad(Vector3(11.4, 34.6, -11.4), OPZIJ, Vector3.UP, Vector3(3.6, 2.4, 0.5), Palet.ROOD[2], "vlaggetje")

const DUIN_B := 180
const DUIN_H := 44
## De lijn van het duin; het spel loopt er met dezelfde som overheen.
static func duinlijn(u: float) -> float: return DUIN_H * pow(sin(clampf(u, 0.0, 1.0) * PI), 1.5)

static func _duin() -> Art.Plaat:
	var img := Image.create_empty(DUIN_B, DUIN_H + 34, false, Image.FORMAT_RGBA8)
	for x in DUIN_B:
		var top := DUIN_H - duinlijn((x + 0.5) / DUIN_B)
		for y in range(int(top), DUIN_H + int(26.0 * sin(PI * (x + 0.5) / DUIN_B)) + 1):
			var d := y - top
			var n := Ruis.vlek(x + y * 0.6, y * 2.0, 26.0, 5)
			var k: Color = ZAND[0] if d < 3.0 or n > 0.62 else ZAND[1] if n > 0.30 else ZAND[2]
			if d < 1.0: k = ZAND[2]
			elif int(d + 3.0 * sin(x * 0.09)) % 9 == 0 and n < 0.55: k = ZAND[2]
			img.set_pixel(x, y, k)
	for q: Array in [[64, 9], [70, 12], [76, 8], [112, 10], [118, 13], [97, 7]]:               # helm
		for i in 5:
			var top := DUIN_H - duinlijn((q[0] + 0.5) / DUIN_B)
			for j in q[1] + i % 3:
				var x: int = int(q[0]) + i - 2 + roundi((i - 2) * j * j * 0.022)
				if x >= 0 and x < DUIN_B and top - j >= 0: img.set_pixel(x, int(top) - j, Palet.WEI[2 + i % 3])
	return Art.Plaat.new(img, -DUIN_B / 2, -DUIN_H)

static func _meeuw(v, h: String) -> void:
	var wit := Color("#FFFDF6")
	var grijs := Color("#B9C2D2")
	var oranje := Color("#F2A63C")
	var slaapt := h.begins_with("slaap")
	var vliegt := h.begins_with("vlieg")
	var adem := 0.4 if h == "slaap1" else 0.0
	var op := 0.0 if vliegt or slaapt or h == "zit" else 2.6
	v._lijf(-0.2)
	v._bol(Vector3(0, 4.6 + op, 0), Vector3(6.6, 4.2 + adem, 4.4), wit, "kop")
	v._blad(Vector3(-6.6, 5.0 + op, 0), Vector3(-1, 0.1, 0), Vector3(0, 0, 1), Vector3(3.2, 1.9, 0.8), Color("#6E7488"), "staart")
	for s: float in [-1.0, 1.0]:
		if vliegt:
			var y := 5.0 if h == "vlieg0" else -4.0
			v._blad(Vector3(-0.8, 6.4 + y * 0.6, s * 9.0), Vector3(-0.15, y * 0.13, s), Vector3(1, 0, 0), Vector3(7.8, 3.0, 0.8), grijs, "vleugel%d" % int(s))
			v._kleur(Vector3(-1.6, 6.8 + y, s * 15.4), Vector3(4.0, 5.0, 2.6), Color("#6E7488"), "vleugel%d" % int(s))
		else: v._blad(Vector3(-1.2, 5.6 + op, s * 4.0), Vector3(-1, -0.12, 0), Vector3(0, 1, 0.3 * s), Vector3(6.4, 2.8, 1.0), grijs, "vleugel%d" % int(s))
		if op > 0.0: v._staf(Vector3(0.4, 3.4, s * 1.6), Vector3(0.8, 0.4, s * 1.8), 0.6, 0.6, oranje, "poot")
	var kop := Vector3(3.4, 8.0, 0.6) if slaapt else Vector3(5.6, 10.4 + op, 0)
	v._deel(kop, 0.0, 0.5)
	v._bol(Vector3.ZERO, Vector3(3.6, 3.4, 3.5), wit, "kop", 1.0)
	if not slaapt: v._staf(Vector3(2.8, -0.6, 0), Vector3(6.6, -1.4, 0), 1.2, 0.8, oranje, "snavel")
	else: v._staf(Vector3(1.8, -1.6, 0), Vector3(-0.6, -2.6, 2.2), 1.1, 0.7, oranje, "snavel")
	v._kijkers(Vector3(2.4, 0.9, 1.9), "dicht" if slaapt else "blij" if h == "zit" else "open")
	v._terug()

# ------------------------------------------------------------------ wat er opstuift

static func _klein(uit: Dictionary) -> void:
	uit["blaadje0"] = Teken.vel([".gh.", "gggh", "GGg.", ".G.."])
	uit["blaadje1"] = Teken.vel(["hh..", "gggh", ".GGg"])
	uit["blaadje2"] = Teken.vel([".g", "gh", "Gg", "G."])
	uit["schuim0"] = Teken.vel([".ww.", "wwww", "wwcw", ".cc."])
	uit["schuim1"] = Teken.vel(["ww", "wc"])
	uit["schuim2"] = Teken.vel([".w.", "wcw", ".w."])
	for k in 3:                                                     # een stofwolkje dat uitdijt; wit, het spel kleurt het
		var r: float = [3.4, 5.4, 6.8][k]
		var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		for y in 16:
			for x in 16:
				var d := Vector2(x - 7.5, y - 7.5).length() + 1.2 * (Ruis.punt(x / 2, y / 2, k) - 0.5)
				if d < r and not (k == 2 and (d < 3.4 or (x + y) % 2 == 0 and d < 5.0)): img.set_pixel(x, y, Color.WHITE if y - 7.5 < r * 0.25 - (x - 7.5) * -0.2 else Color("#DDD6DC"))
		uit["stof%d" % k] = Art.Plaat.new(img, -8, -8)
	uit["drup"] = Teken.vel([".....B.....", ".....B.....", "....BbB....", "....BbB....", "...BbbbB...", "..BbbcbbB..", ".BbbccwbbB.", ".BbccwwbbB.", ".BbbccwbbB.", ".BbbbccbbB.", "..BbbbbbB..", "...BBBBB..."])
	uit["spat"] = Teken.vel(["C.....C...C", ".C...C...C.", "..c..C..c..", ".CcccccccC."])
	uit["z"] = Teken.vel(["wwwww", "...ww", "..ww.", ".ww..", "wwwww"])
	uit["knipper"] = Teken.vel(["..yy..", ".ylly.", "yllllY", "yllyyY", ".yyYY.", "..YY.."])
	uit["pijltje"] = Teken.vel([".kkkkkkk.", "kyyyyyyyk", "kyyyyyyyk", ".kyyyyyk.", "..kyyyk..", "...kyk...", "....k...."])
	# waar ze zijn, op het lijntje bovenin
	for q: Array in [["haast", {"r": Color("#F2A08F"), "R": Color("#C9605F"), "a": Color("#F7DDB0")}], ["vlug", {"r": Color("#9DB4E4"), "R": Color("#5F78B8"), "a": Color("#DCE6B4")}]]:
		uit["mini/" + q[0]] = Teken.vel([".rrrr..w.w.", "rrRRrr.k.k.", "rRrrRr.aaa.", "rRrRRr.aaa.", "rrRrrraaa..", ".aaaaaaaa.."], q[1])
	uit["mini/draf"] = Teken.vel(["....a..a..", "..lla.aa..", ".llaaaaa..", ".llaakaaa.", "lllaaaaazz", "llaaaaaazz", ".laaa.zzz.", ".aaaa....."], {"a": Color("#D8925F"), "z": Color("#FBE3C4"), "l": Color("#FFF0C6")})
	uit["mini/flap"] = Teken.vel(["..BBBBB..", ".BBBBBBB.", ".AzzzzzA.", "AAzkzkzAA", "AAzzkzzAA", "AAzzzzzAA", "...zzz..."])
	uit["mini/vlag"] = Teken.vel(["errr.", "errrr", "errr.", "e....", "e....", "e....", "e...."])
	for i in 2:
		var t := Penseel.new(96, 40)
		for c: Array in ([[20, 26, 16, 10], [40, 18, 19, 14], [62, 22, 18, 12], [78, 28, 13, 8]] if i == 0 else [[18, 28, 13, 7], [34, 22, 15, 11], [52, 27, 14, 8]]):
			t.ov(c[0], c[1], c[2], c[3], [Color("#FFFFFF"), Color("#FFFFFF"), Color("#E3ECF6")], {"lijn": false, "toon": 1})
		var img := t.klaar(false)
		img.fill_rect(Rect2i(0, 32, 96, 8), Color(0, 0, 0, 0))
		uit["wolk%d" % i] = Art.Plaat.new(img.get_region(img.get_used_rect()), -40, -16)
