# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/leven.gd"
## Los beeld van aflevering 2, zonder naam in de tekst: het kuiken met de rugzak, de klusser (de mol met een plaksnor) en Rem in het raam van
## de loc. Voor een plek: `const Fig := preload("res://kern/figuren2.gd")` en in tabel() `.merged(Fig.tabel())`; elk model neemt {"beeld": k}.
##   rem        0 kijkt, 1 en 2 wuift. Ligt op dezelfde x, z, y en d als `loco` van het station: dan valt hij over het raam
##   kuiken     0 zit, 1 kijkt op, 2 houdt een kaart op zijn kop; {"r": 3} kijkt naar links, {"maat": 0.8}
##   klusser    0 zit en luistert (voetpunt = de top van de paal), 1 schrikt en zijn snor laat los, 2 zakt weg (voetpunt = het gat in de grond)
##   plaksnor   de snor op de grond
const Teken2 := preload("res://kern/teken.gd")
const SNOR := Color("#4A4048")
const SNOR_L := Color("#6B5F69")

static func tabel() -> Dictionary: return {"rem": rem, "kuiken": kuiken_p, "klusser": klusser_p, "plaksnor": plaksnor}

static func _maak(n: String, h: String, r: int, maat := 1.0) -> Art.Plaat:
	var ik = load("res://kern/figuren2.gd").new()
	ik.naam = n
	ik.groot = maat
	return ik.plaat(h, r)

static func kuiken_p(p := {}) -> Art.Plaat: return _maak("kuikentje", ["zit", "kijk", "kaart"][int(p.get("beeld", 0))], int(p.get("r", 0)), float(p.get("maat", 1.0)))
static func klusser_p(p := {}) -> Art.Plaat: return _maak("klusser", ["luister", "schrik", "weg"][int(p.get("beeld", 0))], int(p.get("r", 0)), float(p.get("maat", 1.0)))

static func plaksnor(_p := {}) -> Art.Plaat:
	return Teken2.vel(["..ss.....ss..", ".sSSSs.sSSSs.", "sSSSSSsSSSSSs", "SSSSSSSSSSSSS", "SS.SSSSSSS.SS", ".S...SSS...S."], {"S": SNOR, "s": SNOR_L}, -6, -4)

## Rem achter het raam, zoals `_samen` in plekken/station/modellen.gd de das neerlegt; nu met een pluk watten in elk oor.
static func rem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var B: Array = Palet.BLAUW
	var kl := {"b": B[3], "B": B[5], "c": B[2], "y": Palet.GEEL[2], "w": Palet.WITHOUT[0], "W": Palet.WITHOUT[2], "d": Color("#565064"), "n": Color("#3F343C"), "s": Palet.STEEN[4], "o": Color("#FFFFFF")}
	var das := ["....ccccccc....", "..cbbbbybbbbb..", "..yyyyyyyyyyy..", ".BBBBBBBBBBBBB.", "osddwwwwwwwddso", "oosdddwwwdddsoo", "oosdnowwwdnosoo", ".swdnnwwwdnnws.", ".swwddwwwddwWs.", "..swwwwnwwwWs..", "..sWwwnnnwwWs..", "...sWwwwwwWs...", "....sWwwwWs...."]
	var img := Image.create_empty(30, 24, false, Image.FORMAT_RGBA8)
	var leg := func(rijen: Array, x: int, y: int) -> void:
		var q: Image = Teken2.vel(rijen, kl, 0, 0).img
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x, y))
	leg.call(das, 0, 1)
	if k > 0: leg.call([".ddd.", "ddddd", "ddddd", ".ddd.", ".bbb.", "bbb..", "bb..."] if k == 1 else [".....", "bb.dd", "bbddd", ".bddd", "..dd."], 14, 3 if k == 1 else 9)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), 39 - 7 + r.position.x, -50 + r.position.y)

# ------------------------------------------------------------------------- het kuiken met de rugzak

func kuikentje() -> void:
	var g := Color("#FFE07A")
	var gd := Color("#F2C355")
	var tas := Color("#DE6F62")
	var tasd := Color("#BE5555")
	var kaart := doet == "kaart"
	_lijf(-0.30, -0.9)
	_paar(func(s: float):
		_staf(Vector3(1.4, 1.5, s * 1.3), Vector3(3.6, 1.2, s * 1.7), 0.5, 0.5, ORANJE, "poot")
		_staf(Vector3(3.6, 1.0, s * 1.7), Vector3(4.0, 2.4, s * 1.9), 0.65, 0.5, ORANJE, "poot"))
	_bol(Vector3(-0.3, 3.6, 0), Vector3(3.3, 2.9, 3.1), g, "kop", 1.0)
	# de rugzak: rond, met een gele klep en een slaapmatje erbovenop
	_bol(Vector3(-4.6, 4.7, 0), Vector3(2.7, 3.4, 3.1), tas, "tas", 0.4)
	_kleur(Vector3(-4.6, 7.4, 0), Vector3(3.4, 2.4, 3.6), Palet.BLAUW[3], "tas")
	_kleur(Vector3(-4.2, 4.9, 3.0), Vector3(0.7, 0.9, 1.2), Palet.GEEL[1], "tas")
	_paar(func(s: float): _staf(Vector3(-2.2, 6.2, s * 1.9), Vector3(2.2, 4.2, s * 2.3), 0.5, 0.5, tasd, "band"))
	var op := doet != "zit"
	_deel(Vector3(1.2, 7.3 + (0.6 if op else 0.0), 0), -0.22 if op else 0.0, 1.0)
	_bol(Vector3.ZERO, Vector3(3.2, 3.0, 3.2), g, "kop", 0.8)
	if not kaart: _staf(Vector3(-0.2, 2.6, 0), Vector3(-0.9, 4.5, 0), 0.7, 0.35, gd, "kop", 0.3)
	if op:
		_staf(Vector3(2.7, 0.0, 0), Vector3(4.2, 0.6, 0), 0.8, 0.35, ORANJE, "snavel")
		_staf(Vector3(2.6, -1.0, 0), Vector3(3.7, -1.5, 0), 0.65, 0.35, ORANJE, "snavel")
	else: _staf(Vector3(2.8, -0.5, 0), Vector3(4.2, -0.7, 0), 0.95, 0.4, ORANJE, "snavel")
	_kijkers(Vector3(2.3, 0.6, 2.0), "open")
	_terug()
	if kaart:
		_blad(Vector3(0.4, 11.4, 0), Vector3(1, 0.10, 0), Vector3(0, 0, 1), Vector3(4.6, 5.0, 0.5), Color("#FFF8E8"), "kaart")
		_kleur(Vector3(1.6, 11.6, 1.2), Vector3(1.8, 1.4, 1.6), Palet.GRAS[3], "kaart")
		_kleur(Vector3(-1.4, 11.6, -1.6), Vector3(1.4, 1.4, 1.8), Palet.WATER[3], "kaart")
		_kleur(Vector3(-0.6, 11.6, 2.6), Vector3(0.8, 1.4, 0.8), Palet.ROOD[2], "kaart")
	_paar(func(s: float):
		if kaart: _staf(Vector3(0.0, 5.0, s * 2.8), Vector3(0.6, 10.4, s * 3.8), 1.1, 0.8, gd, "vleugel%d" % s)
		else: _bol(Vector3(-0.4, 3.9, s * 2.9), Vector3(1.9, 1.5, 0.8), gd, "vleugel%d" % s))

# ------------------------------------------------------------------------- de klusser

func klusser() -> void:
	var vel := Color("#8A829E")
	var li := Color("#B5AEC4")
	var r := Color("#F2A5AF")
	var schrik := doet == "schrik"
	if doet == "weg":
		var a := Color("#A47C61")
		_lijf(0.6)
		_bol(Vector3(0, 0.2, 0), Vector3(6.8, 2.6, 6.6), a, "hoop", 0.8)
		for q in [[4.6, 1.0, 3.6, 1.7], [-3.8, 1.2, 4.2, 1.6], [5.4, 0.8, -2.6, 1.5], [2.2, 1.2, 5.6, 1.3], [-5.6, 0.8, 0.2, 1.7]]: _bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], Color("#8A6552") if int(q[3] * 10) % 2 else a, "kluit", 0.4)
		_deel(Vector3(0.0, 2.6, 0), 0.0, 0.0)
		_bol(Vector3.ZERO, Vector3(3.7, 3.4, 3.6), vel, "kop", 1.0)
		_kijkers(Vector3(3.2, 0.9, 1.8), "open")
		_helmpje()
		_terug()
		_paar(func(s: float): _bol(Vector3(3.2, 2.4, s * 4.2), Vector3(1.5, 1.0, 1.6), r, "hand"))
		return
	_lijf(0.62, 0.9 if schrik else 0.0)
	# hij zit: de beentjes hangen
	_paar(func(s: float):
		_staf(Vector3(1.4, 1.4, s * 1.8), Vector3(4.2, 1.0 if not schrik else 2.2, s * 2.4), 1.4, 1.2, vel, "been%d" % s)
		_bol(Vector3(4.9, 0.6 if not schrik else 2.8, s * 2.7), Vector3(1.0, 1.7, 1.2), r, "been%d" % s))
	_bol(Vector3(0, 3.6, 0), Vector3(3.8, 4.0, 3.8), vel, "lijf")
	_kleur(Vector3(3.6, 4.2, 0), Vector3(2.4, 3.2, 2.8), li, "lijf")
	# de riem met een hamer
	_kleur(Vector3(0, 2.5, 0), Vector3(6, 0.85, 6), Palet.HOUT[4], "lijf")
	_kleur(Vector3(4.0, 2.5, 0), Vector3(1.0, 0.9, 0.9), Palet.GEEL[2], "lijf")
	_staf(Vector3(1.2, 0.0, 4.6), Vector3(1.2, 3.0, 4.4), 0.55, 0.55, Palet.HOUT[2], "hamer")
	_staf(Vector3(0.1, 3.4, 4.6), Vector3(2.5, 3.4, 4.6), 0.95, 0.95, Palet.STEEN[3], "hamer")
	# de kop, scheef tegen het hoorntje
	_deel(Vector3(0.5, 9.2, 0), 0.0, 0.0, 0.0 if schrik else 0.24)
	_bol(Vector3.ZERO, Vector3(3.9, 3.5, 3.9), vel, "kop", 1.0)
	_staf(Vector3(2.0, -0.8, 0), Vector3(4.6, -0.5, 0), 2.2, 1.4, li, "kop", 1.2)
	_bol(Vector3(5.7, 0.0, 0), Vector3(1.35, 1.2, 1.4), r, "neus")
	_kijkers(Vector3(3.2, 1.1, 2.1), "open" if schrik else "dicht")
	_helmpje()
	# de plaksnor
	if not schrik: _stip(Vector3(5.6, -1.6, 0), ["..sS.Ss..", ".SSSSSSS.", "SSS.S.SSS", "S.......S"], {"S": SNOR, "s": SNOR_L}, Vector2i(0, 1), true)
	else:
		_stip(Vector3(5.0, -1.9, 0), [".mm.", ".mm."], {"m": Color("#8C4650")}, Vector2i(0, 1), true)
	_terug()
	if schrik:
		_paar(func(s: float):
			_staf(Vector3(0.6, 5.6, s * 3.2), Vector3(1.8, 8.6, s * 6.2), 1.2, 1.1, vel, "arm%d" % s)
			_bol(Vector3(2.0, 10.0, s * 7.0), Vector3(1.4, 1.8, 1.6), r, "hand%d" % s))
		_stip(Vector3(11.0, 5.6, -5.4), ["..sS.Ss..", ".SSSSSSS.", "SSS.S.SSS", "S.......S"], {"S": SNOR, "s": SNOR_L}, Vector2i.ZERO, true)
		_ruim = [_T * Vector3(13, 2, -8), _T * Vector3(13, 9, -8)]
	else:
		_staf(Vector3(0.6, 5.4, 3.0), Vector3(2.4, 7.0, 4.8), 1.2, 1.1, vel, "arm")          # een hand als een schelp achter zijn oor
		_bol(Vector3(2.0, 8.8, 4.9), Vector3(1.0, 1.8, 1.5), r, "hand")
		_staf(Vector3(0.6, 5.4, -3.0), Vector3(3.0, 4.2, -3.6), 1.2, 1.0, vel, "arm")
		_bol(Vector3(3.8, 3.8, -3.4), Vector3(1.4, 1.1, 1.4), r, "hand")

func _helmpje() -> void:
	var b: Array = Palet.BLAUW
	_bol(Vector3(-0.4, 2.8, 0), Vector3(3.9, 4.1, 3.9), b[3], "helm")
	_bus(Vector3(-0.3, 2.5, 0), 0.5, 4.6, 4.6, b[4], "helm", 0.4)
	_kleur(Vector3(1.6, 5.5, 2.0), Vector3(1.2, 1.1, 1.4), b[5], "helm")
