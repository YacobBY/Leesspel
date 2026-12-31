# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het slot van aflevering 2 tot en met 5: de foto van Komma over het hele scherm, met iets wat valt (blad in jouw kleur, sneeuw, bloesem), en eronder de bladzij
## van het plakboek, zin voor zin, met je lintjes en wat er aan je vlieger komt.
##   begin({"aflevering": "aflevering2", "tekst": [[id, tekst], ...], "lintjes": 7})
## Na het laatste verhaal van het jaar komt er nog een blad achteraan (ui/slotblad.gd): de knop `omslaan`.
## In het boek ligt de foto groot op de linkerbladzij, met de lintjes eronder, en staat rechts wat erbij hoort.
## Knoppen: lees (de bladzij voorlezen), volgende (naar de titel, waar het volgende verhaal klaarstaat), rond (rondlopen in het dal), titel.

var _blad: Bladzij
var _onder := VBoxContainer.new()
var _regel := Control.new()
var _kop := Label.new()
var _streep := ColorRect.new()
var _lintjes := 0
var _val := _Val.new()
var _g := {}
var _regels: Array[Label] = []           ## in het boek: de zinnen, rechts
var _om := false                         ## het laatste blad ligt er al
var _nog_eens := false                   ## er wordt alleen opnieuw neergelegd: het toestel is gedraaid

func bladzij() -> String: return "heel"

func begin(g: Dictionary) -> void:
	_g = g
	Geluid.muziek("feest")
	Hoofd.nu.gedraaid.connect(_leg_opnieuw)
	_bouw(g)

func _leg_opnieuw() -> void:
	for k in get_children():
		remove_child(k)
		k.queue_free()
	_onder = VBoxContainer.new()
	_regel = Control.new()
	_kop = Label.new()
	_streep = ColorRect.new()
	_val = _Val.new()
	_regels.clear()
	_nog_eens = true
	var om := _om
	_om = false
	_bouw(_g)
	if om: _sla_om()

func _bouw(g: Dictionary) -> void:
	if Hoofd.boek:
		_bouw_boek(g)
		return
	var f := ColorRect.new()
	f.color = Stijl.ROOM
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(f)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := veilig()
	_lintjes = int(g.get("lintjes", 0))
	var afl := str(g.get("aflevering", ""))
	var tekst: Array = g.get("tekst", [])
	var kop := _kop
	kop.theme_type_variation = "Kop"
	kop.add_theme_font_size_override("font_size", 20)
	kop.text = str(tekst[0][-1]) if not tekst.is_empty() else "Zo ging het."
	kop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kop.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kop.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var knoppen := 126.0
	var zij := 16.0 if not ruim() else roundf((size.x - vel()) * 0.5)
	_blad = Bladzij.schermbreed(afl, size.x, v.end.y - knoppen - 38.0, 48.0)      # de foto loopt door tot boven aan het scherm, ook achter de klok van de telefoon
	add_child(_blad)
	var naar := Vector2.ZERO
	var onder := _blad.onder_foto()
	_streep.color = Stijl.RAND
	_streep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_streep.position = Vector2(0.0, onder)
	_streep.size = Vector2(size.x, 2.0 * PixelVak.PX)
	_streep.visible = not _blad.los
	add_child(_streep)
	_val.zet(Vector2(size.x, onder), _blad._pixel)
	add_child(_val)
	kop.position = Vector2(16.0, onder + 8.0)
	kop.size = Vector2(size.x - 32.0, 38.0)
	add_child(kop)
	_regel.position = Vector2(16.0, _blad.size.y + (v.end.y - knoppen - _blad.size.y - 36.0) * 0.5)
	_regel.size = Vector2(size.x - 32.0, 36.0)
	_regel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_regel.draw.connect(_teken_lintjes)
	add_child(_regel)
	_maak_knoppen(afl, Rect2(zij, v.end.y - knoppen, size.x - 2.0 * zij, knoppen - 10.0))
	if Hoofd.rust or _nog_eens: return
	_blad.toon(0)
	_blad.position = naar - Vector2(0.0, onder)             # de foto zakt van boven het scherm in
	var t := create_tween()
	t.tween_property(_blad, "position", naar, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: Geluid.speel("papier"))
	for i in _blad.zinnen.size():
		t.tween_interval(0.7)
		t.tween_callback(_blad.toon.bind(i + 1))

## Links de foto met alles wat eraan te zien is, rechts de zinnen en de knoppen.
func _bouw_boek(g: Dictionary) -> void:
	var l := Hoofd.links
	var r := Hoofd.rechts
	_lintjes = int(g.get("lintjes", 0))
	var afl := str(g.get("aflevering", ""))
	var tekst: Array = g.get("tekst", [])
	_blad = Bladzij.alleen_foto(afl, l.size.x - 8.0)
	var naar := (l.position + Vector2(4.0, (l.size.y - _blad.size.y) * 0.42)).round()
	_blad.position = naar
	add_child(_blad)
	_regel.position = Vector2(l.position.x + 24.0, naar.y + _blad.size.y + 20.0)
	_regel.size = Vector2(l.size.x - 48.0, 36.0)
	_regel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_regel.draw.connect(_teken_lintjes)
	add_child(_regel)
	var sier := Control.new()
	sier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sier.position = Vector2(l.get_center().x, naar.y - 40.0)
	sier.draw.connect(func() -> void: Boek.ornament(sier, Vector2.ZERO, 44))
	add_child(sier)
	_val.position = l.position
	_val.zet(l.size, _blad._pixel)
	add_child(_val)
	var breed := minf(r.size.x - 48.0, 400.0)
	var x := r.position.x + roundf((r.size.x - breed) * 0.5) + 4.0
	_kop.text = str(tekst[0][-1]) if not tekst.is_empty() else "Zo ging het."
	_kop.theme_type_variation = "Kop"
	_kop.add_theme_font_size_override("font_size", 26)
	_kop.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var maat := 24
	var hoog := Stijl.KNOP.get_multiline_string_size(_kop.text, HORIZONTAL_ALIGNMENT_CENTER, breed, 26).y
	var hoogtes := _blad.zinnen.map(func(z: Dictionary) -> float: return ceilf(Stijl.LEES.get_multiline_string_size(z["tekst"], HORIZONTAL_ALIGNMENT_LEFT, breed, maat).y))
	var alles: float = hoogtes.reduce(func(a: float, b: float) -> float: return a + b + 14.0, hoog + 14.0)
	var y := roundf(maxf(28.0, (r.size.y - 136.0 - alles) * 0.42))
	_kop.position = Vector2(x, y)
	_kop.size = Vector2(breed, hoog)
	add_child(_kop)
	y += hoog + 28.0
	for i in _blad.zinnen.size():
		var z := Label.new()
		z.text = _blad.zinnen[i]["tekst"]
		z.add_theme_font_size_override("font_size", maat)
		z.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		z.custom_minimum_size.x = breed
		z.size = Vector2(breed, hoogtes[i])
		z.position = Vector2(x, y)
		z.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(z)
		_regels.append(z)
		y += hoogtes[i] + 14.0
	_maak_knoppen(afl, Rect2(r.position.x + 18.0, r.size.y - 134.0, r.size.x - 34.0, 120.0))
	if Hoofd.rust or _nog_eens: return
	for z in _regels: z.modulate.a = 0.0
	_blad.position = naar - Vector2(0.0, naar.y + _blad.size.y + 20.0)
	var t := create_tween()
	t.tween_property(_blad, "position", naar, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: Geluid.speel("papier"))
	for z in _regels:
		t.tween_interval(0.5)
		t.tween_property(z, "modulate:a", 1.0, 0.2)

func _maak_knoppen(afl: String, waar: Rect2) -> void:
	_onder.add_theme_constant_override("separation", 8)
	_onder.position = waar.position
	_onder.size = waar.size
	_onder.alignment = BoxContainer.ALIGNMENT_END
	add_child(_onder)
	var meer: bool = Dal.lijst().get("laatste", {}).get("afl", "") == afl and not Dal.laatste().is_empty()
	for rij: Array in [[["omslaan", "Nog een bladzij", ""] if meer else ["volgende", "Andere verhalen", ""]], [["lees", "Ik lees voor", "Zacht"], ["rond", "Rondlopen", "Zacht"], ["titel", "Klaar", "Zacht"]]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		_onder.add_child(h)
		for q: Array in rij:
			var k := Button.new()
			k.name = q[0]
			k.text = q[1]
			k.theme_type_variation = q[2]
			k.custom_minimum_size.y = 52.0
			if q[2] != "":
				k.add_theme_font_size_override("font_size", 16)
				for w: String in ["normal", "hover", "pressed", "focus"]:              # drie naast elkaar op 360 breed
					k.add_theme_stylebox_override(w, PixelVak.maak(Stijl.PAPIER if w != "pressed" else Stijl.PAPIER.lerp(Stijl.RAND, 0.14), Stijl.RAND, Vector2(6, 8), 3 if w != "pressed" else 0))
			k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			k.pressed.connect(func() -> void: _op_knop(k.name))
			h.add_child(k)

func _exit_tree() -> void:
	Geluid.muziek("vanzelf")

## Een strik voor elk lintje, en wat er aan de staart van de vlieger hangt.
func _teken_lintjes() -> void:
	var staart: Array = Staat.boek["staart"] if Staat.boek.get("staart") is Array else []
	var alles := range(_lintjes).map(func(i: int) -> String: return "strik/%d" % (i % 6)) + staart.map(func(s: String) -> String: return "staart/" + s)
	if alles.is_empty(): return
	var stap := minf(30.0, _regel.size.x / alles.size())
	var x := (_regel.size.x - stap * (alles.size() - 1)) * 0.5
	_regel.draw_line(Vector2(x - 12.0, 16.0), Vector2(x + stap * (alles.size() - 1) + 12.0, 16.0), Stijl.RAND, PixelVak.PX)
	for i in alles.size(): if not Paneel.teken(_regel, alles[i], Vector2(x + i * stap, 16.0)): _regel.draw_circle(Vector2(x + i * stap, 16.0), 6.0, Stijl.ROZE)

func _op_knop(wat: String) -> void:
	Geluid.speel("tik")
	match wat:
		"omslaan": _sla_om()
		"lees":
			var regels := _blad.zinnen.map(func(z: Dictionary) -> Array: return [z["id"], z["tekst"]])
			_kop.modulate.a = 0.0                                # de brief ligt hoger dan de bladzij, met de knoppen precies waar deze regel staat
			for i in range(0, regels.size(), 4):                 # meer past er niet op een brief
				if (await Hoofd.nu.vraag("leesding", {"soort": "brief", "titel": "", "regels": regels.slice(i, i + 4), "stil": i > 0})).is_empty(): break
			_kop.modulate.a = 1.0
		"volgende": Hoofd.nu.kies()
		"rond": Hoofd.nu.begin_verhaal()
		"titel":
			Hoofd.nu.stop_verhaal()
			Hoofd.nu.ga("titel")

## De laatste bladzij van het boek schuift erover.
func _sla_om() -> void:
	_om = true
	var s := Slotblad.maak(minf(size.x - 24.0, vel(344.0)) if not Hoofd.boek else minf(Hoofd.rechts.size.x - 28.0, 408.0))
	add_child(s)
	move_child(s, _onder.get_index())
	var naar := Vector2(roundf((size.x - s.size.x) * 0.5), veilig().position.y + maxf(8.0, (_onder.position.y - veilig().position.y - s.size.y) * 0.4))
	s.position = naar
	if Hoofd.boek:                                          # de foto blijft links liggen
		var r := Hoofd.rechts
		naar = Vector2(roundf(r.position.x + (r.size.x - s.size.x) * 0.5) + 3.0, roundf(maxf(8.0, (r.size.y - 134.0 - s.size.y) * 0.45)))
		s.position = naar
		for z in _regels: z.hide()
	else:
		_blad.hide()
		_val.hide()
		_regel.hide()
	_kop.hide()
	_streep.hide()
	_blad.zinnen = s.zinnen                                 # `Ik lees voor` leest nu dit blad
	var k: Button = find_child("omslaan", true, false)
	k.name = "volgende"
	k.text = "Andere verhalen"
	Geluid.speel("blad")
	if Hoofd.rust or _nog_eens: return
	s.position.x = size.x if not Hoofd.boek else Hoofd.rechts.end.x
	create_tween().tween_property(s, "position", naar, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func terug() -> bool:
	_op_knop("titel")
	return true

func stand() -> Dictionary:
	return {"bladzij": _blad.stand() if _blad != null else {}, "lintjes": _lintjes}

## Wat er voor de foto langs valt: blad in de kleur die het kind koos, sneeuw, of bloesem. In de zomer niets.
class _Val extends Control:
	const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")
	const VORM := {"blad": [[".aab.", "aabbc", ".bcc."], ["..ab", ".abc", "abc.", "c..."], [".a.", "abc", ".c."]], "sneeuw": [["aa", "aa"], ["a"], [".a.", "aba", ".a."]], "bloesem": [[".a", "ab"], ["ab", ".b"], ["aa"]]}
	var _pixel := 2.0
	var _wat := ""
	var _kleur: Array[Color] = []
	var _t := 0.0
	var _vlok: Platen.Plaat           ## een deel van de sneeuw is de vlok die het kind zelf maakte (aflevering 3)
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func zet(maat: Vector2, pixel: float) -> void:
		size = maat
		_pixel = pixel
		_wat = {"herfst": "blad", "winter": "sneeuw", "lente": "bloesem"}.get(Platen.jaar, "")
		var rij: Array = Avondlicht.RIJ.get(Dal.waarde("kleur"), Avondlicht.RIJ["goud"]) if _wat == "blad" else ["ffffff", "e4ecfa", "d3def2"] if _wat == "sneeuw" else Avondlicht.RIJ["roze"]
		for i in 3: _kleur.append(Color(str(rij[i + (1 if _wat == "blad" else 0)])))
		var mijn := "jouwvlokje_" + Dal.waarde("vlok")
		if _wat == "sneeuw" and Dal.gekozen("vlok") and Platen.heeft("dal3", mijn): _vlok = Platen.plaat("dal3", mijn)
	func _process(delta: float) -> void:
		if _wat == "" or Hoofd.rust: return
		_t += delta
		queue_redraw()
	func _draw() -> void:
		if _wat == "": return
		for i in 16:
			var h := fmod(i * 0.618, 1.0)
			var s := 24.0 + 16.0 * fmod(i * 0.37, 1.0)                 # elk op zijn eigen tempo, heen en weer
			var y := fposmod(_t * s + h * (size.y + 60.0) * 3.0, size.y + 40.0) - 20.0
			var x := fposmod(i * 0.73, 1.0) * size.x + sin(_t * 1.1 + i * 2.0) * 16.0
			var vorm: Array = VORM[_wat][(i + int(_t * 1.6 + h * 3.0)) % 3]
			var hier := (Vector2(x, y) / _pixel).round()
			if _vlok != null and i % 4 == 0:
				draw_texture_rect(_vlok.tex, Rect2(hier * _pixel, _vlok.maat() * _pixel), false)
				continue
			for r in vorm.size(): for k in vorm[r].length(): if vorm[r][k] != ".": draw_rect(Rect2((hier + Vector2(k, r)) * _pixel, Vector2(_pixel, _pixel)), _kleur[{"a": 0, "b": 1, "c": 2}[vorm[r][k]]])
