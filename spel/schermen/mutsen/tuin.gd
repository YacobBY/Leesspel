# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De moestuin bij nacht, in kunstpixels: (0, 0) is links onder op het toneel, omhoog is min. De bedden liggen naast elkaar, `kijk` zegt voor welk je staat.
##   begin([[4, 7], ..], nr)     await gooi(23): er vliegen precies 23 mutsen      await terug(): ze gaan weer in de mand, de deken erover
##   await feest()               lampjes aan, en slapen           await naar(1): naar het volgende bed      hulp = 2 (gloed en naden) of 3 (ook de getallen)
## Het tweede toneel is tuin_kas.gd: hetzelfde spel op dezelfde plekken, in de kas van Knol. Wat daar anders is staat hieronder bij elkaar, onder "het toneel".

const Regels := preload("res://schermen/mutsen/regels.gd")
const Dracht := preload("res://schermen/wereld/dracht.gd")
const TUSSEN := 300.0                     ## van bed tot bed
const SCHUIN := 10.0 / 16.0               ## elke rij naar achteren ligt 16 hoger en 10 naar links
const ROL := 11                           ## zo dik is de opgerolde deken
const STAAT := {"stroman": 50.0, "komma": 90.0, "bord": 134.0, "mand": 180.0, "knol": 226.0}
const DECOR := [["kas", 214.0, -112.0], ["tent", 224.0, -100.0], ["pompoen", 206.0, -94.0]]
const LUCHT := Color("2c3568")
const TOON := [0, 4, 7, 12, 16]
const KLINKT := {"maan": "tinkel", "slak": "giechel", "stroman": "ratel", "knol": "plop", "komma": "giechel", "gieter": "piep"}

class Bed:
	var rijen := 0
	var lang := 0
	var n := -1                           ## zoveel mutsen zijn er gegooid; -1 = nog geen
	var fase := "koud"                    ## koud, gooi, ligt, terug, slaap
	var t := 0.0                          ## s sinds het begin van deze fase
	var eind := 0.0
	var vol := 0.0                        ## toen lag de laatste muts op een krop
	var tempo := 1.0
	var bij: Array = []                   ## per muts op wie hij komt (Regels.waar), waar dat is, en wanneer
	var plek: Array[Vector2] = []
	var land: Array[float] = []
	var doek := 0.0                       ## 0 = erover, 1 = opgerold
	var licht := 0.0
	var slaapt := 0.0                     ## welk deel al slaapt
	func _init(b: Array) -> void:
		rijen = b[0]
		lang = b[1]
	func stap() -> float: return clampf(floorf(208.0 / lang), 20.0, 26.0)
	func links() -> float: return maxf(50.0, roundf(135.0 - ((lang - 1) * stap() + 20.0 - (rijen - 1) * 10.0) * 0.5))      # links past de slak ervoor
	func onder() -> float: return -14.0 - (5 - rijen) * 6.0
	func achter() -> float: return onder() - (rijen - 1) * 16.0 - 20.0          ## hier staan Knol en de anderen
	func krop(r: int, c: int) -> Vector2: return Vector2(roundf(links() + c * stap()) - r * 10.0, onder() - r * 16.0)
	func rij_duur() -> float: return 0.75 if rijen < 4 else 0.6

var bedden: Array[Bed] = []
var nr := 0
var kijk := 0.0
var staan := 0.0                          ## bij welk bed Knol en de anderen staan
var zak := 0.0                            ## 0 tot 1: het toneel zakt en je ziet de hele lucht
var bord := -1
var hulp := 0:
	set(w):
		hulp = w
		_hulp_t = 0.0
var praat := ""                           ## wie er iets zegt
var doet := {"knol": "", "komma": ""}     ## hun houding; leeg = gewoon
var komma := "muis@komma"
var tijd := 0.0
var _hulp_t := 0.0
var _sinds := {}                          ## wat er net aangetikt is, en wanneer
var _geteld := {}                         ## de kroppen die het kind net aantikte
var _tel_t := -9.0
var _nacht: Texture2D
var _grond: Texture2D

func begin(lijst: Array, nr_: int) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for b: Array in lijst: bedden.append(Bed.new(b))
	nr = nr_
	kijk = mini(nr, bedden.size() - 1)
	staan = kijk
	for i in mini(nr, bedden.size()): _af(bedden[i])
	_laad()

func bed() -> Bed: return bedden[mini(nr, bedden.size() - 1)]

## Zo ligt een bed dat klaar is erbij.
func _af(b: Bed) -> void:
	_leg(b, b.rijen * b.lang)
	b.fase = "slaap"
	b.t = b.eind
	b.doek = 1.0
	b.licht = 1.0
	b.slaapt = 1.0

# ------------------------------------------------------------------ wat er gebeurt

## Wacht s tellen en roept elk beeld f(0..1); in een proef is dat een beeld.
func _duurt(s: float, f: Callable) -> void:
	var t := 0.0
	while t < 1.0 and not Hoofd.rust:
		await get_tree().process_frame
		if not is_inside_tree(): return
		t = minf(1.0, t + get_process_delta_time() / s)
		f.call(t)
	f.call(1.0)

## Waar en wanneer elke muts neerkomt.
func _leg(b: Bed, n: int) -> void:
	b.n = n
	b.bij = range(n).map(func(i: int) -> Array: return Regels.waar([b.rijen, b.lang], i, n))
	b.plek.clear()
	b.land.clear()
	var d := b.rij_duur()
	b.vol = 1.5 + ceilf(minf(n, b.rijen * b.lang) / b.lang) * d
	var over := n - b.rijen * b.lang
	for i in n:
		var w: Array = b.bij[i]
		b.plek.append(_kop(b, w))
		var e := i - b.rijen * b.lang
		b.land.append(1.5 + w[1] * d + w[2] * d * 0.8 / b.lang if w[0] == "krop" else b.vol + 0.3 + (e * 0.45 if over <= Regels.OVER else 1.7 * sqrt(e / float(over))))
	b.eind = (b.land[-1] if n > 0 else b.vol) + 0.45

## Waar een muts op iets past, als dat bij bed b staat.
func _kop(b: Bed, w: Array) -> Vector2:
	var voet := Vector2(STAAT.get(w[0], STAAT["knol"]), b.achter())
	match w[0]:
		"krop": return b.krop(w[1], w[2]) + Vector2(0, -13)
		"slak": return Vector2(b.links() - 37.0, b.onder() - 2.0 - w[1] * 9.0)
		"stroman": return voet + Vector2(1, -68)
		"maan": return Vector2(INF, 0)                                                # die hangt aan de lucht
		"hoop":
			var j: int = w[1]
			var eerst := [Vector2(-13, 2), Vector2(12, 2), Vector2(-1, -6), Vector2(-13, -12), Vector2(12, -13), Vector2(0, -21), Vector2(-3, -31)]
			if j < eerst.size(): return voet + eerst[j]
			j -= eerst.size()
			return Vector2(fposmod(voet.x + (1 if j % 2 else -1) * (20.0 + j / 2 % 11 * 11.0) - 8.0, 254.0) + 8.0, voet.y + 6.0 + j / 22 * 15.0 + j * 7 % 11)
	return voet + _punt_kop(w[0]) + Vector2(0, -3)

func gooi(n: int, tempo := 1.0) -> void:
	var b := bed()
	_leg(b, n)
	b.fase = "gooi"
	b.tempo = tempo
	b.t = 0.0
	doet["knol"] = "juich"
	Geluid.speel("zoef")
	var klonk := 0
	while b.t < b.eind and is_inside_tree():
		if Hoofd.rust: b.t = b.eind
		else:
			await get_tree().process_frame
			b.t = minf(b.eind, b.t + get_process_delta_time() * tempo)
		b.doek = clampf((b.t - 0.3) / 0.8, 0.0, 1.0)
		if b.t > 1.2: doet["knol"] = "schrik" if n - b.rijen * b.lang > Regels.OVER and b.t > b.vol + 0.5 else "kijk"
		while klonk < n and b.land[klonk] <= b.t and not Hoofd.rust:
			klonk += 1
			if klonk % b.lang == 0 and klonk <= b.rijen * b.lang: Geluid.toon("tinkel", TOON[klonk / b.lang - 1], -4.0)
			elif klonk % 2 or klonk > b.rijen * b.lang: Geluid.speel("plop", -13.0)
	b.fase = "ligt"
	b.t = b.eind

## Knol trekt de deken recht.
func trek() -> void:
	raak("doek")
	Geluid.speel("zwiep", -6.0)

func terug() -> void:
	var b := bed()
	b.fase = "terug"
	doet["knol"] = "schrik"
	Geluid.speel("zwiep")
	await _duurt(0.75, func(t: float) -> void:
		b.t = t
		b.doek = 1.0 - smoothstep(0.35, 1.0, t))
	b.fase = "koud"
	b.n = -1
	b.doek = 0.0
	doet["knol"] = ""

## Alles klopt: de kroppen juichen, de lampjes gaan een voor een aan, en dan vallen ze samen in slaap.
func feest() -> void:
	var b := bed()
	doet = {"knol": "juich", "komma": "juich"}
	raak("bord")
	Geluid.speel("tover", -6.0)
	var lampje := [0]
	await _duurt(1.5, func(t: float) -> void:
		b.licht = t
		if int(t * 5.0) > lampje[0]:
			lampje[0] += 1
			Geluid.toon("tinkel", TOON[mini(lampje[0] - 1, 4)] + 12, -10.0))
	doet = {"knol": "", "komma": ""}

func slaap(deel: float) -> void:
	bed().fase = "slaap"
	bed().slaapt = deel

func naar(nr_: int) -> void:
	bord = -1
	hulp = 0
	doet = {"knol": "loop", "komma": "loop"}
	Geluid.speel("zoef", -8.0)
	var van := kijk
	nr = nr_
	await _duurt(1.5, func(t: float) -> void:
		kijk = lerpf(van, nr_, smoothstep(0.0, 1.0, t))
		staan = kijk)
	doet = {"knol": "", "komma": ""}

## Aan het eind loop je nog even langs alle bedden, en weer terug.
func langs() -> void:
	doet = {"knol": "slaapt", "komma": ""}
	if bedden.size() < 2: return
	var tot := kijk
	await _duurt(1.3 * bedden.size(), func(t: float) -> void: kijk = tot * (0.5 + 0.5 * cos(t * TAU)))

# ------------------------------------------------------------------ tikken

func raak(wat: Variant) -> void: _sinds[wat] = tijd
func _net(wat: Variant, s: float) -> bool: return _sinds.has(wat) and tijd - _sinds[wat] < s

## Een tik op het toneel. Elke krop die je kunt zien telt met een toontje mee: zo kun je hardop tellen met je vinger.
func tik(p: Vector2) -> void:
	var b := bed()
	var best := 15.0
	var wie: Variant = ""
	for r in b.rijen: for c in b.lang:
		if b.doek < 1.0 and r > 0 and c > 0: continue
		var ver := p.distance_to(b.krop(r, c) + Vector2(0, -9))
		if ver < best:
			best = ver
			wie = Vector2i(r, c)
	if wie is String:
		if p.distance_to(_maan()) < 26.0: wie = "maan"
		elif p.distance_to(Vector2(b.links() - 36.0, b.onder())) < 24.0: wie = "slak"
		else: for q: String in ["stroman", "komma", "knol"]: if absf(p.x - STAAT[q]) < 20.0 and p.y < b.achter() + 6.0 and p.y > b.achter() - 70.0: wie = q
		if wie == "": wie = _tik_toneel(p)
		if wie == "": return
		Geluid.speel(KLINKT[wie], -6.0)
	else:
		if tijd - _tel_t > 3.0: _geteld.clear()
		_tel_t = tijd
		_geteld[wie] = true
		Geluid.toon("plop", mini(_geteld.size() - 1, 14), -8.0)
	raak(wie)

# ------------------------------------------------------------------ tekenen

func _process(delta: float) -> void:
	tijd += delta
	_hulp_t += delta
	queue_redraw()

static func _plaat(naam: String) -> Platen.Plaat: return Platen.plaat("mutsen", naam)

func _zet(naam: String, voet: Vector2, kleur := Color.WHITE) -> void:
	var q := _plaat(naam)
	draw_texture_rect_region(q.tex.atlas, Rect2((voet + q.schuif).round(), q.maat()), q.tex.region, kleur)

## Een rij uit een lap stof, `h` hoog.
func _strook(naam: String, y: float, x: float, breed: float, op: float, h := 2.0, kleur := Color.WHITE) -> void:
	var q := _plaat(naam)
	draw_texture_rect_region(q.tex.atlas, Rect2(roundf(x), op, breed, h), Rect2(q.tex.region.position + Vector2(0, y), Vector2(breed, h)), kleur)

func _plaat_dier(wie: String) -> Platen.Plaat:
	var vel := "konijn@knol" if wie == "knol" else komma
	var h: String = doet[wie]
	if h == "": h = "praat" if praat == wie else "wuif" if _net(wie, 0.9) else "knipper" if fmod(tijd + vel.length(), 3.7) < 0.13 else "rust"
	var om := int(tijd * (7.0 if h != "slaapt" else 1.2)) % 4
	var naam := h
	for n: String in ([h + ["A", "M", "B", "M"][om]] if h == "loop" else [h + ["A", "B"][om % 2]]) + [h]:
		naam = n
		if Platen.heeft("dieren", "%s/%s/0" % [vel, n]): break
	var kijkt := 3 if wie == "knol" and h != "loop" else 0
	var drager := Kleren.drager_van(vel) if wie == "komma" else ""
	var q: Platen.Plaat = Kleren.plaat(drager, vel.get_slice("@", 0), naam, kijkt) if drager != "" else null
	return q if q != null else Platen.dier(vel.get_slice("@", 0), naam, kijkt, vel.get_slice("@", 1))

func _punt_kop(wie: String) -> Vector2:
	var vel := "konijn@knol" if wie == "knol" else komma
	var q := Platen.dier(vel.get_slice("@", 0), "rust", 3 if wie == "knol" else 0, vel.get_slice("@", 1))
	return Dracht.kop(vel, "rust", 3 if wie == "knol" else 0, Rect2(q.schuif, q.maat()))

func _dier(wie: String, x: float, y: float) -> void:
	var q := _plaat_dier(wie)
	draw_texture_rect_region(q.tex.atlas, Rect2(Vector2(x, y) + q.schuif, q.maat()), q.tex.region)

func _draw() -> void:
	var b := bed()
	_ver(b)
	for i in bedden.size():
		var x := roundf((i - kijk) * TUSSEN)
		if absf(x) < TUSSEN: _achter(bedden[i], i, x)
	var over := roundf((staan - kijk) * TUSSEN)
	if absf(over) < TUSSEN: _figuren(over)
	for i in bedden.size():
		var x := roundf((i - kijk) * TUSSEN)
		if absf(x) < TUSSEN: _bed(bedden[i], x)
	if absf(over) < TUSSEN: _slak(over)
	_lucht_mutsen(b)
	draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------------ het toneel: dit is in de kas anders

func _laad() -> void:
	_nacht = Platen._textuur("res://beeld/mutsen_nacht.png")
	_grond = Platen._textuur("res://beeld/mutsen_grond.png")

## Hoe diep het toneel zakt als er mutsen vliegen: een deel van het schrijfvlak (`werk` hoog; het toneel erboven is `hoog`).
func zakt(_hoog: float, _werk: float) -> float: return 0.75

## De bovenrand van het scherm, en de maan die daaronder hangt.
func _top() -> float: return -position.y / scale.y
func _maan() -> Vector2: return Vector2(146, minf(_top() + 27.0, -188.0))          # op een laag toneel hangt ze achter de rand tot de mutsen vliegen

## Waar de eerste muts van een sneeuwbui blijft hangen.
func _muts_boven() -> Vector2: return _maan() + Vector2(3, -9)

## Zo hoog vliegt muts i (`lot` 0..1 van opzij) voor hij valt: uit beeld.
func _hoogste(_i: int, lot: float) -> Vector2: return Vector2(STAAT["mand"] + (lot - 0.62) * 190.0, _top() - 24.0)

func _tik_toneel(_p: Vector2) -> String: return ""

## Alles wat stilstaat als je naar het volgende bed loopt, en de grond.
func _ver(_b: Bed) -> void:
	var top := _top()
	draw_rect(Rect2(0, top, 270, -top - 330.0), LUCHT)
	draw_texture(_nacht, Vector2(0, -336))
	var slaapt := bed().fase != "gooi" and not _net("maan", 1.6)
	_zet("maan/" + ("slaapt" if slaapt else "kijkt"), _maan())
	if _bezet("maan"): _zet("muts3/2", _muts_boven())
	for j in 3: for i in 2: draw_texture(_grond, Vector2(i * 270.0 - roundf(fposmod(kijk * TUSSEN, 270.0)), -100.0 + j * 160.0))

## Wat er achter een bed staat, met een slinger lampjes.
func _achter(b: Bed, i: int, x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	var d: Array = DECOR[i % DECOR.size()]
	_zet(d[0], Vector2(d[1], d[2]))
	if b.licht > 0.0: _zet(d[0] + "_aan", Vector2(d[1], d[2]), Color(1, 1, 1, b.licht))
	var y := b.achter() - 74.0
	var draad := PackedVector2Array()
	for k in 10: draad.append(Vector2(k * 34.0 - 18.0, roundf(y + 14.0 * sin(k / 9.0 * PI))))
	draw_polyline(draad, Color("50619a"))
	for k in range(1, 9): _zet("lamp_aan" if b.licht * 8.0 >= k else "lamp", draad[k])

## De stroman, met zijn voeten achter het bed.
func _stroman(b: Bed, y: float) -> void:
	var loopt: bool = doet["komma"] == "loop"
	var hup := -absf(sin(tijd * 9.0)) * 7.0 if loopt else 0.0                      # hij heeft maar een been
	var q := _plaat("stroman/%d" % (2 if b.fase == "gooi" and _bezet("stroman") else 1 if _net("stroman", 1.2) or b.licht > 0.0 and not loopt else 0))
	draw_texture_rect_region(q.tex.atlas, Rect2(Vector2(STAAT["stroman"], y + 24.0 + hup) + q.schuif, q.maat() - Vector2(0, 24)), Rect2(q.tex.region.position, q.maat() - Vector2(0, 24)))

# ------------------------------------------------------------------ wie en wat er staat

## Wie er bij staat loopt van bed naar bed mee.
func _figuren(x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	var b := bed()
	var y := lerpf(bedden[floori(staan)].achter(), bedden[mini(ceili(staan), bedden.size() - 1)].achter(), staan - floorf(staan))
	_stroman(b, y)
	_dier("komma", STAAT["komma"], y)
	var veer := maxf(0.0, 1.0 - (tijd - _sinds.get("bord", -9.0)) / 0.45)
	var voet := Vector2(STAAT["bord"], y + 4.0 + sin(veer * 9.0) * veer * 6.0)
	_zet("bord", voet)
	if bord >= 0: _getal(bord, voet + Vector2(0, -36), 20.0)
	else: _zet("muts0/0", voet + Vector2(0, -29))                                  # hoeveel mutsen?
	var gooit := b.fase == "gooi" and b.t < 0.9
	_zet("mand_vol" if b.n < 0 or b.fase in ["koud", "terug"] or gooit and b.t < 0.3 else "mand", Vector2(STAAT["mand"], y + 3.0 - (absf(sin(b.t * 7.0)) * 9.0 if gooit else 0.0) + (sin(tijd * 30.0) * 1.0 if _net("mand", 0.3) else 0.0)))
	_dier("knol", STAAT["knol"], y - (6.0 * absf(sin(tijd * 8.0)) if doet["knol"] == "juich" else 0.0))
	for i: int in _op(["stroman", "knol", "komma"]): _zet("muts%d/0" % (i % 5), b.plek[i])

## De mutsen die nu op een van deze zitten.
func _op(wie: Array) -> Array: return range(bed().rijen * bed().lang, bed().n).filter(func(i: int) -> bool: return bed().bij[i][0] in wie and _ligt(bed(), i))
func _bezet(wie: String) -> bool: return not _op([wie]).is_empty()

func _ligt(b: Bed, i: int) -> bool: return b.fase in ["gooi", "ligt", "slaap"] and b.t >= b.land[i]

func _slak(x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	var b := bed()
	var op := _op(["slak"])
	_zet("slak/" + ("blij" if not op.is_empty() else "op" if _net("slak", 1.4) or b.fase == "gooi" else "rust"), Vector2(b.links() - 36.0, b.onder() + 14.0))
	for i: int in op: _zet("muts%d/%d" % [i % 5, i % 3], b.plek[i])

## Het bed zelf: de aarde, de kroppen van achter naar voren, en de deken voor de voorste rij langs.
func _bed(b: Bed, x: float) -> void:
	draw_set_transform(Vector2(x, 0))
	var links := b.links() - 18.0
	var breed := (b.lang - 1) * b.stap() + 36.0
	var hoog := (b.rijen - 1) * 16.0 + 18.0
	for h in range(0, int(hoog), 2):
		var u := roundf(h * SCHUIN)
		_strook("aarde", h % 86, links - u, breed, b.onder() + 2.0 - h)
		for kant: float in [links - u - 3.0, links - u + breed - 1.0]: draw_rect(Rect2(kant, b.onder() + 2.0 - h, 4, 2), Color("9a7450") if h % 10 else Color("7a5b45"))
	_strook("plank", 0, links - 4.0, breed + 8.0, b.onder() + 4.0, 9.0)
	for r in range(b.rijen - 1, -1, -1):
		if r == 0 and b.doek < 1.0: _doek(b)
		for c in b.lang: if r == 0 or c == 0 or b.doek > (r * 16.0) / hoog: _krop(b, r, c)
	if b.doek >= 1.0 and b.fase != "slaap": _rol(b, hoog - 8.0)
	for r in b.rijen:                                                                  # achter elke volle rij springt op hoeveel het er tot daar zijn
		var af := b.t - 1.5 - (r + 0.9) * b.rij_duur() if (b.fase in ["gooi", "ligt"] or b.fase == "slaap" and b == bed()) and b.n >= (r + 1) * b.lang else _hulp_t - 1.2 - r * 0.6 if hulp > 2 and b == bed() and b.fase == "koud" else -1.0
		if af >= 0.0: _cijfers((r + 1) * b.lang, b.krop(r, b.lang - 1) + Vector2(23, -9.0 - 7.0 * maxf(0.0, 1.0 - af * 5.0)))
	if b == bed(): for i: int in _op(["hoop"]): _zet("muts%d/%d" % [i % 5, i * 5 % 3], b.plek[i])

func _krop(b: Bed, r: int, c: int) -> void:
	var i := r * b.lang + c
	var voet := b.krop(r, c)
	var heeft := i < b.n and _ligt(b, i)
	var zelf := Vector2i(r, c)
	var lot := fmod(tijd * 0.31 + i * 0.37, 1.0)
	var g := "knipper" if lot < 0.04 else "rechts" if lot > 0.7 and lot < 0.8 else "links" if lot > 0.45 and lot < 0.52 else "rust"
	var nu := int(tijd * 8.0 + i) % 2
	if b == bed() and _geteld.has(zelf) and tijd - _tel_t < 3.0:
		g = "blij"
		voet.y -= roundf(8.0 * maxf(0.0, sin(minf((tijd - _sinds[zelf]) * 4.0, 1.0) * PI)))
	elif b.slaapt > (i * 7 % 11) / 11.0: g = "slaapB" if fmod(tijd + r * 0.15, 2.4) < 1.1 else "slaapA"
	elif heeft:
		if b.t - b.land[i] < 0.1: voet.y += 2.0
		if b.fase == "gooi" and b.t - b.land[i] < 0.6 or b.licht > 0.0: g = "blij"
		if b.licht > 0.0 and b.slaapt == 0.0: voet.y -= roundf(4.0 * maxf(0.0, sin(tijd * 9.0 - c * 0.7 - r)))
	elif b.n >= 0 and b.fase in ["gooi", "ligt"] and b.t > b.vol:
		g = "boos" if b.n == (b.rijen - 1) * b.lang else ["rilA", "rilB"][nu]
		if g == "boos": voet.y -= roundf(3.0 * maxf(0.0, sin(tijd * 7.0)))                       # stampen, allemaal tegelijk
		else: voet.x += nu
	elif lot > 0.9:                                                                   # brr
		g = ["rilA", "rilB"][nu]
		voet.x += nu
	var wijst := _wijst(b, r, c)
	if wijst > 0.0: voet.y -= roundf(4.0 * wijst)
	_zet("sla%d/%s" % [(i * 5 + r) % 3, g if wijst < 0.5 else "blij"], voet)
	if wijst > 0.0: _zet("gloed", voet - Vector2(0, 9), Color(1, 1, 1, wijst))
	if not heeft: return
	var scheef := r == 0 and c == b.lang / 2
	_zet("muts%d/%d" % [i % 5, 2 if scheef else [0, 0, 1, 0, 2, 0][i * 7 % 6]], voet + Vector2(3 if scheef else 0, -13 + (1 if g == "slaapA" else 0)))
	if g == "slaapB" and i % 3 == 0: _zet("bel", voet + Vector2(6, -6))

## De deken, rij voor rij: eerst wat er voor omlaag hangt, dan de bovenkant schuin naar achteren.
func _doek(b: Bed) -> void:
	var hoog := (b.rijen - 1) * 16 + 10
	var breed := (b.lang - 2) * b.stap() + 24.0
	var naad := hulp > 1 and b == bed()
	for h in range(int(b.doek * hoog), hoog):
		_strook("doek", 83 - h, _doek_x(b, h), breed, b.onder() - 14.0 - h, 1.0, Color(0.78, 0.76, 0.88) if h < 20 else Color.WHITE)
		if naad and h >= 20 and (h - 20) % 16 == 0: for k in range(0, int(breed) - 3, 7): draw_rect(Rect2(_doek_x(b, h) + k, b.onder() - 15.0 - h, 4, 2), Color("fffdf6") if fmod(_hulp_t, 1.0) < 0.5 else Color("ffd27a"))
	if b.doek > 0.0: _rol(b, b.doek * hoog)

func _doek_x(b: Bed, h: float) -> float: return b.links() + b.stap() - 20.0 - roundf(maxf(0.0, h - 20.0) * SCHUIN) + (roundf(sin(h * 0.5 + tijd * 14.0)) if b.doek > 0.0 or _net("doek", 0.6) else 0.0)

func _rol(b: Bed, h: float) -> void:
	for j in ROL: _strook("doek", 30.0 + (j * j) / 4.0, _doek_x(b, h) - 1.0, (b.lang - 2) * b.stap() + 26.0, b.onder() - 14.0 - h - j, 1.0, Color.WHITE.darkened([0.45, 0.3, 0.2, 0.1, 0.04, 0.0, 0.0, 0.04, 0.12, 0.22, 0.4][j]))

## Welke krop hint 2 aanwijst: eerst een voor een de voorste rij, dan de zijkant. 0 = nu niet, 1 = net aan de beurt.
func _wijst(b: Bed, r: int, c: int) -> float:
	if hulp < 2 or b != bed() or b.fase != "koud" or r > 0 and c > 0: return 0.0
	var t := fmod(_hulp_t, 5.0) - (2.6 if r > 0 or c == 0 and fmod(_hulp_t, 5.0) > 2.5 else 0.0)
	return clampf(1.0 - absf(t * 9.0 - (r + c)) / 4.0, 0.0, 1.0) if t < 2.4 else 0.0

## Mutsen die nog vliegen: uit de mand de lucht in, en dan elk naar zijn plek. Of allemaal terug.
func _lucht_mutsen(b: Bed) -> void:
	if not b.fase in ["gooi", "terug"]: return
	draw_set_transform(Vector2.ZERO)
	var mand := Vector2(STAAT["mand"], b.achter() - 22.0)
	for i in b.n:
		var p := b.plek[i]
		if p.x == INF: p = _muts_boven()
		var lot := fmod(i * 0.618, 1.0)
		var waar := Vector2.ZERO
		if b.fase == "terug":
			var t := clampf(b.t * 1.5 - lot * 0.5, 0.0, 1.0)
			if t >= 1.0: continue
			waar = p.lerp(mand, t) - Vector2(0, sin(t * PI) * 46.0)
		else:
			var op := 0.25 + 0.55 * i / b.n
			if b.t < op or b.t >= b.land[i]: continue
			var boven := _hoogste(i, lot)
			if b.t < op + 0.6:
				var t := (b.t - op) / 0.6
				waar = Vector2(lerpf(mand.x, boven.x, t), lerpf(mand.y, boven.y, 1.0 - (1.0 - t) * (1.0 - t)))
			elif b.t > b.land[i] - 0.5: waar = _valt(boven, p, (b.t - b.land[i] + 0.5) / 0.5, lot)
			elif boven.y > _top(): waar = boven
			else: continue
		_zet("muts%d/%d" % [i % 5, int(tijd * 9.0 + i) % 3], waar)

## Een muts op weg naar beneden: buiten komt hij recht boven zijn plek de lucht uit.
func _valt(boven: Vector2, p: Vector2, t: float, lot: float) -> Vector2: return Vector2(p.x + sin(t * PI + lot * 6.0) * 10.0 * (1.0 - t), lerpf(boven.y, p.y, t * t))

## Een klein getal, met het midden op p.
func _cijfers(n: int, p: Vector2) -> void:
	var s := str(n)
	for i in s.length(): _zet("cijfer/" + s[i], p + Vector2(i * 8.0 - s.length() * 4.0, -6.0))

## Een getal in goud, met het midden op p; `hoog` = zo hoog is een kleine letter, in eenheden.
func _getal(n: int, p: Vector2, hoog: float) -> void:
	var platen: Array = Array(str(n).split("")).map(func(c: String) -> Texture2D: return TekenVlak.plaat(c, hoog))
	var breed: float = platen.reduce(func(som: float, q: Texture2D) -> float: return som + q.get_width() - 2.0, 2.0)
	var x := p.x - breed * 0.5
	for q: Texture2D in platen:
		draw_texture(q, Vector2(x, p.y - q.get_height() * 0.5).round())
		x += q.get_width() - 2.0
