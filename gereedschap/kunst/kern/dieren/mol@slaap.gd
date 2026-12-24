# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol.gd"
## Stoer die in zijn slaap loopt (aflevering 4: "het kleintje", en als hij in de grond zakt "de mol"). Dezelfde mol als mol.gd, met een geel-blauw
## gestreepte slaapmuts met een gele pompon over zijn helm, een lichtblauw nachthemd met twee knopen, en zijn ogen altijd dicht.
## Eigen houdingen: leestA/B (een brief op zijn kop voor zijn neus), geeftA/B (houdt iets voor zich; `bek` = waar), pootA/B (steekt een poot uit),
## tikA/B (hij buigt voorover en zijn muts zakt op zijn rug: zijn helm met de deuk tikt tegen de slaapsteen).
## Zijn portret is `mol` met het gevoel `slaap`.
const HEMD := Color("#B5D8F2")
const HEMD_D := Color("#8DBCE4")
const GEEL := Color("#F6CB63")
const BLAUW := Color("#5F8AC4")
const BOL := Color("#EDB952")
const WIT := Color("#FFFDF6")

func gegevens() -> Dictionary:
	var g := super()
	g["loop"] = [0.7, 0.40, 1.2]
	g["plek"] = "molen"
	g["eigen"] = {
		"leestA": _h({"brief": 1}), "leestB": _h({"brief": 2, "hy": -1}),
		"geeftA": _h({"doet": "geeft", "k": 0}), "geeftB": _h({"doet": "geeft", "k": 1, "hx": 1}),
		"pootA": _h({"poot": 1, "hy": 1}), "pootB": _h({"poot": 1}),
		"tikA": _h({"hy": -4, "muts": 1}), "tikB": _h({"hy": -5, "hx": 1, "muts": 1}),
	}
	return g

func model() -> void:
	p["oog"] = 3                                                # hij slaapt de hele tijd
	for n in ["knoop1", "knoop2"]: _punt[n] = Vector3(0, -40, 0)
	super()

func _staat() -> void:
	super()
	var brief := int(p.get("brief", 0))
	if brief == 0: return
	var kopT := _T
	_T = _stelsel(Vector3(0, 5.2, 0), 0.02)
	_wijs("brief", Vector3(10.6, 7.6 - (brief - 1) * 0.5, -1.0))
	_ruim.append(_punt["brief"] + Vector3(4, 4, -4))
	_ruim.append(_punt["brief"] + Vector3(4, -4, 4))
	_T = kopT

## Het nachthemd: een klok.
func _romp() -> void:
	_bus(Vector3(-0.2, 2.5, 0), 4.6, 5.8, 3.8, HEMD, "lijf", 1.8)
	_kleur(Vector3(-0.2, -2.2, 0), Vector3(12, 0.9, 12), HEMD_D, "lijf")
	_kleur(Vector3(1.2, 7.0, 0), Vector3(5.4, 0.9, 5.4), WIT, "lijf")
	_wijs("rug", Vector3(-5.0, 4.6, 0))
	_wijs("knoop1", Vector3(4.4, 4.2, 0.4))
	_wijs("knoop2", Vector3(5.2, 1.2, 0.4))

func _romp_lig(adem: float) -> void: _bol(Vector3(-2.0, 3.6 + adem * 0.5, 0), Vector3(6.2, 4.0 + adem, 5.8), HEMD, "lijf")

func _arm(s: Vector3, h: Vector3, g: String, doet := "") -> void:
	if int(p.get("brief", 0)) > 0: h = Vector3(8.4, 5.4, -4.4) if g == "arm_ver" else Vector3(4.6, 2.0, 6.0)
	super(s, h, g, doet)
	var r := (h - s).normalized()
	_staf(s, h - r * 1.9, 2.1, 2.2, HEMD, g)
	_staf(h - r * 1.9, h - r * 1.4, 2.3, 2.3, HEMD_D, g)

## Zijn helm, met de slaapmuts erover: die zakt naar achteren en opzij.
func _helm() -> void:
	super()
	if int(p.get("muts", 0)) > 0:                               # de muts hangt op zijn rug: zo zie je de helm en de deuk
		_bus(Vector3(-4.6, 1.2, 0), 1.6, 2.6, 4.4, GEEL, "boord", 0.8)
		var m := [Vector3(-5.4, 0.6, 0), Vector3(-7.0, -1.2, -1.4), Vector3(-7.4, -4.0, -3.2), Vector3(-7.0, -6.8, -4.8)]
		var q := [3.6, 3.0, 2.2, 1.2]
		for i in 3:
			for j in 2: _staf(m[i].lerp(m[i + 1], j * 0.5), m[i].lerp(m[i + 1], j * 0.5 + 0.5), lerpf(q[i], q[i + 1], j * 0.5), lerpf(q[i], q[i + 1], j * 0.5 + 0.5), BLAUW if j == 0 else GEEL, "muts", 0.4)
		_bol(Vector3(-6.8, -8.4, -5.4), Vector3(2.0, 2.0, 2.0), BOL, "pompon")
		return
	_bus(Vector3(-0.2, 2.4, 0), 0.9, 5.0, 4.7, GEEL, "boord", 0.8)
	var l := [Vector3(-0.3, 3.2, 0), Vector3(-1.2, 6.2, 1.2), Vector3(-3.2, 7.4, 4.2), Vector3(-4.6, 4.8, 7.0)]
	var r := [4.4, 3.4, 2.3, 1.2]
	for i in 3:
		for j in 2: _staf(l[i].lerp(l[i + 1], j * 0.5), l[i].lerp(l[i + 1], j * 0.5 + 0.5), lerpf(r[i], r[i + 1], j * 0.5), lerpf(r[i], r[i + 1], j * 0.5 + 0.5), BLAUW if j == 0 else GEEL, "muts", 0.4)
	_bol(Vector3(-4.9, 2.8, 7.8), Vector3(2.0, 2.0, 2.0), BOL, "pompon")

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"g": WIT, "G": Color("#C9DDF0"), "w": WIT, "W": Color("#E6D3B8"), "k": Color("#A99CA6"), "p": Color("#E98A9E")}
	for n in ["knoop1", "knoop2"]: _erop(img, z, n, ["gg", "gG"], K, o, spiegel)
	if int(p.get("brief", 0)) > 0: _erop(img, z, "brief", ["wwwwwwwwwWW", "wkkkkkwkkwW", "wwwwwwwwwwW", "wkkkwkkkkwW", "wwwwwwwwwwW", "wwpwkkkkkwW", "wwwwwwwwwwW", "WWWWWWWWWWW"], K, o, spiegel, Vector2i.ZERO, true)
