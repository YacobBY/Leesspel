# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het houten bord aan twee touwen. `hang` zet er een zin op; `open` schuift het woord uit elkaar tot er een kaal plekje is, en met `staat` zit daar de
## gouden letter die het kind schreef. De regels breken af op de zin MET de letter, dus er verspringt nooit iets.

const RAND := 18.0
const LUCHT := 5.0                     ## naast de letter die het kind schrijft, aan elke kant; staat hij er, dan schuiven de buren dichterbij
const DICHT := 1.5
const HOUT := {"rand": Color("a8713f"), "vlak": Color("f3dfb8"), "nerf": Color("e6cb9b"), "gat": Color("cfae79"), "diep": Color("a9824f"), "touw": Color("cda87b"), "touwrand": Color("9a7450"), "goud": Color("ffcb3d"), "goudrand": Color("a4551a")}

var maat := 28                          ## van de letters
var kier := 0.0:                       ## 0 = het woord is dicht, 1 = er is plaats voor een letter
	set(w):
		kier = w
		queue_redraw()
var staat := false:
	set(w):
		staat = w
		queue_redraw()
var lucht := LUCHT:
	set(w):
		lucht = w
		queue_redraw()
var gelezen: Array[bool] = []
var _gloed := 0.0
var _woorden: PackedStringArray = []   ## van de zin met de letter
var _gat := Vector2i(-1, -1)
var _rijen: Array[Vector2i] = []       ## [van, tot) in _woorden
var _los := ""                         ## letters zonder zin: het bord aan het eind
var _zwaai := 0.0
var _t := 0.0

func _breed(s: String) -> float: return Stijl.LEES.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x

func _rij() -> float: return roundf(maat * 1.36)

## `na` = de zin zoals hij hoort; `gat` = welk woord, welke letter.
func hang(na: String, gat: Vector2i) -> void:
	_woorden = na.split(" ")
	_gat = gat
	_los = ""
	kier = 0.0
	staat = false
	lucht = LUCHT
	_gloed = 0.0
	begin_lezen()

## De letter staat er: het is weer een woord.
func sluit() -> void:
	if Hoofd.rust: lucht = DICHT
	else: create_tween().tween_property(self, "lucht", DICHT, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Het lege plekje gloeit een paar keer.
func gloei() -> void: _gloed = 6.0

## Aan het eind hangen hier de letters die het kind schreef.
func hang_los(letters: String) -> void:
	_los = letters
	queue_redraw()

func begin_lezen() -> void:
	gelezen.resize(_woorden.size())
	gelezen.fill(false)
	queue_redraw()

func lees(nr: int) -> void:
	if nr < gelezen.size(): gelezen[nr] = true
	queue_redraw()

## Zo hoog wordt het bord als het hoogstens zo breed mag zijn. Zijn het meer regels, dan ongeveer even lang.
func leg(breed: float) -> float:
	if _los != "":
		size = Vector2(maxf(180.0, _los.length() * 56.0 + 50.0), 100.0)
		return size.y
	var ruim := breed - RAND * 2.0
	var b := _breek(ruim)
	var n := _rijen.size()
	while n > 1 and ruim > 100.0:
		ruim -= 8.0
		var smal := _breek(ruim)
		if _rijen.size() > n: break
		b = smal
	_breek(b)
	size = Vector2(roundf((b + RAND * 2.0) / PixelVak.PX) * PixelVak.PX, _rijen.size() * _rij() + 24.0)
	queue_redraw()
	return size.y

## Verdeelt de woorden over regels; geeft de breedte van de langste.
func _breek(ruim: float) -> float:
	_rijen = [Vector2i(0, 0)]
	var x := 0.0
	var b := 0.0
	for i in _woorden.size():
		var w := _breed(_woorden[i]) + (LUCHT * 2.0 if i == _gat.x else 0.0)
		if x > 0.0 and x + _breed(" ") + w > ruim + 0.5:
			_rijen.append(Vector2i(i, i))
			x = 0.0
		x += w + (_breed(" ") if x > 0.0 else 0.0)
		b = maxf(b, x)
		_rijen[-1].y = i + 1
	return b

## Waar de letter hoort, in eigen coordinaten.
func gat_vak() -> Rect2:
	var uit := Rect2()
	for p: Array in _stukken(1.0): if p[2]: uit = p[3]
	return uit

## Elk stuk tekst: [plek van de eerste letter op de regel, tekst, is dit het gat, vak van de letter, nummer van het woord].
func _stukken(open: float) -> Array:
	var uit := []
	for r in _rijen.size():
		var y := 12.0 + r * _rij() + maat
		var rij := []
		var x := 0.0
		for i in range(_rijen[r].x, _rijen[r].y):
			if i > _rijen[r].x: x += _breed(" ")
			var w := _woorden[i]
			if i != _gat.x:
				rij.append([Vector2(x, y), w, false, Rect2(), i])
				x += _breed(w)
				continue
			var voor := w.left(_gat.y)
			var na := w.substr(_gat.y + 1)
			rij.append([Vector2(x, y), voor, false, Rect2(), i])
			x += _breed(voor)
			var k := Schrijver.kader(Schrijver.streken(w[_gat.y])).grow(TekenVlak.DIK)
			var e := maat / 204.8
			x += lucht * open
			rij.append([Vector2(x, y), w[_gat.y], true, Rect2(Vector2(x, y) + k.position * e, k.size * e), i])
			x += (_breed(w[_gat.y]) + lucht) * open
			rij.append([Vector2(x, y), na, false, Rect2(), i])
			x += _breed(na)
		for p: Array in rij:
			p[0].x += (size.x - x) * 0.5
			p[3].position.x += (size.x - x) * 0.5
		uit.append_array(rij)
	return uit

func zwaai(kracht: float) -> void:
	if not Hoofd.rust: _zwaai = kracht
	_t = 0.0

func _process(delta: float) -> void:
	_t += delta
	pivot_offset = Vector2(size.x * 0.5, -position.y - 60.0)
	if _gloed > 0.0:
		_gloed -= delta
		queue_redraw()
	_zwaai *= exp(-delta * 1.9)
	rotation = _zwaai * sin(_t * 5.2) if _zwaai > 0.0008 else 0.0

func _draw() -> void:
	var ci := get_canvas_item()
	for x: float in [size.x * 0.14, size.x * 0.86]:
		draw_rect(Rect2(x - 3.0, -position.y - 80.0, 6.0, position.y + 84.0), HOUT["touwrand"])
		draw_rect(Rect2(x - 1.7, -position.y - 80.0, 3.4, position.y + 84.0), HOUT["touw"])
	var r := Rect2(Vector2.ZERO, size)
	PixelVak._vorm(ci, r, Stijl.RAND, 4)
	PixelVak._vorm(ci, r.grow(-PixelVak.PX * 2), HOUT["rand"], 3)
	PixelVak._vorm(ci, r.grow(-PixelVak.PX * 5), HOUT["vlak"], 2)
	for i in int(size.y / 11.0) - 1: draw_rect(Rect2(14.0 + fmod(i * 97.0, size.x * 0.6), 13.0 + i * 11.0, size.x * (0.1 + 0.05 * (i % 4)), PixelVak.PX), HOUT["nerf"])
	if _los != "":
		for i in _los.length(): _goud(_los[i], Vector2(size.x * 0.5 + (i - _los.length() * 0.5 + 0.5) * 56.0, 66.0), 30.0)
		return
	for p: Array in _stukken(kier):
		var kleur := Stijl.GELEZEN if gelezen[p[4]] else Stijl.INKT
		if not p[2]: draw_string(Stijl.LEES, p[0], p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, kleur)
		elif staat:                                         # in goud, met een randje: zo blijft hij goed te lezen
			draw_string_outline(Stijl.LEES, p[0], p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, 7, HOUT["goudrand"])
			draw_string(Stijl.LEES, p[0], p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, HOUT["goud"])
		elif kier > 0.9:
			var licht := 0.5 - 0.5 * cos(_gloed * 4.0) if _gloed > 0.0 else 0.0
			if licht > 0.0: PixelVak._vorm(ci, p[3].grow(3.0 + 3.0 * licht), Color(HOUT["goud"], licht), 2)
			PixelVak._vorm(ci, p[3].grow(3.0), HOUT["diep"], 2)
			PixelVak._vorm(ci, p[3].grow(3.0 - PixelVak.PX), (HOUT["gat"] as Color).lerp(HOUT["goud"], licht), 1)
		if gelezen[p[4]] and (not p[2] or kier > 0.5): 
			var naast := lucht * kier if p[2] else 0.0
			draw_rect(Rect2(p[0].x - naast, p[0].y + 5.0, _breed(p[1]) + 2.0 * naast, 2.0 * PixelVak.PX), Stijl.GELEZEN)

## De letter zoals het kind hem goud zag worden; `voet` = midden onder, op de regel. `hoog` = zo hoog is een kleine letter.
func _goud(l: String, voet: Vector2, hoog: float) -> void:
	var q := TekenVlak.plaat(l, hoog)
	var m := q.get_size() * PixelVak.PX
	var top := (Schrijver.kader(Schrijver.streken(l)).position.y - TekenVlak.DIK - 6.0) * hoog / 102.0
	draw_texture_rect(q, Rect2(((voet + Vector2(-m.x * 0.5, top)) / PixelVak.PX).round() * PixelVak.PX, m), false)
