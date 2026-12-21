# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Vaste ruis: dezelfde plek en hetzelfde zaad geven altijd dezelfde waarde. Gebruik nooit randf() of Time in een plek.

## Geheel getal 0 .. 2^31-1 bij een plek.
static func heel(x: int, y: int, zaad := 0) -> int:
	var n := x * 374761393 + y * 668265263 + zaad * 1274126177
	n = ((n ^ ((n >> 13) & 0x7FFFFFFFFFFFF)) * 1274126177) & 0x7FFFFFFFFFFFFFFF
	return (n ^ (n >> 16)) & 0x7FFFFFFF

## 0.0 .. 1.0 bij een plek, geen verband met de buren.
static func punt(x: int, y: int, zaad := 0) -> float:
	return float(heel(x, y, zaad) & 0xFFFF) / 65536.0

## Vloeiende ruis 0 .. 1; `maat` = hoe groot de vlekken zijn.
static func vlek(x: float, y: float, maat: float, zaad := 0) -> float:
	var fx := x / maat
	var fy := y / maat
	var ix := floori(fx)
	var iy := floori(fy)
	fx -= ix
	fy -= iy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := float(heel(ix, iy, zaad) & 0xFFFF)
	var b := float(heel(ix + 1, iy, zaad) & 0xFFFF)
	var c := float(heel(ix, iy + 1, zaad) & 0xFFFF)
	var d := float(heel(ix + 1, iy + 1, zaad) & 0xFFFF)
	return (a + (b - a) * fx + (c + (d - c) * fx - a - (b - a) * fx) * fy) / 65536.0

## Twee lagen vlek over elkaar: natuurlijker. 0 .. 1.
static func wolk(x: float, y: float, maat: float, zaad := 0) -> float:
	return vlek(x, y, maat, zaad) * 0.68 + vlek(x, y, maat * 0.42, zaad + 77) * 0.32
