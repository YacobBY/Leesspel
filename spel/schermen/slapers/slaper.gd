# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een slaper: een dier uit de wereld (schermen/wereld/dier.gd) met een muts over zijn ogen en een wolkje boven zijn kop. Hier staat hoe hij beweegt;
## wat hij allemaal kan staat in kunstjes.gd, dat hierop verder bouwt. Alles met `await`; in een proef (Hoofd.rust) staat hij meteen waar hij wezen moet.
## Bewegen met gewicht: eerst door zijn knieen, dan de sprong, en bij het neerkomen nog eens.

const Spul := preload("res://schermen/slapers/spul.gd")
const Droom := preload("res://schermen/slapers/droom.gd")
const Sleeptouw := preload("res://schermen/slapers/sleeptouw.gd")
const TRAAG := 0.62                ## zo hard loopt een slaper, vergeleken met wie wakker is
const HAAST := 3.4                 ## zoveel sneller als het kind tikt

var w: Scherm                      ## de wereld
var n: Node2D                      ## het dier
var nr := 0
var figuur := ""
var spul: Spul
var droom: Droom
var touw: Sleeptouw
var bed := false
var thuis := Vector2.INF           ## de voxel waar hij nu staat te wachten
var wakker := false                ## bij het stuk: hij doet het nu met opzet, zonder muts en wolkje
var groot := false                 ## zo hard las het kind
var tempo := 1.0
var rust := "knipper"              ## zo staat hij als hij niets doet
var _bezig := 0
var _tweens: Array[Tween] = []
var _t := randf() * 6.0
var _sloef := 0.0
var _neurie := randf_range(1.0, 2.5)

func _init(wereld: Scherm, dier: Node2D, figuur_: String, nr_: int, droomt := "", wakker_ := false) -> void:
	w = wereld
	n = dier
	figuur = figuur_
	nr = nr_
	wakker = wakker_
	if wakker: return
	n.zet_wolk(false)
	n.zet_droom("")                 # muts en wolkje van de wereld of van een vorige keer: de onze luisteren
	n.zet_op("")
	spul = Spul.new(n)
	droom = Droom.new(spul, droomt)
	w.toneel().add_child(droom)
	n.set_meta("slaapspul", [spul, droom])
	sta()

func leeft() -> bool: return is_instance_valid(n) and n.is_inside_tree()
func voet() -> Vector2: return n.voet()
func bezig() -> bool: return _bezig > 0
## Een ander laat hem iets doen: 1 = het begint, -1 = het is klaar.
func druk(erbij: int) -> void: _bezig += erbij

## Wat hij onderweg kan overhouden: daarvan heeft hij er een tegelijk (kunstjes.gd, krijg_op). Wat hij van huis meenam blijft erbij.
const OVER: Array[String] = ["mus", "broek", "sneeuwmuts", "kroon", "kleed", "wol", "eend"]
func krijg(stuk: String) -> void:
	if stuk == "" or spul == null: return
	if stuk == "touw" and touw == null:
		touw = Sleeptouw.new(n)
		w.toneel().add_child(touw)
		n.set_meta("slaapspul", n.get_meta("slaapspul") + [touw])
	spul.zet(stuk, true)

func raak_kwijt(stuk: String) -> void:
	if spul != null: spul.zet(stuk, false)

func heeft(stuk: String) -> bool: return spul != null and spul.heeft(stuk)

# ------------------------------------------------------------------ de tijd

func pauze(s: float) -> void:
	if Hoofd.rust or not leeft(): return
	var t := _tween()
	t.tween_interval(s)
	await t.finished

func _tween() -> Tween:
	var t := n.create_tween()
	t.set_speed_scale(tempo)
	_tweens = _tweens.filter(func(q: Tween) -> bool: return q.is_valid())
	_tweens.append(t)
	return t

## Het kind tikt: vlug maar.
func haast() -> void:
	if _bezig == 0 or tempo == HAAST: return
	tempo = HAAST
	for t in _tweens: if t.is_valid(): t.set_speed_scale(tempo)
	n.tempo(HAAST)

# ------------------------------------------------------------------ staan

func sta(houding := "") -> void:
	if not leeft(): return
	n.houding = houding if houding != "" else rust

## Elk beeld, zolang hij niets te doen heeft: hij wiegt en neuriet.
func leef(delta: float, stil: bool) -> void:
	if not leeft() or Hoofd.rust: return
	_t += delta
	_sloef -= delta
	if n.loopt() and not wakker and _sloef < 0.0:
		_sloef = 0.95 / tempo
		Geluid.speel("sloef", -7.0)
	if _bezig > 0 or wakker: return
	var bob := roundf(sin(_t * 2.1) * 1.4) if not bed else 0.0
	n.offset_lucht = Vector2(bob, 0.0 if not bed else roundf(sin(_t * 1.3)))
	if rust == "leestA": n.houding = "leestA" if fmod(_t, 2.6) < 1.7 else "leestB"
	_neurie -= delta
	if _neurie < 0.0 and not stil:
		_neurie = randf_range(3.2, 5.0)
		if bed: return
		w.deeltjes().strooi("noot", voet() + spul.punt("kop") + Vector2(0, -8), 2, 5.0)
		Geluid.speel("neurie", -10.0)

# ------------------------------------------------------------------ lopen

## Schuifelen naar een staplek of een voxel. Geeft false als hij er niet kwam.
func loop(naar: Variant, traag := TRAAG) -> bool:
	if not leeft(): return false
	var doel: Vector2 = plek(naar)
	if doel == Vector2.INF: return false
	return await langs(w.route(n, doel, true), traag)

func langs(punten: PackedVector2Array, traag := TRAAG) -> bool:
	if punten.is_empty(): return true
	n.offset_lucht = Vector2.ZERO
	var klaar := [false]
	var ga := func() -> void:
		await n.ga(punten)
		klaar[0] = true
	ga.call()
	if not klaar[0]: n.tempo(traag * tempo)
	while not klaar[0] and leeft(): await n.get_tree().process_frame
	return leeft()

func plek(naar: Variant) -> Vector2:
	return naar if naar is Vector2 else w.staplek(str(naar))

func px(v: Vector2) -> Vector2: return Platen.op_plek(w.plek, v.x, v.y)
func voxel(p: Vector2) -> Vector2: return Platen.van_plek(w.plek, p)
func kijk(naar_px: Vector2) -> void: if leeft() and absf(naar_px.x - voet().x) > 3.0: n.kijk_naar(naar_px)

# ------------------------------------------------------------------ springen, zakken, schudden

func _houding(namen: Array) -> String:
	for h: String in namen:
		if n.heeft(h): return h
		if n.heeft(h + "A"): return h + "A"
	return "rust"

## Laat hem even in deze houding zien; `sta()` zet hem terug.
func toon(namen: Variant) -> void: if leeft(): n.toon(_houding(namen if namen is Array else [namen]))

## Zijn lijf een eindje van zijn plek; de schaduw blijft liggen.
func _til(van: Vector2, naar: Vector2, s: float, soort := Tween.TRANS_QUAD, hoe := Tween.EASE_OUT) -> void:
	if Hoofd.rust or not leeft(): return
	var t := _tween()
	t.tween_method(func(q: Vector2) -> void: n.lijf().position = q.round(), van, naar, s).set_trans(soort).set_ease(hoe)
	await t.finished

## Door zijn knieen en weer op.
func zak(diep: float, s := 0.12) -> void:
	await _til(n.lijf().position, Vector2(0, diep), s)
	await _til(Vector2(0, diep), Vector2.ZERO, s)

func vast(ja: bool) -> void: if leeft(): n.vast(ja)

## Met een boog naar een andere plek (of op dezelfde). `hoog` in kunstpixels.
func sprong(naar: Vector2, hoog: float, s := 0.5, houding: Variant = ["juich", "blij"], plof := true) -> void:
	if not leeft(): return
	var van: Vector2 = n.voxel
	var d := px(naar) - px(van)
	if absf(d.x) > 4.0: n.draai(n.richting(Vector2(d.x, absf(d.y)), n.kijkt))
	if Hoofd.rust:
		n.zet_neer(naar)
		return
	vast(true)
	toon(["sip"])
	await _til(Vector2.ZERO, Vector2(0, 4.0), 0.13)
	toon(houding)
	Geluid.speel("hupplof" if hoog < 24.0 else "boing", -3.0)
	var t := _tween()
	t.tween_method(func(q: float) -> void:
		n.zet_neer(van.lerp(naar, q))
		n.lijf().position = Vector2(0, -roundf(4.0 * q * (1.0 - q) * hoog)), 0.0, 1.0, s)
	await t.finished
	if not leeft(): return
	n.zet_neer(naar)
	toon(["sip"])
	if plof: neer(hoog)
	await _til(Vector2.ZERO, Vector2(0, 4.0 if hoog > 24.0 else 2.0), 0.07)
	await _til(Vector2(0, 4.0 if hoog > 24.0 else 2.0), Vector2.ZERO, 0.14)
	vast(false)

## Hij komt neer: de sneeuw stuift op.
func neer(kracht: float) -> void:
	if Hoofd.rust: return
	Geluid.speel("plof" if kracht > 24.0 else "stap_sneeuw", -2.0)
	stuif(4 + int(kracht * 0.22), 8.0 + kracht * 0.24)
	if kracht > 24.0: w.beef(Vector2(0, 2), 0.24)            # de hele plek trilt mee

func stuif(aantal: int, breed: float) -> void:
	w.deeltjes().strooi("sneeuw" if not w.plek.get("binnen", false) and Platen.jaar == "winter" else "stof", voet() + Vector2(0, -2), aantal, breed)
	w.deeltjes().strooi("stof", voet(), 3 + aantal / 3, breed)

func schud(ver: float, keren: int, s := 0.42) -> void:
	if Hoofd.rust or not leeft(): return
	var was: Vector2 = n.lijf().position
	var t := _tween()
	t.tween_method(func(q: float) -> void: n.lijf().position = was + Vector2(roundf(sin(q * TAU * keren) * ver), 0), 0.0, 1.0, s)
	await t.finished

## Hij draait om zijn as: kijkt 0, 3, 2, 1 ...
func tol(keren: float, s: float) -> void:
	if Hoofd.rust or not leeft(): return
	var van: int = n.kijkt
	var t := _tween()
	t.tween_method(func(q: float) -> void: n.draai(posmod(van - int(q * keren * 4.0), 4)), 0.0, 1.0, s).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await t.finished
	n.draai(van)

## Hij glijdt ergens heen, in de houding waarin hij nu staat.
func glij(naar: Vector2, s: float, soort := Tween.TRANS_QUAD, hoe := Tween.EASE_OUT) -> void:
	if not leeft(): return
	if Hoofd.rust:
		n.zet_neer(naar)
		return
	var van: Vector2 = n.voxel
	var t := _tween()
	t.tween_method(func(q: float) -> void: n.zet_neer(van.lerp(naar, q)), 0.0, 1.0, s).set_trans(soort).set_ease(hoe)
	await t.finished

# ------------------------------------------------------------------ iets anders in beeld

## Een plaatje dat met een boog van hier naar daar vliegt; `naar` is een punt of een functie die het punt geeft. `per_k` = beeldjes om en om.
func vlieg(vel: String, namen: Array, van: Vector2, naar: Variant, s: float, hoog: float, z := 4010) -> void:
	if Hoofd.rust or not leeft(): return
	var p := Sprite2D.new()
	p.centered = false
	p.z_as_relative = false
	p.z_index = z
	p.material = n.lijf().material
	w.toneel().add_child(p)
	var links := (naar.call() if naar is Callable else naar as Vector2).x < van.x
	var t := _tween()
	t.tween_method(func(q: float) -> void:
		var doel: Vector2 = naar.call() if naar is Callable else naar
		var beeld := Platen.plaat(vel, namen[int(q * s * 9.0) % namen.size()])
		if beeld == null: return
		p.texture = beeld.tex
		p.flip_h = links
		p.offset = Vector2(-beeld.schuif.x - beeld.maat().x, beeld.schuif.y) if links else beeld.schuif
		p.position = (van.lerp(doel, q) - Vector2(0, 4.0 * q * (1.0 - q) * hoog)).round(), 0.0, 1.0, s)
	await t.finished
	p.queue_free()

## Een ding van de plek, zonder de naam van de plek ervoor; {} als het er niet is.
func ding(id: String) -> Dictionary: return w.ding(id)

## Een ding staat er vanaf nu anders bij, als het dat beeldje heeft.
func wissel(id: String, beeld: String) -> void:
	var d := ding(id)
	if not d.is_empty() and w.plaat_van(d, beeld) != null: w.zet_beeld(id, beeld)

## Neemt het eerste ding <soort>_1, <soort>_2 ... dat er nog is weg van de plek, en geeft waar het zat; INF = er is niets meer.
func neem(soort: String) -> Vector2:
	for i in range(1, 6):
		var d := ding("%s_%d" % [soort, i])
		if d.is_empty() or d.get("weg", false) or not d["s"].visible: continue
		w.zet_beeld("%s_%d" % [soort, i], "")
		var s: Sprite2D = d["s"]
		return d["px"] + s.offset + (s.texture.get_size() * 0.5 if s.texture != null else Vector2.ZERO)
	return Vector2.INF

## Een ding wiebelt, hupt of zwaait even mee; wacht er niet op.
func beweeg(id: String, stap: Dictionary) -> void: if not ding(id).is_empty() and not Hoofd.rust: w.toon(id, [stap])
