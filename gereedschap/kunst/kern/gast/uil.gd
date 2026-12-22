# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De uil (maatje). Hij wordt getekend met gladde vormen, in kern/klein/maatjes.gd; hier staat alleen wat gasten.gd van hem wil weten.
const PAL := {"b": Color("#B79BCB"), "d": Color("#937AB0"), "e": Color("#F4B45A"), "l": Color("#FBF0E2"), "i": Color("#FFD36B")}

static func plaat(houding: String, rot := 0, pak := "") -> Object: return load("res://kern/klein/maatjes.gd").van("uil", pak).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return load("res://kern/klein/maatjes.gd").van("uil", "").ankerpunten(houding)
