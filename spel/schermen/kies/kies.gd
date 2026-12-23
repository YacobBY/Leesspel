# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Alle verhalen op een blad: tik er een aan. Loopt dat verhaal al of is het uit, dan vraagt een klein vakje eerst: verder, of opnieuw?
##   begin({})   klaar({"aflevering": id, "hoe": "verder" | "nieuw"})     {} bij terug
## Bij elk verhaal een teken: niets = nieuw, je eigen dier = daar ben je bezig, een strik = uit, een wolkje = moet nog van internet komen.
## Knoppen: afl_<id>, mijn_dier, dicht; in het vakje: verder, nieuw. Hoofd.kies() opent dit blad en doet de rest (halen, wisselen, beginnen).

const DIEREN := [["hond", "de hond"], ["poes", "de poes"], ["konijn", "het konijn"], ["vos", "de vos"]]
const DalBeeld := preload("res://schermen/titel/dal.gd")
const KOP := "Welk verhaal?"
const NIET_HIER := "Dit verhaal ligt nog niet klaar."
const RIJ := 78.0
const TUSSEN := 8.0
const WOLK := ["......####......", ".....######.....", "..##.#######....", ".###########.##.", "################", "################", "################", ".##############."]

var _verhalen: Array = []
var _breed := 336.0
var _kop := Label.new()
var _rijen := {}                       ## id -> Button
var _vakje: Control
var _om := ""                          ## het verhaal van het vakje
var _wie: Button

func begin(g: Dictionary) -> void:
	var dal: Node2D = DalBeeld.new()
	add_child(dal)
	dal.begin(true)
	dal.leg(size.x, size.y, size.y * 0.55)
	var waas := ColorRect.new()
	waas.color = Color(Stijl.ROOM, 0.42)
	waas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	waas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(waas)
	var hoog := Control.new()                               # de dieren in het dal hebben zelf een hoge z_index
	hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 20
	hoog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hoog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(hoog)
	_breed = vel()
	var v := veilig()
	var links := roundf((size.x - _breed) * 0.5)
	var top := v.position.y + 6.0
	_knop(hoog, "dicht", "", "Rond", Rect2(links, top, 48.0, 48.0), terug)
	PixelIcoon.op(find_child("dicht", true, false), "weg")
	_kop.text = KOP
	_kop.theme_type_variation = "Kop"
	_kop.add_theme_font_size_override("font_size", 24)
	_kop.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kop.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kop.position = Vector2(links + 52.0, top - 6.0)
	_kop.size = Vector2(_breed - 116.0, 60.0)
	hoog.add_child(_kop)
	_wie = _knop(hoog, "mijn_dier", "", "Rond", Rect2(links + _breed - 60.0, top - 2.0, 60.0, 56.0), _ander_dier)
	_verhalen = g.get("verhalen", Hoofd.verhalen())
	var rol := ScrollContainer.new()                        # zes verhalen passen op 640 hoog; op iets lagers schuift het
	rol.position = Vector2(links, top + 56.0)
	rol.size = Vector2(_breed, v.end.y - rol.position.y)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	hoog.add_child(rol)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", int(TUSSEN))
	kolom.mouse_filter = Control.MOUSE_FILTER_PASS
	rol.add_child(kolom)
	for a: Dictionary in _verhalen: _rij(kolom, a)
	_toon()
	Pakket.vraag_kas()
	Brug.bericht.connect(func(soort: String, _b: Dictionary) -> void: if soort == "pakketten": _toon.call_deferred())

func _knop(waar: Control, id: String, tekst: String, soort: String, r: Rect2, doe: Callable) -> Button:
	var k := Button.new()
	k.name = id
	k.text = tekst
	k.theme_type_variation = soort
	k.position = r.position
	k.size = r.size
	k.custom_minimum_size = r.size
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	waar.add_child(k)
	return k

func _rij(waar: Control, a: Dictionary) -> void:
	var id := str(a["id"])
	var k := _knop(waar, "afl_" + id, "", "Zacht", Rect2(0, 0, _breed, RIJ), _tik.bind(id))
	k.mouse_filter = Control.MOUSE_FILTER_PASS
	_rijen[id] = k
	if Platen.heeft("kies", id):
		var p := TextureRect.new()
		p.texture = Platen.plaat("kies", id).tex
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.position = Vector2(7.0, 5.0)
		p.size = Vector2(48, 48) * PixelVak.PX
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.add_child(p)
	var t := Label.new()
	t.text = str(a["titel"])
	t.add_theme_font_override("font", Stijl.KNOP)
	t.add_theme_font_size_override("font_size", 20)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = Vector2(82.0, 4.0)
	t.size = Vector2(_breed - 82.0 - 64.0, RIJ - 14.0)         # je dier in het teken steekt een stukje uit: een lange titel gaat naar een tweede regel
	k.add_child(t)
	var teken := _Teken.new()
	teken.name = "teken"
	teken.position = Vector2(_breed - 54.0, 6.0)
	teken.size = Vector2(46.0, RIJ - 18.0)
	k.add_child(teken)

# ------------------------------------------------------------------ hoe een verhaal ervoor staat

## "" (nieuw), "bezig" of "uit".
static func stand_van(id: String) -> String:
	var v: Dictionary = Staat.verhaal if str(Staat.verhaal.get("aflevering", "")) == id and Staat.bezig() else Staat._ligt_er(id).get("verhaal", {})
	if not v.is_empty() and not bool(v.get("klaar", false)): return "bezig"
	return "uit" if not v.is_empty() or not Staat.klaar_met(id).is_empty() else ""

## Is er een plek om naar terug te gaan? Een verhaal dat lang geleden uit was begint gewoon opnieuw.
static func ligt_er(id: String) -> bool:
	return str(Staat.verhaal.get("aflevering", "")) == id and Staat.bezig() or not Staat._ligt_er(id).is_empty()

static func mijn_dier() -> String:
	var d := str(Staat.boek.get("speler", ""))
	return d if d != "" else str(Staat.verhaal.get("speler", ""))

func _toon() -> void:
	var dier := mijn_dier()
	for id: String in _rijen:
		var t: _Teken = _rijen[id].get_node("teken")
		var s := stand_van(id)
		t.plaat = null
		t.soort = "wolk" if not Pakket.op_toestel(id) else s
		if t.soort == "bezig" and dier != "": t.plaat = Platen.dier(dier, "rust", 0, "speler")
		if t.soort == "uit": t.plaat = Platen.plaat("gemeen", "strik/%d" % (_rijen.keys().find(id) % 6))
		t.queue_redraw()
	_wie.visible = dier != ""
	for k in _wie.get_children(): k.queue_free()
	if dier == "": return
	var ik := _Teken.new()
	ik.soort = "bezig"
	ik.plaat = Platen.dier(dier, "rust", 3, "speler")
	ik.size = _wie.size - Vector2(0.0, 6.0)
	_wie.add_child(ik)

# ------------------------------------------------------------------ tikken

func _tik(id: String) -> void:
	if _vakje != null: return
	if not Pakket.op_toestel(id) and not Pakket.net:         # geen internet: de andere verhalen doen het gewoon
		_kop.text = NIET_HIER
		_kop.add_theme_font_size_override("font_size", 19)
		return
	if ligt_er(id): _vraag(id)
	else: klaar.emit({"aflevering": id, "hoe": "nieuw"})

func _vraag(id: String) -> void:
	_om = id
	_vakje = Control.new()
	_vakje.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vakje.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 10
	add_child(_vakje)
	var waas := ColorRect.new()
	waas.color = Color(Stijl.INKT, 0.35)
	waas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	waas.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and not e.pressed: _weg_vakje())      # bij het loslaten, anders raakt de vinger ook de rij eronder
	_vakje.add_child(waas)
	var vak := PanelContainer.new()
	vak.position = Vector2(roundf((size.x - 300.0) * 0.5), roundf(size.y * 0.5 - 110.0))
	vak.custom_minimum_size.x = 300.0
	_vakje.add_child(vak)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 14)
	vak.add_child(kolom)
	var t := Label.new()
	t.text = str(_verhalen.filter(func(a: Dictionary) -> bool: return a["id"] == id)[0]["titel"])
	t.theme_type_variation = "Dier"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kolom.add_child(t)
	_knop(kolom, "verder", "Nog even rondlopen" if stand_van(id) == "uit" else "Verder spelen", "", Rect2(0, 0, 0, 60), func() -> void: klaar.emit({"aflevering": id, "hoe": "verder"}))
	_knop(kolom, "nieuw", "Begin opnieuw", "Zacht", Rect2(0, 0, 0, 60), func() -> void: klaar.emit({"aflevering": id, "hoe": "nieuw"}))
	Geluid.speel("blad")

func _weg_vakje() -> void:
	if _vakje != null: _vakje.queue_free()
	_vakje = null

## Je dier blijft je dier, in alle verhalen. Hier kun je een ander kiezen.
func _ander_dier() -> void:
	var u: Dictionary = await Hoofd.nu.vraag("kiesdier", {"spelers": DIEREN.map(func(d: Array) -> Dictionary: return {"id": d[0], "naam": d[1], "plaat": d[0] + "@speler"})})
	if not is_inside_tree() or str(u.get("speler", "")) == "": return
	Staat.boek["speler"] = str(u["speler"])
	Staat.boek = Staat.boek                                 # alleen een toewijzing bewaart
	if str(Staat.verhaal.get("speler", "")) != "": Staat.verhaal = Staat.verhaal.merged({"speler": u["speler"]}, true)
	_toon()

func terug() -> bool:
	if _vakje != null: _weg_vakje()
	else: klaar.emit({})
	return true

func stand() -> Dictionary:
	var uit := {}
	for id: String in _rijen: uit[id] = _rijen[id].get_node("teken").soort
	return {"tekst": _kop.text, "verhalen": uit, "vakje": _om if _vakje != null else "", "dier": mijn_dier()}

## Het teken rechts in een rij: een plaatje op zijn voeten, of een wolkje.
class _Teken extends Control:
	var soort := ""
	var plaat: Platen.Plaat
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var p := PixelVak.PX
		if soort == "wolk":
			var hier := ((size - Vector2(16, 8) * 2.0 * p) * 0.5 / p).round() * p
			for y in WOLK.size():
				for x in 16:
					if WOLK[y][x] != "#": continue
					var rand: bool = y == WOLK.size() - 1 or y == 0 or x == 0 or x == 15 or WOLK[y][x - 1] != "#" or WOLK[y][x + 1] != "#" or WOLK[y - 1][x] != "#"
					draw_rect(Rect2(hier + Vector2(x, y) * 2.0 * p, Vector2.ONE * 2.0 * p), Stijl.RAND if rand else Color.WHITE)
		elif plaat != null:
			var m := plaat.maat() * p
			if m.x > size.x + 14.0 or m.y > size.y + 4.0: m *= minf((size.x + 14.0) / m.x, (size.y + 4.0) / m.y)
			draw_texture_rect(plaat.tex, Rect2(((Vector2((size.x - m.x) * 0.5, (size.y - m.y) * 0.5)) / p).round() * p, m), false)
