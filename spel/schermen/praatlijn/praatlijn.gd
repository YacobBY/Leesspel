# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelvorm
## De praatlijn, de speelvorm van aflevering 2. Een lege paal laat een woord vallen; zit er een dier op, dan zegt dat de zin door, op zijn eigen manier. Wie
## luistert doet precies wat hij hoort. Er is geen fout: elke uitkomst is een grap, en een ervan brengt het verhaal verder.
##
## Een beurt: het kind leest de zin (elk woord springt in het blikje), tikt koppen aan (die springen op de palen; slepen mag ook), tikt op het blikje, leest
## bij elk dier wat dat ervan maakt, en ziet wat er dan gebeurt. Daarna staat alles weer klaar en wisselt het kind.
##   regels.gd     de zinnen, de kwalen en de oplossing, zonder beeld        bank.gd       de koppen onderin
##   toneel.gd     de palen, de draad en de dieren                           zegwolk.gd    de ballon van een dier
##   perron.gd, boomhut.gd    wie er luistert, en alles wat die kan horen
## De invoer (`in`) staan in de tekening van aflevering 2, hoofdstuk 6. Drie vormen: met `uit` in `doet` een puzzel, met `na` klaar na zoveel keer sturen,
## met `kies` eindeloos (dan hoort er `vrij` bij, en de knop `klaar`).

const Regels := preload("res://schermen/praatlijn/regels.gd")
const Toneel := preload("res://schermen/praatlijn/toneel.gd")
const Bank := preload("res://schermen/praatlijn/bank.gd")
const Zegwolk := preload("res://schermen/praatlijn/zegwolk.gd")
const TONELEN := {"perron": "res://schermen/praatlijn/perron.gd", "boomhut": "res://schermen/praatlijn/boomhut.gd"}
const GRENS := 9.0                       ## zoveel eenheden mag een vinger schuiven en het is nog een tik

signal _verder()
signal _keus(wat: String)                ## "stuur", "andere" of "klaar"

var toneel: Toneel
var bank: Bank

## `deel` (van Speelvorm): zeg, lees, zet, reis, wolk, toon, af. Alleen in `zet` mag het kind schuiven; zie _fase().
var _zin_nr := -1
var _ronde := 0                          ## bij het vrije spelen: welke drie kaartjes
var _keren := 0                          ## zoveel keer gestuurd met een dier
var _geweest: Array = []                 ## welke dieren al iets doorzeiden
var _onthoud := ""
var _gezegd := {}                        ## wat het maatje maar een keer zegt
var _wolk: Ballon
var _wolk_bij := Callable()              ## waar de punt van de ballon heen wijst, op het toneel
var _druk := {}                          ## de vinger: {wat, van, dier, paal, zweef}
var _verder_tot := 0

func bouw() -> void:
	for e in Regels.keur(invoer): push_error("praatlijn: " + e)
	var lucht := ColorRect.new()
	lucht.color = Stijl.ROOM
	lucht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lucht)
	lucht.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	toneel = (load(TONELEN[invoer["achter"]]) as GDScript).new()
	maak_raam().add_child(toneel)
	add_child(toneel.vlucht)
	toneel.bouw({"palen": invoer["palen"], "achter": invoer["achter"], "speler": speler, "maatje": maatje,
		"kleur": str(wereld.get("gegevens").get("tijd", {}).get("kleur", "")) if wereld != null else "",
		"donker": invoer["doet"].any(func(r: Dictionary) -> bool: return r.get("toon") == "lamp_1")})
	if invoer.has("kies"): toneel.call("zonder_bal")
	bank = Bank.new()
	bank.vrij = vrij
	vang_rechts()
	add_child(bank)
	bank.zet(invoer["dieren"])
	bank.toon("")
	bank.verder.connect(_op_verder)
	bank._andere.pressed.connect(func() -> void: _kies("andere"))
	bank._klaar.pressed.connect(func() -> void: _kies("klaar"))
	strook.wijs = func(wie: String) -> float: return _op_scherm(toneel.maatje.position if _is_maatje(wie) else toneel.mond()).x
	strook.woord.connect(_op_woord)
	resized.connect(_leg)
	_leg()
	_hervat()

func _exit_tree() -> void:
	Toneel._verf = null
	Platen.vergeet_vel("lijn")                              # vijf vellen, samen 5 MB: buiten de lijn kijkt er niemand naar

func _leg() -> void:
	var s := maxf(0.01, get_viewport().get_final_transform().get_scale().x)
	if Hoofd.boek:                                             # het toneel is de hele linkerbladzij, de koppen liggen op de rechter
		bank.set_anchors_preset(Control.PRESET_TOP_LEFT)
		bank.position = bladzij_rechts().position
		bank.size = bladzij_rechts().size
		bank.leg()
		toneel.leg(size.x, size.y, s, Toneel.MAAT.y)
		return
	bank.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bank.leg()
	strook.toneel = bank.bovenkant() * 270.0 / size.x          # de twee vellen beginnen op dezelfde hoogte
	toneel.leg(size.x, bank.bovenkant() + 4.0, s)

## In het boek hangt daar de ballon met wat een dier ervan maakt: zolang zakken de koppen weg.
func kop_vrij() -> bool: return _wolk == null and not deel in ["reis", "wolk"]

func gedraaid() -> void: _leg()

## Waar een kop ligt, in de maat van de vorm.
func _kop(dier: String) -> Vector2: return bank.position + bank.midden(dier)

func _is_maatje(wie: String) -> bool:
	return wie == "komma" or bool(PratendPortret.figuren.get(wie, {}).get("volgt", false))

func _op_scherm(q: Vector2) -> Vector2:
	return toneel.position + q * toneel.scale

func _op_toneel(q: Vector2) -> Vector2:
	return (q - toneel.position) / toneel.scale

# ------------------------------------------------------------------ het verloop

func speel() -> void:
	strook.zet_hint(false)
	if _zin_nr < 0 and _ronde == 0 and not invoer.get("begin", []).is_empty(): await _zeg(invoer["begin"])
	while is_inside_tree():
		if _zin_nr < 0: await _lees()
		if Regels.toont_leeg(invoer) and not _gezegd.has("leeg"): await _over_de_lege_paal()
		var wat := await _zet()
		match wat:
			"klaar":
				_klaar("goed")
				return
			"andere":
				_zin_nr = -1
				_ronde += 1
				_ruim_palen()
			"stuur": if await _stuur(): return

func _fase(naam: String) -> void:
	deel = naam
	bezig = naam in ["reis", "toon", "af"]

## Uit een vorige keer: de zin zit al in het blikje, en wie erop stond staat er weer.
func _hervat() -> void:
	if oud.is_empty(): return
	_zin_nr = int(oud.get("zin", -1))
	_ronde = int(oud.get("ronde", 0))
	_keren = int(oud.get("keren", 0))
	pogingen = _keren if Regels.puzzel(invoer) else 0
	_geweest = oud.get("geweest", []).duplicate()
	bank.gezien = _geweest.duplicate()
	_onthoud = str(oud.get("onthoud", ""))
	for s in oud.get("gezegd", []): _gezegd[s] = true
	if _zin_nr < 0: return
	bank.zet_zin(Regels.zin(invoer["zinnen"][_zin_nr]))
	var op: Array = oud.get("palen", [])
	for i in mini(op.size(), toneel.aantal): if op[i] in invoer["dieren"]:
		bank.zet_weg(op[i], true)
		toneel.zet_neer(i, op[i], _plaat_van(op[i]))

func toestand() -> Dictionary:
	return {"zin": _zin_nr, "ronde": _ronde, "keren": _keren, "geweest": _geweest.duplicate(), "onthoud": _onthoud, "gezegd": _gezegd.keys(),
		"palen": _rijtje()}

func _rijtje() -> Array:
	return range(toneel.aantal).map(toneel.dier_op)

func _zeg(zinnen: Array) -> void:
	if zinnen.is_empty(): return
	_fase("zeg")
	bank.toon("reis" if _zin_nr >= 0 else "")              # onder de ballonnen: nooit een leeg gat onderin
	var rij: Array = []
	for z: Variant in zinnen:                              # praat het maatje na een ander, dan gaat het over het geheel: de paal, de maan, het blad op de grond
		if _is_maatje(_wie_zegt(z)) and not rij.is_empty() and not _is_maatje(_wie_zegt(rij[-1])):
			await strook.zeg(rij)
			rij = []
		if rij.is_empty() and _is_maatje(_wie_zegt(z)): toneel.kijk()
		rij.append(z)
	await strook.zeg(rij)

static func _wie_zegt(z: Variant) -> String:
	return str(z["wie"] if z is Dictionary else z[1])

## De zin voorlezen, of woord voor woord aantikken; bij het vrije spelen eerst kiezen.
func _lees() -> void:
	_fase("lees")
	bank.toon("")
	var nrs: Array = [0]
	if invoer.has("kies"):
		var k := int(invoer["kies"])
		nrs = range(k).map(func(i: int) -> int: return (_ronde * k + i) % invoer["zinnen"].size())
	var u: Dictionary = await strook.vraag(nrs.map(func(i: int) -> String: return Regels.zin(invoer["zinnen"][i])),
		{"per_woord": nrs.size() == 1, "ids": nrs.map(func(i: int) -> String: return invoer["zinnen"][i]["id"])})
	_zin_nr = nrs[int(u["keuze"])]
	bank.zet_zin(Regels.zin(invoer["zinnen"][_zin_nr]))
	bank.toon("reis")
	bewaar.emit(toestand())                                # de zin zit erin: wie nu wegloopt hoeft hem niet nog eens te lezen
	toneel.maatje.hup(6.0)
	await toneel.wacht(0.35)

func _op_woord(zin: int, nr: int, _gehoord: bool) -> void:
	var van := Vector2(40.0 + 24.0 * nr, size.y - 150.0)
	if strook.ronde != null: van = (strook.ronde.kaarten.get_child(zin) as LeesKaart).zin.woord_vlak(nr).get_center() - global_position
	toneel.woord_erin(_op_toneel(van))

## De eerste keer in de boomhut: er staat nog niemand op de paal.
func _over_de_lege_paal() -> void:
	var l: Dictionary = invoer["leeg"]
	bank.toon("reis")
	toneel.klaar_om = true
	_fase("zet")
	strook.zet_hint(false)
	await _keus
	_fase("reis")
	await toneel.start()
	for i in toneel.aantal:
		await toneel.rijd(i)
		await toneel.laat_vallen(i, str(l["valt"]))
	await toneel.rijd(toneel.aantal)
	await toneel.aan()
	await _wolk_op(str(l["hoort"]), [], "", toneel.mond, str(invoer["luistert"]), "denkt")
	_fase("toon")
	await toneel.toon(str(l["toon"]), [], invoer["zinnen"][0])
	await _zeg(l.get("zeg", []))
	_gezegd["leeg"] = true
	toneel.ruim_blad()
	toneel.kijk()
	await toneel.herstel()
	bewaar.emit(toestand())

func _zet() -> String:
	_fase("zet")
	bank.toon("koppen")
	if not _gezegd.has("groet"):
		_gezegd["groet"] = true
		bank.groet()
	strook.zet_hint(not hints.is_empty())
	toneel.kies = true
	_kijk_vol()
	return await _keus

func _kijk_vol() -> void:
	toneel.klaar_om = deel == "zet" and not toneel.bezet.has(null)

## De zin gaat op reis. true = het spel is uit.
func _stuur() -> bool:
	strook.zet_hint(false)
	bank.toon("reis")
	toneel.kies = false
	_fase("reis")
	var rijtje := _rijtje()
	var u := Regels.stuur(invoer, invoer["zinnen"][_zin_nr], rijtje)
	await toneel.start()
	for i in toneel.aantal:
		await toneel.rijd(i)
		await toneel.erin(i)
		var voor: Dictionary = u["zinnen"][i]
		var na: Dictionary = u["zinnen"][i + 1]
		if not rijtje[i] in bank.gezien: bank.gezien.append(rijtje[i])
		toneel.bezet[i].doe("praat")
		await _wolk_op(Regels.tekst(na), Regels.anders(voor, na), Regels.weg(voor, na), func() -> Vector2: return toneel.bezet[i].position + Vector2(-6, -44 if rijtje[i] != "dommel" else -30), rijtje[i], "blij")
		toneel.eruit(i)
	await toneel.rijd(toneel.aantal)
	await toneel.aan()
	_fase("toon")
	for v: Dictionary in invoer.get("vooraf", []):
		if not Regels.klopt(v.get("als", []), u["merk"]): continue
		await toneel.toon(str(v["toon"]), u["merk"], invoer["zinnen"][_zin_nr])
		if v.has("roep"): await _wolk_op(str(v["roep"][1]), [], "", Callable(toneel, "kuikenmond"), "", "")
	var r: Dictionary = u["regel"]
	_fase("toon")
	await toneel.toon(str(r["toon"]), u["merk"], invoer["zinnen"][_zin_nr])
	await _zeg(r.get("zeg", []))
	_keren += 1
	for d: String in rijtje: if not d in _geweest: _geweest.append(d)
	if r.has("onthoud"): _onthoud = str(r["onthoud"])
	if r.has("uit"):
		_klaar(str(r["uit"]))
		return true
	_fase("toon")
	toneel.kijk()
	await toneel.herstel()
	if invoer.has("na") and _keren >= int(invoer["na"]):
		await _zeg(invoer.get("slot", []))
		_klaar(_onthoud if _onthoud != "" else "goed")
		return true
	if Regels.puzzel(invoer) and not _gezegd.has("wissel") and invoer.has("wissel"):
		_gezegd["wissel"] = true
		await _zeg(invoer["wissel"])
	_fase("zet")                                           # na drie keer komt hier vanzelf de eerste hint
	await poging(not Regels.puzzel(invoer))
	return false

func _klaar(uitkomst: String) -> void:
	_fase("af")
	toneel.klaar_om = false
	await toneel.wacht(0.7)
	if is_inside_tree(): af(uitkomst)

# ------------------------------------------------------------------ de ballon van een dier

## Hangt een ballon boven een punt op het toneel en wacht op `verder`: de knop, of een tik naast de woorden. Een tik op een woord, ook van de zin onderin, spelt het.
func _wolk_op(tekst: String, anders: Array, weg: String, waar: Callable, wie: String, gevoel: String) -> void:
	_fase("wolk")
	_wolk = Zegwolk.maak_wolk(tekst, Array(anders, TYPE_BOOL, "", null), weg, _wolk_breed())
	_wolk_bij = waar
	add_child(_wolk)
	move_child(_wolk, strook.get_index())
	_hang_wolk()
	_wolk.open()
	Geluid.speel("kaartje")
	if wie != "": Geluid.dier(wie, gevoel, tekst.split(" ").size())
	bank.toon_verder(true)
	_verder_tot = Time.get_ticks_msec() + (0 if Hoofd.rust else 350)          # een dubbele tik slaat geen ballon over
	await _verder
	Geluid.zwijg()
	bank.toon_verder(false)
	Voorzeg.stop_nu()
	_fase("reis")
	var w := _wolk
	_wolk = null
	await w.dicht()

func _wolk_breed() -> float: return size.x - 20.0 if not Hoofd.boek else bank.size.x - 24.0

func _hang_wolk() -> void:
	var bij := _op_scherm(_wolk_bij.call())
	_wolk.pas(_wolk_breed())
	_wolk.links = Hoofd.boek
	if Hoofd.boek:                                             # boven het vel, naast wie het zegt: daar leest het kind hem, met de zin van daarnet eronder
		var top := veilig().position.y + 74.0
		_wolk.position = Vector2(bank.position.x + 12.0, clampf(bij.y - _wolk.size.y * 0.5, top, maxf(top, bank.bovenkant() - 14.0 - _wolk.size.y))).round()
		_wolk.punt = clampf((bij.y - _wolk.position.y) / _wolk.size.y, minf(0.5, 18.0 / _wolk.size.y), maxf(0.5, 1.0 - 18.0 / _wolk.size.y))
		return
	var y := maxf(veilig().position.y + 4.0, bij.y - _wolk.size.y - 12.0)
	var rechts := 10.0 if y > veilig().position.y + 54.0 else 60.0          # bovenin staat de knop om weg te gaan
	var x := clampf(bij.x - _wolk.size.x * 0.4, 10.0, maxf(10.0, size.x - rechts - _wolk.size.x))
	_wolk.position = Vector2(x, y).round()
	_wolk.punt = clampf((bij.x - x) / _wolk.size.x, 0.08, 0.92)

func _op_verder() -> void:
	if deel != "wolk" or Time.get_ticks_msec() < _verder_tot: return
	Geluid.speel("tik")
	_verder.emit()

# ------------------------------------------------------------------ dieren zetten

func _kies(wat: String) -> void:
	if deel != "zet": return
	Geluid.speel("kies")
	_fase("reis")
	_keus.emit(wat)

func _tik_kop(dier: String) -> void:
	if deel != "zet" or not bank.toon_koppen: return
	var al := _paal_van(dier)
	if al >= 0:                                          # hij zit al op een paal: dan komt hij terug
		_haal_af(al)
		return
	var i := toneel.bezet.find(null)
	if i < 0 and toneel.aantal == 1:                     # op de enige paal lost de een de ander af
		_haal_af(0)
		i = 0
	if i < 0:                                            # vol: hij springt op, kijkt, en valt terug. De twee op de palen zwaaien
		Geluid.speel("boing")
		bank.wip(dier, 26.0)
		for d: Toneel.Pop in toneel.bezet:
			d.even("wuif", 0.9)
			d.hup(3.0)
		strook.zeg(invoer.get("vol", {}).get("zeg", []))      # en het maatje zegt hoe je wisselt
		return
	_zet_op(i, dier, _op_toneel(_kop(dier)))

func _zet_op(i: int, dier: String, van: Vector2) -> void:
	bank.zet_weg(dier, true)
	toneel.klim(i, dier, _plaat_van(dier), van)
	_kijk_vol()
	bewaar.emit(toestand())

func _haal_af(i: int) -> void:
	var dier := toneel.dier_op(i)
	if dier == "": return
	toneel.stap_af(i, _op_toneel(_kop(dier)))
	bank.zet_weg(dier, false)
	bank.wip(dier)
	_kijk_vol()
	bewaar.emit(toestand())

func _ruim_palen() -> void:
	for i in toneel.aantal: _haal_af(i)

func _paal_van(dier: String) -> int:
	for i in toneel.aantal: if toneel.dier_op(i) == dier: return i
	return -1

static func _plaat_van(dier: String) -> String:
	const ANDERS := {"flap": "hond@postbode", "bol": "kangoeroe@bakker", "knol": "konijn@knol", "roest": "vos@schipper", "olifant": "olifant", "dons": "gans@dons", "dommel": "poes@dommel"}
	return str(PratendPortret.figuren.get(dier, {}).get("plaat", ANDERS.get(dier, dier)))

## Op het blikje.
func _tik_blik() -> void:
	toneel.knijp_blik()
	if deel != "zet":
		Geluid.speel("tring")
		return
	if toneel.bezet.has(null) and bank.toon_koppen:
		Geluid.speel("glas")
		toneel.tokkel(30.0)
		if not _gezegd.has("leeg"):
			_gezegd["leeg"] = true
			strook.zeg(Regels.vol(invoer))
		else:
			strook.zeg([Regels.vol(invoer)[-1]])
			for d: String in invoer["dieren"]: if _paal_van(d) < 0: bank.wip(d, 8.0)
		return
	_kies("stuur")

## De derde hint: het maatje zet het hele rijtje neer. Sturen doet het kind zelf.
func doe_voor() -> void:
	var naar := Regels.doel(invoer, _geweest)
	while deel == "zet":
		var t := Regels.tik(_rijtje(), naar)
		if t == "stuur": break
		_doe_tik(t)
		await toneel.wacht(0.5)

# ------------------------------------------------------------------ de vinger

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _neer(e.position)
		else: _los(e.position)
	elif e is InputEventMouseMotion and not _druk.is_empty(): _sleep(e.position)

func _wat_op(q: Vector2) -> String:
	var kop := bank.kop_op(q - bank.position)
	if kop != "": return "kop_" + kop
	var v := _raakvlakken()
	for n: String in v: if (v[n] as Rect2).has_point(q): return n
	return ""

func _neer(q: Vector2) -> void:
	if deel == "wolk":
		_op_verder()
		return
	if strook.bezig():
		strook.tik()
		return
	_druk = {"wat": _wat_op(q), "van": q, "sleept": false}

func _sleep(q: Vector2) -> void:
	if not _druk["sleept"]:
		if q.distance_to(_druk["van"]) < GRENS or deel != "zet" or not bank.toon_koppen: return
		var wat: String = _druk["wat"]
		var dier := wat.trim_prefix("kop_") if wat.begins_with("kop_") else toneel.dier_op(int(wat.right(1)) - 1) if wat.begins_with("paal") else ""
		if dier == "": return
		_druk["sleept"] = true
		_druk["dier"] = dier
		_druk["paal"] = _paal_van(dier)
		if _druk["paal"] >= 0:
			var op: Toneel.Pop = toneel.bezet[_druk["paal"]]
			toneel.bezet[_druk["paal"]] = null
			op.queue_free()
			toneel.schok(_druk["paal"], -0.6)
		var z := Toneel.Pop.new()
		z.zet(_plaat_van(dier), "schrik", 0)
		z.z_index = 5
		toneel.zweeft(z)
		_druk["zweef"] = z
		bank.zet_weg(dier, true)
		Geluid.speel("zoef")
		_kijk_vol()
	var z: Node2D = _druk["zweef"]
	z.position = _op_toneel(q) + Vector2(0, 14)

func _los(q: Vector2) -> void:
	var d := _druk
	_druk = {}
	if d.is_empty(): return
	if not d["sleept"]:
		if q.distance_to(d["van"]) < 40.0: _doe_tik(d["wat"])
		return
	var dier: String = d["dier"]
	var z: Node2D = d["zweef"]
	var van: Vector2 = z.position
	z.queue_free()
	var naar := -1
	for i in toneel.aantal: if absf(van.x - toneel.voet(i).x) < 36.0 and van.y > toneel.voet(i).y - 150.0 and van.y < toneel.voet(i).y + 30.0: naar = i
	if naar < 0:
		bank.zet_weg(dier, false)
		bank.wip(dier)
		Geluid.speel("zoef")
		_kijk_vol()
		return
	var ander := toneel.dier_op(naar)
	if ander != "":
		if d["paal"] >= 0:                                  # van paal naar paal: ze ruilen
			var o: Node2D = toneel.bezet[naar]
			var p := o.position
			toneel.bezet[naar] = null
			o.queue_free()
			_zet_op(d["paal"], ander, p)
		else: _haal_af(naar)
	_zet_op(naar, dier, van)

func _doe_tik(wat: String) -> void:
	if wat.begins_with("kop_"): _tik_kop(wat.trim_prefix("kop_"))
	elif wat.begins_with("paal"):
		var i := int(wat.right(1)) - 1
		if toneel.bezet[i] == null:
			toneel.schok(i, 0.8)
			Geluid.speel("tik")
		elif deel == "zet" and bank.toon_koppen: _haal_af(i)
		else: toneel.bezet[i].hup(5.0)
	elif wat == "stuur": _tik_blik()
	elif wat == "luisteraar":
		var l := toneel.luisteraar()
		if deel != "zet": return
		l.even("wuif", 1.1)
		l.hup(6.0)
		Geluid.dier(str(invoer["luistert"]), "blij", 2)
	elif wat == "maatje":
		toneel.maatje.even("juich", 0.7)
		toneel.maatje.hup(8.0)
		Geluid.speel("giechel")
	elif wat == "speler":
		toneel.speler.even("blij", 0.8)
		toneel.speler.hup(7.0)
		Geluid.dier("speler", "blij", 2)
	else:                                                   # de draad, de lucht, het gras: alles golft
		toneel.tokkel(80.0)
		Geluid.speel("touw")

## Wat er op het toneel te raken is, van voor naar achter. Ruim genoeg voor een vinger.
func _raakvlakken() -> Dictionary:
	var uit := {}
	var ruim := func(r: Rect2) -> Rect2:
		var s := Rect2(_op_scherm(r.position), r.size * toneel.scale)
		return s.grow_individual(maxf(0.0, 24.0 - s.size.x * 0.5), maxf(0.0, 24.0 - s.size.y * 0.5), maxf(0.0, 24.0 - s.size.x * 0.5), maxf(0.0, 24.0 - s.size.y * 0.5))
	uit["stuur"] = ruim.call(Rect2(toneel.blik.position + Vector2(-21, -32), Vector2(42, 46)))
	for i in toneel.aantal: uit["paal%d" % (i + 1)] = ruim.call(Rect2(toneel.voet(i) + Vector2(-24, -Toneel.PLANK - (46 if toneel.bezet[i] != null else 26)), Vector2(48, 62)))
	uit["luisteraar"] = ruim.call(toneel.luisteraar().vlak())
	uit["maatje"] = ruim.call(toneel.maatje.vlak())
	uit["speler"] = ruim.call(toneel.speler.vlak())
	return uit

func vlakken() -> Dictionary:
	var uit: Dictionary = super()
	if strook.bezig(): return uit
	var v_ := bank.vlakken()
	for n: String in v_: uit[n] = Rect2(v_[n].position + bank.position, v_[n].size)
	if deel == "zet":
		var v := _raakvlakken()
		for n: String in ["stuur", "paal1", "paal2"]: if v.has(n): uit[n] = v[n]
	return uit

## Drie zinnen om uit te kiezen maken het vel hoog: dan schuift het toneel mee omhoog, tot wie er luistert bijna de bovenrand raakt.
func _til() -> float:
	if not strook.leest() or Hoofd.boek: return 0.0
	var ruim := (toneel.luisteraar().position.y - 52.0) * toneel.p - (Toneel.VLOER * toneel.p - bank.bovenkant() - 4.0) - veilig().position.y
	return clampf(bank.bovenkant() - strook.bovenkant(), 0.0, maxf(0.0, ruim))

func _process(delta: float) -> void:
	super(delta)
	var naar := _til()
	toneel.op = naar if Hoofd.rust or absf(naar - toneel.op) < 0.4 else lerpf(toneel.op, naar, 1.0 - exp(-10.0 * delta))
	if _wolk != null: _hang_wolk()
	bank.zet_tikbaar(not strook.bezig())
	toneel.maatje.houding = "praat" if strook.praat() and _is_maatje(strook.wie()) else "rust"
	var l := toneel.luisteraar()
	if strook.praat() and strook.wie() == invoer["luistert"] and l.houding == "rust": l.even("praat", 0.3)

# ------------------------------------------------------------------ het contract

## De volgende stap van de oplossing, vanaf hoe het er nu bij staat.
func zet() -> Dictionary:
	match deel:
		"zeg", "wolk": return {"tik": "verder"}
		"lees": return {"lees": 1}
		"zet":
			if not bank.toon_koppen: return {"tik": "stuur"}
			if vrij and _keren > 0: return {"tik": "klaar"}
			return {"tik": Regels.tik(_rijtje(), Regels.doel(invoer, _geweest))}
	return {}

## De volgende tik naar een rijtje dat nog niet helpt; dat levert de mooiste grappen op.
func omweg() -> Dictionary:
	if deel != "zet" or not bank.toon_koppen or not Regels.puzzel(invoer): return {}
	return {"tik": Regels.tik(_rijtje(), Regels.mis(invoer, _keren))}

func stand() -> Dictionary:
	var uit := super()
	uit["spel"].merge({"keren": _keren, "palen": _rijtje()})
	if _wolk != null: uit["tekst"] = _wolk.tekst()
	return uit

static func keur(in_: Dictionary) -> Array[String]: return Regels.keur(in_)
static func teksten(in_: Dictionary) -> Array: return Regels.teksten(in_)
static func los_op(in_: Dictionary) -> Array: return Regels.los_op(in_)
