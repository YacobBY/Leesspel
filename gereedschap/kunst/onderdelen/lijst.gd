# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## LIJST.md en de vellen lijst/texturen.png, lijst/voorwerpen-<groep>.png: alles wat gedeeld is, met naam en plaatje.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const PAPIER := Color("#FFF7EC")

static func bak(uit: String) -> void:
	DirAccess.make_dir_recursive_absolute(uit + "/lijst")
	var md := "# Gedeelde texturen en voorwerpen\n\nGemaakt door `bak.sh lijst`; niet met de hand bijwerken. Plaatjes staan in `lijst/`.\n\n## Texturen\n\nVel: `lijst/texturen.png`. Schrijf `naam` of `naam/soort`.\n\n"
	var vakken: Array = []
	for f in _namen("res://texturen"):
		if f == "stempels": continue
		var s = load("res://texturen/%s.gd" % f)
		var soorten := PackedStringArray()
		for q in s.SOORTEN:
			var n: String = f if q == "" else f + "/" + q
			soorten.append("`%s`" % n)
			vakken.append([n, _proef(n, s.GEBRUIK)])
		md += "- %s (%s): %s\n" % [", ".join(soorten), s.GEBRUIK, s.WAT]
	_vel(vakken, uit + "/lijst/texturen.png", 1)
	vakken = []
	var st: Dictionary = load("res://texturen/stempels.gd").tabel()
	for n in st: vakken.append([n, Teken.vel(st[n]).img])
	_vel(vakken, uit + "/lijst/stempels.png", 2)
	md += "\n## Stempels voor strooi()\n\nVel: `lijst/stempels.png`. `%s`\n" % "`, `".join(PackedStringArray(st.keys()))
	md += "\n## Voorwerpen\n\nPer groep een vel `lijst/voorwerpen-<groep>.png`. Maat = voxels x (rechtsonder) x hoog x z (linksonder); een dier is ongeveer 22 lang, 12 breed en 19 hoog.\n"
	for groep in Art.groepen():
		vakken = []
		md += "\n**%s**: " % groep
		var r := PackedStringArray()
		var scr = load("res://voorwerpen/%s.gd" % groep)
		var t: Dictionary = scr.tabel()
		for n in t:
			var v: Array = t[n].call({})
			if v.is_empty(): continue
			var om := Art.omvang(v)
			r.append("`%s` %dx%dx%d" % [n, om[1] - om[0] + 1, om[3] - om[2] + 1, om[5] - om[4] + 1])
			vakken.append([n, Art.bak(v).img])
		md += ", ".join(r) + "\n"
		_vel(vakken, uit + "/lijst/voorwerpen-%s.png" % groep, 1)
	vakken = []
	md += "\n## Vondsten: wat je kunt oppakken\n\nVel: `lijst/tas.png` (het tasplaatje; in de wereld ligt het model met dezelfde naam uit de groep vondst). Zie LEESMIJ.md.\n\n"
	var tas = load("res://tas/tas.gd")
	var w := PackedStringArray()
	for n: String in tas.VONDSTEN:
		w.append("`%s` %s" % [n, tas.VONDSTEN[n]])
		vakken.append([n, tas.beeld(n)])
	md += ", ".join(w) + "\n"
	_vel(vakken, uit + "/lijst/tas.png", 1)
	var f := FileAccess.open(uit + "/LIJST.md", FileAccess.WRITE)
	f.store_string(md)
	f.close()

static func _namen(map: String) -> Array:
	var uit: Array = []
	for f in DirAccess.get_files_at(map):
		if f.ends_with(".gd"): uit.append(f.get_basename())
	uit.sort()
	return uit

static func _proef(naam: String, gebruik: String) -> Image:
	var p := Bouw.new()
	p.maat(96, 64, Vector2i(48, 0))
	if gebruik == "verte":
		p.lucht("dag", 64)
		p.verte(naam, 64, 40)
		return p._naar_image()
	if "muur" in gebruik and (gebruik == "muur" or naam.ends_with("wand") or naam.ends_with("wit") or naam in ["steen/blok", "steen/mos", "rots", "rots/grot"]):
		p.maat(96, 64, Vector2i(30, 60))
		p.kamer(naam, naam, {"hoog": 200})
		return p.maak_af()
	p.maat(96, 64, Vector2i(48, -6))
	p.grond(naam)
	return p.maak_af()

static func _vel(vakken: Array, pad: String, m: int) -> void:
	var x := 4
	var y := 4
	var rij := 0
	var plek: Array = []
	for v in vakken:
		var g: Vector2i = v[1].get_size() * m
		var br := maxi(g.x, v[0].length() * 4) + 6
		if x + br > 760:
			x = 4
			y += rij + 12
			rij = 0
		plek.append(Vector2i(x, y))
		x += br
		rij = maxi(rij, g.y)
	var img := Image.create_empty(764, y + rij + 14, false, Image.FORMAT_RGBA8)
	img.fill(PAPIER)
	for i in vakken.size():
		var q: Image = vakken[i][1].duplicate()
		q.convert(Image.FORMAT_RGBA8)
		if m > 1: q.resize(q.get_width() * m, q.get_height() * m, Image.INTERPOLATE_NEAREST)
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), plek[i])
		Teken.schrijf(img, vakken[i][0], plek[i].x, plek[i].y + q.get_height() + 3)
	Teken.bewaar(img, pad)
