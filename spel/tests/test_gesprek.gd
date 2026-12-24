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
	gelijk(b.stand()["fase"], "luistert", "het kind is aan de beurt")
	b.call("_begin_luisteren")
	oor_zegt("uitslag", [[false, false, false, false], [true, true, true, true, true]], 1)
	gelijk(_uit, [{"keuze": 1, "hoe": "gelezen", "id": "weg"}], "met de id van de keuze")
	ruim_op()

func test_wie_slaapt_houdt_zijn_ogen_dicht() -> void:
	var h := await hoofd()
	var b := _open(h, {"met": "dons", "slaapt": true, "zeg": [["a", "dons", "slaap", "Zzz. Mijn bril."], ["b", "komma", "blij", "Zij praat in haar slaap."]], "kies": [{"id": "dag", "zin": ["k", "Slaap lekker, oma!"]}]})
	var p: PratendPortret = b.get("_portretten")["dons"]
	b.call("_verder")
	gelijk(p.gevoel, "slaap", "ook als Komma praat")
	b.call("_op_gebeurt", "goed")
	gelijk(p.gevoel, "slaap", "ook als het kind haar iets voorleest")
	ruim_op()

func test_een_zelfgekozen_naam_op_het_kaartje() -> void:
	var h := await hoofd()
	var b := h.leg_op("gesprek", {"figuren": FIG.merged({"draak": {"naam": "{draak}", "dier": "draak", "portret": "draak"}}), "zin": "Ik blaas zacht.", "wie": "draak"})
	gelijk(b.stand()["naam"], "Lauw", "geen haakjes in beeld")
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

## Het kind leest zelf: de zin staat er meteen helemaal, en er gaat niets vanzelf verder.
func test_de_tekst_staat_er_meteen_en_niets_gaat_vanzelf() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	var b := _open(h, {"zeg": [["", "komma", "blij", "Hoi, ik ben Komma."], ["", "dons", "blij", "Dag kuiken!"]]})
	waar(b.stand()["praat"], "hij is bezig")
	await beelden(2)
	var labels: Array = b._ballon.zin().get_children()
	gelijk(labels.map(func(l: Label) -> String: return l.text if l.visible and l.visible_ratio == 1.0 else "?"), ["Hoi,", "ik", "ben", "Komma."], "alle woorden")
	b._ballon.set_process(false)
	for i in 40: b._ballon._process(0.5)
	await beelden(2)
	gelijk([b.stand()["tekst"], _uit], ["Hoi, ik ben Komma.", []], "twintig tellen later staat er nog hetzelfde")
	b.call("_verder")
	gelijk(b.stand()["tekst"], "Dag kuiken!", "Verder kan meteen")
	b.call("_verder")
	gelijk(_uit, [{}], "en dan is het uit")
	ruim_op()

## Een echte vinger op het scherm: zo merken we het ook als er iets over de ballon heen ligt.
func _vinger(waar_: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = waar_
	e.global_position = waar_
	_vp.push_input(e, true)

## Zwoemel en zwoef bestaan niet: daar is nooit een opname van, dus dan vraagt het spel het aan de telefoon.
func test_een_woord_in_de_ballon_wordt_gespeld() -> void:
	for houd: bool in [false, true]:
		var h := await hoofd()
		var b := _open(h, {"zeg": [["", "dons", "blij", "Hier hoort een zwoemel in."], ["", "dons", "blij", "Zwoef je wel?"]], "kies": LANG})
		await beelden(3)
		var p: Vector2 = b.vlakken()["woord0_4"].get_center()
		_vinger(p, true)
		waar(Voorzeg.nu == null, "nog niets bij het neerzetten")
		if houd: b._process(LeesRonde.HOUD_S + 0.05)
		_vinger(p, false)
		gelijk([Hoofd.nu.stand().get("voorzeg", {}).get("woord"), b.stand()["tekst"]], ["zwoemel", "Hier hoort een zwoemel in."], "het woord wordt gespeld, en het verhaal gaat niet verder")
		_vinger(p, true)
		_vinger(p, false)
		gelijk([Voorzeg.nu.fase, Brug.verstuurd[-1]["soort"], Brug.verstuurd[-1]["tekst"], b.stand()["tekst"]], ["woord", "zeg", "zwoemel", "Hier hoort een zwoemel in."], "nog een tik: meteen het hele woord")
		past(h, "een woord gespeld")
		_vinger(b._ballon.get_global_rect().position + Vector2(5, 5), true)
		gelijk([b.stand()["tekst"], Voorzeg.nu], ["Zwoef je wel?", null], "een tik naast een woord gaat verder, en dan is het spellen uit")
		await beelden(3)
		gelijk(b.stand()["fase"], "luistert", "het kind is aan de beurt")
		oor_zegt("microfoon", [])
		p = b.vlakken()["woord0_1"].get_center()
		_vinger(p, true)
		if houd: b._process(LeesRonde.HOUD_S + 0.05)
		_vinger(p, false)
		gelijk([Voorzeg.nu.woord, Oor.nu, b.stand()["fase"]], ["zwoef", "klaar", "luistert"], "ook dan; het oor is even dicht")
		Voorzeg.nu.queue_free()
		await beelden(2)
		gelijk([Brug.verstuurd[-1]["soort"], b.get("pogingen")], ["luister", 0], "en luistert daarna verder")
		ruim_op()

## Het dier praat nog, het kind tikt op een woord en was daarna aan de beurt: eerst het woord, dan pas gaat de microfoon open.
func test_spellen_terwijl_het_dier_nog_praat() -> void:
	var h := await hoofd()
	Hoofd.rust = false
	var b := _open(h, {"zeg": [["", "dons", "blij", "Zwoef je wel?"]], "kies": LANG})
	waar(b._ballon.bezig(), "het dier praat")
	await beelden(3)
	b._help(0)
	gelijk([b._in_ronde, b.ronde._hulp_bij, Oor.nu, Voorzeg.nu.woord], [true, true, "klaar", "zwoef"], "de beurt begon, en het oor wacht")
	Voorzeg.nu.queue_free()
	await beelden(2)
	gelijk([b.stand()["fase"], Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "nu luistert het")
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
	tikken_mag = true                    # ook met tikken, dan staat er het meest
	for groot: bool in [false, true]:
		Staat.stel_in("grote_letters", groot)
		for maat: Vector2i in [Vector2i(360, 780), Vector2i(360, 720), Vector2i(360, 640), Vector2i(400, 640)]:
			var h := await hoofd(maat)
			var b := _open(h, {"met": "dons", "zeg": LANGE_ZEG, "kies": LANG})
			for i in LANGE_ZEG.size():
				await beelden(3)
				past(h, "zin %d op %s groot=%s" % [i, maat, groot])
				if i < LANGE_ZEG.size() - 1: b.call("_verder")
			for fase: String in ["luistert", "klaar", "tikken"]:
				if fase == "luistert": oor_zegt("microfoon", [])
				elif fase == "klaar": Brug.ontvang('{"soort":"afgebroken"}')
				elif fase == "tikken": Oor.geef_op()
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

## Komen de kaartjes erbij, dan schuift het naambordje in hetzelfde beeld mee: het ligt nooit over een zin.
func test_het_naambordje_schuift_meteen_mee() -> void:
	var h := await hoofd()
	var b := _open(h, {"zeg": [["a", "dons", "blij", "Dag kuiken!"], ["b", "dons", "neutraal", "Wat leggen we erbij?"]], "kies": [{"id": "x", "zin": ["k1", LANG[0]]}, {"id": "y", "zin": ["k2", LANG[1]]}, {"id": "z", "zin": ["k3", LANG[2]]}]})
	await beelden(4)
	b.call("_verder")
	var ergst := 0.0
	for i in 30:
		await beelden(1)
		if b._naam.visible: ergst = maxf(ergst, absf(b._naam.global_position.y + b._naam.size.y - 6.0 - b._ballonrand.global_position.y))
	waar(b._in_ronde, "de kaartjes liggen er")
	waar(ergst < 1.5, "elk beeld op zijn ballon (%s eenheden ernaast)" % ergst)
	ruim_op()
