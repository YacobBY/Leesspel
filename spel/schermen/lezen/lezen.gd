# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/gesprek/gesprek.gd"
## De voorleesronde: 1 tot 3 zinnen, het kind leest er een voor, met een vraag van een dier erboven.
##   begin({"zinnen": ["Ik wil koek.", ...], "vraag": "Wat wil je?", "wie": "vos", "gevoel": "blij", "stem": "vos_3",
##          "ids": [stem-id per zin], "grijs": [al eens gevraagd, per zin], "vanzelf": true})
##   klaar({"keuze": 0, "hoe": "gelezen" | "getikt" | "vanzelf"})        {"weg": true, "keuze": -1} als het kind weggaat
## `vanzelf` false = altijd eerst de knop "Lees voor". Hoe het luisteren, de hulp en het vergeven gaat staat in ronde.gd.

var _vanzelf := true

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
	super._lees_in({"zeg": zeg, "kies": kies, "met": g.get("wie", ""), "figuren": g.get("figuren", {})})

func _maak_ronde() -> void:
	super._maak_ronde()
	ronde.vanzelf = _vanzelf
