# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dichte ogen voor wie in zijn slaap loopt, springt of wijst: van die houdingen is er alleen een plaatje met open ogen. Het verschil tussen `rust` en
## `knipper` is precies het paar oogleden; dat leggen we eroverheen waar hetzelfde stukje kop in die houding zit. Leest de gebakken dieren uit
## spel/beeld/dieren. Uitkomst: platen "ogen/<dier>/<0 of 3>" (voetpunt = dat van het dier in rust), en waar(): dier -> houding -> [dx0, dy0, dx3, dy3].
const Art := preload("res://kern/art.gd")
const WIE: Array[String] = ["gans@dons", "kangoeroe@bakker", "konijn@knol", "hond@postbode", "vos@schipper", "poes@dommel", "beer", "beer@wiel", "wasbeer", "olifant", "leeuw", "schaap", "konijn@schatzoeker"]
const HOUDINGEN: Array[String] = ["loopA", "loopM", "loopB", "sjokA", "sjokB", "sip", "wijs", "wuifA", "wuifB", "praatA", "praatB", "kijk", "zit", "juichA", "juichB", "hap1", "hap2", "draagt", "buidelA", "buidelB", "blijA", "blijB", "rust"]
const VER := 16
const GRENS := 62.0                ## zoveel verschil per pixel (rood, groen en blauw samen) is nog hetzelfde oog

static func map() -> String: return ProjectSettings.globalize_path("res://").path_join("../../spel/beeld/dieren/")

static func alle(waar: Dictionary) -> Dictionary:
	var uit := {}
	for wie in WIE:
		if not FileAccess.file_exists(map() + wie + ".json"): continue
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(map() + wie + ".json"))["platen"]
		var vel := Image.load_from_file(map() + wie + ".png")
		vel.convert(Image.FORMAT_RGBA8)
		for k: int in [0, 3]:
			var open := _stip(vel, j, "%s/rust/%d" % [wie, k])
			var dicht := _stip(vel, j, "%s/knipper/%d" % [wie, k])
			if open.is_empty() or dicht.is_empty(): continue
			var oog := {}                                        # waar rust en knipper verschillen
			for p: Vector2i in dicht: if open.has(p) and open[p] != dicht[p]: oog[p] = dicht[p]
			if oog.is_empty() or oog.size() > 160: continue
			uit["ogen/%s/%d" % [wie, k]] = _plaat(oog)
			for h in HOUDINGEN:
				var q := _stip(vel, j, "%s/%s/%d" % [wie, h, k])
				if q.is_empty(): continue
				var d := _zoek(oog.keys(), open, q)
				if d.x < 99: waar.get_or_add(wie, {}).get_or_add(h, [99, 99, 99, 99])
				if d.x < 99:
					waar[wie][h][0 if k == 0 else 2] = d.x
					waar[wie][h][1 if k == 0 else 3] = d.y
	return uit

## {plaats vanaf het voetpunt: kleur}
static func _stip(vel: Image, j: Dictionary, naam: String) -> Dictionary:
	if not j.has(naam): return {}
	var q: Dictionary = j[naam]
	var uit := {}
	for y in int(q["h"]):
		for x in int(q["b"]):
			var c := vel.get_pixel(int(q["x"]) + x, int(q["y"]) + y)
			if c.a > 0.5: uit[Vector2i(int(q["dx"]) + x, int(q["dy"]) + y)] = c.to_rgba32()
	return uit

## Hoe ver zitten dezelfde ogen in een andere houding? (99, 99) = ze zijn er anders getekend. Een tint verschil mag: elke houding is apart belicht.
static func _zoek(oog: Array, open: Dictionary, q: Dictionary) -> Vector2i:
	var beste := Vector2i(99, 99)
	var minst: float = oog.size() * GRENS
	for dy in range(-VER, VER + 1):
		for dx in range(-VER, VER + 1):
			var som := 0.0
			for p: Vector2i in oog:
				var c: int = q.get(p + Vector2i(dx, dy), -1)
				som += 200.0 if c < 0 else _af(c, open[p])
				if som > minst: break
			if som < minst:
				minst = som
				beste = Vector2i(dx, dy)
	return beste

static func _af(a: int, b: int) -> float:
	return absf((a >> 24 & 255) - (b >> 24 & 255)) + absf((a >> 16 & 255) - (b >> 16 & 255)) + absf((a >> 8 & 255) - (b >> 8 & 255))

static func _plaat(stippen: Dictionary) -> Art.Plaat:
	var r := Rect2i(stippen.keys()[0], Vector2i.ONE)
	for p: Vector2i in stippen: r = r.merge(Rect2i(p, Vector2i.ONE))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for p: Vector2i in stippen: img.set_pixelv(p - r.position, Color.hex(stippen[p]))
	return Art.Plaat.new(img, r.position.x, r.position.y)
