# SPDX-License-Identifier: GPL-3.0-or-later
class_name Platen
extends RefCounted
## Laadt het gebakken beeld op naam: plekken (res://plekken/<id>/) en gedeelde atlassen (res://beeld/<naam>.png + .json).
## Alles staat op 1 kunstpixel; vergroot met een hele factor en TEXTURE_FILTER_NEAREST. Hangt nergens van af.
##
##   var p := Platen.plek("vijver")                       # plek.json als Dictionary, {} als hij er niet is
##   achter.texture = Platen.beeld("vijver", "achter")    # ook "voor" en "avond"; null als het er niet is
##   var q := Platen.ding("vijver", "eend#0")             # Plaat: .tex (AtlasTexture) en .schuif (Vector2)
##   sprite.texture = q.tex; sprite.centered = false; sprite.offset = q.schuif
##   sprite.position = Platen.op_plek(p, x, z, y)         # het voetpunt, in kunstpixels van het plekbeeld
##   var d := Platen.dier("vos", "loopA", 3, "schipper")    # uit beeld/dieren/vos@schipper.png
## Elk dier in een pak heeft een eigen vel, in beeld/dieren en in beeld/portretten; de kleine beestjes staan samen in beeld/dieren.png. Een vel
## wordt pas geladen als het dier in beeld komt, en vergeet_dieren() ruimt op wie weg is. (Alles op een vel kostte steeds 58 MB.)
## Diepte: teken op volgorde van `diepte(x, z, d)`; "ver" komt eerst, direct na achter.png.
## Let op bij de export: .json gaat alleen mee als include_filter "*.json" heeft.

## Een voxel is 2 px opzij, 1 px omlaag en 2 px hoog.
const VOXEL := 2.0

class Plaat extends RefCounted:
	var tex: AtlasTexture
	var schuif := Vector2.ZERO      ## linkerbovenhoek ten opzichte van het voetpunt
	func maat() -> Vector2: return tex.region.size
	## Het tikvlak als het voetpunt op `voet` staat; `ruim` maakt het groter.
	func vlak(voet: Vector2, ruim := 0.0) -> Rect2: return Rect2(voet + schuif, maat()).grow(ruim)

static var _plekken := {}
static var _atlassen := {}
static var _texturen := {}

# ------------------------------------------------------------------ rekenen

## Voxel -> kunstpixels ten opzichte van voxel (0, 0, 0), op hele pixels.
static func naar_pixel(x: float, z: float, y := 0.0) -> Vector2:
	return Vector2(roundf((x - z) * VOXEL), roundf(x + z - y * VOXEL))

## Kunstpixel op de vloer (hoogte 0) -> voxel (x, z), ten opzichte van voxel (0, 0, 0).
static func naar_voxel(px: Vector2) -> Vector2:
	return Vector2(px.y + px.x / VOXEL, px.y - px.x / VOXEL) / 2.0

## Hetzelfde, in de pixels van het beeld van een plek (`p` = plek.json).
static func op_plek(p: Dictionary, x: float, z: float, y := 0.0) -> Vector2:
	return naar_pixel(x, z, y) + _oorsprong(p)

static func van_plek(p: Dictionary, px: Vector2) -> Vector2:
	return naar_voxel(px - _oorsprong(p))

static func _oorsprong(p: Dictionary) -> Vector2:
	var o: Array = p.get("oorsprong", [0, 0])
	return Vector2(o[0], o[1])

## Hoe groter, hoe verder vooraan.
static func diepte(x: float, z: float, d := 0.0) -> float:
	return x + z + d

## Kijkrichting (0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder) bij een stap in voxels.
static func richting(dx: float, dz: float) -> int:
	if absf(dx) >= absf(dz): return 0 if dx >= 0.0 else 2
	return 3 if dz > 0.0 else 1

# ------------------------------------------------------------------ plekken

static func plek(id: String) -> Dictionary:
	if not _plekken.has(id): _plekken[id] = _json("res://plekken/%s/plek.json" % id)
	return _plekken[id]

## Alle plekken: {id: {naam, gebied, binnen, maat, uitgangen, avond, voor, dingen}}.
static func plekken() -> Dictionary:
	return _json("res://plekken/index.json").get("plekken", {})

## "achter", "voor" of "avond"; null als de plek dat niet heeft.
static func beeld(id: String, soort := "achter") -> Texture2D:
	return _textuur("res://plekken/%s/%s.png" % [id, soort])

## Een plaat uit dingen.png van een plek.
static func ding(id: String, naam: String) -> Plaat:
	return _plaat("res://plekken/%s/dingen" % id, naam)

# ------------------------------------------------------------------ gedeelde atlassen

## Een plaat uit res://beeld/<atlas>.png, bijvoorbeeld plaat("gemeen", "tas/sleutel"). null als hij er niet is.
static func plaat(atlas: String, naam: String) -> Plaat:
	return _plaat(_vel(atlas, naam), naam)

static func heeft(atlas: String, naam: String) -> bool:
	return _atlas(_vel(atlas, naam)).has(naam)

## In welk vel een naam staat: dat van het dier in dit pak, dat van het dier zelf, of het gewone (de beestjes).
static func _vel(atlas: String, naam: String) -> String:
	var pad := "res://beeld/" + atlas
	if not atlas in ["dieren", "portretten"]: return pad
	var wie := naam.get_slice("/", 0)
	for eigen: String in [pad + "/" + wie, pad + "/" + wie.get_slice("@", 0)]: if _atlas(eigen).has(naam): return eigen
	return pad

## Tempo van lopen van een dier: [voxels per tik, stap, wip]; `anders` als het geen vel heeft.
static func loop(soort: String, anders: Array) -> Array:
	var sleutel := "loop/" + soort
	if not _atlassen.has(sleutel):
		_atlassen[sleutel] = _json("res://beeld/dieren/%s.json" % soort).get("rollen", {}).get(soort, {})
	return _atlassen[sleutel].get("loop", anders)

## Vergeet de vellen en portretten van wie niet in `houd` staat ("hond@speler"), bij het wisselen van plek. Wat nog in beeld is blijft gewoon staan.
static func vergeet_dieren(houd: Array = []) -> void:
	for d: Dictionary in [_atlassen, _texturen]:
		for k: String in d.keys():
			if (k.begins_with("res://beeld/dieren/") or k.begins_with("res://beeld/portretten/")) and not k.get_file().get_basename() in houd: d.erase(k)

static func namen(atlas: String) -> Array:
	return _atlas("res://beeld/" + atlas).keys()

## Een dier in een houding. Bestaat de houding of het pak niet, dan "rust", dan zonder pak.
static func dier(soort: String, houding := "rust", kijkt := 0, pak := "") -> Plaat:
	var wie := soort if pak == "" else "%s@%s" % [soort, pak]
	for n: String in ["%s/%s/%d" % [wie, houding, kijkt], "%s/rust/%d" % [wie, kijkt], "%s/%s/%d" % [soort, houding, kijkt], "%s/rust/%d" % [soort, kijkt]]:
		if heeft("dieren", n): return plaat("dieren", n)
	return null

## Een portret; `mond` is 0, 1, 2 of "dicht" (ogen dicht).
static func portret(soort: String, gevoel := "neutraal", mond = 0, pak := "") -> Plaat:
	var wie := soort if pak == "" else "%s@%s" % [soort, pak]
	for n: String in ["%s/%s/%s" % [wie, gevoel, mond], "%s/%s/%s" % [soort, gevoel, mond], "%s/neutraal/%s" % [soort, mond]]:
		if heeft("portretten", n): return plaat("portretten", n)
	return null

## Vergeet een plek (geheugen vrij), of alles zonder `id`.
static func vergeet(id := "") -> void:
	if id == "":
		_plekken.clear()
		_atlassen.clear()
		_texturen.clear()
		return
	_plekken.erase(id)
	var map := "res://plekken/%s/" % id
	for d: Dictionary in [_atlassen, _texturen]:
		for k: String in d.keys():
			if k.begins_with(map): d.erase(k)

# ------------------------------------------------------------------ laden

static func _plaat(pad: String, naam: String) -> Plaat:
	var a := _atlas(pad)
	if not a.has(naam):
		push_warning("Platen: '%s' staat niet in %s" % [naam, pad])
		return null
	var q = a[naam]
	if q is Plaat: return q
	var p := Plaat.new()
	p.tex = AtlasTexture.new()
	p.tex.atlas = _textuur(pad + ".png")
	p.tex.region = Rect2(q.x, q.y, q.b, q.h)
	p.tex.filter_clip = true
	p.schuif = Vector2(q.dx, q.dy)
	a[naam] = p
	return p

static func _atlas(pad: String) -> Dictionary:
	if not _atlassen.has(pad): _atlassen[pad] = _json(pad + ".json").get("platen", {})
	return _atlassen[pad]

static func _textuur(pad: String) -> Texture2D:
	if _texturen.has(pad): return _texturen[pad]
	var t: Texture2D = null
	if ResourceLoader.exists(pad): t = load(pad)
	elif FileAccess.file_exists(pad):          # nog niet ingelezen door de editor (proefdraaien)
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad)) == OK: t = ImageTexture.create_from_image(img)
	_texturen[pad] = t
	return t

static func _json(pad: String) -> Dictionary:
	if not FileAccess.file_exists(pad): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(pad))
	if d is Dictionary: return d
	push_error("Platen: %s is geen goede JSON" % pad)
	return {}
