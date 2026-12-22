# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Alleen losse beeldjes: wat er op het slotfeest staat, bij elke ontknoping iets anders.
func bouw() -> void:
	maat(16, 16, Vector2i(8, 0))
	grond("zand", 0)
	for k in 4:
		beeldje("soeppan#%d" % k, "soeppan", {"beeld": k})
		beeldje("postnest#%d" % k, "postnest", {"beeld": k})
	beeldje("taarttafel#0", "taarttafel")
