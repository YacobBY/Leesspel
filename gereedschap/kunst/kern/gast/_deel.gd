# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## DE ZES DIEREN VAN HET REKENSPEL (hond poes konijn gans vos muis): elk een bestand kern/gast/<dier>.gd, en hier wat ze delen.
## Wie aan een dier werkt raakt alleen dat ene bestand aan. Kijken: `./keur.sh dier hond` (LEESMIJ.md, "Een van de zes verbeteren").
##
## Raster: x = van achteren (0) naar voren (29), y = hoogte (0 = vloer), z = opzij (0..15, hart op 7.5; z 15 is de kant die je ziet).
## Het voetpunt is (13, 0, 7.5). Kern/gasten_maat.gd bouwt het daarna opnieuw op, op 3/4.
##
## Wat er in zo'n bestand staat:
##   PAL                     kleuren: b vacht, d donkerder, e accent, l licht
##   SJAAL                   hoe groot een sjaal is (opties van Gasten.sjaaltje)
##   maak(p) -> voxels       lijf, kop, oren, staart en tekening in houding p
##   ankers(p)               waar kleding zit: kop [midden x, bovenkant y, halve lengte, halve breedte], hals [x0, y0, x1, y1, straal, halve breedte,
##                           plek op de as, dikte], romp [x0, x1, y0, y1] = wat een jas kleurt (leeg = uit de hals gerekend)
##   kop_vrij(p)             laagste laag van een hoed;  ogen_van(p) en bek(p)   waar ogen en bek zitten
## En als je wilt (mag weg):
##   HOUDING {naam: {...}}   eigen stand voor een houding; gaat voor op HOUDING hieronder en op POSE in gasten.gd
##   STAND {stand: {...}}    waar de kop zit in een stand; gaat voor op STAND hieronder
##   OGEN {oog: [dichtbij, ver]}   eigen ogen in pixels, zoals in gasten_oog.gd
##   kleed(stuk, v, p, a, o, y0) -> bool    zelf een kledingstuk maken (naam en opties uit gasten_kostuum.gd); true = gedaan
##   trek(naam, v, p, C) -> bool            zelf een eigen gezichtstrek maken (vlek, baard, snor ...); true = gedaan
##   pixels(p, C, pak) -> [...]             losse pixels over het dier heen, bij een merk: {"op": merk, "rijen": ["nN", ".N"], "kl": {"n": Color},
##                           "schuif": [0, 0], "achter": false}. Goed voor neus, strepen, snorharen. Zet het merk in maak() met merk().
##
## Standen (p.stand): "vier" op vier poten, "zit" rechtop op zijn billen, "op" op de achterpoten, "lig" opgerold. De drie laatste bouwt lijf() echt in die
## vorm; ze worden dus niet achteraf gebogen. Van achteren (p.achter = 1) staat de kop dichterbij en lager: anders lijkt het een lama.
const V := preload("res://kern/vorm.gd")
const Klein := preload("res://kern/gasten_klein.gd")

const WIT := Color("#FFF7EC")
const OOG := Color("#5B4840")
const NEUS := Color("#7E6255")
const MOND := Color("#8C4650")
const TONG := Color("#EE93A0")
const BAND := Color("#6BC5A4")

# ------------------------------------------------------------------------ houdingen

## Wat er bij deze zes anders is dan in POSE en POSE_EXTRA (gasten.gd). Erbij: `haren` 1 = de vacht staat overeind; `leun` = zoveel voxels naar achteren
## op 10 hoog; `spreid` = poten wijd; poot 4 = twee voorpoten hoog, 5 = twee voorpoten half hoog.
const HOUDING := {
	"schrikA": {"hx": -2, "hy": 3, "steiger": 0, "hop": 5, "spreid": 2, "leun": 3, "haren": 1, "oor": "schrik", "staart": "schrik"},
	"schrikB": {"hx": -2, "hy": 1, "steiger": 0, "spreid": 1, "leun": 4, "haren": 1, "oor": "schrik", "staart": "schrik"},
	"juichA": {"stand": "op", "hy": 0, "steiger": 0, "hop": 4, "poot": 4},
	"juichB": {"stand": "op", "hy": 0, "steiger": 0, "poot": 5},
	"wuifA": {"stand": "zit"}, "wuifB": {"stand": "zit"},
	"wijs": {"stand": "zit", "hx": 0, "hy": 0},
	"zit": {"stand": "zit", "zit": 0, "hy": 0}, "zitsip": {"stand": "zit", "zit": 0, "hy": -2},
	"slaaptA": {"stand": "lig", "lig": 0, "hy": 0}, "slaaptB": {"stand": "lig", "lig": 0, "hy": 0}, "lig": {"stand": "lig", "lig": 0, "hy": 0},
}
## Per stand: hoeveel de kop verschuift en waar de hals begint (voor de hond; een ander dier zet zijn eigen STAND). achter = hetzelfde, van achteren gezien.
const STAND := {
	"vier": {"kop": [0, 0], "hals": [16, 12], "achter": [-5, -3]},
	"zit": {"kop": [-4, 3], "hals": [13, 12], "achter": [-5, 0], "romp": [3, 14, 6, 15]},
	"op": {"kop": [-9, 3], "hals": [12, 14], "achter": [-10, 3], "romp": [5, 13, 6, 15]},
	"lig": {"kop": [-2, -10], "hals": [15, 6], "achter": [-5, -9], "romp": [3, 14, 2, 12]},
}

## Maakt een houding af voor een dier: eerst die van gasten.gd, dan die van hier, dan die van het dier zelf; en zet de kop op zijn plek.
static func houding(naam: String, basis: Dictionary, dier: Object, achter := false) -> Dictionary:
	var k: Dictionary = dier.get_script_constant_map()
	var p := basis.merged(HOUDING.get(naam, {}), true).merged(k.get("HOUDING", {}).get(naam, {}), true)
	var stand: String = p.get("stand", "vier")
	var s: Dictionary = (STAND[stand] as Dictionary).merged(k.get("STAND", {}).get(stand, {}), true)
	p["stand"] = stand
	var kop: Array = s["achter"] if achter else s["kop"]
	p["kx"] = kop[0]
	p["ky"] = kop[1]
	p["hals"] = s["hals"]
	if s.has("romp"): p["romp"] = s["romp"]
	if achter:
		p["achter"] = 1
		p["hy"] = mini(p["hy"], 0)             # anders komt de lange nek terug
	return p

## Plek van de kop ten opzichte van rust: gebruik deze twee, niet p.hx en p.hy.
static func hx(p: Dictionary) -> int: return int(p["hx"]) + int(p.get("kx", 0))
static func hy(p: Dictionary) -> int: return int(p["hy"]) + int(p.get("ky", 0))

## Buigt de voxels na het aankleden: optillen, naar achteren leunen.
static func buig(v: Array, p: Dictionary) -> void:
	var leun := float(p.get("leun", 0))
	var hop := int(p.get("hop", 0))
	for q in v:
		if leun != 0.0: q["x"] -= roundi(leun * (0.9 if q.get("deel", "") == "kop" else clampf((float(q["y"]) - 4.0) / 10.0, 0.0, 1.0)))   # de kop gaat in zijn geheel mee
		q["y"] += hop

# ------------------------------------------------------------------------- bouwstenen

## Alles in de doos a..b waarvoor binnen(x, y, z) waar is.
static func vul(v: Array, a: Vector3, b: Vector3, k: Color, binnen: Callable) -> void:
	var van := v.size()
	for x in range(floori(a.x), ceili(b.x) + 1):
		for y in range(maxi(0, floori(a.y)), ceili(b.y) + 1):
			for z in range(floori(a.z), ceili(b.z) + 1):
				if binnen.call(float(x), float(y), float(z)): v.append({"x": x, "y": y, "z": z, "k": k})
	if V.fijn: V._hoekjes(v, binnen, van)

## Een staaf met ronde einden, van dikte ra naar rb: arm, poot, staart.
static func staaf(v: Array, a: Vector3, b: Vector3, ra: float, rb: float, k: Color) -> void:
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.001)
	var r := Vector3.ONE * (maxf(ra, rb) + 1.0)
	vul(v, a.min(b) - r, a.max(b) + r, k, func(x: float, y: float, z: float) -> bool:
		var q := Vector3(x, y, z)
		var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0)
		return q.distance_to(a + ab * t) <= lerpf(ra, rb, t) + 0.35)

## Staven achter elkaar: punten = [[x, y, z, straal, kleur], ...]; elk stuk heeft de kleur van zijn eindpunt.
static func slang(v: Array, punten: Array) -> void:
	for i in range(1, punten.size()):
		var a: Array = punten[i - 1]
		var b: Array = punten[i]
		staaf(v, Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]), a[3], b[3], b[4])

## Een plat blad (oor): midden, lengterichting, breedterichting, halve lengte, halve breedte, halve dikte; `spits` 0..0.6 = punt smaller.
static func blad(v: Array, m: Vector3, langs: Vector3, dwars: Vector3, lang: float, breed: float, dik: float, k: Color, spits := 0.28) -> void:
	langs = langs.normalized()
	dwars = (dwars - langs * dwars.dot(langs)).normalized()
	var plat := langs.cross(dwars)
	var r := Vector3.ONE * (lang + 1.0)
	vul(v, m - r, m + r, k, func(x: float, y: float, z: float) -> bool:
		var q := Vector3(x, y, z) - m
		var t := q.dot(langs) / (lang + 0.35)
		if absf(t) >= 1.0: return false
		var b := (breed + 0.35) * sqrt(1.0 - t * t) * (1.0 - spits * t)
		return pow(q.dot(dwars) / b, 2) + pow(q.dot(plat) / (dik + 0.35), 2) <= 1.0)

## Zegt van de voxels vanaf `van` bij welk deel ze horen: een jas of broek laat "kop", "poot" en "staart" met rust.
static func deel(v: Array, van: int, naam: String) -> void:
	for i in range(van, v.size()): v[i]["deel"] = naam

## Onthoudt een punt voor pixels(): de voorste voxel bij (y, z). Buigt mee met het lijf.
static func merk(v: Array, naam: String, y: int, z: int) -> void:
	var wie := -1
	for i in v.size():
		if v[i]["z"] == z and v[i]["y"] == y and (wie < 0 or v[i]["x"] > v[wie]["x"]): wie = i
	if wie >= 0: v[wie]["merk"] = v[wie].get("merk", []) + [naam]

# ------------------------------------------------------------------------------- lijf

## Het lijf van een viervoeter met zijn poten, zonder staart, hals en kop. m = {"xs": [achter, voor], "zs": [ver, dichtbij], "dik", "hoog" (been), "been", "teen"
## (kleuren), "romp": [x, y, rx, ry, rz], "voet": lengte van een achtervoet, "bef": breedte van de lichte borst,
## "schaal" en "uit": hoe lang de armen zijn en hoe ver opzij}
static func lijf(v: Array, p: Dictionary, C: Dictionary, m: Dictionary) -> void:
	match p.get("stand", "vier"):
		"zit": _zit(v, p, C, m)
		"op": _op(v, p, C, m)
		"lig": _lig(v, p, C, m)
		_: _vier(v, p, C, m)

static func _bef(v: Array, C: Dictionary, x: float, y0: float, y1: float, b: float) -> void: V.verf(v, x, 30, y0, y1, 7.5 - b, 7.5 + b, C["l"])

static func _been(v: Array, x: int, y: int, z: int, m: Dictionary, hoog: int, C: Dictionary) -> void:
	V.bx(v, x, y, z, m["dik"], hoog, m["dik"], m["been"])
	var n := v.size()
	V.bx(v, x, y, z, int(m["dik"]) + 1, 2, m["dik"], m["teen"])
	V.verf(v, x, x + int(m["dik"]), y + 1, y + 1, z + int(m["dik"]) / 2, z + int(m["dik"]) / 2, (m["teen"] as Color).lerp(m["been"], 0.6))
	deel(v, n, "poot")

static func _vier(v: Array, p: Dictionary, C: Dictionary, m: Dictionary) -> void:
	var duw := duwen(p["stap"])
	var wijd := int(p.get("spreid", 0))
	for i in 4:
		var x: int = m["xs"][i / 2] + int(duw[i]) * 2 + (wijd * 2 if i > 1 else -wijd)
		var y := 1 if int(duw[i]) > 0 else 0
		_been(v, x, y, m["zs"][i % 2] + (0 if wijd < 2 else (-1 if i % 2 == 0 else 1)), m, int(m["hoog"]) - y, C)
	var r: Array = m["romp"]
	V.ell(v, r[0], r[1], 7.5, r[2], r[3], r[4], C["b"], {"e": m.get("e", 3.4), "ymin": int(m["hoog"]) - 2})
	_bef(v, C, r[0] + r[2] * 0.5, 5, 9, m["bef"])
	if p.get("haren", 0):                      # de vacht op de rug overeind
		var top := roundi(float(r[1]) + float(r[3]))
		for i in 4: V.bx(v, roundi(float(r[0])) - 5 + i * 3, top, 6, 1, 2, 4, C["d"])

static func _zit(v: Array, p: Dictionary, C: Dictionary, m: Dictionary) -> void:
	var r: Array = m["romp"]
	var rz: float = r[4]
	V.ell(v, 7.5, 4.6, 7.5, 5.0, 4.6, rz, C["b"], {"e": 3.0, "ymin": 0})
	V.ell(v, 11.0, 9.0, 7.5, 4.8, 5.6, rz - 0.5, C["b"], {"e": 3.0, "ymin": 1})
	_bef(v, C, 14, 2, 12, m["bef"])
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		V.ell(v, 8.5, 3.8, 7.5 + kant * (rz - 1.0), 4.0, 3.8, 2.0, C["b"], {"e": 2.6, "ymin": 0})       # de bil
		var n := v.size()
		V.bx(v, 15 - int(m["voet"]) + 1, 0, roundi(7.5 + kant * (rz - 0.3)) - 1, m["voet"], 2, 3, m["teen"])
		deel(v, n, "poot")
		if i == 1 and p.get("poot", 0): arm(v, p, C, m, Vector3(13.0, 9.0, 7.5 + rz - 2.0), 1.0)
		else: _been(v, int(m["xs"][1]) - (1 if i == 0 else 0), 0, m["zs"][i], m, 9, C)

static func _op(v: Array, p: Dictionary, C: Dictionary, m: Dictionary) -> void:
	var r: Array = m["romp"]
	var rz: float = r[4]
	var los: bool = p.get("hop", 0)
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var z: int = m["zs"][i]
		var x := 9 + (0 if not los else (2 if i == 0 else -1))          # in de sprong spartelen ze
		V.bx(v, x, 0, z, m["dik"], 6, m["dik"], m["been"])
		var n := v.size()
		V.bx(v, x, 0, z, m["voet"], 2, m["dik"], m["teen"])
		deel(v, n, "poot")
		V.ell(v, 10.0, 6.0, 7.5 + kant * (rz - 2.0), 3.6, 3.4, 2.4, C["b"], {"e": 2.6})
	V.ell(v, 10.6, 10.0, 7.5, 4.4, 6.0, rz - 0.4, C["b"], {"e": 3.0, "ymin": 4})
	_bef(v, C, 13, 4, 13, m["bef"])
	if p.get("poot", 0):
		arm(v, p, C, m, Vector3(11.5, 12.8, 7.5 + rz - 1.4), 1.0)
		arm(v, p, C, m, Vector3(11.5, 12.8, 7.5 - rz + 1.4), -1.0)

static func _lig(v: Array, p: Dictionary, C: Dictionary, m: Dictionary) -> void:
	var r: Array = m["romp"]
	var rz: float = r[4]
	var op := 1.0 if p.get("adem", 0) else 0.0
	V.ell(v, 9.5, 4.0 + op * 0.5, 7.5, 8.2, 4.6 + op * 0.5, rz + 0.4, C["b"], {"e": 2.8, "ymin": 0})
	V.ell(v, 6.0, 3.2, 7.5 + rz - 0.6, 3.8, 3.4, 1.8, C["b"], {"e": 2.6, "ymin": 0})
	for z: int in m["zs"]:
		var n := v.size()
		V.bx(v, 17, 0, z, 5, 2, m["dik"], m["teen"])
		deel(v, n, "poot")

## Een voorpoot vanaf schouder s: 1 wijst naar voren, 2 en 3 zwaaien naast de kop, 4 en 5 juichen (kant 1 = de kant die je ziet, -1 = de andere).
static func arm(v: Array, p: Dictionary, _C: Dictionary, m: Dictionary, s: Vector3, kant: float) -> void:
	var dik: float = float(m["dik"]) * 0.5 - 0.35
	var w: Array = {1: [[6.0, 1.6, 1.0], [14.5, 5.0, 1.0]], 2: [[0.0, 1.6, 3.4], [-1.0, 10.5, 4.6]], 3: [[-0.5, 1.6, 3.4], [-4.0, 9.5, 5.4]],
		4: [[1.0, 2.6, 2.6], [1.6, 10.0, 4.2]], 5: [[1.0, 0.8, 3.4], [2.0, 6.5, 6.0]]}[int(p["poot"])]
	var maat: float = m.get("schaal", 1.0)
	var e := s + Vector3(w[0][0], w[0][1], w[0][2] * kant) * maat
	var h := s + Vector3(w[1][0], w[1][1], w[1][2] * kant) * maat + Vector3(0, 0, float(m.get("uit", 0.0)) * kant)
	var n := v.size()
	staaf(v, s, e, dik, dik, m["been"])
	staaf(v, e, h, dik, dik, m["been"])
	deel(v, n, "arm")
	n = v.size()
	staaf(v, e.lerp(h, 0.72), h, dik + 0.3, dik + 0.35, m["teen"])
	deel(v, n, "poot")

## Een halsband: een ring om het lijf op hoogte y en y + 1, zonder kop en poten; `van` = vanaf deze x.
static func band(v: Array, y: int, k: Color, van := 0) -> void:
	for q in v:
		if int(q["y"]) in [y, y + 1] and int(q["x"]) >= van and int(q["x"]) < 18 and not q.has("deel"): q["k"] = k

## Welke poot naar voren stapt: schuin (linksachter + rechtsvoor samen).
static func duwen(stap: int) -> Array:
	var s := 1 if stap == 1 else (-1 if stap == 2 else 0)
	return [s, -s, -s, s]

# ----------------------------------------------------------------------------- gezicht

## Ogen: een blok aan weerskanten van de kop, gespiegeld in z. Met `stempel` alleen een merkteken; het oog komt er na het bakken in pixels op.
static func ogen(v: Array, p: Dictionary, x: int, y: int, z1: int, z2: int, o: Dictionary) -> void:
	var h: int = o.get("h", 2)
	var w: int = o.get("w", 2)
	if p.has("stempel"):          # zie gasten_oog.gd
		Klein.merk(v, y + h / 2, z1 + w - 1 if w > 1 else z1, z2 - w + 1 if w > 1 else z2)
		return
	var dik: int = o.get("dik", 2)
	var yy := y
	var kl := OOG
	var oog: int = p["oog"]
	if oog == 1:            # blij: dichtgeknepen
		yy = y + h - 1
		h = 1
	elif oog == 2:          # sip: half dicht
		h = maxi(1, h - 1)
	elif oog == -1:         # kijkt naar beneden
		yy = y - 1
	elif oog == 4 and w > 1:   # geschrokken: groot en rond, met een kleine pupil
		V.verf(v, x, x + dik - 1, y - 1, y + h, z1 - 1, z1 + w - 1, WIT)
		V.verf(v, x, x + dik - 1, y - 1, y + h, z2 - w + 1, z2 + 1, WIT)
		V.verf(v, x, x + dik - 1, y, y + h - 1, z1, z1, OOG)
		V.verf(v, x, x + dik - 1, y, y + h - 1, z2, z2, OOG)
		return
	elif oog == 3:          # slaapt
		yy = y
		h = 1
		w = w + 1
		kl = NEUS
	V.verf(v, x, x + dik - 1, yy, yy + h - 1, z1, z1 + w - 1, kl)
	V.verf(v, x, x + dik - 1, yy, yy + h - 1, z2 - w + 1, z2, kl)
	if h > 1 and o.get("glans", true):
		V.verf(v, x, x + dik - 1, yy + h - 1, yy + h - 1, z1, z1, WIT)
		V.verf(v, x, x + dik - 1, yy + h - 1, yy + h - 1, z2, z2, WIT)

## Mond: 1 = open (blij, hapt), 2 = hangende mondhoeken (sip), 3 = praat of roept. Nooit boos.
static func mond(v: Array, p: Dictionary, x: int, y: int, z1: int, z2: int, zacht: Color) -> void:
	var m: int = p["mond"]
	if m == 1:
		V.verf(v, x, x + 1, y, y, z1 + 1, z2 - 1, NEUS)
	elif m == 3:            # wijd open, van opzij en van voren te zien
		V.verf(v, x - 2, x + 1, y - 1, y, z1, z2 + (3 if p["oog"] != 4 else 0), MOND)
		V.verf(v, x, x + 1, y - 1, y - 1, z1 + 1, z2 - 1, TONG)
	elif m == 2:
		V.verf(v, x, x + 1, y, y, z1, z1, zacht)
		V.verf(v, x, x + 1, y, y, z2, z2, zacht)

# ------------------------------------------------------------------------ na het bakken

## Schrikogen: groot, rond en wit met een kleine pupil, zoals op het portret. [dichtbij, ver]; per soort oog uit gasten_oog.gd.
const SCHRIK := {
	"gewoon": [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	"groot": [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	"gans": [["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."], ["..X", ".Xw", "Xww", "XwX", "XwX", ".Xw", "..X"]],
}
## Wat dit dier in gasten_oog.gd vervangt: schrikogen, en zijn eigen OGEN.
static func ogen_tabel(dier: Object, soort: String) -> Dictionary:
	return {4: SCHRIK[soort]}.merged(dier.get_script_constant_map().get("OGEN", {}), true)

const PLOOI := 4                 ## zoveel voxels moet iets voor iets anders zitten voor een lijntje

## Een zacht lijntje waar het ene deel voor het andere langs gaat (kop voor lijf, staart voor bil, poot voor buik): dezelfde rand als om het dier, maar
## lichter. Zonder dat loopt een kop in rust, sip of slaap over in een lijf van dezelfde kleur. `v` = de gedraaide voxels.
static func plooi(img: Image, v: Array, dx: int, dy: int) -> void:
	var b := img.get_width()
	var h := img.get_height()
	var diep := PackedInt32Array()
	diep.resize(b * h)
	diep.fill(-9999)
	const VLEK := [[-1, 0], [0, 0], [-2, 1], [-1, 1], [0, 1], [1, 1], [-2, 2], [-1, 2], [0, 2], [1, 2], [-2, 3], [-1, 3], [0, 3], [1, 3]]
	for q in v:
		var x: int = q["x"]
		var y: int = q["y"]
		var z: int = q["z"]
		var i := ((x + z) - (y + 1) * 2 - dy) * b + (x - z) * 2 - dx
		var d := x + y + z
		for s in VLEK:
			var j: int = i + s[1] * b + s[0]
			if diep[j] < d: diep[j] = d
	var oud: Image = img.duplicate()
	for y in range(1, h - 1):
		for x in range(1, b - 1):
			var i := y * b + x
			if diep[i] == -9999: continue
			var voor := -1
			for s: int in [b, -b, 1, -1]:
				if diep[i + s] - diep[i] >= PLOOI and (voor < 0 or diep[i + s] > diep[voor]): voor = i + s
			if voor < 0: continue
			var k := oud.get_pixel(voor % b, voor / b)
			img.set_pixel(x, y, oud.get_pixel(x, y).lerp(Color(k.r * 0.58, k.g * 0.58, k.b * 0.58), 0.62))
