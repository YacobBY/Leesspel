# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Vorige keer in Klaverdal": de bladzij van de aflevering hiervoor, zin voor zin. Heeft genoeg aan het eerste pakket en de foto's van het kind; intussen
## haalt Hoofd het nieuwe verhaal op. Een tik (of `verder`) is de volgende zin; `overslaan` rechtsboven.
##   begin({"aflevering": "aflevering3"})      de aflevering die NU begint       klaar({}), en `af` is dan waar
##   mag erbij: "stil": true = de bladzij is al gezien; dan is het meteen af
## nu(): de bladzij gaat weg, en er staat een groot plaatje van het verhaal dat nu komt; het blad met de naam komt eroverheen.

const KOP := "Vorige keer in Klaverdal"

const NU := "En nu ..."

var af := false
var _id := ""
var _kop := Label.new()
var _blad: Bladzij
var _nr := 0
var _verder := Button.new()
var _over := Button.new()
var _tot := 0

func begin(g: Dictionary) -> void:
	var f := ColorRect.new()
	f.color = Stijl.LUCHT
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(f)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_id = str(g.get("aflevering", ""))
	var vorige := van(_id)
	var v := veilig()
	_kop.text = KOP
	_kop.theme_type_variation = "Kop"
	_kop.add_theme_font_size_override("font_size", 22)
	_kop.position = Vector2(v.position.x + 16.0, v.position.y + 12.0)
	add_child(_kop)
	if bool(g.get("stil", false)) or vorige == "":
		af = true
		nu()
		return
	var breed := minf(size.x - 32.0, vel(344.0))
	while breed > 344.0 and Bladzij.hoogte(vorige, breed) + 140.0 > v.size.y: breed -= 12.0
	var groot := v.position.y + 62.0 + Bladzij.hoogte(vorige, breed, true) + 74.0 <= v.end.y      # past de foto een slag groter?
	_blad = Bladzij.maak(vorige, breed, false, groot)
	add_child(_blad)
	var over := v.end.y - 74.0 - (v.position.y + 62.0) - _blad.size.y                             # wat over is gaat voor een deel boven de bladzij, dan hangt hij niet aan de rand
	_blad.position = Vector2(roundf((size.x - _blad.size.x) * 0.5), v.position.y + 62.0 + roundf(minf(over * 0.35, 48.0)))
	_over.name = "overslaan"
	_over.theme_type_variation = "Rond"
	_over.size = Vector2(48, 48)
	_over.position = Vector2(v.end.x - 54.0, v.position.y + 6.0)
	PixelIcoon.op(_over, "weg")
	_over.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over.pressed.connect(_klaar)
	add_child(_over)
	_verder.name = "verder"
	_verder.text = "Verder"
	PixelIcoon.op(_verder, "verder")
	_verder.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_verder.size = Vector2(size.x - 32.0 if not ruim() else vel(), 54.0)
	_verder.position = Vector2(roundf((size.x - _verder.size.x) * 0.5), v.end.y - 66.0)
	_verder.pressed.connect(_volgende)
	add_child(_verder)
	gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _volgende())
	_volgende()

## Het verhaal dat nu komt.
func van_wie() -> String: return _id

func nu() -> void:
	if _blad != null: _blad.hide()
	_kop.text = NU
	if has_node("plaat"): return
	var nodig := Pakket.van(_id)
	while not nodig.all(Pakket.open):                        # de foto zit in het pakket van dit verhaal; het plaatje uit beeld/kies kan verklappen hoe het afloopt
		await get_tree().process_frame
		if not is_inside_tree() or has_node("plaat"): return
	var eigen := "res://verhaal/%s/nu.png" % _id             # een foto van waar het nu begint; anders het plaatje uit beeld/kies
	if ResourceLoader.exists(eigen):
		var f := _NuFoto.new()
		f.name = "plaat"
		f.zet(load(eigen), minf(size.x - 32.0, 344.0), size.y * 0.52)
		f.position = Vector2(roundf((size.x - f.size.x) * 0.5), veilig().position.y + 62.0)
		add_child(f)
		return
	if not Platen.heeft("kies", _id): return
	var p := TextureRect.new()
	var m := 48.0 * PixelVak.PX * floorf(minf(size.x - 40.0, size.y * 0.5) / (48.0 * PixelVak.PX))
	p.name = "plaat"
	p.texture = Platen.plaat("kies", _id).tex
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size = Vector2(m, m)
	p.position = Vector2(roundf((size.x - m) * 0.5), veilig().position.y + 64.0)
	add_child(p)

## De laatste aflevering hiervoor die dit kind uit heeft. "" = die is er niet.
static func van(id: String) -> String:
	var nr := 99
	for a in Aflevering.lijst(true): if a["id"] == id: nr = int(a["nummer"])
	var uit := ""
	var best := 0
	for a in Hoofd.verhalen():
		if not Staat.boek.get("klaar", {}).has(a["id"]): continue        # nog niet uit: dan verklapt de bladzij het slot
		if int(a["nummer"]) < nr and int(a["nummer"]) > best and not Dal.bladzij(a["id"]).is_empty():
			best = int(a["nummer"])
			uit = a["id"]
	return uit

func _volgende() -> void:
	if af or Time.get_ticks_msec() < _tot: return
	if not Hoofd.rust: _tot = Time.get_ticks_msec() + 250              # een dubbele tik slaat geen zin over
	_nr += 1
	if _nr > _blad.zinnen.size():
		_klaar()
		return
	_blad.toon(_nr)
	Geluid.speel("papier" if _nr == 1 else "tik")
	Geluid.dier("komma", "blij", str(_blad.zinnen[_nr - 1]["tekst"]).split(" ").size())

func _klaar() -> void:
	if af: return
	af = true
	_verder.hide()
	_over.hide()
	klaar.emit({})

func stand() -> Dictionary:
	return {"tekst": _blad.zinnen[clampi(_nr - 1, 0, _blad.zinnen.size() - 1)]["tekst"] if _blad != null and not af else "", "bladzij": _blad.stand() if _blad != null else {}, "af": af}

## Een foto met een wit randje en twee stukjes plakband, op hele schermpixels. `verhaal/<id>/nu.png`: 200 x 150 kunstpixels.
class _NuFoto extends Control:
	var _t: Texture2D
	var _pixel := PixelVak.PX
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func zet(t: Texture2D, breed: float, hoog: float) -> void:
		_t = t
		var s := maxf(1.0, Hoofd.nu.get_viewport().get_final_transform().get_scale().x)
		_pixel = maxf(1.0, floorf(minf((breed - 16.0) / t.get_width() * 1.12, hoog / t.get_height()) * s)) / s
		size = Vector2(breed, t.get_height() * _pixel + 20.0)
	func _draw() -> void:
		var ci := get_canvas_item()
		var b := minf(_t.get_width(), floorf((size.x - 16.0) / _pixel))
		var f := Rect2(roundf((size.x - b * _pixel) * 0.5), 10.0, b * _pixel, _t.get_height() * _pixel)
		PixelVak._vorm(ci, Rect2(f.position - Vector2(5, 3), f.size + Vector2(12, 13)), Color(Stijl.RAND, 0.2), 1)
		PixelVak._vorm(ci, f.grow(8.0), Stijl.RAND, 1)
		draw_rect(f.grow(8.0 - PixelVak.PX), Color("fff8e8"))
		draw_texture_rect_region(_t, f, Rect2(floorf((_t.get_width() - b) * 0.5), 0.0, b, _t.get_height()))
		for x: float in [f.position.x - 2.0, f.end.x - 40.0]:
			draw_rect(Rect2(x, -4.0, 42.0, 14.0), Color(Stijl.GEEL, 0.9))
			draw_rect(Rect2(x, -4.0, 42.0, PixelVak.PX), Color(1, 1, 1, 0.7))
