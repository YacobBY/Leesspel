# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het oor: het kind leest voor, en hier komt binnen welke woorden gehoord zijn. Het luisteren zelf gebeurt in de pagina
## (window.Oor, zie "De aansluiting van het oor" in de afspraken); het geluid en de verstane tekst komen hier nooit.
##
##   if Oor.kan(): nr = Oor.luister(["Ik wil koek.", "Ik ga naar huis."])      # vanuit een tik
##   Oor.tussenstand.connect(func(s): kleur(s.zinnen[0].raak))                # raak: Array[bool], per woord
##       `anders` (per woord) = daar klonk een ander lidwoord dan er staat; `doorgelezen` = na het laatst gehoorde woord klonk nog genoeg voor de rest
##       `komt` (per woord) = gehoord, maar het oor wacht nog even of het blijft staan: het kleurt zo, of het verdwijnt weer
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
##   geen      er is geen oor (`reden`: "microfoon" (hij mag niet, of doet niets), "pagina", "gestopt" of de foutmelding). Het verhaal wacht
##             dan (blad `luister`), of gaat met tikken door als dat mag (`tikken_mag`); laad() of probeer() probeert het opnieuw, en dat is snel
##             als het model al op het toestel staat
## Van opent/vraagt/luistert terug naar klaar ZONDER uitslag: afgebroken (app weg). Dat telt niet als een poging. Ging de microfoon niet open (bezet, of de
## browser wil eerst een tik), dan komt daarvoor `mic_mis`; het model staat er nog, dus een volgende beurt probeert het gewoon weer.

signal tussenstand(stand: Dictionary)
signal uitslag(uitslag: Dictionary)
signal toestand(naam: String)
## Het antwoord op vraag_microfoon(): "vraagt" (de browser laat een vraag zien), en dan "mag" of "nee".
signal microfoon(stand: String)
## De microfoon ging in een beurt niet open. `geweigerd`: de browser wil het niet zonder tik; anders is hij bezet, of is er geen.
signal mic_mis(geweigerd: bool)

## MAG HET KIND EEN ZIN AANTIKKEN IN PLAATS VAN LEZEN? Nee (eigenaar, 23 december 2026): "Ook wil ik de optie om te spelen door te klikken voor nu in alle
## versies volledig uitzetten. Misschien wil ik het later ooit terugbrengen, dus verwijder het niet volledig uit de code." Dit is de enige schakelaar. Staat
## hij uit, dan wacht het verhaal tot het oor het doet, en telt een oude instelling "liever_tikken" niet. Staat hij aan, dan werkt alles weer zoals in uitgave 13.
## Een proef mag hem omzetten; in een debug-export kan het in het adres: ?tikken=1.
var tikken_mag := false

## Tekenen en luisteren delen de processor: met minder beelden per seconde houdt het oor het bij.
const LUISTER_FPS := 30
## Zo lang na de laatste beurt blijft de microfoon nog open.
const MICROFOON_LOS_NA := 30.0

var nu := "uit"
var voortgang := 0.0
var draden := 0
var reden := ""
## Waarom de microfoon de laatste keer niet mocht ("geweigerd", "geen microfoon", "bezet", "kan niet", "stil" = hij is open en er komt niets uit); "" = hij mag,
## of er is niets gevraagd.
var mic_nee := ""
## Mocht de microfoon al, sinds de pagina openging? Dan hoeft niemand het te vragen, ook niet in een ander spel op dit toestel.
var mag := false
## Begon de beurt met een tik op "Ik lees voor"? Zegt de browser dan nog nee, dan mag het echt niet.
var met_tik := false
## Is er een pagina om het aan te vragen? Een proef zet hier zijn eigen antwoord neer.
var met_pagina := func() -> bool: return Brug.aan()

var _nr := 0
var _los_over := 0.0

func _ready() -> void:
	Brug.bericht.connect(_op_bericht)
	tikken_mag = OS.is_debug_build() and Brug.uit_adres("tikken") == "1"

## Begin met laden; mag vaker, doet het werk een keer.
func laad() -> void:
	if nu in ["laadt", "klaar"] or bezig(): return
	if not met_pagina.call():
		reden = "pagina"
		_zet("geen")
		return
	reden = ""
	_zet("laadt")
	Brug.stuur("laad")

## Is er een oor om naar te vragen?
func kan() -> bool:
	return nu == "klaar" or bezig()

## Het nummer van de laatste beurt.
func beurt_nr() -> int: return _nr

func bezig() -> bool:
	return nu in ["opent", "vraagt", "luistert"]

## Zette een groot mens "Liever tikken dan voorlezen" aan (schermen/ouder)? Verder is het spel altijd voorlezen.
func liever_tikken() -> bool:
	return tikken_mag and bool(Staat.instelling("liever_tikken", false))

## Kan het hier in principe? Zonder pagina, of met ?oor=geen, niet. Mag er getikt worden, dan is dat daar gewoon hoe het gaat, en zegt niemand er iets van.
func te_kiezen() -> bool:
	return met_pagina.call() and Brug.uit_adres("oor") != "geen"

## Het kind zou voorlezen, maar er is geen oor: het maatje zegt dat, en er staat een knop om het nog eens te proberen.
func hoort_niet() -> bool:
	return nu == "geen" and (te_kiezen() or not tikken_mag) and not liever_tikken()

## Moet het spel eerst om de microfoon vragen? Niet als hij hier al eens mocht, en niet bij het nep-oor (behalve met ?mic=).
func moet_vragen() -> bool:
	if not te_kiezen() or liever_tikken() or _ooit(): return false
	return Brug.uit_adres("oor") != "nep" or Brug.uit_adres("mic") != ""

## Lukte het luisteren niet, dan nog een keer van voren af aan. `tik` = vanuit een tik: dan vraagt de browser ook opnieuw om de microfoon.
func probeer(tik := false) -> void:
	var stil := mic_nee == "stil"
	if nu == "geen" and te_kiezen():
		reden = ""
		mic_nee = ""
		nu = "uit"
		laad()
	if tik: vraag_microfoon({"stil": stil})

## Doet het oor of de microfoon het intussen wel? Zonder tik, en zonder dat de browser er een vraag over laat zien. Lukt het, dan komt `microfoon("mag")`, of
## wordt het oor "klaar"; anders gebeurt er niets.
func probeer_zacht() -> void:
	if not te_kiezen(): return
	if nu == "geen" and reden != "microfoon": probeer()
	if mic_nee != "": Brug.stuur("mic", {"zacht": true, "stil": mic_nee == "stil"})

## De microfoon doet het niet, tot probeer() of tot hij alsnog mag.
func geef_op(waarom := "kan niet") -> void:
	if bezig():
		Brug.stuur("stop")
		_rustig()
	reden = "microfoon"
	mic_nee = waarom
	_zet("geen")

## Vraag de browser alleen om toestemming, vanuit een tik; de microfoon gaat daarna meteen weer dicht. Het antwoord komt in `microfoon`.
func vraag_microfoon(opties := {}) -> void:
	if met_pagina.call(): Brug.stuur("mic", opties)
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
			if nu != "laadt": return                 # de microfoon mocht intussen niet: het model staat er, en probeer() is straks snel klaar
			draden = int(b.get("draden", 0))
			voortgang = 1.0
			print("[proef] oor geladen draden=%d ms=%d" % [draden, Time.get_ticks_msec()])
			_zet("klaar")
		"oorfout":
			if b.has("nr") and int(b["nr"]) != _nr: return
			reden = str(b.get("fout", "?"))
			print("[proef] oor doet niet mee: ", reden)
			_rustig()
			if reden != "microfoon" or _mag_niet(str(b.get("waarom", "")), bool(b.get("vast", false))): _zet("geen")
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

## Ook zonder dat wij iets vroegen: zet een groot mens de microfoon aan bij het slotje van de browser, dan komt er "mag".
func _antwoord(stand: String, waarom: String) -> void:
	if stand == "mag":
		_mag()
		if reden == "microfoon": probeer()                   # hij mocht eerst niet, en nu wel: het model staat er al
	elif stand == "nee": geef_op(waarom)
	microfoon.emit(stand)

func _ooit() -> bool:
	return mag or bool(Staat.instelling("mic_gevraagd", false))

func _mag() -> void:
	mag = true
	mic_nee = ""
	if not bool(Staat.instelling("mic_gevraagd", false)): Staat.stel_in("mic_gevraagd", true)

## Zei iemand "nee" toen het spel het voor het eerst vroeg, dan is er geen oor tot het wel mag. Mocht het al eens, dan wil de
## browser misschien alleen eerst een tik; pas als hij ook na een tik nee zegt is het voor nu voorbij. Een microfoon die bezet is zegt niets over de
## volgende zin. true = er is nu geen oor. `vast`: de browser zegt dat hij geweigerd is, dus een tik helpt niet. Is hij "stil" (het toestel dempt hem, bij
## voorbeeld tijdens een telefoongesprek), dan wacht het verhaal tot er weer geluid uit komt.
func _mag_niet(waarom: String, vast := false) -> bool:
	mic_nee = "stil" if waarom == "stil" else "geweigerd" if waarom.begins_with("NotAllowed") or waarom.begins_with("Security") else "kan niet"
	if mic_nee == "stil": return true
	var ooit := _ooit()
	if mic_nee == "geweigerd" and (met_tik or vast or not ooit): return true
	reden = ""
	nu = "klaar"
	mic_mis.emit(mic_nee == "geweigerd")
	toestand.emit(nu)
	return false

func _rustig() -> void:
	Engine.max_fps = 0
	Geluid.demp(false)
	_los_over = 0.0

func _beurt_voorbij() -> void:
	_rustig()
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
		var komt: Array[bool] = []
		for r in z.get("komt", []): komt.append(bool(r))
		komt.resize(raak.size())
		zinnen.append({"raak": raak, "anders": anders, "komt": komt, "doorgelezen": bool(z.get("doorgelezen", true)), "aantal": raak.count(true), "totaal": raak.size()})
	return {"nr": int(b.get("nr", 0)), "zinnen": zinnen, "praat": bool(b.get("praat", false)), "sterkte": float(b.get("sterkte", 0.0)),
		"keuze": int(b.get("keuze", -1)), "zeker": float(b.get("zeker", 0.0)), "reden": str(b.get("reden", ""))}
