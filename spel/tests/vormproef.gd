# SPDX-License-Identifier: GPL-3.0-or-later
class_name VormProef
extends Proef
## Een speelvorm in zijn eigen verhaal: de echte plek met wat er dan bij staat, en gestart door de regie, zoals een kind hem krijgt.
##   verhaal = "aflevering5"                                    in _init()
##   var b := await open("koor_boem", {"plek": "haven", "maat": KLEIN})
##      ook: "stand" (van de vorige keer), "hint", "in" (iets anders dan in het verhaal), "vlaggen", "lot", "dal", "oor" ("geen" = met tikken; dat mag alleen in een proef), "door" (true = daarna gaat het verhaal verder)
##   await stap(st()["spel"]["zet"])      await speel_uit(b, 2)      uit = wat hij meldde, bewaard = elke stand

const KLEIN := Vector2i(360, 640)
var verhaal := ""
var h: Hoofd
var uit: Array = []
var bewaard: Array = []

static var _kas := {}
func gegevens() -> Dictionary:
	if not _kas.has(verhaal): _kas[verhaal] = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/%s/aflevering.json" % verhaal))
	return _kas[verhaal]
func spelen(vorm := "") -> Dictionary:
	var alle: Dictionary = gegevens().get("spelen", {}).duplicate()
	for id: String in alle.keys(): if vorm != "" and alle[id]["vorm"] != vorm: alle.erase(id)
	return alle

## Waar dit spel gespeeld wordt; zegt `in` het niet, dan maakt het niet uit.
func plek_van(id: String) -> String:
	var in_: Dictionary = spelen()[id].get("in", {})
	var mee: Array = in_["mee"].keys().filter(func(p: String) -> bool: return Platen.plekken().has(p)) if in_.get("mee") is Dictionary else []
	return str(in_.get("plek", mee[0] if not mee.is_empty() else gegevens()["wereld"]["start"]["plek"]))

## Elke vlag waar in `in` naar gevraagd wordt.
static func vlaggen_van(w: Variant) -> Array:
	var uit_ := []
	for q: Variant in (w.values() if w is Dictionary else w if w is Array else []): uit_.append_array(vlaggen_van(q))
	if w is Dictionary and w.get("mits") is String: uit_.append(w["mits"])
	return uit_

func open(id: String, o := {}) -> Speelvorm:
	await begin_verhaal(id, o)
	return await nog_eens(id, o)

## Het verhaal loopt en het kind staat waar dit spel gespeeld wordt; het spel zelf begint nog niet.
func begin_verhaal(id: String, o := {}) -> void:
	var oor: String = o.get("oor", "klaar")
	tikken_mag = oor == "geen"
	h = await hoofd(o.get("maat", Vector2i(360, 780)), oor)
	Staat.stel_in("mic_gevraagd", true)
	Staat.stel_in("liever_tikken", tikken_mag)
	Aflevering.dwing = o.get("lot", {})
	Dal.dwing = o.get("dal", {})
	Staat.boek = {"speler": "hond"}
	Staat.verhaal = {"aflevering": verhaal}
	Aflevering.laad(verhaal).begin("hond", 5)
	for v: String in o.get("vlaggen", []): Staat.zet(v)
	Staat.plek = o.get("plek", plek_van(id))
	Staat.verhaal = Staat.verhaal.merged({"begonnen": true, "intro": true})
	h.begin_verhaal()
	Verhaal.nu.afl.gegevens["aankomst"] = []                 # geen gesprek bij het binnenkomen
	for i in 60: if h.scherm == null or h.naam != "wereld": await beelden()
	await beelden(4)

## Hetzelfde verhaal, het spel (weer) erop.
func nog_eens(id: String, o := {}) -> Speelvorm:
	uit = []
	bewaard = []
	var s: Dictionary = Verhaal.nu.afl.gegevens["spelen"][id]
	s["in"] = s.get("in", {}).merged(o.get("in", {}), true)
	if not o.get("door", false): s["uit"] = {}
	if o.has("stand") or o.has("hint"): Staat.verhaal = Staat.verhaal.merged({"spel": {"id": id, "stand": o.get("stand", {}), "hint": o.get("hint", 0)}}, true)
	Verhaal.nu.doe([["speel", id]])
	for i in 60: if h.blad() == null: await beelden()
	var b := h.blad() as Speelvorm
	if b == null:
		fout("%s ligt er niet" % id)
		return null
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(st_: Dictionary) -> void: bewaard.append(st_))
	await beelden(5)
	return b

func ruim_op() -> void:
	h.stop_verhaal()
	Platen.leg_erbij()
	Platen.zet_jaar("")
	Aflevering.dwing = {}
	Dal.dwing = {}
	PratendPortret.figuren = {}
	Staat.stel_in("liever_tikken", false)
	super()

func st() -> Dictionary: return h.stand()

func vinger(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = p
	e.global_position = p
	_vp.push_input(e, true)

func _midden(naam: String) -> Vector2:
	var k: Dictionary = st()["knoppen"]
	if not k.has(naam):
		fout("%s is er niet; wel %s; %s" % [naam, k.keys(), st().get("spel")])
		return Vector2(-9, -9)
	var r: Array = k[naam]
	if minf(r[2], r[3]) < 43.9 and naam.get_slice("_", 0) not in ["pen", "kras"] and not naam.begins_with("woord"): fout("vlak '%s' is te klein: %s" % [naam, r])
	return Rect2(r[0], r[1], r[2], r[3]).get_center()

func tik(naam: String) -> void:
	vinger(_midden(naam), true)
	vinger(_midden(naam), false) if st()["knoppen"].has(naam) else vinger(Vector2(-9, -9), false)
	await beelden(2)

## Een stap zoals zet() hem geeft: met een vinger op het scherm.
func stap(z: Dictionary) -> void:
	if z.has("tik"): await tik(z["tik"])
	elif z.has("sleep"):
		var van := _midden(z["sleep"][0])
		var naar := _midden(z["sleep"][1])
		vinger(van, true)
		for i in range(1, 6):
			var e := InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
			e.position = van.lerp(naar, i / 5.0)
			e.global_position = e.position
			_vp.push_input(e, true)
		vinger(naar, false)
		await beelden(2)
	elif z.has("lees"):
		lees_zin((h.blad() as Speelvorm).strook.ronde, int(z["lees"]) - 1)
		await beelden(2)

## Wacht tot er iets te doen is; {} = het is uit (dan is b er misschien al niet meer).
func volgende(b) -> Dictionary:
	for i in 600:
		if not uit.is_empty() or not is_instance_valid(b): return {}
		var z: Dictionary = st().get("spel", {}).get("zet", {})
		if not z.is_empty(): return z
		await beelden()
	fout("er komt geen volgende zet: %s" % [st().get("spel")])
	return {}

## Speelt met zet() tot het uit is, of tot `tot`; `kaart` > 0 = altijd dat kaartje. De eerste `omwegen` keer iets dat niet helpt.
func speel_uit(b, omwegen := 0, kaart := 0, tot := Callable()) -> bool:
	for i in 900:
		if tot.is_valid() and tot.call(): return true
		var z := await volgende(b)
		if z.is_empty(): return not uit.is_empty()
		if tot.is_valid() and tot.call(): return true      # een zin is met voorlezen in een keer uit: het kan intussen al zover zijn
		var om: Dictionary = st()["spel"]["omweg"]
		if omwegen > 0 and not om.is_empty():
			z = om
			omwegen -= 1
		elif kaart > 0 and z.has("lees"): z = {"lees": kaart}
		await stap(z)
	fout("na 900 zetten nog niet uit: %s" % [st().get("spel")])
	return false

const BOEK: Array[Vector2i] = [Vector2i(852, 640), Vector2i(1280, 720)]      ## liggend: een tablet op zijn kant, en een laptop
## Speelt een vorm liggend uit, en kijkt bij elke stap of alles op zijn bladzij ligt (Proef.op_zijn_bladzij). `draait`: halverwege gaat het toestel rechtop en weer terug.
func speel_liggend(b, links: Array, wat: String, omwegen := 0, draait := false) -> bool:
	var n := [0]
	var wie := [b]                                         # als het spel uit is, is de vorm er niet meer
	var maat: Vector2i = _vp.size
	var kijk := func() -> bool:
		if is_instance_valid(wie[0]) and uit.is_empty(): op_zijn_bladzij(h, links, wat)
		n[0] += 1
		return draait and n[0] == 7
	if draait:
		if await speel_uit(b, omwegen, 0, kijk) and uit.is_empty():
			await draai(Vector2i(480, 640))
			past(h, wat + ", rechtop")
			await draai(maat)
	return await speel_uit(b, omwegen, 0, kijk)
