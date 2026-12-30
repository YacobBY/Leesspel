# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofd
extends Control
## De hoofdscene: toont een scherm (schermen/<naam>/<naam>.tscn), wisselt met een korte overgang, en legt er bladen overheen.
##
##   await Hoofd.nu.ga("wereld", {"plek": "vijver"})                        # ander scherm
##   var u: Dictionary = await Hoofd.nu.vraag("lezen", {"zinnen": [...]})   # blad erover, tot het klaar is
##   Hoofd.nu.scherm / Hoofd.nu.blad()                                      # wat er nu staat (blad: het bovenste, of null)

signal gewisseld(naam: String)
## Een nieuw scherm hangt er en heeft zijn begin() gehad, maar het doek is nog dicht: het moment om er iets op te hangen.
signal opgebouwd(scherm: Scherm)
signal randen_veranderd()
## Het scherm is gedraaid of een ander formaat: `boek`, `links` en `rechts` kloppen al, en elk scherm heeft zijn nieuwe plek.
signal gedraaid()

const OVERGANG := 0.11          ## s dicht en s open; laden kost er 0,03 tot 0,05 bij
const STAPPEN := 4              ## in vier treden, dat past bij de pixels
## De regie die "Speel" start; de verhalen zelf zijn gegevens in spel/verhaal/<aflevering>/. ?verhaal=proef (debug) start het proefje.
const VERHAAL := "res://kern/verhaal.gd"
const PROEFVERHAAL := "res://verhaal/proef/proef.gd"

static var nu: Hoofd
## Links, boven, rechts, onder: cameragat en veegbalk, in eenheden.
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]
## Liggend (een tablet op zijn kant, een laptop) is het spel een opengeslagen boek: `links` ligt de plaat, 3 bij 4 en zo hoog als het scherm, `rechts` de
## bladzij waar het kind leest, zo breed als een telefoon. Elk scherm en elk blad krijgt een bladzijde als zijn hele scherm (Scherm.bladzij) en merkt er
## verder niets van: het rekent met zijn eigen `size`. Staat het toestel rechtop, dan is `boek` false, zijn de twee leeg en is alles het hele scherm.
static var boek := false
static var links := Rect2()
static var rechts := Rect2()
const LIGT := 1.25              ## zoveel breder dan hoog: dan ligt het (web/shell.html rekent met hetzelfde getal)
const SMALST := 352.0           ## en smaller ook niet: dan passen de zinnen er niet op
const KIER := 8.0               ## zoveel is er aan elke kant minstens van de kaft te zien, als het kan: anders is het geen boek maar een scherm in tweeen
const BLADZIJ := 456.0          ## breder wordt de rechterbladzij niet; dat blijft onder Scherm.TABLET, dus een blad legt zich daar als op een telefoon
## Zoveel eenheden is een css-pixel van de pagina (haar knop "volledig scherm" is in css-pixels).
static var css := 1.0
## Zonder overgangen en wachttijden: voor tests en voor ?rust=1.
static var rust := false
## De automatische speler mag meekijken en de loting kiezen: altijd in een debug-export, met ?proef=1 ook in de gewone. Zo speelt hij wat het
## kind krijgt. Een andere stand laden of een scherm openen van buiten kan alleen in een debug-export.
static var proef := OS.is_debug_build()

## ?verhaal= in een proef: deze verhalen doen mee, ook als ze nog niet af zijn; Speel begint bij het eerste.
static var dwing: PackedStringArray = []

var al_gezien := ""             ## de aflevering waar `vorige` net voor te zien was; de regie laat het dan niet nog eens zien
var scherm: Scherm
var naam := ""
var verhaal: Node
var _alvast: Resource           ## de wereld is het grootste scherm; laden achter het wachtvel scheelt een hapering bij de eerste plek

var _onder := Control.new()
var _boven := Control.new()
var _doek := ColorRect.new()
var _wisselt := false
var _beelden: Array[float] = []
var _tafel := Boek.new()        ## het boek zelf, onder het scherm; staat het toestel rechtop, dan is het er niet
var _papier := Boek.new()       ## de bladzijde onder een blad: wat eronder ligt (de tas) schijnt er niet doorheen
var _naast := Control.new()     ## vangt een tik naast het blad
var _vouw := Boek.Vouw.new()    ## de schaduw van de vouw, over de plaat heen
var _ruw: Array[float] = [0.0, 0.0, 0.0, 0.0]      ## de randen zoals de pagina ze meldt

func _init() -> void:
	item_rect_changed.connect(_leg_boek)      # als eerste: de schermen eronder rekenen met `boek`, `links` en `rechts`

func _ready() -> void:
	nu = self
	_zet_breed(Brug.breed())
	theme = Stijl.thema()
	_doek.color = Stijl.ROOM
	_doek.visible = false
	add_child(_tafel)
	# Bladen en doek in een eigen laag: de dingen in de wereld hebben een hoge z_index en zouden er anders voor staan.
	var lagen := {_onder: 0, _boven: 5, _doek: 10}
	for c: Control in lagen:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.theme = theme                       # een CanvasLayer geeft het thema niet door
		if lagen[c] == 0: add_child(c)
		else:
			var l := CanvasLayer.new()
			l.layer = lagen[c]
			add_child(l)
			if c == _boven: for b: Control in [_naast, _papier]: l.add_child(b)
			l.add_child(c)
			if c == _boven: l.add_child(_vouw)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_naast.gui_input.connect(func(e: InputEvent) -> void: if blad() != null: blad().naast(e))
	_leg_boek()
	add_child(Potlood.new())            # "bewaard": het schrijft even, boven de wereld en onder elk blad
	Brug.stand_van = stand
	Brug.bericht.connect(_op_bericht)
	rust = rust or Brug.uit_adres("rust") == "1"
	proef = proef or Brug.uit_adres("proef") == "1"
	if Brug.uit_adres("stil") == "1": Geluid.aan = false
	if proef: _lees_adres()
	if OS.is_debug_build() and Brug.uit_adres("bevroren") != "":      # voor gelijk.py: alles wat dobbelt gooit steeds hetzelfde, en met "1" beweegt er niets vanzelf; met rust=1 erbij werkt het spel dan gewoon
		seed(5)
		if Brug.uit_adres("bevroren") == "1": Engine.time_scale = 0.0
	var opslag := Brug.uit_adres("opslag").replace("-", "+").replace("_", "/") if OS.is_debug_build() else ""
	if opslag != "" and not Staat.uit_tekst(Marshalls.base64_to_utf8(opslag + "=".repeat(posmod(-opslag.length(), 4)))):
		push_error("Hoofd: ?opslag= is onleesbaar")
	var afl := str(Staat.verhaal.get("aflevering", ""))
	if afl != "" and not Aflevering.lijst(true).any(func(a: Dictionary) -> bool: return a["id"] == afl):
		push_warning("Hoofd: aflevering '%s' is er niet (meer); anders deed Verder spelen niets" % afl)
		Spellen.naar_bak()
		Staat.begin_opnieuw()
	await ga("titel")
	print("[proef] spel staat versie=%s ms=%d" % [ProjectSettings.get_setting("application/config/version"), Time.get_ticks_msec()])
	_alvast = load("res://schermen/wereld/wereld.tscn")
	Brug.stuur("staat")          # de pagina haalt haar wachtvel weg
	_haal_rustig()
	Oor.laad()                   # pas nu: anders delen Godot en het model de lijn
	Pakket.vraag_kas()
	Stemmen.haal()
	Pakket.zorg(Pakket.van(str(Staat.verhaal.get("aflevering", ""))), Callable(), true)      # midden in een later verhaal: haar pakketten vast open, dan begint Verder spelen meteen

## Op de achtergrond: eerst de dierentaal, een miljoen bytes (tot die er is klinken de dieren niet), en dan de losse spelletjes, zodat ze er ook zonder internet zijn.
func _haal_rustig() -> void:
	await Pakket.zorg(["taal"], Callable(), true)
	Pakket.zorg([Oefening.PAKKET], Callable(), true)

func _exit_tree() -> void:
	if nu == self:
		nu = null
		Brug.stand_van = Callable()

# ------------------------------------------------------------------ schermen

static func bestaat(naam_: String) -> bool:
	return ResourceLoader.exists("res://schermen/%s/%s.tscn" % [naam_, naam_])

static func _maak(naam_: String) -> Scherm:
	if not bestaat(naam_):
		push_error("Hoofd: scherm '%s' bestaat niet" % naam_)
		return null
	var s := (load("res://schermen/%s/%s.tscn" % [naam_, naam_]) as PackedScene).instantiate() as Scherm
	if s == null:
		push_error("Hoofd: schermen/%s/%s.tscn is geen Scherm" % [naam_, naam_])
		return null
	s.set_meta("naam", naam_)
	return s

## Naar een ander scherm. Bladen gaan weg. Geeft het nieuwe scherm, of null als het niet bestaat (dan blijft alles staan).
func ga(naam_: String, gegevens := {}) -> Scherm:
	while _wisselt: await gewisseld
	var nieuw := _maak(naam_)
	if nieuw == null: return null
	_wisselt = true
	var foto := await _foto_van_nu() if bool(gegevens.get("vloeit", false)) and scherm != null and not rust else null
	if scherm != null and foto == null: await _trek(0.0, 1.0)
	for b in _boven.get_children(): _weg(b)
	if scherm != null: _weg(scherm)
	scherm = nieuw
	naam = naam_
	if naam_ != "wereld": Platen.vergeet_dieren()             # een plek ruimt zelf op en houdt wie er staat
	_hang(_onder, nieuw)
	_meld_scherm()
	nieuw.begin(gegevens)
	opgebouwd.emit(nieuw)
	if foto == null: await _trek(1.0, 0.0)
	else: await _vloei_uit(foto)
	_wisselt = false
	gewisseld.emit(naam_)
	return nieuw

## Een blad over het scherm heen. Het gaat vanzelf weg bij zijn signaal `klaar`. Ligt er al een, dan wacht dat onzichtbaar.
## `"stil": true` in de gegevens: het volgt meteen op een ander blad, dus zonder geluid en zonder inschuiven. `"blijft": true`: na een antwoord blijft het
## liggen tot het volgende scherm er staat, want op een trage telefoon komt anders het scherm eronder nog even terug.
func leg_op(naam_: String, gegevens := {}) -> Scherm:
	var b := _maak(naam_)
	if b == null: return null
	var onder := blad()
	if onder != null: onder.hide()
	_hang(_boven, b)
	_meld_scherm()
	b.klaar.connect(func(u: Dictionary) -> void:
		b.set_meta("uitkomst", u)
		if bool(gegevens.get("blijft", false)) and not u.is_empty(): return
		_weg(b)
		_meld_scherm()
		if blad() != null: blad().show()
	, CONNECT_ONE_SHOT)
	b.set_meta("gegevens", gegevens)
	b.begin(gegevens)
	var stil := bool(gegevens.get("stil", false))
	if not stil: Geluid.speel("blad")
	if not rust and not stil:
		b.modulate.a = 0.0
		b.position.y = 24.0
		var t := b.create_tween().set_parallel()
		t.tween_property(b, "modulate:a", 1.0, 0.12)
		t.tween_property(b, "position:y", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return b

## Leg een blad op en wacht op de uitkomst; {} als het blad niet bestaat.
func vraag(naam_: String, gegevens := {}) -> Dictionary:
	var b := leg_op(naam_, gegevens)
	return await uitkomst(b)

## Wacht tot een blad van leg_op() klaar is. Was het dat meteen al (een spelletje dat al uit was toen de pagina dichtging), dan is zijn signaal geweest.
func uitkomst(b: Scherm) -> Dictionary:
	if b == null: return {}
	return b.get_meta("uitkomst") if b.has_meta("uitkomst") else await b.klaar

func blad() -> Scherm:
	for i in range(_boven.get_child_count() - 1, -1, -1):
		if not _boven.get_child(i).is_queued_for_deletion(): return _boven.get_child(i)
	return null

## Wat er nu staat, voor de pagina: op een telefoon is er alleen bij de titel plaats voor haar knop "volledig scherm".
func _meld_scherm() -> void:
	_leg_papier()
	Brug.stuur("scherm", {"naam": naam if blad() == null else "blad"})

func _hang(onder: Control, s: Scherm) -> void:
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	onder.add_child(s)
	_leg(s)
	s.set_meta("maat", s.size)
	_leg_papier()

# ------------------------------------------------------------------ het opengeslagen boek

func _leg_boek() -> void:
	var m := size
	boek = m.x >= m.y * LIGT - 4.0 and m.y > 0.0 and m.x - roundf(m.y * 0.75) >= SMALST
	links = Rect2()
	rechts = Rect2()
	if boek:                                                    # web/shell.html (leesSchil.boek) rekent net zo
		var plaat := roundf(m.y * 0.75)
		var over := m.x - plaat
		var breed := maxf(minf(SMALST, over), minf(BLADZIJ, over - 2.0 * KIER))
		if breed > SMALST: breed -= fposmod(over - breed, 8.0)      # zo begint de plaat op een hele pixel van het canvas
		links = Rect2(roundf((over - breed) * 0.5), 0.0, plaat, m.y)
		rechts = Rect2(links.end.x, 0.0, breed, m.y)
	_zet_randen()
	for b: Control in [_tafel, _papier, _naast, _vouw]:
		b.position = Vector2.ZERO
		b.size = m
	var open := links.merge(rechts) if boek else Rect2(Vector2.ZERO, m)      # bij een ander scherm worden de bladzijden wit, en de tafel blijft liggen
	_doek.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_doek.position = open.position
	_doek.size = open.size
	for s: Node in _onder.get_children() + _boven.get_children(): if s is Scherm: s.set_anchors_preset(Control.PRESET_TOP_LEFT)      # zo gaat elk scherm in een keer naar zijn nieuwe maat
	for c: Control in [_onder, _boven]:
		c.set_anchors_preset(Control.PRESET_TOP_LEFT)
		c.position = Vector2.ZERO
		c.size = m
	for s: Node in _onder.get_children() + _boven.get_children(): if s is Scherm: _leg(s)
	_leg_papier()
	gedraaid.emit()

## Een tablet op zijn kant heeft hoogstens boven en onder iets in de weg; opzij ligt tafel.
func _zet_randen() -> void:
	for i in 4: randen[i] = 0.0 if boek and i % 2 == 0 else _ruw[i]

func _leg(s: Scherm) -> void:
	var r := vlak_van(waar(s))
	if not r.has_area():
		s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		return
	s.set_anchors_preset(Control.PRESET_TOP_LEFT)
	s.position = r.position
	s.size = r.size

## "links", "rechts", "midden" (een staande bladzij in het midden: wie nog niets van het boek weet) of "heel". Rechtop altijd "heel".
func waar(s: Scherm) -> String:
	if not boek: return "heel"
	if s.bladzij() != "": return s.bladzij()
	if s.get_parent() == _onder or scherm == null: return "midden"
	return "rechts" if waar(scherm) in ["links", "heel"] else "midden"

static func vlak_van(waar_: String) -> Rect2:
	match waar_:
		"links": return links
		"rechts": return rechts
		"midden": return Rect2(roundf((nu.size.x - links.size.x) * 0.5), 0.0, links.size.x, links.size.y)
	return Rect2()

## Wat er onder het bovenste blad en onder het scherm te zien is van het boek.
func _leg_papier() -> void:
	var b := blad()
	var onder_ := waar(scherm) if scherm != null and boek else ""
	_tafel.vol = onder_ == "links"
	_tafel.zet(onder_ != "midden", onder_ != "midden")
	var hier := waar(b) if b != null and boek else ""
	_papier.zet(hier == "links" and bool(b.get("dekt")), hier in ["links", "rechts"], false)
	_naast.visible = hier in ["links", "rechts", "midden"]
	_vouw.zet(boek and onder_ != "midden")

func _weg(s: Node) -> void:
	s.process_mode = Node.PROCESS_MODE_DISABLED
	if s is Control: (s as Control).hide()
	s.queue_free()

## `vloeit`: geen wit tussen twee schermen. Wat er nu te zien is ligt als plaatje over het nieuwe heen, en dat verdwijnt.
func _foto_van_nu() -> CanvasLayer:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty(): return null
	var l := CanvasLayer.new()
	l.layer = 19
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_STOP
	l.add_child(t)
	add_child(l)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return l

const VLOEIT_S := 0.9
func _vloei_uit(l: CanvasLayer) -> void:
	await get_tree().process_frame
	await get_tree().process_frame                            # het nieuwe scherm is dan een keer getekend: het uitpakken van zijn platen hapert niet in de overgang
	var t := l.create_tween()
	t.tween_property(l.get_child(0), "modulate:a", 0.0, VLOEIT_S)
	await t.finished
	l.queue_free()

func _trek(van: float, naar: float) -> void:
	_doek.visible = true
	_doek.mouse_filter = Control.MOUSE_FILTER_STOP
	if not rust:
		# Op de klok, niet met een timer per trede: die ronden elk op een heel beeld af, en dan duurt een overgang de helft langer.
		var t0 := Time.get_ticks_msec()
		_doek.color.a = van
		await get_tree().process_frame
		while Time.get_ticks_msec() - t0 < OVERGANG * 1000.0:
			_doek.color.a = lerpf(van, naar, floorf((Time.get_ticks_msec() - t0) / (OVERGANG * 1000.0) * (STAPPEN + 1)) / STAPPEN)
			await get_tree().process_frame
	_doek.color.a = naar
	_doek.visible = naar > 0.0
	_doek.mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ verhaal

## De verhalen die er zijn: {id, nummer, titel}. Een aflevering die nog niet af is doet alleen mee met ?verhaal=<id>,<id> in het adres (alleen in een proef).
static func verhalen() -> Array[Dictionary]:
	return Aflevering.lijst(true).filter(func(a: Dictionary) -> bool: return a.get("af", false) or a["id"] in dwing)

## Het verhaal van nu: dat loopt, of dat het adres noemt, en anders het eerste.
static func verhaal_nu() -> String:
	var id := str(Staat.verhaal.get("aflevering", ""))
	if id == "" and not dwing.is_empty() and verhalen().any(func(a: Dictionary) -> bool: return a["id"] == dwing[0]): id = dwing[0]
	return id if id != "" or verhalen().is_empty() else str(verhalen()[0]["id"])

## Naar alle verhalen: die staan op de titel, en het volgende staat er klaar. Voor de knop `volgende` van het slot.
func kies() -> void:
	stop_verhaal()
	ga("titel")

## Begin aan een aflevering (`hoe` = "nieuw"), of ga verder waar het kind was. Eerst wordt opgehaald wat er nog niet is; lukt dat niet, dan is er niets
## veranderd. Het verhaal dat nu loopt gaat aan de kant, en komt zo weer terug.
func start(id: String, hoe := "verder") -> void:
	if not await _haal(id, hoe == "nieuw"):
		if naam != "titel": ga("titel", {"gekozen": id})
		return
	if str(Staat.verhaal.get("aflevering", "")) != id:
		var lag := Staat.wissel(id)
		if str(Staat.verhaal.get("aflevering", "")) != id:                 # aan de kant zetten lukt niet: het toestel is vol
			vraag("ophalen", {"vol": true})
			return
		if not lag: hoe = "nieuw"
	if hoe == "nieuw":
		Staat.begin_opnieuw()
		Staat.verhaal = {"aflevering": id}
		if verhalen().size() < 2: Staat.boek.erase("speler")          # er is er maar een: dan vraagt het spel je dier opnieuw
	elif str(Staat.boek.get("speler", "")) != "" and str(Staat.verhaal.get("speler", "")) != "":      # je dier blijft je dier
		Staat.verhaal = Staat.verhaal.merged({"speler": Staat.boek["speler"]}, true)
	Platen.zet_jaar("")                                     # de wereld zegt straks zelf welk jaargetijde het is
	begin_verhaal()

## Zorgt dat alles van een aflevering open is. Een nieuw verhaal begint intussen met "vorige keer in Klaverdal" (scherm `vorige`): dat heeft genoeg
## aan het eerste pakket. Pas als dat uit is en het pakket er nog niet is, komt het blad `ophalen`.
func _haal(id: String, nieuw := false) -> bool:
	var nodig := Pakket.van(id)
	if nodig.all(Pakket.open): return true
	Pakket.hapert = false
	Pakket.zorg(nodig)
	if nieuw and bestaat("vorige"):
		var s := await ga("vorige", {"aflevering": id})
		if s != null:
			# hij kan al klaar zijn voor de overgang om is; dan is `af` waar. Lukt het halen niet, dan zegt `ophalen` dat nu, en niet pas na de hele bladzij
			while is_instance_valid(s) and s.get("af") != true and (nodig.all(Pakket.open) or not Pakket.hapert): await get_tree().process_frame
			if not is_instance_valid(s): return false
			if s.get("af") == true: al_gezien = id
	if nodig.all(Pakket.open): return true
	return bool((await vraag("ophalen", {"pakketten": nodig})).get("goed", false))

## Begin het verhaal. Het is een Node met `speel()`, die zelf schermen en bladen vraagt.
func begin_verhaal(pad := VERHAAL) -> void:
	if OS.is_debug_build() and Brug.uit_adres("verhaal") == "proef": pad = PROEFVERHAAL
	stop_verhaal()
	var id := verhaal_nu()
	if pad == VERHAAL and not Pakket.van(id).all(Pakket.open) and not await _haal(id): return      # we staan nog op de titel
	verhaal = (load(pad) as GDScript).new()
	add_child(verhaal)
	verhaal.call("speel")

func stop_verhaal() -> void:
	if verhaal != null: verhaal.queue_free()
	verhaal = null
	Staat.geef_terug()

## Een spel uit een verhaal, vanaf het blad Spelletjes op de titel. Daarna ligt dat blad er weer. Wie met de terugknop weggaat staat op de titel.
func speel_los(s: Dictionary) -> void:
	if verhaal != null or not await _haal(s["verhaal"]): return
	verhaal = (load(VERHAAL) as GDScript).new()
	add_child(verhaal)
	await verhaal.call("speel_los", s)
	stop_verhaal()
	await get_tree().process_frame                          # dan is het verhaal echt weg
	await ga("titel")
	leg_op("spelletjes", {"bij": s["id"]})

## Het zaadgetal voor een nieuw verhaal: willekeurig, of ?zaad=<getal> (alleen in een proef).
static func zaad() -> int:
	var z := Brug.uit_adres("zaad") if proef else ""
	return int(z) if z.is_valid_int() else randi()

## Wat een proef in het adres mag zetten: ?lot=dader:knol  ?dal=kleur:roze,wagon:stille_sok  ?verhaal=aflevering3  ?klaar=aflevering1,aflevering2  ?niveau=M5
func _lees_adres() -> void:
	if Brug.uit_adres("lot") != "": Aflevering.dwing = lees_lot(Brug.uit_adres("lot"))
	if Brug.uit_adres("dal") != "": Dal.dwing = lees_lot(Brug.uit_adres("dal"))
	if Brug.uit_adres("niveau") in Stijl.MATEN: Stijl.dwing = Brug.uit_adres("niveau")
	if Brug.uit_adres("verhaal") != "": dwing = Brug.uit_adres("verhaal").split(",", false)
	for id in Brug.uit_adres("klaar").split(",", false):
		if Staat.klaar_met(id).is_empty(): Staat.boek.get_or_add("klaar", {})[id] = {"keer": 1, "lintjes": 3, "speler": "hond"}

## "dader:knol,meel:ruil" -> {"dader": "knol", "meel": "ruil"}. Uit ?lot= in een proef; Aflevering.loot() houdt zich eraan.
static func lees_lot(tekst: String) -> Dictionary:
	var uit := {}
	for deel in tekst.split(",", false):
		if deel.count(":") == 1: uit[deel.get_slice(":", 0).strip_edges()] = deel.get_slice(":", 1).strip_edges()
		else: push_error("Hoofd: ?lot= begrijpt '%s' niet" % deel)
	return uit

# ------------------------------------------------------------------ pagina en gereedschap

func _op_bericht(soort: String, b: Dictionary) -> void:
	match soort:
		"terug": terug()
		"randen":                # css-pixels -> eenheden
			_zet_breed(int(b.get("maat", 0)))
			var f := get_viewport_rect().size.x / maxf(1.0, float(b.get("breed", size.x)))
			for i in 4: _ruw[i] = float(b.get("vier", [0, 0, 0, 0])[i]) * f
			_zet_randen()
			css = f
			randen_veranderd.emit()
		"ga", "open":
			if not OS.is_debug_build(): return
			await Pakket.zorg(["kaal", Oefening.PAKKET] + Pakket.van_vorm(str(b.get("naam"))))    # de dieren zonder pak zitten niet in het spel; een proef vraagt er wel om
			if soort == "ga": ga(str(b.get("naam")), b.get("gegevens", {}))
			else: leg_op(str(b.get("naam")), b.get("gegevens", {}))
		"doe": if OS.is_debug_build() and verhaal != null: verhaal.call("doe", b.get("gevolgen", []))      # alsof het verhaal dit laat gebeuren
		"ping": Brug.stuur("pong", {"nr": b.get("nr", 0)})

## Een tablet rechtop is breder dan 360 eenheden; elk scherm volgt daarna vanzelf zijn eigen maat (Scherm.ruim, Scherm.vel).
func _zet_breed(b: int) -> void:
	if b <= 0 or get_window().content_scale_size.x == b: return
	get_window().content_scale_size = Vector2i(b, 640)
	if scherm != null: _na_draaien.call_deferred()

## De tablet is gedraaid (of het venster werd breder): wat zich niet zelf opnieuw legt komt er opnieuw, op dezelfde plek.
const LIGT_VAST: Array[String] = ["kiesdier", "ouder", "bestand"]
func _na_draaien() -> void:
	var oud := blad()
	if oud == null or not oud.get_meta("naam") in LIGT_VAST or oud.get_meta("maat", Vector2.ZERO) == oud.size: return
	var eerst: Scherm = oud.get_meta("voor", oud)               # het blad waar iemand op wacht; dat blijft verborgen liggen
	var b := _maak(oud.get_meta("naam"))
	b.set_meta("gegevens", oud.get_meta("gegevens", {}))
	b.set_meta("voor", eerst)
	oud.hide()
	if oud != eerst: _weg(oud)
	_hang(_boven, b)
	b.klaar.connect(func(u: Dictionary) -> void:                 # wie op het oude blad wacht krijgt het antwoord van het nieuwe
		_weg(b)
		eerst.klaar.emit(u), CONNECT_ONE_SHOT)
	b.begin(b.get_meta("gegevens"))

## De terugknop: eerst het blad, dan het scherm, en anders naar de titel. Het spel sluit nooit.
func terug() -> void:
	if _wisselt: return
	var b := blad()
	if b != null:
		b.terug()
	elif scherm != null and not scherm.terug() and naam != "titel":
		var hier := {"gekozen": scherm.van_wie()} if naam == "vorige" and verhaal == null else {}      # nog niet begonnen: dan staat het op de titel weer klaar
		stop_verhaal()
		ga("titel", hier)

## Escape op een laptop: het blad dat open ligt gaat dicht. Zonder blad gebeurt er niets, anders is het kind zijn plek kwijt.
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE) or blad() == null: return
	get_viewport().set_input_as_handled()
	terug()

func _process(delta: float) -> void:
	_beelden.append(delta * 1000.0)
	if _beelden.size() > 240: _beelden.pop_front()

## Wat er nu in beeld is. `knoppen`: naam -> [x, y, b, h] in pixels van het canvas, alleen wat NU te tikken is. `woorden`: hetzelfde voor de woorden van een losse zin
## (een ballonnetje in de wereld, de film): woord0_1 is het eerste. Een tik daarop spelt het woord, ook als er een knop of een ding achter ligt.
func stand() -> Dictionary:
	var top: Scherm = blad() if blad() != null else scherm
	var ms := _beelden.duplicate()
	ms.sort()
	var uit := {"scherm": naam, "blad": blad().get_meta("naam") if blad() != null else "", "wisselt": _wisselt, "boek": boek,
		"oor": {"nu": Oor.nu, "draden": Oor.draden, "voortgang": Oor.voortgang, "reden": Oor.reden, "nr": Oor.beurt_nr()}, "knoppen": {}, "woorden": {},
		"beeld_ms": {"midden": ms[ms.size() / 2], "p95": ms[int(ms.size() * 0.95)]} if not ms.is_empty() else {}}
	if proef and verhaal != null and verhaal.has_method("stand"): uit["verhaal"] = verhaal.call("stand")
	if scherm != null: uit.merge(scherm.stand())
	if top != null and top != scherm: uit.merge(top.stand(), true)
	if top != null and not _wisselt:
		_zoek_knoppen(top, uit["knoppen"])
		_zoek_woorden(top, uit["woorden"])
		if Voorzeg.nu != null: uit["voorzeg"] = Voorzeg.nu.stand()
		var v := top.vlakken()
		for id: String in v: _vlak(uit["knoppen"], id, top, v[id])
	return uit

func _zoek_knoppen(n: Node, uit: Dictionary) -> void:
	for k in n.get_children():
		if k is CanvasItem and not (k as CanvasItem).visible: continue
		if (k is BaseButton and not k.disabled or k.is_in_group("tikbaar")) and not k.name.begins_with("@"): _vlak(uit, k.name, k, Rect2(Vector2.ZERO, k.size))
		_zoek_knoppen(k, uit)

func _zoek_woorden(top: Node, uit: Dictionary) -> void:
	var n := 0
	for z in get_tree().get_nodes_in_group("woorden"):
		if not top.is_ancestor_of(z) or not (z as LeesZin).is_visible_in_tree(): continue
		for i in z.get_child_count(): _vlak(uit, "woord%s_%d" % [n if n == 0 else "0%d" % n, i + 1], z, Rect2(z.get_child(i).position, z.get_child(i).size))
		n += 1

func _vlak(uit: Dictionary, id: String, van: CanvasItem, r: Rect2) -> void:
	var v := get_viewport().get_screen_transform() * van.get_global_transform_with_canvas() * r
	v = v.intersection(Rect2(Vector2.ZERO, get_viewport().get_screen_transform() * get_viewport_rect().size))
	if v.has_area(): uit[id] = [v.position.x, v.position.y, v.size.x, v.size.y]
