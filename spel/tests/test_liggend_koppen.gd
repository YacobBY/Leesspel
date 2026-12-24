# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Liggend, op de rechterbladzij: de koppen boven het vel van een speelvorm, wie op de plaat meedoet, het donker van de tunnel, en Verder met een toets.

const FIG := {"dons": {"naam": "Oma Dons", "dier": "gans", "portret": "gans@dons"}, "komma": {"naam": "Komma", "dier": "muis", "portret": "muis@komma", "volgt": true}, "slak": {"naam": "Vlug"}}
const HINT := [{"id": "", "wie": "komma", "gevoel": "blij", "tekst": "Kijk eens goed."}]
const LIGT := Vector2i(852, 640)

func _spel(h: Hoofd) -> Speelvorm:
	PratendPortret.figuren = FIG.duplicate(true)
	return h.leg_op("proefspel", {"id": "p", "in": {"zin": ["proefspel_zin", "Rol de bal in de mand."], "begin": [["a", "komma", "blij", "Hier ligt een bal."]]}, "hints": HINT}) as Speelvorm

func _toets(k: Key) -> void:
	for d: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.pressed = d
		_vp.push_input(e, true)

func test_wie_praat_staat_groot_boven_het_vel() -> void:
	var h := await hoofd(LIGT)
	await h.ga("wereld", {"plek": "haven"})
	var b := _spel(h)
	var k := b.strook.koppen
	await beelden(2)
	waar(k.midden("komma") > 0.0, "Komma praat, en staat er")
	b.strook.tik()
	await beelden(2)
	waar(b.strook.leest() and k.midden("komma") > 0.0, "het kind leest: hij blijft staan")
	var r: Array = h.stand()["knoppen"]["hint"]
	waar(r[2] > 100.0 and Rect2(r[0], r[1], r[2], r[3]).get_center().distance_to(Hoofd.rechts.position + Vector2(Hoofd.rechts.size.x * 0.5, 190.0)) < 70.0, "zijn kop is de knop voor een hint: %s" % [r])
	k.zegt("dons", "blij")
	await beelden(2)
	waar(k.midden("dons") > k.midden("komma") and k.midden("komma") > 0.0, "de ander staat rechts, het maatje links")
	k.zegt("slak", "blij")
	await beelden(3)
	gelijk([k.midden("slak"), k.midden("dons")], [-1.0, -1.0], "wie geen kop heeft staat er niet, en oma is weg")
	waar(k.midden("komma") > 0.0, "maar de bladzij gaapt niet")
	await draai(Vector2i(480, 640))
	waar(not k.visible, "rechtop zijn er geen koppen")
	gelijk(h.stand()["knoppen"]["hint"], [6.0, 4.0, 72.0, 64.0], "en is de knop weer klein, in de hoek")
	await draai(LIGT)
	waar(k.midden("komma") > 0.0, "en terug staat hij er weer")
	ruim_op()

func test_met_veel_kaartjes_alleen_wie_praat() -> void:
	var h := await hoofd(LIGT)
	await h.ga("wereld", {"plek": "haven"})
	var kies := ["Schipper, ken jij het windlied?", "Zag jij vannacht iemand lopen?", "Tot ziens, schipper!"]
	var b := h.leg_op("gesprek", {"figuren": FIG.duplicate(true), "met": "dons", "zeg": [["a", "dons", "blij", "Echt waar. Bijna."], ["b", "komma", "blij", "Bijna waar is ook een beetje gelogen."]], "kies": kies})
	await beelden(3)
	var er := func() -> Array: return b.get("_portretten").values().filter(func(p: PratendPortret) -> bool: return p.visible)
	gelijk(er.call().size(), 2, "zolang er plaats is staan ze er allebei")
	b.call("_verder")
	await beelden(3)
	gelijk(er.call().map(func(p: PratendPortret) -> String: return p.wie), ["komma"], "met een ballon en drie kaartjes alleen wie praat")
	var p: PratendPortret = er.call()[0]
	waar(p.global_position.y >= 0.0, "en hij past onder de bovenrand: %s" % p.global_position.y)
	ruim_op()

func test_wie_praat_doet_mee_op_de_plaat() -> void:
	var h := await hoofd(LIGT)
	await h.ga("wereld", {"plek": "haven", "dieren": [{"id": "dons", "plaat": "gans@dons", "staplek": [60, 60, 0]}]})
	var w := h.scherm
	PratendPortret.figuren = FIG.duplicate(true)
	var b := h.leg_op("gesprek", {"figuren": FIG.duplicate(true), "zinnen": [["a", "dons", "blij", "Dag kuiken!"], ["b", "slak", "blij", "Wacht op mij."]]})
	await beelden(3)
	if w.call("wie", "dons") == null: fout("oma staat er niet")
	var wolk: Sprite2D = w.get("_spreekwolk")
	waar(wolk != null and wolk.visible, "er hangt een praatwolkje boven oma")
	b.call("_verder")
	await beelden(3)
	waar(not wolk.visible, "wie er niet staat heeft er geen")
	b.klaar.emit({})
	await beelden(3)
	waar(not wolk.visible, "en na het gesprek is het weg")
	ruim_op()

func test_een_toets_is_verder_en_nooit_lezen() -> void:
	for k: Key in [KEY_ENTER, KEY_SPACE]:
		var h := await hoofd(LIGT)
		await h.ga("wereld", {"plek": "haven"})
		var b := h.leg_op("gesprek", {"figuren": FIG.duplicate(true), "zeg": [["a", "dons", "blij", "Dag kuiken!"], ["b", "dons", "blij", "Zie jij mijn bril?"]], "kies": ["Je bril zit op je hoofd, oma!"]})
		await beelden(2)
		_toets(k)
		await beelden(2)
		gelijk(b.stand()["tekst"], "Zie jij mijn bril?", "de toets doet Verder")
		for i in 3: _toets(k)
		await beelden(2)
		waar(h.blad() == b and b.stand()["fase"] in ["luistert", "klaar", "slaapt"], "maar voorlezen is er niet mee over te slaan: %s" % b.stand()["fase"])
		b.klaar.emit({})
		await beelden(2)
		var s := _spel(h)
		await beelden(2)
		_toets(k)
		await beelden(2)
		waar(s.strook.leest(), "in een spelletje net zo")
		_toets(k)
		await beelden(2)
		waar(s.strook.leest(), "en ook daar niet voorbij het lezen")
		ruim_op()

func test_in_de_tunnel_is_de_bladzij_ook_donker() -> void:
	var h := await hoofd(LIGT)
	await h.ga("wereld", {"plek": "tunnel", "toestanden": {"donker": {"beeld": "donker#3"}}})
	var w := h.scherm
	w.call("zet_beeld", "donker", "donker#3")
	await beelden(3)
	gelijk(w.call("aardedonker"), 1.0, "aardedonker")
	var licht := func(c: Color) -> float: return 0.2126 * c.srgb_to_linear().r + 0.7152 * c.srgb_to_linear().g + 0.0722 * c.srgb_to_linear().b + 0.05
	waar(Boek.licht[0].r < Boek.NACHT[0].r + 0.001, "nog donkerder dan de nacht: %s" % Boek.licht[0])
	waar(licht.call(Boek.papier()) / licht.call(Stijl.INKT) >= 4.5, "en goed te lezen: %.2f" % (licht.call(Boek.papier()) / licht.call(Stijl.INKT)))
	w.call("zet_beeld", "donker", "donker#0")
	await beelden(3)
	gelijk([w.call("aardedonker"), Boek.licht], [0.0, Boek.DAG], "en met de lampjes aan weer dag")
	ruim_op()
