# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het wolkje tussen twee bewoners die met elkaar praten (gesprekjes). Ze kijken elkaar aan en praten om en om, zonder geluid; een tik laat het
## gesprekje horen. Het hangt boven hun hoofden, als kind van het toneel.
##   var p := Praatwolk.new(id, dier_a, dier_b)      p.vlak() in kunstpixels

const Dier := preload("res://schermen/wereld/dier.gd")
const OM := 1.7                        ## s per beurt

## Een van de twee kan een ding zijn: dat heeft geen kop om te draaien.
class Ding extends Node2D:
	var _vlak := Rect2()
	func _init(v: Rect2) -> void: _vlak = v
	func vlak() -> Rect2: return _vlak
	func voet() -> Vector2: return Vector2(_vlak.get_center().x, _vlak.end.y)
	func kijk_naar(_p: Vector2, _nu := false) -> void: pass
	func doe(_houding: String, _ms := 0) -> void: pass

static var _beeld: Array[Texture2D] = []

var id := ""
var mijd: Array[Rect2] = []            ## hier hangt hij niet voor: een bord dat het kind nog moet lezen
var _a: Node2D
var _b: Node2D
var _s := Sprite2D.new()
var _t := 0.0
var _beurt := 0

func _init(id_: String, a: Node2D, b: Node2D) -> void:
	id = id_
	_a = a
	_b = b
	z_index = Dier.VOOR + 5
	_s.centered = false
	add_child(_s)
	for n: Node2D in [a, b]: if n is Ding: add_child(n)
	if _beeld.is_empty():
		# twee wolkjes die in elkaar haken; dat van wie praat ligt voor en heeft de drie stippen
		var links := ["..RRRRRRRRR...........", ".RPPPPPPPPPR..........", "RPPPPPPPPPPPR.........", "RPPiPPiPPiPPRRRRRRR...", "RPPiPPiPPiPPRsssssPR..", "RPPPPPPPPPPPRPPPPPPPR.",
			"RsPPPPPPPPPsRPPPPPPPR.", ".RsssssssssRPPPPPPPPR.", "..RPPRRRRRRsPPPPPPPsR.", "..RPR...RsssssssssRR..", "..RR.....RRRRRRPPRR...", "...............RPR....", "................RR...."]
		var kleur := {"R": Stijl.RAND, "P": Stijl.PAPIER, "i": Stijl.INKT, "s": Stijl.PAARS}
		_beeld = [Dier.teken(links, kleur), Dier.teken(links.map(func(r: String) -> String: return r.reverse()), kleur)]
	_wissel()

func vlak() -> Rect2:
	return Rect2(position + _s.position, _s.texture.get_size())

func _wissel() -> void:
	var l := _a if _a.voet().x <= _b.voet().x else _b
	var r := _b if l == _a else _a
	_s.texture = _beeld[_beurt]
	var m := _s.texture.get_size()
	var bij: float = (l.vlak().get_center().x + r.vlak().get_center().x) * 0.5
	var y := minf(l.vlak().position.y, r.vlak().position.y)
	if r.vlak().position.x - l.vlak().end.x > 8.0:          # ze staan ver uit elkaar: dan hangt hij niet los in de lucht, maar boven de eerste van de twee
		bij = _a.vlak().get_center().x
		y = _a.vlak().position.y
		if not _a is Ding and _a.get("_wolk") != null: bij = _a.position.x + (25.0 if _b.voet().x >= _a.voet().x else -25.0)      # die heeft zelf ook een wolkje: ernaast, aan de kant van de ander
	position = Vector2(bij - m.x * 0.5, y - m.y + 2.0).round()
	for v in mijd: if minf(v.size.x, v.size.y) > 14.0 and v.grow(-6.0).intersects(Rect2(position, m)): position.y = v.position.y - m.y - 1.0      # erboven
	position.y = maxf(position.y, 4.0)
	l.kijk_naar(r.voet())
	r.kijk_naar(l.voet())
	(l if _beurt == 0 else r).doe("praat", int(OM * 700.0))

func _process(delta: float) -> void:
	if Hoofd.rust or not is_instance_valid(_a) or not is_instance_valid(_b): return
	_t += delta
	_s.position.y = 1.0 if fmod(_t, 1.2) < 0.6 else 0.0
	if _t < OM: return
	_t = 0.0
	_beurt = 1 - _beurt
	if Hoofd.nu == null or Hoofd.nu.blad() == null: _wissel()
