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
##       "geen_pijl": ["hol"],                         # uitgangen waar nu geen pijl bij staat: het is er te donker
##       "dicht": ["ladder"], "avond": false,          # uitgangen waar je blijft staan (een plek die er niet is, is vanzelf dicht)
##       "jaargetijde": "herfst", "weer": "buien", "leven": true,       # klein leven en weer: zie leven.gd en weer.gd; "leven": false = geen
##       "tijd": afl.tijd(plek), "dracht": afl.dracht(plek), "gesprekje": afl.gesprekje(plek),      # aflevering 2 en verder, zie "voor de regie"
##       "zinnen": {"put": {"zin": "...", "derde_zin": "..."}}})       # een andere zin bij een klikgrapje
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
## Een staande tablet is zelf 3 bij 4: daar vult het toneel het hele scherm en ligt het paneel over de onderrand. Dan schuift het toneel zoveel omhoog dat
## alles wat te tikken is, en waar je kunt staan, in beeld is (`_zak`); loop je naar een rand, dan schuift het mee.

signal getikt(ding_id: String)
signal grapje_klaar(ding_id: String)
signal uitgang(id: String)
signal aangekomen(staplek: String)
signal dier_getikt(id: String)          ## ook "speler" en "maatje"
signal gepakt(id: String)
signal gebruikt(voorwerp: String, doel: String)
signal gesprekje_getikt(id: String)     ## het wolkje tussen twee bewoners (formaat 2)

const Dier := preload("res://schermen/wereld/dier.gd")
const Vloer := preload("res://schermen/wereld/vloer.gd")
const Deeltjes := preload("res://schermen/wereld/deeltjes.gd")
const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")
const Poollicht := preload("res://schermen/wereld/poollicht.gd")
const Woordwolkjes := preload("res://schermen/wereld/woordwolkjes.gd")
const Praatwolk := preload("res://schermen/wereld/praatwolk.gd")

const VOOR := Dier.VOOR            ## z_index van voor.png
const BREED := 270.0
const HOOG := 360.0
const KNOPPEN := 62.0              ## eenheden: zo hoog is de rij knoppen boven in beeld; daar ligt geen ballonnetje overheen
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
const VLOEI := 1.2                 ## s waarin een ander jaargetijde of licht invloeit
const GOLF := 2.4                  ## s waarin een nieuwe kleur blad van links naar rechts loopt
const GLOED_S := 1.6                ## s van de ene trede van de zonsopgang naar de volgende
const GLOED_KLEUR := Color(1.16, 1.07, 1.0)      ## zo warm is het als de zon er bijna is
const LAMP := 58.0                 ## kunstpixels: zo groot is het rondje licht van een lampje in de nacht
const LAMP_SLAAP := 42.0           ## en dat om wie er slaapt
const LAMP_MAATJE := 34.0          ## het maatje loopt net buiten het licht van je eigen dier: hij heeft er zelf een, een kleintje
const LAMPEN := 10                 ## meer rondjes licht tegelijk kent avond.gdshader niet: hoogstens vijf dieren, en dan de dingen
const ROL_S := 2.6                 ## s waarin het eerste zonlicht over de plek rolt
## Hooi, stro en goud hebben toevallig een kleur van lamplicht (avond.gdshader, GLOEI). In de avond valt dat niet op; in de nacht zouden er losse streepjes blijven branden.
const DOF: Array[String] = ["hooiwagen", "molenslak", "was", "schoof", "stroman", "bonentent", "vliegers", "bed", "troon", "harnas", "kuiken", "klompen", "windhaan", "vlinder", "raderen"]
const LAMP_BLOEM := 34.0           ## het licht van een bloem die de draak blaast
const WAKKER_NA := 2.1             ## s dat je nog ligt te slapen als je op een staplek met een hoogte binnenkomt (het bed)
const STAP_MS := 270               ## hoogstens zo vaak een voetstap; vaker klinkt als getik

static var _keren := {}            ## "<plek>/<grapje>" -> hoe vaak het al speelde
static var _pijl_kas := {}         ## richting -> Texture2D
static var _alle := {}             ## alle plekken die er zijn; index.json lezen kost tijd

var plek := {}
var avond := false                 ## is de avondplaat in beeld (ook 's nachts)
var licht := "dag"                 ## wat er gevraagd is: dag avond nacht, poollicht (avond, met dansend licht in de lucht), gloed_1 tot gloed_4 (nacht, en de zon komt op)
var gloed := 0.0                   ## 0 tot 1: zo ver is de zon al op (weer.gd kleurt het toneel ermee)
var gegevens := {}

var _raam := Control.new()         ## snijdt af wat buiten de plaat steekt
var _kader := Control.new()        ## en in het boek ook wat van dichtbij buiten de linkerbladzij steekt
var _toneel := Node2D.new()
var _over := Control.new()         ## ballonnen en vliegende spullen
var _fond := ColorRect.new()       ## papier; onder het toneel komt ui/paneel.gd eroverheen
var _lijst := ColorRect.new()      ## een streep onder het toneel
var _stof := ColorRect.new()       ## ligt de tas over het toneel en schuift dat er toch bovenuit, dan is wat overblijft van dezelfde stof als de tas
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
var _verfkas := {}                 ## vel -> het materiaal dat daarbij hoort, voor het licht en de kleur van nu
var _vellen: Array[String] = []    ## waar beeldjes staan die later bij deze plek kwamen
var _kleur := ""                   ## van blad en bloesem: dof goud rood roze, "" = zoals gebakken
var _kleur_was := ""               ## tijdens een golf: de kleur rechts daarvan
var _golf: Tween
var _los_blad: ShaderMaterial      ## voor blaadjes die vallen of opwaaien, in de gekozen kleur; null = zoals ze zijn
var _lampjes: Array[String] = []   ## wie een lampje bij zich heeft
var _rol: Tween                    ## het licht rolt nu over de plek
var _praatwolk: Praatwolk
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
var _wacht_op_lezen: Ballon        ## een klikzin die het verhaal laat zeggen: een tik en het gaat verder
var _roept := ""                   ## het ding dat uit zichzelf iets roept, terwijl het kind gewoon rondloopt
var _in_hand := ""
var _spreker := ""                 ## het dier dat boven een blad uit moet komen
var _til := 0.0                    ## eenheden die het toneel daarvoor omhoog is
var _vrij_tot := INF               ## tot deze hoogte (eenheden) ligt er niets over het toneel; het paneel zegt het (zet_vrij)
var _ballon_tot := INF             ## zegt het maatje iets, dan ligt zijn ballon ook nog over het toneel: tot hier (zet_vrij)
var _zak := 0.0                    ## eenheden die het toneel omhoog is omdat het hoger is dan dat
var _zak_hand := -1.0              ## zoveel rijen omhoog omdat het kind het toneel zelf verschoof, tot het weer gaat lopen; -1 = niet
var _zak_rand := Vector3(0, 0, -INF)      ## de hoogste en de laagste rij die in beeld moet blijven, en wanneer dat uitgezocht is (_tijd)
var _vorm: Speelvorm               ## een speelvorm die hier speelt (dekt = false)
var _zoom := Vector3(1, 0, 1)      ## hoe groot nu, welke x (kunstpixels) dan midden in beeld komt, en hoe groot het wordt
var _mik := 0.0                     ## x waar de camera van dichtbij naartoe rijdt
var _nabij := Vector2(-1, 1)       ## van dichtbij: welke y (kunstpixels) midden in beeld komt, of -1 = de bovenrand blijft liggen; en hoe groot het wordt
var _beeft := []                   ## [hoe ver, s, s geleden]
var _bios := Vector2.ZERO          ## een groot moment: hoe donker het nu onder het toneel is, en hoe donker het wordt (0 of 1)
var _rolt := 0.0                   ## zo ver is het eerste zonlicht al over de plek: 0 tot 1
var _leven: Leven                  ## kleine beestjes en het weer (leven.gd); null = niet hier

# ------------------------------------------------------------------ opbouwen

func bladzij() -> String: return "links"

func begin(g: Dictionary) -> void:
	gegevens = g
	var id := str(g.get("plek", Staat.plek))
	if g.has("tijd"):
		Platen.zet_jaar(str(g["tijd"].get("jaar", "")))      # hier pas: het vorige scherm is nu weg
		g["weer"] = g["tijd"].get("weer", "")
	plek = _wat_er_is(Platen.plek(id))
	if plek.is_empty():
		push_error("wereld: plek '%s' bestaat niet" % id)
		return
	Staat.plek = id
	_vloer = Vloer.new(plek)
	_stof.color = Paneel.DOEK
	for c: Control in [_fond, _stof, _kader, _lijst, _over]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_raam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kader.add_child(_raam)
	_kader.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fond.color = Stijl.PAPIER
	_fond.draw.connect(_teken_bios)
	_lijst.color = Stijl.RAND
	_over.z_index = VOOR + 60                            # boven de dingen; die hebben zelf een hoge z_index
	_raam.clip_contents = true
	_raam.add_child(_toneel)
	_achter = _plaat(0)
	_voor = _plaat(VOOR)
	for d: Dictionary in plek.get("dingen", []): _maak_ding(d)
	_deel.z_index = VOOR + 6
	_toneel.add_child(_deel)
	for u: Dictionary in plek.get("uitgangen", []): _zet_pijl(u)
	licht = str(g["tijd"].get("licht", "dag")) if g.has("tijd") else "avond" if g.get("avond", false) else "dag"
	_kleur = str(g["tijd"].get("kleur", "")) if g.has("tijd") else ""
	if donkerte() == "nacht": _lampjes.assign(["speler"])
	gloed = _gloed_doel()
	_schilder()
	var toestanden: Dictionary = g.get("toestanden", {})     # nu pas: _schilder zoekt uit in welke vellen de beeldjes staan
	for t: String in toestanden: zet_beeld(t, str(toestanden[t].get("beeld", "")), bool(toestanden[t].get("lus", false)))
	for d: Dictionary in g.get("dieren", []): zet_dier(d)
	for v: Dictionary in g.get("voorwerpen", []): leg_neer(v)
	for gr: Dictionary in plek.get("grapjes", []): _lok(gr)
	resized.connect(_leg)
	_kader.clip_contents = Hoofd.boek
	Hoofd.nu.gedraaid.connect(_op_draaien)
	_leg()                                               # eerst de maat, dan pas kan de camera iemand opzoeken
	_kom_binnen(str(g.get("van", "")), str(g.get("staplek", "speler")))
	if g.get("straks", false): for id_: String in ["speler", "maatje"]: if _dieren.has(id_): _dieren[id_].visible = false      # ze komen zo pas aan, op de slee (stap `zit`)
	Platen.vergeet_dieren(_dieren.values().map(func(n: Node2D) -> String: return n.plaat))
	_vlug = false
	_cam = _cam_doel
	_zak = _zak_doel()
	_zet_camera()
	Geluid.sfeer(str(plek.get("geluid", "")))
	Geluid.galm = bool(plek.get("galm", false))
	_leven = Leven.leg(self)
	Sterrenbeeld.leg(self)
	Poollicht.leg(self)
	Woordwolkjes.leg(self)
	zet_gesprekje(g.get("gesprekje", {}))
	if not Hoofd.rust and Verhaal.nu == null: _naambord()       # in een verhaal zegt het onderpaneel al waar je bent

## Wat er in latere afleveringen bij staat (Platen.leg_erbij) kan een `als` of een `van` hebben, en een beeld als "sneeuwdier/{dier.1#}". Dat wordt
## bekeken bij het binnenkomen en blijft dan zo: niets verdwijnt onder je neus (moet dat wel, dan een toestand). Aan een gewone plek verandert hier niets.
func _wat_er_is(p: Dictionary) -> Dictionary:
	var uit := p
	var weg := {}
	for soort: String in ["dingen", "grapjes", "uitgangen", "verstop"]:
		var alle: Array = p.get(soort, [])
		var over := alle.filter(func(q: Dictionary) -> bool: return _er_nu(q) and not weg.has(q.get("ding", "")))
		if soort == "dingen":
			for q: Dictionary in alle: weg[q["id"]] = true
			for q: Dictionary in over: weg.erase(q["id"])
			var eerst := {}                              # twee met hetzelfde id: die met een `als` die klopt gaat voor
			for q: Dictionary in over: if q.has("als") and not eerst.has(q["id"]): eerst[q["id"]] = q
			if not eerst.is_empty(): over = over.filter(func(q: Dictionary) -> bool: return is_same(eerst.get(q["id"], q), q))
			for q: Dictionary in over: if q.has("blok"): uit = uit.merged({"blok": uit.get("blok", []) + [q["blok"]]}, true)
			if over.any(func(q: Dictionary) -> bool: return not q.has("plaat") or not q.has("y")):
				over = over.map(func(q: Dictionary) -> Dictionary: return {"plaat": q["beeld"][0], "y": 0}.merged(q, true) if not (q.has("plaat") and q.has("y")) else q)      # wat een schrijver opgaf mag korter: id, atlas, beeld, x en z
		if Platen.heeft_erbij(str(p.get("id", ""))): over = Dal.vul_alles(over)      # nu pas: wat het kind net koos (het sneeuwdier) staat er bij het volgende bezoek
		if over != alle: uit = uit.merged({soort: over}, true)
	for q: Dictionary in p.get("blok_als", []): if _er_nu(q): uit = uit.merged({"blok": uit.get("blok", []) + [q["blok"]]}, true)
	return uit

func _er_nu(q: Dictionary) -> bool:
	if q.has("van") and int(q["van"]) > Dal.nummer(): return false
	if q.has("naar") and Verhaal.nu != null and Verhaal.nu.afl != null and Verhaal.nu.afl.verdwenen(str(q["naar"])): return false      # de heg is weggereden: dan ook geen pijl erheen
	return not q.has("als") or Verhaal.nu == null or Verhaal.nu.afl == null or Verhaal.nu.afl.klopt(q["als"])

func _maak_ding(d: Dictionary) -> void:
	var s := Sprite2D.new()
	s.centered = false
	s.z_index = 0 if d.get("ver", false) else Dier.laag(Platen.diepte(d["x"], d["z"], d.get("d", 0)))
	_toneel.add_child(s)
	_dingen[d["id"]] = {"g": d, "s": s, "px": Platen.op_plek(plek, d["x"], d["z"], d["y"]), "schuif": Vector2.ZERO, "bezig": false,
		"lus": d["beeld"] if d.get("lus", false) else [d["plaat"]], "ms": maxf(30.0, d.get("ms", 200))}
	s.position = _dingen[d["id"]]["px"]

func _exit_tree() -> void:
	for id: String in _vlucht: Staat.pak(id)            # weg terwijl het nog vloog: het zit wel in de tas
	_vlucht.clear()
	# een andere plek: het beeld van deze mag uit het geheugen
	if not plek.is_empty() and Staat.plek != plek["id"] and FileAccess.file_exists("res://plekken/%s/plek.json" % plek["id"]): Platen.vergeet(plek["id"])
	if _vooruit != "" and Staat.plek != _vooruit: Platen.vergeet(_vooruit)
	# de volgende plek heeft haar eigen sfeer dan al aangezet
	if Hoofd.nu == null or Hoofd.nu.scherm == self or Hoofd.nu.scherm == null or Hoofd.nu.scherm.get_script() != get_script():
		Geluid.sfeer("")
		Geluid.galm = false

func _plaat(z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.z_index = z
	_toneel.add_child(s)
	return s

## Kleedt alles wat er staat voor het licht, het jaargetijde en de kleur van nu.
func _schilder() -> void:
	var hoe := donkerte()
	var donker := Platen.beeld(plek["id"], "avond") if hoe != "dag" else null
	avond = donker != null
	_achter.texture = donker if avond else Platen.beeld(plek["id"])
	_voor.texture = Platen.beeld(plek["id"], "voor")
	_materialen.clear()
	_verfkas.clear()
	_materiaal = Avondlicht.materiaal(plek, false, 0.0, hoe) if avond else null
	_materiaal_ding = Avondlicht.materiaal(plek, true, 0.0, hoe) if avond else null
	_materiaal_dier = Avondlicht.materiaal(plek, false, 0.5, hoe) if avond else null
	if avond: _materialen.append_array([_materiaal, _materiaal_ding, _materiaal_dier])
	_los_blad = null
	if _kleur != "" or _kleur_was != "":                 # het vel zelf is het masker: alles daarop is blad
		_los_blad = Avondlicht.met_blad(Avondlicht.materiaal(plek, false, 0.0, "dag"), Platen._textuur("res://beeld/leven.png"), _kleur, _kleur_was)
		_materialen.append(_los_blad)
	_deel.zet_blad(_los_blad)
	if _leven != null: _leven.weer.zet_blad(_los_blad)
	_achter.material = _verf(_eigen("achter"), avond)
	_voor.material = _verf(_eigen("voor"), false, _materiaal)
	_vellen.clear()
	var later := range(3, mini(Dal.nummer(), 9) + 1).map(func(nr: int) -> String: return "dal%d" % nr)      # wat blijft heeft per aflevering een eigen vel
	for v: String in Platen._vellen_erbij(plek["id"]) + ["dal", "afl%d" % Dal.nummer()] + later: if not "res://beeld/" + v in _vellen and not Platen._atlas("res://beeld/" + v).is_empty(): _vellen.append("res://beeld/" + v)
	for id: String in _dingen: _dingen[id]["licht"] = _licht_van(_dingen[id]["g"])
	_zet_licht()
	for id: String in _dingen: _beeld_nu(_dingen[id], true)
	for id: String in _dieren: _dieren[id].zet_materiaal(_materiaal_dier)
	for id: String in _ligt: _ligt[id]["s"].material = _materiaal_dier
	if gloed > 0.0: _zet_gloed()

## dag, avond of nacht: welke platen en hoe donker, ook bij poollicht en als de zon opkomt.
func donkerte() -> String:
	return "avond" if licht == "poollicht" else "nacht" if licht.begins_with("gloed") else licht

func _gloed_doel() -> float: return licht.get_slice("_", 1).to_int() / 4.0 if licht.begins_with("gloed") else 0.0

func _zet_gloed() -> void:
	for m in _materialen: Avondlicht.zet_gloed(m, gloed)
	var s: Node2D = _toneel.get_node_or_null("sterren")
	if s != null: s.modulate.a = 1.0 - gloed * 0.8

func _eigen(soort: String) -> String:
	return "res://plekken/%s/%s" % [plek["id"], soort]

## Het materiaal voor een vel. `gebakken`: het avondlicht zit er al in. null = de plaat zoals ze is.
func _verf(vel: String, gebakken := false, basis := _materiaal_ding) -> ShaderMaterial:
	var sleutel := vel + ("@" if gebakken else "") + ("~" if basis != _materiaal_ding else "")
	if _verfkas.has(sleutel): return _verfkas[sleutel]
	var masker := _masker(vel)
	var m := basis
	if not avond: m = Avondlicht.materiaal(plek, false, 0.0, "dag") if masker != null else null
	elif gebakken: m = Avondlicht.van_plaat(_materiaal_ding, Platen.beeld(plek["id"]) if vel == _eigen("achter") else null) if masker != null or donkerte() == "nacht" else null
	if masker != null: m = Avondlicht.met_blad(m, masker, _kleur, _kleur_was)
	_verfkas[sleutel] = m
	if m != null and not m in _materialen: _materialen.append(m)
	return m

## Waar op dit vel blad of bloesem zit; null = nergens, of er is geen kleur gekozen.
func _masker(vel: String) -> Texture2D:
	if _kleur == "" and _kleur_was == "" or not Platen.jaargetijde() in ["herfst", "lente", "binnensneeuw"]: return null
	var pad := "res://jaargetijden/blad%s/%s.png" % ["_lente" if Platen.jaargetijde() == "lente" else "", vel.trim_prefix("res://plekken/").trim_prefix("res://beeld/")]
	return Platen._textuur(pad)

## Het avondlicht van een ding. Geeft het zelf licht (zijn avondplaat is zijn gewone eerste beeldje), dan blijft elk beeldje helder: null.
func _licht_van(g: Dictionary) -> ShaderMaterial:
	var vel := _vel(g, g["beeld"][0])
	var m := _verf(vel) if vel != "" else _materiaal_ding
	if avond and donkerte() == "nacht" and vel != "" and DOF.any(func(n: String) -> bool: return str(g["plaat"]).begins_with(n)): m = _verf(vel, false, _materiaal)
	if not avond or not g.has("avond"): return m
	if g["avond"] == g["beeld"][0]: return null
	if not Platen._atlas(vel).has(g["avond"]): return m
	m = Avondlicht.met_plaat(m, Platen._plaat(vel, g["beeld"][0]), Platen._plaat(vel, g["avond"]))
	_materialen.append(m)
	return m

func _zet_licht() -> void:
	for m in _materialen: Avondlicht.zet_neer(m, _toneel.get_global_transform())

## Het lampje loopt mee met wie het draagt.
func _zet_lampjes() -> void:
	if donkerte() != "nacht" or not avond: return
	var waar := PackedVector4Array()
	for id in _lampjes:
		if _dieren.has(id) and _dieren[id].visible and waar.size() < 4: waar.append(Vector4(_dieren[id].voet().x, _dieren[id].voet().y - 14.0, (LAMP if not _dieren[id].slaapt() else LAMP_SLAAP) + roundf(sin(_tijd / 260.0)), 0.0))
		if id == "speler" and _dieren.has("maatje") and _dieren["maatje"].visible: waar.append(Vector4(_dieren["maatje"].voet().x, _dieren["maatje"].voet().y - 14.0, LAMP_MAATJE, 0.0))
	for id: String in _dieren:                       # de draak blaast een bloem van licht
		if waar.size() < LAMPEN and str(_dieren[id].beeld()).left(7) in ["blaastM", "blaastB"]: waar.append(Vector4(_dieren[id].voet().x + (18.0 if _dieren[id].kijkt in [0, 1] else -18.0), _dieren[id].voet().y - 18.0, LAMP_BLOEM, 0.0))
	for d: Dictionary in _dingen.values():           # een ding dat zelf licht geeft: "lampje": straal in zijn gegevens, of in een stap van zijn grapje
		var straal := maxf(float(d["g"].get("lampje", 0.0)), float(d.get("lampje", 0.0)))
		var s: Sprite2D = d["s"]
		if straal <= 0.0 or waar.size() >= LAMPEN or not s.visible or s.texture == null or s.texture.get_width() < 3 or str(d.get("naam", "")).ends_with("_uit"): continue
		var m := s.position + s.offset + s.texture.get_size() * 0.5
		waar.append(Vector4(m.x, m.y, straal + roundf(sin(_tijd / 260.0 + m.x)), 0.0))
	var n := waar.size()
	waar.resize(LAMPEN)
	for m in _materialen:
		m.set_shader_parameter("lampen", n)
		m.set_shader_parameter("lampjes", waar)

## Een staande tablet en de linkerbladzij van het boek kunnen even groot zijn: dan komt er geen `resized`.
func _op_draaien() -> void:
	_kader.clip_contents = Hoofd.boek
	_leg()

## In de tunnel zonder licht is de plaat bijna zwart, ook al is het dag. Zo donker is dan ook de bladzij; de letters zijn er nog 4,9 keer zo donker als het papier.
const AARDEDONKER := [Color(0.745, 0.73, 0.86), Color(0.31, 0.29, 0.43)]
const DIEP := {"hol": 0.5, "zolder": 0.4}      ## en hier is de avond zo donker als elders de nacht
const SCHEMER: Array[String] = ["kristalgang", "koepel"]      ## en hier schemert het altijd: er is geen aparte avondplaat
var _aarde := 0.0
func _aarde_doel() -> float:
	var d := ding("donker")
	if not d.is_empty() and not d.get("weg", false) and (d["s"] as Sprite2D).visible and not str(d.get("naam", "donker#0")) in ["", "leeg", "donker#0"]: return 1.0
	return DIEP.get(plek.get("id", ""), 0.0) if avond and gloed <= 0.0 else 0.0
## 0 = gewoon, 1 = je ziet geen poot voor ogen. Voor wie er op de bladzij praat (Gesprek.donkerte).
func aardedonker() -> float: return _aarde

## Hoe licht het boek om de plaat heen is (Boek): mee avond en nacht, donkerder in een groot moment, en warm als de zon opkomt.
func boeklicht() -> Array:
	var uit: Array = Boek.DAG if not plek.get("id", "") in SCHEMER else Boek.AVOND
	if avond:
		uit = Boek.NACHT if donkerte() == "nacht" or DIEP.has(plek["id"]) else Boek.AVOND
		var op := maxf(gloed * 0.8, _rolt if _rol != null else 0.0)
		uit = [uit[0].lerp(Color.WHITE, op), uit[1].lerp(Color.WHITE, op)]
	if _aarde_doel() >= 1.0: uit = AARDEDONKER
	if _bios.x > 0.0: uit = [uit[0].lerp(Boek.GROOT[0], _bios.x) if uit[0].r > Boek.GROOT[0].r else uit[0], uit[1].lerp(Boek.GROOT[1], _bios.x) if uit[1].r > Boek.GROOT[1].r else uit[1]]
	return uit

func _leg() -> void:
	if plek.is_empty(): return
	_f = size.x / BREED
	if HOOG * _f > size.y and size.x > size.y * 0.9:                 # een scherm op zijn kant: hele stappen, en meer van een brede plek te zien
		var s := maxf(0.01, get_viewport().get_screen_transform().x.x)
		_f = maxf(1.0, floorf(size.y * s / HOOG)) / s
	var breed := minf(plek["maat"][0], size.x / _f)
	_raam.size = Vector2(breed, HOOG) * _f
	_toneel.scale = Vector2(_f, _f)
	_cam_doel = _klem(_cam_doel)
	_cam = _klem(_cam)
	_zak_rand.z = -INF
	_zak = _zak_doel()
	for k: String in ["links", "rechts"]:
		if not _schuif.has(k):
			var t := TextureRect.new()
			t.texture = _maak_haak(k == "links")
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_over.add_child(t)
			_schuif[k] = t
		var h: TextureRect = _schuif[k]
		h.size = h.texture.get_size() * _f * (2.0 if Hoofd.boek else 1.0)
		h.position = Vector2(_raam.position.x, 0.0) + Vector2(5.0 * _f if k == "links" else _raam.size.x - h.size.x - 5.0 * _f, minf(HOOG * _f, _vrij_tot) * 0.40)
		if Hoofd.boek: h.position.y = _haak_y(h)
	_zet_camera()
	Sterrenbeeld.schuif(self)

## In het boek zijn de haakjes zo groot als de gele pijlen, en liggen ze er niet overheen: dan schuift het naar beneden of naar boven.
func _haak_y(h: Control) -> float:
	for q: float in [0.40, 0.55, 0.27, 0.70, 0.14]:
		var y := HOOG * _f * q
		var vlak := Rect2(0.0, y / _f, 1.0, h.size.y / _f).grow(16.0)
		var vrij_ := true
		for p: Node2D in _pijlen.values(): if p.get_meta("px").y > vlak.position.y and p.get_meta("px").y < vlak.end.y: vrij_ = false
		if vrij_: return y
	return HOOG * _f * 0.40

func _zicht() -> float:
	return _raam.size.x / _f

func _klem(x: float) -> float:
	return clampf(x, 0.0, maxf(0.0, plek["maat"][0] - _zicht()))

## Zoveel eenheden ligt de bovenrand van het toneel boven het scherm.
func _omhoog() -> float:
	var op := maxf(_til, _zak)
	if _nabij.x < 0.0 or _zoom.x <= 1.0: return op
	var hoog := size.y if _bios.y > 0.0 else minf(HOOG * _f, size.y)      # zonder tas is het hele scherm van het toneel
	var wil := clampf(_nabij.x * _f * _zoom.x - hoog * 0.5, 0.0, maxf(0.0, HOOG * _f * _zoom.x - hoog))
	return lerpf(op, wil, clampf((_zoom.x - 1.0) / maxf(0.01, _nabij.y - 1.0), 0.0, 1.0))

func _zet_camera() -> void:
	var s := maxf(0.01, get_viewport().get_screen_transform().x.x)
	var x := -roundf(_cam * _f * s) / s
	_toneel.position = Vector2(x, 0.0)
	if not _beeft.is_empty(): _toneel.position += (_beeft[0] * sin(_beeft[2] * TAU * 10.0) * (1.0 - _beeft[2] / _beeft[1])).round() * _f
	var breed := _raam.size.x * _zoom.x                    # van dichtbij: _zoom.y in het midden, zonder voorbij de rand te kijken
	_raam.scale = Vector2(_zoom.x, _zoom.x)
	_raam.position = Vector2(roundf((size.x - breed) * 0.5 if breed <= size.x + 0.5 else clampf(size.x * 0.5 - (_zoom.y - _cam) * _f * _zoom.x, size.x - breed, 0.0)), -roundf(_omhoog() * s) / s)
	_lijst.position = Vector2(0.0, _raam.position.y + HOOG * _f * _zoom.x)
	_lijst.size = Vector2(size.x, 2.0 * _f)
	_stof.visible = _vrij_tot < INF and _bios.x <= 0.0 and _vorm == null and _lijst.position.y < _vrij_tot
	_stof.position = _lijst.position
	_stof.size = Vector2(size.x, maxf(0.0, minf(size.y, _vrij_tot + 4.0) - _lijst.position.y))
	_zet_licht()
	if _schuif.has("links"):
		_schuif["links"].visible = _cam > 6.0
		_schuif["rechts"].visible = _cam < plek["maat"][0] - _zicht() - 6.0

## Tot hier (eenheden van boven) ligt er niets over het toneel. `ballon`: en zolang het maatje iets zegt tot hier; dan maakt het toneel plaats voor wie er staat.
func zet_vrij(y: float, ballon := INF) -> void:
	_ballon_tot = ballon
	if y == _vrij_tot: return
	_vrij_tot = y
	if not plek.is_empty(): _leg()

## Hoeveel het toneel omhoog moet als het hoger is dan de vrije ruimte: zo weinig dat het hoogste dat te tikken is in beeld blijft, en zo veel dat je
## ziet waar je kunt staan. Je eigen dier gaat voor.
func _zak_doel() -> float:
	if Hoofd.boek: return 0.0
	if _bios.y > 0.0: return maxf(0.0, HOOG * _f - size.y)      # een groot moment: er ligt geen tas, dus de lucht hoeft er niet voor weg
	var vrij := minf(size.y, _vrij_tot) / _f
	if minf(vrij, _ballon_tot / _f) >= HOOG or size.x > size.y * 0.9: return 0.0
	if _tijd - _zak_rand.z > 700.0: _zak_rand = _zoek_rand()      # de regie zet onderweg andere dingen tikbaar
	var rij := maxf(_zak_rand.x, _zak_rand.y - vrij)
	var l := _leider()
	if l != null and l.loopt(): _zak_hand = -1.0
	if _zak_hand >= 0.0: rij = _zak_hand
	elif l != null: rij = minf(maxf(rij, l.voet().y + 8.0 - vrij), l.voet().y - 52.0)
	rij = clampf(rij, 0.0, maxf(0.0, HOOG - vrij))
	if _ballon_tot < _vrij_tot and _zak_hand < 0.0:             # je ziet jezelf altijd, desnoods met een strook papier onder het toneel, zoals op een telefoon
		for n: Node2D in [l, _volger()]: if n != null: rij = maxf(rij, minf(n.voet().y + 6.0, HOOG) - _ballon_tot / _f)
	return rij * _f

## Past niet alles wat te tikken is tegelijk in beeld (een kleine tablet met de balk van de browser)? Dan mag je het toneel ook omhoog en omlaag schuiven.
func _zak_schuift() -> bool:
	var vrij := minf(size.y, _vrij_tot) / _f
	return vrij < HOOG and size.x <= size.y * 0.9 and _zak_rand.y - _zak_rand.x > vrij + 1.0

func _zoek_rand() -> Vector3:
	var hoogst := HOOG
	var laagst := 0.0
	var ding: Array = plek.get("grapjes", []).map(func(g: Dictionary) -> Rect2: return _vlak_ding(g["id"])) + _tikbaar().map(func(id: String) -> Rect2: return _vlak_ding(id))
	for r: Rect2 in ding:
		if not r.has_area(): continue
		hoogst = minf(hoogst, r.get_center().y - 10.0)
		laagst = maxf(laagst, r.get_center().y + 10.0)
	for u: Dictionary in plek.get("uitgangen", []):
		if not _pijlen.has(u["id"]): continue
		hoogst = minf(hoogst, _pijlen[u["id"]].get_meta("px").y - 15.0)
		laagst = maxf(laagst, minf(_pijlen[u["id"]].get_meta("px").y + 13.0, u["vlak"][1] + 16.0))      # een pijl naar voren schuift zelf omhoog
	for s: Array in plek.get("staan", {}).values(): laagst = maxf(laagst, Platen.op_plek(plek, s[0], s[1]).y + 8.0)
	return Vector3(hoogst, laagst, _tijd)

func _kijk_camera(px: float) -> void:
	_cam_doel = _klem(px - _zicht() * 0.5)

## De vrije ruimte onder het toneel, tot aan de veegbalk. Ligt het spel als een boek open, dan vult het toneel zijn hele bladzij en is die ruimte er niet:
## wat eronder hoort (de tas) ligt dan op de bladzij ernaast (Paneel).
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

## Het gesprek gaat over een ding dat hier staat (`zien`): dat blijft in beeld, ook als het vel hoog komt.
func _laat_zien(b: Object) -> Rect2:
	var uit := Rect2()
	if b == null or not b.has_method("vel_boven"): return uit
	for id: String in b.get("zien"):
		if not _dingen.has(id) or _dingen[id].get("weg", false) or _dingen[id]["s"].texture == null: continue
		var r := Rect2(_dingen[id]["s"].position + _dingen[id]["s"].offset, _dingen[id]["s"].texture.get_size())
		if r.size.x > 3.0: uit = r if not uit.has_area() else uit.merge(r)
	return uit

func _til_doel() -> float:
	if _vorm != null: return _vorm.til()
	if Hoofd.boek: return 0.0                               # elk blad ligt op de andere bladzij
	var b := Hoofd.nu.blad() if Hoofd.nu != null else null
	var laat := _laat_zien(b)
	if laat.has_area(): return clampf(laat.end.y * _f + 4.0 - float(b.call("vel_boven")), 0.0, maxf(0.0, laat.position.y * _f - 64.0))
	if b != null and _bios.y > 0.0 and not _dieren.has(_spreker) and _leider() != null and b.has_method("bovenkant"):      # een laag leesblad in een groot moment: op een tablet vult het toneel het scherm, en anders sta je er zelf onder
		return clampf(_leider().voet().y * _f + 14.0 - float(b.call("bovenkant")), 0.0, HOOG * _f * 0.45)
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
	if s.size() > 3 and not d.has("z"): _til_op(n, s)
	n.zet_materiaal(_materiaal_dier)
	_toneel.add_child(n)
	_dieren[id] = n
	if id == "speler": n.stapt.connect(_stap_geluid)
	n.houding = str(d.get("houding", ""))
	n.zonder_wolk = _bios.y > 0.0
	if d.get("wacht", false): n.zet_wolk(true)
	if d.has("slaapt"):
		n.zet_droom(str(d["slaapt"]))
		zet_lampje(id)                                   # in de nacht zie je ook wie er slaapt
	if d.get("lamp", false): zet_lampje(id)              # of wie zelf een lantaarn meebracht
	var stuk := str(gegevens.get("dracht", {}).get(id, ""))
	if stuk != "": n.zet_op(stuk)
	return n

## Een staplek [x, z, kijkt, y, d] ligt hoger dan de vloer (y), en `d` dichterbij dan waar hij op staat: het bed in de wagon.
func _til_op(n: Node2D, s: Array) -> void:
	n.hoogte = float(s[3])
	n.diep = float(s[4]) if s.size() > 4 else 0.0
	n.zet_neer(n.voxel)

func _staplek(naam: String) -> Array:
	return plek.get("staan", {}).get(naam, [])

## Waar de speler begint; heeft een plek die staplek niet, dan de eerste de beste.
func _begin_plek() -> Array:
	var s := _staplek("bed") if plek.get("vast", false) else []
	if s.is_empty(): s = _staplek("speler")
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
		if id != "speler": _lampjes.erase(id)
		_dieren[id].halt()
		_dieren[id].queue_free()
		_dieren.erase(id)

## Een dier op id, of "speler" / "maatje"; null als het er niet is. Zie dier.gd voor houding, doe() en kijk_naar().
func dier(id: String) -> Node2D:
	return _dieren.get(id)

## Laat een dier naar een staplek (naam) of een voxel (Vector2) lopen. true = aangekomen, false = onderweg iets anders gaan doen. Een figuur die hier niet staat
## komt van buiten binnenlopen, en met "weg" loopt hij de plek weer af.
func loop(id: String, waarheen: Variant) -> bool:
	var weg: bool = waarheen is String and waarheen == "weg"
	var deur: Array = plek.get("uitgangen", []).filter(func(q: Dictionary) -> bool: return waarheen is String and (q["id"] == waarheen or q["naar"] == waarheen)) if waarheen is String and _staplek(waarheen).is_empty() else []
	if (weg or not deur.is_empty()) and not _dieren.has(id): return false
	if weg or not deur.is_empty():                       # `loop bol bakkerij`: die deur in
		var u: Dictionary = plek["uitgangen"][0] if weg else deur[0]
		var n_: Node2D = _dieren[id]
		var pad := _route(n_, Vector2(u["loop"][0], u["loop"][1]))
		if str(u.get("richting", "")) != "deur": pad.append(_buiten(u))
		await n_.ga(pad)
		haal_weg(id)
		return true
	if not _dieren.has(id) and not _komt_binnen(id): return false
	var n: Node2D = _dieren[id]
	var doel := Vector2.ZERO
	var kijkt := -1
	if waarheen is String:
		var s := _staplek(waarheen)
		if s.is_empty(): return false
		doel = Vector2(s[0], s[1])
		kijkt = int(s[2])
	else: doel = waarheen
	if n == _leider():
		var o := _nieuw("loop")
		if waarheen is String and waarheen == "speler" and _vorm == null: _volg(Platen.op_plek(plek, doel.x, doel.y), Platen.op_plek(plek, doel.x, doel.y), o)      # naar je eigen plek: dan komt het maatje mee
	var er: bool = await n.ga(_route(n, doel))
	if er and waarheen is String:
		n.draai(kijkt)
		if _staplek(waarheen).size() > 3:
			n.voxel = doel
			_til_op(n, _staplek(waarheen))
		aangekomen.emit(waarheen)
	return er

## `loop * viersprong`: iedereen die hier staat rent die uitgang uit, op jou en het maatje na.
func loop_allen(uitgang_: String) -> void:
	var over := [0]
	var u: Dictionary = {}
	for q: Dictionary in plek.get("uitgangen", []): if q["id"] == uitgang_ or q["naar"] == uitgang_: u = q
	if u.is_empty(): return
	var deur := Vector2(u["loop"][0], u["loop"][1])
	var rij := _dieren.keys().filter(func(id: String) -> bool: return not id in ["speler", "maatje"] and _dieren[id].visible)
	rij.sort_custom(func(a: String, b: String) -> bool: return _dieren[a].voxel.distance_to(deur) < _dieren[b].voxel.distance_to(deur))      # wie er het dichtst bij staat gaat voorop
	for id: String in rij:
		over[0] += 1
		var weg := func() -> void:
			await loop(id, u["id"])
			over[0] -= 1
		weg.call()
		if not await _wacht(260.0): return
	var tot := Time.get_ticks_msec() + 6000
	while over[0] > 0 and is_inside_tree() and Time.get_ticks_msec() < tot: await get_tree().process_frame

## Een figuur uit het verhaal komt van buiten aanlopen: hij staat klaar bij de eerste uitgang, net uit beeld.
func _komt_binnen(id: String) -> bool:
	var plaat := str(PratendPortret.figuren.get(id, {}).get("plaat", ""))
	if plaat == "" or plek.get("uitgangen", []).is_empty(): return false
	var van := _buiten(plek["uitgangen"][0])
	zet_dier({"id": id, "plaat": plaat, "x": van.x, "z": van.y, "kijkt": 0})
	return true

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

## In welk vel een beeldje staat: dat van het ding zelf, of een van de vellen met wat later kwam (een nieuw beeldje voor de haan). "" = nergens.
func _vel(g: Dictionary, naam: String) -> String:
	var eigen := "res://beeld/" + str(g["atlas"]) if str(g.get("atlas", "")) != "" else _eigen("dingen")
	if Platen._atlas(eigen).has(naam): return eigen
	for v in _vellen: if Platen._atlas(v).has(naam): return v
	return ""

## Alle beeldjes van een reeks: <beeld>0, <beeld>1 ... of <beeld>#0 ...
func _reeks(g: Dictionary, beeld: String) -> Array:
	var namen: Array = []
	for tussen: String in ["", "#", "~", "_", "."]:
		while _vel(g, "%s%s%d" % [beeld, tussen, namen.size()]) != "": namen.append("%s%s%d" % [beeld, tussen, namen.size()])
		if not namen.is_empty(): break
	return namen

## Hoe een ding er vanaf nu bij staat. Met `lus` lopen de beeldjes <beeld>0, <beeld>1 ... (of <beeld>#0 ...) rond. "" = het is er nu niet.
func zet_beeld(ding: String, beeld: String, lus := false) -> void:
	if not _dingen.has(ding): return
	var d: Dictionary = _dingen[ding]
	if beeld.contains("{"): beeld = Dal.vul(beeld)
	var was_weg: bool = d.get("weg", false)
	d["weg"] = beeld == ""
	if d["weg"] or was_weg: d["s"].visible = not d["weg"]
	if d["weg"] != was_weg: _zet_blok(d)
	if d["weg"]: return
	var namen: Array = _reeks(d["g"], beeld) if lus else []
	if namen.is_empty(): namen = [beeld] if _vel(d["g"], beeld) != "" else _reeks(d["g"], beeld).slice(0, 1)      # "stronk_blad" zonder lus is stronk_blad#0
	if namen.is_empty():
		push_warning("wereld: %s heeft geen beeld '%s'" % [ding, beeld])
		return
	d["lus"] = namen
	_beeld_nu(d, true)

## Een ding met een eigen `blok` kwam of ging: waar het stond kun je nu wel (of niet) lopen.
func _zet_blok(d: Dictionary) -> void:
	if not d["g"].has("blok"): return
	var over: Array = plek["blok"].filter(func(b: Array) -> bool: return b != d["g"]["blok"])
	if not d["weg"]: over.append(d["g"]["blok"])
	if over.size() == plek["blok"].size(): return
	plek = plek.merged({"blok": over}, true)
	_vloer = Vloer.new(plek)

## Weer zoals het in plek.json of `erbij` staat.
func zet_gewoon(ding: String) -> void:
	if not _dingen.has(ding): return
	var g: Dictionary = _dingen[ding]["g"]
	zet_beeld(ding, str(g["plaat"]), false)
	if g.get("lus", false): _dingen[ding]["lus"] = g["beeld"]

func _beeld_nu(d: Dictionary, altijd := false) -> void:
	if d["bezig"] and not altijd: return
	var lus: Array = d["lus"]
	_beeld(d, lus[int(_tijd / d["ms"]) % lus.size()] if lus.size() > 1 else lus[0], altijd)

func _beeld(d: Dictionary, naam: String, altijd := false) -> void:
	if not altijd and d.get("naam", "") == naam: return
	d["naam"] = naam
	var g: Dictionary = d["g"]
	var vel := _vel(g, naam)
	var toon := naam
	var eigen: bool = avond and g.has("avond") and naam == g["beeld"][0]      # deze plaat is al avondkleurig
	if eigen: toon = g["avond"]
	elif avond and vel in _vellen and Platen._atlas(vel).has(naam + "@avond"):
		eigen = true
		toon = naam + "@avond"
	if vel == "" or not Platen._atlas(vel).has(toon): return
	var q := Platen._plaat(vel, toon)
	var s: Sprite2D = d["s"]
	if eigen: s.material = _verf(vel, true) if toon != naam else null
	else: s.material = d.get("licht") if vel == _vel(g, g["beeld"][0]) else _verf(vel)
	s.texture = q.tex
	s.offset = q.schuif

# ------------------------------------------------------------------ elk beeld

func _process(delta: float) -> void:
	if plek.is_empty(): return
	_tijd += delta * 1000.0
	if _bios != Vector2.ZERO:
		_bios.x = move_toward(_bios.x, _bios.y, delta * 2.2)
		_fond.queue_redraw()
		if _bios.x == 0.0: _lijst.color = Stijl.RAND
	_zet_wolkjes()
	_aarde = _aarde_doel() if Hoofd.rust or _tijd < 100.0 else move_toward(_aarde, _aarde_doel(), delta * 1.5)
	_leg_spreekwolk()
	for id: String in _dingen:
		var d: Dictionary = _dingen[id]
		if not d["bezig"] and d["lus"].size() > 1: _beeld_nu(d)
		if d.has("op"): _op_kop(d)
	for q: Variant in _hangt.values(): if is_instance_valid(q): q.offset.y = -roundf(q.texture.get_size().y * 0.5) + roundf(sin(_tijd / 520.0 + q.position.x * 0.05) * 2.0)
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
	var laat := _laat_zien(Hoofd.nu.blad() if Hoofd.nu != null else null).has_area() or _ligt_ernaast()
	var dicht_: Array = gegevens.get("dicht", [])                # een deur kan opengaan terwijl je ernaast staat
	var geen: Array = gegevens.get("geen_pijl", [])
	for id: String in _pijlen:
		var p: Sprite2D = _pijlen[id]
		var hier: Vector2 = p.get_meta("px")
		p.modulate.a = move_toward(p.modulate.a, 0.0 if laat or id in geen else 0.5 if id in dicht_ else p.get_meta("vol"), delta * (5.0 if laat else 1.5))      # het gaat nu om iets wat hier staat
		var onder := minf(_vrij_tot, _ballon_tot)
		if onder < INF:                                     # de tas of een ballon ligt over de onderrand: de pijl naar voren blijft erboven, en links ook boven het maatje
			hier.y = minf(hier.y, (_zak + onder - (76.0 if _vrij_tot < INF and (hier.x - _cam) * _f < 100.0 else 0.0)) / _f - 14.0)
		if _zak > 1.0 and p.get_meta("px").y > 24.0:        # schuift het toneel omhoog (Komma praat over twee regels, op een lage tablet), dan blijft een pijl bovenin te zien
			hier.y = maxf(hier.y, _zak / _f + 20.0)
		p.set_meta("hier", hier)                            # hier staat hij, en hier telt ook een tik (_wat)
		p.position = hier + p.get_meta("wijst") * hup
	if not _druk.is_empty() and _druk["wat"] == "":
		_druk["t"] += delta
		if _druk["t"] > LANG and _druk["doel"] == "":
			_druk["wat"] = "toon"
			toon_alles()
	var l := _leider()
	if l != null and l.loopt() and _vorm == null: _kijk_camera(l.voet().x)
	_let_op_zicht(delta)
	if is_instance_valid(_ballon) and not _ballon.grijs and _ballon != _wacht_op_lezen and Hoofd.nu != null and Hoofd.nu.blad() != null: _ballon.queue_free()      # een klikzin half achter een bord leest niemand
	_zet_lampjes()
	if gloed != _gloed_doel() and _rol == null:
		gloed = move_toward(gloed, _gloed_doel(), delta / GLOED_S * 0.25) if _gloed_doel() > gloed and not Hoofd.rust else _gloed_doel()
		_zet_gloed()
	if _zoom.y != _mik:
		_zoom.y = lerpf(_zoom.y, _mik, 1.0 - exp(-3.2 * delta)) if not Hoofd.rust and absf(_zoom.y - _mik) > 0.15 else _mik
		_zet_camera()
	if _zoom.x != _zoom.z or not _beeft.is_empty():
		_zoom.x = lerpf(_zoom.x, _zoom.z, 1.0 - exp(-7.0 * delta)) if not Hoofd.rust and absf(_zoom.z - _zoom.x) > 0.004 else _zoom.z
		if not _beeft.is_empty(): _beeft[2] += delta
		if not _beeft.is_empty() and _beeft[2] >= _beeft[1]: _beeft.clear()
		_zet_camera()
	var til := _til_doel()
	if absf(til - _til) > 0.3:
		_til = lerpf(_til, til, 1.0 - exp(-9.0 * delta)) if not Hoofd.rust else til
		_zet_camera()
	var zak := _zak_doel() if minf(_vrij_tot, _ballon_tot) < HOOG * _f else 0.0
	if absf(zak - _zak) > 0.3:
		_zak = lerpf(_zak, zak, 1.0 - exp(-3.5 * delta)) if not Hoofd.rust else zak
		_zet_camera()
		_fond.queue_redraw()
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
			_druk = {"p": e.position, "doel": _wat(e.position), "t": 0.0, "cam": _cam, "zak": _zak / _f, "wat": ""}
			_licht(_druk["doel"], true)
		elif not _druk.is_empty():
			var d := _druk
			_laat_los()
			if d["wat"] == "": tik(d["p"])
	elif e is InputEventMouseMotion and not _druk.is_empty():
		# slepen schuift een brede plek; op een gewone plek is een vinger die wat glijdt gewoon een tik
		if _druk["wat"] == "" and (plek["maat"][0] > _zicht() + 1.0 and absf(e.position.x - _druk["p"].x) > SLEEP or absf(e.position.y - _druk["p"].y) > 1.6 * SLEEP and _zak_schuift()):
			_licht(_druk["doel"], false)
			_druk["wat"] = "sleep"
		if _druk["wat"] == "sleep":
			_cam_doel = _klem(_druk["cam"] - (e.position.x - _druk["p"].x) / _f)
			_cam = _cam_doel
			if _zak_schuift():
				_zak_hand = clampf(_druk["zak"] - (e.position.y - _druk["p"].y) / _f, 0.0, HOOG - minf(size.y, _vrij_tot) / _f)
				_zak = _zak_doel()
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
	for naam: String in _pijlen:                          # een pijl die voor de ballon opzij ging staat naast zijn eigen tikvlak
		var weg := "uitgang:" + naam
		if weg in onder_ or not _pijlen[naam].visible or _pijlen[naam].modulate.a < 0.3 or _geraakt(weg, p, 1.0) < 0: continue
		if not v.has(weg): v[weg] = Rect2(p, Vector2.ZERO).grow(13.0 * _f)
		onder_.append(weg)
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
		var weegt: float = {"voorwerp": 0.45, "praatje": 0.4, "dier": 0.7, "schuif": 0.5, "uitgang": 1.4}.get(id.get_slice(":", 0), 1.0)
		if id == "dier:maatje": weegt = 1.5
		elif id.begins_with("ding:") and id.substr(5) in _tikbaar(): weegt = 0.85
		var s := (af + 0.04) * weegt
		var z := _geraakt(id, p, af)
		if z >= 0: s = -1.0 - z
		if s < score or s == score and r.get_area() < v[beste].get_area():      # allebei goed geraakt: het kleinste (de steen in de buik van de theepot)
			score = s
			beste = id
	return beste

## De z_index van wat hier echt te zien is; -1 = je vinger ligt er alleen dichtbij.
func _geraakt(id: String, p: Vector2, af: float) -> int:
	var naam := id.substr(id.find(":") + 1)
	var px := _naar_px(p)
	match id.get_slice(":", 0):
		"schuif": return VOOR + 100
		"praatje": return VOOR + 5 if _praatwolk.vlak().grow(2.0).has_point(px) else -1
		"uitgang": return VOOR + 4 if _pijlen.has(naam) and px.distance_to(_pijlen[naam].get_meta("hier", _pijlen[naam].get_meta("px"))) < 13.0 else -1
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
	if is_instance_valid(_wacht_op_lezen) and not _wacht_op_lezen.is_queued_for_deletion():
		_wacht_op_lezen.queue_free()
		_ballon = null
		if _roept == "" or _wat(p) != "ding:" + _roept: return      # wie er roept is meteen aan te tikken: het kind wil dan naar hem toe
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
		"praatje":
			Geluid.speel("tik")
			gesprekje_getikt.emit(id)
		"schuif": _cam_doel = _klem(_cam + _zicht() * (-0.6 if id == "links" else 0.6))
		_:
			if not _raam.get_rect().has_point(p): return
			var hangt := _toneel.get_node_or_null("woordwolkjes")
			if hangt != null and hangt.call("tik", _naar_px(p)): return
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
	if _vorm == null: _kom_kijken(r)
	Geluid.speel(hoe[0])
	if hoe[1] != "": _deel.strooi(hoe[1], r.position + r.size * Vector2(0.5, 0.35), 6, minf(r.size.x * 0.3, 16.0))
	if _is_wegwijzer(id):
		var u := _weg_bij(r.get_center())
		if not u.is_empty(): _naamkaart(Dal.vul(str(Platen.plekken().get(u["naar"], {}).get("naam", ""))), r)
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
			var af := minf(r.size.x, 90.0) * 0.5 + 24.0
			var doel := Vector2.INF
			if _dingen.has(id) and _dingen[id]["g"].has("loop"):            # hoog, of achter iets: het ding zegt zelf waar je ervoor staat
				doel = Vector2(_dingen[id]["g"]["loop"][0], _dingen[id]["g"]["loop"][1])
				bij = Platen.op_plek(plek, doel.x, doel.y)
				if _bezet(bij, [l, _volger()]): doel = Vector2.INF
				af = 40.0
			await l.ga(_route(l, doel if doel != Vector2.INF else _plek_naast(bij, af, [l, _volger()], l.voet())))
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
		for n: Node2D in _dieren.values(): if not n.loopt() and not n.slaapt(): n.kijk_naar(r.get_center())
	getikt.emit(id)
	if g.is_empty(): _deel.strooi("ster", r.get_center(), 5, r.size.x * 0.3)
	else: _grapje(g)

## Waar je staat als je met een dier praat: ernaast. Staat het achter een tafel of een toonbank, dan zegt de plek zelf waar (`bij` in plek.json: {staplek: [x, z]}), aan jouw kant.
func _plek_bij(n: Node2D, l: Node2D) -> Vector2:
	for s: String in plek.get("bij", {}):
		var waar := _staplek(s)
		if not waar.is_empty() and Vector2(waar[0], waar[1]).distance_to(n.voxel) < 3.0: return Vector2(plek["bij"][s][0], plek["bij"][s][1])
	return _plek_naast(n.voet(), 64.0, [l, _volger()], l.voet())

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
	if not n.slaapt(): n.doe("kwispel", 600)
	if l != null:
		var er: bool = await l.ga(_route(l, _plek_bij(n, l)))
		if o != _opdracht or not is_instance_valid(n): return
		if er:
			l.kijk_naar(n.voet())
			if n.houding != "slaapt" and not n.slaapt(): n.kijk_naar(l.voet())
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
	if _leider() != null and _leider().hoogte > 0.0: return      # je zit nog in bed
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
	if Verhaal.nu != null and Verhaal.nu.afl != null and str(Verhaal.nu.afl.tijd(id).get("jaar", "")).replace("zomer", "") != Platen.jaar: return      # daar is het een ander jaargetijde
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

## Het verhaal speelt iets voor: de pijlen zijn zolang weg, want daar kun je nu toch niet heen.
func wijk(ja: bool) -> void:
	if _vorm != null: return
	for p: Node2D in _pijlen.values(): create_tween().tween_property(p, "self_modulate:a", 0.0 if ja else 1.0, 0.25)

func _ga_weg(u: Dictionary) -> void:
	if Verhaal.nu != null and Verhaal.nu.bezig():         # er gebeurt net iets: blijven staan, en niet het beeld uit lopen en weer terug
		_bezig = ""
		if _leider() != null: _leider().doe("kijk", 900)
		return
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
		if Hoofd.nu._wisselt: return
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
	var samen := _staplek(staplek + "_maatje") if staplek != "" else []      # `land` en `land_maatje`: waar het maatje staat als het verhaal je daar neerzet
	if not samen.is_empty(): naast = samen
	for id: String in wie:
		if wie[id] == "": continue
		var s: Array = begin if id == "speler" or wie["speler"] == "" else (naast if not naast.is_empty() else begin)
		zet_dier({"id": id, "plaat": wie[id], "x": s[0], "z": s[1], "kijkt": s[2]})
	var l := _leider()
	if l == null: return
	if begin.size() > 3:
		_til_op(l, begin)
		if plek.get("vast", false) and not gegevens.get("slaapt_door", false) and not gegevens.get("wakker_worden", false): l.houding = "zit"      # hier loopt niemand, en jullie waren al wakker
		else: _word_wakker(l)
		var kussen := _staplek("kussen")                     # is er een kussen, dan zit het maatje naast je in bed
		if _volger() != null and kussen.size() > 3:
			_volger().voxel = Vector2(kussen[0], kussen[1])
			_til_op(_volger(), kussen)
			_volger().houding = "zit" if not gegevens.get("slaapt_door", false) else "slaapt"
	elif _volger() != null and samen.is_empty() and (staplek != "speler" or naast.is_empty()):
		_volger().zet_neer(_plek_naast(l.voet(), 42.0, [l, _volger()], l.voet(), NAAST))
	_kijk_camera(l.voet().x)
	if van == "" or plek.get("vast", false): return      # `vast`: je bed aan de vliegers. Wie binnenkomt zit er meteen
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

## Je lag te slapen: nog een paar belletjes, en dan zit je rechtop.
func _word_wakker(n: Node2D) -> void:
	n.houding = "slaapt"
	while gegevens.get("slaapt_door", false):                # het verhaal zegt wanneer (wek)
		await get_tree().process_frame
		if not is_inside_tree() or not is_instance_valid(n) or n.hoogte <= 0.0: return
	for i in 3:
		if not await _wacht(WAKKER_NA * 333.0) or not is_instance_valid(n) or n.hoogte <= 0.0: return
		if _leven != null and i < 2: _leven.belletje(n)
	n.houding = "zit"

## Het verhaal begon in het donker met jullie nog in slaap (`doek dicht`): nu wordt het licht. Eerst jij, dan het maatje.
func wek() -> void:
	if not gegevens.get("slaapt_door", false): return
	gegevens["slaapt_door"] = false
	if _volger() == null or _volger().houding != "slaapt": return
	await _wacht(WAKKER_NA * 1000.0 + 500.0)
	if is_instance_valid(_volger()) and _volger().houding == "slaapt": _volger().houding = "zit"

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
	if _niet_thuis(id): return {}
	for g: Dictionary in plek.get("grapjes", []): if g["id"] == id: return g
	return {}

func _niet_thuis(id: String) -> bool: return bool(gegevens.get("zinnen", {}).get(id, {}).get("uit", false))

## Speel een grapje af vanuit het verhaal, altijd de gewone afloop; `await` tot het klaar is en zijn zin gelezen: de ballon is dan weg, door de tijd of door een tik.
func speel_grapje(id: String, los := false) -> void:
	var g := _grapje_van(id)
	if g.is_empty(): return
	_roept = id if los else ""
	var was := _ballon
	await _grapje(g, false)
	if _ballon != was: _wacht_op_lezen = _ballon
	while is_instance_valid(_wacht_op_lezen) and not _wacht_op_lezen.is_queued_for_deletion(): await get_tree().process_frame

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
	var veld := "derde_zin" if derde else "zin"
	var zin := str(gegevens.get("zinnen", {}).get(id, {}).get(veld, g.get(veld, "")))
	var m: Array = g.get("mond", [])                    # wie er praat zit ergens in iets groots: daar hoort de ballon bij
	if zin != "": zeg(zin, Rect2(m[0], m[1], m[2], m[3]) if m.size() == 4 else _vlak_ding(id), "%s_%s%s" % [plek["id"], id, "_derde" if derde else ""])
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
	if _niet_thuis(g["id"]) or not g.has("derde") or int(_keren.get("%s/%s" % [plek["id"], g["id"]], 0)) % 3 != 2: return false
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
		if d.has("op"): _deel.strooi(str(stap["deeltjes"]), d["s"].position + Vector2(0.0, 12.0 if not d.has("bij") else -4.0), int(stap.get("aantal", 8)), 14.0)      # het zit bij een dier: dan gebeurt het daar
		else: _deel.strooi(str(stap["deeltjes"]), r.position + r.size * Vector2(0.5, 0.35), int(stap.get("aantal", 8)), r.size.x * 0.3)
	if stap.has("geluid"): Geluid.speel(str(stap["geluid"]))
	if stap.has("wacht"): ms = float(stap["wacht"])
	for k: String in ["zonder", "met"]: if stap.has(k) and _dieren.has(str(stap[k])):      # hij zit even in het plaatje zelf: dan niet ook nog ernaast
		_dieren[str(stap[k])].visible = k == "met"
		_deel.strooi("stof", _dieren[str(stap[k])].voet(), 6, 10.0)
	if stap.has("zit") and _dieren.has(str(stap["zit"])):       # hij rijdt mee op dit ding; zonder plaats stapt hij eraf
		var n: Node2D = _dieren[str(stap["zit"])]
		if stap.has("x"): n.zit_op(Vector2(stap["x"], stap["y"]), str(stap.get("houding", "zit")), int(stap.get("kijkt", 0)), int(d["s"].z_index) + (1 if stap["zit"] == "speler" else 2) if not d.is_empty() else Dier.VOOR - 1)
		else: n.sta_af()
		for p: Node2D in _pijlen.values(): p.modulate.a = 0.0      # ze komen vanzelf terug
	if stap.has("boog"):
		if stap.get("los", false): _boog(stap)
		else: await _boog(stap)
		return
	if stap.has("stoet"):
		await _stoet(stap, d)
		ms = 0.0                                           # die tijd zat er al in
	if stap.has("beef"):                                 # alles trilt, en iedereen schrikt
		beef(Vector2(0, float(stap["beef"])), 1.1)
		for wie_: String in _dieren: _dieren[wie_].doe("schrik", 1000)
		_deel.strooi("sneeuw", Vector2(plek["maat"][0] * 0.5, 90.0), 30, 110.0)
	if not d.is_empty():
		if stap.has("naar"):                                # het komt precies op dat dier neer, waar het ook staat (de stempel in de bus); `vanaf` = waar het zonder dit neerkomt. "" = weer gewoon
			var op := wie(str(stap["naar"]))
			d["schuif"] = (op.voet() - Vector2(stap["vanaf"][0], stap["vanaf"][1])).round() if op != null and stap.has("vanaf") else Vector2.ZERO
			_plaats(d)
		if stap.has("lampje"): d["lampje"] = float(stap["lampje"])
		if stap.has("dichtbij"):                            # de camera komt erbij, met dit ding in het midden; 1 = weer gewoon
			var r := _vlak_ding(id, false)
			var m: Vector2 = r.get_center() if r.size.x > 4.0 else d["px"]
			van_dichtbij(maxf(1.0, float(stap["dichtbij"])), m.x, m.y)
		if stap.has("vult"):                                  # in een groot moment: de plaat vult het hele scherm, van boven tot onder, met dit ding in het midden. Op een tablet doet ze dat al
			var r := _vlak_ding(id, false)
			van_dichtbij(clampf(size.y / (HOOG * _f), 1.0, 2.0), r.get_center().x if r.size.x > 4.0 else d["px"].x, HOOG * 0.5)
		if stap.has("beeld"):
			var beeld := Dal.vul(str(stap["beeld"])) if str(stap["beeld"]).contains("{") else str(stap["beeld"])
			var reeks := _reeks(d["g"], beeld) if _vel(d["g"], beeld) == "" else []      # "hoopje_puf": alle beeldjes een keer
			for naam: String in reeks.slice(0, -1):
				_beeld(d, naam)
				await _wacht(ms if ms > 0.0 else 120.0)
			_beeld(d, beeld if reeks.is_empty() else reeks[-1])
		if stap.has("weg"):
			d["s"].visible = false
			_deel.strooi("stof", d["px"] + d["schuif"], 6, 10.0)
		if stap.has("vloei"):
			await _vloei(d, str(stap["vloei"]), ms if ms > 0.0 else 600.0)
			return
		if stap.has("stijgt"):
			await _stijgt(d, stap, ms if ms > 0.0 else 2400.0)
			return
		if stap.has("onthul"):
			await _onthul(d, str(stap["onthul"]), ms if ms > 0.0 else 1200.0)
			return
		if stap.has("drijft"):
			await _drijft(d, str(stap["drijft"]), ms if ms > 0.0 else 4000.0)
			return
		if stap.has("valt"): draag(str(stap["valt"]), "")     # wat hij op had glijdt van hem af: dit ding is het vanaf nu
		if stap.has("zweeft"):
			await _zweeft(d, str(stap["zweeft"]), ms if ms > 0.0 else 1400.0)
			return
		if stap.has("landt"):
			await _landt(d, str(stap["landt"]), str(stap.get("van", "")), ms if ms > 0.0 else 900.0)
			return
		if stap.has("bij"):                                   # het blijft bij de voeten van dat dier, ervoor: een strook water om zijn poten
			d["bij"] = str(stap["bij"])
			d["op"] = d["bij"]
			d["op_af"] = Vector2(stap.get("x", 0), stap.get("y", 0))
			_op_kop(d)
			return
		if stap.has("op"):                                    # het ligt op de kop van dat dier, en gaat mee waar het heen gaat; `terug` = weer op zijn eigen plaats
			d["op"] = str(stap["op"])
			d.erase("bij")
			d["op_af"] = Vector2(stap.get("x", 0), stap.get("y", 0))
			_op_kop(d)
			return
		if stap.has("emmer"):
			await _in_de_emmer(d, id, str(stap["emmer"]))
			return
		if stap.has("krijgt"):
			await _krijgt(d, str(stap["krijgt"]), ms if ms > 0.0 else 700.0)
			return
		if stap.has("noot"):
			await _zing_noot(d, str(stap["noot"]), ms if ms > 0.0 else 380.0)
			return
		if stap.has("slikt"):
			await _krijgt(d, str(stap["slikt"]), ms if ms > 0.0 else 700.0)
			if is_instance_valid(_briefje): _briefje.queue_free()
			_briefje = null
			return
		if stap.has("terug"):
			await _terug(d)
			return
		if Hoofd.rust:
			if stap.has("schuif"): d["schuif"] += Vector2(stap["schuif"][0], stap["schuif"][1])
			if stap.has("dwarrel"): await _dwarrel(d, 0.0)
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
		if stap.has("dwarrel"):
			await _dwarrel(d, ms if ms > 0.0 else 3000.0)
			return
		if stap.has("val"):                                  # van zo hoog dwarrelt het naar zijn eigen plaats, en dan ligt het
			var hoog := float(stap["val"])
			await _beweeg(d, ms if ms > 0.0 else 1000.0, func(t: float) -> Vector2: return Vector2(roundf(sin(t * TAU * 1.25) * 13.0 * (1.0 - t)), -hoog * (1.0 - t * (0.6 + 0.4 * t))))
			_deel.strooi("stof", d["px"] + d["schuif"], 5, 9.0)
			return
	if ms > 0.0: await _wacht(ms)

## Het nieuwe beeldje komt door het oude heen: water dat verder de haven in loopt. Was het ding er nog niet, dan komt het zacht op.
func _vloei(d: Dictionary, naam: String, ms: float) -> void:
	if _vel(d["g"], naam) == "" and not _reeks(d["g"], naam).is_empty(): naam = _reeks(d["g"], naam)[0]
	var s: Sprite2D = d["s"]
	var oud: Sprite2D = null
	if s.visible and s.texture != null and not Hoofd.rust and str(d.get("naam", "")) != naam:
		oud = _plaat(s.z_index)
		oud.texture = s.texture
		oud.offset = s.offset
		oud.position = s.position
		oud.material = s.material
		_toneel.move_child(oud, s.get_index())
	_beeld(d, naam)
	s.visible = true
	if Hoofd.rust: return
	s.self_modulate.a = 0.0
	var t := create_tween()
	t.tween_property(s, "self_modulate:a", 1.0, ms / 1000.0)
	if oud != null: t.parallel().tween_property(oud, "self_modulate:a", 0.0, ms / 2000.0).set_delay(ms / 2000.0)      # hij gaat pas weg als het nieuwe er half staat: nooit een gat
	await t.finished
	if oud != null: oud.queue_free()

## Een groot ding komt los van de grond en stijgt naar zijn andere stand, met wie erop ligt. {"stijgt": beeld, "hoog": kunstpixels, "wie": figuur, "ms"}: dat beeld is
## op zijn eindhoogte getekend.
func _stijgt(d: Dictionary, stap: Dictionary, ms: float) -> void:
	var hoog := float(stap.get("hoog", 60.0))
	var op: Array = str(stap.get("wie", "")).split("+", false)
	for f: String in op: if wie(f) != null: wie(f).zet_schaduw(false)      # die bleef anders als een vlek op de buik van de wolk staan
	var mee := func(y: float) -> void:
		for f: String in op: if wie(f) != null: wie(f).offset_lucht = Vector2(0.0, y)
	if Hoofd.rust:
		_beeld(d, str(stap["stijgt"]))
		mee.call(-hoog)
		return
	await _beweeg(d, 900.0, func(t: float) -> Vector2:       # eerst zit hij nog vast: hij rekt, zakt terug, en dan
		var y := -roundf(absf(sin(t * PI * 2.0)) * (3.0 if t < 0.5 else 6.0))
		mee.call(y)
		return Vector2(roundf(sin(t * TAU * 2.0)), y))
	_noten_bij()
	var breed: float = d["s"].texture.get_size().x if d["s"].texture != null else 120.0
	var midden: float = d["s"].position.x + d["s"].offset.x + breed * 0.5
	var laag_ := HOOG
	for id: String in ["speler", "maatje"]: if _dieren.has(id): laag_ = minf(laag_, _dieren[id].voet().y)
	_deel.strooi("sneeuw", Vector2(midden, laag_ - 4.0), 22, breed * 0.42)
	for i in 7: _noten._erbij({"s": "brief", "na": 0.5 + i * 0.32, "naar": Vector2(midden + ([-0.34, 0.2, -0.1, 0.36, 0.05, -0.24, 0.28][i]) * breed, laag_ + [14.0, 30.0, 40.0, 10.0, 24.0, 36.0, 44.0][i]).round(), "boven": hoog + 16.0, "duur": 1.7})      # er laten een paar brieven los
	var los: bool = _vel(d["g"], str(stap["stijgt"])) != "" and str(d.get("naam", "")) != str(stap["stijgt"])
	if los: _vloei(d, str(stap["stijgt"]), 700.0)
	var van := hoog if los else 0.0
	var tw := create_tween()
	tw.tween_method(func(q: float) -> void:
		var y := roundf(hoog * q)
		_plaats(d, Vector2(roundf(sin(q * TAU) * 2.0), van - y))
		mee.call(-y), 0.0, 1.0, ms / 1000.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if not los: d["schuif"] += Vector2(0.0, -hoog)
	_plaats(d)

## Een dier gaat met een boog door de lucht (of, met `hoog` 0, in een rechte lijn: langs een touw, door het water) naar een staplek, en daar staat het dan; of naar een
## punt op het beeld, en daar blijft het tot het verder gaat. {"boog": wie, "naar": staplek of "x", "y", "ms", "hoog", "houding", "kijkt", "los": het volgende wacht niet}.
func _boog(stap: Dictionary) -> void:
	var n := wie(str(stap["boog"]))
	if n == null: return
	var s := _staplek(str(stap.get("naar", "")))
	var van: Vector2 = n.voet()
	var naar: Vector2 = Platen.op_plek(plek, s[0], s[1], s[3] if s.size() > 3 else 0.0) if not s.is_empty() else Vector2(float(stap.get("x", van.x)), float(stap.get("y", van.y)))
	var hoog := float(stap.get("hoog", 14.0))
	var ms := float(stap.get("ms", 400))
	var kijkt_: int = int(stap["kijkt"]) if stap.has("kijkt") else (0 if naar.x > van.x else 3) if absf(naar.x - van.x) > 3.0 else n.kijkt if n.kijkt in [0, 3] else 0
	for p: Node2D in _pijlen.values(): p.modulate.a = 0.0                   # ze komen vanzelf terug
	var laag_bij := func(px: Vector2) -> int: return laag(px) if hoog <= 0.0 else maxi(laag(van), laag(naar)) + 90
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			if not is_instance_valid(n): return
			var px: Vector2 = (van.lerp(naar, q) + Vector2(0.0, -4.0 * q * (1.0 - q) * hoog)).round()
			n.zit_op(px, str(stap.get("houding", "juich" if hoog > 6.0 else "")), kijkt_, laag_bij.call(px)), 0.0, 1.0, ms / 1000.0).set_trans(Tween.TRANS_LINEAR if hoog > 0.0 else Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
		if not is_instance_valid(n): return
	if s.is_empty():
		n.zit_op(naar, str(stap.get("houding", "")), kijkt_, laag_bij.call(naar))
		return
	n.sta_af()
	n.zet_neer(Vector2(s[0], s[1]))
	if s.size() > 3: _til_op(n, s)
	n.draai(int(stap.get("kijkt", s[2])))
	if n == _leider(): _nieuw("loop")

## Een ding zweeft langs zijn eigen beeldjes naar waar het laatste hangt: tussen twee beeldjes in schuift het gewoon door, dus het beweegt rustig, ook met maar vier platen.
func _drijft(d: Dictionary, reeks: String, ms: float) -> void:
	var namen := _reeks(d["g"], reeks)
	if namen.is_empty(): return
	if Hoofd.rust:
		_beeld(d, namen[-1])
		return
	var voet := func(naam: String) -> Vector2:
		var q := Platen._plaat(_vel(d["g"], naam), naam)
		return q.schuif + Vector2(q.maat().x * 0.5, q.maat().y) if q != null else Vector2.ZERO
	var punten: Array = [voet.call(str(d.get("naam", namen[0])))] + namen.map(voet)
	var baan := Curve2D.new()
	for i in punten.size():
		var hier: Vector2 = punten[i]
		var raak: Vector2 = (punten[mini(i + 1, punten.size() - 1)] - punten[maxi(i - 1, 0)]) / 6.0
		if baan.point_count == 0 or hier.distance_to(punten[i - 1]) > 1.0: baan.add_point(hier, -raak, raak)
	if baan.point_count < 2: return
	var lang := baan.get_baked_length()
	var bij: Array = namen.map(func(naam: String) -> float: return baan.get_closest_offset(voet.call(naam)))
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		var nr := 0
		for i in namen.size(): if bij[i] <= lang * q + 0.5: nr = i
		var p: Vector2 = baan.sample_baked(lang * q, true) + Vector2(sin(q * TAU * 1.5) * 3.0 * (1.0 - q), 0.0)
		_beeld(d, namen[nr])
		_plaats(d, p - voet.call(namen[nr])), 0.0, 1.0, ms / 1000.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_plaats(d)

var _hangt := {}                                           ## de letters die in de lucht hangen (zweeft), tot ze landen
## Uit dit ding stijgen letters op, een voor een, en ze blijven op een rij in de lucht hangen: "Stoer" is dan te lezen. `landt S zak` neemt ze daar weg.
func _zweeft(d: Dictionary, woord: String, ms: float) -> void:
	for s: Variant in _hangt.values(): if is_instance_valid(s): s.queue_free()
	_hangt.clear()
	if Hoofd.rust: return
	var r := _vlak_ding(d["g"]["id"], false)
	var uit := r.position + r.size * Vector2(0.5, 0.2)
	var midden := clampf(_zoom.y if _zoom.z > 1.0 else _cam + _zicht() * 0.5, 82.0, plek["maat"][0] - 82.0)
	var laatste: Tween = null
	for i in woord.length():
		var q := Platen.plaat("plakboek", LETTER + woord[i]) if Platen.heeft("plakboek", LETTER + woord[i]) else null
		if q == null: continue
		var s := _plaat(VOOR + 6)
		s.texture = q.tex
		s.offset = -(q.maat() * 0.5).round()
		s.position = uit
		s.visible = false
		var plaats := Vector2(midden + (i - (woord.length() - 1) * 0.5) * (q.maat().x + 2.0), 118.0 + absf(i - (woord.length() - 1) * 0.5) * 4.0)
		s.set_meta("plaats", plaats)
		_hangt[woord[i]] = s
		var t := create_tween()
		t.tween_interval(0.02 + i * 0.16)
		t.tween_callback(func() -> void:
			s.visible = true
			Geluid.speel("st_letter_%d" % (i % 5 + 1), -6.0))
		t.tween_method(func(w: float) -> void:
			s.position = (uit.lerp(plaats, w) + Vector2(sin(w * PI) * (i - 2) * 8.0, 0.0)).round()
			s.scale = Vector2.ONE * (1.0 if w > 0.4 else lerpf(0.4, 1.0, w / 0.4)), 0.0, 1.0, ms / 1000.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		laatste = t
	if laatste != null: await laatste.finished

const LETTER := "letter/"                                  ## de vijf geleende letters zoals ze in het plakboek staan: elk nog van het hout van zijn eigen bord
## Er vliegt een letter (S r t o e) van ding `van` hierheen, met een boog, en hij landt: plop, een wip en wat sterren. "woorden" = een hele zwerm kleine woorden.
func _landt(d: Dictionary, wat: String, van: String, ms: float) -> void:
	var er: Vector2 = _vlak_ding(d["g"]["id"], false).get_center() if d["s"].texture != null and d["s"].texture.get_width() > 3 else d["px"]
	if d["g"].has("landt"): er = Vector2(d["g"]["landt"][0], d["g"]["landt"][1])
	if Hoofd.rust: return
	var uit := (_vlak_ding(van, false).position + _vlak_ding(van, false).size * Vector2(0.5, 0.2)) if _dingen.has(van) else Vector2(_cam + _zicht() * 0.5, _zak / _f - 12.0)
	var los: Array = []
	var letter := Platen.plaat("plakboek", LETTER + wat) if Platen.heeft("plakboek", LETTER + wat) else null
	if _hangt.has(wat) and is_instance_valid(_hangt[wat]):       # hij hing al klaar
		uit = _hangt[wat].position
		_hangt[wat].queue_free()
		los.append([letter.tex, uit, er, 0.0, ms, 22.0, 0.0])
	elif letter != null: los.append([letter.tex, uit, er, 0.0, ms, 46.0, 1.0])
	else: for i in 9: los.append([Platen.plaat("gemeen", ["deeltje/woord#%d" % (i % 3), "woord_vliegt#0"][int(i % 3 == 2)]).tex, uit + Vector2(randf_range(-12, 12), randf_range(-6, 6)), er + Vector2(randf_range(-0.5, 0.5) * _vlak_ding(d["g"]["id"], false).size.x * 0.7, randf_range(-5, 7)), i * 0.07, ms * randf_range(0.85, 1.05), randf_range(20.0, 62.0), 0.0])
	var laatste: Tween = null
	for q: Array in los:
		var s := _plaat(VOOR + 6)
		s.texture = q[0]
		s.offset = -(q[0].get_size() * 0.5).round()
		s.position = q[1]
		s.visible = false
		var t := create_tween()
		if q[3] > 0.0: t.tween_interval(q[3])
		t.tween_method(func(w: float) -> void:
			if not is_instance_valid(s): return
			s.visible = true
			s.position = (q[1].lerp(q[2], w) + Vector2(sin(w * TAU) * 5.0 * (1.0 - w), -4.0 * w * (1.0 - w) * q[5])).round()
			if q[6] > 0.0: s.scale = Vector2.ONE * (1.0 if w > 0.35 else lerpf(0.4, 1.0, w / 0.35)), 0.0, 1.0, q[4] / 1000.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_callback(s.queue_free)
		laatste = t
	if laatste != null: await laatste.finished
	if not is_inside_tree(): return
	Geluid.speel("plop")
	_deel.strooi("ster", er, 7, 12.0)
	await _beweeg(d, 260.0, func(q: float) -> Vector2: return Vector2(0.0, roundf(sin(q * PI * 2.0) * 3.0 * (1.0 - q))))

const KopPunt := preload("res://schermen/wereld/dracht.gd")
## Dit ding ligt op iemands kop.
func _op_kop(d: Dictionary) -> void:
	if not d.has("laag"): d["laag"] = d["s"].z_index
	var n := wie(str(d["op"]))
	if n == null or not n.visible: return
	d["s"].position = (n.voet() + (n.lijf().position + KopPunt.punt("kop", n) + Vector2(0.0, -6.0) if not d.has("bij") else Vector2.ZERO) + d.get("op_af", Vector2.ZERO)).round()
	d["s"].z_index = n.z_index + 1

## Er komt een klein wolkje aarde uit: daar beneden zegt iemand iets.
func pufje(id: String) -> void:
	if not _dingen.has(id): return
	var r := mond_van(id)
	_deel.strooi("stof", r.position + r.size * Vector2(0.5, 0.35), 5, minf(12.0, r.size.x * 0.22))
	_deel.strooi("glans", r.get_center(), 1, 1.0)
	if Hoofd.rust: return
	for wat: String in [id, "draad"]:                        # het gat trilt, en de draad die erin loopt ook
		var d: Dictionary = _dingen.get(wat, {})
		if d.is_empty() or d["bezig"] or d.get("weg", false) or not d["s"].visible: continue
		var basis := str(d.get("naam", "")).get_slice("#", 0)
		var rij := _reeks(d["g"], basis + "_puf")
		if rij.is_empty(): rij = _reeks(d["g"], basis).slice(1)
		if not rij.is_empty(): _trilt(d, rij)

func _trilt(d: Dictionary, rij: Array) -> void:
	d["bezig"] = true
	for naam: String in rij + ([] if rij.size() > 2 else rij):
		_beeld(d, naam)
		if not await _wacht(130.0): return
	d["bezig"] = false
	_beeld_nu(d, true)

## Het komt van een kant tevoorschijn: een sliert wol die achter iemand aan uitrolt. "links" = de linkerkant is er het eerst.
func _onthul(d: Dictionary, kant: String, ms: float) -> void:
	var s: Sprite2D = d["s"]
	s.visible = true
	if Hoofd.rust or s.texture == null: return
	var m := s.texture.get_size()
	var was := s.offset
	s.region_enabled = true
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		var b := maxf(1.0, roundf(m.x * q))
		s.region_rect = Rect2(0.0 if kant == "links" else m.x - b, 0.0, b, m.y)
		s.offset.x = was.x if kant == "links" else was.x + m.x - b, 0.0, 1.0, ms / 1000.0)
	await t.finished
	s.region_enabled = false
	s.offset = was

const KoorSpul := preload("res://schermen/wereld/koorspul.gd")
var _noten: KoorSpul                                       ## de belletjes van een zanger buiten het koor (Boem in de kas): een rij die blijft hangen
var _noot_nr := 0
func _noten_bij() -> void:
	if _noten != null and is_instance_valid(_noten): return
	_noten = KoorSpul.new()
	_noten.z_index = VOOR - 2
	_toneel.add_child(_noten)
	_noot_nr = 0
## Hij zingt een noot ("l", "m" of "h"): je hoort hem, en er stijgt een belletje op. "plop" = ze knappen allemaal, van links naar rechts.
func _zing_noot(d: Dictionary, noot: String, ms: float) -> void:
	_noten_bij()
	if noot == "plop":
		_noten.plop()
		_noot_nr = 0
		await _wacht(ms)
		return
	Geluid.speel("noot_" + noot)
	var bek: Vector2 = d["px"] + d["schuif"] + Vector2(-2.0, -20.0)
	_noten.bel(noot, bek, Vector2(d["px"].x - 44.0 + 17.0 * _noot_nr, d["px"].y - 26.0 - KoorSpul.HOOG[noot] * 0.8))
	_noot_nr += 1
	await _wacht(ms)

var _emmer: Sprite2D                                        ## het emmertje van Oma Dons, zolang het maatje het vasthoudt
var _emmer_nr := 0
## Een kikker springt in het emmertje dat het maatje ophoudt ("in"), of er weer uit, naar zijn eigen plaats ("uit"). Zit of blijft er nog een in: "in+hik", "uit+hik".
func _in_de_emmer(d: Dictionary, id: String, hoe: String) -> void:
	var s: Sprite2D = d["s"]
	var m: Node2D = wie("maatje")
	var erin := hoe.begins_with("in")
	var ander := hoe.get_slice("+", 1) if hoe.contains("+") else ""
	if m == null or Hoofd.rust:
		s.visible = not erin
		return
	_emmer_nr += 1
	var nr := _emmer_nr
	if d["g"].get("atlas", "") == "kikkers": id = str(d["g"]["beeld"][0]).get_slice("/", 0)      # wie het is, ook als het ding anders heet
	if not erin: s.visible = false
	var links: bool = d["px"].x < m.voet().x
	var bij: Vector2 = (m.voet() + Vector2(-19.0 if links else 19.0, 3.0)).round()
	m.draai(3 if links else 0)
	if not is_instance_valid(_emmer):
		_emmer = _plaat(m.z_index + 2)
		_emmer.material = _materiaal_dier
		_zet_emmer(("emmer_" + ander if ander != "" else "emmer_leeg") if erin else "emmer_koor" if ander != "" else "emmer_" + id)
		_emmer.position = bij
		_emmer.scale = Vector2(0.2, 0.2)
		Geluid.speel("plop", -6.0)
		await create_tween().tween_property(_emmer, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).finished
		await _wacht(300.0)
		if not is_instance_valid(_emmer): return
	var rand: Vector2 = _emmer.position + Vector2(0.0, -20.0)
	var thuis: Vector2 = d["px"] + d["schuif"]
	var van: Vector2 = thuis if erin else rand
	var naar: Vector2 = rand if erin else thuis
	var kant := "@r" if naar.x > van.x else ""
	var los := _plaat(VOOR - 1)
	los.material = _materiaal_dier
	var beeldje := func(nummer: int) -> void:
		var q := Platen.plaat("kikkers", "%s/spring%s#%d" % [id, kant, nummer])
		if q == null: return
		los.texture = q.tex
		los.offset = q.schuif
	if erin: s.visible = false
	else: _zet_emmer("emmer_" + ander if ander != "" else "emmer_leeg")
	beeldje.call(0)
	los.position = van
	Geluid.speel("plonsje" if erin else "hupplof", -4.0)
	if erin: _deel.strooi("druppel", van, 8, 9.0)
	await _wacht(130.0)
	beeldje.call(1)
	var boog := maxf(30.0, absf(van.y - naar.y) * 0.35 + 26.0)
	var t := create_tween()
	t.tween_method(func(q: float) -> void: los.position = (van.lerp(naar, q) + Vector2(0.0, -4.0 * q * (1.0 - q) * boog)).round(), 0.0, 1.0, clampf(van.distance_to(naar) / 190.0, 0.42, 0.8))
	await t.finished
	los.queue_free()
	Geluid.speel("plons")
	_deel.strooi("druppel", naar, 14, 10.0)
	if erin:
		if not is_instance_valid(_emmer): return
		_zet_emmer("emmer_koor" if ander != "" else "emmer_" + id)
		await _schommel(_emmer)
		await _wacht(700.0)
	else:
		s.visible = true
		await _beweeg(d, 240.0, func(q: float) -> Vector2: return Vector2(0.0, roundf(sin(q * PI) * 3.0)))      # het blad deint
	_berg_emmer(nr)

func _zet_emmer(naam: String) -> void:
	var q := Platen.plaat("gemeen", naam)
	if q == null: return
	_emmer.texture = q.tex
	_emmer.offset = q.schuif

func _schommel(s: Sprite2D) -> void:
	for hoek: float in [0.12, -0.10, 0.06, 0.0]:
		await create_tween().tween_property(s, "rotation", hoek, 0.09).finished
		if not is_instance_valid(s): return

## Even later gaat het emmertje terug in de tas.
func _berg_emmer(nr: int) -> void:
	if not await _wacht(420.0) or nr != _emmer_nr or not is_instance_valid(_emmer): return
	var e := _emmer
	_emmer = null
	var t := e.create_tween()
	t.tween_property(e, "position:y", e.position.y - 9.0, 0.12)
	t.tween_property(e, "scale", Vector2(0.15, 0.15), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(e.queue_free)

var _briefje: Sprite2D                                      ## een kaartje dat van hand tot hand gaat
## Er vliegt een kaartje van een dier of een ding hierheen, en het blijft hier liggen tot het verder gaat (`krijgt`), of het gaat erin en is weg (`slikt`).
func _krijgt(d: Dictionary, van: String, ms: float) -> void:
	var er: Vector2 = _vlak_ding(d["g"]["id"], false).get_center() if d["s"].texture != null and d["s"].texture.get_width() > 3 else d["px"]
	if d["g"].has("ligt"): er = d["px"] + Vector2(d["g"]["ligt"][0], d["g"]["ligt"][1])      # waar iets op dit ding komt te liggen
	if not is_instance_valid(_briefje):
		_briefje = _plaat(VOOR - 1)
		_briefje.material = _materiaal_dier
		var q := Platen.plaat("koor", "brief#0")
		if q != null:
			_briefje.texture = q.tex
			_briefje.offset = q.schuif
		var n := wie(van)
		_briefje.position = n.voet() + Vector2(0.0, -14.0) if n != null else _vlak_ding(van, false).get_center() if _dingen.has(van) else er
	if Hoofd.rust: _briefje.position = er
	else:
		var a := _briefje.position
		Geluid.speel("papier")
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			_briefje.position = (a.lerp(er, q) + Vector2(0.0, -4.0 * q * (1.0 - q) * 26.0)).round()
			var k := Platen.plaat("koor", "brief#%d" % ([1, 0, 3, 2][int(q * 7.0) % 4] if q < 0.9 else 0))
			if k != null:
				_briefje.texture = k.tex
				_briefje.offset = k.schuif, 0.0, 1.0, ms / 1000.0)
		await t.finished


## Het komt van boven uit beeld naar beneden dwarrelen, voor alles langs, en landt op het puntje van de neus van het maatje. Ook 's avonds helder, met een schittering.
func _dwarrel(d: Dictionary, ms: float) -> void:
	var m := _volger()
	var eind := Vector2(_cam + _zicht() * 0.5, HOOG * 0.6)
	if m != null:
		m.draai(3 if m.kijkt in [2, 3] else 0)               # met zijn neus naar ons toe
		eind = m.voet() + Vector2(-15.0 if m.kijkt == 3 else 15.0, -19.0)
	var van := Vector2(_cam + _zicht() * 0.5, _zak / _f - 14.0)
	var s: Sprite2D = d["s"]
	s.z_index = VOOR + 5
	s.material = null
	var glans := [0.0]
	if ms > 0.0: await _beweeg(d, ms, func(t: float) -> Vector2:
		if t > glans[0] and t < 1.0:
			glans[0] = t + 0.13
			_deel.glans(s.position + Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0)))
		return van.lerp(eind, t) + Vector2(sin(t * TAU * 1.5) * 30.0 * (1.0 - t), 0.0) - d["px"] - d["schuif"])
	d["schuif"] = eind - d["px"]
	_plaats(d)

## Een rij beesten van een plaat, die achter elkaar aan over de plek rennen en de lucht in gaan: {"stoet": plaat, "aantal": 8, "ms": 2600, "wegen": [[[x, y], ...], ...]}.
## De punten zijn kunstpixels; na het laagste punt van zijn weg loopt hij door de lucht, voor alles langs. Zolang is er geen pijl en geen wolkje.
func _stoet(stap: Dictionary, d: Dictionary) -> void:
	if Hoofd.rust: return
	var stil: Array = _pijlen.values() + [_praatwolk]
	for p: Variant in stil: if is_instance_valid(p): p.visible = false
	var platen: Array = [0, 1].map(func(i: int) -> Platen.Plaat: return Platen.ding(plek["id"], "%s#%d" % [stap["stoet"], i]))
	var n := int(stap.get("aantal", 8))
	var duur := float(stap.get("ms", 2600)) / 1000.0
	var los: Array[Dictionary] = []
	for i in n:
		var baan := Curve2D.new()
		var w: Array = stap["wegen"][i % stap["wegen"].size()]
		for p: Array in w: baan.add_point(Vector2(p[0], p[1]))
		var s := _plaat(0)
		s.material = d.get("licht")
		s.visible = false
		los.append({"s": s, "baan": baan, "na": i * duur * 0.085, "diep": w.map(func(p: Array) -> float: return p[1]).max(), "lucht": false, "stof": 0.0, "was": Vector2.ZERO})
	var t := 0.0
	while not los.is_empty() and is_inside_tree():
		await get_tree().process_frame
		var dt := minf(get_process_delta_time(), 0.05)
		t += dt
		for q in los.duplicate():
			var deel: float = (t - q["na"]) / duur
			if deel < 0.0: continue
			var s: Sprite2D = q["s"]
			if deel >= 1.0:
				s.queue_free()
				los.erase(q)
				continue
			var p: Vector2 = q["baan"].sample_baked(q["baan"].get_baked_length() * deel, true)
			if p.y >= q["diep"] - 3.0: q["lucht"] = true
			var plaat: Platen.Plaat = platen[int((t + q["na"]) * 9.0) % 2]
			s.visible = true
			s.texture = plaat.tex
			s.flip_h = p.x < q["was"].x
			s.offset = plaat.schuif if not s.flip_h else Vector2(-plaat.schuif.x - plaat.maat().x, plaat.schuif.y)
			s.position = (p - Vector2(0, absf(sin((t + q["na"]) * 11.0)) * 5.0)).round()
			s.z_index = Dier.VOOR + 2 if q["lucht"] else laag(p)
			s.modulate.a = snappedf(minf(1.0, (1.0 - deel) * 7.0), 0.1)
			q["was"] = p
			q["stof"] += dt
			if q["stof"] > 0.10:
				q["stof"] = 0.0
				_deel.strooi("sneeuw", p, 2, 7.0)
	for p: Variant in stil: if is_instance_valid(p): p.visible = true

func _beweeg(d: Dictionary, ms: float, baan: Callable) -> void:
	var t := create_tween()
	t.tween_method(func(deel: float) -> void: _plaats(d, baan.call(deel)), 0.0, 1.0, ms / 1000.0)
	await t.finished
	_plaats(d)

func _plaats(d: Dictionary, erbij := Vector2.ZERO) -> void:
	d["s"].position = (d["px"] + d["schuif"] + erbij).round()

func _terug(d: Dictionary) -> void:
	if d.has("op"):
		d.erase("op")
		d.erase("bij")
		d["s"].z_index = d.get("laag", d["s"].z_index)
	if d.get("weg", false): return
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

## Een ballonnetje bij een vlak op het beeld (kunstpixels). Gaat vanzelf weg, als ook een rustige lezer het uit heeft. Een tik op een woord spelt het.
func zeg(tekst: String, bij: Rect2, stem := "", grijs := false) -> void:
	if _ballon != null: _ballon.queue_free()
	var b := Ballon.maak(tekst, 0.5, false, true)
	b.grijs = grijs
	_ballon = b
	var breed := minf(size.x - 24.0, LeesZin.breedte(tekst, Stijl.maat_dier()) + 36.0)
	b.custom_minimum_size.x = breed
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.add_child(b)
	b.size = Vector2(breed, 0.0)
	var r := _naar_scherm(bij)
	var midden := clampf(r.get_center().x, 24.0, size.x - 24.0)
	b.position = Vector2(clampf(midden - breed * 0.5, 12.0, size.x - 12.0 - breed), 0.0)
	b.punt = clampf((midden - b.position.x) / breed, 0.08, 0.92)
	Geluid.stem(stem)
	# Woorden die over regels lopen weten hun hoogte pas een paar beelden later. Op beelden wachten, niet op tijd: na een traag beeld is 20 ms om voor er iets getekend is,
	# en dan is de ballon leeg en een half scherm hoog.
	if not Hoofd.rust: b.modulate.a = 0.0
	var hoogst := LeesZin.hoogte(tekst, Stijl.maat_dier(), breed - 32.0) + 24.0
	for i in 12:
		await get_tree().process_frame
		if not is_instance_valid(b) or not is_inside_tree(): return
		b.reset_size()
		if i > 0 and b.size.y <= hoogst: break
	var v := veilig()
	var top := r.position.y - b.size.y - 12.0
	var knoppen: bool = not Hoofd.boek and top < v.position.y + KNOPPEN and (b.position.x < v.position.x + 96.0 or b.position.x + breed > v.end.x - 120.0)      # huis en lampje links, boekje en kaart rechts
	if knoppen and v.position.y + KNOPPEN + b.size.y - r.position.y < r.size.y * 0.35:      # iets groots: dan ligt de ballon er liever een stukje overheen
		top = v.position.y + KNOPPEN
		knoppen = false
	b.boven = top < v.position.y + 4.0 or knoppen
	b.position.y = r.end.y + 12.0 if b.boven else top
	b.modulate.a = 1.0
	if not await _wacht(1500.0 + 1000.0 * tekst.split(" ").size()) or not is_instance_valid(b): return
	while b.woorden.wordt_gespeld():                      # een woord klinkt altijd helemaal, en daarna mag het kind de zin nog eens lezen
		await get_tree().process_frame
		if not is_instance_valid(b) or not is_inside_tree(): return
		if not b.woorden.wordt_gespeld() and not await _wacht(2500.0) or not is_instance_valid(b): return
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

# ------------------------------------------------------------------ voor de regie van aflevering 2 en verder
## Een figuur is een id uit `dieren`, "speler", "maatje", of de naam van het maatje ("komma"). Wat er niet is wordt overgeslagen, zonder fout.

## {jaar, weer, licht, kleur, wind}, zoals Aflevering.tijd() het geeft; wat gelijk bleef blijft staan. `hoe`: "" meteen, "zacht" vloeit in, "golf": de
## nieuwe kleur van het blad loopt van links naar rechts.
func zet_tijd(t: Dictionary, hoe := "") -> void:
	if plek.is_empty(): return
	if _rol != null:                                     # het kind of het verhaal is vlugger dan de zon
		_rol.kill()
		_rol = null
	var jaar := str(t.get("jaar", "")).replace("zomer", "")
	var weer := str(t.get("weer", ""))
	var nieuw := str(t.get("licht", "dag"))
	var kleur := str(t.get("kleur", ""))
	var ander_jaar := jaar != Platen.jaar
	var ander_weer: bool = weer != str(gegevens.get("weer", ""))
	gegevens["tijd"] = t
	gegevens["weer"] = weer
	if ander_jaar or nieuw != licht or kleur != _kleur:
		var golf := hoe == "golf" and not Hoofd.rust and not ander_jaar and nieuw == licht
		var trede := nieuw.begins_with("gloed") and donkerte() == "nacht" and not ander_jaar      # alleen een trede verder: dat gaat vanzelf zacht
		if hoe != "" and not Hoofd.rust and not golf and not trede: _vervloei()
		var oud := _materiaal_dier
		_kleur_was = _kleur if golf else ""
		_kleur = kleur
		licht = nieuw
		if hoe == "": gloed = _gloed_doel()
		if donkerte() == "nacht" and _lampjes.is_empty(): _lampjes.assign(["speler"])
		if ander_jaar:
			Platen.zet_jaar(jaar)
			_herbouw()
		_schilder()
		if golf: _laat_golven()
		elif hoe != "" and not Hoofd.rust and not trede: _dieren_mee(oud)
		Sterrenbeeld.leg(self)
		Poollicht.leg(self)
		if gloed > 0.0: _zet_gloed()
		if hoe == "" and _leven != null: _leven.weer._verkleur()
	if _leven == null: return
	if ander_jaar:                                       # andere beestjes, andere sporen
		_leven.queue_free()
		_leven = Leven.leg(self)
	elif ander_weer: _leven.zet_weer(weer, 4.0 if hoe != "" else 0.0)

## Een groot moment (een gesprek met `bios`): er is geen tas en er zijn geen knoppen. Onder het toneel gaat de grond door, in de kleur van de onderkant van de
## plaat, en die wordt mee donker en licht.
const BIOS_GLOED := Color("d98f82")       ## vlak voor de zon
const BIOS_BANDEN := 6
func bios(ja: bool, meteen := false) -> void:
	_bios.y = 1.0 if ja else 0.0
	if not ja and _vorm == null: van_dichtbij(1.0)
	if not ja:                                             # liep het kind weg terwijl zijn naam in de lucht hing, dan waaien de letters weg
		for q: Variant in _hangt.values(): if is_instance_valid(q):
			var t := (q as Sprite2D).create_tween()
			t.tween_property(q, "modulate:a", 0.0, 0.4)
			t.tween_callback(q.queue_free)
		_hangt.clear()
	if meteen or Hoofd.rust: _bios.x = _bios.y
	for n: Node2D in _dieren.values(): n.zonder_wolk = ja      # er valt nu niets aan te tikken: dan hangen er ook geen tekstwolkjes
	if ja and meteen: for p: Node2D in _pijlen.values(): p.modulate.a = 0.0
	_fond.queue_redraw()

## In een groot moment, en zolang er een speelvorm loopt, is er niemand aan te tikken: dan hangt er ook geen wolkje boven wie iets te zeggen heeft.
func _zet_wolkjes() -> void:
	var stil := _bios.y > 0.0 or _vorm != null or _ligt_ernaast()
	for n: Node2D in _dieren.values():
		var w: Variant = n.get("_wolk")
		if w != null and is_instance_valid(w): (w as Node2D).visible = not stil
	if _praatwolk != null and is_instance_valid(_praatwolk): _praatwolk.visible = not stil
	if Hoofd.boek or _schuif_weg:                       # ook de haakjes om te schuiven
		_schuif_weg = _ligt_ernaast()
		for h: Control in _schuif.values(): h.modulate.a = float(not _schuif_weg)

var _schuif_weg := false
## Het boek: op de andere bladzij is deze figuur aan het woord (gesprek, speelvorm). Hier beweegt hij dan zijn mond, maakt een hupje als hij begint, en heeft hij een
## praatwolkje. Zonder figuur is er niemand. `n`: wie het hier is, als de speelvorm dat weet; die beweegt dan zelf zijn mond.
var _aan_woord := ""
var _spreekt: Node2D
var _spreekwolk: Sprite2D
func laat_spreken(figuur := "", praat := false, slaapt := false, n: Node2D = null) -> void:
	var zelf := n == null
	if zelf and figuur != "": n = wie(figuur)
	if n != null and (not n.is_visible_in_tree() or not n.has_method("vlak")): n = null
	if is_instance_valid(_spreekt) and (n != _spreekt or not praat) and _spreekt.get("houding") == "praat" and (zelf or n != _spreekt): _spreekt.set("houding", "")
	var nieuw := figuur != _aan_woord or n != _spreekt
	_aan_woord = figuur
	_spreekt = n
	if figuur == "" or slaapt or n == null and not _spreekding().has_area():
		if _spreekwolk != null: _spreekwolk.hide()
		return
	if n is Dier and zelf:
		if nieuw and not n.slaapt(): n.doe("hup", 260)
		if praat and n.houding == "" and n.heeft("praatA") and not n.slaapt(): n.houding = "praat"
	if _spreekwolk == null:
		_spreekwolk = Sprite2D.new()
		_spreekwolk.texture = Dier._maak_wolk()
		_spreekwolk.z_index = VOOR + 5
		_toneel.add_child(_spreekwolk)
	_spreekwolk.show()
	_leg_spreekwolk()

## Praat er iemand vanuit een ding (de laars), dan is dat het.
func _spreekding() -> Rect2:
	var p := str(PratendPortret.figuren.get(_aan_woord, {}).get("portret", ""))
	return _vlak_ding(p.get_slice("/", 1), false) if p.contains("/") and _dingen.has(p.get_slice("/", 1)) else Rect2()

func _leg_spreekwolk() -> void:
	if _spreekwolk == null or not _spreekwolk.visible: return
	if not Hoofd.boek or _spreekt != null and not is_instance_valid(_spreekt):
		_spreekwolk.hide()
		return
	var r: Rect2 = _spreekt.vlak() if _spreekt != null else _spreekding()
	var x: float = _spreekt.position.x if _spreekt != null else r.get_center().x
	var y := r.position.y - 7.0 + (1.0 if fmod(_tijd, 900.0) < 450.0 and not Hoofd.rust else 0.0)
	_spreekwolk.position = Vector2(clampf(x, _cam + 12.0, _cam + _zicht() - 12.0), maxf(y, 12.0)).round()

## Ligt er in het boek een blad op de andere bladzij, dan is een tik op de plaat "verder" of "dicht": er staan dan geen pijlen en wolkjes die iets anders beloven.
func _ligt_ernaast() -> bool: return Hoofd.boek and Hoofd.nu != null and Hoofd.nu.blad() != null

## De grond gaat door onder de plaat: in een groot moment tot onder in het scherm, en op een tablet in de strook tussen het opgeschoven toneel en de tas.
func _teken_bios() -> void:
	var strook := _bios.y == 0.0 and _bios.x == 0.0 and _vrij_tot < INF and _raam.position.y + HOOG * _f * _zoom.x < _vrij_tot - 0.5
	_lijst.color = Stijl.RAND
	if _bios.x <= 0.0 and not strook: return
	var sterk := 1.0 if strook else _bios.x
	var op := maxf(gloed, 1.0 - _rolt if _rol != null else 0.0)
	var laag_ := _onderste_laag()
	var nacht: Color = laag_.lerp(_onderkant("avond"), 1.0 - laag_.a) if laag_.a > 0.0 else _onderkant("avond")
	nacht.a = 1.0
	if donkerte() == "nacht": nacht *= Color(Avondlicht.NACHT.x, Avondlicht.NACHT.y, Avondlicht.NACHT.z).lerp(Color.WHITE, op)      # in de nacht wordt de plaat zelf ook donkerder getekend dan hij is (avond.gdshader)
	nacht = nacht.lerp(BIOS_GLOED, 0.55 * op)
	var dag := 0.0 if avond and _rol == null else _rolt if _rol != null else 1.0
	var k := nacht.lerp(_onderkant("achter") if laag_.a <= 0.0 else nacht, dag)
	_bios_k = k if _bios_k.a <= 0.0 else _bios_k.lerp(k, 0.12 if not Hoofd.rust else 1.0)
	k = _bios_k
	var y := _raam.position.y + HOOG * _f * _zoom.x
	var hoog := size.y - y
	var px := maxf(1.0, _f)
	var licht_ := dag if k.get_luminance() > 0.62 else 0.0
	var band := func(i: int) -> Color: return Stijl.PAPIER.lerp(k.darkened(0.06 * i).lerp(k.lerp(Stijl.PAPIER, 0.13 * i), licht_), sterk)
	for i in BIOS_BANDEN:                                 # een donkere grond wordt naar beneden toe steeds iets donkerder, een lichte juist lichter; met een rand van losse pixels ertussen
		var kleur: Color = band.call(i)
		var b := roundf((y + hoog * pow(i / float(BIOS_BANDEN), 0.8)) / px) * px
		_fond.draw_rect(Rect2(0, b, size.x, size.y - b), kleur)
		if i == 0: continue
		for x in int(size.x / px / 2.0) + 1: _fond.draw_rect(Rect2((x * 2 + i % 2) * px, b - px, px, px), kleur)
	for i in int(hoog * size.x / (px * px * 230.0)):      # losse streepjes, dicht bij het toneel het meest: zo is het grond en geen leeg vlak
		var q := pow(fposmod(i * 0.7548777, 1.0), 1.35)
		var kleur: Color = band.call(mini(BIOS_BANDEN - 1, int(BIOS_BANDEN * pow(q, 1.25))))
		kleur = kleur.lerp(kleur.darkened(0.09) if i % 3 else kleur.lightened(0.22), sterk)
		var p := Vector2(roundf(fposmod(i * 0.5698403 + 0.31, 1.0) * size.x / px), roundf((y + q * hoog) / px) + 1.0) * px
		var lang := px * (3 + i % 3)
		_fond.draw_rect(Rect2(p, Vector2(lang, px)), kleur)
		if i % 2: _fond.draw_rect(Rect2(p + Vector2(px * 2.0, px), Vector2(lang * 0.6, px)), kleur)
	_lijst.color = Stijl.RAND.lerp(k, sterk)

var _bios_k := Color.TRANSPARENT
## Ligt er een brede laag over de onderrand van de plaat (de zee die de haven in liep), dan gaat die eronder door: haar kleur, met hoeveel ze er van de rand bedekt.
func _onderste_laag() -> Color:
	var uit := Color.TRANSPARENT
	for id: String in _dingen:
		var s: Sprite2D = _dingen[id]["s"]
		if not s.visible or s.texture == null or s.texture.get_width() < BREED * 0.8 or s.position.y + s.offset.y + s.texture.get_height() < HOOG - 2.0: continue
		var naam := "%s/%s/%s" % [plek["id"], id, _dingen[id].get("naam", "")]
		if not _onderkanten.has(naam):
			var img := s.texture.get_image()
			var som := Vector4.ZERO
			var n := 0
			if img != null and not img.is_empty():
				if img.is_compressed(): img.decompress()
				for y in range(img.get_height() - 6, img.get_height()): for x in range(0, img.get_width(), 5):
					var c := img.get_pixel(x, y)
					som += Vector4(c.r * c.a, c.g * c.a, c.b * c.a, c.a)
					n += 1
			_onderkanten[naam] = Color(som.x / som.w, som.y / som.w, som.z / som.w, som.w / n) if som.w > n * 0.5 else Color.TRANSPARENT
		var k: Color = _onderkanten[naam]
		if k.a > 0.0: uit = Color(k, k.a * s.self_modulate.a)
	return uit

static var _onderkanten := {}
## De kleur waar de plaat onderaan mee ophoudt: het gemiddelde van de laatste rijen.
func _onderkant(soort: String) -> Color:
	var naam := "%s/%s/%s" % [plek["id"], soort, Platen.jaar]
	if _onderkanten.has(naam): return _onderkanten[naam]
	var t: Texture2D = Platen.beeld(plek["id"], soort)
	if t == null: t = Platen.beeld(plek["id"])
	var img := t.get_image() if t != null else null
	var som := Vector3.ZERO
	var n := 0
	if img != null and not img.is_empty():
		if img.is_compressed(): img.decompress()
		for y in range(img.get_height() - 8, img.get_height()): for x in range(0, img.get_width(), 5):
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				som += Vector3(c.r, c.g, c.b)
				n += 1
	_onderkanten[naam] = Color(som.x / n, som.y / n, som.z / n) if n > 0 else Stijl.PAPIER
	return _onderkanten[naam]

## Alleen ander licht, tot `tijd` weer iets anders zegt.
func zet_licht(soort: String) -> void:
	var t := {"jaar": Platen.jaar, "weer": str(gegevens.get("weer", "")), "licht": soort, "kleur": _kleur}
	if soort == "dag" and gloed > 0.5 and avond and not Hoofd.rust: _rol_binnen(t)
	else: zet_tijd(t, "zacht")

## De zon is op: zijn licht komt linksboven binnen en rolt over de plek. Dan pas komen de platen van de dag.
func _rol_binnen(t: Dictionary) -> void:
	if _rol != null: return
	var ver: float = plek["maat"][0] + HOOG * 0.5 + 130.0
	var was := gloed
	var sterren: Node2D = _toneel.get_node_or_null("sterren")
	var bleek: float = sterren.modulate.a if sterren != null else 0.0
	_rol = create_tween()
	_rol.tween_method(func(q: float) -> void:
		for m in _materialen: m.set_shader_parameter("rol", lerpf(0.0, ver, q))
		_rolt = q
		gloed = was * (1.0 - q)                              # de warme kleur over alles trekt mee weg (weer.gd)
		if sterren != null and is_instance_valid(sterren): sterren.modulate.a = bleek * maxf(0.0, 1.0 - q * 2.5)
		if _dingen.has("gloed"): _dingen["gloed"]["s"].self_modulate.a = clampf(1.6 - q * 1.8, 0.0, 1.0), 0.0, 1.0, ROL_S)
	_rol.tween_callback(func() -> void:
		_rol = null
		zet_tijd(t, "zacht"))

func zet_weer(soort: String, in_s := 6.0) -> void:
	gegevens["weer"] = soort
	if _leven != null: _leven.zet_weer(soort, in_s)

## Wie een lampje bij zich heeft in de nacht (hoogstens vier); zonder dit alleen je eigen dier.
func zet_lampje(figuur: String, aan := true) -> void:
	var id := _wie(figuur)
	_lampjes.erase(id)
	if aan: _lampjes.append(id)

## Alles wat er staat nog een keer, op zijn plaats, en dat verdwijnt langzaam: zo vloeit het nieuwe beeld in.
func _vervloei() -> void:
	for s: Sprite2D in [_achter, _voor] + _dingen.values().map(func(d: Dictionary) -> Sprite2D: return d["s"]):
		if not s.visible or s.texture == null or s.self_modulate.a < 0.02: continue
		var k := Sprite2D.new()
		k.self_modulate = s.self_modulate
		k.centered = false
		k.texture = s.texture
		k.offset = s.offset
		k.position = s.position
		k.z_index = s.z_index
		k.material = s.material
		_toneel.add_child(k)
		var t := k.create_tween()
		t.tween_property(k, "modulate:a", 0.0, VLOEI)
		t.tween_callback(k.queue_free)

## Dieren en wat er ligt bewegen: daar gaat het licht zelf zacht aan of uit.
func _dieren_mee(oud: ShaderMaterial) -> void:
	var m := _materiaal_dier if _materiaal_dier != null else oud
	if m == null or (_materiaal_dier != null and oud != null): return
	var wie: Array = _dieren.values()
	var ligt: Array = _ligt.values().map(func(v: Dictionary) -> Sprite2D: return v["s"])
	var naar := 1.0 if _materiaal_dier != null else 0.0
	if naar == 0.0:
		for n: Node2D in wie: n.zet_materiaal(m)
		for s: Sprite2D in ligt: s.material = m
		Avondlicht.zet_neer(m, _toneel.get_global_transform())
	m.set_shader_parameter("sterk", 1.0 - naar)
	var t := create_tween()
	t.tween_method(func(q: float) -> void: m.set_shader_parameter("sterk", q), 1.0 - naar, naar, VLOEI)
	if naar == 0.0: t.tween_callback(func() -> void:
		if _materiaal_dier != null: return
		for n: Node2D in _dieren.values(): n.zet_materiaal(null)
		for v: Dictionary in _ligt.values(): v["s"].material = null)

func _laat_golven() -> void:
	if _golf != null: _golf.kill()
	var breed: float = plek["maat"][0]
	Geluid.speel("kleurgolf" if Geluid.bestaat("kleurgolf") else "windvlaag")
	_golf = create_tween()
	_golf.tween_method(func(x: float) -> void:
		for m in _materialen: m.set_shader_parameter("golf", x)
		if randf() < 0.35: _deel.waai(Vector2(x - 6.0, randf_range(HOOG * 0.15, HOOG * 0.9)), 0.5), -14.0, breed + 14.0, GOLF)
	_golf.tween_callback(func() -> void: _kleur_was = "")

## Een ander jaargetijde: dezelfde plek, met wat er dan wel en niet is.
func _herbouw() -> void:
	plek = _wat_er_is(Platen.plek(plek["id"]))
	var er := {}
	for d: Dictionary in plek["dingen"]: er[d["id"]] = d
	for id: String in _dingen:
		var was: Dictionary = _dingen[id]
		if er.has(id): was["g"] = er[id]
		if was.get("uit", false) == er.has(id):          # ging weg, of is terug
			was["uit"] = not er.has(id)
			was["weg"] = was["uit"]
			was["s"].visible = er.has(id)
	for id: String in er: if not _dingen.has(id): _maak_ding(er[id])
	_lokt.clear()

func _wie(figuur: String) -> String:
	if _dieren.has(figuur): return figuur
	return "maatje" if figuur == "komma" or PratendPortret.figuren.get(figuur, {}).get("volgt", false) else figuur

## Een los ding beweegt met dezelfde stappen als een grapje, en blijft staan zoals het eindigt (tot het kind weggaat). "markt/kar" of "kar".
func toon(ding: String, stappen: Array) -> void:
	var id := ding.get_slice("/", 1) if ding.contains("/") else ding
	if not _dingen.has(id): return
	var d: Dictionary = _dingen[id]
	var tot := Time.get_ticks_msec() + 4000
	while d["bezig"] and Time.get_ticks_msec() < tot and not Hoofd.rust: await get_tree().process_frame      # er loopt nog een grapje
	var was: String = d.get("naam", "")
	d["bezig"] = true
	if d.get("weg", false):                              # wat er niet was, komt nu tevoorschijn; met `vloei` uit het niets, en niet uit zijn gewone beeld
		d["weg"] = false
		d["s"].visible = stappen.is_empty() or not stappen[0].has("vloei")
	for stap: Dictionary in stappen: await _stap(stap, d, id)
	d["bezig"] = false
	d["weg"] = not d["s"].visible
	_zet_blok(d)
	if d["naam"] != was and stappen.any(func(q: Dictionary) -> bool: return q.has("beeld") or q.has("vloei") or q.has("stijgt")) and not stappen[-1].has("terug"):
		d["lus"] = [d["naam"]]
	_beeld_nu(d)

## Een figuur doet wat er gezegd wordt: spring buk buig om zit val rol tol plons (in de dichtste plas); daarna staat hij weer waar hij stond. "*" = iedereen die hier staat. `klein`: zo zacht las het kind.
func opdracht(figuur: String, naam: String, klein := false) -> void:
	if figuur == "*":                                    # iedereen die hier staat, een tel na elkaar: samen dansen
		var laatste := ""
		for id: String in _dieren.keys():
			if not _dieren.has(id) or not _dieren[id].visible or _dieren[id].slaapt() or _dieren[id].houding in Dier.ZIT: continue
			if laatste != "":
				opdracht(laatste, naam, klein)
				await _wacht(130)
			laatste = id
		if laatste != "" and _dieren.has(laatste): await opdracht(laatste, naam, klein)
		return
	var n := dier(_wie(figuur))
	if n == null: return
	if naam == "om":
		if Hoofd.rust: return
		var hier: Vector2 = n.voxel
		var naar: int = n.kijkt
		var ver := 9.0 if klein else 17.0
		var weg := PackedVector2Array()
		for q: Vector2 in [Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2.ZERO]:
			var v: Vector2 = hier + (q - Vector2(0.5, 0.0) if q != Vector2.ZERO else q) * ver
			weg.append(v if q == Vector2.ZERO or _vloer.vrij(v) else hier)
		await n.ga(weg)
		if is_instance_valid(n): n.draai(naar)
		return
	if naam.begins_with("plons"):
		await _plons(n, klein, naam == "plons_samen")
		return
	if naam == "tol":
		Geluid.speel("zwiep")
		await n.tol(klein)
		return
	if naam in ["spring", "val"]: Geluid.speel("boing" if naam == "spring" else "plof")
	await n.opdracht(naam, klein)
	if naam == "val" and is_instance_valid(n): _deel.strooi("stof", n.voet(), 4 if klein else 10, 8.0 if klein else 18.0)

var _in_plas := {}                                          ## wie er nu in welke plas springt: ieder zijn eigen, als er genoeg zijn
const SAMEN := [Vector2(-42, -6), Vector2(42, -5), Vector2(-2, 13), Vector2(16, -20)]      ## met zijn allen in een plas: naast elkaar, zodat je ziet wie wie is
## Met een boog in de dichtste plas (een ding `plas...`), nog twee sprongetjes, en weer terug. Is er geen plas, dan spettert het waar hij staat. `samen`: iedereen in de
## grootste.
func _plons(n: Node2D, klein := false, samen := false) -> void:
	if Hoofd.rust: return
	var beste := ""
	var ver := 110.0
	if samen:
		var groot := 0.0
		for id: String in _dingen:
			if not id.begins_with("plas") or _dingen[id].get("weg", false) or not _dingen[id]["s"].visible or _vlak_ding(id, false).get_area() <= groot: continue
			groot = _vlak_ding(id, false).get_area()
			beste = id
	else: for id: String in _dingen:
		if not id.begins_with("plas") or _dingen[id].get("weg", false) or not _dingen[id]["s"].visible or _in_plas.values().has(id): continue
		var af: float = _vlak_ding(id, false).get_center().distance_to(n.voet())
		if af < ver:
			ver = af
			beste = id
	var plaats: Vector2 = SAMEN[_in_plas.size() % SAMEN.size()] if samen else Vector2(0.0, 2.0)
	_in_plas[n.wie] = beste
	var van: Vector2 = n.voet()
	var naar: Vector2 = _vlak_ding(beste, false).get_center() + plaats if beste != "" else van
	var z: int = n.z_index
	var z_daar := laag(naar) + 2
	n.halt()
	n.vast(true)
	n.zet_schaduw(false)
	if absf(naar.x - van.x) > 6.0: n.draai(0 if naar.x > van.x else 3)
	n.toon("juichA" if n.heeft("juichA") else "rust")
	var weg := naar - van
	var boog := func(a: Vector2, b: Vector2, hoog: float, s: float) -> void:
		var t := create_tween()
		t.tween_method(func(q: float) -> void: if is_instance_valid(n): n.lijf().position = (a.lerp(b, q) + Vector2(0.0, -4.0 * q * (1.0 - q) * hoog)).round(), 0.0, 1.0, s)
		await t.finished
	Geluid.speel("hup")
	await boog.call(Vector2.ZERO, weg, 16.0 if klein else 34.0, 0.46)
	for i in [0, 1, 2] if not klein else [0]:
		if not is_instance_valid(n) or not is_inside_tree(): return
		n.z_index = z_daar
		n.toon("juichA" if i % 2 or not n.heeft("juichB") else "juichB")
		Geluid.speel("plons" if i == 0 else "plonsje")
		_deel.strooi("druppel", naar, 22 if i == 0 else 12, 16.0)
		if beste != "" and not _dingen[beste]["bezig"]: _beweeg(_dingen[beste], 200.0, func(q: float) -> Vector2: return Vector2(0.0, -roundf(sin(q * PI) * 2.0)))
		await boog.call(weg, weg, 13.0, 0.26)
	if not is_instance_valid(n) or not is_inside_tree(): return
	n.z_index = z
	await boog.call(weg, Vector2.ZERO, 20.0, 0.36)
	_in_plas.erase(n.wie if is_instance_valid(n) else "")
	if is_instance_valid(n):
		n.zet_schaduw(true)
		n.vast(false)

## Een bewoner krijgt iets op zijn kop of rug (dracht.gd weet wat er is); "" = af. Jij en Komma dragen wat in de kast hangt.
func draag(figuur: String, stuk: String) -> void:
	var n := dier(_wie(figuur))
	if n != null: n.zet_op(stuk)

## Het praatwolkje tussen twee bewoners: {"id", "wie": [a, b]}; {} = weg. Staat een van de twee er niet, dan hangt er niets.
func zet_gesprekje(g: Dictionary) -> void:
	if _praatwolk != null and is_instance_valid(_praatwolk): _praatwolk.queue_free()
	_praatwolk = null
	if g.is_empty() or g["wie"].size() < 2: return
	var a := _prater(g["wie"][0])
	var b := _prater(g["wie"][1])
	if a == null or b == null: return
	_praatwolk = Praatwolk.new(g["id"], a, b)
	for bord: String in gegevens.get("ongelezen", []): _praatwolk.mijd.append(_vlak_ding(bord))
	_praatwolk._wissel()
	_toneel.add_child(_praatwolk)

## Wie er praat: een dier, of een ding waar iemand in zit (portret "haven/laars").
func _prater(figuur: String) -> Node2D:
	if _dieren.has(figuur): return _dieren[figuur]
	var ding := str(PratendPortret.figuren.get(figuur, {}).get("portret", "")).get_slice("/", 1)
	return Praatwolk.Ding.new(_vlak_ding(ding, false)) if _dingen.has(ding) else null

# ------------------------------------------------------------------ voor een speelvorm die hier speelt (kern/speelvorm.gd, dekt = false)
## Punten zijn kunstpixels van de plek; "voxel" staat erbij als het een plaats op de vloer is. Wat hier staat mag een vorm gebruiken, de rest is van de wereld.

## De vorm neemt de plek over: geen pijlen, je dier loopt niet uit zichzelf, en de vorm zegt hoe hoog het toneel schuift. null = de plek is weer van zichzelf.
func leen(vorm: Speelvorm) -> void:
	_vorm = vorm
	for p: Node2D in _pijlen.values(): p.visible = vorm == null
	if _praatwolk != null and is_instance_valid(_praatwolk): _praatwolk.visible = vorm == null
	if vorm != null: return
	_beeft.clear()
	van_dichtbij(1.0)
	zwijg()

## Hang hier iets aan en het schuift met de plek mee; laag(px) geeft de z_index die bij die plaats hoort. op_scherm: van de plek naar eenheden.
func toneel() -> Node2D: return _toneel
func laag(px: Vector2) -> int:
	var v := Platen.van_plek(plek, px)
	return Dier.laag(v.x + v.y)
func deeltjes() -> Deeltjes: return _deel
func maat() -> float: return _f * _zoom.z
func op_scherm(px: Vector2) -> Vector2: return _raam.get_transform() * _toneel.transform * px
func van_scherm(p: Vector2) -> Vector2: return _naar_px(p)
## Hetzelfde, maar in het hele beeld: voor een blad of een doek dat niet precies over de wereld ligt (het opengeslagen boek).
func in_beeld(px: Vector2) -> Vector2: return global_position + op_scherm(px)
## Wat er van de plek in beeld is als de camera stilstaat; kijk_op(x) zet hem met x in het midden.
func zicht() -> Rect2: return Rect2(_cam_doel, _zak / _f, _zicht(), minf(HOOG - _zak / _f, size.y / _f))
func kijk_op(x: float) -> void: _kijk_camera(x)
## Alles `keer` zo groot, met x in het midden. Liefst hele getallen, anders worden de pixels ongelijk.
func van_dichtbij(keer: float, x := 0.0, y := -1.0) -> void:
	_mik = x if keer > 1.0 else _zoom.y
	_zoom = Vector3(_zoom.x, _zoom.y if keer > 1.0 and _zoom.x > 1.02 and not Hoofd.rust else _mik, keer)      # al dichtbij: dan rijdt de camera er rustig heen
	if keer > 1.0: _nabij = Vector2(y, keer)
## Alles trilt even, zo ver en zo lang (s).
func beef(ver: Vector2, s: float) -> void: if not Hoofd.rust: _beeft = [ver, s, 0.0]

## Wie deze figuur hier is ("komma" is het maatje); null = niemand. En iedereen die er staat, op id.
func wie(figuur: String) -> Node2D: return _dieren.get(_wie(figuur))
func dieren() -> Dictionary: return _dieren

## Een staplek als voxel, en de vloer daartussen. Vector2.INF = zo'n staplek is er niet.
func staplek(naam: String) -> Vector2:
	var s := _staplek(naam)
	return Vector2(s[0], s[1]) if s.size() > 1 else Vector2.INF
## Een staplek kan hoger liggen dan de vloer (het brood in de mand): zet hem op die hoogte.
func til_op(n: Node2D, naam: String) -> void: if _staplek(naam).size() > 3: _til_op(n, _staplek(naam))
func staplek_kijkt(naam: String, anders := 0) -> int: return int(_staplek(naam)[2]) if _staplek(naam).size() > 2 else anders
func vrij(voxel: Vector2) -> bool: return _vloer.vrij(voxel)
func dichtbij(voxel: Vector2) -> Vector2: return _vloer.dichtbij(voxel)
## De weg erheen; `overal`: ook om jou en het maatje heen.
func route(n: Node2D, voxel: Vector2, overal := false) -> PackedVector2Array:
	if not overal: return _route(n, voxel)
	var druk: Array[Rect2i] = []
	for a: Node2D in _dieren.values(): if a != n and a.visible: druk.append(Rect2i(Vector2i(a.voxel.round()) - Vector2i(11, 11), Vector2i(22, 22)))
	return _vloer.route(n.voxel, voxel, druk)
## Voorbij een uitgang, uit beeld (voxel); INF = die is er niet.
func buiten(uitgang_: String) -> Vector2:
	for u: Dictionary in plek.get("uitgangen", []): if u["id"] == uitgang_ or u["naar"] == uitgang_: return _buiten(u)
	return Vector2.INF
## Welk deel van een dier hier achter een ding verdwijnt (0 tot 1), en of het in een deuropening staat.
func bedekt(px: Vector2) -> float: return _bedekt(px)
func in_de_deur(px: Vector2) -> bool: return _in_de_deur(px)

## Een ding, met of zonder zijn plek ervoor: {g (de gegevens), s (Sprite2D), px (voetpunt), schuif, naam (het beeldje van nu), lus, bezig, weg}; {} = het is er
## niet. Zet `bezig` en de wereld blijft eraf. zet_beeld() en toon() zijn voor altijd en voor de regie; wat hieronder staat is zolang de vorm speelt.
func ding(id: String) -> Dictionary: return _dingen.get(id.get_slice("/", 1) if id.contains("/") else id, {})
func dingen() -> Dictionary: return _dingen
func vlak_van(id: String) -> Rect2: return _vlak_ding(id, false)
## Waar er iemand uit een ding praat (`mond` in plek.json: [x, y, breed, hoog]); anders het hele ding.
func mond_van(id: String) -> Rect2:
	var m: Array = _dingen.get(id, {}).get("g", {}).get("mond", [])
	return Rect2(m[0], m[1], m[2], m[3]) if m.size() == 4 else _vlak_ding(id, false)
## De plaat van een beeldje van dit ding, waar die ook staat; null = dat heeft het niet.
func plaat_van(d: Dictionary, naam: String) -> Platen.Plaat:
	var vel := _vel(d["g"], naam)
	return Platen._plaat(vel, naam) if vel != "" else null
## Toont even een ander beeldje; "" = weer dat van zichzelf. Een beeldje dat het niet heeft doet niets.
func laat_zien(d: Dictionary, naam := "") -> void:
	if naam == "": _beeld_nu(d, true)
	elif _vel(d["g"], naam) != "": _beeld(d, naam)
func schuif_op(d: Dictionary, erbij := Vector2.ZERO) -> void: _plaats(d, erbij)
## Hoe iets nieuws er in het licht van nu uitziet: een dier (minder donker), of een ding.
func licht_voor(een_dier := true) -> ShaderMaterial: return _materiaal_dier if een_dier else _materiaal_ding
## Het kind schreef net iets op de wolken van papier.
func zet_woordwolkjes() -> void: Woordwolkjes.leg(self)
## De losse ballon van een ding is meteen weg.
func zwijg() -> void: if _ballon != null and is_instance_valid(_ballon): _ballon.hide()

## Een tik op de plek (in eenheden) waar de vorm niets mee deed. Er gaat niets open en niemand gaat lopen, maar niets is dood: wie er staat juicht, een
## klikgrapje speelt, iets los wiebelt, en anders glinstert het waar je tikt. `niet`: ids die van de vorm zijn.
func tik_zomaar(p: Vector2, niet: Array = []) -> void:
	var px := _naar_px(p)
	_deel.glans(px.round())
	for id: String in _dieren:
		if id in niet or _dieren[id].slaapt() or not _dieren[id].vlak().grow(-4.0).has_point(px): continue
		_dieren[id].doe(["blij", "wuif", "kijk"].pick_random(), 700)
		Geluid.speel("kies", -6.0)
		return
	var doel := _wat(p).trim_prefix("ding:")
	if not doel in niet and not _grapje_van(doel).is_empty() and str(_grapje_van(doel).get("zin", "")) == "":      # een zin hoort bij rondlopen
		Geluid.speel("tik")
		_grapje(_grapje_van(doel), false)
		return
	var los := _los_ding(px)
	if los != "" and not los in niet and not _dingen[los]["bezig"]: _tik_los(los)
	else: Geluid.speel("tinkel", -14.0)

# ------------------------------------------------------------------ vlakken

func _naar_px(p: Vector2) -> Vector2:
	return (_raam.get_transform() * _toneel.transform).affine_inverse() * p

func _naar_scherm(r: Rect2) -> Rect2:
	return _raam.get_transform() * _toneel.transform * r

func _vlak_ligt(v: Dictionary) -> Rect2:
	var s: Sprite2D = v["s"]
	return Rect2(v["px"] + s.offset, s.texture.get_size() if s.texture != null else Vector2(20, 20))

## Het vlak van een grapje of een los ding, in kunstpixels. Zonder `vlak` uit plek.json telt de plaat zoals die nu staat.
func _vlak_ding(id: String, tikvlak := true) -> Rect2:
	var g := _grapje_van(id)
	if g.has("vlak") and (tikvlak or not _dingen.has(g.get("ding", ""))) and not _dingen.get(g.get("ding", ""), {}).get("weg", false): return Rect2(g["vlak"][0], g["vlak"][1], g["vlak"][2], g["vlak"][3])
	var d: Dictionary = _dingen.get(g.get("ding", id), {})
	if d.is_empty() or d.get("weg", false): return Rect2()
	var s: Sprite2D = d["s"]
	if tikvlak and d["g"].has("vlak"): return Rect2(d["schuif"] + Vector2(d["g"]["vlak"][0], d["g"]["vlak"][1]), Vector2(d["g"]["vlak"][2], d["g"]["vlak"][3]))      # zonder de schaduw die in de plaat zit
	return Rect2(d["px"] + d["schuif"] + s.offset, s.texture.get_size() if s.texture != null else Vector2.ZERO)

func vlakken() -> Dictionary:
	var uit := {}
	if plek.is_empty(): return uit
	for u: Dictionary in plek.get("uitgangen", []): _erbij(uit, "uitgang:" + u["id"], Rect2(u["vlak"][0], u["vlak"][1], u["vlak"][2], u["vlak"][3]))
	# Een tweede grapje van iets dat zelf al te tikken is speelt alleen als het verhaal het vraagt (["grapje", "moeras/hut_klem"]).
	var zelf: Array = _tikbaar() + plek.get("grapjes", []).map(func(g: Dictionary) -> String: return g["id"])
	# Met "verhaal": true heeft het geen eigen tikvlak: de brievenbus die een weg naar binnen is en een keer boert.
	for g: Dictionary in plek.get("grapjes", []): if not g.get("verhaal", false) and (g.get("ding", g["id"]) == g["id"] or not g["ding"] in zelf): _erbij(uit, "ding:" + g["id"], _vlak_ding(g["id"]))
	for id: String in _tikbaar(): if _dingen.has(id): _erbij(uit, "ding:" + id, _vlak_ding(id))
	for id: String in _dieren: _erbij(uit, "dier:" + id, _dieren[id].vlak().grow_individual(-6, -4, -6, 0))
	for id: String in _ligt: _erbij(uit, "voorwerp:" + id, _vlak_ligt(_ligt[id]))
	if _praatwolk != null and is_instance_valid(_praatwolk): _erbij(uit, "praatje:" + _praatwolk.id, _praatwolk.vlak())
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
		"tijd": {"jaar": Platen.jaargetijde(), "licht": licht, "kleur": _kleur, "weer": gegevens.get("weer", "")},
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
	var dicht_ := _dicht(u)
	s.set_meta("vol", 1.0 if _alle.has(u["naar"]) else 0.5)
	s.modulate.a = 0.0 if u["id"] in gegevens.get("geen_pijl", []) else 0.5 if dicht_ else 1.0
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
	b.position.y = maxf(veilig().position.y + (62.0 if not Hoofd.boek else 8.0), r.position.y - b.size.y - 6.0)
	var w := create_tween()
	w.tween_property(b, "position:y", b.position.y - 6.0, 0.12)
	w.tween_interval(1.4)
	w.tween_property(b, "modulate:a", 0.0, 0.2)
	w.tween_callback(b.queue_free)

## Het naambord bij het binnenkomen.
func _naambord() -> void:
	if Hoofd.boek: return                                  # daar staat de naam boven aan de bladzij ernaast (Paneel)
	var b := PanelContainer.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Label.new()
	t.text = Dal.vul(str(plek.get("naam", "")))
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
