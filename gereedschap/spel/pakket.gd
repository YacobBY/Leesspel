# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Maakt een pakket naast het spel; kern/pakket.gd haalt het op. Wat erin hoort zegt spel/pakketten.json:
##   node gereedschap/spel/toets_pakketten.mjs --lijsten <map>
##   godot --headless --path spel --script <dit bestand> -- <map> p-dal p-winter ...        (na een import)      geeft <map>/p-dal.pck.gz
## Ligt er in <map>/scripts een script zonder commentaar (kaal.py), dan gaat dat mee.
## Het gaat door gzip: elk Vorbis-bestand begint met dezelfde 4 kB aan tabellen, en die vallen zo weg.

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var goed := true
	for naam in a.slice(1): goed = _pak(a[0].path_join(naam)) and goed
	quit(0 if goed else 1)

func _pak(doel: String) -> bool:
	var p := PCKPacker.new()
	var fout := p.pck_start(doel)
	var n := 0
	for regel in FileAccess.get_file_as_string(doel + ".lijst").split("\n", false):
		var pad := "res://" + regel
		var mee: Array[String] = [pad]
		if FileAccess.file_exists(pad + ".import"):          # beeld en geluid zoals de import het maakte; het bestand zelf hoeft dan niet mee
			var c := ConfigFile.new()
			fout = maxi(fout, c.load(pad + ".import")) as Error
			mee = [pad + ".import", str(c.get_value("remap", "path", ""))]
		elif regel.get_extension() in ["png", "ogg"]:
			print("PAKKET FOUT: %s is niet ingelezen" % regel)
			fout = ERR_FILE_UNRECOGNIZED
		var kaal := doel.get_base_dir().path_join("scripts").path_join(regel)
		for f in mee: fout = maxi(fout, p.add_file(f, kaal if FileAccess.file_exists(kaal) else f)) as Error
		n += 1
	fout = maxi(fout, p.flush()) as Error
	var w := FileAccess.open(doel + ".pck.gz", FileAccess.WRITE)
	w.store_buffer(FileAccess.get_file_as_bytes(doel).compress(FileAccess.COMPRESSION_GZIP))
	w.close()
	DirAccess.remove_absolute(doel)
	print("PAKKET %s: %s, %d bestanden, %d B" % ["GOED" if fout == OK and n > 0 else "FOUT %d" % fout, doel.get_file(), n, FileAccess.get_file_as_bytes(doel + ".pck.gz").size()])
	return fout == OK and n > 0
