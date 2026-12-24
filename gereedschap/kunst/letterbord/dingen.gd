# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij elk bord gebeurt (atlas `letterbord`), naam -> Art.Plaat. Voetpunt = midden op de grond. <bord>_voor = wat er staat als de letter weg is,
## <bord>_na = als hij er weer is; #0, #1 ... zijn de beeldjes.
##   los erbij: veer (dons)   draad (uit de kat)   letter#0..2 (druipt van het boek)   duif#0..1 (loopt weg met de druif) en duifleeg#0..1 (komt eraan)   vleugel#0..1 en snavel (voor Komma)
##   bankvoor (de rand van de bak) en poten (van Brom)   bel, belvis#0..1   wolk#0..2 (poef)
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const OOG := Color("#4A3F47")
const B := 100
const H := 84
const M := 50                 ## het midden
const G := 80                 ## de grond
const WIT := [Color("#FFFFFF"), Color("#FFFDF6"), Color("#F5EFE4"), Color("#E4DCD4")]
const WOL := [Color("#FFFEFA"), Color("#FBF4EA"), Color("#EFE4DC"), Color("#D9CBCB"), Color("#BFAFB8")]
const GRIJS := [Color("#E3E6F0"), Color("#C6CBDD"), Color("#A6ADC6"), Color("#868DAC"), Color("#6A708F")]
const PLAT := {"lijn": false, "glad": true, "toon": 0}

static func platen() -> Dictionary:
	var uit := {}
	for q: Array in [["stok_voor", 2], ["stok_na", 2], ["klok_voor", 2], ["klok_na", 2], ["kast_voor", 2], ["kast_na", 2], ["broek_voor", 2], ["broek_na", 3], ["kaars_voor", 2], ["kaars_na", 2],
			["slak_voor", 3], ["slak_na", 3], ["bank_voor", 2], ["bankvoor", 1], ["poten", 1], ["bank_na", 2], ["druif_voor", 2], ["druif_na", 2], ["duif", 2], ["duifleeg", 2], ["muis_voor", 1], ["vleugel", 2], ["snavel", 1],
			["zeep_voor", 3], ["zeep_na", 2], ["belvis", 2], ["bel", 1], ["bril_voor", 1], ["bril_na", 2], ["boot_voor", 2], ["boot_na", 2], ["letter", 3], ["wolk", 3], ["veer", 1], ["draad", 1]]:
		for k: int in q[1]:
			var t := Penseel.new(B, H)
			t.schuif = Vector2(M, G)                               # (0, 0) = midden op de grond, y omlaag
			(load("res://letterbord/dingen.gd") as GDScript).call(q[0], t, k)
			var img: Image = t.klaar()
			var r := img.get_used_rect()
			uit["%s#%d" % [q[0], k]] = Art.Plaat.new(img.get_region(r), r.position.x - M, r.position.y - G)
	return uit

static func _oog(t: Penseel, x: int, y: int, hoog := 3) -> void:
	for j in hoog: t.stip([[x, y + j], [x + 1, y + j]], OOG)
	t.stip([[x + 1, y]], Color.WHITE)

static func _dicht(t: Penseel, x: int, y: int) -> void: t.stip([[x - 1, y], [x, y + 1], [x + 1, y + 1], [x + 2, y]], OOG)

## Krulletjes over de wol die er al staat, zoals op een schaap; elk vakje een, steeds net ergens anders.
static func _krul(t: Penseel, waar: Rect2i, rij: Array) -> void:
	waar.position += Vector2i(M, G)
	t.verf(waar, func(x: int, y: int, k: Color) -> Color:
		if k.get_luminance() < 0.75: return k
		var v := Vector2i(x / 11, (y + (x / 11 % 2) * 4) / 8)
		var q := Vector2(x % 11 - 3 - Ruis.punt(v.x, v.y, 3) * 5.0, (y + (x / 11 % 2) * 4) % 8 - 3.5)
		var d := q.length()
		return k.lerp(rij[4], 0.6) if d > 1.7 and d < 2.8 and q.y > -0.6 - q.x * 0.6 else k)

# ------------------------------------------------------------------ stok

## Een sok zo groot als een tent, over Flap heen. Zijn staart steekt eruit en kwispelt.
static func stok_voor(t: Penseel, k: int) -> void:
	var st: Array = [[[-25, -8], [-34, -13], [-37, -21], [-33, -26]], [[-25, -8], [-35, -8], [-43, -12], [-46, -18]]][k]
	t.slinger(st, 6.5, Palet.HOUT, {"toon": 4})
	t.ov(st[3][0], st[3][1], 4, 4, WIT, {"toon": 1})
	t.vh([[-27, 0], [-25, -30], [-24, -52], [-19, -61], [-9, -66], [6, -66], [30, -61], [43, -53], [46, -42], [41, -33], [30, -30], [21, -31], [22, -16], [26, 0]], Palet.ROZE, {"toon": 1})
	for i in 4:                                                      # strepen
		var y := -14.0 - i * 11.0
		t.st([[-28, y], [0, y - 2 + (i % 2)], [24, y]] if i < 2 else [[-28, y], [0, y - 3], [18, y - 9]] if i == 2 else [[-26, y - 1], [-6, y - 6], [2, y - 14], [4, y - 22]], 5, Palet.ROOD, {"op": true, "toon": 2, "glad": true})
	t.ov(40, -44, 9, 13, Palet.GEEL, {"op": true, "toon": 2, "glad": true})      # de teen
	t.ov(20, -50, 6, 5, Palet.BLAUW, {"toon": 1})                              # een lap erop
	for q: Array in [[13, -53], [13, -48], [18, -56], [24, -55], [26, -50], [22, -45], [16, -45]]: t.stip([q, [q[0] + 1, q[1]]], Palet.BLAUW[4])
	t.bk(-30, -9, 29, 0, WIT, {"rond": 3, "toon": 2})                     # het boord
	for i in 14: t.st([[-27 + i * 4.2, -7], [-27 + i * 4.2, -1]], 1.0, [WIT[3]], PLAT)

static func stok_na(t: Penseel, k: int) -> void:
	t.slinger([[-18, -3], [-6, -22], [2, -46], [14, -72]], 6.5, Palet.HOUT, {"toon": 3})
	t.slinger([[4, -48], [15, -53], [21, -62]], 4, Palet.HOUT, {"toon": 3})
	t.slinger([[-4, -28], [-15, -36]], 4, Palet.HOUT, {"toon": 3})
	t.st([[-10, -16], [-4, -29]], 1, [Palet.HOUT[5]], PLAT)
	t.st([[3, -46], [8, -58]], 1, [Palet.HOUT[5]], PLAT)
	t.ov(25, -65 + k * 2, 6, 3.4, Palet.LOOF, {"toon": 2, "hoek": -36 + k * 34})
	t.ov(18, -70, 3.4, 2.4, Palet.LOOF, {"toon": 1, "hoek": 30 - k * 22})
	t.ov(16, -11, 15, 11, Palet.ROZE, {"toon": 1, "bol": true})               # de sok is een bolletje geworden
	t.ring(16, -11, 11, 8, 2.6, Palet.ROOD, {"lijn": false, "glad": true, "toon": 2})
	t.ov(16, -11, 4, 3, Palet.ROOD, {"lijn": false, "glad": true, "toon": 2})
	t.bk(24, -9, 33, 0, WIT, {"rond": 3, "toon": 2, "hoek": -14})

# ------------------------------------------------------------------ klok

static func _standaard(t: Penseel) -> void:
	t.st([[17, 0], [17, -66]], 4, Palet.HOUT, {"toon": 3})
	t.st([[-3, -64], [38, -64]], 4, Palet.HOUT, {"toon": 2})
	t.bk(6, -3, 29, 0, Palet.HOUT, {"rond": 1, "toon": 3})

## Een kip met een koksmuts en een lepel. Op tel 2 raakt hij de pan.
static func klok_voor(t: Penseel, k: int) -> void:
	_standaard(t)
	for x: int in [8, 27]: t.st([[x, -62], [x, -52]], 1.4, Palet.ZAND, {"toon": 3})
	t.st([[36, -38], [47, -42]], 4, GRIJS, {"toon": 3})
	t.ov(18, -37, 20, 17, GRIJS, {"toon": 2})
	t.ov(18, -37, 15, 12.4, GRIJS, {"toon": 1, "lijn": false, "bol": true})
	t.vh([[-24, -10], [-46, -22], [-45, -10], [-36, -3]], WIT, {"toon": 2})      # staart
	t.st([[-27, -4], [-27, 0], [-23, 0]], 2, Palet.GEEL, {"toon": 3})
	t.st([[-18, -4], [-18, 0], [-14, 0]], 2, Palet.GEEL, {"toon": 3})
	t.ov(-24, -15, 15, 13, WIT, {"toon": 1, "bol": true})
	t.ov(-17, -29, 9.5, 10, WIT, {"toon": 1})
	t.vh([[-8, -31], [0, -28], [-8, -25]], Palet.GEEL, {"toon": 3})
	t.ov(-9, -23, 2.4, 3.4, Palet.ROOD, {"toon": 2})
	if k == 0: _oog(t, -15, -32)
	else: _dicht(t, -15, -30)
	t.bk(-26, -43, -9, -36, WIT, {"rond": 1, "toon": 1})                        # de muts
	for q: Array in [[-25, -49, 6], [-10, -49, 6], [-18, -53, 8]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, WIT, {"toon": 1})
	t.ov(-18, -47, 7, 5, WIT, {"toon": 1, "lijn": false, "glad": true})
	t.vh([[-24, -12], [-11, -16], [-15, -4], [-24, 0]], Palet.BLAUW, {"toon": 1, "op": true})      # een schort
	if k == 0:
		t.st([[-17, -17], [-32, -30], [-41, -45]], 2.6, Palet.HOUT, {"toon": 2})
		t.ov(-43, -50, 4.4, 5.6, Palet.HOUT, {"toon": 1, "hoek": -24})
	else:
		t.st([[-20, -16], [-4, -20], [6, -28]], 2.6, Palet.HOUT, {"toon": 2})
		t.ov(8, -32, 4.4, 5.6, Palet.HOUT, {"toon": 1, "hoek": 40})
		for q: Array in [[[2, -46], [-4, -52]], [[-5, -40], [-9, -43]], [[10, -55], [8, -60]]]: t.st(q, 2, Palet.GEEL, {"toon": 2})
	t.ov(-21, -16, 7, 5, WIT, {"toon": 2, "hoek": -20 if k == 0 else 12})          # de vleugel

static func klok_na(t: Penseel, k: int) -> void:
	_standaard(t)
	for x: int in [8, 27]: t.st([[x, -62], [x, -52]], 1.4, Palet.ZAND, {"toon": 3})
	t.st([[18, -24], [18 + [-7, 7][k], -9]], 2, Palet.GEEL, {"toon": 3})
	t.ov(18 + [-8, 8][k], -8, 5, 5, Palet.GEEL, {"toon": 2, "bol": true})
	t.ov(18, -37, 20, 18, GRIJS, {"toon": 2})
	t.ov(18, -37, 16, 14, WIT, {"toon": 1, "glad": true})
	for i in 12:
		var a := TAU * i / 12.0
		t.ov(18 + cos(a) * 12.6, -37 + sin(a) * 11, 1.2 if i % 3 else 1.8, 1.2 if i % 3 else 1.8, [Palet.BLAUW[4]], PLAT)
	t.st([[18, -37], [18, -45]], 2, [OOG], PLAT)
	t.st([[18, -37], [24, -34]], 2, [OOG], PLAT)
	t.ov(18, -37, 2, 2, Palet.ROOD, {"toon": 2, "lijn": false})
	for s: int in [-1, 1]: t.ov(18 + s * 13, -57, 6, 5, Palet.GEEL, {"toon": 2, "hoek": s * 24})
	t.st([[18, -56], [18 + [-6, 6][k], -61]], 1.6, Palet.HOUT, {"toon": 3})
	t.ov(18 + [-6, 6][k], -62, 2.6, 2.6, WIT, {"toon": 1})                      # een hamertje van watten

static func veer(t: Penseel, _k: int) -> void:
	t.ov(0, -4, 7, 3, WIT, {"toon": 1, "hoek": -24})
	t.st([[-8, -1], [6, -7]], 0.9, [WIT[3]], PLAT)

# ------------------------------------------------------------------ kast

## Een kat van wol, zo rond als een bol; op tel 2 komt er een draadje uit.
static func kast_voor(t: Penseel, k: int) -> void:
	var d := k * 2
	t.slinger([[26, -6], [42, -8], [46, -22], [38, -30]], 7, WOL, {"toon": 2})
	t.ov(0, -23 + d, 33, 23 - d, WOL, {"toon": 1, "bol": true})
	_krul(t, Rect2i(-34, -48, 82, 48), WOL)
	for s: int in [-1, 1]:
		t.vh([[s * 7, -58], [s * 19, -67], [s * 20, -49]], WOL, {"toon": 1})
		t.vh([[s * 11, -57], [s * 17, -62], [s * 17.5, -52]], [Palet.ROZE[1]], PLAT)
		t.ov(s * 13, -3, 8, 4, WOL, {"toon": 1})
	t.ov(0, -47, 20, 15, WOL, {"toon": 1})
	for s: int in [-1, 1]:
		if k == 0: _oog(t, s * 9 - 1, -51)
		else: _dicht(t, s * 9 - 1, -50)
		t.ov(s * 13, -43, 3, 2, [Palet.ROZE[1]], PLAT)
		for j in 2: t.st([[s * 17, -44 + j * 3], [s * 25, -46 + j * 5]], 0.9, [WOL[4]], PLAT)
	t.stip([[-1, -46], [0, -46], [1, -46], [0, -45]], Palet.ROZE[3])
	if k == 0: t.stip([[-3, -43], [-2, -42], [-1, -42], [0, -43], [1, -42], [2, -42], [3, -43]], OOG)
	else:
		t.ov(0, -40, 4, 4, [Palet.ROOD[3]], {"toon": 0, "glad": true})
		t.slinger([[0, -39], [7, -34], [2, -28], [11, -25]], 1.8, Palet.BLAUW, {"toon": 2})

static func draad(t: Penseel, _k: int) -> void:
	t.slinger([[-9, -4], [-4, -10], [0, -4], [5, -10], [9, -5]], 2, Palet.BLAUW, {"toon": 2})

## De deuren kunnen niet meer dicht.
static func kast_na(t: Penseel, k: int) -> void:
	var d := k * 2
	t.bk(-25, -6, -19, 0, Palet.HOUT, {"rond": 1, "toon": 4})
	t.bk(19, -6, 25, 0, Palet.HOUT, {"rond": 1, "toon": 4})
	t.bk(-28, -68, 28, -4, Palet.HOUT, {"rond": 2, "toon": 2})
	t.bk(-31, -72, 31, -66, Palet.HOUT, {"rond": 2, "toon": 1})
	t.bk(-23, -62, 23, -9, [Palet.HOUT[6]], PLAT)
	for q: Array in [[-10, -18, 14, 11], [11, -17, 14, 11], [0, -30, 17, 12], [-11, -43, 13, 11], [12, -44, 13, 11], [0, -54, 14, 9]]:
		t.ov(q[0], q[1], q[2] + d * 0.6, q[3], WOL, {"toon": 1, "bol": true})
	_krul(t, Rect2i(-30, -64, 60, 56), WOL)
	t.ov(-4, -32, 6, 5, Palet.BLAUW, {"toon": 1, "bol": true})
	t.ov(8, -22, 5, 4.4, Palet.ROZE, {"toon": 1, "bol": true})
	t.ov(9, -50, 5, 4.4, Palet.GEEL, {"toon": 1, "bol": true})
	for s: int in [-1, 1]:                                               # twee deuren die openstaan
		var x := 24.0 + s * 0.0
		t.vh([[s * x, -64], [s * (40 + d), -68], [s * (40 + d), -1], [s * x, -7]], Palet.HOUT, {"toon": 1 if s > 0 else 3})
		t.vh([[s * (x + 4), -58], [s * (36 + d), -61], [s * (36 + d), -38], [s * (x + 4), -38]], Palet.HOUT, {"toon": 2 if s > 0 else 4, "lijn": false})
		t.vh([[s * (x + 4), -33], [s * (36 + d), -33], [s * (36 + d), -9], [s * (x + 4), -12]], Palet.HOUT, {"toon": 2 if s > 0 else 4, "lijn": false})
	t.ov(-12, -2, 7, 5, WOL, {"toon": 1, "bol": true})

# ------------------------------------------------------------------ broek

static func _lijn(t: Penseel, diep: float) -> void:
	for s: int in [-1, 1]: t.st([[s * 45, 0], [s * 45, -72]], 4, Palet.HOUT, {"toon": 3})
	t.slinger([[-45, -69], [0, -69 + diep], [45, -69]], 1.4, Palet.ZAND, {"toon": 3})

static func _knijper(t: Penseel, x: float, y: float) -> void: t.bk(x - 1.5, y - 4, x + 1.5, y + 4, Palet.ROOD, {"toon": 2})

## Een boek aan de lijn; de letters zijn nat en druipen eraf.
static func broek_voor(t: Penseel, k: int) -> void:
	_lijn(t, 8)
	var s := k * 1.5
	t.vh([[-31, -57], [0, -60], [31, -57], [31 + s, -20], [0, -17], [-31 + s, -20]], Palet.BLAUW, {"toon": 3})
	for z: int in [-1, 1]:
		t.vh([[0, -56], [z * 8, -60], [z * 27, -58], [z * 27 + s, -23], [z * 9 + s, -25], [0, -20]], WIT, {"toon": 1 if z > 0 else 2})
		for j in 5: t.st([[z * 7, -53 + j * 6], [z * (23 - (j * 5) % 7), -52 + j * 6]], 1.8, [Palet.LILA[4 if j < 3 else 2]], PLAT)
	for q: Array in [[-18, -20, 5], [-6, -18, 8], [9, -18, 6], [21, -21, 9]]:            # inkt
		t.st([[q[0] + s, q[1] - 6], [q[0] + s, q[1] + q[2] * (0.5 + 0.5 * k)]], 2.2, [Palet.LILA[3]], PLAT)
	_knijper(t, -22, -61)
	_knijper(t, 22, -61)
	t.ov(0, -1.6, 27, 2.4, Palet.LILA, {"toon": 2, "lijn": false, "glad": true})
	t.ov(-5, -2, 12, 1, [Palet.LILA[1]], PLAT)

## Een lekje van het boek: een krul, een haakje, een stip. Geen echte letter.
static func letter(t: Penseel, k: int) -> void:
	if k == 0: t.ring(0, -4, 3.6, 3.6, 1.6, Palet.LILA, {"toon": 4, "tot": 280})
	elif k == 1: t.slinger([[-3, -8], [1, -8], [-1, -4], [3, 0]], 1.7, Palet.LILA, {"toon": 4})
	else: t.st([[0, -8], [0, -3], [3, -1]], 1.8, Palet.LILA, {"toon": 4})

## Een broek als een zeil: de wind blaast hem bol.
static func broek_na(t: Penseel, k: int) -> void:
	_lijn(t, 3)
	var w: float = [0.0, 3.0, 5.0][k]
	var m: Array = Palet.MINT
	t.vh([[-30, -65], [30, -65], [40 + w, -46], [44, -26 - w], [40 + w * 0.5, -8], [18, -5 - w * 0.5], [14, -22], [3, -40], [-3, -40], [-10, -22], [-10 + w, -5], [-36 + w, -4 - w], [-42 - w * 0.4, -26], [-38 - w * 0.6, -46]], m, {"toon": 2, "bol": true})
	t.bk(-31, -68, 31, -61, m, {"rond": 1, "toon": 3})
	for q: Array in [[-14, -50], [22, -48], [30, -28], [-28, -28], [-22, -12], [28, -12], [4, -54]]: t.ov(q[0] + w * 0.4, q[1], 3.4, 3.2, [m[0]], PLAT)
	t.st([[0, -61], [0, -41]], 1, [m[4]], PLAT)
	t.bk(-26, -44, -14, -32, Palet.GEEL, {"toon": 1, "hoek": 6})                 # een zak met een lap
	t.st([[-25, -41], [-15, -40]], 1, [Palet.GEEL[4]], PLAT)
	for y: Array in [[-24, -5], [29, -6]]: t.st([[y[0] - 12 + w * 0.6, y[1] - 2], [y[0] + 9 + w * 0.6, y[1] - 2]], 4, WIT, {"toon": 1, "op": true})
	for x: int in [-24, 0, 24]: _knijper(t, x, -67)

# ------------------------------------------------------------------ kaars

static func _vlam(t: Penseel, x: float, y: float, k: int) -> void:
	var s: float = [-1.6, 1.8][k]
	t.st([[x, y + 3], [x, y - 1]], 1.6, [OOG], {"lijn": false})
	t.vh([[x + s, y - 17], [x + 5, y - 8], [x + 5, y - 3], [x, y + 1], [x - 5, y - 3], [x - 4.6, y - 8]], [Palet.LICHT_D, Palet.VUUR, Color("#F2935A")], {"toon": 1})
	t.ov(x, y - 4, 2.4, 3.6, [Palet.LICHT], PLAT)

static func _schotel(t: Penseel) -> void:
	t.ring(30, -7, 7, 5.5, 2.4, Palet.GEEL, {"toon": 4})
	t.ov(0, -4, 31, 6, Palet.GEEL, {"toon": 3})
	t.ov(0, -5.6, 25, 3.6, Palet.GEEL, {"toon": 4, "lijn": false, "glad": true})

static func kaars_voor(t: Penseel, k: int) -> void:
	_schotel(t)
	var g: Array = Palet.GEEL
	t.vh([[-26, -28], [12, -46], [26, -37], [26, -7], [-26, -5]], g, {"toon": 1})
	t.vh([[-26, -28], [26, -28], [26, -7], [-26, -5]], g, {"toon": 2, "lijn": false})
	t.st([[-25, -28], [25, -28]], 1.2, [g[0]], PLAT)
	for q: Array in [[-15, -18, 4], [2, -13, 3], [14, -20, 4.6], [-3, -23, 2.2], [19, -11, 2.4]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, g, {"toon": 4, "lijn": false, "glad": true})
	for q: Array in [[6, -38, 4], [16, -34, 3], [-8, -33, 2.6]]: t.ov(q[0], q[1], q[2], q[2] * 0.5, g, {"toon": 2, "lijn": false, "glad": true})
	t.slinger([[-22, -28], [-21, -20], [-22, -14]], 3.4, [g[0]], {"lijn": false, "glad": true, "toon": 0})      # hij smelt een beetje
	t.slinger([[9, -28], [10, -22]], 3.4, [g[0]], {"lijn": false, "glad": true, "toon": 0})
	_vlam(t, 6, -44, k)

static func kaars_na(t: Penseel, k: int) -> void:
	_schotel(t)
	t.bk(-11, -48, 11, -6, Palet.PLEISTER, {"rond": 3, "toon": 1})
	t.ov(0, -47, 11, 3.6, Palet.PLEISTER, {"toon": 0})
	t.slinger([[-10, -45], [-9, -36], [-10, -28]], 4, [Palet.PLEISTER[0]], {"toon": 0, "glad": true})
	t.slinger([[6, -45], [7, -34], [6, -22]], 4, [Palet.PLEISTER[0]], {"toon": 0, "glad": true})
	t.st([[-10, -18], [10, -18]], 5, Palet.ROOD, {"op": true, "toon": 1, "glad": true})
	_vlam(t, 0, -49, k)

# ------------------------------------------------------------------ slak

## Een krop sla met een deurtje. Op tel 1 en 2 staat de deur open en zwaait er een blad.
static func slak_voor(t: Penseel, k: int) -> void:
	var g: Array = Palet.LOOF
	for q: Array in [[-24, -14, 13, 11, -30], [24, -14, 13, 11, 30], [-20, -30, 13, 12, -50], [20, -30, 13, 12, 50], [0, -40, 16, 12, 0], [-10, -8, 14, 8, 0], [12, -8, 14, 8, 0]]:
		t.ov(q[0], q[1], q[2], q[3], g, {"toon": 3, "hoek": q[4]})
		t.ov(q[0] * 0.94, q[1] + 1, q[2] - 4, q[3] - 4, g, {"toon": 2, "lijn": false, "glad": true, "hoek": q[4]})
	t.ov(0, -23, 22, 21, g, {"toon": 1, "bol": true})
	for q: Array in [[[0, -43], [-1, -36]], [[-18, -26], [-13, -20]], [[17, -30], [13, -24]], [[-12, -38], [-9, -33]]]: t.st(q, 1.2, [g[0]], PLAT)
	t.bk(-9, -26, 9, -2, Palet.HOUT, {"rond": 8, "toon": 4})
	if k == 0:
		t.bk(-7, -24, 7, -2, Palet.ROOD, {"rond": 6, "toon": 2})
		t.ov(4, -12, 1.4, 1.4, Palet.GEEL, {"toon": 1})
		t.ov(0, -18, 2.6, 2.6, Palet.GEEL, {"toon": 0})
	else:
		t.bk(-7, -24, 7, -2, [Palet.HOUT[6]], {"rond": 6, "toon": 0, "glad": true, "lijn": false})
		t.vh([[8, -24], [17, -27], [17, -1], [8, -3]], Palet.ROOD, {"toon": 2})
		t.ov(14, -12, 1.2, 1.4, Palet.GEEL, {"toon": 1})
		t.slinger([[-2, -6], [-10, -10], [-17, -14 if k == 1 else -20]], 3, g, {"toon": 2})      # het blad dat zwaait
		t.ov(-20, [-19, -27][k - 1], 7, 4.6, g, {"toon": 1, "hoek": [-70, -20][k - 1]})
		_oog(t, -4, -16, 2)
		_oog(t, 2, -16, 2)
	t.st([[-15, -1], [15, -1]], 2.4, Palet.STEEN, {"toon": 2})

## 0 = binnen, 1 = twee ogen, 2 = helemaal uit zijn huis.
static func slak_na(t: Penseel, k: int) -> void:
	var l: Array = Palet.ZAND
	var h: Array = Palet.HERFST
	if k == 2:
		t.slinger([[-30, -4], [0, -5], [24, -6], [31, -18], [31, -25]], 11, l, {"toon": 2})
		for q: Array in [[27, -30, 24, -45], [35, -30, 39, -44]]:
			t.st([[q[0], q[1]], [q[2], q[3]]], 2.6, l, {"toon": 2})
			t.ov(q[2], q[3] - 2, 4, 4, WIT, {"toon": 0, "glad": true})
			_oog(t, q[2] - 1, q[3] - 3, 2)
		t.stip([[34, -21], [35, -20], [36, -20], [37, -21]], OOG)
		t.ov(29, -20, 2.4, 1.6, [Palet.ROZE[2]], PLAT)
	else:
		t.bk(-26, -7, 24, 0, l, {"rond": 4, "toon": 3})
	t.ov(-3, -26, 25, 24, h, {"toon": 2, "bol": true})
	for q: Array in [[18, 17, 3.4], [11, 10.4, 3.2], [4.4, 4.2, 3.4]]: t.ring(-3, -25, q[0], q[1], q[2] * 0.6, [h[4]], {"lijn": false, "glad": true, "toon": 0})
	t.ov(4, -40, 5, 2.6, [h[0]], {"lijn": false, "glad": true, "toon": 0, "hoek": 30})
	if k < 2:
		t.ov(20, -10, 9, 9, [Palet.HOUT[6]], {"toon": 0, "glad": true})
	if k == 1: for x: int in [16, 24]:
		t.ov(x, -11, 3.4, 3.8, WIT, {"toon": 0, "glad": true})
		_oog(t, x, -12, 2)
	t.bk(-12, -57, -2, -46, Palet.BAKSTEEN, {"toon": 2, "hoek": -8})                # er staat een schoorsteentje op
	t.bk(-14, -59, 0, -55, Palet.BAKSTEEN, {"toon": 1, "hoek": -8})

# ------------------------------------------------------------------ bank

## De bak staat vol water; Brom zit ertussen (zijn eigen plaat), en `bankvoor` komt voor hem.
static func bank_voor(t: Penseel, k: int) -> void:
	t.ov(0, -27, 40, 8, Palet.HOUT, {"toon": 4})
	t.ov(0, -26, 36, 6, Palet.WATER, {"toon": 2 + k, "glad": true})

static func bankvoor(t: Penseel, _k: int) -> void:
	t.vh([[-40, -26], [-28, -21], [0, -19], [28, -21], [40, -26], [35, -3], [20, 0], [-20, 0], [-35, -3]], Palet.HOUT, {"toon": 2})
	for x: int in [-26, -13, 0, 13, 26]: t.st([[x, -20], [x * 0.9, -1]], 1, [Palet.HOUT[4]], PLAT)
	t.slinger([[-39, -14], [-20, -9], [0, -8], [20, -9], [38, -14]], 3.4, Palet.STEEN, {"toon": 3})

static func poten(t: Penseel, _k: int) -> void:                           # die steken eruit
	for s: int in [-1, 1]:
		t.slinger([[s * 20, -24], [s * 27, -37]], 11, Palet.HOUT, {"toon": 4})
		t.ov(s * 29, -42, 9, 8, Palet.HOUT, {"toon": 4, "bol": true})
		t.ov(s * 29, -40, 4, 3.4, [Palet.HOUT[1]], PLAT)
		for j in 3: t.ov(s * 29 - 5 + j * 5, -46 - (j % 2), 1.8, 1.8, [Palet.HOUT[1]], PLAT)

## 1 = hij buigt door.
static func bank_na(t: Penseel, k: int) -> void:
	var d := k * 5.0
	for s: int in [-1, 1]:
		t.st([[s * 36, 0], [s * 34, -46]], 5, Palet.HOUT, {"toon": 4})
		t.st([[s * 26, 0], [s * 28, -18]], 4, Palet.HOUT, {"toon": 5})
	for y: int in [-43, -33]: t.slinger([[-40, y], [0, y + d * 0.6], [40, y]], 7, Palet.HOUT, {"toon": 2})
	t.slinger([[-45, -19], [0, -19 + d], [45, -19]], 7, Palet.HOUT, {"toon": 1})

# ------------------------------------------------------------------ druif

static func _taart(t: Penseel) -> void:
	t.st([[0, -2], [0, -12]], 7, WIT, {"toon": 2})
	t.ov(0, -2, 15, 3, WIT, {"toon": 2})
	t.ov(0, -13, 34, 5, WIT, {"toon": 1})
	t.bk(-27, -33, 27, -14, Palet.ZAND, {"rond": 3, "toon": 3})
	t.st([[-27, -22], [27, -22]], 3, Palet.ROZE, {"op": true, "toon": 3, "glad": true})
	t.ov(0, -14, 27, 4, Palet.ZAND, {"toon": 3, "lijn": false, "glad": true})
	t.ov(0, -34, 28, 6, WIT, {"toon": 1})
	for i in 7: t.ov(-24 + i * 8, -30 + [2, 4, 1, 5, 3, 4, 1][i] * 0.7, 4.4, 5, WIT, {"toon": 1, "lijn": false, "glad": true})
	t.ov(0, -35, 25, 4.4, WIT, {"toon": 0, "lijn": false, "glad": true})

static func _druifje(t: Penseel, x: float, y: float) -> void:
	t.slinger([[x, y - 18], [x + 1, y - 23], [x + 5, y - 25]], 2, Palet.HOUT, {"toon": 4})
	t.ov(x - 6, y - 20, 6, 3, Palet.LOOF, {"toon": 2, "hoek": 20})
	for q: Array in [[-5, -14], [5, -14], [0, -15], [-3, -8], [4, -8], [0, -3]]: t.ov(x + q[0], y + q[1], 4.6, 4.6, Palet.LILA, {"toon": 3, "bol": true})

## Een duif van opzij, met de snavel naar rechts (kant 1) of links (-1).
static func _duif(t: Penseel, x: float, y: float, s: int, bol: bool) -> void:
	for p: int in [-3, 4]: t.st([[x + p, y - 4], [x + p, y]], 1.8, Palet.ROZE, {"toon": 4})
	t.vh([[x - s * 8, y - 12], [x - s * 25, y - 11], [x - s * 25, y - 6], [x - s * 8, y - 5]], GRIJS, {"toon": 3})
	t.ov(x, y - 12, 14, 9.4 + (1.6 if bol else 0.0), GRIJS, {"toon": 1, "bol": true, "hoek": -14 * s})
	t.ov(x + s * 10, y - 20, 6.6 + (2.0 if bol else 0.0), 9, [Palet.MINT[1], Palet.MINT[2], Palet.LILA[2], Palet.LILA[3]], {"toon": 1 if bol else 2, "bol": true})
	t.ov(x + s * 12, y - 29, 6.4, 6.2, GRIJS, {"toon": 1})
	t.vh([[x + s * 17, y - 31], [x + s * 24, y - 28], [x + s * 17, y - 26.6]], Palet.GEEL, {"toon": 3})
	t.ov(x - s * 4, y - 13, 9, 5, GRIJS, {"toon": 2, "hoek": -10 * s})
	t.st([[x - s * 10, y - 10], [x + s, y - 9]], 1.6, [GRIJS[4]], PLAT)
	if bol: _dicht(t, int(x + s * 13) - 1, int(y - 30))
	else: _oog(t, int(x + s * 13), int(y - 32), 2)

static func druif_voor(t: Penseel, k: int) -> void:
	_taart(t)
	_duif(t, -2, -37, -1, k == 1)

## 1 = de druif is weg, en er zit een deuk in de room.
static func druif_na(t: Penseel, k: int) -> void:
	_taart(t)
	if k == 0: _druifje(t, 0, -36)
	else:
		t.ov(0, -36, 9, 2.4, WIT, {"toon": 3, "lijn": false, "glad": true})
		for q: Array in [[-15, -37], [15, -36], [9, -32]]: t.ov(q[0], q[1], 1.4, 1, [Palet.LILA[2]], PLAT)

## Hij stapt weg, met de tros in zijn snavel.
static func duif(t: Penseel, k: int) -> void:
	_duif(t, 0, -k * 2, 1, false)
	_druifje(t, 27, -6 - k * 2)

static func duifleeg(t: Penseel, k: int) -> void: _duif(t, 0, -k * 2, 1, false)

# ------------------------------------------------------------------ muis

## De tas waar Komma in woont; hij steekt er zelf bovenuit.
static func muis_voor(t: Penseel, _k: int) -> void:
	var r: Array = Palet.HOUT
	t.slinger([[24, -20], [37, -22], [40, -8], [34, -1]], 3.6, r, {"toon": 4})
	t.vh([[-24, -23], [24, -23], [28, -5], [23, 0], [-23, 0], [-28, -5]], r, {"toon": 2})
	t.bk(-26, -27, 26, -20, r, {"rond": 3, "toon": 1})
	t.vh([[-13, -15], [13, -15], [13, -4], [-13, -4]], r, {"toon": 1})
	t.st([[-13, -11], [13, -11]], 1, [r[4]], PLAT)
	t.bk(-3, -14, 3, -8, Palet.GEEL, {"rond": 1, "toon": 2})
	for i in 11: t.stip([[-21 + i * 4, -2], [-20 + i * 4, -2]], r[0])

static func vleugel(t: Penseel, k: int) -> void:
	for s: int in [-1, 1]:
		var p: Array = [[s * 8, -25], [s * 20, -37], [s * 31, -41], [s * 33, -33], [s * 28, -28], [s * 29, -23], [s * 21, -22], [s * 10, -18]] if k == 0 else [[s * 8, -25], [s * 20, -23], [s * 32, -17], [s * 31, -11], [s * 25, -11], [s * 24, -6], [s * 16, -11], [s * 9, -18]]
		t.vh(p, Palet.AARDE, {"toon": 2})
		t.st([[p[1][0], p[1][1] + 6], [p[3][0] - s * 6, p[3][1]]], 2, [Palet.AARDE[0]], {"op": true, "glad": true, "toon": 0})

static func snavel(t: Penseel, _k: int) -> void:
	t.vh([[-3, -4], [8, 0], [-3, 1]], Palet.GEEL, {"toon": 3})
	t.vh([[-3, 1], [6, 1], [-3, 4]], Palet.GEEL, {"toon": 4})

# ------------------------------------------------------------------ zeep

static func _teil(t: Penseel) -> void:
	for s: int in [-1, 1]: t.ring(s * 37, -20, 5, 5, 2, GRIJS, {"toon": 3})
	t.vh([[-36, -26], [36, -26], [29, -1], [24, 0], [-24, 0], [-29, -1]], GRIJS, {"toon": 1})
	t.st([[-33, -14], [33, -14]], 1.2, [GRIJS[3]], PLAT)
	t.st([[-31, -11], [31, -11]], 1.2, [GRIJS[0]], PLAT)

## Er slaat een golf uit de teil, met een bootje erop.
static func zeep_voor(t: Penseel, k: int) -> void:
	var z: Array = Palet.ZEE
	var x: float = [-6.0, 0.0, 6.0][k]
	t.vh([[-34, -24], [-32, -40], [-20 + x, -46 - k], [-10 + x, -40], [4 + x, -42], [18, -52 + k * 2], [32, -54 + k * 2], [42, -46], [36, -46], [31, -40], [35, -24]], z, {"toon": 2})
	t.slinger([[-32, -38], [-20 + x, -45 - k], [-10 + x, -39], [4 + x, -41], [18, -51 + k * 2], [32, -53 + k * 2], [42, -46]], 3, [z[0]], {"toon": 0, "glad": true})
	t.slinger([[-28, -31], [-14, -35], [0, -31], [16, -38], [28, -40]], 1.6, [z[1]], PLAT)
	for q: Array in [[44, -38], [40, -33], [-40, -34], [46, -52]]: t.ov(q[0], q[1] + k * 2, 1.8, 2.4, z, {"toon": 1})
	var d := Vector2(-15 + x, -45 - k)
	t.st([[d.x, d.y - 2], [d.x, d.y - 24]], 1.8, Palet.HOUT, {"toon": 4})
	t.vh([[d.x + 2, d.y - 23], [d.x + 14, d.y - 7], [d.x + 2, d.y - 7]], WIT, {"toon": 1})
	t.vh([[d.x - 2, d.y - 19], [d.x - 9, d.y - 7], [d.x - 2, d.y - 7]], Palet.ROZE, {"toon": 1})
	t.vh([[d.x - 13, d.y - 5], [d.x + 15, d.y - 5], [d.x + 9, d.y + 3], [d.x - 8, d.y + 3]], Palet.ROOD, {"toon": 2})
	_teil(t)

static func zeep_na(t: Penseel, k: int) -> void:
	for q: Array in [[-24, -28, 11], [-9, -32, 13], [9, -30, 12], [25, -28, 10], [1, -38, 9]]: t.ov(q[0], q[1] - (k if int(q[0]) % 2 else 0), q[2], q[2] * 0.8, WIT, {"toon": 1, "bol": true})
	for q: Array in [[-30, -39, 5], [18, -43, 6], [-14, -48, 4], [33, -41, 3.4]]: _bel(t, q[0], q[1] - k, q[2])
	_teil(t)

static func _bel(t: Penseel, x: float, y: float, r: float) -> void:
	t.ov(x, y, r, r, [Color(Palet.WATER[1], 0.45)], {"toon": 0, "glad": true, "lijn": false})
	t.ring(x, y, r, r, 1.2, [Palet.BLAUW[2]], PLAT)
	t.ring(x, y, r - 1.2, r - 1.2, 1.2, [Palet.ROZE[1]], PLAT.merged({"van": 20, "tot": 130}))
	t.ov(x + r * 0.4, y - r * 0.45, r * 0.24, r * 0.2, [Color.WHITE], PLAT)

static func bel(t: Penseel, _k: int) -> void: _bel(t, 0, -5, 5)

static func belvis(t: Penseel, k: int) -> void:
	_bel(t, 0, -16, 16)
	t.vh([[-4, -15], [-11, -21 + k * 2], [-11, -9 - k * 2]], Palet.HERFST, {"toon": 2})
	t.ov(2, -15, 8, 5.4, Palet.HERFST, {"toon": 1, "bol": true})
	_oog(t, 5, -17, 2)

# ------------------------------------------------------------------ de twee borden uit het verhaal

## Een stoof met een kussen waar pas nog iemand zat.
static func bril_voor(t: Penseel, _k: int) -> void:
	for x: int in [-20, 16]: t.bk(x, -5, x + 5, 0, Palet.HOUT, {"toon": 4})
	t.bk(-24, -22, 24, -4, Palet.HOUT, {"rond": 2, "toon": 2})
	for x: int in [-15, 0, 15]: t.ov(x, -13, 3, 3, [Palet.HOUT[5]], PLAT)
	t.vh([[-26, -24], [-28, -33], [-18, -37], [-7, -33], [7, -33], [18, -37], [28, -33], [26, -24]], Palet.LILA, {"toon": 2})
	t.slinger([[-13, -31], [0, -28], [13, -31]], 1.4, [Palet.LILA[4]], PLAT)
	for s: int in [-1, 1]: t.ov(s * 27, -27, 3, 3, Palet.GEEL, {"toon": 2})

## Hij staat op zijn eigen pootjes; op tel 1 zakt hij door.
static func bril_na(t: Penseel, k: int) -> void:
	var y := -24.0 + k * 5
	for s: int in [-1, 1]:
		t.st([[s * 27, y], [s * (31 + k * 3), -8], [s * 28, 0]], 3, Palet.ROOD, {"toon": 3})
		t.st([[s * 28, 0], [s * 33, 0]], 3, Palet.ROOD, {"toon": 3})
		t.ov(s * 15, y, 13, 12, Palet.ROOD, {"toon": 2})
		t.ov(s * 15, y, 9.6, 8.8, [Palet.WATER[0]], {"toon": 0, "glad": true})
		t.st([[s * 15 + 1, y - 5], [s * 15 + 5, y - 1]], 1.6, [Color.WHITE], PLAT)
	t.st([[-3, y - 2], [3, y - 2]], 3, Palet.ROOD, {"toon": 2})

## Een bot: plat, met twee ogen aan een kant. Op tel 1 knippert hij en klapt zijn staart.
static func boot_voor(t: Penseel, k: int) -> void:
	var r: Array = Palet.AARDE
	t.vh([[24, -9], [42, -18 - k * 6], [44, -9 - k * 5], [40, -2 - k * 3]], r, {"toon": 1})
	t.ov(0, -8, 33, 8, r, {"toon": 0})
	t.ov(-2, -9, 27, 6.4, r, {"toon": 1, "bol": true})
	for q: Array in [[4, -11], [13, -8], [-4, -6], [19, -11], [8, -5]]: t.ov(q[0], q[1], 2, 1.2, [r[3]], PLAT)
	for x: int in [-22, -12]:
		t.ov(x, -16, 4, 4, r, {"toon": 0})
		if k == 0: _oog(t, x - 1, -17)
		else: _dicht(t, x - 1, -16)
	t.stip([[-32, -8], [-31, -7], [-30, -7], [-29, -6]], OOG)

## De boot van Roest, op het karretje waar hij die nacht mee op de markt staat: rood, wit en blauw. Op tel 1 hobbelt hij.
static func boot_na(t: Penseel, k: int) -> void:
	var s: float = [-1.0, 1.0][k]
	t.st([[0, -22], [s * 2, -76]], 3, Palet.HOUT, {"toon": 4})
	t.vh([[3 + s * 2, -73], [31 + s * 3, -31], [3, -28]], WIT, {"toon": 1})
	t.vh([[-3 + s * 2, -67], [-24 + s * 3, -31], [-3, -28]], Palet.BLAUW, {"toon": 1})
	t.vh([[s * 2, -82], [s * 2 + 12, -79], [s * 2, -75]], Palet.ROOD, {"toon": 2})
	t.vh([[-36, -26 - s], [38, -26 + s], [28, -9], [-25, -9]], Palet.BLAUW, {"toon": 2})
	t.st([[-34, -21 - s], [36, -21 + s]], 3, WIT, {"toon": 1, "lijn": false})
	t.st([[-36, -25 - s], [38, -25 + s]], 3.4, Palet.ROOD, {"toon": 2, "lijn": false})
	t.st([[-30, -8], [31, -8]], 3, Palet.HOUT, {"toon": 3})
	for x: int in [-19, 21]:
		t.ov(x, -7, 7.4, 7.4, Palet.HOUT, {"toon": 4})
		t.ov(x, -7, 2.6, 2.6, Palet.HOUT, {"toon": 1})
		t.st([[x - 5 * s, -7 - 4], [x + 5 * s, -7 + 4]], 1.4, [Palet.HOUT[1]], PLAT)

# ------------------------------------------------------------------ poef

static func wolk(t: Penseel, k: int) -> void:
	var r: float = [9.0, 13.0, 10.0][k]
	var ver: float = [9.0, 21.0, 31.0][k]
	if k < 2: t.ov(0, -30, 15 + k * 4, 13 + k * 4, WIT, {"toon": 1})
	for i in 8:
		var a := TAU * i / 8.0 + k * 0.3
		t.ov(cos(a) * ver, -30 + sin(a) * ver * 0.8, r * [1.0, 0.75][i % 2] * (1.0 if k < 2 else 0.5), r * [1.0, 0.75][i % 2] * (0.9 if k < 2 else 0.45), WIT, {"toon": 1, "bol": k == 1})
