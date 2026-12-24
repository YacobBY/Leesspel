# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het opengeslagen boek (het toestel op zijn kant): de tas op de rechterbladzij, de bladen, de kleerkast en het slot. Wat er op een blad te tikken is ligt binnen zijn
## bladzij, ook na draaien, en een tik en een sleep vanaf de tas doen wat ze moeten.

const MATEN := [Vector2i(852, 640), Vector2i(1280, 720)]
const BLADEN := [["boekje", {}], ["boekje", {"blad": "sporen"}], ["boekje", {"blad": "lintjes"}], ["boekje", {"blad": "jaar"}], ["kaart", {}], ["ouder", {}], ["bestand", {"wat": "heen"}], ["spellen", {}], ["spelletjes", {}], ["naam", {"naam": "Sam"}], ["rust", {}],
	["cadeau", {"kleed": "vergiet", "zeg": ["", "knol", "blij", "De mutsen zijn op. Jij krijgt mijn vergiet. Ook warm."]}], ["blijft", {"aflevering": "aflevering2"}]]
const NAMEN := {"boekje": ["dicht", "tab_watnu", "tab_jaar"], "kaart": ["dicht", "plek_haven_kade"], "ouder": ["dicht", "geluid"], "bestand": ["dicht"], "spellen": ["dicht", "nieuw_spel"], "spelletjes": ["dicht"], "naam": ["dicht", "letter_a", "letter_wis", "klaar", "over"],
	"rust": ["verder_lezen", "stoppen"], "cadeau": ["trek_aan", "straks"], "blijft": ["blijft_oud", "blijft_nieuw"]}

func _begin(maat: Vector2i, tas := []) -> Hoofd:
	var h := await hoofd(maat)
	Staat.verhaal["aflevering"] = "aflevering1"
	Staat.boek["klaar"] = {"aflevering1": {"keer": 1, "lintjes": 3, "speler": "hond"}}
	for x: String in tas: Staat.pak(x)
	return h

func _knoppen(n: Node, uit: Array[Button]) -> Array[Button]:
	for k in n.get_children():
		if k is CanvasItem and not (k as CanvasItem).visible: continue
		if k is Button and not (k as Button).disabled: uit.append(k)
		_knoppen(k, uit)
	return uit

func _binnen(b: Node, vlak: Rect2, wat: String) -> void:
	for k in _knoppen(b, []):
		var r := k.get_global_rect()
		waar(r.position.x >= vlak.position.x - 0.5 and r.end.x <= vlak.end.x + 0.5, "%s: %s steekt opzij buiten de bladzij: %s" % [wat, k.name, r])
		var schuift := k.find_parent("*ScrollContainer*") != null or k.find_parent("@ScrollContainer*") != null
		if not schuift: waar(r.position.y >= -0.5 and r.end.y <= vlak.end.y + 0.5, "%s: %s steekt boven of onder buiten de bladzij: %s" % [wat, k.name, r])

func test_elk_blad_ligt_op_de_rechterbladzij_ook_na_draaien() -> void:
	for q: Array in BLADEN:
		var h := await _begin(Vector2i(480, 640))
		await h.ga("wereld", {"plek": "haven"})
		h.leg_op(q[0], q[1].duplicate(true))
		await beelden(2)
		for maat: Vector2i in MATEN + [Vector2i(480, 640), Vector2i(920, 640)]:
			await draai(maat)
			if q[0] in Hoofd.LIGT_VAST:                        # zo een blad komt er opnieuw als de pagina de nieuwe breedte meldt
				h.call("_na_draaien")
				await beelden(2)
			var b := h.blad()
			var wat := "%s %s op %s" % [q[0], q[1].get("blad", ""), maat]
			if b == null:
				fout(wat + ": het blad is weg")
				break
			gelijk(b.get_meta("naam"), q[0], wat + ": het blad ligt er nog")
			_binnen(b, Hoofd.rechts if Hoofd.boek else Rect2(Vector2.ZERO, maat), wat)
			var er := h.stand()["knoppen"] as Dictionary
			for n: String in NAMEN[q[0]]: waar(er.has(n) or n.begins_with("plek_") or n == "geluid", "%s: %s is er" % [wat, n])
		ruim_op()

func _tik_naast(h: Hoofd, p: Vector2) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = p
		e.global_position = p
		h.get("_naast").gui_input.emit(e)

func test_een_tik_op_de_plaat_doet_boekje_en_kaart_dicht() -> void:
	var h := await _begin(Vector2i(852, 640))
	await h.ga("wereld", {"plek": "haven"})
	for naam: String in ["boekje", "kaart"]:
		var b := h.leg_op(naam, {})
		await beelden(2)
		var uit := []
		b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
		_tik_naast(h, Vector2(200, 300))
		await beelden(2)
		gelijk([uit, h.blad()], [[{}], null], naam + " is dicht")
	ruim_op()

# ------------------------------------------------------------------ de tas

var w: Scherm
var p: Paneel

func _tas(maat: Vector2i, tas: Array) -> Hoofd:
	var h := await _begin(maat, tas)
	w = await h.ga("wereld", {"plek": "markt", "dieren": [{"id": "dons", "plaat": "gans@dons", "staplek": "gast"}]})
	p = Paneel.new()
	w.call("hang_op", p)
	p.voorwerp.connect(Callable(w, "kies_voorwerp"))
	await beelden(2)
	return h

func _vinger(v: Control, q: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.global_position = q
	v.gui_input.emit(e)

func _schuif(v: Control, q: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.global_position = q
	v.gui_input.emit(e)

func test_de_tas_ligt_open_op_de_rechterbladzij() -> void:
	for tas: Array in [[], ["gieter", "emmer"], ["gieter", "emmer", "zwengel", "meel", "fles", "bloemen", "schepnet", "vis"], ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m"]]:
		for maat: Vector2i in MATEN:
			var h := await _tas(maat, tas)
			var wat := "%d dingen op %s" % [tas.size(), maat]
			_binnen(p, Hoofd.rechts, wat)
			var er := h.stand()["knoppen"] as Dictionary
			var vlakken: Array[Rect2] = []
			for id: String in tas:
				waar(er.has("tas_" + id), "%s: %s is te zien zonder schuiven" % [wat, id])
				vlakken.append((p.find_child("tas_" + id, true, false) as Control).get_global_rect())
			for i in vlakken.size(): for j in i: waar(not vlakken[i].grow(-1.0).intersects(vlakken[j]), "%s: vakje %d en %d liggen los" % [wat, i, j])
			for id: String in ["menu", "boekje", "kaart", "maatje", "lampje", "molentje"]: waar(er.has(id), "%s: %s" % [wat, id])
			p.zet_tekst("Daar ben je weer! Ik heb op de tas gepast, de hele nacht lang.", "komma")
			await beelden(2)
			var zeg: Control = p.get("_zeg")
			var kop: Control = p.get("_kop")
			waar(zeg.visible and zeg.get_global_rect().position.x >= Hoofd.rechts.position.x and zeg.get_global_rect().end.x <= Hoofd.rechts.end.x and zeg.get_global_rect().position.y >= 56.0, wat + ": de ballon past onder de knoppen")
			waar(zeg.get_global_rect().end.y < kop.get_global_rect().get_center().y, wat + ": en hangt boven zijn kop")
			ruim_op()

func test_waar_je_bent_staat_boven_aan_de_bladzij() -> void:
	await _tas(Vector2i(852, 640), ["emmer"])
	var kopje: Control = p.get("_hoofdstuk")
	gelijk([kopje.visible, kopje.get("naam"), (p.get("_zeg") as Control).visible, p.tekst()], [true, "De markt", false, "De markt"], "het kopje, en geen kaartje")
	(p.find_child("tas_emmer", true, false) as Button).pressed.emit()
	gelijk([(p.get("_zeg") as Control).visible, p.tekst(), kopje.get("naam")], [true, "de emmer", "De markt"], "wat je vasthoudt staat bij het maatje")
	await draai(Vector2i(480, 640))
	gelijk([kopje.visible, p.hand], [false, "emmer"], "rechtop is het er niet, en je hebt hem nog vast")
	await draai(Vector2i(852, 640))
	gelijk([kopje.visible, p.hand], [true, "emmer"], "en weer terug")
	p.laat_los()
	for maat: Vector2i in [Vector2i(480, 640), Vector2i(852, 640)]:
		await draai(maat)
		gelijk([kopje.visible, (p.get("_zeg") as Control).visible], [maat.x > 480, maat.x == 480], "de naam van de plek staat er maar een keer, op %s" % maat)
	ruim_op()

func test_slepen_over_de_vouw() -> void:
	await _tas(Vector2i(852, 640), ["gieter", "emmer"])
	var op := []
	w.connect("gebruikt", func(v: String, d: String) -> void: op.append([v, d]))
	var v: Control = p.find_child("tas_emmer", true, false)
	var c := v.get_global_rect().get_center()
	var doel: Vector2 = w.vlakken()["dier:dons"].get_center() + w.global_position
	waar(Hoofd.links.has_point(doel) and Hoofd.rechts.has_point(c), "van rechts naar links")
	_vinger(v, c, true)
	_schuif(v, c - Vector2(8, 0))
	gelijk(p.hand, "", "een bibber is nog geen sleep")
	_schuif(v, c - Vector2(30, 2))
	gelijk(p.hand, "emmer", "opzij trekken pakt hem ook")
	_schuif(v, doel)
	var zweef: Control = p.get("_zweef")
	waar(zweef.visible and zweef.get_global_rect().get_center().distance_to(doel) < 40.0, "hij hangt aan de vinger, ook boven de plaat")
	_vinger(v, doel, false)
	for i in 200:
		if not op.is_empty(): break
		await beelden(1)
	gelijk(op, [["emmer", "dier:dons"]], "gebruikt op het dier")
	v = p.find_child("tas_gieter", true, false)
	c = v.get_global_rect().get_center()
	_vinger(v, c, true)
	_schuif(v, c + Vector2(40, 0))
	_vinger(v, Hoofd.rechts.get_center() - Vector2(0, 160), false)
	gelijk([p.hand, Staat.in_tas("gieter")], ["", true], "op de bladzij losgelaten: terug in de tas")
	ruim_op()

func test_een_voorwerp_vliegt_naar_het_eerste_lege_vakje() -> void:
	await _tas(Vector2i(852, 640), ["gieter", "emmer", "zwengel", "meel", "fles"])
	var punt: Vector2 = w.call("_tas_punt") + w.global_position
	var vol: Control = p.find_child("tas_gieter", true, false)
	waar(Hoofd.rechts.has_point(punt) and punt.y > vol.get_global_rect().end.y and absf(punt.x - vol.get_global_rect().get_center().x) < 2.0, "vooraan op de tweede rij: %s" % punt)
	ruim_op()

# ------------------------------------------------------------------ de kleerkast, het slot en het licht

func test_de_kleerkast_vult_het_hele_boek() -> void:
	for maat: Vector2i in MATEN:
		var h := await _begin(maat)
		await h.ga("wereld", {"plek": "haven"})
		var b := h.leg_op("kleerkast", {"speler": "vos"})
		await beelden(2)
		for k in _knoppen(b, []):
			var links := k.name in ["wissel", "draai"]
			waar((Hoofd.links if links else Hoofd.rechts).grow(0.5).encloses(k.get_global_rect()), "%s op %s ligt %s: %s" % [k.name, maat, "links" if links else "rechts", k.get_global_rect()])
		for wie: String in ["speler", "komma"]: waar(Hoofd.links.encloses((b.get("_pop")[wie].call("vlak") as Rect2).grow(-1.0)), "%s past op de linkerbladzij op %s" % [wie, maat])
		await draai(Vector2i(480, 640))
		_binnen(b, Rect2(0, 0, 480, 640), "rechtop")
		ruim_op()

func test_het_slot_ligt_over_twee_bladzijden() -> void:
	for maat: Vector2i in MATEN:
		var h := await _begin(maat)
		for q: Array in [["einde", {"lintjes": 5, "speler": "vos", "nogeens": true}, ["titel"]], ["uit", {"aflevering": "aflevering2", "lintjes": 7, "tekst": [["", "Zo kwam alles goed."]]}, ["lees", "rond", "titel"]]]:
			var s := await h.ga(q[0], q[1])
			await beelden(3)
			for keer in 2:
				_binnen(s, Hoofd.rechts if Hoofd.boek else Rect2(Vector2.ZERO, _vp.size), "%s op %s" % [q[0], _vp.size])
				var er := h.stand()["knoppen"] as Dictionary
				for n: String in q[2]: waar(er.has(n), "%s: %s" % [q[0], n])
				if keer == 0: await draai(Vector2i(480, 640))
			await draai(maat)
		ruim_op()

func test_in_de_nacht_is_het_boek_donkerder_maar_goed_te_lezen() -> void:
	var h := await _begin(Vector2i(852, 640))
	await h.ga("wereld", {"plek": "strand", "avond": true})
	await beelden(2)
	gelijk(Boek.licht, Boek.AVOND, "avond op de plaat is avond op de bladzij")
	for l: Array in [Boek.AVOND, Boek.NACHT, Boek.GROOT]:
		var licht := func(k: Color) -> float: return 0.2126 * k.srgb_to_linear().r + 0.7152 * k.srgb_to_linear().g + 0.0722 * k.srgb_to_linear().b + 0.05
		var keer: float = licht.call(Stijl.ROOM * (l[0] as Color)) / licht.call(Stijl.INKT)
		waar(keer >= 4.5, "letters op dat papier: %.1f" % keer)
	await h.ga("wereld", {"plek": "haven"})
	await beelden(2)
	gelijk(Boek.licht, Boek.DAG, "en overdag weer licht")
	await draai(Vector2i(480, 640))
	gelijk(Boek.papier(), Stijl.ROOM, "rechtop is er geen boek")
	ruim_op()
