# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Wat een slaper op en om heeft: een warme bontmuts (dracht `slaapmuts`), wat hij van huis meenam, en wat hij onderweg overhield. Hangt als kind onder het
## plaatje van een dier (schermen/wereld/dier.gd) en gaat bij elke houding mee; elk stuk is een Dracht, die weet waar het hoort.
##   var s := Spul.new(n)                 n = het dier; hij heeft meteen een slaapmuts op en zijn ogen dicht
##   s.zet("mus", true)                   erbij; s.zet("mus", false) = weg
##   s.punt("kop")                        waar zijn kop nu zit, vanaf zijn voetpunt (ook "bek" en "lijf")
##   s.duw(60.0)                          wat op zijn kop staat krijgt een zetje en veert na

const Dracht := preload("res://schermen/wereld/dracht.gd")
const MET_MUTS: Array[String] = ["mol", "beer"]          ## die hebben er zelf al een op

static var _waar_ogen := {}

var n: Node2D
var op := {}                       ## stuk -> Dracht
var _ogen := Sprite2D.new()
var _y := 0.0
var _veer := 0.0                   ## een muts komt altijd een tel later aan
var _v := 0.0

func _init(dier: Node2D) -> void:
	n = dier
	n.lijf().add_child(self)
	_ogen.centered = false
	_ogen.material = n.lijf().material
	add_child(_ogen)
	if not n.soort in MET_MUTS: zet("slaapmuts", true)

## Zijn ogen blijven dicht, ook in een houding die er alleen met open ogen is (gereedschap/kunst/slaap/ogen.gd zoekt uit waar ze dan zitten).
func _ogen_dicht() -> void:
	if _waar_ogen.is_empty(): _waar_ogen = Platen._json("res://beeld/slaap.json").get("ogen", {"": {}})
	var k: int = n.kijkt
	var naam := "ogen/%s/%d" % [n.atlas(), k]
	_ogen.visible = false
	var eigen := "ogen/%s/%s/%d" % [n.atlas(), n.beeld(), k]      # in deze houding staat zijn kop anders: daar zijn zijn dichte ogen apart voor getekend
	if Platen.heeft("slaap", eigen):
		var z := Platen.plaat("slaap", eigen)
		_ogen.visible = true
		_ogen.texture = z.tex
		_ogen.offset = z.schuif
		_ogen.position = Vector2.ZERO
		return
	if not k in [0, 3] or not Platen.heeft("slaap", naam): return
	var h: Array = _waar_ogen.get(n.atlas(), {}).get(n.beeld(), [99, 99, 99, 99])
	var op_ := Vector2(h[0], h[1]) if k == 0 else Vector2(h[2], h[3])
	if op_.x > 98.0:                                         # niet teruggevonden: dan zo ver als zijn kop opschoof
		if not n.beeld().left(4) in ["loop", "sjok", "sip", "prat", "kijk"]: return
		op_ = punt("kop") - Dracht.kop(n.atlas(), "rust", k, Rect2())
	var q := Platen.plaat("slaap", naam)
	_ogen.visible = true
	_ogen.texture = q.tex
	_ogen.offset = q.schuif
	_ogen.position = op_

func zet(stuk: String, ja: bool) -> void:
	if ja == op.has(stuk) or stuk == "": return
	if not ja:
		op[stuk].queue_free()
		op.erase(stuk)
		return
	if not Dracht.is_er(stuk):
		push_warning("slapers: van '%s' is geen beeld" % stuk)
		return
	op[stuk] = Dracht.new(stuk)
	op[stuk].material = n.lijf().material
	add_child(op[stuk])
	_volg()

func heeft(stuk: String) -> bool: return op.has(stuk)
func zet_materiaal(m: Material) -> void: for s: Sprite2D in [_ogen] + op.values(): s.material = m
func punt(naam: String) -> Vector2: return Dracht.punt(naam, n)
func duw(zet_: float) -> void: _v += zet_

func _volg() -> void:
	_ogen_dicht()
	for stuk: String in op: op[stuk].volg(n, _veer)

func _process(delta: float) -> void:
	var y: float = n.position.y + n.lijf().position.y       # een sprong: de muts blijft even hangen, en veert na
	if not Hoofd.rust and delta > 0.0:
		_v += (_y - y) * 5.0 - _veer * 190.0 * delta - _v * 13.0 * delta
		_veer = clampf(_veer + _v * delta, -5.0, 3.0)
	_y = y
	_volg()
