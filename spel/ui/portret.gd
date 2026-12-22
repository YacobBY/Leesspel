# SPDX-License-Identifier: GPL-3.0-or-later
class_name PratendPortret
extends Control
## Een groot portret: de mond beweegt zolang `praat` waar is, het knippert, het ademt, en `hop()` laat het opspringen.
##   p.zet("dons", "blij")     # `wie` is een figuur uit `figuren`, of een naam uit portretten.json ("vos", "kangoeroe@bakker")
## Bestaat er geen plaat van, dan blijft het leeg en gaat het gesprek gewoon door.
## Is het `portret` van een figuur een ding ("haven/laars"), dan praat er iemand vanuit dat ding: het staat er zelf, en het hipt zolang er gepraat wordt.

const MONDEN := [1, 2, 1, 0, 2, 1, 0]
const MOND_S := 0.11
const BREED := 88
const HOOG := 97
const GEZICHT := 80             ## tot en met deze rij moet het portret vrij blijven; wat eronder zit mag achter de ballon

## Wie is wie, door het verhaal gezet: id -> {"naam", "portret", "dier", ...} (het blok "figuren" van een aflevering).
static var figuren := {}

var wie := ""
var gevoel := "neutraal"
var praat := false:
	set(w):
		if w and not praat: _mond = 0.0
		praat = w
## Het kind leest voor: het dier komt een stukje omhoog en houdt zijn ogen open.
var luistert := false
var _rek := 0.0                  ## kunstpixels omhoog, door luisteren
var _plaat := TextureRect.new()
var _tijd := 0.0
var _mond := 0.0
var _knipper := 2.0
var _op := 0.0                   ## kunstpixels omhoog, door hop()
var _pixel := 2.0                ## eenheden per kunstpixel

static func naam_van(id: String) -> String:
	return Dal.vul(str(figuren.get(id, {}).get("naam", "")))

## Naam in de atlas, of "" als er niets van is.
static func plaat_van(id: String) -> String:
	var f: Dictionary = figuren.get(id, {})
	if ding(id) != null: return str(f["portret"])
	for n: String in [str(f.get("portret", "")), id, str(f.get("dier", "")), id.get_slice("@", 0)]:
		if n != "" and Platen.heeft("portretten", n + "/neutraal/0"): return n
	return ""

## Het ding waar deze figuur in zit, of null: hij heeft een kop.
static func ding(id: String) -> Platen.Plaat:
	var naam := str(figuren.get(id, {}).get("portret", ""))
	if not naam.contains("/"): return null
	var plek := naam.get_slice("/", 0)
	for d: Dictionary in Platen.plek(plek).get("dingen", []): if d["id"] == naam.get_slice("/", 1): return Platen.ding(plek, str(d.get("plaat", d["beeld"][0])))
	return null

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaat.stretch_mode = TextureRect.STRETCH_SCALE
	_plaat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plaat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_plaat)

func zet(wie_: String, gevoel_ := "neutraal") -> void:
	wie = wie_
	gevoel = gevoel_
	_teken()

func heeft() -> bool:
	return plaat_van(wie) != ""

## Zo groot wordt een kunstpixel van het portret.
func maat(pixel: float) -> void:
	_pixel = pixel
	size = Vector2(BREED, HOOG) * pixel
	_teken()

func hop(hoog := 6.0) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(self, "_op", hoog, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "_op", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _process(delta: float) -> void:
	_tijd += delta
	_mond += delta
	_knipper -= delta
	if _knipper < -0.12 or luistert and _knipper < 0.0: _knipper = randf_range(2.8, 4.8)
	_rek = move_toward(_rek, 4.0 if luistert else 0.0, delta * 30.0)
	_teken()

func _teken() -> void:
	var n := plaat_van(wie)
	_plaat.visible = n != ""
	if n == "": return
	if n.contains("/"):
		_teken_ding(ding(wie))
		return
	var stand: Variant = 0
	if praat: stand = MONDEN[int(_mond / MOND_S) % MONDEN.size()]
	elif _knipper < 0.0: stand = "dicht"
	var g := gevoel if Platen.heeft("portretten", "%s/%s/0" % [n, gevoel]) else "neutraal"
	if not Platen.heeft("portretten", "%s/%s/%s" % [n, g, stand]): stand = 0
	var q: Platen.Plaat = Kleren.portret(g, stand) if n == "muis@komma" else null      # Komma heeft aan wat er in de kast voor hem gekozen is
	if q == null: q = Platen.plaat("portretten", "%s/%s/%s" % [n, g, stand])
	_plaat.texture = q.tex
	_plaat.size = q.maat() * _pixel
	var adem := 1.0 if (stand is int and stand > 0) or (not praat and fmod(_tijd, 2.4) > 1.5) else 0.0
	_plaat.position = Vector2(0, -roundf(_op + adem + _rek) * _pixel)

## Een ding heeft geen mond: het hipt en schudt een beetje. Het staat met zijn voet op de rand van de ballon, zo groot als het erop past.
func _teken_ding(q: Platen.Plaat) -> void:
	var m := q.maat()
	var s := maxf(1.0, floorf(minf(BREED / m.x, (GEZICHT - 8.0) / m.y)))
	var hop := floorf(absf(sin(_mond * 9.0)) * 3.0) if praat else 0.0
	_plaat.texture = q.tex
	_plaat.size = m * s * _pixel
	_plaat.position = Vector2(roundf((BREED - m.x * s) * 0.5) + (roundf(sin(_mond * 23.0)) if praat else 0.0), GEZICHT - m.y * s - roundf(_op + hop + _rek)) * _pixel
