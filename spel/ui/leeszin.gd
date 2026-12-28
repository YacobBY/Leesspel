# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesZin
extends HFlowContainer
## Een zin waarvan de woorden mee kleuren. Elk woord is een eigen Label, gelijk aan `zin.split(" ")` en dus aan `raak` van het oor.
## Een gekleurd woord blijft gekleurd. Er is geen kleur voor "fout", en die komt er ook niet.
##   z.kleur([true, false, ...])   z.gloei = 2 (dat woord gloeit zacht; -1 = geen)   z.woord_op(punt) -> int   z.golf()
##   z.wacht([false, false, true])  die woorden zijn gehoord en worden nog goedgekeurd: er loopt een gele laadbalk over. Daarna kleur(), of wacht([])
##   z.tikbaar = true              een tik op een woord spelt het (voorzeg.gd), en niets erachter merkt er iets van; een tik ernaast is voor wat erachter ligt

const WIJS := 3                 ## over zoveel woorden loopt de gloed van wijs()
const WIJS_S := 0.45            ## ... zo lang per woord
const STEEN_AF := 5.0           ## zo ver na het woord ervoor begint de steen
const STEEN_IN := 13.0          ## en zo ver daarna het woord dat erop staat
const STREEP_S := 0.14          ## zo lang groeit de streep onder een gehoord woord
const VEEG_S := 0.36            ## zo lang loopt de gele balk over een woord dat gehoord is en nog niet vastligt: gemeten duurt het goedkeuren 0,31 tot 0,40 s
const VEEG_VOL := 0.08          ## goedgekeurd: zo snel loopt de balk dan vol
const VEEG_WEG := 0.22          ## ... en zo lang doet hij erover om weer te verdwijnen
const VEEG := Color("ffc23d")   ## dieper dan het geel van het kaartje dat voor ligt (Stijl.GEEL); de letters blijven er ruim leesbaar op
const BAAN := 0.3               ## de baan waar de balk overheen loopt: zo dun staat hij er meteen, over het hele woord
const GLANS_S := 0.9            ## om de zoveel tellen loopt er een glans over de balk: ook een volle balk staat niet stil
const GLANS := 5.0              ## zo breed is die glans (pixels van het spel), en hij staat schuin

class Woord extends Label:
	var gelezen := false
	var kleur_af := Stijl.GELEZEN
	var streep := 0.0:
		set(w):
			streep = w
			queue_redraw()
	var wacht := false          ## gehoord, nog niet goedgekeurd
	var veeg := 0.0:            ## zo vol is de gele balk (0 tot 1); de zin tekent hem, achter de letters
		set(w):
			veeg = w
			if get_parent() != null: get_parent().queue_redraw()
	var veeg_zicht := 1.0:
		set(w):
			veeg_zicht = w
			if get_parent() != null: get_parent().queue_redraw()
	var _veegt: Tween
	func zet_wacht(aan: bool, stil: bool, duur := VEEG_S) -> void:
		if aan == wacht: return
		wacht = aan
		if _veegt != null: _veegt.kill()
		if stil:
			veeg = 1.0 if aan else 0.0
			veeg_zicht = 1.0
			return
		_veegt = create_tween()
		if aan:
			veeg_zicht = 1.0
			_veegt.tween_property(self, "veeg", 1.0, duur * (1.0 - veeg))        # gelijkmatig, als een laadbalk
		else:
			_veegt.set_parallel()
			if gelezen: _veegt.tween_property(self, "veeg", 1.0, VEEG_VOL)
			_veegt.tween_property(self, "veeg_zicht", 0.0, VEEG_WEG * veeg_zicht)
			_veegt.chain().tween_callback(func() -> void:
				veeg = 0.0
				veeg_zicht = 1.0)
	func _draw() -> void:
		if not gelezen: return
		var y := get_theme_font("font").get_ascent(get_theme_font_size("font_size")) + 3.0
		draw_rect(Rect2(0, y, size.x * streep, 2.0 * PixelVak.PX), kleur_af)

var zin := ""
var gloei := -1:
	set(w):
		if w == gloei: return
		gloei = w
		_tijd = 0.0
		_loop()
		queue_redraw()
var steen := -1:                ## dit woord staat op een losse steen (-1 = geen), met wat lucht voor de steen en voor het woord
	set(w):
		steen = w
		for i in get_child_count():
			var leeg := StyleBoxEmpty.new()
			if i == w: leeg.content_margin_left = STEEN_IN
			get_child(i).add_theme_stylebox_override("normal", leeg)
		queue_redraw()
var ijs := false                ## na het laatste woord staat er nog een, onder een bobbel ijs: het kind leest het niet
var _midden := []               ## elk woord op zijn eigen steen: waar de stenen zijn (alleen op de mat, LeesBord)
var _tijd := 0.0
var _glans := 0.0               ## zo lang loopt de glans al over de gele balk
var _wijst: Tween
## Voor een zin die los in beeld staat. Een kaartje, een gesprek en een bord regelen hun tikken zelf: daar moet eerst het oor dicht.
var tikbaar := false:
	set(w):
		tikbaar = w
		set_process_input(w)
		if w: add_to_group("woorden")                       # Hoofd.stand() zegt waar ze staan
		elif is_in_group("woorden"): remove_from_group("woorden")
var _vinger := -1               ## de vinger ligt op dit woord
var kleur_veeg := VEEG
var veeg_onder := false         ## op een donker blad: geen vlak achter het woord (lichte letters op geel lees je niet), maar een streep eronder

static func maak(tekst: String, maat := 0) -> LeesZin:
	var z := LeesZin.new()
	z.zet(tekst, maat if maat > 0 else Stijl.maat_kind())
	return z

## Op een donker blad: lichte letters, en geel als ze gelezen zijn. Beide ruim leesbaar op Stijl.INKT.
func zet_donker() -> void:
	for w: Woord in get_children():
		if w.get_index() == steen: continue
		w.kleur_af = Color("ffd76a")
		w.add_theme_color_override("font_color", Color("f3ecff"))
	kleur_veeg = Color("ffd76a", 0.8)        # gelezen is daar geel met een streep: eerst komt de streep, dan worden de letters geel
	veeg_onder = true

func _ready() -> void:
	_loop()
	set_process_input(tikbaar)

## Elk beeld opnieuw tekenen hoeft alleen als er iets gloeit, beweegt of geladen wordt.
func _loop() -> void:
	set_process(gloei >= 0 or _beweegt() or not Hoofd.rust and wachtend().has(true))

## Beweegt er iets aan deze zin, ook als er niets gloeit?
func _beweegt() -> bool:
	return false

func zet(tekst: String, maat: int) -> void:
	zin = tekst
	gloei = -1
	for k in get_children():
		remove_child(k)
		k.queue_free()
	custom_minimum_size.y = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST        # de losse steen onder een woord; de letters zelf glad
	add_theme_constant_override("h_separation", tussen(maat))
	add_theme_constant_override("v_separation", 0)
	for w in tekst.split(" "):
		var l := Woord.new()
		l.text = w
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		l.add_theme_font_size_override("font_size", maat)
		add_child(l)

func zet_maat(maat: int) -> void:
	add_theme_constant_override("h_separation", tussen(maat))
	for w: Woord in get_children(): w.add_theme_font_size_override("font_size", maat)

static func tussen(maat: int) -> int:
	return roundi(maat * 0.29)

## Hoe hoog wordt een zin bij deze breedte? Zonder te wachten op de opmaak.
static func hoogte(tekst: String, maat: int, breed: float) -> float:
	var w := tekst.split(" ")
	var breedtes := []
	for x in w: breedtes.append(ceilf(Stijl.LEES.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x))
	return (rijen(w, breedtes, breed, tussen(maat))[-1] + 1) * ceilf(Stijl.LEES.get_height(maat))

## Op welke regel staat elk woord? Een los "'s" hoort bij het woord erna: "'s nachts" breekt niet af.
static func rijen(w: PackedStringArray, breedtes: Array, breed: float, sprong: int) -> Array[int]:
	var uit: Array[int] = []
	var x := 0.0
	var rij := 0
	for i in w.size():
		var b: float = breedtes[i]
		var met := b + sprong + float(breedtes[i + 1]) if hoort_bij(w[i]) and i + 1 < w.size() else b
		if x > 0.0 and x + met > breed:
			rij += 1
			x = 0.0
		uit.append(rij)
		x += b + sprong
	return uit

static func hoort_bij(w: String) -> bool: return w.to_lower() in ["'s", "’s"]

## De doos legt de woorden zelf op regels; alleen waar een "'s" onderaan bleef staan schuift het door naar zijn woord.
func _plak() -> void:
	var k := get_children()
	if k.is_empty() or steen >= 0 or ijs or alignment != FlowContainer.ALIGNMENT_BEGIN or not k.any(func(w: Woord) -> bool: return hoort_bij(w.text)): return
	var sprong := get_theme_constant("h_separation")
	var breedtes := k.map(func(w: Woord) -> float: return w.get_combined_minimum_size().x)
	var rij := rijen(PackedStringArray(k.map(func(w: Woord) -> String: return w.text)), breedtes, size.x, sprong)
	var hoog: float = k[0].size.y
	var x := 0.0
	for i in k.size():
		if i > 0 and rij[i] != rij[i - 1]: x = 0.0
		k[i].position = Vector2(x, rij[i] * hoog)
		x += breedtes[i] + sprong
	custom_minimum_size.y = (rij[-1] + 1) * hoog

## Hoe breed wordt een zin op een regel?
static func breedte(tekst: String, maat: int) -> float:
	var x := -float(tussen(maat))
	for w in tekst.split(" "): x += ceilf(Stijl.LEES.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x) + tussen(maat)
	return x

func zet_op_stenen(midden: Array) -> void:
	_midden = midden
	alignment = FlowContainer.ALIGNMENT_BEGIN

func _notification(wat: int) -> void:
	if wat == NOTIFICATION_SORT_CHILDREN:
		for i in mini(_midden.size(), get_child_count()): get_child(i).position = Vector2(roundf(_midden[i] - get_child(i).size.x * 0.5), 0.0)
		if _midden.is_empty(): _plak()

func raak() -> Array[bool]:
	var uit: Array[bool] = []
	for w: Woord in get_children(): uit.append(w.gelezen)
	return uit

## Kleurt bij wat gehoord is; nooit terug. Geeft hoeveel woorden er nieuw bij kwamen.
func kleur(nieuw: Array) -> int:
	var erbij := 0
	for i in mini(get_child_count(), nieuw.size()):
		var w: Woord = get_child(i)
		if bool(nieuw[i]) and not w.gelezen:
			w.gelezen = true
			if w.wacht:
				w.zet_wacht(false, not is_inside_tree() or Hoofd.rust)
				_loop()
			w.add_theme_color_override("font_color", w.kleur_af)
			if is_inside_tree() and not Hoofd.rust: w.create_tween().tween_property(w, "streep", 1.0, STREEP_S)
			else: w.streep = 1.0
			erbij += 1
			if gloei == i: gloei = -1
	if erbij > 0:
		if _wijst != null: _wijst.kill()
		if not _midden.is_empty(): queue_redraw()
	return erbij

## Deze woorden zijn gehoord, maar het oor wacht nog even of ze blijven staan: er loopt een gele laadbalk over, van links naar rechts, en die is
## vol als het woord wordt goedgekeurd (`duur`: kort als het oor het woord al heeft, langer als het spel wacht tot het kind echt klaar is). Duurt
## het langer, dan blijft er een glans over lopen: het staat nooit stil. Komt daarna kleur(), dan zijn ze goedgekeurd; komt er wacht() zonder, dan
## gaat de balk stil weer weg. Geen kleur voor "fout": er verdwijnt alleen iets dat er net stond.
func wacht(rij: Array, duur := VEEG_S) -> void:
	var stil := not is_inside_tree() or Hoofd.rust
	var liep := wachtend().has(true)
	for i in get_child_count():
		var w: Woord = get_child(i)
		var aan := i < rij.size() and bool(rij[i]) and not w.gelezen
		if aan and gloei == i: gloei = -1
		w.zet_wacht(aan, stil, duur)
	if not liep: _glans = 0.0
	_loop()

func wachtend() -> Array[bool]:
	var uit: Array[bool] = []
	for w: Woord in get_children(): uit.append(w.wacht)
	return uit

func kleur_alles() -> void:
	var a := []
	a.resize(get_child_count())
	a.fill(true)
	kleur(a)

## Kleurt de rest een voor een, van links naar rechts.
func veeg(per := 0.05) -> void:
	if not Hoofd.rust:
		for i in get_child_count():
			if get_child(i).gelezen: continue
			var een := []
			een.resize(i + 1)
			een.fill(false)
			een[i] = true
			kleur(een)
			await get_tree().create_timer(per).timeout
	kleur_alles()

## De woorden springen een voor een even op: de zin is af.
func golf() -> void:
	if Hoofd.rust or not is_inside_tree(): return
	for i in get_child_count():
		var w: Woord = get_child(i)
		var y := w.position.y
		var t := w.create_tween()
		t.tween_interval(i * 0.045)
		t.tween_property(w, "position:y", y - 5.0 * PixelVak.PX, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(w, "position:y", y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## Hier kun je beginnen: de gloed loopt over een paar woorden, vanaf `van`.
func wijs(van: int) -> void:
	if van >= get_child_count(): return
	if _wijst != null: _wijst.kill()
	_licht_op(van)
	if Hoofd.rust or not is_inside_tree(): return
	_wijst = create_tween()
	for i in range(van + 1, mini(van + WIJS, get_child_count())): _wijst.tween_callback(_licht_op.bind(i)).set_delay(WIJS_S)
	_wijst.tween_callback(set.bind("gloei", -1)).set_delay(WIJS_S)

## Deze gloed is kort, en begint dus meteen helder.
func _licht_op(i: int) -> void:
	gloei = i
	_tijd = 0.5

## Het woord onder dit punt (eigen coordinaten), met wat ruimte eromheen; -1 als daar niets staat.
func woord_op(punt: Vector2) -> int:
	for i in get_child_count():
		var w: Woord = get_child(i)
		if Rect2(w.position, w.size).grow_individual(4, 1, 4, 1).has_point(punt): return i
	return -1

func woord_vlak(i: int) -> Rect2:
	var w: Woord = get_child(i)
	return Rect2(w.global_position, w.size)

func _input(e: InputEvent) -> void:
	if not tikbaar or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	var n := woord_op(get_global_transform().affine_inverse() * e.position) if _ligt_bovenop() else -1
	if e is InputEventScreenTouch:                              # eerst komt de aanraking zelf, en daar luistert een Button ook naar; wij doen iets met de muis die erop volgt
		if n >= 0 or _vinger >= 0: get_viewport().set_input_as_handled()
		return
	if e.pressed: _vinger = n
	if _vinger < 0: return
	get_viewport().set_input_as_handled()
	if e.pressed: return
	if n == _vinger: spel(n)
	_vinger = -1

## Is de zin te zien, en ligt er geen blad overheen?
func _ligt_bovenop() -> bool:
	var b := Hoofd.nu.blad() if Hoofd.nu != null else null
	return is_visible_in_tree() and (b == null or b.is_ancestor_of(self))

## Spelt een woord, over het hele scherm heen. Wie het zei is dan uitgepraat.
func spel(woord: int) -> void:
	var op := get_parent()
	while op != null and not op is Scherm: op = op.get_parent()
	if op == null: return
	Geluid.zwijg()
	LeesRonde.zeg_woord(op, self, woord).z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 1

## Wordt er nu een woord van deze zin gespeld?
func wordt_gespeld() -> bool:
	return Voorzeg.nu != null and Voorzeg.nu.zin == self

func _process(delta: float) -> void:
	_tijd += delta
	_glans += delta
	queue_redraw()

## De gloed ligt achter de letters, in vier rustige treden. Het contrast van de letters blijft ruim genoeg.
func _draw() -> void:
	for i in mini(_midden.size(), get_child_count()):
		if get_child(i).gelezen: _leg("steen_licht#%d" % i, Vector2(_midden[i], size.y * 0.5))
	if steen >= 0 and steen < get_child_count():
		var s: Woord = get_child(steen)
		var k := _breedte(s.size.x - STEEN_IN + 5.0)
		_leg("woordsteen#%d" % k, s.position + Vector2((22.0 + 8.0 * k) * PixelVak.PX + STEEN_AF, s.size.y * 0.5))
	if ijs and get_child_count() > 0:
		var s: Woord = get_child(-1)
		var naast := size.x - s.position.x - s.size.x - 6.0
		var onder := naast < 44.0 * PixelVak.PX                 # past het er niet meer naast, dan begint het woord op een nieuwe regel, zoals elk woord
		var k := _breedte(minf(naast, 90.0) - 14.0) if not onder else 0
		var m := s.position + Vector2(s.size.x + 6.0 + (22.0 + 8.0 * k) * PixelVak.PX, s.size.y * 0.5)
		if onder: m = Vector2(2.0 + 22.0 * PixelVak.PX, s.position.y + s.size.y * 1.5 + 4.0)
		var hoog := s.position.y + s.size.y * 2.0 + 6.0 if onder else 0.0
		if absf(custom_minimum_size.y - hoog) > 0.5: set_deferred("custom_minimum_size", Vector2(custom_minimum_size.x, hoog))
		var maat := s.get_theme_font_size("font_size")
		_leg("woordijs#%d" % k, m)
		var af := (s.size.y - Stijl.LEES_VET.get_height(maat)) * 0.5 + Stijl.LEES_VET.get_ascent(maat)      # de eerste letter schemert erdoor: daar heeft het maatje het over
		draw_string(Stijl.LEES_VET, Vector2(m.x - (22.0 + 8.0 * k) * PixelVak.PX + 12.0, m.y - s.size.y * 0.5 + af), "b", HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("3f6f9f", 0.78))
	for i in get_child_count():
		var v: Woord = get_child(i)
		if not v.wacht and v.veeg <= 0.0 or v.veeg_zicht <= 0.0: continue
		var vlak := Rect2(v.position, v.size).grow_individual(-STEEN_IN if i == steen else 4.0, -1.0, 4.0, -1.0)
		if veeg_onder:
			var maat := v.get_theme_font_size("font_size")
			vlak = Rect2(v.position.x, v.position.y + v.get_theme_font("font").get_ascent(maat) + 3.0, v.size.x, 3.0 * PixelVak.PX)
		var hoek := 0 if veeg_onder else 3
		var vol := vlak.position.x + roundf(vlak.size.x * v.veeg / PixelVak.PX) * PixelVak.PX
		_stuk(vlak, vlak.position.x, vlak.end.x, Color(kleur_veeg, kleur_veeg.a * BAAN * v.veeg_zicht), hoek)
		_stuk(vlak, vlak.position.x, vol, Color(kleur_veeg, kleur_veeg.a * v.veeg_zicht), hoek)
		if not v.wacht or Hoofd.rust: continue
		var ver := fposmod(_glans, GLANS_S) / GLANS_S * (vlak.size.x + vlak.size.y * 0.5 + GLANS * PixelVak.PX)
		var x := vlak.position.x - vlak.size.y * 0.5 - GLANS * PixelVak.PX + roundf(ver / PixelVak.PX) * PixelVak.PX
		_stuk(vlak, x, x + GLANS * PixelVak.PX, Color(1, 1, 1, 0.5), hoek, 0.5, vol)
	if gloei < 0 or gloei >= get_child_count(): return
	var w: Woord = get_child(gloei)
	var sterk := roundf((0.5 - 0.5 * cos(_tijd * TAU / 1.6)) * 3.0) / 3.0
	PixelVak._vorm(get_canvas_item(), Rect2(w.position, w.size).grow_individual(5, 0, 5, 0), Color(Stijl.ROZE, 0.35 + 0.65 * sterk), 3)

## Een stuk van een pixelvak met ronde hoeken: wat er van `r` tussen x0 en x1 ligt (en voor `tot`). `schuin` = zoveel pixels schuift elke rij
## op ten opzichte van de rij eronder: zo staat de glans schuin op de balk.
func _stuk(r: Rect2, x0: float, x1: float, kleur: Color, hoek: int, schuin := 0.0, tot := INF) -> void:
	var trap: Array = PixelVak.TRAP[hoek]
	var y := r.position.y
	var boven := 0
	while y < r.end.y - 0.01:
		var h := minf(PixelVak.PX, r.end.y - y)
		var onder := floori((r.end.y - y - h) / PixelVak.PX + 0.01)
		var k := mini(boven, onder)
		var in_: float = trap[k] * PixelVak.PX if k < trap.size() else 0.0
		var s := roundf(onder * schuin) * PixelVak.PX
		var a := maxf(r.position.x + in_, x0 + s)
		var b := minf(minf(r.end.x - in_, x1 + s), tot)
		if b > a: draw_rect(Rect2(a, y, b - a, h), kleur)
		y += h
		boven += 1

## De smalste losse steen (0 tot 4, van 44 tot 108 breed) waar een woord van deze breedte op past; hij begint vlak voor het woord.
static func _breedte(b: float) -> int:
	return clampi(ceili(((b + 9.0) / PixelVak.PX - 44.0) / 16.0), 0, 4)

## Een plaatje uit beeld/leesding met zijn midden op `m`, achter de letters.
func _leg(naam: String, m: Vector2) -> void:
	var q := Platen.plaat("leesding", naam)
	if q != null: draw_texture_rect(q.tex, Rect2(((m + q.schuif * PixelVak.PX) / PixelVak.PX).round() * PixelVak.PX, q.maat() * PixelVak.PX), false)
