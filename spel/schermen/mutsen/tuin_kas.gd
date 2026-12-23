# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/mutsen/tuin.gd"
## Het spel met de mutsen in de kas van Knol: overdag, binnen dwarrelt het, buiten is het droog en bruin, en de stroman kijkt door het glas. Met elk bed dat
## slaapt gaan er lampjes aan en wordt het licht zachter. Na het rijm (Platen.jaar = "winter") is het binnen groen en valt de sneeuw buiten.
## Alles van het spel staat waar het in de tuin ook staat; dit is alleen het decor. De platen: gereedschap/kunst/mutsen/kas.gd, en daar staan ook de maten van de bol.
## De mutsen blijven binnen: ze dwarrelen onder het dak tot ze aan de beurt zijn.

const HEMEL := {"": Color("b4bfcc"), "winter": Color("a5cbea")}
const BREED := 288.0                      ## zo breed is de vloer, dan begint hij opnieuw
const BOOM := Vector2(196, -116)
const STROMAN := Vector2(50, -94)
const GIETER := Vector2(110, -172)
const SPUL := [[["ton", 20, -84], ["tent", 226, -88]], [["potten", 212, -92], ["ton", 250, -86]]]      ## wat er achter elk bed staat
const BOVENOP := [Vector2(207, -146), Vector2(212, -156)]                                                ## en wat daarvan het hoogst is: daar blijft een muts hangen
const VLOKKEN := 44
## Het licht als de sla gaat slapen: alles wordt een beetje blauw, en rond het bed en langs de lampjes blijft het warm. In trapjes, dan blijft het pixelwerk.
const SCHEMER := """shader_type canvas_item;
render_mode blend_mul;

uniform float sterk = 0.0;       // 0 = dag
uniform vec2 maat = vec2(270.0, 680.0);

const vec3 KOEL = vec3(0.72, 0.73, 0.90);
const vec3 WARM = vec3(1.0, 0.94, 0.84);

void fragment() {
	vec2 p = floor(UV * maat);
	p.y -= maat.y - 340.0;                                 // y = 0 is de onderkant van het toneel
	float t = max(1.0 - length((p - vec2(140.0, -58.0)) / vec2(178.0, 104.0)), 0.75 - length((p - vec2(135.0, -160.0)) / vec2(230.0, 60.0)));
	t = clamp(ceil(clamp(t * 1.9, 0.0, 1.0) * 6.0 + mod(p.x + p.y, 2.0) * 0.4 - 0.4) / 6.0, 0.0, 1.0);
	COLOR = vec4(mix(vec3(1.0), mix(KOEL, WARM, t), sterk), 1.0);
}
"""

var _na := ""                             ## "_winter" na het rijm
var _lampen: Array = []
var _schemer := 0.0                       ## 0 = dag, 1 = alles slaapt
var _licht := ColorRect.new()

func _laad() -> void:
	_na = "_winter" if Platen.jaar == "winter" else ""
	_nacht = Platen._textuur("res://beeld/mutsen_kas.png")                 # die vindt zijn wintervorm zelf
	_grond = Platen._textuur("res://beeld/mutsen_kasvloer.png")
	_lampen = Platen._json("res://beeld/mutsen_kaslos.json").get("lampen", [])
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SCHEMER
	_licht.material = m
	_licht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_licht)
	_schemer = _wil()

## Zoveel van alle bedden doet mee: in de winter is het al avond als je binnenkomt.
func _deel(wat: String) -> float: return bedden.reduce(func(som: float, b: Bed) -> float: return som + b.get(wat), 0.0) / bedden.size()
func _wil() -> float: return maxf(_deel("slaapt"), 0.6 if _na != "" else 0.0)

func _process(delta: float) -> void:
	super(delta)
	_schemer = _wil() if Hoofd.rust else move_toward(_schemer, _wil(), delta * 0.5)
	_licht.visible = _schemer > 0.0
	_licht.position = Vector2(0, _top())
	_licht.size = Vector2(270, 340.0 - _top())
	(_licht.material as ShaderMaterial).set_shader_parameter("sterk", _schemer)
	(_licht.material as ShaderMaterial).set_shader_parameter("maat", _licht.size)

# ------------------------------------------------------------------ onder het dak

## De bol: rij y waar het dak begint, in kolom x.
static func dak(x: float) -> float: return -128.0 - 182.0 * sqrt(maxf(0.0, 1.0 - pow((x - 135.0) / 137.0, 2)))
static func voet(x: float) -> float: return -66.0 - 46.0 * sqrt(maxf(0.0, 1.0 - pow((x - 135.0) / 137.0, 2)))

## De kroon moet erbij in beeld, en niet veel meer.
func zakt(hoog: float, werk: float) -> float: return clampf((334.0 * scale.x - hoog) / werk, 0.5, 0.75)

func _maan() -> Vector2: return Vector2(0, 9999)                            # overdag
func _muts_boven() -> Vector2: return BOVENOP[mini(nr, bedden.size() - 1) % 2]

func _hoogste(i: int, lot: float) -> Vector2:
	var x := 135.0 + (lot - 0.5) * 200.0
	return Vector2(x + sin(tijd * 2.0 + i) * 3.0, dak(x) + 24.0 + fmod(i * 0.382, 1.0) * 38.0 + sin(tijd * 3.0 + i * 1.7) * 2.0)

func _valt(boven: Vector2, p: Vector2, t: float, _lot: float) -> Vector2: return Vector2(lerpf(boven.x, p.x, t * (2.0 - t)), lerpf(boven.y, p.y, t * t))

func _kop(b: Bed, w: Array) -> Vector2: return GIETER + Vector2(1, 15) if w[0] == "stroman" else super(b, w)      # de stroman staat buiten: zijn muts is voor de gieter

func _tik_toneel(p: Vector2) -> String: return "stroman" if Rect2(30, -160, 40, 66).has_point(p) else "gieter" if Rect2(90, -172, 40, 40).has_point(p) else ""

# ------------------------------------------------------------------ tekenen

static func _los(naam: String) -> Platen.Plaat: return Platen.plaat("mutsen_kaslos", naam)

func _leg_neer(naam: String, waar: Vector2, kleur := Color.WHITE) -> void:
	var q := _los(naam)
	draw_texture_rect_region(q.tex.atlas, Rect2((waar + q.schuif).round(), q.maat()), q.tex.region, kleur)

func _ver(b: Bed) -> void:
	var top := _top()
	draw_rect(Rect2(0, top, 270, maxf(0.0, -top - 400.0)), HEMEL["winter" if _na != "" else ""])
	for j in 3: for i in 2: draw_texture(_grond, Vector2(i * BREED - roundf(fposmod(kijk * TUSSEN, BREED)), -130.0 + j * 160.0))
	draw_texture(_nacht, Vector2(0, -400))
	if _na == "":
		var kleur := Dal.waarde("kleur")
		_leg_neer("boom/" + (kleur if kleur in ["goud", "rood", "roze"] else "goud"), BOOM)
	var lacht: bool = _net("stroman", 1.2) or b.fase == "gooi" and b.t > 1.0
	_leg_neer("stroman%s/%d" % [_na, 2 if lacht and fmod(tijd, 0.5) < 0.3 else 1 if fmod(tijd, 3.1) < 1.4 else 0], STROMAN)
	_leg_neer("gieter%s/%d" % [_na, 1 + int(tijd * 5.0) % 2 if _net("gieter", 1.0) or b.fase == "gooi" and _bezet("stroman") and b.t < b.eind else 0], GIETER)
	var aan := maxf(_deel("licht"), _wil() if _na != "" else 0.0) * _lampen.size()
	for i in _lampen.size(): if i < aan: _leg_neer("lamp/%d" % (i % 4), Vector2(_lampen[i][0], _lampen[i][1]), Color(1, 1, 1, 0.8 + 0.2 * sin(tijd * 2.0 + i * 2.1)))
	_dwarrel()

## Vlokken: binnen tot op de vloer, na het rijm alleen buiten.
func _dwarrel() -> void:
	for i in VLOKKEN:
		var x := 8.0 + fmod(i * 97.31, 254.0)
		var hoog := dak(x) + 8.0
		var laag := voet(x) - 12.0 if _na != "" else voet(x) + 6.0 + fmod(i * 13.7, 26.0)
		var t := fmod(tijd * (0.045 + 0.02 * fmod(i * 0.618, 1.0)) + i * 0.377, 1.0)
		var p := Vector2(x + sin(tijd * 0.9 + i * 1.3) * 5.0, lerpf(hoog, laag, t)).round()
		var d := 2.0 if i % 3 else 1.0
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(d, d)), Color(0.55, 0.62, 0.78, 0.35))
		draw_rect(Rect2(p, Vector2(d, d)), Color.WHITE)

func _achter(b: Bed, i: int, x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	for d: Array in SPUL[i % 2]: _leg_neer(d[0] + _na + ("" if d[0] == "ton" else "/0"), Vector2(d[1], d[2]))
	if b == bed() and _bezet("maan"): _zet("muts3/2", _muts_boven())

func _stroman(_b: Bed, _y: float) -> void: pass                             # die staat al achter het glas

## Goud op witte sneeuw: elk getal krijgt hier een dikkere rand.
func _cijfers(n: int, p: Vector2) -> void:
	for d: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1, 1)]: _reeks(n, p + d, Color("6a3f3a"))
	super(n, p)

func _reeks(n: int, p: Vector2, kleur: Color) -> void:
	var s := str(n)
	for i in s.length(): _zet("cijfer/" + s[i], p + Vector2(i * 8.0 - s.length() * 4.0, -6.0), kleur)
