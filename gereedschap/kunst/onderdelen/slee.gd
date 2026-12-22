# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de slee, de speelvorm van aflevering 3 (spel/schermen/slee). Gemaakt door de bouwer van de SPEELVORM, met de map kunst/slee/.
##   slee_lucht.png       drie luchten van 405 x 330 naast elkaar: grijs (herfst), avond, winterdag
##   slee_dal.png         het dal heel ver weg, 640 x 170, drie onder elkaar: herfst, winter in de avond, winter overdag
##   slee_helling.png     de helling, recht getekend (het spel legt haar kolom voor kolom schuin): sneeuw, overgang, rijp; 256 x 340 elk, naast elkaar
##   slee_voet.png        de voet van de berg: drie rijen dennen in de mist, 256 x 64 elk, voor de drie luchten naast elkaar; loopt rond
##   slee.png + .json     alles wat los is (spullen.gd, mee.gd, eindes.gd)
##   plakboek_slee        acht vakjes van 40 x 30, een per einde: die blijven in het plakboek, dus in een eigen blaadje
## Een deel opnieuw bakken: SLEE=lagen of SLEE=los  ./bak.sh slee
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var wat := OS.get_environment("SLEE")
	if wat in ["", "lagen"]:
		var l = load("res://slee/lagen.gd")
		Teken.bewaar(l.luchten(), uit + "/slee_lucht.png")
		Teken.bewaar(l.dalen(), uit + "/slee_dal.png")
		Teken.bewaar(l.hellingen(), uit + "/slee_helling.png")
		Teken.bewaar(l.voeten(), uit + "/slee_voet.png")
	if wat in ["", "los"]:
		var platen := {}
		for f: String in ["spullen", "mee", "eindes"]:
			if FileAccess.file_exists("res://slee/%s.gd" % f): platen.merge(load("res://slee/%s.gd" % f).platen())
		var vakjes := {}
		for n: String in platen.keys(): if n.begins_with("vakje/"):
			vakjes[n.trim_prefix("vakje/")] = platen[n]
			platen.erase(n)
		for q: Array in [["slee", platen, 1024], ["plakboek_slee", vakjes, 170]]:
			var at := Teken.atlas(q[1], q[2])
			Teken.bewaar(at[0], uit + "/%s.png" % q[0])
			load("res://kern/bak.gd")._schrijf(uit + "/%s.json" % q[0], {"platen": at[1]})
