# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De film van het begin, op het dal van de titel (schermen/titel/dal.gd). Vijf beelden, 30 s, zonder stem en zonder verteller:
##   1 het waait    2 morgen is het feest: Dons en Flap hijsen de slinger    3 in de nacht zakt de wind weg    4 jij komt aan    5 de naam
## Hangt aan het dal en rekent dus ook in kunstpixels. Intro.gd zet de zinnen, de strook en de knoppen eromheen.
##   film.begin(dal, "hond@speler")     film.leg(hoog)         de maat van het scherm, in kunstpixels
##   film.door()                        meteen naar het volgende beeld
##   film.naar_eind()                   meteen het slotbeeld: ochtend, alles stil, de vliegers in het gras
##   film.zet_tijd(12.0)                voor proeven: spring naar deze tijd
##   film.tik(p) -> String              p in kunstpixels; "" = niets van de film (dan is het voor het dal)
## Na de film blijft alles staan voor het speelplekje (plekje.gd).

signal wissel(beeld: int)              ## een nieuw beeld is begonnen
signal klaar()                         ## de laatste tel is om

const Dier := preload("res://schermen/wereld/dier.gd")
const Vlieger := preload("res://schermen/einde/vlieger.gd")
const Tas := preload("res://schermen/intro/tas.gd")
const Bloemen := preload("res://schermen/intro/bloemen.gd")
const PLATEN := "res://schermen/intro/beeld/film"
## Hoe lang elk beeld duurt (s): een woord per seconde en anderhalve tel erbij; de nacht iets langer, daar gebeurt het.
const DUUR: Array[float] = [5.5, 5.5, 7.8, 6.8, 4.4]
const ONDER := 82.0                    ## zoveel rijen heuvel staan er boven de strook met de zin
const STROOK := 72.0                   ## hoogte van die strook
const SLOT := 176.0                    ## de rij die in het slotbeeld bovenaan staat: dal, heuvel en jij passen dan in 4/3 van de breedte
const SLOT_BOEK := 200.0               ## in het boek ligt er niets over de plaat: dan zijn jij, je tas en de vliegers in het gras er helemaal op
const DICHTBIJ := 2.0                  ## van dichtbij is alles precies twee keer zo groot
const MOLEN := 345.0                   ## de rij die daarbij midden in beeld komt
const BIJ_JOU := 108.0                 ## de kolom links als we bij jou en je tas kijken
const WOLKEN := [-24.0, 190.0, 128.0, 20.0, 176.0]      ## zo beginnen de wolken; als de wind op is hangt er geen voor de maan
const WIEK := 254.0                    ## op een scherm van 3 bij 4 (een tablet): liever wat minder heuvel dan een molen zonder wieken
const HOOG_IN := 118.0                 ## zoveel hoger begint de camera
const PALEN := [Vector2(20, 513), Vector2(251, 509)]
## Per vlieger: het paaltje, waar hij neerploft, waar hij vliegt (x, en welk deel van de lucht), welk doek, hoeveel lintjes.
const VLIEGERS := [[Vector2(52, 515), Vector2(37, 540), 74.0, 0.40, 1, 3], [Vector2(112, 508), Vector2(95, 551), 138.0, 0.20, 0, 4], [Vector2(233, 511), Vector2(226, 552), 206.0, 0.58, 2, 2]]
const RUIM := 6.0                      ## zoveel kunstpixels mag een tik naast een bloem of een vlieger zitten
const GRAS := 508.0                    ## vanaf deze rij is de heuvel gras
const KLAVERS := 14                    ## zoveel klavertjes passen er; daarna verhuist het oudste
const HELD := Vector2(200, 520)
const TASPLEK := Vector2(143, 535)
const FEEST := {"dons": ["gans@dons", Vector2(50, 528), Vector2(-40, 528), 0], "flap": ["hond@postbode", Vector2(212, 525), Vector2(310, 525), 3]}      ## plaat, plek, buiten beeld, kijkt

var dal: Node2D
var tijd := 0.0
var beeld := 0
var af := false                        ## de film is uit; het slotbeeld blijft staan
var wacht := false                     ## het kind laat een woord spellen: het verhaal staat even stil, de wind en de wolken niet
var speler := "hond@speler"
var vliegers: Array[Node2D] = []
var tas: Node2D
var held: Node2D
var bloemen: Node2D

var _in_beeld := 0.0
var _rij: Array = []                   ## wat er in dit beeld nog komt: [tel, Callable]
var _sprong := false                   ## zet_tijd: alles staat meteen goed
var _slinger := _Slinger.new()
var _gasten := {}
var _hoog := 585.0
var _cam := Vector3(0, 1, 0)           ## bovenste rij, hoe groot, linker kolom
var _cam_van := Vector3(0, 1, 0)
var _cam_naar := Vector3(0, 1, 0)
var _cam_t := 1.0
var _cam_s := 1.0
var _draagt := false                   ## de tas zit nog op de rug
var _krakte := false
var _tint := Color.WHITE
var _nacht: Texture2D
var _klavers: Array[Sprite2D] = []

func begin(dal_: Node2D, speler_: String) -> void:
	dal = dal_
	speler = speler_
	_nacht = Platen._textuur(dal.NACHT)                                # achter het doek, dan hapert het straks niet
	dal.add_child(self)
	for i in 2:
		var s := Sprite2D.new()
		var q := Platen._plaat(PLATEN, "paal")
		s.centered = false
		s.texture = q.tex
		s.offset = q.schuif
		s.position = PALEN[i]
		s.z_index = Dier.laag(PALEN[i].y)
		add_child(s)
	_slinger.a = PALEN[0]
	_slinger.b = PALEN[1]
	_slinger.z_index = Dier.laag(500.0)
	add_child(_slinger)
	for i in VLIEGERS.size():
		var g: Array = VLIEGERS[i]
		var p := Sprite2D.new()
		var q := Platen._plaat(PLATEN, "paaltje")
		p.centered = false
		p.texture = q.tex
		p.offset = q.schuif
		p.position = g[0]
		p.z_index = Dier.laag(g[0].y)
		add_child(p)
		var v := Vlieger.new()
		v.zet_soort(g[4])
		v.kant = 1.0
		v.hand = g[0] - Vector2(0, 9)
		v.zet_lintjes(g[5])
		v.geplof.connect(_plof.bind(i))
		add_child(v)
		vliegers.append(v)
	bloemen = Bloemen.new()
	add_child(bloemen)
	tas = Tas.new()
	tas.visible = false
	add_child(tas)
	held = Dier.maak({"oorsprong": [0, 0]}, "held", speler, Platen.naar_voxel(HELD + Vector2(130, 0)), 3)
	held.stapt.connect(func() -> void: if held.visible and not _sprong: Geluid.stap("gras"))
	held.visible = false
	add_child(held)
	for id: String in FEEST:                                 # nu al laden, achter het doek: dan hapert het straks niet
		var n: Node2D = Dier.maak({"oorsprong": [0, 0]}, id, FEEST[id][0], Platen.naar_voxel(FEEST[id][2]), FEEST[id][3])
		n.visible = false
		add_child(n)
		_gasten[id] = n

func leg(hoog: float) -> void:
	_hoog = hoog
	_zet_vliegers()
	if beeld == 0: return
	_cam = Vector3(_basis() if beeld < 4 else slot(), 1, 0)
	_cam_naar = _cam
	_cam_t = _cam_s
	_zet_camera()

## De bovenste rij van het slotbeeld. Op een heel hoog scherm liever meer lucht dan nog een stuk heuvel.
func slot() -> float:
	if Hoofd.boek: return SLOT_BOEK
	if dal._breed >= Scherm.TABLET:                          # het blad is hier hoger dan wat er onder 4/3 van de breedte over is: jij en je tas staan er net boven, als de molen dan ook nog past
		var rij: float = HELD.y + 8.0 - (_hoog - 180.0 / dal.schaal)
		if rij > SLOT and rij < 205.0: return rij
	return minf(SLOT, dal.HEUVEL + dal.HEUVEL_HOOG - _hoog)

## De bovenste rij van de gewone camera: de heuvelrand net boven de strook met de zin.
## Op het speelplekje mag de camera iets lager, zodat de ballon van Komma eronder past.
func zak(rijen: float) -> void:
	if absf(_cam_naar.x - slot() - rijen) > 0.5: _schuif(slot() + rijen, 0.6)

## Van dichtbij kijken: de bovenste rij, zo dat de molen in het midden staat, en zo dat jij onder de helft staat met het dorp achter je.
func _bij_molen() -> float:
	return MOLEN - (_hoog - _strook()) / DICHTBIJ * 0.5

func _bij_jou() -> float:
	return HELD.y - (_hoog - _strook()) / DICHTBIJ * 0.70

func _basis() -> float:
	return minf(494.0 + ONDER + _strook() - _hoog, WIEK)

## De strook met de zin staat in het boek op de andere bladzij.
func _strook() -> float: return 0.0 if Hoofd.boek else STROOK

func _lucht(deel: float) -> float:
	return lerpf(_basis(), dal.EINDER, deel)

func _zet_vliegers() -> void:
	for i in vliegers.size():
		var g: Array = VLIEGERS[i]
		vliegers[i].doel = Vector2(g[2], _lucht(g[3]))
		if beeld == 0: vliegers[i].neer(vliegers[i].doel)

## De camera schuift in `s` seconden naar deze rij, met een zachte aanloop en uitloop.
func _schuif(naar: float, s: float, groot := 1.0, kolom := 0.0) -> void:
	_cam_van = _cam
	_cam_naar = Vector3(naar, groot, kolom)
	_cam_t = 0.0
	_cam_s = s
	if _sprong or s <= 0.0:
		_cam_t = _cam_s
		_cam = _cam_naar

# ------------------------------------------------------------------ de beelden

func start() -> void:
	_naar(1)

func door() -> void:
	if beeld < DUUR.size(): _naar(beeld + 1)

func _naar(nr: int) -> void:
	beeld = nr
	_in_beeld = 0.0
	tijd = 0.0
	for i in nr - 1: tijd += DUUR[i]
	_rij.clear()
	call("_beeld%d" % nr)
	wissel.emit(nr)

## Minstens nog zo lang in dit beeld (s): na het spellen wil het kind de zin nog eens lezen.
func blijf(s: float) -> void:
	if beeld > 0: _in_beeld = minf(_in_beeld, maxf(0.0, DUUR[beeld - 1] - s))

func _straks(tel: float, doe: Callable) -> void:
	_rij.append([tel, doe])

func _beeld1() -> void:
	dal.zet_wind(1.0)
	dal.zet_nacht(0.0)
	dal.wolkvaart = 2.4
	dal.zet_wolken(WOLKEN)
	_cam = Vector3(_basis() - HOOG_IN, 1, 0)
	_schuif(_basis(), 3.4)
	Geluid.muziek("titel")
	Geluid.sfeer("wind")
	_straks(0.25, func() -> void: _geluid("windvlaag", -7.0))
	_straks(1.7, dal.vlaag)
	_straks(3.0, func() -> void: _geluid("wieken", -14.0))
	_straks(3.6, func() -> void: dal.hup("schaap2"))
	_straks(4.2, func() -> void:
		dal.vlaag()
		_geluid("windvlaag", -9.0))

func _beeld2() -> void:
	_schuif(_basis(), 0.5)
	for id: String in _gasten:
		var n: Node2D = _gasten[id]
		n.visible = true
		if _sprong: n.zet_neer(Platen.naar_voxel(FEEST[id][1]))
		else: _loop(n, FEEST[id][1], FEEST[id][3])
	# drie keer trekken: elke keer een stuk hoger, en dan waaien de vlaggetjes uit
	for i in 3:
		_straks(1.9 + i * 0.62, func() -> void:
			_slinger.trek((i + 1) / 3.0, _sprong)
			_geluid("touw", -9.0)
			for id: String in _gasten: _gasten[id].doe("juich" if i == 2 else "blij", 420))
	_straks(3.25, func() -> void:
		_geluid("vlag", -6.0)
		_slinger.golf()
		for i in 5: dal.glans(_slinger.punt((i + 0.5) / 5.0) + Vector2(0, 5))
		dal.vlaag())
	_straks(3.8, func() -> void:
		for id: String in _gasten: _gasten[id].doe("juich", 1300)
		roep("dons", "blij", 2, "gak"))
	_straks(4.5, func() -> void: roep("flap", "blij", 1, "woef"))

func _beeld3() -> void:
	_schuif(_basis(), 0.5)
	_slinger.trek(1.0, true)
	for id: String in _gasten:
		if _gasten[id].visible: _loop(_gasten[id], FEEST[id][2], 0, true)
	dal.zet_nacht(1.0, 0.0 if _sprong else 2.3)
	dal.zet_wind(0.0, 0.0 if _sprong else 5.6)
	Geluid.muziek("")                                       # met de wind valt ook de muziek stil
	Geluid.sfeer("nacht")
	_krakte = false
	for q: Array in [[2.0, 2], [3.0, 0], [3.9, 1]]: _straks(q[0], func() -> void: _val(q[1]))
	_straks(2.6, _ruim_gasten)
	_straks(4.7, func() -> void: _schuif(_bij_molen(), 1.5, DICHTBIJ))      # kijk maar: de wieken staan stil

func _beeld4() -> void:
	_ruim_gasten()
	_slinger.trek(1.0, true)
	for i in vliegers.size(): _val(i)
	if dal.wind > 0.0: dal.zet_wind(0.0, 0.0 if _sprong else 0.8)
	_nacht = null
	if dal.nacht < 1.0 and not _sprong: dal.zet_nacht(1.0)
	dal.zet_nacht(0.0, 0.0 if _sprong else 1.9)
	Geluid.muziek("")
	Geluid.sfeer("weide")
	_schuif(_bij_jou(), 1.8, DICHTBIJ, BIJ_JOU)              # over het dal naar de heuvel, terwijl het licht wordt
	_straks(0.5, func() -> void: _geluid("kukeleku", -9.0))
	_straks(1.0, _kom_aan)
	_straks(3.05, _tas_af)                                   # van dichtbij zie je goed dat jij het bent, en dat er iemand in je tas zit
	_straks(3.85, func() -> void:
		held.doe("wuif", 1000)
		roep("speler", "blij", 2, dal.EIGEN.get(held.soort, "tjilp")))
	_straks(4.95, func() -> void: _schuif(slot(), 1.0))        # en dan het hele dal, waar niets meer beweegt
	_straks(5.7, func() -> void:
		if held.kijkt != 2: held.draai(2)                     # je kijkt naar het dal
		held.doe("kijk", 1500))

func _beeld5() -> void:
	_schuif(slot(), 0.4 if _cam.y < 1.01 else 0.8)
	if not held.visible: _kom_aan()
	held.halt()
	held.zet_neer(Platen.naar_voxel(HELD))
	_tas_af()
	_straks(1.35, func() -> void:
		held.draai(3)
		held.doe("schrik", 1300)
		tas.schrik()
		roep("speler", "schrik", 2, "oei"))
	_straks(3.0, func() -> void:
		held.doe("sip", 1200)
		vliegers[2].wip(0.7))

func naar_eind() -> void:
	_sprong = true
	for nr in range(maxi(beeld, 1), DUUR.size() + 1):
		_naar(nr)
		for r: Array in _rij: r[1].call()
		_rij.clear()
	_sprong = false
	_rust_uit()
	tijd = _som()
	_eind()

func _eind() -> void:
	if af: return
	af = true
	klaar.emit()

static func _som() -> float:
	var s := 0.0
	for d in DUUR: s += d
	return s

func zet_tijd(s: float) -> void:
	if s < tijd or beeld == 0:
		beeld = 0
		tijd = 0.0
		af = false
	_sprong = true
	if beeld == 0: _naar(1)
	while not af and tijd < s: _stap(minf(0.05, s - tijd + 0.0001))
	_sprong = false
	_rust_uit()

## Na een sprong staat alles op zijn plek: niets is nog onderweg.
func _rust_uit() -> void:
	_zet_camera()

func _zet_camera() -> void:
	dal.kijk(_cam.x, _cam.y, _cam.z)

# ------------------------------------------------------------------ wat er in een beeld gebeurt

func _geluid(naam: String, db := 0.0) -> void:
	if not _sprong: Geluid.speel(naam, db)

func roep(wie: String, gevoel: String, woorden: int, anders: String) -> void:
	if not _sprong: dal.roep("speler_" + held.soort if wie == "speler" else wie, gevoel, woorden, anders)

func _loop(n: Node2D, naar: Vector2, kijkt: int, weg := false) -> void:
	var er: bool = await n.ga(PackedVector2Array([Platen.naar_voxel(naar)]))
	if not is_instance_valid(n) or not er: return
	if weg: n.visible = false
	else: n.draai(kijkt)

func _ruim_gasten() -> void:
	if _gasten.is_empty(): return
	for id: String in _gasten: _gasten[id].queue_free()
	_gasten.clear()
	Platen.vergeet_dieren([speler, "muis@komma"])           # hun vellen zijn verder nergens voor nodig

func _val(i: int) -> void:
	var v := vliegers[i]
	if v.ligt: return
	v.z_index = Dier.laag(VLIEGERS[i][1].y)
	if _sprong: v.lig(VLIEGERS[i][1])
	else: v.val(VLIEGERS[i][1])

func _plof(i: int) -> void:
	dal.stof(VLIEGERS[i][1] + Vector2(0, 4), 7, 15.0)
	_geluid("plof", -7.0)

func _kom_aan() -> void:
	held.visible = true
	held.zet_neer(Platen.naar_voxel(HELD + Vector2(122, 0)))
	tas.visible = true
	_draagt = true
	tas.op_de_rug()
	if _sprong: held.zet_neer(Platen.naar_voxel(HELD))
	else: _loop(held, HELD, 3)

## Een twinkeling op een vlieger of een bloem in het gras: hier kun je op tikken.
func glinster() -> void:
	var v := vlakken()
	var kan := v.keys().filter(func(id: String) -> bool: return id.begins_with("vlieger") or id.begins_with("bloem"))
	var r: Rect2 = v[kan.pick_random()]
	dal.glans(r.get_center() + Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 2.0)))

## De tas gaat van de rug, met een boog het gras in.
func _tas_af() -> void:
	if not _draagt: return
	_draagt = false
	_geluid("zwiep", -10.0)
	tas.neer(TASPLEK, _sprong)
	tas.z_index = Dier.laag(TASPLEK.y)

# ------------------------------------------------------------------ de tijd

func _process(delta: float) -> void:
	delta = minf(delta, 0.1)                                # was de app even weg, dan gaan we gewoon verder waar we waren
	_kleur()
	if beeld == 0: return
	if not af and not wacht: _stap(delta)
	_camera(delta)
	if _draagt: tas.volg(held)
	_slinger.wind = dal.wind
	bloemen.wind = dal.bries(150.0)
	if beeld == 3 and not _krakte and dal.staan_stil():
		_krakte = true
		_geluid("krak", -8.0)

func _stap(delta: float) -> void:
	tijd += delta
	_in_beeld += delta
	for r: Array in _rij.duplicate():
		if _in_beeld < r[0]: continue
		_rij.erase(r)
		r[1].call()
	if _in_beeld < DUUR[beeld - 1]: return
	if beeld < DUUR.size(): _naar(beeld + 1)
	else: _eind()

func _camera(delta: float) -> void:
	if _cam_t < _cam_s or _cam != _cam_naar:
		_cam_t = minf(_cam_s, _cam_t + delta)
		var t := _cam_t / _cam_s if _cam_s > 0.0 else 1.0
		t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0)
		# groter worden gaat keer op keer, en het punt waar we heen gaan blijft daarbij onderweg op zijn plek
		var groot := _cam_van.y * pow(_cam_naar.y / _cam_van.y, t)
		var deel := (1.0 / _cam_van.y - 1.0 / groot) / (1.0 / _cam_van.y - 1.0 / _cam_naar.y) if absf(_cam_van.y - _cam_naar.y) > 0.001 else t
		_cam = Vector3(lerpf(_cam_van.x, _cam_naar.x, deel), groot, lerpf(_cam_van.z, _cam_naar.z, deel)) if t < 1.0 else _cam_naar
		_zet_camera()

## In de nacht kleurt alles op de heuvel mee; vliegers en slinger blijven iets lichter, anders zie je ze niet vallen.
func _kleur() -> void:
	var t: Color = dal.tint
	if t == _tint: return
	_tint = t
	modulate = t.lerp(Color.WHITE, 0.15)

# ------------------------------------------------------------------ tikken

## id -> vlak in kunstpixels van het dal.
func vlakken() -> Dictionary:
	var uit := {}
	if _slinger.hoogte > 0.9: uit["slinger"] = Rect2(PALEN[0].x + 6, PALEN[0].y - 68, PALEN[1].x - PALEN[0].x - 12, 34)
	var bl: Dictionary = bloemen.vlakken()
	for id: String in bl: uit[id] = bl[id].grow(RUIM)                       # kleine dingen: een kindervinger mag ernaast zitten
	for i in vliegers.size(): uit["vlieger%d" % (i + 1)] = vliegers[i].vlak().grow(RUIM + 2.0)
	for id: String in _gasten: if _gasten[id].visible: uit[id] = _gasten[id].vlak()
	if held.visible: uit["held"] = held.vlak()
	if tas.visible: uit["tas"] = tas.vlak()
	return uit

func tik(p: Vector2) -> String:
	var raak := ""
	var v := vlakken()
	for id: String in v: if v[id].has_point(p): raak = id
	if raak.begins_with("vlieger"):
		var i := int(raak.substr(7)) - 1
		if vliegers[i].ligt:
			vliegers[i].wip()
			Geluid.speel("poef", -5.0)
		elif beeld >= 3: _val(i)
		else:
			vliegers[i].lus()
			Geluid.speel("zwiep")
	elif raak.begins_with("bloem"): bloemen.blaas(int(raak.substr(5)) - 1)
	match raak:
		"slinger":
			_slinger.golf()
			Geluid.speel("vlag", -5.0)
		"held":
			held.doe("blij", 1000)
			roep("speler", "blij", 2, dal.EIGEN.get(held.soort, "tjilp"))
			dal.strooi("hart", held.position + Vector2(0, -40), 3, 8.0)
		"tas":
			tas.duik()
			roep("komma", "schrik", 1, "piepmuis")
		"dons", "flap":
			_gasten[raak].doe("juich", 900)
			roep(raak, "blij", 2, "gak" if raak == "dons" else "woef")
			dal.strooi("hart", _gasten[raak].position + Vector2(0, -40), 3, 8.0)
	return raak

## Waar in het gras niets staat groeit een klavertje onder je vinger: zo doet elke tik iets. "gras", of "" als daar geen gras is.
func klaver(p: Vector2) -> String:
	var q := Platen._plaat(PLATEN, "klaver#1")
	if p.y < GRAS or dal.nacht > 0.5 or q == null: return ""
	var s: Sprite2D = Sprite2D.new() if _klavers.size() < KLAVERS else _klavers.pop_front()
	if s.get_parent() == null: add_child(s)
	_klavers.append(s)
	s.centered = false
	s.texture = q.tex
	s.offset = q.schuif
	s.position = p.round()
	s.z_index = Dier.laag(p.y)
	s.scale.y = 0.3
	s.create_tween().tween_property(s, "scale:y", 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Geluid.speel("plop", -10.0)
	return "gras"

# ------------------------------------------------------------------ de slinger

## Een touw met dertien vlaggetjes tussen twee palen. `trek(1)` hijst hem; hij hangt door en waait uit met de wind.
class _Slinger extends Node2D:
	const N := 13
	const TOP := 60.0
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var wind := 1.0
	var hoogte := 0.0
	var _doel := 0.0
	var _v := 0.0
	var _golf := 9.0                     ## s sinds iemand eraan trok
	var _t := 0.0
	var _over := 0.0
	var _slap := 0.0                     ## hoe slap het touw hangt: loopt achter de wind aan
	func trek(h: float, meteen := false) -> void:
		_doel = h
		if meteen and hoogte < h: hoogte = h
	func golf() -> void: _golf = 0.0
	func _process(delta: float) -> void:
		_t += delta
		_golf += delta
		_v += ((_doel - hoogte) * 150.0 - _v * 15.0) * minf(delta, 0.03)      # een ruk, en een klein beetje terug
		hoogte = maxf(0.0, hoogte + _v * minf(delta, 0.03))
		_slap = lerpf(_slap, 1.0 - wind, minf(1.0, delta * 1.6))
		_over += delta
		if _over > 0.05:
			_over = 0.0
			queue_redraw()
	func punt(u: float) -> Vector2:
		var p := a.lerp(b, u) - Vector2(0, 3.0 + hoogte * TOP)
		var zak := (15.0 + 3.0 * _slap + 2.0 * sin(_t * 1.9) * wind) * 4.0 * u * (1.0 - u) * hoogte
		var rim := sin(clampf(_golf * 1.5 - u, 0.0, 1.0) * PI * 2.0) * 5.0 * maxf(0.0, 1.0 - _golf * 0.6)
		return p + Vector2(0, zak - rim)
	func _draw() -> void:
		if _doel <= 0.0 and hoogte <= 0.02: return
		var vorig := punt(0.0).round()
		for i in range(1, 47):
			var p := punt(i / 46.0).round()
			var stap := p - vorig
			draw_rect(Rect2(vorig.x, minf(vorig.y, p.y), stap.x, maxf(1.0, absf(stap.y))), Color("fffaf0") if absf(stap.y) < 2.0 else Color("f5efe4"))
			vorig = p
		for i in N:
			var u := (i + 0.75) / (N + 0.5)
			var waait := wind * (0.62 + 0.38 * sin(_t * 6.4 - i * 0.85)) + maxf(0.0, 0.8 - _golf * 0.9) * absf(sin(_golf * 9.0 - i * 0.7))
			var q := Platen._plaat(PLATEN, "vlag%d#%d" % [i % 5, clampi(roundi(waait * 5.0), 0, 5)])
			if q != null: draw_texture(q.tex, punt(u).round() + q.schuif)
