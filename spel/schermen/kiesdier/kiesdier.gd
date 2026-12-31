# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Welk dier ben jij? Vier grote vakken; een tik is meteen de keus, met een sprongetje erbij.
##   begin({"spelers": [{id, naam, plaat, ...}]})   klaar({"speler": id})     {} bij de terugknop
## Knoppen: dier_<id>, terug (rechtsboven: toch niet).
##   if await KiesDier.ander(): ...        een ander dier voor dit kind, in al zijn verhalen (de titel, en Mijn spellen)

const Dier := preload("res://schermen/wereld/dier.gd")
const DalBeeld := preload("res://schermen/titel/dal.gd")
const VRAAG := "Welk dier ben jij?"
const KOMMA := "Kies maar! Ik pas op de tas."
const STEM := {"hond": "woef", "poes": "miauw", "konijn": "snuif", "vos": "kef"}
const VAK := Vector2(156, 180)
const TUSSEN := 12.0
const WACHT_MS := 450                   ## een dubbele tik op "Speel" of "Ja, opnieuw" kiest nog geen dier
const GROOT := 2.0                      ## kunstpixels van het dier zijn hier twee keer zo groot
const VLOER := [Color("bde09a"), Color("ffe9a0"), Color("fbcbd5"), Color("b5d8f2")]

const DIEREN := [["hond", "de hond"], ["poes", "de poes"], ["konijn", "het konijn"], ["vos", "de vos"]]

var _dieren := {}                      ## id -> Dier
var _knoppen := {}
var _gekozen := ""
var _groei := 1.0                      ## op een tablet zijn de vakken groter, met hele pixels
var _vak := VAK
var _open_ms := Time.get_ticks_msec()

## Je dier blijft je dier, in alle verhalen. Hier kiest het kind een ander; false = toch niet.
static func ander() -> bool:
	var u: Dictionary = await Hoofd.nu.vraag("kiesdier", {"spelers": DIEREN.map(func(d: Array) -> Dictionary: return {"id": d[0], "naam": d[1], "plaat": d[0] + "@speler"})})
	if str(u.get("speler", "")) == "": return false
	Staat.boek["speler"] = str(u["speler"])
	Staat.boek = Staat.boek                                 # alleen een toewijzing bewaart
	if str(Staat.verhaal.get("speler", "")) != "": Staat.verhaal = Staat.verhaal.merged({"speler": u["speler"]}, true)
	return true

func begin(g: Dictionary) -> void:
	if not Hoofd.boek:                           # in het boek ligt dit blad op de rechterbladzij, en is het dal links al te zien
		var dal: Node2D = DalBeeld.new()
		add_child(dal)
		dal.begin(true)
		dal.leg(size.x, size.y, size.y * 0.55)
		var waas := ColorRect.new()                  # het dal wat lichter, dan vallen de vier dieren op
		waas.color = Color(Stijl.ROOM, 0.42)
		waas.mouse_filter = Control.MOUSE_FILTER_IGNORE
		waas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(waas)
	var hoog := Control.new()
	hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 20
	hoog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hoog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(hoog)
	var spelers: Array = g.get("spelers", [])
	var rijen := ceili(spelers.size() / 2.0)
	var v := veilig()
	if ruim():
		_groei = heel(minf(vel() / SMAL, (v.size.y - 100.0) / (rijen * (VAK.y + TUSSEN))), PixelVak.PX * GROOT)
		_vak = (VAK * _groei).round()
	elif Hoofd.boek:                             # zo groot als de bladzij breed is, en Komma past er nog onder
		_groei = heel(minf((size.x - 40.0) / (2.0 * VAK.x + TUSSEN), (v.size.y - 200.0) / (rijen * (VAK.y + TUSSEN))), PixelVak.PX * GROOT)
		_vak = (VAK * _groei).round()
	var alles := 64.0 + rijen * _vak.y + (rijen - 1) * TUSSEN
	var top := v.position.y + maxf(16.0, (v.size.y - alles) * 0.3)
	var kop := PanelContainer.new()
	var tekst := Label.new()
	tekst.text = VRAAG
	tekst.theme_type_variation = "Kop"
	tekst.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kop.add_child(tekst)
	hoog.add_child(kop)
	kop.position = Vector2(roundf((size.x - 2.0 * _vak.x - TUSSEN) * 0.5), top)
	kop.size = Vector2(2.0 * _vak.x + TUSSEN - 58.0, 52.0)
	var weg := Button.new()                      # niet elk toestel heeft een terugknop
	weg.name = "terug"
	weg.theme_type_variation = "Rond"
	weg.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weg.size = Vector2(50, 50)
	weg.position = Vector2(kop.position.x + kop.size.x + 8.0, top + 1.0)
	weg.pressed.connect(func() -> void:
		if not Hoofd.rust and Time.get_ticks_msec() - _open_ms < WACHT_MS: return
		Geluid.speel("terug")
		terug())
	PixelIcoon.op(weg, "weg")
	hoog.add_child(weg)
	weg.z_index = 60                             # de staart van de poes komt er niet overheen
	for i in spelers.size():
		var s: Dictionary = spelers[i]
		var k := Button.new()
		k.name = "dier_" + str(s["id"])
		k.theme_type_variation = "Zacht"
		k.size = _vak
		k.position = Vector2(kop.position.x + (i % 2) * (_vak.x + TUSSEN), top + 64.0 + (i / 2) * (_vak.y + TUSSEN))
		k.pressed.connect(_kies.bind(str(s["id"])))
		hoog.add_child(k)
		_knoppen[s["id"]] = k
		_zet_dier(k, s, i)
		if not Hoofd.rust:
			k.pivot_offset = _vak * 0.5
			k.scale = Vector2(0.7, 0.7)
			k.modulate.a = 0.0
			var t := k.create_tween()
			t.tween_interval(0.12 + i * 0.09)
			t.tween_property(k, "modulate:a", 1.0, 0.06)
			t.parallel().tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var onder := top + alles
	if v.end.y - onder > 96.0: _zet_komma(hoog, kop.position.x, minf(onder + 128.0, v.end.y - 18.0))

## Het maatje staat eronder te wachten; op een laag scherm is daar geen plaats voor.
func _zet_komma(waar: Control, links: float, voet: float) -> void:
	var toneel := Node2D.new()
	toneel.scale = Vector2.ONE * PixelVak.PX * 1.5
	toneel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	toneel.position = Vector2(links + 40.0, voet - 8.0)
	waar.add_child(toneel)
	var d := _los(Dier.maak({"oorsprong": [0, 0]}, "komma", "muis@komma", Vector2.ZERO, 0))
	toneel.add_child(d)
	d.wacht_op_je = true                         # wuift af en toe
	var b := Ballon.maak(KOMMA, 0.0, false, true)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.links = true
	b.punt = 0.55
	waar.add_child(b)
	b.position = Vector2(links + 92.0, voet - (96.0 if not ruim() else 72.0))
	var breed := minf(size.x - b.position.x - 20.0, 330.0)
	b.minimum_size_changed.connect(func() -> void: b.size = Vector2(breed, 0.0), CONNECT_DEFERRED)      # de hoogte volgt uit de breedte
	b.size = Vector2(breed, 0.0)

## Een Dier hoort in de wereld, met een vaste diepte; hier moet het gewoon boven zijn vak liggen.
func _los(d: Node2D) -> Node2D:
	d.z_index = 1
	for c in d.get_children(): if c is Sprite2D: c.z_as_relative = true
	return d

func _zet_dier(k: Button, s: Dictionary, i: int) -> void:
	var naam := Label.new()
	naam.text = str(s["naam"])
	naam.theme_type_variation = "Dier"
	naam.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	naam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(naam)
	naam.position = Vector2(0, _vak.y - 46.0)
	naam.size = Vector2(_vak.x, 32.0)
	var vloer := _Vloer.new()
	vloer.kleur = VLOER[i % VLOER.size()]
	vloer.position = Vector2(_vak.x * 0.5, roundf(112.0 * _groei))
	vloer.scale = Vector2.ONE * _groei
	k.add_child(vloer)
	var toneel := Node2D.new()
	toneel.scale = Vector2.ONE * PixelVak.PX * GROOT * _groei
	toneel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	toneel.position = Vector2(_vak.x * 0.5, roundf(112.0 * _groei))
	k.add_child(toneel)
	var d := _los(Dier.maak({"oorsprong": [0, 0]}, str(s["id"]), str(s["plaat"]), Vector2.ZERO, 3 if i % 2 else 0))
	d.position = Vector2(-1.0 if i % 2 == 0 else 1.0, 0.0)
	toneel.add_child(d)
	_dieren[s["id"]] = d

func _kies(id: String) -> void:
	if _gekozen != "" or not Hoofd.rust and Time.get_ticks_msec() - _open_ms < WACHT_MS: return
	_gekozen = id
	Geluid.speel("kies")
	if not Geluid.dier("speler_" + id, "blij", 3): Geluid.speel(STEM.get(id, "hee"))      # zo klinkt dit dier straks ook in het verhaal
	if not Hoofd.rust:
		for ander: String in _knoppen:
			if ander == id: continue
			_knoppen[ander].disabled = true
			_knoppen[ander].create_tween().tween_property(_knoppen[ander], "modulate:a", 0.35, 0.2)
		_dieren[id].doe("juich", 900)
		var k: Button = _knoppen[id]
		Feest.bij(k.get_parent(), Rect2(k.position, k.size))
		await get_tree().create_timer(0.95).timeout
		if not is_inside_tree(): return
	klaar.emit({"speler": id})

func terug() -> bool:
	if _gekozen == "": klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"tekst": VRAAG, "gekozen": _gekozen}

## Een rond kleedje onder het dier, in kunstpixels.
class _Vloer extends Control:
	var kleur := Color.WHITE
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var p := PixelVak.PX * 2.0
		for y in range(-6, 7):
			var b := roundf(24.0 * sqrt(1.0 - pow(y / 6.6, 2.0)))
			draw_rect(Rect2(-b * p, (y + 1) * p, 2.0 * b * p, p), kleur.lerp(Stijl.RAND, 0.12) if y > 4 else kleur)
