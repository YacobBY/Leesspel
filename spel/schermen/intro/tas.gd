# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De grote reistas met Komma erin. Twee platen (achterrand en voorkant) met Komma ertussen, zodat hij er echt uit klimt.
##   tas.op_de_rug()   tas.volg(dier)       hij wiebelt mee op de rug
##   tas.neer(plek)                         met een boog in het gras, een plof, en de oren komen kijken
##   tas.wakker = 0.4                       zo ver is Komma eruit: 0 = de puntjes van zijn oren, 1 = hij zit op de rand
##   tas.duik()  tas.schrik()  tas.juich()  de oren weg en terug; rechtovereind; juichen
## In kunstpixels; (0, 0) is het voetpunt van de tas.

const Dier := preload("res://schermen/wereld/dier.gd")
const PLATEN := "res://schermen/intro/beeld/film"
const RAND := -18.0                    ## hier ligt de opening
const KOMMA := "muis@komma"
const HOOG := [24.0, 2.0]              ## Komma's voeten: zo diep onder de rand bij wakker 0 en bij wakker 1

var wakker := 0.0:
	set(w): wakker = clampf(w, 0.0, 1.0)

var _achter := Sprite2D.new()
var _voor := Sprite2D.new()
var _raam := Control.new()             ## knipt Komma af op de rand van de tas
var _muis := Sprite2D.new()
var _is := 0.0                         ## loopt `wakker` zachtjes achterna
var _houding := ""
var _t := 0.0
var _duik := 0.0
var _even := ["", 0.0]
var _vlucht := -1.0
var _van := Vector2.ZERO
var _naar := Vector2.ZERO
var _druk := 0.0                       ## de tas zakt in bij de plof
var _rug := false
var _knipper := 2.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for q: Array in [[_achter, "tas/achter"], [null, ""], [_voor, "tas/voor"]]:
		if q[0] == null:
			_raam.clip_contents = true
			_raam.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_raam.position = Vector2(-34, -84)
			_raam.size = Vector2(68, 84.0 - 14.0)
			add_child(_raam)
			_muis.centered = false
			_raam.add_child(_muis)
			continue
		var p := Platen._plaat(PLATEN, q[1])
		q[0].centered = false
		q[0].texture = p.tex
		q[0].offset = p.schuif
		add_child(q[0])
	_zet("knipper")

func op_de_rug() -> void:
	_rug = true
	wakker = 0.12
	_is = 0.12

func volg(d: Node2D) -> void:
	var wip: Vector2 = d.lijf().position
	position = d.position + Vector2(11 if d.kijkt in [2, 3] else -11, -22) + wip
	z_index = d.z_index + 1

func neer(plek: Vector2, meteen := false) -> void:
	_rug = false
	_van = position
	_naar = plek
	_vlucht = 0.0
	if meteen:
		_vlucht = -1.0
		position = plek

func duik() -> void:
	if _duik <= 0.0: _duik = 1.1

func schrik() -> void: _even = ["schrikA", 0.9]
func juich() -> void: _even = ["juichA", 1.3]
func praat() -> void: if _even[1] <= 0.0: _even = ["praatA", 1.2]

func vlak() -> Rect2:
	return Rect2(position + Vector2(-20, -31 - 24.0 * _is), Vector2(40, 34 + 24.0 * _is))

## Waar Komma's kop is, voor zijn ballon.
func kop() -> Vector2:
	return position + Vector2(0, RAND - lerpf(8.0, 36.0, _is))

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	_is = move_toward(_is, wakker, delta * 0.55)
	_duik = maxf(0.0, _duik - delta)
	_druk = maxf(0.0, _druk - delta * 3.2)
	_knipper -= delta
	if _knipper < -0.14: _knipper = randf_range(1.6, 3.4)
	if _even[1] > 0.0: _even[1] -= delta
	if _vlucht >= 0.0:
		_vlucht += delta / 0.46
		if _vlucht >= 1.0:
			_vlucht = -1.0
			position = _naar
			_druk = 1.0
			_duik = 0.9
			Geluid.speel("plof", -9.0)
			get_parent().dal.stof(_naar, 6, 18.0)
		else: position = _van.lerp(_naar, _vlucht) - Vector2(0, sin(_vlucht * PI) * 26.0)
	# de tas veert in: breder en lager
	scale = Vector2(1.0 + 0.10 * _druk, 1.0 - 0.14 * _druk)
	_komma()

func _komma() -> void:
	var h := "knipper" if _is < 0.42 or (_knipper < 0.0 and _is < 0.98) else "zit" if _is > 0.97 else "kijk" if _is < 0.7 and fmod(_t, 3.0) < 1.1 else "rust"
	if _even[1] > 0.0:
		h = _even[0]
		if h.ends_with("A") and fmod(_t, 0.32) > 0.16: h = h.trim_suffix("A") + "B"
	_zet(h)
	var diep: float = lerpf(HOOG[0], HOOG[1], _is) + sin(clampf(_duik / 0.9, 0.0, 1.0) * PI) * 16.0
	if h.begins_with("schrik"): diep += 5.0 if _is < 0.35 else -4.0      # in de film zie je alleen zijn oren: wie erin zit blijft een verrassing
	diep += 0.8 * sin(_t * 2.1)                                # hij ademt
	# slaperige oren: af en toe een schokje opzij
	var tril := roundf(sin(_t * 23.0)) if fmod(_t, 2.3) < 0.3 and _is < 0.95 else 0.0
	_muis.position = Vector2(34.0 + tril, 84.0 + RAND + roundf(diep))

func _zet(naam: String) -> void:
	if _houding == naam: return
	_houding = naam
	var q := Platen.dier("muis", naam, 0, "komma")
	if q == null: return
	_muis.texture = q.tex
	_muis.offset = q.schuif
