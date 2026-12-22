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
const MASKER := 1 << 19                   ## een laag die de camera van Komma niet ziet: panelen, naamkaartjes, pijlen
const MAAT := 20
## Zonder foto, en zonder getekende plaat in beeld/plakboek_platen: [plek, plaat, x, y]. Alleen plekken die er altijd zijn; wat hier niet staat krijgt de markt.
const VAST := {"aflevering1": ["strand", "avond", 180, 90], "aflevering4": ["vuurtoren", "avond", 35, 150], "aflevering5": ["vijver", "achter", 35, 120], "aflevering6": ["markt", "avond", 35, 150]}

var afl := ""
var zinnen: Array[Dictionary] = []
var echt := false                         ## is het een eigen foto?
var _foto: Texture2D
var _pixel := PX
var _toon := -1

static func maak(afl_: String, breed: float, klad := false) -> Bladzij:
	var b := Bladzij.new()
	b.afl = afl_
	b.zinnen = Dal.bladzij(afl_)
	b._foto = foto(afl_, 1, klad)
	b.echt = b._foto != null
	if not b.echt: b._foto = vaste_plaat(afl_)
	b._pixel = _maat(breed)
	b.size = Vector2(breed, hoogte(afl_, breed))
	b.custom_minimum_size = b.size
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return b

## Zoveel eenheden per kunstpixel van de foto: een heel aantal schermpixels. Op een tablet is de bladzij breder, en de foto groter.
static func _maat(breed: float) -> float:
	var s := maxf(1.0, Hoofd.nu.get_viewport().get_final_transform().get_scale().x) if Hoofd.nu != null else 3.0
	return maxf(1.0, floorf(minf(PX * maxf(1.0, breed / 380.0), (breed - 28.0) / FOTO.x) * s + 0.01)) / s

static func _letter(breed: float) -> int:
	return MAAT if breed > 220.0 else 16

static func hoogte(afl_: String, breed: float) -> float:
	var h := FOTO.y * _maat(breed) + 34.0
	for z in Dal.bladzij(afl_): h += _hoog(z["tekst"], breed) + 6.0
	return h + 10.0

static func _hoog(tekst: String, breed: float) -> float:
	return ceilf(Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, breed - 32.0, _letter(breed)).y)

func toon(n: int) -> void:
	_toon = n
	queue_redraw()

func _draw() -> void:
	var ci := get_canvas_item()
	PixelVak._vorm(ci, Rect2(3, 5, size.x - 2.0, size.y - 4.0), Color(Stijl.RAND, 0.2), 1)
	PixelVak._vorm(ci, Rect2(0, 0, size.x - 2.0, size.y - 3.0), Stijl.RAND, 1)
	PixelVak._vorm(ci, Rect2(PX, PX, size.x - 2.0 - 2.0 * PX, size.y - 3.0 - 2.0 * PX), Color("fff8e8"), 0)
	var m := Vector2(FOTO) * _pixel
	var f := Rect2(Vector2(roundf((size.x - m.x) * 0.5), 16.0), m)
	PixelVak._vorm(ci, f.grow(5.0), Stijl.RAND, 0)
	draw_rect(f.grow(5.0 - PX), Color.WHITE)
	if _foto != null: draw_texture_rect(_foto, f, false)
	else: draw_rect(f, Stijl.LUCHT)
	if not echt:                                                        # jullie staan er wel op
		var held := str(Staat.boek.get("speler", ""))
		for d: Array in [["speler", held, 78.0], ["komma", "muis", 112.0]]:
			if d[1] == "": continue
			var p: Platen.Plaat = Kleren.plaat(d[0], d[1], "rust", 0)
			if p == null: p = Platen.dier(d[1], "rust", 0, d[0])          # zijn andere kleren zijn er nog niet
			draw_texture_rect(p.tex, Rect2(f.position + (Vector2(d[2], 138.0) + p.schuif) * _pixel, p.maat() * _pixel), false)
	for x: float in [f.position.x - 10.0, f.end.x - 28.0]:             # twee stukjes plakband
		draw_rect(Rect2(x, 4.0, 38.0, 13.0), Color(Stijl.GEEL, 0.9))
		draw_rect(Rect2(x, 4.0, 38.0, PX), Color(1, 1, 1, 0.7))
	var y := f.end.y + 14.0
	var l := _letter(size.x)
	for i in zinnen.size():
		if _toon >= 0 and i >= _toon: break
		draw_multiline_string(Stijl.LEES, Vector2(16.0, y + Stijl.LEES.get_ascent(l)), zinnen[i]["tekst"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 32.0, l, -1, Stijl.INKT)
		y += _hoog(zinnen[i]["tekst"], size.x) + 6.0

func stand() -> Dictionary:
	return {"afl": afl, "zinnen": zinnen.map(func(z: Dictionary) -> String: return z["tekst"]), "foto": echt}

static func vaste_plaat(afl_: String) -> Texture2D:
	if Platen.heeft("plakboek_platen", afl_): return Platen.plaat("plakboek_platen", afl_).tex
	var v: Array = VAST.get(afl_, ["markt", "achter", 35, 150])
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
## `lucht`: Komma kijkt omhoog. Het sterrenbeeld staat erop, en wat er aan de lucht hangt; jullie staan er onderin voor.
static func neem(wereld: Scherm, lucht := false) -> Image:
	if wereld == null: return null
	var held: Node2D = wereld.call("dier", "speler")
	var midden: Vector2 = held.position if held != null else Vector2(float(wereld.get("_cam")) + 135.0, 260.0)
	var terug := {}
	if lucht and held != null:
		var beeld: Array = Sterrenbeeld.WAAR.get(str(wereld.get("plek")["id"]), [100, 0])
		var links := clampf(beeld[0] + Sterrenbeeld.MAAT.x * 0.5 - FOTO.x * 0.62, 0.0, maxf(0.0, wereld.get("plek")["maat"][0] - FOTO.x))
		midden = Vector2(links + FOTO.x * 0.5, 0.0)
		for wie: Array in [["speler", 58.0], ["maatje", 96.0]]:          # een beeld lang staan ze vooraan; de flits ligt er dan overheen
			var n: Node2D = wereld.call("dier", wie[0])
			if n == null: continue
			terug[n] = [n.position, n.z_index, n.process_mode]
			n.process_mode = Node.PROCESS_MODE_DISABLED
			n.position = Vector2(links + wie[1], FOTO.y - 8.0)
			n.z_index = 4000
	var img := await _neem_wereld(wereld, midden)
	for n: Node2D in terug: if is_instance_valid(n):
		n.position = terug[n][0]
		n.z_index = terug[n][1]
		n.process_mode = terug[n][2]
	return img

static func _neem_wereld(wereld: Scherm, midden: Vector2) -> Image:
	return await neem_van(wereld, wereld.get("_toneel"), midden, wereld.get("plek")["maat"], [wereld.get("_over"), wereld.get("_praatwolk")] + (wereld.get("_pijlen") as Dictionary).values()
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
	v.canvas_transform = (toneel.get_global_transform() * Transform2D(0.0, hoek)).affine_inverse()      # pas als hij in de boom hangt
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image() if is_instance_valid(v) else null
	for n in niet: if is_instance_valid(n): n.visibility_layer = 1
	if is_instance_valid(v): v.queue_free()
	if img == null or img.is_empty(): return null
	img.convert(Image.FORMAT_RGB8)
	return img

## Maakt de foto en bewaart hem. Lukt het niet (de opslag is vol), dan is er geen foto; nooit een fout.
static func maak_foto(wereld: Scherm, afl_: String, nr := 1, klad := false, lucht := false) -> bool:
	return bewaar(await neem(wereld, lucht), afl_, nr, klad)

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
