# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## Het kleinste speelspel, met alles wat een vorm kan: lezen (elk woord een lampje), slepen, tikken, mis zijn zonder fout, hints en bewaren. Voor
## proeven, en als voorbeeld voor wie een vorm maakt.
##   "in": {"zin": [id, tekst], "manden": 3, "goed": 2, "begin": Z[], "mis": Z[]}      alles mag weg       uitkomst: "goed"

const Regels := preload("res://schermen/proefspel/regels.gd")

var _lees_uit := false
var _ligt := 0                       ## in welke mand de bal ligt; 0 = nergens
var _lampjes: Array[bool] = []
var _sleept := false
var _bal := Vector2.ZERO
var _rol := Button.new()

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.weg(in_, false, 0)
static func teksten(in_: Dictionary) -> Array:
	var g := Regels.vul(in_)
	return [["kind", g["zin"][1]]] + (g["begin"] + g["mis"]).map(func(z: Variant) -> Array: return ["dier", z[3] if z is Array else z["tekst"]])

func bouw() -> void:
	invoer = Regels.vul(invoer)
	_rol.name = "rol"
	_rol.text = "Rol!"
	_rol.pressed.connect(_op_rol)
	add_child(_rol)
	_rol.position = Vector2(size.x * 0.5 - 60.0, 110.0)
	_rol.size = Vector2(120, 54)
	if oud.get("ligt") is int: _ligt = clampi(oud["ligt"], 0, int(invoer["manden"]))      # de opslag kan kapot zijn: bool() of int() van iets raars is een fout
	_lees_uit = is_same(oud.get("gelezen"), true)
	_lampjes.resize(str(invoer["zin"][1]).split(" ").size())
	_lampjes.fill(_lees_uit)

func speel() -> void:
	if oud.is_empty() and not invoer["begin"].is_empty(): await strook.zeg(invoer["begin"])
	if not _lees_uit:
		deel = "lezen"
		strook.woord.connect(func(_z: int, n: int, _ja: bool) -> void:
			_lampjes[n] = true
			queue_redraw())
		await strook.vraag([invoer["zin"]], {"per_woord": true})
		_lees_uit = true
		bewaar.emit(toestand())
	deel = "slepen"
	strook.vel = true
	queue_redraw()

func toestand() -> Dictionary: return {"gelezen": _lees_uit, "ligt": _ligt}

func zet() -> Dictionary: return Regels.weg(invoer, _lees_uit, _ligt)[0]
func omweg() -> Dictionary:
	var goed := int(invoer["goed"])
	if not _lees_uit: return {}
	return {"tik": "rol"} if _ligt not in [0, goed] else {"sleep": ["bal", "mand%d" % (goed % int(invoer["manden"]) + 1)]}

func _op_rol() -> void:
	if bezig or not _lees_uit or strook.bezig(): return
	bezig = true
	await wacht(300)
	bezig = false
	if _ligt == int(invoer["goed"]):
		af("goed")
		return
	if not invoer["mis"].is_empty(): await strook.zeg(invoer["mis"])
	poging(false)

func _mand(i: int) -> Rect2:
	var n := int(invoer["manden"])
	return Rect2(size.x * (i - 0.5) / n - 40.0, 330.0, 80.0, 70.0)

func _vak_bal() -> Rect2:
	var m := _bal if _sleept else _mand(_ligt).get_center() - Vector2(0, 26) if _ligt > 0 else Vector2(size.x * 0.5, 240.0)
	return Rect2(m - Vector2(26, 26), Vector2(52, 52))

func vlakken() -> Dictionary:
	var uit := super()
	if not _lees_uit: return uit
	uit["bal"] = _vak_bal()
	for i in range(1, int(invoer["manden"]) + 1): uit["mand%d" % i] = _mand(i)
	return uit

func _gui_input(e: InputEvent) -> void:
	if not _lees_uit: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and _vak_bal().has_point(e.position):
			_sleept = true
			_bal = e.position
		elif not e.pressed and _sleept:
			_sleept = false
			_ligt = 0
			for i in range(1, int(invoer["manden"]) + 1): if _mand(i).grow(16).has_point(e.position): _ligt = i
			Geluid.speel("plop")
	elif e is InputEventMouseMotion and _sleept: _bal = e.position
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.LUCHT)
	for i in _lampjes.size(): draw_circle(Vector2(size.x * (i + 1.0) / (_lampjes.size() + 1.0), 90.0), 7.0, Stijl.GEEL if _lampjes[i] else Stijl.RAND)
	for i in range(1, int(invoer.get("manden", 0)) + 1): PixelVak._vorm(get_canvas_item(), _mand(i), Stijl.PAARS, 4)
	draw_circle(_vak_bal().get_center(), 24.0, Stijl.LET_OP)
