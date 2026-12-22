# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een kikker van het koor (atlas `kikkers`): zit, zingt, springt, hangt als een ballon aan een koord, of kijkt over een rand. Zijn plaats (`position`) is zijn
## voetpunt in kunstpixels.
##   z.kwaak(230)                     een noot: de keel bol en een klein wipje        z.doe("lik#0", 300)      even iets anders
##   await z.spring(naar, 24, 260)    in een boog; een nieuwe sprong gaat voor        await z.schiet(44)       recht omhoog, van een hik
##   z.rand = true                    hij zit ergens in: onder de rand is niets van hem te zien
## Voor het lelieblad op je plank (`wie` = "blad") is er geen plaatje: dan zegt `wip` hoe ver het ding zelf opwipt.

signal klaar_met_springen()

const DIEP := {"boem": 13, "hik": 12, "piep": 10}      ## zoveel zakt een heel lijf als alleen de kop boven de rand uitkomt
const MOND := {"boem": 17.0, "hik": 15.0, "piep": 13.0, "blad": 6.0}
const RAND := [15.0, 1.0, 5.0]                         ## de rand waar hij in zit, van voren rond: [half zo breed, hoogte opzij, zoveel lager in het midden]

var wie := "boem"
var kop := "kop"                       ## of kop_sop
var houding := "zit"                   ## zit, kop (dan is `rand` waar), hoed, knop, hangt
var rand := false:
	set(w):
		rand = w
		if w and houding == "zit": houding = "kop"
var rechts := false
var praat := false                     ## hij zegt iets: zijn bek gaat open en dicht
var drijft := 0.0                      ## het blad onder hem deint
var wip := 0.0

var _keel := 0.0
var _keel_ms := 1.0
var _hard := 1.0
var _doet := ""
var _doet_ms := 0.0
var _doet_diep := -1
var _sprong := {}
var _land := 0.0
var _tijd := randf() * 3.0
var _nu := ""

func _init(wie_ := "boem") -> void:
	wie = wie_
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func springt() -> bool: return not _sprong.is_empty()

## Waar zijn bek is: daar komen de belletjes uit.
func mond() -> Vector2:
	return position + Vector2(-2.0 if not rechts else 2.0, -MOND[wie] + (DIEP.get(wie, 0) if rand else 0) + (22.0 if houding == "hangt" else 0.0))

## Het stuk waar je hem kunt aantikken, om zijn voetpunt.
func vlak() -> Rect2:
	if houding == "hangt": return Rect2(position + Vector2(-19, -4), Vector2(38, 40))
	return Rect2(position + Vector2(-20, -18 if rand else -32), Vector2(40, 30 if rand else 38))

func kwaak(ms := 230.0, hard := 1.0) -> void:
	_doet = ""
	_keel = ms
	_keel_ms = ms
	_hard = hard

## Een ander plaatje, zolang. `diep`: hoeveel zijn lijf onder de rand zit (alleen met `rand`); -1 = gewoon.
func doe(naam: String, ms: float, diep := -1) -> void:
	_doet = naam
	_doet_ms = ms
	_doet_diep = diep

func spring(naar: Vector2, hoog := 22.0, ms := 270.0, plaatje := "") -> void:
	if springt(): klaar_met_springen.emit()              # wie op de vorige sprong wacht gaat verder
	if absf(naar.x - position.x) > 3.0: rechts = naar.x > position.x
	if Hoofd.rust:
		position = naar
		return
	_keel = 0.0
	_doet = ""
	_sprong = {"van": position, "naar": naar, "hoog": hoog, "ms": ms, "t": 0.0, "b": plaatje}
	await klaar_met_springen

func schiet(hoog := 40.0, ms := 520.0) -> void:
	await spring(position, hoog, ms, "hik" if wie == "hik" else "spring#1")

func _process(delta: float) -> void:
	_tijd += delta
	var ms := delta * 1000.0
	_land = maxf(0.0, _land - ms)
	if _keel > 0.0: _keel -= ms
	if _doet != "":
		_doet_ms -= ms
		if _doet_ms <= 0.0: _doet = ""
	if springt():
		_sprong["t"] += ms / _sprong["ms"]
		var t: float = minf(1.0, _sprong["t"])
		position = _sprong["van"].lerp(_sprong["naar"], t)
		if t >= 1.0:
			_sprong = {}
			_land = 80.0
			klaar_met_springen.emit()
	_kijk()

## Welk plaatje, hoe hoog, en hoe diep onder de rand. Tekent alleen als dat verandert.
func _kijk() -> void:
	var naam := houding + "#0"
	var hoog := 0.0
	var diep := 0
	if rand: diep = DIEP.get(wie, 0) if houding != "kop" else 0
	if springt():
		var t: float = _sprong["t"]
		hoog = sin(t * PI) * _sprong["hoog"]
		naam = _sprong["b"] if _sprong["b"] != "" else "spring#0" if t < 0.3 else "spring#1" if t < 0.86 else "zit#0"
		if rand: diep = DIEP.get(wie, 0)
	elif _doet != "":
		naam = _doet
		if rand: diep = _doet_diep if _doet_diep >= 0 else DIEP.get(wie, 0)
	elif _keel > 0.0:
		naam = houding + "#1" if houding != "hangt" else "hangt#0"
		hoog = sin(clampf((_keel_ms - _keel) / 150.0, 0.0, 1.0) * PI) * (2.0 + 2.0 * _hard)
	elif houding == "hangt": naam = "hangt#%d" % [0, 1, 0, 2][int(_tijd * 1.7) % 4]
	elif praat: naam = houding + "#%d" % (int(_tijd * 7.0) % 2)
	elif rand and fmod(_tijd, 3.4) > 1.9: diep += 1                # hij dobbert
	if _land > 0.0: hoog = -1.0
	if naam.begins_with("kop"): naam = kop + naam.trim_prefix("kop")
	wip = hoog
	var nu := "%s|%s|%d|%d|%d" % [naam, rechts, roundi(hoog), diep, roundi(drijft)]
	if nu == _nu: return
	_nu = nu
	queue_redraw()

func beeld() -> String: return _nu.get_slice("|", 0)

func _draw() -> void:
	if wie == "blad" or _nu == "": return
	var d := _nu.split("|")
	var n := d[0].split("#")
	var naam := "%s/%s%s%s" % [wie, n[0], "@r" if rechts else "", "#" + n[1] if n.size() > 1 else ""]
	if not Platen.heeft("kikkers", naam): naam = naam.replace("/hoed", "/zit") if n[0] == "hoed" else "%s/zit#0" % wie
	var q := Platen.plaat("kikkers", naam)
	if q == null: return
	var p := q.schuif + Vector2(0, int(d[3]) - int(d[2]) + int(d[4]))
	var r := q.tex.region
	if not rand or d[0].begins_with("kop"):
		draw_texture_rect_region(q.tex.atlas, Rect2(p, r.size), r)
		if n[0] == "hoed" and naam.contains("/zit"):       # alleen Hik heeft een eigen hoed: een ander krijgt er een uit de regen
			var h := Platen.plaat("koor", "regen/hoed#0")
			if h != null: draw_texture(h.tex, p + Vector2(q.tex.region.size.x * 0.5 - 7.0, -5.0))
		return
	for x in int(r.size.x):                                # wat onder de rand zit zie je niet
		var u: float = (p.x + x + 0.5) / RAND[0]
		var h := clampf(roundf(RAND[1] + RAND[2] * sqrt(maxf(0.0, 1.0 - u * u))) - p.y, 0.0, r.size.y)
		if h > 0.0: draw_texture_rect_region(q.tex.atlas, Rect2(p.x + x, p.y, 1.0, h), Rect2(r.position.x + x, r.position.y, 1.0, h))
