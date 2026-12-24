# SPDX-License-Identifier: GPL-3.0-or-later
class_name Potlood
extends Control
## Het potloodje van Komma dat even schrijft: het spel is bewaard. Alleen bij een nieuwe plek of iets in de tas, hoogstens eens per minuut, en nooit
## als er iets te lezen ligt. Lukt het bewaren niet, dan staat er een briefje op zijn plaats, en probeert het spel het elke halve minuut weer.
## Hoofd hangt er een op; meer hoeft niemand te doen.

const PX := PixelVak.PX * 1.5
const OM_DE := 60.0
const DUUR := 1.9
const STIL_S := 0.8
const BRIEFJE_S := 6.0
const BRIEFJE_OM_DE := 180.0
const VOL := "Ik kan nu niets bewaren. Vraag een groot mens."
const TEKEN := ["...........rr.", "..........rrrr", ".........grrr.", "........ygg...", ".......yyy....", "......yyy.....", ".....yyy......", "....yyy.......", "...hyy........", "...hh.........", "..#..........."]
const KLEUR := {"r": Stijl.ROZE, "g": Color("b9b4c4"), "y": Color("f3c14e"), "h": Color("f6dcb8"), "#": Stijl.INKT}

var _nieuws := false
var _wacht := 0.0                    ## s tot het weer mag
var _stil := 0.0                     ## s dat het al rustig is: net na het binnenkomen zegt het maatje vaak nog iets
var _t := -1.0                       ## s dat het al schrijft; -1 = niets te zien
var _plek := ""
var _briefje := PanelContainer.new()
var _briefje_wacht := 0.0
var _weer := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(26, 18) * PX
	visible = false
	z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 1

func _ready() -> void:
	_plek = Staat.plek
	Staat.bewaard.connect(_op_bewaard)
	Staat.tas_veranderd.connect(_op_tas)
	var l := Label.new()
	l.text = VOL
	l.theme_type_variation = "Klein"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 200.0
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_briefje.add_child(l)
	_briefje.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_briefje.visible = false
	_briefje.z_index = z_index
	get_parent().add_child.call_deferred(_briefje)

func _exit_tree() -> void:
	Staat.bewaard.disconnect(_op_bewaard)
	Staat.tas_veranderd.disconnect(_op_tas)

func _op_tas() -> void:
	if not Staat.tas.is_empty(): _nieuws = true

func _op_bewaard() -> void:
	if Staat.plek != _plek and Staat.plek != "": _nieuws = true
	_plek = Staat.plek

## Is het nu rustig: rondlopen, geen blad, niemand praat, nergens een zin om te lezen, het oor doet niets?
static func rustig() -> bool:
	var h := Hoofd.nu
	if h == null or h.naam != "wereld" or h.blad() != null or h._wisselt or Oor.bezig(): return false
	if h.scherm.get("_ballon") != null: return false                       # een dier in de wereld zegt iets
	var v := Verhaal.nu
	return v == null or v._diep == 0 and v._gesprek == "" and (not is_instance_valid(v.paneel) or v.paneel._blijft)      # _blijft: alleen de naam van de plek, geen zin van het maatje

func _process(delta: float) -> void:
	_wacht -= delta
	_stil = _stil + delta if rustig() else 0.0
	_briefje_wacht -= delta
	if Spellen.vol and not Staat.dicht:
		_weer += delta
		if _weer > 30.0:
			_weer = 0.0
			Staat.bewaar(true)
	if _briefje.visible:
		if _briefje_wacht < BRIEFJE_OM_DE - BRIEFJE_S or _stil == 0.0: _briefje.hide()
	elif Spellen.vol and _briefje_wacht <= 0.0 and _stil > STIL_S:
		_briefje_wacht = BRIEFJE_OM_DE
		_briefje.reset_size()
		_briefje.position = _hoek(_briefje.size.x)
		_briefje.show()
	if _t < 0.0:
		if not _nieuws or _wacht > 0.0 or Spellen.vol or Staat.dicht or _stil < STIL_S: return
		_nieuws = false
		_wacht = OM_DE
		_t = 0.0
		position = _hoek(size.x)
		show()
	_t += minf(delta, 0.1)
	modulate.a = clampf(minf(_t / 0.15, (DUUR - _t) / 0.3), 0.0, 1.0)
	if _t >= DUUR or _stil == 0.0:
		if _t < DUUR * 0.5:                                   # weggestuurd voor iemand het zag: straks nog eens
			_nieuws = true
			_wacht = 0.0
		_t = -1.0
		hide()
	queue_redraw()

## Rechtsboven, onder de knop van het boekje.
func _hoek(breed: float) -> Vector2:
	var r := Hoofd.randen
	var rechts := (get_parent() as Control).size.x if not Hoofd.boek else Hoofd.rechts.end.x
	return Vector2(rechts - r[2] - breed - 10.0, r[1] + 66.0).round()

func schrijft() -> bool: return _t >= 0.0

func _draw() -> void:
	var ci := get_canvas_item()
	PixelVak._vorm(ci, Rect2(Vector2.ZERO, size), Stijl.RAND, 3)
	PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-PX), Stijl.PAPIER, 2)
	var hoever := clampi(int(_t / DUUR * 1.25 * 14.0), 0, 14)
	for x in hoever: draw_rect(Rect2(Vector2(3 + x, 13 + (1 if x % 4 in [1, 2] else 0)) * PX, Vector2(PX, PX)), Stijl.GELEZEN)
	var punt := Vector2(1 + mini(hoever, 10), 3 + (1 if hoever % 4 in [1, 2] else 0))
	for y in TEKEN.size():
		for x in 14: if TEKEN[y][x] != ".": draw_rect(Rect2((punt + Vector2(x, y - 1)) * PX, Vector2(PX, PX)), KLEUR[TEKEN[y][x]])
