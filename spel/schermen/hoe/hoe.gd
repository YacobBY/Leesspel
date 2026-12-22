# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Hoe wil jij spelen? Voorlezen, of lezen en tikken. Allebei even goed; de keus is de instelling "liever_tikken" en kan altijd anders.
##   begin({"eerste": true})     klaar({"hoe": "lees" | "tik"})     {} bij de terugknop
## `eerste`: aan het begin van een verhaal, in het dal. Anders (het lampje, de knop bij een gesprek) ligt het als een blad over wat er was, met
## een knop `dicht`; dan verandert er niets.
##
## Na een keus blijft staan wat Komma zegt tot het gelezen kan zijn (een woord per seconde). Een pijltje op de gekozen kaart wenkt: een tik gaat meteen door. Een
## tik op de andere kaart is dan gewoon een nieuwe keus.
##
## Kiest het kind voorlezen en mocht de microfoon hier nog niet, dan vraagt de browser het nu, in dezelfde tik. Mag het niet, dan is er niets aan
## de hand: het gaat verder met tikken. Tikken kan ook terwijl de vraag er staat.
## Knoppen: hoe_lees, hoe_tik, dicht.

const DalBeeld := preload("res://schermen/titel/dal.gd")
const Gesprek := preload("res://schermen/gesprek/gesprek.gd")
const WIE := "komma"
const TEKST := {"vraag": "Hoe wil jij spelen?", "toestaan": "Je toestel vraagt iets. Kies: toestaan.", "lees_ja": "Fijn! Straks hoor ik jou.",
	"tik_ja": "Goed! Lees de zin en tik erop.", "nee": "Dat geeft niets. Dan tikken we samen!"}
## id: [icoon, kleur van het rondje, groot, klein]
const KAARTEN := {"lees": ["mic", Stijl.GROEN, "Ik lees voor", "Komma luistert. Het geluid blijft in dit toestel."],
	"tik": ["vinger", Stijl.GEEL, "Ik tik", "Ik lees zelf en tik de zin aan."]}
const BREED := 312.0
const LAAGST := 150.0                   ## zo hoog is een kaart minstens
const HOOGST := 176.0
const TUSSEN := 16.0
const KOMMA_PX := 4.0 / 3.0             ## eenheden per kunstpixel van zijn portret
const WACHT_MS := 450                   ## een dubbele tik op "Speel" kiest nog niets, en een dubbele tik op een kaart slaat niet over wat Komma zegt
const ANDERS_MS := 1000                 ## zo kort na een keus was een tik op de andere kaart een misser
const ANTWOORD_S := 12.0                ## de browser vraagt niets en antwoordt niet: dan gaat het met tikken

class Kaart extends Button:
	var keus := false:                   ## deze is het nu: een dikke rand
		set(w):
			keus = w
			_vak()
	func _init(id: String, breed: float) -> void:
		name = "hoe_" + id
		var k: Array = KAARTEN[id]
		var rond := _Rond.new()
		rond.kleur = k[1]
		rond.icoon = k[0]
		add_child(rond)
		var kolom := VBoxContainer.new()
		kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kolom.alignment = BoxContainer.ALIGNMENT_CENTER
		kolom.add_theme_constant_override("separation", 2)
		add_child(kolom)
		for r: Array in [[k[2], "Kop", 28], [k[3], "Dier", 18 if breed < 380.0 else 20]]:
			var l := Label.new()
			l.text = r[0]
			l.theme_type_variation = r[1]
			l.add_theme_font_size_override("font_size", r[2])
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = breed - 126.0          # anders rekent het zijn hoogte eerst zonder breedte uit
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			kolom.add_child(l)
		resized.connect(func() -> void:
			rond.position = Vector2(18.0, roundf((size.y - rond.size.y) * 0.5) - 2.0)
			kolom.position = Vector2(rond.position.x + rond.size.x + 14.0, 8.0)
			kolom.size = Vector2(breed - 126.0, size.y - 20.0)
			pivot_offset = size * 0.5)
		_vak()
	func _vak() -> void:
		var vul := Stijl.PAPIER
		var v := PixelVak.maak(vul, Stijl.RAND, Vector2(14, 8), 3, 5)
		if keus: v.dik = 5
		var in_ := PixelVak.maak(vul.lerp(Stijl.RAND, 0.1), Stijl.RAND, Vector2(14, 8), 0, 5)
		in_.dik = v.dik
		for w: String in ["normal", "hover", "focus", "disabled"]: add_theme_stylebox_override(w, v)
		add_theme_stylebox_override("pressed", in_)

class _Rond extends Control:
	var kleur := Color.WHITE
	var icoon := "mic"
	func _init() -> void:
		size = Vector2(80, 80)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _draw() -> void:
		var ci := get_canvas_item()
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size), Stijl.RAND, 5)
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-2.0 * PixelVak.PX), kleur, 4)
		var t := PixelIcoon.plaatje(icoon)
		var m := t.get_size() / PixelIcoon.FIJN * 3.0 * PixelVak.PX
		draw_texture_rect(t, Rect2(((size - m) * 0.5).round(), m), false)

var _eerste := false
var _kaarten := {}                      ## "lees", "tik" -> Kaart
var _komma := PratendPortret.new()
var _ballon := SpreekBallon.nieuw()
var _dicht := Button.new()
var _keus := "lees"
var _uitkomst := ""                     ## gekozen: "lees" of "tik"; een tik gaat nu door
var _mic := ""                          ## "" | "wacht" (gevraagd) | "vraagt" (de browser laat het zien) | "mag" | "nee"
var _mic_s := 0.0
var _over := INF                        ## s tot het vanzelf doorgaat
var _open_ms := Time.get_ticks_msec()   ## toen het blad er kwam, of toen het kind het laatst koos
var _pijl := TextureRect.new()
var _staat_s := 0.0                     ## s dat deze zin er staat

func begin(g: Dictionary) -> void:
	_eerste = bool(g.get("eerste", false))
	if _eerste:
		var dal: Node2D = DalBeeld.new()
		add_child(dal)
		dal.begin(true)
		dal.leg(size.x, size.y, size.y * 0.55)
		_vlak_vol(ColorRect.new()).color = Color(Stijl.ROOM, 0.42)
	else: _vlak_vol(Panel.new()).add_theme_stylebox_override("panel", Gesprek.Vel.new())
	var hoog := _vlak_vol(Control.new())
	hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 20
	hoog.add_child(_komma)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.links = true
	_ballon.minimum_size_changed.connect(_leg, CONNECT_DEFERRED)       # de hoogte volgt uit de breedte
	hoog.add_child(_ballon)
	var q := Platen.plaat("gemeen", "knop/verder")
	if q != null: _pijl.texture = q.tex
	_pijl.size = Vector2(20, 20) * PixelVak.PX
	_pijl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pijl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pijl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pijl.hide()
	for id: String in KAARTEN:
		var k := Kaart.new(id, vel(BREED))
		_kaarten[id] = k
		k.pressed.connect(_kies.bind(id))
		hoog.add_child(k)
	_dicht.name = "dicht"
	_dicht.theme_type_variation = "Rond"
	_dicht.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dicht.size = Vector2(46, 46)
	_dicht.visible = not _eerste
	_dicht.pressed.connect(func() -> void:
		Geluid.speel("terug")
		terug())
	hoog.add_child(_pijl)
	PixelIcoon.op(_dicht, "weg")
	hoog.add_child(_dicht)
	Oor.microfoon.connect(_op_mic)
	resized.connect(_leg)
	_zet_keus("tik" if bool(Staat.instelling("liever_tikken", false)) else "lees")
	_zeg("vraag", "blij")
	if Hoofd.rust: return
	for id: String in _kaarten:                     # ze komen een voor een op
		var k: Kaart = _kaarten[id]
		k.scale = Vector2(0.8, 0.8)
		k.modulate.a = 0.0
		var t := k.create_tween()
		t.tween_interval(0.08 if id == "lees" else 0.2)
		t.tween_property(k, "modulate:a", 1.0, 0.06)
		t.parallel().tween_property(k, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _vlak_vol(c: Control) -> Control:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

## Komma kijkt over de bovenste kaart, met zijn ballon ernaast.
func _leg() -> void:
	var v := veilig()
	var komma := PratendPortret.GEZICHT * KOMMA_PX
	var tekst := 0.0                                # de hoogste ballon: dan verspringt er niets
	var vlak := vel(BREED)
	var links := roundf((size.x - vlak) * 0.5)
	var naast := links + PratendPortret.BREED * KOMMA_PX + 14.0
	var breed := minf(links + vlak - naast, 280.0)
	for t: String in TEKST.values(): tekst = maxf(tekst, SpreekBallon.hoogte(t, breed))
	var boven := maxf(komma, tekst + 14.0)
	var hoog := clampf((v.size.y - boven - TUSSEN - 56.0) * 0.5, LAAGST, HOOGST)
	var alles := boven + 2.0 * hoog + TUSSEN
	var y := v.position.y + maxf(12.0 if _eerste else 58.0, (v.size.y - alles) * 0.36) + boven
	_komma.maat(KOMMA_PX)
	_komma.position = Vector2(links + 4.0, y - komma).round()
	for id: String in _kaarten:
		_kaarten[id].position = Vector2(links, roundf(y))
		_kaarten[id].size = Vector2(vlak, hoog)
		y += hoog + TUSSEN
	var h := SpreekBallon.hoogte(_ballon.tekst(), breed)
	_ballon.size = Vector2(breed, h)
	_ballon.position = Vector2(naast, _kaarten["lees"].position.y - 14.0 - h).round()
	_ballon.punt = clampf((h - 34.0) / h, 0.3, 0.8)
	_dicht.position = Vector2(v.end.x - _dicht.size.x - 6.0, v.position.y + 6.0)

func _zeg(soort: String, gevoel := "neutraal") -> void:
	_komma.zet(WIE if PratendPortret.plaat_van(WIE) != "" else "muis@komma", gevoel)
	_ballon.spreek(TEKST[soort], "", WIE, gevoel)
	_staat_s = 0.0
	_leg()

## Een woord per seconde, en anderhalve tel erbij.
static func _leestijd(soort: String) -> float:
	return 1.5 + TEKST[soort].split(" ").size()

func _zet_keus(id: String) -> void:
	_keus = id
	for k: String in _kaarten: _kaarten[k].keus = k == id

# ------------------------------------------------------------------ kiezen

func _kies(id: String) -> void:
	var bezig := _uitkomst != "" or _mic in ["wacht", "vraagt"]          # er is al gekozen
	if not Hoofd.rust and Time.get_ticks_msec() - _open_ms < (ANDERS_MS if bezig and id != _keus else WACHT_MS): return
	if bezig and id == _keus:
		_door()                                     # nog een tik op zijn eigen kaart: verder. Vraagt de browser nog iets, dan gebeurt er niets
		return
	_open_ms = Time.get_ticks_msec()
	Geluid.speel("kies")
	_uitkomst = ""
	_over = INF
	_zet_keus(id)
	Staat.stel_in("liever_tikken", id == "tik")
	if id == "tik":
		_mic = ""                                   # stond de vraag van de browser er nog, dan is dit het antwoord
		_gekozen("tik", "tik_ja")
	elif Oor.moet_vragen() or Oor.nu == "geen" and Oor.reden == "microfoon":
		_mic = "wacht"
		_mic_s = 0.0
		Oor.vraag_microfoon()
	else: _gekozen("lees", "lees_ja")

func _op_mic(stand_: String) -> void:
	if not _mic in ["wacht", "vraagt"]: return
	_mic = stand_
	match stand_:
		"vraagt": _zeg("toestaan")
		"mag": _gekozen("lees", "lees_ja")
		_:
			_mic = "nee"
			Staat.stel_in("liever_tikken", true)
			_zet_keus("tik")
			_gekozen("tik", "nee")

func _gekozen(uit: String, soort: String) -> void:
	_uitkomst = uit
	_over = _leestijd(soort)
	_zeg(soort, "blij")
	if Hoofd.rust:
		_door()
		return
	_komma.hop(6.0)
	var t: Tween = _kaarten[uit].create_tween()
	t.tween_property(_kaarten[uit], "scale", Vector2(1.04, 1.04), 0.09)
	t.tween_property(_kaarten[uit], "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _door() -> void:
	if _uitkomst == "" or _over == -INF: return
	_over = -INF
	klaar.emit({"hoe": _uitkomst})

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	if Hoofd.rust or Time.get_ticks_msec() - _open_ms >= WACHT_MS: _door()

func _process(delta: float) -> void:
	_komma.praat = _ballon.praat()
	_staat_s += delta
	_pijl.visible = _uitkomst != "" and _staat_s > 0.8
	var k: Kaart = _kaarten[_keus]
	_pijl.position = k.position + k.size - _pijl.size - Vector2(16.0 - (PixelVak.PX * 2.0 if fmod(_staat_s, 1.1) < 0.3 else 0.0), 18.0)
	if _mic == "wacht":
		_mic_s += delta
		if _mic_s > ANTWOORD_S: _op_mic("nee")
	if _over > 0.0 and _over < INF:
		_over -= delta
		if _over <= 0.0: _door()

func terug() -> bool:
	if _over != -INF: klaar.emit({"hoe": _uitkomst} if _uitkomst != "" else {})
	_over = -INF
	return true

func _exit_tree() -> void:
	if _ballon.bezig(): Geluid.zwijg()

func stand() -> Dictionary:
	return {"tekst": _ballon.tekst(), "keus": _keus, "mic": "" if _mic == "wacht" else _mic}
