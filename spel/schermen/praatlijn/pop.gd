# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een dier op het toneel van de praatlijn: een houding die leeft, en springen, neerploffen en knikken met gewicht. Zijn voetpunt is `position`.
##   pop.zet("hond@postbode", "zit", 0)      pop.even("schrik", 0.5)      await pop.sprong(naar, 60, 0.5)      pop.plet(0.2)

const MS := {"praat": 170, "wuif": 190, "blij": 170, "juich": 160, "schrik": 110, "slaapt": 900, "kwispel": 150, "loop": 110, "niets": 1400, "rijdt": 130, "hoog": 700, "kijkt": 650,
	"schroef": 190, "verlegen": 420, "fladder": 90, "vlieg": 90}

var plaat := ""
var houding := "rust"                   ## blijft zo; met A en B wisselen de beeldjes
var kijkt := 0
var gewicht := 1.0
var lijf := Sprite2D.new()
var _even := ""
var _even_tot := 0.0
var _t := randf() * 3.0
var _knipper := randf_range(1.5, 4.0)
var _tw: Tween

func _init() -> void:
	lijf.centered = false
	add_child(lijf)

func zet(plaat_: String, houding_ := "rust", kijkt_ := 0) -> void:
	plaat = plaat_
	houding = houding_
	kijkt = kijkt_
	_teken()

func doe(houding_: String) -> void:
	houding = houding_
	_even = ""
	_teken()

func even(houding_: String, s: float) -> void:
	_even = houding_
	_even_tot = _t + s
	_teken()

func bestaat(h: String) -> bool:
	return _plaat(h) != null

func _plaat(h: String) -> Platen.Plaat:
	if plaat == "rem" and Platen.heeft("lijn", "rem/" + h): return Platen.plaat("lijn", "rem/" + h)          # wat Rem alleen hier doet
	var soort := plaat.get_slice("@", 0) if plaat != "rem" else "das"
	var drager := Kleren.drager_van(plaat)
	var q: Platen.Plaat = Kleren.plaat(drager, soort, h, kijkt) if drager != "" else null
	if q != null: return q
	var wie := "das" if plaat == "rem" else plaat
	if not Platen.heeft("dieren", wie + "/rust/0"): wie = soort            # nooit een houding zonder zijn eigen pak: dan is het een ander dier
	var naam := "%s/%s/%d" % [wie, h, kijkt]
	return Platen.plaat("dieren", naam) if Platen.heeft("dieren", naam) else null

func _teken() -> void:
	var h := _even if _even != "" else houding
	if h == "rust" and _knipper < 0.0: h = "knipper"
	var ms: float = MS.get(h, 180) / 1000.0
	var q := _plaat(h + "AB"[int(_t / ms) % 2])
	if q == null: q = _plaat(h)
	if q == null: q = _plaat("rust")
	if q == null: return
	lijf.texture = q.tex
	lijf.offset = q.schuif

func _process(delta: float) -> void:
	_t += delta
	_knipper -= delta
	if _knipper < -0.13: _knipper = randf_range(2.0, 4.6)
	if _even != "" and _t > _even_tot: _even = ""
	_teken()

## Het vlak op het toneel, ruim genoeg voor een vinger.
func vlak() -> Rect2:
	if lijf.texture == null: return Rect2(position - Vector2(20, 40), Vector2(40, 44))
	return Rect2(position + lijf.offset, lijf.texture.get_size())

func _nieuw() -> Tween:
	if _tw != null: _tw.kill()
	lijf.scale = Vector2.ONE
	lijf.position = Vector2.ZERO
	lijf.rotation = 0.0
	_tw = create_tween()
	return _tw

## Even plat en weer terug: neerkomen, slikken, een duw.
func plet(k := 0.16) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	k *= sqrt(gewicht)
	var t := _nieuw()
	t.tween_property(lijf, "scale", Vector2(1.0 + k, 1.0 - k), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(lijf, "scale", Vector2(1.0 - k * 0.55, 1.0 + k * 0.55), 0.10).set_trans(Tween.TRANS_SINE)
	t.tween_property(lijf, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func hup(hoog := 7.0, keer := 1) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := _nieuw()
	for i in keer:
		t.tween_property(lijf, "position:y", -hoog, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(lijf, "position:y", 0.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(lijf, "scale", Vector2(1.12, 0.88), 0.05)
		t.tween_property(lijf, "scale", Vector2.ONE, 0.09)

## Nee schudden, of rillen.
func schud(k := 2.0, keer := 3) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	var t := _nieuw()
	for i in keer:
		t.tween_property(lijf, "position:x", k, 0.045)
		t.tween_property(lijf, "position:x", -k, 0.07)
	t.tween_property(lijf, "position:x", 0.0, 0.04)

## In een boog ergens heen; wacht tot hij er is.
func sprong(naar: Vector2, hoog := 40.0, s := 0.45, draai := 0.0) -> void:
	if Hoofd.rust or not is_inside_tree():
		position = naar
		return
	var van := position
	var t := _nieuw()
	t.tween_property(lijf, "scale", Vector2(1.14, 0.84), 0.07)
	t.tween_callback(func() -> void: lijf.scale = Vector2(0.92, 1.10))
	t.tween_method(func(d: float) -> void:
		position = van.lerp(naar, d) - Vector2(0, sin(d * PI) * hoog)
		lijf.rotation = draai * d * TAU
	, 0.0, 1.0, s)
	await t.finished
	lijf.rotation = 0.0
	lijf.scale = Vector2.ONE
