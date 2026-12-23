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
	beeld.bouw(str(e["plek"]), tijd, {"wak": ["wak", "slee"], "hut": ["slee"], "bed": ["bed", "snurkblad"], "tent": ["tent_snurkt"],
		"hoop": ["bank", "kleed", "mat", "lamp", "hoopje", "rode_draad", "rode_draad_grond"]}.get(_naam, []) + (["sneeuwpop"] if "mee_pop" in wagen.mee else []))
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

## De laagste rij (kunstpixels) die boven het blad moet blijven.
func laag() -> float:
	var y := slee.position.y + 8.0 if slee.visible else 0.0
	for d: Node2D in beeld.dieren.values(): y = maxf(y, d.position.y + 8.0)
	for b: Vector2 in _bollen.values(): y = maxf(y, b.y + 26.0)
	return y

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

## Door de schoorsteen, en met een wolk roet op het bed van Vries, in de mond van de oven. Later is het bed er niet meer: dan landen ze in een plas.
func _oven() -> void:
	var bed := beeld.jaar == "binnensneeuw"
	if bed: _bewoner("pinguin", Vector2(112, 258), 1)
	var landt := Vector2(173, 221) if bed else Vector2(136, 266)      # voor op het bed: het kussen, de mond en de ogen van de oven blijven te zien
	wagen.mee.erase("mee_pop")                             # de pop paste niet door de schoorsteen
	slee.visible = Hoofd.rust
	slee.schaduw = false
	slee.bij = 60.0
	for i in 3:
		Geluid.speel("bonk", -8.0 + i * 3.0)
		_spat(Vector2(84, 34), ["roet/0"], 3 + i * 2, 40.0, -20.0, 0.7)
		_schud(1.0 + i)
		await wacht(0.24)
	wagen.zwart = 1.0
	slee.show()
	wagen.allen("schrik", 0.9)
	_klap("poef", ["roet/1", "roet/0", "roet/1"], 26, 95.0, Vector2(134, 156))
	await _ga(Vector2(130, 164), landt, 0.42 if bed else 0.6, 9.0 if bed else 22.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	if bed: Geluid.speel("plof")
	else: _klap("plons", ["druppel", "druppel", "druppel"], 30, 110.0)
	if _dier != null: _dier.doe("schrik", 700)
	await wacht(0.75)
	Geluid.speel("nies")                                  # even uitschudden
	wagen.allen("juich", 0.5)
	_spat(slee.position + Vector2(0, -30), ["roet/0"], 14, 70.0, -10.0, 0.7)
	if Hoofd.rust: wagen.zwart = 0.12
	else: create_tween().tween_property(wagen, "zwart", 0.12, 0.6)
	await wacht(0.6)

## Door het ronde raam naar binnen: met een vaart de helling op tot bij Wolle, en dan weer omlaag, plof. Ligt er geen sneeuw meer, dan meteen op de vloer.
func _zolder() -> void:
	var sneeuw := beeld.jaar == "binnensneeuw"
	if sneeuw: _bewoner("schaap", Vector2(58, 142), 0)      # later woont Wolle weer beneden, en roept de spin
	_roep = Vector2(143, 74)
	slee.bij = 90.0
	slee.schaduw = false
	Geluid.speel("zoef")
	_spat(Vector2(222, 150), ["vlok/0", "vlok/1", "stuif/0"], 20, 80.0)
	var p := Vector2(236, 156)
	if sneeuw:
		wagen.rot = 2
		wagen.allen("juich", 0.9)
		await _ga(p, Vector2(122, 128), 0.62, 0.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
		if _dier != null: _dier.doe("schrik", 1200)
		Geluid.speel("slee_rem")
		await wacht(0.16)
		wagen.rot = 0
		wagen.allen("schrik", 0.9)
		Geluid.speel("zoef")
		await _ga(Vector2(122, 128), Vector2(170, 176), 0.42, 0.0, Tween.TRANS_QUAD, Tween.EASE_IN)
		p = Vector2(170, 176)
	else: wagen.rot = 3
	await _ga(p, Vector2(134, 296), 0.5, 26.0, Tween.TRANS_SINE, Tween.EASE_IN)
	wagen.rot = 0
	for i in 3:
		_klap("boing" if i > 0 or not sneeuw else "plof", ["vlok/0", "stuif/0", "vlok/1"] if sneeuw else ["druppel", "druppel", "vlok/0"], 20 - i * 6, 90.0 - i * 20)
		wagen.allen("juich", 0.4)
		await _ga(Vector2(134, 296), Vector2(134, 296), 0.36 - i * 0.08, 16.0 - i * 6.0)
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
	_bewoner("molenaar", Vector2(209, 234), 3)               # voor het donkere hout: tussen de zakken is een witte poes zoek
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

## Boven op de slaaptent van Knol: hij zakt in, en eronder zit al iemand. In de kas steken eerst haar oren eruit.
func _tent() -> void:
	var tent := beeld.ding("tent")
	var landt := Vector2(204, 240)
	if not Staat.heeft("sneeuw_buiten"): beeld.beeldje("tent", "tent_snurkt#0")
	wagen.rot = 3
	slee.schaduw = false
	slee.bij = 60.0
	Geluid.speel("zoef")
	wagen.allen("juich", 0.7)
	await _ga(Vector2(330, 84), landt, 0.62, 14.0, Tween.TRANS_SINE, Tween.EASE_IN)
	_klap("plof", ["vlok/0", "blad/0", "vlok/1"], 40, 110.0)
	wagen.allen("schrik", 0.7)
	slee.schaduw = true
	slee.m = 0.16
	beeld.beeldje("tent", "tent_snurkt#1" if not Staat.heeft("sneeuw_buiten") else "tent#1")
	if tent != null and not Hoofd.rust:
		var t := create_tween()
		for q: Vector2 in [Vector2(1.08, 0.80), Vector2(0.98, 0.95), Vector2(1.04, 0.88), Vector2(1.02, 0.9)]: t.tween_property(tent, "scale", q, 0.09)      # en hij blijft ingezakt
		var u := create_tween()
		for q: float in [9.0, -2.0, 3.0, 0.0]: u.tween_property(slee, "position:y", landt.y + q, 0.09)
	await wacht(0.6)
	Geluid.speel("ritsel")
	await wacht(0.4)
	_bewoner("knol", Vector2(126, 294), 0)                   # daar komt ze naar buiten
	beeld.beeldje("tent", "tent#1")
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

## Met zijn allen in een hoop sneeuw: tien ballen, met oren eruit. De slee komt aangestoven met iedereen erop, plof, en uit de hoop rollen de ballen het plein op.
## Drie rijen, zodat elke kop vrij te zien is; wie een brede kop heeft staat achteraan in een grote bal.
const RIJEN := {"wasbeer": Vector2(92, 240), "leeuw": Vector2(142, 247), "pinguin": Vector2(193, 246),
	"kluit": Vector2(72, 276), "schaap": Vector2(119, 282), "dot": Vector2(169, 282), "dommel": Vector2(217, 279),
	"dons": Vector2(108, 318), "speler": Vector2(155, 320), "maatje": Vector2(202, 317)}
func _hoop() -> void:
	var hoop := beeld.zet("hoop/groot", Vector2(140, 304), -20.0)
	var midden := Vector2(140, 288)
	slee.schaduw = false
	slee.bij = 40.0
	if Hoofd.rust: slee.hide()
	else:
		slee.position = Vector2(-60, 160)
		wagen.allen("juich")
		Geluid.speel("sleebel")
		Geluid.speel("zoef")
		await _ga(Vector2(-60, 160), Vector2(150, 265), 0.95, 0.0, Tween.TRANS_SINE, Tween.EASE_IN)
		slee.hide()
	_klap("plof", ["stuif/2", "stuif/1", "vlok/0", "stuif/2"], 90, 170.0, midden)
	Geluid.speel("sneeuwbal")
	_schud(6.0)
	hoop.hide()
	wagen.allen("juich")
	var i := 0
	for wie: String in ["leeuw", "wasbeer", "pinguin", "schaap", "dot", "kluit", "dommel", "speler", "dons", "maatje"]:
		var r := wagen.rijder(wie)
		if r == null: continue
		var b := Bol.new()
		b.rijder = r
		b.licht = slee.licht
		b.van = midden
		b.naar = RIJEN[wie]
		b.wacht = i * 0.06
		_bollen[wie] = b.naar + Vector2(0, -8)
		b.z_index = Plekbeeld.laag(beeld.diepte(b.naar))
		beeld.add_child(b)
		i += 1
	await wacht(1.9)
	Geluid.speel("giechel")

## Een sneeuwbal met een kop erin: hij rolt met een boog uit de hoop, ligt stil, en dan komen eerst de oren en dan de kop omhoog. De bal ligt half achter en half
## voor de kop (einde/bol/k en einde/bol/k_voor), dus waar hij in de sneeuw verdwijnt is nooit te zien.
class Bol extends Node2D:
	const BREED: Array[String] = ["leeuw", "wasbeer", "schaap", "dot", "pinguin"]
	const KIN := {"leeuw": 18.0, "schaap": 17.0, "dot": 17.0, "dons": 17.0, "pinguin": 19.0, "wasbeer": 19.0, "maatje": 17.0, "dommel": 15.0}      ## van zijn voorhoofd tot de rand van de kuil
	var rijder: Wagen.Rijder
	var licht := Color.WHITE
	var van := Vector2.ZERO
	var naar := Vector2.ZERO
	var wacht := 0.0
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		rijder.t += delta
		queue_redraw()
	func _draw() -> void:
		var weg := 1.0 if Hoofd.rust else clampf((t - wacht) / 0.42, 0.0, 1.0)
		var op := 1.0 if Hoofd.rust else clampf((t - 0.75 - wacht * 1.5) * 2.2, 0.0, 1.0)
		op = 1.0 - pow(1.0 - op, 3.0)
		var hup := absf(sin((t + wacht * 3.0) * 4.0)) * 2.0 * op if rijder.gewoon != "slaapt" else 0.0
		var w := (van.lerp(naar, weg) + Vector2(0, -58.0 * 4.0 * weg * (1.0 - weg) * 0.6)).round()
		var k := int(rijder.wie in BREED)
		Wagen._zet(self, "einde/bol/%d" % k, w, licht)
		if weg >= 1.0 and op > 0.0:
			var q := rijder.plaat()
			var kop := rijder.kop()
			# zijn voorhoofd komt altijd op dezelfde plaats in de kuil, hoe hij ook springt; opzij is de kuil rond
			var hoog := float(KIN.get(rijder.wie, 15.0))
			var voet := w - kop.round() + Vector2(0, roundf(-hoog - hup + (1.0 - op) * 26.0))
			var r := q.tex.region
			var half := [20.0, 26.0][k] as float
			for x in range(0, int(r.size.x), 2):
				var af := absf(voet.x + q.schuif.x + x + 1.0 - w.x) / half
				if af > 1.25: continue
				var onder := w.y + (8.0 if af < 0.8 else -1.0 - 26.0 * (af - 0.8))         # tot hier zit hij achter de rand; aan de zijkant houdt hij eerder op
				var y0 := voet.y + q.schuif.y
				var h := minf(r.size.y, onder - y0)
				if h > 0.0: draw_texture_rect_region(q.tex.atlas, Rect2(voet.x + q.schuif.x + x, y0, 2, h), Rect2(r.position.x + x, r.position.y, 2, h), licht)
		Wagen._zet(self, "einde/bol/%d_voor" % k, w, licht)
