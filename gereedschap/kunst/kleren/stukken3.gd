# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleren van aflevering 3, zoals stukken.gd (daar staat wat d, k en m zijn): een mus, de groene broek, de want als jas en de sjaal van de zussen.
const Stukken := preload("res://kleren/stukken.gd")

static func doe(d, stuk: String, k: Array, m: Dictionary) -> void:
	match stuk:
		"mus": _mus(d, k, m)
		"broek_kop": _broek(d, k, m)
		"k_want": _want(d, k, m)
		"sjaal_mouw": _sjaal_mouw(d, k, m)

## Een mus die op je kop zit alsof het een tak is. k: rug, vleugel, borst, kruin, snavel, oog.
static func _mus(d, k: Array, m: Dictionary) -> void:
	d._T = d._T * d._stelsel(Vector3(1.7, 1.9, 0), 0.0, -0.30) * Transform3D(Basis.from_scale(Vector3.ONE * (0.92 if m.get("kort", 1.0) < 1.0 else 0.98)), Vector3.ZERO)
	for s: float in [-1.0, 1.0]: d._staf(Vector3(0.4, 0.2, s * 1.5), Vector3(2.2, 0.3, s * 1.8), 0.55, 0.5, k[4], "poot%d" % s)
	d._blad(Vector3(-5.8, 4.2, 0), Vector3(-1, 0.45, 0), Vector3(0, 0, 1), Vector3(3.0, 1.4, 0.7), k[1], "staart")
	d._bol(Vector3(-0.6, 3.6, 0), Vector3(4.3, 3.4, 3.4), k[0], "mus", 1.4, Vector3(0, 0, 0.26))
	d._kleur(Vector3(2.4, 2.4, 0), Vector3(3.4, 3.2, 3.8), k[2], "mus")
	var lijf: Transform3D = d._T
	d._T = lijf * d._stelsel(Vector3(2.0, 7.1, 0), 0.0, 0.55, 0.12)
	d._bol(Vector3.ZERO, Vector3(3.2, 3.0, 3.2), k[0], "mus", 1.2)
	d._kleur(Vector3(-0.8, 2.6, 0), Vector3(3.2, 1.8, 2.3), k[3], "mus")
	d._kleur(Vector3(1.6, -0.9, 0), Vector3(2.2, 1.7, 3.6), k[2], "mus")
	d._staf(Vector3(2.8, -0.1, 0), Vector3(4.7, -0.4, 0), 1.0, 0.35, k[4], "snavel")
	for s: float in [-1.0, 1.0]: d._bol(Vector3(2.3, 0.8, s * 1.8), Vector3(0.8, 1.0, 0.8), k[5], "oogje%d" % s)
	d._T = lijf
	for s: float in [-1.0, 1.0]:
		d._blad(Vector3(-1.4, 4.0, s * 3.1), Vector3(-1, 0.1, 0), Vector3(0, 1, 0), Vector3(3.3, 1.9, 0.8), k[1], "vleugel%d" % s)

## De lange broek van de waslijn: de band om je kop, de pijpen als twee slappe oren. k: stof, zoom, knoop.
static func _broek(d, k: Array, _m: Dictionary) -> void:
	d._bol(Vector3(-0.2, 1.0, 0), Vector3(4.9, 3.5, 5.0), k[0], "broek", 0.8)
	d._bus(Vector3(0, 0.2, 0), 1.2, 5.3, 5.2, k[1], "band", 0.9)
	d._bol(Vector3(5.2, 0.4, 0), Vector3(0.7, 1.0, 1.0), k[2], "knoop")
	for s: float in [-1.0, 1.0]:
		var l := [Vector3(-0.2, 3.0, s * 1.9), Vector3(-0.4, 7.0, s * 3.2), Vector3(-0.2, 8.0, s * 5.6), Vector3(0.6, 5.0, s * 8.0), Vector3(1.4, 0.6, s * 9.0)]
		var r := [1.9, 1.8, 1.75, 1.8, 2.0]
		var g := "pijp%d" % s
		for i in 4: d._staf(l[i], l[i + 1], r[i], r[i + 1], k[0], g, 0.8)
		for q in [l[1] + Vector3(1.7, 0.4, s * 0.8), l[2] + Vector3(1.2, -0.6, s * 1.6), l[3] + Vector3(1.8, -0.6, s * 0.6)]: d._kleur(q, Vector3.ONE * 0.6, k[1], g)
		d._kleur(l[4] + Vector3(0, -0.9, 0), Vector3(4, 1.4, 4), k[1], g)

## Een gele want als jas, voor Komma: zijn kop komt door de duim, de boord zit om zijn middel. k: wol, boord, hart.
static func _want(d, k: Array, m: Dictionary) -> void:
	if m.get("kort", 1.0) < 1.0:
		d._bol(Vector3(0, -6.4, 0), Vector3(5.7, 7.4, 6.1), k[0], "want")
		d._bol(Vector3(0.2, -1.0, 0), Vector3(5.4, 2.4, 5.4), k[0], "duim")
		d._bus(Vector3(0.2, 1.3, 0), 0.9, 5.4, 5.2, k[1], "rand", 0.8)
		return
	var t: Transform3D = d._T
	var R: float = m["R"]
	var l: float = m["l"]
	var s: float = m["s"]
	d._T = m["rug"]
	var tot := -s * (0.30 if m["op"] else 0.7)
	d._staf(Vector3(l, -R, 0), Vector3(tot, -R, 0), R + 0.5, R + 1.0, k[0], "want", 1.0)
	for i in 10:                                       # de boord: ribbels om zijn middel
		var a := TAU * i / 10.0
		var q := Vector3(tot - 0.8, -R + cos(a) * (R + 0.2), sin(a) * (R + 0.2))
		d._staf(q, q + Vector3(-1.1, 0, 0), 1.0, 1.0, k[1], "boord", 0.5)
	d._kleur(Vector3(tot * 0.2 + l * 0.3, 1.0, 0), Vector3(1.5, 2.0, 1.5), k[2], "want")
	d._T = t
	d._bol(Vector3(0.2, -0.2, 0), Vector3(4.9, 1.9, 4.9), k[0], "duim")

## De sjaal van de twee zussen: aan een kant een kort eind, en aan de andere kant een hele mouw, met een elleboog en een boordje. k: wol, streep, schaduw.
static func _sjaal_mouw(d, k: Array, m: Dictionary) -> void:
	var om := 6.7 if m.get("R", 9.0) < 3.5 else 5.9       # de wangen van Komma hangen over een dunne sjaal heen
	d._bol(Vector3(0.3, 0.2 if om < 6.0 else -0.5, 0), Vector3(om, 2.2 if om < 6.0 else 2.5, om), k[0], "sjaalband")
	for i in 5: d._kleur(Vector3.ZERO, Vector3(9, 9, 0.72), k[1], "sjaalband", Vector3(0, i * PI / 5.0 + 0.2, 0))
	if m["lig"]: return
	var a := Vector3(2.6, -0.6, 5.0)
	var h: Vector3 = m["hang"]
	var klein: bool = m.get("kort", 1.0) < 1.0
	var past: float = 0.55 if klein else Stukken._past(d, m, a, 12.5)
	var e := a + h * 4.4 * past + Vector3(0.2, 0, 1.8)       # de elleboog
	var p := e + h * 4.4 * past + Vector3(1.6, 0, 0.2)
	d._staf(a, e, 1.5, 1.6, k[0], "mouw", 0.3)
	d._staf(e, p, 1.6, 1.85, k[0], "mouw", 0.3)
	var u := (p - e).normalized()
	d._staf(p + u * 0.6, p + u * 1.5, 1.6, 1.6, k[1], "boordje", 0.2)
	d._bol(p + u * 2.6, Vector3(1.05, 0.8, 1.05), k[2], "gat")
	if klein: return
	var b := Vector3(4.2, -0.8, -1.6)
	d._staf(b, b + h * 3.6 * past, 1.3, 1.45, k[0], "eind", 0.2)
	d._staf(b + h * 3.9 * past, b + h * 4.7 * past, 1.4, 1.4, k[1], "eind", 0.2)
