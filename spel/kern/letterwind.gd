# SPDX-License-Identifier: GPL-3.0-or-later
class_name Letterwind
extends Node
## Letters in de wind: het spelletje van de pagina (web/letterwind.js) voor wie moet wachten tot het oor of een verhaal binnen is. Losse letters waaien over de plaat, en het
## kind vangt ze op volgorde tot het woord er staat. Het ligt boven op het canvas; wat er niet onder ligt is gewoon te tikken.
##   var w := Letterwind.new() ; add_child(w)       het begint vanzelf na WACHT tellen, als het wachten dan nog niet bijna om is (`ver`)
##   w.woord.connect(func(hoeveel: int) -> void: ...)      er is een woord af
##   await w.rond()                                 het wachten is om: het woord waar het kind aan bezig is mag af. Speelt er niemand, dan is dit meteen klaar
## Gaat de node weg, dan is het spelletje ook weg.

signal begint()
signal woord(hoeveel: int)
signal _is_af()

const WACHT := 1.2                 ## s
const ONDER := 0.62                ## tot dit deel van de plaat waaien de letters: daaronder staat wie er praat

var ver := func() -> float: return 0.0      ## hoe ver het wachten al is, 0 tot 1
var onder := Callable()            ## tot hoe laag de letters waaien, in eenheden (func() -> float); leeg = tot ONDER van de plaat
var loopt := false
var _s := 0.0
var _bezig := false

func _ready() -> void:
	Brug.bericht.connect(_op_bericht)
	Hoofd.nu.gedraaid.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)

func _exit_tree() -> void:
	stop()
	Brug.bericht.disconnect(_op_bericht)
	if Hoofd.nu == null: return
	if Hoofd.nu.gedraaid.is_connected(_leg): Hoofd.nu.gedraaid.disconnect(_leg)
	if Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.disconnect(_leg)

func _process(delta: float) -> void:
	if loopt or Hoofd.rust: return
	_s += delta
	if _s < WACHT: return
	set_process(false)
	if float(ver.call()) < 0.85: begin()

func begin() -> void:
	if loopt: return
	loopt = true
	Brug.stuur("letters", {"aan": true, "vlak": _vlak()})
	begint.emit()

## De plaat, in css-pixels vanaf de hoek van het canvas: [x, bovenkant van het bord, breedte, tot waar de letters waaien, breedte van het bord].
func _vlak() -> Array:
	var p := Hoofd.links if Hoofd.boek else Rect2(Vector2.ZERO, Hoofd.nu.size)
	var breed := p.size.x - 24.0 - (0.0 if Hoofd.boek else 60.0)      # rechtop staat rechtsboven de knop om weg te gaan
	var laagst: float = onder.call() if onder.is_valid() and not Hoofd.boek else p.size.y * ONDER
	return [p.position.x, Hoofd.randen[1] + 8.0, p.size.x, laagst, breed].map(func(e: float) -> float: return snappedf(e / maxf(0.01, Hoofd.css), 0.1))

func _leg() -> void:
	if loopt: Brug.stuur("letters", {"vlak": _vlak()})

## Vangt het kind nu letters?
func bezig() -> bool: return loopt and _bezig

func rond() -> void:
	set_process(false)
	if not loopt: return
	if not _bezig:
		stop()
		return
	Brug.stuur("letters", {"rond": true})
	await _is_af

func stop() -> void:
	set_process(false)
	if not loopt: return
	loopt = false
	_bezig = false
	Brug.stuur("letters", {"aan": false})
	_is_af.emit()

func _op_bericht(soort: String, b: Dictionary) -> void:
	if soort != "letters" or not loopt: return
	if b.has("bezig"): _bezig = bool(b["bezig"])
	if b.has("woord"): woord.emit(int(b.get("hoeveel", 1)))
	if b.get("af", false): stop()
