# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De kaart van het dal, een vouwblad uit de tas. Waar je geweest bent kun je meteen weer heen: een tik, en de speld hupt erheen.
## Over een plek waar je nog niet was hangt een wolkje; dat waait weg als je er geweest bent. Tik je op zo'n wolkje, dan zegt het maatje
## dat jullie er eerst heen moeten lopen, en licht het pad op van waar je nu bent.
##   begin({"hier": plek})   met "was": "dof" loopt de kleur van de herfst erover, van links naar rechts        klaar({"plek": id}) of klaar({}); {} ook na een tik op de plek waar je al bent
## Knoppen: plek_<id> (alleen waar je geweest bent), dicht. Een tik naast de kaart doet hem ook dicht.
## Het beeld en de plaats van elke plek komen uit beeld/kaart.png en kaart.json (gereedschap/kunst/onderdelen/kaart.gd). Heeft een verhaal een eigen kaart, beeld/kaart_afl<nummer>.json
## (gereedschap/kunst/onderdelen/kaarten.gd), dan staan er alleen zijn plekken op, elk als los plaatje. Een plek die er niet meer is (Aflevering.verdwenen) staat er niet bij, en een met
## `later` pas als er een open weg heen is. `wereld.thuis` (jouw wagon) staat er als "Thuis" bij: zolang hij dicht is (Aflevering.thuis_dicht) zegt iemand bij een tik waarom.

const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")
const PX := PixelVak.PX
const VOUW_S := 0.24
const HUP_S := 0.17                  ## per sprong van de speld, van plek tot plek
const SCHADUW := Color("b9a58c")
const PAD_S := 4.5                   ## zo lang blijft het pad naar een wolkje minstens te zien, met wat het maatje erover zegt; lang genoeg om dat te lezen
const GOLF_S := 2.6                  ## s waarin een nieuwe kleur over het dal loopt
const WAAI_S := 0.42                 ## zo lang doet een wolkje over wegwaaien

## Wat het kind de vorige keer al open zag liggen: wat er sindsdien bij kwam, waait nu open.
static var _gezien := {}
static var _gezien_bij := "-"          ## bij welk verhaal dat hoort

var _hier := ""
var _plekken := {}                   ## uit kaart.json: id -> {x, y, wolk, vlak, top}
var _open: Array[String] = []        ## waar het kind geweest is
var _nieuw: Array[String] = []
var _mee: Array = []                 ## de plekken van deze aflevering
var _vlakbij: Array[String] = []     ## een stap verder dan waar het kind al was: daar schemert het plaatje door de wolk
var _tijd := 0.0
var _stap := 0
var _schud := {}                     ## id -> s dat het wolkje nog schudt
var _speld := Vector2.INF            ## kunstpixels, de punt van de speld
var _hoog := 0.0
var _op_weg := ""
var _pad: Array[Vector2] = []        ## het pad naar een wolkje: van midden tot midden, in kunstpixels
var _pad_t := 0.0
var _zegt := PanelContainer.new()
var _zegt_l := Label.new()
var _ingedrukt := ""
var _vel_naam := "kaart"             ## het vel in beeld/
var _beeld: Texture2D                ## de kaart van dit jaargetijde
var _blad: ShaderMaterial            ## en haar blad in de gekozen kleur
var _los := false                    ## de kaart van dit verhaal: elk plaatje is los, op het blad zelf staat niets
var _thuis := ""                     ## jouw wagon, als hij als "Thuis" op de kaart staat
var _thuis_dicht: Array = []         ## wat er gebeurt bij een tik zolang je er niet heen kunt
var _thuis_vol := false
var _thuis_l := PanelContainer.new()

var _sluier := ColorRect.new()
var _vel := Control.new()
var _bord := PanelContainer.new()
var _naam := PanelContainer.new()
var _naam_l := Label.new()
var _dicht := Button.new()

func begin(g: Dictionary) -> void:
	_hier = str(g.get("hier", Staat.plek))
	var afl := Paneel.aflevering()
	if afl != null and _er_is("res://beeld/kaart_afl%d.json" % int(afl.gegevens["nummer"])): _vel_naam = "kaart_afl%d" % int(afl.gegevens["nummer"])
	_los = _vel_naam != "kaart"
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % _vel_naam))
	if not d is Dictionary:
		push_error("kaart: beeld/%s.json ontbreekt" % _vel_naam)
		return
	_plekken = d["plekken"]
	if afl != null: for id: String in _plekken.keys(): if afl.verdwenen(id): _plekken.erase(id)
	if afl != null: for id: String in _plekken: for w: Array in _plekken[id].get("wissel", []): if not _plekken[id].has("nu") and afl.klopt(w[0]): _plekken[id]["nu"] = w[1]
	var maat := Vector2(d["maat"][0], d["maat"][1]) * PX
	var er_zijn := Platen.plekken()
	var bekend: Array = afl.gegevens["wereld"].get("bekend", []) if afl != null else []      # daar was je in een eerder verhaal al
	_kies_beeld(afl, str(g.get("was", "")))
	if _los and _plekken.has(afl.gegevens["wereld"].get("thuis", "")):
		_thuis = afl.gegevens["wereld"]["thuis"]
		_thuis_dicht = afl.thuis_dicht()
		_thuis_vol = afl.thuis_vol()
	for id: String in _plekken:
		if er_zijn.has(id) and (id == _hier or id in bekend or Staat.heeft("was:" + id) if id != _thuis else _thuis_dicht.is_empty()): _open.append(id)
	var bij := str(Staat.verhaal.get("zaad", ""))
	if _gezien_bij != bij: _gezien = _als_set(_open)
	for id in _open: if not _gezien.has(id): _nieuw.append(id)
	_gezien = _als_set(_open)
	_gezien_bij = bij

	if afl != null:
		_mee = afl.gegevens["wereld"].get("plekken", []) + afl.gegevens["wereld"].get("uitstapjes", [])
		for w: Array in afl.gegevens["wereld"].get("wegen", []):
			for i in 2: if w[i] in _open and not w[1 - i] in _open and w[1 - i] in _mee and er_zijn.has(w[1 - i]): _vlakbij.append(w[1 - i])

	for id: String in _plekken.keys():       # wat er pas later bij komt (de wagon, het hol) staat er pas op als er een open weg heen is
		if _plekken[id].get("later", false) and id != _thuis and not (id in _open or _is_er_een_weg(afl, id)): _plekken.erase(id)

	_sluier.color = Color(Stijl.INKT, 0.55)
	add_child(_sluier)
	_sluier.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Boek.fond(self, _sluier)
	Hoofd.nu.gedraaid.connect(_knip)
	_knip()
	_sluier.gui_input.connect(func(e: InputEvent) -> void:            # bij het loslaten: gaat het blad al bij het neerkomen weg, dan raakt dezelfde vinger de knop die eronder ligt
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: terug())
	var t := Label.new()
	t.text = "Waar gaan we heen?"
	_bord.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bord.add_child(t)
	add_child(_bord)
	add_child(_vel)
	_vel.size = maat
	_vel.draw.connect(_teken)
	_vel.material = _blad
	_vel.gui_input.connect(_op_tik)
	for id in _open:
		var k := Button.new()
		k.name = "plek_" + id
		for s: String in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: k.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		k.focus_mode = Control.FOCUS_NONE
		var v: Array = _plekken[id]["vlak"]
		k.position = Vector2(v[0], v[1]) * PX
		k.size = Vector2(v[2], v[3]) * PX
		k.button_down.connect(func() -> void: _druk(id))
		k.button_up.connect(func() -> void: _druk(""))
		k.pressed.connect(reis.bind(id))
		_vel.add_child(k)
	_dicht.name = "dicht"
	_dicht.theme_type_variation = "Rond"
	_dicht.size = Vector2(48, 48)
	_dicht.position = Vector2(maat.x - 58.0, 10.0)
	_dicht.pressed.connect(func() -> void: terug())
	_vel.add_child(_dicht)
	Paneel.pictogram(_dicht, "sluit", "x")
	if _thuis != "": _zet_thuis()
	_naam.theme_type_variation = "Kaart"
	_naam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_naam.add_child(_naam_l)
	_naam.hide()
	_vel.add_child(_naam)
	_zegt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zegt_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_zegt_l.custom_minimum_size.x = 236.0
	_zegt.add_child(_zegt_l)
	_zegt.hide()
	_vel.add_child(_zegt)
	if _plekken.has(_hier): _speld = _top(_hier)
	resized.connect(_leg)
	_leg()
	Geluid.speel("kaart")
	if Hoofd.rust: _tijd = 10.0
	else: _dicht.modulate.a = 0.0
	_vel.queue_redraw()

func _zet_thuis() -> void:
	var l := Label.new()
	l.text = "Thuis"
	l.add_theme_font_size_override("font_size", 15)
	_thuis_l.theme_type_variation = "Kaart"
	_thuis_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_thuis_l.add_child(l)
	_vel.add_child(_thuis_l)
	var doos: StyleBox = _thuis_l.get_theme_stylebox("panel").duplicate()      # pas in de boom kent hij het thema
	for kant: int in 4: doos.set_content_margin(kant, 7.0 if kant % 2 == 0 else 1.0)
	_thuis_l.add_theme_stylebox_override("panel", doos)
	_thuis_l.reset_size()
	var m := _thuis_l.get_combined_minimum_size()
	var p := _midden(_thuis) * PX
	_thuis_l.position = Vector2(clampf(p.x - m.x * 0.5, 8.0, _vel.size.x - m.x - 8.0), p.y + 34.0).round()
	_thuis_l.modulate.a = 1.0 if Hoofd.rust else 0.0

## Een wolkje op de rand van de kaart steekt er iets overheen; in het boek houdt het op bij de vouw, zoals op een telefoon bij de rand van het scherm.
func _knip() -> void: clip_contents = Hoofd.boek

func _is_er_een_weg(afl: Aflevering, id: String) -> bool:
	return afl != null and afl.gegevens["wereld"]["wegen"].any(func(w: Array) -> bool: return id in w and afl.uitgang(w[1] if w[0] == id else w[0], id)["open"])

## In het boek: een tik op de plaat ernaast doet het ook dicht.
func naast(e: InputEvent) -> void:
	if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: terug()

func terug() -> bool:
	if _op_weg == "": klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"hier": _hier, "open": _open, "plekken": _plekken.keys(), "zegt": _zegt_l.text if _zegt.visible else "", "pad": _pad.size()}

## Het jaargetijde van het dal zelf: ook wie in huis zit, ziet op de kaart hoe het buiten is.
func _kies_beeld(afl: Aflevering, was: String) -> void:
	var t: Dictionary = afl.tijd("") if afl != null else {}
	var jaar := str(t.get("jaar", Platen.jaar))
	var pad := "res://jaargetijden/%s/kaart/kaart.png" % jaar if not _los else "res://beeld/%s_%s.png" % [_vel_naam, jaar]
	var nacht := "res://beeld/%s_nacht.png" % _vel_naam
	if _los and str(t.get("licht", "dag")) in ["nacht", "avond"] and _er_is(nacht): pad = nacht      # een verhaal in de nacht heeft ook een kaart in de nacht
	_beeld = Platen._textuur(pad if _er_is(pad) else "res://beeld/%s.png" % _vel_naam, true)      # precies dit: op de berg is het al winter, in het dal nog niet
	var masker := "res://jaargetijden/blad%s/kaart/kaart.png" % ("_lente" if jaar == "lente" else "") if not _los else "res://beeld/%s.blad.png" % _vel_naam
	if not jaar in ["herfst", "lente"] or str(t.get("kleur", "")) == "" or not _er_is(masker): return
	_blad = Avondlicht.met_blad(Avondlicht.materiaal({}, false, 0.0, "dag"), Platen._textuur(masker), str(t["kleur"]), was)
	if was == "" or Hoofd.rust: return
	var t2 := create_tween()
	_blad.set_shader_parameter("golf", -14.0)
	t2.tween_method(func(x: float) -> void: _blad.set_shader_parameter("golf", x), -14.0, 290.0, GOLF_S).set_delay(VOUW_S + 0.4)

static func _er_is(pad: String) -> bool: return ResourceLoader.exists(pad) or FileAccess.file_exists(pad)

static func _als_set(l: Array) -> Dictionary:
	var uit := {}
	for x in l: uit[x] = true
	return uit

func _leg() -> void:
	var v := veilig()
	var past := minf(v.size.x / _vel.size.x, v.size.y / _vel.size.y)
	var s := minf(1.0, past)
	if ruim() and past > 1.0: s = heel(past)
	_vel.scale = Vector2(s, s)
	var over := v.size.y - _vel.size.y * s
	_bord.visible = over > 76.0                 # boven de kaart, als daar plaats is
	var kop := 58.0 if _bord.visible else 0.0
	_vel.position = (v.position + Vector2((v.size.x - _vel.size.x * s) * 0.5, (over - kop) * 0.5 + kop)).round()
	if _blad != null: Avondlicht.zet_neer(_blad, Transform2D(0.0, _vel.get_global_transform().get_scale() * PX, 0.0, _vel.get_global_transform().origin))
	_bord.reset_size()
	_bord.position = Vector2(roundf((size.x - _bord.get_combined_minimum_size().x) * 0.5), _vel.position.y - 56.0)

func _top(id: String) -> Vector2:
	return Vector2(_plekken[id]["top"][0], _plekken[id]["top"][1])

func _midden(id: String) -> Vector2:
	return Vector2(_plekken[id]["x"], _plekken[id]["y"])

# ------------------------------------------------------------------ reizen

func _druk(id: String) -> void:
	_ingedrukt = id
	_vel.queue_redraw()

func reis(id: String) -> void:
	if _op_weg != "" or not id in _open: return
	if id == _hier:
		klaar.emit({})
		return
	_op_weg = id
	Geluid.speel("kies")
	_toon_naam(id)
	if not Hoofd.rust:
		var rij := _route(id)
		var per := minf(HUP_S, 0.75 / maxf(1.0, rij.size()))
		var t := create_tween()
		for n in rij:
			t.tween_method(_hup.bind(_speld if n == rij[0] else _top(rij[rij.find(n) - 1]), _top(n)), 0.0, 1.0, per)
			t.tween_callback(Geluid.speel.bind("tik", -8.0))
		t.tween_interval(0.35)
		await t.finished
	klaar.emit({"plek": id})

func _hup(deel: float, van: Vector2, naar: Vector2) -> void:
	_speld = van.lerp(naar, deel).round()
	_hoog = roundf(sin(deel * PI) * 9.0)
	_vel.queue_redraw()

## Van hier naar daar langs de wegen waar het kind al liep; is die er niet, dan in een sprong. `overal`: ook langs plekken onder een wolkje.
func _route(id: String, overal := false) -> Array[String]:
	var afl := Paneel.aflevering()
	var wegen: Array = afl.gegevens["wereld"].get("wegen", []) if afl != null else []
	var van := {_hier: ""}
	var rij := [_hier]
	while not rij.is_empty() and not van.has(id):
		var nu: String = rij.pop_front()
		for w: Array in wegen:
			if not nu in w: continue
			var ander: String = w[1] if w[0] == nu else w[0]
			if van.has(ander) or not (ander in _open or overal and ander in _mee): continue
			van[ander] = nu
			rij.append(ander)
	var uit: Array[String] = [id]
	if not van.has(id): return uit
	while van[uit[0]] != _hier and van[uit[0]] != "": uit.push_front(van[uit[0]])
	return uit

func _toon_naam(id: String) -> void:
	_naam_l.text = Dal.vul(str(Platen.plekken().get(id, {}).get("naam", id))) if id != _thuis else "Thuis"      # jouw wagon heet zoals jij hem noemde
	_naam.show()
	_naam.reset_size()
	var m := _naam.get_combined_minimum_size()
	var p := _midden(id) * PX
	_naam.position = Vector2(clampf(p.x - m.x * 0.5, 6.0, _vel.size.x - m.x - 6.0), p.y + 30.0 if p.y < _vel.size.y - 90.0 else p.y - 72.0 - m.y)

## Een tik op een wolkje: het schudt, het maatje zegt dat je er eerst zelf heen moet lopen, en het pad licht op.
func _op_tik(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for id: String in _plekken:
		var v: Array = _plekken[id]["vlak"]
		if not id in _open and Rect2(v[0], v[1], v[2], v[3]).has_point(e.position / PX):
			_schud[id] = 0.8
			Geluid.speel("zucht" if id != _thuis else "plof", -6.0)
			if id == _thuis: _zeg({"id": _thuis_dicht[0][1][0], "tekst": Dal.vul(str(_thuis_dicht[0][1][3]))}, _midden(id).y * PX, _midden(id).y * PX)
			else: _wijs(id)
			return

func _wijs(id: String) -> void:
	_pad.clear()
	_pad_t = 0.0
	var kan := id in _mee and Platen.plekken().has(id)
	if kan and _plekken.has(_hier):
		_pad.append(_midden(_hier))
		for p in _route(id, true): _pad.append(_midden(p))
	var afl := Paneel.aflevering()
	var z := afl.vaste_zin("eerstlopen" if kan else "later") if afl != null else {}
	var laagst := _midden(id).y * PX
	var hoogst := laagst
	for p in _pad:
		laagst = maxf(laagst, p.y * PX)
		hoogst = minf(hoogst, p.y * PX)
	_zeg(z, laagst, hoogst)

## Iemand zegt iets op de kaart: boven aan, of onderaan als het pad (van `hoogst` tot `laagst`) daar loopt; je moet het kunnen zien.
func _zeg(z: Dictionary, laagst: float, hoogst: float) -> void:
	if z.is_empty(): return
	_pad_t = 0.0
	Geluid.stem(z["id"])
	_zegt_l.text = z["tekst"]
	_zegt.show()
	_zegt.reset_size()
	var m := _zegt.get_combined_minimum_size()
	var onder := hoogst < m.y + 40.0 and laagst < _vel.size.y - m.y - 40.0
	_zegt.position = Vector2(12.0, _vel.size.y - m.y - 14.0 if onder else 12.0).round()

# ------------------------------------------------------------------ tekenen

func _process(delta: float) -> void:
	if _plekken.is_empty(): return
	_tijd += delta
	for id: String in _schud.keys():
		_schud[id] -= delta
		if _schud[id] <= 0.0: _schud.erase(id)
	if _tijd > VOUW_S and _dicht.modulate.a < 1.0:
		_dicht.modulate.a = 1.0
		_thuis_l.modulate.a = 1.0
	if _zegt.visible:
		_pad_t += delta
		if _pad_t > maxf(PAD_S, 1.5 + _zegt_l.text.split(" ").size()):
			_zegt.hide()
			_pad.clear()
			_vel.queue_redraw()
	var druk := not _pad.is_empty() or _tijd < VOUW_S + 0.1 or not _schud.is_empty() or (not _nieuw.is_empty() and _tijd < VOUW_S + 2.4)
	var s := int(_tijd * 4.0)
	if druk or s != _stap: _vel.queue_redraw()
	_stap = s

func _plak(naam: String, px: Vector2, kleur := Color.WHITE) -> void:
	var q := Platen.plaat(_vel_naam, naam)
	if q != null: _vel.draw_texture_rect_region(_beeld, Rect2((px + q.schuif) * PX, q.maat() * PX), q.tex.region, kleur)

## Het plaatje van een plek zoals het er nu uitziet: thuis kan vol liggen met sneeuw, en een haven kan leeglopen (`wissel` in kaarten.gd).
func _plaat(id: String) -> String: return str(_plekken[id].get("nu", "plek/" + id + ("_vol" if id == _thuis and _thuis_vol else "")))

func _teken() -> void:
	var dal := Platen.plaat(_vel_naam, "dal")
	if dal == null: return
	var m := dal.maat()
	var vouw := clampf(_tijd / VOUW_S, 0.0, 1.0)
	if vouw < 1.0:                                # het blad vouwt open: het midden ligt er al, de zijkanten klappen uit
		vouw = roundf((1.0 - (1.0 - vouw) * (1.0 - vouw)) * 8.0) / 8.0
		var d := roundf(m.x / 3.0)
		for i in 3:
			var bron := Rect2(dal.tex.region.position + Vector2(i * d, 0), Vector2(d, m.y))
			var b := d if i == 1 else roundf(d * vouw)
			var x := d if i == 1 else d - b if i == 0 else 2.0 * d
			var kleur := Color.WHITE if i == 1 else Color.WHITE.lerp(SCHADUW, 1.0 - vouw)
			_vel.draw_texture_rect_region(_beeld, Rect2(Vector2(x, 0) * PX, Vector2(b, m.y) * PX), bron, kleur)
		for id: String in _plekken:               # wat het kind nog niet kent, blijft ook nu verstopt
			var p := _midden(id)
			var dicht: bool = (not id in _open or id in _nieuw) and id != _thuis
			if not dicht and not _los: continue
			if p.x < d: p.x = d - (d - p.x) * vouw
			elif p.x > 2.0 * d: p.x = 2.0 * d + (p.x - 2.0 * d) * vouw
			_plak(_plekken[id]["wolk"] if dicht else _plaat(id), p.round())
		return
	_vel.draw_rect(Rect2(Vector2(3, 4) * PX, m * PX), Color(Stijl.INKT, 0.25))
	_plak("dal", Vector2.ZERO)
	var na := _tijd - VOUW_S
	for id: String in _plekken:
		var p := _midden(id)
		if id == _thuis:                              # vol sneeuw of niet: een wolkje hangt er nooit voor, thuis ken je al
			_plak(_plaat(id), p + Vector2(roundf(sin(float(_schud.get(id, 0.0)) * 32.0) * 4.0), 0))
			if id == _ingedrukt or id == _op_weg: _plak("gloed", p)
			continue
		if _los or _plekken[id].get("later", false) and id in _open and not (id in _nieuw and na < 0.2): _plak(_plaat(id), p)
		if id in _nieuw and na < WAAI_S + 0.2:
			var k := int((na - 0.2) / WAAI_S * 3.0)
			_plak(_plekken[id]["wolk"] if na < 0.2 else "wolk/weg#%d" % clampi(k, 0, 2), p)
		elif not id in _open:
			var zij := roundf(sin(float(_schud[id]) * 32.0) * 6.0) if _schud.has(id) else 0.0
			var wieg := 1.0 if (_stap + int(p.x)) % 14 < 4 else 0.0
			_plak(_plekken[id]["wolk"], p + Vector2(zij, wieg), Color(1, 1, 1, 0.8) if id in _vlakbij else Color.WHITE)
		if (id in _nieuw and na > 0.6 and na < 2.4 and int(na * 4.0) % 2 == 0) or id == _ingedrukt or id == _op_weg: _plak("gloed", p)
	_teken_pad()
	if _speld != Vector2.INF: _plak("hier#%d" % (_stap % 2 if _op_weg == "" else 0), _speld - Vector2(0, _hoog))

## Stippen die van hier naar het wolkje lopen, een voor een.
func _teken_pad() -> void:
	var af := 0.0
	var tot := _pad_t * 130.0                   # kunstpixels per seconde
	for i in _pad.size() - 1:
		var van := _pad[i]
		var lang := maxf(1.0, van.distance_to(_pad[i + 1]))
		var d := 0.0
		while d < lang and af + d < tot:
			var p := van.lerp(_pad[i + 1], d / lang).round() * PX
			_vel.draw_rect(Rect2(p - Vector2(3, 3) * PX, Vector2(6, 6) * PX), Stijl.RAND)
			_vel.draw_rect(Rect2(p - Vector2(2, 2) * PX, Vector2(4, 4) * PX), Stijl.GEEL)
			d += 9.0
		af += lang
