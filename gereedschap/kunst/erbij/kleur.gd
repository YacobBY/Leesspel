# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleur van de herfst. Waar het blad-masker wit is krijgt een pixel de kleur uit een rij van zeven, op zijn eigen helderheid. Het spel doet
## dit met een stukje shader (MOTOR.md 6): dezelfde rijen staan in spel/jaargetijden/blad/kleuren.json, gemaakt door erbij.sh.
## `licht` tot `donker` = de helderheid (0,30 r + 0,59 g + 0,11 b) van de eerste en de laatste kleur van de rij; daartussen per stap, dus geen verloop.
const Art := preload("res://kern/art.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const LICHT := 0.90
const DONKER := 0.36
const RIJ := {
	"dof": [Color("#F4EBB8"), Color("#E3D88F"), Color("#C9C172"), Color("#A9A65E"), Color("#878950"), Color("#6A6C48"), Color("#50513F")],
	"goud": [Color("#FFF3B8"), Color("#FFE28A"), Color("#F9CB62"), Color("#EBB04C"), Color("#CB8E47"), Color("#A47148"), Color("#805A46")],
	"rood": [Color("#FFD2B0"), Color("#F9A98A"), Color("#EB8069"), Color("#D65F57"), Color("#B44A50"), Color("#8E3F4D"), Color("#6F3849")],
	"roze": [Color("#FFE9EC"), Color("#FCCFDB"), Color("#F4AFC6"), Color("#E48FB0"), Color("#C6739C"), Color("#A05F8A"), Color("#7D5177")],
}

static func verf(bron: Image, masker: Image, kleur: String, avond := false) -> Image:
	if masker == null or bron == null or masker.get_size() != bron.get_size(): return bron
	var uit: Image = bron.duplicate()
	var rij: Array = RIJ[kleur]
	for y in uit.get_height():
		for x in uit.get_width():
			if masker.get_pixel(x, y).a < 0.5: continue
			var c := uit.get_pixel(x, y)
			if c.a < 0.5: continue
			if avond: c = _dag(c)
			var t := (LICHT - (c.r * 0.30 + c.g * 0.59 + c.b * 0.11)) / (LICHT - DONKER) * 6.0
			var k: Color = rij[clampi(roundi(t), 0, 6)]
			if avond:
				var d := Bouw.AVONDTINT
				k = Color(k.r * d.x + 0.039, k.g * d.y + 0.031, k.b * d.z + 0.094)
			uit.set_pixel(x, y, Color(k, c.a))
	return uit

## Van een pixel in avond.png terug naar overdag.
static func _dag(c: Color) -> Color:
	var d := Bouw.AVONDTINT
	return Color(clampf((c.r - 0.039) / d.x, 0.0, 1.0), clampf((c.g - 0.031) / d.y, 0.0, 1.0), clampf((c.b - 0.094) / d.z, 0.0, 1.0))
