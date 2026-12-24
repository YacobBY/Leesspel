# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Wat er ligt, gebeurt. Zeven keer wie en zes keer doet: elke zin is een plaatje, een beweging en een plek, en niets is apart getekend.
##   toneel.begin(wereld, invoer)
##   toneel.start(["kaas", "danst"], {"kracht": 1.1})       hij blijft het doen
##   await toneel.gezien()                                  zo lang kijkt iedereen eerst
##   await toneel.herstel()                                 de zin is uit elkaar: alles staat weer zoals het stond
## Wie een echt ding van de plek is (`echt`) doet het met dat ding, Komma doet het zelf, en de rest valt als los plaatje op staplek `steen`.
## Lost de zin de hobbel op, dan eindigt het ding waar het hoort: in zijn gewone beeld, of in `hobbel.beeld`.

const Pop := preload("res://schermen/stenen/pop.gd")
const Dier := preload("res://schermen/wereld/dier.gd")

const VEL := "stenen"
const KLEIN := 0.375                     ## op de plank thuis: zo groot is alles daar (met de camera op 2,0 is dat 3 van de 4 schermpixels)
const MAAT := 0.40                       ## s per pas van de dans
const NOOT := 0.50                       ## s per noot
## Zo lang kijkt iedereen voor er iemand iets zegt (s), na het begin.
const KIJK := {"danst": 2.1, "groeit": 1.6, "slaapt": 2.4, "zingt": 2.3, "vliegt": 2.9, "loopt_weg": 3.2}
## Beeldjes tijdens het zingen: van ons eigen plaatje, en van een echt ding.
const ZINGT := {"kaas": ["kaas#1", "kaas#2"], "hoed": ["hoed#0", "hoed#1"]}
const ZINGT_ECHT := {"kaas": ["kaas#2", "kaas#4"], "put": ["put#1", "put#2"]}
## Wie op een plek meezingt met een ding: vleermuizen aan de balk (kunstpixels).
const KOOR := {"tunnel/kar": [Vector2(92, 53), Vector2(111, 44), Vector2(130, 36)]}

## Een echt ding waarvan maar een stuk meedoet: het gat zit in een berg aarde, en de berg blijft staan. [beeld, het losse stuk, wat eroverheen gaat, waar het
## losse stuk staat vanaf het voetpunt van het ding].
const DEEL := {"tunnel/gat": ["gat_klein", "gat_los", "gat_hap", Vector2(-3, 2)]}
## Waar iets zonder voeten langs schuift: over de wand, langs de graat, om de paal, en terug (voetpunten in kunstpixels).
const SCHUIFT := {"tunnel/gat": [Vector2(65, 260), Vector2(98, 214), Vector2(133, 132), Vector2(160, 62), Vector2(190, 124), Vector2(148, 206), Vector2(65, 260)]}

var wereld: Scherm
var vloer: Node2D
var plek := {}
var echt := {}
var klein := false
var wie := ""                            ## "" = er gebeurt niets
var doet := ""
var noten := ""                          ## het eigen wijsje van het kind, als de put dat zingt
var klaar := false                       ## de oplossing is af: het ding staat waar het hoort

var _pop: Pop
var _los: Sprite2D
var _ding := {}
var _mee: Array[Dictionary] = []
var _dier: Node2D
var _was_houding := ""
var _goed := {}
var _naar := Vector2.ZERO
var _van_y := 0.0
var _t := 0.0
var _in := 0.0
var _kracht := 1.0
var _keer := {}
var _haast := false
var _terug := false
var _vleugels: Array[Sprite2D] = []
var _voeten: Array[Sprite2D] = []
var _muts: Sprite2D
var _bel: Bel
var _koor: Array[Sprite2D] = []
var _kijk := 0.0
var _hap: Sprite2D                         ## het stukje berg over de plaats waar het gat zat
var _tussen: Sprite2D                      ## het beeld van straks, al onderweg
var _plek_los := Vector2.INF
var _rent: Pop                             ## Komma, achter de kaas aan
var _plat: Node2D                         ## Komma, plat onder iets dat te groot werd

func begin(w: Scherm, in_: Dictionary) -> void:
	wereld = w
	vloer = w.toneel()
	plek = w.plek
	echt = in_.get("echt", {})
	klein = bool(in_.get("klein", false))
	_jullie(false)

## Het dier van de plek dat nu zelf meedoet; waar het plaatje nu is (voor een ballonnetje); en of het net weer op zijn plaats gaat.
func dier() -> Node2D: return _dier
func vlak() -> Rect2: return Rect2(_pop.position - Vector2(12.0, _pop.lang()), Vector2(24.0, _pop.lang()))
func ruimt_op() -> bool: return _terug

# ------------------------------------------------------------------ beginnen en ophouden

func start(z: Array, o := {}) -> void:
	laat_los()
	wie = z[0]
	doet = z[1]
	_kracht = float(o.get("kracht", 1.0))
	_goed = o.get("goed", {})
	noten = str(o.get("noten", ""))
	klaar = false
	_t = 0.0
	_kijk = 0.0
	_haast = false
	_keer.clear()
	_naar = Vector2.ZERO
	_kies()
	if _goed.has("opzij") and wereld.dier("speler") != null: wereld.call("_boog", {"boog": "speler", "naar": str(_goed["opzij"]), "ms": 380, "hoog": 16, "houding": "juich"})      # hij komt hierlangs: jij springt eerst opzij
	if Hoofd.rust:
		if not _goed.is_empty(): _af()
		return
	if _is_los(): Geluid.speel("plop")
	_in = 0.40 if _is_los() else 0.12
	_beweeg(0.0)

## Wie doet het: Komma, een echt ding (met alles wat er op dezelfde plaats bij hoort: de haan op de put), of ons eigen plaatje.
func _kies() -> void:
	var e := "" if klein else str(echt.get(wie, ""))
	if e == "maatje" and wereld.dier("maatje") != null:
		_dier = wereld.dier("maatje")
		if _dier.loopt(): _dier.halt()
		_was_houding = _dier.houding
		_pop = Pop.new()
		_pop.pak(vloer, _dier.position, [_dier.lijf()], _dier.z_index)
		_dier.zet_schaduw(false)                                # die loopt met de pop mee
		_pop.schaduw = 1.0
		return
	var id := e.get_slice("/", 1)
	var dingen: Dictionary = wereld.dingen()
	if id != "" and e.get_slice("/", 0) == str(plek.get("id", "")) and dingen.has(id) and not dingen[id].get("weg", false):
		_ding = dingen[id]
		if _ding.has("wiebel"): _ding["wiebel"].kill()
		var deel: Array = DEEL.get(e, [])
		if not deel.is_empty() and _ding.get("naam", "") == deel[0] and Platen.heeft(VEL, deel[1]):
			_kies_deel(deel)
			return
		var lagen := [_ding["s"]]
		_mee = [_ding]
		for ander: String in dingen:
			var a: Dictionary = dingen[ander]
			if ander != id and a["g"]["x"] == _ding["g"]["x"] and a["g"]["z"] == _ding["g"]["z"] and a["s"].visible and not a["g"].get("ver", false):      # wat plat op de grond ligt blijft liggen
				lagen.append(a["s"])
				_mee.append(a)
		for a in _mee: a["stenen_bezig"] = a["bezig"]
		for a in _mee: if a["lus"].size() < 2 or a == _ding: a["bezig"] = true
		_pop = Pop.new()
		_pop.pak(vloer, _ding["px"] + _ding["schuif"], lagen, _ding["s"].z_index)
		return
	_los = Sprite2D.new()
	_los.centered = false
	_beeldje(wie + "#0")
	var v := plaats_los()
	vloer.add_child(_los)
	_los.visible = false
	_los.material = wereld.licht_voor()
	_los.position = v[0]
	if wie == "muis":                                      # op de plank, in het klein: Komma kijkt naar zichzelf
		var n: Node2D = wereld.dier("maatje")
		var q: Platen.Plaat = Kleren.plaat(n.drager, n.soort, str({"slaapt": "slaapt", "zingt": "praatB", "vliegt": "juichA"}.get(doet, "rust")), 0) if n != null and n.drager != "" else null
		if q != null:
			_los.texture = q.tex
			_los.offset = q.schuif
		elif n != null:
			_los.texture = n.lijf().texture
			_los.offset = n.lijf().offset
	_pop = Pop.new()
	_pop.pak(vloer, v[0], [_los], v[1], false)
	_pop.schaduw = 0.0 if wie == "gat" else 1.0
	if klein: _pop.scale = Vector2.ONE * KLEIN

func _kies_deel(deel: Array) -> void:
	_mee = [_ding]
	_ding["stenen_bezig"] = _ding["bezig"]
	_ding["bezig"] = true
	var s: Sprite2D = _ding["s"]
	for i in 2:
		var n := Sprite2D.new()
		var q := Platen.plaat(VEL, deel[2 - i])
		n.centered = false
		n.texture = q.tex
		n.offset = q.schuif
		n.position = _ding["px"] + (deel[3] if i == 1 else Vector2.ZERO)
		n.z_index = s.z_index + 1 + i
		n.material = wereld.licht_voor(false)
		vloer.add_child(n)
		if i == 0: _hap = n
		else: _los = n
	_los.visible = false
	_pop = Pop.new()
	_pop.pak(vloer, _los.position, [_los], _los.z_index, false)

## [voetpunt, z_index] van een los plaatje.
func plaats_los() -> Array:
	if klein:
		for id: String in ["lade_plank", "plank"]:
			var r: Rect2 = wereld.vlak_van(id)
			if r.has_area(): return [Vector2(r.get_center().x, r.position.y + r.size.y * 0.42).round(), Dier.VOOR - 1]      # voor alles wat er verder nog op de plank staat
	var s: Array = plek.get("staan", {}).get("steen", [])
	if s.is_empty():
		var v := Platen.van_plek(plek, Vector2(float(plek["maat"][0]) * 0.5 + 34.0, 236.0))
		s = [v.x, v.y]
	if _plek_los == Vector2.INF: _plek_los = _zoek_plek(Platen.op_plek(plek, s[0], s[1]))
	return [_plek_los, wereld.laag(_plek_los)]

## Zo dicht mogelijk bij staplek `steen`, maar waar je het helemaal ziet: het kind kan overal staan als de la opengaat, ook net daar.
func _zoek_plek(bij: Vector2) -> Vector2:
	var hier: Rect2 = wereld.zicht().grow_individual(-30, 0, -30, 0)
	var beste := bij
	var laagst := INF
	for j in range(-4, 4):
		for i in range(-7, 8):
			var p := (bij + Vector2(i, j) * 13.0).round()
			if p.x < hier.position.x or p.x > hier.end.x or p.y < 190.0 or p.y > 306.0 or not wereld.vrij(Platen.van_plek(plek, p)): continue
			var kist := Rect2(p + Vector2(-23, -46), Vector2(46, 52))
			var n := bij.distance_to(p) / 90.0
			for d: Node2D in wereld.dieren().values(): n += 3.0 * kist.intersection(d.vlak().grow(-5.0)).get_area() / kist.get_area()
			for e: String in echt.values():
				var q: Dictionary = wereld.ding(e)
				if q.is_empty() or q.get("weg", false): continue
				var r := Rect2(q["s"].position + q["s"].offset, q["s"].texture.get_size())
				n += kist.intersection(r.grow(-minf(8.0, r.size[r.size.min_axis_index()] * 0.5))).get_area() / kist.get_area()
			if n < laagst: n += 2.5 * wereld.bedekt(p)      # het duurste stuk: alleen als hij nog kan winnen
			if n < laagst:
				laagst = n
				beste = p
	return beste

## Ons eigen plaatje, dat er eerst niet was (en dus niet het gat uit de berg).
func _is_los() -> bool: return _los != null and _ding.is_empty()

func _beeldje(naam: String) -> void:
	if not _is_los() or wie == "muis" or not Platen.heeft(VEL, naam): return
	var q := Platen.plaat(VEL, naam)
	_los.texture = q.tex
	_los.offset = q.schuif

func haast() -> void: _haast = true

## Tot iedereen het gezien heeft, of tot de oplossing af is. Een tik maakt het korter.
func gezien() -> void:
	if Hoofd.rust: return
	while is_inside_tree() and wie != "":
		var u := _t - _in
		if klaar and u > 0.4 or _goed.is_empty() and (u > KIJK[doet] or _haast and u > 0.7): return
		await get_tree().process_frame

## Alles weer zoals het stond.
func herstel() -> void:
	if wie == "" or _terug: return
	if klaar or Hoofd.rust or _pop == null:
		laat_los()
		return
	_terug = true
	Geluid.speel("schuiffluit_neer", -4.0)
	_strooi("stof", _pop.position + Vector2(0, -4), 8, 14.0)
	_ruim_aan()
	if _dier != null: _dier.houding = _was_houding
	var t := create_tween().set_parallel()
	var s := 0.34 if not _is_los() else 0.2
	if not _is_los():
		_pop.rek = Vector2(0.84, 1.2) if doet == "groeit" else _pop.rek
		_pop.groot = 1.0
		for v: Array in [["opzij", 0.0], ["buig", 0.0], ["rilling", 0.0]]: t.tween_property(_pop, v[0], v[1], s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(_pop, "hoog", 0.0, s).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(_pop, "rek", Vector2.ONE, s + 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		t.tween_property(_pop, "rek", Vector2(1.25, 0.1), s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	if _rent != null: t.tween_property(_rent, "opzij", 0.0, s).set_trans(Tween.TRANS_QUAD)
	if _plat != null and is_instance_valid(_plat): t.tween_property(_plat, "rek", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished
	if _is_los() and _pop != null:
		_strooi("stof", _pop.position + Vector2(0, -6), 10, 12.0)
		Geluid.speel("poef", -6.0)
	elif doet in ["vliegt", "loopt_weg", "groeit"]: Geluid.speel("plof", -8.0)
	laat_los()

func _ruim_aan() -> void:
	for l: Array in [_vleugels, _voeten, _koor]:
		for s: Sprite2D in l: if is_instance_valid(s): s.queue_free()
		l.clear()
	if _muts != null and is_instance_valid(_muts): _muts.queue_free()
	_muts = null
	if _bel != null and is_instance_valid(_bel): _bel.queue_free()
	_bel = null

## Meteen: de wereld krijgt haar spullen terug, ook als het kind halverwege weggaat.
func laat_los() -> void:
	_ruim_aan()
	for p: Variant in [_pop, _plat, _rent]:
		if p == null or not is_instance_valid(p): continue
		p.laat_los()
		p.queue_free()
	if (_plat != null or _rent != null) and is_instance_valid(wereld) and wereld.dier("maatje") != null:
		wereld.dier("maatje").zet_schaduw(true)
		wereld.dier("maatje").houding = ""
	_pop = null
	_plat = null
	_rent = null
	for n: Variant in [_los, _hap, _tussen]: if n != null and is_instance_valid(n): n.queue_free()
	_los = null
	_hap = null
	_tussen = null
	for a in _mee:
		if is_instance_valid(a["s"]): a["s"].visible = not a.get("weg", false)
		a["bezig"] = a.get("stenen_bezig", false)
		a.erase("stenen_bezig")
	if not _mee.is_empty() and is_instance_valid(wereld): for a in _mee: wereld.laat_zien(a)
	_mee.clear()
	_ding = {}
	if _dier != null and is_instance_valid(_dier):
		_dier.houding = _was_houding
		_dier.zet_schaduw(true)
	_dier = null
	if is_instance_valid(wereld): wereld.zwijg()
	wie = ""
	doet = ""
	_terug = false

func _exit_tree() -> void:
	laat_los()
	_jullie(true)

## Op de plank kijk je met je eigen ogen: van zo dichtbij zou je anders alleen de bovenkant van je kop zien.
func _jullie(ja: bool) -> void:
	if klein and is_instance_valid(wereld): for id: String in ["speler", "maatje"]: if wereld.dier(id) != null: wereld.dier(id).visible = ja

## Waar de oplossing eindigt: [het ding, zijn beeld ("" = dat heeft het niet), de plaat daarvan]. Dat is hetzelfde ding in een ander beeld (`beeld`; het gat wordt een deur), of een ander ding dat
## er tot nu toe niet stond (`naar`; de kar op het spoor).
func _einde() -> Array:
	var d := _ding
	var beeld := str(_goed.get("beeld", _ding["g"]["beeld"][0]))
	if _goed.has("naar"):
		if not wereld.ding(_goed["naar"][0]).is_empty(): d = wereld.ding(_goed["naar"][0])
		beeld = str(_goed["naar"][1])
	var q: Platen.Plaat = wereld.plaat_van(d, beeld)
	return [d, beeld if q != null else "", q]

## De oplossing is er: wat we zagen bewegen is nu het ding op de plaats waar het hoort.
func _af() -> void:
	klaar = true
	_t = _in
	_ruim_aan()
	if _ding.is_empty(): return
	var e := _einde()
	var d: Dictionary = e[0]
	_ding["schuif"] = Vector2.ZERO
	if d != _ding:
		wereld.zet_beeld(_ding["g"]["id"], "")
		_mee.erase(_ding)
		_ding["bezig"] = false
	if e[1] != "": wereld.zet_beeld(d["g"]["id"], e[1])
	wereld.schuif_op(d)
	if _pop == null: return
	if e[1] != "" or _hap == null: _pop.groot = 1.0
	if _hap != null: _hap.hide()
	_pop.wissel(d["s"], d["px"])
	if d != _ding: _ding = {}
	_pop.opzij = 0.0
	_pop.hoog = 0.0
	_pop.buig = 0.0
	_pop.rilling = 0.0
	_pop.schaduw = 0.0

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if wie == "" or _pop == null or Hoofd.rust: return
	_t += minf(delta, 0.05)
	if not _terug: _beweeg(_t)
	_zet_erbij()

func _beweeg(t: float) -> void:
	if t < _in:
		if _is_los():                                        # hij valt uit de lucht, en stuitert een keer
			var q := t / _in
			_pop.hoog = (1.0 - q * q / 0.36) * (70.0 if not klein else 30.0) if q < 0.6 else sin((q - 0.6) / 0.4 * PI) * 9.0
			_pop.rek = Vector2.ONE if q < 0.6 else Vector2(1.0, 1.0) + Vector2(0.16, -0.2) * (1.0 - (q - 0.6) / 0.4)
			if q >= 0.6 and _eerste("land"):
				Geluid.speel("plof", -6.0)
				_strooi("stof", _pop.position, 6, 10.0)
		return
	var u := t - _in
	if klaar:                                                # nog een keer naveren, en dan staat het
		_pop.rek = Vector2.ONE + Vector2(-0.5, 1.0) * -0.16 * exp(-6.0 * u) * cos(u * 17.0)
		return
	_kijkers(u)
	match doet:
		"danst": _danst(u)
		"groeit": _groeit(u)
		"slaapt": _slaapt(u)
		"zingt": _zingt(u)
		"vliegt": _vliegt(u)
		"loopt_weg": _loopt_weg(u)

## Een keer waar per naam.
func _eerste(naam: String) -> bool: return _nieuw(naam, 0)
## Waar zodra de teller `naam` op een nieuw getal staat.
func _nieuw(naam: String, n: int) -> bool:
	if int(_keer.get(naam, -1)) >= n: return false
	_keer[naam] = n
	return true

## Zo ver ligt de plaats waar het ding straks hoort, vanaf waar het nu staat.
func _weg_te_gaan() -> Vector2:
	if _naar != Vector2.ZERO or _ding.is_empty() or not _eerste("naar"): return _naar
	var e := _einde()
	if e[1] == "": return Vector2.ZERO
	var q: Platen.Plaat = e[2]
	var r := _pop.vlak()
	if _hap != null: return Vector2.ZERO                       # het gat blijft in zijn berg
	_naar = e[0]["px"] + q.schuif + Vector2(q.maat().x * 0.5, q.maat().y) - _pop.thuis - Vector2(r.get_center().x, r.end.y)
	_van_y = _pop.thuis.y
	return _naar

## Halverwege draait hij zich om naar hoe hij er straks bij staat.
func _keer_om() -> void:
	if not _goed.has("naar") or not _eerste("keer_om"): return
	var e := _einde()
	if e[1] == "": return
	var q: Platen.Plaat = e[2]
	var r := _pop.vlak()
	_tussen = Sprite2D.new()
	_tussen.centered = false
	_tussen.texture = q.tex
	_tussen.offset = q.schuif
	_tussen.material = _pop.materiaal()
	_tussen.z_index = _pop.z_index
	var thuis := _pop.thuis
	_pop.wissel(_tussen, thuis)
	_tussen.set_meta("voet", Vector2(r.get_center().x, r.end.y) - q.schuif - Vector2(q.maat().x * 0.5, q.maat().y))

# ------------------------------------------------------------------ de zes bewegingen

func _danst(u: float) -> void:
	var f := u / MAAT
	var n := int(f)
	var q := f - n
	var lang := _pop.lang()
	var land := pow(maxf(0.0, cos(q * TAU)), 5.0)
	if wie == "gat": _danst_gat(f, n, q, land)
	else:
		_pop.hoog = sin(q * PI) * clampf(800.0 / lang, 7.0, 13.0) * _kracht
		_pop.buig = sin(f * PI) * clampf(lang * 0.19, 6.0, 19.0)
		_pop.rek = Vector2(1.0 + 0.10 * land, 1.0 - 0.13 * land)
	if _nieuw("maat", n):
		if n < 8 or n < 28 and n % 2 == 0: Geluid.speel("hupplof", -3.0 if n < 8 else -12.0)
		if n < 6 and wie != "gat": _strooi("stof", _pop.position + Vector2(0, _pop.hoog), 3, _pop.vlak().size.x * 0.3)
		if _dier != null: _dier.draai(posmod(_dier.kijkt + (3 if n % 8 < 4 else 1), 4) if n % 4 == 3 else [0, 3][n % 2])      # doodernstig, met een draai aan het eind
		if n % 2 == 1: _publiek("blij", 340)
	if _goed.is_empty(): return
	const PASSEN := 7
	if wie != "gat":
		var weg := _weg_te_gaan()
		var deel := minf(1.0, (n + smoothstep(0.0, 1.0, q)) / PASSEN)
		_pop.opzij = weg.x * deel
		_pop.thuis.y = _van_y + weg.y * deel
		if n >= 3: _keer_om()
	if n >= PASSEN:
		Geluid.speel("klop")
		_af()

## Een gat heeft geen voeten: het wiebelt en rekt, en bij de oplossing blijft het bij elke pas een stukje wijder.
func _danst_gat(f: float, n: int, q: float, land: float) -> void:
	var wijd := 1.0 + (minf(6.0, n + smoothstep(0.0, 0.5, q)) * 0.15 if not _goed.is_empty() else 0.0)
	_pop.rek = Vector2(wijd + 0.18 * sin(f * PI), wijd - 0.14 * sin(f * PI) - 0.06 * land)
	_pop.opzij = sin(f * PI) * 5.0
	_pop.rilling = 1.6

func _groeit(u: float) -> void:
	const HAP := 0.34
	if u < HAP:                                              # eerst een beetje in elkaar
		if _eerste("diep"): Geluid.speel("schuiffluit_op")
		var q := smoothstep(0.0, 1.0, u / HAP)
		_pop.rek = Vector2(1.0 + 0.16 * q, 1.0 - 0.24 * q)
		_pop.rilling = 1.4 * q
		return
	var v := u - HAP
	if _eerste("groot"):
		_pop.groot = 2.0
		_pop.rilling = 0.0
		Geluid.speel("boing")
		_strooi("stof", _pop.position, 14, _pop.vlak().size.x * 0.7)
		_publiek("schrik", 700)
		if wie == "kar" and not _ding.is_empty() and _pop.vlak().size.x > 70.0: _maak_plat()
	var veer := exp(-4.6 * v) * cos(v * 15.0)
	_pop.rek = Vector2(1.0 - 0.14 * veer, 1.0 + 0.26 * veer * _kracht)
	if _goed.is_empty(): _pop.opzij = _blijf_in_beeld() * minf(1.0, v * 5.0)
	if v > 1.4 and _goed.is_empty(): _pop.rek.y = 1.0 + 0.012 * sin((v - 1.4) * 2.4)
	if not _goed.is_empty() and v > 0.55: _af()

## Zoveel moet hij opzij om er, twee keer zo groot, nog helemaal op te staan.
func _blijf_in_beeld() -> float:
	if klein: return 0.0
	var r := _pop.vlak()
	var links: float = wereld.zicht().position.x + 4.0 - (_pop.thuis.x + r.position.x * 2.0)
	var rechts: float = links - 8.0 + wereld.zicht().size.x - r.size.x * 2.0
	return roundf(maxf(0.0, links) if links > 0.0 else minf(0.0, rechts))

## Wat te groot wordt, zet Komma even klem. Hij kijkt erbij alsof het zo hoort.
func _maak_plat() -> void:
	var n: Node2D = wereld.dier("maatje")
	if n == null: return
	var voor := _pop.position + Vector2(-_pop.vlak().size.x * 0.28, 16.0)
	_plat = Pop.new()
	(_plat as Pop).pak(vloer, voor.round(), [n.lijf()], _pop.z_index + 60)
	(_plat as Pop).thuis = voor.round()
	n.houding = "kijk"
	n.zet_schaduw(false)
	create_tween().tween_property(_plat, "rek", Vector2(1.24, 0.58), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _slaapt(u: float) -> void:
	if wie == "gat":                                         # het valt dicht, als een oog; af en toe gluurt het
		if _eerste("dicht"): Geluid.speel("schuiffluit_neer", -5.0)
		var glurt := fposmod(u, 4.6)
		var open := smoothstep(0.0, 0.2, glurt - 3.4) * (1.0 - smoothstep(0.0, 0.2, glurt - 3.9)) * 0.22 if u > 3.0 else 0.0
		_pop.rek = Vector2(1.0 + 0.06 * minf(1.0, u * 3.0), maxf(0.12, 1.0 - u * 3.4) + open)
		if _hap != null: _pop.hoog = _pop.lang() * 0.5 * (1.0 - _pop.rek.y)
	else:
		if _dier != null and _eerste("lig"): _dier.houding = "slaapt"
		var zak := smoothstep(0.0, 0.5, u)
		var adem := sin((u - 0.6) * TAU / 2.4) if u > 0.6 else 0.0
		_pop.hoog = -2.0 * zak
		_pop.rek = Vector2(1.0 + 0.05 * zak - 0.02 * adem, 1.0 - 0.08 * zak + 0.045 * adem)
		_pop.buig = 3.0 * zak + adem
		if u > 0.25 and _eerste("muts"): _zet_muts()
	if u > 0.6:
		if _eerste("bel"):
			_bel = Bel.new()
			_pop.aan.add_child(_bel)
		var n := int((u - 0.6) / 2.4)
		if _nieuw("snurk", n) and n < 6: Geluid.speel("snurk", -3.0 - n * 3.0)

func _zingt(u: float) -> void:
	var rij := noten if noten != "" else "lmh"
	var duur := NOOT if noten == "" else Geluid.WIJSJE_MS / 1000.0
	var rust_ := 1.0 if noten == "" else 5.0
	var ronde := duur * rij.length() + duur * rust_
	var n := int(u / ronde)
	var w := fposmod(u, ronde)
	var i := int(w / duur)
	var q := w / duur - i
	if i < rij.length():
		var veer := exp(-3.6 * q) * cos(q * 9.0)
		var hoogte: float = {"l": 0.6, "m": 0.9, "h": 1.25}.get(rij[i], 0.9)
		_pop.rek = Vector2(1.0 - 0.07 * veer * hoogte, 1.0 + 0.15 * veer * hoogte * _kracht)
		_pop.buig = lerpf(_pop.buig, 5.0 if i % 2 else -5.0, 0.16)
		if _nieuw("noot", n * 10 + i):
			_noot(rij[i])
			_mond(true, i)
			if i == 0 and n < 3:
				if noten != "": Geluid.eigen(noten, "put")
				else: Geluid.speel("zingt", -2.0 - 5.0 * n)
			if i == 1: _publiek("blij", 700)
			for k in _koor.size(): _koor_beeld(k, 2 if k % 2 == i % 2 else 1)
	else:
		_pop.rek = _pop.rek.lerp(Vector2.ONE, 0.2)
		_pop.buig = lerpf(_pop.buig, 0.0, 0.1)
		if _nieuw("stil", n): _mond(false, 0)
	if _eerste("koor"): _haal_koor()

func _mond(open: bool, i: int) -> void:
	if _is_los():
		var r: Array = ZINGT.get(wie, [wie + "#0"])
		_beeldje(str(r[i % r.size()]) if open and wie == "hoed" else str(r[-1]) if open else str(r[0]))
	elif not _ding.is_empty() and ZINGT_ECHT.has(wie):
		var naam := str(ZINGT_ECHT[wie][i % 2]) if open else str(_ding["lus"][0])
		wereld.laat_zien(_ding, naam)
	elif _dier != null: _dier.houding = "praat" if open else ""

func _noot(hoogte: String) -> void:
	var k := "lmh".find(hoogte)
	var s := Noot.new()
	var q := Platen.plaat(VEL, "noot#%d" % maxi(0, k))
	if q == null: return
	s.texture = q.tex
	s.van = _pop.position + _pop.punt(randf_range(-0.5, 0.5), 0.9)
	s.op = 26.0 + 17.0 * k
	s.z_index = Dier.VOOR + 4
	if klein:
		s.scale = Vector2(0.5, 0.5)
		s.op *= 0.45
	vloer.add_child(s)

## Wat aan de balk hangt wordt wakker en zingt mee.
func _haal_koor() -> void:
	if klein or _ding.is_empty(): return
	for p: Vector2 in KOOR.get("%s/%s" % [plek.get("id", ""), wie], []):
		var s := Sprite2D.new()
		s.centered = false
		s.position = p
		s.z_index = Dier.VOOR + 1
		s.set_meta("p", p)
		vloer.add_child(s)
		_koor.append(s)
		_koor_beeld(_koor.size() - 1, 0)

func _koor_beeld(k: int, n: int) -> void:
	var q := Platen.plaat(VEL, "vleermuis#%d" % n)
	if q == null: return
	_koor[k].texture = q.tex
	_koor[k].offset = q.schuif
	_koor[k].position = _koor[k].get_meta("p") + Vector2(0, n - 1)

func _vliegt(u: float) -> void:
	if wie == "gat":
		_fladdert(u)
		return
	const OP := 0.42
	var r := _pop.vlak()
	if u < OP:
		var q := u / OP
		_pop.rek = Vector2(1.0 + 0.12 * sin(q * PI), 1.0 - 0.2 * sin(q * PI))
		if _eerste("vleugels"):
			_zet_vleugels()
			Geluid.speel("poef", -8.0)
			if _dier != null: _dier.houding = "schrik"
		return
	var v := u - OP
	if v < 0.05: _pop.rek = Vector2(0.88, 1.18)
	else: _pop.rek = _pop.rek.lerp(Vector2.ONE, 0.09)
	_pop.z_index = Dier.VOOR + 2
	_pop.schaduw = 1.0
	var slag := sin(v * TAU * 3.2) * 2.0
	if v < 5.0 and _nieuw("slag", int(v / 0.62)) or v < 24.0 and _nieuw("slag", 100 + int(v / 2.4)): Geluid.speel("vleugels", -4.0 if v < 5.0 else -14.0)
	if _nieuw("kijk", int(v * 1.5)) and int(v * 1.5) % 5 == 1: _publiek("juich" if int(v) < 3 else "blij", 700)
	var was := Vector2(_pop.opzij, _pop.hoog)
	if not _goed.is_empty():                                 # met een boog over de balk, en dan op zijn plaats
		var weg := _weg_te_gaan()
		var q := clampf(v / 2.7, 0.0, 1.0)
		var s := smoothstep(0.0, 1.0, q)
		_pop.opzij = weg.x * s + sin(q * TAU) * -26.0
		_pop.opzij = maxf(_pop.opzij, wereld.zicht().position.x + r.size.x * 0.5 - r.get_center().x - _pop.thuis.x)
		_pop.hoog = pow(sin(q * PI), 0.75) * minf(112.0, _pop.thuis.y - r.size.y * 0.9) + slag
		_pop.thuis.y = _van_y + weg.y * s
		if q > 0.45: _keer_om()
		_pop.buig = clampf((_pop.opzij - was.x) * -2.4, -9.0, 9.0)
		if q >= 1.0:
			Geluid.speel("plof")
			_strooi("stof", _pop.position + Vector2(0, 8), 12, 30.0)
			_publiek("juich", 900)
			_af()
		return
	var m := _midden()                                       # een rondje boven in beeld
	var breed := maxf(16.0, 118.0 - r.size.x * 0.5) if not klein else 54.0
	var baan := Vector2(m.x + sin(v * 1.35) * breed, m.y + r.size.y * 0.5 + cos(v * 1.35) * (20.0 if not klein else 7.0))
	var naar := Vector2(baan.x - _pop.thuis.x, _pop.thuis.y - baan.y)
	if klein: naar = Vector2(30.0 + sin(v * 1.35) * breed, 56.0 + cos(v * 1.35) * -14.0)
	var in_ := smoothstep(0.0, 1.0, minf(1.0, v / 1.3))
	_pop.opzij = lerpf(_pop.opzij, naar.x, 0.02 + 0.10 * in_)
	_pop.hoog = lerpf(_pop.hoog, naar.y + slag, 0.03 + 0.09 * in_)
	_pop.buig = lerpf(_pop.buig, clampf((_pop.opzij - was.x) * -5.0, -10.0, 10.0), 0.2)

## Het midden van de lucht die in beeld is, in kunstpixels.
func _midden() -> Vector2:
	return Vector2(wereld.zicht().get_center().x, 88.0)

## Een gat vliegt als een pannenkoek: het klapt op en neer tot het dak, en zakt weer.
func _fladdert(u: float) -> void:
	var q := fposmod(u, 4.4) / 4.4
	var op := smoothstep(0.0, 0.42, q) * (1.0 - smoothstep(0.6, 1.0, q))
	_pop.z_index = Dier.VOOR + 2
	_pop.schaduw = op
	_pop.hoog = op * minf(170.0, _pop.thuis.y - 60.0) + sin(u * 13.0) * 3.0 * op
	_pop.opzij = sin(u * 2.9) * 16.0 * op
	_pop.rek = Vector2(1.0 - 0.10 * sin(u * 13.0) * op, 1.0 + 0.42 * sin(u * 13.0) * op)
	_pop.rilling = 2.0 * op
	if _nieuw("slag", int(u / 0.7)) and op > 0.05 and u < 20.0: Geluid.speel("vlag", -5.0 if u < 4.4 else -14.0)

func _loopt_weg(u: float) -> void:
	const OP := 0.38
	var gat := wie == "gat"
	var been := 0.0 if gat or _dier != null else 9.0
	if u < OP:                                               # er komen pootjes onder
		var q := u / OP
		if _eerste("pootjes"):
			if been > 0.0: _zet_voeten()
			if _dier != null: _dier.houding = "loop"
			Geluid.speel("plop" if not gat else "graaf")
			_publiek("kijk", 600)
		_pop.hoog = been * (q + sin(q * PI) * 0.7)
		_pop.rek = Vector2(1.0 - 0.10 * sin(q * PI), 1.0 + 0.16 * sin(q * PI))
		return
	var v := u - OP
	var pas := v * (4.6 if _pop.vlak().size.x < 70.0 else 3.8)
	var loopt := true
	var x := 0.0
	if not _goed.is_empty():
		var weg := _weg_te_gaan()
		var q := minf(1.0, v / maxf(1.4, weg.length() / 40.0))
		x = weg.x * q
		_pop.thuis.y = _van_y + weg.y * q
		_keer_om()
		if q >= 1.0:                                         # tik, tegen het stootblok
			Geluid.speel("klop")
			_strooi("stof", _pop.position, 6, 24.0)
			_af()
			return
	elif _hap != null and SCHUIFT.has("%s/%s" % [plek.get("id", ""), _ding["g"]["id"]]):
		var p := _schuift(v, SCHUIFT["%s/%s" % [plek.get("id", ""), _ding["g"]["id"]]])
		_pop.opzij = p.x - _pop.thuis.x
		_pop.hoog = _pop.thuis.y - p.y
		_pop.rilling = 1.4
		_pop.z_index = Dier.VOOR - 1
		if _nieuw("stap", int(v * 2.0)) and int(v) < 12: Geluid.speel("graaf", -6.0)
		return
	elif klein:                                              # de plank is kort en loopt schuin omhoog: heen en weer
		x = sin(v * 1.1) * 22.0
		if _eerste("plank"): _van_y = _pop.thuis.y
		_pop.thuis.y = _van_y - x * 0.21
	else:
		var b := _baan(v, _pop)
		x = b[0]
		loopt = b[1]
		if wie == "kaas": _komma_erachteraan(v - 0.55)
	_pop.opzij = x
	if loopt:
		_pop.buig = sin(pas * PI) * 5.0
		_pop.hoog = been + absf(sin(pas * PI)) * 2.5
		_pop.rilling = 1.4 if gat else 0.0
		if _nieuw("stap", int(pas)) and _in_beeld() and int(pas) < 60: Geluid.speel("graaf" if gat and int(pas) % 4 == 0 else "" if gat else "stap_steen", -4.0 if int(pas) < 16 else -13.0)
	else:
		_pop.buig = lerpf(_pop.buig, 0.0, 0.2)
		_pop.hoog = lerpf(_pop.hoog, been, 0.2)
		pas = 0.5
	for i in _voeten.size():
		var fase := pas + i * 0.5 * (1.0 if _voeten.size() == 2 else 1.0) + (0.25 if i > 1 else 0.0)
		_voeten[i].set_meta("til", maxf(0.0, sin(fase * TAU * 0.5)) * 4.0 if loopt else 0.0)

## Het beeld uit, even niets, en aan de andere kant weer binnen: [hoe ver opzij, of hij loopt].
func _baan(v: float, wat: Node2D) -> Array:
	var half := _pop.vlak().size.x * 0.5 + 12.0
	var zicht: float = wereld.zicht().size.x
	var links: float = wereld.zicht().position.x
	var uit: float = links + zicht + half - wat.thuis.x
	var terug: float = links - half - wat.thuis.x
	var snel := 62.0 * lerpf(1.0, _kracht, 0.5)
	var a := uit / snel
	var b := -terug / snel
	const WEG := 0.7
	const THUIS := 1.5
	var w := fposmod(v, a + WEG + b + THUIS)
	if w < a: return [w * snel, true]
	if w < a + WEG: return [uit if w < a + WEG * 0.5 else terug, false]
	if w < a + WEG + b: return [terug + (w - a - WEG) * snel, true]
	return [0.0, false]

## Een kaas die wegloopt laat Komma niet gaan. Hij rent erachteraan, het beeld uit, en ze komen samen terug.
func _komma_erachteraan(v: float) -> void:
	var n: Node2D = wereld.dier("maatje") if not klein else null
	if n == null or v < 0.0 or n.loopt(): return
	if _rent == null:
		_rent = Pop.new()
		_rent.pak(vloer, n.position, [n.lijf()], n.z_index)
		_rent.schaduw = 1.0
		n.zet_schaduw(false)
		n.draai(0)
	var b := _baan(v, _rent)
	n.houding = "loop" if b[1] else "schrik"
	_rent.opzij = b[0]
	_rent.hoog = absf(sin(v * 13.0)) * 4.0 if b[1] else 0.0
	_rent.buig = 3.0 if b[1] else 0.0

## Langs een rij punten en weer thuis; daar rust hij even uit.
func _schuift(v: float, punten: Array) -> Vector2:
	const SNEL := 78.0
	var lang := 0.0
	for i in punten.size() - 1: lang += (punten[i] as Vector2).distance_to(punten[i + 1])
	var w := minf(fposmod(v, lang / SNEL + 1.2) * SNEL, lang)
	for i in punten.size() - 1:
		var d := (punten[i] as Vector2).distance_to(punten[i + 1])
		if w <= d: return (punten[i] as Vector2).lerp(punten[i + 1], w / d)
		w -= d
	return punten[-1]

func _in_beeld() -> bool:
	var x := _pop.position.x - wereld.zicht().position.x as float
	return x > -10.0 and x < 280.0

# ------------------------------------------------------------------ wat hij erbij krijgt

func _sprite(naam: String, bij: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	var q := Platen.plaat(VEL, naam) if Platen.heeft(VEL, naam) else null
	if q != null:
		s.texture = q.tex
		s.offset = q.schuif
	s.material = _pop.materiaal()
	bij.add_child(s)
	return s

func _maat_erbij() -> float: return 2.0 if _pop.vlak().size.x > 60.0 else 1.0

func _zet_vleugels() -> void:
	for kant in 2:
		var s := _sprite("vleugel#0", _pop.onder)
		s.scale = Vector2(-1 if kant == 0 else 1, 1) * _maat_erbij()
		_vleugels.append(s)

func _zet_voeten() -> void:
	var breed := _pop.vlak().size.x
	for i in (4 if breed > 70.0 else 2):
		var s := _sprite("pootje#0", _pop.onder)
		s.scale = Vector2.ONE * (1.0 if breed < 100.0 else 2.0)
		_voeten.append(s)

func _zet_muts() -> void:
	if not Platen.heeft("dal_dracht", "slaapmuts/groot/3"): return
	var q := Platen.plaat("dal_dracht", "slaapmuts/groot/3")
	_muts = Sprite2D.new()
	_muts.centered = false
	_muts.texture = q.tex
	_muts.offset = Vector2(-q.maat().x * 0.5, -10.0)              # de rand op zijn voorhoofd, de flappen hangen langs zijn wangen
	_muts.scale = Vector2.ONE * (1.0 if _pop.lang() < 80.0 else 2.0)
	_muts.material = _pop.materiaal()
	_muts.set_meta("t", 0.0)
	_pop.aan.add_child(_muts)

## Alles wat eraan vastzit gaat mee met hoe hij buigt en rekt.
func _zet_erbij() -> void:
	if _pop == null: return
	for i in _vleugels.size():
		var n: int = [0, 1, 2, 1][int(_t * 13.0) % 4]
		var q := Platen.plaat(VEL, "vleugel#%d" % n)
		if q == null: continue
		_vleugels[i].texture = q.tex
		_vleugels[i].offset = q.schuif
		_vleugels[i].position = _pop.punt(0.62 if i == 1 else -0.62, 0.58)
	for i in _voeten.size():
		var x: float = ([-0.34, 0.34] if _voeten.size() == 2 else [-0.50, 0.40, -0.10, 0.02])[i]
		var til: float = _voeten[i].get_meta("til", 0.0)
		_voeten[i].position = (Vector2(x * _pop.vlak().size.x * 0.5 + _pop.vlak().get_center().x, _pop.hoog + _bodem() - til - (_onder_de_wielen() if _voeten.size() == 4 else 0.0) - (0.0 if i < 2 or _voeten.size() == 2 else -3.0))).round()
		var q := Platen.plaat(VEL, "pootje#%d" % (1 if til > 1.0 else 0))
		if q != null: _voeten[i].texture = q.tex
	if _muts != null:
		var t: float = _muts.get_meta("t") + get_process_delta_time()
		_muts.set_meta("t", t)
		var val := maxf(0.0, 1.0 - t / 0.22) * 46.0 if t < 0.22 else -absf(sin((t - 0.22) * 14.0)) * 5.0 * exp(-5.0 * (t - 0.22)) * -1.0
		if t >= 0.22 and _eerste("muts_neer"): Geluid.speel("poef", -8.0)
		var bij: Vector2 = MUTS.get(wie, Vector2.ZERO) if _is_los() or _dier != null else MUTS_ECHT.get("%s/%s" % [plek.get("id", ""), _ding["g"]["id"]], Vector2.ZERO)
		_muts.position = (_pop.punt(0.0, 1.0) + bij - Vector2(0, val)).round()
	if _bel != null: _bel.position = _pop.punt(0.55, 0.5 if wie != "gat" else 0.0)

func _bodem() -> float: return _pop.vlak().end.y - 5.0
## Een kar heeft wielen, en zijn plaat houdt een stuk lager op dan die: met de schaduw en de rails erbij. Zoveel hoger zitten de pootjes.
func _onder_de_wielen() -> float: return 9.0

## Waar de muts zit, vanaf het midden van de bovenrand.
const MUTS := {"soep": Vector2(0, 26), "put": Vector2(0, 8), "kaas": Vector2(-1, 7), "kar": Vector2(0, 14), "hoed": Vector2(0, 8), "muis": Vector2(0, 12)}
const MUTS_ECHT := {"markt/put": Vector2(0, 10), "markt/kaas": Vector2(3, 8), "markt/kar": Vector2(0, 16), "markt_wit/put": Vector2(0, 10), "markt_wit/kaas": Vector2(3, 8), "markt_wit/kar": Vector2(0, 16), "tunnel/kar": Vector2(20, 26), "tunnel/kar_dwars": Vector2(-21, 26)}

func _strooi(soort: String, waar: Vector2, n: int, breed: float) -> void:
	wereld.deeltjes().strooi(soort, waar, n if not klein else maxi(1, n / 3), breed * (0.4 if klein else 1.0))

# ------------------------------------------------------------------ de anderen

## Iedereen kijkt mee; vliegt het, dan omhoog.
func _kijkers(u: float) -> void:
	if klein or u < _kijk: return
	_kijk = u + 0.25
	var p := _pop.position + Vector2(0, -_pop.lang() * 0.5)
	for n: Node2D in wereld.dieren().values():
		if n != _dier and (_rent == null or n != wereld.dier("maatje")) and not n.loopt() and n.houding != "slaapt": n.kijk_naar(p, doet == "vliegt" and _pop.hoog > 60.0)

func _publiek(naam: String, ms: int) -> void:
	for id: String in wereld.dieren():
		var n: Node2D = wereld.dier(id)
		if n != _dier and (id in ["speler", "maatje"] or randf() < 0.6) and _plat == null: n.doe(naam, ms)

# ------------------------------------------------------------------ kleine dingen

## Een bel aan zijn neus: groeit bij het uitademen, en eens in de zoveel keer knapt hij.
class Bel extends Node2D:
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		var n := int(_t / 2.4)
		var q := fposmod(_t, 2.4) / 2.4
		var r := roundf(sin(q * PI) * 8.0) if n % 3 != 2 or q < 0.45 else -1.0
		if r < 1.0:
			if n % 3 == 2 and q >= 0.45 and q < 0.55: for i in 6: draw_rect(Rect2((Vector2.from_angle(TAU * i / 6.0) * 10.0).round() + Vector2(8, -6), Vector2(2, 1)), Color("8dbce4"))
			return
		var m := Vector2(r, -r * 0.8).round()
		for y in range(-int(r), int(r) + 1):
			var b := roundf(sqrt(maxf(0.0, r * r - y * y)))
			draw_rect(Rect2(m.x - b, m.y + y, b * 2.0 + 1.0, 1), Color("8dbce4"))
			if absf(y) < r and b > 1.0: draw_rect(Rect2(m.x - b + 1.0, m.y + y, b * 2.0 - 1.0, 1), Color(0.86, 0.94, 0.99))
		draw_rect(Rect2(m + Vector2(-r * 0.4, -r * 0.6).round(), Vector2(2, 2)), Color.WHITE)

## Een noot die wiegend opstijgt: laag, midden of hoog.
class Noot extends Sprite2D:
	var van := Vector2.ZERO
	var op := 40.0
	var _t := 0.0
	var _f := randf() * TAU
	func _process(delta: float) -> void:
		_t += delta
		var q := _t / 1.5
		position = (van + Vector2(sin(_t * 5.0 + _f) * 4.0, -op * (1.0 - pow(1.0 - minf(1.0, q), 2.6)))).round()
		modulate.a = clampf((1.0 - q) * 3.0, 0.0, 1.0)
		if q >= 1.0: queue_free()
