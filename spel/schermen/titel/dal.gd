# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Klaverdal, gezien van de heuvel waar je aankomt. Alles beweegt een beetje, en wat je aantikt doet iets.
## Beeld: titel/beeld/, gemaakt door gereedschap/kunst/titel/bak.sh.
##   d.begin(true)                      true = het waait; false = de wind is weg: wieken stil, rook recht omhoog, geen vlieger
##   d.leg(breed, hoog, kam)            maat van het scherm (eenheden), en hoe hoog de heuvelrand mag komen
##   d.zet_held("hond@speler")          komt met Komma de heuvel op lopen
##   d.tik(p)                           p in eenheden; geeft het id van wat er geraakt is ("" = lucht of gras)
## Rekent in kunstpixels: (0, 0) is linksboven in dal.png.

const Dier := preload("res://schermen/wereld/dier.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const Vlieger := preload("res://schermen/einde/vlieger.gd")
const MAP := "res://schermen/titel/beeld/"
const BREED := 270.0
const HEUVEL := 460.0                  ## rij waar heuvel.png begint
const VOET := 520.0                    ## rij waar jij staat
const HELD := 200.0
const KOMMA := 142.0
const EINDER := 330.0
const ZAK := 34.0                      ## zoveel mag het dal achter de heuvel zakken als het scherm laag is
const WOLKEN := [[0, 40.0, 214.0, 3.1], [1, 190.0, 182.0, 4.4], [2, 118.0, 246.0, 2.2], [1, 20.0, 120.0, 3.6], [0, 210.0, 90.0, 2.7]]     ## plaatje, x, rij, px per s

var waait := true
var held := ""
var schaal := 1.0

var _dal := Node2D.new()               ## alles achter de heuvel
var _wolken: Array[Dictionary] = []
var _dingen := {}                      ## id -> {"s": Sprite2D, "px", "beelden", "ms", "rij": wat het nu even doet}
var _platen := {}
var _tex: Texture2D
var _o := Vector2.ZERO
var _dieren := {}                      ## "held", "komma"
var _deel := Deeltjes.new()
var _eigen: Node2D                     ## de vlieger van de held
var _blaadjes: Array[Vector4] = []
var _snel := 1.0                       ## van de wieken
var _hoek := 0.0
var _t := 0.0
var _vlaag := 5.0
var _opdracht := 0
var _hoog := 585.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func begin(waait_: bool, lintjes := 3) -> void:
	waait = waait_
	add_child(_dal)
	_plaat(load(MAP + "dal.png"), _dal)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP + "dingen.json"))
	_platen = d["platen"]
	_tex = load(MAP + "dingen.png")
	_o = Vector2(d["oorsprong"][0], d["oorsprong"][1])
	for w: Array in WOLKEN:
		var s := _plaat(null, _dal)
		_zet_beeld(s, "wolk#%d" % w[0])
		_wolken.append({"s": s, "x": w[1], "y": w[2], "v": w[3], "hop": 0.0})
	var rij: Array = d["dingen"]
	rij.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["x"] + a["z"] + a["d"] < b["x"] + b["z"] + b["d"])
	for g: Dictionary in rij:
		var s := _plaat(null, _dal)
		s.position = _o + Vector2(roundf((g["x"] - g["z"]) * 2.0), roundf(g["x"] + g["z"] - g["y"] * 2.0))
		var beelden: Array = g["beeld"]
		if not waait:
			if g["id"] == "wieken": beelden = ["wieken#6"]
			elif g["id"] == "rook": beelden = range(6).map(func(k: int) -> String: return "rook_stil#%d" % k)
			elif str(g["id"]).begins_with("boot"): beelden = ["boot_slap"]
		_zet_beeld(s, beelden[0])
		_dingen[g["id"]] = {"s": s, "px": s.position, "beelden": beelden, "ms": float(g["ms"]), "rij": [], "t": randf() * 4.0, "hop": 0.0}
	var heuvel := _plaat(load(MAP + "heuvel.png"), self)
	heuvel.position = Vector2(0, HEUVEL)
	if waait:
		_eigen = Vlieger.new()
		_eigen.zet_lintjes(clampi(lintjes, 2, 7))
		_eigen.visible = false
		add_child(_eigen)
	else:
		var q := Platen.plaat("gemeen", "vlieger")          # zonder wind ligt hij in het gras te wachten
		if q != null:
			var l := _plaat(q.tex, self)
			l.offset = q.schuif
			l.position = Vector2(HELD + 38.0, VOET + 6.0)
	_deel.z_index = Dier.VOOR - 1
	add_child(_deel)
	for i in (9 if waait else 0): _blaadjes.append(Vector4(randf() * 300.0, randf() * 330.0 + 180.0, randf() * TAU, i % 3))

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
func leg(breed: float, hoog: float, kam: float) -> void:
	schaal = breed / BREED
	scale = Vector2.ONE * schaal
	_hoog = hoog / schaal
	var y := roundf(kam / schaal) - (HEUVEL + 34.0)
	y = clampf(y, _hoog - (HEUVEL + 300.0), 0.0)
	position = Vector2(0, y * schaal)
	# laag scherm: het dal zakt wat weg achter de heuvel, dan blijft er lucht over voor de naam
	_dal.position.y = clampf(roundf(150.0 - (EINDER + y)), 0.0, ZAK)

## De rij van de einder, in eenheden van boven.
func einder() -> float:
	return position.y + (_dal.position.y + EINDER) * schaal

func zet_held(plaat: String) -> void:
	held = plaat
	_opdracht += 1
	for id: String in _dieren: _dieren[id].queue_free()
	_dieren.clear()
	if plaat == "": return
	for q: Array in [["held", plaat, HELD, 0], ["komma", "muis@komma", KOMMA, 0]]:
		var doel := _voxel(Vector2(q[2], VOET + (4.0 if q[0] == "komma" else 0.0)))
		var n: Node2D = Dier.maak({"oorsprong": [0, 0]}, q[0], q[1], doel, q[3])
		add_child(n)
		_dieren[q[0]] = n
		if not Hoofd.rust:
			n.zet_neer(_voxel(Vector2(320.0 if q[0] == "held" else 308.0, VOET + (4.0 if q[0] == "komma" else 0.0))))
			_kom(n, doel, q[0], _opdracht)
		else: _er(q[0])

func _voxel(p: Vector2) -> Vector2:
	return Platen.naar_voxel(p)

func _kom(n: Node2D, doel: Vector2, id: String, nr: int) -> void:
	var er: bool = await n.ga(PackedVector2Array([doel]))
	if not er or nr != _opdracht: return
	n.draai(0 if id == "komma" else 3)
	_er(id)
	n.doe("wuif", 1200)

func _er(id: String) -> void:
	if id != "held" or _eigen == null or _eigen.visible: return
	_eigen.hand = Vector2(HELD + 10.0, VOET - 24.0)
	_eigen.kant = 1.0
	_eigen.doel = Vector2(230.0, EINDER + _dal.position.y - 26.0) if _dal.position.y > 8.0 else Vector2(212.0, EINDER - 58.0)       # op een laag scherm rechts onder de naam
	_eigen.neer(_eigen.doel if Hoofd.rust else _eigen.hand)
	_eigen.visible = true
	Geluid.speel("vlieger", -12.0)

# ------------------------------------------------------------------ bewegen

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	for w in _wolken:
		if waait: w["x"] += w["v"] * delta
		if w["x"] > BREED + 40.0: w["x"] = -44.0
		w["hop"] = move_toward(w["hop"], 0.0, delta * 1.6)
		w["s"].position = Vector2(roundf(w["x"]), w["y"] - roundf(sin(w["hop"] * PI) * 7.0))
	for id: String in _dingen:
		var d: Dictionary = _dingen[id]
		d["t"] += delta
		var y := 0.0
		if not d["rij"].is_empty():
			d["hop"] += delta * 1000.0
			var r: Array = d["rij"][0]
			_zet_beeld(d["s"], r[0])
			y = -roundf(sin(minf(1.0, d["hop"] / r[1]) * PI) * r[2])
			if d["hop"] >= r[1]:
				d["hop"] = 0.0
				d["rij"].pop_front()
		elif id == "wieken":
			_hoek += delta * 1000.0 / d["ms"] * _snel
			_zet_beeld(d["s"], d["beelden"][int(_hoek) % d["beelden"].size()])
		else: _zet_beeld(d["s"], d["beelden"][int(d["t"] * 1000.0 / d["ms"]) % d["beelden"].size()])
		if id.begins_with("boot") or id.begins_with("eend"): y += roundf(sin(d["t"] * 1.7) * 0.9)
		if id.begins_with("eend"): d["s"].position.x = d["px"].x + roundf(sin(d["t"] * 0.35) * 5.0)
		d["s"].position.y = d["px"].y + y
		if id.begins_with("schaap") and d["rij"].is_empty() and fmod(d["t"], 6.0) < delta: _doe(id, [[id + "#1", 900.0, 0.0]])
	_snel = lerpf(_snel, 1.0, delta * 0.5) if waait else maxf(0.0, _snel - delta)
	_vlaag -= delta
	if waait and _vlaag < 0.0: vlaag()
	for i in _blaadjes.size():
		var b := _blaadjes[i]
		b.z += delta * 2.6
		b.x += (13.0 + 16.0 * maxf(0.0, _snel - 1.0) + b.w * 5.0) * delta
		b.y += sin(b.z) * 9.0 * delta + 2.5 * delta
		if b.x > BREED + 6.0: b = Vector4(-6.0, randf() * 260.0 + 190.0, b.z, b.w)
		_blaadjes[i] = b
	queue_redraw()
	if _eigen != null and _eigen.visible and _dieren.has("held"): _eigen.hand = _dieren["held"].position + Vector2(10, -24)

func _draw() -> void:
	# bloesem op de wind; achter de heuvel langs hoeft niet, het zijn maar een paar pixels
	for b in _blaadjes:
		var k: Color = [Color("fddce4"), Color("fffaf0"), Color("f8c2d1")][int(b.w)]
		draw_rect(Rect2(roundf(b.x), roundf(b.y), 2.0 if sin(b.z * 1.7) > 0.0 else 1.0, 1.0), k)

## Een windvlaag: de wieken gaan harder en alles zwiept even.
signal vlaagt()
func vlaag() -> void:
	_vlaag = randf_range(7.0, 12.0)
	if not waait: return
	_snel = 2.6
	vlaagt.emit()

func _doe(id: String, rij: Array) -> void:
	_dingen[id]["rij"] = rij
	_dingen[id]["hop"] = 0.0

# ------------------------------------------------------------------ tikken

## id -> vlak in eenheden van het scherm; wat achteraan staat gaat voor.
func vlakken() -> Dictionary:
	var uit := {}
	for i in _wolken.size():
		var w: Sprite2D = _wolken[i]["s"]
		uit["wolk%d" % (i + 1)] = _naar(Rect2(w.position + w.offset, w.region_rect.size), _dal, 0.0)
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
			Geluid.speel({"hond": "woef", "poes": "miauw", "konijn": "snuif", "vos": "kef"}.get(held.get_slice("@", 0), "hee"))
			_deel.strooi("hart", _dieren["held"].position + Vector2(0, -40), 3, 8.0)
		"komma":
			_dieren["komma"].doe("praat", 1500)
			Geluid.speel("piepmuis")
		"vlieger":
			_eigen.lus()
			Geluid.speel("zwiep")
		"molen":
			_snel = 5.0 if waait else 1.4
			Geluid.speel("wieken")
		"schaap1", "schaap2", "schaap3":
			_doe(raak, [[raak + "#1", 160.0, 0.0], [raak + "#2", 300.0, 9.0], [raak + "#2", 300.0, 9.0], [raak + "#1", 700.0, 0.0]])
			Geluid.speel("bee")
		"toren":
			_doe("toren", [["mini_toren#1", 260.0, 0.0], ["mini_toren#0", 200.0, 0.0], ["mini_toren#1", 260.0, 0.0], ["mini_toren#0", 200.0, 0.0], ["mini_toren#1", 1300.0, 0.0]])
			Geluid.speel("scheepshoorn", -6.0)
		"boot1", "boot2":
			_doe(raak, [[_dingen[raak]["beelden"][0], 260.0, 6.0], [_dingen[raak]["beelden"][0], 200.0, 3.0]])
			_deel.strooi("druppel", _dingen[raak]["px"] + _dal.position, 5, 6.0)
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
