# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## HET KONIJN IN GLADDE VORMEN, zoals op zijn portret: twee lange oren, een wit snuitje met een klein roze neusje, een pluisstaart en stevige
## achterpoten met lange voeten. Slank: DIK is de maat van het lijf. kern/gast/konijn.gd roept dit aan (plaat); hoe vormen werken staat in
## kern/dier_rond.gd. x naar voren, y omhoog, z opzij, vanaf het voetpunt.
##
## Elke houding is een paar punten (`_houding`): heup, borst, kop, poten. Lijf en kleren staan in het stelsel van de romp: y van heup naar borst,
## x naar de buik. Zo zit een tuinbroek goed op vier poten en rechtop.
const DIK := 1.0                              ## hoe dik het lijf is: niet hoger maken, de eigenaar wil slanke dieren
const RIET := Color("#D9AE72")
const RIET_D := Color("#B98A54")
const PAKJE := Color("#8DBCE4")
const GOUD := Color("#F4CB58")
const KAN := ["jas", "trui", "tuinbroek", "halsdoek", "riem", "reistas", "strohoed", "tropenhelm"]     ## wat dit konijn aan kan

var kl := {}                                   ## kledingstuk -> opties
var trek: Array = []
var naam_ := ""
var achter := false
var h_ := {}                                   ## de punten van deze houding

func _init() -> void:
	id = "konijn"

## Trekt een kostuum aan (gasten_kostuum.gd). Een stuk dat hier nog geen vorm heeft wordt gemeld en overgeslagen.
func kleed(pak: String) -> void:
	kl = {}
	for s in Kostuum.stukken("konijn", pak):
		if s[0] in KAN: kl[s[0]] = s[1]
		else: print("MELDING LET OP: konijn@%s: '%s' heeft nog geen vorm in konijn_rond.gd" % [pak, s[0]])

func houding(naam: String) -> Dictionary:
	naam_ = naam.trim_suffix("/")
	return Gasten.pose_van(naam_, "konijn")

## Van achteren staat de kop dichterbij, lager en van ons af gedraaid: anders wordt zijn nek een lamanek en zie je de oren op hun kant.
func plaat(naam: String, rot: int) -> Art.Plaat:
	achter = rot in [1, 2]
	return super(naam + ("/" if achter else ""), rot)

## Waar iets in zijn bek of op zijn rug komt, per richting; van achteren is hij anders gebouwd.
func ankerpunten(naam: String) -> Dictionary:
	achter = false
	var voor := super(naam)
	achter = true
	var na := super(naam + "/")
	for k in voor:
		for rot in [1, 2]: voor[k][rot] = na[k][rot]
	return voor

# ---------------------------------------------------------------------- het skelet

## {heup, borst, kop, knik, draai, voet: [ver, dicht] = [hiel, teen], hand: [ver, dicht] = [elleboog, hand], oor, bil (plek van de dij)}
static func skelet(p: Dictionary) -> Dictionary:
	var x := float(p["hx"])
	var y := float(p["hy"])
	var stap := int(p["stap"])
	var sip: bool = p["oor"] == "hang"
	var u := {"heup": Vector3(-4.4, 6.5, 0), "borst": Vector3(3.2, 7.6, 0), "kop": Vector3(7.8 + x, 15.8 + y * 0.8, 0), "knik": 0.0, "draai": 0.38, "oor": p["oor"], "op": false,
		"voet": [[Vector3(-6.0, 1.3, -4.5), Vector3(0.6, 1.2, -4.9)], [Vector3(-6.0, 1.3, 4.5), Vector3(0.6, 1.2, 4.9)]],
		"hand": [[Vector3(4.6, 4.4, -2.7), Vector3(5.6, 1.3, -2.7)], [Vector3(4.6, 4.4, 2.7), Vector3(5.6, 1.3, 2.7)]]}
	match str(p.get("stand", "vier")):
		"zit", "op":
			var op: bool = p["stand"] == "op"
			var t := float(p.get("hop", 0)) * 0.9
			u["op"] = true
			u["heup"] = Vector3(-2.8, 5.8, 0) if not op else Vector3(-1.2, 7.4 + t, 0)
			u["borst"] = Vector3(-0.8, 11.6, 0) if not op else Vector3(0.0, 13.6 + t, 0)
			u["kop"] = Vector3(1.6 + x * 0.6, 19.2 + y * 0.6, 0) if not op else Vector3(1.8, 21.4 + t, 0)
			if sip: u["kop"] += Vector3(0.9, -1.2, 0); u["knik"] = 0.16
			for i in 2:
				var kant := -1.0 if i == 0 else 1.0
				var b: Vector3 = u["borst"]
				u["voet"][i] = [Vector3(-3.4, 1.3, kant * 4.4), Vector3(4.0, 1.3, kant * 5.0)]
				if op: u["voet"][i] = [Vector3(-1.8, 1.3 + t, kant * 3.0), Vector3(3.8, 1.3 + t, kant * 3.4)]
				if t > 0.0: u["voet"][i] = [Vector3(-3.0 - i * 1.2, t * 0.9, kant * 3.2), Vector3(1.6 - i * 1.2, t * 0.5, kant * 4.2)]
				u["hand"][i] = [b + Vector3(2.0, -3.4, kant * 4.4), b + Vector3(5.0, -3.0, kant * 2.0)]
				if op: u["hand"][i] = [b + Vector3(0.8, 0.6, kant * 7.2), b + (Vector3(1.4, 7.4, kant * 9.8) if int(p.get("poot", 0)) == 4 else Vector3(3.0 - i * 2.2, 5.2, kant * 9.6))]
			var b: Vector3 = u["borst"]
			match int(p.get("poot", 0)) if not op else 0:
				1: u["hand"][0] = [b + Vector3(5.4, -1.2, -4.0), b + Vector3(11.4, 0.6, -4.4)]
				2: u["hand"][0] = [b + Vector3(1.2, 0.2, -7.4), b + Vector3(2.0, 6.6, -9.4)]
				3: u["hand"][0] = [b + Vector3(1.6, 0.2, -7.0), b + Vector3(4.6, 6.4, -6.8)]
		"lig":
			var a := 0.6 if p.get("adem", 0) else 0.0
			u.merge({"heup": Vector3(-5.4, 4.8 + a * 0.6, 0), "borst": Vector3(1.6, 4.4 + a, 0), "kop": Vector3(7.0, 5.2 + a * 0.4, 0), "knik": 0.10, "draai": 0.42, "oor": "lig",
				"voet": [[Vector3(-6.0, 1.2, -4.6), Vector3(-0.4, 1.2, -5.0)], [Vector3(-6.0, 1.2, 4.6), Vector3(-0.4, 1.2, 5.0)]],
				"hand": [[Vector3(5.0, 1.8, -4.0), Vector3(11.0, 1.2, -4.2)], [Vector3(5.0, 1.8, 4.0), Vector3(11.0, 1.2, 4.2)]]}, true)
		_: _op_vier(u, p, x, y, stap, sip)
	return u

static func _op_vier(u: Dictionary, p: Dictionary, x: float, y: float, stap: int, sip: bool) -> void:
	if sip: u["knik"] = 0.20; u["kop"] += Vector3(0.4, -1.6, 0); u["borst"].y -= 0.5
	if stap > 0 and sip:                       # sjokken: voetje voor voetje
		for i in 2:
			var s := 1.6 if (i == 0) == (stap == 1) else -1.4
			for q in 2: u["voet"][i][q].x += s; u["hand"][i][q].x -= s * (0.3 if q == 0 else 1.0)
	elif stap == 1:                            # de sprong: afzetten en strekken
		u["heup"] = Vector3(-4.8, 7.6, 0); u["borst"] = Vector3(3.8, 9.0, 0); u["kop"] += Vector3(1.0, 0.8, 0)
		for i in 2:
			var z := -4.2 if i == 0 else 4.2
			u["voet"][i] = [Vector3(-10.0 + i, 3.4, z), Vector3(-4.6 + i, 1.2, z * 1.05)]
			u["hand"][i] = [Vector3(6.6, 5.6, z * 0.64), Vector3(9.4 - i * 1.4, 2.6, z * 0.64)]
		if u["oor"] == "rust": u["oor"] = "wind"
	elif stap == 2:                            # en neer: de achterpoten komen ver naar voren
		u["heup"] = Vector3(-3.2, 7.8, 0); u["borst"] = Vector3(3.2, 7.0, 0)
		for i in 2:
			var z := -4.8 if i == 0 else 4.8
			u["voet"][i] = [Vector3(-3.4, 1.4, z), Vector3(3.2, 1.3, z * 1.04)]
			u["hand"][i] = [Vector3(4.0, 4.2, z * 0.5), Vector3(4.6 + i * 1.2, 1.3, z * 0.5)]
	if p.get("zweef", 0): u["heup"].y += 0.8; u["borst"].y += 0.8
	var buk := float(p.get("buk", 0))
	if buk > 4.0:                              # uitrekken: billen omhoog, voorpoten ver vooruit
		u["heup"] = Vector3(-4.6, 7.8, 0); u["borst"] = Vector3(4.2, 4.8, 0); u["kop"] = Vector3(9.4, 9.8, 0)
		for i in 2: u["hand"][i] = [Vector3(8.0, 2.4, -2.9 + i * 5.8), Vector3(12.4, 1.2, -2.9 + i * 5.8)]
	elif buk > 0.0: u["heup"].y -= 1.0; u["borst"].y -= 1.8; u["kop"].y -= 1.6; u["oor"] = "wind"
	elif y < -3.0:                             # snuffelen en happen
		var t := (-y - 3.0) / 4.0
		u["borst"] += Vector3(0.6, -1.0 - t, 0); u["heup"].y += 0.4
		u["kop"] = Vector3(8.8 + x * 0.8, 11.8 - t * 3.2, 0); u["knik"] = 0.12 + t * 0.10; u["oor"] = "snuf"
	if p["oor"] == "schrik":                   # achterover van de schrik, alle vier de poten los
		var t := float(p.get("hop", 0)) * 0.8
		u["op"] = true
		u["heup"] = Vector3(-2.6, 7.0 + t, 0); u["borst"] = Vector3(0.0, 12.8 + t, 0); u["kop"] = Vector3(1.6, 20.6 + t, 0); u["knik"] = -0.10
		for i in 2:
			var kant := -1.0 if i == 0 else 1.0
			u["voet"][i] = [Vector3(-2.4, 1.6 + t, kant * 4.4), Vector3(4.0, 1.3 + t * 1.3, kant * 5.6)]
			u["hand"][i] = [Vector3(3.4 - i * 2.6, 12.6 + t, kant * (6.4 + i * 0.8)), Vector3(6.4 - i * 5.0, 15.0 + t + i * 2.8, kant * (7.6 + i * 2.2))]

# --------------------------------------------------------------------------- het lijf

func model() -> void:
	h_ = skelet(p)
	if achter:
		h_["draai"] = -0.30
		if int(p.get("poot", 0)) == 3: h_["hand"][0][1] += Vector3(-3.4, 1.0, -1.6)       # anders verdwijnt de zwaai achter zijn kop
		if int(p.get("poot", 0)) == 1:         # wijzen met de poot die je van deze kant ziet
			h_["hand"].reverse()
			for q in h_["hand"]:
				for j in 2: q[j].z *= -1.0
		h_["kop"] += Vector3(-0.8, -1.2, 0) if h_["op"] else (Vector3(-3.4, -2.4, 0) if h_["oor"] != "lig" else Vector3(-1.0, 0, 0))
	var romp: Color = kl["jas"]["kl"] if kl.has("jas") else (kl["trui"]["kl"] if kl.has("trui") else C["b"])
	var mouw := romp
	var broek: Color = kl["tuinbroek"]["kl"] if kl.has("tuinbroek") else romp
	var heup: Vector3 = h_["heup"]
	var borst: Vector3 = h_["borst"]
	var kop: Vector3 = h_["kop"]
	var op: bool = h_["op"]
	var lig: bool = p.get("stand", "") == "lig"
	var Y := (borst - heup).normalized()
	var L := Transform3D(Basis(Vector3(Y.y, -Y.x, 0), Y, Vector3(0, 0, 1)), heup)
	var lang := heup.distance_to(borst)
	_T = L
	_bol(Vector3(-0.4 if op else 0.0, 0, 0), Vector3(5.2, 5.4, 4.6) * DIK, romp, "lijf")
	_bol(Vector3(0.2, lang, 0), Vector3(4.2, 4.6, 4.0) * DIK, romp, "lijf", 5.0)
	_T = Transform3D.IDENTITY
	if not lig: _staf(borst + Y * 1.0, kop + Vector3(-1.2, -3.0, 0), 3.2, 3.0, romp, "lijf", 3.0)
	if p.get("haren", 0): _vacht(L, lang)
	_wijs("rug", heup + Vector3(1.6, 5.8, 0) if not op else L * Vector3(-4.6, 3.0, 0))
	# borst en buik licht
	if not (kl.has("jas") or kl.has("trui")):
		if op: _T = L; _kleur(Vector3(5.2, 3.8, 0), Vector3(3.6, 7.6, 3.0), C["l"], "lijf")
		else: _kleur(borst + Vector3(4.0, 0.6, 0), Vector3(3.2, 4.6, 2.9), C["l"], "lijf")
	_kleren(L, lang, op)
	_T = Transform3D.IDENTITY
	for i in 2: _been(i, heup, broek, op, lig)
	for i in 2: _arm(i, borst, Y, mouw)
	_staart(heup, op, lig)
	_kop(Transform3D.IDENTITY * _stelsel(kop, h_["knik"], h_["draai"]))
	if p.get("mand", 0): _mand()
	if p.get("last", 0): _last(heup)

func _been(i: int, heup: Vector3, k: Color, op: bool, lig: bool) -> void:
	var kant := -1.0 if i == 0 else 1.0
	var a: Vector3 = h_["voet"][i][0]
	var b: Vector3 = h_["voet"][i][1]
	var staat: bool = p.get("stand", "") == "op"
	var bil := "bil%d" % i
	var dij := Vector3(lerpf(heup.x, (a.x + b.x) * 0.5, 0.3), heup.y - (1.4 if not staat else 2.6), kant * 3.8)
	if staat: _staf(dij, a + Vector3(1.2, 1.6, 0), 2.9, 2.0, k, bil)
	else:
		_bol(dij, Vector3(4.2, 4.3 if not lig else 3.6, 2.6), k, bil)
		if a.y > 2.4: _staf(dij, a + Vector3(1.0, 0.4, 0), 2.6, 1.7, k, bil, 1.5)
	_staf(a, b, 1.4, 1.6, C["l"], "voet%d" % i)

func _arm(i: int, borst: Vector3, Y: Vector3, k: Color) -> void:
	var kant := -1.0 if i == 0 else 1.0
	var e: Vector3 = h_["hand"][i][0]
	var h: Vector3 = h_["hand"][i][1]
	var s := borst + Y * 0.6 + Vector3(0, 0, kant * 2.6)
	var g := "arm%d" % i
	_staf(s, e, 2.0, 1.75, k, g)
	_staf(e, h, 1.75, 1.45, k, g, 0.6)
	var r := (h - e).normalized()
	if h.y < 2.0: _bol(h + Vector3(0.7, 0, 0), Vector3(2.0, 1.4, 1.7), C["l"], g, 0.4)
	else: _bol(h + r * 0.6, Vector3(1.9, 1.9, 1.9), C["l"], g, 0.4)

func _staart(heup: Vector3, op: bool, lig: bool) -> void:
	var tz: float = {"l": -1.4, "r": 1.4}.get(p["staart"], 0.0)
	var m := heup + Vector3(-5.3, 0.9 if p["staart"] != "laag" else -1.2, tz)
	if op: m = heup + Vector3(-5.6, -1.6, tz)
	if lig: m = heup + Vector3(-5.6, -0.6, 1.6)
	var r := 1.0 if not p.get("haren", 0) else 1.25
	_bol(m, Vector3.ONE * 2.5 * r, C["l"], "staart")
	for q in [[-0.9, 1.3, 0.9], [-1.1, -0.7, 1.5], [0.1, 1.2, -1.3], [-1.3, 0.1, -1.2]]: _bol(m + Vector3(q[0], q[1], q[2]) * r, Vector3.ONE * 1.6 * r, C["l"], "staart", 0.4)

## De vacht overeind van schrik: plukjes langs de rug.
func _vacht(L: Transform3D, lang: float) -> void:
	_T = L
	for i in 4:
		var q := Vector3(-4.0, -1.5 + i * (lang + 3.0) / 3.2, 0)
		_staf(q, q + Vector3(-2.8, 1.6, 0), 1.3, 0.3, C["b"] if kl.is_empty() else C["d"], "lijf", 0.5)
	_T = Transform3D.IDENTITY

# ---------------------------------------------------------------------------- de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.2, 0.7, 0), Vector3(4.9, 5.1, 5.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(1.0, -2.0, kant * 2.6), Vector3(4.0, 3.1, 3.6), C["b"], "kop", 2.0)
		_bol(Vector3(4.4, -1.3, kant * 1.3), Vector3(1.9, 1.8, 1.9), C["l"], "kop", 0.6)
	_bol(Vector3(3.6, -3.0 if p["mond"] != 3 else -3.6, 0), Vector3(2.4, 1.7, 2.0), C["l"], "kop", 0.8)          # kinnetje
	if "vlek" in trek: _kleur(Vector3(3.4, 1.4, 3.8), Vector3(4.0, 3.4, 2.9), C["d"], "kop")
	_wijs("oog_ver", Vector3(4.6, 1.6, -2.9))
	_wijs("oog", Vector3(4.4, 1.6, 3.3))
	_wijs("neus", Vector3(6.2, -0.2, 0))
	_wijs("bek", Vector3(6.1, -1.7, 0))
	_wijs("wang", Vector3(3.6, -1.2, 5.0))
	_wijs("wang_ver", Vector3(4.2, -2.0, -4.4))
	for kant: float in [-1.0, 1.0]: _oor(kant)
	if kl.has("strohoed"): _strohoed(t)
	if kl.has("tropenhelm"): _tropenhelm(t)

## Een lang oor met een roze hart. m = aanzet, langs = richting.
func _oor(kant: float) -> void:
	var st: String = h_["oor"]
	var m := Vector3(-0.8, 4.2, kant * 2.5)
	var langs := Vector3(-0.16, 1, kant * 0.16)
	var dwars := Vector3(0, 0, 1)
	var hl := 6.9
	match st:
		"perk": langs = Vector3(-0.02, 1, kant * 0.12); hl = 7.2
		"vooruit": langs = Vector3(0.10, 1, kant * 0.16)
		"snuf": langs = Vector3(-0.42, 1, kant * 0.20)
		"wind": langs = Vector3(-0.62, 1.0, kant * 0.22)
		"schrik": langs = Vector3(0.0, 1, kant * 0.40); hl = 7.4
		"hang": m = Vector3(-0.2, 3.8, kant * 4.8); langs = Vector3(0.10, -1, kant * 0.30); dwars = Vector3(1, 0, -0.25 * kant); hl = 7.0
		"lig": m = Vector3(-2.0, 2.6, kant * 2.9); langs = Vector3(-1, 0.06, kant * 0.26)
	var g := "oor%d" % int(kant)
	if naam_ == "kijk" and kant > 0.0:         # een oor half geknikt, zoals op het portret als hij denkt
		_plat(m + Vector3(0, 4.0, 0.7), Vector3(0, 1, 0.14), dwars, Vector3(4.8, 2.0, 1.1), g, 0.0)
		_plat(m + Vector3(1.0, 8.0, 3.4), Vector3(0.3, -0.35, 1), Vector3(1, 0.2, 0), Vector3(3.6, 1.9, 1.1), g, 0.8, false)
		return
	langs = langs.normalized()
	if st == "hang": _bol(Vector3(-0.4, 3.4, kant * 4.0), Vector3(2.0, 1.3, 1.6), C["d"], g, 1.0)
	_plat(m + langs * hl * (0.86 if st != "hang" else 0.8), langs, dwars, Vector3(hl, 2.05, 1.15), g, 0.0)

func _plat(m: Vector3, langs: Vector3, dwars: Vector3, r: Vector3, g: String, vloei: float, roze := true) -> void:
	_blad(m, langs, dwars, r, C["d"], g, vloei)
	if not roze: return
	var b := _vlak(langs, dwars)
	var om := Vector3(0, 1, 0.4) if h_["oor"] == "lig" else Vector3.ZERO
	var n := b.z * signf(b.z.dot(om)) if om != Vector3.ZERO else b.z * signf(b.z.x if absf(b.z.x) > 0.5 else b.z.z * m.z)          # het hart zit aan de voorkant; hangt hij, dan aan de buitenkant
	_vlek.append([(_T * Transform3D(b, m + n * r.z * 0.9 - langs.normalized() * r.x * 0.06)).affine_inverse(), Vector3(r.x * 0.80, r.y * 0.62, r.z * 0.85), C["e"], g])

# ------------------------------------------------------------------------------ kleren

func _kleren(L: Transform3D, lang: float, op: bool) -> void:
	_T = L
	var taille := lang * (0.50 if op else 0.42)
	if kl.has("trui"):
		for i in 7: _kleur(Vector3(0, taille - 1.0 + i * 2.1, 0), Vector3(20, 0.55, 20), kl["trui"]["streep"], "lijf")
	if kl.has("tuinbroek"):
		var k: Color = kl["tuinbroek"]["kl"]
		_kleur(Vector3(0, taille - 30.0, 0), Vector3(60, 30, 60), k, "lijf")
		_kleur(Vector3(5.0, taille + 0.4, 0), Vector3(4.6, 3.8, 2.7), k, "lijf")                  # het borststuk
		for kant: float in [-1.0, 1.0]: _kleur(Vector3(0, taille + 3.0, kant * 2.5), Vector3(20, 6.5, 0.85), k, "lijf")
		_wijs("knoop1", Vector3(4.4, taille + 3.0, 2.3))
		_wijs("knoop0", Vector3(4.4, taille + 3.0, -2.3))
	if kl.has("jas"):
		_wijs("knoopA", Vector3(5.2, lang * 0.10, 0))
		_wijs("knoopB", Vector3(5.0, lang * 0.75, 0))
	if kl.has("riem"): _kleur(Vector3(0, taille + (0.6 if op else 1.4), 0), Vector3(20, 0.75, 20), kl["riem"]["kl"], "lijf")
	if kl.has("reistas"): _reistas(L, taille)
	if kl.has("halsdoek"): _halsdoek()

func _halsdoek() -> void:
	_T = Transform3D.IDENTITY
	var borst: Vector3 = h_["borst"]
	var kop: Vector3 = h_["kop"]
	var k: Color = kl["halsdoek"]["kl"]
	var nek := (kop + Vector3(-1.4, -3.4, 0) - borst)
	var m := borst + nek * 0.62
	_T = Transform3D(Basis(Vector3(0, 0, 1), -atan2(nek.x, nek.y)), m)
	_bol(Vector3(0.2, 0, 0), Vector3(4.5, 1.7, 4.5), k, "das")
	_blad(Vector3(3.6, -2.0, 1.4), Vector3(0.1, -1, 0.1), Vector3(-0.3, 0, 1), Vector3(3.4, 2.9, 1.1), k, "das", 0.8)
	if kl["halsdoek"].has("stip"):
		for q in [[4.2, 0.2, 2.2], [1.6, 0.3, 4.3], [4.9, -2.2, 0.0], [4.8, -2.4, 2.4], [5.0, -4.2, 1.5], [-2.0, 0.3, 4.1], [-3.8, 0.3, 2.2]]:
			_kleur(Vector3(q[0], q[1], q[2]), Vector3(0.62, 0.62, 0.62), kl["halsdoek"]["stip"], "das")

## De tas van de speler: aan de kant die je ziet, met een klep en een gouden gespje.
func _reistas(L: Transform3D, _t: float) -> void:
	_T = Transform3D.IDENTITY
	var m: Vector3 = L * Vector3(0.4, 0.6, 0)
	m.z = 6.6
	_T = Transform3D(Basis.IDENTITY, m)
	for y: float in [-2.2, -0.6, 1.0]: _staf(Vector3(-1.7, y, 0), Vector3(1.7, y, 0), 1.6, 1.6, Color("#E9B65C"), "tas", 0.6)
	_kleur(Vector3(0, 2.6, 0), Vector3(6, 2.3, 4), Color("#A9704A"), "tas")
	_wijs("gesp", Vector3(0, 0.1, 1.7))

func _strohoed(t: Transform3D) -> void:
	var o: Dictionary = kl["strohoed"]
	var stro := Color("#EFD08A")
	_T = t * _stelsel(Vector3(-1.4, 5.0, 0), -0.30)
	_bus(Vector3(0, 0, 0), 0.45, 6.9, 6.7, stro, "rand", 0.4)
	_bus(Vector3(0, 2.4, 0), 2.4, 3.9, 3.5, stro, "bol", 1.2)
	_kleur(Vector3(0, 0.9, 0), Vector3(9, 0.75, 9), o["lint"], "bol")
	_wijs("bloem", Vector3(2.4, 1.2, 3.4))

func _tropenhelm(t: Transform3D) -> void:
	var o: Dictionary = kl["tropenhelm"]
	_T = t * _stelsel(Vector3(-1.0, 4.6, 0), -0.24)
	_bus(Vector3(0, 0, 0), 0.45, 6.2, 5.8, (o["kl"] as Color).darkened(0.05), "rand", 0.4)
	_bol(Vector3(0, 0.6, 0), Vector3(4.5, 4.2, 4.7), o["kl"], "bol")
	_kleur(Vector3(0, 1.0, 0), Vector3(9, 0.7, 9), o["band"], "bol")
	_bol(Vector3(0, 4.8, 0), Vector3(1.0, 0.7, 1.0), (o["kl"] as Color).darkened(0.12), "bol")

# --------------------------------------------------------------------- wat hij draagt

func _mand() -> void:
	_T = Transform3D(Basis.IDENTITY, Vector3(_punt["bek"].x + 0.8, maxf(_punt["bek"].y - 6.4, 4.4), _punt["bek"].z))
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		_staf(Vector3(0, 1.8 + sin(a) * 4.6, cos(a) * 3.3), Vector3(0, 1.8 + sin(b) * 4.6, cos(b) * 3.3), 0.55, 0.55, RIET_D, "beugel")
	_bus(Vector3(0, 0, 0), 2.2, 3.0, 3.7, RIET, "mand", 0.5)
	_kleur(Vector3(0, 1.9, 0), Vector3(9, 0.6, 9), RIET_D, "mand")
	_kleur(Vector3(0, -0.4, 0), Vector3(9, 0.4, 9), RIET_D.lightened(0.15), "mand")
	_bol(Vector3(0, 2.2, 0), Vector3(3.0, 1.4, 3.0), Color("#F3A9BA"), "doek")

func _last(heup: Vector3) -> void:
	_T = Transform3D(Basis.IDENTITY, heup + Vector3(0.6, 7.6, 0))
	_bol(Vector3.ZERO, Vector3(4.6, 3.7, 4.8), PAKJE, "last")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(0, 3.4, 0), Vector3(0.2, 5.4, kant * 2.6), 0.8, 1.3, PAKJE, "last")
	for q in [[3.6, 1.6, 2.0], [1.0, 1.4, 4.2], [3.0, -1.2, 3.4], [4.2, 0.0, -1.0], [0.6, 3.2, 1.6], [-1.8, 0.0, 4.6], [-3.4, 2.0, 1.6], [-4.4, -0.4, -0.6], [-2.6, 1.6, -3.4]]:
		_kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * 0.8, Color("#D3E7F8"), "last")

# -------------------------------------------------------------- het gezicht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"N": (C["e"] as Color).lerp(Color("#C9788E"), 0.55), "n": C["e"], "k": C["b"].lerp(Color("#8A5F62"), 0.62), "l": C["b"].lerp(Color("#6A4A50"), 0.62), "s": C["b"].lerp(Color("#7A6470"), 0.42), "m": MOND, "t": TONG, "w": WIT_, "p": C["b"].lerp(Color("#F48CA0"), 0.62), "z": Ogen.OOG, "g": GOUD}
	_ogen_erop(img, z, o, spiegel)
	var oog := int(p["oog"])
	if "wimper" in trek and oog in [0, -1]:
		_erop(img, z, "oog", ["z......", ".z.....", "z......"], K, o, spiegel, Vector2i(-1, -1))
	if oog == 2:                               # treurige wenkbrauwen
		_erop(img, z, "oog", ["..ll", "ll.."], K, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["ll..", "..l."], K, o, spiegel, Vector2i(0, -5))
	if "sproet" in trek: _erop(img, z, "wang", ["l..", "..l", ".l."], K, o, spiegel, Vector2i(1, -2))
	if oog == 1 or int(p["mond"]) == 1: _erop(img, z, "wang", [".pp.", "pppp"], K, o, spiegel, Vector2i(1, -1))
	_erop(img, z, "wang", ["sss", "...", "sss"], K, o, spiegel, Vector2i(-1, 1))
	_erop(img, z, "neus", ["NNN", ".N."], K, o, spiegel)
	_erop(img, z, "bek", {1: ["mmmm", ".tt."], 2: [".ll.", "l..l"], 3: [".mm.", "mmmm", "mttm", ".tt."] if oog == 4 else ["mmwwm", "mmmmm", ".mtt."]}.get(int(p["mond"]), ["k..k", ".kk."]), K, o, spiegel)
	if kl.has("tuinbroek"):
		for q in ["knoop0", "knoop1"]: _erop(img, z, q, ["gg", "gg"], K, o, spiegel)
	if kl.has("reistas"): _erop(img, z, "gesp", ["gg", "gg"], K, o, spiegel)
	if kl.has("strohoed"): _erop(img, z, "bloem", [".o.o.", "ooooo", ".ogo.", "ooooo", ".o.o."], {"o": kl["strohoed"].get("bloem", GOUD), "g": GOUD, "G": GOUD}, o, spiegel)
	if kl.has("jas") and kl["jas"].has("knoop") and h_["op"]:
		for q in ["knoopA", "knoopB"]: _erop(img, z, q, ["kk", "kk"], {"k": kl["jas"]["knoop"]}, o, spiegel)

const WIT_ := Color("#FFFDF8")
