# SPDX-License-Identifier: GPL-3.0-or-later
class_name Meelezer
extends RefCounted
## Het kind leest wat het dier zegt vaak hardop, en dan pas zijn eigen kaartje. Het oor krijgt de ballon daarom als extra, laatste zin mee. Dit stuk
## houdt bij wat het daarvan hoorde, en welke woorden dan nog iets over een kaartje zeggen. LeesRonde gebruikt het; de klok en het beeld zitten daar.
##
## Het oor kent alle teksten tegelijk, en hoort geen verschil tussen "Oma Dons" in de ballon en op een kaartje. Dus:
##  - een kaartje begint pas te tellen bij een woord dat NIET in de ballon staat (`telt`);
##  - las het kind de ballon, dan kiezen we alleen op die eigen woorden, en het moeten er twee zijn die er NA de ballon bij kwamen (`mag`). Terwijl
##    het kind de ballon leest verhoort het oor zich weleens in een woord van een kaartje.
##  - of het kind de ballon hardop las (`leest`) blijkt uit hoeveel er van te horen was. Een los woord zegt niets: dat hoort het oor ook in een heel andere zin.
##    Echte kinderen: de ballon gelezen, 131 van 138 keer ja; een andere zin gelezen, 1 van 134 keer.
## `nu` = in deze beurt, `al` = in alle beurten met deze ballon.
##
## Nagerekend in node met het echte oor (22 december 2026), op 171 paren zinnen van echte kinderen: de ene als ballon, de andere als kaartje tussen
## twee vreemde. Ballon en kaartje achter elkaar: 91 % meteen goed, 0 verkeerd, 4 tot 6 % "nog een keer?" (zonder SLOT en zonder `mag`: 69 tot 85 %,
## en 9 tot 16 %). Alleen de ballon: 99 % niets. De zinnen van aflevering 1 met de ingesproken stemmen: 65 van 65 goed.

## Komt voor het oor achter de ballon: een woord dat niemand zegt. Zonder dat is de zin "af" zodra het kind de ballon uit heeft; het oor sluit dan de
## beurt, en is een halve tel doof terwijl het kind zo doorleest naar zijn kaartje.
const SLOT := "qqq"
const VANAF := 2                 ## een ballon met minder woorden luistert niet mee
const LAS := 2                   ## zoveel eigen woorden van de ballon: het kind las hem
const ZEKER := 3                 ## zoveel eigen woorden van een kaartje: dat is geen verhoren meer, ook niet als er nog een ballonwoord bij komt

var tekst := ""                  ## wat er in de ballon staat; "" = niets
var aan := false                 ## luistert de ballon in deze beurt mee?
var _was := 0                    ## zover was het kind in de ballon toen deze beurt begon
var al: Array = []
var nu: Array = []

var _eigen: Array = []           ## per woord van de ballon: staat het op geen enkel kaartje?
var _gedeeld: Array[Array] = []  ## per kaartje, per woord: staat het ook in de ballon?
var _basis: Array = []           ## per kaartje: zoveel eigen woorden waren er al toen er het laatst een woord van de ballon bij kwam

static func _leeg(n: int, waarde: Variant = false) -> Array:
	var a := []
	a.resize(n)
	a.fill(waarde)
	return a

## Er staat iets anders in de ballon.
func zet(tekst_: String) -> void:
	tekst = tekst_
	aan = false
	al = _leeg(woorden())
	nu = _leeg(woorden())
	_was = 0

func woorden() -> int:
	return tekst.split(" ").size() if tekst != "" else 0

## Een nieuwe beurt met deze kaartjes. Geeft de zin voor het oor, of "" als de ballon niet mee kan doen. `verder` = de beurt gaat door.
func begin(kaartjes: Array, verder := false) -> String:
	aan = woorden() >= VANAF
	if not verder or nu.size() != al.size(): nu = _leeg(al.size())
	if not verder: _was = al.rfind(true) + 1
	if not verder or _basis.size() != kaartjes.size(): _basis = _leeg(kaartjes.size(), 0)
	_eigen.clear()
	_gedeeld.clear()
	var ballon := tekst.split(" ")
	for b in ballon: _eigen.append(Voorzeg.kaal(b) != "")
	for k: String in kaartjes:
		var rij := []
		for w in k.split(" "):
			var staat := Voorzeg.kaal(w) == ""       # een los streepje leest niemand
			if not staat:
				for j in ballon.size():
					if not LeesRegels.lijkt(w, ballon[j]): continue
					staat = true
					_eigen[j] = false
			rij.append(staat)
		_gedeeld.append(rij)
	return tekst + " " + SLOT if aan else ""

## Wat het oor van de ballon hoort; `kaartjes` = wat er van de kaartjes al gehoord is. true = er kwam een woord bij.
func neem(raak: Array, kaartjes: Array) -> bool:
	var nieuw := false
	for j in mini(raak.size(), nu.size()):
		if not raak[j] or nu[j]: continue
		nu[j] = true
		al[j] = true
		nieuw = true
	if nieuw:
		for i in kaartjes.size():
			var n := _tel(kaartjes[i], _gedeeld[i])
			if n < ZEKER and n < _gedeeld[i].count(false): _basis[i] = n
	return nieuw

static func _tel(raak: Array, gedeeld: Array) -> int:
	var n := 0
	for j in mini(raak.size(), gedeeld.size()): if raak[j] and not gedeeld[j]: n += 1
	return n

## Las het kind (een stuk van) de ballon? Alleen woorden die op geen kaartje staan zeggen dat.
func las(alles := false) -> bool:
	if not alles and not aan: return false
	var raak := al if alles else nu
	var n := 0
	for j in mini(raak.size(), _eigen.size()): if raak[j] and _eigen[j]: n += 1
	return n >= LAS

## Leest het kind in deze beurt de ballon hardop? Dan hoort het oor er minstens de helft van, van waar het was tot waar het nu is.
func leest() -> bool:
	var n := nu.count(true)
	return aan and n >= mini(LAS, woorden() - 1) and 2 * n >= nu.rfind(true) + 1 - mini(_was, nu.find(true))

## Is het kind aan het eind van de ballon?
func uit() -> bool:
	return al.slice(-2).has(true)

## Zoveel woorden van de ballon komen er nog na het laatste dat het oor hoorde.
func rest() -> int:
	return woorden() - 1 - al.rfind(true)

## Tellen de woorden die er van kaartje i gehoord zijn? Heeft het geen enkel eigen woord, dan alleen als het helemaal klonk en de ballon niet.
func telt(i: int, raak: Array) -> bool:
	if not aan or _tel(raak, _gedeeld[i]) > 0: return true
	return not _gedeeld[i].has(false) and not raak.has(false) and not LeesRegels.genoeg(nu)

## Hoeveel eigen woorden van kaartje i kwamen er na de ballon bij?
func na(i: int, raak: Array) -> int:
	return _tel(raak, _gedeeld[i]) - int(_basis[i]) if aan else 0

## Mag kaartje i de keus zijn, met deze woorden uit deze beurt?
func mag(i: int, raak: Array) -> bool:
	return not aan or not las() or not _gedeeld[i].has(false) or na(i, raak) >= mini(2, _gedeeld[i].count(false))

## Per kaartje de woorden waarop we kiezen.
func rijen(van: Array, alles := false) -> Array:
	if _gedeeld.size() != van.size() or not las(alles): return van
	var uit_ := []
	for i in van.size():
		var eigen := []
		for j in van[i].size(): if not _gedeeld[i][j]: eigen.append(van[i][j])
		uit_.append(van[i] if eigen.is_empty() else eigen)
	return uit_

## Welk kaartje was het? `oor` = wat het oor er zelf van vond. Met `alles` tellen eerdere beurten mee. -1 = niet te zeggen.
func keuze(van: Array, oor := -1, alles := false) -> int:
	var r := rijen(van, alles)
	var k := LeesRegels.keuze({"keuze": oor, "zinnen": r.map(func(a: Array) -> Dictionary: return {"raak": a})})
	if k < 0 or not las(alles): return k
	if r[k].count(true) < mini(2, r[k].size()) or not alles and not mag(k, van[k]): return -1
	return k
