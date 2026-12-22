# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## Leo de leeuw: rechtop, een bolle manenbos vol krulspelden, een schort, een theedoek over zijn schouder, en een kwast aan zijn staart.
## Hij dacht dat hij koning was, maar wast vooral af. Zijn grapje: doe("brul") = brulA (een reuzebrul) en brulB (er kwam een piepje uit).
##
## Anders dan de andere dieren is hij niet van voxels: hij bestaat uit bollen, rollen en lapjes (`_st`), en elke pixel zoekt zelf welke hij
## raakt. Zo is elke lijn rond, terwijl een pixel even groot blijft als die van het decor. Maten hieronder zijn voxels van de wereld:
## x naar voren, y omhoog (0 = vloer), z opzij (+ is de kant die je ziet), het voetpunt is (0, 0, 0).
const Palet := preload("res://kern/palet.gd")

const DOEK := Color("#FFFBF2")
const STAM := Vector3(1, 1, 1)                 ## de kijkrichting: zo ver naar je toe
const B0 := 150
const H0 := 170
const O0 := Vector2i(75, 128)                  ## de pixel van het voetpunt op het werkvel

var _d: Array = []                             ## de onderdelen
var _s := {}                                   ## het skelet van deze houding
var _R := Basis.IDENTITY                       ## de stand van de kop
var _achter := false                           ## van achteren gezien: dan zwaait hij met zijn andere poot en hangt zijn staart opzij, zodat je ze ziet

func gegevens() -> Dictionary:
	return {
		"kleuren": {
			"b": Color("#F3C678"), "d": Color("#DDA557"), "e": Color("#F2AFA0"), "l": Color("#FFF1D8"), "t": Color("#FFF1D8"),
			"m": Color("#B9683F"), "m2": Color("#A2563A"), "m3": Color("#CC8150"),              # manen
			"s": Color("#7DC3C6"), "s2": Color("#5BA3AC"), "s3": Color("#DDF2EC"),             # schort
			"r": Color("#F29DB6"), "r2": Color("#D9789A"), "g": Color("#A5DCC6"), "g2": Color("#74B8A4"),   # krulspelden
		},
		"loop": [1.1, 0.42, 1.8],
		"staat": "twee",
		"plek": "ruine",
		"eigen": {
			"brulA": {"hx": -1, "hy": 2, "oor": "perk", "staart": "r", "mond": 4, "oog": 1, "brul": 1},
			"brulB": {"hx": 0, "hy": -1, "oor": "hang", "staart": "laag", "mond": 5, "oog": 4, "brul": 2},
		},
	}

# ------------------------------------------------------------------ het skelet

func _skelet() -> void:
	var hx := float(p["hx"])
	var hy := float(p["hy"])
	var heup := Vector3(-0.5, 5.8, 0)
	var schuin := 0.05
	var nek := Vector3(2.0, 6.8, 0)
	var knik := 0.0                               # kop voorover (+) of achterover
	var rol := 0.0                                # kop scheef
	var been := "staat"
	var arm := "rust"
	var pluis := 1.0                              # hoe bol de manen staan
	var stap := int(p["stap"])
	if p["mond"] == 2: arm = "hang"; knik = 0.16; pluis = 0.96
	if p["mond"] == 1 and p["oog"] == 1: arm = "blij"
	if p["mond"] == 3: arm = "praat"; knik = -0.06
	if hx < 0 and p["oog"] == 0 and p["mond"] == 0: arm = "haar"; rol = 0.14; knik = -0.05
	if hy < -3 and not p["lig"]:                  # happen: vanuit de heup voorover
		schuin = 0.5 + (-hy - 4.0) * 0.07
		heup.x -= 1.6
		nek = Vector3(5.0, 3.6 - (-hy - 4.0) * 0.55, 0)
		knik = 0.28 + (-hy - 4.0) * 0.06
		hx = 0.0
		hy = 0.0
		arm = "laag"
	if stap > 0:
		been = "stap%d" % stap
		arm = been
		schuin = 0.12
	if p.get("zweef", 0): heup.y += 0.7; schuin = 0.10; been = "zweef"; arm = "zweef"
	if p["zit"]:
		heup = Vector3(-1.6, 4.7, 0)
		been = "zit"
		schuin = 0.02
	if p["lig"]:
		heup = Vector3(-4.4, 4.9, 0)
		schuin = 1.35
		nek = Vector3(4.6, 1.0, 0)
		knik = 0.20
		been = "lig"
		arm = "lig"
		hx = 0.0
		hy = 0.0
	if p.get("steiger", 0):
		arm = "hoog" if int(p.get("poot", 0)) > 0 else "schrik"
		if arm == "hoog" and not p.get("hop", 0): arm = "hoog2"
		if arm == "schrik": pluis = 1.10; knik = -0.05
		if p.get("hop", 0): been = "sprong"
	elif p.get("poot", 0): arm = ["", "wijs", "wuif1", "wuif2"][int(p["poot"])]
	match int(p.get("brul", 0)):
		1: arm = "brul"; knik = -0.30; pluis = 1.13; schuin = -0.06
		2: arm = "oeps"; knik = 0.10; pluis = 0.93
	var borst := heup + Vector3(sin(schuin), cos(schuin), 0) * 5.4
	var kop := borst + nek + Vector3(hx * 0.6, hy * 0.5, 0)
	var hop := Vector3(0, float(p.get("hop", 0)) * 0.75, 0)
	_s = {"heup": heup + hop, "borst": borst + hop, "kop": kop + hop, "hop": hop, "schuin": schuin, "been": been, "arm": arm, "pluis": pluis}
	# hij draait zijn gezicht een beetje naar je toe: dan staan de manen er helemaal omheen
	_R = Basis(Vector3(0, 1, 0), -0.34 if not _achter else -1.60) * Basis(Vector3(0, 0, 1), -knik) * Basis(Vector3(1, 0, 0), rol)

# ------------------------------------------------------------------ onderdelen

## Een onderdeel: soort 0 = bol, 1 = rol (as = y van de basis), 2 = lapje. `o`: verf (punt -> kleur, op het blok zelf), masker (punt -> hoort erbij).
func _st(soort: int, c: Vector3, b: Basis, k: Color, deel: String, o := {}) -> void:
	_d.append({"s": soort, "c": c, "b": b, "k": k, "deel": deel, "verf": o.get("verf", Callable()), "masker": o.get("masker", Callable())})

func _bol(c: Vector3, r: Vector3, k: Color, deel: String, o := {}) -> void: _st(0, c, Basis.from_scale(r), k, deel, o)

## Een rij bollen van a naar b, van dikte ra naar rb.
func _worst(a: Vector3, b: Vector3, ra: float, rb: float, k: Color, deel: String) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / (minf(ra, rb) * 0.45)))
	for i in n + 1:
		var t := float(i) / n
		_bol(a.lerp(b, t), Vector3.ONE * lerpf(ra, rb, t), k, deel)

## Een punt op de kop, vanaf het midden van de kop.
func _k(q: Vector3) -> Vector3: return _s["kop"] + _R * q

func _kbol(c: Vector3, r: Vector3, k: Color, deel: String, o := {}) -> void: _st(0, _k(c), _R * Basis.from_scale(r), k, deel, o)

## Een krulspeld: midden en as, allebei op de kop.
func _speld(c: Vector3, as_: Vector3, soort: String, r := 1.5, lang := 2.4) -> void:
	_rol(_k(c), (_R * as_).normalized(), soort, r, lang)

func _rol(c: Vector3, y: Vector3, soort: String, r: float, lang: float) -> void:
	var x := y.cross(Vector3(0.3, 0.2, 0.9) if absf(y.z) < 0.8 else Vector3(1, 0, 0)).normalized()
	var kl: Color = C[soort]
	var don: Color = C[soort + "2"]
	_st(1, c, Basis(x * r, y * lang, x.cross(y) * r), kl, "speld", {"verf": func(q: Vector3) -> Color:
		if absf(q.y) > 0.98: return don if Vector2(q.x, q.z).length() < 0.62 else kl.lightened(0.45)
		if absf(q.y) > 0.70: return kl.lightened(0.45)
		return don if absf(absf(q.y) - 0.28) < 0.13 else kl})

func model() -> void:
	_d = []
	_skelet()
	_staart()
	_benen()
	_romp()
	_armen()
	_kop()

func _romp() -> void:
	var h: Vector3 = _s["heup"]
	var b: Vector3 = _s["borst"]
	var dik := 4.75 + (0.35 if p.get("adem", 0) else 0.0) + (0.3 if p.get("brul", 0) == 1 else 0.0)
	var as_ := (b - h).normalized()
	var voor := Vector3(as_.y, -as_.x, 0)
	var hop: float = _s["hop"].y
	var lig: bool = p["lig"]
	var rij := []
	for i in 9:
		var t := i / 8.0
		rij.append([h.lerp(b, t) + Vector3(0, 0.3 if lig else 0.0, 0), lerpf(dik, 3.7, smoothstep(0.0, 1.0, t))])
	for q in rij: _bol(q[0], Vector3(q[1], q[1], q[1] * 1.03), C["b"], "romp")
	# het schort: een lapje dat om het lijf heen zit, met een band en een strik achterop
	var zoom := -3.1
	for q in rij:
		_bol(q[0], Vector3.ONE * (q[1] + 0.42), C["s"], "schort", {
			"masker": func(w: Vector3) -> bool:
				var u := (w - h).dot(as_)
				var f := (w - h).dot(voor)
				if u > 1.6 and u < 2.8: return true
				if u > 2.7: return f > 0.8 and absf(w.z) < 3.3 and u < 7.4
				return u > zoom and f > 0.4 - (u - zoom) * 0.12 and w.y > hop + 0.5,
			"verf": func(w: Vector3) -> Color:
				var u := (w - h).dot(as_)
				var f := (w - h).dot(voor)
				if u > 1.6 and u < 2.8: return C["s2"]
				if u < zoom + 1.0 or (u > 6.6 and f > 0.0): return C["s3"]
				return C["s"]})
	var st := h + as_ * 2.1 - voor * (dik * 1.02)
	for kant: float in [-1.0, 1.0]:
		_st(0, st + Vector3(-0.2, 0.7, kant * 2.1), Basis(Vector3(1, 0, 0), kant * -0.45) * Basis.from_scale(Vector3(0.9, 1.35, 2.1)), C["s"], "strik")
		_st(0, st + Vector3(-0.1, -2.0, kant * 1.2), Basis(Vector3(1, 0, 0), kant * -0.45) * Basis.from_scale(Vector3(0.6, 2.0, 0.85)), C["s"], "slip")
	_bol(st + Vector3(-0.6, 0.2, 0), Vector3(0.9, 1.0, 1.0), C["s3"], "knoop")
	# de theedoek: een baan over de schouder die je ziet
	var z := 3.2
	var pad := [Vector3(4.9, -4.0, z), Vector3(4.7, -1.6, z), Vector3(3.6, 1.4, z), Vector3(1.0, 3.3, z + 0.3), Vector3(-1.8, 2.4, z + 0.5), Vector3(-3.3, 0.0, z + 0.6), Vector3(-3.9, -2.4, z + 0.6)]
	for i in pad.size() - (1 if _achter else 3):              # van voren piept het eind op zijn rug er niet achter vandaan
		var a: Vector3 = b + voor * pad[i].x + as_ * pad[i].y + Vector3(0, 0, pad[i].z)
		var c: Vector3 = b + voor * pad[i + 1].x + as_ * pad[i + 1].y + Vector3(0, 0, pad[i + 1].z)
		var l := (c - a) * 0.5
		var n := l.cross(Vector3(0, 0, 1)).normalized()
		var eind := 0 if i == 0 else (1 if i == pad.size() - 2 else 2)
		_st(2, (a + c) * 0.5, Basis(l * 1.12, n * 0.42, Vector3(0, 0, 1.45)), DOEK, "doek", {"verf": func(q: Vector3) -> Color:
			var u := q.x if eind == 0 else -q.x
			if eind < 2 and u > -0.75 and u < -0.15: return C["r"]
			if eind < 2 and u > 0.25 and u < 0.6: return C["r"]
			return DOEK})

func _staart() -> void:
	var h: Vector3 = _s["heup"]
	var tz: float = {"l": 1.6, "r": 6.4}.get(p["staart"], 4.0)
	if _achter: tz = {"l": -5.0, "r": -0.4}.get(p["staart"], -2.8)
	var a := h + Vector3(-3.4, -1.4, 0.6)
	var m := h + Vector3(-8.0, -4.0, tz * 0.6)
	var e := h + Vector3(-10.4, 1.4, tz)
	if p["staart"] == "laag": e = h + Vector3(-9.6, -3.4, 5.0 if not _achter else -4.0); m = h + Vector3(-6.4, -4.4, 1.4 if not _achter else -1.4)
	if p["lig"]: a = h + Vector3(-3.0, -1.6, 1.0); m = Vector3(-10.6, 1.2, 5.4); e = Vector3(-4.6, 1.4, 7.6)
	if p["zit"]: m.y = 1.0; e = Vector3(-10.0, 2.4, 3.6 if not _achter else -3.6)
	var g := m * 2.0 - (a + e) * 0.5
	var was := a
	for i in range(1, 8):
		var t := i / 7.0
		var q := a.lerp(g, t).lerp(g.lerp(e, t), t)
		q.y = maxf(q.y, 1.0)
		_worst(was, q, 1.05, 1.0, C["b"], "staart")
		was = q
	# de kwast, met een krulspeld erin
	var op := (e - was.lerp(m, 0.3)).normalized()
	_bol(was + op * 0.8, Vector3(1.9, 1.9, 1.9), C["m"], "kwast")
	_bol(was + op * 2.2, Vector3(1.4, 1.5, 1.4), C["m3"], "kwast")

func _benen() -> void:
	var h: Vector3 = _s["heup"]
	var hop: float = _s["hop"].y
	for kant: float in [-1.0, 1.0]:
		var z := kant * 3.15
		var dij := Vector3(h.x + 0.4, h.y - 1.0, z)
		var voet := Vector3(1.1, 1.25 + hop, z)
		var om := 0.0                              # teen omhoog
		match _s["been"]:
			"stap1", "stap2":
				var naar := 1.0 if (kant > 0) == (_s["been"] == "stap1") else -1.0
				voet.x += naar * 2.7
				if naar > 0: voet.y += 0.5; om = 0.25
				else: voet.y += 0.3; om = -0.35
			"zweef": if kant > 0: voet.y += 1.4; voet.x += 0.4; om = -0.2
			"zit": voet = Vector3(4.8, 2.7, kant * 3.4); om = 0.85
			"lig": voet = Vector3(-1.0, 1.2, kant * 4.6); dij = Vector3(-4.0, 3.0, kant * 2.9)
			"sprong": voet.y -= 0.6; voet.x -= 0.6; om = -0.5
		_worst(dij, voet + Vector3(-0.5, 0.4, 0), 2.6 if not p["zit"] else 2.3, 1.75, C["b"], "been")
		var b := Basis(Vector3(0, 0, 1), om)
		_st(0, voet + b * Vector3(0.4, 0, 0), b * Basis.from_scale(Vector3(2.7, 1.45, 2.0)), C["b"], "voet")
		_st(0, voet + b * Vector3(2.1, -0.15, 0), b * Basis.from_scale(Vector3(1.3, 1.2, 1.75)), C["l"], "teen")

func _armen() -> void:
	var b: Vector3 = _s["borst"]
	for kant: float in [-1.0, 1.0]:
		var dicht := kant > 0.0
		var deze := dicht == _achter               # de poot die vrij van de manen te zien is
		var sch := b + Vector3(0.5, -0.4, kant * 3.5)
		var el := sch + Vector3(0.8, -3.0, kant * 1.5)
		var hand := el + Vector3(2.8, -0.2, -kant * 0.9)
		if dicht: hand = el + Vector3(1.9, -1.7, -0.3)            # deze poot laat de theedoek vrij
		match _s["arm"]:
			"hang": el = sch + Vector3(0.6, -3.0, kant * 1.0); hand = el + Vector3(1.0, -2.8, 0)
			"blij": el = sch + Vector3(1.8, -2.2, kant * 1.8); hand = el + Vector3(3.0, 2.2, -kant * 2.4)
			"praat": if dicht: el = sch + Vector3(1.4, -2.0, 2.0); hand = el + Vector3(3.0, 1.6, 1.0)
			"haar": if deze: el = sch + Vector3(2.2, 0.2, kant * 4.0); hand = el + Vector3(1.0, 5.2, kant * 0.6)
			"laag": el = sch + Vector3(1.8, -2.6, 0); hand = el + Vector3(1.6, -2.6, 0)
			"stap1", "stap2":
				var naar := -1.0 if dicht == (_s["arm"] == "stap1") else 1.0
				el = sch + Vector3(0.4 + naar * 1.4, -2.7, kant * 1.4)
				hand = el + Vector3(1.6 + naar * 1.4, -1.0 + naar * 0.8, -kant * 0.3)
			"wijs": if deze: el = sch + Vector3(3.4, -0.6, kant * 2.4); hand = el + Vector3(5.0, 1.2, kant * 1.4)
			"wuif1": if deze: el = sch + Vector3(2.4, -0.4, kant * 3.8); hand = el + Vector3(2.0, 5.4, kant * 1.2)
			"wuif2": if deze: el = sch + Vector3(2.6, -0.6, kant * 4.0); hand = el + Vector3(3.6, 3.6, kant * 3.0)
			"hoog": el = sch + Vector3(0.8, 0.8, kant * 4.4); hand = el + Vector3(0.6, 5.6, kant * 2.2)
			"hoog2": el = sch + Vector3(1.6, -0.6, kant * 4.0); hand = el + Vector3(1.6, 4.4, kant * 1.6)
			"schrik": el = sch + Vector3(1.6, -1.4, kant * 2.8); hand = el + Vector3(2.4, 3.0, kant * 0.4)
			"lig": el = sch + Vector3(2.6, -1.0, kant * 0.6); hand = Vector3(el.x + 6.6, 1.3, kant * 3.2)
			"brul": el = sch + Vector3(0.6, -1.0, kant * 3.4); hand = el + Vector3(2.4, 1.4, kant * 2.4)
			"oeps": if dicht: el = sch + Vector3(2.8, -1.6, 1.8); hand = el + Vector3(3.6, 2.8, -2.4)
		el.y = maxf(el.y, 1.5)
		hand.y = maxf(hand.y, 1.3)
		_worst(sch, el, 1.75, 1.45, C["b"], "arm")
		_worst(el, hand, 1.45, 1.35, C["b"], "arm")
		_bol(hand + (hand - el).normalized() * 0.5, Vector3(1.75, 1.7, 1.7), C["l"], "hand")

func _kop() -> void:
	var f: float = _s["pluis"]
	# de manen: twee kransen van krullen om het gezicht, en een bolle achterkant vol krullen
	_kbol(Vector3(-2.9, 0.5, 0), Vector3(4.9, 6.3, 6.6) * f, C["m2"], "manen")
	for krans in [[-1.8, 6.2, 6.4, 2.8, 11, 0.0, "m"], [1.3, 4.9, 5.4, 2.1, 11, 0.5, "m3"]]:
		for i in krans[4]:
			var a: float = TAU * (i + krans[5]) / krans[4]
			_kbol(Vector3(krans[0], 0.5 + cos(a) * krans[1] * f, sin(a) * krans[2] * f), Vector3.ONE * krans[3] * (1.0 + 0.13 * sin(i * 2.4)) * f, C[krans[6]], "krul%d%s" % [i, krans[6]])
	for krans in [[-5.2, 3.7, 4.0, 2.7, 7, 0.5, "m"], [-7.0, 1.4, 1.5, 2.3, 3, 0.5, "m2"]]:
		for i in krans[4]:
			var a: float = TAU * (i + krans[5]) / krans[4]
			_kbol(Vector3(krans[0] * f, 0.5 + cos(a) * krans[1] * f, sin(a) * krans[2] * f), Vector3.ONE * krans[3] * (1.0 + 0.13 * sin(i * 2.4)) * f, C[krans[6]], "krul%d%s" % [i, krans[6]])
	# krulspelden: een op de kruin, twee opzij, en drie achterop
	for q in [[0.0, 0.8, 7.7, "r"], [1.25, 0.2, 7.8, "g"], [-1.25, 0.2, 7.8, "g"], [0.72, -6.4, 5.7, "r"], [-0.72, -6.4, 5.7, "r"]]:
		if _achter and q[0] == -1.25: continue
		var a: float = q[0]
		_speld(Vector3(q[1], 0.5 + cos(a) * q[2] * f, sin(a) * q[2] * f), Vector3(0, -sin(a), cos(a)), q[3])
	_speld(Vector3(-8.7 * f, -0.4, 0), Vector3(0, 0, 1), "g")
	# oren: rond, half in de manen
	for kant: float in [-1.0, 1.0]:
		var o: Array = {"perk": [6.6, 4.4], "hang": [4.6, 6.6], "vooruit": [6.0, 4.6]}.get(p["oor"], [6.1, 4.9])
		var m := Vector3(2.0 if p["oor"] != "vooruit" else 3.0, o[0], kant * o[1]) * Vector3(1, f, f)
		_kbol(m, Vector3(1.1, 2.1, 2.1), C["b"], "oor")
		_kbol(m + Vector3(0.75, -0.1, 0), Vector3(0.7, 1.25, 1.25), C["e"], "oorhart")
	# het gezicht
	_kbol(Vector3(1.2, 0, 0), Vector3(4.2, 4.4, 4.9), C["b"], "kop")
	var kin := 0.0
	match int(p["mond"]):
		1: kin = 0.5
		3: kin = 0.9
		4: kin = 2.6
	_kbol(Vector3(3.8, -3.1 - kin, 0), Vector3(1.7, 1.3, 1.7), C["l"], "snuit")
	for kant: float in [-1.0, 1.0]: _kbol(Vector3(4.2, -1.7, kant * 1.25), Vector3(1.9, 1.6, 1.8), C["l"], "snuit")
	_kbol(Vector3(3.8, -0.2, 0), Vector3(1.9, 1.1, 1.35), C["b"], "kop")

# ------------------------------------------------------------------ van onderdelen naar pixels

static func _wereld(rot: int) -> Basis:
	match rot:
		0: return Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
		3: return Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(1, 0, 0))
		1: return Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0))
	return Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))

static func _pix(w: Vector3) -> Vector2: return Vector2((w.x - w.z) * 2.0, w.x + w.z - 2.0 * w.y)

func _bouw(naam: String) -> Dictionary:
	return _bouw_van(naam, false)

func _bouw_van(naam: String, achter: bool) -> Dictionary:
	var sleutel := naam + ("<" if achter else "")
	if _kas[0] != sleutel:
		p = houding(naam).duplicate()
		_achter = achter
		model()
		_kas = [sleutel, {"ogen": []}]
	return _kas[1]

func plaat(naam: String, rot: int) -> Art.Plaat:
	_bouw_van(naam, rot in [1, 2])
	var W := _wereld(rot)
	var n := B0 * H0
	var diep := PackedFloat32Array(); diep.resize(n); diep.fill(-1e9)
	var norm := PackedVector3Array(); norm.resize(n)
	var wie := PackedInt32Array(); wie.resize(n); wie.fill(-1)
	var raak := PackedVector3Array(); raak.resize(n)
	for i in _d.size(): _werp(i, W, diep, norm, wie, raak)
	_poets(wie, diep, norm, raak)
	var img := _kleur(W, diep, norm, wie, raak)
	var vak := img.get_used_rect()
	var pl := Art.Plaat.new(img.get_region(vak), vak.position.x - O0.x, vak.position.y - O0.y)
	_gezicht(pl, W, rot)
	return pl

## Een onderdeel op het vel: per pixel de straal in de maat van het onderdeel, waar alles een eenheidsbol, -rol of -blok is.
func _werp(nr: int, W: Basis, diep: PackedFloat32Array, norm: PackedVector3Array, wie: PackedInt32Array, raak: PackedVector3Array) -> void:
	var q: Dictionary = _d[nr]
	var soort: int = q["s"]
	var c: Vector3 = W * (q["c"] as Vector3)
	var b: Basis = W * (q["b"] as Basis)
	var inv := b.inverse()
	var nt := inv.transposed()
	var r := inv * STAM
	var rr := r.length_squared()
	var m := _pix(c)
	var gx := Vector3(b.x.x - b.x.z, b.y.x - b.y.z, b.z.x - b.z.z) * 2.0
	var gy := Vector3(b.x.x + b.x.z - 2.0 * b.x.y, b.y.x + b.y.z - 2.0 * b.y.y, b.z.x + b.z.z - 2.0 * b.z.y)
	var ex := gx.length() if soort == 0 else absf(gx.x) + absf(gx.y) + absf(gx.z)
	var ey := gy.length() if soort == 0 else absf(gy.x) + absf(gy.y) + absf(gy.z)
	var masker: Callable = q["masker"]
	var heeft := masker.is_valid()
	var Winv := W.inverse()
	for y in range(maxi(1, floori(m.y - ey) + O0.y), mini(H0 - 2, ceili(m.y + ey) + O0.y) + 1):
		var v := y - O0.y - 0.5
		for x in range(maxi(1, floori(m.x - ex) + O0.x), mini(B0 - 2, ceili(m.x + ex) + O0.x) + 1):
			var u := (x - O0.x + 0.5) * 0.5
			var w := Vector3((v + u) * 0.5, 0.0, (v - u) * 0.5)
			var o := inv * (w - c)
			var t := -1e9
			var nl := Vector3.ZERO
			if soort == 0:
				var h := o.dot(r)
				var disc := h * h - rr * (o.length_squared() - 1.0)
				if disc < 0.0: continue
				t = (sqrt(disc) - h) / rr
				nl = o + r * t
			elif soort == 1:
				var a2 := r.x * r.x + r.z * r.z
				var h := o.x * r.x + o.z * r.z
				var disc := h * h - a2 * (o.x * o.x + o.z * o.z - 1.0)
				if disc < 0.0: continue
				var ver := (sqrt(disc) - h) / a2
				var kap := (signf(r.y) - o.y) / r.y if absf(r.y) > 1e-6 else 1e9
				if kap < ver:
					if kap < (-sqrt(disc) - h) / a2: continue
					t = kap
					nl = Vector3(0, signf(r.y), 0)
				else:
					t = ver
					var e := o + r * t
					if absf(e.y) > 1.0: continue
					nl = Vector3(e.x, 0, e.z)
			else:
				var van := -1e9
				var tot := 1e9
				for a in 3:
					if absf(r[a]) < 1e-6:
						if absf(o[a]) > 1.0: tot = -1e9; break
						continue
					var t1 := (-1.0 - o[a]) / r[a]
					var t2 := (1.0 - o[a]) / r[a]
					van = maxf(van, minf(t1, t2))
					if maxf(t1, t2) < tot:
						tot = maxf(t1, t2)
						nl = Vector3.ZERO
						nl[a] = signf(r[a])
				if tot < van: continue
				t = tot
			var dp := v + 3.0 * t
			var i := y * B0 + x
			if dp <= diep[i]: continue
			var punt := w + STAM * t
			if heeft and not masker.call(Winv * punt): continue
			diep[i] = dp
			norm[i] = (nt * nl).normalized()
			wie[i] = nr
			raak[i] = o + r * t if not heeft else Winv * punt

## Losse hoekpixels weg en gaatjes dicht: dan is de omtrek een vloeiende lijn.
func _poets(wie: PackedInt32Array, diep: PackedFloat32Array, norm: PackedVector3Array, raak: PackedVector3Array) -> void:
	for ronde in 2:
		var oud := wie.duplicate()
		for y in range(1, H0 - 1):
			for x in range(1, B0 - 1):
				var i := y * B0 + x
				var buur := [i - 1, i + 1, i - B0, i + B0]
				var tel := 0
				for j: int in buur: tel += int(oud[j] >= 0)
				if oud[i] >= 0 and tel <= 1: wie[i] = -1; diep[i] = -1e9
				elif oud[i] < 0 and tel >= 3:
					for j: int in buur:
						if oud[j] >= 0: wie[i] = oud[j]; diep[i] = diep[j]; norm[i] = norm[j]; raak[i] = raak[j]; break

static func _toon(k: Color, n: Vector3) -> Color:
	var l := n.y * 0.72 + n.x * 0.52 - n.z * 0.58
	if l > 0.86: return k.lerp(Color.WHITE, 0.24)
	if l > 0.55: return k.lerp(Color.WHITE, 0.11)
	if l > 0.10: return k * Color(0.98, 0.98, 0.98)
	if l > -0.32: return k * Color(0.91, 0.89, 0.92)
	if l > -0.70: return k * Color(0.83, 0.80, 0.87)
	return k * Color(0.75, 0.71, 0.80)

func _kleur(_W: Basis, diep: PackedFloat32Array, norm: PackedVector3Array, wie: PackedInt32Array, raak: PackedVector3Array) -> Image:
	var img := Image.create_empty(B0, H0, false, Image.FORMAT_RGBA8)
	for y in range(1, H0 - 1):
		for x in range(1, B0 - 1):
			var i := y * B0 + x
			if wie[i] < 0: continue
			var q: Dictionary = _d[wie[i]]
			var deel: String = q["deel"]
			var krul := deel.begins_with("krul")
			var nn := norm[i]
			if not krul and deel != "speld":                 # glad: de bollen van een lijf lopen in elkaar over
				nn = Vector3.ZERO
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						var j := i + dy * B0 + dx
						if wie[j] >= 0 and absf(diep[j] - diep[i]) < 3.0 and _d[wie[j]]["deel"] == deel: nn += norm[j]
				nn = nn.normalized()
			var k: Color = q["k"]
			if (q["verf"] as Callable).is_valid(): k = q["verf"].call(raak[i])
			var c := _toon(k, nn)
			# een lijntje waar iets voor langs gaat
			for j: int in [i - 1, i + 1, i + B0]:
				if wie[j] < 0 or wie[j] == wie[i]: continue
				var ander: String = _d[wie[j]]["deel"]
				if ander == deel: continue
				var ver := diep[j] - diep[i]
				if krul and ander.begins_with("krul"):
					if ver > 0.9: c = k * Color(0.80, 0.75, 0.80)
				elif ver > (1.1 if ander in ["been", "arm", "voet", "hand", "doek"] and not deel in ["voet", "hand", "arm"] else 2.2): c = k * Color(0.70, 0.65, 0.73)
			c.a = 1.0
			img.set_pixel(x, y, c)
	# de omlijning
	var uit: Image = img.duplicate()
	for y in range(1, H0 - 1):
		for x in range(1, B0 - 1):
			if img.get_pixel(x, y).a > 0.0: continue
			for o: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var c := img.get_pixel(x + o.x, y + o.y)
				if c.a == 0.0: continue
				uit.set_pixel(x, y, Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN))
				break
	return uit

# ------------------------------------------------------------------ het gezicht, in pixels

const NEUSJE := Color("#8A5247")
const SNUIT := {
	0: ["..NNNNN..", "..nNNNN..", "...NNN...", "....m....", "..m.m.m..", "...m.m..."],
	1: ["..NNNNN..", "..nNNNN..", "...NNN...", ".m..m..m.", ".MMMMMMM.", "..MTTTM..", "...TTT..."],
	2: ["..NNNNN..", "..nNNNN..", "...NNN...", "....m....", "...mmm...", "..m...m.."],
	3: ["..NNNNN..", "..nNNNN..", "...NNN...", "....m....", "..MMMMM..", "..MMMMM..", "..MTTTM..", "...MMM..."],
	4: ["...NNNNN...", "...nNNNN...", ".mmmNNNmmm.", "mMwMMMMMwMm", "mMwMMMMMwMm", "mMMMMMMMMMm", "mMMMMMMMMMm", "mMMTTTTTMMm", ".MTTTTTTTM.", "..TTTTTTT.."],
	5: ["..NNNNN..", "..nNNNN..", "...NNN...", "....m....", "...MMM...", "...MMM..."],
}
## Een schrikoog, zachter dan dat van de anderen: een bruine rand en veel wit.
const SCHRIK := [[".rrrr.", "rwwwwr", "rwXXwr", "rwXXwr", "rwwwwr", ".rrrr."], [".rrr.", "rwwwr", "rwXXr", "rwXXr", "rwwwr", ".rrr."]]

func _gezicht(pl: Art.Plaat, W: Basis, rot: int) -> void:
	var og := []
	for z: float in [-2.75, 2.75]:
		var u := _pix(W * _k(Vector3(1.2 + 4.2 * sqrt(maxf(0.0, 1.0 - pow(z / 4.9, 2) - pow(1.2 / 4.4, 2))), 1.2, z)))
		og.append([floori(u.x) - pl.dx, floori(u.y) + 1 - pl.dy])
	if _achter: og[0] = [-99, -99]                # over zijn schouder: het verre oog zit achter zijn neus
	if p["oog"] != 4: Ogen.teken(pl.img, "muis", p, C, og)
	else:
		for kant in 2: _stip(pl.img, SCHRIK[1 - kant], Vector2i(og[kant][0], og[kant][1]) - Vector2i(3 - kant if rot == 0 else 2, 3), {"r": Color("#7A4A38"), "w": Color.WHITE, "X": Ogen.OOG}, false)
	if p["oog"] == 2:                          # sip: wenkbrauwtjes die in het midden omhoog staan
		_stip(pl.img, ["...bb", "bbb.."], Vector2i(og[1][0] - 2, og[1][1] - 6), {"b": C["m2"]}, rot == 3)
		_stip(pl.img, ["bb..", "..bb"], Vector2i(og[0][0] - 2, og[0][1] - 6), {"b": C["m2"]}, rot == 3)
	var o := _pix(W * _k(Vector3(5.8, -0.2, 0)))
	var rijen: Array = SNUIT.get(int(p["mond"]), SNUIT[0])
	var kl := {"N": NEUSJE, "n": NEUSJE.lightened(0.38), "m": Color("#A8745A"), "M": MOND, "T": TONG, "w": DOEK}
	_stip(pl.img, rijen, Vector2i(floori(o.x) - pl.dx - (rijen[0] as String).length() / 2, floori(o.y) - pl.dy - 1), kl, rot == 3)

func _stip(img: Image, rijen: Array, op: Vector2i, kl: Dictionary, spiegel: bool) -> void:
	for j in rijen.size():
		var b := (rijen[j] as String).length()
		for i in b:
			if rijen[j][i] == ".": continue
			var q := op + Vector2i(b - 1 - i if spiegel else i, j)
			if q.x > 0 and q.y > 0 and q.x < img.get_width() - 1 and q.y < img.get_height() - 1 and img.get_pixelv(q).a > 0.0: img.set_pixelv(q, kl[rijen[j][i]])

## Waar het spel iets tekent dat hij draagt: in zijn voorpoten, en op zijn rug.
func ankerpunten(naam: String) -> Dictionary:
	_bouw(naam)
	var b: Vector3 = _s["borst"]
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		for q in [["bek", b + Vector3(5.4, -3.0, 0)], ["rug", b + Vector3(-4.0, 0, 0)]]:
			var u := _pix(_wereld(rot) * q[1])
			uit[q[0]].append([roundi(u.x), roundi(u.y)])
	_d = []                                    # dit is de laatste vraag over een houding; de verf en maskers houden elkaar anders vast
	_kas = ["", {"ogen": []}]
	return uit
