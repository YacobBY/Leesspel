# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Maakt het kijkvel van een plek. Aangeroepen door keur.sh:  -- <map van de plek> <uit.png>
## Links boven: leeg op telefoonmaat, dan met twee dieren en een maatje (meer staan er in het spel nooit), dan met vloer, tikvlakken en verstopplekken, dan de avond; daaronder elk
## grapje op een rij: het beeld waarmee het ding stil staat, dan de stappen van `doet`, en op een eigen rij die van `derde` (elke derde tik), met wat het maatje zegt.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Gasten := preload("res://kern/gasten.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const PAPIER := Color("#FFF7EC")
const DIEREN := ["konijn", "kangoeroe", "gans", "hond", "poes"]      ## wie er tegenover de vos staat, per plek een ander
const MAATJE := "muis"

var j := {}
var platen := {}
var vel: Image
var dieren := {}
var avondlicht: Bouw              ## alleen om te kleuren zoals plekbouw.gd dat doet

func _process(_d: float) -> bool: return true

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	_maak(a[0], a[1])
	Art.sluit()
	print("KLAAR")
	quit(0)

func _laad(pad: String) -> Image:
	if not FileAccess.file_exists(pad): return null
	var i := Image.new()
	i.load_png_from_buffer(FileAccess.get_file_as_bytes(pad))
	i.convert(Image.FORMAT_RGBA8)
	return i

func pixel(x: float, z: float, y: float) -> Vector2i:
	return Vector2i(roundi(j.oorsprong[0] + (x - z) * 2.0), roundi(j.oorsprong[1] + x + z - y * 2.0))

func _maak(map: String, uit: String) -> void:
	j = JSON.parse_string(FileAccess.get_file_as_string(map + "/plek.json"))
	vel = _laad(map + "/dingen.png")
	if vel != null: platen = JSON.parse_string(FileAccess.get_file_as_string(map + "/dingen.json")).platen
	var achter := _laad(map + "/achter.png")
	var voor := _laad(map + "/voor.png")
	var avond := _laad(map + "/avond.png")
	_bedekt(voor, uit.get_basename() + ".txt")
	var beelden: Array = [["leeg", _plek(achter, voor, false)], ["met dieren", _plek(achter, voor, true)], ["vloer, tikvlakken, verstop", _kijk(_plek(achter, voor, false))]]
	if avond != null: beelden.append(["avond", _plek(avond, voor, true, true)])
	# grapjes: elk een rij beeldjes
	var rijen: Array = []
	for g in j.grapjes:
		rijen.append(["%s   %s" % [g.id, g.get("zin", "")], _grap(g, "doet")])
		if g.has("derde"): rijen.append(["%s, elke derde tik   %s" % [g.id, g.get("derde_zin", "")], _grap(g, "derde")])
	var b: int = j.maat[0]
	var h: int = j.maat[1]
	const M := 2
	var breed := 8 + beelden.size() * (b * M + 8)
	for r in rijen:
		var lang := 8
		for q: Image in r[1]: lang += q.get_width() * M + 8
		breed = maxi(breed, lang)
	var hoog := 24 + h * M + 14
	var y := hoog
	for r in rijen: hoog += _hoogte(r[1]) * M + 22
	var img := Image.create_empty(breed, hoog, false, Image.FORMAT_RGBA8)
	img.fill(PAPIER)
	Teken.schrijf(img, "%s: %s" % [j.id, j.naam], 8, 4, Color("#4A3F47"), 2)
	for i in beelden.size():
		var q: Image = beelden[i][1]
		q.resize(b * M, h * M, Image.INTERPOLATE_NEAREST)
		img.blit_rect(q, Rect2i(0, 0, b * M, h * M), Vector2i(8 + i * (b * M + 8), 26))
		Teken.schrijf(img, beelden[i][0], 8 + i * (b * M + 8) + (160 if i == 0 else 0), 16)
	for r in rijen:
		Teken.schrijf(img, r[0], 8, y + 4, Color("#4A3F47"), 2)
		var x := 8
		for q: Image in r[1]:
			var k: Image = q.duplicate()
			k.resize(q.get_width() * M, q.get_height() * M, Image.INTERPOLATE_NEAREST)
			img.blend_rect(k, Rect2i(Vector2i.ZERO, k.get_size()), Vector2i(x, y + 18))
			x += k.get_width() + 8
		y += _hoogte(r[1]) * M + 22
	img.save_png(uit)
	# en los op telefoonmaat: toneel 360 x 480 css px op 1080 breed = factor 4
	var t: Image = _plek(achter, voor, true)
	t.resize(b * 4, h * 4, Image.INTERPOLATE_NEAREST)
	t.save_png(uit.get_basename() + "-telefoon.png")

func _hoogte(l: Array) -> int:
	var h := 8
	for q: Image in l: h = maxi(h, q.get_height())
	return h

func _dier(soort: String, houding: String, rot: int) -> Art.Plaat:
	var sl := "%s/%s/%d" % [soort, houding, rot]
	if not dieren.has(sl): dieren[sl] = Gasten.plaat(soort, houding, rot)
	return dieren[sl]

## Wie er op het vel staan: hoogstens twee dieren (de speler, en iemand op de staplek die het verst van hem af ligt) en een maatje.
func _bezetting() -> Array:
	var namen: Array = j.staan.keys()
	var los := namen.filter(func(n): return n != "maatje")
	var afstand := func(a: String, b: String) -> float: return Vector2(j.staan[a][0], j.staan[a][1]).distance_to(Vector2(j.staan[b][0], j.staan[b][1]))
	los.sort_custom(func(a, b): return afstand.call(a, "speler") > afstand.call(b, "speler") if j.staan.has("speler") else a < b)
	var paar := ["speler", los[0]] if j.staan.has("speler") and los.size() > 1 else los.slice(0, 2)
	var over := namen.filter(func(n): return not n in paar)
	var uit := []
	if paar.size() > 0: uit.append([paar[0], "vos"])
	if paar.size() > 1: uit.append([paar[1], DIEREN[(str(j.id).unicode_at(0) + str(j.id).length()) % DIEREN.size()]])
	if "maatje" in over: uit.append(["maatje", MAATJE])
	elif not over.is_empty():
		over.sort_custom(func(a, b): return minf(afstand.call(a, paar[0]), afstand.call(a, paar[1])) > minf(afstand.call(b, paar[0]), afstand.call(b, paar[1])))
		uit.append([over[0], MAATJE])
	return uit

## Hoeveel er van een dier op elke staplek te zien is: "bedekt <staplek> <deel> <door wat het meest>" en "buiten <staplek> <deel>".
func _bedekt(voor: Image, uit: String) -> void:
	var r := PackedStringArray()
	for n: String in j.staan:
		var s: Array = j.staan[n]
		var p := _dier(MAATJE if n == "maatje" else "hond", "rust", int(s[2]))
		var hoek := pixel(s[0], s[1], 0) + Vector2i(p.dx, p.dy)
		var vol := 0
		var dicht := 0
		var weg := 0
		var door := {}
		var lagen: Array = []
		for d in j.dingen:
			if d.ver or d.x + d.z + d.d <= s[0] + s[1]: continue
			var q := _los(d.beeld[0])
			if not q.is_empty(): lagen.append([d.id, q[0], pixel(d.x, d.z, d.y) + q[1]])
		if voor != null: lagen.append(["voor.png", voor, Vector2i.ZERO])
		for y in p.img.get_height():
			for x in p.img.get_width():
				if p.img.get_pixel(x, y).a == 0.0: continue
				vol += 1
				var v := hoek + Vector2i(x, y)
				if v.x < 0 or v.y < 0 or v.x >= j.maat[0] or v.y >= j.maat[1]:
					weg += 1
					continue
				for l in lagen:
					var t: Vector2i = v - l[2]
					if t.x < 0 or t.y < 0 or t.x >= l[1].get_width() or t.y >= l[1].get_height() or l[1].get_pixel(t.x, t.y).a < 0.5: continue
					dicht += 1
					door[l[0]] = door.get(l[0], 0) + 1
					break
		var wie := "-"
		for d in door:
			if wie == "-" or door[d] > door[wie]: wie = d
		r.append("bedekt %s %.3f %s" % [n, float(dicht) / vol, wie])
		r.append("buiten %s %.3f -" % [n, float(weg) / vol])
	var f := FileAccess.open(uit, FileAccess.WRITE)
	f.store_string("\n".join(r) + "\n")
	f.close()

func _los(naam: String) -> Array:
	if not platen.has(naam): return []
	var p: Dictionary = platen[naam]
	return [vel.get_region(Rect2i(p.x, p.y, p.b, p.h)), Vector2i(p.dx, p.dy)]

func _plek(achter: Image, voor: Image, met: bool, avond := false) -> Image:
	var img: Image = achter.duplicate()
	var lijst: Array = []
	for d in j.dingen:
		var q := _los(d.avond if avond and d.has("avond") else d.beeld[0])
		if not q.is_empty() and avond and not d.has("avond"): q[0] = _tint(q[0], pixel(d.x, d.z, d.y) + q[1])
		if not q.is_empty(): lijst.append([-1e6 + lijst.size() if d.ver else d.x + d.z + d.d, q[0], pixel(d.x, d.z, d.y) + q[1]])
	if met:
		for w in _bezetting():
			var s: Array = j.staan[w[0]]
			var p := _dier(w[1], "rust", int(s[2]))
			var v := pixel(s[0], s[1], 0)
			var sch := Image.create_empty(24, 12, false, Image.FORMAT_RGBA8)
			for y in 12:
				for x in 24:
					if Vector2((x - 11.5) / 10.0, (y - 5.5) / 5.0).length() < 1.0: sch.set_pixel(x, y, Color(0.29, 0.25, 0.38, 0.22))
			lijst.append([s[0] + s[1] - 0.1, sch, v - Vector2i(12, 6)])
			var di: Image = p.img.duplicate()
			if avond: di = _tint(di, v + Vector2i(p.dx, p.dy))
			lijst.append([s[0] + s[1], di, v + Vector2i(p.dx, p.dy)])
	lijst.sort_custom(func(a, b): return a[0] < b[0])
	for l in lijst:
		var q: Image = l[1]
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), l[2])
	if voor != null:
		var q: Image = voor.duplicate()
		if avond: q = _tint(q, Vector2i.ZERO)
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i.ZERO)
	return img

## Een los plaatje in het avondlicht, met zijn linkerbovenhoek op `hoek`; lampen in de buurt schijnen erop. Zo doet het spel het ook.
func _tint(q: Image, hoek: Vector2i) -> Image:
	if avondlicht == null:
		avondlicht = Bouw.new()
		avondlicht.tint = Vector3(j.avond.tint[0], j.avond.tint[1], j.avond.tint[2])
		for l in j.avond.lichtjes: avondlicht.lichtjes.append([Vector2i(l[0], l[1]), l[2], Color(l[3]) if l.size() > 3 else Bouw.Palet.LICHT_D])
	return avondlicht.uitsnede(Art.Plaat.new(q, 0, 0), hoek).img

func _lijn(img: Image, a: Vector2, b: Vector2, k: Color) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n).round()
		if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height(): img.set_pixel(int(p.x), int(p.y), k)

func _vak(img: Image, r: Rect2, k: Color) -> void:
	_lijn(img, r.position, Vector2(r.end.x, r.position.y), k)
	_lijn(img, Vector2(r.end.x, r.position.y), r.end, k)
	_lijn(img, r.end, Vector2(r.position.x, r.end.y), k)
	_lijn(img, Vector2(r.position.x, r.end.y), r.position, k)

func _kijk(img: Image) -> Image:
	var v := PackedVector2Array()
	for q in j.vloer: v.append(Vector2(pixel(q[0], q[1], 0)))
	for y in img.get_height():
		for x in img.get_width():
			if v.size() > 2 and Geometry2D.is_point_in_polygon(Vector2(x, y), v): img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color("#FFE45C"), 0.45))
	for r in j.blok:
		var h := [pixel(r[0], r[1], 0), pixel(r[2], r[1], 0), pixel(r[2], r[3], 0), pixel(r[0], r[3], 0)]
		for i in 4: _lijn(img, h[i], h[(i + 1) % 4], Color("#8A3FBF"))
	for u in j.uitgangen:
		var r := Rect2(u.vlak[0], u.vlak[1], u.vlak[2] - 1, u.vlak[3] - 1)
		_vak(img, r, Color("#2F6FE0"))
		Teken.schrijf(img, "UIT " + str(u.id), int(r.position.x) + 2, int(r.position.y) + 2, Color("#1B3F8F"))
		var p := pixel(u.loop[0], u.loop[1], 0)
		img.fill_rect(Rect2i(p - Vector2i(2, 2), Vector2i(5, 5)), Color("#2F6FE0"))
	for g in j.grapjes:
		var r := grapvlak(g)
		if r.size == Vector2.ZERO: continue
		_vak(img, r, Color("#E0407A"))
		Teken.schrijf(img, str(g.id), int(r.position.x) + 2, int(r.position.y) + 2, Color("#8F1B45"))
	for s in j.staan:
		var p := pixel(j.staan[s][0], j.staan[s][1], 0)
		img.fill_rect(Rect2i(p - Vector2i(2, 2), Vector2i(4, 4)), Color("#23A05A"))
		Teken.schrijf(img, str(s), p.x + 4, p.y - 2, Color("#14613A"))
	for s in j.verstop:
		var p := pixel(s.x, s.z, s.get("y", 0))
		for i in range(-3, 4):
			img.set_pixel(clampi(p.x + i, 0, img.get_width() - 1), clampi(p.y + i, 0, img.get_height() - 1), Color("#D04010"))
			img.set_pixel(clampi(p.x + i, 0, img.get_width() - 1), clampi(p.y - i, 0, img.get_height() - 1), Color("#D04010"))
	return img

func grapvlak(g: Dictionary) -> Rect2:
	if g.has("vlak"): return Rect2(g.vlak[0], g.vlak[1], g.vlak[2] - 1, g.vlak[3] - 1)
	for d in j.dingen:
		if d.id == g.get("ding"):
			var p = platen.get(d.beeld[0])
			if p: return Rect2(Vector2(pixel(d.x, d.z, d.y)) + Vector2(p.dx, p.dy), Vector2(p.b, p.h))
	return Rect2()

func _grap(g: Dictionary, deel: String) -> Array:
	var uit: Array = []
	# alle beeldjes op hetzelfde voetpunt, zodat je de beweging ziet
	var namen: Array = []
	for d in j.dingen:
		if d.id == g.get("ding"): namen.append(d.beeld[0])
	for s in g.get(deel, []):
		if s.has("beeld"): namen.append(s.beeld)
	var doos := Rect2i()
	for n in namen:
		var q := _los(n)
		if q.is_empty(): continue
		var r := Rect2i(q[1], q[0].get_size())
		doos = r if doos.size == Vector2i.ZERO else doos.merge(r)
	for n in namen:
		var q := _los(n)
		if q.is_empty(): continue
		var i := Image.create_empty(doos.size.x, doos.size.y, false, Image.FORMAT_RGBA8)
		i.fill(Color("#EADFCF"))
		i.blend_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), q[1] - doos.position)
		uit.append(i)
	return uit
