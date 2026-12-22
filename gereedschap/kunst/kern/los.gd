# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Deelt een groot vel dat al gebakken is op in een vel per dier, zonder opnieuw te bakken:
##   godot --headless --path gereedschap/kunst --script res://kern/los.gd -- <map met dieren.png en portretten.png> <uitmap>
const Atlas := preload("res://kern/gasten_atlas.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[0] + "/dieren.json"))
	Atlas.lees(a[0] + "/dieren").bewaar_los(a[1], "dieren", 768, d["beestjes"].keys(), {"rollen": d["rollen"], "beestjes": d["beestjes"], "anker": d["anker"]})
	Atlas.lees(a[0] + "/portretten").bewaar_los(a[1], "portretten", 88 * 7 + 8)
	quit(0)
