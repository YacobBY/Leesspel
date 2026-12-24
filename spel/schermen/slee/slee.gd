# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De slee, de speelvorm van aflevering 3: de berg af, met steeds twee borden. Wat het kind voorleest is de weg. Er is geen fout: elk einde is een grap, en
## met een pakje achterop brengt er een het waar het hoort.
##
## Een rit: glijden -> bobbel (de slee blijft op het randje hangen: tik, of maak geluid; na drie tellen gaat hij vanzelf, heel deftig) -> splitsing (lees een
## bord) -> ... -> einde. Kwam het pakje verkeerd uit, dan staat de slee weer boven.
##   regels.gd   de boom van borden en de oplossing, zonder beeld        berg.gd     de helling, de vaart en het beeld
##   wagen.gd    de slee met wie erop zit en wat er meekomt              streken.gd  wat je onderweg tegenkomt
##   einde.gd    de tien eindes                                          plekbeeld.gd  het beeld van een plek, zoals ze er nu bij ligt
## De gegevens (`in`) staan boven in regels.gd. Elk einde waar het kind uitkwam krijgt een vakje in het plakboek (vondsten()).

const Regels := preload("res://schermen/slee/regels.gd")
const Berg := preload("res://schermen/slee/berg.gd")
const Streken := preload("res://schermen/slee/streken.gd")
const Einde := preload("res://schermen/slee/einde.gd")
const VANZELF := 3.0                      ## s aan het randje
const PLAAT := {"dot": "schaap@dot", "schaap": "schaap", "dons": "gans@dons", "leeuw": "leeuw", "pinguin": "pinguin", "dommel": "poes@dommel", "wasbeer": "wasbeer",
	"kluit": "konijn@schatzoeker", "knol": "konijn@knol", "beer": "beer", "molenaar": "poes@molenaar"}

signal _verder()                          ## een tik op het toneel, een geluid, of drie tellen

var _raam: Control
var berg: Berg
var einde: Einde
var weg: Array = []                       ## de borden van deze rit
var gehad: Array = []                     ## elk bord dat ooit gekozen is
var gevonden: Array = []                  ## elk einde waar je al uitkwam
var omwegen := 0
var ritten := 0
var kort: Array = []                      ## het begin dat de vorige rit al goed was: dat slaan we over

var _hop := Button.new()
var _klaar := Button.new()
var _brief_knop: Button
var _brief: Control
var _wit := ColorRect.new()
var _gezegd := {}
var _p := 4.0 / 3.0
var _hangt := false
var _hang_t := 0.0
var _hard := 0.5
var _om := false                          ## bij het tikken: om en om een kleine en een grote hop
var _ruis := 0.04
var _glijdt_t := 0.0
var _knijp := 0.0
var _dot: Dictionary = {}
var _vraagt := false
var _wijst_straks := false
var _riep: Ballon
var _riep_wie := "speler"                 ## boven wie die losse ballon hangt
var _hops := 0
var _aan := ""                            ## hier staat de slee al: wie nu herlaadt hoeft niet nog eens
var _pijl := Sprite2D.new()
var _bordknop: Array[Button] = []

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)

# ------------------------------------------------------------------ opbouw

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("slee: " + e)
	_raam = maak_raam()
	var grond := ColorRect.new()
	grond.color = Color("e8e5e3")
	grond.mouse_filter = MOUSE_FILTER_IGNORE
	_raam.add_child(grond)
	grond.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	berg = Berg.new()
	berg.wagen.zet(speler, maatje, invoer.get("lang", []).map(func(f: String) -> Array: return [f, plaat_van(f)]))
	if invoer.has("achteraan"): berg.wagen.op_het_blik()
	berg.licht = _licht()
	berg.lichtjes = berg.wagen.lang
	berg.kijkers = invoer.get("kijkers", []).map(func(f: String) -> Array: return [f, plaat_van(f)])
	for k: Array in berg.kijkers: Platen.dier(str(k[1]).get_slice("@", 0), "wuifA", 0, str(k[1]).get_slice("@", 1) if "@" in k[1] else "")      # nu inlezen, niet onder het rijden
	berg.riep.connect(_op_roep)
	berg.geland.connect(_op_geland)
	_raam.add_child(berg)
	_wit.color = Color("fffdf8", 0.0)
	_wit.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_wit)
	_wit.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_hop.name = "hop"
	_hop.text = "Hop!"
	_hop.pressed.connect(func() -> void: _op_hop(-1.0))
	_hop.hide()
	add_child(_hop)
	_klaar.name = "klaar"
	_klaar.text = "Klaar"
	_klaar.theme_type_variation = "Zacht"
	_klaar.visible = vrij
	_klaar.pressed.connect(func() -> void: af("goed"))
	gehad = oud.get("gehad", []).duplicate()
	gevonden = oud.get("gevonden", []).duplicate()
	omwegen = int(oud.get("omwegen", 0))
	ritten = int(oud.get("ritten", 0))
	kort = oud.get("kort", []).duplicate()
	for g: String in oud.get("gezegd", []): _gezegd[g] = true
	resized.connect(_leg)
	_leg()

func _leg() -> void:
	_p = size.x / 270.0
	berg.scale = Vector2(_p, _p)
	berg.zicht = Vector2(270, ceilf(size.y / _p))
	if einde != null: einde.scale = berg.scale
	var onder := size.y - Hoofd.randen[3]
	_hop.size = Vector2(152, 68)
	_hop.pivot_offset = _hop.size * 0.5
	_hop.position = Vector2((size.x - _hop.size.x) * 0.5, onder - 92.0)
	_klaar.size = Vector2(92, 46)
	_klaar.position = Vector2(Hoofd.randen[0] + 88.0, Hoofd.randen[1] + 10.0)      # naast het maatje, niet eroverheen
	if Hoofd.boek:                                             # de knoppen liggen op de rechterbladzij, op hun vaste plaats
		var r := bladzij_rechts()
		var vel_ := bladzij_rechts(true)
		_hop.size = Vector2(220, 92)
		_hop.pivot_offset = _hop.size * 0.5
		_hop.position = (vel_.get_center() - _hop.size * 0.5).round()
		_klaar.position = r.position + Vector2(90.0, Hoofd.randen[1] + 12.0)
	_hop.add_theme_font_size_override("font_size", 28 if not Hoofd.boek else 34)
	_leg_briefje()

func _leg_briefje() -> void:
	if _brief == null: return
	_brief.position = bladzij_rechts().position
	_brief.call("leg", size if not Hoofd.boek else bladzij_rechts().size)

## De lange slee rijdt in de avond, ook als het in de wereld eronder nog dag is.
func boeklicht() -> Array: return Boek.AVOND if einde == null and berg.licht == "avond" else []

## In het boek komt het briefje daar te liggen.
func kop_vrij() -> bool: return _brief == null or not _brief.get("ligt")

func gedraaid() -> void:
	_leg()
	if _riep != null and is_instance_valid(_riep): _riep.queue_free()      # een kreet over de verkeerde bladzij

## Welke lucht hoort hierbij? Het verhaal weet het; los gespeeld zeggen de gegevens het (`licht`).
func _licht() -> String:
	if invoer.has("licht"): return invoer["licht"]
	var t := tijd_van("markt")
	return "avond" if invoer.has("lang") or t["licht"] == "avond" else "winter" if t["jaar"] == "winter" or vrij else "grijs"

## {"jaar", "licht"} van een plek, zoals het verhaal zegt dat het daar nu is.
func tijd_van(plek: String) -> Dictionary:
	if Verhaal.nu != null and Verhaal.nu.afl != null: return Verhaal.nu.afl.tijd(plek)
	var wit := berg != null and berg.licht != "grijs" or vrij or invoer.has("lang")
	return {"jaar": "winter" if wit or plek == "sneeuwtop" else "binnensneeuw" if plek in ["bakkerij", "zolder"] else "herfst", "licht": "avond" if invoer.has("lang") else "dag"}

static func plaat_van(figuur: String) -> String:
	var f: Dictionary = PratendPortret.figuren.get(figuur, {})
	for n: String in [str(f.get("plaat", "")), PLAAT.get(figuur, ""), figuur]: if n != "" and Platen.heeft("dieren", n + "/rust/0"): return n
	return str(PLAAT.get(figuur, "hond")).get_slice("@", 0)

# ------------------------------------------------------------------ het verloop

func speel() -> void:
	strook.wijs = _mond_van
	strook.woord.connect(_op_woord)
	move_child(_wit, strook.get_index())
	add_child(_klaar)
	for i in 2: _maak_bordknop(i)
	_pijl.texture = Berg.Wagen.plaat("pijl").tex
	_pijl.rotation = PI / 2.0
	_pijl.scale = Vector2(_p, _p)
	_pijl.z_index = 4066
	_pijl.hide()
	add_child(_pijl)
	strook.z_index = 4060                                  # de dingen van een plek hebben zelf een hoge z_index
	_wit.z_index = 4050
	_klaar.z_index = 4070
	if invoer.has("briefje"): _maak_briefje()
	berg.begin()
	berg.kijk_x = _thuis_x()
	_zet_dot()
	if invoer.get("last", "") != "": berg.wagen.neem("pakje")
	if invoer.has("briefje") and not _gezegd.has("briefje"): await _lees_briefje()
	if not _gezegd.has("begin"):
		_gezegd["begin"] = true
		await _zeg(invoer.get("begin", []))
	while is_inside_tree():
		var e := str(oud.get("aan", ""))
		if e != "" and not vrij and invoer["eindes"].has(e) and Regels.uitkomst(invoer, e, gehad) != "":      # herladen toen de slee er al was: niet nog eens de hele berg
			oud = {}
			if berg.wagen.lang and berg.wagen.rijder("leeuw") != null: berg.wagen.rijder("leeuw").eigen = "krul"
			e = await _einde(e)
		else: e = await _rit()
		if e == "": return
		var u := Regels.uitkomst(invoer, e, gehad)
		if u != "" and not vrij:
			if invoer.get("nacht", false): await _nacht()
			af(u)
			return
		if u == "": kort = Regels.goed_begin(invoer, weg)
		await _naar_boven()
		if u == "":
			await _zeg(_om_en_om(invoer.get("terug", []) if kort.is_empty() else invoer.get("terug_kort", invoer.get("terug", []))))
			await poging(false)

## Het feest is uit: het wordt langzaam donker. Pas in de wagon wordt het weer licht (verhaal.gd, `ga .. nacht`).
func _nacht() -> void:
	bezig = true
	donker = true
	if Hoofd.rust: return
	var r := ColorRect.new()
	r.color = Color(Color("2b2547"), 0.0)
	r.z_index = 4090
	r.mouse_filter = MOUSE_FILTER_STOP
	add_child(r)
	r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	await create_tween().tween_property(r, "color:a", 1.0, 1.1).finished

## Een keer de berg af. Geeft het einde.
func _rit() -> String:
	weg = kort.duplicate()                               # wat de vorige keer goed was hoeft niet nog eens; wat er toen meekwam zit er vast op
	for b: String in weg.slice(0, -1): if invoer.get("mee", {}).has(b): berg.wagen.neem(str(invoer["mee"][b]))
	ritten += 1
	_hop.show()
	await _duw()
	var bord: String = weg[-1] if not weg.is_empty() else ""
	var eerste := weg.size()
	for laag in range(eerste, Regels.splitsingen(invoer) + 1):
		var volgend: Array = Regels.paar(invoer, weg)
		var hier := Streken.leg(berg, bord, int(invoer["bobbels"][laag]) if laag > eerste or ritten < 2 or vrij else 1, volgend.map(func(b: Array) -> String: return b[2]), str(invoer.get("mee", {}).get(bord, "")),
			berg.licht == "grijs" and (laag >= 3 or bord in ["kasteel", "bos"]))
		for x: float in hier["bobbels"]:
			await _glij(x)
			await _hang()
		if volgend.is_empty():
			await _glij(hier["eind"], true)
			break
		berg.kijk_x = _thuis_x() - (26.0 if not berg.wagen.lang else 108.0)
		await _glij(hier["eind"])
		Geluid.speel("slee_rem")
		var i := await _kies(volgend)
		bord = volgend[i][0]
		weg.append(bord)
		if not bord in gehad: gehad.append(bord)
		berg.kies(i)
		if invoer.has("onderweg"): berg.straks(berg.s + 150.0, func() -> void: _roep_los(invoer["onderweg"][-1]))
		berg.kijk_x = _thuis_x()
	_hop.hide()
	deel = "einde"
	return await _einde(bord)

## Waar de slee in beeld staat: zo dat iedereen erop past, en er zo veel mogelijk berg voor hem ligt.
func _thuis_x() -> float: return 196.0 if berg.wagen.lang else 132.0 if berg.wagen.achteraan else 100.0

func _glij(naar: float, laatste := false) -> void:
	deel = "glijdt"
	if _brief != null: _brief.call("dicht")              # onder het rijden kijk je naar de slee; met een tik ligt het er weer
	bezig = true
	if laatste: await _erin(naar)
	else: await berg.naar(naar)
	bezig = false

## Het laatste stuk: niet stilstaan maar met vaart eruit.
func _erin(naar: float) -> void:
	berg.stop = INF
	berg.stand = "glij"
	if Hoofd.rust:
		await berg.naar(naar)
		return
	while berg.s < naar and is_inside_tree(): await get_tree().process_frame

## Dot geeft een duw.
func _duw() -> void:
	bezig = true
	deel = "glijdt"
	berg.kijk_x = _thuis_x()
	if not Hoofd.rust and not _dot.is_empty():
		_dot["rijder"].doe("wijs", 0.5)
		create_tween().tween_property(berg, "duw_dot", 0.0, 0.5).from(12.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		Geluid.speel("schuif")
		await wacht(280)
		_dot["rijder"].gewoon = "wuif"
	_muziek(true)
	berg.duw(120.0)
	berg.wagen.allen("juich", 0.9)
	bezig = false

func _zet_dot() -> void:
	_dot = {}
	if invoer.has("lang") or vrij and ritten > 0: return
	_dot = berg.zet({"rijder": Berg.Wagen.Rijder.new("dot", plaat_van("dot")), "s": -56.0, "r": -7.0})

## Aan het randje van een bobbel. Tik, roep, of wacht: hop.
func _hang() -> void:
	deel = "hangt"
	berg.stand = "hang"
	_hangt = true
	_hang_t = 0.0
	_hard = -1.0
	berg.wagen.maatje.doe("schrik", 9.0)
	berg.wagen.speler.doe("kijk", 9.0)
	Geluid.speel("slee_hang")
	_luister()
	if Hoofd.rust: while _hangt: await get_tree().process_frame
	else: await _verder
	if not is_inside_tree(): return
	_hangt = false
	_zwijg()
	var zelf := _hard < 0.0
	berg.wagen.speler.na = 0.01
	berg.wagen.maatje.na = 0.01
	if zelf:                                 # heel deftig
		bezig = true
		berg.stand = "sta"
		berg.wagen.allen("zit")
		Geluid.speel("tinkel")
		if not Hoofd.rust:
			berg.kantel = 0.0
			await create_tween().tween_property(berg, "s", berg.s + 34.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).finished
		berg.v = 60.0
		bezig = false
		if not _gezegd.has("vanzelf") and not invoer.get("vanzelf", []).is_empty():
			_gezegd["vanzelf"] = true
			await _zeg(invoer["vanzelf"])
		return
	_spring(_hard)

func _spring(hard: float) -> void:
	Geluid.speel("slee_hop")
	Geluid.speel("sleebel")
	berg.duw(168.0 + 50.0 * hard)
	berg.hop((0.35 + 0.65 * hard) * (0.6 if berg.wagen.lang else 1.0))
	berg.wagen.allen("juich", 0.75 + 0.35 * hard)
	if berg.wagen.lang: _feest()

## Elke hop van de lange slee: slingers, en een van de acht roept iets. Wie er niets te lezen heeft piept gewoon mee.
func _feest() -> void:
	berg.confetti(berg.s - 40.0, 26)
	var zinnen: Array = invoer.get("onderweg", [])
	var krul := berg.wagen.rijder("leeuw")
	if krul != null and krul.eigen == "" and _hops < zinnen.size() - 1 and str(zinnen[_hops][1]) == "leeuw":      # hij zegt het, dus het gebeurt ook
		berg.rollen(Vector2(berg.s + krul.a * 2.0, berg.hoogte(berg.s + krul.a * 2.0) - 54.0))
		krul.eigen = "krul"
		krul.doe("schrik", 1.3)
	if _hops < zinnen.size() - 1: _roep_los(zinnen[_hops])
	else: Geluid.dier(str(invoer["lang"][(_hops * 3 + 1) % invoer["lang"].size()]), "blij", 2)
	_hops += 1

func _op_geland(klap: float) -> void:
	Geluid.speel("sneeuwbal" if klap > 0.55 else "plof", -8.0 + 6.0 * klap)
	if klap > 0.5: Geluid.speel("sleebel", -6.0)

## Een tik op hop, een tik op het toneel, of een geluid (`hard` 0 tot 1). Onder het glijden is het een klein hupje: gewoon omdat het leuk is.
func _op_hop(hard: float) -> void:
	if strook.zegt():
		strook.tik()
		return
	if hard < 0.0:
		_om = not _om
		hard = 0.85 if _om else 0.3
	_knijp = 0.16
	if _hangt:
		_hard = hard
		_hangt = false
		_verder.emit()
	elif deel == "glijdt" and berg.stand == "glij" and berg.tempo > 0.0:
		if not berg.in_de_lucht():
			berg.hop(0.0)
			Geluid.speel("sleebel")
			berg.wagen.allen("juich", 0.5)
		else:                                  # in de lucht: nog een tikje erbij
			Geluid.speel("tinkel", -6.0)
			berg.wagen.maatje.doe("juich", 0.5)
			berg.wagen.speler.doe("juich", 0.5)

func _kies(paar: Array) -> int:
	deel = "kiest"
	_muziek(false)
	berg.wagen.allen("zit")
	var o := {}
	if not _gezegd.has("kies") and not invoer.get("kies", []).is_empty(): o["zeg"] = invoer["kies"]
	_gezegd["kies"] = true
	if invoer.has("roept"): await _roep(paar)
	_vraagt = true
	_wijs_bord()
	var u: Dictionary = await strook.vraag(paar.map(func(b: Array) -> Array: return [b[1], b[2]]), o)
	_vraagt = false
	var i := int(u["keuze"])
	berg.borden[i]["aan"] = 99
	berg.borden[i]["wip"] = 0.35
	Geluid.speel("kaartje")
	if invoer.get("doel", "") != "" and i + 1 != Regels.goed_bord(invoer, weg): omwegen += 1
	berg.borden[i]["op"] = true
	bezig = true
	await wacht(420)
	bezig = false
	if invoer.has("wint"): await _wint(paar, i)
	_muziek(true)
	return i

## Elk woord dat gelezen is licht op, op het bord zelf.
func _op_woord(zin: int, _nr: int, _gehoord: bool) -> void:
	if not _vraagt or zin >= berg.borden.size(): return
	berg.borden[zin]["aan"] += 1
	berg.borden[zin]["wip"] = maxf(berg.borden[zin]["wip"], 0.1)

func _einde(id_: String) -> String:
	bezig = true
	var e: Dictionary = invoer["eindes"][id_]
	if not Hoofd.rust: await _doek(1.0, 0.16)
	einde = Einde.new()
	einde.scale = berg.scale
	einde.vorm = self
	_raam.add_child(einde)
	_raam.move_child(einde, berg.get_index() + 1)
	einde.bouw(id_, e, berg.wagen, tijd_van(str(e["plek"])))
	berg.hide()
	berg.set_process(false)
	strook.vel = true                                 # onder de plaat ligt altijd papier
	if not Hoofd.rust: _doek(0.0, 0.18)
	await einde.kom_aan()
	if not id_ in gevonden: gevonden.append(id_)
	_aan = id_
	bewaar.emit(toestand())
	bezig = false
	var hier: bool = invoer.get("doel", "") == id_
	if hier: Geluid.speel("gelukt")
	await _zeg(e["bij"] if hier and e.has("bij") else e.get("zeg", []))
	if invoer.has("slot"): await _zeg(invoer["slot"])
	return id_

func _naar_boven() -> void:
	bezig = true
	_aan = ""
	if not Hoofd.rust: await _doek(1.0, 0.25)
	einde.queue_free()
	einde = null
	strook.vel = false
	berg.show()
	berg.set_process(true)
	berg.wagen.laat_los()
	berg.begin()
	berg.kijk_x = _thuis_x()
	_zet_dot()
	if invoer.get("last", "") != "": berg.wagen.neem("pakje")
	if not Hoofd.rust: await _doek(0.0, 0.25)
	bezig = false

func _doek(naar: float, s: float) -> void:
	await create_tween().tween_property(_wit, "color:a", naar, s).finished

## Een ballon onder het rijden: niemand hoeft ervoor te stoppen. Hij blijft een tel per woord staan.
func _op_roep(bord: String) -> void:
	var zinnen: Array = invoer.get("meeroep", {}).get(bord, [])
	if not zinnen.is_empty(): _roep_los(zinnen[0])

func _roep_los(rij: Variant) -> void:
	if Hoofd.rust: return
	var z: Dictionary = (Verhaal.nu.afl.zinnen([rij])[0] if Verhaal.nu != null and Verhaal.nu.afl != null else {"tekst": rij[3], "wie": rij[1]})
	_riep_wie = str(z.get("wie", "")) if berg.wagen.rijder(str(z.get("wie", ""))) != null else "speler"
	if _riep_wie != "speler": Geluid.stem(str(z.get("id", "")))
	if _riep != null and is_instance_valid(_riep): _riep.queue_free()
	var onder := _riep_wie != "speler" and not Hoofd.boek      # wie op de lange slee roept heeft zijn ballon onder de baan: daar zit niemand
	_riep = Ballon.maak(_over_regels(str(z["tekst"]), minf(250.0, size.x - 80.0)), 0.25, onder)
	_riep.links = Hoofd.boek
	if Hoofd.boek: strook.koppen.zegt(_riep_wie, str(z.get("gevoel", "blij")))
	_riep.mouse_filter = MOUSE_FILTER_IGNORE
	(_riep.get_child(0) as Label).autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(_riep)
	_riep.reset_size()
	var b := _riep
	b.pivot_offset = Vector2(40, 0 if onder else 40)
	b.scale = Vector2(0.3, 0.3)
	create_tween().tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wacht(1000.0 * str(z["tekst"]).split(" ").size())
	if is_instance_valid(b): b.queue_free()

## Een zin over regels die ongeveer even lang zijn en nooit breder dan `ruim`.
static func _over_regels(tekst: String, ruim: float) -> String:
	var maat := func(t: String) -> float: return Stijl.LEES.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, Stijl.maat_dier()).x
	var heel: float = maat.call(tekst)
	if heel <= ruim * 0.75: return tekst
	var beste := ""                                            # het liefst tussen twee zinnen
	var scheef := INF
	for i in range(1, tekst.length() - 1):
		if tekst[i] != " " or not tekst[i - 1] in ".!?": continue
		var a: float = maat.call(tekst.left(i))
		var b: float = maat.call(tekst.substr(i + 1))
		if maxf(a, b) <= ruim and absf(a - b) < scheef:
			scheef = absf(a - b)
			beste = tekst.left(i) + "\n" + tekst.substr(i + 1)
	if beste != "": return beste
	var doel := heel / ceilf(heel / ruim) * 1.12
	var uit := ""
	var regel := ""
	for w: String in tekst.split(" "):
		if regel != "" and maat.call(regel + " " + w) > minf(ruim, doel):
			uit += regel + "\n"
			regel = w
		else: regel += (" " if regel != "" else "") + w
	return uit + regel

func _zeg(zinnen: Array) -> void:
	if zinnen.is_empty(): return
	var was := deel
	deel = "praat"
	if Verhaal.nu != null and Verhaal.nu.afl != null: zinnen = Verhaal.nu.afl.zinnen(zinnen)
	await strook.zeg(zinnen.map(func(z: Variant) -> Dictionary:             # een losse ballon wijst naar wat er roept; `namen` zegt wie dat is
		var d: Dictionary = SpelStrook.Gesprek.regel(z)
		if d["wie"] == "": PratendPortret.figuren["roep"] = {"naam": invoer.get("namen", {}).get(d["id"], "")}
		return d.merged({"wie": "roep"}, true) if d["wie"] == "" else d))
	deel = was

## De eerste keer alles, daarna om en om een zin: dezelfde twee ballonnen bij elke rit gaan vervelen.
func _om_en_om(zinnen: Array) -> Array:
	var n := int(_gezegd.get("terug", 0)) if _gezegd.get("terug") is int else 0
	_gezegd["terug"] = n + 1
	return zinnen if n == 0 or zinnen.is_empty() else [zinnen[(n - 1) % zinnen.size()]]

func vondsten() -> Array: return gevonden.map(func(e: String) -> String: return "slee/" + e)

func toestand() -> Dictionary:
	return {"gehad": gehad.duplicate(), "gevonden": gevonden.duplicate(), "omwegen": omwegen, "ritten": ritten, "gezegd": _gezegd.keys(), "kort": kort.duplicate(), "aan": _aan}

# ------------------------------------------------------------------ de lange slee: twee roepen, een krijgt zijn zin

## Alleen het hele dal in een sleep heeft muziek, en nooit terwijl het kind leest.
func _muziek(aan: bool) -> void:
	if invoer.has("lang"): Geluid.muziek("sleebellen" if aan else "vanzelf")

func _roep(paar: Array) -> void:
	strook.wijs = Callable()                          # nu groot in beeld
	strook.groot = true
	for b: Array in paar: await _zeg(invoer["roept"].get(b[0], []))
	strook.groot = false
	strook.wijs = _mond_van

func _wint(paar: Array, i: int) -> void:
	strook.wijs = Callable()
	strook.groot = true
	await _zeg(invoer["wint"].get(paar[i][0], []))
	await _zeg(invoer.get("verliest", {}).get(paar[1 - i][0], []))
	strook.groot = false
	strook.wijs = _mond_van

# ------------------------------------------------------------------ een tik op een bord, en op wat er langs de baan staat

## De twee borden zelf zijn ook te tikken: is het kind aan het tikken, dan is dat kiezen; leest het voor, dan wiebelt het bord en ligt zijn zin even voor.
func _maak_bordknop(i: int) -> void:
	var k := Button.new()
	k.name = "bord%d" % (i + 1)
	for s: String in ["normal", "hover", "pressed", "focus", "disabled"]: k.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	k.z_index = 4065
	k.hide()
	k.pressed.connect(func() -> void:
		berg.borden[i]["wip"] = 0.35
		Geluid.speel("klop")
		if not strook.leest(): return
		if strook.ronde.fase == "tikken": strook.ronde.tik_zin(i)
		else: strook.ronde.wijs_aan(i))
	add_child(k)
	_bordknop.append(k)

func _leg_bordknoppen() -> void:
	for i in _bordknop.size():
		var k := _bordknop[i]
		k.visible = _vraagt and strook.leest() and berg.borden.size() > i and berg.borden[i].has("vlak")
		if not k.visible: continue
		var r: Rect2 = berg.borden[i]["vlak"]
		if Hoofd.boek: r = r.intersection(Rect2(0, 0, 270, 360))      # nooit over de kaartjes op de andere bladzij
		k.position = r.position * _p
		k.size = r.size * _p
		k.visible = k.position.y + 44.0 < strook.bovenkant()

# ------------------------------------------------------------------ het briefje

## Eerst leest het kind het, regel voor regel. Daarna vliegt het naar zijn knopje.
func _lees_briefje() -> void:
	deel = "briefje"
	_brief.hide()
	await strook.vraag(invoer["briefje"].map(func(r: Array) -> Array: return [r[0], r[1]]), {"samen": true})
	_gezegd["briefje"] = true
	bewaar.emit(toestand())
	_brief.show()
	Geluid.speel("papier")
	if not Hoofd.rust: create_tween().tween_property(_brief_knop, "scale", Vector2.ONE, 0.4).from(Vector2(2.6, 2.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _maak_briefje() -> void:
	_brief = preload("res://schermen/slee/briefje.gd").new()
	_brief.set("regels", invoer["briefje"].map(func(r: Array) -> String: return r[1]))
	add_child(_brief)
	_brief.z_index = 4070
	_brief_knop = _brief.get("knop")
	_leg_briefje()

# ------------------------------------------------------------------ hulp

func geef_hint() -> void:
	var nr := mini(hint_nr + 1, 3)
	if hints.is_empty() or _toont or strook.zegt(): return
	if nr == 2 and _brief != null and deel == "kiest": _brief.call("open", weg.size())
	if nr == 3:
		_wijst_straks = true
		if deel == "kiest": _wijs_bord()
	await super()

## Het maatje wijst het goede bord aan. Vroeg het kind erom terwijl er nog geen bord was, dan bij het eerste dat komt.
func _wijs_bord() -> void:
	if not _wijst_straks: return
	_wijst_straks = false
	if _brief != null: _brief.call("dicht")              # nu gaat het om het bord zelf
	berg.wijst = maxi(Regels.goed_bord(invoer, weg) - 1, 0)
	berg.wagen.maatje.doe("wijs", 6.0)

## Bij de derde hint staat er een pijl bij het bord, en ook bij het kaartje dat erbij hoort.
func _leg_pijl() -> void:
	var aan := berg.wijst >= 0 and strook.leest() and strook.ronde != null and strook.ronde.kaarten.get_child_count() > berg.wijst
	_pijl.visible = aan
	if not aan: return
	var k := strook.ronde.kaarten.get_child(berg.wijst) as Control
	_pijl.position = k.global_position - global_position + Vector2(k.size.x - 14.0 + 3.0 * sin(Time.get_ticks_msec() / 160.0), k.size.y * 0.5)

func doe_voor() -> void:
	if _hangt: _op_hop(-1.0)

func zet() -> Dictionary:
	if bezig: return {}
	if vrij and ritten > 1: return {"tik": "klaar"}
	match deel:
		"hangt": return {"tik": "hop"} if _hangt else {}
		"briefje": return {"lees": strook.eerste_regel()} if strook.leest() else {}
		"kiest": return {"lees": maxi(1, Regels.goed_bord(invoer, weg))} if strook.leest() else {}
	return {}

func omweg() -> Dictionary:
	if bezig or deel != "kiest" or not strook.leest() or omwegen >= Regels.OMWEG_KEER: return {}
	var n := Regels.omweg(invoer, weg)
	return {"lees": n} if n > 0 else {}

# ------------------------------------------------------------------ geluid is ook een hop

func _luister() -> void:
	if not Oor.te_kiezen() or not Oor.kan() or Oor.liever_tikken() or not bool(Staat.instelling("mic_gevraagd", false)) and Brug.uit_adres("oor") != "nep": return
	_ruis = 0.04
	if not Oor.tussenstand.is_connected(_op_geluid): Oor.tussenstand.connect(_op_geluid)
	Oor.luister(["Hop!"], {"maxS": 5.0})

func _op_geluid(st: Dictionary) -> void:
	if not _hangt: return
	var sterk: float = st["sterkte"]
	if st["praat"] or sterk > maxf(0.06, _ruis * 3.5): _op_hop.call_deferred(clampf(sterk * 1.6, 0.15, 1.0))
	_ruis = clampf(sterk, 0.005, _ruis * 1.02)

func _zwijg() -> void:
	if Oor.tussenstand.is_connected(_op_geluid):
		Oor.tussenstand.disconnect(_op_geluid)
		Oor.stop()

func _exit_tree() -> void:
	_zwijg()
	_muziek(false)

# ------------------------------------------------------------------ elk beeld

## Waar iemand die praat in beeld staat: daar wijst de punt van de ballon heen.
func _mond_van(wie: String) -> float:
	if einde != null: return einde.mond(wie).x * _p
	if wie == "dot" and not _dot.is_empty(): return berg.plek(_dot["s"]).x * _p + 20.0
	var r := berg.wagen.rijder("maatje" if wie == "komma" or bool(PratendPortret.figuren.get(wie, {}).get("volgt", false)) else wie)
	return (berg.plek(berg.s).x + (r.a * 2.0 if r != null else 0.0)) * _p

func _process(delta: float) -> void:
	super(delta)
	if berg == null: return
	berg.tempo = 0.0 if strook.zegt() else 1.0 if ritten < 2 else 1.22          # de tweede keer ken je de berg al
	berg.vrij_y = strook.bovenkant() / _p
	if einde != null:                                     # een laag scherm (tablet 3:4): de plaat schuift omhoog tot wie er is boven het blad staat
		var op := clampf(einde.laag() * _p - strook.bovenkant(), 0.0, maxf(0.0, 360.0 * _p - strook.bovenkant()))
		einde.position.y = -op if Hoofd.rust else lerpf(einde.position.y, -op, 1.0 - exp(-7.0 * delta))
	if _hangt:
		_hang_t += delta * berg.tempo
		berg.kantel = 0.16 * sin(_hang_t * 5.2) * (0.6 + 0.4 * sin(_hang_t * 1.7)) + 0.05
		var klaar_om := VANZELF + (0.6 if Oor.bezig() else 0.0)
		if _hang_t > klaar_om and not Hoofd.rust and Oor.nu != "vraagt":
			_hangt = false
			_verder.emit()
	_leg_bordknoppen()
	_leg_pijl()
	if _riep != null and is_instance_valid(_riep):
		_riep.visible = berg.visible and not strook.bezig()
		var r := berg.wagen.rijder(_riep_wie)
		var boven := (berg.plek(berg.s) + Vector2(-44, -88)) * _p
		if Hoofd.boek:                                           # op de rechterbladzij, boven het vel, net zo hoog als wie het roept
			var y := (berg.plek(berg.s + (r.a * 2.0 if r != null else 0.0)).y - 40.0) * _p
			var top := Hoofd.randen[1] + 84.0
			_riep.position = Vector2(bladzij_rechts().position.x + 14.0, clampf(y - _riep.size.y * 0.5, top, maxf(top, bladzij_rechts(true).position.y - _riep.size.y - 14.0))).round()
			_riep.punt = clampf((y - _riep.position.y) / maxf(1.0, _riep.size.y), 0.3, 0.7)
			var kop := strook.koppen.midden(_riep_wie)
			if strook.koppen.staan:                              # staat hij groot op de bladzij, dan hangt zijn ballon boven zijn kop
				_riep.links = kop < 0.0
				_riep.position = Vector2(bladzij_rechts().position.x + 14.0, Hoofd.randen[1] + 78.0)
				if kop >= 0.0:
					_riep.position.x = bladzij_rechts().position.x + clampf(kop - _riep.size.x * 0.5, 14.0, maxf(14.0, bladzij_rechts().size.x - _riep.size.x - 14.0))
					_riep.punt = clampf((bladzij_rechts().position.x + kop - _riep.position.x) / _riep.size.x, 0.08, 0.92)
			if _riep.visible: strook.koppen.boven = _riep.position.y + _riep.size.y + 14.0
		elif r != berg.wagen.speler:
			var bij := berg.plek(berg.s + r.a * 2.0, 26.0) * _p           # net onder de slee, met de punt naar wie het roept
			_riep.position = Vector2(clampf(bij.x - 0.25 * _riep.size.x, 16.0, maxf(16.0, size.x - _riep.size.x - 16.0)), bij.y + 14.0)
			_riep.punt = clampf((bij.x - _riep.position.x) / maxf(1.0, _riep.size.x), 0.08, 0.92)
		else: _riep.position = Vector2(clampf(boven.x, 16.0, maxf(16.0, size.x - _riep.size.x - 16.0)), maxf(boven.y - _riep.size.y, Hoofd.randen[1] + 78.0 if boven.x < 90.0 else Hoofd.randen[1] + 8.0))
	_knijp = maxf(0.0, _knijp - delta)
	_hop.visible = deel in ["glijdt", "hangt"] and not strook.bezig()
	var t := Time.get_ticks_msec() / 1000.0
	_hop.scale = Vector2.ONE * (0.92 if _knijp > 0.0 else 1.0 + (0.05 * absf(sin(t * 5.0)) if _hangt else 0.0))
	_hop.modulate = Color.WHITE if _hangt else Color(1, 1, 1, 0.82)
	if berg.stand == "glij" and berg.tempo > 0.0 and not berg.in_de_lucht() and berg.visible:       # de ijzers
		_glijdt_t -= delta
		if _glijdt_t <= 0.0:
			_glijdt_t = 1.0
			Geluid.speel("slee_rijp" if berg.s > berg.rijp_van else "slee_glij", lerpf(-14.0, -4.0, clampf(berg.v / 300.0, 0.0, 1.0)))
	else: _glijdt_t = 0.0

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if not strook.zegt() and berg.visible: berg.tik(e.position / _p)
		_op_hop(-1.0)
