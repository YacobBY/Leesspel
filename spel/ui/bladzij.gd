# SPDX-License-Identifier: GPL-3.0-or-later
class_name Bladzij
extends Control
## Een bladzij van het plakboek: een foto die Komma van het toneel maakte, met drie zinnen eronder. Voor het slot van een aflevering (schermen/uit),
## het plakboek (tabje `jaar` in het boekje) en "vorige keer in Klaverdal" (schermen/vorige). MOTOR.md hoofdstuk 13.
##   var b := Bladzij.maak("aflevering2", 312.0)     b.toon(1): alleen de eerste zin; -1 = alle      Bladzij.hoogte("aflevering2", 312.0)
## De zinnen staan in dal.json ("bladen"), met wat het kind koos erin. De foto komt van ["foto", 1] in het verhaal; is die er niet (overgeslagen, of het
## toestel was vol), dan staat er een stukje van een plek uit die aflevering.

const PX := PixelVak.PX
const FOTO := Vector2i(200, 150)          ## kunstpixels
const SNIJ := {"aflevering5": 1.0}        ## op een telefoon gaat er opzij iets van de foto af: links en rechts evenveel (0,5), of alles links (1): het koor zit hier tegen de rechterrand van het dal
const MASKER := 1 << 19                   ## een laag die de camera van Komma niet ziet: panelen, naamkaartjes, pijlen
const MAAT := 20
const KIER := 3.0                         ## zoveel kunstpixels mogen er boven van een brede foto af: daar hangt een sterrenbeeld of een hoed
## Zonder foto, en zonder getekende plaat in beeld/plakboek_platen: [plek, plaat, x, y]. Alleen plekken die er altijd zijn; wat hier niet staat krijgt de markt.
const VAST := {"aflevering1": ["strand", "avond", 180, 90], "aflevering4": ["vuurtoren", "avond", 35, 150], "aflevering5": ["vijver", "achter", 35, 120], "aflevering6": ["markt", "avond", 35, 150]}

var afl := ""
var zinnen: Array[Dictionary] = []
var echt := false                         ## is het een eigen foto?
var _foto: Texture2D
var _pixel := PX
var _zien := float(FOTO.x)                ## zoveel van de breedte van de foto is te zien
var _kaal := false                        ## alleen_foto()
var _toon := -1
var _hoogte := 0.0                        ## > 0: schermbreed, en zoveel kunstpixels hoog (van boven gaat er hoogstens KIER af)
var los := false                          ## schermbreed, maar de foto past er niet heel in: dan een slag kleiner, met een wit randje, in het midden
var _kop := 0.0
var _vlok := ""                           ## de vlok die het kind in de hut van Dot maakte (dal.vlok): hij zit als zegel op de foto van aflevering 3

## `groot`: de foto een slag groter, en links en rechts gaat er een randje af (vorige keer in Klaverdal).
static func maak(afl_: String, breed: float, klad := false, groot := false) -> Bladzij:
	var b := Bladzij.new()
	b.afl = afl_
	b.zinnen = Dal.bladzij(afl_)
	if afl_ == "aflevering3" and Dal.gekozen("vlok"): b._vlok = "jouwvlok_" + Dal.waarde("vlok")
	b._foto = foto(afl_, 1, klad)
	b.echt = b._foto != null
	if not b.echt: b._foto = vaste_plaat(afl_)
	b._pixel = _maat(breed)
	if groot: b._pixel = _slag_groter(b._pixel)
	b._zien = minf(FOTO.x, floorf((breed - 28.0) / b._pixel))
	b.size = Vector2(breed, hoogte(afl_, breed, groot))
	b.custom_minimum_size = b.size
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return b

## Voor het slot (schermen/uit): de foto over de hele breedte, zonder randje, en de zinnen eronder. `hoog`: zoveel hoogte is er voor alles samen, `kop`: ruimte
## tussen de foto en de zinnen, voor wat het scherm daar zelf schrijft.
static func schermbreed(afl_: String, breed: float, hoog: float, kop: float) -> Bladzij:
	var b := maak(afl_, breed)
	var tekst := 8.0
	for z in b.zinnen: tekst += _hoog(z["tekst"], breed) + 6.0
	var s := maxf(1.0, Hoofd.nu.get_viewport().get_final_transform().get_scale().x) if Hoofd.nu != null else 3.0
	var n := ceilf(breed * s / FOTO.x)                       # zo groot dat de foto de breedte vult; is er hoogte over, dan groter, en gaat er links en rechts iets af
	while FOTO.y * (n + 1.0) / s + kop + tekst <= hoog and breed * s / (n + 1.0) >= 150.0: n += 1.0
	b._pixel = n / s
	b._zien = minf(FOTO.x, ceilf(breed / b._pixel))
	b._hoogte = clampf(floorf((hoog - kop - tekst) / b._pixel), 90.0, FOTO.y)
	if b._hoogte < FOTO.y - KIER:
		var klein := floorf((hoog - kop - tekst - b._boven() - 9.0) * s / FOTO.y)
		if klein >= 1.0 and klein * FOTO.x / s >= breed * 0.5:
			b.los = true
			b._pixel = klein / s
			b._zien = minf(FOTO.x, floorf((breed - 18.0) / b._pixel))
			b._hoogte = FOTO.y
	b._kop = kop
	b.size = Vector2(breed, b.onder_foto() + kop + tekst)
	b.custom_minimum_size = b.size
	return b

## Alleen de foto, met plakband en zonder de zinnen, zo groot als hij past: links in het boek (schermen/vorige).
static func alleen_foto(afl_: String, breed: float) -> Bladzij:
	var b := maak(afl_, breed)
	var s := maxf(1.0, Hoofd.nu.get_viewport().get_final_transform().get_scale().x) if Hoofd.nu != null else 3.0
	b._kaal = true
	b._zien = FOTO.x
	b._pixel = maxf(1.0, floorf((breed - 28.0) / FOTO.x * s + 0.01)) / s
	b.size = Vector2(breed, FOTO.y * b._pixel + 34.0)
	b.custom_minimum_size = b.size
	return b

func onder_foto() -> float: return _hoogte * _pixel + (_boven() + 9.0 if los else 0.0)

## Zoveel ruimte boven een losse foto: onder de klok van de telefoon.
func _boven() -> float: return (Hoofd.randen[1] if Hoofd.nu != null else 0.0) + 12.0

## Zoveel eenheden per kunstpixel van de foto: een heel aantal schermpixels. Op een tablet is de bladzij breder, en de foto groter.
static func _maat(breed: float) -> float:
	var s := maxf(1.0, Hoofd.nu.get_viewport().get_final_transform().get_scale().x) if Hoofd.nu != null else 3.0
	return maxf(1.0, floorf(minf(PX * maxf(1.0, breed / 380.0), (breed - 28.0) / FOTO.x) * s + 0.01)) / s

## Het volgende hele aantal schermpixels per kunstpixel.
static func _slag_groter(maat_: float) -> float:
	var s := maxf(1.0, Hoofd.nu.get_viewport().get_final_transform().get_scale().x) if Hoofd.nu != null else 3.0
	return roundf(maat_ * s + 1.0) / s

static func _letter(breed: float) -> int:
	return MAAT if breed > 220.0 else 16

static func hoogte(afl_: String, breed: float, groot := false) -> float:
	var h := FOTO.y * (_slag_groter(_maat(breed)) if groot else _maat(breed)) + 34.0
	for z in Dal.bladzij(afl_): h += _hoog(z["tekst"], breed) + 6.0
	return h + 10.0

static func _hoog(tekst: String, breed: float) -> float:
	return ceilf(Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, breed - 32.0, _letter(breed)).y)

func toon(n: int) -> void:
	_toon = n
	queue_redraw()

func _draw() -> void:
	if _hoogte > 0.0:
		var breed := Rect2(0.0, 0.0, _zien * _pixel, _hoogte * _pixel)
		if los:
			breed.position = Vector2(roundf((size.x - breed.size.x) * 0.5), _boven())
			PixelVak._vorm(get_canvas_item(), breed.grow(5.0), Stijl.RAND, 0)
			draw_rect(breed.grow(5.0 - PX), Color.WHITE)
		_teken_foto(breed)
		_teken_zinnen(onder_foto() + _kop)
		return
	var ci := get_canvas_item()
	var m := Vector2(_zien, FOTO.y) * _pixel
	var f := Rect2(Vector2(roundf((size.x - m.x) * 0.5), 16.0), m)
	if _kaal: PixelVak._vorm(ci, Rect2(f.position - Vector2(2, 0), f.size + Vector2(12, 12)), Color(Stijl.RAND, 0.2), 1)
	else:
		PixelVak._vorm(ci, Rect2(3, 5, size.x - 2.0, size.y - 4.0), Color(Stijl.RAND, 0.2), 1)
		PixelVak._vorm(ci, Rect2(0, 0, size.x - 2.0, size.y - 3.0), Stijl.RAND, 1)
		PixelVak._vorm(ci, Rect2(PX, PX, size.x - 2.0 - 2.0 * PX, size.y - 3.0 - 2.0 * PX), Color("fff8e8"), 0)
	PixelVak._vorm(ci, f.grow(5.0), Stijl.RAND, 0)
	draw_rect(f.grow(5.0 - PX), Color.WHITE)
	_teken_foto(f)
	for x: float in [f.position.x - 10.0, f.end.x - 28.0]:             # twee stukjes plakband
		draw_rect(Rect2(x, 4.0, 38.0, 13.0), Color(Stijl.GEEL, 0.9))
		draw_rect(Rect2(x, 4.0, 38.0, PX), Color(1, 1, 1, 0.7))
	if not _kaal: _teken_zinnen(f.end.y + 14.0)

func _teken_foto(f: Rect2) -> void:
	var weg := Vector2(floorf((FOTO.x - _zien) * (SNIJ.get(afl, 0.5) if echt else 0.5)), FOTO.y - _hoogte if _hoogte > 0.0 else 0.0)
	if _foto != null: draw_texture_rect_region(_foto, f, Rect2(weg, Vector2(_zien, FOTO.y - weg.y)))
	else: draw_rect(f, Stijl.LUCHT)
	if not echt:                                                        # jullie staan er wel op
		var held := str(Staat.boek.get("speler", ""))
		var feest := afl == "aflevering6"                                # de laatste: jullie drieen, met de vlieger. Stoer houdt de lijn vast
		if feest: _stoer(f)
		for d: Array in [["speler", held, 132.0 if feest else 78.0], ["komma", "muis", 166.0 if feest else 112.0]]:
			if d[1] == "": continue
			var p: Platen.Plaat = Kleren.plaat(d[0], d[1], "rust", 0)
			if p == null: p = Platen.dier(d[1], "rust", 0, d[0])          # zijn andere kleren zijn er nog niet
			draw_texture_rect(p.tex, Rect2(f.position + (Vector2(d[2], 138.0) - weg + p.schuif) * _pixel, p.maat() * _pixel), false)
	if _vlok != "" and Platen.heeft("dal3", _vlok):
		var q := Platen.plaat("dal3", _vlok)
		var z := Rect2(f.position + Vector2(f.size.x - 33.0 * _pixel, 3.0 * _pixel), Vector2(30, 30) * _pixel)      # rechtsboven: links onderin staan Komma en jij, rechts onderin het dier van sneeuw
		draw_rect(z.grow_individual(0, -_pixel * 2.0, 0, -_pixel * 2.0), Color.WHITE)
		draw_rect(z.grow_individual(-_pixel * 2.0, 0, -_pixel * 2.0, 0), Color.WHITE)
		draw_rect(z.grow(-_pixel * 2.0), Color("6f93c9"))
		draw_texture_rect(q.tex, Rect2(z.position + Vector2(3, 3) * _pixel, q.maat() * _pixel), false)

func _teken_zinnen(y: float) -> void:
	var l := _letter(size.x)
	for i in zinnen.size():
		if _toon >= 0 and i >= _toon: break
		draw_multiline_string(Stijl.LEES, Vector2(16.0, y + Stijl.LEES.get_ascent(l)), zinnen[i]["tekst"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 32.0, l, -1, Stijl.INKT)
		y += _hoog(zinnen[i]["tekst"], size.x) + 6.0

## Op de vaste foto van aflevering 6 hoort Stoer, met de hoed die jullie delen en zijn poot aan de lijn.
func _stoer(f: Rect2) -> void:
	if not Platen.heeft("dieren", "mol/houdtA/0"): return               # die aflevering is nog niet opgehaald
	var p := Platen.dier("mol", "houdtA", 0)
	var voet := Vector2(101.0, 143.0)
	draw_texture_rect(p.tex, Rect2(f.position + (voet + p.schuif) * _pixel, p.maat() * _pixel), false)
	var stuk: String = {"punt": "hoed_punt", "oren": "oren_mol", "hoog": "hoed_hoog", "kijker": "hoed_kijker", "imker": "hoed_imker"}.get(Dal.waarde("hoed"), "")
	if not Platen.heeft("gemeen", "dracht/" + stuk): return
	var h := Platen.plaat("gemeen", "dracht/" + stuk)                 # -2, -28: waar zijn kop zit als hij iets vasthoudt (kop in beeld/dal_dracht.json)
	draw_texture_rect(h.tex, Rect2(f.position + (voet + Vector2(-2.0, -28.0) + h.schuif) * _pixel, h.maat() * _pixel), false)

func stand() -> Dictionary:
	return {"afl": afl, "zinnen": zinnen.map(func(z: Dictionary) -> String: return z["tekst"]), "foto": echt}

static func vaste_plaat(afl_: String) -> Texture2D:
	if Platen.heeft("plakboek_platen", afl_): return Platen.plaat("plakboek_platen", afl_).tex
	var v: Array = VAST.get(afl_, ["markt", "achter", 35, 52])          # de gevels en de vlaggetjes, zonder de schaduw van de put die er niet op staat
	var t := Platen.beeld(v[0], v[1])
	if t == null: return null
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(Vector2(v[2], v[3]), FOTO)
	return a

# ------------------------------------------------------------------ foto's

static func map() -> String:
	return Staat.map() + "plak"

## `klad`: gemaakt terwijl het kind deze aflevering nog eens speelt; rond_af() beslist welke blijft.
static func pad(afl_: String, nr := 1, klad := false) -> String:
	return "%s/%s_%d%s.png" % [map(), afl_, nr, "_klad" if klad else ""]

## Een foto van het toneel zoals het er nu staat, zonder knoppen en bladen, of null als dit toestel het niet kan. Een tweede, kleine camera kijkt
## naar dezelfde wereld: op het scherm is er niets van te zien.
## `wat` = "samen": jij en het maatje samen in het midden. `wat` = plek/ding: dat staat er helemaal op, ook als het hoog is. `wat` = "lucht": Komma kijkt omhoog. Het sterrenbeeld staat erop, en wat er aan de lucht hangt; jullie staan er onderin voor.
static func neem(wereld: Scherm, wat := "") -> Image:
	if wereld == null: return null
	var lucht := wat == "lucht"
	var held: Node2D = wereld.call("dier", "speler")
	var midden: Vector2 = held.position if held != null else Vector2(float(wereld.get("_cam")) + 135.0, 260.0)
	var terug := {}
	var voor := []                                       # wie een beeld lang vooraan staat, en waar; de flits ligt er dan overheen
	if lucht and held != null:
		var beeld: Array = Sterrenbeeld.WAAR.get(str(wereld.get("plek")["id"]), [100, 0])
		var links := clampf(beeld[0] + Sterrenbeeld.MAAT.x * 0.5 - FOTO.x * 0.62, 0.0, maxf(0.0, wereld.get("plek")["maat"][0] - FOTO.x))
		midden = Vector2(links + FOTO.x * 0.5, 0.0)
		voor = [["speler", Vector2(links + 46.0, FOTO.y - 7.0), 1], ["maatje", Vector2(links + 104.0, FOTO.y - 9.0), 1]]      # op hun rug gezien, met hun neus naar de sterren
	elif wat == "samen" and held != null:                 # jullie twee midden op de foto, met wie er tussen jullie in zit (het slotfeest): op een telefoon gaat er links en rechts een reep af
		var maat2: Node2D = wereld.call("dier", "maatje")
		if maat2 != null: voor = [["maatje", maat2.position, -1, maat2.z_index]]      # hij blijft waar hij is, maar kijkt je aan
		if maat2 != null: midden = Vector2((held.position.x + maat2.position.x) * 0.5, maxf(held.position.y, maat2.position.y) - 21.0)      # iets hoger dan je voeten: anders vallen de hoeden van wie achter jullie staat eraf
	elif wat != "" and held != null:
		var ids := wat.get_slice("/", 1).split("+")        # "moeras/boem+piep_zit": alles daartussen moet erop, met wat erboven staat
		var r: Rect2 = wereld.call("_vlak_ding", ids[0])
		for id in ids.slice(1):
			var q: Rect2 = wereld.call("_vlak_ding", id)
			if q.has_area(): r = r.merge(q) if r.has_area() else q
		var gast := []
		if r.has_area():                                  # jullie ernaast, met je voeten nog net op de foto
			var links := clampf(r.get_center().x - FOTO.x * 0.70, 0.0, maxf(0.0, wereld.get("plek")["maat"][0] - FOTO.x))
			var top := maxf(0.0, r.position.y - 8.0) if ids.size() < 2 else clampf(r.end.y + 6.0 - FOTO.y, 0.0, wereld.get("plek")["maat"][1] - FOTO.y)
			midden = Vector2(links + FOTO.x * 0.5, top + FOTO.y * 0.72)
			var jij := Rect2(links + 66.0, top + FOTO.y - 55.0, 52.0, 48.0)
			var vol: bool = wereld.call("dieren").keys().any(func(k: String) -> bool: return not k in ["speler", "maatje"] and wereld.call("dier", k).vlak().grow(-6.0).intersects(jij))
			var x := [92.0, 52.0, 7.0]
			# Staat daar al een ander, dan sta jij links van hem en het maatje vooraan tussen jullie in: op een telefoon gaat er links en rechts een reep van de foto af.
			if vol: x = [68.0, 104.0, 5.0] if ids.size() > 1 else [49.0, 20.0, 7.0]
			if vol and ids.size() > 1:                     # het hele koor moet erop, en dat zit rechts: de gast staat dan achter jullie, op de steiger
				for k: String in wereld.call("dieren").keys(): if not k in ["speler", "maatje"]: gast = [k, Vector2(links + 90.0, top + FOTO.y - 47.0), -1, 3990]
			voor = ([gast] if not gast.is_empty() else []) + [["speler", Vector2(links + x[0], top + FOTO.y - 9.0)], ["maatje", Vector2(links + x[1], top + FOTO.y - x[2])]]
	for wie: Array in voor:
		var n: Node2D = wereld.call("dier", wie[0])
		if n == null: continue
		terug[n] = [n.position, n.z_index, n.process_mode, n.get("kijkt")]
		if wie.size() > 2 and wie[2] >= 0: n.call("draai", wie[2])
		elif int(n.get("kijkt")) in [1, 2]: n.call("draai", 0)       # niemand staat met zijn rug op de foto
		n.process_mode = Node.PROCESS_MODE_DISABLED
		n.position = wie[1]
		n.z_index = 4000 if wie.size() < 4 else wie[3]
	var sterren: Node = (wereld.get("_toneel") as Node).get_node_or_null("sterren") if lucht else null
	if sterren != null and sterren.has_method("helder"): sterren.call("helder", true)
	var niet := []                                       # wie er verder staat, ligt of droomt hoort niet op een foto van de lucht
	if lucht:
		for n: Node2D in (wereld.get("_dieren") as Dictionary).values(): if not terug.has(n): niet.append_array([n] + n.get_meta("slaapspul", []))
		niet.append((wereld.call("ding", "gloed") as Dictionary).get("s"))      # de warme streep van de ochtend: op de foto is het nacht
	else:                                                # een dwaallichtje vlak achter iemand is op de foto een staart in brand: dat zweeft dan even ergens anders
		for id: String in (wereld.get("_dingen") as Dictionary if wereld.get("_dingen") is Dictionary else {}).keys():
			if id.begins_with("licht") and terug.keys().any(func(n: Node2D) -> bool: return (n.call("vlak") as Rect2).grow(6.0).intersects(wereld.call("_vlak_ding", id))): niet.append((wereld.call("ding", id) as Dictionary).get("s"))
	if wereld.has_method("_zet_lampjes"): wereld.call("_zet_lampjes")      # hun lampjes staan waar zij nu staan
	var img := await _neem_wereld(wereld, midden, niet)
	if sterren != null and is_instance_valid(sterren) and sterren.has_method("helder"): sterren.call("helder", false)
	for n: Node2D in terug: if is_instance_valid(n):
		n.position = terug[n][0]
		n.z_index = terug[n][1]
		n.process_mode = terug[n][2]
		n.call("draai", terug[n][3])
	return img

static func _neem_wereld(wereld: Scherm, midden: Vector2, ook_niet := []) -> Image:
	return await neem_van(wereld, wereld.get("_toneel"), midden, wereld.get("plek")["maat"], ook_niet + [wereld.get("_over"), wereld.get("_praatwolk")] + (wereld.get("_pijlen") as Dictionary).values()
		+ (wereld.get("_dieren") as Dictionary).values().map(func(n: Node2D) -> Variant: return n.get("_wolk")))

## `midden`: het voetpunt van wie erop moet, in kunstpixels van `toneel`. `niet`: wat de camera niet mag zien.
static func neem_van(wereld: Scherm, toneel: Node2D, midden: Vector2, maat_: Array, niet: Array) -> Image:
	if not wereld.is_inside_tree() or toneel == null or DisplayServer.get_name() == "headless": return null
	var hoek := Vector2(clampf(midden.x - FOTO.x * 0.5, 0.0, maxf(0.0, maat_[0] - FOTO.x)), clampf(midden.y - FOTO.y * 0.72, 0.0, maat_[1] - FOTO.y)).round()
	var v := SubViewport.new()
	v.size = FOTO
	v.world_2d = wereld.get_viewport().world_2d
	v.canvas_cull_mask = 0xFFFFFFFF & ~MASKER
	niet = niet.filter(func(n: Variant) -> bool: return n != null and is_instance_valid(n))
	for n: CanvasItem in niet: n.visibility_layer = MASKER
	wereld.add_child(v)
	var kader: Variant = wereld.get("_kader")              # in het boek knipt dat van dichtbij de plaat af op de bladzij; de foto wil alles
	if kader is Control: kader.clip_contents = false
	var richt := func() -> void: if is_instance_valid(v) and is_instance_valid(toneel): v.canvas_transform = (toneel.get_global_transform() * Transform2D(0.0, hoek)).affine_inverse()
	richt.call()                                         # pas als hij in de boom hangt
	RenderingServer.frame_pre_draw.connect(richt, CONNECT_ONE_SHOT)      # en vlak voor het tekenen nog eens: op een lage tablet zakt de wereld net terug als het gesprek dichtgaat
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image() if is_instance_valid(v) else null
	for n in niet: if is_instance_valid(n): n.visibility_layer = 1
	if is_instance_valid(v): v.queue_free()
	if kader is Control and is_instance_valid(kader): kader.clip_contents = Hoofd.boek
	if img == null or img.is_empty(): return null
	img.convert(Image.FORMAT_RGB8)
	return img

## Maakt de foto en bewaart hem. Lukt het niet (de opslag is vol), dan is er geen foto; nooit een fout.
static func maak_foto(wereld: Scherm, afl_: String, nr := 1, klad := false, wat := "") -> bool:
	return bewaar(await neem(wereld, wat), afl_, nr, klad)

static func bewaar(img: Image, afl_: String, nr := 1, klad := false) -> bool:
	if img == null: return false
	DirAccess.make_dir_recursive_absolute(map())
	var p := pad(afl_, nr, klad)
	if img.save_png(p + ".nieuw") != OK: return false
	return DirAccess.rename_absolute(p + ".nieuw", p) == OK

static func foto(afl_: String, nr := 1, klad := false) -> Texture2D:
	var p := pad(afl_, nr, klad)
	if not FileAccess.file_exists(p): return foto(afl_, nr) if klad else null
	var img := Image.new()
	return ImageTexture.create_from_image(img) if img.load_png_from_buffer(FileAccess.get_file_as_bytes(p)) == OK else null

## Het verhaal is uit. "nieuw": de foto's van deze keer komen in het boek; "oud": die van eerst blijven.
static func rond_af(afl_: String, blijft: String) -> void:
	for nr in range(1, 10):
		var p := pad(afl_, nr, true)
		if not FileAccess.file_exists(p): continue
		if blijft == "nieuw": DirAccess.rename_absolute(p, pad(afl_, nr))
		else: DirAccess.remove_absolute(p)
