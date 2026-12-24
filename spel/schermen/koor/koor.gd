# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## Het kikkerkoor, de speelvorm van aflevering 5. Een kikker zingt na wat het kind leest: een kwaak per woord, op zijn eigen noot, en elke noot is ook een
## belletje dat laag, midden of hoog opstijgt. Er is geen fout, er wordt niets geteld, en het koor wacht altijd.
##   deel "regel"    het kind geeft een kikker een regel (drie kaartjes). Met `vraag` zingt een ander eerst een vraag. Met `vrij` nog eens, en dan regent het
##                   wat er gezongen is (`regent`)
##   deel "lelies"   vijf lelies, groen, oranje of open; op een open lelie zingt Piep, en bij de tweede landt ze. Geeft dal.wijsje
##   deel "rijm"     het rijm lezen op dat wijsje: elk woord dat kleurt is de volgende noot. Er zingt een gast mee
##   deel "proef"    het koor oefent op dat wijsje, zo als het kind zegt: heel zacht, heel snel, op een poot
## Speelt in de wereld: de kikkers staan er als dingen (`boem`, `hik`, `piep`), en zolang dit duurt neemt dit scherm ze over. Wat ernaast staat (`mee`) wipt mee.
##   regels.gd    de standen, de oplossing en de keuring        zanger.gd     een kikker          spul.gd      belletjes, spetters, regen
##   dichtbij.gd  de strook water met de lelies                 liedregel.gd  de woorden          notenrij.gd  het wijsje in belletjes
## De invoer (`in`) staat boven in regels.gd.

const Regels := preload("res://schermen/koor/regels.gd")
const Zanger := preload("res://schermen/koor/zanger.gd")
const Spul := preload("res://schermen/wereld/koorspul.gd")
const Dichtbij := preload("res://schermen/koor/dichtbij.gd")
const Liedregel := preload("res://schermen/koor/liedregel.gd")
const Notenrij := preload("res://schermen/koor/notenrij.gd")

const TEMPO := {"boem": 450.0, "hik": 370.0, "piep": 330.0, "blad": 330.0}      ## ms per woord
const NOOT_VAN := {"boem": "l", "hik": "m", "piep": "h"}
## Waar een kikker zit als de plek er geen ding voor heeft (kunstpixels): [x, y, houding].
const PLEKJE := {"boem": [244, 244, "zit"], "hik": [212, 262, "zit"], "piep": [139, 94, "hangt"], "piep_zit": [243, 291, "knop"], "blad": [135, 150, "zit"]}
const KOORD := 139.0                     ## waar het koord uit de lucht komt
const STROOK := 96.0                     ## zoveel kunstpixels van de strook zijn er minstens te zien
const IN_BOEK := 108.0                   ## en zoveel in het boek: daar is de rest van de linkerbladzij voor de plek
const LOKT_NA := 7.0                     ## s niets getikt: de lelies wiebelen even

var _voor := Node2D.new()                ## hangt voor alles: de strook dichtbij
var _spul: Spul
var _voorspul := Spul.new()
var _zangers := {}                       ## id -> Zanger
var _verborgen: Array[Dictionary] = []   ## dingen van de wereld die zolang weg zijn
var _wips: Array[Dictionary] = []        ## dingen die meewippen
var _beurt := 0
var _vooraan := false                    ## de strook dichtbij is in beeld; jij en het maatje staan erboven
var _band := Liedregel.new()
var _knop := Button.new()                ## zing, nog een lied
var _klaar := Button.new()
var _na := 0                             ## het nummer van het liedje dat nu loopt: een ander nummer, en het houdt op
var _hard := 1.0
var _volgt := false                      ## na het draaien van het toestel schuift de plek nog op: Piep, aan haar koord, gaat dan mee
var _kaart := 0                          ## het kaartje dat het kind leest

# lelies
var _strook: Dichtbij
var _rij: Notenrij
var _stand := ""
var _gezongen := ""
var _zit := {}                           ## boem/hik -> op welke lelie (-1 = op de kant)
var _stil_s := 0.0

# rijm
var _wijsje := ""
var _wacht_rij: Array = []               ## woorden die nog een noot krijgen, en regels die uit zijn
var _n := 0
var _zingt_rij := false

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

func _init() -> void:
	dekt = false

# ------------------------------------------------------------------ het toneel

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("koor: " + e)
	maak_raam().add_child(_voor)
	_voor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_spul = Spul.new()
	_spul.z_index = 3900
	wereld.toneel().add_child(_spul)
	match Regels.deel(invoer):
		"regel":
			_zet_zanger(str(invoer.get("zanger", "boem")))
			if invoer.has("vraag"): _zet_zanger(str(invoer["vraag"].get("zanger", "hik")))
		"lelies":
			_strook = Dichtbij.new()
			_voor.add_child(_strook)
			_voor.add_child(_voorspul)
			_stand = _begin_stand()
			_strook.stand = _stand
			for wie: String in ["boem", "hik", "piep"]: _zet_zanger(wie)
			_verberg("koord")
		"rijm", "proef":
			for wie: String in invoer.get("zangers", {"l": "boem", "m": "hik", "h": "piep"}).values(): _zet_zanger(wie)
			_wijsje = _lees_wijsje(invoer.get("wijsje", ""))
	resized.connect(_leg)

func _verberg(id: String) -> void:
	var d: Dictionary = wereld.ding(id)
	if d.is_empty() or not d["s"].visible: return
	d["s"].hide()
	_verborgen.append(d)

func _zet_zanger(wie: String) -> void:
	if _zangers.has(wie): return
	var z := Zanger.new(wie)
	var ding := "lelieblad" if wie == "blad" else wie
	if wie == "piep" and Regels.deel(invoer) in ["rijm", "proef"]: ding = "piep_zit"            # voor het rijm is ze al geland
	var d: Dictionary = wereld.ding(ding)
	var p: Array = PLEKJE.get(ding, PLEKJE.get(wie, PLEKJE["boem"]))
	z.position = Vector2(p[0], p[1])
	z.houding = p[2]
	z.z_index = wereld.laag(z.position)
	if not d.is_empty():
		z.position = d["px"] + d["schuif"]
		z.z_index = d["s"].z_index
		var b := str(d.get("naam", ""))
		z.rand = b.contains("kop") or str(d["g"].get("atlas", "")) != "kikkers"      # een kikkerkop die in de plaat zelf getekend is (in de put): hij zit tot zijn kin in het water
		if b.contains("kop_sop"): z.kop = "kop_sop"
		z.rechts = b.contains("@r")
	if wie != "blad": for id: String in [wie, ding]: _verberg(id)
	z.set_meta("thuis", z.position)
	z.set_meta("gewoon", z.houding)
	wereld.toneel().add_child(z)
	_zangers[wie] = z

func z(wie: String) -> Zanger: return _zangers.get(wie)

func _exit_tree() -> void:
	for d in _verborgen: if is_instance_valid(d["s"]) and not d.get("weg", false): d["s"].show()
	_verborgen.clear()
	if not is_instance_valid(wereld): return
	for w in _wips: if w.has("d") and is_instance_valid(w["d"]["s"]): wereld.schuif_op(w["d"])
	for id: String in ["pad", "reiger"]: if not wereld.ding(id).is_empty(): wereld.laat_zien(wereld.ding(id))
	for n: Node2D in wereld.dieren().values(): n.offset_lucht = Vector2.ZERO
	for n: Node in [_spul] + _zangers.values(): if is_instance_valid(n): n.queue_free()

func _strook_op_scherm(p: Vector2) -> Vector2:
	return _voor.position + (_strook.position + p) * wereld.maat()

## Het vrije deel van het vel, voor wat in de strook zelf hangt.
func _vrij() -> Rect2:
	var r := strook.ruimte()
	return Rect2(r.position - strook.position, r.size)

func gedraaid() -> void:
	_leg()
	_volgt = true
	if _band.visible: _band.leg(_vrij() if deel != "nog" else _boven_de_knoppen())

func _leg() -> void:
	if size.x <= 0.0: return
	var f: float = wereld.maat()
	_voor.scale = Vector2(f, f)
	_voor.position = Vector2(roundf((size.x - 270.0 * f) * 0.5), 0.0)
	if _strook != null:
		# het vel is niet hoger dan nodig; wat over is, is water
		var top := maxf(minf(360.0 * f, size.y - Hoofd.randen[3] - 158.0), size.y - Hoofd.randen[3] - 190.0)
		strook.toneel = top * 270.0 / size.x
		var y := minf(350.0, top / f - STROOK)
		_strook.position.y = roundf(y)
		_strook.lelie_y = 54.0 + clampf((top / f - y - STROOK) * 0.3, 0.0, 18.0)
		if Hoofd.boek:                                       # de lelies onder op de linkerbladzij, de noten en de knop op de rechter
			_strook.position.y = roundf(size.y / f - IN_BOEK)
			_strook.lelie_y = 58.0
		_vooraan = true
		for wie: String in _zit: _zangers[wie].position = _zitplek(wie)
		_leg_knoppen()
	elif _band.visible: _band.position = _vrij().position
	if vrij: _leg_knoppen()

## De voet van wie het verst naar voren staat; zonder strook die van wie er zingt.
func laagst() -> float:
	var y := 0.0
	if _strook == null:
		var hoogst := INF
		for g: Zanger in _zangers.values():
			y = maxf(y, g.get_meta("thuis").y + (12.0 if g.rand else 6.0))
			hoogst = minf(hoogst, g.get_meta("thuis").y + g.vlak().position.y - g.position.y)
		var jij := y                                       # op een tablet ligt het vel over de plek: dan schuift hij verder op, zodat je jezelf en het maatje ook ziet
		for id_: String in ["speler", "maatje"]: if wereld.dier(id_) != null: jij = maxf(jij, wereld.dier(id_).voet().y + 5.0)
		y = maxf(y, minf(jij, hoogst - 12.0 + bovenkant() / maxf(0.01, wereld.maat())))      # maar wie zingt blijft er altijd helemaal op
	elif _vooraan: for n: Node2D in wereld.dieren().values(): y = maxf(y, n.position.y + 4.0)
	return y

func bovenkant() -> float: return _strook_op_scherm(Vector2.ZERO).y if _strook != null else super()

func _leg_knoppen() -> void:
	var r := _vrij()
	if _strook != null and Hoofd.boek:
		_knop.size = Vector2(minf(r.size.x, 280.0), 72)
		_knop.position = Vector2(r.get_center().x - _knop.size.x * 0.5, r.end.y - 76.0).round()
		var stap := minf(r.size.x / 5.0, 72.0)
		_rij.leg(Rect2(r.position + Vector2(0, 14), Vector2(r.size.x, r.size.y - 122.0)), range(5).map(func(i: int) -> float: return r.get_center().x + (i - 2) * stap), heel(3.0, 1.0))
	elif _strook != null:
		_rij.leg(Rect2(r.position + Vector2(0, -4), Vector2(r.size.x, 46)), range(5).map(func(i: int) -> float: return _strook_op_scherm(_strook.plek(i)).x), maxf(1.0, roundf(wereld.maat())) if wereld.maat() > 2.0 else wereld.maat())
		_knop.size = Vector2(minf(r.size.x, 220.0), 62)
		_knop.position = Vector2(r.get_center().x - _knop.size.x * 0.5, minf(r.position.y + 52.0, r.end.y - 62.0))
	else:
		for i in 2:
			var k: Button = [_knop, _klaar][i]
			k.size = Vector2(r.size.x * 0.5 - 6.0, 62)
			k.position = Vector2(r.position.x + i * (r.size.x * 0.5 + 6.0), r.end.y - 66.0)
	_knop.pivot_offset = _knop.size * 0.5

func _maak_knop(k: Button, naam_: String, tekst: String, icoon: String, op: Callable) -> void:
	k.name = naam_
	k.text = tekst
	if icoon != "": PixelIcoon.op(k, icoon)
	k.pressed.connect(op)
	k.hide()
	strook.add_child(k)

func wijs(wie: String) -> float:
	return (_zangers[wie] as Zanger).global_position.x - global_position.x if _zangers.has(wie) else super(wie)

func _noot(noot: String, db := 0.0) -> void: Geluid.speel("noot_" + noot, db)

# ------------------------------------------------------------------ het verloop

## Jij of het maatje staat soms net voor een kikker (daar tikte het kind): die loopt dan even naar zijn eigen plaats.
func _maak_plaats() -> void:
	if _strook != null: return
	for id: String in ["speler", "maatje"]:
		var n: Node2D = wereld.dier(id)
		if n == null or wereld.staplek(id) == Vector2.INF: continue
		for g: Zanger in _zangers.values():
			var r := g.vlak()
			if not n.vlak().grow(-6.0).intersects(Rect2(g.get_meta("thuis") + r.position - g.position, r.size)): continue
			wereld.loop(id, id)
			break

func speel() -> void:
	strook.add_child(_band)
	_maak_plaats()
	match Regels.deel(invoer):
		"regel": _speel_regel()
		"lelies": _speel_lelies()
		"rijm": _speel_rijm()
		"proef": _speel_proef()

func toestand() -> Dictionary:
	return {"stand": _stand, "gezongen": _gezongen} if Regels.deel(invoer) == "lelies" else {}

func zet() -> Dictionary:
	if strook.leest(): return {"lees": strook.eerste_regel() if Regels.deel(invoer) == "rijm" else 1}
	match deel:
		"lelies": return Regels.zet(_stand, int(invoer.get("open", 2)))
		"nog": return {"tik": "klaar"}
	return {}

func omweg() -> Dictionary:
	if deel == "lelies": return Regels.omweg(_stand, int(invoer.get("open", 2)), _gezongen)
	return {"tik": "nog"} if deel == "nog" and _beurt < 60 else {}

## Na de derde hint wijst het maatje ook tijdens het lezen iets aan: een kaartje, of het volgende woord van het rijm.
func geef_hint() -> void:
	await super()
	if hint_nr < 3 or not strook.leest(): return
	await wacht(700)
	if not strook.leest() or strook.ronde.fase == "af": return
	var kaart: LeesKaart = strook.ronde.kaart(0)
	if Regels.deel(invoer) == "rijm" and strook.ronde.fase == "tikken" and not kaart.zin.raak()[0]: strook.ronde.tik_zin(0)
	else: kaart.zin.gloei = maxi(0, kaart.zin.raak().find(false))
	kaart.zin.golf()

## Bij de lelies tikt het maatje er een open; zijn er al genoeg, dan zingt het koor.
func doe_voor() -> void:
	if deel != "lelies": return
	if wereld.wie("komma") != null: wereld.wie("komma").doe("blij", 700)
	await wacht(300)
	var nodig := int(invoer.get("open", 2))
	await doe_stap({"tik": "zing"} if Regels.lukt(_stand, nodig) else Regels.zet(_stand, nodig))

## Zegt een zin of een paar, en de band met woorden is dan even weg.
func _zeg(zinnen: Array) -> void:
	if zinnen.is_empty(): return
	_band.hide()
	await strook.zeg(zinnen)

# ------------------------------------------------------------------ deel "regel"

func _speel_regel() -> void:
	var wie := str(invoer.get("zanger", "boem"))
	if vrij:
		_maak_knop(_knop, "nog", "Nog een", "", _op_nog)
		_maak_knop(_klaar, "klaar", "Klaar", "vink", func() -> void:
			Geluid.speel("tik")
			af("goed"))
	strook.woord.connect(func(k: int, n: int, _ja: bool) -> void:
		_kaart = k
		_hap(wie, n))
	wereld.kijk_op(z(wie).position.x)                        # op een brede plek: de zanger in beeld
	if invoer.get("begin", []).size() > 0: await strook.zeg(invoer["begin"])
	var v: Dictionary = invoer.get("vraag", {})
	if not v.is_empty():
		deel = "vraag"
		bezig = true
		await _zing(str(v.get("zanger", "hik")), Regels.tekst(v["zin"]), str(v.get("noot", "m")))
		bezig = false
	await _kies(wie)

func _kies(wie: String) -> void:
	var kaarten: Array = invoer["kaartjes"]
	deel = "kiezen"
	z(wie).houding = z(wie).get_meta("gewoon")
	strook.vel = false
	_band.hide()
	var o := {"per_woord": true, "ids": kaarten.map(func(k: Dictionary) -> String: return str(k["zin"][0]) if k["zin"] is Array else str(k["zin"].get("id", "")))}
	if invoer.has("vraag"): o["zeg"] = [invoer["vraag"]["zin"]]
	var u := await strook.vraag(kaarten.map(func(k: Dictionary) -> String: return Regels.tekst(k["zin"])), o)
	var k: Dictionary = kaarten[int(u["keuze"])]
	_hard = lerpf(0.4, 1.7, float(u.get("hard", 0.5)))
	deel = "zingt"
	bezig = true
	var tekst := Regels.tekst(k["zin"])
	var doet := str(k.get("doet", ""))
	await _zing(wie, tekst, _noten(), {"doet": doet})
	await _erna(wie, doet)
	await _echo(tekst)
	bezig = false
	if vrij:
		_laat_regenen(str(invoer.get("regent", {}).get(k["id"], "")))
		deel = "nog"
		_beurt += 1
		strook.vel = true
		_leg_knoppen()
		_band.zet(tekst, _boven_de_knoppen())
		_knop.show()
		_klaar.show()
		_nog_eens(wie, tekst, _noten(), doet)
		return
	if doet != "staar": _nog_eens(wie, tekst, _noten(), doet)
	await _zeg(k.get("na", []))
	_na += 1
	_spul.plop()
	z(wie).kwaak(200)
	await _zeg(invoer.get("slot", []))
	strook.vel = false
	poging(true)
	af(str(k["id"]))

func _boven_de_knoppen() -> Rect2:
	var r := _vrij()
	return Rect2(r.position, Vector2(r.size.x, r.size.y - 74.0))

func _op_nog() -> void:
	if deel != "nog" or bezig: return
	Geluid.speel("tik")
	_knop.hide()
	_klaar.hide()
	_na += 1
	_kies(str(invoer.get("zanger", "boem")))

func _noten() -> String:
	var n := _lees_wijsje(invoer["noten"]) if invoer.has("noten") else str(invoer.get("noot", "l"))
	return n if n != "" else "l"

func _lees_wijsje(w: Variant) -> String:
	var uit := str(w)
	if uit.begins_with("dal."): uit = Dal.waarde(uit.trim_prefix("dal."))
	return uit if Regels.is_wijsje(uit) else Regels.GEWOON

## Onder in de put komt van alles wat er klinkt het eind terug, uit het gaatje met de draad. Niemand zegt er iets van.
func _echo(tekst: String) -> void:
	var e: Dictionary = invoer.get("echo", {}).get(str(wereld.plek["id"]), {})
	if e.is_empty() or Hoofd.rust or wereld.ding(str(e["ding"])).is_empty() or Staat.heeft("rijm_goed"): return
	await wacht(900)
	wereld.pufje(str(e["ding"]))
	wereld.zeg(Regels.eind(tekst), wereld.mond_van(str(e["ding"])), "", true)
	Geluid.dier(str(e["wie"]), "neutraal", 1)
	await wacht(1900)

## Elk woord dat het kind leest is een hapje: het vliegt van het kaartje naar zijn bek, en hij slikt het door.
func _hap(wie: String, n: int) -> void:
	if Hoofd.rust or deel != "kiezen" or wie == "blad": return
	var g := z(wie)
	var kaartje := Vector2(size.x * (0.2 + 0.1 * (n % 7)), strook.bovenkant() + 60.0)
	if Hoofd.boek: kaartje = Vector2(size.x + 12.0, strook.kaart(_kaart).get_center().y if strook.kaart(_kaart).has_area() else size.y * 0.8)      # van de andere bladzij: het komt over de vouw
	var van: Vector2 = wereld.van_scherm(kaartje)
	_spul.hap(van, g.mond(), 230.0)
	await wacht(210)
	if is_instance_valid(g) and not g.springt():
		g.kwaak(130, 0.0)
		_spul.pff(g.mond(), Vector2(0, -12), 1)

## Een regel zingen: elk woord een kwaak, een belletje en een lichtje op de band; wat ernaast staat wipt mee. o: doet, db, ms (per woord), zacht, nr (houdt op
## als er een ander liedje begint).
func _zing(wie: String, tekst: String, noten: String, o := {}) -> void:
	var g := z(wie)
	var doet := str(o.get("doet", ""))
	var zacht: bool = o.get("zacht", false)
	var db := float(o.get("db", linear_to_db(clampf(_hard, 0.5, 1.3))))
	var woorden := tekst.split(" ", false)
	var ms: float = o.get("ms", TEMPO.get(wie, 380.0))
	if doet == "haast": ms = 200.0
	if not zacht:
		_spul.plop()
		strook.vel = true
		_band.zet(tekst, _vrij())
		await wacht(420.0 if doet != "haast" else 120.0)
	var nr := _na
	var rij := _bellenrij(g, woorden.size())
	for i in woorden.size():
		if zacht and (nr != _na or not is_inside_tree()): return
		var n := Regels.noot(noten, i)
		if _band.visible: _band.licht(i, n)
		_noot(n, db)
		_spul.bel(n, g.mond(), Vector2(rij[0] + rij[1] * i, g.position.y - (0.0 if g.rand else 18.0) - Spul.HOOG[n]), not zacht, zacht)
		if not zacht or doet != "stil": _maat(i, g)
		var duur := ms
		match doet:
			"wip":
				g.spring(g.position, 20.0 + 5.0 * _hard, ms * 0.8, "spring#1")
				_spul.spat(g.position, 6, 0.9)
				_plons(g, ms * 0.8)
			"hoed":
				if zacht: g.kwaak(ms * 0.6)
				else:
					g.spring(g.position, 9.0 + 6.0 * i, ms * 0.78, "spring#1")
					if i == maxi(0, woorden.size() - 4) and not invoer.has("regent"): _spul.brief(g.position - Vector2(0, 16), ms * 4.0)
			"hik":
				if i == 0:
					Geluid.speel("hik", db)
					duur = 760.0
					g.schiet(46.0 if not zacht else 24.0, 560.0)
					_spul.spat(g.position, 10, 1.2)
					_plons(g, 560.0)
				else: g.kwaak(ms * 0.62, _hard)
			_: g.kwaak(ms * 0.62, _hard)
		await wacht(duur)
	if doet == "hoed" and not zacht and not Hoofd.rust: _zet_hoed(g)

func _plons(g: Zanger, na: float) -> void:
	await wacht(na)
	if not is_instance_valid(g): return
	Geluid.speel("plonsje", -5.0)
	_spul.spat(g.position, 7, 0.8)

func _zet_hoed(g: Zanger) -> void:
	Geluid.speel("papier")
	g.houding = "hoed"
	g.kwaak(260, 1.0)
	_spul.pff(g.mond() - Vector2(0, 16), Vector2(0, -20), 3)

## [x van het eerste belletje, stap]: een rij die in beeld blijft.
func _bellenrij(g: Zanger, n: int) -> Array:
	var stap := minf(21.0, 210.0 / maxi(1, n))
	var links: float = wereld.zicht().position.x + 14.0
	var breed := stap * (n - 1)
	var x := clampf(g.position.x - breed * 0.5, links, links + 242.0 - breed)
	# Staat er een dier waar de belletjes komen te hangen, dan schuift de rij ernaast: niet over zijn gezicht.
	var hoog := Rect2(0.0, g.position.y - 18.0 - Spul.HOOG["h"] - 8.0, 1.0, Spul.HOOG["h"] - Spul.HOOG["l"] + 16.0)
	for a: Node2D in wereld.dieren().values():
		var r: Rect2 = a.vlak()
		if not a.visible or r.end.y < hoog.position.y or r.position.y > hoog.end.y or r.end.x < x - 8.0 or r.position.x > x + breed + 8.0: continue
		var naast := [r.end.x + 8.0, r.position.x - 8.0 - breed].filter(func(q: float) -> bool: return q >= links and q <= links + 242.0 - breed)
		naast.sort_custom(func(p: float, q: float) -> bool: return absf(p - x) < absf(q - x))
		if not naast.is_empty(): x = naast[0]
		elif n > 1:                                          # past de rij er niet naast, dan dichter op elkaar, aan de kant waar de meeste plaats is
			var rechts: float = links + 242.0 - r.end.x - 8.0
			var links_: float = r.position.x - 8.0 - links
			var nauw := maxf(rechts, links_) / (n - 1)
			if nauw < 11.0: continue
			stap = minf(stap, floorf(nauw))
			breed = stap * (n - 1)
			x = r.end.x + 8.0 if rechts > links_ else r.position.x - 8.0 - breed
	return [x, stap]

## Wat er na het laatste woord gebeurt: daar zit de grap van dit kaartje.
func _erna(wie: String, doet: String) -> void:
	var g := z(wie)
	match doet:
		"lik":
			Geluid.speel("slurp")
			g.doe("lik#0", 330, 6)
			await wacht(330)
			g.doe("lik#1", 620, 7)
			await wacht(700)
		"stil":
			await wacht(700)
			await _krekel(2)
			await wacht(500)
		"hik": await wacht(200)
		"hoed": await wacht(500)
		"haast":                                                     # zag iemand hoe snel dat ging?
			await wacht(160)
			for kant: bool in [not g.rechts, g.rechts, not g.rechts]:
				g.rechts = kant
				await wacht(330)
			g.rechts = false
		"samen":
			var ander := z(str(invoer.get("vraag", {}).get("zanger", "hik")))
			await wacht(120)
			for q: Zanger in [g, ander]: if q != null: q.spring(q.position, 34.0, 520.0, "spring#1")
			Geluid.speel("lelie_tik")
			await wacht(520)
			Geluid.speel("plons")
			for q: Zanger in [g, ander]:
				if q == null: continue
				_spul.kring(q.position + Vector2(0, 2))
				_spul.spat(q.position, 12, 1.25)
			_maat(0, g)
			await wacht(600)
		"staar":
			var ander := z(str(invoer.get("vraag", {}).get("zanger", "hik")))
			if ander != null:
				g.rechts = ander.position.x > g.position.x
				ander.rechts = not g.rechts
			await wacht(1100)
			await _krekel(1)
			await wacht(800)
		_: await wacht(250)

## Er gebeurt niets. Er komt een krekel langs, die tsjirpt, en die gaat weer.
func _krekel(keer: int) -> void:
	if Hoofd.rust: return
	var k := Krekel.new()
	k.scale = _voor.scale
	k.position = Vector2(_buiten(), strook.top() + 2.0)
	k.naar = strook.size.x * 0.62
	strook.add_child(k)
	await wacht(620)
	for i in keer:
		if not is_instance_valid(k): return
		k.tsjirpt = 0.7
		Geluid.speel("krekel")
		await wacht(900)
	if is_instance_valid(k): k.naar = -40.0 if keer > 1 and not Hoofd.boek else _buiten() + 20.0      # in het boek ligt links de plaat: daar loopt hij niet overheen

## Net voorbij de rechterrand van het beeld, in de maat van de strook.
func _buiten() -> float: return get_viewport_rect().size.x - strook.global_position.x + 20.0

class Krekel extends Node2D:
	var naar := 0.0
	var tsjirpt := 0.0
	var _t := 0.0
	func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _process(delta: float) -> void:
		_t += delta
		tsjirpt = maxf(0.0, tsjirpt - delta)
		if absf(naar - position.x) > 1.0: position.x = move_toward(position.x, naar, 230.0 * delta)
		elif naar < 0.0 or naar > get_viewport_rect().size.x: queue_free()
		queue_redraw()
	func _draw() -> void:
		var loopt := absf(naar - position.x) > 1.0
		var q := Platen.plaat("koor", "krekel#%d" % (int(_t * 22.0) % 2 if tsjirpt > 0.0 else 0))
		if q == null: return
		if loopt and naar > position.x: draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
		draw_texture(q.tex, q.schuif + Vector2(0, -roundf(absf(sin(_t * 9.0)) * 5.0) if loopt else 0.0))

## Hij blijft het zingen, zachter, terwijl er al weer iemand praat.
func _nog_eens(wie: String, tekst: String, noten: String, doet: String) -> void:
	if Hoofd.rust: return
	_na += 1
	var nr := _na
	await wacht(900)
	if nr != _na or not is_inside_tree(): return
	await _zing(wie, tekst, noten, {"doet": doet if doet in ["wip", "haast"] else "", "db": -13.0, "zacht": true})

func _laat_regenen(wat: String) -> void:
	if wat == "" or Hoofd.rust: return
	var klein := bool(invoer.get("klein", false))
	var g: Zanger = _zangers.values()[0]
	var vak := Rect2(g.position - Vector2(26, 62), Vector2(52, 62)) if klein else Rect2(150, 40, 116, 180)
	_spul.regen(wat, vak, 10.0, 6.0 if klein else 12.0)

# ------------------------------------------------------------------ de maat: alles wat ernaast staat

## Een tel van het lied: de dingen van `mee`, je eigen dier, het maatje en wie er nog staat.
func _maat(i: int, wie: Zanger = null) -> void:
	if Hoofd.rust: return
	for n: Node2D in wereld.dieren().values(): if not n.loopt(): _wips.append({"n": n, "t": -40.0, "ms": 190.0, "hoog": 2.0, "zij": 0.0})
	for id: String in invoer.get("mee", {}).get(str(wereld.plek["id"]), []):
		var d: Dictionary = wereld.ding(id)
		if d.is_empty() or d["bezig"]: continue
		match id:
			"pad": if not str(d.get("naam", "")).contains("x"): _stam(d, i)
			"reiger": _knikt(d)
			"sla": _om_en_om(d, "sla_wip#%d" % (i % 2))
			"kopje": _wip(d, 1.0, 3.0 if i % 2 else -3.0, 380.0)
			"harnas", "haan": _wip(d, 4.0, 0.0, 200.0)
			_: _wip(d, 3.0, 1.0 if i % 2 else -1.0, 220.0)
	if wie != null and wie.wie == "blad": _wip(wereld.ding("lelieblad"), 5.0, 0.0, 240.0)

func _wip(d: Dictionary, hoog: float, zij: float, ms: float) -> void:
	if d.is_empty(): return
	for w in _wips: if w.has("d") and is_same(w["d"], d): w["t"] = 1e9
	_wips.append({"d": d, "t": 0.0, "ms": ms, "hoog": hoog, "zij": zij})

## Een stam van het pad gaat naar beneden en weer omhoog, elke tel de volgende.
func _stam(d: Dictionary, i: int) -> void:
	wereld.laat_zien(d, "pad#%d" % (i % 8 + 1))
	await wacht(190)
	if is_inside_tree() and not d["bezig"] and str(d.get("naam", "")) == "pad#%d" % (i % 8 + 1): wereld.laat_zien(d)

## De ene helft van de rij omhoog, en bij de volgende tel de andere.
func _om_en_om(d: Dictionary, beeld: String) -> void:
	wereld.laat_zien(d, beeld)
	await wacht(240)
	if is_inside_tree() and not d["bezig"] and str(d.get("naam", "")) == beeld: wereld.laat_zien(d)

func _knikt(d: Dictionary) -> void: wereld.laat_zien(d, "reiger#%d" % (2 if str(d.get("naam", "")) != "reiger#2" else 0))

func _doe_wips(ms: float) -> void:
	for w in _wips:
		w["t"] += ms
		var deel := clampf(w["t"] / w["ms"], 0.0, 1.0)
		var p := Vector2(roundf(sin(deel * PI) * w["zij"]), -roundf(sin(deel * PI) * w["hoog"]))
		if w.has("n"): if is_instance_valid(w["n"]): w["n"].offset_lucht = p
		elif w["t"] < 1e8 and is_instance_valid(w["d"]["s"]) and not w["d"]["bezig"]: wereld.schuif_op(w["d"], p)
	_wips = _wips.filter(func(w: Dictionary) -> bool: return w["t"] < w["ms"] and (not w.has("n") or is_instance_valid(w["n"])))

# ------------------------------------------------------------------ deel "lelies"

## Hoe de lelies erbij liggen als het begint: zoals het kind ze liet, ook na een nee op het wijsje (dan staat het al in het dal). Speelt het kind deze
## aflevering opnieuw, dan telt het wijsje van de vorige keer niet.
func _begin_stand() -> String:
	if Regels.is_wijsje(str(oud.get("stand", ""))): return str(oud["stand"])
	var dal: Variant = Staat.verhaal.get("dal") if bool(Staat.verhaal.get("opnieuw", false)) else Staat.boek.get("dal")
	if dal is Dictionary and Regels.is_wijsje(str(dal.get("wijsje", ""))): return str(dal["wijsje"])
	return str(invoer.get("stand", "lmlml"))

func _speel_lelies() -> void:
	_rij = Notenrij.new()
	strook.add_child(_rij)
	_rij.zet(_stand)
	_rij.hide()
	_maak_knop(_knop, "zing", "Zing!", "", _op_zing)
	_gezongen = str(oud.get("gezongen", ""))
	_leg()
	deel = "komt"
	bezig = true
	await _schuif_in()
	bezig = false
	if _stand == str(invoer.get("stand", "lmlml")) and oud.is_empty(): await strook.zeg(invoer.get("begin", []))
	_mag_tikken()

func _mag_tikken() -> void:
	deel = "lelies"
	bezig = false
	_stil_s = 0.0
	strook.vel = true
	_rij.show()
	_knop.show()

## De strook schuift voor het moeras, en de twee grote kikkers springen van hun eigen blad naar de voorste rij.
func _schuif_in() -> void:
	var eind := _strook.position.y
	var beneden: float = size.y / wereld.maat() + 30.0
	strook.vel = true                                     # hij komt achter het vel vandaan
	var van := {}
	for wie: String in ["boem", "hik"]: van[wie] = wereld.op_scherm(z(wie).position)
	if not Hoofd.rust:
		_strook.position.y = beneden
		var t := create_tween()
		t.tween_property(_strook, "position:y", eind, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Geluid.speel("plonsje", -8.0)
		await wacht(430)
	for wie: String in ["boem", "hik"]:
		var g := z(wie)
		g.get_parent().remove_child(g)
		_strook.add_child(g)
		g.z_index = 0
		g.position = (van[wie] - _voor.position) / wereld.maat() - Vector2(0, eind)
		_zit[wie] = _stand.find(NOOT_VAN[wie])
		g.spring(_zitplek(wie), 34.0, 480.0)
		_landt_op(wie, 480.0)
		await wacht(160)
	await wacht(420)
	# Piep en haar koord horen vanaf nu ook bij wat vooraan is
	var p := z("piep")
	p.get_parent().remove_child(p)
	_voor.add_child(p)
	_voor.move_child(p, _voorspul.get_index())
	p.z_index = 0
	p.houding = "hangt"
	p.position = _piep_hangt()

func _piep_hangt() -> Vector2:
	return (wereld.op_scherm(z("piep").get_meta("thuis")) - _voor.position) / wereld.maat()

func _zitplek(wie: String) -> Vector2:
	var i: int = _zit.get(wie, -1)
	return _strook.zit(i) if i >= 0 else Dichtbij.WACHT[wie]

func _landt_op(wie: String, na: float) -> void:
	await wacht(na)
	var i: int = _zit.get(wie, -1)
	if i < 0 or not is_inside_tree(): return
	_strook.druk(i, 110.0)
	Geluid.speel("plonsje", -14.0)

func _naar_lelie(wie: String, i: int, ms := 270.0) -> void:
	var g := z(wie)
	var ver := absf(_strook.zit(i).x - g.position.x) if i >= 0 else 60.0
	_zit[wie] = i
	if i < 0 or ver > 4.0:
		var duur := ms * clampf(0.7 + ver / 220.0, 0.75, 1.5)
		_landt_op(wie, duur)
		await g.spring(_zitplek(wie), clampf(14.0 + ver * 0.14, 16.0, 40.0), duur)

## Een vinger op lelie i: groen, oranje, open. De kikker van die kleur springt erop en zingt; bij open klinkt Piep van boven.
func tik_lelie(i: int) -> void:
	if deel != "lelies" or strook.bezig(): return
	_stil_s = 0.0
	_strook.lok(false)
	_stand = Regels.tik(_stand, i)
	var n := _stand[i]
	_strook.druk(i)
	_strook.zet_lelie(i, n)
	_rij.zet(_stand)
	_rij.hop(i)
	Geluid.speel("lelie_tik", -4.0)
	for wie: String in ["boem", "hik"]:                    # wie hier zat moet weg: naar een ander blad van zijn kleur, of naar de kant
		if _zit[wie] == i and NOOT_VAN[wie] != n: _naar_lelie(wie, _ander_blad(wie, i))
	if n == "h":
		z("piep").kwaak(320)
		await wacht(90)
		_noot("h", -3.0)
		_voorspul.bel("h", z("piep").mond(), z("piep").mond() + Vector2(16, -14), false, true)
	else:
		var wie: String = NOOT_VAN.find_key(n)
		await _naar_lelie(wie, i, 230.0)
		if _stand[i] != n or _zit[wie] != i or deel != "lelies": return       # intussen is er weer getikt
		_noot(n)
		z(wie).kwaak(260)
		_voorspul.bel(n, _strook.position + z(wie).mond(), _strook.position + _strook.zit(i) - Vector2(-14, Spul.HOOG[n] + 8.0), false, true)
	_knop_lokt()

func _ander_blad(wie: String, zonder: int) -> int:
	var beste := -1
	for i in 5: if i != zonder and _stand[i] == NOOT_VAN[wie] and (beste < 0 or absi(i - zonder) < absi(beste - zonder)): beste = i
	return beste

## Genoeg plek: de knop wiebelt even.
func _knop_lokt() -> void:
	if Hoofd.rust or not Regels.lukt(_stand, int(invoer.get("open", 2))) or not _knop.visible: return
	var t := _knop.create_tween()
	t.tween_property(_knop, "scale", Vector2(1.07, 0.93), 0.08)
	t.tween_property(_knop, "scale", Vector2(0.96, 1.05), 0.09)
	t.tween_property(_knop, "scale", Vector2.ONE, 0.12)

func _op_zing() -> void:
	if deel != "lelies" or bezig or strook.bezig(): return
	Geluid.speel("tik")
	deel = "zingt"
	bezig = true
	_strook.lok(false)
	_rij.show()
	_knop.disabled = true
	_gezongen = _stand
	var nodig := int(invoer.get("open", 2))
	var wat := Regels.geval(_stand, nodig)
	if wat == "alleen":
		await wacht(600)
		await _krekel(1)
		bezig = false
		await strook.zeg(invoer.get("alleen", []))
		bezig = true
	if wat == "vol": await _door_elkaar()
	else: await _zing_lelies(nodig)
	bezig = false
	_knop.disabled = false
	if Regels.lukt(_stand, nodig):
		await _geland()
		return
	await strook.zeg(invoer.get(wat, []))
	deel = "terug"
	if wat == "krap": await _weer_omhoog()
	_voorspul.plop()
	await poging(false)
	_mag_tikken()

## Van links naar rechts: op elke lelie een noot. Waar er een open is zingt Piep, en die zakt daarvan.
func _zing_lelies(nodig: int) -> void:
	var p := z("piep")
	var open_ := 0
	var hoog := p.position
	await wacht(250)
	for i in 5:
		var n := _stand[i]
		if n == "h":
			open_ += 1
			if open_ > nodig: await p.spring(_strook.zit(i), 24.0, 330.0)          # ze zit al: voortaan springt ze mee
			_laat_noot(i, n, _strook.position + p.mond() if p.get_parent() == _strook else p.mond())
			p.kwaak(260)
			_strook.druk(i, 200.0)
			await wacht(300)
			if open_ < nodig: await _zak(p, hoog.lerp(_piep_boven(i), 0.52 * open_ / maxi(1, nodig - 1)))
			elif open_ == nodig: await _land(p, i)
			else: await wacht(120)
		else:
			var wie: String = NOOT_VAN.find_key(n)
			if _zit[wie] != i: await _naar_lelie(wie, i, 250.0)
			else: _strook.druk(i, 110.0)
			_laat_noot(i, n, _strook.position + z(wie).mond())
			z(wie).kwaak(290)
			await wacht(350)
	await wacht(300)

func _laat_noot(i: int, n: String, mond: Vector2) -> void:
	_noot(n)
	_rij.hop(i)
	_maat(i)
	_voorspul.bel(n, mond, _strook.position + Vector2(_strook.plek(i).x, _strook.lelie_y - {"l": 46.0, "m": 66.0, "h": 86.0}[n]))

func _piep_boven(i: int) -> Vector2: return _strook.position + _strook.zit(i) - Vector2(0, 40)

## Een stap: ze laat wat lucht los, wordt een maat dunner en zakt, met koord en al.
func _zak(p: Zanger, naar: Vector2) -> void:
	Geluid.speel("pff")
	p.doe("zakt#0", 420)
	_voorspul.pff(p.position + Vector2(12, 16), Vector2(46, -14), 5)
	await _glijd(p, naar, 520.0)
	p.doe("zakt#1", 500)

func _glijd(p: Zanger, naar: Vector2, ms: float) -> void:
	if Hoofd.rust:
		p.position = naar
		return
	var t := create_tween()
	t.tween_property(p, "position", naar, ms / 1000.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

## Plek! Alle lucht eruit: ze schiet nog een keer heen en weer, en ploft dan op de open lelie, met het knopje van het koord nog in haar poot.
func _land(p: Zanger, i: int) -> void:
	Geluid.speel("pff")
	p.doe("zakt#0", 300)
	var doel := _strook.position + _strook.zit(i)
	if not Hoofd.rust:
		var van := p.position
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			p.position = van.lerp(doel - Vector2(0, 34), q * q) + Vector2(sin(q * TAU * 2.0) * 22.0 * (1.0 - q), 0)
			p.rechts = cos(q * TAU * 2.0) > 0.0, 0.0, 1.0, 0.75)
		for k in 5:
			_voorspul.pff(p.position + Vector2(-8 if p.rechts else 8, 18), Vector2(-60 if p.rechts else 60, 10), 2)
			if k == 2: p.doe("zakt#1", 700)
			await wacht(140)
		if t.is_running(): await t.finished
	p.get_parent().remove_child(p)
	_strook.add_child(p)
	p.position = _strook.zit(i)
	p.houding = "knop"
	p.rechts = false
	p.doe("spring#1", 90)
	_strook.druk(i, 220.0)
	_strook.kring(_strook.plek(i))
	Geluid.speel("plons", -6.0)
	_voorspul.spat(doel, 10, 1.1)
	await wacht(330)

## Er was te weinig plek: ze hapt lucht en stijgt weer.
func _weer_omhoog() -> void:
	var p := z("piep")
	p.doe("zakt#0", 260)
	Geluid.speel("schuiffluit_op", -8.0)
	await _glijd(p, _piep_hangt(), 700.0)

## Geen plek voor Piep: de twee groten zingen dwars door elkaar, zij piept er vergeefs bovenuit, en de reiger valt om van het lawaai.
func _door_elkaar() -> void:
	var p := z("piep")
	var blad := {"boem": _bladen("l"), "hik": _bladen("m")}
	for i in 9:
		for wie: String in ["boem", "hik"]:
			if i % 2 == (0 if wie == "boem" else 1) and i < 6: continue       # eerst om en om, dan tegelijk
			var l: Array = blad[wie]
			if l.is_empty(): continue
			_springt_en_zingt(wie, l[(i / 2 + (1 if wie == "hik" else 0)) % l.size()], 190.0)
		wereld.beef(Vector2(1.6, 0), 0.12 + i * 0.04)
		if i % 3 == 1:
			p.kwaak(200)
			_noot("h", -9.0)
			_voorspul.bel("h", p.mond(), p.mond() + Vector2(randf_range(-20, 20), -12), false, true)
		_maat(i)
		await wacht(230.0 - i * 6.0)
	await wacht(250)
	var r: Dictionary = wereld.ding("reiger")
	if not r.is_empty() and not Hoofd.rust:
		_schrikt(900.0)
		await wereld.toon("reiger", [{"beeld": "reiger#3", "ms": 260}, {"beeld": "reiger#4", "ms": 420}, {"geluid": "schuiffluit_neer"}, {"schuif": [0, 22], "ms": 220}, {"geluid": "plons"}, {"beeld": "reiger#5", "ms": 10},
			{"schuif": [0, -22], "ms": 10}, {"deeltjes": "druppel"}, {"wacht": 260}, {"beeld": "reiger#6", "ms": 1000}, {"beeld": "reiger#0", "ms": 60}])
	else:
		Geluid.speel("plons")
		await wacht(500)

func _schrikt(na: float) -> void:
	await wacht(na)
	for n: Node2D in wereld.dieren().values(): n.doe("schrik", 500)
	wereld.beef(Vector2(1.6, 0), 0.2)

func _bladen(n: String) -> Array: return range(5).filter(func(i: int) -> bool: return _stand[i] == n)

func _springt_en_zingt(wie: String, i: int, ms: float) -> void:
	_noot(NOOT_VAN[wie], 1.0)
	_voorspul.bel(NOOT_VAN[wie], _strook.position + z(wie).mond(), _strook.position + z(wie).mond() + Vector2(randf_range(-24, 24), -randf_range(20, 60)), false)
	if _zit[wie] != i: await _naar_lelie(wie, i, ms)
	z(wie).kwaak(150, 1.6)

func _geland() -> void:
	deel = "geland"
	bezig = true
	_rij.hide()
	_knop.hide()
	Geluid.speel("gelukt")
	for wie: String in ["boem", "hik"]: z(wie).spring(z(wie).position, 26.0, 420.0, "spring#1")
	z("piep").kwaak(360)
	await wacht(620)
	bezig = false
	poging(true)
	await strook.zeg(invoer.get("geland", []))
	deel = "weg"
	bezig = true
	_voorspul.plop()
	z("boem").doe("buig", 700)                              # een net koor buigt
	await wacht(500)
	_vooraan = false                                        # de wereld zakt weer op zijn plaats
	if not Hoofd.rust: await create_tween().tween_property(_strook, "position:y", size.y / wereld.maat() + 40.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN).finished
	af("goed", {"wijsje": _stand})

## Het koord loopt van de lucht naar de poot van Piep.
func _teken_koord() -> void:
	var p := z("piep")
	var hand := p.position + Vector2(0, -1) if p.houding == "hangt" else p.position + Vector2(-5.0 if p.rechts else 5.0, -3.0 - p.wip)
	if p.get_parent() == _strook: hand += _strook.position
	var boven: Vector2 = (wereld.op_scherm(Vector2(KOORD, 0)) - _voor.position) / wereld.maat()
	var q := Platen.plaat("koor", "touw")
	if q == null: return
	var y := minf(boven.y, 0.0)
	while y < hand.y:
		var x := lerpf(boven.x, hand.x, clampf((y - boven.y) / maxf(1.0, hand.y - boven.y), 0.0, 1.0))
		var h := minf(2.0, hand.y - y)
		_koord.draw_texture_rect_region(q.tex.atlas, Rect2(Vector2(roundf(x) - 1.0, roundf(y)), Vector2(2, h)), Rect2(q.tex.region.position + Vector2(0, 0 if int(y / 2.0) % 2 == 0 else 2), Vector2(2, h)))
		y += 2.0

var _koord := Node2D.new()

# ------------------------------------------------------------------ deel "rijm"

func _speel_rijm() -> void:
	var regels := _regels()
	if not invoer.get("begin", []).is_empty(): await strook.zeg(invoer["begin"])
	deel = "lezen"
	strook.woord.connect(func(_r: int, _w: int, gehoord: bool) -> void: _zet_in_de_rij({"noot": gehoord}))
	strook.regel.connect(func(nr: int) -> void: _zet_in_de_rij({"regel": nr}))
	await strook.vraag(regels.map(func(r: Dictionary) -> String: return r["tekst"]), {"samen": true, "per_woord": true, "ids": regels.map(func(r: Dictionary) -> String: return r["id"])})
	deel = "slot"
	bezig = true
	strook.vel = true
	_band.zet("\n".join(regels.map(func(r: Dictionary) -> String: return r["tekst"])), _vrij())
	while _zingt_rij or not _wacht_rij.is_empty(): await wacht(60)
	await wacht(500)
	Geluid.muziek("koor")
	await wacht(300)
	# nu het hele lied achter elkaar, boven de muziek; met de stem is dit de eerste keer dat je het hoort, want zolang het oor luistert is alles stil
	_n = 0
	for i in _band.aantal():
		_band.licht(i, Regels.noot(_wijsje, i))
		_zing_noot(Regels.noot(_wijsje, i), 0.0, i)
		await wacht(280)
	await wacht(250)
	for g: Zanger in _zangers.values(): g.spring(g.position, 30.0, 460.0, "spring#1")
	_noot("l")
	_noot("m")
	_noot("h")
	for n_: Node2D in wereld.dieren().values(): n_.doe("juich", 900)
	await wacht(520)
	Geluid.speel("plons", -4.0)
	for g: Zanger in _zangers.values():
		_spul.kring(g.position + Vector2(0, 2))
		_spul.spat(g.position, 9, 1.1)
	await wacht(700)
	poging(true)
	af("goed")

# ------------------------------------------------------------------ deel "proef"

func _speel_proef() -> void:
	var over: Array = invoer["kaartjes"].duplicate()
	if not invoer.get("begin", []).is_empty(): await strook.zeg(invoer["begin"])
	var keer := int(invoer.get("keer", 1))
	for beurt in keer:
		_beurt = beurt
		deel = "kiezen"
		strook.vel = false
		_band.hide()
		var u := await strook.vraag(over.map(func(k: Dictionary) -> String: return Regels.tekst(k["zin"])), {"per_woord": true,
			"ids": over.map(func(k: Dictionary) -> String: return str(k["zin"][0]) if k["zin"] is Array else str(k["zin"].get("id", "")))})
		var k: Dictionary = over.pop_at(int(u["keuze"]))
		deel = "zingt"
		bezig = true
		strook.vel = true
		_band.zet(Regels.tekst(k["zin"]), _vrij())
		await wacht(420)
		match str(k["doet"]):
			"zacht": await _oefen_zacht()
			"snel": await _oefen_snel()
			"poot": await _oefen_poot()
		_spul.plop()
		bezig = false
		await _zeg(k.get("na", []))
		if beurt < keer - 1: await _zeg(invoer.get("tussen", []))
	await _zeg(invoer.get("slot", []))
	strook.vel = false
	poging(true)
	af("goed")

func _van(noot: String) -> Zanger: return _zangers.get(str(invoer.get("zangers", {}).get(noot, NOOT_VAN.find_key(noot))), _zangers.values()[0])

## Zo zacht als een slak: hun bekken gaan open en dicht, er komt een heel klein belletje uit, en verder niets. Dan een krekel: die is harder.
func _oefen_zacht() -> void:
	for i in _band.aantal():
		var n := Regels.noot(_wijsje, i)
		var g := _van(n)
		_band.licht(i, n)
		g.kwaak(260, 0.0)
		_spul.bel(n, g.mond(), g.mond() + Vector2(-6.0 + (i * 5) % 13, -16.0), false, true)
		await wacht(430)
	await wacht(700)
	await _krekel(2)
	await wacht(400)

## Zo snel als het kan: alles in een adem. Alleen Boem heeft voor een noot zijn tijd nodig, en die komt dus na.
func _oefen_snel() -> void:
	for i in _band.aantal():
		var n := Regels.noot(_wijsje, i)
		_band.licht(i, n)
		_zing_noot(n, -2.0, i)
		await wacht(120)
	await wacht(900)
	var b := z("boem")
	if b == null: return
	_noot("l", 1.0)
	b.kwaak(1100, 2.0)
	_spul.bel("l", b.mond(), b.mond() + Vector2(0, -Spul.HOOG["l"]), false)
	_maat(0)
	await wacht(1200)

## Op een poot: ze wiebelen bij elke noot, en dan valt de een na de ander in het water. Piep het laatst.
func _oefen_poot() -> void:
	for i in _band.aantal():
		var n := Regels.noot(_wijsje, i)
		_band.licht(i, n)
		_zing_noot(n, 0.0, i)
		for wie: String in _zangers: if wie != _van(n).wie: _zangers[wie].spring(_zangers[wie].get_meta("thuis") + Vector2(3.0 if i % 2 else -3.0, 0.0), 5.0, 240.0, "spring#0")
		await wacht(330)
	await wacht(260)
	for q: Array in [["hik", 330.0], ["boem", 1100.0], ["piep", 900.0]]:
		if not _zangers.has(q[0]): continue
		_valt(z(q[0]))
		await wacht(q[1])

func _valt(g: Zanger) -> void:
	await g.spring(g.position, 16.0, 300.0, "spring#1")
	if not is_instance_valid(g): return
	Geluid.speel("plons" if g.wie == "boem" else "plonsje", -3.0)
	_spul.kring(g.position + Vector2(0, 2))
	_spul.spat(g.position, 11, 1.2)
	if Hoofd.rust: return
	g.hide()
	await wacht(650)
	if not is_instance_valid(g): return
	g.position = g.get_meta("thuis")
	g.show()
	_spul.spat(g.position, 5, 0.6)
	g.kwaak(300, 0.0)

func _regels() -> Array:
	var afl: Aflevering = Verhaal.nu.afl if Verhaal.nu != null else null
	var l := afl.leesding(str(invoer.get("leesding", ""))) if afl != null else {}
	if not l.is_empty(): return l["regels"]
	return invoer.get("regels", [["", "Regen, tik maar op het water."], ["", "Nu een drup, de rest komt later."]]).map(func(r: Array) -> Dictionary: return {"id": r[0], "tekst": r[1]})

func _zet_in_de_rij(wat: Dictionary) -> void:
	_wacht_rij.append(wat)
	if not _zingt_rij: _werk_rij_af()

## Elk woord een noot, op volgorde. Komen er een paar tegelijk binnen (het oor hoort in stukjes), dan zingt het koor ze vlot achter elkaar.
func _werk_rij_af() -> void:
	_zingt_rij = true
	while not _wacht_rij.is_empty() and is_inside_tree():
		var w: Dictionary = _wacht_rij.pop_front()
		if w.has("regel"): await _na_regel(int(w["regel"]))
		elif w["noot"]:
			_zing_noot(Regels.noot(_wijsje, _n), 0.0, _n)
			_n += 1
			await wacht(130.0 if _wacht_rij.size() > 1 else 190.0)
		else:                                                # het oor miste het: Piep zingt het nog even na
			_n += 1
			_zing_noot("h", -7.0, _n, true)
			await wacht(170)
	_zingt_rij = false

func _zing_noot(n: String, db: float, i: int, klein := false) -> void:
	var g: Zanger = _zangers.get(str(invoer.get("zangers", {}).get(n, NOOT_VAN.find_key(n))), _zangers.values()[0])
	_noot(n, db)
	_spul.bel(n, g.mond(), g.mond() + Vector2(-10.0 + (i * 7) % 21, -Spul.HOOG[n] * 0.85), false, klein)
	_maat(i)
	if g.wie == "boem" and invoer.has("wip") and not klein:
		g.spring(g.position, 17.0, 250.0, "spring#1")
		_plons(g, 250.0)
	else:
		g.kwaak(230)
		_spul.kring(g.position + Vector2(0, 2))

func _na_regel(nr: int) -> void:
	var rij: Array = invoer.get("per_regel", [])
	if nr < rij.size() and Verhaal.nu != null: Verhaal.nu.regel_af(rij[nr])      # wat er in de wereld bij gebeurt; de muziek begint pas als het laatste woord geklonken heeft
	_gast_doet()
	await wacht(120)

## Wie er vandaag meezingt, op zijn eigen manier. Het kind leest gewoon door.
func _gast_doet() -> void:
	var alle: Dictionary = invoer.get("gast", {})
	for wie: String in alle:
		if not alle[wie] is Dictionary: continue
		var n: Node2D = wereld.dier(wie)
		if n == null: continue
		var bij: Rect2 = n.vlak()
		match str(alle[wie].get("doet", "")):
			"roep":
				var zin: Variant = alle[wie].get("zin", [])
				n.doe("juich", 900)
				wereld.zeg(Regels.tekst(zin), bij, str(zin["id"] if zin is Dictionary else zin[0]))
				if wie == "bol": for i in 3:
					_noot("l", -4.0)
					await wacht(230)
				else: Geluid.speel("tring", -4.0)                 # zijn klok springt open
			"snurk":
				Geluid.speel("snurk")
				_spul.bel("h", bij.position + Vector2(bij.size.x * 0.4, 14), bij.position + Vector2(bij.size.x * 0.4 + 4.0, -6), false)
			"blaas":
				Geluid.speel("toeter", -15.0)
				_spul.pff(bij.position + Vector2(4, bij.size.y * 0.5), Vector2(-40, -4), 4)
				_wip(wereld.ding("riet"), 0.0, -3.0, 700.0)

# ------------------------------------------------------------------ vingers en tijd

func vlakken() -> Dictionary:
	var uit := super()
	if _strook != null and deel == "lelies" and not strook.bezig():
		for i in 5:
			var r := _strook.vlak(i)
			uit["lelie_%d" % (i + 1)] = Rect2(_strook_op_scherm(r.position), r.size * wereld.maat())
	return uit

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed): return
	if _strook != null and deel == "lelies" and not strook.bezig():
		for i in 5:
			var r := _strook.vlak(i)
			if Rect2(_strook_op_scherm(r.position), r.size * wereld.maat()).has_point(e.position):
				tik_lelie(i)
				return
	_voor_de_lol(e.position)

func _input(e: InputEvent) -> void:
	super(e)
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed and strook.leest():      # het blad met kaartjes ligt eroverheen
		var p: Vector2 = e.position - global_position
		if p.y < strook.bovenkant() and (not Hoofd.boek or Rect2(Vector2.ZERO, size).has_point(p)): _voor_de_lol(p)

## Een tik op iets waar nu niets van hoeft: een kikker kwaakt, het water spettert, en de rest glinstert.
func _voor_de_lol(p: Vector2) -> void:
	if Hoofd.rust or strook.zegt(): return
	for wie: String in _zangers:
		var g: Zanger = _zangers[wie]
		if g.springt() or wie == "blad" or not Rect2(_zanger_op_scherm(g, g.vlak().position), g.vlak().size * wereld.maat()).grow(6).has_point(p): continue
		if bezig: return
		g.kwaak(260)
		_noot(NOOT_VAN[wie], -4.0)
		if g.get_parent() == wereld.toneel(): _spul.bel(NOOT_VAN[wie], g.mond(), g.mond() + Vector2(8, -26), false, true)
		else: _voorspul.bel(NOOT_VAN[wie], (_zanger_op_scherm(g, g.mond()) - _voor.position) / wereld.maat(), (_zanger_op_scherm(g, g.mond()) - _voor.position) / wereld.maat() + Vector2(8, -26), false, true)
		return
	if _strook != null and p.y > _strook_op_scherm(Vector2(0, 6)).y:
		var q: Vector2 = (p - _voor.position) / wereld.maat() - _strook.position
		_strook.kring(q)
		_voorspul.spat(q + _strook.position, 5, 0.7)
		Geluid.speel("plonsje", -10.0)
		return
	for id: String in ["reiger", "kopje"]:
		var d: Dictionary = wereld.ding(id)
		if d.is_empty() or d["bezig"] or not wereld.vlak_van(id).has_point(wereld.van_scherm(p)): continue
		if id == "reiger": _knikt(d)
		else: _wip(d, 2.0, 4.0, 420.0)
		Geluid.speel("plonsje", -10.0)
		return
	wereld.tik_zomaar(p)

func _zanger_op_scherm(g: Zanger, p: Vector2) -> Vector2:
	if g.get_parent() == _strook: return _strook_op_scherm(p)
	return _voor.position + p * wereld.maat() if g.get_parent() == _voor else wereld.op_scherm(p)

func _process(delta: float) -> void:
	super(delta)
	_doe_wips(delta * 1000.0)
	var wie := strook.wie() if strook.praat() else ""
	for g: String in _zangers: _zangers[g].praat = g == wie
	if _strook != null:
		for g: String in _zit: if _zit[g] >= 0 and not _zangers[g].springt(): _zangers[g].drijft = _strook.deint(_zit[g])
		if deel == "lelies" and not strook.bezig():
			_stil_s += delta
			if _stil_s > LOKT_NA and not Hoofd.rust: _strook.lok(fmod(_stil_s, LOKT_NA) < 3.8)
		if _volgt and deel == "lelies" and z("piep").get_parent() == _voor and not z("piep").springt(): z("piep").position = _piep_hangt()
		if _koord.get_parent() == null:
			_voor.add_child(_koord)
			_koord.draw.connect(_teken_koord)
		_koord.queue_redraw()
