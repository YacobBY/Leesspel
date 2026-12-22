# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De regels van het proefspel, zonder beeld: een bal hoort in een van de manden, en wat erin ligt gaat pas goed na het lezen.

const GEWOON := {"zin": ["proefspel_zin", "Rol de bal in de mand."], "manden": 3, "goed": 2, "begin": [], "mis": []}

static func vul(in_: Dictionary) -> Dictionary: return GEWOON.merged(in_, true)

static func keur(in_: Dictionary) -> Array[String]:
	var g := vul(in_)
	var uit: Array[String] = []
	if not int(g["manden"]) in [2, 3]: uit.append("manden: 2 of 3")
	if int(g["goed"]) < 1 or int(g["goed"]) > int(g["manden"]): uit.append("goed: geen mand met dat nummer")
	return uit

## De stappen vanaf hier.
static func weg(in_: Dictionary, gelezen: bool, ligt: int) -> Array:
	var g := vul(in_)
	var uit := [] if gelezen else [{"lees": 1}]
	if ligt != int(g["goed"]): uit.append({"sleep": ["bal", "mand%d" % int(g["goed"])]})
	return uit + [{"tik": "rol"}]
