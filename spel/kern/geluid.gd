# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Alle geluid. De bestanden komen uit gereedschap/geluid/maak.py; wat er is, en wat je waar hoort, staat in geluid/lijst.json.
##
##   Geluid.speel("plons")            # res://geluid/plons.ogg; "stap_gras" kiest zelf een van stap_gras_1 en _2
##   Geluid.stap()                    # een voetstap die past bij de plek
##   Geluid.sfeer("water")            # wat de plek vraagt (plek.json); de plek kan in lijst.json haar eigen laag hebben. "" = stil
##   Geluid.muziek("feest")           # alleen voor het slotfeest; "vanzelf" = op de titel het titelwijsje, verder niets
##   if Geluid.stem("a1_dons_wind_1"): await Geluid.stem_klaar      # dierentaal van wie die zin zegt; een kindzin: het dier van het kind
##                                    # staat "gewone stem" aan (Stemmen), dan de opname van die zin, als die er is
##   Geluid.stem("woord/vlieger")     # de hulp bij een woord: het enige dat je verstaat; false = daar is geen opname van
##   Geluid.stem("letter/h")          # de naam van een letter ("haa"), net zo
##   Geluid.dier("komma", "blij", 5)  # dierentaal bij een tekst zonder id: een figuur, "speler" of een dier ("gans")
##   Geluid.wijsje(6, "bos")          # het molentje: een paar zachte klokjes in de toonsoort van het gebied
##   Geluid.toon("tinkel", 7, -14.0)  # een geluid zeven halve tonen hoger
##   Geluid.eigen("lhmhl", "put")     # het wijsje van het kind (aflevering 5)
##   Geluid.erbij("p-afl2")           # een pakket is open: zijn geluid doet mee
##   Geluid.zwijg()                   # de stem houdt op
##   Geluid.galm = true               # onder in een put: alles klinkt nog een keer of twee na, zachter (plek.json "galm"). Een stem van heel diep galmt altijd
##   Geluid.zet_aan("achtergrond", false)      Geluid.staat_aan("muziek")      # de schakelaars: "geluid" (alles), "dierengeluiden",
##                                    # "achtergrond" (de laag en de losse geluidjes) en "muziek"; ze staan aan tot iemand ze uitzet
##
## Geen dier zegt iets verstaanbaars, tenzij een grote de gewone stem kiest: het kind leest zelf. De zinnetjes in dierentaal (gereedschap/geluid/taal.py)
## zitten samen in taal.bin.
##
## Op een plek klinkt geen muziek: alleen een zachte laag, heel af en toe iets kleins, en op een paar plekken iets eigens.
##
## Terwijl het oor luistert (demp(true), dat doet Oor zelf) is ALLES stil, anders hoort het oor het spel. Alles zakt samen weg in
## ZAKT s; de microfoon telt pas na STIL_MS. Daarna komt de laag in een seconde terug. Een geluid dat tijdens het luisteren
## gevraagd wordt valt weg, of klinkt er vlak na. Praat er een stem of klinkt er een deuntje, dan zakt de rest.
##
## Waarom geen gewone `loop`: in de browser speelt Godot een geluid als sample af, en dan is een lus een nieuwe start na het
## einde, dus met een gat (4.7.2, SampleNode.restart). Daarom start Band elke ronde zelf, terwijl de vorige nog uitklinkt.
## En elke AudioStream die ooit speelde houdt in de browser zijn uitgepakte geluid vast, voor altijd. Lange stukken en
## stemmen gaan daarom door een paar vaste streams (Band.vul), die telkens nieuwe inhoud krijgen.

signal stem_klaar(zin_id: String)

const SOORTEN: Array[String] = ["ogg", "wav", "mp3"]
## Zo snel zakt alles weg als het oor gaat luisteren (s) ...
const ZAKT := 0.3
## ... en zo lang wacht de pagina dan nog met luisteren (ms): het wegzakken, en wat er nog onderweg is naar de luidspreker.
const STIL_MS := 450
const TERUG := 1.0
## Tussen twee plekken: eerst de oude laag weg, dan de nieuwe.
const WEG := 0.7
## Wat er overblijft van [muziek, sfeer] als er een stem praat of een deuntje klinkt.
const ONDER_STEM := [0.25, 0.4]
const ONDER_DEUN := [0.12, 0.6]
## s tussen twee losse geluidjes; en na het binnenkomen. Vlak na iets anders komt er nooit een.
const RUST := [16.0, 45.0]
const RUST_EERST := [8.0, 20.0]
const RUST_NA := 4000                 ## ms
## s tot het eigen geluid van een plek, en daarna.
const EIGEN_NA := [22.0, 45.0]
const EIGEN_WEER := [100.0, 220.0]
## In aflevering 1 slaapt de wind tot deze vlag; daarna waait het buiten af en toe. Elke andere aflevering zegt het zelf (Aflevering.waait).
const WIND := "wind_terug"
## De vijf tonen van het molentje, per gebied (halve tonen boven de c).
const LADDER := {"dorp": [7, 9, 11, 14, 16], "water": [2, 4, 6, 9, 11], "bos": [0, 4, 7, 9, 12], "heuvels": [5, 7, 9, 12, 14],
	"diep": [4, 7, 9, 11, 14], "hoog": [4, 7, 9, 11, 14], "feest": [-2, 2, 5, 7, 10]}
const LOOPJE := [2, 1, 3, 0]
const WIJSJE_DB := -8.0
## Het eigen wijsje van het kind: drie hoogten (halve tonen), en per ding [geluid, toonhoogte, dB]. Kikkers zingen elke hoogte zelf: noot_l, noot_m, noot_h.
const HOOGTE := {"l": 0, "m": 4, "h": 7}
const WIJSJE_MS := 340
const KLANK := {"put": ["tinkel", 1.0, -6.0], "trein": ["toeter", 1.0, -6.0], "kikker": ["noot_", 1.0, 0.0], "blad": ["noot_", 1.0, -4.0]}
## Dierentaal: tot zoveel woorden is een zin kort, of middel; en welk gevoel een dier leent als het dat zelf niet heeft.
const KORT := 3
const MIDDEL := 7
const DIEP := "res://geluid/gat_echo.ogg"      ## de stem van een figuur met `ver`
const LEEN := {"slaap": "sip", "boos": "sip", "lacht": "blij", "schrik": "blij", "denkt": "vraag", "vraag": "neutraal", "sip": "neutraal", "blij": "neutraal"}
## Zijn alle zinnetjes van een soort geweest, dan komen ze terug in een iets andere toon.
const TOON: Array[float] = [1.0, 1.045, 0.96]
## De woorden van aflevering 1; elke latere aflevering heeft er alleen bij wat hier niet in staat.
const WOORDEN := "res://verhaal/aflevering1/stemmen/"
## Andere namen die een plek kan gebruiken.
const OOK := {"kwek": "kwak", "kikker": "kwaak", "eend": "kwak", "muis": "piepmuis", "hond": "woef", "poes": "miauw", "hup": "hupplof",
	"gans": "gak", "konijn": "snuif", "vos": "kef", "wind": "windvlaag", "stap": "stap_gras", "deurbel": "winkelbel", "kraak": "krak",
	"water": "plonsje", "hout": "klop", "sleutel": "slot", "lees": "papier", "brief": "papier", "stof": "poef", "bliep": "piep",
	"veer": "boing", "bal": "stuiter", "fluit": "schuiffluit_op", "vuur": "knisper", "blaf": "woef", "zoem": "bij", "fluister": "ritsel",
	"glans": "tover", "weg": "hoeven",
	"glinster": "tover", "oehoe": "uil", "boem": "bonk", "bons": "bonk", "toet": "toeter", "misthoorn": "scheepshoorn", "krijs": "meeuw",
	"trippel": "hoeven", "tok": "specht", "haan": "kukeleku", "schaap": "bee", "ezel": "ia", "schep": "graaf", "muziek": "draaiorgel",
	"motor": "pruttel", "snurkt": "snurk", "gong": "klok", "sis": "stoom", "scheur": "papier", "schrik": "oei", "hoi": "hee"}

## Zegt een dier dat er iets te horen is, dan hoort het kind dat ook: zin -> [geluid, dB]. Zonder dat zoekt een kind naar iets wat er niet is.
const HOOR := {"a1_lees_flesbrief_na_2": ["snurk", -8.0], "a1_schildpad_wind_1": ["windvlaag", 0.0], "a3_ding_kas_tent_snurkt_kijk_1": ["snurk", 0.0],
	"a3_draak_sst_2": ["snurk", 0.0], "a3_ding_drakentoren_draak_kijk_slaapt_1": ["snurk", 0.0], "a3_ding_drakentoren_draak_kijk_naam_1": ["snurk", 0.0],
	"a3_ding_ruine_draak_kijk_slaapt_1": ["snurk", -4.0], "a3_ding_ruine_draak_kijk_naam_1": ["snurk", -4.0], "a5_ding_emmer_boem_1": ["plonsje", 0.0],
	"a5_ding_emmer_koor_1": ["plonsje", 0.0], "a6_aankomst_station_tijd_1": ["tiktak", 0.0]}

## Muziek of sfeer die eindeloos doorgaat: deel na deel, waarbij het vorige deel nog uitklinkt onder het begin van het volgende.
class Band extends Node:
	var wat := ""                    ## wat er nu op staat, "" = niets
	var wil := ""                    ## wat erop moet; bij een verschil zwelt het oude eerst af
	var luid := 0.0                  ## 0 tot 1
	var deel := ""                   ## "" = pauze
	var klok := 0.0
	var duur := 0.0
	var db := 0.0
	var gegevens := {}               ## naam -> {"duur": s, "delen": [...], "pad": "..%s.."}
	var pauze := Vector2.ZERO        ## na 4 tot 6 delen zo lang stil (s)

	var _spelers: Array[AudioStreamPlayer] = []
	var _om := 0
	var _vast := {}                  ## nummer van het deel -> AudioStreamOggVorbis die blijft bestaan
	var _tot_pauze := 0
	var _loopt := false
	var _bezig := 0.0                ## s die het uitpakken net kostte: toen klonk het nieuwe deel nog niet

	func _ready() -> void:
		for i in 2:
			_spelers.append(AudioStreamPlayer.new())
			add_child(_spelers[i])

	func stap(dt: float, doel: float, op: float, neer: float) -> void:
		var half := minf(dt * 0.5, 0.02)          # begin liever een half beeld te vroeg dan een heel beeld te laat
		var speelde := dt - _bezig
		_bezig = 0.0
		if wil != wat: doel = 0.0
		luid = move_toward(luid, doel, dt / (op if doel > luid else neer))
		if luid <= 0.0 and wil != wat: _wissel()
		if wat == "": return
		if luid <= 0.0 and doel <= 0.0:
			if _loopt: for p in _spelers: p.stop()
			_loopt = false                       # `klok` blijft staan: straks gaan we hier verder
			return
		if not _loopt:
			_loopt = true
			for p in _spelers: p.volume_db = -80.0
			if deel != "" and klok < duur - 1.0: _speel(klok)
			speelde = 0.0
		var v := db + linear_to_db(maxf(luid, 0.0001))
		if absf(v - _spelers[0].volume_db) > 0.05:      # elke keer zetten is in de browser een aanroep naar JavaScript
			for p in _spelers: p.volume_db = v
		klok += speelde
		if klok >= duur - half:
			klok = 0.0
			_volgend()

	func _wissel() -> void:
		for p in _spelers: p.stop()
		_loopt = false
		wat = wil
		deel = ""
		klok = 0.0
		duur = 0.0
		_tot_pauze = randi_range(4, 6)
		if wat != "": _kies(gegevens[wat]["delen"][0])

	func _volgend() -> void:
		var delen: Array = gegevens[wat]["delen"]
		_tot_pauze -= 1
		if _tot_pauze <= 0 and pauze.y > 0.0 and deel != "":
			_tot_pauze = randi_range(4, 6)
			deel = ""
			duur = randf_range(pauze.x, pauze.y)
			return
		var kan := delen.filter(func(d: String) -> bool: return d != deel) if delen.size() > 1 else delen
		_kies(delen[0] if deel == "" else kan.pick_random())
		_speel(0.0)

	func _kies(d: String) -> void:
		var nu := Time.get_ticks_usec()
		deel = d
		duur = gegevens[wat]["duur"]
		var i: int = gegevens[wat]["delen"].find(d)
		if not _vast.has(i): _vast[i] = AudioStreamOggVorbis.new()
		vul(_vast[i], gegevens[wat]["pad"] % d)
		_bezig = (Time.get_ticks_usec() - nu) / 1000000.0

	func _speel(vanaf: float) -> void:
		var p := _spelers[_om]
		_om = 1 - _om
		p.stream = _vast[gegevens[wat]["delen"].find(deel)]
		p.play(vanaf)

	## Zet andere inhoud in een stream die blijft bestaan. In de browser vervangt dat ook het uitgepakte geluid.
	static func vul(s: AudioStreamOggVorbis, pad: String) -> void:
		if s.get_meta("pad", "") == pad: return
		s.set_meta("pad", pad)
		s.packet_sequence = (load(pad) as AudioStreamOggVorbis).packet_sequence
		if OS.has_feature("web"): AudioServer.register_stream_as_sample(s)

var aan := true:
	set(w):
		aan = w
		_zet_hoofd(_hoofd)
## Gevraagde geluiden die niet bestaan.
var mist: Array[String] = []

## Waar de losse woorden en de letternamen staan (woord/<woord>.ogg, letter/<letter>.ogg); het verhaal zet hier zijn eigen map.
var stemmap := "res://stemmen/"

var _lijst := {}
var _muziek := Band.new()
var _sfeer := Band.new()
var _keus := "vanzelf"
var _plek_sfeer := ""
var _weer := ""
var _sfeer_beeld := -1
var galm := false                  ## op deze plek galmt het
var _na: Array[AudioStreamPlayer] = []      ## die spelen de naklank; en wat er nog moet klinken: [wanneer (ms), stream, toonhoogte, dB, is het een stem]
var _na_rij: Array[Array] = []
var _na_beurt := 0
var _hoofd := 1.0                  ## de hoofdkraan: 1 = open, 0 = dicht (het oor luistert)
var _kas := {}
var _spelers: Array[AudioStreamPlayer] = []
var _beurt := 0
var _laatst := {}                 ## naam -> welke van de rij het laatst klonk
var _stem: AudioStreamPlayer
var _stem_vast := AudioStreamOggVorbis.new()
var _stem_id := ""
var _stem_tot := 0
var _stem_zakt := false           ## de stem is afgebroken en zakt nog even weg
var _deun_tot := 0
var _gedempt := false
var _straks := ["", 0]            ## gevraagd terwijl het oor luisterde
var _los_over := 12.0
var _eigen_over := INF
var _los_plek := ""
var _laatst_ms := -10000          ## toen klonk er voor het laatst iets dat het spel vroeg
var _rij: Array[Array] = []       ## [wanneer (ms), naam, toonhoogte, dB]: het wijsje
var _taal := {}                   ## taal.json: {"kop", "stem": {wie: {gevoel: {lengte: [[begin, bytes], ...]}}}, "dier": {dier: wie}}
var _taal_van := {}               ## figuur -> "taal_afl2": in welk bestand zijn stem zit; wie er niet in staat zit in "taal"
var _taal_kop := {}               ## "taal_afl2" -> hoe lang de Ogg-kop daarin is
var _zinnen := {}                 ## zin-id -> [wie, gevoel, woorden, de hoeveelste van dat soort, de gekozen namen erin: ["wagon"]]
var _zinnen_van := ""             ## de aflevering waar die uit komen
var _keer := 0
var _vorige_us := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_lijst = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/lijst.json"))
	_leg_klaar(_lijst)
	_taal = JSON.parse_string(FileAccess.get_file_as_string("res://geluid/taal.json"))
	for f in DirAccess.get_files_at("res://geluid"): if f.begins_with("geluid_") or f.begins_with("taal_"): erbij(f.get_basename().get_slice("_", 1))      # editor en proeven
	_muziek.db = _lijst["in_spel"]["muziek"]
	_muziek.pauze = Vector2(20.0, 45.0)
	_sfeer.db = _lijst["in_spel"]["sfeer"]
	add_child(_muziek)
	add_child(_sfeer)
	for i in 8: _spelers.append(_speler())
	for i in 4: _na.append(_speler())
	_stem = _speler()
	_stem.finished.connect(_stem_af)
	aan = staat_aan("geluid")
	Staat.instelling_veranderd.connect(_op_instelling)

func staat_aan(wat: String) -> bool:
	return bool(Staat.instelling(wat, Staat.instelling("stemmen", true) if wat == "dierengeluiden" else true))      # zo heette het eerst

## Klinken de dieren als mensen? Los van "dierengeluiden": dat is de dierentaal.
func gewone_stem() -> bool:
	return bool(Staat.instelling("gewone_stem", false))

func zet_aan(wat: String, ja: bool) -> void:
	Staat.stel_in(wat, ja)

func _op_instelling(naam: String, w: Variant) -> void:
	if naam == "geluid": aan = bool(w)
	elif naam == "dierengeluiden" and not bool(w): zwijg()
	elif naam == "gewone_stem":
		zwijg()
		if bool(w): Stemmen.haal()
		else: Stemmen.ruim_op()

## De hoofdkraan. Alles loopt erdoor, dus er blijft ook geen naklank over.
func _zet_hoofd(w: float) -> void:
	_hoofd = w
	AudioServer.set_bus_mute(0, not aan or w <= 0.0)
	if w > 0.0: AudioServer.set_bus_volume_db(0, linear_to_db(w))

func _speler() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	return p

# ------------------------------------------------------------------ losse geluiden

func speel(naam: String, db := 0.0) -> void:
	if naam == "": return
	if naam == "stap":
		stap()
		return
	if _gedempt:
		_straks = [naam, Time.get_ticks_msec()]
		return
	if _soort(naam) == "deun" and not staat_aan("muziek"): naam = "plop"
	var s := _geluid(naam)
	if s == null: return
	_laatst_ms = Time.get_ticks_msec()
	var soort := _soort(naam)
	if soort == "deun": _deun_tot = Time.get_ticks_msec() + int(s.get_length() * 1000.0)
	_klink(s, db, 1.0 if soort in ["knop", "deun"] else randf_range(0.96, 1.05))      # nooit twee keer precies hetzelfde

func _soort(naam: String) -> String:
	return _lijst["geluiden"].get(OOK.get(naam, naam), ["ding"])[0]

func _klink(s: AudioStream, db: float, hoogte: float) -> void:
	var p := _spelers[_beurt]
	_beurt = (_beurt + 1) % _spelers.size()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = hoogte
	p.play()
	if galm and s.get_length() < 3.0: _galm_na(s, hoogte, db, NA_KLEIN, false)

## De naklank van een put: hetzelfde nog eens, later en zachter. Geen effect van de motor: dat doet een browser niet.
const NA_KLEIN := [[170, -11.0], [370, -19.0]]
const NA_DIEP := [[290, -7.0], [610, -14.0], [960, -21.0]]
func _galm_na(s: AudioStream, hoogte: float, db: float, hoe: Array, stem_: bool) -> void:
	var t := Time.get_ticks_msec()
	for q: Array in hoe: _na_rij.append([t + int(q[0]), s, hoogte, db + float(q[1]), stem_])

func _speel_na(ms: int) -> void:
	for q: Array in _na_rij.filter(func(r: Array) -> bool: return ms >= r[0]):
		_na_rij.erase(q)
		if ms - int(q[0]) > 250: continue
		var p := _na[_na_beurt]
		_na_beurt = (_na_beurt + 1) % _na.size()
		p.stream = q[1]
		p.pitch_scale = q[2]
		p.volume_db = q[3]
		p.set_meta("stem", q[4])
		p.play()

func _geen_na(alles := true) -> void:
	_na_rij = _na_rij.filter(func(q: Array) -> bool: return not alles and not q[4])
	for p in _na: if alles or p.get_meta("stem", false): p.stop()

## Het molentje: hoogstens vier zachte klokjes, hoe lang de zin ook was. Het laatste is de grondtoon.
func wijsje(noten: int, gebied := "") -> void:
	if not staat_aan("muziek"): return
	var trap: Array = LADDER.get(gebied, LADDER["bos"])
	var t := Time.get_ticks_msec()
	var n := clampi(noten, 1, LOOPJE.size())
	for i in n: _rij.append([t + 210 * i, "tinkel", pow(2.0, trap[LOOPJE[LOOPJE.size() - n + i]] / 12.0), WIJSJE_DB])

## Een geluid op een eigen hoogte, in halve tonen: het tekenvlak klimt zo met de vinger mee.
func toon(naam: String, halve: int, db := WIJSJE_DB) -> void:
	if not _gedempt and staat_aan("muziek"): _klink(_geluid(naam), db, pow(2.0, halve / 12.0))

func _speel_rij(ms: int) -> void:
	if _gedempt: return                      # wie net na het luisteren iets vroeg hoort het zo; wat te oud is valt weg
	while not _rij.is_empty() and ms >= _rij[0][0]:
		var r: Array = _rij.pop_front()
		if ms - int(r[0]) < 400: _klink(_geluid(r[1]), r[3], r[2])

## Een voetstap. Zonder naam: die van de plek waar je bent ("gras", "hout", "steen", "zand", "sneeuw", "water", "blad"); ligt daar sneeuw, dan die van sneeuw.
func stap(grond := "") -> void:
	if grond == "":
		var p := _plek(Staat.plek)
		grond = "sneeuw" if Platen.jaar == "binnensneeuw" or Platen.jaar == "winter" and not p.get("luw", false) else str(p.get("grond", "gras"))
	speel("stap_" + grond)

func bestaat(naam: String) -> bool:
	return _lijst["geluiden"].has(OOK.get(naam, naam)) or ResourceLoader.exists("res://geluid/%s.ogg" % naam)

func _geluid(naam: String) -> AudioStream:
	var los := naam.rstrip("0123456789").trim_suffix("_")             # "giechel_1": precies die ene
	if los != naam and _lijst["geluiden"].has(los): return _bestand("res://geluid/" + naam)
	var echt: String = naam if _lijst["geluiden"].has(naam) else OOK.get(naam, naam)
	var keer := int(_lijst["geluiden"].get(echt, ["", 1])[1])
	if keer > 1:
		var i := randi_range(1, keer - 1)
		if i >= int(_laatst.get(echt, 0)): i += 1              # niet twee keer dezelfde achter elkaar
		_laatst[echt] = i
		echt += "_%d" % i
	var s := _bestand("res://geluid/" + echt)
	if s == null and not mist.has(naam):
		mist.append(naam)
		push_warning("Geluid: '%s' bestaat niet (namen: gereedschap/geluid/effecten.py)" % naam)
	return s

func _bestand(pad: String) -> AudioStream:
	if _kas.has(pad): return _kas[pad]
	for e in SOORTEN:
		if ResourceLoader.exists("%s.%s" % [pad, e]):
			_kas[pad] = load("%s.%s" % [pad, e])
			return _kas[pad]
	return null

# ------------------------------------------------------------------ muziek en sfeer

func sfeer(naam: String) -> void:
	# Bij plek naar plek meldt de nieuwe zich eerst, en zegt de oude pas aan het eind van dat beeld "". De nieuwe wint.
	if naam == "" and _sfeer_beeld == Engine.get_process_frames(): return
	if naam != "" and (not _sfeer.gegevens.has(naam) or not ResourceLoader.exists("res://geluid/sfeer/%s.ogg" % naam)):      # het kan in een pakket zitten dat er nog niet is
		if not mist.has(naam): mist.append(naam)
		naam = ""
	_sfeer_beeld = Engine.get_process_frames() if naam != "" else -1
	_plek_sfeer = naam

func muziek(naam: String) -> void:
	if naam != "" and naam != "vanzelf" and not _muziek.gegevens.has(naam):
		push_warning("Geluid: muziek '%s' bestaat niet" % naam)
		return
	_keus = naam

## Wat lijst.json over een plek zegt; {} als hij er niet in staat.
func _plek(id: String) -> Dictionary:
	return _lijst["plekken"].get(id, {})

## Wat er nu hoort te klinken: [sfeer, muziek].
func _bij_plek() -> Array:
	var s := _plek_sfeer
	var p := _hier()
	var stil: bool = not waait() and not (Hoofd.nu != null and Hoofd.nu.scherm != null and Hoofd.nu.scherm.get("waait") == true)      # in het begin van de film waait het nog
	if not p.is_empty():
		s = str(p["windstil"]) if stil and p.has("windstil") else str(p["sfeer"])
		if _bij_weer(p).has("sfeer"): s = str(_bij_weer(p)["sfeer"])
		if _zonder_trein(): s = str(_lijst["zonder_trein"][Staat.plek])
		if _donker(p) and s != "zee" and not _bij_weer(p).has("sfeer"): s = "nacht" if Platen.jaar != "winter" else "sneeuw"      # krekels zijn er in de winter niet
	elif stil and s in ["wind", "molen"]: s = "weide"
	if not staat_aan("achtergrond"): s = ""
	var m := "" if _keus == "vanzelf" else _keus
	if _keus == "vanzelf" and _plek_sfeer == "" and Hoofd.nu != null and Hoofd.nu.naam == "titel": m = "titel"
	return [s, m if staat_aan("muziek") else ""]

## Het kleine leven zegt welk weer het is (droog, regen, sneeuw, blad ...). lijst "weer" zegt wat je dan hoort; binnen verandert er niets.
func weer(nu: String, _in_s := 0.0) -> void:
	_weer = nu

func _bij_weer(p: Dictionary) -> Dictionary:
	if p.has("als") and Verhaal.nu != null and Verhaal.nu.afl != null and Verhaal.nu.afl.klopt(p["als"][0]): return p["als"][1]      # [V, {"sfeer", "los"}]: zolang dat klopt klinkt deze plek zo, welk weer het ook is (regen op het dak van de kas)
	if p.has("nacht"): return p["nacht"] if _donker(p) else {}      # deze plek zegt zelf hoe hij in het donker klinkt (de markt vol snurkers), en overdag telt het weer niet
	if p.get("luw", false) and _weer != "binnensneeuw": return {}
	var w: Dictionary = _lijst.get("weer", {})
	return w["nacht"] if Platen.jaar == "winter" and _donker(p) and _weer != "sneeuw" and w.has("nacht") else w.get(_weer, {})

## Is het hier nu avond of nacht, en hoor je dat?
func _donker(p: Dictionary) -> bool:
	return not p.get("luw", false) and Hoofd.nu != null and Hoofd.nu.scherm != null and Hoofd.nu.scherm.get("avond") == true

## De trein is weg: dan zucht er op het perron ook geen locomotief meer.
func _zonder_trein() -> bool:
	return _lijst.get("zonder_trein", {}).has(Staat.plek) and Staat.heeft("trein_weg")

func waait() -> bool:
	return Verhaal.nu.afl.waait(Staat.plek) if Verhaal.nu != null and Verhaal.nu.afl != null else Staat.heeft(WIND)

## De plek waar de sfeer nu over gaat. Vraagt een scherm een andere sfeer dan die van Staat.plek, dan telt de naam zelf.
func _hier() -> Dictionary:
	if _plek_sfeer == "" or Staat.plek == "" or str(Platen.plek(Staat.plek).get("geluid", "")) != _plek_sfeer: return {}
	return _plek(Staat.plek)

func _process(_delta: float) -> void:
	var nu := Time.get_ticks_usec()
	var dt := (nu - _vorige_us) / 1000000.0
	if dt > 2.0: dt = 0.0                                          # de app was weg; toen stond het geluid ook stil
	_vorige_us = nu
	_stap(dt)

func _stap(dt: float) -> void:
	var ms := Time.get_ticks_msec()
	if _stem_id != "" and ms > _stem_tot: zwijg()                 # een los woord is uit, of `finished` kwam niet: niemand blijft wachten
	if _stem_zakt:
		_stem.volume_linear = move_toward(_stem.volume_linear, 0.0, dt / 0.06)
		if _stem.volume_linear <= 0.0: _stop_stem()
	if _gedempt and _hoofd > 0.0:
		_zet_hoofd(move_toward(_hoofd, 0.0, dt / ZAKT))
		if _hoofd <= 0.0: _alles_stil()
	_speel_rij(ms)
	if not _na_rij.is_empty(): _speel_na(ms)
	var wens := _bij_plek()
	_sfeer.wil = wens[0]
	_muziek.wil = wens[1]
	if _gedempt or Oor.bezig():                                    # tijdens het luisteren kan er een woord voorgezegd worden; de rest wacht
		if _hoofd <= 0.0 or not _gedempt: for b: Band in [_muziek, _sfeer]: b.stap(dt, 0.0, 1.0, 0.001)
		return
	var over := ONDER_STEM if praat() else ONDER_DEUN if ms < _deun_tot or not _rij.is_empty() else [1.0, 1.0]
	_muziek.stap(dt, over[0], TERUG, 0.5 if _muziek.wil == _muziek.wat else WEG)
	_sfeer.stap(dt, over[1], TERUG, 0.35 if _sfeer.wil == _sfeer.wat else WEG)
	_strooi(dt, ms)

## Af en toe iets kleins over de laag heen. Nooit vlak na iets anders, en nooit onder een stem.
func _strooi(dt: float, ms: int) -> void:
	var p := _hier() if _sfeer.wat != "" else {}
	if p.is_empty():
		_los_plek = ""
		return
	if _los_plek != Staat.plek:
		_los_plek = Staat.plek
		_los_over = randf_range(RUST_EERST[0], RUST_EERST[1])
		_eigen_over = randf_range(EIGEN_NA[0], EIGEN_NA[1]) if p.has("eigen") else INF
	_los_over -= dt
	_eigen_over -= dt
	if minf(_los_over, _eigen_over) > 0.0 or praat() or ms - _laatst_ms < RUST_NA: return
	if _eigen_over <= 0.0:
		_eigen_over = randf_range(EIGEN_WEER[0], EIGEN_WEER[1])
		_ver(str(p["eigen"]), float(_lijst["eigen"]))
	else:
		var vlaag: bool = waait() and not p.get("luw", false) and randf() < 0.3
		var kan: Array = p["los_stil"] if p.has("los_stil") and not waait() else p["los"]
		var nat := _bij_weer(p)
		if nat.has("los"): kan = nat["los"]
		var niet: Array = ["kwaak", "koekoek", "bij", "blaadjes"] if Platen.jaar == "winter" else []
		if _donker(p) and Verhaal.nu != null and Verhaal.nu.afl != null and Verhaal.nu.afl.formaat() > 1: niet = niet + ["vogel", "vleugels", "koekoek"]      # dagvogels slapen dan
		kan = kan.filter(func(n: String) -> bool: return not n in niet)
		if kan.is_empty(): kan = ["uil" if _donker(p) else "krak"]
		_ver("windvlaag" if vlaag else str(kan.pick_random()), randf_range(_lijst["los"][0], _lijst["los"][1]))
	_los_over = randf_range(RUST[0], RUST[1])
	_eigen_over = maxf(_eigen_over, RUST_EERST[0])

## Speel iets op een vaste luidheid (LUFS), hoe hard het bestand ook is.
func _ver(naam: String, lufs: float) -> void:
	speel(naam, lufs - float(_lijst["luidheid"][_soort(naam)]))

# ------------------------------------------------------------------ stemmen en stilte

func stem(zin_id: String) -> bool:
	if zin_id.begins_with("woord/") or zin_id.begins_with("letter/"): return _woord(zin_id)
	var z := _zin(zin_id)
	if HOOR.has(zin_id): speel(HOOR[zin_id][0], HOOR[zin_id][1])
	if gewone_stem() and zin_id != "":
		var namen: String = "+".join(z[4].map(func(n: String) -> String: return Dal.waarde(n))) if not z.is_empty() else ""      # in "Dit is {wagon}." klinkt de naam die het kind koos
		var is_er := opname(zin_id, stemmap + zin_id + ("." + namen if namen != "" else "") + ".ogg")
		if OS.is_debug_build(): print("[proef] stem %s %s" % [zin_id, "opname" if is_er else "dierentaal"])
		if is_er: return true
	if z.is_empty():
		zwijg()
		return false
	return _dier(zin_id, z[0], z[1], z[2], z[3])

## Dierentaal bij een tekst die niet in het verhaal staat. Met een zaad klinkt steeds hetzelfde, zonder elke keer iets anders.
func dier(wie: String, gevoel := "neutraal", woorden := 6, zaad := 0) -> bool:
	_keer += 1
	return _dier("dier", wie, gevoel, woorden, zaad if zaad != 0 else _keer)

## Hulp bij een woord: het woord zelf, of de naam van een letter (letter/a .. letter/z, letter/ij). Dat is leeshulp en geen gesprek: het klinkt ook als de dierengeluiden uit staan.
func _woord(id: String) -> bool:
	var pad := stemmap + id + ".ogg"
	return opname(id, pad if ResourceLoader.exists(pad) else WOORDEN + id + ".ogg")            # een latere aflevering heeft alleen haar nieuwe woorden

## Is er een opname van dit woord, of van deze letter?
func heeft_woord(id: String) -> bool:
	return ResourceLoader.exists(stemmap + id + ".ogg") or ResourceLoader.exists(WOORDEN + id + ".ogg")

## Speelt een opname af als stem; false = die is er niet, of het oor luistert.
func opname(id: String, pad: String) -> bool:
	zwijg()
	if _gedempt or not ResourceLoader.exists(pad): return false
	Band.vul(_stem_vast, pad)
	_praat(id, 1.0)
	return true

func _dier(id: String, wie: String, gevoel: String, woorden: int, nr: int) -> bool:
	zwijg()
	if _gedempt or not staat_aan("dierengeluiden"): return false
	if PratendPortret.ver(wie) != "" and ResourceLoader.exists(DIEP):      # wie daar zit weet nog niemand: iets heel diep zegt een woord na
		Band.vul(_stem_vast, DIEP)
		_praat(id, TOON[absi(nr) % TOON.size()])
		return true
	if wie == "speler": wie = "speler_" + str(Staat.verhaal.get("speler", ""))
	var kan: Dictionary = _taal["stem"].get(wie, _taal["stem"].get(_taal["dier"].get(wie, ""), {}))
	while not kan.has(gevoel) and LEEN.has(gevoel): gevoel = LEEN[gevoel]
	if not kan.has(gevoel): return false
	var maten: Dictionary = kan[gevoel]
	var maat := "kort" if woorden <= KORT else "middel" if woorden <= MIDDEL else "lang"
	for m: String in ["middel", "lang", "kort"]: if not maten.has(maat): maat = m
	var rij: Array = maten[maat]
	nr = absi(nr)
	if not _vul_taal(rij[nr % rij.size()], str(_taal_van.get(wie, _taal_van.get(_taal["dier"].get(wie, ""), "taal")))): return false
	_praat(id, TOON[nr / rij.size() % TOON.size()])
	return true

## Alle zinnetjes hebben dezelfde Ogg-kop (3,5 kB); die staat maar een keer in taal.bin.
## false = dit pakket is er nog niet: dan blijft het stil.
func _vul_taal(stuk: Array, bestand := "taal") -> bool:
	var pad := "%s %d" % [bestand, int(stuk[0])]
	if _stem_vast.get_meta("pad", "") == pad: return true
	if not FileAccess.file_exists("res://geluid/%s.bin" % bestand): return false
	_stem_vast.set_meta("pad", pad)
	var f := FileAccess.open("res://geluid/%s.bin" % bestand, FileAccess.READ)
	var b := f.get_buffer(int(_taal["kop"] if bestand == "taal" else _taal_kop[bestand]))
	f.seek(int(stuk[0]))
	b.append_array(f.get_buffer(int(stuk[1])))
	_stem_vast.packet_sequence = AudioStreamOggVorbis.load_from_buffer(b).packet_sequence
	if OS.has_feature("web"): AudioServer.register_stream_as_sample(_stem_vast)
	return true

func _praat(id: String, hoogte: float) -> void:
	_stop_stem()
	_stem_id = id
	_stem.stream = _stem_vast
	_stem.pitch_scale = hoogte
	var z := _zin(id) if id != "dier" else []
	var diep: bool = not z.is_empty() and PratendPortret.ver(str(z[0])) != ""
	if diep: _stem.volume_db = -6.0
	if not id.contains("/") and (diep and _stem_vast.get_meta("pad", "") != DIEP or galm): _galm_na(_stem_vast, hoogte, _stem.volume_db, NA_DIEP if diep else NA_KLEIN, true)      # een los woord dat voorgezegd wordt galmt nooit
	_stem_tot = Time.get_ticks_msec() + int((_stem_vast.get_length() / hoogte + 0.7) * 1000.0)
	_stem.play()

## Wie een zin zegt en hoe. Zinnen van dezelfde soort krijgen om de beurt een ander geluid, dus vlak na elkaar klinkt nooit twee keer hetzelfde.
func _zin(id: String) -> Array:
	var a := Paneel.aflevering()
	if id == "" or a == null: return []
	if _zinnen_van != a.id:
		_zinnen_van = a.id
		_zinnen.clear()
		var geteld := {}
		_zoek(a.gegevens, a.gegevens["figuren"], geteld)
		for r: Dictionary in a.gegevens.get("lied", []): _onthoud(r["id"], "speler", "", r["tekst"], geteld)
	return _zinnen.get(id, [])

func _zoek(x: Variant, figuren: Dictionary, geteld: Dictionary) -> void:
	if x is Dictionary:
		for k: String in x:
			var kind: Array = [x[k]] if k == "zin" else x[k] if k == "regels" and x[k] is Array else []
			for z: Variant in kind: if _kindzin(z): _onthoud(z[0], "speler", "", z[1], geteld)
			_zoek(x[k], figuren, geteld)
	elif x is Array:
		if x.size() >= 4 and x[1] is String and figuren.has(x[1]) and x[3] is String: _onthoud(str(x[0]), x[1], str(x[2]), x[3], geteld)
		else:
			for y: Variant in x: _zoek(y, figuren, geteld)

func _kindzin(x: Variant) -> bool:
	return x is Array and x.size() == 2 and x[0] is String and x[1] is String

func _onthoud(id: String, wie: String, gevoel: String, tekst: String, geteld: Dictionary) -> void:
	if _zinnen.has(id): return
	if gevoel == "": gevoel = "blij" if tekst.ends_with("!") else "neutraal"        # wat het kind zegt heeft geen gevoel in het verhaal
	if tekst.ends_with("?") and gevoel in ["neutraal", "blij", "denkt"]: gevoel = "vraag"
	var woorden := tekst.split(" ", false).size()
	var soort := [wie, gevoel, 0 if woorden <= KORT else 1 if woorden <= MIDDEL else 2]
	geteld[soort] = int(geteld.get(soort, -1)) + 1
	_zinnen[id] = [wie, gevoel, woorden, geteld[soort], Array(tekst.split("{").slice(1)).map(func(n: String) -> String: return n.get_slice("}", 0))]

## De stem houdt op. Wie op stem_klaar wacht, mag door.
func zwijg() -> void:
	_rij.clear()
	_geen_na(false)
	if _stem_id == "": return
	_stem_zakt = true                        # niet midden in een klank afknippen
	_stem_af()

func _stop_stem() -> void:
	_stem.stop()
	_stem.volume_db = 0.0
	_stem_zakt = false

func praat() -> bool:
	return _stem_id != ""

## Wat er nu klinkt: een zin-id, "woord/<woord>", "letter/<letter>", "dier", of "" als er niemand praat.
func stem_id() -> String:
	return _stem_id

## Hoe lang de stem duurt die nu klinkt, in s; 0 als er geen klinkt.
func stem_duur() -> float:
	return _stem.stream.get_length() / _stem.pitch_scale if _stem_id != "" else 0.0

## Het oor gaat luisteren (true) of is klaar (false).
func demp(ja: bool) -> void:
	if ja == _gedempt: return
	_gedempt = ja
	if ja:
		zwijg()
		_deun_tot = 0
		_straks = ["", 0]
		return
	if _hoofd > 0.0:                         # nog niet helemaal weg: de laag gaat verder waar hij gebleven was
		_muziek.luid *= _hoofd
		_sfeer.luid *= _hoofd
		for p in _spelers: p.stop()
	_zet_hoofd(1.0)
	if _straks[0] != "" and Time.get_ticks_msec() - int(_straks[1]) < 600: speel(_straks[0])

func _alles_stil() -> void:
	_geen_na()
	for p in _spelers: p.stop()
	_stop_stem()

## Klinkt er nu iets? Voor proeven.
func stil() -> bool:
	return not _spelers.any(func(p: AudioStreamPlayer) -> bool: return p.playing) and not _na.any(func(p: AudioStreamPlayer) -> bool: return p.playing) and not _stem.playing and not _muziek._loopt and not _sfeer._loopt

## Wat er nu op staat, voor proeven en gereedschap.
func stand() -> Dictionary:
	return {"sfeer": _sfeer.wat, "muziek": _muziek.wat, "deel": _muziek.deel, "luid": [_muziek.luid, _sfeer.luid], "hoofd": _hoofd}

func _stem_af() -> void:
	var id := _stem_id
	_stem_id = ""
	if id != "": stem_klaar.emit(id)

# ------------------------------------------------------------------ geluid uit een later pakket

## Een pakket is open: zijn muziek, sfeer, geluiden en dierentaal doen mee (gereedschap/geluid maakt geluid_<naam>.json, taal_<naam>.json en .bin).
## Zit er geen geluid in, dan gebeurt er niets; twee keer is hetzelfde als een keer.
func erbij(pakket: String) -> void:
	pakket = pakket.trim_prefix("p-")
	var l := _json("res://geluid/geluid_%s.json" % pakket)
	for k: String in ["geluiden", "sfeer", "muziek", "plekken"]: _lijst[k].merge(l.get(k, {}), true)
	for k: String in ["weer", "zonder_trein"]: if l.has(k): _lijst.get_or_add(k, {}).merge(l[k], true)
	_leg_klaar(l)
	for naam: String in l.get("geluiden", {}): mist.erase(naam)
	var t := _json("res://geluid/taal_%s.json" % pakket)
	if t.is_empty(): return
	_taal_kop["taal_" + pakket] = t["kop"]
	for wie: String in t["stem"]:
		_taal["stem"][wie] = t["stem"][wie]
		_taal_van[wie] = "taal_" + pakket
	_taal["dier"].merge(t.get("dier", {}), true)

func _leg_klaar(l: Dictionary) -> void:
	for naam: String in l.get("muziek", {}):
		_muziek.gegevens[naam] = {"duur": l["muziek"][naam]["duur"], "delen": l["muziek"][naam]["delen"], "pad": "res://geluid/muziek/" + naam + "_%s.ogg"}
	for naam: String in l.get("sfeer", {}):
		_sfeer.gegevens[naam] = {"duur": l["sfeer"][naam], "delen": [naam], "pad": "res://geluid/sfeer/%s.ogg"}

static func _json(pad: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(pad)) if FileAccess.file_exists(pad) else null
	return d if d is Dictionary else {}

## Het wijsje van het kind: vijf noten uit "l" (laag), "m" en "h" (hoog), op een klank uit KLANK. De plaatjes erbij (belletjes, wolkjes) maakt het scherm;
## noot i klinkt na i * WIJSJE_MS. Geeft hoe lang het duurt, in ms.
func eigen(noten: String, klank := "put") -> int:
	if not staat_aan("muziek"): return 0
	var k: Array = KLANK.get(klank, KLANK["put"])
	var t := Time.get_ticks_msec()
	for i in noten.length():
		var eigen_noot: bool = k[0] == "noot_" and bestaat("noot_l")          # ze zitten in het pakket van aflevering 5
		var klank_: String = k[0] + noten[i] if eigen_noot else "tinkel" if k[0] == "noot_" else k[0]
		_rij.append([t + WIJSJE_MS * i, klank_, k[1] if eigen_noot else k[1] * pow(2.0, float(HOOGTE.get(noten[i], 0)) / 12.0), k[2]])
	return WIJSJE_MS * noten.length()
