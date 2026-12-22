# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Het oor: het kind leest voor, en hier komt binnen welke woorden gehoord zijn. Het luisteren zelf gebeurt in de pagina
## (window.Oor, zie "De aansluiting van het oor" in de afspraken); het geluid en de verstane tekst komen hier nooit.
##
##   if Oor.kan(): nr = Oor.luister(["Ik wil koek.", "Ik ga naar huis."])      # vanuit een tik
##   Oor.tussenstand.connect(func(s): kleur(s.zinnen[0].raak))                # raak: Array[bool], per woord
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
##   geen      er is geen oor (`reden`: "microfoon" (mag niet of is er niet), "pagina", "gestopt" of de foutmelding). Alles gaat
##             dan met tikken; laad() probeert het opnieuw, en dat is snel als het model al op het toestel staat
## Van opent/vraagt/luistert terug naar klaar ZONDER uitslag: afgebroken (app weg). Dat telt niet als een poging.

signal tussenstand(stand: Dictionary)
signal uitslag(uitslag: Dictionary)
signal toestand(naam: String)

## Tekenen en luisteren delen de processor: met minder beelden per seconde houdt het oor het bij.
const LUISTER_FPS := 30
## Zo lang na de laatste beurt blijft de microfoon nog open.
const MICROFOON_LOS_NA := 30.0

var nu := "uit"
var voortgang := 0.0
var draden := 0
var reden := ""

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

## Staat de microfoon nog open van de vorige beurt? Dan kan een volgende beurt zonder tik beginnen.
func microfoon_open() -> bool:
	return _los_over > 0.0 or nu == "luistert"

func bezig() -> bool:
	return nu in ["opent", "vraagt", "luistert"]

## Luister naar een van 1 tot 3 zinnen. opties: stilteS, maxS. Geeft het nummer van de beurt, 0 als er geen oor is.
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
			_zet("geen")
		"microfoon":
			if bezig() and int(b.get("nr", -1)) == _nr: _zet("luistert" if b.get("stand") == "open" else "vraagt")
		"tussen":
			if bezig() and int(b.get("nr", -1)) == _nr: tussenstand.emit(_net(b))
		"uitslag":
			if not bezig() or int(b.get("nr", -1)) != _nr: return
			var u := _net(b)
			print("[proef] uitslag keuze=%d reden=%s raak=%s" % [u["keuze"], u["reden"], u["zinnen"].map(func(z): return "%d/%d" % [z["aantal"], z["totaal"]])])
			# eerst de uitslag, dan pas "klaar": wie luistert weet zo het verschil met afgebroken
			uitslag.emit(u)
			if u["nr"] == _nr and bezig(): _beurt_voorbij()
		"afgebroken":
			if bezig(): _beurt_voorbij()
			_los_over = 0.0                      # de pagina heeft de microfoon al losgelaten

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
		zinnen.append({"raak": raak, "aantal": raak.count(true), "totaal": raak.size()})
	return {"nr": int(b.get("nr", 0)), "zinnen": zinnen, "praat": bool(b.get("praat", false)), "sterkte": float(b.get("sterkte", 0.0)),
		"keuze": int(b.get("keuze", -1)), "zeker": float(b.get("zeker", 0.0)), "reden": str(b.get("reden", ""))}
