# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een rustpunt midden in een lange aflevering: verder lezen, of een andere keer. Alles is al bewaard; wie terugkomt gaat hier verder.
##   begin({})      klaar({"keuze": "verder" | "stoppen"})      terug = stoppen
## Knoppen: verder_lezen, stoppen.

func begin(_g: Dictionary) -> void:
	var s := ColorRect.new()
	s.color = Color(Stijl.INKT, 0.5)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Boek.fond(self, s)
	var p := PanelContainer.new()
	add_child(p)
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 12)
	p.add_child(k)
	var por := PratendPortret.new()
	por.zet("komma", "blij")
	if por.heeft():
		por.maat(1.0 if not ruim() else PixelVak.PX)
		var h := CenterContainer.new()
		h.custom_minimum_size.y = por.size.y
		h.add_child(por)
		por.custom_minimum_size = por.size
		k.add_child(h)
	var l := Label.new()
	l.text = "Wat hebben we al veel gelezen! Zullen we even rusten?"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Boek.houd_breed(self, l, 268.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_child(l)
	for q: Array in [["verder_lezen", "Nog even door", ""], ["stoppen", "Tot straks", "Zacht"]]:
		var b := Button.new()
		b.name = q[0]
		b.text = q[1]
		b.theme_type_variation = q[2]
		b.custom_minimum_size.y = 56.0
		b.pressed.connect(_kies.bind("verder" if q[0] == "verder_lezen" else "stoppen"))
		k.add_child(b)
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH

func _kies(wat: String) -> void:
	if is_queued_for_deletion(): return
	Geluid.speel("tik")
	klaar.emit({"keuze": wat})

func terug() -> bool:
	_kies("stoppen")
	return true
