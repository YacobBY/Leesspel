# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De helling waar de slee vanaf gaat, in kunstpixels: lucht, het dal ver beneden, de baan, wat erlangs staat, en de slee zelf (wagen.gd).
##
## De baan is een lijn van hoogtes, elke 2 pixels een; `s` is hoe ver de slee is. Alles wordt kolom voor kolom op die lijn gelegd, zodat een bobbel ook echt
## een bobbel is. De slee is een echte slee: hij heeft vaart, komt los van de grond, valt, en wie erop zit veert na.
##   berg.stuk(lengte, helling)      legt baan bij            berg.bobbel() / berg.vork()      geeft de plaats waar de slee stopt
##   await berg.naar(plaats)         glijdt erheen en staat   berg.hop(hard)                    springt
##   berg.zet({...}), berg.strook("ijs", s), berg.straks(s, func)      wat erlangs staat, wat erop ligt, wat er dan gebeurt (streken.gd)

signal er()                             ## de slee staat waar hij moest stoppen
signal geland(klap: float)
signal riep(bord: String)               ## er sprong iets op de slee dat iets te zeggen heeft

const Wagen := preload("res://schermen/slee/wagen.gd")
const VEL := "slee"
const STAP := 2
const VAN := -440                       ## links van het begin ligt ook baan
const RIJ := 54.0                       ## het midden van de baan in slee_helling.png
const HOOG := 340.0
const G := 640.0
const LANG_S := 620.0                   ## zo lang loopt de weg die je niet koos nog mee

var zicht := Vector2(270, 480)          ## zoveel kunstpixels zie je
var wagen := Wagen.new()
var s := 0.0
var v := 0.0
var tempo := 1.0                        ## 0 = alles wacht (er praat iemand)
var stand := "sta"                      ## sta glij hang
var stop := INF
var licht := "grijs"                    ## grijs avond winter
var rijp_van := INF                     ## vanaf hier geen sneeuw meer
var vrij_y := 480.0                     ## tot deze rij is het beeld van ons; daaronder ligt het vel
var kijk_x := 100.0                     ## hier in beeld staat de slee het liefst
var kantel := 0.0                       ## de slee op het randje
var donker := 0.0                       ## in het bos
var borden: Array[Dictionary] = []
var wijst := -1                         ## het bord dat het maatje aanwijst
var toont_slee := true
var duw_dot := 0.0                      ## zoveel pixels leunt wie duwt naar voren
var lichtjes := false                   ## slingers met lampjes langs de baan: het feest op de lange slee
var bal := -1.0                         ## 0 en hoger: de slee is een bal, zover gerold

var _h := PackedFloat32Array()
var _m := 0.5                           ## helling aan het eind van wat er ligt
var _y := 0.0                           ## waar de slee echt is
var _vy := 0.0
var _los := false
var _cam := Vector2.ZERO                ## [plaats in beeld van de slee, hoogte]
var _camy := 0.0
var _schud := 0.0
var _t := 0.0
var _vork := {}                         ## {s0, kies: -1 0 1, tot}
var dingen: Array[Dictionary] = []
var _stroken: Array[Dictionary] = []
var _straks: Array[Dictionary] = []
var _stof: Array[Dictionary] = []
var _vlok: Array[Vector3] = []
var _lucht: Texture2D
var _dal: Texture2D
var _helling: Texture2D
var _voet: Texture2D
const VOET: Array[Color] = [Color("ced2d6"), Color("977fb8"), Color("d9e4ec"), Color("c7cdd0"), Color("947db7"), Color("d0dee5"), Color("bfc7c9"), Color("917bb5"), Color("c8d8dd")]      ## de kleur onder elke rij dennen van slee_voet.png: grijs, avond, winter
var kijkers: Array = []                 ## [[figuur, plaat], ...] die langs de lange slee staan te zwaaien, om de beurt
var _kijker := 0
var _golf := PackedFloat32Array()       ## hoe hoog de slee de laatste tijd was, per 1/60 s: de lange slee hopt als een golf
var _spoor_t := 0.0
var _dn := 0.0
var _kant := 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_golf.resize(90)
	for i in 34: _vlok.append(Vector3(randf(), randf(), randf()))

func _ready() -> void:
	_lucht = load("res://beeld/slee_lucht.png")
	_dal = load("res://beeld/slee_dal.png")
	_helling = load("res://beeld/slee_helling.png")
	_voet = load("res://beeld/slee_voet.png")

# ------------------------------------------------------------------ de baan

## Een nieuwe baan, van boven af.
func begin() -> void:
	_h = PackedFloat32Array([0.0])
	_m = 0.42
	s = 0.0
	v = 0.0
	stop = INF
	stand = "sta"
	kantel = 0.0
	donker = 0.0
	_dn = 0.0
	bal = -1.0
	toont_slee = true
	rijp_van = INF
	_vork = {}
	dingen.clear()
	_stroken.clear()
	_straks.clear()
	_stof.clear()
	borden.clear()
	wijst = -1
	stuk(-VAN - 60, 0.46)
	stuk(100, 0.10, 0.1)                 # boven is het vlak: daar staat de slee klaar
	var nul := hoogte(0.0)
	for i in _h.size(): _h[i] -= nul
	_y = hoogte(0.0)
	_vy = 0.0
	_camy = _y
	_los = false
	_golf.fill(0.0)

func einde() -> float: return VAN + (_h.size() - 1) * STAP

## Legt `lengte` baan bij die naar `helling` toe buigt (0 = vlak, 1 = een pixel omlaag per pixel). `scherp` = hoe snel.
func stuk(lengte: float, helling: float, scherp := 0.06) -> void:
	for i in int(lengte / STAP):
		_m = lerpf(_m, helling, scherp)
		_h.append(_h[-1] + _m * STAP)

## Een lekker stuk helling, met golven.
func glij(lengte: float, helling := 0.62) -> void:
	var van := einde()
	while einde() < van + lengte:
		var n := minf(70.0, van + lengte - einde())
		stuk(maxf(n, 4.0), helling + 0.15 * sin(einde() * 0.031 + 1.0), 0.05)

func bobbel() -> float:
	stuk(44, 0.0, 0.12)
	stuk(36, -0.46, 0.20)
	var top := einde()
	stuk(10, 0.05, 0.30)
	stuk(54, 1.30, 0.22)
	stuk(60, 0.55, 0.10)
	var hoogst := top - 40.0                       # het randje is het hoogste punt
	var x := top - 40.0
	while x < top + 30.0:
		if hoogte(x) < hoogte(hoogst): hoogst = x
		x += STAP
	return hoogst + 5.0

## Een plat stuk waar de weg zich splitst. Geeft waar de slee stopt; de twee wegen gaan 44 pixels verder uit elkaar.
func vork(teksten: Array) -> float:
	stuk(70, 0.16, 0.10)
	var hier := einde()
	stuk(330, 0.34, 0.03)
	_vork = {"s0": hier + 44.0, "kies": -1}
	borden = [{"s": hier + 66.0, "r": -30.0, "kant": 0, "tekst": str(teksten[0]), "aan": 0, "wip": 0.0, "op": false},
		{"s": hier + 142.0, "r": 34.0, "kant": 1, "tekst": str(teksten[1]), "aan": 0, "wip": 0.0, "op": false}]
	return hier

## Zoveel liggen de twee wegen uit elkaar, u pixels na de splitsing.
static func _wijd(u: float) -> float:
	return 0.0 if u <= 0.0 else 0.004 * u * u if u < 90.0 else 32.4 + 0.72 * (u - 90.0)

## De weg die achterlangs gaat verdwijnt achter een heuvel: eerst omhoog, dan zakt de rug achter de baan weg.
static func _heuvel(u: float) -> float:
	return _wijd(u) * (1.0 - smoothstep(190.0, 470.0, u))

## Die kant op: de gekozen weg wordt de baan, en de andere loopt nog een stukje mee.
func kies(i: int) -> void:
	var teken_ := -0.5 if i == 0 else 0.5
	for j in _h.size():
		var x := VAN + j * STAP
		_h[j] += teken_ * _wijd(x - _vork["s0"])
	_m += teken_ * 0.72
	_vork["kies"] = i
	for j in borden.size(): borden[j]["op"] = j == i
	wijst = -1

func hoogte(x: float) -> float:
	if _h.is_empty(): return 0.0
	var q := (x - VAN) / STAP
	var i := clampi(int(q), 0, _h.size() - 2)
	return lerpf(_h[i], _h[i + 1], q - i) if _h.size() > 1 else 0.0

func helling(x: float) -> float:
	return (hoogte(x + 15.0) - hoogte(x - 15.0)) / 30.0

## Waar de slee op rust: over een kuil heen, en op een top.
func _grond(x: float) -> float:
	if wagen.lang: return hoogte(x)
	return minf(hoogte(x), (hoogte(x - 17.0) + hoogte(x + 17.0)) * 0.5 + 2.0)

# ------------------------------------------------------------------ rijden

## Glijdt naar `doel` en staat daar stil.
func naar(doel: float) -> void:
	stop = doel
	stand = "glij"
	if Hoofd.rust:
		s = doel
		_klaar_met(s)
		_sta()
		await get_tree().process_frame
		return
	await er

func _sta() -> void:
	v = 0.0
	stop = INF
	stand = "sta"
	_y = _grond(s)
	_vy = 0.0
	_los = false
	er.emit()

## Alles wat tot hier had moeten gebeuren gebeurt nu.
func _klaar_met(tot: float) -> void:
	for q in _straks.filter(func(d: Dictionary) -> bool: return d["s"] <= tot): (q["doe"] as Callable).call()
	_straks = _straks.filter(func(d: Dictionary) -> bool: return d["s"] > tot)

func duw(vaart: float) -> void: v = maxf(v, vaart)

func hop(hard := 0.5) -> void:
	if _los: return
	_vy = minf(_vy, 0.0) - lerpf(150.0, 265.0, hard)
	_los = true
	kantel = 0.0

func in_de_lucht() -> bool: return _los

func straks(waar: float, doe: Callable) -> void: _straks.append({"s": waar, "doe": doe})

func schud(kracht: float) -> void: _schud = maxf(_schud, kracht)

func _rijd(dt: float) -> void:
	if stand == "glij":
		var wil := clampf(135.0 + 170.0 * helling(s), 74.0, 330.0)
		if stop < INF: wil = minf(wil, sqrt(2.0 * 330.0 * maxf(0.0, stop - s)) + 14.0)
		v = move_toward(v, wil, (300.0 if wil > v else 520.0) * dt)
		s += v * dt
		if s >= stop:
			s = stop
			_klaar_met(s)
			_sta()
			return
		_klaar_met(s)
	# vallen en opveren
	var g := _grond(s)
	_vy += G * dt
	var y := _y + _vy * dt
	if y >= g - 0.4:
		var klap := _vy - (g - _y) / maxf(dt, 0.001)
		if _los and klap > 30.0: _land(clampf(klap / 300.0, 0.0, 1.0))
		_vy = (g - _y) / maxf(dt, 0.001) if stand == "glij" else 0.0
		_vy = clampf(_vy, -90.0, 260.0)
		_y = g
		_los = false
	else:
		_y = y
		if g - _y > 2.0: _los = true

func _land(klap: float) -> void:
	schud(1.0 + 2.0 * klap)
	stuif(s - 20.0, 7 + int(8 * klap), 40.0 + 50.0 * klap)
	geland.emit(klap)

# ------------------------------------------------------------------ wat erlangs staat

## {s, r, beeld, ...}: r = rij onder het midden van de baan (min = erachter). Verder: "rij" [namen] en "ms" (beweegt), "dwars" (staat over de baan heen), "weg" (0 of 1:
## hoort bij die kant van de splitsing), "id", "dx", "dy", "op" (Callable: tik erop).
func zet(d: Dictionary) -> Dictionary:
	d.merge({"r": 0.0, "dx": 0.0, "dy": 0.0, "wip": 0.0, "ms": 200.0, "zicht": 1.0})
	dingen.append(d)
	return d

## Wie er nu aan de beurt is om te zwaaien; "" = er is niemand meer.
func volgende_kijker() -> String:
	_kijker += 1
	return kijkers[_kijker - 1][0] if _kijker <= kijkers.size() else ""

func maak_kijker(wie: String) -> Wagen.Rijder:
	for k: Array in kijkers: if k[0] == wie:
		var w := Wagen.Rijder.new(wie, k[1])
		w.kijkt = 0 if _kijker % 2 else 3
		w.gewoon = "juich" if _kijker % 2 == 0 and w.heeft("juichA") else "wuif"
		w.houding = w.gewoon
		w.t = _kijker * 0.37
		return w
	return null

func strook(naam: String, van: float, r := 0.0) -> void: _stroken.append({"beeld": "strook/" + naam, "s": van, "r": r})

func ding(id: String) -> Dictionary:
	for d in dingen: if d.get("id", "") == id: return d
	return {}

## Een tik op iets langs de baan: uit een boom valt sneeuw, een pop zwaait, een struik ritselt. Niets in beeld is dood.
func tik(p: Vector2) -> bool:
	for i in range(dingen.size() - 1, -1, -1):
		var d: Dictionary = dingen[i]
		if d.has("rijder") or d.get("ogen", false): continue
		var pl := Wagen.plaat(d["beeld"] if d.has("beeld") else d["rij"][0])
		if pl == null: continue
		var voet := plek(d["s"], d["r"]) + Vector2(d["dx"], d["dy"])
		if not Rect2(voet + pl.schuif, pl.maat()).grow(4.0).has_point(p): continue
		d["wip"] = 0.6
		if d.get("boom", false):
			stuif(d["s"], 14, 46.0, ["vlok/0", "stuif/0", "vlok/1"] if d["s"] < rijp_van + 100.0 else ["vlok/1", "vlok/2", "glans/1"], d["r"] - pl.maat().y * 0.6)
			Geluid.speel("zwiep" if d["s"] < rijp_van + 100.0 else "tinkel", -6.0)
		else: Geluid.speel({"poort": "klop", "muurtje": "klop", "borden": "rinkel", "hek": "klop", "laken": "zwiep", "hut": "klop"}.get(str(d.get("beeld", "")).get_slice("/", 0), "sneeuwbal"), -6.0)
		return true
	return false

## Sneeuw die opspat; `beelden` kan ook iets anders zijn.
func stuif(waar: float, n: int, kracht: float, beelden: Array = [], r := 4.0) -> void:
	if Hoofd.rust: return
	if beelden.is_empty(): beelden = ["stuif/0", "vlok/1", "vlok/0", "stuif/0"] if s < rijp_van else ["vlok/1", "vlok/0", "vlok/2"]
	for i in n:
		var h := randf_range(-PI * 0.95, -PI * 0.12)
		_stof.append({"p": Vector2(waar + randf_range(-14, 14), hoogte(waar) + r + randf_range(-6, 6)), "v": Vector2.from_angle(h) * kracht * randf_range(0.5, 1.3) + Vector2(v * 0.45, 0),
			"b": beelden[i % beelden.size()], "t": 0.0, "duur": randf_range(0.35, 0.8), "g": 260.0})
	if _stof.size() > 120: _stof = _stof.slice(_stof.size() - 120)

## Een los plaatje dat opstijgt of wegvliegt (zz, geur, een blaadje): plaats in de wereld.
func deeltje(naam: String, p: Vector2, vaart: Vector2, duur: float, zwaar := 0.0, wieg := 0.0) -> void:
	if not Hoofd.rust: _stof.append({"p": p, "v": vaart, "b": naam, "t": 0.0, "duur": duur, "g": zwaar, "w": wieg})

const LAMP: Array[Color] = [Color("ffd97a"), Color("ff9f8a"), Color("a8e6c0"), Color("ffc3dc"), Color("9ed0ff")]

## Krul zijn rollen: eruit gewaaid, tollend achter de slee aan. `p` = zijn kop, in de wereld.
func rollen(p: Vector2) -> void:
	if Hoofd.rust: return
	for i in 6:
		_stof.append({"p": p + Vector2(-8 + i * 4, -6 - (i % 3) * 5), "v": Vector2(v * (0.80 - 0.10 * i) + randf_range(-14, 14), -150.0 - 24.0 * (i % 3) - 12.0 * i),
			"b": "rol/%d" % (i % 4), "tolt": 9.0 + i, "eerst": i, "t": 0.0, "duur": 1.9 + 0.12 * i, "g": 210.0})

## Snippers in de kleuren van de lampjes.
func confetti(waar: float, n: int) -> void:
	if Hoofd.rust: return
	for i in n:
		_stof.append({"p": Vector2(waar + randf_range(-90, 70), hoogte(waar) - randf_range(20, 60)), "v": Vector2(v * 0.8 + randf_range(-60, 90), randf_range(-150, -50)),
			"b": "", "kleur": LAMP[i % LAMP.size()], "t": 0.0, "duur": randf_range(0.9, 1.7), "g": 150.0, "w": 5.0})

## Een draad met lampjes van paal naar paal; `r` = de rij waar de palen staan. Achter de baan ligt hij hoog, ervoor vult hij de lege helling.
const PAAL := 132.0
func _teken_slinger(r: float, hoog: float, schuin: float, groot: int) -> void:
	var i := floori((s - _cam.x) / PAAL) - 1
	while i * PAAL - s + _cam.x < zicht.x + 8.0:
		var a := plek(i * PAAL + schuin, r)
		var b := plek((i + 1) * PAAL + schuin, r)
		draw_rect(Rect2(a.round() - Vector2(1, hoog), Vector2(3, hoog + 3.0)), _tint(Color("7a5b52")))
		draw_rect(Rect2(a.round() - Vector2(2, hoog + 2.0), Vector2(5, 3)), _tint(Color("fffdf8")))
		var n := 10
		var was := a - Vector2(0, hoog)
		for j in range(1, n + 1):
			var q := j / float(n)
			var p := a.lerp(b, q) - Vector2(0, hoog - 60.0 * q * (1.0 - q))
			draw_line(was.round(), p.round(), _tint(Color("5d4660")), 1.0)
			was = p
			if j == n or j % 2 == 0: continue
			var k: Color = LAMP[(i * 6 + j / 2) % LAMP.size() if i >= 0 else 0]
			var aan := 0.72 + 0.28 * sin(_t * 3.4 + j * 1.9 + i)
			var m := p.round() + Vector2(0, 2)
			for g: int in 4: draw_rect(Rect2(m - Vector2(1 + g * 2, 7 - g * 2), Vector2(groot + 2 + g * 4, groot * 2 + 14 - g * 4)), Color(k, 0.11 * aan))      # een ronde gloed
			draw_rect(Rect2(m, Vector2(groot, groot * 2)), Color(k.lerp(Color.WHITE, 0.55 * aan), 1.0))
		i += 1

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	var dt := delta * tempo
	if not Hoofd.rust and not _h.is_empty():
		if dt > 0.0: for _i in 2: _rijd(dt * 0.5)
		_golf.remove_at(_golf.size() - 1)
		_golf.insert(0, _grond(s) - _y)
		wagen.leef(delta, func(x: float) -> float: return hoogte(s + x) - _hoog(x))
		_leef(delta, dt)
	_camera(delta)
	queue_redraw()

func _hoog(x: float) -> float:
	return _golf[clampi(int(-x * 0.115), 0, _golf.size() - 1)] if wagen.lang else maxf(0.0, _grond(s) - _y)

func _camera(delta: float) -> void:
	var doel := Vector2(kijk_x, clampf(minf(vrij_y, zicht.y) * 0.56, 120.0, 215.0))
	var q := 1.0 if Hoofd.rust else 1.0 - exp(-delta * 3.2)
	_cam = doel if _cam == Vector2.ZERO else _cam.lerp(doel, q)
	_camy = lerpf(_camy, _y, 1.0 if Hoofd.rust else 1.0 - exp(-delta * 10.0))
	_schud = move_toward(_schud, 0.0, delta * 9.0)
	# de slee ligt zoals de helling loopt; in de lucht wijst hij waar hij heen vliegt
	var kant := clampf(helling(s) - 0.5, -0.72, 0.6) if not _los else clampf(_vy / maxf(v, 90.0) * 0.5 - 0.30, -0.55, 0.30)
	_kant = lerpf(_kant, kant, 1.0 if Hoofd.rust else 1.0 - exp(-delta * (18.0 if not _los else 7.0)))
	_dn = lerpf(_dn, donker, 1.0 if Hoofd.rust else 1.0 - exp(-delta * 4.0))

func _leef(delta: float, dt: float) -> void:
	for d in dingen: if d["wip"] > 0.0: d["wip"] = maxf(0.0, d["wip"] - delta)
	for b in borden: if b["wip"] > 0.0: b["wip"] = maxf(0.0, b["wip"] - delta)
	dingen = dingen.filter(func(d: Dictionary) -> bool: return d["s"] > s - 330.0)
	for q in _stof:
		q["t"] += delta
		q["v"].y += q["g"] * delta
		q["p"] += q["v"] * delta
	_stof = _stof.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	if stand == "glij" and not _los and v > 90.0 and bal < 0.0:
		_spoor_t += dt * v
		if _spoor_t > 34.0:
			_spoor_t = 0.0
			stuif(s - 26.0, 2, 30.0, [], 8.0)
	if bal >= 0.0: bal += dt * v / 29.0

## Van plaats en rij naar het beeld.
func plek(x: float, r := 0.0) -> Vector2:
	return Vector2(_cam.x + x - s, _cam.y + hoogte(x) - _camy + r)

func _tint(k := Color.WHITE) -> Color:
	var c := k * (Color(0.60, 0.64, 0.94) if licht == "avond" else Color.WHITE)
	return Color(c.r * (1.0 - 0.36 * _dn), c.g * (1.0 - 0.42 * _dn), c.b * (1.0 - 0.20 * _dn), k.a)

## De slee en de borden: 's avonds half zo donker als de rest, anders zoek je ze.
func _tint2() -> Color:
	return _tint() if licht != "avond" else Color(0.84, 0.83, 0.98)

func _draw() -> void:
	if _h.is_empty(): return
	var nr: int = {"grijs": 0, "avond": 1, "winter": 2}[licht]
	var sch := Vector2(0, roundf(sin(_t * 60.0) * _schud))
	draw_set_transform(sch)
	draw_texture_rect_region(_lucht, Rect2(0, -4, zicht.x, 334), Rect2(405 * nr + (405 - zicht.x) * 0.5, 0, zicht.x, 330))
	if licht == "avond": _teken_poollicht()
	_teken_dal(nr)
	var kiest: int = _vork.get("kies", -1)
	if not _vork.is_empty():
		if kiest == 1: _teken_baan(func(x: float) -> float: return -_heuvel(x - _vork["s0"]), _vork["s0"], 0)
		elif kiest == -1: _teken_baan(func(x: float) -> float: return -0.5 * _wijd(x - _vork["s0"]), -INF, 0)
	if _vork.is_empty() or kiest >= 0:
		_teken_baan(Callable(), -INF, -1)
	for q in _stroken: _teken_strook(q)
	if lichtjes: _teken_slinger(-50.0, 46.0, 0.0, 3)
	_teken_dingen(true)
	if toont_slee: _teken_slee()
	var los := lichtjes and not _vork.is_empty() and kiest != 1      # de voorste weg komt er nog overheen: wat onderaan staat te zwaaien tekenen we daarna
	_teken_dingen(false, -INF, 100.0 if los else INF)
	if not _vork.is_empty():
		if kiest == 0: _teken_baan(func(x: float) -> float: return _wijd(x - _vork["s0"]), _vork["s0"], 1, func(_x: float) -> float: return 0.0)
		elif kiest == -1: _teken_baan(func(x: float) -> float: return 0.5 * _wijd(x - _vork["s0"]), _vork["s0"], 1, func(x: float) -> float: return -0.5 * _wijd(x - _vork["s0"]))
	if los: _teken_dingen(false, 100.0)
	for b in borden: _teken_bord(b)
	for q in _stof:
		var p: Vector2 = q["p"] - Vector2(s, _camy) + _cam + Vector2(sin(q["t"] * 5.0 + q["p"].x) * q.get("w", 0.0), 0)
		if q.has("kleur"):
			draw_rect(Rect2(p.round(), Vector2(3 + int(q["t"] * 9.0) % 2, 4 - int(q["t"] * 9.0) % 2)), Color(q["kleur"], clampf((q["duur"] - q["t"]) * 3.0, 0.0, 1.0)))
			continue
		var pl := Wagen.plaat(q["b"])
		if q.has("tolt"): pl = Wagen.plaat("rol/%d" % ((int(q["t"] * q["tolt"]) + q["eerst"]) % 4))
		if pl != null: draw_texture(pl.tex, p.round() + pl.schuif, Color(1, 1, 1, clampf((q["duur"] - q["t"]) * 5.0, 0.0, 1.0)))
	_teken_voor()
	_teken_sneeuw()
	draw_set_transform(Vector2.ZERO)

func _teken_poollicht() -> void:
	for i in 3:
		var kl := Color("c2e8d6") if i != 1 else Color("dacbf0")
		for x in range(0, int(zicht.x), 3):
			var voet: float = [70.0, 52.0, 92.0][i] + 13.0 * sin(x * [0.034, 0.026, 0.045][i] + i * 2.1 + _t * 0.25) + 4.0 * sin(x * 0.11 + i - _t * 0.6)
			var hoog: float = [44.0, 32.0, 26.0][i] * (0.62 + 0.38 * sin(x * 0.17 + i * 1.7 + _t * 0.5 + sin(x * 0.05) * 3.0))
			for j in 4: draw_rect(Rect2(x, roundf(voet - hoog * (j + 1) / 4.0), 3, ceilf(hoog / 4.0)), Color(kl, 0.32 - j * 0.075))

## Het dal schuift heel langzaam, en komt omhoog naarmate je lager bent.
func _teken_dal(nr: int) -> void:
	var x := clampf(60.0 + s * 0.045, 0.0, 640.0 - zicht.x)
	var y := roundf(_cam.y - 62.0 - minf(34.0, s * 0.011))
	draw_texture_rect_region(_dal, Rect2(0, y, zicht.x, 170), Rect2(roundf(x), 170 * nr, zicht.x, 170))
	# daaronder de voet van de berg: drie rijen dennen in de mist, hoe dichterbij hoe sneller ze voorbij schuiven
	for r in 3:
		var top := y + 134.0 + 40.0 * r
		var van := fposmod(s * [0.075, 0.12, 0.18][r] + r * 71.0, 256.0)
		for i in ceili(zicht.x / 256.0) + 1: draw_texture_rect_region(_voet, Rect2(roundf(i * 256.0 - van), top, 256, 64), Rect2(256 * nr, 64 * r, 256, 64))
		draw_rect(Rect2(0, top + 64.0, zicht.x, zicht.y), VOET[r * 3 + nr])

## Een baan. `af.call(x)` = zoveel lager (of hoger) dan de lijn; `van` = daarvoor is hij er niet. `naast.call(x)`: de baan waar deze voor ligt; daar komt hij
## nooit overheen, zodat de twee wegen zonder naad uit elkaar gaan.
func _teken_baan(af: Callable, van: float, weg: int, naast := Callable()) -> void:
	var links := floorf((s - _cam.x) / STAP) * STAP
	var dx := roundf(_cam.x + links - s)
	var basis := _cam.y - _camy
	var x := links
	var vorig := hoogte(x - STAP)
	if af.is_valid(): vorig += af.call(x - STAP)
	while dx < zicht.x:
		var h := hoogte(x)
		if af.is_valid(): h += af.call(x)
		if x >= van and not (weg >= 0 and x > _vork["s0"] + LANG_S):
			var m := (h - vorig) / STAP
			var y := roundf(basis + h - RIJ)
			var kol := posmod(int(x), 256)
			if x >= rijp_van: kol += 512 if x >= rijp_van + 256.0 else 256
			if kol >= 256 and x < rijp_van + 256.0: kol = 256 + int(x - rijp_van)
			# wat van het licht af ligt (omhoog, voor een bobbel) is blauwer; naar voren toe gaat dat over
			var schaduw := clampi(roundi((0.36 - m) * 9.0), 0, 8) / 8.0
			var rij := 0.0
			var dicht := maxf(0.0, roundf(basis + hoogte(x) + naast.call(x)) + 27.0 - y) if naast.is_valid() else 0.0
			for deel: Array in [[78.0, 1.0], [20.0, 0.66], [22.0, 0.33], [220.0, 0.0]] if schaduw > 0.0 else [[HOOG, 0.0]]:
				if y + rij > zicht.y: break
				var af_ := minf(maxf(0.0, dicht - rij), deel[0])
				if af_ < deel[0]: draw_texture_rect_region(_helling, Rect2(dx, y + rij + af_, STAP, deel[0] - af_), Rect2(kol, rij + af_, STAP, deel[0] - af_),
					_tint(Color.WHITE.lerp(Color(0.80, 0.84, 0.96), schaduw * deel[1])))
				rij += deel[0]
			if y + HOOG < zicht.y: draw_texture_rect_region(_helling, Rect2(dx, y + HOOG, STAP, 240), Rect2(kol, HOOG - 240, STAP, 240), _tint())
		vorig = h
		x += STAP
		dx += STAP

func _teken_strook(q: Dictionary) -> void:
	var pl := Wagen.plaat(q["beeld"])
	var r := pl.tex.region
	if q["s"] - s > zicht.x or q["s"] + r.size.x < s - _cam.x: return
	var x := maxf(0.0, floorf((s - _cam.x - q["s"]) / STAP) * STAP)
	while x < r.size.x:
		var p := plek(q["s"] + x, q["r"])
		if p.x > zicht.x: break
		draw_texture_rect_region(pl.tex.atlas, Rect2(roundf(p.x), roundf(p.y) + pl.schuif.y, STAP, r.size.y), Rect2(r.position.x + x, r.position.y, STAP, r.size.y), _tint())
		x += STAP

## Achter de slee of ervoor? Wat over de baan staat komt erachter zodra de slee eronderdoor is.
func _erachter(d: Dictionary) -> bool:
	return d["s"] < s + 6.0 if d.get("dwars", false) else d["r"] <= 0.0

## `van`, `tot`: alleen wat tussen deze rijen staat.
func _teken_dingen(achter: bool, van := -INF, tot := INF) -> void:
	var l := dingen.filter(func(d: Dictionary) -> bool: return _erachter(d) == achter and absf(d["s"] - s) < 420.0 and d["r"] > van and d["r"] <= tot)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["r"] + (-1.0 if a.get("dwars", false) and achter else 0.0) < b["r"])
	var slingers: Array = [] if achter or not lichtjes or tot < INF else [[112.0, 40.0, 66.0, 4], [238.0, 40.0, 20.0, 5]]      # wie verder naar beneden staat, staat voor de slinger
	for d: Dictionary in l:
		while not slingers.is_empty() and d["r"] > slingers[0][0]: _teken_slinger.callv(slingers.pop_front())
		if d.has("rijder"):
			var w: Wagen.Rijder = d["rijder"]
			w.t += get_process_delta_time()
			if w.na > 0.0:
				w.na -= get_process_delta_time()
				if w.na <= 0.0: w.houding = w.gewoon
			var b := w.plaat()
			var voet := (plek(d["s"], d["r"]) + (Vector2.ZERO if d.has("kijkt") else Vector2(duw_dot, duw_dot * 0.4))).round()
			if d.has("kijkt"): voet.y -= roundf(absf(sin(w.t * 7.0)) * 3.0)
			if b != null: draw_texture(b.tex, voet + b.schuif, _tint2() if d.has("kijkt") else _tint())
			continue
		var naam: String = d["beeld"] if not d.has("rij") else d["rij"][int(_t * 1000.0 / d["ms"]) % d["rij"].size()]
		var pl := Wagen.plaat(naam)
		if pl == null: continue
		var p := plek(d["s"], d["r"]) + Vector2(d["dx"], d["dy"])
		if d["wip"] > 0.0: p.x += roundf(sin(d["wip"] * 40.0) * d["wip"] * 6.0)
		if p.x + pl.schuif.x > zicht.x or p.x + pl.schuif.x + pl.maat().x < 0.0 or p.y + pl.schuif.y > zicht.y: continue
		draw_texture(pl.tex, p.round() + pl.schuif, _tint2() if d.has("kijkt") or d.has("gloed") else _tint(Color(1, 1, 1, d["zicht"])))
		if d.has("gloed"):                                  # een rond schijnsel om het lampje, dat zacht ademt
			var m := (p + Vector2(9, pl.schuif.y + 24.0)).round()
			var aan := 0.75 + 0.25 * sin(_t * 2.6 + d["s"])
			for g: int in 4: draw_circle(m, 13.0 + g * 8.0, Color(1.0, 0.86, 0.55, 0.075 * aan))
	for q: Array in slingers: _teken_slinger.callv(q)

func _teken_slee() -> void:
	var p := Vector2(_cam.x, _cam.y + _grond(s) - _camy)
	var op := func(x: float) -> float: return hoogte(s + x) - hoogte(s) - x * 0.5
	if bal >= 0.0:
		var pl := Wagen.plaat("bal/%s/%d" % [wagen.speler.soort if Wagen.heeft("bal/%s/0" % wagen.speler.soort) else "hond", int(bal * 8.0 / TAU) % 8])
		draw_texture(pl.tex, (p + Vector2(0, -20.0 - maxf(0.0, _grond(s) - _y))).round() + pl.schuif, _tint())
		return
	if wagen.lang:
		wagen.teken(self, p, func(x: float) -> float: return op.call(x) - _hoog(x), _tint2())
		return
	Wagen._schuin(self, Wagen.plaat("schaduw"), p + Vector2(-4, 3), op, Color(1, 1, 1, 0.30))
	# de slee is stijf: hij ligt op zijn voorste en zijn achterste punt
	var m := _kant + kantel
	wagen.teken(self, Vector2(p.x, _cam.y + _y - _camy), func(x: float) -> float: return m * x, _tint2())

func _teken_bord(b: Dictionary) -> void:
	if b["s"] < s - 260.0: return
	var af := 0.0
	var kiest: int = _vork["kies"]
	var u := _wijd(b["s"] - _vork["s0"])
	if kiest == -1: af = (-0.5 if b["kant"] == 0 else 0.5) * u
	elif kiest != b["kant"]: af = -u if b["kant"] == 0 else u
	var p := plek(b["s"], b["r"] + af).round()
	if b["wip"] > 0.0: p.x += roundf(sin(b["wip"] * 38.0) * b["wip"] * 7.0)
	var pl := Wagen.plaat("bord/%d/%d" % [b["kant"], int(b["op"])])
	draw_texture(pl.tex, p + pl.schuif, _tint2())
	b["vlak"] = Rect2(p + pl.schuif, pl.maat())
	# een streepje per woord, zo lang als dat woord: wat gelezen is licht op
	var hoek := p + pl.schuif + Vector2(6, 15)
	var x := 0.0
	var y := 0.0
	var woorden: PackedStringArray = str(b["tekst"]).split(" ")
	for i in woorden.size():
		var breed := clampf(woorden[i].length() * 1.9, 4.0, 18.0)
		if x + breed > 50.0:
			x = 0.0
			y += 8.0
		var aan: bool = i < b["aan"]
		draw_rect(Rect2(hoek + Vector2(x, y), Vector2(breed, 4)), (Stijl.GELEZEN if aan else Color("7a5b45")))
		if aan: draw_rect(Rect2(hoek + Vector2(x, y), Vector2(breed, 1)), Color("6a9ccf"))
		x += breed + 4.0
	if wijst == b["kant"]:
		var pijl := Wagen.plaat("pijl")
		draw_texture(pijl.tex, p + pl.schuif + Vector2(32, -14 + roundf(sin(_t * 6.0) * 3.0)) + pijl.schuif)

## Sparren vlak voor je neus: die schieten voorbij.
func _teken_voor() -> void:
	const F := 1.55
	const OM := 520.0
	for i in 3:
		var x := fposmod(i * 211.0 + 60.0 - s * F, OM) - 120.0
		if x > zicht.x + 80.0: continue
		var y := zicht.y + 34.0 + (x - 135.0) * 0.16 + i * 9.0
		var pl := Wagen.plaat("voorspar/%d" % (i % 2))
		draw_texture(pl.tex, Vector2(x, y).round() + pl.schuif, _tint(Color(0.86, 0.89, 0.97)))

func _teken_sneeuw() -> void:
	var n := 34 if s < rijp_van + 200.0 or licht != "grijs" else 12
	for i in n:
		var q := _vlok[i]
		var f := 0.5 + q.z * 0.9
		var p := Vector2(fposmod(q.x * zicht.x * 1.3 - s * 0.55 * f + sin(_t * (0.6 + q.z) + i) * 9.0, zicht.x + 12.0) - 6.0, fposmod(q.y * zicht.y + _t * 34.0 * f - _camy * 0.25 * f, zicht.y + 12.0) - 6.0)
		var pl := Wagen.plaat("vlok/%d" % (0 if q.z > 0.72 else 1 if q.z > 0.35 else 2))
		draw_texture(pl.tex, p.round() + pl.schuif, Color(1, 1, 1, 0.9))
	if _dn > 0.02:
		for i in 2:
			var pl := Wagen.plaat("kruin/%d" % i)
			var x := fposmod(i * 196.0 - s * 1.25, 392.0) - 150.0
			for herhaal in 2: draw_texture(pl.tex, Vector2(x + herhaal * 392.0, -2.0 - 80.0 * (1.0 - _dn)).round() + pl.schuif)
