# SPDX-License-Identifier: GPL-3.0-or-later
class_name Prent
extends Control
## De tekening die het maatje groot ophoudt, met het stuk steen dat in de hap past. Hangt over de wereld (wereld.hang_op) en blijft staan terwijl er gepraat en
## gelezen wordt: het gesprek laat zijn portretten zolang weg. Platen in beeld/afl<nr>: prent/blad, prent/stuk (zelfde voetpunt als het blad) en prent/heel.
##   ["beeld", "prent_open"]     het blad rolt open, de steen hangt ernaast
##   ["beeld", "prent_blad"]     alleen het blad; de steen komt pas bij prent_past, uit de tas van onderen
##   ["beeld", "prent_past"]     de steen schuift in de hap, en de krul loopt door
##   ["beeld", "prent_weg"]

const LOS := Vector2(34, 22)           ## zo ver hangt de steen er eerst naast (kunstpixels)

static var nu: Prent

var _q := {}                           ## naam -> Platen.Plaat
var _open := 0.0
var _past := 0.0
var _t := 0.0
var _gloei := 0.0
var _van := 0.0                        ## 1 = de steen is nog beneden, uit beeld
var _heel := false
var _zonder := false                   ## de steen is er nog niet bij
var _vonk: Array[Dictionary] = []

static func toon(naam: String, wereld: Scherm) -> void:
	match naam:
		"prent_open", "prent_blad":
			if is_instance_valid(nu): nu.free()
			nu = Prent.new()
			if not nu._laad():
				nu.free()
				nu = null
				return
			nu._zonder = naam == "prent_blad"
			wereld.call("hang_op", nu)
			nu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			await nu._rol_open()
		"prent_past": if is_instance_valid(nu): await nu._schuif()
		"prent_weg": if is_instance_valid(nu): await nu._weg()

## Ligt er nu een prent? Dan staat er geen portret voor.
static func ligt() -> bool: return is_instance_valid(nu) and nu.is_inside_tree() and not nu.is_queued_for_deletion()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _exit_tree() -> void: if nu == self: nu = null

func _laad() -> bool:
	for naam: String in ["blad", "stuk", "heel"]:
		for vel: String in ["afl%d" % Dal.nummer(), "dal5"]:
			if Platen.heeft(vel, "prent/" + naam):
				_q[naam] = Platen.plaat(vel, "prent/" + naam)
				break
	return _q.has("blad")

func _tween(eig: String, naar: float, s: float, trans := Tween.TRANS_CUBIC) -> void:
	if Hoofd.rust:
		set(eig, naar)
		queue_redraw()
		return
	await create_tween().tween_property(self, eig, naar, s).set_trans(trans).set_ease(Tween.EASE_IN_OUT).finished

func _rol_open() -> void:
	Geluid.speel("papier")
	await _tween("_open", 1.0, 0.7, Tween.TRANS_BACK)

func _schuif() -> void:
	if _zonder:                                          # eerst komt hij uit de tas
		_zonder = false
		_van = 1.0
		Geluid.speel("tas_open")
		await _tween("_van", 0.0, 0.6)
	await _tween("_past", 1.0, 1.1)
	_heel = true
	Geluid.speel("steen")
	Geluid.speel("gelukt", -5.0)
	if Hoofd.rust: return
	for i in 16: _vonk.append({"hoek": i / 16.0 * TAU, "t": 0.0})
	_gloei = 1.0
	await _tween("_gloei", 0.0, 1.3)

func _weg() -> void:
	await _tween("_open", 0.0, 0.35)
	queue_free()

func _process(delta: float) -> void:
	_t += delta
	for v in _vonk: v["t"] += delta
	_vonk = _vonk.filter(func(v: Dictionary) -> bool: return v["t"] < 0.9)
	queue_redraw()

## Het stuk scherm boven het vel: daar ligt de prent midden in.
func _ruimte() -> Rect2:
	var b := Hoofd.nu.blad() if Hoofd.nu != null else null
	var tot := minf(size.y, size.x * 4.0 / 3.0)
	if b != null and not Hoofd.boek and b.has_method("vel_boven"): tot = minf(size.y - 60.0, float(b.call("vel_boven")) - 20.0)
	var van: float = Hoofd.randen[1] + 14.0
	return Rect2(12.0, van, size.x - 24.0, maxf(80.0, tot - van))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Stijl.INKT, 0.46 * clampf(_open, 0.0, 1.0)))
	var blad: Platen.Plaat = _q["heel"] if _heel and _q.has("heel") else _q["blad"]
	var r := _ruimte()
	var s := maxf(0.01, get_viewport().get_final_transform().get_scale().x)
	var m := blad.maat()
	var k := maxf(1.0, floorf(minf(r.size.x * 0.86 / (m.x + 10.0), r.size.y * 0.96 / m.y) * s)) / s
	var hoog := m.y * clampf(_open, 0.02, 1.2)
	var naast := 0.0                                       # in het boek past ook de steen die er nog naast hangt op de plaat
	if Hoofd.boek and _q.has("stuk"):
		naast = maxf(0.0, _q["stuk"].schuif.x - blad.schuif.x + _q["stuk"].maat().x + LOS.x + 4.0 - m.x)
		k = maxf(1.0, floorf(minf(r.size.x / (m.x + naast), r.size.y * 0.96 / m.y) * s)) / s
	var links := ((r.get_center() - Vector2(m.x + naast * (1.0 - _past), hoog) * 0.5 * k) / k).round() * k
	draw_texture_rect(blad.tex, Rect2(links, Vector2(m.x, hoog) * k), false)
	if _q.has("stuk") and not _heel and not _zonder:
		var stuk: Platen.Plaat = _q["stuk"]
		var los := LOS * (1.0 - _past) + Vector2(0.0, 120.0 * _van) + Vector2(0.0, sin(_t * 2.2) * 1.6) * (1.0 - _past)
		var p := links + ((stuk.schuif - blad.schuif) + los).round() * k
		draw_texture_rect(stuk.tex, Rect2(p + Vector2(2, 3) * k * (1.0 - _past), stuk.maat() * k), false, Color(Stijl.INKT, 0.3 * (1.0 - _past) * clampf(_open, 0.0, 1.0)))
		draw_texture_rect(stuk.tex, Rect2(p, stuk.maat() * k), false, Color(1, 1, 1, clampf(_open * 2.0 - 1.0, 0.0, 1.0)))
	if _heel and _q.has("stuk"):
		var stuk: Platen.Plaat = _q["stuk"]
		var p := links + (stuk.schuif - blad.schuif) * k
		if _gloei > 0.0: draw_texture_rect(stuk.tex, Rect2(p, stuk.maat() * k), false, Color(1.6, 1.6, 1.5, 0.55 * _gloei))
		for v in _vonk:
			var q: Vector2 = p + stuk.maat() * 0.5 * k + Vector2.from_angle(v["hoek"]) * (stuk.maat().x * 0.42 + v["t"] * 34.0) * k
			var a := 1.0 - float(v["t"]) / 0.9
			for o: Vector2 in [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_rect(Rect2(((q / k).round() + o) * k, Vector2(k, k)), Color(1.0, 0.95, 0.68, a if o == Vector2.ZERO else a * 0.6))
