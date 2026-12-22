# SPDX-License-Identifier: GPL-3.0-or-later
class_name PixelVak
extends StyleBox
## Een vlak met trapjes als hoeken, in dezelfde pixels als de wereld: 1 kunstpixel = 4/3 eenheid (270 kunstpixels op 360 breed).
## Rand rondom, een lichte streep boven en een donkere onder, zodat een knop dikte heeft.

const PX := 4.0 / 3.0
## Per hoekmaat: hoeveel pixels elke rij van boven af inspringt.
const TRAP := {0: [], 1: [1], 2: [2, 1], 3: [3, 1, 1], 4: [4, 2, 1, 1], 5: [5, 3, 2, 1, 1]}

var vul := Color.WHITE
var rand := Color.BLACK
var licht := Color.TRANSPARENT
var donker := Color.TRANSPARENT
var hoek := 4
var dik := 2                     ## van de rand, in kunstpixels
var diep := 3                    ## hoogte van de donkere streep onder

static func maak(vul_: Color, rand_: Color, marge := Vector2(16, 10), diep_ := 3, hoek_ := 4) -> PixelVak:
	var v := PixelVak.new()
	v.vul = vul_
	v.rand = rand_
	v.licht = vul_.lerp(Color.WHITE, 0.55)
	v.donker = vul_.lerp(rand_, 0.28)
	v.diep = diep_
	v.hoek = hoek_
	v.content_margin_left = marge.x
	v.content_margin_right = marge.x
	v.content_margin_top = marge.y
	v.content_margin_bottom = marge.y + diep_ * PX * 0.5
	return v

func _draw(doek: RID, vlak: Rect2) -> void:
	_vorm(doek, vlak, rand, hoek)
	var binnen := vlak.grow(-dik * PX)
	if binnen.size.x <= 0.0 or binnen.size.y <= 0.0: return
	var klein := maxi(hoek - 1, 0)
	if diep > 0 and donker.a > 0.0:
		_vorm(doek, binnen, donker, klein)
		binnen.size.y -= diep * PX
	_vorm(doek, binnen, vul, klein)
	if licht.a > 0.0:
		var in_ := (klein + 1) * PX
		RenderingServer.canvas_item_add_rect(doek, Rect2(binnen.position + Vector2(in_, PX), Vector2(maxf(0.0, binnen.size.x - 2.0 * in_), PX)), licht)

static func _vorm(doek: RID, r: Rect2, kleur: Color, hoek_: int) -> void:
	var trap: Array = TRAP[clampi(hoek_, 0, 5)]
	var n := trap.size()
	for i in n:
		var b := Rect2(r.position + Vector2(trap[i], i) * PX, Vector2(r.size.x - 2.0 * trap[i] * PX, PX))
		RenderingServer.canvas_item_add_rect(doek, b, kleur)
		b.position.y = r.end.y - (i + 1) * PX
		RenderingServer.canvas_item_add_rect(doek, b, kleur)
	RenderingServer.canvas_item_add_rect(doek, Rect2(r.position.x, r.position.y + n * PX, r.size.x, r.size.y - 2.0 * n * PX), kleur)
