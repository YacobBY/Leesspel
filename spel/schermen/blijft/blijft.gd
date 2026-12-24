# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het kind speelde een verhaal nog eens en koos iets anders: welke bladzij komt er in het boek? Een vraag voor alles samen.
##   begin({"aflevering": "aflevering2"})      klaar({"blijft": "oud" | "nieuw"})      terug = oud
## Knoppen: blijft_oud, blijft_nieuw (ook een tik op de bladzij zelf).

var _afl := ""

func begin(g: Dictionary) -> void:
	_afl = str(g.get("aflevering", ""))
	Hoofd.nu.gedraaid.connect(_bouw)
	_bouw()

func _bouw() -> void:
	for k in get_children():
		remove_child(k)
		k.queue_free()
	var f := ColorRect.new()
	f.color = Stijl.LUCHT
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(f)
	Boek.fond(self, f)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := veilig()
	var afl := _afl
	var kop := Label.new()
	kop.text = "Welke plak ik in ons boek?"
	kop.theme_type_variation = "Kop"
	kop.add_theme_font_size_override("font_size", 22)
	kop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var breed := floorf((minf(size.x, 520.0) - 36.0) * 0.5)
	var links := (size.x - 2.0 * breed - 12.0) * 0.5
	var nieuw := Bladzij.maak(afl, breed, true)
	var klad: Dictionary = Staat.verhaal.get("dal", {})
	Staat.verhaal["dal"] = {}                                # zo was het eerst
	var oud := Bladzij.maak(afl, breed)
	Staat.verhaal["dal"] = klad
	var hoog := maxf(oud.size.y, nieuw.size.y)
	var top := v.position.y + (0.0 if not Boek.op_papier(self) else roundf(maxf(0.0, v.size.y - 96.0 - hoog - 90.0) * 0.42))      # in het boek staat het in het midden van de bladzij
	kop.position = Vector2(0.0, top + 16.0)
	kop.size = Vector2(size.x, 34.0)
	add_child(kop)
	for q: Array in [[oud, "blijft_oud", "Zo was het eerst.", links], [nieuw, "blijft_nieuw", "Zo is het nu.", links + breed + 12.0]]:
		var b: Bladzij = q[0]
		b.size.y = hoog
		b.position = Vector2(q[3], top + 96.0)
		add_child(b)
		var l := Label.new()
		l.text = q[2]
		l.add_theme_font_size_override("font_size", 18)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(q[3], top + 64.0)
		l.size = Vector2(breed, 28.0)
		add_child(l)
		var k := Button.new()
		k.name = q[1]
		k.text = "Deze"
		k.position = Vector2(q[3], b.position.y + hoog + 14.0)
		k.size = Vector2(breed, 56.0)
		k.pressed.connect(_kies.bind(str(q[1]).trim_prefix("blijft_")))
		add_child(k)
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		b.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _kies(str(q[1]).trim_prefix("blijft_")))

func _kies(wat: String) -> void:
	if is_queued_for_deletion(): return
	Geluid.speel("kies")
	klaar.emit({"blijft": wat})

func terug() -> bool:
	_kies("oud")
	return true
