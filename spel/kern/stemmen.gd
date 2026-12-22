# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stemmen
extends HTTPRequest
## Haalt de stemmen van een aflevering na de start op, in delen, als pakketten naast het spel (gereedschap/stemmen/pakket.gd maakt ze).
##   Stemmen.haal("aflevering1")
## Eerst "begin". Verlaat het kind de eerste plek, dan steeds de plek waar het is of al was, en "onderweg". Zo blijft het eerste bezoek klein. Bij een volgend
## bezoek komt de rest er vanzelf achteraan, een voor een, en dan is alles er ook zonder internet: de delen staan in GROOT (gereedschap/spel/export.sh), dus
## waker.js bewaart ze met een hash. Is een deel er nog niet, of lukt het ophalen niet, dan is er alleen tekst en gaat het spel gewoon door.

const KEER := 4                   ## zo vaak proberen we een deel, met steeds langer ertussen
static var klaar := {}            ## aflevering -> [de delen die er zijn]
static var _loopt := {}

var afl := ""
var map := ""
var delen: Array = ["begin"]      ## alles wat er te halen is; "begin" weet de rest
var alles := false                ## niet het eerste bezoek
var _keer := {}

static func haal(welke: String) -> void:
	if _loopt.has(welke): return
	_loopt[welke] = true
	if not OS.has_feature("web") or DirAccess.dir_exists_absolute("res://verhaal/%s/stemmen" % welke): return      # in de editor en in de proeven staan ze er gewoon
	klaar[welke] = []
	var s := Stemmen.new()
	s.name = "Stemmen"
	s.afl = welke
	s.map = "res://verhaal/%s/stemmen/" % welke
	(Engine.get_main_loop() as SceneTree).root.add_child(s)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	accept_gzip = false                                      # anders pakt Godot een antwoord dat de browser al uitpakte nog eens uit
	timeout = 120.0
	alles = str(JavaScriptBridge.eval("(() => { try { const s = localStorage, n = 'leesspel-stemmen', w = s.getItem(n); s.setItem(n, '1'); return w || ''; } catch { return ''; } })()", true)) == "1"
	while true:
		var gehad: Array = klaar[afl] + _keer.keys().filter(func(x: String) -> bool: return _keer[x] >= KEER)
		var nodig := volgende(delen, gehad, Staat.plek, Staat.vlaggen, false)
		var d := nodig if nodig != "" else volgende(delen, gehad, Staat.plek, Staat.vlaggen, alles)
		if d == "" and delen.all(func(x: String) -> bool: return gehad.has(x)): break
		if d != "" and not await _haal(d):
			_keer[d] = _keer.get(d, 0) + 1
			await get_tree().create_timer(5.0 * _keer[d] * _keer[d]).timeout
		if nodig == "": await get_tree().create_timer(0.5).timeout        # wat het kind nu nodig heeft komt achter elkaar door, de rest rustig aan
	queue_free()

## Welk deel nu aan de beurt is; "" = niets.
static func volgende(alle: Array, gehad: Array, plek: String, vlaggen: Dictionary, alles_: bool) -> String:
	if not gehad.has("begin"): return "begin"
	var wil: Array = [plek]
	for v: String in vlaggen: if v.begins_with("was:"): wil.append(v.trim_prefix("was:"))
	if wil.any(func(p: String) -> bool: return alle.has(p)): wil.insert(1, "onderweg")      # de eerste plek zit in "begin" en heeft geen eigen deel
	if alles_: wil += alle
	for d: String in wil: if alle.has(d) and not gehad.has(d): return d
	return ""

func _haal(deel: String) -> bool:
	var naam := "stemmen-%s-%s.pck" % [afl, deel]
	if request(str(JavaScriptBridge.eval("new URL('%s.gz', location.href).href" % naam, true))) != OK: return false
	var u: Array = await request_completed
	if u[0] != RESULT_SUCCESS or u[1] != 200: return _zeg(deel, false)
	# In het geheugen en niet in user://, anders schrijft Godot het ook nog in de opslag van de browser. (`download_file` schrijft in de browser niets.)
	var heel: PackedByteArray = u[3]
	if heel.slice(0, 4) != "GDPC".to_ascii_buffer() and not heel.is_empty(): heel = heel.decompress_dynamic(64 << 20, FileAccess.COMPRESSION_GZIP)      # sommige servers pakken het zelf al uit
	var f := FileAccess.open("/tmp/" + naam, FileAccess.WRITE) if not heel.is_empty() else null
	if f == null: return _zeg(deel, false)
	f.store_buffer(heel)
	f.close()
	if not ProjectSettings.load_resource_pack("/tmp/" + naam, false): return _zeg(deel, false)
	if deel == "begin":
		var l = JSON.parse_string(FileAccess.get_file_as_string(map + "delen.json"))
		if l is Array: delen = l
		Geluid._tijden.erase(map)                            # wie er te vroeg om vroeg kreeg niets
	klaar[afl].append(deel)
	return _zeg(deel, true)

func _zeg(deel: String, goed: bool) -> bool:
	if OS.is_debug_build(): print("[proef] stemmen %s %s %s" % [afl, deel, "klaar" if goed else "niet gelukt"])
	return goed
