# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/portret.gd"
## Komma op zijn portret zonder kleren, en wat er op dat portret voor een kledingstuk langs gaat: zijn kin voor een sjaal, zijn potlood voor een hoed,
## zijn poot (bij `denkt`) voor alles.
const RIEM := {"kl": Color("#A9744C")}
var stap: Array = []               ## het vel na: lijf, kop, potlood, poot

static func komma(gevoel_: String, mond_: String, riem := false) -> RefCounted:
	var q := new()
	q.kind = "muis"
	q.d = Doek.new()
	q.C = Gasten.palet("muis")
	q.gevoel = gevoel_
	q.mond = int(mond_) if mond_ != "dicht" else 0
	q.dicht = mond_ == "dicht"
	q.oor = STAND[gevoel_]["oor"]
	q.open_ = ([3.0, 6.0, 8.5] if gevoel_ == "lacht" else [0.0, 3.5, 7.0])[q.mond]
	q._maak(riem, float(STAND[gevoel_]["dy"]))
	return q

func _maak(riem: bool, zak: float) -> void:
	_lijf_muis()
	if riem: Kleren.teken(d, self, MATEN[kind], [[["riem", RIEM]]], "lijf")
	stap.append(d.kl.duplicate())
	d.dy = zak
	_muis(MATEN[kind])
	stap.append(d.kl.duplicate())
	Kleren.teken(d, self, MATEN[kind], [[["potlood", {}]]], "voor")
	stap.append(d.kl.duplicate())
	if gevoel == "denkt": _poot()
	stap.append(d.kl.duplicate())

## Zit hier iets voor een stuk van dit soort?
func ervoor(x: int, y: int, soort: String) -> bool:
	var i := y * Doek.B + x
	for s in range(1 if soort == "hals" else 2, 4): if stap[s][i] != stap[s - 1][i]: return true
	return false
