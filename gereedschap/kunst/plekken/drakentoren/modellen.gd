# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op de drakentoren staat, ligt en hangt. Zacht en rond (draak, deken, kussens, kachel, potten) gaat met rond.gd; klein en plat
## (tekening, ridder, kauw, vlokken, draad, klimop) is pixelwerk. `beeld` kiest het bewegingsplaatje; wat welk nummer is staat boven de functie.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Rond := preload("res://plekken/drakentoren/rond.gd")

const OOG := Color("#4A3F47")
const HUID := [Color("#B9E6CF"), Color("#93D2B8"), Color("#72B9A0"), Color("#55978A")]      ## dezelfde draak als in de ruine
const BUIK := Color("#FFF1CC")
const HOUT: Array = Palet.HOUT
const LEVEND := ["draak", "deken", "kauw", "vlokken", "rode_draad", "ridder", "wolkje", "bloemen", "losse_bloem", "nest", "tekening", "draaknaam", "theeplank"]

static func tabel() -> Dictionary:
	return {"nest": nest, "draak": draak, "deken": deken, "lantaarn": lantaarn, "tekening": tekening, "draaknaam": draaknaam, "kauw": kauw, "ridder": ridder, "theeplank": theeplank,
		"kachel": kachel, "bloemen": bloemen, "losse_bloem": losse_bloem, "vlokken": vlokken, "rode_draad": rode_draad, "klimop": klimop, "wolkje": wolkje}

# ------------------------------------------------------------------ klein gereedschap

static func leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Tekent regels letters met de linkerbovenhoek op (x, y).
static func rijen(img: Image, x: int, y: int, r: Array, kl: Dictionary) -> void:
	for j in r.size():
		for i in (r[j] as String).length():
			if kl.has(r[j][i]): stip(img, x + i, y + j, kl[r[j][i]])

## Een lijntje om wat er staat, in de tint van wat het raakt.
static func omlijn(img: Image, tint := Color(0.62, 0.58, 0.68)) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or img.get_pixelv(q).a < 0.5: continue
				var c := img.get_pixelv(q) * tint
				c.a = 1.0
				uit.set_pixel(x, y, c)
				break
	return uit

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

# ------------------------------------------------------------------ bloemen

const BLOEM := {"roze": [Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3]], "geel": [Color("#FFF3C2"), Color("#FDE293"), Palet.GEEL[3]], "lila": [Palet.LILA[1], Palet.LILA[2], Palet.LILA[3]],
	"wit": [Palet.WITHOUT[0], Palet.WITHOUT[1], Palet.LILA[2]], "rood": [Palet.ROOD[0], Palet.ROOD[1], Palet.ROOD[2]], "blauw": [Palet.BLAUW[0], Palet.BLAUW[1], Palet.BLAUW[3]]}
const BLAD := [Palet.MINT[2], Palet.MINT[3], Palet.MINT[4]]              ## het groen van de draak: het verkleurt niet mee met het jaar
const VORM := {
	0: ["h", "h"],
	1: [".aa.", "abba", ".bb."],
	2: [".a.a.", "aabab", ".byb.", "babbc", ".c.c."],
	3: ["..aa...", ".aaab..", "aabybaa", "babyybb", ".bbybb.", ".bb.bc.", "..c.c.."],
	4: ["...aaa...", "..aaaab..", ".aaaaabaa", "aaabyybaa", "aaayyYbab", ".bbbYYbbb", "aabbbbbb.", "abbb.bbc.", ".bb..bcc.", "......c.."],
	5: ["....aaaa....", "...aaaaaa...", ".aaaaaaabaa.", "aaaaaaabaaab", "aaaabyyybaab", "aaabyyyYbabb", ".bbbyyYYbbb.", "aaabbYYbbbbc", "aaabbbbbbbbc", "aabbbaabbbc.", ".bbb.abbcc..", "......bcc..."]}

static func bloem(img: Image, x: int, y: int, maat: int, kleur := "roze") -> void:
	var k: Array = BLOEM[kleur]
	var r: Array = VORM[maat]
	rijen(img, x - (r[0] as String).length() / 2, y - r.size() / 2, r, {"a": k[0], "b": k[1], "c": k[2], "y": Palet.GEEL[2] if kleur != "geel" else Palet.HERFST[2], "Y": Palet.GEEL[3] if kleur != "geel" else Palet.HERFST[3], "h": BLAD[1]})

# ------------------------------------------------------------------ het nest

const KUSSENS := [[-2.6, "roze"], [-1.95, "geel"], [-1.25, "blauw"], [-0.55, "wit"], [0.1, "lila"], [0.75, "rood"], [1.4, "blauw"], [2.05, "roze"], [2.75, "geel"]]

## Een ring van kussens op stro. Hoek 0 = naar rechts achter, met de klok mee over het scherm.
static func nest(_p := {}) -> Art.Plaat:
	var r := Rond.new()
	r._bus(Vector3(0, 1.0, 0), 1.0, 20.0, 19.0, Palet.ZAND[3], "stro", 0.8)
	r._bus(Vector3(0, 2.0, 0), 1.0, 16.0, 15.0, Palet.LILA[2], "bodem", 0.6)
	r.stof["stro"] = func(q: Vector3, k: Color) -> Color:
		var a := atan2(q.z, q.x) * 20.0
		var n := Ruis.punt(floori(a + q.y * 2.0), floori(q.y * 1.3 + a * 0.23), 5)
		return Palet.ZAND[2] if n > 0.62 else (Palet.AARDE[1] if n < 0.20 else k)
	for i in 40:                                                       # sprieten die uitsteken
		var a := TAU * (i + 0.6 * Ruis.punt(i, 1, 3)) / 40.0
		var d := a + 1.1 * (Ruis.punt(i, 2, 3) - 0.35)
		var v := Vector3(cos(a) * 18.6, 1.0 + 1.6 * Ruis.punt(i, 3, 3), sin(a) * 18.6)
		r._staf(v, v + Vector3(cos(d) * 3.2, 1.0 * Ruis.punt(i, 4, 3) - 0.7, sin(d) * 3.2), 0.28, 0.22, Palet.ZAND[2] if i % 3 else Palet.ZAND[4], "stro")
	for i in KUSSENS.size():
		var a: float = KUSSENS[i][0] + PI / 4
		var m := Vector3(cos(a) * 16.2, 4.2, sin(a) * 16.2)
		var g := "kop" if i == 0 else "kussen%d" % i
		_kussen(r, m, -a + 0.12 * (i % 3 - 1), g, BLOEM[KUSSENS[i][1]], i)
	return r.beeld()

## Een kussen: bol in het midden, vier puntjes, en een patroon.
static func _kussen(r: Rond, m: Vector3, draai: float, g: String, rij: Array, nr: int) -> void:
	var t := Transform3D(Basis(Vector3.UP, draai) * Basis(Vector3.BACK, -0.30), m)
	r._T = t
	r._bol(Vector3.ZERO, Vector3(4.6, 3.3, 6.0), rij[1], g, 1.6)
	for x in [-1, 1]: for z in [-1, 1]: r._bol(Vector3(x * 3.3, 0, z * 4.9), Vector3(1.5, 1.2, 1.5), rij[1], g, 2.2)
	r._T = Transform3D.IDENTITY
	var inv := t.affine_inverse()
	r.stof[g] = func(q: Vector3, k: Color) -> Color:
		var l := inv * q
		match nr % 4:
			0: return rij[0] if Vector2(fposmod(l.x + 60.0, 3.4) - 1.7, fposmod(l.z + 60.0 + floorf((l.x + 60.0) / 3.4) * 1.7, 3.4) - 1.7).length() < 0.75 else k
			1: return rij[0] if fposmod(l.z + 60.0, 3.0) < 1.2 else k
			2: return rij[0] if (floori(l.x / 2.2) + floori(l.z / 2.2)) % 2 == 0 else k
		return k

# ------------------------------------------------------------------ de draak

const KOP := Vector3(8.6, 9.4, 6.4)
const KIJK := 0.62                                                      ## zo ver kijkt hij naar ons toe

## Het lijf van de draak in `r`. adem 0..1; wang = bol als hij blaast.
static func _draak(r: Rond, adem: float, wang := 0.0, lach := 0.0) -> void:
	r._bol(Vector3(-3.5, 6.6, -2.5), Vector3(10.0, 7.2 + adem * 0.7, 10.0), HUID[1], "lijf")
	r._bol(Vector3(3.0, 6.0, 1.5), Vector3(7.0, 5.2, 7.4), HUID[1], "lijf", 3.0)
	# de staart komt links achter het lijf vandaan en krult voor hem langs
	var s := [Vector3(-10, 5, 7), Vector3(-7, 4.8, 12.4), Vector3(-3.4, 4.6, 15.6), Vector3(1.0, 4.4, 17.4), Vector3(5.6, 4.3, 18.0), Vector3(9.6, 4.6, 17.4)]
	for i in s.size() - 1: r._staf(s[i], s[i + 1], 3.2 - i * 0.42, 3.2 - (i + 1) * 0.42, HUID[1], "staart", 0.6)
	for i in 9:                                                          # lichte buikringen op de staart
		var q: Vector3 = (s[i / 2] as Vector3).lerp(s[i / 2 + 1], (i % 2) * 0.5)
		if i % 2: r._kleur(q + Vector3(0, 1.4, 0), Vector3(1.0, 2.2, 3.0), HUID[2], "staart")
	r._bol(s[-1] + Vector3(1.4, 1.6, -1.2), Vector3(1.9, 1.9, 1.9), Palet.GEEL[2], "punt")
	r._bol(s[-1] + Vector3(2.8, 0.2, 0.6), Vector3(1.9, 1.9, 1.9), Palet.GEEL[2], "punt")
	r._staf(s[-1] + Vector3(1.9, 0.7, -0.3), s[-1] + Vector3(-0.2, -0.2, 0.2), 1.9, 0.9, Palet.GEEL[2], "punt", 0.4)
	# de kop
	var k := KOP + Vector3(0, adem * 0.5, 0)
	r._T = Rond._stelsel(k, 0.10, KIJK)
	r._bol(Vector3(0, 0, 0), Vector3(6.6, 6.0, 7.2), HUID[1], "kop")
	r._bol(Vector3(4.6, -2.3, 0), Vector3(4.6, 3.2 + wang * 0.3, 5.2 + wang * 0.5), HUID[0], "kop", 1.6)
	for z in [-1, 1]:
		if wang > 0.0: r._bol(Vector3(4.4, -2.0, z * 4.4), Vector3(2.6, 2.4, 2.4) * (0.8 + wang * 0.4), HUID[0], "kop", 1.4)
		r._staf(Vector3(-1.6, 4.6, z * 3.6), Vector3(-3.4, 8.0, z * 4.6), 1.35, 0.7, Palet.GEEL[0], "hoorn")
		r._blad(Vector3(-2.2, 1.4 + lach * 0.8, z * 8.4), Vector3(-0.35, 0.55 + lach * 0.3, z * 1.0), Vector3(0.5, 1.0, 0), Vector3(3.6, 2.4, 0.9), HUID[2], "oor%d" % z)
		r._blad(Vector3(-1.7, 1.3 + lach * 0.8, z * 8.4), Vector3(-0.35, 0.55 + lach * 0.3, z * 1.0), Vector3(0.5, 1.0, 0), Vector3(2.3, 1.3, 0.9), Palet.ROZE[1], "oor%d" % z)
		if z > 0: r._kleur(Vector3(4.6, -1.2, z * 5.4), Vector3(2.4, 1.5, 1.7), Palet.ROZE[1], "kop")
	for q in [[2.6, 5.6, 1.5], [-0.6, 6.2, 1.9], [-3.8, 5.6, 1.7]]: r._blad(Vector3(q[0], q[1], 0), Vector3(-0.35, 1, 0), Vector3(1, 0.3, 0), Vector3(q[2] + 0.5, q[2], 0.8), Palet.ROOD[1], "kam")
	r._wijs("oog-1", Vector3(5.6, 1.5, -3.6))
	r._wijs("oog1", Vector3(5.6, 1.5, 3.6))
	r._wijs("neus-1", Vector3(8.7, -0.9, -1.7))
	r._wijs("neus1", Vector3(8.7, -0.9, 1.7))
	r._wijs("mond", Vector3(8.9, -3.4, 0.0))
	r._T = Transform3D.IDENTITY
	# een voorpootje onder zijn kin
	r._staf(Vector3(9.5, 4.0, 1.0), Vector3(15.0, 5.0, 3.6), 2.0, 1.7, HUID[1], "poot")
	for i in 3: r._bol(Vector3(16.2 - i * 0.5, 4.8, 2.4 + i * 1.3), Vector3(0.8, 0.8, 0.8), BUIK, "poot")

const ADEM := [0.0, 0.5, 1.0, 1.0, 0.6, 0.2]

## 0 .. 5 de lus: snurk, knop, bloem, grote bloem, hij valt, hij ligt. 6 .. 9 hij blaast er een weg. 10 en 11 hij lacht in zijn slaap. 12 een leeg nest.
static func draak(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 12: return _kuil()
	var r := Rond.new()
	var adem: float = ADEM[k] if k < 6 else [1.0, 0.2, 0.0, 0.0, 0.4, 0.8][k - 6]
	var wang: float = 1.0 if k == 6 else 0.0
	var lach := 1.0 if k in [10, 11] else 0.0
	_draak(r, adem, wang, lach)
	var pl := r.beeld()
	var ruim := 46
	var img := leeg(pl.img.get_width() + 2 * ruim, pl.img.get_height() + 2 * ruim)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(ruim, ruim))
	var o := Vector2i(ruim - pl.dx, ruim - pl.dy)
	var punt := func(naam: String) -> Vector2i: return o + r.pix(r._punt[naam])
	# dichte ogen: een boogje met wimpers; lacht hij, dan een boogje omhoog
	for z in [-1, 1]:
		var q: Vector2i = punt.call("oog%d" % z)
		if lach > 0.0: rijen(img, q.x - 3, q.y - 2, ["..zzz..", ".zz.zz.", "zz...zz"], {"z": OOG})
		elif k == 6: rijen(img, q.x - 3, q.y - 1, ["zz...zz", ".zzzzz."], {"z": OOG})
		else: rijen(img, q.x - 3, q.y - 1, ["z.....z", "zz...zz", ".zzzzz.", "z..z..z"] if z > 0 else ["z.....z", "zz...zz", ".zzzzz.", "z..z..z"], {"z": OOG})
	for z in [-1, 1]:
		var q: Vector2i = punt.call("neus%d" % z)
		rijen(img, q.x - 1, q.y, ["zz", "zz"], {"z": HUID[3] if not p.get("gloed", false) else Palet.VUUR})
	var m: Vector2i = punt.call("mond")
	if lach > 0.0: rijen(img, m.x - 7, m.y - 3, ["z............z", "zz..........zz", ".zzzzzzzzzzzz.", "..zrrrrrrrrz..", "...zrrpprrz...", "....zzzzzz...."], {"z": OOG, "r": Palet.ROOD[3], "p": Palet.ROZE[2]})
	elif k in [2, 3]: rijen(img, m.x - 2, m.y - 1, [".zzz.", "zrrrz", ".zzz."], {"z": OOG, "r": Palet.ROOD[3]})
	elif k == 6: rijen(img, m.x - 1, m.y - 1, ["zz", "zz"], {"z": OOG})
	else: rijen(img, m.x - 5, m.y - 2, ["z.........z", ".zz.....zz.", "...zzzzz..."], {"z": OOG})
	_neusbloem(img, punt.call("neus-1") + Vector2i(1, 0), k)
	return samen([[Art.Plaat.new(_knip(img, o)[0], _knip(img, o)[1].x, _knip(img, o)[1].y), 0, 0]])

static func _knip(img: Image, o: Vector2i) -> Array:
	var u := img.get_used_rect()
	return [img.get_region(u), u.position - o]

## De bloem uit zijn neus: een steel vanaf het neusgat, met een bloem eraan.
static func _neusbloem(img: Image, n: Vector2i, k: int) -> void:
	var groei: int = {1: 2, 2: 3, 3: 5, 6: 4, 11: 5}.get(k, 0)
	var los := leeg(img.get_width(), img.get_height())
	if groei > 0:
		var top: Vector2i = n + [Vector2i.ZERO, Vector2i(4, 1), Vector2i(9, -2), Vector2i(14, -5), Vector2i(20, -9), Vector2i(25, -13)][groei]
		for q: Vector2i in baan([[n.x + 1, n.y + 1], [(n.x + top.x) / 2 + 3, (n.y + top.y) / 2 + 3], [top.x, top.y]]):
			stip(los, q.x, q.y, BLAD[1])
			stip(los, q.x, q.y + 1, BLAD[2])
		if groei > 2: rijen(los, (n.x + top.x) / 2 + 4, (n.y + top.y) / 2 + 2, [".aab", "aabb", ".bb."], {"a": BLAD[0], "b": BLAD[1]})
		bloem(los, top.x, top.y, groei)
	var weg: Array = {4: [Vector2i(22, 0), 5], 5: [Vector2i(20, 14), 5], 7: [Vector2i(6, 18), 3], 8: [Vector2i(-18, 40), 4], 9: [Vector2i(-44, 42), 5]}.get(k, [])
	if not weg.is_empty(): bloem(los, n.x + weg[0].x, n.y + weg[0].y, weg[1])
	if k in [7, 8]:
		for i in 3: stip(los, n.x + weg[0].x + 9 + i * 4, n.y + weg[0].y - 9 - i * 5, Palet.WITHOUT[0])
	los = omlijn(los)
	img.blend_rect(los, Rect2i(Vector2i.ZERO, los.get_size()), Vector2i.ZERO)

## Hij is wakker en weg (aflevering 4): in het nest ligt alleen nog een bloem.
static func _kuil() -> Art.Plaat:
	var b := leeg(20, 20)
	bloem(b, 10, 10, 5)
	return Art.Plaat.new(omlijn(b), 6, -2)

# ------------------------------------------------------------------ de deken

const LAP := ["roze", "geel", "blauw", "wit", "lila", "rood"]

static func _lapjes(q: Vector3, m: Vector3) -> Color:
	# lapjes van vier voxels, met een stiksel ertussen; elk lapje een eigen kleur en patroon
	var u := (q.x - m.x) + (q.y - m.y) * 0.10 + 40.0
	var w := (q.z - m.z) + 40.0
	var i := floori(u / 4.6)
	var j := floori(w / 4.6)
	var a := fposmod(u, 4.6)
	var c := fposmod(w, 4.6)
	var nr := Ruis.heel(i, j, 21) % 6
	if nr == Ruis.heel(i - 1, j, 21) % 6 or nr == Ruis.heel(i, j - 1, 21) % 6: nr = (nr + 2) % 6
	var rij: Array = BLOEM[LAP[nr]]
	if a < 0.42 or c < 0.42: return rij[2].lerp(rij[1], 0.35)
	match Ruis.heel(i, j, 33) % 5:
		0: return rij[0] if fposmod(a, 1.7) < 0.75 else rij[1]
		1: return rij[0] if Vector2(a - 2.5, c - 2.5).length() < 1.1 else rij[1]
		2: return rij[0] if (int(a / 1.2) + int(c / 1.2)) % 2 == 0 else rij[1]
	return rij[1]

## 0 .. 5 hij gaat op en neer met de adem van de draak; 6 .. 8 de sok gaat omhoog en wuift; 9 plat in een leeg nest.
static func deken(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r := Rond.new()
	var m := Vector3(-4.6, 6.4, -3.4)
	var adem: float = ADEM[k] if k < 6 else 0.0
	if k == 9:
		m = Vector3(-2, 3.6, -2)
		r._bol(m, Vector3(12.0, 2.2, 12.5), Palet.LILA[1], "kop")
	else:
		_draak(r, adem)
		r._bol(m, Vector3(12.0, 9.2 + adem * 0.9, 13.0), Palet.LILA[1], "deken")
		r._bol(m + Vector3(1.0, -3.6, 3.4), Vector3(12.6, 4.6, 12.4), Palet.LILA[1], "deken", 3.0)
		r.toon = ["deken"]
	r.stof["kop" if k == 9 else "deken"] = func(q: Vector3, _k: Color) -> Color: return _lapjes(q, m)
	var pl := r.beeld()
	# het lapje dat een sok is: gestreept, aan de rand links voor
	var s := leeg(26, 30)
	const SOK := [["....aaaaa...", "....aaaaa...", "....rrrrr...", "....wwwww...", "....rrrrr...", "...wwwwww...", "..rrrrrrr...", ".aarrrrrr...", "aaawwwww....", ".aarrr......"],
		["..aaa.......", ".aaaaww.....", ".aaarrww....", "..rrrwwrr...", "...wwrrww...", "....rrwwr...", "....wwrrw...", "....rrrrr...", "....wwwww...", "....rrrrr..."],
		[".......aaa..", ".....wwaaaa.", "....wwrraaa.", "...rrwwrrr..", "...wwrrww...", "....wwrrr...", "....rrwww...", "....rrrrr...", "....wwwww...", "....rrrrr..."]]
	var stand := 0 if k < 7 or k == 9 else k - 6
	var kl := {"a": Palet.GEEL[2], "r": Palet.ROOD[1], "w": Palet.WITHOUT[0]}
	rijen(s, 6, 8 - (0 if stand == 0 else 3), SOK[stand], kl)
	var bij := Vector2i(-33, -45 + (22 if k == 9 else 0)) + (Vector2i(0, -2) if k == 6 else (Vector2i(1, -7) if stand > 0 else Vector2i.ZERO))
	return samen([[pl, 0, 0], [Art.Plaat.new(omlijn(s), bij.x, bij.y), 0, 0]])

# ------------------------------------------------------------------ de lantaarn

## Een paal met een haak en een lantaarn; `aan` = hij brandt.
static func lantaarn(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var img := leeg(28, 60)
	var kl := {"h": HOUT[3], "H": HOUT[5], "l": HOUT[2], "i": Palet.GROT[2], "I": Palet.GROT[3], "g": Palet.GEEL[1] if not aan else Palet.LICHT, "G": Palet.GEEL[2] if not aan else Palet.LICHT_D,
		"v": Palet.PLEISTER[0] if not aan else Palet.VUUR, "y": Palet.GEEL[3]}
	for y in range(5, 57): rijen(img, 6, y, ["lhhH"], kl)
	rijen(img, 3, 55, [".lhhhhH.", "lhhhhhhH", "HHHHHHHH"], kl)
	rijen(img, 5, 2, ["..yy..............", ".yyyyy............", "..iiiiiiiiiii.....", "...IIIIIIIIIiii...", "...........IIii...", "............Iii..."], kl)
	rijen(img, 11, 8, ["....yy....", "....II....", "...iiii...", "..iiiiII..", ".iiiiiiII.", ".IIIIIIII.", ".igggggGI.", ".iggvvgGI.", ".iggvvgGI.", ".igvvvgGI.", ".iggvvGGI.", ".iIIIIIII.", "..iiiiII..", "...yyyy..."], kl)
	return Art.Plaat.new(omlijn(img), -8, -57)

# ------------------------------------------------------------------ aan de muur

## Schuin langs de ronde muur: elke kolom schuift een stukje.
static func schuin(img: Image, helling: float) -> Image:
	var b := img.get_width()
	var extra := ceili(absf(helling) * b) + 1
	var uit := leeg(b, img.get_height() + extra)
	for x in b:
		var d := roundi(helling * x) if helling > 0.0 else extra - 1 + roundi(helling * x)
		for y in img.get_height(): uit.set_pixel(x, y + d, img.get_pixel(x, y))
	return uit

const REUS := [
	"..............................",
	"....g..g......................",
	"....gggggg............b.......",
	"...ggwkgggg..........bbb......",
	"..gggggggggg.....r....b.......",
	"..gkkkkggggg...orr............",
	"..g....kkggg.orroo............",
	"..ggggggggg.rroyyor.....n.n.n.",
	"...ggggggg.oryyyyorr....nnnnn.",
	"....ggggg....oyyoor.....nnnnn.",
	"....gGGgg......oor......nNnNn.",
	"...ggGGggg..............nnnnn.",
	".pggGGGGggp.............nnnnn.",
	"pppgGGGGgppp............nnkkn.",
	"ppggGGGGggpp............nnkkn.",
	"pggggGGggggp..................",
	"..gggggggggg...gg.............",
	"..ggg..ggggggggggg............",
	"..ggg...ggg.gggg..g...........",
	".............................."]
const KLEINTJE := [
	"..............................", "..............................", "..............................", "...b....................b.....", "..bbb..................bbb....", "...b......g..g..........b.....",
	"..........gggggg..............", ".........ggkggkgg.............", ".........gggggggg...rr........", ".........gpgkkgpg..ryyr.......", "..........gggggg....rr........", ".........ggGGGGgg...G.........",
	"........gggGGGGggg.GG.........", "........g.gGGGGg.gg.G.........", "..........gggggg..............", ".........ggg..ggg.............", "..............................", "...G..G....G...G...G..G..G....", ".GGGGGGGGGGGGGGGGGGGGGGGGGGG..", ".............................."]

## Een kindertekening: een reuzendraak blaast vuur naar een kasteel. 1 en 2: hij beweegt, het vuur ook. 3: zo klein is hij echt.
static func tekening(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(34, 26)
	for y in range(1, 25): for x in range(1, 33): stip(img, x, y, Palet.WITHOUT[0] if Ruis.vlek(x, y, 8.0, 4) < 0.6 else Palet.WITHOUT[1])
	var kl := {"g": Palet.MINT[3], "G": Palet.GRAS[2], "w": Palet.WITHOUT[0], "k": OOG, "r": Palet.ROOD[2], "o": Palet.HERFST[2], "y": Palet.GEEL[2], "p": Palet.LILA[2], "b": Palet.BLAUW[1], "n": Palet.LILA[3], "N": Palet.LILA[4]}
	kl["G"] = Palet.MINT[1]
	var r: Array = (REUS if k < 3 else KLEINTJE).duplicate()
	if k in [1, 2]:                                                      # krassen van krijt die springen
		for j in r.size(): r[j] = ("." + r[j]).left(30) if (j + k) % 3 == 0 and j < 11 else r[j]
	rijen(img, 2, 3, r, kl)
	if k == 2: rijen(img, 20, 8, ["r.o", ".oy", "r.o"], kl)
	img = omlijn(img, Color(0.72, 0.68, 0.74))
	var s := schuin(img, -0.17)
	for q in [[2, 7], [30, 2], [2, 28], [30, 23]]: rijen(s, q[0], q[1], ["rR", "RR"], {"r": Palet.ROOD[1], "R": Palet.ROOD[3]})
	return Art.Plaat.new(s, -17, -13)

## Het kaartje onder de tekening. De streepjes glinsteren (3 beeldjes).
static func draaknaam(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(26, 13)
	for y in range(1, 12): for x in range(1, 25): stip(img, x, y, Palet.GEEL[0] if y < 11 else Palet.GEEL[1])
	for i in 5:
		for x in 3: for y in 2: stip(img, 3 + i * 4 + x, 4 + y + (i % 2), Palet.LILA[4])
	for i in 3: stip(img, 6 + i * 4, 8, Palet.LILA[3])
	img = omlijn(img, Color(0.72, 0.66, 0.70))
	var g: Vector2i = [Vector2i(5, 3), Vector2i(12, 7), Vector2i(20, 4)][k % 3]
	rijen(img, g.x - 1, g.y - 1, [".w.", "www", ".w."], {"w": Color.WHITE})
	var s := schuin(img, -0.17)
	rijen(s, 12, 1, ["rR", "RR"], {"r": Palet.BLAUW[2], "R": Palet.BLAUW[4]})
	return Art.Plaat.new(s, -13, -8)

## De plank onder het raam, met een theepot en een kopje. De ridder zit er los op.
static func theeplank(_p := {}) -> Art.Plaat:
	var img := leeg(46, 34)
	for x in 42:
		var d := roundi(x * 0.24)
		for y in 6: stip(img, 2 + x, 18 + d + y, HOUT[1] if y < 3 else (HOUT[2] if y == 3 else HOUT[4]))
	for q in [[5, 25], [36, 32]]: for y in 5: rijen(img, q[0], q[1] - 1 + y, [["hhhh", "hhh.", "hhh.", "hh..", "h..."][y]], {"h": HOUT[4]})
	rijen(img, 25, 9, [
		"......yy......",
		"....bbbbbb....",
		"b..bbwbbbBB...",
		"bb.bwwbbbbBBB.",
		".bbbbwbbbbB..B",
		".bbbyybyybB..B",
		"..bbbbbbbbBBB.",
		"...bbbbbbBB...",
		"....BBBBBB...."], {"b": Palet.BLAUW[2], "B": Palet.BLAUW[3], "w": Palet.BLAUW[0], "y": Palet.GEEL[1]})
	return Art.Plaat.new(omlijn(img), -23, -20)

const RIDDER := [
	"......r.........",
	".....rrr........",
	"....ssssss......",
	"...ssSSSSss.....",
	"..sssssssssS....",
	"..skkkkkkkkS....",
	"..spkwppkwpS..e.",
	"..sppppppppS.eee",
	"..sspkkkkpSS.eee",
	"...ssppppS...eee",
	"..rbbryybbr...e.",
	".bbbbryyrbbb..e.",
	".pbbyyrryybbpp e",
	".p.byyrryyb.ppe.",
	"....bbyybb....e.",
	"....rr..yy......",
	"....rr..yy......",
	"...kkk..kkk....."]

## De ridder van lapjes, met zijn houten lepel. 1 en 2 hij zwaait met de lepel, 3 hij gaapt, 4 een lege plek op de plank, 5 en 6 hij ligt onder de deken.
static func ridder(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"r": Palet.ROOD[1], "s": Palet.STEEN[1], "S": Palet.STEEN[3], "k": OOG, "w": Color.WHITE, "p": Palet.PLEISTER[1], "b": Palet.BLAUW[2], "y": Palet.GEEL[1], "e": HOUT[2]}
	var img := leeg(26, 28)
	if k in [0, 1, 2, 3]:
		var r: Array = RIDDER.duplicate()
		if k == 3:
			r[6] = "..spppppppppS..."
			r[5] = "..skkpppkkkS...."
			r[8] = "..ssprrrrpSS...."
			r[9] = "...ssrrrrS......"
		var lepel := k != 0
		if lepel: for j in range(6, 15): r[j] = (r[j] as String).left(12 if j != 12 else 12)
		rijen(img, 3, 6, r, kl)
		if k in [1, 2]:
			rijen(img, 15, 8 - (k - 1) * 2, ["....ee", "...eee", "...eee", "...ee.", "..e...", "..e...", ".e....", "pe....", "pp...."] if k == 1 else [".ee...", "eeee..", "eeee..", ".ee...", ".e....", ".e....", ".e....", ".e....", ".pp...", ".pp..."], kl)
		if k == 3: rijen(img, 15, 17, ["pp....", "peeeee", "....ee"], kl)
		return Art.Plaat.new(omlijn(img), -13, -24)
	if k == 4: return Art.Plaat.new(leeg(1, 1), 0, 0)
	# hij ligt onder de deken: alleen zijn helm en zijn lepel steken eruit
	var laag := 1 if k == 6 else 0
	rijen(img, 2, 8 + laag, ["......r.......", ".....rrr......", "....ssssss....", "...ssSSSSss...", "..sssssssssS..", "..skkpppkkkS..", "..sppppppppS..", "..ssppkkppSS.."], kl)
	rijen(img, 17, 10 + laag, ["..ee", ".eee", ".ee.", "e...", "e..."], kl)
	for q in 18:
		var y := 16 + laag + (1 if q in [0, 1, 16, 17] else 0)
		for j in 4 - (1 if q in [0, 17] else 0): stip(img, 1 + q, y + j, [Palet.GEEL[1], Palet.ROZE[1], Palet.BLAUW[1]][q / 4 % 3] if q % 4 else Palet.LILA[2])
	return Art.Plaat.new(omlijn(img), -86, 14)

const KAUW := [
	".....kkkkkk.......",
	"....kkkkkkkkk.....",
	"...kkkkkkksssk....",
	"...kwwkkkssssk....",
	"BBkkwzkkssssskk...",
	".BBkkkkkssssskkkk.",
	"....kkkksssskkkkkk",
	"....kkkkkskkkKKkkk",
	"...kkkkkkkkkkkKKkk",
	"...kkkkkkkkkkkkkkk"]

## De kauw in zijn gat. 0 kijkt, 1 kijkt de andere kant op, 2 snavel open, 3 met een vleugel, 4 en 5 hij slaapt.
static func kauw(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"k": Palet.GROT[4], "K": Palet.GROT[3], "s": Palet.STEEN[3], "w": Color.WHITE, "z": Palet.GROT[5], "t": HOUT[3], "T": HOUT[4], "y": Palet.GEEL[2]}
	var img := leeg(30, 26)
	kl["B"] = Palet.GROT[5]
	kl["k"] = Palet.GROT[3]
	kl["K"] = Palet.GROT[4]
	kl["s"] = Palet.GROT[0]
	var r: Array = KAUW.duplicate()
	if k == 1:
		r[3] = "...kwzkkkssssk...."
		r[4] = "BBkkwwkkssssskk..."
	if k in [2, 3]:
		r[3] = "BB.kwwkkkssssk...."
		r[4] = ".BBkwzkkssssskk..."
		r[5] = ".BBkkkkkssssskkkk."
		r[6] = "BB..kkkksssskkkkkk"
	if k in [4, 5]:
		r[3] = "...kkkkkkssssk...."
		r[4] = "BBkzzzkkssssskk..."
	rijen(img, 5, 7 + (1 if k == 5 else 0), r, kl)
	if k == 3: rijen(img, 18, 1, ["....kk", "..kkkk", ".kkkkK", "kkkkK.", "kkkK..", "kkK...", "kk...."], kl)
	# het randje van zijn nest, met een knoop die glimt
	rijen(img, 3, 17, ["t..tT.....t...T...t.....", ".tttTttTTttttTTttttTttt.", "TttttTTttytttttTTtttTTtt", ".TTttTttyyyttTTtttTTttT.", "...T.tT..y..T...tT..t..."], kl)
	return Art.Plaat.new(omlijn(img), -15, -13)

# ------------------------------------------------------------------ het kacheltje

## 0 koud, 1 en 2 hij bolt op van de adem van de draak, 3 .. 6 er springt mais uit.
static func kachel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r := Rond.new()
	const F := 0.74
	r.groot *= F
	var IJZER: Color = Palet.LILA[4].lerp(Palet.BLAUW[4], 0.45)
	var bol: float = [0.0, 0.5, 1.1, 0.8, 0.4, 0.2, 0.0][k]
	for a in 3:
		var h := a * TAU / 3.0 + 0.55
		r._staf(Vector3(cos(h) * 4.4, 4.4, sin(h) * 4.4), Vector3(cos(h) * 6.4, 0.6, sin(h) * 6.4), 1.1, 1.0, IJZER, "kop")
	r._bus(Vector3(0, 4.6, 0), 0.8, 6.6, 7.0, IJZER, "rand1", 0.6)
	r._bol(Vector3(0, 10.4, 0), Vector3(7.0 + bol, 6.6, 7.0 + bol), IJZER, "buik")
	r._bus(Vector3(0, 10.4, 0), 5.2, 5.6, 5.0, IJZER, "buik", 1.0)
	r._bus(Vector3(0, 16.6, 0), 0.8, 6.8, 6.6, IJZER, "rand2", 0.6)
	var lid := 2.2 if k in [3, 4] else (1.0 if k == 5 else 0.0)
	r._bus(Vector3(0, 18.0 + lid, 0), 0.7, 5.0, 4.4, Palet.GEEL[3], "lid", 0.6)
	r._bol(Vector3(0, 19.8 + lid, 0), Vector3(1.2, 1.2, 1.2), Palet.GEEL[2], "knop")
	r._bus(Vector3(-4.4, 27.0, -4.4), 11.0, 2.3, 2.3, IJZER, "pijp", 0.5)
	r._bus(Vector3(-4.4, 24.0, -4.4), 0.8, 2.9, 2.9, Palet.GEEL[3], "ring", 0.5)
	r._bus(Vector3(-4.4, 39.6, -4.4), 1.3, 4.2, 1.2, IJZER, "hoedje", 0.5)
	var pl := r.beeld()
	# het deurtje kijkt naar ons: een luikje met drie gleufjes en een gouden knop
	var d := leeg(20, 18)
	rijen(d, 2, 2, [".yyyyyyyyy.", "yaaaaaaaaay", "yaAAAAAAAay", "yaddAddAAay", "yaddAddAAyy", "yaAAAAAAAay", ".yyyyyyyyy."],
		{"y": Palet.GEEL[3], "a": IJZER.lerp(Color.WHITE, 0.16), "A": IJZER, "d": Palet.GROT[4]})
	var lijst: Array = [[pl, 0, 0], [Art.Plaat.new(d, -7, -20), 0, 0]]
	if k in [1, 2]:                                                         # een pufje bij het deurtje
		var w := leeg(26, 16)
		for q in ([[8, 9, 3.0], [13, 7, 2.2]] if k == 1 else [[6, 9, 3.6], [13, 6, 3.2], [19, 4, 2.0]]): _wolkbol(w, q[0], q[1], q[2])
		lijst.append([Art.Plaat.new(omlijn(w, Color(0.80, 0.78, 0.88)), -29, -28), 0, 0])
	if k >= 3:                                                              # popmais
		var w := leeg(64, 60)
		for q in [[[30, 34], [36, 30], [27, 29]], [[22, 24], [32, 16], [42, 26], [48, 34], [28, 32]], [[14, 34], [24, 12], [40, 10], [52, 30], [34, 24], [10, 48]], [[8, 52], [18, 50], [30, 33], [36, 33], [50, 54], [13, 55]]][k - 3]:
			rijen(w, roundi(q[0] * F), roundi(q[1] * F), [".ww.", "wwwy", "wyww", ".wWw"], {"w": Palet.WITHOUT[0], "W": Palet.WITHOUT[2], "y": Palet.GEEL[1]})
		lijst.append([Art.Plaat.new(omlijn(w), -26, -52 + (11 if k == 6 else 0)), 0, 0])
	return samen(lijst)

static func _wolkbol(img: Image, x: float, y: float, r: float) -> void:
	for j in range(floori(y - r), ceili(y + r) + 1):
		for i in range(floori(x - r), ceili(x + r) + 1):
			var d := Vector2(i - x, (j - y) * 1.1)
			if d.length() <= r: stip(img, i, j, Color.WHITE if d.x - d.y > -r * 0.4 else Palet.SNEEUW[2])

# ------------------------------------------------------------------ wat hij snurkte

## Drie potten vol. 1 en 2 wiegen, 3 en 4 ze steken hun kop naar voren om te ruiken.
static func bloemen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r := Rond.new()
	for q in [[-6.0, -3.0, 4.2, 7.0, Palet.DAKPAN[2], "kop"], [4.6, -4.0, 3.5, 5.6, Palet.BLAUW[2], "pot2"], [0.0, 6.4, 3.2, 4.8, Palet.GEEL[2], "pot3"]]:
		var h: float = q[3]
		r._bus(Vector3(q[0], h * 0.5, q[1]), h * 0.5, q[2] * 0.72, q[2], q[4], q[5], 0.6)
		r._bus(Vector3(q[0], h, q[1]), 0.8, q[2] * 1.14, q[2] * 1.14, q[4].lerp(Color.WHITE, 0.18), q[5], 0.5)
		r._bus(Vector3(q[0], h + 0.7, q[1]), 0.3, q[2] * 0.86, q[2] * 0.86, Palet.AARDE[4], "aarde" + q[5], 0.2)
	r.stof["pot2"] = func(q: Vector3, c: Color) -> Color: return Palet.BLAUW[0] if q.y > 2.0 and q.y < 3.2 else c
	r.stof["pot3"] = func(q: Vector3, c: Color) -> Color: return Palet.WITHOUT[0] if fposmod(atan2(q.z - 6.4, q.x) * 3.2, 2.0) < 0.9 and q.y < 4.2 else c
	var pl := r.beeld()
	var img := leeg(84, 84)
	var o := Vector2i(42, 66)
	var wieg: int = [0, -2, 2, 0, 0][k]
	for t in [[-4, -26, -7, -48, 5, "roze"], [-8, -24, -20, -38, 4, "lila"], [-3, -24, 5, -37, 4, "geel"], [17, -15, 17, -33, 4, "rood"], [18, -14, 26, -25, 3, "wit"], [-13, -5, -15, -20, 4, "blauw"], [-11, -5, -4, -14, 3, "roze"]]:
		var dx := roundi(wieg * absf(t[3] - t[1]) / 12.0)
		var dy := (4 if k == 3 else 2) if k >= 3 else 0
		if k >= 3: dx = -3 if k == 3 else -5
		for q: Vector2i in baan([[t[0], t[1]], [(t[0] + t[2]) / 2 + dx / 3, (t[1] + t[3]) / 2], [t[2] + dx, t[3] + dy]]):
			stip(img, o.x + q.x, o.y + q.y, BLAD[1])
			stip(img, o.x + q.x + 1, o.y + q.y, BLAD[2])
		var h := Vector2i((t[0] * 2 + t[2]) / 3 + dx / 3, (t[1] * 2 + t[3]) / 3) + o
		rijen(img, h.x + 1, h.y - 2, [".aa.", "aabb", "bbb."], {"a": BLAD[0], "b": BLAD[1]})
		rijen(img, h.x - 4, h.y, [".aa.", "aabb", ".bbb"], {"a": BLAD[0], "b": BLAD[1]})
		bloem(img, o.x + t[2] + dx, o.y + t[3] + dy, t[4], t[5])
	return samen([[pl, 0, 0], [Art.Plaat.new(omlijn(img), -o.x, -o.y), 0, 0]])

## Een bloem die op de vloer ligt, met een steeltje. p: kleur, maat (2 .. 4), om (naar links).
static func losse_bloem(p := {}) -> Art.Plaat:
	var img := leeg(24, 14)
	for i in 9: rijen(img, 9 + i, 7 + i / 3, ["a", "b"], {"a": BLAD[1], "b": BLAD[2]})
	rijen(img, 13, 5, [".aa", "aab"], {"a": BLAD[0], "b": BLAD[1]})
	bloem(img, 7, 7, p.get("maat", 3), p.get("kleur", "roze"))
	if p.get("om", false): img.flip_x()
	return Art.Plaat.new(omlijn(img), -12, -8)

# ------------------------------------------------------------------ in de lucht

const VLOK := [["...b...", ".b.w.b.", "..www..", "bwwwwwb", "..www..", ".b.w.b.", "...b..."],
	["..b..", ".bwb.", "bwwwb", ".bwb.", "..b.."],
	["....b....", ".b..w..b.", "..w.w.w..", "...www...", "bwwwwwwwb", "...www...", "..w.w.w..", ".b..w..b.", "....b...."]]
const HANG := [[-22, -10, 2], [-6, -22, 1], [10, -14, 2], [24, -24, 0], [-12, 6, 0], [6, 4, 1], [22, 0, 2], [-28, -26, 1]]

## 0 .. 3 ze hangen en deinen haast niet; 4 ze gaan in twee rijtjes, 5 ze staan, 6 de linker rij zegt iets, 7 de rechter.
static func vlokken(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := leeg(76, 60)
	for i in HANG.size():
		var q: Array = HANG[i]
		var hier := Vector2(q[0], q[1] + [0, 1, 0, -1][(k + i) % 4] if k < 4 else q[1])
		if k >= 4:                                                    # twee rijtjes van vier
			var links: bool = i in [0, 1, 4, 7]
			var doel := Vector2(-16 if links else 16, -28 + [0, 1, 0, 1, 2, 2, 3, 3][i] * 11)
			if (k == 6 and links) or (k == 7 and not links): doel += Vector2(-4 if links else 4, -2)
			hier = hier.lerp(doel, 0.5 if k == 4 else 1.0)
		var v: Array = VLOK[q[2]]
		rijen(img, 38 + roundi(hier.x) - (v[0] as String).length() / 2, 36 + roundi(hier.y) - v.size() / 2, v, {"w": Color.WHITE, "b": Palet.SNEEUW[2]})
	return Art.Plaat.new(omlijn(img, Color(0.70, 0.76, 0.90)), -38, -36)

## Een pluk wolk die langzaam schuift, 8 beeldjes: die van de ruine, in de kleur van het wolkendek.
static func wolkje(p := {}) -> Art.Plaat:
	var pl: Art.Plaat = load("res://plekken/ruine/modellen.gd").wolkje(p)
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a > 0.5: pl.img.set_pixel(x, y, Color("#F8F8FB") if c.b > 0.95 else (Color("#EDEEF4") if c.b > 0.895 else Color("#DCE1EC")))
	return pl

## De rode draad (in pixels van het beeld, vanaf (82, 170)): de trap op, over de vloer, langs de muur omhoog, een slag om de kanteel en weg naar de berg.
## 0 .. 3 hij wiegt, 4 strak, 5 slap, 6 een ruk.
static func rode_draad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var w: float = [0.0, 0.8, 0.0, -0.8, 0.0, 2.6, -2.4][k]
	var strak := 1.0 if k in [4, 6] else 0.0
	var img := leeg(120, 160)
	var o := Vector2i(82 - 60, 170 - 80)
	var weg := [[40, 238], [48, 230], [58, 231 + w], [68, 226 - strak * 4], [70, 217 - w * 2], [78, 211 + strak * 3], [90, 207 + w * 2 - strak * 6], [97, 196], [100, 184], [101 - w * 0.6, 166], [100 + w, 146], [100, 128], [98, 116]]
	var om := [[89, 114], [98, 115.5], [109, 114]]
	var los := [[89, 111], [98, 112.5], [109, 111]]
	var uit := [[89, 112], [85, 115 + w * 0.5], [82, 121 + w], [81, 129]]
	for lijn in [weg, om, los, uit]:
		var b := baan(lijn)
		for q: Vector2i in b: stip(img, q.x - o.x, q.y - o.y + 1, Palet.ROOD[4])
		for i in b.size(): stip(img, b[i].x - o.x, b[i].y - o.y, Palet.ROOD[2] if i % 7 else Palet.ROOD[0])
	# een strik op de kanteel
	var s := Vector2i(98 - o.x, 113 - o.y)
	rijen(img, s.x - 6, s.y - 3 + (1 if k == 6 else 0), [".rr.....rr..", "r..rr.rr..r.", "r....R....r.", ".rrrrRrrrr..", "....r.r.....", "...r...r....", "...r....r..."], {"r": Palet.ROOD[2], "R": Palet.ROOD[4]})
	return Art.Plaat.new(img, -60, -80)

# ------------------------------------------------------------------ klimop

## Klimop op de muren, in pixels van het beeld (voetpunt (135, 180)). `top` = per kolom de bovenkant van de muur achter, `rand` = die van de rand vooraan.
## De kleur komt van het jaargetijde. Waar het groeit: hoger getal = dichter.
static func _groei(x: float, y: float, top: Array, rand: Array) -> float:
	var g := 0.0
	var t: float = top[clampi(int(x), 0, 269)]
	if y > t - 5.0 and y < 214.0:
		g = maxf(g, 0.95 - x / 40.0 - maxf(0.0, y - 178.0) / 60.0)                                 # links, tegen de hoek
		g = maxf(g, 0.95 - (269.0 - x) / 34.0)                                                     # rechts
		g = maxf(g, 0.86 - Vector2((x - 231.0) / 26.0, (y - 66.0) / 15.0).length() * 0.55)         # boven de spitsboog
		g = maxf(g, 0.74 - Vector2((x - 60.0) / 22.0, (y - 128.0) / 9.0).length() * 0.5)           # een pluk op de lage muur
		g = maxf(g, 0.72 - Vector2((x - 163.0) / 14.0, (y - 128.0) / 9.0).length() * 0.5)
		if Vector2(x - 250.0, (y - 101.0) * 1.1).length() < 17.0: g = 0.0                          # hier woont de kauw
	var r: float = rand[clampi(int(x), 0, 269)]
	if y > r + 1.0:
		var uit := absf(x - 135.0) / 135.0
		g = maxf(g, 0.30 + 0.62 * uit - (y - r) / 46.0)
	return g

static func klimop(p := {}) -> Art.Plaat:
	var img := leeg(278, 366)
	var top: Array = p["top"]
	var rand: Array = p["rand"]
	var bladen: Array = []
	for j in 122:
		for i in 92:
			var x := i * 3.0 + 2.8 * Ruis.punt(i, j, 3) - 2.0
			var y := j * 3.0 + 2.8 * Ruis.punt(i, j, 4)
			var g := _groei(x, y, top, rand)
			if g <= 0.0 or g < 0.24 + 0.62 * Ruis.wolk(x, y * 0.7, 17.0, 6): continue
			bladen.append([int(x) + 4, int(y) + 4, Ruis.punt(i, j, 5) * 0.6 + 0.4 * (1.0 - Ruis.vlek(x, y, 12.0, 8))])
	for q in bladen: rijen(img, q[0] - 2, q[1], ["aaaaa", ".aaa.", "..a.."], {"a": Palet.LOOF[5]})        # eerst de donkere onderkant
	for q in bladen:
		var i := 1 + int(q[2] * 3.6)
		var vorm: Array = [["aa.ab", "aaabb", ".abb.", "..b.."], [".aa..", "aaab.", "aabb.", ".b..."], ["a.a", "aab", ".b."]][int(q[2] * 90.0) % 3]
		rijen(img, q[0] - 2, q[1] - 2, vorm, {"a": Palet.LOOF[clampi(i, 1, 4)], "b": Palet.LOOF[clampi(i + 1, 1, 5)]})
	return Art.Plaat.new(omlijn(img, Color(0.74, 0.74, 0.80)), -139, -184)
