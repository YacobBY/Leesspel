# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stemmen
extends HTTPRequest
## Haalt de stemmen van een aflevering na de start op, als pakket naast het spel (gereedschap/stemmen/pakket.gd maakt het).
##   Stemmen.haal("aflevering1")
## Tot het er is praat iedereen zonder stem; mislukt het ophalen, dan blijft dat zo en gaat het spel gewoon door. Staat het pakket in GROOT
## (gereedschap/spel/export.sh), dan bewaart waker.js het vanzelf, met een hash, en is het er ook zonder internet.

static var klaar := {}            ## aflevering -> true als de stemmen er zijn
static var _bezig := {}

static func haal(afl: String) -> void:
	if klaar.has(afl) or _bezig.has(afl): return
	if not OS.has_feature("web") or DirAccess.dir_exists_absolute("res://verhaal/%s/stemmen" % afl):   # in de editor en in de proeven staan ze er gewoon
		klaar[afl] = true
		return
	_bezig[afl] = true
	var s := Stemmen.new()
	s.name = "Stemmen"
	(Engine.get_main_loop() as SceneTree).root.add_child(s)
	s._haal(afl)

func _haal(afl: String) -> void:
	var adres := str(JavaScriptBridge.eval("new URL('stemmen-%s.pck.gz', location.href).href" % afl, true))
	accept_gzip = false                                      # anders pakt Godot een antwoord dat de browser al uitpakte nog eens uit
	if request(adres) == OK:
		var u: Array = await request_completed
		# In het geheugen en niet in user://, anders schrijft Godot het ook nog in de opslag van de browser. (`download_file` schrijft in de browser niets.)
		var doel := "/tmp/stemmen-%s.pck" % afl
		var heel: PackedByteArray = u[3] if u[0] == RESULT_SUCCESS and u[1] == 200 else PackedByteArray()
		if heel.slice(0, 4) != "GDPC".to_ascii_buffer() and not heel.is_empty(): heel = heel.decompress_dynamic(64 << 20, FileAccess.COMPRESSION_GZIP)      # sommige servers pakken het zelf al uit
		var f := FileAccess.open(doel, FileAccess.WRITE) if not heel.is_empty() else null
		if f != null:
			f.store_buffer(heel)
			f.close()
			if ProjectSettings.load_resource_pack(doel, false): klaar[afl] = true
	_bezig.erase(afl)
	if OS.is_debug_build(): print("[proef] stemmen %s %s" % [afl, "klaar" if klaar.has(afl) else "niet gelukt"])
	queue_free()
