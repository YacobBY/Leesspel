# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## Een ding uit gladde vormen, in dezelfde tekenwijze als de lopers: `rondding.gd`.new().maak(func(r): r._bol(...)). Elke vorm in een groep; "kop" moet erbij zijn.
var _f: Callable
func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}
func vorm() -> void:
	C = {"l": Color.WHITE}
	_f.call(self)
func maak(f: Callable) -> Art.Plaat:
	_f = f
	_van = "-"
	return plaat("ding", 0)
