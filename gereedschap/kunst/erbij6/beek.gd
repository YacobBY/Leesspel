# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in aflevering 6 op plekken/beek bij komt: de vracht van wie daar staat (_vracht.gd), naast `gast`.
const M := preload("res://erbij6/_modellen.gd")
const Vracht := preload("res://erbij6/_vracht.gd")
static func tabel() -> Dictionary: return M.tabel().merged(Vracht.tabel())
static func bouw(e) -> void: Vracht.zet(e, "tweede", 22, 286)
static func gegevens() -> Dictionary: return {"niet_samen": ["vracht"]}
const STANDEN := Vracht.STANDEN
