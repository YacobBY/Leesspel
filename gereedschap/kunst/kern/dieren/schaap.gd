# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## WOLLE, HET SCHAAP: een wolk van wol op dunne pootjes, een donker snoetje, twee breipennen in haar krullen en een bol wol aan een draad.
## De wol is niet van voxels: elke krul is een bol (`krul()`), die in `plaat()` per pixel wordt getekend, met licht van rechtsboven. Zo blijft ze
## rond, ook als ze zit, ligt of springt. Kop, oren en poten zijn gewone voxels; een gezamenlijke diepte zorgt dat alles goed voor elkaar staat.
## Grapje: doe("brei") = breiA en breiB, ze breit een das die veel te lang is. Vooraf kan brei1 (een klein lapje) en brei2 (al een das).

const WOL := [Color("#FFFEFA"), Color("#F8EFE8"), Color("#E3D6E0"), Color("#C9B9D0")]
const SNOET := [Color("#AD949C"), Color("#96808A"), Color("#7F6A77"), Color("#6A5766")]
const BEEN := [Color("#8D7681"), Color("#7D6772"), Color("#68535F"), Color("#594651")]
const HOEF := [Color("#675460"), Color("#574651"), Color("#4A3B46"), Color("#41333D")]
const OOR := [Color("#8D7681"), Color("#7A636F"), Color("#6A5561"), Color("#5B4853")]
const ROZE := [Color("#ECB8BA"), Color("#E0A7AB"), Color("#CF949C"), Color("#BE858F")]
const GAREN := [Color("#F39A86"), Color("#E4776A"), Color("#CB5F60"), Color("#A94D57")]
const DAS := [Color("#E4776A"), Color("#FFF3DC"), Color("#F4C75E"), Color("#FFF3DC"), Color("#6DBBA6"), Color("#FFF3DC")]
const PEN := [Color("#F6DDA6"), Color("#D9A86A"), Color("#8E6748")]
const LICHT := Vector3(0.46, 0.86, -0.22)
const OOGWIT := Color("#FFFDF6")
const PUPIL := Color("#3A2B33")

var krullen: Array = []                       ## [{m merk of "", c midden (nieuwe maat), r straal, rij tinten, romp merk of ""}]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#9A828C"), "d": Color("#7A636F"), "e": Color("#E0A7AB"), "l": Color("#B39CA4"), "h": Color("#574651"),
			"w": Color("#FAF3EC"), "g": Color("#E4776A"), "s": Color("#6DBBA6")},
		"loop": [1.15, 0.34, 2.2],
		"plek": "zolder",
		"eigen": {
			"breiA": {"brei": 3, "oog": -1, "oor": "rust", "staart": "l"}, "breiB": {"brei": 3, "tik": 1, "oog": -1, "oor": "vooruit", "staart": "r", "hy": 1},
			"brei1": {"brei": 1, "oog": -1}, "brei2": {"brei": 2, "oog": -1, "tik": 1}},
	}

# ------------------------------------------------------------------ het lijf

## Een krul: midden en straal op het raster van de hond. Het midden is een voxel, dus het zakt en springt mee met het lijf.
func krul(x: float, y: float, z: float, r: float, o := {}) -> void:
	var naam := "k%d" % krullen.size()
	v.append({"x": roundi(x), "y": roundi(y), "z": roundi(z), "k": C["w"], "merk": [naam]})
	krullen.append({"m": naam, "rest": Vector3(x - roundi(x), y - roundi(y), z - roundi(z)) * Maat.MAAT, "r": Vector3(r * o.get("lang", 1.0), r * o.get("hoog", 1.0), r) * Maat.MAAT,
		"rij": o.get("rij", WOL), "groep": o.get("groep", "lijf")})

func model() -> void:
	krullen = []
	var brei := int(p.get("brei", 0))
	var zak := 5.6 if brei else 0.0
	_poten(brei)
	# de romp: een dikke bol, met niet te veel krullen eromheen, allemaal goed te zien
	var a := 12.8 - zak
	krul(10, a, 7.5, 6.2)
	krul(6.8, a - 0.4, 7.5, 5.2)
	krul(13.4, a - 0.2, 7.5, 5.4)
	for q in [[2.8, -0.4, 7.5, 3.9], [4.8, -1.6, 12.0, 3.8], [10.2, -2.6, 12.8, 3.9], [15.6, -2.0, 11.4, 3.8], [4.8, -1.6, 3.0, 3.8], [10.2, -2.6, 2.2, 3.9],
			[15.6, -2.0, 3.6, 3.8], [6.6, 2.8, 12.0, 3.5], [12.6, 2.6, 12.0, 3.6], [6.6, 2.8, 3.0, 3.5], [12.6, 2.6, 3.0, 3.6],
			[4.2, 4.4, 7.5, 3.9], [9.6, 6.0, 9.0, 3.8], [9.4, 5.8, 5.4, 3.7], [14.6, 5.2, 7.5, 3.8], [18.0, 0.6, 7.5, 3.8]]:
		krul(q[0], a + q[1], q[2], q[3])
	# het staartje
	var tz: float = {"l": -1.6, "r": 1.6}.get(p["staart"], 0.0)
	krul(1.0, a + (-1.6 if p["staart"] == "laag" else 1.4), 7.5 + tz, 2.2, {"groep": "staart"})
	_kop()
	v.append({"x": 8, "y": roundi(a + 8), "z": 7, "k": C["w"], "merk": ["rug"]})
	v.append({"x": 3, "y": roundi(a + 4), "z": 10, "k": C["w"], "merk": ["draad"]})

func _poten(brei: int) -> void:
	if brei:
		for z in [4, 10]:                                 # ze zit op haar billen, de achterpoten vooruit
			var buiten := 2.6 if z == 4 else 12.4
			rijtje(Vector3(12, 1.4, buiten), Vector3(18, 1.4, buiten), 1.5, 1.5, BEEN, "arm")
			rijtje(Vector3(18.6, 1.6, buiten), Vector3(18.8, 2.4, buiten), 1.8, 1.7, HOEF, "arm")
			var op := 1.0 if (z == 4) == (p.get("tik", 0) == 1) else 0.0      # de voorpoten met de pennen
			var hand := Vector3(23.4, 4.8 + op, 4.4 if z == 4 else 10.6)
			rijtje(Vector3(17.0, 5.4, 3.0 if z == 4 else 12.4), hand, 1.4, 1.4, BEEN, "arm")
			rijtje(hand, hand + Vector3(0.8, 0.5, 0), 1.7, 1.7, HOEF, "arm")
		return
	var duw := Gasten.duwen(int(p["stap"]))
	var zs := [4, 9]
	for i in 4:
		var x: int = [5, 14][i / 2] + int(duw[i]) * 2
		if i == 3 and p.get("poot", 0) and not p.get("steiger", 0):      # bij het juichen springt ze met alle vier
			_arm(int(p["poot"]))
			continue
		var y := 1 if int(duw[i]) > 0 or p.get("zweef", 0) and i in [0, 3] else 0
		var z: float = zs[i % 2] + 1.0
		for h in 5: krul(x + 1, y + 2.6 + h * 1.5, z, 1.45, {"groep": "poot", "rij": BEEN})
		krul(x + 1.2, y + 0.9, z, 1.75, {"groep": "poot", "rij": HOEF})

## Een rij kleine bollen van a naar b: een gladde poot of een oor.
func rijtje(a: Vector3, b: Vector3, ra: float, rb: float, rij: Array, groep: String) -> void:
	var n := maxi(2, ceili((b - a).length() / 0.9))
	for i in n + 1:
		var q := a.lerp(b, float(i) / n)
		krul(q.x, q.y, q.z, lerpf(ra, rb, float(i) / n), {"groep": groep, "rij": rij})

## De voorpoot die je ziet: 1 wijst, 2 en 3 zwaait. Niet hoger dan haar wang: dan ligt hij als een riem over haar wol.
func _arm(hoe: int) -> void:
	var s := Vector3(14.5, 7.6, 12.5)
	var e: Vector3 = {1: Vector3(20.6, 7.4, 14.6), 2: Vector3(18.6, 9.0, 16.0)}.get(hoe, Vector3(18.6, 8.0, 16.0))
	var h: Vector3 = {1: Vector3(28.0, 12.0, 13.4), 2: Vector3(20.0, 16.0, 18.6)}.get(hoe, Vector3(22.4, 13.4, 18.4))
	rijtje(s, e, 1.5, 1.45, BEEN, "arm")
	rijtje(e, h, 1.45, 1.4, BEEN, "arm")
	rijtje(e.lerp(h, 0.86), h, 1.75, 1.75, HOEF, "arm")

func _kop() -> void:
	var x := 22.4 + hx
	var y := 17.0 + hy
	if p.get("poot", 0) == 1: y += 1.6
	if p.get("brei", 0):
		x -= 2.0
		y -= 3.0
	ell(x, y, 7.5, 4.2, 4.8, 4.6, C["b"], {"e": 2.2})
	ell(x + 2.4, y - 2.6, 7.5, 2.8, 2.6, 3.2, C["b"], {"e": 2.2})
	krul(x, y, 7.5, 5.5, {"groep": "snoet", "rij": SNOET, "hoog": 1.0, "lang": 0.94})
	krul(x + 2.4, y - 2.9, 7.5, 4.1, {"groep": "snoet", "rij": SNOET, "hoog": 0.86, "lang": 0.92})
	# de oren staan opzij en hangen een beetje
	for kant: float in [-1.0, 1.0]:
		var op: Array = {"perk": [0.45, 1.0, 1.4], "hang": [-1.1, 0.7, -1.4], "vooruit": [0.1, 1.0, 0.4]}.get(p["oor"], [-0.25, 1.0, 0.0])
		var langs := Vector3(-0.1, op[0], kant * op[1]).normalized()
		var m := Vector3(x - 1.8, y + 1.8 + op[2] * 0.6, 7.5 + kant * 4.0)
		rijtje(m, m + langs * 3.0, 1.2, 2.1, OOR, "oor%d" % int(kant))
		rijtje(m + langs * 3.0, m + langs * 5.4, 2.1, 1.3, OOR, "oor%d" % int(kant))
		rijtje(m + langs * 2.4 + Vector3(1.25, -0.1, 0), m + langs * 4.4 + Vector3(1.0, -0.1, 0), 1.3, 1.0, ROZE, "oor%d" % int(kant))
	# de krullen op haar kop
	for q in [[-3.4, 3.2, 0.0, 3.8], [-1.2, 5.0, -2.8, 2.8], [-1.2, 5.0, 2.8, 2.8], [1.0, 5.6, 0.0, 2.9], [-2.6, 6.8, 0.0, 3.0]]:
		krul(x + q[0], y + q[1], 7.5 + q[2], q[3], {"groep": "kop"})
	v.append({"x": roundi(x - 2.4), "y": roundi(y + 8.0), "z": 7, "k": C["w"], "merk": ["pen"]})
	var yi := int(y)
	ogen(yi + 1, 4, 11)
	merk("oog0", 5, yi + 1)
	merk("oog1", 11, yi + 1)
	merk("neus", 7, yi - 2)
	merk("bek", 7, yi - 4)
	if p.get("brei", 0): v.append({"x": 25, "y": 6, "z": 7, "k": C["h"], "merk": ["handen"]})

func ankers() -> Dictionary:
	return {"kop": [22 + hx, 23 + hy, 4.4, 5.0], "hals": [15, 11, 20 + hx, 14 + hy, 3.2, 4.0, 0.45, 1.1], "hoed": 22 + hy}

# ------------------------------------------------------------------ de plaat: voxels en krullen samen, met diepte

func plaat(naam: String, rot: int) -> Art.Plaat:
	var m := _bouw(naam)
	p = houding(naam)
	hx = int(p["hx"])
	hy = int(p["hy"])
	var lijst := krullen.map(func(k: Dictionary) -> Dictionary: return {"c": m["merken"][k["m"]] + k["rest"], "r": k["r"], "groep": k["groep"],
		"rij": OOR if rot in [1, 2] and k["rij"] == ROZE else k["rij"]})
	var bal := _bal()
	lijst.append(bal)
	var bak := Doek3.new(rot, Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y)))
	var brei := int(p.get("brei", 0))
	if brei: bak.voxels(_das(brei))
	bak.bollen(lijst)
	bak.lijn_om()
	# draad, gezicht en breipennen in losse pixels
	var pen := bak.punt(m["merken"]["pen"])
	var over := bak.punt(m["merken"]["draad"])
	var bol := bak.punt(bal["c"] + Vector3(0, 1.6, 0))
	if not brei: bak.draad([bak.punt(m["merken"]["rug"]) + Vector2i(0, 4), over, bol], GAREN[2])
	else: bak.draad_diep([bal["c"] + Vector3(0, 1.6, 0), Vector3(5, 3.4, 13.4), Vector3(13, 5.2, 11.6), m["merken"]["handen"]], GAREN[2])
	if rot in [0, 3]: _gezicht(bak, m["merken"])
	if not brei: _pennen(bak, pen)
	elif rot in [0, 3]:
		var h := bak.punt(m["merken"]["handen"])
		var t := 2 if p.get("tik", 0) else 0
		bak.pen(h + Vector2i(1, -3 - t), h + Vector2i(11, 4 - t), GAREN[1])
		bak.pen(h + Vector2i(-1, -5 + t), h + Vector2i(-11, 2 + t), Color("#6DBBA6"))
	return bak.plaat()

func _bal() -> Dictionary:
	var stap := int(p["stap"])
	var x := -3.6 + (0.8 if stap == 1 else (-0.4 if stap == 2 else 0.0))
	return {"c": Maat.punt(Vector3(x, 2.9, 12.0)), "r": Vector3.ONE * 2.3, "rij": GAREN, "groep": "bal", "rol": [0.0, 1.2, 2.4][stap] + (0.6 if p.get("zweef", 0) else 0.0)}

## De das: van de pennen naar de vloer, en dan langs het schaap naar achteren. `lang` 1 = een lapje, 2 = tot naast haar, 3 = veel te lang.
func _das(lang: int) -> Array:
	var weg := [Vector3(19.0, 4.0, 5.6), Vector3(19.4, 2.4, 5.6), Vector3(19.8, 0.8, 5.8), Vector3(20.6, 0.0, 7.6), Vector3(19.6, 0.0, 11.8), Vector3(15.0, 0.0, 14.6),
		Vector3(8.6, 0.0, 14.8), Vector3(3.4, 0.0, 16.6), Vector3(-2.0, 0.0, 16.2), Vector3(-5.6, 0.0, 13.0), Vector3(-6.4, 0.0, 8.6)]
	weg = weg.slice(0, [0, 3, 6, 11][lang])
	var uit := {}
	var s := 0.0
	for i in weg.size() - 1:
		var stuk: float = (weg[i + 1] - weg[i]).length()
		var n := ceili(stuk * 3.0)
		for j in n:
			var t := float(j) / n
			var q: Vector3 = weg[i].cubic_interpolate(weg[i + 1], weg[maxi(0, i - 1)], weg[mini(weg.size() - 1, i + 2)], t)
			var r: Vector3 = weg[i + 1] - weg[i]
			var dwars := Vector3(-r.z, 0, r.x).normalized() if absf(r.y) < 1.5 else Vector3(0, 0, 1)
			var bult := 1.0 if q.y < 0.5 and sin((s + stuk * t) * 0.9 + (PI if p.get("tik", 0) else 0.0)) > 0.75 else 0.0
			for k in range(-4, 5):
				var w := q + dwars * (k * 0.4)
				uit[Vector3i(roundi(w.x), maxi(0, roundi(w.y + bult)), roundi(w.z))] = DAS[int((s + stuk * t) / 2.0) % DAS.size()]
		s += stuk
	var l: Array = []
	for c: Vector3i in uit: l.append({"x": c.x, "y": c.y, "z": c.z, "k": uit[c]})
	return l

func _gezicht(bak: Doek3, merken: Dictionary) -> void:
	var o: int = p["oog"]
	var kl := {"X": PUPIL, "w": OOGWIT, "o": OOGWIT, "b": C["b"], "d": (C["b"] as Color).darkened(0.12), "l": PUPIL.lerp(C["b"], 0.18), "N": C["e"], "n": (C["e"] as Color).lightened(0.35), "M": MOND.darkened(0.15), "T": TONG}
	var dicht: Array = {
		-1: ["bbbbb", ".XXX.", "XXooX", "XXXXX", "wXXXw", ".www."], 1: [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], 2: ["ddddd", "ddddd", "XXooX", "XXXXX", "wXXXw", ".www."],
		3: [".....", ".....", "X...X", "XX.XX", ".XXX.", "....."], 4: [".www.", "wwwww", "wwXww", "wwXww", "wwwww", ".www."]}.get(o, [".XXX.", "XXooX", "XXooX", "XXXXX", "wXXXw", ".www."])
	var ver: Array = {
		-1: ["bbbb", ".XX.", "XXoX", "XXXX", "wXXw", ".ww."], 1: ["....", ".XX.", "XXXX", "X..X", "....", "...."], 2: ["dddd", "dddd", "XXoX", "XXXX", "wXXw", ".ww."],
		3: ["....", "....", "X..X", "XXXX", ".XX.", "...."], 4: [".ww.", "wwww", "wXww", "wXww", "wwww", ".ww."]}.get(o, [".XX.", "XXoX", "XXoX", "XXXX", "wXXw", ".ww."])
	bak.stempel(bak.punt(merken["oog0"]), ver, kl)
	bak.stempel(bak.punt(merken["oog1"]), dicht, kl)
	bak.stempel(bak.punt(merken["neus"]), ["nNNN", ".NN."], kl)
	var bek := bak.punt(merken["bek"])
	match int(p["mond"]):
		1: bak.stempel(bek, ["lMMl", ".TT."], kl)
		2: bak.stempel(bek, [".ll.", "l..l"], kl)
		3: bak.stempel(bek, [".MM.", "MMMM", "MTTM", ".TT."], kl)
		_: bak.stempel(bek, ["l..l", ".ll."], kl)

func _pennen(bak: Doek3, k: Vector2i) -> void:
	bak.pen(k + Vector2i(-5, 6), k + Vector2i(8, -11), GAREN[1])
	bak.pen(k + Vector2i(6, 6), k + Vector2i(-10, -7), Color("#6DBBA6"))

# ------------------------------------------------------------------ het doek

class Doek3:
	const B := 200
	const H := 180
	const OX := 100
	const OY := 110
	var rot := 0
	var voet := Vector3.ZERO
	var spiegel := 0.0
	var kl := PackedInt32Array()
	var soort := PackedByteArray()
	var diep := PackedFloat32Array()
	var img: Image

	func _init(rot_: int, voet_: Vector3) -> void:
		rot = rot_
		voet = voet_
		spiegel = roundf(2.0 * voet.z)
		kl.resize(B * H)
		kl.fill(-1)
		soort.resize(B * H)
		diep.resize(B * H)
		diep.fill(-1e9)

	## Punt op de nieuwe maat (midden van een voxel) naar de gedraaide wereld.
	func draai(w: Vector3) -> Vector3:
		if rot >= 2: w.z = spiegel - w.z
		for _i in rot: w = Vector3(w.z, w.y, -w.x)
		return w

	func punt(w: Vector3) -> Vector2i:
		w = draai(w)
		return Vector2i(roundi((w.x - w.z) * 2.0) + OX, roundi(w.x + w.z - w.y * 2.0) + OY)

	func _zet(x: int, y: int, c: int, s: int, d: float) -> void:
		var i := y * B + x
		if d < diep[i]: return
		kl[i] = c
		soort[i] = s
		diep[i] = d

	func voxels(v: Array) -> void:
		var l: Array = []
		var vol := {}
		for q in v:
			var w := draai(Vector3(q["x"], q["y"], q["z"]))
			var c := Vector3i(roundi(w.x), roundi(w.y), roundi(w.z))
			l.append([c.x + c.y + c.z, c, Art.rgb(q["k"])])
			vol[c] = true
		l.sort_custom(func(a, b): return a[0] < b[0])
		for e in l:
			var c: Vector3i = e[1]
			var d := float(e[0]) + 2.0
			var x: int = (c.x - c.z) * 2 + OX
			var y: int = c.x + c.z - (c.y + 1) * 2 + OY
			if not vol.has(c + Vector3i(0, 1, 0)):
				var k := Art._licht(e[2], Art.P_TOP)
				for i in [-1, 0]: _zet(x + i, y, k, 1, d)
				for i in [-2, -1, 0, 1]: _zet(x + i, y + 1, k, 1, d)
			for j in 2:
				if not vol.has(c + Vector3i(1, 0, 0)):
					for i in 2: _zet(x + i, y + 2 + j, Art._donker(e[2], Art.P_RECHTS), 2, d)
				if not vol.has(c + Vector3i(0, 0, 1)):
					for i in 2: _zet(x + i - 2, y + 2 + j, Art._donker(e[2], Art.P_LINKS), 2, d)

	func bollen(lijst: Array) -> void:
		# het midden van elke groep: het grote licht over de hele wolk
		var som := {}
		var l := LICHT.normalized()
		var bol: Array = []
		for q in lijst:
			var c: Vector3 = draai(q["c"]) + Vector3(0.5, 0.5, 0.5)
			bol.append([c, q["r"], q])
			var s: Array = som.get(q["groep"], [Vector3.ZERO, 0])
			som[q["groep"]] = [s[0] + c, s[1] + 1]
		for q in bol:
			var c: Vector3 = q[0]
			var r: Vector3 = q[1]
			var g: Array = som[q[2]["groep"]]
			var hart: Vector3 = g[0] / g[1]
			var rij: Array = q[2]["rij"].map(func(k): return Art.rgb(k))
			var garen: bool = q[2]["groep"] == "bal"
			var mx := (c.x - c.z) * 2.0
			var my := c.x + c.z - 2.0 * c.y
			var rx := maxf(r.x, r.z) * 2.83
			var ry := sqrt(r.x * r.x + r.z * r.z + 4.0 * r.y * r.y)
			var inv := Vector3(1.0 / r.x, 1.0 / r.y, 1.0 / r.z)
			var qa := inv.dot(inv)
			for py in range(floori(my - ry), ceili(my + ry) + 1):
				for px in range(floori(mx - rx), ceili(mx + rx) + 1):
					var a := px + 0.5
					var b := py + 0.5
					var o := (Vector3((b + a * 0.5) * 0.5, 0.0, (b - a * 0.5) * 0.5) - c) * inv
					var hb := o.dot(inv)
					var dis := hb * hb - qa * (o.length_squared() - 1.0)
					if dis < 0.0: continue
					var t := (-hb + sqrt(dis)) / qa
					var w := Vector3((b + a * 0.5) * 0.5 + t, t, (b - a * 0.5) * 0.5 + t)
					if w.y < 0.0:                         # onder de vloer: daar is ze plat
						continue
					var n := ((w - c) * inv * inv).normalized()
					if q[2]["groep"] == "poot": n = Vector3(n.x, 0.15, n.z).normalized()
					var lum := n.dot(l)
					var toon := 0
					if garen:
						toon = 0 if lum > 0.86 else (1 if lum > 0.3 else 2)
						var as_ := Vector3(0.55, 0.5, -0.67) if n.y + n.x * 0.5 > 0.45 else Vector3(-0.3, 0.75, 0.6)
						if fposmod(n.dot(as_.normalized()) * 4.2 + float(q[2]["rol"]), 1.0) < 0.3: toon += 1
					elif q[2]["groep"] == "poot": toon = 0 if lum > 0.55 else (1 if lum > 0.2 else (2 if lum > -0.2 else 3))
					else:
						lum = lum * 0.62 + (w - hart).normalized().dot(l) * 0.46
						toon = 0 if lum > 0.66 else (1 if lum > 0.2 else (2 if lum > -0.32 else 3))
					_zet(px + OX, py + OY, rij[toon], 0, w.x + w.y + w.z)

	## De lichtrandjes van de voxels en de omlijning van een pixel, zoals in art.gd.
	func lijn_om() -> void:
		for y in range(1, H - 1):                      # losse puntjes weg: rond blijft rond
			for x in range(1, B - 1):
				var i := y * B + x
				if kl[i] >= 0 and int(kl[i + 1] >= 0) + int(kl[i - 1] >= 0) + int(kl[i + B] >= 0) + int(kl[i - B] >= 0) < 2: kl[i] = -1
		img = Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
		for y in range(1, H - 1):
			for x in range(1, B - 1):
				var i := y * B + x
				var c := kl[i]
				if c >= 0:
					if soort[i] == 1 and soort[i + B] == 2 and kl[i + B] >= 0: c = Art._licht(c, Art.P_RAND)
				else:
					var b := -1
					for j in [i + B, i - B, i + 1, i - 1]:
						if kl[j] >= 0:
							b = kl[j]
							break
					if b < 0: continue
					c = Art._donker(b, Art.P_OMLIJN)
				img.set_pixel(x, y, Color8(c >> 16 & 255, c >> 8 & 255, c & 255))

	func px(x: int, y: int, c: Color) -> void:
		if x >= 0 and y >= 0 and x < B and y < H: img.set_pixel(x, y, c)

	func stempel(o: Vector2i, rijen: Array, kleur: Dictionary) -> void:
		for j in rijen.size():
			var b := (rijen[j] as String).length()
			for i in b:
				if rijen[j][i] == ".": continue
				var u := i - b / 2
				var q := Vector2i(o.x + (-u - 1 if rot == 3 else u), o.y + j - rijen.size() / 2)
				if img.get_pixelv(q).a > 0.0 and img.get_pixel(q.x + 1, q.y).a > 0.0 and img.get_pixel(q.x - 1, q.y).a > 0.0: img.set_pixelv(q, kleur[rijen[j][i]])

	## Een losse draad langs een paar punten, met zachte bochten.
	func draad(punten: Array, c: Color) -> void:
		var a := Vector2(punten[0])
		var b := Vector2(punten[1])
		var e := Vector2(punten[2])
		var stuur := b * 2.0 - (a + e) * 0.5
		var vorig := Vector2i(-1, -1)
		for i in 121:
			var t := i / 120.0
			var q := Vector2i((a * (1 - t) * (1 - t) + stuur * 2.0 * t * (1 - t) + e * t * t).round())
			if q != vorig: px(q.x, q.y, c)
			vorig = q

	## Een draad door de ruimte: wat achter het lijf langs loopt zie je niet.
	func draad_diep(l: Array, c: Color) -> void:
		for i in l.size() - 1:
			for j in 40:
				var w: Vector3 = (l[i] as Vector3).cubic_interpolate(l[i + 1], l[maxi(0, i - 1)], l[mini(l.size() - 1, i + 2)], j / 40.0)
				var q := punt(w)
				w = draai(w)
				if w.x + w.y + w.z + (4.5 if rot in [0, 3] else 0.5) >= diep[q.y * B + q.x]: px(q.x, q.y, c)

	## Een breipen: licht hout met een donkere kant en een rond knopje bovenaan.
	func pen(a: Vector2i, b: Vector2i, knop: Color) -> void:
		var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
		for laag in 2:
			for i in n + 1:
				var q := Vector2i(Vector2(a).lerp(Vector2(b), float(i) / n).round())
				if laag == 0:
					for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						if i > 2: px(q.x + d.x, q.y + d.y, PEN[2])
				else: px(q.x, q.y, PEN[0])
		for y in range(-2, 3):
			for x in range(-2, 3):
				if absi(x) + absi(y) < 4: px(b.x + x, b.y + y, knop.darkened(0.42) if absi(x) == 2 or absi(y) == 2 else (knop.lightened(0.35) if x == 1 and y == -1 else knop))

	func plaat() -> Art.Plaat:
		var r := img.get_used_rect()
		var w := draai(voet)
		return Art.Plaat.new(img.get_region(r), r.position.x - OX - roundi((w.x - w.z) * 2.0), r.position.y - OY - roundi(w.x + w.z))
