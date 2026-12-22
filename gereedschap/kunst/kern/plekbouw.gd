# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tekenlaag voor plekken. Een plek is een bestand plekken/<id>/plek.gd dat dit uitbreidt en twee dingen maakt:
##
##   extends "res://kern/plekbouw.gd"
##   func gegevens() -> Dictionary: return {...}     # naam, gebied, vloer, staan, uitgangen, grapjes, verstop -> plek.json
##   func bouw() -> void: ...                        # tekent met de functies hieronder
##
## MATEN. Het beeld is `b` x `h` kunstpixels. Voxel (x, y, z): x loopt naar rechtsonder, z naar linksonder, y omhoog.
## Een voxel is op het scherm 2 px opzij, 1 px omlaag en 2 px hoog. `o` is de pixel van voxel (0, 0, 0).
## Hoogten van de GROND zijn in pixels (2 px = 1 voxel), zodat een helling vloeiend is. De loopvloer blijft op hoogte 0.
## VOLGORDE. lucht en verte worden meteen getekend; grond, muren, spullen en vooraan pas na bouw(), in die volgorde.
## LICHT komt van rechtsboven, net als bij de dieren: de +x-kant is licht, de +z-kant heeft schaduw, slagschaduw valt naar links.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Gebied := preload("res://kern/gebied.gd")
const Jaar := preload("res://kern/jaargetijde.gd")     ## herfst, winter, lente; Jaar.nu == "" is de gewone (zomer)plek
const JaarModel := preload("res://kern/jaarmodel.gd")

enum {LUCHT, VERTE, GROND, WATER, MUUR, SPUL}
const SCHADUW := Vector3(0.80, 0.80, 0.91)
const SCHADUW_X := -0.14        ## zoveel voxels opzij per voxel hoogte
const SCHADUW_Z := 0.36
const DROP := 100               ## zo hoog (px) mag de grond hoogstens zijn

var id := ""
var map := ""                    ## de map van de plek, res://plekken/<id>
var b := 270
var h := 360
var o := Vector2i(135, 110)
var zaad := 1
var avond := false               ## true tijdens het bakken van avond.png; lucht() kiest dan zelf de avondlucht
var heeft_avond := false
var dingen: Array = []           ## losse dingen voor plek.json
var platen := {}                 ## naam -> Plaat voor dingen.png
var lichtjes: Array = []
var blok: Array = []             ## [x0, z0, x1, z1] waar iets staat (vanzelf, uit de onderste voxels)
var meldingen: Array = []
var aliassen := {}               ## naam -> [plaat, verschuiving], zie verschoven()
var zonder_dingen: Array = []    ## ids van dingen die er even niet zijn: geen schaduw en geen spiegelbeeld in de achtergrond (erbij/_bouw.gd)

var _kl := PackedInt32Array()
var _laag := PackedByteArray()
var wolken_ver := {}              ## pixels van verte("wolken..."): geen lucht, wel hemel (onderdelen/dek.gd)
var _voor: Image = null
var _x0 := 0
var _z0 := 0
var _nx := 0
var _nz := 0
var _hg := PackedInt32Array()    # hoogte in px
var _mt := PackedInt32Array()    # stof boven, -1 = niets
var _zy := PackedInt32Array()    # stof opzij
var _sch := PackedByteArray()    # 1 = in de schaduw
var _oev := PackedByteArray()    # water: afstand tot de oever x 4
var _ijs := PackedByteArray()    # winter: 1 = dicht, 2 = de rand van een wak
var _cel := PackedInt32Array()   # per pixel de cel eronder, -1 = geen
var _stoffen: Array = []
var _stof_nr := {}
var _spullen: Array = []
var _strooi: Array = []
var _drijvers: Array = []          # dingen die op het water dobberen: hun spiegelbeeld zit in de achtergrond
var _hooks: Array = []
var _muren: Array = []
var _gaten: Array = []
var _eigen_modellen = null
var _eigen_texturen = null
static var _voxels := {}
static var _platen := {}

# ------------------------------------------------------------------ in te vullen door de plek

func gegevens() -> Dictionary: return {}
func bouw() -> void: pass

# ------------------------------------------------------------------ opzet

## Eerste regel van bouw(). Breed 270, 405 of 540; hoog 360. `oorsprong` = de pixel van voxel (0, 0, 0).
func maat(breed := 270, hoog := 360, oorsprong := Vector2i(135, 110)) -> void:
	b = breed
	h = hoog
	o = oorsprong
	_kl.resize(b * h)
	_kl.fill(-1)
	_laag.resize(b * h)
	_cel.resize(b * h)
	_cel.fill(-1)
	var u0 := -o.x / 2 - 3
	var u1 := (b - o.x) / 2 + 3
	var w0 := -o.y - 4
	var w1 := h - o.y + DROP
	_x0 = floori((w0 + u0) / 2.0)
	_z0 = floori((w0 - u1) / 2.0)
	_nx = ceili((w1 + u1) / 2.0) - _x0 + 2
	_nz = ceili((w1 - u0) / 2.0) - _z0 + 2
	for a in [_hg, _mt, _zy, _sch, _oev]: a.resize(_nx * _nz)
	_mt.fill(-1)
	_zy.fill(-1)

## De pixel van een plek in voxels.
func pixel(x: float, z: float, y := 0.0) -> Vector2i:
	return Vector2i(roundi(o.x + (x - z) * 2.0), roundi(o.y + x + z - y * 2.0))

## Omgekeerd: de voxel (x, z) op de grond bij een pixel.
func voxel(px: float, py: float) -> Vector2:
	return Vector2((py - o.y + (px - o.x) / 2.0) / 2.0, (py - o.y - (px - o.x) / 2.0) / 2.0)

## Zet zelf een pixel (bijvoorbeeld in een `na_grond`-functie). `t` < 1 mengt met wat er al is.
func punt(x: int, y: int, k: Color, t := 1.0) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	var i := y * b + x
	var c := Art.rgb(k if Jaar.nu == "" else Jaar.kleur(k))
	_kl[i] = c if t >= 1.0 or _kl[i] < 0 else _meng(_kl[i], c, t)

## Laat `f` (zonder argumenten) tekenen als grond en muren af zijn, voor de spullen erop komen.
func na_grond(f: Callable) -> void:
	_hooks.append(f)

# ------------------------------------------------------------------ gebieden op de grond

func ovaal(x: float, z: float, rx: float, rz: float) -> Gebied: return Gebied.Ovaal.new(x, z, rx, rz)
func vak(x0: float, z0: float, x1: float, z1: float) -> Gebied: return Gebied.Vak.new(x0, z0, x1, z1)
func veelhoek(punten: Array) -> Gebied: return Gebied.Veelhoek.new(punten)
func strook(punten: Array, breed: float) -> Gebied: return Gebied.Strook.new(punten, breed)
func samen(a: Gebied, c: Gebied) -> Gebied: return Gebied.Samen.new(a, c, false)
func zonder(a: Gebied, c: Gebied) -> Gebied: return Gebied.Samen.new(a, c, true)
func overal() -> Gebied: return Gebied.new()

# ------------------------------------------------------------------ texturen

## Een textuur op naam: "gras", "gras/bloemen", of "eigen/<soort>" uit plekken/<id>/texturen.gd.
## `opties`: kleur (Color: maakt elke textuur in die kleur), zaad.
func _stof(naam: String, opties := {}) -> int:
	var sl := naam + str(opties)
	if _stof_nr.has(sl): return _stof_nr[sl]
	if Jaar.nu != "": naam = Jaar.stofnaam(naam)
	var d := naam.split("/")
	var scr = _texturen() if d[0] == "eigen" else null
	if d[0] != "eigen":
		if not FileAccess.file_exists("res://texturen/%s.gd" % d[0]):
			push_error("Plek: textuur '%s' bestaat niet, zie LIJST.md" % naam)
			return _stof("gras")
		scr = load("res://texturen/%s.gd" % d[0])
	var soort := d[1] if d.size() > 1 else ""
	if not soort in scr.SOORTEN: push_error("Plek: '%s' kent geen soort '%s', wel %s" % [d[0], soort, scr.SOORTEN])
	var s := {"f": Callable(scr, "kleur"), "soort": soort, "zaad": int(opties.get("zaad", zaad)), "naam": d[0], "rek": Vector3.ONE, "tint": opties.has("kleur")}
	var som := Vector3.ZERO
	if s.tint or Jaar.nu != "":
		for i in 64:
			var c: Color = s.f.call(Vector2i(i % 8 * 3, i / 8 * 3), Vector2i(i % 8 * 5, i / 8 * 5), s.zaad, soort)
			som += Vector3(c.r, c.g, c.b) / 64.0
	if Jaar.nu != "": s["jaar"] = Jaar.stof(naam, opties.get("kleur", Color(som.x, som.y, som.z)))
	if s.tint:
		var k: Color = opties["kleur"]
		s["licht"] = (som.x + som.y + som.z) / 3.0
		s["rek"] = Vector3(k.r, k.g, k.b)
	_stoffen.append(s)
	_stof_nr[sl] = _stoffen.size() - 1
	return _stoffen.size() - 1

## `hoe` en `boven` tellen alleen in een ander jaargetijde: zie Jaar.stofkleur().
func _kleur(s: Dictionary, p: Vector2i, px: Vector2i, hoe := "", boven := true) -> int:
	var c: Color = s.f.call(p, px, s.zaad, s.soort)
	if c.a < 0.5: return -1
	if s.tint:
		var l: float = (c.r + c.g + c.b) / 3.0 / s.licht
		var r: Vector3 = s.rek
		c = Color(minf(1.0, r.x * l), minf(1.0, r.y * l), minf(1.0, r.z * l))
	if Jaar.nu != "" and (hoe != "" or not Jaar.binnen): c = Jaar.stofkleur(hoe if hoe != "" else s.jaar, p, px, s.zaad, c, boven)
	return Art.rgb(c)

func _texturen():
	if _eigen_texturen == null: _eigen_texturen = load(map + "/texturen.gd")
	return _eigen_texturen

# ------------------------------------------------------------------ lucht en verte (meteen getekend, in pixels)

## Lucht van rij 0 tot `tot`, in trapjes. `soort`: dag ochtend avond nacht mist winter, of een rij kleuren.
## `opties`: zon (Vector2i) of maan (Vector2i), wolken (aantal), zaad, avond (soort voor avond.png, gewoon "avond").
func lucht(soort = "dag", tot := 110, opties := {}) -> void:
	if avond: soort = opties.get("avond", "avond")
	var rij: Array = Palet.LUCHT[soort] if soort is String else soort
	if Jaar.nu != "": rij = Jaar.lucht(soort, rij)
	var n := rij.size()
	for y in mini(tot, h):
		var t := float(y) / tot * n
		var i := mini(int(t), n - 1)
		var rest := t - i
		for x in b:
			var j := i
			# de overgang tussen twee trappen: om en om, zodat het pixelwerk blijft
			if i + 1 < n and ((rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2)): j = i + 1
			_kl[y * b + x] = Art.rgb(rij[j])
	var donker: bool = avond or (soort is String and soort == "nacht")
	if donker:
		for i in 46 * b / 270:
			var x := Ruis.heel(i, 3, zaad) % b
			var y := Ruis.heel(i, 4, zaad) % maxi(1, tot * 6 / 10)
			punt(x, y, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
			if i % 11 == 0:
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: punt(x + d.x, y + d.y, Color("#FFF6D8"), 0.35)
	var hemel = opties.get("maan" if donker else "zon", opties.get("zon", opties.get("maan")))
	if hemel != null: _zon(hemel if Jaar.nu == "" or donker else Jaar.zon(hemel, tot), donker, rij)
	for i in int(opties.get("wolken", 0)):
		var z: int = opties.get("zaad", zaad)
		wolk(Ruis.heel(i, 11, z) % b, 12 + int((tot * 0.62 - 12) * Ruis.punt(i, 12, z)), 26 + Ruis.heel(i, 13, z) % 30, z + i)

func _zon(p: Vector2i, maan: bool, rij: Array) -> void:
	var trap: Array = rij.map(func(k): return Art.rgb(k))
	var r := 9
	for y in range(-26, 27):
		for x in range(-26, 27):
			var d := sqrt(x * x + y * y)
			if d < r: punt(p.x + x, p.y + y, Color("#FFF9E4") if not maan else (Color("#FFF3CF") if (x + 3) * (x + 3) + (y - 2) * (y - 2) < 64 else Color("#EFE0C4")))
			elif d < 25 and p.x + x >= 0 and p.x + x < b and p.y + y >= 0 and p.y + y < h:
				# de gloed is gewoon een trap of twee verderop in de lucht: geen nieuwe kleuren
				var i := (p.y + y) * b + p.x + x
				var nr := trap.find(_kl[i])
				if nr >= 0: _kl[i] = trap[mini(nr + (2 if d < 15 else 1), trap.size() - 1)]

## Een wolk met een platte onderkant; (x, y) is het midden van de onderkant.
func wolk(x: int, y: int, breed: int, z := 1) -> void:
	var boven := Color("#FFFFFF") if not avond else Color("#F3C3BE")
	var onder := Color("#E3ECF6") if not avond else Color("#B796C0")
	var bol: Array = []
	var n := 3 + breed / 14
	for i in n:
		var t := (i + 0.5) / n
		var r := breed * (0.10 + 0.13 * sin(t * PI) + 0.05 * Ruis.punt(i, 1, z))
		bol.append(Vector3(x - breed / 2.0 + breed * t, y - r * 0.55, r))
	for py in range(y - breed / 2, y + 1):
		for px in range(x - breed * 3 / 4, x + breed * 3 / 4):
			var beste := -9.0
			for q: Vector3 in bol: beste = maxf(beste, 1.0 - Vector2(px - q.x, (py - q.y) * 1.15).length() / q.z)
			if beste < 0.0: continue
			var schaduw := py > y - 3 or (beste < 0.34 and py > y - breed / 6 and Ruis.punt(px / 3, py / 2, z) < 0.55)
			punt(px, py, onder if schaduw else boven, 0.92)

## Een strook in de verte: heuvels, bos, bergen, zee, huizen, veld ... met de voet op rij `voet` en `hoog` px hoog.
## `opties`: nevel (0..1, hoe ver weg), nevelkleur, kleur, zaad, schuif (px opzij).
func verte(naam: String, voet: int, hoog: int, opties := {}) -> void:
	var s: Dictionary = _stoffen[_stof(naam, opties)]
	var nevel: float = opties.get("nevel", 0.0)
	var nk := Art.rgb(opties.get("nevelkleur", Color("#DDEBF2") if not avond else Color("#B493BC")))
	var dx: int = opties.get("schuif", 0)
	var hoe := ""
	if Jaar.nu != "":
		hoe = Jaar.stof_ver(s)
		if not avond: nk = Art.rgb(Jaar.nevel(opties.get("nevelkleur", Color("#DDEBF2"))))
	var gloed := [Art.rgb(Palet.LICHT), Art.rgb(Palet.LICHT_D), Art.rgb(Palet.VUUR)]
	for y in hoog:
		var py := voet - 1 - y
		if py < 0 or py >= h: continue
		for x in b:
			var c := _kleur(s, Vector2i(x + dx, y), Vector2i(x + dx, hoog), hoe)
			if c < 0: continue
			_kl[py * b + x] = _meng(c, nk, nevel) if nevel > 0.0 and not (avond and gloed.has(c)) else c
			_laag[py * b + x] = VERTE
			if naam.begins_with("wolken"): wolken_ver[py * b + x] = true
			elif not wolken_ver.is_empty(): wolken_ver.erase(py * b + x)

# ------------------------------------------------------------------ grond

func _i(x: int, z: int) -> int:
	return (x - _x0) * _nz + z - _z0

func _in(x: int, z: int) -> bool:
	return x >= _x0 and z >= _z0 and x < _x0 + _nx and z < _z0 + _nz

## De grond, van de einder (rij `top`) tot onder in beeld en tot beide zijranden.
## `opties`: golf (px, bollende einder), zij (textuur van afgronden), kamer (true = alleen x >= 0 en z >= 0), kleur, zaad.
func grond(naam: String, top := -1, opties := {}) -> void:
	var m := _stof(naam, _tex_opties(opties))
	var zij := _stof(opties.get("zij", "aarde"))
	if top < 0: top = o.y
	var golf: float = opties.get("golf", 0.0)
	var kamer: bool = opties.get("kamer", false)
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var i := (x - _x0) * _nz + z - _z0
			if kamer:
				if x < 0 or z < 0: continue
			else:
				var g := top - o.y
				if golf > 0.0: g += int((Ruis.vlek((x - z) * 2.0 + 900.0, 0.0, 46.0, zaad + 3) - 0.5) * 2.0 * golf)
				if x + z < g: continue
			_mt[i] = m
			_zy[i] = zij

func _tex_opties(op: Dictionary) -> Dictionary:
	var uit := {}
	for k in ["kleur", "zaad"]:
		if op.has(k): uit[k] = op[k]
	return uit

func _elke(g: Gebied, marge: float, f: Callable) -> void:
	var x0 := maxi(_x0, floori(g.kader.position.x - marge))
	var x1 := mini(_x0 + _nx - 1, ceili(g.kader.end.x + marge))
	var z0 := maxi(_z0, floori(g.kader.position.y - marge))
	var z1 := mini(_z0 + _nz - 1, ceili(g.kader.end.y + marge))
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var i := (x - _x0) * _nz + z - _z0
			if _mt[i] < 0: continue
			var a := g.af(x, z)
			if a < marge: f.call(i, a, x, z)

## Verf een stuk grond: pad, veldje, plein, kleed. `opties`: rand (textuur om het gebied heen), randbreed (voxels),
## rafel (0..1, hoe slordig de rand is), kleur, zaad.
func vlak(g: Gebied, naam: String, opties := {}) -> void:
	var m := _stof(naam, _tex_opties(opties))
	var rand := _stof(opties["rand"]) if opties.has("rand") else -1
	var rb: float = opties.get("randbreed", 1.6) if rand >= 0 else 0.0
	var rafel: float = opties.get("rafel", 0.0)
	_elke(g, rb + rafel * 3.0, func(i: int, a: float, x: int, z: int) -> void:
		if rafel > 0.0: a += (Ruis.punt(x, z, 91) - 0.5) * 4.0 * rafel
		if a < 0.0: _mt[i] = m
		elif a < rb: _mt[i] = rand)

## Een pad langs punten [[x, z], ...].
func pad(punten: Array, breed: float, naam := "aarde/pad", opties := {}) -> void:
	var op := {"rafel": 0.25}
	op.merge(opties, true)
	vlak(strook(punten, breed).ruw(op.get("ruw", 1.2)), naam, op)

## Til de grond op (of zak: `px` onder nul). `helling` = zoveel voxels glooiing; 0 = een steile kant met textuur `zij`.
## `opties`: zij, top (textuur bovenop).
func verhoog(g: Gebied, px: int, helling := 0.0, opties := {}) -> void:
	var zij := _stof(opties["zij"]) if opties.has("zij") else -1
	var top := _stof(opties["top"]) if opties.has("top") else -1
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void:
		if helling <= 0.0: _hg[i] += px
		else:
			var t := clampf(-a / helling, 0.0, 1.0)
			_hg[i] += roundi(px * t * t * (3.0 - 2.0 * t))
		_hg[i] = mini(_hg[i], DROP - 2)
		if zij >= 0: _zy[i] = zij
		if top >= 0: _mt[i] = top)

## Water. `opties`: diep (px onder de grond, 5), soort (textuur, "water"), oever (textuur van de rand, "zand", "" = geen),
## oeverbreed (voxels, 2.5), glooi (true = de oever loopt schuin af), zij (textuur van de steile kant).
func water(g: Gebied, opties := {}) -> void:
	var diep: int = opties.get("diep", 5)
	var m := _stof(opties.get("soort", "water"), _tex_opties(opties))
	_stoffen[m]["water"] = true
	var oe: String = opties.get("oever", "zand")
	var om := _stof(oe) if oe != "" else -1
	var ob: float = opties.get("oeverbreed", 2.5) if om >= 0 else 0.0
	var zij := _stof(opties.get("zij", "aarde"))
	var glooi: bool = opties.get("glooi", true)
	_elke(g, ob, func(i: int, a: float, x: int, z: int) -> void:
		if a < 0.0:
			_mt[i] = m
			_hg[i] = -diep
			_oev[i] = clampi(int(-a * 4.0) + 1, 1, 255)
		elif not _is_water(i):
			if a + (Ruis.punt(x, z, 7) - 0.5) < ob: _mt[i] = om
			_zy[i] = zij
			if glooi: _hg[i] = mini(_hg[i], -maxi(0, roundi((diep - 2) * (1.0 - a / maxf(ob, 0.1))))))

func _is_water(i: int) -> bool:
	return _mt[i] >= 0 and _stoffen[_mt[i]].has("water")

## Hoogte van de grond in px op een plek.
func hoogte(x: float, z: float) -> int:
	var xi := roundi(x)
	var zi := roundi(z)
	return _hg[_i(xi, zi)] if _in(xi, zi) else 0

func is_water(x: float, z: float) -> bool:
	return _in(roundi(x), roundi(z)) and _is_water(_i(roundi(x), roundi(z)))

## Strooi stempels (sprietjes, bloemen, steentjes; zie LIJST.md) over een gebied. `aantal` stuks.
## `opties`: zaad, op (alleen op deze textuurfamilies, standaard overal behalve water), groep (zoveel bij elkaar).
func strooi(namen, g: Gebied, aantal: int, opties := {}) -> void:
	if namen is String: namen = [namen]
	var z: int = opties.get("zaad", zaad + _strooi.size() * 13)
	var groep: int = opties.get("groep", 1)
	_strooi.append([namen, g, aantal, opties, z, groep])

# ------------------------------------------------------------------ binnen: muren en gaten

## Een kamer: vloer met de hoek in voxel (0, 0) en twee muren. De linker muur is "x" (loopt langs z), de rechter "z" (langs x).
## `opties`: hoog (voxels; 0 = tot boven in beeld), kleur (Color voor de muur), kleur_z (andere kleur rechts),
## plint (Color), lambri (textuur) met lambrihoog (voxels), vloerkleur, muur_z (andere textuur rechts).
func kamer(muur: String, vloer: String, opties := {}) -> void:
	var vo := {"kamer": true, "zij": opties.get("zij", "aarde")}
	if opties.has("vloerkleur"): vo["kleur"] = opties["vloerkleur"]
	grond(vloer, -1, vo)
	for kant: String in ["x", "z"]:
		var naam: String = opties.get("muur_z", muur) if kant == "z" else muur
		var mo := {}
		if opties.has("kleur"): mo["kleur"] = opties["kleur"]
		if kant == "z" and opties.has("kleur_z"): mo["kleur"] = opties["kleur_z"]
		_muren.append({"kant": kant, "stof": _stof(naam, mo), "hoog": int(opties.get("hoog", 0)), "plint": opties.get("plint"),
			"lambri": _stof(opties["lambri"], {"kleur": opties["lambrikleur"]} if opties.has("lambrikleur") else {}) if opties.has("lambri") else -1, "lh": int(opties.get("lambrihoog", 16))})

## Een gat in een muur: raam, deur, grotopening. Je ziet erdoor wat lucht() en verte() daar tekenden.
## `muur` "x" of "z"; `van` = plek langs de muur, `y` = onderkant (0 = deur), alles in voxels.
## `opties`: vorm ("recht" "boog" "rond" "grillig"), dik (muurdikte 3), lijst (Color of null), ruit ([kolommen, rijen]),
## achter (Color: een dicht gat in die kleur, voor een nis of een donkere gang).
func gat(muur: String, van: float, y: float, breed: float, hoog: float, opties := {}) -> void:
	var g := {"m": muur, "a": van, "y": y, "b": breed, "h": hoog, "vorm": "recht", "dik": 3.0, "lijst": Palet.HOUT[3], "ruit": null, "achter": null}
	g.merge(opties, true)
	_gaten.append(g)

func _in_gat(g: Dictionary, a: float, y: float, groei := 0.0) -> bool:
	var x0: float = g.a - groei
	var x1: float = g.a + g.b + groei
	var y0: float = g.y - (groei if g.y > 0.0 else 0.0)
	var y1: float = g.y + g.h + groei
	if a < x0 or a >= x1 or y < y0 or y >= y1: return false
	match g.vorm:
		"boog":
			var r: float = (x1 - x0) / 2.0
			if y > y1 - r: return Vector2(a - (x0 + r), y - (y1 - r)).length() < r + 0.2
		"rond":
			return Vector2((a - (x0 + x1) / 2.0) / (x1 - x0), (y - (y0 + y1) / 2.0) / (y1 - y0)).length() < 0.5
		"grillig":
			var n := (Ruis.vlek(a + 60.0, y, 5.0, zaad) - 0.5) * 0.22
			var dy: float = (y - y0) / (y1 - y0)
			return Vector2((a - (x0 + x1) / 2.0) / (x1 - x0), dy * 0.52 if g.y <= 0.0 else dy - 0.5).length() < 0.47 + n
	return true

func _teken_muren() -> void:
	for m in _muren:
		var links: bool = m.kant == "x"
		var licht = Art.P_RECHTS if links else Art.P_LINKS.lerp(Vector3.ONE, 0.35)
		var s: Dictionary = _stoffen[m.stof]
		var ls = _stoffen[m.lambri] if m.lambri >= 0 else null
		var gaten := _gaten.filter(func(g): return g.m == m.kant)
		var hoogpx: int = m.hoog * 2
		var ver := 0 if links else 420       # anders zijn de twee muren elkaars spiegelbeeld
		var x0 := 0 if links else maxi(0, o.x)
		var x1 := mini(b, o.x) if links else b
		for px in range(x0, x1):
			var ap := (o.x - 1 - px) if links else px - o.x
			var voet := o.y + ap / 2 + 1
			for py in range(0, mini(h, voet)):
				var yp := voet - 1 - py
				var i := py * b + px
				if hoogpx > 0 and yp >= hoogpx:
					if yp < hoogpx + 6: _kl[i] = Art.rgb(Palet.PLEISTER[0]) if not m.has("bovenkant") else Art.rgb(m.bovenkant)
					if yp < hoogpx + 6: _laag[i] = MUUR
					continue
				var af := ap / 2.0
				var yf := yp / 2.0
				var klaar := false
				for g in gaten:
					if _in_gat(g, af, yf):
						var d := 0.0
						# de kijklijn gaat schuin de muur in: naar de hoek toe en omlaag
						while d < g.dik and _in_gat(g, af - d, yf - d): d += 0.5
						if d < g.dik:
							var dorpel := not _in_gat(g, af, yf - d)
							var k: Color = (g.lijst if g.lijst != null else Palet.STEEN[2])
							_kl[i] = Art._licht(Art.rgb(k), 0.25) if dorpel else Art._donker(Art.rgb(k), Vector3(0.74, 0.70, 0.80) if links else Vector3(0.93, 0.90, 0.92))
							_laag[i] = MUUR
						elif g.achter != null:
							_kl[i] = Art.rgb(g.achter)
							_laag[i] = MUUR
						elif g.ruit != null:
							var fa: float = fposmod((af - g.a) / g.b * g.ruit[0], 1.0) * g.b / g.ruit[0]
							var fy: float = fposmod((yf - g.y) / g.h * g.ruit[1], 1.0) * g.h / g.ruit[1]
							if (fa < 1.0 and af - g.a > 1.5) or (fy < 1.0 and yf - g.y > 1.5):
								_kl[i] = Art._donker(Art.rgb(g.lijst if g.lijst != null else Color.WHITE), licht)
								_laag[i] = MUUR
							elif _kl[i] >= 0: _kl[i] = Art._licht(_kl[i], 0.34 if int(af + yf * 0.5) % 11 in [2, 3, 6] else 0.10)
						klaar = true
						break
				if klaar: continue
				for g in gaten:
					if g.lijst != null and _in_gat(g, af, yf, 2.0):
						var boven: bool = yf >= g.y + g.h + 1.0
						_kl[i] = Art._donker(Art._licht(Art.rgb(g.lijst), 0.22 if boven else 0.0), licht)
						if not _in_gat(g, af, yf, 1.5): _kl[i] = Art._donker(_kl[i], 0.72)
						_laag[i] = MUUR
						klaar = true
						break
				if klaar: continue
				var c: int
				if ls != null and yp < m.lh * 2:
					c = _kleur(ls, Vector2i(ap / 2 + ver, yp / 2), Vector2i(ap + ver * 2, yp))
					if yp >= m.lh * 2 - 3: c = Art._licht(c, 0.3) if yp == m.lh * 2 - 1 else Art._donker(c, 0.9)
				else: c = _kleur(s, Vector2i(ap / 2 + ver, yp / 2), Vector2i(ap + ver * 2, yp))
				if m.plint != null and yp < 6: c = Art._licht(Art.rgb(m.plint), 0.25) if yp == 5 else Art.rgb(m.plint)
				if c < 0: continue
				if ap < 2 or (ap < 6 and (ap + py) % 2 == 0): c = Art._donker(c, 0.94)        # de hoek
				if ls != null and yp >= m.lh * 2 and yp < m.lh * 2 + 2: c = Art._donker(c, 0.88)
				if hoogpx == 0 and py < 44: c = Art._donker(c, 0.95 if py >= 26 else (0.90 if py >= 10 else 0.85))   # donkerder naar het dak
				_kl[i] = Art._donker(c, licht)
				_laag[i] = MUUR

# ------------------------------------------------------------------ spullen

func _tabel_eigen() -> Dictionary:
	if _eigen_modellen == null:
		var p := map + "/modellen.gd"
		_eigen_modellen = load(p).tabel() if FileAccess.file_exists(p) else {}
	return _eigen_modellen

## Voxels (Array) of een getekend plaatje (Plaat) van een eigen of gedeeld model.
func _model(naam: String, p: Dictionary):
	var sl := Jaar.nu + naam + str(p)
	if _voxels.has(sl): return _voxels[sl]
	var t := _tabel_eigen()
	var v
	if Jaar.nu == "": v = t[naam].call(p) if t.has(naam) else Art.model(naam, p)
	else: v = _model_nu(t, naam, p)
	if v is Array:
		for _k in int(p.get("draai", 0)): v = Art.kwartslag(v)
		if Jaar.nu != "": v = JaarModel.voxels(naam, p, v)
	_voxels[sl] = v
	return v

## Het model van dit jaargetijde: soms een ander (tulpen worden paddenstoelen), soms niets. Bakt een model zelf een Plaat uit voxels, dan
## krijgt Art.bak() via Jaar.bezig de naam mee en komen blad en sneeuw daar goed.
func _model_nu(t: Dictionary, naam: String, p: Dictionary):
	var m := JaarModel.model(naam, p)
	if m[0] == "": return []
	Jaar.bezig = [m[0], m[1]]
	var v = t[m[0]].call(m[1]) if t.has(m[0]) else Art.model(m[0], m[1])
	Jaar.bezig = []
	return v

func _plaat(naam: String, p: Dictionary) -> Art.Plaat:
	var sl := Jaar.nu + naam + str(p)
	if _platen.has(sl): return _platen[sl]
	var v = _model(naam, p)
	var uit: Art.Plaat = v if v is Art.Plaat else Art.bak(v, not p.get("zonder_rand", false))
	if Jaar.nu != "":
		if uit == null: uit = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
		elif v is Art.Plaat: uit = Art.Plaat.new(JaarModel.plaat(naam, uit.img), uit.dx, uit.dy)
	if uit == null:
		push_error("Plek: model '%s' is leeg" % naam)
		uit = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	_platen[sl] = uit
	return uit

## Zet iets vast neer; het wordt in de achtergrond gebakken, op diepte gesorteerd.
## `opties`: y (voxels hoog; weglaten = op de grond, ook op een heuvel), d (telt op bij de diepte x + z), ver (true = plat tegen de muur, achter alles),
## p (instellingen van het model, ook "draai": 0..3 kwartslagen), schaduw (true), spiegel (true: spiegelt in water),
## blok (false = je kunt erdoorheen lopen, of [x0, z0, x1, z1]), los (true/false: zelf kiezen of het ook als los ding
## in het spel komt; gewoonlijk gebeurt dat vanzelf als er een dier achterlangs kan).
func zet(naam: String, x: float, z: float, opties := {}) -> void:
	if "model/" + naam in zonder_dingen: return              # iets vasts dat er even niet is, met zijn schaduw (de wagon die nog moet komen)
	opties = _op_hoogte(x, z, opties)
	_spullen.append([naam, x, z, opties])
	_schaduw_en_blok(naam, x, z, opties, opties.get("p", {}))

## Zonder "y" staat iets vanzelf boven op een heuvel (maak dus eerst de grond, dan de spullen). In water: geef y zelf.
func _op_hoogte(x: float, z: float, op: Dictionary) -> Dictionary:
	if op.has("y") or op.get("ver", false) or hoogte(x, z) <= 0: return op
	return op.merged({"y": hoogte(x, z) / 2.0})

func _schaduw_en_blok(naam: String, x: float, z: float, op: Dictionary, p: Dictionary) -> void:
	if op.get("ver", false): return
	var v = _model(naam, p)
	if not v is Array: return
	var y0: float = op.get("y", 0.0)
	var laag := Rect2()
	var leeg := true
	var sch: bool = op.get("schaduw", true)
	var lang := Jaar.schaduw()
	for q in v:
		var y: float = q["y"] + y0
		if y < 0.0: continue
		if sch:
			var xi := roundi(x + q["x"] + SCHADUW_X * lang * (y + 1.0))
			var zi := roundi(z + q["z"] + SCHADUW_Z * lang * (y + 1.0))
			if _in(xi, zi): _sch[_i(xi, zi)] = 1
		if y < 5.0:
			if leeg: laag = Rect2(x + q["x"], z + q["z"], 1, 1)
			else: laag = laag.expand(Vector2(x + q["x"], z + q["z"])).expand(Vector2(x + q["x"] + 1, z + q["z"] + 1))
			leeg = false
	var bl = op.get("blok", true)
	if bl is Array: blok.append(bl)
	elif bl and not leeg: blok.append([floori(laag.position.x), floori(laag.position.y), ceili(laag.end.x), ceili(laag.end.y)])

## Een los ding dat het spel zelf tekent (beweegt, wordt aangetikt, kan weg). Komt in dingen.png en in plek.json.
## `beeld`: aantal beeldjes; het model krijgt dan p["beeld"] = 0, 1, 2 ... mee. `opties` verder: y, d, ver, p, ms (120),
## lus (true bij meer dan een beeldje; false = alleen beeldje 0 staat er, de rest is voor een grapje), deint (px: het beeldje gaat rustig op en neer), als (eigen plaatnaam), schaduw, blok.
func ding(ding_id: String, naam: String, x: float, z: float, beeld := 1, opties := {}) -> void:
	opties = _op_hoogte(x, z, opties)
	var als: String = opties.get("als", naam)
	var namen: Array = []
	var p0: Dictionary = opties.get("p", {})
	for k in beeld:
		var p := p0.duplicate()
		if beeld > 1: p["beeld"] = k
		var n := "%s#%d" % [als, k]
		namen.append(n)
		if not platen.has(n): platen[n] = _plaat(naam, p)
	var dn: int = opties.get("deint", 0)
	if dn > 0:
		var bron := namen
		namen = []
		var gang := [0, 1, 1, 0, -1, -1] if dn == 1 else [0, 1, 2, 1, 0, -1, -2, -1]
		for k in gang.size():
			var q: Art.Plaat = platen[bron[k % bron.size() if opties.get("lus", true) else 0]]
			var n := "%s~#%d" % [als, k]
			namen.append(n)
			platen[n] = Art.Plaat.new(q.img, q.dx, q.dy + gang[k])
	var d := {"id": ding_id, "plaat": namen[0], "x": x, "z": z, "y": opties.get("y", 0), "d": opties.get("d", 0),
		"ver": opties.get("ver", false), "beeld": namen if opties.get("lus", true) or dn > 0 else [namen[0]], "ms": opties.get("ms", 120), "lus": opties.get("lus", true) and namen.size() > 1 or dn > 0}
	if opties.has("ster"): d["ster"] = opties["ster"]          # een raam: daar hangt 's avonds het sterrenbeeld van het kind in
	dingen.append(d)
	if ding_id in zonder_dingen: return
	if Jaar.nu != "" and ding_id in Jaar.regels.get("uit", []): return           # die is er nu niet: ook geen schaduw of spiegelbeeld
	if opties.get("spiegel", dn > 0): _drijvers.append([naam, x, z, opties])
	var pp := p0.duplicate()
	if beeld > 1: pp["beeld"] = 0
	var o2 := opties.duplicate()
	if opties.get("ver", false) or dn > 0: o2["schaduw"] = opties.get("schaduw", false)
	_schaduw_en_blok(naam, x, z, o2, pp)

## Een extra beeldje voor een grapje (bijvoorbeeld een luikje dat opengaat), zonder het neer te zetten: "naam#k".
func beeldje(als: String, naam: String, p := {}) -> void:
	platen[als] = _plaat(naam, p)

## Dezelfde plaat een paar pixels verder (px, naar rechts en omlaag), voor een ding dat ergens anders staat: kost geen beeld, alleen een naam.
func verschoven(als: String, van: String, px: Vector2i) -> void:
	aliassen[als] = [van, px]

## De namen uit verschoven() bij de rechthoeken van een atlas; bak.gd roept dit aan.
func met_aliassen(rechthoeken: Dictionary) -> Dictionary:
	for n: String in aliassen:
		var q: Dictionary = rechthoeken[aliassen[n][0]].duplicate()
		q.dx += aliassen[n][1].x
		q.dy += aliassen[n][1].y
		rechthoeken[n] = q
	return rechthoeken

## Iets helemaal vooraan (takken, hoog gras), in schermpixels; het valt over de dieren heen. Komt in voor.png.
func vooraan(naam: String, px: int, py: int, p := {}) -> void:
	if avond: return
	if _voor == null: _voor = Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var q := _plaat(naam, p)
	_voor.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(px + q.dx, py + q.dy))

## Een lichtje voor de avondversie: warme gloed met `straal` px om een plek.
func lichtje(x: float, z: float, y := 0.0, straal := 40, kleur := Palet.LICHT_D) -> void:
	lichtjes.append([pixel(x, z, y), straal, kleur])

# ------------------------------------------------------------------ afmaken (door bak.gd aangeroepen)

static func _meng(a: int, c: int, t: float) -> int:
	return (int((a >> 16 & 255) + ((c >> 16 & 255) - (a >> 16 & 255)) * t + 0.5) << 16) \
		| (int((a >> 8 & 255) + ((c >> 8 & 255) - (a >> 8 & 255)) * t + 0.5) << 8) | int((a & 255) + ((c & 255) - (a & 255)) * t + 0.5)

## Winter: stil water vriest dicht, een beek alleen langs de kant, de zee niet. Om alles wat drijft blijft een wak open, net als op de
## plekken in REGELS.wak ([x, z, straal]).
func _vries() -> void:
	_ijs.resize(_nx * _nz)
	if Jaar.nu != "winter" or Jaar.binnen or Jaar.regels.get("ijs") is bool: return
	var wak: Array = Jaar.regels.get("wak", []).duplicate()
	for s in _drijvers: wak.append([s[1], s[2], 8.0])
	for i in _nx * _nz:
		if not _is_water(i): continue
		var s: Dictionary = _stoffen[_mt[i]]
		if s.soort == "zee": continue
		var x := i / _nz + _x0
		var z := i % _nz + _z0
		var af := 99.0
		for w in wak: af = minf(af, Vector2((x - w[0]), (z - w[1])).length() - w[2])
		if s.soort == "beek": af = minf(af, 3.0 - _oev[i] / 4.0)
		af += (Ruis.vlek(x, z, 5.0, zaad + 71) - 0.5) * 3.0
		_ijs[i] = 0 if af < 0.0 else (2 if af < 1.3 else 1)

func _teken_grond() -> void:
	if Jaar.nu != "": _vries()
	var vl := PackedByteArray()      # 1 boven, 2 rechts, 3 links
	vl.resize(b * h)
	var diepte := PackedInt32Array() # px onder de bovenrand, bij zijkanten
	diepte.resize(b * h)
	var w0 := -o.y - 2
	var w1 := h - o.y + DROP
	for w in range(w0, w1):
		for u in range(-o.x / 2 - 2, (b - o.x) / 2 + 3):
			if (w + u) & 1: continue
			var x := (w + u) >> 1
			var z := (w - u) >> 1
			if not _in(x, z): continue
			var i := (x - _x0) * _nz + z - _z0
			if _mt[i] < 0: continue
			var g := _hg[i]
			var px := o.x + u * 2
			var py := o.y + w - g
			if py - DROP > h: continue
			for r in 2:
				var yy := py + r
				if yy < 0 or yy >= h: continue
				for xx in range(maxi(0, px - (2 if r else 1)), mini(b, px + (2 if r else 1))):
					var q := yy * b + xx
					_cel[q] = i
					vl[q] = 1
			for kant in 2:
				var xb := x + 1 - kant
				var zb := z + kant
				if not _in(xb, zb): continue
				var buur := _mt[_i(xb, zb)]
				var val := g - (_hg[_i(xb, zb)] if buur >= 0 else g - 2)
				if val <= 0: continue
				for r in range(0, val):
					var yy := py + 2 + r
					if yy < 0 or yy >= h: continue
					for xx in range(maxi(0, px - 2 * kant), mini(b, px + 2 - 2 * kant)):
						var q := yy * b + xx
						_cel[q] = i
						vl[q] = 2 + kant
						diepte[q] = r
	for q in b * h:
		var i := _cel[q]
		if i < 0: continue
		var x := i / _nz + _x0
		var z := i % _nz + _z0
		var g := _hg[i]
		var s: Dictionary = _stoffen[_mt[i]]
		var pp := Vector2i(q % b - o.x, q / b - o.y + g)
		var c: int
		if vl[q] == 1 or diepte[q] == 0:
			c = _kleur(s, Vector2i(x, z), pp)
			if Jaar.nu != "" and _ijs[i] > 0:
				c = Art.rgb(Jaar.ijskleur(Vector2i(x, z), pp, zaad, _ijs[i], _oev[i]))
				_laag[q] = GROND
			elif s.has("water"):
				var d := _oev[i]
				if d < 5: c = _meng(c, 0xF4FFFB, 0.55 if (x * 3 + z) % 5 > 1 else 0.25)
				elif d < 14: c = Art._licht(c, 0.24)
				elif d < 26: c = Art._licht(c, 0.10)
				elif d > 60: c = Art._donker(c, Vector3(0.93, 0.965, 0.985))
				_laag[q] = WATER
			else:
				_laag[q] = GROND
				# helling: naar rechtsboven gekeerd is lichter
				var l := 0
				if _in(x - 2, z) and _in(x + 2, z) and _in(x, z - 2) and _in(x, z + 2):
					l = _hg[_i(x - 2, z)] - _hg[_i(x + 2, z)] + _hg[_i(x, z + 2)] - _hg[_i(x, z - 2)]
				if l >= 2: c = Art._licht(c, 0.10 if l < 5 else 0.18)
				elif l <= -2: c = Art._donker(c, Vector3(0.95, 0.95, 0.98) if l > -5 else Vector3(0.88, 0.89, 0.95))
				if vl[q] == 1 and q + b < b * h and vl[q + b] > 1 and diepte[q + b] == 0 and _cel[q + b] == i:
					var k := _i(x + 1, z) if vl[q + b] == 2 else _i(x, z + 1)
					if g - _hg[k] > 3: c = Art._licht(c, 0.18)
		else:
			var kant := vl[q] - 2
			var zs: Dictionary = _stoffen[_zy[i]] if _zy[i] >= 0 else s
			c = _kleur(zs, Vector2i(x - z, (g - diepte[q]) >> 1), Vector2i(q % b - o.x, g - diepte[q]), "", false)
			# gras hangt een pixel of twee over de rand
			if (s.naam in ["gras", "mos", "sneeuw"] or (Jaar.nu == "winter" and not Jaar.binnen and not s.has("water"))) and diepte[q] <= 1 + Ruis.heel(x, z, 5) % 3: c = Art._donker(_kleur(s, Vector2i(x, z), pp), 0.86)
			c = Art._donker(c, Art.P_RECHTS if kant == 0 else Art.P_LINKS)
			_laag[q] = GROND
		if _sch[i] == 1: c = Art._donker(c, (SCHADUW if Jaar.nu != "winter" or Jaar.binnen else Jaar.SCHADUW_WINTER) if _laag[q] != WATER else Vector3(0.88, 0.90, 0.95))
		elif not _muren.is_empty() and (x < 2 or z < 2): c = Art._donker(c, 0.92)
		else:
			# aan de voet van iets hogers is het wat donkerder
			for k: Vector2i in [Vector2i(x - 1, z), Vector2i(x, z - 1)]:
				if _in(k.x, k.y) and _mt[_i(k.x, k.y)] >= 0 and _hg[_i(k.x, k.y)] - g > 4:
					c = Art._donker(c, Vector3(0.88, 0.88, 0.94))
					break
		if Jaar.warm() and _sch[i] == 0 and _laag[q] != WATER: c = Art._donker(c, Jaar.LAAG[0])
		_kl[q] = c

func _teken_strooi() -> void:
	var stempels: Dictionary = load("res://texturen/stempels.gd").tabel()
	if FileAccess.file_exists(map + "/texturen.gd") and _texturen().get_script_constant_map().has("STEMPELS"):
		stempels = stempels.merged(_texturen().STEMPELS, true)
	for s in _strooi:
		var g: Gebied = s[1]
		var op: Dictionary = s[3]
		var waar: Rect2 = g.kader.intersection(Rect2(_x0, _z0, _nx, _nz))
		var over: int = s[2]
		var poging := 0
		var lijst: Array = []
		while over > 0 and poging < s[2] * 12:
			poging += 1
			var x: float = waar.position.x + waar.size.x * Ruis.punt(poging, 1, s[4])
			var z: float = waar.position.y + waar.size.y * Ruis.punt(poging, 2, s[4])
			if g.af(x, z) > 0.0: continue
			var raak := false
			for k in s[5]:
				var xx := x + (Ruis.punt(poging, 10 + k, s[4]) - 0.5) * 9.0 * int(k > 0)
				var zz := z + (Ruis.punt(poging, 40 + k, s[4]) - 0.5) * 9.0 * int(k > 0)
				if not _in(roundi(xx), roundi(zz)): continue
				var i := _i(roundi(xx), roundi(zz))
				if _mt[i] < 0: continue
				var fam: String = _stoffen[_mt[i]].naam
				if op.has("op"):
					if not fam in op["op"] and not ("@gras" in op["op"] and _stoffen[_mt[i]].get("jaar", "") == "gras"): continue
				elif _is_water(i): continue
				var p := pixel(xx, zz, _hg[i] / 2.0)
				if p.x < -4 or p.x > b + 4 or p.y < 0 or p.y > h + 6: continue
				var st: String = s[0][Ruis.heel(poging, 70 + k, s[4]) % s[0].size()]
				if Jaar.nu != "":
					st = Jaar.stempel(st, Ruis.heel(poging, 90 + k, s[4]))
					raak = true
					if st == "": continue
				lijst.append([p, st, _sch[i]])
				raak = true
			if raak: over -= 1
		lijst.sort_custom(func(a, c): return a[0].y < c[0].y if a[0].y != c[0].y else a[0].x < c[0].x)
		for l in lijst:
			if not stempels.has(l[1]):
				push_error("Plek: stempel '%s' bestaat niet" % l[1])
				break
			var pl: Art.Plaat = Teken.vel(stempels[l[1]])
			if Jaar.nu != "": pl = Art.Plaat.new(JaarModel.plaat(l[1], pl.img), pl.dx, pl.dy)
			_plak(pl.img, l[0].x + pl.dx, l[0].y + pl.dy, -1, SCHADUW if l[2] == 1 else Vector3.ONE)

func _plak(img: Image, x0: int, y0: int, laag := -1, keer := Vector3.ONE) -> void:
	var px := img.get_data().to_int32_array()
	var ib := img.get_width()
	for y in range(maxi(0, -y0), mini(img.get_height(), h - y0)):
		for x in range(maxi(0, -x0), mini(ib, b - x0)):
			var c := px[y * ib + x]
			if (c >> 24 & 255) < 128: continue
			var i := (y + y0) * b + x + x0
			var k := (c & 255) << 16 | (c >> 8 & 255) << 8 | (c >> 16 & 255)
			_kl[i] = k if keer == Vector3.ONE else Art._donker(k, keer)
			if laag >= 0: _laag[i] = laag

func _spiegel(naam: String, x: float, z: float, op: Dictionary) -> void:
	var v = _model(naam, op.get("p", {}))
	if not v is Array or v.is_empty(): return
	var om := Art.omvang(v)
	var y0: float = op.get("y", 0.0)
	# staat er water onder het beeld? Dan pas de moeite waard
	var raak := -1
	for t in range(0, int(om[3] + y0) * 2 + 8, 3):
		for dx: int in [om[0], 0, om[1]]:
			for dz: int in [om[4], 0, om[5]]:
				var p := pixel(x + dx, z + dz) + Vector2i(0, t)
				if p.x >= 0 and p.y >= 0 and p.x < b and p.y < h and _laag[p.y * b + p.x] == WATER: raak = _cel[p.y * b + p.x]
	if raak < 0: return
	var wy := _hg[raak] / 2
	var sl := Jaar.nu + "spiegel " + naam + str(op.get("p", {}))
	if not _platen.has(sl):
		var w: Array = []
		for q in v: w.append({"x": q["x"], "y": -q["y"], "z": q["z"], "k": q["k"]})
		_platen[sl] = Art.bak(w, false)
	var pl: Art.Plaat = _platen[sl]
	var bij := pixel(x, z, 2.0 * wy - y0 - 1.0)
	var img := pl.img
	for y in img.get_height():
		var py := bij.y + pl.dy + y
		if py < 0 or py >= h: continue
		var golf: int = [0, 1, 1, 0, -1, -1][(py / 2) % 6]
		for xx in img.get_width():
			var px := bij.x + pl.dx + xx + golf
			if px < 0 or px >= b or _laag[py * b + px] != WATER: continue
			var c := img.get_pixel(xx, y)
			if c.a < 0.5 or (py % 5 == 0 and Ruis.punt(px / 5, py, 3) < 0.6): continue
			_kl[py * b + px] = _meng(_kl[py * b + px], Art._donker(Art.rgb(c), Vector3(0.80, 0.90, 0.95)), 0.42)

## Maakt achter.png af en geeft hem terug.
func maak_af() -> Image:
	_teken_grond()
	# een zakkend stukje grond aan de einder laat een kiertje open: trek door wat erboven staat
	for i in range(b, b * h):
		if _kl[i] < 0 and _kl[i - b] >= 0 and _laag[i - b] <= VERTE:
			_kl[i] = _kl[i - b]
			_laag[i] = _laag[i - b]
	_teken_muren()
	if Jaar.nu != "" and not Jaar.binnen: Jaar.strooi(self)
	_teken_strooi()
	for f: Callable in _hooks: f.call()
	var lijst: Array = []
	for i in _spullen.size():
		var s: Array = _spullen[i]
		var ver: bool = s[3].get("ver", false)
		lijst.append([(-1e6 + i) if ver else s[1] + s[2] + s[3].get("d", 0.0), i])
	lijst.sort_custom(func(a, c): return a[0] < c[0] if a[0] != c[0] else a[1] < c[1])
	for l in lijst:
		var s: Array = _spullen[l[1]]
		if s[3].get("spiegel", true) and not s[3].get("ver", false): _spiegel(s[0], s[1], s[2], s[3])
	for s in _drijvers: _spiegel(s[0], s[1], s[2], s[3])
	for l in lijst:
		var s: Array = _spullen[l[1]]
		var pl := _plaat(s[0], s[3].get("p", {}))
		var p := pixel(s[1], s[2], s[3].get("y", 0.0))
		if s[3].get("ver", false) and not _muren.is_empty(): _wandschaduw(pl, p)
		_plak(pl.img, p.x + pl.dx, p.y + pl.dy, SPUL)
	var leeg := _kl.count(-1)
	if leeg > 0: meldingen.append("fout: %d pixels zijn niet beschilderd (lucht te kort of grond te laag begonnen?)" % leeg)
	if avond: _maak_avond()
	return _naar_image()

## Vaste spullen zitten in achter.png, dus onder alles wat het spel zelf tekent. Kan er een dier of een los ding ACHTER
## langs (het staat er in beeld overheen, maar verder weg), dan zet dit het voorwerp ook als los ding neer, zodat het
## spel het op diepte sorteert. Gaat vanzelf; de dingen heten "vast_<nr>". `avond_` = dezelfde plek, 's avonds gebakken.
func naar_voren(vloer: Array, avond_ = null) -> void:
	var plekken: Array = []              # [diepte, rechthoek] van alles wat erachter kan staan
	for d in dingen:
		if d.ver: continue
		var q: Art.Plaat = platen[d.beeld[0]]
		var p := pixel(d.x, d.z, d.y)
		plekken.append([d.x + d.z + d.d, Rect2i(p.x + q.dx, p.y + q.dy, q.img.get_width(), q.img.get_height())])
	if vloer.size() > 2:
		var g := veelhoek(vloer)
		for x in range(floori(g.kader.position.x), ceili(g.kader.end.x), 3):
			for z in range(floori(g.kader.position.y), ceili(g.kader.end.y), 3):
				if g.af(x, z) <= 0.0: plekken.append([x + z, Rect2i(pixel(x, z) + Vector2i(-24, -46), Vector2i(48, 52))])
	var gezien := {}
	for i in _spullen.size():
		var s: Array = _spullen[i]
		if s[3].get("ver", false): continue
		var pl := _plaat(s[0], s[3].get("p", {}))
		var p := pixel(s[1], s[2], s[3].get("y", 0.0))
		var r := Rect2i(p.x + pl.dx, p.y + pl.dy, pl.img.get_width(), pl.img.get_height()).intersection(Rect2i(0, 0, b, h))
		var diep: float = s[1] + s[2] + s[3].get("d", 0.0)
		if not s[3].get("los", plekken.any(func(q): return q[0] < diep and r.intersects(q[1]))): continue
		var naam: String = s[0] + ("" if s[3].get("p", {}).is_empty() else "~%d" % i)
		platen[naam] = pl
		gezien[naam] = true
		var d := {"id": "vast_%d" % i, "plaat": naam, "x": s[1], "z": s[2], "y": s[3].get("y", 0), "d": s[3].get("d", 0), "ver": false, "beeld": [naam], "ms": 0, "lus": false}
		if avond_ != null and avond_.is_licht(r):
			platen["%s@avond_%d" % [naam, i]] = avond_.uitsnede(pl, p)
			d["avond"] = "%s@avond_%d" % [naam, i]
		dingen.append(d)

## Alle losse platen van deze plek in de maat van de zomer (`z` = dezelfde plek, zomers gebakken, na naar_voren): zelfde namen, zelfde
## rechthoeken, dus het spel laadt alleen een ander plaatje. Wat er nu niet is (REGELS.uit) wordt leeg.
func platen_als(z, vloer: Array, avond_ = null) -> Dictionary:
	for i in _spullen.size():                     # wat in de zomer los moest, moet dat nu ook
		if not _spullen[i][3].has("los"): _spullen[i][3] = _spullen[i][3].merged({"los": z.dingen.any(func(d): return d.id == "vast_%d" % i)})
	naar_voren(vloer, avond_)
	var weg := {}
	var blijft := {}
	for d in z.dingen:
		for n: String in d.beeld: (weg if d.id in Jaar.regels.get("uit", []) else blijft)[n.split("#")[0]] = true
	var uit := {}
	for n: String in z.platen:
		var oud: Art.Plaat = z.platen[n]
		var img := Image.create_empty(oud.img.get_width(), oud.img.get_height(), false, Image.FORMAT_RGBA8)
		var groep := n.split("#")[0]
		if platen.has(n) and (blijft.has(groep) or not weg.has(groep)):
			var pl: Art.Plaat = platen[n]
			var bron: Image = pl.img.duplicate()
			bron.convert(Image.FORMAT_RGBA8)
			var hoek := Vector2i(pl.dx - oud.dx, pl.dy - oud.dy)
			img.blit_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), hoek)
			var kwijt := _vol(bron) - _vol(img)
			if kwijt > 24 and not n.contains("@"): meldingen.append("let op: %s steekt met %d pixels buiten de rechthoek van de zomer; die vallen weg" % [n, kwijt])
		uit[n] = Art.Plaat.new(img, oud.dx, oud.dy)
	return uit

static func _vol(img: Image) -> int:
	var d := img.get_data()
	var n := 0
	for i in range(3, d.size(), 4): n += int(d[i] > 127)
	return n

## Valt er 's avonds licht op dit stuk beeld?
func is_licht(r: Rect2i) -> bool:
	for l in lichtjes:
		var q := Vector2(clampf(l[0].x, r.position.x, r.end.x), clampf(l[0].y, r.position.y, r.end.y))
		if (q - Vector2(l[0])).length() < l[1] * 0.8: return true
	return false

## Dezelfde vorm als `pl`, maar in de kleuren van dit (avond)beeld.
func uitsnede(pl: Art.Plaat, p: Vector2i) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5: continue
			var qx := p.x + pl.dx + x
			var qy := p.y + pl.dy + y
			var k := _avondkleur(Art.rgb(c), qx, qy)
			img.set_pixel(x, y, Color8(k >> 16 & 255, k >> 8 & 255, k & 255))
	return Art.Plaat.new(img, pl.dx, pl.dy)

func _wandschaduw(pl: Art.Plaat, p: Vector2i) -> void:
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			if pl.img.get_pixel(x, y).a < 0.5: continue
			var i := (p.y + pl.dy + y + 2) * b + p.x + pl.dx + x - 2
			if i < 0 or i >= _kl.size() or _laag[i] != MUUR: continue
			_laag[i] = SPUL
			_kl[i] = Art._donker(_kl[i], Vector3(0.88, 0.86, 0.92))

const AVONDTINT := Vector3(0.50, 0.59, 0.86)
var tint := AVONDTINT            ## een plek mag in bouw() een andere kleur donker kiezen (het hol: bruin); komt in plek.json en het spel doet hem na

var _gloei := {}

func _maak_avond() -> void:
	for y in h:
		for x in b:
			var i := y * b + x
			if _laag[i] != LUCHT: _kl[i] = _avondkleur(_kl[i], x, y)

func _avondkleur(c: int, x: int, y: int) -> int:
	if _gloei.is_empty():
		for k in Palet.GLOEI:
			for f in [Art._licht(Art.rgb(k), Art.P_TOP), Art._donker(Art.rgb(k), Art.P_RECHTS), Art._donker(Art.rgb(k), Art.P_LINKS), Art.rgb(k)]: _gloei[f] = true
	if _gloei.has(c): return c
	var d := Art._donker(c, tint) + 0x0A0818
	var t := 0.0
	var warm := Palet.LICHT_D
	for l in lichtjes:
		var a: float = Vector2(x - l[0].x, (y - l[0].y) * 1.3).length() / l[1]
		if a < 1.0 and 1.0 - a > t:
			t = 1.0 - a
			warm = l[2]
	if t <= 0.0: return d
	t = ceilf(t * 5.0 + ((x + y) % 2) * 0.34) / 5.0      # in trapjes
	return _meng(d, _verlicht(c, warm), minf(0.95, 0.1 + t))

## Een kleur in het licht van een lamp. Geel licht maal blauw water zou groen geven; daar kaatst de lamp zelf in terug, dus meer rood.
## Verander je hier iets: spel/schermen/wereld/avond.gdshader doet hetzelfde met alles wat los beweegt.
static func _verlicht(c: int, warm: Color) -> int:
	var l := Art._donker(c, Vector3(1.0, 0.90, 0.72).lerp(Vector3(warm.r, warm.g, warm.b), 0.4))
	if warm.r <= warm.g: return l
	var r := (c >> 16 & 255) / 255.0
	var g := (c >> 8 & 255) / 255.0
	var bl := (c & 255) / 255.0
	var blauw := clampf((bl - r) * 5.0, 0.0, 1.0) * clampf(1.0 - (g - bl) * 6.0, 0.0, 1.0)
	var rood := maxf(l >> 16 & 255, (l >> 8 & 255) * 1.12)
	return (l & 0xFFFF) | mini(255, int(lerpf(l >> 16 & 255, rood, blauw) + 0.5)) << 16

func _naar_image() -> Image:
	var uit := PackedInt32Array()
	uit.resize(b * h)
	for i in b * h:
		var c := maxi(0, _kl[i])
		uit[i] = 0xFF000000 | (c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255)
	return Image.create_from_data(b, h, false, Image.FORMAT_RGBA8, uit.to_byte_array())

static func sluit() -> void:
	_voxels.clear()
	_platen.clear()
	Art.sluit()
