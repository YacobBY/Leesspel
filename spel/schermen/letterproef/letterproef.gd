# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een kaal scherm om het letters tekenen te voelen, zonder verhaal: `speel.js --doe 'ga letterproef {"letters": "rtoe"}'`. Boven hangt een bord waar een
## letter van weg is; onder schrijf je hem. Voor de bouwer ook een voorbeeld van hoe TekenVlak gebruikt wordt.
##   {"letters": "rtoe", "hoe": "over" | "stip" | "hoofd", "stijl": "hout" | "nacht", "getal": 42}      alles mag weg

const WOORD := {"r": "markt", "t": "station", "o": "molen", "e": "bel", "s": "bus", "a": "haven", "b": "brug", "d": "dal", "g": "berg", "k": "kaas", "m": "moeras", "p": "put", "i": "dit", "n": "trein"}
const HOE := {"over": "Letter", "stip": "Stip", "hoofd": "Leeg"}
const BORD := 92.0

var _letters := "rtoesabdgkmpinfhjlcquvwxyzABDEGKMRST"
var _nr := 0
var _hoe := "over"
var _wil := -1                          ## >= 0: we vragen een getal
var _keer := 0
var _vlak := TekenVlak.new()
var _knoppen := HBoxContainer.new()
var _gat := Rect2()                     ## waar de letter op het bord hoort
var _staat := false
var _las := ""

func begin(g: Dictionary) -> void:
	_letters = str(g.get("letters", _letters))
	_hoe = str(g.get("hoe", _hoe))
	_wil = int(g.get("getal", -1))
	_vlak.stijl = str(g.get("stijl", "hout"))
	add_child(_vlak)
	add_child(_knoppen)
	_knoppen.alignment = BoxContainer.ALIGNMENT_CENTER
	for k: Array in [["hoe", ""], ["voor", "Voor"], ["getal", "42"], ["stijl", "Nacht"], ["door", ">"]]:
		var b := Button.new()
		b.name = k[0]
		b.text = k[1]
		b.theme_type_variation = "Zacht"
		b.pressed.connect(_op.bind(k[0]))
		_knoppen.add_child(b)
	resized.connect(_leg)
	_leg()
	_ronde()

func _op(wat: String) -> void:
	match wat:
		"hoe":
			_hoe = {"over": "stip", "stip": "hoofd", "hoofd": "over"}[_hoe]
			_wil = -1
		"voor":
			_vlak.doe_voor()
			return
		"getal": _wil = randi_range(3, 99)
		"stijl": _vlak.stijl = "nacht" if _vlak.stijl == "hout" else "hout"
		"door":
			_nr += 1
			_wil = -1
	_ronde()

func _leg() -> void:
	var v := veilig()
	var breed := minf(v.size.x - 20.0, 440.0)
	_knoppen.size = Vector2(v.size.x, 44)
	_knoppen.position = Vector2(v.position.x, v.end.y - 52.0)
	var boven := v.position.y + 12.0 + BORD + 12.0
	var hoog := minf(_knoppen.position.y - 10.0 - boven, 440.0)
	_vlak.size = Vector2(breed, hoog)
	_vlak.position = Vector2(v.get_center().x - breed * 0.5, boven + maxf(0.0, (_knoppen.position.y - 10.0 - boven - hoog) * 0.4))
	queue_redraw()

func letter() -> String: return _letters[_nr % _letters.length()]
func woord() -> String: return str(WOORD.get(letter(), letter()))

func _ronde() -> void:
	_keer += 1
	var keer := _keer
	_staat = false
	_las = ""
	(_knoppen.get_node("hoe") as Button).text = HOE[_hoe]
	(_knoppen.get_node("stijl") as Button).text = "Nacht" if _vlak.stijl == "hout" else "Hout"
	queue_redraw()
	if _wil >= 0: _vlak.vraag_getal(str(_wil).length(), _wil)
	else: _vlak.vraag(letter(), _hoe)
	var u: Dictionary = await _vlak.klaar
	if keer != _keer or not is_inside_tree(): return
	if _wil >= 0:
		_las = str(u["getal"])
		queue_redraw()
	else:
		await _vlak.spring(Rect2(global_position + _gat.position, _gat.size))
		_staat = true
		queue_redraw()
	if not Hoofd.rust: await get_tree().create_timer(1.4).timeout
	else: await get_tree().process_frame
	if keer != _keer or not is_inside_tree(): return
	if _wil >= 0: _wil = -1
	_nr += 1
	_ronde()

func vlakken() -> Dictionary: return _vlak.vlakken(self)
func stand() -> Dictionary: return {"teken": _vlak.stand(), "nr": _nr, "zet": _vlak.zet(), "las": _las}

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.LUCHT)
	draw_rect(Rect2(0, size.y * 0.55, size.x, size.y), Stijl.GROEN)
	var ci := get_canvas_item()
	var b := Rect2(size.x * 0.5 - 150.0, veilig().position.y + 12.0, 300.0, BORD)
	PixelVak._vorm(ci, b, Stijl.RAND, 4)
	PixelVak._vorm(ci, b.grow(-PixelVak.PX * 2), Color("a8713f"), 3)
	PixelVak._vorm(ci, b.grow(-PixelVak.PX * 5), Color("f3dfb8"), 2)
	var f := Stijl.LEES
	var maat := 48
	var lijn := b.position.y + 60.0
	if _wil >= 0:
		var s := "%d + %d = %s" % [_wil - _wil / 3, _wil / 3, _las]
		draw_string(f, Vector2(b.position.x + 34.0, lijn), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Stijl.INKT)
		return
	var w := woord()
	var waar := w.find(letter())
	var x := size.x * 0.5 - f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x * 0.5
	for i in w.length():
		var breed := f.get_string_size(w[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
		if i != waar: draw_string(f, Vector2(x, lijn), w[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)
		else:
			var k := Schrijver.kader(Schrijver.streken(w[i])).grow(TekenVlak.DIK)
			var e := maat / 204.8
			_gat = Rect2(Vector2(x, lijn) + k.position * e, k.size * e)
			if _staat:
				var p := TekenVlak.plaat(w[i], 102.0 * e)
				draw_texture_rect(p, Rect2(((_gat.position - Vector2.ONE * (6.0 * e)) / PixelVak.PX).round() * PixelVak.PX, p.get_size() * PixelVak.PX), false)
			else: PixelVak._vorm(ci, _gat.grow(3.0), Color("cfae79"), 2)
		x += breed
