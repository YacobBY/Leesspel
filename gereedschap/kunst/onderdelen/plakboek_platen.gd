# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/plakboek_platen.png + .json: <aflevering> = de vaste foto van 200 x 150 voor het plakboek, voor wie die aflevering oversloeg of wiens
## foto weg is. Bron: onderdelen/platen/<aflevering>.png, een uitsnede van een plek op ware grootte (1 pixel = 1 kunstpixel).   bak.sh plakboek_platen
## aflevering2 is het perron in het goud, zoals erbij/station.gd het laat zien als de sleep voorbijkomt.
## aflevering3 is de markt in de winter met het dier van sneeuw (oren, rond, muts: het gewone geval), Dons en Dot.
## aflevering4 is het kasteel in de lange nacht: Krul slaapt op zijn rek, de draak in zijn toren, en jullie kijken naar het sterrenbeeld.
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")

static func bak(uit: String) -> void:
	var platen := {}
	for f in DirAccess.get_files_at("res://onderdelen/platen"):
		if not f.ends_with(".png"): continue
		var img := Image.new()
		img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://onderdelen/platen/" + f))
		if img.get_size() != Vector2i(200, 150): push_error("plakboek_platen: %s is niet 200 x 150" % f)
		img.convert(Image.FORMAT_RGBA8)
		platen[f.get_basename()] = Art.Plaat.new(img, 0, 0)
	var at := Teken.atlas(platen, 402)
	Teken.bewaar(at[0], uit + "/plakboek_platen.png")
	load("res://kern/bak.gd")._schrijf(uit + "/plakboek_platen.json", {"platen": at[1]})
