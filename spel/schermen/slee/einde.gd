# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Waar de slee uitkomt: de plek zoals ze er nu bij ligt (plekbeeld.gd), de slee die binnenkomt, en wat hij daar aanricht. Een functie per einde; daarna
## praten ze. In kunstpixels van de plek (270 x 360). kom_aan() is klaar als alles stilligt; in een proef meteen.

const Plekbeeld := preload("res://schermen/slee/plekbeeld.gd")
const Wagen := preload("res://schermen/slee/wagen.gd")

## De slee met wie erop zit, als los ding op een plek. `m` = hoe schuin hij ligt.
class Slee extends Node2D:
	var wagen: Wagen
	var m := 0.0
	var licht := Color.WHITE
	var schaduw := true
	var bij := 6.0
	var boven := 0.0                    ## zo hoog hangt hij in de lucht
	var water := INF                    ## onder deze rij is er niets van hem te zien
	var _was := 0.0
	func _process(delta: float) -> void:
		var y := position.y - boven
		wagen.leef(minf(delta, 0.05), func(x: float) -> float: return y + m * x)
		var p := get_parent() as Plekbeeld
		if p != null: z_index = Plekbeeld.laag(p.diepte(position) + bij)
		queue_redraw()
	func _draw() -> void:
		var op := func(x: float) -> float: return m * x
		RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), water < INF, Rect2(-400, -400, 800, 400.0 + minf(water, 2000.0) - position.y))
		RenderingServer.canvas_item_set_clip(get_canvas_item(), water < INF)
		if schaduw: Wagen._schuin(self, Wagen.plaat("schaduw"), Vector2(-4, 3), op, Color(1, 1, 1, 0.24))
		wagen.teken(self, Vector2(0, -boven), op, licht)

var vorm: Speelvorm
var beeld: Plekbeeld
var slee: Slee
var wagen: Wagen
var _e := {}
var _naam := ""
var _stof: Array[Dictionary] = []
var _doek := Node2D.new()
var _dier: Node2D
var _bollen := {}                           ## wie in welke sneeuwbal zit
var _roep := Vector2(135, 200)              ## waar een losse ballon vandaan komt

func bouw(id: String, e: Dictionary, wagen_: Wagen, tijd: Dictionary) -> void:
	_e = e
	_naam = str(e["beeld"]).trim_prefix("einde_")
	wagen = wagen_
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	beeld = Plekbeeld.new()
	add_child(beeld)
	beeld.bouw(str(e["plek"]), tijd, {"wak": ["wak", "slee"], "hut": ["slee"], "bed": ["bed", "snurkblad"], "oven": ["broden"], "hoop": ["put", "haan", "drup"]}.get(_naam, []) + (["sneeuwpop"] if "mee_pop" in wagen.mee else []))
	slee = Slee.new()
	slee.wagen = wagen
	slee.licht = Color(0.72, 0.74, 0.96) if beeld.avond else Color.WHITE
	beeld.add_child(slee)
	_doek.z_index = Plekbeeld.VOOR + 20
	_doek.draw.connect(_teken_stof)
	add_child(_doek)
	wagen.allen("zit")
	for r in wagen.rijders: r.na = 0.0

## Waar iemand staat, in kunstpixels: daar wijst zijn ballon heen.
func mond(wie: String) -> Vector2:
	if wie in ["", "roep"]: return _roep
	if beeld.dieren.has(wie): return beeld.dieren[wie].position
	if _bollen.has(wie): return _bollen[wie]
	if _bollen.has("maatje") and wie == "komma": return _bollen["maatje"]
	var r := wagen.rijder("maatje") if wie == "komma" or bool(PratendPortret.figuren.get(wie, {}).get("volgt", false)) else wagen.rijder(wie)
	return slee.position + (wagen._om(r.a, r.b) if r != null else Vector2.ZERO)

func kom_aan() -> void:
	if has_method("_" + _naam): await call("_" + _naam)
	else: await _zaal()

# ------------------------------------------------------------------ hulp

func _bewoner(wie: String, waar: Vector2, kijkt := 3, houding := "") -> void:
	_dier = beeld.dier(wie, (vorm.get_script() as GDScript).call("plaat_van", wie), waar, kijkt)
	_dier.houding = houding

func wacht(s: float) -> void:
	if Hoofd.rust: return
	await get_tree().create_timer(s).timeout

## De slee van hier naar daar; `op` = hoe hoog de boog is.
func _ga(van: Vector2, naar: Vector2, s: float, op := 0.0, soort := Tween.TRANS_LINEAR, ease_ := Tween.EASE_IN_OUT) -> void:
	slee.position = van
	if Hoofd.rust:
		slee.position = naar
		return
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		slee.position = van.lerp(naar, q)
		slee.boven = 4.0 * op * q * (1.0 - q), 0.0, 1.0, s).set_trans(soort).set_ease(ease_)
	await t.finished
	slee.boven = 0.0

func _klap(geluid: String, beelden: Array, n: int, kracht := 80.0, waar := Vector2.INF) -> void:
	Geluid.speel(geluid)
	_spat(slee.position if waar == Vector2.INF else waar, beelden, n, kracht)
	_schud()

func _schud(px := 3.0) -> void:
	if Hoofd.rust: return
	var t := create_tween()
	for i in 4: t.tween_property(beeld, "position:y", px * (1.0 - i * 0.25) * (1 if i % 2 == 0 else -1), 0.04)
	t.tween_property(beeld, "position:y", 0.0, 0.04)

func _spat(waar: Vector2, beelden: Array, n: int, kracht: float, zwaar := 230.0, duur := 0.8) -> void:
	if Hoofd.rust: return
	for i in n:
		var h := randf_range(-PI * 0.97, -PI * 0.03)
		_stof.append({"p": waar + Vector2(randf_range(-16, 16), randf_range(-6, 4)), "v": Vector2.from_angle(h) * kracht * randf_range(0.4, 1.3), "b": beelden[i % beelden.size()],
			"t": 0.0, "duur": duur * randf_range(0.6, 1.2), "g": zwaar})

func _op(naam: String, waar: Vector2, vaart: Vector2, duur: float) -> void:
	if not Hoofd.rust: _stof.append({"p": waar, "v": vaart, "b": naam, "t": 0.0, "duur": duur, "g": 0.0})

func _process(delta: float) -> void:
	for q in _stof:
		q["t"] += delta
		q["v"].y += q["g"] * delta
		q["p"] += q["v"] * delta
	_stof = _stof.filter(func(q: Dictionary) -> bool: return q["t"] < q["duur"])
	_doek.queue_redraw()

func _teken_stof() -> void:
	for q in _stof:
		var pl := Wagen.plaat(q["b"])
		if pl != null: _doek.draw_texture(pl.tex, (q["p"] as Vector2).round() + pl.schuif, Color(1, 1, 1, clampf((q["duur"] - q["t"]) * 4.0, 0.0, 1.0)))

# ------------------------------------------------------------------ de acht eindes van de grote kaart

## Half in het wak, en wie daar woont zit op je schoot.
func _wak() -> void:
	beeld.zet("einde/wak", Vector2(192, 238), -30.0)
	beeld.zet("einde/wak_voor", Vector2(192, 238), 60.0)
	wagen.rot = 3
	slee.schaduw = false
	Geluid.speel("schuif")
	await _ga(Vector2(340, 152), Vector2(218, 208), 0.75, 0.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	wagen.allen("schrik", 1.0)
	await _ga(Vector2(218, 208), Vector2(196, 226), 0.34, 18.0)
	slee.m = -0.16
	slee.bij = 2.0
	slee.water = 246.0
	_klap("plons", ["druppel", "druppel", "vlok/0"], 34, 130.0)
	if not Hoofd.rust: create_tween().tween_property(slee, "position:y", 233.0, 0.6).set_trans(Tween.TRANS_BACK)
	await wacht(0.6)
	Geluid.speel("bubbel")
	if not "mee_vis" in wagen.mee:                       # hup, op schoot
		_op("mee/vis/0", Vector2(222, 236), Vector2(-46, -120), 0.42)
		await wacht(0.4)
		wagen.neem("mee_vis")
		Geluid.speel("plop")
	wagen.maatje.gewoon = "sip"
	wagen.maatje.doe("schrik", 0.8)
	_roep = Vector2(186, 220)
	await wacht(0.5)

## Terug bij de deur van Dot. Dat kan niet, en toch.
func _hut() -> void:
	_bewoner("dot", Vector2(186, 262), 3)
	wagen.rot = 1
	Geluid.speel("schuif")
	await _ga(Vector2(-70, 392), Vector2(118, 298), 1.5, 0.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	Geluid.speel("slee_rem")
	await _ga(slee.position, Vector2(108, 303), 0.5, 0.0, Tween.TRANS_SINE)
	if _dier != null: _dier.doe("wuif", 1200)
	wagen.rot = 0
	wagen.speler.doe("kijk", 1.5)
	wagen.maatje.doe("schrik", 1.4)
	await wacht(0.7)

## Door de schoorsteen, en met een wolk roet de oven uit.
func _oven() -> void:
	if beeld.jaar == "binnensneeuw": _bewoner("pinguin", Vector2(140, 268), 1)
	beeld.zet("einde/ovenbed" if beeld.jaar == "binnensneeuw" else "einde/deeg", Vector2(176, 206), -14.0)      # sneeuw en al: het bed van Vries. Later is het weer deeg
	slee.visible = Hoofd.rust
	slee.schaduw = false
	for i in 3:
		Geluid.speel("bonk", -8.0 + i * 3.0)
		_spat(Vector2(128, 166), ["roet/0"], 3 + i * 2, 40.0, -20.0, 0.7)
		_schud(1.0 + i)
		await wacht(0.24)
	wagen.zwart = 1.0
	slee.show()
	wagen.allen("schrik", 0.9)
	_klap("poef", ["roet/1", "roet/0", "roet/1"], 26, 95.0, Vector2(134, 160))
	await _ga(Vector2(134, 172), Vector2(172, 192), 0.42, 9.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	Geluid.speel("plof")
	if _dier != null: _dier.doe("schrik", 700)
	await wacht(0.75)
	Geluid.speel("nies")                                  # even uitschudden
	wagen.allen("juich", 0.5)
	_spat(slee.position + Vector2(0, -30), ["roet/0"], 14, 70.0, -10.0, 0.7)
	if Hoofd.rust: wagen.zwart = 0.12
	else: create_tween().tween_property(wagen, "zwart", 0.12, 0.6)
	await wacht(0.6)

## Door het ronde raam, en dan nog drie keer op en neer op het logeerbed.
func _zolder() -> void:
	var bed := beeld.zet("einde/logeerbed", Vector2(140, 300), -6.0)
	if beeld.jaar == "binnensneeuw": _bewoner("schaap", Vector2(58, 300), 0)      # later woont Wolle weer beneden, en roept de spin
	_roep = Vector2(86, 110)
	wagen.rot = 3
	slee.bij = 60.0
	slee.m = 0.0
	Geluid.speel("zoef")
	_spat(Vector2(206, 130), ["vlok/0", "vlok/1", "stuif/0"], 20, 80.0)
	await _ga(Vector2(226, 122), Vector2(140, 276), 0.55, 10.0, Tween.TRANS_SINE, Tween.EASE_IN)
	wagen.rot = 0
	if _dier != null: _dier.doe("schrik", 1200)
	for i in 3:
		_klap("boing", ["vlok/0", "stuif/0", "vlok/1"], 12 - i * 3, 70.0 - i * 15)
		wagen.allen("juich", 0.4)
		if not Hoofd.rust: create_tween().tween_property(bed, "position:y", 300.0, 0.12).from(304.0)
		await _ga(Vector2(140, 276), Vector2(140, 276), 0.42 - i * 0.09, 26.0 - i * 9.0)
	Geluid.speel("plof")
	await wacht(0.35)

## Boven op de troon. Hij vindt het niet erg.
func _troon() -> void:
	_bewoner("leeuw", Vector2(186, 288), 2)
	Geluid.speel("schuif")
	slee.bij = 60.0
	await _ga(Vector2(-90, 40), Vector2(34, 118), 0.5)
	for q: Array in [[Vector2(72, 146), 12.0], [Vector2(116, 172), 22.0]]:
		wagen.allen("juich", 0.4)
		await _ga(slee.position, q[0], 0.36, q[1])
		_klap("bonk", ["vlok/2", "vlok/1"], 8, 50.0)
	Geluid.speel("oei")
	wagen.allen("schrik", 0.8)
	if _dier != null: _dier.doe("schrik", 1200)
	_roep = Vector2(112, 120)
	await wacht(0.6)

## In een open zak: poef, alles is wit.
func _meel() -> void:
	beeld.zet("einde/meel", Vector2(150, 318), -30.0)
	beeld.zet("einde/zak", Vector2(142, 306), -20.0)
	var voor := beeld.zet("einde/zak_voor", Vector2(142, 306), 60.0)
	_bewoner("molenaar", Vector2(222, 274), 3)
	slee.schaduw = false
	slee.bij = 20.0
	Geluid.speel("schuiffluit_neer")
	wagen.allen("schrik", 1.0)
	slee.m = 0.42
	await _ga(Vector2(122, -70), Vector2(122, 226), 0.62, 0.0, Tween.TRANS_QUAD, Tween.EASE_IN)
	wagen.wit = 1.0
	_klap("poef", ["stuif/2", "stuif/1", "stuif/2", "stuif/0"], 70, 120.0, Vector2(142, 246))
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(voor, "scale", Vector2(1.08, 0.93), 0.07)
		t.tween_property(voor, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)
	await wacht(0.8)
	Geluid.speel("nies")
	wagen.allen("juich", 0.4)
	_spat(slee.position + Vector2(0, -34), ["stuif/1", "stuif/0"], 26, 90.0, 20.0, 1.0)
	if Hoofd.rust: wagen.wit = 0.35
	else: create_tween().tween_property(wagen, "wit", 0.35, 0.5)
	await wacht(0.6)

## Met zijn neus in de slaaptent. Er zit al iemand in.
func _tent() -> void:
	var tent := beeld.zet("einde/tent/0", Vector2(92, 262), 30.0)
	wagen.rot = 3
	Geluid.speel("zoef")
	wagen.allen("juich", 0.7)
	await _ga(Vector2(330, 120), Vector2(148, 226), 0.62, 14.0)
	_klap("plof", ["blad/0", "blad/1"], 40, 110.0, Vector2(112, 236))
	Plekbeeld.wissel(tent, "einde/tent/1")
	wagen.allen("schrik", 0.7)
	await wacht(0.34)
	Plekbeeld.wissel(tent, "einde/tent/2")
	Geluid.speel("ritsel")
	await wacht(0.3)
	for i in 2:
		Plekbeeld.wissel(tent, "einde/tent/3")
		await wacht(0.12)
		Plekbeeld.wissel(tent, "einde/tent/2")
		await wacht(0.25)
	_bewoner("knol", Vector2(188, 286), 3)                   # daar komt ze naar buiten
	Plekbeeld.wissel(tent, "einde/tent/0")
	Geluid.speel("hee")
	if not Hoofd.rust: _dier.doe("schrik", 900)
	await wacht(0.4)

## De trap van de slak af, en dan dwars op het bed van Brom.
func _bed() -> void:
	beeld.zet("einde/bed", Vector2(170, 286), -40.0)
	beeld.zet("einde/bed_voor", Vector2(170, 286), 50.0)
	_bewoner("beer", Vector2(146, 284), 0, "slaapt")
	_dier.z_index = Plekbeeld.laag(beeld.diepte(Vector2(170, 286)) - 10.0)
	wagen.rot = 3
	slee.schaduw = false
	Geluid.speel("schuif")
	var p := Vector2(276, 104)
	for i in 4:
		var naar := p + Vector2(-26, 17)
		wagen.allen("juich", 0.3)
		await _ga(p, naar, 0.17, 7.0)
		Geluid.speel("bonk", -10.0)
		p = naar
	wagen.rot = 0
	await _ga(p, Vector2(186, 268), 0.48, 34.0)
	_klap("plof", ["blad/0", "blad/1"], 30, 80.0)
	wagen.allen("schrik", 0.7)
	for i in 3: _op("zz", _dier.position + Vector2(-20 + i * 6, -50 - i * 6), Vector2(-3, -18), 1.2)
	await wacht(0.6)
	_dier.houding = "zit"
	_dier.doe("schrik", 500)
	await wacht(0.5)

# ------------------------------------------------------------------ de zaal van het kasteel, en de hoop op de markt

func _zaal() -> void:
	var bal := (vorm.get("berg").get("bal") as float) >= 0.0
	_bewoner("leeuw", Vector2(212, 262), 3)
	if bal:
		slee.hide()
		var b := beeld.zet("bal/%s/0" % _balsoort(), Vector2(-40, 180), 20.0)
		if not Hoofd.rust:
			Geluid.speel("rommel")
			await create_tween().tween_method(func(q: float) -> void:
				b.position = Vector2(-50, 190).lerp(Vector2(124, 286), q) + Vector2(0, -22.0)
				Plekbeeld.wissel(b, "bal/%s/%d" % [_balsoort(), int(q * 26.0) % 8]), 0.0, 1.0, 1.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).finished
			await wacht(0.35)
		b.queue_free()
		slee.position = Vector2(124, 286)
		slee.show()
		_klap("sneeuwbal", ["stuif/2", "stuif/1", "vlok/0", "stuif/0"], 60, 130.0)
		wagen.allen("juich", 1.0)
	else:
		Geluid.speel("zoef")
		wagen.allen("juich", 0.8)
		await _ga(Vector2(-120, 164), Vector2(126, 287), 0.8, 0.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
		_klap("slee_rem", ["vlok/1", "vlok/0", "stuif/0"], 18, 70.0, slee.position + Vector2(30, 14))
	if _dier != null: _dier.doe("schrik", 700)
	await wacht(0.7)

func _balsoort() -> String:
	return wagen.speler.soort if Wagen.heeft("bal/%s/0" % wagen.speler.soort) else "hond"

## Met zijn allen in een hoop sneeuw: acht ballen, met oren eruit.
func _hoop() -> void:
	var hoop := beeld.zet("hoop/groot", Vector2(140, 268), -20.0)
	slee.hide()
	if not Hoofd.rust:
		var lang := beeld.zet("lang/1", Vector2(-240, 96), 40.0)
		Geluid.speel("sleebel")
		var t := create_tween()
		t.tween_property(lang, "position", Vector2(20, 226), 0.55)
		await t.finished
		lang.queue_free()
	_klap("plof", ["stuif/2", "stuif/1", "vlok/0", "stuif/2"], 90, 170.0, Vector2(140, 250))
	Geluid.speel("sneeuwbal")
	_schud(6.0)
	hoop.hide()
	var plek := [Vector2(48, 244), Vector2(92, 226), Vector2(140, 218), Vector2(190, 226), Vector2(230, 246), Vector2(66, 284), Vector2(214, 286), Vector2(112, 270), Vector2(168, 272), Vector2(140, 312)]
	var i := 0
	for r in wagen.rijders:
		var b := Bol.new()
		b.rijder = r
		b.licht = slee.licht
		b.position = plek[i % plek.size()]
		_bollen[r.wie] = b.position
		b.z_index = Plekbeeld.laag(beeld.diepte(b.position))
		b.wacht = i * 0.07
		beeld.add_child(b)
		i += 1
	wagen.allen("juich")
	await wacht(1.6)
	Geluid.speel("giechel")

## Een sneeuwbal met een kop erin: eerst alleen de oren, dan komt hij omhoog.
class Bol extends Node2D:
	var rijder: Wagen.Rijder
	var licht := Color.WHITE
	var wacht := 0.0
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		rijder.t += delta
		queue_redraw()
	func _draw() -> void:
		var op := 1.0 if Hoofd.rust else clampf((t - 0.5 - wacht) * 2.6, 0.0, 1.0)
		var val := 0.0 if Hoofd.rust else maxf(0.0, 1.0 - t * 3.0)
		var q := rijder.plaat()
		var bal := Wagen.plaat("einde/balletje")
		var hup := absf(sin((t + wacht) * 5.0)) * 2.0 * op
		var w := Vector2(0, -val * val * 90.0 - hup).round()
		# van het dier zie je de bovenkant; hoe verder hij komt, hoe meer
		var hoog := minf(q.maat().y, lerpf(15.0, 31.0, op))
		var r := q.tex.region
		draw_texture_rect_region(q.tex.atlas, Rect2(w + Vector2(q.schuif.x, -9.0 - hoog).round(), Vector2(r.size.x, hoog)), Rect2(r.position, Vector2(r.size.x, hoog)), licht)
		draw_texture(bal.tex, w + bal.schuif, licht)
