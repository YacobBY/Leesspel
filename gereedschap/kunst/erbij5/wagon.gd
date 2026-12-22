# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jouw wagon in aflevering 5: twee brieven op de vlonder, het hoopje ligt nu naast de trede, en in de ochtend erna wat jouw vierde regel erbij zet.
const M := preload("res://erbij5/_modellen.gd")
const Wagon := preload("res://plekken/wagon/modellen.gd")
const Moeras := preload("res://plekken/moeras/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const WEG := ["hoopje"]
const LEVEND := ["waskom", "tekening", "lelieblad5"]
const REGELS := {"alle": {"kaal": ["bordje", "waskom", "tekening", "lelieblad5"]}, "winter": {"dun": {"bordje": 0.6}}}

static func tabel() -> Dictionary:
	return M.tabel().merged({"brief_stoep": brief_stoep, "tekening": tekening, "lelieblad5": lelieblad, "bord5": bord5, "waskom": waskom, "kuil5": kuil, "bloem_deur": bloem_deur})

static func bouw(e) -> void:
	var q: Vector2 = e.v(71, 260)
	e.ding("brief_boem", [["brief_stoep", "brief_stoep", {}], ["brief_stoep_open", "brief_stoep", {"open": true}]], q.x, q.y, {"schaduw": false, "d": -4, "vlak": [54, 243, 34, 34], "als": ["niet", "dag_klaar"]})
	q = e.v(178, 291)
	e.ding("brief_hik", [["brief_stoep_b", "brief_stoep", {"kant": 1}], ["brief_stoep_b_open", "brief_stoep", {"kant": 1, "open": true}]], q.x, q.y, {"schaduw": false, "d": -4, "vlak": [161, 275, 34, 34], "als": ["niet", "dag_klaar"]})
	# --- aan de wand boven de plank, en op de plank
	e.ding("tekening_steen", [["tekening_heel", "tekening", {"heel": true}], ["tekening_steen", "tekening", {}]], 32, 58, {"atlas": "dal5", "y": 26, "d": 2, "schaduw": false, "vlak": [66, 106, 34, 34]})
	e.ding("lelieblad", [["lelieblad", "lelieblad5"], ["lelieblad#1", "lelieblad5", {"beeld": 1}], ["lelieblad#2", "lelieblad5", {"beeld": 2}]], 34, 55.5, {"atlas": "dal5", "y": 27, "d": 9, "schaduw": false, "als": "bord_klaar"})
	e.ding("bord_d", [["bord_d#0", "bord5", {"glans": 0}], ["bord_d#1", "bord5", {"glans": 1}], ["bord_d#2", "bord5", {"glans": 2}]], 144, 85, {"atlas": "dal5", "lus": 3, "ms": 900, "als": "bord_klaar"})
	# --- wat jouw regel doet
	e.ding("waskom", _reeks("waskom", "waskom", 5), 61, 61, {"atlas": "dal5", "y": 8, "d": 5, "schaduw": false, "als": ["of", "regel_bad", ["en", ["dal", "bord5"], ["dal", "bord5", "bad"]]]})
	e.ding("kuilen", [["kuil5_a", "kuil5", {}], ["kuil5_schep", "kuil5", {"beeld": 1}]], e.v(226, 294).x, e.v(226, 294).y, {"atlas": "dal5", "d": -8, "schaduw": false, "als": ["of", "regel_schat", ["en", ["dal", "bord5"], ["dal", "bord5", "schat"]]]})
	e.ding("kuil_2", [["kuil5_b", "kuil5", {"kleur": 1}]], e.v(98, 326).x, e.v(98, 326).y, {"atlas": "dal5", "d": -8, "schaduw": false, "als": ["of", "regel_schat", ["en", ["dal", "bord5"], ["dal", "bord5", "schat"]]]})
	e.ding("kuil_3", [["kuil5_c", "kuil5", {"kleur": 2}]], e.v(142, 337).x, e.v(142, 337).y, {"atlas": "dal5", "d": -8, "schaduw": false, "als": ["of", "regel_schat", ["en", ["dal", "bord5"], ["dal", "bord5", "schat"]]]})
	# --- van eerder
	e.ding("hoopje", [["hoopje_trede", "hoopje"]], e.v(205, 269).x, e.v(205, 269).y, {})
	e.ding("bloem_deur", [["bloem_deur", "bloem_deur"]], 97.5, 57, {"y": 8, "d": 40, "schaduw": false, "als": ["dal", "geheim", "zwijg"]})
	e.ding("pan", [["pan#0", "pan", {"beeld": 0}], ["pan#1", "pan", {"beeld": 1}], ["pan#2", "pan", {"beeld": 2}]], e.v(108, 228).x, e.v(108, 228).y, {"lus": 3, "ms": 300, "als": ["en", ["dal", "bord2", "soep"], ["niet", "slot_klaar"]]})
	# --- post en regen
	q = e.v(104, 327)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])
	M.plas(e, 214, 299)

static func _reeks(naam: String, model: String, n: int) -> Array: return range(n).map(func(k): return ["%s#%d" % [naam, k], model, {"beeld": k}])

static func gegevens() -> Dictionary:
	return {
		"staan": {"mat": [92, 80, 3]}, "eigen_zit": ["mat"],
		"niet_samen": ["theepot", "bed_uit", "kuilen", "kuil_2", "kuil_3", "plas"],
		"toestanden": {
			"brief_boem": [{"als": "las_boem", "beeld": "brief_stoep_open"}], "brief_hik": [{"als": "las_hik", "beeld": "brief_stoep_b_open"}],
			"tekening_steen": [{"als": "steen_gezet", "beeld": "tekening_heel"}, {"beeld": "tekening_steen"}],
			"brievenhoop": [{"als": "rijm_goed", "beeld": "brievenpap"}, {"beeld": "brievenhoop"}]},
		"grapjes": [
			M.hoopgrap(), M.plasgrap(),
			# er zit een kikker in je bad; de derde keer spuit hij als een fontein
			{"id": "waskom", "ding": "waskom", "geluid": "kwaak", "zin": "Dit bad is bezet.", "doet": [{"beeld": "waskom#1", "ms": 500}, {"beeld": "waskom#0", "ms": 160}, {"geluid": "kwak"}, {"beeld": "waskom#1", "ms": 400}, {"beeld": "waskom#0", "ms": 100}],
				"derde_zin": "Ik ben nu een fontein.", "derde": [{"beeld": "waskom#2", "ms": 500}, {"geluid": "plonsje"}, {"beeld": "waskom#3", "ms": 220}, {"beeld": "waskom#4", "ms": 220}, {"beeld": "waskom#3", "ms": 220}, {"deeltjes": "druppel"}, {"beeld": "waskom#4", "ms": 500}, {"beeld": "waskom#0", "ms": 100}]},
			{"id": "kuilen", "ding": "kuilen", "geluid": "graaf", "zin": "Hier lag de schat. Bijna.", "doet": [{"beeld": "kuil5_schep", "ms": 300}, {"beeld": "kuil5_a", "ms": 200}, {"beeld": "kuil5_schep", "ms": 300}, {"deeltjes": "stof"}, {"beeld": "kuil5_a", "ms": 100}]}]}

const STANDEN := [
	{"naam": "er valt post op je stoep", "met": ["brief_boem", "brief_hik", "brievenhoop", "bloem_deur", "pan", "steen"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_steen"},
		"dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"], ["leeuw", "gast2"]]},
	{"naam": "alleen, brieven open", "kleur": "goud", "met": ["brief_boem", "brief_hik", "brievenhoop"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_steen", "brief_boem": "brief_stoep_open", "deur": "deur_goud"},
		"dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "ochtend: bad, mat", "kleur": "rood", "met": ["bord_d", "lelieblad", "waskom", "plas"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_heel", "deur": "deur_rood"},
		"dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["poes@dommel", "mat", "slaaptA"]]},
	{"naam": "ochtend: schat", "met": ["bord_d", "lelieblad", "kuilen", "kuil_2", "kuil_3"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_heel"},
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "winter, avond (later)", "jaar": "winter", "avond": true, "met": ["bord_d", "lelieblad", "kuilen", "kuil_2", "kuil_3", "waskom"], "weg": ["brievenhoop"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_heel"},
		"dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]

# ------------------------------------------------------------------ modellen

## Een brief op de vlonder, dicht of open; kant 1 is het spiegelbeeld, met een natte hoek.
static func brief_stoep(p := {}) -> Art.Plaat:
	var img := Image.create_empty(44, 30, false, Image.FORMAT_RGBA8)
	for y in range(8, 26): for x in range(4, 38): if Vector2((x - 20) / 16.0, (y - 18) / 6.0).length() < 1.0: img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.20))
	var een: bool = p.get("kant", 0) == 1
	M.brief(img, 22, 15, 0.25 if een else 2.85, "rood" if een else "room", 9.6 if p.get("open", false) else 10.4, p.get("open", false), 2)
	for y in 30:                                                          # de natte hoek
		for x in 44:
			var d := Vector2((x - (34 if een else 12)) / 7.0, (y - 18) / 4.0).length() + (Ruis.punt(x >> 1, y, 4) - 0.5) * 0.4
			if d < 1.0 and img.get_pixel(x, y).a > 0.9: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Palet.BLAUW[3], 0.38))
	return Art.Plaat.new(img, -22, -16)

## Een tekening aan de linker wand (die loopt in beeld naar rechtsboven): een slaapsteen met een blauwe krul en een hap uit de rechterkant. heel: de steen staat ertegenaan en vult de hap.
static func tekening(p := {}) -> Art.Plaat:
	var heel: bool = p.get("heel", false)
	var img := Image.create_empty(30, 34, false, Image.FORMAT_RGBA8)
	const O := Vector2i(4, 24)
	var zet := func(a: int, h: int, k: Color) -> void: M._zet(img, O.x + a, O.y - h - a / 2, k)          # a naar rechts langs de wand, h omhoog
	for a in 19:
		for h in 15:
			var rand := a in [0, 18] or h in [0, 14]
			zet.call(a, h, Palet.STEEN[3] if rand else (Palet.STEEN[0] if h > 1 else Palet.STEEN[1]))
	for a in range(2, 17):                                                 # de steen: een ronde bult met een plat onderkantje
		for h in range(2, 13):
			var d := pow(absf((a - 8.5) / 7.2), 2.6) + pow(maxf(0.0, (h - 4.0) / 8.0), 2.4)
			if d > 1.0: continue
			var hap := Vector2(a - 16.0, h - 7.0).length() < 5.2
			if hap: continue
			var rand := d > 0.70 or h == 2 or Vector2(a - 16.0, h - 7.0).length() < 6.2
			zet.call(a, h, Palet.STEEN[5] if rand else Palet.STEEN[2])
	for q in [[4, 7], [5, 8], [6, 9], [7, 9], [8, 9], [9, 8], [9, 7], [8, 6], [7, 6], [10, 9]]: zet.call(q[0], q[1], Palet.BLAUW[4])        # de windkrul
	for q in [[5, 5], [6, 5], [4, 5]]: zet.call(q[0], q[1], Palet.STEEN[5])                                                                  # hij slaapt
	for q in [[9, 13], [9, 12], [10, 13], [10, 12]]: zet.call(q[0], q[1], Palet.ROOD[2 if q[1] == 13 else 3])
	if heel:                                                               # de echte steen, hoekig, op de plank
		for a in range(10, 22):
			for h in range(1, 13):
				var d := maxf(absf(a - 15.6) / 5.6, absf(h - 6.4) / 5.6)
				if d > 1.0 or a + h < 13 or a - h > 17 or a + h > 30: continue
				var rand := d > 0.84 or a + h < 14 or a - h > 16 or a + h > 29
				zet.call(a, h, Palet.STEEN[5].darkened(0.15) if rand else (Palet.ROTS[0] if h > 9 else (Palet.ROTS[1] if a < 18 else Palet.ROTS[2])))
		for q in [[11, 9], [12, 10], [13, 10], [14, 10], [15, 9], [15, 8], [14, 7]]: zet.call(q[0], q[1], Palet.BLAUW[3])                      # de krul loopt door
		for q in [[12, 5], [13, 5], [15, 5], [16, 5], [17, 5]]: zet.call(q[0], q[1], Palet.STEEN[5])                                          # het woord
	return Art.Plaat.new(img, -O.x - 9, -O.y + 1)

## Een rond groen blad met een druppel erop; 1 de druppel rolt, 2 hij glimt.
static func lelieblad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"a": Palet.LOOF[1], "b": Palet.LOOF[2], "c": Palet.LOOF[4], "d": Palet.LOOF[6], "w": Palet.WATER[1], "W": Palet.WATER[4], "o": Color.WHITE}
	var r: Array = ["...ddddd...", ".ddbbbbddd.", "dbbbcbbcbbd", "dbcbbcbcbbd", "dbbcbcbbbdd", "dcccbbcd...", "dbbcbcbbbdd", "dbcbbcbcbbd", "dbbbcbbcbbd", ".ddbbbbddd.", "...ddddd..."]
	var pl := Teken.vel(r, kl, -5, -10)
	var q: Vector2i = [Vector2i(3, 2), Vector2i(3, 5), Vector2i(3, 2)][k]
	for d in [[0, 0, "o" if k != 1 else "w"], [1, 0, "w"], [0, 1, "w"], [1, 1, "W"]]: pl.img.set_pixel(q.x + d[0], q.y + d[1], kl[d[2]])
	return pl

## Het vierde bord: als de andere, met een kleine druppel in de hoek geverfd.
static func bord5(p := {}) -> Array:
	var v: Array = Wagon.bordje({"bord": true, "glans": p.get("glans", 0)})
	Vorm.verf(v, -4, 6, 9, 15, 2, 2, Palet.HOUT[1])
	var g: int = p.get("glans", 0)
	for q in [[14, -4, 1], [14, 3, 5], [12, -4, 0], [12, 2, 4], [10, -4, 1]]:
		for x in range(q[1], q[2] + 1): Vorm.verf(v, x, x, q[0], q[0], 2, 2, Palet.GEEL[0] if posmod(x * 2 + q[0] + g * 3, 9) == 0 else Palet.HOUT[5])
	for q in [[4, 11, 2], [4, 10, 3], [5, 10, 4]]: Vorm.verf(v, q[0], q[0], q[1], q[1], 2, 2, Palet.BLAUW[q[2]])
	for x in [-5, 6]: Vorm.verf(v, x, x, 15, 15, 2, 2, Palet.GEEL[4])
	return v

## Een witte waskom op een krukje. 0 er kijkt een kikker over de rand, 1 zijn keel bol en zijn ogen dicht, 2 hij hapt water, 3 en 4 hij spuit.
static func waskom(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = M.kruk({"h": 4, "r": 3.4})
	for x in range(-5, 6):
		for z in range(-5, 6):
			var d := Vector2(x, z).length()
			for y in 5:
				var r := 2.8 + 1.9 * sqrt(y / 4.0)
				if d > r + 0.2 or d < r - 1.2 and y > 0 and y != 3: continue
				var rand := d >= r - 1.2
				v.append({"x": x, "y": 5 + y, "z": z, "k": (WIT[0] if y != 4 else Palet.BLAUW[2]) if rand else Palet.WATER[1]})
	var pl: Art.Plaat = M.ruim(Art.bak(v), 6, 24, 6, 0)
	var g: Array = Moeras.GROOT
	var kl := {"g": g[1], "l": g[0], "d": g[2], "D": g[3], "w": Color.WHITE, "k": M.OOG, "r": Palet.ROZE[4], "p": Palet.ROZE[2], "s": Color.WHITE, "b": Palet.BLAUW[1]}
	var kop: Array = [["..DDDD.....DDDD..", ".DlwwwD...DlwwwD.", ".DwwkkD...DwwkkD.", ".DwwkkDDDDDwwkkD.", "DlgwwgglllggwwggD", "DlgggggggggggggdD", "DpggggggggggggpdD", "DgDggggggggggDgdD", ".DgDDDDDDDDDDgdD.", "..DllllllllldD.."],
		["..DDDD.....DDDD..", ".DlgggD...DlgggD.", ".DgggdD...DgggdD.", ".DkggkDDDDDkggkD.", "DlgkkgglllggkkggD", "DlgggggggggggggdD", "DpggggggggggggpdD", "DgDDDDDDDDDDDDgdD", "DllllllllllllllD.", "DllllllllllllllD."],
		["..DDDD.....DDDD..", ".DlwwwD...DlwwwD.", ".DwkkwD...DwkkwD.", ".DwkkwDDDDDwkkwD.", "DlgwwgglllggwwggD", "DllgggggggggggdDD", "DplllggggggglllpD", "DllllDDDDDDDllllD", "DlllgggggggglllD.", ".DDllllllllllDD.."],
		["..DDDD.....DDDD..", ".DlgggD...DlgggD.", ".DkggkD...DkggkD.", ".DgkkgDDDDDgkkgD.", "DlggggglllggggggD", "DlgggggDDDgggggdD", "DpggggDrrrDgggpdD", "DgggggDrrrDggggdD", ".DggggggDggggggD.", "..DllllllllldD.."]][mini(k, 3)]
	var t := Teken.vel(kop, kl, 0, 0)
	var o := Vector2i(-pl.dx, -pl.dy)                                        # het voetpunt
	for y in t.img.get_height():
		for x in t.img.get_width():
			var c: Color = t.img.get_pixel(x, y)
			if c.a > 0.5: M._zet(pl.img, o.x - 8 + x, o.y - 27 + y, c)
	for s: Array in [[-10, -19, 3], [8, -20, 3], [-3, -17, 2], [3, -16, 2]]:         # sop langs de rand
		for y in range(-s[2], s[2] + 1): for x in range(-s[2], s[2] + 1): if Vector2(x, y).length() < s[2]: M._zet(pl.img, o.x + s[0] + x, o.y + s[1] + y, Color.WHITE if y < 1 else Palet.BLAUW[0])
	if k > 2:
		for i in 26:
			var a := i / 25.0
			for s in [-1, 1]:
				var x := o.x + roundi(s * a * (11 + k))
				var y := o.y - 24 - roundi(sin(a * PI) * 17.0 - a * 8.0)
				if (i + k * 2) % 4 == 3: continue
				for b in 2: M._zet(pl.img, x + b, y, Palet.WATER[0] if b == 0 else Palet.WATER[3])
	return pl

## Een vierkante kuil met strakke randen, een hoopje aarde ernaast en een vlaggetje. kleur: 0 rood, 1 blauw, 2 geel. beeld 1: er vliegt een schep aarde uit.
static func kuil(p := {}) -> Art.Plaat:
	var v: Array = []
	var kl: Array = [Palet.ROOD, Palet.BLAUW, Palet.GEEL][p.get("kleur", 0)]
	for x in range(-6, 6):
		for z in range(-6, 6):
			var rand: bool = x in [-6, 5] or z in [-6, 5]
			var c: Color = Palet.AARDE[1 if (x + z) % 3 else 0] if rand else (Palet.AARDE[5] if x < -3 or z < -3 else (Color("#59413F") if x + z < 4 else Palet.AARDE[4]))
			v.append({"x": x, "y": 0, "z": z, "k": c})
			if rand and (x == -6 or z == -6): v.append({"x": x, "y": 1, "z": z, "k": Palet.AARDE[1]})
	for q in [[-10, 2, 3.0], [-9, -2, 2.2]]: Vorm.ell(v, q[0], 0.4, q[1], q[2], q[2] * 0.9, q[2] * 1.2, Palet.AARDE[2], {"e": 2.1, "ymin": 0})
	Vorm.spikkel(v, 0, [Palet.AARDE[1], Palet.AARDE[2]], 0.0, 2)
	Vorm.bx(v, 6, 0, -7, 1, 16, 1, Palet.HOUT[2])
	for j in 5: Vorm.bx(v, 7, 15 - j, -7, 5 - absi(j - 2) - (1 if j != 2 else 0), 1, 1, kl[2 if j < 3 else 3])
	if p.get("beeld", 0) == 1: for i in 11: Vorm.bx(v, -3 + i * 3 % 7, 5 + i * 5 % 13, -2 + i * 2 % 5, 1, 1, 1, Palet.AARDE[1 + i % 3])
	return Art.bak(v)

## Een witte klaverbloem in een potje.
static func bloem_deur(_p := {}) -> Art.Plaat:
	return Teken.vel(["....www....", "..wwwWww...", ".wwWwwwWw..", ".wWwwWwww..", "..pwWwwp...", "...pppp....", ".....g..gg.", ".gg..g.ghg.", "ghhg.gggg..", ".gghggg....", "...ggg.....", "eeeeeeeeee.", "tttttttrre.", ".ttttttre..", ".tttttrre..", "..ttttre...", "..eeeeee..."],
		{"w": WIT[0], "W": Palet.WITHOUT[2], "p": Palet.ROZE[1], "g": Palet.LOOF[4], "h": Palet.LOOF[1], "e": Palet.DAKPAN[4], "t": Palet.DAKPAN[2], "r": Palet.DAKPAN[3]}, -5, -15)
