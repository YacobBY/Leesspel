# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/leven.gd"
## Los beeld van aflevering 4. Voor een plek: `const Fig := preload("res://kern/figuren4.gd")` en in tabel() `.merged(Fig.tabel())`; elk model neemt {"beeld": k}.
##   vos_knuffel   de knuffel Vos, slap, met een knoopoog en een lapje op zijn buik: 0 op zijn rug in de sneeuw, 1 zittend; {"r": 3} = andere kant op
## De draak in zijn toren kan ook glad: `load("res://kern/dier.gd").laad("draak").plaat("kijk", 0)` (of slaaptA, zit, blaastB).
const VOS := Color("#EE8B50")
const VOS_D := Color("#8A5546")
const VOS_L := Color("#FFF3E2")

static func tabel() -> Dictionary: return {"vos_knuffel": vos_p}

static func vos_p(p := {}) -> Art.Plaat:
	var ik = load("res://kern/figuren4.gd").new()
	ik.naam = "vosje"
	ik.groot = float(p.get("maat", 1.0))
	return ik.plaat(["lig", "zit"][int(p.get("beeld", 0))], int(p.get("r", 0)))

func vosje() -> void:
	var ligt := doet == "lig"
	_lijf(0.45, 0.0)
	if ligt: _T = _basis * Transform3D(Basis(Vector3.BACK, 1.12), Vector3(1.2, 2.4, 0))
	else: _T = _basis * Transform3D(Basis(Vector3.BACK, 0.12), Vector3(0, 0.4, 0))
	var t := _T
	# staart en slappe poten
	_staf(Vector3(-2.0, 1.4, 1.0), Vector3(-3.6, 1.0, 4.6), 1.2, 2.2, VOS, "staart")
	_staf(Vector3(-3.6, 1.0, 4.6), Vector3(-2.6, 1.2, 7.4), 2.1, 0.9, VOS_L, "staart")
	_paar(func(s: float):
		_staf(Vector3(1.2, 1.6, s * 2.0), Vector3(5.4, 0.9 if s > 0.0 else 1.6, s * 3.4), 1.3, 1.2, VOS, "been%d" % s)
		_bol(Vector3(5.8, 1.2 if s > 0.0 else 1.9, s * 3.5), Vector3(1.3, 1.6, 1.4), VOS_D, "been%d" % s))
	_bol(Vector3(0, 4.0, 0), Vector3(3.0, 3.9, 3.2), VOS, "lijf")
	_kleur(Vector3(3.0, 3.8, 0), Vector3(2.0, 2.9, 2.0), VOS_L, "lijf")
	_kleur(Vector3(2.8, 3.2, 1.7), Vector3(1.9, 1.3, 1.2), Palet.BLAUW[2], "lijf")                       # het lapje
	_paar(func(s: float): _staf(Vector3(0.6, 6.4, s * 2.6), Vector3(2.2, 3.8 if s > 0.0 else 5.8, s * 5.2), 1.1, 1.0, VOS, "arm%d" % s))
	_T = t * _stelsel(Vector3(0.4, 9.6, 0), 0.10, 0.10, 0.24)
	_paar(func(s: float):
		_staf(Vector3(-0.4, 2.6, s * 2.6), Vector3(-0.8, 5.4 if s < 0.0 else 4.0, s * (3.6 if s < 0.0 else 5.4)), 1.7, 0.6, VOS, "oor%d" % s)
		_kleur(Vector3(-0.8, 5.6 if s < 0.0 else 4.0, s * (3.6 if s < 0.0 else 5.6)), Vector3(1.4, 1.3, 1.4), VOS_D, "oor%d" % s))
	_bol(Vector3.ZERO, Vector3(3.9, 3.5, 4.5), VOS, "kop")
	_bol(Vector3(3.4, -1.0, 0), Vector3(2.2, 1.6, 2.1), VOS_L, "kop", 0.6)
	_paar(func(s: float): _kleur(Vector3(2.6, -1.8, s * 3.0), Vector3(2.4, 1.7, 2.0), VOS_L, "kop"))
	_stip(Vector3(5.4, -0.3, 0), ["XX", "XX"])
	_stip(Vector3(3.5, 0.9, 2.3), [".bb.", "bwXb", "bXwb", ".bb."], {"b": Palet.BLAUW[4], "w": GLANS})      # zijn ene knoopoog
	_stip(Vector3(3.5, 0.9, -2.3), [".X.", "X.X"])                                                         # het andere is een steekje
	_stip(Vector3(5.0, -2.0, 0.2), ["X..X", ".XX."], {"X": VOS_D})                                       # de gestikte lach
	_terug()
