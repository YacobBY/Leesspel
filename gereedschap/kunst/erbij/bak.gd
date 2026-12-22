# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt wat er bij een plek bij komt. Aangeroepen door erbij.sh:  -- plek <plek> <uitmap>  |  pak <map met alle plekken> <uit>  |  masker <plek> <uitmap>
## plek:   <uitmap>/<plek>.bin (alle platen, per jaargetijde) en <plek>.json (dingen en gegevens)
## pak:    <uit>/dal.png + dal.json, dal_herfst.png, dal_winter.png, dal_lente.png, afl2.png + .json, en blad/<atlas>.png; en erbij.json
## masker: waar blad zit op achter, voor en dingen van een plek in de herfst (wit), voor de kleur van de herfst
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Erbij := preload("res://erbij/_bouw.gd")
const Kleur := preload("res://erbij/kleur.gd")
const Palet := preload("res://kern/palet.gd")
const Stempels := preload("res://texturen/stempels.gd")

func _process(_d: float) -> bool: return true

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var t := Time.get_ticks_msec()
	match a[0]:
		"plek": _plek(a[1], a[2])
		"pak": _pak(a[1], a[2])
		"masker": _masker(a[1], a[2])
	Bouw.sluit()
	print("KLAAR in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	quit(0)

# ------------------------------------------------------------------ de plek bouwen

static func _maak(id: String, scr, avond: bool, zonder: Array):
	var p = load("res://plekken/%s/plek.gd" % id).new()
	p.id = id
	p.map = "res://plekken/" + id
	p.avond = avond
	p.zonder_dingen = zonder
	p._eigen_modellen = p._tabel_eigen().merged(scr.tabel() if scr != null else {}, true)
	p._eigen_modellen["leegte"] = func(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	p.bouw()
	for n: String in zonder:                                     # iets vasts dat er dan niet is (vast_<nr>): ook uit de achtergrond
		if n.begins_with("vast_"): p._spullen[int(n.substr(5))] = ["leegte", 0, 0, {"ver": true, "spiegel": false}]
	if Jaar.nu != "" and not Jaar.binnen and Jaar.plek != null and Jaar.plek.has_method("erbij"): Jaar.plek.erbij(p, Jaar.nu)
	return p

static func _zet_jaar(id: String, scr, jaar: String, binnen: bool) -> void:
	Jaar.zet(jaar, "res://plekken/" + id, binnen)
	if scr == null or jaar == "": return
	var c: Dictionary = scr.get_script_constant_map()
	for n in c.get("LEVEND", []): Jaar.levend[n] = true
	for bron in [c.get("REGELS", {}).get("alle", {}), c.get("REGELS", {}).get(jaar, {})]:
		for k in bron:
			if bron[k] is Dictionary and Jaar.regels.has(k): Jaar.regels[k] = Jaar.regels[k].merged(bron[k], true)
			elif bron[k] is Array and Jaar.regels.has(k): Jaar.regels[k] = Jaar.regels[k] + bron[k]
			else: Jaar.regels[k] = bron[k]

## Alle platen van een plek in een jaargetijde.
static func _ronde(id: String, scr, jaar: String) -> Erbij:
	var geg: Dictionary = load("res://plekken/%s/plek.gd" % id).new().gegevens()
	_zet_jaar(id, scr, jaar, geg.get("binnen", false))
	var c: Dictionary = scr.get_script_constant_map()
	var weg: Array = c.get("WEG", [])
	var e := Erbij.new()
	e.jaar = jaar
	e.p = _maak(id, scr, false, weg)
	var beeld: Image = e.p.maak_af()
	var avb = null
	if geg.get("avond", false):
		e.av = _maak(id, scr, true, weg)
		avb = e.av.maak_af()
	scr.bouw(e)
	var lapjes: Array = c.get("LAPJES", [])                        # [[id, [dingen die er dan ook niet zijn], atlas]]; en een voor WEG
	if not weg.is_empty():
		var q = _maak(id, scr, false, [])
		var qa = _maak(id, scr, true, []) if avb != null else null
		e.lapje("lapje_" + id, q.maak_af(), beeld, qa.maak_af() if qa != null else null, avb, "afl2")
	for l: Array in lapjes:
		var q = _maak(id, scr, false, weg + l[1])
		var qa = _maak(id, scr, true, weg + l[1]) if avb != null else null
		e.lapje(l[0], beeld, q.maak_af(), avb, qa.maak_af() if qa != null else null, l[2], l[3] if l.size() > 3 else null)
	return e

static func _plek(id: String, uit: String) -> void:
	var scr = load("res://erbij/%s.gd" % id)
	if scr == null: return
	var alles := {}
	var eerst: Erbij = null
	for jaar: String in ["herfst", "", "winter", "lente"]:
		if eerst != null and (eerst.platen.dal.is_empty() or OS.get_environment("ERBIJ_SNEL") != ""): continue
		var e := _ronde(id, scr, jaar)
		if eerst == null: eerst = e
		for atlas: String in e.platen:
			if atlas == "afl2" and jaar != "herfst": continue
			for n: String in e.platen[atlas]:
				var pl: Art.Plaat = e.platen[atlas][n]
				alles["%s|%s|%s" % [atlas, jaar, n]] = [pl.img.get_width(), pl.img.get_height(), pl.dx, pl.dy, pl.img.get_data()]
	# waar zit blad op deze platen? nog een keer, met een andere kleur blad
	_andere_kleur(true)
	Bouw.sluit()
	var b := _ronde(id, scr, "herfst") if OS.get_environment("ERBIJ_SNEL") == "" else eerst
	for atlas: String in b.platen:
		for n: String in b.platen[atlas]:
			var q: Array = alles["%s|herfst|%s" % [atlas, n]]
			var m: Image = _verschil(Image.create_from_data(q[0], q[1], false, Image.FORMAT_RGBA8, q[4]), b.platen[atlas][n].img)
			if m != null: alles["%s|blad|%s" % [atlas, n]] = [q[0], q[1], q[2], q[3], m.get_data()]
	_andere_kleur(false)
	var geg: Dictionary = scr.gegevens()
	var c: Dictionary = scr.get_script_constant_map()
	var f := FileAccess.open(uit + "/" + id + ".bin", FileAccess.WRITE)
	f.store_var(alles)
	f.close()
	f = FileAccess.open(uit + "/" + id + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"plek": id, "weg": c.get("WEG", []), "dingen": eerst.dingen, "gegevens": geg, "standen": c.get("STANDEN", [])}, " ", false))
	f.close()
	for m in eerst.p.meldingen: if m.begins_with("fout"): print("MELDING " + m)

# ------------------------------------------------------------------ blad-masker

static var _oud := {}
static func _andere_kleur(aan: bool) -> void:
	const RIJ := ["GOUD", "ORANJE", "ROOD", "GEELGROEN", "BLADHOOP"]
	var jaar: Object = load("res://kern/jaargetijde.gd")
	if aan:
		for n: String in RIJ:
			_oud[n] = jaar.get(n)
			jaar.set(n, (jaar.get(n) as Array).map(func(k: Color) -> Color: return Color(k.b, k.g * 0.5, k.r)))
		for n: String in Stempels.tabel():
			if not n.begins_with("blad_"): continue
			var s: Array = Stempels._stempel(n)
			var kl := PackedColorArray()
			for k: Color in s[2]: kl.append(Color(k.b, k.g * 0.5, k.r, k.a))
			Stempels._st[n] = [s[0], s[1], kl]
	else:
		for n: String in RIJ: jaar.set(n, _oud[n])
		for n: String in Stempels._st.keys(): if n.begins_with("blad_"): Stempels._st.erase(n)

static func _verschil(a: Image, b: Image) -> Image:
	if a == null or b == null or a.get_size() != b.get_size(): return null
	a.convert(Image.FORMAT_RGBA8)
	b.convert(Image.FORMAT_RGBA8)
	var da := a.get_data()
	var db := b.get_data()
	if da == db: return null
	var m := Image.create_empty(a.get_width(), a.get_height(), false, Image.FORMAT_RGBA8)
	for i in range(0, da.size(), 4):
		if da[i + 3] > 127 and (da[i] != db[i] or da[i + 1] != db[i + 1] or da[i + 2] != db[i + 2]):
			@warning_ignore("integer_division")
			m.set_pixel(i / 4 % a.get_width(), i / 4 / a.get_width(), Color.WHITE)
	return m

static func _masker(id: String, uit: String) -> void:
	var scr = load("res://plekken/%s/plek.gd" % id)
	var geg: Dictionary = scr.new().gegevens()
	var ronde := func(jaar: String) -> Array:
		_zet_jaar(id, null, jaar, geg.get("binnen", false))
		var p = _maak(id, null, false, [])
		var av = _maak(id, null, true, []) if geg.get("avond", false) else null
		return [p, p.maak_af(), p._voor, av]
	var z: Array = ronde.call("")
	z[0].naar_voren(geg.get("vloer", []), z[3])
	var a: Array = ronde.call("herfst")
	var pa: Dictionary = a[0].platen_als(z[0], geg.get("vloer", []), a[3])
	_andere_kleur(true)
	Bouw.sluit()
	var b: Array = ronde.call("herfst")
	var pb: Dictionary = b[0].platen_als(z[0], geg.get("vloer", []), b[3])
	_andere_kleur(false)
	var vel := {"achter": _verschil(a[1], b[1]), "voor": _verschil(a[2], b[2])}
	if not pa.is_empty(): vel["dingen"] = _verschil(Teken.atlas(pa)[0], Teken.atlas(pb)[0])
	for n: String in vel: if vel[n] != null: Teken.bewaar(vel[n], "%s/%s.png" % [uit, n])

# ------------------------------------------------------------------ samen in de atlassen

static func _pak(map: String, uit: String) -> void:
	var vak := {"dal": {}, "afl2": {}}          # atlas -> naam -> jaar -> plaat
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
	DirAccess.make_dir_recursive_absolute(uit + "/blad")
	for atlas: String in vak:
		if vak[atlas].is_empty(): continue
		for naam: String in vak[atlas]:                       # in elk jaargetijde dezelfde rechthoek
			var per: Dictionary = vak[atlas][naam]
			var r := Rect2i()
			for j: String in per:
				var pl: Art.Plaat = per[j]
				var q := Rect2i(Vector2i(pl.dx, pl.dy), pl.img.get_size())
				r = q if r.size == Vector2i.ZERO else r.merge(q)
			for j: String in per:
				var pl: Art.Plaat = per[j]
				var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
				img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
				per[j] = Art.Plaat.new(img, r.position.x, r.position.y)
		for j: String in ["", "herfst", "winter", "lente", "blad"]:
			if atlas == "afl2" and not j in ["herfst", "blad"]: continue
			var platen := {}
			for naam: String in vak[atlas]:
				var per: Dictionary = vak[atlas][naam]
				var pl: Art.Plaat = per.get(j)
				if pl == null and j == "blad":
					var h: Art.Plaat = per.get("herfst", per.values()[0])
					pl = Art.Plaat.new(Image.create_empty(h.img.get_width(), h.img.get_height(), false, Image.FORMAT_RGBA8), h.dx, h.dy)
				platen[naam] = pl if pl != null else per.get("", per.get("herfst"))
			var vel := Teken.atlas(platen)
			var naam := atlas + ("_" + j if atlas == "dal" and j != "" else "")
			Teken.bewaar(vel[0], uit + ("/blad/%s.png" % atlas if j == "blad" else "/%s.png" % naam))
			if j == "" or (atlas == "afl2" and j == "herfst"): _schrijf(uit + "/%s.json" % atlas, vel[1])
	var kl := {"licht": Kleur.LICHT, "donker": Kleur.DONKER, "rij": {}}
	for n: String in Kleur.RIJ: kl.rij[n] = Kleur.RIJ[n].map(func(k: Color) -> String: return "#" + k.to_html(false).to_upper())
	var g := FileAccess.open(uit + "/blad/kleuren.json", FileAccess.WRITE)
	g.store_string(JSON.stringify(kl, " ", false) + "\n")
	g.close()
	var f := FileAccess.open(uit + "/alles.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(alles, " ", false))

static func _schrijf(pad: String, platen: Dictionary) -> void:
	var r := PackedStringArray()
	for n: String in platen: r.append("  " + JSON.stringify(n) + ":" + JSON.stringify(platen[n], "", false))
	var f := FileAccess.open(pad, FileAccess.WRITE)
	f.store_string("{\n \"platen\":{\n" + ",\n".join(r) + "\n }\n}\n")
	f.close()
