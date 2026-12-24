# SPDX-License-Identifier: GPL-3.0-or-later
class_name Voorbij
extends CanvasLayer
## Iets dat over het hele scherm voorbij komt, ook als er een blad ligt, en zichzelf opruimt.
##   Voorbij.vlokjes("steen_buiten")         er dwarrelen vlokjes uit het vakje van de tas waar dit in zit       (gevolg `beeld vlokjes`)
##   await Voorbij.fotos()                   de foto's uit het plakboek waaien een voor een voorbij, met woorden erachteraan; een tik en het gaat vlugger
##                                           (gevolg `blad plakboek {"waai": true}`)

const PX := PixelVak.PX
const FOTO_S := 3.4                       ## zo lang doet een foto erover
const OM_S := 1.1                         ## zoveel later komt de volgende
const VLOK_S := 3.2
const WOORDEN := ["woord_vliegt#0", "deeltje/woord#0", "deeltje/woord#1", "woord_vliegt#1", "deeltje/woord#2", "deeltje/woord#0"]

var _doek := Control.new()
var _t := 0.0
var _vlug := 1.0
var _duur := 0.0
var _fotos: Array[Texture2D] = []
var _uit := ""                            ## uit dit vakje dwarrelt het
var _begonnen := -1

signal _voorbij()

static func vlokjes(voorwerp: String) -> void:
	var v := Voorbij.new()
	v._uit = voorwerp
	v._begin(VLOK_S)

static func fotos() -> void:
	var v := Voorbij.new()
	for a in Hoofd.verhalen():
		if a["id"] != str(Staat.verhaal.get("aflevering", "")) and not Dal.bladzij(a["id"]).is_empty():      # wat het kind oversloeg heeft een vaste plaat
			var t := Bladzij.foto(a["id"])
			v._fotos.append(t if t != null else Bladzij.vaste_plaat(a["id"]))
	v._fotos.assign(v._fotos.filter(func(t: Texture2D) -> bool: return t != null))
	v._begin(FOTO_S + OM_S * (v._fotos.size() - 1) if not v._fotos.is_empty() else 0.0)
	await v._voorbij

func _begin(duur: float) -> void:
	layer = 20
	_duur = 0.0 if Hoofd.rust else duur
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE if _fotos.is_empty() else Control.MOUSE_FILTER_STOP
	_doek.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_doek.draw.connect(_teken)
	_doek.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed: _vlug = 3.0)
	add_child(_doek)
	_doek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Hoofd.nu.gedraaid.connect(_leg)
	_leg()
	Hoofd.nu.add_child(self)

## In het boek waait het over de twee bladzijden, niet over de tafel.
func _leg() -> void:
	_doek.clip_contents = Hoofd.boek
	if not Hoofd.boek: _doek.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_doek.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_doek.position = Hoofd.links.position
		_doek.size = Hoofd.links.merge(Hoofd.rechts).size

func _process(delta: float) -> void:
	_t += delta * _vlug
	_doek.queue_redraw()
	var nr := int(_t / OM_S)
	if nr > _begonnen and nr < _fotos.size():
		_begonnen = nr
		Geluid.speel("papier" if nr > 0 else "windvlaag")
	if _t < _duur: return
	set_process(false)
	queue_free()                              # eerst dit: wie erop wachtte gaat meteen verder, en ruimt misschien alles op
	_voorbij.emit()

func _teken() -> void:
	if _uit != "": _teken_vlokjes()
	for i in _fotos.size(): _teken_foto(i, (_t - i * OM_S) / FOTO_S)

## Van rechtsonder in een golf naar linksboven, en onderweg wiebelt hij.
func _baan(i: int, d: float) -> Vector2:
	var m := _doek.size
	var hoog: float = m.y * [0.34, 0.22, 0.42, 0.28, 0.36][i % 5]
	return Vector2(lerpf(m.x + 130.0, -130.0, d), hoog + (0.5 - d) * m.y * 0.22 + sin(d * TAU * 1.5 + i) * 26.0)

func _teken_foto(i: int, d: float) -> void:
	if d <= 0.0 or d >= 1.6: return
	for k in WOORDEN.size():                                  # de woorden komen erachteraan
		var q := Paneel.plaat(WOORDEN[(k + i) % WOORDEN.size()])
		var e := d - 0.13 - 0.045 * k
		if q == null or e <= 0.0 or e >= 1.0: continue
		var p := _baan(i, e) + Vector2(0.0, sin(e * 40.0 + k * 1.7) * 9.0 + (k % 3 - 1) * 20.0)
		_doek.draw_texture_rect(q.tex, Rect2((p / PX).round() * PX, q.maat() * PX * 1.5), false)
	if d >= 1.0: return
	var b := Vector2(Bladzij.FOTO) * 0.8
	_doek.draw_set_transform(_baan(i, d).round(), sin(d * TAU * 1.5 + i * 2.0) * 0.16)
	PixelVak._vorm(_doek.get_canvas_item(), Rect2(-b * 0.5, b).grow_individual(7, 7, 7, 16), Stijl.RAND, 0)
	_doek.draw_rect(Rect2(-b * 0.5, b).grow_individual(7.0 - PX, 7.0 - PX, 7.0 - PX, 16.0 - PX), Color("fff8e8"))
	_doek.draw_texture_rect(_fotos[i], Rect2(-b * 0.5, b), false)
	_doek.draw_set_transform(Vector2.ZERO)

## Van opzij komt het vakje van de tas even tevoorschijn; daar stijgen de vlokjes uit op, en zakken weer.
func _teken_vlokjes() -> void:
	var m := _doek.size
	var op := smoothstep(0.0, 0.25, _t) * (1.0 - smoothstep(VLOK_S - 0.4, VLOK_S, _t))
	var vak := Rect2(m.x - 70.0 * op, m.y * 0.6, 60.0, 60.0)
	for i in 14:
		var t := (_t - 0.25 - i * 0.12) / 2.0
		var q := Paneel.plaat("vlokje#%d" % (i % 3))
		if q == null or t <= 0.0 or t >= 1.0: continue
		var p := vak.get_center() + Vector2((i * 37 % 100 - 78) * 1.7 * t + sin(t * 9.0 + i) * 8.0, -170.0 * sin(t * PI * 0.8) - 20.0)
		_doek.draw_texture_rect(q.tex, Rect2((p / PX).round() * PX, q.maat() * PX), false, Color(1, 1, 1, minf(1.0, (1.0 - t) * 4.0)))
	PixelVak._vorm(_doek.get_canvas_item(), vak, Stijl.RAND, 3)
	PixelVak._vorm(_doek.get_canvas_item(), vak.grow(-2.0 * PX), Stijl.PAPIER, 2)
	Paneel.teken(_doek, "tas/" + _uit, vak.get_center() + Vector2(sin(_t * 30.0) * 1.5, 0.0))
