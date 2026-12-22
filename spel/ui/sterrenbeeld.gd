# SPDX-License-Identifier: GPL-3.0-or-later
class_name Sterrenbeeld
extends Node2D
## De lucht 's avonds en 's nachts: het sterrenbeeld dat het kind koos (Dal "ster": sok, pan of oma), en in de nacht meer sterren. Een Node2D in het toneel
## van de wereld, achter de daken en bomen: beeld/leven_grond.json zegt per kolom hoe ver de lucht loopt. Waar geen lucht te zien is, hangt niets.
##   Sterrenbeeld.leg(wereld)              zet neer wat er nu hoort (en haalt het vorige weg)
##   Sterrenbeeld.plaat("pan")             alleen het beeld, om ergens anders te tonen, zoals op een bladzij
## Een ding met "ster": [x, y] in plek.json (vanaf zijn voetpunt) krijgt 's avonds het beeld in het klein: het raam van de wagon.

const MAAT := Vector2i(50, 34)
const LIJN := Color(0.80, 0.87, 1.0, 0.38)
const STER := Color("fff6d8")
const GLOED := Color(1.0, 0.93, 0.72, 0.5)
## Punten waar de lijn langs loopt; de laatste is weer de eerste als het beeld dicht is.
const BEELD := {
	"sok": [[11, 2], [26, 2], [26, 16], [41, 20], [44, 27], [37, 32], [16, 31], [10, 23], [11, 2]],
	"pan": [[47, 7], [30, 12], [28, 26], [21, 32], [11, 32], [5, 26], [3, 12], [30, 12]],
	"oma": [[2, 11], [9, 9], [12, 3], [18, 5], [17, 17], [33, 18], [47, 9], [41, 27], [26, 32], [14, 26], [10, 14], [2, 11]],
}
## Linksboven van het beeld: naast de maan, en waar de meeste lucht is. Een plek die hier niet staat zoekt het zelf uit.
const WAAR := {"bijenwei": [150, 4], "bosrand": [172, 2], "haven": [59, 2], "markt": [4, 2], "moeras": [171, 2], "moestuin": [200, 2], "molen": [94, 2], "ruine": [138, 2],
	"sneeuwtop": [7, 2], "station": [180, 4], "sterrenwacht": [34, 4], "strand": [118, 3], "vijver": [192, 2]}
const KLEIN := 0.32                    ## zo groot is het in een raam
const GENOEG := 0.7                    ## zoveel van het beeld moet in de lucht passen
const TWINKEL_HZ := 3.0

static var _platen := {}

var _lucht: Array = []
var _stap := 2
var _twinkel: Array[Vector2] = []
var _t := 0.0
var _r := RandomNumberGenerator.new()

static func plaat(naam: String) -> ImageTexture:
	if not _platen.has(naam): _platen[naam] = ImageTexture.create_from_image(_teken(naam))
	return _platen[naam]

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
	if ster != "": s._hang(ster, str(w.plek["id"]), int(w.plek["maat"][0]))
	return s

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
		var punten: Array = BEELD[gekozen()]
		n.draw.connect(func() -> void: for p: Array in punten: n.draw_rect(Rect2((Vector2(p[0], p[1]) * KLEIN).round(), Vector2.ONE), STER))
		d["s"].add_child(n)

static func _teken(naam: String) -> Image:
	var img := Image.create_empty(MAAT.x, MAAT.y, false, Image.FORMAT_RGBA8)
	var punten: Array = BEELD.get(naam, [])
	for i in range(1, punten.size()):
		var a := Vector2(punten[i - 1][0], punten[i - 1][1])
		var b := Vector2(punten[i][0], punten[i][1])
		var n := maxi(1, int(maxf(absf(b.x - a.x), absf(b.y - a.y))))
		for k in n: if k % 4 != 3: img.set_pixelv(Vector2i(a.lerp(b, float(k) / n).round()), LIJN)
	for p: Array in punten: _stip(img, Vector2i(p[0], p[1]), true)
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
	var p := Vector2(WAAR[plek][0], WAAR[plek][1]) if WAAR.has(plek) else Vector2(0, 3)
	if not WAAR.has(plek): for x in range(4, breed - MAAT.x - 4, 4): if _past(Vector2(x, 3)) > _past(p): p = Vector2(x, 3)
	if _past(p) < GENOEG: return
	_zet(plaat(naam).get_image(), p)
	for q: Array in BEELD[naam]: _twinkel.append(p + Vector2(q[0], q[1]))

## Een plaatje in de lucht, zonder wat achter een dak valt.
func _zet(img: Image, p: Vector2) -> void:
	img = img.duplicate()
	for x in img.get_width():
		for y in range(maxi(0, int(_hoog(p.x + x) - p.y)), img.get_height()): img.set_pixel(x, y, Color.TRANSPARENT)
	var s := Sprite2D.new()
	s.centered = false
	s.position = p
	s.texture = ImageTexture.create_from_image(img)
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
