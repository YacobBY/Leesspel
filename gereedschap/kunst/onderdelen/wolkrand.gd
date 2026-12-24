# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/wolkrand.png + .json (pakket afl5): de rand van de wolk van papier waar Soes en het maatje op zitten als "De wolken van Soes" op de wolk speelt
## (stof papier), in plaats van het duin. Geschilderd met de brieven van de plaat `wolk`.   bak.sh wolkrand
##   rand     270 x 300, voetpunt linksboven, net als wolken/duin: de rug ligt rond rij 26      pluim#0..1   twee bollen die voor hun poten liggen
const Papier := preload("res://plekken/wolk/papier.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")

static func bak(uit: String) -> void:
	var bollen := []
	# de rug: bollen naast elkaar, in het midden een kuiltje zodat het ding aan de lucht er vrij boven hangt
	for q: Array in [[-6, 62, 40], [276, 60, 40], [32, 56, 32], [238, 57, 31], [78, 62, 31], [196, 63, 32], [122, 68, 33], [158, 67, 32]]: bollen.append(q)
	for rij in 7:                                               # en dan steeds verder naar voren, de volgende rij
		var y := 104.0 + rij * 34.0
		var n := 6
		for i in n + rij % 2:
			bollen.append([(i - 0.5 * (rij % 2) + 0.5) * 270.0 / n + (Ruis.punt(i, rij, 3) - 0.5) * 16.0, y + (Ruis.punt(i, rij, 4) - 0.5) * 12.0, 34.0 + Ruis.punt(i, rij, 5) * 7.0])
	var img: Image = Papier.schilder(Vector2i(270, 300), bollen, {"zaad": 5, "rand": true})
	var pl := {"rand": Art.Plaat.new(img, 0, 0)}
	for k in 2:
		var p: Image = Papier.schilder(Vector2i(64, 30), [[14, 20, 12], [34, 17, 14], [51, 21, 11], [24, 25, 10], [43, 26, 9]], {"zaad": 21 + k * 7})
		var r := p.get_used_rect()
		pl["pluim#%d" % k] = Art.Plaat.new(p.get_region(r), r.position.x - 32, r.position.y - 12)
	var at := Teken.atlas(pl, 512)
	print("MELDING vel %d" % Teken.bewaar(at[0], uit + "/wolkrand.png"))
	load("res://kern/bak.gd")._schrijf(uit + "/wolkrand.json", {"platen": at[1]})
