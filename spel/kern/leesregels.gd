# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesRegels
extends RefCounted
## Wanneer is een zin goed genoeg gelezen? Vergevend: bij twijfel ja. Alleen stilte, geruis of een heel andere zin leveren
## niets op. Hier staan alle drempels bij elkaar.

const GENOEG := 0.6            ## deel van de woorden bij een zin van vijf woorden of meer
const GENOEG_KORT := 0.5       ## ... bij een zin tot en met vier woorden
const MET_EIND := 0.34         ## ... als het laatste woord gehoord is
const VOORSPRONG := 0.15       ## zoveel meer dan de op een na beste zin

const LID := ["de", "het", "een", "die", "dat", "dit", "deze"]     ## zoals in oor/volg.js

static func deel(raak: Array) -> float:
	return float(raak.count(true)) / maxf(1.0, raak.size())

static func genoeg(raak: Array) -> bool:
	if raak.is_empty() or not raak.has(true): return false
	var d := deel(raak) + 0.001
	if d >= (GENOEG_KORT if raak.size() <= 4 else GENOEG): return true
	return bool(raak[-1]) and raak.count(true) >= 2 and d >= MET_EIND

## Welke zin was het? Het oor zegt het zelf (`keuze`); twijfelt het, dan kijken wij nog eens naar de woorden. -1 = echt niet te zeggen.
static func keuze(uitslag: Dictionary) -> int:
	var k := int(uitslag.get("keuze", -1))
	var zinnen: Array = uitslag.get("zinnen", [])
	if k >= 0 and k < maxi(1, zinnen.size()): return k
	var beste := -1
	var tweede := 0.0
	for i in zinnen.size():
		var d := deel(zinnen[i]["raak"])
		if beste < 0 or d > deel(zinnen[beste]["raak"]):
			if beste >= 0: tweede = deel(zinnen[beste]["raak"])
			beste = i
		else: tweede = maxf(tweede, d)
	if beste < 0 or not genoeg(zinnen[beste]["raak"]): return -1
	return beste if zinnen.size() == 1 or deel(zinnen[beste]["raak"]) - tweede >= VOORSPRONG else -1

## Klinken twee woorden zo gelijk dat het oor het ene voor het andere kan houden? Zoals `lijkt` in oor/volg.js: een letter anders vanaf vier
## letters, twee vanaf zeven, en een lidwoord moet precies kloppen. Zonder leestekens en hoofdletters; "één" is "een".
static func lijkt(a: String, b: String) -> bool:
	a = Voorzeg.kaal(a).replace("é", "e")
	b = Voorzeg.kaal(b).replace("é", "e")
	if a == b: return true
	var lang := maxi(a.length(), b.length())
	var mag := 2 if lang >= 7 else 1 if lang >= 4 and a not in LID and b not in LID else 0
	return mag > 0 and absi(a.length() - b.length()) <= mag and _afstand(a, b) <= mag

static func _afstand(a: String, b: String) -> int:
	var rij := range(b.length() + 1)
	for i in a.length():
		var nu := [i + 1]
		for j in b.length(): nu.append(mini(mini(rij[j + 1], nu[j]) + 1, rij[j] + (0 if a[i] == b[j] else 1)))
		rij = nu
	return rij[-1]
