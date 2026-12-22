# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## De brug tussen het spel (Godot) en de pagina eromheen (web/brug.js). Alleen Oor, Hoofd en Geluid praten ermee.
##
## Een kanaal per richting, en daarover gaat altijd een JSON-tekst:
##   Godot -> pagina   stuur("luister", {...})
##   pagina -> Godot   signaal bericht(soort, gegevens)
##
## Waarom zo smal (gemeten, zie tmp/plan/verkenning-techniek.md deel 4):
##  - een Array of Dictionary komt aan de JS-kant aan als `undefined`; JSON niet. Elk getal uit JSON is een float: int() eromheen.
##  - een callback die je niet in een veld bewaart is meteen dood, zonder melding.
##  - de callback loopt midden in het JavaScript van de pagina. Dus alleen in een rij zetten en in _process verwerken.
## Buiten de browser (tests, bureaublad) doet de brug niets; een test voert `ontvang()` zelf.

signal bericht(soort: String, gegevens: Dictionary)

## Hoofd vult dit in: func() -> Dictionary, wat er nu te zien en te tikken is (voor gereedschap/spel/speel.js).
var stand_van: Callable = Callable()
## De laatste vijftig berichten naar de pagina (voor tests).
var verstuurd: Array[Dictionary] = []

var _js: JavaScriptObject = null
var _cb_bericht: JavaScriptObject = null
var _cb_stand: JavaScriptObject = null
var _rij: Array[String] = []

func aan() -> bool:
	return _js != null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.has_feature("web"): return
	_js = JavaScriptBridge.get_interface("LeesBrug")
	if _js == null:
		push_warning("Brug: window.LeesBrug bestaat niet; het spel gaat verder zonder oor")
		return
	_cb_bericht = JavaScriptBridge.create_callback(_van_js)
	_cb_stand = JavaScriptBridge.create_callback(_geef_stand)
	_js.verbind(_cb_bericht, _cb_stand)

func stuur(soort: String, gegevens: Dictionary = {}) -> void:
	var b := gegevens.duplicate()
	b["soort"] = soort
	verstuurd.append(b)
	if verstuurd.size() > 50: verstuurd.pop_front()
	if _js != null: _js.stuur(JSON.stringify(b))

## Een waarde uit het adres van de pagina (?naam=waarde), of "".
func uit_adres(naam: String) -> String:
	if _js == null: return ""
	var w = JavaScriptBridge.eval("new URLSearchParams(location.search).get(%s) || ''" % JSON.stringify(naam), true)
	return w if w is String else ""

## Zoveel eenheden is het spel breed: 360 op een telefoon, meer op een tablet (leesSchil.leg in web/shell.html). 0 = er is geen pagina.
func breed() -> int:
	if _js == null: return 0
	var w = JavaScriptBridge.eval("window.leesSchil && window.leesSchil.eenheden || 0", true)
	return int(w) if w is float or w is int else 0

func _van_js(args: Array) -> void:
	if args.size() > 0 and args[0] is String: _rij.append(args[0])

func _process(_delta: float) -> void:
	while not _rij.is_empty(): ontvang(_rij.pop_front())

## Een bericht uit de pagina. Onleesbaar of zonder soort: weg ermee, geen fout.
func ontvang(tekst: String) -> void:
	var json := JSON.new()               # niet parse_string: die meldt een ERROR
	if json.parse(tekst) != OK or not json.data is Dictionary or not json.data.has("soort"):
		push_warning("Brug: onleesbaar bericht")
		return
	var b: Dictionary = json.data
	bericht.emit(str(b["soort"]), b)

## JavaScript krijgt van een callback altijd null terug (4.7.2). Daarom leggen we het antwoord in de pagina neer.
func _geef_stand(_args: Array) -> void:
	_js.zetStand(JSON.stringify(stand_van.call() if stand_van.is_valid() else {}))
