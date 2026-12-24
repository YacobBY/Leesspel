# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## Woordstenen, de speelvorm van aflevering 6. Twee vakjes, wie en doet: leg in elk een steen, lees wat er dan ligt, en het gebeurt, op de plek waar je
## staat, tot je de zin weer uit elkaar haalt. Er is geen fout: een zin die niets oplost is een cadeau.
##   regels.gd   de stenen, de zinnen en de oplossing, zonder beeld       toneel.gd   wat er gebeurt: zeven keer wie, zes keer doet
##   la.gd       de la, de vakjes en het schuiven                         pop.gd      een plaatje dat kan buigen en veren
## De invoer (`in`) staat boven in regels.gd. Vier vormen: met `na` leren (klaar na zoveel zinnen), met `hobbel` een puzzel, met `legt` legt hij en leest
## het kind, met `letters` liggen er letters in plaats van woorden. Met `vrij` blijft het duren tot het kind op `klaar` tikt.

const Regels := preload("res://schermen/stenen/regels.gd")
const Toneel := preload("res://schermen/stenen/toneel.gd")
const La := preload("res://schermen/stenen/la.gd")

const LEESVEL := 208.0                   ## zo hoog is het vel met een zin van twee regels en de microfoon

signal _gelegd()                         ## er veranderde iets in de vakjes, of het kind is klaar

var toneel := Toneel.new()
var la := La.new()

var _la: Array[String] = []
var _geweest: Array = []
var _zin: Array = []                     ## wat er nu gebeurt
var _stopt := false
var _nr := 0                             ## hij legt: hoeveel zinnen zijn er al gelezen
var _knop := Button.new()
var _haast := false
var _opgeraapt: Array[Dictionary] = []
var _la_y := 0.0                         ## waar de la hoort te liggen; bij een hoge ballon schuift hij even omhoog

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

func _init() -> void: dekt = false

# ------------------------------------------------------------------ het toneel

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("stenen: " + e)
	add_child(toneel)
	toneel.begin(wereld, invoer)
	add_child(la)
	_knop.name = "klaar"
	_knop.text = "Klaar"
	_knop.theme_type_variation = "Zacht"
	_knop.hide()
	_knop.pressed.connect(func() -> void:
		Geluid.speel("goed")
		_stopt = true
		_gelegd.emit())
	add_child(_knop)
	_la = Regels.la(invoer)
	if invoer.has("letters"):
		la.brief = bool(invoer["letters"].get("brief", false))
		la.zet_letters(invoer["letters"]["leg"])
	elif invoer.has("legt"): la.zet_blind()
	else: la.zet(_la)
	for id: String in invoer.get("weg", []):                 # wat er nu in de la ligt, lag net nog op de grond
		var d: Dictionary = wereld.ding(id)
		if d.is_empty() or d.get("weg", false): continue
		_opgeraapt.append(d)
		d["s"].visible = false
	la.veranderd.connect(func() -> void: _gelegd.emit())
	la.getikt.connect(func() -> void: _haast = true)
	if toneel.klein: strook.wijs = func(_w: String) -> float: return size.x * 0.5      # van dichtbij staat niemand in beeld, en een portret zou op de vakjes liggen
	strook.woord.connect(_op_woord)
	_geweest = oud.get("geweest", []).duplicate(true)
	_nr = int(oud.get("nr", 0))
	pogingen = int(oud.get("pogingen", 0))
	resized.connect(_leg_uit)
	Hoofd.nu.randen_veranderd.connect(_leg_uit)
	_leg_uit()

func _exit_tree() -> void:
	for d: Dictionary in _opgeraapt: if is_instance_valid(d["s"]): d["s"].visible = not d.get("weg", false)
	if Hoofd.nu != null and Hoofd.nu.randen_veranderd.is_connected(_leg_uit): Hoofd.nu.randen_veranderd.disconnect(_leg_uit)

func gedraaid() -> void: _leg_uit()

## In het boek ligt de la op de rechterbladzij, onder de knoppen, en is er ruimte voor veel lucht om de stenen. Het vel begint onder de vakjes, net als rechtop.
func _leg_boek() -> void:
	var r := bladzij_rechts()
	la.p = (r.size.x - 16.0) / 270.0                       # vier stenen naast elkaar raken de vouw net niet
	_la_y = Hoofd.randen[1] + 76.0
	la.position = Vector2(r.position.x, _la_y)
	la.size = Vector2(r.size.x, size.y - _la_y)
	la.leg()
	strook.boek_top = _la_y + la.plank_onder()
	var k := la.knop_plek()
	_knop.position = la.position + k.position
	_knop.size = k.size
	if toneel.klein: wereld.van_dichtbij(2.0, toneel.plaats_los()[0].x)

func _leg_uit() -> void:
	if size.x < 1.0: return
	la.bodem = Hoofd.randen[3]
	if Hoofd.boek:
		_leg_boek()
		return
	la.p = clampf(size.x / 270.0, 0.5, size.y * 0.5 / 200.0)
	if ruim(): la.p = PixelVak.PX * heel(size.x / 270.0 * 0.8 / PixelVak.PX)      # op een tablet zijn de stenen groot genoeg: dan blijft er meer wereld te zien
	var hoog := la.hoogte()
	var y := minf(size.y - hoog, maxf(360.0 * size.x / 270.0 - 14.0, size.y * 0.5))          # is er ruimte onder de wereld, dan begint de la daar
	if invoer.has("letters"): y = minf(y, size.y - Hoofd.randen[3] - la.plank_onder() - LEESVEL)      # die zin loopt over twee regels: op een korte telefoon schuift de plank omhoog, anders ligt het vel over de letters
	if ruim(): y = minf(y, size.y - Hoofd.randen[3] - 196.0 - la.plank_onder())      # een ballon van twee regels met Verder eronder komt niet over de vakjes
	_la_y = y
	la.position = Vector2(0.0, y)
	la.size = Vector2(size.x, size.y - y)
	la.leg()
	strook.toneel = (y + la.plank_onder()) * 270.0 / size.x
	var k := la.knop_plek()
	_knop.position = la.position + k.position
	_knop.size = k.size
	if toneel.klein: wereld.van_dichtbij(2.0, toneel.plaats_los()[0].x)

## In het boek ligt daar de la: het maatje blijft klein in de hoek.
func kop_vrij() -> bool: return false

func bovenkant() -> float: return la.position.y if not Hoofd.boek else size.y

## Zegt iemand iets van drie regels, dan is het vel hoger dan er plaats is: de plank schuift zolang mee omhoog (en de wereld daarboven ook), zodat je blijft zien wat er ligt.
func _process(delta: float) -> void:
	super(delta)
	la.clip_contents = Hoofd.boek and not la.poot.is_empty()      # zijn arm houdt op bij de rand van de bladzij
	var wil := _la_y
	if strook.bezig() and strook.bovenkant() > size.y * 0.3: wil = minf(wil, strook.bovenkant() - la.plank_onder() + 2.0)
	if absf(la.position.y - wil) < 0.5: return
	la.position.y = wil if Hoofd.rust or absf(la.position.y - wil) < 1.5 else lerpf(la.position.y, wil, 1.0 - exp(-14.0 * delta))
	var k := la.knop_plek()
	_knop.position = la.position + k.position

## De plank van dichtbij komt midden in wat er boven de la te zien is.
func til() -> float:
	if not toneel.klein: return super()
	var f: float = wereld.maat()
	return clampf((toneel.plaats_los()[0].y - 18.0) * f - bovenkant() * 0.5, 0.0, wereld.HOOG * f - bovenkant())

## Het ding van de hobbel, de plaats waar een los plaatje valt, en jullie twee.
func laagst() -> float:
	var uit: float = toneel.plaats_los()[0].y + 14.0
	var ids: Array = invoer.get("echt", {}).values()
	if invoer.has("hobbel"): ids.append(invoer["hobbel"]["ding"])
	for e: String in ids:
		var d: Dictionary = wereld.ding(e)
		if not d.is_empty() and not d.get("weg", false): uit = maxf(uit, d["px"].y + d["schuif"].y + 16.0)
	for id: String in ["speler", "maatje"]: if wereld.dier(id) != null: uit = maxf(uit, minf(wereld.dier(id).position.y + 8.0, 342.0))
	return uit

# ------------------------------------------------------------------ het verloop

func _fase(naam: String) -> void:
	deel = naam
	la.toon(naam if naam == "leg" else "")
	_knop.visible = naam == "leg" and _mag_klaar()
	la.ruimte_rechts(_mag_klaar() and naam == "leg")
	if _knop.visible:
		var k := la.knop_plek()
		_knop.position = la.position + k.position
		_knop.size = k.size

func _mag_klaar() -> bool:
	return not invoer.has("legt") and not invoer.has("letters") and (vrij or not invoer.has("hobbel") and _geweest.size() >= int(invoer.get("na", 1)))

func speel() -> void:
	if oud.is_empty(): await _zeg(invoer.get("begin", []))
	if invoer.has("letters"): await _naam()
	elif invoer.has("legt"): await _hij_legt()
	else:
		while is_inside_tree():
			var z: Array = await _leg()
			if z.is_empty() or await _beurt(z): break
	await _zeg(invoer.get("slot", []))
	_fase("af")
	af("goed")

func toestand() -> Dictionary:
	return {"geweest": _geweest.duplicate(true), "nr": _nr, "pogingen": pogingen}

## Schuiven tot er een zin ligt. Haalt het kind er een steen uit, dan houdt op wat er gebeurde. [] = klaar.
func _leg() -> Array:
	_fase("leg")
	while true:
		if _stopt: return []
		if la.vol() and la.zin() != _zin: return la.zin()
		await _gelegd
		if _haal_weg(): toneel.herstel()
	return []

## Ligt er iets anders dan wat er gebeurt?
func _haal_weg() -> bool:
	if _zin.is_empty() or la.zin() == _zin: return false
	_zin = []
	la.vergeet_gelezen()
	return true

## Lezen, en dan gebeurt het. true = de hobbel is opgelost.
func _beurt(z: Array) -> bool:
	_fase("lees")
	var u: Dictionary = await strook.vraag([[Regels.zin_id(z), Regels.zin(z)]], {"per_woord": true})
	var goed: bool = z in Regels.goed(invoer)
	await _laat_zien(z, float(u.get("hard", 0.5)), goed)
	var nieuw := not z in _geweest
	if nieuw: _geweest.append(z)
	if goed:
		Geluid.speel("gelukt")
		await poging(true)
	elif invoer.has("hobbel") or not nieuw: await poging(false)
	else: await poging(true)
	return goed

func _laat_zien(z: Array, hard: float, goed: bool) -> void:
	_fase("toon")
	bezig = true
	_haast = false
	_zin = z.duplicate()
	while toneel.ruimt_op(): await get_tree().process_frame
	var r := Regels.regel(invoer.get("zeg", []), z, str(invoer.get("plek", "")))
	var noten := ""
	for g: Array in r.get("dan", []):
		if g[0] == "wijsje": noten = Dal.waarde("wijsje")
		elif Verhaal.nu != null: Verhaal.nu.regel_af([g])
	toneel.start(z, {"kracht": lerpf(0.85, 1.3, clampf(hard, 0.0, 1.0)), "goed": invoer.get("hobbel", {}) if goed else {}, "noten": noten})
	await toneel.gezien()
	if r.has("roep"): wereld.zeg(r["roep"][1], toneel.vlak(), r["roep"][0])      # het ding zegt zelf iets: een ballonnetje erbij, dat vanzelf weer gaat
	bezig = false
	await _zeg(r.get("zeg", []))
	la.vergeet_gelezen()

func _zeg(zinnen: Array) -> void:
	if zinnen.is_empty(): return
	var was := deel
	_fase("zeg")
	await strook.zeg(zinnen)
	deel = was

# ------------------------------------------------------------------ hij legt, jij leest

func _hij_legt() -> void:
	var rij := Regels.legt(invoer, _begin_van_de_kring())
	while _nr < rij.size():
		var z: Array = rij[_nr]
		_fase("poot")
		bezig = true
		if not _zin.is_empty():
			toneel.herstel()
			la.leeg_vakken()
			_zin = []
			await wacht(420)
		await _poot_legt(z)
		bezig = false
		await _lees_gelegd(z)
		_nr += 1
		await poging(true)
	bezig = true
	await _geeft_alles()
	bezig = false

func _begin_van_de_kring() -> int:
	var w := ""
	if Verhaal.nu != null and Verhaal.nu.afl != null: w = str(Verhaal.nu.afl.waarde(str(invoer["legt"].get("lot", "legt"))))
	return w.to_int() if w.is_valid_int() else 1

func _lees_gelegd(z: Array) -> void:
	_fase("lees")
	var u: Dictionary = await strook.vraag([[Regels.zin_id(z), Regels.zin(z)]], {"per_woord": true})
	await _laat_zien_met_lach(z, float(u.get("hard", 0.5)))

func _laat_zien_met_lach(z: Array, hard: float) -> void:
	if _nr == 0 and not invoer.get("eerste", []).is_empty():
		_doe_hij("lacht", 2600)
		var eigen: Array = invoer.get("zeg", []).duplicate()
		for i in eigen.size(): if eigen[i]["zin"] == z: eigen[i] = eigen[i].merged({"zeg": invoer["eerste"] + eigen[i].get("zeg", [])}, true)
		invoer = invoer.merged({"zeg": eigen}, true)
	await _laat_zien(z, hard, false)

func _doe_hij(naam: String, ms: int) -> void:
	var l: Dictionary = invoer.get("legt", invoer.get("letters", {}))
	var n: Node2D = wereld.wie(str(l.get("wie", "")))
	if n != null: n.doe(naam, ms)

## Zijn poot komt van rechts, voelt aan twee stenen, neemt er een mee en legt hem neer. Pas als hij loslaat zie je wat erop staat.
func _poot_legt(z: Array) -> void:
	var rust_plek := Vector2(la.size.x / la.p + 40.0, 150.0)
	la.poot = {"plaat": 0, "waar": rust_plek}
	for id: String in z:
		var wie := Regels.is_wie(id)
		var kan := la.stenen.filter(func(s: La.Steen) -> bool: return s.blind and s.wie == wie)
		var s: La.Steen = kan[(_nr * 2 + 1) % kan.size()] if not kan.is_empty() else la.stenen[0]
		var voel: La.Steen = kan[(_nr * 2 + 3) % kan.size()] if kan.size() > 1 else s
		_doe_hij("voelt", 900)
		la.poot["plaat"] = 2
		await _poot_naar(voel.nu + Vector2(10, 4), 0.42)
		voel.schok = 0.8
		Geluid.speel("steen", -12.0)
		await _poot_naar(voel.nu + Vector2(4, 2), 0.16)
		await _poot_naar(s.nu + Vector2(22, 0), 0.30)
		la.poot["plaat"] = 1
		s.vast = true
		s.nu += Vector2(0, -2)
		Geluid.speel("schuif", -8.0)
		await _poot_naar(la.vak_punt("wie" if wie else "doet") + Vector2(22, -4), 0.44, s)
		s.vast = false
		s.nu = la.vak_punt("wie" if wie else "doet")
		s.naar = s.nu
		s.t = 1.0
		s.schok = 1.0
		s.blind = false
		s.id = id
		s.tekst = Regels.woord(id)
		la.vak["wie" if wie else "doet"] = s
		la.poot["plaat"] = 0
		_doe_hij("legt", 500)
		Geluid.speel("st_leg")
		await _poot_naar(la.vak_punt("wie" if wie else "doet") + Vector2(34, -4), 0.18)
	await _poot_naar(rust_plek, 0.36)
	la.poot = {}

## `mee`: de steen die hij vasthoudt. Een tik maakt hem sneller.
func _poot_naar(waar: Vector2, s: float, mee: La.Steen = null) -> void:
	var van: Vector2 = la.poot["waar"]
	var t := 0.0
	while t < 1.0 and not Hoofd.rust and is_inside_tree():
		t = minf(1.0, t + get_process_delta_time() / s * (2.2 if _haast else 1.0))
		var q := smoothstep(0.0, 1.0, t)
		la.poot["waar"] = van.lerp(waar, q) - Vector2(0, sin(q * PI) * (10.0 if mee != null else 5.0))
		if mee != null: mee.nu = la.poot["waar"] - Vector2(22, -4)
		await get_tree().process_frame
	la.poot["waar"] = waar
	if mee != null: mee.nu = waar - Vector2(22, -4)

## Alle stenen schuiven naar het kind toe.
func _geeft_alles() -> void:
	toneel.herstel()
	la.leeg_vakken()
	_zin = []
	if Hoofd.rust: return
	await wacht(300)
	la.poot = {"plaat": 0, "waar": Vector2(la.size.x / la.p + 40.0, 120.0)}
	await _poot_naar(Vector2(la.size.x / la.p * 0.62, 110.0), 0.4)
	Geluid.speel("rommel", -4.0)
	for i in la.stenen.size():
		var s: La.Steen = la.stenen[i]
		s.blind = true
		s.ga(s.thuis + Vector2(-34.0 + sin(i * 2.7) * 16.0, 10.0 + cos(i * 1.9) * 7.0), 0.45 + 0.03 * i, 5.0)
	await _poot_naar(Vector2(la.size.x / la.p * 0.34, 118.0), 0.5)
	await _poot_naar(Vector2(la.size.x / la.p + 40.0, 130.0), 0.45)
	la.poot = {}

# ------------------------------------------------------------------ zijn naam

func _naam() -> void:
	var l: Dictionary = invoer["letters"]
	_fase("poot")
	bezig = true
	_haast = false
	var ver := Vector2(la.size.x / la.p + 40.0, 110.0)
	la.poot = {"plaat": 2, "waar": ver}
	for i in la.letters.size():
		var s: La.Steen = la.letters[i]
		la.poot["plaat"] = 2
		await _poot_naar(la.krul_punt(i) + Vector2(10, 4), 0.34 if i == 0 else 0.24)       # hij voelt aan de krul op de brief
		await _poot_naar(la.krul_punt(i) + Vector2(4, -4), 0.14)
		_doe_hij("voelt", 500)
		s.vast = true
		s.nu = la.poot["waar"] - Vector2(22, -4)
		la.poot["plaat"] = 1
		await _poot_naar(la.letter_punt(i) + Vector2(22, -4), 0.24, s)
		s.vast = false
		s.nu = la.letter_punt(i)
		s.schok = 1.0
		Geluid.speel("st_letter_%d" % (i + 1))
		la.poot["plaat"] = 0
	await _poot_naar(ver, 0.4)
	la.poot = {}
	bezig = false
	_fase("lees")
	await strook.vraag([l["zin"]], {"per_woord": true})
	bezig = true
	for i in la.letters.size():                              # van voor naar achter, als een ding
		la.letters[i].gelezen = 1.0
		la.letters[i].schok = 1.0
		Geluid.speel("st_letter_%d" % (i + 1), -4.0)
		await wacht(110)
	await wacht(450)
	bezig = false

# ------------------------------------------------------------------ hints: Komma doet het voor

func doe_voor() -> void:
	if deel != "leg":
		await super()
		return
	for _i in 3:                                             # eerst eruit wat er nog ligt, dan een voor een
		var z := zet()
		if not str(z.get("tik", "")).begins_with("steen_"): break
		var s := la.steen(str(z["tik"]).trim_prefix("steen_"))
		if s == null: break
		bezig = true
		var van := la.wijs if la.wijs != Vector2.INF else Vector2(la.size.x / la.p * 0.8, size.y)
		var t := 0.0
		while t < 1.0 and not Hoofd.rust:
			t = minf(1.0, t + get_process_delta_time() / 0.5)
			la.wijs = van.lerp(s.nu + Vector2(8, 6), smoothstep(0.0, 1.0, t))
			await get_tree().process_frame
		await wacht(140)
		bezig = false
		if s in la.vak.values(): la.pak_terug(s)
		else: la.leg_neer(s)
		await wacht(420)
	la.wijs = Vector2.INF

# ------------------------------------------------------------------ de volgende stap, uitgerekend

func _doel_nu() -> Array: return Regels.doel(invoer, _la, _geweest, vrij)

func zet() -> Dictionary:
	if deel == "lees": return {"lees": 1} if strook.leest() and strook.ronde != null and strook.ronde.fase != "af" else {}
	if deel != "leg" or la.onderweg(): return {}
	var z := _doel_nu()
	if z.is_empty(): return {"tik": "klaar"} if _knop.visible else {}
	return _stap_naar(z)

func omweg() -> Dictionary:
	if deel != "leg" or la.onderweg(): return {}
	var z := Regels.grap(invoer, _la, _geweest)
	return _stap_naar(z) if not z.is_empty() and (invoer.has("hobbel") or vrij) else {}

func _stap_naar(z: Array) -> Dictionary:
	var ligt := la.zin()
	var s := Regels.steen_naar(z, ligt[0], ligt[1])
	return {"tik": "steen_" + s} if s != "" else {}

# ------------------------------------------------------------------ elk beeld

func _op_woord(_z: int, nr: int, _gehoord: bool) -> void:
	var tekst: String = str(invoer["letters"]["zin"][1]).split(" ")[nr] if invoer.has("letters") else ""
	if invoer.has("letters") and nr < str(invoer["letters"]["zin"][1]).split(" ").size() - 1: tekst = ""
	if invoer.has("letters"): la.lees_woord(nr, tekst)
	elif nr > 0: la.lees_woord(nr - 1, tekst)          # "Kijk," ligt niet op een steen

## Wie zelf meedoet in de zin praat niet met zijn mond.
func mond(wie: String) -> Node2D:
	var n := super(wie)
	return n if n != toneel.dier() else null

func vlakken() -> Dictionary:
	var uit := super()
	for k: String in la.vlakken():
		var r: Rect2 = la.vlakken()[k]
		uit[k] = Rect2(r.position + la.position, r.size)
	return uit

## Een tik op de wereld doet ook iets: wat daar staat wipt even, en wie op de put tikt terwijl hij danst krijgt er een sprongetje bij.
func _gui_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton or not e.pressed or e.button_index != MOUSE_BUTTON_LEFT: return
	accept_event()
	if strook.zegt():
		strook.tik()
		return
	if deel == "toon": toneel.haast()
	_haast = true
	wereld.tik_zomaar(e.position, wereld.dieren().keys().filter(func(id: String) -> bool: return wereld.dier(id) == toneel.dier()))
