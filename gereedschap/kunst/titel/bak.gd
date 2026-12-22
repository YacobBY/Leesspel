# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Zie bak.sh.
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const Bak := preload("res://kern/bak.gd")

func _initialize() -> void:
	var uit := OS.get_cmdline_user_args()[0]
	var t := Time.get_ticks_msec()
	var dal = _bouw("res://titel/dal.gd")
	Teken.bewaar(dal[1], uit + "/titel/dal.png")
	Teken.bewaar(_bouw("res://titel/dal.gd", true)[1], uit + "/intro/nacht.png")
	var heuvel = _bouw("res://titel/heuvel.gd")
	Teken.bewaar(heuvel[1], uit + "/titel/heuvel.png")
	Teken.bewaar(load("res://titel/wacht.gd").vel(heuvel[1]), uit + "/wacht.png")
	var at := Teken.atlas(dal[0].platen)
	Teken.bewaar(at[0], uit + "/titel/dingen.png")
	Bak._schrijf(uit + "/titel/dingen.json", {"oorsprong": [dal[0].o.x, dal[0].o.y], "dingen": dal[0].dingen, "platen": at[1]})
	at = Teken.atlas(load("res://titel/film.gd").platen(), 256)
	Teken.bewaar(at[0], uit + "/intro/film.png")
	Bak._schrijf(uit + "/intro/film.json", {"platen": at[1]})
	var feest = _bouw("res://titel/feest.gd")
	at = Teken.atlas(feest[0].platen, 256)
	Teken.bewaar(at[0], uit + "/einde/feest.png")
	Bak._schrijf(uit + "/einde/feest.json", {"platen": at[1]})
	Bouw.sluit()
	print("KLAAR in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	quit(0)

func _process(_d: float) -> bool: return true

func _bouw(pad: String, avond := false) -> Array:
	var p = load(pad).new()
	p.avond = avond
	p.id = "titel"
	p.map = "res://titel"
	p.bouw()
	var img: Image = p.maak_af()
	for m in p.meldingen: print("MELDING %s: %s" % [pad, m])
	return [p, img]
