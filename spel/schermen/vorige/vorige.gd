# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Vorige keer in Klaverdal": de bladzij van de aflevering hiervoor, zin voor zin. Heeft genoeg aan het eerste pakket en de foto's van het kind; intussen
## haalt Hoofd het nieuwe verhaal op. Een tik (of `verder`) is de volgende zin; `overslaan` rechtsboven.
##   begin({"aflevering": "aflevering3"})      de aflevering die NU begint       klaar({}), en `af` is dan waar
##   mag erbij: "stil": true = de bladzij is al gezien; dan is het meteen af
## Ligt het spel als een boek open, dan is de linkerbladzij de foto, in de lucht boven het gras waar Komma en je dier naar hem kijken, en staan de zinnen rechts.
## nu(): de bladzij gaat weg, en er staat een groot plaatje van het verhaal dat nu komt; het blad met de naam komt eroverheen.

const KOP := "Vorige keer in Klaverdal"

const NU := "En nu ..."
const Dier := preload("res://schermen/wereld/dier.gd")
const LETTER := 24                       ## van de zinnen in het boek

var af := false
var _id := ""
var _kop := Label.new()
var _blad: Bladzij
var _nr := 0
var _verder := Button.new()
var _over := Button.new()
var _tot := 0
var _fond := ColorRect.new()
var _vorige := ""
var _kijkers: Array[Node2D] = []        ## Komma en jouw dier
var _jij := ""                          ## welk dier daar staat
var _links := Control.new()              ## alleen in het boek: het gras, wie er kijken en de foto
var _groot: Bladzij
var _zinnen := _Zinnen.new()             ## en de zinnen rechts

func bladzij() -> String: return "heel"

func begin(g: Dictionary) -> void:
	_fond.color = Stijl.LUCHT
	_fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fond)
	_links.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_links.clip_contents = true
	_links.draw.connect(_teken_gras)
	add_child(_links)
	_id = str(g.get("aflevering", ""))
	_vorige = van(_id)
	_kop.text = KOP
	_kop.theme_type_variation = "Kop"
	_kop.add_theme_font_size_override("font_size", 22)
	add_child(_kop)
	resized.connect(_leg)
	Hoofd.nu.gedraaid.connect(_leg)
	if bool(g.get("stil", false)) or _vorige == "":
		af = true
		_leg()
		nu()
		return
	_zinnen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_zinnen)
	_over.name = "overslaan"
	_over.theme_type_variation = "Rond"
	_over.size = Vector2(48, 48)
	PixelIcoon.op(_over, "weg")
	_over.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_over.pressed.connect(_klaar)
	add_child(_over)
	_verder.name = "verder"
	_verder.text = "Verder"
	PixelIcoon.op(_verder, "verder")
	_verder.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_verder.pressed.connect(_volgende)
	add_child(_verder)
	gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _volgende())
	_leg()
	_volgende()

func _leg() -> void:
	var v := veilig()
	var hier := Hoofd.links if Hoofd.boek else Rect2(Vector2.ZERO, size)
	_fond.position = hier.position
	_fond.size = hier.size
	_links.visible = Hoofd.boek
	_kop.position = Vector2(v.position.x + 16.0, v.position.y + 12.0)
	if _blad != null: _blad.queue_free()
	_blad = null
	_zinnen.visible = false
	if Hoofd.boek: _leg_boek()
	elif not af or _nr > 0: _leg_staand(v)
	if _blad != null:
		_blad.toon(_nr)
		_blad.visible = not af
	if not Hoofd.boek and has_node("vast"): get_node("vast").free()
	if has_node("plaat"):                                       # nu() ligt er al
		var p := get_node("plaat")
		p.name = "weg"
		p.queue_free()
		nu()

func _leg_staand(v: Rect2) -> void:
	var breed := minf(size.x - 32.0, vel(344.0))
	while breed > 344.0 and Bladzij.hoogte(_vorige, breed) + 140.0 > v.size.y: breed -= 12.0
	var groot := v.position.y + 62.0 + Bladzij.hoogte(_vorige, breed, true) + 74.0 <= v.end.y      # past de foto een slag groter?
	_blad = Bladzij.maak(_vorige, breed, false, groot)
	add_child(_blad)
	move_child(_blad, _over.get_index())
	var over := v.end.y - 74.0 - (v.position.y + 62.0) - _blad.size.y                             # wat over is gaat voor een deel boven de bladzij, dan hangt hij niet aan de rand
	_blad.position = Vector2(roundf((size.x - _blad.size.x) * 0.5), v.position.y + 62.0 + roundf(minf(over * 0.35, 48.0)))
	_over.position = Vector2(v.end.x - 54.0, v.position.y + 6.0)
	_verder.size = Vector2(size.x - 32.0 if not ruim() else vel(), 54.0)
	_verder.position = Vector2(roundf((size.x - _verder.size.x) * 0.5), v.end.y - 66.0)

# ------------------------------------------------------------------ het boek

func _leg_boek() -> void:
	var l := Hoofd.links
	var r := Hoofd.rechts
	var onder := r.end.y - Hoofd.randen[3]
	_links.position = l.position
	_links.size = l.size
	_links.queue_redraw()
	if _links.get_child_count() == 0: _zet_kijkers()
	_leg_kijkers()
	_kop.position = Vector2(r.position.x + 22.0, Hoofd.randen[1] + 18.0)
	_over.position = Vector2(r.end.x - 58.0, Hoofd.randen[1] + 10.0)
	_verder.size = Vector2(r.size.x - 36.0, 54.0)
	_verder.position = Vector2(r.position.x + 20.0, onder - 68.0)
	if _vorige == "" or af and _nr == 0:
		_leg_vast()
		return
	if _groot != null: _groot.queue_free()
	_groot = Bladzij.alleen_foto(_vorige, l.size.x)
	_groot.visible = not af
	add_child(_groot)
	move_child(_groot, _links.get_index() + 1)
	_groot.position = l.position + Vector2(0.0, _foto_top(_groot.size.y))
	_zinnen.zinnen = _groot.zinnen.map(func(z: Dictionary) -> String: return z["tekst"])
	_zinnen.toon = _nr
	_zinnen.size = Vector2(r.size.x - 44.0, onder - 80.0)
	_zinnen.position = Vector2(r.position.x + 24.0, 0.0)
	_zinnen.top = roundf(maxf(84.0, (onder - 100.0 - _zinnen.hoogte()) * 0.44))
	_verder.position.y = minf(_verder.position.y, _zinnen.top + _zinnen.hoogte() + 26.0)      # vlak onder de regels, ook als er nog een bij moet komen
	_zinnen.visible = not af
	_zinnen.queue_redraw()

## Er is nog niets te zien van het nieuwe verhaal, want het wordt nog opgehaald: zolang hangt zijn plaatje van het beginscherm er.
func _leg_vast() -> void:
	if has_node("vast"): get_node("vast").free()
	if has_node("plaat") or not Hoofd.boek or not Platen.heeft("kies_groot", _id + "/72"): return
	var f := _NuFoto.new()
	f.name = "vast"
	f.zet(Platen.plaat("kies_groot", _id + "/72").tex, Hoofd.links.size.x - 8.0, Hoofd.links.size.y * 0.5)
	add_child(f)
	move_child(f, _links.get_index() + 1)
	f.position = Hoofd.links.position + Vector2(4.0, _foto_top(f.size.y))

func _gras_top() -> float: return roundf(Hoofd.links.size.y * 0.78)

func _foto_top(hoog: float) -> float: return roundf(maxf(10.0, (_gras_top() - hoog) * 0.42))

func _teken_gras() -> void:
	var m := _links.size
	var y := _gras_top()
	var p := PixelVak.PX
	for w: Array in [[0.16, 0.10, 1.0], [0.80, 0.045, 0.7]]:            # twee wolken
		var c := (Vector2(m.x * w[0], m.y * w[1]) / p).round() * p
		for b: Array in [[-34, 0, 68, 14], [-22, -8, 34, 12], [2, -5, 22, 8]]: PixelVak._vorm(_links.get_canvas_item(), Rect2(c + Vector2(b[0], b[1]) * p * w[2], Vector2(b[2], b[3]) * p * w[2]), Color(1, 1, 1, 0.75), 4)
	_links.draw_rect(Rect2(0, y, m.x, m.y - y), Stijl.GROEN)
	_links.draw_rect(Rect2(0, y, m.x, p * 2.0), Stijl.GROEN.lerp(Color.WHITE, 0.35))
	for x: float in [0.17, 0.83]:                                # de foto hangt aan twee paaltjes
		var q := (Vector2(m.x * x, 0.0) / p).round() * p
		_links.draw_rect(Rect2(q.x - 5.0 * p, 24.0, 10.0 * p, y + 14.0 * p - 24.0), Stijl.RAND)
		_links.draw_rect(Rect2(q.x - 4.0 * p, 24.0, 8.0 * p, y + 13.0 * p - 24.0), Color("c08f62"))
		_links.draw_rect(Rect2(q.x - 4.0 * p, 24.0, 2.0 * p, y + 13.0 * p - 24.0), Color("dcb387"))
		_links.draw_rect(Rect2(q.x + 2.0 * p, 24.0, 2.0 * p, y + 13.0 * p - 24.0), Color("a87850"))
	for i in 26:                                                 # wat sprietjes
		var q := (Vector2(fposmod(i * 97.0, m.x), y + 16.0 + fposmod(i * 53.0, m.y - y - 30.0)) / p).round() * p
		_links.draw_rect(Rect2(q, Vector2(p, 4.0 * p)), Stijl.GROEN.lerp(Stijl.RAND, 0.22))
		_links.draw_rect(Rect2(q + Vector2(2.0 * p, p), Vector2(p, 3.0 * p)), Stijl.GROEN.lerp(Stijl.RAND, 0.22))

## Komma en je dier staan op het gras naar de foto te kijken.
func _zet_kijkers() -> void:
	var jij := str(Staat.boek.get("speler", ""))
	for n: Node2D in _kijkers: n.free()
	_kijkers.clear()
	_jij = jij
	for w: Array in [["komma", "muis@komma", 0], ["held", (jij if jij != "" else "hond") + "@speler", 3]]:
		var n := Node2D.new()
		n.scale = Vector2.ONE * PixelVak.PX * 1.5
		n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_links.add_child(n)
		_kijkers.append(n)
		n.add_child(Dier.maak({"oorsprong": [0, 0]}, w[0], w[1], Vector2.ZERO, w[2]))

func _leg_kijkers() -> void:
	for i in _kijkers.size(): _kijkers[i].position = Vector2(_links.size.x * [0.36, 0.62][i], _gras_top() + 62.0 + 6.0 * i)

## De zinnen onder elkaar, zoals in een leesboek.
class _Zinnen extends Control:
	const TUSSEN := 18.0
	var zinnen: Array = []
	var toon := 0
	var top := 0.0
	func _hoog(t: String) -> float: return ceilf(Stijl.LEES.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, size.x, LETTER).y)
	func hoogte() -> float: return zinnen.reduce(func(h: float, t: String) -> float: return h + _hoog(t) + TUSSEN, 0.0)
	func _draw() -> void:
		var y := top
		for i in mini(toon, zinnen.size()):
			draw_multiline_string(Stijl.LEES, Vector2(0.0, y + Stijl.LEES.get_ascent(LETTER)), zinnen[i], HORIZONTAL_ALIGNMENT_LEFT, size.x, LETTER, -1, Stijl.INKT)
			y += _hoog(zinnen[i]) + TUSSEN

## Het verhaal dat nu komt.
func van_wie() -> String: return _id

func nu() -> void:
	for c: Control in [_blad, _groot, _zinnen]: if c != null: c.hide()
	_kop.text = NU
	if not _kijkers.is_empty() and _jij != str(Staat.boek.get("speler", "")):      # een nieuw kind koos zijn dier pas na deze bladzij
		_zet_kijkers()
		_leg_kijkers()
	if has_node("plaat"): return
	var nodig := Pakket.van(_id)
	if not nodig.all(Pakket.open): _leg_vast()
	while not nodig.all(Pakket.open):                        # de foto zit in het pakket van dit verhaal; het plaatje uit beeld/kies kan verklappen hoe het afloopt
		await get_tree().process_frame
		if not is_inside_tree() or has_node("plaat"): return
	if has_node("vast"): get_node("vast").queue_free()
	var eigen := "res://verhaal/%s/nu.png" % _id             # een foto van waar het nu begint; anders het plaatje uit beeld/kies
	if ResourceLoader.exists(eigen):
		var f := _NuFoto.new()
		f.name = "plaat"
		f.zet(load(eigen), minf(size.x - 32.0, 344.0) if not Hoofd.boek else Hoofd.links.size.x - 8.0, size.y * 0.55)
		f.position = Vector2(roundf((size.x - f.size.x) * 0.5), veilig().position.y + 62.0) if not Hoofd.boek else Hoofd.links.position + Vector2(4.0, _foto_top(f.size.y))
		add_child(f)
		return
	if not Platen.heeft("kies", _id): return
	var p := TextureRect.new()
	var m := 48.0 * PixelVak.PX * floorf(minf(_fond.size.x - 40.0, size.y * 0.5) / (48.0 * PixelVak.PX))
	p.name = "plaat"
	p.texture = Platen.plaat("kies", _id).tex
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size = Vector2(m, m)
	p.position = Vector2(roundf(_fond.position.x + (_fond.size.x - m) * 0.5), veilig().position.y + 64.0 if not Hoofd.boek else _foto_top(m))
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
	if _nr > _regels().size():
		_klaar()
		return
	if _blad != null: _blad.toon(_nr)
	_zinnen.toon = _nr
	_zinnen.queue_redraw()
	Geluid.speel("papier" if _nr == 1 else "tik")
	Geluid.dier("komma", "blij", str(_regels()[_nr - 1]["tekst"]).split(" ").size())

func _regels() -> Array: return _wie().zinnen if _wie() != null else []

func _wie() -> Bladzij: return _groot if Hoofd.boek else _blad

func _klaar() -> void:
	if af: return
	af = true
	_verder.hide()
	_over.hide()
	klaar.emit({})

func stand() -> Dictionary:
	return {"tekst": _regels()[clampi(_nr - 1, 0, _regels().size() - 1)]["tekst"] if not _regels().is_empty() and not af else "", "bladzij": _wie().stand() if _wie() != null else {}, "af": af}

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
