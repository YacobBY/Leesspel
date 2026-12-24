# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Letters in de wind (kern/letterwind.gd): wat het spel tegen het spelletje van de pagina zegt, en dat er nooit iets op blijft wachten. Het spelletje zelf (web/letterwind.js) speelt
## gereedschap/spel/laadproef.js, in een echte browser.

const Plekje := preload("res://schermen/intro/plekje.gd")

func _letters() -> Array: return Brug.verstuurd.filter(func(b: Dictionary) -> bool: return b["soort"] == "letters")
func _zeg(b: Dictionary) -> void: Brug.bericht.emit("letters", b.merged({"soort": "letters"}))

func test_beginnen_draaien_en_ophouden() -> void:
	var h := await hoofd(Vector2i(480, 640))
	var w := Letterwind.new()
	h.add_child(w)
	await beelden(3)
	gelijk(_letters(), [], "in een proef begint het niet vanzelf")
	w.begin()
	w.begin()
	gelijk(_letters().size(), 1, "een keer")
	var v: Array = _letters()[0]["vlak"]
	gelijk([_letters()[0]["aan"], v[0], v[2], v[4]], [true, 0.0, 480.0, 396.0], "rechtop over het hele scherm, naast de knop om weg te gaan")
	await draai(Vector2i(1024, 640))
	v = _letters()[-1]["vlak"]
	gelijk([v[0], v[2], v[4]], [Hoofd.links.position.x, 480.0, 456.0], "liggend over de plaat")
	waar(v[3] > v[1] + 200.0, "en er is lucht genoeg")
	w.queue_free()
	await beelden(2)
	gelijk(_letters()[-1].get("aan"), false, "gaat de node weg, dan het spelletje ook")
	ruim_op()

func test_het_woord_mag_af() -> void:
	var h := await hoofd()
	var w := Letterwind.new()
	h.add_child(w)
	var af := []
	var tel := []
	w.woord.connect(func(n: int) -> void: tel.append(n))
	w.begin()
	await w.rond()
	gelijk([w.loopt, _letters()[-1].get("aan")], [false, false], "speelt er niemand, dan is het meteen om")
	w.begin()
	_zeg({"bezig": true})
	_zeg({"woord": "wind", "hoeveel": 1})
	waar(w.bezig(), "het kind vangt letters")
	(func() -> void:
		await w.rond()
		af.append(1)).call()
	await beelden(3)
	gelijk([af, tel, _letters()[-1].get("rond")], [[], [1], true], "dan wacht het spel")
	_zeg({"af": true})
	await beelden(2)
	gelijk([af, w.loopt], [[1], false], "tot het woord af is")
	w.begin()
	_zeg({"bezig": true})
	(func() -> void:
		await w.rond()
		af.append(2)).call()
	w.stop()
	await beelden(2)
	gelijk(af, [1, 2], "of tot iemand op Verder tikt")
	w.free()
	ruim_op()

func test_op_het_speelplekje() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	Oor.voortgang = 0.2
	var s: Scherm = await h.ga("intro", {"speler": "hond@speler", "titel": "De wind is weg!", "wacht_op_oor": true, "gezien": true})
	for i in 8:
		var k := s.find_child("overslaan", true, false) as Button
		if s.stand()["fase"] == "film" and k != null and k.is_visible_in_tree(): k.pressed.emit()
		s.call("_process", 3.0)
		await beelden(1)
	var p: Node = s.get("_plekje")
	if p == null:
		fout("er is een speelplekje")
		return
	var w: Letterwind = p.get("_wind")
	w.begin()
	_zeg({"bezig": true})
	await beelden(2)
	waar(absf(p.get("_meter").vol - 1.6) < 0.01, "de klavertjes lopen vloeiend vol: %s" % p.get("_meter").vol)
	Oor.nu = "klaar"
	Oor.toestand.emit("klaar")
	await beelden(6)
	gelijk([s.stand()["fase"], w.loopt], ["plekje", true], "het oor is er, en het woord mag eerst af")
	_zeg({"af": true})
	await beelden(4)
	waar(s.stand()["fase"] != "plekje", "daarna gaat het verder")
	ruim_op()
