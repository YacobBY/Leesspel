# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het speelplekje na de film, zolang het oor nog laadt: Komma klimt langzaam uit de tas. Aan hem zie je hoe ver het is: eerst de puntjes
## van zijn oren, dan zijn dichte ogen, dan zijn hele kopje, en aan het eind zit hij op de rand. In zijn ballon lopen acht klavertjes vol.
## Duurt het even, dan waaien er letters over de plaat om te vangen (kern/letterwind.gd); een woord dat af is laat je dier juichen.
## Intussen kan het kind alles in de film aantikken, ook een woord in de ballon: dat wordt gespeld. Lukt het niet, dan komt er een knop om door te gaan; duurt het
## alleen lang, dan is die er alleen als er getikt mag worden (Oor.tikken_mag). Weglopen kan altijd, met het pijltje (knop `weg`).
##   klaar(geduld)     true = het oor is er; false = het kind begint vast

signal klaar(geduld: bool)
signal speelt()                        ## het spelletje met de letters begint: het bord daarvan hangt boven aan de plaat

const LANG := 30.0                     ## s: dan mag het kind ook vast beginnen
const NA_KLAAR := 5.5                  ## s: even juichen, tijd om te lezen dat zijn oren wakker zijn, en dan door; de knop gaat meteen door
const ZIN := {"wacht": "Mijn oren worden wakker. Tik maar wat aan!", "klaar": "Mijn oren zijn wakker!", "lang": "Mijn oren zijn traag vandaag. Begin maar vast!", "geen": "Mijn oren doen het nu niet. Tikken mag ook!",
	"nog": "Mijn oren zijn traag vandaag. Nog even!", "doof": "Mijn oren doen het nu niet. Vraag een groot mens!"}      ## deze twee als er niet getikt mag worden: dan heeft vast beginnen geen zin
const KNOP := "Ik begin vast"
const DOOR := "Verder"
const KLAVERS := 8
const ONDER := 561.0                   ## rij van het dal waar de ballon begint: onder de vliegers in het gras

var _film: Node2D
var _ballon := Ballon.maak("", 0.4, true)
var _zinnen: Array[LeesZin] = [LeesZin.new(), LeesZin.new()]      ## elke zin op zijn eigen regel
var _weg := Button.new()
var _knop := Button.new()
var _meter := _Meter.new()
var _nu := ""                          ## welke ZIN er staat
var _s := 0.0
var _af := -1.0
var _uit := false
var _pop := 0.0
var _wenk := 1.5
var _wind := Letterwind.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func begin(film: Node2D, waar: Control) -> void:
	_film = film
	waar.add_child(_ballon)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.get_child(0).hide()
	var kolom := VBoxContainer.new()
	kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kolom.add_theme_constant_override("separation", 6)
	_ballon.add_child(kolom)
	for z in _zinnen:
		z.tikbaar = true
		kolom.add_child(z)
	_weg.name = "weg"
	_weg.theme_type_variation = "Rond"
	_weg.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	PixelIcoon.op(_weg, "weg")
	_weg.size = Vector2(46, 46)
	_weg.pressed.connect(func() -> void:
		Geluid.speel("terug")
		Hoofd.nu.terug())
	waar.add_child(_weg)
	var rij := HBoxContainer.new()
	rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rij.add_theme_constant_override("separation", 10)
	kolom.add_child(rij)
	rij.add_child(_meter)
	_knop.name = "begin"
	_knop.text = KNOP
	_knop.custom_minimum_size = Vector2(134, 48)
	_knop.add_theme_font_size_override("font_size", 18)
	_knop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_knop.visible = false
	_knop.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_einde(_af >= 0.0))
	rij.add_child(_knop)
	Oor.toestand.connect(_op_oor)
	_film.tas.wakker = 0.0
	_wind.ver = func() -> float: return Oor.voortgang if Oor.nu in ["uit", "laadt"] else 1.0
	_wind.begint.connect(speelt.emit)
	_wind.woord.connect(_op_woord)
	add_child(_wind)
	_zeg("wacht")
	if Oor.nu not in ["uit", "laadt"]: _op_oor(Oor.nu)

func leg(maat: Vector2, veilig: Rect2) -> void:
	_ballon.links = Hoofd.boek
	if Hoofd.boek:                                      # op de rechterbladzij, met de punt naar Komma in zijn tas
		var r := Hoofd.rechts
		_film.zak(0.0)
		_ballon.size = Vector2(r.size.x - 44.0, 0.0)
		var hoog := _ballon.get_combined_minimum_size().y
		var komma: float = Hoofd.links.position.y + _film.dal.position.y + _film.tas.kop().y * _film.dal.schaal
		_ballon.position = Vector2(r.position.x + 26.0, roundf(minf(komma - hoog * 0.5, r.end.y - Hoofd.randen[3] - hoog - 24.0)))
		_ballon.punt = clampf((komma + 14.0 - _ballon.position.y) / hoog, 0.25, 0.75)
		_weg.position = Vector2(r.end.x - _weg.size.x - 10.0, Hoofd.randen[1] + 10.0)
		return
	_ballon.size = Vector2(maat.x - 24.0, 0.0)
	var h := _ballon.get_combined_minimum_size().y
	var s: float = _film.dal.schaal
	var over: float = (ONDER - _film.slot()) * s + h + 12.0 - veilig.end.y         # past hij er op een laag scherm niet onder, dan zakt de camera wat
	_film.zak(ceilf(maxf(0.0, over) / s))
	_ballon.position = Vector2(12.0, minf(_film.dal.position.y + ONDER * s, veilig.end.y - h - 12.0))
	_ballon.punt = (_film.TASPLEK.x * s - 12.0) / _ballon.size.x
	_weg.position = Vector2(veilig.end.x - _weg.size.x - 6.0, veilig.position.y + 6.0)

func tekst() -> String:
	return str(ZIN.get(_nu, ""))

func _op_woord(_hoeveel: int) -> void:
	Geluid.speel("goed", -8.0)
	_film.held.doe("blij", 900)
	_film.dal.strooi("ster", _film.held.position + Vector2(0, -34), 6, 16.0)

func _traag() -> String: return "lang" if Oor.tikken_mag else "nog"

func _zeg(wat: String) -> void:
	if _nu == wat: return
	_nu = wat
	var per := str(ZIN[wat]).replace(". ", ".|").split("|")
	for i in 2:
		_zinnen[i].visible = i < per.size()
		_zinnen[i].zet(per[i] if i < per.size() else "", Stijl.MAAT_DIER)
	_meter.visible = wat not in ["geen", "doof"]
	_knop.visible = wat not in ["wacht", "nog"]
	_knop.text = DOOR if wat == "klaar" else KNOP
	_pop = 1.0
	_piep("blij" if wat == "klaar" else "neutraal", ZIN[wat].count(" ") + 1)

func _piep(gevoel: String, woorden: int) -> void:
	_film.tas.praat()
	_film.roep("komma", gevoel, woorden, "piepmuis")

func _op_oor(naam: String) -> void:
	if _uit or _af >= 0.0: return
	if naam in ["klaar", "opent", "vraagt", "luistert"]:
		_af = 0.0
		_film.tas.wakker = 1.0
		_film.tas.juich()
		_meter.vol = KLAVERS
		_wind.rond()                        # het woord waar het kind aan bezig is mag af
		_zeg("klaar")
		Geluid.speel("goed", -4.0)
		_film.dal.strooi("ster", _film.tas.kop() + Vector2(0, 8), 7, 16.0)
		_film.held.doe("blij", 1100)
	elif naam == "geen": _zeg("geen" if Oor.tikken_mag else "doof")
	elif _nu in ["geen", "doof"]: _zeg(_traag() if _s > LANG else "wacht")          # het oor probeert het opnieuw

func _process(delta: float) -> void:
	if _uit or _film == null: return
	delta = minf(delta, 0.1)                # app even weg: hier staat de tijd dan ook stil
	_s += delta
	_pop = maxf(0.0, _pop - delta * 6.0)
	_ballon.modulate.a = 1.0
	_ballon.scale = Vector2.ONE * (1.0 + 0.03 * sin(_pop * PI))
	leg(size if size.x > 0.0 else get_parent_control().size, get_parent().veilig())
	if _af >= 0.0:
		_af += delta
		if (_af > NA_KLAAR or Hoofd.rust) and not _wind.loopt and not _zinnen.any(func(z: LeesZin) -> bool: return z.wordt_gespeld()): _einde(true)
		return
	_wenk -= delta
	if _wenk < 0.0:                          # af en toe glinstert er iets waar je op kunt tikken, of springt er een schaap
		_wenk = randf_range(2.2, 3.6)
		if randf() < 0.3: _film.dal.hup("schaap%d" % randi_range(1, 3))
		else: _film.glinster()
	if Oor.nu == "laadt" or Oor.nu == "uit":
		_film.tas.wakker = Oor.voortgang * 0.9
		_meter.vol = minf(KLAVERS - 0.35, Oor.voortgang * KLAVERS)
	if _s > LANG and _nu == "wacht": _zeg(_traag())

func _einde(geduld: bool) -> void:
	if _uit: return
	_uit = true
	klaar.emit(geduld)

func weg() -> void:
	_uit = true
	_wind.stop()
	_ballon.hide()
	_weg.hide()
	_film.zak(0.0)

# ------------------------------------------------------------------ tikken

func vlakken() -> Dictionary:
	var d: Node2D = _film.dal
	var k: Vector2 = _film.tas.kop()
	var r := Rect2(k + Vector2(-22, -2), Vector2(44, _film.tas.position.y - k.y - 8.0))
	return {"komma": Rect2(r.position * d.schaal + d.position, r.size * d.schaal)}

func tik(p: Vector2) -> String:
	if not vlakken()["komma"].has_point(p): return ""
	_pop = 1.0
	_piep("blij", 4)
	if _film.tas.wakker < 0.35: _film.tas.duik()
	return "komma"

## Acht klavertjes die vol worden, van links naar rechts; dat waar het gebeurt wiebelt.
class _Meter extends Control:
	const PLATEN := "res://schermen/intro/beeld/film"
	const STAP := 16.0
	var vol := 0.0:
		set(w):
			if int(w) > int(vol): _nieuw = 0.35
			vol = w
	var _nieuw := 0.0
	var _t := 0.0
	func _init() -> void:
		custom_minimum_size = Vector2(STAP * KLAVERS * PixelVak.PX, 17.0 * PixelVak.PX)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _process(delta: float) -> void:
		_t += delta
		_nieuw = maxf(0.0, _nieuw - delta)
		queue_redraw()
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * PixelVak.PX)
		for i in KLAVERS:
			var q := Platen._plaat(PLATEN, "klaver#%d" % int(i + 1 <= vol))
			var hup := roundf(sin(_nieuw / 0.35 * PI) * 4.0) if i == int(vol) - 1 else roundf(maxf(0.0, sin(_t * 5.0)) * 1.0) if i == int(vol) else 0.0
			if q != null: draw_texture(q.tex, Vector2(STAP * i + 8.0, 17.0 - hup) + q.schuif)
			var d := roundf((vol - i) * 14.0)                                 # het klavertje dat nu vol loopt: een stukje ervan is al groen
			var g := Platen._plaat(PLATEN, "klaver#1") if d >= 1.0 and i + 1 > vol else null
			if g != null: draw_texture_rect_region(g.tex, Rect2(Vector2(STAP * i + 8.0, 17.0 - hup) + g.schuif, Vector2(minf(d, g.maat().x), g.maat().y)), Rect2(Vector2.ZERO, Vector2(minf(d, g.maat().x), g.maat().y)))
