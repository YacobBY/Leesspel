# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De treinen van Rem. Er hangt een klok, en er staat niets op het bord. Het kind maakt de tijd van twee plankjes en roept hem om door de hoorn; Rem brengt de
## trein die geroepen is. Klopt het, dan stapt er een muzikant uit. Klopt het niet, dan staan de twee klokken naast elkaar en rijdt er een vreemde trein langs.
##   regels.gd  de tijden en welke trein er komt      toneel.gd  het perron      klok.gd      plank.gd
## `in`: "opgaven", of "kies" en "zaad" (boven in regels.gd); "ging", "keer", "begin", "weer", "slot". Zonder begin, weer of slot: de gewone zinnen; [] = niets zeggen.

const Regels := preload("res://schermen/treinen/regels.gd")
const Toneel := preload("res://schermen/treinen/toneel.gd")
const Plank := preload("res://schermen/treinen/plank.gd")
const WERK := 345.0                       ## eenheden onder het toneel
const RIJ := 194.0                        ## kunstpixels die het toneel minstens heeft: dan staat ook de bovenkant van de klok er nog op

signal _geroepen()

var toneel := Toneel.new()
var lijst: Array = []
var nr := 0
var ligt := {"deel": "", "uur": 0}        ## wat er op het bord hangt
var hulp := false                         ## een hint, of eerst een andere trein
var gezien := {}                          ## welke grappen er al waren
var gedaan: Array = []                    ## sinds dit begin(): wat er daarvoor lukte is al gemeld

var _lucht := ColorRect.new()
var _bank := Control.new()
var _planken := {}                        ## naam -> Plank
var _uren: Array = []
var _roep := Button.new()
var _hoog := 295.0
var _deel := Vector2.ZERO                 ## zo groot is een plankje met een deel, en een met een uur
var _uur := Vector2.ZERO
var _maat := 0.0                          ## tot de volgende zachte noot
var _werk := Rect2()                      ## de werkbank op de rechterbladzij; leeg als hij onder het toneel ligt
var _zakt := false                        ## er valt niets te leggen: de werkbank schuift weg en je ziet het hele perron
var _zak := 0.0                           ## 0 tot 1
var _gewoon: Array = []                   ## de hints uit los.json

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

# ------------------------------------------------------------------ opbouw

func bouw() -> void:
	lijst = oud.get("opgaven", [])
	if lijst.is_empty() or not Regels.keur({"opgaven": lijst}).is_empty(): lijst = Regels.opgaven(invoer)
	nr = clampi(int(oud.get("nr", 0)), 0, lijst.size())
	hulp = bool(oud.get("hulp", false)) or hint_nr > 0
	_gewoon = hints
	for g: String in oud.get("gezien", []): gezien[g] = true
	_lucht.color = Color("8cc6ee")
	_lucht.draw.connect(_teken_lucht)
	_lucht.mouse_filter = MOUSE_FILTER_IGNORE
	var raam := maak_raam()
	raam.add_child(_lucht)
	toneel.stof = str(invoer.get("perron", ""))
	raam.add_child(toneel)
	toneel.zet_orkest(nr)
	toneel.bord_schuift.connect(_schik_bord)
	_bank.mouse_filter = MOUSE_FILTER_IGNORE
	_bank.draw.connect(_teken_bank)
	add_child(_bank)
	for d: String in Regels.DELEN: _maak("deel_" + d, Regels.PLANK[d])
	for i in 4: _maak("uur%d" % (i + 1), "")
	_roep.name = "roep"
	_roep.text = "Roep!"
	_roep.disabled = true
	_roep.add_theme_font_size_override("font_size", 26)
	_roep.pressed.connect(func() -> void: _geroepen.emit())
	_bank.add_child(_roep)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()

func _exit_tree() -> void:
	if Hoofd.nu != null and Hoofd.nu.randen_veranderd.is_connected(_leg): Hoofd.nu.randen_veranderd.disconnect(_leg)

func _maak(naam: String, woord: String) -> void:
	var p := Plank.new()
	p.name = naam
	p.woord = woord
	p.getikt.connect(func() -> void: _hang(naam, not p.hangt))
	p.gesleept.connect(func(naar: Vector2) -> void: _hang(naam, naar.y < _hoog + 6.0 if not Hoofd.boek else naar.x < size.x))
	_planken[naam] = p
	_bank.add_child(p)

func _leg() -> void:
	if Hoofd.boek:
		_leg_boek()
		return
	_werk = Rect2()
	_bank.modulate.a = 1.0
	var p := size.x / 270.0
	var onder := size.y - Hoofd.randen[3]
	var werk := clampf(onder - RIJ * p, 250.0, WERK)
	_deel = Vector2(160, 52) if ruim() else Vector2(136, 48)
	_uur = Vector2(90, 52) if ruim() else Vector2(80, 48)
	_hoog = onder - werk
	strook.toneel = _hoog / p
	_hoog += werk * 0.8 * smoothstep(0.0, 1.0, _zak)
	_lucht.size = Vector2(size.x, _hoog)
	toneel.leg(p, _hoog, Vector2(_deel.x + _uur.x + 24.0, _deel.y + 12.0))
	_bank.size = size
	var stap := minf(76.0, (werk - 78.0) / 3.0)            # twee rijen van twee, de uren, en de knop
	var tussen := 24.0 if ruim() else 6.0
	for i in 4:
		for q: Array in [["deel_" + Regels.DELEN[i], _deel, (i % 2 - 0.5) * (_deel.x + tussen + 9.0), i / 2], ["uur%d" % (i + 1), _uur, (i - 1.5) * (_uur.x + tussen), 2]]:
			var k: Plank = _planken[q[0]]
			k.size = q[1]
			k.letter = 26 if ruim() else 22
			k.thuis = Vector2(size.x * 0.5 + q[2] - q[1].x * 0.5, _hoog + maxf(8.0, stap - 60.0) + q[3] * stap)
			k.modulate.a = 1.0 - _zak
			k.queue_redraw()
	_roep.modulate.a = 1.0 - _zak
	_roep.size = Vector2(176, 60)
	_roep.pivot_offset = _roep.size * 0.5
	_roep.position = Vector2((size.x - 176.0) * 0.5, onder - (72.0 if werk > 300.0 else 66.0))
	_schik(0.0)

## In het boek is het perron de hele linkerbladzij, en ligt de werkbank op de rechter. Het bord hangt op het perron: de plankjes gaan de vouw over.
func _leg_boek() -> void:
	var p := size.x / 270.0
	_werk = bladzij_rechts(true)
	_hoog = size.y
	var onder := _werk.end.y - Hoofd.randen[3]
	var breed := minf(_werk.size.x - 24.0, 420.0)
	_deel = Vector2(minf(170.0, floorf((breed - 12.0) / 2.0)), 56)
	_uur = Vector2(minf(98.0, floorf((breed - 18.0) / 4.0)), 56)
	_lucht.size = size
	toneel.leg(p, size.y, Vector2(_deel.x + _uur.x + 24.0, _deel.y + 12.0))
	_bank.size = size
	_bank.modulate.a = 1.0 - _zak                              # bij het lied valt er niets te leggen: dan is er alleen papier
	var stap := (onder - _werk.position.y - 24.0 - 64.0) / 3.0
	var m := _werk.get_center().x
	for i in 4:
		for q: Array in [["deel_" + Regels.DELEN[i], _deel, (i % 2 - 0.5) * (_deel.x + 12.0), i / 2], ["uur%d" % (i + 1), _uur, (i - 1.5) * (_uur.x + 6.0), 2]]:
			var k: Plank = _planken[q[0]]
			k.size = q[1]
			k.letter = 24 if q[1].x >= 96.0 else 19             # vier uren naast elkaar op een smalle bladzij: allemaal even groot, ook "twaalf"
			k.thuis = Vector2(m + q[2] - q[1].x * 0.5, _werk.position.y + 16.0 + q[3] * stap).round()
			k.modulate.a = 1.0
			k.queue_redraw()
	_roep.modulate.a = 1.0
	_roep.size = Vector2(220, 64)
	_roep.pivot_offset = _roep.size * 0.5
	_roep.position = Vector2(roundf(m - 110.0), onder - 12.0 - 64.0)
	_schik(0.0)

func gedraaid() -> void: _leg()

## Elk plankje naar zijn plaats. Op het bord klikken ze vanzelf in de goede volgorde: "half zes", maar "zes uur".
func _schik(s := 0.16) -> void:
	var haken := _haken()
	for naam: String in _planken:
		var p: Plank = _planken[naam]
		p.hangt = naam == "deel_" + ligt["deel"] or ligt["uur"] > 0 and naam == "uur%d" % (_uren.find(ligt["uur"]) + 1)
		p.haak = haken[0 if naam.begins_with("deel") else 1].position
		p.visible = p.woord != ""
		p.ga(s)
	_roep.disabled = deel != "leggen" or ligt["deel"] == "" or ligt["uur"] == 0
	_bank.queue_redraw()

## Het bord schuift, met de plankjes die eraan hangen.
func _schik_bord() -> void:
	var haken := _haken()
	for naam: String in _planken:
		var p: Plank = _planken[naam]
		if not p.hangt: continue
		p.haak = haken[0 if naam.begins_with("deel") else 1].position
		p.ga(0.0)
	_bank.queue_redraw()

## Boven het dak is nog lucht: daar drijven wolken, en bij het lied de noten.
func _teken_lucht() -> void:
	var p := toneel.scale.x
	for q: Array in [[0, 40.0, -46.0], [1, 206.0, -92.0], [0, 118.0, -140.0], [1, 30.0, -196.0], [0, 230.0, -236.0]]:
		var w := Platen.plaat("race", "wolk%d" % q[0])
		if w != null: _lucht.draw_texture_rect(w.tex, Rect2(((Vector2(q[1], q[2]) + w.schuif) * p + toneel.position).round(), w.maat() * p), false)

## Waar het deel hangt, en waar het uur.
func _haken() -> Array:
	var b := Rect2(toneel.in_eenheden(toneel.bord.position), toneel.bord.size * toneel.scale.x)
	var deel_eerst: bool = ligt["deel"] != "heel"
	var y := b.position.y + 6.0
	var x := b.position.x + 9.0
	return [Rect2(Vector2(x if deel_eerst else x + _uur.x + 6.0, y), _deel), Rect2(Vector2(x + _deel.x + 6.0 if deel_eerst else x, y), _uur)]

func _teken_bank() -> void:
	var w := _werk if _werk.has_area() else Rect2(0, _hoog, size.x, size.y - _hoog)
	_bank.draw_rect(w, Color("c8a27c"))
	for y in range(int(w.position.y) + 68, int(w.end.y), 68): _bank.draw_rect(Rect2(w.position.x, y, w.size.x, PixelVak.PX), Color("b38b69"))
	_bank.draw_rect(Rect2(w.position, Vector2(w.size.x, PixelVak.PX * 4)), Color("9a7450"))
	_bank.draw_rect(Rect2(w.position, Vector2(w.size.x, PixelVak.PX)), Color("e2c094"))
	for naam: String in _planken: if _planken[naam].hangt: _bank.draw_rect(Rect2(_planken[naam].thuis, _planken[naam].size), Color(Color("b38b69"), 1.0 - _zak if not Hoofd.boek else 1.0))
	var haken := _haken()
	for i in 2:
		if not [ligt["deel"] == "", ligt["uur"] == 0][i]: continue
		_bank.draw_rect(haken[i].grow(-1.0), Color("9dd5bf") if toneel.stof == "" else Color("beaadf"))
		_bank.draw_rect(haken[i].grow(-1.0 - PixelVak.PX * 2), Color("4b7f77") if toneel.stof == "" else Color("e9e0f4"))

# ------------------------------------------------------------------ het verloop

func speel() -> void:
	strook.wijs = _mond_van
	strook.woord.connect(func(_z: int, _n: int, _g: bool) -> void: toneel.lichtje())
	toneel.stap.connect(_wie_praat)
	var verder := not oud.is_empty()
	if not verder:
		if nr < lijst.size(): toneel.klok.tijd = _klok_van(lijst[nr]) - (0.0 if toneel.stof == "tijd" and nr == 0 else 100.0)      # in aflevering 6 is het echt tien uur, net als op de stationsklok
		var begin: Array = invoer.get("weer", Regels.WEER) if int(invoer.get("keer", 0)) > 0 else invoer.get("begin", Regels.BEGIN)
		if not begin.is_empty(): await strook.zeg(begin)
		verder = begin.is_empty()
	while nr < lijst.size(): await _een_trein(verder or nr > 0)
	await _lied()
	af("goed")

func _klok_van(o: Dictionary) -> float: return Regels.minuten(o["deel"], int(o["uur"]))

func _een_trein(vraagt: bool) -> void:
	var o: Dictionary = lijst[nr]
	var later := int(o.get("later", 0))
	deel = "klok"
	bezig = true
	_uren = Regels.uren(o)
	ligt = {"deel": oud.get("deel", ""), "uur": int(oud.get("uur", 0))} if not oud.is_empty() else {"deel": "", "uur": 0}
	oud = {}
	if not ligt["uur"] in _uren: ligt["uur"] = 0
	for i in 4: _planken["uur%d" % (i + 1)].woord = Regels.UREN[_uren[i] - 1]
	_schik(0.0)
	hints = Regels.hints(o, _gewoon)
	await toneel.klok.draai(_klok_van(o))
	bezig = false
	if vraagt or later > 0: await strook.zeg([Regels.NU, Regels.LATER[later - 1]] if later > 0 else [Regels.VRAAG[mini(nr, 1)]])
	if later > 0: toneel.bordje = Regels.BORDJE[later - 1]
	while true:
		deel = "leggen"
		_schik()
		await _geroepen
		deel = "lezen"
		_roep.disabled = true
		toneel.rem = "luister"
		await strook.vraag([Regels.zin(ligt["deel"], ligt["uur"])], {"per_woord": true})
		deel = "trein"
		bezig = true
		var wat := Regels.trein(o, ligt["deel"], ligt["uur"])
		if wat == "goed":
			await _goed(later)
			return
		await _anders(wat, later)
		bezig = false
		hulp = true
		await poging(false)

func _goed(later: int) -> void:
	toneel.rem = "hoog"
	toneel.bordje = ""
	var tijd := float(Regels.minuten(ligt["deel"], ligt["uur"]))
	await toneel.rij_in("muziek", tijd)
	await toneel.naast_elkaar()
	_stil_maar()
	if later > 0:                                          # de klok van het perron haalt hem in
		await toneel.klok.draai(tijd, 0.5 + 0.4 * later)
	for k: Node2D in [toneel.klok, toneel.roep_klok]: toneel.wip(k, 10.0)
	Geluid.speel("tring")
	await wacht(350)
	toneel.deur_open()
	await wacht(200)
	await toneel.stap_uit(nr)
	for i in 3:
		toneel.speel(nr, 0.5)
		await wacht(420)
	gedaan.append("treinen/%s/%s" % [Regels.soort(lijst[nr]), "hulp" if hulp else "zelf"])
	toneel.rem = "voelt"
	bezig = false
	toneel.tinus_weg = true                                # die van vier uur ziet er vast anders uit
	await strook.zeg([Regels.GOED[nr % 3], Regels.TINUS[nr % 3]])
	bezig = true
	nr += 1
	hulp = false
	nieuwe_opgave()
	ligt = {"deel": "", "uur": 0}
	poging(true)
	_schik()
	await toneel.rij_uit()
	toneel.tinus_weg = false
	toneel.rem = "kijkt"
	bezig = false

## Een andere trein: een grap die laat zien wat er niet klopt. De tweede keer is hij kort.
func _anders(wat: String, later: int) -> void:
	var kort := gezien.has(wat)
	if wat == "vier":
		await toneel.schud()
	else:
		toneel.rem = "hoog"
		await toneel.rij_in(wat, Regels.minuten(ligt["deel"], ligt["uur"]))
		await toneel.naast_elkaar()
		toneel.klok.later = later                          # bij "twee uur later" wijst een lichte wijzer waar het heen moet
		if later == 0: toneel.klok.naar = Regels.op_weg(lijst[nr])      # en bij half en kwart voor licht het uur op waar de kleine wijzer heen gaat
		if kort: await wacht(1000)
		else: await {"slaap": toneel.sluip, "strand": toneel.krab, "pompoen": toneel.pompoen}[wat].call()
	bezig = false
	if not kort: await strook.zeg([Regels.ANDERS[wat]])
	elif not gezien.has("weg"):
		gezien["weg"] = true
		await strook.zeg([Regels.WEG])
	gezien[wat] = true
	bezig = true
	if hint_nr < 2: toneel.klok.later = 0
	await toneel.rij_uit()
	toneel.rem = "kijkt"

## Aan het eind spelen ze echt samen, en Tinus tikt mee zonder om te kijken.
func _lied() -> void:
	deel = "lied"
	toneel.rem = "luister"
	await strook.vraag([["sp_treinen_lied", Regels.LIED]], {"per_woord": true})
	bezig = true
	_zakt = true
	toneel.rem = "voelt"
	toneel.tinus_weg = true
	Geluid.speel("draaiorgel")
	for i in 12:
		for s in 3: toneel.speel(s, 0.5, 0.0, false)
		toneel.stoom(2)
		for s in toneel.spelers.size(): toneel.noot(toneel.spelers[s].position + Vector2(randf_range(-26, 26), -40), randi(), 3.0)
		toneel.dans(i % 2 == 0)
		await wacht(420)
	_zakt = false
	while _zak > 0.15 and not Hoofd.rust: await get_tree().process_frame
	bezig = false
	var slot: Array = invoer.get("slot", Regels.SLOT)
	if not slot.is_empty(): await strook.zeg(slot)

# ------------------------------------------------------------------ plankjes

func _hang(naam: String, ja: bool) -> void:
	if deel != "leggen" or strook.bezig(): return
	_planken[naam].wijst = false
	var wat := "deel" if naam.begins_with("deel") else "uur"
	var waarde: Variant = naam.trim_prefix("deel_") if wat == "deel" else _uren[int(naam.right(1)) - 1]
	if ja: ligt[wat] = waarde
	elif ligt[wat] == waarde: ligt[wat] = "" if wat == "deel" else 0
	Geluid.speel("klop" if ja else "tik")
	_schik()
	bewaar.emit(toestand())

func _wie_praat() -> void:
	var wie := strook.wie() if strook.zegt() else ""
	var praat := strook.praat()
	toneel.rem_praat = wie == "das" and praat
	toneel.komma = wie == "komma"
	toneel.komma_praat = praat
	if toneel.tinus in ["rust", "praat"]: toneel.tinus = "praat" if wie == "wasbeer" and praat else "rust"

func _mond_van(wie: String) -> float:
	var x := 2.0 if wie == "komma" else Toneel.TINUS.x - 6.0 if wie == "wasbeer" else Toneel.DEUR.x if wie in ["slaper", "strandgast"] else toneel.trein.position.x + 28.0
	return x * toneel.scale.x

func _process(delta: float) -> void:
	super(delta)
	var zak := float(_zakt) if Hoofd.rust else move_toward(_zak, float(_zakt), delta * 2.0)
	if zak != _zak:
		_zak = zak
		_leg()
	if deel == "leggen" and not strook.bezig():
		var klaar_ := not _roep.disabled
		_roep.scale = Vector2.ONE * (1.0 + (0.03 * sin(Time.get_ticks_msec() * 0.006) if klaar_ and not Hoofd.rust else 0.0))
		_maat -= delta
		if _maat < 0.0 and nr > 0:                         # wie er al zit speelt zachtjes mee
			_maat = 0.6 if toneel.beurt % 4 != 3 else 3.2
			if toneel.beurt % 4 < nr: toneel.speel(toneel.beurt % 4, 0.35, -12.0)
			toneel.beurt += 1

# ------------------------------------------------------------------ hints

## Waar het over gaat licht op: een wijzer, het uur waar die heen gaat, of het bordje.
func bij_hint(welke: int) -> void:
	hulp = true
	var later := int(lijst[nr].get("later", 0))
	toneel.klok.gloed_klein = welke == 1 and later == 0
	toneel.klok.gloed_groot = welke >= 2 and later == 0
	if later > 0: toneel.wip_bordje()
	else: toneel.klok.naar = Regels.op_weg(lijst[nr])
	if welke >= 2: toneel.klok.later = later

## Komma hangt het eerste stuk op; hangt dat er al, dan wijst hij het tweede.
func doe_voor() -> void:
	var a := Regels.antwoord(lijst[nr])
	if ligt["deel"] != a[0]: await doe_stap({"tik": "deel_" + a[0]})
	_planken["uur%d" % (_uren.find(a[1]) + 1)].wijst = ligt["uur"] != a[1]

func _stil_maar() -> void:
	toneel.klok.gloed_klein = false
	toneel.klok.gloed_groot = false
	toneel.klok.later = 0
	toneel.klok.naar = 0
	toneel.klok._zet(toneel.klok.tijd)
	for p: Plank in _planken.values(): p.wijst = false

# ------------------------------------------------------------------ voor de basis, de proef en speler.js

func toestand() -> Dictionary:
	return {"opgaven": lijst, "nr": nr, "deel": ligt["deel"], "uur": ligt["uur"], "hulp": hulp, "gezien": gezien.keys()}

func vondsten() -> Array: return gedaan

func vlakken() -> Dictionary:
	var uit := super()
	if deel != "leggen" or strook.bezig(): return uit
	for naam: String in _planken: uit[naam] = Rect2(_planken[naam].position, _planken[naam].size)
	var haken := _haken()
	haken.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.x < b.position.x)
	return uit.merged({"haak_a": haken[0], "haak_b": haken[1]})

func zet() -> Dictionary:
	if strook.leest(): return {"lees": 1}
	if deel != "leggen": return {}
	return _naar(Regels.antwoord(lijst[nr]))

## Een trein die er niet hoort: per opgave een keer, en steeds een andere.
func omweg() -> Dictionary:
	if nr >= lijst.size() or hulp and pogingen > 0: return {}
	if strook.leest(): return {"lees": 1}
	if deel != "leggen": return {}
	var a := Regels.antwoord(lijst[nr])
	var ruil: String = {"over": "voor", "voor": "over", "half": "over", "heel": "heel"}[a[0]]
	return _naar([ruil, a[1] if ruil != "heel" else _uren[0] if _uren[0] != a[1] else _uren[1]])

func _naar(a: Array) -> Dictionary:
	if ligt["deel"] != a[0]: return {"tik": "deel_" + a[0]}
	return {"tik": "uur%d" % (_uren.find(a[1]) + 1)} if ligt["uur"] != a[1] else {"tik": "roep"}
