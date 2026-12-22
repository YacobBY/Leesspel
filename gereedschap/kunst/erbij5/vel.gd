# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://erbij/vel.gd"
## Kijkvel van een plek in aflevering 5, met wie er dan staan.  -- <plek> <map met alles.json en de vellen> <uit.png> [stand | --samen]
## STANDEN in erbij5/<plek>.gd: {"naam", "jaar" ("lente"), "kleur", "avond", "nat" (het regent), "dieren", "weg", "beeld", "met", "schuif"} zoals in erbij/vel.gd. Wat uit aflevering 2 tot 4 blijft
## staat er ook bij (het stuk "dal" uit hun erbij.json) als dat vel er is, tenzij het in "weg" staat. Een plaat van een ding mag uit elk vel komen.
const EERDER := [["erbij/erbij.json"], ["erbij3/erbij3.json"], ["erbij4/erbij.json"]]
const VELLEN := ["dal", "dal3", "dal4", "dal5", "afl5", "kikkers", "leven"]
const GEWOON := {"ster#": "sok", "hoopje#": "koek", "buik#": "zaadje", "dier.1#": "oren", "dier.2#": "rond", "dier.3#": "muts"}      ## een beeld met {ster#} erin: het kijkvel neemt het gewone geval

func _zoek(rel: String) -> String: return SPEL + "/" + rel

func _plaatje(id: String, jaar: String, n: String) -> Image:
	var i := _beeld(_zoek("jaargetijden/%s/%s/%s.png" % [jaar, id, n])) if jaar != "" else null
	return i if i != null else _beeld(_zoek("plekken/%s/%s.png" % [id, n]))

func _vellen(id: String, map: String, jaar: String, kleur: String) -> Array:
	var masker := func(i: Image, wat: String, avond := false) -> Image:
		var m := _beeld(_zoek("jaargetijden/%s/%s.png" % ["blad_lente" if jaar == "lente" else "blad", wat]))
		return Kleur.verf(i, m, kleur, avond) if i != null and m != null and kleur != "" and jaar in ["herfst", "lente"] else i
	var uit := {"": [masker.call(_plaatje(id, jaar, "dingen"), id + "/dingen"), _json(_zoek("plekken/%s/dingen.json" % id)).get("platen", {})]}
	for a: String in VELLEN:
		var eigen: bool = a in ["dal5", "afl5"]
		var v := _beeld("%s/%s_%s.png" % [map, a, jaar] if eigen else _zoek("beeld/%s_%s.png" % [a, jaar]))
		if v == null: v = _beeld("%s/%s.png" % [map, a] if eigen else _zoek("beeld/%s.png" % a))
		uit[a] = [v, _json("%s/%s.json" % [map, a] if eigen else _zoek("beeld/%s.json" % a)).get("platen", {})]
	return [uit, masker]

func _dal(id: String) -> Dictionary:
	var uit := {"dingen": [], "grapjes": [], "blok": [], "weg": []}
	for q: Array in EERDER:
		var s: Dictionary = _json("res://" + q[0]).get("dal", {}).get(id, {})
		s = JSON.parse_string(JSON.stringify(s).format(GEWOON))
		var nieuw: Array = s.get("dingen", []).map(func(d): return d.id)
		uit.dingen = uit.dingen.filter(func(d): return not d.id in nieuw)             # wat later komt gaat voor
		for k: String in uit: uit[k] += s.get(k, [])
	return uit

func _maak(id: String, map: String, uit: String, stand: String) -> void:
	var j: Dictionary = _json(_zoek("plekken/%s/plek.json" % id))
	var bij: Dictionary = _json(map + "/alles.json").get(id, {})
	var standen: Array = bij.get("standen", [])
	if stand != "": standen = standen.filter(func(s): return s.naam == stand)
	const M := 4
	var b: int = int(j.maat[0]) * M
	var h: int = int(j.maat[1]) * M
	var img := Image.create_empty(standen.size() * (b + 24) - 24, h + 40, false, Image.FORMAT_RGBA8)
	img.fill(Color("#FFF7EC"))
	for i in standen.size():
		var q := _stand(id, j, bij, map, standen[i])
		q.resize(b, h, Image.INTERPOLATE_NEAREST)
		img.blit_rect(q, Rect2i(0, 0, b, h), Vector2i(i * (b + 24), 40))
		Teken.schrijf(img, "%s: %s" % [id, standen[i].naam], i * (b + 24) + 8, 8, Color("#4A3F47"), 4)
	img.save_png(uit)

func _stand(id: String, j: Dictionary, bij: Dictionary, map: String, s: Dictionary) -> Image:
	var jaar: String = s.get("jaar", "lente")
	var avond: bool = s.get("avond", false) and j.has("avond")
	var vm := _vellen(id, map, jaar, s.get("kleur", ""))
	var vellen_: Dictionary = vm[0]
	var img: Image = (vm[1].call(_plaatje(id, jaar, "avond" if avond else "achter"), id + "/achter", avond) as Image).duplicate()
	tint = Bouw.new()
	for l in j.get("avond", {}).get("lichtjes", []) + s.get("licht", []): tint.lichtjes.append([Vector2i(l[0], l[1]), l[2], Color(l[3]) if l.size() > 3 else Bouw.Palet.LICHT_D])
	var dal := _dal(id)
	var weg: Array = bij.get("weg", []) + dal.weg + s.get("weg", []) + (_json(_zoek("jaargetijden/uit.json")).get(jaar, {}).get(id, []) if jaar != "" else [])
	var eigen: Array = bij.get("dingen", [])
	var lijst: Array = []
	var later: Array = dal.dingen.filter(func(d): return not d.has("als") or d.id in s.get("met", [])).map(func(d): return d.id)
	for d: Dictionary in j.dingen.filter(func(q): return not q.id in later) + dal.dingen + eigen:
		if d.id in s.get("weg", []) or not d in eigen and (d.id in weg or eigen.any(func(q): return q.id == d.id and not q.has("als"))): continue
		if d.has("als") and not d.id in s.get("met", []): continue
		var bn: String = s.get("beeld", {}).get(d.id, d.plaat)
		if bn == "": continue
		var a: Array = []
		for v: String in [d.get("atlas", ""), ""] + VELLEN:
			if not a.is_empty() or not vellen_.has(v) or vellen_[v][0] == null: continue
			for n: String in [bn, bn + "#0"]: if a.is_empty() and vellen_[v][1].has(n):
				a = vellen_[v]
				bn = n
		if a.is_empty():
			print("MELDING %s: beeld '%s' bestaat niet" % [id, bn])
			continue
		var klaar: bool = avond and (a[1].has(bn + "@avond") or (bn == d.plaat and d.has("avond")))
		if klaar: bn = d.avond if bn == d.plaat and d.has("avond") else bn + "@avond"
		var p: Dictionary = a[1][bn]
		var q: Image = a[0].get_region(Rect2i(p.x, p.y, p.b, p.h))
		var sch: Array = s.get("schuif", {}).get(d.id, [0, 0])
		var v := _px(j, d.x, d.z, d.y) + Vector2i(p.dx + sch[0], p.dy + sch[1])
		if avond and not klaar: q = tint.uitsnede(Art.Plaat.new(q, 0, 0), v).img
		lijst.append([-1e6 + lijst.size() if d.ver else d.x + d.z + d.d, q, v])
	var staan: Dictionary = j.staan.merged(bij.get("gegevens", {}).get("staan", {}), true)
	for w: Array in s.get("dieren", []):
		var st: Array = staan[w[1]] if w[1] is String else w[1]
		var wie: String = w[0]
		if not FileAccess.file_exists(_zoek("beeld/dieren/%s.json" % wie)):
			print("MELDING %s: dier '%s' is er nog niet" % [id, wie])
			wie = wie.get_slice("@", 0)
			if not FileAccess.file_exists(_zoek("beeld/dieren/%s.json" % wie)): continue
		var vel: Dictionary = _json(_zoek("beeld/dieren/%s.json" % wie)).platen
		var naam := "%s/%s/%d" % [wie, w[2] if w.size() > 2 else "rust", int(st[2])]
		if not vel.has(naam): naam = "%s/rust/%d" % [wie, int(st[2])]
		var p: Dictionary = vel[naam]
		var v := _px(j, st[0], st[1], st[3] if st.size() > 3 else 0.0)
		var sch := Image.create_empty(24, 12, false, Image.FORMAT_RGBA8)
		for y in 12:
			for x in 24: if Vector2((x - 11.5) / 10.0, (y - 5.5) / 5.0).length() < 1.0: sch.set_pixel(x, y, Color(0.29, 0.25, 0.38, 0.22))
		if st.size() < 4: lijst.append([st[0] + st[1] - 0.1, sch, v - Vector2i(12, 6)])
		var di := _beeld(_zoek("beeld/dieren/%s.png" % wie)).get_region(Rect2i(p.x, p.y, p.b, p.h))
		if avond: di = tint.uitsnede(Art.Plaat.new(di, 0, 0), v + Vector2i(p.dx, p.dy)).img
		lijst.append([st[0] + st[1] + (w[3] if w.size() > 3 else 0.0), di, v + Vector2i(p.dx, p.dy)])
	lijst.sort_custom(func(a, b): return a[0] < b[0])
	for l in lijst: img.blend_rect(l[1], Rect2i(Vector2i.ZERO, l[1].get_size()), l[2])
	var voor := _plaatje(id, jaar, "voor")
	if voor != null:
		if avond: voor = tint.uitsnede(Art.Plaat.new(voor, 0, 0), Vector2i.ZERO).img
		else: voor = vm[1].call(voor, id + "/voor")
		img.blend_rect(voor, Rect2i(Vector2i.ZERO, voor.get_size()), Vector2i.ZERO)
	if s.get("nat", false):                                     # een beetje regen, om te zien hoe het samen is; in het spel doet weer.gd dat
		for i in 260:
			var x := (i * 97 + 31) % img.get_width()
			var y := (i * 211 + 17) % img.get_height()
			for t in 5: if x - t / 2 >= 0 and y + t < img.get_height(): img.set_pixel(x - t / 2, y + t, img.get_pixel(x - t / 2, y + t).lerp(Color("#DDE8FF"), 0.45))
	return img

## De plek met alles erbij als gewone plekmap, voor kern/keur.mjs en kern/kijkvel.gd. Wat een `als` heeft doet mee, behalve wat in gegevens().niet_samen staat.
func _samen(id: String, map: String, uit: String) -> void:
	var j: Dictionary = _json(_zoek("plekken/%s/plek.json" % id))
	var bij: Dictionary = _json(map + "/alles.json")[id]
	var geg: Dictionary = bij.gegevens
	var dal := _dal(id)
	var vl: Dictionary = _vellen(id, map, "lente", "")[0]
	var gebruikt := {"": true}
	for d in dal.dingen + bij.dingen: gebruikt[d.get("atlas", "")] = true
	gebruikt["afl5"] = true
	var b := 0
	var h := 0
	for a in vl: if vl[a][0] != null and gebruikt.has(a):
		b = maxi(b, vl[a][0].get_width())
		h += vl[a][0].get_height()
	var vel := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var platen := {}
	var y := 0
	for a in vl:
		if vl[a][0] == null or not gebruikt.has(a): continue
		vel.blit_rect(vl[a][0], Rect2i(Vector2i.ZERO, vl[a][0].get_size()), Vector2i(0, y))
		for n: String in vl[a][1]:
			if platen.has(n):
				if n != "leeg" and a in ["dal5", "afl5"]: print("MELDING %s: de naam '%s' bestaat ook al in een ander vel" % [id, n])
				continue
			var q: Dictionary = vl[a][1][n].duplicate()
			q.y += y
			platen[n] = q
		y += vl[a][0].get_height()
	var niet: Array = geg.get("niet_samen", [])
	var weg: Array = bij.weg + dal.weg + niet + bij.dingen.map(func(d): return d.id) + _json(_zoek("jaargetijden/uit.json")).get("lente", {}).get(id, [])
	var later: Array = dal.dingen.map(func(d): return d.id)
	j.dingen = (j.dingen.filter(func(d): return not d.id in later) + dal.dingen).filter(func(d): return not d.id in weg) + bij.dingen.filter(func(d): return not d.id in niet)
	var ids: Array = j.dingen.map(func(d): return d.id)
	var gr: Array = geg.get("grapjes", [])
	j.grapjes = (j.grapjes + dal.grapjes).filter(func(g): return not gr.any(func(q): return q.id == g.id)) + gr
	var gezien := {}
	for g: Dictionary in j.grapjes.filter(func(g): return g.get("ding", "") == "" or g.ding in ids):      # twee met een id: elk met zijn eigen `als`
		while gezien.has(g.id): g.id += "+"
		gezien[g.id] = g
	j.grapjes = gezien.values()
	for d in bij.dingen: if d.get("grond", []).size() == 4 and not d.id in niet and geg.get("blok_ook", []).has(d.id): j.blok.append(d.grond)
	j.blok += geg.get("blok", []) + dal.blok
	j.staan.merge(geg.get("staan", {}), true)
	for u in geg.get("uitgangen", []): j.uitgangen = j.uitgangen.filter(func(q): return q.id != u.id) + [u]
	j.verstop = j.verstop.filter(func(v): return not v.id in geg.get("verstop_weg", [])) + geg.get("verstop", [])
	j["erbij"] = true
	j["eigen_zit"] = geg.get("eigen_zit", [])
	DirAccess.make_dir_recursive_absolute(uit)
	Teken.bewaar(vel, uit + "/dingen.png")
	for f: String in ["achter", "avond", "voor"]:
		var i := _plaatje(id, "lente", f)
		if i != null: i.save_png(uit + "/" + f + ".png")
	for q: Array in [["dingen.json", {"platen": platen}], ["plek.json", j]]:
		var f := FileAccess.open(uit + "/" + q[0], FileAccess.WRITE)
		f.store_string(JSON.stringify(q[1]).format(GEWOON))
		f.close()
