# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://erbij/bak.gd"
## Bakt aflevering 5. Aangeroepen door erbij5.sh:  -- plek5 <plek> <uitmap>  |  pak5 <map> <uit>  |  jaar5 <plek> <uitmap> (de rauwe lenteplaten van een plek, voor
##   het bloesemmasker)  |  verschil5 <map a> <map b> <uitmap> <naam ...>
const Erbij5 := preload("res://erbij5/_bouw.gd")
const JAREN := ["lente", "", "herfst", "winter"]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	match a[0]:
		"plek5": _plek5(a[1], a[2])
		"pak5": _pak5(a[1], a[2])
		"jaar5": _jaar5(a[1], a[2])
		"verschil5": _verschil5(a[1], a[2], a[3], a.slice(4))
	Bouw.sluit()
	print("KLAAR")
	quit(0)

static func _ronde5(id: String, scr, jaar: String) -> Erbij:
	Bouw.sluit()
	var geg: Dictionary = load("res://plekken/%s/plek.gd" % id).new().gegevens()
	_zet_jaar(id, scr, jaar, geg.get("binnen", false))
	var c: Dictionary = scr.get_script_constant_map()
	var weg: Array = c.get("WEG", [])
	var e := Erbij5.new()
	e.jaar = jaar
	e.p = _maak(id, scr, false, weg)
	var beeld: Image = e.p.maak_af()
	var avb = null
	if geg.get("avond", false):
		e.av = _maak(id, scr, true, weg)
		avb = e.av.maak_af()
	if not weg.is_empty() and jaar == "lente":
		var q = _maak(id, scr, false, [])
		var qa = _maak(id, scr, true, []) if avb != null else null
		e.lapje("lapje_" + id + "5", q.maak_af(), beeld, qa.maak_af() if qa != null else null, avb, "afl5")
	scr.bouw(e)
	return e

static func _plek5(id: String, uit: String) -> void:
	var scr = load("res://erbij5/%s.gd" % id)
	if scr == null: return
	var alles := {}
	var eerst: Erbij = null
	for jaar: String in JAREN:
		if eerst != null and (OS.get_environment("ERBIJ_SNEL") != "" or eerst.platen.dal5.is_empty()): continue
		var e := _ronde5(id, scr, jaar)
		if eerst == null: eerst = e
		for vel: String in e.platen:
			if vel == "afl5" and jaar != "lente": continue
			for n: String in e.platen[vel]:
				var pl: Art.Plaat = e.platen[vel][n]
				alles["%s|%s|%s" % [vel, jaar, n]] = [pl.img.get_width(), pl.img.get_height(), pl.dx, pl.dy, pl.img.get_data()]
	var c: Dictionary = scr.get_script_constant_map()
	var f := FileAccess.open(uit + "/" + id + ".bin", FileAccess.WRITE)
	f.store_var(alles)
	f.close()
	f = FileAccess.open(uit + "/" + id + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"plek": id, "weg": c.get("WEG", []), "dingen": eerst.dingen, "gegevens": scr.gegevens(), "standen": c.get("STANDEN", [])}, " ", false))
	f.close()
	for m in eerst.p.meldingen: if m.begins_with("fout"): print("MELDING " + m)

static func _pak5(map: String, uit: String) -> void:
	var vak := {"dal5": {}, "afl5": {}}
	var alles := {}
	for f in DirAccess.get_files_at(map):
		if f.ends_with(".json"): alles[f.get_basename()] = JSON.parse_string(FileAccess.get_file_as_string(map + "/" + f))
		if not f.ends_with(".bin"): continue
		var d: Dictionary = FileAccess.open(map + "/" + f, FileAccess.READ).get_var()
		for sl: String in d:
			var s := sl.split("|")
			var q: Array = d[sl]
			var pl := Art.Plaat.new(Image.create_from_data(q[0], q[1], false, Image.FORMAT_RGBA8, q[4]), q[2], q[3])
			var per: Dictionary = vak[s[0]].get_or_add(s[2], {})
			if per.has(s[1]):
				if per[s[1]].img.get_data() != pl.img.get_data(): print("MELDING fout: plaat '%s' (%s, %s) is op twee plekken verschillend; geef hem per plek een eigen naam" % [s[2], s[0], s[1]])
				continue
			per[s[1]] = pl
	for vel: String in vak:
		for naam: String in vak[vel]:                         # in elk jaargetijde dezelfde rechthoek
			var per: Dictionary = vak[vel][naam]
			var r := Rect2i()
			for j: String in per:
				var q := Rect2i(Vector2i(per[j].dx, per[j].dy), per[j].img.get_size())
				r = q if r.size == Vector2i.ZERO else r.merge(q)
			for j: String in per:
				var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
				img.blit_rect(per[j].img, Rect2i(Vector2i.ZERO, per[j].img.get_size()), Vector2i(per[j].dx, per[j].dy) - r.position)
				per[j] = Art.Plaat.new(img, r.position.x, r.position.y)
		for j: String in (JAREN if vel == "dal5" else ["lente"]):
			var platen := {}
			for naam: String in vak[vel]: platen[naam] = vak[vel][naam].get(j, vak[vel][naam].lente)
			var at := Teken.atlas(platen)
			Teken.bewaar(at[0], "%s/%s%s.png" % [uit, vel, "_" + j if j != "" and vel == "dal5" else ""])
			if j == "lente": _schrijf(uit + "/%s.json" % vel, at[1])
	var f := FileAccess.open(uit + "/alles.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(alles, " ", false))

# ------------------------------------------------------------------ waar bloesem zit

## achter, voor en dingen van een plek in de lente. erbij5.sh doet dit twee keer: met de gewone bloesemkleuren en met andere; waar het verschilt zit bloesem.
static func _jaar5(id: String, uit: String) -> void:
	var geg: Dictionary = load("res://plekken/%s/plek.gd" % id).new().gegevens()
	var ronde := func(jaar: String) -> Array:
		_zet_jaar(id, null, jaar, geg.get("binnen", false))
		var p = _maak(id, null, false, [])
		return [p, p.maak_af(), _maak(id, null, true, []) if geg.get("avond", false) else null]
	var z: Array = ronde.call("")
	z[0].naar_voren(geg.get("vloer", []), z[2])
	var a: Array = ronde.call("lente")
	var pa: Dictionary = a[0].platen_als(z[0], geg.get("vloer", []), a[2])
	a[1].save_png(uit + "/achter.png")                       # niet met Teken.bewaar: die voegt kleuren samen, en dan verschilt er van alles
	if a[0]._voor != null: a[0]._voor.save_png(uit + "/voor.png")
	if not pa.is_empty(): Teken.atlas(pa)[0].save_png(uit + "/dingen.png")

static func _lees(pad: String) -> Image:
	if not FileAccess.file_exists(pad): return null
	var i := Image.new()
	i.load_png_from_buffer(FileAccess.get_file_as_bytes(pad))
	i.convert(Image.FORMAT_RGBA8)
	return i

static func _verschil5(a: String, b: String, uit: String, namen: Array) -> void:
	for n: String in namen:
		var m: Image = _verschil(_lees(a + "/" + n + ".png"), _lees(b + "/" + n + ".png"))
		if m != null: Teken.bewaar(m, uit + "/" + n + ".png")
