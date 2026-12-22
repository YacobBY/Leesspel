# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De vlieger van het kind, met een staart waar elk gevonden lintje aan zit. Vliegt zelf naar `doel` en deint daar op de wind.
## Alles in kunstpixels: hang hem onder een toneel dat op maat gezet is.
##   v.hand = Vector2(140, 250)      waar het touw begint        v.doel = Vector2(90, 60)      waar hij heen wil
##   v.zet_lintjes(9)                zoveel strikken             v.lus()                       een rondje, met een zwaai
##   v.wind = 0.0                    stil: hij hangt slap        v.neer(plek)                  zet hem daar meteen, zonder vliegen
##   v.zet_soort(1)                  een ander doek: 0 ruit met een lach, 1 zwaluw, 2 vis
##   v.val(Vector2(66, 536))         de wind is weg: hij dwarrelt omlaag en ploft daar in het gras (signaal `geplof`); v.lig(plek) = meteen
##   v.wip()                         ligt hij, dan wipt hij even op en ploft weer

const LINT := [["f8c2d1", "c06a86"], ["ffe9a0", "d0964a"], ["9dd5bf", "4b7f77"], ["b5d8f2", "527eb2"], ["dacbf0", "806eab"], ["fbc97f", "bc6f58"], ["f9b9a8", "be5555"]]
const FILM := "res://schermen/intro/beeld/film"
const STANDEN := 13                    ## van helemaal links tot helemaal rechts gekanteld
const KANTEL := 0.72                   ## rad, het verst
const STUK := 4.0                      ## px tussen twee punten van de staart
const STAP := 1.0 / 60.0

const VAL_S := 1.35                    ## zo lang duurt een val
const WIP := [[0.42, 15.0], [0.24, 5.0], [0.14, 1.6]]      ## stuiteren na een plof: [duur, hoogte]
## Waar de staart vastzit, per doek. De doeken zelf zijn gebakken (gereedschap/kunst/titel/film.gd): 0 .. STANDEN - 1 is gekanteld in de lucht,
## STANDEN en STANDEN + 1 liggen plat in het gras, met de neus naar links of rechts.
const AAN := [Vector2(0, 17), Vector2(0, 14), Vector2(0, 15)]

static var _strikken := {}

signal geplof()                        ## hij raakt de grond

var hand := Vector2.ZERO
var doel := Vector2.ZERO
var wind := 1.0
var kant := -1.0                       ## waar de wind heen blaast: -1 naar links, 1 naar rechts
var touw := true
var plek := Vector2.ZERO
var lintjes := 0
var soort := 0
var ligt := false

var _val := -1.0                       ## s dat hij al valt; onder nul: hij valt niet
var _van := Vector2.ZERO
var _naar := Vector2.ZERO
var _grond := INF                      ## de staart zakt niet door de grond
var _wip := -1.0                       ## s na de plof
var _wip_f := 1.0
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

func zet_soort(n: int) -> void:
	soort = n

func val(waar: Vector2) -> void:
	if ligt or _val >= 0.0: return
	_val = 0.0
	_van = plek
	_naar = waar
	_grond = waar.y + 3.0
	_lus = 0.0

func lig(waar: Vector2) -> void:
	_naar = waar
	_grond = waar.y + 3.0
	_val = -1.0
	ligt = true
	plek = waar
	for i in _staart.size():                                 # de staart ligt in een slinger naast hem
		_staart[i] = waar + _aan_ligt() + Vector2(-kant_ligt() * i * 3.2, sin(i * 0.9) * 2.0 + 1.0)
		_vorig[i] = _staart[i]

func wip(hard := 1.0) -> void:
	if not ligt or (_wip >= 0.0 and _wip < 0.3): return
	_wip = 0.0
	_wip_f = hard

## Naar welke kant ligt zijn neus: weg van het touw.
func kant_ligt() -> float:
	return 1.0 if _naar.x >= hand.x else -1.0

func _aan_ligt() -> Vector2:
	return Vector2(-kant_ligt() * 13.0, 3.0)

func vlak() -> Rect2:
	if ligt: return Rect2(plek - Vector2(20, 15), Vector2(40, 26))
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
	if ligt or _val >= 0.0:
		_zak()
		return
	var naar := doel + Vector2(sin(_t * 0.9) * 9.0 + sin(_t * 2.3) * 2.0, sin(_t * 1.6) * 5.0) * wind
	if _lus > 0.0:
		_lus -= STAP
		naar += Vector2(cos(_lus / 1.3 * TAU) - 1.0, sin(_lus / 1.3 * TAU)) * 46.0
	_v += ((naar - plek) * (30.0 if _lus > 0.0 else 7.0) - _v * (6.0 if _lus > 0.0 else 3.6)) * STAP
	plek += _v * STAP
	_sleep()

## Vallen als een blad: heen en weer, steeds sneller omlaag, en dan de plof met een paar kleine stuiters.
func _zak() -> void:
	if _val >= 0.0:
		_val += STAP
		var t := _val / VAL_S
		if t >= 1.0:
			_val = -1.0
			ligt = true
			plek = _naar
			_wip = 0.0
			_wip_f = 0.45
			geplof.emit()
		else:
			var x := lerpf(_van.x, _naar.x, smoothstep(0.0, 1.0, t)) + sin(t * TAU * 1.15) * 17.0 * (1.0 - t)
			var y := lerpf(_van.y, _naar.y - 6.0, t * t * 0.75 + t * 0.25) - sin(t * TAU * 2.3) * 4.0 * (1.0 - t)
			_v = (Vector2(x, y) - plek) / STAP
			plek = Vector2(x, y)
	else:
		plek = _naar
		if _wip >= 0.0:
			_wip += STAP
			var over := _wip
			for w: Array in WIP:
				if over < w[0]:
					plek.y -= sin(over / w[0] * PI) * w[1] * _wip_f
					break
				over -= w[0]
			if _wip > 0.8: _wip = -1.0
	_sleep()

func _sleep() -> void:
	if _staart.is_empty(): return
	for i in range(1, _staart.size()):
		var p := _staart[i]
		var golf := sin(_t * 5.2 - i * 0.55)
		var duw := Vector2(kant * (62.0 + 34.0 * sin(_t * 1.3 - i * 0.12)), 58.0 + golf * 120.0) * maxf(0.06, wind) + Vector2(0, 46.0 * (1.0 - wind))
		_staart[i] = p + (p - _vorig[i]) * 0.955 + duw * STAP * STAP
		_vorig[i] = p
		if _staart[i].y > _grond + (i % 3):                    # op de grond blijft hij liggen waar hij valt
			_staart[i].y = _grond + (i % 3)
			_vorig[i] = Vector2(lerpf(p.x, _staart[i].x, 0.7), _staart[i].y)
	_staart[0] = plek + (_aan_ligt() if ligt else (AAN[soort] as Vector2).rotated(_hoek()))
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
	if _val >= 0.0: return clampf(cos(_val / VAL_S * TAU * 1.15) * KANTEL * 1.1, -KANTEL, KANTEL)
	return clampf(_v.x * 0.011 + kant * 0.22 * wind, -KANTEL, KANTEL)

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	if touw:
		var a := hand
		var slap := 1.0 if ligt else clampf(_val / VAL_S, 0.0, 1.0)            # zonder wind hangt het touw in een bocht op de grond
		var midden := (hand + plek) * 0.5 + Vector2(0, 14.0 + 26.0 * sin(slap * PI) + 2.0 * slap)
		for i in range(1, 15):
			var t := i / 14.0
			var b := hand.lerp(midden, t).lerp(midden.lerp(plek, t), t)
			if ligt: b += Vector2(sin(t * TAU) * 5.0, sin(t * PI) * 3.0)                   # het touw ligt in een slinger in het gras
			_lijn(a, b, Color("fff6e6", 0.8))
			a = b
	if ligt and _wip >= 0.0: draw_rect(Rect2(_naar.x - 12, _naar.y + 5, 24, 3), Color(0.29, 0.23, 0.36, 0.2))
	for i in range(1, _staart.size()): _lijn(_staart[i - 1], _staart[i], Color("fffaf0"))
	for i in lintjes:
		var k := 3 + i * 2
		if k >= _staart.size(): break
		var d := _staart[k] - _staart[k - 1]
		var s := _strik(i % LINT.size(), absf(d.x) > absf(d.y))
		draw_texture(s, (_staart[k] - s.get_size() * 0.5).round())
	var nr := STANDEN + int(kant_ligt() > 0.0) if ligt else clampi(roundi((_hoek() / KANTEL + 1.0) * 0.5 * (STANDEN - 1)), 0, STANDEN - 1)
	var doek := Platen._plaat(FILM, "doek%d#%d" % [soort, nr])
	if doek != null: draw_texture(doek.tex, plek.round() + doek.schuif)

## Een lijn van hele pixels, in stukken die rechtop of plat lopen: een lang touw is zo tien keer minder tekenwerk dan pixel voor pixel.
func _lijn(a: Vector2, b: Vector2, k: Color) -> void:
	var p := a.round()
	var q := b.round()
	var d := q - p
	var recht := absf(d.y) >= absf(d.x)
	var n := int(absf(d.x if recht else d.y)) + 1
	for i in n:
		if recht:
			var y0 := p.y + roundf(d.y * i / n)
			var y1 := p.y + roundf(d.y * (i + 1) / n)
			draw_rect(Rect2(p.x + signf(d.x) * i, minf(y0, y1), 1, maxf(1.0, absf(y1 - y0))), k)
		else:
			var x0 := p.x + roundf(d.x * i / n)
			var x1 := p.x + roundf(d.x * (i + 1) / n)
			draw_rect(Rect2(minf(x0, x1), p.y + signf(d.y) * i, maxf(1.0, absf(x1 - x0)), 1), k)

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
