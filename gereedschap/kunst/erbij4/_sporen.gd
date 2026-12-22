# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Sporen in de sneeuw, getekend op de grond zelf: per pixel terug naar de voxel, dan naar de maat van de afdruk. Zo klopt elke richting.
## Vier soorten: beer (grote ronde poot met vier tenen), gans (platte driehoek met drie tenen), streep (een geul: het touw sleept), mol (twee rijtjes brede
## pootjes met een dun streepje ertussen: de pompon van zijn muts sleept). Een afdruk is de kleur van de grond, een tint dieper, met een lichte rand aan de zonkant.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")

const DIEP := Vector3(0.66, 0.73, 0.90)
const HALF := Vector3(0.80, 0.85, 0.95)
## soort: [pas in voxels, zover van het midden]
const PAS := {"beer": [6.6, 2.7], "gans": [4.6, 1.7], "mol": [2.9, 1.8]}

static func plaat(p, grond: Image, lijnen: Array, sterk := 1.0, niet := []) -> Art.Plaat:
	var veld := {}                                       # pixel -> diepte: 2 diep, 1 half, -1 lichte rand
	for l: Array in lijnen:
		var punten: Array = l[1].map(func(q): return p.voxel(q[0], q[1]))
		if l[0] in ["streep", "mol"]: _geul(p, veld, punten, 1.25 if l[0] == "streep" else 0.42, l[0] == "mol")
		if l[0] == "baan": _baan_breed(p, veld, punten, 6.0)
		if PAS.has(l[0]): _passen(p, veld, l[0], punten)
	var rand := {}
	for q: Vector2i in veld:                             # het licht komt van rechtsboven: de kant links onder vangt licht
		for s: Vector2i in [Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(0, 1)]:
			if veld[q] == 2 and not veld.has(q + s): rand[q + s] = -1
	veld.merge(rand)
	var r := Rect2i()
	var goed: Array = []
	for q: Vector2i in veld:
		if q.x < 0 or q.y < 0 or q.x >= p.b or q.y >= p.h or p._laag[q.y * p.b + q.x] != 2: continue      # 2 = GROND
		if niet.any(func(n): return Vector2((q.x - n[0]) / float(n[2]), (q.y - n[1]) / float(n[3])).length() < 1.0): continue      # [px, py, rx, ry]: op het ijs zie je niets
		goed.append(q)
		r = Rect2i(q, Vector2i.ONE) if goed.size() == 1 else r.expand(q).expand(q + Vector2i.ONE)
	if goed.is_empty(): return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Vector2i in goed:
		var c := grond.get_pixelv(q)
		var d: int = veld[q]
		if d < 0: c = c.lerp(Color.WHITE, 0.55 * sterk)
		else:
			var k: Vector3 = Vector3.ONE.lerp(DIEP if d == 2 else HALF, sterk)
			c = Color(c.r * k.x, c.g * k.y, c.b * k.z)
		c.a = 1.0
		img.set_pixelv(q - r.position, c)
	return Art.Plaat.new(img, r.position.x - p.o.x, r.position.y - p.o.y)

## Een vloeiende baan (Catmull-Rom) in stapjes van een halve voxel: [plek, richting].
static func _baan(punten: Array) -> Array:
	var ruw: Array = []
	for i in punten.size() - 1:
		var a: Vector2 = punten[maxi(0, i - 1)]
		var b: Vector2 = punten[i]
		var c: Vector2 = punten[i + 1]
		var d: Vector2 = punten[mini(punten.size() - 1, i + 2)]
		var n := maxi(2, ceili(b.distance_to(c) * 4.0))
		for k in n: ruw.append(b.cubic_interpolate(c, a, d, float(k) / n))
	ruw.append(punten[-1])
	var uit: Array = [[ruw[0], (ruw[1] - ruw[0]).normalized()]]
	for q: Vector2 in ruw:
		if q.distance_to(uit[-1][0]) >= 0.5: uit.append([q, (q - uit[-1][0]).normalized()])
	return uit

static func _passen(p, veld: Dictionary, soort: String, punten: Array) -> void:
	var baan := _baan(punten)
	var pas: Array = PAS[soort]
	var over := 1.0
	var kant := 1
	for q: Array in baan:
		over -= 0.5
		if over > 0.0: continue
		over = pas[0] / 2.0
		kant = -kant
		var langs: Vector2 = q[1]
		var naast := Vector2(-langs.y, langs.x)
		var wip := (Ruis.punt(int(q[0].x * 3.0), int(q[0].y * 3.0), 9) - 0.5)
		_afdruk(p, veld, soort, q[0] + naast * kant * (pas[1] + wip * 0.5), langs.rotated(kant * -0.12 + wip * 0.25), kant)

static func _afdruk(p, veld: Dictionary, soort: String, m: Vector2, langs: Vector2, kant: int) -> void:
	var naast := Vector2(-langs.y, langs.x)
	var hoek: Vector2i = p.pixel(m.x, m.y)
	for py in range(hoek.y - 9, hoek.y + 10):
		for px in range(hoek.x - 14, hoek.x + 15):
			var v: Vector2 = p.voxel(px + 0.0, py + 0.0) - m
			var a := v.dot(langs)
			var b := v.dot(naast) * kant
			var d := 0
			match soort:
				"beer":
					if Vector2(a / 1.9, b / 2.1).length() < 1.0: d = 2
					for t: Array in [[2.75, -1.7], [3.35, -0.55], [3.3, 0.65], [2.65, 1.75]]: if Vector2(a - t[0], b - t[1]).length() < 0.62: d = 2
				"gans":
					var ver := (a + 1.5) / 3.6                    # hiel achter, drie tenen voor, vliezen ertussen
					if ver >= 0.0 and ver <= 1.0:
						var half := ver * 1.75
						var inham := 0.75 * absf(sin(clampf(b / 1.75, -1.0, 1.0) * PI)) * ver
						if absf(b) <= half + 0.22 and ver * 3.6 < 3.6 - inham: d = 1
						if absf(b) < 0.34 or absf(absf(b) - half) < 0.36: d = 2
				"mol":
					if Vector2(a / 0.62, b / 1.05).length() < 1.0: d = 2          # breed: een graafpoot, met drie nagels naar buiten
					for t: Array in [[0.95, 0.9], [0.5, 1.45], [1.05, 0.15]]: if Vector2(a - t[0], b - t[1]).length() < 0.42: d = 2
			if d > 0:
				var q := Vector2i(px, py)
				veld[q] = maxi(d, veld.get(q, 0))

static func _geul(p, veld: Dictionary, punten: Array, half: float, onderbroken: bool) -> void:
	var i := 0
	for q: Array in _baan(punten):
		i += 1
		if onderbroken and i % 13 in [0, 1, 2]: continue
		var naast := Vector2(-q[1].y, q[1].x)
		var golf := sin(i * 0.23) * (0.25 if onderbroken else 0.0)
		var k := -half
		while k <= half:
			var w: Vector2i = p.pixel(q[0].x + naast.x * (k + golf), q[0].y + naast.y * (k + golf))
			var draai := not onderbroken and posmod(i + roundi(k * 1.6), 4) == 0         # het touw is gedraaid: schuine streepjes in de geul
			veld[w] = maxi(1 if draai else 2, veld.get(w, 0))
			k += 0.25

## Een brede, half diepe baan met een ruwe rand: hier schoof iets groots over de sneeuw.
static func _baan_breed(p, veld: Dictionary, punten: Array, half: float) -> void:
	for q: Array in _baan(punten):
		var naast := Vector2(-q[1].y, q[1].x)
		var k := -half
		while k <= half:
			var w: Vector2i = p.pixel(q[0].x + naast.x * k, q[0].y + naast.y * k)
			if absf(k) < half - 1.2 * Ruis.punt(w.x / 3, w.y / 2, 5): veld[w] = maxi(2 if posmod(roundi(k * 2.0), 5) == 0 else 1, veld.get(w, 0))
			k += 0.25
