# SPDX-License-Identifier: GPL-3.0-or-later
class_name Boek
extends Control
## Het opengeslagen boek waar het spel in ligt als het toestel op zijn kant ligt (Hoofd.boek): een tafel, de kaft, en de twee bladzijden. Hoofd heeft er
## twee: een onder het scherm, en een onder het bovenste blad, zodat de tas op de rechterbladzij daar niet doorheen schijnt.
##   b.zet(true, true)            de linker- en de rechterbladzij, op de tafel
##   b.zet(false, true, false)    alleen de rechter, zonder tafel eromheen
##   b.zet(false, false)          een staande bladzij in het midden (een scherm dat niets van het boek weet)
## De kaft heeft de kleur van het jaargetijde. Is het in de plaat avond of nacht, of speelt er een groot moment, dan zijn papier en tafel mee donker: zoals een boek
## bij dat licht. Een scherm zegt zelf hoe licht het is met boeklicht() -> [papier, tafel] (wereld.gd), en wie zelf iets papierkleurigs tekent vraagt Boek.papier()
## en zit in de groep "papier": dan tekent hij opnieuw als het licht verandert.
##
## Voor een blad op de rechterbladzij:
##   Boek.fond(self, node)        node is zijn eigen achtergrond; die is weg zolang het blad op de bladzij van het boek ligt, want dan is er al papier
##   Boek.breed(self, 324.0)      zo breed mag zijn inhoud zijn: op een telefoon wat hij was, in het boek iets meer (Boek.houd_breed: ook na draaien)
##   Boek.vouw(doek, vlak)        de schaduw van de vouw, voor wie zijn hele bladzij zelf tekent
##   Boek.ornament(doek, midden)  een plaatje van het jaargetijde tussen twee streepjes, boven een kopje

const PX := PixelVak.PX
const TAFEL := Color("d9b48c")          ## ook in web/shell.html (.boek)
const NAAD := Color("c79f75")
const NERF := Color("d0a97f")
const KAFT := {"": Color("8f7bb0"), "herfst": Color("bd7b57"), "winter": Color("7489b8"), "lente": Color("c98aa4")}      ## "" = zomer, en het beginscherm
const LINT := {"": Color("f0bd62"), "herfst": Color("e9c46f"), "winter": Color("e8edf8"), "lente": Color("a9c98f")}
const PLANK := 104.0                    ## zo breed is een plank van de tafel
const VOUW := 11                        ## kunstpixels: zo ver loopt de schaduw van de vouw over de bladzij
const KLAVER := Color("f8ecdc")
## [papier, tafel]: waar hun kleur mee vermenigvuldigd wordt. Ook op het donkerste papier zijn de letters nog bijna vijf keer zo donker als het papier.
const DAG := [Color.WHITE, Color.WHITE]
const AVOND := [Color(0.89, 0.88, 0.96), Color(0.68, 0.64, 0.76)]
const NACHT := [Color(0.78, 0.77, 0.88), Color(0.42, 0.40, 0.56)]
const GROOT := [Color(0.88, 0.86, 0.91), Color(0.52, 0.47, 0.55)]      ## een groot moment overdag

static var licht: Array = DAG           ## zo licht is het nu
static var doek: Array = []             ## hangt er een donker doek voor de plaat (Verhaal.Vlak), dan is het zo donker; [] = er hangt niets
static var vellen: Array[WeakRef] = []  ## elk vel van een gesprek (Gesprek.Vel), dat dan opnieuw getekend moet worden

var vol := false                        ## er ligt een plaat over de hele linkerbladzij: dan is daar niets van te zien
var _l := false
var _r := false
var _op := true
var _was: Array = []

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()

func zet(links: bool, rechts: bool, tafel := true) -> void:
	visible = Hoofd.boek and (links or rechts or tafel)
	_l = links
	_r = rechts
	_op = tafel
	queue_redraw()

static func papier(kleur := Stijl.ROOM) -> Color: return kleur * (licht[0] as Color) if Hoofd.boek else kleur

## Het licht van wat er links te zien is. Alleen het boek onder het scherm rekent het uit; het papier onder een blad kleurt mee.
func _process(delta: float) -> void:
	if not visible: return
	if _op:
		var s := Hoofd.nu.scherm if Hoofd.nu != null else null
		var doel: Array = doek if not doek.is_empty() else s.call("boeklicht") if s != null and s.has_method("boeklicht") else DAG
		var deel := 1.0 if Hoofd.rust else 1.0 - exp(-delta * 4.0)
		var nu := [(licht[0] as Color).lerp(doel[0], deel), (licht[1] as Color).lerp(doel[1], deel)]
		licht = doel if _bijna(nu, doel) else nu
	if _was == [licht, Platen.jaar]: return
	if _op and (_was.is_empty() or _was[0] != licht): Brug.stuur("tafel", {"kleur": "#" + (TAFEL * (licht[1] as Color)).to_html(false)})
	_was = [licht, Platen.jaar]
	queue_redraw()
	if not _op: return
	get_tree().call_group("papier", "queue_redraw")
	vellen = vellen.filter(func(v: WeakRef) -> bool: return v.get_ref() != null)
	for v in vellen: (v.get_ref() as StyleBox).emit_changed()

static func _bijna(a: Array, b: Array) -> bool:
	for i in 2:
		var d: Color = a[i] - b[i]
		if absf(d.r) + absf(d.g) + absf(d.b) > 0.012: return false
	return true

func _draw() -> void:
	if not Hoofd.boek: return
	var l := Hoofd.links
	var r := Hoofd.rechts
	if _op:
		_teken_tafel()
		if not _l and not _r: _teken_los(Hoofd.vlak_van("midden"))
		else: _teken_kaft(Rect2(l.position, Vector2(r.end.x - l.position.x, l.size.y)))
	if _l and vol: draw_rect(l, papier())
	elif _l: _teken_leeg(l, true)
	if _r: _teken_leeg(r)

# Dit staat er elk beeld, ook op een laptop zonder grafische kaart. Daarom zijn de tafel en de klavertjes elk een plaatje dat naast zichzelf past, en is van de kaft
# alleen getekend wat er te zien is: smalle strookjes, geen vlakken onder het hele boek.

static var _plaat_tafel: ImageTexture
static var _plaat_klaver: ImageTexture

## Zeven planken van 78 hoog; elke 255 kunstpixels komt hetzelfde terug.
static func _maak_tafel() -> ImageTexture:
	var b := 255
	var h := int(PLANK / PX)
	var img := Image.create_empty(b, h * 7, false, Image.FORMAT_RGB8)
	img.fill(TAFEL)
	var streep := func(x: int, y: int, lang: int, hoog: int, kleur: Color) -> void:
		for i in lang: img.fill_rect(Rect2i(posmod(x + i, b), y, 1, hoog), kleur)
	for n in 7:
		var y := n * h
		streep.call(0, y, b, 1, NAAD)
		var x := fposmod(n * 217.0, 340.0) - 60.0
		streep.call(int(roundf(x / PX)), y, 1, h, NAAD)         # de naad tussen twee planken, en wat nerf
		for i in 5: streep.call(int(roundf((x + 24.0 + i * 61.0) / PX)), y + int(roundf((17.0 + fposmod(i * 37.0 + n * 23.0, 72.0)) / PX)), 16 + i % 3 * 9, 1, NERF)
	return ImageTexture.create_from_image(img)

## Twee klavertjes, schuin onder elkaar.
static func _maak_klaver() -> ImageTexture:
	var img := Image.create_empty(48, 66, false, Image.FORMAT_RGBA8)
	for m: Vector2i in [Vector2i(12, 20), Vector2i(36, 53)]:
		for b: Vector2i in [Vector2i(-3, -3), Vector2i(1, -3), Vector2i(-3, 1), Vector2i(1, 1)]: img.fill_rect(Rect2i(m + b, Vector2i(3, 3)), KLAVER)
		img.fill_rect(Rect2i(m + Vector2i(0, 4), Vector2i(1, 3)), KLAVER)
	return ImageTexture.create_from_image(img)

## Alleen naast het boek; rechts begint het plaatje op een naad waar het past, en wat daarvan onder het boek komt ligt er straks onder.
func _teken_tafel() -> void:
	if _plaat_tafel == null: _plaat_tafel = _maak_tafel()
	var midden := Hoofd.vlak_van("midden") if not _l and not _r else Hoofd.links.merge(Hoofd.rechts)
	var stap := _plaat_tafel.get_width() * PX
	var rechts := floorf(midden.end.x / stap) * stap
	for r: Rect2 in [Rect2(0.0, 0.0, midden.position.x, size.y), Rect2(rechts, 0.0, size.x - rechts, size.y)]:
		if r.size.x <= 0.0: continue
		draw_set_transform(r.position, 0.0, Vector2(PX, PX))
		draw_texture_rect(_plaat_tafel, Rect2(Vector2.ZERO, r.size / PX), true, licht[1])
	draw_set_transform(Vector2.ZERO)

## Een lege bladzij van het boek zelf; voor een ander doek is er teken_bladzij().
func _teken_leeg(r: Rect2, linker := false) -> void:
	if _plaat_klaver == null: _plaat_klaver = _maak_klaver()
	draw_rect(r, papier())
	draw_set_transform(r.position + Vector2(24.0, 0.0), 0.0, Vector2(PX, PX))
	draw_texture_rect(_plaat_klaver, Rect2(0.0, 0.0, floorf((r.size.x - 28.0) / 64.0) * 48.0, r.size.y / PX), true, licht[0])
	draw_set_transform(Vector2.ZERO)
	if linker: _vouw_links(self, r, 0.13)
	else: vouw(self, r)

## Naast r, links en rechts, een strookje van `van` tot `tot` kunstpixels buiten de rand.
func _strookjes(r: Rect2, van: float, tot: float, kleur: Color) -> void:
	draw_rect(Rect2(r.position.x - tot * PX, r.position.y, (tot - van) * PX, r.size.y), kleur)
	draw_rect(Rect2(r.end.x + van * PX, r.position.y, (tot - van) * PX, r.size.y), kleur)

func _schaduw(r: Rect2, naast := 0.0) -> void:
	for i in 6: _strookjes(r, naast + i * 2.0, naast + i * 2.0 + 2.0, Color(Stijl.RAND, 1.0 - pow(1.0 - 0.045, 6 - i)))

func _teken_kaft(r: Rect2) -> void:
	var t: Color = (licht[0] as Color).lerp(licht[1], 0.5)
	var kaft: Color = KAFT.get(Platen.jaar, KAFT[""]) * t
	_schaduw(r, 8.0)
	_strookjes(r, 7.0, 8.0, Stijl.RAND)
	_strookjes(r, 3.0, 7.0, kaft)
	draw_rect(Rect2(r.position.x - 7.0 * PX, 0, PX, r.size.y), kaft.lightened(0.28))
	draw_rect(Rect2(r.end.x + 6.0 * PX, 0, PX, r.size.y), kaft.darkened(0.16))
	_strookjes(r, 2.0, 3.0, Stijl.RAND)
	_strookjes(r, 1.0, 2.0, Color("e4d8cc") * t)              # de randen van de bladzijden eronder
	_strookjes(r, 0.0, 1.0, papier(Stijl.PAPIER))
	_lint(r, t)

## Het leeslint: het steekt rechts onder tussen de bladzijden uit, over de kaft heen, en ligt met zijn punt op tafel. Alleen als er tafel is.
func _lint(r: Rect2, t: Color) -> void:
	if size.x - r.end.x < 40.0: return
	var kleur: Color = LINT.get(Platen.jaar, LINT[""]) * t
	var o := Vector2(roundf((r.end.x + PX) / PX), roundf((r.size.y - 150.0) / PX))
	for i in 24:                                                # 9 hoog, met een golfje en een zwaluwstaart
		var y: float = o.y + [0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0][i]
		for d in 9:
			if i > 19 and absi(d - 4) < i - 19: continue
			var rand_: bool = d in [0, 8] or i > 18 and absi(d - 4) < i - 17 or i == 23
			draw_rect(Rect2((Vector2(o.x + i, y + d)) * PX, Vector2(PX, PX)), Stijl.RAND if rand_ else kleur.darkened(0.22) if i < 3 else kleur.lightened(0.3) if d == 1 else kleur)
		if i < 20: draw_rect(Rect2(Vector2(o.x + i, y + 9) * PX, Vector2(1, 2) * PX), Color(Stijl.RAND, 0.18))

func _teken_los(r: Rect2) -> void:
	_schaduw(r, 3.0)
	_strookjes(r, 1.0, 3.0, Stijl.RAND)
	_strookjes(r, 0.0, 1.0, papier(Stijl.PAPIER))
	draw_rect(r, papier())

## Een lege bladzij, met de vouw aan haar linkerkant (de linkerbladzij: rechts).
static func teken_bladzij(doek: CanvasItem, r: Rect2, linker := false) -> void:
	doek.draw_rect(r, papier())
	var klaver := papier(KLAVER)
	for rij in int(r.size.y / 44.0) + 1:                        # hier en daar een heel licht klavertje, net als op het vel van een gesprek
		for i in int(r.size.x / 64.0) + 1:
			var m := (Vector2(40 + i * 64 + (32 if rij % 2 == 1 else 0), 26 + rij * 44) / PX).round() * PX + r.position
			if m.x > r.end.x - 12.0: continue
			for b: Vector2 in [Vector2(-3, -3), Vector2(1, -3), Vector2(-3, 1), Vector2(1, 1)]: doek.draw_rect(Rect2(m + b * PX, Vector2(3, 3) * PX), klaver)
			doek.draw_rect(Rect2(m + Vector2(0, 4) * PX, Vector2(1, 3) * PX), klaver)
	if not linker: vouw(doek, r)
	else: _vouw_links(doek, r, 0.13)

## Aan de andere kant van de vouw.
static func _vouw_links(doek_: CanvasItem, r: Rect2, sterk: float) -> void:
	for i in VOUW: doek_.draw_rect(Rect2(r.end.x - (1 + i) * PX, r.position.y, PX, r.size.y), Color(Stijl.RAND, sterk * pow(1.0 - i / float(VOUW), 1.6)))

## Een plaat ligt ook in dit boek: ze loopt net zo de vouw in. Hangt boven alles, en vangt niets.
class Vouw extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		hide()
	func zet(ja: bool) -> void:
		visible = ja
		queue_redraw()
	func _draw() -> void: if Hoofd.boek: Boek._vouw_links(self, Hoofd.links, 0.30)

static func vouw(doek: CanvasItem, r: Rect2) -> void:
	doek.draw_rect(Rect2(r.position, Vector2(2.0 * PX, r.size.y)), Stijl.RAND)
	for i in VOUW: doek.draw_rect(Rect2(r.position.x + (2 + i) * PX, r.position.y, PX, r.size.y), Color(Stijl.RAND, 0.20 * pow(1.0 - i / float(VOUW), 1.6)))

# ------------------------------------------------------------------ voor een blad op de rechterbladzij

## Ligt dit blad op de rechterbladzij van het boek? Dan is er al papier, en geen wereld eronder die donkerder moet.
static func op_papier(s: Scherm) -> bool: return Hoofd.boek and Hoofd.nu.waar(s) == "rechts"

static func fond(s: Scherm, eigen: CanvasItem) -> void:
	var zet_ := func() -> void: eigen.self_modulate.a = 0.0 if op_papier(s) else 1.0      # wat eronder ligt vangt wel zijn vinger
	zet_.call()
	var h := Hoofd.nu
	h.gedraaid.connect(zet_)
	eigen.tree_exiting.connect(func() -> void: if h.gedraaid.is_connected(zet_): h.gedraaid.disconnect(zet_))

## `wat` is altijd zo breed als Boek.breed zegt, ook na draaien.
static func houd_breed(s: Scherm, wat: Control, smal: float) -> void:
	var zet_ := func() -> void:
		wat.custom_minimum_size.x = breed(s, smal)
		wat.reset_size()
	zet_.call()
	var h := Hoofd.nu
	h.gedraaid.connect(zet_)
	wat.tree_exiting.connect(func() -> void: if h.gedraaid.is_connected(zet_): h.gedraaid.disconnect(zet_))

static func breed(s: Scherm, smal := Scherm.SMAL) -> float:
	return s.vel(smal) if not op_papier(s) else floorf(minf(s.size.x - 36.0, 420.0) * minf(1.0, smal / 324.0))

const ORNAMENT := {
	"": [".....g.....", ".g...g...g.", "..g.....g..", "....ggg....", "...ggggg...", "gg.ggggg.gg", "...ggggg...", "....ggg....", "..g.....g..", ".g...g...g.", ".....g....."],
	"herfst": ["........dd.", "...ggg.dd..", "..ggggdd...", ".ggggdgg...", ".gggdggg...", "gggdggggg..", "ggdgggggg..", ".dggggggg..", "ddgggggg...", "...ggg.....", "..........."],
	"winter": [".....g.....", "...g.g.g...", ".g..ggg..g.", "..g..g..g..", ".g.g.g.g.g.", "ggggg.ggggg", ".g.g.g.g.g.", "..g..g..g..", ".g..ggg..g.", "...g.g.g...", ".....g....."],
	"lente": ["...gg.gg...", "..ggggggg..", "..ggggggg..", ".gggg.gggg.", "gggg.d.gggg", "ggg.ddd.ggg", ".gggg.gggg.", "..ggg.ggg..", ".gggg.gggg.", ".ggg...ggg.", "..........."]}
const TINT := {"": Color("eeb75a"), "herfst": Color("d98a53"), "winter": Color("86a3d6"), "lente": Color("eb9db4")}

## Een klein plaatje van het jaargetijde tussen twee streepjes die uitlopen in een stip.
static func ornament(doek: CanvasItem, midden: Vector2, lang := 26) -> void:
	var o := (midden / PX).round()
	var kleur := papier(TINT.get(Platen.jaar, TINT[""]))
	var vorm: Array = ORNAMENT.get(Platen.jaar, ORNAMENT[""])
	for y in 11: for x in 11:
		var c: String = vorm[y][x]
		if c != ".": doek.draw_rect(Rect2((o + Vector2(x - 5, y - 5)) * PX, Vector2(PX, PX)), kleur if c == "g" else kleur.darkened(0.25))
	var streep := papier().lerp(Stijl.RAND, 0.45)
	for kant: int in [-1, 1]:
		doek.draw_rect(Rect2((o + Vector2(10 if kant > 0 else -9 - lang, 0)) * PX, Vector2(lang, 1) * PX), streep)
		doek.draw_rect(Rect2((o + Vector2(12 + lang if kant > 0 else -13 - lang, -1)) * PX, Vector2(3, 3) * PX), streep)
