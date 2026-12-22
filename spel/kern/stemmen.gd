# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stemmen
extends HTTPRequest
## Haalt de losse woorden van een aflevering op (de hulp bij een moeilijk woord), als een pakket naast het spel (gereedschap/stemmen/pakket.gd maakt het).
##   Stemmen.haal("aflevering1")
## Zo blijft het eerste bezoek klein. Het pakket staat in GROOT (gereedschap/spel/export.sh), dus waker.js bewaart het met een hash en daarna is het er ook
## zonder internet. Is het er nog niet, of lukt het ophalen niet, dan helpt de stem van het toestel, of alleen het woord in stukjes.

const KEER := 4                   ## zo vaak proberen we het, met steeds langer ertussen
static var klaar := {}            ## aflevering -> of het er is
static var _loopt := {}

var afl := ""

static func haal(welke: String) -> void:
	if _loopt.has(welke): return
	_loopt[welke] = true
	if not OS.has_feature("web") or DirAccess.dir_exists_absolute("res://verhaal/%s/stemmen" % welke): return      # in de editor en in de proeven staan ze er gewoon
	var s := Stemmen.new()
	s.name = "Stemmen"
	s.afl = welke
	(Engine.get_main_loop() as SceneTree).root.add_child(s)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	accept_gzip = false                                      # anders pakt Godot een antwoord dat de browser al uitpakte nog eens uit
	timeout = 120.0
	for i in KEER:
		klaar[afl] = await _haal()
		if OS.is_debug_build(): print("[proef] woorden %s %s" % [afl, "klaar" if klaar[afl] else "niet gelukt"])
		if klaar[afl]: break
		await get_tree().create_timer(5.0 * (i + 1) * (i + 1)).timeout
	queue_free()

func _haal() -> bool:
	var naam := "woorden-%s.pck" % afl
	if request(str(JavaScriptBridge.eval("new URL('%s.gz', location.href).href" % naam, true))) != OK: return false
	var u: Array = await request_completed
	if u[0] != RESULT_SUCCESS or u[1] != 200: return false
	# In het geheugen en niet in user://, anders schrijft Godot het ook nog in de opslag van de browser. (`download_file` schrijft in de browser niets.)
	var heel: PackedByteArray = u[3]
	if heel.slice(0, 4) != "GDPC".to_ascii_buffer() and not heel.is_empty(): heel = heel.decompress_dynamic(64 << 20, FileAccess.COMPRESSION_GZIP)      # sommige servers pakken het zelf al uit
	var f := FileAccess.open("/tmp/" + naam, FileAccess.WRITE) if not heel.is_empty() else null
	if f == null: return false
	f.store_buffer(heel)
	f.close()
	return ProjectSettings.load_resource_pack("/tmp/" + naam, false)
