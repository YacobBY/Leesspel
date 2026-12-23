# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de bakkerij in de winter: het pak sneeuw, het platgelopen spoor, de berijpte muur, en de natte tegels als de sneeuw weg is.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["pak", "spoor", "rijpwand", "natwand", "natvloer", "plas", "plein"]
const S: Array = Palet.SNEEUW

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"spoor": return _pak(p, px, zaad, 1)
		"rijpwand": return _rijpwand(px, zaad)
		"natwand": return _natwand(px, zaad)
		"natvloer": return _natvloer(p, px, zaad)
		"plas": return _plas(p, px, zaad)
		"plein": return _plein(p, zaad)
	return _pak(p, px, zaad, 0)

## Grote rustige golven, met een zachte blauwe kant; hier en daar een glinstering.
static func _pak(p: Vector2i, px: Vector2i, zaad: int, diep: int) -> Color:
	var v := Ruis.vlek(p.x * 0.8 + p.y * 0.3, p.y, 34.0, zaad) * 0.75 + Ruis.vlek(p.x, p.y, 13.0, zaad + 4) * 0.25
	v += (Ruis.punt(px.x >> 1, px.y, zaad) - 0.5) * 0.045
	var i := 0 if v > 0.50 else (1 if v > 0.33 else 2)
	if diep: i += 2 if Ruis.vlek(p.x, p.y, 5.0, zaad + 8) > 0.42 else 1
	if Ruis.heel(px.x, px.y, zaad + 3) % 210 == 0: return S[4] if i < 2 else S[0]
	return S[mini(i, 4)]

const TEGEL := 24
const M := [Color("#D7E8F4"), Color("#C6DCEE"), Color("#B4CFE6"), Color("#A2BFDB")]
## De muur: bleekblauw, met liggende planken tot onderaan, en rijp die van onder en van boven over het hout groeit.
static func _rijpwand(px: Vector2i, zaad: int) -> Color:
	var x := px.x
	var y := px.y
	var rand := 62.0 + (Ruis.vlek(x, 0, 26.0, zaad) - 0.5) * 34.0
	var bloem := Ruis.vlek(x * 1.6 + y * 0.8, y * 1.6 - x * 0.4, 7.0, zaad + 2)
	var rijp := (rand - y) / 26.0 + (bloem - 0.5) * 1.5
	if rijp > 0.55: return S[1] if bloem > 0.5 else S[2]
	if rijp > 0.15 and (x + y) % 2 == 0: return S[2]
	var plank := posmod(x, 22)
	if plank == 0: return M[3]
	if plank == 1: return M[0]
	var n := Ruis.vlek(x / 22 * 40.0, y * 0.30, 6.0, zaad + 5)
	if Ruis.heel(x >> 1, y / 3, zaad + 9) % 90 == 0: return S[1]
	return M[1] if n > 0.45 else M[2]

## Dezelfde muur als de rijp eraf is: warmer, met natte banen waar het water liep.
static func _natwand(px: Vector2i, zaad: int) -> Color:
	const W := [Color("#D9EBDF"), Color("#CBE2D6"), Color("#BAD6CB"), Color("#A9C6C2")]
	var x := px.x
	var y := px.y
	var plank := posmod(x, 22)
	var i := 3 if plank == 0 else (0 if plank == 1 else 1)
	var baan := Ruis.vlek(x, y * 0.06, 6.0, zaad + 3)
	if y < 30.0 + (baan - 0.4) * 150.0 and plank > 1: i = 2
	if i == 2 and Ruis.heel(x, y / 5, zaad + 6) % 46 == 0: return Palet.WATER[0]
	return W[i]

## Grote plavuizen, donker en glimmend van het water: in elke tegel spiegelt een streep licht.
static func _natvloer(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	const T := 13
	var t := Vector2i(floori(p.x / float(T)), floori(p.y / float(T)))
	var n := Ruis.punt(t.x, t.y, zaad)
	const A := [Color("#DCC9AE"), Color("#CDB79E"), Color("#C2AF9F"), Color("#B09E94")]
	var k: Color = A[0].lerp(A[1], n * 0.6) if (t.x + t.y) & 1 else A[1].lerp(A[2], 0.4 + n * 0.5)
	if posmod(p.x, T) == 0 or posmod(p.y, T) == 0: return k.lerp(A[3], 0.65)
	if posmod(p.x, T) == 1 or posmod(p.y, T) == 1: return k.lerp(Color.WHITE, 0.16)
	var glim := Ruis.vlek(px.x * 0.35, px.y * 1.5, 15.0, zaad + 3)
	if glim > 0.69 and px.y % 3 != 0: return k.lerp(Palet.WATER[0], 0.42)
	return k

static func _plas(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var g := posmod(px.x + px.y * 2 + int(Ruis.vlek(px.x, px.y, 40.0, zaad) * 26.0), 61)
	if g < 7 or g in [9, 10, 11]: return Palet.WATER[0]
	return Palet.WATER[1] if Ruis.vlek(p.x, p.y, 16.0, zaad + 1) > 0.5 else Palet.WATER[2]

## Het marktplein door de deur.
static func _plein(p: Vector2i, zaad: int) -> Color:
	var a := floori((p.x * 0.5 - p.y) / 2.0 + 500.0)
	var c := floori((-p.x * 0.5 - p.y) / 2.0 + 500.0)
	if posmod(a, 6) == 0 or posmod(c, 6) == 0: return Palet.PLEISTER[3].lerp(Palet.STEEN[2], 0.4)
	return Palet.PLEISTER[1].lerp(Palet.STEEN[1], 0.25 + 0.6 * Ruis.punt(a / 6, c / 6, zaad))
