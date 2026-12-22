extends SceneTree
# Kladscript: bakt een rij platen uit het rekenspel in beide stijlen naar de map in PLATEN_UIT.
func _initialize() -> void:
	await process_frame
	var art = root.get_node("Art")
	var uit := OS.get_environment("PLATEN_UIT").path_join("")
	var namen := ["boom","bakoven","kar","lantaarn","bloemstruik","hekx","hekz","souvenirkraam","hoedenkraam","bankje","pol0","pol1","pol2","pol3","koekbord","pompoenen","zonnebloem","luifel","bloembak","bloemen","mand","kist","winkelbord","rozenboog","parasol","keukenkar","bakplaat","plant","poort","kruiwagen","zak"]
	for stijl in ["voxel", "pixel"]:
		art.zet_stijl(stijl)
		var g := 6 if stijl == "voxel" else 2
		for n in namen:
			_schrijf(art.plaat(n, g), uit + stijl + "_" + n + ".png")
		for kind in ["vos","hond","gans","varken","konijn","poes"]:
			for pose in ["rust","blijA","zit"]:
				_schrijf(art.plaat("gast_" + kind, g, {"pose": pose}), uit + "%s_%s_%s.png" % [stijl, kind, pose])
				_schrijf(art.plaat("gast_" + kind, g, {"pose": pose, "pak": "bakker"}), uit + "%s_%s_%s_bakker.png" % [stijl, kind, pose])
	quit(0)

func _schrijf(p, pad: String) -> void:
	if p == null:
		print("geen: ", pad); return
	var b: Image = p.tex.get_image()
	b.save_png(pad)
