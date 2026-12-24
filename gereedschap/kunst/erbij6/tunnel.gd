# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oude tunnel in aflevering 6. Drie hobbels: de kar slaapt dwars over het pad, het donker, en dan een gat in een berg verse aarde, links achter de hoop steen met het houweel.
## Eerst zo groot als Komma, daarna een ronde deur: de weg naar het hol. Het houweel staat helemaal opzij, zodat er niets voor de deur staat. En de slang heeft nu echt een das.
const M := preload("res://erbij6/_modellen.gd")
const Tunnel := preload("res://plekken/tunnel/modellen.gd")
const Hol := preload("res://plekken/hol/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")

const WEG := ["sjaal"]                                           ## de rood-gele das hangt niet meer aan de balk: de slang heeft hem om
const LEVEND := ["lichtjes"]
const GAT := [68, 258]                                            ## rechts van de hoop steen met het houweel: de ronde deur is helemaal te zien

static func tabel() -> Dictionary:
	return M.tabel().merged({"kar_dwars": kar_dwars, "gat6": gat, "lichtjes": lichtjes, "slang_das": slang_das})

static func bouw(e) -> void:
	M.krasje(e, "tunnelbord")
	var q: Vector2 = e.p.voxel(66, 295)
	e.ding("kar_dwars", [["kar_dwars", "kar_dwars", {}], ["kar_dwars_wakker", "kar_dwars", {"ogen": 1}]], q.x, q.y, {"wanneer": ["niet", "kar_weg"]})
	e.staat_in_de_weg("kar_dwars", [58, 104, 80, 129])
	e.bij("kar", [["leeg", "niets"]])
	e.dingen.append({"id": "houweel", "atlas": "", "plaat": "houweel", "x": 74, "z": 143, "y": 0, "d": 0.1, "ver": false, "beeld": ["houweel"], "ms": 0, "lus": false})
	q = e.p.voxel(GAT[0], GAT[1])
	e.ding("gat", [["gat_leeg", "niets"], ["gat_klein", "gat6", {}], ["gat_groot", "gat6", {"groot": true}]], q.x, q.y, {"schaduw": false, "vlak": [34, 192, 64, 66], "blok": [41, 82, 60, 101]})
	# drie dingen om naar te kijken: het beeld is er al, vast in de plaat. (De kar op het spoor is het ding `kar`.)
	e.tikvlak("wei", [44, 108, 34, 30])                               # het stukje wei in de boog
	e.tikvlak("rails", [98, 158, 56, 38])                             # het spoor in het midden, voor de wissel
	e.tikvlak("kristal", [204, 112, 38, 40])                          # het rechter spoor met de kristallen; daar loopt nu niemand in
	q = e.p.voxel(116, 250)
	e.ding("kiezels", [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["niet", "woorden_thuis"]})
	e.bij("slang", [["slang_das#0", "slang_das", {"beeld": 0}], ["slang_das#1", "slang_das", {"beeld": 1}], ["slang_das#2", "slang_das", {"beeld": 2}], ["slang_das#3", "slang_das", {"beeld": 3}]])
	e.ding("lichtjes", [["tunnellicht#0", "lichtjes", {"beeld": 0}], ["tunnellicht#1", "lichtjes", {"beeld": 1}],
		["tunnellicht_1", "lichtjes", {"stap": 1}], ["tunnellicht_2", "lichtjes", {"stap": 2}], ["tunnellicht_3", "lichtjes", {"stap": 3}]], 60, 60, {"d": 2900, "lus": 2, "ms": 520, "schaduw": false, "als": "licht_aan"})

static func gegevens() -> Dictionary:
	return {
		"staan": {"speler": [70, 84, 0], "maatje": [99, 113, 3], "steen": [87, 79, 0], "gast": [98, 68, 3]}, "eigen_zit": ["steen"],
		"uitgangen": [{"id": "hol", "naar": "hol", "vlak": [40, 196, 54, 62], "loop": [70, 94], "richting": "links"}],
		"blok_ook": ["gat"], "niet_samen": ["kar_dwars", "lichtjes"],
		"toestanden": M.krasstand(["tunnelbord"]).merged({"kar": [{"als": ["niet", "kar_weg"], "beeld": "leeg"}],
			"gat": [{"als": "gat_groot", "beeld": "gat_groot"}, {"als": "gat_open", "beeld": "gat_klein"}, {"beeld": "gat_leeg"}], "slang": [{"beeld": "slang_das#0"}]}),
		"grapjes": [
			{"id": "slang", "ding": "slang", "geluid": "zucht", "zin": "Ik ben geen das. Maar ik heb er nu wel één.",
				"doet": [{"beeld": "slang_das#1", "ms": 350}, {"beeld": "slang_das#2", "ms": 600}, {"beeld": "slang_das#3", "ms": 160}, {"beeld": "slang_das#2", "ms": 160}, {"beeld": "slang_das#3", "ms": 160}, {"beeld": "slang_das#2", "ms": 900}, {"beeld": "slang_das#1", "ms": 350}, {"beeld": "slang_das#0", "ms": 100}],
				"derde_zin": "Hij past. Op een puntje na. Dat is mijn staart.", "derde": [{"schud": 2}, {"beeld": "slang_das#1", "ms": 300}, {"beeld": "slang_das#2", "ms": 1300}, {"geluid": "gaap"}, {"beeld": "slang_das#1", "ms": 300}, {"beeld": "slang_das#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "de kar slaapt dwars", "beeld": {"kar": "leeg", "tunnelbord": "tunnelbord_kras", "slang": "slang_das#0"}, "met": ["kar_dwars"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "licht aan, klein gat", "beeld": {"gat": "gat_klein", "tunnelbord": "tunnelbord_kras", "slang": "slang_das#2"}, "met": ["lichtjes"], "weg": ["kar_dwars"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "groot gat: naar het hol", "beeld": {"gat": "gat_groot", "tunnelbord": "tunnelbord_kras", "slang": "slang_das#0"}, "met": ["lichtjes"], "weg": ["kar_dwars"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]}]

# ------------------------------------------------------------------ modellen

## De kar, een kwartslag gedraaid en een beetje scheef: hij slaapt met zijn neus naar ons toe, dwars over het pad.
static func kar_dwars(p := {}) -> Array:
	var v := Vorm.draai(Tunnel.kar_voxels(int(p.get("ogen", 0))))
	for q in v: q["z"] += 0
	for q in [[13, 6, 2], [-12, 8, 1], [11, -9, 1]]: Vorm.ell(v, q[0], 0.6, q[1], 1.4 + q[2] * 0.4, 1.2, 1.5 + q[2] * 0.3, Palet.ROTS[3])
	return v

## Een berg verse aarde tegen de wand met een rond gat erin. klein: zo groot als Komma; groot: een ronde deur, met een lijst van wortel en warm licht erachter.
static func gat(p := {}) -> Art.Plaat:
	var groot: bool = p.get("groot", false)
	var A := [Color("#C99B78"), Color("#B38366"), Color("#9A6D59"), Color("#80584D"), Color("#694844"), Color("#543B3E")]
	var t := Penseel.new(76, 74)
	t.vh([[2, 66], [0, 40], [6, 22], [18, 10], [32, 5], [46, 9], [58, 22], [66, 42], [72, 66], [60, 70], [30, 71], [10, 70]], A, {"toon": 2})
	t.verf(Rect2i(0, 0, 76, 74), func(x: int, y: int, c: Color):
		var n := Ruis.vlek(x, y * 1.4, 9.0, 6)
		var b := Ruis.vlek(x + 2.0, (y - 2.0) * 1.4, 9.0, 6)
		var h := 2.1 + (n - b) * 5.0 + (y - 30) * 0.018 - (x - 30) * 0.014 + (0.3 if (x + y) % 2 else 0.0)
		if Ruis.heel(x >> 1, y >> 1, 9) % 37 == 0: return Palet.ROTS[2]
		return A[clampi(int(h), 0, 5)] if c.v > 0.36 else c)
	var m := Vector2(34, 45)
	var r := Vector2(20.0, 22.5) if groot else Vector2(8.6, 9.0)        # minstens zo wijd als het gat vlak daarvoor al groeide
	if not groot: m = Vector2(33, 58)
	t.ov(m.x, m.y, r.x + 3.0, r.y + 3.0, Palet.HOUT if groot else A, {"toon": 3 if groot else 3})
	t.ov(m.x, m.y, r.x, r.y, [Color("#40304F"), Color("#40304F"), Color("#40304F")], {"toon": 1, "glad": true})
	if groot:
		t.ov(m.x + 1, m.y + 1.5, r.x * 0.80, r.y * 0.80, [Color("#5C3F48")], {"toon": 0, "glad": true, "lijn": false})
		t.ov(m.x + 1.5, m.y + 2, r.x * 0.60, r.y * 0.62, [Color("#7F5849")], {"toon": 0, "glad": true, "lijn": false})
		t.ov(m.x + 2, m.y + 2, r.x * 0.42, r.y * 0.44, [Color("#D9A660")], {"toon": 0, "glad": true, "lijn": false})
		t.ov(m.x + 2, m.y + 1.5, r.x * 0.26, r.y * 0.28, [Palet.LICHT], {"toon": 0, "glad": true, "lijn": false})
		t.vh([[m.x - 9, 67], [m.x + 9, 67], [m.x + 5, 56], [m.x - 1, 56]], [Color("#B38366")], {"toon": 0, "glad": true, "lijn": false})
		for i in 9:
			var h := PI + PI * i / 8.0
			t.stip([[int(m.x + cos(h) * (r.x + 1.6)), int(m.y + sin(h) * (r.y + 1.6))]], Palet.HOUT[1])
	else:
		for i in 11:                                             # een randje losse aarde
			var h := TAU * i / 11.0
			t.ov(m.x + cos(h) * (r.x + 2.0), m.y + sin(h) * (r.y + 1.6), 2.4, 1.9, A, {"toon": 1 + i % 2})
	for q in [[8, 68, 4], [18, 70, 3], [50, 70, 4], [62, 67, 5], [70, 69, 3]]: t.ov(q[0], q[1], q[2], q[2] * 0.7, A, {"toon": 1 + int(q[0]) % 3, "bol": true})
	for q in [[14, 14, 7], [44, 9, 9], [56, 21, 6]]:
		for y in q[2]: t.stip([[q[0] + roundi(sin(y * 0.7 + q[0]) * 1.3), q[1] - 5 + y]], Palet.HOUT[2])
	return M.op_schaduw(_plaat(t, -36, -68), [Vector2(-8, 0), Vector2(14, 1)], Vector2(24, 6))

static func _plaat(t: Penseel, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(t.klaar(), dx, dy)

## Alles wat licht geeft als de ogen hun lampje aandoen: glimwormen op de balken, vuurvliegjes, een kikker met een lantaarn op de pot, en de paddenstoelen. Over het hele beeld.
## stap 1 tot 3: ze gaan een voor een aan. Eerst alleen de kikker, dan een paar vliegjes en een glimworm erbij, dan de hele linkerkant.
const STAP := [Rect2i(), Rect2i(40, 140, 40, 40), Rect2i(40, 50, 105, 175), Rect2i(0, 40, 160, 320)]
static func lichtjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var stap := int(p.get("stap", 0))
	var mag := func(x: int, y: int) -> bool: return stap == 0 or STAP[stap].has_point(Vector2i(x, y))
	const O := Vector2i(160, 230)                               # waar voxel (60, 60) van de tunnel ligt
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var gloed := func(x: int, y: int, r: float, kl: Color, sterk: float) -> void:
		for dy in range(-ceili(r), ceili(r) + 1):
			for dx in range(-ceili(r), ceili(r) + 1):
				var d := Vector2(dx, dy).length() / r
				if d > 1.0 or x + dx < 0 or y + dy < 0 or x + dx >= 270 or y + dy >= 360: continue
				var a := sterk * (1.0 if d < 0.4 else (0.55 if d < 0.72 or (dx + dy) % 2 == 0 else 0.28))
				var oud := img.get_pixel(x + dx, y + dy)
				if oud.a < a: img.set_pixel(x + dx, y + dy, Color(kl, a))
	var druk := func(rijen: Array, x: int, y: int, eigen: Dictionary) -> void:
		var q := Teken.vel(rijen, eigen).img
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x, y))
	var i := 0
	for q in [[24, 78], [58, 60], [96, 40], [128, 26], [186, 50], [222, 66], [252, 82], [12, 128], [262, 128]]:      # glimwormen op de balken
		if not mag.call(q[0], q[1]): i += 1; continue
		var aan := (i + k) % 3 != 0
		if aan: gloed.call(q[0] + 1, q[1] + 1, 12.0, Palet.LICHT, 0.6)
		druk.call([".kkk.ll", "kKkKlll", ".s.s.l."], q[0] - 4, q[1], {"k": Palet.AARDE[4], "K": Palet.AARDE[3], "l": Palet.LICHT if aan else Palet.LICHT_D, "s": Palet.AARDE[5]})
		i += 1
	for q in [[120, 92], [84, 214], [136, 168], [176, 150], [246, 176], [150, 236], [216, 262], [110, 300], [70, 246], [186, 316], [236, 236], [140, 126]]:      # vuurvliegjes
		if not mag.call(q[0], q[1]): i += 1; continue
		var x: int = q[0] + ((i * 3 + k * 4) % 5) - 2
		var y: int = q[1] - (3 if (i + k) % 2 else 0)
		gloed.call(x, y, 8.0, Palet.LICHT, 0.62)
		druk.call(["w.w", ".k.", ".l.", ".l."] if (i + k) % 2 else ["...", "wkw", ".l.", ".l."], x - 1, y - 2, {"w": M.WIT[0], "k": Palet.AARDE[5], "l": Palet.LICHT})
		i += 1
	gloed.call(60, 157, 22.0 if k == 0 else 20.0, Palet.LICHT_D, 0.55)                                      # de kikker met zijn lantaarn, op het emmertje
	druk.call([
		".ww...ww......", "wkkw.wkkw.hhh.", "wkkwgwkkw.h.h.", "ggggggggg.hhh.", "gGGGGGGGg.lll.", "ggggggggggGll.", "ghhhhhhhg.lll.", ".ghhhhhg..hhh.", "gg.....gg....."],
		48, 150, {"w": M.WIT[0], "k": M.OOG, "g": Palet.LOOF[3], "G": Palet.LOOF[5], "h": Palet.LOOF[1], "l": Palet.LICHT})
	for q in [[14, 330, 20], [34, 344, 16], [250, 340, 18], [262, 326, 12]]: if mag.call(q[0], q[1]): gloed.call(q[0], q[1], float(q[2]) + k * 2.0, Palet.MINT[1], 0.5)      # paddenstoelen
	for q in [[244, 334], [256, 326], [264, 338]]: if mag.call(q[0], q[1]): druk.call(["..mm..", ".mMmm.", "mmmmMm", "..ww..", "..ww.."], q[0], q[1], {"m": Palet.MINT[1], "M": M.WIT[0], "w": Palet.LICHT})
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), uit.position.x - O.x, uit.position.y - O.y)

## De blauw-witte slang met de rood-gele das van de balk om. 0 hij hangt stil en alleen een puntje staart steekt eruit; 1 tot 3 hij kijkt, knikt en steekt zijn tong uit.
static func slang_das(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = Tunnel.slang({"beeld": k})
	var r: Color = Palet.ROOD[2]
	var g: Color = Palet.GEEL[1]
	if k == 0:
		var zo: Array = []
		for q in v:                                              # de das ligt om hem heen, van boven tot bijna onderaan
			if q["y"] >= -9: zo.append({"x": q["x"] + 0, "y": q["y"], "z": q["z"] + 1, "k": (r if posmod(int(q["y"]) + 40, 8) < 4 else g)})
		var laag := 99
		for q in zo: laag = mini(laag, q["y"])
		for x in 5: zo.append({"x": x, "y": laag - 1, "z": 5, "k": g if x % 2 else r})
		v.append_array(zo)
		return v
	# een das om zijn hals: een ring, een knoop en twee slippen
	var m: Vector3 = Vector3(2, 5, 13) if k > 1 else Vector3(2, 3, 11)
	for x in range(-1, 6):
		for z in range(-2, 3):
			for y in 3: if x in [-1, 5] or absi(z) == 2: v.append({"x": x, "y": int(m.y) + y, "z": int(m.z) + z, "k": r if (x + z + 20) % 3 else g})
	for y in 9: Vorm.bx(v, 3, int(m.y) - y, int(m.z) + 3, 3, 1, 1, r if y % 4 < 2 else g)
	for y in 6: Vorm.bx(v, 0, int(m.y) - y, int(m.z) + 3, 2, 1, 1, g if y % 4 < 2 else r)
	return v
