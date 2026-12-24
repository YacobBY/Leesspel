# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het begin in het opengeslagen boek: op het beginscherm staat het dal links en de inhoudsopgave rechts, de film speelt links en de zinnen staan rechts, en draaien kan altijd.

const ZES := ["aflevering1", "aflevering2", "aflevering3", "aflevering4", "aflevering5", "aflevering6"]
const MATEN: Array[Vector2i] = [Vector2i(852, 640), Vector2i(1024, 640), Vector2i(1280, 720)]
const RIJ := ["foto", "speel", "verder", "nogeens", "opnieuw", "mijn_dier", "spelletjes", "ouder"]
const Inhoud := preload("res://schermen/titel/inhoud.gd")

func _schoon() -> void:
	Staat.wis_alles()
	for id: String in Staat.geparkeerd(): DirAccess.remove_absolute(Staat._parkeerplek(id))
	Hoofd.dwing = []
	Pakket.in_kas = {}
	Pakket.mist = []
	Pakket.net = true
	Platen.zet_jaar("")
	Aflevering._alle.assign(Aflevering._alle.filter(func(a: Dictionary) -> bool: return not str(a["id"]).begins_with("later")))

func _loopt(id: String) -> void:
	Staat.plek = {"aflevering2": "haven_kade", "aflevering3": "kas"}.get(id, "markt")
	Staat.zet("begin_klaar")
	Staat.verhaal = {"aflevering": id, "speler": "vos", "zaad": 1, "begonnen": true, "intro": true}

## Het beginscherm met zoveel verhalen; wat er nog niet is verzinnen we erbij.
func _titel(maat: Vector2i, n: int, loopt := "", klaar := []) -> Hoofd:
	_schoon()
	var h := await hoofd(maat)
	for i in range(6, n): Aflevering._alle.append({"id": "later%d" % (i + 1), "nummer": i + 1, "titel": "Het lange verhaal van morgen" if i == 6 else "Zeg het maar", "af": true})
	for a in Aflevering.lijst(true): a["af"] = str(a["id"]).begins_with("later") or a["id"] in ZES.slice(0, n)
	if loopt != "": _loopt(loopt)
	Staat.boek = {"klaar": {}, "speler": "vos"} if loopt != "" else {}
	for id: String in klaar: Staat.boek["klaar"][id] = {"keer": 1, "lintjes": 4, "speler": "vos", "dader": "bol"}
	await h.ga("titel")
	await beelden(4)
	return h

func _vlak(r: Array) -> Rect2: return Rect2(r[0], r[1], r[2], r[3])

func _knop(h: Hoofd, naam: String) -> Button: return (h.blad() if h.blad() != null else h.scherm).find_child(naam, true, false) as Button

func _tik(h: Hoofd, naam: String) -> void:
	var k := _knop(h, naam)
	waar(k != null and not k.disabled, "knop " + naam)
	if k != null: k.pressed.emit()

func test_alle_verhalen_op_de_rechterbladzij() -> void:
	for maat in MATEN:
		for n: int in [1, 6, 8]:
			var h := await _titel(maat, n, "aflevering1", ["aflevering2"] if n > 1 else [])
			waar(h.scherm._strook is Inhoud and h.scherm._strook._alles() <= h.scherm._strook._blok.y - h.scherm._strook._blok.x, "%s, %d: de inhoudsopgave past" % [maat, n])
			for id: String in h.stand()["verhalen"].keys():
				var wat := "%s, %d verhalen, %s" % [maat, n, id]
				h.scherm.kies(id)
				await beelden(2)
				var s := h.stand()
				var k: Dictionary = s["knoppen"]
				gelijk(s["gekozen"], id, wat)
				var hier: Array = k.keys().filter(func(q: String) -> bool: return q in RIJ or q.begins_with("afl_"))
				gelijk(hier.filter(func(q: String) -> bool: return q.begins_with("afl_")).size(), n - 1, "%s: elk ander verhaal is te kiezen" % wat)
				for q: String in ["foto", "ouder", "spelletjes", "mijn_dier", {"bezig": "verder", "uit": "nogeens"}.get(s["verhalen"][id], "speel")]: waar(k.has(q), "%s: %s is er: %s" % [wat, q, hier])
				var hoek := Rect2(Hoofd.rechts.end.x - 53.0, 0.0, 53.0, 54.0)
				for q: String in hier:
					var r := _vlak(k[q])
					waar(minf(r.size.x, r.size.y) >= 44.0 and Hoofd.rechts.grow(0.6).encloses(r), "%s: %s is groot genoeg en ligt op de rechterbladzij: %s" % [wat, q, r])
					waar(not r.grow(-0.6).intersects(hoek), "%s: %s blijft uit de hoek van volledig scherm" % [wat, q])
					for p: String in hier: if q < p: waar(not r.grow(-0.6).intersects(_vlak(k[p])), "%s: %s en %s los van elkaar" % [wat, q, p])
				for q: String in k: if not q in hier: waar(Hoofd.links.grow(0.6).encloses(_vlak(k[q])), "%s: %s hoort bij het dal, dus links" % [wat, q])
				_namen(h, wat)
				_lucht(h, wat)
				past(h, wat)
			ruim_op()
	_schoon()

## Elke naam past naast zijn foto, op een of twee regels.
func _namen(h: Hoofd, wat: String) -> void:
	var s: Control = h.scherm._strook
	for i in s.kaarten.size():
		var breed: float = s._naam_breed()
		if s._lang(s._titel(i), s._letter) <= breed: continue
		var w: PackedStringArray = s._titel(i).split(" ")
		waar(range(1, w.size()).any(func(j: int) -> bool: return maxf(s._lang(" ".join(w.slice(0, j)), s._letter), s._lang(" ".join(w.slice(j)), s._letter)) <= breed), "%s: '%s' past niet op twee regels" % [wat, s._titel(i)])

## De naam in de lucht blijft in de plaat, en er hangt niets voor.
func _lucht(h: Hoofd, wat: String) -> void:
	var n: Control = h.scherm._naam
	var dal: Node2D = h.scherm._dal
	for r: Rect2 in n.vakken(n._regels(n.tekst), n.size.x, n.maat):
		var hier := Rect2(r.position + n.position, r.size)
		waar(Rect2(Vector2.ZERO, Hoofd.links.size).encloses(hier), "%s: de naam ligt in de plaat: %s" % [wat, hier])
		for w: Rect2 in [dal.vlieger_vlak(), dal.wieken_vlak(), dal.toren_vlak()]: waar(not hier.intersects(w), "%s: niets voor de naam: %s en %s" % [wat, hier, w])
	waar(n.maat >= 26, "%s: en hij is groot: %d" % [wat, n.maat])
	waar(h.scherm._beeld.clip_contents and Rect2(h.scherm._beeld.global_position, h.scherm._beeld.size) == Hoofd.links, "%s: het dal steekt nergens uit" % wat)

func test_kiezen_en_spelen() -> void:
	var h := await _titel(MATEN[1], 6, "aflevering2", ["aflevering1"])
	gelijk(h.stand()["gekozen"], "aflevering2", "wat loopt staat klaar")
	for id: String in ["aflevering5", "aflevering1", "aflevering6"]:      # een tweede tik op dezelfde plek raakt het gekozen kaartje of zijn knop
		var punt := _vlak(h.stand()["knoppen"]["afl_" + id]).get_center()
		_tik(h, "afl_" + id)
		await beelden(2)
		var k: Dictionary = h.stand()["knoppen"]
		waar(_vlak(k["foto"]).merge(_vlak(k["nogeens" if id == "aflevering1" else "speel"])).has_point(punt), "%s: de vinger ligt nu op het grote kaartje" % id)
	for q: Array in [[KEY_UP, "aflevering5"], [KEY_LEFT, "aflevering4"], [KEY_DOWN, "aflevering5"], [KEY_RIGHT, "aflevering6"], [KEY_DOWN, "aflevering6"]]:
		_toets(h, q[0])
		gelijk(h.stand()["gekozen"], q[1], "pijltje")
	h.scherm.kies("aflevering3")
	await beelden(2)
	_tik(h, "foto")
	await beelden(3)
	gelijk(Staat.verhaal.get("aflevering", ""), "aflevering3", "nog een tik op het gekozen kaartje speelt")
	h.stop_verhaal()
	ruim_op()
	_schoon()

func _toets(h: Hoofd, k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	h.scherm._input(e)

func _muis(p: Vector2, neer: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = p
	return e

func test_het_vakje_en_wat_komma_zegt() -> void:
	var h := await _titel(MATEN[0], 6, "aflevering2", ["aflevering1"])
	_tik(h, "opnieuw")
	await beelden(3)
	for q: String in ["ja", "nee", "toch"]: waar(Hoofd.rechts.encloses(_vlak(h.stand()["knoppen"][q])), "%s ligt op de rechterbladzij" % q)
	gelijk(h.stand()["knoppen"].keys().filter(func(q: String) -> bool: return q in ["foto", "verder", "opnieuw", "molen"] or q.begins_with("afl_")), [], "de verhalen en het dal doen dan niets")
	for neer: bool in [true, false]: h.scherm._gui_input(_muis(Vector2(200, 300), neer))
	await beelden(2)
	gelijk(h.stand()["vakje"], "", "een tik op de plaat is ernaast: het vakje gaat dicht")
	var komma: Rect2 = h.scherm.vlakken()["komma"]
	h.scherm._gui_input(_muis(komma.get_center(), true))
	await beelden(3)
	waar(h.stand()["tekst"] != "" and Hoofd.rechts.encloses(h.scherm._wolkje.get_global_rect()) and h.scherm._kopje.visible, "Komma zegt het rechts: %s" % h.scherm._wolkje.get_global_rect())
	h.scherm._wolk_s = 0.0
	await beelden(3)
	waar(not h.scherm._wolkje.visible and not h.scherm._kopje.visible and h.scherm._rustig.modulate.a == 1.0, "en dan staan de rustige knoppen er weer")
	ruim_op()
	_schoon()

func test_het_beginscherm_draait() -> void:
	var h := await _titel(Vector2i(480, 640), 6, "aflevering2", ["aflevering1"])
	var t := h.scherm
	h.scherm.kies("aflevering5")
	for maat: Vector2i in [MATEN[0], Vector2i(480, 640), MATEN[2], Vector2i(540, 720)]:
		await draai(maat)
		waar(h.scherm == t and h.stand()["gekozen"] == "aflevering5" and h.stand()["knoppen"].has("speel"), "%s: nog hetzelfde verhaal" % maat)
		gelijk(t._strook is Inhoud, Hoofd.boek, "%s: de goede kaartjes" % maat)
		gelijk(t._hoog.get_children().filter(func(c: Node) -> bool: return c.get("kaarten") != null and not c.is_queued_for_deletion()).size(), 1, "%s: en maar een keer" % maat)
		past(h, "na draaien naar %s" % maat)
		_tik(h, "opnieuw") if h.stand()["knoppen"].has("opnieuw") else _tik(h, "afl_aflevering2")
		await beelden(2)
		_tik(h, "opnieuw")
		await beelden(2)
		await draai(Vector2i(maat.y, maat.x) if not Hoofd.boek else Vector2i(480, 640))
		waar(h.stand()["knoppen"].has("ja"), "%s: het vakje draait mee" % maat)
		past(h, "vakje na draaien")
		h.terug()
		_tik(h, "afl_aflevering5")
		await beelden(2)
	ruim_op()
	_schoon()

# ------------------------------------------------------------------ kiezen, luisteren, de film

func test_de_bladen_van_het_begin() -> void:
	for maat in MATEN:
		var h := await _titel(maat, 1)
		for q: Array in [["kiesdier", {"spelers": Aflevering.laad("aflevering1").gegevens["spelers"]}, ["dier_hond", "dier_poes", "dier_konijn", "dier_vos", "terug"]], ["luister", {}, ["luister"]], ["luister", {"nee": true}, ["luister", "weg"]], ["ophalen", {"vol": true}, ["terug"]]]:
			Oor.nu = "geen" if q[1].has("nee") else "klaar"              # anders hoort het blad het kind meteen weer
			var b := h.leg_op(q[0], q[1])
			await beelden(6)
			var k: Dictionary = h.stand()["knoppen"]
			for naam: String in q[2]: waar(k.has(naam) and Hoofd.rechts.grow(0.6).encloses(_vlak(k[naam])) and minf(_vlak(k[naam]).size.x, _vlak(k[naam]).size.y) >= 44.0, "%s %s: %s: %s" % [maat, q[0], naam, k.get(naam)])
			past(h, "%s %s" % [maat, q[0]])
			b.klaar.emit({})
			await beelden(2)
		ruim_op()
	_schoon()

func test_de_film_links_en_de_zinnen_rechts() -> void:
	for maat in MATEN:
		var h := await hoofd(maat)
		Hoofd.rust = false
		h.ga("intro", {"speler": "poes@speler", "titel": "De wind is weg!"})
		while h._wisselt or h.scherm == null or h.naam != "intro": await beelden(1)
		var f := h.scherm
		for nr in range(1, 5):
			f.film._naar(nr)
			await beelden(3)
			var door := _vlak(h.stand()["knoppen"]["door"])
			waar(Hoofd.rechts.encloses(door), "%s beeld %d: de zin staat rechts: %s" % [maat, nr, door])
			gelijk(f._gehad.filter(func(z: Control) -> bool: return z.visible).size(), nr - 1, "%s beeld %d: wat je las staat er nog" % [maat, nr])
			var onder := 0.0
			for z: Control in f._gehad:
				if not z.visible: continue
				waar(Hoofd.rechts.encloses(z.get_global_rect()) and z.global_position.y >= onder and z.get_global_rect().end.y <= door.position.y + 4.0, "%s beeld %d: onder elkaar: %s" % [maat, nr, z.get_global_rect()])
				onder = z.get_global_rect().end.y
			var zin := (f._zin as Control).get_global_rect()
			waar(door.encloses(zin), "%s beeld %d: de zin ligt in zijn strook: %s in %s" % [maat, nr, zin, door])
			past(h, "%s beeld %d" % [maat, nr])
		gelijk(f.tik(Hoofd.rechts.get_center()), "", "een tik op het papier raakt niets van de film")
		var was: Array = [f.film.beeld, f.film.tijd]
		await draai(Vector2i(480, 640))
		waar(f.film.beeld == was[0] and f._gehad.all(func(z: Control) -> bool: return not z.visible) and h.stand()["knoppen"].has("door"), "%s: rechtop loopt de film gewoon door" % maat)
		past(h, "rechtop")
		await draai(maat)
		gelijk(f._gehad.filter(func(z: Control) -> bool: return z.visible).size(), 3, "%s: en terug in het boek staan de zinnen er weer" % maat)
		Hoofd.rust = true
		ruim_op()

func test_het_plekje_wijst_naar_de_tas() -> void:
	for maat in MATEN:
		var h := await hoofd(maat, "laadt")
		await h.ga("intro", {"speler": "hond@speler", "titel": "De wind is weg!", "wacht_op_oor": true})
		await beelden(6)
		gelijk(h.scherm.fase, "plekje", "het oor laadt nog")
		var b: Control = h.scherm._plekje._ballon
		waar(Hoofd.rechts.encloses(b.get_global_rect()) and b.links, "%s: de ballon staat rechts en wijst naar links: %s" % [maat, b.get_global_rect()])
		waar(Hoofd.links.encloses(h.scherm.vlakken()["komma"]) and Hoofd.links.encloses(h.scherm.vlakken()["tas"]), "%s: Komma zit helemaal in de plaat: %s" % [maat, h.scherm.vlakken()["tas"]])
		gelijk(h.scherm.tik(h.scherm.vlakken()["komma"].get_center()), "komma", "en je kunt hem aantikken")
		past(h, "plekje %s" % maat)
		ruim_op()

func test_vorige_keer() -> void:
	for maat in MATEN:
		var h := await _titel(maat, 2, "", [])
		Staat.boek = {"klaar": {"aflevering1": {"keer": 1, "lintjes": 4, "speler": "vos", "dader": "bol"}}, "speler": "vos"}
		await h.ga("vorige", {"aflevering": "aflevering2"})
		await beelden(4)
		var v := h.scherm
		waar(Hoofd.links.grow(1.0).encloses(v._groot.get_global_rect()), "%s: de foto ligt links" % maat)
		for i in 2:
			for q: String in ["verder", "overslaan"]: waar(Hoofd.rechts.encloses(_vlak(h.stand()["knoppen"][q])), "%s: %s ligt rechts" % [maat, q])
			waar(Hoofd.rechts.encloses(v._zinnen.get_global_rect()) and v._zinnen.top + v._zinnen.hoogte() <= v._verder.position.y, "%s: de zinnen passen boven de knop" % maat)
			past(h, "vorige %s" % maat)
			_tik(h, "verder")
			await beelden(2)
		gelijk(v._zinnen.toon, 3, "drie zinnen")
		await draai(Vector2i(480, 640))
		waar(v._blad != null and v._blad.visible and v._blad._toon == 3 and not v._zinnen.visible, "%s: rechtop staan ze weer onder de foto" % maat)
		past(h, "vorige rechtop")
		await draai(maat)
		_tik(h, "verder")
		waar(v.af, "en dan is het uit")
		v.nu()
		await beelden(2)
		waar(not v._zinnen.visible and not v._groot.visible, "de bladzij is weg")
		ruim_op()
	_schoon()
