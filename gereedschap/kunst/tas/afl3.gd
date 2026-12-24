# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein beeld van aflevering 3 in de atlas `gemeen`.
##   de tasplaatjes van doek, borden, schoormuts, brood_warm, slee en steen_binnen (32 x 32; tas/tas.gd roept ze aan)
##   staart/vlok        de vlok van papier aan de vliegerstaart, 21 x 18, op hetzelfde punt als strik/0..5
##   vlokje#0..2        wat er uit de tas dwarrelt als het rijm verkeerd staat, 9 x 9
const Penseel := preload("res://tas/penseel.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT := [Color("#FFFFFF"), Color("#FBF7F2"), Color("#ECE5EA"), Color("#CFC6D4"), Color("#ABA2AC")]
const BREI := [Color("#F4A392"), Color("#E98474"), Color("#DB6A62"), Color("#BE5555"), Color("#964650")]
## Wat Dot breide: paars met lila; de muts is een bontmuts met oorflappen. Nooit rood met wit, geen punt met een bol: dat is een kerstmuts.
const BONT := [Bontmuts.BONT[0], Bontmuts.BONT[0], Bontmuts.BONT[1], Bontmuts.BONT[2], Bontmuts.BONT[3]]
const PAARS := [Palet.LILA[3], Palet.LILA[3], Palet.LILA[4], Palet.LILA[5], Color("#54487A")]
const LILA := [Palet.LILA[1], Palet.LILA[1], Palet.LILA[2], Palet.LILA[3], Palet.LILA[4]]
const TOUW: Array = Palet.ZAND

static func alle() -> Dictionary:
	var uit := {}
	uit["staart/vlok"] = Art.Plaat.new(vlok(), -10, -8)
	for k in 3: uit["vlokje#%d" % k] = Art.Plaat.new(vlokje(k), -4, -4)
	return uit

## Een theedoek met rode ruiten, in vieren gevouwen, met een punt om.
static func doek(t: Penseel) -> void:
	t.vh([[3, 12], [26, 7.6], [30, 24], [7, 28.6]], WIT, {"toon": 3})
	t.vh([[2, 9.4], [25, 5], [29.4, 21.4], [6, 26]], WIT, {"toon": 0})
	var dwars := func(a: Array, b: Array, dik: float, toon: int) -> void: t.st([a, b], dik, [BREI[toon]], {"op": true, "lijn": false, "glad": true})
	for u in [0.25, 0.70]:
		dwars.call([lerpf(2, 25, u), lerpf(9.4, 5, u)], [lerpf(6, 29.4, u), lerpf(26, 21.4, u)], 4.2, 1)
	for u in [0.27, 0.74]:
		dwars.call([lerpf(2, 6, u), lerpf(9.4, 26, u)], [lerpf(25, 29.4, u), lerpf(5, 21.4, u)], 4.2, 1)
	t.verf(Rect2i(0, 0, 32, 32), func(x: int, y: int, k: Color):
		if k != BREI[1]: return k
		var q := Vector2(x + 0.5 - 2, y + 0.5 - 9.4)
		var a := q.dot(Vector2(23, -4.4)) / Vector2(23, -4.4).length_squared()
		var b := q.dot(Vector2(4, 16.6)) / Vector2(4, 16.6).length_squared()
		var da: float = [0.25, 0.70].map(func(u): return absf(a - u)).min()
		var db: float = [0.27, 0.74].map(func(u): return absf(b - u)).min()
		return BREI[3] if da < 0.095 and db < 0.125 else k)
	# de vouw: een punt is omgeslagen
	t.vh([[29.4, 21.4], [20.4, 23.2], [27.4, 13.8]], WIT, {"toon": 2})
	t.st([[21.8, 22.2], [27.0, 15.4]], 1.2, [BREI[1]], {"op": true, "lijn": false, "glad": true})

## Een stapel borden met een blauw randje, een touw er kruiselings om.
static func borden(t: Penseel) -> void:
	for i in 5:
		var y := 25.4 - i * 3.4
		var x: float = 16.0 + [0.6, -0.4, 0.8, -0.6, 0.0][i]
		t.ov(x, y + 1.4, 13.6, 4.4, WIT, {"toon": 3, "lijn": false})
		t.ov(x, y + 0.4, 14.2, 4.4, [Palet.BLAUW[2]], {"lijn": false})
		t.ov(x, y - 0.7, 13.6, 4.2, WIT, {"toon": 0, "lijn": false, "glad": true})
	t.ring(16, 11.4, 13.0, 3.4, 1.2, [Palet.BLAUW[2]], {"lijn": false, "glad": true})
	t.ov(16, 11.8, 7.4, 1.9, WIT, {"toon": 2, "lijn": false, "glad": true})
	t.ov(16, 12.2, 6.4, 1.4, WIT, {"toon": 1, "lijn": false, "glad": true})
	t.slinger([[10.0, 29.4], [9.4, 22], [9.6, 15.4], [13.0, 11.6], [16, 9.6]], 1.8, TOUW, {"toon": 3})
	t.slinger([[22.4, 29.2], [22.8, 22], [22.4, 15.2], [19.4, 11.6], [16, 9.6]], 1.8, TOUW, {"toon": 3})
	for s: float in [-1.0, 1.0]:
		t.ring(16 + s * 3.4, 6.6, 3.4, 2.4, 1.5, TOUW, {"toon": 3, "hoek": s * -24})
		t.st([[16 + s * 0.6, 9.6], [16 + s * 3.6, 12.2]], 1.5, TOUW, {"toon": 3})
	t.ov(16, 8.8, 1.8, 1.6, TOUW, {"toon": 2})

static func _strepen(t: Penseel, van: Rect2i, f: Callable) -> void:
	t.verf(van, func(x: int, y: int, k: Color):
		if not k in LILA: return k
		var i := LILA.find(k)
		var h: float = f.call(x, y)
		var kl: Color = PAARS[clampi(i + 1, 0, 4)] if fposmod(h, 6.4) < 3.4 else k
		return kl.lerp(PAARS[4], 0.10) if (x + int(h)) % 3 == 0 else kl)

## De bontmuts van de schoorsteen: paars met een lila baan, een klep van bont en twee oorflappen met een kwastje.
static func schoormuts(t: Penseel) -> void:
	Bontmuts.prent(t, 16, 19, 11.4, PAARS, {"lang": 0.72})
	t.verf(Rect2i(4, 9, 24, 4), func(x: int, y: int, k: Color): return LILA[1 if x < 20 else 2] if k in PAARS and absi(y - 10 - absi(x - 16) / 6) < 2 else k)

## Het hete brood steekt uit de muts, met drie krullen damp.
static func brood_warm(t: Penseel) -> void:
	for q in [[9.4, 6.0, 0.0], [16.0, 4.4, 1.0], [22.6, 6.0, 0.0]]:
		var g := 1.5 if q[2] == 0.0 else -1.5
		t.slinger([[q[0], q[1] + 4.2], [q[0] + g, q[1] + 2.0], [q[0] - g, q[1] - 1.0], [q[0] + g * 0.4, q[1] - 3.6]], 1.6, [WIT[0]], {"lijn": false})
	t.ov(16, 16.4, 12.4, 6.6, Palet.HOUT, {"toon": 2, "bol": true})
	for x in [8.4, 14.0, 19.6]: t.st([[x, 16.4], [x + 3.4, 11.6]], 2.4, Palet.PLEISTER, {"toon": 1, "op": true})
	for s: float in [-1.0, 1.0]:                                                  # de oorflappen hangen aan de rand
		t.st([[16 + s * 13.4, 28], [16 + s * 13.4, 30]], 2.0, [PAARS[2]])
		t.ov(16 + s * 13.2, 24.4, 2.7, 4.6, BONT, {"toon": 2})
	t.vh([[4.4, 20], [27.6, 20], [25, 28], [20, 30.6], [12, 30.6], [7, 28]], LILA, {"toon": 1})
	_strepen(t, Rect2i(0, 21, 32, 11), func(x: int, y: int) -> float: return y - pow((x - 16) / 8.0, 2) * 0.8 - 1.0)
	t.vh([[1.8, 17.0], [8, 18.8], [16, 19.4], [24, 18.8], [30.2, 17.0], [30.0, 22.6], [24, 24.2], [16, 24.8], [8, 24.2], [2.0, 22.6]], BONT, {"toon": 1})
	for i in 9: t.st([[4.6 + i * 2.9, 19.4 + (0.6 if i in [2, 3, 4, 5, 6] else 0.0)], [4.6 + i * 2.9, 21.4]], 1.0, [Bontmuts.BONT[2]], {"op": true, "lijn": false, "glad": true})

## De kleine slee, van opzij: mintgroen hout, een paars kussen met lila banen, zilveren ijzers met een krul.
static func slee(t: Penseel) -> void:
	var z: Array = Palet.STEEN
	t.slinger([[25.0, 14.6], [28.4, 11.6], [30.4, 7.4], [28.6, 3.4]], 1.3, TOUW, {"toon": 3})
	t.ov(28.2, 3.0, 1.8, 1.6, TOUW, {"toon": 2})
	t.slinger([[1.8, 28.4], [12, 28.8], [21.6, 28.2], [27.6, 25.8], [30.0, 21.0], [27.8, 16.4], [23.6, 16.0]], 2.4, z, {"toon": 2})
	for x in [5.6, 18.4]: t.bk(x, 18, x + 3.0, 27.8, Palet.HOUT, {"toon": 3})
	t.bk(1.4, 15.8, 26.4, 20.0, Palet.MINT, {"rond": 1, "toon": 2})
	t.bk(2.6, 9.6, 22.0, 16.0, LILA, {"rond": 2, "toon": 1})
	t.verf(Rect2i(0, 6, 24, 11), func(x: int, _y: int, k: Color): return PAARS[clampi(LILA.find(k) + 1, 0, 4)] if k in LILA and posmod(x - 1, 7) < 4 else k)

static func steen_binnen(t: Penseel) -> void:
	load("res://tas/tas.gd").woordsteen(t, "binnen", 0)
	# een randje rijp
	t.verf(Rect2i(0, 0, 32, 32), func(x: int, y: int, k: Color):
		var af := pow(absf(x + 0.5 - 16.4) / 13.4, 2.6) + pow(absf(y + 0.5 - 14.4) / 10.6, 2.6)
		if af < 0.62 or y > 22 or (y > 9 and y < 20 and af < 0.98): return k
		var g := Ruis.punt(x, y, 4)
		return Color("#FFFFFF") if g > 0.62 - (af - 0.62) * 0.6 else (Palet.SNEEUW[2] if g > 0.40 else k))

## Een vlok uit gevouwen papier geknipt: zes punten met gaatjes.
static func vlok() -> Image:
	var t := Penseel.new(21, 18)
	var b: Color = Palet.SNEEUW[4]
	for i in 6:
		var a := deg_to_rad(i * 60.0 + 30.0)
		var u := Vector2(cos(a), sin(a))
		var m := Vector2(10.5, 9.0)
		var e := m + u * 8.4
		t.st([[m.x, m.y], [e.x, e.y]], 2.6, [Palet.SNEEUW[0]], {"lijn": false})
		for s: float in [-1.0, 1.0]:
			var w := u.rotated(s * 0.95)
			var q := m + u * 4.8
			t.st([[q.x, q.y], [q.x + w.x * 3.0, q.y + w.y * 3.0]], 1.8, [Palet.SNEEUW[1]], {"lijn": false})
	t.ov(10.5, 9.0, 3.0, 3.0, [Palet.SNEEUW[0]], {"lijn": false})
	t.stip([[10, 8], [10, 9]], b)
	return t.klaar()

static func vlokje(k: int) -> Image:
	var t := Penseel.new(9, 9)
	t.zet(1, 1, [["...w...", ".w.w.w.", "..www..", "wwwCwww", "..www..", ".w.w.w.", "...w..."], [".......", "..w.w..", ".w.w.w.", "..wCw..", ".w.w.w.", "..w.w..", "......."], [".......", ".......", "...w...", "..wCw..", "...w...", ".......", "......."]][k], {"w": Color.WHITE, "C": Palet.SNEEUW[3]})
	var img := t.klaar(false)
	var was: Image = img.duplicate()                    # een lichtblauw randje, dan zie je hem ook op papier
	for y in 9:
		for x in 9:
			if was.get_pixel(x, y).a > 0.0: continue
			for o: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < 9 and q.y < 9 and was.get_pixelv(q).a > 0.0: img.set_pixel(x, y, Palet.SNEEUW[5])
	return img
