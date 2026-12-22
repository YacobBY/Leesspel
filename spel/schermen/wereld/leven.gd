# SPDX-License-Identifier: GPL-3.0-or-later
class_name Leven
extends Node2D
## Klein leven op een plek als er niets gebeurt: een mus die rondpikt, een slak die er drie minuten over doet, Komma die op je rug klimt. Wat er is, waar,
## wanneer en wat het doet staat in leven/leven.json; een nieuwe regel daar is genoeg (uitleg: leven/LEESMIJ.md). Hier staan de stappen en de keuze.
##
##   var l := Leven.leg(wereld)            legt het over een plek; leest uit wereld.gegevens: "jaargetijde", "weer" en "leven" (false = niets, of een
##                                         rijtje regels dat meteen speelt)
##   l.zet_weer("regen", 6.0)              zie weer.gd            l.speel("mus_pikt")      nu, ook als hij niet aan de beurt is
##   if l.tik(px, doel): return            true = een beestje is aangetikt en deed iets liefs. `doel` = wat er verder onder de vinger ligt (wereld._wat)
##   Leven.gezien("hoed_waait")            hoe vaak het kind dit zag: echt in beeld, niet alleen begonnen (Staat.boek["leven"])
##
## Rustig: hoogstens MEEST tegelijk, waarvan een dat stilzit ("rustig": slak, kat achter een raam), aan de rand, nooit voor of achter een dier, een
## voorwerp of een pijl. Ligt er een blad (gesprek, voorlezen) of praat er iemand, dan staat alles stil, gaat weg wat voor een dier langs vliegt en begint
## er niets nieuws. Staat er nog een zin in het onderpaneel, dan zegt niemand hier iets. Geluid maakt een beestje alleen als het kind het aantikt
## ("geluid" in leven.json), tot iemand het rustig vindt klinken. Een voorwerp, dier, pijl of ding van het verhaal gaat bij een tik altijd voor.
##
## Een regel speelt zijn stappen een voor een af: [naam, wat erbij hoort ...]. Zie _stap(). Elk wezen is een Sprite2D op diepte tussen de dingen; de
## eigen dieren (wie: speler of maatje) doen hun stappen met hun eigen houdingen en worden meteen losgelaten als het kind iets anders wil.

const Dier := preload("res://schermen/wereld/dier.gd")
const Hemel := preload("res://schermen/wereld/hemel.gd")
const REGELS := "res://leven/leven.json"
const GROND := "res://beeld/leven_grond.json"
const MEEST := 2                   ## tegelijk
const EERST := [2.5, 6.0]          ## s na het binnenkomen
const RUST := [6.0, 15.0]          ## s tussen twee
const RAND := 74.0                 ## kunstpixels van de zijkant: daarbinnen is "aan de rand"
const VRIJ := 40.0                 ## zo ver van een dier begint er iets
const TIK := 30.0                  ## kleinste tikvlak
const DB := -8.0                   ## zachter dan wat het kind zelf doet
const ZACHT := 0.3                 ## s om te verdwijnen
const LETTERS := {"gras": "g", "bloemen": "b", "pad": "p", "modder": "m", "akker": "a", "zand": "z", "nat zand": "n", "water": "w", "ijs": "i",
	"sneeuw": "s", "steen": "t", "hout": "h", "kleed": "k", "rails": "r"}
## Kans op iets zeldzaams op een plek: zoveel keer het aantal bezoeken sinds het vorige. De helft van de kinderen ziet het binnen 45 bezoeken (een of twee
## afleveringen). Het begint als het kind even stilstaat; loopt het door, dan komt het op de volgende plek.
const ZELDZAAM := 0.0007
const KIJKT := 3.0                 ## s stil voor iets zeldzaams begint, en zo lang moet iets te zien zijn voor het "gezien" is
const PIJL := 30.0                 ## zo ver van een pijl
const VOORUIT := 58.0              ## zo ver kijkt een loper vooruit of er iemand staat
## Waar Komma zit op de rug van je dier (van voren, naar rechts gekeken), en welk stuk daarvan (zijn kop) er weer voor komt: van [x, y] tot rechtsonder.
const RUG := {"hond": [-10, -19, -7, -34], "poes": [-11, -19, -1, -44], "konijn": [-13, -18, -2, -52], "vos": [-11, -20, -5, -44], "gans": [-13, -17, -1, -54]}
const AFDRUK := {"hond": "poot", "poes": "poot", "vos": "poot", "konijn": "konijn", "gans": "zwempoot", "muis": "muis", "kangoeroe": "kangoeroe", "vogel": "vogel", "uil": "vogel", "pinguin": "zwempoot"}

static var _data := {}
static var _grond_alles := {}
## Van wie geen anker in zijn vel heeft (of een oud): gemeten op de plaat van voren.
static var _bekken := {"hond": Vector2(17, -12), "poes": Vector2(16, -13), "konijn": Vector2(16, -13), "vos": Vector2(17, -9), "gans": Vector2(12, -32), "kangoeroe": Vector2(11, -28), "muis": Vector2(4, -14)}
static var _plassen := {}          ## plek -> waar daar plassen liggen
static var mist: Array[String] = []      ## gevraagde geluiden die er nog niet zijn

## Een beestje dat bezig is, of een eigen dier dat iets voor zichzelf doet.
class Wezen:
	var regel := {}
	var soort := {}
	var dier: Node2D               ## speler of maatje; null = een eigen plaatje
	var s: Sprite2D
	var schaduw: Sprite2D
	var hemel: Node2D
	var erbij: Array[Dictionary] = []      ## wie erachteraan loopt: {s, schaduw, soort, af}
	var p := Vector2.ZERO          ## voetpunt in kunstpixels
	var lucht := Vector2.ZERO      ## zo ver hangt het van zijn voetpunt
	var kijkt := 0                 ## 0 rechts, 3 links
	var houding := ""
	var rij: Array = []
	var nu: Array = []
	var t := -1.0
	var duur := 0.0
	var van := Vector2.ZERO
	var naar := Vector2.ZERO
	var v := Vector2.ZERO
	var klok := 0.0
	var geschrokken := false
	var duldt := 0.0               ## s dat er iemand in de weg of bovenop staat
	var z := -1                    ## vaste z_index; -1 = naar zijn voetpunt
	var half := 10.0               ## halve breedte en hoogte van zijn plaat
	var hoog := 16.0
	var pad := PackedVector2Array()        ## waar het liep, een punt per pixel, het nieuwste voorop: daar loopt `erbij` achteraan
	var baan := 0.0                ## de rij waar een loper heen wil
	var zoekt := 0.0               ## s tot hij weer een andere baan zoekt
	var draad: Sprite2D            ## waar een spin aan hangt
	var kop: Sprite2D              ## de kop van je dier, voor Komma langs
	var ook: Node2D                ## een tweede dier dat meedoet (je eigen dier onder Komma)
	var zien := 0.0                ## s echt in beeld
	var geteld := false
	var tikt := false              ## het doet nu wat er bij een tik hoort
	var o := 0                     ## wereld._opdracht toen het begon: wil het kind iets anders, dan laat het los
	var af := false

var wereld: Control
var plek := {}
var binnen := false
var lucht: Array = []
var stap := 2
var druip: Array = []
var weer: Weer
var _vak := 9
var _rijen: Array = []
var _punten := {}
var _jaar := "zomer"
var _bezig: Array[Wezen] = []
var _over := 3.0
var _net := {}                     ## regel -> ms dat hij het laatst was
var _stil := 0.0                   ## s dat het kind niets doet
var _opdracht := -1
var _donker := false
var _mislukt := {}                 ## regels waar net geen plaats voor was
var _bezoek := {}                  ## regels die dit bezoek al waren
var _bijzonder := false            ## vandaag komt hier iets zeldzaams, zodra het kind even stilstaat
var _paneel: Paneel
var _sneeuw: Array = []            ## waar op de winterplaat echt sneeuw ligt; leeg = die is er nu niet
var _afdrukken: Array[Dictionary] = []
var _spoor := Node2D.new()
var _spoor_t := 0.0
var _vorige := {}                  ## dier -> waar zijn laatste afdruk ligt
var _nat := {}                     ## dier -> hoeveel natte stappen nog
var _sprong := {}                  ## dier -> {t, plons}: over een plas
var _terug := {}                   ## dier -> Vector2: nog even onderweg naar de grond
var _adem_t := 1.0
var _wolkjes: Array[Dictionary] = []
var _wolk := Node2D.new()
var _r := RandomNumberGenerator.new()

static func leg(w: Control) -> Leven:
	if w.gegevens.get("leven", true) is bool and not w.gegevens.get("leven", true): return null
	var l := Leven.new()
	l.wereld = w
	l._begin()
	w._toneel.add_child(l)
	return l

static func gezien(id: String) -> int:
	return int(_boek().get("gezien", {}).get(id, 0))

## Wat er over klein leven in het boek staat; wat er niet klopt wordt vergeten.
static func _boek() -> Dictionary:
	var b = Staat.boek.get("leven")
	if not b is Dictionary or not b.get("gezien", {}) is Dictionary or not b.get("waar", {}) is Dictionary: b = {}
	return b

func _begin() -> void:
	_r.randomize()
	process_priority = 10                                # na de dieren: die zetten hun plaatje elk beeld terug
	if _data.is_empty(): _data = Platen._json(REGELS)
	if _grond_alles.is_empty(): _grond_alles = Platen._json(GROND)
	plek = wereld.plek
	binnen = bool(plek.get("binnen", false))
	_vak = int(_grond_alles.get("vak", 9))
	stap = int(_grond_alles.get("stap", 2))
	var g: Dictionary = _grond_alles.get("plekken", {}).get(plek["id"], {})
	_rijen = g.get("grond", [])
	lucht = g.get("lucht", [])
	_punten = _data.get("punten", {}).get(plek["id"], {})
	druip = _punten.get("druip", [])
	_spoor.z_index = 1
	_spoor.draw.connect(_teken_sporen)
	add_child(_spoor)
	_wolk.z_index = Dier.VOOR + 1
	_wolk.draw.connect(_teken_wolkjes)
	add_child(_wolk)
	Platen.heeft("leven", "slak/rust/0")                 # het vel nu vast lezen, achter het doek: later zou het beeld er even van haperen
	Platen._textuur("res://beeld/leven.png")
	Platen.plaat("gemeen", "deeltje/hart#0")
	weer = Weer.new(self)
	weer.werd.connect(_op_weer)
	add_child(weer)
	_donker = avond()
	_jaar = str(wereld.gegevens.get("jaargetijde", Platen.jaargetijde())).replace("binnensneeuw", "winter")
	if not _jaar in ["lente", "zomer", "herfst", "winter"]: _jaar = "zomer"
	if _jaar == "winter" and wereld._achter.texture != null and "/winter/" in wereld._achter.texture.resource_path: _sneeuw = g.get("sneeuw", [])
	zet_weer(str(wereld.gegevens.get("weer", _data.get("weer", {}).get(_jaar, ""))), 0.0)
	_over = _r.randf_range(EERST[0], EERST[1])
	if Hoofd.rust: return
	var wil = wereld.gegevens.get("leven", [])
	if wil is Array and not wil.is_empty(): for id in wil: speel.call_deferred(str(id))
	else: _leg_vast.call_deferred()
	_dobbel()
	if weer.nu() == "regen" and binnen: speel.call_deferred("speler_schudt")

func zet_weer(soort: String, in_s := 6.0) -> void:
	weer.zet(soort, in_s)

func _op_weer(nu: String, in_s: float) -> void:
	Geluid.weer(nu if not binnen else "regen_binnen" if nu == "regen" else "binnensneeuw" if Platen.jaar == "binnensneeuw" else "", in_s)

func avond() -> bool: return wereld.avond or plek["id"] in _data.get("nacht", [])

func cam() -> float: return wereld._cam

func zicht() -> float: return wereld._zicht()

func stand() -> Dictionary:
	return {"bezig": _bezig.map(func(w: Wezen) -> String: return w.regel["id"]), "weer": weer.nu(), "jaargetijde": _jaar}

# ------------------------------------------------------------------ kiezen

## Wordt er gepraat of voorgelezen? Dan is het hier stil.
func _hou_je_stil() -> bool:
	return Hoofd.nu != null and Hoofd.nu.blad() != null or Oor.bezig()

## Staat er in het onderpaneel nog een zin die het kind misschien leest, of hangt er al een ballonnetje? Dan zegt hier niemand iets.
func _mag_praten() -> bool:
	if wereld._ballon != null: return false
	if _paneel == null: for c: Node in wereld._over.get_children(): if c is Paneel: _paneel = c
	return _paneel == null or not is_instance_valid(_paneel) or _paneel._blijft      # _blijft: er staat alleen waar je bent

## Hoeveel er bezig is; wat er altijd ligt (de hoed op zijn paal) telt niet mee.
func _tel(alleen_rustig := false) -> int:
	return _bezig.filter(func(w: Wezen) -> bool: return not w.regel.get("blijft", false) and (not alleen_rustig or w.regel.get("rustig", false))).size()

## Kiest een regel die nu mag. Is er geen plaats voor, dan volgt in het volgende beeld een andere: zo hapert er niets.
func _kies() -> bool:
	var kan: Array[Dictionary] = []
	var som := 0.0
	for r: Dictionary in _data.get("regels", []):
		if r.get("zeldzaam", false) or r.get("blijft", false) or _mislukt.has(r["id"]) or r.get("rustig", false) and _tel(true) > 0: continue
		var af := Time.get_ticks_msec() - int(_net.get(r["id"], -10000000))
		if af < 40000 or r.get("eens", "") == "bezoek" and _bezoek.has(r["id"]) or not mag(r): continue
		som += float(r.get("vaak", 2))
		kan.append(r)
	if kan.is_empty(): return true
	var x := _r.randf() * som
	var i := 0
	while i < kan.size() - 1 and x > float(kan[i].get("vaak", 2)):
		x -= float(kan[i].get("vaak", 2))
		i += 1
	if _start(kan[i]): return true
	_mislukt[kan[i]["id"]] = true
	return _mislukt.size() > 5

## Komt er op dit bezoek iets waar je op school over vertelt? Zolang het kind het niet echt zag, blijft het klaarstaan voor de volgende plek.
func _dobbel() -> void:
	var b := _boek()
	b["sinds"] = int(b.get("sinds", 0)) + 1
	if _r.randf() < ZELDZAAM * b["sinds"]: b["staat_klaar"] = true
	_bijzonder = bool(b.get("staat_klaar", false))
	Staat.boek["leven"] = b

## Wat het kind nog niet zag gaat voor.
func _zeldzaam() -> bool:
	var kan: Array = _data.get("regels", []).filter(func(r: Dictionary) -> bool: return r.get("zeldzaam", false) and mag(r))
	kan.shuffle()
	kan.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return gezien(a["id"]) < gezien(c["id"]))
	return kan.any(func(r: Dictionary) -> bool: return _start(r))

## Wat hier voorgoed ligt: de hoed op zijn paal. Een latere regel gaat voor een eerdere op hetzelfde punt (het nest voor de lege hoed).
func _leg_vast() -> void:
	var bezet := {}
	var regels: Array = _data.get("regels", []).filter(func(r: Dictionary) -> bool: return r.get("blijft", false))
	regels.reverse()
	for r: Dictionary in regels:
		var punt := str(r["waar"]["punt"])
		if bezet.has(punt) or not mag(r) or not _start(r): continue
		bezet[punt] = true

## Mag deze regel nu, hier? (Of er plaats is blijkt pas bij _start.)
func mag(r: Dictionary) -> bool:
	var waar: Dictionary = r.get("waar", {})
	var w: Dictionary = r.get("wanneer", {})
	if waar.has("plek") and not plek["id"] in waar["plek"] or plek["id"] in waar.get("niet", []): return false
	if waar.get("dwars", false) and _bezig.any(func(q: Wezen) -> bool: return q.regel.get("waar", {}).get("dwars", false)): return false      # niet twee stoeten door elkaar
	if waar.has("gebied") and not plek.get("gebied", "") in waar["gebied"]: return false
	var ook = waar.get("binnen", "ook" if r.has("wie") else false)      # true, false of "ook"
	if ook is bool and binnen != ook: return false
	if waar.has("punt") and not _punten.has(waar["punt"]): return false
	if r.get("blijft", false) and str(_boek().get("waar", {}).get(r["id"], plek["id"])) != plek["id"]: return false      # het ligt ergens anders
	if waar.get("lucht", false) and lucht.is_empty(): return false
	if w.has("avond") and bool(w["avond"]) != avond(): return false
	if w.has("jaar") and not _jaar in w["jaar"]: return false
	var nu_ := weer.nu().replace("post", "droog")         # brieven in de lucht: daar blijft niemand voor thuis
	if w.has("weer") and not nu_ in w["weer"] and not "alle" in w["weer"]: return false
	if not w.has("weer") and not binnen and not r.has("wie") and weer.nu() in ["regen", "sneeuw"]: return false      # wie niets zegt over het weer blijft dan thuis
	if w.has("speler") and not str(wereld.gegevens.get("speler", "")).get_slice("@", 0) in w["speler"]: return false
	if _stil < float(w.get("stil", 0.0)): return false
	if w.get("wind", false) and not _waait(): return false
	var afl := str(Staat.verhaal.get("aflevering", ""))
	var nr := int(afl)                                    # "aflevering3" -> 3
	if w.has("aflevering") and not afl in w["aflevering"] or nr < int(w.get("vanaf", 0)) or nr > int(w.get("tot", 999)): return false
	for v: String in (w["vlag"] if w.get("vlag") is Array else [w["vlag"]] if w.has("vlag") else []):
		if Staat.heeft(v.trim_prefix("!")) == v.begins_with("!"): return false
	if w.has("na"):                                       # een grapje dat doorgroeit: pas als het kind het vorige zag, en dan ergens anders (of juist daar)
		if gezien(w["na"]) == 0 or (str(_boek().get("waar", {}).get(w["na"], "")) == plek["id"]) != bool(waar.get("daar", false)): return false
	if r.get("eens", "") == "altijd" and gezien(r["id"]) > 0: return false
	if _bezig.any(func(q: Wezen) -> bool: return q.regel["id"] == r["id"] or r.has("wie") and q.dier != null and q.dier == wereld.dier(r["wie"])): return false
	if r.has("wie") and r["doet"].any(func(st: Array) -> bool: return st[0] == "zeg") and not _mag_praten(): return false
	if r.get("samen", false) and not (_vrij_dier(wereld.dier("speler")) and RUG.has(wereld.dier("speler").soort)): return false
	return not r.has("wie") or _vrij_dier(wereld.dier(r["wie"]))

func _waait() -> bool:
	if Verhaal.nu != null and Verhaal.nu.afl != null and Verhaal.nu.afl.formaat() > 1: return Verhaal.nu.afl.waait(plek["id"])
	var stil: Dictionary = _data.get("windstil", {})
	var afl := str(Staat.verhaal.get("aflevering", ""))
	return not stil.has(afl) or Staat.heeft(stil[afl])

## Speel een regel nu. false = er is geen plaats voor.
func speel(id: String, p := Vector2.INF) -> bool:
	for r: Dictionary in _data.get("regels", []): if r["id"] == id: return _start(r, p)
	push_warning("leven: regel '%s' staat niet in leven.json" % id)
	return false

func _start(r: Dictionary, p := Vector2.INF) -> bool:
	var w := Wezen.new()
	w.regel = r
	w.o = wereld._opdracht
	if r.has("wie"):
		w.dier = wereld.dier(r["wie"])
		if not _vrij_dier(w.dier): return false
	else:
		w.soort = _data["soorten"].get(r["soort"] if r["soort"] is String else r["soort"][_r.randi() % r["soort"].size()], {}).duplicate()
		if w.soort.is_empty():
			push_warning("leven: soort '%s' staat niet in leven.json" % r["soort"])
			return false
		w.kijkt = 0 if _r.randf() < 0.5 else 3
		var q := _eerste_plaat(w.soort)
		if q != null:
			w.half = q.maat().x * 0.5
			w.hoog = -q.schuif.y
		if p != Vector2.INF: w.p = p
		elif not _zoek_plaats(w): return false
		_kleed_aan(w)
	w.rij = r["doet"].duplicate()
	w.baan = w.p.y
	for i in int(_staart(w)) + 8: w.pad.append(w.p - Vector2(i * (1.0 if w.kijkt == 0 else -1.0), 0.0))
	if r.get("samen", false): w.ook = wereld.dier("speler")
	_bezig.append(w)
	_net[r["id"]] = Time.get_ticks_msec()
	_bezoek[r["id"]] = true
	return true

## Het kind zag het: opschrijven, en waar.
func _schrijf(w: Wezen) -> void:
	w.geteld = true
	var id: String = w.regel["id"]
	var b := _boek()
	b.get_or_add("gezien", {})[id] = gezien(id) + 1
	b.get_or_add("waar", {})[id] = plek["id"]
	if w.regel.get("zeldzaam", false):
		b["sinds"] = 0
		b["staat_klaar"] = false
	Staat.boek["leven"] = b
	if w.regel.get("zeldzaam", false) or w.regel.has("eens") or w.regel.get("blijft", false): Staat.boek = Staat.boek      # de rest wordt vanzelf een keer bewaard

## Is het nu echt te zien: in beeld, niet doorzichtig, en niet achter een dak?
func _te_zien(w: Wezen) -> bool:
	if w.dier != null: return true
	var p := w.p + w.lucht
	if p.x < cam() + 4.0 or p.x > cam() + zicht() - 4.0 or p.y < 0.0 or p.y - w.hoog * 0.5 > wereld.HOOG or _dek(w) < 0.6: return false
	return w.hemel == null or float(lucht[clampi(int(p.x) / stap, 0, lucht.size() - 1)]) > p.y

func _kleed_aan(w: Wezen) -> void:
	if w.soort.get("hemel", false):
		w.hemel = Hemel.new(lucht, stap)
		add_child(w.hemel)
		if avond() and not w.soort.get("licht", false): w.hemel.modulate = Color(0.62, 0.62, 0.86)
		if w.soort.has("op"): w.hemel.modulate.a = 0.0
		return
	var paar := _plaatje(w.soort)
	w.s = paar[0]
	w.schaduw = paar[1]
	for q: Array in w.regel.get("erbij", []):
		var d := {"soort": _data["soorten"][q[0]], "af": float(q[1])}
		paar = _plaatje(d["soort"])
		d["s"] = paar[0]
		d["schaduw"] = paar[1]
		w.erbij.append(d)

func _plaatje(soort: Dictionary) -> Array[Sprite2D]:
	var uit: Array[Sprite2D] = []
	for i in 2:
		var s := Sprite2D.new()
		s.centered = false
		uit.append(s)
	var q := Platen.plaat("leven", "schaduw#%d" % int(soort.get("schaduw", 0))) if int(soort.get("schaduw", 0)) >= 0 else null
	uit[1].z_index = 1
	if q != null:
		uit[1].texture = q.tex
		uit[1].offset = q.schuif
	uit[0].material = wereld._materiaal_dier if not soort.get("licht", false) else null
	for i in [1, 0]:
		uit[i].visible = false
		add_child(uit[i])
	return uit

# ------------------------------------------------------------------ waar

## De letter van de ondergrond op deze kunstpixel; "." = een muur, buiten beeld of van alles wat.
func grond(p: Vector2) -> String:
	var y := int(p.y) / _vak
	var x := int(p.x) / _vak
	if p.x < 0.0 or p.y < 0.0 or y >= _rijen.size() or x >= _rijen[y].length(): return "."
	return _rijen[y][x]

## De soorten ondergrond van een regel, als letters. In de winter ligt overal sneeuw op.
func _op(r: Dictionary) -> String:
	var uit := ""
	for n: String in r.get("waar", {}).get("grond", ["gras", "pad"]): uit += LETTERS.get(n, "")
	if _jaar == "winter" and "s" in uit: uit += "gbpmazt"
	return uit

## Is dit stuk beeld vrij: geen dier, ander beestje, voorwerp, ding van het verhaal of pijl, en hangt er niets voor? (Waar een ding staat is de letter al een punt.)
func _open(vlak: Rect2, diep: float, zelf: Wezen = null) -> bool:
	for n: Node2D in wereld._dieren.values(): if vlak.grow(5.0).intersects(n.vlak()): return false
	for q: Wezen in _bezig: if q.dier == null and q.hemel == null and q != zelf and vlak.grow(4.0).intersects(_vlak_van(q)): return false
	for v: Dictionary in wereld._ligt.values(): if vlak.grow(10.0).intersects(wereld._vlak_ligt(v)): return false
	for id: String in wereld._tikbaar() + wereld.gegevens.get("ongelezen", []): if vlak.grow(3.0).intersects(wereld._vlak_ding(id)): return false
	for s: Sprite2D in wereld._pijlen.values():
		var p: Vector2 = s.get_meta("px")
		if p.distance_to(p.clamp(vlak.position, vlak.end)) < PIJL: return false
	var z := Dier.laag(diep - float(plek["oorsprong"][1]))
	for d: Dictionary in wereld._dingen.values():
		var s: Sprite2D = d["s"]
		if s.z_index > z and s.visible and s.texture != null and Rect2(d["px"] + s.offset, s.texture.get_size()).intersects(vlak): return false
	return true

## Grond van deze soort, of achter een los ding langs; niet door een ding heen.
func _begaanbaar(p: Vector2, op: String) -> bool:
	var l := grond(p)
	return l in op or l == "," and not _in_blok(p)

func _in_blok(p: Vector2) -> bool:
	var v := Platen.van_plek(plek, p)
	return plek.get("blok", []).any(func(b: Array) -> bool: return v.x > b[0] - 2.0 and v.y > b[1] - 2.0 and v.x < b[2] + 2.0 and v.y < b[3] + 2.0)

func _vlak_van(w: Wezen) -> Rect2:
	return Rect2(w.p + w.lucht - Vector2(w.half, w.hoog), Vector2(w.half * 2.0, w.hoog + 2.0))

## Mag een beestje de tik krijgen die anders hierheen ging? Ja bij niets, een klikgrapje of een uitgang (niet op de pijl).
func _wijkt(doel: String, px: Vector2) -> bool:
	var soort := doel.get_slice(":", 0)
	var id := doel.substr(soort.length() + 1)
	match soort:
		"": return true
		"ding": return not id in wereld._tikbaar() and not id in wereld.gegevens.get("ongelezen", [])
		"uitgang": return not wereld._pijlen.has(id) or px.distance_to(wereld._pijlen[id].get_meta("px")) > 22.0
	return false

## Een goede plaats om te gaan zitten: niet in een uitgang, en niet voor iets waar je op wilt tikken. Duurder dan de rest, dus pas als al het andere goed is.
func _tikvrij(p: Vector2) -> bool:
	var doel: String = wereld._wat(wereld._naar_scherm(Rect2(p, Vector2.ZERO)).position)
	return doel == "" or doel.begins_with("ding:") and _wijkt(doel, p) and not wereld._vlak_ding(doel.substr(5), false).grow(3.0).has_point(p)

func _zoek_plaats(w: Wezen) -> bool:
	var waar: Dictionary = w.regel.get("waar", {})
	var links := cam()
	var rechts := cam() + zicht()
	if waar.has("punt"):
		var kan: Array = _punten[waar["punt"]].filter(func(q: Array) -> bool: return q[0] > links + 4.0 and q[0] < rechts - 4.0)
		if w.regel.get("blijft", false): kan = _punten[waar["punt"]].slice(0, 1)
		else: kan = kan.filter(func(q: Array) -> bool: return not _bezig.any(func(a: Wezen) -> bool: return a.dier == null and a.p == Vector2(q[0], q[1])))
		if kan.is_empty(): return false
		var q: Array = kan[_r.randi() % kan.size()]
		w.p = Vector2(q[0], q[1])
		if q.size() > 2 and q[2] is String: w.soort["plaat"] = "%s~%s%s" % [w.soort["plaat"].get_slice("@", 0), q[2], w.soort["plaat"].trim_prefix(w.soort["plaat"].get_slice("@", 0))]
		elif q.size() > 2: w.lucht.y = -float(q[2])            # begint zoveel hoger: sneeuw op een tak
		w.z = 1
		for d: Dictionary in wereld._dingen.values():      # het punt hoort bij wat daar staat
			var s: Sprite2D = d["s"]
			if not d["g"].get("ver", false) and s.texture != null and Rect2(d["px"] + s.offset, s.texture.get_size()).grow(3.0).has_point(w.p): w.z = maxi(w.z, s.z_index + 1)
		return true
	if waar.get("lucht", false): return _zoek_lucht(w, waar)
	var op := _op(w.regel)
	if waar.get("dwars", false): return _zoek_baan(w, op)
	if waar.get("over", false):                           # waait van opzij het beeld in, over alles heen
		w.p = Vector2(links - 14.0 if w.kijkt == 0 else rechts + 14.0, _r.randf_range(150.0, 330.0))
		return true
	var hoogte: Array = waar.get("hoogte", [0, 352])
	var rand := w.half + 5.0
	var staart := _staart(w)                             # wie erachteraan komt moet ook in beeld passen
	var vrij := float(waar.get("vrij", VRIJ))
	var keer := 0
	for i in 90:
		var p := Vector2(_r.randf_range(links + rand + (staart if w.kijkt == 0 else 0.0), rechts - rand - (staart if w.kijkt == 3 else 0.0)), _r.randf_range(maxf(60.0, hoogte[0]), hoogte[1])).round()
		if waar.get("rand", true) and p.x > links + RAND and p.x < rechts - RAND and p.y < 318.0: continue
		if not grond(p) in op or not grond(p + Vector2(w.half * 0.7, 0)) in op or not grond(p - Vector2(w.half * 0.7, 0)) in op or _in_blok(p): continue
		if wereld._dieren.values().any(func(n: Node2D) -> bool: return absf(n.voet().x - p.x) < vrij and absf(n.voet().y - p.y) < vrij * 0.8): continue
		var vlak := Rect2(p - Vector2(w.half + (staart if w.kijkt == 0 else 0.0), w.hoog), Vector2(w.half * 2.0 + staart, w.hoog + 2.0))
		if not _open(vlak, p.y): continue
		if not _tikvrij(p - Vector2(0, w.hoog * 0.5)):
			keer += 1
			if keer > 3: return false
			continue
		w.p = p
		return true
	return false

## Iets in de lucht: wat traag is begint waar je het meteen ziet, in een stuk lucht waar het in past; de rest komt van opzij.
func _zoek_lucht(w: Wezen, waar: Dictionary) -> bool:
	var hoog: Array = waar.get("hoogte", [18, 60])
	w.p = Vector2(cam() - 40.0 if w.kijkt == 0 else cam() + zicht() + 40.0, _r.randf_range(hoog[0], hoog[1]))
	if waar.get("onder", false): w.p = Vector2(_r.randf_range(cam() + 60.0, cam() + zicht() - 60.0), float(lucht.max()) + 30.0)
	if not waar.get("midden", false) or waar.get("onder", false): return true
	for i in 30:
		var x := _r.randf_range(cam() + w.half + 4.0, cam() + zicht() - w.half - 4.0)
		var goed := true
		var ri := 1.0 if x < cam() + zicht() * 0.5 else -1.0          # naar het midden toe
		var ver: float = waar.get("baan", 0.0) * ri                    # zover moet er ook lucht zijn
		for q in range(int(minf(x, x + ver) - w.half), int(maxf(x, x + ver) + w.half), stap * 2): goed = goed and float(lucht[clampi(q / stap, 0, lucht.size() - 1)]) > w.p.y + 6.0
		if not goed: continue
		w.p.x = roundf(x)
		w.kijkt = 0 if (ri > 0.0) != waar.has("baan") else 3           # wie een baan trekt (de ster) valt achteruit
		return true
	return false

## Een rij waarover je van de ene kant van het beeld naar de andere kunt lopen, een heel dier boven of onder wie er staat; achter losse dingen langs mag.
## Is die er niet, dan een waar pas verderop iemand staat: daar loopt het dan omheen (zie _loop).
func _zoek_baan(w: Wezen, op: String) -> bool:
	var rijen := range(18, _rijen.size() - 1)
	var rand := cam() if w.kijkt == 0 else cam() + zicht()
	var anders := INF
	var x0 := int(cam()) / _vak
	var x1 := mini(_rijen[0].length() if not _rijen.is_empty() else 0, int(cam() + zicht()) / _vak)
	for keer in rijen.size():
		var y: int = rijen.pop_at(_r.randi() % rijen.size())
		var mis := 0
		var dicht := 0
		for x in range(x0, x1):
			if _rijen[y][x] == ",":
				dicht += 1
				if _in_blok(Vector2((x + 0.5) * _vak, y * _vak + 5.0)): mis += 3      # daar staat een huis: erlangs kan, erdoorheen niet
			elif not _rijen[y][x] in op: mis += 1
		if mis > 2 or dicht > (x1 - x0) / 2: continue
		var h := y * _vak + 5.0
		var staan: Array = wereld._dieren.values().filter(func(n: Node2D) -> bool: return _in_de_weg(w, n, h))
		w.p = Vector2(rand + (-16.0 if w.kijkt == 0 else 16.0), h)
		if staan.is_empty(): return true
		if staan.all(func(n: Node2D) -> bool: return absf(n.voet().x - rand) > 110.0): anders = h
	w.p.y = anders
	return anders != INF

## Zou iemand die op rij `y` loopt over dit dier heen of erachter langs gaan?
func _in_de_weg(w: Wezen, n: Node2D, y: float) -> bool:
	var v: Rect2 = n.vlak()
	return y > v.position.y + 5.0 and y - w.hoog < v.end.y - 4.0

## Voor de spatten van de regen: een punt op deze grond, met zijn letter; [] = deze keer niet.
func kies_grond(op: String) -> Array:
	var p := Vector2(cam() + _r.randf() * zicht(), _r.randf_range(80.0, 356.0))
	var l := grond(p)
	return [p, l] if l in op else []

## Twee of drie vaste plekken voor een plas: op pad of steen als dat er is, een ervan waar je langs loopt.
func kies_plassen() -> Array[Dictionary]:
	if not _plassen.has(plek["id"]): _plassen[plek["id"]] = _zoek_plassen()
	var uit: Array[Dictionary] = []
	if _jaar != "winter" and not koud(): for p: Dictionary in _plassen[plek["id"]]:      # dan ligt er sneeuw
		if vaste_plassen().all(func(q: Dictionary) -> bool: return absf(q["p"].x - p["p"].x) > 55.0 or absf(q["p"].y - p["p"].y) > 26.0): uit.append(p.duplicate())
	return uit

const PLAS := [Vector2(22, 7.4), Vector2(15, 5.2), Vector2(27, 8.6)]      ## halve maat van plas#0 tot #2

## Plassen die een aflevering zelf neerlegt (een ding met de plaat plas#<k>): die drogen niet op, en je springt er net zo goed in. {p, r}
func vaste_plassen() -> Array:
	return wereld._dingen.values().filter(func(d: Dictionary) -> bool: return str(d.get("naam", "")).begins_with("plas#") and not d.get("weg", false)) \
		.map(func(d: Dictionary) -> Dictionary: return {"p": d["px"], "r": PLAS[int(str(d["naam"]).get_slice("#", 1))]})

func _zoek_plassen() -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	if binnen: return uit
	var r := RandomNumberGenerator.new()
	r.seed = hash(plek["id"])
	for op: String in ["ptm", "ptmgz", "ptmgzh"]:
		for i in 260:
			if uit.size() >= 3: return uit
			var k: int = [2, 0, 1][uit.size()]
			var straal: Vector2 = PLAS[k]
			var p := Vector2(r.randf_range(26.0, plek["maat"][0] - 26.0), r.randf_range(150.0, 346.0)).round()
			var goed := uit.all(func(q: Dictionary) -> bool: return absf(q["p"].x - p.x) > 70.0 or absf(q["p"].y - p.y) > 60.0)
			for h: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0.6, 0.6), Vector2(-0.6, 0.6)]:
				goed = goed and grond(p + h * straal) in op
			if not goed or _in_blok(p) or _in_blok(p - Vector2(straal.x, 0)) or _in_blok(p + Vector2(straal.x, 0)): continue
			if plek.get("staan", {}).values().any(func(s: Array) -> bool: return Platen.op_plek(plek, s[0], s[1]).distance_to(p) < 30.0): continue
			uit.append({"p": p, "r": straal, "k": k})
	return uit

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if Hoofd.rust: return
	delta = minf(delta, 0.1)
	var stil := _hou_je_stil()
	weer.rustig = stil
	if _donker != avond():
		_donker = avond()
		for w: Wezen in _bezig: if w.s != null and not w.soort.get("licht", false): w.s.material = wereld._materiaal_dier
	if wereld._opdracht != _opdracht or stil or wereld._dieren.has("speler") and wereld.dier("speler").loopt():
		_opdracht = wereld._opdracht
		_stil = 0.0
	else: _stil += delta
	for w: Wezen in _bezig:
		if stil and w.dier == null: _wacht_even(w, delta)
		else: _doe(w, delta)
	for i in range(_bezig.size() - 1, -1, -1): if _bezig[i].af: _ruim(_bezig[i])
	_dieren_bij_plassen(delta)
	_sporen(delta)
	_adem(delta, stil)
	if stil: return
	_over -= delta
	if wereld._ballon != null or not wereld._speelt.is_empty(): return
	if _bijzonder and _stil > KIJKT and _tel() < MEEST: _bijzonder = not _zeldzaam()
	if _over > 0.0: return
	if _tel() < MEEST and not _kies(): return
	_mislukt.clear()
	_over = _r.randf_range(RUST[0], RUST[1])

## Er wordt gepraat: stilstaan, en wie voor een dier hangt of in de lucht is verdwijnt zolang.
func _wacht_even(w: Wezen, delta: float) -> void:
	var weg: bool = w.lucht != Vector2.ZERO and w.draad == null and w.hemel == null or w.hemel == null and wereld._dieren.values().any(func(n: Node2D) -> bool: return n.vlak().grow(4.0).has_point(w.p))
	_dekking(w, move_toward(_dek(w), 0.0 if weg else 1.0, delta / float(w.soort.get("op", ZACHT))))

func _dek(w: Wezen) -> float:
	return w.hemel.modulate.a if w.hemel != null else w.s.modulate.a

func _dekking(w: Wezen, a: float) -> void:
	if _dek(w) == a: return
	if w.hemel != null: w.hemel.modulate.a = a
	else:
		w.s.modulate.a = a
		w.schaduw.modulate.a = a
	for q in w.erbij:
		q["s"].modulate.a = a
		q["schaduw"].modulate.a = a

func _doe(w: Wezen, delta: float) -> void:
	w.klok += delta
	if w.dier != null:
		if not is_instance_valid(w.dier) or not _vrij_dier(w.dier, w): return _laat_los(w)
	else:
		if _dek(w) < 1.0 and w.nu != ["weg"]: _dekking(w, move_toward(_dek(w), 1.0, delta / float(w.soort.get("op", ZACHT))))
		_schrik(w)
		_onder_iemand(w, delta)
	if not w.geteld:
		if _te_zien(w): w.zien += delta
		if w.zien >= KIJKT or w.zien >= 0.8 and w.rij.is_empty() and (w.nu.is_empty() or w.nu[0] in ["weg", "vlieg"]): _schrijf(w)
	for i in 12:
		if w.nu.is_empty():
			if w.rij.is_empty():
				if w.dier != null: _laat_los(w)
				w.af = true
				return
			w.nu = w.rij.pop_front()
			w.t = -1.0
		var begin := w.t < 0.0
		if begin: w.t = 0.0
		else: w.t += delta
		if not _stap(w, begin, 0.0 if begin else delta): break
		w.nu = []
	_zet_neer(w)
	var kijk: float = w.regel.get("kijk", 0.0)            # je eigen dier volgt het met zijn ogen
	if kijk > 0.0 and fmod(w.klok, 0.7) < delta and _stil > 0.5:
		for id: String in ["speler", "maatje"]:
			var n: Node2D = wereld.dier(id)
			if n != null and n != w.dier and _vrij_dier(n) and n.voet().distance_to(w.p + w.lucht) < kijk and absf(n.voet().x - w.p.x - w.lucht.x) > 12.0: n.kijk_naar(w.p + w.lucht)

## Staat er een dier bovenop of vlak voor een beestje dat zelf niet wegkomt, dan verdwijnt het zachtjes.
func _onder_iemand(w: Wezen, delta: float) -> void:
	if w.hemel != null or w.lucht != Vector2.ZERO or w.z >= 0 or w.regel.get("waar", {}).get("dwars", false): return
	var op: bool = wereld._dieren.values().any(func(n: Node2D) -> bool: return not n.loopt() and n.vlak().size.x > 12.0 and n.vlak().size.y > 4.0 and n.vlak().grow_individual(-6.0, -4.0, -6.0, 0.0).intersects(Rect2(w.p - Vector2(w.half * 0.5, w.hoog * 0.7), Vector2(w.half, w.hoog * 0.4)).abs()))
	w.duldt = w.duldt + delta if op else 0.0
	if w.duldt < 1.5 or w.nu == ["weg"]: return
	w.nu = []
	w.rij = [["weg"]]

## Komt er iemand te dichtbij, dan speelt "schrik" in plaats van de rest.
func _schrik(w: Wezen) -> void:
	if w.geschrokken or not w.regel.has("schrik") or w.klok < 1.2: return
	var af: float = w.regel.get("nader", 46.0)
	for n: Node2D in wereld._dieren.values():
		if not n.loopt() or absf(n.voet().x - w.p.x) > af or absf(n.voet().y - w.p.y) > af * 0.7: continue
		w.geschrokken = true
		w.kijkt = 0 if w.p.x > n.voet().x else 3
		w.rij = w.regel["schrik"].duplicate()
		w.nu = []
		return

## Is dit dier zichzelf: staat het stil, houdt het verhaal het niet vast, en wil het kind niets?
func _vrij_dier(n: Node2D, w: Wezen = null) -> bool:
	if n == null or not is_instance_valid(n) or n.loopt() or _hou_je_stil() or wereld._bezig != "": return false
	if w == null: return n.houding == "" and not _bezig.any(func(q: Wezen) -> bool: return q.dier == n or q.ook == n)
	return n.houding == w.houding and w.o == wereld._opdracht

func _laat_los(w: Wezen) -> void:
	w.af = true
	if w.dier == null or not is_instance_valid(w.dier): return
	if w.houding != "" and w.dier.houding == w.houding: w.dier.houding = ""
	if w.lucht != Vector2.ZERO: _terug[w.dier] = w.lucht
	w.lucht = Vector2.ZERO
	w.ook = null
	w.dier._schaduw.visible = true
	if not w.dier.loopt(): w.dier.z_index = Dier.laag(w.dier.voxel.x + w.dier.voxel.y)

func _ruim(w: Wezen) -> void:
	_bezig.erase(w)
	for n in [w.s, w.schaduw, w.hemel, w.draad, w.kop]: if n != null: n.queue_free()
	for q in w.erbij:
		q["s"].queue_free()
		q["schaduw"].queue_free()
	_over = maxf(_over, _r.randf_range(RUST[0], RUST[1]) * 0.6)

# ------------------------------------------------------------------ de stappen

func _getal(x: Variant) -> float:
	return _r.randf_range(x[0], x[1]) if x is Array else float(x)

func _arg(w: Wezen, i: int, anders: Variant) -> Variant:
	return w.nu[i] if w.nu.size() > i else anders

## Een stap van een regel; true = klaar. `begin` is de eerste keer. De namen en wat erbij hoort staan uitgelegd in leven/LEESMIJ.md.
func _stap(w: Wezen, begin: bool, delta: float) -> bool:
	match str(w.nu[0]):
		"beeld":                                             # [houding, s]
			if begin:
				_houding(w, w.nu[1])
				w.duur = _getal(_arg(w, 2, 0.5))
			return w.t >= w.duur
		"lus":                                               # [[houdingen], ms, s]
			if begin: w.duur = _getal(_arg(w, 3, 2.0))
			_houding(w, w.nu[1][int(w.t * 1000.0 / float(w.nu[2])) % w.nu[1].size()])
			return w.t >= w.duur
		"wacht":
			if begin: w.duur = _getal(w.nu[1])
			return w.t >= w.duur
		"draai":
			w.kijkt = 3 - w.kijkt
			if w.dier != null: w.dier.draai([3, 2, 1, 0][w.dier.kijkt])
		"hoog": w.lucht.y = -_getal(w.nu[1])                  # begint zoveel pixels boven de grond
		"kijk": _kijk_naar_jou(w)
		"geluid": _geluid(w, str(w.nu[1]))
		"klaar": w.tikt = false                             # komt vanzelf achter de stappen van een tik
		"deeltjes": wereld._deel.strooi(str(w.nu[1]), w.p + w.lucht - Vector2(0, 8), int(_arg(w, 2, 4)), 6.0)
		"spat": weer.spat(str(w.nu[1]), w.p + Vector2(float(_arg(w, 2, 0)), 0))
		"zeg":                                               # een ballonnetje dat het kind zelf leest
			var wie: Node2D = wereld.dier(str(_arg(w, 2, "")))
			if _mag_praten(): wereld.zeg(str(w.nu[1]), Rect2(w.p + w.lucht - Vector2(8, w.hoog + 4.0), Vector2(16, w.hoog)) if wie == null else wie.vlak().grow_individual(-8, 2, -8, 0))
		"wijs":                                              # [s]: Komma ziet het en wijst; je eigen dier kijkt mee
			for id: String in ["speler", "maatje"]:
				var n: Node2D = wereld.dier(id)
				if n == null or not _vrij_dier(n): continue
				n.draai(0 if w.p.x + w.lucht.x > n.voet().x else 3)      # van voren: dan zie je zijn arm
				n.doe("wijs" if id == "maatje" else "kijk", roundi(float(_arg(w, 1, 2.0)) * 1000.0))
		"keer":                                              # [aantal, [stappen]]
			var over: Array = []
			for i in roundi(_getal(w.nu[1])): over.append_array(w.nu[2])
			w.rij = over + w.rij
		"kies": w.rij = (w.nu[1 + _r.randi() % (w.nu.size() - 1)] as Array) + w.rij
		"kom": return _kom(w, begin)
		"loop": return _loop(w, begin, delta)
		"hup": return _hup(w, begin)
		"vlieg": return _vlieg(w, begin)
		"dwaal": return _dwaal(w, begin, delta)
		"drijf": return _drijf(w, begin, delta)
		"volg":                                              # met zijn ogen: [s]
			if begin: w.duur = _getal(w.nu[1])
			_volg_met_ogen(w)
			return w.t >= w.duur
		"zak":                                               # [px, px per s]: aan een draad omlaag, of omhoog met een min
			if begin:
				w.van = w.lucht
				_hang_draad(w)
			var weg := absf(float(w.nu[1]))
			w.lucht.y = w.van.y + signf(float(w.nu[1])) * minf(weg, w.t * float(_arg(w, 2, 14.0)))
			_houding(w, "trap" if int(w.t * 5.0) % 2 == 0 else "rust")
			return w.t * float(_arg(w, 2, 14.0)) >= weg
		"val":                                               # [beeld]: van waar het hangt naar de grond, steeds harder
			if begin:
				w.van = w.lucht
				_houding(w, str(_arg(w, 1, "rust")))
			w.lucht.y = minf(0.0, w.van.y + 190.0 * w.t * w.t)
			return w.lucht.y >= 0.0
		"weg":
			_dekking(w, maxf(0.0, _dek(w) - delta / minf(0.8, float(w.soort.get("op", ZACHT)))))
			return _dek(w) <= 0.0
		"schud":                                             # [s]: water, sneeuw of een blaadje van je af
			w.lucht.x = roundf(sin(w.t * 62.0) * 1.7)
			if begin: wereld._deel.strooi(str(_arg(w, 2, "druppel")), w.p - Vector2(0, 26), 7, 14.0)
			if w.t < float(w.nu[1]): return false
			w.lucht.x = 0.0
		"spring":                                            # [hoog, ms]
			w.lucht.y = -4.0 * float(w.nu[1]) * minf(1.0, w.t * 1000.0 / float(_arg(w, 2, 240))) * (1.0 - minf(1.0, w.t * 1000.0 / float(_arg(w, 2, 240))))
			return w.t * 1000.0 >= float(_arg(w, 2, 240))
		"dut":                                               # [s]: slapen, met belletjes
			if begin: w.duur = _getal(w.nu[1])
			_houding(w, "slaapt" + "AB"[int(w.t / 0.9) % 2])
			if fmod(w.t, 1.5) < delta: belletje(w.dier)
			return w.t >= w.duur
		"klim": return _klim(w, begin)
		"valt": return _valt(w, begin, delta)
		_: push_warning("leven: stap '%s' ken ik niet (regel %s)" % [w.nu[0], w.regel["id"]])
	return true

## De plaat waaraan je ziet hoe groot het is.
func _eerste_plaat(soort: Dictionary) -> Platen.Plaat:
	for h: String in [soort.get("rust", "rust")] + soort.get("loop", []) + soort.get("vlieg", ["vliegA"]):
		if Platen.heeft("leven", ("%s#%s" if soort.get("ding", false) else "%s/%s/0") % [soort["plaat"], h]): return _plaat(soort, h, 0)
	return null

func _hang_draad(w: Wezen) -> void:
	if w.draad != null: return
	var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.97, 0.95, 0.99, 0.6))
	w.draad = Sprite2D.new()
	w.draad.texture = ImageTexture.create_from_image(img)
	w.draad.centered = false
	w.draad.position = w.p
	w.draad.z_index = maxi(1, w.z)
	add_child(w.draad)

func _houding(w: Wezen, h: String) -> void:
	if w.houding == h: return
	w.houding = h
	if w.dier != null: w.dier.houding = h

func _plaat(soort: Dictionary, h: String, kijkt: int) -> Platen.Plaat:
	var naam := "%s#%s" % [soort["plaat"], h] if soort.get("ding", false) else "%s/%s/%d" % [soort["plaat"], h, kijkt]
	return Platen.plaat("leven", naam)

func _zet_neer(w: Wezen) -> void:
	if w.dier != null:
		w.p = w.dier.voet()
		w.dier.lijf().position += w.lucht
		if w.kop != null: _kop_ervoor(w)
		return
	if w.draad != null: w.draad.scale = Vector2(1.0, maxf(0.0, w.lucht.y - w.hoog + 1.0))
	if w.houding == "": return
	var q := _plaat(w.soort, w.houding, w.kijkt)
	if q == null: return
	if w.hemel != null:
		w.hemel.zet(q, w.p + w.lucht, bool(w.soort.get("ding", false)) and w.soort.get("spiegel", false) and w.kijkt == 3)
		return
	_zet_plaatje(w.s, w.schaduw, q, w.p, w.lucht, w.z)
	for d in w.erbij:
		if d["soort"].has("vlieg"):                       # een zwerm: elk zijn eigen rondje om de eerste
			var a: float = d["af"]
			var lus_: Array = d["soort"]["vlieg"]
			var om := Vector2(cos(w.klok * 0.33 + a) * a, sin(w.klok * 0.47 + a * 1.7) * a * 0.5)
			_zet_plaatje(d["s"], d["schaduw"], _plaat(d["soort"], lus_[int(w.klok * 1000.0 / float(d["soort"].get("vlieg_ms", 80)) + a * 0.37) % lus_.size()], 0 if sin(w.klok * 0.33 + a) < 0.0 else 3), w.p + om, w.lucht + Vector2(0, sin(w.klok * 1.1 + a) * 5.0), w.z)
			continue
		var nr := mini(roundi(d["af"]), w.pad.size() - 1)     # hij loopt precies waar de voorste liep
		var ervoor := w.pad[maxi(0, nr - 3)].x - w.pad[nr].x
		var loopt: bool = not w.nu.is_empty() and w.nu[0] == "loop" and w.v != Vector2.ZERO
		var lus: Array = d["soort"].get("loop", ["rust"])
		var ms: float = d["soort"].get("ms", 140)
		_zet_plaatje(d["s"], d["schaduw"], _plaat(d["soort"], lus[int((w.klok * 1000.0 + float(d["af"]) * 13.0) / ms) % lus.size()] if loopt else str(d["soort"].get("rust", "rust")), w.kijkt if ervoor == 0.0 else 0 if ervoor > 0.0 else 3), w.pad[nr], Vector2.ZERO, w.z)

func _zet_plaatje(s: Sprite2D, schaduw: Sprite2D, q: Platen.Plaat, p: Vector2, in_lucht: Vector2, z: int) -> void:
	s.texture = q.tex
	s.offset = q.schuif
	s.position = (p + in_lucht).round()
	s.visible = true
	s.z_index = z if z >= 0 else Dier.laag(p.y - float(plek["oorsprong"][1]))
	schaduw.visible = z < 0 and in_lucht.y > -70.0
	schaduw.position = Vector2(p.x + in_lucht.x, p.y).round()

func _kijk_naar_jou(w: Wezen) -> void:
	var l: Node2D = wereld._leider()
	if l == null: return
	if w.dier == null: w.kijkt = 0 if l.voet().x > w.p.x else 3

func _volg_met_ogen(w: Wezen) -> void:
	var l: Node2D = wereld._leider()
	var ver: float = l.voet().x - w.p.x if l != null else 0.0
	var kijk: Dictionary = w.soort.get("volgt", {"midden": "rust", "zij": "rust"})
	w.kijkt = 0 if ver > 0.0 else 3
	var knippert := fmod(w.klok, 3.7) < 0.16 and kijk.has("dicht")
	_houding(w, kijk["dicht"] if knippert else kijk["zij"] if absf(ver) > 34.0 else kijk["midden"])

## Aankomen: ["kom", "vlieg" | "loop" | "op"]
func _kom(w: Wezen, begin: bool) -> bool:
	match str(_arg(w, 1, "op")):
		"vlieg":
			if begin:
				w.van = Vector2(-150.0 if w.p.x < cam() + zicht() * 0.5 else 150.0, -w.p.y - 24.0) * Vector2(_r.randf_range(0.5, 1.0), 1.0)
				w.kijkt = 0 if w.van.x < 0.0 else 3
				w.duur = maxf(0.7, w.van.length() / 175.0)
			_klapper(w)
			var t := minf(1.0, w.t / w.duur)
			w.lucht = (w.van * pow(1.0 - t, 1.5) + Vector2(0, sin(t * PI) * 10.0)).round()
			if t < 1.0: return false
			w.lucht = Vector2.ZERO
		"loop":
			if begin:
				var links := w.p.x < cam() + zicht() * 0.5
				w.naar = w.p
				w.p.x = cam() - 18.0 if links else cam() + zicht() + 18.0
				w.kijkt = 0 if links else 3
				w.nu = ["loop", absf(w.naar.x - w.p.x)]
				w.t = -1.0
				return false
		_: if begin and w.s != null: _dekking(w, 0.0)
	return true

func _klapper(w: Wezen) -> void:
	var lus: Array = w.soort.get("vlieg", ["vliegA", "vliegB"])
	_houding(w, lus[int(w.klok * 1000.0 / float(w.soort.get("vlieg_ms", 80))) % lus.size()])

## Lopen of kruipen: ["loop", kunstpixels of [van, tot] of "uit", pixels per s]. "uit" = het beeld uit. Staat er iemand in de weg, dan loopt wie dwars gaat
## of weg wil om hem heen, over een andere rij; kan dat niet, dan keert hij om. Wie maar een stukje loopt is dan klaar, en ook als de grond ophoudt.
func _loop(w: Wezen, begin: bool, delta: float) -> bool:
	var uit: bool = w.nu[1] is String
	var stuur: bool = uit or w.regel.get("waar", {}).get("dwars", false)
	if begin:
		if uit and not _kies_kant(w):                    # aan geen van beide kanten kan het weg zonder door water of een muur te gaan
			w.nu = ["weg"]
			return false
		w.duur = 600.0 if uit else _getal(w.nu[1])
		w.van = w.p
		w.baan = w.p.y
		w.duldt = 0.0
	var ri := 1.0 if w.kijkt == 0 else -1.0
	var v := float(_arg(w, 2, w.soort.get("v", 20.0)))
	var af := _tot_iemand(w, w.p.y, ri)
	if minf(af, _tot_iemand(w, w.baan, ri)) < VOORUIT:
		if not stuur:
			w.kijkt = 3 - w.kijkt
			return true
		w.zoekt -= delta
		if w.zoekt <= 0.0:
			w.zoekt = 0.25
			ri = _zoek_andere_baan(w, ri)
			af = _tot_iemand(w, w.p.y, ri)
	var stap_ := Vector2(ri * v if af > 5.0 else 0.0, 0.0)
	if absf(w.baan - w.p.y) > 0.5: stap_.y = signf(w.baan - w.p.y) * v * (0.55 if stap_.x != 0.0 else 0.8)
	w.v = stap_
	if stap_ == Vector2.ZERO:                            # ingesloten: even wachten, en dan maar zachtjes weg
		w.duldt += delta
		_houding(w, str(w.soort.get("rust", "rust")))
		if w.duldt > 4.0: w.nu = ["weg"]
		return false
	var lus: Array = w.soort.get("loop", ["rust"])
	_houding(w, lus[int(w.klok * 1000.0 / float(w.soort.get("ms", 140))) % lus.size()])
	w.p += stap_ * delta
	if stap_.y != 0.0 and signf(w.baan - w.p.y) != signf(stap_.y): w.p.y = w.baan
	while w.pad[0].distance_to(w.p) >= 1.0: w.pad.insert(0, w.pad[0].move_toward(w.p, 1.0))
	w.pad.resize(int(_staart(w)) + 8)
	if uit: return w.p.x < cam() - 30.0 - w.half - _staart(w) or w.p.x > cam() + zicht() + 30.0 + w.half + _staart(w)
	if absf(w.p.x - w.van.x) >= w.duur: return true
	var binnen_beeld := w.p.x > cam() + w.half + 5.0 and w.p.x < cam() + zicht() - w.half - 5.0
	if stuur: return false
	if not binnen_beeld: w.kijkt = 0 if w.p.x < cam() + zicht() * 0.5 else 3
	return not binnen_beeld or not grond(w.p + Vector2(ri * 9.0, 0)) in _op(w.regel) + ".,"

## Zoveel pixels tot het eerste dier dat stilstaat op rij `y`, die kant op. Loopt het er al doorheen, dan telt dat niet: doorlopen is er het snelst uit.
## `ook_hier`: wel tellen, want daar wil het nog heen.
func _tot_iemand(w: Wezen, y: float, ri: float, ook_hier := false) -> float:
	var af := 999.0
	for n: Node2D in wereld._dieren.values():
		if not _in_de_weg(w, n, y): continue
		var r: Rect2 = n.vlak()
		var ver := (r.position.x + 5.0 - w.p.x if ri > 0.0 else w.p.x - r.end.x + 5.0) - w.half
		if ver > -4.0: af = minf(af, ver)
		elif ook_hier and absf(r.get_center().x - w.p.x) < r.size.x * 0.5 + w.half - 5.0: af = 0.0
	return af

## De dichtstbijzijnde rij waar het langs kan; is die er niet, dan omkeren, met een boogje. Geeft de nieuwe richting.
func _zoek_andere_baan(w: Wezen, ri: float) -> float:
	var op := _op(w.regel)
	for i in range(1, 11):
		for kant: float in [1.0, -1.0]:
			var y := w.p.y + i * _vak * kant
			if y > 356.0 or y < 150.0 or _tot_iemand(w, y, ri) < VOORUIT: continue
			var mis := 0
			for k in range(0, 9): if absf(w.p.x + ri * k * _vak - cam() - zicht() * 0.5) < zicht() * 0.5 and not _begaanbaar(Vector2(w.p.x + ri * k * _vak, y), op): mis += 1
			for k in range(1, i + 1):                            # en onderweg erheen geen muur en geen ander dier
				var q := Vector2(w.p.x, w.p.y + k * _vak * kant)
				if k < i and not _begaanbaar(q, op) or _tot_iemand(w, q.y, ri, true) < 4.0: mis += 2
			if mis > 1: continue
			w.baan = y
			return ri
	if _tot_iemand(w, w.p.y, -ri) < VOORUIT: return ri
	w.kijkt = 3 - w.kijkt
	w.baan = w.p.y + (10.0 if w.p.y < 336.0 and grond(w.p + Vector2(0, 10)) in op else -10.0)
	return -ri

## Naar welke kant kan het beeld uit? Liefst waar het al heen keek (wie schrikt: van je af).
func _kies_kant(w: Wezen) -> bool:
	if w.p.x < cam() or w.p.x > cam() + zicht(): return true
	for keer in 2:
		var mis := 0
		var x := w.p.x
		while x > cam() and x < cam() + zicht():
			if not _begaanbaar(Vector2(x, w.p.y), _op(w.regel)): mis += 1
			x += float(_vak) * (1.0 if w.kijkt == 0 else -1.0)
		if mis <= 2: return true
		w.kijkt = 3 - w.kijkt
	return false

func _staart(w: Wezen) -> float:
	return float(w.erbij[-1]["af"]) if not w.erbij.is_empty() else 0.0

## Een sprongetje: ["hup", px opzij of [van, tot], hoog, houding, "uit"?]. Alleen als daar grond is; anders op zijn plaats.
func _hup(w: Wezen, begin: bool) -> bool:
	if begin:
		if _r.randf() < 0.3 and not w.geschrokken: w.kijkt = 3 - w.kijkt
		w.van = w.p
		w.naar = w.p + Vector2(_getal(w.nu[1]) * (1.0 if w.kijkt == 0 else -1.0), _r.randf_range(-3.0, 3.0) if w.z < 0 else 0.0).round()
		if not w.geschrokken and (w.z >= 0 or not grond(w.naar) in _op(w.regel) or not _open(Rect2(w.naar - Vector2(w.half, w.hoog), Vector2(w.half * 2.0, w.hoog)), w.naar.y, w) or w.naar.x < cam() + w.half + 4.0 or w.naar.x > cam() + zicht() - w.half - 4.0):
			w.naar = w.p
			w.kijkt = 3 - w.kijkt
		w.duur = 0.16 + float(_arg(w, 2, 6)) * 0.012
		_houding(w, str(_arg(w, 3, w.soort.get("hup", "hup"))))
	var t := minf(1.0, w.t / w.duur)
	w.p = w.van.lerp(w.naar, t)
	w.lucht.y = -4.0 * float(_arg(w, 2, 6)) * t * (1.0 - t)
	if t < 1.0: return false
	w.lucht = Vector2.ZERO
	_houding(w, str(w.soort.get("rust", "rust")))
	return true

## Wegvliegen: ["vlieg"], schuin omhoog het beeld uit. Of een stukje verderop landen: ["vlieg", px]
func _vlieg(w: Wezen, begin: bool) -> bool:
	var weg := w.nu.size() < 2
	if begin:
		w.van = w.lucht
		w.naar = Vector2((130.0 if w.kijkt == 0 else -130.0) * _r.randf_range(0.6, 1.2), -w.p.y - 30.0) if weg else Vector2(float(w.nu[1]) * (1.0 if w.kijkt == 0 else -1.0), 0)
		w.duur = w.naar.length() / (190.0 if weg else 90.0)
		if weg and w.lucht == Vector2.ZERO: _geluid(w, str(w.soort.get("op_geluid", "")))
	_klapper(w)
	var t := minf(1.0, w.t / w.duur)
	w.lucht = (w.van.lerp(w.naar, pow(t, 1.35) if weg else t) - Vector2(0, sin(t * PI) * (0.0 if weg else 16.0))).round()
	if t < 1.0: return false
	if not weg:
		w.p += Vector2(w.lucht.x, 0)
		w.lucht = Vector2.ZERO
	return true

## Fladderen rond zijn plek: ["dwaal", s, straal, hoogte]. Vloeiend, met steeds een ander doel.
func _dwaal(w: Wezen, begin: bool, delta: float) -> bool:
	var straal: float = _arg(w, 2, 40.0)
	var hoog: float = _arg(w, 3, 22.0)
	if begin:
		w.duur = _getal(w.nu[1])
		w.van = w.p
		w.naar = w.p
	var plaats := w.p + w.lucht
	if plaats.distance_to(w.naar - Vector2(0, hoog)) < 9.0 or fmod(w.t, 2.6) < delta:
		w.naar = w.van + Vector2(_r.randf_range(-straal, straal), _r.randf_range(-straal, straal) * 0.5)
		w.naar = w.naar.clamp(Vector2(cam() + 10.0, 70.0), Vector2(cam() + zicht() - 10.0, 350.0))
	var snel: float = w.soort.get("v", 26.0)
	w.v = w.v.lerp((w.naar - Vector2(0, hoog) - plaats).normalized() * snel, 1.0 - exp(-2.2 * delta))
	w.p.x += w.v.x * delta
	w.p.y = clampf(w.p.y + w.v.y * delta * 0.6, 60.0, 356.0)
	w.lucht.y = clampf(w.lucht.y + w.v.y * delta * 0.4 + sin(w.t * float(w.soort.get("wip", 9.0))) * float(w.soort.get("deint", 9.0)) * delta, -hoog * 1.8, -4.0)
	if absf(w.v.x) > 3.0: w.kijkt = 0 if w.v.x > 0.0 else 3
	_klapper(w)
	return w.t >= w.duur

## Zweven in een rechte of golvende lijn: ["drijf", px/s opzij, px/s omlaag, golf in px, s of "uit"]. Opzij is in de richting waarin het kijkt.
func _drijf(w: Wezen, begin: bool, delta: float) -> bool:
	if begin: w.van = w.lucht
	var ri := 1.0 if w.kijkt == 0 else -1.0
	w.p.x += ri * float(w.nu[1]) * delta
	var golf := float(_arg(w, 3, 0.0))
	if w.hemel != null or w.soort.get("grond", false): w.p.y += float(w.nu[2]) * delta
	else: w.van.y += float(w.nu[2]) * delta
	w.lucht = w.van + Vector2(0, sin(w.klok * float(w.soort.get("wip", 1.6))) * golf - (golf if w.van.y > -golf else 0.0))
	_klapper(w)
	var tot: Variant = _arg(w, 4, "uit")
	if not tot is String: return w.t >= float(tot)
	var x := w.p.x + w.lucht.x
	return x < cam() - 80.0 and ri < 0.0 or x > cam() + zicht() + 80.0 and ri > 0.0 or w.p.y + w.lucht.y < -60.0

## Komma springt op je rug, kijkt rond en gaat er weer af: ["klim", s]. Hij zit achter de kop van je dier.
func _klim(w: Wezen, begin: bool) -> bool:
	var l: Node2D = wereld.dier("speler")
	if l == null or l.loopt() or l.houding != "" or not RUG.has(l.soort):       # je dier heeft iets anders te doen: eraf
		if w.kop != null: w.kop.visible = false
		if w.lucht != Vector2.ZERO: _terug[w.dier] = w.lucht
		w.lucht = Vector2.ZERO
		return true
	if begin:
		if l.kijkt in [1, 2]: l.draai(3 - l.kijkt)
		var naar: Array = RUG[l.soort]
		w.naar = l.voet() + Vector2(naar[0] * (1.0 if l.kijkt == 0 else -1.0), naar[1]) - w.dier.voet()
		w.duur = _getal(w.nu[1])
		w.dier.draai(l.kijkt)
		w.dier.z_index = l.z_index + 1
		w.dier._schaduw.visible = false
		w.kop = Sprite2D.new()
		w.kop.centered = false
		w.kop.region_enabled = true
		w.kop.z_index = l.z_index + 2
		w.kop.material = wereld._materiaal_dier
		add_child(w.kop)
		_geluid(w, "hupplof")
		l.doe("kijk", 900)
	var neer := clampf((w.t - w.duur) / 0.30, 0.0, 1.0)
	var op := minf(1.0, w.t / 0.34)
	w.lucht = (w.naar * op * (1.0 - neer) - Vector2(0, sin((op if neer <= 0.0 else neer) * PI) * 15.0)).round()
	_houding(w, "blij" if op < 1.0 else ("kijk" if fmod(w.t, 4.0) > 2.9 else "zit"))
	w.kop.visible = op >= 0.6 and neer < 0.5
	if neer < 1.0: return false
	w.kop.queue_free()
	w.kop = null
	w.lucht = Vector2.ZERO
	w.dier._schaduw.visible = true
	w.dier.z_index = Dier.laag(w.dier.voxel.x + w.dier.voxel.y)
	return true

## De kop van je dier nog een keer, over Komma heen: hetzelfde stuk van dezelfde plaat, dus ook als hij knippert of een hoed draagt.
func _kop_ervoor(w: Wezen) -> void:
	var l: Node2D = wereld.dier("speler")
	var van: Sprite2D = l.lijf()
	var q := van.texture as AtlasTexture
	if q == null: return
	var m := q.region.size
	var af := maxf(0.0, float(RUG[l.soort][2]) - van.offset.x) if l.kijkt == 0 else 0.0
	var breed := m.x - af if l.kijkt == 0 else minf(m.x, 1.0 - float(RUG[l.soort][2]) - van.offset.x)
	w.kop.texture = q.atlas
	w.kop.region_rect = Rect2(q.region.position + Vector2(af, 0.0), Vector2(breed, m.y))
	w.kop.position = l.position + van.position
	w.kop.offset = van.offset + Vector2(af, 0.0)

## Er dwarrelt iets op zijn kop: ["valt", "vlok" | "herfstblad" | "pluis", "bek" | "kop", s dat het blijft liggen]
func _valt(w: Wezen, begin: bool, _delta: float) -> bool:
	if begin:
		var s := Sprite2D.new()
		var q := Platen.plaat("leven", str(w.nu[1]) + "#0")
		s.centered = false
		s.texture = q.tex
		s.offset = q.schuif
		s.z_index = Dier.VOOR + 1
		add_child(s)
		w.s = s
		w.duur = 2.4
		w.houding = ""
	if w.s == null: return true
	var r: Rect2 = w.dier.vlak()
	var doel: Vector2 = w.dier.voet() + bek(w.dier) - Vector2(0, 1) if str(_arg(w, 2, "kop")) == "bek" else Vector2(r.get_center().x + (4.0 if w.dier.kijkt in [0, 1] else -4.0), r.position.y + 5.0)
	var t := minf(1.0, w.t / w.duur)
	w.s.position = (doel + Vector2(sin(w.t * 3.2) * 9.0 * (1.0 - t), -64.0 * (1.0 - t))).round()
	if t < 1.0 or w.t < w.duur + float(_arg(w, 3, 0.7)): return false
	w.s.queue_free()
	w.s = null
	return true

## Waar de bek van een dier zit, in kunstpixels vanaf zijn voetpunt.
static func bek(n: Node2D) -> Vector2:
	if not _bekken.has(n.soort):
		var a: Array = Platen._json("res://beeld/dieren/%s.json" % n.soort).get("anker", {}).get(n.soort + "/rust", {}).get("bek", [[8, -14]])
		_bekken[n.soort] = Vector2(a[0][0], a[0][1])
	var v: Vector2 = _bekken[n.soort]
	return v if n.kijkt in [0, 1] else Vector2(-v.x, v.y)

## Vanzelf is het stil (zolang "geluid" in leven.json "tik" is); wie aangetikt wordt laat zich horen. w = null: iets dat het kind zelf doet.
func _geluid(w: Wezen, naam: String) -> void:
	if w != null and not w.tikt and _data.get("geluid", "tik") != "alles": return
	if naam == "" or _hou_je_stil() or Geluid.praat(): return
	if Geluid.bestaat(naam): Geluid.speel(naam, DB)
	elif not mist.has(naam): mist.append(naam)

# ------------------------------------------------------------------ aantikken

## Een tik (kunstpixels). Ligt er verder niets (doel ""), dan is er vlak naast ook goed. Ligt het beestje op een klikgrapje of in een uitgang, dan telt het
## alleen als de vinger echt op het beestje komt; een dier, een voorwerp, een pijl en wat het verhaal nodig heeft gaan altijd voor.
func tik(px: Vector2, doel := "") -> bool:
	if wereld._in_hand != "" or not _wijkt(doel, px): return false
	for i in range(_bezig.size() - 1, -1, -1):
		var w := _bezig[i]
		if w.dier != null or not w.regel.has("tik") or w.geschrokken or _dek(w) < 0.5 or w.houding == "": continue
		var r: Rect2 = w.hemel.vlak() if w.hemel != null else Rect2(w.s.position + w.s.offset, w.s.texture.get_size())
		if doel == "": r = r.grow_individual(maxf(3.0, (TIK - r.size.x) * 0.5), maxf(3.0, (TIK - r.size.y) * 0.5), maxf(3.0, (TIK - r.size.x) * 0.5), maxf(3.0, (TIK - r.size.y) * 0.5))
		else: r = r.grow(minf(2.0, r.size.x * -0.08 + 2.0))
		if not r.has_point(px): continue
		wereld._deel.strooi("hart", w.p + w.lucht - Vector2(0, 12), 1 if w.tikt else 3, 7.0)
		if w.tikt: return true                               # het is al bezig: alleen een hartje erbij
		w.tikt = true
		var rest: Array = [w.nu] if not w.nu.is_empty() and w.nu[0] in ["loop", "dwaal", "drijf", "volg", "beeld", "lus", "wacht"] else []
		if w.nu.is_empty() or not rest.is_empty():        # midden in een sprong eerst neerkomen
			w.rij = w.regel["tik"] + [["klaar"]] + rest + w.rij
			w.nu = []
		else: w.rij = w.regel["tik"] + [["klaar"]] + w.rij
		for n: Node2D in [wereld.dier("speler"), wereld.dier("maatje")]: if n != null and not n.loopt(): n.kijk_naar(w.p + w.lucht)
		return true
	return false

# ------------------------------------------------------------------ plassen, sporen, adem

## Een sprongetje over een plas, en soms met opzet erin.
func _dieren_bij_plassen(delta: float) -> void:
	for id: String in ["speler", "maatje"]:
		var n: Node2D = wereld.dier(id)
		if n == null: continue
		if _terug.has(n):                                # van je rug af: niet in een klap
			_terug[n] *= exp(-13.0 * delta)
			n.lijf().position += _terug[n].round()
			if _terug[n].length() < 1.5: _terug.erase(n)
		if not _sprong.has(n):
			if not n.loopt(): continue
			var q := weer.plas_bij(n.voet(), 1.12)
			if q.is_empty(): continue
			_sprong[n] = {"t": 0.0, "in": id == "maatje" or _r.randf() < 0.45, "wacht": false}
		var s: Dictionary = _sprong[n]
		s["t"] += delta
		var t: float = s["t"] / 0.34
		if t < 1.0: n.lijf().position.y -= roundf(4.0 * 9.0 * t * (1.0 - t))
		elif not s["wacht"]:
			s["wacht"] = true
			if s["in"] and not weer.plas_bij(n.voet()).is_empty():
				weer.spat("plonsje", n.voet())
				weer.spat("rimpel", n.voet() + Vector2(0, 1))
				_geluid(null, "plonsje")
				_nat[n] = 6
		if s["t"] > 0.5 and weer.plas_bij(n.voet(), 1.2).is_empty(): _sprong.erase(n)

func _sporen(delta: float) -> void:
	for id: String in ["speler", "maatje"]:
		var n: Node2D = wereld.dier(id)
		if n == null or not n.loopt(): continue
		var v: Vector2 = n.voxel
		if not _vorige.has(n): _vorige[n] = v
		if v.distance_to(_vorige[n]) < 12.0: continue
		_vorige[n] = v
		var k := _spoorkleur(n)
		if k.is_empty(): continue
		var naam := "spoor/%s/%d" % [AFDRUK.get(n.soort, "poot"), n.kijkt]
		if _afdrukken.size() >= 28: _afdrukken.pop_front()
		_afdrukken.append({"q": Platen.plaat("leven", naam), "p": n.voet(), "t": 0.0, "k": k[0], "s": k[1]})
		_spoor_t = 9.0
	if _afdrukken.is_empty(): return
	_spoor_t += delta
	for a in _afdrukken: a["t"] += delta
	if _spoor_t < 0.5: return                             # langzaam vervagen: twee keer per seconde tekenen is genoeg
	_spoor_t = 0.0
	_afdrukken = _afdrukken.filter(func(a: Dictionary) -> bool: return a["t"] < a["s"])
	_spoor.queue_redraw()

## [kleur, s] van een afdruk op deze grond; [] = hier zie je er geen.
func _spoorkleur(n: Node2D) -> Array:
	var l := grond(n.voet()).to_lower()
	if "%s/%s" % [Staat.verhaal.get("aflevering", ""), plek["id"]] in _data.get("geen_sporen", []): return []      # daar zijn sporen een raadsel
	if l == "s" or not _sneeuw.is_empty() and _sneeuw_op(n.voet()): return [Color("8fa8cc", 0.62), 50.0]
	if not _sneeuw.is_empty(): return []
	if l == "n": return [Color("a27c58", 0.55), 16.0]
	if l == "z": return [Color("b98f62", 0.36), 24.0]
	var nat := weer.nu() == "regen" or weer.na_regen()
	if l in "am" or l == "p" and nat: return [Color("83604f", 0.50), 30.0]
	if int(_nat.get(n, 0)) > 0 and l in "thkp":
		_nat[n] -= 1
		return [Color("6b86a8", 0.42), 9.0]
	return []

func _sneeuw_op(p: Vector2) -> bool:
	var y := int(p.y) / _vak
	var x := int(p.x) / _vak
	return y >= 0 and y < _sneeuw.size() and x >= 0 and x < _sneeuw[y].length() and _sneeuw[y][x] == "s"

func _teken_sporen() -> void:
	for a in _afdrukken:
		var k: Color = a["k"]
		k.a *= snappedf(1.0 - pow(a["t"] / a["s"], 2.0), 0.1)
		_spoor.draw_texture(a["q"].tex, a["p"] + a["q"].schuif, k)

## Hier ligt altijd sneeuw.
func koud() -> bool: return plek["id"] in _data.get("koud", [])

func _koud() -> bool: return not binnen and (_jaar == "winter" or weer.nu() == "sneeuw" or koud())

## Een belletje van wie slaapt.
func belletje(n: Node2D) -> void:
	_wolkjes.append({"n": "zzz", "p": n.voet() + Vector2(9.0 if n.kijkt in [0, 1] else -9.0, -15.0), "t": 0.0, "duur": 1.8, "v": Vector2(4.0, -11.0)})

func punt(naam: String) -> Array: return _punten.get(naam, [])

## Ademwolkjes bij wie stilstaat of loopt in de kou.
func _adem(delta: float, stil: bool) -> void:
	if not _wolkjes.is_empty():
		for a in _wolkjes: a["t"] += delta
		_wolkjes = _wolkjes.filter(func(a: Dictionary) -> bool: return a["t"] < a["duur"])
		_wolk.queue_redraw()
	if stil or not _koud(): return
	_adem_t -= delta
	if _adem_t > 0.0: return
	_adem_t = _r.randf_range(1.4, 2.4)
	var kan: Array = wereld._dieren.values().filter(func(n: Node2D) -> bool: return n.kijkt in [0, 3] and n.houding == "")
	if kan.is_empty(): return
	var n: Node2D = kan[_r.randi() % kan.size()]
	var ri := 1.0 if n.kijkt == 0 else -1.0
	_wolkjes.append({"n": "adem", "p": n.voet() + bek(n) + Vector2(6.0 * ri, 0.0), "t": 0.0, "duur": 1.1, "v": Vector2(9.0 * ri, -5.0)})

func _teken_wolkjes() -> void:
	for a in _wolkjes:
		var n := 4 if a["n"] == "adem" else 3
		var q := Platen.plaat("leven", "%s#%d" % [a["n"], mini(n - 1, int(a["t"] / a["duur"] * n))])
		_wolk.draw_texture(q.tex, (a["p"] + a["v"] * a["t"]).round() + q.schuif)
