# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/wolken.png + .json: De wolken van Soes, in twee stoffen: wolk (avond) en papier (dag).   bak.sh wolken
##   <stof>/<woord>#0..2     een ding met zijn kunstje, 128 x 88, voetpunt in het midden      <stof>/klein/<woord>   hetzelfde op de helft
##   <stof>/leeg#0..2        lege wolken, 108 x 58        <stof>/groot   226 x 108             <stof>/pluk#0..2      plukjes
##   <stof>/poes#0..1        het wolkje dat uit Soes haar dutje komt
##   maan, maan_groot        72 en 142 breed                    duin           270 x 74, voetpunt linksboven
##   zand/{schelp,hoorn,zeester,helm,poot}      wat er verder naar voren op het zand ligt
## en wolken_lucht.png: twee luchten van 270 x 480 naast elkaar, avond en dag; de onderrand is de einder.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Dingen := preload("res://wolken/dingen.gd")

static func bak(uit: String) -> void:
	var taken := []
	for stof: String in ["wolk", "papier"]:
		for w: String in Dingen.WOORDEN:
			for k in 3: taken.append(["%s/%s#%d" % [stof, w, k], Dingen.ding(w, k), stof, 1.0])
			taken.append(["%s/klein/%s" % [stof, w], Dingen.ding(w, 0), stof, 0.5])
		for k in 3:
			taken.append(["%s/leeg#%d" % [stof, k], Dingen.leeg(k), stof, 1.0])
			taken.append(["%s/pluk#%d" % [stof, k], Dingen.pluk(k), stof, 1.0])
		for k in 2: taken.append(["%s/poes#%d" % [stof, k], Dingen.poes(k), stof, 1.0])
		taken.append([stof + "/groot", Dingen.groot(), stof, 1.0])
	var klaar := []
	klaar.resize(taken.size())
	var id := WorkerThreadPool.add_group_task(func(i: int) -> void: klaar[i] = taken[i][1].maak(taken[i][2], taken[i][3]), taken.size())
	WorkerThreadPool.wait_for_group_task_completion(id)
	var pl := {"maan": Art.Plaat.new(maan(36), -36, -36), "maan_groot": Art.Plaat.new(maan(71), -71, -71), "duin": Art.Plaat.new(duin(), 0, 0)}
	pl.merge(_zand())
	for i in taken.size():
		var r: Rect2i = klaar[i].get_used_rect()
		pl[taken[i][0]] = Art.Plaat.new(klaar[i].get_region(r), r.position.x - klaar[i].get_width() / 2, r.position.y - klaar[i].get_height() / 2)
	var at := Teken.atlas(pl, 640)
	print("MELDING vel %d" % Teken.bewaar(at[0], uit + "/wolken.png"))
	load("res://kern/bak.gd")._schrijf(uit + "/wolken.json", {"platen": at[1]})
	print("MELDING lucht %d" % Teken.bewaar(lucht(), uit + "/wolken_lucht.png"))

static func _zand() -> Dictionary:
	var uit := {}
	var t := Penseel.new(26, 24)                                 # een waaier van een schelp
	t.vh([[4, 9], [8, 4], [13, 2.5], [18, 4], [22, 9], [15, 19], [11, 19]], Palet.ROZE, {"toon": 1})
	for x: float in [7.0, 10.5, 15.5, 19.0]: t.st([[x, 6], [13, 18]], 0.9, Palet.ROZE, {"toon": 3, "lijn": false, "glad": true})
	uit["zand/schelp"] = t
	t = Penseel.new(28, 20)                                      # een draaischelp
	t.vh([[3, 12], [12, 4], [22, 5], [25, 11], [20, 16], [10, 16]], Palet.WITHOUT, {"toon": 1})
	t.ov(20, 11, 4, 3.4, Palet.ROZE, {"toon": 2})
	for x: float in [8.0, 12.0, 16.0]: t.st([[x, 7], [x + 1.4, 15]], 1.0, Palet.WITHOUT, {"toon": 4, "lijn": false, "glad": true})
	uit["zand/hoorn"] = t
	t = Penseel.new(30, 30)
	var p := []
	for i in 10: p.append([15.0 + cos(i * PI / 5.0 - PI / 2.0) * (12.0 if i % 2 == 0 else 5.4), 15.5 + sin(i * PI / 5.0 - PI / 2.0) * (12.0 if i % 2 == 0 else 5.4)])
	t.vh(p, Palet.HERFST, {"toon": 1, "rond": 2})
	for i in 5: t.ov(15.0 + cos(i * TAU / 5.0 - PI / 2.0) * 6.0, 15.5 + sin(i * TAU / 5.0 - PI / 2.0) * 6.0, 0.9, 0.9, Palet.ZAND, {"toon": 0, "lijn": false, "glad": true})
	uit["zand/zeester"] = t
	t = Penseel.new(40, 34)
	for i in 11: t.st([[20.0 + (i - 5) * 1.3, 32], [20.0 + (i - 5) * 2.4, 17.0 - 3.0 * (i % 3)], [20.0 + (i - 5) * 3.4, 8.0 + absf(i - 5) * 2.2 - 3.0 * (i % 2)]], 1.3, Palet.MOS, {"toon": [1, 3, 2][i % 3], "lijn": false, "glad": true})
	uit["zand/helm"] = t
	t = Penseel.new(14, 14)                                      # een pootafdruk
	for q: Array in [[7, 9, 3.2, 2.6], [2.8, 5.4, 1.3, 1.5], [6, 3.4, 1.3, 1.6], [9.6, 3.8, 1.3, 1.6], [12, 7, 1.2, 1.4]]: t.ov(q[0], q[1], q[2], q[3], Palet.ZAND, {"toon": 4, "lijn": false, "glad": true})
	uit["zand/poot"] = t
	for n: String in uit:
		var img: Image = uit[n].klaar()
		uit[n] = Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)
	return uit

static func maan(r: int) -> Image:
	var img := Image.create_empty(r * 2, r * 2, false, Image.FORMAT_RGBA8)
	var rij := [Color("#FFFCEB"), Color("#FFF3CC"), Color("#F6E2AC"), Color("#E3C894")]
	for y in r * 2: for x in r * 2:
		var q := (Vector2(x, y) + Vector2(0.5 - r, 0.5 - r)) * 36.0 / r
		if q.length() > 35.0: continue
		var t := 0 if (q - Vector2(9, -10)).length() < 24.0 else 1 if (q - Vector2(4, -4)).length() < 33.0 else 2
		for k: Array in [[-14, -8, 6], [-4, 12, 8], [14, 6, 4], [-20, 8, 3], [6, -18, 4], [16, 20, 3]]:
			var d := (q - Vector2(k[0], k[1])).length()
			if d < k[2]: t += 1
			elif d < k[2] + 1.2 and q.x > k[0]: t = maxi(0, t - 1)
		img.set_pixel(x, y, rij[clampi(t, 0, 3)])
	return img

## De rug van een duin bij avond, met helm (het gras) aan de kanten.
static func duin() -> Image:
	var img := Image.create_empty(270, 74, false, Image.FORMAT_RGBA8)
	var zand: Array = Palet.ZAND
	for x in 270:
		var top := 25.0 + 6.0 * sin(x / 270.0 * PI * 1.15 + 2.6) + 4.0 * Ruis.vlek(x, 0, 40.0, 4)
		for y in 74:
			if y < top: continue
			var d := y - top
			var t := 0 if d < 2.0 else 1 if d < 12.0 + 7.0 * Ruis.vlek(x, y, 26.0, 2) else 2 if d < 30.0 + 8.0 * Ruis.vlek(x, y, 30.0, 7) else 3
			if t in [1, 2] and Ruis.vlek(x * 0.35, y * 2.2, 6.0, 12) > 0.74: t += 1
			img.set_pixel(x, y, zand[mini(t, 3)])
	for i in 56:
		var kant := i % 2
		var x := int((Ruis.punt(i, 1, 3) * 44.0) if kant == 0 else 270.0 - Ruis.punt(i, 1, 3) * 40.0)
		var y := 34 + int(Ruis.punt(i, 2, 3) * 16.0)
		var lang := 12 + int(Ruis.punt(i, 3, 3) * 15.0)
		var buig := (Ruis.punt(i, 4, 3) - 0.35) * 14.0
		for s in lang:
			var u := float(s) / lang
			var q := Vector2i(x + int(buig * u * u), y - s)
			if q.x >= 0 and q.x < 270 and q.y >= 0: img.set_pixel(q.x, q.y, Palet.MOS[1 if u > 0.6 else 3 if i % 3 else 4])
	return img

static func lucht() -> Image:
	var img := Image.create_empty(541, 480, false, Image.FORMAT_RGBA8)
	var avond := [Color("#232A58"), Color("#2B3365"), Color("#364074"), Color("#464D86"), Color("#5B5C9A"), Color("#7770AE"), Color("#9B86BE"), Color("#C29FC6"), Color("#E3B2BC"), Color("#F6C6AC")]
	var dag := [Color("#7DBBE8"), Color("#8AC5EC"), Color("#99CFF0"), Color("#A9D8F2"), Color("#BAE0F4"), Color("#CBE8F4"), Color("#DBEFF0"), Color("#E9F3E8"), Color("#F5F3DE"), Color("#FCEFD6")]
	const PUNT := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	for y in 480:
		var t := pow(y / 479.0, 1.25) * 9.2
		for x in 270:
			var tik: float = PUNT[(y % 4) * 4 + x % 4] / 16.0
			var i := clampi(int(t + clampf((tik - 0.5) * 0.7, -0.35, 0.35) + 0.35), 0, 9)
			img.set_pixel(x, y, avond[i])
			img.set_pixel(271 + x, y, dag[i])
	return img
