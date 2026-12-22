# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Pakt de stemmen van een aflevering in eigen pakketten, zodat het spel zelf klein blijft en de stemmen na de start komen (spel/kern/stemmen.gd).
## Elk pakket gaat door gzip: elk Vorbis-bestand begint met dezelfde 4 kB aan tabellen, en die vallen zo weg (een derde kleiner).
##   godot --headless --path spel --script <dit bestand> -- aflevering1 <doel>/stemmen-aflevering1.pck.gz      (na een import)
## Dat geeft stemmen-aflevering1-<deel>.pck.gz:
##   begin      wat een kind zeker hoort: het begin, wie er op de eerste plek woont, de vaste zinnen, de losse woorden; ook tijden.json en delen.json
##   onderweg   wat bij geen plek hoort: hints, dingen, borden
##   <plek>     wie daar woont en de grapjes van die plek

const ZEKER: Array[String] = ["vast", "begin"]
var _fout := OK

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var map := "res://verhaal/%s/stemmen" % a[0]
	var afl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/%s/aflevering.json" % a[0]))
	var start: String = afl["wereld"]["start"]["plek"]
	var begin := "a%d_" % int(afl["nummer"])
	var thuis := _thuis(afl["wonen"])
	var delen := {"begin": [map + "/tijden.json"]}
	for m: String in [map, map + "/woord"]:
		if not DirAccess.dir_exists_absolute(m): continue
		for f in DirAccess.get_files_at(m):
			if not f.ends_with(".ogg.import"): continue
			var in_deel: Array = ["begin"]
			if m == map:
				var stuk := f.trim_prefix(begin).get_slice("_", 0)
				if f.begins_with(begin): in_deel = ["begin"] if ZEKER.has(stuk) else thuis.get(stuk, ["onderweg"])
				else: in_deel = [stuk]
			for d: String in in_deel:
				if d == start: d = "begin"
				if not delen.has(d): delen[d] = []
				delen[d].append(m + "/" + f)
	var los := a[1].trim_suffix(".gz").trim_suffix(".pck")
	var lijst := los + "-delen.json"
	var w := FileAccess.open(lijst, FileAccess.WRITE)
	w.store_string(JSON.stringify(delen.keys()))
	w.close()
	var som := 0
	var regel := ""
	for d: String in delen:
		var n := _pak(delen[d], "%s-%s.pck" % [los, d], {map + "/delen.json": lijst} if d == "begin" else {})
		som += n
		regel += " %s %d" % [d, n]
	DirAccess.remove_absolute(lijst)
	print("PAKKET %s: samen %d B,%s" % ["GOED" if _fout == OK else "FOUT %d" % _fout, som, regel])
	quit(0 if _fout == OK and delen["begin"].size() > 1 else 1)

## gesprek -> de plekken waar het gevoerd wordt. Heeft iemand een vast adres (zonder voorwaarde), dan alleen daar: elders komt hij pas later in het verhaal,
## en dan haalt Stemmen ook alles op van plekken waar het kind al was.
func _thuis(wonen: Array) -> Dictionary:
	var alle := {}
	var vast := {}
	for w: Dictionary in wonen:
		var in_ := vast if w["als"] == null else alle
		if not in_.has(w["gesprek"]): in_[w["gesprek"]] = []
		if not in_[w["gesprek"]].has(w["plek"]): in_[w["gesprek"]].append(w["plek"])
	alle.merge(vast, true)
	return alle

func _pak(paden: Array, doel: String, erbij: Dictionary) -> int:
	var p := PCKPacker.new()
	_ziet(p.pck_start(doel))
	for pad: String in erbij: _ziet(p.add_file(pad, erbij[pad]))
	for pad: String in paden:
		_ziet(p.add_file(pad, pad))
		if not pad.ends_with(".import"): continue
		var c := ConfigFile.new()
		_ziet(c.load(pad))
		var ingepakt := str(c.get_value("remap", "path", ""))
		_ziet(p.add_file(ingepakt, ingepakt))
	_ziet(p.flush())
	var f := FileAccess.open(doel + ".gz", FileAccess.WRITE)
	f.store_buffer(FileAccess.get_file_as_bytes(doel).compress(FileAccess.COMPRESSION_GZIP))
	f.close()
	DirAccess.remove_absolute(doel)
	return FileAccess.get_file_as_bytes(doel + ".gz").size()

func _ziet(fout: int) -> void:
	_fout = maxi(_fout, fout) as Error
