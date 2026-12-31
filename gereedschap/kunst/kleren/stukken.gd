# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## HOE ELK KLEDINGSTUK GEBOUWD IS, een keer voor alle dieren, uit de gladde vormen van kern/dier_rond.gd (_bol _staf _blad _bus, _kleur = verf).
## `d` = het dier, `k` = de verf uit lijst.gd (gebruik alleen die kleuren, niet lichter of donkerder gemaakt: anders kan een andere kleur niet),
## `m` = waar het zit bij dit dier in deze houding (kleren/dieren/<dier>.gd):
##   kop: hoed   stelsel boven op de kop: y omhoog, x naar de neus; een band heeft daar straal 4,8     kop   stelsel van de kop zelf
##        hc hr  midden en stralen van de schedel in `kop`       neus oog oog_ver   punten in `kop`     oor   [punt, richting] van het dichte oor, in de wereld
##        snor   hoe breed zijn snuit is, 1 = de hond      snor_op   waar de snor zit vanaf `neus`      smal   maat van een hoed die tussen zijn oren moet passen
##   lijf: nek   stelsel om de hals: y langs de hals, x naar voren; een band heeft daar straal 4,8      hang  richting van omlaag in `nek`
##        rug    stelsel midden op de rug: x naar de nek, y van het lijf af, z opzij      R  straal van het lijf   l en s   hoe ver het is tot nek en staart
##        kort   minder dan 1 op het portret: daar is maar een strook borst te zien
##        lig op   ligt hij, staat hij rechtop
## _achter(d) = we zien hem van achteren. _past() = hoeveel van iets dat hangt er past zonder over de grond te slepen.
## Groepen: alles met dezelfde `g` vloeit in elkaar; tussen groepen komt een lijntje.

const Bontmuts := preload("res://kern/bontmuts.gd")

static func bouw(d, stuk: String, k: Array, m: Dictionary) -> void:
	match stuk:
		"halsdoek": d.halsdoek(k)
		"reistas": d.reistas(k)
		"knapzak": d.knapzak(k)
		"bril", "zonnebril": _poten(d, k, m)
		"sproeten", "stervlek", "snor": pass
		_:
			d._T = m[{"hoofd": "hoed", "hals": "nek", "gezicht": "kop", "rug": "rug"}[preload("res://kleren/lijst.gd").STUKKEN[stuk]["soort"]]]
			_doe(d, stuk, k, m)

static func _doe(d, stuk: String, k: Array, m: Dictionary) -> void:
	match stuk:
		"strohoed": _strohoed(d, k)
		"wolmuts": _wolmuts(d, k, m)
		"slaapmuts": _slaapmuts(d, k)
		"piraat": _piraat(d, k)
		"toverhoed": _toverhoed(d, k)
		"feesthoed": _feesthoed(d, k)
		"hogehoed": _hogehoed(d, k)
		"regenhoed": _regenhoed(d, k)
		"pet": _pet(d, k)
		"mijnhelm": _mijnhelm(d, k)
		"kroon": _kroon(d, k)
		"krans": _krans(d, k)
		"herfstkrans": _herfstkrans(d, k)
		"oorwarmers": _oorwarmers(d, k, m)
		"strik": _strik(d, k, m)
		"paddenstoel": _paddenstoel(d, k, m)
		"eierschaal": _eierschaal(d, k, m)
		"vergiet": _vergiet(d, k)
		"theemuts": _theemuts(d, k, m)
		"bloempot": _bloempot(d, k)
		"wasknijper": _wasknijper(d, k, m)
		"oren_mol": _oren_mol(d, k, m)
		"k_dop": _dop(d, k)
		"das_lang": _das_lang(d, k, m)
		"fluitje": _fluitje(d, k, m)
		"sjaal": _sjaal(d, k, m)
		"vlinderdas": _vlinderdas(d, k, m)
		"das": _das(d, k, m)
		"belletje": _belletje(d, k, m)
		"medaille": _medaille(d, k, m)
		"kralen": _kralen(d, k, m)
		"slinger": _slinger(d, k, m)
		"kraag": _kraag(d, k)
		"sleutel": _sleutel(d, k, m)
		"duikbril": _duikbril(d, k, m)
		"ooglapje": _band_om_kop(d, k[0], m, 0.16)
		"wenkbrauwen": _wenkbrauwen(d, k, m)
		"rodeneus": _rodeneus(d, k, m)
		"rugzak": _rugzak(d, k, m)
		"cape": _cape(d, k, m)
		"vlindervleugels": _vlinder(d, k, m)
		"stippenschild": _schild(d, k, m)
		"deken": _deken(d, k, m)
		"vlieger": _vlieger(d, k, m)
		"opwinder": _opwinder(d, k)
		"raket": _raket(d, k, m)
		"muts_ster": _muts_ster(d, k)
		"hoed_kijker": _hoed_kijker(d, k)
		"kroon_papier": _kroon_papier(d, k)
		"lantaarn": _lantaarn(d, k, m)
		"sloffen": _sloffen(d, k, m)
		"staart_draak": _staart_draak(d, k, m)
		"mantel_ster": _mantel_ster(d, k, m)
		"mus", "broek_kop", "k_want", "sjaal_mouw": load("res://kleren/stukken3.gd").doe(d, stuk, k, m)
		"laarzen", "hoed_imker", "sjaal_muts", "pompon", "k_tulp": load("res://kleren/stukken5.gd").doe(d, stuk, k, m)
		"k_komma": load("res://kleren/stukken6.gd").komma(d, k, m)

static func rond(i: int, n: int, r: float, y := 0.0) -> Vector3:
	var a := TAU * i / n
	return Vector3(cos(a) * r, y, sin(a) * r)

# ------------------------------------------------------------------------------- hoofd

static func _strohoed(d, k: Array) -> void:
	d._bus(Vector3(0, 0, 0), 0.5, 7.6, 7.2, k[0], "rand", 0.45)
	d._bus(Vector3(0, 2.4, 0), 2.3, 4.6, 3.9, k[0], "bol", 1.3)
	d._kleur(Vector3(0, 1.1, 0), Vector3(9, 0.85, 9), k[1], "bol")

## De bontmuts (kern/bontmuts.gd): muts met flappen. k: kap, ring, bont, donker randje.
static func _wolmuts(d, k: Array, m: Dictionary) -> void:
	d._T = d._T * d._stelsel(Vector3(-0.2, 0.4, 0), -0.04)
	Bontmuts.op(d, {"kl": k[0], "ring": k[1], "r": [5.1, 8.4, 5.4], "flap": [1.2, 6.5 if (m["hr"] as Vector3).z < 6.6 else 8.0, 7.4, 3.3], "wijd": 10.0, "klep": 2.3, "koord": 1.4, "dik": 1.7})

## Een slaapmuts met een ster aan de punt. k: twee kleuren banen, ster.
static func _slaapmuts(d, k: Array) -> void:
	d._bus(Vector3(0, 0.3, 0), 0.6, 4.9, 4.7, k[1], "muts", 0.6)
	var l := [Vector3(0, 1.0, 0), Vector3(-0.8, 5.0, 1.0), Vector3(-3.0, 7.0, 4.0), Vector3(-4.6, 4.8, 7.4)]
	var r := [4.6, 3.5, 2.3, 1.3]
	for i in 3:
		for j in 2: d._staf(l[i].lerp(l[i + 1], j * 0.5), l[i].lerp(l[i + 1], j * 0.5 + 0.5), lerpf(r[i], r[i + 1], j * 0.5), lerpf(r[i], r[i + 1], j * 0.5 + 0.5), k[(i * 2 + j) % 2], "muts", 0.5)
	_puntster(d, k[2])

## De ster aan de punt van een slaapmuts, plat naar de kijker toe.
static func _puntster(d, kl: Color) -> void:
	var u := Vector3(1, 0, -1).normalized()
	for i in 5:
		var a := TAU * i / 5.0
		d._staf(Vector3(-4.8, 2.0, 8.2), Vector3(-4.8, 2.0, 8.2) + u * sin(a) * 2.3 + Vector3.UP * cos(a) * 2.5, 1.2, 0.5, kl, "ster", 0.2)

## Een hoed met de rand voor en achter omhoog, en een witte graat erop in plaats van een schedel.
static func _piraat(d, k: Array) -> void:
	d._bol(Vector3(-0.4, 1.6, 0), Vector3(4.4, 5.4, 5.0), k[0], "hoed")
	for x: float in [-1.0, 1.0]:
		var m := Vector3(3.6 if x > 0.0 else -3.4, 1.7, 0)
		d._blad(m, Vector3(0, 0, 1), Vector3(-0.42 * x, 1, 0), Vector3(8.2, 4.3 if x > 0.0 else 3.9, 1.0), k[0], "klep%d" % x)
		d._kleur(m + Vector3(-1.7 * x, 4.6, 0), Vector3(3.0, 1.5, 6.4), k[1], "klep%d" % x)
	d._T = d._T * d._stelsel(Vector3(4.6, 1.6, 0), -0.40)
	d._staf(Vector3(0, 0, -2.4), Vector3(0, 0, 2.0), 0.6, 0.6, k[2], "graat")
	d._bol(Vector3(0.1, 0, 2.7), Vector3(0.7, 1.3, 1.3), k[2], "graat", 0.3)
	for z: float in [-1.5, 0.2]: d._staf(Vector3(0, -1.3, z), Vector3(0, 1.3, z), 0.45, 0.45, k[2], "graat")
	for y: float in [-1.2, 1.2]: d._staf(Vector3(0, y, -3.6), Vector3(0, 0, -2.4), 0.5, 0.5, k[2], "graat")

static func _toverhoed(d, k: Array) -> void:
	d._bus(Vector3(0, 0, 0), 0.5, 7.8, 7.6, k[0], "rand", 0.45)
	var l := [Vector3(0, 0.6, 0), Vector3(-0.2, 5.0, 0), Vector3(-1.0, 9.0, 0.4), Vector3(-3.4, 11.8, 1.6)]
	var r := [4.7, 3.1, 1.8, 0.7]
	for i in 3: d._staf(l[i], l[i + 1], r[i], r[i + 1], k[0], "punt", 0.6)
	d._kleur(Vector3(0, 1.3, 0), Vector3(9, 0.95, 9), k[1], "punt")
	for q in [Vector3(2.8, 4.6, 1.4), Vector3(0.4, 5.6, 3.2), Vector3(2.0, 7.6, -0.8), Vector3(-2.8, 4.0, 2.6), Vector3(-0.2, 9.0, 1.6), Vector3(-3.0, 6.6, -0.6), Vector3(-1.6, 4.4, -3.2)]: d._kleur(q, Vector3.ONE * 0.95, k[2], "punt")
	d._bol(Vector3(-3.8, 12.0, 1.8), Vector3(1.2, 1.2, 1.2), k[2], "ster")

static func _feesthoed(d, k: Array) -> void:
	d._bus(Vector3(0.2, 3.9, 0), 4.2, 3.9, 0.6, k[0], "punt", 0.4)
	for i in 3: d._kleur(Vector3(0.2, 1.0 + i * 2.7, 0), Vector3(9, 0.62, 9), k[1], "punt", Vector3(0.22, 0, 0.0))
	d._bol(Vector3(0.2, 8.7, 0), Vector3(1.7, 1.7, 1.7), k[2], "bol")
	d._bus(Vector3(0.2, -0.1, 0), 0.5, 4.5, 4.4, k[2], "rand", 0.4)

static func _hogehoed(d, k: Array) -> void:
	d._bus(Vector3(0, 0, 0), 0.5, 7.0, 7.0, k[0], "rand", 0.45)
	d._bus(Vector3(0, 4.4, 0), 4.2, 4.2, 4.9, k[0], "hoed", 0.5)
	d._kleur(Vector3(0, 1.8, 0), Vector3(9, 1.25, 9), k[1], "hoed")

static func _regenhoed(d, k: Array) -> void:
	d._bol(Vector3(0, 1.0, 0), Vector3(5.0, 4.8, 5.0), k[0], "hoed")
	d._bus(Vector3(0, -0.2, 0), 0.8, 7.6, 5.6, k[0], "rand", 0.5)
	d._bol(Vector3(-5.0, -1.2, 0), Vector3(4.6, 1.0, 5.4), k[0], "rand", 1.6, Vector3(0, 0, 0.30))
	d._kleur(Vector3(0, 0.9, 0), Vector3(9, 0.55, 9), k[1], "hoed")
	for i in 3: d._kleur(Vector3(0, 3, 0), Vector3(9, 9, 0.28), k[1], "hoed", Vector3(0, i * PI / 3.0, 0))

static func _pet(d, k: Array) -> void:
	d._bol(Vector3(-0.3, 0.6, 0), Vector3(5.2, 4.6, 5.2), k[0], "pet")
	d._bol(Vector3(5.8, 0.0, 0), Vector3(4.0, 0.9, 4.2), k[1], "klep", 0.0, Vector3(0, 0, -0.10))
	d._kleur(Vector3(4.6, 3.0, 0), Vector3(2.4, 1.5, 1.5), k[2], "pet")
	d._bol(Vector3(-0.4, 5.3, 0), Vector3(0.9, 0.7, 0.9), k[1], "knoop")

static func _mijnhelm(d, k: Array) -> void:
	d._bol(Vector3(-0.2, 0.8, 0), Vector3(5.6, 5.2, 5.6), k[0], "helm")
	d._bus(Vector3(0.3, 0.0, 0), 0.6, 6.7, 6.4, k[1], "rand", 0.5)
	d._kleur(Vector3(0, 3, 0), Vector3(9, 9, 1.0), k[1], "helm")
	d._staf(Vector3(3.8, 3.8, 0), Vector3(5.0, 3.6, 0), 2.6, 2.6, k[2], "lamp")
	d._bol(Vector3(6.7, 3.7, 0), Vector3(1.6, 1.9, 1.9), k[3], "licht")

static func _kroon(d, k: Array) -> void:
	d._bus(Vector3(0, 1.0, 0), 1.7, 4.7, 5.0, k[0], "kroon", 0.35)
	d._kleur(Vector3(0, 3.2, 0), Vector3(4.0, 1.5, 4.0), k[1], "kroon")
	d._kleur(Vector3(0, -0.3, 0), Vector3(9, 0.5, 9), k[1], "kroon")
	for i in 6:
		var q := rond(i, 6, 4.7, 2.0)
		d._staf(q, q + Vector3(q.x * 0.10, 2.9, q.z * 0.10), 1.35, 0.6, k[0], "kroon", 0.5)
		var t := q + Vector3(q.x * 0.14, 4.0, q.z * 0.14)
		var opzij := Vector3(-q.z, 0, q.x).normalized()
		d._staf(t - opzij * 1.35, t + opzij * 1.35, 0.55, 0.55, k[2], "ster%d" % i, 0.3)
		d._staf(t - Vector3(0, 1.0, 0), t + Vector3(0, 1.6, 0), 0.75, 0.5, k[2], "ster%d" % i, 0.5)
	for i in 6: d._kleur(rond(i, 6, 5.0, 1.0), Vector3.ONE * 0.9, k[2], "kroon")

static func _krans(d, k: Array) -> void:
	for i in 12: d._staf(rond(i, 12, 4.9), rond(i + 1, 12, 4.9), 1.0, 1.0, k[0], "blad", 0.3)
	for i in 8:
		var q := rond(i, 8, 5.3, 0.5)
		d._bol(q, Vector3(1.85, 1.75, 1.85), k[1] if i % 2 == 0 else k[2], "bloem%d" % i)
		d._kleur(q * 1.30 + Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 1.0), k[3], "bloem%d" % i)

static func _herfstkrans(d, k: Array) -> void:
	for i in 12: d._staf(rond(i, 12, 4.8), rond(i + 1, 12, 4.8), 0.9, 0.9, k[0], "tak", 0.3)
	for i in 10:
		var q := rond(i, 10, 5.0, 0.4 + 0.7 * (i % 2))
		var uit := Vector3(q.x, 0, q.z).normalized()
		var langs := Vector3(-uit.z, 0, uit.x) * (1.0 if i % 2 else -1.0) + uit * 0.55 + Vector3(0, 0.75, 0)
		d._blad(q + langs * 0.7, langs, Vector3.UP - uit * 0.3, Vector3(2.7, 1.55, 0.75), k[1 + i % 3], "blad%d" % i)
		if i % 4 == 0: d._bol(q + uit * 1.0 - Vector3(0, 0.5, 0), Vector3(1.0, 1.2, 1.0), k[0], "eikel%d" % i)

## Twee pluizige doppen met een beugel; ze zitten waar bij een mens de oren zitten.
static func _oorwarmers(d, k: Array, m: Dictionary) -> void:
	d._T = m["kop"]
	var c: Vector3 = m["hc"]
	var r: Vector3 = m["hr"]
	var vorig := Vector3.ZERO
	for i in 9:
		var a := PI * (i / 8.0)
		var q := c + Vector3(0.6, 0.8 + sin(a) * (r.y + 0.5), cos(a) * (r.z + 0.5))
		if i > 0: d._staf(vorig, q, 0.75, 0.75, k[1], "beugel", 0.2)
		vorig = q
	for s: float in [-1.0, 1.0]:
		d._bol(c + Vector3(0.6, 0.2, s * (r.z + 0.7)), Vector3(2.9, 2.9, 1.7), k[0], "dop%d" % s)
		d._kleur(c + Vector3(0.6, 0.2, s * (r.z + 2.4)), Vector3(1.5, 1.5, 1.4), k[1], "dop%d" % s)

static func _strik(d, k: Array, m: Dictionary) -> void:
	d._T = m["kop"] * d._stelsel((m["hc"] as Vector3) + Vector3(0.8, m["hr"].y * 1.06, m["hr"].z * 0.30), 0.0, 0.42, 0.20)
	for s: float in [-1.0, 1.0]:
		d._blad(Vector3(0, 1.1, s * 3.3), Vector3(0, 0.24, s), Vector3(0, 1, 0), Vector3(3.3, 2.9, 1.5), k[0], "lus%d" % s)
		d._kleur(Vector3(1.0, 0.9, s * 2.2), Vector3(1.6, 1.0, 1.7), k[1], "lus%d" % s)
	d._bol(Vector3(0.6, 0.8, 0), Vector3(1.5, 1.6, 1.3), k[1], "knoop")

## Een hoed die ook over de zijkant van de kop valt: bij de poes een maatje kleiner, dan steken haar oren er nog uit.
static func _tussen_de_oren(m: Dictionary) -> Transform3D: return Transform3D(Basis.from_scale(Vector3.ONE * float(m.get("smal", 1.0))), Vector3.ZERO)

static func _paddenstoel(d, k: Array, m: Dictionary) -> void:
	d._T = d._T * _tussen_de_oren(m)
	d._bus(Vector3(0, 0.0, 0), 0.8, 5.0, 7.0, k[2], "steel", 0.4)
	d._bol(Vector3(0, 1.5, 0), Vector3(7.6, 5.6, 7.6), k[0], "hoed")
	d._kleur(Vector3(0, -3.6, 0), Vector3(20, 4.0, 20), k[2], "hoed")
	for q in [[5.6, 4.0, 0.4, 1.5], [2.0, 6.0, 3.6, 1.6], [3.0, 2.6, 6.2, 1.3], [-2.6, 6.4, 0.4, 1.7], [-3.6, 3.8, 5.4, 1.4], [2.2, 5.2, -4.6, 1.4], [-5.8, 4.0, -2.0, 1.5], [6.6, 1.6, -3.6, 1.1], [-1.4, 3.6, -6.8, 1.3]]:
		d._kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], k[1], "hoed")

static func _eierschaal(d, k: Array, m: Dictionary) -> void:
	d._T = d._T * _tussen_de_oren(m) * Transform3D(Basis.from_scale(Vector3.ONE * clampf((m["hr"] as Vector3).z / 5.9, 1.0, 1.14)), Vector3.ZERO)
	d._bol(Vector3(0, 0.9, 0), Vector3(5.7, 5.6, 5.7), k[0], "dop")
	for i in 8:                              # de gebroken rand: spitse punten naar beneden
		var q := rond(i, 8, 1.0).rotated(Vector3.UP, 0.39)
		d._staf(q * 3.8 + Vector3(0, 0.1, 0), q * 5.8 + Vector3(0, -2.8, 0), 2.1, 0.15, k[0], "dop")
	var vorig := Vector3.ZERO                # een barst, van boven zigzag naar voren
	for i in 6:
		var a := lerpf(1.35, 0.10, i / 5.0)
		var q := Vector3(cos(a) * 0.707, sin(a), cos(a) * 0.707) * 5.7 + Vector3(0.75, 0, -0.75) * (1.0 if i % 2 else -1.0) + Vector3(0, 0.9, 0)
		if i > 0: for j in 4: d._kleur(vorig.lerp(q, j / 4.0), Vector3.ONE * 0.52, k[1], "dop")
		vorig = q

static func _vergiet(d, k: Array) -> void:
	d._bol(Vector3(0, 0.6, 0), Vector3(5.9, 5.5, 5.9), k[0], "bak")
	d._bus(Vector3(0, 0.1, 0), 0.55, 6.6, 6.6, k[2], "rand", 0.5)
	d._bus(Vector3(0, 6.1, 0), 0.6, 2.7, 2.9, k[2], "voet", 0.4)
	for s: float in [-1.0, 1.0]:
		var a := [Vector3(-1.6, 0.2, s * 6.4), Vector3(-1.2, 0.6, s * 8.4), Vector3(1.2, 0.6, s * 8.4), Vector3(1.6, 0.2, s * 6.4)]
		for i in 3: d._staf(a[i], a[i + 1], 0.65, 0.65, k[2], "oor%s" % ("a" if s < 0 else "b"))
	for rij in [[9, 5.7, 1.9, 0.0], [8, 4.9, 3.7, 0.4]]:
		for i in rij[0]: d._kleur(rond(i, rij[0], rij[1], rij[2]).rotated(Vector3.UP, rij[3]), Vector3.ONE * 0.72, k[1], "bak")

static func _theemuts(d, k: Array, m: Dictionary) -> void:
	d._T = d._T * _tussen_de_oren(m)
	d._bol(Vector3(0, 1.6, 0), Vector3(5.8, 5.6, 6.2), k[0], "muts")
	for i in 10: d._bol(rond(i, 10, 5.7, -0.2), Vector3(1.7, 1.2, 1.7), k[2], "kant", 0.3)
	for i in 3: d._kleur(Vector3(0, 3, 0), Vector3(12, 12, 0.36), k[1], "muts", Vector3(0, i * PI / 3.0 + 0.5, 0))
	d._kleur(Vector3(0, 3.6, 0), Vector3(12, 0.36, 12), k[1], "muts")
	for a in [[0.0, 1.0], [1.0, 0.0]]:
		d._staf(Vector3(0, 6.8, 0), Vector3(0, 9.4, 1.4 if a[0] == 0.0 else -1.4), 0.8, 0.8, k[1], "lus")
	d._staf(Vector3(0, 9.4, 1.4), Vector3(0, 9.4, -1.4), 0.8, 0.8, k[1], "lus")

static func _bloempot(d, k: Array) -> void:
	d._bus(Vector3(0, 1.9, 0), 2.6, 3.4, 4.3, k[0], "pot", 0.4)
	d._bus(Vector3(0, 4.6, 0), 0.9, 5.0, 5.1, k[0], "rand", 0.4)
	d._kleur(Vector3(0, 5.6, 0), Vector3(4.2, 0.6, 4.2), k[2], "rand")
	d._kleur(Vector3(0, 2.4, 0), Vector3(9, 0.6, 9), k[1], "pot")
	d._staf(Vector3(0, 5.2, 0), Vector3(0.3, 10.0, 0), 0.6, 0.55, k[3], "steel")
	d._blad(Vector3(0.2, 7.4, 1.7), Vector3(0, 0.55, 1), Vector3(1, 0, 0), Vector3(2.0, 1.1, 0.5), k[3], "steel")
	d._blad(Vector3(0.2, 6.8, -1.7), Vector3(0, 0.55, -1), Vector3(1, 0, 0), Vector3(2.0, 1.1, 0.5), k[3], "steel")
	for i in 6:
		var a := TAU * i / 6.0
		d._bol(Vector3(0.6, 11.6 + sin(a) * 2.3, cos(a) * 2.3), Vector3(0.9, 1.6, 1.6), k[4], "bloem", 0.2)
	d._bol(Vector3(1.3, 11.6, 0), Vector3(0.9, 1.4, 1.4), k[5], "hart")

## Hij knijpt vast aan het puntje van het oor dat je ziet.
static func _wasknijper(d, k: Array, m: Dictionary) -> void:
	var o: Array = m["oor"]
	var r: Vector3 = (o[1] as Vector3).normalized()
	var opzij := r.cross(Vector3(1, 1, 1)).normalized()
	d._T = Transform3D.IDENTITY
	var p: Vector3 = (o[0] as Vector3) - r * 1.4
	var uit := (r + opzij * 0.35).normalized()
	for s: float in [-1.0, 1.0]:
		var w := opzij * s
		d._staf(p + w * 0.75 - r * 0.6, p + uit * 2.6 + w * 0.95, 0.8, 0.9, k[0], "knijper%d" % s)
		d._staf(p + uit * 2.6 + w * 0.95, p + uit * 6.0 + w * 2.0, 0.9, 0.85, k[0], "knijper%d" % s)
	d._staf(p + uit * 2.4 - opzij * 2.1, p + uit * 2.4 + opzij * 2.1, 0.95, 0.95, k[1], "veer")

## Twee nepoortjes van karton aan een band: lang als van een konijn, en eentje is geknakt.
static func _oren_mol(d, k: Array, m: Dictionary) -> void:
	d._T = m["kop"]
	var c: Vector3 = m["hc"]
	var r: Vector3 = m["hr"]
	var vorig := Vector3.ZERO
	for i in 9:
		var a := PI * (i / 8.0)
		var q := c + Vector3(1.0, 0.9 + sin(a) * (r.y + 0.3), cos(a) * (r.z + 0.3))
		if i > 0: d._staf(vorig, q, 0.8, 0.8, k[2], "band", 0.2)
		vorig = q
	for s: float in [-1.0, 1.0]:
		var v := c + Vector3(1.0, 0.7 + r.y, s * r.z * 0.42)
		var op := Vector3(0, 1, s * 0.22).normalized()
		var g := "nepoor%d" % s
		var lang := 4.4 if s > 0.0 else 3.0
		d._blad(v + op * lang * 0.95, op, Vector3(0, 0, 1), Vector3(lang, 1.9, 0.75), k[0], g)
		d._kleur(v + op * lang * 0.95 + Vector3(1.0, 0, 0), Vector3(1.0, lang * 0.66, 1.0), k[1], g)
		if s < 0.0:                                    # de knak: de punt hangt naar voren
			var t := v + op * lang * 1.85
			d._blad(t + Vector3(1.7, 0.1, -0.5), Vector3(1, -0.25, -0.25), Vector3(0, 0, 1), Vector3(2.6, 1.7, 0.7), k[0], g, 0.6)

## De dop van een fles: een plat rond hoedje met ribbels, een beetje scheef.
static func _dop(d, k: Array) -> void:
	d._T = d._T * d._stelsel(Vector3(0.2, 0.4, 0.4), -0.06, 0.0, 0.14)
	d._bus(Vector3(0, 1.3, 0), 1.9, 4.6, 4.3, k[0], "dop", 0.6)
	for i in 14: d._kleur(rond(i, 14, 4.8, 0.9), Vector3(0.9, 1.6, 0.5), k[1], "dop", Vector3(0, -TAU * i / 14.0, 0))
	d._kleur(Vector3(0, 3.6, 0), Vector3(3.0, 0.9, 3.0), k[2], "dop")
	d._kleur(Vector3(0, 3.8, 0), Vector3(2.0, 1.4, 2.0), k[0], "dop")

# -------------------------------------------------------------------------------- hals

## Een ring om de hals.
static func _ring(d, kl: Color, g: String, r := 4.9, dik := 0.9, y := 0.0) -> void: d._bus(Vector3(0.2, y, 0), dik, r, r, kl, g, dik * 0.9)

## Waar iets aan de hals hangt: op de borst, een stukje onder de band, `af` = hoe ver.
static func _borst(m: Dictionary, af := 2.4) -> Vector3:
	return Vector3(4.9, 0, 1.0) + (m["hang"] as Vector3) * af * float(m.get("kort", 1.0)) + Vector3(0.4, 0, 0)

## Hoeveel van `lang` er hier vanaf `p` naar beneden past zonder dat het over de grond sleept: 1 = alles.
static func _past(d, m: Dictionary, p: Vector3, lang: float) -> float:
	if m.has("kort") and m["kort"] < 1.0: return 0.40                   # op het portret is er maar een strook borst te zien
	var a: Vector3 = d._naar(d._T * p, 0)
	var b: Vector3 = d._naar(d._T * (p + (m["hang"] as Vector3) * lang), 0)
	return clampf((GROND - a.y) / maxf(b.y - a.y, 0.1), 0.25, 1.0)
const GROND := 3.0                 ## zover onder het voetpunt mag iets hangen, in pixels; daar zijn zijn voorpoten

## De band heet niet "sjaal": zo heet Kommas eigen gele sjaaltje, en dat slaat dieren/muis.gd over.
static func _sjaal(d, k: Array, m: Dictionary) -> void:
	var om := 6.7 if m.get("R", 9.0) < 3.5 else 5.9       # de wangen van Komma hangen over een dunne sjaal heen
	d._bol(Vector3(0.3, 0.2 if om < 6.0 else -0.5, 0), Vector3(om, 2.2 if om < 6.0 else 2.5, om), k[0], "sjaalband")
	for i in 5: d._kleur(Vector3.ZERO, Vector3(9, 9, 0.72), k[1], "sjaalband", Vector3(0, i * PI / 5.0 + 0.2, 0))
	if m["lig"]: return
	var a := Vector3(3.6, -0.6, 4.2)
	var h: Vector3 = m["hang"]
	var l: float = 6.0 * (1.0 if m.get("kort", 1.0) < 1.0 else _past(d, m, a, 8.4))
	var e := a + h * l + Vector3(0.4, 0, 0.8) * l / 6.0
	for i in 4: d._staf(a.lerp(e, i / 4.0), a.lerp(e, (i + 1) / 4.0), 1.55, 1.6, k[1] if i == 2 else k[0], "slip", 0.2)
	d._staf(e, e + h * 0.6, 1.5, 1.3, k[1], "slip")

## De das van Wolle: drie keer om de hals, en dan nog een eind dat achter hem aan over de grond sleept.
static func _das_lang(d, k: Array, m: Dictionary) -> void:
	for j in 3: d._bol(Vector3(0.3 - j * 0.1, -1.7 + j * 1.9, 0), Vector3(6.5 - j * 0.35, 1.5, 6.5 - j * 0.35), k[j], "das%d" % j)
	var a: Vector3 = d._T * Vector3(-0.6, -0.8, 5.2)
	if m.get("kort", 1.0) < 1.0:                       # op het portret: een eind recht naar beneden
		a = Vector3(3.6, -0.6, 4.2)
		var h: Vector3 = m["hang"]
		for i in 4: d._staf(a + h * i * 1.6, a + h * (i + 1) * 1.6, 1.6, 1.6, k[(i + 1) % 3], "slip", 0.1)
		return
	if a.y > 34.0:                                     # in de kast: hij hangt, met een krul onderaan
		var s := [Vector3(4.4, -1.6, 2.4), Vector3(5.0, -6.6, 2.8), Vector3(5.0, -11.4, 2.0), Vector3(3.6, -13.2, -2.0), Vector3(3.4, -10.6, -5.0)]
		for i in 4: d._staf(s[i], s[i + 1], 1.8, 1.8, k[(i + 1) % 3], "slip", 0.1)
		return
	d._T = Transform3D.IDENTITY
	var l := [a, a + Vector3(-1.4, -3.4, 1.6), Vector3(a.x - 4.0, 1.0, a.z + 2.6), Vector3(a.x - 9.0, 0.9, a.z + 4.0), Vector3(a.x - 14.6, 0.9, a.z + 2.4)]
	if a.y < 5.0: l[1] = Vector3(a.x - 1.6, minf(a.y, 2.0), a.z + 1.6)
	var n := 0
	for i in 4:
		for j in 3:
			var u: float = j / 3.0
			var p: Vector3 = (l[i] as Vector3).cubic_interpolate(l[i + 1], l[maxi(i - 1, 0)], l[mini(i + 2, 4)], u)
			var q: Vector3 = (l[i] as Vector3).cubic_interpolate(l[i + 1], l[maxi(i - 1, 0)], l[mini(i + 2, 4)], u + 1.0 / 3.0)
			p.y = maxf(p.y, 0.9)
			q.y = maxf(q.y, 0.9)
			d._staf(p, q, 1.5, 1.5, k[n / 2 % 3], "slip", 0.1)
			n += 1

## Een zilveren fluitje aan een rood koord.
static func _fluitje(d, k: Array, m: Dictionary) -> void:
	_ring(d, k[0], "koord", 4.8, 0.6)
	var h: Vector3 = m["hang"]
	var klein: bool = m.get("kort", 1.0) < 1.0
	var q := _borst(m, 0.0)
	var p := q + h * (3.2 * _past(d, m, q, 6.4) if not klein else 0.4)
	for s: float in [-1.0, 1.0]: d._staf(Vector3(4.2, 0, s * 2.6 + 0.6), p, 0.65, 0.65, k[0], "koord")
	var o := p + h * 1.6 + Vector3(0.7, 0, 0.5)
	d._bol(o, Vector3(1.5, 2.1, 2.1), k[1], "fluit")
	d._staf(o + h * -1.0 + Vector3(0, 0, -0.4), o + h * -1.0 + Vector3(0, 0, -3.8), 1.0, 0.9, k[1], "fluit", 0.3)
	d._kleur(o + Vector3(1.5, 0, 0), Vector3.ONE * 0.95, k[2], "fluit")

static func _vlinderdas(d, k: Array, m: Dictionary) -> void:
	_ring(d, k[1], "band", 4.8, 0.7)
	var klein: bool = m.get("kort", 1.0) < 1.0
	d._T = d._T * Transform3D(Basis.from_scale(Vector3.ONE * (0.80 if klein else 1.12)), _borst(m, 1.5 if not klein else 0.3)) * d._stelsel(Vector3.ZERO, 0.0, 0.45 if not klein else 0.0)
	for s: float in [-1.0, 1.0]:            # smal bij de knoop, breed aan het eind
		for y: float in [-1.0, 1.0]: d._staf(Vector3(0, 0, s * 0.8), Vector3(0, y * 1.9, s * 4.0), 0.8, 1.35, k[0], "lus%d" % s, 1.6)
		for q in [[1.5, 3.9], [-1.5, 4.0], [0.1, 2.5]]: d._kleur(Vector3(0.9, q[0], s * q[1]), Vector3.ONE * 0.72, k[2], "lus%d" % s)
	d._bol(Vector3(0.6, 0, 0), Vector3(1.2, 1.3, 1.0), k[1], "knoop")

static func _das(d, k: Array, m: Dictionary) -> void:
	_ring(d, k[0], "band", 4.8, 0.8)
	var p := _borst(m, 1.2 if m.get("kort", 1.0) == 1.0 else 0.0)
	var h: Vector3 = m["hang"]
	d._bol(p, Vector3(1.3, 1.3, 1.5), k[1], "knoop")
	if m["lig"]: return
	var l := _past(d, m, p, 8.6)
	var e := p + h * 6.4 * l
	var b := lerpf(1.1, 2.1, l)              # een korte das is ook smal, anders is het een bal
	d._staf(p + h * 1.2 * l, e, 1.1, b, k[0], "das")
	d._staf(e, e + h * 1.8 * l, b, 0.3, k[0], "das", 0.3)
	for i in 3: d._kleur(p + h * (2.8 + i * 2.0) * l, Vector3(4, 0.5 if l > 0.7 else 0.4, 4), k[2], "das", Vector3(0.55, 0, 0))

static func _belletje(d, k: Array, m: Dictionary) -> void:
	_ring(d, k[0], "band", 4.9, 1.15)
	var p := _borst(m, 2.4)
	var h: Vector3 = m["hang"]
	d._bol(p, Vector3(2.3, 2.3, 2.3), k[1], "bel")
	d._kleur(p + Vector3(1.8, 0, 0) + h * 1.1, Vector3(1.4, 0.65, 1.7), k[2], "bel")
	d._kleur(p + Vector3(1.8, 0, 0) + h * 1.9, Vector3(1.2, 1.1, 0.55), k[2], "bel")

static func _medaille(d, k: Array, m: Dictionary) -> void:
	var klein: bool = m.get("kort", 1.0) < 1.0
	var q := _borst(m, 0.0)
	var p := q + (m["hang"] as Vector3) * (4.2 * _past(d, m, q, 7.6) if not klein else 0.6)
	var r := 2.5 if not klein else 2.0
	_ring(d, k[0], "lint", 4.8, 0.75)
	for s: float in [-1.0, 1.0]: d._staf(Vector3(4.0, 0, s * 2.8 + 0.6), p, 0.95, 0.95, k[0], "lint", 0.2)
	d._blad(p + (m["hang"] as Vector3) * 0.9 + Vector3(0.7, 0, 0), m["hang"], Vector3(0, 0, 1), Vector3(r, r, 0.8), k[1], "munt")
	d._kleur(p + (m["hang"] as Vector3) * 0.9 + Vector3(1.5, 0, 0), Vector3.ONE * r * 0.5, k[2], "munt")

## Kralen of bloemen: om de hals heen, van voren lager.
static func _rij(d, k: Array, m: Dictionary, n: int, r: float, dik: float, zak: float, g: String) -> void:
	var h: Vector3 = m["hang"]
	for i in n:
		var q := rond(i, n, r)
		q += h * zak * pow(maxf(0.0, q.x / r), 1.4)
		if g == "bloem":
			d._bol(q, Vector3(dik, dik * 0.9, dik), k[i % 2], "bloem%d" % i)
			d._kleur(q + Vector3(q.x, 0, q.z).normalized() * dik + Vector3(0, dik * 0.3, 0), Vector3.ONE * dik * 0.55, k[2], "bloem%d" % i)
		else: d._bol(q, Vector3.ONE * dik, k[i % 3], "kraal%d" % (i % 4))

static func _kralen(d, k: Array, m: Dictionary) -> void: _rij(d, k, m, 14, 5.2, 1.3, 1.8, "kraal")
static func _slinger(d, k: Array, m: Dictionary) -> void: _rij(d, k, m, 11, 5.6, 1.9, 2.6, "bloem")

static func _kraag(d, k: Array) -> void:
	d._bus(Vector3(0.2, 0, 0), 1.1, 7.2, 7.2, k[0], "kraag", 0.9)
	for i in 16: d._kleur(rond(i, 16, 7.0), Vector3(2.2, 3.0, 0.5), k[1], "kraag", Vector3(0, -TAU * i / 16.0, 0))
	d._kleur(Vector3(0.2, 1.4, 0), Vector3(5.6, 0.9, 5.6), k[1], "kraag")

static func _sleutel(d, k: Array, m: Dictionary) -> void:
	_ring(d, k[0], "touw", 4.8, 0.6)
	var h: Vector3 = m["hang"]
	var klein: bool = m.get("kort", 1.0) < 1.0
	var q := _borst(m, 0.0)
	var l := _past(d, m, q, 9.6)
	var p := q + h * (3.0 * l if not klein else 0.2)
	for s: float in [-1.0, 1.0]: d._staf(Vector3(4.2, 0, s * 2.4 + 0.6), p, 0.6, 0.6, k[0], "touw")
	# op het portret ligt hij dwars, daar is geen plaats om te hangen
	var langs := h if not klein else (h * 0.25 + Vector3(0, 0, 1)).normalized()
	var opzij := Vector3(0, 0, 1) if not klein else h
	var o := p + (h if not klein else h * 1.6 - Vector3(0, 0, 2.6)) + Vector3(0.5, 0, 0)
	d._blad(o, langs, opzij, Vector3(1.9, 1.9, 0.8), k[1], "sleutel")
	d._kleur(o + Vector3(0.7, 0, 0), Vector3.ONE * 0.85, k[2], "sleutel")
	var e := 4.6 * maxf(l, 0.55) if not klein else 4.8
	d._staf(o + langs * 1.6, o + langs * e, 0.75, 0.75, k[1], "sleutel")
	for a: float in [e - 1.4, e]: d._staf(o + langs * a, o + langs * a + opzij * 1.7, 0.6, 0.6, k[1], "sleutel")

# ----------------------------------------------------------------------------- gezicht

## De poten van een bril, van naast het oog naar achter; de glazen zijn pixels, zie pixels().
static func _poten(d, k: Array, m: Dictionary) -> void:
	d._T = m["kop"]
	var c: Vector3 = m["hc"]
	for s: float in [-1.0, 1.0]:
		var a: Vector3 = m["oog"] * Vector3(1, 1, s)
		if s < 0.0: d._staf(a + Vector3(0.9, 0.3, 1.2), a * Vector3(1, 1, -1) + Vector3(0.9, 0.3, -1.2), 0.42, 0.42, k[0], "brug")
		d._staf(Vector3(a.x - 0.8, a.y + 0.3, s * (m["hr"].z + 0.1)), Vector3(c.x - 1.2, a.y + 0.7, s * (m["hr"].z + 0.5)), 0.45, 0.45, k[0], "poot%d" % s)

## Een band om de kop op de hoogte van de ogen, als verf op de vacht; `schuin` = aan de dichte kant hoger.
static func _band_om_kop(d, kl: Color, m: Dictionary, schuin := 0.0, tot := 11.0) -> void:
	d._T = m["kop"]
	d._kleur((m["hc"] as Vector3) + Vector3(tot - 12.0, (m["oog"] as Vector3).y - m["hc"].y + 0.8, 0), Vector3(12, 0.72, 14), kl, "kop", Vector3(schuin, 0, 0))

static func _duikbril(d, k: Array, m: Dictionary) -> void:
	_band_om_kop(d, k[1], m, 0.0, 3.4)
	var a: Vector3 = m["oog"]
	var z: float = m["hr"].z
	if _achter(d):                           # van achteren zie je alleen de pijp, tegen de zijkant van zijn kop
		var c: Vector3 = m["hc"]
		d._staf(Vector3(c.x + 0.2, a.y - 1.4, z + 1.0), Vector3(c.x - 0.2, a.y + 7.0, z + 0.9), 0.95, 0.95, k[0], "snorkel")
		d._staf(Vector3(c.x - 0.2, a.y + 7.0, z + 0.9), Vector3(c.x - 0.2, a.y + 8.4, z + 0.9), 1.0, 1.0, k[1], "snorkel")
		return
	# de snorkel, aan de dichte kant langs de kop omhoog
	var l := [Vector3(a.x + 1.0, a.y - 4.6, z - 0.4), Vector3(a.x - 0.6, a.y - 4.0, z + 1.4), Vector3(a.x - 2.4, a.y + 1.0, z + 1.6), Vector3(a.x - 3.0, a.y + 7.8, z + 1.6)]
	for i in 3: d._staf(l[i], l[i + 1], 0.95, 0.95, k[1] if i < 2 else k[0], "snorkel", 0.3)
	d._staf(l[3], l[3] + Vector3(-0.1, 1.4, 0), 1.0, 1.0, k[1], "snorkel")

static func _achter(d) -> bool: return d.get_meta("achter", false)

static func _wenkbrauwen(d, k: Array, m: Dictionary) -> void:
	if _achter(d): return
	for n: String in ["oog", "oog_ver"]:
		var a: Vector3 = m[n]
		var s := signf(a.z)
		d._staf(a + Vector3(0.5, 3.0, -s * 1.7), a + Vector3(0.1, 3.7, s * 0.4), 1.0, 1.25, k[0], "brauw" + n)
		d._staf(a + Vector3(0.1, 3.7, s * 0.4), a + Vector3(-1.2, 2.8, s * 2.6), 1.25, 0.6, k[0], "brauw" + n)

static func _rodeneus(d, k: Array, m: Dictionary) -> void:
	if _achter(d): return
	var n: Vector3 = m["neus"]
	d._bol(n + Vector3(0.7, 0.0, 0), Vector3(2.3, 2.3, 2.3), k[0], "neus")
	d._kleur(n + Vector3(1.9, 1.5, -0.8), Vector3.ONE * 0.75, k[1], "neus")

## Wat te klein is voor een vorm komt er in pixels op, na de ogen. Alleen van voren.
static func pixels(d, stuk: String, k: Array, img: Image, z: Dictionary, o: Vector2i, spiegel: bool, m: Dictionary) -> void:
	var N := preload("res://kleren/naald.gd")
	if m.is_empty(): return
	var t: Transform3D = m["kop"]
	var oog: Vector3 = t * (m["oog"] as Vector3)
	var ver: Vector3 = t * (m["oog_ver"] as Vector3)
	match stuk:
		"bril":
			var K := {"f": k[0], "g": Color(k[1], 0.45), "w": k[1]}             # het glas is een beetje licht, dan valt de bril ook op bruin op
			N.stempel(d, img, z, o, spiegel, ver, [".fffff.", "fgggwgf", "fggggwf", "fgggggf", "fgggggf", "fgggggf", "fgggggf", ".fffff."], K, true)
			N.stempel(d, img, z, o, spiegel, oog, [".ffffff.", "fggggwgf", "fgggggwf", "fggggggf", "fggggggf", "fggggggf", "fggggggf", ".ffffff."], K, true)
		"zonnebril":
			var K := {"f": k[0], "g": k[1], "w": k[2]}
			N.stempel(d, img, z, o, spiegel, ver, ["fffffff", "fgggwgf", "fgggggf", "fgwgggf", "fgggggf", ".fffff."], K, true)
			N.stempel(d, img, z, o, spiegel, oog, ["ffffffff", "fggggwgf", "fgggwggf", "fgwggggf", "fggggggf", ".ffffff."], K, true)
		"duikbril":
			var K := {"f": k[0], "w": k[2]}
			N.stempel(d, img, z, o, spiegel, ver, [".fffffff.", "fffffffff", "ff.....ff", "ff...w.ff", "ff..w..ff", "ff.....ff", "ff.....ff", "fffffffff", ".fffffff."], K, true)
			N.stempel(d, img, z, o, spiegel, oog, [".ffffffff.", "ffffffffff", "ff....w.ff", "ff...w..ff", "ff......ff", "ff......ff", "ff......ff", "ffffffffff", ".ffffffff."], K, true)
		"snor":                              # vlak onder zijn neus, zo breed als zijn snuit; zijn mond blijft eronder te zien
			var breed: float = m.get("snor", 0.8)
			var vorm := ["s.........s", "sssll.llsss", ".ssss.ssss."] if breed < 0.8 else ["s...........s", "ss.lll.lll.ss", ".sssss.sssss.", "..sss...sss.."]
			N.stempel(d, img, z, o, spiegel, t * ((m["neus"] as Vector3) + (m.get("snor_op", Vector3(1.6, 0.4, 0)) as Vector3)), vorm, {"s": k[0], "l": k[1]}, true)
		"ooglapje":
			N.stempel(d, img, z, o, spiegel, oog, [".kkkkkk.", "kkkkkkkk", "klkkkkkk", "klkkkkkk", "kkkkkkkk", ".kkkkkk.", "..kkkk.."], {"k": k[0], "l": k[1]}, true)
		"sproeten":
			var w: Vector3 = t * (m["wang"] as Vector3)
			N.stempel(d, img, z, o, spiegel, w, ["ss...ss", "ss...ss", ".......", "...ss..", "...ss.."], {"s": k[0]}, false, Vector2i(0, 0))
			N.stempel(d, img, z, o, spiegel, t * ((m["wang"] as Vector3) * Vector3(1.0, 1, -0.86)), ["ss.", "ss.", "...", ".ss", ".ss"], {"s": k[0]}, false, Vector2i(1, -1))
		"stervlek":
			N.stempel(d, img, z, o, spiegel, t * (m["wang"] as Vector3), ["...g...", "...g...", "ggglggg", ".ggggg.", "..ggg..", ".gg.gg.", ".g...g."], {"g": k[0], "l": k[1]}, false, Vector2i(0, 0))

# --------------------------------------------------------------------------------- rug

## Een lap over het lijf, van platte schijven die in elkaar vloeien. `rijen` = [x langs de rug, halve boog in radialen, hoe ver van het lijf].
static func _lap(d, m: Dictionary, g: String, rijen: Array, kl: Color, dik := 0.8, n := 5) -> void:
	for i in rijen.size():
		var q: Array = rijen[i]
		var r: float = m["R"] + q[2]
		var lang: float = 1.6 if rijen.size() < 2 else absf(rijen[mini(i + 1, rijen.size() - 1)][0] - rijen[maxi(i - 1, 0)][0]) / (2.0 if i > 0 and i < rijen.size() - 1 else 1.0) * 0.95
		for j in n:
			var a: float = lerpf(-q[1], q[1], j / (n - 1.0))
			var uit := Vector3(0, cos(a), sin(a))
			d._blad(Vector3(q[0], -m["R"], 0) + uit * r, Vector3(1, 0, 0), Vector3(0, -sin(a), cos(a)), Vector3(lang, r * q[1] / (n - 1.0) * 1.7 + 0.5, dik), kl, g, 1.4)

## Een mantel: smal in zijn nek en op zijn rug, met de zoom wijd over zijn staart. Zijn flanken en poten blijven vrij, anders is hij een ton.
static func _cape(d, k: Array, m: Dictionary) -> void:
	var l: float = m["l"]
	var s: float = m["s"]
	var rijen := [[l - 0.4, 0.80, 0.3], [l * 0.35, 0.74, 0.35], [-s * 0.25, 0.80, 0.5], [-s * 0.75, 0.92, 0.9], [-s * 1.12, 1.04, 1.5]]
	if m["op"]: rijen = [[l - 0.6, 1.4, 0.5], [l * 0.1, 1.3, 1.0], [-s * 0.5, 1.2, 1.7], [-s, 1.1, 2.6]]
	_lap(d, m, "cape", rijen, k[0])
	d._kleur(Vector3(-s * (1.36 if not m["op"] else 1.30), 0, 0), Vector3(1.0, 30, 30), k[1], "cape")        # een gouden zoom
	d._T = m["nek"]                          # een gouden boord om de hals
	d._bus(Vector3(0.1, -0.9, 0), 0.8, 5.2, 4.9, k[1], "boord", 0.7)

static func _deken(d, k: Array, m: Dictionary) -> void:
	var l: float = m["l"] * 0.55
	var s: float = m["s"] * 0.72
	var rijen := []
	for i in 4: rijen.append([lerpf(l, -s, i / 3.0), 1.5, 0.45])
	_lap(d, m, "deken", rijen, k[0], 0.75, 6)
	for i in 3: d._kleur(Vector3(lerpf(l, -s, i / 2.0), 0, 0), Vector3(0.7, 20, 20), k[1], "deken")
	for a: float in [-1.2, -0.42, 0.42, 1.2]: d._kleur(Vector3((l - s) * 0.5, -m["R"] + cos(a) * m["R"], sin(a) * m["R"]), Vector3(20, 4.0, 0.62), k[2], "deken", Vector3(a, 0, 0))

static func _rugzak(d, k: Array, m: Dictionary) -> void:
	var x := (m["l"] as float) * 0.10
	d._kleur(Vector3(x + 2.4, 0, 0), Vector3(0.62, 20, 20), k[1], "lijf")
	d._kleur(Vector3(x - 2.6, 0, 0), Vector3(0.62, 20, 20), k[1], "lijf")
	for z: float in [-2.0, 0.0, 2.0]:
		d._staf(Vector3(x - 2.6, 2.2, z), Vector3(x + 2.0, 2.2, z), 2.6, 2.6, k[0], "zak", 0.8)
	for z: float in [-1.8, 0.0, 1.8]: d._staf(Vector3(x + 1.4, 4.2, z), Vector3(x - 1.2, 4.9, z), 1.3, 1.1, k[1], "klep", 0.6)
	d._staf(Vector3(x - 2.0, 1.4, 4.4), Vector3(x + 1.2, 1.4, 4.4), 1.5, 1.5, k[1], "zijzak")
	# het opgerolde matje, dwars erboven
	d._staf(Vector3(x + 4.6, 2.4, -4.8), Vector3(x + 4.6, 2.4, 4.8), 1.9, 1.9, k[2], "mat")
	for z: float in [-2.6, 2.6]: d._kleur(Vector3(x + 4.6, 2.4, z), Vector3(4, 4, 0.55), k[1], "mat")
	d._kleur(Vector3(x + 4.6, 2.4, 6.4), Vector3(1.1, 1.1, 1.0), k[3], "mat")

## Vier vleugels: ze staan van zijn rug af, zodat je ze ook van voren ziet.
static func _vlinder(d, k: Array, m: Dictionary) -> void:
	var op: float = 1.0 if m["op"] else 0.0
	for s: float in [-1.0, 1.0]:
		var uit := Vector3(0, lerpf(0.86, 0.45, op), s * lerpf(0.52, 0.89, op)).normalized()
		var g := "vleugel%d" % s
		var a := (uit * 1.0 + Vector3(0.42, 0, 0)).normalized()
		var b := (uit * 1.0 + Vector3(-0.75, 0, 0)).normalized()
		d._blad(Vector3(0.6, 0.4, s * 0.8) + a * 5.6, a, Vector3(1, 0, 0), Vector3(5.8, 4.1, 0.6), k[0], g, 0.4)
		d._blad(Vector3(-0.6, 0.4, s * 0.8) + b * 3.8, b, Vector3(1, 0, 0), Vector3(4.2, 3.0, 0.6), k[2], g + "b", 0.0)
		d._kleur(Vector3(0.6, 0.4, s * 0.8) + a * 7.2, Vector3.ONE * 2.1, k[1], g)
		d._kleur(Vector3(-0.6, 0.4, s * 0.8) + b * 5.0, Vector3.ONE * 1.3, k[1], g + "b")
	d._staf(Vector3(-2.4, 0.5, 0), Vector3(2.4, 0.5, 0), 1.0, 1.0, k[2], "lijfje")

static func _schild(d, k: Array, m: Dictionary) -> void:
	var mid: float = (m["l"] - m["s"]) * 0.5
	var lang: float = (m["l"] + m["s"]) * 0.5
	var R: float = m["R"]
	d._bol(Vector3(mid, -R * 0.35, 0), Vector3(lang * 0.98, R * 0.35 + 3.2, R + 1.8), k[0], "schild")
	d._kleur(Vector3(mid, 0, 0), Vector3(20, 20, 0.45), k[1], "schild")
	for q in [[0.42, 0.55], [-0.42, 0.50], [0.0, 0.92]]:
		for s: float in [-1.0, 1.0]:
			var a: float = q[1]
			d._kleur(Vector3(mid + q[0] * lang, -R * 0.35 + cos(a) * (R * 0.35 + 3.2) * 0.95, s * sin(a) * (R + 1.8)), Vector3.ONE * 1.45, k[1], "schild")

static func _vlieger(d, k: Array, m: Dictionary) -> void:
	# een ruit die schuin op zijn rug staat, met de goede kant naar ons toe en een staart van strikjes; op zijn achterpoten hangt hij plat op zijn rug
	if not m["op"]: d._T = d._T * Transform3D(Basis(Vector3.RIGHT, 0.95), Vector3(0, 1.2, 0.6))
	var h := Vector3(-0.2, 2.6, 0.0)
	var a := Vector3(6.6, 3.6, 0)
	var b := Vector3(-6.4, 2.0, 0)
	if m["op"]: d._T = d._T * Transform3D(Basis.IDENTITY, Vector3(1.6, 0, 0))
	for s: float in [-1.0, 1.0]:
		var z := Vector3(1.8, 2.6, s * 5.4)
		for i in 7:
			var t := i / 6.0
			d._staf(z.lerp(h, 0.12), a.lerp(b, t), 0.55, 0.55, k[0] if (t < 0.45) == (s > 0.0) else k[1], "vlieger%d" % s, 0.6)
	d._staf(a, b, 0.7, 0.7, k[3], "lat")
	d._staf(Vector3(1.8, 3.2, -5.4), Vector3(1.8, 3.2, 5.4), 0.6, 0.6, k[3], "lat")
	var p := b
	for i in (2 if m["op"] else 3):         # staat hij rechtop, dan sleept de staart anders
		var q := p + Vector3(-1.7, 0.4 - i * 0.4, 1.2 if i % 2 == 0 else -1.0)
		d._staf(p, q, 0.4, 0.4, k[3], "touw")
		for s: float in [-1.0, 1.0]: d._bol(q + Vector3(0, 0.1, s * 1.1), Vector3(0.9, 0.9, 1.1), k[2 if i % 2 == 0 else 0], "strikje%d" % i)
		p = q

static func _opwinder(d, k: Array) -> void:
	d._staf(Vector3(0, -0.4, 0), Vector3(0, 4.0, 0), 1.1, 1.0, k[1], "as")
	d._bus(Vector3(0, 0.3, 0), 0.5, 2.0, 2.0, k[1], "as", 0.3)
	for s: float in [-1.0, 1.0]:
		var c := Vector3(0, 6.6, s * 2.9)
		for i in 10: d._staf(c + Vector3(0, sin(TAU * i / 10.0) * 2.0, cos(TAU * i / 10.0) * 2.2), c + Vector3(0, sin(TAU * (i + 1) / 10.0) * 2.0, cos(TAU * (i + 1) / 10.0) * 2.2), 0.95, 0.95, k[0], "vleugel%d" % s, 0.2)
	d._staf(Vector3(0, 3.6, 0), Vector3(0, 6.6, 0), 1.1, 1.1, k[0], "steel")

static func _raket(d, k: Array, m: Dictionary) -> void:
	if m["op"]: d._T = d._T * Transform3D(Basis(Vector3.UP, 0.42), Vector3(2.6, 0, 1.4))      # schuin, dan komt de neus naast zijn kop uit
	d._staf(Vector3(-4.6, 3.4, 0), Vector3(3.0, 3.4, 0), 3.1, 3.1, k[0], "koker")
	d._staf(Vector3(3.8, 3.4, 0), Vector3(8.4, 3.4, 0), 3.2, 0.5, k[1], "neus")
	d._bol(Vector3(-0.6, 5.6, 1.7), Vector3(2.1, 1.5, 2.1), k[1], "raam", 0.0, Vector3(0.65, 0, 0))
	d._kleur(Vector3(-0.6, 6.4, 2.4), Vector3(1.35, 1.6, 1.35), k[5], "raam")
	d._kleur(Vector3(-3.8, 3.4, 0), Vector3(0.75, 9, 9), k[1], "koker")
	for a: float in [0.6, 2.54, PI * 1.5]:
		var u := Vector3(0, sin(a), cos(a))
		d._blad(Vector3(-5.4, 3.4, 0) + u * 3.5, u + Vector3(-0.5, 0, 0), Vector3(1, 0, 0), Vector3(2.8, 2.1, 0.6), k[1], "vin%d" % int(a * 10))
	d._staf(Vector3(-7.6, 3.4, 0), Vector3(-10.4, 3.4, 0), 1.9, 0.4, k[3], "vuur")
	d._staf(Vector3(-7.4, 3.4, 0), Vector3(-9.0, 3.4, 0), 2.1, 1.0, k[3], "vuur")
	d._kleur(Vector3(-7.6, 3.4, 0), Vector3(1.4, 4, 1.4), k[2], "vuur")
	d._kleur(Vector3(1.4, 0, 0), Vector3(0.6, 20, 20), k[4], "lijf")
	d._kleur(Vector3(-3.4, 0, 0), Vector3(0.6, 20, 20), k[4], "lijf")

# --------------------------------------------------------------------------------- aflevering 4

## De slaapmuts van Tuur: nachtblauw met sterretjes, en aan de punt een grote gele ster in plaats van een bol.
static func _muts_ster(d, k: Array) -> void:
	d._bus(Vector3(0, 0.1, 0), 1.1, 5.2, 5.0, k[1], "boord", 1.0)
	var l := [Vector3(0, 1.4, 0), Vector3(-0.8, 5.2, 1.0), Vector3(-3.0, 7.0, 4.2), Vector3(-4.6, 4.8, 7.4)]
	var r := [4.6, 3.6, 2.4, 1.3]
	for i in 3: d._staf(l[i], l[i + 1], r[i], r[i + 1], k[0], "muts", 1.0)
	for q in [Vector3(3.6, 3.4, 1.2), Vector3(1.2, 4.6, 3.4), Vector3(1.8, 6.4, -1.2), Vector3(-1.6, 8.0, 3.6), Vector3(-3.6, 5.0, -1.0)]: d._kleur(q, Vector3.ONE * 0.9, k[2], "muts")
	_puntster(d, k[2])

## Door Komma gevouwen: een band wit papier met scherpe punten, en daarop met potlood twee strepen en in elke punt een rondje.
static func _kroon_papier(d, k: Array) -> void:
	d._bus(Vector3(0, 1.0, 0), 1.9, 4.9, 5.1, k[0], "kroon", 0.25)
	d._kleur(Vector3(0, 3.4, 0), Vector3(4.2, 1.4, 4.2), k[2], "kroon")
	for i in 7:
		var q := rond(i, 7, 5.0, 2.0)
		var om := Vector3(-q.z, 0, q.x).normalized()
		for j in 5:                                # een punt van stroken, elke strook smaller
			var h := Vector3(q.x * 0.03 * j, 1.05 * j, q.z * 0.03 * j)
			d._staf(q + h - om * (2.0 - j * 0.46), q + h + om * (2.0 - j * 0.46), 0.55, 0.55, k[0], "punt%d" % i, 0.5)
		d._kleur(q * Vector3(1.13, 1, 1.13) + Vector3(0, 1.6, 0), Vector3(0.85, 0.85, 0.85), k[1], "punt%d" % i)
	for y: float in [0.0, 1.9]: d._kleur(Vector3(0, y, 0), Vector3(9, 0.36, 9), k[1], "kroon")

## Een vilten hoed met op de rand een koperen kijkertje. Loopt hij, dan schuift het uit.
static func _hoed_kijker(d, k: Array) -> void:
	d._bus(Vector3(0, 0, 0), 0.55, 7.2, 6.8, k[0], "rand", 0.45)
	d._bus(Vector3(-0.2, 2.6, 0), 2.6, 4.7, 3.7, k[0], "bol", 1.6)
	d._kleur(Vector3(0, 1.2, 0), Vector3(9, 0.9, 9), k[1], "bol")
	d._kleur(Vector3(-0.2, 5.6, 0), Vector3(1.4, 1.0, 2.6), k[1], "bol")
	var uit: float = 1.0 if int(d.p.get("stap", 0)) > 0 or d.p.get("zweef", 0) else 0.0
	var a := Vector3(1.0, 2.2, 5.6)
	var r := Vector3(1.0, 0.16, 0.10).normalized()
	d._staf(a - r * 2.0, a + r * 2.0, 1.7, 1.8, k[2], "kijker")
	d._staf(a + r * 2.0, a + r * (4.2 + uit * 3.6), 1.45, 1.45, k[2], "kijker2")
	d._kleur(a + r * 2.2, Vector3(0.6, 3, 3), k[3], "kijker")
	d._bol(a + r * (4.8 + uit * 3.6), Vector3(0.9, 1.9, 1.9), k[3], "kijkrand")
	d._kleur(a + r * (6.0 + uit * 3.6), Vector3(1.0, 1.35, 1.35), k[4], "kijkrand")

## Waar omlaag en naar achteren is, in het stelsel van zijn rug.
static func _wereld(d, v: Vector3) -> Vector3: return (d._T.basis.inverse() * v).normalized()

## Een stok over zijn schouder met een stallantaarn eraan. Het licht zelf maakt het spel.
static func _lantaarn(d, k: Array, m: Dictionary) -> void:
	var op: bool = m["op"]
	var laag := _wereld(d, Vector3(0, -1, 0))
	var a := Vector3(m["l"] * 0.9, 0.4, 2.8)
	var b := Vector3(-m["s"] * 0.95, 8.4, 3.6)
	if op: a = Vector3(m["l"] * 0.7, 2.0, 4.4); b = Vector3(m["l"] + 4.6, 8.2, 5.2)
	if m["lig"]: a = Vector3(m["l"], 0.6, 2.8); b = Vector3(-m["s"] * 0.8, 3.4, 3.6)
	d._staf(a, b, 0.62, 0.55, k[0], "stok")
	var h := b + laag * 1.6
	if m["lig"]: h = b + laag * 0.4
	d._staf(b, h, 0.45, 0.45, k[1], "haak")
	var t: Transform3D = d._T
	d._T = Transform3D(Basis.IDENTITY, t * h)
	d._bus(Vector3(0, -0.6, 0), 0.9, 2.5, 1.0, k[1], "kap", 0.4)
	d._bus(Vector3(0, -3.4, 0), 2.1, 2.3, 2.3, k[2], "glas", 0.5)
	d._kleur(Vector3(0, -3.9, 0), Vector3(3, 1.0, 3), k[3], "glas")
	for i in 4: d._staf(rond(i, 4, 2.3, -1.4), rond(i, 4, 2.3, -5.4), 0.28, 0.28, k[1], "spijl%d" % i)
	d._bus(Vector3(0, -5.8, 0), 0.6, 2.7, 2.7, k[1], "voet", 0.3)
	d._T = t

## Twee geruite sloffen aan een touwtje over zijn rug: een grote en een kleine, ze horen niet bij elkaar.
static func _sloffen(d, k: Array, m: Dictionary) -> void:
	var R: float = m["R"]
	var laag := _wereld(d, Vector3(0, -1, 0))
	var voor := _wereld(d, Vector3(1, 0, 0.25))
	d._kleur(Vector3(-0.6, 0, 0), Vector3(0.55, 20, 20), k[3], "lijf")
	d._staf(Vector3(-0.6, 0.6, -1.6), Vector3(-0.6, 0.6, 1.6), 0.9, 0.9, k[3], "knoop")
	for i in 2:
		var g := 1.20 if i == 0 else 0.84
		var x := -4.0 if i == 0 else 3.4
		var a := Vector3(-0.6, 0.5, 1.4 if i == 0 else 1.0)
		var q := Vector3(x, -R * (0.70 if i == 0 else 0.25), R + (2.4 if i == 0 else 1.6))
		if m["op"]: q = Vector3(-1.8 if i == 0 else 2.4, -R * 0.30, R + 2.2)
		d._staf(a, q - laag * 0.6, 0.45, 0.45, k[3], "touwtje%d" % i)
		var n := "slof%d" % i
		var t: Transform3D = d._T
		d._T = Transform3D(d._vlak(t.basis * voor, t.basis * -laag), t * (q + laag * 1.6 * g))
		d._staf(Vector3(-2.0, -0.5, 0) * g, Vector3(2.2, -0.5, 0) * g, 1.7 * g, 1.9 * g, k[0], n, 0.4)
		d._bol(Vector3(1.6, 0.7, 0) * g, Vector3(2.8, 2.0, 2.2) * g, k[0], n, 0.5)
		d._bol(Vector3(-1.7, 1.3, 0) * g, Vector3(1.9, 0.9, 1.9) * g, k[1], n + "boord")                 # een lichte rand om de opening
		d._kleur(Vector3(-1.7, 2.2, 0) * g, Vector3(1.1, 0.9, 1.1) * g, k[4], n + "boord")
		for x2: float in [0.8, 3.0]: d._kleur(Vector3(x2 * g, 0, 0), Vector3(0.45, 9, 9), k[2], n)          # ruiten, in een donkerder rood
		d._kleur(Vector3(0, 0.7 * g, 0), Vector3(9, 0.45, 9), k[2], n)
		d._kleur(Vector3(0, -2.3 * g, 0), Vector3(9, 0.9, 9), k[1], n)
		d._T = t

## Een drakenstaart van stof aan een lint om zijn middel: hij krult naast zijn eigen staart omlaag en weer op, met gele stekels.
static func _staart_draak(d, k: Array, m: Dictionary) -> void:
	var s: float = m["s"]
	var x := -s * 0.62
	d._kleur(Vector3(x, 0, 0), Vector3(0.85, 30, 30), k[2], "lijf")
	for z: float in [-1.0, 1.0]: d._bol(Vector3(x, 0.8, z * 1.5), Vector3(1.0, 0.8, 1.4), k[2], "strik")
	var a: Vector3 = d._T * Vector3(-s * 0.95, -0.6 if not m["op"] else 0.6, 1.6)
	d._T = Transform3D.IDENTITY
	var vrij := a.y - 1.8                                         # zoveel ruimte is er tot de grond
	if a.y > 30.0: vrij = 5.0
	var f: float = 0.80 if m["R"] > 3.9 else 0.70
	var l := [a, a + Vector3(-3.2, -minf(vrij, 2.0), 1.6) * f, a + Vector3(-6.8, -minf(vrij, 4.2), 2.8) * f, a + Vector3(-10.2, -minf(vrij, 2.4), 3.2) * f, a + Vector3(-11.6, 2.4, 3.4) * f]
	var r := [2.6, 2.3, 1.8, 1.3, 0.8].map(func(q: float) -> float: return q * (f + 0.12))
	for i in 4: d._staf(l[i], l[i + 1], r[i], r[i + 1], k[0], "drakenstaart", 1.0)
	for i in 4:
		var q: Vector3 = (l[i] as Vector3).lerp(l[i + 1], 0.55)
		var w: float = lerpf(r[i], r[i + 1], 0.55)
		var n: Vector3 = Vector3(-0.35, 1, 0) if i < 3 else Vector3(-1, 0.3, 0)
		d._staf(q + n.normalized() * w * 0.6, q + n.normalized() * (w + 1.9), 1.15, 0.3, k[1], "stekel%d" % i)
	var e: Vector3 = l[4]
	d._blad(e + Vector3(-0.2, 1.4, 0), Vector3(-0.2, 1, 0), Vector3(1, 0, -0.6), Vector3(1.9, 1.7, 0.8), k[1], "punt")

## De mantel, met sterren erop.
static func _mantel_ster(d, k: Array, m: Dictionary) -> void:
	var t: Transform3D = d._T
	_cape(d, [k[0], k[1]], m)
	d._T = t
	var l: float = m["l"]
	var s: float = m["s"]
	var R: float = m["R"] + (1.4 if not m["op"] else 2.4)
	for q in [[l * 0.45, -0.5], [l * 0.35, 0.42], [-s * 0.1, 0.0], [-s * 0.32, 0.72], [-s * 0.36, -0.62], [-s * 0.66, 0.24], [-s * 0.95, 0.80], [-s * 0.98, -0.36]]:
		var a: float = q[1] * (1.0 if not m["op"] else 1.4)
		d._kleur(Vector3(q[0], -m["R"] + cos(a) * R, sin(a) * R), Vector3(0.85, 1.5, 0.85), k[2], "cape")
