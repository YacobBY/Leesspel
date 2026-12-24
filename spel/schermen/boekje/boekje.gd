# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het boekje dat uit de tas komt: het windlied, de sporen, wat nu, en de lintjes. Je bladert met de vlaggetjes boven aan de bladzijden,
## of door met je vinger te vegen. Een gevonden regel van het lied kun je er nog eens voorlezen.
##   begin({"blad": "lied" | "sporen" | "watnu" | "lintjes" | "jaar"})   klaar({})
## Het tabje `jaar` is het plakboek (jaar.gd): een bladzij per verhaal. Het komt erbij als er een verhaal uit is, en in elke latere aflevering. Die heeft alleen
## tabjes waar iets op staat: zonder lied geen lied.
## Knoppen: tab_lied, tab_sporen, tab_watnu, tab_lintjes, dicht, regel1 .. regel3 (alleen de gevonden regels). Een tik naast het boekje
## doet het ook dicht. Een ander blad van het verhaal zonder deze delen (geen lied, geen sporen) laat die bladzijde gewoon leeg.

const PX := PixelVak.PX
const Jaar := preload("res://schermen/boekje/jaar.gd")
const VIER := ["lied", "sporen", "watnu", "lintjes"]
## De naam van het tabje, van het kopje en in de atlas, en wat er boven de bladzijde staat.
const HOE := {"lied": ["lied", "Het windlied"], "sporen": ["sporen", "Sporen"], "watnu": ["doelen", "Wat nu?"], "lintjes": ["lintjes", "Lintjes"], "jaar": ["jaar", "Ons boek"]}
const MAAT := Vector2(270, 465)      ## het boekje met zijn tabjes, in kunstpixels
const INHOUD := Rect2(28, 48, 220, 358)
const KOPJE := Vector2(30, 412)
const PAPIER := Rect2(20, 41, 236, 408)     ## de bovenste bladzijde, vanaf de ringen
const BLAD := Color("fff8e8")
const SCHADUW := Color("e6d3b8")
const VEEG := 46.0
const DRAAI_S := 0.26

var blad := ""
var bladen: Array = VIER

var _sluier := ColorRect.new()
var _boek := Control.new()           ## alles van het boekje; past het niet, dan wordt dit kleiner
var _kaft := Control.new()
var _pagina := Control.new()
var _slag := Control.new()           ## het blad papier dat omslaat
var _tabs := {}
var _dicht := Button.new()
var _slaat := 0.0                    ## 1 -> 0: hoever het blad nog moet
var _terug_slaan := false
var _druk := Vector2.INF
var _plakboek: Control
var _noten := 0                      ## woorden die hier hardop gelezen zijn: straks draait het molentje aan de tas

func begin(g: Dictionary) -> void:
	_sluier.color = Color(Stijl.INKT, 0.55)
	add_child(_sluier)
	_sluier.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Boek.fond(self, _sluier)
	_sluier.gui_input.connect(func(e: InputEvent) -> void:            # bij het loslaten: gaat het blad al bij het neerkomen weg, dan raakt dezelfde vinger de knop die eronder ligt
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: terug())
	add_child(_boek)
	_boek.size = MAAT * PX
	_boek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bladen = _welke()
	var breed := 60 if bladen.size() < 5 else 48
	for i in bladen.size():
		var t := Tab.new()
		t.name = "tab_" + bladen[i]
		t.icoon = HOE[bladen[i]][0]
		t.position = Vector2(15 + i * breed, 4) * PX
		t.size = Vector2(breed, 40) * PX
		t.pressed.connect(sla_op.bind(bladen[i]))
		_boek.add_child(t)
		_tabs[bladen[i]] = t
	_boek.add_child(_kaft)
	_kaft.position = Vector2(0, 36) * PX
	_kaft.size = (MAAT - Vector2(0, 36)) * PX
	_kaft.draw.connect(_teken_kaft)
	_kaft.gui_input.connect(_op_vinger)
	_boek.add_child(_pagina)
	_pagina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pagina.position = INHOUD.position * PX
	_pagina.size = INHOUD.size * PX
	_dicht.name = "dicht"
	_dicht.theme_type_variation = "Rond"
	_dicht.position = Vector2(214, 410) * PX
	_dicht.size = Vector2(48, 48)
	_dicht.pressed.connect(func() -> void: terug())
	_boek.add_child(_dicht)
	Paneel.pictogram(_dicht, "sluit", "x")
	_boek.add_child(_slag)
	_slag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slag.draw.connect(_teken_slag)
	_slag.hide()
	resized.connect(_leg)
	var eerst := str(g.get("blad", ""))
	blad = eerst if eerst in bladen else str(bladen[0])
	_leg()
	_vul()
	if not Hoofd.rust:                        # het komt uit de tas omhoog, nog een beetje scheef
		_boek.rotation = -0.05
		create_tween().tween_property(_boek, "rotation", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Geluid.speel("papier")

static func _welke() -> Array:
	var afl := Paneel.aflevering()
	var uit := VIER.duplicate()
	if afl != null and afl.formaat() > 1:
		if _lied_van(afl).is_empty(): uit.erase("lied")
		if afl.gegevens.get("sporen", []).is_empty(): uit.erase("sporen")
	if afl != null and afl.formaat() > 1 or not (Staat.boek.get("klaar", {}) as Dictionary).is_empty(): uit.append("jaar")
	return uit

## In het boek: een tik op de plaat ernaast doet het ook dicht.
func naast(e: InputEvent) -> void:
	if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: terug()

func terug() -> bool:
	if is_queued_for_deletion(): return true
	if _noten > 0 and Paneel.nu != null:
		Paneel.nu.draai_molentje(_noten)
		Geluid.wijsje(_noten, str(Platen.plek(Staat.plek).get("gebied", "")))
	klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"bladzijde": blad}.merged(_plakboek.stand() if blad == "jaar" and is_instance_valid(_plakboek) else {})

func _leg() -> void:
	var v := veilig()
	var m := MAAT * PX
	var s := minf(v.size.x / m.x, v.size.y / m.y)
	s = minf(1.0, s) if not ruim() or s < 1.0 else heel(s)
	_boek.scale = Vector2(s, s)
	_boek.pivot_offset = Vector2(m.x * 0.5, m.y)
	_boek.position = v.position + Vector2((v.size.x - m.x) * 0.5, v.size.y * 0.5 - m.y * (1.0 - s * 0.5)).round()

# ------------------------------------------------------------------ bladeren

func sla_op(naam: String) -> void:
	if naam == blad: return
	_terug_slaan = bladen.find(naam) < bladen.find(blad)
	blad = naam
	_vul()
	Geluid.speel("blad")
	if Hoofd.rust: return
	_slaat = 1.0
	_slag.show()
	_slag.queue_redraw()

func _process(delta: float) -> void:
	if _slaat <= 0.0: return
	_slaat = maxf(0.0, _slaat - delta / DRAAI_S)
	_slag.visible = _slaat > 0.0
	_slag.queue_redraw()

func _op_vinger(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	if e.pressed: _druk = e.position
	elif _druk != Vector2.INF:
		var d: Vector2 = e.position - _druk
		_druk = Vector2.INF
		if absf(d.x) < VEEG or absf(d.x) < absf(d.y): return
		var i := bladen.find(blad) + (1 if d.x < 0.0 else -1)
		if i >= 0 and i < bladen.size(): sla_op(bladen[i])

func _vul() -> void:
	for naam: String in _tabs: _tabs[naam].aan = naam == blad
	_boek.move_child(_tabs[blad], _kaft.get_index())                    # de open tab ligt op het papier, de andere erachter
	for naam: String in _tabs: if naam != blad: _boek.move_child(_tabs[naam], 0)
	_kaft.queue_redraw()
	for k in _pagina.get_children():
		_pagina.remove_child(k)
		k.queue_free()
	var afl := Paneel.aflevering()
	if blad == "jaar":
		_plakboek = Jaar.new()
		_plakboek.size = _pagina.size
		_plakboek.voorlezen.connect(_lees_bladzij)
		_pagina.add_child(_plakboek)
		return
	var kop := _label(_kop(afl), 0.0, _pagina.size.x, "Kop")
	kop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kop.add_theme_font_size_override("font_size", 26)
	if afl == null: return
	match blad:
		"lied": _lied(afl)
		"sporen": _sporen(afl)
		"watnu": _watnu(afl)
		"lintjes": _lintjes(afl)

func _kop(afl: Aflevering) -> String:
	if blad == "lied" and afl != null: return str(_lied_van(afl).get("titel", HOE[blad][1]))
	return HOE[blad][1]

func _label(tekst: String, y: float, breed: float, soort := "Dier", x := 0.0) -> Label:
	var l := Label.new()
	l.theme_type_variation = soort
	l.text = tekst
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pagina.add_child(l)
	l.size = Vector2(breed, 0.0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART      # pas als de breedte er is; anders rekent hij met een letter per regel
	l.set_size.call_deferred(Vector2(breed, 0.0))
	l.position = Vector2(x, y)
	return l

static func _hoog(tekst: String, breed: float, maat: int) -> float:
	return ceilf(Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, breed, maat).y)

# ------------------------------------------------------------------ het lied

static func _lied_van(afl: Aflevering) -> Dictionary:
	var dingen: Dictionary = afl.gegevens.get("leesdingen", {})
	for id: String in dingen: if dingen[id].get("soort", "") == "lied": return dingen[id]
	return {}

func _lied(afl: Aflevering) -> void:
	var regels: Array = _lied_van(afl).get("regels", [])
	var y := 54.0
	var b := _pagina.size.x
	var ruimte := (_pagina.size.y - y) / maxf(1.0, regels.size())
	for i in regels.size():
		var tekst := str(regels[i][1])
		var s := Strook.new()
		s.name = "regel%d" % (i + 1)
		s.tekst = tekst
		s.nr = i
		var vlaggen: Array = afl.gegevens.get("lied", [])
		s.disabled = not Staat.heeft(str(vlaggen[i]["vlag"]) if i < vlaggen.size() else "regel%d" % (i + 1))
		s.size = Vector2(b, Strook.hoogte(tekst, b))
		s.position = Vector2(0.0, y)
		s.pressed.connect(_lees_nog_eens.bind(i, regels[i], s))
		_pagina.add_child(s)
		y += maxf(s.size.y + 14.0, minf(ruimte, s.size.y + 34.0))

## De regel ligt weer even op zijn eigen blad; het kind leest hem nog eens voor.
func _lees_nog_eens(i: int, regel: Array, s: Control) -> void:
	var u := await Hoofd.nu.vraag("leesding", {"id": "boekje_regel%d" % (i + 1), "soort": "lied", "titel": _kop(Paneel.aflevering()), "regels": [regel]})
	if not is_instance_valid(s) or (u.get("hoe", []) as Array).is_empty(): return
	s.set("blij", 1.0)
	if u["hoe"][0] == "gelezen": _noten = str(regel[1]).count(" ") + 1

## Een bladzij van het plakboek nog eens hardop.
func _lees_bladzij(zinnen: Array) -> void:
	var u := await Hoofd.nu.vraag("leesding", {"soort": "brief", "titel": "", "regels": zinnen.map(func(z: Dictionary) -> Array: return [z["id"], z["tekst"]])})
	var hoe: Array = u.get("hoe", [])
	for i in hoe.size(): if hoe[i] == "gelezen": _noten += str(zinnen[i]["tekst"]).split(" ").size()

# ------------------------------------------------------------------ de sporen

func _sporen(afl: Aflevering) -> void:
	var rij := afl.sporen()
	var per := {}
	for s: Dictionary in afl.gegevens.get("sporen", []): per[s["id"]] = str(s["plaat"].get(afl.waarde(s["per"]), ""))
	var y := 54.0
	var vol := rij.size() > 4                         # zoveel sporen passen alleen klein, met de foto's onder elkaar
	var breed := 72.0 if vol else 124.0
	var maat := 17 if vol else Stijl.maat_dier()
	var h := minf(136.0, (_pagina.size.y - y - 6.0) / maxf(1.0, rij.size()))
	for i in rij.size():
		var f := Foto.new()
		f.plaat = per[rij[i]["id"]]
		f.gevonden = str(rij[i]["tekst"]) != ""
		f.nr = i
		f.size = Vector2(breed, h - (8.0 if vol else 12.0))
		f.position = Vector2(0.0 if vol or i % 2 == 0 else _pagina.size.x - breed, y)
		_pagina.add_child(f)
		if f.gevonden:
			var b := _pagina.size.x - breed - 10.0
			var l := _label(str(rij[i]["tekst"]), 0.0, b, "Dier", breed + 10.0 if vol or i % 2 == 0 else 0.0)
			l.add_theme_font_size_override("font_size", maat)
			l.position.y = y + maxf(0.0, (f.size.y - _hoog(l.text, b, maat)) * 0.5)
		y += h
	var oud: Array = Staat.daders(afl.id).filter(func(d: String) -> bool: return not Staat.is_uit() or d != str(Staat.waarde("lot:dader", "")))
	if not oud.is_empty():
		var namen := oud.map(func(d: String) -> String: return str(afl.gegevens.get("figuren", {}).get(d, {}).get("naam", d)))
		var l := _label("Eerder was het %s." % " en ".join(namen), 33.0, _pagina.size.x, "Klein")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

# ------------------------------------------------------------------ wat nu

func _watnu(afl: Aflevering) -> void:
	var y := 54.0
	var b := _pagina.size.x - 34.0
	var rij := afl.doelen()
	var open := rij.filter(func(d: Dictionary) -> bool: return not d["klaar"])
	var klaar_ := rij.filter(func(d: Dictionary) -> bool: return d["klaar"])
	for d: Dictionary in open + klaar_:
		var maat := Stijl.maat_dier() if not d["klaar"] else 18
		var h := _hoog(d["tekst"], b, maat) if d["klaar"] else LeesZin.hoogte(d["tekst"], maat, b)
		if y + h > _pagina.size.y: break
		var r := Doel.new()
		r.tekst = d["tekst"]
		r.klaar = d["klaar"]
		r.maat = maat
		r.size = Vector2(_pagina.size.x, h)
		r.position = Vector2(0.0, y)
		_pagina.add_child(r)
		if not r.klaar: r.leg_zin()
		y += h + (14.0 if not d["klaar"] else 8.0)

# ------------------------------------------------------------------ de lintjes

func _lintjes(afl: Aflevering) -> void:
	var v := Vlieger.new()
	v.size = Vector2(_pagina.size.x, _pagina.size.y - 44.0)
	v.position = Vector2(0.0, 38.0)
	for q: Dictionary in afl.gegevens.get("verzamel", []):
		if Staat.heeft("lint:" + str(q["plek"])): v.lintjes.append(str(q["plek"]))
	var alles: bool = v.lintjes.size() >= afl.gegevens.get("verzamel", []).size()
	v.meer = not alles
	v.staart.assign(Staat.boek["staart"] if Staat.boek.get("staart") is Array else [])
	_pagina.add_child(v)
	var zin := "Overal hangt een lintje." if v.lintjes.is_empty() else "Dit zijn alle lintjes!" if alles else "Er zijn nog meer lintjes."
	var l := _label(zin, _pagina.size.y + 14.0, _pagina.size.x - 60.0)
	l.add_theme_font_size_override("font_size", 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

# ------------------------------------------------------------------ tekenen

func _teken_kaft() -> void:
	_plak(_kaft, "blad", Vector2(0, -36))
	if blad not in ["lintjes", "jaar"]: _plak(_kaft, "kopje/" + HOE[blad][0], KOPJE - Vector2(0, 36))

static func _plak(doek: CanvasItem, naam: String, px: Vector2) -> void:
	var q := Platen.plaat("boekje", naam)
	if q != null: doek.draw_texture_rect(q.tex, Rect2((px + q.schuif) * PX, q.maat() * PX), false)

## Het omslaande blad: een lege bladzijde waarvan de rand naar de ringen toe schuift.
func _teken_slag() -> void:
	var deel := _slaat if not _terug_slaan else 1.0 - _slaat
	deel = roundf(deel * 12.0) / 12.0
	var p := Rect2(PAPIER.position * PX, PAPIER.size * PX)
	var x := roundf((p.position.x + p.size.x * deel) / PX) * PX
	var bol := roundf(sin(deel * PI) * 6.0) * PX
	var top := p.position.y - bol
	var h := p.size.y + 2.0 * bol
	var links := p.position.x
	_slag.draw_rect(Rect2(x, p.position.y, minf(26.0, p.end.x - x), p.size.y), Color(Stijl.RAND, 0.16))
	_slag.draw_rect(Rect2(links, top, x - links, h), BLAD)
	_slag.draw_rect(Rect2(maxf(links, x - 14.0 * PX), top, minf(14.0 * PX, x - links), h), SCHADUW)
	_slag.draw_rect(Rect2(maxf(links, x - 5.0 * PX), top, minf(5.0 * PX, x - links), h), Color("fffdf6"))
	_slag.draw_rect(Rect2(x, top, PX, h), Stijl.RAND)

## Een tabje boven aan een bladzijde.
class Tab extends Button:
	var icoon := ""
	var aan := false:
		set(w):
			aan = w
			queue_redraw()

	func _init() -> void:
		for s: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
		focus_mode = Control.FOCUS_NONE
		button_down.connect(queue_redraw)
		button_up.connect(queue_redraw)

	func _draw() -> void:
		var naam := "tab/%s#%d" % [icoon, 1 if aan else 0]
		var eigen := Platen.heeft("boekje", naam)
		var q := Platen.plaat("boekje", naam if eigen else "tab/lied#%d" % (1 if aan else 0))
		if q == null: return
		var y := 2.0 * PX if button_pressed and not aan else 0.0
		if eigen and size.x > 59.0 * PX:
			draw_texture_rect(q.tex, Rect2(Vector2(0.0, y), q.maat() * PX), false)
			return
		var r := q.tex.region                     # vijf tabjes: van elk gaat naast het plaatje een stukje af
		var b := size.x / PX
		for d: Array in [[0.0, 6.0, 0.0], [12.0, b - 12.0, 6.0], [54.0, 6.0, b - 6.0]] if eigen else [[0.0, 6.0, 0.0], [54.0, 6.0, b - 6.0]]:
			draw_texture_rect_region(q.tex.atlas, Rect2(d[2] * PX, y, d[1] * PX, r.size.y * PX), Rect2(r.position + Vector2(d[0], 0), Vector2(d[1], r.size.y)))
		if eigen: return
		for x in int(b - 12.0): draw_texture_rect_region(q.tex.atlas, Rect2((6.0 + x) * PX, y, PX, r.size.y * PX), Rect2(r.position + Vector2(7, 0), Vector2(1, r.size.y)))
		var m := Vector2(size.x * 0.5, y + (22.0 if not aan else 24.0) * PX)      # een kleine foto met plakband
		for k: Array in [[Rect2(-12, -9, 24, 19), Stijl.RAND], [Rect2(-11, -8, 22, 17), Color.WHITE], [Rect2(-9, -6, 18, 11), Stijl.LUCHT], [Rect2(-9, 1, 18, 4), Stijl.GROEN], [Rect2(1, -4, 4, 4), Stijl.GEEL], [Rect2(-5, -11, 10, 4), Stijl.GEEL]]:
			draw_rect(Rect2(m + k[0].position * PX, k[0].size * PX), k[1])

## Een regel van het lied: een strook papier die in het boekje geplakt is. Nog niet gevonden: een rij streepjes.
class Strook extends Button:
	const RUIM := Vector2(12, 12)
	var tekst := ""
	var nr := 0
	var blij := 0.0:
		set(w):
			blij = w
			if w >= 1.0 and not Hoofd.rust: create_tween().tween_property(self, "blij", 0.0, 1.6)
			queue_redraw()

	func _init() -> void:
		for s: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
		focus_mode = Control.FOCUS_NONE
		button_down.connect(queue_redraw)
		button_up.connect(queue_redraw)

	static func hoogte(tekst_: String, breed: float) -> float:
		return maxf(64.0, ceilf(Stijl.LEES.get_multiline_string_size(tekst_, HORIZONTAL_ALIGNMENT_LEFT, breed - 2.0 * RUIM.x - 30.0, Stijl.MAAT_KIND).y) + 2.0 * RUIM.y)

	func _draw() -> void:
		var ci := get_canvas_item()
		var r := Rect2(Vector2(0.0, 2.0 if button_pressed else 0.0), size - Vector2(0.0, 4.0))
		var kleur := Color("fff3c9") if not disabled else Color("f6efe2")
		if not disabled: PixelVak._vorm(ci, Rect2(3, 5, size.x - 3.0, size.y - 5.0), Color(Stijl.RAND, 0.18), 1)
		PixelVak._vorm(ci, r, Stijl.RAND if not disabled else Stijl.RAND.lerp(kleur, 0.6), 1)
		PixelVak._vorm(ci, r.grow(-PX), kleur.lerp(Stijl.GEEL, blij), 0)
		for x: float in [22.0, size.x - 58.0]:   # twee stukjes plakband
			draw_rect(Rect2(x + (nr % 2) * 6.0, r.position.y - 6.0, 36.0, 12.0), Color(Stijl.LUCHT, 0.85))
			draw_rect(Rect2(x + (nr % 2) * 6.0, r.position.y - 6.0, 36.0, PX), Color(1, 1, 1, 0.7))
		var b := size.x - 2.0 * RUIM.x - 30.0
		if disabled:
			_streepjes(b)
			return
		var f := Stijl.LEES
		var h := f.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, b, Stijl.MAAT_KIND).y
		draw_multiline_string(f, Vector2(RUIM.x, r.position.y + (r.size.y - h) * 0.5 + f.get_ascent(Stijl.MAAT_KIND)), tekst, HORIZONTAL_ALIGNMENT_LEFT, b, Stijl.MAAT_KIND, -1, Stijl.INKT)
		var m := Vector2(size.x - 22.0, r.get_center().y)
		if not Paneel.teken(self, "knop/oor", m): Paneel.teken(self, "klein/noot", m)

	## Per woord een streep, zo lang als het woord: je ziet al hoe de regel loopt.
	func _streepjes(b: float) -> void:
		var x := 0.0
		var y := RUIM.y + 24.0
		var regel := Stijl.LEES.get_height(Stijl.MAAT_KIND)
		for w in tekst.split(" "):
			var l := roundf(Stijl.LEES.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, Stijl.MAAT_KIND).x * 0.9 / PX) * PX
			if x > 0.0 and x + l > b:
				x = 0.0
				y += regel
			draw_rect(Rect2(RUIM.x + x, roundf(y / PX) * PX, l, 2.0 * PX), Stijl.RAND.lerp(SCHADUW, 0.45))
			x += l + 9.0
		Paneel.teken(self, "klein/slot", Vector2(size.x - 24.0, size.y * 0.5 - 2.0))

## Een spoor: een ingeplakt plaatje, of een leeg vak dat nog wacht.
class Foto extends Control:
	var plaat := ""
	var gevonden := false
	var nr := 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var ci := get_canvas_item()
		var r := Rect2(Vector2.ZERO, size)
		if not gevonden:
			var k := Stijl.RAND.lerp(SCHADUW, 0.5)
			PixelVak._vorm(ci, r, Color("f6efe2"), 2)
			for y: float in [0.0, size.y - PX]: Paneel.stiksel(self, Vector2(5.0, y), size.x - 6.0, k)
			for x: float in [0.0, size.x - PX]: Paneel.stiksel(self, Vector2(x, 5.0), size.y - 6.0, k, true)
			if not Paneel.teken(self, "vraagteken", size * 0.5, Color(1, 1, 1, 0.55)):
				draw_string(Stijl.KNOP, Vector2(0, size.y * 0.5 + 12.0), "?", HORIZONTAL_ALIGNMENT_CENTER, size.x, 32, k)
			return
		PixelVak._vorm(ci, Rect2(3, 4, size.x - 2.0, size.y - 2.0), Color(Stijl.RAND, 0.2), 1)
		PixelVak._vorm(ci, r, Stijl.RAND, 1)
		PixelVak._vorm(ci, r.grow(-PX), Color.WHITE, 0)
		var q := Paneel.plaat(plaat)
		if q != null:                            # dubbel zo groot: het is een tekening, geen ding in de wereld
			var f := minf(2.0, floorf(minf((size.x - 10.0) / (q.maat().x * PX), (size.y - 10.0) / (q.maat().y * PX)) * 4.0) / 4.0)
			var m := q.maat() * PX * f
			draw_texture_rect(q.tex, Rect2((size - m) * 0.5, m), false)
		draw_rect(Rect2(size.x * 0.5 - 18.0, -6.0, 36.0, 12.0), Color(Stijl.GEEL, 0.9))
		draw_rect(Rect2(size.x * 0.5 - 18.0, -6.0, 36.0, PX), Color(1, 1, 1, 0.6))

## Een doel: een vakje met of zonder vinkje. Klaar is doorgestreept.
class Doel extends Control:
	var tekst := ""
	var klaar := false
	var maat := 22

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## Wat er nog te doen is leest het kind hier alleen: een tik op een woord spelt het, zoals overal.
	func leg_zin() -> void:
		var z := LeesZin.maak(tekst, maat)
		z.position = Vector2(34.0, 0.0)
		z.size = Vector2(size.x - 34.0, size.y)
		add_child(z)
		z.tikbaar = true

	func _draw() -> void:
		var f := Stijl.LEES
		var hoog := f.get_height(maat)
		Paneel.teken(self, "klein/vink" if klaar else "klein/open", Vector2(13.0, hoog * 0.5 + 1.0))
		var kleur := Stijl.INKT if not klaar else Color(Stijl.INKT, 0.6)
		var b := size.x - 34.0
		if not klaar: return
		draw_multiline_string(f, Vector2(34.0, f.get_ascent(maat)), tekst, HORIZONTAL_ALIGNMENT_LEFT, b, maat, -1, kleur)
		var p := TextParagraph.new()
		p.width = b
		p.add_string(tekst, f, maat)
		for i in p.get_line_count(): draw_rect(Rect2(33.0, hoog * (i + 0.56), p.get_line_size(i).x + (2.0 if i == p.get_line_count() - 1 else -4.0), PX), kleur)

## De vlieger van het kind, met een lintje aan de staart voor elke plek waar het er een vond.
class Vlieger extends Control:
	var lintjes: Array[String] = []
	var staart: Array[String] = []     ## wat elk verhaal erbij gaf: een blad, een vlok, een ster ... (Staat.staart); die hangen bovenaan, de lintjes eronder
	var meer := false
	var _tijd := 0.0
	var _stap := -1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_tijd += delta
		var s := int(_tijd * 5.0)
		if s != _stap:
			_stap = s
			queue_redraw()

	func _draw() -> void:
		var q := Paneel.plaat("einde/vlieger")
		var maat := q.maat() * PX if q != null else Vector2(114, 140)
		var knoop := Vector2(roundf(size.x * 0.5 / PX) * PX, maat.y + 6.0)
		var baan := _baan(knoop + Vector2(0.0, -4.0))
		var n := lintjes.size() + staart.size()
		var stap := minf(34.0, _lengte(baan) / (n + 1.6)) if n > 0 else 34.0
		var eind := _lengte(baan) if n * stap > _lengte(baan) - 60.0 else stap * n + 60.0      # elk lintje maakt de staart langer
		var af := 0.0
		for i in baan.size() - 1:
			if af > eind: break
			draw_line(baan[i], baan[i + 1], Stijl.RAND, 2.0 * PX)
			af += baan[i].distance_to(baan[i + 1])
		if q != null: draw_texture_rect(q.tex, Rect2(knoop - Vector2(maat.x * 0.5, maat.y), maat), false)
		for i in n:
			var p := _op(baan, stap * (i + 0.8))
			if not Paneel.teken(self, "staart/" + staart[i] if i < staart.size() else "strik/%d" % ((i - staart.size()) % 6), p + Vector2(0.0, PX if (_stap + i) % 7 == 0 else 0.0)): draw_circle(p, 7.0, Stijl.ROZE)
		var leeg := Platen.plaat("boekje", "strik_leeg")          # hier komt het volgende; hoeveel er nog zijn staat nergens
		if meer and leeg != null: draw_texture_rect(leeg.tex, Rect2(((_op(baan, stap * (n + 0.8)) / PX).round() + leeg.schuif) * PX, leeg.maat() * PX), false)

	## De staart hangt in bochten naar beneden, zo lang als er plek is.
	func _baan(van: Vector2) -> PackedVector2Array:
		var uit := PackedVector2Array([van])
		var h := size.y - van.y - 14.0
		var bochten := maxf(1.0, roundf(h / 74.0))
		var wijd := size.x * 0.5 - 24.0
		for i in range(1, 61):
			var t := i / 60.0
			var aan := minf(1.0, t * 5.0)
			uit.append(Vector2(van.x + sin(t * bochten * PI) * wijd * aan + sin(_tijd * 1.4 + t * 5.0) * 2.0 * t, van.y + h * t))
		return uit

	static func _lengte(b: PackedVector2Array) -> float:
		var l := 0.0
		for i in b.size() - 1: l += b[i].distance_to(b[i + 1])
		return l

	static func _op(b: PackedVector2Array, af: float) -> Vector2:
		for i in b.size() - 1:
			var l := b[i].distance_to(b[i + 1])
			if af <= l: return b[i].lerp(b[i + 1], af / maxf(l, 0.001))
			af -= l
		return b[-1]
