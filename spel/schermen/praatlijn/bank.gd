# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het vel onderin als er niet gelezen wordt: de zin die in het blikje zit, met daaronder de koppen van wie er mee wil doen, of (de zin is op reis) `Verder`.
## Tekent alleen; praatlijn.gd vraagt `vlakken()` en `kop_op()`, en zegt wie er op een paal staat.
const Gesprek := preload("res://schermen/gesprek/gesprek.gd")
const HOOG := 196.0
const GAT := 4.0

class Kop:
	var dier := ""
	var midden := Vector2.ZERO
	var maat := 64.0
	var weg := false                    ## staat op een paal, of hangt aan je vinger
	var y := 0.0                        ## springt op
	var k := 1.0                        ## grootte
	var praat := 0.0
	var knipper := randf_range(1.0, 5.0)

signal verder()

var koppen: Array[Kop] = []
var gezien: Array = []                  ## van deze dieren kent het kind de kwaal: dan hangt het plaatje erbij
var vrij := false
var toon_koppen := false
var _vel := Gesprek.Vel.new()
var _zin: LeesZin
var _knop := Button.new()
var _andere := Button.new()
var _klaar := Button.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for r: Array in [[_knop, "verder", "Verder", ""], [_andere, "andere", "", "Rond"], [_klaar, "klaar", "", "Rond"]]:
		var b: Button = r[0]
		b.name = r[1]
		b.text = r[2]
		b.theme_type_variation = r[3]
		b.hide()
		add_child(b)
	_knop.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	PixelIcoon.op(_knop, "verder")
	_knop.pressed.connect(func() -> void: verder.emit())
	Paneel.pictogram(_andere, "nogeens", "...")
	Paneel.pictogram(_klaar, "klaar", "Klaar")

func zet(dieren: Array) -> void:
	for d: String in dieren:
		var k := Kop.new()
		k.dier = d
		koppen.append(k)
	leg()

func zet_zin(tekst: String) -> void:
	if _zin != null: _zin.queue_free()
	_zin = LeesZin.maak(tekst, Stijl.maat_dier())
	_zin.alignment = FlowContainer.ALIGNMENT_CENTER
	add_child(_zin)
	leg()

## Een tik op een woord van de zin spelt het. Niet zolang er iemand praat: dan ligt zijn vel eroverheen.
func zet_tikbaar(ja: bool) -> void:
	if _zin != null: _zin.tikbaar = ja

## `wat`: "koppen" (kiezen), "reis" (de zin is onderweg: alleen de knop Verder), of "" (weg).
func toon(wat: String) -> void:
	visible = wat != ""
	toon_koppen = wat == "koppen"
	_knop.visible = false
	_andere.visible = toon_koppen and vrij
	_klaar.visible = toon_koppen and vrij
	queue_redraw()

func toon_verder(ja: bool) -> void:
	_knop.visible = ja

## Ze springen een voor een op: kies mij!
func groet() -> void:
	if Hoofd.rust: return
	for i in koppen.size():
		var t := create_tween()
		t.tween_interval(i * 0.07)
		koppen[i].k = 0.2
		t.tween_method(func(q: float) -> void: koppen[i].k = q, 0.2, 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func wip(dier: String, hoog := 10.0) -> void:
	for k in koppen: if k.dier == dier and not Hoofd.rust:
		k.praat = 0.5
		var t := create_tween()
		t.tween_method(func(q: float) -> void: k.y = q, 0.0, hoog, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_method(func(q: float) -> void: k.y = q, hoog, 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func zet_weg(dier: String, ja: bool) -> void:
	for k in koppen: if k.dier == dier: k.weg = ja
	queue_redraw()

func midden(dier: String) -> Vector2:
	for k in koppen: if k.dier == dier: return k.midden
	return size * 0.5

func kop_op(q: Vector2) -> String:
	if not visible or not toon_koppen: return ""
	for k in koppen: if Rect2(k.midden, Vector2.ZERO).grow(k.maat * 0.5 + 2.0).has_point(q): return k.dier
	return ""

func bovenkant() -> float:
	if Hoofd.boek: return roundf(size.y * (1.0 - Gesprek.VEL_BOEK))      # even hoog als het vel van de strook
	return size.y - HOOG - Hoofd.randen[3]

func leg() -> void:
	var top := bovenkant()
	var breed := size.x - 24.0
	var naast := 54.0 if vrij else 0.0
	var h := LeesZin.hoogte(_zin.zin, Stijl.maat_dier(), breed - naast) if _zin != null else 33.0
	if _zin != null:
		_zin.size = Vector2(breed - naast, h)
		_zin.position = Vector2(12.0, top + 12.0)
	_andere.size = Vector2(46, 46)
	_andere.position = Vector2(size.x - 12.0 - 46.0, top + 8.0)
	_knop.size = Vector2(breed, LeesRonde.KNOP_HOOG)
	_knop.position = Vector2(12.0, size.y - Hoofd.randen[3] - (12.0 if not Hoofd.boek else 15.0) - LeesRonde.KNOP_HOOG)      # in het boek precies waar die van de strook ligt
	var y0 := top + 14.0 + h
	var ruim := size.y - Hoofd.randen[3] - 10.0 - y0
	var n := koppen.size() + (1 if vrij else 0)
	if n == 0: return
	var rijen := 2 if n > (4 if Hoofd.boek else 5) else 1
	var per := ceili(float(n) / rijen)
	var groot := 72.0 if Hoofd.boek else 64.0 if rijen == 1 else 58.0
	var maat := minf(minf(groot, (breed - GAT * (per - 1)) / per), (ruim - GAT * rijen) / rijen)
	var stap := minf(maat + 16.0, (breed - maat) / maxf(1.0, per - 1.0))
	for i in n:
		var rij := i / per
		var in_rij := mini(per, n - rij * per)
		var m := Vector2(size.x * 0.5 + (i % per - (in_rij - 1) * 0.5) * stap, y0 + (ruim - rijen * maat - (rijen - 1) * GAT) * 0.5 + maat * 0.5 + rij * (maat + GAT))
		if i < koppen.size():
			koppen[i].midden = m
			koppen[i].maat = maat
		else:
			_klaar.size = Vector2(maat, maat)
			_klaar.position = m - _klaar.size * 0.5
	queue_redraw()

func vlakken() -> Dictionary:
	var uit := {}
	if visible and toon_koppen: for k in koppen: uit["kop_" + k.dier] = Rect2(k.midden - Vector2.ONE * k.maat * 0.5, Vector2.ONE * k.maat)
	return uit

func _process(delta: float) -> void:
	if not visible or not toon_koppen: return
	for k in koppen:
		k.knipper -= delta
		k.praat -= delta
		if k.knipper < -0.14: k.knipper = randf_range(2.0, 6.0)
	queue_redraw()

func _draw() -> void:
	var top := bovenkant()
	draw_style_box(_vel, Rect2(0, top, size.x, size.y - top))
	if not toon_koppen: return
	var s := maxf(0.01, get_viewport().get_final_transform().get_scale().x)
	for k in koppen:
		if k.weg:
			_kop("kop/leeg", k.midden, _fijn(k.maat, 64.0, s), Color(1, 1, 1, 0.55))
			continue
		var stand := 1 if k.praat > 0.0 else (2 if k.knipper < 0.0 else 0)
		_kop("kop/%s/%d" % [k.dier, stand], k.midden - Vector2(0, k.y), _fijn(k.maat, 64.0, s) * k.k)
		if k.dier in gezien:
			var naam: String = "kwaal/" + load("res://schermen/praatlijn/regels.gd").KWAAL[k.dier]
			_kop(naam, k.midden + Vector2(k.maat * 0.34, k.maat * 0.36 - k.y), maxf(1.0, roundf(k.maat / 60.0 * s)) / s * k.k)

## Eenheden per kunstpixel, op hele echte pixels.
static func _fijn(maat: float, px: float, s: float) -> float:
	return maxf(1.0, roundf(maat / px * s)) / s

func _kop(naam: String, m: Vector2, k: float, kleur := Color.WHITE) -> void:
	var q := Platen.plaat("lijn", naam)
	if q != null: draw_texture_rect(q.tex, Rect2(m + q.schuif * k, q.maat() * k), false, kleur)
