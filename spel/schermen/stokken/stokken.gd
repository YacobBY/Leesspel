# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De stokken van Flap: een brief moet naar een deur ver weg, en Flap rent alleen achter stokken aan. Het kind legt het hele rijtje klaar (een grote stok is tien
## deuren, een kleine een), leest een zin, en dan gaat hij. Klopt het niet, dan doet er iemand anders open; het rijtje ligt er nog.
##   regels.gd  de opgaven, de weg en alle zinnen      toneel.gd  de berg met Flap      plank.gd  de brief, de vakken en de stapels
## Contract: tmp/plan/minigames/MINIGAMES.md 1.2 en 5.

const Regels := preload("res://schermen/stokken/regels.gd")
const Toneel := preload("res://schermen/stokken/toneel.gd")
const Plank := preload("res://schermen/stokken/plank.gd")
const WERK := 345.0
const LANGST := 6.0                       ## s: langer rolt het beeld nooit

var toneel := Toneel.new()
var plank := Plank.new()
var opgaven: Array = []
var nr := 0
var gevonden: Array = []                  ## alleen wat er deze keer lukte

var _hulp := false                        ## bij deze brief was er een hint of een ander hol
var _mis := 0

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

func bouw() -> void:
	invoer = Regels.vul(invoer)
	for e in Regels.keur(invoer): push_error("stokken: " + e)
	add_child(toneel)
	add_child(plank)
	opgaven = Regels.opgaven(invoer)
	hint_los = true
	plank.past_niet.connect(func() -> void: if not _losse.visible: zeg_los({"id": Regels.VOL[0], "wie": Regels.VOL[1], "gevoel": Regels.VOL[2], "tekst": Regels.VOL[3]}))
	_haal_terug()
	resized.connect(_leg)
	_leg()
	toneel.zet(opgaven[nr][0])
	plank.brief = opgaven[nr][1]

## De stand van de vorige keer. De opslag kan kapot zijn: klopt er iets niet, dan begint dat stuk opnieuw.
func _haal_terug() -> void:
	var o: Variant = oud.get("opgaven")
	if not o is Array or o.is_empty() or not Regels.keur({"opgaven": o}).is_empty(): return
	opgaven = Regels.opgaven({"opgaven": o})
	if oud.get("nr") is int or oud.get("nr") is float: nr = clampi(int(oud["nr"]), 0, opgaven.size() - 1)
	_hulp = is_same(oud.get("hulp"), true)
	var l: Variant = oud.get("ligt")
	if l is Dictionary and Regels.STAP.keys().all(func(k: String) -> bool: return (l.get(k) is int or l.get(k) is float) and l[k] >= 0 and l[k] <= Regels.ZES):
		var heel := {}
		for k: String in Regels.STAP: heel[k] = int(l[k])
		if Regels.aantal(heel) <= Regels.ZES: plank.zet_ligt(heel)

func gedraaid() -> void: _leg()

func _leg() -> void:
	if Hoofd.boek:                        # het toneel is de linkerbladzij, de werkplank ligt op de rechter
		var r := bladzij_rechts()
		var top := Hoofd.randen[1] + 116.0
		toneel.size = size
		plank.position = Vector2(r.position.x + 10.0, top)
		plank.size = Vector2(r.size.x - 20.0, size.y - Hoofd.randen[3] - 10.0 - top)
		plank.half = strook.top() - top
		plank.leg()
		toneel.queue_redraw()
		return
	var hoog := size.y - Hoofd.randen[3] - WERK
	toneel.size = Vector2(size.x, hoog)
	plank.position = Vector2(0.0, hoog)
	plank.size = Vector2(size.x, size.y - hoog)
	plank.leg()
	strook.toneel = hoog * 270.0 / size.x
	toneel.queue_redraw()

func speel() -> void:
	_leg()
	strook.wijs = toneel.waar
	strook.woord.connect(func(_z: int, _n: int, _ja: bool) -> void: toneel.doe("juich"))
	plank.zet_open(false)
	if oud.is_empty(): await strook.zeg(invoer["weer" if int(invoer.get("keer", 0)) > 0 else "begin"])
	if hint_nr >= 2: toneel.lijn = opgaven[nr]
	while nr < opgaven.size():
		await _brief()
		nr += 1
	await strook.zeg(invoer["slot"])
	nr = opgaven.size() - 1
	af("goed")

## Een brief, tot hij bezorgd is.
func _brief() -> void:
	var van: int = opgaven[nr][0]
	var naar: int = opgaven[nr][1]
	plank.brief = naar
	Geluid.speel("papier")
	plank.queue_redraw()
	var stap := Regels.stap_van(opgaven[nr])
	if (stap == 3 or stap == 2 and Regels.rijtje(van, naar)["kt"] > 0) and Regels.aantal(plank.ligt()) == 0 and not opgaven.slice(0, nr).any(func(o: Array) -> bool: return Regels.stap_van(o) == stap): await strook.zeg([Regels.STAPZIN[stap]])
	_mis = 0
	while true:
		deel = "leggen"
		plank.hand = nr == 0 and _mis == 0 and int(invoer.get("keer", 0)) == 0 and Regels.aantal(plank.ligt()) == 0
		plank.zet_open(true)
		await plank.klaar.pressed
		plank.zet_open(false)
		zwijg_los()
		Geluid.speel("kies")
		deel = "lezen"
		await strook.vraag([Regels.KIND[nr % 3]], {"per_woord": true, "zeg": [Regels.VAST] if nr == 0 and _mis == 0 else []})
		if await _ga(van, naar): break
		_mis += 1
		_hulp = true
		await poging(false)
	gevonden.append("stokken/%d/%s" % [naar - van, "hulp" if _hulp else "zelf"])
	_hulp = false
	nieuwe_opgave()
	toneel.lijn = []
	plank.zet_ligt(Regels.LEEG)
	if nr + 1 < opgaven.size():
		bewaar.emit({"opgaven": opgaven, "nr": nr + 1, "ligt": Regels.LEEG, "hulp": false})
		plank.brief = 0
		bezig = true
		await toneel.loop_naar(opgaven[nr + 1][0])
		bezig = false

## Flap rent het rijtje af, en er gaat een deur open. true = de goede.
func _ga(van: int, naar: int) -> bool:
	deel = "rennen"
	bezig = true
	var lag: Dictionary = plank.ligt()
	var weg := Regels.loop(van, lag)
	var duur := 0.0
	for w: Array in weg: duur += 1.2 if w[0][0] == "g" else 0.9
	var snel := minf(1.0, LANGST / duur)
	for w: Array in weg:
		var uit: Vector2 = plank.laat_los(w[0])
		if Hoofd.boek: uit += plank.position - Vector2(0.0, toneel.size.y)      # vanaf de andere bladzij, over de vouw
		await toneel.ren(w[0], w[1], uit, (0.95 if w[0][0] == "g" else 0.65) * snel)
		await wacht(250.0 * snel)            # even kijken waar hij nu is
	var eind: int = weg[-1][1]
	var wie := Regels.wie(naar, eind, _mis)
	await toneel.open(["blij", "gezin", "schild"][nr % 3] if wie == "goed" else wie, eind, naar)
	var goed := wie == "goed"
	if goed: await _bezorg(naar)
	else:
		Geluid.speel(Regels.ANDER[wie][0])
		if wie == "bezem": toneel.doe("schrik", 1.2)
		await wacht(1400 if _mis == 0 else 500)
		bezig = false
		await strook.zeg([Regels.ANDER[wie][1]] + ([Regels.NOG_EENS] if _mis == 0 else []))
		bezig = true
	await toneel.dicht()
	if not goed:
		await toneel.loop_naar(van)
		plank.uit = 0
		plank.zet_ligt(lag)
	bezig = false
	return goed

func _bezorg(naar: int) -> void:
	Geluid.speel("gelukt")
	toneel.doe("juich", 1.2)
	await wacht(1000)
	await toneel.geef_brief()
	bezig = false
	var b: Array = Regels.BRIEVEN[Regels.brief(invoer, nr)]
	var id_ := "sp_stokken_b%d" % Regels.brief(invoer, nr)
	deel = "lezen"
	await strook.vraag([[id_, b[0]]], {"per_woord": true, "zeg": [Regels.OPEN[nr % 2]]})
	toneel.post[naar] = true
	toneel.feest()
	Geluid.speel("giechel")
	await strook.zeg([[id_ + "_a", b[1], b[2], b[3]]])
	bezig = true

func _process(delta: float) -> void:
	super(delta)
	toneel.spreker = wie_praat()

# ------------------------------------------------------------------ hints, bewaren, de volgende stap

## Komma praat vanaf zijn knop; Flap waar hij staat.
## In het boek ligt daar de werkplank: het maatje blijft klein in de hoek.
func kop_vrij() -> bool: return false

func leg_los(b: SpreekBallon) -> void:
	super(b)
	if _losse_wie != "flap":
		if not Hoofd.boek: return
		var br := minf(320.0, size.x - 40.0)               # op de werkbank ligt hij over de stokjes heen: dus in de lucht boven Flap, waar Komma achterop zit
		b.size = Vector2(br, SpreekBallon.hoogte(b.tekst(), br))
		b.position = Vector2(roundf((size.x - br) * 0.5), Hoofd.randen[1] + 16.0)
		b.links = false
		b.boven = false
		b.punt = clampf((toneel.waar("flap") - b.position.x) / br, 0.08, 0.92)
		return
	if Hoofd.boek:                        # over de stapels: daar ligt nu niets meer
		var r := bladzij_rechts()
		b.size = Vector2(r.size.x - 48.0, SpreekBallon.hoogte(b.tekst(), r.size.x - 48.0))
		b.position = Vector2(r.position.x + 24.0, plank.position.y + plank.stapels().get_center().y - b.size.y * 0.5)
		b.punt = 0.5
		return
	var breed := vel(324.0)
	b.size = Vector2(breed, SpreekBallon.hoogte(b.tekst(), breed))
	b.position = Vector2((size.x - breed) * 0.5, maxf(72.0, toneel.size.y - 150.0 * toneel.size.x / 270.0 - b.size.y))
	b.links = false
	b.boven = false
	b.punt = clampf((toneel.waar("flap") - b.position.x) / breed, 0.08, 0.92)

func bij_hint(welke: int) -> void:
	_hulp = true
	if welke >= 2: toneel.lijn = opgaven[nr]

## Komma legt de grote stokken goed en haalt weg wat te veel is; de kleine zijn voor het kind. Liggen de grote er al, dan doet hij een stap.
func doe_voor() -> void:
	bezig = true
	plank.hand = false
	var z := _volgende()
	while not z.has("tik"):
		if z.has("weg"): plank.haal_weg(z["weg"])
		else: plank.leg_neer(z["leg"][0], z["sleep"][1])
		await wacht(350)
		z = _volgende()
		if not z.has("weg") and not str(z.get("leg", "")).begins_with("g"): break
	bezig = false

func _volgende() -> Dictionary: return Regels.zet(opgaven[nr], plank.ligt())

func terug() -> bool:
	if deel == "leggen": bewaar.emit(toestand())
	return super()

func vondsten() -> Array: return gevonden

func toestand() -> Dictionary:
	return {"opgaven": opgaven, "nr": mini(nr, opgaven.size() - 1), "ligt": plank.ligt(), "hulp": _hulp}

func zet() -> Dictionary:
	if deel == "lezen": return {"lees": 1}
	if deel != "leggen" or not plank.open: return {}
	var z := _volgende()
	if z.has("weg"): return {"tik": plank.naam_van(z["weg"])}
	return {"sleep": z["sleep"]} if z.has("sleep") else z

## Iets anders dan het goede rijtje, en dat dan ook laten rennen.
func omweg() -> Dictionary:
	if deel != "leggen" or not plank.open: return {}
	var ligt: Dictionary = plank.ligt()
	if Regels.aantal(ligt) > 0 and Regels.som(ligt) != opgaven[nr][1] - opgaven[nr][0]: return {"tik": "klaar"}
	return {} if plank.vol() else {"tik": "klein"}

func vlakken() -> Dictionary:
	var uit := super()
	if not strook.bezig(): for n: String in plank.vlakken(): uit[n] = Rect2(plank.position + plank.vlakken()[n].position, plank.vlakken()[n].size)
	return uit
