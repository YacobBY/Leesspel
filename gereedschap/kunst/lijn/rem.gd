# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## Rem in de praatlijn: wat hij alleen daar doet. Het lijf en de rest van zijn houdingen komen uit kern/dieren/das.gd (vel beeld/dieren/das.png).
## "arm" = [de poot die je ziet, de verre poot], in de maten van zijn lijf.
const EIGEN := {
	# luistert naar de lijn: een poot achter zijn oor
	"luister": {"oor": "vooruit", "hx": 1, "arm": [Vector3(3.4, 12.8, 9.6), Vector3(3.2, 1.8, -6.8)]},
	# heel netjes niets: armen over elkaar, neus omhoog; bij B kijkt hij even met een oog
	"nietsA": {"oog": 1, "hy": 1, "knik": -0.16, "arm": [Vector3(6.2, 6.0, -2.6), Vector3(5.6, 7.6, 3.0)]},
	"nietsB": {"oog": 0, "hy": 1, "knik": -0.10, "arm": [Vector3(6.2, 6.0, -2.6), Vector3(5.6, 7.6, 3.0)]},
	# op de stok, als op een stokpaard: twee poten aan de teugel, bij B in de lucht
	"rijdtA": {"hop": 0.0, "stap": 1, "schuin": 0.10, "arm": [Vector3(8.8, 6.4, 1.8), Vector3(8.8, 6.0, -1.6)]},
	"rijdtB": {"hop": 1.4, "stap": 2, "schuin": 0.02, "mond": 1, "arm": [Vector3(8.8, 7.4, 1.8), Vector3(8.8, 7.0, -1.6)]},
	# houdt iets hoog in de lucht, en is daar tevreden over
	"hoogA": {"oog": 0, "hy": 1, "knik": -0.14, "oor": "perk", "arm": [Vector3(4.6, 16.2, 7.6), Vector3(3.6, 3.0, -6.6)]},
	"hoogB": {"oog": 1, "mond": 1, "hy": 1, "knik": -0.14, "oor": "perk", "arm": [Vector3(4.6, 16.2, 7.6), Vector3(3.6, 3.0, -6.6)]},
	# bekijkt iets dat hij voor zich houdt, van de ene en van de andere kant
	"kijktA": {"hx": 1, "hy": -1, "knik": 0.20, "arm": [Vector3(9.0, 5.8, 4.6), Vector3(9.0, 5.8, -3.6)]},
	"kijktB": {"hx": 1, "hy": -1, "knik": 0.10, "oor": "hang", "draai": 0.55, "arm": [Vector3(9.0, 6.6, 4.6), Vector3(9.0, 5.0, -3.6)]},
	# schroeft: een poot houdt vast, de andere draait
	"schroefA": {"hx": 1, "schuin": 0.16, "arm": [Vector3(9.8, 9.6, 3.0), Vector3(9.8, 7.4, -3.0)]},
	"schroefB": {"hx": 1, "schuin": 0.16, "oog": 1, "arm": [Vector3(9.8, 7.0, 3.4), Vector3(9.8, 9.8, -2.6)]},
	# legt iets netjes neer
	"legt": {"hx": 1, "hy": -4, "arm": [Vector3(9.0, 2.0, 4.0), Vector3(9.0, 2.0, -3.4)]},
}

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = EIGEN.duplicate(true)
	return g
