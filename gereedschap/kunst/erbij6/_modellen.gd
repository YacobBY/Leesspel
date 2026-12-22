# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen die in aflevering 6 op meer dan een plek staan: woordstenen, kiezels, slingers, en het krasje op de lege borden.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Oud := preload("res://erbij/_modellen.gd")
const Fig := preload("res://kern/figuren6.gd")
const Hol := preload("res://plekken/hol/modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const KEI: Array = Hol.KEI
const ZACHT := [Color("#E6EDD8"), Color("#D2DDC2"), Color("#B9C8A9"), Color("#9AAB8E"), Color("#788C78")]
const DAMP := Color(0.07, 0.07, 0.47, 0.22)
## Jouw herfstkleur: de slingers.
const KLEUR := {"goud": [Palet.GEEL, Palet.HERFST], "rood": [Palet.ROOD, Palet.DAKPAN], "roze": [Palet.ROZE, Palet.BLOESEM]}

static func tabel() -> Dictionary:
	return Oud.tabel().merged({"stenen": stenen, "kiezels": kiezels, "slinger6": slinger, "zak": Hol.zak, "zuil": zuil, "stoeltje_s": stoeltje_s, "stoeltje": func(_p := {}) -> Array: return load("res://erbij/markt.gd").stoeltje({})}).merged(Fig.tabel6(), true)

## Alleen voor de slagschaduw van iets wat plat getekend is: een steel met een bol erop.
static func zuil(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, p.get("r", 2.0), p.get("h", 20), Palet.HOUT[3])
	if p.has("bol"): Vorm.ell(v, 0, float(p.h), 0, p.bol, p.bol, p.bol, Palet.HOUT[3])
	return v

static func samen(l: Array) -> Art.Plaat: return Oud.samen(l)

# ------------------------------------------------------------------ woordstenen

## Een woordsteen op de grond, zo groot als een koek. vorm: "rond" (wie), "hoekig" (wat hij doet), "zacht" (klein woord). Bovenop streepjes.
static func steen(v: Array, cx: float, cz: float, vorm: String, zaad := 0, y := 0) -> void:
	var rij: Array = ZACHT if vorm == "zacht" else KEI
	var n := v.size()
	match vorm:
		"rond": Vorm.ell(v, cx, y + 0.7, cz, 3.5, 2.2, 3.5, rij[1], {"e": 2.3, "ymin": y})
		"zacht": Vorm.ell(v, cx, y + 0.6, cz, 2.6, 2.0, 3.6, rij[1], {"e": 2.6, "ymin": y})
		_:
			for x in range(-3, 5):
				for z in range(-3, 4):
					if absi(x) + absi(z) > 5 + (zaad + (1 if x > 0 else 0)) % 2 or (x == -3 and z < 0): continue
					for h in 3: v.append({"x": roundi(cx) + x, "y": y + h, "z": roundi(cz) + z, "k": rij[1] if h == 2 else rij[2]})
	var hoog := {}
	for i in range(n, v.size()):
		var q := Vector2i(v[i]["x"], v[i]["z"])
		if not hoog.has(q) or v[hoog[q]]["y"] < v[i]["y"]: hoog[q] = i
	for q: Vector2i in hoog:
		var d := q - Vector2i(roundi(cx), roundi(cz))
		if d.x == -1 and absi(d.y) <= 1 or (d.x == 1 and d.y >= -1 - zaad % 2 and d.y <= 2 and d.y != 0): v[hoog[q]]["k"] = rij[4]
		elif d.x - d.y > 4: v[hoog[q]]["k"] = rij[0]

## Een groepje stenen met hun eigen schaduw in de plaat, dan is het overal hetzelfde beeld: [[x, z, vorm], ...].
static func stenen(p := {}) -> Art.Plaat:
	var v: Array = []
	var i := 0
	for q: Array in p.lijst:
		steen(v, q[0], q[1], q[2], i)
		i += 1
	return op_schaduw(Art.bak(v), p.lijst.map(func(q): return Vector2((q[0] - q[1]) * 2.0, q[0] + q[1])), Vector2(8, 4.5))

## Een zachte schaduw onder een plaat: om elk punt (px vanaf het voetpunt) een ovaal, iets naar links.
static func op_schaduw(pl: Art.Plaat, punten: Array, r: Vector2) -> Art.Plaat:
	var k := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height())
	for q: Vector2 in punten: k = k.merge(Rect2i(Vector2i((q - r).floor()) + Vector2i(-3, 0), Vector2i((r * 2.0).ceil()) + Vector2i(2, 2)))
	var img := Image.create_empty(k.size.x, k.size.y, false, Image.FORMAT_RGBA8)
	for y in k.size.y:
		for x in k.size.x:
			for q: Vector2 in punten:
				if ((Vector2(x + k.position.x + 0.5, y + k.position.y + 0.5) - q - Vector2(-2, 1)) / r).length() < 1.0:
					img.set_pixel(x, y, DAMP)
					break
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - k.position)
	return Art.Plaat.new(img, k.position.x, k.position.y)

const TWEE := [[-3, 4, "rond"], [4, -4, "hoekig"]]

## Wanneer de stenen op een spoorplek liggen: als die plek de eerste (`st_a`) of de tweede (`st_b`) van `spoor` is, tot ze opgeraapt zijn.
static func spoorstand(plek: String) -> Array:
	const KRING := ["bakkerij", "moestuin", "kermis", "vijver", "haven"]
	return ["of", ["en", ["lot", "spoor", plek], ["niet", "st_a"]], ["en", ["lot", "spoor", KRING[posmod(KRING.find(plek) - 1, 5)]], ["niet", "st_b"]]]

## Vier heel kleine lichte kiezels op een rijtje; van dichtbij zijn het woorden. Op alle plekken hetzelfde beeld.
static func kiezels(_p := {}) -> Art.Plaat:
	return Teken.vel([
		"...........wwt..",
		".ttt......wttts.",
		"tktks.....sssS..",
		"sssS.tww....sS..",
		"....wtkkt.ttt...",
		"....sssssttktts.",
		".....sSS.sssss.."], {"w": WIT[0], "t": KEI[0], "k": KEI[3], "s": Color(KEI[2]), "S": Color(0.07, 0.07, 0.47, 0.22)}, -8, -4)

# ------------------------------------------------------------------ slingers

## Wat zelf licht geeft blijft 's avonds helder: op de avondplaat komen de lichte pixels van overdag terug. De plaat moet er met `gloed` al zijn.
static func helder(e, atlas: String, namen: Array, sterk := 1.0) -> void:
	for n: String in namen:
		if not e.platen[atlas].has(n) or not e.platen[atlas].has(n + "@avond"): continue
		var dag: Image = e.platen[atlas][n].img
		var av: Image = e.platen[atlas][n + "@avond"].img
		for y in dag.get_height():
			for x in dag.get_width():
				var c := dag.get_pixel(x, y)
				if c.a > 0.0 and maxf(c.r, maxf(c.g, c.b)) > 0.87: av.set_pixel(x, y, Color(c, minf(1.0, c.a * sterk)))

## Een slinger van vlaggetjes in een van de drie herfstkleuren. punten: [[x, y], ...] in px vanaf het voetpunt; zak: hoe diep hij hangt.
static func slinger(p := {}) -> Art.Plaat:
	var punten: Array = p.punten
	var r := Rect2i(punten[0][0], punten[0][1], 1, 1)
	for q in punten: r = r.expand(Vector2i(q[0], q[1]))
	r = r.grow(18)
	var img := Image.create_empty(r.size.x, r.size.y + int(p.get("zak", 8.0)), false, Image.FORMAT_RGBA8)
	var rijen: Array = KLEUR[p.get("kleur", "goud")]
	var kl := [rijen[0][2], WIT[0], rijen[1][2], rijen[0][3]]
	var baan: Array[Vector2] = []
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[i + 1][0], punten[i + 1][1])
		var n := ceili(a.distance_to(b))
		for t in n: baan.append(a.lerp(b, float(t) / n) + Vector2(0, sin(PI * t / n) * float(p.get("zak", 8.0))) - Vector2(r.position))
	for q in baan:
		img.set_pixelv(Vector2i(q.round()), Palet.HOUT[4])
	for i in baan.size():
		if i % 12 != 6: continue
		var m := Vector2i(baan[i].round())
		var k: Color = kl[(i / 12) % 4]
		for y in 8:
			var half := 4 - y / 2
			for x in range(-half, half + 1):
				var kant := x == -half or y == 7 or (x == half and y > 0)
				img.set_pixel(m.x + x, m.y + 1 + y, k.darkened(0.30) if kant else (k.lightened(0.18) if y == 0 or x == half - 1 else k))
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Het stoeltje met de S weer op de leuning.
static func stoeltje_s(_p := {}) -> Art.Plaat:
	var pl := Art.bak(load("res://erbij/markt.gd").stoeltje({}))
	var letter := ["..xxxx.", ".xx..xx", ".xx....", "..xxxx.", ".....xx", ".xx..xx", "..xxxx."]
	var img: Image = pl.img.duplicate()
	var hoek := Vector2i(-9 - pl.dx, -34 - pl.dy)                    # midden op de leuning; naar rechts loopt hij omhoog
	for y in range(-2, 10):
		for x in range(-1, 9):                                       # eerst het kale plekje en de spijkergaatjes weg
			var q := hoek + Vector2i(x, y - x / 2 + 2)
			if q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q).a > 0.5: img.set_pixelv(q, Palet.HOUT[2])
	for y in 7:
		for x in 7:
			if letter[y][x] == "x": img.set_pixelv(hoek + Vector2i(x, y - x / 2 + 3), Palet.BLAUW[4])
	return Art.Plaat.new(img, pl.dx, pl.dy)

# ------------------------------------------------------------------ het krasje: een poot en een hart, waar de eerste regel stond

## Per bord de eerste regel: hel (px omlaag per px naar rechts), c (y - hel * x van het midden van de regel), ruim (halve hoogte), inkt (kleuren van het schrift), kras [x, soort].
const BORD := {
	"kraam": {"hel": 0.5, "c": 66.6, "ruim": 1.9, "inkt": ["8f889b", "79708d"], "kras": [17, "klein"]},
	"prijsbord": {"hel": -0.5, "c": 31.9, "ruim": 2.0, "inkt": ["fff8e5"], "x": [24, 42], "kras": [27, "groot"]},
	"tuinbord": {"hel": 0.5, "c": 9.6, "ruim": 2.0, "inkt": ["634e3e"], "kras": [6, "groot"]},
	"kermisbord": {"hel": -0.5, "c": 61.0, "ruim": 1.9, "inkt": ["866356"], "kras": [23, "groot"]},
	"havenbord": {"hel": 0.5, "c": 22.6, "ruim": 2.0, "inkt": ["685137"], "kras": [9, "groot"]},
	"stationsbord": {"hel": 0.0, "c": 41.0, "kras": [35, "staand"]},
	"strandbord": {"hel": 0.5, "c": 11.8, "ruim": 3.0, "inkt": ["5c453b", "85735c", "9d8676", "7e5d46"], "kras": [10, "groot"]},
	"tunnelbord": {"hel": -0.5, "c": 32.9, "ruim": 2.2, "inkt": ["a1704f"], "kras": [19, "groot"], "ook": {"hel": 0.5, "c": 12.2, "ruim": 2.4, "inkt": ["3d6669"], "kras": [42, "groot"]}},
	"grotwand": {"hel": -0.5, "c": 54.5, "ruim": 2.0, "inkt": ["67485f"], "kras": [28, "groot"]},
	"postbord": {"hel": -0.5, "c": 43.1, "ruim": 2.0, "inkt": ["f7f2e3"], "kras": [31, "groot"]},
	"torenbord": {"hel": 0.5, "c": 6.6, "ruim": 1.9, "inkt": ["64493d"], "kras": [6, "klein"]},
	"wegwijzer": {"hel": -0.5, "c": 42.0, "ruim": 3.4, "inkt": ["7a5b45", "876b58", "9d8676", "64493d"], "kras": [44, "groot"]},
	"raadselbord": {"hel": -0.5, "c": 50.5, "ruim": 3.0, "inkt": ["7e5d46"], "kras": [25, "groot"]},
	"vlag": {"hel": -0.5, "c": 63.0, "ruim": 3.4, "inkt": ["765843", "634e3e"], "kras": [11, "groot"]},
	"radenbord": {"hel": -0.5, "c": 43.2, "ruim": 1.8, "inkt": ["6f5942"], "kras": [18, "groot"]},
	"bijenbord": {"hel": 0.5, "c": 19.6, "ruim": 2.0, "inkt": ["7e5d46"], "kras": [14, "groot"]},
	"boombordje": {"hel": -0.5, "c": 37.0, "ruim": 2.0, "inkt": ["9a7450"], "kras": [9, "groot"]},
	"topbord": {"hel": 0.5, "c": 21.8, "ruim": 2.3, "inkt": ["413464"], "kras": [13, "groot"]},
	# de borden met een letter te weinig en die van jou, uit aflevering 2 tot 5: vreemd_bord()
	"brilbord": {"hel": -0.5, "c": 55.6, "cc": [55.6, 65.4, 75.4], "ruim": 3.8, "inkt": ["7e5d46", "7a5b45", "edb952", "fff6cc", "ead0a5", "f1d6aa"], "x": [24, 50], "kras": [31, "groot"]},
	"mutsbord": {"hel": -0.5, "c": 82.3, "ruim": 3.6, "inkt": ["7e5d46", "7a5b45", "edb952", "fff6cc"], "x": [57, 85], "kras": [64, "groot"]},
	"botbord": {"hel": 0.5, "c": 9.8, "cc": [9.8, 20.0], "ruim": 3.8, "inkt": ["7e5d46", "7a5b45", "edb952", "fff6cc", "f2dab3", "f1d6aa"], "x": [11, 50], "kras": [17, "groot"]},
	"soepbord": {"hel": -0.5, "c": 61.5, "cc": [61.5, 71.4], "ruim": 3.8, "inkt": ["7e5d46", "7a5b45", "edb952", "fff6cc", "ead0a5"], "x": [42, 67], "kras": [48, "groot"]},
	"bord_a": {"hel": 0.5, "c": 7.0, "ruim": 1.9, "inkt": ["64493d", "56422d", "634e3e"], "x": [3, 25], "kras": [5, "groot"]},
	"bord_b": {"hel": 0.5, "c": -3.0, "ruim": 1.9, "inkt": ["64493d", "56422d", "634e3e"], "x": [23, 45], "kras": [25, "groot"]},
	"bord_c": {"hel": 0.5, "c": -3.0, "ruim": 1.9, "inkt": ["64493d", "56422d", "634e3e"], "x": [23, 45], "kras": [25, "groot"]},
	"bord_d": {"hel": 0.5, "c": -3.0, "ruim": 1.9, "inkt": ["64493d", "56422d", "634e3e"], "x": [23, 45], "kras": [25, "groot"]},
	"zolderbrief": {"hel": -0.5, "c": 16.1, "ruim": 1.9, "inkt": ["826eb0"], "kras": [6, "klein"]},
}
const KRAS := {
	"groot": [[0, 0], [2, 0], [4, 0], [1, 1], [2, 1], [3, 1], [1, 2], [2, 2], [3, 2],     [7, 0], [8, 0], [10, 0], [11, 0], [7, 1], [8, 1], [9, 1], [10, 1], [11, 1], [8, 2], [9, 2], [10, 2], [9, 3]],
	"klein": [[0, 0], [2, 0], [0, 1], [1, 1], [2, 1],     [4, 0], [6, 0], [4, 1], [5, 1], [6, 1], [5, 2]],
	"staand": [[0, 0], [2, 0], [4, 0], [1, 1], [2, 1], [3, 1], [1, 2], [2, 2], [3, 2],     [0, 5], [1, 5], [3, 5], [4, 5], [0, 6], [1, 6], [2, 6], [3, 6], [4, 6], [1, 7], [2, 7], [3, 7], [2, 8]]}

## De plaat van een bord, met de eerste regel weg en een krasje op die plek.
static func leeg_bord(pl: Art.Plaat, r: Dictionary) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	img.convert(Image.FORMAT_RGBA8)
	if r.has("ook"): img = leeg_bord(Art.Plaat.new(img, pl.dx, pl.dy), r.ook).img
	var hel: float = r.hel
	var inkt: Array = r.get("inkt", []).map(func(h): return Color(h))
	var op := func(x: int, y: int) -> bool: return (not r.has("x") or (x >= r.x[0] and x <= r.x[1])) and r.get("cc", [r.c]).any(func(c0): return absf(y - hel * x - float(c0)) <= float(r.get("ruim", 0.0)))
	var is_inkt := func(c: Color) -> bool: return inkt.any(func(k): return absf(k.r - c.r) + absf(k.g - c.g) + absf(k.b - c.b) < 0.15)
	var oud: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if not op.call(x, y) or not is_inkt.call(oud.get_pixel(x, y)): continue
			for k in range(1, 7):                                  # de kleur van het bord vlak boven of onder de regel
				var gevonden := false
				for q: int in [y - k, y + k]:
					if q < 0 or q >= img.get_height(): continue
					var c := oud.get_pixel(x, q)
					if c.a < 0.9 or is_inkt.call(c): continue
					img.set_pixel(x, y, c)
					gevonden = true
					break
				if gevonden: break
	var kx: int = r.kras[0]
	var ky := roundi(float(r.c) + hel * kx - (1.5 if r.kras[1] != "staand" else 4.0))
	for q: Array in KRAS[r.kras[1]]:
		var x: int = kx + q[0]
		var y: int = ky + q[1] + (roundi((9.0 if r.kras[1] == "groot" else 5.0) * hel) if q[0] > (6 if r.kras[1] == "groot" else 3) and r.kras[1] != "staand" else roundi(2.0 * hel))
		if x >= img.get_width() or y >= img.get_height() or img.get_pixel(x, y).a < 0.5: continue
		var c := img.get_pixel(x, y)
		img.set_pixel(x, y, c.lightened(0.55) if c.v < 0.72 and c.b > c.r and c.v < 0.71 else c.darkened(0.42))
	return Art.Plaat.new(img, pl.dx, pl.dy)

## In bouw(): M.krasje(e, "tuinbord") geeft het ding tuinbord het nieuwe beeld tuinbord_kras.
static func krasje(e, id: String) -> void:
	if not e.p.dingen.any(func(d): return d.id == id):             # het havenbord zit met zet() in de plek
		for s: Array in e.p._spullen:
			if s[0] != id: continue
			e.p.platen[id] = e.p._plaat(id, s[3].get("p", {}))
			e.p.dingen.append({"id": id, "x": s[1], "z": s[2], "y": s[3].get("y", 0), "d": s[3].get("d", 0), "ver": false, "beeld": [id]})
			break
	for d: Dictionary in e.p.dingen:
		if d.id != id: continue
		var pl := leeg_bord(e.p.platen[d.beeld[0]], BORD[id])
		e.p._eigen_modellen["kras_" + id] = func(_p := {}) -> Art.Plaat: return pl
		e.bij(id, [[id + "_kras", "kras_" + id]])
		return
	push_error("krasje: geen ding " + id)

## Hetzelfde voor een bord dat uit een eerdere aflevering blijft staan (atlas dal, dal3, dal4 of dal5): zijn plaat wordt uit dat vel gehaald.
static func vreemd_bord(e, id: String, atlas: String, plaat: String) -> void:
	if e.jaar != "": return
	var pad := "res://../../spel/beeld/" + atlas
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen.get(plaat, {})
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	img.convert(Image.FORMAT_RGBA8)
	if q.is_empty(): return
	var pl := leeg_bord(Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy), BORD[id])
	e.platen["afl6"][id + "_kras"] = pl
	e.nieuw.get_or_add(id, []).append(id + "_kras")

## De toestand die erbij hoort.
static func krasstand(ids: Array) -> Dictionary:
	var uit := {}
	for id: String in ids: uit[id] = [{"als": ["niet", "woorden_thuis"], "beeld": id + "_kras"}]
	return uit
