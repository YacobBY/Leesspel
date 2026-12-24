# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het slotfeest: avond op het strand, heel Klaverdal danst, en jouw vlieger gaat op met een strik voor elk lintje dat je vond.
## Er is altijd taart, en die mag jij aansnijden: tik erop. Je mag ook de vlieger met je vinger sturen, vuurpijlen maken door in de lucht te tikken, en iedereen laten springen. Bij elke dader
## staat er iets anders: Knols soep, het nest van Dommel, of de taart van Bol.
## Wie er komt en waar hij staat komt uit de aflevering: elke regel in `wonen` op deze plek met een staplek "feest_...". Kent de plek die
## staplek niet, dan staat hij op de "x" en "z" van die regel (de leeuw op de rots, de wasbeer in het schip).
##   begin({"lintjes": int, "tekst": [[zin-id, tekst] of tekst, ...]})
## Mag erbij: "speler" (id), "dader", "nogeens": true (van de titel, nog eens kijken: dan telt het niet mee).
## Wat er niet bij staat komt uit Staat. Het lopende verhaal wordt hier afgerond (Staat.rond_af).
## In het boek is links het feest en rechts wat er staat: de regels van het slot, en zodra Komma zijn foto heeft de bladzij van het plakboek.
## Knoppen: volgende (naar de titel, waar het volgende verhaal klaarstaat; alleen als er meer verhalen zijn), nogeens (een nieuw verhaal), rond (terug naar het dal, nu met wind), titel. Vlakken: vlieger, lucht, taart, en elk dier op zijn naam ("dons", "held", "komma").

const Dier := preload("res://schermen/wereld/dier.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const Vlieger := preload("res://schermen/einde/vlieger.gd")
const Vuurwerk := preload("res://schermen/einde/vuurwerk.gd")
const AVOND := preload("res://schermen/wereld/avond.gdshader")
const PLEK := "strand"
const BREED := 270.0
const HEEL := 405.0                      ## zo breed is de plek zelf; op een tablet is er meer van te zien, dan past ook iedereen erop
const RIJEN := 344.0                     ## zoveel rijen moeten er boven het vel te zien zijn
const LINKS := 96.0                     ## zoveel van de brede plek valt links buiten beeld
const ONDER := 356.0                    ## tot deze rij van de plek moet je alles kunnen zien
const TEKST := ["Einde van het eerste verhaal.", "Speel nog eens, dan zit alles anders."]
const STEM := {"gans": "gak", "kangoeroe": "kangoeroe", "konijn": "snuif", "poes": "miauw", "vos": "kef", "hond": "woef", "vogel": "tjilp", "muis": "piepmuis", "wasbeer": "treinfluit"}
## Wat er op het strand staat, naar het soort dier van de dader: [plaat, beeldjes, ms, x, z]
const EXTRA := {"konijn": ["soeppan", 4, 210, 116.0, 58.0], "poes": ["postnest", 4, 620, 78.0, 28.0], "kangoeroe": ["taarttafel", 1, 0, 86.0, 46.0]}
const TAART := ["taart", "taart_hap"]
const TAART_BIJ := Vector2(15.0, 19.0)  ## voxels naast het kind
const TEL := 0.5                        ## s: zo snel wisselt het dansen

var _afl := {}                         ## de gegevens van de aflevering
var _plek := {}
var _toneel := Node2D.new()
var _kader := Control.new()              ## in het boek: de linkerbladzij; daarbuiten is er niets van het feest
var _ruimte := Control.new()             ## in het boek: het midden van de rechterbladzij, voor de bladzij van het plakboek
var _plak: Bladzij
var _mag_plak := false                   ## de foto is er
var _dingen: Array[Dictionary] = []     ## wat vanzelf beweegt
var _dieren := {}
var _materiaal := ShaderMaterial.new()
var _vlieger: Node2D = Vlieger.new()
var _vuur: Node2D = Vuurwerk.new()
var _deel := Deeltjes.new()
var _paneel := PanelContainer.new()
var _vel := ColorRect.new()
var _streep := ColorRect.new()
var _f := 1.0
var _t := 0.0
var _tel := 0
var _dans := 14.0                       ## s dat iedereen nog danst; daarna af en toe
var _lintjes := 0
var _dader := ""
var _speler := "hond"
var _tekst: Array[String] = []
var _stuurt := false
var _rust_over := 0.0                   ## s tot de vlieger weer zijn eigen weg gaat
var _pijl_over := 6.0
var _taart: Sprite2D
var _hapjes := 0
var _lonkt := 5.0                       ## s tot de taart weer glinstert

func bladzij() -> String: return "heel"

func boeklicht() -> Array: return Boek.AVOND

func begin(g: Dictionary) -> void:
	var nogeens: bool = g.get("nogeens", false)
	_lintjes = int(g.get("lintjes", Staat.aantal_lintjes()))
	_dader = str(g.get("dader", Staat.waarde("lot:dader", "")))
	_speler = str(g.get("speler", Staat.verhaal.get("speler", "hond")))
	var afl := Aflevering.laad(str(g.get("aflevering", Staat.verhaal.get("aflevering", Aflevering.lijst()[0]["id"]))))
	if afl != null: _afl = afl.gegevens
	for r in g.get("tekst", _afl.get("einde", {}).get("tekst", TEKST)): _tekst.append(str(r[-1] if r is Array else r.get("tekst", "") if r is Dictionary else r))
	if not nogeens: Staat.rond_af(_lintjes)
	_bouw()
	_maak_paneel(nogeens)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Hoofd.nu.gedraaid.connect(_leg)
	_leg()
	Geluid.muziek("feest")
	Geluid.sfeer("zee")
	_speel_op()
	if not nogeens: _foto()
	else: _plak_in.call_deferred(false)

## Voor het plakboek: het feest, als iedereen staat te dansen.
func _foto() -> void:
	await _tel_af(2.4)
	if is_inside_tree(): Bladzij.bewaar(await Bladzij.neem_van(self, _toneel, _dieren["held"].position, _plek["maat"], []), str(Staat.verhaal.get("aflevering", "aflevering1")))
	if is_inside_tree(): _plak_in(true)

## De bladzij van het plakboek op de rechterbladzij, met de foto die er net bij kwam. Rechtop is daar geen plaats voor.
func _plak_in(zacht: bool) -> void:
	_mag_plak = true
	if _plak != null: _plak.queue_free()
	_plak = null
	if not Hoofd.boek: return
	var breed := minf(_ruimte.size.x - 4.0, 380.0)
	var id: String = _afl.get("id", "aflevering1")
	while breed > 220.0 and Bladzij.hoogte(id, breed) > _ruimte.size.y - 8.0: breed -= 12.0
	if Bladzij.hoogte(id, breed) > _ruimte.size.y: return
	_plak = Bladzij.maak(id, breed)
	_ruimte.add_child(_plak)
	_plak.position = ((_ruimte.size - _plak.size) * Vector2(0.5, 0.45)).round()
	if not zacht or Hoofd.rust: return
	Geluid.speel("papier")
	var naar := _plak.position
	_plak.modulate.a = 0.0
	_plak.position.y -= 18.0
	var t := _plak.create_tween().set_parallel()
	t.tween_property(_plak, "modulate:a", 1.0, 0.2)
	t.tween_property(_plak, "position", naar, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _exit_tree() -> void:
	Geluid.muziek("vanzelf")
	Geluid.sfeer("")
	if Staat.plek != PLEK: Platen.vergeet(PLEK)

# ------------------------------------------------------------------ opbouwen

func _bouw() -> void:
	_plek = Platen.plek(PLEK)
	_toneel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_kader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kader)
	_kader.add_child(_toneel)
	_sprite(_hemel(int(BREED if not ruim() else HEEL) + 2)).position = Vector2(LINKS - 1.0 if not ruim() else -1.0, -HEMEL_HOOG)
	_sprite(Platen.beeld(PLEK, "avond"))
	var t: Array = _plek.get("avond", {}).get("tint", [0.5, 0.59, 0.86])
	_materiaal.shader = AVOND
	_materiaal.set_shader_parameter("tint", Vector3(t[0], t[1], t[2]))
	for d: Dictionary in _plek.get("dingen", []):
		if d["id"] in ["poelglans", "grotglans"]: continue
		var s := _sprite(null)
		s.position = Platen.op_plek(_plek, d["x"], d["z"], d["y"])
		s.z_index = 0 if d.get("ver", false) else Dier.laag(Platen.diepte(d["x"], d["z"], d.get("d", 0)))
		var beelden: Array = [d["avond"]] if d.has("avond") else d["beeld"]
		if d["id"] == "vliegers": beelden = range(4).map(func(k: int) -> String: return "vliegers_op#%d" % k)
		if not d.has("avond") and d["id"] != "vliegers": s.material = _materiaal
		_dingen.append({"s": s, "b": beelden, "ms": 260.0 if d["id"] == "vliegers" else maxf(60.0, d.get("ms", 200)), "nu": -1, "atlas": ""})
	var figuren: Dictionary = _afl.get("figuren", {})
	var soort := str(figuren.get(_dader, {}).get("dier", ""))
	if EXTRA.has(soort):
		var e: Array = EXTRA[soort]
		var s := _sprite(null)
		s.position = Platen.op_plek(_plek, e[3], e[4])
		s.z_index = Dier.laag(e[3] + e[4])
		_dingen.append({"s": s, "b": range(e[1]).map(func(k: int) -> String: return "%s#%d" % [e[0], k]), "ms": maxf(60.0, e[2]), "nu": -1, "atlas": "feest"})
	for d in _dingen: _beeld(d)
	for w: Dictionary in _afl.get("wonen", []):
		if w["plek"] == PLEK and str(w["staplek"]).begins_with("feest_") and figuren.has(w["figuur"]) and not _dieren.has(w["figuur"]):
			_zet_dier(w["figuur"], figuren[w["figuur"]]["plaat"], w["staplek"], Vector2(w.get("x", 0), w.get("z", 0)), int(w.get("kijkt", 0)))
	_zet_dier("held", _speler + "@speler", "feest")
	var h: Array = _plek["staan"]["feest"]
	_zet_dier("komma", "muis@komma", "", Vector2(h[0] + 4.0, h[1] + 25.0))
	var kaas := Platen.plaat("gemeen", "kaas")
	if kaas != null:
		var k := _sprite(kaas.tex)
		k.offset = kaas.schuif
		k.position = Platen.op_plek(_plek, h[0] + 38.0, h[1] + 52.0)
		k.z_index = Dier.laag(h[0] + h[1] + 90.0)
	_taart = _sprite(null)
	_taart.position = Platen.op_plek(_plek, h[0] + TAART_BIJ.x, h[1] + TAART_BIJ.y)
	_taart.z_index = Dier.laag(h[0] + h[1] + TAART_BIJ.x + TAART_BIJ.y)
	_zet_taart()
	_vuur.z_index = 1
	_vuur.bodem = 120.0
	_vlieger.z_index = Dier.VOOR + 2
	_deel.z_index = Dier.VOOR + 3
	for n: Node2D in [_vuur, _vlieger, _deel]: _toneel.add_child(n)
	_vlieger.hand = _hand()
	_vlieger.neer(_vlieger.hand)

func _sprite(t: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = t
	_toneel.add_child(s)
	return s

func _zet_dier(id: String, plaat: String, staplek: String, los := Vector2.ZERO, kijkt := 0) -> void:
	var s: Array = _plek["staan"].get(staplek, [los.x, los.y, kijkt])
	var n: Node2D = Dier.maak(_plek, id, plaat, Vector2(s[0], s[1]), int(s[2]))
	n.zet_materiaal(_licht())
	_toneel.add_child(n)
	_dieren[id] = n

## Onder de lampions is het warm: dieren worden minder blauw dan de rest van de avond.
func _licht() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = AVOND
	m.set_shader_parameter("tint", Vector3(0.86, 0.80, 0.86))
	return m

func _zet_taart() -> void:
	var q := Platen.plaat("gemeen", TAART[mini(_hapjes % 4, 1)])
	_taart.texture = q.tex
	_taart.offset = q.schuif

func _vlak_taart() -> Rect2:
	return Rect2(_taart.position + _taart.offset, _taart.texture.get_size())

## Aansnijden, en dan een hapje voor iedereen. Na drie hapjes staat er een nieuwe.
func _snijd() -> void:
	_hapjes += 1
	_zet_taart()
	Geluid.speel("hap" if _hapjes % 4 else "tover")
	var m := _vlak_taart().get_center()
	_deel.strooi("kruimel" if _hapjes % 4 else "ster", m, 7, 12.0)
	for id: String in _dieren: _dieren[id].doe("juich" if _hapjes == 1 or id in ["held", "komma"] else "blij", 1100)
	_dans = maxf(_dans, 4.0)
	if Hoofd.rust or _hapjes % 4 == 0: return
	var punt := Platen.plaat("gemeen", "taartpunt")          # een punt wipt naar het kind toe
	var s := _sprite(punt.tex)
	s.offset = punt.schuif
	s.position = _taart.position
	s.z_index = Dier.VOOR + 1
	var t := s.create_tween()
	t.tween_property(s, "position", _dieren["held"].position + Vector2(0, -34), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.35)
	t.tween_callback(func() -> void:
		_deel.strooi("hart", s.position, 4, 9.0)
		s.queue_free())

func _hand() -> Vector2:
	return _dieren["held"].position + Vector2(-9, -26)

const HEMEL_HOOG := 240

## De lucht boven de plek: donkerder naar boven, met sterren. In dezelfde trapjes als de rest.
func _hemel(b: int) -> Texture2D:
	var img := Image.create_empty(b, HEMEL_HOOG, false, Image.FORMAT_RGBA8)
	var rij: Array[Color] = [Color("333569"), Color("3d4079"), Color("494d8a"), Color("545898"), Color("5e62a6")]
	for y in HEMEL_HOOG:
		var t := float(y) / HEMEL_HOOG * rij.size()
		var i := mini(int(t), rij.size() - 1)
		for x in b:
			var j := i
			if i + 1 < rij.size() and ((t - i > 0.86 and (x + y) % 2 == 0) or (t - i > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2)): j = i + 1
			img.set_pixel(x, y, rij[j])
	var r := RandomNumberGenerator.new()
	r.seed = 11
	for i in 70:
		var p := Vector2i(r.randi_range(2, b - 3), r.randi_range(2, HEMEL_HOOG - 3))
		img.set_pixelv(p, img.get_pixelv(p).lerp(Color("fff6d8"), 0.9 if i % 3 == 0 else 0.45))
		if i % 12 == 0:
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: img.set_pixelv(p + d, img.get_pixelv(p + d).lerp(Color("fff6d8"), 0.35))
	return ImageTexture.create_from_image(img)

func _maak_paneel(kijkt_terug: bool) -> void:
	# papier tot de onderrand met een streep erboven, zoals bij het rondlopen
	for q: Array in [[_vel, Stijl.PAPIER], [_streep, Stijl.RAND]]:
		q[0].color = q[1]
		q[0].z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 6
		add_child(q[0])
	_paneel.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 5
	_paneel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_paneel.minimum_size_changed.connect(_leg, CONNECT_DEFERRED)      # de hoogte van tekst volgt pas uit zijn breedte
	add_child(_paneel)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 6)
	_paneel.add_child(kolom)
	for i in _tekst.size():
		var l := Label.new()
		l.text = _tekst[i]
		l.theme_type_variation = "Kop" if i == 0 else "Dier"
		l.add_theme_font_size_override("font_size", 21 if i == 0 else 19)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 300.0
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kolom.add_child(l)
	_ruimte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ruimte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kolom.add_child(_ruimte)
	var knoppen: Array = [[["nogeens", "Nog een keer", ""]], [["rond", "Nog even rondlopen", "Zacht"], ["titel", "Klaar", "Zacht"]]]
	if Hoofd.verhalen().size() > 1: knoppen = [[["volgende", "Andere verhalen", ""]], [["nogeens", "Nog een keer", "Zacht"], ["rond", "Rondlopen", "Zacht"], ["titel", "Klaar", "Zacht"]]]      # zoals bij het slot van de andere (schermen/uit)
	if kijkt_terug: knoppen = [[["titel", "Klaar", ""]]]                   # van de titel: er kan een ander verhaal lopen
	for r: Array in knoppen:
		var rij := HBoxContainer.new()
		rij.add_theme_constant_override("separation", 10)
		kolom.add_child(rij)
		for q: Array in r:
			var k := Button.new()
			k.name = q[0]
			k.text = q[1]
			k.theme_type_variation = q[2]
			k.custom_minimum_size.y = 58.0 if q[2] == "" else 50.0
			k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			k.size_flags_stretch_ratio = 2.2 if q[0] == "rond" and r.size() < 3 else 1.0
			k.add_theme_font_size_override("font_size", 20 if q[2] == "" else 17 if r.size() < 3 else 16)
			if r.size() > 2: for w: String in ["normal", "hover", "pressed", "focus"]:      # drie naast elkaar op 360 breed
				k.add_theme_stylebox_override(w, PixelVak.maak(Stijl.PAPIER if w != "pressed" else Stijl.PAPIER.lerp(Stijl.RAND, 0.14), Stijl.RAND, Vector2(6, 8), 3 if w != "pressed" else 0))
			k.pressed.connect(_weg.bind(q[0]))
			rij.add_child(k)

func _leg() -> void:
	_f = size.x / BREED
	_kader.clip_contents = Hoofd.boek
	_ruimte.visible = Hoofd.boek
	_ruimte.size_flags_vertical = Control.SIZE_FILL
	_ruimte.custom_minimum_size.y = 34.0
	for q: Control in [_vel, _streep]: q.visible = not Hoofd.boek
	if Hoofd.boek:
		_leg_boek()
		return
	_kader.position = Vector2.ZERO
	_kader.size = size
	var v := veilig()
	var hoog := _paneel.get_combined_minimum_size().y
	var breed := size.x - 32.0 if not ruim() else vel()
	_paneel.size = Vector2(breed, hoog)
	_paneel.position = Vector2(roundf((size.x - breed) * 0.5), v.end.y - hoog - 14.0)
	var links := LINKS
	if ruim():
		_f = clampf(PixelVak.PX * heel((_paneel.position.y - 14.0) / RIJEN / PixelVak.PX), size.x / (HEEL - 10.0), _f)
		links = clampf(LINKS + (BREED - size.x / _f) * 0.5, 0.0, HEEL - size.x / _f)
	var top := roundf((_paneel.position.y - 14.0) / _f)
	_toneel.scale = Vector2.ONE * _f
	_toneel.position = Vector2(-links * _f, (top - ONDER) * _f)
	_vel.position = Vector2(0.0, top * _f)
	_vel.size = Vector2(size.x, size.y - top * _f)
	_streep.position = _vel.position
	_streep.size = Vector2(size.x, 2.0 * _f)
	if _vlieger.is_inside_tree() and not _stuurt: _vlieger.doel = _thuis()

func _leg_boek() -> void:
	var l := Hoofd.links
	var r := Hoofd.rechts
	_kader.position = l.position
	_kader.size = l.size
	_f = l.size.x / BREED
	_toneel.scale = Vector2.ONE * _f
	_toneel.position = Vector2(-LINKS * _f, 0.0)
	var hoog := _paneel.get_combined_minimum_size().y              # de regels en de knoppen horen bij elkaar, net boven het midden van de bladzij
	_paneel.size = Vector2(r.size.x - 34.0, hoog)
	_paneel.position = r.position + Vector2(18.0, roundf(maxf(26.0, (r.size.y - hoog) * 0.44)))
	if _vlieger.is_inside_tree() and not _stuurt: _vlieger.doel = _thuis()
	if _mag_plak: _plak_in.call_deferred(false)

func _weg(naar: String) -> void:
	Geluid.speel("tik")
	if naar == "volgende":
		Hoofd.nu.kies()
		return
	if naar == "titel":
		Hoofd.nu.ga("titel")
		return
	if naar == "nogeens": Staat.begin_opnieuw()
	Hoofd.nu.begin_verhaal()

# ------------------------------------------------------------------ het feest

## Bovenste rij die in beeld is, in kunstpixels van de plek.
func _top() -> float:
	return (veilig().position.y - _toneel.position.y) / _f

## De vlieger gaat op, en dan komt er een voor een een lintje aan: een loopje van tonen omhoog.
func _speel_op() -> void:
	_vlieger.doel = _thuis()
	if Hoofd.rust:
		_vlieger.zet_lintjes(_lintjes)
		_vlieger.neer(_vlieger.doel)
		return
	_vlieger.doel = _vlieger.hand + Vector2(-8, -20)
	await _tel_af(0.7)
	if not is_inside_tree(): return
	Geluid.speel("vlieger")
	_vlieger.doel = _thuis()
	await _tel_af(1.3)
	if not is_inside_tree(): return
	var tel := minf(0.17, 3.2 / maxf(1.0, _lintjes))
	Geluid.wijsje(mini(_lintjes, 16), "dorp")
	for i in _lintjes:
		_vlieger.zet_lintjes(i + 1)
		_deel.strooi("ster", _vlieger.plek + Vector2(0, 18), 2, 4.0)
		await _tel_af(tel)
		if not is_inside_tree(): return
	Geluid.speel("einde")
	_vlieger.lus()
	_vuur.snippers(Rect2(LINKS, _top() - 60.0, BREED, 90.0), 70)
	for i in 5: _vuur.pijl(Vector2(LINKS + [70.0, 205.0, 130.0, 235.0, 40.0][i], _top() + [52.0, 40.0, 30.0, 84.0, 90.0][i]), i * 0.55)

func _tel_af(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _thuis() -> Vector2:
	return Vector2(LINKS + 150.0, maxf(_top() + 46.0, _hand().y - 290.0))

func _process(delta: float) -> void:
	_t += delta
	for d in _dingen: _beeld(d)
	_vlieger.hand = _hand()
	if not _stuurt and _rust_over > 0.0:
		_rust_over -= delta
		if _rust_over <= 0.0: _vlieger.doel = _thuis()
	if Hoofd.rust: return
	_dans -= delta
	var tel := int(_t / TEL)
	if tel != _tel:
		_tel = tel
		_dansje()
	_lonkt -= delta
	if _hapjes == 0 and _lonkt < 0.0:
		_lonkt = 2.6
		_deel.glans(_vlak_taart().get_center() + Vector2(randf_range(-14.0, 14.0), randf_range(-12.0, 2.0)))
	_pijl_over -= delta
	if _pijl_over < 0.0:
		_pijl_over = randf_range(3.5, 7.0)
		_vuur.pijl(Vector2(LINKS + randf_range(24.0, BREED - 24.0), _top() + randf_range(26.0, 96.0)))

## Om en om een sprongetje, zolang het feest net begonnen is; daarna doet er af en toe iemand iets.
func _dansje() -> void:
	var i := 0
	for id: String in _dieren:
		i += 1
		if _dans > 0.0:
			if (i + _tel) % 2 == 0: _dieren[id].doe("blij" if (i + _tel / 4) % 3 else "juich", 460)
		elif randf() < 0.07: _dieren[id].doe(["blij", "wuif", "juich"].pick_random(), 900)

func _beeld(d: Dictionary) -> void:
	var nu: int = int(_t * 1000.0 / d["ms"]) % d["b"].size()
	if nu == d["nu"]: return
	d["nu"] = nu
	var q := Platen._plaat("res://schermen/einde/beeld/feest", d["b"][nu]) if d["atlas"] == "feest" else Platen.ding(PLEK, d["b"][nu])
	if q == null: return
	d["s"].texture = q.tex
	d["s"].offset = q.schuif

# ------------------------------------------------------------------ vinger

func _naar_toneel(p: Vector2) -> Vector2:
	return (p - _kader.position - _toneel.position) / _f

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _druk(e.position)
		else: _laat_los()
	elif e is InputEventMouseMotion and _stuurt: _stuur(_naar_toneel(e.position))

func _druk(p: Vector2) -> void:
	var raak := ""
	var v := vlakken()
	for id: String in _dieren: if v[id].has_point(p) and (raak == "" or _dieren[id].z_index > _dieren[raak].z_index): raak = id
	var q := _naar_toneel(p)
	if _vlak_taart().grow(5.0).has_point(q) and not v["vlieger"].has_point(p):
		_snijd()
		return
	if Hoofd.boek and not Hoofd.links.has_point(p): return
	if raak != "" and not v["vlieger"].has_point(p):
		_dieren[raak].doe("juich", 1000)
		_deel.strooi(["hart", "noot", "ster"].pick_random(), _dieren[raak].position + Vector2(0, -42), 4, 10.0)
		Geluid.speel(STEM.get(_dieren[raak].soort, "hee"))
		_dans = maxf(_dans, 3.0)
		return
	if q.y > 200.0: return                       # zand
	_stuurt = true
	_stuur(q)
	if v["vlieger"].has_point(p):
		_vlieger.lus()
		Geluid.speel("zwiep")
	elif q.y < 110.0: _vuur.pijl(q)

func _stuur(q: Vector2) -> void:
	_vlieger.doel = Vector2(clampf(q.x, LINKS + 20.0, LINKS + BREED - 20.0), clampf(q.y, _top() + 20.0, 190.0))

func _laat_los() -> void:
	if not _stuurt: return
	_stuurt = false
	_rust_over = 4.0

func stand() -> Dictionary:
	return {"tekst": " ".join(_tekst), "lintjes": _lintjes, "dader": _dader, "hapjes": _hapjes}

func vlakken() -> Dictionary:
	var uit := {"lucht": Rect2(_kader.position.x + 20.0, veilig().position.y + 20.0, 60.0, 60.0)}
	for id: String in _dieren: uit[id] = _vlak(_dieren[id].vlak())
	uit["taart"] = _vlak(_vlak_taart())
	uit["vlieger"] = _vlak(_vlieger.vlak())
	return uit

func _vlak(r: Rect2) -> Rect2:
	return Rect2(_kader.position + _toneel.position + r.position * _f, r.size * _f)
