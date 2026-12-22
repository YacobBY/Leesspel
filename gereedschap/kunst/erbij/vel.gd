# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Kijkvel van een plek zoals hij er in een aflevering bij staat, met wie er dan zijn.  -- <plek> <map met alles.json en de atlassen> <uit.png> [stand]
## STANDEN in erbij/<plek>.gd: [{"naam", "jaar" ("herfst"), "kleur" (dof goud rood roze, "" = zoals gebakken), "avond", "dieren": [[plaat, staplek of [x, z, r], houding]],
##   "weg": [dingen die er dan niet staan], "beeld": {ding: beeld}, "met": [ids van erbij; weg = alles zonder "als"]}]
## Ook voor een gewone plek zonder erbij (de wagon): dan komen de standen uit STANDEN in plekken/<plek>/standen.gd.
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const Kleur := preload("res://erbij/kleur.gd")
const SPEL := "res://../../spel"

var vellen := {}
var tint: Bouw = null

func _process(_d: float) -> bool: return true

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 3 and a[3] == "--samen": _samen(a[0], a[1], a[2])
	else: _maak(a[0], a[1], a[2], a[3] if a.size() > 3 else "")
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

func _maak(id: String, map: String, uit: String, stand: String) -> void:
	var j: Dictionary = _json("%s/plekken/%s/plek.json" % [SPEL, id])
	var bij: Dictionary = _json(map + "/alles.json").get(id, {})
	var standen: Array = bij.get("standen", [])
	if FileAccess.file_exists("res://plekken/%s/standen.gd" % id): standen = load("res://plekken/%s/standen.gd" % id).STANDEN
	if stand != "": standen = standen.filter(func(s): return s.naam == stand)
	var beelden: Array = []
	for s: Dictionary in standen: beelden.append(_stand(id, j, bij, map, s))
	const M := 4
	var b: int = j.maat[0] * M
	var h: int = j.maat[1] * M
	var img := Image.create_empty(beelden.size() * (b + 24) - 24, h + 40, false, Image.FORMAT_RGBA8)
	img.fill(Color("#FFF7EC"))
	for i in beelden.size():
		var q: Image = beelden[i]
		q.resize(b, h, Image.INTERPOLATE_NEAREST)
		img.blit_rect(q, Rect2i(0, 0, b, h), Vector2i(i * (b + 24), 40))
		Teken.schrijf(img, "%s: %s" % [id, standen[i].naam], i * (b + 24) + 8, 8, Color("#4A3F47"), 4)
	img.save_png(uit)

func _stand(id: String, j: Dictionary, bij: Dictionary, map: String, s: Dictionary) -> Image:
	var jaar: String = s.get("jaar", "herfst")
	var avond: bool = s.get("avond", false)
	var kleur: String = s.get("kleur", "")
	var gewoon := "%s/plekken/%s/" % [SPEL, id]
	var nu := "%s/jaargetijden/%s/%s/" % [SPEL, jaar, id]
	var masker := "%s/jaargetijden/blad/%s/" % [SPEL, id]
	var pak := func(n: String) -> Image:
		var i := _beeld(nu + n + ".png")
		if i == null: i = _beeld(gewoon + n + ".png")
		if i == null or kleur == "" or jaar != "herfst": return i
		var mk := _beeld(masker + ("achter" if n == "avond" else n) + ".png")
		if mk != null and mk.get_size() != i.get_size(): print("MELDING %s: het blad-masker van %s is van een oudere plaat (erbij.sh masker %s)" % [id, n, id])
		return Kleur.verf(i, _beeld(masker + ("achter" if n == "avond" else n) + ".png"), kleur, n == "avond")
	var img: Image = pak.call("avond" if avond else "achter").duplicate()
	var platen: Dictionary = _json(gewoon + "dingen.json").get("platen", {})
	var eigen: Image = pak.call("dingen")
	var atlas := {}
	for a: String in ["dal", "afl2"]:
		var v := _beeld(map + "/%s%s.png" % [a, "_" + jaar if a == "dal" and jaar != "" else ""])
		if v != null and kleur != "": v = Kleur.verf(v, _beeld(map + "/blad/%s.png" % a), kleur)
		atlas[a] = [v, _json(map + "/%s.json" % a).get("platen", {})]
	tint = Bouw.new()
	for l in j.get("avond", {}).get("lichtjes", []) + (s.get("licht", [])): tint.lichtjes.append([Vector2i(l[0], l[1]), l[2], Color(l[3]) if l.size() > 3 else Bouw.Palet.LICHT_D])
	var geg: Dictionary = bij.get("gegevens", {})
	var weg: Array = bij.get("weg", []) + s.get("weg", []) + _json("%s/jaargetijden/uit.json" % SPEL).get(jaar, {}).get(id, [])
	var lijst: Array = []
	for d: Dictionary in j.dingen + bij.get("dingen", []):
		if d.id in weg: continue
		if d.has("als") and not d.id in s.get("met", []): continue
		var bn: String = s.get("beeld", {}).get(d.id, d.plaat)
		var a: Array = atlas[d.atlas] if d.get("atlas", "") != "" else [eigen, platen]
		for ander in atlas: if not a[1].has(bn) and atlas[ander][1].has(bn): a = atlas[ander]      # een toestand mag in het andere vel staan (de paal met een blad eronder)
		if not a[1].has(bn): bn = bn + "#0"
		if not a[1].has(bn):
			print("MELDING %s: beeld '%s' bestaat niet" % [id, bn])
			continue
		var klaar: bool = avond and (d.has("avond") and (bn == d.plaat or a[1].has(bn + "@avond")))
		if klaar: bn = d.avond if bn == d.plaat else bn + "@avond"
		if a[0] == null: continue
		var p: Dictionary = a[1][bn]
		var q: Image = a[0].get_region(Rect2i(p.x, p.y, p.b, p.h))
		var v := _px(j, d.x, d.z, d.y) + Vector2i(p.dx, p.dy) + Vector2i(s.get("schuif", {}).get(d.id, [0, 0])[0], s.get("schuif", {}).get(d.id, [0, 0])[1])
		if avond and not klaar: q = tint.uitsnede(Art.Plaat.new(q, 0, 0), v).img
		lijst.append([-1e6 + lijst.size() if d.ver else d.x + d.z + d.d, q, v])
	var staan: Dictionary = j.staan.merged(geg.get("staan", {}), true)
	for w: Array in s.get("dieren", []):
		var st: Array = staan[w[1]] if w[1] is String else w[1]
		var vel: Dictionary = _json("%s/beeld/dieren/%s.json" % [SPEL, w[0]]).platen
		var naam := "%s/%s/%d" % [w[0], w[2] if w.size() > 2 else "rust", int(st[2])]
		if not vel.has(naam): naam = "%s/rust/%d" % [w[0], int(st[2])]
		var p: Dictionary = vel[naam]
		var v := _px(j, st[0], st[1], st[3] if st.size() > 3 else 0.0)
		var sch := Image.create_empty(24, 12, false, Image.FORMAT_RGBA8)
		for y in 12:
			for x in 24: if Vector2((x - 11.5) / 10.0, (y - 5.5) / 5.0).length() < 1.0: sch.set_pixel(x, y, Color(0.29, 0.25, 0.38, 0.22))
		if st.size() < 4: lijst.append([st[0] + st[1] - 0.1, sch, v - Vector2i(12, 6)])
		var di := _beeld("%s/beeld/dieren/%s.png" % [SPEL, w[0]]).get_region(Rect2i(p.x, p.y, p.b, p.h))
		if avond: di = tint.uitsnede(Art.Plaat.new(di, 0, 0), v + Vector2i(p.dx, p.dy)).img
		lijst.append([st[0] + st[1] + (w[3] if w.size() > 3 else 0.0), di, v + Vector2i(p.dx, p.dy)])
	lijst.sort_custom(func(a, b): return a[0] < b[0])
	for l in lijst: img.blend_rect(l[1], Rect2i(Vector2i.ZERO, l[1].get_size()), l[2])
	var voor: Image = pak.call("voor")
	if voor != null:
		if avond: voor = tint.uitsnede(Art.Plaat.new(voor, 0, 0), Vector2i.ZERO).img
		img.blend_rect(voor, Rect2i(Vector2i.ZERO, voor.get_size()), Vector2i.ZERO)
	return img

func _px(j: Dictionary, x: float, z: float, y: float) -> Vector2i:
	return Vector2i(roundi(j.oorsprong[0] + (x - z) * 2.0), roundi(j.oorsprong[1] + x + z - y * 2.0))

## De plek met alles erbij als gewone plekmap, zodat kern/keur.mjs en kern/kijkvel.gd haar keuren. Wat een `als` heeft doet mee, behalve wat in NIET_SAMEN staat.
func _samen(id: String, map: String, uit: String) -> void:
	var gewoon := "%s/plekken/%s/" % [SPEL, id]
	var j: Dictionary = _json(gewoon + "plek.json")
	var bij: Dictionary = _json(map + "/alles.json")[id]
	var geg: Dictionary = bij.gegevens
	var kaal: Dictionary = _json(gewoon + "dingen.json").platen
	var nu := "%s/jaargetijden/herfst/%s/" % [SPEL, id]
	var stuk: Array = [[_beeld(nu + "dingen.png") if _beeld(nu + "dingen.png") != null else _beeld(gewoon + "dingen.png"), kaal, ""]]
	for a: String in ["dal", "afl2"]: stuk.append([_beeld(map + "/%s.png" % (a if a != "dal" else "dal_herfst")), _json(map + "/%s.json" % a).get("platen", {}), a])
	var b := 0
	var h := 0
	for s in stuk: if s[0] != null:
		b = maxi(b, s[0].get_width())
		h += s[0].get_height()
	var vel := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var platen := {}
	var y := 0
	for s in stuk:
		if s[0] == null: continue
		vel.blit_rect(s[0], Rect2i(Vector2i.ZERO, s[0].get_size()), Vector2i(0, y))
		for n: String in s[1]:
			var q: Dictionary = s[1][n].duplicate()
			q.y += y
			if platen.has(n) and n != "leeg": print("MELDING %s: de naam '%s' zit ook al in de plek zelf" % [id, n])
			platen[n] = q
		y += s[0].get_height()
	var weg: Array = bij.weg + geg.get("niet_samen", [])
	j.dingen = j.dingen.filter(func(d): return not d.id in weg) + bij.dingen.filter(func(d): return not d.id in weg)
	j.grapjes = j.grapjes.filter(func(g): return not g.get("ding", "") in weg and not geg.get("grapjes", []).any(func(q): return q.id == g.id)) + geg.get("grapjes", []).filter(func(g): return not g.get("ding", "") in weg)
	for d in bij.dingen: if d.get("grond", []).size() == 4 and not d.id in weg and geg.get("blok_ook", []).has(d.id): j.blok.append(d.grond)
	j.blok += geg.get("blok", [])
	j.staan.merge(geg.get("staan", {}), true)
	j.uitgangen += geg.get("uitgangen", [])
	j.verstop += geg.get("verstop", [])
	j["erbij"] = true
	j["eigen_zit"] = geg.get("eigen_zit", [])
	DirAccess.make_dir_recursive_absolute(uit)
	Teken.bewaar(vel, uit + "/dingen.png")
	for f: String in ["achter", "avond", "voor"]:
		var i := _beeld(nu + f + ".png")
		if i == null: i = _beeld(gewoon + f + ".png")
		if i != null: i.save_png(uit + "/" + f + ".png")
	for q: Array in [["dingen.json", {"platen": platen}], ["plek.json", j]]:
		var f := FileAccess.open(uit + "/" + q[0], FileAccess.WRITE)
		f.store_string(JSON.stringify(q[1]))
		f.close()
