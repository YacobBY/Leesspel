# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef

const NODIG := "Ik ben Fien, zeg 'ns: \"één koe\" – twee eieren… ja! nee? ïëüöäèêçñ „zo” ‘n’ (3) € ĳs; 50% + 1 = 2/3 °"

func test_letters_hebben_onze_tekens() -> void:
	for f: FontFile in [Stijl.LEES, Stijl.LEES_VET]:
		for t in NODIG: waar(f.has_char(t.unicode_at(0)), "%s mist %s" % [f.resource_path, t])
	for f: String in ["Leesletter", "Nunito"]: waar(FileAccess.file_exists("res://letters/OFL-%s.txt" % f), "licentie " + f)

func test_regelhoogte() -> void:
	var h := Stijl.LEES.get_height(24)
	waar(h > 31.0 and h < 36.0, "24 px heeft een regel van ongeveer 34: %s" % h)

func test_gelezen_woord_is_goed_te_zien() -> void:
	for onder: Color in [Stijl.GEEL, Stijl.PAPIER]:
		waar(_contrast(Stijl.GELEZEN, onder) >= 4.5, "gelezen woord")
		waar(_contrast(Stijl.INKT, onder) >= 7.0, "gewoon woord")
	for knop: Color in [Stijl.PAARS, Stijl.GROEN, Stijl.ROZE]: waar(_contrast(Stijl.INKT, knop) >= 4.5, "knop")

func _contrast(a: Color, b: Color) -> float:
	var x := a.srgb_to_linear().get_luminance()
	var y := b.srgb_to_linear().get_luminance()
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)

func test_een_gekleurd_woord_blijft_gekleurd() -> void:
	var z := LeesZin.maak("De hond rent snel weg.")
	z.kleur([true, true, false, false, false])
	z.kleur([true, false, true, false, false])
	gelijk(z.raak(), [true, true, true, false, false], "raak")
	z.free()
