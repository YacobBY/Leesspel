# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Een tik op een woord dat los in beeld staat, buiten een gesprek of een kaartje: een ballonnetje in de wereld, de film van het begin, de ballon van wie op een paal zit.
## Het woord wordt gespeld, en wat erachter ligt merkt er niets van. Een tik ernaast is voor wat erachter ligt.

const Wereldproef := preload("res://tests/test_wereld.gd")
const Intro := preload("res://schermen/intro/intro.gd")
const Plekje := preload("res://schermen/intro/plekje.gd")

## Een echte vinger op een punt van het scherm. In de browser komt eerst de aanraking zelf langs (een Button luistert daar ook naar) en dan de muis die Godot ervan maakt.
func _vinger(punt: Vector2) -> void:
	for neer: bool in [true, false]:
		var t := InputEventScreenTouch.new()
		t.pressed = neer
		t.position = punt
		_vp.push_input(t, true)
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = punt
		e.global_position = punt
		_vp.push_input(e, true)
	await beelden(1)

func _woord() -> String: return Voorzeg.nu.woord if Voorzeg.nu != null else ""

## Een plek waar achter alles een weg weg ligt: wat het kind ook aantikt, daar gaat het heen.
func _wereld() -> Scherm:
	var plek := Wereldproef.proefplek()
	plek["uitgangen"] = [{"id": "weg", "naar": "vijver", "vlak": [0, 0, 540, 360], "loop": [60, 160], "richting": "rechts"}]
	plek["grapjes"] = []
	var h := await hoofd(Vector2i(480, 640))
	var w := await h.ga("wereld", {"plek": "proefplek", "speler": "hond", "maatje": ""})
	w.connect("uitgang", func(id: String) -> void: _weg.append(id))
	_weg = []
	return w
var _weg := []

func test_een_ballonnetje_in_de_wereld() -> void:
	var w := await _wereld()
	Hoofd.rust = false
	w.call("zeg", "Dit vakje is bezet! Ik woon hier al heel lang, en ik ga nooit meer weg.", Rect2(60, 180, 40, 40))
	await beelden(16)
	var b: Ballon = w.get("_ballon")
	gelijk(b.tekst(), "Dit vakje is bezet! Ik woon hier al heel lang, en ik ga nooit meer weg.", "de zin")
	for i in b.woorden.get_child_count(): waar(b.get_global_rect().encloses(b.woorden.woord_vlak(i)), "woord %d staat in de ballon: %s in %s" % [i, b.woorden.woord_vlak(i), b.get_global_rect()])
	waar(b.size.y < 130.0, "de ballon is niet hoger dan nodig: %s" % b.size)
	await _vinger(b.woorden.woord_vlak(3).get_center())
	gelijk([_woord(), Voorzeg.nu.fase, _weg, w.get("_ballon") == b], ["bezet", "letters", [], true], "gespeld, en verder gebeurt er niets")
	waar(Voorzeg.nu.get_global_rect().size.x > 60.0 and Rect2(Vector2.ZERO, w.size).encloses(Voorzeg.nu.get_global_rect()), "het staat er groot")
	await _vinger(b.woorden.woord_vlak(3).get_center())
	gelijk(Voorzeg.nu.fase, "woord", "nog een tik: meteen het hele woord")
	Voorzeg.stop_nu()
	await _vinger(Vector2(240, 600) if not b.get_global_rect().has_point(Vector2(240, 600)) else Vector2(240, 60))
	Hoofd.rust = true
	for i in 200:
		if not _weg.is_empty(): break
		await beelden()
	gelijk(_weg, ["weg"], "naast de woorden is de tik voor de wereld")
	ruim_op()

## Een klikzin die het verhaal laat zeggen wacht op een tik. Op een woord is dat spellen; ernaast gaat het verder.
func test_een_klikzin_van_het_verhaal() -> void:
	var w := await _wereld()
	Hoofd.rust = false
	w.call("zeg", "Kwak! Ik duik.", Rect2(60, 180, 40, 40))
	await beelden(16)
	var b: Ballon = w.get("_ballon")
	w.set("_wacht_op_lezen", b)
	await _vinger(b.woorden.woord_vlak(2).get_center())
	gelijk([_woord(), is_instance_valid(b) and not b.is_queued_for_deletion()], ["duik", true], "de ballon blijft staan")
	Voorzeg.stop_nu()
	await _vinger(b.get_global_rect().position + Vector2(3, 3))
	gelijk([is_instance_valid(b) and not b.is_queued_for_deletion(), _weg], [false, []], "ernaast: verder, en niet meteen weg")
	ruim_op()

## Ook als er een pijl of een ding achter de ballon van het maatje ligt.
func test_een_woord_van_het_maatje_gaat_voor() -> void:
	var w := await _wereld()
	var p := Paneel.new()
	w.call("hang_op", p)
	await beelden(2)
	Hoofd.rust = false
	p.zet_tekst("Praat eerst eens met Oma Dons.", "komma")
	await beelden(14)
	for i in 6:
		var punt: Vector2 = p._zeg.zin.woord_vlak(i).get_center()
		gelijk(w.call("_wat", punt), "uitgang:weg", "er ligt een weg achter")
		await _vinger(punt)
		gelijk([_woord(), _weg, p.tekst()], [["praat", "eerst", "eens", "met", "oma", "dons"][i], [], "Praat eerst eens met Oma Dons."], "gespeld")
	p._process(0.1)
	Voorzeg.stop_nu()
	for i in 90: p._process(0.1)
	waar(p.tekst() != "Praat eerst eens met Oma Dons.", "na een tik gaat de ballon weg zodra het kind hem uit kan hebben: de weg erachter blijft nooit lang bedekt")
	ruim_op()

func test_de_film_van_het_begin() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	var s: Intro = await h.ga("intro", {"speler": "poes@speler", "titel": "De wind is weg!"})
	s.film.zet_tijd(1.0)
	await beelden(3)
	s._t = 2.0
	var k: Rect2 = (s.find_child("door", true, false) as Button).get_global_rect()
	for i in 4: waar(k.encloses(s._zin.woord_vlak(i)), "woord %d staat op de strook" % i)
	await _vinger(s._zin.woord_vlak(1).get_center())
	gelijk([_woord(), s.stand()["beeld"]], ["waait", 1], "gespeld, en de film gaat niet verder")
	s._process(0.01)
	for i in 200: s.film._process(0.1)
	gelijk([s.stand()["beeld"], s.film.wacht], [1, true], "de zin blijft staan zolang er gespeld wordt")
	Voorzeg.stop_nu()
	await beelden(1)
	s._process(0.01)
	gelijk([s.film.wacht, s.stand()["beeld"]], [false, 1], "daarna gaat de film door")
	for i in 20: s.film._process(0.1)
	gelijk(s.stand()["beeld"], 1, "maar niet meteen: het kind wil de zin nog eens lezen")
	for i in 60: s.film._process(0.1)
	waar(s.stand()["beeld"] >= 2, "en dan vanzelf")
	var nr: int = s.stand()["beeld"]
	s._t = 2.0
	await _vinger(k.position + Vector2(k.size.x - 20.0, k.size.y * 0.5))
	gelijk([s.stand()["beeld"], _woord()], [nr + 1, ""], "op de pijl: verder")
	ruim_op()

## Wachten op het oor: ook daar is elk woord te spellen, en weglopen kan altijd.
func test_het_plekje() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(600, 800)]:
		var h := await hoofd(maat, "laadt")
		Hoofd.rust = false
		var s: Intro = await h.ga("intro", {"speler": "poes@speler", "titel": "De wind is weg!", "wacht_op_oor": true})
		s._sla_over()
		s._process(Intro.NAAM_S + 0.1)
		await beelden(3)
		var p: Plekje = s.get("_plekje")
		for wat: String in ["wacht", "nog"]:
			p._zeg(wat)
			await beelden(3)
			past(h, "plekje " + wat)
			for z in p._zinnen: for i in z.get_child_count(): waar(p._ballon.get_global_rect().encloses(z.woord_vlak(i)), "%s op %s: woord %d staat in de ballon" % [wat, maat, i])
			waar(h.stand()["knoppen"].has("weg"), "weglopen kan")
		await _vinger(p._zinnen[0].woord_vlak(1).get_center())
		gelijk(_woord(), "oren", "gespeld")
		Hoofd.rust = true
		(s.find_child("weg", true, false) as Button).pressed.emit()
		await beelden(6)
		gelijk(h.naam, "titel", "terug naar de titel")
		ruim_op()

## Wie op een paal zit zegt de zin op zijn eigen manier door. Juist die zin wil het kind goed lezen.
func test_de_ballon_aan_de_lijn() -> void:
	var h := await hoofd(Vector2i(360, 640))
	var sp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/aflevering2/aflevering.json"))["spelen"]["lijn_boomhut"]
	var b := h.leg_op("praatlijn", {"id": "lijn_boomhut", "in": sp["in"], "vrij": false, "hints": [], "stand": {"zin": 0, "gezegd": ["leeg", "groet"]}, "speler": "hond@speler", "maatje": "muis@komma"})
	await beelden(3)
	for i in 60:
		var spel: Dictionary = b.stand()["spel"]
		if spel["deel"] == "wolk": break
		var z: Dictionary = b.call("zet")
		if spel["zet"].get("tik", "") == "verder": b.get("strook").tik()
		elif not z.is_empty(): b.call("_doe_tik", z["tik"])
		await beelden(2)
	gelijk(b.stand()["spel"]["deel"], "wolk", "een dier zegt de zin door")
	await beelden(2)
	var wolk: Ballon = b.get("_wolk")
	for q: Array in [[wolk.get("zin"), "de ballon"], [b.get("bank").get("_zin"), "de zin onderin"]]:
		var z: LeesZin = q[0]
		await _vinger(z.woord_vlak(0).get_center())
		gelijk([_woord(), b.stand()["spel"]["deel"]], ["gooi", "wolk"], "%s: gespeld, en het spel wacht" % q[1])
		waar(not Voorzeg.nu.get_global_rect().intersects(z.woord_vlak(0)), "%s: het woord zelf blijft te zien, ook als de ballon bovenin hangt" % q[1])
	await _vinger(wolk.get_global_rect().position + Vector2(4, 4))
	await beelden(2)
	waar(b.stand()["spel"]["deel"] != "wolk" and _woord() == "", "naast de woorden: verder")
	ruim_op()
