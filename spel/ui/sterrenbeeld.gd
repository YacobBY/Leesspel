# SPDX-License-Identifier: GPL-3.0-or-later
class_name Sterrenbeeld
extends Node2D
## De lucht 's avonds en 's nachts: het sterrenbeeld dat het kind koos (Dal "ster": sok, pan of oma), en in de nacht meer sterren. Een Node2D in het toneel
## van de wereld, achter de daken en bomen: beeld/leven_grond.json zegt per kolom hoe ver de lucht loopt. Waar geen lucht te zien is, hangt niets.
##   Sterrenbeeld.leg(wereld)              zet neer wat er nu hoort (en haalt het vorige weg)
##   Sterrenbeeld.plaat("pan")             alleen het beeld, om ergens anders te tonen, zoals op een bladzij
## Een ding met "ster": [x, y] in plek.json (vanaf zijn voetpunt) krijgt 's avonds het beeld in het klein: het raam van de wagon.

const MAAT := Vector2i(50, 41)
const LIJN := Color(0.80, 0.87, 1.0, 0.52)
const VLEUGEL := Color(1.0, 0.76, 0.84, 0.62)
const STER := Color("fff6d8")
const GLOED := Color(1.0, 0.93, 0.72, 0.62)
## Dezelfde beelden als door de kijker (gereedschap/kunst/onderdelen/kijkrond.gd: verander ze samen), op een veld van 48 x 40. `stippen` zijn de sterren, `lijnen`
## lopen van ster naar ster, `strepen` en `vleugels` zijn lijnen zonder ster: de hiel en de teen van de sok, zijn veren, haar hoed en snavel. `vlakken` = [kleur uit VERF, veelhoek].
const BEELD := {
	"sok": {"stippen": [[17, 2], [30, 2], [30, 20], [38, 23], [45, 29], [42, 36], [32, 38], [21, 37], [15, 29], [6, 2], [0, 9], [4, 17], [42, 2], [47, 8], [43, 15]],
		"lijnen": [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [8, 0]], "strepen": [[17, 8, 30, 8], [16, 23, 26, 37], [38, 23, 35, 37]],
		"vleugels": [[17, 12, 6, 2], [6, 2, 6, 8], [6, 8, 0, 9], [0, 9, 6, 14], [6, 14, 4, 17], [4, 17, 16, 21], [30, 11, 42, 2], [42, 2, 41, 7], [41, 7, 47, 8], [47, 8, 41, 12], [41, 12, 43, 15], [43, 15, 30, 18]],
		"vlakken": [["rood", [[17, 2], [30, 2], [30, 20], [38, 23], [45, 29], [42, 36], [32, 38], [21, 37], [15, 29]]], ["wit", [[17, 2], [30, 2], [30, 8], [17, 8]]], ["wit", [[16, 23], [26, 37], [21, 37], [15, 29]]], ["wit", [[38, 23], [45, 29], [42, 36], [35, 37]]],
			["roze", [[17, 12], [6, 2], [6, 8], [0, 9], [6, 14], [4, 17], [16, 21]]], ["roze", [[30, 11], [42, 2], [41, 7], [47, 8], [41, 12], [43, 15], [30, 18]]]]},
	"pan": {"stippen": [[6, 15], [32, 15], [29, 27], [9, 27], [46, 9], [10, 34], [4, 37], [26, 33], [33, 36], [19, 9], [19, 4]],
		"lijnen": [[0, 1], [1, 2], [2, 3], [3, 0], [1, 4], [3, 5], [5, 6], [2, 7], [7, 8], [0, 9], [9, 1], [9, 10]], "strepen": [], "vleugels": [],
		"vlakken": [["blauw", [[6, 15], [32, 15], [29, 27], [9, 27]]], ["wit", [[6, 15], [19, 9], [32, 15]]]]},
	"oma": {"stippen": [[2, 13], [38, 13], [12, 1], [28, 1], [20, 24], [5, 38], [34, 38], [37, 19], [41, 27], [43, 38], [47, 23]],
		"lijnen": [[0, 1], [2, 3], [4, 5], [5, 6], [6, 4], [4, 8], [9, 10]], "strepen": [[10, 13, 12, 1], [30, 13, 28, 1], [11, 8, 29, 8], [11, 14, 13, 20], [13, 20, 20, 24], [20, 24, 28, 21], [29, 15, 37, 19], [37, 19, 28, 21], [47, 23, 44, 20], [44, 20, 41, 23]], "vleugels": [],
		"vlakken": [["paars", [[10, 13], [12, 1], [28, 1], [30, 13]]], ["paars", [[2, 13], [38, 13], [33, 15], [7, 15]]], ["roze", [[10, 13], [11, 8], [29, 8], [30, 13]]], ["wit", [[11, 15], [13, 20], [20, 24], [28, 21], [29, 15]]], ["oranje", [[29, 15], [37, 19], [28, 21]]], ["blauw", [[20, 24], [5, 38], [34, 38]]]]},
}
## Zachte kleur in de vakken: zo zie je dat het een sok is, en geen kluwen lijnen.
const VERF := {"rood": Color("#E8857C"), "wit": Color("#E6E9FF"), "roze": Color("#F6B9C9"), "blauw": Color("#8FA8F2"), "paars": Color("#B48FE6"), "oranje": Color("#F5B067")}
## Linksboven van het beeld: naast de maan, waar genoeg lucht is, en tussen de knoppen (die staan links van 66 en rechts van 187). Een plek die hier niet staat zoekt het zelf uit.
const WAAR := {"beek": [94, 3], "bijenwei": [70, 4], "bosrand": [176, 2], "haven": [70, 4], "markt": [92, 2], "moeras": [134, 2], "moestuin": [112, 3], "molen": [94, 2], "ruine": [122, 4],
	"sneeuwtop": [104, 3], "station": [96, 3], "sterrenwacht": [138, 6], "strand": [118, 3], "vijver": [130, 3], "viersprong": [108, 3], "wagon": [70, 3], "wolk": [100, 3],
	"sporenveld": [96, 4], "markt_zaal": [88, 2], "molen_deken": [122, 2], "ruine_toneel": [160, 4]}
const GEEN := ["molen_feest", "markt_wit"]      ## daar draaien de wieken ervoor, of staat er een knop: liever geen beeld dan een half
const KLEIN := 0.32                    ## zo groot is het in een raam
const GENOEG := 0.7                    ## zoveel van het beeld moet in de lucht passen
const RUIM := 0.8                      ## en zoveel als het lager hangt
const TWINKEL_HZ := 3.0

static var _platen := {}

var _lucht: Array = []
var _stap := 2
var _beeld := ""
var _wereld: Control
var _hoort := Vector2.ZERO             ## hier hangt het als het hele toneel in beeld is, en op een foto
var _twinkel: Array[Vector2] = []
var _t := 0.0
var _r := RandomNumberGenerator.new()

static func plaat(naam: String, helder := false) -> ImageTexture:
	var sleutel := naam + ("!" if helder else "")
	if not _platen.has(sleutel): _platen[sleutel] = ImageTexture.create_from_image(_teken(naam, helder))
	return _platen[sleutel]

static func leg(w: Control) -> Sterrenbeeld:
	var oud: Node = w._toneel.get_node_or_null("sterren")
	if oud != null: oud.free()
	var g := Platen._json("res://beeld/leven_grond.json")
	var lucht: Array = g.get("plekken", {}).get(w.plek["id"], {}).get("lucht", [])
	var nacht: bool = w.donkerte() == "nacht" and w.avond
	_in_ramen(w)
	var ster := gekozen() if w.avond or w.plek["id"] == "sterrenwacht" else ""
	if lucht.is_empty() or ster == "" and not nacht: return null
	var s := Sterrenbeeld.new()
	s.name = "sterren"
	s._lucht = lucht
	s._stap = int(g.get("stap", 2))
	s._r.seed = hash(w.plek["id"])
	w._toneel.add_child(s)
	w._toneel.move_child(s, 1)                           # net voor de achtergrond
	if nacht: s._strooi(int(w.plek["maat"][0]))
	s._wereld = w
	if ster != "": s._hang(ster, str(w.plek["id"]), int(w.plek["maat"][0]))
	schuif(w)
	return s

## Op een lage tablet valt er boven een reep van het toneel af, omdat de tas eronder ligt: dan hangt het beeld zoveel lager, als daar lucht genoeg is. De wereld roept dit als haar maat verandert.
static func schuif(w: Control) -> void:
	var s := w._toneel.get_node_or_null("sterren") as Sterrenbeeld
	if s == null or s._beeld == "" or w._vrij_tot == INF or w.size.x > w.size.y * 0.9: return
	var p := s._hoort + Vector2(0.0, maxf(0.0, ceilf(w.HOOG - minf(w.size.y, w._vrij_tot) / w._f)))
	if s._past(p) < RUIM: p = s._hoort
	if p != (s.get_node("beeld") as Sprite2D).position: s._leg_neer(p)

## Het beeld dat er nu hangt: in de aflevering waarin je kiest pas na de keuze, daarna altijd.
static func gekozen() -> String:
	var van := int(Dal.lijst()["waarden"].get("ster", {}).get("van", 0))
	if van == 0 or Dal.nummer() < van or Dal.nummer() in [van, 99] and not Dal.gekozen("ster"): return ""
	return Dal.waarde("ster")

static func _in_ramen(w: Control) -> void:
	for d: Dictionary in w._dingen.values():
		if not d["g"].has("ster"): continue
		var oud: Node = d["s"].get_node_or_null("ster")
		if oud != null: oud.free()
		if not w.avond or gekozen() == "": continue
		var n := Node2D.new()
		n.name = "ster"
		n.position = Vector2(d["g"]["ster"][0], d["g"]["ster"][1])
		var punten: Array = BEELD[gekozen()]["stippen"]
		n.draw.connect(func() -> void: for p: Array in punten: n.draw_rect(Rect2((Vector2(p[0], p[1]) * KLEIN).round(), Vector2.ONE), STER))
		d["s"].add_child(n)

## `helder`: voor een foto. De lijnen heel en licht, de sterren groter.
static func _teken(naam: String, helder := false) -> Image:
	var img := Image.create_empty(MAAT.x, MAAT.y, false, Image.FORMAT_RGBA8)
	var b: Dictionary = BEELD.get(naam, {"stippen": [], "lijnen": [], "strepen": [], "vleugels": []})
	var lijnen: Array = b["lijnen"].map(func(l: Array) -> Array: return b["stippen"][l[0]] + b["stippen"][l[1]] + [LIJN])
	lijnen += b["strepen"].map(func(l: Array) -> Array: return l + [LIJN]) + b["vleugels"].map(func(l: Array) -> Array: return l + [VLEUGEL])
	for v: Array in b.get("vlakken", []):
		var veelhoek := PackedVector2Array(v[1].map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]) + Vector2.ONE))
		for y in MAAT.y: for x in MAAT.x: if Geometry2D.is_point_in_polygon(Vector2(x + 0.01, y + 0.01), veelhoek): img.set_pixel(x, y, Color(VERF[v[0]], 0.42 if helder else 0.2))
	for l: Array in lijnen:
		var van := Vector2(l[0], l[1]) + Vector2.ONE
		var naar := Vector2(l[2], l[3]) + Vector2.ONE
		var n := maxi(1, int(maxf(absf(naar.x - van.x), absf(naar.y - van.y))))
		for k in n: if helder or k % 5 != 4: img.set_pixelv(Vector2i(van.lerp(naar, float(k) / n).round()), Color(l[4], 0.95) if helder else l[4])
	for p: Array in b["stippen"]:
		var m := Vector2i(int(p[0]) + 1, int(p[1]) + 1)
		_stip(img, m, true)
		if not helder: continue
		var vak := Rect2i(Vector2i.ZERO, img.get_size())
		for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if vak.has_point(m + q): img.set_pixelv(m + q, STER)
			if vak.has_point(m + q * 2): img.set_pixelv(m + q * 2, Color(GLOED, 0.95))
	return img

static func _stip(img: Image, p: Vector2i, groot: bool) -> void:
	var vak := Rect2i(Vector2i.ZERO, img.get_size())
	if groot: for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: if vak.has_point(p + q): img.set_pixelv(p + q, GLOED)
	if vak.has_point(p): img.set_pixelv(p, STER)

func _hoog(x: float) -> float:
	var k := int(x) / _stap
	return float(_lucht[k]) if x >= 0.0 and k < _lucht.size() else 0.0

## Hoeveel van een vak in de lucht hangt, 0 tot 1.
func _past(p: Vector2) -> float:
	var som := 0.0
	for x in range(0, MAAT.x, 2): som += clampf(_hoog(p.x + x) - p.y, 0.0, MAAT.y)
	return som / (MAAT.y * MAAT.x / 2.0)

func _hang(naam: String, plek: String, breed: int) -> void:
	if plek in GEEN: return
	var p := Vector2(WAAR[plek][0], WAAR[plek][1]) if WAAR.has(plek) else Vector2(0, 3)
	if not WAAR.has(plek): for x in range(4, breed - MAAT.x - 4, 4): if _past(Vector2(x, 3)) > _past(p): p = Vector2(x, 3)
	if _past(p) < GENOEG: return
	_zet(plaat(naam).get_image(), p)
	(get_child(-1) as Sprite2D).name = "beeld"
	_beeld = naam
	_hoort = p
	for q: Array in BEELD[naam]["stippen"]: _twinkel.append(p + Vector2(q[0] + 1, q[1] + 1))

## Hangt het beeld op `p`. `fel`: voor een foto.
func _leg_neer(p: Vector2, fel := false) -> void:
	var s := get_node_or_null("beeld") as Sprite2D
	if s == null: return
	for i in range(_twinkel.size() - BEELD[_beeld]["stippen"].size(), _twinkel.size()): _twinkel[i] += p - s.position      # zijn sterren staan achteraan in de rij
	s.position = p
	s.texture = _knip(plaat(_beeld, fel).get_image(), p)

## Voor een foto van de lucht: het beeld staat er helderder op, met grotere sterren, en op zijn eigen plaats (de foto begint bovenaan).
func helder(ja: bool) -> void:
	_leg_neer(_hoort, ja)
	if not ja: schuif(_wereld)

## Een plaatje in de lucht, zonder wat achter een dak valt.
func _knip(img: Image, p: Vector2) -> ImageTexture:
	img = img.duplicate()
	for x in img.get_width():
		for y in range(maxi(0, int(_hoog(p.x + x) - p.y)), img.get_height()): img.set_pixel(x, y, Color.TRANSPARENT)
	return ImageTexture.create_from_image(img)

func _zet(img: Image, p: Vector2) -> void:
	var s := Sprite2D.new()
	s.centered = false
	s.position = p
	s.texture = _knip(img, p)
	add_child(s)

func _strooi(breed: int) -> void:
	var img := Image.create_empty(breed, maxi(1, int(_lucht.max())), false, Image.FORMAT_RGBA8)
	for i in breed / 4:
		var x := _r.randi_range(1, breed - 2)
		var y := int(_r.randf() * _r.randf() * _hoog(x)) + 1      # hoog de meeste
		_stip(img, Vector2i(x, y), i % 6 == 0)
		if i % 6 == 0: _twinkel.append(Vector2(x, y))
	_zet(img, Vector2.ZERO)

func _process(delta: float) -> void:
	if Hoofd.rust or _twinkel.is_empty(): return
	_t += delta
	if _t < 1.0 / TWINKEL_HZ: return
	_t = 0.0
	queue_redraw()

func _draw() -> void:
	for i in mini(2, _twinkel.size()):
		var p: Vector2 = _twinkel[_r.randi() % _twinkel.size()]
		if p.y >= _hoog(p.x): continue
		draw_rect(Rect2(p - Vector2(2, 0), Vector2(5, 1)), GLOED)
		draw_rect(Rect2(p - Vector2(0, 2), Vector2(1, 5)), GLOED)
