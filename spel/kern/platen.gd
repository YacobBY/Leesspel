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

## "" = zomer, of "herfst" "winter" "lente" "binnensneeuw": dan komen de plaatjes uit res://jaargetijden/<jaar>/ als ze daar staan. De enige plek waar dit
## staat: de regie zet het met zet_jaar() voor er iets in beeld komt; al het andere vraagt jaargetijde().
static var jaar := ""

static func zet_jaar(j: String) -> void:
	if j == "zomer": j = ""
	if j == jaar: return
	jaar = j
	vergeet()

static func jaargetijde() -> String: return jaar if jaar != "" else "zomer"

## Het plaatje van dit jaargetijde, of het gewone als er geen ander is.
static func in_jaar(pad: String) -> String:
	if jaar == "" or not pad.ends_with(".png"): return pad
	var map := pad.get_base_dir()
	var hier := "titel" if map in ["res://schermen/titel/beeld", "res://schermen/intro/beeld"] else ("kaart" if pad == "res://beeld/kaart.png" else (map.get_file() if map.begins_with("res://plekken/") else ""))
	var nieuw := "res://jaargetijden/%s/%s" % ["titel/" + jaar if hier == "titel" else jaar + "/" + hier, pad.get_file()] if hier != "" else pad.trim_suffix(".png") + "_%s.png" % jaar      # beeld/dal_winter.png
	return nieuw if (hier != "" or map == "res://beeld") and (ResourceLoader.exists(nieuw) or FileAccess.file_exists(nieuw)) else pad

# ------------------------------------------------------------------ wat er in latere afleveringen bij staat

static var _erbij := {}          ## plek -> [stuk]

## Zet er op een plek iets bij (dal.json en `wereld.erbij`): dezelfde velden als plek.json, met "weg" = dingen en verstopplekken van de plek die er dan niet zijn, en bij
## een ding of grapje "atlas" = het vel in beeld/ waar zijn platen in staan. Zelfde id en geen `als`: het nieuwe komt ervoor in de plaats. Bij elke aflevering
## een keer, voor er iets in beeld komt; zonder plek is alles weer weg. Of iets met een `als` er NU is zegt de wereld.
## "alleen" = [{"id": "flapruit", "als": ...}]: een ding dat al in plek.json staat is er alleen als dat klopt;
## met "blok" in plaats van "id" hetzelfde voor een blok van de plek (waar je zolang niet kunt lopen).
static func leg_erbij(id := "", stuk := {}) -> void:
	if id == "":
		_erbij.clear()
		_mee.clear()
	else: _erbij.get_or_add(id, []).append(stuk)
	_plekken.clear()

static var _mee := {}            ## plekken waar een pijl heen mag wijzen; leeg = allemaal

## Welke plekken er in dit verhaal zijn (Aflevering.pijlen()): een uitgang naar een andere plek is er dan niet. Na leg_erbij().
static func zet_mee(plekken_: Array) -> void:
	_mee.clear()
	for p: String in plekken_: _mee[p] = true
	_plekken.clear()

static func heeft_erbij(id: String) -> bool: return _erbij.has(id)

static func _met_erbij(id: String, p: Dictionary) -> Dictionary:
	for s: Dictionary in _erbij[id]:
		var weg: Array = s.get("weg", [])
		p["dingen"] = p.get("dingen", []).filter(func(d: Dictionary) -> bool: return not d["id"] in weg)
		p["grapjes"] = p.get("grapjes", []).filter(func(g: Dictionary) -> bool: return not g.get("ding", "") in weg)
		p["verstop"] = p.get("verstop", []).filter(func(v: Dictionary) -> bool: return not v["id"] in weg)
		for soort: String in ["dingen", "grapjes", "uitgangen", "verstop"]:
			var nieuw: Array = s.get(soort, [])
			var plaats := nieuw.filter(func(d: Dictionary) -> bool: return not d.has("als")).map(func(d: Dictionary) -> String: return d["id"])
			var oud: Array = p.get(soort, []).filter(func(d: Dictionary) -> bool: return not d["id"] in plaats)
			p[soort] = nieuw + oud if soort == "grapjes" else oud + nieuw          # van twee grapjes met een id telt het eerste dat klopt
		for q: Dictionary in s.get("alleen", []):
			if q.has("blok"):
				p["blok"] = p.get("blok", []).filter(func(b: Variant) -> bool: return not (b is Array and range(4).all(func(i: int) -> bool: return is_equal_approx(b[i], q["blok"][i]))))
				p["blok_als"] = p.get("blok_als", []) + [q]
				continue
			p["dingen"] = p["dingen"].map(func(d: Dictionary) -> Dictionary: return d.merged({"als": q["als"]}, true) if d["id"] == q["id"] else d)
		p["blok"] = p.get("blok", []) + s.get("blok", []).filter(func(b: Variant) -> bool: return b is Array)
		p["staan"] = p.get("staan", {}).merged(s.get("staan", {}), true)
	return p

## De vellen in beeld/ waar iets van deze plek in staat.
static func _vellen_erbij(id: String) -> Array:
	var uit := {}
	for s: Dictionary in _erbij.get(id, []): for soort: String in ["dingen", "grapjes"]: for d: Dictionary in s.get(soort, []): if d.get("atlas", "") != "": uit[d["atlas"]] = true
	return uit.keys()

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
	if not _plekken.has(id):
		var p := _json("res://plekken/%s/plek.json" % id)
		var uit: Array = _json("res://jaargetijden/uit.json").get(jaar, {}).get(id, []) if jaar != "" else []      # in de winter geen kikkers
		if not uit.is_empty() and not p.is_empty():
			p["dingen"] = p["dingen"].filter(func(d: Dictionary) -> bool: return not d["id"] in uit)
			p["grapjes"] = p["grapjes"].filter(func(g: Dictionary) -> bool: return not g.get("ding", "") in uit)
		if _erbij.has(id) and not p.is_empty(): p = _met_erbij(id, p)
		if not _mee.is_empty() and p.has("uitgangen"): p["uitgangen"] = p["uitgangen"].filter(func(u: Dictionary) -> bool: return _mee.has(u["naar"]))
		_plekken[id] = p
	return _plekken[id]

## Alle plekken: {id: {naam, gebied, binnen, maat, uitgangen, avond, voor, dingen}}.
static func plekken() -> Dictionary:
	return _json("res://plekken/index.json").get("plekken", {})

## "achter", "voor" of "avond"; null als de plek dat niet heeft.
static func beeld(id: String, soort := "achter") -> Texture2D:
	return _textuur("res://plekken/%s/%s.png" % [id, soort])

## Een plaat uit dingen.png van een plek, of uit het vel van iets wat er bij kwam.
static func ding(id: String, naam: String) -> Plaat:
	var pad := "res://plekken/%s/dingen" % id
	if _erbij.has(id) and not _atlas(pad).has(naam): for vel: String in _vellen_erbij(id): if heeft(vel, naam): return plaat(vel, naam)
	return _plaat(pad, naam)

static func heeft_ding(id: String, naam: String) -> bool:
	return _atlas("res://plekken/%s/dingen" % id).has(naam) or _vellen_erbij(id).any(func(vel: String) -> bool: return heeft(vel, naam))

# ------------------------------------------------------------------ gedeelde atlassen

## Een plaat uit res://beeld/<atlas>.png, bijvoorbeeld plaat("gemeen", "tas/sleutel"). null als hij er niet is.
static func plaat(atlas: String, naam: String) -> Plaat:
	return _plaat(_vel(atlas, naam), naam)

static func heeft(atlas: String, naam: String) -> bool:
	return _atlas(_vel(atlas, naam)).has(naam)

## In welk vel een naam staat: dat van het dier in dit pak, dat van het dier zelf, of het gewone (de beestjes).
static func _vel(atlas: String, naam: String) -> String:
	var pad := "res://beeld/" + atlas
	if atlas == "gemeen" and not _atlas(pad).has(naam):          # iets van deze aflevering zit in haar eigen vel (de schors uit 3)
		var nu := "res://beeld/afl%d" % Dal.nummer()
		if _atlas(nu).has(naam): return nu
	if atlas == "leesding" and not _atlas(pad).has(naam): return "res://beeld/dal_leesding"      # wat alleen latere afleveringen gebruiken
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

## Vergeet elk vel in beeld/ dat zo begint: van een speelvorm die uit is ("lijn").
static func vergeet_vel(begin: String) -> void:
	for d: Dictionary in [_atlassen, _texturen]: for k: String in d.keys(): if k.begins_with("res://beeld/" + begin): d.erase(k)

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
	for d: Dictionary in [_atlassen, _texturen]:
		for k: String in d.keys():
			if ["res://plekken/", "res://jaargetijden/blad/", "res://jaargetijden/blad_lente/"].any(func(m: String) -> bool: return k.begins_with(m + id + "/")): d.erase(k)      # ook de maskers van het blad

## Een pakket is net open: wat er eerst niet was wordt opnieuw gezocht. Wat er wel was blijft staan.
static func vergeet_lege() -> void:
	for d: Dictionary in [_plekken, _atlassen]: for k: String in d.keys(): if d[k].is_empty(): d.erase(k)
	for k: String in _texturen.keys(): if _texturen[k] == null or k.ends_with(".png") and jaar != "": _texturen.erase(k)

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

## `precies`: dit plaatje, ook als er een van dit jaargetijde is (de kaart kiest zelf welk jaar het buiten is).
static func _textuur(pad: String, precies := false) -> Texture2D:
	var sleutel := pad + "|precies" if precies else pad
	if _texturen.has(sleutel): return _texturen[sleutel]
	var t: Texture2D = null
	var echt := pad if precies else in_jaar(pad)
	if ResourceLoader.exists(echt): t = load(echt)
	elif FileAccess.file_exists(echt):          # nog niet ingelezen door de editor (proefdraaien)
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(echt)) == OK: t = ImageTexture.create_from_image(img)
	_texturen[sleutel] = t
	return t

static func _json(pad: String) -> Dictionary:
	if not FileAccess.file_exists(pad): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(pad))
	if d is Dictionary: return d
	push_error("Platen: %s is geen goede JSON" % pad)
	return {}
