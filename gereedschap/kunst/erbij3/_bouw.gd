# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://erbij/_bouw.gd"
## Wat er in aflevering 3 bij de plekken komt. Werkt als erbij/_bouw.gd (daar staat de uitleg), met twee eigen vellen in spel/beeld:
##   afl3   alleen nu; afl3_winter.png is hetzelfde vel in de winter (na `sneeuw_buiten`), met dezelfde rechthoeken
##   dal3   blijft in latere afleveringen; ook in herfst, winter en lente
## Extra in erbij3/<plek>.gd:  const JAAR := "herfst" (gewoon), "binnensneeuw" of "" = zo ziet de plek eruit als dit er staat; de modellen krijgen de
## sneeuw van de winter vanzelf bij "binnensneeuw" en bij const MODELJAAR := "winter".

func _init() -> void: platen = {"dal3": {}, "afl3": {}}

func ding(id: String, beelden: Array, x: float, z: float, o := {}) -> void:
	super(id, beelden, x, z, o if o.has("atlas") else o.merged({"atlas": "afl3"}))
	for k in ["sjabloon", "later"]: if o.has(k): dingen[-1][k] = o[k]           # de plaat hangt af van een keuze; in latere afleveringen staat er deze plaat

## Nieuwe platen voor iets wat al op de plek staat (de oven krijgt een ijspegel aan zijn neus): zelfde voetpunt, dus het spel wisselt alleen het beeld.
## Heet een plaat <naam> en is het ding 's avonds verlicht (o.gloed), dan komt er een <naam>@avond bij.
func los(id: String, beelden: Array, o := {}) -> void:
	var q: Array = p.dingen.filter(func(d): return d.id == id)
	if q.is_empty(): push_error("erbij3: ding '%s' staat niet op de plek" % id); return
	var oud: Dictionary = q[0]
	_nu = {"d": {"id": id, "atlas": o.get("atlas", "afl3"), "x": oud.x, "z": oud.z, "y": oud.y, "ver": oud.ver, "vlak": [], "grond": []}, "o": o.merged({"schaduw": false})}
	for b: Array in beelden: beeld(b[0], b[1], b[2] if b.size() > 2 else {}, b[3] if b.size() > 3 else {})

## Wat in `b` anders is dan in `a` geeft zelf licht: die pixels houden 's avonds de kleur van overdag (een steen die blauw gloeit).
func helder(b_: String, a: String, vel := "afl3") -> void:
	var pb: Art.Plaat = platen[vel][b_]
	var pa: Art.Plaat = platen[vel][a]
	var av_: Art.Plaat = platen[vel][b_ + "@avond"]
	for y in pb.img.get_height():
		for x in pb.img.get_width():
			var q := Vector2i(x + pb.dx - pa.dx, y + pb.dy - pa.dy)
			var oud := pa.img.get_pixelv(q) if Rect2i(Vector2i.ZERO, pa.img.get_size()).has_point(q) else Color(0, 0, 0, 0)
			if pb.img.get_pixel(x, y) != oud: av_.img.set_pixel(x + pb.dx - av_.dx, y + pb.dy - av_.dy, pb.img.get_pixel(x, y))

## Een doorzichtige plaat: zo haal je iets weg met `toestanden`.
func leeg(naam := "leeg") -> void:
	platen["afl3"][naam] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
