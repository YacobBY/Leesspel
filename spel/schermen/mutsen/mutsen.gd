# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## Mutsen voor de sla: onder de deken zie je alleen de voorste rij en de zijkant. Het kind schrijft hoeveel mutsen er nodig zijn en leest een zin; dan
## gooit Knol precies zoveel mutsen omhoog. Tekort is een kale rij, te veel gaat naar de slak, en nog meer is een sneeuwbui van mutsen.
##   regels.gd   de bedden, wat er bij welk getal gebeurt, en alle zinnen        tuin.gd   het beeld        tuin_kas.gd   hetzelfde, in de kas van Knol
## De gegevens (`in`) staan boven in regels.gd. Uitkomst: "goed". Meldt "mutsen/4x7/zelf", of "/hulp" als er een hint of een ander getal aan voorafging.

const Regels := preload("res://schermen/mutsen/regels.gd")
const Tuin := preload("res://schermen/mutsen/tuin.gd")
const TONEEL := {"tuin": Tuin, "kas": preload("res://schermen/mutsen/tuin_kas.gd")}
const WERK := 345.0                        ## eenheden onder het toneel: daar schrijft het kind

## Het schrijfvlak verklapt niets: elk getal wordt goud, en het feest is voor de mutsen.
class Lei extends TekenVlak:
	func _maak_goud_af(fijn: PackedVector2Array, r: int, _verf := GOUD) -> void: _goud = _maak_goud(fijn, _lagen["gloed"].beeld.get_size(), r)
	func _gelukt(uit := {}) -> void: super(uit.merged({"goed": false}, true))

var opgaven: Array = []
var nr := 0
var getal := -1                            ## wat er op het bordje staat
var anders := 0                            ## zoveel keer kwam er bij dit bed iets anders uit
var geholpen := false
var tuin: Tuin                            ## `toneel` in de gegevens zegt welk
var vlak := Lei.new()
var _lukte: Array[String] = []
var _gezegd := ""
var _zakt := false
var _om := false                           ## er stond een cijfer in spiegelschrift: dat zegt Komma er straks bij

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("mutsen: " + e)
	opgaven = Regels.opgaven(invoer)
	var was: Variant = oud.get("opgaven")
	if was is Array and not was.is_empty() and was.all(Regels.is_bed):
		opgaven = Regels.opgaven({"opgaven": was})
		if oud.get("nr") is float or oud.get("nr") is int: nr = clampi(int(oud["nr"]), 0, opgaven.size())
		if oud.get("getal") is float or oud.get("getal") is int: getal = clampi(int(oud["getal"]), -1, 99)
		if oud.get("anders") is float or oud.get("anders") is int: anders = int(oud["anders"])
	else: oud = {}
	geholpen = anders > 0 or hint_nr > 0
	tuin = TONEEL.get(invoer.get("toneel", "tuin"), Tuin).new()
	tuin.komma = maatje
	tuin.begin(opgaven, nr)
	tuin.bord = getal
	tuin.hulp = hint_nr
	maak_raam(false).add_child(tuin)
	hint_los = true
	vlak.stijl = "nacht"
	vlak.nog_niet.connect(func(_soort: String) -> void: if vlak.hulp < 2: _zeg_op_het_toneel(Regels.NOG[vlak.hulp]))
	vlak.omgedraaid.connect(func() -> void: _om = true)
	vlak.hide()
	add_child(vlak)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

func _exit_tree() -> void: Hoofd.nu.randen_veranderd.disconnect(_leg)

func gedraaid() -> void: _leg()

## In de tuin is het nacht, ook als je het overdag speelt.
func boeklicht() -> Array: return Boek.NACHT if str(invoer.get("toneel", "tuin")) != "kas" else []

func _leg() -> void:
	var p := size.x / 270.0
	if Hoofd.boek:                         # de tuin is de linkerbladzij, het schrijfvlak ligt onder op de rechter; erboven past een hint
		var r := bladzij_rechts()
		tuin.scale = Vector2(p, p)
		_zak()
		vlak.size = Vector2(minf(r.size.x - 24.0, 440.0), minf(r.size.y * 0.65, 460.0))
		vlak.position = Vector2(roundf(r.get_center().x - vlak.size.x * 0.5), r.end.y - Hoofd.randen[3] - 14.0 - vlak.size.y)
		return
	var hoog := size.y - Hoofd.randen[3] - WERK
	strook.toneel = hoog / p
	tuin.scale = Vector2(p, p)
	_zak()
	var breed := minf(size.x - 30.0, 440.0)
	vlak.position = Vector2((size.x - breed) * 0.5, hoog + 12.0)
	vlak.size = Vector2(breed, 320.0)

## Het toneel ligt boven het schrijfvlak; vliegen er mutsen, dan zakt het en zie je de hele lucht. In het boek is die er altijd.
func _zak() -> void: tuin.position.y = size.y if Hoofd.boek else roundf(size.y - Hoofd.randen[3] - WERK * (1.0 - tuin.zakt(size.y - Hoofd.randen[3] - WERK, WERK) * smoothstep(0.0, 1.0, tuin.zak)))

func _process(delta: float) -> void:
	super(delta)
	strook.koppen.onder = vlak.position.y if Hoofd.boek and vlak.visible else 0.0
	tuin.praat = wie_praat()
	tuin.zak = float(_zakt) if Hoofd.rust else move_toward(tuin.zak, float(_zakt), delta * 2.4)
	_zak()

# ------------------------------------------------------------------ het verloop

func speel() -> void:
	strook.wijs = func(wie: String) -> float: return Tuin.STAAT.get(wie, 135.0) * size.x / 270.0
	strook.woord.connect(_op_woord)
	if oud.is_empty(): await _zeg(_zinnen("weer" if int(invoer.get("keer", 0)) > 0 else "begin"))
	while nr < opgaven.size():
		await _bed()
		nr += 1
		getal = -1
		anders = 0
		geholpen = false
		nieuwe_opgave()
		_gezegd = ""
		bewaar.emit(toestand())
		if nr == opgaven.size(): break
		await _beweeg(tuin.naar.bind(nr))
		await _zeg(_zinnen("bed2" if nr > 1 and nr == opgaven.size() - 1 else "bed1"))
	deel = "slapen"
	await _omhoog()
	await strook.vraag([Regels.LAATST], {"per_woord": true})
	Geluid.speel("snurk")
	await _beweeg(tuin.langs)
	await _zeg(_zinnen("slot"))
	af("goed")

func _zinnen(wat: String) -> Array: return invoer.get(wat, Regels.ZINNEN[wat])

func _beweeg(f: Callable, zakt := true) -> void:
	bezig = true
	_zakt = zakt
	await f.call()
	bezig = false

## Eerst staat het toneel weer op zijn plaats, dan pas komt het vel eroverheen.
func _omhoog() -> void:
	_zakt = false
	while tuin.zak > 0.15 and not Hoofd.rust: await get_tree().process_frame

func _zeg(zinnen: Array) -> void:
	await _omhoog()
	await strook.zeg(zinnen)

## Een bed, tot elke krop een muts heeft.
func _bed() -> void:
	var bed: Array = opgaven[nr]
	if getal < 0: tuin.trek()
	while true:
		if getal < 0:
			deel = "schrijven"
			vlak.show()
			vlak.vraag_getal(2, Regels.hoeveel(bed), Regels.KOP)
			getal = (await vlak.klaar)["getal"]
			zwijg_los()
			await wacht(250)
			vlak.hide()
			tuin.bord = getal
			tuin.raak("bord")
			Geluid.speel("plop")
			bewaar.emit(toestand())
		deel = "lezen"
		var erbij := [Regels.OM] if _om else []
		_om = false
		if (await strook.vraag([Regels.DOEN[nr % 3], Regels.WACHT], {"per_woord": true, "zeg": erbij}))["keuze"] == 1:
			getal = -1
			tuin.bord = -1
			continue
		deel = "gooien"
		tuin.hulp = 0
		var u := Regels.uitkomst(bed, getal)
		await _beweeg(tuin.gooi.bind(getal, 1.0 if anders == 0 else 1.7))
		if u == "klopt": break
		anders += 1
		geholpen = true
		Geluid.speel({"rij": "ratel", "weinig": "ratel", "over": "giechel", "sneeuw": "poef"}[u])
		await _beweeg(wacht.bind(700.0))
		if u != _gezegd: await _zeg(Regels.zeg(bed, getal, nr))
		_gezegd = u
		await _beweeg(tuin.terug, false)
		getal = -1
		tuin.hulp = hint_nr
		await poging(false)
	_lukte.append("mutsen/%s/%s" % [Regels.naam(bed), "hulp" if geholpen else "zelf"])
	poging(true)
	await _beweeg(tuin.feest)
	if nr % 3 == 1: await _zeg(Regels.zeg(bed, getal, nr))
	if nr < opgaven.size() - 1 or nr % 3 == 2: await _beweeg(_slaap, false)
	if nr % 3 != 1: await _zeg(Regels.zeg(bed, getal, nr))

func _zeg_op_het_toneel(z: Array) -> void: zeg_los({"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})

func _slaap() -> void:
	Geluid.speel("snurk")
	for i in 5:
		tuin.slaap((i + 1) / 5.0)
		await wacht(130)

## Knol voelt al in de mand als hij je hoort; bij de laatste zin valt met elk woord een deel van het bed in slaap.
func _op_woord(zin: int, woord: int, _gehoord: bool) -> void:
	if deel == "slapen": tuin.slaap((woord + 1.0) / Regels.LAATST[1].split(" ").size())
	elif deel == "lezen" and zin == 0: tuin.raak("mand")

func toestand() -> Dictionary: return {"opgaven": opgaven, "nr": nr, "getal": getal, "anders": anders}
func vondsten() -> Array: return _lukte

# ------------------------------------------------------------------ hints en zetten

func bij_hint(welke: int) -> void:
	geholpen = true
	tuin.hulp = welke

## Bij de derde hint telt Komma de rijen hardop; het laatste getal schrijft het kind zelf over.
func doe_voor() -> void:
	for r: int in opgaven[mini(nr, opgaven.size() - 1)][0]:
		await wacht(600)
		Geluid.toon("tinkel", r * 4, -4.0)

func zet() -> Dictionary:
	if strook.leest(): return {"lees": 1}
	return vlak.zet() if deel == "schrijven" and vlak.visible else {}

func omweg() -> Dictionary: return {"lees": 2} if deel == "lezen" and strook.leest() else {}

func vlakken() -> Dictionary: return super().merged(vlak.vlakken(self) if vlak.visible else {})

func _gui_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton or not e.pressed: return
	if strook.zegt(): strook.tik()
	elif not bezig: tuin.tik((e.position - tuin.position) / tuin.scale)
