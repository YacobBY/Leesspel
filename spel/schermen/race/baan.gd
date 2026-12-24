# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De baan van de race, in kunstpixels: lucht, verte, midden en grond die rondlopen, en daarop de lopers en wat er ligt. `x` is hoe ver op de baan, `r` hoeveel
## rijen dichter bij de kijker dan de eigen loper (min = erachter; daarop wordt gesorteerd), `y` hoe hoog (min = omhoog).
##   baan.ik  baan.ander  baan.ruiter          lopers: houding, x, y, r, rot; `doe("hap", 1.2)` = even
##   baan.zet({"beeld": "tak", "x": 300})      iets op de weg; ook "rij" [beelden] met "ms", "vel", "op" (een loper: het rijdt mee, x en y vanaf zijn rug)
##   baan.stof(p, n, beelden, kracht)          baan.strepen = 1.0: vaart die je ziet

const VEL := "race"
const B := 540.0
const LAGEN := {"verte": [0, 100, 0.30], "midden": [100, 90, 0.62], "grond": [190, 200, 1.0]}      ## rij in de plaat, hoogte, hoe snel hij meeschuift
const BAAN := 46.0                     ## op deze rij van de grond loopt de eigen loper
const LUCHT := ["8cc6ee", "9fd1f1", "b4ddf4", "cae8f4", "dff0ee", "f1f3e2"]
const TREDE := 46                      ## zo hoog is een kleur van de lucht, vanaf de einder omhoog; daartussen lopen ze in stipjes over
const MS := {"kruip": 240, "vaart": 90, "stap": 130, "galop": 62, "ren": 82, "blij": 220, "praat": 150, "hap": 200, "plat": 260, "klop": 170, "lig": 260, "rol": 170, "sluip": 330, "juich": 180, "houd": 110,
	"slaap": 700, "vlieg": 130, "loop": 120}

class Loper:
	var wie := ""
	var houding := "":
		set(w):
			if w != houding: t = 0.0
			houding = w
	var gewoon := ""
	var na := 0.0
	var x := 0.0
	var y := 0.0
	var r := 0.0
	var rot := 0.0
	var spiegel := false
	var tint := Color.WHITE
	var haast := 1.0                   ## zoveel sneller gaan zijn poten
	var t := 0.0
	var beelden := {}
	func doe(h: String, s: float) -> void:
		houding = h
		na = s
	func naam() -> String:
		if not beelden.has(houding):
			var n := 0
			while Platen.heeft(VEL, "%s/%s%d" % [wie, houding, n]): n += 1
			beelden[houding] = n
		var h := houding.rstrip("0123456789")
		return "%s/%s%s" % [wie, houding, str(int(t * 1000.0 / MS.get(h, 200)) % beelden[houding]) if beelden[houding] > 0 else ""]
	func leef(dt: float) -> void:
		t += dt * haast
		if na > 0.0:
			na -= dt
			if na <= 0.0: houding = gewoon

var ik := Loper.new()
var ander := Loper.new()
var ruiter := Loper.new()
var zicht := Vector2(270, 480)
var voet := 300.0                       ## de rij in beeld waar de eigen loper loopt ...
var voet_doel := 300.0                  ## ... en waar hij hoort: boven het vel
var boven := 0.0                        ## zoveel rijen zijn voor de knoppen
var naast := false                      ## de knoppen staan op de andere bladzij: het lijntje loopt van rand tot rand
var plek := 76.0                        ## hier in beeld loopt hij het liefst
var volgt := true
var strepen := 0.0
var schud := 0.0
var af := 0.0                           ## zo ver is de race, 0 tot 1
var reuzen: Array[Dictionary] = []      ## wie er groot over de rand van het pad kijkt: {"plaat", "gevoel", "x", "op"}
var cam := 0.0
var _af := 0.0
var _voor := 0.0
var _tuin := true
var _plaat: Texture2D
var _dingen: Array[Dictionary] = []
var _stof: Array[Dictionary] = []
var _rug := {}
var _t := 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

static var _luchtje: ImageTexture
static func _lucht() -> ImageTexture:
	if _luchtje == null:
		const PUNT := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
		var img := Image.create_empty(4, TREDE * LUCHT.size(), false, Image.FORMAT_RGBA8)
		for y in img.get_height(): for x in 4: img.set_pixel(x, y, Color(LUCHT[clampi(int(float(y) / TREDE + (PUNT[y % 4 * 4 + x] / 16.0 - 0.5) * 0.7), 0, LUCHT.size() - 1)]))
		_luchtje = ImageTexture.create_from_image(img)
	return _luchtje

func begin(tuin: bool) -> void:
	_tuin = tuin
	_plaat = Platen._textuur("res://beeld/race_%s.png" % ("tuin" if tuin else "strand"))
	_rug = Platen._json("res://beeld/race.json").get("rug", {})
	ik.wie = "haast" if tuin else "draf"
	ander.wie = "vlug" if tuin else "flap"
	ruiter.wie = "komma"
	ik.gewoon = "kruip0" if tuin else "praat0"
	ander.gewoon = "kruip0" if tuin else "zit"
	ruiter.gewoon = "zit"
	for l: Loper in [ik, ander, ruiter]: l.houding = l.gewoon
	ander.r = -26.0 if tuin else -22.0
	ander.x = 60.0 if tuin else 66.0
	plek = 76.0 if tuin else 84.0
	cam = -plek

func zet(d: Dictionary) -> Dictionary:
	d.merge({"x": 0.0, "y": 0.0, "r": 0.0, "rot": 0.0, "vel": VEL, "ms": 300.0, "wip": 0.0, "tint": Color.WHITE})
	_dingen.append(d)
	return d

func weg(d: Dictionary) -> void: _dingen.erase(d)
func mee() -> Array: return _dingen.filter(func(d: Dictionary) -> bool: return d.has("op"))

## `p` = [x, r, y]; `beelden` uit het vel.
func stof(x: float, r: float, y: float, n: int, beelden: Array, kracht := 40.0, kleur := Color.WHITE) -> void:
	if Hoofd.rust: return
	for i in n:
		var v := Vector2.from_angle(randf_range(-PI * 0.96, -PI * 0.04)) * kracht * randf_range(0.4, 1.2)
		_stof.append({"x": x + randf_range(-9, 9), "r": r, "y": y - randf_range(0, 5), "v": v, "b": beelden[i % beelden.size()], "t": 0.0, "duur": randf_range(0.4, 1.0), "g": 150.0, "k": kleur})
	if _stof.size() > 90: _stof = _stof.slice(_stof.size() - 90)

## Een los plaatje dat ergens heen drijft: een z, een druppel, een vlinder.
func los(beeld: String, x: float, r: float, y: float, v: Vector2, duur: float, zwaar := 0.0) -> void:
	if not Hoofd.rust: _stof.append({"x": x, "r": r, "y": y, "v": v, "b": beeld, "t": 0.0, "duur": duur, "g": zwaar, "k": Color.WHITE})

## Van de baan naar het beeld.
func punt(x: float, r := 0.0, y := 0.0) -> Vector2: return Vector2(roundf(x - cam), roundf(voet + r + y))

## Waar de ruiter zit, vanaf het voetpunt van wie hem draagt.
func rug() -> Vector2:
	if ik.wie == "draf":
		if ik.houding == "rol": return Vector2(-6, -50 - absf(sin(_t * 9.0)) * 5.0)          # hij rent boven op de buik mee
		var q: Array = _rug.get(ik.naam(), [0, -50])
		return Vector2(q[0], q[1] + 7)
	return {"plat": Vector2(-8, -8), "huis": Vector2(-6, -27), "vaart": Vector2(-14, -29), "slaap": Vector2(-8, -30)}.get(ik.houding, Vector2(-7, -30))

## Zo ver steekt zijn neus voor zijn voetpunt uit, als hij juicht.
static func neus(l: Loper) -> float:
	var q := Platen.plaat(VEL, l.wie + "/blij0") if Platen.heeft(VEL, l.wie + "/blij0") else Platen.plaat(VEL, l.wie + "/blij")
	return q.schuif.x + q.maat().x if q != null else 0.0

## Zo breed als hij is: waar je op kunt tikken.
func vak(l: Loper) -> Rect2:
	var q := Platen.plaat(VEL, l.naam())
	return Rect2(punt(l.x, l.r, l.y) + q.schuif, q.maat()) if q != null else Rect2()

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	for l: Loper in [ik, ander, ruiter]: l.leef(delta)
	var q := 1.0 if Hoofd.rust else 1.0 - exp(-delta * 4.0)
	if volgt: cam = lerpf(cam, ik.x - plek, q)
	voet = lerpf(voet, voet_doel, 1.0 if Hoofd.rust else 1.0 - exp(-delta * (14.0 if voet_doel < voet else 4.0)))          # het vel komt vlug omhoog
	schud = move_toward(schud, 0.0, delta * 8.0)
	_af = lerpf(_af, af, q * 0.4)
	_voor = lerpf(_voor, clampf((ander.x - ik.x) / 60.0, -1.0, 1.0), q)
	for d in _dingen:
		d["wip"] = maxf(0.0, d["wip"] - delta)
		if d.has("valt"): d["y"] = d["valt"] * (pow(fmod(_t * 0.8, 1.0), 2.0) - 1.0)          # het druppelt, steeds weer
	_dingen = _dingen.filter(func(d: Dictionary) -> bool: return d.has("op") or d["x"] > cam - 260.0)
	for s in _stof:
		s["t"] += delta
		s["v"].y += s["g"] * delta
		s["x"] += s["v"].x * delta
		s["y"] += s["v"].y * delta
	_stof = _stof.filter(func(s: Dictionary) -> bool: return s["t"] < s["duur"])
	queue_redraw()

func _laag(naam: String, y: float) -> void:
	var l: Array = LAGEN[naam]
	var x := fposmod(roundf(cam * l[2]), B)
	var tot := minf(zicht.x, B - x)
	draw_texture_rect_region(_plaat, Rect2(0, y, tot, l[1]), Rect2(x, l[0], tot, l[1]))
	if tot < zicht.x: draw_texture_rect_region(_plaat, Rect2(tot, y, zicht.x - tot, l[1]), Rect2(0, l[0], zicht.x - tot, l[1]))

func _draw() -> void:
	if _plaat == null: return
	draw_set_transform(Vector2(0, roundf(sin(_t * 60.0) * schud)))
	var grond := roundf(voet) - BAAN
	var einder := grond - (84.0 if _tuin else 100.0)
	var hoog := float(TREDE * LUCHT.size())
	draw_rect(Rect2(0, -8, zicht.x, maxf(8.0, einder - hoog + 8.0)), Color(LUCHT[0]))
	draw_texture_rect(_lucht(), Rect2(0, einder - hoog, zicht.x, hoog), true)
	draw_rect(Rect2(0, einder, zicht.x, 90), Color(LUCHT[-1]))
	for i in 4:
		var x := fposmod(i * 131.0 + 40.0 - cam * 0.06 - _t * 2.0, zicht.x + 110.0) - 50.0
		_teken("wolk%d" % (i % 2), Vector2(roundf(x), roundf(einder * [0.62, 0.30, 0.78, 0.46][i])), VEL, Color(1, 1, 1, 0.94))
	_laag("verte", grond - (92.0 if _tuin else 130.0))
	_laag("midden", grond - (78.0 if _tuin else 70.0) + (0.0 if _tuin else roundf(sin(_t * 1.1) * 2.0)))
	for d in reuzen: _teken_reus(d, grond)
	_laag("grond", grond)
	if grond + LAGEN["grond"][1] < zicht.y: draw_rect(Rect2(0, grond + 200.0, zicht.x, zicht.y), Color("744c3f") if _tuin else Color("f1d3a0"))
	var rij: Array = _dingen.filter(func(d: Dictionary) -> bool: return not d.has("op")) + [ander, ik]
	rij.sort_custom(func(a: Variant, b: Variant) -> bool: return a.r < b.r)
	for d: Variant in rij:
		if d is Loper: _teken_loper(d)
		else: _teken_ding(d, punt(d["x"], d["r"], d["y"]))
	for s in _stof: _teken(s["b"], punt(s["x"], s["r"], s["y"]), "dieren" if s["b"].begins_with("vlinder") else VEL, Color(s["k"], clampf((s["duur"] - s["t"]) * 4.0, 0.0, 1.0)))
	if strepen > 0.02: _teken_strepen()
	draw_set_transform(Vector2.ZERO)
	_teken_lijn()

func _teken(beeld: String, p: Vector2, vel := VEL, tint := Color.WHITE) -> void:
	var q := Platen.plaat(vel, beeld)
	if q != null and p.x + q.schuif.x < zicht.x and p.x + q.schuif.x + q.maat().x > 0.0: draw_texture(q.tex, p + q.schuif, tint)

func _teken_ding(d: Dictionary, p: Vector2) -> void:
	var beeld: String = d["beeld"] if d.has("beeld") else d["rij"][int(_t * 1000.0 / d["ms"]) % d["rij"].size()]
	if d.has("maak"):                                          # het dier van het kind, met zijn kleren aan
		var e: Platen.Plaat = d["maak"].call(int(_t * 1000.0 / d["ms"]) % d["rij"].size())
		if e != null: draw_texture(e.tex, p + e.schuif)
		return
	if d["wip"] > 0.0: p.x += roundf(sin(d["wip"] * 40.0) * 2.0)
	if d["rot"] == 0.0 and not d.get("spiegel", false):
		_teken(beeld, p, d["vel"], d["tint"])
		return
	var q := Platen.plaat(d["vel"], beeld)                      # draaien doet hij om zijn eigen midden
	var m := q.schuif + (q.maat() * 0.5).floor()
	draw_set_transform(p + m, d["rot"], Vector2(-1 if d.get("spiegel", false) else 1, 1))
	draw_texture(q.tex, -(q.maat() * 0.5).floor(), d["tint"])
	draw_set_transform(Vector2.ZERO)

func _teken_loper(l: Loper) -> void:
	var p := punt(l.x, l.r, l.y)
	if l.y <= 0.0: draw_texture_rect(_schaduw(), Rect2(p.x - (26.0 if l.wie != "draf" else 34.0), p.y - l.y - 3.0, 52.0 if l.wie != "draf" else 72.0, 8.0), false, Color(0.32, 0.22, 0.30, 0.26))
	draw_set_transform(p, l.rot, Vector2(-1 if l.spiegel else 1, 1))
	_teken_los(l.naam(), Vector2.ZERO, l.tint)
	if l == ik:
		var z := rug()
		for d: Dictionary in _dingen: if d.has("op") and d["r"] < 0.0: _op_rug(d, z)
		_teken_los(ruiter.naam(), z + Vector2(0, ruiter.y), Color.WHITE)
		for d: Dictionary in _dingen: if d.has("op") and d["r"] >= 0.0: _op_rug(d, z)
	draw_set_transform(Vector2.ZERO)

func _op_rug(d: Dictionary, z: Vector2) -> void:
	_teken_los(d["beeld"] if d.has("beeld") else d["rij"][int(_t * 1000.0 / d["ms"]) % d["rij"].size()], (z + Vector2(d["x"], d["y"])).round(), d["tint"], d["vel"])

func _teken_los(beeld: String, p: Vector2, tint: Color, vel := VEL) -> void:
	var q := Platen.plaat(vel, beeld)
	if q != null: draw_texture(q.tex, p + q.schuif, tint)

static var _sch: Texture2D
static func _schaduw() -> Texture2D:
	if _sch == null:
		var img := Image.create_empty(26, 5, false, Image.FORMAT_RGBA8)
		for y in 5: for x in 26: if Vector2((x - 12.5) / 13.0, (y - 2.0) / 2.6).length() < 1.0: img.set_pixel(x, y, Color.WHITE)
		_sch = ImageTexture.create_from_image(img)
	return _sch

func _teken_reus(d: Dictionary, grond: float) -> void:
	if d["op"] <= 0.0: return
	var q := Platen.portret(str(d["plaat"]).get_slice("@", 0), d["gevoel"], [0, 1, 2, 1][int(_t * 9.0) % 4] if d.get("praat", false) else "dicht" if fmod(_t + d["x"], 3.7) < 0.12 else 0, str(d["plaat"]).get_slice("@", 1))
	if q != null: draw_texture(q.tex, Vector2(roundf(d["x"] - cam - 44.0), roundf(grond + 14.0 - 84.0 * d["op"] - (2.0 if fmod(_t, 1.8) < 0.9 else 0.0))))

func _teken_strepen() -> void:
	for i in 16:
		var h := fposmod(i * 0.618 + floorf(_t * 5.0 + i * 0.37) * 0.283, 1.0)
		var u := fposmod(_t * 5.0 + i * 0.37, 1.0)
		var lang := 26.0 + 50.0 * fposmod(i * 0.41, 1.0)
		draw_rect(Rect2(roundf(zicht.x * (1.25 - 1.6 * u)), roundf(voet + 14.0 - h * 120.0), roundf(lang), 1.0 + i % 2), Color(1, 1, 1, 0.75 * strepen))

## Bovenin: een lijntje met de vlag, en waar de twee nu zijn. Geen klok en geen getal.
func _teken_lijn() -> void:
	var x0 := 70.0 if not naast else 20.0
	var b := zicht.x - x0 - (54.0 if not naast else 24.0)
	var y := boven + 27.0
	draw_rect(Rect2(x0 - 1, y - 1, b + 2, 5), Color(0.29, 0.25, 0.28, 0.55))
	draw_rect(Rect2(x0, y, b, 3), Color("fffdf6"))
	var m := x0 + 10.0 + (b - 24.0) * _af
	for q: Array in [["vlag", x0 + b - 2.0, y + 3.0], [ander.wie, clampf(m + _voor * 15.0, x0 + 6.0, x0 + b), y - 2.0], [ik.wie, m, y + 14.0]]:
		draw_set_transform(Vector2(roundf(q[1]), roundf(q[2])), 0.0, Vector2(2, 2))
		_teken_los("mini/" + q[0], Vector2.ZERO, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
