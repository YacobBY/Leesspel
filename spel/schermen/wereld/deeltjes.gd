# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Sterretjes, blaadjes, druppels: kleine plaatjes uit beeld/gemeen.png die opspringen, dwarrelen of opstijgen.
##   deeltjes.strooi("ster", Vector2(px, py), 8, 12.0)      om een punt (kunstpixels), zoveel, over deze breedte
##   deeltjes.glans(Vector2(px, py), 0.1)                   een twinkeling op die plek, na een tel wachten
## Alles in een Node2D met een eigen _draw: een handvol tekenopdrachten, geen losse nodes.

## snelheid opzij, omhoog, spreiding, zwaarte (px/s2), wiegen (px), duur (s)
const SOORT := {
	"ster": [44.0, -78.0, 26.0, 150.0, 0.0, 0.75],
	"blad": [26.0, -30.0, 16.0, 34.0, 5.0, 1.5],
	"druppel": [34.0, -84.0, 24.0, 260.0, 0.0, 0.6],
	"stof": [34.0, -10.0, 8.0, -10.0, 0.0, 0.55],
	"hart": [14.0, -34.0, 10.0, -4.0, 4.0, 1.2],
	"noot": [20.0, -36.0, 10.0, 0.0, 5.0, 1.3],
	"kruimel": [30.0, -52.0, 20.0, 210.0, 0.0, 0.55],
	"sneeuw": [16.0, -16.0, 12.0, 26.0, 4.0, 1.6],
	"glans": [0.0, 0.0, 0.0, 0.0, 0.0, 0.6],
	"waai": [0.0, 0.0, 0.0, 4.0, 6.0, 2.4],
	"woord": [30.0, -26.0, 12.0, 70.0, 4.0, 1.5],        # strookjes papier met een woord: ze dwarrelen van een bord
	"zwerm": [62.0, -72.0, 30.0, -10.0, 9.0, 4.2],       # alle woorden tegelijk omhoog, een voor een uit de zak, een deel met vleugeltjes
	"landt": [0.0, 0.0, 0.0, 0.0, 5.0, 1.2],             # woorden die van boven op een punt neerkomen
}
const MEEST := 90

var _lijst: Array[Dictionary] = []
var _blad := Node2D.new()              ## blaadjes apart: die kunnen in de herfst een gekozen kleur hebben

func _init() -> void:
	_blad.draw.connect(_teken.bind(true))
	add_child(_blad)

func zet_blad(m: Material) -> void:
	_blad.material = m

func strooi(soort: String, waar: Vector2, aantal := 8, breed := 10.0) -> void:
	if not SOORT.has(soort) or Hoofd.rust: return
	var s: Array = SOORT[soort]
	if soort == "landt":
		for i in aantal:
			var van := Vector2(randf_range(-110.0, 60.0), randf_range(-170.0, -110.0))
			_erbij(soort, waar + van, -van / float(s[5]), i * 0.09)
		return
	for i in aantal:
		if soort == "zwerm":
			var kant := sin(i * 2.4)                       # links en rechts om en om, de meeste dwars over het plein: de zak staat links vooraan
			_erbij(soort, waar + Vector2(randf_range(-breed, breed) * 0.4, 0.0), Vector2(s[0] * (0.75 + kant) + randf_range(-14.0, 14.0), s[1] + randf_range(-s[2], s[2])), i * 0.05)
			continue
		var deel := (i + 0.5) / aantal * 2.0 - 1.0        # netjes verdeeld, met wat toeval
		_erbij(soort, waar + Vector2(deel * breed, randf_range(-3.0, 3.0)),
			Vector2(deel * s[0] + randf_range(-6.0, 6.0), s[1] + randf_range(-s[2], s[2])), randf_range(0.0, 0.1))

func glans(waar: Vector2, wacht := 0.0) -> void:
	if not Hoofd.rust: _erbij("glans", waar, Vector2.ZERO, wacht)

## Een blaadje dat van links naar rechts voorbij waait; `sterkte` 0 tot 1.
func waai(waar: Vector2, sterkte: float) -> void:
	if not Hoofd.rust: _erbij("waai", waar, Vector2(lerpf(90.0, 230.0, sterkte) * randf_range(0.8, 1.2), randf_range(-14.0, 10.0)), 0.0)

func aantal() -> int:
	return _lijst.size()

func _erbij(soort: String, p: Vector2, v: Vector2, wacht: float) -> void:
	if _lijst.size() >= MEEST: _lijst.pop_front()
	var jaar := "" if Platen.plek(Staat.plek).get("binnen", false) else Platen.jaar
	if soort == "blad" and jaar == "winter": soort = "sneeuw"          # uit een boom valt nu sneeuw
	var herfst: bool = soort in ["blad", "waai"] and jaar == "herfst"
	var beeld: Array[Platen.Plaat] = []
	for i in (6 if soort == "glans" else 0 if soort in ["zwerm", "landt"] else 3):
		var q := Platen.plaat("gemeen", "glans#%d" % i if soort == "glans" else "deeltje/%s#%d" % ["blad" if soort == "waai" else soort, i])
		if herfst: q = Platen.plaat("leven", "herfstblad#%d" % i)
		if q != null: beeld.append(q)
	if soort in ["zwerm", "landt"]:                              # elk woord blijft zijn eigen strookje; een op de drie heeft vleugels
		var nr := randi() % 6
		for naam: String in (["woord_vliegt#0", "woord_vliegt#1"] if nr < 2 else ["deeltje/woord#%d" % (nr % 3)]):
			if Platen.heeft("gemeen", naam): beeld.append(Platen.plaat("gemeen", naam))
	if beeld.is_empty(): return
	_lijst.append({"p": p, "v": v, "t": -wacht, "s": SOORT[soort], "b": beeld, "f": randf() * TAU, "blad": herfst})
	set_process(true)

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var over: Array[Dictionary] = []
	for d in _lijst:
		d["t"] += delta
		if d["t"] > 0.0:
			d["v"].y += d["s"][3] * delta
			if not d["s"] in [SOORT["waai"], SOORT["zwerm"], SOORT["landt"]]: d["v"].x *= 1.0 - 1.2 * delta
			d["p"] += d["v"] * delta
		if d["t"] < d["s"][5]: over.append(d)
	_lijst = over
	queue_redraw()
	_blad.queue_redraw()
	if _lijst.is_empty(): set_process(false)

func _draw() -> void:
	_teken(false)

func _teken(blad: bool) -> void:
	var op: Node2D = _blad if blad else self
	for d in _lijst:
		if d["t"] < 0.0 or d["blad"] != blad: continue
		var deel: float = d["t"] / d["s"][5]
		var nr: int = int(d["t"] * 6.0) % d["b"].size() if d["s"] in [SOORT["waai"], SOORT["zwerm"], SOORT["landt"]] else mini(int(deel * d["b"].size()), d["b"].size() - 1)
		var q: Platen.Plaat = d["b"][nr]
		var p: Vector2 = d["p"] + Vector2(sin(d["f"] + d["t"] * 5.0) * d["s"][4], 0.0)
		if d["s"] == SOORT["zwerm"] and d["f"] > 2.2:       # de meeste vliegen vlak voor je langs: twee keer zo groot, met een schaduwrandje
			op.draw_texture_rect(q.tex, Rect2(p.round() + q.schuif * 2.0 + Vector2(1, 2), q.maat() * 2.0), false, Color(0.25, 0.2, 0.35, 0.35))
			op.draw_texture_rect(q.tex, Rect2(p.round() + q.schuif * 2.0, q.maat() * 2.0), false)
			continue
		op.draw_texture(q.tex, p.round() + q.schuif)
