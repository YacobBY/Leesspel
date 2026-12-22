# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De strook water van vorm 3, van dichtbij: vijf lelies op een rij, en daarboven de kant waar een kikker zonder blad gaat zitten. In kunstpixels, met
## (0, 0) links op de kant. De kikkers zijn kinderen van deze node.

const X0 := 27.0
const STAP := 54.0
const WACHT := {"boem": Vector2(196, 7), "hik": Vector2(234, 7), "piep": Vector2(135, 7)}      ## op de kant

var stand := "lmlml"
var lelie_y := 54.0
var ruim := Rect2()                      ## wat er boven een lelie nog bij haar tikvlak hoort

var _dip: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]        ## ms: ingedrukt
var _bloei: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]      ## ms tot de bloem helemaal open is
var _kringen: Array[Dictionary] = []
var _lok := -1.0                         ## s: een lelie wiebelt, wie weet tikt er iemand op
var _tijd := 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func plek(i: int) -> Vector2: return Vector2(X0 + STAP * i, lelie_y)
## Waar de pootjes van een kikker op lelie i staan.
func zit(i: int) -> Vector2: return plek(i) + Vector2(0, 5)
func deint(i: int) -> float: return roundf(sin(_tijd * 1.5 + i * 1.3) * 1.1) + (2.0 if _dip[i] > 0.0 else 0.0)
func vlak(i: int) -> Rect2: return Rect2(X0 + STAP * (i - 0.5), lelie_y - 38.0, STAP, 60.0)

func zet_lelie(i: int, letter: String) -> void:
	if letter == "h" and stand[i] != "h" and not Hoofd.rust: _bloei[i] = 130.0
	stand = stand.left(i) + letter + stand.substr(i + 1)

func druk(i: int, ms := 130.0) -> void:
	_dip[i] = ms
	kring(plek(i) + Vector2(0, 2))

func kring(waar: Vector2) -> void:
	if not Hoofd.rust: _kringen.append({"p": waar, "t": 0.0})

func lok(ja: bool) -> void: _lok = 0.0 if ja else -1.0

func _process(delta: float) -> void:
	_tijd += delta
	if _lok >= 0.0: _lok += delta
	for i in 5:
		_dip[i] = maxf(0.0, _dip[i] - delta * 1000.0)
		_bloei[i] = maxf(0.0, _bloei[i] - delta * 1000.0)
	for k in _kringen: k["t"] += delta
	_kringen = _kringen.filter(func(k: Dictionary) -> bool: return k["t"] < 0.55)
	queue_redraw()

func _teken(naam: String, p: Vector2) -> void:
	var q := Platen.plaat("koor", naam)
	if q != null: draw_texture(q.tex, p.round() + q.schuif)

func _draw() -> void:
	_teken("dichtbij", Vector2.ZERO)
	for k in _kringen: _teken("kring#%d" % clampi(int(k["t"] / 0.55 * 4.0), 0, 3), k["p"])
	for i in 5:
		var p := plek(i) + Vector2(0, deint(i))
		if _lok >= 0.0 and int(_lok / 0.42) % 9 == i: p.y -= roundf(absf(sin(_lok / 0.42 * PI)) * 3.0)      # een rimpeltje van links naar rechts
		_teken("lelie/dicht" if _bloei[i] > 0.0 else "lelie/" + stand[i], p)
