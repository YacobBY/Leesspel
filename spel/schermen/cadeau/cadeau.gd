# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De eerste keer dat een spelletje uit is krijgt het kind iets om aan te trekken. Het hangt al in de kast als dit blad opengaat.
##   begin({"kleed": "vergiet", "zeg": [id, wie, gevoel, tekst]})      klaar({"aan": bool})
## Je eigen dier staat ernaast; trek je het aan, dan springt het op. Knoppen: trek_aan, straks.

const FEEST_S := 1.4                   ## s: zo lang kijk je even naar jezelf

var _kleed := ""
var _dier := ""
var _held := TextureRect.new()
var _knoppen := VBoxContainer.new()
var _tekst := ""
var _aan := false

func begin(g: Dictionary) -> void:
	_kleed = str(g.get("kleed", ""))
	_dier = str(Staat.boek.get("speler", Staat.verhaal.get("speler", "hond")))
	var sluier := ColorRect.new()
	sluier.color = Color(Stijl.INKT, 0.5)
	sluier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sluier)
	sluier.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Boek.fond(self, sluier)
	var midden := CenterContainer.new()
	midden.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(midden)
	midden.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vak := PanelContainer.new()
	midden.add_child(vak)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 12)
	vak.add_child(kolom)
	var z: Array = g.get("zeg", [])
	var wie := str(z[1]) if z.size() > 3 else "komma"
	var naam := Label.new()
	naam.text = PratendPortret.naam_van(wie)
	naam.theme_type_variation = "Kop"
	naam.add_theme_font_size_override("font_size", 20)
	naam.visible = naam.text != ""
	kolom.add_child(naam)
	_tekst = str(z[3]) if z.size() > 3 else ""
	var l := Label.new()
	l.text = _tekst
	l.theme_type_variation = "Dier"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kolom.add_child(l)
	Boek.houd_breed(self, l, 284.0)
	var toneel := HBoxContainer.new()
	toneel.alignment = BoxContainer.ALIGNMENT_CENTER
	toneel.add_theme_constant_override("separation", 10)
	kolom.add_child(toneel)
	var p := heel(PixelVak.PX * 3.0, 1.0)
	var stuk := TextureRect.new()
	stuk.texture = Kleren.icoon(_kleed) if _kleed != "" else null
	stuk.custom_minimum_size = Vector2(32, 32) * p
	_held.custom_minimum_size = Vector2(120.0, 130.0)
	for t: TextureRect in [stuk, _held]:
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		toneel.add_child(t)
	_knoppen.add_theme_constant_override("separation", 10)
	kolom.add_child(_knoppen)
	for q: Array in [["trek_aan", "Trek aan", "", _trek_aan], ["straks", "Straks", "Zacht", terug]]:
		var b := Button.new()
		b.name = q[0]
		b.text = q[1]
		b.theme_type_variation = q[2]
		b.custom_minimum_size.y = 60.0
		b.pressed.connect(func() -> void:
			Geluid.speel("tik")
			q[3].call())
		_knoppen.add_child(b)
	Kleren.nu.veranderd.connect(_teken)
	_teken()
	Geluid.speel("gelukt")
	if z.size() > 3 and not Geluid.stem(str(z[0])): Geluid.dier(wie, str(z[2]), _tekst.split(" ").size())

func _teken(_wie := "") -> void:
	var houding := "juich" if _aan else "rust"
	var q := Kleren.plaat("speler", _dier, houding)
	if q == null: q = Platen.dier(_dier, houding, 0, "speler")      # zijn kleren komen nog van internet
	_held.texture = q.tex if q != null else null

func _trek_aan() -> void:
	if _aan: return
	_aan = true
	var wie := "speler" if Kleren.past("speler", _kleed) else "komma"
	Kleren.draag(wie, str(Kleren.stuk(_kleed).get("soort", "")), Kleren.laatst(wie, _kleed))
	_teken()
	Geluid.speel("plop")
	for k: Button in _knoppen.get_children(): k.disabled = true
	if not Hoofd.rust: await get_tree().create_timer(FEEST_S).timeout
	klaar.emit({"aan": true})

func terug() -> bool:
	if not _aan: klaar.emit({"aan": false})
	return true

func stand() -> Dictionary:
	return {"tekst": _tekst, "kleed": _kleed, "aan": _aan}
