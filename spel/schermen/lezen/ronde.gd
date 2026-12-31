# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesRonde
extends VBoxContainer
## De voorleesronde zelf: 1 tot 3 zinnen, het kind leest er een voor, het oor hoort ze alle drie tegelijk. Het blad "gesprek" en het
## blad "lezen" gebruiken dit allebei. Dit stuk is de strook met uitleg, knop en meter; `kaarten` (de zinnen) zet de eigenaar neer.
##
##   var r := LeesRonde.new()
##   r.maak(["Ik wil koek.", "Ik ga naar huis."])        # kiezen
##   r.maak(["Regel een.", "Regel twee."], true)          # samen: een tekst van een paar regels, alles achter elkaar
##   r.begin()      r.af.connect(func(keuze, hoe): ...)   r.gebeurt.connect(func(wat): ...)
##
## Voorlezen gaat vanzelf: zodra de beurt begint gaat het oor open. Is het oor nog niet wakker, dan wacht de ronde (fase "slaapt"). Kan er niet geluisterd
## worden, dan staat de ronde stil (fase "wacht") en legt de eigenaar het wachtblad neer (`gebeurt("hoorniet")`, blad `luister`); opnieuw() gaat verder.
## Een tik op een woord spelt het (help, voorzeg.gd). Dat is nooit lezen, en er gaat nooit iets door verder; een tik ernaast wiebelt het kaartje.
##
## Alleen als Oor.tikken_mag aan staat (nu niet, zie daar): duurt het laden lang of kan er niet geluisterd worden, dan is alles te tikken (fase "tikken", `waarom`);
## komt het oor er toch, dan is het meteen weer voorlezen. Een groot mens kan tikken dan ook aanzetten (instelling "liever_tikken").
##
## Het kind leest de ballon van het dier ook zelf, en vaak hardop. `zet_mee(zin)` geeft het oor die tekst erbij. Wat het daarvan hoort kleurt in de
## ballon en telt nooit als een poging; zie meelezer.gd. Zei het kind iets dat bij de ballon noch bij een kaartje hoort (_zei_iets), dan was dat zijn beurt.
##
## Er gaat nooit iets fout. Eerste keer niet verstaan: `gebeurt("nog_eens")`, het dier vraagt het vriendelijk. Tweede keer: is er een
## zin (of een tekst), dan gaat het verhaal vanzelf door; zijn er meer, dan met de zin die er het meest op leek (_gok). Mag er getikt worden, dan wijst het
## kind aan welke het las, en kleuren de woorden ook als het er met zijn vinger langs gaat.

## keuze = nummer van de zin (0 bij `samen`); hoe = "gelezen", "getikt" of "vanzelf".
signal af(keuze: int, hoe: String)
## Voor wie erom heen staat: "vraagt" (de browser vraagt om de microfoon), "luistert", "nog_eens", "tik_maar", "begint" (het eerste woord is gehoord), "goed".
## "woord" (er kleurde een woord bij), "regel" (een regel van een tekst is aangetikt), "wacht" (het kind zegt al een tijd niets), "klaarmaar" (nog steeds: las het
## misschien al?), "leesmaar" (een tik op een kaartje dat gelezen wil worden), "tikken" (er wordt niet geluisterd), "hoorniet" (... en dat ligt aan de microfoon of het
## oor), "opnieuw" (de knop daarbij), "klonkniet" (het kind tikte op Klaar en er was niets te horen), "slaapt" (het oor laadt nog), "meegelezen" (het kind las de ballon hardop uit).
signal gebeurt(wat: String)
## Elk woord dat gelezen of getikt is, precies een keer: zin en woord vanaf 0. `gehoord` false = het oor miste het; dat komt aan het eind langs.
signal woord(zin: int, nr: int, gehoord: bool)
## Een regel van een tekst is uit (vanaf 0), op volgorde, elke regel een keer.
signal regel(nr: int)

const GLOEI_NA := 5.0            ## zo lang geen nieuw woord: het volgende gloeit
const GLOEI_KIES := 8.0          ## nog geen keuze: het eerste woord van elk kaartje gloeit
const WACHT_NA := 20.0           ## nog niets gezegd: "Neem de tijd."
const KLAAR_NA := 12.0           ## zo lang in een ronde en nog niets gehoord: de knop Klaar komt erbij, en die telt als gelezen als er een stem klonk
const KLAAR_ZEG := 24.0          ## ... en zo lang: het dier wijst op die knop. Wie leest en niet gehoord wordt blijft zo nooit hangen
const DOOF_S := 15.0             ## het oor luistert, en er kwam nog nooit een geluid binnen, ook geen ruis: die microfoon doet het niet
const NIKS := 0.0004             ## ... zo zacht is een echte microfoon nooit de hele tijd
const NIETS_NA := 3.5            ## er is gepraat, maar er was geen woord van ons bij, en nu is het stil: vraag het nog eens
const KLONK := 0.2               ## ... zoveel s geluid moet er dan geweest zijn, per woord van het kortste kaartje; een klap of een kuch telt niet
const KLONK_MINST := 0.7         ## ... en minstens zoveel; meer dan KLONK_MEEST hoeft nooit
const KLONK_MEEST := 1.2
const KLONK_REST := 0.4          ## ... en las het kind de ballon hardop, dan mag het oor het eind ervan gemist hebben: zoveel s erbij per woord
const FLUISTER := 0.6            ## een stem die zo zacht is dat alleen het oor hem hoort telt zoveel mee
const STEM := 0.08               ## zoveel s van een stem: dan las wie op Klaar tikt echt iets
const NAGALM := 0.5              ## ... en van elk stuk geluid telt zoveel niet mee: na een klap telt onze meting nog 0,4 tot 0,5 s een stem. Gemeten
const NAGALM_ZACHT := 0.35       ## ... en zoveel als alleen het oor het hoorde: een zachte tik op het glas is 0,4 s, een zin fluisteren op 2 % een of twee keer 0,5
const VERGEET := 5.0             ## een kuch van zo lang geleden hoort niet bij wat het kind nu zegt
const ALLES_NA := 0.25           ## alle woorden gehoord: bijna meteen door
const EIND_NA := 0.7             ## genoeg gehoord en ook het laatste woord
const REST_NA := 0.4            ## het kind las door tot het eind, het oor verstond het laatste woord niet, en het is zo lang stil: dat woord krijgt de gele laadbalk
const GENOEG_NA := 1.7           ## genoeg gehoord, het kind las door tot het eind (maar dat was niet te verstaan), en is stil
const DENK_NA := 4.5             ## ... of het las niet door: het denkt na over het volgende woord. Zo lang krijgt het daarvoor
const DENK_BORD := 5.5           ## ... en bij een tekst van een paar regels iets langer: het zoekt ook de volgende regel
const DENK_LANG := 4.0           ## in groep 5 (Stijl.niveau) zijn de zinnen langer en de woorden moeilijker: dan zo lang, en een tel erbij voor elk woord dat nog komt ...
const DENK_MEEST := 7.0          ## ... tot zoveel. Nagerekend met het echte oor, bij een langzame lezer die 3 tot 5 s nadacht: met 4,5 s hield een op de drie beurten op met meer dan twee woorden te gaan, zo een op de honderd
const GLOEI_DENK := 2.0          ## ... en na zo lang gloeit dat woord
const LAWAAI_NA := 3.5           ## genoeg gehoord en al zo lang geluid zonder nieuw woord: het wordt niet stil in de kamer
const RUST := 1.0                ## ... stilte van meer dan zoveel s telt daar niet in mee: wie lang nadacht en dan begint te lezen krijgt de tijd
const WOORD_S := 2.5             ## luistertijd per woord, boven op MAX_VAST; wie langzaam leest krijgt ruim de tijd
const MAX_VAST := 14.0
const MAX_LANGST := 75.0
const STIL_KEER := 4             ## zegt het kind een hele beurt niets, dan luistert het oor gewoon verder, zo vaak achter elkaar; daarna staat er de knop "Ik lees voor"
const OPEN_S := 8.0              ## de microfoon gaat niet open: dan doet hij het niet
const VRAAGT_S := 20.0           ## de browser vraagt iets en niemand zegt ja of nee: het wachtblad (of tikken). Komt het antwoord later, dan is het weer voorlezen
const OPEN_KNOP := 3.0           ## ... en ging hij vanzelf open, zonder tik, dan zo lang: sommige browsers willen een tik. Dan komt de knop "Ik lees voor"
const OPEN_KOP := 1.2            ## zo lang mag het openen duren voor er "Even wachten" boven staat
const SLAAPT_S := 5.0            ## het oor laadt nog: mag er getikt worden, dan na zo lang de zin ook, tot het oor er is
const LEES_S := 1.0              ## s per woord van de ballon: zo lang leest het kind die eerst, en is er nog niets aan de hand
const MEE_KEER := 3              ## zo vaak achter elkaar mag een beurt over de ballon gaan; daarna luistert het oor alleen naar de kaartjes
const MEE_STIL := 30.0           ## met de ballon erbij wacht het oor zo lang op stilte: de ronde beslist zelf, met STIL_NA
const STIL_NA := 3.0             ## er is iets van een kaartje gehoord, nog niet genoeg, het kind las door, en het is al zo lang stil
const UITSLAG_S := 5.0           ## het oor geeft geen uitslag: dan doen we het met wat er gehoord is
const HOUD_S := 0.6              ## zo lang op een woord houden (als er getikt mag worden): voorzeggen
const HARD_VAN := 1.5            ## zo hard is zacht: de logaritme van stem / geruis. Met HARD_STAP erbij is het zo hard als het kan. Geschat, niet gemeten
const HARD_STAP := 2.5
const WOORD_LOOPT := 0.17        ## s tussen twee woorden die vanzelf lopen
const GAT := 2                   ## zoveel gemiste woorden tussen twee gehoorde kleuren vanzelf bij

## Een eigen kop boven de zin: [voorlezen, tikken].
const KOPPEN := {"t_kop": ["Lees de naam van het verhaal.", "Lees de naam en tik erop."]}

## Er is al eens op het oor gewacht: de volgende zin wacht niet weer.
static var _wachtte := false
static var _hoort_iets := false      ## deze microfoon gaf ooit geluid
static var gezegd := {}              ## wat het maatje maar een keer per verhaal zegt: "hoorniet", "leesmaar"
static var _tikhard := true          ## wie tikt leest om en om zacht en hard: de eerste keer zacht
## De vaste zinnen van een aflevering (blok "vast"): soort -> [[stem, wie, gevoel, tekst], ...]. Wat ontbreekt komt uit VAST.
static var vast := {}
static var _beurt := {}
static var _laatste: LeesRonde   ## de ronde die nu het oor heeft; een vorige die pas aan het eind van het beeld weggaat blijft eraf
## `wie` leeg = wie er al praat.
const VAST := {
	"nogeens": [["", "", "denkt", "Mag ik het nog een keer horen?"], ["", "", "denkt", "Er kriebelde iets in mijn oor. Lees je het nog een keer?"]],
	"tikmaar": [["", "", "blij", "Ik snap je al, tik maar op jouw zin."]],
	"rest": [["", "", "blij", "Lees jij de rest ook voor?"]],
	"wacht": [["", "", "neutraal", "Neem de tijd. Ik wacht wel."]],
	"kiesmaar": [["", "", "neutraal", "Kies maar een kaartje en lees het voor."]],
	"klaarmaar": [["", "", "neutraal", "Heb je het al gelezen? Tik dan op Klaar."]],
	"leesmaar": [["", "komma", "blij", "Lees maar hardop. Ik luister naar jou."]],
	"hoorniet": [["", "komma", "sip", "Ik hoor jou niet. Vraag een groot mens om hulp."]],
	"toestaan": [["", "", "neutraal", "Je toestel vraagt iets. Kies: toestaan."]],
	"leesvoor": [["", "", "neutraal", "Wat staat daar? Lees jij het voor?"]],
	"verder": [["", "", "blij", "En toen? Lees maar gauw door."], ["", "", "denkt", "Wat staat er nog meer?"]],          ## bij elk volgend blad van een lange brief
}

static func vaste(soort: String) -> Array:
	var rij: Array = vast.get(soort, VAST[soort])
	var n := int(_beurt.get(soort, 0))
	_beurt[soort] = n + 1
	return rij[n % rij.size()]

class Meter extends Control:
	## Blokjes die meedansen met het geluid: zo ziet het kind dat er geluisterd wordt.
	var sterkte := 0.0:
		set(w): sterkte = maxf(w, sterkte * 0.6)
	var vol := -1.0                   ## 0 tot 1: het oor laadt nog, en zo ver is het
	var _tijd := 0.0
	func _process(delta: float) -> void:
		_tijd += delta
		queue_redraw()
	func _draw() -> void:
		var p := PixelVak.PX
		var n := clampi(int(size.x / (8.0 * p)), 5, 15)
		var x := (size.x - (n * 8 - 3) * p) * 0.5
		if vol >= 0.0:
			var tot := int(vol * n)
			for i in n:
				var op := i == tot and fmod(_tijd, 1.0) < 0.5
				draw_rect(Rect2(x + i * 8 * p, size.y * 0.5 - 6 * p, 5 * p, 12 * p), Stijl.GELEZEN if i < tot else Color(Stijl.GELEZEN, 0.4) if op else Color(Stijl.RAND, 0.22))
				if i == tot: draw_rect(Rect2(x + i * 8 * p, size.y * 0.5 - 6 * p, 5 * p * fmod(vol * n, 1.0), 12 * p), Stijl.GELEZEN)
			return
		for i in n:
			var midden := 1.0 - absf(i - (n - 1) * 0.5) / n * 1.4
			var golf := 0.5 + 0.5 * sin(_tijd * 5.0 + i * 0.9)
			var h := (4 + roundi(midden * (golf * 3.0 + clampf(sterkte * 2.4, 0.0, 1.0) * (10.0 + 6.0 * golf)))) * p
			draw_rect(Rect2(x + i * 8 * p, (size.y - h) * 0.5, 5 * p, h), Stijl.GELEZEN)

## wacht (nog niet begonnen, of even opzij: het wachtblad ligt erover), slaapt (het oor laadt nog), klaar (wacht op "Lees voor"), luistert, tikken, af
var fase := "wacht"
## Waarom er getikt of gewacht wordt: "" = zo hoort het (liever_tikken, of een toestel zonder oor), "slaapt" = het oor laadt nog, "doof" = er is geen oor, "bezet" = de microfoon
## doet alleen nu niet mee, "wijs" = twee keer gelezen en niet verstaan: welke zin was het?
var waarom := ""
var pogingen := 0
var kaarten := VBoxContainer.new()
var samen := false
var stemmen: Array = []              ## per zin het id: zo klinkt het dier van het kind als de zin getikt is
var vanzelf := true                  ## mag het luisteren zonder tik beginnen?
var per_woord := false               ## een tik kleurt het VOLGENDE woord, tot de zin uit is; vegen mag ook
var loopt_door := false              ## ... of een tik op de zin, en dan komen de woorden vlot achter elkaar vanzelf (nog een tik: meteen allemaal)
var _loopt := -1                     ## de zin waarvan de woorden nu vanzelf lopen
var _vlug := false
var hard := 0.0                      ## na `af`: hoe hard het kind las, 0 tot 1; bij tikken om en om zacht en hard
var geduld := true                   ## laadt het oor nog, dan even wachten; anders mag de zin meteen getikt
var kop := ""                        ## een van KOPPEN
## Hier komt de hulp bij een woord te staan (het hele scherm).
var doek: Control

var _kaarten: Array[LeesKaart] = []
var _gehoord: Array[Array] = []      ## per zin wat het oor echt hoorde, over alle pogingen samen
var _nu: Array[Array] = []           ## ... in deze beurt
var _toen: Array[Array] = []         ## ... voor deze beurt begon
var _gemeld: Array[Array] = []       ## per zin welke woorden al langskwamen in het signaal `woord`
var _regel_uit := 0                  ## zoveel regels zijn gemeld
var _top := 0.0                      ## het hardste geluid van deze zin
var _gemeten := 0                    ## deze beurt: 0 = nog niets gemeten, -1 = precies niets, ook geen ruis, 1 = geluid
var _anders: Array[Array] = []       ## per zin waar nu een ander lidwoord klonk dan er staat ("de" voor "het"): dat kleurt niet vanzelf mee
var _doorgelezen: Array = []         ## per zin: klonk er na het laatst gehoorde woord nog genoeg voor de rest? Zo niet, dan denkt het kind na
var _voor := -1                      ## de zin die het kind nu leest
var _rest_bij := -1                  ## bij deze zin loopt de gele laadbalk over het eind dat niet verstaan is (_kleur_rest)
var _mis := 0                        ## beurten achter elkaar die niets opleverden
var _van := 0                        ## van een tekst: zoveel regels waren er al gehoord toen deze beurt begon
var _stil := 0.0                     ## s zonder geluid
var _zonder := 0.0:                  ## s zonder nieuw woord
	set(s):
		if s == 0.0: _lawaai = 0.0
		_zonder = s
var _lawaai := 0.0                   ## ... en daarvan de s met geluid
var _klonk := 0.0                    ## s geluid in deze beurt
var _klonk_na := 0.0                 ## ... en daarvan de s na het laatste woord van de ballon
var _stem := 0.0                     ## s dat er in deze poging een stem klonk, zonder NAGALM, ook in een vorige beurt; tot een tik op Klaar waar niets bij te horen was
var _stoot := 0.0                    ## s geluid achter elkaar
var _galm := 0.0                     ## ... en zoveel daarvan is naklank
var _zacht := 0.0                    ## s dat alleen het oor een stem hoorde
var _zacht_na := 0.0
var _praat := false                  ## hoort het oor nu een stem?
var _stil_stem := 0.0                ## s dat het oor geen stem hoort
var _ruis := 1.0
var _sprak := false
var _in_ronde := 0.0                 ## s dat het kind aan de beurt is
var _gewacht := 0                    ## 1 = "wacht" is gezegd, 2 = "klaarmaar" ook
var _doof := 0.0                     ## s dat het oor luistert en er niets binnenkomt, zelfs geen ruis
var _rondt := -1.0                   ## s sinds het oor gevraagd is om af te ronden
var _opent := 0.0
var _vinger := -1
var _woord := -1
var _hou := 0.0
var _geholpen := false
var _geveegd := 0
var _hulp_bij := false               ## het oor is even dicht voor de hulp bij een woord; daarna luistert het vanzelf verder
var _na_hulp := [true, false]        ## ... met deze twee van luister(): verder, tik
var _met_tik := false                ## deze beurt begon met een tik op "Ik lees voor"
var _zelf_klaar := false             ## het kind tikte op Klaar
var _leeg_klaar := 0                 ## ... zo vaak al, terwijl er niets te horen was
var _stil_keer := 0                  ## beurten achter elkaar zonder een woord
var _wil_tik := false                ## het luisteren begint niet meer vanzelf: eerst een tik op "Ik lees voor"
var _herstart := false               ## het oor ging stuk en is in deze ronde al eens opnieuw geladen
var _sliep := 0.0                    ## s dat de ronde op het oor wacht
var _mee := Meelezer.new()           ## wat het oor van de ballon hoort
var _ballon: LeesZin                 ## ... en waar dat kleurt
var _geknikt := false                ## het dier knikte al dat het kind de ballon uit heeft
var _mee_keer := 0                   ## beurten achter elkaar die niet telden: de ballon, of een los woord
var _lees_over := 0.0                ## s dat het kind de ballon nog leest

var _kop := Label.new()
var _knoppen := HBoxContainer.new()
var _lees := Button.new()
var _klaar := Button.new()
var _hoorniet := Button.new()
var _meter := Meter.new()

const KOP_HOOG := 23.0
const KNOP_HOOG := 54.0

static func strook_hoogte() -> float:
	return KOP_HOOG + 4.0 + KNOP_HOOG

func _init() -> void:
	add_theme_constant_override("separation", 4)
	_kop.theme_type_variation = "Klein"
	_kop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kop.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kop.custom_minimum_size.y = KOP_HOOG
	_kop.clip_text = true
	add_child(_kop)
	_knoppen.custom_minimum_size.y = KNOP_HOOG
	_knoppen.add_theme_constant_override("separation", 10)
	add_child(_knoppen)
	_meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_knoppen.add_child(_meter)
	for r: Array in [[_lees, "lees", "Ik lees voor", "mic", _tik_lees], [_klaar, "klaar", "Klaar", "vink", _tik_klaar],
			[_hoorniet, "hoorniet", "Hoor je mij?", "mic", _vraagt_hoorniet]]:
		var k: Button = r[0]
		k.name = r[1]
		k.text = r[2]
		k.custom_minimum_size.y = KNOP_HOOG
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		PixelIcoon.op(k, r[3])
		k.pressed.connect(r[4])
		k.visible = false
		_knoppen.add_child(k)
	_hoorniet.theme_type_variation = "Zacht"
	_klaar.size_flags_horizontal = Control.SIZE_SHRINK_END
	kaarten.add_theme_constant_override("separation", 8)
	visible = false

## `zinnen`: teksten. `gehad`: per zin of die al eens gekozen is.
func maak(zinnen: Array, samen_ := false, gehad := []) -> void:
	samen = samen_
	if samen: kaarten.add_theme_constant_override("separation", 2)
	for i in zinnen.size():
		var k := LeesKaart.maak(str(zinnen[i]), samen, i < gehad.size() and bool(gehad[i]))
		k.gui_input.connect(_op_kaart.bind(i))
		_kaarten.append(k)
		_gehoord.append(_leeg(k))
		_nu.append(_leeg(k))
		_anders.append(_leeg(k))
		_gemeld.append(_leeg(k))
		kaarten.add_child(k)

func _leeg(k: LeesKaart) -> Array:
	var a := []
	a.resize(k.zin.zin.split(" ").size())
	a.fill(false)
	return a

func begin() -> void:
	visible = true
	if kop != "":                             # de eerste zin die het kind ooit leest: dan is de uitleg erboven ook groot genoeg
		_kop.add_theme_font_size_override("font_size", 21)
		_kop.custom_minimum_size.y = 32.0
	_laatste = self
	Oor.tussenstand.connect(_op_tussen)
	Oor.uitslag.connect(_op_uitslag)
	Oor.toestand.connect(_op_oor)
	Oor.mic_mis.connect(_op_mic_mis)
	Oor.microfoon.connect(_op_microfoon)
	Brug.stuur("wakker", {"aan": true})
	var stuk := Oor.nu == "geen"
	if Oor.nu in ["uit", "geen"] and Oor.reden not in ["microfoon", "pagina"]: Oor.laad()      # misschien lukt het nu wel, voor een volgende ronde
	_start(stuk)

## Hoe gaat deze beurt? Voorlezen, tenzij een groot mens tikken aanzette of er geen oor is.
func _start(stuk := false) -> void:
	_sliep = 0.0
	if Oor.liever_tikken(): _tikken("")
	elif stuk or Oor.nu == "geen": _tikken("doof")
	elif not Oor.kan():
		if not Oor.tikken_mag or geduld and not _wachtte: _zet("slaapt")
		else: _tikken("slaapt")
	else:
		_wachtte = false
		_wil_tik = not vanzelf
		_zet("klaar")
		if vanzelf: luister()

## Er komt een blad overheen (het oor doet het niet): het oor gaat dicht. Met opnieuw() begint de beurt weer.
func pauze() -> void:
	if fase in ["wacht", "af"]: return
	_hulp_bij = false
	fase = "wacht"
	Voorzeg.stop_nu()
	Oor.stop()
	_komt_weg()

func opnieuw() -> void:
	if fase != "wacht" or not visible: return
	_in_ronde = 0.0
	_start()

## De ballon die het kind misschien ook hardop leest; null = geen. Roep dit bij elke andere tekst in de ballon.
func zet_mee(zin: LeesZin) -> void:
	_ballon = zin
	var tekst := zin.zin if zin != null else ""
	if tekst == _mee.tekst: return
	_mee.zet(tekst)
	_mee_keer = 0
	_geknikt = false
	_lees_over = LEES_S * _mee.woorden()
	if fase == "luistert" and Oor.nu == "luistert" and not _hoort_kaartje():      # het oor kent deze tekst nog niet
		fase = "klaar"
		luister()

func _exit_tree() -> void:
	fase = "af"
	if _laatste != self: return              # nog niet begonnen, of het volgende blad luistert al: niet afbreken
	_laatste = null
	Oor.stop()
	Brug.stuur("wakker", {"aan": false})

# ------------------------------------------------------------------ luisteren

func _tik_lees() -> void:
	if fase not in ["klaar", "tikken"]: return
	Geluid.speel("tik")
	luister(false, true)

## Begin te luisteren. `verder` = na de hulp bij een woord: wat in deze beurt al gehoord was telt nog. `tik` = het kind tikte op "Ik lees voor".
func luister(verder := false, tik := false) -> void:
	if fase not in ["klaar", "tikken"]: return
	_hulp_bij = Voorzeg.nu != null
	if _hulp_bij:                            # er wordt net een woord gespeld, misschien al van voor deze beurt: eerst dat
		_na_hulp = [verder, tik]
		if not Voorzeg.nu.tree_exiting.is_connected(_hervat): Voorzeg.nu.tree_exiting.connect(_hervat)
		fase = "luistert"
		_toon()
		return
	var teksten := PackedStringArray()
	for k in _kaarten: teksten.append(k.zin.zin)
	var vanaf := _gehoord.map(func(a: Array) -> int: return a.rfind(true) + 1)
	if samen:
		teksten = PackedStringArray([" ".join(teksten)])
		vanaf = [_plat(_gehoord).rfind(true) + 1]
	var langst := 0
	for t in teksten: langst = maxi(langst, t.split(" ").size())
	var opties := {"maxS": minf(MAX_LANGST, MAX_VAST + WOORD_S * langst) + maxf(0.0, _lees_over), "vanaf": vanaf}
	_mee.aan = false
	var erbij := _mee.begin(_kaarten.map(func(k: LeesKaart) -> String: return k.zin.zin), verder) if _mee_keer < MEE_KEER else ""
	if erbij != "":
		teksten.append(erbij)
		opties["stilteS"] = MEE_STIL
	if not verder:
		_toen = _gehoord.duplicate(true)
		for i in _nu.size(): _nu[i] = _leeg(_kaarten[i])
		_voor = -1
		_sprak = false
		_klonk = 0.0
		_klonk_na = 0.0
		_zacht = 0.0
		_zacht_na = 0.0
	_praat = false
	_stoot = 0.0
	_stil_stem = 0.0
	_zelf_klaar = false
	_wil_tik = false
	for i in _anders.size(): _anders[i] = _leeg(_kaarten[i])
	_doorgelezen = []
	if samen: _voor = _eerste_open()
	if not verder: _van = _regels_gehoord()
	_stil = 0.0
	_zonder = 0.0
	_ruis = 1.0
	_gemeten = 0
	_rondt = -1.0
	_opent = 0.0
	_met_tik = tik
	Oor.met_tik = tik
	_komt_weg()
	_vinger = -1
	fase = "luistert"
	if Oor.luister(teksten, opties) > 0: _zet("luistert")
	else: _tikken("doof")

func _tik_klaar() -> void:
	Geluid.speel("tik")
	if _gemeten < 0 and _in_ronde >= KLAAR_NA:           # het kind las, en er kwam niets binnen: iemand zette de microfoon op stil
		Oor.geef_op("stil")
		return
	_zelf_klaar = true
	_rond_af()

func _rond_af() -> void:
	if fase != "luistert" or _rondt >= 0.0: return
	_rondt = 0.0
	Oor.klaar()

## Er kan niet geluisterd worden. Mag er getikt worden, dan gaat het verhaal daarmee door; komt het oor er toch, dan is het weer voorlezen (_op_oor). Anders wacht
## het: op het oor dat nog laadt, of met het wachtblad erover.
func _tikken(om: String) -> void:
	if not Oor.tikken_mag:
		if om == "doof" and Oor.te_kiezen() and Oor.reden not in ["microfoon", "pagina"]:      # het oor zelf ging stuk, of laadde niet: eerst stil nog een keer
			if Oor.nu == "geen" and not _herstart:
				_herstart = true
				Oor.probeer()
			if Oor.nu in ["laadt", "uit"]: om = "slaapt"
		if om == "slaapt": _zet("slaapt")
		else:
			pauze()
			waarom = om
			_toon()
			gebeurt.emit("hoorniet")
		return
	waarom = om
	_hulp_bij = false
	_zet("tikken")
	if hoort_niet(): gebeurt.emit("hoorniet")

## Zou het kind voorlezen, en ligt het aan de microfoon of het oor dat het niet gaat? Dan staat de knop "Hoor je mij?" er.
func hoort_niet() -> bool:
	return fase == "tikken" and waarom in ["doof", "bezet"] and Oor.te_kiezen()

func _vraagt_hoorniet() -> void:
	Geluid.speel("tik")
	gebeurt.emit("opnieuw")

func _op_tussen(s: Dictionary) -> void:
	if fase != "luistert": return
	var sterk: float = s["sterkte"]
	if sterk > NIKS:
		_hoort_iets = true
		_gemeten = 1
	else:
		if _doof == 0.0: _doof = 0.001       # vanaf hier telt de klok
		if _gemeten == 0: _gemeten = -1
	_meter.sterkte = sterk
	_top = maxf(_top, sterk)
	_ruis = minf(_ruis * 1.01, sterk)
	if sterk > maxf(0.05, _ruis * 3.0):
		_stil = 0.0
		_sprak = true
	_praat = s["praat"]
	if _praat: _sprak = true
	_neem(s["zinnen"])

## Zoveel zinnen van ons kreeg het oor; komt er een meer terug, dan is de laatste de ballon.
func _aantal() -> int:
	return 1 if samen else _kaarten.size()

## Is er in deze beurt al iets van een kaartje gehoord?
func _hoort_kaartje() -> bool:
	return _nu.any(func(a: Array) -> bool: return a.has(true))

## Wat het oor nu hoort -> de woorden van onze zinnen.
func _neem(zinnen: Array) -> void:
	var per := zinnen.map(func(z: Dictionary) -> Array: return z["raak"])
	var anders := zinnen.map(func(z: Dictionary) -> Array: return z.get("anders", []))
	var komt := zinnen.map(func(z: Dictionary) -> Array: return z.get("komt", []))
	var dacht := _denkt()
	_doorgelezen = zinnen.map(func(z: Dictionary) -> bool: return z.get("doorgelezen", true))
	if dacht and not _denkt(): _stil = 0.0   # het dacht na en las toen verder, misschien te zacht voor de meter: de stilte begint opnieuw
	if per.size() > _aantal():
		var ballon: Array = per.pop_back()
		komt.pop_back()
		if _mee.aan: _neem_mee(ballon)
	if samen and per.size() == 1:            # een lange zin terug naar regels
		per = _regels_van(per[0])
		anders = _regels_van(anders[0])
		komt = _regels_van(komt[0])
	for i in mini(per.size(), _anders.size()): if anders[i].size() == _anders[i].size(): _anders[i] = anders[i]
	var nieuw := false
	for i in mini(per.size(), _nu.size()):
		if not _mee.telt(i, per[i]): continue
		for j in mini(per[i].size(), _nu[i].size()):
			if per[i][j] and not _nu[i][j]:
				_nu[i][j] = true
				_gehoord[i][j] = true
				nieuw = true
	if not nieuw:
		_kleur_komt(per, komt)
		return
	_stil = 0.0
	_zonder = 0.0
	_lees_over = 0.0                         # het kind is bij zijn eigen zin
	gebeurt.emit("begint" if not _sprak or _voor < 0 else "woord")
	_sprak = true
	_kies_voor()
	_kleur()
	_kleur_komt(per, komt)
	for i: int in (range(_kaarten.size()) if samen else [_voor] if _voor >= 0 else []): _meld(i, _gehoord[i], true)
	while samen and _regel_uit < _kaarten.size() - 1 and _regel_af(_regel_uit): _meld_regel()

func _meld(i: int, welke: Array, gehoord: bool) -> void:
	for n in welke.size():
		if not welke[n] or _gemeld[i][n]: continue
		_gemeld[i][n] = true
		woord.emit(i, n, gehoord)

func _meld_regel() -> void:
	_regel_uit += 1
	regel.emit(_regel_uit - 1)

func _regels_van(rij: Array) -> Array:
	var uit := []
	var n := 0
	for g in _nu:
		uit.append(rij.slice(n, n + g.size()))
		n += g.size()
	return uit

## Het kind leest de ballon van het dier hardop. Die woorden kleuren daar, en verder gebeurt er niets.
func _neem_mee(raak: Array) -> void:
	if not _mee.neem(raak, _nu): return
	_stil = 0.0
	_zonder = 0.0
	_klonk_na = 0.0
	_zacht_na = 0.0
	_sprak = true
	if is_instance_valid(_ballon): _ballon.kleur(_dicht(_mee.al, true))
	if _mee.uit() and not _geknikt:
		_geknikt = true
		gebeurt.emit("meegelezen")
		_toon()

## Welke zin leest het kind? Bij kiezen: die met minstens twee woorden en een woord voorsprong.
func _kies_voor() -> void:
	if samen: _voor = _eerste_open()
	elif _kaarten.size() == 1: _voor = 0
	else:
		var rijen := _mee.rijen(_nu)
		var beste := 0
		for i in rijen.size(): if rijen[i].count(true) > rijen[beste].count(true): beste = i
		var tweede := 0
		for i in rijen.size(): if i != beste: tweede = maxi(tweede, rijen[i].count(true))
		var n: int = rijen[beste].count(true)
		if n > tweede and (n >= 2 or rijen[beste].size() <= 3 and not _mee.las()) and _mee.mag(beste, _nu[beste]): _voor = beste
	_toon()

## Een regel van een tekst is voorbij als het kind al op een latere regel is, of als hij zelf genoeg gehoord is tot en met het eind.
func _regel_af(i: int) -> bool:
	if _kaarten[i].zin.raak().count(false) == 0 or (LeesRegels.genoeg(_gehoord[i]) and _gehoord[i][-1]): return true
	for j in range(i + 1, _gehoord.size()): if _gehoord[j].count(true) >= 2: return true
	return false

## Zoveel regels zijn er echt gelezen. Strenger dan _regel_af: een paar losse woorden die toevallig verderop staan tellen niet.
func _regels_gehoord() -> int:
	return _gehoord.filter(func(a: Array) -> bool: return LeesRegels.genoeg(a)).size()

func _eerste_open() -> int:
	for i in _kaarten.size(): if not _regel_af(i): return i
	return _kaarten.size() - 1

## Is er van een tekst al een regel gelezen?
func begonnen() -> bool:
	return _eerste_open() > 0

## Praat of leest het kind al, in deze beurt?
func begon() -> bool: return _sprak

func begonnen_regels() -> int:
	return _eerste_open()

func _kleur() -> void:
	for i in _kaarten.size():
		if not samen and _voor >= 0 and i != _voor: continue
		var beeld := _dicht(_gehoord[i], i == _voor, _anders[i])
		# een regel die het kind al voorbij is mag helemaal, als het er iets van las: een overgeslagen regel blijft zoals hij is
		if samen and i < _voor and LeesRegels.deel(_gehoord[i]) >= LeesRegels.MET_EIND:
			for j in beeld.size(): if not _anders[i][j]: beeld[j] = true
		if _kaarten[i].zin.kleur(beeld) > 0: _kaarten[i].zin.gloei = -1
	if _voor >= 0: for i in _kaarten.size(): if i != _voor: _kaarten[i].zin.gloei = -1

## Het laatste woord is gehoord, maar het oor wacht nog even of het blijft staan (VAST_S in oor/beurt.js): een kind dat uitgelezen is ziet anders
## een halve tel niets gebeuren. Het woord krijgt alvast een gele laadbalk, met de woorden die er dan vanzelf bij kleuren. Blijft het staan, dan wordt
## het blauw; zo niet, dan gaat de balk stil weer weg. Dit is alleen om te zien: wat er telt, en wanneer de zin af is, verandert er niet door.
## Alleen bij de zin die het kind leest (van een tekst: de laatste regel), en niet bij wat het oor van de ballon hoorde.
func _kleur_komt(per: Array, komt: Array) -> void:
	for i in _kaarten.size():
		if i == _rest_bij: continue
		var rij := []
		var hier := i == _kaarten.size() - 1 if samen else i == _voor or _kaarten.size() == 1
		if hier and i < komt.size() and i < per.size() and komt[i].size() == _gehoord[i].size() and komt[i][-1] and _mee.telt(i, per[i]):
			var straks: Array = _gehoord[i].duplicate()
			straks[-1] = true
			rij = _dicht(straks, i == _voor, _anders[i])
			if OS.is_debug_build() and not _kaarten[i].zin.wachtend().has(true): print("[proef] geel: het laatste woord van zin %d wordt gekeurd" % (i + 1))
		_kaarten[i].zin.wacht(rij)

## Het kind las door na het laatste woord dat het oor verstond, genoeg voor de rest, en nu is het stil. De zin is dan dadelijk uit (GENOEG_NA), ook
## zonder dat laatste woord. Tot nu toe zag het kind in die tijd niets gebeuren, en dat voelt alsof het spel hangt. Nu loopt de gele laadbalk over het
## eind: gehoord, het wordt gekeurd. Alleen als er verder niets mist. `mag` = de ronde wacht nu op die stilte; is dat niet meer zo (het oor denkt
## toch dat het kind nadenkt), dan gaat de balk weer weg. Ook dit is alleen om te zien.
func _kleur_rest(mag: bool) -> void:
	var i := _kaarten.size() - 1 if samen else _voor
	if _rest_bij >= 0 and (not mag or _rest_bij != i):       # ook als het kind intussen een andere zin leest
		_kaarten[_rest_bij].zin.wacht([])
		_rest_bij = -1
	if not mag or _rest_bij >= 0 or _stil < REST_NA: return
	var straks: Array = _gehoord[i].duplicate()
	straks[-1] = true
	var rij := _dicht(straks, i == _voor, _anders[i])
	if rij.has(false): return
	_rest_bij = i
	if OS.is_debug_build(): print("[proef] geel: het eind van zin %d is gelezen en niet verstaan" % (i + 1))
	_kaarten[i].zin.wacht(rij, GENOEG_NA - REST_NA)

func _komt_weg() -> void:
	_rest_bij = -1
	for k in _kaarten: k.zin.wacht([])

## Een gemist woord tussen twee gehoorde kleurt gewoon mee; met `begin` ook voor het eerste. Behalve waar een ander lidwoord klonk (`anders`): dat
## kleurt pas als het kind het nog eens leest, of als de zin af is. Er gebeurt verder niets.
static func _dicht(raak: Array, begin_: bool, anders := []) -> Array:
	var uit := raak.duplicate()
	var vorige := -1
	for j in uit.size():
		if not raak[j]: continue
		if j - vorige - 1 <= GAT and (vorige >= 0 or begin_):
			for t in range(vorige + 1, j): uit[t] = anders.is_empty() or not anders[t]
		vorige = j
	return uit

func _gelezen() -> int:
	return (0 if not _rest_open() and LeesRegels.genoeg(_plat(_mee.rijen(_gehoord, true))) else -1) if samen else _mee.keuze(_nu)

## Van een tekst is nog niets van de laatste regel gehoord, en het kind las in deze beurt ook niet door: dan is hij niet uit, hoeveel er ook al
## gelezen is. Blijft het stil, dan vraagt het dier om de rest.
func _rest_open() -> bool:
	return samen and not _gehoord[-1].has(true) and (_denkt() or not _hoort_kaartje())

static func _plat(rijen: Array) -> Array:
	var uit := []
	for r in rijen: uit.append_array(r)
	return uit

## Wat er in alle beurten samen van de kaartjes gehoord is, zonder wat het oor tijdens de ballon verhoorde.
func _alles_gehoord() -> Array:
	var uit := []
	for i in _gehoord.size(): uit.append(_gehoord[i] if _mee.mag(i, _nu[i]) else _toen[i])
	return uit

## Wat het oor koos. Wijst het de ballon aan, of een kaartje waarvan nog niets telt, of las het kind de ballon ook, dan rekenen we het zelf uit.
func _keuze_van(u: Dictionary) -> int:
	if _rest_open(): return -1
	if u["zinnen"].size() <= _aantal() and not _mee.las(): return LeesRegels.keuze(u)
	var k := int(u.get("keuze", -1))
	if _mee.las() or k >= _aantal() or k >= 0 and not (_plat(_nu) if samen else _nu[k]).has(true): k = -1
	return k if samen else _mee.keuze(_nu, k)

## Zoveel s geluid maakt wie een kaartje voorleest op zijn minst.
func _genoeg_geluid() -> float:
	var kort: int = 99 if samen else _kaarten.map(func(k: LeesKaart) -> int: return k.zin.zin.split(" ").size()).min()
	return clampf(KLONK * kort, KLONK_MINST, KLONK_MEEST)

## Klonk er in deze beurt iets dat een kaartje kan zijn? Las het kind de ballon hardop, dan telt alleen wat er daarna nog kwam. `zacht` = zoveel telt een
## heel zachte stem mee.
func _zei_iets(zacht := 0.0) -> bool:
	return _klonk_na + zacht * _zacht_na >= _genoeg_geluid() + KLONK_REST * _mee.rest() if _mee.leest() else _klonk + zacht * _zacht >= _genoeg_geluid()

## Las het kind na de ballon ook al een stuk van een kaartje?
func _begon_kaartje() -> bool:
	var na := 0
	for i in _nu.size(): na = na + _mee.na(i, _nu[i]) if samen else maxi(na, _mee.na(i, _nu[i]))
	return na >= 2

## Het oor koos niets. Wat deed het kind dan?
##   "ballon"  het las hem hardop voor, en verder nog niets: dat is nooit een poging
##   "woordje" er klonk te weinig om een zin te zijn: het denkt na, of het kuchte. Wat er van een kaartje gehoord is blijft staan
##   "niets"   het zei niets
##   "beurt"   het las iets voor en wij verstonden het niet: dat telt. Ook wie na een tijdje op Klaar tikt (of twee keer) vindt dat hij gelezen heeft, als er
##             iets van een stem te horen was, hoe zacht ook
func _wat_was_dat(reden: String) -> String:
	var stem := Oor.tikken_mag or _stem >= STEM or _hoort_kaartje()       # wie niets zei las ook niets
	if _zelf_klaar and _in_ronde >= KLAAR_NA and stem: return "beurt"
	if _mee.leest(): return "beurt" if _begon_kaartje() or _zei_iets(FLUISTER) else "ballon"
	if _zei_iets(FLUISTER): return "beurt"
	if reden == "stilte" and _klonk + _zacht <= 0.0: return "beurt"      # het oor hoorde iemand, en wij kregen het geluid niet mee
	if _zelf_klaar:                          # alleen nog in de eerste tellen: daar stond net Verder
		_leeg_klaar += 1
		if _leeg_klaar > 1 and stem: return "beurt"
	return "woordje" if _sprak and (stem or not _zelf_klaar) else "niets"

func _op_uitslag(u: Dictionary) -> void:
	if fase != "luistert": return
	if OS.is_debug_build(): print("[proef] stem %.2f" % _stem)
	_neem(u["zinnen"])
	var keuze := _keuze_van(u)
	if keuze < 0: keuze = _gelezen()
	if keuze < 0 and not samen: keuze = _mee.keuze(_alles_gehoord(), -1, true)      # samen met wat we de vorige keer hoorden dan?
	if keuze >= 0:
		_af(0 if samen else keuze, "gelezen")
		return
	var wat := _wat_was_dat(str(u.get("reden", "")))
	if wat != "beurt" and (_mee_keer < MEE_KEER or wat == "niets"):              # geen poging: gewoon verder luisteren
		print("[proef] stil: het oor luistert door" if wat == "niets" else "[proef] meegelezen %d van %d%s" % [_mee.nu.count(true), _mee.nu.size(), "" if wat == "ballon" else " (alleen een woordje)"])
		if wat == "ballon": _gehoord = _toen  # wat het oor intussen op een kaartje dacht te horen telt niet
		_stil_keer = _stil_keer + 1 if wat == "niets" else 0
		if wat == "niets" and _zelf_klaar: _stem = 0.0     # tien tikken op het glas zijn samen nog geen stem
		if wat != "niets": _mee_keer += 1
		if _stil_keer > STIL_KEER:
			_stil_keer = 0
			_wil_tik = true
			_zet("klaar")
			return
		var vroeg := _zelf_klaar
		fase = "klaar"
		luister()
		if vroeg: gebeurt.emit("klonkniet" if wat == "niets" and not Oor.tikken_mag else "wacht")      # het tikte op Klaar: het dier zegt wat er te doen is
		return
	_mee_keer = 0
	_stil_keer = 0
	_stem = 0.0
	pogingen += 1
	_mis = 1 if samen and _regels_gehoord() > _van else _mis + 1            # weer een regel verder in de tekst: dan begint het tellen opnieuw
	if _mis < 2:
		_zet("klaar")
		gebeurt.emit("nog_eens")
	elif samen or _kaarten.size() == 1: _af(0, "vanzelf")
	elif _bijna() >= 0: _af(_bijna(), "vanzelf")
	elif not Oor.tikken_mag: _af(_gok(), "vanzelf")
	else:
		_tikken("wijs")
		gebeurt.emit("tik_maar")

## Na de tweede keer: het kaartje met minstens twee gehoorde woorden, en meer dan de andere.
func _bijna() -> int:
	var tel := _gehoord.map(func(a: Array) -> int: return a.count(true))
	var m: int = tel.max()
	return tel.find(m) if m >= 2 and tel.count(m) == 1 else -1

## ... en is die er niet: de zin die het meest leek op wat er te horen was. Hoorde het oor niets bruikbaars, dan een die het kind nog niet koos.
func _gok() -> int:
	var rijen := _mee.rijen(_gehoord, true)
	var beste := 0
	var hoog := -INF
	for i in _kaarten.size():
		var n: float = 100.0 * rijen[i].count(true) + 10.0 * LeesRegels.deel(rijen[i]) + (0.0 if _kaarten[i].gehad else 1.0)
		if n > hoog:
			hoog = n
			beste = i
	return beste

## De microfoon ging niet open, en het model staat er nog. Wilde de browser niet zonder tik, dan komt de knop "Ik lees voor". Is hij bezet of is er geen, dan
## komt het wachtblad (of gaat deze zin met tikken); een volgende ronde probeert het vanzelf weer.
func _op_mic_mis(geweigerd: bool) -> void:
	if fase == "luistert": _vraag_tik() if geweigerd else _tikken("bezet")

## Iemand zette de microfoon aan bij het slotje van de browser: dan hoeft de tik op "Ik lees voor" niet meer.
func _op_microfoon(stand_: String) -> void:
	if stand_ == "mag" and fase == "klaar" and _wil_tik and Oor.kan(): luister()

## Vanzelf gaat de microfoon niet open: misschien wil de browser een tik.
func _vraag_tik() -> void:
	_wil_tik = true
	_zet("klaar")

func _op_oor(nu: String) -> void:
	match fase:
		"luistert":
			if _hulp_bij and nu != "geen": return            # wij deden het oor zelf even dicht
			if nu == "geen": _tikken("doof")
			elif nu == "klaar":                          # afgebroken: de app was even weg
				_wil_tik = true
				_zet("klaar")
			else:
				if nu == "luistert":
					_stil = 0.0
					_zonder = 0.0
				elif nu == "vraagt": _opent = 0.0
				gebeurt.emit(nu)
				_toon()
		"slaapt":
			if nu == "klaar": _start()
			elif nu == "geen": _tikken("doof")
			else: _toon()
		"klaar": if not Oor.kan(): _tikken("doof")
		"tikken":
			if nu == "klaar" and waarom in ["slaapt", "doof"] and not Oor.liever_tikken(): _start()      # daar is het oor
			elif nu == "geen" and waarom == "slaapt": _tikken("doof")
			else: _toon()

func _process(delta: float) -> void:
	if _vinger >= 0 and _woord >= 0 and not _geholpen:
		_hou += delta
		if _hou >= HOUD_S:
			_geholpen = true
			zeg_voor(_vinger, _woord)
	if fase in ["slaapt", "klaar", "luistert"] and _lees_over > 0.0: _lees_over -= delta      # het kind leest nog wat het dier zei
	elif fase in ["klaar", "luistert"]:
		_in_ronde += delta
		if _in_ronde >= KLAAR_NA and fase == "luistert" and Oor.nu == "luistert" and not _klaar.visible: _toon()
	if fase == "slaapt":
		_sliep += delta
		if _sliep >= SLAAPT_S and Oor.tikken_mag:
			_wachtte = true
			_tikken("slaapt")
	if fase != "luistert" or _hulp_bij: return
	if _rondt >= 0.0:
		_rondt += delta
		if _rondt > UITSLAG_S:               # een oor dat blijft hangen houdt het verhaal niet op
			_rondt = -1.0
			var zinnen := _nu.map(func(a: Array) -> Dictionary: return {"raak": a})
			if samen: zinnen = [{"raak": _plat(_nu)}]
			_op_uitslag({"keuze": -1, "zinnen": zinnen})
			Oor.stop()
		return
	if Oor.nu != "luistert":
		if Oor.nu == "opent":
			if _opent <= OPEN_KOP and _opent + delta > OPEN_KOP: _toon.call_deferred()
			_opent += delta
			if _opent > (OPEN_S if _met_tik else OPEN_KNOP):
				if _met_tik: Oor.geef_op()
				else:
					fase = "klaar"                       # eerst de fase: Oor.stop() meldt "klaar" en dat is dan geen afbreken
					Oor.stop()
					_vraag_tik()
		elif Oor.nu == "vraagt":
			_opent += delta
			if _opent > VRAAGT_S: Oor.geef_op()
		return
	if _doof > 0.0 and not _hoort_iets:
		_doof += delta
		if _doof > DOOF_S:
			_doof = 0.0
			Oor.geef_op("stil")
			return
	_stil += delta
	if _lees_over <= 0.0:
		_zonder += delta
		if _stil < RUST: _lawaai += delta
	var hard_ := _sprak and _stil < 0.3
	if _stoot == 0.0: _galm = NAGALM_ZACHT
	if hard_: _galm = NAGALM
	_stoot = _stoot + delta if hard_ or _praat else 0.0
	if _stoot > _galm: _stem += delta
	if _sprak and _stil < 0.3:
		_klonk += delta
		_klonk_na += delta
	elif _praat:
		_zacht += delta
		_zacht_na += delta
	_stil_stem = 0.0 if _praat else _stil_stem + delta
	if minf(_stil, _stil_stem) > VERGEET and not _zei_iets(FLUISTER):
		_klonk = 0.0
		_zacht = 0.0
	var klaar_na := INF
	var woord := _hoort_kaartje()
	var denkt := woord and _denkt()
	var denk_na := _denktijd()
	if _voor >= 0:
		var raak: Array = _plat(_gehoord) if samen else _nu[_voor].duplicate()
		var anders: Array = _plat(_anders) if samen else _anders[_voor]
		for j in raak.size(): if anders[j]: raak[j] = true
		if raak.count(false) == 0: klaar_na = ALLES_NA
		elif _gelezen() >= 0: klaar_na = EIND_NA if raak[-1] else denk_na if denkt else GENOEG_NA
		_kleur_rest(woord and not raak[-1] and not denkt and _gelezen() >= 0)
	# Er klonk iets dat bij geen kaartje hoort, en nu is het stil. Zolang het kind de ballon nog in stilte leest wachten we daarmee.
	var niets := not woord and _stil >= NIETS_NA and (_zei_iets() or _stil_stem >= NIETS_NA and _zei_iets(FLUISTER)) and (_lees_over <= 0.0 or _mee.leest())
	if _stil >= klaar_na or (klaar_na < INF and _lawaai >= (maxf(klaar_na, LAWAAI_NA) if denkt else LAWAAI_NA)):
		# Zo'n lange beurt nog eens helemaal narekenen kost het oor een paar tellen, en we weten het al.
		if _mee.aan and _mee.las() and not samen and _gelezen() == _voor:
			print("[proef] uitslag keuze=%d reden=meteen raak=%s" % [_voor, _nu.map(func(a: Array) -> String: return "%d/%d" % [a.count(true), a.size()])])
			_af(_voor, "gelezen")
		else: _rond_af()
	elif niets or (_mee.aan and woord and _stil >= (denk_na if denkt else STIL_NA)): _rond_af()
	elif _zonder >= (GLOEI_DENK if denkt and _stil >= GLOEI_DENK else GLOEI_NA): _gloei()
	if woord or _zei_iets(): return
	if _gewacht == 0 and _zonder >= WACHT_NA or _gewacht == 1 and _in_ronde >= KLAAR_ZEG:
		_gewacht += 1
		gebeurt.emit("wacht" if _gewacht == 1 else "klaarmaar")

## De zin waar het kind mee bezig is. In groep 5 ook als er nog maar een woord van klonk en er dus nog niets gekozen is: ook na "Toevallig ..." mag het nadenken.
func _bezig() -> int:
	if samen: return 0
	if _voor >= 0 or Stijl.niveau == "E4": return _voor
	var beste := -1
	for i in _nu.size(): if _nu[i].has(true) and (beste < 0 or _nu[i].count(true) > _nu[beste].count(true)): beste = i
	return beste

## Zo lang mag het kind stil zijn als het nadenkt over het volgende woord.
func _denktijd() -> float:
	var gewoon := DENK_BORD if samen else DENK_NA
	if Stijl.niveau == "E4": return gewoon
	var rij: Array = _plat(_gehoord) if samen else _nu[_bezig()] if _bezig() >= 0 else []
	return clampf(DENK_LANG + rij.size() - 1 - rij.rfind(true), gewoon, DENK_MEEST)

## Is het kind stil omdat het nadenkt over het volgende woord? Dan las het na het laatst gehoorde woord niet door.
func _denkt() -> bool:
	var i := _bezig()
	return i >= 0 and i < _doorgelezen.size() and not _doorgelezen[i]

## Het volgende woord: het eerste na het laatste gehoorde, in de zin die het kind leest.
func _gloei() -> void:
	if _voor < 0 and not samen and _kaarten.size() > 1:             # nog aan het kiezen
		if _zonder >= GLOEI_KIES: for k in _kaarten: if not k.zin.raak()[0]: k.zin.gloei = 0
		return
	var raak: Array = _kaarten[maxi(_voor, 0)].zin.raak()
	var i := raak.rfind(true) + 1
	if i >= raak.size(): i = raak.find(false)
	_kaarten[maxi(_voor, 0)].zin.gloei = i

# ------------------------------------------------------------------ tikken en hulp

func _op_kaart(e: InputEvent, i: int) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_vinger = i
			_woord = _kaarten[i].woord_op(e.position)
			_hou = 0.0
			_geholpen = false
			_geveegd = 0
		elif _vinger == i:
			_laat_los(i, Rect2(Vector2.ZERO, _kaarten[i].size).grow(12).has_point(e.position))
			_vinger = -1
	elif e is InputEventMouseMotion and _vinger == i:
		var w := _kaarten[i].woord_op(e.position)
		if w < 0 or w == _woord: return
		if fase == "tikken" and not _geholpen: _veeg(i, _woord, w)
		_woord = w
		_hou = 0.0

## Met de vinger langs de woorden: ze kleuren mee.
func _veeg(i: int, van: int, naar: int) -> void:
	_geveegd += 1
	var a := _leeg(_kaarten[i])
	for j in range(maxi(mini(van, naar), 0), maxi(van, naar) + 1): a[j] = true
	_kaarten[i].zin.kleur(a)
	if per_woord: _meld(i, a, true)

func _laat_los(i: int, erop: bool) -> void:
	if _geholpen: return
	if fase == "tikken":
		if erop or LeesRegels.genoeg(_kaarten[i].zin.raak()): tik_zin(i)
	elif erop and _woord >= 0: zeg_voor(i, _woord)
	elif erop: wijs_aan(i)

## Een tik op een kaartje, naast de woorden, kiest niet: het wil gelezen worden. Het wiebelt, en de gloed loopt over de woorden waar het kind kan beginnen. Wachtte het oor
## op een tik, dan was dit hem.
func wijs_aan(i: int) -> void:
	if fase not in ["slaapt", "klaar", "luistert"] or _hulp_bij: return
	_kaarten[i].wiebel()
	_kaarten[i].zin.wijs(_kaarten[i].zin.raak().rfind(true) + 1)
	if fase == "klaar" and _wil_tik: _tik_lees()
	elif fase == "luistert" and not _hoort_kaartje(): gebeurt.emit("leesmaar")

## Het kaartje waar zin i op staat; null = dat is er niet.
func kaart(i: int) -> LeesKaart: return _kaarten[i] if i >= 0 and i < _kaarten.size() else null

## Een tik op een zin. Bij een tekst: een tik per regel, van boven naar beneden.
func tik_zin(i: int) -> void:
	if fase != "tikken": return
	var r := _regel() if samen else i
	if _loopt >= 0:
		_vlug = true
		return
	if per_woord and loopt_door and _geveegd == 0:
		_loopt = r
		_vlug = Hoofd.rust
		var a: Array = _kaarten[r].zin.raak()
		while a.has(false):
			a[a.find(false)] = true
			_kaarten[r].zin.kleur(a)
			_meld(r, a, true)
			Geluid.speel("woord")
			if _vlug: continue
			await get_tree().create_timer(WOORD_LOOPT).timeout
			if not is_inside_tree() or fase != "tikken": return
		_loopt = -1
	if per_woord:
		var raak: Array = _kaarten[r].zin.raak()
		if _geveegd == 0 and raak.has(false):
			raak[raak.find(false)] = true
			_kaarten[r].zin.kleur(raak)
			_meld(r, raak, true)
			Geluid.speel("woord")
		if raak.has(false) and not (_geveegd > 0 and LeesRegels.genoeg(raak)): return
	if samen:
		_kaarten[r].zin.veeg()
		_kaarten[r].zin.golf()
		if r < _kaarten.size() - 1:
			Geluid.speel("woord")
			_gehoord[r].fill(true)
			_meld(r, _gehoord[r], true)
			_meld_regel()
			_toon()
			gebeurt.emit("regel")
			return
		i = 0
	_af(i, "getikt")

## De regel waar het kind nu is (alleen bij een tekst).
func _regel() -> int:
	for i in _gehoord.size(): if _gehoord[i].has(false): return i
	return _gehoord.size() - 1

func zeg_voor(i: int, woord: int) -> void:
	help(_kaarten[i].zin, woord)

## Hulp bij een woord, van een kaartje of uit de ballon: het wordt gespeld. Zolang luistert het oor niet; daarna gaat het verder waar het was.
func help(zin: LeesZin, woord: int) -> void:
	if doek == null or fase == "af": return
	_stil = 0.0
	_zonder = 0.0
	if fase == "luistert" and not _hulp_bij:             # de microfoon zou het voorzeggen ook horen: even dicht
		_hulp_bij = true
		_na_hulp = [true, false]
		Oor.stop()
		_komt_weg()
		_toon()
	for k in _kaarten: if k.zin != zin: k.zin.gloei = -1             # alleen het woord dat gespeld wordt licht op
	var v := zeg_woord(doek, zin, woord)
	if _hulp_bij and not v.tree_exiting.is_connected(_hervat): v.tree_exiting.connect(_hervat)
	gebeurt.emit("hulp")

## Spelt een woord, erboven. Het woord zelf licht op zolang dat er staat. Nog eens hetzelfde woord: meteen het hele woord.
static func zeg_woord(waar_: Control, zin: LeesZin, woord: int) -> Voorzeg:
	var al := Voorzeg.nu
	var v := Voorzeg.bij(waar_, zin, woord)
	if v != al: Staat.tel_hulp(zin.zin.split(" ")[woord])
	return v

## Het voorzeggen is uit. Staat er meteen een ander woord, dan wacht luister() daar weer op.
func _hervat() -> void:
	if not _hulp_bij or fase != "luistert" or not is_inside_tree(): return
	fase = "klaar"
	luister(_na_hulp[0], _na_hulp[1])

# ------------------------------------------------------------------ af

func _af(i: int, hoe: String) -> void:
	if fase == "af": return
	fase = "af"
	Oor.stop()
	_rest_bij = -1
	for z in _kaarten.size(): if not samen and z != i: _kaarten[z].zin.wacht([])       # de zin die af is veegt zelf blauw, over het geel heen
	Voorzeg.stop_nu()
	_voor = i
	_toon()
	for z: int in (range(_kaarten.size()) if samen else [i]):
		var alle := _leeg(_kaarten[z])
		alle.fill(true)
		_meld(z, alle, hoe == "getikt")
	while samen and _regel_uit < _kaarten.size(): _meld_regel()
	if hoe == "getikt": _tikhard = not _tikhard
	hard = (0.9 if _tikhard else 0.2) if hoe == "getikt" else clampf((log(maxf(_top, 0.001) / maxf(_ruis, 0.008)) - HARD_VAN) / HARD_STAP, 0.0, 1.0)
	if hoe == "getikt": _roep(_kaarten.size() - 1 if samen else i)
	if not samen: await _kaarten[i].zin.veeg(Geluid.stem_duur() / _gehoord[i].size() if hoe == "getikt" and Geluid.gewone_stem() and Geluid.praat() else 0.05)      # de woorden kleuren mee met de stem
	else: for k in _kaarten: await k.zin.veeg(0.03)
	while hoe == "getikt" and Geluid.gewone_stem() and Geluid.praat() and not Hoofd.rust and is_inside_tree(): await get_tree().process_frame
	if not is_inside_tree(): return
	gebeurt.emit("goed")
	Geluid.speel("goed")
	if not Hoofd.rust:
		for j in _kaarten.size():
			if not samen and j != i: continue
			_kaarten[j].zin.golf()
		var om: Control = kaarten if samen else _kaarten[i]
		if doek != null: Feest.bij(doek, Rect2(om.global_position - doek.global_position, om.size))
		await get_tree().create_timer(0.95).timeout
		if not is_inside_tree(): return
	af.emit(i, hoe)

## Een getikte zin: niemand leest hem voor, dat deed het kind zelf. Zijn eigen dier laat wel zijn geluid horen: een vraag klinkt als een vraag.
## Met de gewone stem klinkt het kaartje zelf. Een bord niet: dan kwam na al die regels alleen de laatste nog eens.
func _roep(i: int) -> void:
	if i >= stemmen.size() or samen and Geluid.gewone_stem() or not Geluid.stem(str(stemmen[i])): Geluid.dier("speler", "blij", _gehoord[i].size())

## Per regel van een tekst hoe hij gegaan is.
func hoe_per_regel(hoe: String) -> Array:
	return _gehoord.map(func(a: Array) -> String: return "gelezen" if hoe != "getikt" and LeesRegels.genoeg(a) else hoe)

func _zet(naam: String) -> void:
	fase = naam
	if naam != "luistert":
		_komt_weg()
		_voor = -1
		for k in _kaarten: k.zin.gloei = -1
		if naam == "tikken" and _mis < 2 or naam == "slaapt": gebeurt.emit(naam)
	_toon()

func _toon() -> void:
	var een := samen or _kaarten.size() == 1
	var luistert := fase == "luistert"
	var hoort := luistert and Oor.nu == "luistert"
	var woord := _hoort_kaartje()
	match fase:
		"slaapt": _kop.text = "Even wachten. Komma wordt wakker."
		"klaar":
			if _wil_tik: _kop.text = "Tik eerst op de knop."
			else: _kop.text = KOPPEN[kop][0] if kop != "" else ("Lees het hardop voor." if samen else "Lees de zin hardop voor.") if een else "Kies een zin en lees hem voor."
		"luistert":
			if _hulp_bij: _kop.text = "Luister maar."
			elif not hoort and (Oor.nu == "vraagt" or _opent > OPEN_KOP): _kop.text = "Even wachten."
			elif woord and (een or _voor >= 0): _kop.text = "Komma luistert naar jou."
			else: _kop.text = KOPPEN[kop][0] if kop != "" else ("Nu jouw zin. Komma luistert." if _geknikt and not samen else "Lees maar. Komma luistert.") if een else "Kies een zin en lees hem voor."
		"tikken":
			if waarom == "wijs": _kop.text = "Welke zin las je? Tik erop."
			elif kop != "": _kop.text = KOPPEN[kop][1]
			elif per_woord and not loopt_door: _kop.text = "Lees en tik. Een tik is een woord." if een else "Kies een zin. Een tik is een woord."
			elif samen: _kop.text = "Lees een regel en tik erop."
			else: _kop.text = "Lees de zin en tik erop." if een else "Kies een zin en tik erop."
		_: _kop.text = ""
	var slaapt := fase == "slaapt" or fase == "tikken" and waarom == "slaapt"
	_lees.visible = fase == "klaar"
	_klaar.visible = hoort and (woord or _in_ronde >= KLAAR_NA)       # pas als er iets van een kaartje te horen was: hij staat waar net Verder stond
	_hoorniet.visible = hoort_niet()
	_meter.visible = hoort or slaapt
	_meter.vol = Oor.voortgang if slaapt else -1.0
	for i in _kaarten.size():
		var k := _kaarten[i]
		if samen:
			k.stand = "tik" if fase == "tikken" and i == _regel() else ("voor" if luistert and i == _voor else "rust")
		elif fase == "tikken": k.stand = "tik"
		elif fase == "af" or _voor >= 0: k.stand = "voor" if i == _voor else "wijkt"
		else: k.stand = "voor" if luistert and een else "rust"

func teksten() -> Array:
	return _kaarten.map(func(k: LeesKaart) -> String: return k.zin.zin)

func stand() -> Dictionary:
	return {"fase": fase, "waarom": waarom if fase in ["tikken", "wacht"] else "", "pogingen": pogingen, "zinnen": teksten(), "raak": _kaarten.map(func(k: LeesKaart) -> Array: return k.zin.raak()),
		"voor": _voor, "gloei": _kaarten.map(func(k: LeesKaart) -> int: return k.zin.gloei),
		"komt": _kaarten.map(func(k: LeesKaart) -> Array: return k.zin.wachtend()), "kop": _kop.text, "per_woord": per_woord, "samen": samen, "mee": _ballon.raak() if is_instance_valid(_ballon) else []}

## zin1, zin2, zin3: waar nu een zin aan te tikken is. woord<zin>_<nr>, vanaf 1: een tik spelt het woord.
func vlakken(van: Control) -> Dictionary:
	var uit := {}
	if fase == "tikken":
		for i in _kaarten.size():
			if samen and i != _regel(): continue
			uit["zin%d" % (i + 1)] = Rect2(_kaarten[i].global_position - van.global_position, _kaarten[i].size)
	elif fase in ["slaapt", "klaar", "luistert"]:
		for i in _kaarten.size():
			for j in _gehoord[i].size():
				var r := _kaarten[i].zin.woord_vlak(j)
				uit["woord%d_%d" % [i + 1, j + 1]] = Rect2(r.position - van.global_position, r.size)
	return uit
