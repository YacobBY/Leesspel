# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Kleine bewoners van de wereld, voor klikgrapjes: ze vliegen, springen en kruipen rond. Ze staan in de dierenatlas als
## <beest>[@<kleur>]/<houding>/<richting>. Richtingen zoals bij de dieren; de vliegers hebben er maar twee (rechts en links),
## dan wijst 1 naar dezelfde plaat als 0, en 2 naar die van 3. Voetpunt: midden onder; bij vliegers het midden van het lijfje.
## In een plek te gebruiken als eigen model:  const Beestjes := preload("res://kern/gasten_beestjes.gd")
##   tabel: {"kikker": func(p := {}): return Beestjes.plaat("kikker", ["rust", "sprongA"][p.get("beeld", 0)], 3)}
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Maat := preload("res://kern/gasten_maat.gd")

const OOG := Color("#4F3D37")
const WIT := Color("#FFFDF6")

## houdingen; platen per seconde staat in MS (hoelang een beeldje duurt)
const SOORTEN := {
	"vlinder": ["vliegA", "vliegB", "vliegC", "rust"],
	"vogeltje": ["rust", "kijk", "pik", "zingt", "hup", "vliegA", "vliegB"],
	"kikker": ["rust", "knipper", "kwaak", "hurkt", "sprong", "hap"],
	"eend": ["rust", "zwemA", "zwemB", "kwaak", "duikt", "loopA", "loopB"],
	"kuiken": ["rust", "zwemA", "zwemB", "piep", "loopA", "loopB"],
	"krab": ["rust", "loopA", "loopB", "knipA", "knipB", "boos"],
	"vis": ["op", "boog", "neer"],
	"slak": ["rust", "kruipA", "kruipB", "weg"],
	"eekhoorn": ["rust", "eetA", "eetB", "kijk", "loopA", "loopB", "wuif"],
	"bij": ["vliegA", "vliegB", "rust"],
	"vleermuis": ["vliegA", "vliegB", "hangt", "kijkt"],
	"vuurvlieg": ["aan", "half", "uit"],
}
const KLEUREN := {"vlinder": ["", "geel", "blauw"], "vogeltje": ["", "mees"], "vis": ["", "blauw"]}
const MS := {"vlinder": 130, "vogeltje": 120, "kikker": 160, "eend": 260, "kuiken": 200, "krab": 150, "vis": 140, "slak": 420, "eekhoorn": 150, "bij": 70, "vleermuis": 130, "vuurvlieg": 380}
const VLAK := ["vlinder", "bij", "vleermuis", "vuurvlieg", "vis"]     ## in pixels getekend, twee richtingen

static func is_beest(naam: String) -> bool: return SOORTEN.has(naam.split("@")[0])

static func richting(naam: String, rot: int) -> int:
	return (0 if rot < 2 else 3) if naam.split("@")[0] in VLAK else rot

static func plaat(naam: String, houding: String, rot := 0) -> Art.Plaat:
	var q := naam.split("@")
	var kleur := q[1] if q.size() > 1 else ""
	if q[0] in VLAK:
		var r := _pixels(q[0], houding, kleur)
		if rot >= 2: r = r.map(func(t: String): return t.reverse())
		var b: int = (r[0] as String).length()
		return Teken.vel(r, _letters(q[0], kleur), -b / 2, -r.size() + 1 if q[0] == "vlinder" and houding == "rust" else -r.size() / 2)
	var v: Array = []
	Vorm.fijn = true
	match q[0]:
		"vogeltje": _vogeltje(v, houding, kleur)
		"kikker": _kikker(v, houding)
		"eend": _eend(v, houding)
		"kuiken": _kuiken(v, houding)
		"krab": _krab(v, houding)
		"slak": _slak(v, houding)
		"eekhoorn": _eekhoorn(v, houding)
	if rot >= 2:
		for w in v: w["z"] = -int(w["z"])
	Vorm.fijn = false
	var n := Maat.bouw(v, Maat.om_nul())
	var merk := []
	for w in v:
		if w.has("oog"):
			var p := Maat.huid(n, Maat.punt(Vector3(w["x"], w["y"], w["z"]), Maat.om_nul()))
			merk.append({"x": roundi(p.x), "y": p.y, "z": roundi(p.z), "oog": w["oog"]})
	for _i in rot: n = Art.kwartslag(n)
	var p := Art.bak(n)
	if not rot in [0, 3]: return p
	# de ogen: na het bakken in pixels, het verre oog smaller
	merk.sort_custom(func(a, b): return a["z"] < b["z"])
	for i in merk.size():
		var w: Dictionary = merk[i]
		var x: int = w["x"]
		var z: int = w["z"]
		if rot == 3:
			x = -int(w["z"])
			z = w["x"]
		var px := (x - z) * Art.S + (1 if rot == 0 else -1) - p.dx
		var py := x + z - roundi(float(w["y"]) * Art.HG) + 1 - p.dy
		var beeld: Array = OGEN[w["oog"]][1 if i == 0 and merk.size() > 1 else 0]
		for yy in beeld.size():
			for xx in (beeld[yy] as String).length():
				var t: String = beeld[yy][xx]
				var qx: int = px - (beeld[yy] as String).length() / 2 + xx
				var qy: int = py - beeld.size() / 2 + yy
				if t == "." or qx < 1 or qy < 1 or qx >= p.img.get_width() - 1 or qy >= p.img.get_height() - 1 or p.img.get_pixel(qx, qy).a == 0.0: continue
				p.img.set_pixel(qx, qy, {"X": OOG, "o": WIT, "w": WIT}[t])
	return p

const OGEN := {
	"klein": [[".XX.", "XXoX", "XXXX", ".XX."], [".X.", "XXo", "XXX", ".X."]],
	"dicht": [["....", "X..X", ".XX.", "...."], ["...", "X.X", ".X.", "..."]],
	"kikker": [[".www.", "wXXow", "wXXXw", "wXXXw", ".www."], [".ww.", "wXow", "wXXw", "wXXw", ".ww."]],
	"boos": [[".....", "XXwww", "wXXXw", "wXXXw", ".www."], ["....", "wwXX", "wXXw", "wXXw", ".ww."]],
	"mini": [["XX", "XX"], ["XX", "XX"]],
}

# ------------------------------------------------------------------ in voxels, neus naar +x, midden op (0, 0)

static func _oog(v: Array, x: int, y: int, z: int, soort := "klein") -> void:
	for s: int in [-1, 1]:
		var wie := -1
		for i in v.size():
			if v[i]["y"] == y and v[i]["z"] == s * z and v[i]["x"] <= x + 1 and (wie < 0 or v[i]["x"] > v[wie]["x"]): wie = i
		if wie >= 0: v[wie]["oog"] = soort

static func _vogeltje(v: Array, h: String, kleur: String) -> void:
	var rug := Color("#B0906F")
	var borst := Color("#F0966A")
	var vleugel := Color("#94765A")
	if kleur == "mees":
		rug = Color("#7FA9D6")
		borst = Color("#F9DC7A")
		vleugel = Color("#6088BC")
	var vliegt := h.begins_with("vlieg")
	var laag := 3 if h == "pik" else 0
	var y := 1 if vliegt else 2
	if not vliegt:
		for z in [-1, 1]:
			Vorm.bx(v, 0, 0, z, 1, 2, 1, Palet.HOUT[4])
			Vorm.bx(v, 1, 0, z, 1, 1, 1, Palet.HOUT[4])
	Vorm.ell(v, 0, y + 2, 0, 3.4, 2.6, 2.6, rug, {"e": 2.2})
	Vorm.verf(v, 1, 5, y - 1, y + 3, -3, 3, borst)
	Vorm.verf(v, -3, 1, y - 1, y, -3, 3, WIT)
	Vorm.bx(v, -6, y + (4 if h == "pik" else 2), 0, 4, 1, 1, vleugel)
	Vorm.bx(v, -5, y + (4 if h == "pik" else 2), -1, 2, 1, 3, vleugel)
	var kx := 3 + (1 if laag else 0)
	var ky := y + 5 - laag + (1 if h in ["zingt", "kijk"] else 0)
	Vorm.ell(v, kx, ky, 0, 2.5, 2.4, 2.4, rug, {"e": 2.2})
	Vorm.verf(v, kx, kx + 3, ky - 3, ky, -2, 2, borst)
	if kleur == "mees":
		Vorm.verf(v, kx, kx + 3, ky - 1, ky, -3, 3, WIT)
		Vorm.verf(v, kx - 1, kx + 3, ky + 2, ky + 3, -2, 2, Color("#5E7FB4"))
	_oog(v, kx + 1, ky, 2)
	var geel := Color("#F2B24E")
	if h == "zingt":
		Vorm.bx(v, kx + 3, ky + 1, 0, 2, 1, 1, geel)
		Vorm.bx(v, kx + 3, ky - 1, 0, 1, 1, 1, geel)
	else: Vorm.bx(v, kx + 3, ky, 0, 2, 1, 1, geel)
	for s: int in [-1, 1]:
		if h == "vliegA":
			for i in 5: Vorm.bx(v, -2 + i / 3, y + 4 + i, s * (2 + i / 2), 4 - i / 2, 1, 1, vleugel)
		elif h == "vliegB":
			for i in 5: Vorm.bx(v, -2, y + 3 - i / 2, s * (3 + i), 4 - i / 2, 1, 1, vleugel)
		else: Vorm.bx(v, -3, y + (2 if h != "hup" else 3), s * 3, 4, 2, 1, vleugel)

static func _kikker(v: Array, h: String) -> void:
	var g := Color("#8CC474")
	var gd := Color("#6BA562")
	var buik := Color("#E9F0B8")
	var lucht := h == "sprong"
	var y := 3 if lucht else (-1 if h == "hurkt" else 0)
	Vorm.ell(v, 0, y + 3.4, 0, 5.0, 3.2, 4.2, g, {"e": 2.4, "ymin": 0})
	Vorm.verf(v, 1, 6, 0, y + 2, -4, 4, buik)
	if h == "kwaak": Vorm.ell(v, 4.5, 2.2, 0, 2.4, 2.4, 3.0, Color("#F6F3CF"), {"e": 2.0, "ymin": 0})
	for s: int in [-1, 1]:
		if lucht:
			Vorm.bx(v, -6, 3, s * 4, 5, 2, 1, gd)
			Vorm.bx(v, -9, 1, s * 4, 4, 2, 1, gd)
			Vorm.bx(v, -11, 0, s * 4, 3, 1, 1, g)
			Vorm.bx(v, 1, 3, s * 4, 4, 2, 1, gd)
			Vorm.bx(v, 4, 2, s * 4, 3, 1, 1, g)
		else:
			Vorm.ell(v, -2.5, 1.8, s * 4.4, 2.8, 2.2, 1.6, gd, {"e": 2.2, "ymin": 0})
			Vorm.bx(v, -2, 0, s * 5, 4, 1, 1, g)
			Vorm.bx(v, 3, 0, s * 3, 2, 1, 1, g)
		Vorm.ell(v, 2.0, y + 7.0, s * 2.6, 1.7, 1.7, 1.5, g, {"e": 2.2})
		Vorm.verf(v, 2, 6, y + 4, y + 4, s * 4, s * 4, Color("#F4A3AB"))
	_oog(v, 4, y + 7, 3, "dicht" if h in ["knipper", "hurkt"] else "kikker")
	Vorm.verf(v, 4, 6, y + 3, y + 3, -3, 3, gd.darkened(0.2))
	if h == "hap": for i in 9: Vorm.bx(v, 5 + i, y + 3 + i / 3, 0, 1, 1, 1 if i < 7 else 2, Color("#EE93A0"))
	for q in [[-2, 2], [0, -2], [-3, -1]]: Vorm.verf(v, q[0], q[0], y + 5, 9, q[1], q[1], gd)

static func _water(v: Array, r: float, y := 0) -> void:
	for a in 26:
		var t := TAU * a / 26.0
		Vorm.bx(v, roundi(cos(t) * r * 1.25), y, roundi(sin(t) * r), 1, 1, 1, Color("#E2F6F4") if a % 3 else Color("#C2E9EE"))

static func _eend(v: Array, h: String) -> void:
	var wit := Color("#F3E7D3")
	var bruin := Color("#C79E78")
	var kop := Color("#6FAE92")
	var geel := Color("#F2B24E")
	var land := h in ["rust", "kwaak", "loopA", "loopB"]
	if h == "duikt":
		Vorm.ell(v, 0, 2.0, 0, 3.6, 4.6, 3.6, wit, {"e": 2.2, "ymin": 0})
		Vorm.bx(v, -1, 6, -1, 2, 2, 3, bruin)
		for s: int in [-1, 1]:
			Vorm.bx(v, 1, 5, s * 2, 1, 3, 1, geel)
			Vorm.bx(v, 1, 8, s * 2, 3, 1, 1, geel)
		_water(v, 5.4)
		return
	var y := 2 if land else 0
	if land:
		var st := 1 if h == "loopA" else (-1 if h == "loopB" else 0)
		for s: int in [-1, 1]:
			Vorm.bx(v, s * st * 2, 0, s * 2, 3, 1, 2 if s > 0 else 2, geel)
			Vorm.bx(v, s * st * 2, 1, s * 2, 1, 2, 1, geel)
	var dx := 1 if h == "zwemB" else 0
	Vorm.ell(v, 0, y + 2.6, 0, 6.4, 3.4, 4.2, wit, {"e": 2.3, "ymin": y if not land else 0})
	Vorm.bx(v, -7, y + 4, -1, 3, 2, 3, bruin)
	for s: int in [-1, 1]: Vorm.ell(v, -1, y + 3.2, s * 3.8, 4.0, 2.0, 1.2, bruin, {"e": 2.4})
	Vorm.verf(v, 3, 7, 0, y + 4, -4, 4, Color("#B98A68"))
	Vorm.ell(v, 4.6 + dx, y + 8.4, 0, 2.9, 3.4, 2.7, kop, {"e": 2.3})
	Vorm.verf(v, 0, 9, y + 5, y + 5, -3, 3, WIT)
	_oog(v, 6 + dx, y + 8, 2)
	if h == "kwaak":
		Vorm.bx(v, 7 + dx, y + 8, -1, 4, 1, 3, geel)
		Vorm.bx(v, 7 + dx, y + 6, -1, 3, 1, 3, geel.darkened(0.12))
		Vorm.bx(v, 7 + dx, y + 7, -1, 1, 1, 3, Color("#8C4650"))
	else: Vorm.bx(v, 7 + dx, y + 7, -1, 4, 1, 3, geel)
	if not land: _water(v, 6.2 if h == "zwemA" else 7.0)

static func _kuiken(v: Array, h: String) -> void:
	var g := Color("#FBE08A")
	var gd := Color("#E9C063")
	var o := Color("#F0A24E")
	var land := not h.begins_with("zwem")
	var y := 1 if land else 0
	if land:
		var st := 1 if h == "loopA" else (-1 if h == "loopB" else 0)
		for s: int in [-1, 1]: Vorm.bx(v, s * st, 0, s, 2, 1, 1, o)
	Vorm.ell(v, 0, y + 1.8, 0, 3.0, 2.2, 2.4, g, {"e": 2.2, "ymin": y})
	for s: int in [-1, 1]: Vorm.bx(v, -2, y + 2, s * 2, 3, 1, 1, gd)
	Vorm.bx(v, -4, y + 2, 0, 1, 2, 1, gd)
	Vorm.ell(v, 2.0, y + 5.0, 0, 2.3, 2.3, 2.3, g, {"e": 2.2})
	Vorm.bx(v, 1, y + 7, 0, 1, 2, 1, gd)
	_oog(v, 4, y + 5, 2)
	Vorm.bx(v, 4, y + 4, 0, 2, 1, 1, o)
	if h == "piep": Vorm.bx(v, 4, y + 6, 0, 1, 1, 1, o)
	if not land: _water(v, 3.6 if h == "zwemA" else 4.4)

## De krab loopt opzij: zijn gezicht kijkt naar +x, zijn poten staan langs z.
static func _krab(v: Array, h: String) -> void:
	var r := Color("#EE8E78")
	var rd := Color("#D56F60")
	var w := 1 if h == "loopA" else (-1 if h == "loopB" else 0)
	Vorm.ell(v, 0, 3.6 + (0.6 if w else 0.0), 0, 3.6, 2.3, 5.2, r, {"e": 2.4})
	Vorm.verf(v, -2, 0, 5, 7, -2, 2, Color("#F6A892"))
	for s: int in [-1, 1]:
		for i in 3:
			var o := w * (1 if i % 2 == 0 else -1)
			Vorm.bx(v, -2 + i * 2, 1, s * 5, 1, 2, 1, rd)
			Vorm.bx(v, -2 + i * 2 + (1 if o > 0 else 0), 0, s * 6, 1, 2 if o < 0 else 1, 1, rd)
		var open_ := h in ["knipA", "boos"] or (h == "knipB" and s > 0)
		var hy := 6 if h.begins_with("knip") or h == "boos" else 3
		Vorm.bx(v, 3, 3, s * 5, 2, 2, 1, rd)
		if hy > 3: Vorm.bx(v, 4, 4, s * 6, 1, 3, 1, rd)
		Vorm.bx(v, 4, hy, s * 6 - 1, 3, 3, 3, r)
		if open_:
			Vorm.bx(v, 4, hy + 3, s * 6 - 1, 2, 2, 1, r)
			Vorm.bx(v, 4, hy + 3, s * 6 + 1, 2, 2, 1, r)
		else: Vorm.bx(v, 4, hy + 3, s * 6 - 1, 2, 1, 3, r)
		Vorm.bx(v, 2, 6, s * 2, 1, 2, 1, rd)
		Vorm.bx(v, 1, 8, s * 2 - (0 if s > 0 else 1), 2, 2, 2, r)
	_oog(v, 3, 9, 2, "boos" if h == "boos" else "kikker")
	Vorm.verf(v, 2, 5, 3, 3, -1, 1, rd.darkened(0.25))

static func _slak(v: Array, h: String) -> void:
	var lijf := Color("#EBCFA6")
	var huis := Color("#E9A6B4")
	var huisd := Color("#CB7F95")
	var weg := h == "weg"
	var lang := 1 if h == "kruipB" else 0
	if not weg:
		Vorm.ell(v, 0.5 + lang * 0.5, 0.9, 0, 6.4 + lang, 1.5, 2.2, lijf, {"e": 2.6, "ymin": 0})
		Vorm.ell(v, 5.4 + lang, 3.0, 0, 1.9, 2.6, 1.9, lijf, {"e": 2.3, "ymin": 0})
		for s: int in [-1, 1]:
			Vorm.bx(v, 5 + lang, 5, s * 2 - (1 if s > 0 else 0), 1, 3, 1, lijf)
			Vorm.bx(v, 5 + lang, 8, s * 2 - (1 if s > 0 else 0), 1, 2, 2, lijf)
		_oog(v, 6 + lang, 9, 2, "klein")
		Vorm.verf(v, 6 + lang, 9 + lang, 3, 3, 0, 1, lijf.darkened(0.3))
		Vorm.verf(v, 5 + lang, 9 + lang, 4, 4, 2, 2, Color("#F4A3AB"))
	var hy := 4.6 if not weg else 3.8
	Vorm.ell(v, -1.5, hy, 0, 4.0, 4.0, 2.8, huis, {"e": 2.1, "ymin": 0})
	# de krul op beide kanten
	for q in v:
		if q["k"] != huis or absi(q["z"]) < 2: continue
		var dx := float(q["x"]) + 1.5
		var dy := float(q["y"]) - hy
		var a := atan2(dy, dx)
		if posmod(roundi(sqrt(dx * dx + dy * dy) - a * 0.45), 2) == 0: q["k"] = huisd
	Vorm.verf(v, -6, 3, roundi(hy) + 4, 12, -1, 1, Color("#F6C9D1"))

static func _eekhoorn(v: Array, h: String) -> void:
	var b := Color("#D98C5C")
	var d := Color("#B96F48")
	var l := Color("#FCE8D3")
	var loopt := h.begins_with("loop")
	if loopt:
		var st := 1 if h == "loopA" else -1
		for s: int in [-1, 1]:
			Vorm.bx(v, 3 + st * 2, 0, s * 2, 2, 3 if st < 0 else 2, 1, d)
			Vorm.bx(v, -4 - st * 2, 0, s * 2, 3, 2, 1, d)
		Vorm.ell(v, -0.5, 3.8, 0, 5.4, 2.4, 2.4, b, {"e": 2.3})
		Vorm.verf(v, -5, 5, 0, 2, -1, 1, l)
		Vorm.ell(v, 6.0, 6.0, 0, 2.8, 2.6, 2.6, b, {"e": 2.3})
		_kop_eekhoorn(v, 6, 6, l, d, false)
		for i in 7: Vorm.ell(v, -6.0 - i * 1.1, 4.5 + sin(i * 0.6) * 2.0 + st, 0, 1.9, 1.7 + minf(i, 4) * 0.25, 1.7, d if i < 5 else l, {"e": 2.2})
		return
	for s: int in [-1, 1]: Vorm.bx(v, 0, 0, s * 2, 4, 1, 1, d)
	Vorm.ell(v, 0, 3.6, 0, 3.0, 3.8, 2.9, b, {"e": 2.3, "ymin": 0})
	Vorm.verf(v, 2, 4, 1, 6, -1, 1, l)
	var kijkt := 1 if h == "kijk" else 0
	Vorm.ell(v, 1.0, 9.4 + kijkt, 0, 3.1, 2.8, 3.0, b, {"e": 2.3})
	_kop_eekhoorn(v, 1, 9 + kijkt, l, d, h == "eetB")
	# de pluimstaart, omhoog achter de rug
	for i in 9:
		var t := i / 8.0
		Vorm.ell(v, -4.0 - sin(t * 2.6) * 2.4 + (1.6 if i > 6 else 0.0), 1.6 + i * 1.45, 0, 2.1, 1.7, 1.7 + sin(t * PI) * 0.7, d if i % 3 else b, {"e": 2.2})
	if h.begins_with("eet"):
		var y := 6 if h == "eetA" else 7
		Vorm.bx(v, 3, y, -1, 2, 2, 3, Color("#B98F62"))
		Vorm.bx(v, 3, y + 2, -1, 2, 1, 3, Color("#7A5B45"))
		for s: int in [-1, 1]: Vorm.bx(v, 3, y, s * 2, 1, 1, 1, d)
	elif h == "wuif":
		Vorm.bx(v, 2, 6, 3, 1, 4, 1, d)
		Vorm.bx(v, 2, 10, 4, 1, 2, 1, l)
		Vorm.bx(v, 3, 5, -2, 2, 1, 1, d)
	else: for s: int in [-1, 1]: Vorm.bx(v, 3, 5, s * 2, 2, 1, 1, d)

static func _kop_eekhoorn(v: Array, x: int, y: int, l: Color, d: Color, dicht: bool) -> void:
	_oog(v, x + 3, y + 1, 2, "dicht" if dicht else "klein")
	Vorm.bx(v, x + 2, y - 2, -1, 2, 2, 3, l)
	Vorm.bx(v, x + 4, y - 1, 0, 1, 1, 1, Color("#6E5349"))
	for s: int in [-1, 1]:
		Vorm.bx(v, x - 1, y + 2, s * 2, 2, 2, 1, d)
		Vorm.bx(v, x - 1, y + 4, s * 2, 1, 2, 1, d.darkened(0.12))

# ------------------------------------------------------------------ in pixels, kijkt naar rechts

static func _letters(naam: String, kleur: String) -> Dictionary:
	match naam:
		"vlinder":
			var r: Array = {"": Palet.HERFST, "geel": Palet.GEEL, "blauw": Palet.BLAUW}[kleur]
			return {"a": r[1], "b": r[2], "c": r[3], "x": OOG, "o": WIT}
		"vis":
			var r: Array = Palet.HERFST if kleur == "" else Palet.BLAUW
			return {"a": r[1], "b": r[2], "c": r[3], "d": r[4], "x": OOG, "w": WIT, "s": Color("#E2F6F4"), "t": Color("#A4DAE8")}
		"bij": return {"g": Color("#FBD673"), "G": Color("#EDB952"), "x": OOG, "v": Color("#E8F6FA"), "u": Color("#C2E3EE"), "r": Color("#8A6A3C")}
		"vleermuis": return {"m": Color("#8E82B8"), "n": Color("#746A9E"), "p": Color("#F3A9BA"), "x": OOG, "o": WIT, "w": Color("#A99ED0"), "r": Color("#544C78")}
		"vuurvlieg": return {"x": Color("#5B4A55"), "k": Color("#7E6C76"), "v": Color("#D9ECFA"), "l": Palet.LICHT, "g": Color(1.0, 0.92, 0.67, 0.45), "h": Color(1.0, 0.92, 0.67, 0.22), "d": Color("#C9B46A")}
	return {}

static func _pixels(naam: String, h: String, _kleur: String) -> Array:
	match naam:
		"vlinder":
			match h:
				"vliegA": return [".ccc.........ccc.", "cbbbcc.x.x.ccbbbc", "cboobbc.x.cbboobc", "cbobbabcxcbabbobc", ".cbbaabbxbbaabbc.", "..ccabbaxabbacc..", "...cbbaaxaabbc...", "..cbobacxcabobc..", "..cbbbc.x.cbbbc..", "...ccc.....ccc..."]
				"vliegB": return ["...cc.......cc...", "...cbbcx.xcbbc...", "...cbobcxcbobc...", "...cbbabxbabbc...", "....cbabxbabc....", ".....cbaxabc.....", "....cbbaxabbc....", "....cbobxbobc....", ".....cbcxcbc.....", "......c...c......"]
				"vliegC": return ["......cx.xc......", "......cbxbc......", "......cbxbc......", "......boxob......", "......baxab......", "......baxab......", "......cbxbc......", "......cbxbc......", ".......cxc.......", "................."]
			return [".....cccc.", "....cbbbbc", "...cbboobc", "...cbbobbc", "x.xcbabbc.", ".x.cbaabc.", "..xxaabbc.", "...xxabobc", "....cxcbbc", ".....c.cc."]
		"bij":
			match h:
				"vliegA": return ["....uuu......", "...uvvvu.uu..", "...uvvvvuvvu.", "....uvvvuvvu.", "...rrrrrrrr..", "..rxggxggrgr.", ".rgxggxggggxr", "rrgxggxggggxr", "..rxGGxGGGGr.", "...rrrrrrrr.."]
				"vliegB": return [".............", ".............", ".............", "...rrrrrrrr..", "..rxggxggrgr.", ".rgxggxggggxr", "rrgxvvvvvggxr", "..ruvvvvvvur.", "..uvvvurvvu..", "...uuu..uu..."]
			return [".............", "...uuuuu.....", "..uvvvvvuu...", ".uuvvvvvvrr..", "..rxggxggrgr.", ".rgxggxggggxr", "rrgxggxggggxr", "..rxGGxGGGGr.", "...rrrrrrrr.."]
		"vleermuis":
			match h:
				"vliegA": return ["r..................r", "rnr......r..r.....rnr".left(20), "rnnr....rmrrmr...rnnr".left(20), "rnnnr...rmmmmr..rnnr", ".rnnnr.rmxmmxmrrnnr.", ".rnnwnrrmommomrnnnr.", "..rnnwnrmmppmmnwnr..", "..rrnnnnrmmmmrnnrr..", "....rrnnrmwwmrnr....", "......rrrmwwmrr.....", ".........rrrr......."]
				"vliegB": return ["....................", ".........r..r.......", "........rmrrmr......", "........rmmmmr......", ".......rmxmmxmr.....", "....rrrrmommomrrrr..", "..rrnnnrmmppmmrnnnrr", ".rnnwnnnrmmmmrnnwnnr", "rnnwnnnrrmwwmrrnnnnr", "rnnrrnnr.rmwwr.rnnrr".left(20), "rrr..rr...rr....rr.."]
				"kijkt": return ["..r....r..", "..rn..nr..", ".rnnnnnnr.", ".rnwnnwnr.", ".rnwwwwnr.", ".rnnwwnnr.", ".rmmppmmr.", "rmommmmomr", "rmxmmmmxmr", "rmmmmmmmmr", ".rmr..rmr.", "..r....r.."]
			return ["..r....r..", "..rn..nr..", ".rnnnnnnr.", ".rnwnnwnr.", ".rnnwwnnr.", ".rnnwwnnr.", ".rnnnnnnr.", ".rmmppmmr.", "rmxxmmxxmr", "rmmmmmmmmr", ".rmr..rmr.", "..r....r.."]
		"vuurvlieg":
			match h:
				"aan": return ["...hhhhh...", "..hhggghh..", ".hhgvvgghh.", ".hggvvvgghh".left(11), "hhgllkkxghh", "hhglllkkxgh", ".hgglllgghh".left(11), ".hhgggggh..", "..hhghhh...", "...hhh....."]
				"half": return ["...........", "...........", "....vv.....", "...hvvvh...", "..hgldkkx..", "..hglldkkx.", "...hglgh...", "....hhh....", "...........", "..........."]
			return ["...........", "...........", "....vv.....", "....vvv....", "...dddkkx..", "...ddddkkx.", "....ddd....", "...........", "...........", "..........."]
		"vis":
			match h:
				"op": return ["........cc..", ".......cabc.", "......cabxbc", ".....cabbbbc", "....cabawbc.", "...cabawbc..", "..cababwc...", "..cbabcc....", ".ccbcc......", "cbccbc......", "cbc.cbc.....", ".c...cc.....", "..s...t.....", ".t.s.s......"]
				"boog": return ["...............", ".....ccccc.....", "...ccaaaaacc...", "cc.cababababxc.", "cbccabababbbbbc", ".cbbbabawawwbc.", "cbcccbwwwwwcc..", "cc...cccccc....", ".......cbc.....", "........c......"]
				_: return ["..cc...cc...", ".cbc..cbc...", ".cbcccbc....", "..cbcabc....", "..ccababc...", "....cbabac..", ".....cwbabc.", "......cwabac", ".......cbbbc", ".......cbxbc", "........cbc.", ".........c..", "..t....s..s.", "...s..t.t..."]
	return ["x"]
