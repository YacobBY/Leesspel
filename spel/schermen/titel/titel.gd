# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het begin: Klaverdal, de naam van het gekozen verhaal in de lucht, en onder het dal een rij kaartjes: een per verhaal, met een nummer. Het gekozen
## kaartje zit als tabblad vast aan de grote knop. Beginnen kan meteen; het oor wordt intussen wakker.
##   begin({"gekozen": id})      mag leeg: dan kiest het zelf (_eerste)
## Kiezen verandert niets aan wat er bewaard is en haalt niets op; dat doet pas de grote knop. Wel wisselt het dal mee van jaargetijde (`jaar` en `nacht` in
## verhaal/index.json; de platen zitten in het eerste pakket). Waait het in het gekozen verhaal nog niet, dan ook hier niet.
## Ligt het spel als een boek open (Hoofd.boek), dan is het dal de linkerbladzij, met de naam in de lucht, en staat de rest rechts: daar zijn de verhalen een
## inhoudsopgave (inhoud.gd in plaats van strook.gd).
## Knoppen: afl_<id> (kiezen), foto en de grote knop: speel (nieuw), verder (bezig) of nogeens (uit); opnieuw (naast verder), mijn_dier, spelletjes (zodra er een
## verhaal begonnen is), ouder. In het vakje bij opnieuw: ja (bewaar dit spel, er komt een nieuw naast), nee (de tweede keer heet hij nee_ja: opnieuw beginnen in
## dit spel), toch. In het vakje bij nogeens: nieuw, rond (nog even rondlopen), feest (het feest van verhaal 1 nog eens zien).

const DalBeeld := preload("res://schermen/titel/dal.gd")
const Naambord := preload("res://schermen/titel/naambord.gd")
const Strook := preload("res://schermen/titel/strook.gd")
const Inhoud := preload("res://schermen/titel/inhoud.gd")
const KiesDier := preload("res://schermen/kiesdier/kiesdier.gd")
const MijnSpellen := preload("res://schermen/spellen/spellen.gd")
const DIEREN := ["hond", "poes", "konijn", "vos"]
const VRAAG := "Wil je dit spel bewaren?"
const NIET_HIER := "Zonder internet kan ik dit verhaal niet halen."
const PX := PixelVak.PX
const VOL := Vector2(56.0, 59.0)         ## zoveel css-pixels neemt "volledig scherm" van de pagina rechtsboven (web/shell.html, #vol)
const BOVEN_TAB := 78.0                  ## zoveel boven het tabblad ligt de rand van de heuvel (web/shell.html rekent dit na): dan staat Komma vrij van de kop op het tabblad
const BOVEN_TAB_RUIM := 90.0             ## op een tablet zijn jij en Komma groter
const HOGER := 8.0                       ## zoveel rijen staan zij hier hoger op de heuvel dan in de film
const HOGER_RUIM := 12.0
const RIJ_BOEK := 188.0                  ## in het boek staat deze rij van het dal boven in de plaat (ook in web/shell.html)
const FEEST := "aflevering1"             ## het strandfeest dat je nog eens mag bekijken
const DUBBEL_MS := 350                   ## een dubbele tik op een kaartje kiest, en speelt nog niet
const VERS_MS := 600                     ## een dubbele tik op een knop opent zijn vakje, en sluit het niet meteen weer
const WISSEL_S := 0.28                   ## zo lang vervloeit het ene jaargetijde in het andere, in
const TREDEN := 4

var _beeld := Control.new()              ## het dal; in het boek is dat de linkerbladzij, en daar steekt niets uit
var _lucht := Control.new()              ## dezelfde plek, voor de naam: die hangt voor de dieren langs
var _hoog := Control.new()               ## alles hierin ligt boven de dieren; die hebben zelf een hoge z_index
var _dal: DalBeeld
var _vorig: _Vorig                       ## het dal van daarnet, dat nog over het nieuwe heen ligt
var _wissel_s := -1.0                    ## s tot het dal wisselt; onder nul: het klopt al
var _naam := Naambord.new()
var _strook: Strook
var _rustig := HBoxContainer.new()
var _dier := Button.new()
var _vakje: Control
var _vakje_om := ""                      ## het verhaal van het vakje
var _vakje_ms := 0
var _naast_mag := false                  ## de vinger die nu naast het vakje ligt mag het sluiten
var _bezig := false                      ## er wordt een nieuw spel gemaakt, of een verhaal gehaald: tot dat klaar is telt een tik niet
var _wolkje: Ballon                      ## wat Komma zegt
var _kopje: Paneel.Kop                    ## en in het boek zijn kop erbij, want daar staat het op de andere bladzij
var _wolk_s := 0.0
var _verhalen: Array = []
var _stand := {}                         ## id -> "", "bezig" of "uit"
var _id := ""                            ## het gekozen verhaal
var _held := ""
var _weer := {}                          ## id -> [jaargetijde, nacht, waait het]: is dat bij twee verhalen gelijk, dan blijft het dal zoals het is
var _keus_ms := -DUBBEL_MS
var _kijk_s := 0.0

## Het vorige dal, een keer getekend op zijn eigen kunstpixels: een plaatje dat in een paar treden verdwijnt.
class _Vorig extends TextureRect:
	var _t := 0.0
	func _init(dal: DalBeeld, breed: float, hoog: float) -> void:
		var v := SubViewport.new()
		v.size = Vector2i(int(DalBeeld.BREED), ceili(hoog / dal.schaal))
		v.set("disable_3d", true)
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(v)
		dal.position = Vector2(0.0, roundf(dal.position.y / dal.schaal))
		dal.scale = Vector2.ONE
		dal.process_mode = Node.PROCESS_MODE_DISABLED
		v.add_child(dal)
		texture = v.get_texture()
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 6
		size = Vector2(breed, v.size.y * breed / DalBeeld.BREED)
	func _process(delta: float) -> void:
		_t += minf(delta, 0.05)
		modulate.a = 1.0 - floorf(_t / WISSEL_S * TREDEN + 1.0) / (TREDEN + 1.0)
		if _t >= WISSEL_S: queue_free()

func bladzij() -> String: return "heel"

func begin(g: Dictionary) -> void:
	_verhalen = Hoofd.verhalen()
	Pakket.vraag_kas()
	_bekijk()
	_id = str(g.get("gekozen", ""))
	if not _stand.has(_id): _id = _eerste()
	var eigen := mijn_dier()
	_held = eigen if eigen in DIEREN else "hond" if eigen != "" else str(DIEREN.pick_random())
	_hoog.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 5
	_hoog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for c: Control in [_beeld, _hoog, _lucht]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_beeld)
	add_child(_hoog)
	_hoog.add_child(_lucht)
	_lucht.add_child(_naam)
	_maak_strook()
	_rustig.add_theme_constant_override("separation", 8)
	_rustig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hoog.add_child(_rustig)
	var al: bool = bool(Staat.verhaal.get("intro", false)) or not Staat.boek.get("klaar", {}).is_empty() or _stand.keys().any(func(id: String) -> bool: return _stand[id] != "" and not loopt(id))
	if not Oefening.te_spelen().is_empty() and al:              # eerst het avontuur
		_knop(_rustig, "spelletjes", "Spelletjes", "Zacht", 48.0, func() -> void: _open("spelletjes"))
	_knop(_rustig, "ouder", "Voor grote mensen", "Zacht", 48.0, func() -> void: _open("ouder"))
	for k: Button in _rustig.get_children():
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.add_theme_font_size_override("font_size", 17)
		for w: String in ["normal", "hover", "pressed", "focus"]:              # smallere randen: dan zijn ze op een telefoon even breed
			k.add_theme_stylebox_override(w, PixelVak.maak(Stijl.PAPIER if w != "pressed" else Stijl.PAPIER.lerp(Stijl.RAND, 0.14), Stijl.RAND, Vector2(6, 8), 3 if w != "pressed" else 0))
	_dier.name = "mijn_dier"
	_dier.theme_type_variation = "Rond"
	_dier.focus_mode = Control.FOCUS_NONE
	_dier.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dier.visible = eigen != "" or Spellen.te_kiezen()      # ook in een leeg spel: daar staan de andere spellen achter
	_dier.pressed.connect(_op_dier)
	_dier.draw.connect(func() -> void: Strook.kop(_dier, _held, _dier.size.x * 0.5 / PX, _dier.size.y / PX - (5.0 if not Hoofd.boek else 4.0) + 2.0 * float(_dier.is_pressed()), true))
	_hoog.add_child(_dier)
	_maak_dal()
	_zet_strook()
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Brug.bericht.connect(_op_bericht)
	_leg()
	_strook.kom_op()
	_haal_dieren()

## De rij kaartjes, of in het boek de inhoudsopgave. Draait het toestel, dan komt de andere ervoor in de plaats.
func _maak_strook() -> void:
	var oud := _strook
	_strook = Inhoud.new() if Hoofd.boek else Strook.new()
	_strook.tikt.connect(_op_strook)
	_hoog.add_child(_strook)
	_hoog.move_child(_strook, 1)
	if oud == null: return
	_zet_strook()
	_strook.stil = oud.stil
	oud.hide()
	oud.queue_free()

func _knop(waar: Control, id: String, tekst: String, soort: String, hoog: float, doe: Callable) -> Button:
	var k := Button.new()
	k.name = id
	k.text = tekst
	k.theme_type_variation = soort
	k.custom_minimum_size.y = hoog
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		if doe.is_valid(): doe.call())
	waar.add_child(k)
	return k

# ------------------------------------------------------------------ hoe een verhaal ervoor staat

## Is dit het verhaal dat nu loopt (of net uit is)?
static func loopt(id: String) -> bool:
	return Staat.bezig() and Hoofd.verhaal_nu() == id

## Is er een plek om naar terug te gaan? Een verhaal dat lang geleden uit was begint gewoon opnieuw.
static func ligt_er(id: String) -> bool:
	return loopt(id) or not Staat._ligt_er(id).is_empty()

## "" (nieuw), "bezig" of "uit".
static func stand_van(id: String) -> String:
	if loopt(id): return "uit" if Staat.is_uit() else "bezig"
	var v: Dictionary = Staat._ligt_er(id).get("verhaal", {})
	if not v.is_empty() and not bool(v.get("klaar", false)): return "bezig"
	return "uit" if not v.is_empty() or not Staat.klaar_met(id).is_empty() else ""

static func mijn_dier() -> String:
	var d := str(Staat.boek.get("speler", ""))
	return d if d != "" else str(Staat.verhaal.get("speler", ""))

func _bekijk() -> void:
	for a: Dictionary in _verhalen:
		var id := str(a["id"])
		_stand[id] = stand_van(id)
		var waait := true
		if id == FEEST and _stand[id] == "bezig": waait = Staat.heeft("wind_terug") if loopt(id) else bool(Staat._ligt_er(id).get("vlaggen", {}).get("wind_terug", false))
		_weer[id] = [str(a.get("jaar", "")), bool(a.get("nacht", false)), waait]

## Het teken op een kaartje: moet het pakket nog komen, dan gaat dat voor.
func _soort(id: String) -> String:
	return str(_stand[id]) if Pakket.op_toestel(id) else "wolk" if Pakket.net else "geen"

## Welk verhaal er klaarstaat: dat loopt, en anders het eerste dat half aan de kant ligt, dat waar je net aan wilde beginnen, het eerste nieuwe, of het eerste.
func _eerste() -> String:
	var nu := Hoofd.verhaal_nu()
	if _stand.has(nu) and (not Hoofd.dwing.is_empty() or _stand[nu] == "bezig"): return nu
	for id: String in _stand: if _stand[id] == "bezig": return id
	if _stand.get(nu, "uit") == "" and str(Staat.verhaal.get("aflevering", "")) == nu: return nu
	for id: String in _stand: if _stand[id] == "": return id
	return str(_stand.keys()[0]) if not _stand.is_empty() else ""

func _verhaal(id: String) -> Dictionary:
	for a: Dictionary in _verhalen: if a["id"] == id: return a
	return {}

func _nr(id: String) -> int: return _stand.keys().find(id)

# ------------------------------------------------------------------ het dal

func _maak_dal() -> void:
	var w: Array = _weer.get(_id, ["", false, true])
	Platen.zet_jaar(w[0])
	_dal = DalBeeld.new()
	_dal.set_meta("weer", w)
	_beeld.add_child(_dal)
	_beeld.move_child(_dal, 0)
	_dal.begin(w[2], int(Staat.klaar_met(_id).get("lintjes", 3)))
	if w[1]: _dal.zet_nacht(1.0)
	_dal.vlaagt.connect(_naam.vlaag)

## 's Nachts is het papier van het boek mee wat donkerder (Boek).
func boeklicht() -> Array: return Boek.AVOND if _dal != null and _dal.get_meta("weer")[1] else Boek.DAG

## Het andere jaargetijde schuift niet: het oude dal ligt nog even als plaatje over het nieuwe heen, en verdwijnt.
func _wissel_dal() -> void:
	_wissel_s = -1.0
	if _dal.get_meta("weer") == _weer[_id]: return
	var oud := _dal
	var hier := oud.held != ""
	_maak_dal()
	_dal.zoals(oud)
	if is_instance_valid(_vorig): _vorig.queue_free()
	_beeld.remove_child(oud)
	if Hoofd.rust: oud.queue_free()
	else:
		_vorig = _Vorig.new(oud, _beeld.size.x, _beeld.size.y)
		_beeld.add_child(_vorig)
	_leg()
	if hier: _dal.zet_held(_held + "@speler", false)
	if not Hoofd.rust: _dal.vlaag()

## De dieren zitten in een groot vel. Eerst staat de titel er, dan pas halen wij dat op.
func _haal_dieren() -> void:
	if not Hoofd.rust:
		for i in 3: await get_tree().process_frame
		if Hoofd.nu != null and Hoofd.nu._wisselt: await Hoofd.nu.gewisseld
		if not is_inside_tree(): return
	_strook.los()
	_dal.zet_held(_held + "@speler")

# ------------------------------------------------------------------ alles op zijn plaats

func _leg() -> void:
	if (_strook is Inhoud) != Hoofd.boek: _maak_strook()
	var hier := Hoofd.links if Hoofd.boek else Rect2(Vector2.ZERO, size)
	for c: Control in [_beeld, _lucht]:
		c.position = hier.position
		c.size = hier.size
		c.clip_contents = Hoofd.boek
	if _vakje != null: _leg_vak()
	if Hoofd.boek:
		_leg_rechts()
		return
	var v := veilig()
	var krap := size.y < 760.0
	var breed := floori(vel(344.0) / PX)
	var onder := v.end.y - (12.0 if krap else 20.0)
	var rij := breed * PX if _rustig.get_child_count() > 1 else 200.0
	_rustig.size = Vector2(rij, 48.0)
	_rustig.position = Vector2(roundf((size.x - rij) * 0.5), roundf(onder - 48.0))
	_strook.size = size
	_strook.leg(floori((onder - 48.0 - (8.0 if krap else 12.0)) / PX), breed, 48 if krap else 54, Strook.fotomaat(ruim(), size.y, _verhalen.size(), breed), 16 if ruim() else 8)
	_dal.leg(size.x, size.y, _strook.tab_top() - (BOVEN_TAB_RUIM if ruim() else BOVEN_TAB), DalBeeld.VOET - (HOGER_RUIM if ruim() else HOGER))
	_dier.size = Vector2(52, 52)
	_dier.position = v.position + Vector2(8.0, 10.0)
	_leg_naam(true)

## De rechterbladzij: je dier en een slinger bovenaan, dan de verhalen, en onderaan rustig de rest. Rechtsboven blijft vrij voor "volledig scherm".
func _leg_rechts() -> void:
	var r := Hoofd.rechts
	var boven := Hoofd.randen[1]
	var onder := r.end.y - Hoofd.randen[3] - 12.0
	var links := Inhoud.LINKS * PX
	var breed := (floori(r.size.x / PX) - Inhoud.LINKS - Inhoud.RECHTS) * PX
	_rustig.size = Vector2(breed if _rustig.get_child_count() > 1 else 200.0, 48.0)
	_rustig.position = Vector2(roundf(r.position.x + links + (breed - _rustig.size.x) * 0.5), onder - 48.0)
	_dier.size = Vector2(48, 48)
	_dier.position = Vector2(r.position.x + links, boven + 4.0)
	_strook.position = r.position
	_strook.size = r.size
	_strook.hoekje = _dier.visible
	_strook.leg_neer(ceili((boven + 54.0) / PX), floori((onder - 48.0 - 8.0) / PX))
	_dal.leg(_beeld.size.x, _beeld.size.y, (DalBeeld.HEUVEL + 34.0 - RIJ_BOEK) * _beeld.size.x / DalBeeld.BREED)
	_leg_naam(true)

## De naam is zo groot als er lucht is, en komt niet achter een knop of voor de vlieger; op een tablet ook niet voor de wieken en het licht van de vuurtoren,
## want die staan daar tot bovenaan. Er zijn een paar plekken (bovenaan, onder de knoppen, naast de molen), en de plek waar hij het grootst wordt telt.
func _leg_naam(meteen := false) -> void:
	var v := veilig() if not Hoofd.boek else Rect2(0.0, Hoofd.randen[1], _beeld.size.x, _beeld.size.y - Hoofd.randen[1] - Hoofd.randen[3])
	var maat := _beeld.size
	var ruim_ := maat.x >= TABLET
	var vol := (VOL * Hoofd.css).max(Vector2.ZERO)
	var weg: Array[Rect2] = [Rect2(v.end.x - vol.x, v.position.y, vol.x, vol.y), _dal.vlieger_vlak(true)]
	if Hoofd.boek: weg.remove_at(0)                              # de knoppen staan op de andere bladzij
	elif _dier.visible: weg.append(Rect2(v.position, Vector2(62.0, 64.0)))
	var titel := str(_verhaal(_id).get("titel", ProjectSettings.get_setting("application/config/name")))
	var top := v.position.y + (14.0 if maat.y < 760.0 else 30.0)
	var plekken := [Vector2(12.0, top), Vector2(12.0, v.position.y + 60.0)]
	if ruim_:
		weg.append_array([_dal.wieken_vlak(), _dal.toren_vlak()] as Array[Rect2])
		plekken = range(6).map(func(i: int) -> Vector2: return Vector2(lerpf(12.0, _dal.wieken_vlak().end.x, i / 5.0), top))
	var best := []
	for p: Vector2 in plekken:
		var breed := minf(maat.x - 12.0 - p.x, vel() if not Hoofd.boek else maat.x - 48.0)
		var waar := Vector2(roundf((p.x + maat.x - 12.0 - breed) * 0.5), p.y)
		var hoogst := clampf(_dal.einder() - p.y - 64.0, 84.0, 128.0) if not ruim_ else 134.0
		var hier: Array[Rect2] = []
		hier.assign(weg.map(func(r: Rect2) -> Rect2: return Rect2(r.position - waar, r.size)))
		var past_ := Naambord.past(titel, breed, hoogst, hier)
		if best.is_empty() or past_ > best[0] + (0 if ruim_ else 3): best = [past_, waar, breed, hoogst, hier]      # op een telefoon ligt de tweede plek half voor de molen: alleen als het echt scheelt
	_naam.toon(titel, best[2], best[3], best[4])
	_naam.position = best[1]
	_naam.wind = 1.0 if _weer[_id][2] else 0.0
	_dal.vlieger_onder(_naam.position.y + _naam.size.y if ruim_ else 0.0, meteen)
	if _dal.get_meta("weer") != _weer[_id]: return                # het dal van het vorige verhaal: dat staat stil tot het weg is
	var maan := _naam.position.y + _naam.size.y + 20.0 * _dal.schaal      # 's nachts hangt de maan onder de naam, of er is geen plaats voor haar
	_dal.zet_maan(maan if maan < _dal.einder() - 50.0 * _dal.schaal else NAN)

# ------------------------------------------------------------------ de kaartjes en de grote knop

func _zet_strook() -> void:
	_strook.dier = _held if mijn_dier() != "" else ""
	_strook.zet(_verhalen.map(func(a: Dictionary) -> Dictionary: return {"id": str(a["id"]), "titel": str(a["titel"]), "nummer": int(a["nummer"]), "soort": _soort(str(a["id"])), "uit": _stand[str(a["id"])] == "uit"}), _nr(_id))
	_zet_knop()

func _zet_knop() -> void:
	var naam := str(Staat.wie.get("naam", ""))
	var k: Dictionary = {"": {"naam": "speel", "tekst": "Speel"}, "uit": {"naam": "nogeens", "tekst": "Speel nog eens"},
		"bezig": {"naam": "verder", "tekst": "Verder als " + naam if naam != "" and Spellen.te_kiezen() else "Verder spelen", "opnieuw": true}}[_stand[_id]]
	k["dicht"] = _soort(_id) == "geen"
	_strook.knop = k

func _op_strook(naam: String, nr: int) -> void:
	if _vakje != null or _bezig: return
	match naam:
		"kaart": kies(str(_stand.keys()[nr]))
		"foto": if Time.get_ticks_msec() - _keus_ms >= DUBBEL_MS or Hoofd.rust: _speel()
		"knop": _speel()
		"opnieuw":
			Geluid.speel("tik")
			_vraag()

## Een ander verhaal: het tabblad, de knop en de naam meteen, en dan het dal.
func kies(id: String) -> void:
	if id == _id or not _stand.has(id): return
	_id = id
	_keus_ms = Time.get_ticks_msec()
	Geluid.speel("tik")
	_strook.kies(_nr(id))
	_zet_knop()
	_leg_naam()
	_naam.val()
	if is_instance_valid(_vorig): _vorig.queue_free()
	if Hoofd.rust: _wissel_dal()
	else: _wissel_s = Strook.RIJ_S

func _speel() -> void:
	if _vakje != null or _bezig: return
	Geluid.speel("tik")
	if _soort(_id) == "geen":                                # geen internet: Komma zegt het, en het dichtstbijzijnde verhaal dat het wel doet wipt op
		_komma_zegt(NIET_HIER)
		var hier := _nr(_id)
		var kan := range(_stand.size()).filter(func(i: int) -> bool: return Pakket.op_toestel(str(_stand.keys()[i])))
		kan.sort_custom(func(a: int, b: int) -> bool: return absi(a - hier) < absi(b - hier))
		if not kan.is_empty(): _strook.wip(kan[0])
		return
	if _stand[_id] == "uit" and (ligt_er(_id) or _is_feest()): _vraag_uit()
	else: _start("verder" if _stand[_id] == "bezig" else "nieuw")

func _is_feest() -> bool: return _id == FEEST and not Staat.klaar_met(FEEST).is_empty()

func _start(hoe: String) -> void:
	if _bezig: return
	_bezig = true
	if hoe == "verder" and loopt(_id): await Hoofd.nu.begin_verhaal()
	else: await Hoofd.nu.start(_id, hoe)
	_bezig = false

func _op_bericht(soort: String, _b: Dictionary) -> void:
	if soort == "pakketten": _ververs.call_deferred()

## Is er een pakket binnengekomen of het internet weg, dan verandert het teken.
func _ververs() -> void:
	for i in _stand.size():
		var s := _soort(str(_stand.keys()[i]))
		if _strook.kaarten[i]["soort"] == s: continue
		_strook.zet_soort(i, s)
		if i == _nr(_id): _zet_knop()

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or _vakje != null or Hoofd.nu.blad() != null or Hoofd.nu._wisselt: return
	var stap: int = {KEY_LEFT: -1, KEY_RIGHT: 1}.get(e.keycode, 0) if not Hoofd.boek else {KEY_LEFT: -1, KEY_UP: -1, KEY_RIGHT: 1, KEY_DOWN: 1}.get(e.keycode, 0)
	if stap != 0 and _nr(_id) + stap in range(_stand.size()): kies(str(_stand.keys()[_nr(_id) + stap]))
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER]: _speel()
	elif stap == 0: return
	get_viewport().set_input_as_handled()

# ------------------------------------------------------------------ je dier, en de bladen

func _op_dier() -> void:
	if _vakje != null or _bezig: return
	Geluid.speel("tik")
	if Spellen.te_kiezen(): _open("spellen")
	elif await KiesDier.ander() and is_inside_tree():
		_held = mijn_dier()
		_dier.queue_redraw()
		_zet_strook()
		_dal.zet_held(_held + "@speler", false)

## Een blad waar een ander spel gekozen kan worden: daarna verder in dat spel, of een titel die weer klopt.
func _open(blad: String, g := {}) -> void:
	var merk := str(Spellen.lijst())
	var u: Dictionary = await Hoofd.nu.vraag(blad, g)
	if not is_inside_tree() or Hoofd.nu.scherm != self: return
	if u.get("speel", false): Hoofd.nu.begin_verhaal()
	elif str(Spellen.lijst()) != merk: Hoofd.nu.ga("titel")

# ------------------------------------------------------------------ het vakje

## Een klein vakje midden op het scherm: een kop en een paar knoppen, [naam, tekst, soort, wat hij doet]. Een tik ernaast sluit het. De tweede tik van een dubbele
## tik telt niet: niet ernaast, en ook niet op de knop die daar nu ligt.
func _leg_vakje(kop: String, knoppen: Array) -> void:
	_vakje_om = _id
	_vakje_ms = Time.get_ticks_msec()
	_naast_mag = false
	_vakje = CenterContainer.new()
	_vakje.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 2
	_vakje.mouse_filter = Control.MOUSE_FILTER_STOP
	_vakje.gui_input.connect(_naast)
	_vakje.draw.connect(func() -> void: _vakje.draw_rect(Rect2(Vector2.ZERO, _vakje.size), Color(Stijl.INKT, 0.35)))
	add_child(_vakje)
	_leg_vak()
	var vak := PanelContainer.new()
	vak.custom_minimum_size.x = 300.0
	_vakje.add_child(vak)
	var kolom := VBoxContainer.new()
	kolom.name = "kolom"
	kolom.add_theme_constant_override("separation", 14)
	vak.add_child(kolom)
	var t := Label.new()
	t.text = kop
	t.theme_type_variation = "Dier"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kolom.add_child(t)
	for q: Array in knoppen:
		var k := _knop(kolom, q[0], q[1], q[2], 64.0 if q[2] == "" else 52.0, func() -> void: if not _vers(): q[3].call())
		if q[2] != "": k.add_theme_font_size_override("font_size", 18)
	_strook.stil = true
	Geluid.speel("blad")

## In het boek ligt het alleen over de rechterbladzij.
func _leg_vak() -> void:
	if Hoofd.boek:
		_vakje.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_vakje.position = Hoofd.rechts.position
		_vakje.size = Hoofd.rechts.size
	else: _vakje.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

## Naast het vakje. Weg gaat het bij het loslaten, anders raakt de vinger ook wat eronder ligt; en alleen als hij er na VERS_MS neerkwam.
func _naast(e: InputEvent) -> void:
	if not e is InputEventMouseButton: return
	if e.pressed: _naast_mag = not _vers()
	elif _naast_mag and not _bezig: _weg_vakje()

func _vers() -> bool: return not Hoofd.rust and Time.get_ticks_msec() - _vakje_ms < VERS_MS

func _weg_vakje() -> void:
	if _vakje != null: _vakje.queue_free()
	_vakje = null
	_vakje_om = ""
	_strook.stil = false

## Opnieuw, midden in een verhaal: eerst vragen of dit spel moet blijven.
func _vraag() -> void:
	_leg_vakje(VRAAG, [["ja", "Ja, bewaar het", "", _ernaast], ["nee", "Nee, begin opnieuw", "Zacht", _opnieuw], ["toch", "Toch verder spelen", "Zacht", _uit_vakje.bind("verder")]])

## Het verhaal is uit: opnieuw, of wat er nog te zien is.
func _vraag_uit() -> void:
	var k := [["nieuw", "Begin opnieuw", "", _uit_vakje.bind("nieuw")]]
	if ligt_er(_id): k.append(["rond", "Nog even rondlopen", "Zacht", _uit_vakje.bind("verder")])
	if _is_feest(): k.append(["feest", "Het eerste feest", "Zacht", _naar_feest])
	_leg_vakje(str(_verhaal(_id)["titel"]), k)

func _uit_vakje(hoe: String) -> void:
	if _bezig: return
	_weg_vakje()
	_start(hoe)

## Dit spel blijft, en er komt een nieuw naast.
func _ernaast() -> void:
	if _bezig: return
	_bezig = true
	var kolom := _vakje.find_child("kolom", true, false)
	for k in kolom.get_children(): k.visible = k is Label
	(kolom.get_child(0) as Label).text = MijnSpellen.TEKST["even"]
	var u: String = await MijnSpellen.maak_nieuw()
	_bezig = false
	_weg_vakje()
	if u == "ja": _start("nieuw")
	elif u != "": _open("spellen", {"zeg": u})

## Hetzelfde spel, van voren af aan. Een kopie van hoe het was ligt nog in de bak (Voor grote mensen).
func _opnieuw() -> void:
	if _bezig or not NogEens.mag(_vakje.find_child("nee*", true, false) as Button, "nee_ja", "Zeker weten? Tik nog eens."): return
	Spellen.naar_bak()
	_uit_vakje("nieuw")

func _naar_feest() -> void:
	var k := Staat.klaar_met(FEEST)
	Hoofd.nu.ga("einde", {"aflevering": FEEST, "lintjes": int(k.get("lintjes", 0)), "speler": str(k.get("speler", "hond")), "dader": str(k.get("dader", "")), "nogeens": true})

func terug() -> bool:
	if _vakje == null: return false
	if not _bezig: _weg_vakje()
	return true

# ------------------------------------------------------------------ tikken op het dal

func _gui_input(e: InputEvent) -> void:
	if _vakje != null and Hoofd.boek: _naast(e)                       # een tik op de plaat is ook naast het vakje
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	if not Rect2(_beeld.position, _beeld.size).has_point(e.position): return
	if _vakje == null and _dal.tik(e.position - _beeld.position) == "komma": _komma_zegt(oor_tekst())

## Komma vertelt hoe het met zijn oren gaat: zo zie je of het spel je al kan horen.
func oor_tekst() -> String:
	if Oor.tikken_mag and (Oor.liever_tikken() or Oor.nu == "geen"): return "Lees maar. Tik dan op de zin."
	if Oor.nu == "geen": return "Mijn oren doen het nog niet."
	if Oor.nu in ["laadt", "uit"]: return "Mijn oren worden nog wakker."
	return "Ik kan je horen lezen!"

func _komma_zegt(tekst: String) -> void:
	if _wolkje == null:
		_kopje = Paneel.Kop.new()
		_kopje.disabled = true
		_kopje.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_kopje.size = Vector2(72, 64)
		_kopje.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 4
		add_child(_kopje)
		_wolkje = Ballon.maak("", 0.5, false)
		_wolkje.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 4
		_wolkje.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_wolkje)
	_wolkje.zeg(tekst)
	_wolkje.show()
	_wolk_s = 3.5

func _process(delta: float) -> void:
	if _wissel_s >= 0.0:
		_wissel_s -= minf(delta, 0.05)
		if _wissel_s < 0.0: _wissel_dal()
	_kijk_s -= delta
	if _kijk_s < 0.0:                                        # een pakket dat op de achtergrond binnenkwam meldt zich niet
		_kijk_s = 0.5
		_ververs()
	_rustig.modulate.a = 1.0
	if _wolkje == null: return
	_kopje.visible = _wolkje.visible and Hoofd.boek
	if not _wolkje.visible: return
	_wolk_s -= delta
	if _wolk_s <= 0.0: _wolkje.hide()
	if Hoofd.boek:
		_leg_wolkje()
		return
	_wolkje.links = false
	_wolkje.punt = 0.5
	_wolkje.size = Vector2(228.0, 0.0)          # de hoogte volgt pas een beeld later uit de breedte
	var k: Rect2 = _dal.vlakken().get("komma", Rect2(size * 0.5, Vector2.ZERO))
	_wolkje.position = Vector2(clampf(k.get_center().x - _wolkje.size.x * 0.5, 12.0, size.x - _wolkje.size.x - 12.0), k.position.y - _wolkje.size.y - 14.0).round()

## In het boek ligt er niets over de plaat: Komma zegt het onder aan de rechterbladzij, waar anders de rustige knoppen staan.
func _leg_wolkje() -> void:
	var r := Hoofd.rechts
	var onder := r.end.y - Hoofd.randen[3]
	_rustig.modulate.a = 0.0
	_kopje.position = Vector2(r.position.x + 12.0, onder - _kopje.size.y)
	_wolkje.links = true
	_wolkje.punt = 0.6
	_wolkje.size = Vector2(r.size.x - 72.0 - 38.0, 0.0)
	_wolkje.position = Vector2(_kopje.position.x + 82.0, onder - 10.0 - _wolkje.size.y).round()

func stand() -> Dictionary:
	var soorten := {}
	for k: Dictionary in _strook.kaarten: soorten[k["id"]] = k["soort"]
	return {"tekst": _wolkje.tekst() if _wolkje != null and _wolkje.visible else "", "titel": str(_verhaal(_id).get("titel", "")), "gekozen": _id, "verhalen": soorten,
		"vakje": _vakje_om, "waait": _dal.waait, "held": _dal.held, "dier": mijn_dier()}

func vlakken() -> Dictionary:
	var uit: Dictionary = _dal.vlakken() if _vakje == null else {}
	if not Hoofd.boek: return uit
	for id: String in uit.keys():                                # wat buiten de plaat valt is niet te zien
		var q := Rect2(uit[id].position + _beeld.position, uit[id].size).intersection(Hoofd.links)
		if q.has_area(): uit[id] = q
		else: uit.erase(id)
	return uit
