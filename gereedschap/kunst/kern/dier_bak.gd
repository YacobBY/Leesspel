# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Bakt een nieuw dier (kern/dieren/<id>.gd) naar een eigen vel, en kijkt het na. `bak.sh dier <id>` en `bak.sh portret <id>`.
##   dieren/<id>.png + .json      platen <id>/<houding>/<richting 0..3>, rollen en anker van dat dier
##   portretten/<id>.png + .json  platen <id>/<gevoel>/<mond 0|1|2|dicht>
## Het spel vindt ze vanzelf (Platen zoekt op naam; onderdelen/dieren.gd maakt dezelfde vellen voor de dieren uit gasten_rollen.gd).
const Dier := preload("res://kern/dier.gd")
const Portret := preload("res://kern/dier_portret.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")

static func bak(wat: String, id: String, uit: String) -> void:
	if (Rollen.HOOFD + Rollen.MAATJE).has(id):
		push_error("'%s' zit al in het gewone vel (gasten_rollen.gd); kies een andere naam" % id)
		return
	var map := "%s/%s" % [uit, "dieren" if wat == "dier" else "portretten"]
	DirAccess.make_dir_recursive_absolute(map)
	if wat == "dier": dier(id, map)
	else: portret(id, map)

static func dier(id: String, map: String) -> void:
	var d = Dier.laad(id)
	if d == null: return
	var at := Atlas.new()
	var anker := {}
	var beeld := {}
	for h: String in d.houdingen():
		for r in 4:
			var p = d.plaat(h, r)
			at.zet("%s/%s/%d" % [id, h, r], p.img, p.dx, p.dy)
			beeld["%s/%d" % [h, r]] = p
		if d._kas[1]["ogen"].has(null): push_error("%s: geen ogen bij '%s'; zet ze in model() met ogen(y, ver, dicht)" % [id, h])
		var w: Dictionary = d.ankerpunten(h)
		if not w.is_empty(): anker["%s/%s" % [id, h]] = w
	for h: String in Dier.OOK:
		for r in 4: at.ook("%s/%s/%d" % [id, h, r], "%s/%s/%d" % [id, Dier.OOK[h], r])
	_kijk_na(id, beeld)
	at.bewaar(map, id, 768, {"rollen": {id: {"dier": id, "pak": "", "loop": Maat.loop(d.geg["loop"])}}, "anker": anker})

static func portret(id: String, map: String) -> void:
	var at := Atlas.new()
	for g: String in Portret.gevoelens(id):
		var al := {}
		for m in ["0", "1", "2", "dicht"]:
			var img: Image = Portret.maak_dier(id, {"gevoel": g, "mond": int(m) if m != "dicht" else 0, "dicht": m == "dicht"})
			var s := img.get_data().hex_encode().hash()
			if al.has(s) and not (g in ["lacht", "slaap"] and m == "dicht"): print("MELDING LET OP: portret %s: mond %s is hetzelfde als %s" % [g, m, al[s]])
			al[s] = m
			at.zet("%s/%s/%s" % [id, g, m], img, -44, -96)
	var bron: GDScript = load("res://kern/dieren/%s_portret.gd" % id)           # wat iemand op zijn portret op kan hebben: <id>/op/<stuk>
	if bron.get_script_method_list().any(func(f: Dictionary) -> bool: return f["name"] == "op"):
		var op: Dictionary = bron.op()
		for stuk: String in op: at.zet("%s/op/%s" % [id, stuk], op[stuk][0], op[stuk][1], op[stuk][2])
	at.bewaar(map, id, 88 * 7 + 8)

## De fouten die je op een vel makkelijk over het hoofd ziet.
static func _kijk_na(id: String, beeld: Dictionary) -> void:
	var let: Array = []
	var gelijk := func(a: String, b: String) -> bool: return beeld[a].img.get_data() == beeld[b].img.get_data()
	for w in [["rust", "knipper"], ["loopA", "loopB"], ["loopA", "loopM"], ["loopM", "loopB"], ["praatA", "praatB"], ["wuifA", "wuifB"], ["juichA", "juichB"],
			["schrikA", "schrikB"], ["slaaptA", "slaaptB"], ["blijA", "blijB"], ["hap1", "hap2"], ["rust", "sip"], ["rust", "wijs"], ["rust", "zit"], ["rust", "kijk"]]:
		if gelijk.call(w[0] + "/0", w[1] + "/0"): let.append("%s en %s zijn hetzelfde plaatje" % w)
	var r: Image = beeld["rust/0"].img
	if r.get_width() > 74 or r.get_height() > 78: let.append("groot: %d x %d px in rust (de hond is 50 x 47, de kangoeroe 70 hoog)" % [r.get_width(), r.get_height()])
	if r.get_width() < 28 or r.get_height() < 28: let.append("klein: %d x %d px in rust" % [r.get_width(), r.get_height()])
	for h in ["rust", "zit", "loopM", "praatA"]:
		var p = beeld[h + "/0"]
		var onder: int = p.dy + p.img.get_height()
		if onder < 2 or onder > 18: let.append("%s: de voeten staan %d px van het voetpunt; de onderkant hoort op y 0 en het midden op x 13, z 7.5" % [h, onder])
		var mid: float = p.dx + p.img.get_width() / 2.0
		if absf(mid) > 11: let.append("%s: het dier staat %d px naast zijn voetpunt (13, 0, 7.5)" % [h, roundi(mid)])
	for m in let: print("MELDING LET OP: %s: %s" % [id, m])
