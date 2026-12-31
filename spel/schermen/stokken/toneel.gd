# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De berg met 99 deurtjes, en Flap die achter stokken aan rent. Alles in kunstpixels: x vanaf het begin van deur 1 (deur n staat op (n - 0,5) * DEUR), y omhoog
## negatief vanaf de onderrand van het toneel. Er wordt alleen getekend als er iets beweegt.
##   zet(27)   await ren("gh", 37, van)   await open("bad", 47, 56)   await dicht()   await loop_naar(27)   lijn = [27, 56]

const DEUR := 14.0
const LANG := 1386.0
const EIND := 160
const RING := 420
const HOOG := 230.0
const STOEP := -62.0                 ## hier staan de deuren
const PAD := -19.0                   ## hier loopt Flap
const NAAM := 58.0                   ## zo hoog boven de stoep hangt het nummer, op de bult
const TIL := 42.0                    ## zoveel hoger staat alles als de getallenlijn er is
const Regels := preload("res://schermen/stokken/regels.gd")

var kijk := 0.0                      ## het midden van het beeld
var flap := 0.0
var spreker := ""                    ## wie er nu zijn mond beweegt
var bek: Array = []                  ## de stokken die hij al heeft
var post := {}                       ## deuren die hun brief kregen
var deur := 0                        ## boven deze deur hangt het nummer
var hol := {}                        ## {"deur", "wie", "s": 0 tot 1}
var lijn: Array = []:                ## [van, naar] of []
	set(w):
		if (w.is_empty()) != lijn.is_empty() and not Hoofd.rust: create_tween().tween_property(self, "_til", 0.0 if w.is_empty() else TIL, 0.4).set_trans(Tween.TRANS_SINE)
		else: _til = 0.0 if w.is_empty() else TIL
		if w != lijn: sprongen = [w[0]] if not w.is_empty() else []
		lijn = w
var sprongen: Array = []             ## waar Flap op de lijn al was

var _p := 4.0 / 3.0
var _til := 0.0
var _hoog := 0.0                     ## hoe hoog hij springt
var _kant := 0                       ## 0 = naar rechts, 3 = naar links
var _doet := ""                      ## een houding, of "" = hij wacht
var _doet_tot := 0.0
var _rent := false
var _opzij := 0.0
var _stok := {}                      ## de stok in de lucht: {"k", "x", "y", "i"}
var _wip := 0.0                      ## het bord veert na
var _brief_t := 0.0                  ## 0 = bij Flap, 1 = bij wie opendoet
var _bij := [0, 0]                   ## de twee getallen naast het hol
var _snippers: Array = []
var _t := 0.0
var _beeld := -1
var _teken := false

static func x_van(n: float) -> float: return (n - 0.5) * DEUR

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST

func zet(n: int) -> void:
	flap = x_van(n)
	kijk = flap
	deur = n
	bek.clear()
	hol = {}
	_opzij = 0.0
	if not lijn.is_empty(): sprongen = [lijn[0]]
	_teken = true

## Waar iets in beeld is, in eenheden. wie: "flap", "komma", "buur"
func waar(wie: String) -> float:
	var x := x_van(hol["deur"]) if wie == "buur" and not hol.is_empty() else flap + _opzij + (0.0 if wie == "flap" else -16.0 if _kant == 0 else 16.0)
	return (x - _links()) * _p

func _links() -> float: return roundf(clampf(kijk, -15.0, LANG + 15.0)) - 135.0

## Even iets doen: zijn oren spitsen bij een woord, of juichen.
func doe(houding: String, s := 0.35) -> void:
	_doet = houding
	_doet_tot = _t + s

# ------------------------------------------------------------------ bewegen

func _over(s: float, f: Callable) -> void:
	if Hoofd.rust:
		f.call(1.0)
		await get_tree().process_frame
	else: await create_tween().tween_method(f, 0.0, 1.0, s).finished

## Een stok vliegt uit de werkplank (`van`, in eenheden) naar deur n, en Flap erachteraan.
func ren(k: String, n: int, van: Vector2, s: float) -> void:
	var x0 := flap
	var x1 := x_van(n) if n >= 1 and n <= 99 else -92.0 if n < 1 else LANG + 92.0      # in de beek
	var nat := n < 1 or n > 99
	var start := Vector2(van.x / _p + _links(), van.y / _p)
	_kant = 0 if x1 > x0 else 3
	_rent = true
	var boog := 74.0 if k[0] == "g" else 40.0
	Geluid.speel("zwiep")
	await _over(s, func(t: float) -> void:
		var w := minf(1.0, t / 0.72)
		_stok = {"k": k, "x": lerpf(start.x, x1, w), "y": lerpf(start.y, PAD, w) - boog * 4.0 * w * (1.0 - w), "i": int(t * s * 14.0) % 4 if w < 1.0 else 0}
		var r := clampf((t - 0.12) / 0.88, 0.0, 1.0)
		r = r * r * (3.0 - 2.0 * r)
		flap = lerpf(x0, x1, r)
		kijk = flap
		_hoog = 20.0 * sin(PI * clampf((r - 0.55) / 0.45, 0.0, 1.0)))
	_stok = {}
	_rent = false
	_hoog = 0.0
	if nat:
		deur = 0
		return
	bek.append(k)
	deur = n
	_wip = 1.0
	sprongen.append(n)
	Geluid.speel("stap_gras")
	Geluid.speel("klop", -6.0)
	doe("juich", 0.3)

## Terug naar een deur, met alle stokken in zijn bek; of vast naar het volgende begin.
func loop_naar(n: int, s := 1.1) -> void:
	var x0 := flap
	var x1 := x_van(n)
	_kant = 0 if x1 >= x0 else 3
	deur = 0
	_rent = true
	Geluid.speel("woef")
	await _over(s, func(t: float) -> void:
		flap = lerpf(x0, x1, t * t * (3.0 - 2.0 * t))
		kijk = flap)
	_rent = false
	_kant = 0
	zet(n)
	_wip = 1.0

## De deur waar hij staat gaat open. `eind`, `naar`: de twee getallen die ernaast komen.
func open(wie: String, eind: int, naar: int) -> void:
	_bij = [eind, naar]
	_kant = 0
	_brief_t = 0.0
	if wie == "beek":
		doe("schrik", 1.6)
		await _over(0.7, func(t: float) -> void: hol = {"deur": eind, "wie": wie, "s": t})
		return
	Geluid.speel("deur")
	hol = {"deur": eind, "wie": wie, "s": 0.0}
	await _over(0.45, func(t: float) -> void:
		hol["s"] = t
		_opzij = -66.0 * t)

func geef_brief() -> void:
	Geluid.speel("papier")
	await _over(0.5, func(t: float) -> void: _brief_t = t)

func dicht() -> void:
	if hol["wie"] != "beek":
		Geluid.speel("deur_dicht")
		await _over(0.25, func(t: float) -> void:
			hol["s"] = 1.0 - t
			_opzij = -66.0 * (1.0 - t))
	hol = {}
	_teken = true

## Snippers voor een feestje.
func feest() -> void:
	doe("juich", 2.0)
	if Hoofd.rust: return
	for i in 26: _snippers.append([Vector2(x_van(hol["deur"]) + randf_range(-20, 20), -70.0), Vector2(randf_range(-60, 60), randf_range(-120, -50)), randi() % 3])

func _process(delta: float) -> void:
	_t += delta
	for q: Array in _snippers:
		q[1].y += 160.0 * delta
		q[0] += q[1] * delta
	_snippers = _snippers.filter(func(q: Array) -> bool: return q[0].y < 0.0)
	_wip = maxf(0.0, _wip - delta * 3.0)
	if _doet != "" and _t > _doet_tot: _doet = ""
	var druk := _rent or not _snippers.is_empty() or _wip > 0.0 or not hol.is_empty() or _til != 0.0 and _til != TIL
	var beeld := int(_t * 7.0)
	if druk or _teken or beeld != _beeld and (spreker != "" or _doet != "" or beeld % 7 == 0):
		_beeld = beeld
		_teken = false
		queue_redraw()

# ------------------------------------------------------------------ tekenen

func _pl(naam: String, x: float, y: float) -> void: _plaat(Platen.plaat("stokken", naam), x, y)
func _plaat(q: Platen.Plaat, x: float, y: float) -> void:
	if q != null: draw_texture_rect_region(q.tex.atlas, Rect2(Vector2(x, y).round() + q.schuif, q.tex.region.size), q.tex.region)

func _vel(naam: String) -> Texture2D: return Platen._textuur("res://beeld/stokken_%s.png" % naam)

## Tekst met zijn midden op (x, y): in eenheden, dan is hij scherp.
func _tekst(t: String, x: float, y: float, maat: float) -> void:
	var g := roundi(maat * _p)
	var b := Stijl.LEES.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x
	draw_set_transform(Vector2.ZERO)
	draw_string(Stijl.LEES, Vector2(x * _p - b * 0.5, size.y + y * _p + g * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, g, Stijl.INKT)

func _draw() -> void:
	_p = size.x / 270.0
	var maat := Vector2(_p, _p)
	var vast := Transform2D(0.0, maat, 0.0, Vector2(0.0, size.y))
	draw_set_transform_matrix(vast)
	draw_texture(_vel("lucht"), Vector2(0.0, -341.0))
	if size.y / _p > 341.0: draw_rect(Rect2(0.0, -size.y / _p, 270.0, size.y / _p - 340.0), Color("8cc6ee"))
	var l := _links()
	var til := roundf(_til)
	draw_texture_rect_region(_vel("ver"), Rect2(0.0, -HOOG - til, 270.0, 200.0), Rect2(roundf(100.0 + kijk / LANG * 200.0) - 100.0, 0.0, 270.0, 200.0))
	draw_set_transform_matrix(vast.translated_local(Vector2(-l, -til)))
	_berg(l)
	var van := maxi(1, floori(l / DEUR) - 1)
	var tot := mini(99, ceili((l + 270.0) / DEUR) + 2)
	for n in range(van, tot + 1): if n % 2: _pl("bult/%d" % (hash(n * 57) % 4), x_van(minf(n + 0.5, 99.0)), STOEP + 1.0)      # twee deuren in een hol
	for n in range(van, tot + 1): _deurtje(n)
	if deur > 0 and hol.is_empty(): _nummer(deur, x_van(deur), STOEP - NAAM - 6.0 * sin(_wip * PI), "bord", 17.0, vast, l, til)
	if not hol.is_empty(): _hol(vast, l, til)
	_flap()
	for q: Array in _snippers: _plaat(Platen.plaat("gemeen", "deeltje/%s#%d" % [["hart", "ster", "blad"][q[2]], 0]), q[0].x, q[0].y)
	if not _stok.is_empty(): _pl("%s/%d" % ["groot" if _stok["k"][0] == "g" else "klein", _stok["i"]], _stok["x"], _stok["y"])
	draw_set_transform_matrix(vast)
	if til > 0.0 and not lijn.is_empty(): _lijn(TIL - til)

func _berg(l: float) -> void:
	var t := _vel("berg")
	for i in range(maxi(0, floori(l / RING)), 4):
		var x := maxf(l, i * RING)
		var tot := minf(minf((i + 1) * RING, LANG), l + 270.0)
		if tot > x: draw_texture_rect_region(t, Rect2(x, -HOOG, tot - x, HOOG), Rect2(x - i * RING, 0.0, tot - x, HOOG))
	if l < 0.0: draw_texture_rect_region(t, Rect2(-EIND, -HOOG, EIND, HOOG), Rect2(RING, 0.0, EIND, HOOG))
	if l + 270.0 > LANG: draw_texture_rect_region(t, Rect2(LANG, -HOOG, EIND, HOOG), Rect2(RING + EIND, 0.0, EIND, HOOG))

func _deurtje(n: int) -> void:
	_pl("%s/%d" % ["open" if post.has(n) else "deur", n % 5], x_van(n), STOEP)
	if post.has(n): _pl("wapper", x_van(n), STOEP - 25.0)
	var h := hash(n * 31)
	if h % 3 == 0: _pl("erbij/%d" % (h / 3 % 4), x_van(n) + 7.0, STOEP + 4.0)

func _nummer(n: int, x: float, y: float, plaat: String, maat: float, vast: Transform2D, l: float, til: float) -> void:
	_pl(plaat, x, y)
	_tekst(str(n), x - l, roundf(y) - til, maat)
	draw_set_transform_matrix(vast.translated_local(Vector2(-l, -til)))

## Wie er opendoet, van dichtbij; met het nummer van de deur en het getal op de brief ernaast.
func _hol(vast: Transform2D, l: float, til: float) -> void:
	var nat: bool = hol["wie"] == "beek"
	var s: float = hol["s"]
	if nat:
		if s < 1.0: _pl("plons", flap, PAD + 10.0 * s)
		return
	var x := x_van(hol["deur"])
	var y := lerpf(STOEP, -35.0, s)
	draw_set_transform_matrix(vast.translated_local(Vector2(x - l, y - til)).scaled_local(Vector2.ONE * lerpf(0.22, 1.0, s)))
	_pl("hol/%d" % (int(hol["deur"]) % 5), 0.0, 0.0)
	var i := int(_t * (6.0 if spreker == "buur" else 2.5)) % 2
	if hol["wie"] == "bezem": i = int(s >= 1.0)
	if s > 0.4: _pl("buur/%s%d" % [hol["wie"], i], 0.0, 0.0)
	draw_set_transform_matrix(vast.translated_local(Vector2(-l, -til)))
	if s < 1.0: return
	var h := -112.0 + til * 0.24         # met de getallenlijn erbij onder de knop van Komma
	_nummer(_bij[0], x - 67.0, h, "bord_groot", 28.0, vast, l, til)
	if _brief_t > 0.0 and _brief_t < 1.0: _pl("brief", lerpf(x + 84.0, x, _brief_t), lerpf(h, -60.0, _brief_t))
	elif _brief_t == 0.0: _nummer(_bij[1], x + 84.0, h, "brief", 28.0, vast, l, til)

func _flap() -> void:
	var h := _doet
	if _rent: h = "juich" if _hoog > 6.0 else ["loopA", "loopM", "loopB", "loopM"][int(_t * 13.0) % 4]
	elif spreker == "flap": h = ["praatA", "praatB"][int(_t * 7.0) % 2]
	elif h == "juich": h = ["juichA", "juichB"][int(_t * 7.0) % 2]
	elif h == "": h = "knipper" if fposmod(_t, 3.7) < 0.15 else "rust"
	var kant := Vector2(flap + _opzij, PAD - _hoog)
	var naar := 1.0 if _kant == 0 else -1.0
	var nat: bool = hol.get("wie", "") == "beek"
	if nat: kant.y += 12.0
	var muis := "schrik" if _rent or nat else "praat" if spreker == "komma" and int(_t * 7.0) % 2 else "zit"
	_plaat(Platen.dier("hond", h, _kant, "postbode"), kant.x, kant.y)
	_plaat(Kleren.of_gewoon("komma", "muis", muis, _kant), kant.x - 13.0 * naar, kant.y - 20.0 - (2.0 if _rent and int(_t * 13.0) % 2 else 0.0))      # voor zijn staart, anders zie je hem niet
	if nat:                              # tot zijn buik in de beek
		draw_rect(Rect2(kant.x - 34.0, kant.y - 10.0, 68.0, 26.0), Color("a4dae8"))
		draw_rect(Rect2(kant.x - 30.0, kant.y - 11.0, 60.0, 2.0), Color("e2f6f4"))
	for i in bek.size(): _pl("%s/0" % ("groot" if bek[i][0] == "g" else "klein"), kant.x + 13.0 * naar, kant.y - 8.0 - 3.5 * i)

## De getallenlijn: om de tien een streep met een getal, vanaf waar Flap begon, en een vlag waar de brief heen moet.
func _lijn(zak: float) -> void:
	var naar: int = lijn[1]
	var van: int = lijn[0]
	var kant := signi(naar - van)
	var tien := ceili(absf(naar - van) / 10.0)
	var a := van if kant > 0 else van - 10 * tien
	var x := func(n: float) -> float: return clampf(24.0 + (n - a) * 222.0 / (10.0 * tien), 6.0, 264.0)
	draw_rect(Rect2(0.0, zak - TIL, 270.0, TIL), Stijl.PAPIER)
	draw_rect(Rect2(0.0, zak - TIL, 270.0, 1.0), Stijl.RAND)
	draw_rect(Rect2(8.0, zak - 20.0, 254.0, 2.0), Stijl.INKT)
	for i in 10 * tien + 1: draw_rect(Rect2(x.call(a + i) - 0.5, zak - (24.0 if i % 10 == 0 else 21.0), 1.0, 7.0 if i % 10 == 0 else 3.0), Stijl.INKT)
	var v: float = x.call(naar)
	draw_rect(Rect2(v - 0.5, zak - 39.0, 1.0, 20.0), Stijl.RAND)
	draw_colored_polygon(PackedVector2Array([Vector2(v, zak - 39.0), Vector2(v + 9.0, zak - 36.0), Vector2(v, zak - 33.0)]), Color("de6f62"))
	for i in sprongen.size() - 1:
		var p0: float = x.call(sprongen[i])
		var p1: float = x.call(sprongen[i + 1])
		var boog := PackedVector2Array()
		for j in 13: boog.append(Vector2(lerpf(p0, p1, j / 12.0), zak - 21.0 - sin(PI * j / 12.0) * (12.0 if absf(p1 - p0) > 12.0 else 6.0)))
		draw_polyline(boog, Stijl.GELEZEN, 1.2)
	draw_circle(Vector2(x.call(sprongen[-1]), zak - 21.0), 2.6, Stijl.GELEZEN)
	for i in tien + 1:
		_tekst(str(a + 10 * i), x.call(a + 10 * i), zak - 8.5, 16.5)
		draw_set_transform_matrix(Transform2D(0.0, Vector2(_p, _p), 0.0, Vector2(0.0, size.y)))
