# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De poes in gladde vormen (kern/dier_rond.gd), zoals op haar portret: een breed kort gezicht met een heel klein roze neusje, hoge puntoren,
## streepjes op voorhoofd, rug en staart, een slank lijf op dunne poten en een lange staart die alles laat zien wat ze voelt.
## poes.gd roept dit aan (plaat en ankerpunten). Maten staan vanaf het voetpunt: x naar de neus, y omhoog, z opzij (+ = de kant die je ziet).
##
##   _stand()   waar heup, borst, kop, poten en staart zijn in elke houding: hier verander je een houding
##   _kop()     gezicht, oren en wat er op het hoofd zit
##   _kleed()   kleding om het lijf;  _gezicht() neus, bek, snorharen en wat er verder in pixels is

const TONG_K := Color("#EE93A0")

var pak := ""
var trek: Array = []
var S := {}                       ## de stand, zie _stand()

## Van achteren draait de kop een beetje van je weg: dan zie je allebei de oren. Die stand heet <houding>~.
func plaat(naam: String, rot: int) -> Art.Plaat: return super(naam + ("~" if rot in [1, 2] else ""), rot)

func houding(naam: String) -> Dictionary:
	var q := Gasten.pose_van(naam.trim_suffix("~")).merged({"naam": naam.trim_suffix("~"), "achter": naam.ends_with("~")}, true)
	if "slaperig" in trek and int(q["oog"]) == 0: q["oog"] = 2
	return q

## Waar het spel iets in de bek of op de rug tekent, zoals Gasten.ankerpunten: per richting [x, y] vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		var zicht := 1 if rot in [1, 2] else 0
		_bouw(naam + ("~" if zicht == 1 else ""))
		for w: String in uit:
			var q := _naar(_punt[w], zicht)
			uit[w].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func _init() -> void: groot = 0.94                  ## zo is ze van poot tot oorpunt even hoog als de vos

func model() -> void:
	S = _stand()
	_lijf()
	_staart(S["staart"], S.get("staartdik", 1.45))
	for i in 4: _poot(i)
	_T = Transform3D.IDENTITY
	_kleed()
	_kop(_stelsel(S["kop"], S.get("knik", 0.0), -0.34 if p["achter"] else S.get("draai", 0.34), S.get("scheef", 0.0)))
	if p.get("mand", 0): _mand()
	if p.get("last", 0): _last()

# ------------------------------------------------------------------------------ houdingen

## heup en borst [midden, straal], kop, poten (0 en 1 achter, 2 en 3 voor; even = ver weg): waar de voet staat, `knie` = waar hij buigt.
func _stand() -> Dictionary:
	var s := {"heup": Vector3(-6.4, 10.0, 0), "borst": Vector3(4.2, 10.6, 0), "rh": 3.8, "rb": 3.8, "kop": Vector3(8.6, 18.4, 0), "poot": {}, "knie": {}}
	var naam: String = p["naam"]
	var hop := float(p.get("hop", 0))
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var kant := -1.0 if i % 2 == 0 else 1.0
		var v_ := Vector3((5.2 if i > 1 else -7.4) + duw[i] * 2.7, 0.0, kant * (2.3 if i > 1 else 2.5))
		if int(duw[i]) > 0: v_.y = 1.1
		if p.get("zweef", 0) and i in [0, 3]: v_ += Vector3(0.6, 1.8, 0)
		s["poot"][i] = v_
	var tz: float = {"l": -2.6, "r": 2.6}.get(p["staart"], 0.0)
	s["staart"] = [Vector3(-9.4, 11.4, 0), Vector3(-12.8, 11.8, tz * 0.3), Vector3(-15.0, 15.4, tz * 0.8), Vector3(-13.8, 19.6, tz * 1.3), Vector3(-15.4, 23.4, tz * 1.8)]
	s["kop"] += Vector3(hx * 0.7, hy * 0.7, 0)
	if p.get("zweef", 0):
		for k in ["heup", "borst"]: s[k].y += 0.6
	if p["staart"] == "laag":
		s["staart"] = [Vector3(-9.2, 9.6, 0), Vector3(-12.4, 6.8, 0.6), Vector3(-13.4, 3.2, 1.0), Vector3(-15.4, 1.8, 1.4), Vector3(-17.6, 2.8, 1.4)]
	match naam:
		"snuif", "hap1", "hap2":
			var t := float(-hy) / 7.0
			s["kop"] = Vector3(10.6 + hx * 0.4, 14.6 - t * 5.4, 0)
			s["borst"].y -= 1.0 + t * 1.6
			s["knik"] = 0.12 + t * 0.22
		"sluipA", "sluipB":
			s["heup"].y = 8.0
			s["borst"].y = 7.0
			s["kop"] = Vector3(11.6, 11.6, 0)
			s["staart"] = [Vector3(-9.6, 8.6, 0), Vector3(-13.0, 6.8, 0.4), Vector3(-15.8, 5.4, 0.8), Vector3(-18.2, 6.6, 1.2), Vector3(-19.4, 9.4, 1.4)]
		"strek":
			s["heup"] = Vector3(-6.4, 11.0, 0)
			s["borst"] = Vector3(4.4, 5.2, 0)
			s["kop"] = Vector3(9.8, 10.4, 0)
			s["knik"] = -0.10
			s["poot"][2] = Vector3(14.6, 0, -3.4)
			s["poot"][3] = Vector3(13.8, 0, 3.4)
			s["knie"][2] = Vector3(8.0, 2.0, -3.0)
			s["knie"][3] = Vector3(7.4, 2.0, 3.0)
			s["staart"] = [Vector3(-9.0, 12.6, 0), Vector3(-12.2, 15.6, 0), Vector3(-12.0, 20.4, -0.6), Vector3(-9.8, 24.6, -1.4), Vector3(-10.8, 28.6, -2.4)]
		"sip", "sjokA", "sjokB":
			s["kop"] = Vector3(9.4, 14.6 + (0.0 if naam == "sip" else -1.0), 0)
			s["knik"] = 0.26
			s["borst"].y -= 0.8
			s["heup"].y -= 0.5
		"schrikA", "schrikB":                    # een hoge kattenrug, de haren overeind, op stijve poten
			var a := naam == "schrikA"
			s["heup"] = Vector3(-5.2, 11.4, 0)
			s["borst"] = Vector3(3.4, 12.0, 0)
			s["rug"] = Vector3(-1.6, 14.8 if a else 14.0, 0)
			s["kop"] = Vector3(7.2, 18.6, 0)
			s["knik"] = -0.10
			s["staart"] = [Vector3(-7.6, 13.6, 0), Vector3(-10.8, 16.0, 0), Vector3(-12.2, 19.8, 0), Vector3(-12.0, 23.8, 0), Vector3(-13.0, 27.4, 0)]
			s["staartdik"] = 2.7 if a else 2.4
			for i in 4: s["poot"][i] = Vector3((7.6 if i > 1 else -8.8), 0.0, (-1.0 if i % 2 == 0 else 1.0) * 3.8)
		"praatB", "praatA", "kijk": pass
	if p["lig"]: _slaap(s)
	elif naam in ["juichA", "juichB"]: _rechtop(s)
	elif p["zit"] or p.get("poot", 0): _zittend(s)
	if hop > 0.0:
		for k in ["heup", "borst", "kop", "rug"]:
			if s.has(k): s[k].y += hop
		for q in ["poot", "knie"]:
			for i in s[q]: s[q][i].y += hop
		s["staart"] = s["staart"].map(func(q: Vector3) -> Vector3: return q + Vector3(0, hop, 0))
	return s

## Netjes op haar billen, voorpoten naast elkaar en de staart om haar voeten.
func _zittend(s: Dictionary) -> void:
	var sip: bool = p["mond"] == 2
	s["soort"] = "zit"
	s["heup"] = Vector3(-4.6, 4.8, 0)
	s["borst"] = Vector3(1.2, 11.6, 0)
	s["rh"] = 4.7
	s["rb"] = 3.7
	s["kop"] = Vector3(4.6 + hx * 0.5, 19.6 + hy * 0.5, 0) if not sip else Vector3(5.6, 16.8, 0)
	if sip: s["knik"] = 0.24
	s["poot"] = {0: Vector3(0.0, 0, -4.4), 1: Vector3(0.0, 0, 4.4), 2: Vector3(4.0, 0, -1.9), 3: Vector3(4.4, 0, 1.9)}
	s["staart"] = [Vector3(-8.0, 2.4, 1.0), Vector3(-10.0, 1.9, 5.0), Vector3(-6.0, 1.8, 9.6), Vector3(0.4, 1.7, 10.0), Vector3(5.6, 1.6, 7.6)]
	match int(p.get("poot", 0)):
		1:
			s["poot"][2] = Vector3(12.8, 13.4, -4.0)
			s["knie"][2] = Vector3(7.0, 11.0, -4.2)
			s["los"] = [2]
			s["kop"] += Vector3(0.4, 0, 0)
		2, 3:
			var een: bool = int(p["poot"]) == 2
			s["knie"][2] = Vector3(4.6, 11.0, -7.6)
			s["poot"][2] = Vector3(5.6, 18.4, -10.0) if een else Vector3(8.4, 17.4, -8.6)
			s["los"] = [2]
			s["kop"] += Vector3(-0.4, 0, 0.6)
			s["scheef"] = 0.08 if een else -0.02

## Op de achterpoten, de voorpoten hoog in de lucht.
func _rechtop(s: Dictionary) -> void:
	var a: bool = p["naam"] == "juichA"
	s["soort"] = "op"
	s["heup"] = Vector3(-1.4, 6.8, 0)
	s["borst"] = Vector3(0.0, 13.6, 0)
	s["rh"] = 4.1
	s["rb"] = 3.6
	s["kop"] = Vector3(1.8, 21.0, 0)
	s["knik"] = -0.08
	s["poot"] = {0: Vector3(1.4, 0, -2.9), 1: Vector3(0.6, 0, 2.9), 2: Vector3(1.6, 21.0, -10.4), 3: Vector3(1.0, 21.0, 10.4)}
	s["knie"] = {2: Vector3(1.0, 14.6, -7.6), 3: Vector3(0.6, 14.6, 7.6)}
	if a: s["poot"][0] += Vector3(2.4, 0.4, -0.8); s["poot"][1] += Vector3(-1.8, -0.8, 0.6)
	else:
		s["poot"][2] = Vector3(3.0, 18.6, -11.4)
		s["poot"][3] = Vector3(2.4, 18.6, 11.4)
	s["los"] = [2, 3]
	var tz := -2.0 if a else 2.0
	s["staart"] = [Vector3(-4.8, 5.8, 0), Vector3(-9.0, 4.4, tz * 0.3), Vector3(-12.6, 5.8, tz * 0.8), Vector3(-13.4, 9.6, tz * 1.2), Vector3(-15.4, 12.6, tz * 1.6)]

## Opgerold: de kop op de voorpoten, de staart langs haar neus.
func _slaap(s: Dictionary) -> void:
	var ad := 0.6 if p.get("adem", 0) else 0.0
	s["soort"] = "lig"
	s["heup"] = Vector3(-5.4, 4.6 + ad * 0.5, 0.2)
	s["borst"] = Vector3(1.8, 4.2 + ad * 0.5, -1.0)
	s["rh"] = 4.8 + ad * 0.5
	s["rb"] = 4.2 + ad * 0.4
	s["kop"] = Vector3(6.6, 5.6 + ad * 0.3, 1.0)
	s["knik"] = 0.14
	s["draai"] = 0.42
	s["scheef"] = 0.10
	s["poot"] = {0: Vector3(-3.0, 0, -4.6), 1: Vector3(-1.6, 0, 5.0), 2: Vector3(12.0, 0, -3.2), 3: Vector3(12.4, 0, 0.8)}
	s["staart"] = [Vector3(-9.4, 2.8, 1.6), Vector3(-9.6, 1.9, 6.4), Vector3(-4.6, 1.8, 9.8), Vector3(1.8, 1.7, 10.6), Vector3(7.4, 1.6, 9.6)]

# ------------------------------------------------------------------------------- het lijf

func _lijf() -> void:
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	var soort: String = S.get("soort", "vier")
	var k: Color = C["b"]
	var rug: Array = [h, S.get("rug", (h + b) * 0.5 + Vector3(0, 0.0, 0)), b]
	_staf(rug[0], rug[1], S["rh"], (float(S["rh"]) + float(S["rb"])) * 0.5 - 0.3, k, "lijf")
	_staf(rug[1], b, (float(S["rh"]) + float(S["rb"])) * 0.5 - 0.3, S["rb"], k, "lijf", 1.0)
	if soort == "vier": _bol(b + Vector3(1.6, 0.4, 0), Vector3(3.4, 4.4, 3.7), k, "lijf", 1.0)
	if soort != "lig":                   # de hals
		var n: Vector3 = (S["kop"] as Vector3) + Vector3(-1.4, -2.6, 0)
		_staf(b + Vector3(0.6, 1.0, 0), n, 3.3, 2.9, k, "lijf", 1.6)
	for kant: float in [-1.0, 1.0]:
		match soort:
			"vier": _bol(h + Vector3(0.0, -1.2, kant * 2.0), Vector3(3.2, 3.5, 2.1), k, "lijf", 1.2)
			"zit": _bol(Vector3(-2.8, 3.8, kant * 3.6), Vector3(4.4, 3.8, 2.2), k, "bil%d" % kant if kant > 0 else "lijf", 0.6)
			"op": _bol(h + Vector3(0.6, -1.0, kant * 2.2), Vector3(3.0, 3.8, 2.2), k, "lijf", 1.2)
			"lig": _bol(h + Vector3(1.4, -0.8, kant * 3.4), Vector3(4.4, 3.4, 2.4), k, "lijf", 1.0)
	# lichte borst
	match soort:
		"vier": _kleur(b + Vector3(5.2, -0.4, 0), Vector3(2.8, 6.0, 2.6), C["l"], "lijf")
		"zit": _kleur(b + Vector3(3.4, -1.0, 0), Vector3(2.6, 6.4, 2.5), C["l"], "lijf")
		"op": _kleur(b + Vector3(3.4, -3.4, 0), Vector3(2.8, 7.4, 2.9), C["l"], "lijf")
	_strepen(soort)
	_wijs("rug", rug[1] + Vector3(0, float(S["rh"]), 0))
	if p["naam"] in ["schrikA", "schrikB"]:       # haren overeind
		for i in 5:
			var t := (i + 0.5) / 5.0
			var q: Vector3 = (rug[0] as Vector3).lerp(rug[1], t * 2.0) if t < 0.5 else (rug[1] as Vector3).lerp(b, t * 2.0 - 1.0)
			_staf(q + Vector3(-0.4, 3.0, 0), q + Vector3(-1.4, 6.2, 0), 1.3, 0.2, C["d"], "lijf", 0.4)

## Smalle banden over de rug; niet lager dan halverwege de flank.
func _strepen(soort: String) -> void:
	if "effen" in trek: return
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	var m: Vector3 = S.get("rug", (h + b) * 0.5)
	for t: float in ([0.08, 0.40, 0.72] if soort != "op" else [0.15, 0.5, 0.85]):
		var q := h.lerp(m, t * 2.0) if t < 0.5 else m.lerp(b, t * 2.0 - 1.0)
		var langs := (b - h).normalized()
		var op := Vector3(-langs.y, langs.x, 0).normalized()
		var r := lerpf(S["rh"], S["rb"], t)
		_vlek.append([(Transform3D(Basis(langs, op, langs.cross(op)), q + op * r * 1.05)).affine_inverse(), Vector3(0.72, r * 0.95, r * 1.3), C["d"], "lijf"])

func _poot(i: int) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var voet: Vector3 = S["poot"][i]
	var soort: String = S.get("soort", "vier")
	var g := "poot%d" % i
	var van_: Vector3 = (S["borst"] + Vector3(0.8, -0.6, kant * 2.0)) if voor else (S["heup"] + Vector3(0.0, -2.0, kant * 2.4))
	if i in S.get("los", []):                    # wijst, zwaait of juicht
		var knie: Vector3 = S["knie"][i]
		var r := (voet - knie).normalized()
		_staf(van_ + Vector3(0, 1.0, 0), knie, 1.9, 1.6, C["b"], g)
		_staf(knie, voet, 1.6, 1.5, C["b"], g, 0.5)
		_bol(voet + r * 0.6, Vector3(2.1, 2.1, 2.1), C["l"], g, 0.4)
		return
	if soort == "lig" or (soort == "zit" and not voor):
		if soort == "lig" and voor: _staf(voet + Vector3(-5.0, 2.2, 0), voet + Vector3(0, 1.3, 0), 1.6, 1.4, C["b"], g)
		_bol(voet + Vector3(0.6, 1.2, 0), Vector3(2.6, 1.3, 1.6), C["l"], g, 0.4)
		return
	var enkel := voet + Vector3(-0.2, 2.0, 0)
	if S["knie"].has(i):
		_staf(van_, S["knie"][i], 1.8, 1.5, C["b"], g)
		van_ = S["knie"][i]
	elif not voor and soort == "vier":           # een achterpoot buigt even naar achteren
		var hak := voet + Vector3(-1.3, 4.0, 0)
		_staf(van_, hak, 2.0, 1.35, C["b"], g)
		van_ = hak
	_staf(van_, enkel, 1.7 if voor else 1.35, 1.3, C["b"], g, 0.3)
	_bol(voet + Vector3(0.6, 1.25, 0), Vector3(2.2, 1.35, 1.75), C["l"], g, 0.5)

## Een lange dunne staart door de punten, met ringen en een licht puntje.
func _staart(l: Array, dik: float) -> void:
	_T = Transform3D.IDENTITY
	var n := l.size() - 1
	const DEEL := 20
	var vorig: Vector3 = l[0]
	var borstel := dik > 2.0
	for i in DEEL:
		var t := (i + 1.0) / DEEL * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		var u := (i + 1.0) / DEEL
		var r0 := dik
		var r1 := dik
		if borstel:
			r0 = lerpf(1.6, dik, minf(i / 6.0, 1.0)) * (1.0 - 0.55 * smoothstep(0.8, 1.0, float(i) / DEEL))
			r1 = lerpf(1.6, dik, minf((i + 1) / 6.0, 1.0)) * (1.0 - 0.55 * smoothstep(0.8, 1.0, u))
		else:
			r0 = lerpf(dik * 1.08, dik * 0.86, float(i) / DEEL)
			r1 = lerpf(dik * 1.08, dik * 0.86, u)
		var k: Color = C["b"]
		if i >= DEEL - 4: k = C["l"]
		elif i in [3, 4, 8, 9, 13, 14] and not "effen" in trek: k = C["d"]
		_staf(vorig, w, r0, r1, k, "staart", 0.2)
		vorig = w

# -------------------------------------------------------------------------------- de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var b: Color = C["b"]
	_bol(Vector3(0, 0, 0), Vector3(4.9, 5.0, 6.1), b, "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.2, -1.8, kant * 2.6), Vector3(3.7, 2.9, 3.2), b, "kop", 1.2)
	# een heel plat snuitje: twee kussentjes en een kin, geen neus die uitsteekt
	for kant: float in [-1.0, 1.0]: _bol(Vector3(4.1, -2.2, kant * 1.1), Vector3(1.3, 1.5, 1.6), C["l"], "kop", 0.5)
	_bol(Vector3(3.6, -3.4 - (0.6 if p["mond"] == 3 else 0.0), 0), Vector3(1.6, 1.2, 1.7), C["l"], "kop", 0.5)
	if not "effen" in trek:                      # drie streepjes op het voorhoofd
		_kleur(Vector3(2.6, 5.0, 0), Vector3(4.0, 2.7, 0.62), C["d"], "kop")
		for kant: float in [-1.0, 1.0]: _kleur(Vector3(2.4, 4.6, kant * 2.1), Vector3(4.0, 2.0, 0.6), C["d"], "kop")
		if p["achter"]:                          # en op haar achterhoofd
			_kleur(Vector3(-3.4, 1.6, 0), Vector3(3.4, 5.4, 0.62), C["d"], "kop")
			for kant: float in [-1.0, 1.0]: _kleur(Vector3(-3.0, 1.8, kant * 2.5), Vector3(3.6, 4.0, 0.6), C["d"], "kop")
	_oren()
	_wijs("oog_ver", Vector3(4.4, 0.5, -3.1))
	_wijs("oog", Vector3(4.4, 0.5, 3.1))
	_wijs("neus", Vector3(5.4, -1.2, 0))
	_wijs("bek", Vector3(5.3, -2.8, 0))
	_wijs("wang", Vector3(3.9, -1.5, 5.0))
	_hoed()

func _oren() -> void:
	# de punt van het oor; de basis zit altijd op dezelfde plek boven op de kop
	var punt: Vector3 = {"perk": Vector3(-0.2, 11.4, 4.9), "vooruit": Vector3(1.4, 10.6, 5.0), "hang": Vector3(-1.4, 3.6, 9.6)}.get(p["oor"], Vector3(-0.6, 10.9, 5.0))
	if p["naam"] in ["schrikA", "schrikB"]: punt = Vector3(-1.4, 11.2, 6.4)
	if p["naam"] in ["snuif", "hap1", "hap2"]: punt = Vector3(-3.4, 10.4, 6.6)
	if p["lig"]: punt = Vector3(-0.8, 9.4, 7.0)
	var muts: bool = not _stuk("wolmuts").is_empty()        # dan staan ze aan weerskanten van de muts
	if muts: punt.z += 0.8
	var hang: bool = p["oor"] == "hang" and not p["lig"]
	for kant: float in [-1.0, 1.0]:
		var g := "oor%d" % kant
		var z := Vector3(1, 1, kant)
		var binnen := Vector3(-0.2, 4.2, 1.9 if not muts else 3.0) * z
		var buiten := Vector3(-0.6, 2.4, 5.2 if not muts else 5.7) * z
		if hang: binnen = Vector3(-0.2, 4.4, 2.8) * z; buiten = Vector3(-0.4, 0.6, 5.2) * z
		var top := punt * z
		var midden := (binnen + buiten) * 0.5
		_staf(binnen, top, 0.95, 0.35, C["b"], g)
		_staf(buiten, top, 0.95, 0.35, C["b"], g, 0.6)
		_staf(midden, top, 1.3, 0.4, C["b"], g, 0.9)
		# het roze hart, aan de voorkant
		var langs := (top - midden).normalized()
		var dwars := (buiten - binnen).normalized()
		var bas := _vlak(langs, dwars)
		var plat := bas.z if bas.z.x > 0.0 else -bas.z
		_vlek.append([(_T * Transform3D(bas, midden.lerp(top, 0.42) + plat * 1.3)).affine_inverse(), Vector3((top - midden).length() * 0.46, 1.25, 1.35), C["e"], g])

# ------------------------------------------------------------------------------- kleding
# De stukken en kleuren komen uit gasten_kostuum.gd (PAK); hier staat hoe ze om een poes zitten.

func _stuk(naam: String) -> Dictionary:
	for q: Array in Kostuum.PAK.get(pak, []):
		if q[0] == naam: return q[1]
	return {}

## Een stelsel met y langs de hals, midden tussen borst en kop.
func _nek(t: float) -> Transform3D:
	if p["lig"]:                                 # dan ligt hij als een kraag achter haar kop
		var as_ := Vector3(1, 0.55, 0.25).normalized()
		var vooruit := Vector3(as_.y, -as_.x, 0).normalized()
		return Transform3D(Basis(vooruit, as_, vooruit.cross(as_)).scaled_local(Vector3(1.22, 1, 1.32)), S["kop"] + Vector3(-2.6, -0.9, -0.4))
	var a: Vector3 = S["borst"] + Vector3(0.6, 1.0, 0)
	var b: Vector3 = S["kop"] + Vector3(-1.4, -2.6, 0)
	var op := (b - a).normalized()
	var voor := (Vector3.RIGHT - op * op.x).normalized()
	return Transform3D(Basis(voor, op, voor.cross(op)), a.lerp(b, t))

## Een punt op de romp: t van heup (0) naar borst (1); x langs de rug, y omhoog, z opzij.
func _romp(t: float) -> Transform3D:
	var langs: Vector3 = ((S["borst"] as Vector3) - S["heup"]).normalized()
	langs = Vector3(langs.x, langs.y, 0).normalized()
	var op := Vector3(-langs.y, langs.x, 0)
	return Transform3D(Basis(langs, op, langs.cross(op)), (S["heup"] as Vector3).lerp(S["borst"], t) + (Vector3(0, 1.6, 0) if S.has("rug") else Vector3.ZERO))

func _kleed() -> void:
	for naam in ["jas", "trui"]:
		var j := _stuk(naam)
		if j.is_empty(): continue
		_T = _romp(0.86)
		_kleur(Vector3.ZERO, Vector3(8.4, 13, 13), j["kl"], "lijf")
	if not _stuk("riem").is_empty():             # schuin over de rug naar de tas
		_T = _romp(0.45)
		_kleur(Vector3.ZERO, Vector3(0.75, 11, 11), _stuk("riem")["kl"], "lijf", Vector3(0, 0, 0.12))
	if _heeft("reistas"): _tas()
	var d := _stuk("halsdoek")
	if not d.is_empty():
		_T = _nek(0.32)
		_bus(Vector3(0.3, 0, 0), 1.35, 4.8, 4.3, d["kl"], "doek", 1.1)
		if not p["lig"]: _blad(Vector3(4.5, -2.5, 0.8), Vector3(0.1, -1, 0), Vector3(0, 0, 1), Vector3(2.9, 2.6, 0.9), d["kl"], "doek", 0.8)
		if d.has("stip"):
			for i in 9: _kleur(Vector3(4.9, 0, 0).rotated(Vector3.UP, i * TAU / 9.0) + Vector3(0, 0.35 if i % 2 else -0.5, 0), Vector3(0.95, 0.5, 0.5), d["stip"], "doek")
			_kleur(Vector3(5.2, -3.2, 0.6), Vector3(1.2, 0.55, 0.55), d["stip"], "doek")
	var s := _stuk("sjaal")
	if not s.is_empty():
		_T = _nek(0.24)
		_bus(Vector3(0.5, 0, 0), 1.9, 5.3, 4.8, s["kl"], "sjaal", 1.8)
		for i in 5: _kleur(Vector3.ZERO, Vector3(9, 9, 0.62), s["streep"], "sjaal", Vector3(0, i * PI / 5.0, 0))
		if not p["lig"]:                         # een lange slip aan de kant die je ziet
			var a := _T * Vector3(-0.6 if S.get("soort", "vier") == "vier" else 2.6, -0.6, 4.6)
			var e := a + Vector3(-0.8, -4.6, 0.8)
			_T = Transform3D.IDENTITY
			_blad((a + e) * 0.5, e - a, Vector3(1, 0, -0.9), Vector3(3.2, 1.5, 0.9), s["kl"], "slip")
			for t: float in [0.45, 0.85]: _kleur(a.lerp(e, t), Vector3(3, 0.5, 3), s["streep"], "slip")

func _heeft(naam: String) -> bool: return Kostuum.PAK.get(pak, []).any(func(q: Array) -> bool: return q[0] == naam)

const TAS := Color("#B98560")
const TAS_D := Color("#855B42")

func _tas() -> void:
	_T = _romp(0.40)
	var z := 5.3 if S.get("soort", "vier") == "vier" else 6.0
	if S.get("soort", "vier") != "vier": _T = Transform3D(Basis.IDENTITY, _T.origin + Vector3(-0.8, 0, 0))
	for y: float in [-3.0, -1.2, 0.4]: _staf(Vector3(-2.0, y, z), Vector3(2.0, y, z), 1.5, 1.5, TAS, "tas", 0.6)
	_kleur(Vector3(0, 1.6, z), Vector3(4.6, 2.5, 3.0), TAS_D, "tas")          # de klep
	_wijs("gesp", Vector3(0, -1.0, z + 1.6))

func _hoed() -> void:
	var t := _T
	var m := _stuk("wolmuts")
	if not m.is_empty():
		_T = t * _stelsel(Vector3(-0.5, 4.2, 0), -0.16)
		_bus(Vector3(0, 0, 0), 1.05, 4.8, 4.6, m["boord"], "boord", 0.9)
		_bol(Vector3(-0.2, 1.8, 0), Vector3(4.3, 3.7, 4.3), m["kl"], "muts")
		_bol(Vector3(-0.5, 6.1, 0), Vector3(1.6, 1.5, 1.6), m.get("bol", m["boord"]), "pompon")
		for i in 8: _kleur(Vector3.ZERO, Vector3(9, 9, 0.28), (m["boord"] as Color).darkened(0.12), "boord", Vector3(0, i * PI / 8.0, 0))
	var q := _stuk("slappepet")
	if not q.is_empty():
		_T = t * _stelsel(Vector3(0.0, 4.6, 0), -0.10)
		_bol(Vector3(-0.2, 1.0, 0), Vector3(5.0, 1.9, 5.2), q["kl"], "pet")
		_bol(Vector3(4.2, 0.0, 0), Vector3(2.4, 0.7, 3.5), (q["kl"] as Color).darkened(0.12), "klep")
		_bol(Vector3(-0.2, 2.9, 0), Vector3(0.8, 0.6, 0.8), (q["kl"] as Color).darkened(0.12), "pet")
	var h := _stuk("imkerhoed")
	if not h.is_empty():
		if _heeft("sluier"):
			_T = t
			_bol(Vector3(-2.0, -1.4, 0), Vector3(5.4, 6.6, 7.0), Color("#EDE7DC"), "sluier")
		_T = t * _stelsel(Vector3(-0.4, 4.4, 0), -0.12)
		_bus(Vector3(0, 0, 0), 0.5, 7.2, 7.0, h["kl"], "rand", 0.45)
		_bol(Vector3(-0.1, 1.2, 0), Vector3(4.1, 3.6, 4.1), h["kl"], "hoed")
		_kleur(Vector3(0, 0.8, 0), Vector3(9, 0.95, 9), h["lint"], "hoed")

## Een mandje in haar bek, met een roze doek erin.
func _mand() -> void:
	var riet := Color("#D9AE72")
	var donker := Color("#B98A54")
	_T = Transform3D(Basis.IDENTITY, _punt["bek"] + Vector3(0.9, -7.0, 0))
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		_staf(Vector3(0, 1.6 + sin(a) * 5.4, cos(a) * 3.2), Vector3(0, 1.6 + sin(b) * 5.4, cos(b) * 3.2), 0.6, 0.6, donker, "beugel")
	_bus(Vector3(0, 0, 0), 2.2, 3.0, 3.7, riet, "mand", 0.5)
	for y: float in [-1.0, 0.6]: _kleur(Vector3(0, y, 0), Vector3(6, 0.36, 6), donker, "mand")
	_bol(Vector3(0, 2.0, 0), Vector3(3.2, 1.4, 3.2), Color("#F3A9BA"), "doekje")

## Een blauw pak met een strik op haar rug.
func _last() -> void:
	var kl := Color("#8DBCE4")
	_T = Transform3D(Basis.IDENTITY, _punt["rug"] + Vector3(-2.2, 2.6, 0))
	_bol(Vector3.ZERO, Vector3(4.6, 3.8, 4.9), kl, "pak")
	_kleur(Vector3.ZERO, Vector3(9, 9, 0.55), Color("#6A9CCF"), "pak")
	_kleur(Vector3.ZERO, Vector3(0.55, 9, 9), Color("#6A9CCF"), "pak")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(0, 4.4, kant * 1.5), Vector3(0.9, 1.2, 1.5), kl.lightened(0.25), "strik", 0.2, Vector3(kant * 0.4, 0, 0))

# ------------------------------------------------------- neus, bek en snorharen, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var lijn: Color = C["d"].darkened(0.45)
	var K := {"n": (C["e"] as Color).lerp(Color("#E07F97"), 0.55), "l": lijn, "m": MOND, "t": TONG_K, "s": (C["d"] as Color).darkened(0.24), "p": (C["e"] as Color).lerp(Color("#F0A6B4"), 0.5),
		"g": Color("#F4CB58"), "G": Color("#D9A93A")}
	_ogen_erop(img, z, o, spiegel)
	_erop(img, z, "neus", ["nnn", ".n."], K, o, spiegel)
	_erop(img, z, "bek", {1: ["l..l", "mmmm", ".tt."], 2: [".ll.", "l..l"], 3: [".mmm.", "mmmmm", "mtttm", ".ttt."]}.get(int(p["mond"]), ["l..l", ".ll."]), K, o, spiegel)
	if "blos" in trek:
		_erop(img, z, "wang", ["ppp", "ppp"], K, o, spiegel)
	else: _erop(img, z, "wang", ["sss", "...", ".ss"], K, o, spiegel)
	if "sproet" in trek: _erop(img, z, "wang", ["s.s", ".s."], K, o, spiegel, Vector2i(1, -1))
	if int(p["mond"]) == 2 and _stuk("wolmuts").is_empty() and _stuk("slappepet").is_empty() and _stuk("imkerhoed").is_empty():      # bezorgde wenkbrauwtjes, als er geen hoed overheen zit
		_erop(img, z, "oog", ["..ll", "ll.."], {"l": lijn}, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["ll.", "..l"], {"l": lijn}, o, spiegel, Vector2i(0, -4))
	if _punt.has("gesp"): _erop(img, z, "gesp", ["gg", "GG"], K, o, spiegel)
