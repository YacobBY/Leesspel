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

const OVERGANG := 0.11          ## s dicht en s open; laden kost er 0,03 tot 0,05 bij
const STAPPEN := 4              ## in vier treden, dat past bij de pixels
## De regie die "Speel" start; de verhalen zelf zijn gegevens in spel/verhaal/<aflevering>/. ?verhaal=proef (debug) start het proefje.
const VERHAAL := "res://kern/verhaal.gd"
const PROEFVERHAAL := "res://verhaal/proef/proef.gd"

static var nu: Hoofd
## Links, boven, rechts, onder: cameragat en veegbalk, in eenheden.
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]
## Zonder overgangen en wachttijden: voor tests en voor ?rust=1.
static var rust := false
## De automatische speler mag meekijken en de loting kiezen: altijd in een debug-export, met ?proef=1 ook in de gewone. Zo speelt hij wat het
## kind krijgt. Een andere stand laden of een scherm openen van buiten kan alleen in een debug-export.
static var proef := OS.is_debug_build()

var scherm: Scherm
var naam := ""
var verhaal: Node
var _alvast: Resource           ## de wereld is het grootste scherm; laden achter het wachtvel scheelt een hapering bij de eerste plek

var _onder := Control.new()
var _boven := Control.new()
var _doek := ColorRect.new()
var _wisselt := false
var _beelden: Array[float] = []

func _ready() -> void:
	nu = self
	theme = Stijl.thema()
	_doek.color = Stijl.ROOM
	_doek.visible = false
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
			l.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(Potlood.new())            # "bewaard": het schrijft even, boven de wereld en onder elk blad
	Brug.stand_van = stand
	Brug.bericht.connect(_op_bericht)
	rust = rust or Brug.uit_adres("rust") == "1"
	proef = proef or Brug.uit_adres("proef") == "1"
	if Brug.uit_adres("stil") == "1": Geluid.aan = false
	if proef and Brug.uit_adres("lot") != "": Aflevering.dwing = lees_lot(Brug.uit_adres("lot"))
	var opslag := Brug.uit_adres("opslag").replace("-", "+").replace("_", "/") if OS.is_debug_build() else ""
	if opslag != "" and not Staat.uit_tekst(Marshalls.base64_to_utf8(opslag + "=".repeat(posmod(-opslag.length(), 4)))):
		push_error("Hoofd: ?opslag= is onleesbaar")
	var afl := str(Staat.verhaal.get("aflevering", ""))
	if afl != "" and not Aflevering.lijst().any(func(a: Dictionary) -> bool: return a["id"] == afl):
		push_warning("Hoofd: aflevering '%s' is er niet (meer); anders deed Verder spelen niets" % afl)
		Spellen.naar_bak()
		Staat.begin_opnieuw()
	await ga("titel")
	print("[proef] spel staat versie=%s ms=%d" % [ProjectSettings.get_setting("application/config/version"), Time.get_ticks_msec()])
	_alvast = load("res://schermen/wereld/wereld.tscn")
	Brug.stuur("staat")          # de pagina haalt haar wachtvel weg
	Oor.laad()                   # pas nu: anders delen Godot en het model de lijn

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
	if scherm != null: await _trek(0.0, 1.0)
	for b in _boven.get_children(): _weg(b)
	if scherm != null: _weg(scherm)
	scherm = nieuw
	naam = naam_
	if naam_ != "wereld": Platen.vergeet_dieren()             # een plek ruimt zelf op en houdt wie er staat
	_hang(_onder, nieuw)
	_meld_scherm()
	nieuw.begin(gegevens)
	opgebouwd.emit(nieuw)
	await _trek(1.0, 0.0)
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
		if bool(gegevens.get("blijft", false)) and not u.is_empty(): return
		_weg(b)
		_meld_scherm()
		if blad() != null: blad().show()
	, CONNECT_ONE_SHOT)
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
	if b == null: return {}
	return await b.klaar

func blad() -> Scherm:
	for i in range(_boven.get_child_count() - 1, -1, -1):
		if not _boven.get_child(i).is_queued_for_deletion(): return _boven.get_child(i)
	return null

## Wat er nu staat, voor de pagina: op een telefoon is er alleen bij de titel plaats voor haar knop "volledig scherm".
func _meld_scherm() -> void:
	Brug.stuur("scherm", {"naam": naam if blad() == null else "blad"})

func _hang(onder: Control, s: Scherm) -> void:
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	onder.add_child(s)
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _weg(s: Node) -> void:
	s.process_mode = Node.PROCESS_MODE_DISABLED
	if s is Control: (s as Control).hide()
	s.queue_free()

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

## Begin het verhaal. Het is een Node met `speel()`, die zelf schermen en bladen vraagt.
func begin_verhaal(pad := VERHAAL) -> void:
	if OS.is_debug_build() and Brug.uit_adres("verhaal") == "proef": pad = PROEFVERHAAL
	stop_verhaal()
	verhaal = (load(pad) as GDScript).new()
	add_child(verhaal)
	verhaal.call("speel")

func stop_verhaal() -> void:
	if verhaal != null: verhaal.queue_free()
	verhaal = null

## Het zaadgetal voor een nieuw verhaal: willekeurig, of ?zaad=<getal> (alleen in een proef).
static func zaad() -> int:
	var z := Brug.uit_adres("zaad") if proef else ""
	return int(z) if z.is_valid_int() else randi()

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
			var f := size.x / maxf(1.0, float(b.get("breed", size.x)))
			for i in 4: randen[i] = float(b.get("vier", [0, 0, 0, 0])[i]) * f
			randen_veranderd.emit()
		"ga": if OS.is_debug_build(): ga(str(b.get("naam")), b.get("gegevens", {}))
		"open": if OS.is_debug_build(): leg_op(str(b.get("naam")), b.get("gegevens", {}))
		"ping": Brug.stuur("pong", {"nr": b.get("nr", 0)})

## De terugknop: eerst het blad, dan het scherm, en anders naar de titel. Het spel sluit nooit.
func terug() -> void:
	if _wisselt: return
	var b := blad()
	if b != null:
		b.terug()
	elif scherm != null and not scherm.terug() and naam != "titel":
		stop_verhaal()
		ga("titel")

func _process(delta: float) -> void:
	_beelden.append(delta * 1000.0)
	if _beelden.size() > 240: _beelden.pop_front()

## Wat er nu in beeld is. `knoppen`: naam -> [x, y, b, h] in pixels van het canvas, alleen wat NU te tikken is.
func stand() -> Dictionary:
	var top: Scherm = blad() if blad() != null else scherm
	var ms := _beelden.duplicate()
	ms.sort()
	var uit := {"scherm": naam, "blad": blad().get_meta("naam") if blad() != null else "", "wisselt": _wisselt,
		"oor": {"nu": Oor.nu, "draden": Oor.draden, "voortgang": Oor.voortgang, "reden": Oor.reden}, "knoppen": {},
		"beeld_ms": {"midden": ms[ms.size() / 2], "p95": ms[int(ms.size() * 0.95)]} if not ms.is_empty() else {}}
	if proef and verhaal != null and verhaal.has_method("stand"): uit["verhaal"] = verhaal.call("stand")
	if scherm != null: uit.merge(scherm.stand())
	if top != null and top != scherm: uit.merge(top.stand(), true)
	if top != null and not _wisselt:
		_zoek_knoppen(top, uit["knoppen"])
		var v := top.vlakken()
		for id: String in v: _vlak(uit["knoppen"], id, top, v[id])
	return uit

func _zoek_knoppen(n: Node, uit: Dictionary) -> void:
	for k in n.get_children():
		if k is CanvasItem and not (k as CanvasItem).visible: continue
		if (k is BaseButton and not k.disabled or k.is_in_group("tikbaar")) and not k.name.begins_with("@"): _vlak(uit, k.name, k, Rect2(Vector2.ZERO, k.size))
		_zoek_knoppen(k, uit)

func _vlak(uit: Dictionary, id: String, van: CanvasItem, r: Rect2) -> void:
	var v := get_viewport().get_screen_transform() * van.get_global_transform_with_canvas() * r
	v = v.intersection(Rect2(Vector2.ZERO, get_viewport().get_screen_transform() * get_viewport_rect().size))
	if v.has_area(): uit[id] = [v.position.x, v.position.y, v.size.x, v.size.y]
