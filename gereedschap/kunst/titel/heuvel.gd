# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De heuvel vooraan, waar jij en Komma staan te kijken. Boven de rand is het beeld doorzichtig.

const HOOG := 300
var nazomer := false             ## voor aflevering 6: twee schoven, en koren langs de kanten

## De rand van de heuvel, in rijen van boven.
static func kam(x: float) -> float:
	return 30.0 + 26.0 * pow(absf(x - 168.0) / 168.0, 1.8) + 1.6 * sin(x * 0.19)

func bouw() -> void:
	maat(270, HOOG, Vector2i(135, -60))
	grond("gras", 0)
	vlak(strook([[118, 62], [96, 100], [112, 150], [150, 200], [170, 330]], 13).ruw(2.0, 9.0), "aarde/pad", {"rafel": 0.4})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 150, {"op": ["gras"]})
	strooi(["madelief", "boterbloem", "madelief_klein", "klaver"], overal(), 34, {"op": ["gras"], "groep": 4})
	strooi(["klaproos", "korenbloem"], overal(), 34 if nazomer else 12, {"op": ["gras"], "groep": 3})
	if nazomer: for q in [[22, 84, 1.45, 1], [38, 96, 1.25, 2], [252, 80, 1.45, 3], [238, 92, 1.2, 6], [240, 214, 1.4, 4], [24, 226, 1.4, 5]]:
		var s: int = q[1] - o.y
		var d: float = (q[0] - o.x) / 2.0
		zet("mini_schoof", (s + d) / 2.0, (s - d) / 2.0, {"p": {"maat": q[2], "zaad": q[3]}, "los": false})

func maak_af() -> Image:
	var img := super.maak_af()
	meldingen.clear()
	for x in b:
		var top := kam(x)
		# losse sprietjes op de rand
		var spriet := int(Ruis.punt(x, 1, 5) * 4.2) if Ruis.punt(x >> 1, 2, 5) < 0.6 else 0
		for y in h:
			var af := y - top
			if af < -spriet: img.set_pixel(x, y, Color.TRANSPARENT)
			elif af < 0.0: img.set_pixel(x, y, Jaar.kleur(Palet.GRAS[2] if af > -2.0 else Palet.GRAS[1]))
			elif af < 3.0: img.set_pixel(x, y, Jaar.kleur(Palet.GRAS[0]) if Jaar.nu != "winter" else Palet.SNEEUW[0])
			elif af < 6.0 and (x + y) % 2 == 0: img.set_pixel(x, y, Jaar.kleur(Palet.GRAS[1]) if Jaar.nu != "winter" else Palet.SNEEUW[1])
	return img
