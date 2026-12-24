# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een naam typen op grote letters in beeld; het toetsenbord van het toestel komt er niet aan te pas (een echt toetsenbord mag wel).
##   begin({"vraag": "Hoe heet jij?", "naam": ""})      klaar({"naam": "Sam"}), {"naam": ""} bij "Sla over", {} bij dicht of de terugknop
## De eerste letter wordt vanzelf een hoofdletter. Knoppen: letter_a .. letter_z, letter_spatie, letter_wis, klaar, over, dicht.

const Gesprek := preload("res://schermen/gesprek/gesprek.gd")
const VRAAG := "Hoe heet jij?"
const KOLOM := 7
const TUSSEN := 5.0

var _naam := ""
var _komma := PratendPortret.new()
var _ballon := SpreekBallon.nieuw()
var _strook := Panel.new()
var _tekst := Label.new()
var _toetsen: Array[Button] = []
var _klaar := Button.new()
var _over := Button.new()
var _dicht := Button.new()
var _open_ms := Time.get_ticks_msec()
var _t := 0.0

func begin(g: Dictionary) -> void:
	_naam = str(g.get("naam", "")).left(Spellen.LETTERS)
	var vel := Panel.new()
	vel.add_theme_stylebox_override("panel", Gesprek.Vel.new())
	vel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vel)
	Boek.fond(self, vel)
	vel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_komma)
	_komma.zet("muis@komma", "blij")
	_komma.maat(PixelVak.PX)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.links = true
	_ballon.punt = 0.5
	_ballon.zeg(str(g.get("vraag", VRAAG)))
	_ballon.zin().tikbaar = true
	add_child(_ballon)
	_strook.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_strook)
	_tekst.add_theme_font_override("font", Stijl.LEES_VET)
	_tekst.add_theme_font_size_override("font_size", 32)
	_tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tekst.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_strook.add_child(_tekst)
	_tekst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 28:
		var id := String.chr(97 + i) if i < 26 else "spatie" if i == 26 else "wis"
		var k := Button.new()
		k.name = "letter_" + id
		k.theme_type_variation = "Rond"
		if i < 26:
			k.text = id
			k.add_theme_font_override("font", Stijl.LEES)
			k.add_theme_font_size_override("font_size", 27)
		elif i == 27:
			PixelIcoon.op(k, "wis")
			k.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else: k.draw.connect(func() -> void:                   # een spatie: een streepje onderaan, zoals op een echt toetsenbord
			k.draw_rect(Rect2(12.0, k.size.y * 0.62, k.size.x - 24.0, 4.0), Stijl.INKT)
			for x: float in [12.0, k.size.x - 16.0]: k.draw_rect(Rect2(x, k.size.y * 0.62 - 6.0, 4.0, 6.0), Stijl.INKT))
		for w: String in ["normal", "hover", "focus"]: k.add_theme_stylebox_override(w, PixelVak.maak(Stijl.PAPIER if i < 26 else Stijl.LUCHT, Stijl.RAND, Vector2(2, 2), 2, 3))
		k.add_theme_stylebox_override("pressed", PixelVak.maak(Stijl.GEEL, Stijl.RAND, Vector2(2, 2), 0, 3))
		k.pressed.connect(_toets.bind(" " if i == 26 else "" if i == 27 else id))
		add_child(k)
		_toetsen.append(k)
	for r: Array in [[_klaar, "klaar", "Klaar", "", func() -> void: _weg({"naam": _naam.strip_edges()})], [_over, "over", "Sla over", "Zacht", func() -> void: _weg({"naam": ""})]]:
		var k: Button = r[0]
		k.name = r[1]
		k.text = r[2]
		k.theme_type_variation = r[3]
		k.pressed.connect(r[4])
		add_child(k)
	_dicht.name = "dicht"
	_dicht.theme_type_variation = "Rond"
	_dicht.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dicht.size = Vector2(46, 46)
	_dicht.pressed.connect(func() -> void:
		Geluid.speel("terug")
		terug())
	PixelIcoon.op(_dicht, "weg")
	add_child(_dicht)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	_toon()

func _leg() -> void:
	var v := veilig()
	var breed := Boek.breed(self, 324.0)
	var links := roundf((size.x - breed) * 0.5)
	var hoog := clampf((v.size.y - 560.0) / 220.0, 0.0, 1.0)             # 0 op 360 x 640 met een adresbalk, 1 op een lange telefoon
	var toets := Vector2((breed - (KOLOM - 1) * TUSSEN) / KOLOM, roundf(lerpf(45.0, 56.0 if not ruim() else 64.0, hoog)))
	var alles := 100.0 + 62.0 + 12.0 + 4.0 * toets.y + 3.0 * TUSSEN + 14.0 + 58.0 + 10.0 + 48.0
	var y := v.position.y + maxf(8.0, (v.size.y - alles) * 0.4)
	_dicht.position = Vector2(size.x - 54.0, v.position.y + 8.0)
	y += 100.0
	_komma.position = Vector2(links + 2.0, y - PratendPortret.GEZICHT * PixelVak.PX).round()
	var h := SpreekBallon.hoogte(_ballon.tekst(), 142.0)
	_ballon.size = Vector2(142.0, h)
	_ballon.position = Vector2(links + 132.0, y - 14.0 - h).round()
	_strook.position = Vector2(links, y)
	_strook.size = Vector2(breed, 58.0)
	y += 70.0
	for i in _toetsen.size():
		_toetsen[i].size = toets
		_toetsen[i].position = Vector2(links + (i % KOLOM) * (toets.x + TUSSEN), y + (i / KOLOM) * (toets.y + TUSSEN))
	y += 4.0 * toets.y + 3.0 * TUSSEN + 14.0
	_klaar.position = Vector2(links, y)
	_klaar.size = Vector2(breed, 58.0)
	_over.position = Vector2(links, y + 68.0)
	_over.size = Vector2(breed, 48.0)

func _toets(c: String) -> void:
	if c == "" and _naam != "": _naam = _naam.left(-1)
	elif c == " " and (_naam == "" or _naam.ends_with(" ")) or c != "" and _naam.length() >= Spellen.LETTERS or c == "": pass
	else: _naam += c.to_upper() if _naam == "" or _naam.ends_with(" ") else c
	Geluid.speel("tik")
	_toon()

func _toon() -> void:
	_tekst.text = _naam + ("_" if _naam.length() < Spellen.LETTERS and int(_t * 2.0) % 2 == 0 else " ")
	_klaar.disabled = _naam.strip_edges() == ""

func _process(delta: float) -> void:
	_t += delta
	_toon()

func _unhandled_key_input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or not is_visible_in_tree(): return
	var c := String.chr(e.unicode).to_lower() if e.unicode > 0 else ""
	if e.keycode == KEY_BACKSPACE: _toets("")
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER] and not _klaar.disabled: _klaar.pressed.emit()
	elif c >= "a" and c <= "z" and c.length() == 1 or c == " ": _toets(c)

func _weg(u: Dictionary) -> void:
	if not Hoofd.rust and Time.get_ticks_msec() - _open_ms < 450: return        # een dubbele tik op de knop hiervoor
	Geluid.speel("goed" if str(u.get("naam", "")) != "" else "tik")
	klaar.emit(u)

func terug() -> bool:
	klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"tekst": _ballon.tekst(), "naam": _naam}
