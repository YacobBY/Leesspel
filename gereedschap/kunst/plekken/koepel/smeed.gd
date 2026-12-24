# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Gladde dingen van koper en hout: buizen, kegels, bollen, blokken en platte schijven (tandwielen) onder elke hoek, per pixel getekend. Voxels worden bij een schuine
## buis een trap; dit niet. Zelfde kijkhoek, zelfde licht (van rechtsboven) en zelfde rand als kern/art.gd. Een maat = een voxel, het voetpunt is (0, 0, 0).
##   var s := Smeed.new(); s.buis(a, b, ra, rb, RIJ); s.bol(c, Vector3(4, 4, 4), RIJ); s.schijf(c, n, 9, 2, func(u, v): return RIJ of null); return s.plaat()
## Een rij loopt van licht naar donker. In plaats van een rij mag een functie: buis (langs 0..1, hoek) en schijf (u, v); null = daar zit een gat.
## `deel` = naam voor wat er hierna bij komt; plaat(["glas"]) tekent alleen dat deel, met de rest er onzichtbaar voor of achter.
const Art := preload("res://kern/art.gd")
const ISO := Vector3(1, 1, 1)
var deel := ""
var glans := true
var zon := Vector3(0.42, 0.56, -0.14)      ## waar het licht vandaan komt, en hoe hard
var gloed := 0.34                          ## licht dat er altijd is
var _v: Array = []

func buis(a: Vector3, b: Vector3, ra: float, rb: float, kl, op := {}) -> void: _v.append({"s": 0, "a": a, "b": b, "ra": ra, "rb": rb, "k": kl, "deel": deel, "glans": glans, "kap": op.get("kap"), "vlak": op.get("vlak", 0.0)})
func bol(c: Vector3, r: Vector3, kl, op := {}) -> void: _v.append({"s": 1, "a": c, "r": r, "k": kl, "deel": deel, "glans": glans, "vlak": op.get("vlak", 0.0)})
func blok(a: Vector3, m: Vector3, kl) -> void: _v.append({"s": 2, "a": a, "b": a + m, "k": kl, "deel": deel, "glans": glans, "vlak": 0.0})
func schijf(c: Vector3, n: Vector3, r: float, dik: float, kl, op := {}) -> void: _v.append({"s": 3, "a": c, "n": n.normalized(), "r": r, "dik": dik, "k": kl, "deel": deel, "glans": glans, "vlak": op.get("vlak", 0.0)})
## Een touw of draad: een dunne buis met streepjes.
func touw(a: Vector3, b: Vector3, r := 0.8, kl: Array = [Color("#F8E4BD"), Color("#E2C290"), Color("#B18C69")], bocht := 0.0) -> void:
	var n := maxi(2, int(a.distance_to(b) / 5.0)) if bocht != 0.0 else 1
	var vorig := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var q := a.lerp(b, t) - Vector3(0, sin(t * PI) * bocht, 0)
		var lang := vorig.distance_to(q)
		buis(vorig, q, r, r, func(s: float, _h: float) -> Array: return kl if int(s * lang) % 3 else kl.slice(1))
		vorig = q

static func px(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * 2.0, q.x + q.z - 2.0 * q.y)

var _t: PackedFloat32Array
var _k: PackedInt32Array
var _w: PackedInt32Array
var _b := 0
var _x0 := 0
var _y0 := 0

func _kader(q: Dictionary) -> Rect2:
	var r: float
	match int(q.s):
		0:
			r = maxf(q.ra, q.rb) * 2.9 + 1.0
			return Rect2(px(q.a), Vector2.ZERO).expand(px(q.b)).grow(r)
		1:
			r = maxf(q.r.x, maxf(q.r.y, q.r.z)) * 2.9 + 1.0
			return Rect2(px(q.a), Vector2.ZERO).grow(r)
		2:
			var u := Rect2(px(q.a), Vector2.ZERO)
			for i in 8: u = u.expand(px(Vector3(q.b.x if i & 1 else q.a.x, q.b.y if i & 2 else q.a.y, q.b.z if i & 4 else q.a.z)))
			return u.grow(1.0)
	r = q.r * 2.9 + q.dik * 3.0 + 1.0
	return Rect2(px(q.a), Vector2.ZERO).grow(r)

func plaat(toon: Array = [], rand := true) -> Art.Plaat:
	var al := Rect2()
	for i in _v.size(): al = _kader(_v[i]) if i == 0 else al.merge(_kader(_v[i]))
	_x0 = floori(al.position.x) - 2
	_y0 = floori(al.position.y) - 2
	_b = ceili(al.size.x) + 5
	var h := ceili(al.size.y) + 5
	_t = PackedFloat32Array(); _t.resize(_b * h); _t.fill(-1e9)
	_k = PackedInt32Array(); _k.resize(_b * h); _k.fill(-1)
	_w = PackedInt32Array(); _w.resize(_b * h); _w.fill(-1)
	for i in _v.size(): _teken(i, _v[i])
	var uit := PackedInt32Array(); uit.resize(_b * h); uit.fill(-1)
	for y in range(1, h - 1):
		for x in range(1, _b - 1):
			var i := y * _b + x
			if _k[i] < 0 or not toon.is_empty() and not _v[_w[i]].deel in toon: continue
			var c := _k[i]
			for d: int in [1, -1, _b, -_b]:                          # waar iets anders ervoor langs gaat: een zacht lijntje
				if _k[i + d] >= 0 and _w[i + d] != _w[i] and _t[i + d] - _t[i] > 1.6:
					c = Art._donker(c, 0.66)
					break
			uit[i] = c
	var soort := PackedByteArray(); soort.resize(_b * h)
	var img := Art.naar_beeld(uit, soort, _b, h, rand)
	var r := img.get_used_rect()
	if r.size.x == 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(r), _x0 + r.position.x, _y0 + r.position.y)

func _teken(nr: int, q: Dictionary) -> void:
	var r := _kader(q)
	var vast: bool = q.k is Array
	for y in range(floori(r.position.y), ceili(r.end.y) + 1):
		for x in range(floori(r.position.x), ceili(r.end.x) + 1):
			var u := (x + 0.5) / 2.0
			var v := y + 0.5
			var p := Vector3((v + u) / 2.0, 0.0, (v - u) / 2.0)
			var i := (y - _y0) * _b + x - _x0
			match int(q.s):
				0: _buis(nr, q, p, i, x, y, vast)
				1: _bol(nr, q, p, i, x, y, vast)
				2: _blok(nr, q, p, i, x, y)
				3: _schijf(nr, q, p, i, x, y, vast)

func _verf(nr: int, i: int, x: int, y: int, t: float, n: Vector3, rij, q: Dictionary, donker := 0.0, vlakke := false) -> void:
	if t <= _t[i] or rij == null: return
	_t[i] = t
	_w[i] = nr
	var l: float = gloed + n.dot(zon) - donker
	if q.vlak > 0.0: l = lerpf(l, 0.75, q.vlak)
	var f: float = (1.0 - clampf(l, 0.0, 0.999)) * rij.size()
	var k := int(f)
	if f - k > (0.5 if vlakke else 0.78 if (x + y) % 2 else 0.5): k += 1          # een plat vlak krijgt een tint, een ronding loopt over
	k = clampi(k, 0, rij.size() - 1)
	_k[i] = Art.rgb(rij[k])
	if q.glans and l > 1.04: _k[i] = Art.rgb((rij[0] as Color).lerp(Color.WHITE, 0.5))

func _buis(nr: int, q: Dictionary, p: Vector3, i: int, x: int, y: int, vast: bool) -> void:
	var as_: Vector3 = q.b - q.a
	var lang := as_.length()
	var d := as_ / lang
	var m: Vector3 = p - q.a
	var sd := ISO.dot(d)
	var s0 := m.dot(d)
	var g: float = (q.rb - q.ra) / lang
	var e := ISO - d * sd
	var f := m - d * s0
	var r0: float = q.ra + g * s0
	var a := e.dot(e) - g * g * sd * sd
	var bb := f.dot(e) - g * sd * r0
	var c := f.dot(f) - r0 * r0
	var disc := bb * bb - a * c
	if absf(a) > 1e-6 and disc >= 0.0:
		var w := sqrt(disc)
		for t: float in [(-bb + w) / a, (-bb - w) / a]:
			var s := s0 + t * sd
			if s < 0.0 or s > lang or r0 + g * t * sd < 0.0: continue
			var n := (f + e * t).normalized()
			var rij = q.k
			if not vast:
				var zij := Vector3.UP.cross(d).normalized() if absf(d.y) < 0.99 else Vector3.RIGHT
				rij = q.k.call(s / lang, atan2(n.dot(d.cross(zij)), n.dot(zij)))
				if rij == null: continue
			_verf(nr, i, x, y, t, (n - d * g).normalized(), rij, q)
			break
	if absf(sd) < 1e-6: return
	for eind in 2:                                                      # de twee kanten
		var n := d if eind else -d
		if n.dot(ISO) <= 0.0: continue
		var t := ((lang if eind else 0.0) - s0) / sd
		var z := (f + e * t).length()
		var r: float = q.rb if eind else q.ra
		if z > r: continue
		var rij = q.k
		if q.kap != null: rij = q.kap.call(z / r, eind, f + e * t) if q.kap is Callable else q.kap
		elif not vast: rij = q.k.call(float(eind), 0.0)
		_verf(nr, i, x, y, t, n, rij, q, 0.0, true)

func _bol(nr: int, q: Dictionary, p: Vector3, i: int, x: int, y: int, vast: bool) -> void:
	var r: Vector3 = q.r
	var m: Vector3 = (p - q.a) / r
	var e := ISO / r
	var a := e.dot(e)
	var bb := m.dot(e)
	var disc := bb * bb - a * (m.dot(m) - 1.0)
	if disc < 0.0: return
	var t := (-bb + sqrt(disc)) / a
	var w := m + e * t
	_verf(nr, i, x, y, t, (w / r).normalized(), q.k if vast else q.k.call(w), q)

func _blok(nr: int, q: Dictionary, p: Vector3, i: int, x: int, y: int) -> void:
	var beste := 1e9
	var laag := -1e9
	var n := Vector3.UP
	for k in 3:
		var hi: float = q.b[k] - p[k]
		if hi < beste:
			beste = hi
			n = [Vector3.RIGHT, Vector3.UP, Vector3.BACK][k]
		laag = maxf(laag, q.a[k] - p[k])
	if beste > laag: _verf(nr, i, x, y, beste, n, q.k, q, 0.0, true)

func _schijf(nr: int, q: Dictionary, p: Vector3, i: int, x: int, y: int, vast: bool) -> void:
	var n: Vector3 = q.n
	var nd := n.dot(ISO)
	if absf(nd) < 0.02: return
	if nd < 0.0:
		n = -n
		nd = -nd
	var zij := Vector3.UP.cross(q.n).normalized() if absf(n.y) < 0.99 else Vector3.RIGHT
	var op: Vector3 = q.n.cross(zij)
	var lagen := maxi(1, ceili(q.dik * 1.6))
	for l in lagen + 1:
		var c: Vector3 = q.a + n * (q.dik * (0.5 - float(l) / lagen))
		var t := (c - p).dot(n) / nd
		var w := p + ISO * t - c
		if w.length() > q.r: continue
		var rij = q.k if vast else q.k.call(w.dot(zij), w.dot(op))
		if rij == null: continue
		_verf(nr, i, x, y, t, n if l == 0 else (w.normalized() * 0.8 + n * 0.2), rij, q, 0.0 if l == 0 else 0.12, true)
		return

## Voor schijf(): een tandwiel met `tanden`, een ring, spaken en een naaf. draai in radialen.
static func tandwiel(r: float, tanden: int, spaken: int, draai: float, rij: Array, naaf: Array) -> Callable:
	return func(u: float, v: float):
		var z := Vector2(u, v).length()
		var a := atan2(v, u) + draai
		if z > r * (1.0 if cos(a * tanden) > -0.1 else 0.82): return null
		if z < r * 0.22: return naaf
		if z > r * 0.29 and z < r * 0.69 and absf(sin(wrapf(a, -PI / spaken, PI / spaken))) * z > r * 0.085: return null
		return rij
