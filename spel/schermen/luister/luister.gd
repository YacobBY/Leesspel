# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Mag het spel luisteren? Komma vraagt het in een zin, met een grote knop: de browser geeft de microfoon alleen na een tik. Verhaal.speel() legt dit blad
## neer als hij hier nog niet mocht, voor het dier kiezen; daarna is het er niet meer.
##   begin({})     klaar({"hoort": bool})     {} bij de terugknop
##   begin({"nee": true})     het ligt over wat er was: het oor doet het niet, en iemand wil het nog eens proberen
##
## Mag het niet, of doet het oor of de microfoon het niet, dan is dit het wachtblad: Komma zegt dat hij het kind niet hoort en wie hem kan helpen, en eronder
## staat voor een groot mens wat er te doen is. Een tik probeert het nog eens, en om de paar tellen probeert het spel het zelf (Oor.probeer_zacht). Lukt het, ook bij
## het slotje van de browser, dan is dit meteen klaar en gaat het verhaal verder. Weglopen kan altijd (het kruisje of de terugknop).
## Knoppen: luister, weg. Alleen als Oor.tikken_mag aan staat ook `verder`: dan gaat het verhaal, ook vanzelf na een tijdje, door met tikken.

const DalBeeld := preload("res://schermen/titel/dal.gd")
const Gesprek := preload("res://schermen/gesprek/gesprek.gd")
const WIE := "komma"
const TEKST := {"vraag": "Mag ik luisteren als jij voorleest?", "toestaan": "Je toestel vraagt iets. Kies: toestaan.",
	"nee": "Ik hoor jou niet. Vraag een groot mens om hulp."}
const JA := ["Ja, dat mag!", "Het geluid blijft in dit toestel."]
const NOG_EENS := ["Hoor je mij?", "Voor grote mensen: zet bij het slotje naast het adres de microfoon aan."]
## Mag er niet getikt worden (Oor.tikken_mag), dan staat wat een groot mens moet doen niet op de knop maar eronder.
const PROBEER := ["Hoor je mij?", "Ik probeer het nog een keer."]            ## op een knop praat het kind, ook in de kleine letters
const GROOT := "Voor grote mensen: zet de microfoon aan bij het slotje naast het adres. Lukt luisteren hier niet? Probeer dan Chrome."
const HERPROBEER_S := 6.0               ## zo vaak probeert het spel het zelf nog eens
const BREED := 312.0
const HOOG := 176.0
const TUSSEN := 14.0
const KOMMA_PX := 2.0                   ## eenheden per kunstpixel van zijn portret
const WACHT_MS := 450                   ## een dubbele tik op "Speel" is nog geen antwoord
const ANTWOORD_S := 12.0                ## de browser vraagt niets en antwoordt niet
const VRAAGT_S := 40.0                  ## hij vraagt het, en niemand zegt iets: het kind haalt misschien iemand. `verder` staat er eerder
const VERDER_S := 25.0                  ## zo lang na "nee" gaat het vanzelf verder

class Knop extends Button:
	var _rond := _Rond.new()
	var _groot := Label.new()
	var _klein := Label.new()
	func _init() -> void:
		name = "luister"
		add_child(_rond)
		var kolom := VBoxContainer.new()
		kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kolom.alignment = BoxContainer.ALIGNMENT_CENTER
		kolom.add_theme_constant_override("separation", 2)
		add_child(kolom)
		for r: Array in [[_groot, "Kop", 28], [_klein, "Dier", 18]]:
			var l: Label = r[0]
			l.theme_type_variation = r[1]
			l.add_theme_font_size_override("font_size", r[2])
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = BREED - 126.0          # anders rekent het zijn hoogte eerst zonder breedte uit
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			kolom.add_child(l)
		resized.connect(func() -> void:
			_rond.position = Vector2(18.0, roundf((size.y - _rond.size.y) * 0.5) - 2.0)
			kolom.position = Vector2(_rond.position.x + _rond.size.x + 14.0, 8.0)
			kolom.size = Vector2(size.x - 126.0, size.y - 20.0)
			pivot_offset = size * 0.5)
		var v := PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(14, 8), 5, 5)
		var in_ := PixelVak.maak(Stijl.PAPIER.lerp(Stijl.RAND, 0.1), Stijl.RAND, Vector2(14, 8), 0, 5)
		in_.dik = v.dik
		for w: String in ["normal", "hover", "focus", "disabled"]: add_theme_stylebox_override(w, v)
		add_theme_stylebox_override("pressed", in_)
	func zet(t: Array) -> void:
		_groot.text = t[0]
		_klein.text = t[1]
		_klein.add_theme_font_size_override("font_size", 15 if t == NOG_EENS else 18)

class _Rond extends Control:
	func _init() -> void:
		size = Vector2(80, 80)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _draw() -> void:
		var ci := get_canvas_item()
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size), Stijl.RAND, 5)
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-2.0 * PixelVak.PX), Stijl.GROEN, 4)
		var t := PixelIcoon.plaatje("mic")
		var m := t.get_size() / PixelIcoon.FIJN * 3.0 * PixelVak.PX
		draw_texture_rect(t, Rect2(((size - m) * 0.5).round(), m), false)

var _over_iets := false                 ## het ligt over een gesprek of de wereld heen
var _achter := Control.new()             ## het dal, of het vel; in het boek is er al een bladzij, en staat het dal links
var _dal: Node2D
var _komma := PratendPortret.new()
var _ballon := SpreekBallon.nieuw()
var _knop := Knop.new()
var _verder := Button.new()
var _groot := Label.new()               ## wat een groot mens moet doen
var _weg := Button.new()
var _mic := ""                          ## "" | "wacht" (gevraagd) | "vraagt" (de browser laat het zien) | "nee"
var _s := 0.0                           ## s sinds dat veranderde
var _uit := false
var _open_ms := Time.get_ticks_msec()

func begin(g: Dictionary) -> void:
	_over_iets = bool(g.get("nee", false))
	_vol(_achter)
	if _over_iets: _vol(Panel.new(), _achter).add_theme_stylebox_override("panel", Gesprek.Vel.new())
	else:
		_dal = DalBeeld.new()
		_achter.add_child(_dal)
		_dal.begin(true)
		_vol(ColorRect.new(), _achter).color = Color(Stijl.ROOM, 0.42)
	var hoog := _vol(Control.new())
	hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 20
	hoog.add_child(_komma)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.minimum_size_changed.connect(_leg, CONNECT_DEFERRED)       # de hoogte volgt uit de breedte
	_ballon.zin().tikbaar = true                                        # het oor is dicht: een tik op een woord spelt het
	hoog.add_child(_ballon)
	_knop.pressed.connect(_op_luister)
	hoog.add_child(_knop)
	_verder.name = "verder"
	_verder.text = "Verder"
	_verder.theme_type_variation = "Zacht"
	_verder.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	PixelIcoon.op(_verder, "verder")
	_verder.pressed.connect(func() -> void:
		if _te_vroeg(): return
		Geluid.speel("tik")
		if _mic == "vraagt": Oor.geef_op()
		_klaar(false))
	hoog.add_child(_verder)
	_groot.text = GROOT
	_groot.theme_type_variation = "Klein"
	_groot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_groot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_groot.add_theme_stylebox_override("normal", PixelVak.maak(Stijl.ROOM, Stijl.ROOM, Vector2(10, 6), 0))      # op het gras is het anders slecht te lezen
	_groot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_groot.hide()
	hoog.add_child(_groot)
	_weg.name = "weg"
	_weg.theme_type_variation = "Rond"
	_weg.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	PixelIcoon.op(_weg, "weg")
	_weg.size = Vector2(46, 46)
	_weg.pressed.connect(func() -> void:
		Geluid.speel("terug")
		terug())
	_weg.hide()
	hoog.add_child(_weg)
	Oor.microfoon.connect(_op_mic)
	resized.connect(_leg)
	if _over_iets: _zet_nee()
	else:
		_verder.hide()
		_knop.zet(JA)
		_zeg("vraag", "blij")
	if Hoofd.rust: return
	_knop.scale = Vector2(0.8, 0.8)
	_knop.modulate.a = 0.0
	var t := _knop.create_tween()
	t.tween_interval(0.08)
	t.tween_property(_knop, "modulate:a", 1.0, 0.06)
	t.parallel().tween_property(_knop, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _vol(c: Control, onder: Control = self) -> Control:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	onder.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

## Van boven naar beneden: Komma, de ballon waar hij overheen kijkt, de knop, en `verder`.
func _leg() -> void:
	var v := veilig()
	var breed := vel(BREED) if not Hoofd.boek else minf(size.x - 40.0, 400.0)      # op een tablet groeit het mee
	_achter.visible = not Hoofd.boek
	if _dal != null and not Hoofd.boek: _dal.leg(size.x, size.y, size.y * 0.55)
	var links := roundf((size.x - breed) * 0.5)
	var hoogst := 0.0                               # de hoogste ballon: dan verspringt er niets
	for t: String in TEKST.values(): hoogst = maxf(hoogst, SpreekBallon.hoogte(t, breed))
	var komma := PratendPortret.GEZICHT * KOMMA_PX
	var onder := LeesRonde.KNOP_HOOG if Oor.tikken_mag else ceilf(Stijl.LEES.get_multiline_string_size(GROOT, HORIZONTAL_ALIGNMENT_LEFT, breed - 20.0, 16).y) + 14.0
	var y := v.position.y + maxf(8.0, (v.size.y - komma - hoogst - HOOG - 2.0 * TUSSEN - onder) * 0.4)
	_komma.maat(KOMMA_PX)
	_komma.position = Vector2((size.x - PratendPortret.BREED * KOMMA_PX) * 0.5, y).round()
	y = roundf(y + komma)
	_ballon.size = Vector2(breed, SpreekBallon.hoogte(_ballon.tekst(), breed))
	_ballon.position = Vector2(links, y)
	_ballon.punt = 0.5
	y += hoogst + TUSSEN
	_knop.position = Vector2(links, y)
	_knop.size = Vector2(breed, HOOG)
	_verder.position = Vector2(links, y + HOOG + TUSSEN)
	_verder.size = Vector2(breed, LeesRonde.KNOP_HOOG)
	_groot.position = _verder.position
	_groot.size = Vector2(breed, onder)
	_weg.position = Vector2(v.end.x - _weg.size.x - 6.0, v.position.y + 6.0)

func _zeg(soort: String, gevoel: String) -> void:
	_komma.zet(WIE if PratendPortret.plaat_van(WIE) != "" else "muis@komma", gevoel)
	_ballon.spreek(TEKST[soort], "", WIE, gevoel)
	_leg()

func _zet_nee() -> void:
	_mic = "nee"
	_s = 0.0
	_open_ms = Time.get_ticks_msec()
	_knop.zet(NOG_EENS if Oor.tikken_mag else PROBEER)
	_verder.visible = Oor.tikken_mag
	_groot.visible = not Oor.tikken_mag
	_weg.visible = not Oor.tikken_mag
	_zeg("nee", "sip")

func _te_vroeg() -> bool:
	return not Hoofd.rust and Time.get_ticks_msec() - _open_ms < WACHT_MS

func _op_luister() -> void:
	if _te_vroeg() or _mic in ["wacht", "vraagt"]: return
	Geluid.speel("kies")
	_mic = "wacht"
	_s = 0.0
	Oor.probeer(true)

func _op_mic(stand_: String) -> void:
	match stand_:
		"mag": if _mic != "nee" or not _over_iets or Oor.tikken_mag: _klaar(true)      # anders wachten we in _process tot ook het oor er is
		"vraagt":
			if _mic != "wacht": return
			_mic = stand_
			_s = 0.0
			_zeg("toestaan", "neutraal")
		_: if _mic in ["wacht", "vraagt"]: _zet_nee()

func _klaar(hoort: bool) -> void:
	if _uit: return
	_uit = true
	if not hoort: LeesRonde.gezegd["hoorniet"] = true          # dat zegt hij straks niet nog eens
	klaar.emit({"hoort": hoort})

func _process(delta: float) -> void:
	_komma.praat = _ballon.praat()
	_s += delta
	if _mic == "vraagt" and _s > ANTWOORD_S: (_verder if Oor.tikken_mag else _weg).show()          # wachten hoeft niet
	if _mic == "wacht" and _s > ANTWOORD_S or _mic == "vraagt" and _s > VRAAGT_S:
		Oor.geef_op()
		_zet_nee()
	elif Oor.tikken_mag:
		if _mic == "nee" and not _over_iets and _s > VERDER_S: _klaar(false)
	elif _mic == "nee":
		if _over_iets and Oor.kan() and Oor.mic_nee == "": _klaar(true)          # het oor doet het weer
		elif delta > 0.0 and fmod(_s, HERPROBEER_S) < delta: Oor.probeer_zacht()

func terug() -> bool:
	if _uit: return true
	_uit = true
	klaar.emit({})
	return true

func _exit_tree() -> void:
	if _ballon.bezig(): Geluid.zwijg()

func stand() -> Dictionary:
	return {"tekst": _ballon.tekst(), "mic": _mic}
