# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alleen de rol die er in aflevering 6 bij komt (Oma Dons met haar bril op haar neus), zonder alle andere dieren opnieuw te bakken.   bak.sh rol6
## `bak.sh dieren` en `bak.sh portretten` maken hetzelfde vel ook.
const Gasten := preload("res://kern/gasten.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Portret := preload("res://kern/portret.gd")
const WIE := ["gans@dons_bril"]

static func bak(uit: String) -> void:
	for m in ["dieren", "portretten"]: DirAccess.make_dir_recursive_absolute(uit + "/" + m)
	for r in Rollen.alles():
		if not r[0] in WIE: continue
		var at := Atlas.new()
		for h: String in r[5]:
			for d in 4:
				if d in [1, 2] and not h in r[6]: continue
				var p := Gasten.plaat(r[1], h, d, r[2], r[3], r[4])
				at.zet("%s/%s/%d" % [r[0], h, d], p.img, p.dx, p.dy)
		for h: String in Rollen.OOK:
			for d in 4: at.ook("%s/%s/%d" % [r[0], h, d], "%s/%s/%d" % [r[0], Rollen.OOK[h], d])
		at.bewaar(uit + "/dieren", r[0], 768, {"rollen": {r[0]: {"dier": r[1], "pak": r[2], "loop": Maat.loop(Rollen.LOOP[r[1]])}}})
		at = Atlas.new()
		for g: String in Portret.gevoelens(r[0]):
			for m in ["0", "1", "2", "dicht"]:
				at.zet("%s/%s/%s" % [r[0], g, m], Portret.maak(r[1], {"gevoel": g, "mond": int(m) if m != "dicht" else 0, "dicht": m == "dicht", "pak": r[2], "vacht": r[3], "trek": r[4]}), -44, -96)
		at.bewaar(uit + "/portretten", r[0], 88 * 7 + 8)
