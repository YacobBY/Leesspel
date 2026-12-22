# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleren van aflevering 5, zoals stukken.gd (daar staat wat d, k en m zijn): de laarzen van Soes, de hoed van de imker, en wat er van de reuzenmuts
## van de theepot overbleef (een sjaal, of de pompon). Voor Komma een tulp.
const Stukken := preload("res://kleren/stukken.gd")

static func doe(d, stuk: String, k: Array, m: Dictionary) -> void:
	match stuk:
		"laarzen": _laarzen(d, k, m)
		"hoed_imker": _imker(d, k, m)
		"sjaal_muts": _sjaal_muts(d, k, m)
		"pompon": _pompon(d, k, m)
		"k_tulp": _tulp(d, k, m)

## Twee laarzen aan een touwtje over je rug: een bungelt links, een rechts. k: laars, rand, touw, zool en binnenkant.
static func _laarzen(d, k: Array, m: Dictionary) -> void:
	var x := (m["l"] as float) * 0.05
	var r: float = m["R"]
	var los: bool = d._T.origin.y > 30.0                      # in de kast: naast elkaar aan hun touwtje
	if los:
		for s: float in [-1.0, 1.0]:
			d._staf(Vector3(0, 7.4, 0), Vector3(0, 3.6, s * 3.6), 0.6, 0.6, k[2], "touw")
			_laars(d, k, Vector3(0, 3.0 + s * 0.5, s * 3.9), Vector3.DOWN, Vector3(1, 0, 0), 1.0, "a" if s < 0.0 else "b")
		d._bol(Vector3(0, 7.8, 0), Vector3(1.0, 1.0, 1.4), k[2], "touw")
		return
	var vorig := Vector3.ZERO
	for i in 9:                                               # het touwtje over de rug
		var a := -1.35 + 2.7 * i / 8.0
		var q := Vector3(x, cos(a) * (r + 0.5) - r, sin(a) * (r + 0.6))
		if i > 0: d._staf(vorig, q, 0.62, 0.62, k[2], "touw", 0.2)
		vorig = q
	d._bol(Vector3(x, 0.8, 0), Vector3(0.9, 0.8, 1.3), k[2], "touw")
	var omlaag: Vector3 = (d._T.basis.inverse() * Vector3.DOWN).normalized() if not m["lig"] else Vector3(0, -0.35, 0)
	var maat := 1.02 if r > 4.2 else 0.9
	for s: float in [-1.0, 1.0]:
		var p := Vector3(x + s * 0.6, -r * 0.70, s * (r + 1.5))
		_laars(d, k, p, (omlaag + Vector3(0, 0, s * 0.10)).normalized(), Vector3(1, 0, 0), maat, "a" if s < 0.0 else "b")

## p = midden van de opening, naar = richting van de schacht, voor = waar de neus heen wijst.
static func _laars(d, k: Array, p: Vector3, naar: Vector3, voor: Vector3, g: float, n: String) -> void:
	voor = (voor - naar * voor.dot(naar)).normalized()
	var hiel := p + naar * 5.0 * g
	d._staf(p + naar * 0.6 * g, hiel, 2.05 * g, 1.75 * g, k[0], "laars" + n, 0.6)
	d._staf(hiel + voor * 0.2, hiel + voor * 2.9 * g + naar * 0.25, 1.75 * g, 1.6 * g, k[0], "laars" + n, 0.7)
	d._kleur(p - naar * 1.3 * g, Vector3.ONE * 2.1 * g, k[1], "laars" + n)
	d._kleur(p - naar * 1.9 * g, Vector3.ONE * 1.5 * g, k[3], "laars" + n)
	d._staf(hiel + naar * 1.5 * g - voor * 0.6, hiel + naar * 1.7 * g + voor * 3.4 * g, 0.7 * g, 0.7 * g, k[3], "zool" + n, 0.2)

## Een strohoed met een brede rand; de witte sluier hangt van de rand af, van voren is hij opgeslagen. k: stro, band, sluier, plooi.
static func _imker(d, k: Array, m: Dictionary) -> void:
	d._bus(Vector3(0, 0, 0), 0.5, 7.9, 7.5, k[0], "rand", 0.45)
	d._bus(Vector3(0, 2.4, 0), 2.3, 4.7, 4.1, k[0], "bol", 1.2)
	d._kleur(Vector3(0, 1.2, 0), Vector3(9, 0.9, 9), k[1], "bol")
	var klein: bool = m.get("kort", 1.0) < 1.0
	var lang := 7.0 if not klein else 6.0
	for i in 9:                                                # van oor tot oor, achter langs
		var a := PI * 0.42 + PI * 1.16 * i / 8.0
		var boven := Vector3(cos(a) * 6.9, -0.6, sin(a) * 6.9)
		var onder := Vector3(cos(a) * 6.5, -lang, sin(a) * 6.5)
		d._staf(boven, onder, 1.15, 1.45, k[2], "sluier", 0.9)
		if i in [2, 4, 6]: d._kleur(boven.lerp(onder, 0.55) * Vector3(1.16, 1, 1.16), Vector3(0.75, 3.4, 0.75), k[3], "sluier")
	for s: float in [-1.0, 1.0]:                               # opgeslagen over de rand, met een vouw
		d._staf(Vector3(2.8, 0.9, s * 6.2), Vector3(6.0, 1.2, s * 3.2), 0.8, 0.62, k[2], "vouw%d" % s, 0.4)
		d._staf(Vector3(6.0, 1.2, s * 3.2), Vector3(6.6, 1.2, 0), 0.62, 0.55, k[2], "vouw%d" % s, 0.4)

## Een stuk van de reuzenmuts als sjaal: dikke ribbels in geel, wit en roze, met een pompon aan het eind. k: geel, wit, roze.
static func _sjaal_muts(d, k: Array, m: Dictionary) -> void:
	for j in 2: d._bol(Vector3(0.3, -0.9 + j * 2.0, 0), Vector3(6.3 - j * 0.4, 1.75, 6.3 - j * 0.4), k[[0, 2][j]], "sjaal%d" % j)
	d._kleur(Vector3(0.3, -1.5, 0), Vector3(9, 0.62, 9), k[1], "sjaal0")
	if m["lig"]: return
	var klein: bool = m.get("kort", 1.0) < 1.0
	var a := Vector3(3.6, -0.6, 4.4)
	var h: Vector3 = m["hang"]
	var l: float = 6.2 * (1.0 if klein else Stukken._past(d, m, a, 10.0))
	var e := a + h * l + Vector3(0.4, 0, 0.9) * l / 6.0
	for i in 4: d._staf(a.lerp(e, i / 4.0), a.lerp(e, (i + 1) / 4.0), 1.75, 1.8, k[[0, 1, 2, 0][i]], "slip", 0.15)
	for i in 5: d._bol(e + h * 1.7 + Vector3(cos(i * 1.257), sin(i * 1.257), 0.4 * (i % 2)) * 0.9, Vector3.ONE * 1.35, k[1], "bol", 0.5)

## De pompon van de theemuts als hoed: een grote pluizige bal, een beetje scheef, met een los draadje. k: wol, schaduw in de wol, draad, rand.
static func _pompon(d, k: Array, m: Dictionary) -> void:
	d._T = d._T * Stukken._tussen_de_oren(m) * d._stelsel(Vector3(-0.2, 0, 0), 0.0, 0.0, 0.10)
	d._bus(Vector3(0, 0.0, 0), 0.8, 4.9, 4.7, k[3], "boord", 0.7)
	d._bol(Vector3(0, 4.4, 0), Vector3(4.9, 4.5, 4.9), k[0], "bol", 0.6)
	for i in 22:                                               # plukken, verdeeld over de bal
		var y := 1.0 - 2.0 * (i + 0.5) / 22.0
		if y < -0.75: continue
		var a := i * 2.399963
		var q := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		d._bol(Vector3(0, 4.4, 0) + q * Vector3(4.6, 4.2, 4.6), Vector3.ONE * 1.5, k[0], "bol", 0.4)
		if i % 3 == 0: d._kleur(Vector3(0, 4.4, 0) + q.rotated(Vector3.UP, 0.4) * Vector3(5.3, 4.8, 5.3), Vector3.ONE * 0.9, k[1], "bol")
	d._staf(Vector3(3.4, 7.8, 2.0), Vector3(5.6, 9.6, 3.4), 0.55, 0.5, k[2], "draad", 0.2)
	d._staf(Vector3(5.6, 9.6, 3.4), Vector3(7.4, 8.6, 4.6), 0.5, 0.5, k[2], "draad", 0.2)

## Een gele tulp op zijn kop, als een muts: de blaadjes omlaag, de steel omhoog met een blad eraan. k: geel, lichte streep, groen, blad.
static func _tulp(d, k: Array, _m: Dictionary) -> void:
	d._bol(Vector3(0, 3.0, 0), Vector3(4.5, 4.4, 4.5), k[0], "tulp", 0.5)
	for i in 6:                                                # zes brede blaadjes, om en om voor en achter, met een puntje
		var a := TAU * i / 6.0 + 0.26
		var u := Vector3(cos(a), 0, sin(a))
		var r := 4.7 if i % 2 else 4.1
		var naar := (Vector3.DOWN + u * 0.10).normalized()
		d._blad(u * r + Vector3(0, 1.7, 0), naar, Vector3(-u.z, 0, u.x), Vector3(4.6, 2.9, 1.15), k[0], "blaadje%d" % i)
		d._staf(u * (r + 0.3) + Vector3(0, -1.2, 0), u * (r + 0.6) + Vector3(0, -3.3, 0), 1.0, 0.35, k[0], "blaadje%d" % i, 0.6)
		d._kleur(u * (r + 0.9) + Vector3(0, 0.4, 0), Vector3(0.9, 2.6, 0.9), k[1], "blaadje%d" % i)
	d._staf(Vector3(0, 6.2, 0), Vector3(-0.6, 9.4, 0.4), 0.95, 0.8, k[2], "steel", 0.4)
	d._staf(Vector3(-0.6, 9.4, 0.4), Vector3(-2.2, 11.6, 0.8), 0.8, 0.75, k[2], "steel", 0.4)
	d._blad(Vector3(-0.2, 8.6, 3.2), Vector3(0.1, 0.5, 1.0), Vector3(1, 0.4, -0.2), Vector3(3.2, 1.5, 0.7), k[3], "blad")
