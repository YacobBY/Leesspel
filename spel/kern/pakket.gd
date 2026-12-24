# SPDX-License-Identifier: GPL-3.0-or-later
class_name Pakket
extends HTTPRequest
## Haalt een pakket met beeld, geluid of een verhaal op en opent het. Wat in welk pakket zit, en wat een aflevering nodig heeft, staat in
## res://pakketten.json; de rest zit in het eerste pakket en is er altijd. In de editor en in de proeven staat alles er gewoon.
##
##   if await Pakket.zorg(Pakket.van("aflevering2")): ...              true = alles is open. Is het dat al, dan duurt dit niets
##   await Pakket.zorg(["p-dal"], func(deel: float): ...)              0 tot 1, elk beeld
##   Pakket.van_vorm("slee")                                          ["p-afl3"]: daar zit de code van die speelvorm in. Oefening.haal() wacht erop
##   Pakket.vraag_kas()        en daarna  Pakket.op_toestel("aflevering3")      ook zonder internet te spelen?
##
## Zo gaat het: de pagina (web/waker.js) geeft het pakket uit haar kas, of haalt het van het net, kijkt of de inhoud bij deze versie hoort, en bewaart
## het. Daarna is het er ook zonder internet. Sluiten kan niet: een open pakket blijft in het geheugen tot de pagina dichtgaat.

const LIJST := "res://pakketten.json"
## Zo lang wacht het tussen de pogingen (s). Een kind dat wacht krijgt sneller antwoord dan iets wat op de achtergrond komt.
const WACHT := [1.0, 3.0, 6.0]
const WACHT_STIL := [5.0, 20.0, 45.0]

## naam -> true: ligt op dit toestel. `alle` = wat er te halen is. `net` = de browser denkt dat er internet is. Alle drie van de pagina, na vraag_kas().
static var in_kas := {}
static var alle := []
static var net := true
## Op de server staat al een nieuwere versie van het spel; na een keer herladen is die er.
static var verouderd := false
## Dit toestel kan een pakket niet bewaren: het moet elke keer opnieuw van het net.
static var vol := false
## Iets waar een kind op wacht wil al twee keer niet komen: geen lijn, of een server die niets geeft.
static var hapert := false
static var mist := []            ## in een proef: deze pakketten zijn er niet (anders ligt daar alles er)
static var _open := {}
static var _loopt := {}          ## naam -> Pakket
static var _deel := {}           ## naam -> 0 tot 1
static var _luistert := false
static var _lijst := {}          ## pakketten.json

var naam := ""
var stil := false

## Wat een aflevering nodig heeft; [] = alles zit al in het eerste pakket.
static func van(aflevering: String) -> Array: return _uit_lijst("afleveringen").get(aflevering, [])

## Waar de code van een speelvorm zit (schermen/<vorm>/); [] = in het eerste pakket. Tot dat open is bestaat de vorm niet: noem hem dus alleen als naam.
static func van_vorm(vorm: String) -> Array:
	var v: Dictionary = _uit_lijst("vormen").get(vorm, {})
	return [v["pakket"]] if v.has("pakket") else []

static func _uit_lijst(deel: String) -> Dictionary:
	if _lijst.is_empty() and FileAccess.file_exists(LIJST): _lijst = JSON.parse_string(FileAccess.get_file_as_string(LIJST))
	return _lijst.get(deel, {})

static func open(naam_: String) -> bool:
	return _open.has(naam_) or not OS.has_feature("web") and not naam_ in mist

## Is deze aflevering nu te spelen zonder dat er iets van internet moet komen?
static func op_toestel(aflevering: String) -> bool:
	return van(aflevering).all(func(n: String) -> bool: return open(n) or in_kas.has(n))

## `achter` = niemand wacht erop (losse woorden, kleren, dierentaal).
static func zorg(namen: Array, voortgang := Callable(), achter := false) -> bool:
	var mis := namen.filter(func(n: String) -> bool: return not open(n))
	if mis.is_empty(): return true
	_luister()
	var boom := Engine.get_main_loop() as SceneTree
	for n: String in mis:
		if _loopt.has(n):
			_loopt[n].stil = _loopt[n].stil and achter
			continue
		var p := Pakket.new()
		p.naam = n
		p.stil = achter
		p.name = "Pakket_" + n
		_loopt[n] = p
		_deel[n] = 0.0
		boom.root.add_child.call_deferred(p)               # uitgesteld: dit begint soms terwijl er een dier wordt neergezet
	while mis.any(func(n: String) -> bool: return _loopt.has(n)):
		if voortgang.is_valid(): voortgang.call(mis.reduce(func(s: float, n: String) -> float: return s + float(_deel.get(n, 0.0)), 0.0) / mis.size())
		await boom.process_frame
	return mis.all(open)

## Vraagt de pagina wat er op het toestel ligt; het antwoord staat een paar beelden later in `in_kas` en `net`.
static func vraag_kas() -> void:
	_luister()
	Brug.stuur("pakketten")

## Haalt pakketten die zo beginnen van het toestel. Wat open is blijft bruikbaar tot de pagina dichtgaat, maar wie er weer om vraagt haalt het opnieuw.
static func ruim_op(begin: String) -> void:
	for lijst: Dictionary in [_open, in_kas]: for n: String in lijst.keys(): if n.begins_with(begin): lijst.erase(n)
	Brug.stuur("pakketten_weg", {"begin": begin})

static func _luister() -> void:
	if _luistert: return
	_luistert = true
	Brug.bericht.connect(_op_bericht)

static func _op_bericht(soort: String, b: Dictionary) -> void:
	match soort:
		"pakketten":
			in_kas = {}
			for n in b.get("heb", []): in_kas[str(n)] = true
			alle = b.get("alle", [])
			net = bool(b.get("net", true))
		"pakket": _deel[str(b.get("naam", "")).trim_suffix(".pck.gz")] = float(b.get("binnen", 0)) / maxf(1.0, float(b.get("totaal", 1)))
		"pakket_vol":
			vol = true
			in_kas.erase(str(b.get("naam", "")).trim_suffix(".pck.gz"))

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	accept_gzip = false                                      # anders pakt Godot een antwoord dat de browser al uitpakte nog eens uit
	var goed := false
	for i in WACHT.size() + 1:
		var code := await _haal()
		goed = code == 200
		if goed or not stil and i > 0: hapert = not goed
		if OS.is_debug_build(): print("[proef] pakket %s %s" % [naam, "open" if goed else "niet gelukt (%d)" % code])
		if code == 409: verouderd = true
		if goed or code in [404, 409] or i == WACHT.size(): break
		vraag_kas()
		var t0 := Time.get_ticks_msec()                       # elk beeld kijken: komt er een kind op wachten, dan telt meteen de korte pauze
		while Time.get_ticks_msec() - t0 < (WACHT_STIL if stil else WACHT)[i] * 1000.0: await get_tree().process_frame
		if not net and not in_kas.has(naam) and not stil: break
	_loopt.erase(naam)                                       # niet gelukt: wie er later weer om vraagt begint opnieuw
	queue_free()

func _haal() -> int:
	if request(str(JavaScriptBridge.eval("new URL('%s.pck.gz', location.href).href" % naam, true))) != OK: return 0
	var u: Array = await request_completed
	if u[0] != RESULT_SUCCESS or u[1] != 200: return int(u[1])
	if not maak_open(naam, u[3]): return 0
	in_kas[naam] = true
	return 200

## Opent een opgehaald pakket (nog door gzip, of al uitgepakt door de browser). Daarna vergeet het spel de lege antwoorden van toen het er nog niet was.
static func maak_open(naam_: String, heel: PackedByteArray) -> bool:
	if heel.size() < 4: return false
	if heel.slice(0, 4) != "GDPC".to_ascii_buffer(): heel = heel.decompress_dynamic(64 << 20, FileAccess.COMPRESSION_GZIP)
	# In het geheugen en niet in user://, anders schrijft Godot het ook nog in de opslag van de browser. (`download_file` schrijft in de browser niets.)
	var pad := "/tmp/%s.pck" % naam_
	var f := FileAccess.open(pad, FileAccess.WRITE) if not heel.is_empty() else null
	if f == null: return false
	f.store_buffer(heel)
	f.close()
	if not ProjectSettings.load_resource_pack(pad, false): return false
	_open[naam_] = true
	Platen.vergeet_lege()
	Geluid.erbij(naam_)
	return true
