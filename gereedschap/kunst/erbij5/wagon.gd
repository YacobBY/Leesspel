# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jouw wagon in aflevering 5, alleen de ochtend erna (het verhaal begint in de brievenbus): je bed met de postzegel, de tekening met de hap, en wat jouw vierde regel erbij zet. Het hoopje ligt naast de trede.
const M := preload("res://erbij5/_modellen.gd")
const Wagon := preload("res://plekken/wagon/modellen.gd")
const Moeras := preload("res://plekken/moeras/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Bed4 := preload("res://erbij4/wagon.gd")           ## het bed met het krasje
const WIT: Array = Palet.WITHOUT

const WEG := ["hoopje"]
const BLAD := [154, 300]                  ## hier houdt Komma zijn blad open: vlak naast hem
const LEVEND := ["waskom", "tekening", "lelieblad5", "bedzegel"]
const REGELS := {"alle": {"kaal": ["bordje", "waskom", "tekening", "lelieblad5", "bedzegel"]}, "winter": {"dun": {"bordje": 0.6}}}

static func tabel() -> Dictionary:
	return M.tabel().merged({"bedzegel": bedzegel, "blad_komma": blad_komma, "tekening": tekening, "lelieblad5": lelieblad, "bord5": bord5, "waskom": waskom, "kuil5": kuil, "bloem_deur": bloem_deur})

static func bouw(e) -> void:
	# --- je bed is terug, met de zegel er nog op: een heel bed over het gewone heen (atlas dal4), met dezelfde vier beeldjes
	var bed: Dictionary = e.p.dingen.filter(func(d): return d.id == "bed")[0]
	e.ding("bed_zegel", range(4).map(func(k): return ["bed_zegel#%d" % k, "bedzegel", {"beeld": k}]), bed.x, bed.z, {"y": bed.y, "d": bed.d + 1, "schaduw": false, "gloed": true, "als": ["en", "dag_klaar", ["niet", ["dal", "bord3", "bed"]]]})
	e.ding("bed_zegel_uit", [["bed_zegel_uit", "bedzegel", {"uit": true}]], 42, 56, {"y": 8, "d": 15, "schaduw": false, "gloed": true, "als": ["en", "dag_klaar", ["dal", "bord3", "bed"]]})
	# --- aan de wand boven de plank, en op de plank
	e.ding("tekening_steen", [["tekening_heel", "tekening", {"heel": true}], ["tekening_steen", "tekening", {}]], 32, 58, {"atlas": "dal5", "y": 26, "d": 2, "schaduw": false, "vlak": [66, 106, 34, 34]})
	e.ding("lelieblad", [["lelieblad", "lelieblad5"], ["lelieblad#1", "lelieblad5", {"beeld": 1}], ["lelieblad#2", "lelieblad5", {"beeld": 2}]], 34, 55.5, {"atlas": "dal5", "y": 27, "d": 9, "schaduw": false, "als": "bord_klaar"})
	e.ding("bord_d", [["bord_d#0", "bord5", {"glans": 0}], ["bord_d#1", "bord5", {"glans": 1}], ["bord_d#2", "bord5", {"glans": 2}]], 144, 85, {"atlas": "dal5", "lus": 3, "ms": 900, "als": "bord_klaar"})
	# --- voor het moment dat de steen tegen de tekening gaat: Komma houdt het blad omhoog (gewoon is het er niet)
	var m: Vector2 = e.v(BLAD[0], BLAD[1])
	e.ding("blad_komma", _reeks("blad_komma", "blad_komma", 5), m.x, m.y, {"schaduw": false, "d": 60, "vlak": [BLAD[0] - 22, BLAD[1] - 48, 44, 48], "als": ["later"]})
	# --- wat jouw regel doet
	e.ding("waskom", _reeks("waskom", "waskom", 5), 61, 61, {"atlas": "dal5", "y": 8, "d": 5, "schaduw": false, "als": ["of", "regel_bad", ["en", ["dal", "bord5"], ["dal", "bord5", "bad"]]]})
	e.ding("kuilen", [["kuil5_a", "kuil5", {}], ["kuil5_schep", "kuil5", {"beeld": 1}]], e.v(226, 294).x, e.v(226, 294).y, {"atlas": "dal5", "d": -8, "schaduw": false, "als": ["of", "regel_schat", ["en", ["dal", "bord5"], ["dal", "bord5", "schat"]]]})
	e.ding("kuil_2", [["kuil5_b", "kuil5", {"kleur": 1}]], e.v(98, 326).x, e.v(98, 326).y, {"atlas": "dal5", "d": -8, "schaduw": false, "als": ["of", "regel_schat", ["en", ["dal", "bord5"], ["dal", "bord5", "schat"]]]})
	e.ding("kuil_3", [["kuil5_c", "kuil5", {"kleur": 2}]], e.v(142, 337).x, e.v(142, 337).y, {"atlas": "dal5", "d": -8, "schaduw": false, "als": ["of", "regel_schat", ["en", ["dal", "bord5"], ["dal", "bord5", "schat"]]]})
	# --- van eerder
	var q: Vector2
	e.ding("hoopje", [["hoopje_trede", "hoopje"]], e.v(205, 269).x, e.v(205, 269).y, {})
	e.ding("bloem_deur", [["bloem_deur", "bloem_deur"]], 97.5, 57, {"y": 8, "d": 40, "schaduw": false, "als": ["dal", "geheim", "zwijg"]})
	e.ding("pan", [["pan#0", "pan", {"beeld": 0}], ["pan#1", "pan", {"beeld": 1}], ["pan#2", "pan", {"beeld": 2}]], e.v(108, 228).x, e.v(108, 228).y, {"lus": 3, "ms": 300, "als": ["en", ["dal", "bord2", "soep"], ["niet", "slot_klaar"]]})
	# --- van de regen
	M.plas(e, 214, 299)

static func _reeks(naam: String, model: String, n: int) -> Array: return range(n).map(func(k): return ["%s#%d" % [naam, k], model, {"beeld": k}])

static func gegevens() -> Dictionary:
	return {
		"staan": {"mat": [92, 80, 3]}, "eigen_zit": ["mat"],
		"niet_samen": ["theepot", "bed_uit", "bed_zegel", "bed_zegel_uit", "kuilen", "kuil_2", "kuil_3", "plas"],
		"toestanden": {
			"tekening_steen": [{"beeld": "tekening_steen"}], "blad_komma": [{"beeld": ""}]},
		"grapjes": [
			M.plasgrap(),
			{"id": "bed", "ding": "bed_zegel", "geluid": "boing", "zin": "Boing! Ik ben een bed, geen brief.",
				"doet": [{"beeld": "bed_zegel#1", "ms": 120}, {"beeld": "bed_zegel#2", "ms": 160}, {"beeld": "bed_zegel#1", "ms": 140}, {"geluid": "boing"}, {"beeld": "bed_zegel#2", "ms": 160}, {"beeld": "bed_zegel#1", "ms": 120}, {"beeld": "bed_zegel#0", "ms": 100}],
				"derde": [{"beeld": "bed_zegel#1", "ms": 300}, {"geluid": "boing"}, {"beeld": "bed_zegel#3", "ms": 700}, {"schud": 3}, {"beeld": "bed_zegel#3", "ms": 1200}, {"geluid": "schuiffluit_neer"}, {"beeld": "bed_zegel#1", "ms": 200}, {"beeld": "bed_zegel#0", "ms": 100}]},
			# er zit een kikker in je bad; de derde keer spuit hij als een fontein
			{"id": "waskom", "ding": "waskom", "geluid": "kwaak", "zin": "Dit bad is bezet.", "doet": [{"beeld": "waskom#1", "ms": 500}, {"beeld": "waskom#0", "ms": 160}, {"geluid": "kwak"}, {"beeld": "waskom#1", "ms": 400}, {"beeld": "waskom#0", "ms": 100}],
				"derde_zin": "Ik ben nu een fontein.", "derde": [{"beeld": "waskom#2", "ms": 500}, {"geluid": "plonsje"}, {"beeld": "waskom#3", "ms": 220}, {"beeld": "waskom#4", "ms": 220}, {"beeld": "waskom#3", "ms": 220}, {"deeltjes": "druppel"}, {"beeld": "waskom#4", "ms": 500}, {"beeld": "waskom#0", "ms": 100}]},
			{"id": "kuilen", "ding": "kuilen", "geluid": "graaf", "zin": "Hier lag de schat. Bijna.", "doet": [{"beeld": "kuil5_schep", "ms": 300}, {"beeld": "kuil5_a", "ms": 200}, {"beeld": "kuil5_schep", "ms": 300}, {"deeltjes": "stof"}, {"beeld": "kuil5_a", "ms": 100}]}]}

const STANDEN := [
	{"naam": "ochtend: bad, mat", "kleur": "rood", "met": ["bed_zegel", "bord_d", "lelieblad", "waskom", "plas", "bloem_deur", "steen", "blad_komma"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "blad_komma": "blad_komma#3", "tekening_steen": "tekening_steen", "deur": "deur_rood"},
		"dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["poes@dommel", "mat", "slaaptA"]]},
	{"naam": "ochtend: schat", "met": ["bed_zegel_uit", "bed_uit", "bord_d", "lelieblad", "kuilen", "kuil_2", "kuil_3"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_steen"},
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "winter, avond (later)", "jaar": "winter", "avond": true, "met": ["bord_d", "lelieblad", "kuilen", "kuil_2", "kuil_3", "waskom"], "beeld": {"naambord": "naambord#0", "bord_a": "bord_a#0", "tekening_steen": "tekening_heel"},
		"dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]

# ------------------------------------------------------------------ modellen

## Jouw bed zoals het door de post kwam: met het krasje, een grote postzegel op het voeteneind en een rond stempel op de deken. Overal hetzelfde bed: hier en in plekken/busbuik.
## beeld 0 tot 3: de vier beeldjes van het bed; uit: het bed steekt uit de wagon (bord3 = bed). Voetpunt = dat van het bed.
static func bedzegel(p := {}) -> Art.Plaat:
	var uit: bool = p.get("uit", false)
	var bed: Art.Plaat = Bed4.beduitkras() if uit else Bed4.bedkras(p)
	return M.M.samen([[bed, 0, 0], [zegel_los(p), 0, 0]])

## Alleen de zegel en het stempel, om op het bed te leggen (zelfde voetpunt; beeld en uit als bij bedzegel).
static func zegel_los(p := {}) -> Art.Plaat:
	const INKT := Color("#5A62A6")
	var o := Vector2i(50, 40)
	var img := Image.create_empty(100, 70, false, Image.FORMAT_RGBA8)
	var hoog: float = 7.6 + [0.0, -1.0, 2.0, 0.0][p.get("beeld", 0)]
	var dz := 12.0 if p.get("uit", false) else 0.0
	for py in 70:
		for px in 100:
			var a := (px + 0.5 - o.x) / 2.0
			var b := py + 0.5 - o.y + 2.0 * hoog
			var g := Vector2((a + b) / 2.0, (b - a) / 2.0 - dz)                  # de plek op de deken: x naar het voeteneind, z naar voren
			# het stempel: een ring met een streep erdoor, een stukje over de zegel heen
			var s := g - Vector2(0.2, 1.4)
			var inkt := absf(s.length() - 3.5) < 0.50 or s.length() < 3.5 and absf(s.x + s.y * 0.2) < 0.55
			var q := g - Vector2(5.9, -0.4)                                        # de zegel: u = op zijn kant, v = van boven naar onder
			var u := q.y / 4.6
			var v := q.x / 3.7
			var k := Color.TRANSPARENT
			var tand := 0.13 if posmod(floori((q.x if absf(u) > absf(v) else q.y) + 20.5), 2) == 0 else 0.0
			if absf(u) < 1.0 - tand and absf(v) < 1.0 - tand:
				k = WIT[0]
				if absf(u) < 0.74 and absf(v) < 0.70:
					k = Palet.BLAUW[3] if v < 0.36 else Palet.GRAS[2]              # een zon boven een groene heuvel
					if Vector2(u * 4.6, (v - 0.10) * 3.8).length() < 1.9 and v < 0.36: k = Palet.GEEL[1]
			elif absf(u) < 1.13 and absf(v) < 1.13: k = Palet.LILA[4]
			if inkt: k = INKT
			if k.a > 0.0: img.set_pixel(px, py, k)
	return Art.Plaat.new(img, -o.x, -o.y)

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

## Hetzelfde blad plat van voren, 44 x 48, om op te hangen, op te rollen of ergens naast te houden: de slaapsteen met een blauwe krul die ophoudt bij de hap (voetpunt = midden onder).
## heel: het stuk ligt erin en de krul loopt door. De krul is die van tas/afl5.gd: op het blad de aanloop, op de steen het eind. los: [dx, dy] = het echte stuk zweeft zo ver van zijn plaats.
static func tekening_vlak(p := {}) -> Art.Plaat:
	const B := 44
	const H := 48
	const RUIM := 22
	var img := Image.create_empty(B + RUIM, H + 8, false, Image.FORMAT_RGBA8)
	var lijn := Color("#6B647C")
	var bult := func(a: float, b: float) -> float: return pow(absf((a - 20.0) / 15.0), 2.6) + pow(absf(b - 24.0) / (17.0 if b < 24.0 else 15.6), 2.8)          # een ronde bult met een plat onderkantje
	var stuk := func(a: float, b: float) -> bool: return a > 27.0 + sin(b * 0.9) * 1.2 and b < 29.0 + (a - 24.0) * 0.2 + sin(a * 0.8) and b > 15.5 - (a - 25.0) * 0.1 + sin(a * 1.1) * 0.7          # een hap uit de rechterkant; de bult erboven is heel
	for y in H:
		for x in B:
			var scheef := roundi(sin(y * 0.16) * 0.8)                              # een blad uit een schrift, niet helemaal recht
			if x < 1 + maxi(0, scheef) or x > B - 2 + mini(0, scheef) or y < 2 or y > H - 2: continue
			var rand := x < 2 + maxi(0, scheef) or x > B - 3 + mini(0, scheef) or y < 3 or y > H - 3
			var k: Color = Color("#8E7F8B") if rand else (Palet.PLEISTER[0] if y % 8 else Palet.BLAUW[0])
			if not rand and bult.call(x, y) < 1.0 and not stuk.call(x, y):
				k = Palet.STEEN[1] if (x + y) % 5 else Palet.STEEN[2]                  # gearceerd in potlood
				if bult.call(x, y) > 0.80 or stuk.call(x + 1, y) or stuk.call(x, y - 1) or stuk.call(x, y + 1): k = lijn
			if not rand and stuk.call(x, y) and bult.call(x, y) < 1.0 and (bult.call(x + 1, y) >= 1.0 or bult.call(x, y - 1) >= 1.0) and y % 4 < 2: k = Color("#A79FB4")          # stippeltjes: hier hoort nog steen
			img.set_pixel(x, y + 8, k)
	_trek(img, [[7, 27], [9, 22], [13, 20], [16, 23], [19, 28], [24, 30]], 3)                                       # de aanloop, tot aan de hap
	for q: Array in [[8, 28, 5], [15, 28, 5], [8, 32, 3], [13, 32, 6], [21, 32, 8], [10, 36, 4], [16, 36, 9]]: for i in q[2]: M._zet(img, q[0] + i, q[1] + 8, lijn)     # regels letters, zo klein dat je ze niet leest
	for i in 5: for j in 3: M._zet(img, 20 + i, 8 + j, Palet.ROOD[2 if j < 2 else 3])                                  # een speld
	if p.get("heel", false) or p.has("los"):
		var st := Image.create_empty(B, H + 8, false, Image.FORMAT_RGBA8)
		for y in H:
			for x in B:
				if not (bult.call(x, y) < 1.0 and stuk.call(x, y)): continue
				var kant: bool = bult.call(x + 1, y) >= 1.0 or bult.call(x, y - 1) >= 1.0 or not stuk.call(x - 1, y) or not stuk.call(x, y + 1) or not stuk.call(x, y - 1)
				st.set_pixel(x, y + 8, Color("#857E94") if kant else (Color("#FBF8F4") if y < 18 else Color("#EFEAE7")))
		_trek(st, [[25, 31], [28, 32], [31, 31], [32, 28], [30, 26], [28, 28]])
		var d: Array = p.get("los", [0, 0])
		img.blend_rect(st, Rect2i(Vector2i.ZERO, st.get_size()), Vector2i(d[0], d[1]))
	return Art.Plaat.new(img, -B / 2, -H - 7)

## Hetzelfde groot in beeld, 88 x 96 (platen prent/blad, prent/stuk en prent/heel, alle drie met hetzelfde voetpunt: midden onder). Komma houdt het blad vast; op het stuk staat het woord.
static func prent(deel: String) -> Art.Plaat:
	const B := 88
	const H := 96
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var lijn := Color("#6B647C")
	var bult := func(a: float, b: float) -> float: return pow(absf((a - 43.0) / 34.0), 2.7) + pow(absf(b - 50.0) / (37.0 if b < 50.0 else 33.0), 2.9)
	var stuk := func(a: float, b: float) -> bool: return a > 45.0 + sin(b * 0.52) * 2.0 + sin(b * 1.3) * 0.9 and b < 62.0 + (a - 43.0) * 0.10 + sin(a * 0.45) * 1.6 and b > 27.0 - (a - 45.0) * 0.16 + sin(a * 0.6) * 1.5
	if deel != "stuk":
		for y in H:
			for x in B:
				var scheef := roundi(sin(y * 0.09) * 1.2)
				var l := 3 + scheef
				var r := B - 4 + scheef
				if x < l or x > r or y < 2 or y > H - 2: continue
				var rand := x == l or x == r or y == 2 or y == H - 2
				var k: Color = Color("#8E7F8B") if rand else (Palet.PLEISTER[0] if y % 12 else Palet.BLAUW[0])
				if not rand and x == l + 8: k = Palet.ROZE[1]                               # de kantlijn
				if not rand and bult.call(x, y) < 1.0 and not stuk.call(x, y):
					k = Palet.STEEN[1] if (x + y) % 6 else Palet.STEEN[2]
					if bult.call(x - 1, y) >= 1.0 or bult.call(x, y - 1) >= 1.0 or bult.call(x, y + 1) >= 1.0 or bult.call(x + 1, y) >= 1.0 or stuk.call(x + 1, y) or stuk.call(x, y - 1) or stuk.call(x, y + 1): k = lijn
				elif not rand and stuk.call(x, y) and bult.call(x, y) < 1.0 and (bult.call(x + 1, y) >= 1.0 or bult.call(x, y - 1) >= 1.0) and y % 6 < 3: k = Color("#A79FB4")          # stippeltjes: hier hoort nog steen
				img.set_pixel(x, y, k)
		_trek(img, [[13, 38], [15, 30], [21, 25], [28, 27], [33, 34], [38, 40], [44, 42]], 4)
		for q: Array in [[14, 52, 8], [25, 52, 5], [33, 52, 7], [15, 59, 5], [23, 59, 11], [37, 59, 4], [17, 68, 6], [26, 68, 9], [38, 68, 5], [46, 68, 12], [20, 75, 9], [32, 75, 5], [40, 75, 11]]:
			for i in q[2]: if i % 4 != 3: for dy in 2: M._zet(img, q[0] + i, q[1] + dy, lijn)
		for q: Array in [[0, 60, 1], [0, 67, 1], [0, 74, 1], [81, 58, -1], [81, 65, -1], [81, 72, -1]]:                # de vingers van Komma
			for y in 6:
				for x in 7:
					var d := Vector2((x - 3.0) / 3.6, (y - 2.5) / 3.0).length()
					if d < 1.0: M._zet(img, q[0] + x, q[1] + y, Color("#7D728C") if d > 0.74 else Color("#F4C2CC"))
	if deel != "blad":
		for y in H:
			for x in B:
				if not (bult.call(x, y) < 1.0 and stuk.call(x, y)): continue
				var kant: bool = bult.call(x + 1, y) >= 1.0 or bult.call(x, y - 1) >= 1.0 or bult.call(x - 1, y) >= 1.0 or not stuk.call(x - 1, y) or not stuk.call(x, y + 1) or not stuk.call(x, y - 1)
				var bijna: bool = not kant and (bult.call(x + 2, y) >= 1.0 or not stuk.call(x, y + 2))
				img.set_pixel(x, y, Color("#6E667F") if kant else (Color("#C2BBC4") if bijna else (Color("#FBF8F4") if x + y < 74 else Color("#EFEAE7"))))
		_trek(img, [[47, 42], [54, 43], [62, 42], [69, 38], [70, 32], [65, 28], [59, 29], [57, 34], [61, 36]], 4)
		if deel == "heel": _trek(img, [[41, 41], [48, 42]], 4)
		var K: Dictionary = load("res://tas/tas.gd").KRAS
		var x := 49
		for c in "bericht":
			for j in 5: for i in (K[c][j] as String).length(): if K[c][j][i] == "x": M._zet(img, x + i, 53 + j, Color("#5C5570"))
			x += (K[c][0] as String).length() + 1
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - B / 2, u.position.y - H + 1)

static func _trek(img: Image, punten: Array, dik := 2) -> void:
	for i in punten.size() - 1:
		for j in 13:
			var q := Vector2(punten[i][0], punten[i][1]).lerp(Vector2(punten[i + 1][0], punten[i + 1][1]), j / 12.0)
			for dx in dik: for dy in dik: M._zet(img, roundi(q.x) + dx, roundi(q.y) + dy, Palet.BLAUW[3])

## Komma rolt zijn blad uit en houdt het naast de steen: 0 een rol, 1 half open, 2 open (met de hap), 3 het stuk ernaast, 4 het stuk erin: de krul loopt door. Voetpunt = midden onder het blad.
static func blad_komma(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 4)
	if k >= 2: return tekening_vlak([{}, {"los": [17, -7]}, {"heel": true}][k - 2])
	var vol := tekening_vlak()
	var breed: int = [0, 20][k]
	var img := Image.create_empty(66, 56, false, Image.FORMAT_RGBA8)
	if breed > 0: img.blit_rect(vol.img, Rect2i(0, 0, breed, 56), Vector2i(8, 0))
	for y in range(9, 56):                                                     # de rol: rond, met een blauw lijntje dat meedraait
		for x in 9:
			var c: Color = Color("#8E7F8B") if x in [0, 8] or y in [9, 55] else Palet.PLEISTER[[0, 0, 0, 1, 1, 2, 3, 3][x - 1]]
			if x > 0 and x < 8 and y > 9 and y < 55 and (y + x / 4) % 8 == 0: c = Palet.BLAUW[1]
			img.set_pixel(8 + breed + x, y, c)
	if k == 0: for x in range(1, 8): for y in [31, 32]: img.set_pixel(8 + x, y, Palet.ROOD[2])      # een lintje erom
	return Art.Plaat.new(img, -30 + (18 - breed) / 2 + (4 if k == 0 else 0), -55)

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
