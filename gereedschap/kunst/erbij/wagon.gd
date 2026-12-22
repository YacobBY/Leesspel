# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de wagon pas later staat. Al het beeld zit in de atlas van de plek zelf (plekken/wagon); hier staat alleen waar het komt.
const Art := preload("res://kern/art.gd")
const W := [61, 58]
## Alles wat bij de wagon zelf hoort. In het slot komt hij het zijspoor op rollen: dan ligt over de plek een lapje zonder wagon (`spoor_kaal`), en rijdt
## `wagon_rolt_<kleur van de deur>` erover: dezelfde wagon, met alles erin, als een plaat. Het trapje staat al klaar.
const VAST := ["wagonhuis", "wagondak", "haken"]
const LOS := ["raam", "gordijn", "plank", "hoorntje", "bed", "spiegel", "klompje", "lamp", "deur", "naambord", "pijp", "pluim", "wiel"]
const LAPJES := [["spoor_kaal", ["model/wagonhuis", "model/wagondak", "model/haken"] + LOS, "afl2", "wagon_komt"]]

static func tabel() -> Dictionary: return {}

static func _heel(e, deur: String) -> Art.Plaat:
	var img := Image.create_empty(e.p.b, e.p.h, false, Image.FORMAT_RGBA8)
	var lijst: Array = []
	for s: Array in e.p._spullen: if s[0] in VAST: lijst.append([-1e4 + s[1] + s[2] + s[3].get("d", 0.0), e.p._plaat(s[0], s[3].get("p", {})), e.p.pixel(s[1], s[2], s[3].get("y", 0.0))])
	for d: Dictionary in e.p.dingen:
		var naam: String = {"deur": deur, "naambord": "naambord_leeg"}.get(d.id, d.beeld[0])
		if d.id in LOS: lijst.append([d.x + d.z + d.d, e.p.platen.get(naam, e.p.platen.get(naam + "#0")), e.p.pixel(d.x, d.z, d.y)])
	lijst.sort_custom(func(a, b): return a[0] < b[0])
	for l: Array in lijst:
		var q: Image = l[1].img.duplicate()
		q.convert(Image.FORMAT_RGBA8)
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), l[2] + Vector2i(l[1].dx, l[1].dy))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

static func bouw(e) -> void:
	if e.jaar == "herfst" or e.jaar == "":
		var hoek: Vector2i = e.p.pixel(W[0], W[1], 0)
		for k in ["goud", "rood", "roze"]:
			var pl := _heel(e, "deur_" + k)
			e._leg("afl2", "wagon_rolt_" + k, Art.Plaat.new(pl.img, pl.dx - hoek.x, pl.dy - hoek.y), hoek, {})
		e._leg("afl2", "leeg", Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0), hoek, {})
		e.dingen.append({"id": "wagon_rolt", "atlas": "afl2", "plaat": "leeg", "x": W[0], "z": W[1], "y": 0, "d": 20, "ver": false, "beeld": ["leeg"], "ms": 200, "lus": false, "als": "wagon_komt"})
	e.eigen("steen", ["steen_buiten"], W[0] - 27, W[1] + 2, {"y": 27, "d": 3, "als": "slot_klaar"})
	e.eigen("blikje_plank", ["blikje_plank"], W[0] - 27, W[1] - 3, {"y": 27, "d": 3, "als": "slot_klaar"})
	e.eigen("klusser", ["klusser#0"], 120, 60, {"y": 33, "d": 2, "als": ["en", "slot_klaar", ["niet", ["grapje", "wagon/klusser"]]]})
	e.eigen("snor", ["snor"], 119, 77, {"y": 0, "als": ["en", ["grapje", "wagon/klusser"], ["niet", "snor_gepakt"]]})
	e.eigen("bladkring", ["bladkring#0", "bladkring#1", "bladkring#2", "bladkring#3"], 92, 96, {"d": 24, "ms": 230, "als": ["dal", "bord2", "blad"]})

static func gegevens() -> Dictionary:
	return {"niet_samen": ["snor", "bladkring", "wagon_rolt", "spoor_kaal"], "grapjes": [
		{"id": "klusser", "ding": "klusser", "geluid": "klop", "zin": "Ik ben de klusser. Ik klus. Niet storen.",
			"doet": [{"schud": 1}, {"beeld": "klusser#0", "ms": 1200}, {"geluid": "oei"}, {"beeld": "klusser#1", "ms": 700}, {"schuif": [-12, 84], "ms": 300}, {"geluid": "plof"}, {"beeld": "klusser#2", "ms": 600}, {"geluid": "schuiffluit_neer"}, {"schuif": [0, 6], "ms": 260}, {"deeltjes": "stof"}, {"weg": true}]}]}
