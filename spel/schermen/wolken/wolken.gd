# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De wolken van Soes. Drie wolken drijven binnen, elk met een woord; Soes wenst iets. Het kind kiest er een, schrijft het woord letter voor letter op de
## wolk en leest de toverzin, en dan is de wolk het. Past het niet bij de wens, dan is dat een grap van Soes, en even mooi. Het woord onthoudt het kind zelf; het komt
## er klein onder te staan als er een letter wegwaait, bij een hint, en als het lang stil is.
##   "in": {"stof": "wolk" (avond) | "papier" (dag), "kies": 3, "opgaven" of "woorden": [["zwemt", ["vis", "sok", "pan"]], ...] (met een Z als derde: zo vraagt Soes het in dit verhaal), "zaad", "ging": [woorden],
##          "keer": 0, "begin", "weer", "slot": Z[]}      alles mag weg      uitkomst: "goed"
## regels.gd = woorden, wensen en zinnen, zonder beeld; lucht.gd = alles wat er te zien is.

const Regels := preload("res://schermen/wolken/regels.gd")
const Lucht := preload("res://schermen/wolken/lucht.gd")
const WERK := 345.0                    ## eenheden onder het toneel: daar ligt het tekenvlak, en het vel als er iemand praat
const SPIEK_NA := 12.0                 ## s zonder een streep: dan komt het woord eronder te staan
const HOUD_S := 0.45                   ## zo lang op een woord houden: hulp

signal _gekozen(nr: int)

var lucht := Lucht.new()
var vlak := TekenVlak.new()
var ballon := SpreekBallon.nieuw()     ## de wens van Soes blijft staan zolang het kind kiest
var _opgaven: Array = []
var _nr := 0
var _woord := ""                       ## wat het kind koos
var _af := 0                           ## zoveel letters staan er al
var _hangt: Array = []                 ## wat de vorige wolken werden
var _gevonden: Array = []
var _hulp := false                     ## bij deze wolk hielp er iemand
var _mis := 0
var _druk := {}                        ## de vinger ligt op een woord: {"plek", "zin", "nr", "tijd"}
var _zei := ""

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array:
	var uit := []
	for o: Array in Regels.opgaven(in_):
		var w := Regels.goed(o)
		uit.append({"tik": "woord%d" % (o[1].find(w) + 1)})
		for l in w: uit.append({"schrijf": l})
		uit.append({"lees": 1})
	return uit + [{"lees": 1}]

func bouw() -> void:
	var vorig: Variant = oud.get("opgaven")
	if vorig is Array and not vorig.is_empty() and Regels.keur({"opgaven": vorig}).is_empty():
		_opgaven = vorig
		_nr = clampi(int(oud["nr"]) if oud.get("nr") is float or oud.get("nr") is int else 0, 0, _opgaven.size())
		if _nr < _opgaven.size() and oud.get("woord") is String and oud["woord"] in _opgaven[_nr][1]:
			_woord = oud["woord"]
			_af = clampi(int(oud["af"]) if oud.get("af") is float or oud.get("af") is int else 0, 0, _woord.length())
		if oud.get("hangt") is Array: _hangt = oud["hangt"].filter(func(w: Variant) -> bool: return w is String and Regels.WOORDEN.has(w)).slice(0, _nr)
	else:
		oud = {}
		_opgaven = Regels.opgaven(invoer)
	lucht.bouw(str(invoer.get("stof", "wolk")), maatje)
	lucht.hing_al(_hangt)
	maak_raam().add_child(lucht)
	vang_rechts()
	vlak.stijl = "nacht" if lucht.stof == "wolk" else "hout"
	vlak.hide()
	vlak.nog_niet.connect(func(soort: String) -> void:
		if soort != "anders": return
		lucht.spiek()
		poging(false))
	vlak.raak.connect(zwijg_los)
	hint_los = true
	add_child(vlak)
	ballon.boven = false
	ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ballon.hide()
	add_child(ballon)
	strook.wijs = func(wie: String) -> float: return lucht.wie(wie).position.x * lucht.maat
	strook.woord.connect(_op_woord)
	hints = _hints("kies")
	resized.connect(_schik)
	_schik()
	lucht.diep = _toneel()
	_schik()

## Zover is de lucht te zien als er geschreven of gepraat wordt. In het boek ligt dat ernaast en blijft het duin onderaan; een haartje hoger, zodat _schik na het
## draaien nog weet hoe het hoort.
func _toneel() -> float: return (size.y - Hoofd.randen[3] - WERK) / lucht.maat if not Hoofd.boek else size.y * 270.0 / size.x - 0.01

## De wolken van dons hangen in de avond, ook als je het overdag speelt.
func boeklicht() -> Array: return Boek.AVOND if lucht.stof == "wolk" else []

func gedraaid() -> void:
	_schik()

func _schik() -> void:
	var hoog := lucht.diep < lucht.heel
	lucht.leg(size.x / 270.0, size.y * 270.0 / size.x)
	strook.toneel = _toneel()
	lucht.diep = _toneel() if hoog else lucht.heel
	vlak.size = Vector2(minf(size.x - 30.0, 440.0), 320.0)
	vlak.position = Vector2((size.x - vlak.size.x) * 0.5, _toneel() * lucht.maat + 10.0)
	if Hoofd.boek:
		var r := bladzij_rechts(true)
		vlak.size = Vector2(r.size.x - 24.0, r.size.y - Hoofd.randen[3] - 12.0)
		vlak.position = r.position + Vector2(12.0, 0.0)
	if ballon.visible: _zet_ballon()

func _zet_ballon() -> void:
	ballon.links = Hoofd.boek
	ballon.boven = false
	if Hoofd.boek:                                             # op het vel, waar anders zijn ballon staat als hij praat
		var r := bladzij_rechts(true)
		ballon.size = Vector2(r.size.x - 24.0, SpreekBallon.hoogte(ballon.tekst(), r.size.x - 24.0))
		ballon.position = r.position + Vector2(12.0, 25.0)
		ballon.links = strook.koppen.midden("dommel") < 0.0      # staat hij groot op de bladzij, dan wijst de punt naar zijn kop
		ballon.boven = not ballon.links
		ballon.punt = 0.5 if ballon.links else clampf((strook.koppen.midden("dommel") - 12.0) / ballon.size.x, 0.08, 0.92)
		lucht.ballon = 0.0
		return
	var breed := vel()
	ballon.size = Vector2(breed, SpreekBallon.hoogte(ballon.tekst(), breed))
	ballon.position = Vector2((size.x - breed) * 0.5, (lucht.heel - 78.0) * lucht.maat - ballon.size.y)
	ballon.punt = clampf((lucht.soes.position.x + 14.0) * lucht.maat / breed, 0.08, 0.9)
	lucht.ballon = ballon.size.y / lucht.maat

func _hints(deel_: String) -> Array:
	return Regels.HINTS[deel_].map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})

## Een nieuw stuk van het spel heeft zijn eigen drie hints.
func _begin_deel(d: String) -> void:
	if deel != "": nieuwe_opgave()
	deel = d
	hints = _hints(d)

func _zinnen(naam: String) -> Array:
	return invoer[naam] if invoer.has(naam) else Regels.ZINNEN["papier" if naam == "begin" and lucht.stof == "papier" else naam]

# ------------------------------------------------------------------ het spel

func speel() -> void:
	if oud.is_empty(): await strook.zeg(_zinnen("begin" if int(invoer.get("keer", 0)) == 0 else "weer"))
	while _nr < _opgaven.size(): await _wolk()
	await _slot()
	if lucht.stof == "papier" and Verhaal.nu != null: Verhaal.nu._onthoud("wolken", "+".join(_hangt.slice(-3)))      # die blijven boven de wolk hangen (wereld/woordwolkjes.gd)
	af("goed")

func _wolk() -> void:
	var o: Array = _opgaven[_nr]
	_hulp = false
	if _woord == "": await _kies(o)
	else: lucht.zet_groot(_woord, _af)
	await _schrijf()
	deel = "lees"
	lucht.gloei_woord()
	await strook.vraag([["sp_wolken_t_" + _woord, Regels.WOORDEN[_woord][0]]], {"per_woord": true})
	deel = "tover"
	bezig = true
	lucht.soes_ligt = false
	var past := Regels.past(o[0], _woord)
	var d: Lucht.Ding = await lucht.tover()
	lucht.doe("dommel", "wuif" if past else "kijk", 1800)
	lucht.doe("komma", "juich", 2600 if past else 900)
	await lucht.kunstje(d)
	if past: await lucht.rondje(d)
	await lucht.praat(d, _toneel())
	bezig = false
	await strook.zeg(Regels.na(o[0], _woord))
	_gevonden.append("wolken/%s/%s" % [_woord, "zelf" if past and not _hulp else "hulp"])
	if not past: _mis += 1
	_hangt.append(_woord)
	_nr += 1
	_woord = ""
	_af = 0
	bewaar.emit(toestand())
	bezig = true
	await lucht.hang_op(d)

func _kies(o: Array) -> void:
	_begin_deel("kies")
	bezig = true
	await lucht.schuif(lucht.heel)
	var wens := Regels.vraag(o)
	ballon.zeg(wens[3])
	_zet_ballon()
	ballon.show()
	if Hoofd.boek: strook.koppen.zegt("dommel", wens[2])
	Geluid.speel("windvlaag", -8.0)
	await lucht.drijf_in(o[1])
	ballon.spreek(wens[3], wens[0])
	lucht.doe("dommel", "wijs", 1500)
	bezig = false
	if _mis == 2: geef_hint()
	var i: int = await _gekozen
	bezig = true
	zwijg_los()
	ballon.hide()
	if ballon.bezig(): ballon.maak_af()
	Geluid.speel("poef", -4.0)
	_woord = o[1][i]
	bewaar.emit(toestand())
	await lucht.kies(i, _toneel())

func _schrijf() -> void:
	_begin_deel("schrijf")
	bezig = true
	lucht.soes_ligt = true
	if not Hoofd.rust: await get_tree().create_timer(0.3).timeout
	vlak.show()
	if not Hoofd.rust:
		vlak.modulate.a = 0.0
		vlak.create_tween().tween_property(vlak, "modulate:a", 1.0, 0.2)
	while _af < _woord.length():
		var l := _woord[_af]
		vlak.kort = _af < _woord.length() - 1                 # het grote feest is voor het hele woord
		vlak.vraag(l, "hoofd")
		bezig = false
		await vlak.klaar
		bezig = true
		_gevonden.append("letters/%s/%s" % [l, vlak.hoe])
		await vlak.spring(lucht.letter_vak(_af))
		_af += 1
		lucht.groot.af = _af
		lucht.groot.queue()
		lucht.doe("komma", "juich", 500)
		bewaar.emit(toestand())
	vlak.hide()
	bezig = false

func _slot() -> void:
	deel = "slot"
	bezig = true
	await lucht.schuif(lucht.heel)
	await lucht.optocht()
	await lucht.rond_de_maan(_toneel())
	bezig = false
	await strook.vraag([Regels.WELTERUSTEN], {"per_woord": true})
	bezig = true
	await lucht.schuif(lucht.heel)
	await lucht.droom()
	await lucht.schuif(_toneel())
	bezig = false
	await strook.zeg(Regels.DENKT)
	lucht.soes_ligt = false
	await strook.zeg(_zinnen("slot"))

## Elk woord van de toverzin maakt de wolk dikker; bij het welterusten zakken haar ogen dicht.
func _op_woord(_z: int, nr: int, _ja: bool) -> void:
	if deel == "lees" and lucht.groot != null: lucht.groot.dikker(nr)
	elif deel == "slot" and nr >= 2: lucht.soes_ligt = true

## Bij de eerste hint onder het schrijven staat het woord eronder, bij de tweede de letter: daar vliegt dan het lichtje langs.
func bij_hint(welke: int) -> void:
	_hulp = true
	if deel == "schrijf": lucht.spiek()
	if deel == "schrijf" and welke >= 2 and vlak.hoe != "over": vlak.vraag(vlak.teken, "over")

func doe_voor() -> void:
	if deel == "kies" and not lucht.wolken.is_empty(): lucht.wijs(_goede())
	elif deel == "schrijf": await vlak.doe_voor()

## Bij het kiezen naast de knop, en dan zakken de wolken eronder; bij het schrijven onder de grote wolk.
func leg_los(b: SpreekBallon) -> void:
	super(b)
	if deel != "schrijf" or Hoofd.boek: return
	var breed := vel()
	b.size = Vector2(breed, SpreekBallon.hoogte(b.tekst(), breed))
	b.position = Vector2((size.x - breed) * 0.5, vlak.position.y - b.size.y - 8.0)
	b.links = false
	b.boven = false
	b.punt = clampf((lucht.komma.position.x * lucht.maat - b.position.x) / breed, 0.08, 0.92)

func _goede() -> int: return _opgaven[_nr][1].find(Regels.goed(_opgaven[_nr]))

func vondsten() -> Array: return _gevonden
func toestand() -> Dictionary: return {"opgaven": _opgaven, "nr": _nr, "woord": _woord, "af": _af, "hangt": _hangt.duplicate()}

func zet() -> Dictionary:
	match deel:
		"kies": return {"tik": "woord%d" % (_goede() + 1)}
		"schrijf": return vlak.zet() if vlak.visible else {}
	return {"lees": 1} if strook.leest() else {}

func omweg() -> Dictionary:
	return {"tik": "woord%d" % ((_goede() + 1) % Regels.PER + 1)} if deel == "kies" else {}

func vlakken() -> Dictionary:
	var uit := super()
	if deel == "kies" and not strook.bezig(): for i in lucht.wolken.size(): uit["woord%d" % (i + 1)] = _vak(i)
	if deel == "schrijf" and vlak.visible and not strook.bezig(): uit.merge(vlak.vlakken(self))
	return uit

func _vak(i: int) -> Rect2:
	return Rect2((lucht.wolken[i].position - Vector2(52, 28)) * lucht.maat, Vector2(104, 56) * lucht.maat)

func stand() -> Dictionary:
	return super().merged({"wolken": {"nr": _nr, "woord": _woord, "af": _af, "hangt": _hangt, "wens": ballon.tekst() if ballon.visible else ""}, "teken": vlak.stand() if vlak.visible else {}})

# ------------------------------------------------------------------ de vinger

## In het slot gaat alles vlugger na een tik. Loslaten op een wolk kiest hem; blijven liggen op een woord geeft hulp bij dat woord; ergens anders in de lucht valt een ster.
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) or strook.bezig() or not deel in ["kies", "slot"]: return
	if e.pressed and deel == "slot" and bezig: lucht.maak_haast()
	if e.pressed:
		_druk = {"plek": e.position, "wolk": -1, "zin": null, "nr": 0, "tijd": 0.0}
		for i in lucht.wolken.size():
			if _vak(i).has_point(e.position) and not bezig: _druk.merge({"wolk": i, "zin": lucht.wolken[i].tekst}, true)
		var n := ballon.woord_op(global_position + e.position) if ballon.visible else -1
		if n >= 0: _druk.merge({"zin": ballon.zin(), "nr": n}, true)
	elif not _druk.is_empty():
		var i: int = _druk["wolk"]
		var zin: LeesZin = _druk["zin"] if i < 0 else null
		var nr: int = _druk["nr"]
		var in_ballon := ballon.visible and Rect2(ballon.position, ballon.size).has_point(_druk["plek"])
		_druk = {}
		if i >= 0 and _vak(i).has_point(e.position): _gekozen.emit(i)
		elif in_ballon and zin != null: LeesRonde.zeg_woord(self, zin, nr)
		elif in_ballon: ballon.spreek(ballon.tekst(), Regels.vraag(_opgaven[_nr])[0])
		elif i < 0: lucht.tik(e.position / lucht.maat)

func _process(delta: float) -> void:
	super(delta)
	if not _druk.is_empty():
		_druk["tijd"] += delta
		if _druk["zin"] != null and _druk["tijd"] > HOUD_S and not bezig:
			LeesRonde.zeg_woord(self, _druk["zin"], _druk["nr"])
			_druk = {}
	var wie := strook.wie() if strook.zegt() else ""
	var wat := wie + strook.gevoel() if wie != "" else ""
	var doet := ""
	if wat != _zei: doet = {"dommelblij": "wuif", "dommelslaap": "slaaptA", "kommablij": "blij", "kommadenkt": "kijk"}.get(wat, "")
	_zei = wat
	var praat := wie_praat()
	if Hoofd.boek:
		if ballon.visible: _zet_ballon()
		strook.koppen.los = strook.koppen.los or ballon.visible and ballon.praat()
	lucht.zegt(praat if praat != "" else "dommel" if ballon.visible and ballon.praat() else "")
	lucht.boven = (_losse.position.y + _losse.size.y) / lucht.maat if _losse.visible and deel == "kies" and not Hoofd.boek else 0.0
	if deel == "schrijf" and vlak.visible and vlak.stil() > SPIEK_NA: lucht.spiek()
	if doet != "": lucht.doe(wie, doet, 1200)
