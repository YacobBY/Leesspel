# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het kind leest iets voor en het oor verstaat het niet, of de microfoon doet niet mee. Dan komt er altijd gauw een antwoord, en gaat het verhaal na twee
## keer door. Las het alleen de ballon hardop, dan gebeurt er juist niets.

const BALLON := "Zoek sporen bij de slaapsteen, en vraag het rond."      # 9 woorden
const KIES := ["Vertel nog eens over het windlied.", "Weet je waar je bril is, oma?", "Wie liet de wind slapen, denk je?"]

var _uit := []

func _open(h: Hoofd, kies := KIES) -> Scherm:
	_uit = []
	Staat.stel_in("mic_gevraagd", true)
	Staat.stel_in("liever_tikken", false)
	var b := h.leg_op("gesprek", {"zeg": [["", "gans", "blij", BALLON]], "kies": kies})
	b.klaar.connect(func(u: Dictionary) -> void: _uit.append(u))
	oor_zegt("microfoon", [])
	return b

func _rij(n: int, raak := []) -> Array:
	var a := []
	a.resize(n)
	a.fill(false)
	for i: int in raak: a[i] = true
	return a

func _hoort(ballon := [], k1 := []) -> Array:
	return [_rij(6, k1), _rij(7), _rij(7), _rij(9, ballon)]

## Het kind praat s seconden; het oor hoort steeds hetzelfde.
func _praat(b: Scherm, s: float, wat: Array) -> void:
	for i in roundi(s * 10.0):
		b.ronde._ruis = 0.01                 # een proef praat altijd even hard: anders is dat de ruis van de kamer
		oor_zegt("tussen", wat)
		b.ronde._process(0.1)

func _stil(b: Scherm, s: float) -> void:
	for i in roundi(s * 10.0): b.ronde._process(0.1)

## Stil tot de ronde de beurt afrondt, hoogstens s seconden. Geeft hoe lang dat duurde.
func _tot_klaar(b: Scherm, s: float) -> float:
	var n := _klaar()
	for i in roundi(s * 10.0):
		if _klaar() > n: return i * 0.1
		b.ronde._process(0.1)
	return s

func _klaar() -> int:
	return Brug.verstuurd.filter(func(m: Dictionary) -> bool: return m["soort"] == "klaar").size()

func test_een_keer_niet_verstaan_en_het_dier_vraagt_het() -> void:
	tikken_mag = true
	for los: Array in [[], [3]]:             # niets, of een los woordje dat toevallig ook in de ballon staat
		var h := await hoofd()
		var b := _open(h)
		_stil(b, 1.0)
		_praat(b, 2.5, _hoort(los))
		_stil(b, 3.6)
		if los.is_empty(): gelijk(_klaar(), 0, "het kind kan de ballon nog in stilte lezen: daar praten we niet doorheen")
		_stil(b, 3.0)
		gelijk(_klaar(), 1, "maar dan is het zijn beurt geweest (%s)" % [los])
		oor_zegt("uitslag", _hoort(los), -1, "knop")
		gelijk([b.get("pogingen"), b.stand()["fase"], b.stand()["tekst"] != BALLON], [1, "luistert", true], "nog een keer, en meteen weer luisteren")
		oor_zegt("microfoon", [])
		_stil(b, 1.0)
		var nieuw: int = str(b.stand()["tekst"]).split(" ").size()
		_praat(b, 2.5, [_rij(6), _rij(7), _rij(7), _rij(nieuw, [2] if los else [])])
		_stil(b, nieuw)
		gelijk(_klaar(), 2, "de tweede keer net zo")
		oor_zegt("uitslag", [_rij(6), _rij(7), _rij(7), _rij(nieuw)], -1, "knop")
		gelijk(b.stand()["fase"], "tikken", "en dan wijst het zijn zin aan")
		ruim_op()

func test_met_een_kaartje_gaat_het_na_twee_keer_door() -> void:
	var h := await hoofd()
	var b := _open(h, ["Dag Oma Dons, daar ben ik!"])
	for i in 2:
		oor_zegt("microfoon", [])
		var n: int = str(b.stand()["tekst"]).split(" ").size()
		_praat(b, 2.5, [_rij(6), _rij(n)])
		var s := _tot_klaar(b, 30.0)
		waar(s <= maxf(LeesRonde.NIETS_NA, n - 2.5) + 0.3, "keer %d: %s s na het lezen komt er een antwoord" % [i + 1, s])
		oor_zegt("uitslag", [_rij(6), _rij(n)], -1, "knop")
	gelijk(_uit, [{"keuze": 0, "hoe": "vanzelf"}], "nooit vast")
	ruim_op()

func test_de_ballon_gelezen_en_dan_stil() -> void:
	var h := await hoofd()
	var b := _open(h)
	for i in 5: _praat(b, 0.5, _hoort(range(i + 1)))
	_stil(b, 15.0)
	gelijk([_klaar(), b.get("pogingen")], [0, 0], "halverwege de ballon: het kind mag nadenken")
	_praat(b, 0.8, _hoort(range(5)))
	_stil(b, 5.0)
	gelijk(_klaar(), 0, "nog een stukje dat niet te verstaan was: dat is de rest van de ballon")
	_praat(b, 2.5, _hoort(range(5)))
	_stil(b, 4.0)
	gelijk(_klaar(), 1, "maar zoveel meer dan de ballon was zijn eigen zin")
	oor_zegt("uitslag", _hoort(range(5)), -1, "knop")
	gelijk(b.get("pogingen"), 1, "en die telt")
	ruim_op()

func test_een_kuch_telt_niet() -> void:
	var h := await hoofd()
	var b := _open(h)
	_stil(b, 10.0)
	for i in 4:
		_praat(b, 0.4, _hoort())
		_stil(b, 5.5)
		b.ronde._zonder = 0.0                # anders zegt het dier intussen "neem de tijd"
	gelijk(_klaar(), 0, "daar gaat het oor niet voor dicht, ook niet na vier keer")
	oor_zegt("uitslag", _hoort(), -1, "te lang")
	gelijk([b.get("pogingen"), b.stand()["fase"]], [0, "luistert"], "en het is geen poging")
	ruim_op()

## Een kind dat fluistert: wij horen het bijna niet, het oor wel.
func test_heel_zacht_telt_ook() -> void:
	var h := await hoofd()
	var b := _open(h)
	_stil(b, 9.0)
	for i in 25:
		b.ronde._praat = true
		b.ronde._sprak = true
		b.ronde._process(0.1)
	b.ronde._praat = false
	var s := _tot_klaar(b, 20.0)
	waar(s < 4.0, "even gauw een antwoord: %s s" % s)
	oor_zegt("uitslag", _hoort(), -1, "knop")
	gelijk(b.get("pogingen"), 1, "en het telt")
	ruim_op()

## Een kind dat woord voor woord leest en lang nadenkt: het eerste woord blijft staan, en niemand vraagt iets.
func test_een_woord_en_dan_nadenken() -> void:
	var h := await hoofd()
	var b := _open(h)
	_stil(b, 9.5)
	_praat(b, 0.4, _hoort([], [0]))
	_stil(b, 5.0)
	gelijk(_klaar(), 1, "het oor rondt af")
	oor_zegt("uitslag", _hoort([], [0]), -1, "knop")
	gelijk([b.get("pogingen"), b.stand()["fase"], b.stand()["tekst"]], [0, "luistert", BALLON], "maar er gebeurt niets")
	oor_zegt("microfoon", [])
	_praat(b, 2.0, _hoort([], [1, 2, 3]))
	oor_zegt("uitslag", _hoort([], [1, 2, 3]), -1, "stilte")
	gelijk(_uit, [{"keuze": 0, "hoe": "gelezen"}], "en samen is het genoeg")
	ruim_op()

# ------------------------------------------------------------------ de microfoon

func _fout(waarom: String) -> void:
	var nr := 0
	for m in Brug.verstuurd: if m["soort"] == "luister": nr = m["nr"]
	Brug.ontvang(JSON.stringify({"soort": "oorfout", "nr": nr, "fout": "microfoon", "waarom": waarom}))

func test_een_keer_bezet_en_de_volgende_zin_weer_voorlezen() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _open(h)
	_fout("NotReadableError: Could not start audio source")
	await beelden(2)
	var kn: Dictionary = h.stand()["knoppen"]
	gelijk([b.stand()["fase"], b.stand()["waarom"], kn.has("zin1"), Staat.instelling("liever_tikken")], ["tikken", "bezet", true, false], "deze zin met tikken")
	b.ronde.tik_zin(0)
	b = _open(h)
	gelijk([b.stand()["fase"], Oor.nu], ["luistert", "luistert"], "de volgende zin luistert het weer, zonder tik")
	ruim_op()

## Sommige browsers openen de microfoon niet zonder tik. Dan komt de knop, en die vraagt het opnieuw.
func test_de_browser_wil_een_tik() -> void:
	tikken_mag = true
	var h := await hoofd()
	var b := _open(h)
	_fout("NotAllowedError: needs a user gesture")
	await beelden(2)
	var kn: Dictionary = h.stand()["knoppen"]
	gelijk([b.stand()["fase"], kn.has("lees"), b.stand()["kop"]], ["klaar", true, "Tik eerst op Lees voor."], "de knop")
	past(h, "tik eerst")
	b.ronde._tik_lees()
	gelijk([b.stand()["fase"], Brug.verstuurd[-1]["soort"]], ["luistert", "luister"], "nu met een tik")
	_fout("NotAllowedError: Permission denied")
	gelijk([b.stand()["fase"], Oor.nu, Oor.mic_nee, Staat.instelling("liever_tikken")], ["tikken", "geen", "geweigerd", false], "ook na een tik niet: dan is het zo")
	b.klaar.emit({})
	b = _open(h)
	gelijk(b.stand()["fase"], "tikken", "en dan vragen we het niet elke zin")
	Oor.mic_nee = ""
	ruim_op()
