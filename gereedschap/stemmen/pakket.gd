# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Pakt de losse woorden van een aflevering in een eigen pakket, zodat het spel zelf klein blijft en de woorden na de start komen (spel/kern/stemmen.gd).
## Het pakket gaat door gzip: elk Vorbis-bestand begint met dezelfde 4 kB aan tabellen, en die vallen zo weg (de helft kleiner).
##   godot --headless --path spel --script <dit bestand> -- aflevering1 <doel>/woorden-aflevering1.pck.gz      (na een import)

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var map := "res://verhaal/%s/stemmen/woord" % a[0]
	var doel := a[1].trim_suffix(".gz")
	var p := PCKPacker.new()
	var fout := p.pck_start(doel)
	var n := 0
	for f in DirAccess.get_files_at(map):
		if not f.ends_with(".ogg.import"): continue
		var c := ConfigFile.new()
		fout = maxi(fout, c.load(map + "/" + f)) as Error
		var ingepakt := str(c.get_value("remap", "path", ""))
		for pad: String in [map + "/" + f, ingepakt]: fout = maxi(fout, p.add_file(pad, pad)) as Error
		n += 1
	fout = maxi(fout, p.flush()) as Error
	var w := FileAccess.open(doel + ".gz", FileAccess.WRITE)
	w.store_buffer(FileAccess.get_file_as_bytes(doel).compress(FileAccess.COMPRESSION_GZIP))
	w.close()
	DirAccess.remove_absolute(doel)
	print("PAKKET %s: %d woorden, %d B" % ["GOED" if fout == OK and n > 0 else "FOUT %d" % fout, n, FileAccess.get_file_as_bytes(doel + ".gz").size()])
	quit(0 if fout == OK and n > 0 else 1)
