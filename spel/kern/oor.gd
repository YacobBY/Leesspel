# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het oor: het kind leest voor, en hier komt binnen welke woorden gehoord zijn. Het luisteren zelf gebeurt in de pagina
## (window.Oor, zie "De aansluiting van het oor" in de afspraken); het geluid en de verstane tekst komen hier nooit.
##
##   if Oor.kan(): nr = Oor.luister(["Ik wil koek.", "Ik ga naar huis."])      # vanuit een tik
##   Oor.tussenstand.connect(func(s): kleur(s.zinnen[0].raak))                # raak: Array[bool], per woord
##       `anders` (per woord) = daar klonk een ander lidwoord dan er staat; `doorgelezen` = na het laatst gehoorde woord klonk nog genoeg voor de rest
##   Oor.uitslag.connect(func(u): ...)                                       # met keuze: int (-1 = niet duidelijk)
##   Oor.klaar()   het kind tikt op Klaar      Oor.stop()   breek af, er komt geen uitslag
##
## Toestanden (`nu`, signaal `toestand`):
##   uit       nog niet geladen
##   laadt     het model komt binnen; `voortgang` loopt van 0 tot 1. Het spel gaat gewoon door
##   klaar     er kan geluisterd worden
##   opent     luister() is gevraagd, de microfoon gaat open
##   vraagt    de browser vraagt nu of het spel de microfoon mag gebruiken
##   luistert  het oor hoort mee
##   geen      er is geen oor (`reden`: "microfoon" (hij mag niet), "pagina", "gestopt" of de foutmelding). Alles gaat
##             dan met tikken; laad() probeert het opnieuw, en dat is snel als het model al op het toestel staat
## Van opent/vraagt/luistert terug naar klaar ZONDER uitslag: afgebroken (app weg). Dat telt niet als een poging. Ging de microfoon niet open (bezet, of de
## browser wil eerst een tik), dan komt daarvoor `mic_mis`; het model staat er nog, dus een volgende beurt probeert het gewoon weer.

signal tussenstand(stand: Dictionary)
signal uitslag(uitslag: Dictionary)
signal toestand(naam: String)
## Het antwoord op vraag_microfoon(): "vraagt" (de browser laat een vraag zien), en dan "mag" of "nee".
signal microfoon(stand: String)
## De microfoon ging in een beurt niet open. `geweigerd`: de browser wil het niet zonder tik; anders is hij bezet, of is er geen.
signal mic_mis(geweigerd: bool)

## Tekenen en luisteren delen de processor: met minder beelden per seconde houdt het oor het bij.
const LUISTER_FPS := 30
## Zo lang na de laatste beurt blijft de microfoon nog open.
const MICROFOON_LOS_NA := 30.0

var nu := "uit"
var voortgang := 0.0
var draden := 0
var reden := ""
## Waarom de microfoon de laatste keer niet mocht ("geweigerd", "geen microfoon", "bezet", "kan niet"); "" = hij mag, of er is niets gevraagd.
var mic_nee := ""
## Begon de beurt met een tik op "Lees voor"? Zegt de browser dan nog nee, dan mag het echt niet.
var met_tik := false
## Is er een pagina om het aan te vragen? Een proef zet hier zijn eigen antwoord neer.
var met_pagina := func() -> bool: return Brug.aan()

var _nr := 0
var _los_over := 0.0

func _ready() -> void:
	Brug.bericht.connect(_op_bericht)

## Begin met laden; mag vaker, doet het werk een keer.
func laad() -> void:
	if nu in ["laadt", "klaar"] or bezig(): return
	if not Brug.aan():
		reden = "pagina"
		_zet("geen")
		return
	reden = ""
	_zet("laadt")
	Brug.stuur("laad")

## Is er een oor om naar te vragen? Anders: laten tikken.
func kan() -> bool:
	return nu == "klaar" or bezig()

func bezig() -> bool:
	return nu in ["opent", "vraagt", "luistert"]

## Valt er iets te kiezen tussen voorlezen en tikken? Zonder pagina, of met ?oor=geen, niet.
func te_kiezen() -> bool:
	return met_pagina.call() and Brug.uit_adres("oor") != "geen"

## Moet het spel eerst om de microfoon vragen? Niet als hij hier al eens mocht, en niet bij het nep-oor (behalve met ?mic=).
func moet_vragen() -> bool:
	if not met_pagina.call() or bool(Staat.instelling("mic_gevraagd", false)): return false
	return Brug.uit_adres("oor") != "nep" or Brug.uit_adres("mic") != ""

## Vraag de browser alleen om toestemming, vanuit een tik; de microfoon gaat daarna meteen weer dicht. Het antwoord komt in `microfoon`.
func vraag_microfoon() -> void:
	if met_pagina.call(): Brug.stuur("mic")
	else: microfoon.emit("nee")

## Luister naar een van 1 tot 3 zinnen. opties: stilteS, maxS, vanaf (per zin: zoveel woorden zijn al gelezen). Geeft het nummer van de beurt, 0 als er geen oor is.
func luister(zinnen: PackedStringArray, opties := {}) -> int:
	if not kan(): return 0
	if bezig(): Brug.stuur("stop")
	_nr += 1
	Geluid.zwijg()
	Geluid.demp(true)
	Engine.max_fps = LUISTER_FPS
	var b := {"nr": _nr, "zinnen": Array(zinnen)}
	b.merge(opties)
	_zet("opent")
	Brug.stuur("luister", b)
	return _nr

func klaar() -> void:
	if bezig(): Brug.stuur("klaar")

func stop() -> void:
	if not bezig(): return
	Brug.stuur("stop")
	_beurt_voorbij()

func _process(delta: float) -> void:
	if _los_over > 0.0:
		_los_over -= delta
		if _los_over <= 0.0 and not bezig(): Brug.stuur("sluit")

func _op_bericht(soort: String, b: Dictionary) -> void:
	match soort:
		"voortgang":
			voortgang = clampf(float(b.get("binnen", 0)) / maxf(1.0, float(b.get("totaal", 1))), 0.0, 1.0)
			if nu == "laadt": toestand.emit(nu)
		"geladen":
			draden = int(b.get("draden", 0))
			voortgang = 1.0
			print("[proef] oor geladen draden=%d ms=%d" % [draden, Time.get_ticks_msec()])
			_zet("klaar")
		"oorfout":
			if b.has("nr") and int(b["nr"]) != _nr: return
			reden = str(b.get("fout", "?"))
			print("[proef] oor doet niet mee: ", reden)
			_los_over = 0.0
			Engine.max_fps = 0
			Geluid.demp(false)
			if reden != "microfoon" or _mag_niet(str(b.get("waarom", ""))): _zet("geen")
		"mic": _antwoord(str(b.get("stand", "nee")), str(b.get("waarom", "kan niet")))
		"microfoon":
			if not bezig() or int(b.get("nr", -1)) != _nr: return
			if b.get("stand") == "open": _mag()
			_zet("luistert" if b.get("stand") == "open" else "vraagt")
		"tussen":
			if bezig() and int(b.get("nr", -1)) == _nr: tussenstand.emit(_net(b))
		"uitslag":
			if not bezig() or int(b.get("nr", -1)) != _nr: return
			var u := _net(b)
			# eerst de uitslag, dan pas "klaar": wie luistert weet zo het verschil met afgebroken
			uitslag.emit(u)
			print("[proef] uitslag keuze=%d reden=%s raak=%s" % [u["keuze"], u["reden"], u["zinnen"].map(func(z): return "%d/%d" % [z["aantal"], z["totaal"]])])
			if u["nr"] == _nr and bezig(): _beurt_voorbij()
		"afgebroken":
			if bezig(): _beurt_voorbij()
			_los_over = 0.0                      # de pagina heeft de microfoon al losgelaten

func _antwoord(stand: String, waarom: String) -> void:
	if stand == "mag":
		_mag()
		if nu == "geen" and reden == "microfoon":            # hij mocht eerst niet, en nu wel: het model staat er al
			reden = ""
			_zet("uit")
			laad()
	elif stand == "nee": mic_nee = waarom
	microfoon.emit(stand)

func _mag() -> void:
	mic_nee = ""
	if not bool(Staat.instelling("mic_gevraagd", false)): Staat.stel_in("mic_gevraagd", true)

## Zei iemand "nee" toen het spel het voor het eerst vroeg, dan gaat het verder met tikken en vraagt het dat niet elke dag opnieuw. Mocht het al
## eens, dan wil de browser misschien alleen eerst een tik; pas als hij ook na een tik nee zegt is het voor nu voorbij. Een microfoon die bezet is zegt niets
## over de volgende zin. true = er is nu geen oor.
func _mag_niet(waarom: String) -> bool:
	mic_nee = "geweigerd" if waarom.begins_with("NotAllowed") or waarom.begins_with("Security") else "kan niet"
	var ooit := bool(Staat.instelling("mic_gevraagd", false))
	if mic_nee == "geweigerd" and not ooit: Staat.stel_in("liever_tikken", true)
	if mic_nee == "geweigerd" and (met_tik or not ooit): return true
	reden = ""
	nu = "klaar"
	mic_mis.emit(mic_nee == "geweigerd")
	toestand.emit(nu)
	return false

func _beurt_voorbij() -> void:
	Engine.max_fps = 0
	Geluid.demp(false)
	_los_over = MICROFOON_LOS_NA
	_zet("klaar")

func _zet(naam: String) -> void:
	nu = naam
	toestand.emit(naam)

## Getallen uit JSON zijn floats; maak er weer gewone dingen van.
func _net(b: Dictionary) -> Dictionary:
	var zinnen: Array[Dictionary] = []
	for z: Dictionary in b.get("zinnen", []):
		var raak: Array[bool] = []
		for r in z.get("raak", []): raak.append(bool(r))
		var anders: Array[bool] = []
		for r in z.get("anders", []): anders.append(bool(r))
		anders.resize(raak.size())
		zinnen.append({"raak": raak, "anders": anders, "doorgelezen": bool(z.get("doorgelezen", true)), "aantal": raak.count(true), "totaal": raak.size()})
	return {"nr": int(b.get("nr", 0)), "zinnen": zinnen, "praat": bool(b.get("praat", false)), "sterkte": float(b.get("sterkte", 0.0)),
		"keuze": int(b.get("keuze", -1)), "zeker": float(b.get("zeker", 0.0)), "reden": str(b.get("reden", ""))}
