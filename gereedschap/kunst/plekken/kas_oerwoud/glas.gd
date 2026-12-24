# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het glazen huis, van binnen gezien. Zelfde bouw als plekken/kas/glas.gd, groter en met een gat in het dak. Alles in schermpixels. De vloer is een ovaal; op de achterste helft staat een glazen wand
## van H hoog, en daarboven lopen de spijlen in een boog naar het gat. De voorste helft is weg: daar sta je zelf.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const MX := 135.0
const MY := 256.0      ## midden van de vloer
const RX := 138.0
const RY := 104.0
const H := 64.0        ## hoogte van de rechte wand
const TOP := 30.0      ## zo hoog zou de kroon zitten; het dak is hier open
const HD := MY - H - TOP
const HOEKEN := [0.0, 28.0, 54.0, 72.0, 90.0, 108.0, 124.0, 140.0, 167.0, 180.0]      ## de dikke spijlen; tussen 140 en 167 en tussen 28 en 54 zit een deur
const DEUREN := [[140.0, 167.0], [28.0, 54.0]]
const OPEN := 0.74     ## tot hier loopt het dak; daarboven groeide alles erdoor

static func vloer_y(x: float, voor := false) -> float:
	var q := 1.0 - pow((x - MX) / RX, 2)
	if q <= 0.0: return MY
	return MY + sqrt(q) * RY * (1.0 if voor else -1.0)

static func op_vloer(x: float, y: float, r := 1.0) -> bool:
	return pow((x - MX) / (RX * r), 2) + pow((y - MY) / (RY * r), 2) <= 1.0

## Een punt op de wand: hoek in graden, hoogte in px boven de vloer.
static func wand(hoek: float, y: float) -> Vector2:
	var t := deg_to_rad(hoek)
	return Vector2(MX + RX * cos(t), MY - RY * sin(t) - y)

## Een punt op de koepel: f = 0 bovenrand van de wand, 1 = de kroon.
static func koepel(hoek: float, f: float) -> Vector2:
	var t := deg_to_rad(hoek)
	var a := f * PI / 2.0
	return Vector2(MX + RX * cos(t) * cos(a), MY - H - HD * sin(a) - RY * sin(t) * pow(cos(a), 2.2))

## De bovenkant van de glazen bol in kolom x (de omtrek tegen de lucht); 9999 = ernaast.
static func dak_y(x: float) -> float:
	var q := absf(x - MX) / RX
	if q >= 1.0: return 9999.0
	return minf(MY - H - HD * sqrt(1.0 - q * q), vloer_y(x) - H)

static func in_bol(x: float, y: float) -> bool:
	return y >= dak_y(x) and (y <= vloer_y(x) or op_vloer(x, y))

## Een lijn als rij pixels: roept f(x, y, dwars) voor elke pixel op hoogstens dik / 2.
static func lijn(punten: Array, dik: float, f: Callable) -> void:
	var gedaan := {}
	for i in punten.size() - 1:
		var a: Vector2 = punten[i]
		var c: Vector2 = punten[i + 1]
		var r := dik / 2.0
		for y in range(floori(minf(a.y, c.y) - r), ceili(maxf(a.y, c.y) + r) + 1):
			for x in range(floori(minf(a.x, c.x) - r), ceili(maxf(a.x, c.x) + r) + 1):
				var p := Vector2(x, y)
				if gedaan.has(p): continue
				var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, c))
				if d <= r:
					gedaan[p] = true
					var n := (c - a).orthogonal().normalized()
					f.call(x, y, (p - a).dot(n) / maxf(r, 0.5))
