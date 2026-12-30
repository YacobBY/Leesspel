# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## Op een staande tablet hangt de naam van de plek boven in beeld. Praat er iemand, dan komt zijn kop daar: dan is de naam even weg.

func _init() -> void: verhaal = "aflevering4"

func test_de_naam_wijkt_voor_een_kop() -> void:
	await begin_verhaal("droom_bol", {"maat": Vector2i(540, 720)})
	var p := Verhaal.nu.paneel
	p._rust_tekst()
	await beelden(3)
	waar(p._balk and p._zeg_boven and p._zeg.visible and p._zeg.modulate.a == 1.0, "de naam hangt boven in beeld")
	h.leg_op("gesprek", {"zeg": [["x_1", "komma", "blij", "Hallo daar."]], "licht": true})
	await beelden(3)
	gelijk(p._zeg.modulate.a, 0.0, "er praat iemand: de naam is weg")
	h.blad().klaar.emit({})
	await beelden(3)
	gelijk(p._zeg.modulate.a, 1.0, "en dan hangt hij er weer")
	ruim_op()
