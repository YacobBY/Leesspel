# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Boven het dal: vijf vliegers, de stok, het bed, de wolk van Soes, de staart met jouw vier borden, en het speelgoed op de deken onder je.
## Alles is getekend in beeldpixels; `_plaat` maakt er een plaat van met het voetpunt op O. Het bed en het krasje zijn die van de wagon en de gang.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Dal := preload("res://plekken/vliegers/dal.gd")
const Wagon := preload("res://plekken/wagon/modellen.gd")
const Gang := preload("res://plekken/kristalgang/modellen.gd")

const O := Vector2i(135, 150)
const BED := Vector2(130, 170)                         ## het voetpunt van het bed
const STOK := [Vector2(106, 86), Vector2(158, 106)]     ## de dwarsstok waar de lijnen en de touwen aan zitten
const WOLK := Vector2(42, 158)                         ## hier ligt Soes
const PUF := Vector2(208, 172)                         ## het wolkje onder Tjilp
const PUT := Vector2(147, 246)                         ## hier zit de vliegerlijn vast
const LIFT := Vector2(203, 97)                         ## hier zit de lifter op de lijn van de ster
const BORDEN := [Vector2(83, 194), Vector2(85, 213), Vector2(82, 232), Vector2(84, 251)]

const WIT := Palet.WITHOUT
const H := Palet.HOUT
const INKT := Color("#56455A")
const LIJN := Color("#8B7391")
const LEVEND := ["*"]

static func tabel() -> Dictionary:
	return {"leeg": leeg, "bed": bed, "krasje": krasje, "touwen": touwen, "touw_voor": touw_voor, "vliegers": vliegers, "staart": staart, "bord": bord, "wolk": wolk, "wolk_voor": wolk_voor, "puf": puf, "lifter": lifter,
		"lijn": lijn, "omlaag": omlaag, "spoor": spoor, "vlakjes": vlakjes, "flapje": flapje, "wieken": wieken, "glinster": glinster, "zeilboot": zeilboot, "drijfwolk": drijfwolk, "wolk_onder": wolk_onder, "mouw": mouw,
		"markt": markt, "hoopje": hoopje, "viersprong": viersprong, "stapstenen": stapstenen, "perron": perron, "tunnel": tunnel, "molen": molen, "wagon": wagon, "boompje": boompje, "toren": toren, "bosje": bosje}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een vel over [x0, y0, x1, y1] van het beeld; daarna teken je gewoon in beeldpixels.
static func _vel(x0: int, y0: int, x1: int, y1: int) -> Penseel:
	var t := Penseel.new(x1 - x0, y1 - y0)
	t.schuif = -Vector2(x0, y0)
	return t
static func _plaat(t: Penseel, omlijn := true, van := Vector2(O)) -> Art.Plaat:
	var x0 := int(-t.schuif.x)
	var y0 := int(-t.schuif.y)
	return _snij(t.klaar(omlijn), x0 - int(van.x), y0 - int(van.y))
static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return leeg()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)
static func _bol(v: Vector2) -> Array: return [v.x, v.y]
## Een dun draadje, met een beetje doorhang.
static func _draad(t: Penseel, a: Vector2, b: Vector2, hangt: float, k := LIJN, k2 = null) -> void:
	var n := int(maxf(absf(a.x - b.x), absf(a.y - b.y))) + 1
	for i in n + 1:
		var s := float(i) / n
		var q := a.lerp(b, s) + Vector2(0, sin(s * PI) * hangt)
		t.stip([[roundi(q.x), roundi(q.y)]], k if k2 == null or i % 4 < 2 else k2)

# ------------------------------------------------------------------ het bed

static func bed(p := {}) -> Array: return Wagon.bed(p)
const KRASJE2 := ["a.a.......", "a.a.aa.aa.", "....aaaaa.", ".aa.aaaaa.", "aaa..aaa..", "aaa...a..."]
## 0 = het krasje van toen (een poot en een hart); twee = er staat er een naast, van vannacht.
static func krasje(p := {}) -> Art.Plaat:
	var een: Art.Plaat = Gang.krasje()
	if not p.get("twee", false): return een
	var pl := Art.Plaat.new(Image.create_empty(70, 44, false, Image.FORMAT_RGBA8), -36, -32)
	pl.img.blit_rect(een.img, Rect2i(Vector2i.ZERO, een.img.get_size()), Vector2i(een.dx + 36, een.dy + 32))
	Gang._op_kant(pl, KRASJE2, -31, -17, "z", {"a": Color("#6A3B3E")})
	return pl

## De twee achterste touwen en de stok; `touw_voor` zijn de twee voorste.
static func _hoek(x: float, y: float, z: float) -> Vector2: return BED + Vector2((x - z) * 2.0, x + z - 2.0 * y)
static func touwen(_p := {}) -> Art.Plaat:
	var t := _vel(80, 70, 190, 190)
	_touw(t, STOK[0] + Vector2(3, 3), _hoek(-11, 8, -4))
	_touw(t, STOK[0] + Vector2(3, 3), _hoek(-11, 7, 5))
	_touw(t, STOK[1] + Vector2(-3, 2), _hoek(11, 6, -4))
	_touw(t, STOK[1] + Vector2(-3, 2), _hoek(11, 6, 6))
	t.st([_bol(STOK[0]), _bol(STOK[1])], 4.6, H, {"toon": 2})
	for q: Vector2 in STOK: t.ov(q.x, q.y, 3.6, 3.6, Palet.ROOD, {"bol": true})
	for s in [0.12, 0.31, 0.5, 0.69, 0.88]:
		var q: Vector2 = (STOK[0] as Vector2).lerp(STOK[1], s)
		t.st([[q.x, q.y - 2.4], [q.x, q.y + 2.4]], 2.0, WIT, {"lijn": false})
	return _plaat(t)
static func _touw(t: Penseel, a: Vector2, b: Vector2) -> void:
	_draad(t, a, b, 0.0, Color("#F3E3C4"), Color("#CDB08A"))
static func touw_voor(_p := {}) -> Art.Plaat: return leeg()

## Een losse mouw van de deken wappert langs het bed.
static func mouw(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(120, 146, 192, 190)
	var a := Vector2(160, 157)
	var wip: float = [0.0, 2.0, 0.0, -2.0][k]
	var p_: Array = [_bol(a), [a.x + 8, a.y - 2 - wip * 0.4], [a.x + 15, a.y + wip], [a.x + 22, a.y - 1 - wip]]
	t.slinger(p_, 5.6, Palet.MINT, {"toon": 2})
	t.slinger(p_.slice(1), 5.6, Palet.GEEL, {"toon": 2, "lijn": false})
	t.slinger(p_.slice(2), 5.6, Palet.ROOD, {"toon": 2, "lijn": false})
	return _plaat(t)

# ------------------------------------------------------------------ de vijf vliegers

const VLIEGER := {"ruit": Vector2(92, 47), "vis": Vector2(36, 76), "vogel": Vector2(143, 34), "doos": Vector2(178, 66), "ster": Vector2(242, 72)}
## 0 tot 5: ze wiegen, elk op zijn eigen tijd. `bel`: 1 de vis tuit zijn lippen, 2 tot 5 er zweeft een bel omhoog.
static func vliegers(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var bel: int = p.get("bel", 0)
	var hoog: float = p.get("hoog", 1.0)
	var t := _vel(0, 0, 270, 112)
	var w := func(i: int) -> Vector2: return Vector2(roundf(cos((k + i * 1.7) * TAU / 6.0) * 1.2), roundf(sin((k + i * 2.3) * TAU / 6.0) * 1.7 * hoog))
	var ru: Vector2 = VLIEGER.ruit + w.call(0)
	var vi: Vector2 = VLIEGER.vis + w.call(1)
	var vo: Vector2 = VLIEGER.vogel + w.call(2)
	var d: Vector2 = VLIEGER.doos + w.call(3)
	var st: Vector2 = VLIEGER.ster + w.call(4)
	var op := func(s: float) -> Vector2: return (STOK[0] as Vector2).lerp(STOK[1], s) - Vector2(0, 2)
	var dun := _vel(0, 0, 270, 112)                          # de lijnen zelf zijn een pixel dik, zonder rand
	_draad(dun, vi + Vector2(4, 7), op.call(0.12), 4.0)
	_draad(dun, ru + Vector2(0, 2), op.call(0.31), -1.0)
	_draad(dun, vo + Vector2(0, 4), op.call(0.5), 0.0)
	_draad(dun, d + Vector2(-2, 12), op.call(0.69), 1.0)
	_draad(dun, st + Vector2(-3, 5), LIFT + Vector2(0, 1), 1.0)
	_draad(dun, LIFT + Vector2(0, 1), op.call(0.88), 2.0)
	_ruit(t, ru)
	_vis(t, vi, bel, k)
	_vogel(t, vo, k)
	_doos(t, d)
	_ster(t, st)
	var img := dun.klaar(false)
	var boven := t.klaar()
	img.blend_rect(boven, Rect2i(Vector2i.ZERO, boven.get_size()), Vector2i.ZERO)
	return _snij(img, -O.x, -O.y)

static func _ruit(t: Penseel, m: Vector2) -> void:
	var b := m + Vector2(3, -23)
	var r := m + Vector2(17, -5)
	var l := m + Vector2(-16, -9)
	var o := m + Vector2(-3, 22)
	var h := m + Vector2(0, -7)
	t.vh([_bol(b), _bol(r), _bol(o), _bol(l)], Palet.ROOD, {"toon": 2})
	t.vh([_bol(b), _bol(r), _bol(h)], Palet.GEEL, {"toon": 1, "lijn": false, "glad": true})
	t.vh([_bol(h), _bol(r), _bol(o)], Palet.ROOD, {"toon": 2, "lijn": false, "glad": true})
	t.vh([_bol(b), _bol(h), _bol(l)], Palet.ROOD, {"toon": 1, "lijn": false, "glad": true})
	t.vh([_bol(l), _bol(h), _bol(o)], Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	_draad(t, b, o, 0.0, H[4])
	_draad(t, l, r, -1.0, H[4])

static func _vis(t: Penseel, m: Vector2, bel: int, k: int) -> void:
	var sl: float = [0, 1, 2, 1, 0, -1][k % 6]
	t.vh([[m.x + 13, m.y], [m.x + 25, m.y - 9 + sl], [m.x + 22, m.y + sl * 0.5], [m.x + 25, m.y + 9 + sl]], Palet.HERFST, {"toon": 2})
	t.vh([[m.x - 4, m.y - 8], [m.x + 5, m.y - 15], [m.x + 9, m.y - 6]], Palet.HERFST, {"toon": 2})
	t.ov(m.x, m.y, 17, 10, Palet.BLAUW, {"bol": true, "toon": 2})
	t.ov(m.x - 11, m.y, 7, 8.6, Palet.BLAUW, {"toon": 0, "op": true, "glad": true})
	for q in [[-1, -4], [5, -4], [2, 0], [8, 0], [-1, 4], [5, 4]]: t.zet(int(m.x + q[0]), int(m.y + q[1]), ["b.", ".b", "b."], {"b": Palet.BLAUW[4]})
	t.ov(m.x + 1, m.y + 3, 4.4, 2.4, Palet.HERFST, {"toon": 1})
	t.ov(m.x - 9.5, m.y - 2.5, 3.2, 3.2, WIT, {"toon": 0, "glad": true})
	t.zet(int(m.x) - 11, int(m.y) - 3, ["kk", "kk"], {"k": INKT})
	if bel == 0: t.zet(int(m.x) - 17, int(m.y) + 3, ["..k", "kk."], {"k": INKT})
	else: t.ov(m.x - 16.5, m.y + 3, 2.4, 2.6, Palet.ROZE, {"toon": 3, "glad": true})
	if bel >= 2:
		var q: Vector2 = [Vector2(-22, 2), Vector2(-24, -6), Vector2(-22, -18), Vector2(-20, -31)][bel - 2]
		var r: float = [3.4, 5.4, 6.4, 7.0][bel - 2]
		t.ov(m.x + q.x, m.y + q.y, r, r, Palet.WATER, {"toon": 1})
		t.ov(m.x + q.x, m.y + q.y, r - 1.4, r - 1.4, Palet.WATER, {"toon": 0, "glad": true, "lijn": false})
		t.zet(int(m.x + q.x + r * 0.2), int(m.y + q.y - r * 0.6), ["ww", ".w"], {"w": Color.WHITE})

static func _vogel(t: Penseel, m: Vector2, k: int) -> void:
	var f: float = [0, -1, -2, -1, 0, 1][k % 6]
	t.vh([[m.x - 3, m.y + 6], [m.x - 8, m.y + 14], [m.x, m.y + 11], [m.x + 8, m.y + 14], [m.x + 3, m.y + 6]], Palet.LILA, {"toon": 3})
	for s in [-1, 1]:
		t.vh([[m.x, m.y - 5], [m.x + s * 11, m.y - 9 + f], [m.x + s * 24, m.y - 3 + f * 1.6], [m.x + s * 17, m.y + 1 + f], [m.x + s * 9, m.y + 4], [m.x, m.y + 6]], Palet.LILA, {"toon": 2})
		t.vh([[m.x + s * 12, m.y - 8 + f], [m.x + s * 24, m.y - 3 + f * 1.6], [m.x + s * 17, m.y + 1 + f]], Palet.ROZE, {"toon": 2, "glad": true, "lijn": false})
	t.ov(m.x, m.y, 5.2, 9.4, Palet.LILA, {"toon": 1})
	t.ov(m.x, m.y - 9, 5.0, 4.6, Palet.LILA, {"toon": 1})
	t.vh([[m.x - 2, m.y - 9], [m.x + 2.4, m.y - 9], [m.x, m.y - 4.6]], Palet.GEEL, {"toon": 3})
	t.zet(int(m.x) - 3, int(m.y) - 11, ["k....k"], {"k": INKT})

static func _doos(t: Penseel, m: Vector2) -> void:
	# twee banden stof om vier latten: je kijkt erdoorheen
	var g := Vector2(8, -4)
	for y in [-13, 5]:
		t.vh([[m.x - 13 + g.x, m.y + y + g.y], [m.x + 11 + g.x, m.y + y + g.y], [m.x + 11 + g.x, m.y + y + 9 + g.y], [m.x - 13 + g.x, m.y + y + 9 + g.y]], Palet.MINT, {"toon": 4, "glad": true})
	for q in [[-13, 0], [11, 0], [-13 + g.x, g.y], [11 + g.x, g.y]]: t.st([[m.x + q[0], m.y - 14 + q[1]], [m.x + q[0], m.y + 15 + q[1]]], 1.6, H, {"toon": 4, "lijn": false})
	for y in [-13, 5]:
		t.vh([[m.x + 11, m.y + y], [m.x + 11 + g.x, m.y + y + g.y], [m.x + 11 + g.x, m.y + y + 9 + g.y], [m.x + 11, m.y + y + 9]], Palet.MINT, {"toon": 1})
		t.bk(m.x - 13, m.y + y, m.x + 11, m.y + y + 9, Palet.MINT, {"toon": 2})
		for x in [-10, -2, 6]: t.vh([[m.x + x, m.y + y + 4.5], [m.x + x + 2.5, m.y + y + 1.6], [m.x + x + 5, m.y + y + 4.5], [m.x + x + 2.5, m.y + y + 7.4]], WIT, {"toon": 0, "glad": true, "lijn": false})

static func _ster(t: Penseel, m: Vector2) -> void:
	var p: Array = []
	for i in 10:
		var a := -PI / 2 + i * PI / 5.0 + 0.10
		p.append(_bol(m + Vector2.from_angle(a) * (17.5 if i % 2 == 0 else 8.2)))
	t.vh(p, Palet.GEEL, {"toon": 2})
	for i in 5:
		t.vh([_bol(m), p[i * 2], p[(i * 2 + 1) % 10]], Palet.GEEL, {"toon": 1, "glad": true, "lijn": false})
	t.zet(int(m.x) - 4, int(m.y) - 2, ["k.....k", "k.....k", ".......", ".k...k.", "..kkk.."], {"k": INKT})
	t.stip([[m.x - 6, m.y + 1], [m.x - 5, m.y + 1], [m.x + 5, m.y + 1], [m.x + 6, m.y + 1]], Palet.HERFST[2])
	for s in [-1, 1]:
		var a := m + Vector2(s * 9 - 1, 14)
		t.slinger([_bol(a), [a.x + s * 2, a.y + 5], [a.x, a.y + 10]], 1.8, Palet.BLAUW if s < 0 else Palet.ROZE, {"toon": 2})

# ------------------------------------------------------------------ de staart met de borden

const STAART := [Vector2(89, 69), Vector2(84, 88), Vector2(89, 108), Vector2(82, 130), Vector2(86, 152), Vector2(82, 172), Vector2(83, 186)]
static func staart(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(60, 60, 112, 285)
	var pt: Array = []
	for i in STAART.size():
		var q: Vector2 = STAART[i]
		pt.append(q + Vector2(roundf(sin((k / 4.0 + i * 0.21) * TAU) * 2.0 * sin(PI * i / 6.0)), 0))
	var lijn_: Array = []
	for q in pt: lijn_.append(_bol(q))
	t.slinger(lijn_, 1.8, WIT, {"toon": 3})
	for i in range(1, 6):
		var q: Vector2 = pt[i]
		var rij: Array = [Palet.BLAUW, Palet.ROOD, Palet.MINT, Palet.GEEL, Palet.LILA][i - 1]
		t.vh([_bol(q), [q.x - 7, q.y - 4], [q.x - 6, q.y + 4]], rij, {"toon": 2})
		t.vh([_bol(q), [q.x + 7, q.y - 3], [q.x + 6, q.y + 5]], rij, {"toon": 2})
		t.ov(q.x, q.y, 2.0, 2.0, rij, {"toon": 1})
	# de touwtjes tussen de borden, en een kwastje eronder
	for i in 3:
		for s in [-11, 11]: _draad(t, BORDEN[i] + Vector2(s, 7), BORDEN[i + 1] + Vector2(s, -7), 0.0, WIT[2])
	for s in [-11, 11]: _draad(t, pt[6], BORDEN[0] + Vector2(s, -7), 0.0, WIT[2])
	var e: Vector2 = BORDEN[3] + Vector2(0, 8)
	var sw: float = [0, 1, 0, -1][k % 4]
	t.st([_bol(e), [e.x + sw, e.y + 5]], 1.6, WIT, {"toon": 3})
	t.vh([[e.x + sw - 2, e.y + 5], [e.x + sw + 2, e.y + 5], [e.x + sw * 2 + 4, e.y + 14], [e.x + sw * 2 - 4, e.y + 14]], Palet.ROOD, {"toon": 2})
	return _plaat(t)

## Jouw borden, 0 tot 3. Bovenaan een krasje (daar stond de regel van Komma), eronder jouw regel. `heel`: allebei de regels staan er.
static func bord(p := {}) -> Art.Plaat:
	var i: int = p.get("nr", 0)
	var m: Vector2 = BORDEN[i]
	var t := _vel(int(m.x) - 24, int(m.y) - 14, int(m.x) + 24, int(m.y) + 14)
	var hel: float = [-1.0, 1.0, -1.0, 1.0][i]
	t.vh([[m.x - 18, m.y - 8 - hel], [m.x + 18, m.y - 8 + hel], [m.x + 18, m.y + 7 + hel], [m.x - 18, m.y + 7 - hel]], H, {"toon": 2})
	t.verf(Rect2i(0, 0, 48, 28), func(x: int, y: int, c: Color):
		if c == H[2] and Ruis.punt(x / 5, y, 7 + i) < 0.16: return H[3]
		return c)
	for s in [-15, 14]: t.stip([[m.x + s, m.y - 6]], WIT[0])
	if p.get("heel", false): _streepjes(t, int(m.x) - 13, int(m.y) - 4, 22, i + 40)
	else: t.zet(int(m.x) - 10, int(m.y) - 6, [".a.a...aa.aa", "aa.aa.aaaaaa", "......aaaaaa", ".aaa...aaaa.", "aaaaa...aa.."], {"a": H[5]})
	_streepjes(t, int(m.x) - 13, int(m.y) + 2, 20, i)
	var q := Vector2i(int(m.x) + 11, int(m.y) + 0)
	match i:                                               # hetzelfde merkje als op je borden thuis
		0: t.zet(q.x, q.y, [".y.", "ywy", ".y."])
		1: t.zet(q.x, q.y - 1, [".w.", "www", ".w."])
		2: t.zet(q.x, q.y, ["r.r", "rrr", ".r."], {"r": Palet.ROOD[2]})
		3: t.zet(q.x, q.y, [".b.", "bbb", "bbb"], {"b": Palet.BLAUW[3]})
	return _plaat(t)
static func _streepjes(t: Penseel, x: int, y: int, breed: int, z: int) -> void:
	var a := 0
	var n := 0
	while a < breed:
		var w := 3 + Ruis.heel(n, 3, z) % 4
		t.st([[x + a + 0.5, y + 0.5], [x + mini(breed, a + w) - 0.5, y + 0.5]], 1.9, INKT, {"lijn": false, "glad": true})
		a += w + 2
		n += 1

# ------------------------------------------------------------------ wolken

const WOLKJE := [Color("#FFFFFF"), Color("#F7FAFD"), Color("#E6EEF8"), Color("#D0DCF0"), Color("#B9C6E4")]
static func _bollen(t: Penseel, rij: Array, toon := 1) -> void:
	for q in rij: t.ov(q[0], q[1], q[2], q[3] if q.size() > 3 else q[2] * 0.86, WOLKJE, {"bol": true, "toon": toon, "lijn": false})
static func wolk(_p := {}) -> Art.Plaat:
	var t := _vel(0, 118, 90, 192)
	var m := WOLK
	_bollen(t, [[m.x - 27, m.y + 3, 13], [m.x + 26, m.y + 4, 12], [m.x - 14, m.y + 9, 14], [m.x + 12, m.y + 10, 15], [m.x - 1, m.y + 13, 14]])
	t.ov(m.x, m.y + 1, 25, 7.5, WOLKJE, {"toon": 3, "lijn": false, "glad": true})           # het kuiltje
	t.ov(m.x + 1, m.y + 2, 22, 5.5, WOLKJE, {"toon": 2, "lijn": false, "glad": true})
	return _plaat(t)
## De voorste rand: daar zakt Soes een beetje in.
static func wolk_voor(_p := {}) -> Art.Plaat:
	var t := _vel(0, 140, 90, 200)
	var m := WOLK
	_bollen(t, [[m.x - 24, m.y + 11, 10], [m.x + 25, m.y + 11, 10], [m.x - 10, m.y + 15, 11], [m.x + 8, m.y + 15, 12]])
	return _plaat(t)
static func puf(p := {}) -> Art.Plaat:
	var t := _vel(170, 150, 250, 200)
	var m := PUF + Vector2(0, [0, 1, 0, -1][int(p.get("beeld", 0)) % 4])
	_bollen(t, [[m.x - 14, m.y + 5, 8], [m.x + 13, m.y + 5, 9], [m.x - 2, m.y + 5, 11, 8]])
	return _plaat(t)
## Helemaal vooraan, onder in de hoek: je hangt boven deze wolk.
static func wolk_onder(_p := {}) -> Art.Plaat:
	var t := _vel(170, 310, 270, 360)
	_bollen(t, [[222, 358, 12], [240, 350, 15], [262, 342, 18], [250, 362, 16], [206, 364, 10]])
	return _plaat(t)
static func drijfwolk(p := {}) -> Art.Plaat:
	var k: int = p.get("soort", 0)
	var t := _vel(0, 0, 90, 50)
	if k == 0: _bollen(t, [[20, 26, 9], [34, 21, 12], [48, 25, 10], [60, 29, 6]])
	else: _bollen(t, [[20, 26, 6], [30, 23, 8], [40, 27, 5]])
	var img := t.klaar()
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x, y, Color(c, 0.86))
	return _snij(img, -35, -25)

# ------------------------------------------------------------------ de lifter

const VEREN := [Color("#D9C6B4"), Color("#C2A892"), Color("#A98C78"), Color("#8E7266"), Color("#735A54")]
## Een klein vogeltje dat meelift. 0 zit, 1 knippert, 2 kijkt omlaag, 3 zwaait, 4 springt, 5 vliegt, 6 zit hijgend.
static func lifter(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(40, 40)
	t.schuif = Vector2(20, 30)
	var y := 0 if k != 6 else 1
	if k in [4, 5]:
		for s in [-1, 1]: t.vh([[s * 3, -9], [s * 15, -16 if k == 4 else -4], [s * 10, -6 if k == 4 else 0], [s * 3, -4]], VEREN, {"toon": 3})
	else: t.vh([[6, -5 + y], [14, -9 + y], [13, -4 + y], [6, -2 + y]], VEREN, {"toon": 3})
	t.ov(0, -7 + y, 8.4, 7.4, VEREN, {"toon": 2, "bol": true})
	t.ov(-2, -4.5 + y, 5.0, 4.4, Palet.ROOD, {"toon": 1, "glad": true})
	if k == 3: t.vh([[4, -9], [13, -19], [11, -9], [6, -5]], VEREN, {"toon": 3})
	elif not k in [4, 5]: t.ov(4.5, -6 + y, 3.8, 3.2, VEREN, {"toon": 3})
	t.vh([[-6.5, -9 + y], [-12, -7 + y], [-6.5, -5.5 + y]], Palet.GEEL, {"toon": 3})
	t.zet(-1, -17 + y, ["r.r", ".r."], {"r": VEREN[4]})
	if k in [1, 6]: t.zet(-5, -9 + y, ["kk"], {"k": INKT})
	elif k == 2: t.zet(-5, -9 + y, ["kk", "kk"], {"k": INKT})
	else: t.zet(-5, -10 + y, ["kk", "kk"], {"k": INKT})
	if not k in [4, 5]: t.stip([[-2, 1], [2, 1], [-2, 0], [2, 0]], Palet.GEEL[4])
	return _snij(t.klaar(), -20, -30)

# ------------------------------------------------------------------ de lijn omlaag

const VAN := Vector2(138, 184)
static func lijn(p := {}) -> Art.Plaat:
	var t := _vel(110, 170, 180, 260)
	_strak(t, float(p.get("tril", 0)))
	return _plaat(t, false)
static func _strak(t: Penseel, tril := 0.0) -> void:
	var n := int(PUT.y - VAN.y)
	for i in n + 1:
		var s := float(i) / n
		var q := VAN.lerp(PUT, s) + Vector2(sin(s * PI) * tril, 0)
		var x := roundi(q.x)
		var y := roundi(q.y)
		t.stip([[x, y]], Palet.ROOD[2] if i % 5 < 3 else Color("#FFF6EA"))
		t.stip([[x + 1, y]], Palet.ROOD[4] if i % 5 < 3 else Color("#D9C3C4"))
## Tjilp pakt de lijn: een houten hengsel glijdt eraan omlaag. 0 bovenaan, 1 het bed zakt een stukje, 2 halverwege, 3 beneden bij de put.
static func omlaag(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(100, 160, 200, 275)
	_strak(t, [2.0, -2.0, 1.0, 0.0][k])
	var q := VAN.lerp(PUT, [0.05, 0.22, 0.55, 0.94][k])
	t.st([[q.x, q.y], [q.x - 7, q.y + 10], [q.x + 7, q.y + 10], [q.x, q.y]], 1.8, WIT, {"toon": 2})
	t.st([[q.x - 9, q.y + 10], [q.x + 9, q.y + 10]], 3.2, H, {"toon": 2})
	t.ov(q.x, q.y, 2.6, 2.6, Palet.STEEN, {"toon": 2})
	return _plaat(t)

# ------------------------------------------------------------------ het dal: het spoor en de zeven bordjes

static func spoor(p := {}) -> Art.Plaat:
	var tot: int = p.get("beeld", 0)
	var t := _vel(0, 200, 270, 345)
	for n in tot + 1:
		var l := Dal.glad(Dal.SPOOR[n], 7.0)
		for i in l.size():
			if i == 0 and n > 0: continue
			_steentje(t, Vector2(l[i][0] + Ruis.punt(i, n, 5) * 1.6 - 0.8, l[i][1] + Ruis.punt(i, n, 6) * 1.6 - 0.8), Ruis.punt(i, n, 8) > 0.6)
		if n == tot:                                        # de laatste steentjes liggen als een pijltje
			var e := Vector2(l[-1][0], l[-1][1])
			var r := (e - Vector2(l[-3][0], l[-3][1])).normalized()
			for s in [-1, 1]: for j in [1, 2]: _steentje(t, e - r * 4.0 * j + r.orthogonal() * s * 4.0 * j, false)
	return _plaat(t, false)
static func _steentje(t: Penseel, q: Vector2, groot: bool) -> void:
	var x := roundi(q.x)
	var y := roundi(q.y)
	t.zet(x - 1, y - 1, [".ddd.", "dwwwd", "dwwwD", ".DDD."] if groot else [".dd.", "dwwd", "dwwD", ".DD."], {"w": Color("#FFFFFF"), "d": Color("#A2937F"), "D": Color("#6F6282")})

## Hier stonden woorden. [midden, breed, hoog, kleur]; 0 = alle zeven wit, 1 tot 7 = zoveel hebben hun kleur en hun streepjes terug.
const VLAK := [
	[[Vector2(125, 250), 7, 6, Palet.GEEL], [Vector2(134, 247), 7, 6, Palet.ROOD], [Vector2(162, 248), 7, 6, Palet.BLAUW], [Vector2(171, 251), 7, 6, Palet.MINT]],
	[[Vector2(228, 230), 18, 8, Palet.HERFST]],
	[[Vector2(184, 285), 13, 8, Palet.MINT]],
	[[Vector2(121, 306), 24, 10, Palet.BLAUW]],
	[[Vector2(54, 286), 11, 8, Palet.ROZE]],
	[[Vector2(222, 202), 11, 8, Palet.HERFST]],
	[[Vector2(66, 326), 10, 8, Palet.GEEL]]]
static func vlakjes(p := {}) -> Art.Plaat:
	var tot: int = p.get("beeld", 0)
	var t := _vel(20, 185, 270, 345)
	for i in VLAK.size():
		for q in VLAK[i]: _bordje(t, q[0], q[1], q[2], q[3] if i < tot else [])
	return _plaat(t)
static func _bordje(t: Penseel, m: Vector2, b: int, h: int, rij: Array) -> void:
	var x := int(m.x) - b / 2
	var y := int(m.y) - h / 2
	t.bk(x, y, x + b, y + h, rij if not rij.is_empty() else [Color.WHITE], {"toon": 1 if not rij.is_empty() else 0, "glad": true})
	if rij.is_empty(): return
	for r in range(y + 2, y + h - 1, 3):
		for i in range(x + 2, x + b - 2): if posmod(i + r, 5) != 4: t.stip([[i, r]], INKT)

# ------------------------------------------------------------------ het dal: speelgoed

static func _paal(t: Penseel, x: float, y0: float, y1: float, dik := 2.0) -> void: t.st([[x, y0], [x, y1]], dik, H, {"toon": 4})
static func _huisje(t: Penseel, x: float, y: float, b: float, h: float, muur: Array, dak: Array) -> void:
	t.bk(x - b / 2, y - h, x + b / 2, y, muur, {"toon": 1})
	t.vh([[x - b / 2 - 1.5, y - h + 1], [x, y - h - b * 0.62], [x + b / 2 + 1.5, y - h + 1]], dak, {"toon": 2})
	t.bk(x - 1.6, y - 5, x + 1.6, y, Palet.BLAUW, {"toon": 3, "glad": true})
	t.zet(int(x) - 1, int(y - h) + 1, ["lll", "lll"])

static func _plein(t: Penseel, m: Vector2, rx: float, ry: float, rij: Array) -> void:
	t.ov(m.x, m.y, rx, ry, rij, {"toon": 1})
	t.verf(Rect2i(0, 0, 999, 999), func(x: int, y: int, c: Color): return rij[2] if c == rij[1] and (posmod(y, 3) == 0 or posmod(x + (y / 3) * 3, 6) == 0) else c)

static func markt(_p := {}) -> Art.Plaat:
	var m := Dal.MARKT
	var t := _vel(100, 205, 200, 285)
	_plein(t, m + Vector2(2, 1), 29, 10, Palet.PLEISTER)
	_huisje(t, m.x - 19, m.y - 13, 13, 12, Palet.MINT, Palet.BLAUW)
	_huisje(t, m.x - 5, m.y - 16, 13, 14, Palet.GEEL, Palet.DAKPAN)
	_huisje(t, m.x + 10, m.y - 16, 13, 13, Palet.ROZE, Palet.LILA)
	_huisje(t, m.x + 24, m.y - 13, 13, 12, Palet.BLAUW, Palet.DAKPAN)
	# de lijn met borden, van gevel naar gevel over het dak van de put
	_paal(t, m.x - 27, m.y - 18, m.y - 3)
	_paal(t, m.x + 31, m.y - 18, m.y - 3)
	_draad(t, Vector2(m.x - 27, m.y - 17), Vector2(m.x + 1, m.y - 17), 3.0, INKT)
	_draad(t, Vector2(m.x + 1, m.y - 17), Vector2(m.x + 31, m.y - 17), 3.0, INKT)
	# de put
	t.ov(m.x + 1, m.y, 8, 4.6, Palet.STEEN, {"toon": 2})
	t.bk(m.x - 7, m.y - 5, m.x + 9, m.y, Palet.STEEN, {"toon": 1})
	t.ov(m.x + 1, m.y - 5, 8, 3.4, Palet.STEEN, {"toon": 1})
	t.ov(m.x + 1, m.y - 5, 5.4, 2.0, Palet.BLAUW, {"toon": 4, "glad": true})
	_paal(t, m.x - 5, m.y - 14, m.y - 5)
	_paal(t, m.x + 7, m.y - 14, m.y - 5)
	t.vh([[m.x - 11, m.y - 11], [m.x - 4, m.y - 18], [m.x + 6, m.y - 18], [m.x + 13, m.y - 11]], Palet.DAKPAN, {"toon": 2})
	t.st([[m.x - 9, m.y - 13], [m.x + 11, m.y - 13]], 1.0, Palet.DAKPAN[3], {"lijn": false, "glad": true})
	return _plaat(t)

static func hoopje(p := {}) -> Art.Plaat:
	var m: Vector2 = p.get("op", Dal.HOOPJE)
	var t := _vel(int(m.x) - 16, int(m.y) - 14, int(m.x) + 16, int(m.y) + 10)
	t.ov(m.x, m.y, 9, 4.6, Palet.AARDE, {"toon": 2})
	t.ov(m.x, m.y - 2.4, 6.6, 4.6, Palet.AARDE, {"toon": 1, "bol": true})
	t.ov(m.x, m.y - 4.0, 2.6, 1.5, Palet.AARDE, {"toon": 5, "glad": true})
	return _plaat(t)

static func viersprong(_p := {}) -> Art.Plaat:
	var m := Dal.VIER
	var t := _vel(195, 210, 265, 268)
	var n := 0
	for q in [[-13, -7, 11, 1], [12, -8, 12, -1], [-7, 5, 10, -1], [10, 4, 11, 1], [-15, 1, 9, -1], [17, -1, 9, 1]]:
		var x: float = m.x + q[0]
		var y: float = m.y + q[1]
		_paal(t, x, y - q[2], y)
		_pijltje(t, x, y - q[2] + 1.5, q[3], [H, Palet.GEEL, Palet.HERFST, Palet.WITHOUT][n % 4], 8)
		n += 1
	_paal(t, m.x, m.y - 27, m.y, 2.6)
	return _plaat(t)
static func _pijltje(t: Penseel, x: float, y: float, s: float, rij: Array, l: float) -> void:
	t.vh([[x - s * l * 0.4, y - 2], [x + s * l * 0.4, y - 2], [x + s * l * 0.75, y], [x + s * l * 0.4, y + 2], [x - s * l * 0.4, y + 2]], rij, {"toon": 1})

static func stapstenen(_p := {}) -> Art.Plaat:
	var m := Dal.BEEK
	var t := _vel(170, 270, 235, 312)
	for r in 3:
		for i in 3:
			var q := m + Vector2((r - 1) * 11 - (i - 1) * 2 + [0, 1, -1][(i + r) % 3], (i - 1) * 6)
			t.ov(q.x, q.y, 3.4, 2.4, Palet.STEEN, {"toon": 1})
	_paal(t, m.x - 20, m.y - 7, m.y + 1)
	return _plaat(t)

static func perron(_p := {}) -> Art.Plaat:
	var m := Dal.PERRON
	var t := _vel(80, 280, 150, 338)
	t.vh([[m.x - 27, m.y - 7], [m.x + 25, m.y - 3], [m.x + 25, m.y + 2], [m.x - 27, m.y - 2]], Palet.STEEN, {"toon": 3})
	t.vh([[m.x - 25, m.y - 13], [m.x + 27, m.y - 9], [m.x + 25, m.y - 3], [m.x - 27, m.y - 7]], Palet.STEEN, {"toon": 1})
	t.st([[m.x - 26, m.y - 8], [m.x + 25, m.y - 4]], 1.2, WIT[0], {"lijn": false, "glad": true})
	# het huisje met de klok
	t.bk(m.x - 24, m.y - 24, m.x - 7, m.y - 9, Palet.PLEISTER, {"toon": 1})
	t.vh([[m.x - 27, m.y - 23], [m.x - 19, m.y - 34], [m.x - 12, m.y - 34], [m.x - 4, m.y - 23]], Palet.LILA, {"toon": 2})
	t.ov(m.x - 15.5, m.y - 22, 5.6, 5.6, Palet.GEEL, {"toon": 2})
	t.ov(m.x - 15.5, m.y - 22, 4.2, 4.2, WIT, {"toon": 0, "glad": true})
	t.zet(int(m.x) - 17, int(m.y) - 25, ["..k", "k.k", ".kk"], {"k": INKT})
	t.bk(m.x - 13, m.y - 15, m.x - 9, m.y - 9, Palet.BLAUW, {"toon": 3})
	# de palen van het grote bord
	_paal(t, m.x - 2, m.y - 24, m.y - 7)
	_paal(t, m.x + 17, m.y - 24, m.y - 6)
	return _plaat(t)

static func tunnel(_p := {}) -> Art.Plaat:
	var m := Dal.TUNNEL
	var t := _vel(-8, 250, 80, 306)
	t.ov(m.x - 2, m.y + 2, 34, 29, Palet.GRAS, {"toon": 3, "bol": true})
	t.verf(Rect2i(0, 0, 90, 60), func(x: int, y: int, c: Color):
		if Ruis.punt(x / 2, y / 2, 3) < 0.13: return c.lightened(0.10)
		return c)
	for q in [[-20, -12], [16, -15], [-8, -22]]: t.ov(m.x + q[0], m.y + q[1], 5, 4.4, Palet.LOOF, {"toon": 3, "bol": true})
	t.ov(m.x + 2, m.y - 8, 12, 12, Palet.STEEN, {"toon": 1})
	t.bk(m.x - 10, m.y - 8, m.x + 14, m.y + 4, Palet.STEEN, {"toon": 1})
	t.verf(Rect2i(0, 0, 90, 60), func(x: int, y: int, c: Color): return Palet.STEEN[2] if c == Palet.STEEN[1] and (x + y) % 4 == 0 else c)
	t.ov(m.x + 2, m.y - 6, 7.6, 8.4, Palet.GROT, {"toon": 4})
	t.bk(m.x - 5.6, m.y - 6, m.x + 9.6, m.y + 4, Palet.GROT, {"toon": 5, "lijn": false, "glad": true})
	t.zet(int(m.x) - 1, int(m.y) - 22, ["rr.rr", "rrrrr", "rrrrr", ".rrr.", "..r.."], {"r": Palet.ROZE[3]})
	_paal(t, m.x + 22, m.y - 9, m.y + 1)
	t.gum(-99, -99, 1)
	t.verf(Rect2i(0, 53, 90, 10), func(_x: int, _y: int, _c: Color): return null)
	return _plaat(t)

static func molen(_p := {}) -> Art.Plaat:
	var m := Dal.MOLEN
	var t := _vel(205, 160, 270, 218)
	# het koren staat om een rond gemaaid veldje, met tafels
	t.ov(m.x - 3, m.y + 3, 23, 7, STOPPEL, {"toon": 0, "lijn": false})
	t.bk(m.x - 8, m.y - 12, m.x + 8, m.y, Palet.DAKPAN, {"toon": 1})
	t.vh([[m.x - 7, m.y - 12], [m.x - 4, m.y - 27], [m.x + 4, m.y - 27], [m.x + 7, m.y - 12]], Palet.HOUT, {"toon": 1})
	t.st([[m.x - 10, m.y - 12], [m.x + 10, m.y - 12]], 2.6, WIT, {"toon": 1})
	t.ov(m.x, m.y - 28, 6, 4.4, Palet.DAKPAN, {"toon": 2, "bol": true})
	t.bk(m.x - 2, m.y - 7, m.x + 2, m.y, Palet.MINT, {"toon": 3})
	_paal(t, m.x - 18, m.y - 3, m.y + 4)
	for q in [[-14, 7], [12, 6]]:
		t.bk(m.x + q[0] - 6, m.y + q[1] - 4, m.x + q[0] + 6, m.y + q[1] - 1, WIT, {"toon": 0})
		t.zet(int(m.x + q[0]) - 4, int(m.y + q[1]) - 3, ["r..b..y"], {"r": Palet.ROOD[2], "b": Palet.BLAUW[3], "y": Palet.GEEL[3]})
		for s in [-5, 5]: _paal(t, m.x + q[0] + s, m.y + q[1] - 1, m.y + q[1] + 2, 1.0)
	return _plaat(t)
const STOPPEL := [Color("#FBEFC8"), Color("#F3E2AE"), Color("#E7D197")]
static func wieken(p := {}) -> Art.Plaat:
	var a0: float = int(p.get("beeld", 0)) * PI / 2.0 / 6.0 + 0.3
	var m := Dal.MOLEN + Vector2(0, -25)
	var t := _vel(210, 150, 270, 210)
	for i in 4:
		var r := Vector2.from_angle(a0 + i * PI / 2.0)
		var n := r.orthogonal() * 3.6
		t.vh([_bol(m + r * 4), _bol(m + r * 17), _bol(m + r * 17 + n), _bol(m + r * 4 + n)], WIT, {"toon": 0})
		t.st([_bol(m), _bol(m + r * 18)], 1.8, H, {"toon": 5})
	t.ov(m.x, m.y, 2.0, 2.0, Palet.GEEL, {"toon": 2})
	return _plaat(t)

static func wagon(_p := {}) -> Art.Plaat:
	var m := Dal.WAGON
	var t := _vel(10, 300, 90, 350)
	for x in [-14, 11]: t.ov(m.x + x, m.y - 1, 3.6, 3.6, Palet.GEEL, {"toon": 3})
	t.bk(m.x - 21, m.y - 15, m.x + 18, m.y - 3, WIT, {"toon": 0})
	for x in range(-18, 17, 4): t.st([[m.x + x, m.y - 14], [m.x + x, m.y - 7]], 0.9, WIT[2], {"lijn": false, "glad": true})
	t.bk(m.x - 21, m.y - 6, m.x + 18, m.y - 3, Palet.MINT, {"toon": 3, "lijn": false})
	t.vh([[m.x - 24, m.y - 14], [m.x - 19, m.y - 21], [m.x + 16, m.y - 21], [m.x + 21, m.y - 14]], Palet.MINT, {"toon": 2})
	t.bk(m.x - 16, m.y - 12, m.x - 9, m.y - 7, Palet.BLAUW, {"toon": 1})
	t.bk(m.x + 5, m.y - 13, m.x + 12, m.y - 3, Palet.GEEL, {"toon": 2})
	_paal(t, m.x + 18.5, m.y - 6, m.y + 1)
	return _plaat(t)

static func boompje(p := {}) -> Art.Plaat:
	var t := Penseel.new(24, 26)
	var r: float = p.get("r", 5.0)
	t.st([[12, 18], [12, 23]], 1.8, H, {"toon": 4})
	var rij: Array = {"loof": Palet.LOOF, "geel": Palet.WILG, "naald": Palet.NAALD}[p.get("kleur", "loof")]
	t.ov(12, 19 - r, r, r * 1.05, rij, {"toon": 2, "bol": true})
	return _snij(t.klaar(), -12, -23)
## Een rij bomen in de verte, in de ochtendnevel; elke rij is anders.
static func bosje(p := {}) -> Art.Plaat:
	var t := Penseel.new(54, 20)
	var z: int = p.get("z", 0)
	var x := 7.0
	for i in 9:
		var r := 2.2 + 2.6 * Ruis.punt(i, z, 61)
		if x > 46.0: break
		if Ruis.punt(i, z, 62) > 0.24: t.ov(x, 14.0 - r, r, r * (1.5 if Ruis.punt(i, z, 63) > 0.7 else 1.0), Palet.LOOF, {"toon": 2, "bol": true})
		x += r * 1.5 + 1.6
	var img := t.klaar()
	for y in 20: for q in 54:
		var c := img.get_pixel(q, y)
		if c.a > 0.0: img.set_pixel(q, y, c.lerp(Color("#E4EDE4"), 0.36))
	return _snij(img, -27, -14)

## De vuurtoren, heel ver. 1 en 2: het licht draait rond.
static func toren(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(220, 116, 270, 162)
	var m := Vector2(256, 153)
	t.ov(m.x, m.y, 10, 3, Palet.ZAND, {"toon": 2})
	t.vh([[m.x - 4, m.y], [m.x - 2.6, m.y - 17], [m.x + 2.6, m.y - 17], [m.x + 4, m.y]], WIT, {"toon": 0})
	for y in [-5, -13]: t.vh([[m.x - 3.8, m.y + y + 3], [m.x - 3.2, m.y + y], [m.x + 3.2, m.y + y], [m.x + 3.8, m.y + y + 3]], Palet.ROOD, {"toon": 1, "lijn": false, "glad": true})
	t.bk(m.x - 2.5, m.y - 21, m.x + 2.5, m.y - 17, Palet.GEEL, {"toon": 1 if k == 0 else 0})
	t.vh([[m.x - 4, m.y - 21], [m.x, m.y - 25], [m.x + 4, m.y - 21]], Palet.ROOD, {"toon": 2})
	if k > 0:
		for s in ([-1] if k == 1 else [1]):
			t.vh([[m.x + s * 4, m.y - 20], [m.x + s * 26, m.y - 26], [m.x + s * 26, m.y - 13], [m.x + s * 4, m.y - 18]], [Color("#FFF6CC")], {"toon": 0, "glad": true, "lijn": false})
	return _plaat(t)
static func zeilboot(_p := {}) -> Art.Plaat:
	return Teken.vel(["...w....", "..ww....", ".www.r..", "wwww.rr.", "....e...", "EEEEEEE.", ".EEEEE.."])

static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := _vel(0, 236, 270, 304)
	var l := Dal.glad(Dal.RIVIER, 9.0)
	for i in l.size():
		if (i + k) % 4 > 1: continue
		var s := (Ruis.punt(i, 1, 3) - 0.5) * 7.0
		var x := int(l[i][0]) + k
		var y := int(l[i][1] + s)
		for j in (4 if (i + k) % 4 == 0 else 2): t.stip([[x + j, y]], Color("#F2FCFF"))
	return _plaat(t, false)

# ------------------------------------------------------------------ Flap, heel klein

## Rent met een stapel witte brieven. 0 en 1 rennen naar rechts, 2 en 3 naar links, 4 en 5 zwaaien, 6 en 7 de brieven waaien op.
static func flapje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"o": Color("#C98B5A"), "O": Color("#8F5E45"), "b": Palet.BLAUW[3], "B": Palet.BLAUW[4], "w": Color.WHITE, "k": INKT, "g": Color("#D9CFDD"), "c": Color("#FBEBD3")}
	const REN := [
		["..........bbb.", ".....www..bbbb", ".....wgwoOokoo", "O....wwwoOoooo", ".oooooooooccc.", "..obbbbbooo...", "..obbbbboo....", ".oo..o..oo.o..", "o....o...o...."],
		["..........bbb.", ".....www..bbbb", ".....wgwoOokoo", ".....wwwoOoooo", "Ooooooooooccc.", "..obbbbbooo...", "..obbbbboo....", "...oo...oo....", "...o.o..o....."]]
	const ZWAAI := [
		["...bbb....", "..bbbbb...", ".Okoooko..", ".OooooOo.o", "..occcoooo", "..obbbo...", "www.bbo...", "wgwbbbo...", "wwwo.oo..."],
		["...bbb...o", "..bbbbb.oo", ".Okoookoo.", ".OooooOo..", "..occco...", "..obbbo...", "www.bbo...", "wgwbbbo...", "wwwo.oo..."]]
	var r: Array
	if k < 4: r = REN[k % 2]
	elif k < 6: r = ZWAAI[k - 4]
	else: r = [[".w....w...w", "...w.....w.", ".w...w.....", "....bbb..w.", "...bbbbb...", ".oOkoookOo.", "..Oooooo...", "...occco...", "...obbbo...", "....bbo....", "...bbbo....", "...o.oo...."],
		["w...w.....w", "......w....", "..w......w.", "....bbb....", "w..bbbbb..w", ".oOkoookOo.", "..Oooooo...", "...occco...", "...obbbo...", "....bbo....", "...bbbo....", "...o.oo...."]][k - 6]
	if k in [2, 3]: r = r.map(func(s: String) -> String: return s.reverse())
	var t := Penseel.new(18, 16)
	t.zet(2, 14 - r.size(), r, kl)
	return _snij(t.klaar(), -8, -13)
