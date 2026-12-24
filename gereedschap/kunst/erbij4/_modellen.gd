# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen die in aflevering 4 op meer dan een plek staan: slapende mussen, lantaarntjes, de vuurvlieg, het kussen van Tuur, damp, een krasje.
const M := preload("res://erbij/_modellen.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Sporen := preload("res://erbij4/_sporen.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT

## Hier blijft geen sneeuw op liggen.
const LEVEND := ["mus", "vlieg4", "wolkje_slaap", "lantaarn4", "lantaarnlicht", "leeg4", "damp", "plas", "das4", "vries4"]

static func tabel() -> Dictionary:
	return {"leeg4": leeg, "mus": mus, "vlieg4": vuurvlieg, "lantaarn4": lantaarn, "lantaarnlicht": lantaarnlicht, "hoopje": M.hoopje, "das4": das, "plas": plas, "sneeuwkuil": sneeuwkuil, "vries4": vriesmuts, "klos": klos}

static func leeg(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Het krasje in het voeteneind van jouw bed, dezelfde tekens als op de mijnkar (plekken/kristalgang/modellen.gd). Leg het met M.samen op het gebakken bed, met hetzelfde voetpunt.
## dy = zoveel pixels lager (het bed veert).
static func krasje(dy := 0) -> Art.Plaat: return op(load("res://plekken/kristalgang/modellen.gd").krasje(), -1, dy - 6)

## Een plaat ergens anders, in pixels.
static func op(pl: Art.Plaat, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(pl.img, pl.dx + dx, pl.dy + dy)

const MUSKLEUR := {
	"bruin": {"h": Color("#C79A72"), "H": Color("#A87A5C"), "d": Color("#6E4F48"), "w": Color("#FBEBD3"), "W": Color("#E4CDB4")},
	"grijs": {"h": Color("#C3BCC8"), "H": Color("#9F97AC"), "d": Color("#625A72"), "w": Color("#F7F1F0"), "W": Color("#DCD3DA")},
	"rood": {"h": Color("#D99A7E"), "H": Color("#B87468"), "d": Color("#74494B"), "w": Color("#FDE6D2"), "W": Color("#E9C6B0")}}

## Een mus die slaapt: een bolletje met opgezette veren. kleur: bruin grijs rood; om: kijkt naar links; hoed: een hoedje van papier in de kleur `papier` (een rij uit het palet); klein: 0 (gewoon) tot 2.
## kijk: een oog open. bel: 1 of 2, een belletje aan zijn snavel.
static func mus(p := {}) -> Art.Plaat:
	var kl: Dictionary = (MUSKLEUR[p.get("kleur", "bruin")] as Dictionary).duplicate()
	kl.merge({"k": OOG, "y": Palet.GEEL[3], "p": Palet.ROZE[2], "o": Color("#FFFDF6")})
	var klein: int = p.get("klein", 0)
	var rijen: Array = [["...dddd....", "..dhhhhd...", ".dhhhhhHd..", ".dhhhhhHHd.", "dkkhhkkHHHd", "dwwyywwwHHd", "dwwwwwwwHHd", ".dwwwwwWHHd", "..dWWWWHdd.", "...dyddyd.."],
		["..dddd...", ".dhhhhd..", "dhhhhHHd.", "dkkhkkHHd", "dwyywwHHd", "dwwwwWHHd", ".dWWWWHd.", "..dyddyd."],
		["..ddd..", ".dhhHd.", "dkhkHHd", "dwywWHd", ".dWWHd.", "..dyd.."]][klein]
	if p.get("kijk", false): rijen = rijen.map(func(r: String) -> String: return r.replace("dkkh", "dwkh"))
	var pl := Teken.vel(rijen, kl)
	if p.get("hoed", false):
		var ph: Array = [["....d....", "...dod...", "..dooWd..", ".dooooWd.", "ddddddddd"], ["...d...", "..dod..", ".dooWd.", "ddddddd"], ["..d..", ".doWd", "ddddd"]][klein]
		pl = M.samen([[pl, 0, 0], [Teken.vel(ph, {"d": Color("#5F587A"), "o": p.get("papier", Palet.GEEL)[1], "W": p.get("papier", Palet.GEEL)[3]}), 0, -[8, 6, 4][klein]]])
	if p.has("bel"):
		var b: int = p.bel
		pl = M.samen([[pl, 0, 0], [Teken.vel([[".cc.", "c..c", "c..c", ".cc."], [".ccc.", "co..c", "c...c", "c...c", ".ccc."]][b - 1], {"c": Palet.BLAUW[1], "o": Color("#FFFDF6")}), -5 + klein, -3 - b]])
	if p.get("om", false):
		var img: Image = pl.img.duplicate()
		img.flip_x()
		pl = Art.Plaat.new(img, 1 - pl.dx - img.get_width(), pl.dy)
	return pl

## Een geel lichtpuntje dat een rondje vliegt, 6 beeldjes. Eronder ligt iets.
static func vuurvlieg(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var a := TAU * k / 6.0
	var img := Image.create_empty(27, 19, false, Image.FORMAT_RGBA8)
	for i in 3:                                            # een sliertje licht achter hem aan
		var b := a - 0.42 * (i + 1)
		img.set_pixel(13 + roundi(cos(b) * 9.0), 9 + roundi(sin(b) * 5.0), [Palet.LICHT_D, Palet.VUUR, Palet.HERFST[3]][i])
	var m := Vector2i(13 + roundi(cos(a) * 9.0), 9 + roundi(sin(a) * 5.0))
	for q: Array in [[0, 0, Palet.LICHT], [1, 0, Palet.LICHT], [0, 1, Palet.LICHT_D], [1, 1, Palet.LICHT_D], [-1, 0, Palet.VUUR], [2, 0, Palet.VUUR], [0, -1, Palet.VUUR], [1, 2, Palet.VUUR]]:
		img.set_pixelv(m + Vector2i(q[0], q[1]), q[2])
	if k % 2 == 0: for q in [[-1, -2], [2, -2]]: img.set_pixelv(m + Vector2i(q[0], q[1]), Color("#D9ECFA"))
	return M.samen([[halo(11, 9), m.x - 13, m.y - 30], [Art.Plaat.new(img, -13, -30), 0, 0]])

## Een stallantaarn. aan: hij brandt; klein: een kleintje van een hand hoog.
static func lantaarn(p := {}) -> Array:
	var v: Array = []
	var aan: bool = p.get("aan", true)
	var g: Array = Palet.GROT
	var s := 0 if p.get("klein", false) else 1
	var h := 5 + s * 3
	Vorm.cil(v, 0, 0, 0, 2.2 + s, 1, g[4])
	Vorm.cil(v, 0, 1, 0, 1.4 + s, 1, g[3])
	for y in range(2, 2 + h):
		var r := 1.2 + s * 0.9
		Vorm.cil(v, 0, y, 0, r, 1, (Palet.LICHT if y < h else Palet.LICHT_D) if aan else Palet.BLAUW[1])
	if aan: Vorm.bx(v, 0, 2, 0, 1, 2 + s, 1, Palet.VUUR)
	for q in [[1, 1], [-1, -1], [1, -1], [-1, 1]]: Vorm.bx(v, q[0] * (1 + s), 2, q[1] * (1 + s), 1, h, 1, g[4])
	if s: Vorm.cil(v, 0, 5, 0, 2.4, 1, g[4])
	if s and aan: for y in [5]: for q in v: if q["y"] == y and maxi(absi(q["x"]), absi(q["z"])) < 2: q["k"] = Palet.LICHT_D
	Vorm.cil(v, 0, 2 + h, 0, 2.0 + s, 1, Palet.ROOD[2])
	Vorm.cil(v, 0, 3 + h, 0, 1.0 + s, 1, Palet.ROOD[1])
	for q in [[-1, 4], [0, 5], [1, 4]] if s == 0 else [[-2, 4], [-2, 5], [-1, 6], [0, 6], [1, 6], [2, 5], [2, 4]]: Vorm.bx(v, 0, h + q[1], q[0], 1, 1, 1, g[3])
	return v

## Kringeltjes damp, 3 beeldjes.
static func damp(k: int, hoog := 12, z := 1) -> Art.Plaat:
	var img := Image.create_empty(11, hoog, false, Image.FORMAT_RGBA8)
	for y in hoog:
		if (y + k * 2) % 6 == 5: continue
		var x := 5 + roundi(sin((y + k * 2) * 0.95 + z) * 1.8)
		img.set_pixel(x, y, Color("#FFFDF6") if y > hoog / 3 else Color("#E5EEF7"))
		if y > hoog / 2: img.set_pixel(x + 1, y, Color("#D0DFEE"))
	return Art.Plaat.new(img, -5, -hoog + 1)

## Een stukje das dat over de sneeuw uitgerold ligt: banen rood, geel en blauw, met franje aan de einden. `baan` = punten in pixels vanaf het voetpunt; `breed` in voxels.
## Getekend op de grond zelf, dus elke bocht klopt. eind: [begin, eind] met franje.
static func das(p := {}) -> Art.Plaat:
	var punten: Array = p.baan.map(func(q): return Vector2((q[1] + q[0] / 2.0) / 2.0, (q[1] - q[0] / 2.0) / 2.0))
	var half: float = p.get("breed", 5.0) / 2.0
	var eind: Array = p.get("eind", [true, true])
	var stuk: Array = preload("res://erbij4/_sporen.gd")._baan(punten)
	var lang := stuk.size() * 0.5
	var raak := {}                                          # pixel -> [langs, dwars]
	for i in stuk.size():
		var naast := Vector2(-stuk[i][1].y, stuk[i][1].x)
		var k := -half
		while k <= half:
			var w: Vector2 = stuk[i][0] + naast * k
			for s in [0.0, 0.25]:
				var u: Vector2 = w + stuk[i][1] * s
				raak[Vector2i(roundi((u.x - u.y) * 2.0), roundi(u.x + u.y))] = [i * 0.5, k / half]
			k += 0.2
	var r := Rect2i()
	var eerste := true
	for q: Vector2i in raak:
		r = Rect2i(q, Vector2i.ONE) if eerste else r.expand(q).expand(q + Vector2i.ONE)
		eerste = false
	r = r.grow(4)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var rij: Array = [Palet.ROOD, Palet.GEEL, Palet.BLAUW]
	for q: Vector2i in raak:
		var l: float = raak[q][0]
		var d: float = raak[q][1]
		if (l < 1.6 and eind[0]) or (l > lang - 1.6 and eind[1]):              # franje
			if posmod(roundi(d * half * 2.0), 2) == 0: img.set_pixelv(q - r.position, WIT[1])
			continue
		var baan: Array = rij[posmod(floori(l / 4.0), 3)]
		var c: Color = baan[2 if baan != Palet.BLAUW else 3]
		if absf(d) > 0.72: c = baan[3 if baan != Palet.BLAUW else 4]             # de rand krult om
		elif posmod(roundi(l * 2.0) + roundi(d * half * 2.0), 3) == 0: c = baan[1 if baan != Palet.BLAUW else 2]        # gebreid: kleine v'tjes
		if posmod(l, 4.0) < 0.5: c = baan[1 if baan != Palet.BLAUW else 2]
		img.set_pixelv(q - r.position, c)
	# dikte: een randje eronder en schaduw op de sneeuw links
	for q: Vector2i in raak:
		for s: Array in [[Vector2i(0, 1), Palet.LILA[5]], [Vector2i(-1, 1), Color(0.07, 0.07, 0.47, 0.22)], [Vector2i(-2, 1), Color(0.07, 0.07, 0.47, 0.22)], [Vector2i(-1, 2), Color(0.07, 0.07, 0.47, 0.22)]]:
			if raak.has(q + s[0]) or img.get_pixelv(q - r.position).a < 0.5: continue
			var w: Vector2i = q + s[0] - r.position
			if img.get_pixelv(w).a < 0.5: img.set_pixelv(w, s[1])
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een gloed om iets wat 's nachts licht geeft: drie ringen, om en om gestippeld. De kleur is Palet.LICHT_D, dus het spel laat haar helder.
static func halo(rx: float, ry: float) -> Art.Plaat:
	var b := ceili(rx) * 2 + 1
	var h := ceili(ry) * 2 + 1
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var d := Vector2((x - b / 2) / rx, (y - h / 2) / ry).length()
			if d > 1.0 or (d > 0.82 and (x + y) % 2 == 0): continue
			img.set_pixel(x, y, Color(Palet.LICHT_D, 0.30 if d < 0.45 else (0.20 if d < 0.72 else 0.10)))
	return Art.Plaat.new(img, -b / 2, -h / 2)

## De lantaarn in het donker: met zijn gloed eromheen.
static func lantaarnlicht(p := {}) -> Art.Plaat:
	var klein: bool = p.get("klein", false)
	return M.samen([[halo(20 if klein else 34, 15 if klein else 26), 0, -6 if klein else -10], [Art.bak(lantaarn(p)), 0, 0]])

## Een bevroren plas met de maan erin; het ijs glanst (2 beeldjes). nacht: de maan geeft licht. diep: donkerblauw ijs met een kleinere maan, zo zie je in het donker dat het glad is (het spel zet er geen avondkleur over). b, h: de maat; maan: waar hij staat (deel van b en h).
static func plas(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var B: int = p.get("b", 54)
	var H: int = p.get("h", 25)
	var mx := B * float(p.get("mx", 0.46))
	var my := H * float(p.get("my", 0.48))
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var diep: bool = p.get("diep", false)
	var W: Array = Palet.WATER if not diep else [Color("#A5CDF2"), Color("#6CA3E0"), Color("#5689CF"), Color("#4674BC"), Color("#32579A")]
	var maan: Array = [Palet.LICHT, Palet.LICHT_D, Palet.VUUR] if p.get("nacht", false) else [Color("#FFF6CC"), Color("#FFE9A0"), Color("#FBD673")]
	for y in H:
		for x in B:
			var a := atan2(y - H / 2.0, x - B / 2.0)
			var d := Vector2((x - B / 2.0 + 0.5) / (B / 2.0 - 1), (y - H / 2.0 + 0.5) / (H / 2.0 - 1)).length() / (0.93 + 0.055 * sin(a * 3.0 + 1.0) + 0.035 * sin(a * 7.0))
			if d > 1.0: continue
			var c: Color = W[1]
			if d > 0.90: c = Color("#FFFFFF" if not diep else "#D8E8F8") if y < H / 2 else Color("#B7CBE2" if not diep else "#8BA6D6")          # het randje sneeuw, met een dun kantje
			elif d > 0.80: c = W[0]
			elif Ruis.wolk(x, y * 2, 9.0, 5) > 0.56: c = W[2]
			var streep := posmod(x + y * 2 + (6 if k else 0), 23)
			if d < 0.78 and streep in [0, 1] and Ruis.punt(x / 6, y / 2, 4) > 0.35: c = Color("#FFFFFF")
			var m := Vector2((x - mx) / 8.5, (y - my) / 6.2).length() * (1.3 if diep else 1.0)
			if m < 1.0:
				c = maan[0] if m < 0.82 else maan[1]
				if Vector2((x - mx + 3.8) / 2.0, (y - my + 2.0) / 1.4).length() < 1.0 or Vector2((x - mx - 2.7) / 2.6, (y - my - 1.6) / 1.5).length() < 1.0: c = maan[1]
				if k and streep in [2, 3]: c = Color("#FFFFFF") if not p.get("nacht", false) else maan[1]
			elif m < 1.35 and (x + y) % 2 == 0 and d < 0.8: c = c.lerp(maan[1], 0.45)
			img.set_pixel(x, y, c)
	# een barst, en een blaadje dat mee vroor
	var r := Vector2i(B * 3 / 4, H / 4)
	for q in [[0, 0], [-1, 1], [0, 2], [1, 3], [1, 4], [3, 4], [-1, 3], [-2, 4]]: img.set_pixel(r.x + q[0], r.y + q[1], W[4])
	for q in [[0, 0], [1, 0], [2, -1], [1, 1], [0, 1]]: img.set_pixel(B / 5 + q[0], H * 3 / 5 + q[1], Palet.HERFST[3])
	return Art.Plaat.new(img, -B / 2, -H / 2)

## Een hoop sneeuw met een kuil erin waar een dier in past. kant 0 = de achterste rand en de bodem, 1 = de voorste rand; damp: 0 tot 2 (kant 0). leeg: ingezakt, met een afdruk.
static func sneeuwkuil(p := {}) -> Art.Plaat:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	var S: Array = Palet.SNEEUW
	var hoogst: float = p.get("hoog", 7.0)
	for x in range(-14, 15):
		for z in range(-14, 15):
			var d := Vector2(x, z).length() + (Ruis.vlek(x, z, 5.0, 7) - 0.5) * 2.4
			if d > 13.0: continue
			if (x + z > 0) != voor and not (d < 8.0 and not voor): continue
			if voor and d < 7.0: continue
			var h := 1 if d < 6.0 else maxi(1, roundi(sin(clampf((13.0 - d) / 7.0, 0.0, 1.0) * PI * 0.62) * hoogst * (0.82 + 0.3 * Ruis.vlek(x, z, 4.0, 3))))
			for y in range(maxi(0, h - 4), h): v.append({"x": x, "y": y, "z": z, "k": S[3] if d < 6.0 else (S[0] if y == h - 1 else S[1 if d > 9.0 else 2])})
	if p.get("leeg", false) and not voor: for q in [[-2, -3], [2, 3]]: Vorm.verf(v, q[0] - 3, q[0] + 3, 0, 0, q[1] - 1, q[1] + 1, S[4])      # twee lange voeten
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if p.has("damp"): for q: Array in [[-9, -20, 3], [2, -27, 1], [11, -18, 5]]: lijst.append([damp(int(p.damp) + q[2], 11, q[2]), q[0], q[1]])
	return M.samen(lijst)

## Vries slaapt op zijn sneeuwplek: er brandt een lichtje, en er steekt een gele bontmuts uit. Een ding `vries` op pixel (px, py), diepte d; plek = tent, kast of kist.
static func vries(e, px: float, py: float, d: float, plek: String) -> void:
	var q: Vector2 = e.p.voxel(px, py)
	e.ding("vries", [["vries_%s#0" % plek, "vries4", {"beeld": 0}], ["vries_%s#1" % plek, "vries4", {"beeld": 1}]], q.x, q.y, {"d": d, "lus": 2, "ms": 900, "schaduw": false, "avond": {"nacht": true}, "lichtje": [-6, -6, 44], "vlak": [px - 16, py - 26, 34, 34], "als": ["en", ["dal", "sneeuw", plek], ["niet", "zon_op"]]})

static func vriesgrap(plek: String) -> Dictionary:
	var a := {"beeld": "vries_%s#1" % plek, "ms": 500}
	var b := {"beeld": "vries_%s#0" % plek, "ms": 400}
	return {"id": "vries", "ding": "vries", "geluid": "tinkel", "zin": "Wees gegroet, ster. En jij. En jij daar ook.", "doet": [a, b, {"deeltjes": "ster"}, a, b]}

static func vriesmuts(p := {}) -> Art.Plaat:
	var kl := {"d": Bontmuts.BONT[3], "r": Palet.GEEL[2], "R": Palet.GEEL[3], "l": Palet.GEEL[1], "w": Bontmuts.BONT[1], "W": Bontmuts.BONT[2], "k": Palet.GROT[4], "c": Color("#FFFDF6"), "o": Palet.VUUR, "y": Palet.LICHT}
	var boven: Array = [[".............", "....ddddd....", "..ddlrrrRdd..", ".dllrrrrrRRd."], ["....ddddd....", "..ddlrrrRdd..", ".dllrrrrrRRd.", ".dlrrrrrrrRd."]][int(p.get("beeld", 0))]
	var muts := Teken.vel(boven + [".dlrrrrrrRRd.", ".dwwWwwWwwWd.", "dwwWwwWwwWwwd", "dwwwdddddwWwd", "dwWwd...dwwWd", "dwwWd...dwWwd", ".dwd.....dwd.", "..r.......R.."], kl)
	return M.samen([[halo(20, 16), -4, -6], [Teken.vel(["..y..", ".yoy.", "..o..", "..c..", "..c..", ".ccc.", "kkkkk"], kl), -11, 0], [muts, 3, 1]])

## Alleen voor de slagschaduw van iets wat als plaatje getekend is: een rond blok van r breed en h hoog.
static func klos(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, p.get("r", 5.0), p.get("h", 10), Palet.HOUT[4])
	return v
