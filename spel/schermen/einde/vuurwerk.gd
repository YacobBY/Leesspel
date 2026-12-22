# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Vuurpijlen en snippers, in kunstpixels. Zacht: bloemen van licht die open gaan en uitdoven, zonder flits.
##   w.pijl(Vector2(90, 60))      een vuurpijl die daar openbloeit      w.snippers(Rect2(...), 40)

const KLEUR := [["fff6cc", "fbd673", "db8a5e"], ["ffe6ea", "f3a9ba", "985572"], ["e2f6ea", "9dd5bf", "4b7f77"], ["d9ecfa", "8dbce4", "527eb2"], ["f0e6fa", "beaadf", "806eab"]]
const SNIPPER := ["f8c2d1", "ffe9a0", "9dd5bf", "8dbce4", "dacbf0", "f9b9a8"]
const MEEST := 7                        ## pijlen tegelijk

var bodem := 200.0                      ## rij waar de pijlen vandaan komen
var _pijlen: Array[Dictionary] = []
var _snippers: Array[Dictionary] = []

func pijl(waar: Vector2, wacht := 0.0) -> void:
	if Hoofd.rust or _pijlen.size() >= MEEST: return
	var stralen: Array[Vector2] = []
	var n := 26
	var hart := randf() < 0.2
	for i in n:
		var a := TAU * i / n
		if hart: stralen.append(Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) * 2.0)
		else: stralen.append(Vector2.from_angle(a) * (37.0 if i % 2 else 22.0) * randf_range(0.94, 1.06))
	_pijlen.append({"p": waar, "t": -wacht, "op": 0.55, "s": stralen, "k": KLEUR.pick_random(), "x": randf_range(-14.0, 14.0), "knal": false})
	set_process(true)

func snippers(vlak: Rect2, aantal: int) -> void:
	if Hoofd.rust: return
	for i in aantal:
		_snippers.append({"p": vlak.position + vlak.size * Vector2(randf(), randf()), "v": randf_range(16.0, 30.0), "f": randf() * TAU, "k": Color(SNIPPER[i % SNIPPER.size()]), "t": randf_range(4.0, 8.0)})
	set_process(true)

func bezig() -> bool:
	return not _pijlen.is_empty() or not _snippers.is_empty()

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	for q in _pijlen:
		q["t"] += delta
		if not q["knal"] and q["t"] >= q["op"]:
			q["knal"] = true
			Geluid.speel("poef", -7.0)
	_pijlen = _pijlen.filter(func(q: Dictionary) -> bool: return q["t"] < q["op"] + 1.7)
	for s in _snippers:
		s["t"] -= delta
		s["f"] += delta * 4.0
		s["p"] += Vector2(sin(s["f"]) * 14.0 - 6.0, s["v"]) * delta
	_snippers = _snippers.filter(func(s: Dictionary) -> bool: return s["t"] > 0.0)
	queue_redraw()
	if not bezig(): set_process(false)

func _draw() -> void:
	for q in _pijlen:
		var t: float = q["t"]
		if t < 0.0: continue
		if t < q["op"]:
			for i in 7:
				var u := (t - i * 0.018) / float(q["op"])
				if u < 0.0: continue
				var y := lerpf(bodem, q["p"].y, 1.0 - pow(1.0 - u, 2.2))
				_punt(Vector2(q["p"].x + q["x"] * (1.0 - u), y), 2.0 if i == 0 else 1.0, Color(q["k"][0 if i < 2 else 1], 1.0 - i * 0.13))
			continue
		var b: float = (t - q["op"]) / 1.7
		var open := 1.0 - pow(1.0 - minf(1.0, b * 1.5), 3.0)
		for i in q["s"].size():
			var s: Vector2 = q["s"][i]
			for staart in 3:
				var o := maxf(0.0, open - staart * 0.09)
				var p: Vector2 = q["p"] + s * o + Vector2(0, 26.0 * b * b)
				var a := clampf((1.0 - b) * 1.8, 0.0, 1.0) * (1.0 - staart * 0.3)
				if b > 0.5 and (i + int(t * 12.0)) % 3 == 0: a *= 0.25          # nafonkelen
				_punt(p, 2.0 if staart == 0 and b < 0.7 else 1.0, Color(q["k"][0 if b < 0.25 else 1 if b < 0.7 else 2], a))
	for s in _snippers:
		var breed := 3.0 if absf(sin(s["f"])) > 0.5 else 1.0
		draw_rect(Rect2(s["p"].round(), Vector2(breed, 2.0)), Color(s["k"], minf(1.0, s["t"])))

func _punt(p: Vector2, maat: float, k: Color) -> void:
	draw_rect(Rect2(p.round(), Vector2(maat, maat)), k)
