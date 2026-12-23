# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het begin: Klaverdal, de naam van het verhaal en hoogstens drie knoppen. Beginnen kan meteen; het oor wordt intussen wakker.
## Loopt er een verhaal, dan staat jouw eigen dier op de heuvel, en waait het pas weer als de wind terug is.
## Is het verhaal uit, dan is een nieuw verhaal de grote knop, en mag je nog rondlopen in het dal.
## Zijn er meer verhalen, dan is er ook `kies` (het blad met alle verhalen). Is er een uit, dan is dat de grote knop.
## Knoppen: verder, speel (nieuw verhaal), kies, spellen (als er meer dan een spel is), spelletjes (zodra er een verhaal begonnen is), ouder, feest (als het slot al eens gehaald is); in het vraagje: ja
## (bewaar dit spel, er komt een nieuw naast), nee (de tweede keer heet hij nee_ja: opnieuw beginnen in dit spel), toch.

const DalBeeld := preload("res://schermen/titel/dal.gd")
const Naambord := preload("res://schermen/titel/naambord.gd")
const DIEREN := ["hond", "poes", "konijn", "vos"]
const VRAAG := "Wil je dit spel bewaren?"
const MijnSpellen := preload("res://schermen/spellen/spellen.gd")
const KNOP_VOL := Vector2(58.0, 60.0)      ## zoveel ruimte neemt die knop in de hoek (web/shell.html, #vol)
const MOLEN_RECHTS := 122.0              ## in kunstpixels: tot hier komen de wieken
const FEEST := "aflevering1"             ## het strandfeest dat je nog eens mag bekijken

var _dal: DalBeeld = DalBeeld.new()
var _naam: Naambord = Naambord.new()
var _onder := VBoxContainer.new()
var _vraagje: Control
var _bezig := false                      ## er wordt een nieuw spel gemaakt: tot de opslag antwoordt is er niets anders te tikken
var _wolkje: Ballon                      ## wat Komma zegt als je hem aantikt
var _wolk_s := 0.0
var _klaar: Dictionary = {}
var _titel := ""
var _id := ""                            ## de aflevering

func begin(_gegevens: Dictionary) -> void:
	var lijst := Hoofd.verhalen()
	_id = Hoofd.verhaal_nu()
	_titel = str(ProjectSettings.get_setting("application/config/name"))
	for a: Dictionary in lijst: if a["id"] == _id: _titel = str(a["titel"])
	_klaar = Staat.klaar_met(_id)
	var bezig := Staat.bezig()
	if not bezig or _id == "aflevering1": Platen.zet_jaar("")      # alles gewist, of een ander verhaal: de herfst van daarnet is weg
	add_child(_dal)
	_dal.begin(not bezig or _id != "aflevering1" or Staat.heeft("wind_terug"), int(_klaar.get("lintjes", 3)))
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
	var meer := lijst.size() > 1
	var kiezen := Spellen.te_kiezen()
	var naast := HBoxContainer.new() if kiezen and bezig and not uit else null      # dan staan er twee naast elkaar, en blijft er evenveel dal over
	if bezig and not uit:
		var v := _knop(_onder, "verder", "Verder als " + Staat.wie["naam"] if kiezen and Staat.wie.get("naam", "") != "" else "Verder spelen", "", 64.0, func() -> void: Hoofd.nu.begin_verhaal())
		for maat in range(22, 14, -1):                                       # een lange naam wordt iets kleiner
			v.add_theme_font_size_override("font_size", maat)
			if v.get_combined_minimum_size().x <= vel(312.0): break
	if naast != null:
		naast.add_theme_constant_override("separation", 12)
		naast.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_onder.add_child(naast)
	var bij: Control = naast if naast != null else _onder
	var twee: Array[Button] = []
	var andere := func(groot: bool) -> void: twee.append(_knop(bij, "kies", "Andere verhalen", "" if groot else "Zacht", 64.0 if groot else 56.0, func() -> void: Hoofd.nu.kies()))
	if meer and (bezig or not Staat.boek.get("klaar", {}).is_empty()): andere.call(not bezig or uit)
	else:
		twee.append(_knop(bij, "speel", "Nieuw verhaal" if bezig else "Speel", "Zacht" if bezig and not uit else "", 64.0, _nieuw))
		if meer: andere.call(false)
	if kiezen: twee.append(_knop(bij, "spellen", "Mijn spellen", "Zacht", 64.0 if naast != null else 52.0, func() -> void: _open("spellen")))
	if naast != null:
		for k in twee:
			k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			k.add_theme_font_size_override("font_size", 17)
	if uit: _knop(_onder, "verder", "Nog even rondlopen", "Zacht", 56.0, func() -> void: Hoofd.nu.begin_verhaal())
	var rij := HBoxContainer.new()
	rij.add_theme_constant_override("separation", 12)
	rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onder.add_child(rij)
	var feest := not Staat.klaar_met(FEEST).is_empty()
	var spelen: bool = not Oefening.te_spelen().is_empty() and (bool(Staat.verhaal.get("intro", false)) or not Staat.boek.get("klaar", {}).is_empty())      # eerst het avontuur
	var los := _onder.get_node_or_null("kies") as Button
	var samen := spelen and los != null and los.theme_type_variation == "Zacht"      # verhalen en spelletjes naast elkaar: een rij minder, dan is er meer dal te zien
	var klein := [[rij, "ouder", "Voor grote mensen", func() -> void: _open("ouder")]]
	if feest: klein.append([rij, "feest", "Het eerste feest", _naar_feest])
	if spelen:
		klein.push_front([rij, "spelletjes", "Spelletjes", func() -> void: _open("spelletjes")])
		if samen:
			var boven := HBoxContainer.new()
			boven.add_theme_constant_override("separation", 12)
			boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_onder.add_child(boven)
			_onder.move_child(boven, los.get_index())
			los.reparent(boven, false)
			los.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			klein[0][0] = boven
		elif feest: klein[1][0] = _onder                    # drie naast elkaar past niet: de grote mensen eronder
	for q: Array in klein:
		var k := _knop(q[0], q[1], q[2], "Zacht", 48.0, q[3])
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.add_theme_font_size_override("font_size", 16)
	if samen: los.add_theme_font_size_override("font_size", 16)
	if not samen and ruim() and size.y < 800.0 and los != null and los.theme_type_variation == "Zacht" and _onder.get_child_count() > 2:      # een tablet is laag en breed: een rij minder, dan is er meer dal te zien
		_onder.remove_child(los)
		rij.add_child(los)
		rij.move_child(los, 0)
		los.custom_minimum_size.y = 52.0
		los.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		los.add_theme_font_size_override("font_size", 16)
		if rij.get_combined_minimum_size().x > vel(312.0):
			rij.remove_child(los)
			_onder.add_child(los)
			_onder.move_child(los, rij.get_index())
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
		if doe.is_valid(): doe.call())
	waar.add_child(k)
	return k

func _leg() -> void:
	var v := veilig()
	var knop := vel(312.0)
	_onder.size = Vector2(knop, 0.0)
	_onder.size = Vector2(knop, _onder.get_combined_minimum_size().y)
	_onder.position = Vector2(roundf((size.x - knop) * 0.5), v.end.y - _onder.size.y - 20.0)
	_dal.leg(size.x, size.y, _onder.position.y - 74.0)
	var top := v.position.y + (14.0 if size.y < 700.0 else 30.0)
	var breed := minf(size.x - 24.0, vel())
	var hoogst := 128.0 if not ruim() else 176.0
	_naam.toon(_titel, breed, clampf(_dal.einder() - top - 64.0, 84.0, hoogst))
	if _naam.eerste_regel() * 0.5 > size.x * 0.5 - KNOP_VOL.x and top < v.position.y + KNOP_VOL.y:      # rechtsboven legt de pagina haar knop "volledig scherm"
		top = v.position.y + KNOP_VOL.y
		_naam.toon(_titel, breed, clampf(_dal.einder() - top - 64.0, 84.0, hoogst))
	_naam.wind = 1.0 if _dal.waait else 0.0
	_naam.position = Vector2(roundf((size.x - _naam.size.x) * 0.5), top)
	if ruim() and top + _naam.size.y > _dal.wiek() + 8.0:      # weinig lucht: dan staat de naam rechts van de molen
		var links := MOLEN_RECHTS * _dal.schaal
		_naam.toon(_titel, size.x - KNOP_VOL.x - links, clampf(_dal.einder() - top - 40.0, 84.0, 150.0))
		_naam.position = Vector2(roundf(links + (size.x - KNOP_VOL.x - links - _naam.size.x) * 0.5), top)

## De dieren zitten in een groot vel. Eerst staat de titel er, dan pas halen wij dat op.
func _haal_dieren(wie: String) -> void:
	if not Hoofd.rust:
		for i in 3: await get_tree().process_frame
		if Hoofd.nu != null and Hoofd.nu._wisselt: await Hoofd.nu.gewisseld
		if not is_inside_tree(): return
	_dal.zet_held((wie if wie in DIEREN else "hond") + "@speler")

# ------------------------------------------------------------------ knoppen

func _nieuw() -> void:
	if Staat.bezig() and not Staat.is_uit():
		if _vraagje == null: _vraag()
		return
	Hoofd.nu.start(_id, "nieuw")

## Dit spel blijft, en er komt een nieuw naast.
func _ernaast() -> void:
	if _bezig: return
	_bezig = true
	var vak := _vraagje.get_child(1)
	for k in vak.get_child(0).get_children(): k.visible = k is Label
	(vak.get_child(0).get_child(0) as Label).text = MijnSpellen.TEKST["even"]
	var u: String = await MijnSpellen.maak_nieuw()
	_bezig = false
	_weg_vraag()
	if u == "ja": Hoofd.nu.begin_verhaal()
	elif u != "": _open("spellen", {"zeg": u})

## Hetzelfde spel, van voren af aan. Een kopie van hoe het was ligt nog in de bak (Voor grote mensen).
func _opnieuw(k: Button) -> void:
	if not NogEens.mag(k, "nee_ja", "Zeker weten? Tik nog eens."): return
	Spellen.naar_bak()
	Hoofd.nu.start(_id, "nieuw")

## Een blad waar een ander spel gekozen kan worden: daarna verder in dat spel, of een titel die weer klopt.
func _open(blad: String, g := {}) -> void:
	var merk := str(Spellen.lijst())
	var u: Dictionary = await Hoofd.nu.vraag(blad, g)
	if not is_inside_tree() or Hoofd.nu.scherm != self: return
	if u.get("speel", false): Hoofd.nu.begin_verhaal()
	elif str(Spellen.lijst()) != merk: Hoofd.nu.ga("titel")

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
	_knop(kolom, "ja", "Ja, bewaar het", "", 64.0, _ernaast)
	var nee := _knop(kolom, "nee", "Nee, begin opnieuw", "Zacht", 52.0, Callable())
	nee.pressed.connect(_opnieuw.bind(nee))
	_knop(kolom, "toch", "Toch verder spelen", "Zacht", 52.0, func() -> void: Hoofd.nu.begin_verhaal())
	for k: String in ["nee", "toch"]: kolom.get_node(k).add_theme_font_size_override("font_size", 18)
	Geluid.speel("blad")

func _weg_vraag() -> void:
	if _vraagje != null: _vraagje.queue_free()
	_vraagje = null

func terug() -> bool:
	if _vraagje == null: return false
	if not _bezig: _weg_vraag()
	return true

func _naar_feest() -> void:
	var k := Staat.klaar_met(FEEST)
	Hoofd.nu.ga("einde", {"aflevering": FEEST, "lintjes": int(k.get("lintjes", 0)), "speler": str(k.get("speler", "hond")), "dader": str(k.get("dader", "")), "nogeens": true})

# ------------------------------------------------------------------ tikken op het dal

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	if _vraagje != null:
		if not _bezig: _weg_vraag()
		return
	if _dal.tik(e.position) == "komma": _komma_zegt()

## Komma vertelt hoe het met zijn oren gaat: zo zie je of het spel je al kan horen.
func oor_tekst() -> String:
	if Oor.tikken_mag and (Oor.liever_tikken() or Oor.nu == "geen"): return "Lees maar. Tik dan op de zin."
	if Oor.nu == "geen": return "Mijn oren doen het nog niet."
	if Oor.nu in ["laadt", "uit"]: return "Mijn oren worden nog wakker."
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
