# SPDX-License-Identifier: GPL-3.0-or-later
class_name Speelvorm
extends Scherm
## De basis van een speelvorm: een spelletje midden in een aflevering (tmp/plan/seizoen/MOTOR.md hoofdstuk 8). De regie start hem met het gevolg
## ["speel", id]; de gegevens staan in aflevering.json onder "spelen". Een vorm is een map schermen/<vorm>/ met <vorm>.gd, <vorm>.tscn en regels.gd
## (pure functies zonder beeld), en een regel onder "vormen" in pakketten.json: zijn code zit in het pakket van zijn verhaal. Geef hem dus geen class_name, en noem
## hem daarbuiten alleen als naam. schermen/proefspel/ is het kleinste voorbeeld; schrijf een vorm zo:
##
##   func speel() -> void:                       # wordt geroepen als alles hangt; `invoer`, `oud` (de stand van de vorige keer) en `strook` zijn er
##       await strook.zeg(invoer["begin"])
##       var u := await strook.vraag([invoer["zin"]], {"per_woord": true})
##       ...                                      # tikken: knoppen met een `name`, of vlakken() met tik_op()
##       poging(false)                            # het hielp niet: bewaren, en na drie keer zegt het maatje vanzelf de eerste hint
##       af("goed", {"wijsje": "lhmhl"})          # klaar; tweede = dalwaarden (moeten in `geeft` staan)
##   func toestand() -> Dictionary               # wat bewaard wordt
##   func zet() / omweg()                        # zie onder; reken ze uit in regels.gd, schrijf ze niet op
## Beweeg met `await wacht(ms)`: in een proef (Hoofd.rust) is dat een beeld
## Het kruisje, de terugknop, de hints, bewaren en stand() doet deze basis.
##
## Een los spelletje (er is een los.json, zie kern/oefening.gd) heeft een paar opgaven achter elkaar: roep bij elke nieuwe `nieuwe_opgave()`. Leest het kind daar een
## zin waar niets te kiezen valt, dan is er ook niets te raden: het maatje zegt dan alleen dat het mag. Beweegt er iets, dan wacht de hint.
## Een los woord van het maatje (`zeg_los`) staat in een ballon op het toneel zelf: het vel blijft weg en het kind mag gewoon doorgaan. Met `hint_los` komen de hints ook
## zo, want een hint mag niet bedekken wat hij aanwijst. leg_los() zegt waar; vanzelf is dat naast de knop met het maatje.
##
## Een vorm die IN de wereld speelt zet in _init() `dekt = false`. Dan is `wereld` er (wereld.gd, het blok "voor een speelvorm die hier speelt"), gaat er
## niemand weg of uit zichzelf lopen, beweegt wie iets zegt daar zijn mond, en wijst zijn ballon naar hem. De vorm zegt met laagst() tot hoe laag de plek te
## zien moet blijven; de wereld schuift omhoog tot dat boven bovenkant() staat. Voorbeelden: slapers, koor, stenen.

## Halverwege: de regie bewaart dit en geeft het de volgende keer terug als `stand`. Na elke afgeronde poging, niet na elke tik.
signal bewaar(stand: Dictionary)

const HINT_NA := 3                    ## zoveel pogingen die niets oplosten
const WIP_NA := 100.0                 ## s zonder iets: het maatje wipt
const LEES_MAAR := {"id": "", "wie": "komma", "gevoel": "blij", "tekst": "Lees maar hardop. Ik luister naar jou."}

## true: het scherm eronder is weg en staat stil. false: de vorm speelt IN de wereld en krijgt die mee.
var dekt := true
var id := ""
var invoer := {}                      ## het blok "in"
var oud := {}                         ## de stand van de vorige keer, of {}
var speler := ""                      ## platen, zoals bij wereld.begin
var maatje := ""
var wereld: Scherm                    ## alleen als `dekt` niet waar is; weg = null
var vrij := false                     ## nog eens voor de lol: geen gevolgen
var los := false                      ## een los spelletje
var strook := SpelStrook.new()
var deel := ""                        ## waar de vorm is ("lezen", "kiezen"): komt in stand()
var bezig := false                    ## er beweegt iets: zet() telt even niet
var hints: Array = []
var hint_nr := 0                      ## zoveel hints gaf het maatje al
var hint_los := false                 ## de hints komen op het toneel, niet op het vel
var pogingen := 0
var donker := false                   ## het toneel eindigde in het donker: het verhaal houdt dat vast tot `ga .. nacht` ergens anders licht maakt

var _stil := 0.0
var _toont := false
var _losse_woord := -1                 ## de vinger ligt op dit woord van _losse
var _losse := SpreekBallon.nieuw()
var _losse_wie := ""
var _losse_s := 0.0                     ## zo lang staat hij er nog
var _vanger: Control                    ## zie vang_rechts()
var _onder_vel: Panel                   ## zie maak_raam()
var _praat: Node2D                    ## wie er in de wereld nu iets zegt

## Ligt het spel als een boek open, dan is het toneel de linkerbladzij en ligt de strook op de rechter: er ligt dan niets over het toneel heen
## (strook.bovenkant() is de onderrand), en strook.ruimte() is daar.
func bladzij() -> String: return "links"

## De rechterbladzij in de maat van de vorm: x begint waar het toneel ophoudt. Leeg als het toestel rechtop staat. `half` = het vel onderin, waar de strook praat.
func bladzij_rechts(half := false) -> Rect2:
	if not Hoofd.boek: return Rect2()
	var top := roundf(Hoofd.rechts.size.y * (1.0 - SpelStrook.Gesprek.VEL_BOEK)) if half else 0.0
	return Rect2(Hoofd.links.size.x, top, Hoofd.rechts.size.x, Hoofd.rechts.size.y - top)

## Het raam van het toneel: wat hierin hangt komt nooit over de rechterbladzij, en wat er los in de vorm hangt mag de vouw wel over. Zet dus geen
## clip_contents op de vorm zelf: daar valt de strook van het boek buiten. Op de rechterbladzij ligt dan ook altijd een vel, of er nu iemand praat of niet:
## wat je daarna in de vorm hangt ligt erop. `vel` = false: dat vel niet, voor wie daar zelf iets neerlegt dat hoger is.
func maak_raam(vel := true) -> Control:
	var r := Control.new()
	r.clip_contents = true
	r.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(r)
	r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if not vel: return r
	_onder_vel = Panel.new()
	_onder_vel.add_theme_stylebox_override("panel", SpelStrook.Gesprek.Vel.new())
	_onder_vel.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_onder_vel)
	_leg_rechts()
	return r

## In het boek: mag wie er praat groot boven het vel staan (SpelStrook.koppen)? Nee als daar iets van de vorm zelf ligt.
func kop_vrij() -> bool: return true

## Is het op het toneel van deze vorm donkerder dan in de wereld eronder, dan zegt hij hier het licht van het papier: [papier, tafel] (Boek.NACHT). [] = dat van de wereld.
func boeklicht() -> Array: return []
var _mijn_licht := false

## Het toestel is gedraaid: leg alles opnieuw neer. (`resized` komt niet altijd: staand en liggend kan het toneel even groot zijn.)
func gedraaid() -> void: pass

## Voor een vorm die op de rechterbladzij iets te tikken of te slepen heeft dat hij in _gui_input zelf uitzoekt: vangt daar de vinger, in de maat van de vorm.
## Roep hem in bouw(), voor de dingen die er zelf een knop op hebben.
func vang_rechts() -> void:
	_vanger = Control.new()
	_vanger.gui_input.connect(func(e: InputEvent) -> void:
		var q := e.duplicate() as InputEvent
		if q is InputEventMouse: q.position += _vanger.position
		call("_gui_input", q))
	add_child(_vanger)
	_leg_rechts()

func _leg_rechts() -> void:
	for q: Array in [[_vanger, bladzij_rechts()], [_onder_vel, bladzij_rechts(true)]]:
		if q[0] == null: continue
		q[0].visible = Hoofd.boek
		q[0].position = q[1].position
		q[0].size = q[1].size

func _op_gedraaid() -> void:
	_leg_rechts()
	gedraaid()
	if _losse.visible: leg_los(_losse)

## Een tik naast het toneel terwijl er iemand praat: verder, net als op het toneel.
func naast(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed: strook.tik()

## g: {"id", "in", "stand", "speler", "maatje", "vrij", "wereld", "hint": 0..3, "hints": zinnen}
func begin(g: Dictionary) -> void:
	id = str(g.get("id", ""))
	invoer = g.get("in", {})
	oud = g.get("stand", {})
	speler = str(g.get("speler", "hond@speler"))
	maatje = str(g.get("maatje", "muis@komma"))
	vrij = bool(g.get("vrij", false))
	los = Oefening.is_spelletje(str(get_meta("naam", "")))
	wereld = g.get("wereld")
	hint_nr = int(g.get("hint", 0))
	hints = g.get("hints", [])
	if not dekt:
		if wereld == null and Hoofd.nu.naam == "wereld": wereld = Hoofd.nu.scherm      # los geopend
		if wereld == null:
			push_error("speelvorm %s speelt in de wereld, en die is er niet" % id)
			terug.call_deferred()
			return
		wereld.leen(self)
		tree_exiting.connect(func() -> void: if is_instance_valid(wereld): wereld.leen(null))
		strook.wijs = wijs
	bouw()
	add_child(strook)
	Hoofd.nu.gedraaid.connect(_op_gedraaid)
	_losse.mouse_filter = MOUSE_FILTER_IGNORE
	_losse.z_index = 11
	_losse.hide()
	add_child(_losse)
	resized.connect(func() -> void: if _losse.visible: leg_los(_losse))
	strook.zet_hint(not hints.is_empty())
	strook.weg.connect(terug)
	strook.hint.connect(geef_hint)
	speel()

## Zet het toneel klaar; `strook` komt er daarna overheen.
func bouw() -> void: pass
## Het spel zelf, met await.
func speel() -> void: pass
## Wat er bewaard moet worden.
func toestand() -> Dictionary: return {}

## De volgende stap van de oplossing, vanaf hoe het er NU bij staat: {"tik": vlak}, {"sleep": [vlak, vlak]}, {"lees": n} (kaartje n, vanaf 1) of {} (even bezig).
func zet() -> Dictionary: return {}
## Iets dat mag en nog niet helpt: daar zit de grap. {} = niets te bedenken.
func omweg() -> Dictionary: return {}

## Klopt de invoer, en is er een oplossing? [] = ja.
static func keur(_in: Dictionary) -> Array[String]: return []
## [["dier" of "kind", tekst], ...]: elke zin die eruit kan rollen, voor de E4-toets.
static func teksten(_in: Dictionary) -> Array: return []
## De hele oplossing zonder beeld, voor de proef: stappen zoals zet() ze geeft.
static func los_op(_in: Dictionary) -> Array: return []

# ------------------------------------------------------------------ wat elke vorm cadeau krijgt

## Klaar. `draagt` = {figuur: stuk}: wat iemand hier opdeed en ophoudt, ook als het spel uit is.
func af(uitkomst: String, dal := {}, draagt := {}) -> void:
	_meld({"uit": uitkomst, "dal": dal, "draagt": draagt})

func terug() -> bool:
	_meld({"weg": true})
	return true

func _meld(u: Dictionary) -> void:
	if is_queued_for_deletion(): return
	u["gevonden"] = vondsten()
	if donker: u["donker"] = true
	for k: String in ["dal", "draagt", "gevonden"]: if u.has(k) and u[k].is_empty(): u.erase(k)
	klaar.emit(u)

## Wat het kind hier vond en het plakboek onthoudt, ook als het nu weggaat: ["slee/wak", ...]. Een vakje is de plaat vakje/wak in beeld/slee.
func vondsten() -> Array: return []

## Er is iets geprobeerd. Hielp het niet, dan telt het mee voor de eerste hint. await als je op die hint wilt wachten.
func poging(hielp: bool) -> void:
	bewaar.emit(toestand())
	if hielp: return
	pogingen += 1
	if pogingen == HINT_NA and hint_nr == 0: await geef_hint()

## De hulp begint weer vooraan.
func nieuwe_opgave() -> void:
	hint_nr = 0
	pogingen = 0

## Hint `nr` komt er nu aan: laat op het toneel zien waar hij over gaat, en onthoud dat er hulp was.
func bij_hint(_nr: int) -> void: pass

## De volgende hint. Bij de derde doet het maatje de volgende stap voor (doe_voor).
func geef_hint() -> void:
	_stil = 0.0
	if hints.is_empty() or _toont or strook.zegt() or los and bezig: return
	_toont = true
	if los and strook.leest() and strook.ronde.kaart(1) == null:
		await strook.tussendoor(LEES_MAAR)
		_toont = false
		return
	hint_nr = mini(hint_nr + 1, 3)
	bij_hint(hint_nr)
	bewaar.emit(toestand())
	var zin: Dictionary = hints[mini(hint_nr, hints.size()) - 1]
	if hint_los and not strook.leest():
		zeg_los(zin, 2.0)
		await wacht(1200)
	else: await strook.tussendoor(zin)
	if hint_nr == 3 and not strook.bezig(): await doe_voor()
	_toont = false

## Een zin van het maatje op het toneel, `rek` keer zo lang als lezen duurt: een woord per tel.
func zeg_los(z: Dictionary, rek := 1.0) -> void:
	_losse_wie = str(z["wie"])
	if Hoofd.boek: strook.koppen.zegt(_losse_wie, str(z["gevoel"]))
	_losse.zeg(str(z["tekst"]))
	leg_los(_losse)
	_losse.show()
	_losse_s = (1.5 + str(z["tekst"]).split(" ").size()) * rek
	_losse.spreek(str(z["tekst"]), str(z["id"]), _losse_wie, str(z["gevoel"]))

func zwijg_los() -> void:
	if not _losse.visible: return
	if _losse.bezig(): _losse.maak_af()
	_losse.hide()

## Zet de ballon van een los woord neer, met zijn hoogte.
func leg_los(b: SpreekBallon) -> void:
	var r := Hoofd.randen
	var breed := size.x - r[0] - r[2] - 158.0 if not ruim() else 300.0
	if Hoofd.boek: breed = minf(300.0, strook.size.x - 158.0)
	b.position = strook.position + Vector2(r[0] + 92.0, r[1] + 8.0)
	b.size = Vector2(breed, SpreekBallon.hoogte(b.tekst(), breed))
	b.links = true
	b.punt = 28.0 / b.size.y
	if not strook.koppen.staan: return
	breed = strook.size.x - 12.0 - 66.0                       # boven de koppen, naast de knop om weg te gaan, met de punt omlaag naar wie het zegt
	b.position = strook.position + Vector2(12.0, r[1] + 8.0)
	b.size = Vector2(breed, SpreekBallon.hoogte(b.tekst(), breed))
	b.links = false
	b.boven = false
	b.punt = clampf((maxf(0.0, strook.koppen.midden(_losse_wie)) - 12.0) / breed, 0.08, 0.92)

## Wie er nu praat, op het vel of los; "" = niemand.
func wie_praat() -> String: return strook.wie() if strook.praat() else _losse_wie if _losse.visible and _losse.praat() else ""

## Wat het maatje bij de derde hint voordoet: een stap. Een vorm mag hier meer van maken.
func doe_voor() -> void:
	var z := zet()
	if not z.has("lees"): await doe_stap(z)

## Voert {"tik": ..} of {"sleep": ..} uit alsof het kind het deed, met een echte vinger op het scherm.
func doe_stap(z: Dictionary) -> void:
	var punten: Array = [z["tik"], z["tik"]] if z.has("tik") else z.get("sleep", [])
	if punten.is_empty(): return
	var v := alle_vlakken()
	if not v.has(punten[0]) or not v.has(punten[1]): return
	var van: Vector2 = v[punten[0]].get_center()
	var naar: Vector2 = v[punten[1]].get_center()
	_vinger(van, true)
	if van != naar:
		for i in range(1, 9):
			await wacht(40)
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.position = global_position + van.lerp(naar, i / 8.0)
			e.global_position = e.position
			get_viewport().push_input(e, true)
	_vinger(naar, false)

func _vinger(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = global_position + p
	e.global_position = e.position
	get_viewport().push_input(e, true)

## Knoppen en vlakken van deze vorm, op naam, in eigen coordinaten.
func alle_vlakken() -> Dictionary:
	var uit := vlakken()
	for k: BaseButton in find_children("*", "BaseButton", true, false):
		if k.is_visible_in_tree() and not k.disabled and not k.name.begins_with("@"): uit[str(k.name)] = Rect2(k.global_position - global_position, k.size * k.get_global_transform().get_scale())
	return uit

func wacht(ms: float) -> void:
	if Hoofd.rust: await get_tree().process_frame
	else: await get_tree().create_timer(ms / 1000.0).timeout

## Eigen vlakken van een vorm: geef ze hier bij op met super().merged({...}).
func vlakken() -> Dictionary:
	return strook.vlakken()

## Boven het vel van de strook: zover dekt dit blad de wereld af.
func bovenkant() -> float:
	return strook.bovenkant()

# ------------------------------------------------------------------ in de wereld (dekt = false)

## Het laagste punt van de plek dat te zien moet blijven, in kunstpixels.
func laagst() -> float: return 0.0

## Zoveel eenheden schuift de wereld daarvoor omhoog.
func til() -> float:
	if Hoofd.boek and bovenkant() >= size.y: return 0.0      # in het boek ligt er niets over de plek
	return clampf(laagst() * wereld.maat() + 8.0 - bovenkant(), 0.0, wereld.HOOG * wereld.maat() * 0.55)

## Hier wijst de punt van een ballon heen: naar wie het zegt.
func wijs(wie: String) -> float:
	var n: Node2D = wereld.wie(wie) if wereld != null else null
	return clampf(wereld.op_scherm(n.voet()).x, 30.0, size.x - 30.0) if n != null else size.x * 0.5

## Wie in de wereld zijn mond beweegt als deze figuur iets zegt; null = niemand (een kikker van de vorm zelf, iemand die slaapt).
func mond(wie: String) -> Node2D:
	var n: Node2D = wereld.wie(wie)
	return n if n != null and not n.slaapt() else null

## Er is geen groot portret, dus het dier zelf praat en doet er iets bij.
const GEBAAR := {"blij": "blij", "lacht": "juich", "schrik": "schrik", "sip": "sip", "denkt": "kijk"}
func _laat_praten() -> void:
	var n := mond(strook.wie()) if strook.zegt() else null
	if n == _praat and (n == null or strook.praat() == (n.houding == "praat")): return
	if is_instance_valid(_praat) and _praat.houding == "praat": _praat.houding = ""
	if n != null and n != _praat and GEBAAR.has(strook.gevoel()): n.doe(GEBAAR[strook.gevoel()], 900)
	_praat = n
	if n != null and strook.praat(): n.houding = "praat"

## Een toets doet nooit de knop die het laatst is aangetikt. Heeft de vorm zelf een knop Verder staan, dan is die het (praat er iemand, dan regelt het gesprek het).
func _op_toets(e: InputEventKey) -> void:
	if not is_visible_in_tree() or Hoofd.nu.blad() != self: return
	get_viewport().set_input_as_handled()
	if not e.pressed or e.echo or strook.bezig(): return
	for k: BaseButton in find_children("verder", "BaseButton", true, false): if k.is_visible_in_tree() and not k.disabled: k.pressed.emit()

func stand() -> Dictionary:
	var praat := strook.zegt()
	var rust_ := bezig or _toont and not praat
	var uit := {"spel": {"id": id, "vorm": str(get_meta("naam", "")), "deel": deel, "bezig": rust_, "hint": hint_nr, "vrij": vrij,
		"zet": ({"tik": "verder"} if strook.mag_verder() else {}) if praat else {} if rust_ else zet(), "omweg": {} if praat or rust_ else omweg()}}
	return uit.merged(strook.stand()).merged({"los": _losse.tekst() if _losse.visible else ""})

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and _losse.is_visible_in_tree() and not strook.bezig() and _losse.woord_op(e.position) >= 0: get_viewport().set_input_as_handled()      # een Button erachter luistert ook naar de aanraking zelf
	if SpelStrook.Gesprek.is_toets(e): _op_toets(e)
	if not e is InputEventMouseButton: return
	_stil = 0.0
	strook.wip(false)
	if e.button_index != MOUSE_BUTTON_LEFT: return
	var n := _losse.woord_op(e.position) if _losse.is_visible_in_tree() and not strook.bezig() else -1
	if e.pressed: _losse_woord = n
	if _losse_woord < 0: return
	get_viewport().set_input_as_handled()                    # een tik op een woord van een los gezegde zin spelt het
	if e.pressed: return
	if n == _losse_woord:
		if _losse.bezig(): _losse.maak_af()
		LeesRonde.zeg_woord(self, _losse.zin(), n)
	_losse_woord = -1

func _notification(wat: int) -> void:
	if wat != NOTIFICATION_EXIT_TREE: return
	if _mijn_licht: Boek.doek = []
	if wereld != null and is_instance_valid(wereld) and not dekt: wereld.call("laat_spreken")

func _process(delta: float) -> void:
	if wereld != null and not dekt:
		_laat_praten()
		if Hoofd.boek: wereld.call("laat_spreken", strook.wie() if strook.zegt() else "", strook.praat(), strook.gevoel() == "slaap", _praat)
	if Hoofd.boek:
		strook.koppen.vrij = kop_vrij()
		strook.koppen.los = _losse.visible and _losse.praat()
		if _losse.visible: leg_los(_losse)
		strook.koppen.boven = _losse.position.y + _losse.size.y + 14.0 if _losse.visible else 0.0
		if _mijn_licht or not boeklicht().is_empty(): Boek.doek = boeklicht()
		_mijn_licht = not boeklicht().is_empty()
	if not Hoofd.rust and Voorzeg.nu == null: _losse_s -= delta
	if _losse.visible and (_losse_s <= 0.0 or strook.bezig()): zwijg_los()
	if Hoofd.boek and _losse.visible and _losse.size.y > SpreekBallon.hoogte(_losse.tekst(), _losse.size.x) + 0.5: leg_los(_losse)      # had de vorige zin meer regels, dan houdt hij die hoogte een beeld lang vast
	if strook.zegt() or bezig: return
	_stil += delta
	if _stil >= WIP_NA:
		_stil = -INF
		strook.wip(not hints.is_empty())
