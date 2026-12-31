# SPDX-License-Identifier: GPL-3.0-or-later
class_name Kleren
extends RefCounted
## Wat het kind aan kleren heeft en wie wat draagt: "speler" (het eigen dier) en "komma" (de muis). Alles is meteen bewaard, in Staat.boek["kleren"].
##   Kleren.geef("toverhoed")                       in de kast erbij, in al zijn kleuren; true = die had je nog niet
##   Kleren.draag("speler", "hoofd", "toverhoed")   aan; "toverhoed/blauw" in een andere kleur; "" = uit
##   Kleren.draagt("komma")                         {"hoofd": "wolmuts/geel", "hals": ...}; de gewone kleur staat er nooit bij: "wolmuts", niet "wolmuts/rood"
##   Kleren.laatst("speler", "toverhoed")           hetzelfde stuk in de kleur die hij het laatst koos
##   Kleren.nu.veranderd.connect(...)               iemand draagt iets anders, of er kwam iets in de kast
##   Kleren.plaat("speler", "hond", "loopA", 0)     het dier met zijn kleren aan: een Platen.Plaat, te gebruiken als die van Platen.dier()
##   Kleren.lagen("speler", "hond", "loopA", 0)     alleen de kleren, een Plaat per stuk, van onder naar boven
##   Kleren.portret("blij", 1)                      Komma op zijn portret, met wat hij draagt
##   Kleren.icoon("toverhoed/blauw")                het plaatje van 32 x 32 voor de kast; schaduw = true: alleen de vorm
## Wat er bestaat staat in beeld/kleren.json (gebakken door gereedschap/kunst/kleren/). Een stuk laadt pas als het gedragen wordt.
## De kleren van hond, poes, konijn, vos en muis (met zijn portret) zitten elk in een eigen pakket naast het spel (pakket.gd). Is dat er nog niet, dan draagt het
## dier zolang zijn gewone kleren en komt `veranderd` zodra het binnen is.

signal veranderd(drager: String)       ## "" = de kast

const SOORTEN: Array[String] = ["hoofd", "gezicht", "hals", "rug"]
## Wie nog nooit iets koos draagt dit. Iedereen heeft het, en het kan gewoon uit.
const BEGIN := {"speler": {"hals": "halsdoek", "rug": "reistas"}, "komma": {"hals": "halsdoek/geel", "rug": "knapzak"}}
const VAST: Array[String] = ["halsdoek", "reistas", "knapzak"]
## Deze platen hebben BEGIN al aan; dan is er niets te stapelen.
const AL_AAN := {"speler": "speler", "komma": "komma"}
const MAP := "res://beeld/kleren/"
const PLAT: Array[String] = ["cape", "deken", "stippenschild"]        ## ligt van achteren onder een sjaal; wat uitsteekt juist erboven
const HOOGSTENS := 320                 ## zoveel platen met kleren blijven klaarliggen: twee dieren in al hun houdingen en het portret

static var nu := Kleren.new()
static var _lijst := {}
static var _vellen := {}               ## "strohoed/rood/hond" -> {"img", "vlak", "platen", "ook"}
static var _klaar := {}                ## "speler/hond/loopA/0" -> Plaat
static var _er := {}                   ## dier -> true: zijn kleren zijn binnen
static var _haalt := {}

# ------------------------------------------------------------------ hebben en dragen

## Alles wat er bestaat: {id: {"naam", "soort", "voor": ["speler", "komma"], "kleuren": [...], "grap"}}.
static func alles() -> Dictionary:
	if _lijst.is_empty(): _lijst = _json("res://beeld/kleren.json")
	return _lijst

static func stuk(id: String) -> Dictionary: return alles().get(id.get_slice("/", 0), {})

static func heeft(id: String) -> bool:
	id = id.get_slice("/", 0)
	if id in VAST: return true
	var h = _boek().get("heeft")
	return h is Array and h.has(id)

static func geef(id: String) -> bool:
	id = id.get_slice("/", 0)
	if stuk(id).is_empty():
		push_warning("Kleren: '%s' bestaat niet" % id)
		return false
	if heeft(id): return false
	var b := _boek()
	if not b.get("heeft") is Array: b["heeft"] = []
	b["heeft"].append(id)
	_bewaar(b)
	nu.veranderd.emit("")
	return true

## Wat hij nu aan heeft: soort -> id of "id/kleur". Alleen wat bestaat en wat hem past.
static func draagt(drager: String) -> Dictionary:
	var alle = _boek().get("draagt")
	var d = alle.get(drager) if alle is Dictionary else null
	if not d is Dictionary: return BEGIN.get(drager, {}).duplicate()
	var uit := {}
	for s in d: if d[s] is String and s in SOORTEN and past(drager, d[s]) and stuk(d[s])["soort"] == s: uit[s] = _kort(d[s])
	return uit

## Een stuk in zijn eerste kleur heet altijd kortweg "strohoed", ook als iemand "strohoed/blauw" zegt: dan is wat je draagt met == te vergelijken.
static func _kort(id: String) -> String:
	var k := kleur(id)
	return id.get_slice("/", 0) + ("/" + k if k != stuk(id).get("kleuren", [""])[0] else "")

static func laatst(drager: String, id: String) -> String:
	var k = _boek().get("kleur")
	var d = k.get(drager) if k is Dictionary else null
	return _kort("%s/%s" % [id.get_slice("/", 0), d.get(id.get_slice("/", 0), "")]) if d is Dictionary else _kort(id.get_slice("/", 0))

static func past(drager: String, id: String) -> bool: return drager in stuk(id).get("voor", [])

## Trekt iets aan, of uit met "". Kan ook met een stuk dat niet in de kast ligt (een verhaal mag iets lenen). false = dat kan niet.
static func draag(drager: String, soort: String, id: String) -> bool:
	if not BEGIN.has(drager) or not soort in SOORTEN or id != "" and (not past(drager, id) or stuk(id)["soort"] != soort): return false
	var d := draagt(drager)
	var was: String = d.get(soort, "")
	if id == "": d.erase(soort)
	else:
		id = _kort(id)
		d[soort] = id
	if was == id: return true
	var b := _boek()
	if id != "":
		if not b.get("kleur") is Dictionary: b["kleur"] = {}
		if not b["kleur"].get(drager) is Dictionary: b["kleur"][drager] = {}
		b["kleur"][drager][id.get_slice("/", 0)] = kleur(id)
	if not b.get("draagt") is Dictionary: b["draagt"] = {}
	b["draagt"][drager] = d
	_bewaar(b)
	_vergeet(drager)
	nu.veranderd.emit(drager)
	return true

static func kleur(id: String) -> String:
	var k: Array = stuk(id).get("kleuren", [""])
	return id.get_slice("/", 1) if id.contains("/") and id.get_slice("/", 1) in k else k[0]

static func _boek() -> Dictionary:
	var b = Staat.boek.get("kleren", {})
	return b if b is Dictionary else {}

static func _bewaar(b: Dictionary) -> void:
	Staat.boek["kleren"] = b
	Staat.boek = Staat.boek                  # alleen een toewijzing bewaart

# ------------------------------------------------------------------ tekenen

## Van wie zijn de kleren op deze plaat? "hond@speler" -> "speler", "muis@komma" -> "komma", een bewoner -> "".
static func drager_van(plaat_: String) -> String:
	var p := plaat_.get_slice("@", 1) if plaat_.contains("@") else ""
	return p if BEGIN.has(p) else ""

## Het dier in deze houding met alles wat het draagt, op een plaat. null als dit dier geen kleren heeft.
static func plaat(drager: String, dier: String, houding := "rust", kijkt := 0) -> Platen.Plaat:
	var d := draagt(drager)
	if d == BEGIN[drager] and Platen.heeft("dieren", "%s@%s/%s/%d" % [dier, AL_AAN[drager], houding, kijkt]): return Platen.dier(dier, houding, kijkt, AL_AAN[drager])
	if not is_er(dier): return null
	var sl := "%s/%s/%s/%d" % [drager, dier, houding, kijkt]
	if not _klaar.has(sl):
		_ruim()
		_klaar[sl] = _stapel("bloot/" + dier, dier, houding, kijkt, _volgorde(d, kijkt in [1, 2]))
	return _klaar[sl]

## Hetzelfde, en zolang zijn kleren nog van internet komen het dier zoals het er altijd uitziet. Voor wie hem alleen maar tekent.
static func of_gewoon(drager: String, dier: String, houding := "rust", kijkt := 0) -> Platen.Plaat:
	var q := plaat(drager, dier, houding, kijkt)
	return q if q != null else Platen.dier(dier, houding, kijkt, AL_AAN[drager])

static func portret(gevoel := "neutraal", mond: Variant = 0) -> Platen.Plaat:
	var m := 3 if mond is String else int(mond)
	var d := draagt("komma")
	if d == BEGIN["komma"]: return Platen.portret("muis", gevoel, "dicht" if m == 3 else m, "komma")
	if not is_er("muis"): return null
	var sl := "komma/portret/%s/%d" % [gevoel, m]
	if not _klaar.has(sl):
		_ruim()
		_klaar[sl] = _stapel("bloot/portret", "portret", gevoel, m, _volgorde(d, false))
	return _klaar[sl]

static func lagen(drager: String, dier: String, houding := "rust", kijkt := 0) -> Array[Platen.Plaat]:
	var sl := "%s/lagen/%s/%s/%d" % [drager, dier, houding, kijkt]
	if not _klaar.has(sl):
		var uit: Array[Platen.Plaat] = []
		if is_er(dier):
			for id: String in _volgorde(draagt(drager), kijkt in [1, 2]):
				var q := _los(_vel(id, dier), houding, kijkt)
				if not q.is_empty(): uit.append(_maak((q[0] as Image).get_region(q[1]), q[2]))
		_ruim()
		_klaar[sl] = uit
	return _klaar[sl]

## Zijn de kleren voor dit dier al binnen? Zo niet, dan worden ze nu opgehaald.
static func is_er(dier: String) -> bool:
	if not _er.has(dier):
		if not FileAccess.file_exists(MAP + "bloot/%s.json" % dier):
			_haal(dier)
			return false
		_er[dier] = true
	return true

## Haal de kleren van dit dier en van Komma alvast: in een latere aflevering krijg je er een, en dan is er misschien geen internet.
static func alvast(dier: String) -> void:
	for d in [dier, "muis"]: _haal(d)

## De kleren van een dier zitten in een eigen pakket: een kind speelt met een van de vier, en die van Komma komen pas als hij iets anders aantrekt.
static func _haal(dier: String) -> void:
	var p := "kleren-" + dier
	if _haalt.has(dier) or Pakket.open(p): return
	_haalt[dier] = true
	if await Pakket.zorg([p], Callable(), true): nu.veranderd.emit("komma" if dier == "muis" else "speler")
	_haalt.erase(dier)                       # niet gelukt: een volgende keer dat het dier in beeld komt weer

## Is de la vol, dan gaan de oudste platen eruit.
static func _ruim() -> void:
	if _klaar.size() >= HOOGSTENS: for k: String in _klaar.keys().slice(0, HOOGSTENS / 4): _klaar.erase(k)

## Van onder naar boven. Van achteren is wat op de rug zit het dichtstbij.
static func _volgorde(d: Dictionary, achter: bool) -> Array:
	var r := ["rug", "hals", "gezicht", "hoofd"]
	if achter: r = ["gezicht", "hoofd", "rug", "hals"] if str(d.get("rug", "")).get_slice("/", 0) in PLAT else ["gezicht", "hoofd", "hals", "rug"]
	return r.filter(func(s: String) -> bool: return d.has(s)).map(func(s: String) -> String: return d[s])

static func _stapel(onder: String, dier: String, houding: String, i: int, ids: Array) -> Platen.Plaat:
	var bloot := _los(_vel(onder, ""), houding, i)
	if bloot.is_empty(): return null
	var l: Array = [bloot]
	var vlak := Rect2i(bloot[2], (bloot[1] as Rect2i).size)
	for id: String in ids:
		var q := _los(_vel(id, dier), houding, i)
		if q.is_empty(): continue
		l.append(q)
		vlak = vlak.merge(Rect2i(q[2], (q[1] as Rect2i).size))
	var img := Image.create_empty(vlak.size.x, vlak.size.y, false, Image.FORMAT_RGBA8)
	for q: Array in l: img.blend_rect(q[0], q[1], (q[2] as Vector2i) - vlak.position)
	return _maak(img, vlak.position)

static func _maak(img: Image, schuif: Vector2i) -> Platen.Plaat:
	var p := Platen.Plaat.new()
	p.tex = AtlasTexture.new()
	p.tex.atlas = ImageTexture.create_from_image(img)
	p.tex.region = Rect2(Vector2.ZERO, img.get_size())
	p.schuif = schuif
	return p

## [vel, vlak in het vel, plek van de linkerbovenhoek], of [] als hier niets te zien is. Een houding die er niet is: `rust`.
static func _los(v: Dictionary, houding: String, i: int) -> Array:
	if v.is_empty(): return []
	var h := str(v["ook"].get(houding, houding))
	var r: Array = v["platen"].get(h, v["platen"].get("rust", v["platen"].get("neutraal", [0, 0, 0, 0])))
	if not r[i] is Array: return []
	var w: Array = v["vlak"][int(r[i][0])]
	return [v["img"], Rect2i(w[0], w[1], w[2], w[3]), Vector2i(r[i][1], r[i][2])]

## Een vel in de goede kleur. `id` is een stuk ("strohoed/blauw") op een dier, of met dier "" een pad ("bloot/hond").
static func _vel(id: String, dier: String) -> Dictionary:
	var k := kleur(id) if dier != "" else ""
	var naam := id.get_slice("/", 0)
	var sl := "%s/%s/%s" % [naam, k, dier] if dier != "" else id
	if not _vellen.has(sl):
		var pad := MAP + (naam + "/" + dier if dier != "" else id)
		var j := _json(pad + ".json")
		var img := _beeld(pad + ".png")
		if j.is_empty() or img == null:
			push_warning("Kleren: %s is er niet" % pad)
			_vellen[sl] = {}
		else:
			if dier != "" and k != stuk(id)["kleuren"][0]: img = _verf(img, _json(MAP + naam + "/verf.json").get(k, {}))
			_vellen[sl] = {"img": img, "vlak": j["vlak"], "platen": j["platen"], "ook": j.get("ook", {})}
	return _vellen[sl]

## Dezelfde stof in een andere kleur: elke tint wordt een andere tint.
static func _verf(img: Image, over: Dictionary) -> Image:
	var naar := {}
	for c: String in over:                       # in het geheugen staat er abgr
		var a := c.hex_to_int()
		var b := str(over[c]).hex_to_int()
		naar[_draai(a)] = _draai(b)
	var px := img.get_data().to_int32_array()
	for i in px.size():
		var c := px[i]
		if c != 0 and naar.has(c): px[i] = naar[c]
	return Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, px.to_byte_array())

## rgb -> zoals een dekkende pixel in een PackedInt32Array staat (dus met teken).
static func _draai(c: int) -> int:
	return ((c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255) | 0xFF000000) - 0x100000000

static func icoon(id: String, schaduw := false) -> Texture2D:
	var sl := "kast/%s/%s/%s" % [id.get_slice("/", 0), kleur(id), schaduw]
	if not _vellen.has(sl):
		var q: Dictionary = _json(MAP + "kast.json").get("platen", {}).get(id.get_slice("/", 0), {})
		if q.is_empty(): return null
		var img := _beeld(MAP + "kast.png").get_region(Rect2i(q["x"], q["y"], q["b"], q["h"]))
		if schaduw:
			for y in img.get_height():
				for x in img.get_width(): if img.get_pixel(x, y).a > 0.0: img.set_pixel(x, y, Color.WHITE)
		elif kleur(id) != stuk(id)["kleuren"][0]: img = _verf(img, _json(MAP + id.get_slice("/", 0) + "/verf.json").get(kleur(id), {}))
		_vellen[sl] = ImageTexture.create_from_image(img)
	return _vellen[sl]

## Wat niet meer gedragen wordt mag uit het geheugen.
static func _vergeet(drager: String) -> void:
	for k: String in _klaar.keys(): if k.begins_with(drager + "/"): _klaar.erase(k)
	var houd := []
	for w: String in BEGIN: for id: String in draagt(w).values(): houd.append("%s/%s/" % [id.get_slice("/", 0), kleur(id)])
	for k: String in _vellen.keys():
		if not k.begins_with("bloot/") and not k.begins_with("kast/") and not houd.any(func(h: String) -> bool: return k.begins_with(h)): _vellen.erase(k)

## Alles uit het geheugen: het spel bewaart zelf niets hiervan.
static func vergeet() -> void:
	_vellen.clear()
	_klaar.clear()

static func _beeld(pad: String) -> Image:
	var img: Image = null
	if ResourceLoader.exists(pad):
		var r := load(pad)
		img = r if r is Image else (r as Texture2D).get_image()
	elif FileAccess.file_exists(pad):          # nog niet ingelezen door de editor (proefdraaien)
		img = Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad)) != OK: return null
	if img != null and img.get_format() != Image.FORMAT_RGBA8:
		img = img.duplicate()
		img.convert(Image.FORMAT_RGBA8)
	return img

static func _json(pad: String) -> Dictionary:
	if not FileAccess.file_exists(pad): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(pad))
	return d if d is Dictionary else {}
