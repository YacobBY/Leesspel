# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het gesprek: portret, ballon, mond, volgorde, en dat het altijd past.

const FIG := {"dons": {"naam": "Oma Dons", "dier": "gans", "portret": "gans@dons", "toon": 0.8},
	"komma": {"naam": "Komma", "dier": "muis", "portret": "muis@komma", "volgt": true}}
const LANG := ["De oude visser vangt een heel grote vis.", "Zullen we samen de sleutel van oma zoeken?", "Ik loop liever over het smalle pad naar huis."]
const LANGE_ZEG := [["", "dons", "sip", "De wind is weg en de molen staat stil, dus er is geen meel voor de koek."], ["", "komma", "blij", "Kaas is er ook niet."],
	["", "dons", "neutraal", "Dus ik bak vandaag geen koek, en ook geen brood voor het feest van morgen."]]

var _uit := []

func _open(h: Hoofd, g: Dictionary) -> Scherm:
	_uit = []
	LeesRonde.gewend = false
	g["figuren"] = FIG
	var b := h.leg_op("gesprek", g)
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return b

func test_alle_zinnen_en_dan_klaar() -> void:
	var h := await hoofd()
	var b := _open(h, {"zinnen": [{"id": "a", "wie": "dons", "gevoel": "blij", "tekst": "Dag kuiken!"}, {"id": "b", "wie": "komma", "tekst": "Zij bedoelt jou."}]})
	gelijk(b.stand()["tekst"], "Dag kuiken!", "eerst")
	gelijk(b.stand()["wie"], "dons", "wie praat")
	b.call("_verder")
	gelijk(b.stand()["wie"], "komma", "dan de ander")
	gelijk(_uit, [], "nog bezig")
	b.call("_verder")
	gelijk(_uit, [{}], "klaar")
	ruim_op()

func test_daarna_kiest_het_kind() -> void:
	var h := await hoofd()
	var b := _open(h, {"zeg": [["a", "dons", "blij", "Wat staat er op dat bord?"]], "kies": [{"id": "lees", "zin": ["k1", "Ik lees het voor."]}, {"id": "weg", "zin": ["k2", "Dag oma, ik ga weer."], "gehad": true}]})
	gelijk(b.stand()["fase"], "klaar", "het kind is aan de beurt")
	b.call("_begin_luisteren")
	oor_zegt("uitslag", [[false, false, false, false], [true, true, true, true, true]], 1)
	gelijk(_uit, [{"keuze": 1, "hoe": "gelezen", "id": "weg"}], "met de id van de keuze")
	ruim_op()

func test_weggaan_kan_altijd() -> void:
	var h := await hoofd()
	_open(h, {"zin": "Hoi!", "wie": "dons"})
	h.terug()
	gelijk(_uit, [{"weg": true}], "bij praten")
	var b := _open(h, {"zeg": [["a", "dons", "blij", "Hoi!"]], "kies": LANG})
	b.call("_begin_luisteren")
	oor_zegt("microfoon", [])
	await beelden(3)
	waar(h.stand()["knoppen"].has("weg"), "knop weg")
	h.terug()
	gelijk(_uit, [{"weg": true, "keuze": -1}], "bij kiezen")
	gelijk(Oor.bezig(), false, "het oor stopt")
	ruim_op()

func test_onbekend_dier_praat_gewoon() -> void:
	var h := await hoofd()
	var b := _open(h, {"zin": "Boe.", "wie": "draak", "gevoel": "raar"})
	await beelden(3)
	gelijk(b.stand()["tekst"], "Boe.", "zonder portret")
	past(h, "zonder portret")
	b.call("_verder")
	gelijk(_uit, [{}], "klaar")
	ruim_op()

func test_woord_voor_woord_op_het_tempo() -> void:
	var t := SpreekBallon.tijden("Hoi, ik ben Komma.", 2.0)
	gelijk(t.size(), 4, "vier woorden")
	gelijk(int(t[-1].y), "Hoi, ik ben Komma.".length(), "alle tekens")
	waar(t[-1].x < 2.0 and t[1].x > 0.0, "binnen de duur van de stem")
	var zonder := SpreekBallon.tijden("Hoi, ik ben Komma.")
	waar(zonder[1].x - zonder[0].x > zonder[2].x - zonder[1].x, "na de komma een adempauze")
	var h := await hoofd()
	Hoofd.rust = false
	var b := _open(h, {"zin": "Hoi, ik ben Komma.", "wie": "komma"})
	waar(b.stand()["praat"], "hij is bezig")
	await beelden(2)
	b.call("_verder")
	gelijk(_uit, [{}], "Verder kan meteen")
	ruim_op()

func test_portret_mond_en_knipperen() -> void:
	PratendPortret.figuren.merge(FIG, true)
	if not Platen.heeft("portretten", "muis/neutraal/0"): return
	var p := PratendPortret.new()
	p.zet("komma", "blij")
	waar(p.heeft(), "er is een plaat")
	var gezien := {}
	p.praat = true
	for i in 20:
		p._process(0.06)
		gezien[(p._plaat.texture as AtlasTexture).region] = true
	waar(gezien.size() >= 3, "de mond beweegt: %d standen" % gezien.size())
	p.praat = false
	gezien.clear()
	for i in 120:
		p._process(0.05)
		gezien[(p._plaat.texture as AtlasTexture).region] = true
	gelijk(gezien.size(), 2, "ogen open en dicht")
	p.zet("komma", "bestaat_niet")
	waar(p._plaat.texture != null, "een onbekend gevoel is gewoon neutraal")
	p.free()

func test_lange_zinnen_passen() -> void:
	for groot: bool in [false, true]:
		Staat.stel_in("grote_letters", groot)
		for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 720), Vector2i(360, 640), Vector2i(400, 640)]:
			var h := await hoofd(maat)
			var b := _open(h, {"met": "dons", "zeg": LANGE_ZEG, "kies": LANG})
			for i in LANGE_ZEG.size():
				await beelden(3)
				past(h, "zin %d op %s groot=%s" % [i, maat, groot])
				if i < LANGE_ZEG.size() - 1: b.call("_verder")
			for fase: String in ["klaar", "luistert", "tikken"]:
				if fase == "luistert":
					b.call("_begin_luisteren")
					oor_zegt("microfoon", [])
				elif fase == "tikken": b.ronde._wil_tikken()
				await beelden(3)
				gelijk(b.stand()["fase"], fase, "fase")
				past(h, "%s op %s groot=%s" % [fase, maat, groot])
			var hoog: float = b._kolom.size.y
			waar(b._hoogste_ballon() >= hoog - 4.0, "de berekende hoogte klopt op %s: %s tegen %s" % [maat, b._hoogste_ballon(), hoog])
			if not groot: waar(b._pixel >= 1.0, "het portret past nog op %s" % maat)
			b.klaar.emit({})
			ruim_op()
	Staat.stel_in("grote_letters", false)

## Een blad dat dichtgaat hangt er nog tot het eind van het beeld. Zijn afscheid mocht de stem van het volgende blad niet afbreken.
func test_het_volgende_blad_houdt_zijn_stem() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	Geluid.stemmap = "res://verhaal/aflevering1/stemmen/"
	var b := _open(h, {"zeg": [["", "komma", "blij", "Daar gaan we."]]})
	b.klaar.connect(func(_u: Dictionary) -> void: _open(h, {"zeg": [["a1_dons_welkom_1", "dons", "blij", "Dag kuiken! Jij komt vast voor het vliegerfeest."]], "stil": true}), CONNECT_ONE_SHOT)
	b.call("_verder")
	await beelden(4)
	gelijk(h.blad().stand()["wie"], "dons", "het volgende blad")
	waar(Geluid.praat(), "Oma Dons praat door")
	h.blad().call("_stop")
	await beelden(2)
	waar(not Geluid.praat(), "en wie weggaat hoort niets meer")
	Geluid.stemmap = "res://stemmen/"
	ruim_op()

func test_een_spoor_staat_groot_in_beeld() -> void:
	for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 640)]:
		var h := await hoofd(maat)
		var b := _open(h, {"zeg": [["", "komma", "blij", "Kijk, een afdruk!"], {"id": "", "wie": "komma", "gevoel": "neutraal", "tekst": "Twee lange voetjes, netjes naast elkaar.", "plaat": "bewijs/afdruk_knol"}, ["", "komma", "blij", "Een spoor!"]]})
		waar(not b._kaartje.visible, "eerst niet")
		b.call("_verder")
		await beelden(3)
		waar(b._kaartje.visible and not b._portretten["komma"].visible, "het kaartje in plaats van het dier")
		var r: Rect2 = b._kaartje.get_global_rect()
		waar(r.size.x > 90.0 and r.position.y >= 0.0 and r.end.y <= b._ballonrand.get_global_rect().position.y, "past boven de ballon op %s: %s" % [maat, r])
		b.call("_verder")
		await beelden(3)
		waar(not b._kaartje.visible and b._portretten["komma"].visible, "en dan het dier weer")
		b.klaar.emit({})
		ruim_op()

func test_op_het_feest_is_het_licht() -> void:
	var h := await hoofd()
	var b := _open(h, {"zin": "Hoera!", "wie": "dons", "licht": true})
	waar(not b._sluier.visible, "geen schaduw over het strand")
	ruim_op()
