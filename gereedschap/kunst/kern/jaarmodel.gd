# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen in herfst, winter en lente: blad en bloesem, sneeuw op alles wat de lucht ziet, ijspegels. Hoort bij kern/jaargetijde.gd (de
## schakelaar en de kleuren). plekbouw.gd en art.gd roepen model(), voxels() en plaat() aan; een plek hoeft er niets voor te doen.
## Onderaan staan rook(), ganzen(), neer() en bed(), voor erbij() in plekken/<id>/jaargetijden.gd.
const Jaar := preload("res://kern/jaargetijde.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

## Een ander model op dezelfde plek (het moet in de rechthoek van het oude passen): naam -> [naam, extra instellingen].
const _MODEL := {
	"herfst": {"tulpen": ["paddengroep", {"maat": 0.62}], "klaprozen": ["paddengroep", {"maat": 0.55, "kleur": "bruin"}], "lavendel": ["heide", {}], "bloempol": ["asterpol", {}],
		"zonnebloemen": ["dorre_zonnebloemen", {}]},
	"winter": {"tulpen": ["sneeuwpol", {}], "klaprozen": ["sneeuwpol", {}], "lavendel": ["sneeuwpol", {"hoog": 5}], "bloempol": ["sneeuwpol", {}], "zonnebloemen": ["dorre_zonnebloemen", {}],
		"paddenstoel": ["", {}], "paddengroep": ["", {}], "lelie": ["", {}], "kleine_paddo": ["", {}]},
	"lente": {"klaprozen": ["tulpen", {}], "lavendel": ["druifjes", {}], "bloempol": ["narcissen", {"n": 6, "straal": 3.6}], "zonnebloemen": ["tulpen", {"n": 9}], "paddenstoel": ["",
		{}], "paddengroep": ["narcissen", {}]},
}
const BOMEN := ["loofboom", "eik", "berk", "populier", "jongeboom", "struik", "bramen", "bosbes", "tak_voor", "heg", "appelboom", "mini_boom"]
const HALM := ["riet*", "lisdodde*", "helm*", "halmen*", "schoof*", "gras*", "wei_voor"]

static func model(naam: String, p: Dictionary) -> Array:
	if Jaar.nu == "" or Jaar.binnen: return [naam, p]
	var r: Dictionary = Jaar.regels.get("model", {})
	var m = r[naam] if r.has(naam) else _MODEL[Jaar.nu].get(naam)
	var q := p.duplicate()
	if m != null:
		if m[0] == "": return ["", {}]
		for k in ["kleur", "bloem", "maat", "n"]: q.erase(k)
		q.merge(m[1], true)
		return [m[0], q]
	if Jaar.nu == "winter" and naam == "loofboom" and Ruis.heel(int(p.get("zaad", 1)), 3, 7) % 2 == 0: return ["kaleboom", {"maat": float(p.get("maat", 1.0)) * 1.12, "zaad": p.get("zaad", 1)}]
	if Jaar.nu != "herfst":                                                    # vruchten zijn er alleen in de herfst
		if naam == "appelboom": q["n"] = 0
		elif naam == "loofboom": q.erase("vrucht")
	if p.has("bloem"):                                                         # een zomerbloem: asters, bessen of niets
		if Jaar.nu == "winter" or (naam == "lelie" and Jaar.nu == "herfst"): q.erase("bloem")
		elif Jaar.nu == "herfst": q["bloem"] = Palet.ROOD[2] if naam == "struik" else Palet.LILA[2]
	return [naam, q]

static func past(naam: String, lijst: Array) -> bool:
	for l: String in lijst:
		if naam == l or (l.ends_with("*") and naam.begins_with(l.left(-1))): return true
	return false

## Kleur voor kleur wisselen (REGELS.wissel): {model: [[van, naar], ...]}. Van en naar zijn een kleur, of allebei een rij uit het palet.
static func _wissel(naam: String) -> Dictionary:
	var uit := {}
	for q: Array in Jaar.regels.get("wissel", {}).get(naam, []):
		if q[0] is Color: uit[(q[0] as Color).to_rgba32()] = q[1]
		else: for i in q[0].size(): uit[(q[0][i] as Color).to_rgba32()] = Jaar.uit(q[1], i)
	return uit

# ------------------------------------------------------------------ voxels

## Voxels van een model (al gedraaid) in dit jaargetijde. Verandert de lijst en geeft hem terug.
static func voxels(naam: String, p: Dictionary, v: Array) -> Array:
	if Jaar.nu == "" or Jaar.binnen or v.is_empty() or past(naam, Jaar.regels.get("laat", [])): return v
	var oud := PackedColorArray()                       # de kleuren van voor het verkleuren: daaraan herkent _sneeuw() wat stilstaat
	for q in v: oud.append(q["k"])
	_verkleur(naam, p, v)
	if Jaar.nu == "winter" and not naam in Jaar.levend and not past(naam, Jaar.regels.get("kaal", [])): _sneeuw(naam, p, v, oud)
	return v

static func _verkleur(naam: String, p: Dictionary, v: Array) -> void:
	var r: Dictionary = Jaar.regels
	var boom := naam in BOMEN or past(naam, r.get("bomen", []))
	var welk: int = Ruis.heel(int(p.get("zaad", 1)) + naam.hash() % 997, 5, 3) >> 4
	var meng := past(naam, r.get("groen", []))          # een model met gemengde (nevelige) kleuren
	var halm := not boom and past(naam, HALM)
	var vrucht: Array = [] if Jaar.nu == "herfst" else r.get("vrucht", {}).get(naam, [])
	var wissel := _wissel(naam)
	var bloei: Array = []
	if Jaar.nu == "lente" and boom and naam != "heg":
		var soort: String = r.get("bloei", {}).get(naam, "roze" if p.get("kleur", "") == "bloesem" or welk % 5 in [0, 2] else ("wit" if welk % 5 == 3 or naam == "appelboom" else ""))
		bloei = {"roze": Jaar.ROZEBLOEI, "wit": Jaar.WITBLOEI}.get(soort, [])
	for q in v:
		var k: Color = q["k"]
		if not wissel.is_empty() and wissel.has(k.to_rgba32()):
			q["k"] = wissel[k.to_rgba32()]
			continue
		if not vrucht.is_empty() and k in vrucht: k = Palet.LOOF[1]
		var f := Jaar.familie(k)
		if f.is_empty() and meng and Jaar.groen(k) >= 0.0: f = ["loof", Jaar.groen(k)]
		if f.is_empty() or (f[0] in ["herfst", "bloesem"] and not boom): continue
		var x: int = q["x"]
		var y: int = q["y"]
		var z: int = q["z"]
		match f[0]:
			"loof", "herfst", "bloesem", "wilg":
				if bloei: k = Jaar.uit(bloei if Ruis.punt(x >> 1, (y >> 1) * 37 + (z >> 1), 8) < 0.86 else Jaar.BLAD_L, f[1])
				elif halm: k = Jaar.riet(f[1])
				elif not boom and Jaar.nu == "herfst": k = Jaar.uit(Jaar.GEELGROEN, f[1])       # sla, wortels: geen boom, dus geen vlammend rood
				elif boom and Jaar.nu == "lente" and Ruis.vlek(x + y * 0.6, z - y * 0.5, 5.0, welk % 50) > 0.60: k = Jaar.uit(Jaar.ROZEBLOEI if welk % 2 else Jaar.WITBLOEI, f[1])
				else: k = Jaar.uit(Jaar.blad(welk, Ruis.vlek(x + y * 0.6, z - y * 0.5, 7.0, welk % 50)), f[1] + (0.7 if Jaar.nu == "winter" else 0.0))
			"naald": if Jaar.nu == "winter": k = Jaar.uit(Jaar.DENWIT, maxf(2.0, f[1]))
			"mos": k = Jaar.gras(f[1]) if Jaar.nu != "winter" else Jaar.uit(Jaar.RIJP, f[1])
			_: k = Jaar.gras(f[1]) if not (halm and Jaar.nu == "herfst") else Jaar.riet(f[1])
		q["k"] = k

# ------------------------------------------------------------------ sneeuw

## Het eerste beeldje van elk model: {"k": {plek: kleur}, "klaar": {plek: kleur met sneeuw}, "pegel": {plek: voxels}, "wit": {kleur: [plekken]}}.
static var _eerste := {}
static func leeg() -> void: _eerste.clear()

## Sneeuw, ook in een grapje: wat stilstaat houdt precies de sneeuw van het eerste beeldje, wat verschuift neemt haar mee, en wat dan pas
## tevoorschijn komt (een rups uit de pompoen, wat er onder een koffer lag) krijgt niets.
static func _sneeuw(naam: String, p: Dictionary, v: Array, oud: PackedColorArray) -> void:
	var los := p.duplicate()
	los.erase("beeld")
	var sl := naam + str(los)
	if int(p.get("beeld", 0)) == 0 or not _eerste.has(sl) or past(naam, HALM):
		var pegels := _besneeuw(v, naam)
		if not p.has("beeld"): return
		var e: Dictionary = _eerste.get_or_add(sl, {"k": {}, "klaar": {}, "pegel": {}, "wit": {}})
		e.pegel.merge(pegels)
		for i in oud.size():
			var w := Vector3i(v[i]["x"], v[i]["y"], v[i]["z"])
			e.k[w] = oud[i]
			e.klaar[w] = v[i]["k"]
			if v[i]["k"] in [Palet.SNEEUW[0], Palet.SNEEUW[1]] and v[i]["k"] != oud[i]: e.wit.get_or_add(oud[i], []).append(w)
		return
	var e: Dictionary = _eerste[sl]
	var rest: Array = range(oud.size())
	var vast := past(naam, Jaar.regels.get("vast", []))          # een ding dat zelf beweegt of verkleurt (geen nieuwkomer) houdt zijn sneeuw
	var staat := {}
	if vast: for q in v: staat[Vector3i(q["x"], q["y"], q["z"])] = true
	var stap := Vector3i.ZERO
	for ronde in 5:
		if ronde > 0:
			stap = _schuif(e, v, oud, rest)
			if stap == Vector3i.ZERO: break
		var over: Array = []
		for i: int in rest:
			var w := Vector3i(v[i]["x"], v[i]["y"], v[i]["z"]) - stap
			if e.k.get(w) != oud[i] and not (vast and ronde == 0 and e.klaar.get(w) in [Palet.SNEEUW[0], Palet.SNEEUW[1]] and not staat.has(w + Vector3i.UP)):
				over.append(i)
				continue
			v[i]["k"] = e.klaar[w]
			for q in e.pegel.get(w, []): v.append({"x": q["x"] + stap.x, "y": q["y"] + stap.y, "z": q["z"] + stap.z, "k": q["k"]})
		rest = over
		if rest.size() < 4: break
	if not rest.is_empty(): _besneeuw(v, naam, _bekend(v, oud, rest, e) if not vast else rest, oud, e.wit)

## Wat er in dit beeldje bij komt valt uiteen in losse stukken. Een stuk met kleuren die er eerst niet waren is een nieuwkomer (een giraf uit het
## dakluik): die blijft kaal, ook al is hij net zo geel als de lijst van het raam. De rest is een omgedraaid stuk van het ding zelf.
static func _bekend(v: Array, oud: PackedColorArray, rest: Array, e: Dictionary) -> Array:
	if not e.has("kleur"):
		e["kleur"] = {}
		for k in e.k.values(): e.kleur[k] = true
	var bij := {}
	for i: int in rest: bij[Vector3i(v[i]["x"], v[i]["y"], v[i]["z"])] = i
	var uit: Array = []
	while not bij.is_empty():
		var w0: Vector3i = bij.keys()[0]
		var stuk: Array = [bij[w0]]
		var rij: Array = [w0]
		var vreemd := 0
		bij.erase(w0)
		while not rij.is_empty():
			var w: Vector3i = rij.pop_back()
			for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
				if not bij.has(w + d): continue
				stuk.append(bij[w + d])
				rij.append(w + d)
				bij.erase(w + d)
		for i: int in stuk: vreemd += int(not e.kleur.has(oud[i]))
		if vreemd * 12 < stuk.size(): uit.append_array(stuk)
	return uit

## Hoever is het stuk `rest` verschoven sinds het eerste beeldje? De stap waar de meeste besneeuwde plekken het over eens zijn; nul = niet te zeggen.
static func _schuif(e: Dictionary, v: Array, oud: PackedColorArray, rest: Array) -> Vector3i:
	var top := {}
	for i: int in rest:
		var s := Vector2i(v[i]["x"], v[i]["z"])
		if e.wit.has(oud[i]) and (not top.has(s) or v[i]["y"] > v[top[s]]["y"]): top[s] = i
	var lijst: Array = top.values()
	var n := mini(40, lijst.size())
	if n < 4: return Vector3i.ZERO
	var stem := {}
	for j in n:
		var i: int = lijst[j * lijst.size() / n]
		for w: Vector3i in e.wit[oud[i]]:
			var d := Vector3i(v[i]["x"], v[i]["y"], v[i]["z"]) - w
			if absi(d.x) < 25 and absi(d.y) < 25 and absi(d.z) < 25: stem[d] = stem.get(d, 0) + 1
	var beste := Vector3i.ZERO
	for d in stem: if stem[d] > stem.get(beste, 0) or (stem[d] == stem.get(beste, 0) and d.length_squared() < beste.length_squared()): beste = d
	return beste if stem.get(beste, 0) >= maxi(3, n * 2 / 5) else Vector3i.ZERO

## Sneeuw op wat de lucht ziet, een randje dat over de kant hangt, en ijspegels waar een dak uitsteekt. Op een schuin dak ligt ze bovenaan
## en in een rand langs de goot; daartussen is ze weggegleden en zie je de kleur van het dak. REGELS.dak = hoeveel er bloot ligt (0 .. 1),
## REGELS.dun = alleen vlekken sneeuw, op zoveel van de bovenkant (0 .. 1). `rest` = alleen op deze voxels, en alleen op kleuren uit `drager`.
## Geeft de pegels terug: {plek waar ze onder hangen: voxels}.
static func _besneeuw(v: Array, naam: String, rest = null, oud := PackedColorArray(), drager := {}) -> Dictionary:
	var top := {}                       # (x, z) -> hoogste y
	var bij := {}                       # (x, y, z) -> nummer
	var laag := 1 << 30
	for i in v.size():
		var s := Vector2i(v[i]["x"], v[i]["z"])
		var y: int = v[i]["y"]
		bij[Vector3i(s.x, y, s.y)] = i
		laag = mini(laag, y)
		if y > top.get(s, -(1 << 30)): top[s] = y
	var bloot: float = Jaar.regels.get("dak", {}).get(naam, 0.40)
	var dun: float = Jaar.regels.get("dun", {}).get(naam, 1.0)
	var spaar: Array = Jaar.regels.get("spaar", []).map(func(q: Color): return q.to_rgba32())
	var boom := naam in BOMEN or past(naam, Jaar.regels.get("bomen", []))
	var mag := {}
	if rest != null: for i: int in rest: if drager.has(oud[i]): mag[i] = true
	var wit := {}
	for s: Vector2i in top:
		var y: int = top[s]
		var i: int = bij[Vector3i(s.x, y, s.y)]
		var k: Color = v[i]["k"]
		if k in Palet.GLOEI or k.to_rgba32() in spaar or (rest != null and not mag.has(i)): continue
		if k in Palet.WATER or k in Palet.ZEE:                                  # een bak water: ijs met een beetje sneeuw
			v[i]["k"] = Palet.WATER[0].lerp(Palet.SNEEUW[1], 0.35) if Ruis.vlek(s.x, s.y, 4.0, 26) < 0.6 else Palet.SNEEUW[0]
			continue
		var b := [top.get(s + Vector2i(1, 0), -999), top.get(s - Vector2i(1, 0), -999), top.get(s + Vector2i(0, 1), -999), top.get(s - Vector2i(0, 1), -999)]
		if not boom:
			var steil := false
			for d in [0, 2]: if mini(b[d], b[d + 1]) <= y - 2 and maxi(b[d], b[d + 1]) >= y + 2: steil = true
			if steil: continue
			var t := _helling(top, s, y)
			if t > 0.04 and t < bloot * (0.55 + 0.9 * Ruis.vlek(s.x, s.y, 5.0, 22)): continue
			if dun < 1.0 and Ruis.wolk(s.x + y * 0.5, s.y - y * 0.5, 6.0, 29) > dun: continue
		elif maxi(maxi(b[0], b[1]), maxi(b[2], b[3])) - y >= 2 and b[0] != y and b[1] != y and b[2] != y and b[3] != y: continue
		wit[s] = y
	if not boom and top.size() > 60: _ruim_op(wit)
	var pegels := {}
	for s: Vector2i in wit:
		var y: int = wit[s]
		_wit(v, bij, s, y, 0 if Ruis.punt(s.x, s.y * 3 + y, 21) > 0.34 else 1)
		# het randje: waar het naar de kijker toe naar beneden gaat hangt de sneeuw over de kant; niet als daar vlak onder weer sneeuw ligt
		var val := 0
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			var w := y - int(top.get(s + d, -999))
			if boom or not wit.has(s + d) or w > 6: val = maxi(val, w)
		if val < 2 or dun < 1.0: continue
		var golf := Ruis.vlek(s.x * 1.0, s.y * 1.0, 3.2, 23)
		if golf > 0.30: _wit(v, bij, s, y - 1, 1)
		if golf > 0.66 and val >= 4: _wit(v, bij, s, y - 2, 2)
		# een pegel onder een dakrand: onder deze zuil is het leeg
		var o := y
		while bij.has(Vector3i(s.x, o - 1, s.y)): o -= 1
		if o - laag > 9 and y - o < 6 and val > 6 and Ruis.heel(s.x, s.y, 24) % 5 < 2:
			var lijst: Array = []
			for j in 1 + Ruis.heel(s.x, s.y, 25) % 4: lijst.append({"x": s.x, "y": o - 1 - j, "z": s.y, "k": Palet.WATER[0] if j % 2 else Palet.SNEEUW[2]})
			pegels[Vector3i(s.x, y, s.y)] = lijst
	for q in pegels.values(): v.append_array(q)
	return pegels

## Losse plukjes van een paar voxels lezen als ruis: weg ermee. Alleen aaneengesloten sneeuw blijft liggen.
static func _ruim_op(wit: Dictionary) -> void:
	var gezien := {}
	for s0: Vector2i in wit.keys():
		if gezien.has(s0): continue
		var groep := [s0]
		gezien[s0] = true
		var n := 0
		while n < groep.size():
			var s: Vector2i = groep[n]
			n += 1
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if wit.has(s + d) and not gezien.has(s + d) and absi(wit[s + d] - wit[s]) <= 2:
					gezien[s + d] = true
					groep.append(s + d)
		if groep.size() < 7: for s in groep: wit.erase(s)

## Hoe ver zit je op een schuin vlak van de goot (0) naar de nok (1)? -1 = dit is geen schuin vlak. Kijkt langs x en langs z.
static func _helling(top: Dictionary, s: Vector2i, y: int) -> float:
	var uit := -1.0
	var meest := 1
	for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
		var a := _loop(top, s, y, d)
		var b := _loop(top, s, y, -d)
		if a.y * b.y > 0 or absi(a.y - b.y) <= meest: continue                # een top, een dal of bijna vlak
		meest = absi(a.y - b.y)
		var om := a if a.y < b.y else b
		var op := b if a.y < b.y else a
		uit = float(om.x) / maxi(1, om.x + op.x)
	return uit

## Loop van `s` in richting `d` tot het vlak ophoudt of de andere kant op gaat: (stappen, hoogteverschil).
static func _loop(top: Dictionary, s: Vector2i, y: int, d: Vector2i) -> Vector2i:
	var n := 0
	var h := y
	var kant := 0
	var plat := 0
	while n < 48:
		var w: int = top.get(s + d * (n + 1), -999)
		if absi(w - h) > 2: break
		if w != h:
			if kant != 0 and signi(w - h) != kant: break
			kant = signi(w - h)
			plat = 0
		else:
			plat += 1
			if plat > 5: return Vector2i(maxi(0, n - 5), h - y)
		h = w
		n += 1
	return Vector2i(n, h - y)

static func _wit(v: Array, bij: Dictionary, s: Vector2i, y: int, trap: int) -> void:
	var i: int = bij.get(Vector3i(s.x, y, s.y), -1)
	if i >= 0: v[i]["k"] = Palet.SNEEUW[trap]

# ------------------------------------------------------------------ getekende plaatjes

## Een getekend plaatje (Teken.vel, of een model dat zelf een Plaat maakt): alleen het groen verkleurt.
static func plaat(naam: String, img: Image) -> Image:
	if Jaar.nu == "" or Jaar.binnen or past(naam, Jaar.regels.get("laat", [])): return img
	var uit: Image = img.duplicate()
	uit.convert(Image.FORMAT_RGBA8)
	var boom := past(naam, Jaar.regels.get("bomen", []))
	var halm := past(naam, HALM)
	var rij := Jaar.blad(naam.hash() % 97)
	var tweede := Jaar.blad(naam.hash() % 97, 1.0)
	var wissel := _wissel(naam)
	for y in uit.get_height():
		for x in uit.get_width():
			var c := uit.get_pixel(x, y)
			if c.a < 0.5: continue
			if wissel.has(c.to_rgba32()):
				uit.set_pixel(x, y, wissel[c.to_rgba32()])
				continue
			var f := Jaar.familie(c)
			if boom and f.is_empty() and Jaar.groen(c) >= 0.0: f = ["lijn", Jaar.groen(c)]            # de omlijning en gemengde tinten van een boom
			if f.is_empty(): continue
			if boom and f[0] != "naald": uit.set_pixel(x, y, Jaar.uit(rij if Ruis.vlek(x, y, 11.0, 9) < 0.62 else tweede, f[1]))
			elif f[0] in ["herfst", "bloesem"]: continue
			elif halm: uit.set_pixel(x, y, Jaar.riet(f[1]) if f[0] != "naald" or Jaar.nu != "lente" else c)
			else: uit.set_pixel(x, y, Jaar.kleur(c))
	return uit

# ------------------------------------------------------------------ dingen voor erbij()

## Zet een model op een pixel van de grond, vast in de achtergrond.
static func neer(plek, naam: String, px: float, py: float, p := {}, opties := {}) -> void:
	var q: Vector2 = plek.voxel(px, py)
	plek.zet(naam, q.x, q.y, {"p": p, "los": false, "blok": false}.merged(opties, true))

## Een bed van gestrooide bloemen of blad om een pixel heen, `rx` voxels breed en `rz` diep.
static func bed(plek, namen: Array, px: float, py: float, rx: float, rz: float, aantal: int, zaad := 7) -> void:
	var q: Vector2 = plek.voxel(px, py)
	plek.strooi(namen, plek.ovaal(q.x, q.y, rx, rz), aantal, {"groep": 4, "zaad": zaad})

## Stille rook boven een schoorsteen: vier ronde plukken recht omhoog. (x, z, y) = de bovenkant van de schoorsteen; hoog in px.
static func rook(plek, x: float, z: float, y: float, hoog := 40, zaad := 1) -> void:
	var soort = plek.Art.Plaat                     # niet plek zelf vasthouden: dan ruimt Godot hem nooit op
	plek._tabel_eigen()["rookpluim"] = func(p := {}): return soort.new(_pluim(p.hoog, p.zaad), -9, -int(p.hoog) + 1)
	plek.zet("rookpluim", x, z, {"y": y, "los": false, "blok": false, "schaduw": false, "spiegel": false, "d": 60, "p": {"hoog": hoog, "zaad": zaad}})

static func _pluim(h: int, zaad: int) -> Image:
	var img := Image.create_empty(20, h, false, Image.FORMAT_RGBA8)
	for n in 4:
		var r := lerpf(2.0, 5.6, n / 3.0) * h / 46.0
		var m := Vector2(9 + (n % 2 * 2 - 1) * (0.6 + n * 0.7) + Ruis.heel(n, 2, zaad) % 2, h - 3 - r - (h - 16.0) * n / 3.6)
		for y in h:
			for x in 20:
				var q := Vector2(x, y) - m
				if q.length() < r: img.set_pixel(x, y, Color("#FFFFFF") if q.x - q.y > -0.1 * r else Color("#DCE2F0"))
	return img

## Een V van ganzen die naar het zuiden trekken, hoog in de herfstlucht. (px, py) = de voorste.
static func ganzen(plek, px: int, py: int) -> void:
	if plek.avond: return
	for i in range(-3, 4):
		var x := px + absi(i) * 8
		var y := py + i * 3 + absi(i)
		for q in [[-2, -1 - absi(i) % 2], [-1, 0], [0, 0], [1, 0], [2, -1 - absi(i) % 2], [-3, 0]]:
			var j: int = (y + q[1]) * plek.b + x + q[0]
			if j >= 0 and j < plek._laag.size() and plek._laag[j] == plek.LUCHT: plek.punt(x + q[0], y + q[1], Palet.LILA[4])
