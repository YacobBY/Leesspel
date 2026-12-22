# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesKaart
extends PanelContainer
## Een zin om te lezen, op een kaartje. De kaart zelf verandert nooit van maat: wat naar voren komt groeit alleen in de tekening,
## dus er verspringt geen letter.
##   stand: "rust"    een gewone kaart
##          "voor"    deze zin leest het kind nu: geel en iets groter
##          "wijkt"   het kind leest een andere
##          "tik"     aan te tikken: geel, met een dikke onderkant als een knop
##   plat  = geen kaart maar een regel op een bord of brief

const VOOR := 3.0 * PixelVak.PX
const TIK := Color("fff1c2")

class Vak extends PixelVak:
	var groei := 0.0
	func _draw(doek: RID, vlak: Rect2) -> void:
		if vul.a > 0.01: super(doek, vlak.grow(groei))

var zin: LeesZin
var plat := false
var donker := false
var vlak := true                   ## een regel die aan de beurt is krijgt een geel vlak; op de mat met stenen niet, dat zou ze bedekken
var gehad := false                 ## deze vraag is al eens gesteld: een grijzer kaartje, zonder vinkje (dat leest een kind als "goed")
var stand := "rust":
	set(w):
		stand = w
		if Hoofd.rust or not is_inside_tree(): _naar(1.0)
		else: set_process(true)
var _vak := Vak.new()

static func maak(tekst: String, plat_ := false, gehad_ := false) -> LeesKaart:
	var k := LeesKaart.new()
	k.plat = plat_
	k.gehad = gehad_
	k.zin = LeesZin.maak(tekst)
	k.add_child(k.zin)
	var v := PixelVak.maak(Stijl.PAPIER, Stijl.RAND, marge(plat_), 0 if plat_ else 3)
	for p: String in ["vul", "rand", "licht", "donker", "diep", "hoek", "content_margin_left", "content_margin_right", "content_margin_top", "content_margin_bottom"]:
		k._vak.set(p, v.get(p))
	k.add_theme_stylebox_override("panel", k._vak)
	k._naar(1.0)
	return k

static func marge(plat_: bool) -> Vector2:
	return Vector2(6, 1) if plat_ else Vector2(13, 6)

static func hoogte(tekst: String, breed: float, plat_ := false, maat := 0) -> float:
	var m := marge(plat_)
	return LeesZin.hoogte(tekst, maat if maat > 0 else Stijl.maat_kind(), breed - 2.0 * m.x) + 2.0 * m.y + (0.0 if plat_ else 1.5 * PixelVak.PX)

func _process(delta: float) -> void:
	if _naar(1.0 - exp(-delta * 16.0)): set_process(false)

func _naar(deel: float) -> bool:
	var vul := Stijl.PAPIER
	var groei := 0.0
	var zicht := 1.0
	match stand:
		"voor":
			vul = Stijl.GEEL
			groei = VOOR
		"wijkt":
			groei = -2.0 * PixelVak.PX
			zicht = 0.45
		"tik": vul = TIK
		_: if gehad: vul = Color("e6dde4")
	if plat:
		vul = Color(Stijl.GEEL if not donker else Color("6a6291"), 1.0 if vlak and stand in ["voor", "tik"] else 0.0)
		groei = 0.0
		zicht = 1.0
	_vak.vul = _vak.vul.lerp(vul, deel)
	_vak.licht = _vak.vul.lerp(Color(1, 1, 1, _vak.vul.a), 0.55)
	_vak.donker = _vak.vul.lerp(Stijl.RAND, 0.28)
	if plat: _vak.rand = _vak.vul
	_vak.groei = lerpf(_vak.groei, groei, deel)
	modulate.a = lerpf(modulate.a, zicht, deel)
	_vak.emit_changed()
	return absf(_vak.groei - groei) < 0.05 and absf(modulate.a - zicht) < 0.01 and absf(_vak.vul.b - vul.b) + absf(_vak.vul.a - vul.a) < 0.01

## Een regel op een donker blad.
func zet_donker() -> void:
	donker = true
	zin.zet_donker()
	_naar(1.0)

## Een vriendelijk nee: even heen en weer.
func wiebel() -> void:
	if Hoofd.rust or not is_inside_tree(): return
	pivot_offset = size * 0.5
	var t := create_tween()
	for hoek: float in [0.02, -0.02, 0.01, 0.0]: t.tween_property(self, "rotation", hoek, 0.07)

func woord_op(punt: Vector2) -> int:
	return zin.woord_op(punt - zin.position)
