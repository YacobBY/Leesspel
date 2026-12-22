# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Sporen, plat op de grond en half doorzichtig, dus goed op gras, zand en sneeuw. In de atlas heten ze spoor/<soort>/<richting>:
## 0..3 zoals de dieren kijken (0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder), 4 omlaag, 5 naar rechts, 6 omhoog, 7 naar links.
## Een stukje is twee stappen lang: leg het volgende stukje LANG voxels verder. Het voetpunt is het midden.
## Vast in een plek: zet in modellen.gd   "spoor": func(p := {}): return preload("res://tas/sporen.gd").maak("poot", p.get("richting", 0), Palet.AARDE[1])
## en in plek.gd   zet("spoor", x, z, {"ver": true, "p": {"richting": 3}}).
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const LANG := 12
const SOORTEN := ["poot", "zwempoot", "kangoeroe", "konijn", "muis", "vogel", "nat", "wiel", "kar"]
const KRUIMELS := 3
const RICHTING := [Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0), Vector2(0, 1), Vector2(0.7071, 0.7071), Vector2(0.7071, -0.7071), Vector2(-0.7071, -0.7071), Vector2(-0.7071, 0.7071)]

static func alle() -> Dictionary:
	var uit := {}
	for s in SOORTEN:
		for r in 8: uit["spoor/%s/%d" % [s, r]] = maak(s, r)
	for i in KRUIMELS: uit["spoor/kruimels/%d" % i] = kruimels(i)
	return uit

static func _ov(q: Vector2, x: float, y: float, rx: float, ry: float) -> bool:
	return Vector2((q.x - x) / rx, (q.y - y) / ry).length() <= 1.0

## Een afdruk; q.x = naar voren, q.y = opzij, in voxels. Geeft 0 (niets), 1 of 2 (lichter).
static func _afdruk(s: String, q: Vector2) -> int:
	match s:
		"poot":
			return int(_ov(q, -0.9, 0, 1.1, 1.35) or _ov(q, 0.55, -1.75, 0.6, 0.5) or _ov(q, 1.65, -0.65, 0.62, 0.46) or _ov(q, 1.65, 0.65, 0.62, 0.46) or _ov(q, 0.55, 1.75, 0.6, 0.5))
		"zwempoot":
			var h := absf(q.y) / maxf(0.01, q.x + 2.2)
			if q.x < -2.2 or q.x > 2.2 - 1.0 * absf(sin(q.y * 1.75)) or h > 0.66: return 0
			return 1 if absf(q.y) < 0.35 or h > 0.44 else 2
		"muis":
			return int(_ov(q, 0, 0, 0.7, 0.6) or _ov(q, 1.0, -0.7, 0.4, 0.4) or _ov(q, 1.2, 0, 0.4, 0.4) or _ov(q, 1.0, 0.7, 0.4, 0.4))
		"vogel":
			for h in [-0.6, 0.0, 0.6]:
				if q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(-0.4, 0), Vector2(-0.4, 0) + Vector2(cos(h), sin(h)) * 2.2)) < 0.36: return 1
			return int(q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(-1.6, 0), Vector2(-0.4, 0))) < 0.36)
		"nat":
			if _ov(q, -0.2, 0.25, 0.7, 0.5) or _ov(q, -0.9, -0.5, 0.35, 0.35): return 2
			return int(_ov(q, -0.5, 0, 1.6, 1.7) or _ov(q, 1.4, -1.3, 0.7, 0.6) or _ov(q, 1.9, 0, 0.75, 0.6) or _ov(q, 1.4, 1.3, 0.7, 0.6) or _ov(q, -0.6, 3.0, 0.5, 0.45))
	return 0

## `kleur`: een Color zonder doorzicht, voor sporen die een plek in zijn achtergrond bakt.
static func maak(s: String, richting := 0, kleur = null) -> Art.Plaat:
	var u: Vector2 = RICHTING[richting]
	var w := Vector2(-u.y, u.x)
	const B := 44
	const H := 28
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var k := Color(Palet.AARDE[5], 0.55)
	var k2 := Color(Palet.AARDE[5], 0.32)
	if s == "nat":
		k = Color(Palet.WATER[5], 0.55)
		k2 = Color(Palet.WATER[0], 0.85)
	if kleur != null:
		k = kleur
		k2 = (kleur as Color).lightened(0.18)
	for py in H:
		for px in B:
			var tel := [0, 0, 0]
			for m in 4:
				var a := px - B / 2 + 0.25 + 0.5 * (m & 1)
				var b := py - H / 2 + 0.25 + 0.5 * (m >> 1)
				var vx := Vector2((b + a / 2.0) / 2.0, (b - a / 2.0) / 2.0)
				var q := Vector2(vx.dot(u), vx.dot(w))
				var t := 0
				if s == "wiel" or s == "kar":
					if absf(q.x) <= LANG / 2.0:
						var z := absf(q.y) if s == "wiel" else absf(absf(q.y) - 5.0)
						if z < 0.9: t = 1 if fposmod(q.x + z * 0.9, 1.5) < 0.95 else 2
				elif s == "konijn":
					if _ov(q, 1.6, -1.9, 2.1, 0.85) or _ov(q, 1.6, 1.9, 2.1, 0.85) or _ov(q, -2.6, -0.8, 0.8, 0.7) or _ov(q, -4.4, 0.7, 0.8, 0.7): t = 1
				elif s == "kangoeroe":
					# twee grote voeten naast elkaar, elk met een lange middelste teen, en de staart die ertussen sleept
					var z := absf(q.y)
					if _ov(q, -0.6, 3.4 * signf(q.y), 3.0, 1.35) or _ov(q, 2.9, 3.4 * signf(q.y), 2.0, 0.62) or _ov(q, 1.6, 4.9 * signf(q.y), 1.2, 0.5): t = 1
					elif z < 0.85 and absf(q.x) <= LANG / 2.0: t = 1 if z < 0.5 else 2
				else:
					var maat := 0.68 if s == "poot" else 1.0
					var br := 1.2 if s in ["muis", "vogel"] else 2.4
					t = maxi(_afdruk(s, (q - Vector2(-3, -br)) * maat), _afdruk(s, (q - Vector2(3, br)) * Vector2(1, -1) * maat))
				tel[t] += 1
			if tel[1] + tel[2] >= 2: img.set_pixel(px, py, k if tel[1] >= tel[2] else k2)
	return _krap(img, -B / 2, -H / 2)

## Een strooisel van kruimels; drie verschillende.
static func kruimels(nr := 0) -> Art.Plaat:
	var img := Image.create_empty(24, 14, false, Image.FORMAT_RGBA8)
	for i in 9:
		var h := TAU * Ruis.punt(i, 1, nr + 3)
		var r := sqrt(Ruis.punt(i, 2, nr + 3))
		var x := 11 + roundi(cos(h) * r * 9.0)
		var y := 6 + roundi(sin(h) * r * 4.4)
		var groot := i % 3 == 0
		img.fill_rect(Rect2i(x, y + 1, 3 if groot else 2, 2 if groot else 1), Palet.HOUT[4])
		img.fill_rect(Rect2i(x, y, 3 if groot else 2, 2 if groot else 1), Palet.HOUT[1 if i % 2 else 2])
		img.set_pixel(x + 1, y, Palet.GEEL[0])
	return _krap(img, -12, -7)

static func _krap(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)
