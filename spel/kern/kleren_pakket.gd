# SPDX-License-Identifier: GPL-3.0-or-later
class_name KlerenPakket
extends HTTPRequest
## Haalt de kleren van een spelersdier op, als een pakket naast het spel: kleren-hond.pck.gz (gereedschap/kunst/kleren/pakket.gd maakt het). Een kind speelt
## met een van de vier, dus de andere drie hoeft het niet op te halen, en die van Komma pas als hij iets anders aantrekt. Kleren.is_er() roept dit aan; staan de kleren gewoon in het spel, dan gebeurt er niets.
## Het gaat net als bij de losse woorden (stemmen.gd): waker.js bewaart het pakket met een hash, dus daarna is het er ook zonder internet.

const KEER := 4                   ## zo vaak proberen we het, met steeds langer ertussen
static var _loopt := {}

var dier := ""

static func haal(welk: String) -> void:
	if _loopt.has(welk) or not OS.has_feature("web"): return
	_loopt[welk] = true
	var p := KlerenPakket.new()
	p.dier = welk
	p.name = "Kleren_" + welk
	(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(p)      # uitgesteld: dit begint vaak terwijl er een dier wordt neergezet

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	accept_gzip = false                                      # anders pakt Godot een antwoord dat de browser al uitpakte nog eens uit
	timeout = 60.0
	for i in KEER:
		var er := await _haal()
		if OS.is_debug_build(): print("[proef] kleren %s %s" % [dier, "klaar" if er else "niet gelukt"])
		if er:
			Kleren.nu.veranderd.emit("komma" if dier == "muis" else "speler")
			break
		await get_tree().create_timer(5.0 * (i + 1) * (i + 1)).timeout
	_loopt.erase(dier)                                       # niet gelukt: een volgende keer dat het dier in beeld komt weer
	queue_free()

func _haal() -> bool:
	var naam := "kleren-%s.pck" % dier
	if request(str(JavaScriptBridge.eval("new URL('%s.gz', location.href).href" % naam, true))) != OK: return false
	var u: Array = await request_completed
	if u[0] != RESULT_SUCCESS or u[1] != 200: return false
	return open_(u[3], "/tmp/" + naam)

## Zet een opgehaald pakket (nog door gzip, of al uitgepakt door de browser) klaar.
static func open_(heel: PackedByteArray, pad: String) -> bool:
	if heel.size() < 4: return false
	if heel.slice(0, 4) != "GDPC".to_ascii_buffer(): heel = heel.decompress_dynamic(16 << 20, FileAccess.COMPRESSION_GZIP)
	var f := FileAccess.open(pad, FileAccess.WRITE) if not heel.is_empty() else null
	if f == null: return false
	f.store_buffer(heel)
	f.close()
	return ProjectSettings.load_resource_pack(pad, false)
