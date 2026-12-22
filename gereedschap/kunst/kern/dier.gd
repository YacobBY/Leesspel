# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## DE GRONDVORM VAN EEN NIEUW DIER. Een dier is een bestand kern/dieren/<id>.gd dat hiervan erft (kopie van _sjabloon.gd); er is geen lijst:
## wat in die map staat bestaat. `bak.sh dier <id>` maakt spel/beeld/dieren/<id>.png en .json. Uitleg: LEESMIJ.md, "Een dier maken".
##
## Raster, hetzelfde als dat van de hond in gasten.gd: x = van achteren (0) naar voren (29), y = hoogte (0 = vloer), z = opzij (0..15, het hart op
## 7.5; z 15 is de kant die je ziet). Het voetpunt is (13, 0, 7.5). Kern/gasten_maat.gd bouwt het daarna opnieuw op, op 3/4.
## In `model()` staan klaar: v (de voxels), p (de houding), C (de kleuren), hx en hy (hoeveel de kop naar voren en omhoog gaat).
const Vorm := preload("res://kern/vorm.gd")
const Art := preload("res://kern/art.gd")
const Gasten := preload("res://kern/gasten.gd")
const Klein := preload("res://kern/gasten_klein.gd")
const Kostuum := preload("res://kern/gasten_kostuum.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const Ogen := preload("res://kern/gasten_oog.gd")

const NEUS := Color("#6E5349")
const MOND := Color("#8C4650")
const TONG := Color("#EE93A0")

## Wat elk dier kan; hoe elke houding eruitziet staat in gasten.gd (POSE en POSE_EXTRA).
const HOUDINGEN := ["rust", "knipper", "kijk", "zit", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB",
	"praatA", "praatB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "hap1", "hap2"]
## Andere namen voor dezelfde plaat. Het spel zegt doe("hap") en wisselt dan hapA en hapB.
const OOK := {"slaapt": "slaaptA", "lig": "slaaptA", "blij": "blijA", "juich": "juichA", "schrik": "schrikA", "praat": "praatA", "wuif": "wuifA",
	"hap": "hap1", "hapA": "hap1", "hapB": "hap2"}

var id := ""
var geg := {}
var C := {}
var v: Array = []
var p := {}
var hx := 0
var hy := 0
var _kas := ["", {}]              ## vier richtingen achter elkaar: een keer bouwen

# ------------------------------------------------------------------ wat een dier zelf invult

## kleuren   {"b" vacht, "d" donkerder, "e" accent (oorhart), "l" licht (buik, snuit), en wat je zelf nodig hebt}
## loop      [voxels per tik, stap, wip], zie LOOP in gasten_rollen.gd (hond 1.3 0.46 2.1, konijn 1.5 0.26 5.0, gans 1.0 0.60 1.4)
## ogen      "gewoon", "groot" (maatjes), "gans" (smalle kop) of "uil"; `huid` = de kleur om het oog, anders C.b
## kleding   stukken uit gasten_kostuum.gd, bijvoorbeeld [["sjaal", {"kl": ..., "streep": ...}]]; leeg = teken het zelf in model()
## staat     "vier": zitten, liggen en steigeren gaan vanzelf; "twee": model() doet dat zelf (kijk naar p.zit, p.lig, p.adem)
## eigen     eigen houdingen: {"gaapA": {...}, "gaapB": {...}}; wat je niet noemt is als bij "rust". Een grapje heet <naam>A en <naam>B.
## plek      de plek op het kijkvel (moet drie staplekken hebben)
func gegevens() -> Dictionary: return {}

## Bouwt het lijf in `v`, in de houding `p`.
func model() -> void: pass

## Waar kleding zit: kop [midden x, bovenkant y, halve lengte, halve breedte], hals [x0, y0, x1, y1, straal, halve breedte, plek op de as, dikte],
## hoed = laagste laag van een hoed (boven de ogen). Reken met hx en hy.
func ankers() -> Dictionary: return Gasten.ankers("hond", p).merged({"hoed": 21 + hy})

## Erbij na het aankleden en buigen, bijvoorbeeld iets dat hij draagt.
func erbij() -> void: pass

## Tekeningen in losse pixels, over het dier heen: [{"op": <merk>, "rijen": ["nN", ".N"], "kl": {"n": Color}, "schuif": [0, 0], "achter": false}].
## Goed voor een neus, een zakhorloge, breipennen: alles wat in voxels een vlek wordt. Zet het merk in model() met merk().
func pixels() -> Array: return []

# ------------------------------------------------------------------ bouwstenen (allemaal in `v`)

func bx(x: float, y: float, z: float, l: int, h: int, d: int, k: Color) -> void: Vorm.bx(v, x, y, z, l, h, d, k)

## Bolle vorm: midden, halve maten. o: e = hoekigheid (2 ei, 3.4 kussen), ymin = platte onderkant.
func ell(x: float, y: float, z: float, rx: float, ry: float, rz: float, k: Color, o := {}) -> void: Vorm.ell(v, x, y, z, rx, ry, rz, k, o)

func hals(x0: float, y0: float, x1: float, y1: float, r: float, rz: float, k: Color) -> void: Vorm.hals(v, x0, y0, x1, y1, 7.5, r, rz, k)

## Kleurt wat er al staat.
func verf(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, k: Color) -> void: Vorm.verf(v, x0, x1, y0, y1, z0, z1, k)

## Een staaf met ronde einden, van dikte ra naar rb: arm, poot, staart, slurf.
func staaf(a: Vector3, b: Vector3, ra: float, rb: float, k: Color) -> void:
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.001)
	var r := Vector3.ONE * (maxf(ra, rb) + 1.0)
	vul(a.min(b) - r, a.max(b) + r, k, func(x: float, y: float, z: float) -> bool:
		var q := Vector3(x, y, z)
		var t := clampf((q - a).dot(ab) / l2, 0.0, 1.0)
		return q.distance_to(a + ab * t) <= lerpf(ra, rb, t) + 0.35)

## Een plat blad (oor, vleugel, flipper): midden, lengterichting, breedterichting, halve lengte, halve breedte, halve dikte; `spits` 0..0.6 = punt smaller.
func blad(m: Vector3, langs: Vector3, dwars: Vector3, lang: float, breed: float, dik: float, k: Color, spits := 0.28) -> void:
	langs = langs.normalized()
	dwars = (dwars - langs * dwars.dot(langs)).normalized()
	var plat := langs.cross(dwars)
	var r := Vector3.ONE * (lang + 1.0)
	vul(m - r, m + r, k, func(x: float, y: float, z: float) -> bool:
		var q := Vector3(x, y, z) - m
		var t := q.dot(langs) / (lang + 0.35)
		if absf(t) >= 1.0: return false
		var b := (breed + 0.35) * sqrt(1.0 - t * t) * (1.0 - spits * t)
		return pow(q.dot(dwars) / b, 2) + pow(q.dot(plat) / (dik + 0.35), 2) <= 1.0)

## Alles in de doos a..b waarvoor binnen(x, y, z) waar is.
func vul(a: Vector3, b: Vector3, k: Color, binnen: Callable) -> void:
	var van := v.size()
	for x in range(floori(a.x), ceili(b.x) + 1):
		for y in range(maxi(0, floori(a.y)), ceili(b.y) + 1):
			for z in range(floori(a.z), ceili(b.z) + 1):
				if binnen.call(float(x), float(y), float(z)): v.append({"x": x, "y": y, "z": z, "k": k})
	Vorm._hoekjes(v, binnen, van)

## Vier poten die lopen, met lichte tenen. xs = [achter, voor], zs = [ver, dichtbij]. Bij wijzen en zwaaien gaat de voorpoot die je ziet omhoog.
func poten(xs: Array, zs: Array, hoog: int, dik: int, k: Color, teen: Color) -> void:
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var x: int = xs[i / 2] + int(duw[i]) * 2
		if i == 3 and p.get("poot", 0):
			arm(Vector3(xs[1] + 1.5, hoog, zs[1] + 1.5), dik * 0.5, k, teen)
			continue
		var y := 1 if int(duw[i]) > 0 or p.get("zweef", 0) and i in [0, 3] else 0
		bx(x, y, zs[i % 2], dik, hoog - y, dik, k)
		bx(x, y, zs[i % 2], dik + 1, 2, dik, teen)

## Een voorpoot vanaf schouder `s` die wijst (p.poot 1) of zwaait (2 en 3).
func arm(s: Vector3, r: float, k: Color, hand: Color) -> void:
	var e := s + Vector3(1.0, 3.6, 3.2)
	var h := e + (Vector3(-0.8, 7.6, 1.6) if int(p["poot"]) == 2 else Vector3(3.0, 7.0, 0.0))
	if int(p["poot"]) == 1:
		e = s + Vector3(4.0, 0.2, 1.2)
		h = e + Vector3(6.0, 1.4, 0.0)
	staaf(s, e, r, r * 0.9, k)
	staaf(e, h, r * 0.9, r * 0.8, k)
	staaf(e.lerp(h, 0.8), h, r, r, hand)

## De ogen: hoogte van het midden, en z van het verre en het dichte oog. Ze worden na het bakken in pixels getekend, bij elke stand van p.oog.
func ogen(y: int, ver: int, dicht: int) -> void: Klein.merk(v, y, ver, dicht)

## De mond bij p.mond: 1 open, 2 sip, 3 praat. (x, y) = de voorste voxel van de bek.
func mond(x: int, y: int) -> void: Gasten.mond(v, p, x, y, 6, 9, C["d"])

## Onthoudt een punt op de huid: de voorste voxel bij (y, z), of met `x` de bovenste bij (x, z). Buigt mee met het lijf. Gebruik het in pixels().
## "bek" en "rug" komen ook in de .json (`anker`), voor wat het spel daar tekent.
func merk(naam: String, z: int, y := -1, x := -1) -> void:
	var wie := -1
	for i in v.size():
		if v[i]["z"] != z or (y >= 0 and v[i]["y"] != y) or (x >= 0 and v[i]["x"] != x): continue
		if wie < 0 or (v[i]["x"] > v[wie]["x"] if y >= 0 else v[i]["y"] > v[wie]["y"]): wie = i
	if wie < 0: push_error("%s: merk '%s' raakt niets (y %d, z %d, x %d)" % [id, naam, y, z, x])
	else: v[wie]["merk"] = v[wie].get("merk", []) + [naam]

# ------------------------------------------------------------------ de motor

static func laad(id_: String) -> RefCounted:
	var s = load("res://kern/dieren/%s.gd" % id_)
	if s == null: return null
	var d = s.new()
	d.id = id_
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	return d

## Alle dieren die er zijn, zonder de sjablonen.
static func alle() -> Array:
	var uit: Array = []
	for f in DirAccess.get_files_at("res://kern/dieren"):
		if f.ends_with(".gd") and not f.begins_with("_") and not f.ends_with("_portret.gd"): uit.append(f.get_basename())
	uit.sort()
	return uit

func houdingen() -> Array: return HOUDINGEN + geg.get("eigen", {}).keys()

func houding(naam: String) -> Dictionary:
	var eigen: Dictionary = geg.get("eigen", {})
	if not eigen.has(naam): return Gasten.pose_van(naam)
	return Gasten.POSE["rust"].merged(eigen[naam], true)

func _bouw(naam: String) -> Dictionary:
	if _kas[0] == naam: return _kas[1]
	p = houding(naam).duplicate()
	p["pal"] = C
	p["stempel"] = true
	hx = int(p["hx"])
	hy = int(p["hy"])
	v = []
	Vorm.fijn = true
	model()
	var a := ankers()
	var kleren: Array = geg.get("kleding", [])
	if not kleren.is_empty(): Kostuum.kleed(v, id, p, a, kleren, a["hoed"])
	_buig()
	if not kleren.is_empty(): Kostuum.kleed(v, id, p, a, kleren, a["hoed"], true)
	erbij()
	Vorm.fijn = false
	var n := Maat.bouw(v)
	var merken := {}
	for q in v:
		for m: String in q.get("merk", []): merken[m] = Maat.punt(Vector3(q["x"], q["y"], q["z"]))
	_kas = [naam, {"v": n, "ogen": Maat.ogen(v, n), "merken": merken}]
	return _kas[1]

func _buig() -> void:
	for q in v: q["y"] += int(p.get("hop", 0))
	if geg.get("staat", "vier") != "vier": return
	if p["lig"]:
		if p.get("adem", 0):
			for q in v:
				if int(q["y"]) > Gasten.POOT + 1 and int(q["x"]) < 15: q["y"] += 1
		Gasten.liggen(v)
	elif p["zit"]: Gasten.zitten(v)
	elif p.get("buk", 0): Gasten.bukken(v, float(p["buk"]))
	elif p.get("steiger", 0): Gasten.steigeren(v, float(p["steiger"]))

## De plaat in een houding en richting, ten opzichte van het voetpunt.
func plaat(naam: String, rot: int) -> Art.Plaat:
	var m := _bouw(naam)
	p = houding(naam)
	hx = int(p["hx"])
	hy = int(p["hy"])
	var q := Gasten.draai(m, rot)
	var pl: Art.Plaat = q["plaat"]
	if q.has("ogen"):
		var soort: String = {"groot": "muis", "gans": "gans", "uil": "uil"}.get(geg.get("ogen", "gewoon"), "hond")
		var bril := []
		for s in geg.get("kleding", []):
			if s[0] in ["bril", "bril_op"]: bril = [s[1]["kl"], s[0] == "bril_op"]
		Ogen.teken(pl.img, soort, p, C.merged({"b": geg.get("huid", C["b"])}, true), q["ogen"], bril)
	for t: Dictionary in pixels():
		if not rot in ([1, 2] if t.get("achter", false) else [0, 3]) or not m["merken"].has(t["op"]): continue
		_stempel(pl.img, t, _pixel(m["merken"][t["op"]], rot) - Vector2i(q["dx"], q["dy"]), rot in [1, 3])
	return pl

## Punt (op Maat.MAAT) naar pixel, voordat het voetpunt eraf gaat; zelfde draaien als Gasten.draai.
func _pixel(w: Vector3, rot: int) -> Vector2i:
	if rot >= 2: w.z = roundf(2.0 * Maat.punt(Vector3(0, 0, Art.DIER_ANKER.y)).z) - w.z
	for _i in rot: w = Vector3(w.z, w.y, -w.x)
	return Vector2i(roundi((w.x - w.z) * Art.S), roundi(w.x + w.z - w.y * Art.HG))

func _stempel(img: Image, t: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var rijen: Array = t["rijen"]
	var s: Array = t.get("schuif", [0, 0])
	for j in rijen.size():
		var b := (rijen[j] as String).length()
		for i in b:
			if rijen[j][i] == ".": continue
			var u: int = i - b / 2 + int(s[0])
			var q := Vector2i(o.x + (-u - 1 if spiegel else u), o.y + j - rijen.size() / 2 + int(s[1]))
			if q.x > 0 and q.y > 0 and q.x < img.get_width() - 1 and q.y < img.get_height() - 1 and img.get_pixelv(q).a > 0.0:
				img.set_pixelv(q, t["kl"][rijen[j][i]])

## {bek: [[x, y] per richting], rug: ...} in kunstpixels vanaf het voetpunt, voor de merken die er zijn.
func ankerpunten(naam: String) -> Dictionary:
	var m: Dictionary = _bouw(naam)["merken"]
	var voet := Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y))
	var uit := {}
	for k in ["bek", "rug"]:
		if not m.has(k): continue
		uit[k] = []
		for rot in 4:
			var w := _pixel(m[k], rot) - _pixel(voet, rot)
			uit[k].append([w.x, w.y])
	return uit
