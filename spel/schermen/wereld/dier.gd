# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een dier (of maatje) op een plek: staat, kijkt, wacht, loopt, juicht. Zijn plaats is `voxel`; het beeld volgt vanzelf.
##   dier.houding = "praat"          blijft zo staan: "" stil, praat slaapt sip zit draagt kijk ... (alles uit de atlas dieren)
##   dier.doe("blij", 900)           even, en dan terug naar `houding`: blij juich schrik wuif wijs kwispel knipper snuif ...
##   dier.kijk_naar(px)              draait naar een punt op het beeld
##   await dier.ga(punten)           loopt langs voxelpunten; true = er, false = kreeg intussen iets anders te doen
##   dier.zet_op("pet")              een bewoner krijgt iets op (dracht.gd); "" = af
##   await dier.opdracht("spring")   spring buk buig zit val: even, en dan staat hij weer zoals hij stond. klein = true: een klein beetje
##   dier.zet_droom("droom_sok")     hij slaapt: een muts, belletjes, en een wolkje met een plaatje uit beeld/slaap; "" = wakker
## Bestaat een houding voor dit dier niet, dan staat het gewoon stil.

signal stapt()                    ## een voet komt neer
signal _er(gelukt: bool)

const Dracht := preload("res://schermen/wereld/dracht.gd")
const Spul := preload("res://schermen/wereld/spul.gd")
const Droom := preload("res://schermen/wereld/droom.gd")
const VOOR := 4000
## voxels per tik (15 per s), staplengte, wip, voor de bekendste. Van een dier dat hier niet staat komt het uit zijn eigen vel (Platen.loop).
const LOOP := {
	"hond": [1.13, 0.35, 1.6], "poes": [1.13, 0.35, 1.6], "konijn": [1.3, 0.20, 3.8], "gans": [0.87, 0.45, 1.0], "vos": [1.21, 0.41, 1.2],
	"kangoeroe": [1.04, 0.32, 4.5], "egel": [1.04, 0.22, 0.9], "muis": [1.3, 0.21, 1.4], "vogel": [1.21, 0.21, 2.3], "uil": [1.04, 0.26, 2.3],
}
const KLEIN: Array[String] = ["egel", "muis", "vogel", "uil"]
const TEMPO := 2.42               ## vlotter dan in het rekenspel: een hond haalt 41 voxels per seconde
const HOOGSTENS := 1.9            ## s: een lange weg gaat in draf
const HARDST := 2.0
const PAS := 1.35                 ## zoveel langer zijn de passen daarbij, anders trippelen ze
## Hoe lang een beeldje van een houding duurt (ms), voor houdingen met A en B
const MS := {"kwispel": 150, "praat": 170, "wuif": 190, "blij": 170, "juich": 160, "schrik": 110, "slaapt": 900, "fladder": 90, "sluip": 220, "hap": 200, "vlieg": 90, "dut": 600}

const ZIT: Array[String] = ["zit", "lig", "slaapt", "slaaptA"]

static var _schaduwen := {}

var wie := ""                      ## "speler", "maatje" of het id van een bewoner
var plaat := ""                    ## "vos" of "vos@bakker"
var soort := ""
var pak := ""
var drager := ""                   ## "speler" of "komma": die dragen wat het kind koos (Kleren), een bewoner nooit
var voxel := Vector2.ZERO
var hoogte := 0.0                  ## voxels boven de vloer: hij zit op een bed. Gaat hij lopen, dan springt hij eraf
var diep := 0.0                    ## zoveel verder naar voren getekend: voor het bed waar hij op zit
var kijkt := 0
var wacht_op_je := false           ## wuift af en toe en heeft een tekstwolkje
var houding := "":
	set(w):
		if houding == w: return
		houding = w
		_pose = false
		_rij.clear()
		_toon_houding()
var licht := 0.0:                  ## 0 tot 1: ingedrukt
	set(w):
		licht = w
		_lijf.self_modulate = Color.WHITE.lerp(Color(1.28, 1.24, 1.14), w)

var offset_lucht := Vector2.ZERO   ## zo ver hangt het nu van zijn plek in de lucht; de schaduw blijft op de grond
var _plek := {}
var _lijf := Sprite2D.new()
var _schaduw := Sprite2D.new()
var _wolk: Sprite2D
var zonder_wolk := false:          ## een groot moment: zijn tekstwolkje is zolang weg
	set(w):
		zonder_wolk = w
		if _wolk != null: _wolk.visible = not w
var _dracht: Array[Dracht] = []
var _druk := false                 ## hij voert een opdracht uit
var _pose := false                 ## en een ander zegt hoe hij daarbij staat (toon): dan telt `houding` even niet
var _wie := ""                     ## de naam in de atlas: `plaat`, of `soort` als dat pak er niet is
var _naam := ""
var _rij: Array = []               ## wat er nu even te zien is: [houding, ms, sprongetje]
var _rij_t := 0.0
var _klok := 0.0
var _volgende := 1.0
var _punten := PackedVector2Array()
var _loopt := false
var _v := 0.0
var _vmax := 1.0
var _gang := 0.0
var _gangmaat: Array = LOOP["hond"]

static func maak(plek: Dictionary, wie_: String, plaat_: String, waar: Vector2, kijkt_: int) -> Node2D:
	var d := (load("res://schermen/wereld/dier.gd") as GDScript).new() as Node2D
	d._begin(plek, wie_, plaat_, waar, kijkt_)
	return d

func _begin(plek: Dictionary, wie_: String, plaat_: String, waar: Vector2, kijkt_: int) -> void:
	_plek = plek
	wie = wie_
	plaat = plaat_
	soort = plaat_.get_slice("@", 0)
	pak = plaat_.get_slice("@", 1) if plaat_.contains("@") else ""
	_wie = plaat_ if Platen.heeft("dieren", plaat_ + "/rust/0") else soort      # van sommige dieren is er alleen een in dit pak (mol@slaap)
	if not Platen.heeft("dieren", _wie + "/rust/0"):
		push_warning("wereld: dier '%s' staat niet in de atlas; er komt een hond" % plaat_)
		soort = "hond"
		pak = ""
		_wie = soort
	drager = Kleren.drager_van(_wie)
	if drager != "": Kleren.nu.veranderd.connect(_omgekleed)
	_gangmaat = LOOP[soort] if LOOP.has(soort) else Platen.loop(_wie, Platen.loop(soort, LOOP["hond"]))
	name = wie_
	_schaduw.texture = _maak_schaduw(soort in KLEIN)
	_schaduw.z_as_relative = false
	_schaduw.z_index = 1
	add_child(_schaduw)
	_lijf.centered = false
	add_child(_lijf)
	_volgende = randf_range(0.8, 3.0)
	kijkt = kijkt_
	zet_neer(waar)
	_beeld("rust")

func zet_neer(waar: Vector2) -> void:
	voxel = waar
	_plaats()

## Het voetpunt in kunstpixels.
func voet() -> Vector2:
	return position

func vlak() -> Rect2:
	if _lijf.texture == null: return Rect2(position + Vector2(-26, -46), Vector2(52, 50))
	return Rect2(position + _lijf.offset + _lijf.position, _lijf.texture.get_size())

func loopt() -> bool:
	return _loopt

## Het plaatje zelf, om te kijken of een vinger het raakt.
func lijf() -> Sprite2D:
	return _lijf

## Onder welke naam hij in de atlas staat, en welk beeld er nu van hem te zien is ("loopA").
func atlas() -> String: return _wie
func beeld() -> String: return _naam

## Even van een ander (een speelvorm): hij beweegt niet uit zichzelf, tot vast(false). Intussen zet toon() hem in een houding en schuif je zijn lijf().
func vast(ja: bool) -> void:
	_druk = ja
	_pose = false
	offset_lucht = Vector2.ZERO
	_rij.clear()
	if ja: return
	_lijf.position = Vector2.ZERO
	_toon_houding()

func toon(naam: String) -> void:
	_pose = _druk
	_beeld(naam)

var _zat := []                     ## waar hij vandaan kwam toen hij ergens op ging zitten (zit_op)
## Hij rijdt mee op iets wat beweegt (een slee): zijn voetpunt in kunstpixels, zijn houding, zijn kant en de laag. Nog eens = een eindje verder.
func zit_op(px: Vector2, houding_: String, kijkt_: int, z: int) -> void:
	if _zat.is_empty():
		halt()
		_zat = [voxel, kijkt]
	vast(true)
	houding = houding_
	kijkt = kijkt_
	_toon_houding()
	zet_schaduw(false)
	position = px
	z_index = z
	visible = true

## Hij stapt eraf, en staat weer waar hij stond.
func sta_af() -> void:
	if _zat.is_empty(): return
	var was := _zat
	_zat = []
	houding = ""
	kijkt = was[1]
	vast(false)
	zet_schaduw(true)
	zet_neer(was[0])
func zet_schaduw(ja: bool) -> void: _schaduw.visible = ja

## Alles in de plaat zelf: het materiaal voor de avond en dergelijke.
func zet_materiaal(m: Material) -> void:
	_lijf.material = m
	for d in _dracht: d.material = m
	for k: Variant in get_meta("slaapspul", []): if is_instance_valid(k) and k is Spul: k.zet_materiaal(m)

# ------------------------------------------------------------------ kijken en doen

## Naar een punt op het beeld. Van voren ziet een dier er het liefst uit; alleen als het punt duidelijk hoger ligt, kijkt het om.
func kijk_naar(px: Vector2, omhoog := false) -> void:
	var d := px - position
	if d.length() < 4.0: return
	draai(richting(d, kijkt, 0.9 if omhoog else 99.0))

func draai(naar: int) -> void:
	if kijkt == naar: return
	kijkt = naar
	_beeld(_naam)

## Kijkrichting voor een beweging op het scherm. 0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder. `nu` blijft bij twijfel.
static func richting(d: Vector2, nu := 0, helling := 0.12) -> int:
	var rechts := nu in [0, 1]
	if absf(d.x) > 1.5 and absf(d.x) > absf(d.y) * 0.15: rechts = d.x > 0.0
	var op := d.y < -absf(d.x) * helling
	if rechts: return 1 if op else 0
	return 2 if op else 3

func doe(naam: String, ms := 900) -> void:
	if _loopt or _druk or Hoofd.rust: return
	_rij.clear()
	_rij_t = 0.0
	if houding in ZIT and not heeft("zit" + naam + "A"):     # wie zit of ligt staat daar niet voor op: een wipje is genoeg
		for i in maxi(1, ms / 400): _rij.append([_stil(), 400, 1.6])
		return
	if houding in ZIT: naam = "zit" + naam
	if heeft(naam + "M"):                         # eerst A, dan M, en B tot het om is: de draak bolt zijn wangen, en dan bloeit de bloem
		for q: Array in [["A", 380, 1.0], ["M", 240, 2.0], ["B", maxi(500, ms - 620), 0.0]]: _rij.append([naam + str(q[0]), q[1], q[2]])
		return
	var beide := heeft(naam + "A")
	if not beide and not heeft(naam):
		_rij.append(["rust", ms, 5.0])          # dan maar een sprongetje
		return
	var stap: int = MS.get(naam, 180) if beide else ms
	for i in maxi(1, roundi(float(ms) / stap)):
		_rij.append([naam + ("AB"[i % 2] if beide else ""), stap, 5.0 if naam in ["blij", "juich", "schrik"] else 0.0])

## Heeft dit dier deze houding?
func heeft(naam: String) -> bool:
	return Platen.heeft("dieren", "%s/%s/0" % [_wie, naam])

func _toon_houding() -> void:
	if _loopt: return
	_beeld(_stil())

## De houding als er niets bijzonders is; houdingen met A en B wisselen.
func _stil() -> String:
	if houding == "": return "rust"
	if heeft(houding + "A") and heeft(houding + "B"): return houding + "AB"[int(_klok * 1000.0 / MS.get(houding, 180)) % 2]
	return houding

func _leef(delta: float) -> void:
	_klok += delta
	var wip := 0.0
	if not _rij.is_empty():
		_rij_t += delta * 1000.0
		while not _rij.is_empty() and _rij_t >= _rij[0][1]:
			_rij_t -= _rij[0][1]
			_rij.pop_front()
		if not _rij.is_empty():
			_beeld(_rij[0][0])
			wip = sin(_rij_t / _rij[0][1] * PI) * _rij[0][2]
	if _rij.is_empty() and not _pose:
		_beeld(_stil())
		if houding == "" and _klok > _volgende:
			_volgende = _klok + randf_range(1.6, 4.2)
			_iets()
	if not _druk: _lijf.position = Vector2(0.0, -roundf(wip)) + offset_lucht.round()
	if _wolk != null: _wolk.position.y = vlak().position.y - position.y - 5.0 + (1.0 if fmod(_klok, 1.2) < 0.6 else 0.0)

## Wat een dier doet als het niets te doen heeft. Knipperen het meest; wie op je wacht, wuift.
func _iets() -> void:
	var r := randf()
	if r < 0.45: doe("knipper", 130)
	elif wacht_op_je and r < 0.8: doe("wuif", 1100)
	elif heeft("kwispelA") and r < 0.8: doe("kwispel", 1200)
	elif heeft("snuif") and r > 0.94: doe("snuif", 900)
	else: doe("kijk", 1100)

## Het wolkje boven wie iets te zeggen heeft.
func zet_wolk(ja: bool) -> void:
	wacht_op_je = ja
	if not ja or slaapt():                               # wie slaapt heeft al een wolkje
		if _wolk != null: _wolk.queue_free()
		_wolk = null
	elif _wolk == null:
		_wolk = Sprite2D.new()
		_wolk.texture = _maak_wolk()
		_wolk.visible = not zonder_wolk
		_wolk.z_as_relative = false
		_wolk.z_index = VOOR + 5
		_wolk.position = Vector2(0.0, vlak().position.y - position.y - 5.0)
		add_child(_wolk)

# ------------------------------------------------------------------ iets op hebben, een opdracht, een droom

## Een stuk, of meer: "glas+pan".
func zet_op(stukken: String) -> void:
	for d in _dracht: d.queue_free()
	_dracht.clear()
	for stuk in stukken.split("+", false):
		if not Dracht.is_er(stuk):
			push_warning("wereld: '%s' om op te zetten is er niet" % stuk)
			continue
		var d := Dracht.new(stuk)
		d.material = _lijf.material
		_dracht.append(d)
		_lijf.add_child(d)
	_kleed_om()

func dracht() -> String:
	return "+".join(_dracht.map(func(d: Dracht) -> String: return d.stuk))

func _kleed_om() -> void:
	for d in _dracht: d.volg(self)

## houding, en hoe hij beweegt: [omhoog, omlaag, ms, keren]. Omlaag = de hele plaat zakt, alsof hij door zijn knieen gaat.
const OPDRACHT := {"spring": ["juich", 34.0, 0.0, 520, 1], "buk": ["sip", 0.0, 5.0, 1100, 1], "buig": ["sip", 0.0, 4.0, 520, 2], "zit": ["zit", 0.0, 1.0, 1300, 1], "val": ["slaapt", 5.0, 0.0, 1500, 1]}

func opdracht(naam: String, klein := false) -> void:
	if naam == "rol":
		await rol(klein)
		return
	if not OPDRACHT.has(naam):
		push_warning("wereld: opdracht '%s' ken ik niet; wel %s en om" % [naam, OPDRACHT.keys() + ["rol", "tol", "plons"]])
		return
	if Hoofd.rust or _druk: return
	if _loopt: halt()
	var o: Array = OPDRACHT[naam]
	var h: String = o[0] if heeft(o[0]) or heeft(o[0] + "A") else ""      # die houding heeft dit dier niet: dan met een sprongetje
	var deel := 0.35 if klein else 1.0
	var om: float = o[1] if h != "" or o[1] > 0.0 else 8.0
	_druk = true
	_rij.clear()
	toon(houding if klein and naam in ["buk", "buig"] and houding != "" else h + ("" if heeft(h) else "A") if h != "" else _stil())
	var t := create_tween()
	for i in int(o[4]):
		if om > 0.0:
			t.tween_method(func(q: float) -> void: _lijf.position = Vector2(0.0, -roundf(sin(q * PI) * om * deel)), 0.0, 1.0, (0.3 if naam == "val" else o[3] / 1000.0) * (0.6 + 0.4 * deel))
			if naam == "val": t.tween_interval(o[3] / 1000.0 * (0.4 if klein else 1.0))
		else:
			t.tween_callback(func() -> void: _lijf.position = Vector2(0.0, roundf(o[2] * deel)))
			t.tween_interval(o[3] / 1000.0 * (0.5 if klein else 1.0))
			t.tween_callback(func() -> void: _lijf.position = Vector2.ZERO)
			t.tween_interval(0.14)
	await t.finished
	_druk = false
	_pose = false
	_lijf.position = Vector2.ZERO
	_toon_houding()

## Hij rolt om, als een bal: een slag opzij en een slag terug, in kwarten (dan blijven de pixels recht).
func rol(klein := false) -> void:
	if Hoofd.rust or _druk: return
	if _loopt: halt()
	_druk = true
	_rij.clear()
	_beeld("juichA" if heeft("juichA") else _stil())
	var buik := Vector2(0.0, -15.0)
	var kant := 1.0 if kijkt in [0, 1] else -1.0
	for i in [1, 2, 3, 4, 3, 2, 1, 0]:
		var hoek: float = i * TAU / 4.0 * kant
		_lijf.rotation = hoek
		_lijf.position = (buik - buik.rotated(hoek) + Vector2(i * 7.0 * kant, -3.0 if i % 2 else 0.0)).round()
		var t := create_tween()
		t.tween_interval((0.24 if i == 4 else 0.15) * (0.7 if klein else 1.0))
		await t.finished
	_lijf.rotation = 0.0
	_lijf.position = Vector2.ZERO
	_druk = false
	_toon_houding()

## Hij draait rond als een tol, steeds trager, en staat dan nog even te wiebelen.
func tol(klein := false) -> void:
	if Hoofd.rust or _druk: return
	if _loopt: halt()
	_druk = true
	_rij.clear()
	var was := kijkt
	_beeld("juichA" if heeft("juichA") and not klein else _stil())
	var keer := 9 if klein else 17                          # het laatste kwart is weer zijn eigen kant
	for i in keer:
		draai((was + i) % 4)
		_lijf.position = Vector2(0.0, -2.0 if i % 2 else 0.0)
		var t := create_tween()
		t.tween_interval(0.055 + 0.10 * pow(i / float(keer), 2.0))
		await t.finished
	draai(was)
	_beeld("sip" if heeft("sip") else _stil())
	for x: float in [3.0, -3.0, 2.0, -2.0, 1.0, 0.0]:       # alles draait nog
		_lijf.position = Vector2(x, 0.0)
		var t := create_tween()
		t.tween_interval(0.13)
		await t.finished
	_druk = false
	_lijf.position = Vector2.ZERO
	_toon_houding()

## Hij slaapt: een muts over zijn ogen, belletjes, en een wolkje met waar hij van droomt (een plaat droom_* uit beeld/slaap); "" = wakker. Zonder eigen
## `houding` staat hij te slapen, dat kan elk dier. De speelvorm met de slapers (schermen/slapers) neemt het zo over.
func zet_droom(plaat_: String) -> void:
	for k: Variant in get_meta("slaapspul", []): if is_instance_valid(k): k.queue_free()
	set_meta("slaapspul", [])
	if houding == "knipper": houding = ""
	if plaat_ == "":
		zet_wolk(wacht_op_je)
		return
	if houding == "": houding = "knipper"
	var wacht := wacht_op_je
	var spul := Spul.new(self)
	var droom := Droom.new(spul, plaat_)
	get_parent().add_child(droom)
	set_meta("slaapspul", [spul, droom])
	zet_wolk(wacht)

func slaapt() -> bool: return not get_meta("slaapspul", []).is_empty()

# ------------------------------------------------------------------ vliegen

## Komt van `van` (kunstpixels vanaf zijn plek) aanvliegen; wie niet kan vliegen springt het laatste stukje.
func vlieg_in(van: Vector2, s: float) -> void:
	_vlucht(van if heeft("vliegA") else Vector2(0, -18), Vector2.ZERO, s if heeft("vliegA") else 0.25, false)

## Vliegt weg en is er dan niet meer.
func vlieg_weg(naar: Vector2, s: float) -> void:
	_vlucht(Vector2.ZERO, naar if heeft("vliegA") else Vector2.ZERO, s, true)

func _vlucht(van: Vector2, naar: Vector2, s: float, weg: bool) -> void:
	houding = "vlieg" if heeft("vliegA") else ""
	var d := naar - van
	if absf(d.x) > 1.0: draai(richting(Vector2(d.x, absf(d.y)), kijkt))
	var vorm := func(deel: float) -> void:
		offset_lucht = van.lerp(naar, deel)
		modulate.a = 1.0 - deel if weg else minf(1.0, deel * 4.0)
	vorm.call(0.0)
	var t := create_tween()
	t.tween_method(vorm, 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN if weg else Tween.EASE_OUT)
	t.tween_callback(func() -> void:
		if weg: queue_free()
		else: houding = "")

# ------------------------------------------------------------------ lopen

func ga(punten: PackedVector2Array) -> bool:
	sta_af()                                             # het kind liep weg midden in de rit
	while _druk: await get_tree().process_frame          # eerst uitvoeren wat hij deed
	if _loopt: _er.emit(false)
	_rij.clear()
	if punten.is_empty():
		_stop()
		return true
	if hoogte > 0.0 and not await _eraf(punten[0]): return false
	if Hoofd.rust:
		var vorig := voxel if punten.size() < 2 else punten[-2]
		draai(richting(Platen.naar_pixel(punten[-1].x - vorig.x, punten[-1].y - vorig.y), kijkt))
		zet_neer(punten[-1])
		_stop()
		return true
	_punten = punten
	var basis: float = _gangmaat[0] * 15.0 * TEMPO
	_vmax = clampf(_rest() / HOOGSTENS, basis, basis * HARDST)
	_loopt = true
	return await _er

## Van een bed of een stoel af: met een sprongetje op de vloer.
func _eraf(naar: Vector2) -> bool:
	houding = ""
	var van := voxel
	var hoog := hoogte
	draai(richting(Platen.naar_pixel(naar.x - van.x, naar.y - van.y, -hoog), kijkt))
	if not Hoofd.rust:
		_druk = true
		_rij.clear()
		_beeld("blij" if heeft("blij") else "rust")
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			voxel = van.lerp(naar, q)
			hoogte = lerpf(hoog, 0.0, q * q)
			_plaats()
			_lijf.position.y = -roundf(sin(q * PI) * 9.0), 0.0, 1.0, 0.36)
		await t.finished
		_druk = false
		_lijf.position = Vector2.ZERO
		stapt.emit()
	hoogte = 0.0
	diep = 0.0
	zet_neer(naar)
	return true

func _stop() -> void:
	_punten.clear()
	_loopt = false
	_v = 0.0
	_lijf.position = Vector2.ZERO
	_volgende = _klok + randf_range(0.8, 2.0)
	_toon_houding()

## De rest van de weg in een sprintje.
func haast() -> void:
	if _loopt: _vmax = maxf(_vmax, _rest() / 0.22)

## Hij loopt zoveel keer zo hard als nu.
func tempo(keer: float) -> void:
	if _loopt: _vmax *= keer

## Loopt met iemand mee: elke keer een nieuw punt (voxel), ook als hij al onderweg is.
func mee_naar(v: Vector2) -> void:
	if _loopt: _punten = PackedVector2Array([v])
	elif voxel.distance_to(v) > 5.0: ga(PackedVector2Array([v]))

## Sta stil waar je bent.
func halt() -> void:
	if not _loopt: return
	_stop()
	_er.emit(false)

func _rest() -> float:
	var som := 0.0
	var vorig := voxel
	for p in _punten:
		som += vorig.distance_to(p)
		vorig = p
	return som

func _loop(delta: float) -> void:
	var trek := _vmax / 0.14                       # in 0,14 s op gang; aan het eind net zo snel weer stil
	if _rest() < _v * _v / (2.0 * trek): _v -= trek * delta
	else: _v += trek * delta
	_v = clampf(_v, 0.22 * _vmax, _vmax)
	var over := _v * delta
	var kijk := Vector2.ZERO
	while over > 0.0 and not _punten.is_empty():
		var weg := _punten[0] - voxel
		var af := weg.length()
		if af <= over:
			voxel = _punten[0]
			_punten.remove_at(0)
			over -= af
		else:
			voxel += weg / af * over
			over = 0.0
		kijk = weg if af > 0.01 else kijk
	var maat := _gangmaat
	var basis: float = maat[0] * 15.0 * TEMPO
	var vorige := int(_gang)
	_gang += _v * delta / (maat[1] * 16.0 * PAS * sqrt(_vmax / basis))      # wie harder gaat, neemt grotere stappen
	if int(_gang) != vorige: stapt.emit()
	if kijk != Vector2.ZERO: kijkt = richting(Vector2((kijk.x - kijk.y) * 2.0, kijk.x + kijk.y), kijkt)
	var been: String = ["A", "M", "B", "M"][int(_gang * 2.0) % 4]
	var stap: String = {"draagt": "draagt", "sjouw": "sjouw", "sip": "sjok"}.get(houding, "loop")
	_beeld(stap + ("A" if stap == "sjok" and been == "M" else been))
	_plaats()
	_lijf.position = Vector2(roundf(sin(_gang * PI) * 1.6) if soort == "gans" else 0.0, -roundf(absf(sin(_gang * PI)) * maat[2]))
	if _punten.is_empty():
		_stop()
		_er.emit(true)

func _process(delta: float) -> void:
	if Hoofd.rust: return
	if _loopt: _loop(minf(delta, 0.05))
	else: _leef(minf(delta, 0.1))

# ------------------------------------------------------------------ beeld

func _plaats() -> void:
	position = Platen.op_plek(_plek, voxel.x, voxel.y, hoogte)
	z_index = laag(voxel.x + voxel.y + diep)

## Van diepte (x + z + d) naar z_index; dezelfde maat voor dieren, dingen en voorwerpen.
static func laag(diepte: float) -> int:
	return clampi(roundi(diepte * 4.0) + 1000, 2, VOOR - 1)

func _beeld(naam: String) -> void:
	var sleutel := naam + str(kijkt)
	if _lijf.get_meta("beeld", "") == sleutel: return
	_lijf.set_meta("beeld", sleutel)
	_naam = naam
	var q: Platen.Plaat = Kleren.plaat(drager, soort, naam, kijkt) if drager != "" else null
	if q == null: q = Platen.dier(soort, naam, kijkt, pak)
	if q == null: return
	_lijf.texture = q.tex
	_lijf.offset = q.schuif
	_kleed_om()

func _omgekleed(wie_: String) -> void:
	if wie_ != drager: return
	_lijf.set_meta("beeld", "")
	_beeld(_naam)

static func _maak_schaduw(klein: bool) -> Texture2D:
	if not _schaduwen.has(klein):
		var b := 22 if klein else 36
		var h := 9 if klein else 15
		var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in b:
				if Vector2((x + 0.5) / b * 2.0 - 1.0, (y + 0.5) / h * 2.0 - 1.0).length() < 1.0: img.set_pixel(x, y, Color(0.29, 0.23, 0.36, 0.26))
		_schaduwen[klein] = ImageTexture.create_from_image(img)
	return _schaduwen[klein]

static func _maak_wolk() -> Texture2D:
	if not _schaduwen.has("wolk"):
		_schaduwen["wolk"] = teken([
			"..RRRRRRRRRRRRR..", ".RPPPPPPPPPPPPPR.", "RPPPPPPPPPPPPPPPR", "RPPPPPPPPPPPPPPPR", "RPPPiiPPiiPPiiPPR", "RPPPiiPPiiPPiiPPR",
			"RPPPPPPPPPPPPPPPR", "RsPPPPPPPPPPPPPsR", ".RsssssssssssssR.", "..RRRRRPPRRRRRR..", "......RPPR.......", ".......RR........"],
			{"R": Stijl.RAND, "P": Stijl.PAPIER, "i": Stijl.INKT, "s": Stijl.PAARS})
	return _schaduwen["wolk"]

## Een klein plaatje uit tekst: een letter per pixel, "." is doorzichtig.
static func teken(rijen: Array, kleuren: Dictionary) -> ImageTexture:
	var img := Image.create_empty(str(rijen[0]).length(), rijen.size(), false, Image.FORMAT_RGBA8)
	for y in rijen.size():
		for x in str(rijen[y]).length():
			if kleuren.has(rijen[y][x]): img.set_pixel(x, y, kleuren[rijen[y][x]])
	return ImageTexture.create_from_image(img)
