# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Draait elke test_*-methode uit tests/test_*.gd op een vers exemplaar.
## Elke ERROR van de motor tijdens een proef is ook een fout: een SCRIPT ERROR breekt een
## testmethode stil af en zou anders als "goed" tellen.  (Naar het rekenspel.)

class Teller extends Logger:
	var regels: Array[String] = []
	func _log_error(functie: String, bestand: String, regel: int, code: String, reden: String,
			_editor: bool, soort: int, _sporen: Array) -> void:
		if soort != Logger.ERROR_TYPE_WARNING:
			regels.append("%s:%d %s %s" % [bestand.get_file(), regel, code if code != "" else functie, reden])

func _initialize() -> void:
	await process_frame                      # de autoloads hebben hun _ready nog niet gehad
	var teller := Teller.new()
	OS.add_logger(teller)
	root.size = Vector2i(360, 780)
	var goed := 0
	var t0 := Time.get_ticks_msec()
	var mis := 0
	var verwacht := 0
	var filter := OS.get_environment("LEES_TEST_FILTER")
	for f in DirAccess.get_files_at("res://tests"):
		if not (f.begins_with("test_") and f.ends_with(".gd")) or (filter != "" and not f.contains(filter)):
			continue
		var scr: GDScript = load("res://tests/" + f)
		var namen: Array[String] = []
		if scr != null and scr.can_instantiate():
			for m in scr.get_script_method_list():
				if str(m["name"]).begins_with("test_"):
					namen.append(m["name"])
		if namen.is_empty():                 # een parseerfout geeft een leeg script, geen null
			mis += 1
			print("FOUT  %s: laadt niet of heeft geen test_-methode" % f)
			continue
		for naam in namen:
			var p = scr.new()                # zonder type: dit script laadt voor de autoloads er zijn
			teller.regels.clear()
			await p.call(naam)               # await ook als het geen coroutine is
			var m: Array = p.meldingen.duplicate()
			if teller.regels.size() != p.verwachte_fouten:
				m.append("%d motorfouten, %d verwacht: %s" % [teller.regels.size(), p.verwachte_fouten, teller.regels])
			verwacht += p.verwachte_fouten
			if m.is_empty():
				goed += 1
				print("ok    %s.%s" % [f, naam])
			else:
				mis += 1
				print("FOUT  %s.%s" % [f, naam])
				for r in m:
					print("      ", r)
	print("----\n%d goed, %d fout, %d ms\nverwachte motorfouten: %d" % [goed, mis, Time.get_ticks_msec() - t0, verwacht])
	quit(1 if mis > 0 or goed == 0 else 0)
