# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/kikkers.png + .json: het kikkerkoor en de bloempot met de helm, voor aflevering 5 en later.   bak.sh kikkers
##   <boem|hik|piep>/<stand>      kijkt naar links; met @r erachter naar rechts: boem/zit#0, boem/zit@r#0. De standen staan in kern/figuren5.gd (STANDEN)
##   bloempot#0..4                0 staat (de helm steekt eruit), 1 kijkt om, 2 komt eruit op twee pootjes, 3 en 4 loopt weg; bloempot@l#0..4 naar links
##   pot_leeg                     alleen de pot
const Fig := preload("res://kern/figuren5.gd")
const Teken := preload("res://kern/teken.gd")

static func platen() -> Dictionary:
	var uit := {}
	for wie: String in Fig.STANDEN:
		for st: String in Fig.STANDEN[wie]:
			var q := st.split("#")
			for r in [3, 0]: uit["%s/%s%s%s" % [wie, q[0], "@r" if r == 0 else "", "#" + q[1] if q.size() > 1 else ""]] = Fig.kikker5(wie, {"doet": st, "r": r})
	for k in 5:
		uit["bloempot#%d" % k] = Fig.bloempot({"beeld": k})
		uit["bloempot@l#%d" % k] = Fig.bloempot({"beeld": k, "r": 3})
	uit["pot_leeg"] = Fig.bloempot({"beeld": 5})
	return uit

static func bak(uit: String) -> void:
	var at := Teken.atlas(platen())
	Teken.bewaar(at[0], uit + "/kikkers.png")
	load("res://kern/bak.gd")._schrijf(uit + "/kikkers.json", {"platen": at[1]})
