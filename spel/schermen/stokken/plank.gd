# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De werkplank: de brief met het getal, een riem met zes lussen (meer stokken kan Flap niet dragen), twee vakken (terug en heen) en twee stapels. Slepen kan van een
## stapel naar een vak, van vak naar vak, en eruit. Tikken: een stapel legt een stok in het vak dat aan staat, een vak gaat aan, een stok gaat terug op de stapel.

signal veranderd()
signal past_niet()                         ## een zevende stok

const Regels := preload("res://schermen/stokken/regels.gd")
const PX := PixelVak.PX
const HOUT := Color("e9cfa4")
const NERF := Color("dcbd8e")
const VAK := Color("fff3da")

var brief := 0
var vak := {"terug": [], "heen": []}       ## in elk vak "g" (groot) en "k" (klein), op volgorde van leggen
var aan := "heen"
var open := false
var hand := false                          ## een hand doet voor hoe het moet, tot het kind zelf iets doet
var klaar := Button.new()
var half := 0.0                            ## in het boek: hier begint het vel van de strook, in eigen maat
var uit := 0                               ## zoveel stokken zijn er al weggevlogen

var _sleep := {}                           ## {"s", "uit": vak of "", "nr", "van", "nu"}
var _vlieg := {}                           ## {"s", "van", "vak", "t"}: een stok die uit zichzelf naar zijn plaats gaat
var _wip := 0.0
var _t := 0.0
var _r := {}                               ## naam -> Rect2

func _ready() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST
	klaar.name = "klaar"
	klaar.text = "Klaar"
	add_child(klaar)
	resized.connect(leg)

## In het boek staat de plank op zijn eigen bladzij en is er veel meer hoogte. De stapels liggen dan boven de vakken: zolang Flap praat ligt het vel over de
## vakken, en zie je het getal en de stokken waar hij het over heeft.
func leg() -> void:
	if Hoofd.boek:
		_leg_boek()
		return
	var b := minf(size.x - 24.0, 516.0)
	var x := (size.x - b) * 0.5
	var half := (b - 10.0) * 0.5
	var ruim := maxf(0.0, size.y - Hoofd.randen[3] - 322.0) / 4.0
	_r["brief"] = Rect2(x, 6.0 + ruim * 0.5, 112.0, 58.0)
	klaar.size = Vector2(118.0, 56.0)
	klaar.position = Vector2(x + b - 118.0, 6.0 + ruim * 0.5)
	_r["riem"] = Rect2(x + 118.0, _r["brief"].position.y + 14.0, b - 118.0 - 124.0, 30.0)
	for i in 2:
		_r[["terug", "heen"][i]] = Rect2(x + i * (half + 10.0), 72.0 + ruim * 1.5, half, 150.0)
		_r[["groot", "klein"][i]] = Rect2(x + i * (half + 10.0), 230.0 + ruim * 2.5, half, 86.0)
	queue_redraw()

func _leg_boek() -> void:
	var b := size.x - 16.0
	var h := (b - 10.0) * 0.5
	_r["brief"] = Rect2(8.0, 10.0, 112.0, 58.0)
	klaar.size = Vector2(118.0, 58.0)
	klaar.position = Vector2(8.0 + b - 118.0, 10.0)
	_r["riem"] = Rect2(126.0, 24.0, b - 242.0, 30.0)
	for i in 2:
		_r[["groot", "klein"][i]] = Rect2(8.0 + i * (h + 10.0), 78.0, h, half - 88.0)
		_r[["terug", "heen"][i]] = Rect2(8.0 + i * (h + 10.0), half + 4.0, h, size.y - half - 12.0)
	queue_redraw()

func stapels() -> Rect2: return (_r["groot"] as Rect2).merge(_r["klein"])

## Zo groot is een stok getekend; in een vak liggen er zoveel naast elkaar.
func _maat() -> float:
	if not Hoofd.boek: return PX
	var s := maxf(0.01, get_viewport().get_screen_transform().get_scale().x)
	return roundf(PX * 1.35 * s) / s
func _naast() -> int: return 2 if Hoofd.boek else 3

func ligt() -> Dictionary:
	return {"gh": vak["heen"].count("g"), "gt": vak["terug"].count("g"), "kh": vak["heen"].count("k"), "kt": vak["terug"].count("k")}

func zet_ligt(l: Dictionary) -> void:
	for v: String in vak:
		vak[v] = []
		for s: String in ["g", "k"]: for i: int in l[s + v[0]]: vak[v].append(s)
	_nieuw()

func _nieuw() -> void:
	klaar.disabled = not open or vak["heen"].is_empty() and vak["terug"].is_empty()
	queue_redraw()

func zet_open(ja: bool) -> void:
	open = ja
	_sleep = {}
	if ja: uit = 0
	_nieuw()

func vol() -> bool: return vak["heen"].size() + vak["terug"].size() >= Regels.ZES

## Waar stok i in een vak ligt: het vlak om te tikken, en het midden van de tekening (een grote steekt anders over de rand).
func _cel(v: String, i: int) -> Rect2:
	var r: Rect2 = _r[v]
	var n := _naast()
	var m := Vector2((r.size.x - 8.0) / n, 58.0 if n == 3 else (r.size.y - 38.0) / 3.0)
	return Rect2(r.position + Vector2(4.0 + (i % n) * m.x, 30.0 + (i / n) * m.y), m)

func _ligt_op(v: String, i: int) -> Vector2:
	var r: Rect2 = _r[v]
	if Hoofd.boek: return Vector2(r.position.x + r.size.x * (0.27 + 0.46 * (i % 2)), _cel(v, i).get_center().y)
	return Vector2(r.position.x + 35.0 + (i % 3) * (r.size.x - 70.0) * 0.5, _cel(v, i).get_center().y)

func vlakken() -> Dictionary:
	if not open: return {}
	var u := {"groot": _r["groot"], "klein": _r["klein"], "heen": _r["heen"], "terug": _r["terug"]}
	var n := 0
	for v: String in ["heen", "terug"]:
		for i in vak[v].size():
			n += 1
			u["stok%d" % n] = _cel(v, i)
	return u

## De naam van een stok van deze soort ("gh"), om hem weg te tikken.
func naam_van(k: String) -> String:
	var v := "heen" if k[1] == "h" else "terug"
	return "stok%d" % (vak[v].rfind(k[0]) + 1 + (vak["heen"].size() if v == "terug" else 0))

func _onder(p: Vector2, ruim := 0.0) -> String:
	for n: String in ["groot", "klein", "heen", "terug"]: if (_r[n] as Rect2).grow(ruim).has_point(p): return n
	return ""

func _gui_input(e: InputEvent) -> void:
	if not open: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _pak(e.position)
		elif not _sleep.is_empty(): _los(e.position)
	elif e is InputEventMouseMotion and not _sleep.is_empty():
		_sleep["nu"] = e.position
		queue_redraw()

func _pak(p: Vector2) -> void:
	hand = false
	_vlieg = {}
	var waar := _onder(p, 6.0)
	if waar in ["groot", "klein"]:
		if vol():
			_wip = 1.0
			Geluid.speel("oei")
			past_niet.emit()
		else: _sleep = {"s": waar[0], "uit": "", "nr": -1, "van": p, "nu": p}
	elif waar != "":
		aan = waar
		for i in vak[waar].size(): if _cel(waar, i).has_point(p): _sleep = {"s": vak[waar][i], "uit": waar, "nr": i, "van": p, "nu": p}
		Geluid.speel("tik")
	queue_redraw()

func _los(p: Vector2) -> void:
	var s := _sleep
	_sleep = {}
	var tik := (s["van"] as Vector2).distance_to(p) < 14.0
	if s["uit"] != "": vak[s["uit"]].remove_at(s["nr"])
	if tik and s["uit"] == "": leg_neer(s["s"], aan)
	else:
		var waar := "" if tik else "heen" if (_r["heen"] as Rect2).grow(12.0).has_point(p) else "terug" if (_r["terug"] as Rect2).grow(12.0).has_point(p) else ""
		if waar != "": vak[waar].append(s["s"])
		Geluid.speel("klop" if waar != "" else "schuif", -6.0)
	_nieuw()
	veranderd.emit()

## Legt een stok neer die er zelf heen vliegt.
func leg_neer(s: String, v: String) -> void:
	vak[v].append(s)
	_vlieg = {} if Hoofd.rust else {"s": s, "van": (_r["groot" if s == "g" else "klein"] as Rect2).get_center(), "vak": v, "t": 0.0}
	Geluid.speel("klop", -6.0)
	_nieuw()

func haal_weg(k: String) -> void:
	var v := "heen" if k[1] == "h" else "terug"
	vak[v].remove_at(vak[v].rfind(k[0]))
	_nieuw()

## Waar de stok die nu wegvliegt lag; daarna is die plek leeg.
func laat_los(k: String) -> Vector2:
	uit += 1
	var v := "heen" if k[1] == "h" else "terug"
	var i: int = vak[v].rfind(k[0])
	haal_weg(k)
	return _ligt_op(v, i)

func _process(delta: float) -> void:
	_t += delta
	if not _vlieg.is_empty():
		_vlieg["t"] += delta * 5.0
		if _vlieg["t"] >= 1.0: _vlieg = {}
		queue_redraw()
	if _wip > 0.0:
		_wip = maxf(0.0, _wip - delta * 3.0)
		queue_redraw()
	if hand and open: queue_redraw()

# ------------------------------------------------------------------ tekenen

## Een plaat van de stokken in de pixels van de knoppen.
func _pl(naam: String, midden: Vector2, px := _maat()) -> void:
	var q := Platen.plaat("stokken", naam)
	if q != null: draw_texture_rect_region(q.tex.atlas, Rect2(midden + q.schuif * px, q.tex.region.size * px), q.tex.region)

func _stok(s: String, v: String, midden: Vector2) -> void:
	_pl("%s/%d" % ["groot" if s == "g" else "klein", 3 if v == "heen" else 1], midden)

func _tekst(t: String, r: Rect2, maat: int, y: float) -> void:
	draw_string(Stijl.LEES, Vector2(r.position.x, r.position.y + y), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, maat, Stijl.INKT)

func _draw() -> void:
	if Hoofd.boek: PixelVak.maak(HOUT, Stijl.RAND, Vector2.ZERO, 2, 4).draw(get_canvas_item(), Rect2(Vector2.ZERO, size))      # een plank op het papier
	else: draw_rect(Rect2(Vector2.ZERO, size), HOUT)
	var in_ := 2.0 * PX if Hoofd.boek else 0.0
	for y in range(40, int(size.y), 76): draw_rect(Rect2(in_, y, size.x - 2.0 * in_, PX), NERF)
	if not Hoofd.boek: draw_rect(Rect2(0.0, 0.0, size.x, PX * 2.0), Stijl.RAND)
	if brief > 0:
		var r: Rect2 = _r["brief"]
		PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 2, 3).draw(get_canvas_item(), r)
		draw_line(r.position + Vector2(5, 5), r.position + Vector2(20, 16), Color(Stijl.RAND, 0.35), PX)
		draw_line(Vector2(r.end.x - 5, r.position.y + 5), Vector2(r.end.x - 20, r.position.y + 16), Color(Stijl.RAND, 0.35), PX)
		_tekst(str(brief), r, 40, 43.0)
	_riem()
	for v: String in ["terug", "heen"]: _vak(v)
	for s: String in ["groot", "klein"]: _stapel(s)
	if not _vlieg.is_empty(): _stok(_vlieg["s"], _vlieg["vak"], (_vlieg["van"] as Vector2).lerp(_ligt_op(_vlieg["vak"], vak[_vlieg["vak"]].size() - 1), _vlieg["t"]))
	if not _sleep.is_empty(): _stok(_sleep["s"], "terug" if _onder(_sleep["nu"], 12.0) == "terug" else "heen", _sleep["nu"] - Vector2(0, 14))
	if hand and open:
		var f := fposmod(_t, 2.6) / 1.6
		if f < 1.15:
			var p := (_r["groot"] as Rect2).get_center().lerp(_ligt_op("heen", 0), smoothstep(0.15, 0.9, f))
			_stok("g", "heen", p)
			var q := Platen.plaat("gemeen", "klein/hand")
			draw_texture_rect_region(q.tex.atlas, Rect2(p, q.tex.region.size * PX * 1.5), q.tex.region)

## Zes lussen: zoveel stokken past er in zijn bek.
func _riem() -> void:
	var r: Rect2 = _r["riem"]
	r = Rect2(r.get_center().x - minf(r.size.x, 150.0) * 0.5, r.position.y, minf(r.size.x, 150.0), r.size.y)
	r.position.x += sin(_wip * 20.0) * 4.0 * _wip
	var n: int = vak["heen"].size() + vak["terug"].size() + uit
	draw_rect(Rect2(r.position.x, r.position.y + 11.0, r.size.x, 8.0), Color("a9744c"))
	draw_rect(Rect2(r.position.x, r.position.y + 11.0, r.size.x, PX), Color("c99368"))
	for i in Regels.ZES:
		var x := r.position.x + (i + 0.5) * r.size.x / Regels.ZES
		if i < n: draw_rect(Rect2(x - 3.0, r.position.y, 6.0, 30.0), Color("d0a87a"))
		draw_rect(Rect2(x - 5.0, r.position.y + 8.0, 10.0, 14.0), Color("8a5c3a"), i < n, -1.0 if i < n else PX)

func _vak(v: String) -> void:
	var r: Rect2 = _r[v]
	PixelVak.maak(VAK if v != aan or not open else Stijl.GEEL.lerp(VAK, 0.35), Stijl.RAND, Vector2.ZERO, 0, 3).draw(get_canvas_item(), r)
	_tekst(v, r, 22, 25.0)
	var kant := 1.0 if v == "heen" else -1.0
	var m := Vector2(r.get_center().x + kant * 54.0, r.position.y + 18.0)
	for i in 6: draw_rect(Rect2(m.x + kant * i * 2.0 * PX - (0.0 if kant > 0.0 else 2.0 * PX), m.y - (6 - i) * PX, 2.0 * PX, (6 - i) * 2.0 * PX), Stijl.INKT)
	for i in vak[v].size():
		if not _vlieg.is_empty() and _vlieg["vak"] == v and i == vak[v].size() - 1 or _sleep.get("uit", "") == v and _sleep["nr"] == i: continue
		_stok(vak[v][i], v, _ligt_op(v, i))

func _stapel(s: String) -> void:
	var r: Rect2 = _r[s]
	PixelVak.maak(NERF if not vol() else HOUT, Stijl.RAND.lerp(HOUT, 0.3), Vector2.ZERO, 0, 3).draw(get_canvas_item(), r)
	var m := Vector2(r.get_center().x, r.position.y + (42.0 if not Hoofd.boek else roundf(r.size.y * 0.5) - 1.0))
	if not vol(): for q: Array in ([[0, 0], [-7, -10], [8, -20]] if s == "groot" else [[-19, 0], [16, 0], [-2, -11], [22, -13], [-24, -13]]): _pl(s + "/0", m + Vector2(q[0], q[1]) * _maat() / PX)
	_tekst(["1 deur", "10 deuren"][int(s == "groot")], r, 22, r.size.y - 9.0)                   # hoe ver hij gaat staat er altijd
