# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar op een plek hemel te zien is, per pixel en per jaargetijde: spel/beeld/dal_dek.json, voor het wolkendek van spel/schermen/wereld/weer.gd (Weer.dek).
## leven_grond.json zegt alleen hoe ver de lucht van boven doorloopt; hier staat ook wat er tussen daken, takken en een slinger met lampjes door te zien is.
##   {"plekken": {id: {"herfst": rijen, "winter": rijen, "lente": rijen of de naam van een jaargetijde dat gelijk is}}}
## Een rij is [van, tot, van, tot, ...] in pixels; een getal n = de rij erboven, nog n keer. Plekken met een dak staan er niet in, op de lantaarn van de vuurtoren na.
## Draai `bak.sh dek` als een plek veranderd is (een paar minuten); DEK="markt molen" KUNST_HIER=ja bak.sh dek doet alleen die.
const Jaar := preload("res://kern/jaargetijde.gd")
const JAREN := ["herfst", "winter", "lente"]
const OOK_BINNEN := ["vuurtoren"]

static func bak(uit: String) -> void:
	var alles := {}
	var alleen := OS.get_environment("DEK").split(" ", false)
	if not alleen.is_empty(): alles = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../../spel/beeld/dal_dek.json")))["plekken"]
	for id in DirAccess.get_directories_at("res://plekken"):
		if not FileAccess.file_exists("res://plekken/%s/plek.gd" % id): continue
		var map := "res://plekken/" + id
		var scr = load(map + "/plek.gd")
		var geg: Dictionary = scr.new().gegevens()
		if geg.get("binnen", false) and not id in OOK_BINNEN or not alleen.is_empty() and not id in alleen: continue
		var hier := {}
		for j: String in JAREN:
			Jaar.zet(j, map, false)
			if Jaar.regels.get("gelijk", false): Jaar.zet("", map, false)
			var p = scr.new()
			p.id = id
			p.map = map
			p.bouw()
			if Jaar.nu != "" and Jaar.plek != null and Jaar.plek.has_method("erbij"): Jaar.plek.erbij(p, Jaar.nu)
			if p._kl.is_empty(): continue
			p.maak_af()
			var r := _rijen(p)
			var ook: Array = hier.keys().filter(func(k: String) -> bool: return hier[k] is Array and hier[k] == r)
			hier[j] = r if ook.is_empty() else ook[0]
		if hier.values().any(func(w: Variant) -> bool: return w is Array and not w.is_empty()): alles[id] = hier
	Jaar.zet("", "")
	load("res://kern/bak.gd")._schrijf(uit + "/dal_dek.json", {"plekken": alles})

## Bruin en donker is een tak die zonder laag getekend is, geen hemel.
static func _rijen(p) -> Array:
	var uit: Array = []
	for y in p.h:
		var rij: Array = []
		var aan := false
		for x in p.b:
			var i: int = y * p.b + x
			var k := Color.hex(((p._kl[i] & 0xFFFFFF) << 8) | 0xFF)
			var hemel: bool = not (k.r > k.b and k.get_luminance() < 0.6) and (p._laag[i] == p.LUCHT or p.wolken_ver.has(i) and p._laag[i] == p.VERTE) and not (p._voor != null and p._voor.get_pixel(x, y).a > 0.5)
			if hemel != aan: rij.append(x)
			aan = hemel
		if aan: rij.append(p.b)
		if uit.size() > 1 and uit[-1] is int and uit[-2] == rij: uit[-1] += 1
		elif not uit.is_empty() and uit[-1] is Array and uit[-1] == rij: uit.append(1)
		else: uit.append(rij)
	while not uit.is_empty() and (uit[-1] is int or uit[-1].is_empty()): uit.pop_back()      # onderaan is er geen hemel meer
	return uit
