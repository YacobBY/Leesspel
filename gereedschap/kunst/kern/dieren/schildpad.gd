# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## Schildje, een heel oude schildpad: een hoog bol schild met een lichte ster in elk vak, een lange rimpelnek, een rond brilletje, witte
## wenkbrauwen en een rood strikje. Eigen grapje, twee keer A en B: eerst doe("schild") (kop en poten weg, het schild schudt even), dan doe("thee")
## (een pootje met een kopje thee komt naar buiten, en in het donker glimmen twee ogen).
##
## Hij is overal rond, dus hij wordt niet uit voxels gebouwd: `model()` zet bollen en buizen neer, en `plaat()` kijkt per kunstpixel welke
## daarvan vooraan zit, op dezelfde maat, met hetzelfde aanzicht en hetzelfde licht als de voxels. Maten zijn die van het raster van
## dier.gd (hond), maar gemeten vanaf het voetpunt: x naar voren, y omhoog vanaf de vloer, z naar de kant die je ziet.

const LENS := Color("#DCEAC8")
const BRIL := Color("#7A4A55")
const STRIK := Color("#DB6A62")
const WIT := Color("#FBF7F0")
const DONKER := Color("#5A4448")

const B := 128                               ## het tekenvel, met het voetpunt op V
const H := 120
const V := Vector2i(64, 88)

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#93BD8B"), "d": Color("#648F6E"), "e": Color("#E9A9A0"), "l": Color("#DDE5AE"), "t": Color("#F7F0D4"),
			"s": Color("#C98A58"), "s1": Color("#DDA468"), "s2": Color("#F8DD9C"), "s3": Color("#8E5A45"), "r": Color("#E6BC7C"), "r1": Color("#C99159")},
		"loop": [0.55, 0.24, 0.6],
		"kleding": [["strikje", {"kl": STRIK}], ["bril", {"kl": BRIL}]],      # voor het portret; hier tekent hij ze zelf
		"plek": "strand",
		"eigen": {"schildA": {"schild": 1}, "schildB": {"schild": 2}, "theeA": {"schild": 3}, "theeB": {"schild": 4, "oog": 1}},
	}

# ------------------------------------------------------------------ het skelet

var _m: Array = []                           ## de vormen
var _schild := Transform3D()                 ## van schild naar wereld
var _kop := Transform3D()                    ## van kop naar wereld
var _hand := Vector3.ZERO
var _lang := 0.0                             ## hoe ver langs een buis het punt zit dat nu kleur krijgt

## Waar alles zit in deze houding: {y, op: het schild (hoogte, graden voorover), kop, knik: de kop (graden)}
func _stand() -> Dictionary:
	var s := {"y": 5.2, "op": 0.0, "kop": Vector3(12.2 + hx * 0.8, 18.4 + hy * 0.9, 0.0), "knik": 0.0}
	if hy <= -3 and not p["lig"]:            # happen: de nek strekt zich naar de grond
		s["kop"] = Vector3(14.6 + hx * 0.4, 8.2 + (hy + 4) * 0.9, 0.0)
		s["knik"] = -16.0
	if p["oog"] == 2: s["kop"] = Vector3(13.4, 13.0, 0.0); s["knik"] = -14.0
	if p["zit"]: s["op"] = 24.0; s["y"] = 6.4; s["kop"] = Vector3(9.4, 21.2, 0.0)
	if p["lig"]: s["y"] = 3.0; s["kop"] = Vector3(12.4, 4.0, 0.0); s["knik"] = -3.0
	if int(p["oog"]) == 4:                   # schrikken: de kop schiet half het schild in
		s["op"] = 10.0
		s["kop"] = Vector3(9.8, 13.4, 0.0) if p.get("hop", 0) else Vector3(9.2, 11.6, 0.0)
	elif p.get("steiger", 0):                # juichen: op de achterpoten
		s["op"] = 34.0 if int(p["steiger"]) > 3 else 22.0
		s["y"] = 8.4 if int(p["steiger"]) > 3 else 7.2
		s["kop"] = Vector3(8.6, 23.0, 0.0) if int(p["steiger"]) > 3 else Vector3(10.0, 21.4, 0.0)
	if p.has("schild"):
		s["y"] = 2.7
		s["op"] = 9.0 + [0.0, 3.0, 7.0, 7.0][int(p["schild"]) - 1]
	return s

func model() -> void:
	var s := _stand()
	var hop := float(p.get("hop", 0))
	_schild = Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(s["op"])), Vector3(-2.6, float(s["y"]) + hop, 0.0))
	_kop = Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(s["knik"])), s["kop"] + Vector3(0, hop, 0))
	_bouw_schild()
	if p.has("schild"):
		_holte()
		return
	_bouw_poten(hop)
	_bouw_nek()
	_bouw_kop()
	# het staartje
	var tz: float = {"l": -2.2, "r": 2.2}.get(p["staart"], 0.0)
	buis([_schild * Vector3(-7.4, -1.6, 0), _schild * Vector3(-11.2, -1.4, tz * 0.5), _schild * Vector3(-13.0, -2.6 if p["staart"] == "laag" else -0.8, tz)], [1.4, 1.2, 0.6], C["b"])

# ------------------------------------------------------------------ het schild

## De vakken: een rij over de rug en aan elke kant een rij. Elk vak heeft een hart; een punt hoort bij het dichtstbijzijnde hart.
const VAKKEN := [[-68, 0], [-34, 0], [0, 0], [34, 0], [68, 0], [-58, 50], [-19, 47], [19, 47], [58, 50], [-58, -50], [-19, -47], [19, -47], [58, -50]]
static var _hart: Array = []

static func _harten() -> Array:
	if _hart.is_empty():
		for q in VAKKEN:                      # graden naar voren, graden opzij
			var a := deg_to_rad(q[0])
			var b := deg_to_rad(q[1])
			_hart.append(Vector3(sin(a) * cos(b * 0.55), cos(a) * cos(b), sin(b)).normalized())
	return _hart

## Hoe hoog de rand van het schild zit: voor een boogje boven de nek, achter een klein beetje boven de staart.
func _boog(x: float, z: float) -> float:
	var a := atan2(z, x)
	return (4.2 if p.has("schild") else 2.2) * exp(-pow(a / 0.55, 2)) + 0.5 * exp(-pow((PI - absf(a)) / 0.4, 2))

func _boven_rand(q: Vector3) -> bool: return q.y > _boog(q.x, q.z) - 0.4

## [kleur, nummer van het vak] op het schild.
func _vakken(q: Vector3) -> Array:
	var n := Vector3(q.x / 8.9, q.y / 8.6, q.z / 8.2).normalized()
	var wie := 0
	var af := 9.0
	var h := _harten()
	for i in h.size():
		var d := n.distance_to(h[i])
		if d < af: af = d; wie = i
	return [C["s2"] if af < 0.13 else (C["s1"] if af < 0.25 else C["s"]), wie + 1]

func _bouw_schild() -> void:
	var adem := 0.5 if p.get("adem", 0) else 0.0
	bol(Vector3(0, 0, 0), Vector3(8.9, 8.6 + adem, 8.2), C["s"], {"t": _schild, "deel": 1,
		"snij": "_boven_rand", "verf": "_vakken"})
	# de rand: een krans van lichte schildjes
	for i in 144:
		var a := TAU * i / 144.0
		var m := Vector3(cos(a) * 8.8, 0.0, sin(a) * 8.1)
		m.y = _boog(m.x, m.z) - 0.1
		bol(m, Vector3.ONE * 1.55, C["r1"] if i % 12 in [5, 6] else C["r"], {"t": _schild, "deel": 2, "as": _schild.basis * Vector3(-sin(a) * 8.8, 0, cos(a) * 8.1).normalized(), "lang": 0.0, "eind": false})
	# de buik
	bol(Vector3(0, -0.6, 0), Vector3(8.0, 3.0, 7.0), C["l"], {"t": _schild, "deel": 3})

## Als hij binnen zit: een donkere opening onder de boog.
func _holte() -> void:
	bol(Vector3(5.8, 0.4, 0), Vector3(3.2, 3.8, 5.4), DONKER, {"t": _schild, "deel": 4, "vlak": true})
	if int(p["schild"]) < 3: return
	var hoog := 0.0 if int(p["schild"]) == 3 else 1.2
	_hand = Vector3(12.0, 6.4 + hoog, 11.0)
	buis([_schild * Vector3(6.4, -1.2, 3.6), Vector3(11.4, 2.6, 7.6), _hand + Vector3(-0.8, -1.6, 0.0)], [1.9, 1.9, 1.7], C["b"], {"deel": 5})

# ------------------------------------------------------------------ poten, nek en kop

func _bouw_poten(hop: float) -> void:
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var voor := i > 1
		var kant := 1.0 if i % 2 else -1.0
		var heup: Vector3 = _schild * Vector3(5.4 if voor else -5.6, -0.6, 5.0 * kant)
		var voet := Vector3((4.2 if voor else -9.0) + int(duw[i]) * 1.9, hop * (0.55 if voor else 0.8), 6.7 * kant)
		if int(duw[i]) > 0: voet.y += 0.9
		if p.get("zweef", 0) and i in [0, 3]: voet.y += 1.2
		var op := false
		if p["lig"]: voet = Vector3(5.8 if voor else -10.6, 0.0, 8.4 * kant)
		elif p["zit"] and not voor: voet = Vector3(-5.0, 0.0, 8.0 * kant)
		elif voor and p.get("steiger", 0) and p["oog"] != 4:         # juichen: twee pootjes in de lucht
			voet = heup + Vector3(3.2, 6.6 if int(p["poot"]) == 2 else 3.0, 4.6 * kant)
			op = true
		elif voor and p.get("steiger", 0): voet = Vector3(7.4, hop + 1.6, 7.8 * kant)
		elif i == 3 and p.get("poot", 0):
			op = true
			match int(p["poot"]):
				1: voet = heup + Vector3(11.6, 4.2, 3.4)
				2: voet = heup + Vector3(3.8, 10.0, 6.6)
				3: voet = heup + Vector3(-1.4, 9.8, 7.0)
		var knie := heup.lerp(voet, 0.5) + (Vector3(0.6, -1.2, 1.4 * kant) if op else Vector3(0.7 if voor else -0.5, 0.0, 0.8 * kant))
		var dik := 1.9 if op else 2.35
		buis([heup + Vector3(0, -0.5, -0.4 * kant), knie, voet + Vector3(0, 0.0 if op else 1.3, 0)], [1.9, dik, dik], C["b"], {"deel": 6 + i})
		if not op: bol(voet + Vector3(0.3, 0.9, 0), Vector3(2.6, 1.5, 2.5), C["b"], {"deel": 6 + i})
		for n in 3:                            # nageltjes
			var a := deg_to_rad((n - 1) * 48.0 + 24.0 * kant)
			var q := voet + (Vector3(cos(a) * 2.4, 0.7, sin(a) * 2.3) if not op else Vector3(cos(a) * 0.9 + 0.3, 1.7, sin(a) * 1.6))
			bol(q, Vector3.ONE * 0.72, C["t"], {"deel": 6 + i})

## Rimpels: om de zoveel een donkere plooi rond de nek.
func _rimpels(_q: Vector3) -> Array:
	return [C["d"] if fposmod(_lang, 2.1) < 0.8 else C["b"], 0]

func _bouw_nek() -> void:
	var a: Vector3 = _schild * Vector3(5.6, 0.2, 0)
	var e: Vector3 = _kop * Vector3(-1.8, -2.4, 0)
	var m := Vector3(maxf(a.x + 3.0, e.x + 0.6), lerpf(a.y, e.y, 0.25), 0.0)
	buis([a, m, e], [3.0, 2.7, 2.5], C["b"], {"deel": 11, "verf": "_rimpels"})
	# het strikje, laag om de nek
	if p["lig"]: return
	var g := m * 2.0 - (a + e) * 0.5
	var s := a.lerp(g, 0.58).lerp(g.lerp(e, 0.58), 0.58)
	var as_ := (e - a).lerp(g - a, 0.3).normalized()
	var voor := Vector3(as_.y, -as_.x, 0) if as_.y > 0.3 else Vector3(0.9, 0.4, 0)
	for kant: float in [-1.0, 1.0]:
		bol(s + voor * 2.5 + Vector3(0, 0, kant * 1.9), Vector3(0.9, 1.1, 1.4), STRIK, {"deel": 12})
		bol(s + voor * 2.3 + Vector3(0, 0.1, kant * 3.0), Vector3(1.0, 1.8, 1.1), STRIK, {"deel": 12})
	bol(s + voor * 3.3, Vector3(1.0, 1.1, 1.0), STRIK.darkened(0.25), {"deel": 12})

## De snuit, met het streepje van zijn mond.
func _snuit(q: Vector3) -> Array:
	var mo := int(p["mond"]) if int(p["oog"]) != 4 else 4
	var y := q.y + q.z * q.z * (0.05 if mo == 2 else -0.07)
	return [(C["d"] as Color).darkened(0.25) if mo in [0, 2] and absf(y - 0.45) < 0.4 and absf(q.z) < 2.9 else C["l"], 0]

func _bouw_kop() -> void:
	var mo := int(p["mond"]) if int(p["oog"]) != 4 else 4
	bol(Vector3(0, 0, 0), Vector3(4.7, 4.3, 4.9), C["b"], {"t": _kop, "deel": 13})
	if mo in [1, 3]:                          # de bek open: donker, met een kin eronder
		var laag := -4.5 if mo == 3 else -3.8
		bol(Vector3(3.5, -2.9, 0), Vector3(3.0, 1.5, 2.9), MOND, {"t": _kop, "deel": 14, "vlak": true})
		bol(Vector3(3.0, laag, 0), Vector3(3.0, 1.0, 2.8), C["l"], {"t": _kop, "deel": 13})
	bol(Vector3(3.5, -0.8 if mo in [1, 3] else -1.3, 0), Vector3(3.4, 1.9 if mo in [1, 3] else 2.4, 3.6), C["l"], {"t": _kop, "deel": 13, "verf": "_snuit"})
	for kant: float in [-1.0, 1.0]:
		bol(Vector3(3.5, 3.1, 2.8 * kant), Vector3(0.9, 0.75, 1.6), WIT, {"t": _kop, "deel": 15, "voor": true})      # witte wenkbrauwen
		buis([_kop * Vector3(2.6, 1.1, 4.4 * kant), _kop * Vector3(0.6, 1.5, 5.0 * kant), _kop * Vector3(-1.2, 1.1, 4.8 * kant)], [0.4, 0.4, 0.4], BRIL, {"deel": 13, "vlak": true})

func _oogpunt(kant: float) -> Vector3:
	if p.has("schild"): return _schild * Vector3(9.0, -0.3, -0.9 + 1.6 * kant)
	return _kop * Vector3(3.9, 0.7, 3.0 * kant)

# ------------------------------------------------------------------ bollen en buizen

## Een bol: midden, halve maten. o: t = Transform3D ervoor, deel (tussen delen komt een lijntje), vlak (geen licht en schaduw),
## snij = de functie die zegt of een punt erbij hoort, verf = de functie die [kleur, vak] geeft (namen).
func bol(m: Vector3, r: Vector3, k: Color, o := {}) -> void:
	var t: Transform3D = o.get("t", Transform3D())
	_m.append({"m": t * m, "b": t.basis, "i": t.basis.inverse(), "r": r, "k": k, "o": o, "lm": m})

## Een buis door drie punten (een boog), met drie diktes.
func buis(q: Array, r: Array, k: Color, o := {}) -> void:
	var a: Vector3 = q[0]
	var g: Vector3 = q[1] * 2.0 - (q[0] + q[2]) * 0.5
	var e: Vector3 = q[2]
	var n := maxi(6, ceili((a.distance_to(q[1]) + (q[1] as Vector3).distance_to(e)) / 0.4))
	var was := a
	var lang := 0.0
	for i in n + 1:
		var t := float(i) / n
		var m := a.lerp(g, t).lerp(g.lerp(e, t), t)
		var d := lerpf(r[0], r[1], t * 2.0) if t < 0.5 else lerpf(r[1], r[2], t * 2.0 - 1.0)
		var as_ := (a.lerp(g, t + 0.02).lerp(g.lerp(e, t + 0.02), t + 0.02) - m).normalized()
		if i > 0: lang += m.distance_to(was)
		was = m
		bol(m, Vector3.ONE * d, k, o.merged({"as": as_, "lang": lang, "eind": i in [0, n]}))

# ------------------------------------------------------------------ van vormen naar pixels

## Aanzicht: van model naar gedraaid (zie Gasten.draai; richting 2 en 3 zijn het spiegelbeeld van 1 en 0) en terug.
static func _heen(q: Vector3, rot: int) -> Vector3:
	return [q, Vector3(q.z, q.y, -q.x), Vector3(-q.x, q.y, q.z), Vector3(q.z, q.y, q.x)][rot]

static func _terug(q: Vector3, rot: int) -> Vector3:
	return [q, Vector3(-q.z, q.y, q.x), Vector3(-q.x, q.y, q.z), Vector3(q.z, q.y, q.x)][rot]

## Punt naar pixel op het tekenvel.
func _px(q: Vector3, rot: int) -> Vector2:
	var w := _heen(q, rot) * Maat.MAAT
	return Vector2((w.x - w.z) * Art.S, w.x + w.z - w.y * Art.HG + 1.0) + Vector2(V)

## Licht van rechtsboven in stappen, dezelfde tinten als de kangoeroe.
static func _toon(k: Color, n: Vector3) -> Color:
	var l := n.y * 0.72 + n.x * 0.52 - n.z * 0.58
	if l > 0.80: return k.lerp(Color.WHITE, 0.20)
	if l > 0.52: return k.lerp(Color.WHITE, 0.10)
	if l > 0.12: return k * Color(0.97, 0.97, 0.97)
	if l > -0.28: return k * Color(0.90, 0.89, 0.92)
	if l > -0.70: return k * Color(0.82, 0.80, 0.88)
	return k * Color(0.74, 0.71, 0.81)

func _bouw(naam: String) -> Dictionary:
	if _kas[0] == naam: return _kas[1]
	p = houding(naam).duplicate()
	hx = int(p["hx"])
	hy = int(p["hy"])
	_m = []
	model()
	var bek: Vector3 = _hand if p.has("schild") else _kop * Vector3(6.6, -2.0, 0)
	_kas = [naam, {"ogen": [_oogpunt(-1.0), _oogpunt(1.0)], "merken": {"bek": bek, "rug": _schild * Vector3(0, 8.5, 0)}}]
	return _kas[1]

func ankerpunten(naam: String) -> Dictionary:
	var m: Dictionary = _bouw(naam)["merken"]
	var uit := {}
	for k: String in m:
		uit[k] = []
		for rot in 4:
			var w := (_px(m[k], rot) - Vector2(V)).round()
			uit[k].append([int(w.x), int(w.y)])
	return uit

func plaat(naam: String, rot: int) -> Art.Plaat:
	var kas := _bouw(naam)
	var diep := PackedFloat32Array(); diep.resize(B * H); diep.fill(-999.0)
	var kl := PackedColorArray(); kl.resize(B * H)
	var nor := PackedVector3Array(); nor.resize(B * H)
	var deel := PackedInt32Array(); deel.resize(B * H)
	var vak := PackedInt32Array(); vak.resize(B * H)
	var kijk := _terug(Vector3.ONE, rot)
	for w: Dictionary in _m:
		var o: Dictionary = w["o"]
		if o.has("voor") and rot in [1, 2]: continue
		var r: Vector3 = w["r"]
		var m: Vector3 = w["m"]
		var c := _px(m, rot)
		var g := maxf(r.x, maxf(r.y, r.z)) * Maat.MAAT
		var inv: Basis = w["i"]
		var dir := inv * kijk
		var da := dir / r
		var aa := da.dot(da)
		var verf: String = o.get("verf", "")
		var snij: String = o.get("snij", "")
		var dl := int(o.get("deel", 0))
		var as_: Vector3 = o.get("as", Vector3.ZERO)
		for y in range(maxi(1, floori(c.y - g * 2.46)), mini(H - 1, ceili(c.y + g * 2.46))):
			for x in range(maxi(1, floori(c.x - g * 2.84)), mini(B - 1, ceili(c.x + g * 2.84))):
				var u := (x + 0.5 - V.x) * 0.5
				var q0 := _terug(Vector3(u, (u - (y + 0.5 - V.y) + 1.0) * 0.5, 0.0) / Maat.MAAT, rot)
				var lo: Vector3 = inv * (q0 - m)
				var oa := lo / r
				var ab := da.dot(oa)
				var disc := ab * ab - aa * (oa.dot(oa) - 1.0)
				if disc < 0.0: continue
				var t := (-ab + sqrt(disc)) / aa
				var wq := q0 + kijk * t
				if wq.y < -0.05: continue
				var d := _heen(wq, rot).dot(Vector3.ONE)
				var i := y * B + x
				if d <= diep[i]: continue
				var lq := lo + dir * t
				if snij != "" and not call(snij, lq): continue
				diep[i] = d
				deel[i] = dl
				var no: Vector3 = (w["b"] as Basis) * (lq / (r * r))
				if as_ != Vector3.ZERO:            # een buis: zonder ribbels van de bollen waar hij uit bestaat
					var ver := no.dot(as_)
					_lang = float(o["lang"]) + ver * r.x * r.x
					if not o["eind"]: no -= as_ * ver
				if verf != "":
					var z: Array = call(verf, lq)
					kl[i] = z[0]
					vak[i] = z[1]
				else:
					kl[i] = w["k"]
					vak[i] = 0
				nor[i] = Vector3.ZERO if o.get("vlak", false) else _heen(no, rot).normalized()
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for y in range(1, H - 1):
		for x in range(1, B - 1):
			var i := y * B + x
			if diep[i] < -900.0: continue
			var k := kl[i]
			if vak[i] > 0 and (vak[i + 1] > 0 and vak[i + 1] != vak[i] or vak[i + B] > 0 and vak[i + B] != vak[i]): k = C["s3"]
			if nor[i] != Vector3.ZERO: k = _toon(k, nor[i])
			for b in [i + 1, i - 1, i + B]:       # een lijntje waar iets voor langs gaat
				if diep[b] - diep[i] > 3.2 and deel[b] != deel[i] and diep[b] > -900.0: k = kl[i] * Color(0.68, 0.64, 0.72); break
			k.a = 1.0
			img.set_pixel(x, y, k)
	_zonder_puntjes(img)
	if p.get("schild", 0) >= 3: _kopje(img, diep, rot, false)
	_omlijn(img)
	if p.get("schild", 0) >= 3: _kopje(img, diep, rot, true)
	_gezicht(img, kas["ogen"], rot)
	var vol := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vol), vol.position.x - V.x, vol.position.y - V.y)

## Een randje van een of twee pixels dat uitsteekt gaat weg: dan is de omtrek vloeiend.
func _zonder_puntjes(img: Image) -> void:
	for as_: Array in [[Vector2i(1, 0), Vector2i(0, 1)], [Vector2i(0, 1), Vector2i(1, 0)]]:
		for y in range(2, H - 2):
			for x in range(2, B - 2):
				var q := Vector2i(x, y)
				if not _vol(img, q) or _vol(img, q - as_[0]): continue
				var n := 1
				while n < 4 and _vol(img, q + as_[0] * n): n += 1
				if n > 3: continue
				for kant: int in [-1, 1]:
					var los := true
					for i in n: los = los and not _vol(img, q + as_[0] * i + as_[1] * kant)
					if los:
						for i in n: img.set_pixelv(q + as_[0] * i, Color(0, 0, 0, 0))
						break

static func _vol(img: Image, q: Vector2i) -> bool: return img.get_pixelv(q).a > 0.0

func _omlijn(img: Image) -> void:
	var bron := img.duplicate()
	for y in range(1, H - 1):
		for x in range(1, B - 1):
			if bron.get_pixel(x, y).a > 0.0: continue
			for o: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var k: Color = bron.get_pixel(x + o.x, y + o.y)
				if k.a == 0.0: continue
				img.set_pixel(x, y, Color(k.r * Art.P_OMLIJN, k.g * Art.P_OMLIJN, k.b * Art.P_OMLIJN))
				break

# ------------------------------------------------------------------ in pixels: ogen, bril en thee

const GLAS := [["..####..", ".#llll#.", "#llllll#", "#llllll#", "#llllll#", "#llllll#", ".#llll#.", "..####.."],
	["..###..", ".#lll#.", "#lllll#", "#lllll#", "#lllll#", "#lllll#", ".#lll#.", "..###.."]]

func _gezicht(img: Image, ogen_: Array, rot: int) -> void:
	if not rot in [0, 3] or int(p.get("schild", 3)) < 3: return
	var plek := []
	for q: Vector3 in ogen_:
		var w := _px(q, rot).floor()
		plek.append([int(w.x), int(w.y)])
	if p.has("schild"):                       # twee ogen in het donker
		for q in plek:
			var rijen: Array = ["ww", "wX", "ww"] if int(p["oog"]) != 1 else [".ww.", "w..w", "...."]
			for j in 3:
				for i in (rijen[j] as String).length():
					if rijen[j][i] == "w": _zet(img, q[0] - 1 + i, q[1] - 1 + j, LENS)
		return
	var glas: Color = LENS if not int(p["oog"]) in [1, 3] else LENS.lerp(C["b"], 0.75)      # oog dicht: je ziet het ooglid
	for kant in 2:
		var rij: Array = GLAS[1 - kant]
		var q: Array = plek[kant]
		for y in rij.size():
			for x in (rij[y] as String).length():
				if rij[y][x] == ".": continue
				_zet(img, q[0] - (rij[0] as String).length() / 2 + x, q[1] - 4 + y, BRIL if rij[y][x] == "#" else glas, true)
	Ogen.teken(img, "hond", p, C.merged({"b": glas}, true), plek, [], {4: [["wwww", "wXXw", "wXXw", "wwww"], ["www", "wXX", "wXX", "www"]]})
	if int(p["oog"]) == 4:                    # schrik: een rond mondje, geen lach
		var m := _px(_kop * Vector3(6.2, -1.4, 1.2), rot).floor()
		for q: Vector2i in [Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2)]: _zet(img, int(m.x) + q.x - 1, int(m.y) + q.y, MOND)
	for i in range(1, 12):                    # het bruggetje
		var w := Vector2(plek[1][0], plek[1][1]).lerp(Vector2(plek[0][0], plek[0][1]), i / 12.0).round()
		if absi(int(w.x) - plek[1][0]) >= 4 and absi(int(w.x) - plek[0][0]) >= 4: _zet(img, int(w.x), int(w.y) - 1, BRIL)

func _zet(img: Image, x: int, y: int, c: Color, los := false) -> void:
	if x > 0 and y > 0 and x < B - 1 and y < H - 1 and (los or img.get_pixel(x, y).a > 0.0): img.set_pixel(x, y, c)

const KOPJE := ["wwwwwwwww...", "wttttttWw...", "wwwwwwwWwww.", "wwbwwbwWW..w", "wbbbbbbWW..w", "wwbwwbwWwww.", ".wwwwwWW....", "..wwwWW....."]
const DAMP := [["...d..", "..d...", "..d..d", "...d.d", ".d..d.", "d..d..", ".d..d."], ["..d...", "...d..", "d..d..", ".dd...", ".d..d.", "..d..d", ".d..d."]]
const THEE := {"w": Color("#FFFDF6"), "W": Color("#D9D3E2"), "t": Color("#B9774A"), "b": Color("#6A9CCF"), "d": Color("#F1F1F4")}

## Het kopje in zijn pootje, met damp erboven.
func _kopje(img: Image, diep: PackedFloat32Array, rot: int, damp: bool) -> void:
	var o := _px(_hand, rot).round()
	var d := _heen(_hand, rot).dot(Vector3.ONE)
	var rijen: Array = DAMP[int(p["schild"]) - 3] if damp else KOPJE
	var hoek := Vector2i(-3, -14) if damp else Vector2i(-4, -6)
	for j in rijen.size():
		for i in (rijen[j] as String).length():
			if rijen[j][i] == ".": continue
			var x: int = int(o.x) + hoek.x + i
			var y: int = int(o.y) + hoek.y + j
			if x < 1 or y < 1 or x >= B - 1 or y >= H - 1 or diep[y * B + x] > d + 2.0: continue
			img.set_pixel(x, y, THEE[rijen[j][i]])
