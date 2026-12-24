# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## DE SLAPERS, de speelvorm van aflevering 4. Wie loopt te slapen doet precies wat hij hoort. Het kind leest een kaartje voor en elke slaper in beeld voert
## het uit, letterlijk en meteen. Past het bij waar hij voor staat (of bij wat hij droomt), dan komt hij verder; past het niet, dan doet hij het ook, en houdt
## hij er iets aan over dat hij de rest van de nacht draagt. Er is geen fout.
##
## Speelt IN de wereld (`dekt` is nee): de dieren, de dingen en de staplekken zijn die van de plek. Een beurt: lezen (elk woord springt in het wolkje boven
## zijn kop), doen, een ballon, en verder. Terwijl hij het doet blijft de zin onderin staan. Tikken op een slaper mag altijd; tikken terwijl er iets
## gebeurt maakt het vlugger.
##   regels.gd    wat er mag en de kortste weg, zonder beeld          slaper.gd, kunstjes.gd    hoe een slaper beweegt en wat hij kan
##   spul.gd      zijn muts en wat hij draagt                         droom.gd, sleeptouw.gd    het wolkje, en het touw dat achter hem aan sleept
## De gegevens (`in`) staan in de tekening van aflevering 4, hoofdstuk 6. Vormen: een pad met hindernissen, `stuk` (akten: elk kaartje past, iedereen is
## wakker), `rond` (de kring houdt niet op; met `vrij` en de knop `klaar`), `hand` (hij houdt de poot van het kind vast en je loopt mee).
## `duikt` (bij een kaartje van het stuk): het maatje springt in jouw tas voor hij de laatste ballon zegt, en komt er aan het eind weer uit.
## `rondes` (bij `rond`): elke keer als hij rond is droomt hij van iets anders: [{"droom": plaat, "zeg": [Z]}, ...]. `weer`: {figuur: [Z, ...]}, wat hij zegt als het kind
## hetzelfde kaartje nog eens leest terwijl hij er niets mee kan; dan doet hij het ook groter. `weg`: wie er zolang het spel duurt even niet staat.
## `bed`: een staplek; {"uitgang": id}; {"bult": ding} (zijn eigen bed, daarna is hij alleen nog een bult); {"zakt": staplek} (in de grond), met `gat` (het ding dat er dan ligt), `tikt` (een ding waar hij eerst met
## zijn helm tegenaan tikt, van dichtbij) en `zeg` (wat er dan gezegd wordt). `kijk`: [staplek, staplek], waar jij en het maatje bij dit spel staan als dat niet `kijk` en `kijk_maatje` is.
## Staplekken: die van de hindernissen, en als ze er zijn `<staplek>_na` (de andere kant), `kijk` en `kijk_maatje` (waar het kind staat te kijken).

const Regels := preload("res://schermen/slapers/regels.gd")
const Kunstjes := preload("res://schermen/slapers/kunstjes.gd")
const Zinbord := preload("res://schermen/slapers/zinbord.gd")
const Vonken := preload("res://schermen/slapers/vonken.gd")
const LAAGST := 350.0             ## kunstpixels: lager loopt er niemand, anders ziet het kind zijn poten niet
const NAAST := 44.0                ## kunstpixels: dichter bij elkaar bedekken twee slapers elkaar
const KROON := {"olifant": 64.0, "leeuw": 52.0, "tjilp": 42.0}      ## kunstpixels: zo hoog boven zijn staplek komt de punt van een kroon bij wie op de troon zit
const HARD := 0.5                  ## vanaf hier is het hard gelezen, en dan doet hij het groot
const MET := {"dons": ["pan_maan"]}     ## wat iemand altijd bij zich heeft in deze nacht, naast `heeft`

var waar: Array = []               ## per slaper hoeveel hindernissen hij gehad heeft (regels.gd)
var draagt := {}                   ## figuur -> wat hij overhield
var beurten := 0
var gehad := {}                    ## "waar|kaartje": dat probeerde het kind hier al
var _s: Array[Kunstjes] = []
var _banen := {}                   ## hindernis -> de baan (zie kunstjes.gd)
var _bord := Zinbord.new()
var _vonken := Vonken.new()
var _klaar := Button.new()
var _aan_hand := false
var _kijkers: Array[Vector2] = []  ## waar het kind en het maatje staan, in kunstpixels
var _laag := 0.0                   ## het laagste punt van het toneel dat te zien moet blijven, in kunstpixels
var _wijst := -1                   ## het kaartje dat het maatje aanwijst
var _gast: Array[String] = []      ## wie er alleen voor dit spel is
var _tijd_was := {}
var _vegers: Array = []
var _hints: Array = []             ## de hints van het hele spel; een hindernis mag er zelf twee hebben ("hint": [vaag, precies])
var _hint_bij := ""                ## voor welke hindernis de hints nu zijn
var _weer := 0                     ## zo vaak las het kind iets dat hier al niets deed
var _ronde := 0
var _even_weg: Array[Node2D] = []
var _hoogst := -1.0                ## het stuk: de bovenkant van wie er op de troon zit, met zijn kroon; die blijft in beeld (kunstpixels)
var _in_de_tas := false            ## het maatje is van schrik in de tas gedoken ("duikt" bij een kaartje van het stuk)

func _init() -> void:
	dekt = false

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

# ------------------------------------------------------------------ opbouwen

func bouw() -> void:
	waar = (oud.get("waar", Regels.begin(invoer)) as Array).map(func(x: Variant) -> int: return int(x))
	draagt = oud.get("draagt", {}).duplicate(true)
	beurten = int(oud.get("beurten", 0))
	for k: String in oud.get("gehad", []): gehad[k] = true
	if bool(invoer.get("nacht", false)) and wereld.licht != "nacht":      # voor even
		_tijd_was = wereld.gegevens.get("tijd", {"licht": wereld.licht}).duplicate()
		wereld.zet_tijd(_tijd_was.merged({"licht": "nacht"}, true))
	mouse_filter = Control.MOUSE_FILTER_STOP
	for f: String in invoer.get("weg", []): if wereld.dier(f) != null:
		_even_weg.append(wereld.dier(f))
		wereld.dier(f).hide()
	_zet_slapers()
	for q: String in _kijk(): if wereld.staplek(q) != Vector2.INF: _kijkers.append(_s[0].px(wereld.staplek(q)))
	_meet()
	_zet_kijkers()
	add_child(_vonken)
	add_child(_bord)
	_vonken.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_klaar.name = "klaar"
	_klaar.text = "Klaar"
	_klaar.visible = vrij or Regels.rond(invoer)
	_klaar.pressed.connect(func() -> void:
		Geluid.speel("tik")
		af(""))
	strook.vel = true
	strook.woord.connect(_op_woord)
	resized.connect(_leg)
	_leg.call_deferred()

func _zet_slapers() -> void:
	var stuk := Regels.stuk(invoer)
	for i in Regels.slapers(invoer).size():
		var d: Dictionary = Regels.slapers(invoer)[i]
		var f := str(d["figuur"])
		var n: Node2D = wereld.dier(f)
		if n == null:
			n = wereld.zet_dier({"id": f, "plaat": _plaat_van(f), "staplek": _staplek(i)})
			if vrij: _gast.append(f)
		if n == null: continue
		n.halt()
		var s := Kunstjes.new(wereld, n, f, i, "" if str(d.get("droom", "")) == "" else str(d["droom"]), stuk)
		_s.append(s)
	for s in _s:                                        # pas als ze er allemaal zijn: anders wijkt de een voor waar de ander nog staat, maar zo meteen niet meer
		if stuk: break
		var i := s.nr
		var n: Node2D = s.n
		var f := s.figuur
		var d: Dictionary = Regels.slapers(invoer)[i]
		if wereld.licht == "nacht": wereld.zet_lampje(f, true)
		for q: String in MET.get(f, []) + [str(d.get("heeft", "")), str(draagt.get(f, ""))]: s.krijg(q)
		if draagt.has(f): s.neem(draagt[f]) if draagt[f] != "eend" else wereld.zet_beeld("eend", "")      # dat is dus weg van de plek
		if Regels.in_bed(invoer, waar, i):
			_leg_in_bed(s, d.get("bed"))
			continue
		var h := Regels.hinder(invoer, waar, i)
		var v := s.plek(_staplek(i))
		if v != Vector2.INF: v = _plekje(s, h)
		if v != Vector2.INF and (int(waar[i]) > 0 or n.voxel.distance_to(v) > 24.0 or v != _baan(h)["voor"]): n.zet_neer(v)      # hij was al onderweg, of er staat daar iemand
		s.thuis = v if v != Vector2.INF else n.voxel
		if d.get("bed") is Dictionary and d["bed"].has("bult"): s.bed_leeg(str(d["bed"]["bult"]), true)
		if f == "mol": s.rust = "leestA" if h == "lees" else "pootA"
		s.sta()
	for s in _s: if not stuk and "hoop" in Regels.pad(invoer, s.nr).slice(0, int(waar[s.nr])): s.hoop_leeg()
	for s in _s: s.kijk(_baan(Regels.hinder(invoer, waar, s.nr))["px"] if not stuk and not s.bed else s.voet())
	_aan_hand = bool(invoer.get("hand", false)) and int(waar[0]) > 0

## De staplek voor de hindernis waar slaper i nu voor staat.
func _staplek(i: int) -> String:
	return str(invoer.get("hinder", {}).get(Regels.hinder(invoer, waar, i), {}).get("staplek", "gast"))

func _plaat_van(f: String) -> String:
	for k: String in ["plaat", "dier"]:
		var p := str(PratendPortret.figuren.get(f, {}).get(k, ""))
		if p != "": return p
	return f

func _leg_in_bed(s: Kunstjes, bedding: Variant) -> void:
	s.bed = true
	if bedding is Dictionary:
		if bedding.has("bult"): s.bult(str(bedding["bult"]))
		s.n.hide()
		s.droom.hide()
		return
	var v := s.plek(str(bedding))
	if v != Vector2.INF: s.n.zet_neer(v)
	wereld.til_op(s.n, str(bedding))
	s.sta("slaapt")

## Waar een hindernis is, waar hij ervoor staat en waar hij erachter uitkomt. Staat er geen staplek <x>_na, dan is dat aan de overkant van het ding.
func _baan(h: String) -> Dictionary:
	if _banen.has(h): return _banen[h]
	var d: Dictionary = invoer.get("hinder", {}).get(h, {})
	var s: Kunstjes = _s[0]
	var naam := str(d.get("staplek", "gast"))
	var voor := s.plek(naam)
	if voor == Vector2.INF: voor = s.n.voxel
	var g := s.ding(str(d.get("ding", "")))
	var b := {"id": str(d.get("ding", "")).get_slice("/", 1), "voor": voor, "ding": voor, "na": voor, "px": s.px(voor) + Vector2(30, 0), "breed": 30.0}
	if not g.is_empty():
		var plat := s.voxel(_midden(g))
		b["ding"] = plat
		b["px"] = s.px(plat)
		b["breed"] = float(g["s"].texture.get_size().x) if g["s"].texture != null else 30.0
	var na := s.plek(naam + "_na")
	b["na"] = voor if g.is_empty() else na if na != Vector2.INF else _overkant(b)
	_banen[h] = b
	return b

## Waar deze slaper voor een hindernis gaat staan. Staat daar al iemand, dan ernaast: ze mogen elkaar niet bedekken.
func _plekje(s: Kunstjes, h: String) -> Vector2:
	var b := _baan(h)
	var p0: Vector2 = s.px(b["voor"])
	var bezet: Array[Vector2] = []
	for a in _s: if a != s and not a.bed and a.thuis != Vector2.INF: bezet.append(s.px(a.thuis))
	for n: Node2D in wereld.dieren().values(): if n.visible and not n.wie in ["speler", "maatje"] and not _s.any(func(a: Kunstjes) -> bool: return a.n == n): bezet.append(n.voet())
	var ruim := func(p: Vector2) -> float:
		var r := 99.0
		for q in bezet: r = minf(r, ((p - q) * Vector2(1.0, 1.1)).length())
		return r
	if ruim.call(p0) > NAAST: return b["voor"]
	var kant: Vector2 = p0 - s.px(b["ding"])
	var beste: Vector2 = b["voor"]
	var straf := INF
	var hier: Rect2 = wereld.zicht()
	for y in range(-9, 10):
		for x in range(-12, 13):
			var p := p0 + Vector2(x * 5.0, y * 5.0)
			if p.y > LAAGST or p.x < hier.position.x + 26.0 or p.x > hier.end.x - 26.0 or not wereld.vrij(s.voxel(p)): continue
			var t: float = p.distance_to(p0) + maxf(0.0, NAAST + 8.0 - ruim.call(p)) * 4.0 + wereld.bedekt(p) * 70.0 + (20.0 if (p - s.px(b["ding"])).dot(kant) < 0.0 else 0.0)
			for q in _kijkers: t += maxf(0.0, 36.0 - ((p - q) * Vector2(1.0, 1.3)).length())
			if t < straf:
				straf = t
				beste = s.voxel(p)
	return beste

## Aan de andere kant van een ding, op vrije grond en in beeld.
func _overkant(b: Dictionary) -> Vector2:
	var m: Vector2 = _s[0].px(b["ding"])
	var weg: Vector2 = m - _s[0].px(b["voor"])
	var doel := m + (weg if weg.length() > 24.0 else weg.normalized() * 24.0 if weg.length() > 2.0 else Vector2(26, 12))
	var beste: Vector2 = b["voor"]
	var straf := INF
	for y in range(-8, 9):
		for x in range(-10, 11):
			var p := (doel + Vector2(x * 5.0, y * 4.0)).round()
			if p.y > LAAGST - 4.0 or p.x < 20.0 or p.x > wereld.plek["maat"][0] - 20.0 or not wereld.vrij(_s[0].voxel(p)): continue
			var s: float = p.distance_to(doel) + maxf(0.0, 16.0 - (p - m).dot(weg.normalized())) * 3.0 + wereld.bedekt(p) * 60.0
			for q in _kijkers: s += maxf(0.0, 40.0 - ((p - q) * Vector2(1.0, 1.3)).length()) * 1.5
			if s < straf:
				straf = s
				beste = _s[0].voxel(p)
	return beste

## Het midden van een ding op de grond. Het voetpunt van iets breeds ligt niet altijd in het midden van zijn plaat.
func _midden(g: Dictionary) -> Vector2:
	var s: Sprite2D = g["s"]
	if s.texture == null: return g["px"]
	return Vector2(g["px"].x + s.offset.x + s.texture.get_size().x * 0.5, g["px"].y)

# ------------------------------------------------------------------ wat er in beeld blijft

## Hoe hoog het vel met kaartjes wordt, en hoe laag er iemand loopt: het toneel schuift een keer op en blijft dan liggen.
func _meet() -> void:
	_laag = 0.0
	var alle: Array[Vector2] = []
	for s in _s:
		if s.bed: continue
		alle.append(s.voet())
		if Regels.stuk(invoer):
			alle.append_array(_toneelstuk())
			continue
		for h: String in Regels.pad(invoer, s.nr): alle.append_array([s.px(_baan(h)["voor"]), s.px(_baan(h)["na"])])
		var bedding: Variant = Regels.slapers(invoer)[s.nr].get("bed", "")
		if bedding is Dictionary and bedding.has("bult"): bedding = bedding["bult"]
		if bedding is String and s.plek(bedding) != Vector2.INF: alle.append(s.px(s.plek(bedding)))
	if Regels.stuk(invoer):
		for a: Dictionary in invoer.get("akten", []): for d: Dictionary in a["bij"].values():
			if d.has("naar") and _s[0].plek(d["naar"]) != Vector2.INF: _hoogst = _s[0].px(_s[0].plek(d["naar"])).y - float(KROON.get(str(d.get("wie", "")), 55.0))
	for q in _kijkers: alle.append(q + Vector2(0, 2))
	if alle.is_empty(): alle.append(Vector2(135, 300))
	var links := INF
	var rechts := -INF
	for p in alle:
		_laag = maxf(_laag, p.y)
		links = minf(links, p.x)
		rechts = maxf(rechts, p.x)
	_laag = minf(_laag, LAAGST - 1.0)
	wereld.kijk_op((links + rechts) * 0.5)
	_leg()

func _leg() -> void:
	var breed := size.x - 24.0
	var hoogst := 0.0
	for q: Array in _rondes():
		var h := 0.0
		for t: String in q: h += LeesKaart.hoogte(t, breed) + 8.0
		hoogst = maxf(hoogst, h)
	var vel := 24.0 + size.y - veilig().end.y + LeesRonde.strook_hoogte() + 6.0 + hoogst
	strook.toneel = minf(360.0, (size.y - vel) * 270.0 / size.x)      # hoogstens tot de onderrand van de plek
	_bord.leg(strook.ruimte())
	_vonken.px = wereld.maat()
	_klaar.size = Vector2(104, 48)
	_klaar.position = Vector2(Hoofd.randen[0] + 8.0, Hoofd.randen[1] + 6.0)
	if Hoofd.boek:                    # tussen de twee knoppen op de rechterbladzij
		var r := bladzij_rechts()
		_klaar.position.x = r.position.x + roundf((r.size.x + 24.0 - _klaar.size.x) * 0.5)

## Alle rondes die nog kunnen komen, als tekst: het hoogste vel telt.
func _rondes() -> Array:
	var uit := []
	for q: Array in Regels.toestanden(invoer): uit.append(Regels.kaartjes(invoer, q).map(func(k: String) -> String: return str(invoer["kaartjes"][k][1])))
	return uit

## Het toneel ligt stil, ook als het vel even weg is; komt er een hint boven de kaartjes, dan schuift het mee omhoog.
func laagst() -> float: return _laag

## In het stuk telt de kroon van wie er op de troon zit zwaarder dan de sneeuw onderaan.
func til() -> float:
	var op := super()
	return op if _hoogst < 0.0 else minf(op, maxf(0.0, _hoogst * wereld.maat() - veilig().position.y - 6.0))
func bovenkant() -> float: return minf(strook.top(), strook.bovenkant()) if not Hoofd.boek else size.y

func gedraaid() -> void:
	_leg()
	_bord.leg(strook.ruimte(), true)

func wijs(wie: String) -> float:
	for s in _s: if s.figuur == wie and not s.n.visible: return size.x * 0.5
	if _in_de_tas and wereld.wie(wie) == wereld.dier("maatje"): return super("speler")
	if wereld.wie(wie) == null and not wereld.ding(wie).is_empty(): return wereld.op_scherm(_midden(wereld.ding(wie))).x
	return super(wie)

func _kijk() -> Array: return invoer.get("kijk", ["kijk", "kijk_maatje"])

## Het kind en het maatje gaan ergens staan waar ze alles zien en niemand in de weg lopen.
func _zet_kijkers() -> void:
	var ik: Node2D = wereld.dier("speler")
	if ik == null or _aan_hand: return
	var druk: Array[Vector2] = []
	for h: String in _banen: druk.append_array([_s[0].px(_banen[h]["voor"]), _s[0].px(_banen[h]["na"]), _banen[h]["px"]])
	for s in _s: druk.append(_gaat(s))
	if Regels.stuk(invoer): druk.append_array(_toneelstuk())
	var plekken: Array[Vector2] = []
	for wie: String in ["speler", "maatje"]:
		var n: Node2D = wereld.dier(wie)
		if n == null: continue
		var v := _s[0].plek(_kijk()[0 if wie == "speler" else 1])
		if v == Vector2.INF or _ervoor(_s[0].px(v)): v = _rustig(n, druk + plekken)
		plekken.append(_s[0].px(v))
		var kijk := _s[0].voet()
		if Hoofd.rust or n.voxel.distance_to(v) < 3.0:
			n.zet_neer(v)
			n.kijk_naar(kijk, true)
		else: _loop_weg(n, v, kijk)

## Waar het in het stuk gebeurt: de troon, het harnas.
func _toneelstuk() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	for a: Dictionary in invoer.get("akten", []):
		for d: Dictionary in a["bij"].values():
			if d.has("naar") and _s[0].plek(d["naar"]) != Vector2.INF: uit.append(_s[0].px(_s[0].plek(d["naar"])))
			if d.has("ding") and not _s[0].ding(d["ding"]).is_empty(): uit.append(_midden(_s[0].ding(d["ding"])) + Vector2(0, 14))
	return uit

## Waar deze slaper staat, of zo meteen staat, in kunstpixels.
func _gaat(s: Kunstjes) -> Vector2: return s.px(s.thuis) if s.thuis != Vector2.INF else s.voet()

## Zou iemand die hier staat te kijken een slaper bedekken?
func _ervoor(p: Vector2) -> bool:
	return _s.any(func(s: Kunstjes) -> bool: return not s.bed and p.y > _gaat(s).y and Rect2(p + Vector2(-26, -44), Vector2(52, 46)).intersection(Rect2(_gaat(s) + Vector2(-18, -44), Vector2(36, 46))).get_area() > 90.0)

func _loop_weg(n: Node2D, v: Vector2, kijk: Vector2) -> void:
	await n.ga(wereld.route(n, v))
	if is_instance_valid(n): n.kijk_naar(kijk, true)

## Een vrije plek in beeld, liefst dichtbij, waar niemand langs hoeft.
func _rustig(n: Node2D, druk: Array[Vector2]) -> Vector2:
	var beste: Vector2 = n.voxel
	var punten := -INF
	var hier: Rect2 = wereld.zicht()
	for y in range(150, int(minf(352.0, _laag + 6.0)), 9):
		for x in range(26, int(wereld.plek["maat"][0]) - 26, 9):
			var p := Vector2(x, y)
			if p.x < hier.position.x + 24.0 or p.x > hier.end.x - 24.0: continue
			var v: Vector2 = _s[0].voxel(p)
			if not wereld.vrij(v) or wereld.in_de_deur(p): continue
			var dicht := 48.0
			for q in druk: dicht = minf(dicht, ((p - q) * Vector2(1.0, 1.5)).length())
			var s: float = dicht * 2.0 - p.distance_to(n.voet()) * 0.5 - wereld.bedekt(p) * 90.0 - (80.0 if _ervoor(p) else 0.0)
			if s > punten:
				punten = s
				beste = v
	return beste

# ------------------------------------------------------------------ het spel

func speel() -> void:
	add_child(_klaar)
	if oud.is_empty(): await strook.zeg(invoer.get("begin", []))
	_hints = hints.duplicate()
	while not Regels.klaar(invoer, waar):
		_zet_hints()
		var k := Regels.kaartjes(invoer, waar)
		deel = "lezen"
		_bord.weg()
		var u := await strook.vraag(k.map(func(q: String) -> Array: return invoer["kaartjes"][q]), {"per_woord": true, "loopt_door": true, "gehad": k.map(func(q: String) -> bool: return gehad.has(_sleutel(q)))})
		_wijst = -1
		await _beurt(k[clampi(int(u.get("keuze", 0)), 0, k.size() - 1)], float(u.get("hard", 0.0)))
	deel = "slot"
	_bord.weg()
	await _duik(false)
	await _na_afloop()
	await strook.zeg(invoer.get("slot", []))
	af("goed", {}, draagt)

## Een andere hindernis met eigen hints: dan begint het maatje weer bij de vage. Loopt er meer dan een slaper, dan blijven het die van het spel.
func _zet_hints() -> void:
	if Regels.stuk(invoer) or _s.size() != 1: return
	var h := Regels.hinder(invoer, waar, 0)
	if h == _hint_bij: return
	var eigen := SpelStrook._uit(invoer.get("hinder", {}).get(h, {}).get("hint", []))      # in `in` staan ze nog zoals in de json: [id, wie, gevoel, tekst]
	if _hint_bij != "": nieuwe_opgave()
	_hint_bij = h
	hints = eigen + _hints.slice(-1) if not eigen.is_empty() else _hints

func _sleutel(kaart: String) -> String: return "%s|%s" % ["_".join(waar.map(func(x: int) -> String: return str(x))), kaart]

func toestand() -> Dictionary: return {"waar": waar, "draagt": draagt, "beurten": beurten, "gehad": gehad.keys()}

func _beurt(kaart: String, hard: float) -> void:
	bezig = true
	deel = "doen"
	beurten += 1
	var weer := gehad.has(_sleutel(kaart))
	gehad[_sleutel(kaart)] = true
	_bord.toon(str(invoer["kaartjes"][kaart][1]))
	var u := Regels.doe(invoer, waar, kaart)
	var doen: Array = u["doen"]
	for n: String in ["speler", "maatje"]: if wereld.dier(n) != null and not _aan_hand: wereld.dier(n).doe("wijs" if n == "speler" else "kijk", 900)
	waar = u["waar"]
	var over := [doen.size()]
	for d: Dictionary in doen: _een(d.merged({"kaart": kaart}), hard >= HARD or weer and not d["past"], over)
	while over[0] > 0: await get_tree().process_frame
	if wereld.dier("maatje") != null and doen.any(func(d: Dictionary) -> bool: return d.has("houdt")): wereld.dier("maatje").doe("schrik", 500)
	for d: Dictionary in doen:
		if d.has("grapje"): await wereld.speel_grapje(str(d["grapje"]).get_file())
	bewaar.emit(toestand())
	var zinnen := _ballonnen(doen, weer)
	if doen.any(func(d: Dictionary) -> bool: return bool(d.get("duikt", false))):      # wie roept gaat voor; pas dan duikt het maatje weg, en zegt hij waar hij zit
		await _zeg(zinnen.slice(0, -1))
		await _duik(true)
		zinnen = zinnen.slice(-1)
	await _zeg(zinnen)
	await _naar_huis(doen)
	if Regels.rond(invoer) and int(waar[0]) == 0 and doen.any(func(d: Dictionary) -> bool: return d["past"]): await _nog_een_ronde()
	await poging(doen.any(func(d: Dictionary) -> bool: return d["past"]))

## Het maatje springt in jouw tas, of er weer uit.
func _duik(erin: bool) -> void:
	var m: Node2D = wereld.dier("maatje")
	var ik: Node2D = wereld.dier("speler")
	if m == null or ik == null or erin == _in_de_tas: return
	_in_de_tas = erin
	if not Hoofd.rust:
		var weg := (ik.voet() + Vector2(0, -24) - m.voet()) as Vector2
		m.show()
		var t := create_tween()
		t.tween_method(func(k: float) -> void: if is_instance_valid(m): m.lijf().position = (weg * k + Vector2(0, -26.0 * sin(k * PI))).round(), 0.0 if erin else 1.0, 1.0 if erin else 0.0, 0.34)
		await t.finished
		if not is_instance_valid(m): return
		Geluid.speel("plop")
		wereld.deeltjes().strooi("stof", ik.voet() + Vector2(0, -24), 6, 9.0)
	m.lijf().position = Vector2.ZERO
	m.visible = not erin

func _zeg(zinnen: Array) -> void:
	bezig = false
	deel = "zeggen"
	_bord.weg()
	await strook.zeg(zinnen)

## Hij is rond: nu droomt hij van iets anders.
func _nog_een_ronde() -> void:
	var alle: Array = invoer.get("rondes", [])
	if alle.is_empty() or _s.is_empty(): return
	_ronde += 1
	var r: Dictionary = alle[(_ronde - 1) % alle.size()]
	gehad.clear()
	if _s[0].droom != null and str(r.get("droom", "")) != "":
		_s[0].droom.plaat = str(r["droom"])
		_s[0].droom.knap()
		Geluid.speel("plop", -4.0)
	await _zeg(r.get("zeg", []))

## Een slaper voert het uit; `over` telt af.
func _een(d: Dictionary, hard: bool, over: Array) -> void:
	if d.has("beeld"): await _ding_doet(d)
	else:
		var s: Kunstjes = _wie(d)
		if s != null:
			var b: Dictionary = _baan(d["hinder"]).duplicate() if d.has("hinder") else {}
			if s.thuis != Vector2.INF: b["voor"] = s.thuis
			if wereld.dier("speler") != null: b["speler"] = wereld.dier("speler").voet() + Vector2(0, -22)
			s.groot = hard
			if _aan_hand: _hand_mee(s)
			await s.voer(d, b)
			if d.has("houdt"): draagt[s.figuur] = str(d["houdt"])
			if d["past"] and not d.get("bed", false) and not Regels.stuk(invoer) and s.leeft(): await _naar_volgende(s)
	over[0] -= 1

func _wie(d: Dictionary) -> Kunstjes:
	for s in _s: if s.figuur == str(d.get("figuur", "")): return s
	return null

## Eerst wie er iets aan overhield: daar kijkt het kind naar. Een ding dat iets roept gaat voor.
func _ballonnen(doen: Array, weer := false) -> Array:
	var uit := []
	for d: Dictionary in doen: if d.has("roep"): uit.append(d["roep"][1])
	for mis: bool in [true, false]: for d: Dictionary in doen:
		if d["past"] == mis: continue
		var nog: Array = invoer.get("weer", {}).get(str(d.get("figuur", "")), []) if weer and mis else []
		if nog.is_empty(): uit.append_array(d.get("zeg", []))
		else:
			uit.append(nog[_weer % nog.size()])
			_weer += 1
	return uit

## Wie voorbij zijn laatste hindernis is gaat naar bed.
func _naar_huis(doen: Array) -> void:
	var over := [0]
	for d: Dictionary in doen:
		var s := _wie(d)
		if not d.get("bed", false) or s == null: continue
		over[0] += 1
		_naar_bed(s, over)
	bezig = over[0] > 0
	while over[0] > 0: await get_tree().process_frame
	bezig = false
	for d: Dictionary in doen: if d.get("bed", false): await _zeg(invoer.get("bedzin", {}).get(d["figuur"], []))

func _naar_volgende(s: Kunstjes) -> void:
	if bool(invoer.get("hand", false)) and not _aan_hand: await _geef_hand(s)
	s.druk(1)
	if s.figuur == "mol": s.rust = "pootA"
	if _aan_hand: _hand_mee(s)
	var h := Regels.hinder(invoer, waar, s.nr)
	var b := _baan(h)
	s.thuis = _plekje(s, h)
	if not _aan_hand: _zet_kijkers()                      # staat er dan iemand voor hem te kijken, dan gaat die opzij
	await s.loop(s.thuis, 0.85)
	s.druk(-1)
	if s.leeft():
		s.sta()
		s.kijk(b["px"])

func _naar_bed(s: Kunstjes, over: Array) -> void:
	var d: Dictionary = Regels.slapers(invoer)[s.nr]
	if _aan_hand: _aan_hand = false
	var bedding: Variant = d.get("bed", "")
	if bedding is Dictionary and bedding.has("tikt"):         # eerst nog een tik tegen dat ding, van dichtbij; hij blijft zo staan tot het gelezen is
		await s.tik_tegen(str(bedding["tikt"]))
		await s.overeind()                                    # eerst weer met zijn poten op de grond: anders hangt hij in de lucht zolang de ballon er staat
		await _zeg(bedding.get("zeg", []))
		bezig = true
	await s.naar_bed(bedding)
	if str(d.get("heeft", "")) != "" and d.get("bed") is String: await _laat_vallen(s, str(d["heeft"]))
	over[0] -= 1

## Wat hij van huis meenam glijdt van hem af: dat is voor het kind.
func _laat_vallen(s: Kunstjes, stuk: String) -> void:
	if not s.leeft() or not s.heeft(stuk) and stuk != "touw": return
	s.raak_kwijt(stuk)
	if stuk == "touw":
		if s.touw != null: s.touw.los()
		Geluid.speel("touw")
		return
	var kant := 1.0 if s.n.kijkt in [0, 1] else -1.0
	await s.vlieg("slaap", ["dracht/" + stuk], s.voet() + s.spul.punt("bek"), s.voet() + Vector2(kant * 26.0, 4.0), 0.4, 12.0)
	Geluid.speel("glas" if stuk == "glas" else "plof")
	wereld.deeltjes().strooi("sneeuw", s.voet() + Vector2(kant * 26.0, 4.0), 8, 10.0)
	wereld.deeltjes().glans(s.voet() + Vector2(kant * 26.0, 0.0), 0.3)

func _na_afloop() -> void:
	if Hoofd.rust: return
	Geluid.speel("gelukt")
	for n: String in ["speler", "maatje"]: if wereld.dier(n) != null: wereld.dier(n).doe("blij", 900)
	await wacht(500)

## Het harnas en de bezem: een ding met beeldjes van ons. Eenmaal begonnen vegen ze door tot het stuk uit is.
func _ding_doet(d: Dictionary) -> void:
	var g: Dictionary = _s[0].ding(str(d.get("ding", "")))
	Geluid.speel("rinkel", -4.0)
	if Hoofd.rust or g.is_empty(): return
	var v := Veger.new(g["s"], str(d["beeld"]), wereld.deeltjes())
	wereld.toneel().add_child(v)
	_vegers.append(v)
	await wacht(2200)
	if is_instance_valid(v): v.stil = true

class Veger extends Sprite2D:
	const MS := 190.0
	var stil := false                      ## het beeld gaat door, het geluid niet
	var _van: Sprite2D
	var _beeld := ""
	var _deel: Node2D
	var _t := 0.0
	var _nr := -1
	func _init(van: Sprite2D, beeld: String, deel_: Node2D) -> void:
		_van = van
		_beeld = beeld
		_deel = deel_
		centered = false
		position = van.position
		z_index = van.z_index
		material = van.material
		van.hide()
	func _process(delta: float) -> void:
		_t += delta * 1000.0
		var nr := int(_t / (MS * (1.6 if stil else 1.0)))
		if nr == _nr: return
		_nr = nr
		var q := Platen.plaat("slaap", "%s#%d" % [_beeld, nr % 4])
		if q == null: return
		texture = q.tex
		offset = q.schuif
		if nr % 2 == 0 and not stil: Geluid.speel("veeg", -3.0)
		if nr % 2 == 0 or not stil: _deel.strooi("stof", position + Vector2([-34, -16, 2, -16][nr % 4], -2), 2 if stil else 4, 7.0)
	func klaar() -> void:
		if is_instance_valid(_van): _van.show()
		queue_free()

# ------------------------------------------------------------------ aan de hand

## Hij steekt zijn poot uit, en het kind komt naast hem staan.
func _geef_hand(s: Kunstjes) -> void:
	_aan_hand = true
	var ik: Node2D = wereld.dier("speler")
	if ik == null: return
	var v := _naast(s)
	if Hoofd.rust: ik.zet_neer(v)
	else:
		await ik.ga(wereld.route(ik, v))
		ik.kijk_naar(s.voet())
		Geluid.speel("plop", -4.0)
		wereld.deeltjes().strooi("hart", (s.voet() + ik.voet()) * 0.5 + Vector2(0, -24), 3, 6.0)
		await wacht(260)

func _naast(s: Kunstjes) -> Vector2:
	var kant := 1.0 if s.n.kijkt in [0, 1] else -1.0
	for q: Vector2 in [Vector2(-NAAST * kant, -6), Vector2(NAAST * kant, -6), Vector2(-NAAST * kant, 4), Vector2(NAAST * kant, 4), Vector2(-34 * kant, -14), Vector2(34 * kant, -14)]:      # achter hem, en zo ver dat ze elkaar niet bedekken: het kind kijkt naar het kleintje
		var v := s.voxel(s.voet() + q)
		if wereld.vrij(v): return v
	return s.n.voxel

## Zolang hij beweegt loopt het kind aan zijn poot mee.
func _hand_mee(s: Kunstjes) -> void:
	var ik: Node2D = wereld.dier("speler")
	if ik == null or Hoofd.rust: return
	await get_tree().process_frame
	while _aan_hand and is_instance_valid(ik) and s.leeft() and s.bezig():
		ik.mee_naar(_naast(s))
		await get_tree().process_frame

# ------------------------------------------------------------------ elk woord, elke tik

## Een woord kleurt: het springt van het kaartje in de wolkjes van wie luistert.
func _op_woord(zin: int, nr: int, _gehoord: bool) -> void:
	if deel != "lezen": return
	var van := strook.woord_vlak(zin, nr).get_center()
	for s in _s:
		if s.bed or s.droom == null: continue
		_vonken.stuur(van, func() -> Vector2: return wereld.op_scherm(s.droom.op if s.droom.plaat != "" else s.voet() + s.spul.punt("kop")), s.droom.woord)

func vlakken() -> Dictionary:
	var uit := super()
	if bezig or not strook.leest(): return uit
	for s in _s:
		if s.leeft() and s.n.visible:
			var v: Rect2 = s.n.vlak().grow(2.0)
			uit["slaper:" + s.figuur] = Rect2(wereld.op_scherm(v.position), v.size * wereld.maat()).intersection(Rect2(0, 0, size.x, strook.bovenkant()))
	return uit

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed): return
	if strook.zegt():
		strook.tik()
		return
	if bezig:
		for s in _s: s.haast()
		return
	var v := vlakken()
	for s in _s: if v.get("slaper:" + s.figuur, Rect2()).has_point(e.position):
		_kietel(s)
		return
	wereld.tik_zomaar(e.position, _van_ons())

## Wat bij een hindernis hoort speelt nu geen klikgrapje van de plek.
func _van_ons() -> Array:
	return wereld.dingen().keys().filter(func(id: String) -> bool: return id.get_slice("_", 0) in ["mus", "kleed", "broek", "eend", "harnas", "troon"] or _banen.values().any(func(b: Dictionary) -> bool: return b["id"] == id))

## Een slaper aantikken maakt hem niet wakker. Hij smakt, zwaait of draait zich om.
func _kietel(s: Kunstjes) -> void:
	if s.bezig() or s.droom == null: return
	s.druk(1)
	s.droom.tik()
	var keer: int = s.get_meta("keer", 0)
	s.set_meta("keer", keer + 1)
	Geluid.speel(["snurk", "zucht", "gaap"][keer % 3], -6.0)
	s.vast(true)
	s.toon([["knipper"], ["praat"], ["wuif"]][keer % 3])
	await s.schud(1.0 + keer % 3, 2, 0.36)
	await s.pauze(0.3)
	s.vast(false)
	if not s.bed: s.sta()
	s.druk(-1)

# ------------------------------------------------------------------ hints en stand

func zet() -> Dictionary:
	if deel != "lezen" or not strook.leest(): return {}
	if vrij and Regels.rond(invoer) and beurten >= Regels.pad(invoer, 0).size(): return {"tik": "klaar"}
	var weg := Regels.weg(invoer, waar)
	return {"lees": Regels.nummer(invoer, waar, weg[0])} if not weg.is_empty() else {}

func omweg() -> Dictionary:
	if deel != "lezen" or not strook.leest(): return {}
	var k := Regels.omweg(invoer, waar)
	return {"lees": Regels.nummer(invoer, waar, k)} if k != "" else {}

## Bij de derde hint wijst het maatje het goede kaartje aan. Ook als het kind al leest: de kaartjes liggen er dan.
func geef_hint() -> void:
	await super()
	if hint_nr >= 3 and strook.leest(): doe_voor()

func doe_voor() -> void:
	var z := zet()
	if z.has("lees"): _wijst = int(z["lees"]) - 1

func stand() -> Dictionary:
	var uit := super()
	uit["spel"].merge({"waar": waar, "draagt": draagt, "beurten": beurten, "kaartjes": Regels.kaartjes(invoer, waar), "wijst": _wijst + 1, "hand": _aan_hand})
	return uit

func _process(delta: float) -> void:
	super(delta)
	var stil := strook.leest() or strook.zegt()
	for s in _s: s.leef(delta, stil)
	for s in _s: if s.droom != null: s.droom.duw = 0.0
	if _s.size() == 2 and _s[0].droom != null and _s[1].droom != null:      # staan ze naast elkaar, dan hangt elk wolkje aan zijn eigen kant
		var af := _s[0].voet() - _s[1].voet()
		for i in 2: _s[i].droom.duw = 0.0 if absf(af.x) > 62.0 or absf(af.y) > 60.0 else signf(af.x) * (1.0 if i == 0 else -1.0)
	for s in _s:                                     # hangt waar hij voor staat boven hem, dan gaat zijn wolkje opzij: het kind moet zien wat het is
		if s.droom == null or s.bed or s.droom.duw != 0.0 or Regels.stuk(invoer) or Regels.klaar(invoer, waar): continue
		var b: Dictionary = _banen.get(Regels.hinder(invoer, waar, s.nr), {})
		if not b.is_empty() and b["px"].y < s.voet().y - 8.0 and absf(b["px"].x - s.voet().x) < 80.0: s.droom.duw = signf(s.voet().x - b["px"].x)
	_vonken.wijs(strook.kaart(_wijst))
	_vonken.bellen(strook.ballon() if strook.gevoel() == "slaap" else Rect2())      # wie in zijn slaap praat heeft belletjes om zijn ballon

## Het spel is weg, maar zij slapen door: hun muts, hun wolkje en wat ze overhielden blijven aan het dier zitten, tot de wereld het dier opnieuw neerzet.
func _exit_tree() -> void:
	if not is_instance_valid(wereld): return
	for v in _vegers: if is_instance_valid(v): v.klaar()
	for s in _s:
		var bedding: Variant = Regels.slapers(invoer)[s.nr].get("bed")
		if bedding is Dictionary and bedding.has("bult") and not s.bed: s.bed_leeg(str(bedding["bult"]), false)
	for n in _even_weg: if is_instance_valid(n): n.show()
	if _in_de_tas and wereld.dier("maatje") != null: wereld.dier("maatje").show()
	for f: String in _gast: wereld.haal_weg(f)
	if not _tijd_was.is_empty(): wereld.zet_tijd(_tijd_was)
