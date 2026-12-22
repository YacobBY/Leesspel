# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Draait een proefbestand voor maar een verhaal; test.sh doet dat naast elkaar voor elk bestand dat zijn verhalen uit `_verhalen()` haalt, anders duurt
## dat ene bestand langer dan al het andere samen.   godot --headless --path spel --script <dit bestand> -- test_aflevering.gd aflevering3
## Zelfde uitvoer en zelfde strengheid als spel/tests/run_tests.gd: ook een onverwachte ERROR van de motor is een fout.

class Teller extends Logger:
	var regels: Array[String] = []
	func _log_error(functie: String, bestand: String, regel: int, code: String, reden: String, _editor: bool, soort: int, _sporen: Array) -> void:
		if soort != Logger.ERROR_TYPE_WARNING: regels.append("%s:%d %s %s" % [bestand.get_file(), regel, code if code != "" else functie, reden])

func _initialize() -> void:
	await process_frame                      # de autoloads
	var teller := Teller.new()
	OS.add_logger(teller)
	root.size = Vector2i(360, 780)
	var w := OS.get_cmdline_user_args()
	var scr := GDScript.new()
	scr.source_code = "extends \"res://tests/%s\"\nfunc _verhalen() -> Array[String]: return [\"%s\"]\n" % [w[0], w[1]]
	var goed := 0
	var mis := 0
	var verwacht := 0
	var t0 := Time.get_ticks_msec()
	if scr.reload() == OK:
		for m in scr.get_script_method_list():
			var naam := str(m["name"])
			if not naam.begins_with("test_"): continue
			var p = scr.new()
			teller.regels.clear()
			await p.call(naam)
			var uit: Array = p.meldingen.duplicate()
			if teller.regels.size() != p.verwachte_fouten: uit.append("%d motorfouten, %d verwacht: %s" % [teller.regels.size(), p.verwachte_fouten, teller.regels])
			verwacht += p.verwachte_fouten
			if uit.is_empty(): goed += 1
			else: mis += 1
			print("%s %s (%s).%s" % ["ok   " if uit.is_empty() else "FOUT ", w[0], w[1], naam])
			for r in uit: print("      ", r)
	print("----\n%d goed, %d fout, %d ms\nverwachte motorfouten: %d" % [goed, mis, Time.get_ticks_msec() - t0, verwacht])
	quit(1 if mis > 0 or goed == 0 else 0)
