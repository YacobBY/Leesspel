# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De kast met kleren. Je dier staat groot op het kleed en draait rond, Komma zit ernaast op een kruk; een tik op de ander wisselt ze om. Een tik op een
## vak trekt het aan, nog een tik weer uit. Wat je nog niet hebt is een schaduw, met een zin over hoe je eraan komt. Heeft wat je draagt meer kleuren, dan
## liggen onder in de kast knopen in die kleuren; de kast onthoudt welke je koos.
##   begin({"drager": "speler" | "komma", "soort": "hoofd" | "gezicht" | "hals" | "rug", "speler": "hond"})   klaar({})     alles mag weg
## In het boek is het hele boek van de kast: links de kamer met jullie twee, zo groot als kan, en rechts de kast met meer planken en wat er gezegd wordt.
## Knoppen: soort_<soort>, vak_<id>, kleur_<kleur>, wissel (de ander), draai, meer (volgende plank), dicht.

const PX := PixelVak.PX
const TABS := {"hoofd": "wolmuts", "gezicht": "bril", "hals": "sjaal", "rug": "rugzak"}
const KOLOM := 5
const TUSSEN := 5.0
const TOP := 66.0                       ## de tabs, tot de eerste plank
const LADE := 58.0                      ## onderaan: de knopen en "Meer"
const BALK := 54.0                      ## de naam en een zin
const BALK_BOEK := 68.0                 ## in het boek staan ze boven de kast, naast het kruisje
const TONEEL := 290.0                   ## zo hoog blijft het toneel als er plaats is voor een plank meer
const MATEN := [4.5, 4.0, 3.5, 3.0, 2.5, 2.0, 1.5, 1.0]      ## zo groot kan een kunstpixel van een dier zijn; de grootste die past, met zijn hoed en al
const GROOT := [6.0, 5.5, 5.0]          ## op een hele bladzij mag het nog groter
const KRUK := 26.0
const DRAAI_S := 2.2
const ZEG := {"kies": "Tik op een vak.", "leeg": "Die is nog ergens in het dal.", "spel": "Die krijg je bij de spelletjes.", "grap": "Die ligt op een gekke plek.", "kleur": "Kies een kleur.", "uit": "Weer in de kast.", "komma": "Nu is Komma aan de beurt.", "speler": "Nu ben jij aan de beurt."}
## Zo veel kleuren, zo veel knopen: de knoop heeft de kleur van de stof.
const KNOOP := {"rood": Color("db6a62"), "blauw": Color("6e9bdc"), "groen": Color("74ae76"), "geel": Color("f4cb58"), "paars": Color("a98ccb"), "roze": Color("f29ab2"), "zwart": Color("5a5470"),
	"goud": Color("f0c04a"), "zilver": Color("c2c8da"), "wit": Color("fbf4e6"), "bruin": Color("a9744c"), "grijs": Color("bbc3d4"), "hout": Color("e2b878"), "bont": Color("ee8f98"), "schelp": Color("f6cdbe")}

var drager := "speler"
var soort := "hoofd"
var plank := 0
var _dier := "hond"
var _tekst := ["", ZEG["kies"]]         ## de naam, en een zin eronder
var _rijen := 3
var _staat := false                     ## staan de dieren al? Dan schuiven ze naar hun nieuwe plek
var _achter := _Kamer.new()
var _kast := _Kamer.new()               ## in het boek: de kast op de rechterbladzij
var _pop := {}                          ## drager -> _Pop
var _tabs := {}
var _vakken: Array[Button] = []
var _knopen: Array[Button] = []
var _regel := Label.new()
var _zin := Label.new()
var _meer := Button.new()
var _wissel := Button.new()
var _draai := Button.new()
var _dicht := Button.new()
var _t := 0.0
var _stil := 0.0                        ## zo lang draait het dier even niet

func bladzij() -> String: return "heel"

func begin(g: Dictionary) -> void:
	drager = "komma" if g.get("drager") == "komma" else "speler"
	soort = str(g.get("soort", "hoofd")) if g.get("soort", "") in TABS else "hoofd"
	_dier = str(g.get("speler", Staat.verhaal.get("speler", "hond"))).get_slice("@", 0)
	if Platen.dier(_dier, "rust", 0, "speler") == null or not _dier in ["hond", "poes", "konijn", "vos"]: _dier = "hond"
	for c: Control in [_kast, _achter]:
		add_child(c)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kast.modus = "kast"
	for w: String in ["speler", "komma"]:
		var p := _Pop.new()
		p.drager = w
		p.dier = _dier if w == "speler" else "muis"
		add_child(p)
		_pop[w] = p
	for q: Array in [[_wissel, "wissel", _wissel_om], [_draai, "draai", _draai_om]]:
		q[0].name = q[1]
		q[0].flat = true
		q[0].focus_mode = Control.FOCUS_NONE
		for s: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]: q[0].add_theme_stylebox_override(s, StyleBoxEmpty.new())
		q[0].pressed.connect(q[2])
		add_child(q[0])
	for l: Label in [_regel, _zin]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.theme_type_variation = "Dier"
		add_child(l)
	_zin.add_theme_font_size_override("font_size", 18)
	for s: String in TABS:
		var t := _Vak.new()
		t.name = "soort_" + s
		t.tab = true
		t.plaat = Kleren.icoon(TABS[s])
		t.pressed.connect(kies_soort.bind(s))
		add_child(t)
		_tabs[s] = t
	_meer.name = "meer"
	_meer.theme_type_variation = "Zacht"
	_meer.pressed.connect(func() -> void:
		plank = (plank + 1) % _planken()
		Geluid.speel("schuif")
		_vul())
	add_child(_meer)
	_meer.text = "Meer"
	PixelIcoon.op(_meer, "verder")
	_meer.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_meer.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dicht.name = "dicht"
	_dicht.theme_type_variation = "Rond"
	_dicht.size = Vector2(48, 48)
	_dicht.pressed.connect(func() -> void: terug())
	add_child(_dicht)
	Paneel.pictogram(_dicht, "sluit", "x")
	Kleren.nu.veranderd.connect(_op_kleren)
	resized.connect(_leg)
	Hoofd.nu.gedraaid.connect(_leg)
	_tekst = _draagt_nu()
	_vul()
	Geluid.speel("deur")

func _exit_tree() -> void:
	if Kleren.nu.veranderd.is_connected(_op_kleren): Kleren.nu.veranderd.disconnect(_op_kleren)

func terug() -> bool:
	if is_queued_for_deletion(): return true
	Geluid.speel("deur_dicht")
	klaar.emit({})
	return true

func stand() -> Dictionary:
	return {"tekst": " ".join(_tekst).strip_edges(), "drager": drager, "soort": soort, "plank": plank, "draagt": Kleren.draagt(drager)}

# ------------------------------------------------------------------ kiezen

## Wat er in deze kast hoort te liggen: alles wat deze drager past, ook wat het kind nog niet heeft.
func stukken() -> Array:
	return Kleren.alles().keys().filter(func(id: String) -> bool: return Kleren.stuk(id)["soort"] == soort and Kleren.past(drager, id))

func _planken() -> int: return maxi(1, ceili(stukken().size() / float(KOLOM * _rijen)))

func kies_soort(s: String) -> void:
	if s == soort: return
	soort = s
	plank = 0
	_tekst = _draagt_nu()
	Geluid.speel("tik")
	_vul()

func _naam(id: String) -> String:
	var n := str(Kleren.stuk(id)["naam"])
	return n.substr(0, 1).to_upper() + n.substr(1)

## Wat er nu in deze soort aan is, en wat je kunt doen.
func _draagt_nu() -> Array:
	var id := str(Kleren.draagt(drager).get(soort, ""))
	return ["", ZEG["kies"]] if id == "" else [_naam(id) + ".", ZEG["kleur"] if Kleren.stuk(id)["kleuren"].size() > 1 else ZEG["kies"]]

func _kies(id: String, vak: Control) -> void:
	if not Kleren.heeft(id):
		_tekst = [_naam(id) + "?", str(Kleren.stuk(id).get("wenk", ZEG["spel"] if Oefening.geeft(id) else ZEG["grap"] if Kleren.stuk(id).get("grap", false) else ZEG["leeg"]))]
		_schrijf()
		Geluid.speel("klop")
		_wiebel(vak)
		return
	if str(Kleren.draagt(drager).get(soort, "")).get_slice("/", 0) == id:
		_tekst = ["", ZEG["uit"]]
		Geluid.speel("ritsel_1")
		Kleren.draag(drager, soort, "")
		return
	_trek_aan(Kleren.laatst(drager, id))

func _trek_aan(id: String) -> void:
	var s := Kleren.stuk(id)
	_tekst = [_naam(id) + "!", ZEG["kleur"] if s["kleuren"].size() > 1 else ""]
	Geluid.speel("giechel_1" if s.get("grap", false) else "kies")
	Kleren.draag(drager, soort, id)
	_stil = 3.0
	_pop[drager].blij()
	if not Hoofd.rust: Feest.bij(self, _pop[drager].vlak())

func _wissel_om() -> void:
	drager = "komma" if drager == "speler" else "speler"
	plank = 0
	_tekst = ["", ZEG[drager]]
	Geluid.speel("piep" if drager == "komma" else "hee")
	if Kleren.alles().values().all(func(s: Dictionary) -> bool: return s["soort"] != soort or not drager in s["voor"]): soort = "hoofd"
	_vul()
	_pop[drager].blij()

func _draai_om() -> void:
	_stil = 4.0
	_pop[drager].draai()
	Geluid.speel("tik")

func _op_kleren(_wie: String) -> void:
	_vul()

func _wiebel(c: Control) -> void:
	if Hoofd.rust: return
	var x := c.position.x
	var t := create_tween()
	for d: float in [4.0, -4.0, 2.0, 0.0]: t.tween_property(c, "position:x", x + d, 0.05)

# ------------------------------------------------------------------ neerzetten

func _vul() -> void:
	_rijen = _hoeveel_rijen()
	for k in _vakken + _knopen:
		remove_child(k)
		k.queue_free()
	_vakken.clear()
	_knopen.clear()
	var aan := str(Kleren.draagt(drager).get(soort, ""))
	for s: String in _tabs: _tabs[s].aan = s == soort
	var alle := stukken()
	plank = clampi(plank, 0, _planken() - 1)
	for i in KOLOM * _rijen:
		var j := plank * KOLOM * _rijen + i
		if j >= alle.size(): break
		var id: String = alle[j]
		var v := _Vak.new()
		v.name = "vak_" + id
		v.leeg = not Kleren.heeft(id)
		v.aan = aan.get_slice("/", 0) == id
		v.plaat = Kleren.icoon(id if v.leeg else (aan if v.aan else Kleren.laatst(drager, id)), v.leeg)
		v.pressed.connect(_kies.bind(id, v))
		add_child(v)
		_vakken.append(v)
	if aan != "" and Kleren.stuk(aan)["kleuren"].size() > 1:
		for k: String in Kleren.stuk(aan)["kleuren"]:
			var b := _Knoop.new()
			b.name = "kleur_" + k
			b.kleur = KNOOP.get(k, Color.WHITE)
			b.aan = Kleren.kleur(aan) == k
			b.pressed.connect(_trek_aan.bind(aan.get_slice("/", 0) + "/" + k))
			add_child(b)
			_knopen.append(b)
	_meer.visible = _planken() > 1
	_schrijf()
	move_child(_dicht, -1)
	_leg()

func _schrijf() -> void:
	_regel.text = _tekst[0]
	_zin.text = _tekst[1]
	_leg_tekst()

## Is er maar een regel, dan staat die in het midden.
func _leg_tekst() -> void:
	var een: bool = _tekst[0] == "" or _tekst[1] == ""
	var y := _achter.vloer + 3.0
	if Hoofd.boek:
		y = 8.0 if een else 6.0
		for q: Array in [[_regel, 0.0, 28.0], [_zin, 28.0, 26.0]]:
			q[0].visible = q[0].text != ""
			q[0].size = Vector2(Hoofd.rechts.size.x - 84.0, BALK_BOEK - 16.0 if een else q[2])
			q[0].position = Hoofd.rechts.position + Vector2(18.0, y if een else y + q[1])
		return
	for q: Array in [[_regel, 0.0, 28.0], [_zin, 26.0, 24.0]]:
		q[0].visible = q[0].text != ""
		q[0].size = Vector2(size.x - 16.0, BALK - 4.0 if een else q[2])
		q[0].position = Vector2(8, y if een else y + q[1])

func _vak() -> Vector2:
	var b := clampf(floorf(((size.x if not Hoofd.boek else Hoofd.rechts.size.x) - 24.0 - (KOLOM - 1) * TUSSEN) / KOLOM), 56.0, 84.0)
	var h := clampf(b - 4.0, 56.0, 72.0)
	if not Hoofd.boek: return Vector2(b, h)
	var ruimte := size.y - BALK_BOEK - TOP - LADE - 6.0        # een hele bladzij hoog: de planken verdelen wat er is
	return Vector2(b, floorf(ruimte / clampi(int(ruimte / (h + TUSSEN)), 3, 6)) - TUSSEN)

func _hoeveel_rijen() -> int:
	if Hoofd.boek: return clampi(int((size.y - BALK_BOEK - TOP - LADE - 6.0) / (_vak().y + TUSSEN)), 3, 6)
	for n: int in [5, 4]: if veilig().size.y - TOP - LADE - BALK - n * (_vak().y + TUSSEN) >= TONEEL: return n
	return 3

func _leg() -> void:
	if _hoeveel_rijen() != _rijen:
		_vul()
		return
	var v := veilig()
	var vak := _vak()
	var breed := KOLOM * vak.x + (KOLOM - 1) * TUSSEN
	var links := roundf((size.x - breed) * 0.5)
	var rij := vak.y + TUSSEN
	var y := v.position.y + maxf(200.0, v.size.y - TOP - _rijen * rij - LADE - BALK)
	_kast.visible = Hoofd.boek
	_achter.modus = "kamer" if Hoofd.boek else "alles"
	if Hoofd.boek:
		_leg_boek(vak, breed, rij)
		return
	_achter.position = Vector2.ZERO
	_achter.size = size
	_achter.vloer = y
	_achter.balk = BALK
	_achter.boven = v.position.y
	_achter.kast = Rect2(links - 10.0, y + BALK, breed + 20.0, size.y - y - BALK)
	_achter.planken = _rijen
	_achter.rij = rij
	_achter.top = TOP
	_leg_tekst()
	_zet_dieren(v, y)
	_dicht.position = Vector2(v.end.x - 56.0, v.position.y + 8.0)
	_leg_kast(links, y + BALK, vak, breed, rij)

func _leg_boek(vak: Vector2, breed: float, rij: float) -> void:
	var l := Hoofd.links
	var r := Hoofd.rechts
	_achter.position = l.position
	_achter.size = l.size
	_achter.boven = 0.0
	_achter.vloer = l.size.y - 26.0
	_kast.position = r.position
	_kast.size = r.size
	_kast.kast = Rect2(roundf((r.size.x - breed) * 0.5) - 10.0, BALK_BOEK, breed + 20.0, r.size.y - BALK_BOEK)
	_kast.planken = _rijen
	_kast.rij = rij
	_kast.top = TOP
	_leg_tekst()
	_zet_dieren(l, _achter.vloer)
	_dicht.position = Vector2(r.end.x - 56.0, 8.0)
	_leg_kast(r.position.x + roundf((r.size.x - breed) * 0.5), BALK_BOEK, vak, breed, rij)

## De tabs, de planken en wat er onder in de kast ligt; `y` = de bovenkant van de kast.
func _leg_kast(links: float, y: float, vak: Vector2, breed: float, rij: float) -> void:
	y += 6.0
	var b := (breed - 3.0 * TUSSEN) / 4.0
	var i := 0
	for s: String in _tabs:
		_tabs[s].position = Vector2(links + i * (b + TUSSEN), y)
		_tabs[s].size = Vector2(b, 52)
		i += 1
	y += TOP - 6.0
	for j in _vakken.size():
		_vakken[j].size = vak
		_vakken[j].position = Vector2(links + (j % KOLOM) * (vak.x + TUSSEN), y + (j / KOLOM) * rij)
	# de knopen liggen op de eerste lege plank, vlak onder de kleren; is alles vol, dan onderin naast "Meer"
	var vol := ceili(_vakken.size() / float(KOLOM))
	var onderin := vol >= _rijen or _planken() > 1
	for j in _knopen.size():
		_knopen[j].size = Vector2(44, 46)
		_knopen[j].position = Vector2(links + j * 45.0, y + _rijen * rij + 1.0) if onderin else Vector2(links + 4.0 + j * 50.0, y + vol * rij + rij - TUSSEN - 47.0)
	(_achter if not Hoofd.boek else _kast).leeg = vol if onderin else vol + 1
	y += _rijen * rij + 1.0
	var over := _knopen.size() * 45.0 + (6.0 if onderin and not _knopen.is_empty() else 0.0)
	_meer.size = Vector2(breed - over, 48)
	_meer.position = Vector2(links + over, y)
	_achter.queue_redraw()
	_kast.queue_redraw()

## Je dier links op het kleed, de ander rechts op zijn kruk: zo groot als kan zonder elkaar te raken, ook met een hoge hoed op en in een sprongetje.
func _zet_dieren(v: Rect2, y: float) -> void:
	var g: _Pop = _pop[drager]
	var k: _Pop = _pop["komma" if drager == "speler" else "speler"]
	k.kijkt = 3                                         # wie wacht kijkt toe
	var mg := g.maten()
	var mk := k.maten([["rust", 3]])
	var kruk := y - 22.0 - KRUK
	var vel_ := size.x if not Hoofd.boek else v.size.x
	var van := 0.0 if not Hoofd.boek else v.position.x
	var ruim := vel_ - 22.0
	var s := 1.0
	var t := 1.0
	for q: float in (MATEN if not Hoofd.boek else GROOT + MATEN):
		if s > 1.0 and q < s - 0.6: break                 # voor een grotere wachter levert je dier hoogstens een maatje in
		if (mg["top"] + mg["onder"]) * q * PixelVak.PX > y - 10.0 - v.position.y: continue
		for w: float in [2.0, 1.5, 1.25, 1.0]:
			if w > maxf(1.0, q * 0.75) or (mg["b"] * q + mk["b"] * w) * PixelVak.PX > ruim or mk["hoog"] * w * PixelVak.PX > kruk - v.position.y - 60.0: continue
			if w > t or s == 1.0:
				s = q
				t = w
			break
		if t >= 1.5: break
	s *= PixelVak.PX
	t *= PixelVak.PX
	var over := maxf(0.0, vel_ - 16.0 - mg["b"] * s - mk["b"] * t)
	var voet: float = y - 6.0 - mg["onder"] * s
	var waar := Vector2(van + maxf(8.0 + over * 0.35 + mg["l"] * s, 2.0 + mg["spring"] * s), voet)
	var wacht := Vector2(van + vel_ - 8.0 - over * 0.25 - mk["r"] * t, kruk)
	g.zet(waar, s, _staat)
	k.zet(wacht, t, _staat)
	move_child(g, 3)
	move_child(k, 2)
	_staat = true
	_achter.kleed = waar.x - van + (mg["r"] - mg["l"]) * s * 0.5
	_achter.kruk = Vector2(wacht.x - van, kruk)
	_draai.position = Vector2(van + 8.0, maxf(v.position.y, voet - mg["hoog"] * s))
	_draai.size = Vector2(maxf(60.0, mg["b"] * s + over * 0.3), y - _draai.position.y)
	_wissel.size = Vector2(maxf(60.0, mk["b"] * t), maxf(60.0, mk["hoog"] * t + KRUK))
	_wissel.position = Vector2(minf(van + vel_ - _wissel.size.x, wacht.x - mk["l"] * t), y - 12.0 - _wissel.size.y)

func _process(delta: float) -> void:
	if Hoofd.rust: return
	_t += delta
	_stil -= delta
	if _t > DRAAI_S:
		_t = 0.0
		if _stil <= 0.0: _pop[drager].draai()

# ------------------------------------------------------------------ onderdelen

## Een dier met zijn kleren aan.
class _Pop extends Node2D:
	var drager := ""
	var dier := ""
	var kijkt := 0
	const HOP := 3.0                    ## zo hoog springt hij, in kunstpixels
	var _beeld := Sprite2D.new()
	var _rij: Array = []                ## wat hij even doet: [houding, seconden]
	var _t := 0.0
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_beeld.centered = false
		add_child(_beeld)
	var _schuif: Tween
	func _plaat(houding: String, r: int) -> Platen.Plaat:
		var q := Kleren.plaat(drager, dier, houding, r)
		return q if q != null else Platen.dier(dier, houding, r, drager)      # zijn kleren zijn nog niet binnen
	## Hoe ver hij met zijn kleren om zijn voetpunt heen steekt, in kunstpixels: links, rechts, hoog en onder; `top` en `spring` = hoog en links in een sprong.
	func maten(standen := [["rust", 0], ["rust", 1], ["rust", 2], ["rust", 3], ["blijA", 0], ["blijA", 3], ["juichA", 0], ["juichA", 3], ["juichB", 0], ["juichB", 3]]) -> Dictionary:
		var m := {"l": 0.0, "r": 0.0, "hoog": 0.0, "top": 0.0, "onder": 0.0, "spring": 0.0}
		for h: Array in standen:
			var q := _plaat(h[0], h[1])
			if q == null: continue
			var hop: bool = h[0].begins_with("juich")
			if not hop:
				m["l"] = maxf(m["l"], -q.schuif.x)
				m["r"] = maxf(m["r"], q.schuif.x + q.maat().x)
				m["hoog"] = maxf(m["hoog"], -q.schuif.y)
				m["onder"] = maxf(m["onder"], q.schuif.y + q.maat().y)
			m["spring"] = maxf(m["spring"], -q.schuif.x)
			m["top"] = maxf(m["top"], -q.schuif.y + (HOP if hop else 0.0))
		m["b"] = m["l"] + m["r"]
		return m
	func zet(waar: Vector2, maat: float, glijd := false) -> void:
		if _schuif != null: _schuif.kill()
		if glijd and not Hoofd.rust and (position.distance_to(waar) > 2.0 or not is_equal_approx(scale.x, maat)):
			_schuif = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
			_schuif.tween_property(self, "position", waar.round(), 0.18)
			_schuif.tween_property(self, "scale", Vector2.ONE * maat, 0.18)
		else:
			position = waar.round()
			scale = Vector2.ONE * maat
		teken()
	func teken(houding := "rust") -> void:
		var q := _plaat(houding, kijkt)
		if q == null: return
		_beeld.texture = q.tex
		_beeld.offset = q.schuif
	func draai() -> void:
		kijkt = [3, 0, 1, 2][kijkt]                # 0 rechtsonder, 3 linksonder, 2 linksboven, 1 rechtsboven: rond
		teken()
	func blij() -> void:
		kijkt = 0 if kijkt in [0, 1] else 3
		_rij = [["juichA", 0.16], ["juichB", 0.16], ["juichA", 0.16], ["juichB", 0.16], ["blijA", 0.2], ["blijB", 0.2], ["blijA", 0.2]] if not Hoofd.rust else []
		teken()
	func vlak() -> Rect2: return Rect2(position + (_beeld.offset * scale), _beeld.texture.get_size() * scale)
	func _process(delta: float) -> void:
		if Hoofd.rust: return
		_t += delta
		if _rij.is_empty():
			if _t > 3.0: _t = 0.0; _rij = [["knipper", 0.13]]
			return
		teken(_rij[0][0])
		var hop: bool = str(_rij[0][0]).begins_with("juich")
		_beeld.position.y = -roundf(sin(minf(_t / _rij[0][1], 1.0) * PI) * HOP) if hop else 0.0
		if _t >= _rij[0][1]:
			_t = 0.0
			_rij.pop_front()
			if _rij.is_empty():
				_beeld.position.y = 0.0
				teken()

## Een vak in de kast, of een tab.
class _Vak extends Button:
	var plaat: Texture2D
	var leeg := false
	var tab := false
	var aan := false:
		set(w):
			aan = w
			queue_redraw()
	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for s: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
		button_down.connect(queue_redraw)
		button_up.connect(queue_redraw)
	func _draw() -> void:
		var vul := Stijl.GEEL if aan else (Stijl.PAPIER if not leeg else Color("e4cdb0"))
		if tab and not aan: vul = Color("f0dcc0")
		var in_ := button_pressed or is_pressed()
		PixelVak.maak(vul, Stijl.RAND if not leeg else Color("a98663"), Vector2.ZERO, 0 if leeg or in_ else 3, 3).draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
		if plaat == null: return
		var m := plaat.get_size() * PixelVak.PX
		var p := (((size - m) * 0.5) / PixelVak.PX).round() * PixelVak.PX + Vector2(0, PixelVak.PX if in_ else -PixelVak.PX)
		draw_texture_rect(plaat, Rect2(p, m), false, Color.WHITE if not leeg else Color("c4a582"))

## Een knoop om de kleur te kiezen.
class _Knoop extends Button:
	var kleur := Color.WHITE
	var aan := false
	func _init() -> void:
		focus_mode = Control.FOCUS_NONE
		for s: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
	func _draw() -> void:
		var p := PixelVak.PX * 2.0
		var r := 7.0 if not aan else 8.0
		var m := (size * 0.5 / p).floor()
		for y in range(-9, 10):
			for x in range(-9, 10):
				var a := Vector2(x, y).length()
				if a > r + 0.4: continue
				var k := kleur
				if a > r - 1.0: k = Stijl.RAND
				elif aan and a > r - 2.2: k = Color.WHITE
				elif x in [-2, 1] and y in [-2, 1]: k = kleur.darkened(0.45)
				elif y < -3: k = kleur.lightened(0.25)
				draw_rect(Rect2((m + Vector2(x, y)) * p, Vector2(p, p)), k)

## De kamer: behang, een houten vloer met een rond kleed, en de kast.
class _Kamer extends Control:
	var vloer := 250.0
	var boven := 0.0
	var balk := 54.0
	var top := 64.0
	var rij := 63.0
	var leeg := 9                       ## vanaf deze plank ligt er niets; daar staan een paar dozen
	var kleed := 150.0
	var kruk := Vector2(290, 200)
	var kast := Rect2()
	var planken := 3
	var modus := "alles"                ## of "kamer" (zonder kast) of "kast" (die alleen, op haar eigen bladzij)
	func _vlak(r: Rect2, k: Color) -> void:
		var p := PixelVak.PX
		draw_rect(Rect2((r.position / p).round() * p, (r.size / p).round() * p), k)
	func _draw() -> void:
		var p := PixelVak.PX
		if modus == "kast":
			Boek.teken_bladzij(self, Rect2(Vector2.ZERO, size))
			_teken_kast()
			Boek.vouw(self, Rect2(Vector2.ZERO, size))
			return
		_vlak(Rect2(Vector2.ZERO, size), Color("dcecf0"))
		for i in ceili(size.x / 32.0): _vlak(Rect2(i * 32.0, 0, 16, vloer), Color("d0e4ea"))
		for i in ceili(size.x / 32.0):
			for j in ceili(vloer / 48.0): _vlak(Rect2(i * 32.0 + 22.0, j * 48.0 + (12.0 if i % 2 == 0 else 36.0), 4, 4), Color("f3f8f6"))
		var ruim := modus == "kamer"
		var plint := vloer - (74.0 if not ruim else 150.0)
		_vlak(Rect2(0, plint, size.x, 12), Color("f7f1e4"))
		_vlak(Rect2(0, plint + 9.0, size.x, 3), Color("d8c8b4"))
		_vlak(Rect2(0, plint + 12.0, size.x, size.y), Color("e6c69a"))
		for i in (5 if not ruim else 11): _vlak(Rect2(0, plint + 24.0 + i * 16.0, size.x, p), Color("d3ae80"))
		if vloer - boven > 320.0: _raam(Vector2(26.0, boven + 26.0) if not ruim else Vector2(size.x - 140.0, 48.0))
		var m := Vector2(kleed, vloer - 27.0)
		for y in range(-12, 12):
			var b := roundf(56.0 * sqrt(maxf(0.0, 1.0 - pow(y / 12.6, 2.0))))
			if ruim:                                         # een groter kleed, onder een groter dier
				_vlak(Rect2(m.x - b * 2.6, m.y - 6.0 + y * 2.8, b * 5.2, 2.8 + p), Color("e59cae"))
				if absi(y) < 9: _vlak(Rect2(m.x - (b - 8.0) * 2.6, m.y - 6.0 + y * 2.8, (b - 8.0) * 5.2, 2.8 + p), Color("f8d3da"))
				continue
			_vlak(Rect2(m.x - b * 2.0, m.y + y * 2.0, b * 4.0, 2.0 + p), Color("e59cae"))
			if absi(y) < 9: _vlak(Rect2(m.x - (b - 9.0) * 2.0, m.y + y * 2.0, (b - 9.0) * 4.0, 2.0 + p), Color("f8d3da"))
		_kruk(kruk)
		if ruim: return
		_vlak(Rect2(0, vloer, size.x, balk), Color("fff7ec"))
		_vlak(Rect2(0, vloer, size.x, p), Color("6b5876"))
		_teken_kast()
	func _teken_kast() -> void:
		# de kast: een houten rand, een donkere binnenkant en de planken
		_vlak(Rect2(0, kast.position.y, size.x, size.y - kast.position.y), Color("b98a5e"))
		_vlak(Rect2(0, kast.position.y, size.x, 3), Color("6b5876"))
		_vlak(Rect2(kast.position.x + 4.0, kast.position.y + top, kast.size.x - 8.0, planken * rij), Color("97694a"))
		for i in planken: _vlak(Rect2(kast.position.x + 4.0, kast.position.y + top + (i + 1) * rij - 5.0, kast.size.x - 8.0, 5), Color("cf9f70"))
		for i in range(leeg, planken): _dozen(kast.position + Vector2(kast.size.x, top + (i + 1) * rij - 5.0), i)
	## Rustige dozen en een stapel doeken op een lege plank, in de tinten van de kast: `o` is rechtsonder.
	func _dozen(o: Vector2, i: int) -> void:
		var p := PixelVak.PX
		if i % 2 == 0:
			_vlak(Rect2(o.x - 92.0, o.y - 30.0, 64, 30), Color("83593f"))
			_vlak(Rect2(o.x - 92.0 + p, o.y - 30.0 + p, 64.0 - 2.0 * p, 30.0 - p), Color("b78560"))
			_vlak(Rect2(o.x - 96.0, o.y - 38.0, 72, 11), Color("83593f"))
			_vlak(Rect2(o.x - 96.0 + p, o.y - 38.0 + p, 72.0 - 2.0 * p, 11.0 - 2.0 * p), Color("c4946c"))
		else:
			for j in 3:
				_vlak(Rect2(o.x - 176.0 + j * 2.0, o.y - 10.0 * (j + 1), 70.0 - j * 4.0, 10), Color("83593f"))
				_vlak(Rect2(o.x - 176.0 + j * 2.0 + p, o.y - 10.0 * (j + 1) + p, 70.0 - j * 4.0 - 2.0 * p, 10.0 - p), [Color("ad8472"), Color("a99a78"), Color("9c8f8c")][j])
	## Een krukje met een kussen: hier zit wie wacht.
	func _kruk(o: Vector2) -> void:
		var p := PixelVak.PX
		for x: float in [-24.0, 18.0]:
			_vlak(Rect2(o.x + x, o.y + 4.0, 8, KRUK + 4.0), Color("7d5a44"))
			_vlak(Rect2(o.x + x + p, o.y + 4.0, 8.0 - 2.0 * p, KRUK + 4.0 - p), Color("c08c5c"))
		_vlak(Rect2(o.x - 34.0, o.y - 6.0, 68, 14), Color("7d5a44"))
		_vlak(Rect2(o.x - 34.0 + p, o.y - 6.0 + p, 68.0 - 2.0 * p, 14.0 - 2.0 * p), Color("d9a873"))
		_vlak(Rect2(o.x - 34.0, o.y - 10.0, 68, 9), Color("7f9fc4"))
		_vlak(Rect2(o.x - 34.0 + p, o.y - 10.0 + p, 68.0 - 2.0 * p, 9.0 - 2.0 * p), Color("b9d2ec"))
	## Een raam met het dal erin, als er boven de dieren plaats over is.
	func _raam(o: Vector2) -> void:
		var p := PixelVak.PX
		_vlak(Rect2(o - Vector2(6, 6), Vector2(108, 96)), Color("c8b49c"))
		_vlak(Rect2(o - Vector2(6.0 - p, 6.0 - p), Vector2(108.0 - 2.0 * p, 96.0 - 2.0 * p)), Color("fbf4e6"))
		_vlak(Rect2(o, Vector2(96, 84)), Color("bfe2f2"))
		for w: Rect2 in [Rect2(14, 14, 28, 8), Rect2(20, 9, 14, 6), Rect2(60, 26, 24, 7)]: _vlak(Rect2(o + w.position, w.size), Color("f4fbff"))
		for x in 24:
			var h := roundf(20.0 + sin(x * 0.24 + 0.6) * 9.0)
			_vlak(Rect2(o.x + x * 4.0, o.y + 84.0 - h - 12.0, 4, h + 12.0), Color("b4d6a4"))
			h = roundf(12.0 + sin(x * 0.31 + 3.4) * 7.0)
			_vlak(Rect2(o.x + x * 4.0, o.y + 84.0 - h, 4, h), Color("93c088"))
		_vlak(Rect2(o + Vector2(46, 0), Vector2(5, 84)), Color("fbf4e6"))
		_vlak(Rect2(o + Vector2(0, 40), Vector2(96, 5)), Color("fbf4e6"))
		_vlak(Rect2(o + Vector2(-12, 88), Vector2(120, 8)), Color("e8dac2"))
