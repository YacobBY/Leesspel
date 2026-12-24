# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De titel van aflevering 6: hetzelfde dal, een jaar later in de nazomer. Geen jaargetijde van kern/jaargetijde.gd (in het verhaal is het gewoon zomer, met eigen
## platen), alleen een ander kleed voor de titel: dal.gd en heuvel.gd met `nazomer`, en het gras een tikje warmer. Aangeroepen door bak.sh, na de gewone titel.
##   -> spel/jaargetijden/titel/nazomer/   dal.png, heuvel.png en dingen.png (dat past op de gewone dingen.json)
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")

func _initialize() -> void:
	var uit := OS.get_cmdline_user_args()[0]
	var gewoon = _bouw("res://titel/dal.gd", false)
	var dal = _bouw("res://titel/dal.gd", true)
	Teken.bewaar(_warm(dal.maak_af()), uit + "/dal.png")
	Teken.bewaar(_warm(_bouw("res://titel/heuvel.gd", true).maak_af()), uit + "/heuvel.png")
	var at := Teken.atlas(dal.platen)
	if JSON.stringify(at[1]) != JSON.stringify(Teken.atlas(gewoon.platen)[1]): push_error("dingen.png past niet op dingen.json van de gewone titel")
	Teken.bewaar(_warm(at[0]), uit + "/dingen.png")
	Bouw.sluit()
	print("KLAAR")
	quit(0)

func _process(_d: float) -> bool: return true

func _bouw(pad: String, nazomer: bool):
	var p = load(pad).new()
	p.id = "titel"
	p.map = "res://titel"
	p.nazomer = nazomer
	p.bouw()
	return p

## Groen dat een zomer lang zon had: een tikje naar goud. De rest blijft zoals het is.
static func _warm(img: Image) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0 or c.g <= c.r or c.g <= c.b * 1.12: continue
			var n := c.lerp(Color(c.g * 1.02, c.g * 0.96, c.b * 0.86, c.a), 0.42)
			img.set_pixel(x, y, Color(n, c.a))
	return img
