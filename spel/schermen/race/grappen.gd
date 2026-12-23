# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij elke hindernis gebeurt: een functie per hindernis, `<loop>_<wat>(o, goed)`. `o` is wat er op de weg ligt (leg()); de loper staat ervoor en is
## aan het eind erlangs. Past de tip, dan neemt hij hem prachtig. Past hij niet, dan doet hij het ook: `await zeg()` is wat daar dan van gezegd wordt.

const Baan := preload("res://schermen/race/baan.gd")
const NA := {"slak": 74.0, "paard": 96.0}

var v: Control                          ## de vorm: voor tweens, wacht en de zin
var b: Baan
var ik: Baan.Loper
var loop := "slak"
var zeg: Callable

func _init(vorm: Control, baan: Baan, loop_: String) -> void:
	v = vorm
	b = baan
	ik = baan.ik
	loop = loop_

# ------------------------------------------------------------------ bewegen

func naar(o: Variant, wat: String, tot: Variant, s: float, tr := Tween.TRANS_SINE, ea := Tween.EASE_IN_OUT) -> void:
	if Hoofd.rust:
		if o is Object: o.set(wat, tot)
		else: o[wat] = tot
		await v.wacht(0)
		return
	var van: Variant = o.get(wat) if o is Object else o[wat]
	await v.create_tween().tween_method(func(w: Variant) -> void:
		if o is Object: o.set(wat, w)
		else: o[wat] = w, van, tot, s).set_trans(tr).set_ease(ea).finished

## Loopt naar x in s tellen, in deze houding; daarna is hij weer gewoon.
func ga(x: float, s: float, houding := "", tr := Tween.TRANS_SINE) -> void:
	ik.na = 0.0
	ik.houding = houding if houding != "" else "kruip" if loop == "slak" else "stap"
	ik.haast = 1.0 if houding != "" or loop == "paard" else 2.2
	await naar(ik, "x", x, s, tr)
	ik.haast = 1.0
	ik.houding = ik.gewoon

## Een boog door de lucht: omhoog en weer neer.
func boog(o: Variant, hoog: float, s: float) -> void:
	var y: float = o.y
	await naar(o, "y", y - hoog, s * 0.5, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await naar(o, "y", y, s * 0.5, Tween.TRANS_QUAD, Tween.EASE_IN)

func _vlinder() -> void:
	if Hoofd.rust: return
	var d := b.zet({"rij": ["vlinder/vliegA/0", "vlinder/vliegB/0", "vlinder/vliegC/0", "vlinder/vliegB/0"], "vel": "dieren", "ms": 110, "x": ik.x - 60.0, "y": -96.0, "r": 40.0})
	naar(d, "x", ik.x + 230.0, 4.6, Tween.TRANS_LINEAR)
	for i in 4: await boog(d, 14.0 if i % 2 else -10.0, 1.1)
	b.weg(d)

func _spat(n := 14, kracht := 70.0, r := 4.0) -> void: b.stof(ik.x, r, 0.0, n, ["schuim1", "schuim2", "schuim0"], kracht)
func _zand(n := 8, kracht := 40.0) -> void: b.stof(ik.x - 10.0, 1.0, 0.0, n, ["stof0", "stof1"], kracht, Color("e2c290") if loop == "slak" else Color("f8e4bd"))

## Wat hij ophad of bij zich droeg gaat er weer af.
func laat_los() -> void:
	for d: Dictionary in b.mee():
		b.weg(d)
		if d.get("blijft", false): continue
		var z := b.rug()
		var l := b.zet({"beeld": d.get("los", d.get("beeld", "")), "vel": d["vel"], "x": ik.x + z.x + d["x"], "y": ik.y + z.y + d["y"], "r": -2.0})
		if l["beeld"] == "": b.weg(l)
		else:
			naar(l, "x", l["x"] - 40.0, 0.9)
			naar(l, "y", -130.0 if d.get("vliegt", false) else 0.0, 0.9, Tween.TRANS_QUAD, Tween.EASE_IN)
			naar(l, "tint", Color(1, 1, 1, 0), 1.0, Tween.TRANS_EXPO, Tween.EASE_IN)
	if loop == "paard" and ik.tint != Color.WHITE:
		_zand(16, 60.0)
		naar(ik, "tint", Color.WHITE, 0.4)

# ------------------------------------------------------------------ neerleggen en doen

func leg(wat: String, x: float) -> Dictionary:
	var o := {"x": x}
	match loop + "_" + wat:
		"slak_plas", "paard_plas":
			var n := "plas" if loop == "slak" else "poel"
			o["d"] = b.zet({"beeld": n, "x": x, "r": -14.0, "y": 14.0})
			o["voor"] = b.zet({"beeld": n + "_voor", "x": x, "r": 1.0, "y": -1.0})
		"slak_blad": o["d"] = b.zet({"beeld": "blad0", "x": x, "r": -4.0, "y": 2.0})
		"slak_tak": o["d"] = b.zet({"beeld": "tak", "x": x, "r": 1.0})
		"slak_drup":
			o["d"] = b.zet({"beeld": "gieter", "x": x - 44.0, "r": -20.0, "y": -14.0})
			b.zet({"beeld": "drup", "x": x + 8.0, "r": -1.0, "valt": 72.0})
		"slak_hek":                           # het deurtje zie je pas als er geklopt is
			for n: String in ["achter", "voor0"]: o[n.left(4)] = b.zet({"beeld": "prikhek_" + n, "x": x, "r": -8.0 if n == "achter" else 8.0, "y": 8.0 if n == "achter" else -8.0})
		"slak_beest": o["d"] = b.zet({"rij": ["beest/slaap0", "beest/slaap1"], "ms": 900, "x": x, "r": -2.0})
		"slak_pompoen": o["d"] = b.zet({"beeld": "pompoen", "x": x, "r": -1.0})
		"slak_pijl": o["d"] = b.zet({"beeld": "pijl", "x": x, "r": -16.0})
		"paard_touw": for n: String in ["achter", "voor"]: o[n] = b.zet({"beeld": "touw_" + n, "x": x, "r": -9.0 if n == "achter" else 9.0, "y": 9.0 if n == "achter" else -9.0})
		"paard_kasteel": o["d"] = b.zet({"beeld": "kasteel0", "x": x, "r": -2.0})
		"paard_parasol": o["d"] = b.zet({"beeld": "parasol0", "x": x + 6.0, "r": 6.0, "y": -4.0})
		"paard_krab": o["d"] = b.zet({"rij": ["krab/loopA/3", "krab/loopB/3"], "vel": "dieren", "ms": 180, "x": x + 30.0, "r": -20.0})
		"paard_duin": o["d"] = b.zet({"beeld": "duin", "x": x + 10.0, "r": -1.0, "y": 1.0})
		"paard_meeuwen": o["rij"] = range(6).map(func(i: int) -> Dictionary: return b.zet({"rij": ["meeuw/slaap0", "meeuw/slaap1"], "ms": 800 + i * 90, "x": x - 46.0 + i * 21.0, "r": -9.0 - 5.0 * (i % 2)}))
		"paard_hek":
			for n: String in ["achter", "voor"]: o[n] = b.zet({"beeld": "wrakhek_" + n, "x": x, "r": -8.0 if n == "achter" else 8.0, "y": 8.0 if n == "achter" else -8.0})
			o["deur"] = b.zet({"beeld": "wrakdeur0", "x": x, "r": 7.0, "y": -7.0, "tint": Color(1, 1, 1, 0)})      # die is er alleen voor wie hem zoekt
	return o

func doe(wat: String, o: Dictionary, goed: bool) -> void:
	await call("_%s_%s" % [loop, wat], o, float(o["x"]), goed)
	ik.r = 0.0
	ik.y = 0.0
	ik.rot = 0.0
	ik.houding = ik.gewoon
	b.ruiter.houding = "zit"

func _slak_plas(_o: Dictionary, x: float, goed: bool) -> void:
	if goed:                               # netjes eromheen, en met een knipperlichtje van een oog
		naar(ik, "r", 24.0, 1.0)
		for i in 7: _los_later(i * 0.34, func() -> void:
			b.los("knipper", ik.x + 24.0, ik.r + 1.0, -30.0, Vector2.ZERO, 0.2)
			Geluid.speel("klik", -8.0))
		await ga(x + NA[loop], 2.6)
		await naar(ik, "r", 0.0, 0.5)
		return
	_vlinder()
	await ga(x - 52.0, 1.0, "kijk")
	naar(ik, "y", 11.0, 0.7)
	Geluid.speel("plons")
	b.ruiter.houding = "houd"
	_los_later(0.3, _spat)
	await ga(x - 6.0, 1.0, "kijk")
	for i in 2:
		naar(ik, "rot", 0.09 if i % 2 else -0.09, 0.45)
		await naar(ik, "y", 8.0 if i % 2 else 12.0, 0.45)
	await zeg.call()
	Geluid.speel("plonsje")
	naar(ik, "rot", 0.0, 0.5)
	_los_later(0.7, func() -> void: naar(ik, "y", 0.0, 0.5))
	await ga(x + NA[loop], 1.4)

func _slak_blad(o: Dictionary, x: float, goed: bool) -> void:
	if goed:                               # ogen dicht, en door
		await ga(x + NA[loop], 2.2, "knijp")
		return
	await ga(x - 38.0, 0.8)
	for i in 3:
		ik.houding = "hap"
		Geluid.speel("hap")
		o["d"]["wip"] = 0.25
		b.stof(x - 6.0, 2.0, -4.0, 5, ["blaadje0", "blaadje1", "blaadje2"], 46.0)
		await v.wacht(420)
	o["d"]["beeld"] = "blad1"
	ik.houding = "blij"
	Geluid.speel("plop")
	await zeg.call()
	await ga(x + NA[loop], 1.4)

func _slak_tak(o: Dictionary, x: float, goed: bool) -> void:
	if goed:                               # eroverheen, en het huis wiebelt
		await ga(x - 34.0, 0.7)
		b.ruiter.houding = "houd"
		naar(ik, "rot", -0.32, 0.4)
		naar(ik, "y", -13.0, 0.6)
		Geluid.speel("krak", -10.0)
		await ga(x + 4.0, 0.8)
		for i in 3: await naar(ik, "rot", 0.10 if i % 2 else -0.10, 0.18)
		naar(ik, "rot", 0.30, 0.3)
		_los_later(0.25, func() -> void: naar(ik, "y", 0.0, 0.4))
		await ga(x + 40.0, 0.7)
		naar(ik, "rot", 0.0, 0.3)
		Geluid.speel("plof", -6.0)
		_zand()
		await ga(x + NA[loop], 0.6)
		return
	await ga(x - 44.0, 0.6, "plat")
	Geluid.speel("klop")
	o["d"]["wip"] = 0.3
	naar(o["d"], "x", x + 32.0, 1.5)
	Geluid.speel("schuif")
	await ga(x - 14.0, 1.5)
	await zeg.call()
	naar(o["d"], "x", x + 128.0, 1.7)
	await ga(x + 74.0, 1.7)
	naar(o["d"], "r", 42.0, 0.7, Tween.TRANS_QUAD, Tween.EASE_IN)
	naar(o["d"], "rot", 0.5, 0.7)

func _slak_drup(_o: Dictionary, x: float, goed: bool) -> void:
	var valt := func(dx: float, op: float, na: float) -> void: _los_later(na, func() -> void:
		b.los("drup", x + dx, 2.0, -64.0, Vector2(0, 40), op, 260.0)
		_los_later(op, func() -> void:
			b.los("spat", x + dx, 3.0, -64.0 + 40.0 * op + 130.0 * op * op, Vector2(0, -8), 0.18)
			Geluid.speel("druppel", -4.0)))
	if goed:                               # plop, in huis; het huis glijdt zelf door
		Geluid.speel("plop")
		b.ruiter.houding = "houd"
		for i in 4: valt.call(-2.0 + i * 4.0, 0.34, 0.1 + i * 0.42)
		naar(ik, "rot", 0.08, 0.3)
		await ga(x + 40.0, 1.7, "huis")
		naar(ik, "rot", 0.0, 0.2)
		await v.wacht(250)
		Geluid.speel("plop")
		await ga(x + NA[loop], 0.7)
		return
	await ga(x - 19.0, 1.0, "oog4")
	ik.houding = "oog4"
	for i in 2:
		valt.call(0.0 if i == 0 else 9.0, 0.18, 0.0)
		await v.wacht(190)
		ik.doe("knijp", 0.45)
		await v.wacht(700)
		ik.houding = "oog4"
	await zeg.call()
	await ga(x + NA[loop], 1.4)

func _slak_hek(o: Dictionary, x: float, goed: bool) -> void:
	if not goed:
		await ga(x - 46.0, 0.8)
		for i in 3:
			Geluid.speel("klop")
			o["voor"]["wip"] = 0.2
			ik.doe("knijp", 0.18)
			await v.wacht(420)
		var mier := b.zet({"beeld": "mier/loop0", "x": x + 4.0, "r": 4.0, "y": -4.0, "spiegel": true, "tint": Color(1, 1, 1, 0)})
		for i in 2:                         # open, kijken, dicht, en weer open
			o["voor"]["beeld"] = "prikhek_voor1"
			mier["tint"] = Color.WHITE
			Geluid.speel("piep")
			await v.wacht(700)
			if i == 1: break
			o["voor"]["beeld"] = "prikhek_voor2"
			mier["tint"] = Color(1, 1, 1, 0)
			Geluid.speel("klop")
			await v.wacht(500)
		mier["beeld"] = "mier/praat"
		await zeg.call()
		mier["beeld"] = "mier/loop0"
		naar(mier, "x", x + 150.0, 2.2)
	Geluid.speel("schuiffluit_neer")       # plat als een koek eronderdoor
	b.ruiter.houding = "houd"
	await ga(x + 48.0, 2.2, "plat")
	Geluid.speel("plop")
	ik.houding = "blij"
	await ga(x + NA[loop], 0.6)

func _slak_beest(o: Dictionary, x: float, goed: bool) -> void:
	for i in 4: _los_later(i * 0.7, func() -> void: if o["d"].has("rij"): b.los("z", x + 20.0, 0.0, -24.0, Vector2(9, -16), 1.1))
	if goed:                               # op zijn tenen, en die heeft hij niet
		Geluid.speel("snurk", -6.0)
		naar(ik, "r", 17.0, 0.7)
		for i in 5: _los_later(0.2 + i * 0.5, func() -> void: Geluid.speel("tinkel", -14.0))
		await ga(x + NA[loop], 3.0, "tenen")
		await naar(ik, "r", 0.0, 0.4)
		return
	await ga(x - 50.0, 0.7)
	ik.houding = "blij"
	Geluid.speel("hee")
	b.schud = 1.0
	await v.wacht(500)
	o["d"].erase("rij")
	o["d"]["beeld"] = "beest/wakker"
	await boog(o["d"], 16.0, 0.4)
	naar(o["d"], "x", ik.x - 26.0, 0.8)
	await boog(o["d"], 58.0, 0.8)
	b.weg(o["d"])
	b.zet({"op": true, "beeld": "beest/blij", "x": -13.0, "y": 3.0, "r": -1.0, "vliegt": true})
	Geluid.speel("boing")
	await zeg.call()
	await ga(x + NA[loop], 1.8)

func _slak_pompoen(o: Dictionary, x: float, goed: bool) -> void:
	if goed:                               # achterlangs
		naar(ik, "r", -15.0, 0.7)
		await ga(x + NA[loop], 2.4)
		await naar(ik, "r", 0.0, 0.5)
		return
	var p: Dictionary = o["d"]
	v.set("_rel", 0.0)                       # Vlug komt meeduwen
	await ga(x - 62.0, 0.8)
	for i in 2:                             # duwen, en hij duwt terug
		ik.houding = "vaart"
		Geluid.speel("schuif")
		naar(p, "rot", 0.12, 0.4)
		await naar(ik, "x", x - 54.0, 0.4)
		naar(p, "rot", -0.08, 0.3)
		await naar(ik, "x", x - 66.0, 0.3)
	await zeg.call()
	Geluid.speel("boing")
	b.ruiter.houding = "houd"
	ik.houding = "oog4"
	naar(ik, "x", x, 0.6)
	await naar(ik, "y", -70.0, 0.6, Tween.TRANS_BACK, Tween.EASE_OUT)
	Geluid.speel("rommel")
	naar(p, "rot", 6.2, 2.0, Tween.TRANS_SINE, Tween.EASE_IN)
	naar(p, "x", x + 92.0, 2.0, Tween.TRANS_SINE, Tween.EASE_IN)
	for i in 6: _los_later(i * 0.3, func() -> void: b.stof(p["x"], 2.0, 0.0, 3, ["stof0", "stof1"], 40.0, Color("e2c290")))
	await naar(ik, "x", x + 92.0, 2.0, Tween.TRANS_SINE, Tween.EASE_IN)
	naar(p, "rot", 13.0, 1.4, Tween.TRANS_LINEAR)
	naar(p, "x", x + 330.0, 1.4, Tween.TRANS_LINEAR)
	_los_later(1.4, b.weg.bind(p))
	await naar(ik, "y", 0.0, 0.4, Tween.TRANS_QUAD, Tween.EASE_IN)
	Geluid.speel("plof")
	b.schud = 2.0
	_zand(12)
	if Hoofd.rust: b.weg(p)

func _slak_pijl(o: Dictionary, x: float, goed: bool) -> void:
	if goed:
		Geluid.speel("tinkel")
		o["d"]["wip"] = 0.3
		ik.houding = "blij"
		await v.wacht(500)
		await ga(x + NA[loop], 1.9)
		return
	b.volgt = false                         # de andere kant op, en dan een tijdje niets
	v.set("_rel", 150.0)
	ik.spiegel = true
	await ga(b.cam - 60.0, 1.6)
	b.ander.doe("gaap", 1.2)
	await v.wacht(700)
	Geluid.speel("plop")
	b.zet({"op": true, "beeld": "tomaat", "x": 25.0, "y": 3.0, "r": 1.0})
	ik.spiegel = false
	await ga(x - 50.0, 1.7)
	b.volgt = true
	ik.houding = "blij"
	await zeg.call()
	await ga(x + NA[loop], 1.7)

# ------------------------------------------------------------------ Draf

func _spring(x0: float, x1: float, hoog: float) -> void:
	Geluid.speel("hoeven")
	await ga(x0, 0.55, "galop", Tween.TRANS_QUAD)
	Geluid.speel("zwiep")
	_zand(10, 60.0)
	ik.houding = "spring0"
	b.ruiter.houding = "houd"
	_los_later(0.24, func() -> void: ik.houding = "spring1")
	_los_later(0.66, func() -> void: ik.houding = "spring2")
	boog(ik, hoog, 0.95)
	await naar(ik, "x", x1, 0.95, Tween.TRANS_LINEAR)
	Geluid.speel("plof")
	_zand(12, 60.0)
	await ga(x1 + 26.0, 0.4, "galop")

func _paard_plas(_o: Dictionary, x: float, goed: bool) -> void:
	if goed:
		await _spring(x - 92.0, x + 92.0, 44.0)
		return
	_vlinder()
	await ga(x - 84.0, 0.9, "stap")
	naar(ik, "y", 16.0, 0.7)
	_los_later(0.4, func() -> void: Geluid.speel("plons"))
	_los_later(0.5, _spat)
	await ga(x - 4.0, 1.4, "stap")
	ik.houding = "kijk"
	await v.wacht(500)
	await zeg.call()
	for i in 4: _los_later(i * 0.3, func() -> void:
		_spat(6)
		Geluid.speel("spetter", -6.0))
	_los_later(0.9, func() -> void: naar(ik, "y", 0.0, 0.4))
	await ga(x + NA[loop], 1.5, "stap")

func _paard_touw(o: Dictionary, x: float, goed: bool) -> void:
	if goed:                               # vier voeten, netjes na elkaar
		await ga(x - 44.0, 0.8, "stap")
		for i in 4:
			Geluid.speel("tinkel", -10.0)
			boog(ik, 5.0, 0.5)
			await ga(x - 44.0 + 27.0 * (i + 1), 0.55, "sluip")
		await ga(x + NA[loop], 0.6, "stap")
		return
	await ga(x - 66.0, 0.7, "stap")
	b.ruiter.houding = "houd"
	Geluid.speel("plof")
	await ga(x - 14.0, 1.6, "lig")
	ik.houding = "lig"
	for d: String in ["achter", "voor"]: o[d]["wip"] = 0.4
	await zeg.call()
	await ga(x + 66.0, 1.9, "lig")
	await ga(x + NA[loop], 0.5, "blij")

func _paard_kasteel(o: Dictionary, x: float, goed: bool) -> void:
	if not goed:
		await ga(x - 74.0, 0.8, "stap")
		for i in 3:
			ik.houding = "klop"
			Geluid.speel("klop")
			o["d"]["wip"] = 0.2
			await v.wacht(420)
		o["d"]["beeld"] = "kasteel1"
		Geluid.speel("poef")
		b.stof(x, 6.0, -20.0, 22, ["stof0", "stof1", "stof2"], 56.0, Color("f8e4bd"))
		ik.houding = "praat0"
		await v.wacht(500)
		await zeg.call()
	naar(ik, "r", 26.0, 0.7)
	Geluid.speel("hoeven")
	await ga(x + NA[loop], 1.5, "galop" if goed else "stap")
	await naar(ik, "r", 0.0, 0.4)

func _paard_parasol(o: Dictionary, x: float, goed: bool) -> void:
	if goed:
		await ga(x - 66.0, 0.8, "stap")
		b.ruiter.houding = "houd"
		await ga(x + 62.0, 1.7, "buig")
		await ga(x + NA[loop], 0.5, "blij")
		return
	await ga(x - 38.0, 1.0, "stap")
	Geluid.speel("plop")
	b.weg(o["d"])
	b.zet({"op": true, "beeld": "parasol1", "x": 22.0, "y": -41.0, "r": 1.0})
	ik.houding = "kijk"
	await v.wacht(600)
	await zeg.call()
	await ga(x + NA[loop], 1.7, "stap")

func _paard_krab(o: Dictionary, x: float, goed: bool) -> void:
	var k: Dictionary = o["d"]
	if goed:                               # hij wacht, en de krab groet
		naar(k, "x", x - 10.0, 2.2, Tween.TRANS_LINEAR)
		await naar(k, "r", 30.0, 2.2, Tween.TRANS_LINEAR)
		k["rij"] = ["krab/knipA/3", "krab/knipB/3"]
		Geluid.speel("klik")
		ik.houding = "klop"
		await v.wacht(900)
		k["rij"] = ["krab/loopA/3", "krab/loopB/3"]
		await ga(x + NA[loop], 1.4, "stap")
		return
	naar(k, "r", 0.0, 0.8)
	naar(k, "x", x - 6.0, 0.8)
	await ga(x - 66.0, 0.9, "stap")
	ik.houding = "klop1"
	await v.wacht(500)
	b.weg(k)
	b.zet({"op": true, "rij": ["krab/knipA/3", "krab/knipB/3"], "vel": "dieren", "ms": 260, "x": 38.0, "y": 48.0, "r": 1.0, "los": "krab/rust/3"})
	Geluid.speel("boing")
	await zeg.call()
	await ga(x + NA[loop], 2.0, "stap")

func _duin(u: float) -> float: return -44.0 * pow(sin(clampf(u, 0.0, 1.0) * PI), 1.5)

func _paard_duin(_o: Dictionary, x: float, goed: bool) -> void:
	var over := func(van: float, tot: float, s: float, houding: String) -> void:
		ik.houding = houding
		var stap := func(u: float) -> void:
			ik.x = x + 10.0 - 90.0 + 180.0 * u
			ik.y = _duin(u)
			ik.rot = 0.0 if houding == "rol" else clampf((_duin(u + 0.04) - _duin(u - 0.04)) / 14.4, -0.4, 0.4) * 0.7
		if Hoofd.rust:
			stap.call(tot)
			await v.wacht(0)
		else: await v.create_tween().tween_method(stap, van, tot, s).set_trans(Tween.TRANS_SINE).finished
	await ga(x - 80.0, 0.5, "stap")
	await over.call(0.0, 0.5, 1.7, "stap")
	ik.houding = "blij0"
	if goed:                               # boven is het uitzicht
		Geluid.speel("golf")
		await v.wacht(1100)
		await over.call(0.5, 1.0, 1.2, "stap")
		return
	b.ruiter.houding = "houd"
	Geluid.speel("schuiffluit_neer")
	naar(ik, "tint", Color("f6dca8"), 1.2)
	for i in 5: _los_later(i * 0.25, func() -> void: _zand(6))
	await over.call(0.5, 1.0, 1.5, "rol")
	ik.houding = "rol"
	await v.wacht(500)
	await zeg.call()

func _paard_meeuwen(o: Dictionary, x: float, goed: bool) -> void:
	var rij: Array = o["rij"]
	if goed:
		naar(ik, "r", 8.0, 0.6)
		for i in 5: _los_later(0.3 + i * 0.6, func() -> void: Geluid.speel("tinkel", -14.0))
		await ga(x + NA[loop], 3.4, "sluip")
		naar(ik, "r", 0.0, 0.3)
		return
	await ga(x - 104.0, 0.5, "stap")
	ik.houding = "blij1"
	Geluid.speel("hinnik")
	b.schud = 1.5
	await v.wacht(400)
	Geluid.speel("vleugels")
	Geluid.speel("meeuw")
	for i in rij.size():
		rij[i]["rij"] = ["meeuw/vlieg0", "meeuw/vlieg1"]
		rij[i]["ms"] = 120.0
		naar(rij[i], "y", -92.0 - 9.0 * (i % 3), 0.7)
		naar(rij[i], "x", ik.x - 40.0 + i * 16.0, 1.5)
	await v.wacht(1500)
	for i in rij.size():                     # en dan zitten ze, van staart tot kop
		b.weg(rij[i])
		var q: Array = [[-34, 5], [-22, 1], [-10, -2], [12, -4], [22, -22], [32, -30]][i]
		b.zet({"op": true, "beeld": "meeuw/zit", "x": q[0], "y": q[1], "r": -1.0 if i < 3 else 1.0, "vliegt": true, "los": "meeuw/vlieg0"})
		Geluid.speel("plop", -6.0)
		await v.wacht(130)
	ik.houding = "praat0"
	await zeg.call()
	await ga(x + NA[loop], 1.8, "stap")

func _paard_hek(o: Dictionary, x: float, goed: bool) -> void:
	if goed:                               # een lange aanloop
		await ga(ik.x - 34.0, 0.8, "stap")
		ik.houding = "klop"
		_zand()
		await v.wacht(500)
		Geluid.speel("hinnik")
		await _spring(x - 74.0, x + 78.0, 54.0)
		return
	await ga(x - 72.0, 0.9, "stap")
	ik.houding = "kijk"
	await v.wacht(500)
	o["achter"]["beeld"] = "wrakhek_achter1"
	o["deur"]["tint"] = Color.WHITE
	b.stof(x, 7.0, -24.0, 10, ["schuim0", "schuim1"], 40.0)
	Geluid.speel("plop")
	await v.wacht(600)
	o["deur"]["beeld"] = "wrakdeur1"
	Geluid.speel("piep")
	await v.wacht(500)
	await ga(x + 62.0, 1.8, "stap")
	o["deur"]["beeld"] = "wrakdeur0"
	Geluid.speel("klop")
	await v.wacht(300)
	await zeg.call()
	await ga(x + NA[loop], 0.6, "stap")

# ------------------------------------------------------------------ het derde kaartje

func lol(nr: int) -> void:
	match [loop, nr]:
		["slak", 0]:
			b.reuzen.append({"plaat": "konijn@knol", "gevoel": "blij", "x": ik.x + 120.0, "op": 0.0})
			await naar(b.reuzen[-1], "op", 1.0, 0.5, Tween.TRANS_BACK, Tween.EASE_OUT)
			for i in 4:
				ik.houding = "oog4" if i % 2 == 0 else "oog1"
				await v.wacht(260)
		["paard", 0]:
			ik.houding = "klop"
			Geluid.speel("scheepshoorn")
			await v.wacht(1200)
		["slak", 1], ["paard", 1]:
			ik.houding = "praat"
			for i in 4: _los_later(i * 0.3, func() -> void: Geluid.toon("tinkel", [0, 4, 7, 5][i], -8.0))
			b.ruiter.houding = "juich"
			await v.wacht(1400)
		["slak", 2]:
			ik.houding = "praat"
			await v.wacht(1300)
			b.ander.doe("blij", 2.0)
			Geluid.speel("lach")
		["paard", 2]:
			ik.doe("blij0", 0.5)
			b.los("knipper", ik.x + 40.0, 2.0, -74.0, Vector2(-20, -10), 1.0)
			Geluid.speel("tinkel")
			await v.wacht(500)
			b.ander.doe("blij", 2.0)
	await zeg.call()
	for d in b.reuzen: naar(d, "op", 0.0, 0.5)
	b.ruiter.houding = "zit"
	ik.houding = ik.gewoon

func _los_later(s: float, f: Callable) -> void:
	if Hoofd.rust: return
	v.create_tween().tween_callback(f).set_delay(maxf(s, 0.01))
