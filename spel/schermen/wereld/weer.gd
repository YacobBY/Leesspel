# SPDX-License-Identifier: GPL-3.0-or-later
class_name Weer
extends Node2D
## Het weer op een plek: regen, sneeuw, mist, vallend blad, een buitje in de verte, en na de regen zon met plassen en een regenboog. Hangt onder Leven
## (leven.gd) in het toneel, in kunstpixels. Binnen zie je regen alleen door de ruiten (`ruit` bij de punten in leven.json) en is het wat donkerder.
##   weer.zet("regen", 6.0)     langzaam naar dit weer (s): "" (droog) motregen regen sneeuw mist blad bui_ver buien, en verder grijs (een wolkendek, geen
##                              vlok), sneeuw_stil (de vlokken hangen in de lucht) en post (brieven dwarrelen, blaadjes met een andere plaat)
##   weer.soort                 wat er gevraagd is         weer.nu()   wat je ziet: droog regen sneeuw mist blad post na_regen
##   weer.werd                  signaal: het is nu iets anders (nu(), in hoeveel s), ook als "buien" zelf wisselt
##   weer.rustig = true         er wordt voorgelezen of gepraat: het valt zachter en langzamer, spatten blijven weg
## "buien" wisselt zelf af (BUIEN): regen, dan zon met een regenboog, dan een poos droog. Die klok loopt door als het kind naar een andere plek gaat.
##
## Regen en sneeuw zijn een klein tegeltje dat over het beeld schuift: per laag een plaat die elk beeld verspringt, geen losse druppels. Alles wat wel
## los is (spatten, ringen, druppels van een dak) komt uit beeld/leven.png en wordt SPAT_HZ keer per seconde in een keer getekend.

signal werd(nu: String, in_s: float)

const Dier := preload("res://schermen/wereld/dier.gd")
const Hemel := preload("res://schermen/wereld/hemel.gd")
const SOORTEN: Array[String] = ["", "motregen", "regen", "sneeuw", "mist", "blad", "bui_ver", "buien", "grijs", "sneeuw_stil", "post"]
## lagen per soort: [breed, hoog, stuks, lang, dekking, snelheid opzij, omlaag]
const LAGEN := {
	"regen": [[71, 113, 17, 8, 0.50, -72.0, 288.0], [53, 83, 16, 5, 0.30, -46.0, 184.0]],
	"motregen": [[67, 101, 13, 4, 0.40, -30.0, 120.0]],
	"sneeuw": [[89, 127, 13, 3, 0.95, -4.0, 26.0], [67, 97, 15, 2, 0.85, 3.0, 18.0], [47, 71, 13, 1, 0.70, -2.0, 12.0]],
	"sneeuw_stil": [[89, 127, 13, 3, 0.95, 0.0, 0.0], [67, 97, 15, 2, 0.85, 0.0, 0.0], [47, 71, 13, 1, 0.70, 0.0, 0.0]],
}
const EIGEN := [211, 263, 13, 0, 1.0, -4.0, 24.0]     ## de laag met vlokken van het kind zelf: een op de vijf van de grote (zie _eigen_vlok)
const TINT := {"regen": Color(0.89, 0.91, 0.97), "motregen": Color(0.95, 0.96, 0.99), "sneeuw": Color(0.97, 0.98, 1.0), "mist": Color(0.95, 0.96, 0.98), "grijs": Color(0.94, 0.95, 0.98)}
const TINT_BINNEN := Color(0.91, 0.93, 0.97)
const DEK := {"regen": 0.80, "motregen": 0.55, "sneeuw": 0.45, "mist": 0.5, "grijs": 0.85, "sneeuw_stil": 0.62}
const NACHT := Color(0.76, 0.79, 0.93)        ## een plek die altijd nacht is en dus geen avondplaat heeft (de sterrenwacht): zo ver zakt het licht, tot de zon opkomt
const DONKER := Color(0.50, 0.56, 0.88)      ## 's avonds, voor plassen, blad en de bui
const BUIEN := [55.0, 45.0, 80.0]  ## s regen, s zon na regen, s droog
const NA := 60.0                   ## s dat het nog "na de regen" is
const DROOGT := 150.0              ## s tot de plassen weg zijn
const BLAADJES := 13               ## een op de drie is een groot blad van dichtbij
const LIGT := [16.0, 30.0]         ## s dat een gevallen blad blijft liggen
const SPAT_HZ := 14.0
const SPATTEN := 9
const NAT := "wW"

static var _klok0 := -1            ## sinds wanneer de buien lopen (ms); blijft over plekken heen
static var _nat_ms := -1000000     ## toen regende het voor het laatst
static var _was := ""              ## het weer op de vorige plek: dan begint het hier niet opnieuw
static var _tegels := {}

var soort := ""
var rustig := false
var plassen: Array[Dictionary] = []   ## {p, r, k, q}: midden, stralen, plaatje
var leven: Node2D                  ## Leven: geeft plek, grond en camera
var _doet := ""                    ## wat er nu valt (bij "buien" wisselt dat)
var _straks := ""                  ## en wat er daarna komt, als het eerste weg is
var _zei := ""
var _grijs := 0.0
var _sterk := 0.0                  ## 0 tot 1
var _duur := 6.0
var _lagen: Array[Dictionary] = []
var _blaadjes: Array[Dictionary] = []
var _slierten: Array[Node2D] = []
var _boog: Array[Node2D] = []
var _boog_aan := 0.0
var _bui: Node2D
var _bui_x := 0.0
var _kleur := Color.WHITE
var _dek_van := ""
var _dek_plaat: Texture2D          ## vasthouden zolang hij getekend staat
var _ruit: Node2D                  ## regen achter het raam, als we binnen zijn
var _dek := Node2D.new()           ## een grijs wolkendek voor de lucht, waar de zon nog net doorheen komt
var _eigen := false                ## vallen er al vlokken van het kind zelf?
var _t := 0.0
var _spat_t := 0.0
var _stilte := 0.0
var _los: Array[Dictionary] = []   ## spatten, ringen en druppels: {p, n, t, v, tot}
var _plaats := Node2D.new()        ## plassen, onder iedereen
var _voor := Node2D.new()          ## spatten en druppels, over iedereen
var _plas_a := 0.0
var _plas_getekend := -1.0

func _init(l: Node2D) -> void:
	leven = l
	_plaats.z_index = 1
	_plaats.draw.connect(_teken_plassen)
	add_child(_plaats)
	_dek.draw.connect(_teken_dek)
	_dek.modulate.a = 0.0
	add_child(_dek)
	_voor.z_index = Dier.VOOR + 7 if not l.binnen else 990      # binnen vallen druppels tegen de achterwand
	_voor.draw.connect(_teken_los)
	add_child(_voor)

func nu() -> String:
	if _doet in ["regen", "motregen"]: return "regen"
	if _doet == "sneeuw_stil": return "sneeuw"
	if _doet in ["sneeuw", "mist", "blad", "post"]: return _doet
	return "na_regen" if na_regen() else "droog"

func na_regen() -> bool:
	return Time.get_ticks_msec() - _nat_ms < NA * 1000.0 and not leven.koud()      # op de sneeuwtop regende het niet

func zet(s: String, in_s := 6.0) -> void:
	if not s in SOORTEN:
		push_warning("weer: '%s' ken ik niet; wel %s" % [s, SOORTEN])
		return
	soort = s
	_plas_a = maxf(_plas_a, 1.0 - (Time.get_ticks_msec() - _nat_ms) / 1000.0 / DROOGT)      # op de vorige plek regende het nog
	if s in ["regen", "motregen", "buien"] or na_regen(): _zorg_voor_plassen()                # nu het doek nog dicht is
	if s == "buien" and _klok0 < 0: _klok0 = Time.get_ticks_msec()
	elif s != "buien": _klok0 = -1
	_wissel("" if s == "bui_ver" else _van_klok() if s == "buien" else s, 0.0 if s == _was else in_s)
	_was = s

func _van_klok() -> String:
	var t := fposmod((Time.get_ticks_msec() - _klok0) / 1000.0, BUIEN[0] + BUIEN[1] + BUIEN[2])
	return "regen" if t < BUIEN[0] else ""

func _wissel(doet: String, in_s: float) -> void:
	_duur = maxf(0.01, in_s)
	if doet == _doet: return
	if _sterk > 0.0 and _doet != "" and doet != "":     # van het een naar het ander: eerst weg, dan het nieuwe (zie _process)
		_straks = doet
		_doet = ""
		return
	_straks = ""
	_doet = doet
	if doet != "": _bouw(doet)
	if in_s <= 0.0: _sterk = 1.0 if doet != "" else 0.0
	if in_s <= 0.0 and nu() == "regen": _plas_a = 1.0

func _bouw(doet: String) -> void:
	_ruim()
	if _droog_hier(): return
	for l: Array in LAGEN.get(doet, []): _leg_laag(l, _tegel(l, doet.begins_with("sneeuw")), 6 if _lagen.is_empty() else 2)
	if doet == "sneeuw": _val_mee()
	match doet:
		"mist":
			for i in 4:
				var n := Node2D.new()
				var q := Platen.plaat("leven", "mist#%d" % (i % 2))
				for k in 3 + int(leven.plek["maat"][0]) / 180:
					var s := _los_plaat(n, q)
					s.position.x = k * q.maat().x
				n.position.y = [104.0, 168.0, 246.0, 322.0][i]
				n.z_index = [2, 1500, Dier.VOOR + 1, Dier.VOOR + 2][i]
				n.set_meta("v", [3.0, -4.5, 6.0, -7.5][i])
				n.set_meta("a", [1.0, 0.85, 0.6, 0.8][i])
				n.set_meta("x", randf() * q.maat().x)
				n.modulate.a = 0.0
				add_child(n)
				_slierten.append(n)
		"blad", "post":
			for i in BLAADJES:
				var s := _los_plaat(self, null)
				s.material = leven.wereld._los_blad if doet == "blad" else null
				_blaadjes.append({"s": s, "brief": doet == "post", "t": -randf() * 1.5 - i * 0.9, "groot": i % 3 == 0, "k": i % 3})
				var plek: Array = []
				for keer in (12 if i < 6 and _duur < 0.1 else 0): if plek.is_empty(): plek = leven.kies_grond("gbpmazth")
				if not plek.is_empty():                          # er lag al wat toen het kind binnenkwam
					_blaadjes[-1].merge({"p": plek[0], "f": 0.0, "laag": 0.0, "t": 0.01, "ligt": randf_range(8.0, LIGT[1]), "tot": LIGT[1]}, true)
					s.z_index = 1
					s.visible = true

func _leg_laag(l: Array, tegel: Texture2D, z: int) -> void:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = tegel
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.z_index = Dier.VOOR + z
	s.modulate.a = 0.0
	if leven._punten.has("bol"): s.material = _in_de_bol(leven._punten["bol"])
	add_child(s)
	_lagen.append({"s": s, "m": Vector2(l[0], l[1]), "v": Vector2(l[5], l[6]), "p": Vector2(randf() * l[0], randf() * l[1]), "a": l[4]})

## De vlok die het kind zelf maakte, als het verhaal zegt dat hij meevalt: `wereld.vlok` = {"als": vlag, "beeld": "jouwvlokje_{vlok.1#}_{vlok.2#}"} (beeld/dal3).
func _eigen_vlok() -> Platen.Plaat:
	if Verhaal.nu == null or Verhaal.nu.afl == null: return null
	var v: Dictionary = Verhaal.nu.afl.gegevens["wereld"].get("vlok", {})
	return Platen.plaat("dal3", Dal.vul(v["beeld"])) if not v.is_empty() and Verhaal.nu.afl.klopt(v["als"]) else null

func _val_mee() -> void:
	var q := _eigen_vlok()
	_eigen = q != null
	if not _eigen: return
	var vlok := q.tex.atlas.get_image().get_region(Rect2i(q.tex.region))
	vlok.convert(Image.FORMAT_RGBA8)
	var img := Image.create_empty(EIGEN[0], EIGEN[1], false, Image.FORMAT_RGBA8)
	for i: int in EIGEN[2]: img.blit_rect(vlok, Rect2i(Vector2i.ZERO, vlok.get_size()), Vector2i(int(fposmod(i * 0.618, 1.0) * (EIGEN[0] - 9)), i * 19 + (i * 5) % 9))
	_leg_laag(EIGEN, ImageTexture.create_from_image(img), 6)

## Binnen valt er niets, tenzij het verhaal het daar laat sneeuwen.
func _droog_hier() -> bool:
	return leven.binnen and Platen.jaar != "binnensneeuw"

## In een glazen huis valt het alleen onder het glas: `bol` = [midden x, midden y, half zo breed, tot boven, tot onder] in pixels van de plek.
func _in_de_bol(b: Array) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type canvas_item;
uniform vec2 midden; uniform vec3 maat; uniform float cam = 0.0;
varying vec2 plek;
void vertex() { plek = VERTEX + vec2(cam, 0.0) - midden; }
void fragment() { if (length(plek / vec2(maat.x, plek.y < 0.0 ? maat.y : maat.z)) > 1.0) discard; }"""
	m.set_shader_parameter("midden", Vector2(b[0], b[1]))
	m.set_shader_parameter("maat", Vector3(b[2], b[3], b[4]))
	return m

func _los_plaat(bij: Node2D, q: Platen.Plaat) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	if q != null:
		s.texture = q.tex
		s.offset = q.schuif
	bij.add_child(s)
	return s

func zet_blad(m: Material) -> void:
	for b in _blaadjes: if not b["brief"]: b["s"].material = m

func _ruim() -> void:
	for l in _lagen: l["s"].queue_free()
	for n in _slierten: n.queue_free()
	for b in _blaadjes: b["s"].queue_free()
	_lagen.clear()
	_eigen = false
	_slierten.clear()
	_blaadjes.clear()

## Een klein tegeltje met streepjes of vlokken, dat naar alle kanten op zichzelf past.
static func _tegel(l: Array, sneeuw: bool) -> ImageTexture:
	if _tegels.has(l): return _tegels[l]
	var b: int = l[0]
	var h: int = l[1]
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var r := RandomNumberGenerator.new()
	r.seed = b * h
	for i in int(l[2]):
		var x := (i * 37 + r.randi_range(0, 9)) % b          # netjes verdeeld, met wat toeval
		var y := (i * h) / int(l[2]) + r.randi_range(0, 4)
		if sneeuw:
			for q: Vector2i in [[Vector2i.ZERO], [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
					[Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]][int(l[3]) - 1]:
				img.set_pixel(posmod(x + q.x, b), posmod(y + q.y, h), Color.WHITE if q.y <= 0 else Color("c3d5ea"))      # een blauw randje: ook te zien op sneeuw
		else:
			var lang: int = l[3] + r.randi_range(-1, 1)
			for k in lang: img.set_pixel(posmod(x - k / 4, b), posmod(y + k, h), Color(0.93, 0.97, 1.0, 1.0 if k > lang / 2 else 0.6))
	_tegels[l] = ImageTexture.create_from_image(img)
	return _tegels[l]

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if Hoofd.rust: return
	delta = minf(delta, 0.1)
	_t += delta
	if soort == "buien": _wissel(_van_klok(), 9.0)
	_stilte = move_toward(_stilte, 1.0 if rustig else 0.0, delta / 0.8)
	_sterk = move_toward(_sterk, 1.0 if _doet != "" else 0.0, delta / _duur)
	if _doet == "" and _sterk <= 0.0:
		if not _lagen.is_empty() or not _slierten.is_empty() or not _blaadjes.is_empty(): _ruim()
		if _straks != "":
			_doet = _straks
			_straks = ""
			_bouw(_doet)
	var regent: bool = _doet in ["regen", "motregen"] and _sterk > 0.5
	if regent: _nat_ms = Time.get_ticks_msec()
	if _zei != nu():
		_zei = nu()
		werd.emit(_zei, _duur)
	if _droog_hier():
		_grijs_dek()                                       # de lantaarn van de vuurtoren kijkt uit over zee
		_spat_t += delta
		if _spat_t < 1.0 / SPAT_HZ: return
		_achter_glas()
		if not leven.druip.is_empty(): _druip(leven.druip, _spat_t * 0.16)      # in de grot druppelt het altijd wel ergens
		_val(_spat_t)
		_spat_t = 0.0
		return
	var gang := 1.0 - _stilte * 0.55                       # tijdens het voorlezen valt het langzamer, en je ziet het minder
	var cam: float = leven.cam()
	for l in _lagen:
		var s: Sprite2D = l["s"]
		var m: Vector2 = l["m"]
		l["p"] = (l["p"] + l["v"] * delta * gang).posmodv(m)
		var wieg := roundf(sin(_t * 0.6 + m.x) * 5.0) if _doet == "sneeuw" else roundf(sin(_t * 0.4 + m.x) * 1.4) if _doet == "sneeuw_stil" else 0.0
		if s.material != null and s.position.x != cam: (s.material as ShaderMaterial).set_shader_parameter("cam", cam)
		s.position.x = cam
		s.region_rect = Rect2((Vector2(cam - wieg, 0.0) - l["p"]).posmodv(m).floor(), Vector2(leven.zicht() + 1.0, 360.0))
		var a: float = snappedf(l["a"] * _sterk * (1.0 - 0.6 * _stilte), 0.02)
		if s.modulate.a != a: s.modulate.a = a
	for n in _slierten:
		var x: float = fposmod(float(n.get_meta("x")) + n.get_meta("v") * delta * gang, 180.0)
		n.set_meta("x", x)
		n.position.x = roundf(x - 180.0)
		n.modulate.a = n.get_meta("a") * _sterk * (1.0 - 0.45 * _stilte)
	if not _blaadjes.is_empty(): _waai_blaadjes(delta * gang, cam)
	_verkleur()
	_in_de_lucht(delta)
	_plas_a = move_toward(_plas_a, 1.0 if regent else 0.0, delta / (10.0 if regent else DROOGT))
	_spat_t += delta
	if _spat_t < 1.0 / SPAT_HZ: return
	if _doet == "sneeuw" and not _eigen and _sterk >= 1.0: _val_mee()      # zijn vlok is net gevallen: vanaf nu vallen er meer
	_spetter(_spat_t, regent)
	_spat_t = 0.0

func _verkleur() -> void:
	var wil: Color = Color.WHITE.lerp(TINT.get(_doet, _kleur if _sterk > 0.0 else Color.WHITE), _sterk) * Color.WHITE.lerp(leven.wereld.GLOED_KLEUR, leven.wereld.gloed)
	if leven.wereld.donkerte() == "nacht" and not leven.wereld.avond: wil *= NACHT.lerp(Color.WHITE, leven.wereld.gloed)
	_grijs_dek()
	if _doet != "": _kleur = TINT.get(_doet, Color.WHITE)
	var toneel := leven.get_parent() as Node2D
	if absf(toneel.modulate.r - wil.r) + absf(toneel.modulate.b - wil.b) > 0.004 or wil == Color.WHITE and toneel.modulate != wil: toneel.modulate = wil

func _grijs_dek() -> void:
	if _doet != "": _grijs = DEK.get(_doet, 0.0)
	_dek.modulate.a = snappedf(_grijs * _sterk, 0.02) if leven.wereld.licht != "poollicht" else 0.0      # daar wil je de lucht zien
	_dek.visible = _dek.modulate.a > 0.0
	var nu_ := Platen.jaargetijde() + str(leven.avond())
	if _dek_van != nu_:
		_dek_van = nu_
		_dek.queue_redraw()

## Drie grijze banen met een golvende onderkant, precies waar hemel is. Is er van deze plek geen masker (aflevering 1 heeft het niet), dan per kolom zo ver
## als de lucht van boven doorloopt. Wordt een keer getekend.
func _teken_dek() -> void:
	_dek_plaat = dek(leven.plek["id"], Platen.jaargetijde(), leven.avond(), int(leven.plek["maat"][0]))
	if _dek_plaat != null:
		_dek.draw_texture(_dek_plaat, Vector2.ZERO)
		return
	var lucht: Array = leven.lucht
	if lucht.is_empty(): return
	var diep: float = lucht.max()
	for i in 3:
		var k := _dekkleur(i, leven.avond())
		var x := 0
		while x < lucht.size():
			var grens := func(q: int) -> Vector2: return Vector2(_golf(q, i - 1) * diep if i > 0 else 0.0, _golf(q, i) * diep if i < 2 else diep).minf(lucht[q]).round()
			var g: Vector2 = grens.call(x)
			var n := 1
			while x + n < lucht.size() and grens.call(x + n) == g: n += 1
			if g.y > g.x: _dek.draw_rect(Rect2(x * leven.stap, g.x, n * leven.stap, g.y - g.x), k)
			x += n

static func _dekkleur(i: int, donker: bool) -> Color:
	var k: Color = [Color("a4b0c6"), Color("b4bfd1"), Color("c6cedb")][i]
	return Color(k.r * 0.6, k.g * 0.6, k.b * 0.7) if donker else k

static func _golf(q: int, i: int) -> float:
	return [0.30, 0.62][i] + sin(q * 0.11 + i * 2.1) * 0.05 + sin(q * 0.27 + i) * 0.03

static var _maskers := {}
## Het dek van een plek als plaat, in kunstpixels; null = er is geen masker van. Ook voor wie een plek los tekent (slee/plekbeeld.gd).
## beeld/dal_dek.json (gereedschap/kunst/onderdelen/dek.gd): per rij [van, tot, ...] waar hemel is; een getal n = dezelfde rij nog n keer.
static func dek(id: String, jaar_: String, donker: bool, breed: int) -> Texture2D:
	if _maskers.is_empty(): _maskers = Platen._json("res://beeld/dal_dek.json").get("plekken", {})
	var hier: Dictionary = _maskers.get(id, {})
	var rijen: Variant = hier.get(jaar_, hier.get("herfst"))
	if rijen is String: rijen = hier.get(rijen)
	if not rijen is Array or rijen.is_empty(): return null
	var hoog := 0
	for r: Variant in rijen: hoog += 1 if r is Array else int(r)
	var banen := Image.create_empty(breed, hoog, false, Image.FORMAT_RGBA8)
	banen.fill(_dekkleur(2, donker))
	for q in ceili(breed / 2.0):
		for i: int in [1, 0]: banen.fill_rect(Rect2i(q * 2, 0, 2, int(_golf(q, i) * hoog)), _dekkleur(i, donker))
	var uit := Image.create_empty(breed, hoog, false, Image.FORMAT_RGBA8)
	var y := 0
	var rij: Array = []
	for r: Variant in rijen:
		if r is Array: rij = r
		var n := 1 if r is Array else int(r)
		for i in range(0, rij.size() - 1, 2): uit.blit_rect(banen, Rect2i(int(rij[i]), y, int(rij[i + 1]) - int(rij[i]), n), Vector2i(int(rij[i]), y))
		y += n
	return ImageTexture.create_from_image(uit)

## Blaadjes die naar beneden dwarrelen; een deel blijft even liggen waar grond is, en vervaagt dan langzaam.
func _waai_blaadjes(delta: float, cam: float) -> void:
	var licht := DONKER if leven.avond() else Color.WHITE
	for b in _blaadjes:
		b["t"] += delta
		var s: Sprite2D = b["s"]
		if b["t"] < 0.0:
			s.visible = false
			continue
		var groot: bool = b["groot"]
		if not s.visible or not b.has("p"):
			b["p"] = Vector2(cam + randf_range(0.0, leven.zicht() + 60.0), -8.0)
			b["f"] = randf() * TAU
			b["laag"] = randf_range(150.0, 350.0)
			b["ligt"] = 0.0
			s.z_index = Dier.VOOR + 3
			s.visible = true
		var beeld := 0
		var a := 1.0
		if b["ligt"] <= 0.0:
			b["p"] += Vector2(-9.0 + cos(b["t"] * 1.7 + b["f"]) * 22.0, (25.0 if groot else 19.0) + sin(b["t"] * 3.4 + b["f"]) * 8.0) * delta
			beeld = int(b["t"] * (2.6 if groot else 1.6) + b["f"]) % (4 if groot else 2)
			if b["p"].y > b["laag"]:
				b["ligt"] = randf_range(LIGT[0], LIGT[1]) if leven.grond(b["p"]) in "gbpmazth" else 0.01
				b["tot"] = b["ligt"]
				s.z_index = 1                                # op de grond: iedereen loopt eroverheen
		else:
			b["ligt"] -= delta
			beeld = 1 if groot and b["k"] == 1 else 0
			a = minf(1.0, b["ligt"] / minf(6.0, b["tot"]))
			if b["ligt"] <= 0.0:
				b["t"] = -randf_range(0.5, 5.0)
				s.visible = false
				continue
		if b.get("beeld", -1) != beeld:
			b["beeld"] = beeld
			if b["brief"]:
				s.texture = _brief(beeld % 2)
				s.offset = Vector2(-5, -4)
			else:
				var q := Platen.plaat("leven", "bladgroot%d#%d" % [b["k"], beeld] if groot else "herfstblad#%d" % ((int(b["k"]) % 2) * 2 + beeld))
				s.texture = q.tex
				s.offset = q.schuif
		s.position = b["p"].round()
		s.modulate = Color(licht, snappedf(_sterk * a, 0.05))

## Een briefje dat valt: recht, en gekanteld.
static func _brief(i: int) -> Texture2D:
	if not _tegels.has(i): _tegels[i] = Dier.teken([["RRRRRRRRRR", "RPPPPPPPsR", "RsPPPPPsPR", "RPsPPPsPPR", "RPPsoosPPR", "RPPPooPPPR", "RsssssssPR", "RRRRRRRRRR"],
		["...RRR....", ".RRPPPR...", "RsPPPPPRR.", "RPssooPPPR", ".RPPoosssR", "..RRPPPPPR", "....RPPRR.", ".....RR..."]][i], {"R": Stijl.RAND, "P": Color.WHITE, "s": Color("c9c1da"), "o": Color("d65f57")})
	return _tegels[i]

## Binnen, en buiten regent het: een grijze ruit waar streepjes achterlangs vallen. Per raam een veelhoek van het glas; de rijen worden een keer uitgerekend.
func _achter_glas() -> void:
	var a := _sterk if _doet in ["regen", "motregen"] else 0.0
	var toneel := leven.get_parent() as Node2D
	var wil := Color.WHITE.lerp(TINT_BINNEN, a)
	if absf(toneel.modulate.r - wil.r) > 0.004 or a == 0.0 and toneel.modulate != wil: toneel.modulate = wil
	var ramen: Array = leven.punt("ruit")
	if _ruit == null:
		if a <= 0.0 or ramen.is_empty(): return
		_ruit = Node2D.new()
		_ruit.z_index = 1
		_ruit.set_meta("banen", _glas(ramen))
		_ruit.draw.connect(_teken_ruit)
		add_child(_ruit)
	_ruit.modulate.a = snappedf(a, 0.02)
	if a > 0.0: _ruit.queue_redraw()

## Kolom na kolom hoe hoog het glas daar is: [x, boven, onder].
func _glas(ramen: Array) -> Array:
	var uit: Array = []
	for r: Array in ramen:
		var punten := PackedVector2Array()
		for i in range(0, r.size(), 2): punten.append(Vector2(r[i], r[i + 1]))
		var vak := Rect2(punten[0], Vector2.ZERO)
		for p in punten: vak = vak.expand(p)
		for x in range(int(vak.position.x), int(vak.end.x)):
			var boven := -1
			var onder := -1
			for y in range(int(vak.position.y), int(vak.end.y) + 1):
				if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), punten): continue
				if boven < 0: boven = y
				onder = y + 1
			if boven >= 0: uit.append([x, boven, onder])
	return uit

func _teken_ruit() -> void:
	var grijs := Color(0.24, 0.28, 0.44, 0.45) if leven.avond() else Color(0.62, 0.69, 0.80, 0.46)
	for b: Array in _ruit.get_meta("banen"):
		var hoog: int = b[2] - b[1]
		_ruit.draw_rect(Rect2(b[0], b[1], 1, hoog), grijs)
		if (b[0] * 7) % 5 > 1 or hoog < 5: continue
		var y := posmod(int(_t * (120.0 + (b[0] * 13) % 50)) + b[0] * 37, hoog + 22) - 6      # regen in de tuin
		var van := clampi(y, 0, hoog)
		var tot := clampi(y + 5, 0, hoog)
		if tot > van: _ruit.draw_rect(Rect2(b[0], b[1] + van, 1, tot - van), Color(0.94, 0.97, 1.0, 0.62))
		if (b[0] * 3) % 11 > 1: continue
		y = posmod(int(_t * 7.0) + b[0] * 23, hoog + 12)                                     # en een druppel die over het glas zakt
		if y < hoog - 1: _ruit.draw_rect(Rect2(b[0], b[1] + y, 1, 2), Color(1, 1, 1, 0.85))

## De regenboog na de bui, en het buitje dat in de verte langs trekt.
func _in_de_lucht(delta: float) -> void:
	var lucht: Array = leven.lucht
	if lucht.is_empty(): return
	var hier: Array = leven.punt("boog")                      # alleen waar een heel stuk lucht vrij is, aan de andere kant dan de zon
	var wil := 1.0 if _doet == "" and na_regen() and not leven.avond() and not hier.is_empty() else 0.0
	_boog_aan = move_toward(_boog_aan, wil, delta / 7.0)
	if _boog_aan > 0.0 and _boog.is_empty():
		var midden := Vector2(hier[0], hier[1])
		for om: bool in [false, true]:
			var h := Hemel.new(lucht, leven.stap)
			h.zet(Platen.plaat("leven", "regenboog"), midden, om)
			add_child(h)
			_boog.append(h)
	for h in _boog: h.modulate.a = snappedf(smoothstep(0.0, 1.0, _boog_aan) * 0.95, 0.02)
	if _boog_aan <= 0.0 and not _boog.is_empty():
		for h in _boog: h.queue_free()
		_boog.clear()
	if soort == "bui_ver" and _bui == null:
		_bui = Hemel.new(lucht, leven.stap)
		_bui.modulate.a = 0.0 if _sterk < 1.0 else 0.9
		_bui_x = randf_range(0.2, 0.8) * leven.plek["maat"][0]
		add_child(_bui)
	if _bui != null:
		_bui_x = wrapf(_bui_x + 1.6 * delta, -50.0, leven.plek["maat"][0] + 50.0)
		_bui.zet(Platen.plaat("leven", "bui#%d" % (int(_t * 2.5) % 2)), Vector2(_bui_x, _bui_y(lucht)))
		_bui.modulate.a = move_toward(_bui.modulate.a, 0.9 if soort == "bui_ver" and not leven.avond() else 0.0, delta / 4.0)
		if _bui.modulate.a <= 0.0 and soort != "bui_ver":
			_bui.queue_free()
			_bui = null

func _bui_y(lucht: Array) -> float:
	return maxf(4.0, float(lucht.max()) - 62.0)

# ------------------------------------------------------------------ plassen, spatten, druppels

## Waar plassen liggen kiest Leven een keer per plek; altijd dezelfde.
func _zorg_voor_plassen() -> void:
	if not plassen.is_empty(): return
	for p: Dictionary in leven.kies_plassen():
		p["q"] = Platen.plaat("leven", "plas#%d" % p["k"])
		plassen.append(p)
	if plassen.is_empty(): plassen.append({"p": Vector2(-500, -500), "r": Vector2.ONE, "k": 1, "q": Platen.plaat("leven", "plas#1")})

## In welke plas staat dit punt? {} = droog.
func plas_bij(p: Vector2, ruim := 1.0) -> Dictionary:
	for q in plassen + leven.vaste_plassen() if _plas_a >= 0.25 else leven.vaste_plassen(): if ((p - q["p"]) / (q["r"] * ruim)).length() < 1.0: return q
	return {}

func _teken_plassen() -> void:
	var a := snappedf(clampf(_plas_a * 1.6, 0.0, 1.0), 0.1)
	var k := Color(DONKER, a) if leven.avond() else Color(1, 1, 1, a)
	for q in plassen: _plaats.draw_texture(q["q"].tex, q["p"] + q["q"].schuif, k)

## Iets dat kort leeft: "spat", "rimpel", "plonsje" of een "drup" die `v` px/s2 valt tot `tot`.
func spat(naam: String, p: Vector2, tot := 0.0) -> void:
	if not Hoofd.rust: _los.append({"n": naam, "p": p.round(), "t": 0.0, "tot": tot, "v": 0.0})

func _spetter(dt: float, regent: bool) -> void:
	if _plas_a > 0.0: _zorg_voor_plassen()
	var a := snappedf(clampf(_plas_a * 1.6, 0.0, 1.0), 0.1)
	if a != _plas_getekend:
		_plas_getekend = a
		_plaats.queue_redraw()
	if regent and _stilte < 0.5 and _los.size() < SPATTEN:
		for i in (2 if _doet == "regen" else 1):
			var q: Array = leven.kies_grond("gbpmaznthkrwGPT")
			if not q.is_empty(): spat("rimpel" if q[1] in NAT else "spat", q[0])
		if not plassen.is_empty() and randf() < 0.5:
			var p: Dictionary = plassen.pick_random()
			spat("rimpel", p["p"] + Vector2(randf_range(-0.6, 0.6), randf_range(-0.55, 0.55)) * p["r"])
	var druip: Array = leven.druip
	if not druip.is_empty() and (regent or na_regen()): _druip(druip, dt * (3.0 if regent else 1.1))
	_val(dt)

## Misschien een druppel van een van deze randen: [x0, y0, x1, y1, val] of [x0, y0, x1, y1, val, "rimpel"] als hij in water valt.
func _druip(randen: Array, kans: float) -> void:
	if _stilte > 0.5 or randf() > kans: return
	var d: Array = randen.pick_random()
	var deel := randf()
	var p := Vector2(lerpf(d[0], d[2], deel), lerpf(d[1], d[3], deel))
	spat("drup", p, p.y + d[4])
	if d.size() > 5 and not _los.is_empty(): _los[-1]["na"] = d[5]

func _val(dt: float) -> void:
	if _los.is_empty(): return
	var over: Array[Dictionary] = []
	for s in _los:
		s["t"] += dt
		if s["n"] == "drup":
			s["v"] += 420.0 * dt
			if s["t"] > 0.35: s["p"].y = roundf(s["p"].y + s["v"] * dt)      # eerst hangt hij even
			else: s["v"] = 0.0
			if s["p"].y >= s["tot"]:
				over.append({"n": s.get("na", "spat"), "p": Vector2(s["p"].x, s["tot"]), "t": 0.0, "tot": 0.0, "v": 0.0})
				continue
		if s["n"] == "drup" or s["t"] < (0.42 if s["n"] == "rimpel" else 0.27): over.append(s)
	_los = over
	_voor.queue_redraw()

func _teken_los() -> void:
	for s in _los:
		var k := 0 if s["n"] == "drup" else mini(2, int(s["t"] / (0.42 if s["n"] == "rimpel" else 0.27) * 3.0))
		var q := Platen.plaat("leven", "%s#%d" % [s["n"], k])
		_voor.draw_texture(q.tex, s["p"] + q.schuif)

## Alles meteen zoals het straks is: voor een foto.
func meteen() -> void:
	_sterk = 1.0 if _doet != "" else 0.0
	_plas_a = 1.0 if _doet in ["regen", "motregen"] or na_regen() else _plas_a
	_boog_aan = 1.0 if _doet == "" and na_regen() and not leven.punt("boog").is_empty() else 0.0
	_plas_getekend = -1.0

func _exit_tree() -> void:
	_ruim()
