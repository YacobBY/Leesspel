# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/drakentoren/rond.gd"
## Gladde vormen voor de machine en de stoel, met een stelsel zoals je ernaar kijkt: `kijk(u, y, f)` = u naar rechts op het scherm, y omhoog, f naar ons toe.
const W := 0.70710678

static func kijk(u: float, y: float, f: float) -> Vector3: return Vector3((f + u) * W, y, (f - u) * W)

## Omgekeerd: hoe ver een punt naar rechts (x) en naar ons toe (y) ligt.
static func langs(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * W, (q.x + q.z) * W)
