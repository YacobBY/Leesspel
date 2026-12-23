# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De naam van het verhaal in grote pixelletters die op de wind deinen. De letters worden een keer op kunstpixels getekend en daarna
## los verplaatst, zodat ze even scherp en even grof zijn als de wereld.
##   n.toon("De wind is weg", 336.0, 110.0)      hoogstens zo breed en zo hoog (eenheden); een vierde ding = vlakken waar geen letter in mag komen (eenheden,
##                                               vanaf de linkerbovenhoek van het naambord): dan wordt de naam zo klein als nodig is
##   Naambord.past(...)                          dezelfde vier: hoe groot de letters dan worden (kunstpixels), zonder iets te tekenen
##   n.wind = 0.0                                stil: de letters hangen slordig, en vallen zwaar binnen
##   n.vlaag()                                   een windvlaag gaat er van rechts naar links doorheen      n.val()   een andere naam: de letters vallen nog eens, maar kort

const LETTER := preload("res://letters/Nunito-Bold.ttf")
const RAND := 3                         ## dikte van de rand om een letter
const DIEP := 3                         ## zoveel pixels steekt de letter naar onder uit
const GROOTST := 46                     ## letters, in kunstpixels
const KLEINST := 16
const MARGE := 8                        ## ruimte om een letter in het vel

const SLAP := [0.0, 1.0, 2.0, 0.0, 2.0, 1.0, 3.0]      ## zonder wind hangt elke letter net iets anders

var wind := 1.0
var tekst := ""

var maat := 0                           ## van de letters, in kunstpixels
var _letters: Array[Dictionary] = []    ## {"vak": in het vel, "p": plek}
var _beeld: SubViewport
var _t := 0.0
var _vlaag := 9.0
var _binnen := 0.0                      ## de letters vallen een voor een binnen
var _diep := 1.0                        ## van hoe hoog; bij een andere naam minder dan een regel, anders vallen de letters van de tweede door de eerste heen

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func vlaag() -> void:
	_vlaag = 0.0

func val() -> void:
	_binnen = 0.0
	_diep = 0.14

func toon(tekst_: String, breed: float, hoog: float, wijk: Array[Rect2] = []) -> void:
	tekst = tekst_
	for c in get_children(): c.queue_free()
	_letters.clear()
	var regels := _regels(tekst)
	maat = past(tekst, breed, hoog, wijk)
	var letter: FontFile = LETTER.duplicate()
	letter.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	letter.hinting = TextServer.HINTING_NONE
	var stap := roundi(maat * 0.92)
	var stijg := ceili(maat * 0.78)
	size = Vector2(breed, (stap * regels.size() + RAND * 2 + DIEP) * PixelVak.PX)
	_beeld = SubViewport.new()
	_beeld.transparent_bg = true
	_beeld.set("disable_3d", true)      # met set(): de eigen Godot (gereedschap/godot) heeft geen 3D, en dus deze knop niet
	_beeld.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_beeld)
	var v := _Vel.new()
	v.letter = letter
	v.maat = maat
	_beeld.add_child(v)
	var vel := Vector2i(MARGE, MARGE)
	var mooi := _langste_woord(tekst)
	for i in regels.size():
		var x := roundf((breed / PixelVak.PX - _breed(regels[i], maat)) * 0.5)
		for w in regels[i].split(" "):
			for c in w:
				var b := ceili(LETTER.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x)
				var vak := Vector2i(b + MARGE * 2, stap + MARGE * 2 + maat / 4)
				if vel.x + vak.x > 512: vel = Vector2i(MARGE, vel.y + vak.y)
				v.rij.append([c, Vector2(vel.x + MARGE, vel.y + MARGE + stijg), w == mooi])
				_letters.append({"vak": Rect2(vel, vak), "p": Vector2(x - MARGE, i * stap - MARGE + RAND)})
				vel.x += vak.x
				x += LETTER.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
			x += maat * 0.3
	_beeld.size = Vector2i(512, vel.y + stap + maat / 4 + MARGE * 3)
	queue_redraw()

static func past(tekst_: String, breed: float, hoog: float, wijk: Array[Rect2] = []) -> int:
	var regels := _regels(tekst_)
	for m in range(GROOTST, KLEINST, -1):
		var v := vakken(regels, breed, m)
		if v[-1].end.y <= hoog and v.all(func(r: Rect2) -> bool: return r.size.x <= breed and not wijk.any(func(w: Rect2) -> bool: return r.intersects(w))): return m
	return KLEINST

## Waar de letters van elke regel staan, in eenheden vanaf de linkerbovenhoek.
static func vakken(regels: Array[String], breed: float, m: int) -> Array[Rect2]:
	var uit: Array[Rect2] = []
	var stap := roundi(m * 0.92)
	for i in regels.size():
		var b := (_breed(regels[i], m) + 2.0 * RAND) * PixelVak.PX
		uit.append(Rect2(roundf((breed - b) * 0.5), stap * i * PixelVak.PX, b, (stap + RAND * 2 + DIEP) * PixelVak.PX))
	return uit

## Tekent het vel een keer: eerst de rand, dan de donkere onderkant, dan de letter zelf.
class _Vel extends Node2D:
	var letter: FontFile
	var maat := 40
	var rij: Array[Array] = []           ## [letter, voetpunt, mooi]
	func _draw() -> void:
		for r in rij:
			for dy in DIEP + 1: draw_string_outline(letter, r[1] + Vector2(0, dy), r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, RAND * 2, Stijl.RAND)
			draw_string(letter, r[1] + Vector2(0, 1), r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("fbd673") if r[2] else Color("e4d3c4"))
			draw_string(letter, r[1] + Vector2(0, -1), r[0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.GEEL.lerp(Color.WHITE, 0.35) if r[2] else Stijl.PAPIER)

static var _breedtes := {}               ## "maat|regel" -> hoe breed; het passen vraagt dezelfde vaak

static func _breed(regel: String, m: int) -> float:
	var id := "%d|%s" % [m, regel]
	if not _breedtes.has(id):
		var som := 0.0
		for w in regel.split(" "):
			for c in w: som += LETTER.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
		_breedtes[id] = som + regel.count(" ") * m * 0.3
	return _breedtes[id]

## Verdeeld over twee regels die zo gelijk mogelijk zijn; een kort of los woord blijft op een regel.
static func _regels(t: String) -> Array[String]:
	var w := t.split(" ")
	var uit: Array[String] = [t]
	var best := _breed(t, 20) if w.size() > 2 else 0.0
	for i in range(1, w.size()):
		var a := " ".join(w.slice(0, i))
		var b := " ".join(w.slice(i))
		var m := maxf(_breed(a, 20), _breed(b, 20))
		if m < best:
			best = m
			uit = [a, b]
	return uit

static func _langste_woord(t: String) -> String:
	var uit := ""
	for w in t.split(" "): if w.length() > uit.length(): uit = w
	return uit

func _process(delta: float) -> void:
	_t += delta
	_vlaag += delta
	_binnen += delta
	queue_redraw()

func _draw() -> void:
	if _beeld == null: return
	var tex := _beeld.get_texture()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * PixelVak.PX)
	for i in _letters.size():
		var l := _letters[i]
		var p: Vector2 = l["p"]
		var dy := sin(_t * 2.1 - p.x * 0.045) * 1.5 * wind
		var af := _vlaag * 300.0 - (270.0 - p.x)                    # de vlaag komt van rechts
		if af > 0.0 and af < 130.0: dy -= sin(af / 130.0 * PI) * 7.0 * wind
		var t := 1.0 if Hoofd.rust else clampf((_binnen - i * (0.035 if wind > 0.0 else 0.055)) / (0.36 if wind > 0.0 else 0.62), 0.0, 1.0)
		if wind <= 0.0:                                             # geen wind: de letters ploffen neer, stuiteren even en blijven scheef hangen
			dy = SLAP[i % SLAP.size()] * t
			if t < 0.45: dy -= (1.0 - pow(t / 0.45, 2.0)) * 110.0 * _diep
			elif t < 0.78: dy -= sin((t - 0.45) / 0.33 * PI) * minf(9.0, 40.0 * _diep)
			elif t < 1.0: dy -= sin((t - 0.78) / 0.22 * PI) * 2.0
		elif t < 1.0: dy -= pow(1.0 - t, 3.0) * 90.0 * _diep - sin(t * PI) * 5.0
		if t > 0.0: draw_texture_rect_region(tex, Rect2((p + Vector2(0, dy)).round(), l["vak"].size), l["vak"], Color(1, 1, 1, minf(1.0, t * 3.0)))
