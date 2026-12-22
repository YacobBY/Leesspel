# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Pakt de stemmen van een aflevering in een eigen pakket, zodat het spel zelf klein blijft en de stemmen na de start komen.
## Het pakket gaat door gzip: elk Vorbis-bestand begint met dezelfde 4 kB aan tabellen, en die vallen zo weg (een derde kleiner).
##   godot --headless --path spel --script <dit bestand> -- aflevering1 <doel>/stemmen-aflevering1.pck.gz      (na een import)

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var map := "res://verhaal/%s/stemmen" % a[0]
	var p := PCKPacker.new()
	var los := a[1].trim_suffix(".gz")
	var fout := p.pck_start(los)
	var n := 0
	for m: String in [map, map + "/woord"]:
		if not DirAccess.dir_exists_absolute(m): continue
		for f in DirAccess.get_files_at(m):
			var pad := m + "/" + f
			if f == "tijden.json": fout = maxi(fout, p.add_file(pad, pad))
			if not f.ends_with(".ogg.import"): continue
			var c := ConfigFile.new()
			fout = maxi(fout, c.load(pad))
			var ingepakt := str(c.get_value("remap", "path", ""))
			fout = maxi(fout, maxi(p.add_file(pad, pad), p.add_file(ingepakt, ingepakt)))
			n += 1
	fout = maxi(fout, p.flush())
	var heel := FileAccess.get_file_as_bytes(los)
	if los != a[1]:
		var f := FileAccess.open(a[1], FileAccess.WRITE)
		f.store_buffer(heel.compress(FileAccess.COMPRESSION_GZIP))
		f.close()
		DirAccess.remove_absolute(los)
	print("PAKKET %s: %d stemmen, %d B, ingepakt %d B" % ["GOED" if fout == OK else "FOUT %d" % fout, n, heel.size(), FileAccess.get_file_as_bytes(a[1]).size()])
	quit(0 if fout == OK and n > 0 else 1)
