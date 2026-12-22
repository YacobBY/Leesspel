# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://erbij/_bouw.gd"
## Wat er in aflevering 5 (lente) bij de plekken komt. Werkt als erbij/_bouw.gd (daar staat de uitleg), met twee eigen vellen in spel/beeld:
##   afl5   alleen nu, dus alleen in de lente gebakken
##   dal5   blijft in latere afleveringen: ook dal5_lente, dal5_herfst en dal5_winter, met dezelfde rechthoeken
## Extra bij o: "vlak": [x, y, b, h] = een eigen tikvlak in pixels van het beeld; "vul": "dierhoed_{dier.3#}" = zo heet het beeld in erbij5.json, het spel vult de keuze in.

func _init() -> void: platen = {"dal5": {}, "afl5": {}}

func ding(id: String, beelden: Array, x: float, z: float, o := {}) -> void:
	super(id, beelden, x, z, o if o.has("atlas") else o.merged({"atlas": "afl5"}))
	if o.has("vlak"): dingen[-1]["vlak"] = o.vlak
	if o.has("vul"): dingen[-1]["vul"] = o.vul

func beeld(naam: String, model: String, inst := {}, o := {}) -> void:
	if _nu.d.atlas == "afl5" and jaar != "lente": return
	super(naam, model, inst, o)

## Nieuwe platen voor iets wat al op de plek staat (de put met acht brieven): zelfde voetpunt, dus het spel wisselt alleen het beeld (`toestanden`).
## o: atlas, gloed (true: ook <naam>@avond).
func los(id: String, beelden: Array, o := {}) -> void:
	var q: Array = p.dingen.filter(func(d): return d.id == id)
	if q.is_empty(): push_error("erbij5: ding '%s' staat niet op de plek" % id); return
	los_op(q[0].x, q[0].z, q[0].y, beelden, o.merged({"ver": q[0].ver}))

## Hetzelfde voor een voetpunt dat niet van de plek komt (een ding uit aflevering 2 tot 4).
func los_op(x: float, z: float, y: float, beelden: Array, o := {}) -> void:
	_nu = {"d": {"id": "", "atlas": o.get("atlas", "afl5"), "x": x, "z": z, "y": y, "ver": o.get("ver", false), "vlak": [], "grond": []}, "o": o.merged({"schaduw": false})}
	for b: Array in beelden: beeld(b[0], b[1], b[2] if b.size() > 2 else {}, b[3] if b.size() > 3 else {})

## Een ding met platen uit een ander vel (atlas `kikkers`, `leven`): hier staat alleen waar het komt. `model` = [naam, instellingen] om het tikvlak te meten.
func van(atlas: String, id: String, beelden: Array, x: float, z: float, o := {}) -> void:
	var y: float = o.get("y", p.hoogte(x, z) / 2.0)
	var d := {"id": id, "atlas": atlas, "plaat": beelden[0], "x": x, "z": z, "y": y, "d": o.get("d", 0), "ver": o.get("ver", false), "beeld": beelden,
		"ms": o.get("ms", 200), "lus": beelden.size() > 1}
	for k: String in ["als", "wanneer"]: if o.has(k): d[k] = o[k]
	if o.has("vlak"): d["vlak"] = o.vlak
	elif o.has("model"):
		var pl: Art.Plaat = p._plaat(o.model[0], o.model[1])
		var q := pl.img.get_used_rect()
		var hoek: Vector2i = p.pixel(x, z, y)
		var r := Rect2i(hoek + Vector2i(pl.dx, pl.dy) + q.position, q.size).intersection(Rect2i(0, 0, p.b, p.h))
		d["vlak"] = [r.position.x, r.position.y, r.size.x, r.size.y]
	dingen.append(d)

## Een tekening in pixels van het hele beeld (img is even groot als de plek): een draad langs het pad, modder langs de kant. Zonder x en z ligt ze achter alles.
func teken(id: String, beelden: Array, o := {}) -> void:
	var x: float = o.get("x", 0.0)
	var z: float = o.get("z", 0.0)
	var atlas: String = o.get("atlas", "afl5")
	if atlas == "afl5" and jaar != "lente": return
	var hoek: Vector2i = p.pixel(x, z, 0)
	var d := {"id": id, "atlas": atlas, "plaat": beelden[0][0], "x": x, "z": z, "y": 0, "d": o.get("d", 0), "ver": o.get("ver", not o.has("x")),
		"beeld": beelden.map(func(b): return b[0]).slice(0, maxi(1, o.get("lus", 0))), "ms": o.get("ms", 200), "lus": o.get("lus", 0) > 1}
	for k: String in ["als", "wanneer"]: if o.has(k): d[k] = o[k]
	for b: Array in beelden:
		var img: Image = b[1]
		var r := img.get_used_rect()
		if r.size == Vector2i.ZERO: r = Rect2i(hoek, Vector2i.ONE).intersection(Rect2i(0, 0, p.b, p.h)) if Rect2i(0, 0, p.b, p.h).has_point(hoek) else Rect2i(0, 0, 1, 1)
		var pl := Art.Plaat.new(img.get_region(r), r.position.x - hoek.x, r.position.y - hoek.y)
		if not d.has("vlak"): d["vlak"] = o.get("vlak", [r.position.x, r.position.y, r.size.x, r.size.y])
		platen[atlas][b[0]] = pl
		if o.get("gloed", false) and av != null:
			platen[atlas][b[0] + "@avond"] = av.uitsnede(pl, hoek)
			d["avond"] = beelden[0][0] + "@avond"
	if id != "": dingen.append(d)

func vel() -> Image: return Image.create_empty(p.b, p.h, false, Image.FORMAT_RGBA8)

## Een doorzichtige plaat: zo haal je iets weg met `toestanden`.
func leeg(naam := "leeg") -> void:
	platen["afl5"][naam] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Voxels van een pixel op de grond: e.v(120, 250) -> Vector2(x, z).
func v(px: float, py: float) -> Vector2: return p.voxel(px, py)
