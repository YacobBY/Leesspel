# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Een verhaal van groep 5 (Aflevering.niveau): kleinere letters, langere zinnen, en een brief van een paar bladen. Alles van E4 blijft zoals het was.

## Zo lang als de keuring (toets_e4.mjs, GRENZEN) het op dat niveau toelaat: drie kaartjes en een ballon.
const LANGST := {
	"B5": [["Zullen we eerst de brieven bezorgen en daarna gaan zwemmen?", "De baby van de molenaar slaapt gewoon door het onweer heen.", "Kunnen wij niet beter hier blijven wachten tot het donker is?"],
		"Vannacht waaide mijn allermooiste hoed weg, en daar woont nu een zeemeeuw in."],
	"M5": [["Heeft de politie eigenlijk al gezien dat er een taxi bij het circus staat?", "Eerlijk gezegd vind ik een parachute een slecht idee voor een olifant.", "De computer van de sterrenwacht heeft gisteren iets vreemds ontdekt."],
		"Gisteravond stond er opeens een kist voor mijn deur, zo zwaar dat vier ezels hem niet optilden."],
	"E5": [["Als wij vandaag nog vertrekken, zijn we op tijd voor de voorstelling van morgen.", "Het is toch logisch dat je een cadeau niet uitpakt voordat je echt jarig bent?", "Niemand begreep hoe de reusachtige ballon in het museum terecht was gekomen."],
		"De directeur van het theater beweert dat de piano vannacht vanzelf is gaan spelen, en ik geloof hem ook nog."]}
const BRIEF := ["Beste bakker, ik schrijf je vanaf een eiland, dus het is hier heel rustig.", "Gisteren at ik een citroen, en eergisteren ook al.", "De meeuwen brengen mij foto's van taarten, maar die kun je niet eten.",
	"Stuur daarom een brood, en doe er een kaars bij.", "Als het brood in zee valt, stuur dan meteen een tweede.", "Zodra ik een boot heb gebouwd, kom ik zelf betalen.", "Tot dan groet ik je uit de verte."]

var _uit := []

func test_letters_per_niveau() -> void:
	var h := await hoofd()
	gelijk([Stijl.maat_kind(), Stijl.maat_dier()], [24, 22], "E4 blijft zoals het was")
	for n: String in Stijl.MATEN:
		Stijl.niveau = n
		for m: int in Stijl.MATEN[n]: waar(m >= Stijl.KLEINST and m <= 28, "%s: %d" % [n, m])
		gelijk([Stijl.maat_kind(), Stijl.maat_dier()], [Stijl.MATEN[n][0], Stijl.MATEN[n][2]], n)
	ruim_op()
	h = await hoofd(Vector2i(600, 900))
	Stijl.niveau = "M5"
	gelijk([Stijl.maat_kind(), Stijl.maat_dier()], [24, 22], "op een tablet is er plaats genoeg: %s" % h.size)
	ruim_op()

func test_het_verhaal_zet_zijn_niveau_en_zet_het_terug() -> void:
	var afl := Aflevering.new()
	afl.gegevens = {"formaat": 2}
	gelijk(afl.niveau(), "E4", "staat er niets, dan E4")
	afl.gegevens["niveau"] = "M5"
	gelijk(afl.niveau(), "M5", "en anders wat er staat")
	var v := Verhaal.new()
	v.afl = Aflevering.laad("proef2")
	v.afl.gegevens["niveau"] = "M5"
	v._gestart = true
	v._zet_klaar()
	gelijk(Stijl.niveau, "M5", "de regie zet het")
	boom().root.add_child(v)
	v.free()
	gelijk(Stijl.niveau, "E4", "en na het verhaal is het weer gewoon")

func test_drie_lange_kaartjes_passen() -> void:
	for n: String in LANGST:
		for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(600, 900)]:
			for groot: bool in [false, true]:
				var h := await hoofd(maat)
				Stijl.niveau = n
				Staat.boek.get_or_add("instellingen", {})
				Staat.stel_in("grote_letters", groot)
				var b := h.leg_op("lezen", {"zinnen": LANGST[n][0], "vraag": LANGST[n][1], "wie": "muis"})
				await beelden(3)
				var wat := "%s %s%s" % [n, maat, " groot" if groot else ""]
				waar(b._vel.global_position.y >= 0.0, "%s: het vel past in beeld (%s)" % [wat, b._vel.global_position.y])
				for k: LeesKaart in b.ronde.kaarten.get_children():
					var m: int = k.zin.get_child(0).get_theme_font_size("font_size")
					waar(m >= Stijl.KLEINST, "%s: letters van %d" % [wat, m])
					waar(k.size.y >= LeesKaart.hoogte(k.zin.zin, k.size.x, false, m) - 1.0, "%s: de kaart is hoog genoeg" % wat)
				waar(b._ballon.zin().get_child(0).get_theme_font_size("font_size") >= Stijl.KLEINST, wat + ": de ballon")
				past(h, wat)
				Staat.stel_in("grote_letters", false)
				ruim_op()

func test_korte_zinnen_houden_hun_letters() -> void:
	var h := await hoofd()
	Stijl.niveau = "M5"
	var b := h.leg_op("lezen", {"zinnen": ["Ik wil koek.", "Ga maar naar huis."], "vraag": "Wat wil je?", "wie": "muis"})
	await beelden(2)
	gelijk(b.ronde.kaarten.get_child(0).zin.get_child(0).get_theme_font_size("font_size"), Stijl.MATEN["M5"][0], "er hoeft niets te krimpen")
	ruim_op()

func _brief(h: Hoofd, regels: Array, erbij := {}) -> Scherm:
	_uit = []
	var g := {"soort": "brief", "titel": "Een brief", "wie": "muis", "regels": range(regels.size()).map(func(i: int) -> Array: return ["r%d" % i, regels[i]])}
	g.merge(erbij, true)
	var b := h.leg_op("leesding", g)
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	return b

func test_een_lange_brief_gaat_over_bladen() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(360, 780), Vector2i(540, 760)]:
		var h := await hoofd(maat)
		Stijl.niveau = "M5"
		var b := _brief(h, BRIEF, {"na": [["n", "muis", "blij", "Arme man."]]})
		await beelden(2)
		var bladen: Array = b._bladen
		waar(bladen.size() >= 2 and bladen.size() <= 4, "%s: %s bladen" % [maat, bladen])
		var rij := []
		for v: Vector2i in bladen:
			rij.append_array(range(v.x, v.y))
			waar(v.y - v.x <= 4, "%s: hoogstens vier regels op een blad" % maat)
		gelijk(rij, range(BRIEF.size()), "%s: elke regel precies een keer" % maat)
		for i in bladen.size():
			gelijk(b.ronde.teksten(), BRIEF.slice(bladen[i].x, bladen[i].y), "blad %d" % i)
			waar(b._bord.position.y >= 0.0 and b._bord.position.y + b._bord.size.y <= b._ballonrand.global_position.y + 1.0, "%s, blad %d: het bord staat boven de ballon" % [maat, i])
			var p: Control = b._portretten.values()[0]
			var onder: float = b.ronde.kaarten.get_global_rect().end.y - h.global_position.y
			waar(not p.visible or p.position.y >= onder - 2.0, "%s, blad %d: wie er praat staat niet voor de letters: %s, letters tot %s" % [maat, i, p.position.y, onder])
			for k: LeesKaart in b.ronde.kaarten.get_children(): waar(k.zin.get_child(0).get_theme_font_size("font_size") >= Stijl.KLEINST, "letters")
			past(h, "%s blad %d" % [maat, i])
			gelijk(b.stand()["fase"], "luistert", "%s: het kind leest meteen door" % maat)
			gelijk(_uit, [], "nog niet klaar")
			lees_zin(b.ronde, 0)
			await beelden(3)
		gelijk(b.stand()["fase"], "spreekt", "na het laatste blad zegt het maatje er iets over")
		b.call("_verder")
		gelijk(_uit, [{"hoe": BRIEF.map(func(_z: String) -> String: return "gelezen")}], "%s: alle regels geteld" % maat)
		ruim_op()

func test_weg_halverwege_is_niet_uit() -> void:
	var h := await hoofd()
	Stijl.niveau = "M5"
	var b := _brief(h, BRIEF)
	lees_zin(b.ronde, 0)
	await beelden(2)
	gelijk(b._nr, 1, "op het tweede blad")
	waar(b.terug(), "terug")
	gelijk(_uit, [{}], "de brief is niet uit")
	ruim_op()

func test_op_e4_bladert_er_niets() -> void:
	var h := await hoofd()
	var b := _brief(h, ["Een.", "Twee.", "Drie.", "Vier."])
	gelijk(b._bladen, [Vector2i(0, 4)], "vier regels op een blad")
	gelijk(b._bord.bladen, 1, "en geen blaadjes onderaan")
	gelijk(b._letters, Vector2i.ZERO, "de letters van E4")
	ruim_op()

## Een langzame lezer staat midden in een lange zin even stil: in groep 5 mag dat langer, en hoe meer er nog komt hoe langer.
func test_langer_nadenken_in_een_lange_zin() -> void:
	const LANG := ["Weet jij nog wie er gisteren bij de brug stond?", "Kom maar mee."]
	for rij: Array in [["E4", 6, 4.4, 4.7], ["E5", 6, 6.8, 7.2], ["E5", 8, 5.8, 6.2], ["E5", 9, 4.8, 5.2]]:       # [niveau, zoveel woorden gehoord, dan nog stil, dan klaar]
		var h := await hoofd()
		Stijl.niveau = rij[0]
		_uit = []
		var b := h.leg_op("lezen", {"zinnen": LANG, "vraag": "Wie was dat?", "wie": "muis"})
		b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
		await beelden(2)
		b.ronde._lees_over = 0.0
		oor_zegt("microfoon", [])
		var al := range(10).map(func(i: int) -> bool: return i < int(rij[1]))
		oor_zegt("tussen", [al, [false, false, false], range(5).map(func(_i: int) -> bool: return false)], -1, "", [{"doorgelezen": false}])
		var wat := "%s, %d woorden" % [rij[0], rij[1]]
		for i in int(rij[2] / 0.1): b.ronde._process(0.1)
		waar(b.ronde._rondt < 0.0, wat + ": het kind krijgt de tijd")
		gelijk(b.ronde.kaart(0).zin.gloei, int(rij[1]), wat + ": en het volgende woord gloeit")
		for i in int((rij[3] - rij[2]) / 0.1) + 1: b.ronde._process(0.1)
		waar(b.ronde._rondt >= 0.0, wat + ": dan rondt het af")
		ruim_op()

## Ook na het eerste woord alleen: er is nog geen kaartje gekozen, en het kind kijkt naar het lange woord dat erna komt.
func test_nadenken_na_een_woord() -> void:
	for rij: Array in [["E4", 2.9, 3.2], ["E5", 6.8, 7.2]]:
		var h := await hoofd()
		Stijl.niveau = rij[0]
		var b := h.leg_op("lezen", {"zinnen": ["Toevallig weet ik precies waar hij woont.", "Kom maar mee."], "vraag": "Wie was dat?", "wie": "muis"})
		await beelden(2)
		b.ronde._lees_over = 0.0
		oor_zegt("microfoon", [])
		oor_zegt("tussen", [range(7).map(func(i: int) -> bool: return i == 0), [false, false, false], [false, false, false, false]], -1, "", [{"doorgelezen": false}])
		for i in int(rij[1] / 0.1): b.ronde._process(0.1)
		waar(b.ronde._rondt < 0.0, "%s: het luistert nog" % rij[0])
		for i in int((rij[2] - rij[1]) / 0.1) + 1: b.ronde._process(0.1)
		waar(b.ronde._rondt >= 0.0, "%s: en nu niet meer" % rij[0])
		ruim_op()

## Een los "'s" blijft bij zijn woord: "'s nachts" staat nooit half op de ene en half op de andere regel, en de hoogte klopt nog.
func test_s_nachts_breekt_niet_af() -> void:
	var h := await hoofd()
	var zinnen := ["Bol, wat voor koek bak jij 's nachts?", "'s Avonds steekt Lauw de lantaarns aan, zodat ik de put terugvind.", "Kom maar dichterbij. Ik brand voor iedereen die 's nachts verdwaalt."]
	var schoof := 0
	for tekst: String in zinnen:
		var z := LeesZin.maak(tekst, 24)
		h.add_child(z)
		for breed in range(150, 420, 9):
			z.custom_minimum_size.y = 0.0
			z.size = Vector2(breed, 0)
			await beelden()
			await beelden()
			var k := z.get_children()
			for i in k.size() - 1:
				if k[i].text != "'s": continue
				gelijk(k[i].position.y, k[i + 1].position.y, "%s bij %d breed" % [tekst, breed])
				if i > 0 and k[i].position.x == 0.0 and k[i - 1].position.x + k[i - 1].size.x + LeesZin.tussen(24) + k[i].size.x <= breed: schoof += 1
			waar(k.all(func(w: Control) -> bool: return w.position.x + w.size.x <= breed + 0.5 or w.position.x == 0.0), "alles past in %d" % breed)
			gelijk(k[-1].position.y + k[-1].size.y, LeesZin.hoogte(tekst, 24, breed), "de hoogte bij %d" % breed)
			waar(z.size.y >= k[-1].position.y + k[-1].size.y - 0.5, "de zin is zo hoog als zijn regels bij %d" % breed)
		z.queue_free()
	waar(schoof > 3, "het kwam ook echt voor: %d" % schoof)
	ruim_op()
