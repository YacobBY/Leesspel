# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het begin: Klaverdal, de naam van het verhaal en hoogstens drie knoppen. Beginnen kan meteen; het oor wordt intussen wakker.
## Loopt er een verhaal, dan staat jouw eigen dier op de heuvel, en waait het pas weer als de wind terug is.
## Is het verhaal uit, dan is een nieuw verhaal de grote knop, en mag je nog rondlopen in het dal.
## Knoppen: verder, speel (nieuw verhaal), ouder, feest (als het slot al eens gehaald is); in het vraagje: ja, nee.

const Dal := preload("res://schermen/titel/dal.gd")
const Naambord := preload("res://schermen/titel/naambord.gd")
const DIEREN := ["hond", "poes", "konijn", "vos"]
const VRAAG := "Dan begin je opnieuw. Goed?"

var _dal: Dal = Dal.new()
var _naam: Naambord = Naambord.new()
var _onder := VBoxContainer.new()
var _vraagje: Control
var _wolkje: Ballon                      ## wat Komma zegt als je hem aantikt
var _wolk_s := 0.0
var _klaar: Dictionary = {}
var _titel := ""
var _id := ""                            ## de aflevering

func begin(_gegevens: Dictionary) -> void:
	var lijst := Aflevering.lijst()
	_id = str(lijst[0]["id"]) if not lijst.is_empty() else ""
	_titel = str(lijst[0]["titel"]) if not lijst.is_empty() else str(ProjectSettings.get_setting("application/config/name"))
	_klaar = Staat.klaar_met(_id)
	var bezig := Staat.bezig()
	add_child(_dal)
	_dal.begin(not bezig or Staat.heeft("wind_terug"), int(_klaar.get("lintjes", 3)))
	var hoog := Control.new()                    # alles hierin ligt boven de dieren; die hebben zelf een hoge z_index
	hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 5
	hoog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hoog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(hoog)
	hoog.add_child(_naam)
	_onder.add_theme_constant_override("separation", 12)
	_onder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hoog.add_child(_onder)
	var uit := Staat.is_uit()
	if bezig and not uit: _knop(_onder, "verder", "Verder spelen", "", 64.0, func() -> void: Hoofd.nu.begin_verhaal())
	_knop(_onder, "speel", "Nieuw verhaal" if bezig else "Speel", "Zacht" if bezig and not uit else "", 64.0, _nieuw)
	if uit: _knop(_onder, "verder", "Nog even rondlopen", "Zacht", 56.0, func() -> void: Hoofd.nu.begin_verhaal())
	var rij := HBoxContainer.new()
	rij.add_theme_constant_override("separation", 12)
	rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onder.add_child(rij)
	var o := _knop(rij, "ouder", "Voor grote mensen", "Zacht", 48.0, func() -> void: Hoofd.nu.leg_op("ouder", {}))
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.add_theme_font_size_override("font_size", 16)
	if not _klaar.is_empty():
		var f := _knop(rij, "feest", "Het feest", "Zacht", 48.0, _naar_feest)
		f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f.add_theme_font_size_override("font_size", 16)
	_dal.vlaagt.connect(_naam.vlaag)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	_haal_dieren(str(Staat.verhaal.get("speler", "")) if bezig else str(DIEREN.pick_random()))

func _knop(waar: Control, id: String, tekst: String, soort: String, hoog: float, doe: Callable) -> Button:
	var k := Button.new()
	k.name = id
	k.text = tekst
	k.theme_type_variation = soort
	k.custom_minimum_size.y = hoog
	if hoog > 60.0 and soort == "Zacht": k.add_theme_font_size_override("font_size", 20)
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	waar.add_child(k)
	return k

func _leg() -> void:
	var v := veilig()
	_onder.size = Vector2(312.0, 0.0)
	_onder.size = Vector2(312.0, _onder.get_combined_minimum_size().y)
	_onder.position = Vector2(roundf((size.x - 312.0) * 0.5), v.end.y - _onder.size.y - 20.0)
	_dal.leg(size.x, size.y, _onder.position.y - 74.0)
	var top := v.position.y + (14.0 if size.y < 700.0 else 30.0)
	_naam.toon(_titel, minf(size.x - 24.0, 336.0), clampf(_dal.einder() - top - 64.0, 84.0, 128.0))
	_naam.wind = 1.0 if _dal.waait else 0.0
	_naam.position = Vector2(roundf((size.x - _naam.size.x) * 0.5), top)

## De dieren zitten in een groot vel. Eerst staat de titel er, dan pas halen wij dat op.
func _haal_dieren(wie: String) -> void:
	if not Hoofd.rust:
		for i in 3: await get_tree().process_frame
		if Hoofd.nu != null and Hoofd.nu._wisselt: await Hoofd.nu.gewisseld
		if not is_inside_tree(): return
	_dal.zet_held((wie if wie in DIEREN else "hond") + "@speler")

# ------------------------------------------------------------------ knoppen

func _nieuw() -> void:
	if Staat.bezig() and not Staat.is_uit() and _vraagje == null:
		_vraag()
		return
	Staat.begin_opnieuw()
	Hoofd.nu.begin_verhaal()

func _vraag() -> void:
	_vraagje = CenterContainer.new()
	_vraagje.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 2
	_vraagje.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_vraagje)
	var waas := ColorRect.new()
	waas.color = Color(Stijl.INKT, 0.35)
	waas.top_level = false
	waas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vraagje.add_child(waas)
	waas.custom_minimum_size = size
	waas.mouse_filter = Control.MOUSE_FILTER_STOP
	var vak := PanelContainer.new()
	vak.custom_minimum_size.x = 300.0
	_vraagje.add_child(vak)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 14)
	vak.add_child(kolom)
	var t := Label.new()
	t.text = VRAAG
	t.theme_type_variation = "Dier"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kolom.add_child(t)
	_knop(kolom, "nee", "Nee, ga verder", "", 60.0, func() -> void: Hoofd.nu.begin_verhaal())
	_knop(kolom, "ja", "Ja, opnieuw", "Zacht", 60.0, _nieuw)
	Geluid.speel("blad")

func _weg_vraag() -> void:
	if _vraagje != null: _vraagje.queue_free()
	_vraagje = null

func terug() -> bool:
	if _vraagje == null: return false
	_weg_vraag()
	return true

func _naar_feest() -> void:
	Hoofd.nu.ga("einde", {"aflevering": _id, "lintjes": int(_klaar.get("lintjes", 0)), "speler": str(_klaar.get("speler", "hond")), "dader": str(_klaar.get("dader", "")), "nogeens": true})

# ------------------------------------------------------------------ tikken op het dal

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	if _vraagje != null:
		_weg_vraag()
		return
	if _dal.tik(e.position) == "komma": _komma_zegt()

## Komma vertelt hoe het met zijn oren gaat: zo zie je of het spel je al kan horen.
func oor_tekst() -> String:
	match Oor.nu:
		"laadt", "uit": return "Mijn oren worden nog wakker."
		"geen": return "Lees maar voor. Tik dan op de zin."
	return "Ik kan je horen lezen!"

func _komma_zegt() -> void:
	if _wolkje == null:
		_wolkje = Ballon.maak("", 0.5, false)
		_wolkje.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 4
		_wolkje.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_wolkje)
	_wolkje.zeg(oor_tekst())
	_wolkje.show()
	_wolk_s = 3.5

func _process(delta: float) -> void:
	if _wolkje == null or not _wolkje.visible: return
	_wolk_s -= delta
	if _wolk_s <= 0.0: _wolkje.hide()
	_wolkje.size = Vector2(228.0, 0.0)          # de hoogte volgt pas een beeld later uit de breedte
	var k: Rect2 = _dal.vlakken().get("komma", Rect2(size * 0.5, Vector2.ZERO))
	_wolkje.position = Vector2(clampf(k.get_center().x - _wolkje.size.x * 0.5, 12.0, size.x - _wolkje.size.x - 12.0), k.position.y - _wolkje.size.y - 14.0).round()

func stand() -> Dictionary:
	return {"tekst": _wolkje.tekst() if _wolkje != null and _wolkje.visible else "", "titel": _titel, "waait": _dal.waait, "held": _dal.held}

func vlakken() -> Dictionary:
	return {} if _vraagje != null else _dal.vlakken()
