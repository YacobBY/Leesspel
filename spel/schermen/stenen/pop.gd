# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een plaatje dat kan buigen, veren en in een stap twee keer zo groot worden, in hele kunstpixels. Het kijkt af van een of meer Sprite2D's (een ding van de
## plek met wat erop zit, of het lijf van een dier): wisselt daar het beeldje, dan hier ook. Zolang de pop er is zijn die zelf niet te zien.
## Zijn plaats is het voetpunt; `hoog` tilt hem van de grond, `opzij` schuift hem, en de schaduw blijft liggen.

var bronnen: Array[Sprite2D] = []
var opzij := 0.0
var hoog := 0.0
var rek := Vector2.ONE            ## veren: x breder, y hoger; de onderkant blijft staan
var groot := 1.0
var buig := 0.0                   ## zoveel px gaat de bovenkant opzij
var rilling := 0.0                ## een golfje dat door hem heen loopt
var schaduw := 0.0                ## 0 tot 1: hij heeft er zelf een nodig (hij vliegt, of hij is van ons)
var aan := Node2D.new()           ## wat hij erbij krijgt hangt hieraan: vleugels, pootjes, een muts
var onder := Node2D.new()
var thuis := Vector2.ZERO

var _lagen: Array[Laag] = []
var _verberg := true
var _t := 0.0

class Laag extends Node2D:
	var bron: Sprite2D
	var pop: Node2D
	func _draw() -> void:
		if not is_instance_valid(bron) or bron.texture == null: return
		var tex: Texture2D = bron.texture
		var uit := Rect2(Vector2.ZERO, tex.get_size())
		if tex is AtlasTexture:
			uit = tex.region
			tex = tex.atlas
		var van: Vector2 = bron.offset + (bron.get_meta("voet") as Vector2)
		var s: Vector2 = pop.rek * pop.groot
		var b := uit.size.x * s.x
		var h := roundi(uit.size.y * s.y)
		if h < 1: return
		var top := roundi(van.y * s.y)
		var links := roundf(van.x * s.x)
		var lang: float = maxf(8.0, pop.lang() * s.y)
		var y := 0
		while y < h:                                          # banden van rijen die evenver opzij gaan
			var x := _opzij(top + y, lang)
			var n := 1
			while y + n < h and _opzij(top + y + n, lang) == x: n += 1
			var r := Rect2(links + x, top + y, b, n)
			if bron.flip_h: r = Rect2(r.end.x, r.position.y, -r.size.x, r.size.y)
			draw_texture_rect_region(tex, r, Rect2(uit.position.x, uit.position.y + uit.size.y * y / h, uit.size.x, uit.size.y * n / h))
			y += n
	func _opzij(y: int, lang: float) -> float:
		var f := clampf(-y / lang, 0.0, 1.4)
		return roundf(pop.buig * f * (0.5 + 0.5 * f) + pop.rilling * sin(y * 0.22 + pop._t * 11.0) * f)

## `naar` = waar hij komt te hangen, op `voet`. `lagen`: z_index van elke bron blijft gelden. `verberg` = de bron zelf is even weg.
func pak(naar: Node, voet: Vector2, lagen: Array, z: int, verberg := true) -> void:
	thuis = voet
	position = voet
	z_index = z
	_verberg = verberg
	add_child(onder)
	for s: Sprite2D in lagen:
		var l := Laag.new()
		l.bron = s
		l.pop = self
		l.z_index = clampi(s.z_index - z, -40, 40) if lagen.size() > 1 else 0
		l.material = s.material
		s.set_meta("voet", _naar_toneel(s, naar) - voet)
		bronnen.append(s)
		_lagen.append(l)
		add_child(l)
		if verberg: s.visible = false
	aan.z_index = 41 if lagen.size() > 1 else 0
	add_child(aan)
	naar.add_child(self)

static func _naar_toneel(s: Sprite2D, naar: Node) -> Vector2:
	var p := s.position
	var o := s.get_parent()
	while o != null and o != naar and o is Node2D:
		p += (o as Node2D).position
		o = o.get_parent()
	return p

func laat_los() -> void:
	for s in bronnen: if is_instance_valid(s) and _verberg: s.visible = true
	bronnen.clear()

## Vanaf nu is hij dit plaatje, op `voet`.
func wissel(s: Sprite2D, voet: Vector2) -> void:
	if bronnen[0] != s:
		bronnen[0] = s
		_lagen[0].bron = s
		_lagen[0].material = s.material
	s.visible = false
	s.set_meta("voet", Vector2.ZERO)
	thuis = voet
	z_index = s.z_index

## Het vlak van het eerste plaatje vanaf het voetpunt, zoals het gebakken is.
func vlak() -> Rect2:
	var uit := Rect2()
	for i in bronnen.size():
		var s := bronnen[i]
		if not is_instance_valid(s) or s.texture == null: continue
		var r := Rect2(s.offset + (s.get_meta("voet") as Vector2), s.texture.get_size())
		uit = r if i == 0 else uit.merge(r)
	return uit

func materiaal() -> Material: return _lagen[0].material
func lang() -> float: return maxf(1.0, -vlak().position.y)

## Waar een punt van het plaatje nu is, vanaf `position`: x -1 tot 1 is links tot rechts, y 0 de voet en 1 de top.
func punt(x: float, y: float) -> Vector2:
	var r := vlak()
	var m := r.get_center().x + x * r.size.x * 0.5
	return Vector2(m * rek.x * groot + buig * y * (0.5 + 0.5 * y), -lang() * y * rek.y * groot).round()

func _process(delta: float) -> void:
	_t += delta
	position = (thuis + Vector2(opzij, -hoog) * scale).round()
	for l in _lagen: l.queue_redraw()
	queue_redraw()

func _draw() -> void:
	if schaduw <= 0.0: return
	var b := vlak().size.x * rek.x * groot * 0.40 * clampf(1.0 - hoog / 260.0, 0.35, 1.0)
	for y in range(-4, 5):
		var w := roundf(b * sqrt(1.0 - pow(y / 4.6, 2.0)))
		draw_rect(Rect2(-w, roundf(hoog) + y * maxf(1.0, b / 22.0), w * 2.0, maxf(1.0, b / 22.0)), Color(0.22, 0.17, 0.30, 0.20 * schaduw))
