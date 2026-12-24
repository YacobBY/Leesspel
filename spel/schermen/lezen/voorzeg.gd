# SPDX-License-Identifier: GPL-3.0-or-later
class_name Voorzeg
extends PanelContainer
## Hulp bij een woord: het staat groot boven de zin en wordt gespeld. Elke letter licht op terwijl zijn naam klinkt (haa - ee - tee), dan is het even stil, en
## dan licht het hele woord op en klinkt het (het). Dit is het enige dat het spel nog verstaanbaar zegt: de opnames "letter/<letter>" en "woord/<woord>", of
## anders een Nederlandse stem van het toestel zelf. Is die er ook niet, dan lichten de letters nog steeds op.
##   Voorzeg.bij(doek, zin, 2)      het derde woord van een LeesZin; nog een keer hetzelfde woord: meteen het hele woord
##   Voorzeg.nu                     wat er nu staat, of null: er is er hoogstens een        Voorzeg.stop_nu()   weg ermee

const PER_LETTER := 0.5             ## s per letter
const VLOT := 0.4                   ## ... bij een woord van meer dan LANG letters
const LANG := 8
const TOESTEL := 0.75               ## ... en als het toestel de letter zegt: dat duurt langer, en we horen niet wanneer het klaar is
const RUST := 0.35                  ## na de laatste letter, voor het hele woord
const BLIJFT := 1.1                 ## zo lang blijft het woord nog staan als het uit is
const MAAT := 46                    ## van de letters; een lang woord wordt zoveel kleiner dat het past
const MAAT_RUIM := 60               ## ... op een tablet
const KLEINST := 14
const MARGE := 14.0
const GROEI := 1.22                 ## de letter die klinkt is zoveel groter
const GOUD := Color("ffd45e")

const NAMEN := {"a": "aa", "b": "bee", "c": "see", "d": "dee", "e": "ee", "f": "ef", "g": "gee", "h": "haa", "i": "ie", "j": "jee", "k": "kaa", "l": "el", "m": "em",
	"n": "en", "o": "oo", "p": "pee", "q": "kuu", "r": "er", "s": "es", "t": "tee", "u": "uu", "v": "vee", "w": "wee", "x": "iks", "y": "griekse ij", "z": "zet", "ij": "ij"}
## Een letter met een teken erop, en de komma boven in "foto's" (groep 5): zo heten ze als er een opname van is; tot dan klinkt de letter zonder teken, en zegt niemand de komma.
## opname in letter/ -> wat hij zegt. Welke er nog ontbreken: tmp/plan/niveau/LETTERS.md
const MET_TEKEN := {"é": "e_streepje", "è": "e_streepje", "ê": "e_dakje", "ë": "e_puntjes", "ï": "i_puntjes", "ö": "o_puntjes", "ü": "u_puntjes", "'": "komma"}
const ZEGT := {"e_streepje": "ee met een streepje", "e_dakje": "ee met een dakje", "e_puntjes": "ee met puntjes", "i_puntjes": "ie met puntjes", "o_puntjes": "oo met puntjes", "u_puntjes": "uu met puntjes", "komma": "hoge komma"}
## In deze woorden is het teken alleen nadruk, of kent groep 4 ze al: daar klinkt de gewone letter.
const GEWOON := ["één", "eén", "hé", "hè", "vóór"]
## Hier staan een i en een j naast elkaar die geen ij zijn.
const GEEN_IJ := ["minijurk", "minijurken", "kiwijam", "skijas", "skijack", "taxijuf"]
const ZONDER_TEKEN := {"a": "áàâäãå", "c": "ç", "e": "éèêë", "i": "íìîï", "n": "ñ", "o": "óòôöõ", "u": "úùûü", "y": "ýÿ"}

static var nu: Voorzeg:
	get: return nu if is_instance_valid(nu) and not nu.is_queued_for_deletion() else null

var zin: LeesZin                    ## het woord staat in deze zin; dan schuift het mee en licht het daar ook op
var nr := -1
var woord := ""
var fase := "letters"               ## letters, rust, woord
var bij_letter := -1                ## welke van `letters` nu klinkt
var letters: Array = []             ## [["H", "h", ""], ["ij", "ij", ""], ["é", "e", "e_streepje"], ["-", "", ""], ...]: wat er staat, de naam van zijn opname ("" = dat zegt niemand), en die van het teken erbij
var _hele := ["", ""]                ## het hele woord: [opname, wat het toestel zegt]
var _over := 0.0
var _vlak := Rect2()
var _tekst := ""
var _beeld := _Letters.new()

## "Vlieger," -> "vlieger"
static func kaal(w: String) -> String:
	var uit := ""
	for t in w.to_lower():
		if t.to_upper() != t.to_lower(): uit += t
	return uit

## Het hele woord: [naam van de opname, wat er te zeggen is]. Een komma boven telt mee, want "zo'n" is geen "zon": zo_n, foto_s. Een losse "'s" klinkt samen met het
## woord erna: "'s avonds". Dezelfde namen maakt gereedschap/stemmen/regels.py.
static func heel_woord(w: String, erna := "") -> Array:
	var kern := _kern(w).to_lower().replace("’", "'")
	if kern == "'s": return ["s_" + kaal(erna), "'s " + kaal(erna)] if erna != "" else ["s", "s"]
	var naam := ""
	for deel in kern.split("'"): naam += ("_" if naam != "" and kaal(deel) != "" else "") + kaal(deel)
	return [naam, kern if naam.contains("_") else naam]

## Zonder leestekens aan de buitenkant; alleen de komma van "'s" blijft staan.
static func _kern(w: String) -> String:
	var schoon := w
	while schoon != "" and kaal(schoon[0]) == "": schoon = schoon.substr(1)
	while schoon != "" and kaal(schoon[-1]) == "": schoon = schoon.left(-1)
	return "'" + schoon if schoon == "s" and w.contains("'s") or schoon == "s" and w.contains("’s") else schoon

## De letters van een woord zoals ze in de zin staan; ij is er een. Leestekens aan de buitenkant vallen weg, die erin (foto's) staan er.
static func spel(w: String) -> Array:
	var schoon := _kern(w)
	var gewoon := schoon.to_lower() in GEWOON
	var los := schoon.to_lower() in GEEN_IJ
	var uit := []
	var i := 0
	while i < schoon.length():
		var twee := schoon.substr(i, 2)
		if twee.to_lower() == "ij" and not los:
			uit.append([twee, "ij", ""])
			i += 2
			continue
		var t := schoon[i].to_lower().replace("’", "'")
		var teken: String = MET_TEKEN.get(t, "") if not gewoon else ""
		for k: String in ZONDER_TEKEN: if ZONDER_TEKEN[k].contains(t): t = k
		uit.append([schoon[i], t if NAMEN.has(t) else "", teken])
		i += 1
	return uit

## Woord `nr` van een zin, in `ouder` (het hele scherm).
static func bij(ouder: Control, zin_: LeesZin, nr_: int) -> Voorzeg:
	var v := nu
	if v != null and v.zin == zin_ and v.nr == nr_:
		v.meteen()
		return v
	stop_nu()
	v = Voorzeg.new()
	v.zin = zin_
	v.nr = nr_
	v._tekst = zin_.zin
	var rij := zin_.zin.split(" ")
	v._zet(rij[nr_], rij[nr_ + 1] if nr_ + 1 < rij.size() else "")
	ouder.add_child(v)
	v._volg()
	zin_.gloei = nr_
	var losjes: WeakRef = weakref(zin_)                          # een ballonnetje in de wereld kan intussen al weg zijn
	v.tree_exiting.connect(func() -> void:
		var z: LeesZin = losjes.get_ref()
		if z != null and z.gloei == nr_: z.gloei = -1)
	nu = v
	v._volgende()
	return v

static func stop_nu() -> void:
	if nu == null: return
	nu._stil()
	nu.queue_free()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(MARGE, 7), 3))
	_beeld.van = self
	add_child(_beeld)

func _zet(w: String, erna := "") -> void:
	woord = kaal(w)
	letters = spel(w)
	_hele = heel_woord(w, erna)
	if letters.is_empty():                   # een getal: dat zegt het toestel in een keer
		letters = [[w, "", ""]]
		woord = w
		_hele = [w, w]
	elif _is_snurk(): letters = [[letters.reduce(func(t: String, l: Array) -> String: return t + l[0], ""), "", ""]]

## De opname van letter i: met zijn teken als die er is, anders de gewone letter; "" = dat zegt niemand.
func _naam(i: int) -> String:
	return letters[i][2] if letters[i][2] != "" and Geluid.heeft_woord("letter/" + letters[i][2]) else letters[i][1]

## Boven het woord, en binnen het scherm; is daar geen plaats (een ballon bovenin), dan eronder: het woord zelf blijft te zien. Staat er intussen een andere zin, dan is dit klaar.
func _volg() -> void:
	if not is_instance_valid(zin) or zin.zin != _tekst or not zin.is_visible_in_tree():
		_stil()
		queue_free()
		return
	var ouder := get_parent() as Control
	_vlak = zin.woord_vlak(nr)
	_vlak.position -= ouder.global_position
	_beeld.pas(ouder.size.x - 12.0 - 2.0 * MARGE, MAAT_RUIM if ouder.size.x >= 480.0 else MAAT)
	reset_size()
	var m := size
	var y := _vlak.position.y - m.y - 8.0
	if y < 6.0: y = _vlak.end.y + 8.0 if _vlak.end.y + 8.0 + m.y <= ouder.size.y - 6.0 else 6.0
	var van := 6.0
	var tot := ouder.size.x - 6.0
	if Hoofd.boek and _vlak.end.x < 0.0:                         # een woord op de andere bladzij: een stem uit een gat in de plaat
		van = Hoofd.links.position.x - ouder.global_position.x + 6.0
		tot = -6.0
	position = Vector2(clampf(_vlak.get_center().x - m.x * 0.5, van, maxf(van, tot - m.x)), y).round()

func _volgende() -> void:
	bij_letter += 1
	while bij_letter < letters.size() and _naam(bij_letter) == "": bij_letter += 1
	if bij_letter >= letters.size():
		if fase == "letters" and letters.any(func(l: Array) -> bool: return l[1] != ""):
			fase = "rust"
			_over = RUST
		else: _heel()
	else:
		var naam := _naam(bij_letter)
		_over = maxf(VLOT if letters.size() > LANG else PER_LETTER, Geluid.stem_duur()) if klink("letter/" + naam, NAMEN.get(naam, ZEGT.get(naam, naam))) else TOESTEL
	_beeld.queue_redraw()

## "Zzz" spel je niet: dat is een snurkje.
func _is_snurk() -> bool: return woord.length() > 1 and woord.replace("z", "") == ""

func _heel() -> void:
	fase = "woord"
	bij_letter = letters.size()
	if _is_snurk():
		Geluid.speel("snurk")
		_over = 0.8 + BLIJFT
		_beeld.hup = 0.0
		return
	_over = (Geluid.stem_duur() if klink("woord/" + str(_hele[0]), _hele[1]) else TOESTEL) + BLIJFT
	_beeld.hup = 0.0

## Nog een tik: niet verder spellen, meteen het hele woord.
func meteen() -> void:
	_heel()
	_beeld.queue_redraw()

func _stil() -> void:
	if Geluid.stem_id().begins_with("letter/") or Geluid.stem_id().begins_with("woord/"): Geluid.zwijg()

## Speelt een opname, of vraagt het aan het toestel; false = dat laatste. Er is een stem in het spel, dus er klinken er nooit twee door elkaar. Terwijl het oor
## luistert is het spel stil; wie dit roept zet het oor dus eerst even uit.
static func klink(id: String, tekst: String) -> bool:
	var is_er := Geluid.stem(id)
	if OS.is_debug_build(): print("[proef] voorzeg %s %s" % [id, "opname" if is_er else "toestel"])
	if not is_er: Brug.stuur("zeg", {"tekst": tekst})
	return is_er

func _process(delta: float) -> void:
	if is_queued_for_deletion(): return
	_over -= minf(delta, 0.1)                # een hapering slaat geen letter over
	if _over <= 0.0:
		match fase:
			"letters": _volgende()
			"rust": _heel()
			_:
				queue_free()
				return
	_volg()

func stand() -> Dictionary:
	return {"woord": woord, "fase": fase, "letter": _naam(bij_letter) if bij_letter < letters.size() else ""}

## De letters naast elkaar. Wat geweest is blijft gekleurd; die nu klinkt staat groter op een gouden blokje.
class _Letters extends Control:
	var van: Voorzeg
	var maat := 0
	var hup := 1.0                           ## 0 tot 1: het hele woord springt even op
	var _x: Array[float] = []                ## het midden van elke letter
	var _b: Array[float] = []

	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE

	## De grootste letters waarmee het woord in `breed` past.
	func pas(breed: float, grootst: int) -> void:
		var m := grootst
		while m > Voorzeg.KLEINST and _meet(m) > breed: m -= 1
		if m != maat:
			maat = m
			queue_redraw()
		custom_minimum_size = Vector2(ceilf(_meet(m)), ceilf(Stijl.LEES.get_height(m)))

	func _meet(m: int) -> float:
		_x.clear()
		_b.clear()
		var x := m * 0.12                    # aan de kanten plaats voor het blokje
		for l: Array in van.letters:
			var b := Stijl.LEES.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
			_x.append(x + b * 0.5)
			_b.append(b)
			x += b + m * 0.09
		return x + m * 0.03

	func _process(delta: float) -> void:
		if hup >= 1.0: return
		hup = minf(1.0, hup + delta * 4.0)
		queue_redraw()

	func _draw() -> void:
		var heel := van.fase == "woord"
		var ci := get_canvas_item()
		var op := -5.0 * PixelVak.PX * sin(hup * PI) if heel and not Hoofd.rust else 0.0
		if heel: PixelVak._vorm(ci, Rect2(Vector2(-6.0, 1.0), size + Vector2(12.0, -2.0)), Voorzeg.GOUD, 3)
		var ruimte := 0.0                    # de letter die klinkt is breder: wat ernaast staat gaat even opzij
		if not heel and van.bij_letter < van.letters.size():
			var j := van.bij_letter
			var b := maxf(_b[j] * Voorzeg.GROEI + maat * 0.16, maat * 0.46)
			ruimte = minf((b - _b[j]) * 0.5 - maat * 0.03, Voorzeg.MARGE - 5.0)
			PixelVak._vorm(ci, Rect2(_x[j] - b * 0.5, -3.0, b, size.y + 6.0), Voorzeg.GOUD, 2)
		for i in van.letters.size():
			var nu_ := i == van.bij_letter
			var m := roundi(maat * Voorzeg.GROEI) if nu_ else maat
			var t: String = van.letters[i][0]
			var br := Stijl.LEES.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x
			var y := (size.y - Stijl.LEES.get_height(m)) * 0.5 + Stijl.LEES.get_ascent(m)
			var x := _x[i] + (0.0 if nu_ else -ruimte if i < van.bij_letter else ruimte)
			draw_string(Stijl.LEES, Vector2(x - br * 0.5, y + op), t, HORIZONTAL_ALIGNMENT_LEFT, -1, m, Stijl.GELEZEN if heel or i < van.bij_letter else Stijl.INKT)
