# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De boomhut, zoals je hem in de praatlijn ziet: links onder een hoek van het platform waar jij staat, rechts boven de tak van Tjilp, en daartussen de zee van
## kruinen waar de palen uit steken. Bouwstenen van plekken/boomhut. Alleen de herfst.
const BREED := 405
const HOOG := 452
const O := Vector2i(67 + 34, 362)

func bouw() -> void:
	maat(BREED, HOOG, O)
	_eigen_modellen = _tabel_eigen().merged({"tak": tak}, true)
	_uitzicht()
	grond("eigen/dek", 0, {"zij": "planken/donker", "zaad": 3})
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if not dek(x, z): _mt[_i(x, z)] = -1
	na_grond(_onderkant)
	zet("touwleuning", 0, 0, {"p": {"hoog": 9, "punten": [[-8, 22], [2, 6], [20, -4]]}, "blok": false, "los": false, "schaduw": false})
	# rechts de boom van Tjilp met zijn tak
	zet("buurboom", 60, -92, {"p": {"van": -70, "tot": 200}, "los": false, "blok": false, "schaduw": false})
	zet("tak", 60, -92, {"los": false, "blok": false, "schaduw": false, "d": 4})
	zet("blad_boven", 60, -92, {"p": {"zaad": 3, "bollen": [[10, 92, -8, 12], [-6, 104, 6, 12], [-24, 104, 20, 7], [16, 80, -2, 8], [-12, 120, 10, 14], [8, 132, -4, 15], [-30, 126, 28, 9]]}, "los": false, "blok": false, "schaduw": false, "d": 8})

## Een hoek van het platform, linksonder. Elke plank houdt op waar zij wil.
func dek(x: float, z: float) -> bool:
	var nr: int = _texturen().plank(int(z))[0]
	return x < 44.0 - Ruis.punt(nr, 1, 6) * 4.0 - maxf(0.0, -z) * 0.9 and z > -8.0 - maxf(0.0, 8.0 - absf(x - 6.0)) * 0.2

## De tak waar Tjilp op zit: hij loopt recht naar links het beeld in, met een zijtakje.
static func tak(_p := {}) -> Array:
	var v: Array = []
	var T = load("res://plekken/boomhut/modellen.gd")
	T._tak(v, [[2, -2, 60], [-16, 16, 62], [-34, 34, 61], [-52, 52, 63]], 3.6, 1.0)
	T._tak(v, [[-40, 40, 62], [-47, 45, 67], [-51, 47, 71]], 1.3, 0.7)
	return v

func _uitzicht() -> void:
	# de einder ligt laag: Tjilp en zijn tak steken af tegen de lucht
	lucht("dag", 224, {"zon": Vector2i(212, 176)})
	wolk(122, 84, 44, 3)
	wolk(250, 58, 34, 7)
	wolk(180, 150, 26, 9)
	verte("bergen", 214, 46, {"nevel": 0.42, "zaad": 7, "schuif": 20})
	verte("heuvels/ver", 218, 32, {"nevel": 0.22, "zaad": 3})
	verte("heuvels/velden", 228, 26, {"zaad": 5, "nevel": 0.08, "schuif": 60})
	verte("huizen/toren", 230, 24, {"zaad": 5, "schuif": 10, "nevel": 0.08})
	verte("bos", 236, 14, {"zaad": 8, "nevel": 0.12})
	verte("bos", HOOG, HOOG - 226, {"zaad": 2, "kleur": Palet.NAALD[5]})
	var rijen := [[239, 0.34, 0.34], [249, 0.46, 0.30], [262, 0.58, 0.27], [279, 0.72, 0.25], [300, 0.86, 0.23], [325, 0.98, 0.21], [354, 1.08, 0.20], [386, 1.16, 0.20], [419, 1.20, 0.20], [452, 1.20, 0.20], [486, 1.20, 0.2]]
	for r in rijen.size():
		var q: Array = rijen[r]
		var stap: float = 50.0 * q[1]
		for i in range(-1, ceili(b / stap) + 2):
			var w := Ruis.heel(i, r, 35)
			var x := i * stap + (stap * 0.5 if r % 2 else 0.0) + (Ruis.punt(i, r, 31) - 0.5) * stap * 0.5
			var y: float = q[0] + (Ruis.punt(i, r, 32) - 0.5) * 16.0 * q[1]
			_kruin(roundi(x), roundi(y), {"maat": snappedf(q[1] * [0.86, 1.0, 1.1][w % 3], 0.01), "zaad": w / 3 % 4 + 1, "kleur": ["groen", "geel", "groen", "blauw", "mos", "groen", "geel", "roze"][w / 13 % 8]}, q[2], r)

func _kruin(px: int, py: int, p: Dictionary, nevel: float, rij: int) -> void:
	var pl := kruinplaat(p, clampf((rij - 4) / 5.0, 0.0, 1.0))
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			var xx := px + pl.dx + x
			var yy := py + pl.dy + y
			if c.a < 0.5 or xx < 0 or yy < 0 or xx >= b or yy >= h: continue
			punt(xx, yy, c.lerp(Color("#F3DFC6"), nevel))
			_laag[yy * b + xx] = VERTE

## Een kruin: boven licht, onder donker en blauw, zodat het losse bollen blijven. Ook los te gebruiken, voor de voet van een paal.
func kruinplaat(p: Dictionary, laag: float) -> Art.Plaat:
	var pl := _plaat("kruin", p)
	var img: Image = pl.img.duplicate()
	for y in img.get_height():
		var tint := Vector3(1.06, 1.05, 0.98).lerp(Vector3(0.56, 0.68, 0.80), smoothstep(0.30, 1.0, float(y) / img.get_height())) * lerpf(1.0, 0.90, laag)
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5: img.set_pixel(x, y, Color(minf(1.0, c.r * tint.x), minf(1.0, c.g * tint.y), minf(1.0, c.b * tint.z)))
	return Art.Plaat.new(img, pl.dx, pl.dy)

## De dikke rand onder het platform, zoals in plekken/boomhut.
func _onderkant() -> void:
	for x in b:
		for y in range(h - 2, 0, -1):
			if _cel[y * b + x] < 0 or _cel[(y + 1) * b + x] >= 0: continue
			for k in 12:
				var yy := y + 1 + k
				if yy >= h or _cel[yy * b + x] >= 0: break
				punt(x, yy, Palet.HOUT[3] if k < 2 else (Palet.HOUT[6] if k == 2 or k > 8 else (Palet.HOUT[4] if k < 4 else Palet.HOUT[5])))
				_laag[yy * b + x] = GROND

## Een losse kruin voor de voet van een paal.
func los_kruin(i: int) -> Art.Plaat:
	map = "res://plekken/boomhut"
	_eigen_modellen = null
	return kruinplaat({"maat": 1.0 + i * 0.1, "zaad": i + 1, "kleur": ["geel", "groen", "roze"][i]}, 0.6)
