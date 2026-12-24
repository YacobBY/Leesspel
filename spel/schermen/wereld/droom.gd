# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Boven een slaper: belletjes die van zijn kop opstijgen, en een wolkje met waar hij van droomt. Elk woord dat hij hoort springt erin: dan zwelt het op.
##   var d := Droom.new(spul, "droom_brood")      d.woord()      d.knap()      d.tik()

const TERUG := 1.6                 ## s zonder woord en het wolkje zakt weer in

var spul: Node2D
var plaat := ""
var kant := 1.0                    ## 1 = rechts boven zijn kop, -1 = links
var duw := 0.0                     ## naar deze kant, want daarnaast hangt een ander wolkje; 0 = maakt niet uit
var op := Vector2.ZERO             ## het midden van het wolkje nu, in kunstpixels van de plek
var _vol := 0.0                    ## 0 tot 2: hoe groot
var _doel := 0.0
var _stil := 0.0
var _t := randf() * 5.0
var _bel: Array[Dictionary] = []
var _wip := 0.0
var _volgende := 0.4
var _opzij := 0.0
var _open := 0.0                   ## 0 = dicht, 1 = open

func _init(s: Node2D, plaat_: String) -> void:
	spul = s
	plaat = plaat_
	z_as_relative = false
	z_index = 4005

## Er komt een woord binnen.
func woord() -> void:
	if not is_instance_valid(spul): return
	spul.duw(-26.0)                                         # zijn muts wipt mee
	_doel = minf(2.0, _doel + 0.5)
	_stil = 0.0
	_wip = 1.0
	_belletje(2)

## Hij heeft het gehoord: het wolkje springt terug naar klein, met een handvol belletjes.
func knap() -> void:
	_doel = 0.0
	_wip = 1.4
	for i in 6: _belletje(randi() % 4)

## Het kind tikt hem aan: een dikke bel die even groeit en dan knapt.
func tik() -> void:
	_wip = 1.0
	_belletje(3)
	_belletje(1)

func weg(ja := true) -> void: _doel = -1.0 if ja else 0.0

func _belletje(maat: int) -> void:
	if Hoofd.rust: return
	_bel.append({"p": _kop() + Vector2(randf_range(-7, 7), randf_range(-3, 3)), "m": maat, "t": 0.0, "s": randf_range(1.5, 2.6), "f": randf() * TAU, "v": randf_range(9.0, 15.0) - maat})

func _kop() -> Vector2:
	var n: Node2D = spul.n
	return n.position + n.lijf().position + spul.punt("kop") + Vector2(0, -10)

func _process(delta: float) -> void:
	if not is_instance_valid(spul):                          # de wereld zette hem opnieuw neer
		queue_free()
		return
	visible = spul.is_visible_in_tree() and spul.n.modulate.a > 0.4
	_t += delta
	_stil += delta
	if _doel > 0.0 and _stil > TERUG: _doel = maxf(0.0, _doel - delta * 1.5)
	_vol = move_toward(_vol, maxf(0.0, _doel), delta * 9.0)
	_open = move_toward(_open, 0.0 if _doel < 0.0 or plaat == "" else 1.0, delta * 5.0) if not Hoofd.rust else (0.0 if _doel < 0.0 or plaat == "" else 1.0)
	_wip = maxf(0.0, _wip - delta * 3.4)
	_volgende -= delta
	if _volgende < 0.0:
		_volgende = randf_range(0.55, 1.2)
		_belletje([0, 1, 1, 2][randi() % 4])
	for b in _bel: b["t"] += delta
	_bel = _bel.filter(func(b: Dictionary) -> bool: return b["t"] < b["s"] + 0.14)
	queue_redraw()

## Het wolkje hangt rechts, en links als het daar uit beeld zou vallen.
func _ruimte(x: float) -> float:
	var raam := (get_parent().get_parent() as Control).get_global_rect()      # het venster waar de plek in ligt
	var hier := get_global_transform() * Vector2(x, 0.0)
	var rand := 42.0 * get_global_transform().x.x
	if hier.x > raam.end.x - rand: return -1.0
	if hier.x < raam.position.x + rand: return 1.0
	var wil := duw if duw != 0.0 else 1.0
	return -wil if _hangt_daar(wil) and not _hangt_daar(-wil) else wil

## Hangt daar al een pijl of een praatwolkje, of staat er een ander dier? Dan is de andere kant beter.
func _hangt_daar(k: float) -> bool:
	var w := get_parent().get_parent().get_parent()
	if w == null or not w.has_method("op_scherm"): return false
	var vak := Rect2(_kop() + Vector2(k * (17.0 + _opzij) - 19.0, -34.0), Vector2(38, 32))
	for p: Node2D in (w.get("_pijlen") as Dictionary).values(): if p.visible and vak.grow(9.0).has_point(p.get_meta("px", p.position)): return true
	for n: Node2D in (w.get("_dieren") as Dictionary).values(): if n != spul.n and n.visible and vak.grow(-5.0).intersects((n.call("vlak") as Rect2).grow(-5.0)): return true      # daar staat iemand: die is aan te tikken
	var praat: Variant = w.get("_praatwolk")
	return is_instance_valid(praat) and praat != null and (praat as Node2D).visible and vak.intersects((praat as Object).call("vlak"))

func _teken(naam: String, p: Vector2) -> void:
	var q := Platen.plaat("slaap", naam)
	if q != null: draw_texture(q.tex, p.round() + q.schuif)

func _draw() -> void:
	if not is_instance_valid(spul): return
	for b in _bel:
		var p: Vector2 = b["p"] + Vector2(sin(b["f"] + b["t"] * 2.6) * 3.0, -b["t"] * b["v"] - 4.0)
		if b["t"] < b["s"]: _teken("belletje#%d" % mini(b["m"], int(b["t"] * 9.0)), p)
		elif b["m"] > 0: _teken("belletje_pats#%d" % (0 if b["m"] < 3 else 1), p)
	if _open < 0.05: return
	var kop := _kop()
	var m := clampi(roundi(_vol), 0, 2)
	kant = move_toward(kant, _ruimte(kop.x), 0.12)
	_opzij = move_toward(_opzij, 9.0 if duw != 0.0 else 0.0, 0.5)
	op = kop + Vector2(kant * (17.0 + m * 2.0 + _opzij), -17.0 - m * 2.0 + sin(_t * 1.5) * 1.6 - sin(_wip * PI) * 3.0)
	for i in 2: _teken("belletje#%d" % (1 + i), kop.lerp(op, 0.26 + 0.24 * i) + Vector2(kant * -2.0, 2.0))      # het staartje van het wolkje
	if _open < 0.6: return
	_teken("droomwolk/%d#%d" % [m, int(_t * 1.6) % 2], op)
	_teken(plaat, op + Vector2(1.0 if _wip > 0.5 else 0.0, roundf(sin(_t * 2.2))))
