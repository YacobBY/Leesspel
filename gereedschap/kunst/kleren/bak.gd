# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt de kleren. Aangeroepen door kleren.sh; de map <uit> is spel/beeld.
##   bloot <dier> <uit>          <uit>/kleren/bloot/<dier>.png + .json: het dier zonder kleren; "portret" is het portret van Komma
##   stuk <stuk> <dier> <uit>    <uit>/kleren/<stuk>/<dier>.png + .json; dier "portret" = op het portret van Komma, "kast" = het plaatje van 32 x 32
##   samen <uit>                 <uit>/kleren.json, <uit>/kleren/kast.png + .json, en per stuk verf.json: van de eerste kleur naar de andere
##   kijk <dier> <png> <kleur> <houding/richting,...> <stuk[+stuk]>     een rij om naar te kijken
const Naald := preload("res://kleren/naald.gd")
const Lijst := preload("res://kleren/lijst.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Plaatje := preload("res://kleren/plaatje.gd")
const Komma := preload("res://kleren/komma_portret.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")

static func dier(naam: String) -> Object: return load("res://kleren/dieren/%s.gd" % naam).new()

## Een houding van een dier met een stuk aan (of "" = bloot): [plaat, wat er per pixel te zien is].
static func beeld(d, stuk: String, kleur: int, houding: String, rot: int) -> Array:
	var nu := [stuk, kleur, houding, rot in [1, 2]]
	if d.get_meta("nu", []) != nu:                # 0 en 3 zijn een bouwsel, van twee kanten belicht; 1 en 2 ook
		d.set_meta("nu", nu)
		d.set_meta("achter", rot in [1, 2])
		Naald.kies(d, stuk, kleur)
		d._kas = ["", {}]
		if "_kast" in d: d._kast = {}
		if "_kassen" in d: d._kassen = [[], []] if d._kassen is Array else {}
	var p: Art.Plaat = d.plaat(houding, rot)
	return [p, d._kas[1]["zicht"][0 if rot in [0, 3] else 1]]

static func laag(d, stuk: String, kleur: int, houding: String, rot: int, bloot: Art.Plaat) -> Art.Plaat:
	var q := beeld(d, stuk, kleur, houding, rot)
	return Naald.laag(d, q[0], bloot, q[1], rot in [2, 3])

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	match a[0]:
		"bloot": bloot(a[1], a[2])
		"stuk": stuk(a[1], a[2], a[3])
		"samen": samen(a[1])
		"kast": _kastvel(a[1])
		"komma": _kommavel(a[1])
		"kijk": vel(a[1], a[2], 1, int(a[3]), a[4].split(","), [a[5]])
	print("KLAAR")
	quit(0)

func _process(_d: float) -> bool: return true

static func vel(naam: String, uit: String, schaal: int, kleur: int, houdingen: Array, stukken: Array) -> void:
	const B := 74
	const H := 92
	var img := Image.create_empty(B * houdingen.size(), H * stukken.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color("#CFE0B8"))
	var d := dier(naam)
	for x in houdingen.size():
		var h: String = houdingen[x].get_slice("/", 0)
		var r := int(houdingen[x].get_slice("/", 1))
		var bloot: Art.Plaat = beeld(d, "", 0, h, r)[0]
		for y in stukken.size():
			var voet := Vector2i(B * x + B / 2, H * y + 76)
			img.blend_rect(bloot.img, Rect2i(Vector2i.ZERO, bloot.img.get_size()), voet + Vector2i(bloot.dx, bloot.dy))
			for s: String in stukken[y].split("+"):
				if s == "": continue
				var w := laag(d, s, kleur % Lijst.STUKKEN[s]["kleuren"].size(), h, r, bloot)
				if w != null: img.blend_rect(w.img, Rect2i(Vector2i.ZERO, w.img.get_size()), voet + Vector2i(w.dx, w.dy))
	img.resize(img.get_width() * schaal, img.get_height() * schaal, Image.INTERPOLATE_NEAREST)
	img.save_png(uit)

static func _kastvel(uit: String) -> void:
	var namen: Array = Lijst.STUKKEN.keys()
	var img := Image.create_empty(36 * 10, 36 * ceili(namen.size() / 10.0), false, Image.FORMAT_RGBA8)
	img.fill(Color("#FFFAF0"))
	for i in namen.size():
		var w := Plaatje.kast(namen[i])
		img.blend_rect(w, Rect2i(0, 0, 32, 32), Vector2i(i % 10 * 36 + 2, i / 10 * 36 + 2))
	img.save_png(uit)

static func _kommavel(uit: String) -> void:
	var namen: Array = Lijst.STUKKEN.keys().filter(func(n: String) -> bool: return Lijst.STUKKEN[n]["soort"] != "rug" or n in Plaatje.RIEM)
	var img := Image.create_empty(90 * 8, 99 * ceili(namen.size() / 8.0), false, Image.FORMAT_RGBA8)
	img.fill(Color("#CFE0B8"))
	for i in namen.size():
		var g: String = ["neutraal", "blij", "sip", "denkt"][i % 4]
		var o := Vector2i(i % 8 * 90, i / 8 * 99)
		img.blend_rect(Komma.komma(g, "0", true).d.beeld(), Rect2i(0, 0, 88, 97), o)
		var w := Plaatje.portret(namen[i], 0, g, "0")
		if w != null: img.blend_rect(w.img, Rect2i(Vector2i.ZERO, w.img.get_size()), o + Vector2i(w.dx, w.dy))
	img.save_png(uit)

# ------------------------------------------------------------------------ naar het spel

const Atlas := preload("res://kern/gasten_atlas.gd")
const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"]
const MOND := ["0", "1", "2", "dicht"]

static func houdingen(naam: String) -> Array: return Rollen.MAAT if naam == "muis" else Rollen.SPELER

static func bloot(naam: String, uit: String) -> void:
	var vel_ := _Vel.new()
	if naam == "portret":
		for g: String in GEVOEL:
			for m in 4: vel_.zet(g, m, 4, Art.Plaat.new(Komma.komma(g, MOND[m]).d.beeld(), 0, 0))
	else:
		var d := dier(naam)
		for h: String in houdingen(naam):
			for r: int in [0, 3, 1, 2]: vel_.zet(h, r, 4, beeld(d, "", 0, h, r)[0])
	vel_.bewaar("%s/kleren/bloot/%s" % [uit, naam])

## Een stuk op een dier, in alle houdingen en richtingen. De json: vlak = [x, y, b, h] in het vel; platen = houding -> per richting [vlak, dx, dy] vanaf
## het voetpunt, of 0 als er niets te zien is; ook = andere namen voor dezelfde houding.
static func stuk(naam: String, wie: String, uit: String) -> void:
	var vel_ := _Vel.new()
	for h: String in (GEVOEL if wie == "portret" else (houdingen(wie) if wie != "kast" else [])): vel_.platen[h] = [0, 0, 0, 0]
	var verf := []
	var kleuren: int = Lijst.STUKKEN[naam]["kleuren"].size()
	for _k in kleuren: verf.append({})
	if wie == "kast":
		var een := Plaatje.kast(naam)
		vel_.zet("kast", 0, 1, Art.Plaat.new(een, 0, 0))
		for k in range(1, kleuren): Naald.verf(verf[k], Art.Plaat.new(een, 0, 0), Art.Plaat.new(Plaatje.kast(naam, k), 0, 0))
	elif wie == "portret":
		for g: String in GEVOEL:
			for m in 4:
				var p := Plaatje.portret(naam, 0, g, MOND[m])
				if p == null: continue
				if vel_.zet(g, m, 4, p):
					for k in range(1, kleuren): Naald.verf(verf[k], p, Plaatje.portret(naam, k, g, MOND[m]))
	else:
		var los: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/kleren/bloot/%s.json" % [uit, wie]))
		var kale := Image.load_from_file("%s/kleren/bloot/%s.png" % [uit, wie])
		var d := dier(wie)
		var k0 := Lijst.verf(naam, 0, wie)
		for h: String in houdingen(wie):
			for r: int in [0, 3, 1, 2]:
				var n: Array = los["platen"][h][r]
				var w: Array = los["vlak"][n[0]]
				var kaal := Art.Plaat.new(kale.get_region(Rect2i(w[0], w[1], w[2], w[3])), int(n[1]), int(n[2]))
				var q := beeld(d, naam, 0, h, r)
				var p := Naald.laag(d, q[0], kaal, q[1], r in [2, 3])
				if p == null or not vel_.zet(h, r, 4, p): continue
				for k in range(1, kleuren):
					var z: Dictionary = q[1].duplicate()
					var anders := Lijst.verf(naam, k)
					z["kl"] = (z["kl"] as Array).duplicate()
					for i in z["eigen"].size(): if z["eigen"][i]: z["kl"][i] = anders[k0.find(z["kl"][i])] if z["kl"][i] in k0 else z["kl"][i]
					d.stofkl = anders
					Naald.verf(verf[k], p, Naald.laag(d, d._teken(z, 0 if r in [0, 3] else 1, r in [2, 3]), kaal, z, r in [2, 3]))
					d.stofkl = k0
	vel_.bewaar("%s/kleren/%s/%s" % [uit, naam, wie])
	var f := FileAccess.open("%s/kleren/%s/%s.verf" % [uit, naam, wie], FileAccess.WRITE)
	f.store_string(var_to_str(verf))

static func samen(uit: String) -> void:
	var lijst := {}
	var kast := Image.create_empty(33 * 10, 33 * ceili(Lijst.STUKKEN.size() / 10.0), false, Image.FORMAT_RGBA8)
	var platen := PackedStringArray()
	var n := 0
	var oud := Atlas.lees(uit + "/kleren/kast") if FileAccess.file_exists(uit + "/kleren/kast.json") else null      # voor wat nu niet gebakken is
	for naam: String in Lijst.STUKKEN:
		var s: Dictionary = Lijst.STUKKEN[naam]
		lijst[naam] = {"naam": s["naam"], "soort": s["soort"], "voor": Lijst.voor(naam), "kleuren": s["kleuren"].keys(), "grap": s.get("grap", false)}
		if s.has("wenk"): lijst[naam]["wenk"] = s["wenk"]
		var nieuw := FileAccess.file_exists("%s/kleren/%s/kast.png" % [uit, naam])
		if not nieuw and (oud == null or not oud._namen.has(naam)): push_error("%s is nog nooit gebakken" % naam); continue
		var img: Image = Image.load_from_file("%s/kleren/%s/kast.png" % [uit, naam]) if nieuw else oud._beeld[oud._namen[naam][0]]
		var o := Vector2i(n % 10 * 33, n / 10 * 33)
		kast.blit_rect(img, Rect2i(0, 0, 32, 32), o)
		platen.append('  "%s":{"x":%d,"y":%d,"b":32,"h":32,"dx":0,"dy":0}' % [naam, o.x, o.y])
		n += 1
		if not nieuw: continue
		# alle verf van dit stuk bij elkaar; de meeste stemmen gelden als een kleur twee kanten op zou kunnen
		var verf := {}
		var twijfel := 0
		for k in range(1, s["kleuren"].size()):
			var tel := {}
			for wie: String in Lijst.dieren(naam) + ["portret", "kast"]:
				var pad := "%s/kleren/%s/%s.verf" % [uit, naam, wie]
				if not FileAccess.file_exists(pad): continue
				var v: Dictionary = str_to_var(FileAccess.get_file_as_string(pad))[k]
				for c: int in v:
					if not tel.has(c): tel[c] = {}
					for w: int in v[c]: tel[c][w] = tel[c].get(w, 0) + v[c][w]
			var over := {}
			for c: int in tel:
				var beste: int = tel[c].keys().reduce(func(a: int, b: int) -> int: return a if tel[c][a] >= tel[c][b] else b)
				if tel[c].size() > 1: twijfel += tel[c].values().reduce(func(a: int, b: int) -> int: return a + b) - tel[c][beste]
				if beste != c: over["%06x" % c] = "%06x" % beste
			verf[s["kleuren"].keys()[k]] = over
		if twijfel > 0: print("MELDING %s: %d pixels kregen in een andere kleur niet precies hun eigen tint" % [naam, twijfel])
		_schrijf("%s/kleren/%s/verf.json" % [uit, naam], JSON.stringify(verf))
	Atlas._png(kast, "%s/kleren/kast.png" % uit)
	_schrijf("%s/kleren/kast.json" % uit, '{"platen":{\n' + ",\n".join(platen) + "\n}}\n")
	var r := PackedStringArray()
	for naam: String in lijst: r.append(' "%s": %s' % [naam, JSON.stringify(lijst[naam], "", false)])
	_schrijf("%s/kleren.json" % uit, "{\n" + ",\n".join(r) + "\n}\n")

static func _schrijf(pad: String, tekst: String) -> void:
	var f := FileAccess.open(pad, FileAccess.WRITE)
	f.store_string(tekst)
	f.close()

## Een vel waarin gelijke platen een keer staan.
class _Vel extends RefCounted:
	var beelden: Array[Image] = []
	var nummer := {}
	var platen := {}
	## true = deze plaat stond er nog niet in
	func zet(naam: String, i: int, n: int, p: Art.Plaat) -> bool:
		var s := "%dx%d:%s" % [p.img.get_width(), p.img.get_height(), Marshalls.raw_to_base64(p.img.get_data()).md5_text()]
		var nieuw := not nummer.has(s)
		if nieuw:
			nummer[s] = beelden.size()
			beelden.append(p.img)
		if not platen.has(naam):
			platen[naam] = []
			for _j in n: platen[naam].append(0)
		platen[naam][i] = [nummer[s], p.dx, p.dy]
		return nieuw
	func bewaar(pad: String) -> void:
		DirAccess.make_dir_recursive_absolute(pad.get_base_dir())
		var los := {}
		var opp := 0
		for i in beelden.size():
			los["%05d" % i] = Art.Plaat.new(beelden[i], 0, 0)
			opp += (beelden[i].get_width() + 1) * (beelden[i].get_height() + 1)
		var at := Teken.atlas(los, clampi(ceili(sqrt(opp) * 1.1), 32, 768))
		var kl := {}
		for c in (at[0] as Image).get_data().to_int32_array(): kl[c] = true
		if kl.size() <= 256: Teken.bewaar(at[0], pad + ".png")          # met een palet: een derde kleiner, zonder verlies
		else: Atlas._png(at[0], pad + ".png")
		var vlak := []
		for i in beelden.size():
			var q: Dictionary = at[1]["%05d" % i]
			vlak.append([q.x, q.y, q.b, q.h])
		var ook := {}
		for h: String in Rollen.OOK: if platen.has(Rollen.OOK[h]): ook[h] = Rollen.OOK[h]
		var f := FileAccess.open(pad + ".json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"vlak": vlak, "platen": platen, "ook": ook}, "", false).replace(".0", ""))
		f.close()
