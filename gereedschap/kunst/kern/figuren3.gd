# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/leven.gd"
## Los beeld van aflevering 3, zonder naam in de tekst. Voor een plek: `const Fig3 := preload("res://kern/figuren3.gd")` en in tabel()
## `.merged(Fig3.tabel())`, en de namen in LEVEND (geen sneeuw op een beest); elk model neemt {"beeld": k}. {"r": 3} kijkt naar links.
##   mus3       een mus: 0 en 1 landt (vleugels), 2 zit, 3 kijkt op, 4 pikt; met {"sneeuw": true} een vlokje op zijn kruin
##   bakblik    Tjilp en twee van de bende op een bakblik, met hoeden van papier: 0 zit klaar, 1 vleugels op, 2 hop (het blik komt los)
##   vis        0 op je schoot, 1 spartelt
##   pakje      in bruin papier, een rood wollen touw en een briefje; {"soort": 0..3} geeft een andere maat (beer knol pinguin schaap)
##   kuiken     het kuiken met de rugzak, uit figuren2.gd (0 zit, 1 kijkt op)
const Teken3 := preload("res://kern/teken.gd")
const Fig2 := preload("res://kern/figuren2.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const LEVEND := ["mus3", "bakblik", "vis", "kuiken"]
const KRANT := Color("#FFFBF4")

var hoed := false

static func tabel() -> Dictionary: return {"mus3": mus3, "bakblik": bakblik, "vis": vis, "pakje": pakje, "kuiken": Fig2.kuiken_p}

static func _maak(n: String, kleur_: String, h: String, r: int, met_hoed := false) -> Art.Plaat:
	var ik = load("res://kern/figuren3.gd").new()
	ik.naam = n
	ik.kleur = kleur_
	ik.hoed = met_hoed
	return ik.plaat(h, r)

func vorm() -> void:
	super()
	if not hoed: return
	_deel(Vector3(2.0, 8.6 + (0.8 if doet in ["zingt", "kijk"] else 0.0), 0), -0.40 if doet == "zingt" else 0.0, 0.32 if doet == "zingt" else 0.62, 0.14)
	_stip(Vector3(0.2, 3.0, 0), [".....PP.....", "....PwwP....", "...PwwdwP...", "..PwwwddwP..", ".PwwwwwddwP.", "PwwwwwwwwwwP", "PwllwllwllwP", ".PPPPPPPPPP."],
		{"P": Color("#8F8796"), "w": KRANT, "d": Color("#DDD6DE"), "l": Color("#B9B2C4")}, Vector2i(0, -2), true)
	_terug()

static func mus3(p := {}) -> Art.Plaat:
	return _maak("mus", "", ["vliegA", "vliegB", "rust", "kijk", "pik"][int(p.get("beeld", 2))], int(p.get("r", 0)))

static func _leg(op: Image, q: Art.Plaat, x: int, y: int) -> void:
	op.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(48 + x + q.dx, 60 + y + q.dy))

static func bakblik(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var hop := 5 if k == 2 else 0
	var op := Image.create_empty(96, 90, false, Image.FORMAT_RGBA8)
	var S: Array = Palet.STEEN
	var v: Array = []
	Vorm.bx(v, -11, 0, -6, 22, 1, 13, S[2])
	for x in range(-9, 9): for z in range(-4, 5): Vorm.verf(v, x, x, 0, 0, z, z, S[1] if (x + z) % 5 else S[2])
	for x in [-12, 11]: Vorm.bx(v, x, 0, -7, 1, 3, 15, S[1])
	for z in [-7, 7]: Vorm.bx(v, -11, 0, z, 22, 3 if z < 0 else 2, 1, S[1])
	Vorm.bx(v, 12, 1, -3, 2, 1, 7, S[3])
	for q in [[-7, 3], [5, -4], [2, 5]]: Vorm.bx(v, q[0], 1, q[1], 2, 1, 1, Palet.HOUT[3])
	var voor: Array = v.filter(func(q: Dictionary) -> bool: return q["x"] >= 11 or q["z"] >= 7)
	_leg(op, Art.bak(v), 0, -hop)
	var mees := "zingt" if k > 0 else "rust"
	_leg(op, _maak("vogeltje", "", mees if k != 1 else "hup", 0, true), -17, -8 - hop - (3 if k == 2 else 0))
	_leg(op, Art.dier("vogel", ["zit", "juichB", "juichA"][k], 0, "", "", ""), 1, -1 - hop)
	_leg(op, _maak("vogeltje", "mees", mees, 0, true), 17, 7 - hop - (2 if k == 2 else 0))
	_leg(op, Art.bak(voor), 0, -hop)
	var r := op.get_used_rect()
	return Art.Plaat.new(op.get_region(r), r.position.x - 48, r.position.y - 60)

static func vis(p := {}) -> Art.Plaat:
	return _maak_vis(int(p.get("beeld", 0)))

static func _maak_vis(k: int) -> Art.Plaat:
	var t := Penseel.new(24, 18)
	var r: Array = Palet.WATER
	t.schuif = Vector2(0, 1.0 if k == 0 else 0.0)
	if k == 0:
		t.vh([[1.6, 4.6], [7.0, 8.4], [1.2, 13.4], [0.8, 9.2]], r, {"toon": 4})
		t.ov(13, 9, 8.6, 4.8, r, {"toon": 2, "bol": true})
		t.vh([[9, 5.0], [12, 1.6], [17, 5.0]], r, {"toon": 4})
		t.vh([[5, 10.6], [10, 12.6], [16, 12.6], [21, 10], [17, 14], [10, 14]], [r[0]], {"op": true, "lijn": false})
		t.st([[16.6, 6.0], [15.8, 9.4], [16.8, 12.0]], 1.0, [r[4]], {"op": true, "lijn": false, "glad": true})
		t.zet(18, 6, ["XX", "Xo"], {"X": Color("#4F3D37"), "o": Color.WHITE})
		t.stip([[20, 11], [21, 10]], Color("#8C4650"))
	else:
		t.vh([[2.6, 1.0], [7.4, 6.0], [3.6, 11.4], [1.2, 6.8]], r, {"toon": 4})
		t.slinger([[6, 7], [10, 9.6], [14, 9.2], [18, 5.6]], 8.4, r, {"toon": 2})
		t.vh([[9, 6.0], [12, 2.4], [15, 5.6]], r, {"toon": 4})
		t.slinger([[7, 11], [11, 13.4], [16, 12.4]], 2.2, [r[0]], {"op": true, "lijn": false})
		t.zet(18, 3, ["XX", "Xo"], {"X": Color("#4F3D37"), "o": Color.WHITE})
		t.stip([[21, 7], [21, 8]], Color("#8C4650"))
		for q in [[4, 15], [19, 14], [23, 2]]: t.stip([q], Palet.WATER[1])
	return Art.Plaat.new(t.klaar(), -12, -16)

## Een pakje in bruin papier. Voetpunt midden op de grond.
static func pakje(p := {}) -> Array:
	var m: Array = [[12, 7, 9], [9, 9, 9], [14, 4, 8], [8, 8, 8]][int(p.get("soort", 0)) % 4]
	var v: Array = []
	var w: int = m[0]
	var h: int = m[1]
	var d: int = m[2]
	var x0 := -w / 2
	var z0 := -d / 2
	Vorm.bx(v, x0, 0, z0, w, h, d, Palet.HOUT[2])
	for q in v: if Ruis.punt(q["x"], q["y"] * 3 + q["z"], 5) > 0.86: q["k"] = Palet.HOUT[1]
	var R: Array = Palet.ROOD
	Vorm.verf(v, -99, 99, -9, 99, z0 + d / 2, z0 + d / 2, R[2])
	Vorm.verf(v, x0 + w / 2, x0 + w / 2, -9, 99, -99, 99, R[2])
	var c := Vector3(x0 + w / 2, h, z0 + d / 2)
	for s: int in [-1, 1]:                              # een strik van wol, met twee losse eindjes
		Vorm.tak(v, c, c + Vector3(s * 2, 2, s * -2), 0.0, R[2])
		Vorm.tak(v, c + Vector3(s * 2, 2, s * -2), c + Vector3(s * 3, 0, s * -1), 0.0, R[1])
	Vorm.bx(v, int(c.x), h, int(c.z), 1, 2, 1, R[3])
	# het briefje hangt over de rand
	for y in 4: Vorm.bx(v, x0 + w, h - 2 - y, z0 + 1, 1, 1, 4, Palet.WITHOUT[0] if y != 1 and y != 3 else Palet.WITHOUT[0])
	Vorm.bx(v, x0 + w, h - 3, z0 + 2, 1, 1, 2, Palet.LILA[3])
	Vorm.tak(v, c, Vector3(x0 + w, h - 1, z0 + 3), 0.0, R[2])
	return v
