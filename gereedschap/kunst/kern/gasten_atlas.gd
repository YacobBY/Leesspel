# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het vel van de dieren en de portretten: gelijke platen staan er maar een keer in (de achterkant van een knipperend dier is
## dezelfde als die van een stil dier), en de json heeft een plaat per regel.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

var _uniek := {}            ## vingerafdruk -> nummer
var _beeld: Array = []
var _namen := {}            ## naam -> [nummer, dx, dy]

func zet(naam: String, img: Image, dx: int, dy: int) -> void:
	var s := "%dx%d:%s" % [img.get_width(), img.get_height(), Marshalls.raw_to_base64(img.get_data()).md5_text()]
	if not _uniek.has(s):
		_uniek[s] = _beeld.size()
		_beeld.append(img)
	_namen[naam] = [_uniek[s], dx, dy]

func ook(naam: String, van: String) -> void:
	if _namen.has(van) and not _namen.has(naam): _namen[naam] = _namen[van]

## Een vel per dier in een pak: <uit>/<atlas>/<dier>[@<pak>].png + .json, zoals kern/dier_bak.gd dat ook doet. Het spel laadt zo alleen wie er
## in beeld komt; alles op een vel kostte op de telefoon 58 MB. `samen`: deze namen blijven samen op <uit>/<atlas>.png (de beestjes).
func bewaar_los(uit: String, atlas: String, breed: int, samen: Array = [], erbij := {}) -> void:
	var groep := {}
	for n: String in _namen:
		var wie := n.get_slice("/", 0)
		if not groep.has(wie): groep[wie] = []
		groep[wie].append(n)
	DirAccess.make_dir_recursive_absolute("%s/%s" % [uit, atlas])
	var rest: Object = new_leeg()
	for wie: String in groep:
		var at: Object = rest if wie in samen else new_leeg()
		for n: String in groep[wie]: at.zet(n, _beeld[_namen[n][0]], _namen[n][1], _namen[n][2])
		if wie in samen: continue
		var eigen := {}
		if erbij.get("rollen", {}).has(wie): eigen["rollen"] = {wie: erbij["rollen"][wie]}
		if erbij.has("anker") and not wie.contains("@"):
			eigen["anker"] = {}
			for k: String in erbij["anker"]: if k.get_slice("/", 0) == wie: eigen["anker"][k] = erbij["anker"][k]
			if eigen["anker"].is_empty(): eigen.erase("anker")
		at.bewaar("%s/%s" % [uit, atlas], wie, breed, eigen)
	var gedeeld := erbij.duplicate()
	gedeeld.erase("anker")
	if not samen.is_empty(): rest.bewaar(uit, atlas, breed, gedeeld)

static func new_leeg() -> Object: return (load("res://kern/gasten_atlas.gd") as GDScript).new()

## Een vel dat er al is, om opnieuw in te delen.
static func lees(pad: String) -> Object:
	var at := new_leeg()
	var vel := Image.load_from_file(pad + ".png")
	var platen: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"]
	for n: String in platen:
		var p: Dictionary = platen[n]
		at.zet(n, vel.get_region(Rect2i(p.x, p.y, p.b, p.h)), int(p.dx), int(p.dy))
	return at

## Schrijft <uit>/<atlas>.png en .json; `erbij` zijn extra sleutels naast "platen".
func bewaar(uit: String, atlas: String, breed: int, erbij := {}) -> void:
	var platen := {}
	for i in _beeld.size(): platen["%05d" % i] = Art.Plaat.new(_beeld[i], 0, 0)
	var at := Teken.atlas(platen, breed)
	var kleuren := {}
	for c in (at[0] as Image).get_data().to_int32_array(): kleuren[c] = true
	_png(at[0], "%s/%s.png" % [uit, atlas])
	var s := "{\n"
	for k: String in erbij:
		s += " %s:{\n" % JSON.stringify(k)
		var r := PackedStringArray()
		for q in erbij[k]: r.append("  %s:%s" % [JSON.stringify(q), JSON.stringify(erbij[k][q], "", false)])
		s += ",\n".join(r) + "\n },\n"
	var r := PackedStringArray()
	var namen: Array = _namen.keys()
	namen.sort()
	for n: String in namen:
		var q: Array = _namen[n]
		var p: Dictionary = at[1]["%05d" % q[0]]
		r.append('  %s:{"x":%d,"y":%d,"b":%d,"h":%d,"dx":%d,"dy":%d}' % [JSON.stringify(n), p.x, p.y, p.b, p.h, q[1], q[2]])
	s += ' "platen":{\n' + ",\n".join(r) + "\n }\n}\n"
	var f := FileAccess.open("%s/%s.json" % [uit, atlas], FileAccess.WRITE)
	f.store_string(s)
	f.close()
	print("MELDING %s: %d namen, %d platen, %d x %d, %d kleuren" % [atlas, _namen.size(), _beeld.size(), at[0].get_width(), at[0].get_height(), kleuren.size()])

## PNG met alle kleuren. Teken.bewaar gaat terug naar 256 kleuren; met zoveel verschillende vachten worden wit en creme dan groenig.
static func _png(img: Image, pad: String) -> void:
	var data := img.get_data()
	var b := img.get_width() * 4
	var ruw := PackedByteArray()
	for y in img.get_height():
		ruw.append(0)
		ruw.append_array(data.slice(y * b, (y + 1) * b))
	var uit := PackedByteArray([137, 80, 78, 71, 13, 10, 26, 10])
	uit += Teken._stuk("IHDR", Teken._groot(img.get_width()) + Teken._groot(img.get_height()) + PackedByteArray([8, 6, 0, 0, 0]))
	uit += Teken._stuk("IDAT", ruw.compress(FileAccess.COMPRESSION_DEFLATE))
	uit += Teken._stuk("IEND", PackedByteArray())
	var f := FileAccess.open(pad, FileAccess.WRITE)
	f.store_buffer(uit)
	f.close()
