# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein beeld van aflevering 2 in de atlas `gemeen`:
##   staart/blad_goud  staart/blad_rood  staart/blad_roze    het blad aan de vliegerstaart, 21 x 18, op hetzelfde punt als strik/0..5
##   dracht/pan#0..1   de pan met soep voor Knol, 26 x 24, met twee standen van de damp; voetpunt middenonder, op het punt `bek`
##   krasje            het bonnetje van S: een poot en een hart, 19 x 11, licht hout; krasje_potlood voor op papier
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

const GOUD := [Color("#FFE9A0"), Color("#FBD673"), Color("#EDB952"), Color("#D0964A"), Color("#A97648")]
const ROOD := [Color("#F7A68C"), Color("#E98068"), Color("#D5604F"), Color("#B04A4A"), Color("#87404A")]
const ROZE := [Color("#FFDCE6"), Color("#F9BACC"), Color("#EE93AF"), Color("#D26F92"), Color("#A65578")]
const KLEUR := {"goud": GOUD, "rood": ROOD, "roze": ROZE}

static func alle() -> Dictionary:
	var uit := {}
	for k: String in KLEUR: uit["staart/blad_" + k] = Art.Plaat.new(blad(KLEUR[k]), -10, -8)
	for k in 2: uit["dracht/pan#%d" % k] = Art.Plaat.new(pan(k), -13, -23)
	uit["krasje"] = Art.Plaat.new(krasje(Palet.HOUT[0], Palet.HOUT[5]), -9, -5)
	uit["krasje_potlood"] = Art.Plaat.new(krasje(Palet.STEEN[4], null), -9, -5)
	return uit

## Een herfstblad met vijf punten, scheef aan zijn steel.
static func blad(r: Array) -> Image:
	var t := Penseel.new(21, 18)
	t.st([[4.2, 2.6], [9.6, 8.4]], 1.6, r, {"toon": 4})
	t.vh([[7.2, 5.6], [9.4, 1.4], [11.6, 4.8], [16.6, 2.0], [15.8, 6.6], [19.8, 9.2], [16.0, 10.8], [17.6, 16.4], [12.4, 13.6], [9.6, 16.8], [8.6, 12.4], [3.2, 12.4], [6.0, 9.0]], r, {"toon": 2})
	t.vh([[11.6, 4.8], [16.6, 2.0], [15.8, 6.6], [19.8, 9.2], [16.0, 10.8], [10.4, 8.6]], r, {"toon": 1, "lijn": false, "glad": true, "op": true})
	for q in [[15.0, 14.0], [14.6, 4.8], [17.0, 9.0], [10.0, 14.0], [6.0, 11.4]]: t.st([[9.4, 7.8], q], 1.0, [r[3]], {"op": true, "lijn": false, "glad": true})
	return t.klaar()

static func pan(k: int) -> Image:
	var t := Penseel.new(26, 24)
	var r: Array = Palet.STEEN
	for s: int in [0, 1]:
		var x := 9.0 + s * 7.0
		var g := 1.6 if (k + s) % 2 else -1.6
		t.slinger([[x, 9], [x + g, 6.4], [x - g, 3.8], [x + g * 0.4, 1.4]], 1.8, [Palet.WITHOUT[0]], {"lijn": false})
	for x in [2.6, 23.4]: t.ring(x, 14.6, 2.8, 2.6, 1.4, r, {"toon": 4})
	t.vh([[3.4, 11], [22.6, 11], [22, 20], [19, 22.6], [7, 22.6], [4, 20]], Palet.ROOD, {"toon": 2})
	t.vh([[4, 15], [22, 15], [21.8, 17], [4.2, 17]], [Palet.WITHOUT[0]], {"lijn": false})
	t.ov(13, 11, 9.8, 3.4, r, {"toon": 1})
	t.ov(13, 11.2, 8.0, 2.2, Palet.HERFST, {"toon": 2, "lijn": false, "glad": true})
	t.stip([[8, 11], [12, 12], [17, 11]], Palet.LOOF[3])
	t.stip([[10, 10], [15, 10]], Palet.HERFST[0])
	return t.klaar()

## Een poot en een hart, gekrast.
static func krasje(licht: Color, diep) -> Image:
	var t := Penseel.new(20, 12)
	var rijen := [".x.x......xx.xx..", "xx.xx....xxxxxxx.", "x...x....xxxxxxx.", "..x......xxxxxxx.", ".xxx......xxxxx..", "xxxxx......xxx...", "xxxxx.......x....", ".x.x............."]
	if diep != null: t.zet(1, 2, rijen, {"x": diep})
	t.zet(2 if diep != null else 1, 1, rijen, {"x": licht})
	return t.klaar(false)
