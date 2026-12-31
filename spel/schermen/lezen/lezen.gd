# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/gesprek/gesprek.gd"
## De voorleesronde: 1 tot 3 zinnen, het kind leest er een voor, met een vraag van een dier erboven.
##   begin({"zinnen": ["Ik wil koek.", ...], "vraag": "Wat wil je?", "wie": "vos", "gevoel": "blij", "stem": "vos_3",
##          "ids": [stem-id per zin], "grijs": [al eens gevraagd, per zin], "vanzelf": true, "geduld": true, "kop": "t_kop", "licht": true})
##   klaar({"keuze": 0, "hoe": "gelezen" | "getikt" | "vanzelf"})        {"weg": true, "keuze": -1} als het kind weggaat
## `vanzelf` false = altijd eerst de knop "Ik lees voor". `geduld` false = niet op het oor wachten: laadt het nog, dan mag de zin meteen getikt (alleen als
## Oor.tikken_mag aan staat; anders wacht de ronde gewoon).
## `licht`: geen schaduw over wat erachter staat. `kop`: een van LeesRonde.KOPPEN; dan is het de naam van het verhaal, over het slot van de film.
## Boven staat daar het naambord: het vel is zo laag als het kan, en er is geen kruisje.
## Hoe het luisteren, de hulp en het vergeven gaat staat in ronde.gd.

var _vanzelf := true
var _geduld := true
var _kop := ""

func _lees_in(g: Dictionary) -> void:
	var zeg := []
	if str(g.get("vraag", "")) != "": zeg = [[str(g.get("stem", "")), str(g.get("wie", "")), str(g.get("gevoel", "neutraal")), str(g["vraag"])]]
	var kies := []
	var ids: Array = g.get("ids", [])
	var grijs: Array = g.get("grijs", [])
	for i in g.get("zinnen", []).size():
		var k := keus(g["zinnen"][i])
		kies.append({"zin": [str(ids[i]) if i < ids.size() else k["stem"], k["tekst"]], "gehad": k["gehad"] or (i < grijs.size() and bool(grijs[i]))})
	_vanzelf = bool(g.get("vanzelf", true))
	_geduld = bool(g.get("geduld", true))
	_kop = str(g.get("kop", ""))
	super._lees_in({"zeg": zeg, "kies": kies, "met": g.get("wie", "") if _kop == "" else "komma", "figuren": g.get("figuren", {})})

## Bij de naam van het verhaal kijkt het maatje mee, maar alleen in het boek: rechtop zijn daar de film en het naambord.
func _geen_dier() -> bool: return super() or _kop != "" and not Hoofd.boek

func _bouw() -> void:
	super()
	if _kop != "": _weg.hide()

func _op_maat() -> void:
	super()
	if _kop != "": _vel.custom_minimum_size.y = 0.0

func _maak_ronde() -> void:
	super._maak_ronde()
	ronde.vanzelf = _vanzelf
	ronde.geduld = _geduld
	ronde.kop = _kop
