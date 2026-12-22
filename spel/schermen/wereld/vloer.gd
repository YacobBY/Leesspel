# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar een dier kan lopen, en hoe het er komt. Rekent in voxels (x, z) en weet niets van beeld.
##   var v := Vloer.new(plek)            plek.json: "vloer" (veelhoek) min "blok" (met RUIM eromheen), net als keur.mjs
##   v.vrij(Vector2(104, 118))           v.route(van, naar, [Rect2i, ...])   punten na `van`; het laatste is het dichtstbijzijnde
##                                                                          punt dat te belopen is. Leeg = we staan er al.
const RUIM := 3.0
const DRUK := 7.0                 ## zoveel "langer" is een stap door een ander dier heen: eromheen als het kan, anders erdoor

var _net := AStarGrid2D.new()
var _vak := Rect2i()

func _init(plek: Dictionary) -> void:
	var hoek := PackedVector2Array()
	for p: Array in plek.get("vloer", []): hoek.append(Vector2(p[0], p[1]))
	if hoek.size() < 3: return
	var r := Rect2(hoek[0], Vector2.ZERO)
	for p in hoek: r = r.expand(p)
	_vak = Rect2i(r.position.floor(), r.size.ceil() + Vector2(2, 2))
	_net.region = _vak
	_net.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_net.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_net.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_net.update()
	_net.fill_solid_region(_vak, true)
	for z in range(_vak.position.y, _vak.end.y):          # rij voor rij open zetten: snel, ook op een telefoon
		var snij: Array[float] = []
		for i in hoek.size():
			var a := hoek[i]
			var b := hoek[i - 1]
			if (a.y > z) != (b.y > z): snij.append((b.x - a.x) * (z - a.y) / (b.y - a.y) + a.x)
		snij.sort()
		for i in range(0, snij.size() - 1, 2):
			var x0 := ceili(snij[i])
			var x1 := ceili(snij[i + 1])
			if x1 > x0: _vul(Rect2i(x0, z, x1 - x0, 1), false)
	for q: Array in plek.get("blok", []):
		var a := Vector2i(floori(q[0] - RUIM) + 1, floori(q[1] - RUIM) + 1)
		_vul(Rect2i(a, Vector2i(ceili(q[2] + RUIM), ceili(q[3] + RUIM)) - a), true)

func _vul(r: Rect2i, dicht: bool) -> void:
	r = r.intersection(_vak)
	if r.has_area(): _net.fill_solid_region(r, dicht)

func leeg() -> bool:
	return not _vak.has_area()

func vrij(p: Vector2) -> bool:
	var c := Vector2i(p.round())
	return _vak.has_point(c) and not _net.is_point_solid(c)

## Het dichtstbijzijnde vrije punt, zoekend in steeds grotere ringen; `p` zelf als er niets is.
func dichtbij(p: Vector2, ver := 60) -> Vector2:
	if vrij(p) or leeg(): return p
	var c := Vector2i(p.round())
	for r in range(1, ver):
		var beste := Vector2.INF
		for i in range(-r, r + 1):
			for q: Vector2i in [Vector2i(i, -r), Vector2i(i, r), Vector2i(-r, i), Vector2i(r, i)]:
				var k := c + q
				if _vak.has_point(k) and not _net.is_point_solid(k) and Vector2(q).length() < beste.distance_to(Vector2(c)): beste = Vector2(k)
		if beste != Vector2.INF: return beste
	return p

func route(van: Vector2, naar: Vector2, druk: Array[Rect2i] = []) -> PackedVector2Array:
	var uit := PackedVector2Array()
	if leeg(): return uit
	var begin := dichtbij(van)
	if not vrij(begin): return uit
	for r in druk: _weeg(r, DRUK)
	var doel := Vector2i(naar.round()).clamp(_vak.position, _vak.end - Vector2i.ONE)
	var pad := _net.get_id_path(Vector2i(begin.round()), doel, true)
	if not begin.is_equal_approx(van): uit.append(begin)
	# alleen de knikken, en die weer overslaan als je er recht langs kunt
	var i := 0
	while i < pad.size() - 1:
		var j := pad.size() - 1
		while j > i + 1 and not _recht(pad[i], pad[j]): j = i + maxi(1, (j - i) * 3 / 4)
		uit.append(Vector2(pad[j]))
		i = j
	if vrij(naar) and not uit.is_empty() and uit[-1].distance_to(naar) < 1.0: uit[-1] = naar
	for r in druk: _weeg(r, 1.0)
	return uit

func _weeg(r: Rect2i, w: float) -> void:
	r = r.intersection(_vak)
	if r.has_area(): _net.fill_weight_scale_region(r, w)

func _recht(a: Vector2i, b: Vector2i) -> bool:
	var d := b - a
	var n := maxi(absi(d.x), absi(d.y))
	for i in range(1, n):
		var p := Vector2i((Vector2(a) + Vector2(d) * (float(i) / n)).round())
		if _net.is_point_solid(p) or _net.get_point_weight_scale(p) > 1.0: return false
	return true
