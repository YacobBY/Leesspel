# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het briefje bij het pakje: een knopje linksboven; een tik legt het groot neer, nog een tik (of een tik op het papier) en het is weer weg. Het blijft
## liggen terwijl het kind de borden leest: dan ligt de weg erboven. Bij de tweede hint staat de regel van deze splitsing vet.

var regels: Array = []
var knop := Button.new()
var ligt := false
var nu := -1                      ## deze regel hoort bij de splitsing van nu; -1 = dat moet het kind zelf vinden
var _vel := PanelContainer.new()
var _tekst: Array[Label] = []

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	knop.name = "briefje"
	knop.theme_type_variation = "Rond"
	knop.pressed.connect(func() -> void:
		Geluid.speel("papier")
		if ligt: dicht()
		else: open(-1))

func _ready() -> void:
	var q := Platen.plaat("slee", "briefje")
	if q != null:
		knop.icon = q.tex
		knop.expand_icon = true
		knop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		knop.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_vel)
	add_child(knop)
	_vel.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(14, 10), 2))
	_vel.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed: dicht())
	var kolom := VBoxContainer.new()
	kolom.mouse_filter = MOUSE_FILTER_IGNORE
	kolom.add_theme_constant_override("separation", 2)
	_vel.add_child(kolom)
	for r: String in regels:
		var l := Label.new()
		l.text = r
		l.mouse_filter = MOUSE_FILTER_IGNORE
		kolom.add_child(l)
		_tekst.append(l)
	_vel.hide()

func leg(maat: Vector2) -> void:
	size = maat
	knop.size = Vector2(56, 52)
	knop.position = Vector2(Hoofd.randen[0] + 14.0, Hoofd.randen[1] + 78.0) if not Hoofd.boek else Vector2(90.0, Hoofd.randen[1] + 12.0)      # in het boek naast het maatje
	# zo groot als het past: elke regel blijft een regel, en onder het papier zie je de twee borden op de kaartjes
	var letters := 24
	while letters > 16 and regels.any(func(r: String) -> bool: return Stijl.LEES_VET.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x > maat.x - 56.0): letters -= 1
	for l in _tekst: l.add_theme_font_size_override("font_size", letters)
	_vel.size = Vector2(maat.x - 24.0, 0.0)
	_vel.position = Vector2(12.0, knop.position.y + (58.0 if not Hoofd.boek else 70.0))

func open(regel: int) -> void:
	ligt = true
	nu = regel
	for i in _tekst.size():
		_tekst[i].add_theme_font_override("font", Stijl.LEES_VET if i == nu else Stijl.LEES)
		_tekst[i].add_theme_color_override("font_color", Stijl.INKT if nu < 0 or i == nu else Color(Stijl.INKT, 0.55))
	_vel.show()
	if Hoofd.rust or not is_inside_tree(): return
	_vel.pivot_offset = Vector2(28, -20)
	_vel.scale = Vector2(0.3, 0.3)
	create_tween().tween_property(_vel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func dicht() -> void:
	ligt = false
	nu = -1
	_vel.hide()
