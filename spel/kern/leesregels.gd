# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesRegels
extends RefCounted
## Wanneer is een zin goed genoeg gelezen? Vergevend: bij twijfel ja. Alleen stilte, geruis of een heel andere zin leveren
## niets op. Hier staan alle drempels bij elkaar.

const GENOEG := 0.6            ## deel van de woorden bij een zin van vijf woorden of meer
const GENOEG_KORT := 0.5       ## ... bij een zin tot en met vier woorden
const MET_EIND := 0.34         ## ... als het laatste woord gehoord is
const STIL_KLAAR := 0.7        ## s stil na genoeg woorden: dan rondt het spel zelf af
const VOORSPRONG := 0.15       ## zoveel meer dan de op een na beste zin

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

## Tijdens het luisteren: er is al genoeg gehoord en het kind is `stil_s` seconden stil. Dan mag het spel om de uitslag vragen.
static func vroeg_klaar(stand: Dictionary, stil_s: float) -> bool:
	return not bool(stand.get("praat", false)) and stil_s >= STIL_KLAAR and keuze(stand) >= 0
