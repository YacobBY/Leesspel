# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het begin van het verhaal: een korte film in Klaverdal (film.gd), en als het oor dan nog niet wakker is een speelplekje (plekje.gd).
##   Hoofd.nu.ga("intro", {"speler": "hond@speler", "titel": "De wind is weg!", "wacht_op_oor": bool, "gezien": bool})
##   klaar({"hoe": "uit" | "overgeslagen", "geduld": bool})     een keer; daarna blijft het slotbeeld staan (fase "titel") en mag er een blad op,
##                        onder 4/3 van de breedte. `geduld` false = het oor lukt niet, of het kind wachtte al lang: begin dan met tikken als dat mag (Oor.tikken_mag), anders wacht de naam op het oor.
##   `uitkomst` is hetzelfde, voor wie pas later kijkt.
## Aantikken doet onderweg iets leuks; alleen de strook met de zin (knop `door`) gaat verder. Er is geen stem: het kind leest zelf. Een tik op een woord van de zin spelt
## het; de film wacht dan even, en gaat daarna door.
## Ligt het spel als een boek open, dan is de film de linkerbladzij, en staan de zinnen rechts onder elkaar: wat je las blijft staan.
## Knoppen: overslaan, door, begin. Vlakken: molen, vlieger1..3, schaap1..3, boot1, boot2, was, slinger, ster, tas, komma, bloem1..3, held ...
## De terugknop: naar de titel (Hoofd); daar staat dan "Verder spelen".

const DalBeeld := preload("res://schermen/titel/dal.gd")
const Naambord := preload("res://schermen/titel/naambord.gd")
const Film := preload("res://schermen/intro/film.gd")
const Plekje := preload("res://schermen/intro/plekje.gd")
const Dier := preload("res://schermen/wereld/dier.gd")
## De zinnen f1 .. f4, en f_over. Een woord per seconde: eind groep 4.
const ZINNEN: Array[String] = ["Het waait in Klaverdal.", "Morgen is het vliegerfeest!", "In de nacht wordt het stil.", "Daar kom jij aan.", ""]
const OVER := "Sla over"
const DUBBEL := 0.35                   ## s: de tweede tik van een dubbele tik slaat geen zin over
const NOG_LEZEN := 2.5                 ## s: zo lang blijft de zin minstens nog staan als er een woord gespeld is
const NAAM_S := 1.3                    ## s: zo lang vallen de letters van het naambord; dan pas mag er iets overheen (en een dubbele tik op Sla over raakt niets)
const SPELERS := ["hond@speler", "poes@speler", "konijn@speler", "vos@speler"]
const WIEK := 285.0                    ## de hoogste rij van de wieken als ze stilstaan; het naambord blijft daarboven
const PIJLTJES := ["##...##...", "###..###..", ".###..###.", "..###..###", "..###..###", ".###..###.", "###..###..", "##...##..."]

var film: Film = Film.new()
var fase := "film"
var uitkomst := {}
var waait: bool:                       ## voor Geluid: in de eerste twee beelden waait het, ook al is de wind in het verhaal nog weg
	get: return _dal.wind > 0.3

var _beeld := Control.new()            ## de film; in het boek de linkerbladzij, en daar steekt niets uit
var _lucht := Control.new()            ## dezelfde plek, voor de naam
var _gehad: Array[LeesZin] = []        ## in het boek: de zinnen van de vorige beelden
var _dal: DalBeeld = DalBeeld.new()
var _naam: Naambord = Naambord.new()
var _hoog := Control.new()
var _strook := Button.new()
var _zin := LeesZin.new()
var _pijl := TextureRect.new()
var _over := Button.new()
var _plekje: Plekje
var _titel := ""
var _wacht := false
var _gezien := false
var _overgeslagen := false
var _t := 0.0                          ## s dat de zin er staat
var _naam_s := -1.0                    ## s dat het naambord er hangt; onder nul: nog niet
var _klaar := false                    ## de film is om; we wachten alleen nog op de laatste letter

func bladzij() -> String: return "heel"

func begin(g: Dictionary) -> void:
	_titel = str(g.get("titel", "De wind is weg!"))
	_wacht = bool(g.get("wacht_op_oor", false))
	Brug.stuur("wakker", {"aan": true})          # wie een halve minuut kijkt raakt het scherm niet aan: het mag niet uitgaan
	_gezien = bool(g.get("gezien", false))
	var speler := str(g.get("speler", ""))
	add_child(_beeld)
	_beeld.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lucht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_beeld.add_child(_dal)
	_leg_beeld()
	_dal.begin(true, -1)
	_dal.leg(_beeld.size.x, _beeld.size.y, _beeld.size.y * 0.7)
	film.begin(_dal, speler if speler in SPELERS else SPELERS[0])
	film.wissel.connect(_op_beeld)
	film.klaar.connect(_na_film)
	_hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 5
	_hoog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hoog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_hoog)
	_naam.visible = false
	_naam.wind = 0.0
	_hoog.add_child(_lucht)
	_lucht.add_child(_naam)
	_maak_strook()
	_maak_over()
	resized.connect(_leg)
	Hoofd.nu.gedraaid.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	if Hoofd.rust: _meteen()
	else: film.start()

func _exit_tree() -> void:
	Brug.stuur("wakker", {"aan": false})
	Geluid.muziek("vanzelf")
	Geluid.sfeer("")

func _maak_strook() -> void:
	_strook.name = "door"
	_strook.theme_type_variation = "Zacht"
	_strook.pressed.connect(func() -> void:
		if _t < DUBBEL: return
		Geluid.speel("tik")
		film.door())
	_hoog.add_child(_strook)
	_zin.tikbaar = true
	_strook.add_child(_zin)
	var q := Platen.plaat("gemeen", "knop/verder")
	if q != null: _pijl.texture = q.tex
	_pijl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pijl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pijl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strook.add_child(_pijl)

## Klein bij de eerste keer; wie de film al zag krijgt een grote knop met tekst.
func _maak_over() -> void:
	_over.name = "overslaan"
	_over.theme_type_variation = "Zacht"
	_over.pressed.connect(_sla_over)
	if _gezien:
		_over.text = OVER
		_over.size = Vector2(118, 52)
	else:
		var t := Dier.teken(PIJLTJES, {"#": Stijl.INKT})
		var p := TextureRect.new()
		p.texture = t
		p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.size = Vector2(t.get_size()) * 2.0
		_over.size = Vector2(46, 46)
		p.position = ((_over.size - p.size) * 0.5).round() - Vector2(0, 1)
		_over.add_child(p)
	_hoog.add_child(_over)

func _leg_beeld() -> void:
	var r := Hoofd.links if Hoofd.boek else Rect2(Vector2.ZERO, size)
	for c: Control in [_beeld, _lucht]:
		c.position = r.position
		c.size = r.size
		c.clip_contents = Hoofd.boek

## Links de film, met de naam in de lucht.
func _leg_boek() -> void:
	var m := Hoofd.links.size
	_dal.leg(m.x, m.y, m.y * 0.7)
	film.leg(m.y / _dal.schaal)
	var top := Hoofd.randen[1] + 12.0
	_naam.toon(_titel, m.x - 40.0, clampf((WIEK - film.slot()) * _dal.schaal - top + 10.0, 84.0, 150.0))
	_naam.position = Vector2(20.0, top)
	_leg_zinnen()

## Rechts de zinnen onder elkaar: wat je al las blijft staan, en de strook met de zin van nu staat eronder.
func _leg_zinnen() -> void:
	var r := Hoofd.rechts
	var breed := r.size.x - 36.0
	var hoogtes: Array[float] = []
	var alles := 28.0
	for z in ZINNEN:
		if z == "": continue
		hoogtes.append(LeesZin.hoogte(z, Stijl.maat_kind(), _verdeel(z, breed - 74.0)))
		alles += hoogtes[-1] + 18.0
	var y := Hoofd.randen[1] + maxf(66.0, (r.size.y - Hoofd.randen[1] - Hoofd.randen[3] - alles) * 0.36)
	var nr := clampi(film.beeld - 1, 0, hoogtes.size())          # zoveel zinnen zijn er geweest
	while _gehad.size() < nr:
		var z := LeesZin.maak(ZINNEN[_gehad.size()])
		z.tikbaar = true
		_gehad.append(z)
		_hoog.add_child(z)
	for i in _gehad.size():
		_gehad[i].visible = i < nr
		if i >= nr: continue
		_gehad[i].size = Vector2(_verdeel(ZINNEN[i], breed - 74.0), hoogtes[i])
		_gehad[i].position = Vector2(r.position.x + 20.0 + 18.0, y)
		y += hoogtes[i] + 18.0
	_strook.size = Vector2(breed, maxf(64.0, 28.0 + hoogtes[mini(nr, hoogtes.size() - 1)]))
	_strook.position = Vector2(r.position.x + 20.0, y - 4.0 if nr > 0 else y - 14.0)
	_leg_zin()
	_leg_zin.call_deferred()                                     # een zin die korter is dan de vorige is pas een tel later ook lager
	_over.position = Vector2(r.end.x - _over.size.x - 12.0, Hoofd.randen[1] + 12.0)

func _leg() -> void:
	_leg_beeld()
	_pijl.size = Vector2(24, 24) * PixelVak.PX
	for z in _gehad: z.visible = false
	if Hoofd.boek:
		_leg_boek()
		if _plekje != null: _plekje.leg(size, veilig())
		return
	var v := veilig()
	var breed := size.x - 24.0 if not ruim() else vel()
	var hoog := maxf(64.0, 28.0 + _hoogte_zin(breed - 74.0))
	_strook.size = Vector2(breed, hoog)
	_strook.position = Vector2(roundf((size.x - breed) * 0.5), v.end.y - hoog - 14.0)
	_leg_zin()
	_over.position = Vector2(v.end.x - _over.size.x - 12.0, v.position.y + 12.0)
	_dal.leg(size.x, size.y, size.y * 0.7)
	film.leg(size.y / _dal.schaal)
	# het naambord hangt links: rechtsboven staan straks de knoppen van het blad (twee van 46), en eerst Sla over
	var top := v.position.y + (10.0 if size.y < 700.0 else 16.0)
	var breed_naam := minf(v.end.x - 2.0 * 46.0 - 28.0, _over.position.x - 8.0) - v.position.x - 10.0
	_naam.toon(_titel, breed_naam, clampf((WIEK - film.slot()) * size.x / _dal.BREED - top + 10.0, 84.0, 114.0 if not ruim() else 150.0))
	_naam.position = Vector2(v.position.x + 10.0, top)
	if _plekje != null: _plekje.leg(size, v)

func _hoogte_zin(breed: float) -> float:
	var maat := Stijl.maat_kind()
	var h := 0.0
	for z in ZINNEN: if z != "": h = maxf(h, LeesZin.hoogte(z, maat, breed))
	return h

## Zo breed moet de zin worden. Past hij niet op een regel, dan twee regels die ongeveer even lang zijn: geen los woordje eronder.
static func _verdeel(zin: String, breed: float) -> float:
	var maat := Stijl.maat_kind()
	if LeesZin.breedte(zin, maat) <= breed: return breed
	var w := zin.split(" ")
	var best := breed
	for i in range(1, w.size()): best = minf(best, maxf(LeesZin.breedte(" ".join(w.slice(0, i)), maat), LeesZin.breedte(" ".join(w.slice(i)), maat)) + 1.0)
	return best

func _leg_zin() -> void:
	var vak := Vector2(_strook.size.x - 74.0, _strook.size.y - 4.0)
	var breed := _verdeel(_zin.zin, vak.x)
	_zin.size = Vector2(breed, LeesZin.hoogte(_zin.zin, Stijl.maat_kind(), breed))
	_zin.position = Vector2(18.0, roundf((vak.y - _zin.size.y) * 0.5))

# ------------------------------------------------------------------ de film

func _op_beeld(nr: int) -> void:
	var tekst := ZINNEN[nr - 1]
	if tekst != "":
		_zin.zet(tekst, Stijl.maat_kind())
		_leg_zin()
		_t = 0.0
		_strook.show()
	else:
		_strook.hide()
		_toon_naam()
	if Hoofd.boek: _leg_zinnen()

## Het naambord zakt letter voor letter in beeld, en hangt dan slap: geen wind.
func _toon_naam() -> void:
	if _naam.visible: return
	_naam.val()
	_naam.show()
	_naam_s = 0.0
	if Hoofd.rust: return
	for i in 4:
		await get_tree().create_timer(0.16).timeout
		if not is_inside_tree(): return
		if fase == "film": Geluid.speel("plop", -12.0)

func _sla_over() -> void:
	if fase != "film" or film.af: return
	Geluid.speel("tik")
	_overgeslagen = true
	film.naar_eind()

func _meteen() -> void:
	film.klaar.disconnect(_na_film)
	film.naar_eind()
	for i in 2: await get_tree().process_frame           # eerst mag wie ons vroeg gaan luisteren naar `klaar`
	if is_inside_tree(): _na_film()

func _na_film() -> void:
	_strook.hide()
	_over.hide()
	if not _naam.visible: _toon_naam()
	_klaar = true
	if Hoofd.rust: _verder()

func _verder() -> void:
	_klaar = false
	if _wacht and Oor.nu in ["uit", "laadt"]:
		fase = "plekje"
		_plekje = Plekje.new()
		add_child(_plekje)
		_plekje.klaar.connect(_af)
		_plekje.speelt.connect(func() -> void: create_tween().tween_property(_naam, "modulate:a", 0.0, 0.3))      # daar hangt nu het bord met het woord
		_plekje.begin(film, _hoog)
		_plekje.leg(size, veilig())
	else: _af(not _wacht or Oor.nu != "geen")

func _af(geduld: bool) -> void:
	if fase == "titel": return
	fase = "titel"
	if _plekje != null: _plekje.weg()
	uitkomst = {"hoe": "overgeslagen" if _overgeslagen else "uit", "geduld": geduld}
	klaar.emit(uitkomst)

func _process(delta: float) -> void:
	var spelt := _zin.wordt_gespeld() or _gehad.any(func(z: LeesZin) -> bool: return z.visible and z.wordt_gespeld())
	if film.wacht and not spelt: film.blijf(NOG_LEZEN)
	film.wacht = spelt
	if not spelt: _t += delta
	if _naam_s >= 0.0: _naam_s += delta
	if _klaar and _naam_s > NAAM_S: _verder()
	if not _strook.visible: return
	# de zin komt met een klein sprongetje binnen; het pijltje wenkt pas als het kind hem gelezen kan hebben
	_zin.position.y = roundf((_strook.size.y - 4.0 - _zin.size.y) * 0.5) - roundf(maxf(0.0, 1.0 - _t / 0.18) * 4.0) * PixelVak.PX
	_zin.modulate.a = clampf(_t / 0.12, 0.0, 1.0)
	var wenk := _t > _zin.zin.count(" ") + 1.0 and fmod(_t, 1.1) < 0.3
	_pijl.position = Vector2(_strook.size.x - _pijl.size.x - 14.0 + (PixelVak.PX * 2.0 if wenk else 0.0), roundf((_strook.size.y - _pijl.size.y) * 0.5) - 2.0)

# ------------------------------------------------------------------ tikken

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	tik(e.position)

func tik(p: Vector2) -> String:
	p -= _beeld.position
	if Hoofd.boek and not Rect2(Vector2.ZERO, _beeld.size).has_point(p): return ""
	if _plekje != null and fase == "plekje":
		var id := _plekje.tik(p)
		if id != "": return id
	var hier := (p - _dal.position) / _dal.schaal
	var raak := film.tik(hier)
	if raak == "": raak = _dal.tik(p)
	return raak if raak != "" else film.klaver(hier)

func stand() -> Dictionary:
	return {"fase": fase, "beeld": film.beeld, "tekst": _plekje.tekst() if fase == "plekje" else ZINNEN[film.beeld - 1] if fase == "film" and ZINNEN[film.beeld - 1] != "" else _titel,
		"oor": snappedf(Oor.voortgang if Oor.nu != "klaar" else 1.0, 0.01), "tijd": snappedf(film.tijd, 0.1), "speler": film.speler, "titel": _titel}

func vlakken() -> Dictionary:
	var uit := _dal.vlakken()
	var v := film.vlakken()
	for id: String in v:
		uit.erase(id)
		uit[id] = Rect2(v[id].position * _dal.schaal + _dal.position, v[id].size * _dal.schaal)
	if _plekje != null and fase == "plekje": uit.merge(_plekje.vlakken(), true)
	if not Hoofd.boek: return uit
	for id: String in uit.keys():                                # wat buiten de plaat valt is niet te zien
		var q := Rect2(uit[id].position + _beeld.position, uit[id].size).intersection(Hoofd.links)
		if q.has_area(): uit[id] = q
		else: uit.erase(id)
	return uit
