# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://erbij/bak.gd"
## Bakt aflevering 3. Aangeroepen door erbij3.sh:  -- plek3 <plek> <uitmap>  |  pak3 <map> <uit>
const Erbij3 := preload("res://erbij3/_bouw.gd")
const VELLEN := ["dal3", "afl3"]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	match a[0]:
		"plek3": _plek3(a[1], a[2])
		"pak3": _pak3(a[1], a[2])
	Bouw.sluit()
	print("KLAAR")
	quit(0)

## De plek houdt zichzelf vast in haar eigen functies (na_grond); los die, anders klaagt Godot bij het afsluiten.
static func _ruim(p) -> void:
	if p == null: return
	p._hooks.clear()
	p._eigen_modellen = {}

# ------------------------------------------------------------------ een plek

static func _ronde3(id: String, scr, jaar: String) -> Erbij:
	Bouw.sluit()
	var c: Dictionary = scr.get_script_constant_map()
	var geg: Dictionary = load("res://plekken/%s/plek.gd" % id).new().gegevens()
	var weg: Array = c.get("WEG", [])
	var e := Erbij3.new()
	var maak := func(av: bool, zonder: Array):
		return _maak(id, scr, av, zonder)
	_zet_jaar(id, scr, jaar, geg.get("binnen", false))
	e.jaar = jaar
	e.p = maak.call(false, weg)
	var beeld: Image = e.p.maak_af()
	var avb = null
	if geg.get("avond", false):
		e.av = maak.call(true, weg)
		avb = e.av.maak_af()
	if not weg.is_empty():
		var q = maak.call(false, [])
		var qa = maak.call(true, []) if avb != null else null
		e.lapje("lapje_" + id, q.maak_af(), beeld, qa.maak_af() if qa != null else null, avb, c.get("LAPJE", "dal3"))
		_ruim(q)
		_ruim(qa)
	if c.has("MODELJAAR") and jaar == "": _zet_jaar(id, scr, c.MODELJAAR, false)
	scr.bouw(e)
	if e.av != null: _ruim(e.av)
	_ruim(e.p)
	return e

static func _plek3(id: String, uit: String) -> void:
	var scr = load("res://erbij3/%s.gd" % id)
	if scr == null: return
	var c: Dictionary = scr.get_script_constant_map()
	var gewoon: String = c.get("JAAR", "herfst")
	var snel := OS.get_environment("ERBIJ_SNEL") != ""
	var alles := {}
	var eerst: Erbij = null
	for jaar: String in [gewoon] + ["winter", "", "lente", "herfst"].filter(func(j): return j != gewoon):
		if eerst != null and snel and jaar != "winter": continue
		if eerst != null and jaar != "winter" and eerst.platen.dal3.is_empty(): continue
		var e := _ronde3(id, scr, jaar)
		if eerst == null: eerst = e
		for vel: String in e.platen:
			for n: String in e.platen[vel]:
				var pl: Art.Plaat = e.platen[vel][n]
				var rij := [pl.img.get_width(), pl.img.get_height(), pl.dx, pl.dy, pl.img.get_data()]
				if e == eerst: alles["%s|gewoon|%s" % [vel, n]] = rij
				if vel == "afl3" and jaar != "winter": continue
				alles["%s|%s|%s" % [vel, jaar, n]] = rij
	var f := FileAccess.open(uit + "/" + id + ".bin", FileAccess.WRITE)
	f.store_var(alles)
	f.close()
	f = FileAccess.open(uit + "/" + id + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"plek": id, "weg": c.get("WEG", []), "dingen": eerst.dingen, "gegevens": scr.gegevens(), "standen": c.get("STANDEN", [])}, " ", false))
	f.close()
	for m in eerst.p.meldingen: if m.begins_with("fout"): print("MELDING " + m)

static func _pak3(map: String, uit: String) -> void:
	var vak := {"dal3": {}, "afl3": {}}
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
		for j: String in (["", "herfst", "winter", "lente"] if vel == "dal3" else ["", "winter"]):
			var platen := {}
			for naam: String in vak[vel]: platen[naam] = vak[vel][naam].get(j, vak[vel][naam].gewoon)
			var at := Teken.atlas(platen)
			Teken.bewaar(at[0], "%s/%s%s.png" % [uit, vel, "_" + j if j != "" else ""])
			if j == "": _schrijf(uit + "/%s.json" % vel, at[1])
	var f := FileAccess.open(uit + "/alles.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(alles, " ", false))
