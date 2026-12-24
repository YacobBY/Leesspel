# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klaverdal in het klein, voor de titel: een speelgoeddal van huisjes, bomen, schaapjes en de molen. En drie lekkere of lieve dingen
## voor het slotfeest op het strand. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const OOG := Color("#4A3F47")
const NAAF := 41                      ## zo hoog zit het midden van de wieken

static func tabel() -> Dictionary:
	return {"mini_molen": molen, "mini_wieken": wieken, "mini_huis": huis, "mini_kerk": kerk, "mini_boom": boom, "mini_schoof": schoof, "mini_den": den, "mini_toren": toren,
		"mini_schaap": schaap, "mini_boot": boot, "mini_brug": brug, "mini_put": put, "mini_kraam": kraam, "mini_rook": rook, "mini_wolk": wolk, "mini_eend": eend,
		"soeppan": soeppan, "postnest": postnest, "taarttafel": taarttafel}

# ------------------------------------------------------------------ het dal

static func _ring(v: Array, y: int, r: float, dik: float, f: Callable) -> void:
	var n := ceili(r)
	for x in range(-n, n + 1):
		for z in range(-n, n + 1):
			var in_ := maxf(absf(x), absf(z)) <= r and absf(x) + absf(z) <= r * 1.42
			var k := r - dik
			if in_ and not (maxf(absf(x), absf(z)) <= k and absf(x) + absf(z) <= k * 1.42): v.append({"x": x, "y": y, "z": z, "k": f.call(x, z)})

static func molen(_p := {}) -> Array:
	var v: Array = []
	for y in 15:
		_ring(v, y, lerpf(9.4, 8.4, y / 14.0), 1.8, func(x: int, z: int) -> Color:
			var a := z if absi(x) > absi(z) else x
			return Palet.STEEN[2] if y < 2 else Palet.BAKSTEEN[2 if posmod(a + (y / 2 % 2) * 2, 5) == 0 else 1 if Ruis.punt(a, y / 2, 5) < 0.4 else 0])
	for y in range(15, 38):
		_ring(v, y, lerpf(7.6, 5.0, (y - 15) / 22.0), 1.8, func(x: int, z: int) -> Color:
			var laag := posmod(y, 5)
			return HOUT[2] if laag == 0 else HOUT[0] if laag == 4 else HOUT[1] if Ruis.punt((z - x) >> 1, y / 5, 8) < 0.35 else HOUT[0].lerp(HOUT[1], 0.5))
	for y in [14, 15]: _ring(v, y, 11.6, 4.6, func(x: int, z: int) -> Color: return HOUT[4] if y == 14 else HOUT[2 if (x + z + 60) % 4 else 3])
	_ring(v, 18, 11.6, 1.0, func(_x: int, _z: int) -> Color: return WIT[0])
	for y in [16, 17]:
		var n := v.size()
		_ring(v, y, 11.6, 1.0, func(x: int, z: int) -> Color: return WIT[1] if posmod(x - z, 4) == 0 else Color.TRANSPARENT)
		for i in range(v.size() - 1, n - 1, -1): if v[i]["k"].a == 0.0: v.remove_at(i)
	var m := v.size()
	Vorm.ell(v, -0.4, 38, 0, 7.6, 7.4, 6.2, Palet.DAKPAN[1], {"e": 2.3, "ymin": 37})
	for i in range(m, v.size()):
		var q: Dictionary = v[i]
		if q["y"] <= 38: q["k"] = WIT[1]
		elif posmod(int(q["y"]) + int(q["x"]) / 4 % 2, 3) == 0: q["k"] = Palet.DAKPAN[2]
		elif Ruis.punt((int(q["x"]) + int(q["z"])) >> 1, int(q["y"]) / 3, 2) < 0.3: q["k"] = Palet.DAKPAN[0]
	Vorm.bx(v, 6, NAAF - 2, -2, 3, 5, 5, WIT[1])
	# deur en ramen
	Vorm.bx(v, 9, 0, -4, 1, 11, 8, WIT[1])
	Vorm.bx(v, 9, 0, -3, 2, 10, 6, Palet.MINT[3])
	Vorm.bx(v, 11, 6, -1, 1, 3, 3, Palet.LICHT)
	for y in [21, 29]: Vorm.bx(v, 6, y, -2, 2, 5, 4, WIT[0])
	for y in [22, 30]: Vorm.bx(v, 8, y, -1, 1, 3, 2, Palet.LICHT)
	Vorm.bx(v, -2, 23, 6, 4, 5, 2, WIT[0])
	Vorm.bx(v, -1, 24, 8, 2, 3, 1, Palet.LICHT)
	return v

## De wieken in het vlak x = 0, voetpunt op de naaf; acht beeldjes voor een kwartslag, of `stand` in graden.
static func wieken(p := {}) -> Array:
	var v: Array = []
	var lang := 21
	var hoek := deg_to_rad(float(p.get("stand", 8.0 + 11.25 * int(p.get("beeld", 0)))))
	var al := {}
	for w in 4:
		var h := hoek + w * PI / 2.0
		var u := Vector2(-cos(h), sin(h))
		var m := Vector2(sin(h), cos(h))
		for a2 in lang * 2 + 1:
			var a := a2 / 2.0
			for b2 in range(-12, 3):
				var b := b2 / 2.0
				var k = null
				var rang := 0
				if absf(b) <= 0.6:
					k = HOUT[5]
					rang = 3
				elif a >= 5.0 and b < 0.0 and b >= -5.6:
					if b < -5.0 or fposmod(a - 5.0, 5.4) < 0.6 or a > lang - 0.6:
						k = HOUT[4]
						rang = 2
					else: k = Palet.ROOD[1] if a > lang - 5.4 else WIT[0]
				if k == null: continue
				var q := u * a + m * b
				var c := Vector2i(roundi(q.x), roundi(q.y))
				if al.has(c) and al[c][1] >= rang: continue
				al[c] = [k, rang]
	for c in al: v.append({"x": 0, "y": c.y, "z": c.x, "k": al[c][0]})
	Vorm.bx(v, 0, -1, -1, 2, 3, 3, Palet.GEEL[2])
	return v

const MUUR := {"creme": Palet.PLEISTER[0], "roze": Palet.ROZE[1], "mint": Palet.MINT[1], "blauw": Palet.BLAUW[1], "geel": Palet.GEEL[1], "lila": Palet.LILA[1], "rood": Palet.BAKSTEEN[1]}
const DAK := {"rood": Palet.DAKPAN, "blauw": Palet.BLAUW, "steen": Palet.BAKSTEEN, "lila": Palet.LILA}

## Een huisje met een puntdak. b (langs x), d (langs z), h (muur), muur, dak, nok ("x" of "z"), luifel (een kleur), schoorsteen.
static func huis(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("b", 10))
	var d := int(p.get("d", 9))
	var h := int(p.get("h", 9))
	var muur: Color = MUUR[p.get("muur", "creme")]
	var dak: Array = DAK[p.get("dak", "rood")]
	var x0 := -b / 2
	var z0 := -d / 2
	Vorm.bx(v, x0, 0, z0, b, h, d, muur)
	Vorm.verf(v, x0, x0 + b, 0, 0, z0, z0 + d, Palet.STEEN[2])
	var langs_x: bool = p.get("nok", "x") == "x"
	var half := (d if langs_x else b) / 2.0
	for j in ceili(half) + 1:
		var r := half - j + 0.5
		for a in range(-ceili(half) - 1, ceili(half) + 2):
			if absf(a + (0.5 if (d if langs_x else b) % 2 == 0 else 0.0)) > r + 0.6: continue
			var buiten := absf(a + (0.5 if (d if langs_x else b) % 2 == 0 else 0.0)) > r - 0.6
			var lang := (b if langs_x else d)
			for i in range(-1, lang + 1):
				var rand := i == -1 or i == lang
				if rand and not buiten: continue
				var k: Color = (dak[1] if (i + j) % 4 else dak[2]) if buiten else muur
				if langs_x: v.append({"x": x0 + i, "y": h + j, "z": a, "k": k})
				else: v.append({"x": a, "y": h + j, "z": z0 + i, "k": k})
	# een deur en ramen op de rechterkant, een raam links
	Vorm.verf(v, x0 + b - 1, x0 + b - 1, 1, 5, z0 + 1, z0 + 3, Palet.MINT[4] if p.get("muur") != "mint" else Palet.ROOD[2])
	if d >= 8: Vorm.verf(v, x0 + b - 1, x0 + b - 1, 3, 5, z0 + d - 4, z0 + d - 2, Palet.LICHT)
	for x in range(x0 + 1, x0 + b - 2, 4): Vorm.verf(v, x, x + 1, 3, 5, z0 + d - 1, z0 + d - 1, Palet.LICHT)
	if p.has("luifel"):
		for z in range(z0, z0 + d): Vorm.bx(v, x0 + b, 6, z, 3, 1, 1, Palet.ROZE[2] if posmod(z, 2) else WIT[0])
	if p.get("schoorsteen", false):
		Vorm.bx(v, x0 + 2, h + 1, z0 + 2, 2, int(half) + 3, 2, Palet.BAKSTEEN[2])
		Vorm.bx(v, x0 + 2, h + int(half) + 4, z0 + 2, 2, 1, 2, Palet.STEEN[1])
	return v

static func kerk(_p := {}) -> Array:
	var v := huis({"b": 15, "d": 9, "h": 9, "muur": "creme", "dak": "blauw"})
	Vorm.bx(v, 7, 0, -4, 7, 21, 7, Palet.STEEN[0])
	Vorm.verf(v, 13, 13, 1, 6, -2, 0, HOUT[4])
	Vorm.verf(v, 13, 13, 14, 17, -2, 0, Palet.LICHT)
	Vorm.verf(v, 9, 11, 14, 17, 2, 2, Palet.LICHT)
	Vorm.bx(v, 6, 21, -5, 9, 1, 9, WIT[1])
	for j in 12:
		var r := 4.0 - j * 0.34
		for x in range(-4, 5):
			for z in range(-4, 5):
				if absf(x) <= r and absf(z) <= r: v.append({"x": 10 + x, "y": 22 + j, "z": z - 1, "k": Palet.BLAUW[3 if (j + x) % 3 == 0 else 2]})
	Vorm.bx(v, 10, 34, -1, 1, 3, 1, Palet.GEEL[3])
	return v

## r = straal, kleur = rij uit het palet (loof, bloesem, appel).
static func boom(p := {}) -> Array:
	var v: Array = []
	var r: float = p.get("r", 6.0)
	var soort: String = p.get("kleur", "loof")
	Vorm.cil(v, 0, 0, 0, 1.0 if r < 6.0 else 1.5, int(r), HOUT[4])
	var n := v.size()
	Vorm.loof(v, 0, r * 1.5, 0, r, r * 0.95, r, Palet.BLOESEM if soort == "bloesem" else Palet.WILG if soort == "geel" else GOUD if soort == "goud" else Palet.LOOF, {"zaad": int(p.get("zaad", 1))})
	if soort == "appel":
		for i in range(n, v.size()):
			if Ruis.punt(int(v[i]["x"]) * 5 + int(v[i]["y"]), int(v[i]["z"]), 4) < 0.05: v[i]["k"] = Palet.ROOD[2]
	return v

## Een boom die al een beetje geel wordt.
const GOUD := [Color("#F6EBA0"), Color("#EBD87C"), Color("#D9C467"), Color("#BFB05C"), Color("#9B9A5A"), Color("#7C8558"), Color("#667552")]

## Een schoof koren: een bos halmen, smal in het midden waar het touw zit, met de aren naar buiten.
static func schoof(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var h := int(round(11.0 * m))
	for y in h:
		var t := float(y) / (h - 1)
		var r := (3.1 - 2.6 * t if t < 0.55 else 1.7 + 3.2 * (t - 0.55)) * m
		for x in range(-ceili(r), ceili(r) + 1):
			for z in range(-ceili(r), ceili(r) + 1):
				if Vector2(x, z).length() > r or t > 0.72 and Ruis.punt(x, z, int(p.get("zaad", 1)) + 9) < (t - 0.72) * 2.6: continue      # de aren staan niet allemaal even hoog
				var s := Ruis.punt(x * 5 + z * 3, y / 3, int(p.get("zaad", 1)))
				v.append({"x": x, "y": y, "z": z, "k": Palet.ROOD[2] if absf(t - 0.55) < 0.05 else Palet.GEEL[1 if s < 0.4 else 2 if s < 0.8 else 3] if t > 0.62 else Palet.GEEL[2 if s < 0.55 else 3]})
	return v

static func den(p := {}) -> Array:
	var v: Array = []
	var h: int = int(p.get("h", 20))
	Vorm.cil(v, 0, 0, 0, 0.8, 3, HOUT[4])
	for y in h:
		var t := float(y) / h
		var r := (1.0 - t) * h * 0.27 + (1.0 - fposmod(t * 4.0, 1.0)) * 1.4 - 0.3
		for x in range(-ceili(r), ceili(r) + 1):
			for z in range(-ceili(r), ceili(r) + 1):
				if Vector2(x, z).length() <= r: v.append({"x": x, "y": y + 3, "z": z, "k": Palet.NAALD[clampi(1 + int(Ruis.punt(x * 3 + z, y, int(p.get("zaad", 1))) * 2.4) + (1 if fposmod(t * 4.0, 1.0) < 0.25 else 0), 0, 4)]})
	return v

## De vuurtoren, rood met wit. beeld 1 = de lamp aan.
static func toren(p := {}) -> Array:
	var v: Array = []
	for y in 26: Vorm.cil(v, 0, y, 0, lerpf(4.6, 3.1, y / 25.0), 1, Palet.ROOD[1] if (y / 5) % 2 else WIT[0])
	Vorm.cil(v, 0, 26, 0, 4.4, 1, Palet.STEEN[4])
	Vorm.cil(v, 0, 27, 0, 2.4, 4, Palet.LICHT if int(p.get("beeld", 0)) == 1 else Palet.GEEL[1])
	for j in 4: Vorm.cil(v, 0, 31 + j, 0, 3.4 - j, 1, Palet.ROOD[2])
	Vorm.verf(v, 3, 5, 0, 5, -1, 1, Palet.MINT[4])
	return v

## 0 graast, 1 kijkt op, 2 springt, 3 slaapt.
static func schaap(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	if k == 3:
		Vorm.ell(v, 0, 2, 0, 3.8, 2.4, 2.9, WIT[0], {"e": 2.3, "ymin": 0})
		Vorm.bx(v, 3, 1, -1, 3, 3, 3, Color("#7E6C76"))
		Vorm.bx(v, 3, 4, -1, 2, 1, 3, WIT[0])
		return v
	var y := 3 if k == 2 else 0
	for q in [[-2, -1], [-2, 1], [2, -1], [2, 1]]: Vorm.bx(v, q[0], y, q[1], 1, 2, 1, OOG)
	Vorm.ell(v, 0, y + 4, 0, 3.6, 2.7, 2.7, WIT[0], {"e": 2.3})
	var ky := y + (3 if k == 0 else 6)
	Vorm.bx(v, 3, ky, -1, 3, 3, 3, Color("#7E6C76"))
	Vorm.bx(v, 3, ky + 3, -1, 2, 1, 3, WIT[0])
	return v

static func boot(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -3, 0, -1, 6, 1, 3, Palet.ROOD[1])
	Vorm.bx(v, 3, 0, 0, 1, 1, 1, Palet.ROOD[1])
	Vorm.bx(v, 0, 1, 0, 1, 8, 1, HOUT[4])
	var bol := bool(p.get("bol", true))                # het zeil bol in de wind, of slap
	for y in range(2, 9):
		var w := (9 - y) / 2 + 1
		if bol: Vorm.bx(v, 1, y, 0, w, 1, 1, WIT[0])
		else: Vorm.bx(v, 1, y, 0, 1, 1, 1, WIT[1])
	return v

static func brug(_p := {}) -> Array:
	var v: Array = []
	for x in range(-8, 9):
		var y := int(3.4 * cos(x / 8.0 * PI / 2.0))
		Vorm.bx(v, x, y, -3, 1, 1, 6, HOUT[2 if x % 2 else 1])
		for z in [-3, 2]:
			if x % 4 == 0: Vorm.bx(v, x, y + 1, z, 1, 2, 1, WIT[1])
			Vorm.bx(v, x, y + 3, z, 1, 1, 1, WIT[0])
	return v

static func put(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.2, 3, Palet.STEEN[2])
	Vorm.cil(v, 0, 3, 0, 2.0, 1, Palet.WATER[4])
	for z in [-3, 3]: Vorm.bx(v, 0, 3, z, 1, 6, 1, HOUT[4])
	for j in 3: Vorm.bx(v, -3 + j, 9 + j, -4, 7 - 2 * j, 1, 9, Palet.DAKPAN[1])
	return v

static func kraam(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -3, 0, -4, 5, 4, 8, HOUT[2])
	for z in [-3, -1, 1, 3]: Vorm.bx(v, 0, 4, z, 2, 1, 1, [Palet.ROOD[1], Palet.GEEL[2], Palet.LOOF[3], Palet.HERFST[2]][(z + 3) / 2])
	for q in [[-4, -4], [-4, 4], [3, -4], [3, 4]]: Vorm.bx(v, q[0], 0, q[1], 1, 9, 1, HOUT[4])
	var k: Color = Palet.GEEL[2] if p.get("kleur", "geel") == "geel" else Palet.BLAUW[2]
	for z in range(-5, 6):
		for x in range(-5, 6): v.append({"x": x, "y": 9 + (2 if absi(x) < 2 else 1 if absi(x) < 4 else 0), "z": z, "k": k if posmod(z, 4) < 2 else WIT[0]})
	return v

## Rook uit een schoorsteen: zes beeldjes. `waait` = weg met de wind.
static func rook(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for i in 3:
		var t := fposmod((k + i * 2) / 6.0, 1.0)
		var r := 1.0 + 1.5 * sin(t * PI)
		if t > 0.86: r = 0.8
		var dx := t * 7.0 if p.get("waait", true) else sin(t * 5.0) * 0.8
		Vorm.ell(v, dx, 2 + t * 13.0, -dx, r, r, r, WIT[0 if t < 0.5 else 1])
	return v

## Een wolk met een platte onderkant, dezelfde vorm als plekbouw.wolk(), maar los: hij drijft.
static func wolk(p := {}) -> Art.Plaat:
	var breed := int(p.get("breed", 40))
	var z := int(p.get("zaad", 1))
	var img := Image.create_empty(breed + 12, breed / 2 + 2, false, Image.FORMAT_RGBA8)
	var bol: Array = []
	var n := 3 + breed / 14
	for i in n:
		var t := (i + 0.5) / n
		var r := breed * (0.10 + 0.13 * sin(t * PI) + 0.05 * Ruis.punt(i, 1, z))
		bol.append(Vector3(6 + breed * t, breed / 2.0 - r * 0.55, r))
	for y in breed / 2 + 1:
		for x in breed + 12:
			var beste := -9.0
			for q: Vector3 in bol: beste = maxf(beste, 1.0 - Vector2(x - q.x, (y - q.y) * 1.15).length() / q.z)
			if beste < 0.0: continue
			var schaduw := y > breed / 2 - 3 or (beste < 0.34 and y > breed / 3 and Ruis.punt(x / 3, y / 2, z) < 0.55)
			img.set_pixel(x, y, Color("#E3ECF6") if schaduw else Color.WHITE)
	return Art.Plaat.new(img, -breed / 2 - 6, -breed / 2)

static func eend(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -2, 0, -1, 4, 2, 3, WIT[0])
	Vorm.bx(v, 1, 2, -1, 2, 2, 2, WIT[0])
	Vorm.bx(v, 3, 2, 0, 1, 1, 1, Palet.HERFST[2])
	return v

# ------------------------------------------------------------------ het slotfeest

## Knols soep, voor het hele dal: een dikke pan boven een vuurtje. Vier beeldjes: de soep bubbelt.
static func soeppan(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for i in 9:
		var a := TAU * i / 9.0
		Vorm.ell(v, cos(a) * 9.5, 1, sin(a) * 9.5, 2.3, 2.0, 2.3, Palet.STEEN[2 if i % 2 else 3])
	for q in [[-5, 0, 5, 0], [0, -5, 0, 5], [-4, -4, 4, 4]]: Vorm.tak(v, Vector3(q[0], 1, q[1]), Vector3(q[2], 1, q[3]), 0.6, HOUT[4])
	for i in 6:
		var a := TAU * i / 6.0 + k
		Vorm.punt(v, roundi(cos(a) * 5.0), 1, roundi(sin(a) * 5.0), 2, 4 + (i + k) % 3, 2, [Palet.VUUR, Palet.LICHT_D, Palet.LICHT][(i + k) % 3])
	for y in 9: Vorm.cil(v, 0, 7 + y, 0, 7.4 + 1.6 * sin((y + 1) / 9.0 * PI), 1, Palet.BLAUW[3])
	Vorm.cil(v, 0, 16, 0, 8.4, 1, Palet.BLAUW[1])
	Vorm.cil(v, 0, 16, 0, 7.0, 1, Palet.HERFST[2])
	for q in [[-3, 2, 0], [2, -3, 1], [3, 3, 0], [-2, -4, 1], [0, 0, 0]]: Vorm.bx(v, q[0], 17, q[1], 2, 1, 2, Palet.HERFST[1] if q[2] else Palet.LOOF[2])
	var bel: Array = [[4, 0], [-1, 4], [0, -2], [-4, -1]][k]
	Vorm.bx(v, bel[0], 17, bel[1], 2, 2, 2, Palet.HERFST[0])
	for z in [-9, 9]: Vorm.bx(v, -2, 13, z, 4, 1, 1, Palet.BLAUW[4])
	Vorm.tak(v, Vector3(-3, 16, -3), Vector3(-6, 25, -9), 0.0, HOUT[1])
	Vorm.tak(v, Vector3(-2, 16, -3), Vector3(-5, 25, -9), 0.0, HOUT[3])
	return v

## Flaps oude posttas als nest: drie kleintjes kijken over de rand. Vier beeldjes: om de beurt gaat er een snavel open.
static func postnest(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	Vorm.ell(v, 0, 5, 0, 8.0, 6.4, 11.0, Palet.BLAUW[3], {"e": 3.0, "ymin": 0})
	for i in range(v.size() - 1, -1, -1): if v[i]["y"] > 8: v.remove_at(i)
	Vorm.verf(v, -9, 9, 8, 8, -12, 12, Palet.BLAUW[2])
	Vorm.bx(v, 7, 3, -3, 2, 4, 6, WIT[0])
	Vorm.verf(v, 8, 8, 4, 4, -2, 1, Palet.ROOD[2])
	Vorm.tak(v, Vector3(0, 8, -10), Vector3(-7, 1, -14), 0.6, HOUT[4])
	for i in 26:
		var a := TAU * i / 26.0
		Vorm.bx(v, roundi(cos(a) * 6.0), 8 + i % 2, roundi(sin(a) * 9.0), 2, 1, 2, Palet.GEEL[2 if i % 3 else 3])
	for i in 3:
		var z := -7 + i * 7
		var op := 1 if k == i else 0
		var n := v.size()
		Vorm.ell(v, 1, 12 + op, z, 3.0, 4.0, 2.9, Palet.GEEL[1])
		for q in [[4, 14, -1, 1], [4, 14, 1, 1]]: Vorm.oog(v, q[1] + op, z + q[2], 1, OOG, n)
		Vorm.bx(v, 4, 12 + op, z, 2, 1 + op, 1, Palet.HERFST[3])
		Vorm.bx(v, 1, 16 + op, z, 1, 1, 1, Palet.GEEL[3])
	return v

## Bols taart, in punten, op een lage tafel.
static func taarttafel(_p := {}) -> Array:
	var v: Array = []
	for q in [[-9, -9], [8, -9], [-9, 8], [8, 8]]: Vorm.bx(v, q[0], 0, q[1], 2, 6, 2, HOUT[4])
	Vorm.bx(v, -11, 6, -11, 22, 1, 22, WIT[0])
	for i in range(-11, 11):
		Vorm.bx(v, 10, 4, i, 1, 2, 1, WIT[0] if posmod(i, 4) < 2 else Palet.ROZE[1])
		Vorm.bx(v, i, 4, 10, 1, 2, 1, WIT[0] if posmod(i, 4) < 2 else Palet.ROZE[1])
	# drie lagen, met een punt eruit
	for laag in 3:
		var r := 7.6 - laag * 2.0
		for y in 5:
			var n := v.size()
			Vorm.cil(v, -1, 7 + laag * 5 + y, -1, r, 1, [Palet.HERFST[0], Palet.ROZE[1], Palet.HERFST[0], Palet.PLEISTER[0], Palet.ROZE[0]][y])
			if y == 4:
				for i in range(n, v.size()): if (int(v[i]["x"]) + int(v[i]["z"]) * 2 + 30) % 5 == 0: v[i]["k"] = [Palet.ROOD[1], Palet.MINT[2], Palet.LILA[2]][(int(v[i]["x"]) + 12) % 3]
	for i in range(v.size() - 1, -1, -1): if v[i]["y"] in range(7, 12) and v[i]["x"] > 0 and v[i]["z"] > 0 and v[i]["x"] + v[i]["z"] > 3: v.remove_at(i)
	Vorm.bx(v, -1, 22, -1, 1, 4, 1, Palet.ROOD[1])
	Vorm.bx(v, -1, 26, -1, 1, 2, 1, Palet.LICHT)
	return v
