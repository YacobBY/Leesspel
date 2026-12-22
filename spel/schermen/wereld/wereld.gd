# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Een plek uit spel/plekken/<id>/: rondlopen, dingen aantikken, spullen oppakken, naar een andere plek.
##
##   var w := await Hoofd.nu.ga("wereld", {
##       "plek": "vijver", "van": "markt",             # van: uit welke plek je komt; dan loop je daar binnen. Anders "staplek": "speler"
##       "speler": "hond@speler", "maatje": "muis",    # platen uit beeld/dieren; "" = niet in beeld. Zonder deze sleutels: hond en muis
##       "dieren": [{"id": "bol", "plaat": "kangoeroe@bakker", "staplek": "gast", "houding": "", "wacht": true}],
##       "voorwerpen": [{"id": "gieter", "plaat": "gieter", "verstop": "bank"}],      # verstop weg = een plek naar keuze
##       "toestanden": {"vlag": {"beeld": "vlag#slap", "lus": false}},                # hoe een ding er nu bij staat
##       "tikbaar": ["modder"],                        # dingen van het verhaal: daar loop je eerst naartoe
##       "ongelezen": ["bord"],                        # borden die nog niet gelezen zijn: die glinsteren af en toe
##       "namen": {"modder": "de modder"},             # naamkaartje dat bij een tik even boven het ding staat
##       "dicht": ["ladder"], "avond": false,          # uitgangen waar je blijft staan (een plek die er niet is, is vanzelf dicht)
##       "jaargetijde": "herfst", "weer": "buien", "leven": true})      # klein leven en weer: zie leven.gd en weer.gd; "leven": false = geen
##
## Een tik: op een klikgrapje -> meteen `getikt(id)` en het grapje; op een ding van het verhaal -> erheen lopen, dan `getikt(id)` (en
## zijn grapje, als het er een heeft); op een dier -> erheen, dan `dier_getikt(id)`; op een voorwerp -> erheen, het vliegt naar de tas
## (Staat.pak), dan `gepakt(id)`; op een uitgang -> erheen, dan `uitgang(id)`; op de grond -> lopen. Al het andere dat los staat (een boom,
## een ton, een wegwijzer) beweegt even: niets in beeld is dood.
## Na `kies_voorwerp("koek")` geeft de volgende tik op een dier of ding `gebruikt("koek", "dier:bol")` in plaats van die signalen.
## Een nieuwe tik gaat altijd voor. Dezelfde tik nog eens onderweg: je bent er meteen.
## Klikgrapjes: elke derde tik speelt `derde` in plaats van `doet`, als het grapje dat heeft. Is die aan de beurt, dan wiebelt het ding
## af en toe: er zit nog iets in. De wereld telt door zolang het spel openstaat, ook als het kind even weg is geweest.
## Luistert niemand naar `uitgang`, dan gaat de wereld zelf naar die plek, als die er is.
## Een Control in de groep "tas_doel" is waar de spullen heen vliegen. Knoppen en panelen over de wereld heen: `hang_op(paneel)`.
##
## Het toneel is 270 kunstpixels breed en 360 hoog en vult de breedte. `onder()` is de vrije ruimte daaronder.

signal getikt(ding_id: String)
signal grapje_klaar(ding_id: String)
signal uitgang(id: String)
signal aangekomen(staplek: String)
signal dier_getikt(id: String)          ## ook "speler" en "maatje"
signal gepakt(id: String)
signal gebruikt(voorwerp: String, doel: String)

const Dier := preload("res://schermen/wereld/dier.gd")
const Vloer := preload("res://schermen/wereld/vloer.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")

const VOOR := Dier.VOOR            ## z_index van voor.png
const BREED := 270.0
const HOOG := 360.0
const TIK := 34.0                  ## kleinste tikvlak in kunstpixels: 45 css-pixels op 360 breed
const RUIM := 9.0                  ## kunstpixels: zo ver naast iets kleins telt nog als raak, als er verder niets ligt
const LOKT := [3.0, 5.5]           ## s tussen twee wiebels van een ding met een verrassing
const LOKT_KEER := 4               ## en daarna is het stil tot de volgende tik
const LEES_MIJ := [5.0, 7.5]       ## s tussen twee schitteringen van een bord dat nog niet gelezen is
const RAND := 30.0                 ## kunstpixels: zo ver van de rand van het beeld blijft een dier staan, anders is het half weg
const DICHT := 0.07                ## wie een plek zoekt, neemt er een waar hoogstens dit deel van een dier achter een ding staat
const DICHT_MAG := 0.17            ## wie ergens al staat of heen wil, zoekt pas iets anders als er zoveel van hem weg is
const NAAST := 34.0                ## kunstpixels: zo ver opzij staat het maatje minstens van je eigen dier, anders staat het ervoor of erachter
const SCHIK := 0.35                ## s nadat iedereen stilstaat kijkt de wereld of je dier en het maatje goed te zien zijn
## Wat er gebeurt als je iets aantikt dat alleen maar mooi is: [geluid, deeltjes, wiebelt]. Op het begin van de naam van zijn plaat.
const LOS := {
	"loofboom": ["ritsel", "blad", true], "struik": ["ritsel", "blad", true], "riet": ["ritsel", "blad", true], "lavendel": ["ritsel", "blad", true],
	"bloempol": ["ritsel", "blad", true], "varen": ["ritsel", "blad", true], "hei": ["ritsel", "blad", true], "bonentent": ["ritsel", "blad", true],
	"wilg": ["ritsel", "blad", false], "eikelmand": ["ritsel", "blad", true], "paddo": ["plop", "ster", true], "boei": ["plonsje", "druppel", true],
	"lantaarn": ["tinkel", "ster", true], "lampje": ["tinkel", "ster", true], "loketlamp": ["tinkel", "ster", true], "lens": ["tinkel", "ster", false],
	"helm": ["tring", "ster", true], "zak": ["poef", "stof", true], "meelzakken": ["poef", "stof", true], "suiker": ["poef", "stof", true],
	"kei": ["steen", "stof", true], "stapelmuur": ["steen", "stof", false], "zuil": ["steen", "stof", false], "wegwijzer": ["klop", "stof", true],
	"pijlbord": ["klop", "stof", true], "viskrat": ["plonsje", "druppel", true], "nethoop": ["touw", "druppel", true], "tros": ["touw", "stof", true],
	"vlinder": ["", "ster", true], "koolwit": ["", "ster", true], "libel": ["", "ster", true], "bij": ["bij", "ster", true], "vliegers": ["vlag", "", true],
}
const LOS_NIET: Array[String] = ["loopplank", "vliering", "balk", "rimpel", "glans"]      ## daar loop je op, of het is water
const LANG := 0.45                 ## s: zo lang op een lege plek drukken en alles wat iets doet glinstert even
const SLEEP := 10.0                ## eenheden: verder schuiven met je vinger is slepen
const BUITEN := 48.0               ## kunstpixels die een dier voorbij de uitgang doorloopt
const STAP_MS := 270               ## hoogstens zo vaak een voetstap; vaker klinkt als getik

static var _keren := {}            ## "<plek>/<grapje>" -> hoe vaak het al speelde
static var _pijl_kas := {}         ## richting -> Texture2D
static var _alle := {}             ## alle plekken die er zijn; index.json lezen kost tijd

var plek := {}
var avond := false
var gegevens := {}

var _raam := Control.new()         ## snijdt af wat buiten de plaat steekt
var _toneel := Node2D.new()
var _over := Control.new()         ## ballonnen en vliegende spullen
var _fond := ColorRect.new()       ## papier; onder het toneel komt ui/paneel.gd eroverheen
var _lijst := ColorRect.new()      ## een streep onder het toneel
var _schuif := {}                  ## links/rechts -> TextureRect: er is meer te zien
var _achter: Sprite2D
var _voor: Sprite2D
var _deel := Deeltjes.new()
var _vloer: Vloer
var _dingen := {}                  ## id -> {g, s: Sprite2D, px, schuif, bezig, lus: [namen], ms}
var _dieren := {}                  ## id -> Dier
var _ligt := {}                    ## id -> {plaat, s, schaduw, px, t}
var _vlucht := {}                  ## id -> true: onderweg naar de tas
var _pijlen := {}                  ## uitgang-id -> Sprite2D
var _materiaal: ShaderMaterial      ## het avondlicht; null overdag
var _materiaal_dier: ShaderMaterial              ## hetzelfde, maar minder donker: dieren en wat er ligt moet je goed zien
var _materiaal_ding: ShaderMaterial              ## hetzelfde, maar lampen en ramen blijven helder
var _materialen: Array[ShaderMaterial] = []      ## dat, en dat van elk ding met een eigen avondplaat
var _lees_mij := {}                ## bord dat nog niet gelezen is -> s tot het weer schittert
var _bezoek := ""                  ## een dier dat hier niet staat maar wel praat (Tjilp onder zijn boom): het komt er even bij
var _lokt := {}                    ## grapje -> [s tot de volgende wiebel, hoeveel er nog komen]
var _vlug := true                   ## we komen net binnen: reken grof
var _stap_ms := 0
var _dekt := {}                    ## vel -> BitMap: waar het niet doorzichtig is
var _vooruit := ""                  ## de plek waar we naartoe lopen: die wordt onderweg vast geladen
var _wind := 0.0
var _wind_over := 0.0
var _tijd := 0.0
var _f := 1.0                      ## eenheden per kunstpixel
var _cam := 0.0                    ## linkerkant van het beeld in kunstpixels, bij een brede plek
var _cam_doel := 0.0
var _opdracht := 0                 ## elke tik krijgt een nummer; wie wacht en een ander nummer ziet, houdt op
var _bezig := ""
var _vrij := Vector2.INF           ## hier gebeurt iets waar we naar kijken: daar gaat het maatje niet voor staan
var _stil := -1.0                  ## s sinds de laatste stap; -1 = er is na de laatste stap al gekeken of iedereen goed staat
var _speelt := {}                  ## grapjes die nu lopen
var _druk := {}                    ## de vinger: {p, doel, t, cam, wat: "" tik | sleep | toon}
var _ballon: Ballon
var _in_hand := ""
var _spreker := ""                 ## het dier dat boven een blad uit moet komen
var _til := 0.0                    ## eenheden die het toneel daarvoor omhoog is
var _leven: Leven                  ## kleine beestjes en het weer (leven.gd); null = niet hier

# ------------------------------------------------------------------ opbouwen

func begin(g: Dictionary) -> void:
	gegevens = g
	var id := str(g.get("plek", Staat.plek))
	plek = Platen.plek(id)
	if plek.is_empty():
		push_error("wereld: plek '%s' bestaat niet" % id)
		return
	Staat.plek = id
	_vloer = Vloer.new(plek)
	for c: Control in [_fond, _raam, _lijst, _over]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fond.color = Stijl.PAPIER
	_lijst.color = Stijl.RAND
	_over.z_index = VOOR + 60                            # boven de dingen; die hebben zelf een hoge z_index
	_raam.clip_contents = true
	_raam.add_child(_toneel)
	_achter = _plaat(0)
	_voor = _plaat(VOOR)
	for d: Dictionary in plek.get("dingen", []):
		var s := Sprite2D.new()
		s.centered = false
		s.z_index = 0 if d.get("ver", false) else Dier.laag(Platen.diepte(d["x"], d["z"], d.get("d", 0)))
		_toneel.add_child(s)
		_dingen[d["id"]] = {"g": d, "s": s, "px": Platen.op_plek(plek, d["x"], d["z"], d["y"]), "schuif": Vector2.ZERO, "bezig": false,
			"lus": d["beeld"] if d.get("lus", false) else [d["plaat"]], "ms": maxf(30.0, d.get("ms", 200))}
		s.position = _dingen[d["id"]]["px"]
	_deel.z_index = VOOR + 6
	_toneel.add_child(_deel)
	for u: Dictionary in plek.get("uitgangen", []): _zet_pijl(u)
	var toestanden: Dictionary = g.get("toestanden", {})
	for t: String in toestanden: zet_beeld(t, str(toestanden[t].get("beeld", "")), bool(toestanden[t].get("lus", false)))
	zet_avond(bool(g.get("avond", false)))
	for d: Dictionary in g.get("dieren", []): zet_dier(d)
	for v: Dictionary in g.get("voorwerpen", []): leg_neer(v)
	for gr: Dictionary in plek.get("grapjes", []): _lok(gr)
	resized.connect(_leg)
	_leg()                                               # eerst de maat, dan pas kan de camera iemand opzoeken
	_kom_binnen(str(g.get("van", "")), str(g.get("staplek", "speler")))
	Platen.vergeet_dieren(_dieren.values().map(func(n: Node2D) -> String: return n.plaat))
	_vlug = false
	_cam = _cam_doel
	_zet_camera()
	Geluid.sfeer(str(plek.get("geluid", "")))
	_leven = Leven.leg(self)
	if not Hoofd.rust and Verhaal.nu == null: _naambord()       # in een verhaal zegt het onderpaneel al waar je bent

func _exit_tree() -> void:
	for id: String in _vlucht: Staat.pak(id)            # weg terwijl het nog vloog: het zit wel in de tas
	_vlucht.clear()
	# een andere plek: het beeld van deze mag uit het geheugen
	if not plek.is_empty() and Staat.plek != plek["id"] and FileAccess.file_exists("res://plekken/%s/plek.json" % plek["id"]): Platen.vergeet(plek["id"])
	if _vooruit != "" and Staat.plek != _vooruit: Platen.vergeet(_vooruit)
	# de volgende plek heeft haar eigen sfeer dan al aangezet
	if Hoofd.nu == null or Hoofd.nu.scherm == self or Hoofd.nu.scherm == null or Hoofd.nu.scherm.get_script() != get_script(): Geluid.sfeer("")

func _plaat(z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.z_index = z
	_toneel.add_child(s)
	return s

## Dag of avond; kan ook midden in een verhaal.
func zet_avond(ja: bool) -> void:
	var donker := Platen.beeld(plek["id"], "avond") if ja else null
	avond = donker != null
	_achter.texture = donker if avond else Platen.beeld(plek["id"])
	_voor.texture = Platen.beeld(plek["id"], "voor")
	_materiaal = Avondlicht.materiaal(plek) if avond else null
	_materialen.clear()
	_materiaal_ding = Avondlicht.materiaal(plek, true) if avond else null
	_materiaal_dier = Avondlicht.materiaal(plek, false, 0.5) if avond else null
	if avond: _materialen.append_array([_materiaal, _materiaal_ding, _materiaal_dier])
	_voor.material = _materiaal
	for id: String in _dingen: _dingen[id]["licht"] = _licht_van(_dingen[id]["g"])
	_zet_licht()
	for id: String in _dingen: _beeld_nu(_dingen[id], true)
	for id: String in _dieren: _dieren[id].zet_materiaal(_materiaal_dier)
	for id: String in _ligt: _ligt[id]["s"].material = _materiaal_dier

## Het avondlicht van een ding. Geeft het zelf licht (zijn avondplaat is zijn gewone eerste beeldje), dan blijft elk beeldje helder: null.
func _licht_van(g: Dictionary) -> ShaderMaterial:
	if not avond or not g.has("avond"): return _materiaal_ding
	if g["avond"] == g["beeld"][0]: return null
	var alle := Platen._atlas("res://plekken/%s/dingen" % plek["id"])
	if not alle.has(g["avond"]) or not alle.has(g["beeld"][0]): return _materiaal_ding
	var m := Avondlicht.met_plaat(_materiaal_ding, Platen.ding(plek["id"], g["beeld"][0]), Platen.ding(plek["id"], g["avond"]))
	_materialen.append(m)
	return m

func _zet_licht() -> void:
	for m in _materialen: Avondlicht.zet_neer(m, _toneel.get_global_transform())

func _leg() -> void:
	if plek.is_empty(): return
	_f = size.x / BREED
	if HOOG * _f > size.y:                 # een scherm op zijn kant: hele stappen, en meer van een brede plek te zien
		var s := maxf(0.01, get_viewport().get_screen_transform().x.x)
		_f = maxf(1.0, floorf(size.y * s / HOOG)) / s
	var breed := minf(plek["maat"][0], size.x / _f)
	_raam.size = Vector2(breed, HOOG) * _f
	_raam.position = Vector2(roundf((size.x - _raam.size.x) * 0.5), 0.0)
	_toneel.scale = Vector2(_f, _f)
	_cam_doel = _klem(_cam_doel)
	_cam = _klem(_cam)
	for k: String in ["links", "rechts"]:
		if not _schuif.has(k):
			var t := TextureRect.new()
			t.texture = _maak_haak(k == "links")
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_over.add_child(t)
			_schuif[k] = t
		var h: TextureRect = _schuif[k]
		h.size = h.texture.get_size() * _f
		h.position = _raam.position + Vector2(5.0 * _f if k == "links" else _raam.size.x - h.size.x - 5.0 * _f, HOOG * 0.40 * _f)
	_zet_camera()

func _zicht() -> float:
	return _raam.size.x / _f

func _klem(x: float) -> float:
	return clampf(x, 0.0, maxf(0.0, plek["maat"][0] - _zicht()))

func _zet_camera() -> void:
	var s := maxf(0.01, get_viewport().get_screen_transform().x.x)
	var x := -roundf(_cam * _f * s) / s
	_toneel.position = Vector2(x, 0.0)
	_raam.position.y = -roundf(_til * s) / s
	_lijst.position = Vector2(0.0, _raam.position.y + HOOG * _f)
	_lijst.size = Vector2(size.x, 2.0 * _f)
	_zet_licht()
	if _schuif.has("links"):
		_schuif["links"].visible = _cam > 6.0
		_schuif["rechts"].visible = _cam < plek["maat"][0] - _zicht() - 6.0

func _kijk_camera(px: float) -> void:
	_cam_doel = _klem(px - _zicht() * 0.5)

## De vrije ruimte onder het toneel, tot aan de veegbalk.
func onder() -> Rect2:
	var y := HOOG * _f
	return Rect2(0.0, y, size.x, maxf(0.0, veilig().end.y - y))

## Iets over de wereld heen leggen (knoppen, het onderpaneel). Een gewoon kind zou achter de dingen verdwijnen.
func hang_op(c: Control) -> void:
	_over.add_child(c)
	_over.move_child(c, 0)

## Dit dier blijft in beeld als er een blad open is: het toneel schuift dan zo nodig omhoog. "" = niet nodig. Staat het hier niet, dan komt
## het erbij zolang het praat: wie iets zegt, zie je ook.
func let_op(id: String) -> void:
	_spreker = id
	if _bezoek != "" and _bezoek != id: _ga_van_bezoek()
	if id == "" or _dieren.has(id) or Verhaal.nu == null or Verhaal.nu.afl == null: return
	var plaat := str(Verhaal.nu.afl.gegevens["figuren"].get(id, {}).get("plaat", ""))
	if plaat != "": _kom_op_bezoek(id, plaat)

## Een vogel komt uit de lucht vallen, een ander dier staat er met een sprongetje.
func _kom_op_bezoek(id: String, plaat: String) -> void:
	var l := _leider()
	var bij: Vector2 = l.voet() if l != null else Vector2(_cam + _zicht() * 0.5, HOOG * 0.7)
	var v := _plek_naast(bij, 64.0, [l], bij)
	var n := zet_dier({"id": id, "plaat": plaat, "x": v.x, "z": v.y, "kijkt": 0 if bij.x > Platen.op_plek(plek, v.x, v.y).x else 3})
	_bezoek = id
	if l != null: l.kijk_naar(n.voet())
	if Hoofd.rust: return
	n.vlieg_in(Vector2(-60.0 if n.voet().x < bij.x else 60.0, -170.0), 0.55)

func _ga_van_bezoek() -> void:
	var n: Node2D = _dieren.get(_bezoek)
	_dieren.erase(_bezoek)
	_bezoek = ""
	if n == null: return
	if Hoofd.rust: n.queue_free()
	else: n.vlieg_weg(Vector2(70.0, -190.0), 0.6)

func _til_doel() -> float:
	var b := Hoofd.nu.blad() if Hoofd.nu != null else null
	if b == null or not _dieren.has(_spreker): return 0.0
	if b.has_method("bovenkant"): return clampf(_dieren[_spreker].voet().y * _f + 14.0 - float(b.call("bovenkant")), 0.0, HOOG * _f * 0.45)
	var top := size.y                                      # de bovenste ballon of kaart; een portret links ervan stoort niet
	for c: Control in b.find_children("*", "PanelContainer", true, false):
		if c.is_visible_in_tree() and c.size.y < size.y * 0.95: top = minf(top, c.global_position.y - b.global_position.y)
	return clampf(_dieren[_spreker].voet().y * _f + 14.0 - top, 0.0, HOOG * _f * 0.45)

# ------------------------------------------------------------------ wat er staat

## Een dier erbij, of hetzelfde dier ergens anders neer.
func zet_dier(d: Dictionary) -> Node2D:
	var id := str(d.get("id", d.get("plaat", "hond")))
	haal_weg(id)
	var s := _staplek(str(d.get("staplek", "gast")))
	if s.is_empty(): s = _vrije_staplek()
	var waar := Vector2(d.get("x", s[0]), d.get("z", s[1]))
	var n := Dier.maak(plek, id, str(d.get("plaat", id)), waar, int(d.get("kijkt", s[2])))
	n.zet_materiaal(_materiaal_dier)
	_toneel.add_child(n)
	_dieren[id] = n
	if id == "speler": n.stapt.connect(_stap_geluid)
	n.houding = str(d.get("houding", ""))
	if d.get("wacht", false): n.zet_wolk(true)
	return n

func _staplek(naam: String) -> Array:
	return plek.get("staan", {}).get(naam, [])

## Waar de speler begint; heeft een plek die staplek niet, dan de eerste de beste.
func _begin_plek() -> Array:
	var s := _staplek("speler")
	if s.is_empty() and not plek.get("staan", {}).is_empty(): s = plek["staan"].values()[0]
	if not s.is_empty(): return s
	var v := Platen.van_plek(plek, Vector2(plek["maat"][0] * 0.5, HOOG * 0.75))
	return [v.x, v.y, 0]

func _vrije_staplek() -> Array:
	for naam: String in plek.get("staan", {}):
		var s := _staplek(naam)
		if naam in ["speler", "maatje"]: continue
		if not _dieren.values().any(func(n: Node2D) -> bool: return n.voxel.distance_to(Vector2(s[0], s[1])) < 12.0): return s
	return _begin_plek()

func haal_weg(id: String) -> void:
	if _dieren.has(id):
		_dieren[id].halt()
		_dieren[id].queue_free()
		_dieren.erase(id)

## Een dier op id, of "speler" / "maatje"; null als het er niet is. Zie dier.gd voor houding, doe() en kijk_naar().
func dier(id: String) -> Node2D:
	return _dieren.get(id)

## Laat een dier naar een staplek (naam) of een voxel (Vector2) lopen. true = aangekomen, false = onderweg iets anders gaan doen.
func loop(id: String, waarheen: Variant) -> bool:
	if not _dieren.has(id): return false
	var n: Node2D = _dieren[id]
	var doel := Vector2.ZERO
	var kijkt := -1
	if waarheen is String:
		var s := _staplek(waarheen)
		if s.is_empty(): return false
		doel = Vector2(s[0], s[1])
		kijkt = int(s[2])
	else: doel = waarheen
	if n == _leider(): _nieuw("loop")
	var er: bool = await n.ga(_route(n, doel))
	if er and waarheen is String:
		n.draai(kijkt)
		aangekomen.emit(waarheen)
	return er

## Leg een voorwerp neer: {"id", "plaat" uit beeld/gemeen, "verstop": id van een verstopplek}.
func leg_neer(v: Dictionary) -> void:
	var id := str(v.get("id", v.get("plaat", "")))
	if _ligt.has(id): return
	var naam := str(v.get("plaat", id))
	if not Platen.heeft("gemeen", naam):
		push_warning("wereld: voorwerp '%s' heeft geen plaat in gemeen" % naam)
		naam = "knoop"
	var plekken: Array = plek.get("verstop", [])
	var bezet := _ligt.values().map(func(q: Dictionary) -> String: return q["verstop"])
	var p := {}
	for q: Dictionary in plekken:
		if q["id"] == str(v.get("verstop", "")): p = q
	if p.is_empty():
		var over := plekken.filter(func(q: Dictionary) -> bool: return not q["id"] in bezet)
		p = (over if not over.is_empty() else plekken).pick_random() if not plekken.is_empty() else {"id": "", "x": _begin_plek()[0], "z": _begin_plek()[1]}
	var s := Sprite2D.new()
	s.centered = false
	s.material = _materiaal_dier
	var schaduw := Sprite2D.new()
	schaduw.centered = false
	for r: Array in [[s, naam], [schaduw, "schaduw/klein"]]:
		var q := Platen.plaat("gemeen", r[1])
		if q != null:
			r[0].texture = q.tex
			r[0].offset = q.schuif
	s.position = Platen.op_plek(plek, p["x"], p["z"], p.get("y", 0))
	schaduw.position = s.position
	s.z_index = Dier.laag(p["x"] + p["z"])
	if _dingen.has(p.get("achter", "")): s.z_index = mini(s.z_index, _dingen[p["achter"]]["s"].z_index - 1)
	schaduw.z_index = 1
	_toneel.add_child(schaduw)
	_toneel.add_child(s)
	_ligt[id] = {"plaat": naam, "s": s, "schaduw": schaduw, "px": s.position, "t": randf_range(0.3, 1.4), "verstop": p["id"]}

## Hoe een ding er vanaf nu bij staat. Met `lus` lopen de beeldjes <beeld>0, <beeld>1 ... (of <beeld>#0 ...) rond.
func zet_beeld(ding: String, beeld: String, lus := false) -> void:
	if not _dingen.has(ding): return
	var alle := Platen._atlas("res://plekken/%s/dingen" % plek["id"])
	var namen: Array = []
	if lus:
		for tussen: String in ["", "#", "~", "_", "."]:
			while alle.has("%s%s%d" % [beeld, tussen, namen.size()]): namen.append("%s%s%d" % [beeld, tussen, namen.size()])
			if not namen.is_empty(): break
	if namen.is_empty() and alle.has(beeld): namen = [beeld]
	if namen.is_empty():
		push_warning("wereld: %s heeft geen beeld '%s'" % [ding, beeld])
		return
	_dingen[ding]["lus"] = namen
	_beeld_nu(_dingen[ding], true)

func _beeld_nu(d: Dictionary, altijd := false) -> void:
	if d["bezig"] and not altijd: return
	var lus: Array = d["lus"]
	_beeld(d, lus[int(_tijd / d["ms"]) % lus.size()] if lus.size() > 1 else lus[0], altijd)

func _beeld(d: Dictionary, naam: String, altijd := false) -> void:
	if not altijd and d.get("naam", "") == naam: return
	d["naam"] = naam
	var g: Dictionary = d["g"]
	var eigen: bool = avond and g.has("avond") and naam == g["beeld"][0]      # deze plaat is al avondkleurig
	var toon: String = g["avond"] if eigen else naam
	if not Platen._atlas("res://plekken/%s/dingen" % plek["id"]).has(toon): return
	var q := Platen.ding(plek["id"], toon)
	var s: Sprite2D = d["s"]
	s.material = null if eigen else d.get("licht")
	s.texture = q.tex
	s.offset = q.schuif

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if plek.is_empty(): return
	_tijd += delta * 1000.0
	for id: String in _dingen:
		var d: Dictionary = _dingen[id]
		if not d["bezig"] and d["lus"].size() > 1: _beeld_nu(d)
	for id: String in _ligt:
		var v: Dictionary = _ligt[id]
		v["t"] -= delta
		if v["t"] < 0.0:
			v["t"] = randf_range(1.8, 3.0)
			var r := _vlak_ligt(v)
			_deel.glans(r.position + Vector2(randf_range(0.2, 0.8), randf_range(0.1, 0.6)) * r.size)
	for id: String in _lokt.keys():
		_lokt[id][0] -= delta
		if _lokt[id][0] < 0.0: _wiebel(id)
	_wijs_borden(delta)
	if _wind > 0.02:
		_wind *= exp(-0.5 * delta)
		_wind_over -= delta * _wind
		if _wind_over < 0.0:
			_wind_over = randf_range(0.03, 0.10)
			_deel.waai(Vector2(_cam - 8.0, randf_range(HOOG * 0.12, HOOG * 0.9)), _wind)
	var hup := roundf(sin(_tijd / 1000.0 * TAU / 1.1) * 1.6)
	for id: String in _pijlen:
		var p: Sprite2D = _pijlen[id]
		p.position = p.get_meta("px") + p.get_meta("wijst") * hup
	if not _druk.is_empty() and _druk["wat"] == "":
		_druk["t"] += delta
		if _druk["t"] > LANG and _druk["doel"] == "":
			_druk["wat"] = "toon"
			toon_alles()
	var l := _leider()
	if l != null and l.loopt(): _kijk_camera(l.voet().x)
	_let_op_zicht(delta)
	var til := _til_doel()
	if absf(til - _til) > 0.3:
		_til = lerpf(_til, til, 1.0 - exp(-9.0 * delta)) if not Hoofd.rust else til
		_zet_camera()
	if absf(_cam - _cam_doel) > 0.2:
		_cam = lerpf(_cam, _cam_doel, 1.0 - exp(-5.5 * delta)) if not Hoofd.rust else _cam_doel
		_zet_camera()

## Een bord dat het kind nog niet las schittert af en toe. De regie houdt `ongelezen` bij.
func _wijs_borden(delta: float) -> void:
	var lijst: Array = gegevens.get("ongelezen", [])
	if lijst.is_empty() or Hoofd.nu != null and Hoofd.nu.blad() != null: return
	for id: String in lijst:
		_lees_mij[id] = float(_lees_mij.get(id, randf_range(1.5, 4.0))) - delta
		if _lees_mij[id] > 0.0: continue
		_lees_mij[id] = randf_range(LEES_MIJ[0], LEES_MIJ[1])
		var r := _vlak_ding(id, false)
		if not r.has_area(): continue
		for i in 3: _deel.glans((r.position + r.size * Vector2(0.25 + 0.25 * i, randf_range(0.2, 0.55))).round(), i * 0.14)
		var d: Dictionary = _dingen.get(id, {})               # wit op wit zie je niet: het bord wipt ook even
		if not Hoofd.rust and not d.is_empty() and not d["bezig"] and r.size.y < 110.0: _schok(d)

## Het waait: 0 tot 1. De blaadjes vliegen voorbij, en daarna gaat het vanzelf weer liggen.
func waai(sterkte := 1.0) -> void:
	_wind = maxf(_wind, clampf(sterkte, 0.0, 1.0))

## Laat even glinsteren wat er te tikken is.
func toon_alles() -> void:
	var i := 0
	var v := vlakken()
	for id: String in v:
		if id.begins_with("schuif:"): continue
		_deel.glans((_naar_px(v[id].get_center())).round(), i * 0.06)
		i += 1
	Geluid.speel("glans")

# ------------------------------------------------------------------ tikken

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_laat_los()
			_druk = {"p": e.position, "doel": _wat(e.position), "t": 0.0, "cam": _cam, "wat": ""}
			_licht(_druk["doel"], true)
		elif not _druk.is_empty():
			var d := _druk
			_laat_los()
			if d["wat"] == "": tik(d["p"])
	elif e is InputEventMouseMotion and not _druk.is_empty():
		# slepen schuift een brede plek; op een gewone plek is een vinger die wat glijdt gewoon een tik
		if _druk["wat"] == "" and plek["maat"][0] > _zicht() + 1.0 and absf(e.position.x - _druk["p"].x) > SLEEP:
			_licht(_druk["doel"], false)
			_druk["wat"] = "sleep"
		if _druk["wat"] == "sleep":
			_cam_doel = _klem(_druk["cam"] - (e.position.x - _druk["p"].x) / _f)
			_cam = _cam_doel
			_zet_camera()

func _laat_los() -> void:
	if not _druk.is_empty(): _licht(_druk["doel"], false)
	_druk = {}

func _licht(doel: String, ja: bool) -> void:
	var soort := doel.get_slice(":", 0)
	var id := doel.substr(soort.length() + 1)
	var wat: Object = null
	var veld := "self_modulate"
	var naar: Variant = Color(1.3, 1.26, 1.15) if ja else Color.WHITE
	match soort:
		"ding":
			var g := _grapje_van(id)
			var d: String = g.get("ding", id)
			if _dingen.has(d): wat = _dingen[d]["s"]
		"voorwerp": if _ligt.has(id): wat = _ligt[id]["s"]
		"uitgang": if _pijlen.has(id): wat = _pijlen[id]
		"dier":
			if _dieren.has(id): wat = _dieren[id]
			veld = "licht"
			naar = 1.0 if ja else 0.0
	if wat != null: create_tween().tween_property(wat, veld, naar, 0.10 if ja else 0.25)

## Wat er onder een punt ligt: "ding:eend", "dier:bol", "voorwerp:gieter", "uitgang:bos", "schuif:links" of "".
## Tikvlakken overlappen vaak. Wat je ziet telt het eerst: ligt je vinger echt op een plaat, dan is het die, en bij twee de voorste.
## Anders wint wie het dichtst bij zijn midden geraakt is, met wat voorrang voor klein en belangrijk. Is er niets, dan telt iets
## kleins vlak ernaast ook.
func _wat(p: Vector2) -> String:
	var v := vlakken()
	var onder_ := v.keys().filter(func(id: String) -> bool: return v[id].grow(0.5).has_point(p))
	if onder_.is_empty(): return _vlakbij(v, p)
	if onder_.size() > 1: onder_.erase("dier:speler")      # je eigen dier staat vaak voor iets: het vangt alleen een tik die nergens anders voor kan zijn
	if onder_.any(func(id: String) -> bool: return id.begins_with("uitgang:")): onder_.erase("dier:maatje")      # Komma in de deuropening
	if onder_.size() == 1: return onder_[0]
	var beste := ""
	var score := INF
	for id: String in onder_:
		var r: Rect2 = v[id]
		var d := (p - r.get_center()) / (r.size * 0.5)
		var af := maxf(absf(d.x), absf(d.y))
		var weegt: float = {"voorwerp": 0.45, "dier": 0.7, "schuif": 0.5, "uitgang": 1.4}.get(id.get_slice(":", 0), 1.0)
		if id == "dier:maatje": weegt = 1.5
		elif id.begins_with("ding:") and id.substr(5) in _tikbaar(): weegt = 0.85
		var s := (af + 0.04) * weegt
		var z := _geraakt(id, p, af)
		if z >= 0: s = -1.0 - z
		if s < score:
			score = s
			beste = id
	return beste

## De z_index van wat hier echt te zien is; -1 = je vinger ligt er alleen dichtbij.
func _geraakt(id: String, p: Vector2, af: float) -> int:
	var naam := id.substr(id.find(":") + 1)
	var px := _naar_px(p)
	match id.get_slice(":", 0):
		"schuif": return VOOR + 100
		"uitgang": return VOOR + 4 if _pijlen.has(naam) and px.distance_to(_pijlen[naam].get_meta("px")) < 13.0 else -1
		"voorwerp": return VOOR + 3 if _vlak_ligt(_ligt[naam]).grow(3.0).has_point(px) else -1      # half achter iets, en het verhaal heeft het nodig
		"dier":
			var n: Node2D = _dieren[naam]
			if not naam in ["speler", "maatje"]: return n.z_index if af < 0.72 else -1
			return n.z_index if af < 0.45 and _raakt_plaat(n.lijf(), px - n.voet()) else -1
		"ding":
			if af < 0.2 and naam in _tikbaar(): return VOOR + 2      # wat het verhaal nodig heeft, ook als het maatje er net voor staat
			var d: Dictionary = _dingen.get(_grapje_van(naam).get("ding", naam), {})
			if d.is_empty() or d["s"].texture == null or not d["s"].visible: return -1
			return d["s"].z_index if _raakt_plaat(d["s"], px) else -1
	return -1

## Is de plaat van `s` op deze kunstpixel niet doorzichtig?
func _raakt_plaat(s: Sprite2D, px: Vector2) -> bool:
	if s.texture == null: return false
	var q := (px - s.position - s.offset).floor()
	if not Rect2(Vector2.ZERO, s.texture.get_size()).has_point(q): return false
	var vel := (s.texture as AtlasTexture).atlas
	if not _dekt.has(vel):                                # pas als het nodig is: het beeld moet daarvoor even uit de grafische kaart
		_dekt[vel] = BitMap.new()
		_dekt[vel].create_from_image_alpha(vel.get_image(), 0.5)
	return _dekt[vel].get_bitv(Vector2i((s.texture as AtlasTexture).region.position + q))

func _vlakbij(v: Dictionary, p: Vector2) -> String:
	var beste := ""
	var af := RUIM * _f
	for id: String in v:
		if not id.get_slice(":", 0) in ["ding", "voorwerp"] or maxf(v[id].size.x, v[id].size.y) > 64.0 * _f: continue
		var r: Rect2 = v[id]
		var d := p.distance_to(p.clamp(r.position, r.end))
		if d < af:
			af = d
			beste = id
	return beste

## Een tik op het scherm.
func tik(p: Vector2) -> void:
	if plek.is_empty(): return
	var doel := _wat(p)
	var soort := doel.get_slice(":", 0)
	var id := doel.substr(soort.length() + 1)
	if doel != "" and doel == _bezig and soort != "uitgang":
		if _leider() != null: _leider().haast()
		return
	if _leven != null and _leven.tik(_naar_px(p), doel): return      # de vinger ligt echt op een beestje
	match soort:
		"ding": _tik_ding(id)
		"dier": _tik_dier(id)
		"voorwerp": _tik_voorwerp(id)
		"uitgang":
			var px := _naar_px(p)
			var bord := _los_ding(px) if _geraakt(doel, p, 1.0) < 0 else ""
			if bord != "" and _is_wegwijzer(bord): _tik_los(bord)      # naast de pijl, op het bord zelf: dan wil je het lezen
			else: _tik_uitgang(id)
		"schuif": _cam_doel = _klem(_cam + _zicht() * (-0.6 if id == "links" else 0.6))
		_:
			if not _raam.get_rect().has_point(p): return
			var los := _los_ding(_naar_px(p))
			if los != "": _tik_los(los)
			else: _tik_grond(_naar_px(p))

## Het voorste losse ding onder een punt waar het verhaal en de grapjes niets mee doen; "" als er niets is.
func _los_ding(px: Vector2) -> String:
	var beste := ""
	for id: String in _dingen:
		var d: Dictionary = _dingen[id]
		var s: Sprite2D = d["s"]
		if d["g"].get("ver", false) or not s.visible or LOS_NIET.any(func(n: String) -> bool: return str(d["g"]["plaat"]).begins_with(n)): continue
		if (beste == "" or s.z_index > _dingen[beste]["s"].z_index) and _raakt_plaat(s, px): beste = id
	return beste

## Iets dat alleen mooi is: het wiebelt en geeft een geluidje. Een wegwijzer noemt waar de weg heen gaat.
func _tik_los(id: String) -> void:
	var d: Dictionary = _dingen[id]
	var naam := str(d["g"]["plaat"])
	var hoe: Array = ["klop", "stof", true]
	for k: String in LOS: if naam.begins_with(k): hoe = LOS[k]
	var r := _vlak_ding(id)
	_kom_kijken(r)
	Geluid.speel(hoe[0])
	if hoe[1] != "": _deel.strooi(hoe[1], r.position + r.size * Vector2(0.5, 0.35), 6, minf(r.size.x * 0.3, 16.0))
	if _is_wegwijzer(id):
		var u := _weg_bij(r.get_center())
		if not u.is_empty(): _naamkaart(str(Platen.plekken().get(u["naar"], {}).get("naam", "")), r)
	if Hoofd.rust or d["bezig"] or not hoe[2] or r.size.x > 110.0 or r.size.y > 110.0: return       # een huis wiebelt niet
	_schok(d)

## Een klein sprongetje op zijn plaats.
func _schok(d: Dictionary) -> void:
	if d.has("wiebel"): d["wiebel"].kill()
	var t := create_tween()
	d["wiebel"] = t
	t.tween_method(func(deel: float) -> void: _plaats(d, Vector2(sin(deel * TAU * 2.0) * 1.6 * (1.0 - deel), -2.3 * sin(minf(1.0, deel * 2.0) * PI))), 0.0, 1.0, 0.45)
	t.tween_callback(func() -> void: _plaats(d))

func _is_wegwijzer(id: String) -> bool:
	var naam := str(_dingen[id]["g"]["plaat"])
	return naam.begins_with("wegwijzer") or naam.begins_with("pijlbord")

func _weg_bij(px: Vector2) -> Dictionary:
	var beste := {}
	var af := INF
	for u: Dictionary in plek.get("uitgangen", []):
		var v: Array = u["vlak"]
		var ver := px.distance_to(px.clamp(Vector2(v[0], v[1]), Vector2(v[0] + v[2], v[1] + v[3])))
		if u.get("naar", "") != "" and ver < af:
			af = ver
			beste = u
	return beste

## Iets uit de tas in de hand; "" = weer weg. Telt voor een tik op een dier of ding.
func kies_voorwerp(id: String) -> void:
	_in_hand = id

func _tikbaar() -> Array:
	return gegevens.get("tikbaar", [])

## Klaar met lopen: meld het gewone signaal, of dat er iets uit de tas op gebruikt is. true = gebruikt.
func _gebruik(doel: String) -> bool:
	if _in_hand == "": return false
	var v := _in_hand
	_in_hand = ""
	gebruikt.emit(v, doel)
	return true

func _tik_ding(id: String) -> void:
	var g := _grapje_van(id)
	var r := _vlak_ding(id)
	if gegevens.get("namen", {}).has(id): _naamkaart(str(gegevens["namen"][id]), r)
	if _in_hand != "" or id in _tikbaar():
		var o := _nieuw("ding:" + id)
		var l := _leider()
		Geluid.speel("tik")
		if l != null:
			var bij := Vector2(r.get_center().x, r.end.y)
			await l.ga(_route(l, _plek_naast(bij, minf(r.size.x, 90.0) * 0.5 + 24.0, [l, _volger()], l.voet())))
			if o != _opdracht: return
			l.kijk_naar(r.get_center(), true)
			_volg(l.voet(), r.get_center(), o)
		_bezig = ""
		if _gebruik("ding:" + id): return
	elif _speelt.has(id):                                # het is al bezig: alleen een glinstering
		_deel.glans(r.get_center())
		return
	else:
		_kom_kijken(r)
		for n: Node2D in _dieren.values(): if not n.loopt(): n.kijk_naar(r.get_center())
	getikt.emit(id)
	if g.is_empty(): _deel.strooi("ster", r.get_center(), 5, r.size.x * 0.3)
	else: _grapje(g)

func _tik_dier(id: String) -> void:
	var n: Node2D = _dieren[id]
	var l := _leider()
	Geluid.speel("tik")
	if n == l or id == "maatje":
		if not n.loopt():
			n.doe("blij", 700)
			_deel.strooi("hart", n.vlak().get_center() - Vector2(0, 14), 3, 8.0)
		if id == "speler" or not _gebruik("dier:" + id): dier_getikt.emit(id)
		return
	var o := _nieuw("dier:" + id)
	n.doe("kwispel", 600)
	if l != null:
		var er: bool = await l.ga(_route(l, _plek_naast(n.voet(), 64.0, [l, _volger()], l.voet())))
		if o != _opdracht or not is_instance_valid(n): return
		if er:
			l.kijk_naar(n.voet())
			if n.houding != "slaapt": n.kijk_naar(l.voet())
			_volg(l.voet(), n.voet(), o)
	_bezig = ""
	let_op(id)
	if not _gebruik("dier:" + id): dier_getikt.emit(id)

func _tik_voorwerp(id: String) -> void:
	var o := _nieuw("voorwerp:" + id)
	var l := _leider()
	Geluid.speel("tik")
	if l != null:
		var px: Vector2 = _ligt[id]["px"]
		await l.ga(_route(l, _plek_naast(px, 34.0, [l, _volger()], l.voet())))
		if o != _opdracht: return
		l.kijk_naar(px)
		l.doe("snuif", 260)
	_bezig = ""
	pak(id)

func _tik_uitgang(id: String) -> void:
	for u: Dictionary in plek["uitgangen"]:
		if u["id"] != id: continue
		if _bezig == "weg:" + id: return                 # we zijn al onderweg naar buiten
		var haast := _bezig == "uitgang:" + id
		var o := _nieuw("uitgang:" + id)
		var l := _leider()
		if l != null and not haast:
			Geluid.speel("tik")
			if not _dicht(u): _haal_vooruit(u["naar"])
			var deur := Platen.op_plek(plek, u["loop"][0], u["loop"][1])
			_volg(deur, deur, o)
			var er: bool = await l.ga(_route(l, Vector2(u["loop"][0], u["loop"][1])))
			if o != _opdracht or not er: return
		_ga_weg(u)

func _tik_grond(px: Vector2) -> void:
	var l := _leider()
	var o := _nieuw("")
	var doel := Platen.van_plek(plek, px)
	if l == null:
		_deel.glans(px.round())
		_kijk_camera(px.x)
		return
	var punten := _route(l, doel)
	var eind: Vector2 = Platen.op_plek(plek, punten[-1].x, punten[-1].y) if not punten.is_empty() else l.voet()
	if eind.distance_to(px) > 34.0:                       # water, lucht: kijken, en alleen lopen als dat scheelt
		_deel.glans(px.round())
		if punten.is_empty() or eind.distance_to(px) > l.voet().distance_to(px) - 24.0:
			l.kijk_naar(px, true)
			l.doe("kijk", 900)
			return
	else: _deel.strooi("stof", eind, 3, 5.0)
	if not punten.is_empty():
		punten[-1] = _in_zicht(punten[-1])
		eind = Platen.op_plek(plek, punten[-1].x, punten[-1].y)
	_volg(eind, eind, o)
	l.ga(punten)

func _nieuw(bezig: String) -> int:
	_opdracht += 1
	_bezig = bezig
	return _opdracht

# ------------------------------------------------------------------ lopen

func _leider() -> Node2D:
	return _dieren.get("speler", _dieren.get("maatje"))

func _volger() -> Node2D:
	return _dieren.get("maatje") if _dieren.has("speler") else null

func _route(n: Node2D, doel: Vector2) -> PackedVector2Array:
	var druk: Array[Rect2i] = []
	for a: Node2D in _dieren.values():
		if a != n and a != _volger() and a != _leider(): druk.append(Rect2i(Vector2i(a.voxel.round()) - Vector2i(10, 10), Vector2i(20, 20)))
	return _vloer.route(n.voxel, doel, druk)

## Een vrije plek naast een punt: aan de kant waar je vandaan komt, op dezelfde rij, niet boven op een ander. Eerst dichtbij, dan verder weg;
## is er nergens een plek waar je het dier goed ziet, dan de minst slechte. `opzij`: zoveel pixels opzij moet het minstens zijn.
func _plek_naast(px: Vector2, af: float, zonder: Array, vandaan: Vector2, opzij := 0.0) -> Vector2:
	var over: Array[Vector2] = []
	for keer: float in [1.0, 1.35, 1.8, 2.4]:
		var v := _zoek_naast(px, af * keer, zonder, vandaan, opzij, over)
		if v != Vector2.INF: return v
	for straal: float in [60.0, 85.0, 110.0]:                 # dan maar iets verder weg, aan welke kant ook
		var best := Vector2.INF
		for i in 16:
			var p := px + Vector2.from_angle(i * TAU / 16.0) * Vector2(straal, straal * 0.7)
			var v := Platen.van_plek(plek, p)
			if p.distance_to(vandaan) < best.distance_to(vandaan) and absf(p.x - px.x) >= opzij and _vloer.vrij(v) and _goed(p, zonder, Vector2(RAND, plek["maat"][0] - RAND)): best = p
		if best != Vector2.INF: return Platen.van_plek(plek, best)
	var beste := _vloer.dichtbij(Platen.van_plek(plek, px), 90)
	var grond := Platen.op_plek(plek, beste.x, beste.y)
	if over.is_empty() and grond.distance_to(px) > 24.0: return _plek_naast(grond, af, zonder, vandaan, opzij)      # hij staat hoog, op een rots of een dak
	var straf := INF
	for i in over.size():
		var p := Platen.op_plek(plek, over[i].x, over[i].y)
		var buiten := maxf(0.0, maxf(_rand().x - p.x, p.x - _rand().y)) / 40.0 + maxf(0.0, p.y - HOOG + 6.0) / 40.0
		var s := i * 0.004 + buiten + _bedekt(p) + (1.0 if _bezet(p, zonder) else 0.0) + (0.4 if absf(p.x - px.x) < opzij else 0.0)
		if s < straf:
			straf = s
			beste = over[i]
	return beste

## Staat er al iemand (te dicht bij) dit punt op het beeld? Naast elkaar, en ook recht achter elkaar: dan zie je er maar een.
func _bezet(p: Vector2, zonder: Array) -> bool:
	return _dieren.values().any(func(a: Node2D) -> bool:
		var af: Vector2 = (a.voet() - p).abs()
		var dik := maxf(0.0, a.vlak().size.x * 0.5 - 27.0)      # een olifant is breder dan een hond
		return not a in zonder and (af.x < 44.0 + dik and af.y < 24.0 or af.x < 32.0 + dik and af.y < 46.0))

## Hier staat een dier helemaal te kijk: in beeld, niet achter of voor een ander, niet in een deur en niet achter een ding.
func _goed(p: Vector2, zonder: Array, rand := _rand()) -> bool:
	if absf(p.x - _vrij.x) < 30.0 and p.y > _vrij.y - 6.0 and p.y < _vrij.y + 46.0: return false
	return p.x >= rand.x and p.x <= rand.y and p.y <= HOOG - 6.0 and not _bezet(p, zonder) and not _in_de_deur(p) and not _verstopt(p)

## Tussen deze twee kunstpixels is een dier in beeld.
func _rand() -> Vector2:
	return Vector2(_cam_doel + RAND, _cam_doel + _zicht() - RAND) if _zicht() < plek["maat"][0] else Vector2(RAND, plek["maat"][0] - RAND)

func _over_elkaar(p: Vector2, q: Vector2) -> bool:
	return absf(p.x - q.x) < NAAST - 4.0 and absf(p.y - q.y) < 44.0

## Een plek op de vloer waar je het dier ook ziet: niet half buiten beeld en niet achter een kist. `v` zelf als daar niets ergs mee is.
func _in_zicht(v: Vector2) -> Vector2:
	var goed := func(q: Vector2, mag := DICHT) -> bool:
		var p := Platen.op_plek(plek, q.x, q.y)
		return p.x >= RAND and p.x <= plek["maat"][0] - RAND and p.y < HOOG - 4.0 and not _bezet(p, [_leider(), _volger()]) and not _verstopt(p, mag)
	if goed.call(v, DICHT_MAG): return v
	for straal: float in [8.0, 16.0, 24.0, 34.0, 46.0, 62.0]:
		var beste := Vector2.INF
		for i in 12:
			var q := v + Vector2.from_angle(i * TAU / 12.0) * straal
			if _vloer.vrij(q) and v.distance_to(q) < v.distance_to(beste) and goed.call(q): beste = q
		if beste != Vector2.INF: return beste
	return v

## Zou een dier hier voor een flink deel achter een ding staan? Telt echte pixels: van een boom is maar een stukje dicht.
func _verstopt(p: Vector2, mag := DICHT) -> bool:
	return _bedekt(p) > (0.3 if _vlug else mag)

func _bedekt(p: Vector2) -> float:
	var v := Platen.van_plek(plek, p)
	var z := Dier.laag(v.x + v.y)
	var lijf := Rect2(p + Vector2(-20, -40), Vector2(40, 42))
	var ervoor: Array[Sprite2D] = []
	for d: Dictionary in _dingen.values():
		var s: Sprite2D = d["s"]
		if s.z_index > z and s.texture != null and s.visible and Rect2(d["px"] + s.offset, s.texture.get_size()).intersects(lijf): ervoor.append(s)
	if ervoor.is_empty(): return 0.0
	if _vlug:                                             # de plaat uit de grafische kaart halen kost op een telefoon 50 ms; niet bij het binnenkomen
		var op := 0.0
		for s in ervoor: op = maxf(op, Rect2(s.position + s.offset, s.texture.get_size()).intersection(lijf).get_area() / lijf.get_area())
		return op - 0.05
	var dicht := 0
	for i in 5:
		for j in 6:
			var px := lijf.position + Vector2(4.0 + 8.0 * i, 3.5 + 7.0 * j)
			if ervoor.any(func(s: Sprite2D) -> bool: return _raakt_plaat(s, px)): dicht += 1
	return dicht / 30.0

## Staat een dier hier in de weg van een uitgang?
func _in_de_deur(p: Vector2) -> bool:
	return plek.get("uitgangen", []).any(func(u: Dictionary) -> bool: return p.distance_to(Platen.op_plek(plek, u["loop"][0], u["loop"][1])) < 26.0)

## Zet in `over` wat wel te belopen is maar niet goed genoeg.
func _zoek_naast(px: Vector2, af: float, zonder: Array, vandaan: Vector2, opzij: float, over: Array[Vector2]) -> Vector2:
	var kant := -1.0 if vandaan.x < px.x else 1.0
	for q: Vector2 in [Vector2(kant, 4), Vector2(kant, -8), Vector2(kant, 16), Vector2(-kant, 4), Vector2(-kant, -8), Vector2(-kant, 16),
			Vector2(kant * 0.6, 24), Vector2(-kant * 0.6, 24), Vector2(kant * 0.6, -22), Vector2(-kant * 0.6, -22), Vector2(kant * 1.5, 10), Vector2(-kant * 1.5, 10)]:
		var p := px + Vector2(q.x * af, q.y)
		var v := Platen.van_plek(plek, p)
		if not _vloer.vrij(v): continue
		if absf(p.x - px.x) >= opzij and _goed(p, zonder): return v
		over.append(v)
	return Vector2.INF

## Het maatje komt achter de speler aan en gaat ernaast staan.
func _volg(eind: Vector2, kijk: Vector2, o: int) -> void:
	var m := _volger()
	if m == null: return
	if not await _wacht(170) or o != _opdracht or not is_instance_valid(m): return
	if m.voet().distance_to(eind) < 52.0 and m.voet().distance_to(eind) > 24.0 and not _bezet(m.voet(), [m, _leider()]) \
			and not _over_elkaar(m.voet(), eind) and _in_zicht(m.voxel) == m.voxel and not _in_de_deur(m.voet()):                      # staat al goed
		if not m.loopt(): m.kijk_naar(kijk)
		return
	_vrij = kijk if kijk != eind else Vector2.INF
	var naast := _plek_naast(eind, 42.0, [m, _leider()], m.voet(), NAAST)
	_vrij = Vector2.INF
	var er: bool = await m.ga(_route(m, naast))
	if er and o == _opdracht: m.kijk_naar(kijk if kijk != eind else eind)

## Staat iedereen stil, dan kijkt de wereld een keer of je eigen dier en het maatje goed te zien zijn: wie half achter iets of voor de ander is
## blijven staan (onderweg gestopt, of net iets opgeraapt) doet een stap opzij.
func _let_op_zicht(delta: float) -> void:
	if _dieren.values().any(func(n: Node2D) -> bool: return n.loopt()):
		_stil = 0.0
		return
	if _stil < 0.0 or _bezig != "" or not _speelt.is_empty() or not _druk.is_empty() or Hoofd.nu != null and Hoofd.nu.blad() != null: return
	_stil += delta
	if _stil < SCHIK: return
	_stil = -1.0
	_schik()

func _schik() -> void:
	var l := _leider()
	var m := _volger()
	if l == null: return
	var o := _opdracht
	var kijk: Vector2 = l.voet() + Vector2(40.0 if l.kijkt in [0, 1] else -40.0, 0.0)
	var beter := _in_zicht(l.voxel)
	if beter != l.voxel:
		await l.ga(_route(l, beter))
		if o != _opdracht or not is_instance_valid(l): return
		l.kijk_naar(kijk)
	if m != null and is_instance_valid(m) and (_over_elkaar(m.voet(), l.voet()) or _in_zicht(m.voxel) != m.voxel):
		await m.ga(_route(m, _plek_naast(l.voet(), 42.0, [m, l], m.voet(), NAAST)))
		if o != _opdracht or not is_instance_valid(m): return
		m.kijk_naar(kijk)
	_stil = -1.0                                         # deze stappen tellen niet: anders blijft het schuifelen

## Er gebeurt iets verderop: loop er wat dichter naartoe en kijk. Blijf op afstand, anders sta je ervoor.
func _kom_kijken(r: Rect2) -> void:
	var o := _nieuw("")
	var l := _leider()
	if l == null: return
	var px := r.get_center()
	var ruim := r.size.x * 0.5 + 40.0
	if l.voet().distance_to(px) < ruim + 45.0:
		l.halt()
		l.kijk_naar(px)
		return
	var punten := _route(l, Platen.van_plek(plek, Vector2(px.x, r.end.y)))
	while not punten.is_empty():                          # het laatste stuk eraf
		var van: Vector2 = punten[-2] if punten.size() > 1 else l.voxel
		var te_dicht := func(v: Vector2) -> bool:
			var p := Platen.op_plek(plek, v.x, v.y)
			return p.distance_to(px) < ruim or _bezet(p, [l, _volger()])
		while te_dicht.call(punten[-1]) and punten[-1].distance_to(van) > 0.1: punten[-1] = punten[-1].move_toward(van, 4.0)
		if not te_dicht.call(punten[-1]): break
		punten.remove_at(punten.size() - 1)
	if punten.is_empty(): return
	punten[-1] = _in_zicht(punten[-1])
	_volg(Platen.op_plek(plek, punten[-1].x, punten[-1].y), px, o)
	var er: bool = await l.ga(punten)
	if er and o == _opdracht: l.kijk_naar(px)

# ------------------------------------------------------------------ komen en gaan

func _buiten(u: Dictionary) -> Vector2:
	var v: Array = u["vlak"]
	var l := Platen.op_plek(plek, u["loop"][0], u["loop"][1])
	var d := Vector2(v[0] + v[2] * 0.5, v[1] + v[3] * 0.5) - l
	match u.get("richting", ""):
		"links": d = Vector2(-1.0, clampf(d.y / 60.0, -0.3, 0.3))
		"rechts": d = Vector2(1.0, clampf(d.y / 60.0, -0.3, 0.3))
		"voor": d = Vector2(clampf(d.x / 60.0, -0.4, 0.4), 1.0)
		_: d = Vector2(clampf(d.x / 60.0, -0.6, 0.6), -0.6)
	return Platen.van_plek(plek, l + d.normalized() * BUITEN)

## Laad het beeld van de volgende plek vast, in stukjes, terwijl het kind naar de uitgang loopt.
func _haal_vooruit(id: String) -> void:
	if Hoofd.rust or id == _vooruit: return
	if _vooruit != "": Platen.vergeet(_vooruit)
	_vooruit = id
	var dingen := "res://plekken/%s/dingen" % id
	for stuk: Callable in [Platen.plek.bind(id), Platen._atlas.bind(dingen), Platen.beeld.bind(id, "avond" if avond else "achter"), Platen._textuur.bind(dingen + ".png")]:
		await get_tree().process_frame
		if not is_inside_tree() or _vooruit != id: return
		stuk.call()

func _dicht(u: Dictionary) -> bool:
	if _alle.is_empty(): _alle = Platen.plekken()
	return u["id"] in gegevens.get("dicht", []) or not _alle.has(u.get("naar", ""))

func _ga_weg(u: Dictionary) -> void:
	if _dicht(u):                                         # blijven staan; het verhaal zegt er iets over
		_bezig = ""
		if _leider() != null: _leider().doe("kijk", 900)
		uitgang.emit(u["id"])
		return
	var o := _nieuw("weg:" + str(u["id"]))
	Geluid.stap()
	if not Hoofd.rust:
		for n: Node2D in [_leider(), _volger()]:
			if n == null: continue
			n.ga(PackedVector2Array([_buiten(u)]))
			create_tween().tween_property(n, "modulate:a", 0.0, 0.35).set_delay(0.15)
	if uitgang.get_connections().is_empty():
		var g := {"plek": u["naar"], "van": plek["id"]}
		for k: String in ["speler", "maatje", "avond"]: if gegevens.has(k): g[k] = gegevens[k]
		Hoofd.nu.ga("wereld", g)
	else: uitgang.emit(u["id"])
	# Bleven we hier (het verhaal wil het nog niet), dan komen ze weer terug.
	if not await _wacht(1100) or o != _opdracht:
		_weer_zien()
		return
	_bezig = ""
	_weer_zien()
	var l := _leider()
	if l != null: l.ga(PackedVector2Array([Vector2(u["loop"][0], u["loop"][1])]))
	_volg(Platen.op_plek(plek, u["loop"][0], u["loop"][1]), Platen.op_plek(plek, u["loop"][0], u["loop"][1]), o)

func _weer_zien() -> void:
	for n: Node2D in [_leider(), _volger()]:
		if n != null: create_tween().tween_property(n, "modulate:a", 1.0, 0.2)

func _kom_binnen(van: String, staplek: String) -> void:
	var wie := {"speler": str(gegevens.get("speler", "hond")), "maatje": str(gegevens.get("maatje", "muis"))}
	var speler := _begin_plek()
	var begin := _staplek(staplek)
	if begin.is_empty(): begin = speler
	var naast := _staplek("maatje")
	for id: String in wie:
		if wie[id] == "": continue
		var s: Array = begin if id == "speler" or wie["speler"] == "" else (naast if not naast.is_empty() else begin)
		zet_dier({"id": id, "plaat": wie[id], "x": s[0], "z": s[1], "kijkt": s[2]})
	var l := _leider()
	if l == null: return
	if _volger() != null and (staplek != "speler" or naast.is_empty()):
		_volger().zet_neer(_plek_naast(l.voet(), 42.0, [l, _volger()], l.voet(), NAAST))
	_kijk_camera(l.voet().x)
	if van == "": return
	for u: Dictionary in plek.get("uitgangen", []):
		if u.get("naar", "") != van and u["id"] != van: continue
		# van buiten beeld naar binnen, een eindje de plek op
		var deur := Vector2(u["loop"][0], u["loop"][1])
		var weg := PackedVector2Array([deur])
		var rest := 38.0
		for p in _vloer.route(deur, Vector2(speler[0], speler[1])):
			var stap := minf(rest, weg[-1].distance_to(p))
			if stap <= 0.0: break
			weg.append(weg[-1].move_toward(p, stap))
			rest -= stap
			while _verstopt(Platen.op_plek(plek, weg[-1].x, weg[-1].y)) and not weg[-1].is_equal_approx(p): weg[-1] = weg[-1].move_toward(p, 6.0)
		var te_zien := _in_zicht(weg[-1])
		if not te_zien.is_equal_approx(weg[-1]): weg.append(te_zien)
		while weg.size() > 1 and _bezet(Platen.op_plek(plek, weg[-1].x, weg[-1].y), [l, _volger()]):      # niet boven op wie er al staat
			weg[-1] = weg[-1].move_toward(weg[-2], 5.0)
			if weg[-1].is_equal_approx(weg[-2]): weg.remove_at(weg.size() - 1)
		l.zet_neer(_buiten(u))
		_kijk_camera(Platen.op_plek(plek, weg[-1].x, weg[-1].y).x)
		var eind := Platen.op_plek(plek, weg[-1].x, weg[-1].y)
		var o := _nieuw("")
		if _volger() != null:
			_volger().zet_neer(_buiten(u))
			if Hoofd.rust: _volger().zet_neer(_plek_naast(eind, 42.0, [l, _volger()], eind, NAAST))
		l.ga(weg)
		if not Hoofd.rust: _verder_naar_binnen(deur, weg[-1], o)
		return

## De eerste stappen zijn gezet en het doek is open: nu mag precies kijken wel (zie _bedekt). Staat je dier straks half achter iets, dan loopt
## het door naar een betere plek. Het maatje komt erachteraan.
func _verder_naar_binnen(deur: Vector2, doel: Vector2, o: int) -> void:
	var l := _leider()
	var m := _volger()
	if not await _wacht(260) or o != _opdracht or not is_instance_valid(l): return
	var beter := _in_zicht(doel)
	if beter != doel: l.ga(_route(l, beter))
	if m == null or not is_instance_valid(m): return
	await m.ga(PackedVector2Array([deur]))
	var eind := Platen.op_plek(plek, beter.x, beter.y)
	if o == _opdracht and is_instance_valid(m): _volg(eind, eind, o)

# ------------------------------------------------------------------ grapjes

func _grapje_van(id: String) -> Dictionary:
	for g: Dictionary in plek.get("grapjes", []): if g["id"] == id: return g
	return {}

## Speel een grapje af vanuit het verhaal, altijd de gewone afloop; `await` tot het klaar is.
func speel_grapje(id: String) -> void:
	var g := _grapje_van(id)
	if not g.is_empty(): await _grapje(g, false)

## `telt`: het kind tikte het zelf aan. Dan speelt elke derde keer de verrassing.
func _grapje(g: Dictionary, telt := true) -> void:
	var id: String = g["id"]
	var d: Dictionary = _dingen.get(g.get("ding", ""), {})
	if _speelt.has(id) or not d.is_empty() and d["bezig"]: return           # een ander grapje heeft dit ding al vast
	var derde := false
	_lokt.erase(id)
	if telt:
		var sleutel := "%s/%s" % [plek["id"], id]
		_keren[sleutel] = int(_keren.get(sleutel, 0)) + 1
		derde = g.has("derde") and _keren[sleutel] % 3 == 0
	_speelt[id] = true
	if not d.is_empty():
		if d.has("wiebel"): d["wiebel"].kill()
		_plaats(d)
		d["bezig"] = true
	if not derde or not g["derde"][0].has("geluid"): Geluid.speel(str(g.get("geluid", "")))
	var zin := str(g.get("derde_zin" if derde else "zin", ""))
	if zin != "": zeg(zin, _vlak_ding(id), "%s_%s%s" % [plek["id"], id, "_derde" if derde else ""])
	for stap: Dictionary in g["derde" if derde else "doet"]: await _stap(stap, d, id)
	if not d.is_empty():
		if not d["s"].visible: await _wacht(1200)        # wat weg is, komt vanzelf terug: anders is het maar een keer leuk
		await _terug(d)
		d["bezig"] = false
		_beeld_nu(d)
	_speelt.erase(id)
	if telt and _lok(g): _wiebel(id)
	grapje_klaar.emit(id)

## Is de verrassing aan de beurt? Dan gaat het ding wiebelen.
func _lok(g: Dictionary) -> bool:
	if not g.has("derde") or int(_keren.get("%s/%s" % [plek["id"], g["id"]], 0)) % 3 != 2: return false
	_lokt[g["id"]] = [randf_range(LOKT[0], LOKT[1]), LOKT_KEER]
	return true

## Een klein sprongetje en een schitering: hier zit nog iets in.
func _wiebel(id: String) -> void:
	_lokt[id] = [randf_range(LOKT[0], LOKT[1]), _lokt[id][1] - 1]
	if _lokt[id][1] <= 0: _lokt.erase(id)
	var r := _vlak_ding(id, false).intersection(Rect2(_cam, 0.0, _zicht(), HOOG))
	if r.get_area() < 100.0: r = _vlak_ding(id)          # een ding van een pixel: het echte plaatje zit in de achtergrond
	if not r.has_area(): return
	_deel.glans((r.position + r.size * Vector2(randf_range(0.3, 0.7), randf_range(0.2, 0.5))).round())
	var d: Dictionary = _dingen.get(_grapje_van(id).get("ding", ""), {})
	if Hoofd.rust or d.is_empty() or d["bezig"]: return
	_schok(d)

func _stap(stap: Dictionary, d: Dictionary, id: String) -> void:
	var ms := float(stap.get("ms", 0))
	if stap.has("deeltjes"):
		var r := _vlak_ding(id, false)
		_deel.strooi(str(stap["deeltjes"]), r.position + r.size * Vector2(0.5, 0.35), int(stap.get("aantal", 8)), r.size.x * 0.3)
	if stap.has("geluid"): Geluid.speel(str(stap["geluid"]))
	if stap.has("wacht"): ms = float(stap["wacht"])
	if not d.is_empty():
		if stap.has("beeld"): _beeld(d, str(stap["beeld"]))
		if stap.has("weg"):
			d["s"].visible = false
			_deel.strooi("stof", d["px"] + d["schuif"], 6, 10.0)
		if stap.has("terug"):
			await _terug(d)
			return
		if Hoofd.rust:
			if stap.has("schuif"): d["schuif"] += Vector2(stap["schuif"][0], stap["schuif"][1])
			return
		if stap.has("hop"):
			await _beweeg(d, ms if ms > 0.0 else 170.0 + 11.0 * absf(stap["hop"]), func(t: float) -> Vector2: return Vector2(0.0, -4.0 * t * (1.0 - t) * stap["hop"]))
			return
		if stap.has("schud"):
			await _beweeg(d, ms if ms > 0.0 else 320.0, func(t: float) -> Vector2: return Vector2(roundf(sin(t * TAU * 3.0) * stap["schud"] * (1.0 - t * 0.5)), 0.0))
			return
		if stap.has("schuif"):
			var van: Vector2 = d["schuif"]
			var naar := van + Vector2(stap["schuif"][0], stap["schuif"][1])
			await _beweeg(d, ms if ms > 0.0 else 300.0, func(t: float) -> Vector2: return (naar - van) * smoothstep(0.0, 1.0, t))
			d["schuif"] = naar
			_plaats(d)
			return
	if ms > 0.0: await _wacht(ms)

func _beweeg(d: Dictionary, ms: float, baan: Callable) -> void:
	var t := create_tween()
	t.tween_method(func(deel: float) -> void: _plaats(d, baan.call(deel)), 0.0, 1.0, ms / 1000.0)
	await t.finished
	_plaats(d)

func _plaats(d: Dictionary, erbij := Vector2.ZERO) -> void:
	d["s"].position = (d["px"] + d["schuif"] + erbij).round()

func _terug(d: Dictionary) -> void:
	var s: Sprite2D = d["s"]
	if d["schuif"] != Vector2.ZERO and s.visible and not Hoofd.rust:
		var van: Vector2 = d["schuif"]
		await _beweeg(d, clampf(van.length() * 14.0, 160.0, 700.0), func(t: float) -> Vector2: return -van * smoothstep(0.0, 1.0, t))
	d["schuif"] = Vector2.ZERO
	_plaats(d)
	if not s.visible:
		s.visible = true
		if not Hoofd.rust:
			s.self_modulate.a = 0.0
			create_tween().tween_property(s, "self_modulate:a", 1.0, 0.3)

## Een ballonnetje bij een vlak op het beeld (kunstpixels). Gaat vanzelf weg, als ook een rustige lezer het uit heeft.
func zeg(tekst: String, bij: Rect2, stem := "") -> void:
	if _ballon != null: _ballon.queue_free()
	var b := Ballon.maak(tekst, 0.5, false)
	_ballon = b
	var breed := minf(size.x - 24.0, Stijl.LEES.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, Stijl.MAAT_DIER).x + 36.0)
	b.custom_minimum_size.x = breed
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.add_child(b)
	b.size = Vector2(breed, 0.0)
	var r := _naar_scherm(bij)
	var midden := clampf(r.get_center().x, 24.0, size.x - 24.0)
	b.position = Vector2(clampf(midden - breed * 0.5, 12.0, size.x - 12.0 - breed), 0.0)
	b.punt = clampf((midden - b.position.x) / breed, 0.08, 0.92)
	Geluid.stem(stem)
	if Hoofd.rust: await get_tree().process_frame       # een label met afbreken weet zijn hoogte pas een beeld later
	else:
		b.modulate.a = 0.0
		if not await _wacht(20) or not is_instance_valid(b): return
	if not is_instance_valid(b): return
	b.reset_size()
	b.boven = r.position.y - b.size.y - 12.0 < veilig().position.y + 4.0
	b.position.y = r.end.y + 12.0 if b.boven else r.position.y - b.size.y - 12.0
	b.modulate.a = 1.0
	if not await _wacht(1500.0 + 1000.0 * tekst.split(" ").size()) or not is_instance_valid(b): return
	b.queue_free()
	if _ballon == b: _ballon = null

# ------------------------------------------------------------------ spullen

## Een voorwerp springt op en vliegt met een boog naar de tas. Ook te roepen vanuit het verhaal.
func pak(id: String) -> void:
	if not _ligt.has(id): return
	var v: Dictionary = _ligt[id]
	_ligt.erase(id)
	v["schaduw"].queue_free()
	var s: Sprite2D = v["s"]
	if Hoofd.rust:
		s.queue_free()
		Staat.pak(id)
		gepakt.emit(id)
		return
	_vlucht[id] = true
	var lint: bool = v["plaat"].begins_with("lint")      # een lintje heeft zijn eigen deuntje, dat komt van het verhaal
	Geluid.speel("plop" if lint else "vondst")
	_deel.strooi("ster", _vlak_ligt(v).get_center(), 7, 10.0)
	var van: Vector2 = _raam.position + _toneel.transform * s.position
	s.reparent(_over, false)
	s.material = null
	s.z_index = 0
	s.scale = Vector2(_f, _f)
	s.position = van
	var top := van + Vector2(0.0, -30.0 * _f)
	var t := create_tween()
	t.tween_property(s, "position", top, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.12)
	var klein := Platen.plaat("gemeen", "tas/" + v["plaat"]) if Platen.heeft("gemeen", "tas/" + v["plaat"]) else null
	t.tween_callback(func() -> void:
		if klein == null: return
		s.texture = klein.tex
		s.offset = klein.schuif
		s.position.y -= 10.0 * _f)
	t.tween_method(func(deel: float) -> void:
		var naar := _tas_punt()
		var a := top + Vector2(0.0, -10.0 * _f)
		var hoog := Vector2((a.x + naar.x) * 0.5, minf(a.y, naar.y) - 70.0)
		s.position = a.lerp(hoog, deel).lerp(hoog.lerp(naar, deel), deel)
		s.scale = Vector2.ONE * _f * lerpf(1.0, 0.7, deel), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	s.queue_free()
	_vlucht.erase(id)
	Staat.pak(id)
	Geluid.speel("tas_in")
	gepakt.emit(id)

func _tas_punt() -> Vector2:
	for n in get_tree().get_nodes_in_group("tas_doel"):
		if n is Control and n.is_visible_in_tree(): return n.get_global_rect().get_center() - global_position
	var o := onder()
	return Vector2(size.x - 44.0, o.get_center().y if o.size.y > 40.0 else size.y - 40.0)

# ------------------------------------------------------------------ vlakken

func _naar_px(p: Vector2) -> Vector2:
	return _toneel.transform.affine_inverse() * (p - _raam.position)

func _naar_scherm(r: Rect2) -> Rect2:
	var q := _toneel.transform * r
	q.position += _raam.position
	return q

func _vlak_ligt(v: Dictionary) -> Rect2:
	var s: Sprite2D = v["s"]
	return Rect2(v["px"] + s.offset, s.texture.get_size() if s.texture != null else Vector2(20, 20))

## Het vlak van een grapje of een los ding, in kunstpixels. Zonder `vlak` uit plek.json telt de plaat zoals die nu staat.
func _vlak_ding(id: String, tikvlak := true) -> Rect2:
	var g := _grapje_van(id)
	if g.has("vlak") and (tikvlak or not _dingen.has(g.get("ding", ""))): return Rect2(g["vlak"][0], g["vlak"][1], g["vlak"][2], g["vlak"][3])
	var d: Dictionary = _dingen.get(g.get("ding", id), {})
	if d.is_empty(): return Rect2()
	var s: Sprite2D = d["s"]
	return Rect2(d["px"] + d["schuif"] + s.offset, s.texture.get_size() if s.texture != null else Vector2.ZERO)

func vlakken() -> Dictionary:
	var uit := {}
	if plek.is_empty(): return uit
	for u: Dictionary in plek.get("uitgangen", []): _erbij(uit, "uitgang:" + u["id"], Rect2(u["vlak"][0], u["vlak"][1], u["vlak"][2], u["vlak"][3]))
	for g: Dictionary in plek.get("grapjes", []): _erbij(uit, "ding:" + g["id"], _vlak_ding(g["id"]))
	for id: String in _tikbaar(): if _dingen.has(id): _erbij(uit, "ding:" + id, _vlak_ding(id))
	for id: String in _dieren: _erbij(uit, "dier:" + id, _dieren[id].vlak().grow_individual(-6, -4, -6, 0))
	for id: String in _ligt: _erbij(uit, "voorwerp:" + id, _vlak_ligt(_ligt[id]))
	for k: String in _schuif: if _schuif[k].visible: uit["schuif:" + k] = _schuif[k].get_rect().grow(8.0)
	return uit

## Ruim genoeg voor een kindervinger, en alleen het deel dat te zien is.
func _erbij(uit: Dictionary, id: String, r: Rect2) -> void:
	if not r.has_area(): return
	r = r.grow_individual(maxf(2.0, (TIK - r.size.x) * 0.5), maxf(2.0, (TIK - r.size.y) * 0.5), maxf(2.0, (TIK - r.size.x) * 0.5), maxf(2.0, (TIK - r.size.y) * 0.5))
	var v := _naar_scherm(r).intersection(_raam.get_rect())
	if v.size.x > 12.0 and v.size.y > 12.0: uit[id] = v

func stand() -> Dictionary:
	var l := _leider()
	return {"plek": plek.get("id", ""), "avond": avond, "loopt": _dieren.values().any(func(n: Node2D) -> bool: return n.loopt()),
		"speler": [roundf(l.voxel.x), roundf(l.voxel.y)] if l != null else [], "ligt": _ligt.keys(), "grapjes": _speelt.keys(),
		"leven": _leven.stand() if _leven != null else {}}

# ------------------------------------------------------------------ kleine dingen

## Een voet van de speler komt neer. Niet door een grapje of een blad heen.
func _stap_geluid() -> void:
	var nu := Time.get_ticks_msec()
	if nu - _stap_ms < STAP_MS or not _speelt.is_empty() or Hoofd.nu != null and Hoofd.nu.blad() != null: return
	_stap_ms = nu
	Geluid.stap()

## Wacht op de eigen klok; false als dat niet meer hoeft. Een tween gaat met dit scherm mee weg, een timer van de boom niet.
func _wacht(ms: float) -> bool:
	if not is_inside_tree(): return false
	if Hoofd.rust: return true
	var t := create_tween()
	t.tween_interval(ms / 1000.0)
	await t.finished
	return true

func _zet_pijl(u: Dictionary) -> void:
	if u.get("naar", "") == "": return
	var v: Array = u["vlak"]
	var r := Rect2(v[0], v[1], v[2], v[3])
	var kant := str(u.get("richting", "achter"))
	var s := Sprite2D.new()
	var wijst: Vector2 = {"links": Vector2.LEFT, "rechts": Vector2.RIGHT, "voor": Vector2.DOWN, "deur": Vector2.DOWN}.get(kant, Vector2.UP)
	if not _pijl_kas.has(wijst):                          # tekenen kost op een telefoon tientallen ms: een keer is genoeg
		var beeld := _pijl_beeld()
		if wijst.y != 0.0: beeld.rotate_90(CLOCKWISE if wijst.y > 0.0 else COUNTERCLOCKWISE)
		elif wijst.x < 0.0: beeld.flip_x()
		_pijl_kas[wijst] = ImageTexture.create_from_image(beeld)
	s.texture = _pijl_kas[wijst]
	s.centered = false
	s.offset = -(s.texture.get_size() * 0.5).floor()
	var px := r.get_center()
	match kant:
		"links": px.x = r.position.x + 14.0
		"rechts": px.x = r.end.x - 14.0
		"voor": px.y = r.end.y - 14.0
		"deur": px.y = clampf(Platen.op_plek(plek, u["loop"][0], u["loop"][1]).y - 62.0, r.position.y + 2.0, r.end.y - 14.0)      # boven de deur
	s.set_meta("px", px.round())
	s.set_meta("wijst", wijst)
	s.position = px.round()
	s.z_index = VOOR + 4
	if _dicht(u): s.modulate.a = 0.5
	_toneel.add_child(s)
	_pijlen[u["id"]] = s

## Een dikke gele pijl naar rechts, met een donker randje en daaromheen een licht: zo valt hij op gras en op zand op.
static func _pijl_beeld() -> Image:
	const B := 24
	var in_ := func(x: int, y: int) -> bool: return (x >= 0 and x < 10 and absi(y) <= 3) or (x >= 10 and x <= 19 and absi(y) <= 19 - x)
	var bij := func(x: int, y: int, ver: int) -> bool:
		for a in range(-ver, ver + 1):
			for b in range(-ver, ver + 1): if absi(a) + absi(b) <= ver and in_.call(x + a, y + b): return true
		return false
	var img := Image.create_empty(B, B, false, Image.FORMAT_RGBA8)
	for py in B:
		for px in B:
			var x := px - 2
			var y := py - 12
			if in_.call(x, y): img.set_pixel(px, py, Color("fff3c4") if not in_.call(x, y - 1) else (Color("eab04c") if not in_.call(x, y + 2) else Color("ffd668")))
			elif bij.call(x, y, 1): img.set_pixel(px, py, Stijl.INKT)
			elif bij.call(x, y, 2): img.set_pixel(px, py, Stijl.PAPIER)
	return img

## Het haakje aan de rand: hier is nog meer te zien.
static func _maak_haak(links: bool) -> Texture2D:
	var rijen := [
		"...RRRRRRR...", ".RRPPPPPPPRR.", ".RPPPiiPPPPR.", "RPPPPiiiPPPPR", "RPPPPPiiiPPPR", "RPPPPPPiiiPPR",
		"RPPPPPiiiPPPR", "RPPPPiiiPPPPR", ".RPPPiiPPPPR.", ".RRPPPPPPPRR.", "...RRRRRRR..."]
	if links: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	return Dier.teken(rijen, {"R": Stijl.RAND, "P": Stijl.PAPIER, "i": Stijl.INKT})

## De naam van een ding, even boven het ding.
func _naamkaart(tekst: String, bij: Rect2) -> void:
	if Hoofd.rust: return
	var b := PanelContainer.new()
	b.theme_type_variation = "Kaart"
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Label.new()
	t.text = tekst
	b.add_child(t)
	_over.add_child(b)
	b.reset_size()
	var r := _naar_scherm(bij)
	b.position.x = clampf(r.get_center().x - b.size.x * 0.5, 8.0, size.x - 8.0 - b.size.x)
	b.position.y = maxf(veilig().position.y + 62.0, r.position.y - b.size.y - 6.0)
	var w := create_tween()
	w.tween_property(b, "position:y", b.position.y - 6.0, 0.12)
	w.tween_interval(1.4)
	w.tween_property(b, "modulate:a", 0.0, 0.2)
	w.tween_callback(b.queue_free)

## Het naambord bij het binnenkomen.
func _naambord() -> void:
	var b := PanelContainer.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Label.new()
	t.text = str(plek.get("naam", ""))
	b.add_child(t)
	_over.add_child(b)
	b.reset_size()
	b.position = Vector2(roundf((size.x - b.size.x) * 0.5), -b.size.y - 4.0)
	var y := veilig().position.y + 62.0                   # onder de knoppen van het paneel
	var w := create_tween()
	w.tween_property(b, "position:y", y, 0.3).set_delay(0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_interval(1.9)
	w.tween_property(b, "position:y", -b.size.y - 4.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	w.tween_callback(b.queue_free)
