# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een gesprek: het dier groot in beeld, zijn zinnen een voor een in de ballon, en daarna hoogstens drie zinnen voor het kind.
##
##   begin({"zin": "Dank je wel!", "wie": "vos", "gevoel": "blij", "stem": "vos_1"})                       klaar({})
##   begin({"met": "dons",
##          "zeg": [["a1_dons_1", "dons", "blij", "Dag kuiken!"], ["a1_dons_2", "komma", "neutraal", "Zij zoekt haar bril."]],
##          "kies": [{"id": "bril", "zin": ["a1_k_bril", "Je bril zit op je hoofd, oma!"], "gehad": false}, ...]})
##                                                        klaar({"keuze": 0, "id": "bril", "hoe": "gelezen" | "getikt" | "vanzelf"})
##
## `zeg` mag ook `zinnen` heten. Met de knop `weg` of de terugknop stopt het kind het gesprek: {"weg": true}, en is het kind aan de
## beurt {"weg": true, "keuze": -1}.
##
## Een regel van `zeg` is [stem-id, wie, gevoel, tekst] of {"id", "wie", "gevoel", "tekst"}, met `plaat` erbij als er iets te zien is (een
## spoor): die staat dan groot op een kaartje boven de ballon, in plaats van het dier. `licht`: true = geen schaduw over de wereld (het feest). `slaapt`: true = `met` houdt zijn ogen dicht, wie er ook praat. Een zin van `kies` mag ook gewone tekst zijn.
## Heeft een figuur `ver` (een stem van heel diep), dan heeft hij geen portret en geen naam: na even stilte komt er een klein grijs ballonnetje uit dat ding.
## `helder`: dingen op de plek (["kijkrond"]) waar het nu om gaat. Zolang ze te zien zijn blijven ze licht terwijl de rest donker wordt, en staat er geen dier voor.
## De ballon ligt boven in het vel onder de wereld; het dier kijkt er met zijn schouders achter vandaan. Komen er kaartjes bij, dan groeit
## het vel naar boven zolang dat nodig is.
## `wie` is een figuur uit PratendPortret.figuren (door het verhaal gezet) of een naam uit portretten.json. Staan er twee in het gesprek,
## dan staat het maatje links en de ander rechts; wie praat staat vooraan.
## De dieren praten dierentaal: wat ze zeggen staat meteen helemaal in de ballon, en het kind leest het zelf. Niets gaat vanzelf verder.
## Een tik waar dan ook maakt het geluid af, en dan verder; is het kind aan de beurt, dan zegt een tik op het dier de zin nog eens. Een tik OP
## een woord in de ballon spelt dat woord (Voorzeg); vasthouden ook. Leest het kind de ballon hardop, dan kleurt hij mee (LeesRonde.zet_mee).
## Doet het oor of de microfoon niet mee, dan ligt het wachtblad erover (blad `luister`) tot het weer gaat; daar weglopen is weglopen uit het gesprek. Het blad
## "lezen" is hierop gebouwd.

const MARGE := 12.0
const BOVEN_VEL := 25.0            ## ruimte boven de ballon in het vel: daar komt het naamkaartje
const TUSSEN := 6.0
const PLAAT := 3.0                 ## eenheden per kunstpixel van zo'n plaatje, ongeveer
const DIEP_STIL := 1.1             ## s: roept het kind in een gat, dan is het eerst zo lang stil
const VEL_BOEK := 0.52             ## ligt het spel als een boek open, dan is het vel minstens dit deel van de bladzij; erboven staat het dier
const KRAP := 215.0                 ## in het boek: is er boven het vel minder dan dit, dan staat alleen wie praat er, kleiner
const DONKERE_KOP := Color(0.77, 0.71, 0.82)      ## in het aardedonker (de tunnel) is een kop gedempt, met een kringetje licht erachter
const DONKER_PAPIER := Color(0.91, 0.88, 0.94)    ## en zijn de ballon en de kaartjes dat ook een beetje
const SLUIT_AAN_MS := 120          ## een gesprek dat meteen op een ander volgt begint zonder overgang

class Vel extends StyleBox:
	const KLAVER := Color("f8ecdc")
	func _init() -> void: Boek.vellen.append(weakref(self))      # in het boek kleurt het mee als het avond wordt
	## Het vel onderin waar het kind leest en tikt. Het loopt links, rechts en onder uit beeld.
	func _draw(doek: RID, vlak: Rect2) -> void:
		var r := vlak.grow_individual(4, 0, 4, 12)
		PixelVak._vorm(doek, r, Stijl.RAND, 5)
		PixelVak._vorm(doek, r.grow(-2.0 * PixelVak.PX), Boek.papier(), 4)
		var p := PixelVak.PX                 # hier en daar een heel licht klavertje, zodat een leeg vel niet kaal is
		for rij in int(vlak.size.y / 44.0):
			for i in int(vlak.size.x / 64.0) + 1:
				var m := (Vector2(24 + i * 64 + (32 if rij % 2 == 1 else 0), 26 + rij * 44) / p).round() * p + vlak.position
				if m.x > vlak.end.x - 12.0: continue
				for b: Vector2 in [Vector2(-3, -3), Vector2(1, -3), Vector2(-3, 1), Vector2(1, 1)]:
					RenderingServer.canvas_item_add_rect(doek, Rect2(m + b * p, Vector2(3, 3) * p), Boek.papier(KLAVER))
				RenderingServer.canvas_item_add_rect(doek, Rect2(m + Vector2(-0.0, 4) * p, Vector2(1, 3) * p), Boek.papier(KLAVER))

## Een ding van de wereld dat boven de schaduw uit komt: hetzelfde plaatje op dezelfde plaats, nog een keer.
class Helder extends Control:
	var ids: Array = []
	func _init(ids_: Array) -> void:
		ids = ids_
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _dingen() -> Array:
		var w: Scherm = Hoofd.nu.scherm if Hoofd.nu != null else null
		if w == null or not w.has_method("op_scherm"): return []
		return ids.map(func(id: String) -> Dictionary: return w.call("ding", id)).filter(func(d: Dictionary) -> bool: return not d.is_empty() and d["s"].visible and d["s"].texture != null and d["s"].texture.get_width() > 3)
	func vlak() -> Rect2:
		var uit := Rect2()
		for d: Dictionary in _dingen(): uit = _op(d) if not uit.has_area() else uit.merge(_op(d))
		return uit
	func _op(d: Dictionary) -> Rect2:
		var s: Sprite2D = d["s"]
		return Rect2((Hoofd.nu.scherm.call("in_beeld", s.position + s.offset) as Vector2) - global_position, s.texture.get_size() * float(Hoofd.nu.scherm.call("maat")))
	func _process(_delta: float) -> void: queue_redraw()
	func _draw() -> void: for d: Dictionary in _dingen(): draw_texture_rect(d["s"].texture, _op(d), false)

## Een zacht kringetje licht achter wie er praat in het donker. In ringen van hele kunstpixels.
class Kring extends Control:
	var donker := 0.0
	var _m := Vector2.ZERO
	var _straal := 0.0
	var _was: Array = []
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func zet(m: Vector2, straal: float, sterk := 1.0) -> void:
		visible = donker > 0.0 and sterk > 0.0
		modulate.a = donker * sterk
		if _was == [m.round(), straal]: return
		_was = [m.round(), straal]
		_m = m
		_straal = straal
		queue_redraw()
	func _draw() -> void:
		var p := 2.0 * PixelVak.PX
		for ring in 4:
			var r := _straal * (1.0 - ring * 0.17)
			for i in range(-int(r / p), int(r / p) + 1):
				var half := roundf(sqrt(maxf(0.0, r * r - i * i * p * p)) / p) * p
				draw_rect(Rect2((_m / p).round() * p + Vector2(-half, i * p), Vector2(2.0 * half, p)), Color(1.0, 0.89, 0.62, 0.13))

## Hoe donker het nu op de plaat is zonder dat het avond is: 0 tot 1 (wereld.gd). Alleen het boek kijkt ernaar.
static func donkerte() -> float:
	var w: Scherm = Hoofd.nu.scherm if Hoofd.boek and Hoofd.nu != null else null
	return w.call("aardedonker") if w != null and w.has_method("aardedonker") else 0.0

## Zo groot kan een kop zijn in deze ruimte, in hele pixels van het scherm; 0 = hij past er niet.
static func kop_pixel(ruimte: float, s: float, hoogst: float) -> float:
	var n := floorf(minf(hoogst + 0.001, ruimte / (PratendPortret.HOOG - 8.0)) * s)
	return n / s if n / s >= 1.0 else 0.0

static var _vorig_eind := -100000
static var _laatste: Scherm        ## het gesprek van nu; een vorig blad dat aan het eind van het beeld weggaat laat zijn stem met rust

var ronde: LeesRonde
var fase: String:
	get: return ronde.fase if _in_ronde and ronde.visible else "spreekt"
var pogingen: int:
	get: return ronde.pogingen if ronde != null else 0

var _regels: Array[Dictionary] = []
var _kies: Array[Dictionary] = []
var _i := 0
var _in_ronde := false
var _na_spreken := Callable()
var _met := ""                     ## met wie het gesprek is
var _licht := false
var _slaapt := false
var _opzij := false                ## `opzij`: het dier staat links, want rechts in de wereld is iets te zien (het dier van sneeuw)
var _plaat := ""                   ## wat er nu op het kaartje staat
var _kaartje := Control.new()
var _bord: Control                 ## alleen bij "lezen": waar het van voorgelezen wordt
var _zacht_tot := 0
var _tussendoor := false           ## de ballon vraagt nu iets over de microfoon
var _terug_s := 0.0                ## s tot er na een zin tussendoor weer staat wat het dier vroeg
var _wacht := false                ## het wachtblad ligt erover
var _houdt := -1                   ## het woord in de ballon onder de vinger, of -1
var _hou_s := 0.0

var _alles := Control.new()
var _sluier := ColorRect.new()
var zien: Array[String] = []       ## `zien`: dingen op de plek waar het nu om gaat; de wereld schuift zo dat ze boven het vel te zien zijn, en de pijlen zijn weg
var _helder: Helder                ## null = er is niets dat licht moet blijven
var _portretten := {}              ## wie -> PratendPortret
var _kolom := VBoxContainer.new()
var _ballonrand := MarginContainer.new()
var _ballon := SpreekBallon.nieuw()
var _naam := PanelContainer.new()
var _naam_l := Label.new()
var _vel := PanelContainer.new()
var _grond := Panel.new()
var _inhoud := VBoxContainer.new()
var _knop := Button.new()
var _weg := Button.new()
var _spreker := ""
var _vooraan := ""                 ## tegen wie het kind praat, als dat niet de laatste spreker is
var _gat := ""                     ## het gat waar in dit gesprek een stem uit komt, ook als er nu een ander praat
var _ver := ""                     ## het ding waar de stem van nu uit komt, zie `ver`
var _stil := -1.0                  ## s tot dat ballonnetje komt; onder nul: er wordt niet gewacht
var _kant := 0.0                   ## waar het portret dan staat (deel van de breedte): aan de andere kant dan het gat. 0 = gewoon
var _top := INF                    ## waar het vel de vorige keer begon
var _pixel := 2.0
var _kring := Kring.new()
var _op_plaat: Scherm             ## de wereld waar wie praat meedoet (het boek)
var _letters := Vector2i.ZERO      ## in groep 5: de letters van [de kaartjes, de ballon] in dit gesprek (_pas_letters); 0 = de gewone
var _s := 1.0

func begin(g: Dictionary) -> void:
	_laatste = self
	_licht = bool(g.get("licht", false))
	_slaapt = bool(g.get("slaapt", false))
	if not g.get("helder", []).is_empty(): _helder = Helder.new(g["helder"])
	_opzij = bool(g.get("opzij", false))
	zien.assign(g.get("zien", []))
	_lees_in(g)
	_bouw()
	_volgende(0)

# ------------------------------------------------------------------ gegevens

func _lees_in(g: Dictionary) -> void:
	if g.has("figuren"): PratendPortret.figuren.merge(g["figuren"], true)
	for r in g.get("zeg", g.get("zinnen", [])): _regels.append(regel(r))
	if _regels.is_empty() and str(g.get("zin", "")) != "":
		_regels.append({"id": str(g.get("stem", "")), "wie": str(g.get("wie", "")), "gevoel": str(g.get("gevoel", "neutraal")), "tekst": str(g["zin"])})
	for k in g.get("kies", []): _kies.append(keus(k))
	_met = str(g.get("met", ""))
	if _met == "":
		for r in _regels: if _met == "" or not _is_maatje(r["wie"]): _met = r["wie"]

static func regel(r: Variant) -> Dictionary:
	if r is Dictionary: return {"id": str(r.get("id", "")), "wie": str(r.get("wie", "")), "gevoel": str(r.get("gevoel", "neutraal")), "tekst": str(r.get("tekst", "")),
		"plaat": str(r.get("plaat", ""))}
	if r is Array and r.size() >= 4: return {"id": str(r[0]), "wie": str(r[1]), "gevoel": str(r[2]), "tekst": str(r[3]), "plaat": str(r[4]) if r.size() > 4 else ""}
	return {"id": "", "wie": "", "gevoel": "neutraal", "tekst": str(r)}

static func keus(k: Variant) -> Dictionary:
	var uit := {"id": "", "stem": "", "tekst": "", "gehad": false}
	var zin: Variant = k
	if k is Dictionary:
		uit["id"] = str(k.get("id", ""))
		uit["gehad"] = bool(k.get("gehad", false))
		zin = k.get("zin", "")
	if zin is Array and zin.size() >= 2:
		uit["stem"] = str(zin[0])
		uit["tekst"] = str(zin[1])
	else: uit["tekst"] = str(zin)
	return uit

## Het gezicht van wie even niets zegt.
func _gewoon(wie: String) -> String:
	return "slaap" if _slaapt and wie == _met else "neutraal"

func _is_maatje(wie: String) -> bool:
	return bool(PratendPortret.figuren.get(wie, {}).get("volgt", false))

# ------------------------------------------------------------------ opbouw

func _bouw() -> void:
	gui_input.connect(_op_tik)
	_alles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Volgt dit meteen op een ander gesprek, dan mag er niets knipperen: buiten de overgang van Hoofd om.
	if Time.get_ticks_msec() - _vorig_eind < SLUIT_AAN_MS: _alles.top_level = true
	add_child(_alles)
	_alles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if Hoofd.boek and _alles.top_level:                     # los van dit blad: dan rekent het met het hele scherm, en niet met de bladzij
		_alles.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_alles.size = size
	_sluier.color = Color(Stijl.INKT, 0.32)
	_sluier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sluier.visible = _donker()
	_alles.add_child(_sluier)
	_sluier.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _helder != null:
		_alles.add_child(_helder)
		_helder.visible = not _licht and not Hoofd.boek                            # er ligt geen schaduw: dan hoeft er niets bovenuit te komen (de stenen in de beek), en lopen jullie er gewoon overheen
		_helder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _bord != null: _alles.add_child(_bord)
	_kring.hide()
	_alles.add_child(_kring)
	if _met != "": _portret(_met, _gewoon(_met))
	for r in _regels: _portret(r["wie"], r["gevoel"])

	_kaartje.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kaartje.hide()
	_kaartje.draw.connect(_teken_kaartje)
	_alles.add_child(_kaartje)

	_kolom.add_theme_constant_override("separation", 10 if _bord != null else 0)
	_kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alles.add_child(_kolom)
	_kolom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_kolom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_ballonrand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ballonrand.add_child(_ballon)
	if _bord != null: _kolom.add_child(_ballonrand)
	else:                                # de ballon boven in het vel, wat het kind doet onderin; wat over is zit ertussen
		_inhoud.add_child(_ballonrand)
		var ruimte := Control.new()
		ruimte.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ruimte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_inhoud.add_child(ruimte)
	_ballonrand.visible = not _regels.is_empty()

	var v := Vel.new()
	v.content_margin_left = _zij()
	v.content_margin_right = _zij()
	v.content_margin_top = MARGE if _bord != null or _regels.is_empty() else BOVEN_VEL
	v.content_margin_bottom = MARGE + size.y - veilig().end.y
	_vel.add_theme_stylebox_override("panel", v)
	if _bord != null:                    # dan staat het maatje tussen het bord en de knoppen, en is de grond een los vlak achter hem
		var leeg := StyleBoxEmpty.new()
		for kant in 4: leeg.set_content_margin(kant, v.get_content_margin(kant))
		_vel.add_theme_stylebox_override("panel", leeg)
		_grond.add_theme_stylebox_override("panel", v)
		_grond.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_alles.add_child(_grond)
		_alles.move_child(_grond, _sluier.get_index() + 1)
	_vel.gui_input.connect(_op_tik)      # het vel houdt een tik zelf tegen, en de ballon ligt erop
	_kolom.add_child(_vel)
	_inhoud.add_theme_constant_override("separation", int(TUSSEN))
	_inhoud.alignment = BoxContainer.ALIGNMENT_END
	_vel.add_child(_inhoud)
	_knop.name = "verder"
	_knop.text = "Verder"
	_knop.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	PixelIcoon.op(_knop, "verder")
	_knop.custom_minimum_size.y = LeesRonde.KNOP_HOOG
	_knop.pressed.connect(_op_verder)
	_inhoud.add_child(_knop)

	_naam.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAARS, Stijl.RAND, Vector2(9, 1), 0, 3))
	_naam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_naam_l.theme_type_variation = "Klein"
	_naam_l.add_theme_font_override("font", Stijl.LEES_VET)
	_naam.add_child(_naam_l)
	_naam.hide()
	_alles.add_child(_naam)

	_weg.name = "weg"
	_weg.theme_type_variation = "Rond"
	PixelIcoon.op(_weg, "weg")
	_weg.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_weg.size = Vector2(46, 46)
	_weg.pressed.connect(_op_weg)
	_alles.add_child(_weg)

	if not _kies.is_empty(): _maak_ronde()
	_ballon.uitgesproken.connect(_op_uitgesproken)
	_op_maat()
	resized.connect(func() -> void:
		_op_maat()
		_plaats(1.0))
	if Hoofd.nu != null: Hoofd.nu.gedraaid.connect(func() -> void: _na_draaien.call_deferred())
	_anker().item_rect_changed.connect(_op_ballon)
	if _anker() != _kolom: _kolom.item_rect_changed.connect(_op_ballon)      # soms groeit het vel eerst en schuift de kolom daarna pas omhoog: dan lag het naambordje een beeld lang over een kaartje
	_plaats.call_deferred(1.0)

## Een smallere bladzij: de kolom houdt anders soms de breedte van wat er een tel geleden nog in stond.
func _na_draaien() -> void:
	if not is_inside_tree(): return
	_op_maat()                           # nu pas weet het beeld hoeveel pixels een eenheid is
	_kolom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_kolom.offset_top = 0.0                                  # hij is weer zo hoog als wat erin staat, ook als dat zo nog lager wordt
	_plaats(1.0)

## Ligt dit blad over de wereld heen, dan is die zolang wat donkerder. In het boek ligt het ernaast.
func _donker() -> bool: return not _licht and not Hoofd.boek

## In het boek: een tik op de plaat is ook verder, en een tik op een woord in het grijze ballonnetje daar spelt het.
func naast(e: InputEvent) -> void: _op_tik(e)

## Waar het dier achter staat: het vel, of bij een bord de ballon.
func _anker() -> Control:
	return _ballonrand if _bord != null and _ballonrand.visible else _vel

## Het vel schuift op: het dier en zijn naam gaan in hetzelfde beeld mee.
func _op_ballon() -> void:
	_plaats(0.0)

func _maak_ronde() -> void:
	ronde = LeesRonde.new()
	ronde.doek = _alles
	_vul_ronde()
	ronde.af.connect(_op_af)
	ronde.gebeurt.connect(_op_gebeurt)

func _vul_ronde() -> void:
	ronde.stemmen = _kies.map(func(k: Dictionary) -> String: return k["stem"])
	_maak_kaarten(_kies.map(func(k: Dictionary) -> String: return k["tekst"]), _kies.map(func(k: Dictionary) -> bool: return k["gehad"]))
	ronde.kaarten.hide()
	_inhoud.add_child(ronde.kaarten)
	_inhoud.add_child(ronde)

func _maak_kaarten(teksten: Array, gehad: Array) -> void:
	ronde.maak(teksten, false, gehad)

func _portret(wie: String, gevoel: String) -> void:
	if wie == "" or _portretten.has(wie) or _portretten.size() > 1: return
	var gat := PratendPortret.ver(wie)
	if gat != "":
		_sluier.color.a = 0.10                             # het gaat om dat gat: de plek blijft licht
		_gat = gat
		_kies_kant()
		return
	var p := PratendPortret.new()
	p.zet(wie, gevoel)
	if not p.heeft():
		p.free()
		return
	_portretten[wie] = p
	_alles.add_child(p)
	if _kolom.get_parent() == _alles: _alles.move_child(p, _kolom.get_index())

## Hangt er een ballonnetje bij een gat in de plek, dan staat het dier aan de andere kant. In het boek ligt de plek ernaast: daar staat het gewoon in het midden.
func _kies_kant() -> void:
	_kant = 0.0 if Hoofd.boek else 0.79 if _vlak_van(_gat).get_center().x < size.x * 0.5 else 0.21

## Staat er in dit gesprek nooit een groot dier? In het boek is er altijd plaats voor.
func _geen_dier() -> bool: return Prent.ligt() and not Hoofd.boek

# ------------------------------------------------------------------ opmaak

## Het laagste stuk van het scherm dat het gesprek ooit inneemt; daarop kiezen we een keer hoe groot het portret is.
func _hoogste_ballon() -> float:
	var breed := _kolombreed()
	var in_vel := (BOVEN_VEL - MARGE + 2.0 * TUSSEN) if _bord == null and not _regels.is_empty() else 0.0       # de ballon hoort dan bij het vel
	var laatste := 0.0
	var hoogst := 0.0
	for r in _regels:
		laatste = SpreekBallon.hoogte(r["tekst"], breed, _letters.y)
		hoogst = maxf(hoogst, laatste)
	if _regels.is_empty() and Hoofd.boek: hoogst = SpreekBallon.hoogte("Lees de zin nog een keer, want ik hoorde nog niet alles.", breed, _letters.y)      # het maatje zegt misschien nog iets
	if Hoofd.boek: hoogst = maxf(hoogst, _ballon.custom_minimum_size.y)      # een kortere zin laat de ballon zo hoog als hij was
	var onder := 2.0 * MARGE + size.y - veilig().end.y
	if _bord != null: return onder + LeesRonde.KNOP_HOOG + hoogst + 10.0
	var h := onder + in_vel + LeesRonde.KNOP_HOOG + hoogst
	if not _kies.is_empty():
		var met := onder + in_vel + laatste + LeesRonde.strook_hoogte() + TUSSEN + 8.0 * (_kies.size() - 1)
		for k in _kies: met += LeesKaart.hoogte(k["tekst"], breed, false, _letters.x)
		h = maxf(h, met)
	return maxf(h, _vel.custom_minimum_size.y)

## Het vel gaat van rand tot rand; wat erop staat is hoogstens BREEDST breed, dan is een regel een letter of 40 lang.
const BREEDST := 528.0
## Op een tablet is een bord zo breed dat het onder de knoppen rechtsboven moet hangen. In het boek ook, als er dan genoeg over is voor het dier.
func _onder_knoppen() -> float:
	if _bord == null or not ruim() and not Hoofd.boek: return 0.0
	return 28.0 if ruim() or size.y - _hoogste_ballon() - veilig().position.y - 14.0 - _bord_hoog() >= 28.0 + 1.4 * PratendPortret.GEZICHT else 0.0
func _bord_hoog() -> float: return (_bord as LeesBord).hoogte(_kolombreed())
func _zij() -> float: return maxf(MARGE, roundf((size.x - BREEDST) * 0.5))
func _kolombreed() -> float: return size.x - 2.0 * _zij()

func _boven() -> float:
	var y := veilig().position.y + 6.0 + _onder_knoppen()
	return y + (_bord as LeesBord).hoogte(_kolombreed()) + 8.0 if _bord != null else y

## Het vel vult het lege stuk onder de plaat van de wereld (270 x 360), dan staat het dier in de wereld en verspringt er weinig.
## Hieronder dekt dit blad de wereld af. Staat het dier zelf groot in beeld, dan hoeft de wereld niet voor hem op te schuiven.
func bovenkant() -> float:
	if _plaat != "" or Prent.ligt() or _helder != null and _helder.visible and _helder.vlak().has_area(): return size.y      # zonder schaduw (`licht`) schuift de wereld gewoon op: dan zie je jezelf
	for wie: String in _portretten: if _portretten[wie].visible: return size.y
	return _anker().global_position.y - global_position.y

func vel_boven() -> float: return _anker().global_position.y - global_position.y

func _op_maat() -> void:
	for kant: int in [SIDE_LEFT, SIDE_RIGHT]:
		for v: StyleBox in [_vel.get_theme_stylebox("panel"), _grond.get_theme_stylebox("panel")]: if v is Vel or v is StyleBoxEmpty: v.set_content_margin(kant, _zij())
	for kant: String in ["margin_left", "margin_right"]: _ballonrand.add_theme_constant_override(kant, int(_zij()) if _bord != null else 0)
	_vel.custom_minimum_size.y = (maxf(0.0, size.y - size.x * 4.0 / 3.0) if not Hoofd.boek else roundf(size.y * VEL_BOEK)) if _bord == null else 0.0
	if _kant > 0.0: _vel.custom_minimum_size.y = maxf(_vel.custom_minimum_size.y, BOVEN_VEL + SpreekBallon.hoogte("Nat.", _kolombreed()) + LeesRonde.KNOP_HOOG + 2.0 * MARGE + size.y - veilig().end.y)      # hangt de ballon los bij het gat, dan zakt het vel niet weg, en het portret blijft heel
	if _gat != "" and (_kant > 0.0) == Hoofd.boek: _kies_kant()             # er is gedraaid
	if _helder != null: _helder.visible = not _licht and not Hoofd.boek
	for k: Button in [_knop, _weg]: k.focus_mode = Control.FOCUS_NONE if Hoofd.boek else Control.FOCUS_ALL      # een toets doet Verder, nooit de knop die het laatst is aangetikt
	_pas_letters()
	_kies_pixel()

## In groep 5 zijn de zinnen langer. Past het gesprek met de langste zinnen erin zo niet op dit scherm, met het dier er nog bij, dan worden de letters een tikje kleiner, tot
## Stijl.KLEINST. Dat ligt vast voor het hele gesprek: tussen twee zinnen verandert er niets. Op E4 gebeurt dit nooit.
func _pas_letters() -> void:
	if Stijl.niveau == "E4": return
	var s := maxf(0.01, get_viewport().get_final_transform().get_scale().x)
	var gezicht := ceilf(s - 0.01) / s * PratendPortret.GEZICHT
	_letters = Vector2i(Stijl.maat_kind(), Stijl.maat_dier())
	while maxi(_letters.x, _letters.y) > Stijl.KLEINST and size.y - _hoogste_ballon() - _boven() < gezicht:
		_letters = Vector2i(maxi(_letters.x - 1, Stijl.KLEINST), maxi(_letters.y - 1, Stijl.KLEINST))
	_ballon.maat = _letters.y
	if _bord == null and ronde != null: for k: LeesKaart in ronde.kaarten.get_children(): k.zin.zet_maat(_letters.x)

func _kies_pixel() -> void:
	_s = maxf(0.01, get_viewport().get_final_transform().get_scale().x)        # schermpixels per eenheid: een kunstpixel is er een heel aantal
	var ruimte := size.y - _hoogste_ballon() - _boven()
	if Hoofd.boek and _bord == null: ruimte = maxf(ruimte, minf(KRAP, size.y - _vel.custom_minimum_size.y - _boven()))      # komen er straks veel kaartjes, dan wordt hij dan pas kleiner (_plaats)
	_pixel = 0.0
	for n in range(1, 40):
		if n / _s <= (2.7 if not ruim() and not (Hoofd.boek and _portretten.size() < 2) else 3.4) and n / _s * PratendPortret.GEZICHT <= ruimte: _pixel = n / _s

## Waar een ding van de wereld nu op het scherm is.
func _vlak_van(ding: String) -> Rect2:
	var w: Scherm = Hoofd.nu.scherm if Hoofd.nu != null else null
	if w == null or not w.has_method("mond_van"): return Rect2()
	var r: Rect2 = w.call("mond_van", ding)
	return Rect2((w.call("in_beeld", r.position) as Vector2) - global_position, r.size * float(w.call("maat")))

## Het grijze ballonnetje hangt los bij het gat; wat een ander zegt staat gewoon in het vel.
func _leg_ballon() -> void:
	var los := _ver != ""
	if los != (_ballon.get_parent() == _alles):
		_ballon.get_parent().remove_child(_ballon)
		_ballon.custom_minimum_size.y = 0.0
		(_alles if los else _ballonrand).add_child(_ballon)
		_ballon.grijs = los
		_ballon.links = false
		_ballon.boven = true
		_ballon.scale = Vector2.ONE
		_ballon.modulate = Color.WHITE
	if los: _hang_ballon()

func _hang_ballon() -> void:
	var hier := Rect2(Vector2.ZERO, size) if not Hoofd.boek else Rect2(Hoofd.links.position - global_position, Hoofd.links.size)      # de bladzij waar het gat is
	var r := _vlak_van(_ver)
	var tekst := _ballon.tekst()
	var breed := minf(hier.size.x - 40.0 if not Hoofd.boek else 300.0, LeesZin.breedte(tekst, Stijl.MAAT_DIER) + 30.0)
	_ballon.size = Vector2(breed, LeesZin.hoogte(tekst, Stijl.MAAT_DIER, breed - 24.0) + 13.0)
	var m := r.get_center()
	var boven_ := veilig().position.y + 58.0
	if r.position.y - _ballon.size.y - 14.0 >= boven_ and m.x > hier.position.x + breed * 0.5 + 12.0 and m.x < hier.end.x - breed * 0.5 - 12.0:      # erboven
		_ballon.links = false
		_ballon.boven = false
		_ballon.punt = 0.5
		_ballon.position = Vector2(m.x - breed * 0.5, r.position.y - _ballon.size.y - 12.0).round()
	elif m.x < hier.get_center().x:                             # het gat zit links: dan ernaast
		_ballon.links = true
		_ballon.punt = 0.5
		_ballon.position = Vector2(r.end.x + 14.0, m.y - _ballon.size.y * 0.5).round()
	else:
		_ballon.links = false
		_ballon.boven = false
		_ballon.punt = 0.85
		_ballon.position = Vector2(m.x - breed * 0.85, maxf(boven_, r.position.y - _ballon.size.y - 12.0)).round()
	if not Hoofd.boek: return
	_ballon.position.x = clampf(_ballon.position.x, hier.position.x + 12.0, hier.end.x - breed - 12.0)      # nooit half van de plaat af
	if not _ballon.links: _ballon.punt = clampf((m.x - _ballon.position.x) / breed, 0.1, 0.9)

## Staan er twee, wie staat er dan klein links? Het maatje, ook bij een bord; is dat er niet, dan wie erbij kwam. "" = er is er maar een.
func _links() -> String:
	var wie := _portretten.keys()
	if wie.size() < 2: return ""
	for w: String in wie: if _is_maatje(w): return w
	return wie[0] if wie[1] == _met else wie[1]

## Hoe hoog het vel in deze beurt hoogstens komt. Dat wordt elk beeld gevraagd, en alle zinnen meten kost tijd: het blijft staan tot er iets verandert.
var _plan: Array = []
func ronde_top() -> float:
	var nu_ := [size, _ballon.custom_minimum_size.y, _vel.custom_minimum_size.y, _letters, _regels.size()]
	if _plan.is_empty() or _plan[0] != nu_: _plan = [nu_, size.y - _hoogste_ballon()]
	return _plan[1]

func _plaats(deel: float) -> void:
	if _alles.size != size: _alles.size = size
	if _alles.top_level: _alles.position.x = global_position.x      # in het boek begint dit blad pas bij de rechterbladzij
	_weg.position = Vector2(veilig().end.x - _weg.size.x - 6.0, veilig().position.y + 6.0)
	var top := _anker().global_position.y - (global_position.y if not _alles.top_level else 0.0)
	var vooraan := _vooraan if _vooraan != "" else _spreker
	if _top != INF and _top != top: for wie: String in _portretten: _portretten[wie].position.y += top - _top
	_top = top
	var boven := veilig().position.y + 6.0
	if _bord != null:
		boven += _onder_knoppen()
		_grond.position = Vector2(0, minf(size.x * 4.0 / 3.0, size.y - _vel.size.y))
		_grond.size = Vector2(size.x, size.y - _grond.position.y)
		_bord.size = Vector2(_bord.custom_minimum_size.x, 0)      # zo breed als zijn plaat: dan staan de letters erop
		var hoog := _bord.get_combined_minimum_size().y
		var vrij := size.y - _hoogste_ballon() - boven - hoog - (PratendPortret.GEZICHT * _pixel if not Hoofd.boek or not _portretten.is_empty() else 0.0) - 8.0       # vast, ook als de ballon verandert
		_bord.position = Vector2(roundf((size.x - _bord.size.x) * 0.5), boven + maxf(0.0, vrij * 0.5))
		boven += hoog + 8.0
	var twee := _portretten.size() > 1
	var links := _links()
	var basis := _pixel
	var alleen := ""                                               # in het boek, met een ballon en veel kaartjes: alleen wie praat, kleiner
	if Hoofd.boek and _bord == null and not _portretten.is_empty():
		var vrij := minf(top, ronde_top()) if _in_ronde else top
		vrij -= boven
		if twee and vrij < KRAP:
			alleen = _spreker if _portretten.has(_spreker) and _ballonrand.visible else vooraan if _portretten.has(vooraan) else _portretten.keys()[0]
			twee = false
		if vrij < KRAP: basis = minf(_pixel, kop_pixel(vrij, _s, _pixel))
	_kring.donker = donkerte()
	_kring.visible = false
	for wie: String in _portretten:
		var p: PratendPortret = _portretten[wie]
		var maatje := wie == links and alleen == ""
		var px := maxf(1.0 / _s, roundf(basis * 0.72 * _s) / _s) if maatje or _kant > 0.0 else maxf(1.0 / _s, basis)
		p.visible = basis >= 1.0 and (deel < 1.0 or top > 0.0) and _plaat == "" and not _geen_dier() and alleen in ["", wie]
		p.maat(px)
		var x := size.x * 0.5
		if twee: x = size.x * 0.21 if maatje else size.x * 0.62
		if _kant > 0.0 and not twee: x = size.x * _kant
		if _opzij and not Hoofd.boek: x = size.x * (0.27 if not twee else 0.14 if maatje else 0.40)
		var hoogte := PratendPortret.HOOG * px
		var y := maxf(top - hoogte + 8.0 * px, minf(boven, top - PratendPortret.GEZICHT * px))
		y = maxf(y, minf(p.hoed_boven(), y + 10.0 * px))                # een hoge punthoed blijft in beeld: de kop zakt dan iets
		if twee and wie != vooraan: y += 9.0 * px                      # wie luistert zakt een stukje achter de ballon
		var doel := Vector2(x - PratendPortret.BREED * px * 0.5, y)
		p.position = ((doel if deel >= 1.0 else p.position.lerp(doel, deel)) * _s).round() / _s
		if _helder != null and not Hoofd.boek and p.visible and Rect2(doel, Vector2(PratendPortret.BREED * px, top - doel.y)).grow(-6.0 * px).intersects(_helder.vlak()): p.visible = false
		var tint := Color.WHITE if not twee or wie == vooraan or vooraan == "" else Color(0.86, 0.83, 0.9)
		if _kring.donker > 0.0:
			tint *= Color.WHITE.lerp(DONKERE_KOP, _kring.donker)
			if p.visible and (not twee or wie == vooraan): _kring.zet(p.position + Vector2(PratendPortret.BREED * 0.5, 44.0) * px, 62.0 * px)
		p.modulate = p.modulate.lerp(tint, deel)
	if Hoofd.boek or _ballonrand.modulate != Color.WHITE:
		_ballonrand.modulate = Color.WHITE.lerp(DONKER_PAPIER, _kring.donker)
		if ronde != null: ronde.kaarten.modulate = _ballonrand.modulate
	if _plaat != "":
		_kaartje.position = Vector2((size.x - _kaartje.size.x) * 0.5, maxf(boven, top - _kaartje.size.y - 40.0)).round()
	if _ver != "": _hang_ballon()
	elif _portretten.has(_spreker):
		var p: PratendPortret = _portretten[_spreker]
		_ballon.punt = clampf((p.position.x + p.size.x * 0.5 - _zij()) / maxf(1.0, _ballon.size.x), 0.08, 0.92)
	_naam.visible = _naam_l.text != "" and _ballonrand.visible and _ver == "" and _stil < 0.0
	_naam.reset_size()
	var by := _ballonrand.global_position.y - (global_position.y if not _alles.top_level else 0.0)
	_naam.position = Vector2(minf(_zij() + _ballon.punt * _ballon.size.x + 16.0, size.x - _zij() - 6.0 - _naam.size.x), by - _naam.size.y + 6.0)

## Een spoor of een ding om goed naar te kijken.
func _toon_plaat(naam: String) -> void:
	naam = naam if Paneel.plaat(naam) != null else ""
	var nieuw := naam != _plaat and naam != ""
	_plaat = naam
	_kaartje.visible = naam != ""
	if naam == "": return
	_kaartje.size = Paneel.plaat(naam).maat() * _plaatpixel() + Vector2(36, 32)
	_kaartje.pivot_offset = _kaartje.size * 0.5
	_kaartje.queue_redraw()
	if nieuw and not Hoofd.rust:
		Geluid.speel("spoor")
		_kaartje.scale = Vector2(0.6, 0.6)
		create_tween().tween_property(_kaartje, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _plaatpixel() -> float:
	return maxf(1.0, roundf((PLAAT if not Hoofd.boek else 4.0) * _s)) / _s

func _teken_kaartje() -> void:
	if _plaat == "": return
	var ci := _kaartje.get_canvas_item()
	var r := Rect2(Vector2.ZERO, _kaartje.size)
	PixelVak._vorm(ci, r, Stijl.RAND, 5)
	PixelVak._vorm(ci, r.grow(-2.0 * PixelVak.PX), Stijl.PAPIER, 4)
	var q := Paneel.plaat(_plaat)
	var m := q.maat() * _plaatpixel()
	_kaartje.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_kaartje.draw_texture_rect(q.tex, Rect2(((r.size - m) * 0.5).round(), m), false)

func _process(delta: float) -> void:
	_plaats(1.0 if Hoofd.rust else 1.0 - exp(-delta * 14.0))
	if not _licht: _sluier.visible = _donker() and not Prent.ligt()      # die heeft zijn eigen schaduw, en moet zelf licht blijven
	if _stil >= 0.0:
		_stil -= delta
		if _stil < 0.0: _zeg_regel(_i)
	if _houdt >= 0:
		_hou_s += delta
		if _hou_s >= LeesRonde.HOUD_S:
			var w := _houdt
			_houdt = -1
			_help(w)
	if _terug_s > 0.0 and Voorzeg.nu == null and not (fase == "luistert" and ronde.begon()):          # niet terwijl het kind leest
		_terug_s -= delta
		if _terug_s <= 0.0: _vraag_terug()
	_doe_mee()
	var luistert := fase == "luistert" and Oor.nu == "luistert"
	var bij := _vooraan if _vooraan != "" else _spreker
	for wie: String in _portretten:
		_portretten[wie].praat = wie == _spreker and _ballon.praat()
		_portretten[wie].luistert = luistert and wie == bij

## Het boek: wie hier praat doet links op de plaat mee, met zijn mond en een praatwolkje.
func _doe_mee() -> void:
	var w: Scherm = Hoofd.nu.scherm if Hoofd.boek and Hoofd.nu != null and _doet_mee() else null
	if w != null and not w.has_method("laat_spreken"): w = null
	if _op_plaat != null and is_instance_valid(_op_plaat) and _op_plaat != w: _op_plaat.call("laat_spreken")
	_op_plaat = w
	if w == null: return
	var aan := _ver == "" and _stil < 0.0 and _ballonrand.visible and _spreker != "" and (not _in_ronde or _ballon.praat())
	w.call("laat_spreken", _spreker if aan else "", _ballon.praat(), _ballon.slaapt)

## Een speelvorm in de wereld doet dat zelf (Speelvorm._laat_praten).
func _doet_mee() -> bool: return true

## Enter en spatie doen Verder, maar alleen als die knop er staat: lezen is er nooit mee over te slaan, en de knop van hiervoor krijgt ze ook niet.
func _input(e: InputEvent) -> void:
	if not is_toets(e) or not is_visible_in_tree(): return
	get_viewport().set_input_as_handled()
	if e.pressed and not e.echo and _stil < 0.0 and _knop.is_visible_in_tree() and not _knop.disabled: _op_verder()

static func is_toets(e: InputEvent) -> bool: return e is InputEventKey and e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]

# ------------------------------------------------------------------ verloop

func _spreek(wie: String, gevoel: String, tekst: String, stem: String, daarna: Callable, met_geluid := true) -> void:
	Voorzeg.stop_nu()
	_na_spreken = daarna
	_terug_s = 0.0
	if _in_ronde: _portret(wie, gevoel)
	if _in_ronde: _ballon.custom_minimum_size.y = _ballon.size.y            # een kortere zin laat de kaarten niet verspringen
	if _portretten.has(wie):
		var p: PratendPortret = _portretten[wie]
		p.zet(wie, gevoel)
		p.get_parent().move_child(p, _kolom.get_index() - 1)          # wie praat staat vooraan
		if wie != _spreker: p.hop(4.0)
	_spreker = wie
	_vooraan = ""
	_ver = PratendPortret.ver(wie)
	_naam_l.text = PratendPortret.naam_van(wie)
	_ballonrand.show()
	_ballon.zeg(tekst)
	_ballon.slaapt = gevoel == "slaap"
	_ballon.show()
	_leg_ballon()
	if _ver != "" and not Hoofd.rust:
		_ballon.pivot_offset = Vector2(0.0 if _ballon.links else _ballon.size.x * _ballon.punt, _ballon.size.y * (0.5 if _ballon.links else 1.0))
		_ballon.scale = Vector2(0.1, 0.1)
		create_tween().tween_property(_ballon, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if Hoofd.nu.scherm.has_method("pufje"): Hoofd.nu.scherm.call("pufje", _ver)
	if _in_ronde: ronde.zet_mee(_meelezer())          # voor het geluid: daarna luistert de ronde misschien meteen
	if met_geluid: _ballon.spreek(tekst, stem, wie, gevoel)

## De ballon die meeluistert als het kind aan de beurt is.
func _meelezer() -> LeesZin:
	return _ballon.zin() if _ballonrand.visible and _ballon.tekst() != "" else null

## Begint de beurt van het kind vanzelf als het dier uitgepraat is? Anders staat er eerst de knop Verder.
func _vanzelf_verder() -> bool:
	return true

func _volgende(i: int) -> void:
	_i = i
	if i >= _regels.size():
		_na_regels()
		return
	if PratendPortret.ver(_regels[i]["wie"]) != "" and not Hoofd.rust:      # stil. En dan, van heel diep, heel zacht
		_stil = DIEP_STIL
		_knop.hide()
		_ballon.hide()
		return
	_zeg_regel(i)

func _zeg_regel(i: int) -> void:
	var r := _regels[i]
	var naar_kind := i == _regels.size() - 1 and ronde != null and not _in_ronde and _vanzelf_verder()
	_knop.visible = not naar_kind
	_toon_plaat(r.get("plaat", ""))
	_spreek(r["wie"], r["gevoel"], r["tekst"], r["id"], _na_regels if naar_kind else Callable())

func _op_uitgesproken() -> void:
	var c := _na_spreken
	_na_spreken = Callable()
	if c.is_valid(): c.call()

## Alles is gezegd: nu het kind, of klaar.
func _na_regels() -> void:
	if ronde == null or _in_ronde:
		_sluit({})
		return
	_in_ronde = true
	_knop.hide()
	ronde.kaarten.show()
	if _portretten.has(_met) and _met != _spreker and _is_maatje(_spreker): _vooraan = _met       # het kind praat tegen de ander
	ronde.zet_mee(_meelezer())
	ronde.begin()

## Het oor of de microfoon doet het niet: het verhaal wacht. Het blad gaat pas weg als het weer gaat, en dan begint de beurt opnieuw; of het kind loopt weg.
func _wachtblad() -> void:
	if _wacht or not is_inside_tree() or is_queued_for_deletion() or not _in_ronde or fase == "af": return
	_wacht = true
	var u: Dictionary = await Hoofd.nu.vraag("luister", {"nee": true})
	_wacht = false
	if not is_inside_tree() or is_queued_for_deletion(): return
	if not u.get("hoort", false):
		_loop_weg()
		return
	_vraag_terug()
	ronde.opnieuw()

func _loop_weg() -> void: _stop()

## Nog eens proberen of het oor het doet, en dan begint de beurt weer.
func _probeer_oor() -> void:
	if not _in_ronde or fase == "af": return
	ronde.pauze()
	await Hoofd.nu.vraag("luister", {"nee": true})
	if not is_inside_tree() or is_queued_for_deletion(): return
	_vraag_terug()
	ronde.opnieuw()

func _op_verder() -> void:
	if Time.get_ticks_msec() < _zacht_tot: return
	if not Hoofd.rust: _zacht_tot = Time.get_ticks_msec() + 250          # een dubbele tik slaat geen zin over
	Geluid.speel("tik")
	_verder()

func _verder() -> void:
	if _in_ronde and ronde.fase != "af": return
	_na_spreken = Callable()
	if _ballon.bezig(): _ballon.maak_af()
	_volgende(_i + 1)

## Tests en het verhaal mogen de knoppen ook zo bedienen.
func _begin_luisteren() -> void:
	if ronde != null: ronde.luister()

func _op_weg() -> void:
	Geluid.speel("terug")
	_stop()

## Het kind wil weg. Er gebeurt dan niets, en niemand zegt er iets van.
func _stop() -> void:
	if fase == "af": return
	Oor.stop()
	_sluit({"weg": true, "keuze": -1} if ronde != null else {"weg": true})

## Een tik telt bij het neerzetten van de vinger. Op een woord in de ballon pas bij het loslaten, en dan spelt hij dat woord: verder gaat het met een tik ernaast,
## of op Verder.
func _op_tik(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	var punt: Vector2 = e.global_position - global_position
	if e.pressed:
		_houdt = _ballon.woord_op(e.global_position) if _ballonrand.is_visible_in_tree() else -1
		_hou_s = 0.0
		if _houdt < 0: _getikt(punt)
	elif _houdt >= 0:
		var w := _houdt
		_houdt = -1
		_help(w)

## Hulp bij een woord uit de ballon. Is het kind aan de beurt, dan regelt de ronde het: het oor moet dan even dicht.
func _help(woord: int) -> void:
	if _ballon.bezig(): _ballon.maak_af()                # misschien begint nu ook de beurt van het kind; die wacht tot het woord uit is
	if _in_ronde and ronde.fase != "af": ronde.help(_ballon.zin(), woord)
	else: LeesRonde.zeg_woord(_alles, _ballon.zin(), woord)

func _getikt(punt: Vector2) -> void:
	if _stil >= 0.0: return
	if _ballon.bezig(): _ballon.maak_af()
	elif _knop.visible: _op_verder()
	elif _terug_s > 0.0: _vraag_terug()
	elif _portretten.has(_spreker) and Rect2(_portretten[_spreker].position, _portretten[_spreker].size).has_point(punt):
		_portretten[_spreker].hop()
		if fase != "luistert" and fase != "af" and _i < _regels.size():
			var r := _regels[_i]
			if r["wie"] == _spreker: _spreek(r["wie"], r["gevoel"], r["tekst"], r["id"], Callable())

func _op_gebeurt(wat: String) -> void:
	var wie := _vooraan if _vooraan != "" else (_spreker if _spreker != "" else _met)
	match wat:
		"nog_eens": _vaste("rest" if ronde.samen and ronde.begonnen() else "nogeens", ronde.luister)
		"tik_maar": _vaste("tikmaar")
		"klonkniet":                     # Klaar, en er was niets te horen
			_vaste("leesmaar")
			_terug_s = 2.0 + _ballon.tekst().split(" ").size()
		"vraagt":
			_vaste("toestaan")
			_tussendoor = true
		"hoorniet" when not Oor.tikken_mag: _wachtblad.call_deferred()
		"hoorniet", "leesmaar":          # een keer per verhaal; daarna staat er weer wat het dier vroeg
			if LeesRonde.gezegd.has(wat): return
			LeesRonde.gezegd[wat] = true
			_vaste(wat)
			_tussendoor = wat == "hoorniet"
			_terug_s = 2.0 + _ballon.tekst().split(" ").size()
		"klaarmaar": _vaste(wat)
		"opnieuw": _probeer_oor()
		"wacht": _vaste("wacht" if _kies.size() < 2 else "kiesmaar")
		"woord", "meegelezen": if _portretten.has(wie): _portretten[wie].hop(2.0)      # elk woord komt aan: een knikje
		"luistert":                      # de tussenvraag is beantwoord
			if _tussendoor: _vraag_terug()
			if _portretten.has(wie) and _portretten[wie].gevoel in ["denkt", "sip", "schrik"]: _portretten[wie].zet(wie, _gewoon(wie))
		"tikken": _vraag_terug()         # geen microfoon
		"begint": if _portretten.has(wie): _portretten[wie].hop(4.0)
		"goed":
			if _portretten.has(wie):
				if not (_slaapt and wie == _met): _portretten[wie].zet(wie, "lacht")
				_portretten[wie].hop(8.0)

## Wat het dier vroeg staat er weer, zonder geluid. Vroeg er niemand iets, dan gaat de ballon weg.
func _vraag_terug() -> void:
	_tussendoor = false
	if _i < _regels.size():
		var r := _regels[_i]
		if _ballon.tekst() != r["tekst"]: _spreek(r["wie"], r["gevoel"], r["tekst"], "", Callable(), false)
	elif _ballonrand.visible:
		_ballonrand.hide()
		ronde.zet_mee(null)

func _vaste(soort: String, daarna := Callable()) -> void:
	var z := LeesRonde.vaste(soort)
	var wie: String = z[1] if z[1] != "" else (_vooraan if _vooraan != "" else (_spreker if _spreker != "" else _met))
	_spreek(wie, z[2], z[3], z[0], daarna)

func _op_af(keuze: int, hoe: String) -> void:
	var uit := {"keuze": keuze, "hoe": hoe}
	if keuze < _kies.size() and _kies[keuze]["id"] != "": uit["id"] = _kies[keuze]["id"]
	_sluit(uit)

func _sluit(uitkomst: Dictionary) -> void:
	Voorzeg.stop_nu()
	Geluid.zwijg()
	_vorig_eind = Time.get_ticks_msec()
	klaar.emit(uitkomst)

func _exit_tree() -> void:
	if _laatste == self:                 # anders praat het volgende blad al
		_laatste = null
		Geluid.zwijg()
	if _op_plaat != null and is_instance_valid(_op_plaat): _op_plaat.call("laat_spreken")
	if not _grond.is_inside_tree(): _grond.queue_free()

func terug() -> bool:
	_stop()
	return true

func stand() -> Dictionary:
	var uit := {"tekst": _ballon.tekst(), "wie": _spreker, "naam": _naam_l.text, "praat": _ballon.bezig(), "fase": fase}
	if ronde != null and _in_ronde: uit.merge(ronde.stand(), true)
	uit["fase"] = fase
	return uit

## woord0_<nr>: de woorden van de ballon; een tik spelt het woord.
func vlakken() -> Dictionary:
	var uit := ronde.vlakken(self) if _in_ronde else {}
	if _ballonrand.is_visible_in_tree() and _ballon.is_visible_in_tree() and _ballon.tekst() != "":
		for j in _ballon.tekst().split(" ").size():
			var r := _ballon.zin().woord_vlak(j)
			uit["woord0_%d" % (j + 1)] = Rect2(r.position - global_position, r.size)
	return uit
