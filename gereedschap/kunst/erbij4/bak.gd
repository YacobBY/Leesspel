# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt wat er in aflevering 4 bij een plek bij komt. Aangeroepen door erbij4.sh:  -- plek <plek> <uitmap>  |  pak <map met alle plekken> <uit>
## plek: <uitmap>/<plek>.bin (alle platen, per jaargetijde) en <plek>.json (dingen en gegevens)
## pak:  <uit>/dal4.png + .json, dal4_herfst.png, dal4_winter.png, dal4_lente.png, afl4.png + .json (winter), en alles.json
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const Oud := preload("res://erbij/bak.gd")
const Erbij := preload("res://erbij4/_bouw.gd")

func _process(_d: float) -> bool: return true

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var t := Time.get_ticks_msec()
	if a[0] == "plek": _plek(a[1], a[2])
	else: _pak(a[1], a[2])
	Bouw.sluit()
	print("KLAAR in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	quit(0)

static func _ronde(id: String, scr, jaar: String) -> Erbij:
	var geg: Dictionary = load("res://plekken/%s/plek.gd" % id).new().gegevens()
	Oud._zet_jaar(id, scr, jaar, geg.get("binnen", false))
	var weg: Array = scr.get_script_constant_map().get("WEG", [])
	var e := Erbij.new()
	e.jaar = jaar
	e.p = Oud._maak(id, scr, false, weg)
	e.beeld_af = e.p.maak_af()
	var avb = null
	if geg.get("avond", false):
		e.av = Oud._maak(id, scr, true, weg)
		avb = e.av.maak_af()
	scr.bouw(e)
	if not weg.is_empty() and jaar == "winter":
		var q = Oud._maak(id, scr, false, [])
		var qa = Oud._maak(id, scr, true, []) if avb != null else null
		e.lapje("lapje4_" + id, q.maak_af(), e.beeld_af, qa.maak_af() if qa != null else null, avb, "afl4")
	return e

static func _plek(id: String, uit: String) -> void:
	var scr = load("res://erbij4/%s.gd" % id)
	if scr == null: return
	var alles := {}
	var eerst: Erbij = null
	for jaar: String in ["winter", "", "herfst", "lente"]:
		if eerst != null and (eerst.platen.dal4.is_empty() or OS.get_environment("ERBIJ_SNEL") != ""): continue
		var e := _ronde(id, scr, jaar)
		if eerst == null: eerst = e
		for atlas: String in e.platen:
			for n: String in e.platen[atlas]:
				var pl: Art.Plaat = e.platen[atlas][n]
				alles["%s|%s|%s" % [atlas, jaar, n]] = [pl.img.get_width(), pl.img.get_height(), pl.dx, pl.dy, pl.img.get_data()]
	var c: Dictionary = scr.get_script_constant_map()
	var f := FileAccess.open(uit + "/" + id + ".bin", FileAccess.WRITE)
	f.store_var(alles)
	f.close()
	f = FileAccess.open(uit + "/" + id + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"plek": id, "weg": c.get("WEG", []), "dingen": eerst.dingen, "beelden": eerst.nieuw, "gegevens": scr.gegevens(), "standen": c.get("STANDEN", [])}, " ", false))
	f.close()
	for m in eerst.p.meldingen: if m.begins_with("fout"): print("MELDING " + m)

static func _pak(map: String, uit: String) -> void:
	var vak := {"dal4": {}, "afl4": {}}          # atlas -> naam -> jaar -> plaat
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
				if per[s[1]].img.get_data() != pl.img.get_data(): print("MELDING fout: plaat '%s' (%s, %s) is op twee plekken verschillend; geef hem per plek een eigen naam (de tweede is %s)" % [s[2], s[0], s[1], f.get_basename()])
				continue
			per[s[1]] = pl
	for atlas: String in vak:
		for naam: String in vak[atlas]:                       # in elk jaargetijde dezelfde rechthoek
			var per: Dictionary = vak[atlas][naam]
			var r := Rect2i()
			for j: String in per:
				var q := Rect2i(Vector2i(per[j].dx, per[j].dy), per[j].img.get_size())
				r = q if r.size == Vector2i.ZERO else r.merge(q)
			for j: String in per:
				var pl: Art.Plaat = per[j]
				var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
				img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
				per[j] = Art.Plaat.new(img, r.position.x, r.position.y)
		for j: String in ["", "herfst", "winter", "lente"]:
			if atlas == "afl4" and j != "winter": continue
			var platen := {}
			for naam: String in vak[atlas]: platen[naam] = vak[atlas][naam].get(j, vak[atlas][naam].winter)
			var vel := Teken.atlas(platen)
			Teken.bewaar(vel[0], "%s/%s%s.png" % [uit, atlas, "_" + j if atlas == "dal4" and j != "" else ""])
			if j == "" or atlas == "afl4": Oud._schrijf(uit + "/%s.json" % atlas, vel[1])
	var f := FileAccess.open(uit + "/alles.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(alles, " ", false))
