# SPDX-License-Identifier: GPL-3.0-or-later
class_name Scherm
extends Control
## De basis van elk scherm en elk blad. Een nieuw scherm is een map schermen/<naam>/ met <naam>.tscn; meer hoeft niet, er is
## geen lijst. Wisselen: `Hoofd.nu.ga("kaart", {...})`. Een blad eroverheen: `var u = await Hoofd.nu.vraag("lezen", {...})`.

## Een blad is klaar; Hoofd haalt het weg en geeft `uitkomst` aan wie erom vroeg.
signal klaar(uitkomst: Dictionary)

## Wat het scherm te weten krijgt. Wordt geroepen als het in de boom hangt, met zijn eigen maat.
func begin(_gegevens: Dictionary) -> void:
	pass

## De terugknop van de telefoon. true = afgehandeld.
func terug() -> bool:
	return false

## Wat er nu te zien is, voor speel.js en tests. De namen komen los in de stand van het spel.
func stand() -> Dictionary:
	return {}

## Tikvlakken die geen Button zijn: naam -> Rect2 in de coordinaten van dit scherm. Buttons vindt Hoofd zelf, op hun `name`; ook wat in de groep
## "tikbaar" zit.
func vlakken() -> Dictionary:
	return {}

## Waar dit scherm ligt als het toestel op zijn kant ligt en het spel een opengeslagen boek is (Hoofd.boek): "links" (de plaat, 3 bij 4), "rechts" (de
## bladzij om te lezen, zo breed als een telefoon), "midden" (een staande bladzij in het midden) of "heel" (alles, dan legt het zich zelf op Hoofd.links en
## Hoofd.rechts). "" = een blad rechts naast de plaat, een scherm in het midden. `size` is altijd die bladzij, dus wie staand klopt, klopt ook hier.
func bladzij() -> String:
	return ""

## Een tik naast dit blad, in het boek op de plaat of op de tafel. In de maat van dit blad.
func naast(_e: InputEvent) -> void:
	pass

## Het deel zonder cameragat en veegbalk. Achtergronden lopen door tot de rand; tekst en knoppen blijven hierbinnen.
func veilig() -> Rect2:
	var r := Hoofd.randen
	return Rect2(r[0], r[1], size.x - r[0] - r[2], size.y - r[1] - r[3])

# ------------------------------------------------------------------ telefoon of tablet

## Zo breed is een scherm waar meer op past: een tablet rechtop is 480, 540 of 600 eenheden breed (web/shell.html), een telefoon 360 tot 410.
const TABLET := 470.0
## Een telefoon laat van 360 eenheden 336 over; dat is ook hier de gewone breedte van een vel.
const SMAL := 336.0

func ruim() -> bool:
	return size.x >= TABLET

## Hoe breed iets wordt dat op een telefoon `smal` breed is: op een tablet groeit het mee, tot een regel zo'n 40 letters lang is.
func vel(smal := SMAL) -> float:
	return smal if not ruim() else roundf(smal / SMAL * minf(size.x - 48.0, 500.0))

## De grootste vergroting tot `tot` waarbij een kunstpixel van `px` eenheden op het scherm weer een heel aantal pixels is; nooit onder 1.
func heel(tot: float, px := PixelVak.PX) -> float:
	var s := px * maxf(0.01, get_viewport().get_screen_transform().get_scale().x)
	return maxf(1.0, floorf(tot * s + 0.02) / s)
