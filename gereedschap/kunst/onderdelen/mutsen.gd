# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de speelvorm `mutsen` (spel/schermen/mutsen), met de map kunst/mutsen/.
##   mutsen_nacht.png   lucht en heuvels, 270 x 240; de onderrand is waar de tuin begint
##   mutsen_grond.png   de tuin in de sneeuw, 270 x 160, sluit aan alle kanten op zichzelf aan
##   mutsen.png + .json alles wat los is: spul.gd
## Een deel opnieuw bakken: MUTSEN=lagen of MUTSEN=los ./bak.sh mutsen
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var wat := OS.get_environment("MUTSEN")
	if wat in ["", "lagen"]:
		var l = load("res://mutsen/lagen.gd")
		Teken.bewaar(l.nacht(), uit + "/mutsen_nacht.png")
		Teken.bewaar(l.grond(), uit + "/mutsen_grond.png")
	if wat in ["", "los"]:
		var at := Teken.atlas(load("res://mutsen/spul.gd").platen(), 512)
		Teken.bewaar(at[0], uit + "/mutsen.png")
		load("res://kern/bak.gd")._schrijf(uit + "/mutsen.json", {"platen": at[1]})
