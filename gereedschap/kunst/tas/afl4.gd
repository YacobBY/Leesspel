# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein beeld van aflevering 4 in de atlas `gemeen`; tas/tas.gd, voorwerpen/vondst.gd en onderdelen/gemeen.gd roepen dit aan.
##   vos  glas  kussen_ster      tas/<id> van 32 x 32 (hieronder als functie met die naam) en zoals het in de wereld ligt (*_v, en Vos uit figuren4.gd)
##   steen_later                 een woordsteen: zie tas/tas.gd
##   staart/ster                 de gele ster aan de vliegerstaart, 21 x 18, op hetzelfde punt als strik/0..5
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Vorm := preload("res://kern/vorm.gd")
const Art := preload("res://kern/art.gd")
const VOS := [Color("#FBC08A"), Color("#F5A064"), Color("#EE8B50"), Color("#CF6F42"), Color("#A95A42")]
const VOS_D := [Color("#A9705C"), Color("#8A5546"), Color("#8A5546"), Color("#6E4238")]
const WIT := [Color("#FFFDF6"), Color("#FFF3E2"), Color("#FBE6CC"), Color("#E3C4A8")]
const KOPER := [Color("#FFE6B0"), Color("#FBD07E"), Color("#E9AE58"), Color("#C98A44"), Color("#9C6638")]
const GLAS := [Color("#F6FDFF"), Color("#DDF3F8"), Color("#BFE4F0"), Color("#9CCDE4"), Color("#7CB2D4")]
const DRAAD := Color("#6B4138")

static func alle() -> Dictionary: return {"staart/ster": Art.Plaat.new(ster(), -10, -8)}

## Wat in de wereld een kant en klare plaat is (de rest is een model uit voorwerpen/vondst.gd).
static func plaat(naam: String) -> Art.Plaat: return load("res://kern/figuren4.gd").vos_p({}) if naam == "vos" else null

## De knuffel Vos: slap, een knoopoog, een gestikte lach en een lapje op zijn buik.
static func vos(t: Penseel) -> void:
	t.slinger([[20, 25], [26, 27], [29, 22]], 5.0, VOS, {"toon": 2})
	t.slinger([[28.4, 24], [29.2, 20.4]], 4.2, WIT, {"toon": 1})
	for s: float in [-1.0, 1.0]:                                             # benen, armen
		t.slinger([[15 + s * 3.6, 24], [15 + s * 6.0, 28], [15 + s * 6.4, 29.4]], 4.0, VOS, {"toon": 2})
		t.ov(15 + s * 6.6, 29.2, 2.8, 2.0, VOS_D)
		t.slinger([[15 + s * 4.4, 18.6], [15 + s * 8.6, 21.0], [15 + s * 10.0, 23.6]], 3.4, VOS, {"toon": 2})
	t.ov(15, 22, 6.2, 6.6, VOS, {"toon": 2})
	t.ov(15, 22.8, 3.8, 4.8, WIT, {"toon": 1, "lijn": false})
	t.vh([[14.4, 21.4], [18.6, 20.6], [19.2, 24.4], [15.0, 25.2]], Palet.BLAUW, {"toon": 1})
	t.stip([[14, 21], [16, 20], [19, 22], [18, 25], [15, 25]], DRAAD)
	t.vh([[4.6, 9.6], [3.0, 1.6], [11.4, 5.4]], VOS, {"toon": 2})                 # het ene oor staat, het andere hangt
	t.vh([[3.0, 1.6], [3.5, 4.4], [6.0, 2.9]], [VOS_D[1]], {"lijn": false})
	t.vh([[19.0, 5.0], [27.6, 5.6], [29.0, 11.0], [24.2, 11.0]], VOS, {"toon": 2})
	t.vh([[26.2, 5.6], [27.6, 5.6], [29.0, 11.0], [26.4, 10.4]], [VOS_D[1]], {"lijn": false})
	t.ov(15, 11.0, 10.6, 7.4, VOS, {"toon": 2})
	t.ov(9.8, 14.4, 5.0, 3.4, WIT, {"toon": 1, "op": true, "lijn": false, "glad": true})
	t.ov(20.2, 14.4, 5.0, 3.4, WIT, {"toon": 1, "op": true, "lijn": false, "glad": true})
	t.ov(15, 14.0, 4.2, 3.4, WIT, {"toon": 1, "op": true, "lijn": false, "glad": true})
	t.zet(14, 11, ["nnn", ".n."], {"n": DRAAD})
	t.ov(9.6, 9.4, 2.5, 2.5, Palet.BLAUW, {"toon": 3})                              # de knoop
	t.stip([[8, 9], [10, 9]], Palet.BLAUW[5])
	t.zet(18, 8, [".xx.", "x..x"], {"x": DRAAD})                                  # het andere oog is een steekje
	t.zet(11, 14, ["x.x..x.x", "..xxxx.."], {"x": Color("#B4705A")})

## Het glas van de kijker: een dikke ronde lens in een koperen rand.
static func glas(t: Penseel) -> void:
	t.ov(16, 17.4, 14.0, 13.4, KOPER, {"toon": 4})
	t.ov(16, 15.4, 14.0, 13.4, KOPER, {"toon": 2})
	t.ov(16, 15.4, 12.6, 12.0, [KOPER[1]], {"lijn": false})
	t.ov(16, 15.6, 10.8, 10.2, [KOPER[4]], {"lijn": false})
	t.ov(16, 16.0, 10.0, 9.4, GLAS, {"toon": 3, "lijn": false, "glad": true})
	t.ov(16.4, 15.0, 9.2, 8.2, [GLAS[2]], {"lijn": false})
	t.ov(17.6, 13.6, 6.6, 5.4, [GLAS[1]], {"lijn": false})
	t.vh([[9, 18], [18, 8], [21, 8.6], [10.6, 20.4]], [GLAS[0]], {"lijn": false, "op": true})
	t.st([[13.6, 21.6], [22.6, 11.8]], 1.2, [GLAS[0]], {"lijn": false, "op": true})
	for a in [0.0, 1.571, 3.142, 4.712]:
		t.stip([[int(16 + cos(a + 0.5) * 12.4), int(15.4 + sin(a + 0.5) * 11.8)]], KOPER[4])
	t.stip([[21, 5], [22, 5], [23, 6]], KOPER[0])

## Het kussen van Tuur: wit met blauwe sterren, en een kuiltje waar zijn kop lag.
static func kussen_ster(t: Penseel) -> void:
	var w: Array = [Color("#FFFFFF"), Color("#FBFBFF"), Color("#EEF0FA"), Color("#D3D8EC"), Color("#B4BCDA")]
	t.vh([[3, 6], [9, 7.6], [16, 6.8], [23, 7.6], [29, 6], [27.6, 12], [28, 20], [29.4, 27], [23, 25.6], [16, 26.4], [9, 25.6], [2.6, 27], [4, 20], [4.4, 12]], w, {"toon": 2})
	t.vh([[5.4, 8.4], [16, 9], [26.6, 8.4], [25.6, 15], [6.4, 15]], [w[1]], {"lijn": false, "op": true})
	t.slinger([[11, 14.6], [16, 17.4], [21, 14.6]], 1.4, [w[3]], {"lijn": false})
	for q in [[8, 11, 0], [22, 12, 0], [14, 21, 0], [23, 21, 1], [7, 20, 1], [15, 11, 1]]:
		t.zet(q[0], q[1], ["..b..", "bbbbb", ".bbb.", ".b.b."] if q[2] == 0 else [".b.", "bbb", ".b."], {"b": Palet.BLAUW[4] if q[2] == 0 else Palet.BLAUW[3]})
	for q in [[3, 6], [29, 6], [2.8, 27], [29.2, 27]]: t.ov(q[0], q[1], 1.9, 1.9, Palet.BLAUW, {"toon": 3})

static func ster() -> Image:
	var t := Penseel.new(21, 18)
	t.st([[5.0, 2.4], [9.6, 8.0]], 1.6, Palet.GEEL, {"toon": 4})
	var p: Array = []
	for i in 10:
		var a := TAU * i / 10.0 - PI / 2.0 + 0.16
		p.append([11.0 + cos(a) * (8.4 if i % 2 == 0 else 4.2), 9.4 + sin(a) * (8.4 if i % 2 == 0 else 4.2)])
	t.vh(p, Palet.GEEL, {"toon": 2})
	t.ov(12.0, 8.4, 3.0, 2.8, [Palet.GEEL[1]], {"lijn": false})
	t.stip([[12, 6], [13, 7]], Palet.GEEL[0])
	return t.klaar()

# ------------------------------------------------------------------ in de wereld, voxels

static func glas_v(_p := {}) -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-7, 8):
			var d := Vector2(x, z).length()
			if d > 7.0: continue
			if d > 5.2: Vorm.bx(v, x, 0, z, 1, 3, 1, KOPER[2] if d < 6.3 else KOPER[3])
			else: Vorm.bx(v, x, 0, z, 1, 2, 1, GLAS[0] if absi(x + z) < 2 and d < 4.4 else (GLAS[1] if x > z else GLAS[2]))
	return v

static func kussen_ster_v(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 2.5, 0, 6.8, 3.0, 6.8, Color("#F4F5FC"), {"e": 3.2, "ymin": 0})
	Vorm.verf(v, -9, 9, 2, 2, -9, 9, Palet.BLAUW[1])
	for q in [[-7, -7], [6, -7], [-7, 6], [6, 6]]: Vorm.bx(v, q[0], 1, q[1], 2, 3, 2, Palet.BLAUW[3])
	for q in [[-3, -4], [1, -1], [3, 3], [4, -3], [-4, 1], [-1, 4], [0, -5]]: Vorm.verf(v, q[0], q[0], 4, 6, q[1], q[1], Palet.BLAUW[3])
	return v
