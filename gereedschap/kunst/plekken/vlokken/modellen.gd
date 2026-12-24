# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in de hut van Dot staat en hangt. Rond en zacht (de machine, de stoel) gaat met rond.gd; de rest is pixelwerk met tas/penseel.gd.
## `beeld` kiest het bewegingsplaatje; wat welk nummer is staat boven de functie. Alles draagt wol: _brei() geeft een kleur steekjes.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Rond := preload("res://plekken/vlokken/rond.gd")
const Vlok := preload("res://plekken/vlokken/vlok.gd")
const Penseel := preload("res://tas/penseel.gd")

const OOG := Color("#4A3F47")
const WIT := Color("#FFFDF6")
const WOL := [Color("#FFFDF6"), Color("#F8F0E2"), Color("#E9DCCB"), Color("#D3C0B0"), Color("#B09A92")]
const ROOD := [Color("#F2968A"), Color("#E06D62"), Color("#C95252"), Color("#A54049"), Color("#7E3340")]
## Wat Dot breide is paars met lila (de draad van de vlokken blijft rood). Nooit rood met een witte rand of witte bol: dat is een kerstmuts.
const PAARS := [Palet.LILA[2], Palet.LILA[3], Palet.LILA[4], Palet.LILA[5], Color("#54487A")]
const LILA := [Palet.LILA[1], Palet.LILA[1], Palet.LILA[2], Palet.LILA[3], Palet.LILA[4]]
const KOPER := [Color("#FFE3B0"), Color("#F6BC7C"), Color("#DE9058"), Color("#B96C48"), Color("#8C4E40")]
const HOUT: Array = Palet.HOUT
const DONKER := Color("#54392F")
const GEEL1 := Color("#FAE29A")                                       ## net geen lamplicht: Palet.GEEL[1] zou 's avonds gloeien
const VERF := [Color("#BFE3D2"), Color("#9FD0BC"), Color("#82B9A6"), Color("#64998B"), Color("#4C7A72")]      ## de ton is ooit groen geverfd

static func tabel() -> Dictionary:
	return {"machine": machine, "trechter": trechter, "pijp": pijp, "wintermuur": wintermuur, "mutsen": mutsen, "hangmat": hangmat, "stoel": stoel, "stoel_vorm": stoel_vorm, "kaars": kaars,
		"krukje_sok": krukje, "theepot": theepot, "wolbak": wolbak, "bollen": bollen, "kleed_vlok": kleed, "draad": draad, "raam": raam, "vlokje": vlokje, "muurvlok": muurvlok, "machine_vorm": machine_vorm}

# ------------------------------------------------------------------ klein gereedschap

static func leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func rijen(img: Image, x: int, y: int, r: Array, kl: Dictionary) -> void:
	for j in r.size():
		for i in (r[j] as String).length():
			if kl.has(r[j][i]): stip(img, x + i, y + j, kl[r[j][i]])

## Meer platen over elkaar: [[Plaat, dx, dy], ...], de laatste bovenop.
static func samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for q in lijst:
		var w := Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height())
		r = w if r.size == Vector2i.ZERO else r.merge(w)
	var img := leeg(r.size.x, r.size.y)
	for q in lijst:
		var i: Image = q[0].img
		i.convert(Image.FORMAT_RGBA8)
		img.blend_rect(i, Rect2i(Vector2i.ZERO, i.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een vloeiende lijn door punten, als rij pixels.
static func baan(p: Array) -> Array:
	var uit: Array = []
	for i in p.size() - 1:
		var a := Vector2(p[i][0], p[i][1])
		var b := Vector2(p[i + 1][0], p[i + 1][1])
		var v0 := Vector2(p[maxi(0, i - 1)][0], p[maxi(0, i - 1)][1])
		var v1 := Vector2(p[mini(p.size() - 1, i + 2)][0], p[mini(p.size() - 1, i + 2)][1])
		var n := maxi(1, int(a.distance_to(b) * 2.0))
		for t in n:
			var q := Vector2i(a.cubic_interpolate(b, v0, v1, float(t) / n).round())
			if uit.is_empty() or uit[-1] != q: uit.append(q)
	return uit

## De rode draad: twee pixels dik, gedraaid, met een donkere onderkant.
static func rode_lijn(img: Image, punten: Array, schaduw := true) -> void:
	var b := baan(punten)
	if schaduw:
		for q: Vector2i in b: if q.y + 2 < img.get_height() and q.x >= 0 and q.x < img.get_width() and img.get_pixel(q.x, q.y + 2).a < 0.5: stip(img, q.x, q.y + 2, Color(0.42, 0.24, 0.22, 0.30))
	for i in b.size():
		stip(img, b[i].x, b[i].y + 1, ROOD[3])
		stip(img, b[i].x, b[i].y, ROOD[0] if i % 5 < 2 else ROOD[1])

## Steekjes: kleine v's, 4 breed en 3 hoog.
static func _brei(x: int, y: int, k: Color) -> Color:
	var s := posmod(x, 4)
	var r := posmod(y + absi(s - 1), 3)
	if s == 3: return k * Color(0.86, 0.83, 0.88)
	return k * Color(0.93, 0.91, 0.94) if r == 0 else k

static func brei(t: Penseel, waar: Rect2i) -> void: t.verf(waar, func(x: int, y: int, k: Color): return _brei(x, y, k))

static func _plaat(t: Penseel, dx: int, dy: int, rand := true) -> Art.Plaat: return Art.Plaat.new(t.klaar(rand), dx, dy)

static func ogen(img: Image, x: int, y: int, af := 4, dicht := false) -> void:
	for d in [0, af]:
		if dicht:
			for q in [[0, 0], [1, 1], [2, 0]]: stip(img, x + d + q[0], y + 1 + q[1], OOG)
		else:
			for q in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]]: stip(img, x + d + q[0], y + q[1], OOG if q != [1, 0] else WIT)

# ------------------------------------------------------------------ de machine

const KLOS := [ROOD, [Color("#FFF6CC"), Color("#FBD673"), Color("#EDB952")], WOL, [Color("#FFE6EA"), Color("#F3A9BA"), Color("#E0879E")], [Color("#C2E8D6"), Color("#9DD5BF"), Color("#7ABCA6")], [Color("#F0E6FA"), Color("#BEAADF"), Color("#9F8AC8")]]
const HO := 38.0                   ## zo hoog is de ton

## De ton waar het in gebeurt. 0 .. 2 de lus: de klosjes draaien, de haak tikt, de kaartjes wippen. haakt 0 .. 2: de haak tikt snel en er komt draad bij.
static func machine(p := {}) -> Art.Plaat:
	var haakt: bool = p.get("haakt", false)
	var k: int = p.get("beeld", 0)
	var r := Rond.new()
	for q in [[-9.5, -1.0], [9.5, -1.0], [0.0, 9.6]]:                    # drie poten, elk in een sok
		r._staf(r.kijk(q[0], 7, q[1]), r.kijk(q[0] * 1.06, 2.4, q[1] * 1.06), 1.7, 1.7, HOUT[4], "poot")
		r._staf(r.kijk(q[0] * 1.05, 3.4, q[1] * 1.05), r.kijk(q[0] * 1.08, 1.6, q[1] * 1.08), 2.3, 2.4, PAARS[1], "sok")
		r._bol(r.kijk(q[0] * 1.08, 1.4, q[1] * 1.08 + 1.4), Vector3(2.4, 1.5, 2.4), LILA[0], "sok", 1.0)
	r.stof["sok"] = func(q: Vector3, c: Color) -> Color: return c if c == LILA[0] else (LILA[0] if fposmod(q.y, 2.0) < 1.0 else PAARS[1])
	r._bus(Vector3(0, 5.0 + (HO - 5.0) / 2, 0), (HO - 5.0) / 2, 12.4, 12.4, VERF[1], "kop", 0.8)
	r._bol(Vector3(0, 21, 0), Vector3(14.2, 19.0, 14.2), VERF[1], "kop", 3.0)
	r.stof["kop"] = func(q: Vector3, _c: Color) -> Color:
		if q.y > 9.0 and q.y < 11.2 or q.y > 34.0 and q.y < 36.2: return KOPER[2]
		if q.y > 8.4 and q.y < 11.8 or q.y > 33.4 and q.y < 36.8: return VERF[4]
		var a := (atan2(q.z, q.x) - PI / 4) / 0.30 + 40.0
		if fposmod(a, 1.0) < 0.10: return VERF[3]
		var n := Ruis.punt(floori(a), 3, 7)
		if Ruis.vlek(a * 9.0, q.y * 0.5, 2.6, 5) > 0.80: return HOUT[2]              # hier is de verf eraf
		return VERF[0] if n < 0.35 else VERF[1]
	r._bus(Vector3(0, HO + 0.6, 0), 1.0, 13.6, 13.6, HOUT[1], "rand", 0.6)
	# zes klosjes op een rij, en een gat voor de haak
	for i in 6:
		var a := deg_to_rad([-74, -48, -24, 24, 48, 74][i])
		var m := Rond.kijk(sin(a) * 11.2, HO + 1.6, cos(a) * 11.2)
		var kl: Array = KLOS[i]
		var g := "klos%d" % i
		r._bus(m + Vector3(0, 0.5, 0), 0.5, 2.2, 2.2, HOUT[0], "kv%d" % i, 0.3)
		r._bus(m + Vector3(0, 3.3, 0), 2.2, 1.75, 1.75, kl[1], g, 0.4)
		r._bus(m + Vector3(0, 6.1, 0), 0.5, 2.2, 2.2, HOUT[0], "kb%d" % i, 0.3)
		r.stof[g] = func(q: Vector3, _c: Color) -> Color:
			var t := fposmod(q.y * 1.1 + atan2(q.z - m.z, q.x - m.x) / TAU * 2.0 + k / 3.0 * (1 if i % 2 else -1), 2.2)
			return kl[0] if t < 0.8 else kl[1] if t < 1.7 else kl[2]
	# de trechter: een lampenkap op zijn kop
	var kap := Rond.kijk(-4.8, 0, -4.0)
	r._bus(kap + Vector3(0, HO + 3, 0), 3.0, 2.6, 2.6, HOUT[3], "hals", 0.4)
	r._bus(kap + Vector3(0, HO + 9.4, 0), 4.6, 4.2, 9.0, Palet.ROZE[2], "kap", 0.4)
	r._bus(kap + Vector3(0, HO + 14.0, 0), 0.6, 9.5, 9.5, Palet.GEEL[2], "zoom", 0.5)
	r.stof["kap"] = func(q: Vector3, _c: Color) -> Color:
		var a := atan2(q.z - kap.z, q.x - kap.x) / TAU * 18.0
		return Palet.ROZE[3] if fposmod(a, 1.0) < 0.22 else (Palet.ROZE[1] if fposmod(a, 1.0) > 0.7 else Palet.ROZE[2])
	r.stof["zoom"] = func(q: Vector3, c: Color) -> Color: return c if Vector2(q.x - kap.x, q.z - kap.z).length() > 8.0 else Color("#8A5560")
	# de fietsbel
	r._bus(Rond.kijk(4.6, HO + 1.8, -5.0), 0.7, 1.2, 1.2, KOPER[3], "belvoet", 0.3)
	r._bol(Rond.kijk(4.6, HO + 3.6, -5.0), Vector3(3.4, 2.6, 3.4), Palet.GEEL[2], "bel")
	r._bol(Rond.kijk(4.6, HO + 6.4, -5.0), Vector3(0.8, 0.8, 0.8), KOPER[2], "belknop")
	# de deegroller is de kruk, links
	var rol := Rond.kijk(-13.0, 25, 3)
	r._staf(rol, Rond.kijk(-15.6, 25, 3), 0.8, 0.8, HOUT[4], "as")
	r._staf(Rond.kijk(-17.0, 21.0, 3), Rond.kijk(-17.0, 29.0, 3), 1.7, 1.7, HOUT[1], "roller")
	r._staf(Rond.kijk(-17.0, 18.6, 3), Rond.kijk(-17.0, 31.4, 3), 0.8, 0.8, ROOD[2], "greep")
	var pl := r.beeld()
	var ruim := 30
	var img := leeg(pl.img.get_width() + 2 * ruim, pl.img.get_height() + 2 * ruim)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(ruim, ruim))
	var o := Vector2i(ruim - pl.dx, ruim - pl.dy)
	_voorkant(img, o, k, haakt)
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - o.x, u.position.y - o.y)

## Alles op de voorkant: twee knopen, drie schuifjes met een leeg kaartje, het nisje met de haak, de rode draad.
static func _voorkant(img: Image, o: Vector2i, k: int, haakt: bool) -> void:
	var t := Penseel.new(img.get_width(), img.get_height())
	t.schuif = Vector2(o)
	# het nisje
	t.bk(-18, -28, 18, 7, KOPER, {"rond": 14, "toon": 2})
	t.bk(-15, -25, 15, 4.5, [Color("#7A5440"), Color("#6B4638"), Color("#5E3D33"), DONKER], {"rond": 11, "toon": 2, "glad": true})
	t.verf(Rect2i(o.x - 16, o.y - 26, 33, 33), func(x: int, y: int, c: Color):
		if not c in [Color("#5E3D33")]: return c
		var d := Vector2((x - o.x + 0.5) / 15.0, (y - o.y - 3.0) / 24.0).length()
		return Color("#A46B45") if d < 0.45 else (Color("#875640") if d < 0.75 else (Color("#6F4838") if d < 1.05 else c)))
	# de drie schuifjes
	for i in 3:
		var x: int = [-23, -6, 11][i]
		var y: int = [-46, -44, -46][i]
		var wip: int = ([0, 1, 0] if i == 0 else [1, 0, 0] if i == 1 else [0, 0, 1])[k]
		if haakt and i == 1: wip = -5
		var kl: Array = [Palet.GEEL, Palet.ROZE, Palet.LILA][i]
		t.bk(x + 1, y + 3, x + 11, y + 13 + wip, [WIT, Color("#FFF9EA"), Color("#F3E4CB"), Color("#DEC7A8")], {"toon": 1})
		t.bk(x, y, x + 12, y + 5, kl, {"rond": 1.5, "toon": 2})
		t.bk(x + 2, y + 2, x + 10, y + 3.4, [DONKER], {"glad": true, "toon": 0, "lijn": false})
	# de knopen
	for s: int in [-1, 1]:
		var m := Vector2(s * 28.0 - 0.5, -37.5 - 1.0)
		t.ov(m.x, m.y, 5.0, 5.6, [WOL[0], WOL[0], WOL[1], WOL[2], WOL[3]], {"bol": true, "toon": 2})
		t.ring(m.x, m.y, 3.9, 4.4, 1.0, [WOL[2]], {"glad": true, "toon": 0, "lijn": false})
		var h := (k * PI / 6.0 if haakt else 0.0) * s
		for d in [Vector2(-1.6, 0), Vector2(1.4, 0)]:
			var q: Vector2 = (m + d.rotated(h) - Vector2(0.5, 0.5)).round()
			for j in 2: t.stip([[int(q.x), int(q.y) + j - (0 if haakt else 0)]], OOG)
	var laag := t.klaar(false)
	# de koperen haaknaald tikt op en neer; de draad gaat door zijn oog
	var zak: int = ([3, -2, 5] if haakt else [0, 2, 1])[k]
	var n := Penseel.new(img.get_width(), img.get_height())
	n.schuif = Vector2(o) + Vector2(0, zak)
	n.st([[0, -92], [0, -60]], 5.4, KOPER, {"toon": 2})
	n.ring(0, -97, 6.4, 7.2, 2.8, KOPER, {"toon": 2})
	var hals := n.klaar(true)
	var h2 := Penseel.new(img.get_width(), img.get_height())
	h2.schuif = Vector2(o) + Vector2(0, zak)
	h2.st([[0, -34], [0, -14]], 5.0, KOPER, {"toon": 2})
	h2.st([[0, -14], [-1, -11], [-5, -11.5], [-5.5, -14]], 3.0, KOPER, {"toon": 2, "lijn": false})
	var haak := h2.klaar(true)
	for y in img.get_height():
		for x in img.get_width():
			var c := laag.get_pixel(x, y)
			if c.a > 0.5: img.set_pixel(x, y, c)
			c = hals.get_pixel(x, y)
			if c.a > 0.5 and y < o.y - 64: img.set_pixel(x, y, c)
			c = haak.get_pixel(x, y)
			if c.a > 0.5 and y > o.y - 25: img.set_pixel(x, y, c)
	rode_lijn(img, [[o.x - 48, o.y + 9], [o.x - 42, o.y - 6], [o.x - 38, o.y - 34], [o.x - 30, o.y - 60], [o.x - 14, o.y - 76], [o.x - 1, o.y - 97 + zak]], false)
	# de witte draad van de haak
	if haakt:
		for i in [10, 16, 24][k]:
			var a: float = i / 24.0 * TAU
			stip(img, o.x + roundi(cos(a) * (9.0 + i % 2)), o.y - 10 + roundi(sin(a) * (9.0 + i % 2)), WIT if i % 3 else Vlok.SCHADUW)

## Alleen voor de schaduw en waar hij staat.
static func machine_vorm(_p := {}) -> Array:
	var v: Array = []
	for x in range(-12, 13):
		for z in range(-12, 13):
			if Vector2(x, z).length() <= 12.3: for y in [0, 8, 16, 24, 32]: v.append({"x": x, "y": y, "z": z, "k": HOUT[2]})
	return v

# ------------------------------------------------------------------ de bolletjes wol

static func _wolbol(img: Image, x: float, y: float, r: float, draai := 0.0, kl: Array = WOL) -> void:
	for j in range(floori(y - r) - 1, ceili(y + r) + 2):
		for i in range(floori(x - r) - 1, ceili(x + r) + 2):
			var d := Vector2(i - x, j - y)
			if d.length() > r + 0.75: continue
			if d.length() > r - 0.1: stip(img, i, j, kl[4]); continue
			var l := d.x * 0.5 - d.y
			var q := d.rotated(-draai)
			var c: Color = kl[0] if l > r * 0.1 else (kl[1] if l > -r * 0.6 else kl[2])
			var w := fposmod((q.x + q.y * 0.6 + q.x * q.y * 0.12) + 20.0, 3.0)
			if w < 0.95: c = kl[2] if l > -r * 0.6 else kl[3]
			stip(img, i, j, c)

const GOOT := [[-72, -112], [-60, -108], [-48, -105], [-36, -103]]

## De bolletjes rollen van de wolbak door het gootje naar de trechter (voetpunt: dat van de machine). 0 .. 2 de lus, 3 en 4 ze kijken en hopsen,
## 5 .. 7 een springt er voor.
static func trechter(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(110, 80)
	var o := Vector2i(80, 140)                                          # (0, 0) van de machine in dit vel
	var t := Penseel.new(110, 80)
	t.schuif = Vector2(o)
	t.st([[-74, -104], [-37, -96]], 3.4, HOUT, {"toon": 2})
	img.blend_rect(t.klaar(true), Rect2i(0, 0, 110, 80), Vector2i.ZERO)
	var stap := (k % 3) / 3.0 if k < 3 else 0.0
	# in de trechter: een hoopje dat er al ligt
	for q in [[-33, -108, 4.4], [-7, -108, 4.4], [-27, -111, 5.0], [-14, -111, 5.0], [-27, -104, 5.2], [-12, -104, 5.2], [-20, -107, 5.8]]: _wolbol(img, o.x + q[0], o.y + q[1], q[2], k * 0.7)
	for i in 4:
		var f := i + stap
		if k >= 5 and i == 3: continue
		var a := Vector2(-74 + f * 11.0, -110 + f * 2.4)
		if f > 3.4: a = Vector2(-74 + f * 11.0, -110 + f * 2.4 - 3.0)
		var hop := 0.0
		if k in [3, 4]: hop = -4.0 if i % 2 == k % 2 else 0.0
		_wolbol(img, o.x + a.x, o.y + a.y + hop, 4.6, f * 1.6 if k < 3 else i * 1.6)
		if k >= 3: ogen(img, o.x + roundi(a.x) - 2, o.y + roundi(a.y + hop) - 2, 3)
	if k >= 5:
		var a: Array = [[-34, -118], [-20, -124], [-15, -113]][k - 5]
		_wolbol(img, o.x + a[0], o.y + a[1], 5.6, k * 0.9)
		ogen(img, o.x + a[0] - 2, o.y + a[1] - 2, 4)
		if k == 7:
			for q in [[-27, -124], [-3, -126], [-15, -131]]: rijen(img, o.x + q[0] - 2, o.y + q[1] - 2, ["..y..", ".yly.", "..y.."], {"y": Palet.GEEL[2], "l": Palet.GEEL[0]})
	return Art.Plaat.new(img, -o.x, -o.y)

## De wolbak: een wasmand op een plankje met sokken aan.
static func wolbak(_p := {}) -> Art.Plaat:
	var t := Penseel.new(60, 80)
	t.schuif = Vector2(0, 10)
	for q in [[13, 35], [47, 35], [22, 41], [38, 41]]:
		t.bk(q[0] - 1.6, 34, q[0] + 1.6, q[1] + 22, HOUT, {"toon": 4})
		t.bk(q[0] - 2.4, q[1] + 13, q[0] + 2.4, q[1] + 24, PAARS, {"rond": 1.5, "toon": 2})
		t.bk(q[0] - 2.4, q[1] + 16, q[0] + 2.4, q[1] + 18, [LILA[0]], {"toon": 0, "glad": true, "lijn": false})
	t.vh([[4, 34], [30, 24], [56, 34], [30, 45]], HOUT, {"toon": 1})
	t.vh([[4, 34], [30, 45], [30, 49], [4, 38]], HOUT, {"toon": 4, "glad": true, "lijn": false})
	t.vh([[30, 45], [56, 34], [56, 38], [30, 49]], HOUT, {"toon": 3, "glad": true, "lijn": false})
	t.vh([[10, 16], [50, 16], [45, 38], [30, 42], [15, 38]], Palet.ZAND, {"toon": 3})
	t.verf(Rect2i(8, 25, 46, 29), func(x: int, y: int, c: Color):
		if not c in Palet.ZAND: return c
		return Palet.ZAND[2] if ((x / 3) + (y / 3)) % 2 == 0 else (Palet.ZAND[4] if y % 3 == 2 else Palet.ZAND[3]))
	t.ov(30, 16, 21, 6.5, Palet.ZAND, {"toon": 2})
	t.ov(30, 16, 18, 4.6, [HOUT[5]], {"toon": 0, "glad": true})
	t.st([[20, 12], [11, -2]], 2.0, HOUT, {"toon": 1})
	t.st([[20, 12], [26, -4]], 2.0, HOUT, {"toon": 1})
	t.ov(10.6, -3, 2.3, 2.3, ROOD, {"toon": 1})
	t.ov(26.6, -5, 2.3, 2.3, ROOD, {"toon": 1})
	t.schuif = Vector2.ZERO
	var img := t.klaar(true)
	for q in [[18, 14, 5.0], [42, 14, 5.0], [30, 15, 5.6], [24, 9, 5.2], [36, 9, 5.4], [30, 5, 4.6]]: _wolbol(img, q[0], q[1] + 10, q[2], q[0] * 0.7)
	return Art.Plaat.new(img, -30, -68)

## Losse bollen op de vloer.
static func bollen(p := {}) -> Art.Plaat:
	var img := leeg(36, 24)
	var kl: Array = p.get("kl", [ROOD, [Palet.GEEL[0], GEEL1, Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[5]], WOL])
	_wolbol(img, 9, 12, 6.4, 0.4, kl[0])
	_wolbol(img, 23, 10, 5.6, 1.4, kl[1])
	_wolbol(img, 17, 17, 5.0, 2.2, kl[2])
	return Art.Plaat.new(img, -17, -17)

# ------------------------------------------------------------------ de pijp met de blaasbalg

const BUIS := [Color("#D9CFCB"), Color("#B9ACAE"), Color("#988A92"), Color("#7A6C79"), Color("#5E5262")]

## 0 .. 2 de lus: de balg knijpt en er gaat een vlok omhoog. 3 .. 5 hij bolt op, 6 een kuch, 7 weg.
static func pijp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(64, 150)
	t.schuif = Vector2(30, 130)                                         # voetpunt van de balg
	var plat: float = [0.0, 3.0, 6.0, 0.0, 2.0, 5.0, 7.0, 0.0][k]
	t.st([[-14, -16], [-4, -16]], 7.0, BUIS, {"toon": 2})
	t.st([[4, -28], [5, -58], [10, -86], [13, -110]], 11.0, BUIS, {"toon": 2})
	t.st([[7, -28], [8, -58], [13, -86], [16, -112]], 2.0, [BUIS[0]], {"toon": 0, "glad": true, "lijn": false})
	t.st([[-0.2, -30], [0.8, -58], [5.6, -85], [9, -110]], 2.0, [BUIS[3]], {"toon": 0, "glad": true, "lijn": false})
	for q in [[4.5, -44], [7, -72]]: t.bk(q[0] - 7, q[1] - 2, q[0] + 7, q[1] + 2, KOPER, {"rond": 1, "toon": 2})
	t.ov(14, -108, 11, 5.5, KOPER, {"toon": 2, "hoek": 26})
	if k in [3, 4, 5]:                                                  # er zit een vlok klem
		var m: Array = [[4.5, -36, 9.0, 8.0], [5.5, -58, 10.5, 10.5], [10, -84, 10.5, 10.5]][k - 3]
		t.ov(m[0], m[1], m[2], m[3], [Color("#E9E0DB"), BUIS[0], Color("#C9BDBC"), BUIS[1], BUIS[2]], {"bol": true, "toon": 2})
	# de balg
	t.ov(2, 0, 15, 6, HOUT, {"toon": 3})
	t.ov(2, -2, 15, 6, HOUT, {"toon": 1})
	for i in 4:
		var y := -5.0 - i * (5.6 - plat * 0.42)
		t.ov(2, y, 12.6, 5.0, ROOD, {"toon": 2})
		t.ov(2, y - 1.6, 10.6, 3.6, ROOD, {"toon": 3, "glad": true, "lijn": false})
	var top := -5.0 - 4 * (5.6 - plat * 0.42)
	t.ov(2, top, 14, 5.6, HOUT, {"toon": 3})
	t.ov(2, top - 2, 14, 5.6, HOUT, {"toon": 1})
	t.ov(4, top - 3, 6.4, 3.0, KOPER, {"toon": 2})
	var img := t.klaar(true)
	var o := Vector2i(30, 130)
	if k in [3, 4, 5]:
		var m: Array = [[2, -39], [3, -61], [8, -87]][k - 3]
		ogen(img, o.x + m[0], o.y + m[1], 5, k == 5)
		if k > 3: for d in [-3, 8]: rijen(img, o.x + m[0] + d, o.y + m[1] + 4, ["pp"], {"p": Palet.ROZE[2]})
	if k in [1, 2, 6]:                                                  # poef: een wolkje bij het dak
		for q in ([[4, -112, 3.0]] if k == 1 else [[1, -114, 3.6], [-4, -110, 2.4]] if k == 2 else [[2, -112, 5.0], [-6, -108, 4.2], [-3, -117, 3.8], [-12, -112, 2.6]]): _wolk(img, o.x + q[0], o.y + q[1], q[2])
	return Art.Plaat.new(img, -o.x, -o.y)

static func _wolk(img: Image, x: float, y: float, r: float) -> void:
	for j in range(floori(y - r) - 1, ceili(y + r) + 2):
		for i in range(floori(x - r) - 1, ceili(x + r) + 2):
			var d := Vector2(i - x, j - y)
			if d.length() <= r: stip(img, i, j, WIT if d.x - d.y > -r * 0.5 else WOL[1])
			elif d.length() <= r + 0.9 and i >= 0 and j >= 0 and i < img.get_width() and j < img.get_height() and img.get_pixel(i, j) != WIT and img.get_pixel(i, j) != WOL[1]: stip(img, i, j, WOL[3])

# ------------------------------------------------------------------ de wintermuur

const NEGEN := 232                 ## hier hangt de negende
## De spijkers, in pixels van het beeld: [x, y].
static func spijkers() -> Array:
	var uit := []
	for i in 8: uit.append([95 + i * 15, 22 + roundi(i * 7.5)])
	uit.append([NEGEN, 94])
	return uit

const OUDJES := [[Color("#F6DF9C"), Color("#DDBB70")], [Color("#FAEDC6"), Color("#E0CB9C")], [Color("#FBF1D8"), Color("#DCD0B8")], [WIT, Color("#D9D3CC")]]

## Negen spijkers, acht oude vlokken en een leeg labeltje (in pixels van het beeld). 0 stil, 1 en 2 ze wiegen, 3 de gele gaapt, 4 hij slaapt.
static func wintermuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(160, 104)
	var o := Vector2i(86, 20)
	var s := spijkers()
	for i in s.size():
		var x: int = s[i][0] - o.x
		var y: int = s[i][1] - o.y
		if i < 8:
			var zwaai: int = 0 if k in [0, 3, 4] else (1 if (i + k) % 2 else -1)
			for j in 3: stip(img, x + (zwaai if j == 2 else 0), y + j, WOL[2])
			var groot := i == 0 and k in [3, 4]
			var kl: Array = OUDJES[mini(i / 2, 3)] if i else OUDJES[0]
			var vl := Vlok.oud(i, kl[0], kl[1])
			for a in vl.get_height():                                       # een schaduwtje op het hout
				for b in vl.get_width(): if vl.get_pixel(b, a).a > 0.5: stip(img, x - 7 + zwaai + b, y + 4 + a, Color(0.35, 0.20, 0.16, 0.45))
			img.blend_rect(vl, Rect2i(0, 0, 13, 13), Vector2i(x - 6 + zwaai, y + 2))
			if groot:
				for a in range(-4, 5): for b in range(-4, 5): if Vector2(a, b).length() < 4.6: stip(img, x + a, y + 8 + b, kl[0])
				ogen(img, x - 3, y + 5, 4, true)
				if k == 3: rijen(img, x - 1, y + 8, ["zzz", "zrz", "zrz", ".z."], {"z": OOG, "r": ROOD[1]})
				else: rijen(img, x - 1, y + 10, ["zzz"], {"z": OOG})
		else: rijen(img, x - 21, y - 10, ["wwwwww.", "wwwwwww", "wwwwwww", "ssssss."], {"w": WIT, "s": WOL[3]})
		rijen(img, x - 1, y - 1, ["kk", "dk"], {"k": BUIS[1], "d": BUIS[4]})
	return Art.Plaat.new(img, o.x, o.y)

## Jouw vlok aan de negende spijker, met een rood steekje op het labeltje. Voetpunt: het midden van de vlok.
static func muurvlok(p: Dictionary) -> Art.Plaat:
	var img := leeg(38, 40)
	for j in 3: stip(img, 22, 4 + j, WOL[1])
	var vl := Vlok.op_elkaar(Vlok.groot(p["hart"]), Vlok.groot(p["rand"]))
	for a in 24: for b in 24: if vl.get_pixel(b, a).a > 0.5: stip(img, 10 + b, 9 + a, Color(0.35, 0.20, 0.16, 0.45))
	img.blend_rect(vl, Rect2i(0, 0, 24, 24), Vector2i(11, 7))
	for q in [[3, 1], [4, 0], [5, 1], [6, 0]]: stip(img, q[0], q[1], ROOD[2])
	return Art.Plaat.new(img, -23, -19)

## Een los laagje of een hele vlok: laag "hart" of "rand", of "heel" met hart en rand. maat: groot of klein. sneeuw: met een lichtblauw randje. leeg: niets.
static func vlokje(p := {}) -> Art.Plaat:
	if p.get("leeg", false): return Art.Plaat.new(leeg(24, 24), -12, -12)
	var klein: bool = p.get("klein", false)
	var f: Callable = Vlok.klein if klein else Vlok.groot
	var rood: bool = p.get("rood", true)
	var img: Image
	if p.has("hart") and p.has("rand"): img = Vlok.op_elkaar(f.call(p["hart"], rood), f.call(p["rand"], rood))
	else: img = f.call(p.get("hart", p.get("rand", "ster")), rood)
	if p.get("sneeuw", false): img = Vlok.met_rand(img, klein)
	return Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)

# ------------------------------------------------------------------ de mutsen

## Zeven haakjes naast de deur. 0 stil, 1 en 2 ze zwaaien, 3 en 4 het kleintje wipt en kijkt.
static func mutsen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(56, 60)
	var hk := [[8, 25], [18, 20], [28, 15], [38, 10], [13, 41], [24, 35.5], [35, 30]]
	t.st([[3, 27], [44, 6.5]], 4.0, HOUT, {"toon": 1})
	t.st([[8, 43], [41, 26.5]], 4.0, HOUT, {"toon": 1})
	for i in 7:
		var x: float = hk[i][0]
		var y: float = hk[i][1]
		t.stip([[int(x), int(y) - 1], [int(x), int(y)]], KOPER[4])
		if i == 4: t.st([[x, y], [x, y + 4], [x + 2.5, y + 5.5], [x + 4, y + 3]], 1.4, [KOPER[1]], {"toon": 0, "glad": true, "lijn": false}); continue
		var z: float = 0.0 if k in [0, 3, 4] else (1.4 if (i + k) % 2 else -1.4)
		if i == 5:                                                       # het piepkleine mutsje
			var op := 0.0 if k < 3 else (-7.0 if k == 3 else -4.0)
			t.ov(x + z, y + 6 + op, 3.4, 3.8, [PAARS[0], PAARS[0], PAARS[1], PAARS[2]], {"toon": 2})
			t.bk(x - 4 + z, y + 7 + op, x + 4 + z, y + 9.6 + op, LILA, {"rond": 1, "toon": 1})
			t.ov(x + z, y + 1.6 + op, 1.7, 1.6, LILA, {"toon": 1})
			continue
		t.vh([[x - 5.5 + z, y + 10], [x - 4.6 + z * 0.6, y + 4.6], [x, y], [x + 4.6 + z * 0.6, y + 4.6], [x + 5.5 + z, y + 10]], [PAARS[0], PAARS[0], PAARS[1], PAARS[2]] if i % 2 else [PAARS[0], PAARS[1], PAARS[2], PAARS[3]], {"toon": 2})
		t.bk(x - 5.8 + z, y + 9, x + 5.8 + z, y + 12.4, LILA, {"rond": 1.4, "toon": 1})
		t.ov(x + z * 0.4, y + 0.6, 2.4, 2.2, LILA, {"toon": 1})
	brei(t, Rect2i(0, 0, 56, 60))
	var img := t.klaar(true)
	if k in [3, 4]: ogen(img, 22, 41 - (7 if k == 3 else 4), 3)
	return Art.Plaat.new(img, -28, -30)

# ------------------------------------------------------------------ de hangmat

const HM := [[0.0, 2.0], [96.0, 50.0]]           ## de twee einden, in pixels vanaf links boven
const BANEN := [PAARS, WOL, [Palet.GEEL[0], GEEL1, Palet.GEEL[2], Palet.GEEL[3]], WOL, [Palet.ROZE[0], Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]], WOL, [Palet.MINT[0], Palet.MINT[1], Palet.MINT[2], Palet.MINT[3]]]

## Een bed van breiwerk aan de nokbalk, de pennen zitten er nog in. 0 stil, 1 en 2 hij wiegt, 3 .. 5 er rolt een stuk af tot op de vloer.
static func hangmat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var af: int = [0, 0, 0, 40, 100, 146][k]
	var img := leeg(124, 206)
	var zw: float = [0.0, 1.5, -1.5, 0.0, 0.0, 0.0][k]
	var o := Vector2(8, 4)
	for kant in 2:                                                       # de touwen
		var a: Vector2 = o + Vector2(HM[kant][0], HM[kant][1]) + Vector2(0, -6)
		var b: Vector2 = o + Vector2(9 if kant == 0 else 87, HM[0][1] + (4.5 if kant == 0 else 43.5) + 6)
		for f: float in [0.0, 7.0]:
			for i in 25:
				var q := a.lerp(b + Vector2(0, f), i / 24.0).round()
				stip(img, int(q.x), int(q.y), HOUT[0])
				stip(img, int(q.x), int(q.y) + 1, HOUT[4])
	var vol := {}
	for x in range(9, 88):
		var u := (x - 9) / 78.0
		var boven: float = HM[0][1] + 4.0 + x * 0.5 + 7.0 * 4.0 * u * (1.0 - u) + zw * 4.0 * u * (1.0 - u)
		var hoog: float = 6.0 + 8.0 * sqrt(4.0 * u * (1.0 - u) + 0.05)
		var tot: float = boven + hoog
		if af > 0 and x >= 10 and x < 24: tot = boven + hoog + af - 1.0 + (x - 10) * 0.0
		for y in range(int(boven), int(tot) + 1):
			var in_rol := y > boven + hoog
			var b := (floori((y - boven) / 9.0) + 3) % 7 if in_rol else floori(u * 13.0) % 7
			var kl: Array = BANEN[b]
			var c: Color = kl[1]
			if not in_rol and y < boven + 3: c = kl[0]
			if not in_rol and y > boven + hoog - 3: c = kl[2]
			if in_rol and x < 12: c = kl[2]
			vol[Vector2i(x, y)] = _brei(x, y - int(boven), c)
	for q: Vector2i in vol: stip(img, q.x + int(o.x), q.y + int(o.y), vol[q])
	for q: Vector2i in vol:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not vol.has(q + d): stip(img, q.x + d.x + int(o.x), q.y + d.y + int(o.y), (vol[q] as Color) * Color(0.62, 0.55, 0.60))
	var t := Penseel.new(124, 206)
	t.schuif = o
	if af > 0:                                                           # de rol onderaan
		var y := 2.0 + 4 + 9.5 + 15 + af
		t.bk(8, y - 6, 26, y + 4, PAARS if k != 4 else WOL, {"rond": 4, "toon": 1})
		t.ov(25, y - 1, 3.0, 4.6, WOL, {"toon": 2})
		brei(t, Rect2i(0, 0, 124, 206))
	# de pennen, rechts, met een bolletje eraan
	t.st([[80, 68], [94, 46]], 2.2, HOUT, {"toon": 1})
	t.st([[76, 48], [96, 62]], 2.2, HOUT, {"toon": 1})
	t.ov(95, 45, 2.4, 2.4, ROOD, {"toon": 1})
	t.ov(97, 63, 2.4, 2.4, ROOD, {"toon": 1})
	img.blend_rect(t.klaar(true), Rect2i(0, 0, 124, 206), Vector2i.ZERO)
	return Art.Plaat.new(img, 0, 0)

# ------------------------------------------------------------------ de stoel

const TRUI := [Palet.ROZE[1], Color("#EFA0B2"), Palet.ROZE[3]]

## De schommelstoel in een trui met vier mouwen, hij kijkt naar rechts voor. 0 stil, 1 naar achter, 2 naar voren.
static func stoel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r := Rond.new()
	var h: float = [0.0, 0.17, -0.15][k]
	r._T = Transform3D(Basis(Vector3.BACK, h), Vector3(-h * 9.0, 0, 0))
	for z: float in [-6.4, 6.4]:
		var b := [[-13, 4.0], [-9, 2.0], [-4, 1.0], [2, 0.9], [7, 1.8], [11, 3.6]]
		for i in 5: r._staf(Vector3(b[i][0], b[i][1], z), Vector3(b[i + 1][0], b[i + 1][1], z), 0.95, 0.95, HOUT[3], "glij%d" % int(z))
		for x: float in [-5.5, 5.5]:
			r._staf(Vector3(x, 9, z * 0.92), Vector3(x * 1.1, 1.8, z), 0.9, 0.9, HOUT[2], "poot")
			r._staf(Vector3(x, 9.5, z * 0.92), Vector3(x * 1.06, 4.6, z), 2.1, 1.9, TRUI[1], "mouw", 0.5)
			r._bus(Vector3(x * 1.06, 4.3, z), 0.9, 2.3, 2.3, WOL[0], "boord", 0.5)
	r._bol(Vector3(0, 10.0, 0), Vector3(8.6, 2.6, 7.8), TRUI[1], "zit", 1.5)
	r._bol(Vector3(-7.6, 18.0, 0), Vector3(2.8, 10.4, 8.4), TRUI[1], "kop", 1.0, Vector3(0, 0, 0.16))
	for z: float in [-6.6, 6.6]:                                         # de stijlen steken door de trui
		r._staf(Vector3(-8.4, 22, z), Vector3(-10.0, 31.0, z), 1.0, 1.0, HOUT[2], "stijl%d" % int(z))
		r._bol(Vector3(-10.1, 32.0, z), Vector3(1.6, 1.6, 1.6), HOUT[1], "stijl%d" % int(z))
	r._staf(Vector3(-9.3, 27.6, -5.6), Vector3(-9.3, 27.6, 5.6), 1.7, 1.7, WOL[0], "kraag")
	r._bol(Vector3(-4.0, 14.6, 0.6), Vector3(1.8, 4.2, 4.8), VERF[0], "kussen", 0.0, Vector3(0, 0, 0.3))
	var streep := func(q: Vector3, c: Color) -> Color:
		var l: Vector3 = r_inv(h) * q
		var y := l.y if l.y > 12.5 or l.y < 7.0 else l.x + 40.0
		if l.y > 12.5 and fposmod(l.y, 6.0) < 1.7: return WOL[0]
		var s := fposmod((l.z + 40.0) * 1.0, 2.0)
		return c * Color(0.92, 0.92, 0.94) if s < 0.55 or fposmod(y, 1.6) < 0.4 else c
	r.stof["kop"] = streep
	r.stof["zit"] = func(q: Vector3, c: Color) -> Color:
		var l: Vector3 = r_inv(h) * q
		return c * Color(0.92, 0.92, 0.94) if fposmod(l.z + 40.0, 2.0) < 0.55 or fposmod(l.x + 40.0, 1.6) < 0.4 else c
	r.stof["mouw"] = streep
	r.stof["kussen"] = func(q: Vector3, c: Color) -> Color: return VERF[1] if fposmod(q.z + 40.0, 3.0) < 1.2 else c
	r.dof["kop"] = true
	return r.beeld()

static func r_inv(h: float) -> Transform3D: return Transform3D(Basis(Vector3.BACK, h), Vector3(-h * 9.0, 0, 0)).affine_inverse()

static func stoel_vorm(_p := {}) -> Array:
	var v: Array = []
	for x in range(-10, 9): for z in range(-7, 8): v.append({"x": x, "y": 9, "z": z, "k": TRUI[1]})
	for y in range(9, 28): for z in range(-7, 8): v.append({"x": -8, "y": y, "z": z, "k": TRUI[1]})
	for x in [-6, 6]: for z in [-6, 6]: for y in 9: v.append({"x": x, "y": y, "z": z, "k": TRUI[1]})
	return v

# ------------------------------------------------------------------ de kaars en de thee

## Het krukje met sokken.
static func krukje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(50, 44)
	for q in [[9, 32], [41, 32], [25, 39]]:
		t.bk(q[0] - 1.8, 12, q[0] + 1.8, q[1], HOUT, {"toon": 4})
		t.bk(q[0] - 3, q[1] - 9, q[0] + 3, q[1] + 2, [WOL[0], GEEL1, Palet.GEEL[2], Palet.GEEL[3]], {"rond": 2, "toon": 2})
		t.bk(q[0] - 3, q[1] - 6, q[0] + 3, q[1] - 4, [WOL[1]], {"toon": 0, "glad": true, "lijn": false})
	t.ov(25, 13, 21, 9.5, HOUT, {"toon": 4})
	t.ov(25, 10.5, 21, 9.5, HOUT, {"toon": 1})
	t.ring(25, 10.5, 16, 7, 1.0, [HOUT[2]], {"toon": 0, "glad": true, "lijn": false})
	return _plaat(t, -25, -36)

## De kaars in de lantaarn. 0 .. 2 de vlam danst, 3 hij groeit en kijkt trots, 4 en 5 de vlam is een hart. avond: een grotere vlam.
static func kaars(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var groot: bool = p.get("avond", false) or k >= 3
	var t := Penseel.new(40, 56)
	t.ring(20, 10, 6, 7, 1.8, KOPER, {"toon": 2})
	t.bk(9, 47, 31, 52, KOPER, {"rond": 2, "toon": 2})
	t.bk(10, 20, 30, 48, [Color("#FFF7DC"), Color("#FFF1C4"), Color("#FFE9AE")] if not p.get("avond", false) else [Palet.LICHT], {"toon": 1 if not p.get("avond", false) else 0, "glad": true})
	t.bk(16, 37, 24, 47, WOL, {"rond": 1, "toon": 1})
	t.stip([[17, 38], [17, 39], [17, 40], [22, 38], [22, 39]], WIT)
	var dx: float = [0, 1, -1, 0, 0, 0][k]
	if k >= 4:
		var w := 0.0 if k == 4 else 1.0
		for q in [[6.6 + w, Palet.VUUR], [4.6 + w, Palet.LICHT_D]]:
			var m: float = q[0]
			t.vh([[20 - m, 27], [20 - m * 0.55, 27 - m * 0.6], [20, 27 - m * 0.1], [20 + m * 0.55, 27 - m * 0.6], [20 + m, 27], [20, 27 + m * 1.35]], [q[1]], {"toon": 0, "glad": true, "lijn": false})
	else:
		var m := 1.35 if groot else 1.0
		t.vh([[20 - 4 * m, 34], [20 - 3 * m + dx, 29], [20 + dx * 1.6, 35 - 12 * m], [20 + 3 * m + dx, 29], [20 + 4 * m, 34], [20, 37.5]], [Palet.VUUR], {"toon": 0, "glad": true, "lijn": false})
		t.vh([[20 - 2.2 * m, 34], [20 + dx, 35 - 7 * m], [20 + 2.2 * m, 34], [20, 37]], [Color("#FFF6D0") if not p.get("avond", false) else Palet.LICHT_D], {"toon": 0, "glad": true, "lijn": false})
	for x in [10, 30]: t.bk(x - 1.2, 19, x + 1.2, 48, KOPER, {"toon": 2})
	t.vh([[7, 21], [12, 14], [28, 14], [33, 21]], KOPER, {"toon": 2})
	var img := t.klaar(true)
	if k == 3: ogen(img, 17, 40, 4)
	if k >= 4: ogen(img, 17, 40, 4, true)
	return Art.Plaat.new(img, -20, -51)

## Een theepot met een muts, en een kopje.
static func theepot(_p := {}) -> Art.Plaat:
	var t := Penseel.new(48, 34)
	t.ring(29, 19, 6.5, 6, 2.4, WOL, {"toon": 2})
	t.st([[11, 21], [6, 14]], 3.4, WOL, {"toon": 1})
	t.ov(19, 21, 10.5, 8.6, WOL, {"bol": true, "toon": 1})
	t.vh([[8.5, 19], [11, 11], [19, 6], [27, 11], [29.5, 19]], PAARS, {"toon": 1})
	t.verf(Rect2i(6, 4, 26, 16), func(x: int, y: int, c: Color): return _brei(x, y, LILA[0] if y in [13, 14] and c in PAARS else c) if c in PAARS else c)
	t.bk(8, 17, 30, 20, LILA, {"rond": 1, "toon": 1})
	t.ov(19, 5.5, 2.8, 2.6, LILA, {"toon": 1})
	t.ov(40, 28, 7, 3, WOL, {"toon": 2})
	t.ring(44.5, 23, 3, 3, 1.3, WOL, {"toon": 2})
	t.bk(35, 19, 44, 28, WOL, {"rond": 3, "toon": 1})
	t.ov(39.5, 19.6, 4.6, 1.8, [HOUT[3]], {"toon": 0, "glad": true})
	return _plaat(t, -24, -28)

# ------------------------------------------------------------------ het kleed, de draad, het raam

const KR := 25.0

## Een reuzenvlok op de vloer, gehaakt. licht: het hart van zon door de deur. 0 stil, 1 en 2 de rand golft, 3 hij lacht.
static func kleed(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(156, 84)
	var o := Vector2i(78, 42)
	const C := [Color("#FFFBF0"), Color("#F6ECDC"), Color("#DDBE98"), Color("#B8926E"), Color("#CDA67C")]
	var masker := {}
	for y in 80:
		for x in 156:
			var d := Vector2(x + 0.5 - o.x, (y + 0.5 - o.y) * 2.0) / 2.8284          # voxels, zoals je ernaar kijkt
			var a := d.angle() + PI / 6
			var r := d.length()
			var zes := cos(a * 6.0)
			var rand := KR - 2.4 + 2.0 * absf(cos(a * 6.0)) + (0.9 * sin(a * 12.0 + k * PI) if k in [1, 2] else 0.0)
			if r > rand: continue
			var c := -1
			if r > rand - 1.5: c = 0                                         # de schulprand
			elif r > KR - 5.4: c = 1 if fposmod(a / TAU * 48.0, 1.0) < 0.55 else 4
			elif r > KR - 6.8: c = 0
			else:
				var straal := absf(fposmod(a / TAU * 6.0 + 0.5, 1.0) - 0.5) * TAU / 6.0 * r        # afstand tot de dichtste straal
				var tak := absf(absf(fposmod(a / TAU * 6.0 + 0.5, 1.0) - 0.5) * TAU / 6.0 * r - maxf(0.0, r - 10.0) * 0.75)
				var tak2 := absf(straal - maxf(0.0, r - 14.0) * 0.9)
				if straal < 1.5: c = 0
				elif r > 10.0 and tak < 0.9: c = 0
				elif r > 14.0 and tak2 < 0.6: c = 1
				elif r < 5.4 + 1.6 * zes: c = 0
				elif absf(r - (9.0 + 1.0 * zes)) < 1.0: c = 0
				else: c = 4 if (x / 2 + y) % 4 else 2
			if c < 0: continue
			masker[Vector2i(x, y)] = true
			var kl: Color = C[c]
			if c == 0 and (x / 2 + y) % 3 == 0: kl = C[1]
			stip(img, x, y, kl)
	for q: Vector2i in masker:
		if not masker.has(q + Vector2i(0, 1)): stip(img, q.x, q.y + 1, C[3])
	if p.get("licht", false):                                             # een hart van licht
		for y in 30:
			for x in 40:
				var u := (x + 0.5 - 20.0) / 14.5
				var v := (13.0 - y) / 10.5
				var f := pow(u * u + v * v - 1.0, 3.0) - u * u * v * v * v
				var q := Vector2i(x + 13, y + 29)
				if f < 0.0 and masker.has(q): img.set_pixelv(q, img.get_pixelv(q).lerp(Color("#FFD04F"), 0.66))
	if k == 3:
		for y in range(-9, 10):
			for x in range(-17, 18):
				if Vector2(x / 17.0, y / 9.0).length() < 1.0: stip(img, o.x + x, o.y + y, C[0])
		rijen(img, o.x - 9, o.y - 4, [".zzz.........zzz..", "zz.zz.......zz.zz.", "z...z.......z...z."], {"z": OOG})
		rijen(img, o.x - 4, o.y + 1, ["z......z", ".zz..zz.", "...zz..."], {"z": OOG})
		for q in [-14, 11]: rijen(img, o.x + q, o.y, ["ppp", "ppp"], {"p": Palet.ROZE[2]})
	return Art.Plaat.new(img, -o.x, -o.y)

## De rode draad, van onder de deur over het kleed naar de machine (in pixels van het beeld). 0 stil, 1 .. 3 er trekt iemand aan.
static func draad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g: float = [0.0, 3.0, -3.0, 0.0][k]
	var s: float = [0.0, -2.0, 2.0, 3.0][k]
	var img := leeg(124, 80)
	var o := Vector2i(38, 186)
	var punten := [[46, 192], [58, 206], [54, 224], [70, 236 + s], [92, 230 + g], [110, 238 - g], [132, 246 + g], [150, 236 - s], [158, 224]]
	rode_lijn(img, punten.map(func(q): return [q[0] - o.x, q[1] - o.y]))
	return Art.Plaat.new(img, o.x, o.y)

const RM := [48, 84]               ## het midden van het ruitje, in pixels van het beeld
const RR := 12.4

## Zit deze pixel (vanaf het midden) in het glas? Het raam is rond en hangt aan de linker muur, dus op het scherm staat het scheef.
static func in_glas(x: float, y: float, r := RR) -> bool: return Vector2(x / 2.0, (y + x / 2.0) / 2.0).length() < r
static func in_kruis(x: float, y: float) -> bool: return absf(x) < 1.6 or absf(y + x / 2.0) < 1.6

## Alleen de sneeuw achter het glas. 0 .. 5 de lus. hart en rand: jouw vlok zakt langs.
static func raam(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(56, 70)
	var o := Vector2i(28, 35)
	var zet := func(x: int, y: int, c: Color) -> void:
		if in_glas(x + 0.5 - o.x, y + 0.5 - o.y) and not in_kruis(x + 0.5 - o.x, y + 0.5 - o.y): stip(img, x, y, c)
	for i in 26:
		var x := Ruis.heel(i, 1, 9) % 56 + int(sin((k / 6.0 + i * 0.37) * TAU) * 1.4)
		var y := (Ruis.heel(i, 2, 9) % 72 + k * 12 * (1 if i % 3 else 2)) % 72 - 1
		zet.call(x, y, Color.WHITE)
		if i % 3 == 0: for d in [[1, 0], [0, 1], [1, 1]]: zet.call(x + d[0], y + d[1], Color.WHITE)
	if p.has("hart"):
		var vl := Vlok.met_rand(Vlok.op_elkaar(Vlok.groot(p["hart"]), Vlok.groot(p["rand"])))
		for y in 26: for x in 26: if vl.get_pixel(x, y).a > 0.5: zet.call(x + 17, y + 26, vl.get_pixel(x, y))
	return Art.Plaat.new(img, -o.x, -o.y)
