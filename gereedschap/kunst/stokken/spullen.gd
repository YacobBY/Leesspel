# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is bij de stokken van Flap, naam -> Art.Plaat. Het voetpunt van een deur, van het hol en van wie erin woont is het midden van de drempel;
## van een stok, een bord en de brief het midden.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")

const KLEUREN: Array = [Palet.ROOD, Palet.MINT, Palet.GEEL, Palet.BLAUW, Palet.LILA]
const INKT := Color("#4A3F47")
const DONKER := [Color("#8C6552"), Color("#76524A"), Color("#634445"), Color("#53393F"), Color("#463139")]
const HOL_B := 76
const HOL_H := 78

static func platen() -> Dictionary:
	var uit := {}
	for i in 5:
		uit["deur/%d" % i] = _deur(KLEUREN[i], false)
		uit["open/%d" % i] = _deur(KLEUREN[i], true)
		uit["hol/%d" % i] = _hol(KLEUREN[i])
	for i in 4:
		uit["groot/%d" % i] = _stok(i * 45.0, 27.0, 6.5, true)
		uit["klein/%d" % i] = _stok(i * 45.0, 10.0, 5.0, false)
	for i in 4: uit["bult/%d" % i] = _bult(i)
	uit["bord"] = _bord(32, 24, 16)
	uit["bord_groot"] = _bord(54, 40, 20)
	uit["brief"] = _brief()
	uit["wapper"] = _wapper()
	uit["plons"] = _plons()
	_erbij(uit)
	_buren(uit)
	return uit

static func _voet(t: Penseel, x: int, y: int, omlijn := true) -> Art.Plaat:
	var img := t.klaar(omlijn)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - x, r.position.y - y)

# ------------------------------------------------------------------ deuren

static func _deur(rij: Array, open: bool) -> Art.Plaat:
	var t := Penseel.new(20, 30)
	t.ov(10, 11, 6.5, 7.5, Palet.STEEN, {"toon": 2})                    # een boog van steen
	t.bk(3.5, 11, 16.5, 27, Palet.STEEN, {"toon": 2})
	t.ov(10, 11.5, 4.5, 5.5, DONKER, {"toon": 3})
	t.bk(5.5, 11, 14.5, 27, DONKER, {"toon": 3, "lijn": false})
	if not open:
		t.ov(10, 11.5, 4.5, 5.5, rij, {"toon": 1, "lijn": false})
		t.bk(5.5, 12, 14.5, 27, rij, {"toon": 1, "lijn": false})
		for y in range(14, 27): t.stip([[8, y], [11, y]], rij[2])
		t.bk(8, 9, 12, 13, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D, Palet.LICHT_D, Palet.LICHT_D], {"toon": 1})
		t.stip([[13, 19], [13, 20]], Palet.GEEL[4])
	t.bk(3, 26, 17, 28, Palet.STEEN, {"toon": 1})
	return _voet(t, 10, 27)

## Een bult gras boven twee deurtjes: daaronder is het hol. Van achter de deurtjes komt er nog een randje aarde onderuit.
static func _bult(i: int) -> Art.Plaat:
	var t := Penseel.new(52, 70)
	var top: float = [31.0, 24.0, 27.0, 20.0][i]
	var scheef: float = [0.0, -3.0, 4.0, 1.0][i]
	if i % 2:                                                            # een schoorsteentje erbovenop
		var x := 26.0 + scheef * 2.0 + 5.0
		t.bk(x - 4, top - 9, x + 4, top + 8, Palet.DAKPAN, {"toon": 2})
		t.bk(x - 5.5, top - 12, x + 5.5, top - 8, Palet.DAKPAN, {"toon": 3})
	var lijn := []
	for k in 25:
		var a := PI + PI * k / 24.0
		lijn.append([26.0 + cos(a) * 18.0 + scheef * maxf(0.0, -sin(a)) * 0.6, 48.0 + sin(a) * (48.0 - top)])
	t.vh([[8, 64]] + lijn + [[44, 64]], Palet.GRAS, {"toon": 2, "bol": true})
	t.verf(Rect2i(0, 0, 52, 66), func(x: int, y: int, k: Color) -> Color:
		if not k in Palet.GRAS: return k
		var v := Ruis.vlek(x + i * 60, y * 1.6, 9.0, 21)
		return Palet.GRAS[0 if v > 0.78 and y < top + 14.0 else 1 if v > 0.5 or y < top + 5.0 else 2 if v > 0.25 else 3])
	t.vh([[10.5, 64], [10.5, 42], [14, 37.5], [26, 35.5], [38, 37.5], [41.5, 42], [41.5, 64]], DONKER, {"toon": 1})
	for x in range(11, 42, 3): t.st([[x, 35.6 + absf(x - 26) * 0.16], [x + (x % 2) - 0.5, 38.6 + absf(x - 26) * 0.2 + x % 3]], 1.3, Palet.GRAS, {"toon": 2 + x % 2, "lijn": false, "glad": true})
	if i == 0: for q: Array in [[16, 36], [22, 33], [33, 35]]: t.stip([[q[0], q[1]], [q[0] + 1, q[1] - 1], [q[0] - 1, q[1] - 1], [q[0], q[1] - 2]], Palet.ROZE[0])
	return _voet(t, 26, 63)

## Hetzelfde deurtje van dichtbij, open: een ronde gang met een lampje, en de deur ernaast.
static func _hol(rij: Array) -> Art.Plaat:
	var t := Penseel.new(HOL_B + 26, HOL_H + 6)
	var m := HOL_B / 2.0 + 2.0
	t.ov(m, 36, 36, 34, Palet.GRAS, {"toon": 4, "bol": true})
	t.bk(m - 36, 36, m + 36, 79, Palet.GRAS, {"toon": 4, "lijn": false})
	t.ov(m, 38, 32, 31, Palet.STEEN, {"toon": 2})
	t.bk(m - 32, 38, m + 32, 79, Palet.STEEN, {"toon": 2, "lijn": false})
	for i in 11:                                                         # voegen tussen de stenen
		var a := PI + PI * i / 10.0
		t.st([[m + cos(a) * 26.0, 38 + sin(a) * 25.0], [m + cos(a) * 31.0, 38 + sin(a) * 30.0]], 1.2, Palet.STEEN, {"toon": 4, "lijn": false, "glad": true})
	for y: int in [50, 62, 74]: t.verf(Rect2i(0, y, HOL_B + 26, 1), func(x: int, _y: int, k: Color) -> Color: return Palet.STEEN[4] if absf(x - m) > 26.0 and absf(x - m) < 32.0 else k)
	t.ov(m, 39, 26, 26, DONKER, {"toon": 2})
	t.bk(m - 26, 39, m + 26, 79, DONKER, {"toon": 2, "lijn": false})
	t.ov(m, 42, 19, 20, DONKER, {"toon": 1, "lijn": false, "glad": true})
	t.bk(m - 19, 42, m + 19, 70, DONKER, {"toon": 1, "lijn": false, "glad": true})
	t.st([[m, 13], [m, 20]], 1.2, Palet.HOUT, {"toon": 5})                # het lampje
	t.ov(m, 23, 4, 3.5, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D, Palet.VUUR], {"toon": 1})
	t.vh([[m - 26, 79], [m - 19, 70], [m + 19, 70], [m + 26, 79]], Palet.HOUT, {"toon": 3, "lijn": false})
	t.vh([[m + 27, 18], [m + 37, 12], [m + 45, 18], [m + 48, 32], [m + 48, 82], [m + 27, 78]], rij, {"toon": 1})      # de deur staat open naar rechts
	for x: int in [33, 39]: t.st([[m + x, 20], [m + x, 78]], 1.0, rij, {"toon": 3, "lijn": false, "glad": true})
	t.ov(m + 37, 34, 4.5, 5.5, Palet.LICHT, {"glad": true})
	t.ov(m + 31, 52, 1.8, 1.8, Palet.GEEL, {"toon": 3})
	t.bk(m - 34, 78, m + 34, 82, Palet.STEEN, {"toon": 1, "rond": 1})
	return _voet(t, int(m), 80)

# ------------------------------------------------------------------ stokken, bord, brief

static func _stok(graden: float, half: float, dik: float, groot: bool) -> Art.Plaat:
	var t := Penseel.new(68, 68)
	var h := deg_to_rad(graden)
	var p := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(h) + Vector2(34, 34)
		return [q.x, q.y]
	if groot:
		t.st([p.call(-6, 0), p.call(-13, -8)], 3.4, Palet.HOUT, {"toon": 3})
		t.st([p.call(10, 0), p.call(17, 7)], 3.0, Palet.HOUT, {"toon": 3})
	t.st([p.call(-half + dik / 2.0, 1.0), p.call(0, -0.6), p.call(half - dik / 2.0, 0.6)], dik, Palet.HOUT, {"toon": 2})
	if groot:
		t.st([p.call(-18, 1), p.call(-8, 0)], 1.0, Palet.HOUT, {"toon": 4, "lijn": false, "glad": true})
		t.st([p.call(2, -1), p.call(13, 1)], 1.0, Palet.HOUT, {"toon": 4, "lijn": false, "glad": true})
		var blad: Array = p.call(-16, -10)
		t.ov(blad[0], blad[1], 4.6, 2.7, Palet.LOOF, {"hoek": graden + 30.0, "toon": 2})
		blad = p.call(20, 8)
		t.ov(blad[0], blad[1], 3.8, 2.4, Palet.LOOF, {"hoek": graden + 40.0, "toon": 3})
	var top: Array = p.call(half - 2.0, 0.6)
	t.ov(top[0], top[1], 1.8, dik * 0.42, Palet.HOUT, {"toon": 0, "lijn": false, "glad": true, "hoek": graden})
	return _voet(t, 34, 34)

## Een nummerbordje op een paaltje.
static func _bord(b: int, h: int, paal: int) -> Art.Plaat:
	var t := Penseel.new(b + 8, h + 18 + paal)
	var m := (b + 8) / 2.0
	t.bk(m - 2.5, h + 8, m + 2.5, h + 10 + paal, Palet.HOUT, {"toon": 4})
	for x: float in [-5.0, -2.0, 2.0, 5.0]: t.st([[m + x * 0.6, h + 11 + paal], [m + x, h + 6 + paal]], 1.4, Palet.GRAS, {"toon": 3, "lijn": false, "glad": true})
	t.bk(4, 12, b + 4, 12 + h, Palet.HOUT, {"toon": 3, "rond": 3})
	t.bk(6, 14, b + 2, 10 + h, Palet.HOUT, {"toon": 0, "rond": 2, "glad": true, "lijn": false})
	t.verf(Rect2i(7, 14, b - 6, h - 4), func(x: int, y: int, k: Color) -> Color: return Palet.HOUT[1] if k == Palet.HOUT[0] and Ruis.vlek(x, y * 4.0, 9.0, 3) > 0.7 else k)
	return _voet(t, int(m), 12 + h / 2)

static func _brief() -> Art.Plaat:
	var t := Penseel.new(70, 48)
	t.bk(3, 4, 67, 44, Palet.WITHOUT, {"toon": 0, "rond": 2})
	t.st([[4, 5], [18, 15]], 1.2, Palet.WITHOUT, {"toon": 3, "lijn": false, "glad": true})
	t.st([[66, 5], [52, 15]], 1.2, Palet.WITHOUT, {"toon": 3, "lijn": false, "glad": true})
	t.bk(55, 30, 64, 41, Palet.ROOD, {"toon": 1})                          # een postzegel met een poot erop
	t.ov(59.5, 37, 2.2, 1.8, Palet.WITHOUT, {"toon": 0, "glad": true, "lijn": false})
	t.stip([[57, 33], [59, 32], [62, 33]], Palet.WITHOUT[0])
	return _voet(t, 35, 24)

## Wat er om een deur blijft hangen die post kreeg.
static func _wapper() -> Art.Plaat:
	var t := Penseel.new(24, 16)
	t.slinger([[1, 3], [6, 7], [12, 8], [18, 7], [23, 3]], 1.2, Palet.ZAND, {"toon": 4})
	for i in 4: t.vh([[2 + i * 5.4, 6 + (1 if i in [1, 2] else 0)], [6.4 + i * 5.4, 6 + (1 if i in [1, 2] else 0)], [4.2 + i * 5.4, 12 + (1 if i in [1, 2] else 0)]], KLEUREN[[0, 2, 1, 4][i]], {"toon": 1})
	return _voet(t, 12, 4)

static func _plons() -> Art.Plaat:
	var t := Penseel.new(80, 60)
	for q: Array in [[14, 24, 20, 44], [26, 10, 32, 42], [40, 4, 40, 42], [54, 10, 48, 42], [66, 24, 60, 44]]:
		t.st([[q[0], q[1]], [q[2], q[3]]], 6.0, Palet.WATER, {"toon": 1})
		t.ov(q[0], q[1], 4.5, 5.0, Palet.WATER, {"toon": 0, "bol": true})
	t.ov(40, 48, 36, 8, Palet.WATER, {"toon": 1})
	t.ov(40, 49, 26, 5, Palet.WATER, {"toon": 0, "glad": true})
	return _voet(t, 40, 48)

# ------------------------------------------------------------------ wat er voor de deurtjes staat

static func _erbij(uit: Dictionary) -> void:
	var t := Penseel.new(16, 20)                                          # laarsjes
	for x: int in [4, 9]:
		t.bk(x, 8, x + 3.4, 17, Palet.GEEL, {"toon": 2})
		t.bk(x, 14, x + 5, 17, Palet.GEEL, {"toon": 2, "lijn": false, "rond": 1})
	uit["erbij/0"] = _voet(t, 8, 17)
	t = Penseel.new(16, 20)                                               # een pot met een bloem
	t.st([[8, 13], [8, 6]], 1.4, Palet.LOOF, {"toon": 3})
	for a in 5: t.ov(8 + 2.6 * cos(a * TAU / 5), 5 + 2.6 * sin(a * TAU / 5), 2, 2, Palet.ROZE, {"toon": 1, "lijn": false})
	t.ov(8, 5, 1.5, 1.5, Palet.GEEL, {"toon": 2, "lijn": false})
	t.vh([[4, 12], [12, 12], [10.6, 17.5], [5.4, 17.5]], Palet.DAKPAN, {"toon": 2})
	uit["erbij/1"] = _voet(t, 8, 17)
	t = Penseel.new(20, 24)                                               # een paraplu tegen de muur
	t.st([[10, 21], [10, 4]], 1.4, Palet.HOUT, {"toon": 4})
	t.vh([[6.4, 6], [13.6, 6], [10, 19]], Palet.BLAUW, {"toon": 2})
	uit["erbij/2"] = _voet(t, 10, 21)
	t = Penseel.new(20, 16)                                               # een slakje, op weg naar huis
	t.st([[2, 12], [15, 12]], 3.0, Palet.ZAND, {"toon": 3})
	t.st([[14, 11], [16, 6]], 1.6, Palet.ZAND, {"toon": 3})
	t.ov(8, 8, 5, 5, Palet.LILA, {"toon": 2, "bol": true})
	t.ov(8.5, 8, 2, 2, Palet.LILA, {"toon": 4, "lijn": false, "glad": true})
	uit["erbij/3"] = _voet(t, 9, 13)

# ------------------------------------------------------------------ wie er opendoet

static var _vellen := {}
## Een dier zoals het in het spel gebakken is, eventueel in een andere kleur. Voetpunt van het dier op (0, 0).
static func _dier(wie: String, houding: String, tint := Color.WHITE) -> Array:
	var map := ProjectSettings.globalize_path("res://") + "../../spel/beeld/dieren/" + wie
	if not _vellen.has(wie): _vellen[wie] = [Image.load_from_file(map + ".png"), JSON.parse_string(FileAccess.get_file_as_string(map + ".json"))["platen"]]
	var q: Dictionary = _vellen[wie][1]["%s/%s/0" % [wie, houding]]
	var img: Image = (_vellen[wie][0] as Image).get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
	img.convert(Image.FORMAT_RGBA8)
	if tint != Color.WHITE:
		for y in img.get_height():
			for x in img.get_width():
				var k := img.get_pixel(x, y)
				if k.a > 0.0 and k.s < 0.22 and k.v > 0.45: img.set_pixel(x, y, Color(k.r * tint.r, k.g * tint.g, k.b * tint.b, k.a))
	return [img, int(q["dx"]), int(q["dy"])]

static func _zet(t: Penseel, d: Array, x: int, y: int) -> void: t.plak(d[0], x + int(d[1]), y + int(d[2]))

const BRUIN := Color("#E8BE96")
const ZANDKL := Color("#F6DDB2")
const GRIJS := Color("#C9C4DC")

static func _buren(uit: Dictionary) -> void:
	for i in 2:                                                            # twee beeldjes: hij beweegt een beetje
		var t := Penseel.new(110, 90)
		_zet(t, _dier("konijn", ["juichA", "juichB"][i], BRUIN), 55, 76)
		uit["buur/blij%d" % i] = _voet(t, 55, 80, false)

		t = Penseel.new(110, 90)                                           # een heel gezin
		_zet(t, _dier("konijn", ["blijA", "blijB"][i], GRIJS), 44, 70)
		_zet(t, _dier("konijn", ["blijB", "blijA"][i], ZANDKL), 68, 72)
		_zet(t, _dier("muis", ["juichA", "juichB"][i]), 56, 80)
		uit["buur/gezin%d" % i] = _voet(t, 55, 80, false)

		t = Penseel.new(110, 90)
		_zet(t, _dier("schildpad", ["blijA", "blijB"][i]), 55, 76)
		t.vh([[64, 53], [78, 53], [71, 40]], Palet.GEEL, {"toon": 2})          # een feestmuts, voor als er post komt
		t.ov(71, 40, 2.4, 2.4, Palet.ROZE, {"toon": 1})
		uit["buur/schild%d" % i] = _voet(t, 55, 80, false)

		t = Penseel.new(110, 90)                                           # een poes in ochtendjas die haar tanden poetst
		_zet(t, _dier("poes", "wijs"), 52, 77)
		t.vh([[40, 58], [56, 56], [60, 70], [57, 77], [40, 77], [36, 70]], Palet.ROZE, {"toon": 2})
		t.st([[48, 57], [50, 76]], 1.4, Palet.ROZE, {"toon": 0, "lijn": false})
		t.bk(38, 66, 59, 68.4, Palet.LILA, {"toon": 2})
		t.st([[67 + i, 60], [84 + i, 55]], 2.6, Palet.MINT, {"toon": 2})
		t.bk(82 + i, 49, 87 + i, 55, Palet.WITHOUT, {"toon": 0})
		for q: Array in [[66, 61, 2.6], [69, 63, 2.0], [63, 62, 1.6]]: t.ov(q[0] + i, q[1], q[2], q[2], Palet.WITHOUT, {"toon": 0, "lijn": false})
		uit["buur/borstel%d" % i] = _voet(t, 55, 80, false)

		t = Penseel.new(110, 96)                                           # in bad, met een eend op zijn kop
		_zet(t, _dier("konijn", "zit"), 54, 72)
		t.gum(54, 96, 14)
		t.ov(64, 23 + i, 6, 4.4, Palet.GEEL, {"toon": 2, "bol": true})
		t.ov(69, 18 + i, 3.6, 3.4, Palet.GEEL, {"toon": 1, "bol": true})
		t.bk(72, 18 + i, 75.5, 20 + i, Palet.HERFST, {"toon": 2})
		t.stip([[69, 17 + i]], INKT)
		t.bk(27, 60, 83, 81, Palet.WITHOUT, {"toon": 1, "rond": 9})
		t.bk(24, 58, 86, 63, Palet.WITHOUT, {"toon": 0, "rond": 2})
		for q: Array in [[32, 57, 6], [42, 55, 5], [72, 55, 6], [80, 57, 5], [62, 58, 4], [52, 58, 4]]: t.ov(q[0], q[1] - (i if int(q[0]) % 4 else 0), q[2], q[2] * 0.8, Palet.WATER, {"toon": 0, "bol": true})
		for x: int in [33, 76]: t.ov(x, 82, 3.4, 2.6, Palet.GEEL, {"toon": 3})
		uit["buur/bad%d" % i] = _voet(t, 55, 84, false)

		t = Penseel.new(110, 90)                                           # hij slaapt, en houdt toch de deur open
		_zet(t, _dier("egel", "slaapt"), 54, 76)
		t.vh([[56, 61 + i], [71, 61 + i], [66, 48 + i], [52, 47 + i], [45, 55 + i], [54, 53 + i]], Palet.BLAUW, {"toon": 2})
		t.ov(45, 56 + i, 3, 3, Palet.WITHOUT, {"toon": 0})
		t.bk(55, 59 + i, 72, 63 + i, Palet.WITHOUT, {"toon": 1, "rond": 1})
		uit["buur/slaap%d" % i] = _voet(t, 55, 80, false)

		t = Penseel.new(110, 90)                                           # een feestje dat stilvalt
		for q: Array in [["konijn", 53, 70], ["vogel", 34, 79], ["muis", 76, 80]]:
			_zet(t, _dier(q[0], "schrik", ZANDKL if q[0] == "konijn" else Color.WHITE), q[1], q[2])
		t.vh([[72, 47], [84, 47], [79, 34]], KLEUREN[0], {"toon": 1})
		t.ov(79, 34, 2.2, 2.2, Palet.WITHOUT, {"toon": 0})
		for q: Array in [[27, 22, 0], [84, 25, 1], [62, 14, 2], [36, 12, 3], [76, 12, 4], [90, 40, 0], [20, 40, 1]]: t.bk(q[0], q[1] + i * 2, q[0] + 2.6, q[1] + 2.6 + i * 2, KLEUREN[q[2]], {"toon": 1, "glad": true})
		uit["buur/feest%d" % i] = _voet(t, 55, 80, false)

	for i in 2:                                                            # de bezemkast: eerst netjes, dan niet meer
		var t := Penseel.new(130, 96)
		var staan: Array = [[[42, 78], [44, 30]], [[54, 79], [55, 26]], [[66, 78], [65, 31]]] if i == 0 else [[[44, 78], [20, 38]], [[56, 80], [50, 32]], [[68, 79], [98, 44]]]
		for j in 3:
			var a := Vector2(staan[j][0][0], staan[j][0][1])
			var b := Vector2(staan[j][1][0], staan[j][1][1])
			var r := (a - b).normalized()
			t.st([[b.x, b.y], [a.x, a.y]], 2.8, Palet.HOUT, {"toon": 2})
			var kop := a - r * 12.0
			var dw := r.orthogonal()
			t.vh([[kop.x - dw.x * 3, kop.y - dw.y * 3], [kop.x + dw.x * 3, kop.y + dw.y * 3], [a.x + dw.x * 8, a.y + dw.y * 8], [a.x - dw.x * 8, a.y - dw.y * 8]], [Palet.GEEL, Palet.ZAND, Palet.GEEL][j], {"toon": 3})
			t.st([[kop.x - dw.x * 3.4, kop.y - dw.y * 3.4], [kop.x + dw.x * 3.4, kop.y + dw.y * 3.4]], 2.2, KLEUREN[[0, 3, 1][j]], {"toon": 2})
		var e := Vector2(74, 72) if i == 0 else Vector2(82, 74)
		t.vh([[e.x - 7, e.y - 6], [e.x + 7, e.y - 6], [e.x + 5, e.y + 8], [e.x - 5, e.y + 8]], Palet.MINT, {"toon": 2})
		t.ov(e.x, e.y - 6, 7, 2, Palet.MINT, {"toon": 4})
		uit["buur/bezem%d" % i] = _voet(t, 55, 80)
