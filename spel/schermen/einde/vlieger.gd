# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De vlieger van het kind, met een staart waar elk gevonden lintje aan zit. Vliegt zelf naar `doel` en deint daar op de wind.
## Alles in kunstpixels: hang hem onder een toneel dat op maat gezet is.
##   v.hand = Vector2(140, 250)      waar het touw begint        v.doel = Vector2(90, 60)      waar hij heen wil
##   v.zet_lintjes(9)                zoveel strikken             v.lus()                       een rondje, met een zwaai
##   v.wind = 0.0                    stil: hij hangt slap        v.neer(plek)                  zet hem daar meteen, zonder vliegen

const LINT := [["f8c2d1", "c06a86"], ["ffe9a0", "d0964a"], ["9dd5bf", "4b7f77"], ["b5d8f2", "527eb2"], ["dacbf0", "806eab"], ["fbc97f", "bc6f58"], ["f9b9a8", "be5555"]]
const DOEK := ["ef937f", "ffe9a0", "8dbce4", "9dd5bf"]        ## links boven, rechts boven, rechts onder, links onder
const HOEK := [Vector2(0, -16), Vector2(12, -4), Vector2(0, 17), Vector2(-12, -4)]
const STANDEN := 13                    ## van helemaal links tot helemaal rechts gekanteld
const KANTEL := 0.72                   ## rad, het verst
const STUK := 4.0                      ## px tussen twee punten van de staart
const STAP := 1.0 / 60.0

static var _doeken := {}
static var _strikken := {}

var hand := Vector2.ZERO
var doel := Vector2.ZERO
var wind := 1.0
var kant := -1.0                       ## waar de wind heen blaast: -1 naar links, 1 naar rechts
var touw := true
var plek := Vector2.ZERO
var lintjes := 0

var _v := Vector2.ZERO
var _staart := PackedVector2Array()
var _vorig := PackedVector2Array()
var _t := randf() * 9.0
var _over := 0.0
var _lus := 0.0                        ## s die een rondje nog duurt

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func neer(p: Vector2) -> void:
	plek = p
	_v = Vector2.ZERO
	_staart.clear()
	_vorig.clear()
	_verleng()

func zet_lintjes(n: int) -> void:
	lintjes = n
	_verleng()

func lus() -> void:
	if _lus <= 0.0: _lus = 1.3

func vlak() -> Rect2:
	return Rect2(plek - Vector2(18, 20), Vector2(36, 40))

func _verleng() -> void:
	var n := 5 + lintjes * 2
	while _staart.size() < n:
		var p := _staart[-1] if not _staart.is_empty() else plek + Vector2(0, 17)
		_staart.append(p + Vector2(0, 1))
		_vorig.append(p)
	if _staart.size() > n:
		_staart.resize(n)
		_vorig.resize(n)

func _process(delta: float) -> void:
	_over = minf(_over + delta, 0.1)
	while _over >= STAP:
		_over -= STAP
		_beweeg()
	queue_redraw()

func _beweeg() -> void:
	_t += STAP
	var naar := doel + Vector2(sin(_t * 0.9) * 9.0 + sin(_t * 2.3) * 2.0, sin(_t * 1.6) * 5.0) * wind
	if _lus > 0.0:
		_lus -= STAP
		naar += Vector2(cos(_lus / 1.3 * TAU) - 1.0, sin(_lus / 1.3 * TAU)) * 46.0
	_v += ((naar - plek) * (30.0 if _lus > 0.0 else 7.0) - _v * (6.0 if _lus > 0.0 else 3.6)) * STAP
	plek += _v * STAP
	if _staart.is_empty(): return
	for i in range(1, _staart.size()):
		var p := _staart[i]
		var golf := sin(_t * 5.2 - i * 0.55)
		var duw := Vector2(kant * (62.0 + 34.0 * sin(_t * 1.3 - i * 0.12)), 58.0 + golf * 120.0) * maxf(0.06, wind) + Vector2(0, 46.0 * (1.0 - wind))
		_staart[i] = p + (p - _vorig[i]) * 0.955 + duw * STAP * STAP
		_vorig[i] = p
	_staart[0] = plek + HOEK[2].rotated(_hoek())
	for _k in 4:
		for i in range(1, _staart.size()):
			var d := _staart[i] - _staart[i - 1]
			var af := maxf(0.001, d.length())
			var fout := d * ((af - STUK) / af)
			if i > 1:
				_staart[i - 1] += fout * 0.5
				_staart[i] -= fout * 0.5
			else: _staart[i] -= fout

func _hoek() -> float:
	return clampf(_v.x * 0.011 + kant * 0.22 * wind, -KANTEL, KANTEL)

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if touw:
		var a := hand
		var midden := (hand + plek) * 0.5 + Vector2(0, 14)
		for i in range(1, 15):
			var t := i / 14.0
			var b := hand.lerp(midden, t).lerp(midden.lerp(plek, t), t)
			_lijn(a, b, Color("fff6e6", 0.8))
			a = b
	for i in range(1, _staart.size()): _lijn(_staart[i - 1], _staart[i], Color("fffaf0"))
	for i in lintjes:
		var k := 3 + i * 2
		if k >= _staart.size(): break
		var d := _staart[k] - _staart[k - 1]
		var s := _strik(i % LINT.size(), absf(d.x) > absf(d.y))
		draw_texture(s, (_staart[k] - s.get_size() * 0.5).round())
	var d2 := _doek(clampi(roundi((_hoek() / KANTEL + 1.0) * 0.5 * (STANDEN - 1)), 0, STANDEN - 1))
	draw_texture(d2, (plek - d2.get_size() * 0.5).round())

func _lijn(a: Vector2, b: Vector2, k: Color) -> void:
	var d := b - a
	var n := maxi(1, ceili(maxf(absf(d.x), absf(d.y))))
	for i in n: draw_rect(Rect2((a + d * (float(i) / n)).round(), Vector2.ONE), k)

static func _doek(nr: int) -> Texture2D:
	if _doeken.has(nr): return _doeken[nr]
	var hoek := (nr / float(STANDEN - 1) * 2.0 - 1.0) * KANTEL
	var img := Image.create_empty(41, 41, false, Image.FORMAT_RGBA8)
	for y in 41:
		for x in 41:
			var p := (Vector2(x, y) - Vector2(20, 20)).rotated(-hoek)
			var rand := 99.0
			for i in 4:
				var a: Vector2 = HOEK[i]
				var n: Vector2 = (HOEK[(i + 1) % 4] - a).orthogonal().normalized()
				rand = minf(rand, -(p - a).dot(n))
			if rand < -0.4: continue
			var k := Color(DOEK[(0 if p.x < 0.0 else 1) if p.y < -4.0 else (3 if p.x < 0.0 else 2)])
			if rand < 1.0: k = Color("6b5876")
			elif absf(p.x) < 0.6 or absf(p.y + 4.0) < 0.6: k = Color("fffaf0")
			elif rand < 2.0: k = k.lerp(Color.WHITE, 0.4)
			for oog: float in [-4.0, 4.0]:
				if absf(p.x - oog) < 1.1 and absf(p.y + 1.0) < 1.6: k = Color("4b3f52")
			if absf(p.length() - 4.6) < 0.7 and p.y > 2.4: k = Color("4b3f52")
			img.set_pixel(x, y, k)
	_doeken[nr] = ImageTexture.create_from_image(img)
	return _doeken[nr]

static func _strik(kleur: int, staand: bool) -> Texture2D:
	var id := kleur * 2 + int(staand)
	if _strikken.has(id): return _strikken[id]
	var vorm := ["DD.....DD", "DlD...DlD", "DllDDDllD", "DlllDlllD", "DllDDDllD", "DlD...DlD", "DD.....DD"]
	var img := Image.create_empty(7 if staand else 9, 9 if staand else 7, false, Image.FORMAT_RGBA8)
	for y in 7:
		for x in 9:
			if vorm[y][x] == ".": continue
			var k := Color(LINT[kleur][1 if vorm[y][x] == "D" else 0])
			if staand: img.set_pixel(y, x, k)
			else: img.set_pixel(x, y, k)
	_strikken[id] = ImageTexture.create_from_image(img)
	return _strikken[id]
