# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De grondvorm van een klein rond beest (beestjes.gd en maatjes.gd in deze map). Gladde vormen uit dier_rond.gd, zelfde licht en rand als de
## grote ronde dieren. Verschil: van voren en van achteren mag hij anders staan (`achter`), het hele lijf kan naar de kijker draaien
## (`_lijf`), en het gezicht bestaat uit losse stempels (`_stip`) die passen bij een kop van maar tien pixels.
## Maten: vanaf het voetpunt, x naar voren, y omhoog (0 = vloer), z opzij (+ = de kant die je ziet). Een bol met straal 4 is 17 x 15 pixels.

const X := Color("#4F3D37")
const GLANS := Color("#FFFFFF")

var naam := ""                     ## het beest
var kleur := ""                    ## zijn kleur of kostuum
var doet := ""                     ## de houding
var achter := false                ## we kijken tegen zijn rug
var _basis := Transform3D.IDENTITY ## het hele lijf
var _stippen: Array = []           ## [punt, rijen, kleuren, schuif, vrij]
var _nat := []                     ## [straal, ...]: kringen in het water om het voetpunt
var _bewaard := {}
var _van := ""

## Eigen houdingen: {} = de houding van de grote dieren.
func houding(h: String) -> Dictionary: return Gasten.pose_van(h)

func plaat(h: String, rot: int) -> Art.Plaat:
	if _van != h: _bewaard = {}
	_van = h
	var zicht := 0 if rot in [0, 3] else 1
	if not _bewaard.has(zicht):
		achter = zicht == 1
		doet = h
		_kas = ["", {}]
		_stippen = []
		_nat = []
		_bouw(h)
		_bewaard[zicht] = [_kijk(zicht), _punt.duplicate(), _stippen.duplicate(), _nat.duplicate(), p]
	var b: Array = _bewaard[zicht]
	achter = zicht == 1
	doet = h
	_punt = b[1]
	_stippen = b[2]
	_nat = b[3]
	p = b[4]
	var pl := _teken(b[0], zicht, rot in [2, 3])
	return pl if _nat.is_empty() else _water(pl)

## Waar iets in de bek of op de rug komt: {bek: [[x, y] per richting], rug: [...]}, in kunstpixels vanaf het voetpunt.
func ankerpunten(h: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		doet = h
		_kas = ["", {}]
		_stippen = []
		_nat = []
		_bouw(h)
		for w: String in uit:
			var q := _naar(_punt[w], 1 if achter else 0)
			uit[w].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	_van = ""
	return uit

func model() -> void:
	_basis = Transform3D.IDENTITY
	for m in ["oog", "oog_ver", "bek", "rug"]: _punt[m] = Vector3.ZERO
	vorm()

func vorm() -> void: pass

## Het hele lijf `draai` naar de kijker (van achteren: van hem af), en `y` omhoog.
func _lijf(draai: float, y := 0.0, knik := 0.0) -> void:
	_basis = _stelsel(Vector3(0, y, 0), knik, -draai if achter else draai)
	_T = _basis

## Alles hierna hoort bij de kop (of een ander deel) met zijn midden op `m`.
func _deel(m: Vector3, knik := 0.0, draai := 0.0, scheef := 0.0) -> void:
	_T = _basis * _stelsel(m, knik, draai, scheef)

func _terug() -> void: _T = _basis

## Een stempel op punt `q` (in het stelsel van nu). vrij: ook over wat ervoor zit.
func _stip(q: Vector3, rijen: Array, kl := {}, schuif := Vector2i.ZERO, vrij := false) -> void:
	_stippen.append([_T * q, rijen, {"X": X, "o": GLANS, "w": GLANS}.merged(kl, true), schuif, vrij])

const OOGJES := {                  ## [dichtbij, ver]
	"open": [[".XX.", "XXoX", "XXXX", ".XX."], [".X.", "XXo", "XXX", ".X."]],
	"dicht": [["....", "X..X", ".XX.", "...."], ["...", "X.X", ".X.", "..."]],
	"blij": [["....", ".XX.", "X..X", "...."], ["...", ".X.", "X.X", "..."]],
	"kraal": [["XX", "XX"], ["XX", "XX"]],
	"groot": [[".wwww.", "wwXXww", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".www.", "wwXXw", "wXoXw", "wXXXw", "wwXXw", ".www."]],
}
## Twee ogen op (x, y, z) en (x, y, -z).
func _kijkers(q: Vector3, soort := "open", kl := {}) -> void:
	if achter: return
	_stip(Vector3(q.x, q.y, -q.z), OOGJES[soort][1], kl)
	_stip(q, OOGJES[soort][0], kl)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	for s in _stippen:
		_punt["_"] = s[0]
		# de glans zit altijd rechtsboven, ook als het beest gespiegeld is
		var rijen: Array = s[1]
		if spiegel and (rijen.any(func(r): return "o" in r)): rijen = rijen.map(func(r: String): return r.reverse())
		_erop(img, z, "_", rijen, s[2], o, spiegel, s[3], s[4])

## Kringen in het water om hem heen, achter hem langs.
func _water(pl: Art.Plaat) -> Art.Plaat:
	var r: float = _nat.max()
	var x1 := ceili(r * 2.12) + 2
	var y1 := ceili(r * 1.06) + 2
	var x0 := mini(pl.dx, -x1)
	var y0 := mini(pl.dy, -y1)
	var b := maxi(pl.dx + pl.img.get_width(), x1) - x0
	var h := maxi(pl.dy + pl.img.get_height(), y1) - y0
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for i in _nat.size():
		var s: float = _nat[i]
		for k in roundi(s * 24):
			var a := TAU * k / roundi(s * 24)
			if i > 0 and fposmod(a * 3.0 / TAU + i * 0.3, 1.0) < 0.30: continue
			var q := Vector2i(roundi(cos(a) * s * 2.12) - x0, roundi(sin(a) * s * 1.06) - y0)
			var k2 := Color("#FFFFFF") if i == 0 else Color("#D9F1F4")
			img.set_pixelv(q, k2)
			if i == 0: img.set_pixel(q.x, q.y + 1, Color("#B4E0EA") if sin(a) > 0.0 else k2)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx - x0, pl.dy - y0))
	return Art.Plaat.new(img, x0, y0)
