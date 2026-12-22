# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Wat bewoners op hebben, en wat ze doen als je het zegt.

const Dracht := preload("res://schermen/wereld/dracht.gd")
const LIJST: Array[String] = ["pet", "kroon", "mus", "broek", "kleed", "slaapmuts", "tulp", "eend"]
const B := {"plek": "markt", "speler": "hond@speler", "maatje": "muis@komma", "dieren": [{"id": "knol", "plaat": "konijn@knol", "staplek": "gast"}]}

func test_alles_is_er_en_elke_kop_is_opgemeten() -> void:
	for s in LIJST: waar(Dracht.is_er(s), s)
	waar(not Dracht.is_er("theepot_met_oren"), "en wat er niet is, is er niet")
	var kop: Dictionary = Platen._json("res://beeld/dal_dracht.json")["kop"]
	for f: String in DirAccess.get_files_at("res://beeld/dieren"):
		if not f.ends_with(".json") or f.contains("@speler") or f.contains("@komma"): continue
		var wie := f.get_basename()
		var pl: Dictionary = Platen._json("res://beeld/dieren/" + f)["platen"]
		if wie in ["egel", "muis"]: continue
		waar(kop.has(wie), "%s is opgemeten (gereedschap/spel/dracht.py)" % wie)
		for h: String in kop.get(wie, {}): for k in [0, 3]:
			var n := "%s/%s/%d" % [wie, h, k]
			if not pl.has(n): continue
			var q: Dictionary = pl[n]
			waar(Rect2(q["dx"], q["dy"], q["b"], q["h"]).grow(2.0).has_point(Vector2(kop[wie][h][k * 2], kop[wie][h][k * 2 + 1])), "%s: de kop zit in zijn plaat" % n)

func test_op_en_af() -> void:
	var h := await hoofd()
	await h.ga("wereld", B.merged({"dracht": {"knol": "pet"}}))
	var w := h.scherm
	gelijk(w.dier("knol").dracht(), "pet", "bij het binnenkomen")
	waar(w.dier("knol")._dracht[0].texture != null, "met een plaatje")
	w.zet_tijd({"jaar": "", "licht": "avond"})
	waar(w.dier("knol")._dracht[0].material != null, "en 's avonds in hetzelfde licht")
	w.draag("knol", "")
	gelijk(w.dier("knol").dracht(), "", "af")
	w.draag("niemand", "pet")
	w.draag("knol", "kroon")
	gelijk(w.dier("knol").dracht(), "kroon", "iets anders op")
	ruim_op()

func test_elke_opdracht_eindigt_waar_hij_begon() -> void:
	var h := await hoofd()
	await h.ga("wereld", B)
	var w := h.scherm
	var n: Node2D = w.dier("knol")
	var hier: Vector2 = n.voxel
	var kijkt: int = n.kijkt
	for o: String in ["spring", "buk", "buig", "om", "zit", "val"]: await w.opdracht("knol", o)
	gelijk(n.voxel, hier, "met Hoofd.rust")
	Hoofd.rust = false
	Engine.time_scale = 12.0
	for o: String in ["spring", "buk", "buig", "om", "zit", "val"]: for klein: bool in [false, true]:
		await w.opdracht("knol", o, klein)
		gelijk([n.voxel, n.kijkt, n.lijf().position, n._druk], [hier, kijkt, Vector2.ZERO, false], "%s, klein: %s" % [o, klein])
	await w.opdracht("niemand", "spring")
	n.zet_op("pet+pan")
	n.zet_droom("droom_sok")
	await beelden(2)
	gelijk([n.dracht(), n.slaapt(), n.houding], ["pet+pan", true, "knipper"], "hij slaapt, met een pet en een pan op")
	n.zet_droom("")
	gelijk([n.slaapt(), n.houding], [false, ""], "en is weer wakker")
	Engine.time_scale = 1.0
	ruim_op()
