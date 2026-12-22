# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De egel (maatje). Hij wordt getekend met gladde vormen, in kern/klein/maatjes.gd; hier staat alleen wat gasten.gd van hem wil weten.
const PAL := {"b": Color("#A9866B"), "d": Color("#86654F"), "e": Color("#F2B9A6"), "l": Color("#FBE6CC")}

static func plaat(houding: String, rot := 0, pak := "") -> Object: return load("res://kern/klein/maatjes.gd").van("egel", pak).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return load("res://kern/klein/maatjes.gd").van("egel", "").ankerpunten(houding)
