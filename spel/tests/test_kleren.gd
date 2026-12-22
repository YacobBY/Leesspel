# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Kleren: wat je hebt en draagt, hoe het op het dier komt, en de kast.
const Dier := preload("res://schermen/wereld/dier.gd")
const DIEREN := ["hond", "poes", "konijn", "vos"]

func _schoon() -> void:
	Staat.boek.erase("kleren")
	Kleren.vergeet()

func test_de_lijst_klopt_met_wat_er_gebakken_is() -> void:
	var alle := Kleren.alles()
	waar(alle.size() >= 40, "genoeg kleren: %d" % alle.size())
	var grap := 0
	for id: String in alle:
		var s: Dictionary = alle[id]
		waar(s["soort"] in Kleren.SOORTEN and s["naam"] != "" and s["kleuren"].size() > 0, id)
		grap += int(s["grap"])
		waar(Kleren.icoon(id) != null and Kleren.icoon(id).get_size() == Vector2(32, 32), id + ": een plaatje voor de kast")
		for d: String in (DIEREN if "speler" in s["voor"] else []) + (["muis", "portret"] if "komma" in s["voor"] else []):
			var v := Kleren._vel(id, d)
			waar(not v.is_empty(), "%s op %s" % [id, d])
			if v.is_empty() or d == "portret": continue
			var bloot := Kleren._vel("bloot/" + d, "")
			for h: String in bloot["platen"]: waar(v["platen"].has(h), "%s op %s: houding %s" % [id, d, h])
			var zicht: int = v["platen"].values().reduce(func(n: int, r: Array) -> int: return n + r.filter(func(q: Variant) -> bool: return q is Array).size(), 0)
			waar(zicht >= bloot["platen"].size(), "%s op %s is in minstens een kwart van de platen te zien: %d" % [id, d, zicht])
		Kleren.vergeet()
	waar(grap >= 5, "een handvol grappen: %d" % grap)
	for w: String in Kleren.BEGIN: for s: String in Kleren.BEGIN[w]: waar(Kleren.past(w, Kleren.BEGIN[w][s]) and Kleren.stuk(Kleren.BEGIN[w][s])["soort"] == s, "%s begint met %s" % [w, s])

func test_geven_dragen_en_bewaren() -> void:
	_schoon()
	var hoorde: Array[String] = []
	var luister := func(w: String) -> void: hoorde.append(w)
	Kleren.nu.veranderd.connect(luister)
	gelijk(Kleren.draagt("speler"), Kleren.BEGIN["speler"], "je begint met je halsdoek en je tas")
	waar(Kleren.heeft("halsdoek") and not Kleren.heeft("toverhoed"), "de rest moet je nog krijgen")
	waar(Kleren.geef("toverhoed") and not Kleren.geef("toverhoed"), "een keer nieuw")
	waar(Kleren.draag("speler", "hoofd", "toverhoed/blauw"), "aan")
	waar(not Kleren.draag("speler", "rug", "toverhoed") and not Kleren.draag("speler", "rug", "knapzak") and not Kleren.draag("bol", "hoofd", "toverhoed"), "wat niet past blijft uit")
	gelijk(hoorde, ["", "speler"], "het signaal")
	waar(Kleren.draag("speler", "hals", "halsdoek/blauw"), "zijn eigen kleur erbij gezegd")
	gelijk(Kleren.draagt("speler")["hals"], "halsdoek", "de gewone kleur staat er nooit bij")
	gelijk(hoorde, ["", "speler"], "en er veranderde dus niets")
	waar(Kleren.draag("speler", "hals", ""), "de halsdoek kan uit")
	waar(Kleren.draagt("speler") == {"rug": "reistas", "hoofd": "toverhoed/blauw"}, "wat je draagt")
	gelijk(Kleren.draagt("komma"), Kleren.BEGIN["komma"], "Komma hield zijn eigen spullen")
	gelijk([Kleren.laatst("speler", "toverhoed"), Kleren.laatst("komma", "toverhoed"), Kleren.laatst("speler", "sjaal/rood")], ["toverhoed/blauw", "toverhoed", "sjaal"], "de kleur die hij het laatst koos")
	var tekst := Staat.als_tekst()
	_schoon()
	Staat.uit_tekst(tekst)
	waar(Kleren.draagt("speler") == {"rug": "reistas", "hoofd": "toverhoed/blauw"}, "bewaard")
	waar(Kleren.heeft("toverhoed"), "ook in de kast")
	Staat.boek["kleren"] = {"heeft": 3, "draagt": {"speler": {"hoofd": "vliegtuig", "rug": 4, "hals": "sjaal"}, "komma": "ja"}, "kleur": {"speler": 7}}
	gelijk(Kleren.draagt("speler"), {"hals": "sjaal"}, "een kapotte opslag: alleen wat klopt")
	gelijk(Kleren.draagt("komma"), Kleren.BEGIN["komma"], "en anders het gewone")
	waar(Kleren.geef("sjaal") and Kleren.draag("speler", "hoofd", "wolmuts/geel") and Kleren.laatst("speler", "wolmuts") == "wolmuts/geel", "en alles kan weer")
	Kleren.nu.veranderd.disconnect(luister)
	_schoon()

func test_het_dier_met_kleren_aan() -> void:
	_schoon()
	waar(Kleren.plaat("speler", "hond", "rust", 0).tex.atlas == Platen.dier("hond", "rust", 0, "speler").tex.atlas, "in je gewone kleren: de gewone plaat")
	for d: String in DIEREN:
		Kleren.draag("speler", "hoofd", "")
		Kleren.draag("speler", "hals", "")
		Kleren.draag("speler", "rug", "")
		var bloot := Kleren.plaat("speler", d, "rust", 0)
		waar(bloot != null, d + " kan bloot")
		Kleren.draag("speler", "hals", "halsdoek")
		Kleren.draag("speler", "rug", "reistas")
		Kleren.draag("speler", "gezicht", "bril")
		waar(Kleren.lagen("speler", d, "rust", 0).size() == 3, d + ": drie lagen")
		waar(is_same(Kleren.lagen("speler", d, "rust", 0), Kleren.lagen("speler", d, "rust", 0)), d + ": de lagen worden bewaard")
		Kleren.draag("speler", "gezicht", "")
	# halsdoek en tas als lagen geven precies het dier dat er al was
	var verschil := 0
	for d: String in DIEREN:
		for h: Array in [["rust", 0], ["loopA", 3], ["juichA", 1], ["sip", 2]]:
			var a := Kleren._stapel("bloot/" + d, d, h[0], h[1], ["reistas", "halsdoek"] if h[1] in [0, 3] else ["halsdoek", "reistas"])
			var b := Platen.dier(d, h[0], h[1], "speler")
			var ia: Image = a.tex.atlas.get_image()
			var ib: Image = (b.tex.atlas as Texture2D).get_image().get_region(Rect2i(b.tex.region))
			gelijk([a.schuif, ia.get_size()], [b.schuif, ib.get_size()], "%s %s: zelfde plek" % [d, h])
			if ia.get_size() != ib.get_size(): continue
			ib.convert(Image.FORMAT_RGBA8)
			for y in ia.get_height():
				for x in ia.get_width():
					var p := ia.get_pixel(x, y)
					var q := ib.get_pixel(x, y)
					if absf(p.a - q.a) > 0.1 or q.a > 0.0 and maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b))) > 0.12: verschil += 1
	waar(verschil < 16 * 25, "aangekleed is hetzelfde als het oude vel: %d pixels anders op zestien platen" % verschil)
	# een andere kleur is echt een andere kleur, op dezelfde plek
	Kleren.draag("speler", "hoofd", "wolmuts")
	var rood := Kleren.lagen("speler", "hond", "rust", 0)[-1]
	Kleren.draag("speler", "hoofd", "wolmuts/blauw")
	var blauw := Kleren.lagen("speler", "hond", "rust", 0)[-1]
	gelijk(rood.schuif, blauw.schuif, "zelfde muts")
	waar(rood.tex.atlas.get_image().get_data() != blauw.tex.atlas.get_image().get_data(), "andere kleur")
	waar(Kleren.icoon("wolmuts").get_image().get_data() != Kleren.icoon("wolmuts/blauw").get_image().get_data(), "ook in de kast")
	Kleren.draag("komma", "hoofd", "kroon")
	for m: Variant in [0, 1, 2, "dicht"]: gelijk(Kleren.portret("blij", m).maat(), Vector2(88, 97), "Komma op zijn portret")
	_schoon()

func test_een_dier_in_de_wereld_kleedt_zich_om() -> void:
	_schoon()
	Hoofd.rust = true
	var d: Node2D = Dier.maak(Platen.plek("markt"), "speler", "vos@speler", Vector2(101, 92), 0)
	var bol: Node2D = Dier.maak(Platen.plek("markt"), "bol", "kangoeroe@bakker", Vector2(101, 92), 0)
	var was: Texture2D = d.lijf().texture
	var bakker: Texture2D = bol.lijf().texture
	Kleren.draag("speler", "hoofd", "piraat")
	waar(d.lijf().texture != was, "meteen een hoed op")
	waar(bol.lijf().texture == bakker, "een bewoner houdt zijn eigen kleren")
	d.houding = "sip"
	waar(d.lijf().texture != null and d.vlak().size.y > 20.0, "ook in een andere houding")
	d.free()
	bol.free()
	Hoofd.rust = false
	_schoon()

func test_de_kast() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(412, 915)]:
		var h := await hoofd(maat)
		_schoon()
		for id: String in ["toverhoed", "vergiet", "kroon"]: Kleren.geef(id)
		var k := h.leg_op("kleerkast", {"speler": "poes"})
		await beelden(2)
		for w: String in ["speler", "komma"]:
			for s: String in ["hoofd", "gezicht", "hals", "rug"]:
				k.kies_soort(s)
				await beelden(2)
				past(h, "kast %s %s %s" % [w, s, maat])
				var knop: Dictionary = h.stand()["knoppen"]
				for n: String in knop: waar(knop[n][2] >= 44.0 and knop[n][3] >= 44.0, "%s is groot genoeg: %s" % [n, knop[n]])
				var vakken: Array = knop.keys().filter(func(n: String) -> bool: return n.begins_with("vak_"))
				waar(vakken.size() >= 5, "%s %s: %d vakken" % [w, s, vakken.size()])
			if w == "speler": k.find_child("wissel", true, false).pressed.emit()
			await beelden(2)
		gelijk(h.stand()["drager"], "komma", "Komma is aan de beurt")
		k.kies_soort("hoofd")
		await beelden(2)
		k.find_child("vak_wolmuts", true, false).pressed.emit()
		gelijk(Kleren.draagt("komma").get("hoofd", ""), "", "wat je niet hebt kan niet aan")
		k.find_child("vak_toverhoed", true, false).pressed.emit()
		await beelden(2)
		gelijk(Kleren.draagt("komma")["hoofd"], "toverhoed", "een tik trekt het aan")
		k.find_child("kleur_groen", true, false).pressed.emit()
		await beelden(2)
		gelijk(Kleren.draagt("komma")["hoofd"], "toverhoed/groen", "in een andere kleur")
		k.find_child("vak_toverhoed", true, false).pressed.emit()
		await beelden(2)
		waar(not Kleren.draagt("komma").has("hoofd"), "nog een tik: weer uit")
		k.find_child("vak_toverhoed", true, false).pressed.emit()
		await beelden(2)
		gelijk(Kleren.draagt("komma")["hoofd"], "toverhoed/groen", "de kast onthoudt de kleur")
		waar(k.stand()["tekst"].begins_with("Hoed van een tovenaar!"), "en zegt hoe het heet: " + k.stand()["tekst"])
		k.find_child("vak_wolmuts", true, false).pressed.emit()
		waar(k.stand()["tekst"].begins_with("Muts met een bol? ") and k.stand()["tekst"].length() > 25, "ook van wat je nog niet hebt: " + k.stand()["tekst"])
		waar(k.terug(), "en weer dicht")
		await beelden(2)
		_schoon()
		ruim_op()

## Met de grootste hoed en het breedste ding op hun rug staan de twee dieren los van elkaar, binnen het scherm, ook in een sprong.
func test_in_de_kast_is_plaats_voor_iedereen() -> void:
	Hoofd.rust = true
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(412, 915)]:
		var h := await hoofd(maat)
		for d: String in DIEREN:
			for w: String in ["speler", "komma"]:
				_schoon()
				for q: Array in [["speler", "hoofd", "bloempot"], ["speler", "rug", "vlindervleugels"], ["komma", "hoofd", "toverhoed"], ["komma", "rug", "raket"]]: Kleren.draag(q[0], q[1], q[2])
				var k := h.leg_op("kleerkast", {"speler": d, "drager": w})
				await beelden(2)
				var g: Node2D = k._pop[w]
				var a: Node2D = k._pop["komma" if w == "speler" else "speler"]
				for r in 4:
					g.kijkt = r
					g.teken()
					var v: Rect2 = g.vlak()
					waar(not v.intersects(a.vlak()), "%s %s %s: ze raken elkaar niet (%d)" % [maat, d, w, r])
					waar(v.position.x >= 0.0 and a.vlak().end.x <= maat.x and v.end.y <= k._achter.vloer, "%s %s %s: in beeld (%d) %s %s" % [maat, d, w, r, v, a.vlak()])
				waar(g.scale.x > a.scale.x, "%s %s: wie aan de beurt is staat groter" % [d, w])
				for r: int in [0, 3]:
					g.kijkt = r
					g.teken("juichA")
					waar(g.vlak().position.y - g.HOP * g.scale.x >= 0.0 and g.vlak().position.x >= 0.0, "%s %s %s: zijn hoed blijft in beeld als hij springt %s" % [maat, d, w, g.vlak()])
				k.terug()
				await beelden(2)
		_schoon()
		ruim_op()
	Hoofd.rust = false
