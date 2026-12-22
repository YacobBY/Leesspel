# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Dieren met een eigen vel (beeld/dieren/<id>.png, gebakken door `bak.sh dier <id>`): Platen vindt ze zonder dat er ergens een lijst is.
const Dier := preload("res://schermen/wereld/dier.gd")
const HOUDINGEN := ["rust", "knipper", "kijk", "zit", "slaapt", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB",
	"praatA", "praatB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "hapA", "hapB"]

func _eigen(map: String) -> Array:
	var uit := []
	if not DirAccess.dir_exists_absolute("res://beeld/" + map): return uit
	for f in DirAccess.get_files_at("res://beeld/" + map): if f.ends_with(".json"): uit.append(f.get_basename())
	return uit

func test_gewone_dieren_blijven_uit_het_gewone_vel_komen() -> void:
	waar(Platen.dier("vos").tex.atlas.get_size() == Platen._textuur("res://beeld/dieren.png").get_size(), "de vos komt uit dieren.png")
	waar(not Platen.heeft("dieren", "eenhoorn/rust/0"), "wat niet bestaat blijft weg")
	waar(Platen.loop("vos", [1, 2, 3]) == [1, 2, 3], "geen eigen vel: het tempo van dier.gd")

func test_elk_eigen_vel_is_compleet() -> void:
	for id: String in _eigen("dieren"):
		waar(not JSON.parse_string(FileAccess.get_file_as_string("res://beeld/dieren.json"))["platen"].has(id + "/rust/0"), id + " staat niet ook in dieren.png")
		for h: String in HOUDINGEN: for r in 4: waar(Platen.heeft("dieren", "%s/%s/%d" % [id, h, r]), "%s: %s in richting %d" % [id, h, r])
		waar(Platen.dier(id, "loopA", 3).tex.atlas != null, id + ": het beeld laadt")
		waar(Platen.loop(id, []).size() == 3, id + ": heeft een looptempo")
		var d = Dier.maak(Platen.plek("markt"), "proef", id, Vector2(101, 92), 0)
		waar(d.soort == id, id + ": loopt als zichzelf rond, niet als hond")
		d.free()
		waar(id in _eigen("portretten"), id + ": heeft ook een portret")
	for id: String in _eigen("portretten"):
		for g in ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"]: for m in ["0", "1", "2", "dicht"]:
			waar(Platen.heeft("portretten", "%s/%s/%s" % [id, g, m]), "%s: portret %s %s" % [id, g, m])
	Platen.vergeet_dieren()
	waar(not Platen._atlassen.keys().any(func(k: String) -> bool: return k.begins_with("res://beeld/dieren/")), "eigen vellen gaan uit het geheugen")
	waar(Platen.heeft("dieren", "vos/rust/0"), "de gewone dieren blijven")
