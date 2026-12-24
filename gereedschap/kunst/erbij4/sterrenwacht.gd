# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sterrenwacht in aflevering 4. De kijker hangt naar de grond, met een leeg gat voorin. Is hij heel, dan zwenkt hij omhoog tot aan de
## rand van de lucht. Het bord is het zonrijm: vier regels, het laatste woord is een losse steen. Bij elke regel die gelezen wordt komt er warmte aan de rand van de lucht (gloed_1 tot 4); is de zon er, dan is het ook hier dag (gloed_dag).
## Binnen, in de koepel, zet het kind wiel, touw en glas erin en kijkt het; hier buiten is de kijker alleen nog beeld (de plek `koepel` mag kijker(), deel() en _gloed() hieronder gebruiken). De deur staat op een
## kier, en achter de raket loopt een pad naar de rand: stippen tot het stuk klaar is (pad_halte_dicht), dan een gelopen pad (pad_halte).
## Boven het toneel gaat bij het kloppen een rond beeld open (kijkrond): twee dingen op dezelfde plek, het beeld en de koperen rand, allebei uit de atlas `kijkrond` van figuren.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const W := preload("res://plekken/sterrenwacht/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const LEVEND := N.LEVEND + ["kijker4", "deel", "bord4", "maanbal4", "deur4"]
const REGELS := {"winter": {"kaal": ["bord4", "kussen4", "wijzer4"]}}

const TOREN := [35, 11]
const ROND := [135, 74]              ## het midden van het ronde beeld, in pixels
const SCHEEF := -17.0                ## zo ver hangt de kijker onder de streep (graden); STAND[0] van de gewone plek is 52 omhoog
const GOED := 9.0

static func tabel() -> Dictionary:
	return N.tabel().merged({"kijker4": kijker, "deel": deel, "bord4": bord, "kussen4": kussen, "maanbal4": maanbal, "deur4": deur, "wijzer4": wijzer})

static func bouw(e) -> void:
	var nl := {"nachtlicht": [0.55, 1.0, 0.0]}
	e.bij("kijker", [["kijker_scheef", "kijker4", {"hoek": SCHEEF}], ["kijker_goed", "kijker4", {"hoek": GOED, "heel": true}]], nl)
	e.bij("deur", [["deur_kier", "deur4", {}]], {"nachtlicht": [0.72, 0.4, 0.8]})
	e.bij("sterrenbord", [["bord_vier", "bord4", {}], ["bord_los#0", "bord4", {"los": 1}], ["bord_los#1", "bord4", {"los": 2}], ["bord_goed#0", "bord4", {"goed": 1}], ["bord_goed#1", "bord4", {"goed": 2}], ["bord_goed#2", "bord4", {"goed": 3}]],
		{"nachtlicht": [0.45, 1.0, 0.0]})
	e.ding("tuurkussen", [["tuurkussen", "kussen4", {}]], 116, 88, {"y": 10, "d": 8, "schaduw": false, "wanneer": "kussen_gebracht", "nachtlicht": [0.5, 1.0, 0.0]})
	var q: Vector2 = e.p.voxel(257, 27)
	e.ding("maanbal", [["maanbal4", "maanbal4", {}]], q.x, q.y, {"ver": true, "nachtlicht": [1.0, 0.0, 0.0], "wanneer": ["grapje", "boomhut/maanbal"]})
	q = e.p.voxel(ROND[0], ROND[1])
	e.vreemd("kijkrond", "kijkrond", ["leeg4"], q.x, q.y, {"d": 2000})
	e.vreemd("kijkrand", "kijkrond", ["leeg4"], q.x, q.y, {"d": 2001})
	e.sporen("sporen", [["beer", [[134, 236], [112, 254], [80, 268], [40, 280], [2, 290]]], ["gans", [[140, 244], [120, 266], [86, 282], [44, 294], [4, 304]]], ["streep", [[146, 250], [128, 276], [94, 294], [50, 306], [8, 316]]]],
		{"wanneer": ["niet", "zon_op"], "vlak": [66, 254, 60, 48], "sterk": 0.85})
	# --- het pad naar de rand, achter de raket langs: eerst alleen stippen in de sneeuw, na het stuk een gelopen pad
	if e.jaar == "winter": e.plat("pad_halte", [["pad_halte_dicht", _padbeeld(e, false)], ["pad_halte", _padbeeld(e, true)]], {"vlak": PAD_VLAK})
	q = e.p.voxel(WIJZER[0], WIJZER[1])
	e.ding("wijzer", [["wijzer4", "wijzer4", {}]], q.x, q.y, {"nachtlicht": [0.6, 1.0, 0.0]})
	if e.jaar == "winter": e.plat("gloed", [["leeg_gloed", N.leeg()]] + range(1, 5).map(func(t): return ["gloed_%d" % t, _gloed(e, t)]) + [["gloed_dag", _dag(e)]], {"vlak": [0, 60, 90, 70]})

const WIJZER := [224, 240]            ## het voetpunt van de wegwijzer, in pixels
const PAD_VLAK := [212, 222, 58, 32]
static func _pad(t: float) -> Array: return [lerpf(206.0, 278.0, t), 251.0 - 26.0 * t + 5.0 * sin(t * PI)]

## Het pad in de kleur van de grond die er ligt. open: een gelopen baan met een diepere rand, naar de rand toe steeds warmer. Anders een rij ronde stippen.
static func _padbeeld(e, open: bool) -> Art.Plaat:
	var diep := {}                                                        # pixel -> [hoe ver van het midden 0 tot 1, hoe ver op het pad 0 tot 1]
	var half := 3.6 if open else 1.5
	var baan: Array = N.Sporen._baan(range(9).map(func(i): var w: Vector2 = e.p.voxel(_pad(i / 8.0)[0], _pad(i / 8.0)[1]); return w))
	for i in baan.size():
		var langs := i * 0.5
		var naast := Vector2(-baan[i][1].y, baan[i][1].x)
		var k := -half
		while k <= half:
			var d := absf(k) / half
			if not open: d = Vector2(fposmod(langs, 5.4) - 1.6, k).length() / half
			var w: Vector2i = e.p.pixel(baan[i][0].x + naast.x * k, baan[i][0].y + naast.y * k)
			if d <= 1.0: for s: Vector2i in [Vector2i.ZERO, Vector2i(1, 0)]: diep[w + s] = [minf(d, diep.get(w + s, [9.0])[0]), langs / (baan.size() * 0.5)]
			k += 0.2
	var img := Image.create_empty(e.p.b, e.p.h, false, Image.FORMAT_RGBA8)
	for w: Vector2i in diep:
		if w.x < 0 or w.y < 0 or w.x >= e.p.b or w.y >= e.p.h or e.p._laag[w.y * e.p.b + w.x] != 2: continue
		var c: Color = e.beeld_af.get_pixelv(w)
		var m: Vector3 = Vector3(0.62, 0.66, 0.86) if diep[w][0] > 0.8 or not open else Vector3(0.82, 0.80, 0.90)
		c = Color(c.r * m.x, c.g * m.y, c.b * m.z)
		if open: c = c.lerp(Color("#FFE0A6"), 0.18 + 0.15 * floorf(diep[w][1] * 4.0) if diep[w][0] <= 0.8 else 0.1)
		if open and diep[w][0] <= 0.7 and Ruis.punt(w.x / 3, w.y / 2, 6) > 0.86: c = c.lightened(0.18)
		c.a = 1.0
		img.set_pixelv(w, c)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

static func gegevens() -> Dictionary:
	return {"niet_samen": ["kijkrand", "kijkrond"],
		"uitgangen": [
			{"id": "ruine", "naar": "ruine_toneel", "vlak": [0, 264, 44, 54], "loop": [38, 98], "richting": "links"},
			{"id": "koepel", "naar": "koepel", "vlak": [126, 168, 34, 62], "loop": [37, 47], "richting": "deur"},
			{"id": "halte", "naar": "zonhalte", "vlak": [226, 218, 44, 40], "loop": [77, 27], "richting": "rechts"}],
		"grapjes": [
			{"id": "kijker", "ding": "kijker", "vlak": [80, 70, 96, 92], "geluid": "knars", "doet": [{"schud": 1}, {"wacht": 200}, {"schud": 1}]},
			{"id": "maanbal", "ding": "maanbal", "vlak": [244, 12, 26, 28], "geluid": "tring", "zin": "Hoi! Ik hang hier al sinds de herfst.", "doet": [{"hop": 4}, {"wacht": 200}, {"hop": 2}, {"deeltjes": "ster"}]}]}

const TUUR := ["uil@sterrenkijker", "gast"]
const KOMMA := ["muis@komma", "maatje"]
const STANDEN := [
	{"naam": "de kijker hangt scheef, de deur op een kier", "beeld": {"kijker": "kijker_scheef", "sterrenbord": "bord_vier", "deur": "deur_kier"}, "weg": ["tuurkussen", "maanbal"], "dieren": [["vos@speler", "speler"], KOMMA]},
	{"naam": "de zon is gezien, Tuur is buiten", "beeld": {"kijker": "kijker_goed", "sterrenbord": "bord_los#0", "deur": "deur_kier"}, "dieren": [["poes@speler", "speler"], KOMMA, TUUR]},
	{"naam": "hij klopt", "beeld": {"kijker": "kijker_goed", "sterrenbord": "bord_goed#0", "kijkrand": "rand", "kijkrond": "zon_klopt#2", "deur": "deur_kier", "gloed": "gloed_4"}, "dieren": [["hond@speler", "speler"], KOMMA, TUUR]},
	{"naam": "regel 1", "beeld": {"kijker": "kijker_goed", "sterrenbord": "bord_goed#0", "gloed": "gloed_1", "deur": "deur_kier"}, "dieren": [["konijn@speler", "speler"], KOMMA, TUUR]},
	{"naam": "regel 3", "beeld": {"kijker": "kijker_goed", "sterrenbord": "bord_goed#2", "gloed": "gloed_3", "deur": "deur_kier"}, "dieren": [["konijn@speler", "speler"], KOMMA, TUUR]},
	{"naam": "na het stuk: dag, het pad is open", "beeld": {"kijker": "kijker_goed", "sterrenbord": "bord_goed#0", "gloed": "gloed_dag", "deur": "deur_kier", "pad_halte": "pad_halte"}, "weg": ["sporen", "maan", "kip", "valster", "fonkel0", "fonkel1", "fonkel2", "fonkel3", "vuurtoren"], "dieren": [["konijn@speler", "speler"], KOMMA, TUUR]}]

# ------------------------------------------------------------------ de deur en de wegwijzer

## De deur staat op een kier: het blad een klein stuk naar buiten gedraaid, rechts ervan warm licht, dat over de drempel op de mat valt.
static func deur(_p := {}) -> Art.Plaat:
	var v: Array = []
	for x in range(-8, 7):
		for y in range(0, 25): if Vector2(x + 1, maxi(0, y - 16)).length() <= 6.6: v.append({"x": x, "y": y, "z": 0, "k": Palet.VUUR if y < 1 or x == 6 else (Palet.LICHT_D if y < 9 else Palet.LICHT)})
	var hoek := deg_to_rad(17.0)
	for x in range(-8, 7):
		for y in range(0, 25):
			if Vector2(x + 1, maxi(0, y - 16)).length() > 6.6: continue
			v.append({"x": roundi(-8 + (x + 8) * cos(hoek)), "y": y, "z": 1 + roundi((x + 8) * sin(hoek)), "k": W._deurkleur(x, y)})
	Vorm.bx(v, 3, 10, 6, 1, 2, 1, Palet.GEEL[2])                      # de knop
	var licht := Image.create_empty(44, 26, false, Image.FORMAT_RGBA8)       # de baan licht op de grond: van de kier naar voren, steeds breder en zwakker
	for y in 26:
		for x in 44:
			var ver := y / 26.0
			var links := 13.0 - y * 0.55
			if x < links or x > links + 7.0 + y * 0.75: continue
			if ver > 0.55 and (x + y) % 2 == 0: continue
			licht.set_pixel(x, y, Color(Palet.LICHT_D, 0.50 if ver < 0.3 else 0.34))
	return M.samen([[Art.Plaat.new(licht, -9, 6), 0, 0], [Art.bak(v), 0, 0]])

## De wegwijzer naar de rand: een arm die naar rechts wijst, met een zon erop. Er ligt geen sneeuw op (kaal): anders zie je de zon niet.
static func wijzer(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 18, 2, Palet.HOUT[4])
	Vorm.bx(v, 0, 18, 0, 2, 1, 2, Palet.WITHOUT[0])
	for z in range(-12, 6):
		var half := 4 if z >= -8 else z + 12
		for y in range(12 - half, 13 + half):
			if y > 16: continue
			Vorm.bx(v, 2, y, z, 1, 1, 1, Palet.HOUT[3] if y == 12 - half else (Palet.HOUT[0] if y == mini(16, 12 + half) else Palet.HOUT[1]))
	for z in range(-7, 5):
		for y in range(8, 17):
			var u := Vector2(z + 1, y - 12)
			if u.length() < 2.3: Vorm.verf(v, 2, 2, y, y, z, z, Palet.GEEL[0] if u.y > 0 else Palet.GEEL[1])
			elif u.length() < 3.0: Vorm.verf(v, 2, 2, y, y, z, z, Palet.VUUR)
			elif u.length() < 4.6 and (u.x == 0 or u.y == 0 or absf(u.x) == absf(u.y)): Vorm.verf(v, 2, 2, y, y, z, z, Palet.VUUR)
	return v

# ------------------------------------------------------------------ de kijker

static func _r(hoek: float) -> Vector3: return Vector3(0, sin(deg_to_rad(hoek)), cos(deg_to_rad(hoek)))

## De buis onder een hoek. heel: het wiel, het touw en het glas zitten erin; anders is het gat voorin leeg. glim: het glas blinkt.
static func _kijkbuis(p: Dictionary) -> Array:
	var v: Array = []
	var hoek: float = p.get("hoek", GOED)
	var r := _r(hoek)
	var as_ := Vector3(0, W.AS, 0)
	var glas: bool = p.get("heel", false)
	var glim: bool = p.get("glim", false)
	var straal := func(t: float) -> float: return 7.4 if t > 0.90 else (6.0 if t > 0.62 else (6.6 if t > 0.58 else (5.0 if t > 0.30 else (5.6 if t > 0.26 else 4.2))))
	var kleur := func(t: float, d: float) -> Color:
		if t > 0.955 and d < 0.80:
			if glas: return Palet.LICHT if glim and d < 0.42 else (Palet.WATER[0] if d < 0.30 else Palet.WATER[1 if d < 0.6 else 2])
			return Palet.GROT[5] if d < 0.62 else Palet.GROT[4]
		if t > 0.955: return Palet.GEEL[1]
		if t > 0.90 or (t > 0.58 and t <= 0.62) or (t > 0.26 and t <= 0.30): return Palet.GEEL[2]
		return Palet.BLAUW[2] if t > 0.62 else (Palet.BLAUW[3] if t > 0.30 else Palet.BLAUW[4])
	W._buis(v, as_ - r * 10.0, as_ + r * W.LANG, straal, kleur, 7.4)
	var op := Vector3(0, r.z, -r.y) * 7.6
	W._buis(v, as_ + r * 20.0 + op, as_ + r * 34.0 + op, func(_t: float) -> float: return 1.7, func(t: float, _d: float) -> Color: return Palet.GEEL[2] if t < 0.14 or t > 0.86 else Palet.ROOD[1], 1.7)
	return v

## Alleen het stuk van de kijker dat je ziet: de rechterhelft van de koepel zit ervoor (zoals W.kijker).
static func kijker(p := {}) -> Art.Plaat:
	var buis := _kijkbuis(p)
	var koepel: Array = []
	W._koepel(koepel)
	var los := Art.bak(koepel, false)
	var samen := Art.bak(koepel + buis, false)
	var kaal := Art.bak(buis, false)
	var rond := Art.bak(buis, true)
	var uit := rond.img.duplicate() as Image
	var zicht := func(x: int, y: int) -> bool: return W._pix(kaal, x, y).a >= 0.5 and W._pix(samen, x, y) != W._pix(los, x, y)
	for y in uit.get_height():
		for x in uit.get_width():
			if uit.get_pixel(x, y).a < 0.5: continue
			var q := Vector2i(x + rond.dx, y + rond.dy)
			if zicht.call(q.x, q.y): continue
			if not (W._pix(kaal, q.x, q.y).a < 0.5 and (zicht.call(q.x, q.y + 1) or zicht.call(q.x, q.y - 1) or zicht.call(q.x + 1, q.y) or zicht.call(q.x - 1, q.y))): uit.set_pixel(x, y, W.LEEG)
	var pl := W.knip(Art.Plaat.new(uit, rond.dx, rond.dy))
	if not p.get("heel", false): return pl
	return M.samen([[pl, 0, 0], [deel({"soort": "touw", "hoek": p.hoek}), 0, 0], [deel({"soort": "wiel", "hoek": p.hoek}), 0, 0]])

const WIEL := Vector3(12, 34, 19)

## Een los deel op de kijker: "wiel" (op de as bij de koepel), "touw" (door een katrol aan de buis) of "glas" (voorin).
static func deel(p := {}) -> Art.Plaat:
	var v: Array = []
	var hoek: float = p.get("hoek", SCHEEF)
	var r := _r(hoek)
	var as_ := Vector3(0, W.AS, 0)
	match p.soort:
		"wiel": return _tandwiel(hoek)
		"touw":
			var haak: Vector3 = as_ + r * 27.0 + Vector3(5.6, 2.0, 0)
			Vorm.cil(v, haak.x, roundi(haak.y) - 1, haak.z, 1.8, 2, M.KOPER[3])
			var n := 40
			for i in n + 1:
				var t := float(i) / n
				var q := haak.lerp(WIEL + Vector3(0, 6, 1), t) - Vector3(0, sin(t * PI) * 2.6, 0)
				Vorm.bx(v, q.x, q.y, q.z, 1, 1, 1, Palet.ZAND[2] if i % 3 else Palet.ZAND[4])
			for i in 9: Vorm.bx(v, haak.x, haak.y - 2 - i, haak.z + roundi(sin(i * 0.7)), 1, 1, 1, Palet.ZAND[2] if i % 3 else Palet.ZAND[4])
			Vorm.ell(v, haak.x, haak.y - 12, haak.z, 1.4, 1.6, 1.4, Palet.ROOD[2])
		"glas":
			W._buis(v, as_ + r * 47.6, as_ + r * 51.4, func(_t: float) -> float: return 6.6, func(t: float, d: float) -> Color:
				return M.KOPER[1] if d > 0.84 else (Palet.WATER[0] if d < 0.30 or (t > 0.9 and d < 0.42) else Palet.WATER[1 if d < 0.6 else 2]), 6.6)
			Vorm.bx(v, as_.x + r.x * 51 - 2, as_.y + r.y * 51.4 + 3, as_.z + r.z * 51.4 + 1, 2, 1, 1, Palet.WITHOUT[0])
	return Art.bak(v)

## Het tandwiel, plat tegen de ring van de koepel (het vlak kijkt naar +z: rechts in beeld loopt het omlaag). Het draait mee met de hoek van de buis.
static func _tandwiel(hoek: float) -> Art.Plaat:
	const G := 25
	var img := Image.create_empty(G, G + 14, false, Image.FORMAT_RGBA8)
	var vol := {}
	for y in G + 14:
		for x in G:
			var u := x - 12.0
			var v := y - 18.5 - u * 0.5
			var d := Vector2(u, v).length()
			var a := atan2(v, u) + deg_to_rad(hoek * 2.0)
			var tand := cos(a * 9.0) > -0.05
			if d > (11.4 if tand else 8.9): continue
			if d > 3.6 and d < 6.6 and absf(cos(a * 2.0)) < 0.80: continue                # vier gaten, met spaken ertussen
			var licht := (u - v) / maxf(1.0, d)
			var k: Color = M.KOPER[1] if licht > 0.4 else (M.KOPER[2] if licht > -0.7 else M.KOPER[3])
			if d < 1.6: k = M.KOPER[4]
			elif d < 3.6: k = M.KOPER[0]
			elif d > 8.9: k = M.KOPER[2] if licht > 0.0 else M.KOPER[3]
			vol[Vector2i(x, y)] = k
	for q: Vector2i in vol: for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var w := q + s
		if not vol.has(w) and w.x >= 0 and w.y >= 0 and w.x < G and w.y < G + 14: img.set_pixelv(w, Color("#5A3F48"))
	for q: Vector2i in vol: img.set_pixelv(q, vol[q])
	var m := Vector2i(roundi((WIEL.x - WIEL.z) * 2.0), roundi(WIEL.x + WIEL.z - WIEL.y * 2.0))
	return Art.Plaat.new(img, m.x - 12, m.y - 18)

# ------------------------------------------------------------------ het bord, het kussen, de bal

## Het bord van het zonrijm: vier regels, het laatste woord een losse steen. los 1, 2: de steen hangt scheef en wiebelt. goed 1 tot 3: hij zit recht, en er loopt een glans over.
static func bord(p := {}) -> Art.Plaat:
	var v: Array = []
	for z: int in [-8, 8]: Vorm.bx(v, 0, 0, z, 2, 21, 1, Palet.HOUT[4])
	Vorm.bx(v, 0, 6, -9, 2, 14, 19, Palet.HOUT[2])
	Vorm.verf(v, 1, 1, 7, 18, -8, 8, Palet.PLEISTER[0])
	Vorm.bx(v, 0, 20, -10, 2, 1, 21, Palet.HOUT[3])
	for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1]]: Vorm.bx(v, 1, 23 + q[0], q[1], 1, 1, 1, Palet.GEEL[2])
	var los: int = p.get("los", 0)
	var goed: int = p.get("goed", 0)
	for q in [[17, 7, -5], [14, 7, -2], [11, 7, -6], [8, 7, 0]]:
		for z in range(q[2], q[1] + 1):
			if posmod(z * 3 + q[0], 5) == 0: continue
			Vorm.verf(v, 1, 1, q[0], q[0], z, z, Palet.GEEL[3] if goed and posmod(z + q[0] - goed * 5, 13) < 2 else Palet.HOUT[5])
	# de steen: een blokje dat uit het bord steekt. Rechts in beeld is -z.
	var st: Array = Palet.STEEN
	if los == 0: Vorm.bx(v, 1, 7, -7, 2, 3, 6, st[1])
	else:
		Vorm.verf(v, 1, 1, 7, 9, -7, -2, Palet.PLEISTER[3])                        # het lege vakje
		for z in range(-7, -1):
			var zak := roundi((-2 - z) * (0.55 if los == 1 else 0.35))
			Vorm.bx(v, 2, 6 - zak, z + (1 if los == 2 else 0), 2, 3, 1, st[1])
			if z in [-6, -5, -3]: Vorm.bx(v, 4, 7 - zak, z + (1 if los == 2 else 0), 1, 1, 1, st[5])
		Vorm.bx(v, 2, 9, -2, 2, 1, 1, Palet.GEEL[4])
	if los == 0:
		Vorm.verf(v, 2, 2, 9, 9, -7, -2, st[0])
		for z in [-6, -5, -3]: Vorm.verf(v, 2, 2, 8, 8, z, z, Palet.ROOD[2] if goed else st[5])
	var pl := Art.bak(v)
	if goed: pl = M.samen([[pl, 0, 0], [Teken.vel(["..o..", "..o..", "ooooo", "..o..", "..o.."] if goed == 1 else ["o.o", ".o.", "o.o"], {"o": Palet.LICHT}), 16, -12]])
	return pl

## Het kussen van Tuur: wit met blauwe sterren.
static func kussen(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 4.6, 0, 2.7, 5.4, 6.8, Palet.WITHOUT[0], {"e": 2.5, "ymin": 0})
	for z in [-6, 6]: for y in [0, 9]: Vorm.bx(v, 0, y, z, 1, 1, 1, Palet.BLAUW[2])
	for q in [[6, -3], [2, 2], [7, 3], [2, -4]]:
		for s in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: Vorm.oog(v, q[0] + s[0], q[1] + s[1], 1, Palet.BLAUW[3], 0)
	return v

## Een rood-wit balletje dat naast de maan is blijven hangen.
static func maanbal(_p := {}) -> Art.Plaat:
	return Teken.vel([".drd.", "drwwd", "drrwr", "dwrrd", ".dwd."], {"d": Color("#8E3F4D"), "r": Palet.ROOD[2], "w": Palet.WITHOUT[0]}, -2, -2)

# ------------------------------------------------------------------ de rand van de lucht

## De warme streep aan de rand van de lucht: 1 roze, 2 oranje, 3 goud, 4 licht tot halverwege. Alleen op de lucht, dus achter de bergen; die krijgen er zelf een zachte rand van.
static func _gloed(e, t: int, EIND := 146, midden_x := 96.0) -> Art.Plaat:
	var hoog: float = [0, 44.0, 62.0, 84.0, 116.0][t]
	var rij: Array = [null, [Palet.ROZE[2], Palet.ROZE[3], Palet.LILA[3]], [Palet.HERFST[1], Palet.ROZE[2], Palet.ROZE[3], Palet.LILA[3]], [Palet.GEEL[1], Palet.HERFST[1], Palet.HERFST[2], Palet.ROZE[2], Palet.LILA[3]],
		[Palet.GEEL[0], Palet.GEEL[1], Palet.HERFST[1], Palet.ROZE[2], Palet.ROZE[3], Palet.LILA[3]]][t]
	var dicht := {}                                                       # de maan en het kipje van sterren hangen ervoor
	for d in e.p.dingen:
		if not str(d.id) in ["maan", "kip"]: continue
		var hoek: Vector2i = e.p.pixel(d.x, d.z, d.y)
		for n: String in e.p.platen:
			if n != str(d.id) + "#0": continue
			var pl: Art.Plaat = e.p.platen[n]
			for y in pl.img.get_height(): for x in pl.img.get_width(): if pl.img.get_pixel(x, y).a > 0.5: dicht[hoek + Vector2i(pl.dx + x, pl.dy + y)] = true
	var img := Image.create_empty(e.p.b, EIND + 20, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in e.p.b:
			var i: int = y * e.p.b + x
			if dicht.has(Vector2i(x, y)): continue
			var midden := 1.0 - absf(x - midden_x) / 520.0                      # links achter de bergen komt hij op
			var h := (EIND - y) / (hoog * midden) + (Ruis.vlek(x, y * 3, 40.0, 5) - 0.5) * 0.10
			if e.p._laag[i] == 0:
				if h > 1.0: continue
				var trap := maxf(0.0, h) * rij.size()
				var k := mini(int(trap), rij.size() - 1)
				if trap - k > 0.72 and (x + y) % 2 == 0 and k < rij.size() - 1: k += 1
				var c: Color = rij[k]
				var s := 1.0 if h < 0.5 else (0.8 if h < 0.7 else (0.5 if h < 0.86 else 0.25))
				if h > 0.86 and (x + y) % 2: continue
				var onder: Color = e.beeld_af.get_pixel(x, y)
				img.set_pixel(x, y, onder.lerp(c, s))
			elif e.p._laag[i] == 1 and y < EIND - 4 and y > 40:                     # de toppen van de bergen vangen het licht
				var onder: Color = e.beeld_af.get_pixel(x, y)
				var s := [0, 0.10, 0.18, 0.28, 0.40][t] as float * clampf((EIND - 4.0 - y) / 30.0, 0.2, 1.0)
				img.set_pixel(x, y, onder.lerp(rij[mini(2, rij.size() - 1)], roundf(s * 10.0) / 10.0))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

const HEMEL := [Color("#A6CFF0"), Color("#B6D8F3"), Color("#C9DFF3"), Color("#DEE1F0"), Color("#F2DDE6"), Color("#FCDCD6"), Color("#FFE0C0"), Color("#FFE6AE"), Color("#FFEFBE")]      ## dezelfde ochtendlucht als bij de halte van de zon, om de hoek
const WOLKEN := [[34, 62, 10], [150, 40, 13], [232, 74, 9]]

## De zon is er: over de hele nachtlucht (sterren, melkweg) komt een ochtendlucht, en het dal erachter wordt licht. Alleen lucht en verte; het terras houdt zijn sneeuw.
static func _dag(e, EIND := 146) -> Art.Plaat:
	var img := Image.create_empty(e.p.b, e.p.h, false, Image.FORMAT_RGBA8)
	for y in e.p.h:
		for x in e.p.b:
			var laag: int = e.p._laag[y * e.p.b + x]
			if laag > 1: continue
			var c: Color
			if laag == 0:
				var t := float(y) / EIND * (HEMEL.size() - 1) + 2.4 * pow(maxf(0.0, 1.0 - (Vector2(x, y) - Vector2(96, EIND)).length() / 130.0), 1.6)
				c = HEMEL[clampi(floori(t + [0.0, 0.5, 0.75, 0.25][(x % 2) + 2 * (y % 2)] * 0.55 - 0.2), 0, HEMEL.size() - 1)]
				for w: Array in WOLKEN:
					for q: Array in [[0.0, 0.0, 1.0], [-1.0, 0.25, 0.62], [1.05, 0.2, 0.7], [1.9, 0.4, 0.4]]:
						if y <= w[1] + w[2] * 0.45 and (Vector2(x, y) - Vector2(w[0] + q[0] * w[2], w[1] + q[1] * w[2])).length() * (1.0 if y < w[1] else 1.2) < w[2] * q[2]: c = Color("#FFF8F0") if y < w[1] else Color("#F6E4EA")
			else:
				var onder: Color = e.beeld_af.get_pixel(x, y)
				var waas := lerpf(0.62, 0.42, clampf((y - 100.0) / 90.0, 0.0, 1.0))
				var fel := maxf(onder.r, maxf(onder.g, onder.b))
				if onder.r > onder.b + 0.05 and fel > 0.75: onder = Color(0.55, 0.62, 0.78)            # overdag brandt er geen licht achter de ramen
				c = Color(1.0 - (1.0 - onder.r) * (1.0 - waas), 1.0 - (1.0 - onder.g) * (1.0 - waas * 0.96), 1.0 - (1.0 - onder.b) * (1.0 - waas * 0.90))
				c.a = 1.0
			img.set_pixel(x, y, c)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)
