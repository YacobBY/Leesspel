# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De slee met alles wat erop zit. Hij tekent zichzelf op het doek van een ander: op de helling (berg.gd) of in een einde (einde.gd).
##   w.speler("hond@speler"), w.maatje("muis@komma")      w.neem("mee_pop")      w.leef(delta, y)      w.teken(doek, waar, vorm)
## Plaatsen op de slee zijn voxels: a = vooruit, b = opzij. `vorm.dy(x)` zegt hoeveel lager de helling x pixels verderop ligt dan een gewone schuine vloer.
## De lange slee (`lang`) is een plank die meebuigt: daar zit iedereen op zijn eigen stuk helling, en een hop loopt als een golf naar achteren.

const Dracht := preload("res://schermen/wereld/dracht.gd")
const VEL := "slee"
const KUSSEN := 16.0                   ## px boven de grond
const STAP := 2                        ## kolommen van zoveel pixels: de slee buigt mee
const LANG := 236                      ## px, van achter tot voor; de neus komt er nog bij
const TUSSEN := 21.0                   ## px tussen twee koppen
const PLAATS := {"mee_pop": [-27, 0, 0.0], "pakje": [-13, 0, KUSSEN], "kuiken": [-14, 3, KUSSEN]}      ## a, b, hoogte
const MS := {"juich": 150, "schrik": 110, "blij": 170, "slaapt": 900, "praat": 170, "wuif": 190}

class Rijder:
	var wie := ""                      ## figuur, "speler" of "maatje"
	var soort := "hond"
	var pak := ""
	var drager := ""
	var a := 0.0
	var b := 0.0
	var hoog := KUSSEN
	var houding := "zit":
		set(w):
			if w != houding: t = 0.0
			houding = w
	var na := 0.0                       ## zo lang duurt deze houding nog; daarna weer `gewoon`
	var gewoon := "zit"
	var kijkt := 0
	var t := 0.0
	var y := 0.0                       ## los van de zitting: negatief = hoger
	var vy := 0.0
	var vorig := 0.0
	var licht := Color.WHITE
	var eigen := ""                    ## andere platen uit beeld/slee, zolang die er zijn: Krul zonder rollen is `krul/zit`, `krul/juichA` ...
	var _naam := ""
	var _plaat: Platen.Plaat

	func _init(wie_: String, plaat: String) -> void:
		wie = wie_
		soort = plaat.get_slice("@", 0)
		pak = plaat.get_slice("@", 1) if plaat.contains("@") else ""
		if not Platen.heeft("dieren", plaat + "/rust/0"): pak = ""
		if not Platen.heeft("dieren", (soort if pak == "" else soort + "@" + pak) + "/rust/0"): soort = "hond"
		drager = Kleren.drager_van(plaat)

	func naam() -> String: return soort if pak == "" else soort + "@" + pak

	func heeft(h: String) -> bool: return Platen.heeft("dieren", "%s/%s/0" % [naam(), h])

	func beeldnaam() -> String:
		var h := houding
		if heeft(h + "A"): return h + "AB"[int(t * 1000.0 / MS.get(h, 170)) % 2]
		if heeft(h): return h
		return "zit" if heeft("zit") else "rust"

	func plaat() -> Platen.Plaat:
		var n := beeldnaam()
		if eigen != "" and kijkt == 0 and Platen.heeft(VEL, eigen + "/" + n): return Platen.plaat(VEL, eigen + "/" + n)
		var sleutel := n + str(kijkt)
		if sleutel != _naam or _plaat == null:
			_naam = sleutel
			_plaat = Kleren.plaat(drager, soort, n, kijkt) if drager != "" else null
			if _plaat == null: _plaat = Platen.dier(soort, n, kijkt, pak)
		return _plaat

	func doe(h: String, s: float) -> void:
		houding = h
		na = s

	## De kop, vanaf het voetpunt.
	func kop() -> Vector2:
		var q := plaat()
		return Dracht.kop(naam(), beeldnaam(), kijkt, Rect2(q.schuif, q.maat()))

	func leef(dt: float, zit_y: float) -> void:
		t += dt
		if na > 0.0:
			na -= dt
			if na <= 0.0: houding = gewoon
		# hij zit los: valt de slee weg, dan blijft hij even hangen
		var v_zit := (zit_y - vorig) / maxf(dt, 0.001)
		vorig = zit_y
		vy += 560.0 * dt
		var nu := y + (vy - v_zit) * dt
		if nu >= 0.0:
			var klap := vy - v_zit
			y = minf(nu, 2.0) * 0.6
			vy = v_zit - (klap * 0.28 if klap > 90.0 else 0.0)
		else:
			y = maxf(nu, -16.0)
			if y <= -16.0: vy = maxf(vy, v_zit)

var speler: Rijder
var maatje: Rijder
var rijders: Array[Rijder] = []        ## van achter naar voren
var lang := false
var rot := 0                           ## kwartslagen: 0 = de neus naar rechtsonder
var mee: Array[String] = []
var bord := false                      ## een bord van Krul onder een arm
var achteraan := false                 ## het maatje zit op een bakblik achter de slee
var das := 0.0                         ## s dat het losse eind van de sjaal al wappert; 0 = er is er geen
var zwart := 0.0                       ## roet, 0 tot 1
var wit := 0.0                         ## meel
var _t := 0.0
var _kijk_egel := 0.0
var _staart: Array[Vector2] = []

static func plaat(naam: String) -> Platen.Plaat: return Platen.plaat(VEL, naam)
static func heeft(naam: String) -> bool: return Platen.heeft(VEL, naam)

func zet(speler_: String, maatje_: String, figuren: Array = []) -> void:
	lang = not figuren.is_empty()
	speler = Rijder.new("speler", speler_)
	maatje = Rijder.new("maatje", maatje_)
	rijders = []
	if lang:
		for i in range(figuren.size() - 1, -1, -1):
			var r := Rijder.new(figuren[i][0], figuren[i][1])
			if figuren[i][0] == "dommel":
				r.gewoon = "slaapt"
				r.houding = "slaapt"
			rijders.append(r)
	speler.a = -7.0
	maatje.a = 9.0
	rijders.append_array([speler, maatje])
	if lang: for i in rijders.size(): rijders[i].a = -(rijders.size() - 1 - i) * TUSSEN / 2.0 - 3.0

## Het maatje glijdt erachteraan, op een bakblik van de bakker. Een pop van sneeuw krijgt dan zijn plaats voorop.
func op_het_blik() -> void:
	achteraan = true
	maatje.a = 11.0 if lang else -39.0
	maatje.hoog = 3.0
	if lang: achteraan = false

func rijder(wie: String) -> Rijder:
	for r in rijders: if r.wie == wie: return r
	return null

## Er komt iets mee; het blijft tot het eind.
func neem(wat: String) -> void:
	if wat in mee or wat == "bal": return
	mee.append(wat)
	match wat:
		"mee_sjaal": das = 0.001
		"mee_bord": bord = true

func laat_los() -> void:
	mee.clear()
	das = 0.0
	bord = false
	zwart = 0.0
	wit = 0.0
	rot = 0
	_staart.clear()

func allen(h: String, s := 0.0) -> void:
	for r in rijders:
		if r.gewoon == "slaapt" and h != "schrik": continue          # Soes slaapt door
		if s > 0.0: r.doe(h, s)
		else:
			r.gewoon = h
			r.houding = h

## `y_op(x)` = hoe hoog de zitting ligt, x pixels vanaf het midden.
func leef(dt: float, y_op: Callable) -> void:
	_t += dt
	for r in rijders: r.leef(dt, y_op.call(r.a * 2.0))
	if das > 0.0: das += dt
	if "mee_egel" in mee and fmod(_t, 3.1) < dt: _kijk_egel = 1.2
	_kijk_egel -= dt

static func _iso(a: float, b: float) -> Vector2: return Vector2((a - b) * 2.0, a + b)

func _om(a: float, b: float) -> Vector2:
	for _i in rot:
		var c := a
		a = b
		b = -c
	return _iso(a, b)

# ------------------------------------------------------------------ tekenen

## `waar` = het midden van de slee op de grond. `dy.call(x)`: hoeveel lager de grond x pixels verderop is dan op een vloer die 1 op 2 loopt.
func teken(doek: CanvasItem, waar: Vector2, dy: Callable, licht := Color.WHITE) -> void:
	waar = waar.round()
	if lang:
		_teken_lang(doek, waar, dy, licht)
		return
	var kleur := licht * Color.WHITE.lerp(Color(0.42, 0.40, 0.50), zwart)
	if das > 0.0: _teken_das(doek, waar + _plek(-17, 0, 9.0, dy), licht)
	var lijst: Array = []
	for m in mee: if PLAATS.has(m): lijst.append([_waar(m)[0], m])
	if achteraan: lijst.append([maatje.a - 0.1, "blik"])
	for r in rijders: lijst.append([r.a, r])
	lijst.sort_custom(func(x: Array, y: Array) -> bool: return _om(x[0], 0).y < _om(y[0], 0).y)
	if achteraan:                                                     # een draad wol tussen de slee en het blik
		var van := waar + _plek(-17, 0, 7.0, dy)
		var tot := waar + _plek(maatje.a + 11.0, 0, 5.0, dy)
		for i in 9:
			var q := van.lerp(tot, i / 8.0).round() + Vector2(0, roundf(sin(i / 8.0 * PI) * 3.0))
			doek.draw_rect(Rect2(q, Vector2(3, 2)), Color("de6f62") if i % 2 else Color("fffdf6"))
	_schuin(doek, plaat("slee/%d" % rot), waar, dy, kleur)
	for l: Array in lijst:
		if l[1] is Rijder: _teken_rijder(doek, l[1], waar, dy, kleur)
		else: _teken_mee(doek, l[1], waar, dy, kleur)
	if rot == 0:
		_schuin(doek, plaat("slee/voor"), waar, dy, kleur)
		if maatje.houding == "zit" and not achteraan: _schuin(doek, plaat("touw/%d" % (int(_t * 3.0) % 2)), waar, dy, kleur)

func _plek(a: float, b: float, hoog: float, dy: Callable) -> Vector2:
	var q := _om(a, b)
	return q + Vector2(0, roundf(dy.call(q.x)) - hoog)

func _teken_rijder(doek: CanvasItem, r: Rijder, waar: Vector2, dy: Callable, kleur: Color) -> void:
	r.kijkt = [0, 1, 2, 3][rot] if not lang else 0
	var q := r.plaat()
	if q == null: return
	var voet := (waar + _plek(r.a, r.b, r.hoog, dy) + Vector2(0, r.y)).round()
	var k := kleur * r.licht
	doek.draw_texture(q.tex, voet + q.schuif, k)
	if wit > 0.0: _poeder(doek, q, voet)
	if r == speler:
		if bord and rot == 0: _zet(doek, "mee/bord", voet + Vector2(13, -9), k)
		if "mee_broek" in mee: _zet(doek, "mee/broek/%d" % int(r.y < -5.0), voet + r.kop() + Vector2(0, -3), k)
	elif r == maatje:
		if "mee_egel" in mee: _zet(doek, "mee/egel/%d" % int(_kijk_egel > 0.0), voet + r.kop() + Vector2(-3, -11), k)
		if "mee_vis" in mee and rot in [0, 3]:
			var schoot := Vector2(9, -5) if rot == 0 else Vector2(-11, 0)
			_zet(doek, "mee/vis/%d" % (int(_t * 4.0) % 2), voet + schoot - Vector2(0, 3 if fmod(_t, 0.9) < 0.14 else 0), k)

## Meel: hetzelfde plaatje, bijna wit eroverheen.
func _poeder(doek: CanvasItem, q: Platen.Plaat, voet: Vector2) -> void:
	doek.draw_texture(q.tex, voet + q.schuif, Color(9, 9, 9, wit * 0.62))

func _waar(wat: String) -> Array:
	if wat == "blik": return [maatje.a, 0, 0.0]
	return [10, 0, KUSSEN - 2.0] if achteraan and wat == "mee_pop" else PLAATS[wat]

func _teken_mee(doek: CanvasItem, wat: String, waar: Vector2, dy: Callable, kleur: Color) -> void:
	var p := _waar(wat)
	var voet := waar + _plek(p[0], p[1], p[2], dy) + Vector2(0, roundf(speler.y * 0.7))
	match wat:
		"mee_pop": _zet(doek, "pop/%d" % (6 + int(_t * 5.0) % 2 if speler.y < -4.0 else 5), voet, kleur)
		"kuiken": _zet(doek, "mee/kuiken/%d" % int(fmod(_t, 1.7) < 0.5), voet - Vector2(0, 17 if "pakje" in mee else 0), kleur)
		_: _zet(doek, "mee/" + wat, voet, kleur)

static func _zet(doek: CanvasItem, naam: String, waar: Vector2, kleur := Color.WHITE) -> void:
	var q := plaat(naam)
	if q != null: doek.draw_texture(q.tex, waar.round() + q.schuif, kleur)

## Een plaat in smalle kolommen, elke zo hoog als de helling daar is.
static func _schuin(doek: CanvasItem, q: Platen.Plaat, waar: Vector2, dy: Callable, kleur := Color.WHITE, recht := 0.0) -> void:
	if q == null: return
	var r := q.tex.region
	var x := 0
	while x < int(r.size.x):
		var b := mini(STAP, int(r.size.x) - x)
		var px := q.schuif.x + x
		doek.draw_texture_rect_region(q.tex.atlas, Rect2(waar.x + px, roundf(waar.y + q.schuif.y + dy.call(px) + recht * px), b, r.size.y),
			Rect2(r.position.x + x, r.position.y, b, r.size.y), kleur)
		x += b

## Het losse eind van de sjaal van de den, paars met lila: een staart van blokjes die achter de slee aan golft.
func _teken_das(doek: CanvasItem, van: Vector2, licht: Color) -> void:
	var n := mini(26, int(das * 40.0))
	for laag in 2:
		for i in n:
			var u := i / 26.0
			var q := van + Vector2(-3.4 * i, -1.5 * i + sin(_t * 9.0 - i * 0.42) * (2.0 + 7.0 * u) - speler.y * u * 0.4)
			q = q.round()
			var paars := (i / 3) % 2 == 0
			if laag == 0: doek.draw_rect(Rect2(q - Vector2(3, 5), Vector2(6, 10)), Color("66588c") * licht)
			else:
				doek.draw_rect(Rect2(q - Vector2(2, 4), Vector2(4, 8)), (Color("806eab") if paars else Color("dacbf0")) * licht)
				doek.draw_rect(Rect2(q + Vector2(-2, 2), Vector2(4, 2)), (Color("66588c") if paars else Color("beaadf")) * licht)

# ------------------------------------------------------------------ de lange slee

func _teken_lang(doek: CanvasItem, waar: Vector2, dy: Callable, licht: Color) -> void:
	var begin := waar - Vector2(LANG - 30, 0)
	var op := func(x: float) -> float: return dy.call(x - LANG + 30) + (x - LANG + 30) * 0.5          # de plank is recht getekend
	if "mee_sjaal" in mee: _draad(doek, begin, op, 0)
	_schuin(doek, plaat("lang/0"), begin, op, licht)
	for r in rijders: _teken_rijder(doek, r, waar + Vector2(0, 5), dy, licht)
	if "mee_kussen" in mee: _zet(doek, "mee/kussen", waar + _plek(6, 0, 12.0, dy), licht)
	if "mee_klok" in mee: _zet(doek, "mee/klok/%d" % [0, 1, 0, 2][int(_t * 6.0) % 4], waar + _plek(8, 0, 10.0, dy), licht)
	_schuin(doek, plaat("lang/1"), begin, op, licht)
	if "mee_sjaal" in mee: _draad(doek, begin, op, 1)

## De rode draad wikkelt zich om de slee.
func _draad(doek: CanvasItem, begin: Vector2, op: Callable, laag: int) -> void:
	for x in range(0, LANG, 2):
		var h := sin(x * 0.09 + 0.4)
		if (cos(x * 0.09 + 0.4) > 0.0) != (laag == 1): continue
		var y: float = begin.y + op.call(x) - 4.0 + h * 13.0
		doek.draw_rect(Rect2(begin.x + x, roundf(y), 2, 3), Color("964650"))
		doek.draw_rect(Rect2(begin.x + x, roundf(y), 2, 2), Color("de6f62"))
