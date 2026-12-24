# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt een onderdeel. Aangeroepen door bak.sh:  godot --headless --script res://kern/bak.gd -- <onderdeel> <uitmap>
## Een onderdeel is een plek (plekken/<id>/plek.gd), of een bestand onderdelen/<naam>.gd met `static func bak(uit: String)`.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const Jaar := preload("res://kern/jaargetijde.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var t := Time.get_ticks_msec()
	if a.size() < 2: push_error("gebruik: -- <onderdeel> <uitmap>")
	elif a[0] in ["dier", "portret"]: load("res://kern/dier_bak.gd").bak(a[0], a[2], a[1])
	elif FileAccess.file_exists("res://onderdelen/%s.gd" % a[0]): load("res://onderdelen/%s.gd" % a[0]).bak(a[1])
	elif a[0] == "jaar": jaar(a[2], a[1])
	else: plek(a[0], a[1])
	Bouw.sluit()
	print("KLAAR in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	quit(0)

## Vangnet: is _initialize door een fout gestopt, dan stopt Godot hier toch (anders wacht bak.sh tot de tijdslimiet).
func _process(_d: float) -> bool: return true

static func plek(id: String, uit: String) -> void:
	var map := "res://plekken/" + id if id != "sjabloon" else "res://sjabloon"
	var scr = load(map + "/plek.gd")
	if scr == null: return
	var p = scr.new()
	p.id = id
	p.map = map
	var geg: Dictionary = p.gegevens()
	p.bouw()
	if p._kl.is_empty():
		push_error("Plek: bouw() moet beginnen met maat()")
		return
	var achter: Image = p.maak_af()
	Teken.bewaar(achter, uit + "/achter.png")
	if p._voor != null: Teken.bewaar(p._voor, uit + "/voor.png")
	var av = null
	if geg.get("avond", false):
		av = scr.new()
		av.id = id
		av.map = map
		av.avond = true
		av.bouw()
		Teken.bewaar(av.maak_af(), uit + "/avond.png")
	p.naar_voren(geg.get("vloer", []), av)
	if not p.platen.is_empty():
		var at := Teken.atlas(p.platen)
		Teken.bewaar(at[0], uit + "/dingen.png")
		_schrijf(uit + "/dingen.json", {"platen": p.met_aliassen(at[1])})
	var j := {"id": id, "naam": geg.get("naam", id), "gebied": geg.get("gebied", ""), "binnen": geg.get("binnen", false),
		"maat": [p.b, p.h], "oorsprong": [p.o.x, p.o.y], "geluid": geg.get("geluid", ""), "vloer": geg.get("vloer", []),
		"staan": geg.get("staan", {}), "uitgangen": geg.get("uitgangen", []), "blok": _blokken(p.blok, geg.get("vloer", [])),
		"dingen": p.dingen, "grapjes": geg.get("grapjes", []), "verstop": geg.get("verstop", [])}
	if geg.has("bij"): j["bij"] = geg.bij                               # {staplek: [x, z]}: waar het kind staat als het praat met wie daar staat (achter een tafel)
	if geg.has("galm"): j["galm"] = geg.galm                             # hier klinkt alles nog eens na (kern/geluid.gd): onder in een put
	if geg.has("vast"): j["vast"] = geg.vast                             # hier loopt niemand: je zit in je bed (schermen/wereld)
	for d: Dictionary in p.dingen: if geg.get("mond", {}).has(d["id"]): d["mond"] = geg.mond[d["id"]]      # {ding: [x, y, breed, hoog]}: waar er iemand uit praat, als dat maar een stukje van het ding is
	if geg.has("eigen_zit"): j["eigen_zit"] = geg.eigen_zit             # staplekken die dicht bij een andere mogen liggen (kern/keur.mjs)
	if av != null:
		var li := []
		for l in av.lichtjes: li.append([l[0].x, l[0].y, l[1]] + ([] if l[2] == Bouw.Palet.LICHT_D else ["#" + (l[2] as Color).to_html(false)]))
		j["avond"] = {"tint": [snappedf(av.tint.x, 0.01), snappedf(av.tint.y, 0.01), snappedf(av.tint.z, 0.01)], "lichtjes": li}
	_schrijf(uit + "/plek.json", j)
	# staat de loopvloer overal op hoogte 0, en niet in het water?
	var scheef := []
	var nat := []
	var dek: bool = geg.get("vloer_op_water", false)
	if j.vloer.size() > 2:
		var g = p.veelhoek(j.vloer)
		for x in range(floori(g.kader.position.x), ceili(g.kader.end.x), 2):
			for z in range(floori(g.kader.position.y), ceili(g.kader.end.y), 2):
				if g.af(x, z) > -1.0: continue
				if p.is_water(x, z): nat.append([x, z])
				elif p.hoogte(x, z) > 0 or (p.hoogte(x, z) < 0 and not dek): scheef.append([x, z])
	if not scheef.is_empty(): p.meldingen.append("let op: de loopvloer is op %d plekken niet vlak, zoals %s" % [scheef.size(), scheef.slice(0, 4)])
	if not nat.is_empty() and not dek: p.meldingen.append("let op: de loopvloer ligt op %d plekken in het water, zoals %s (brug of steiger? zet vloer_op_water in gegevens())" % [nat.size(), nat.slice(0, 4)])
	for m in p.meldingen: print("MELDING " + m)

## Een plek in herfst, winter en lente: uit/<jaargetijde>/<bestand>.png, alleen wat van de zomer verschilt, plus uit/uit.json met wat er dan niet is.
## Eerst komt de zomer: die geeft de namen en de rechthoeken in de atlas.
static func jaar(id: String, uit: String) -> void:
	if id in ["titel", "kaart"]:
		_jaar_los(id, uit)
		return
	var map := "res://plekken/" + id if id != "sjabloon" else "res://sjabloon"
	var scr = load(map + "/plek.gd")
	if scr == null: return
	var geg: Dictionary = scr.new().gegevens()
	var maak := func(av: bool):
		var p = scr.new()
		p.id = id
		p.map = map
		p.avond = av
		p.bouw()
		if Jaar.nu != "" and not Jaar.binnen and Jaar.plek != null and Jaar.plek.has_method("erbij"):
			var n: int = p._spullen.size()
			Jaar.plek.erbij(p, Jaar.nu)
			if not av: _in_de_weg(p, n, geg.get("vloer", []))
		return p
	var teken := func(p, av) -> Dictionary:
		var r := {"achter": p.maak_af(), "voor": p._voor.duplicate() if p._voor != null else null}
		if av != null: r["avond"] = av.maak_af()
		return r
	Jaar.zet("", map)
	var z = maak.call(false)
	var zav = maak.call(true) if geg.get("avond", false) else null
	var zomer: Dictionary = teken.call(z, zav)
	z.naar_voren(geg.get("vloer", []), zav)
	var vel: Array = Teken.atlas(z.platen) if not z.platen.is_empty() else [null, {}]
	zomer["dingen"] = vel[0]
	_schrijf(uit + "/zomer.json", {"platen": z.met_aliassen(vel[1])})                 # de rechthoeken waar dit op past; keur.sh jaar vergelijkt ze met die in het spel
	var weg := {}
	for j: String in Jaar.ALLE:
		Jaar.zet(j, map, geg.get("binnen", false))
		DirAccess.make_dir_recursive_absolute(uit + "/" + j)
		if Jaar.regels.get("gelijk", false): continue                     # dit jaargetijde is de gewone plek
		if Jaar.regels.has("uit"):
			weg[j] = Jaar.regels.uit
			for d in weg[j]: if not z.dingen.any(func(q): return q.id == d): z.meldingen.append("fout: jaargetijden.gd: ding '%s' (uit in %s) bestaat niet" % [d, j])
		var p = maak.call(false)
		var av = maak.call(true) if zav != null else null
		var nu: Dictionary = teken.call(p, av)
		if zomer.dingen != null: nu["dingen"] = Teken.atlas(p.platen_als(z, geg.get("vloer", []), av))[0]
		for f: String in nu:
			if nu[f] == null or (zomer.get(f) != null and nu[f].get_data() == zomer[f].get_data()): continue
			Teken.bewaar(nu[f], "%s/%s/%s.png" % [uit, j, f])
		for m in p.meldingen: print("MELDING %s: %s" % [j, m])
	Jaar.zet("", "")
	for m in z.meldingen: print("MELDING " + m)
	_schrijf(uit + "/uit.json", weg)

## Wat erbij() neerzet zit in de achtergrond: een dier dat erachter loopt komt er toch overheen. Zet het dus naast de loopvloer of tegen iets aan.
static func _in_de_weg(p, van: int, vloer: Array) -> void:
	if vloer.size() < 3: return
	var g = p.veelhoek(vloer)
	for s in p._spullen.slice(van):
		if s[0] in ["bladerhoop", "bloemkrans", "sneeuwhoop"] or g.af(s[1], s[2]) > -3.0: continue
		if p.blok.any(func(r): return s[1] > r[0] - 7 and s[1] < r[2] + 7 and s[2] > r[1] - 7 and s[2] < r[3] + 7): continue
		p.meldingen.append("let op: %s uit erbij() staat op de loopvloer (pixel %s); zet het aan de rand" % [s[0], p.pixel(s[1], s[2])])

## De titel (dal, heuvel, nacht, wat er beweegt en wat er van de film op de heuvel staat) en de kaart van het dal.
static func _jaar_los(id: String, uit: String) -> void:
	var z = null
	for j: String in [""] + Jaar.ALLE:
		Jaar.zet(j, "res://titel" if id == "titel" else "")
		var map := uit + "/" + j
		if j != "": DirAccess.make_dir_recursive_absolute(map)
		if id == "kaart":
			if j == "": continue
			load("res://onderdelen/kaart.gd").bak(map)
			DirAccess.rename_absolute(map + "/kaart.json", uit + "/zomer.json")              # die is gelijk aan die van de zomer
			continue
		var maak := func(pad: String, av := false):
			var p = load(pad).new()
			p.id = "titel"
			p.map = "res://titel"
			p.avond = av
			p.bouw()
			if j != "": Jaar.plek.erbij(p, j)
			return p
		var dal = maak.call("res://titel/dal.gd")
		var beeld: Image = dal.maak_af()
		if j == "":
			z = dal
			_schrijf(uit + "/zomer.json", {"platen": Teken.atlas(dal.platen)[1]})
			continue
		Teken.bewaar(beeld, map + "/dal.png")
		Teken.bewaar(maak.call("res://titel/dal.gd", true).maak_af(), map + "/nacht.png")
		Teken.bewaar(maak.call("res://titel/heuvel.gd").maak_af(), map + "/heuvel.png")
		Teken.bewaar(Teken.atlas(dal.platen_als(z, []))[0], map + "/dingen.png")
		var film: Dictionary = load("res://titel/film.gd").platen()
		for n: String in film: film[n] = Art.Plaat.new(load("res://kern/jaarmodel.gd").plaat(n, film[n].img), film[n].dx, film[n].dy)
		Teken.bewaar(Teken.atlas(film, 256)[0], map + "/film.png")
	Jaar.zet("", "")
	_schrijf(uit + "/uit.json", {})

## Alleen wat de loopvloer raakt; de rest is voor het spel niet nodig.
static func _blokken(lijst: Array, vloer: Array) -> Array:
	var uit := []
	if vloer.size() < 3: return lijst
	var v := PackedVector2Array()
	for q in vloer: v.append(Vector2(q[0], q[1]))
	for r in lijst:
		var k := PackedVector2Array([Vector2(r[0], r[1]), Vector2(r[2], r[1]), Vector2(r[2], r[3]), Vector2(r[0], r[3])])
		if not Geometry2D.intersect_polygons(v, k).is_empty(): uit.append(r)
	return uit

static func _schrijf(pad: String, d: Dictionary) -> void:
	# een sleutel per regel, de lijsten met dingen een ding per regel: klein en toch leesbaar in git
	var s := "{\n"
	var n := 0
	for k in d:
		n += 1
		var w = d[k]
		var t := ""
		if w is Array and w.size() > 0 and w[0] is Dictionary:
			var r := PackedStringArray()
			for q in w: r.append("  " + JSON.stringify(q, "", false))
			t = "[\n" + ",\n".join(r) + "\n ]"
		elif w is Dictionary and w.size() > 0 and w.values()[0] is Dictionary:
			var r := PackedStringArray()
			for q in w: r.append("  " + JSON.stringify(q) + ":" + JSON.stringify(w[q], "", false))
			t = "{\n" + ",\n".join(r) + "\n }"
		else: t = JSON.stringify(w, "", false)
		s += " " + JSON.stringify(k) + ":" + t + ("," if n < d.size() else "") + "\n"
	var f := FileAccess.open(pad, FileAccess.WRITE)
	f.store_string(s + "}\n")
	f.close()
