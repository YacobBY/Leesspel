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
## Er gaat nooit iets fout. Eerste keer niet verstaan: `gebeurt("nog_eens")`, het dier vraagt het vriendelijk. Tweede keer: is er een
## zin (of een tekst), dan gaat het verhaal vanzelf door; zijn er meer, dan mag het kind ook tikken. Zonder oor is alles meteen te
## tikken; met je vinger langs de woorden gaan kleurt ze dan ook.

## keuze = nummer van de zin (0 bij `samen`); hoe = "gelezen", "getikt" of "vanzelf".
signal af(keuze: int, hoe: String)
## Voor wie erom heen staat: "vraagt" (de browser vraagt om de microfoon), "luistert", "nog_eens", "tik_maar", "begint" (het eerste woord is gehoord), "goed".
## "woord" (er kleurde een woord bij), "regel" (een regel van een tekst is aangetikt), "mag" (Komma vraagt eerst zelf of hij mag luisteren), "wacht" (het kind zegt al een tijd niets), "tikken" (er wordt niet geluisterd).
signal gebeurt(wat: String)

const GLOEI_NA := 5.0            ## zo lang geen nieuw woord: het volgende gloeit
const GLOEI_KIES := 8.0          ## nog geen keuze: het eerste woord van elk kaartje gloeit
const WACHT_NA := 20.0           ## nog niets gezegd: "Neem de tijd."
const HANDJE_NA := 12.0          ## zo lang in een ronde: het handje (liever tikken) komt erbij
const NIETS_NA := 3.5            ## er is gepraat, maar er was geen woord van ons bij, en nu is het stil: vraag het nog eens
const KLONK := 1.0               ## ... zo lang moet er dan geluid geweest zijn; een klap of een kuch telt niet
const ALLES_NA := 0.25           ## alle woorden gehoord: bijna meteen door
const EIND_NA := 0.7             ## genoeg gehoord en ook het laatste woord
const GENOEG_NA := 1.7           ## genoeg gehoord, en het kind is stil
const LAWAAI_NA := 3.5           ## genoeg gehoord en geen nieuw woord meer, ook al is het niet stil in de kamer
const WOORD_S := 2.5             ## luistertijd per woord, boven op MAX_VAST; wie langzaam leest krijgt ruim de tijd
const MAX_VAST := 14.0
const MAX_LANGST := 75.0
const OPEN_S := 12.0             ## de microfoon gaat niet open: dan tikken
const UITSLAG_S := 5.0           ## het oor geeft geen uitslag: dan doen we het met wat er gehoord is
const HOUD_S := 0.6              ## zo lang op een woord houden (als er getikt mag worden): voorzeggen
const VRAAG_MS := 450            ## een dubbele tik op "Lees voor" is nog geen antwoord op de vraag die er dan komt
const GAT := 2                   ## zoveel gemiste woorden tussen twee gehoorde kleuren vanzelf bij

## De vorige ronde is hardop gelezen: staat de microfoon dan nog open, dan luistert het spel de volgende keer vanzelf.
static var gewend := false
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
	"mag": [["", "", "blij", "Mag ik naar je luisteren? Het geluid blijft in dit toestel."]],
	"toestaan": [["", "", "neutraal", "Kies maar Toestaan. Dan hoor ik je."]],
	"leesvoor": [["", "", "neutraal", "Wat staat daar? Lees jij het voor?"]],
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
	var _tijd := 0.0
	func _process(delta: float) -> void:
		_tijd += delta
		queue_redraw()
	func _draw() -> void:
		var p := PixelVak.PX
		var n := clampi(int(size.x / (8.0 * p)), 5, 15)
		var x := (size.x - (n * 8 - 3) * p) * 0.5
		for i in n:
			var midden := 1.0 - absf(i - (n - 1) * 0.5) / n * 1.4
			var golf := 0.5 + 0.5 * sin(_tijd * 5.0 + i * 0.9)
			var h := (4 + roundi(midden * (golf * 3.0 + clampf(sterkte * 2.4, 0.0, 1.0) * (10.0 + 6.0 * golf)))) * p
			draw_rect(Rect2(x + i * 8 * p, (size.y - h) * 0.5, 5 * p, h), Stijl.GELEZEN)

## wacht (nog niet begonnen), klaar (wacht op "Lees voor"), mag (eerst vragen of luisteren mag), luistert, tikken, af
var fase := "wacht"
var pogingen := 0
var kaarten := VBoxContainer.new()
var samen := false
var stemmen: Array = []              ## per zin de stem-id, voor voorzeggen en voor een getikte zin
var vanzelf := true                  ## mag het luisteren zonder tik beginnen?
## Hier komt de hulp bij een woord te staan (het hele scherm).
var doek: Control

var _kaarten: Array[LeesKaart] = []
var _gehoord: Array[Array] = []      ## per zin wat het oor echt hoorde, over alle pogingen samen
var _nu: Array[Array] = []           ## ... in deze beurt
var _vraag_ms := 0                   ## toen er iets te vragen was (mag, vraagt)
var _voor := -1                      ## de zin die het kind nu leest
var _mis := 0                        ## beurten achter elkaar die niets opleverden
var _van := 0                        ## van een tekst: zoveel regels waren er al gehoord toen deze beurt begon
var _stil := 0.0                     ## s zonder geluid
var _zonder := 0.0                   ## s zonder nieuw woord
var _klonk := 0.0                    ## s geluid in deze beurt
var _ruis := 1.0
var _sprak := false
var _in_ronde := 0.0                 ## s dat het kind aan de beurt is
var _gewacht := false
var _rondt := -1.0                   ## s sinds het oor gevraagd is om af te ronden
var _opent := 0.0
var _vinger := -1
var _woord := -1
var _hou := 0.0
var _geholpen := false
var _geveegd := 0
var _hulp: Voorzeg
var _hulp_bij := false               ## het oor is even dicht voor de hulp bij een woord; daarna luistert het vanzelf verder

var _kop := Label.new()
var _knoppen := HBoxContainer.new()
var _lees := Button.new()
var _klaar := Button.new()
var _tik := Button.new()
var _ja := Button.new()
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
	for r: Array in [[_lees, "lees", "Lees voor", "mic", _tik_lees], [_klaar, "klaar", "Klaar", "vink", _tik_klaar], [_ja, "ja", "Ja hoor!", "", _zegt_ja],
			[_tik, "tikken", "", "vinger", _wil_tikken]]:
		var k: Button = r[0]
		k.name = r[1]
		k.text = r[2]
		k.custom_minimum_size.y = KNOP_HOOG
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if r[3] != "": PixelIcoon.op(k, r[3])
		k.pressed.connect(r[4])
		k.visible = false
		_knoppen.add_child(k)
	_tik.theme_type_variation = "Zacht"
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
		kaarten.add_child(k)

func _leeg(k: LeesKaart) -> Array:
	var a := []
	a.resize(k.zin.zin.split(" ").size())
	a.fill(false)
	return a

func begin() -> void:
	visible = true
	_laatste = self
	Oor.tussenstand.connect(_op_tussen)
	Oor.uitslag.connect(_op_uitslag)
	Oor.toestand.connect(_op_oor)
	Brug.stuur("wakker", {"aan": true})
	if Oor.nu in ["uit", "geen"] and Oor.reden not in ["microfoon", "pagina"]: Oor.laad()      # misschien lukt het nu wel
	_zet("klaar" if _mag_lezen() else "tikken")
	if vanzelf and gewend and Oor.microfoon_open(): luister()

func _mag_lezen() -> bool:
	return Oor.kan() and not bool(Staat.instelling("liever_tikken", false))

func _exit_tree() -> void:
	if fase == "wacht": return
	fase = "af"
	if _laatste != self: return              # het volgende blad luistert al: niet afbreken
	_laatste = null
	Oor.stop()
	Brug.stuur("wakker", {"aan": false})

# ------------------------------------------------------------------ luisteren

func _tik_lees() -> void:
	if fase not in ["klaar", "tikken"]: return
	Geluid.speel("tik")
	# Voor de browser iets vraagt, vraagt het maatje het zelf. Een keer, en niet bij het nep-oor.
	if Brug.aan() and Brug.uit_adres("oor") != "nep" and not bool(Staat.instelling("mic_gevraagd", false)):
		vraag_eerst()
		return
	luister()

func vraag_eerst() -> void:
	_zet("mag")
	gebeurt.emit("mag")

func _zegt_ja() -> void:
	if fase != "mag" or _te_vroeg(): return
	Geluid.speel("tik")
	Staat.stel_in("mic_gevraagd", true)
	fase = "klaar"
	luister()

func _te_vroeg() -> bool:
	return not Hoofd.rust and Time.get_ticks_msec() - _vraag_ms < VRAAG_MS

## Begin te luisteren. `verder` = na de hulp bij een woord: wat in deze beurt al gehoord was telt nog.
func luister(verder := false) -> void:
	if fase not in ["klaar", "tikken"]: return
	_hulp_bij = false
	var teksten := PackedStringArray()
	for k in _kaarten: teksten.append(k.zin.zin)
	if samen: teksten = PackedStringArray([" ".join(teksten)])
	var langst := 0
	for t in teksten: langst = maxi(langst, t.split(" ").size())
	if not verder:
		for i in _nu.size(): _nu[i] = _leeg(_kaarten[i])
		_voor = -1
		_sprak = false
		_klonk = 0.0
	if samen: _voor = _eerste_open()
	if not verder: _van = _regels_gehoord()
	_stil = 0.0
	_zonder = 0.0
	_ruis = 1.0
	_rondt = -1.0
	_opent = 0.0
	_vinger = -1
	fase = "luistert"
	if Oor.luister(teksten, {"maxS": minf(MAX_LANGST, MAX_VAST + WOORD_S * langst)}) > 0: _zet("luistert")
	else: _zet("tikken")

func _tik_klaar() -> void:
	Geluid.speel("tik")
	_rond_af()

func _rond_af() -> void:
	if fase != "luistert" or _rondt >= 0.0: return
	_rondt = 0.0
	Oor.klaar()

func _wil_tikken() -> void:
	if (fase == "mag" or fase == "luistert" and Oor.nu == "vraagt") and _te_vroeg(): return
	_hulp_bij = false
	fase = "tikken"          # eerst de fase: Oor.stop() meldt "klaar" en dat is dan geen afbreken
	Oor.stop()
	_zet("tikken")

func _op_tussen(s: Dictionary) -> void:
	if fase != "luistert": return
	var sterk: float = s["sterkte"]
	_meter.sterkte = sterk
	_ruis = minf(_ruis * 1.01, sterk)
	if sterk > maxf(0.05, _ruis * 3.0):
		_stil = 0.0
		_sprak = true
	if s["praat"]: _sprak = true
	_neem(s["zinnen"])

## Wat het oor nu hoort -> de woorden van onze zinnen.
func _neem(zinnen: Array) -> void:
	var per := []
	for z: Dictionary in zinnen: per.append(z["raak"])
	if samen and per.size() == 1:            # een lange zin terug naar regels
		var alles: Array = per[0]
		per = []
		var n := 0
		for g in _nu:
			per.append(alles.slice(n, n + g.size()))
			n += g.size()
	var nieuw := false
	for i in mini(per.size(), _nu.size()):
		for j in mini(per[i].size(), _nu[i].size()):
			if per[i][j] and not _nu[i][j]:
				_nu[i][j] = true
				_gehoord[i][j] = true
				nieuw = true
	if not nieuw: return
	_stil = 0.0
	_zonder = 0.0
	gebeurt.emit("begint" if not _sprak or _voor < 0 else "woord")
	_sprak = true
	if _hulp != null and is_instance_valid(_hulp): _hulp.hide()
	_kies_voor()
	_kleur()

## Welke zin leest het kind? Bij kiezen: die met minstens twee woorden en een woord voorsprong.
func _kies_voor() -> void:
	if samen: _voor = _eerste_open()
	elif _kaarten.size() == 1: _voor = 0
	else:
		var beste := 0
		for i in _nu.size(): if _nu[i].count(true) > _nu[beste].count(true): beste = i
		var tweede := 0
		for i in _nu.size(): if i != beste: tweede = maxi(tweede, _nu[i].count(true))
		var n: int = _nu[beste].count(true)
		if n > tweede and (n >= 2 or _nu[beste].size() <= 3): _voor = beste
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

func begonnen_regels() -> int:
	return _eerste_open()

func _kleur() -> void:
	for i in _kaarten.size():
		if not samen and _voor >= 0 and i != _voor: continue
		var beeld: Array = _gehoord[i].duplicate()
		var vorige := -1
		for j in beeld.size():               # een gemist woord tussen twee gehoorde kleurt gewoon mee
			if not _gehoord[i][j]: continue
			if j - vorige - 1 <= GAT and (vorige >= 0 or i == _voor): for t in range(vorige + 1, j): beeld[t] = true
			vorige = j
		if samen and i < _voor and _voor > 0: beeld.fill(true)
		if _kaarten[i].zin.kleur(beeld) > 0: _kaarten[i].zin.gloei = -1
	if _voor >= 0: for i in _kaarten.size(): if i != _voor: _kaarten[i].zin.gloei = -1

func _gelezen() -> int:
	if samen: return 0 if LeesRegels.genoeg(_plat(_gehoord)) else -1
	return LeesRegels.keuze({"keuze": -1, "zinnen": _nu.map(func(a: Array) -> Dictionary: return {"raak": a})})

static func _plat(rijen: Array[Array]) -> Array:
	var uit := []
	for r in rijen: uit.append_array(r)
	return uit

func _op_uitslag(u: Dictionary) -> void:
	if fase != "luistert": return
	_neem(u["zinnen"])
	var keuze := LeesRegels.keuze(u)
	if keuze < 0: keuze = _gelezen()
	if keuze < 0:                            # samen met wat we de vorige keer hoorden dan?
		keuze = LeesRegels.keuze({"keuze": -1, "zinnen": _gehoord.map(func(a: Array) -> Dictionary: return {"raak": a})}) if not samen else _gelezen()
	if keuze >= 0:
		_af(0 if samen else keuze, "gelezen")
		return
	if not _sprak and str(u.get("reden", "")) in ["te lang", "knop"]:      # het kind zei niets, ook als het op Klaar drukte: geen poging
		_zet("klaar")
		return
	pogingen += 1
	_mis = 1 if samen and _regels_gehoord() > _van else _mis + 1            # weer een regel verder in de tekst: dan begint het tellen opnieuw
	if _mis < 2:
		_zet("klaar")
		gebeurt.emit("nog_eens")
	elif samen or _kaarten.size() == 1: _af(0, "vanzelf")
	elif _bijna() >= 0: _af(_bijna(), "vanzelf")
	else:
		_zet("tikken")
		gebeurt.emit("tik_maar")

## Na de tweede keer: het kaartje met minstens twee gehoorde woorden, en meer dan de andere.
func _bijna() -> int:
	var tel := _gehoord.map(func(a: Array) -> int: return a.count(true))
	var m: int = tel.max()
	return tel.find(m) if m >= 2 and tel.count(m) == 1 else -1

func _op_oor(nu: String) -> void:
	match fase:
		"luistert":
			if _hulp_bij and nu != "geen": return            # wij deden het oor zelf even dicht
			if nu == "geen": _zet("tikken")
			elif nu == "klaar": _zet("klaar")            # afgebroken: de app was even weg
			else:
				if nu == "luistert":
					_stil = 0.0
					_zonder = 0.0
				elif nu == "vraagt": _vraag_ms = Time.get_ticks_msec()
				gebeurt.emit(nu)
				_toon()
		"tikken": if nu == "klaar" and _mis < 2 and _mag_lezen(): _zet("klaar")
		"klaar": if not Oor.kan(): _zet("tikken")
	if fase == "tikken": _toon()

func _process(delta: float) -> void:
	if _vinger >= 0 and _woord >= 0 and fase == "tikken" and not _geholpen:
		_hou += delta
		if _hou >= HOUD_S:
			_geholpen = true
			zeg_voor(_vinger, _woord)
	if fase in ["klaar", "luistert"]:
		_in_ronde += delta
		if _in_ronde >= HANDJE_NA and not _tik.visible: _toon()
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
			_opent += delta
			if _opent > OPEN_S:
				fase = "tikken"
				Oor.stop()
				_zet("tikken")
		return
	_stil += delta
	_zonder += delta
	if _sprak and _stil < 0.3: _klonk += delta
	var klaar_na := INF
	if _voor >= 0:
		var raak: Array = _plat(_gehoord) if samen else _nu[_voor]
		if raak.count(false) == 0: klaar_na = ALLES_NA
		elif _gelezen() >= 0: klaar_na = EIND_NA if raak[-1] else GENOEG_NA
	if _klonk >= KLONK and _stil >= NIETS_NA and not _nu.any(func(a: Array) -> bool: return a.has(true)): _rond_af()
	elif _stil >= klaar_na or (klaar_na < INF and _zonder >= LAWAAI_NA): _rond_af()
	elif _zonder >= GLOEI_NA: _gloei()
	if _zonder >= WACHT_NA and not _sprak and not _gewacht:
		_gewacht = true
		gebeurt.emit("wacht")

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

func _laat_los(i: int, erop: bool) -> void:
	if fase in ["klaar", "luistert"]:
		if erop and _woord >= 0: zeg_voor(i, _woord)
	elif fase == "tikken" and not _geholpen and (erop or LeesRegels.genoeg(_kaarten[i].zin.raak())): tik_zin(i)

## Een tik op een zin. Bij een tekst: een tik per regel, van boven naar beneden.
func tik_zin(i: int) -> void:
	if fase != "tikken": return
	if samen:
		var r := _regel()
		_kaarten[r].zin.veeg()
		_kaarten[r].zin.golf()
		if r < _kaarten.size() - 1:
			Geluid.speel("woord")
			_gehoord[r].fill(true)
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
	if fase not in ["klaar", "luistert", "tikken"] or doek == null: return
	_stil = 0.0
	_zonder = 0.0
	if _hulp != null and is_instance_valid(_hulp): _hulp.queue_free()
	var vlak := _kaarten[i].zin.woord_vlak(woord)
	vlak.position -= doek.global_position
	var tekst := _kaarten[i].zin.zin.split(" ")[woord]
	Staat.tel_hulp(tekst)
	if fase == "luistert":                   # de microfoon zou het voorzeggen ook horen: even dicht
		_hulp_bij = true
		Oor.stop()
		_toon()
	_hulp = Voorzeg.toon(doek, tekst, vlak, str(stemmen[i]) if i < stemmen.size() else "", woord)
	gebeurt.emit("hulp")
	var zin := _kaarten[i].zin               # het woord zelf licht ook op, zolang de hulp er staat
	zin.gloei = woord
	var hulp := _hulp
	_hulp.tree_exiting.connect(func() -> void:
		if is_instance_valid(zin) and zin.gloei == woord: zin.gloei = -1
		if hulp == _hulp: _hervat())

func _hervat() -> void:
	if not _hulp_bij or fase != "luistert" or not is_inside_tree(): return
	fase = "klaar"
	luister(true)

# ------------------------------------------------------------------ af

func _af(i: int, hoe: String) -> void:
	if fase == "af": return
	fase = "af"
	Oor.stop()
	if _hulp != null and is_instance_valid(_hulp): _hulp.queue_free()
	gewend = hoe == "gelezen"
	_voor = i
	_toon()
	# Een getikte zin: het maatje leest hem, als daar een stem van is; de woorden kleuren op dat tempo mee.
	if not samen and hoe == "getikt": await _kaarten[i].zin.veeg(_tempo(i))
	elif not samen: await _kaarten[i].zin.veeg()
	else: for k in _kaarten: await k.zin.veeg(0.03)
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

func _tempo(i: int) -> float:
	if i < stemmen.size() and Geluid.stem(str(stemmen[i])): return Geluid.stem_duur() / _gehoord[i].size()
	return 0.12

## Per regel van een tekst hoe hij gegaan is.
func hoe_per_regel(hoe: String) -> Array:
	return _gehoord.map(func(a: Array) -> String: return "gelezen" if hoe != "getikt" and LeesRegels.genoeg(a) else hoe)

func _zet(naam: String) -> void:
	fase = naam
	if naam == "mag": _vraag_ms = Time.get_ticks_msec()
	if naam != "luistert":
		_voor = -1
		for k in _kaarten: k.zin.gloei = -1
		if naam == "tikken" and _mis < 2: gebeurt.emit("tikken")
	_toon()

func _toon() -> void:
	var een := samen or _kaarten.size() == 1
	var luistert := fase == "luistert"
	match fase:
		"klaar": _kop.text = ("Lees het hardop voor." if samen else "Lees de zin hardop voor.") if een else "Kies een zin en lees hem voor."
		"luistert":
			_kop.text = "Luister maar." if _hulp_bij else "Even wachten." if Oor.nu != "luistert" else ("Ik luister naar je." if een or _voor >= 0 else "Kies een zin en lees hem voor.")
		"tikken":
			if samen: _kop.text = "Lees een regel en tik erop."
			else: _kop.text = "Lees de zin en tik erop." if een else "Kies een zin en tik erop."
		_: _kop.text = ""
	_lees.visible = fase == "klaar" or (fase == "tikken" and Oor.kan())
	_lees.theme_type_variation = "Zacht" if fase == "tikken" else ""
	var hoort := luistert and Oor.nu == "luistert"
	_klaar.visible = hoort and (_sprak or _in_ronde >= HANDJE_NA)      # pas als er iets te horen was: hij staat waar net Verder stond
	_ja.visible = fase == "mag"
	var los := fase == "mag" or (luistert and Oor.nu == "vraagt")      # dan is tikken een gewone keus met tekst erop
	_tik.visible = los or ((fase == "klaar" or hoort) and (pogingen > 0 or _in_ronde >= HANDJE_NA))
	_tik.text = "Liever tikken" if los else ""
	_tik.size_flags_horizontal = Control.SIZE_EXPAND_FILL if los else Control.SIZE_SHRINK_END
	_tik.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if los else HORIZONTAL_ALIGNMENT_CENTER
	_meter.visible = hoort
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
	return {"fase": fase, "pogingen": pogingen, "zinnen": teksten(), "raak": _kaarten.map(func(k: LeesKaart) -> Array: return k.zin.raak()),
		"voor": _voor, "gloei": _kaarten.map(func(k: LeesKaart) -> int: return k.zin.gloei), "kop": _kop.text}

## zin1, zin2, zin3: waar nu een zin aan te tikken is. woord<zin>_<nr>, vanaf 1: een tik daar zegt het woord voor.
func vlakken(van: Control) -> Dictionary:
	var uit := {}
	if fase == "tikken":
		for i in _kaarten.size():
			if samen and i != _regel(): continue
			uit["zin%d" % (i + 1)] = Rect2(_kaarten[i].global_position - van.global_position, _kaarten[i].size)
	elif fase in ["klaar", "luistert"]:
		for i in _kaarten.size():
			for j in _gehoord[i].size():
				var r := _kaarten[i].zin.woord_vlak(j)
				uit["woord%d_%d" % [i + 1, j + 1]] = Rect2(r.position - van.global_position, r.size)
	return uit
