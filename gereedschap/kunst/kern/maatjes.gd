# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const ArtVorm := preload("res://kern/vorm.gd")
const ArtGasten := preload("res://kern/gasten.gd")
## Twee kleine maatjes van het leesspel, in hetzelfde raster als ArtGasten (x = lengte, midden van de poten op
## (13, 7.5)), dus kleding, houdingen en draaien werken net zo. De muis is half zo hoog als een hond.

const PAL := {
	"muis": {"b": Color("#C6B3A6"), "d": Color("#A5907F"), "e": Color("#F2B4BE"), "l": Color("#FBF0E4")},
	"vogel": {"b": Color("#8DB9E2"), "d": Color("#6C98C8"), "e": Color("#F2A63C"), "l": Color("#FCE2BE")},
}

static func muis(p: Dictionary) -> Array:
	var C: Dictionary = p.get("pal", PAL["muis"])
	var v: Array = []
	var B = p.get("bouwer", ArtVorm)
	var heel: bool = not p.has("bouwer")
	var hx: int = p["hx"]
	var hy: int = clampi(int(p["hy"]), -4, 2)
	var tz := -1 if p["staart"] == "l" else (1 if p["staart"] == "r" else 0)
	var duw := ArtGasten.duwen(p["stap"])
	var poot := [[8, 4], [8, 9], [15, 4], [15, 9]]
	for i in 4:
		var op := 2 if i == 3 and p.get("poot", 0) else (1 if int(duw[i]) > 0 else 0)
		B.bx(v, poot[i][0] + int(duw[i]) * 2 + op, op, poot[i][1], 3, 3 - op, 2, C["e"])
	B.ell(v, 12.0, 5.2, 7.5, 5.2, 3.9, 4.2, C["b"], {"e": 2.6, "ymin": 1})
	B.verf(v, 15, 18, 1, 6, 5, 10, C["l"])
	if heel:
		var laag: bool = p["staart"] == "laag"
		B.bx(v, 4, 3, 7, 4, 1, 1, C["e"])
		if laag:
			B.bx(v, 0, 2, 7, 4, 1, 1, C["e"])
		else:
			B.bx(v, 2, 4, 7, 2, 1, 1, C["e"])
			B.bx(v, 1, 5, 7 + tz, 1, 3, 1, C["e"])
			B.bx(v, 2, 8, 7 + tz, 1, 2, 1, C["e"])
	B.hals(v, 14, 6, 17 + hx, 8 + hy, 7.5, 2.6, 3.2, C["b"])
	B.ell(v, 18 + hx, 8.6 + hy, 7.5, 3.8, 3.8, 4.4, C["b"], {"e": 2.6})
	B.ell(v, 21.4 + hx, 7.0 + hy, 7.5, 1.9, 1.7, 2.2, C["l"], {"e": 2.4})
	if heel: B.bx(v, 23 + hx, 7 + hy, 7, 1, 1, 2, C["e"].darkened(0.12))
	var oy := 13.4 + hy
	var uit := 0.0
	if p["oor"] == "perk": oy += 1.0
	elif p["oor"] == "hang": oy -= 2.6; uit = 1.2
	if heel:
		for z: float in [3.0 - uit, 12.0 + uit]:
			B.ell(v, 16.4 + hx, oy, z, 1.0, 2.9, 2.9, C["b"], {"e": 2.0})
			B.ell(v, 17.4 + hx, oy - 0.2, z, 0.6, 1.8, 1.8, C["e"], {"e": 2.0})
		ArtGasten.mond(v, p, 22 + hx, 6 + hy, 6, 9, C["d"])
		ArtGasten.ogen(v, p, 20 + hx, 8 + hy, 4, 11, {"h": 2, "w": 2, "dik": 3})
	return v

static func vogel(p: Dictionary) -> Array:
	var C: Dictionary = p.get("pal", PAL["vogel"])
	var v: Array = []
	var B = p.get("bouwer", ArtVorm)
	var heel: bool = not p.has("bouwer")
	var hx: int = p["hx"]
	var hy: int = clampi(int(p["hy"]), -4, 2)
	var stap := 2 if p["stap"] == 1 else (-2 if p["stap"] == 2 else 0)
	for kant in 2:
		var s := stap if kant == 0 else -stap
		B.bx(v, 11 + s, 0, 4 + kant * 5, 4, 1, 2, C["e"])
		B.bx(v, 12 + s, 1, 4 + kant * 5, 1, 2, 1, C["e"])
	B.ell(v, 12.4, 6.6, 7.5, 5.0, 4.2, 4.4, C["b"], {"e": 2.4, "ymin": 2})
	B.verf(v, 14, 18, 2, 8, 3, 12, C["l"])
	var sy := 5 if p["staart"] == "laag" else 7
	B.bx(v, 4, sy, 6, 4, 1, 3, C["d"])
	B.bx(v, 2, sy + (0 if p["staart"] == "laag" else 1), 6, 3, 1, 3, C["d"])
	var vl := int(p.get("vleugel", 0))
	for z: float in [3.0, 12.0]:
		var uit := -1.0 if z < 7.0 else 1.0
		if vl > 0:
			B.ell(v, 11.0, 9.5 + 2.0 * vl, z + uit, 3.6, 2.4 + vl, 1.0, C["d"], {"e": 2.6})
		else:
			B.ell(v, 11.0, 7.0, z, 3.8, 2.6, 1.0, C["d"], {"e": 2.6})
	B.ell(v, 16.0 + hx, 11.4 + hy, 7.5, 3.6, 3.6, 3.9, C["b"], {"e": 2.4})
	B.verf(v, 18 + hx, 20 + hx, 7 + hy, 10 + hy, 3, 12, C["l"])
	B.bx(v, 14 + hx, 15 + hy, 7, 2, 1, 2, C["d"])
	B.bx(v, 13 + hx, 16 + hy, 7, 2, 2, 2, C["d"])
	if heel:
		var m: int = p["mond"]
		B.bx(v, 19 + hx, 10 + hy, 6, 2, 1, 4, C["e"])
		B.bx(v, 21 + hx, 10 + hy, 7, 1, 1, 2, C["e"])
		if m in [1, 3]:
			B.bx(v, 19 + hx, 8 + hy, 7, 2, 1, 2, C["e"].darkened(0.12))
			B.verf(v, 18 + hx, 19 + hx, 9 + hy, 9 + hy, 6, 9, ArtGasten.MOND)
		ArtGasten.ogen(v, p, 18 + hx, 11 + hy, 4, 11, {"h": 2, "w": 2, "dik": 2})
	return v

## Kop `[midden-x, top-y, rx, rz]` en hals zoals `ArtGasten.ankers` ze geeft.
static func ankers(kind: String, p: Dictionary) -> Dictionary:
	var hx: int = p["hx"]
	var hy: int = clampi(int(p["hy"]), -4, 2)
	if kind == "muis":
		return {"kop": [18 + hx, 12.2 + hy, 3.6, 4.0], "hals": [14, 6, 17 + hx, 8 + hy, 2.6, 3.2, 0.5, 0.9]}
	return {"kop": [16 + hx, 14.8 + hy, 3.4, 3.7], "hals": [13, 8, 16 + hx, 11 + hy, 2.8, 3.2, 0.35, 0.9]}
