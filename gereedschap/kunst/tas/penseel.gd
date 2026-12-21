# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een vel van 32 x 32 voor een tasplaatje. Vormen in lagen over elkaar, elk met een rij uit het palet (licht naar donker):
## de bovenrand en de rechterrand worden een tint lichter, onder en links een tint donkerder, net als het licht op de voxels.
## Waar een vorm over een andere valt komt een donker lijntje, en om het geheel dezelfde omlijning als om alles in het spel.
##
##   var t := Penseel.new()
##   t.ov(16, 16, 9, 9, Palet.ROOD, {"bol": true})        # ovaal: midden en stralen
##   t.bk(4, 20, 28, 25, Palet.HOUT, {"rond": 2})          # blok: van (x0, y0) tot (x1, y1)
##   t.vh([[4, 4], [20, 6], [12, 28]], Palet.GEEL)         # veelhoek
##   t.st([[4, 28], [28, 4]], 3, Palet.HOUT)               # streep met een dikte
##   t.zet(10, 8, ["ww", ".w"])                            # losse pixels uit letters (Palet.LETTERS)
## Opties: toon (welke tint van de rij, gewoon 2), bol (true: rond geschaduwd), lijn (false: geen donker lijntje),
## glad (true: geen lichte en donkere rand), hoek (graden, met de klok mee), op (true: alleen op wat er al staat).
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const MAAT := 32

var _kl: Array = []      ## Color of null
var schuif := Vector2.ZERO    ## alles wat hierna getekend wordt schuift zoveel op

func _init() -> void:
	_kl.resize(MAAT * MAAT)

func ov(cx: float, cy: float, rx: float, ry: float, rij, o := {}) -> void:
	var h := deg_to_rad(o.get("hoek", 0.0))
	_vorm(func(q: Vector2):
		var d := (q - Vector2(cx, cy)).rotated(-h)
		return d.x * d.x / (rx * rx) + d.y * d.y / (ry * ry) <= 1.0, rij, o)

## Ring: een ovaal met een gat; `dik` naar binnen.
func ring(cx: float, cy: float, rx: float, ry: float, dik: float, rij, o := {}) -> void:
	var h := deg_to_rad(o.get("hoek", 0.0))
	var van: float = deg_to_rad(o.get("van", 0.0))
	var tot: float = deg_to_rad(o.get("tot", 360.0))
	_vorm(func(q: Vector2):
		var d := (q - Vector2(cx, cy)).rotated(-h)
		if d.x * d.x / (rx * rx) + d.y * d.y / (ry * ry) > 1.0: return false
		if d.x * d.x / pow(rx - dik, 2) + d.y * d.y / pow(ry - dik, 2) < 1.0: return false
		var a := fposmod(d.angle() - van, TAU)
		return a <= tot - van, rij, o)

func bk(x0: float, y0: float, x1: float, y1: float, rij, o := {}) -> void:
	var r: float = o.get("rond", 0.0)
	var h := deg_to_rad(o.get("hoek", 0.0))
	var m := Vector2(x0 + x1, y0 + y1) / 2.0
	var half := Vector2(x1 - x0, y1 - y0) / 2.0
	_vorm(func(q: Vector2):
		var d := (q - m).rotated(-h).abs() - half
		if d.x > 0.0 or d.y > 0.0: return false
		if r <= 0.0: return true
		d += Vector2(r, r)
		return minf(d.x, d.y) < 0.0 or d.length() <= r, rij, o)

func vh(punten: Array, rij, o := {}) -> void:
	var p := PackedVector2Array()
	for q in punten: p.append(Vector2(q[0], q[1]))
	_vorm(func(q: Vector2): return Geometry2D.is_point_in_polygon(q, p), rij, o)

func st(punten: Array, dik: float, rij, o := {}) -> void:
	_vorm(func(q: Vector2):
		for i in punten.size() - 1:
			var a := Vector2(punten[i][0], punten[i][1])
			var b := Vector2(punten[i + 1][0], punten[i + 1][1])
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) <= dik / 2.0: return true
		return false, rij, o)

## Streep langs een vloeiende lijn door de punten.
func slinger(punten: Array, dik: float, rij, o := {}) -> void:
	var c := Curve2D.new()
	for i in punten.size():
		var p := Vector2(punten[i][0], punten[i][1])
		var voor := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var na := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(p, (voor - na) / 6.0, (na - voor) / 6.0)
	var uit: Array = []
	for q in c.tessellate(4, 6.0): uit.append([q.x, q.y])
	st(uit, dik, rij, o)

## Haal weg: een ronde hap.
func gum(cx: float, cy: float, r: float) -> void:
	for i in _kl.size():
		if (Vector2(i % MAAT, i / MAAT) + Vector2(0.5, 0.5)).distance_to(Vector2(cx, cy)) <= r: _kl[i] = null

func zet(x: int, y: int, rijen: Array, eigen := {}) -> void:
	for j in rijen.size():
		for i in rijen[j].length():
			var c: String = rijen[j][i]
			if c == "." or c == " ": continue
			_stip(x + i, y + j, eigen.get(c, Palet.LETTERS.get(c)))

func stip(plekken: Array, k: Color) -> void:
	for q in plekken: _stip(q[0], q[1], k)

func _stip(x: int, y: int, k) -> void:
	x += int(schuif.x)
	y += int(schuif.y)
	if x >= 0 and y >= 0 and x < MAAT and y < MAAT: _kl[y * MAAT + x] = k

func _vorm(binnen: Callable, rij, o: Dictionary) -> void:
	var m := PackedByteArray()
	m.resize(MAAT * MAAT)
	var kader := [99, 99, -1, -1]
	var op: bool = o.get("op", false)
	for i in m.size():
		if op and _kl[i] == null: continue
		if not binnen.call(Vector2(i % MAAT + 0.5, i / MAAT + 0.5) - schuif): continue
		m[i] = 1
		kader = [mini(kader[0], i % MAAT), mini(kader[1], i / MAAT), maxi(kader[2], i % MAAT), maxi(kader[3], i / MAAT)]
	if kader[2] < 0: return
	var kleuren: Array = rij if rij is Array else [rij.lightened(0.18), rij, rij.darkened(0.14)]
	var toon: int = o.get("toon", 2 if rij is Array else 1)
	if o.get("lijn", true) and not op:
		var uit := {}
		for i in m.size():
			if m[i] == 1 or _kl[i] == null: continue
			var x := i % MAAT
			if (x > 0 and m[i - 1]) or (x < MAAT - 1 and m[i + 1]) or (i >= MAAT and m[i - MAAT]) or (i < m.size() - MAAT and m[i + MAAT]):
				uit[i] = (_kl[i] as Color).darkened(0.30)
		for i in uit: _kl[i] = uit[i]
	for i in m.size():
		if m[i] == 0: continue
		var x := i % MAAT
		var y := i / MAAT
		var t := float(toon)
		if o.get("bol", false):
			var nx: float = (x + 0.5 - (kader[0] + kader[2] + 1) / 2.0) / maxf(1.0, (kader[2] - kader[0] + 1) / 2.0)
			var ny: float = (y + 0.5 - (kader[1] + kader[3] + 1) / 2.0) / maxf(1.0, (kader[3] - kader[1] + 1) / 2.0)
			# banden rond een lichtpunt rechtsboven
			var af := Vector2(nx - 0.34, ny + 0.40).length()
			t += -1.0 if af < 0.42 else (0.0 if af < 1.0 else (1.0 if af < 1.34 else 2.0))
		elif not o.get("glad", false):
			if y == 0 or m[i - MAAT] == 0 or x == MAAT - 1 or m[i + 1] == 0: t -= 1.0
			elif y == MAAT - 1 or m[i + MAAT] == 0 or x == 0 or m[i - 1] == 0: t += 1.0
		_kl[i] = kleuren[clampi(int(t), 0, kleuren.size() - 1)]

func klaar() -> Image:
	var img := Image.create_empty(MAAT, MAAT, false, Image.FORMAT_RGBA8)
	for y in MAAT:
		for x in MAAT:
			var k = _kl[y * MAAT + x]
			if k == null:
				for q in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
					var nx: int = x + q[0]
					var ny: int = y + q[1]
					if nx < 0 or ny < 0 or nx >= MAAT or ny >= MAAT or _kl[ny * MAAT + nx] == null: continue
					var b: Color = _kl[ny * MAAT + nx]
					k = Color(b.r * Art.P_OMLIJN, b.g * Art.P_OMLIJN, b.b * Art.P_OMLIJN)
					break
			if k != null: img.set_pixel(x, y, k)
	return img
