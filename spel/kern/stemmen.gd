# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stemmen
extends RefCounted
## De gewone stem: opnames van wat de dieren zeggen, voor wie die kiest in "Voor grote mensen". Dierentaal is hoe het spel is; dit is een keuze van het toestel
## (instelling "gewone_stem", Geluid.gewone_stem()). Staat hij uit, dan gebeurt hier niets.
##   Stemmen.haal()               zet hem aan het werk: na de start, als een verhaal begint, op elke plek, en als iemand de schakelaar omzet
##   await Stemmen.hallo()        laat horen hoe het klinkt; false = de opname is er niet
##   Stemmen.ruim_op()            de schakelaar ging uit: de opnames gaan van het toestel
## De opnames zitten in pakketten per plek (gereedschap/spel/toets_pakketten.mjs). Ze komen een voor een: het begin van het verhaal, waar het kind is, wat bij geen plek
## hoort, en dan de rest. Daarna is alles er ook zonder internet. Wat er nog niet is zegt Geluid.stem() in dierentaal.

const SOORT := "stem-"
const HALLO := "res://verhaal/aflevering1/stemmen/a1_begin_a_2.ogg"

static var _loopt := false
static var _mis := {}            ## lukte net niet; op de volgende plek nog eens

static func haal() -> void:
	_mis.clear()
	if _loopt or not OS.has_feature("web") or not Geluid.gewone_stem(): return
	_loopt = true
	Pakket.vraag_kas()
	while Pakket.alle.is_empty(): await (Engine.get_main_loop() as SceneTree).process_frame
	while Geluid.gewone_stem():
		var n := volgende(Pakket.alle, str(Staat.verhaal.get("aflevering", "")), Staat.plek, func(x: String) -> bool: return Pakket.open(x) or _mis.has(x))
		if n == "": break
		if not await Pakket.zorg([n]): _mis[n] = true
	_loopt = false
	if not Geluid.gewone_stem(): ruim_op()                   # hij ging uit terwijl er nog iets binnenkwam

## Welk pakket nu aan de beurt is; "" = niets meer. `gehad`: func(naam) -> bool.
static func volgende(alle: Array, aflevering: String, plek: String, gehad: Callable) -> String:
	var van := SOORT + aflevering + "-"
	for n: String in [van + "begin", van + plek, van + "onderweg"] + alle.filter(func(x: String) -> bool: return x.begins_with(van)):
		if alle.has(n) and not gehad.call(n): return n
	return ""

static func hallo() -> bool:
	return await Pakket.zorg([SOORT + "hallo"]) and Geluid.gewone_stem() and Geluid.opname("hallo", HALLO)

static func ruim_op() -> void:
	Pakket.ruim_op(SOORT)
