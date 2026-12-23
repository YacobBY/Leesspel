# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Klaverdal, gezien van de heuvel waar je aankomt. Alles beweegt een beetje, en wat je aantikt doet iets.
## Beeld: titel/beeld/, gemaakt door gereedschap/kunst/titel/bak.sh.
##   d.begin(true)                      true = het waait; false = de wind is weg: wieken stil, rook recht omhoog, geen vlieger
##   d.leg(breed, hoog, kam)            maat van het scherm (eenheden), en hoe hoog de heuvelrand mag komen
##   d.zet_held("hond@speler")          komt met Komma de heuvel op lopen; met `false` erachter staan ze er meteen
##   d.leg(..., 512.0)                  jij en Komma staan op deze rij in plaats van op VOET: hoger op de heuvel, dan blijft er onder hen plaats
##   d.zet_maan(150.0)                  het midden van de maan (eenheden van boven) in de nacht van een later verhaal; NAN = geen maan
##   d.vlieger_onder(120.0)             de vlieger blijft hier onder (eenheden van boven, een tablet): daarboven staat de naam
##   d.zoals(ander)                     wolken en wieken staan zoals in een ander dal, voor een wissel van jaargetijde (dat is van Platen, bij begin)
##   d.tik(p)                           p in eenheden; geeft het id van wat er geraakt is ("" = lucht of gras)
## Voor de film in het begin (schermen/intro):
##   d.zet_wind(0.0, 4.0)               de wind zakt weg in 4 s: wolken, wieken, was, rook, bootjes en gras doen vanzelf mee
##   d.zet_nacht(1.0, 2.0)              het wordt nacht in 2 s (0 = dag); `tint` = de kleur voor wat er verder op de heuvel staat
##   d.kijk(rij, 1.0, 0.0)              deze rij van het dal staat boven in beeld (mag onder 0: dan zie je nog meer lucht), zo groot, vanaf deze kolom
## Rekent in kunstpixels: (0, 0) is linksboven in dal.png.

const Dier := preload("res://schermen/wereld/dier.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const Vlieger := preload("res://schermen/einde/vlieger.gd")
const MAP := "res://schermen/titel/beeld/"
const FILM := "res://schermen/intro/beeld/film"      ## pollen gras, slinger, tas: ook van de film
const NACHT := "res://schermen/intro/beeld/nacht.png"
const NACHTTINT := Color(0.53, 0.61, 0.89)           ## dezelfde blauwe som als in nacht.png
const SCHEMER := Color(1.0, 0.84, 0.79)
const BREED := 270.0
const HEUVEL := 460.0                  ## rij waar heuvel.png begint
const HEUVEL_HOOG := 300.0
const VOET := 520.0                    ## rij waar jij staat (`voet`: waar je nu staat)
const HELD := 200.0
const KOMMA := 142.0
const EINDER := 330.0
const ZAK := 34.0                      ## zoveel mag het dal achter de heuvel zakken als het scherm laag is
const LUCHT := [Color("8cc6ee"), Color("232a58")]    ## de bovenste kleur van dal.png en van nacht.png
const WOLKEN := [[0, 40.0, 214.0, 3.1], [1, 190.0, 182.0, 4.4], [2, 118.0, 246.0, 2.2], [1, 20.0, 120.0, 3.6], [0, 210.0, 90.0, 2.7]]     ## plaatje, x, rij, px per s
const POLLEN := [[10, 516, 1], [27, 527, 0], [268, 511, 1], [264, 524, 2], [6, 548, 2], [84, 518, 0], [266, 572, 1], [22, 578, 1], [246, 590, 2], [118, 584, 0], [184, 566, 2], [60, 604, 2],
	[160, 616, 1], [222, 622, 0], [14, 632, 1], [100, 640, 2]]        ## x, rij, soort: gras dat meebuigt
const KRUIS := 2.5                     ## het beeldje waarin de wieken schuin staan: hun hoogste punt is dan het laagst
const BLAADJES := {"": [Color("fddce4"), Color("fffaf0"), Color("f8c2d1")], "herfst": [Color("e8954a"), Color("f6cf72"), Color("d4694a")], "winter": [Color("ffffff"), Color("d6e8f6"), Color("ffffff")],
	"lente": [Color("f8c2d1"), Color("ffffff"), Color("fbb6cc")]}      ## wat er meewaait: bloesem, blad of sneeuw
const EIGEN := {"hond": "woef", "poes": "miauw", "konijn": "snuif", "vos": "kef"}      ## als een dier geen dierentaal heeft
const STER := Vector2(102, 200)        ## de ster die je kunt aantikken
const MAAN := 166.5                    ## kolom van de maan: recht boven haar pad op zee

var waait := true
var wind := 1.0                        ## 0 = stil, 1 = zoals op de titel
var nacht := 0.0
var tint := Color.WHITE
var held := ""
var voet := VOET
var schaal := 1.0
var rij := 0.0                         ## de rij die boven in beeld staat

var _dal := Node2D.new()               ## alles achter de heuvel
var _los := Node2D.new()               ## wat daarvan beweegt: dat kleurt mee met de nacht
var _dag: Sprite2D
var _nacht: Sprite2D
var _heuvel: Sprite2D
var _wolken: Array[Dictionary] = []
var _dingen := {}                      ## id -> {"s": Sprite2D, "px", "beelden", "ms", "rij": wat het nu even doet}
var _platen := {}
var _tex: Texture2D
var _o := Vector2.ZERO
var _dieren := {}                      ## "held", "komma"
var _deel := Deeltjes.new()
var _eigen: Node2D                     ## de vlieger van de held
var _ligt: Sprite2D                    ## dezelfde, als er geen wind is
var wolkvaart := 1.0                   ## in de film drijven de wolken harder, dan zie je ze stilvallen
var _was := _Was.new()
var _zee := _Zee.new()
var _strepen := _Strepen.new()
var _hemel := _Hemel.new()
var _licht := _Hemel.new()             ## van de vuurtoren
var _pollen: Array[Sprite2D] = []
var _snel := 1.0                       ## van de wieken bij deze vlaag
var _hoek := 0.0                       ## van de wieken, in beeldjes
var _draai := 0.0                      ## beeldjes per s: wieken zijn zwaar, ze komen traag op gang en zwaaien uit
var _mik := 1.0
var _rust := NAN                       ## hier komen ze tot stilstand
var _wind_doel := 1.0
var _wind_stap := INF
var _nacht_doel := 0.0
var _nacht_stap := INF
var _t := 0.0
var _vlaag := 5.0
var _opdracht := 0
var _hoog := 585.0
var _breed := 360.0
var _vlieger_onder := 0.0
var _buig_t := 0.0
var _jaar := ""                        ## het jaargetijde van dit dal: het blijft zo, ook als Platen al naar een ander gaat
var _gras := {}                        ## de pollen, om dezelfde reden een keer opgezocht

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## `lintjes` onder nul: geen eigen vlieger.
func begin(waait_: bool, lintjes := 3) -> void:
	waait = waait_
	_jaar = Platen.jaar
	wind = float(waait)
	_wind_doel = wind
	add_child(_dal)
	_dag = _plaat(Platen._textuur(MAP + "dal.png"), _dal)
	_nacht = _plaat(null, _dal)
	_nacht.visible = false
	_dal.add_child(_hemel)
	_dal.add_child(_zee)
	_dal.add_child(_los)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP + "dingen.json"))
	_platen = d["platen"]
	_tex = Platen._textuur(MAP + "dingen.png")
	_o = Vector2(d["oorsprong"][0], d["oorsprong"][1])
	for w: Array in WOLKEN:
		var s := _plaat(null, _los)
		_zet_beeld(s, "wolk#%d" % w[0])
		_wolken.append({"s": s, "x": w[1], "y": w[2], "v": w[3], "hop": 0.0})
	var alle: Array = d["dingen"]
	alle.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["x"] + a["z"] + a["d"] < b["x"] + b["z"] + b["d"])
	for g: Dictionary in alle:
		if g["id"] == "schaap1": _los.add_child(_was)
		var s := _plaat(null, _los)
		s.position = _o + Vector2(roundf((g["x"] - g["z"]) * 2.0), roundf(g["x"] + g["z"] - g["y"] * 2.0))
		_zet_beeld(s, g["beeld"][0])
		_dingen[g["id"]] = {"s": s, "px": s.position, "beelden": g["beeld"], "ms": float(g["ms"]), "rij": [], "t": randf() * 4.0, "hop": 0.0}
	_draai = 1000.0 / _dingen["wieken"]["ms"] * wind
	if not waait:
		_hoek = 6.0
		_rust = 6.0
	_licht.voor = true
	_dal.add_child(_licht)
	_dal.add_child(_strepen)
	_heuvel = _plaat(Platen._textuur(MAP + "heuvel.png"), self)
	_heuvel.position = Vector2(0, HEUVEL)
	var onder := _plaat(_heuvel.texture, _heuvel)       # een heel hoog scherm: dezelfde heuvel nog eens, ondersteboven
	onder.flip_v = true
	onder.position.y = HEUVEL_HOOG
	for i in 3: for j in 5: _gras["%d#%d" % [i, j]] = Platen._plaat(FILM, "pol%d#%d" % [i, j])
	for i in 3: for j in 14: _was.goed["%d#%d" % [i, j]] = Platen._plaat(FILM, "laken%d#%d" % [i, j])
	_strepen.kleur = BLAADJES.get(_jaar, BLAADJES[""])
	for p: Array in POLLEN:
		var s := _plaat(null, self)
		s.position = Vector2(p[0], p[1])
		s.z_index = Dier.laag(p[1])
		_pollen.append(s)
	_buig()
	if waait and lintjes >= 0:
		_eigen = Vlieger.new()
		_eigen.zet_lintjes(clampi(lintjes, 2, 7))
		_eigen.visible = false
		add_child(_eigen)
	elif lintjes >= 0:
		var q := Platen.plaat("gemeen", "vlieger")          # zonder wind ligt hij in het gras te wachten
		if q != null:
			var l := _plaat(q.tex, self)
			l.offset = q.schuif
			l.position = Vector2(HELD + 38.0, VOET + 6.0)
			_ligt = l
	_deel.z_index = Dier.VOOR - 1
	add_child(_deel)

func _plaat(t: Texture2D, onder: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = t
	onder.add_child(s)
	return s

func _zet_beeld(s: Sprite2D, naam: String) -> void:
	if s.get_meta("beeld", "") == naam: return
	s.set_meta("beeld", naam)
	var q: Dictionary = _platen[naam]
	if s.texture == null or not s.region_enabled:
		s.texture = _tex
		s.region_enabled = true
	s.region_rect = Rect2(q["x"], q["y"], q["b"], q["h"])
	s.offset = Vector2(q["dx"], q["dy"])

## `kam`: hier (in eenheden van boven) komt de rand van de heuvel; daaronder is het gras, voor de knoppen.
func leg(breed: float, hoog: float, kam: float, voet_ := VOET) -> void:
	_breed = breed
	schaal = breed / BREED
	scale = Vector2.ONE * schaal
	_hoog = hoog / schaal
	var y := roundf(kam / schaal) - (HEUVEL + 34.0)
	y = clampf(y, _hoog - (HEUVEL + HEUVEL_HOOG), 0.0)
	rij = -y
	position = Vector2(0, y * schaal)
	# laag scherm: het dal zakt wat weg achter de heuvel, dan blijft er lucht over voor de naam
	_dal.position.y = clampf(roundf(150.0 - (EINDER + y)), 0.0, ZAK)
	vlieger_onder(_vlieger_onder, true)
	if voet == voet_: return
	voet = voet_
	if _ligt != null: _ligt.position.y = voet + 6.0
	if held != "": zet_held(held, false)

## Hier hangt de vlieger van de held: rechts in de lucht, op een laag scherm vlak boven het dorp. Een tablet heeft de minste lucht: daar zakt hij zo nodig
## tot naast de vuurtoren, dan past de naam erboven.
func vlieger_plek() -> Vector2:
	if _breed >= Scherm.TABLET: return Vector2(231.0, clampf((_vlieger_onder - position.y) / schaal + 23.0, EINDER + _dal.position.y - 26.0, _vlieger_laagst()))
	return Vector2(230.0, EINDER + _dal.position.y - 26.0) if _dal.position.y > 8.0 else Vector2(231.0, EINDER - 54.0)

func _vlieger_laagst() -> float: return EINDER + _dal.position.y + (40.0 if _breed >= Scherm.TABLET else -26.0 if _dal.position.y > 8.0 else -54.0)

func vlieger_onder(y: float, meteen := false) -> void:
	_vlieger_onder = y
	if _eigen == null: return
	_eigen.doel = vlieger_plek()
	if meteen and _eigen.visible: _eigen.neer(_eigen.doel)

## Waar hij onder het deinen komt, in eenheden van het scherm: daar hoort geen naam. `laagst` = als hij zo ver gezakt is als het mag. Zonder vlieger niets.
func vlieger_vlak(laagst := false) -> Rect2:
	if _eigen == null: return Rect2()
	var p := vlieger_plek()
	return _naar(Rect2(p.x - 23.0, (_vlieger_laagst() if laagst else p.y) - 23.0, 49.0, 47.0), self, 0.0)

## De kop van de vuurtoren, met het licht en de hele kap, in eenheden van het scherm.
func toren_vlak() -> Rect2:
	var s: Sprite2D = _dingen["toren"]["s"]
	return _naar(Rect2(s.position + s.offset, Vector2(s.region_rect.size.x, 40.0)), _dal, 1.0)

func zet_maan(y: float) -> void:
	if _jaar == "": return                                     # in de zomernacht van de film zit ze in het plaatje
	_hemel.maan = (y - position.y) / schaal - _dal.position.y
	_hemel.queue_redraw()

## Waar de maan hangt, in eenheden van het scherm; zonder maan niets.
func maan_vlak() -> Rect2:
	if nacht <= 0.3 or _jaar == "" or is_nan(_hemel.maan): return Rect2()
	return _naar(Rect2(MAAN - 13.5, _hemel.maan - 13.5, 27.0, 27.0), _dal, 0.0)

## Waar de wieken draaien, in eenheden van het scherm.
func wieken_vlak() -> Rect2: return _naar(Rect2(24, 264, 97, 106), _dal, 0.0)

func zoals(ander: Node2D) -> void:
	for i in _wolken.size(): _wolken[i]["x"] = ander._wolken[i]["x"]
	if not waait or not ander.waait: return
	_hoek = ander._hoek
	_draai = ander._draai

## De camera, op echte pixels van het scherm: zo schuift het beeld vloeiend en blijven de kunstpixels toch gelijk. `groot` 2 = van dichtbij, en dan
## telt ook de kolom links.
func kijk(rij_: float, groot := 1.0, kolom := 0.0) -> void:
	rij = rij_
	schaal = _breed / BREED * groot
	scale = Vector2.ONE * schaal
	var fijn := schaal * maxf(1.0, get_viewport().get_final_transform().get_scale().x if is_inside_tree() else 1.0)
	position = Vector2(-roundf(kolom * fijn) / fijn * schaal, -roundf(rij * fijn) / fijn * schaal)
	_dal.position.y = 0.0
	queue_redraw()

## De rij van de einder, in eenheden van boven.
func einder() -> float:
	return position.y + (_dal.position.y + EINDER) * schaal

# ------------------------------------------------------------------ wind en nacht

func zet_wind(sterk: float, in_s := 0.0) -> void:
	_wind_doel = sterk
	_wind_stap = absf(sterk - wind) / in_s if in_s > 0.0 else INF
	_mik = _mikken() if sterk <= 0.0 and in_s > 0.0 else 1.0
	if in_s <= 0.0:
		wind = sterk
		if sterk <= 0.0:
			_draai = 0.0
			if is_nan(_rust): _hoek = KRUIS
			_rust = roundf(_hoek - 0.5) + 0.5
			_hoek = _rust
		_buig()
	waait = sterk > 0.0

func zet_nacht(donker: float, in_s := 0.0) -> void:
	if donker > 0.0 and _nacht.texture == null: _nacht.texture = Platen._textuur(NACHT)
	_nacht_doel = donker
	_nacht_stap = absf(donker - nacht) / in_s if in_s > 0.0 else INF
	if in_s <= 0.0:
		nacht = donker
		_kleur()

func _kleur() -> void:
	var gloed := Color.WHITE.lerp(SCHEMER, sin(nacht * PI))             # onderweg, 's avonds en 's morgens, wordt het licht even warm
	tint = Color.WHITE.lerp(NACHTTINT, nacht) * gloed.lerp(Color.WHITE, 0.5)      # half zo sterk: anders wordt het gras bruin
	_dag.modulate = gloed
	_nacht.visible = nacht > 0.0
	_nacht.modulate.a = nacht
	_los.modulate = tint
	_heuvel.modulate = tint
	_zee.modulate = tint
	for id: String in _dieren: _dieren[id].modulate = tint.lerp(Color.WHITE, 0.15)      # iets lichter dan de heuvel, zoals in de film
	if _eigen != null: _eigen.modulate = tint.lerp(Color.WHITE, 0.15)
	for h: _Hemel in [_hemel, _licht]:
		h.sterk = nacht
		h.queue_redraw()
	for s in _pollen: s.modulate = tint
	if nacht <= 0.0 and _nacht_doel <= 0.0: _nacht.texture = null        # de nacht komt maar een keer: geheugen vrij
	queue_redraw()

## Hoe hard het hier nu waait: een golf die van links naar rechts over de heuvel loopt.
func bries(x: float) -> float:
	return wind * (0.55 + 0.45 * sin(_t * 2.2 - x * 0.034)) * (0.8 + 0.4 * minf(1.0, maxf(0.0, _snel - 1.0)))

func _buig() -> void:
	for i in POLLEN.size():
		var q: Platen.Plaat = _gras["%d#%d" % [POLLEN[i][2], clampi(roundi(bries(POLLEN[i][0]) * 4.0), 0, 4)]]
		if q == null or _pollen[i].texture == q.tex: continue
		_pollen[i].texture = q.tex
		_pollen[i].offset = q.schuif
	for id: String in _dingen:                               # de bomen vooraan wiegen mee: elke rij van de kroon schuift een beetje op
		if not id.begins_with("boom"): continue
		var s: Sprite2D = _dingen[id]["s"]
		s.skew = snappedf(bries(s.position.x) * 0.085, 0.014)

# ------------------------------------------------------------------ de dieren op de heuvel

func zet_held(plaat: String, loopt := true) -> void:
	loopt = loopt and not Hoofd.rust
	held = plaat
	_opdracht += 1
	for id: String in _dieren: _dieren[id].queue_free()
	_dieren.clear()
	if plaat == "": return
	for q: Array in [["held", plaat, HELD, 0], ["komma", "muis@komma", KOMMA, 0]]:
		var doel := _voxel(Vector2(q[2], voet + (4.0 if q[0] == "komma" else 0.0)))
		var n: Node2D = Dier.maak({"oorsprong": [0, 0]}, q[0], q[1], doel, q[3])
		add_child(n)
		_dieren[q[0]] = n
		n.modulate = tint.lerp(Color.WHITE, 0.15)
		if loopt:
			n.zet_neer(_voxel(Vector2(320.0 if q[0] == "held" else 308.0, voet + (4.0 if q[0] == "komma" else 0.0))))
			_kom(n, doel, q[0], _opdracht)
		else:
			n.draai(0 if q[0] == "komma" else 3)
			_er(q[0], false)

func _voxel(p: Vector2) -> Vector2:
	return Platen.naar_voxel(p)

func _kom(n: Node2D, doel: Vector2, id: String, nr: int) -> void:
	var er: bool = await n.ga(PackedVector2Array([doel]))
	if not er or nr != _opdracht: return
	n.draai(0 if id == "komma" else 3)
	_er(id)
	n.doe("wuif", 1200)

func _er(id: String, vliegt := true) -> void:
	if id != "held" or _eigen == null or _eigen.visible: return
	_eigen.hand = Vector2(HELD + 10.0, voet - 24.0)
	_eigen.kant = 1.0
	_eigen.doel = vlieger_plek()
	_eigen.neer(_eigen.hand if vliegt else _eigen.doel)
	_eigen.visible = true
	if vliegt: Geluid.speel("vlieger", -12.0)

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	if wind != _wind_doel and delta > 0.0: wind = move_toward(wind, _wind_doel, _wind_stap * delta)
	if nacht != _nacht_doel and delta > 0.0:
		nacht = move_toward(nacht, _nacht_doel, _nacht_stap * delta)
		_kleur()
	for w in _wolken:
		w["x"] += w["v"] * delta * wind * wolkvaart * (1.0 + (_snel - 1.0) * 0.6)
		if w["x"] > BREED + 40.0: w["x"] = -44.0
		w["hop"] = move_toward(w["hop"], 0.0, delta * 1.6)
		w["s"].position = Vector2(roundf(w["x"]), w["y"] - roundf(sin(w["hop"] * PI) * 7.0))
	_wieken(delta)
	for id: String in _dingen: _ding(id, _dingen[id], delta)
	_snel = lerpf(_snel, 1.0, delta * 0.5)
	_vlaag -= delta
	if waait and _vlaag < 0.0: vlaag()
	_was.wind = wind * minf(1.35, 0.7 + 0.3 * _snel)
	_strepen.wind = wind
	_zee.wind = wind
	_buig_t += delta
	if _buig_t > 0.09:
		_buig_t = 0.0
		_buig()
	if _eigen != null and _eigen.visible and _dieren.has("held"): _eigen.hand = _dieren["held"].position + Vector2(10, -24)

func _ding(id: String, d: Dictionary, delta: float) -> void:
	d["t"] += delta
	var y := 0.0
	var boot := id.begins_with("boot")
	var schaap := id.begins_with("schaap")
	if not d["rij"].is_empty():
		d["hop"] += delta * 1000.0
		var r: Array = d["rij"][0]
		_zet_beeld(d["s"], r[0])
		y = -roundf(sin(minf(1.0, d["hop"] / r[1]) * PI) * r[2])
		if d["hop"] >= r[1]:
			d["hop"] = 0.0
			d["rij"].pop_front()
	elif id == "wieken": _zet_beeld(d["s"], d["beelden"][posmod(floori(_hoek), d["beelden"].size())])
	elif id == "rook": _zet_beeld(d["s"], ("mini_rook#%d" if wind > 0.35 else "rook_stil#%d") % (int(d["t"] * 1000.0 / d["ms"]) % 6))
	elif boot: _zet_beeld(d["s"], "boot#0" if wind > 0.25 else "boot_slap")
	elif schaap: _zet_beeld(d["s"], id + ("#3" if nacht > 0.55 else "#1" if fmod(d["t"], 6.0) < 0.9 else "#0"))
	elif id == "toren": _zet_beeld(d["s"], "mini_toren#0")
	if boot or id.begins_with("eend"): y += roundf(sin(d["t"] * 1.7) * (0.4 + 0.6 * wind))
	if id.begins_with("eend"): d["s"].position.x = d["px"].x + roundf(sin(d["t"] * 0.35) * 5.0)
	if boot:                                             # ze varen heen en weer zolang er wind is
		d["vaart"] = float(d.get("vaart", 0.0)) + delta * wind
		d["s"].position.x = d["px"].x + roundf(sin(d["vaart"] * 0.55 + (2.0 if id == "boot2" else 0.0)) * 8.0)
	d["s"].position.y = d["px"].y + y

## De wieken zijn zwaar: ze volgen de wind traag, en als hij weg is schommelen ze nog even om de stand waar ze blijven staan.
func _wieken(delta: float) -> void:
	if wind > 0.02:
		_rust = NAN
		_draai = lerpf(_draai, _tempo(wind, _snel), minf(1.0, delta * (2.4 if _snel > 1.2 else 1.3)))
	else:
		if is_nan(_rust):
			_mik = 1.0
			_rust = roundf(_hoek + _draai * 0.6) + 0.5
			var kruis := snappedf(_rust - KRUIS, 8.0) + KRUIS
			if absf(kruis - _rust) < 2.6: _rust = kruis
		_draai += ((_rust - _hoek) * 7.0 - _draai * 1.15) * delta
	_hoek += _draai * delta * (_mik if _snel < 1.2 else 1.0)

func _tempo(w: float, snel: float) -> float:
	return 1000.0 / _dingen["wieken"]["ms"] * snel * w

## Zakt de wind zo weg, waar blijven de wieken dan staan? Een klein beetje harder of zachter, en ze eindigen als een kruis: dan steken ze niet
## door het naambord heen. Rekent `_process` en `_wieken` vooruit.
func _mikken() -> float:
	const DT := 1.0 / 60.0
	var w := wind
	var v := _draai
	var sn := _snel
	var vast := 0.0
	var rekbaar := 0.0
	while w > 0.02:
		w -= _wind_stap * DT
		v = lerpf(v, _tempo(w, sn), DT * (2.4 if sn > 1.2 else 1.3))
		if sn < 1.2: rekbaar += v * DT
		else: vast += v * DT
		sn = lerpf(sn, 1.0, DT * 0.5)
	var eind := _hoek + vast + rekbaar + v * 0.6
	return clampf(1.0 + (snappedf(eind - KRUIS, 8.0) + KRUIS - eind) / maxf(1.0, rekbaar), 0.65, 1.35)

## Staan de wieken helemaal stil?
func staan_stil() -> bool:
	return wind <= 0.02 and not is_nan(_rust) and absf(_draai) < 0.4 and absf(_hoek - _rust) < 0.5

func _draw() -> void:
	if rij < 0.0: draw_rect(Rect2(0, rij - 4.0, BREED, 6.0 - rij), Color({"herfst": "9cc3e6", "winter": "a5cbea", "lente": "6fc4f4"}.get(_jaar, "8cc6ee")).lerp(LUCHT[1], nacht))

## Een windvlaag: de wieken gaan harder en alles zwiept even.
signal vlaagt()
func zet_wolken(x: Array) -> void:
	for i in _wolken.size(): _wolken[i]["x"] = x[i]

func vlaag() -> void:
	_vlaag = randf_range(7.0, 12.0)
	if not waait: return
	_snel = 2.6
	_strepen.vlaag()
	vlaagt.emit()

func _doe(id: String, wat: Array) -> void:
	_dingen[id]["rij"] = wat
	_dingen[id]["hop"] = 0.0

## De was: drie lakens aan een lijn voor de molen. Ze wapperen, hangen slap, en slaan bij een tik over de lijn heen.
class _Was extends Node2D:
	const A := Vector2(23, 415)            ## waar de palen staan
	const B := Vector2(68, 421)
	const PAAL := 21.0
	const GOED := [3, 18, 29]              ## plek op de lijn
	const SLAG := [11, 12, 13, 13, 12, 11]
	var goed := {}                         ## "0#3" -> Plaat: het laken en zijn stand
	var wind := 1.0
	var klap := 0.0
	var _t := 0.0
	var _nu := ""
	func vlak() -> Rect2: return Rect2(A.x - 2, A.y - PAAL - 4, B.x - A.x + 4, B.y - A.y + PAAL + 6)
	func _process(delta: float) -> void:
		_t += delta * (0.35 + 0.65 * wind)
		klap = maxf(0.0, klap - delta * 1.3)
		var nu := "".join(range(3).map(func(i: int) -> String: return str(_stand(i)) + " "))
		if nu == _nu: return
		_nu = nu
		queue_redraw()
	func _stand(i: int) -> int:
		var k := klap * 1.3 - (2 - i) * 0.12                # een klap gaat van links naar rechts langs de lijn
		if k > 0.0 and k < 1.0: return SLAG[mini(5, int((1.0 - k) * 6.0))]
		if wind < 0.12: return 0
		return 1 + int(_t * 6.0 + i * 1.7) % 4 if wind < 0.6 else 5 + int(_t * 9.0 + i * 2.6) % 6
	func _lijn_op(x: float) -> Vector2:
		var t := x / (B.x - A.x)
		return A.lerp(B, t) - Vector2(0, PAAL - 1.0) + Vector2(0, sin(t * PI) * 2.0)
	func _draw() -> void:
		for p: Vector2 in [A, B]:
			draw_rect(Rect2(p.x - 1, p.y - PAAL, 3, PAAL + 1), Color("5f473d"))
			draw_rect(Rect2(p.x, p.y - PAAL + 1, 1, PAAL - 1), Color("d0a87a"))
		_trek(int(B.x - A.x), _lijn_op, Color("fffaf0"))
		for i in 3:
			var q: Platen.Plaat = goed.get("%d#%d" % [i, _stand(i)])
			if q != null: draw_texture(q.tex, _lijn_op(GOED[i]).round() + q.schuif)
	## Een bijna platte lijn van `n` pixels, in stukken met dezelfde hoogte: dat scheelt veel tekenwerk.
	func _trek(n: int, op: Callable, k: Color) -> void:
		var van: Vector2 = op.call(0.0).round()
		for x in range(1, n + 1):
			var p: Vector2 = op.call(float(x)).round()
			if p.y == van.y and x < n: continue
			draw_rect(Rect2(van, Vector2(p.x - van.x, 1)), k)
			van = p

## Kleine golfjes op zee; zonder wind is hij spiegelglad.
class _Zee extends Node2D:
	var wind := 1.0
	var _golven: Array[Vector4] = []     ## x, rij, s sinds hij begon, hoe lang hij duurt
	var _over := 0.0
	func _init() -> void:
		for i in 9: _golven.append(_nieuw(randf() * 2.0))
	func _nieuw(t: float) -> Vector4:
		var y := randf_range(334.0, 352.0)
		return Vector4(randf_range(116.0 + (y - 334.0) * 2.2, 232.0), y, t, randf_range(1.4, 2.8))
	func _process(delta: float) -> void:
		_over += delta
		if _over < 0.12: return
		for i in _golven.size():
			var g := _golven[i]
			g.z += _over
			g.x += _over * 5.0 * wind
			if g.z > g.w: g = _nieuw(0.0)
			_golven[i] = g
		_over = 0.0
		if wind > 0.0 or visible: queue_redraw()
		visible = wind > 0.03
	func _draw() -> void:
		for g in _golven:
			var b := roundf(sin(g.z / g.w * PI) * 5.0 * wind)
			if b >= 1.0: draw_rect(Rect2(roundf(g.x - b * 0.5), roundf(g.y), b, 1), Color("d6f2ec"))

## De wind zelf: witte halen die over het dal trekken en omkrullen, met wat bloesem erbij.
class _Strepen extends Node2D:
	const LANG := 78.0
	var wind := 1.0
	var kleur: Array = []                  ## drie kleuren van wat er meewaait
	var _lijst: Array[Dictionary] = []
	var _wacht := 0.8
	var _blaadjes: Array[Vector4] = []
	var _over := 0.0
	func _init() -> void:
		for i in 9: _blaadjes.append(Vector4(randf() * 300.0, randf() * 330.0 + 180.0, randf() * TAU, i % 3))
	func vlaag() -> void:
		for i in 3: _erbij(i * 0.16)
	func _erbij(wacht := 0.0) -> void:
		if _lijst.size() < 5: _lijst.append({"p": Vector2(randf_range(-30.0, 130.0), randf_range(208.0, 452.0)), "l": randf_range(70.0, 130.0), "f": randf() * TAU, "k": randf_range(6.0, 9.5), "t": -wacht, "v": randf_range(105.0, 150.0)})
	func _process(delta: float) -> void:
		_over += delta
		if _over < 0.03: return                               # dertig keer per s is genoeg
		delta = _over
		_over = 0.0
		if wind <= 0.0 and _lijst.is_empty(): return
		_wacht -= delta * wind
		if _wacht <= 0.0 and wind > 0.2:
			_wacht = randf_range(0.7, 1.7)
			_erbij()
		for s in _lijst: s["t"] += delta * (0.45 + 0.55 * wind)
		_lijst = _lijst.filter(func(s: Dictionary) -> bool: return s["t"] * s["v"] < s["l"] + LANG + 60.0)
		for i in _blaadjes.size():
			var b := _blaadjes[i]
			b.z += delta * 2.6
			b.x += (20.0 + b.w * 6.0) * delta * wind
			b.y += (sin(b.z) * 9.0 * wind + 2.5 + 14.0 * (1.0 - wind)) * delta
			if b.x > 276.0: b = Vector4(-6.0, randf() * 260.0 + 190.0, b.z, b.w)
			_blaadjes[i] = b
		queue_redraw()
	## De weg van een haal: een golvende lijn, en aan het eind een krul.
	static func op(s: Dictionary, af: float) -> Vector2:
		var l: float = s["l"]
		if af <= l: return s["p"] + Vector2(af, sin(af * 0.045 + s["f"]) * 5.0)
		var r: float = s["k"]
		var a := (af - l) / r
		return s["p"] + Vector2(l, sin(l * 0.045 + s["f"]) * 5.0 - r) + Vector2(sin(a), cos(a)) * r * maxf(0.25, 1.0 - a * 0.13)
	func _draw() -> void:
		var hard := clampf(wind * 2.0, 0.25, 1.0)
		for s in _lijst:
			if s["t"] < 0.0: continue
			var kop: float = s["t"] * s["v"]
			var af := maxf(0.0, kop - LANG)
			var tot := minf(kop, s["l"] + s["k"] * 5.0)
			var vorig := op(s, af).round()
			while af < tot:                                      # stukken van een paar pixels die op dezelfde hoogte liggen: een rechthoek
				var p := vorig
				var stap := af
				while stap < tot and p.y == vorig.y and absf(p.x - vorig.x) < 7.0:
					stap += 1.5 if stap < s["l"] else 1.0
					p = op(s, stap).round()
				var deel := (af - (kop - LANG)) / LANG
				var a := clampf(deel * 1.6, 0.0, 0.95) * hard
				var dik := 2.0 if deel > 0.45 else 1.0
				var x := minf(vorig.x, p.x)
				var b := maxf(1.0, absf(p.x - vorig.x))
				draw_rect(Rect2(x, vorig.y, b, dik), Color(1, 1, 1, a))
				if af < s["l"]: draw_rect(Rect2(x, vorig.y + dik, b, 1), Color("7fb2d6", a * 0.5))      # een blauw randje, anders zie je hem niet voor de lichte lucht
				af = stap
				vorig = p
		if wind <= 0.05: return
		for b in _blaadjes: draw_rect(Rect2(roundf(b.x), roundf(b.y), 2.0 if sin(b.z * 1.7) > 0.0 else 1.0, 2.0 if sin(b.z * 1.7) < -0.4 else 1.0), Color(kleur[int(b.w)], minf(1.0, wind * 1.6)))

## Wat de nacht erbij heeft: sterren die twinkelen (achter de wolken), en het licht van de vuurtoren dat over zee draait (`voor`).
class _Hemel extends Node2D:
	const STERREN := [[STER, 1.0], [Vector2(28, 178), 0.4], [Vector2(222, 236), 0.7], [Vector2(62, 236), 0.2], [Vector2(136, 172), 0.8], [Vector2(244, 184), 0.5], [Vector2(20, 96), 0.3], [Vector2(196, 120), 0.6], [Vector2(80, 128), 0.9]]
	const LAMP := Vector2(249, 304)
	const RONDE := 5.2                   ## s
	const PLUS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
	const KRUIS := [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]
	var voor := false
	var maan := NAN                      ## rij van haar midden
	var sterk := 0.0
	var groot := 0.0                     ## de ster die je aantikte
	var _t := 0.0
	var _over := 0.0
	func _process(delta: float) -> void:
		if sterk <= 0.0: return
		_t += delta
		groot = maxf(0.0, groot - delta * 0.8)
		_over += delta
		if _over < 0.066: return
		_over = 0.0
		queue_redraw()
	func _draw() -> void:
		if sterk <= 0.3: return
		var a := (sterk - 0.3) / 0.7
		if voor: _lamp(a)
		else: _sterren(a)
	func _lamp(a: float) -> void:
		var zwaai := -cos(_t / RONDE * TAU)                     # -1 links ... 1 rechts, voor en achter ons langs
		var recht := 1.0 - absf(zwaai)                           # 1 = hij schijnt recht naar ons toe
		for i in int(170.0 * absf(zwaai) / 3.0):
			var af := i * 3.0
			var h := 3.0 + af * 0.13
			var x := LAMP.x + (af + 4.0 if zwaai > 0.0 else -af - 7.0)
			if x < -3.0 or x > 270.0: break
			draw_rect(Rect2(x, roundf(LAMP.y - h * 0.5 + af * 0.03), 3.0, roundf(h)), Color("ffebaa", 0.26 * a * (1.0 - af / 175.0)))
		var r := 5.0 + roundf(recht * 5.0)
		for q: Array in [[r + 3.0, 0.12], [r, 0.2]]: draw_circle(LAMP + Vector2(0.5, 0.5), q[0], Color("ffebaa", q[1] * a))
		draw_rect(Rect2(LAMP.x - 4, LAMP.y - 2, 9, 5), Color("ffebaa", a))
		draw_rect(Rect2(LAMP.x - 2, LAMP.y - 2, 5, 5), Color("fff9e4", a))
	func _sterren(a: float) -> void:
		if not is_nan(maan): draw_texture(_maan(), Vector2(MAAN - 39.5, roundf(maan - 39.5)), Color(1, 1, 1, a))
		for s: Array in STERREN:
			var p: Vector2 = s[0]
			var g := maxf(sin(_t * (1.6 + s[1]) + s[1] * 9.0), 0.0) + (groot * 3.0 if p == STER else 0.0)
			var k := Color("fff9e4", a)
			draw_rect(Rect2(p, Vector2.ONE), k)
			if g > 0.35 or p == STER: for d: Vector2 in PLUS: draw_rect(Rect2(p + d, Vector2.ONE), Color(k, a * 0.8))
			if g > 0.8: for d: Vector2 in PLUS: draw_rect(Rect2(p + d * 2.0, Vector2.ONE), Color(k, a * 0.55))
			if g > 1.4: for d: Vector2 in KRUIS: draw_rect(Rect2(p + d, Vector2.ONE), Color(k, a * 0.5))

	static var _schijf: ImageTexture
	## De volle maan met een krans van stippen, zoals die van de zomernacht (gereedschap/kunst/titel/dal.gd). Een keer getekend.
	static func _maan() -> ImageTexture:
		if _schijf != null: return _schijf
		var b := Image.create_empty(79, 79, false, Image.FORMAT_RGBA8)
		for y in range(-39, 40): for x in range(-39, 40):
			var af := Vector2(x, y).length()
			var k := Color.TRANSPARENT
			if af < 13.4:
				var krater := [[-5, -3, 2.6], [4, 3, 3.2], [-2, 6, 1.9], [5, -6, 1.6]].any(func(q: Array) -> bool: return Vector2(x - q[0], y - q[1]).length() < q[2])
				k = Color("efe0c4") if krater or Vector2(x - 3, y + 3).length() > 13.6 else Color("fff9e4") if Vector2(x - 4, y + 4).length() < 9.0 else Color("fff3cf")
			elif af < 21.0: k = Color("8f9cc4", 0.3)
			elif af < 39.0 and (af < 30.0 and (x + y) % 2 == 0 or y % 2 == 0 and posmod(x, 4) == (absi(y) / 2 % 2) * 2): k = Color("8f9cc4", 0.22)
			b.set_pixel(x + 39, y + 39, k)
		_schijf = ImageTexture.create_from_image(b)
		return _schijf

## Voor de film: een wolkje stof (plof!) of iets anders uit deeltjes.gd, een twinkeling, en een schaap dat zomaar een sprongetje maakt.
func stof(p: Vector2, aantal: int, breed: float) -> void: _deel.strooi("stof", p, aantal, breed)
func strooi(soort: String, p: Vector2, aantal: int, breed: float) -> void: _deel.strooi(soort, p, aantal, breed)
## Dierentaal, met een gewoon geluidje als dit dier er geen heeft. Staan de dierengeluiden uit, dan is het stil.
func roep(wie: String, gevoel: String, woorden: int, anders: String) -> void:
	if not Geluid.dier(wie, gevoel, woorden) and Geluid.staat_aan("dierengeluiden"): Geluid.speel(anders, -4.0)

func glans(p: Vector2) -> void: _deel.glans(p)
func hup(id: String) -> void: _doe(id, [[id + "#1", 160.0, 0.0], [id + "#2", 300.0, 9.0], [id + "#2", 300.0, 9.0], [id + "#1", 700.0, 0.0]])

# ------------------------------------------------------------------ tikken

## id -> vlak in eenheden van het scherm; wat achteraan staat gaat voor.
func vlakken() -> Dictionary:
	var uit := {}
	for i in _wolken.size():
		var w: Sprite2D = _wolken[i]["s"]
		uit["wolk%d" % (i + 1)] = _naar(Rect2(w.position + w.offset, w.region_rect.size), _dal, 0.0)
	if nacht > 0.5: uit["ster"] = _naar(Rect2(STER - Vector2(16, 16), Vector2(33, 33)), _dal, 0.0)
	uit["was"] = _naar(_was.vlak(), _dal, 1.0)
	for id: String in ["boot1", "boot2", "toren", "eend1", "eend2", "wieken", "schaap1", "schaap2", "schaap3"]:
		var s: Sprite2D = _dingen[id]["s"]
		uit["molen" if id == "wieken" else id] = _naar(Rect2(s.position + s.offset, s.region_rect.size), _dal, 3.0)
	var dorp := Rect2(144, EINDER + 40, 100, 86)
	uit["dorp"] = _naar(dorp, _dal, 0.0)
	if _eigen != null and _eigen.visible: uit["vlieger"] = _naar(_eigen.vlak(), self, 2.0)
	for id: String in _dieren: uit[id] = _naar(_dieren[id].vlak(), self, 2.0)
	return uit

func _naar(r: Rect2, van: Node2D, ruim: float) -> Rect2:
	r = r.grow(ruim)
	return Rect2((r.position + (van.position if van != self else Vector2.ZERO)) * schaal + position, r.size * schaal)

func tik(p: Vector2) -> String:
	var v := vlakken()
	var raak := ""
	for id: String in v: if v[id].has_point(p): raak = id
	var hier := (p - position) / schaal
	match raak:
		"held":
			_dieren["held"].doe("blij", 1000)
			roep("speler_" + held.get_slice("@", 0), "blij", 2, EIGEN.get(held.get_slice("@", 0), "tjilp"))
			_deel.strooi("hart", _dieren["held"].position + Vector2(0, -40), 3, 8.0)
		"komma":
			_dieren["komma"].doe("praat", 1500)
			roep("komma", "blij", 5, "piepmuis")
		"vlieger":
			_eigen.lus()
			Geluid.speel("zwiep")
		"molen":
			if waait:
				_snel = 5.0
				_draai = maxf(_draai, 16.0)
				Geluid.speel("wieken")
			else:                                            # een duwtje: ze zwaaien uit en komen weer op hun plek
				_draai += 7.0
				Geluid.speel("krak", -4.0)
		"was":
			_was.klap = 1.0
			Geluid.speel("vlag", -4.0)
		"ster":
			_hemel.groot = 1.0
			Geluid.speel("ster", -6.0)
		"schaap1", "schaap2", "schaap3":
			if nacht > 0.55: _doe(raak, [[raak + "#3", 300.0, 0.0], [raak + "#1", 900.0, 0.0]])
			else: hup(raak)
			Geluid.speel("bee", -8.0 if nacht > 0.55 else 0.0)
		"toren":
			_doe("toren", [["mini_toren#1", 260.0, 0.0], ["mini_toren#0", 200.0, 0.0], ["mini_toren#1", 260.0, 0.0], ["mini_toren#0", 200.0, 0.0], ["mini_toren#1", 1300.0, 0.0]])
			Geluid.speel("scheepshoorn", -6.0)
		"boot1", "boot2":
			var b := "boot#0" if wind > 0.25 else "boot_slap"
			_doe(raak, [[b, 260.0, 6.0], [b, 200.0, 3.0]])
			_deel.strooi("druppel", _dingen[raak]["s"].position + _dal.position, 5, 6.0)
			Geluid.speel("plonsje")
		"eend1", "eend2":
			_doe(raak, [["eend#0", 240.0, 7.0], ["eend#0", 200.0, 4.0]])
			_deel.strooi("druppel", _dingen[raak]["px"] + _dal.position, 5, 5.0)
			Geluid.speel("kwak")
		"dorp":
			_deel.strooi("noot", hier, 5, 12.0)
			Geluid.speel("klok")
		_:
			if raak.begins_with("wolk"):
				_wolken[int(raak.substr(4)) - 1]["hop"] = 1.0
				_deel.strooi("druppel", hier + Vector2(0, 6), 5, 14.0)
				Geluid.speel("bee" if randf() < 0.3 else "poef", -4.0)
			elif hier.y < HEUVEL and waait:
				vlaag()
				Geluid.speel("windvlaag", -4.0)
			else:
				_deel.strooi("blad" if hier.y > HEUVEL + 30.0 else "ster", hier, 5, 8.0)
				Geluid.speel("ritsel", -4.0)
	return raak
