# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## Vries de pinguin: klein en rond, rechtop, met een gele ijsmuts (rand en bol oranje) en een geel-blauwe das die veel te lang is (een kort eind hangt voor, het lange eind sleept over
## de vloer achter hem aan). Hij waggelt, en als grapje glijdt hij op zijn buik: doe("glij").
##
## Hij is bijna helemaal bol. Van zulke bollen blijft in voxels op deze maat een doos met treden over, dus hij wordt niet in voxels gebouwd:
## elk deel is een gladde bol (`bol`), en per pixel wordt uitgerekend welk deel je daar ziet, hoe het licht erop valt en welke kleur het
## heeft. Zelfde stand van de kijker, zelfde licht en zelfde maat van een pixel als bij de andere dieren (Art en Gasten).
##
## Raster: dat van de hond, maar gerekend vanaf het voetpunt: x naar voren, y omhoog (0 = de vloer), z opzij (+ is de kant die je ziet).
const Deel := preload("res://kern/gast/_deel.gd")
const PAPIER := Color("#FDFAF1")
const WANG := Color("#F6B3B0")
const GEEL := Color("#F0BE55")
const ORANJE := Color("#DD8B50")
const DAS := Color("#486CA3")
const KEEL := Color("#8C4650")

## Per houding, wat anders is dan in STIL. Hoeken in graden.
## helt/rol: het lijf voorover en opzij; op: van de vloer; kop [vooruit, omhoog]; knik/draai/scheef: van de kop; dicht en ver: waar de vleugel
## heen wijst [vooruit, omhoog, opzij]; wijst: een vleugel die gebaart, van voren gezien de verre en van achteren de andere (dan steekt hij
## altijd buiten het lijf uit), reik = hoe ver zijn schouder meegaat; voetd en voetv: de voet [vooruit, omhoog, tenen omhoog]; sleep: het eind van de das achter hem.
const STIL := {"helt": 0.0, "rol": 0.0, "op": 0.0, "bol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0,
	"wijst": [], "reik": 0.0, "dicht": [0.10, -1.0, 0.46], "ver": [0.10, -1.0, 0.46], "voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "sleep": 0.0, "stand": "op"}
const DOE := {
	"kijk": {"draai": -16.0, "scheef": 9.0, "knik": -9.0, "kop": [0.0, 0.5], "dicht": [0.2, -0.75, 0.8]},
	"zit": {"stand": "zit", "helt": -7.0, "dicht": [0.35, -0.9, 0.75], "ver": [0.35, -0.9, 0.75], "knik": 3.0},
	"slaaptA": {"stand": "zit", "helt": 3.0, "kop": [0.6, -1.0], "knik": 5.0, "scheef": 9.0, "dicht": [0.3, -1.0, 0.5], "ver": [0.3, -1.0, 0.5]},
	"slaaptB": {"stand": "zit", "helt": 3.0, "kop": [0.6, -0.6], "knik": 3.0, "scheef": 9.0, "bol": 0.55, "dicht": [0.3, -1.0, 0.55], "ver": [0.3, -1.0, 0.55]},
	"blijA": {"dicht": [-0.2, -0.3, 1.0], "ver": [0.1, -0.35, 1.0], "rol": 4.0, "knik": -6.0},
	"blijB": {"dicht": [-0.4, 0.45, 1.0], "ver": [0.5, 0.0, 1.0], "rol": -4.0, "op": 1.4, "knik": -8.0},
	"sip": {"helt": 5.0, "knik": 4.0, "kop": [0.5, -1.0], "dicht": [0.45, -1.0, 0.22], "ver": [0.45, -1.0, 0.22]},
	"schrikA": {"op": 3.6, "helt": -6.0, "knik": -8.0, "dicht": [-0.3, 1.0, 1.2], "ver": [0.7, 0.25, 1.0], "voetd": [0.8, 0.0, 24.0], "voetv": [-0.4, 0.4, 24.0]},
	"schrikB": {"helt": -9.0, "knik": -4.0, "dicht": [-0.3, 0.3, 1.0], "ver": [0.7, -0.1, 1.0]},
	"juichA": {"op": 4.4, "knik": -14.0, "dicht": [-0.3, 1.0, 1.0], "ver": [0.7, 0.45, 1.0], "voetd": [0.0, 0.0, -24.0], "voetv": [0.0, 0.0, -24.0], "sleep": 1.0},
	"juichB": {"knik": -8.0, "rol": 5.0, "dicht": [-0.3, 0.45, 1.0], "ver": [0.7, 0.1, 1.0]},
	"praatA": {"knik": -7.0, "kop": [0.2, 0.4], "wijst": [1.0, 0.75, 0.45], "reik": 1.5},
	"praatB": {"knik": 3.0, "kop": [0.3, -0.2], "wijst": [1.0, -0.05, 0.55], "reik": 1.0},
	"wijs": {"helt": 5.0, "draai": -6.0, "wijst": [1.0, 0.32, 0.12], "reik": 2.6},
	"wuifA": {"rol": -4.0, "scheef": -4.0, "dicht": [-0.4, 1.0, 1.0]},
	"wuifB": {"rol": -4.0, "scheef": -4.0, "dicht": [-0.4, 0.3, 1.0]},
	"loopA": {"rol": 10.0, "scheef": -5.0, "dicht": [0.0, -0.9, 0.7], "ver": [0.2, -0.55, 0.95], "voetv": [2.2, 1.3, 14.0], "voetd": [-1.0, 0.0, 0.0], "sleep": 1.0},
	"loopM": {"helt": 4.0, "op": 0.5, "dicht": [-0.1, -0.8, 0.8], "ver": [-0.1, -0.8, 0.8], "voetd": [0.5, -0.4, 0.0], "voetv": [0.4, 0.4, 6.0]},
	"loopB": {"rol": -10.0, "scheef": 5.0, "dicht": [0.2, -0.55, 0.95], "ver": [0.0, -0.9, 0.7], "voetd": [2.2, 1.3, 14.0], "voetv": [-1.0, 0.0, 0.0], "sleep": -1.0},
	"hap1": {"helt": 34.0, "knik": 4.0, "dicht": [-0.7, -0.5, 0.75], "ver": [-0.7, -0.5, 0.75]},
	"hap2": {"helt": 56.0, "knik": -4.0, "dicht": [-1.0, -0.15, 0.75], "ver": [-1.0, -0.15, 0.75]},
	"glijA": {"stand": "glij", "helt": 2.0, "knik": -12.0, "dicht": [-0.8, 0.15, 0.95], "ver": [-0.8, 0.15, 0.95], "sleep": 1.0},
	"glijB": {"stand": "glij", "helt": -5.0, "knik": -18.0, "op": 0.7, "dicht": [-0.35, 0.5, 1.0], "ver": [-0.35, 0.5, 1.0], "sleep": -1.0},
}

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#6080B5"), "d": Color("#506D9F"), "e": Color("#F2A350"), "l": PAPIER, "o": Color("#DC8440"),
			"m": GEEL, "c": ORANJE},
		"loop": [0.9, 0.42, 1.2],
		"ogen": "gewoon", "huid": PAPIER,
		"staat": "twee",
		"plek": "kermis",
		"eigen": {"glijA": {"oog": 1, "mond": 1}, "glijB": {"oog": 1, "mond": 3}},
	}

# ------------------------------------------------------------------ de delen

## Een bol met drie halve maten in een stel (`t` = waar het deel aan vastzit). groep: tussen twee groepen komt een lijntje.
## zicht: "voor" of "achter" = alleen in die beelden te zien. verf: func(u) -> Color, met u = de plek op de bol, elke as van -1 tot 1 (doorzichtig = daar is niets); anders overal `k`.
var _delen: Array = []

func bol(t: Transform3D, m: Vector3, r: Vector3, k: Color, groep: String, o := {}) -> void:
	_delen.append({"t": t * Transform3D(o.get("as", Basis()), m), "r": r, "k": k, "groep": groep, "verf": o.get("verf", Callable()), "zicht": o.get("zicht", "")})

static func _om_z(graden: float) -> Basis: return Basis(Vector3(0, 0, 1), deg_to_rad(-graden))      # + = voorover
static func _om_x(graden: float) -> Basis: return Basis(Vector3(1, 0, 0), deg_to_rad(graden))       # + = naar de kant die je ziet
static func _om_y(graden: float) -> Basis: return Basis(Vector3(0, 1, 0), deg_to_rad(graden))

## Een as-stel met y langs `langs` en x zo dicht mogelijk bij `plat` (de platte kant).
static func _langs(langs: Vector3, plat: Vector3) -> Basis:
	var y := langs.normalized()
	var x := (plat - y * plat.dot(y)).normalized()
	return Basis(x, y, x.cross(y))

func _bouw(naam: String) -> Dictionary:
	if _kas[0] == naam: return _kas[1]
	p = houding(naam)
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	_delen = []
	var op: float = s["op"]
	var ligt: bool = s["stand"] in ["lig", "glij"]
	# het lijf draait om de voeten, en om de buik als hij ligt
	var lijf := Transform3D(_om_x(s["rol"]) * _om_z(s["helt"]), Vector3(0, op, 0))
	if ligt: lijf = Transform3D(_om_z(84.0 + s["helt"]), Vector3(-10.0, 7.6 + op, 0))
	elif s["stand"] == "zit": lijf.origin = Vector3(-2.0, -1.4, 0)
	elif absf(s["rol"]) > 0.0: lijf.origin.z = -signf(s["rol"]) * 0.8
	elif s["helt"] > 20.0: lijf.origin = Vector3(-1.5 - s["helt"] * 0.05, 1.2, 0)
	var km := lijf * Vector3(0.6 + s["kop"][0], 17.4 + s["kop"][1], 0)
	if ligt: km = Vector3(8.2, 7.4 + op + s["kop"][1] + (1.6 if s["stand"] == "glij" else 0.0), 0)
	var kop := Transform3D(_om_y(s["draai"]) * _om_x(s["rol"] * 0.7 + s["scheef"]) * _om_z(s["helt"] * 0.55 + s["knik"]), km)
	if ligt: kop.basis = _om_z(s["knik"])
	_voeten(s, lijf, ligt)
	_romp(lijf, s["bol"])
	_vleugel(lijf, s["dicht"], 1.0)
	_vleugel(lijf, s["ver"], -1.0)
	if not s["wijst"].is_empty():
		for kant: float in [-1.0, 1.0]:               # de vleugel die wijst komt in de plaats van de hangende
			var zicht := "voor" if kant < 0.0 else "achter"
			for e in _delen:
				if e["groep"] == "vleugel%d" % int(kant): e["zicht"] = "achter" if kant < 0.0 else "voor"
			_vleugel(lijf, s["wijst"], kant, s["reik"], zicht)
	_das(lijf, kop, s, ligt)
	_kop(kop)
	_muts(kop, ligt)
	var merken := {"bek": kop * Vector3(9.6, -1.2, 0), "rug": lijf * Vector3(-6.0, 12.0, 0)}
	for m in merken: merken[m] = _raster(merken[m])
	var oog := []
	for z: float in [-2.75, 3.3]: oog.append(_raster(kop * Vector3(5.5, 0.9, z)))
	_kas = [naam, {"v": [], "ogen": oog, "merken": merken, "beeld": {}}]
	return _kas[1]

## Van hier naar het raster van gasten_maat.gd.
static func _raster(q: Vector3) -> Vector3: return Maat.punt(q + Vector3(13.0, -0.5, 7.5))

func _romp(t: Transform3D, adem: float) -> void:
	var b: Color = C["b"]
	var wit: Color = C["l"]
	bol(t, Vector3(0, 8.0, 0), Vector3(7.7 + adem, 8.3, 8.2 + adem * 0.5), b, "lijf", {"verf": func(u: Vector3) -> Color:
		var a := atan2(u.z, u.x)
		return wit if pow(a / 0.98, 2) + pow((u.y + 0.06) / 0.98, 2) < 1.0 else b})
	bol(t, Vector3(-7.0, 2.8, 0), Vector3(2.8, 1.3, 1.9), C["d"], "staart", {"as": _om_z(-28.0)})

func _kop(t: Transform3D) -> void:
	var b: Color = C["b"]
	var wit: Color = C["l"]
	bol(t, Vector3.ZERO, Vector3(6.2, 6.3, 6.8), b, "kop", {"verf": func(u: Vector3) -> Color:
		var a := absf(atan2(u.z, u.x))
		if pow((a - 0.86) / 0.17, 2) + pow((u.y + 0.34) / 0.13, 2) < 1.0: return WANG
		if pow((a - 0.50) / 0.55, 2) + pow((u.y - 0.12) / 0.50, 2) < 1.0: return wit          # om elk oog een ronding
		return wit if pow(a / 1.02, 2) + pow((u.y + 0.36) / 0.52, 2) < 1.0 else b})
	# de snavel: van boven oranje, van onder donkerder, en open bij praten en lachen
	var open_: float = {1: 16.0, 3: 27.0}.get(int(p["mond"]), 0.0)
	if int(p["oog"]) == -1: open_ = 0.0               # happen: van boven zie je alleen de bovenkant
	var neer := 9.0 if int(p["mond"]) == 2 else 0.0
	if open_ > 0.0:
		bol(t, Vector3(6.4, -3.1, 0), Vector3(2.3, 1.1 + open_ * 0.03, 1.7), KEEL, "keel", {"verf": func(u: Vector3) -> Color: return KEEL if u.y < 0.35 else Color.TRANSPARENT})
		bol(t, Vector3(6.4, -3.2 - open_ * 0.075, 0), Vector3(2.3, 0.9, 1.75), C["o"], "onder", {"as": _om_z(open_ * 0.8)})
	else: bol(t, Vector3(6.5, -3.1, 0), Vector3(2.2, 0.95, 1.7), C["o"], "snavel", {"as": _om_z(neer)})
	bol(t, Vector3(6.7, -2.1, 0), Vector3(3.1, 1.35, 2.3), C["e"], "snavel", {"as": _om_z(8.0 + neer - open_ * 0.35)})

func _vleugel(t: Transform3D, wijst: Array, kant: float, reik := 0.0, zicht := "") -> void:
	var schouder := Vector3(0.2 + reik, 11.8 - reik * 0.3, kant * 6.1)
	var o := {"zicht": zicht}
	var w := Vector3(wijst[0], wijst[1], wijst[2] * kant).normalized()
	var plat := Vector3(0, 0.75, kant) if absf(w.z) < 0.75 else Vector3(0.15, 1.0, 0)
	if w.y > 0.6: plat = Vector3(0.6, 0, kant)
	var as_ := _langs(w, plat)
	o["as"] = as_
	bol(t, schouder + w * 3.9, Vector3(1.15, 5.1, 2.35), C["d"], "vleugel%d" % int(kant), o)
	bol(t, schouder + w * 0.8, Vector3(1.6, 2.0, 2.1), C["d"], "vleugel%d" % int(kant), o)

func _voeten(s: Dictionary, lijf: Transform3D, ligt: bool) -> void:
	for kant: float in [-1.0, 1.0]:
		var q: Array = s["voetd"] if kant > 0 else s["voetv"]
		var t := Transform3D(_om_y(-14.0 * kant) * _om_z(-q[2]), Vector3(1.6 + q[0], 1.2 + q[1] + s["op"], kant * 3.7))
		if s["stand"] == "zit": t = Transform3D(_om_y(-16.0 * kant) * _om_z(-62.0), Vector3(6.4, 2.4, kant * 4.3))
		elif ligt: t = lijf * Transform3D(_om_z(62.0), Vector3(-1.6, -0.6, kant * 3.4))
		bol(t, Vector3(0.6, 0, 0), Vector3(3.4, 1.15, 2.5), C["e"], "voet%d" % int(kant))
		for i in 3: bol(t, Vector3(3.1 - absf(i - 1) * 0.25, -0.1, (i - 1) * 1.75), Vector3(1.35, 1.05, 0.95), C["e"], "voet%d" % int(kant))

# ------------------------------------------------------------------ muts en das

func _muts(t: Transform3D, ligt: bool) -> void:
	var kl: Color = C["m"]
	var donker := kl.darkened(0.13)
	var rand: Color = C["c"]
	var rand_d := rand.darkened(0.12)
	var h := t * Transform3D(_om_z(-17.0), Vector3(-0.6, 0.35, 0))
	bol(h, Vector3(0, 4.4, 0), Vector3(5.9, 6.1, 6.3), kl, "muts", {"verf": func(u: Vector3) -> Color:
		if u.y < 0.02: return Color.TRANSPARENT
		var a := atan2(u.z, u.x) / TAU * 11.0
		return donker if absf(a - roundf(a)) < 0.13 and u.y < 0.86 else kl})
	bol(h, Vector3(0, 4.7, 0), Vector3(6.5, 1.75, 6.9), rand, "boord", {"verf": func(u: Vector3) -> Color:
		var a := atan2(u.z, u.x) / TAU * 20.0
		return rand_d if absf(a - roundf(a)) < 0.17 else rand})
	bol(h, Vector3(-0.8, 11.3, 0), Vector3(2.7, 2.6, 2.8), rand, "pompon", {"verf": func(u: Vector3) -> Color:
		var n := (u * 2.4).round()
		return rand_d if posmod(int(n.x) * 3 + int(n.y) * 5 + int(n.z) * 7, 6) == 0 else rand})

## De das: een ring om de hals, een eind voor zijn buik langs tot op de vloer, en een eind over de rug dat achter hem aan sleept.
func _das(lijf: Transform3D, kop: Transform3D, s: Dictionary, ligt: bool) -> void:
	var kl: Color = C["m"]
	var streep := DAS
	var hals := lijf * Vector3(0.3, 12.7, 0)
	hals = hals.lerp(kop.origin, 0.12)
	var ring := Transform3D(lijf.basis, hals)
	if ligt: ring.basis = _om_z(48.0)
	bol(ring, Vector3.ZERO, Vector3(6.8, 1.9, 7.1), kl, "das", {"verf": func(u: Vector3) -> Color:
		if u.x > 0.25 and u.z < -0.45: return Color.TRANSPARENT      # naast het verre oog geen geel randje
		var a := (atan2(u.z, u.x) + 0.35) / TAU * 7.0
		return streep if absf(a - roundf(a)) < 0.17 else kl})
	var z: float = s["sleep"]
	var voor := [[ring * Vector3(4.4, -0.3, 5.5), Vector3(1, 0.2, 1)], [ring * Vector3(5.6, -2.4, 6.6), Vector3(1, 0.1, 1.2)], [ring * Vector3(5.8, -4.6, 7.1), Vector3(1, -0.1, 1)]]
	var achter: Array
	if ligt:
		voor = [[ring * Vector3(3.0, -0.6, 6.0), Vector3(0.3, 0.6, 1)], [Vector3(6.2, 1.8, 8.8), Vector3(0.2, 1, 1)], [Vector3(3.0, 0.7, 10.2), Vector3(0, 1, 0)]]
		achter = [[ring * Vector3(-5.6, 0.4, 2.4), Vector3(-0.3, 1, 0.2)], [lijf * Vector3(-7.9, 9.5, 3.0), Vector3(0, 1, 0.3)], [lijf * Vector3(-7.7, 4.0, 3.6 + z), Vector3(0, 1, 0.3)],
			[lijf * Vector3(-5.2, -0.6, 4.2 - z), Vector3(-0.5, 1, 0)], [Vector3(-15.0, 3.0 + s["op"], 4.4 + z), Vector3(-1, 1, 0)]]
	else:
		if s["helt"] > 20.0: voor = [voor[0], [ring * Vector3(5.2, -3.4, 6.2), Vector3(0.6, 0.2, 1)], [ring * Vector3(4.8, -3.4, 6.2) + Vector3(0.6, -3.0, 0.4), Vector3(0.4, 0.2, 1)]]
		achter = [[ring * Vector3(-5.6, 0.2, 2.6), Vector3(-1, 0.4, 0.3)], [lijf * Vector3(-8.0, 8.6, 3.2), Vector3(-1, 0.1, 0.3)], [lijf * Vector3(-8.3, 4.2, 3.4), Vector3(-1, 0.3, 0.2)],
			[Vector3(-10.4, 0.8, 3.2 + z * 0.5), Vector3(-0.4, 1, 0)], [Vector3(-13.0, 0.7, 4.8 - z), Vector3(0, 1, 0)], [Vector3(-12.6, 0.7, 8.0 - z), Vector3(0, 1, 0)]]
	_lint(achter, "das", kl, streep)
	_lint(voor, "dasv", kl, streep)

## Een lap die langs punten loopt; elk punt is [plek, welke kant zijn platte kant op wijst]. De strepen tellen vanaf het eind.
func _lint(punten: Array, groep: String, kl: Color, streep: Color) -> void:
	var n := punten.size()
	var stuk: Array = []
	var was: Vector3 = punten[0][0]
	var lang := 0.0
	for i in n - 1:
		var a: Vector3 = punten[maxi(i - 1, 0)][0]
		var b: Vector3 = punten[i][0]
		var c: Vector3 = punten[i + 1][0]
		var d: Vector3 = punten[mini(i + 2, n - 1)][0]
		var stap := maxi(2, ceili(b.distance_to(c) / 0.7))
		for j in range(1, stap + 1):
			var q := b.cubic_interpolate(c, a, d, float(j) / stap)
			if q.distance_to(was) < 0.05: continue
			lang += q.distance_to(was)
			stuk.append([_langs(q - was, (punten[i][1] as Vector3).lerp(punten[i + 1][1], float(j) / stap)), q, lang])
			was = q
	for q: Array in stuk:
		bol(Transform3D(q[0], q[1]), Vector3.ZERO, Vector3(0.95, 1.0, 2.1), streep if fposmod(lang - q[2], 4.4) > 2.7 else kl, groep)
	for k in 4: bol(Transform3D(stuk[-1][0], was), Vector3(0, 0.9, (k - 1.5) * 1.1), Vector3(0.45, 1.1, 0.42), streep, groep)      # franje

# ------------------------------------------------------------------ van bollen naar pixels

const RB := 150
const RH := 130
const OX := 75
const OY := 98

func plaat(naam: String, rot: int) -> Art.Plaat:
	var m := _bouw(naam)
	var kant := 1 if rot in [1, 2] else 0
	if not m["beeld"].has(kant): m["beeld"][kant] = _kijk(kant == 1)
	var img := _teken(m["beeld"][kant], rot >= 2)
	var vak := img.get_used_rect().grow(1)
	img = img.get_region(vak)
	var pl := Art.Plaat.new(img, vak.position.x - OX, vak.position.y - OY)
	if rot in [0, 3]:
		var voet := _pixel(Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y)), rot)
		var l := []
		for q: Vector3 in m["ogen"]:
			var w := _pixel(q, rot) - voet
			l.append([w.x - pl.dx, w.y - pl.dy])
		var q := p
		if int(p["oog"]) == 2: q = p.merged({"oog": -1}, true)
		Ogen.teken(img, "hond", q, C.merged({"b": geg["huid"]}, true), l, [], {4: Deel.SCHRIK["groot"]})
		if int(p["oog"]) == 2:                         # sip: een wenkbrauw die naar buiten afhangt
			var uit := -1 if rot == 0 else 1
			for i in 2:
				for w: Array in ([[2, -3], [1, -3], [0, -4], [-1, -4]] if i == 1 else [[1, -3], [0, -4], [-1, -4]]):
					var h := Vector2i(l[i][0] + int(w[0]) * (uit if i == 1 else -uit) - (1 if i == 0 and rot == 0 else 0), l[i][1] + int(w[1]))
					if img.get_pixelv(h).a > 0.0: img.set_pixelv(h, C["d"])
	return pl

## Wat je ziet, van voren (kant x en z) of van achteren: per pixel de kleur, de richting van het oppervlak, de diepte en het deel.
func _kijk(achter: bool) -> Dictionary:
	var draai := Transform3D(Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)), Vector3.ZERO) if achter else Transform3D()
	var diep := PackedFloat32Array(); diep.resize(RB * RH); diep.fill(-1e9)
	var kleur := PackedColorArray(); kleur.resize(RB * RH)
	var vlak := PackedVector3Array(); vlak.resize(RB * RH)
	var wie := PackedInt32Array(); wie.resize(RB * RH); wie.fill(-1)
	var namen: Array = []
	for e: Dictionary in _delen:
		if e["zicht"] == ("voor" if achter else "achter"): continue
		var t: Transform3D = draai * (e["t"] as Transform3D)
		var r: Vector3 = e["r"] * Maat.MAAT
		var c := t.origin * Maat.MAAT
		if not namen.has(e["groep"]): namen.append(e["groep"])
		var g := namen.find(e["groep"])
		var verf: Callable = e["verf"]
		var inv := t.basis.transposed()
		var d := inv * Vector3.ONE / r
		var mx := 2.0 * (c.x - c.z)
		var my := c.x + c.z - 2.0 * c.y
		var hx_ := 0.0
		var hy_ := 0.0
		for i in 3:
			var as_: Vector3 = t.basis[i] * r[i]
			hx_ += pow(2.0 * (as_.x - as_.z), 2)
			hy_ += pow(as_.x + as_.z - 2.0 * as_.y, 2)
		hx_ = sqrt(hx_); hy_ = sqrt(hy_)
		for iy in range(maxi(1, floori(my - hy_) + OY), mini(RH - 2, ceili(my + hy_) + OY) + 1):
			for ix in range(maxi(1, floori(mx - hx_) + OX), mini(RB - 2, ceili(mx + hx_) + OX) + 1):
				var u := (ix - OX + 0.5) * 0.5
				var o := Vector3(u, (u - (iy - OY + 0.5)) * 0.5, 0.0)
				var q := inv * (o - c) / r
				var aa := d.dot(d)
				var ab := d.dot(q)
				var disc := ab * ab - aa * (q.dot(q) - 1.0)
				if disc < 0.0: continue
				var s := (-ab + sqrt(disc)) / aa
				if o.y + s < -0.05: continue                 # onder de vloer
				var i := iy * RB + ix
				if s <= diep[i]: continue
				var w := q + d * s
				var k: Color = verf.call(w) if verf.is_valid() else e["k"]
				if k.a == 0.0: continue
				diep[i] = s
				wie[i] = g
				kleur[i] = k
				vlak[i] = (t.basis * (w / r)).normalized()
	return {"diep": diep, "kleur": kleur, "vlak": vlak, "wie": wie, "namen": namen}

## De tinten van een ronde vorm: licht van rechtsboven, in stappen (zoals bij de kangoeroe).
static func _toon(k: Color, n: Vector3) -> Color:
	var l := n.y * 0.72 + n.x * 0.52 - n.z * 0.58
	if l > 0.84: return k.lerp(Color.WHITE, 0.20)
	if l > 0.52: return k.lerp(Color.WHITE, 0.10)
	if l > 0.10: return k * Color(0.97, 0.97, 0.97)
	if l > -0.30: return k * Color(0.90, 0.89, 0.92)
	if l > -0.70: return k * Color(0.82, 0.80, 0.88)
	return k * Color(0.74, 0.71, 0.81)

func _teken(b: Dictionary, spiegel: bool) -> Image:
	var diep: PackedFloat32Array = b["diep"]
	var wie: PackedInt32Array = b["wie"]
	var img := Image.create_empty(RB, RH, false, Image.FORMAT_RGBA8)
	for iy in range(1, RH - 1):
		for ix in range(1, RB - 1):
			var i := iy * RB + ix
			var x := 2 * OX - 1 - ix if spiegel else ix
			var k: Color
			if wie[i] >= 0:
				k = b["kleur"][i]
				var n: Vector3 = b["vlak"][i]
				if spiegel: n = Vector3(n.z, n.y, n.x)
				var lijn := false                            # hier gaat een ander deel voor langs
				for o in [1, -1, RB]:
					if wie[i + o] >= 0 and wie[i + o] != wie[i] and diep[i + o] - diep[i] > 0.9: lijn = true
				k = k * Color(0.72, 0.68, 0.76) if lijn else _toon(k, n)
			else:
				var j := -1
				for o in [RB, -RB, 1, -1]:
					if wie[i + o] >= 0: j = i + o; break
				if j < 0: continue
				k = (b["kleur"][j] as Color) * Color(0.58, 0.58, 0.58)
			k.a = 1.0
			img.set_pixel(x, iy, k)
	return img
