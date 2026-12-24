# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schaap.gd"
## DOT, de zus van Wolle, boven op de berg: zelfde lijf, maar lichtgrijze wol, een donkergrijze kop en poten, en alles netjes. Ze staat breed. Op haar
## kop een paarse bontmuts, en daarin twee naalden, recht naast elkaar. Geen draad en geen bol: die liggen in de mand.
## Alleen bij doe("brei") heeft ze ze voor: ze breit paars met lila, voor de schoorsteen; de draad blijft rood. Zelfde houdingen als Wolle (ook brei1 en brei2).

const GRIJS := [Color("#EFEEF2"), Color("#DCDBE3"), Color("#C1BFCE"), Color("#A3A0B6")]
const KOP := [Color("#8E8C99"), Color("#777582"), Color("#63616F"), Color("#524F5E")]
const POOT := [Color("#716F7E"), Color("#615F6D"), Color("#524F5E"), Color("#444150")]
const HOEFJE := [Color("#565363"), Color("#484554"), Color("#3E3B49"), Color("#363340")]
const OORTJE := [Color("#777582"), Color("#676573"), Color("#575463"), Color("#494655")]
const MUTS := [Color("#9F8AC8"), Color("#846FB0"), Color("#6B5B93"), Color("#544873")]
const BONT_D := [Color("#A97648"), Color("#7A5B45"), Color("#6B4F3E"), Color("#5F473D")]
const BONT := [Color("#DDA55A"), Color("#D0964A"), Color("#A97648"), Color("#7A5B45")]
const DRAAD := Color("#C25156")
const KNOP := Color("#7FA3D8")
const EIGEN_DAS := [Color("#846FB0"), Color("#C4B1E3"), Color("#846FB0"), Color("#C4B1E3"), Color("#846FB0"), Color("#C4B1E3")]

func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#7F7D8A"), "d": Color("#676573"), "e": Color("#DDA3AC"), "l": Color("#9C9AA8"), "h": Color("#484554"),
		"w": Color("#E6E5EB"), "g": MUTS[1], "s": KNOP}
	g["plek"] = "sneeuwtop"
	return g

func krul(x: float, y: float, z: float, r: float, o := {}) -> void:
	var rij: Array = o.get("rij", WOL)
	super(x, y, z, r, o.merged({"rij": {WOL: GRIJS, SNOET: KOP, BEEN: POOT, HOEF: HOEFJE, OOR: OORTJE}.get(rij, rij)}, true))

## Breed: elke poot een eindje naar buiten, en recht eronder.
func _poten(brei: int) -> void:
	if brei:
		super(brei)
		return
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var x: float = [3.6, 15.4][i / 2] + int(duw[i]) * 2
		if i == 3 and p.get("poot", 0) and not p.get("steiger", 0):
			_arm(int(p["poot"]))
			continue
		var y := 1.0 if int(duw[i]) > 0 or p.get("zweef", 0) and i in [0, 3] else 0.0
		var z: float = [4.2, 10.8][i % 2]
		for h in 5: krul(x + 1, y + 2.6 + h * 1.5, z, 1.5, {"groep": "poot", "rij": BEEN})
		krul(x + 1.2, y + 0.9, z, 1.8, {"groep": "poot", "rij": HOEF})

## De kop van Wolle met minder kuif, en daar de muts overheen.
func _kop() -> void:
	super()
	var x := 22.4 + hx
	var y := 17.0 + hy
	if p.get("poot", 0) == 1: y += 1.6
	if p.get("brei", 0):
		x -= 2.0
		y -= 3.0
	krullen = krullen.filter(func(k: Dictionary) -> bool: return k["groep"] != "kop")
	for q in [[-4.0, 1.6, 0.0, 3.6], [-3.0, 2.2, -2.8, 2.6], [-3.0, 2.2, 2.8, 2.6]]: krul(x + q[0], y + q[1], 7.5 + q[2], q[3], {"groep": "kop"})
	var c := Vector3(x - 1.3, y + 5.6, 7.5)
	krul(c.x, c.y + 1.3, c.z, 4.6, {"groep": "muts", "rij": MUTS, "hoog": 0.95})
	krul(c.x - 0.3, c.y + 3.4, c.z, 4.1, {"groep": "muts", "rij": MUTS, "hoog": 0.95})
	for i in 16:                                      # het bont: een lage ring, en vooraan een hoge klep
		var a := TAU * i / 16.0
		var voor := cos(a) > 0.2
		krul(c.x + cos(a) * 4.2, c.y - 0.9 + (0.6 if voor else 0.0), c.z + sin(a) * 4.5, 1.45, {"groep": "bont", "rij": BONT, "hoog": 1.5 if voor else 1.0})
		if voor: krul(c.x + cos(a) * 4.3, c.y + 1.9, c.z + sin(a) * 4.6, 1.2, {"groep": "bontrand", "rij": BONT_D})
	for s: float in [-1.0, 1.0]:                      # de flappen, achter zijn oren langs
		for h in 5: krul(c.x + 1.2 - h * 0.1, c.y - 2.2 - h * 1.6, c.z + s * (5.2 + h * 0.35), [1.8, 2.2, 2.4, 2.3, 1.8][h], {"groep": "flap%d" % int(s), "rij": BONT})
		krul(c.x + 0.8, c.y - 10.4, c.z + s * 6.9, 0.7, {"groep": "kwast%d" % int(s), "rij": MUTS})
		krul(c.x + 0.8, c.y - 11.8, c.z + s * 7.0, 1.15, {"groep": "kwast%d" % int(s), "rij": MUTS, "hoog": 1.2})
	for q in v: if q.get("merk", []) == ["pen"]: v.erase(q); break
	v.append({"x": roundi(c.x), "y": roundi(c.y + 1.4), "z": 11, "k": C["w"], "merk": ["pen"]})

func ankers() -> Dictionary:
	var a := super()
	a["kop"] = [21 + hx, 27 + hy, 4.4, 5.0]
	a["hoed"] = 27 + hy
	return a

func _das(lang: int) -> Array:
	return super(lang).map(func(q: Dictionary) -> Dictionary: return q.merged({"k": EIGEN_DAS[DAS.find(q["k"])]}, true) if DAS.find(q["k"]) != 1 else q.merged({"k": EIGEN_DAS[1]}, true))

func plaat(naam: String, rot: int) -> Art.Plaat:
	var m := _bouw(naam)
	p = houding(naam)
	hx = int(p["hx"])
	hy = int(p["hy"])
	var brei := int(p.get("brei", 0))
	var lijst := krullen.map(func(k: Dictionary) -> Dictionary: return {"c": m["merken"][k["m"]] + k["rest"], "r": k["r"], "groep": k["groep"],
		"rij": OORTJE if rot in [1, 2] and k["rij"] == ROZE else k["rij"]})
	var bal := _bal()
	if brei: lijst.append(bal)
	var bak := Doek3.new(rot, Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y)))
	if brei: bak.voxels(_das(brei))
	bak.bollen(lijst)
	bak.lijn_om()
	if brei: bak.draad_diep([bal["c"] + Vector3(0, 1.6, 0), Vector3(5, 3.4, 13.4), Vector3(13, 5.2, 11.6), m["merken"]["handen"]], DRAAD)
	if rot in [0, 3]: _gezicht(bak, m["merken"])
	if not brei: _naalden(bak, bak.punt(m["merken"]["pen"]), 1 if rot in [0, 2] else -1)
	elif rot in [0, 3]:
		var h := bak.punt(m["merken"]["handen"])
		var t := 2 if p.get("tik", 0) else 0
		bak.pen(h + Vector2i(1, -3 - t), h + Vector2i(11, 4 - t), KNOP)
		bak.pen(h + Vector2i(-1, -5 + t), h + Vector2i(-11, 2 + t), KNOP)
	return bak.plaat()

## Twee gelijke naalden, netjes naast elkaar in de omslag.
func _naalden(bak: Doek3, k: Vector2i, s: int) -> void:
	for i in 2: bak.pen(k + Vector2i(s * (0 - i * 5), 2 + i), k + Vector2i(s * (-5 - i * 5), -12 + i), KNOP)
