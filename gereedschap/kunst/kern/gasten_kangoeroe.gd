# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kangoeroe: rechtop op twee grote voeten, een dikke staart die op de grond steunt, korte voorpootjes, bladvormige oren die opzij
## staan, en een buidel op de buik. Zelfde raster als gasten.gd (x naar voren, y omhoog, z opzij met het hart op 7.5) en zelfde houdingen.
## Anders dan de viervoeters buigt hij niet achteraf: `bot` rekent uit waar heup, borst en kop zitten in een houding, en lijf, kleren,
## ogen en bek volgen daaruit. Elke voxel weet bij welk deel hij hoort (`deel`), dat gebruiken de kleren.
## Rond wordt hij pas na het bakken: `bolling` geeft elke pixel de tint van de ronde vorm en tekent de rand van de buidel.
## Eigen houdingen: buidelA (pootje in de buidel) buidelM (halverwege) buidelB (koekje omhoog); afspelen als A M B M A.
const Vorm := preload("res://kern/vorm.gd")
const Klein := preload("res://kern/gasten_klein.gd")

const NEUS := Color("#5E463E")
const KOEK := Color("#E9BE7E")
const KOEK_D := Color("#8A5C3A")

static var glad := true
const DIK := 4.1                         ## straal van de heupen, SMAL die van taille en borst
const SMAL := 2.4
const HEUP := 3.4                        ## zover staan de benen uit het midden
const RUG := 0.35                        ## de buitenkant van een voxel hoort bij de vorm, zie Vorm.fijn

# --------------------------------------------------------------------- het skelet

## {heup, borst, kop: Vector2(x, y), schuin, arm, been, staart, rand (hoogte van de buidel)}
static func bot(p: Dictionary) -> Dictionary:
	var hx := float(p["hx"])
	var hy := float(p["hy"])
	var stap := int(p["stap"])
	var schuin := 0.10                    # hoe ver het lijf voorover helt
	var heup := Vector2(11.0, 7.7)
	var been := "staat"
	var arm := "rust"
	var staart := "grond"
	var nek := Vector2(2.2, 7.9)          # van borst naar kop
	if hy < -3.0 and not p["lig"]:        # snuffelen en happen: vanuit de heup voorover
		schuin = 0.55 + (-hy - 4.0) * 0.10
		heup.x -= 1.5
		nek = Vector2(5.6, 2.6)
		hy = 0.0
		arm = "laag"
		staart = "recht"
	if stap > 0:                          # huppen: afzetten, gestrekt
		schuin = 0.42
		heup = Vector2(11.0, 9.4)
		been = "zet_af"
		staart = "los"
		nek = Vector2(4.2, 5.8)
	if p.get("zweef", 0):                 # huppen: voeten naar voren, klaar om neer te komen
		schuin = 0.20
		heup = Vector2(10.5, 7.8)
		been = "land"
		staart = "recht"
	if stap > 0 and int(p["mond"]) == 2:  # sjokken: voetje voor voetje
		schuin = 0.32
		heup = Vector2(11.0, 7.4)
		been = "schuif%d" % stap
		staart = "grond"
	if p.get("buk", 0):
		schuin = 0.62
		heup = Vector2(9.5, 7.2)
		nek = Vector2(5.0, 4.6)
		if int(p["buk"]) > 4:             # uitrekken: op de tenen, armen hoog
			schuin = -0.05
			heup = Vector2(11.5, 9.6)
			nek = Vector2(2.6, 6.8)
			been = "tenen"
			arm = "hoog"
			hy = 1.0
	if p["zit"]:                          # op zijn staart gezakt, voeten vooruit
		schuin = -0.10
		heup = Vector2(9.6, 5.0)
		been = "zit"
		staart = "recht"
	if p["lig"]:
		schuin = 1.25
		heup = Vector2(7.4, 4.0)
		nek = Vector2(5.4, 0.9)
		been = "lig"
		arm = "lig"
		staart = "krul"
		hy = 0.0
		hx = 0.0
	if p.get("steiger", 0):
		schuin = -0.06
		arm = "hoog" if int(p.get("poot", 0)) > 0 else "schrik"
		if p.get("hop", 0):
			been = "tenen"
			staart = "los"
	elif p.get("poot", 0): arm = ["", "wijs", "wuif1", "wuif2"][int(p["poot"])]
	if p.get("mand", 0): arm = "draagt"
	if p.has("buidel"): arm = "buidel%d" % int(p["buidel"])
	var lang := 9.4
	var borst := heup + Vector2(sin(schuin), cos(schuin)) * lang
	var kop := borst + nek + Vector2(hx * 0.8, hy * 0.7)
	kop = Vector2(roundf(kop.x), maxf(roundf(kop.y), 6.0))
	return {"heup": heup, "borst": borst, "kop": kop, "schuin": schuin, "been": been, "arm": arm, "staart": staart,
		"buik": heup + Vector2(sin(schuin), cos(schuin)) * 1.2, "rand": roundi(heup.y + 1.7 - absf(schuin) * 1.4)}

# ---------------------------------------------------------------------- bouwstenen

## Alles binnen `binnen(x, y, z)` in een doos, met de fijne hoekjes voor gasten_maat.gd.
static func _vul(v: Array, a: Vector3, b: Vector3, c: Color, deel: String, binnen: Callable) -> void:
	var van := v.size()
	for x in range(floori(a.x), ceili(b.x) + 1):
		for y in range(maxi(0, floori(a.y)), ceili(b.y) + 1):
			for z in range(floori(a.z), ceili(b.z) + 1):
				if binnen.call(float(x), float(y), float(z)): v.append({"x": x, "y": y, "z": z, "k": c, "deel": deel})
	if Vorm.fijn: Vorm._hoekjes(v, binnen, van)

## Een staaf met ronde einden die dunner wordt (staart, poot, arm).
static func _staaf(v: Array, a: Vector3, b: Vector3, ra: float, rb: float, c: Color, deel: String) -> void:
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.001)
	var r := Vector3.ONE * (maxf(ra, rb) + 1.0)
	_vul(v, a.min(b) - r, a.max(b) + r, c, deel, func(x: float, y: float, z: float) -> bool:
		var q := Vector3(x, y, z)
		var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0)
		return q.distance_to(a + ab * t) <= lerpf(ra, rb, t) + RUG)

## Een blad (oor): langs `as_`, `lang` halve lengte, `breed` halve breedte in het vlak van de as en `dwars`, plat in de derde richting.
static func _blad(v: Array, m: Vector3, as_: Vector3, dwars: Vector3, lang: float, breed: float, dik: float, c: Color, deel: String) -> void:
	as_ = as_.normalized()
	dwars = (dwars - as_ * dwars.dot(as_)).normalized()
	var plat := as_.cross(dwars)
	var r := Vector3.ONE * (lang + 1.0)
	_vul(v, m - r, m + r, c, deel, func(x: float, y: float, z: float) -> bool:
		var q := Vector3(x, y, z) - m
		var t := q.dot(as_) / (lang + RUG)
		if absf(t) > 1.0: return false
		var b := (breed + RUG) * sqrt(1.0 - t * t) * (1.0 - 0.28 * t)          # onderaan breder, naar de punt smaller
		return pow(q.dot(dwars) / b, 2) + pow(q.dot(plat) / (dik + RUG), 2) <= 1.0)

static func _ell(v: Array, cx: float, cy: float, cz: float, rx: float, ry: float, rz: float, c: Color, o: Dictionary, deel: String) -> void:
	var n := v.size()
	Vorm.ell(v, cx, cy, cz, rx, ry, rz, c, o)
	for i in range(n, v.size()): v[i]["deel"] = deel

# --------------------------------------------------------------------------- het dier

static func maak(p: Dictionary) -> Array:
	var G = load("res://kern/gasten.gd")
	var C: Dictionary = p.get("pal", G.PAL["kangoeroe"])
	var v: Array = []
	var s := bot(p)
	var h: Vector2 = s["heup"]
	var b: Vector2 = s["borst"]
	var k: Vector2 = s["kop"]
	var buik: Vector2 = s["buik"]
	var voor := Vector2(cos(float(s["schuin"])), -sin(float(s["schuin"])))     # de buikkant
	var adem := 0.6 if p.get("adem", 0) else 0.0
	_staart(v, p, s, C)
	_been(v, s, C, 7.5 - HEUP)
	# romp: een peer uit een stuk: smalle schouders, een ronde buik en ronde heupen, los van de grond
	_peer(v, heup_bol(s), b, DIK, adem, C["b"], "romp")
	if not p["lig"]:
		_ell(v, b.x + voor.x * 0.8, b.y + voor.y - 1.4, 7.5, 2.7, 4.4, 1.9, C["l"], {"e": 2.0}, "romp")
	else:
		var mid := buik.lerp(b, 0.6)
		_ell(v, mid.x + 1.0, mid.y - 1.2, 7.5, 5.2, 2.2, 2.9, C["l"], {"e": 2.0, "ymin": 1}, "romp")
	_been(v, s, C, 7.5 + HEUP)
	if not p["lig"]: _buidel(v, s, C)
	# hals en kop
	var n := v.size()
	Vorm.hals(v, b.x + 0.6, b.y + 1.0, k.x - 0.8, k.y - 1.2, 7.5, 2.4, 3.0, C["b"])
	for i in range(n, v.size()): v[i]["deel"] = "hals"
	_oren(v, p, k, C)
	_ell(v, k.x, k.y + 0.4, 7.5, 4.4, 4.5, 5.4, C["b"], {"e": 2.8}, "kop")
	# de snuit: zacht en wat langer, van boven roodbruin en van onder licht
	n = v.size()
	_ell(v, k.x + 4.2, k.y - 2.0, 7.5, 3.3, 2.4, 3.2, C["b"], {"e": 2.5}, "kop")
	for i in range(n, v.size()):
		if int(v[i]["y"]) < int(k.y) or int(v[i]["z"]) < 6 or int(v[i]["z"]) > 9: v[i]["k"] = C["l"]
	if int(p["mond"]) == 3:                # pratend: de kin zakt
		_ell(v, k.x + 3.4, k.y - 5.0, 7.5, 2.9, 1.4, 2.6, C["l"], {"e": 2.4}, "kop")
	G.mond(v, p, int(k.x) + 6, int(k.y) - 3, 6, 9, (C["d"] as Color))
	G.ogen(v, p, int(k.x) + 3, int(k.y) + 1, 4, 11, {"h": 2, "w": 2, "dik": 2})
	_armen(v, s, C)
	return v

## Het midden van de buik-en-heupenbol.
static func heup_bol(s: Dictionary) -> Vector2:
	var h: Vector2 = s["heup"]
	return Vector2(h.x + sin(float(s["schuin"])) * 0.6, maxf(h.y - 0.7, DIK - 0.5))

## Een peer van `h` (dik, straal r) naar `b` (de schouders): van binnen naar buiten een vloeiende lijn, zonder hoek of rechte kant.
static func _peer(v: Array, h: Vector2, b: Vector2, r: float, adem: float, c: Color, deel: String) -> void:
	var as_ := b - h
	var lang := as_.length()
	as_ /= lang
	var rb := SMAL                      # de schouders
	var m := Vector3(r + rb, r + rb, r + 2.0)
	_vul(v, Vector3(h.x, h.y, 7.5) - m, Vector3(b.x, b.y, 7.5) + m, c, deel, func(x: float, y: float, z: float) -> bool:
		if y < 0.6: return false
		var q := Vector2(x, y) - h
		var t := q.dot(as_)
		var u := q.dot(Vector2(as_.y, -as_.x))
		var w := (z - 7.5) / 1.05
		if t <= 0.0: return Vector3(t * 1.02, u, w).length() <= r + adem * 0.5 + RUG
		var f := smoothstep(0.0, lang, t) if t < lang else 1.0
		var straal := lerpf(r + adem * 0.5, rb, f)
		if t > lang:
			var k := (t - lang) / rb
			if k >= 1.0: return false
			straal = rb * sqrt(1.0 - k * k)
		return Vector2(u, w).length() <= straal + RUG)

static func _staart(v: Array, p: Dictionary, s: Dictionary, C: Dictionary) -> void:
	var h := heup_bol(s)
	var tz := {"l": -3.4, "r": 3.4}.get(p["staart"], 0.0) as float
	var a := Vector3(h.x - 1.4, maxf(h.y - 0.6, 2.8), 7.5)
	var m: Vector3
	var e: Vector3
	match s["staart"]:
		"los": m = Vector3(h.x - 8.4, h.y - 2.0, 7.5 + tz * 0.2); e = Vector3(h.x - 13.0, h.y + 1.0, 7.5 + tz * 0.4)
		"recht": m = Vector3(h.x - 8.2, 1.8, 7.5 + tz * 0.4); e = Vector3(h.x - 13.8, 1.4, 7.5 + tz)
		"krul": m = Vector3(h.x - 8.0, 1.8, 10.0); e = Vector3(h.x - 4.6, 1.4, 16.0)
		_:
			m = Vector3(h.x - 7.8, 1.6, 7.5 + tz * 0.45)
			e = Vector3(h.x - 13.6, 1.4 + (2.0 if tz != 0.0 else 0.0), 7.5 + tz)
	# een boog door drie punten: dik waar hij uit de rug komt, dan steeds dunner
	var g := (m * 2.0 - (a + e) * 0.5).lerp(m, 0.35)
	var was := a
	for i in range(1, 8):
		var t := i / 7.0
		var q := a.lerp(g, t).lerp(g.lerp(e, t), t)
		q.y = maxf(q.y, 1.2)
		_staaf(v, was, q, lerpf(3.0, 0.9, pow((i - 1) / 7.0, 0.7)), lerpf(3.0, 0.9, pow(t, 0.7)), C["d"] if i == 7 else C["b"], "staart")
		was = q

static func _been(v: Array, s: Dictionary, C: Dictionary, z: float) -> void:
	var h: Vector2 = s["heup"]
	var voet: Color = C["d"]
	var kant := 1.0 if z > 7.5 else -1.0
	var hiel := Vector3(h.x + 0.6, 1.0, z)
	var teen := Vector3(h.x + 7.8, 0.9, z + kant * 0.7)
	var knie := Vector2(h.x + 2.0, h.y - 2.6)
	match s["been"]:
		"zet_af":  hiel = Vector3(h.x - 5.4, 4.8, z); teen = Vector3(h.x + 0.4, 0.8, z); knie = Vector2(h.x + 0.6, h.y - 2.8)
		"land":    hiel = Vector3(h.x + 0.6, 0.9, z); teen = Vector3(h.x + 9.4, 2.0, z); knie = Vector2(h.x + 2.8, h.y - 2.0)
		"tenen":   hiel = Vector3(h.x - 2.4, 3.6, z); teen = Vector3(h.x + 5.4, 0.8, z)
		"zit":     hiel = Vector3(h.x + 2.4, 1.0, z); teen = Vector3(h.x + 11.2, 1.8, z); knie = Vector2(h.x + 3.2, h.y - 1.2)
		"lig":     hiel = Vector3(h.x - 0.6, 0.9, z + kant * 0.6); teen = Vector3(h.x + 8.4, 0.9, z + kant * 1.0); knie = Vector2(h.x + 0.8, h.y - 0.6)
		"schuif1": if kant > 0: hiel.x += 2.2; teen.x += 2.2
		"schuif2": if kant < 0: hiel.x += 2.2; teen.x += 2.2
	# dij, onderbeen, voet
	_ell(v, knie.x - 0.9, knie.y - 0.1, z + kant * 0.2, 3.3, 3.8, 2.2, (C["b"] as Color).lerp(C["l"], 0.10), {"e": 2.0, "ymin": 1}, "been")
	if s["been"] in ["zet_af", "tenen"]: _staaf(v, Vector3(knie.x, knie.y - 1.0, z), hiel, 2.0, 1.4, C["b"], "been")
	_staaf(v, hiel, teen, 1.2, 1.1, voet, "voet")
	var n := v.size()
	_staaf(v, hiel.lerp(teen, 0.86), teen + Vector3(0.6, 0, 0), 1.3, 1.2, voet, "voet")
	for i in range(n, v.size()):
		if float(v[i]["x"]) > teen.x - 0.6: v[i]["k"] = C["t"]

## De buidel: een rond zakje tegen de buik, met een opening die naar voren openvalt. {m, r: midden en stralen van de bol, rand: hoogte
## van de opening in het midden, val: zoveel zakt ze per voxel naar voren, buik: waar de opening tegen de buik ophoudt}. Hier de voxels; de fijne rand tekent `bolling`.
static func zak(s: Dictionary) -> Dictionary:
	var h := heup_bol(s)
	var rand: float = s["rand"]
	return {"m": Vector3(h.x + 2.3, rand - 2.7, 7.5), "r": Vector3(2.3, 3.8, 3.4),
		"rand": rand, "val": 0.25, "buik": Vector3(h.x, rand, 7.5)}

static func _buidel(v: Array, s: Dictionary, C: Dictionary) -> void:
	var q := zak(s)
	var m: Vector3 = q["m"]
	var r: Vector3 = q["r"]
	_vul(v, m - r - Vector3.ONE, m + r + Vector3.ONE, zak_kleur(C), "buidel", func(x: float, y: float, z: float) -> bool:
		if y < 0.6 or y > float(q["rand"]) - (x - m.x) * float(q["val"]) + RUG: return false
		return ((Vector3(x, y, z) - m) / (r + Vector3.ONE * RUG)).length() <= 1.0)

static func zak_kleur(C: Dictionary) -> Color:
	return Color(((C["p"] as Color).lerp(C["l"], 0.4)).to_html(false))      # afgerond, want na Maat.bouw wordt er op vergeleken

static func _oren(v: Array, p: Dictionary, k: Vector2, C: Dictionary) -> void:
	for kant: float in [-1.0, 1.0]:
		var wortel := Vector3(k.x - 1.2, k.y + 2.8, 7.5 + kant * 3.0)
		var as_ := Vector3(-0.10, 1.0, kant * 0.52)
		var lang := 4.2
		match p["oor"]:
			"perk": as_ = Vector3(0.0, 1.0, kant * 0.36); lang = 4.6
			"vooruit": as_ = Vector3(0.42, 1.0, kant * 0.46)
			"hang": as_ = Vector3(-0.30, -0.42, kant); lang = 4.3; wortel = Vector3(k.x - 1.6, k.y + 2.6, 7.5 + kant * 4.6)
		if p["lig"]: as_ = Vector3(-0.9, 0.35, kant * 0.8)
		var m := wortel + as_.normalized() * (lang - 0.6)
		var dwars := Vector3(0, 0, 1) if absf(as_.normalized().z) < 0.8 else Vector3(0, 1, 0)
		_blad(v, m, as_, dwars, lang, 2.4, 0.9, C["d"], "oor")
		_blad(v, m + Vector3(0.75, 0.0, 0.0) + as_.normalized() * -0.2, as_, dwars, lang - 1.2, 1.35, 0.7, C["e"], "oor")

## De voorpootjes: kort, met een donker handje.
static func _armen(v: Array, s: Dictionary, C: Dictionary) -> void:
	var b: Vector2 = s["borst"]
	for kant: float in [-1.0, 1.0]:
		var z := 7.5 + kant * 3.0
		var sch := Vector3(b.x + 0.8, b.y + 0.2, z)
		var el := sch + Vector3(0.3, -2.5, kant * 2.0)
		var hand := el + Vector3(2.0, 0.7, kant * 0.5)
		if kant < 0.0 and s["arm"] == "rust": hand += Vector3(1.0, -2.0, -0.6)
		var dicht := kant > 0.0              # de kant die je ziet
		match s["arm"]:
			"wijs": if dicht: el = sch + Vector3(3.8, -0.6, 1.8); hand = el + Vector3(6.0, 1.6, 0.6)
			"wuif1": if dicht: el = sch + Vector3(0.2, 0.8, 4.6); hand = el + Vector3(-1.4, 5.4, 3.0)
			"wuif2": if dicht: el = sch + Vector3(0.6, 0.8, 4.8); hand = el + Vector3(0.6, 5.8, 1.2)
			"hoog": el = sch + Vector3(0.4, 1.2, kant * 4.6); hand = el + Vector3(0.2, 5.6, kant * 2.6)
			"schrik": el = sch + Vector3(1.6, -1.6, kant * 3.0); hand = el + Vector3(2.4, 2.4, -kant * 0.4)
			"laag": el = sch + Vector3(1.8, -3.0, 0.0); hand = el + Vector3(1.2, -3.2, 0.0)
			"draagt": el = sch + Vector3(2.4, -2.4, kant * 0.4); hand = Vector3(b.x + 7.0, b.y - 1.6, 7.5 + kant * 1.9)
			"lig": el = sch + Vector3(3.0, -2.0, kant * 0.6); hand = Vector3(el.x + 4.4, 1.2, el.z)
			"buidel0": if dicht: el = sch + Vector3(1.6, -2.6, 1.0); hand = Vector3(s["buik"].x + 4.2, s["rand"] + 1.6, 9.6)
			"buidel1": if dicht: el = sch + Vector3(2.4, -2.4, 1.2); hand = Vector3(s["buik"].x + 5.6, s["rand"] + 3.6, 10.2)
			"buidel2": if dicht: el = sch + Vector3(1.0, 0.8, 4.0); hand = el + Vector3(0.8, 5.0, 2.4)
		if s["arm"] != "lig":
			el.y = maxf(el.y, 1.4)
			hand.y = maxf(hand.y, 1.2)
		_staaf(v, sch, el, 1.35, 1.1, C["b"], "arm")
		_staaf(v, el, hand, 1.1, 1.0, C["b"], "arm")
		_staaf(v, el.lerp(hand, 0.82), hand + (hand - el).normalized() * 0.4, 1.25, 1.2, C["t"], "hand")
		if dicht and s["arm"] in ["buidel1", "buidel2"]:
			var kx := hand + (Vector3(1.6, 1.6, 0.0) if s["arm"] == "buidel1" else Vector3(0.6, 4.4, 0.8))
			koek(v, kx)

## Een rond koekje met stukjes chocola, met het vlak naar voren.
static func koek(v: Array, m: Vector3) -> void:
	m = m.round()
	_vul(v, m - Vector3(2, 4, 4), m + Vector3(2, 4, 4), KOEK, "koek", func(x: float, y: float, z: float) -> bool:
		return absf(x - m.x) <= 1.2 and Vector2(y - m.y, z - m.z).length() <= 3.1)
	for q in [[1, -1], [-1, 1], [-1, -2], [2, 2], [0, 0]]: Vorm.vast(v, int(m.x) + 1, int(m.x) + 1, int(m.y) + q[0], int(m.z) + q[1], int(m.z) + q[1], KOEK_D)

# ------------------------------------------------------- wat gasten.gd en de kostuums willen weten

static func ankers(p: Dictionary) -> Dictionary:
	var s := bot(p)
	var k: Vector2 = s["kop"]
	var b: Vector2 = s["borst"]
	return {"kop": [k.x, k.y + 4.9, 4.4, 5.2], "hals": [b.x + 0.4, b.y + 1.0, k.x - 0.8, k.y - 1.2, 2.5, 3.1, 0.45, 1.0]}

static func kop_vrij(p: Dictionary) -> int: return int(bot(p)["kop"].y) + 4

static func ogen_van(p: Dictionary) -> Array:
	var k: Vector2 = bot(p)["kop"]
	return [int(k.x) + 3, int(k.y) + 1, 2, 2, 4, 11]

static func bek(p: Dictionary) -> Vector3i:
	var k: Vector2 = bot(p)["kop"]
	return Vector3i(int(k.x) + 7, int(k.y) - 3, 7)

## Waar hij iets draagt: in zijn voorpootjes, niet in zijn bek.
static func handen(p: Dictionary) -> Vector3i:
	var b: Vector2 = bot(p)["borst"]
	return Vector3i(roundi(b.x + 7.0), roundi(b.y - 2.0), 7)

## De plek op zijn rug: [x, hoogte].
static func rug(p: Dictionary) -> Array:
	var b: Vector2 = bot(p)["borst"]
	return [roundi(b.x - 4.0), roundi(b.y - 0.8)]

# ------------------------------------------------------------------------------ kleren

## Een jasje tot aan de buidel, met mouwen. Zelfde opties als _jas in gasten_kostuum.gd.
static func jas(v: Array, p: Dictionary, o: Dictionary, knopen := true) -> void:
	var s := bot(p)
	var onder: float = s["rand"] + 1.3
	var b: Vector2 = s["borst"]
	var h: Vector2 = s["heup"]
	var as_ := (b - h).normalized() if absf(float(s["schuin"])) > 0.25 else Vector2(0, 1)      # rechtop: een rechte zoom
	var grens := (onder - h.y) * as_.y if not p["lig"] else 2.4
	var voor := {}
	for q in v:
		var deel: String = q.get("deel", "")
		if not deel in ["romp", "arm", "hals"]: continue
		var t := (Vector2(q["x"], q["y"]) - h).dot(as_)
		if deel == "hals" and t > 10.4: continue
		if deel == "romp" and t < grens: continue
		q["k"] = o["kl"]
		if o.has("ster") and (int(q["x"]) * 5 + int(q["y"]) * 3 + int(q["z"]) * 2) % 13 == 0: q["k"] = o["ster"]
		if o.has("streep") and int(q["y"]) % 3 == 0: q["k"] = o["streep"]
		if deel == "romp":
			if o.has("bies") and t < grens + 1.0: q["k"] = o["bies"]
			var y: int = q["y"]
			if int(q["z"]) in [7, 8] and t > grens + 1.0 and (not voor.has(y) or int(q["x"]) > int(voor[y][0]["x"])): voor[y] = [q]
			elif voor.has(y) and int(q["z"]) in [7, 8] and int(q["x"]) == int(voor[y][0]["x"]): voor[y].append(q)
	if o.has("knoop") and knopen:
		for y: int in voor:
			if (y - s["rand"]) % 3 == 2:
				for q in voor[y]:
					if int(q["z"]) == 8: q["k"] = o["knoop"]; q["vast"] = true

## Een doekje om de hals, met een punt op de borst.
static func doek(v: Array, p: Dictionary, o: Dictionary) -> void:
	var s := bot(p)
	var b: Vector2 = s["borst"]
	var k: Vector2 = s["kop"]
	var m := b.lerp(k, 0.40)
	var n := v.size()
	_ell(v, m.x, m.y, 7.5, 4.1, 1.7, 4.4, o["kl"], {"e": 2.6}, "doek")
	_vul(v, Vector3(m.x, m.y - 5, 3), Vector3(m.x + 8, m.y + 1, 12), o["kl"], "doek", func(x: float, y: float, z: float) -> bool:
		var t := (m.y - y) / 4.4
		return t >= 0.0 and t <= 1.0 and absf(z - 7.5) <= 3.3 * (1.0 - t) + 0.6 and absf(x - (m.x + 3.1 - t * 0.2)) <= 0.9)
	if o.has("stip"):
		for i in range(n, v.size()):
			var q: Dictionary = v[i]
			if posmod(int(q["y"]) * 2 + int(q["z"]) + int(q["x"]), 5) == 0: q["k"] = o["stip"]

static func strikje(v: Array, p: Dictionary, kl: Color) -> void:
	var s := bot(p)
	var b: Vector2 = s["borst"]
	var x := b.x + 3.9
	var y := b.y + 0.2
	for kant: float in [-1.0, 1.0]: _blad(v, Vector3(x, y, 7.5 + kant * 2.2), Vector3(0, 0, -kant), Vector3(0, 1, 0), 1.7, 1.6, 0.6, kl, "strik")
	_ell(v, x + 0.4, y, 7.5, 0.9, 0.9, 0.9, kl.darkened(0.15), {"e": 2.4}, "strik")

## De neus, in pixels: dan zit hij in elke houding even ver onder de ogen. Zelfde gegevens als `gerei`.
static func neus(img: Image, p: Dictionary, rot: int, dx: int, dy: int, mz: float) -> void:
	if not rot in [0, 3]: return
	var Maat = load("res://kern/gasten_maat.gd")
	var k: Vector2 = bot(p)["kop"]
	var o: Vector3 = Maat.punt(Vector3(k.x + 7.0, k.y - 0.7 + float(p.get("hop", 0)), 7.5))
	var rijen := ["nNNN", "NNNN", ".NN."]
	for j in 3:
		for i in 4:
			if rijen[j][i] == ".": continue
			var u := roundi((o.x - o.z) * 2.0) - 2 + i
			var ix := (u if rot == 0 else -u - roundi(4.0 * mz) - 1) - dx
			var iy := roundi(o.x + o.z - o.y * 2.0) - 1 + j - (roundi(2.0 * mz) if rot == 3 else 0) - dy
			if ix > 0 and iy > 0 and ix < img.get_width() - 1 and iy < img.get_height() - 1 and img.get_pixel(ix, iy).a > 0.0:
				img.set_pixel(ix, iy, NEUS if rijen[j][i] == "N" else NEUS.lightened(0.3))

## Wat er uit de buidel van de bakker steekt: een deegroller en een houten lepel. In pixels getekend, na het bakken (zoals de ogen):
## in voxels zijn ze op deze maat niet te herkennen. Wat ervoor zit (de rand, een pootje, de snuit) dekt ze af.
const ROL := ["kk.........", "kkKn.......", ".Knwnn.....", "..nwaan....", "..nwaaan...", "...nwaaan..", "....nwaabn.", ".....naabn.", "......nabn.", "......nabn.", "......nabn."]
const LEP := [".nnn.", "nllmn", "nlemn", "nlemn", "nllmn", ".nmn.", ".nmn.", ".nmn.", ".nmn.", ".nmn."]
const LETTER := {"n": Color("#7C5136"), "w": Color("#F6DDB0"), "a": Color("#E6BF85"), "b": Color("#C99A62"), "k": Color("#8DB4EC"), "K": Color("#567FC4"),
	"l": Color("#D9A468"), "m": Color("#B87E48"), "e": Color("#96633A")}

## `v` = de voxels op Maat.MAAT, nog niet gedraaid; `q0` = [dx, dy] van de plaat voor het voetpunt eraf gaat; `mz` = de middenlijn.
static func gerei(img: Image, p: Dictionary, v: Array, rot: int, dx: int, dy: int, mz: float) -> void:
	if p["lig"] or not rot in [0, 3]: return
	var Maat = load("res://kern/gasten_maat.gd")
	var s := bot(p)
	for w in [[ROL, 8.6, Vector2i(-8, -8)], [LEP, 6.3, Vector2i(-3, -7)]]:
		var o: Vector3 = Maat.punt(Vector3(s["buik"].x + 4.4, float(s["rand"]) + float(p.get("hop", 0)), w[1]))
		var ox := roundi((o.x - o.z) * 2.0)
		var oy := roundi(o.x + o.z - o.y * 2.0)
		var rijen: Array = w[0]
		for j in rijen.size():
			for i in (rijen[j] as String).length():
				var t: String = rijen[j][i]
				if t == ".": continue
				var u: int = ox + int(w[2].x) + i               # in het vlak van richting 0
				var h: int = oy + int(w[2].y) + j
				var diep := o.x + o.y + o.z + float(oy - h) * 0.5
				var weg := false
				for q in v:
					var qx: int = q["x"]
					var qy: int = q["y"]
					var qz: int = q["z"]
					if qx + qy + qz <= diep + 0.8: continue
					var a := (qx - qz) * 2 - u
					var b := h - (qx + qz - (qy + 1) * 2)
					if a > -2 and a <= 2 and b >= 0 and b < 4:
						weg = true
						break
				if weg: continue
				var ix := (u if rot == 0 else -u - roundi(4.0 * mz) - 1) - dx
				var iy := (h if rot == 0 else h - roundi(2.0 * mz)) - dy
				if ix < 1 or iy < 1 or ix >= img.get_width() - 1 or iy >= img.get_height() - 1 or img.get_pixel(ix, iy).a == 0.0 or _voorkant.has(Vector2i(ix, iy)): continue
				img.set_pixel(ix, iy, LETTER[t])

## De koksmuts: een band met een bolle kop, tussen de oren in.
static func koksmuts(v: Array, k: Array, y0: int) -> void:
	var x := float(k[0]) - 0.2
	_ell(v, x, y0 + 1.0, 7.5, 3.4, 2.0, 3.5, Color("#ECE5DA"), {"e": 6.0, "ymin": y0}, "hoed")
	_ell(v, x, y0 + 5.4, 7.5, 4.7, 3.6, 4.9, Color("#FFFBF4"), {"e": 2.6}, "hoed")


## De bolling: de drie vlakke tinten van Art.bak maken van een bol op deze maat een doos met strepen. Hier krijgt elke pixel de tint van
## de ronde vorm eronder: licht van rechtsboven, in stappen, met een lijntje waar een dij of arm voor het lijf langs gaat.
static func _toon(k: Color, n: Vector3) -> Color:
	if not glad:
		match _kant(n):
			0: return k.lerp(Color.WHITE, 0.10)
			1: return k * Color(0.97, 0.97, 0.97)
		return k * Color(0.82, 0.80, 0.88)
	var l := n.y * 0.72 + n.x * 0.52 - n.z * 0.58
	if l > 0.80: return k.lerp(Color.WHITE, 0.20)
	if l > 0.52: return k.lerp(Color.WHITE, 0.10)
	if l > 0.12: return k * Color(0.97, 0.97, 0.97)
	if l > -0.28: return k * Color(0.90, 0.89, 0.92)
	if l > -0.70: return k * Color(0.82, 0.80, 0.88)
	return k * Color(0.74, 0.71, 0.81)

const VLAK := [KOEK, KOEK_D, Color("#D9AE72"), Color("#B98A54"), Color("#C69F73"), Color("#F3A9BA")]      ## een koekje en een mandje houden hun vakjes
static var _voorkant := {}                    ## de pixels van de voorkant van de buidel: daar zit het gerei achter

## Welk vlak: 0 = bovenkant, 1 = de lichte kant, 2 = de schaduwkant.
static func _kant(n: Vector3) -> int:
	if n.y >= 0.57: return 0
	return 1 if n.x >= n.z else 2

## Zelfde gegevens als `gerei`.
static func bolling(img: Image, p: Dictionary, v: Array, rot: int, dx: int, dy: int, mz: float, C: Dictionary) -> void:
	var top := {}
	var w := v
	if rot >= 2: w = v.map(func(q): return {"x": q["x"], "y": q["y"], "z": roundi(2.0 * mz) - int(q["z"]), "k": q["k"]})
	for _i in rot: w = load("res://kern/art.gd").kwartslag(w)
	var vol := {}
	for q in w: vol[Vector3i(q["x"], q["y"], q["z"])] = q["k"]
	var b := img.get_width()
	var h := img.get_height()
	var wie := {}                             # pixel -> voxel die je daar ziet
	for q: Vector3i in vol:
		if vol.has(q + Vector3i(1, 0, 0)) and vol.has(q + Vector3i(0, 1, 0)) and vol.has(q + Vector3i(0, 0, 1)): continue
		for j in 4:
			for i in range(-2, 2):
				if j == 0 and (i == -2 or i == 1): continue
				var t := Vector2i((q.x - q.z) * 2 - dx + i, q.x + q.z - (q.y + 1) * 2 - dy + j)
				if not wie.has(t) or _diep(q) > _diep(wie[t]): wie[t] = q
	var bol := {}
	var lijn := {}                            # hier gaat iets voor langs
	for t: Vector2i in wie:
		if not (wie.has(t + Vector2i(1, 0)) and wie.has(t - Vector2i(1, 0)) and wie.has(t + Vector2i(0, 1)) and wie.has(t - Vector2i(0, 1))): continue
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
			if _diep(wie[t + o]) - _diep(wie[t]) > 4: lijn[t] = true
	_zeef(lijn, 6 if rot in [0, 3] else 14)
	var kleur := _strak(wie, vol, C)
	if rot in [1, 2]:                         # van achteren geen kruimels van de buidel
		for licht in [[zak_kleur(C), 14], [C["l"], 5]]:
			var rest := {}
			for t in kleur:
				if kleur[t] == licht[0]: rest[t] = true
			var alles := rest.duplicate()
			_zeef(rest, licht[1])
			for t in alles:
				if not rest.has(t): kleur[t] = C["b"]
	for t: Vector2i in wie:
		if t.x < 1 or t.y < 1 or t.x >= b - 1 or t.y >= h - 1: continue
		var q: Vector3i = wie[t]
		var k: Color = kleur[t]
		if k in VLAK: continue
		if not bol.has(q):
			bol[q] = _normaal(vol, q)
		var c := _toon(k, bol[q])
		top[t] = _kant(bol[q]) == 0
		if not glad and top[t]:
			var o := t + Vector2i(0, 1)
			if wie.has(o) and kleur[o] == k:
				if not bol.has(wie[o]): bol[wie[o]] = _normaal(vol, wie[o])
				if _kant(bol[wie[o]]) != 0: c = c.lerp(Color.WHITE, 0.22)
		if not glad and lijn.has(t) and not top[t] and k == C["b"]: c = k * Color(0.70, 0.66, 0.74)
		if glad and lijn.has(t) and (bol[q] as Vector3).y < 0.6:      # bovenop een muts of schouder geen lijntje
			c = k * Color(0.70, 0.66, 0.74)
		if k == C["e"]: c = c.lerp(k, 0.6)         # het roze van de oren blijft fris
		c.a = 1.0
		img.set_pixel(t.x, t.y, c)
	_voorkant = {}
	if p["lig"] or not rot in [0, 3] or absf(float(bot(p)["schuin"])) > 0.5: return      # voorover is de rand niet te zien
	# de buidel, per pixel: waar raakt de kijklijn het zakje, en is dat onder de rand of kijk je erin?
	var Maat = load("res://kern/gasten_maat.gd")
	var za := zak(bot(p))
	var hop := Vector3(0, float(p.get("hop", 0)), 0)
	var m: Vector3 = Maat.punt(za["m"] + hop)
	var r: Vector3 = (za["r"] + Vector3.ONE * RUG) * Maat.MAAT
	var rand: float = Maat.punt(Vector3(0, za["rand"], 0) + hop).y
	var val: float = za["val"]
	var buik: Vector3 = Maat.punt(za["buik"])
	var kl := zak_kleur(C)
	for t: Vector2i in wie:
		if t.x < 1 or t.y < 1 or t.x >= b - 1 or t.y >= h - 1: continue
		var u := t.x + dx
		var i := t.y + dy
		if rot == 3:                          # terug naar richting 0
			u = -u - roundi(4.0 * mz) - 1
			i += roundi(2.0 * mz)
		# een punt op de kijklijn van deze pixel (het midden van een voxel is 2 pixels onder zijn bovenkant)
		var d := (u + 0.5) * 0.5
		var o := Vector3(d, (d - i - 0.5) * 0.5, 0.0)
		var a := Vector3(1, 1, 1) / r
		var q := (o - m) / r
		var aa := a.dot(a)
		var ab := a.dot(q)
		var disc := ab * ab - aa * (q.dot(q) - 1.0)
		if disc < 0.0: continue
		var g := (-ab + sqrt(disc)) / aa
		var punt := o + Vector3.ONE * g
		var c: Color
		var onder := rand - (punt.x - m.x) * val - punt.y
		var voor := onder >= 0.0
		if voor:
			var n := ((punt - m) / (r * r)).normalized()
			if rot == 3: n = Vector3(n.z, n.y, n.x)
			c = _toon(kl, n)
			if onder < 0.75: c = kl.lerp(Color.WHITE, 0.30)
			elif onder < 1.4: c = (C["r"] as Color).lerp(kl, 0.35)
		else:                                 # door de opening: waar komt de kijklijn door het vlak van de rand?
			punt += Vector3.ONE * (onder / (1.0 + val))
			if ((punt - m) / r).length() > 1.0 or Vector2(punt.x - buik.x, punt.z - buik.z).length() < 3.3 * Maat.MAAT: continue
			c = (C["d"] as Color).darkened(0.35)
		var ervoor := _diep(wie[t]) + (roundi(2.0 * mz) if rot == 3 else 0) - (punt.x + punt.y + punt.z)
		if ervoor > (1.8 if voor or vol[wie[t]] != C["t"] else 0.4) and vol[wie[t]] != kl: continue
		c.a = 1.0
		img.set_pixel(t.x, t.y, c)
		if voor: _voorkant[t] = true

static func _normaal(vol: Dictionary, q: Vector3i) -> Vector3:
	var n := Vector3.ZERO
	for x in range(-3, 4):
		for y in range(-3, 4):
			for z in range(-3, 4):
				if x * x + y * y + z * z <= 10 and not vol.has(q + Vector3i(x, y, z)): n += Vector3(x, y, z)
	return n.normalized()

## Losse puntjes en streepjes korter dan `min_` pixels gaan weg.
static func _zeef(lijn: Dictionary, min_: int) -> void:
	var gezien := {}
	for t: Vector2i in lijn.keys():
		if gezien.has(t): continue
		var groep: Array[Vector2i] = [t]
		gezien[t] = true
		var i := 0
		while i < groep.size():
			for x in range(-1, 2):
				for y in range(-1, 2):
					var o := groep[i] + Vector2i(x, y)
					if lijn.has(o) and not gezien.has(o): gezien[o] = true; groep.append(o)
			i += 1
		if groep.size() < min_:
			for o in groep: lijn.erase(o)

## De kleur per pixel, met een strakke zoom: waar kleding op vacht overgaat beslist de meerderheid eromheen, dan is er geen kartelrand.
static func _strak(wie: Dictionary, vol: Dictionary, C: Dictionary) -> Dictionary:
	var ruw := {}
	for t in wie: ruw[t] = vol[wie[t]]
	var uit := ruw.duplicate()
	var huid: Color = C["b"]
	var eigen := C.values()
	for t: Vector2i in ruw:
		var tel := {}
		for x in range(-2, 3):
			for y in range(-2, 3):
				var k = ruw.get(t + Vector2i(x, y))
				if k != null and x * x + y * y < 8: tel[k] = tel.get(k, 0) + 1
		for k: Color in tel:
			if tel[k] >= 11 and k != ruw[t] and ((ruw[t] == huid and not k in eigen) or (k == huid and not ruw[t] in eigen)): uit[t] = k
	return uit

static func _diep(q: Vector3i) -> int: return q.x + q.y + q.z
