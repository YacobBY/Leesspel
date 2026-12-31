# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het blad "Spelletjes": alle losse spelletjes, zo vaak je wilt. Vanaf de titel, en met de speelkist bij je wagon.
##   begin({})   klaar({})        "bij": dit spel is net gespeeld, dus het blad schuift tot het in beeld is
## Elk spel met een schermen/<vorm>/los.json staat hier vanzelf tussen (Oefening.lijst); wat nog niet mag of er nog niet is staat er niet. In de lucht drijven de
## laatste drie wolken die dit kind schreef, en bij wat het nog niet uitspeelde ligt een pakje. Een half spel blijft liggen in Staat.boek["spelletje"] = {"id", "in", "stand", "hint"} en gaat de volgende keer verder.
## Onder het kopje "Uit de verhalen" staan de spellen die in een verhaal wonen (Regels.UIT_VERHAAL). Wie daar nog niet was ziet ze wel, met erbij welk verhaal eerst komt.
## Knoppen: spel_<id>, dicht.

const DalBeeld := preload("res://schermen/titel/dal.gd")
const Regels := preload("res://schermen/spelletjes/regels.gd")
const TUSSEN := 6.0
const KOP := 62.0                      ## zo breed is het vakje met de kop

var _breed := SMAL
var _kaarten := {}                     ## id -> Button
var _hoog := Control.new()
var _titel := Label.new()
var _dal: Node2D = DalBeeld.new()
var _waas := ColorRect.new()
var _dicht: Button
var _rol := ScrollContainer.new()
var _kolom := VBoxContainer.new()
var _papier := Panel.new()             ## onder de titel: anders loopt er een molenwiek doorheen
var _lucht := Control.new()
var _bezig := false
var _onder := {}                       ## scherm -> process_mode, zolang een spel het bedekt

func begin(g: Dictionary) -> void:
	add_child(_dal)
	_dal.begin(true)
	_waas.color = Color(Stijl.ROOM, 0.42)
	_hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 20             # de dieren in het dal hebben zelf een hoge z_index
	for c: Control in [_waas, _lucht, _hoog]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(c)
	_dicht = _knop(_hoog, "dicht", "Rond", Vector2(48.0, 48.0), terug)
	PixelIcoon.op(_dicht, "weg")
	_titel.text = "Spelletjes"
	_titel.theme_type_variation = "Kop"
	_titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_papier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_papier.add_theme_stylebox_override("panel", PixelVak.maak(Color(Stijl.PAPIER, 0.88), Color(Stijl.PAPIER, 0.0), Vector2.ZERO, 0))
	_hoog.add_child(_papier)
	_hoog.add_child(_titel)
	_rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED      # zeven spellen passen op 640 hoog; op iets lagers schuift het
	_rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_hoog.add_child(_rol)
	_kolom.add_theme_constant_override("separation", int(TUSSEN))
	_kolom.mouse_filter = Control.MOUSE_FILTER_PASS
	_rol.add_child(_kolom)
	Hoofd.nu.gedraaid.connect(_leg)
	_leg()
	if _kaarten.has(g.get("bij", "")):
		await get_tree().process_frame                      # dan pas liggen de kaarten
		await get_tree().process_frame
		if _kaarten.has(g["bij"]): _rol.ensure_control_visible(_kaarten[g["bij"]])
	Pakket.zorg(["woorden-aflevering1"], Callable(), true)      # de hulp bij een woord
	if not Pakket.open(Oefening.PAKKET) and await Pakket.zorg([Oefening.PAKKET], Callable(), true) and is_inside_tree(): _toon()

## In het boek ligt het op een gewone bladzij: het dal is dan links al te zien.
func _leg() -> void:
	var los := not Boek.op_papier(self)
	_dal.visible = los
	_waas.visible = los
	_papier.visible = los
	_dal.process_mode = Node.PROCESS_MODE_INHERIT if los else Node.PROCESS_MODE_DISABLED
	if los: _dal.leg(size.x, size.y, size.y * 0.55)
	_breed = Boek.breed(self)
	var v := veilig()
	var links := roundf((size.x - _breed) * 0.5)
	var top := v.position.y + 6.0
	_dicht.position = Vector2(links, top)
	_titel.position = Vector2(links + 60.0, top)
	_titel.size = Vector2(_breed - 120.0, 48.0)
	_rol.position = Vector2(links, top + 54.0)
	_rol.size = Vector2(_breed, v.end.y - _rol.position.y)
	for k in _kolom.get_children():
		_kolom.remove_child(k)
		k.queue_free()
	_kaarten.clear()
	var spellen := Oefening.te_spelen()
	var uit_verhalen := Regels.uit_verhalen()
	var hoog := clampf(floorf(_rol.size.y / maxi(7, spellen.size()) - TUSSEN), 74.0, 92.0)
	if not uit_verhalen.is_empty(): hoog = Regels.kaarthoogte(_rol.size.y, TUSSEN, spellen.size())
	for s: Dictionary in spellen: _kaart(_kolom, s, hoog)
	if not uit_verhalen.is_empty(): _tussenkop("Uit de verhalen")
	for s: Dictionary in uit_verhalen: _kaart(_kolom, s, hoog)
	_toon()

func _knop(waar: Control, id: String, soort: String, maat: Vector2, doe: Callable) -> Button:
	var k := Button.new()
	k.name = id
	k.theme_type_variation = soort
	k.custom_minimum_size = maat
	k.size = maat
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	waar.add_child(k)
	return k

func _tussenkop(tekst: String) -> void:
	var l := Label.new()
	l.text = tekst
	l.theme_type_variation = "Kop"
	l.add_theme_font_size_override("font_size", 20)
	l.custom_minimum_size = Vector2(0.0, Regels.KOPJE)
	l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not Boek.op_papier(self): l.add_theme_stylebox_override("normal", PixelVak.maak(Color(Stijl.PAPIER, 0.88), Color(Stijl.PAPIER, 0.0), Vector2(14, 2), 0))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kolom.add_child(l)

func _kaart(waar: Control, s: Dictionary, hoog: float) -> void:
	var dicht := s.has("verhaal") and not Regels.mag(s)
	var k := _knop(waar, "spel_" + str(s["id"]), "Zacht", Vector2(_breed, hoog), _start.bind(s))
	k.disabled = dicht
	k.mouse_filter = Control.MOUSE_FILTER_PASS                 # anders kun je niet schuiven als je vinger op een kaart begint
	_kaarten[s["id"]] = k
	var kop := _Kop.new()
	kop.name = "kop"
	kop.position = Vector2(6.0, 3.0)
	kop.size = Vector2(KOP, hoog - 12.0)
	k.add_child(kop)
	var pak := _Kop.new()
	pak.name = "pakje"
	pak.size = Vector2(30.0, 30.0)
	pak.position = Vector2(_breed - 38.0, 5.0)
	k.add_child(pak)
	var t := VBoxContainer.new()
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_theme_constant_override("separation", -2)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = Vector2(KOP + 14.0, 2.0)
	t.size = Vector2(_breed - KOP - 22.0, hoog - 10.0)
	k.add_child(t)
	if dicht: for c: Control in [kop, t]: c.modulate.a = 0.55
	for q: Array in [[s["naam"], Stijl.KNOP, 20 if not ruim() else 22], [Regels.EERST % s["nr"] if dicht else s["regel"], Stijl.LEES, 16 if not ruim() else 18]]:
		var l := Label.new()
		l.text = str(q[0])
		if q[1] == Stijl.KNOP and Boek.op_papier(self):            # de smalste bladzij: de naam loopt niet onder het pakje door
			while q[2] > 16 and Stijl.KNOP.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, q[2]).x > _breed - KOP - 56.0: q[2] -= 1
		l.add_theme_font_override("font", q[1])
		l.add_theme_font_size_override("font_size", q[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_child(l)

## De koppen, en de wolken aan de lucht. Is het pakket net binnen, dan komt er nog wat bij.
func _toon() -> void:
	for s: Dictionary in Oefening.te_spelen() + Regels.uit_verhalen():
		if not _kaarten.has(s["id"]): continue
		var k: _Kop = _kaarten[s["id"]].get_node("kop")
		k.plaat = Regels.kop(str(s.get("kop", "")))
		k.queue_redraw()
		var pak: _Kop = _kaarten[s["id"]].get_node("pakje")
		pak.plaat = Regels.pakje(s)
		pak.queue_redraw()
	for c in _lucht.get_children(): c.queue_free()
	var wolken := Oefening.lucht().map(Regels.wolk).filter(func(q: Platen.Plaat) -> bool: return q != null)
	_titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if wolken.is_empty() else HORIZONTAL_ALIGNMENT_LEFT      # dan is er rechts lucht voor de wolken
	var breed := _titel.get_theme_font("font").get_string_size(_titel.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _titel.get_theme_font_size("font_size")).x + 28.0
	_papier.size = Vector2(breed, 42.0)
	_papier.position = Vector2(_titel.position.x - 14.0 if not wolken.is_empty() else _titel.position.x + (_titel.size.x - breed) * 0.5, _titel.position.y + 3.0)
	var p := heel(PixelVak.PX, 1.0) if ruim() else 1.0
	var eind := _titel.position.x + _titel.size.x + 58.0       # de nieuwste rechts, en zoveel als er naast elkaar passen
	for i in range(wolken.size() - 1, -1, -1):
		var q: Platen.Plaat = wolken[i]
		var r := TextureRect.new()
		r.texture = q.tex
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.size = q.maat() * p
		if eind - r.size.x < _papier.position.x + _papier.size.x + 8.0:
			r.free()
			break
		eind -= r.size.x
		r.position = Vector2(eind, _titel.position.y + 24.0 - r.size.y * 0.5 + 5.0 * (i % 2)).round()
		eind -= 14.0                                         # ze drijven elk zes heen en weer
		_lucht.add_child(r)
		if Hoofd.rust: continue
		var t := r.create_tween().set_loops()
		for dx: float in [6.0, -6.0]: t.tween_property(r, "position:x", r.position.x + dx, 7.0 + i).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# ------------------------------------------------------------------ een spel

func _start(s: Dictionary) -> void:
	if _bezig: return
	_bezig = true
	LeesRonde.gezegd = {}
	Pakket.zorg(["woorden-aflevering1"], Callable(), true)      # de letters en de losse woorden: ook hier wordt een woord gespeld
	Oor.probeer()                                           # deed het oor of de microfoon het eerst niet: nu misschien wel
	if Oor.moet_vragen() and not (await Hoofd.nu.vraag("luister")).has("hoort"):
		_bezig = false
		return
	if s.has("verhaal"): await Hoofd.nu.speel_los(s)          # het verhaal neemt het over: dit blad gaat dan weg, en ligt er daarna weer
	elif await Oefening.haal(s["vorm"], s["in"]):
		var was := _kleed_aan()
		await _speel(s)
		_kleed_uit(was)
	_bezig = false
	_toon()

func _speel(s: Dictionary) -> void:
	var half: Dictionary = Regels.half(str(s["id"]))
	while true:
		var in_: Dictionary = half["in"] if not half.is_empty() else Oefening.invoer(s["vorm"], s["in"])
		var b := Hoofd.nu.leg_op(s["vorm"], {"id": s["id"], "in": in_, "stand": half.get("stand", {}), "hint": half.get("hint", 0), "speler": Regels.dier() + "@speler",
			"maatje": "muis@komma", "hints": Oefening.hints(s["vorm"], s["in"])}) as Speelvorm
		b.bewaar.connect(func(st: Dictionary) -> void: Regels.leg_weg({"id": s["id"], "in": in_, "stand": st, "hint": b.hint_nr}))
		_stil(true)
		var u: Dictionary = await Hoofd.nu.uitkomst(b)
		_stil(false)
		Oefening.tel(u.get("gevonden", []))
		if u.get("weg", false): return
		half = {}
		Regels.leg_weg({})
		await Oefening.uit(s["vorm"], s["in"])
		if int((await Hoofd.nu.vraag("gesprek", {"zeg": Regels.UIT, "kies": Regels.NOG_EENS, "licht": true})).get("keuze", -1)) != 0: return

## Wat onder het spel ligt hoeft niet mee te draaien.
func _stil(ja: bool) -> void:
	var onder := Hoofd.nu.scherm
	for c: Control in [onder, self]:
		if ja:
			_onder[c] = c.process_mode
			c.process_mode = Node.PROCESS_MODE_DISABLED
		else: c.process_mode = _onder[c]
	onder.visible = not ja

## Wie er praat, en de vaste zinnen: die van aflevering 1. Loopt er een verhaal (de wagon), dan komt het zijne daarna weer terug.
func _kleed_aan() -> Array:
	var was := [PratendPortret.figuren, LeesRonde.vast]
	var een := Aflevering.laad("aflevering1")
	PratendPortret.figuren = een.gegevens["figuren"].merged(Oefening.GASTEN, true)
	LeesRonde.vast = een.gegevens["vast"]
	return was

func _kleed_uit(was: Array) -> void:
	PratendPortret.figuren = was[0]
	LeesRonde.vast = was[1]

func terug() -> bool:
	klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"spelletjes": _kaarten.keys(), "bezig": _bezig, "wolken": Oefening.lucht()}

## De kop links op een kaart: een plaatje op zijn voeten.
class _Kop extends Control:
	var plaat: Platen.Plaat
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		if plaat == null: return
		var p := PixelVak.PX
		var m := plaat.maat() * p
		if m.x > size.x + 8.0 or m.y > size.y + 4.0: m *= minf((size.x + 8.0) / m.x, (size.y + 4.0) / m.y)
		draw_texture_rect(plaat.tex, Rect2((((size - m) * 0.5) / p).round() * p, m), false)
