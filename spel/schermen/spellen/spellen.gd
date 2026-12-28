# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Mijn spellen: van elk spel een kaart met het dier, de naam, waar het verhaal is en wanneer het gespeeld is. Een tik = verder in dat spel.
## De drie puntjes geven meer: een andere naam, een kopie, naar een bestand (om mee te nemen naar een andere browser of een ander toestel), weggooien. Er gaat niets per ongeluk weg: weggooien is twee keer tikken, en een groot
## mens kan het nog terughalen (Spellen.bak).
##   begin({"zeg": "" | een sleutel van TEKST})      klaar({"speel": true}) = begin nu (Spellen.nu is al gewisseld), anders {}
## Knoppen: spel_<id>, meer_<id>, nieuw_spel, dicht; van een spel: verder_spel, andere_naam, ander_dier (alleen het spel van nu), kopie, in_bestand, weg_spel (de tweede keer heet hij weg_ja), lijst.

const Gesprek := preload("res://schermen/gesprek/gesprek.gd")
const KiesDier := preload("res://schermen/kiesdier/kiesdier.gd")
const Speldier := preload("res://schermen/spellen/speldier.gd")
const TEKST := {"vanzelf": "Alles wordt vanzelf bewaard.", "acht": "Er zijn al acht spellen. Gooi er eerst een weg.", "toestel": "Dat past niet meer op dit toestel. Vraag een groot mens.",
	"kopie": "De kopie staat erbij.", "weg": "Weg. Een groot mens kan het nog halen.", "leeg": "Er is nog geen spel.", "stuk": "Dit spel kan ik niet lezen.", "niet_hier": "Dat verhaal is hier nog niet.", "even": "Even wachten.",
	"is_kopie": "Dit is een kopie. Speel je hier verder, dan gaat de kopie mee.",
	"gedeeld": "Klaar. Het bestand is doorgegeven.", "gedownload": "Klaar. Het bestand staat bij de downloads.", "fout": "Een bestand maken lukt hier niet."}

var _lijst := ScrollContainer.new()
var _kolom := VBoxContainer.new()
var _een := VBoxContainer.new()         ## het blad van een spel
var _kop := Label.new()
var _dicht := Button.new()
var _nieuw := Button.new()
var _zegt := Label.new()
var _id := ""                           ## het spel waar `_een` over gaat
var _weg: Button
var _bezig := false
var _vroeg_bestand := false             ## dit blad vroeg de pagina om een bestand: het antwoord is voor ons

## Vraag een naam en begin een nieuw spel ernaast. Geeft "ja" (erin gewisseld), "" (toch niet), of "acht" of "toestel" (waarom het niet kan).
static func maak_nieuw() -> String:
	if Spellen.is_vol(): return "acht"
	var u: Dictionary = await Hoofd.nu.vraag("naam")
	if not u.has("naam"): return ""
	var was := Spellen.nu
	var id := Spellen.nieuw(u["naam"])
	if id == "": return "toestel"
	if id != was and not await Spellen.zeker(id):
		Spellen.maak_ongedaan(id, was)
		return "toestel"
	return "ja"

## Zo breed is alles hier.
var _breed := 324.0

func begin(g: Dictionary) -> void:
	_breed = Boek.breed(self, 324.0)
	var vel := Panel.new()
	vel.add_theme_stylebox_override("panel", Gesprek.Vel.new())
	vel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vel)
	Boek.fond(self, vel)
	vel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kop.theme_type_variation = "Kop"
	add_child(_kop)
	_dicht.name = "dicht"
	_dicht.theme_type_variation = "Rond"
	_dicht.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dicht.size = Vector2(46, 46)
	_dicht.pressed.connect(func() -> void:
		Geluid.speel("terug")
		terug())
	PixelIcoon.op(_dicht, "weg")
	add_child(_dicht)
	_lijst.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lijst.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_lijst)
	_kolom.add_theme_constant_override("separation", 10)
	_kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kolom.mouse_filter = Control.MOUSE_FILTER_PASS
	_lijst.add_child(_kolom)
	_een.add_theme_constant_override("separation", 10)
	add_child(_een)
	_nieuw.name = "nieuw_spel"
	_nieuw.text = "Nieuw spel"
	_nieuw.pressed.connect(_op_nieuw)
	add_child(_nieuw)
	_zegt.theme_type_variation = "Klein"
	_zegt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zegt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_zegt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_zegt.custom_minimum_size.x = _breed                         # anders rekent het zijn hoogte eerst zonder breedte uit
	add_child(_zegt)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Brug.bericht.connect(_op_bericht)
	_toon_lijst(str(g.get("zeg", "")))

func _exit_tree() -> void:
	if Brug.bericht.is_connected(_op_bericht): Brug.bericht.disconnect(_op_bericht)

func _leg() -> void:
	_breed = Boek.breed(self, 324.0)
	var v := veilig()
	var links := roundf((size.x - _breed) * 0.5)
	_kop.position = Vector2(links, v.position.y + 12.0)
	_kop.size = Vector2(_breed - 50.0, 36.0)
	_dicht.position = Vector2(size.x - 54.0, v.position.y + 8.0)
	_nieuw.size = Vector2(_breed, 58.0)
	_nieuw.position = Vector2(links, v.end.y - 58.0 - 14.0)
	_zegt.size = Vector2(_breed, 44.0)
	_zegt.position = Vector2(links, (_nieuw.position.y if _id == "" else v.end.y - 10.0) - 48.0)
	_lijst.position = Vector2(links, v.position.y + 62.0)
	_lijst.size = Vector2(_breed, _zegt.position.y - 4.0 - _lijst.position.y)
	_een.position = _lijst.position
	_een.size = Vector2(_breed, 0.0)

func _zeg(wat: String) -> void:
	_zegt.text = TEKST.get(wat, "")
	_zegt.add_theme_color_override("font_color", Stijl.INKT)

# ------------------------------------------------------------------ alle spellen

func _toon_lijst(zeg := "", naar := "") -> void:
	_id = ""
	_kop.text = "Mijn spellen"
	_een.hide()
	_lijst.show()
	_nieuw.show()
	for k in _kolom.get_children():
		_kolom.remove_child(k)
		k.queue_free()
	var alle := Spellen.lijst()
	var bij: Control
	for r in alle:
		var rij := _rij(r)
		_kolom.add_child(rij)
		if r["id"] == naar: bij = rij
	_zeg(zeg if zeg != "" else "toestel" if Spellen.vol else "vanzelf" if not alle.is_empty() else "leeg")
	_leg()
	if bij == null: return
	await get_tree().process_frame
	if is_instance_valid(bij) and bij.is_inside_tree(): _lijst.ensure_control_visible(bij)

func _rij(r: Dictionary) -> Control:
	var rij := HBoxContainer.new()
	rij.mouse_filter = Control.MOUSE_FILTER_PASS
	rij.add_theme_constant_override("separation", 6)
	var k := Button.new()
	k.name = "spel_" + r["id"]
	k.custom_minimum_size.y = 92.0
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.mouse_filter = Control.MOUSE_FILTER_PASS                 # anders kun je niet schuiven als je vinger op een kaart begint
	var kleur := Stijl.LUCHT.lerp(Stijl.PAPIER, 0.45) if r["kopie"] else Stijl.PAPIER
	var vak := PixelVak.maak(kleur, Stijl.RAND, Vector2(10, 8), 3)
	if r["nu"]: vak.dik = 4
	for w: String in ["normal", "hover", "focus"]: k.add_theme_stylebox_override(w, vak)
	k.add_theme_stylebox_override("pressed", PixelVak.maak(kleur.lerp(Stijl.RAND, 0.1), Stijl.RAND, Vector2(10, 8), 0))
	k.pressed.connect(_op_kaart.bind(r))
	var dier := Speldier.new(r)
	dier.position = Vector2(12, 6)
	dier.size = Vector2(76, 76)
	k.add_child(dier)
	var tekst := _regels(r)
	k.add_child(tekst)
	k.resized.connect(func() -> void:
		tekst.position = Vector2(100, 6)
		tekst.size = Vector2(k.size.x - 108.0, 76.0))
	rij.add_child(k)
	var m := Button.new()
	m.name = "meer_" + r["id"]
	m.theme_type_variation = "Rond"
	m.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m.custom_minimum_size = Vector2(48, 48)
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	m.mouse_filter = Control.MOUSE_FILTER_PASS
	PixelIcoon.op(m, "meer")
	m.pressed.connect(func() -> void:
		Geluid.speel("tik")
		_toon_een(r["id"]))
	rij.add_child(m)
	return rij

func _regels(r: Dictionary) -> VBoxContainer:
	var kolom := VBoxContainer.new()
	kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kolom.alignment = BoxContainer.ALIGNMENT_CENTER
	kolom.add_theme_constant_override("separation", -2)
	var dag := Spellen.dag_van(r["wanneer"])
	for t: Array in [[Spellen.naam_van(r), Stijl.LEES_VET, 23], [Spellen.waar(r), Stijl.LEES, 16], [("kopie, " + dag) if r["kopie"] else dag, Stijl.LEES, 16]]:
		var l := Label.new()
		l.text = t[0]
		l.add_theme_font_override("font", t[1])
		l.add_theme_font_size_override("font_size", t[2])
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kolom.add_child(l)
	return kolom

func _op_kaart(r: Dictionary) -> void:
	if _bezig: return
	Geluid.speel("tik")
	if r["kopie"] or r["stuk"]: _toon_een(r["id"])              # een bewaarpunt gaat pas mee na "Speel hier verder"
	else: _speel(r["id"])

func _speel(id: String) -> void:
	if _bezig: return
	var r: Array = Spellen.lijst().filter(func(q: Dictionary) -> bool: return q["id"] == id)
	if r.is_empty(): return
	if not r[0]["stuk"] and not Spellen.hier(r[0]): _toon_lijst("niet_hier")
	elif Spellen.kies(id): klaar.emit({"speel": true})
	else: _toon_lijst("stuk")

func _op_nieuw() -> void:
	if _bezig: return
	_bezig = true
	Geluid.speel("tik")
	_zeg("even")                                                # dat staat er als de naam getypt is, tot de opslag antwoordt
	var u := await maak_nieuw()
	_bezig = false
	if u == "ja": klaar.emit({"speel": true})
	else: _toon_lijst(u)

# ------------------------------------------------------------------ een spel

func _toon_een(id: String, zeg := "") -> void:
	var lijst := Spellen.lijst().filter(func(q: Dictionary) -> bool: return q["id"] == id)
	if lijst.is_empty(): return
	var r: Dictionary = lijst[0]
	_id = id
	_kop.text = Spellen.naam_van(r)
	_lijst.hide()
	_nieuw.hide()
	_een.show()
	for k in _een.get_children():
		_een.remove_child(k)
		k.queue_free()
	var boven := HBoxContainer.new()
	boven.add_theme_constant_override("separation", 14)
	var dier := Speldier.new(r)
	boven.add_child(dier)
	var tekst := _regels(r)
	tekst.get_child(0).queue_free()
	tekst.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boven.add_child(tekst)
	_een.add_child(boven)
	if r["kopie"]:
		var l := Label.new()
		l.text = TEKST["is_kopie"]
		l.theme_type_variation = "Klein"
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_een.add_child(l)
	if not r["stuk"]:
		_knop("verder_spel", "Speel hier verder", "", 62.0, func() -> void: _speel(id))
		_knop("andere_naam", "Andere naam", "Zacht", 52.0, _op_naam)
		if r["nu"] and not r["leeg"]: _knop("ander_dier", "Ander dier", "Zacht", 52.0, _op_dier)
		if not r["leeg"]: _knop("kopie", "Maak een kopie", "Zacht", 52.0, _op_kopie)
		if not r["leeg"]: _knop("in_bestand", "Zet in een bestand", "Zacht", 52.0, _op_bestand)
	_weg = _knop("weg_spel", "Gooi weg", "Zacht", 52.0, _op_weg)
	_knop("lijst", "Terug", "Zacht", 52.0, func() -> void: _toon_lijst())
	_zeg(zeg)
	_leg()

func _knop(id: String, tekst: String, soort: String, hoog: float, doe: Callable) -> Button:
	var k := Button.new()
	k.name = id
	k.text = tekst
	k.theme_type_variation = soort
	k.custom_minimum_size.y = hoog
	k.pressed.connect(func() -> void:
		if _bezig: return
		Geluid.speel("tik")
		doe.call())
	_een.add_child(k)
	return k

func _op_naam() -> void:
	var id := _id
	var u: Dictionary = await Hoofd.nu.vraag("naam", {"vraag": "Hoe heet dit spel?", "naam": ""})
	if u.has("naam") and u["naam"] != "": Spellen.noem(id, u["naam"])
	_toon_een(id)

func _op_dier() -> void:
	var id := _id
	await KiesDier.ander()
	if is_inside_tree(): _toon_een(id)

func _op_kopie() -> void:
	if Spellen.is_vol():
		_zeg("acht")
		return
	_bezig = true
	_zeg("even")
	var id := Spellen.kopieer(_id)
	var goed := id != "" and await Spellen.zeker(id)
	_bezig = false
	if id != "" and not goed: Spellen.maak_ongedaan(id)
	_toon_lijst("kopie" if goed else "toestel", id)

## Dit ene spel naar een bestand, hetzelfde bestand als bij "Voor grote mensen". De pagina deelt het of zet het bij de downloads (bewaar.js).
func _op_bestand() -> void:
	_vroeg_bestand = true
	Brug.stuur("naar_bestand", {"naam": Spellen.bestandsnaam(), "tekst": Spellen.als_bestand([_id])})

func _op_bericht(soort: String, b: Dictionary) -> void:
	if soort != "naar_bestand" or not _vroeg_bestand: return
	_vroeg_bestand = false
	if _id != "" and is_inside_tree(): _zeg(str(b.get("hoe", "fout")))

func _op_weg() -> void:
	if not NogEens.mag(_weg, "weg_ja", "Echt weg? Tik nog eens."): return
	Spellen.gooi_weg(_id)
	_toon_lijst("weg")

func terug() -> bool:
	if _bezig: return true
	if _id != "": _toon_lijst()
	else: klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"tekst": _zegt.text, "spel": _id, "spellen": Spellen.lijst().map(func(r: Dictionary) -> Dictionary: return {"id": r["id"], "naam": Spellen.naam_van(r), "nu": r["nu"], "kopie": r["kopie"], "waar": Spellen.waar(r)})}
