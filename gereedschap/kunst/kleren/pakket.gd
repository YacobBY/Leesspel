# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Pakt de kleren van een spelersdier, of van Komma (muis, met zijn portret), in een eigen pakket, zodat het spel zelf klein blijft (spel/kern/kleren_pakket.gd haalt het op).
##   godot --headless --path spel --script <dit bestand> -- hond <doel>/kleren-hond.pck.gz      (na een import)

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var doel := a[1].trim_suffix(".gz")
	var p := PCKPacker.new()
	var fout := p.pck_start(doel)
	var n := 0
	var paden := []
	for m in DirAccess.get_directories_at("res://beeld/kleren"):
		for wie: String in [a[0], "portret"] if a[0] == "muis" else [a[0]]: paden.append("res://beeld/kleren/%s/%s" % [m, wie])
	for pad: String in paden:
		if not FileAccess.file_exists(pad + ".json"): continue
		var c := ConfigFile.new()
		fout = maxi(fout, c.load(pad + ".png.import")) as Error
		for f: String in [pad + ".json", pad + ".png.import", str(c.get_value("remap", "path", ""))]: fout = maxi(fout, p.add_file(f, f)) as Error
		n += 1
	fout = maxi(fout, p.flush()) as Error
	var w := FileAccess.open(doel + ".gz", FileAccess.WRITE)
	w.store_buffer(FileAccess.get_file_as_bytes(doel).compress(FileAccess.COMPRESSION_GZIP))
	w.close()
	DirAccess.remove_absolute(doel)
	print("PAKKET %s: %s, %d stukken, %d B" % ["GOED" if fout == OK and n > 0 else "FOUT %d" % fout, a[0], n, FileAccess.get_file_as_bytes(doel + ".gz").size()])
	quit(0 if fout == OK and n > 0 else 1)
