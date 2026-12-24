# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Alles wat klein is en beweegt in het kikkerkoor: de belletjes, pufjes, druppels, kringen, het briefje, en wat het na het lied regent. In kunstpixels,
## met een eigen _draw: geen losse nodes. Staat hier en niet bij het koor, want de wereld laat er ook een zanger mee zingen die niet in het koor zit (Boem in de kas).
##   bel("h", van, x, y)          een belletje dat van `van` naar (x, y) stijgt en daar blijft hangen tot plop(); blijft = false: het knapt vanzelf
##   pff(waar, kant)  spat(waar, n)  kring(waar)  hap(van, naar)  brief(naar, ms)  regen("jam", vak, s)

const HOOG := {"l": 40.0, "m": 64.0, "h": 88.0}      ## zo hoog stijgt een belletje boven wie zingt
const STIJGT := 0.62                                  ## s
const MEEST := 150

var _lijst: Array[Dictionary] = []
var _buien: Array[Dictionary] = []

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)

static func plaat(naam: String) -> Platen.Plaat:
	return Platen.plaat("koor", naam)

func _erbij(d: Dictionary) -> void:
	if Hoofd.rust: return
	if _lijst.size() >= MEEST: _lijst.pop_front()
	_lijst.append({"t": -float(d.get("na", 0.0))}.merged(d))
	set_process(true)

func bel(noot: String, van: Vector2, naar: Vector2, blijft := true, klein := false) -> void:
	_erbij({"s": "bel", "b": ("belklein/" if klein else "bel/") + noot, "van": van, "naar": naar, "blijft": blijft, "klein": klein, "f": randf() * TAU, "knapt": -1.0})

## Alle belletjes knappen, van links naar rechts.
func plop() -> void:
	var over := _lijst.filter(func(d: Dictionary) -> bool: return d["s"] == "bel" and d["blijft"])
	over.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["naar"].x < b["naar"].x)
	for i in over.size():
		over[i]["blijft"] = false
		over[i]["knapt"] = maxf(over[i]["t"], STIJGT) + i * 0.07

func pff(waar: Vector2, weg: Vector2, n := 4) -> void:
	for i in n: _erbij({"s": "pff", "na": i * 0.06, "p": waar, "v": weg.rotated(randf_range(-0.35, 0.35)) * randf_range(0.7, 1.2), "duur": 0.55})

func spat(waar: Vector2, n := 7, hard := 1.0) -> void:
	for i in n: _erbij({"s": "spat", "p": waar + Vector2(randf_range(-7, 7), 0), "v": Vector2((i + 0.5) / n * 2.0 - 1.0, 0) * 46.0 * hard + Vector2(0, randf_range(-95, -55) * hard), "duur": 0.6, "b": i % 2})

func kring(waar: Vector2) -> void: _erbij({"s": "kring", "p": waar, "duur": 0.5})

## Een snippertje van het kaartje vliegt naar een open bek.
func hap(van: Vector2, naar: Vector2, ms := 260.0) -> void: _erbij({"s": "hap", "van": van, "naar": naar, "duur": ms / 1000.0})

## Een brief dwarrelt naar beneden en komt na `ms` op `naar` aan.
func brief(naar: Vector2, ms: float, boven := 150.0) -> void: _erbij({"s": "brief", "naar": naar, "boven": boven, "duur": ms / 1000.0})

## Het regent iets binnen `vak`, `s` seconden lang. Wat valt blijft even liggen.
func regen(wat: String, vak: Rect2, s: float, per_s := 11.0) -> void:
	_buien.append({"wat": wat, "vak": vak, "over": s, "wacht": 0.0, "per": per_s})
	set_process(true)

func regent() -> bool: return not _buien.is_empty()
func aantal(soort := "") -> int: return _lijst.filter(func(d: Dictionary) -> bool: return soort == "" or d["s"] == soort).size()

func leeg() -> void:
	_lijst.clear()
	_buien.clear()
	queue_redraw()

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	for b in _buien:
		b["over"] -= delta
		b["wacht"] -= delta
		while b["wacht"] <= 0.0 and b["over"] > 0.0:
			b["wacht"] += 1.0 / b["per"]
			var v: Rect2 = b["vak"]
			# overal in het vak, en wat verder vooraan ligt later
			_erbij({"s": "val", "wat": b["wat"], "p": Vector2(randf_range(v.position.x, v.end.x), v.position.y - randf_range(0, 14)), "grond": v.end.y - randf_range(0, 0.22) * v.size.y,
				"v": Vector2(randf_range(-4, 4), randf_range(20, 50)), "ligt": -1.0, "k": randi() % 2, "duur": 9.0})
	_buien = _buien.filter(func(b: Dictionary) -> bool: return b["over"] > 0.0)
	var over: Array[Dictionary] = []
	for d in _lijst:
		d["t"] += delta
		if d["t"] < 0.0:
			over.append(d)
			continue
		match str(d["s"]):
			"pff":
				d["p"] += d["v"] * delta
				d["v"] *= 1.0 - 3.0 * delta
			"spat":
				d["v"].y += 330.0 * delta
				d["p"] += d["v"] * delta
			"val":
				if d["ligt"] < 0.0:
					d["v"].y += 210.0 * delta
					d["p"] += d["v"] * delta
					if d["p"].y >= d["grond"]:
						d["p"].y = d["grond"]
						if d["wat"] != "jam" and d["v"].y > 90.0:       # een laars en een hoed stuiteren een keer
							d["v"].y *= -0.35
							d["k"] = 1 - int(d["k"])
						else:
							d["ligt"] = d["t"]
							d["duur"] = d["t"] + 0.9
			"bel":
				if d["knapt"] < 0.0 and not d["blijft"] and d["t"] > STIJGT + 0.25: d["knapt"] = d["t"]
		var af: bool = d["knapt"] >= 0.0 and d["t"] > d["knapt"] + 0.16 if d["s"] == "bel" else d["t"] >= d["duur"]
		if not af: over.append(d)
	_lijst = over
	queue_redraw()
	if _lijst.is_empty() and _buien.is_empty(): set_process(false)

func _teken(naam: String, p: Vector2, kleur := Color.WHITE) -> void:
	var q := plaat(naam)
	if q != null: draw_texture(q.tex, p.round() + q.schuif, kleur)

func _draw() -> void:
	for d in _lijst:
		var t: float = d["t"]
		if t < 0.0: continue
		match str(d["s"]):
			"bel":
				var deel := 1.0 - pow(1.0 - clampf(t / STIJGT, 0.0, 1.0), 2.4)
				var p: Vector2 = d["van"].lerp(d["naar"], deel) + Vector2(sin(d["f"] + t * 4.6) * 2.2 * minf(1.0, t * 2.0), sin(d["f"] + t * 2.3) * 1.2)
				if d["knapt"] >= 0.0 and t >= d["knapt"]: _teken("plop#%d" % clampi(int((t - d["knapt"]) / 0.055), 0, 2), p)
				elif d["klein"] or t < 0.1: _teken("belklein/" + str(d["b"]).get_slice("/", 1), p)
				else: _teken("%s#%d" % [d["b"], 1 if t < 0.2 or fmod(t + d["f"], 1.1) < 0.18 else 0], p)
			"pff": _teken("pff#%d" % clampi(int(t / d["duur"] * 3.0), 0, 2), d["p"])
			"spat": _teken("spat#%d" % d["b"], d["p"])
			"kring": _teken("kring#%d" % clampi(int(t / d["duur"] * 4.0), 0, 3), d["p"])
			"hap":
				var deel: float = t / d["duur"]
				_teken("hap/0", d["van"].lerp(d["naar"], deel) - Vector2(0, sin(deel * PI) * 16.0))
			"brief":
				var deel: float = t / d["duur"]
				var zij := sin(deel * TAU * 1.5) * 26.0 * (1.0 - deel)
				_teken("brief#%d" % [1, 0, 3, 2][int(deel * 11.0) % 4] if deel < 0.86 else "brief#0", d["naar"] + Vector2(zij, -d["boven"] * (1.0 - deel) - absf(cos(deel * TAU * 1.5)) * 5.0 * (1.0 - deel)))
			"val":
				var a := 1.0 if d["ligt"] < 0.0 else 1.0 - clampf((t - d["ligt"] - 0.5) / 0.4, 0.0, 1.0)
				_teken("regen/%s#%d" % [d["wat"], (1 if d["ligt"] >= 0.0 else 0) if d["wat"] == "jam" else d["k"]], d["p"], Color(1, 1, 1, a))
