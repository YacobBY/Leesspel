# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt een onderdeel. Aangeroepen door bak.sh:  godot --headless --script res://kern/bak.gd -- <onderdeel> <uitmap>
## Een onderdeel is een plek (plekken/<id>/plek.gd), of een bestand onderdelen/<naam>.gd met `static func bak(uit: String)`.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var t := Time.get_ticks_msec()
	if a.size() < 2: push_error("gebruik: -- <onderdeel> <uitmap>")
	elif a[0] in ["dier", "portret"]: load("res://kern/dier_bak.gd").bak(a[0], a[2], a[1])
	elif FileAccess.file_exists("res://onderdelen/%s.gd" % a[0]): load("res://onderdelen/%s.gd" % a[0]).bak(a[1])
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
		_schrijf(uit + "/dingen.json", {"platen": at[1]})
	var j := {"id": id, "naam": geg.get("naam", id), "gebied": geg.get("gebied", ""), "binnen": geg.get("binnen", false),
		"maat": [p.b, p.h], "oorsprong": [p.o.x, p.o.y], "geluid": geg.get("geluid", ""), "vloer": geg.get("vloer", []),
		"staan": geg.get("staan", {}), "uitgangen": geg.get("uitgangen", []), "blok": _blokken(p.blok, geg.get("vloer", [])),
		"dingen": p.dingen, "grapjes": geg.get("grapjes", []), "verstop": geg.get("verstop", [])}
	if av != null:
		var li := []
		for l in av.lichtjes: li.append([l[0].x, l[0].y, l[1]] + ([] if l[2] == Bouw.Palet.LICHT_D else ["#" + (l[2] as Color).to_html(false)]))
		j["avond"] = {"tint": [Bouw.AVONDTINT.x, Bouw.AVONDTINT.y, Bouw.AVONDTINT.z], "lichtjes": li}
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
