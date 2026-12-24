# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Kijkvel van een plek zoals hij er in aflevering 6 bij staat, met wie er dan zijn.  -- <plek> <map met alles.json en de atlassen> <uit.png> [stand]
## STANDEN in erbij6/<plek>.gd: [{"naam", "jaar" ("" = zomer), "licht" (dag avond nacht), "dieren": [[plaat, staplek of [x, z, r], houding, d]], "lamp": [staplek of [px, py], ...] (nacht: rondje licht),
##   "weg": [dingen die er dan niet staan], "beeld": {ding: beeld of [atlas, beeld]}, "met": [ids met een `als` die nu klopt], "los": [[atlas, beeld, px, py, diepte], ...]}]
## Wat uit eerdere afleveringen blijft staan komt uit erbij/erbij.json (2) en uit die van aflevering 3 tot 5, met de vellen dal3, dal4 en dal5.
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const SPEL := "res://../../spel"
const DIEPER := Vector3(0.50, 0.56, 0.74)          ## zoals NACHT in spel/schermen/wereld/avondlicht.gd
const LAMP := 58.0

var vellen := {}
var tint: Bouw = null
var bladen := []                   ## [naam, map, voorvoegsel jaar?] van alle atlassen
var bij := {}                      ## alles.json[plek]
var eerder: Array = []             ## dingen uit aflevering 2 tot 5 die blijven

func _process(_d: float) -> bool: return true

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	bladen = [["afl6", a[1]], ["dal6", a[1]], ["dal", SPEL + "/beeld"]]
	var bron: Array = [["res://erbij/erbij.json", "dal"]]
	bladen.append(["plakboek_beestjes", SPEL + "/beeld"])
	for n: String in ["erbij3/erbij3", "erbij4/erbij", "erbij5/erbij5"]:
		bladen.append(["dal" + n[5], SPEL + "/beeld"])
		bron.append(["res://%s.json" % n, "dal"])
	bij = _json(a[1] + "/alles.json").get(a[0], {})
	for b: Array in bron:
		var st: Dictionary = _json(b[0]).get(b[1], {}).get(a[0], {})
		eerder = eerder.filter(func(d): return not d.id in st.get("weg", [])) + st.get("dingen", [])
	if a.size() > 3 and a[3] == "--samen": _samen(a[0], a[1], a[2])
	else: _maak(a[0], a[2], a[3] if a.size() > 3 else "")
	print("KLAAR")
	quit(0)

func _json(pad: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(pad)) if FileAccess.file_exists(pad) else {}

func _beeld(pad: String) -> Image:
	if not vellen.has(pad):
		vellen[pad] = null
		if FileAccess.file_exists(pad):
			var i := Image.new()
			i.load_png_from_buffer(FileAccess.get_file_as_bytes(pad))
			i.convert(Image.FORMAT_RGBA8)
			vellen[pad] = i
	return vellen[pad]

func _pak(id: String, jaar: String, n: String) -> Image:
	var i := _beeld("%s/jaargetijden/%s/%s/%s.png" % [SPEL, jaar, id, n]) if jaar != "" else null
	return i if i != null else _beeld("%s/plekken/%s/%s.png" % [SPEL, id, n])

## naam -> [vel, platen], in de volgorde waarin een beeld gezocht wordt; "" = de plek zelf
func _atlassen(id: String, jaar: String) -> Dictionary:
	var uit := {"": [_pak(id, jaar, "dingen"), _json("%s/plekken/%s/dingen.json" % [SPEL, id]).get("platen", {})]}
	for b: Array in bladen:
		var v := _beeld("%s/%s%s.png" % [b[1], b[0], "_" + jaar if jaar != "" else ""])
		if v == null: v = _beeld("%s/%s.png" % [b[1], b[0]])
		if v != null: uit[b[0]] = [v, _json("%s/%s.json" % [b[1], b[0]]).get("platen", {})]
	return uit

func _zoek(at: Dictionary, atlas: String, naam: String) -> Array:
	for a: String in [atlas] + at.keys():
		if not at.has(a): continue
		for n: String in [naam, naam + "#0"]: if at[a][1].has(n): return [at[a][0], at[a][1], n]
	return []

## Wat er staat: de plek, wat blijft, en wat er nu bij komt; hetzelfde id zonder `als` komt ervoor in de plaats.
func _dingen(j: Dictionary, weg: Array, met: Array) -> Array:
	var uit: Array = []
	for d: Dictionary in j.dingen + eerder + bij.get("dingen", []):
		if d.id in weg or (d.has("als") and not d.id in met) or str(d.plaat).contains("{"): continue
		uit = uit.filter(func(q): return q.id != d.id)
		uit.append(d)
	return uit

func _maak(id: String, uit: String, stand: String) -> void:
	var j: Dictionary = _json("%s/plekken/%s/plek.json" % [SPEL, id])
	var standen: Array = bij.get("standen", [])
	if stand != "": standen = standen.filter(func(s): return s.naam == stand)
	const M := 4
	var b: int = j.maat[0] * M
	var h: int = j.maat[1] * M
	var img := Image.create_empty(standen.size() * (b + 24) - 24, h + 40, false, Image.FORMAT_RGBA8)
	img.fill(Color("#FFF7EC"))
	for i in standen.size():
		var q := _stand(id, j, standen[i])
		q.resize(b, h, Image.INTERPOLATE_NEAREST)
		img.blit_rect(q, Rect2i(0, 0, b, h), Vector2i(i * (b + 24), 40))
		Teken.schrijf(img, "%s: %s" % [id, standen[i].naam], i * (b + 24) + 8, 8, Color("#4A3F47"), 4)
	img.save_png(uit)

func _stand(id: String, j: Dictionary, s: Dictionary) -> Image:
	var jaar: String = s.get("jaar", "")
	var licht: String = s.get("licht", "dag")
	var eigen_nacht := not j.has("avond")                    # sterrenwacht en tunnel: het beeld is al donker
	var avond := licht != "dag" and not eigen_nacht
	var img: Image = _pak(id, jaar, "avond" if avond else "achter").duplicate()
	var at := _atlassen(id, jaar)
	tint = Bouw.new()
	if j.has("avond"): tint.tint = Vector3(j.avond.tint[0], j.avond.tint[1], j.avond.tint[2])
	for l in j.get("avond", {}).get("lichtjes", []): tint.lichtjes.append([Vector2i(l[0], l[1]), l[2], Color(l[3]) if l.size() > 3 else Bouw.Palet.LICHT_D])
	var weg: Array = bij.get("weg", []) + s.get("weg", []) + _json("%s/jaargetijden/uit.json" % SPEL).get(jaar, {}).get(id, [])
	var lijst: Array = []                                    # [diepte, beeld, plek, dier?]
	for d: Dictionary in _dingen(j, weg, s.get("met", [])):
		var bn = s.get("beeld", {}).get(d.id, d.plaat)
		if bn is String and bn == "": continue
		var w := _zoek(at, bn[0] if bn is Array else d.get("atlas", ""), bn[1] if bn is Array else bn)
		if w.is_empty():
			print("MELDING %s: beeld '%s' bestaat niet" % [id, bn])
			continue
		var naam: String = w[2]
		var klaar := false
		if avond:
			if naam == d.plaat and d.has("avond"): naam = d.avond
			elif w[1].has(naam + "@avond"): naam += "@avond"
			klaar = naam != w[2] or d.get("avond", "") == naam
		if not w[1].has(naam): continue
		var p: Dictionary = w[1][naam]
		var q: Image = w[0].get_region(Rect2i(p.x, p.y, p.b, p.h))
		var v := _px(j, d.x, d.z, d.y) + Vector2i(p.dx, p.dy)
		if avond and not klaar: q = tint.uitsnede(Art.Plaat.new(q, 0, 0), v).img
		lijst.append([-1e6 + lijst.size() if d.ver else d.x + d.z + d.d, q, v, false])
	for l: Array in s.get("los", []):
		var w := _zoek(at, l[0], l[1])
		if w.is_empty(): continue
		var p: Dictionary = w[1][w[2]]
		lijst.append([l[4] if l.size() > 4 else 1e6, w[0].get_region(Rect2i(p.x, p.y, p.b, p.h)), Vector2i(l[2] + p.dx, l[3] + p.dy), false])
	var staan: Dictionary = j.staan.merged(bij.get("gegevens", {}).get("staan", {}), true)
	for w: Array in s.get("dieren", []):
		var st: Array = staan[w[1]] if w[1] is String else w[1]
		var vel: Dictionary = _json("%s/beeld/dieren/%s.json" % [SPEL, w[0]]).platen
		var naam := "%s/%s/%d" % [w[0], w[2] if w.size() > 2 else "rust", int(st[2])]
		if not vel.has(naam): naam = "%s/rust/%d" % [w[0], int(st[2])]
		var p: Dictionary = vel[naam]
		var v := _px(j, st[0], st[1], 0.0)
		var sch := Image.create_empty(24, 12, false, Image.FORMAT_RGBA8)
		for y in 12:
			for x in 24: if Vector2((x - 11.5) / 10.0, (y - 5.5) / 5.0).length() < 1.0: sch.set_pixel(x, y, Color(0.29, 0.25, 0.38, 0.22))
		lijst.append([st[0] + st[1] - 0.1, sch, v - Vector2i(12, 6), false])
		var di := _beeld("%s/beeld/dieren/%s.png" % [SPEL, w[0]]).get_region(Rect2i(p.x, p.y, p.b, p.h))
		if avond: di = _dierlicht(di, v + Vector2i(p.dx, p.dy))
		lijst.append([st[0] + st[1] + (w[3] if w.size() > 3 else 0.0), di, v + Vector2i(p.dx, p.dy), true])
	var volg := range(lijst.size())
	volg.sort_custom(func(a, b): return lijst[a][0] < lijst[b][0] if lijst[a][0] != lijst[b][0] else a < b)
	var dier := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)      # waar een dier staat wordt het minder donker
	for i: int in volg:
		var l: Array = lijst[i]
		img.blend_rect(l[1], Rect2i(Vector2i.ZERO, l[1].get_size()), l[2])
		var vol: Image = l[1].duplicate()
		if not l[3]: vol.adjust_bcs(0.0, 1.0, 1.0)
		dier.blend_rect(vol, Rect2i(Vector2i.ZERO, vol.get_size()), l[2])
	var voor := _pak(id, jaar, "voor")
	if voor != null:
		if avond: voor = tint.uitsnede(Art.Plaat.new(voor, 0, 0), Vector2i.ZERO).img
		img.blend_rect(voor, Rect2i(Vector2i.ZERO, voor.get_size()), Vector2i.ZERO)
	if licht == "nacht" and avond: _nacht(img, dier, s.get("lamp", ["speler"]).map(func(q): return _px(j, staan[q][0], staan[q][1], 9.0) if q is String else Vector2i(q[0], q[1])))
	return img

## Een dier is 's avonds half zo donker als de plek (avondlicht.gd: lichter = 0,5).
func _dierlicht(di: Image, v: Vector2i) -> Image:
	var licht: Image = tint.uitsnede(Art.Plaat.new(di, 0, 0), v).img
	for y in di.get_height():
		for x in di.get_width():
			var c := di.get_pixel(x, y)
			if c.a < 0.5: continue
			var d := licht.get_pixel(x, y)
			var h := Color(c.r * 0.72 + 0.039, c.g * 0.745 + 0.031, c.b * 0.91 + 0.094)
			licht.set_pixel(x, y, Color(maxf(d.r, h.r), maxf(d.g, h.g), maxf(minf(d.b, 1.0), minf(h.b, 1.0)), c.a) if d.r < h.r else d)
	return licht

## Zoals `dieper` en `lampjes` in avond.gdshader, over het hele beeld.
func _nacht(img: Image, dier: Image, lampen: Array) -> void:
	tint._avondkleur(0, 0, 0)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if tint._gloei.has(Art.rgb(c)): continue
			var t := 0.0
			for l in tint.lichtjes: t = maxf(t, 1.0 - Vector2(x - l[0].x, (y - l[0].y) * 1.3).length() / l[1])
			if t > 0.0: t = ceilf(t * 5.0 + ((x + y) % 2) * 0.34) / 5.0
			var m := minf(1.0, t * 1.4)
			if dier.get_pixel(x, y).a > 0.5 and dier.get_pixel(x, y) != Color.BLACK: m = maxf(m, 0.12)
			var d := DIEPER.lerp(Vector3.ONE, m)
			var u := Vector3(c.r * d.x, c.g * d.y, c.b * d.z)
			for l: Vector2i in lampen:
				var q := 1.0 - Vector2(x - l.x, (y - l.y) * 1.3).length() / LAMP
				if q <= 0.0: continue
				var dag := Vector3(clampf((c.r - 0.039) / 0.5, 0, 1), clampf((c.g - 0.031) / 0.59, 0, 1), clampf((c.b - 0.094) / 0.86, 0, 1))
				var warm := dag * Vector3(1.0, 0.90, 0.72).lerp(Vector3(1.0, 0.82, 0.48), 0.4)
				var n := minf(0.9, ceilf(q * 6.0 + ((x + y) % 2) * 0.34) / 5.0)
				u = u.lerp(Vector3(maxf(u.x, warm.x), maxf(u.y, warm.y), maxf(u.z, warm.z)), n)
			img.set_pixel(x, y, Color(u.x, u.y, u.z))

func _px(j: Dictionary, x: float, z: float, y: float) -> Vector2i:
	return Vector2i(roundi(j.oorsprong[0] + (x - z) * 2.0), roundi(j.oorsprong[1] + x + z - y * 2.0))

## De plek met alles erbij als gewone plekmap, zodat kern/keur.mjs en kern/kijkvel.gd haar keuren. Wat een `als` heeft doet mee, behalve wat in niet_samen staat.
func _samen(id: String, _map: String, uit: String) -> void:
	var j: Dictionary = _json("%s/plekken/%s/plek.json" % [SPEL, id])
	var geg: Dictionary = bij.gegevens
	var at := _atlassen(id, "")
	var b := 0
	var h := 0
	for a: String in at:
		b = maxi(b, at[a][0].get_width())
		h += at[a][0].get_height()
	var vel := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var platen := {}
	var y := 0
	for a: String in at:
		vel.blit_rect(at[a][0], Rect2i(Vector2i.ZERO, at[a][0].get_size()), Vector2i(0, y))
		for n: String in at[a][1]:
			var q: Dictionary = at[a][1][n].duplicate()
			q.y += y
			if platen.has(n):
				if a in ["afl6", "dal6"] and n != "leeg": print("MELDING %s: de naam '%s' (%s) bestaat al in een eerder vel" % [id, n, a])
				continue
			platen[n] = q
		y += at[a][0].get_height()
	var weg: Array = bij.weg + geg.get("niet_samen", []) + _json("%s/jaargetijden/uit.json" % SPEL).get("zomer", {}).get(id, [])
	var als_ook: Array = bij.dingen.map(func(d): return d.id)
	j.dingen = _dingen(j, weg, als_ook)
	j.grapjes = geg.get("grapjes", []).filter(func(g): return not g.get("ding", "") in weg) + j.grapjes.filter(func(g): return not g.get("ding", "") in weg and not geg.get("grapjes", []).any(func(q): return q.id == g.id))
	for g: Dictionary in j.grapjes: if not g.has("vlak"): for d in bij.dingen: if d.id == g.get("ding", "") and d.has("vlak"): g["vlak"] = d.vlak
	for d in bij.dingen: if d.get("grond", []).size() == 4 and not d.id in weg and geg.get("blok_ook", []).has(d.id): j.blok.append(d.grond)
	j.blok = j.blok.filter(func(q): return not geg.get("blok_weg", []).any(func(w): return w == q.map(func(k): return int(k)))) + geg.get("blok", [])
	j.staan.merge(geg.get("staan", {}), true)
	j.uitgangen += geg.get("uitgangen", [])
	j.verstop += geg.get("verstop", [])
	j["erbij"] = true
	j["eigen_zit"] = j.get("eigen_zit", []) + geg.get("eigen_zit", []) + geg.get("wissel", [])
	DirAccess.make_dir_recursive_absolute(uit)
	Teken.bewaar(vel, uit + "/dingen.png")
	for f: String in ["achter", "avond", "voor"]:
		var i := _pak(id, "", f)
		if i != null: i.save_png(uit + "/" + f + ".png")
	for q: Array in [["dingen.json", {"platen": platen}], ["plek.json", j]]:
		var f := FileAccess.open(uit + "/" + q[0], FileAccess.WRITE)
		f.store_string(JSON.stringify(q[1]))
		f.close()
