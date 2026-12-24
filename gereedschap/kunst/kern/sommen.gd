# SPDX-License-Identifier: GPL-3.0-or-later
# Herkomst: core/sommen.gd van het rekenspel (Dierenhotel Kwispelsteeg, zelfde eigenaar). Ingekort tot wat de tekenkern nodig heeft.
# Hier onder GPL-3.0-or-later, zie LICENSE in de projectwortel.
extends RefCounted
const JsGetal := preload("res://kern/jsgetal.gd")
## Uit core/sommen.gd van het rekenspel: alleen wat de tekenkern nodig heeft.

class Prng extends RefCounted:
	var _a: int = 0

	func _init(seed: int) -> void:
		_a = JsGetal.u32(seed)

	func volgende() -> float:
		_a = JsGetal.i32(_a + 0x6D2B79F5)
		var t := JsGetal.imul(_a ^ (JsGetal.u32(_a) >> 15), 1 | _a)
		t = JsGetal.i32(t + JsGetal.imul(t ^ (JsGetal.u32(t) >> 7), 61 | t)) ^ t
		return float(JsGetal.u32(t ^ (JsGetal.u32(t) >> 14))) / 4294967296.0


static func hash2(x: int, z: int) -> int:
	return JsGetal.u32(JsGetal.imul((x * 73856093) ^ (z * 19349663), 2654435761)) >> 24
