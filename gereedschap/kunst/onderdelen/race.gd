# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de race, een speelvorm (spel/schermen/race). Gemaakt door de bouwer van de speelvorm, met de map kunst/race/.
##   race.png + .json     alles wat los is: de lopers, wat er op de weg ligt, de vlag; in de json ook `rug`: waar de ruiter zit, per plaat
##   race_tuin.png        het pad langs de moestuin, race_strand.png het strand: de lagen van lagen.gd onder elkaar, 540 breed, en ze lopen rond
## Een deel bekijken: RACE=slakken,paard,ruiters,dingen,lagen BAK_UIT=<map> ./bak.sh race
const Teken := preload("res://kern/teken.gd")
const DELEN := ["slakken", "paard", "ruiters", "dingen"]

static func bak(uit: String) -> void:
	var wat := OS.get_environment("RACE").split(",", false)
	var platen := {}
	var rug := {}
	for f: String in DELEN:
		if not wat.is_empty() and not f in wat: continue
		var s := load("res://race/%s.gd" % f)
		platen.merge(s.platen())
		if s.has_method("rug"): rug.merge(s.rug())
	if not platen.is_empty():
		var at := Teken.atlas(platen, 1024)
		Teken.bewaar(at[0], uit + "/race.png")
		load("res://kern/bak.gd")._schrijf(uit + "/race.json", {"platen": at[1], "rug": rug})
	if wat.is_empty() or "lagen" in wat:
		var l := load("res://race/lagen.gd")
		for n: String in ["tuin", "strand"]: Teken.bewaar(l.maak(n), uit + "/race_%s.png" % n)
