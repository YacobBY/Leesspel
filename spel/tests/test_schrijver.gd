# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De letters, het oordeel (kern/schrijver.gd) en het tekenvlak (ui/tekenvlak.gd). De grote meting staat in tmp/plan/minigames/TEKENEN.md; hier een kleine, met
## vaste lotingen, die rood wordt als iemand het oordeel strenger of slordiger maakt.

func test_elke_letter_en_elk_cijfer_is_er() -> void:
	for t in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789":
		waar(Schrijver.kan(t), "geen streken voor " + t)
		var k := Schrijver.kader(Schrijver.streken(t))
		waar(k.position.y > -156.0 and k.end.y < 46.0 and k.position.x > -20.0 and k.end.x < 194.0, "%s staat naast de regel: %s" % [t, k])
	gelijk(Schrijver.tekens().size(), 62, "aantal")
	waar(FileAccess.get_file_as_string(Schrijver.BESTAND).length() < 8000, "het bestand blijft klein")

## De streken lopen midden door de letter die het kind leest: Andika, uit het lettertype van het spel zelf.
func test_de_vorm_is_die_van_onze_leesletter() -> void:
	var f := Stijl.LEES
	for t: String in Schrijver.tekens():
		var g := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 1024).x / 5.0                 # letterhonderdsten
		var k := Schrijver.kader(Schrijver.streken(t)).grow(TekenVlak.DIK)
		waar(k.position.x > -30.0 and k.end.x < g + 20.0, "%s is breder dan de letter: %s van %.0f" % [t, k, g])

func test_schrijfvolgorde_van_school() -> void:
	var begin := {"a": Vector2(90, -94), "t": Vector2(32, -128), "e": Vector2(26, -56), "o": Vector2(82, -86), "r": Vector2(21, -97), "s": Vector2(80, -88), "b": Vector2(23, -154)}
	for t: String in begin: waar(Schrijver.streken(t)[0][0].distance_to(begin[t]) < 3.0, "beginpunt van " + t)
	var n := {"a": 1, "b": 1, "r": 1, "t": 2, "f": 2, "i": 2, "k": 2, "E": 4, "A": 3, "4": 2, "5": 2, "8": 1}
	for t: String in n: gelijk(Schrijver.streken(t).size(), n[t], "streken van " + t)
	var o := Schrijver.streken("o")[0]
	waar(o[8].x < o[0].x, "de o gaat tegen de klok in")

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)

func test_een_kinderhand_wordt_goedgekeurd() -> void:
	var h := KinderHand.new(11)
	var goed := 0
	var van := 0
	var mis := ""
	for t: String in Schrijver.tekens(): for soort: String in ["", KinderHand.SOORTEN[van % KinderHand.SOORTEN.size()]]:
		van += 1
		if Schrijver.oordeel(t, h.teken(t, soort))["goed"]: goed += 1
		else: mis += " %s(%s)" % [t, soort]
	waar(_deel(goed, van) >= 97.0, "goede goedgekeurd: %.1f %%, niet:%s" % [_deel(goed, van), mis])

func test_wat_het_niet_is_wordt_niet_goedgekeurd() -> void:
	var h := KinderHand.new(12)
	var tekens := Schrijver.tekens()
	var fout_ := {"andere": [0, 0, ""], "half": [0, 0, ""], "krabbel": [0, 0, ""]}
	for t: String in tekens:
		var x: String = tekens[h.r.randi() % tekens.size()]
		var proeven := {"krabbel": h.krabbel()}
		if not Schrijver.zelfde(t, x) and t.is_valid_int() == x.is_valid_int(): proeven["andere"] = h.teken(x)
		if not KinderHand.HALF_IS_HEEL.contains(t): proeven["half"] = h.half(t)
		for soort: String in proeven:
			fout_[soort][1] += 1
			if Schrijver.oordeel(t, proeven[soort])["goed"]:
				fout_[soort][0] += 1
				fout_[soort][2] += t + " "
	var samen := 0
	var van := 0
	for soort: String in fout_:
		samen += fout_[soort][0]
		van += fout_[soort][1]
	waar(_deel(samen, van) <= 3.0, "foute goedgekeurd: %.1f %% %s" % [_deel(samen, van), fout_])

## Wat op school het vaakst door elkaar gaat.
func test_spiegelletters() -> void:
	var h := KinderHand.new(13)
	for paar in ["bd", "db", "pq", "qp", "69", "96", "nu", "un"]:
		var goed := 0
		for i in 8:
			waar(not Schrijver.oordeel(paar[0], h.hand(Schrijver.streken(paar[1])))["goed"], "%s voor %s" % [paar[1], paar[0]])
			goed += int(Schrijver.oordeel(paar[0], h.hand(Schrijver.streken(paar[0])))["goed"])
		waar(goed >= 7, "%s zelf: %d van 8" % [paar[0], goed])

func test_een_halve_letter_zegt_wat_er_mist() -> void:
	for t in "tEfHA":
		var l := Schrijver.streken(t)
		var weg: PackedVector2Array = l.pop_back()
		var u := Schrijver.oordeel(t, l)
		gelijk(u["soort"], "stuk", t + " zonder zijn laatste streek")
		waar(not u["mist"].is_empty() and Schrijver.kader(u["mist"]).get_center().distance_to(Schrijver.kader([weg]).get_center()) < 25.0, "%s: het goede stuk gloeit: %s" % [t, u["mist"]])
	gelijk(Schrijver.oordeel("i", [Schrijver.streken("i")[0]])["mist"].size(), 1, "de stip op de i")
	gelijk(Schrijver.oordeel("o", [])["soort"], "leeg", "niets")
	gelijk(Schrijver.oordeel("o", [PackedVector2Array([Vector2(3, 3)])])["soort"], "leeg", "een tik")

func test_getallen() -> void:
	var h := KinderHand.new(14)
	var goed := 0
	var is_ := 0
	for g in [0, 7, 9, 10, 11, 14, 21, 25, 36, 42, 48, 50, 63, 69, 77, 80, 96, 99, 3, 4]:
		var l: Array[PackedVector2Array] = []
		var x := 0.0
		for c in str(g):
			var w := h.teken(c)
			var k := Schrijver.kader(w)
			for z in w: l.append(Transform2D(0, Vector2(x, 0) - Vector2(k.position.x, k.end.y)) * z)
			x += k.size.x + 25.0
		if Schrijver.getal(l)["getal"] == g: goed += 1
		if Schrijver.is_getal(g, l): is_ += 1
		waar(not Schrijver.is_getal((g + 37) % 100, l), "%d is geen %d" % [g, (g + 37) % 100])
	waar(goed >= 19 and is_ >= 19, "van 20 getallen %d gelezen en %d goedgekeurd" % [goed, is_])
	gelijk(Schrijver.getal([])["getal"], -1, "niets is geen getal")

# ------------------------------------------------------------------ het vlak

func _vlak(t: String, hoe: String) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = Vector2(330, 400)
	_vp.add_child(v)
	v.vraag(t, hoe)
	return v

func _schrijf(v: TekenVlak, lijnen: Array) -> void:
	for l: PackedVector2Array in lijnen:
		var neer := InputEventMouseButton.new()
		neer.button_index = MOUSE_BUTTON_LEFT
		neer.pressed = true
		neer.position = v._nul + l[0] * v._schaal
		v._gui_input(neer)
		for p in l: v._sleep(v._nul + p * v._schaal)
		v._op()

func _klaar(v: TekenVlak) -> void:
	waar(not v._knoppen["klaar"].disabled and v._knoppen["klaar"].visible, "er staat iets, dus Klaar mag")
	v._knoppen["klaar"].pressed.emit()
	_wacht(v, 2.0)

func _wacht(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)

func test_overtrekken_stippen_en_uit_het_hoofd() -> void:
	await hoofd()
	for hoe: String in ["over", "stip", "hoofd"]: for t in "rtoesi":
		var v := _vlak(t, hoe)
		var u := []
		v.klaar.connect(func(x: Dictionary) -> void: u.append(x))
		_schrijf(v, Schrijver.streken(t))
		_wacht(v, 1.0)
		await beelden(2)
		gelijk(u.size(), 1, "%s, %s: klaar" % [t, hoe])
		if not u.is_empty(): gelijk(u[0]["teken"], t, "wat er staat")
		v.free()
	ruim_op()

func test_half_en_gekrabbel_op_het_vlak() -> void:
	await hoofd()
	var v := _vlak("t", "stip")
	var zei := []
	v.nog_niet.connect(func(s: String) -> void: zei.append(s))
	_schrijf(v, [Schrijver.streken("t")[0]])
	_wacht(v, 1.0)
	gelijk(zei, [], "wie nog bezig is hoort niets")
	_wacht(v, 1.5)
	gelijk(zei, ["stuk"], "er mist een stuk")
	_schrijf(v, [Schrijver.streken("t")[1]])
	_wacht(v, 1.0)
	gelijk(v.stand()["fase"], "af", "en dat mag er gewoon bij")
	v.vraag("o", "hoofd")
	for keer in 2:
		_schrijf(v, Schrijver.streken("k"))
		_wacht(v, 2.5)
	gelijk(zei, ["stuk", "anders", "anders"], "een andere letter waait weg")
	gelijk(v.hoe, "over", "na twee keer staat de letter er")
	gelijk(v.stand()["lijnen"], 0, "en het vlak is leeg")
	v.free()
	ruim_op()

## Een hand die al op het glas lag telt niet: de vinger die erna komt schrijft.
func test_een_hand_op_het_glas() -> void:
	await hoofd()
	var v := _vlak("o", "over")
	var raak := func(i: int, p: Vector2, neer: bool) -> void:
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = p
		e.pressed = neer
		if neer: v._gui_input(e)
		else: v._input(e)
	raak.call(0, Vector2(20, 390), true)
	var o := Schrijver.streken("o")[0]
	raak.call(1, v._nul + o[0] * v._schaal, true)
	for p in o:
		var e := InputEventScreenDrag.new()
		e.index = 1
		e.position = v._nul + p * v._schaal
		v._input(e)
	raak.call(0, Vector2(20, 390), false)
	gelijk(v.stand()["lijnen"], 1, "alleen de vinger schrijft")
	raak.call(1, v._nul + o[-1] * v._schaal, false)
	gelijk(v.stand()["fase"], "af", "en de o is af")
	v.free()
	ruim_op()

## Een speelvorm geeft zet() en vlakken() door; daar speelt de automatische speler mee.
func test_zet_schrijft_elke_letter_en_elk_getal() -> void:
	await hoofd()
	for t: String in ["r", "t", "o", "e", "s", "i", "B", "k", "4", "42", "7", "80"]:
		var v := _vlak(t[0], "over")
		if t.length() > 1 or t == "7": v.vraag_getal(2, int(t))
		var n := 0
		while v.stand()["fase"] == "schrijft" and n < 40:
			n += 1
			if v.zet().is_empty():                         # alles staat er; het vlak kijkt zo
				_wacht(v, 0.3)
				continue
			if v.zet().has("tik"):
				_klaar(v)
				continue
			var w := v.vlakken()
			_schrijf(v, [PackedVector2Array([w["pen_van"].get_center(), w["pen_naar"].get_center()])].map(func(l: PackedVector2Array) -> PackedVector2Array:
				return PackedVector2Array([(l[0] - v._nul) / v._schaal, (l[1] - v._nul) / v._schaal])))
			_wacht(v, 0.1)
		gelijk(v.stand()["fase"], "af", "%s in %d halen" % [t, n])
		v.free()
	ruim_op()

func test_getal_op_het_vlak() -> void:
	await hoofd()
	var v := _vlak("o", "over")
	for goed: int in [42, 24]:
		v.vraag_getal(2, goed)
		var u := []
		v.klaar.connect(func(x: Dictionary) -> void: u.append(x), CONNECT_ONE_SHOT)
		var l: Array = []
		for i in 2: for s in Schrijver.streken("42"[i]): l.append(Transform2D(0, Vector2(120.0 * i, 0)) * s)
		v._nul = Vector2(40, 280)
		v._schaal = 1.0
		_schrijf(v, l)
		_klaar(v)
		gelijk(u, [{"getal": 42, "goed": goed == 42}], "42, gevraagd %d" % goed)
	v.free()
	ruim_op()

func _in_hokje(v: TekenVlak, cijfer: String, i: int, spiegel := false) -> void:
	var s := Schrijver.streken(cijfer)
	var k := Schrijver.kader(s)
	var hok := v.hokje(i).grow(-24.0)
	var maat := minf(hok.size.x / k.size.x, hok.size.y / k.size.y)
	v._nul = Vector2.ZERO
	v._schaal = 1.0
	_schrijf(v, s.map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(-maat if spiegel else maat, maat), 0.0, hok.get_center()) * (Transform2D(0.0, -k.get_center()) * l)))

## Wie "achtentwintig" zegt schrijft de 8 eerst, en wie nadenkt mag dat: het vlak leest pas als het kind Klaar zegt.
func test_een_getal_wacht_op_het_kind() -> void:
	await hoofd()
	for eerst: Array in [["8", 1, "2", 0], ["2", 0, "8", 1], ["3", 0, "2", 1]]:
		var v := _vlak("o", "over")
		v.vraag_getal(2, 28, "Hoeveel?")
		var u := []
		v.klaar.connect(func(x: Dictionary) -> void: u.append(x["getal"]))
		waar(v._knoppen["klaar"].disabled, "er staat nog niets")
		_in_hokje(v, eerst[0], eerst[1])
		_wacht(v, 60.0)
		gelijk([u, v.stand()["fase"]], [[], "schrijft"], "een minuut denken mag")
		_in_hokje(v, eerst[2], eerst[3])
		_klaar(v)
		gelijk(u, [32 if eerst[0] == "3" else 28], "%s" % [eerst])
		v.vraag_getal(2, 28)
		_in_hokje(v, "5", 0)
		v._knoppen["opnieuw"].pressed.emit()
		gelijk([v.stand()["lijnen"], v.hulp], [0, 0], "opnieuw: leeg, en dat telt nergens voor")
		v.free()
	ruim_op()

func test_een_cijfer_in_spiegelschrift() -> void:
	var h := KinderHand.new(15)
	var goed := 0
	for c: String in Schrijver.CIJFERS: for i in 4:
		var l := h.teken(c)
		gelijk(Schrijver.getal(l)["om"], [false], "een gewone %s blijft staan" % c)
		var u := Schrijver.getal(l.map(func(s: PackedVector2Array) -> PackedVector2Array: return Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2.ZERO) * s))
		goed += int(u["getal"] == int(c) and u["om"] == [c in Schrijver.KAN_OM])
	waar(goed >= 38, "van 40 cijfers in de spiegel %d gelezen" % goed)
	await hoofd()
	var v := _vlak("o", "over")
	v.vraag_getal(2, 32)
	var u := []
	v.klaar.connect(func(x: Dictionary) -> void: u.append(x["getal"]))
	v.omgedraaid.connect(func() -> void: u.append("om"))
	_in_hokje(v, "3", 0, true)
	_in_hokje(v, "2", 1)
	_klaar(v)
	gelijk(u, ["om", 32], "de 3 klapt om")
	v.free()
	ruim_op()

## Wat het vlak niet kan lezen waait weg; na twee keer staan alle cijfers er als voorbeeld.
func test_een_getal_dat_niet_te_lezen_is() -> void:
	await hoofd()
	var v := _vlak("o", "over")
	v.vraag_getal(2, 28)
	var zei := []
	v.nog_niet.connect(func(s: String) -> void: zei.append(s))
	var h := KinderHand.new(3)
	for i in 2:
		var l := h.krabbel()
		while Schrijver.getal(l)["getal"] >= 0: l = h.krabbel()
		v._nul = Vector2(160, 160)
		v._schaal = 0.8
		_schrijf(v, l)
		_klaar(v)
	gelijk([zei, v.hulp, v.stand()["fase"]], [["anders", "anders"], 2, "schrijft"], "twee keer weggewaaid")
	v.free()
	ruim_op()

## De stip is een streek van een punt: die moet in de gleuf en in het goud staan, hoe groot de letter ook is.
func test_de_stip_op_de_i_en_de_j() -> void:
	await hoofd()
	for t: String in ["i", "j"]:
		for hoog in range(28, 60, 3): _heeft_stip(TekenVlak.plaat(t, hoog).get_image(), "%s, %d hoog" % [t, hoog])
		for maat: Vector2 in [Vector2(280, 260), Vector2(330, 320), Vector2(330, 323), Vector2(390, 340), Vector2(440, 320), Vector2(500, 420)]:
			var v := TekenVlak.new()
			v.size = maat
			_vp.add_child(v)
			v.vraag(t, "over")
			v._maak_nog()
			_heeft_stip(v._goud, "%s in goud op %s" % [t, maat])
			_heeft_stip(v._lagen["letter"].beeld, "%s in de gleuf op %s" % [t, maat])
			v.free()
	ruim_op()

## Onder de stip zit een lege rij, en daaronder begint de rest.
func _heeft_stip(img: Image, wat: String) -> void:
	var stukken := 0
	var was := false
	for y in img.get_height():
		var is_ := range(img.get_width()).any(func(x: int) -> bool: return img.get_pixel(x, y).a > 0.0)
		stukken += int(is_ and not was)
		was = is_
	gelijk(stukken, 2, wat)

## Er gloeit een stuk, en het kind begint ernaast gewoon opnieuw: dan telt de nieuwe letter.
func test_een_goede_letter_naast_een_mislukte() -> void:
	await hoofd()
	var v := _vlak("t", "hoofd")
	var zei := []
	v.nog_niet.connect(func(s: String) -> void: zei.append(s))
	_schrijf(v, [Schrijver.streken("t")[0]])
	_wacht(v, 2.5)
	gelijk(zei, ["stuk"], "er mist een stuk")
	_schrijf(v, Schrijver.streken("t").map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, Vector2(0.6, 0.6), 0.0, Vector2(62, -20)) * l))
	_wacht(v, 1.0)
	gelijk([v.stand()["fase"], zei.size(), v.hulp], ["af", 1, 0], "de tweede is goed")
	v.free()
	ruim_op()
