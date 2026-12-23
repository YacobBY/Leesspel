# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vorm van de heuvel sneeuw op zolder. u = langs de baan (x - z), w = naar de kijker toe (x + z), hoogte in voxels. Een kolom in beeld is een u.
const Ruis := preload("res://kern/ruis.gd")
const O := Vector2i(70, 140)
const HALF := 21.0               ## halve breedte van de gladde baan

static func top(u: float) -> float: return 7.5 + 46.0 * pow(maxf(0.0, 1.0 - (u + 46.0) / 118.0), 1.55)
static func midden(u: float) -> float: return lerpf(60.0, 88.0, clampf((u + 46.0) / 118.0, 0.0, 1.0))
static func hoog(u: float, w: float) -> float:
	var hs := top(u)
	var d := w - midden(u)
	var ver := clampf((48.0 - u) / 30.0, 0.0, 1.0)
	if d < -HALF: return hs + (3.0 + minf(-d - HALF, 26.0) * 0.55) * ver + (Ruis.vlek(u, w, 9.0, 4) - 0.5) * 3.0 * ver
	if d <= HALF:
		var a := absf(d) / HALF
		return hs + 3.0 * a * a * a * (1.0 if d > 0.0 else ver)
	var e := clampf((d - HALF) / (hs * 0.95 + 16.0), 0.0, 1.0)
	return maxf(0.0, (hs + 3.0) * (1.0 - e * e * (3.0 - 2.0 * e)) + (Ruis.vlek(u + 200.0, w, 13.0, 7) - 0.5) * 7.0 * sin(e * PI))

## De pixel van een punt op de sneeuw.
static func pixel(u: float, w: float) -> Vector2: return Vector2(O.x + 2.0 * u, O.y + w - 2.0 * hoog(u, w))
