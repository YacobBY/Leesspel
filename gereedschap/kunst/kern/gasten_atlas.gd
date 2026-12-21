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
