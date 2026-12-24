# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het toneel onder het bord, 270 kunstpixels breed: links van wie het bord is, rechts wat er gebeurt. Per bord drie stukjes:
##   gebeurt()  er gebeurt wat er staat (de letter is weg)      word()  de letter staat er: het ding wordt het goede ding      grap()  en dan de grap
## `vlug` slaat alles over tot hoe het erbij hoort te staan: na herladen, en als het bord al gelezen is.

signal waait(kracht: float)            ## het bord zwaait mee

const Pop := preload("res://schermen/letterbord/pop.gd")
## Tot welke rij van de plek je kijkt (of van dit bord).
const ONDER := {"post": 344, "kermis": 336, "zolder": 344, "haven": 258, "vuurtoren": 306, "moestuin": 344, "holleboom": 336, "bakkerij": 344, "markt": 344, "markt_tafel": 344, "markt_zaal": 356, "molen": 344}
const PLAAT := {"flap": "hond@postbode", "olifant": "olifant", "schaap": "schaap", "roest": "vos@schipper", "dommel": "poes@dommel", "knol": "konijn@knol", "beer": "beer", "bol": "kangoeroe@bakker", "komma": "muis@komma",
	"leeuw": "leeuw", "dons": "gans@dons"}
## Hoeveel beeldjes een ding heeft, en hoe snel ze gaan (0 = het eerste blijft staan).
const DING := {"stok_voor": [2, 170], "stok_na": [2, 420], "klok_voor": [2, 0], "klok_na": [2, 620], "kast_voor": [2, 0], "kast_na": [2, 520], "broek_voor": [2, 520], "broek_na": [3, 190], "kaars_voor": [2, 170], "kaars_na": [2, 210],
	"slak_voor": [3, 0], "slak_na": [3, 0], "bank_voor": [2, 400], "bank_na": [2, 0], "druif_voor": [2, 460], "druif_na": [2, 0], "muis_voor": [1, 0], "muis_na": [1, 0], "zeep_voor": [3, 240], "zeep_na": [2, 420],
	"bril_voor": [1, 0], "bril_na": [2, 0], "boot_voor": [2, 420], "boot_na": [2, 560]}
const RECHTS := 184.0
const LINKS := 48.0

var bord := ""
var eigenaar: Pop
var ding: Pop
var komma: Pop                         ## zit op het bord; de vorm maakt hem
var vlug := false
var vloer := 200.0
var sterren: TekenVlak.Sterren         ## van de vorm: die zijn in eenheden
var _achter := Sprite2D.new()
var _waas := ColorRect.new()
var _wereld := Node2D.new()
var _donker := ColorRect.new()
var _bord := {}
var _hoog := 200.0
var _van := 0.0
var _breed := 270.0
var _schijnsel := Node2D.new()         ## warm licht om een vlam, op de donkere plek

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_achter.centered = false
	_achter.region_enabled = true
	_waas.color = Color(Stijl.ROOM, 0.3)
	_donker.color = Color("2e3563", 0.0)
	for r: ColorRect in [_waas, _donker]: r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wereld.y_sort_enabled = true
	_schijnsel.draw.connect(func() -> void: for r: int in [74, 54, 36]: _schijnsel.draw_texture(_licht(r), Vector2(-r, -r)))
	_schijnsel.hide()
	for n: Node in [_achter, _waas, _donker, _schijnsel, _wereld]: add_child(n)

static var _lichten := {}
static func _licht(r: int) -> Texture2D:
	if not _lichten.has(r): _lichten[r] = ImageTexture.create_from_image(TekenVlak._schijf(r, Color(1.0, 0.8, 0.45, 0.2)))
	return _lichten[r]

## `hoog` in kunstpixels. `van`, `breed`: het deel van de plek dat te zien is; in het boek houdt dat op bij de vouw.
func leg(hoog: float, van := 0.0, breed := 270.0) -> void:
	_hoog = hoog
	vloer = hoog - 14.0
	_wereld.position.y = vloer
	_schijnsel.position.y = vloer - 40.0
	for r: ColorRect in [_waas, _donker]:
		r.position.x = van
		r.size = Vector2(breed, hoog)
	_van = van
	_breed = breed
	_achter.position.x = van
	if bord == "" or _achter.texture == null: return
	var onder := minf(maxf(float(ONDER.get(bord, ONDER[_bord["plek"]])), hoog), _achter.texture.get_height())
	_achter.region_rect = Rect2(van, onder - hoog, breed, hoog)

func begin(id: String, b: Dictionary) -> void:
	bord = id
	_bord = b
	var nacht: bool = b.get("verhaal", false) and Verhaal.nu != null and Verhaal.nu.afl != null and Verhaal.nu.afl.tijd(b["plek"])["licht"] == "nacht"      # het bord aan de boot van Roest lees je midden in de nacht
	_achter.texture = Platen.beeld(b["plek"], "avond" if nacht else "achter")
	_waas.color = Color("8f9ae0", 0.16) if nacht else Color(Stijl.ROOM, 0.3)
	_donker.color.a = 0.0
	for n in _wereld.get_children(): n.queue_free()
	eigenaar = null
	ding = null
	_schijnsel.hide()
	leg(_hoog, _van, _breed)
	if b["wie"] != "" and b["wie"] != "komma": eigenaar = _dier(b["wie"], Vector2(118.0 if id == "stok" else LINKS, 0.0))

func _dier(wie: String, waar: Vector2, kant := 0) -> Pop: return _erin(Pop.dier(PLAAT[wie], waar, kant))
func _los(naam: String, n: int, waar: Vector2, ms := 300.0) -> Pop: return _erin(Pop.ding(range(n).map(func(i: int) -> String: return "%s#%d" % [naam, i]), waar, ms))
func _erin(p: Pop) -> Pop:
	_wereld.add_child(p)
	return p

## Zet het ding van dit bord neer; wat er stond is weg.
func _ding(wat: String, x := RECHTS) -> Pop:
	if ding != null: ding.queue_free()
	var naam := bord + "_" + wat
	ding = _los(naam if naam != "muis_na" else "muis_voor", DING[naam][0], Vector2(x, 0.0), DING[naam][1])
	return ding

## Wie op dit toneel iets zegt; null = niemand.
func wie(figuur: String) -> Pop: return komma if figuur == "komma" and komma.visible else eigenaar if figuur == _bord.get("wie", "") else null

# ------------------------------------------------------------------ bewegen

func wacht(s: float) -> void:
	if vlug: return
	if Hoofd.rust: await get_tree().process_frame
	else: await get_tree().create_timer(s).timeout

func gaat(n: Node, heen: Dictionary, s: float, soort := Tween.TRANS_QUAD, einde := Tween.EASE_OUT) -> void:
	if vlug or Hoofd.rust:
		for k: String in heen: n.set_indexed(k, heen[k])
		return
	var tw := n.create_tween().set_parallel()
	for k: String in heen: tw.tween_property(n, k, heen[k], s).set_trans(soort).set_ease(einde)
	await tw.finished

## Met een boog naar een andere plek.
func springt(n: Pop, naar: Vector2, hoog: float, s: float) -> void:
	var van := n.position
	if not vlug and not Hoofd.rust: await _loopt(n, func(t: float) -> void: n.position = van.lerp(naar, t) - Vector2(0.0, sin(t * PI) * hoog), s)
	n.position = naar

func _loopt(n: Node, f: Callable, s: float) -> void:
	if vlug or Hoofd.rust: f.call(1.0)
	else: await n.create_tween().tween_method(f, 0.0, 1.0, s).finished

func klinkt(naam: String, db := 0.0) -> void: if not vlug: Geluid.speel(naam, db)

## Druppels, kruimels of sterren op een plek van het toneel (0, 0 = links op de grond).
func spat(waar: Vector2, kleuren: Array, n := 14) -> void:
	if vlug or Hoofd.rust: return
	var m := (waar + Vector2(0, vloer)) * scale + position
	for i in n: sterren.spat(m + Vector2.from_angle(TAU * i / n) * 10.0, m, kleuren)

const GOUD: Array = [Color("ffffff"), Color("ffe88a"), Color("ffc21f"), Color("ff8fb0")]
const NAT: Array = [Color("e2f6f4"), Color("a4dae8"), Color("6eb2d2")]

## Een wolkje, en als het optrekt staat er iets anders.
func _poef(waar: Vector2, dan: Callable) -> void:
	klinkt("poef")
	var w := _los("wolk", 3, waar + Vector2(0, 1), 0.0)
	w.scale = Vector2(1.3, 1.3)
	await wacht(0.09)
	w.beelden = ["wolk#1"]
	await wacht(0.09)
	dan.call()
	spat(waar + Vector2(0, -30), GOUD, 20)
	await wacht(0.14)
	w.beelden = ["wolk#2"]
	await wacht(0.13)
	w.queue_free()

## Het staat er ineens, en veert na.
func _plop(p: Pop, geluid := "plop") -> void:
	klinkt(geluid)
	p.scale = Vector2(0.3, 0.3) if not vlug and not Hoofd.rust else Vector2.ONE
	await gaat(p, {"scale": Vector2.ONE}, 0.45, Tween.TRANS_ELASTIC)

## Even ingedeukt, alsof het landt.
func _deuk(p: Pop, diep := 0.25) -> void:
	await gaat(p, {"scale": Vector2(1.0 + diep, 1.0 - diep)}, 0.07)
	await gaat(p, {"scale": Vector2.ONE}, 0.4, Tween.TRANS_ELASTIC)

# ------------------------------------------------------------------ 1. er gebeurt wat er staat

func gebeurt() -> void:
	if eigenaar != null: eigenaar.doe("schrik", 1.6)
	match bord:
		"stok":                        # een sok zo groot als een tent valt over Flap heen
			_ding("voor", 118.0).position = Vector2(118.0, -330.0)
			eigenaar.doe("kijk", 1.0)
			klinkt("schuiffluit_neer")
			await gaat(ding, {"position": Vector2(118.0, 0.0)}, 0.6, Tween.TRANS_QUAD, Tween.EASE_IN)
			klinkt("plof")
			waait.emit(0.03)
			eigenaar.hide()
			await _deuk(ding, 0.3)
			klinkt("woef", -8.0)
		"klok":
			await _plop(_ding("voor"))
			for i in 3:
				await wacht(0.28)
				ding.beelden = ["klok_voor#1"]
				klinkt("bonk")
				waait.emit(0.012)
				spat(Vector2(RECHTS + 8.0, -44.0), GOUD, 7)
				await wacht(0.2)
				ding.beelden = ["klok_voor#0"]
			ding.beelden = ["klok_voor#0", "klok_voor#0", "klok_voor#0", "klok_voor#1"]      # en hij gaat door, zonder geluid
			ding.ms = 260.0
		"kast":
			await _plop(_ding("voor"), "miauw")
			await wacht(0.5)
			ding.beelden = ["kast_voor#1"]
			klinkt("boer")
			var draad := _los("draad", 1, ding.position + Vector2(0, -34), 0.0)
			_deuk(ding, 0.12)
			await springt(draad, Vector2(118.0, -1.0), 30.0, 0.7)
			ding.beelden = ["kast_voor#0"]
		"broek":
			await _plop(_ding("voor"))
			for i in 4:
				var l := _los("letter", 3, ding.position + Vector2([-18, 9, -6, 21][i], -14.0), 0.0)
				l.beelden = ["letter#%d" % (i % 3)]
				await gaat(l, {"position": l.position + Vector2(0, 15)}, 0.24, Tween.TRANS_QUAD, Tween.EASE_IN)
				klinkt("druppel")
				l.queue_free()
			await wacht(0.3)
		"kaars":                       # Komma springt van het bord en blaast
			await _plop(_ding("voor"))
			var thuis := komma.get_parent()
			var zit := komma.position
			var groot := komma.scale
			if not vlug:
				komma.reparent(_wereld)
				komma.kijkt = 0
				komma.scale = Vector2.ONE
				klinkt("piepmuis")
				await springt(komma, Vector2(126.0, 0.0), 14.0, 0.5)
				for i in 3:
					komma.doe("juich", 0.3)
					klinkt("windvlaag", -8.0)
					await gaat(ding, {"skew": 0.12}, 0.14)
					await gaat(ding, {"skew": 0.0}, 0.3, Tween.TRANS_ELASTIC)
				komma.reparent(thuis)
				komma.scale = groot
				await springt(komma, zit, 20.0, 0.4)
				komma.kijkt = 3
		"slak":
			await _plop(_ding("voor"))
			await wacht(0.2)
			klinkt("deur")
			ding.beelden = ["slak_voor#1", "slak_voor#2"]
			ding.ms = 240.0
			await wacht(1.3)
		"bank":                        # Brom gaat zitten, en zit vast
			_los("bankvoor", 1, Vector2(RECHTS, 0.0), 0.0).z_index = 2
			await _plop(_ding("voor"))
			await springt(eigenaar, Vector2(RECHTS, -13.0), 60.0, 0.55)
			eigenaar.z_index = 1
			_los("poten", 1, Vector2(RECHTS, 0.0), 0.0).z_index = 3
			klinkt("plons")
			spat(Vector2(RECHTS, -30.0), NAT, 24)
			waait.emit(0.02)
			eigenaar.doe("schrik", 1.4)
			eigenaar.houding = "sip"
			await wacht(1.0)
		"druif":
			await _plop(_ding("voor"))
			for i in 3:
				klinkt("tjilp", -4.0)
				await _deuk(ding, 0.05)
		"muis":                        # Komma zakt in de tas, en komt eruit als mus
			await _plop(_ding("voor", RECHTS - 20.0))
			await _in_tas()
			await _poef(ding.position + Vector2(0, -14), _mus)
			for i in 3:
				klinkt("tjilp")
				await springt(eigenaar, eigenaar.position, 16.0, 0.36)
		"zeep":
			await _plop(_ding("voor"))
			klinkt("golf")
			spat(Vector2(RECHTS + 34.0, -46.0), NAT, 16)
			waait.emit(0.02)
			await wacht(0.6)
			klinkt("plonsje")
			await wacht(0.6)
		_:
			await _plop(_ding("voor"))
			await wacht(0.8)

## Komma verhuist van het bord naar de tas: voor dit bord is hij zelf de eigenaar.
func _in_tas() -> void:
	klinkt("zwiep")
	komma.hide()
	eigenaar = _dier("komma", ding.position + Vector2(0, -20))
	ding.z_index = 1
	await _deuk(ding, 0.15)

func _mus() -> void:
	var v := Pop.ding(["vleugel#0", "vleugel#1"], Vector2(3, 6), 130.0)
	v.show_behind_parent = true
	eigenaar.add_child(v)
	eigenaar.add_child(Pop.ding(["snavel#0"], Vector2(5, -12), 0.0))

# ------------------------------------------------------------------ 2. de letter staat er

func word() -> void:
	var midden := ding.position if ding != null else Vector2(RECHTS, 0.0)
	match bord:
		"stok": await _poef(midden, func() -> void:
			_ding("na")
			eigenaar.show()
			eigenaar.doe("juich", 1.4))
		"kast":                        # de kat springt eerst weg
			klinkt("miauw")
			await springt(ding, Vector2(330.0, 0.0), 60.0, 0.6)
			await _poef(Vector2(RECHTS, 0.0), _ding.bind("na"))
		"bank": await _poef(midden, func() -> void:
			for n: Pop in _wereld.get_children(): if n.z_index > 1: n.queue_free()
			eigenaar.z_index = 0
			_ding("na")
			eigenaar.position = Vector2(78.0, 1.0)
			eigenaar.houding = "rust")
		"muis":
			if komma.visible: await _in_tas()                      # na herladen
			await _poef(midden + Vector2(0, -14), func() -> void:
				for n in eigenaar.get_children(): n.queue_free()
				eigenaar.doe("juich", 1.2))
			for i in 4: _dwarrel(eigenaar.position + Vector2(-24 + i * 16, -30), 1.4 + 0.2 * i)
		_: await _poef(midden, _ding.bind("na"))
	if bord != "muis": await _deuk(ding, 0.12)

## Een veertje zeilt naar beneden.
func _dwarrel(van: Vector2, s: float) -> void:
	if vlug or Hoofd.rust: return
	var v := _los("veer", 1, van, 0.0)
	await _loopt(v, func(t: float) -> void:
		v.position = Vector2(van.x + sin(t * 9.0) * 12.0, lerpf(van.y, 0.0, t))
		v.rotation = cos(t * 9.0) * 0.5, s)
	await gaat(v, {"modulate:a": 0.0}, 0.4)
	v.queue_free()

# ------------------------------------------------------------------ 3. de grap

func grap() -> void:
	match bord:
		"stok":                        # drie rondjes om zijn stok
			var m := Vector2(RECHTS - 8.0, -6.0)
			await springt(eigenaar, m + Vector2(-58.0, 0.0), 8.0, 0.25)
			eigenaar.houding = "loop"
			for i in 3: Geluid.get_tree().create_timer(0.15 + i * 0.75).timeout.connect(klinkt.bind("woef", -4.0))
			var f := eigenaar
			await _loopt(f, func(t: float) -> void:
				var a := PI + t * TAU * 3.0
				f.position = m + Vector2(cos(a) * 58.0, -sin(a) * 9.0)
				f.kijkt = [2, 3, 0, 1][int(fposmod(a, TAU) / (PI * 0.5))], 2.4)
			f.position = Vector2(LINKS + 28.0, 2.0)
			f.kijkt = 0
			f.houding = "rust"
			f.doe("juich", 1.5)
		"klok":                        # hij slaat zo zacht dat er alleen een veertje valt
			eigenaar.doe("juich", 2.4)
			_dwarrel(ding.position + Vector2(-14.0, -84.0), 2.2)
			for i in 3:
				klinkt("tinkel", -14.0)
				await wacht(0.62)
			await wacht(0.5)
		"kast":
			for i in 3:
				klinkt("knars" if i == 1 else "krak", -8.0)
				await _deuk(ding, 0.06)
			var bol := _los("wolk", 1, ding.position + Vector2(-12.0, 1.0), 0.0)      # er rolt nog een pluk uit
			bol.scale = Vector2(0.45, 0.45)
			klinkt("plop")
			await springt(bol, Vector2(92.0, 8.0), 16.0, 0.7)
			eigenaar.doe("wijs", 1.2)
		"broek":
			klinkt("windvlaag")
			eigenaar.doe("juich", 2.6)
			for i in 3:
				waait.emit(0.045)
				klinkt("vlag", -4.0)
				await gaat(ding, {"scale": Vector2(1.12, 1.04)}, 0.35)
				await gaat(ding, {"scale": Vector2.ONE}, 0.35)
		"kaars":                       # het wordt avond, en Soes valt in het lichtje in slaap
			_schijnsel.position.x = ding.position.x
			_schijnsel.modulate.a = 0.0
			_schijnsel.show()
			gaat(_schijnsel, {"modulate:a": 1.0}, 0.8)
			gaat(_donker, {"color:a": 0.62}, 0.8)
			await wacht(0.9)
			klinkt("gaap")
			await wacht(0.7)
			eigenaar.houding = "slaapt"
			klinkt("snurk", -4.0)
			await wacht(1.0)
		"slak":
			for stap: Array in [[1, "piep", 0.7], [2, "plop", 1.0], [1, "", 0.25], [0, "deur_dicht", 0.5]]:
				ding.beelden = ["slak_na#%d" % stap[0]]
				if stap[1] != "": klinkt(stap[1], -5.0)
				_deuk(ding, 0.06)
				if stap[0] == 2: eigenaar.doe("wijs", 1.3)
				await wacht(stap[2])
		"bank":                        # Brom ligt er meteen op, en de bank buigt door
			eigenaar.z_index = 1
			await springt(eigenaar, Vector2(RECHTS - 6.0, -30.0), 34.0, 0.6)
			ding.beelden = ["bank_na#1"]
			eigenaar.position.y += 5.0
			eigenaar.houding = "slaapt"
			klinkt("krak")
			waait.emit(0.015)
			await _deuk(ding, 0.1)
			klinkt("snurk")
			await wacht(1.0)
		"druif":                       # de duif komt deftig langs, en neemt de druif mee
			var d := _los("duifleeg", 2, Vector2(-30.0, 9.0), 170.0)
			await gaat(d, {"position": Vector2(RECHTS - 34.0, 9.0)}, 1.3, Tween.TRANS_LINEAR)
			await springt(d, Vector2(RECHTS - 26.0, 9.0), 26.0, 0.3)
			klinkt("hap")
			ding.beelden = ["druif_na#1"]
			d.beelden = ["duif#0", "duif#1"]
			eigenaar.doe("schrik", 1.0)
			eigenaar.houding = "sip"
			_weg_ermee(d)
			await wacht(1.0)
		"muis":                        # hij telt zijn poten na
			for i in 4:
				klinkt("tik")
				eigenaar.doe("wijs" if i % 2 else "kijk", 0.4)
				await springt(eigenaar, eigenaar.position, 6.0, 0.34)
			eigenaar.doe("juich", 1.2)
		"zeep":
			eigenaar.doe("juich", 2.6)
			for i in 9:
				var vis := i == 4
				var b := _los("belvis" if vis else "bel", 2 if vis else 1, ding.position + Vector2([-24, 10, -8, 26, 0, 18, -16, 6, -28][i], -30.0), 260.0)
				b.z_index = 1
				klinkt("bubbel", -6.0)
				if vis: gaat(b, {"position": Vector2(122.0, -34.0)}, 2.2, Tween.TRANS_SINE, Tween.EASE_IN_OUT)      # die blijft hangen: daar gaat het zo over
				else: _zweef(b, [150, 190, 120, 170, 0, 200, 140, 180, 130][i], 1.8)
				await wacht(0.24)
			await wacht(0.5)
		"bril":
			for x: float in [150.0, 122.0, 98.0]:
				ding.beelden = ["bril_na#0"]
				klinkt("boing", -6.0)
				await springt(ding, Vector2(x, 0.0), 24.0, 0.42)
				ding.beelden = ["bril_na#1"]
				await wacht(0.1)
			ding.beelden = ["bril_na#0"]
			eigenaar.doe("juich", 1.6)
			await wacht(0.8)
		"boot":
			klinkt("scheepshoorn", -10.0)                                # hij vaart op zijn karretje over de keien, en hobbelt
			for i in 2:
				klinkt("krak", -10.0)
				await gaat(ding, {"rotation": 0.07, "position": Vector2(RECHTS - 24.0 - i * 26.0, -4.0)}, 0.5, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
				await gaat(ding, {"rotation": -0.05, "position": Vector2(RECHTS - 36.0 - i * 26.0, 0.0)}, 0.5, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
			await gaat(ding, {"rotation": 0.0}, 0.3)

func _weg_ermee(d: Pop) -> void:
	await gaat(d, {"position": Vector2(330.0, 9.0)}, 2.6, Tween.TRANS_LINEAR)
	d.queue_free()

func _zweef(b: Pop, hoog: float, s: float) -> void:
	var van := b.position
	await _loopt(b, func(t: float) -> void: b.position = van + Vector2(sin(t * 7.0 + van.x) * 7.0, -hoog * t), s)
	spat(b.position + Vector2(0, -8), NAT, 6)
	b.queue_free()

# ------------------------------------------------------------------ aan het eind, en een tik

## Alle goede dingen van deze ronde naast elkaar, en Komma danst op het bord.
func feest(ids: Array) -> void:
	for n in _wereld.get_children(): n.queue_free()
	eigenaar = null
	ding = null
	_donker.color.a = 0.0
	_schijnsel.hide()
	komma.show()
	for i in ids.size():
		var naam: String = ids[i] + "_na"
		var d := _los(naam if naam != "muis_na" else "muis_voor", 1 if DING[naam][1] == 0 else DING[naam][0], Vector2(_van + _breed * (i + 0.5) / ids.size(), -4.0 if i % 2 == 0 else 2.0), maxf(DING[naam][1], 1.0))
		d.name = "feest%d" % i
		await _plop(d)
		d.scale = Vector2.ONE * minf(1.0, _breed / 100.0 / ids.size() * 0.95)

## Wie er getikt wordt doet iets terug. Punt in de maat van het toneel. true = het was raak.
func tik(waar: Vector2) -> bool:
	waar.y -= vloer
	for n in _wereld.get_children():
		var p := n as Pop
		if p == null or not p.visible or p.is_queued_for_deletion() or not p.vak().grow(4.0).has_point(waar): continue
		if p.plaat != "":
			Geluid.dier(_bord["wie"], "lacht", 2)
			p.doe("juich", 0.8)
			springt(p, Vector2(p.position.x, p.position.y), 8.0, 0.3)
		else:
			klinkt("boing", -6.0)
			_deuk(p, 0.16)
		return true
	return false
